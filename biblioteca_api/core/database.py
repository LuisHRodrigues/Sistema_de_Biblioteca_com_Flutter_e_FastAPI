from typing import Any

from pydantic import BaseModel
from pymongo import ASCENDING, AsyncMongoClient, ReturnDocument
from pymongo.asynchronous.database import AsyncDatabase

from core.config import settings

_cliente: AsyncMongoClient | None = None


async def conectar() -> None:
    global _cliente
    _cliente = AsyncMongoClient(settings.mongo_url, tz_aware=True)
    await criar_indices()


async def desconectar() -> None:
    global _cliente
    if _cliente is not None:
        await _cliente.close()
        _cliente = None


def get_db() -> AsyncDatabase:
    if _cliente is None:
        raise RuntimeError("Banco não conectado")
    return _cliente[settings.mongo_db]


async def criar_indices() -> None:
    db = get_db()
    await db.usuarios.create_index("email", unique=True)
    await db.usuarios.create_index(
        "cpf", unique=True, partialFilterExpression={"tipo": "cliente"}
    )
    await db.usuarios.create_index(
        "matricula", unique=True, partialFilterExpression={"tipo": "bibliotecario"}
    )
    await db.exemplares.create_index("isbn")
    await db.emprestimos.create_index([("cliente_id", ASCENDING), ("data_devolucao", ASCENDING)])
    await db.emprestimos.create_index("exemplar_codigo")
    await db.reservas.create_index([("isbn", ASCENDING), ("status", ASCENDING), ("_id", ASCENDING)])
    await db.multas.create_index([("cliente_id", ASCENDING), ("paga", ASCENDING)])


async def proximo_id(nome: str) -> int:
    """Gera ids inteiros sequenciais (o diagrama usa `int id`) com um contador atômico."""
    doc = await get_db().contadores.find_one_and_update(
        {"_id": nome},
        {"$inc": {"seq": 1}},
        upsert=True,
        return_document=ReturnDocument.AFTER,
    )
    return doc["seq"]


def para_doc(modelo: BaseModel, chave: str = "id") -> dict[str, Any]:
    """Modelo -> documento Mongo. A chave do modelo vira o `_id` do documento.

    mode="json" transforma `date` em texto ISO (AAAA-MM-DD), que o Mongo
    compara corretamente em ordem cronológica.
    """
    doc = modelo.model_dump(mode="json")
    doc["_id"] = doc.pop(chave)
    return doc


def de_doc(doc: dict[str, Any], chave: str = "id") -> dict[str, Any]:
    """Documento Mongo -> dict pronto para validar no modelo."""
    doc = dict(doc)
    doc[chave] = doc.pop("_id")
    return doc
