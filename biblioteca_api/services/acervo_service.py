import re

from pymongo.errors import DuplicateKeyError

from core.database import de_doc, get_db, para_doc, proximo_id
from core.erros import ErroNegocio, NaoEncontrado
from models.exemplar import Exemplar, StatusExemplar
from models.livro import Livro, isbn_valido
from models.reserva import STATUS_RESERVA_EM_ABERTO
from schemas.acervo import (
    EmprestimoAtual,
    ExemplarAtualizacao,
    ExemplarComLivro,
    ExemplarDetalhe,
    LivroComDisponibilidade,
)
from services.consultas import nomes_por_id


def normalizar_isbn(isbn: str) -> str:
    try:
        return isbn_valido(isbn)
    except ValueError as erro:
        raise ErroNegocio(422, "isbn_invalido", str(erro))


async def cadastrar_livro(livro: Livro) -> Livro:
    try:
        await get_db().livros.insert_one(para_doc(livro, "isbn"))
    except DuplicateKeyError:
        raise ErroNegocio(409, "livro_duplicado", "Já existe um livro com este ISBN")
    return livro


async def buscar_livro(isbn: str) -> Livro:
    doc = await get_db().livros.find_one({"_id": normalizar_isbn(isbn)})
    if doc is None:
        raise NaoEncontrado("livro")
    return Livro.model_validate(de_doc(doc, "isbn"))


async def _contagem_exemplares(isbns: list[str]) -> dict[str, tuple[int, int]]:
    cursor = await get_db().exemplares.aggregate([
        {"$match": {"isbn": {"$in": isbns}}},
        {"$group": {
            "_id": "$isbn",
            "total": {"$sum": 1},
            "disponiveis": {"$sum": {"$cond": [{"$eq": ["$status", StatusExemplar.DISPONIVEL]}, 1, 0]}},
        }},
    ])
    return {d["_id"]: (d["total"], d["disponiveis"]) async for d in cursor}


async def _reservas_na_fila(isbns: list[str]) -> dict[str, int]:
    cursor = await get_db().reservas.aggregate([
        {"$match": {"isbn": {"$in": isbns}, "status": {"$in": list(STATUS_RESERVA_EM_ABERTO)}}},
        {"$group": {"_id": "$isbn", "n": {"$sum": 1}}},
    ])
    return {d["_id"]: d["n"] async for d in cursor}


async def _com_disponibilidade(livros: list[Livro]) -> list[LivroComDisponibilidade]:
    isbns = [l.isbn for l in livros]
    contagem = await _contagem_exemplares(isbns)
    fila = await _reservas_na_fila(isbns)
    resultado = []
    for livro in livros:
        total, disponiveis = contagem.get(livro.isbn, (0, 0))
        resultado.append(LivroComDisponibilidade(
            **livro.model_dump(),
            total_exemplares=total,
            exemplares_disponiveis=disponiveis,
            reservas_na_fila=fila.get(livro.isbn, 0),
        ))
    return resultado


async def consultar_acervo(busca: str | None = None) -> list[LivroComDisponibilidade]:
    filtro: dict = {}
    if busca:
        termo = {"$regex": re.escape(busca), "$options": "i"}
        filtro["$or"] = [{"titulo": termo}, {"autor": termo}, {"_id": termo}]
    docs = await get_db().livros.find(filtro).sort("titulo").to_list()
    return await _com_disponibilidade([Livro.model_validate(de_doc(d, "isbn")) for d in docs])


async def detalhar_livro(isbn: str) -> LivroComDisponibilidade:
    [livro] = await _com_disponibilidade([await buscar_livro(isbn)])
    return livro


async def contar_disponiveis(isbn: str) -> int:
    return await get_db().exemplares.count_documents(
        {"isbn": isbn, "status": StatusExemplar.DISPONIVEL}
    )


# ---- Gerenciar exemplares ---------------------------------------------------

async def _gerar_codigo() -> str:
    """Próximo código livre no formato EX-0001."""
    while True:
        codigo = f"EX-{await proximo_id('exemplares'):04d}"
        if not await get_db().exemplares.find_one({"_id": codigo}):
            return codigo


