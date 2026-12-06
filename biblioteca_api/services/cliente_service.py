import re
from datetime import date

from pymongo.errors import DuplicateKeyError

from core.database import get_db, proximo_id
from core.datas import hoje
from core.erros import ErroNegocio, NaoEncontrado
from models.cliente import Cliente
from models.usuario import Usuario
from models.reserva import STATUS_RESERVA_EM_ABERTO, StatusReserva
from schemas.cliente import ClienteAtualizacao, ClienteEntrada, ClienteResumo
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


async def resumos(clientes: list[Cliente]) -> list[ClienteResumo]:
    """Empréstimos, atrasos, reservas e multas de cada cliente.

    Busca tudo em lote, não cliente a cliente.
    """
    db = get_db()
    ids = [c.id for c in clientes]
    hoje_iso = hoje().isoformat()
    emprestimos = await db.emprestimos.find(
        {"cliente_id": {"$in": ids}, "data_devolucao": None}, {"cliente_id": 1, "data_prevista": 1}
    ).to_list()
    reservas = await (await db.reservas.aggregate([
        {"$match": {"cliente_id": {"$in": ids}, "status": {"$in": list(STATUS_RESERVA_EM_ABERTO)}}},
        {"$group": {"_id": "$cliente_id", "n": {"$sum": 1}}},
    ])).to_list()
    multas = await (await db.multas.aggregate([
        {"$match": {"cliente_id": {"$in": ids}, "paga": False}},
        {"$group": {"_id": "$cliente_id", "n": {"$sum": 1}, "total": {"$sum": "$valor"}}},
    ])).to_list()
    n_reservas = {r["_id"]: r["n"] for r in reservas}
    por_multa = {m["_id"]: m for m in multas}

    resultado = []
    for c in clientes:
        do_cliente = [e for e in emprestimos if e["cliente_id"] == c.id]
        atrasos = [
            (hoje() - date.fromisoformat(e["data_prevista"])).days
            for e in do_cliente if e["data_prevista"] < hoje_iso
        ]
        multa = por_multa.get(c.id, {})
        resultado.append(ClienteResumo(
            **c.model_dump(exclude={"tipo"}),
            senha_hash=c.senha_hash,
            emprestimos_ativos=len(do_cliente),
            emprestimos_atrasados=len(atrasos),
            maior_atraso_dias=max(atrasos, default=0),
            reservas_ativas=n_reservas.get(c.id, 0),
            multas_pendentes=multa.get("n", 0),
            multas_pendentes_total=round(multa.get("total", 0.0), 2),
        ))
    return resultado
