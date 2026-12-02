from pymongo import ReturnDocument

from core.database import de_doc, get_db, para_doc, proximo_id
from core.datas import hoje
from core.erros import ErroNegocio, NaoEncontrado
from models.reserva import STATUS_RESERVA_EM_ABERTO, Reserva, StatusReserva
from schemas.reserva import ReservaSaida
from services import acervo_service
from services.consultas import livros_por_isbn, nomes_por_id


def _reserva(doc: dict) -> Reserva:
    return Reserva.model_validate(de_doc(doc))


async def saidas(reservas: list[Reserva]) -> list[ReservaSaida]:
    """Reservas com posição na fila, título do livro e nome do cliente."""
    livros = await livros_por_isbn({r.isbn for r in reservas})
    nomes = await nomes_por_id({r.cliente_id for r in reservas})
    resultado = []
    for r in reservas:
        livro = livros.get(r.isbn)
        resultado.append(ReservaSaida(
            reserva=r,
            posicao=await posicao_na_fila(r),
            titulo=livro.titulo if livro else "",
            autor=livro.autor if livro else "",
            cliente_nome=nomes.get(r.cliente_id, ""),
        ))
    return resultado


async def posicao_na_fila(reserva: Reserva) -> int | None:
    """Quantas reservas ativas do mesmo livro foram feitas antes desta, +1."""
    if reserva.status != StatusReserva.ATIVA:
        return None
    antes = await get_db().reservas.count_documents(
        {"isbn": reserva.isbn, "status": StatusReserva.ATIVA, "_id": {"$lt": reserva.id}}
    )
    return antes + 1


async def reservar(cliente_id: int, isbn: str) -> ReservaSaida:
    """Caso de uso "Reservar livro" (diagrama 11)."""
    livro = await acervo_service.buscar_livro(isbn)
    db = get_db()

    if await acervo_service.contar_disponiveis(livro.isbn) > 0:
        raise ErroNegocio(
            409, "livro_disponivel", "Há exemplar disponível: retire o livro no balcão"
        )

    existente = await db.reservas.find_one({
        "cliente_id": cliente_id,
        "isbn": livro.isbn,
        "status": {"$in": list(STATUS_RESERVA_EM_ABERTO)},
    })
    if existente:
        reserva = _reserva(existente)
        raise ErroNegocio(
            409, "reserva_duplicada", "Você já tem uma reserva para este livro",
            reserva=reserva.model_dump(mode="json"), posicao=await posicao_na_fila(reserva),
        )

    reserva = Reserva(
        id=await proximo_id("reservas"), cliente_id=cliente_id, isbn=livro.isbn, data_reserva=hoje()
    )
    await db.reservas.insert_one(para_doc(reserva))
    [saida] = await saidas([reserva])
    return saida


async def buscar(id: int) -> Reserva:
    doc = await get_db().reservas.find_one({"_id": id})
    if doc is None:
        raise NaoEncontrado("reserva")
    return _reserva(doc)


async def cancelar(id: int, cliente_id: int | None) -> Reserva:
    """Caso de uso "Cancelar reserva". `cliente_id=None` quando quem cancela é o bibliotecário."""
    reserva = await buscar(id)
    if cliente_id is not None and reserva.cliente_id != cliente_id:
        raise NaoEncontrado("reserva")  # não revela reservas de outros clientes
    estava_notificada = reserva.status == StatusReserva.NOTIFICADA
    try:
        reserva.cancelar()
    except ValueError as erro:
        raise ErroNegocio(409, "reserva_encerrada", str(erro))
    await get_db().reservas.update_one({"_id": id}, {"$set": {"status": reserva.status}})
    if estava_notificada:
        # O exemplar separado para esta pessoa passa para o próximo da fila.
        await notificar_proximo(reserva.isbn)
    return reserva


async def listar_do_cliente(cliente_id: int) -> list[ReservaSaida]:
    docs = await get_db().reservas.find({"cliente_id": cliente_id}).sort("_id", -1).to_list()
    return await saidas([_reserva(d) for d in docs])


async def fila(isbn: str) -> list[ReservaSaida]:
    livro = await acervo_service.buscar_livro(isbn)
    docs = await get_db().reservas.find(
        {"isbn": livro.isbn, "status": {"$in": list(STATUS_RESERVA_EM_ABERTO)}}
    ).sort("_id").to_list()
    return await saidas([_reserva(d) for d in docs])


async def notificadas_de_outros(isbn: str, cliente_id: int) -> int:
    """Exemplares já prometidos a outros clientes da fila."""
    return await get_db().reservas.count_documents(
        {"isbn": isbn, "status": StatusReserva.NOTIFICADA, "cliente_id": {"$ne": cliente_id}}
    )


async def notificar_proximo(isbn: str) -> Reserva | None:
    """«extend» Avisar fila de reserva.

    Só avisa se houver exemplar disponível que ainda não foi prometido a
    alguém já notificado. O aviso fica registrado na reserva (status
    "notificada"); o app mostra isso ao cliente em "Minhas reservas".
    """
    db = get_db()
    disponiveis = await acervo_service.contar_disponiveis(isbn)
    ja_notificadas = await db.reservas.count_documents({"isbn": isbn, "status": StatusReserva.NOTIFICADA})
    if disponiveis <= ja_notificadas:
        return None
    doc = await db.reservas.find_one_and_update(
        {"isbn": isbn, "status": StatusReserva.ATIVA},
        {"$set": {"status": StatusReserva.NOTIFICADA, "data_notificacao": hoje().isoformat()}},
        sort=[("_id", 1)],
        return_document=ReturnDocument.AFTER,
    )
    return _reserva(doc) if doc else None


async def marcar_atendida(cliente_id: int, isbn: str) -> None:
    """Quando o cliente pega o livro, a reserva dele para esse livro é encerrada."""
    await get_db().reservas.update_many(
        {"cliente_id": cliente_id, "isbn": isbn, "status": {"$in": list(STATUS_RESERVA_EM_ABERTO)}},
        {"$set": {"status": StatusReserva.ATENDIDA}},
    )
