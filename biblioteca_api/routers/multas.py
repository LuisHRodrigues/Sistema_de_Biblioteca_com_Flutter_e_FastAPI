from fastapi import APIRouter

from core.security import BibliotecarioAtual
from models.multa import Multa
from services import multa_service

router = APIRouter(prefix="/multas", tags=["Multas"])


@router.patch("/{id}/pagar", response_model=Multa)
async def regularizar(id: int, _: BibliotecarioAtual):
    """Caso de uso "Regularizar multa": registra o pagamento."""
    return await multa_service.regularizar(id)
