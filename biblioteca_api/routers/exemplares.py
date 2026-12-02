from fastapi import APIRouter, status

from core.security import BibliotecarioAtual
from models.exemplar import Exemplar
from schemas.acervo import ExemplarStatusEntrada
from schemas.emprestimo import DevolucaoSaida
from services import acervo_service, emprestimo_service

router = APIRouter(prefix="/exemplares", tags=["Acervo"])


@router.patch("/{codigo}", response_model=Exemplar)
async def alterar_status(codigo: str, dados: ExemplarStatusEntrada, _: BibliotecarioAtual):
    return await acervo_service.alterar_status_exemplar(codigo, dados.status)


@router.delete("/{codigo}", status_code=status.HTTP_204_NO_CONTENT)
async def remover(codigo: str, _: BibliotecarioAtual):
    await acervo_service.remover_exemplar(codigo)


@router.patch("/{codigo}/devolver", response_model=DevolucaoSaida)
async def devolver_pelo_codigo(codigo: str, _: BibliotecarioAtual):
    """Devolução lendo o código do exemplar, sem precisar saber o id do empréstimo."""
    return await emprestimo_service.devolver_por_exemplar(codigo)
