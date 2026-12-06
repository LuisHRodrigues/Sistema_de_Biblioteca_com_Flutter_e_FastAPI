"""Buscas em lote para completar as respostas (título do livro, nome do cliente).

Uma consulta para a lista inteira, não uma por item.
"""
from core.database import de_doc, get_db
from models.livro import Livro


async def livros_por_isbn(isbns: set[str]) -> dict[str, Livro]:
    docs = await get_db().livros.find({"_id": {"$in": list(isbns)}}).to_list()
    return {d["_id"]: Livro.model_validate(de_doc(d, "isbn")) for d in docs}


async def nomes_por_id(ids: set[int]) -> dict[int, str]:
    docs = await get_db().usuarios.find({"_id": {"$in": list(ids)}}, {"nome": 1}).to_list()
    return {d["_id"]: d["nome"] for d in docs}
