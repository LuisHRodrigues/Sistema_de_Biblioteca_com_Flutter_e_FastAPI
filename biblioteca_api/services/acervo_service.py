import re

from pymongo.errors import DuplicateKeyError

from core.database import de_doc, get_db, para_doc
from core.erros import ErroNegocio, NaoEncontrado
from models.exemplar import Exemplar, StatusExemplar
from models.livro import Livro, isbn_valido
from schemas.acervo import LivroComDisponibilidade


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


async def consultar_acervo(busca: str | None = None) -> list[LivroComDisponibilidade]:
    filtro: dict = {}
    if busca:
        termo = {"$regex": re.escape(busca), "$options": "i"}
        filtro["$or"] = [{"titulo": termo}, {"autor": termo}, {"_id": termo}]
    docs = await get_db().livros.find(filtro).sort("titulo").to_list()
    contagem = await _contagem_exemplares([d["_id"] for d in docs])
    resultado = []
    for doc in docs:
        total, disponiveis = contagem.get(doc["_id"], (0, 0))
        resultado.append(LivroComDisponibilidade(
            **de_doc(doc, "isbn"), total_exemplares=total, exemplares_disponiveis=disponiveis
        ))
    return resultado


async def detalhar_livro(isbn: str) -> LivroComDisponibilidade:
    livro = await buscar_livro(isbn)
    total, disponiveis = (await _contagem_exemplares([livro.isbn])).get(livro.isbn, (0, 0))
    return LivroComDisponibilidade(
        **livro.model_dump(), total_exemplares=total, exemplares_disponiveis=disponiveis
    )


async def contar_disponiveis(isbn: str) -> int:
    return await get_db().exemplares.count_documents(
        {"isbn": isbn, "status": StatusExemplar.DISPONIVEL}
    )


# ---- Gerenciar exemplares ---------------------------------------------------

async def adicionar_exemplar(isbn: str, codigo: str) -> Exemplar:
    livro = await buscar_livro(isbn)
    exemplar = Exemplar(codigo=codigo, isbn=livro.isbn)
    try:
        await get_db().exemplares.insert_one(para_doc(exemplar, "codigo"))
    except DuplicateKeyError:
        raise ErroNegocio(409, "exemplar_duplicado", "Já existe um exemplar com este código")
    # Um exemplar novo pode atender quem está na fila de reservas.
    from services import reserva_service
    await reserva_service.notificar_proximo(livro.isbn)
    return exemplar


async def listar_exemplares(isbn: str) -> list[Exemplar]:
    livro = await buscar_livro(isbn)
    docs = await get_db().exemplares.find({"isbn": livro.isbn}).sort("_id").to_list()
    return [Exemplar.model_validate(de_doc(d, "codigo")) for d in docs]


async def buscar_exemplar(codigo: str) -> Exemplar:
    doc = await get_db().exemplares.find_one({"_id": codigo})
    if doc is None:
        raise NaoEncontrado("exemplar")
    return Exemplar.model_validate(de_doc(doc, "codigo"))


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
