from core.database import de_doc, get_db, para_doc, proximo_id
from core.datas import hoje
from core.erros import ErroNegocio, NaoEncontrado
from models.emprestimo import Emprestimo
from models.multa import Multa
from schemas.emprestimo import MultaSaida
from services.consultas import livros_por_isbn


async def saidas(multas: list[Multa]) -> list[MultaSaida]:
    """Multas com o título do livro e os dias de atraso."""
    docs = await get_db().emprestimos.find({"_id": {"$in": [m.emprestimo_id for m in multas]}}).to_list()
    emprestimos = {d["_id"]: Emprestimo.model_validate(de_doc(d)) for d in docs}
    livros = await livros_por_isbn({e.isbn for e in emprestimos.values()})
    resultado = []
    for m in multas:
        emp = emprestimos.get(m.emprestimo_id)
        livro = livros.get(emp.isbn) if emp else None
        resultado.append(MultaSaida(
            **m.model_dump(),
            titulo=livro.titulo if livro else "",
            dias_atraso=emp.calcularAtraso(hoje()) if emp else 0,
        ))
    return resultado


async def pendentes(cliente_id: int) -> list[Multa]:
    """«include» Verificar multa: multas ainda não pagas."""
    return await listar(cliente_id, apenas_pendentes=True)


async def listar(cliente_id: int, apenas_pendentes: bool = False) -> list[Multa]:
    filtro: dict = {"cliente_id": cliente_id}
    if apenas_pendentes:
        filtro["paga"] = False
    docs = await get_db().multas.find(filtro).sort("_id", -1).to_list()
    return [Multa.model_validate(de_doc(d)) for d in docs]


async def criar(emprestimo_id: int, cliente_id: int, valor: float) -> Multa:
    """«extend» Aplicar multa por devolução atrasada."""
    multa = Multa(
        id=await proximo_id("multas"),
        emprestimo_id=emprestimo_id,
        cliente_id=cliente_id,
        valor=round(valor, 2),
    )
    await get_db().multas.insert_one(para_doc(multa))
    return multa


async def regularizar(id: int) -> Multa:
    """Caso de uso "Regularizar multa": registra o pagamento no balcão."""
    doc = await get_db().multas.find_one({"_id": id})
    if doc is None:
        raise NaoEncontrado("multa")
    multa = Multa.model_validate(de_doc(doc))
    try:
        multa.pagar(hoje())
    except ValueError as erro:
        raise ErroNegocio(409, "multa_ja_paga", str(erro))
    await get_db().multas.update_one(
        {"_id": id},
        {"$set": {"paga": True, "data_pagamento": multa.data_pagamento.isoformat()}},
    )
    return multa
