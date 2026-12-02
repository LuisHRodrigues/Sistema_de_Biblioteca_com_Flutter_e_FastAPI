from fastapi import APIRouter, status

from core.security import ClienteAtual, UsuarioAtual
from models.bibliotecario import Bibliotecario
from models.reserva import Reserva
from schemas.reserva import ReservaEntrada, ReservaSaida
from services import reserva_service

router = APIRouter(prefix="/reservas", tags=["Reservas"])


@router.post(
    "", response_model=ReservaSaida, status_code=status.HTTP_201_CREATED,
    responses={409: {"description": "livro_disponivel ou reserva_duplicada"}},
)
async def reservar(dados: ReservaEntrada, cliente: ClienteAtual):
    return await reserva_service.reservar(cliente.id, dados.isbn)


@router.patch("/{id}/cancelar", response_model=Reserva)
async def cancelar(id: int, usuario: UsuarioAtual):
    """O cliente cancela as próprias reservas; o bibliotecário pode cancelar qualquer uma."""
    dono = None if isinstance(usuario, Bibliotecario) else usuario.id
    return await reserva_service.cancelar(id, dono)
