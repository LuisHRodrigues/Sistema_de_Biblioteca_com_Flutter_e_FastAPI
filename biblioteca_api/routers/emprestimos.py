from fastapi import APIRouter, status

from core.security import BibliotecarioAtual, ClienteAtual
from schemas.emprestimo import DevolucaoSaida, EmprestimoEntrada, EmprestimoSaida
from services import emprestimo_service

router = APIRouter(prefix="/emprestimos", tags=["Empréstimos"])


@router.post(
    "", response_model=EmprestimoSaida, status_code=status.HTTP_201_CREATED,
    responses={409: {"description": "cliente_com_multa, exemplar_indisponivel ou exemplar_reservado"}},
)
async def realizar(dados: EmprestimoEntrada, bibliotecario: BibliotecarioAtual):
    emprestimo = await emprestimo_service.realizar(dados.cliente_id, dados.exemplar_codigo, bibliotecario.id)
    return await emprestimo_service.saida(emprestimo)


@router.get("", response_model=list[EmprestimoSaida])
async def listar(_: BibliotecarioAtual, cliente_id: int | None = None, abertos: bool = False):
    return await emprestimo_service.saidas(await emprestimo_service.listar(cliente_id, abertos))


@router.patch(
    "/{id}/renovar", response_model=EmprestimoSaida,
    responses={422: {"description": "Motivo da recusa em detail.codigo / detail.mensagem"}},
)
async def renovar(id: int, cliente: ClienteAtual):
    return await emprestimo_service.saida(await emprestimo_service.renovar(id, cliente.id))


@router.patch("/{id}/devolver", response_model=DevolucaoSaida)
async def devolver(id: int, _: BibliotecarioAtual):
    return await emprestimo_service.devolver(id)
