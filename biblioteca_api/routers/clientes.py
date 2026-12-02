from fastapi import APIRouter, status

from core.security import BibliotecarioAtual
from models.cliente import Cliente
from schemas.cliente import ClienteAtualizacao, ClienteEntrada, ClienteResumo
from schemas.emprestimo import EmprestimoSaida, MultaSaida
from services import cliente_service, emprestimo_service, multa_service

router = APIRouter(prefix="/clientes", tags=["Clientes (bibliotecário)"])


@router.post("", response_model=Cliente, status_code=status.HTTP_201_CREATED)
async def criar(dados: ClienteEntrada, _: BibliotecarioAtual):
    return await cliente_service.criar(dados)


@router.get("", response_model=list[ClienteResumo])
async def listar(_: BibliotecarioAtual, busca: str | None = None):
    """Clientes com a situação atual: empréstimos, atrasos, reservas e multas."""
    return await cliente_service.resumos(await cliente_service.listar(busca))


@router.get("/{id}", response_model=ClienteResumo)
async def detalhar(id: int, _: BibliotecarioAtual):
    [resumo] = await cliente_service.resumos([await cliente_service.buscar(id)])
    return resumo


@router.patch("/{id}", response_model=Cliente)
async def atualizar(id: int, dados: ClienteAtualizacao, _: BibliotecarioAtual):
    return await cliente_service.atualizar(id, dados)


@router.delete("/{id}", status_code=status.HTTP_204_NO_CONTENT)
async def remover(id: int, _: BibliotecarioAtual):
    await cliente_service.remover(id)


@router.get("/{id}/multas", response_model=list[MultaSaida])
async def multas(id: int, _: BibliotecarioAtual, pendentes: bool = False):
    await cliente_service.buscar(id)
    return await multa_service.saidas(await multa_service.listar(id, apenas_pendentes=pendentes))


@router.get("/{id}/emprestimos", response_model=list[EmprestimoSaida])
async def emprestimos(id: int, _: BibliotecarioAtual, abertos: bool = False):
    await cliente_service.buscar(id)
    return await emprestimo_service.saidas(await emprestimo_service.listar(id, abertos))
