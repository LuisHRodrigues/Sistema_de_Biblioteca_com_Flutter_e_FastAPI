import re

from pymongo.errors import DuplicateKeyError

from core.database import get_db, proximo_id
from core.erros import ErroNegocio, NaoEncontrado
from models.cliente import Cliente
from models.usuario import Usuario
from models.reserva import STATUS_RESERVA_EM_ABERTO, StatusReserva
from schemas.cliente import ClienteAtualizacao, ClienteEntrada
from services.usuario_service import usuario_de_doc


def _erro_duplicado(erro: DuplicateKeyError) -> ErroNegocio:
    campo = "cpf" if "cpf" in str(erro) else "email"
    return ErroNegocio(409, f"{campo}_duplicado", f"Já existe um usuário com este {campo}")


async def criar(dados: ClienteEntrada) -> Cliente:
    cliente = Cliente.criar(
        senha=dados.senha,
        id=await proximo_id("usuarios"),
        nome=dados.nome,
        email=dados.email.lower(),
        cpf=dados.cpf,
        telefone=dados.telefone,
    )
    try:
        await get_db().usuarios.insert_one(cliente.para_doc())
    except DuplicateKeyError as erro:
        raise _erro_duplicado(erro)
    return cliente


async def listar(busca: str | None = None) -> list[Cliente]:
    filtro: dict = {"tipo": "cliente"}
    if busca:
        termo = {"$regex": re.escape(busca), "$options": "i"}
        filtro["$or"] = [{"nome": termo}, {"email": termo}, {"cpf": termo}]
    docs = await get_db().usuarios.find(filtro).sort("nome").to_list()
    return [usuario_de_doc(d) for d in docs]


async def buscar(id: int) -> Cliente:
    doc = await get_db().usuarios.find_one({"_id": id, "tipo": "cliente"})
    if doc is None:
        raise NaoEncontrado("cliente")
    return usuario_de_doc(doc)


async def atualizar(id: int, dados: ClienteAtualizacao) -> Cliente:
    await buscar(id)
    alteracoes = dados.model_dump(exclude_unset=True, exclude={"senha"})
    if "email" in alteracoes:
        alteracoes["email"] = alteracoes["email"].lower()
    if dados.senha:
        alteracoes["senha_hash"] = Usuario.gerar_hash(dados.senha)
    if alteracoes:
        try:
            await get_db().usuarios.update_one({"_id": id}, {"$set": alteracoes})
        except DuplicateKeyError as erro:
            raise _erro_duplicado(erro)
    return await buscar(id)


async def remover(id: int) -> None:
    await buscar(id)
    db = get_db()
    if await db.emprestimos.find_one({"cliente_id": id, "data_devolucao": None}):
        raise ErroNegocio(409, "cliente_com_emprestimo", "Cliente tem empréstimos em aberto")
    if await db.multas.find_one({"cliente_id": id, "paga": False}):
        raise ErroNegocio(409, "cliente_com_multa", "Cliente tem multas pendentes")
    await db.reservas.update_many(
        {"cliente_id": id, "status": {"$in": list(STATUS_RESERVA_EM_ABERTO)}},
        {"$set": {"status": StatusReserva.CANCELADA}},
    )
    await db.usuarios.delete_one({"_id": id})
