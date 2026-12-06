from fastapi import APIRouter

from core.security import ClienteAtual
from schemas.emprestimo import EmprestimoSaida, MultaSaida
from schemas.reserva import ReservaSaida
from services import emprestimo_service, multa_service, reserva_service

router = APIRouter(prefix="/me", tags=["Minha conta (cliente)"])


@router.get("/emprestimos", response_model=list[EmprestimoSaida])
async def historico(cliente: ClienteAtual, abertos: bool = False):
    """Caso de uso "Consultar histórico" do cliente logado."""
    return await emprestimo_service.saidas(await emprestimo_service.listar(cliente.id, abertos))


@router.get("/reservas", response_model=list[ReservaSaida])
async def minhas_reservas(cliente: ClienteAtual):
    return await reserva_service.listar_do_cliente(cliente.id)


@router.get("/multas", response_model=list[MultaSaida])
async def minhas_multas(cliente: ClienteAtual, pendentes: bool = False):
    """Caso de uso "Consultar multas" do cliente logado."""
    return await multa_service.saidas(await multa_service.listar(cliente.id, apenas_pendentes=pendentes))
