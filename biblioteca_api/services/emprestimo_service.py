from datetime import timedelta

from pymongo import ReturnDocument

from core.config import settings
from core.database import de_doc, get_db, para_doc, proximo_id
from core.datas import hoje
from core.erros import ErroNegocio, NaoEncontrado
from models.emprestimo import Emprestimo
from models.exemplar import StatusExemplar
from models.reserva import StatusReserva
from schemas.emprestimo import DevolucaoSaida, EmprestimoSaida
from services import acervo_service, cliente_service, multa_service, reserva_service


def saida(emprestimo: Emprestimo) -> EmprestimoSaida:
    return EmprestimoSaida(**emprestimo.model_dump(), dias_atraso=emprestimo.calcularAtraso(hoje()))


async def buscar(id: int) -> Emprestimo:
    doc = await get_db().emprestimos.find_one({"_id": id})
    if doc is None:
        raise NaoEncontrado("emprestimo", "empréstimo")
    return Emprestimo.model_validate(de_doc(doc))


async def realizar(cliente_id: int, exemplar_codigo: str, bibliotecario_id: int) -> Emprestimo:
    """Caso de uso "Realizar empréstimo" (fluxograma 6 e diagrama 8)."""
    await cliente_service.buscar(cliente_id)
    db = get_db()

    # «include» Verificar multa
    multas = await multa_service.pendentes(cliente_id)
    if multas:
        raise ErroNegocio(
            409, "cliente_com_multa", "Cliente tem multa pendente: regularize antes do empréstimo",
            multas=[m.model_dump(mode="json") for m in multas],
        )

    # «include» Verificar disponibilidade
    exemplar = await acervo_service.buscar_exemplar(exemplar_codigo)
    if not exemplar.estaDisponivel():
        raise ErroNegocio(
            409, "exemplar_indisponivel", "Exemplar indisponível: ofereça uma reserva ao cliente",
            isbn=exemplar.isbn,
        )
    # Exemplares que voltaram ficam guardados para quem foi avisado na fila.
    disponiveis = await acervo_service.contar_disponiveis(exemplar.isbn)
    if disponiveis <= await reserva_service.notificadas_de_outros(exemplar.isbn, cliente_id):
        raise ErroNegocio(
            409, "exemplar_reservado", "Este exemplar está separado para outro cliente da fila de reservas",
            isbn=exemplar.isbn,
        )

    # Marca como emprestado só se ainda estiver disponível: evita dois
    # empréstimos do mesmo exemplar ao mesmo tempo.
    marcado = await db.exemplares.find_one_and_update(
        {"_id": exemplar.codigo, "status": StatusExemplar.DISPONIVEL},
        {"$set": {"status": StatusExemplar.EMPRESTADO}},
        return_document=ReturnDocument.AFTER,
    )
    if marcado is None:
        raise ErroNegocio(409, "exemplar_indisponivel", "Exemplar acabou de ser emprestado", isbn=exemplar.isbn)

    inicio = hoje()
    emprestimo = Emprestimo(
        id=await proximo_id("emprestimos"),
        cliente_id=cliente_id,
        bibliotecario_id=bibliotecario_id,
        exemplar_codigo=exemplar.codigo,
        isbn=exemplar.isbn,
        data_emprestimo=inicio,
        data_prevista=inicio + timedelta(days=settings.prazo_emprestimo_dias),
    )
    try:
        await db.emprestimos.insert_one(para_doc(emprestimo))
    except Exception:
        await db.exemplares.update_one(
            {"_id": exemplar.codigo}, {"$set": {"status": StatusExemplar.DISPONIVEL}}
        )
        raise
    await reserva_service.marcar_atendida(cliente_id, exemplar.isbn)
    return emprestimo


def _motivo_recusa_renovacao(emprestimo: Emprestimo, tem_reserva: bool) -> tuple[str, str] | None:
    """«include» Validar renovação: devolve (codigo, mensagem) da primeira regra que falhar."""
    if not emprestimo.aberto:
        return "emprestimo_encerrado", "Este empréstimo já foi devolvido"
    if emprestimo.calcularAtraso(hoje()) > 0:
        return "emprestimo_atrasado", "Empréstimo em atraso não pode ser renovado"
    if emprestimo.renovacoes >= settings.max_renovacoes:
        return "limite_renovacoes", f"Limite de {settings.max_renovacoes} renovações atingido"
    if tem_reserva:
        return "livro_reservado", "Há outros clientes na fila de reserva deste livro"
    return None


async def renovar(id: int, cliente_id: int) -> Emprestimo:
    """Caso de uso "Renovar empréstimo" (diagrama 9)."""
    emprestimo = await buscar(id)
    if emprestimo.cliente_id != cliente_id:
        raise NaoEncontrado("emprestimo", "empréstimo")
    tem_reserva = await get_db().reservas.count_documents(
        {"isbn": emprestimo.isbn, "status": StatusReserva.ATIVA}
    ) > 0
    recusa = _motivo_recusa_renovacao(emprestimo, tem_reserva)
    if recusa:
        raise ErroNegocio(422, *recusa)

    emprestimo.data_prevista += timedelta(days=settings.prazo_emprestimo_dias)
    emprestimo.renovacoes += 1
    await get_db().emprestimos.update_one(
        {"_id": id},
        {"$set": {"data_prevista": emprestimo.data_prevista.isoformat(), "renovacoes": emprestimo.renovacoes}},
    )
    return emprestimo


async def devolver(id: int) -> DevolucaoSaida:
    """Caso de uso "Registrar devolução" (diagrama 10)."""
    emprestimo = await buscar(id)
    if not emprestimo.aberto:
        raise ErroNegocio(409, "emprestimo_encerrado", "Este empréstimo já foi devolvido")
    db = get_db()

    emprestimo.data_devolucao = hoje()
    atraso = emprestimo.calcularAtraso(emprestimo.data_devolucao)
    await db.emprestimos.update_one(
        {"_id": id}, {"$set": {"data_devolucao": emprestimo.data_devolucao.isoformat()}}
    )
    await db.exemplares.update_one(
        {"_id": emprestimo.exemplar_codigo}, {"$set": {"status": StatusExemplar.DISPONIVEL}}
    )

    multa = None
    if atraso > 0:  # opt [Devolveu com atraso]
        multa = await multa_service.criar(emprestimo.id, emprestimo.cliente_id, atraso * settings.multa_por_dia)

    reserva = await reserva_service.notificar_proximo(emprestimo.isbn)  # opt [Há reserva para o livro]
    return DevolucaoSaida(emprestimo=saida(emprestimo), multa=multa, reserva_notificada=reserva)


async def devolver_por_exemplar(codigo: str) -> DevolucaoSaida:
    """Atalho para o balcão: o bibliotecário lê o código do exemplar (diagrama 10)."""
    doc = await get_db().emprestimos.find_one({"exemplar_codigo": codigo, "data_devolucao": None})
    if doc is None:
        raise NaoEncontrado("emprestimo", "empréstimo")
    return await devolver(doc["_id"])


async def listar(cliente_id: int | None = None, apenas_abertos: bool = False) -> list[Emprestimo]:
    filtro: dict = {}
    if cliente_id is not None:
        filtro["cliente_id"] = cliente_id
    if apenas_abertos:
        filtro["data_devolucao"] = None
    docs = await get_db().emprestimos.find(filtro).sort("_id", -1).to_list()
    return [Emprestimo.model_validate(de_doc(d)) for d in docs]
