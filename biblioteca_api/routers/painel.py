from fastapi import APIRouter

from core.config import settings
from core.security import BibliotecarioAtual
from schemas.emprestimo import Painel, Regras
from services import emprestimo_service

router = APIRouter(tags=["Painel"])


@router.get("/painel", response_model=Painel)
async def painel(_: BibliotecarioAtual):
    """Resumo para a tela inicial do bibliotecário."""
    return await emprestimo_service.painel()


@router.get("/config", response_model=Regras)
async def regras():
    """Regras de negócio que o app precisa mostrar (prazo, renovações, valor da multa)."""
    return Regras(
        prazo_emprestimo_dias=settings.prazo_emprestimo_dias,
        max_renovacoes=settings.max_renovacoes,
        multa_por_dia=settings.multa_por_dia,
    )