async def adicionar_exemplar(isbn: str, codigo: str | None, localizacao: str | None = None) -> Exemplar:
    livro = await buscar_livro(isbn)
    exemplar = Exemplar(codigo=codigo or await _gerar_codigo(), isbn=livro.isbn, localizacao=localizacao)
    try:
        await get_db().exemplares.insert_one(para_doc(exemplar, "codigo"))
    except DuplicateKeyError:
        raise ErroNegocio(409, "exemplar_duplicado", "Já existe um exemplar com este código")
    # Um exemplar novo pode atender quem está na fila de reservas.
    from services import reserva_service
    await reserva_service.notificar_proximo(livro.isbn)
    return exemplar


async def listar_exemplares(isbn: str, incluir_emprestimo: bool = False) -> list[ExemplarDetalhe]:
    """Exemplares do livro. Com `incluir_emprestimo`, diz quem está com cada um (só bibliotecário)."""
    livro = await buscar_livro(isbn)
    db = get_db()
    docs = await db.exemplares.find({"isbn": livro.isbn}).sort("_id").to_list()
    exemplares = [ExemplarDetalhe.model_validate(de_doc(d, "codigo")) for d in docs]
    if incluir_emprestimo:
        abertos = await db.emprestimos.find(
            {"exemplar_codigo": {"$in": [e.codigo for e in exemplares]}, "data_devolucao": None}
        ).to_list()
        nomes = await nomes_por_id({e["cliente_id"] for e in abertos})
        por_codigo = {e["exemplar_codigo"]: e for e in abertos}
        for exemplar in exemplares:
            if emp := por_codigo.get(exemplar.codigo):
                exemplar.emprestimo_atual = EmprestimoAtual(
                    emprestimo_id=emp["_id"],
                    cliente_id=emp["cliente_id"],
                    cliente_nome=nomes.get(emp["cliente_id"], ""),
                    data_prevista=emp["data_prevista"],
                )
    return exemplares


async def buscar_exemplar(codigo: str) -> Exemplar:
    doc = await get_db().exemplares.find_one({"_id": codigo})
    if doc is None:
        raise NaoEncontrado("exemplar")
    return Exemplar.model_validate(de_doc(doc, "codigo"))


async def consultar_exemplar(codigo: str) -> ExemplarComLivro:
    """Exemplar com título e autor, para a tela de empréstimo."""
    exemplar = await buscar_exemplar(codigo)
    livro = await buscar_livro(exemplar.isbn)
    return ExemplarComLivro(**exemplar.model_dump(), titulo=livro.titulo, autor=livro.autor)


async def atualizar_exemplar(codigo: str, dados: ExemplarAtualizacao) -> Exemplar:
    exemplar = await buscar_exemplar(codigo)
    if "localizacao" in dados.model_fields_set:
        await get_db().exemplares.update_one({"_id": codigo}, {"$set": {"localizacao": dados.localizacao}})
        exemplar.localizacao = dados.localizacao
    if dados.status is not None and dados.status != exemplar.status:
        exemplar = await alterar_status_exemplar(codigo, dados.status)
    return exemplar


async def alterar_status_exemplar(codigo: str, status: StatusExemplar) -> Exemplar:
    """Troca entre disponível e indisponível. "Emprestado" só muda por empréstimo/devolução."""
    exemplar = await buscar_exemplar(codigo)
    if StatusExemplar.EMPRESTADO in (status, exemplar.status):
        raise ErroNegocio(
            409, "status_controlado_por_emprestimo",
            "O status 'emprestado' só muda ao registrar empréstimo ou devolução",
        )
    await get_db().exemplares.update_one({"_id": codigo}, {"$set": {"status": status}})
    exemplar.status = status
    if exemplar.estaDisponivel():
        from services import reserva_service
        await reserva_service.notificar_proximo(exemplar.isbn)
    return exemplar


async def remover_exemplar(codigo: str) -> None:
    exemplar = await buscar_exemplar(codigo)
    if exemplar.status == StatusExemplar.EMPRESTADO:
        raise ErroNegocio(409, "exemplar_emprestado", "Exemplar está emprestado")
    await get_db().exemplares.delete_one({"_id": codigo})
