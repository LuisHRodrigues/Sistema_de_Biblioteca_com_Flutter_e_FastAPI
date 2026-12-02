from fastapi import APIRouter, status

from core.security import BibliotecarioAtual
from models.cliente import Cliente
from models.multa import Multa
from schemas.cliente import ClienteAtualizacao, ClienteEntrada
from schemas.emprestimo import EmprestimoSaida
from services import cliente_service, emprestimo_service, multa_service

router = APIRouter(prefix="/clientes", tags=["Clientes (bibliotecário)"])


@router.post("", response_model=Cliente, status_code=status.HTTP_201_CREATED)
async def criar(dados: ClienteEntrada, _: BibliotecarioAtual):
    return await cliente_service.criar(dados)


@router.get("", response_model=list[Cliente])
async def listar(_: BibliotecarioAtual, busca: str | None = None):
    return await cliente_service.listar(busca)


@router.get("/{id}", response_model=Cliente)
async def detalhar(id: int, _: BibliotecarioAtual):
    return await cliente_service.buscar(id)


@router.patch("/{id}", response_model=Cliente)
async def atualizar(id: int, dados: ClienteAtualizacao, _: BibliotecarioAtual):
    return await cliente_service.atualizar(id, dados)


@router.delete("/{id}", status_code=status.HTTP_204_NO_CONTENT)
async def remover(id: int, _: BibliotecarioAtual):
    await cliente_service.remover(id)


@router.get("/{id}/multas", response_model=list[Multa])
async def multas(id: int, _: BibliotecarioAtual, pendentes: bool = False):
    await cliente_service.buscar(id)
    return await multa_service.listar(id, apenas_pendentes=pendentes)


@router.get("/{id}/emprestimos", response_model=list[EmprestimoSaida])
async def emprestimos(id: int, _: BibliotecarioAtual, abertos: bool = False):
    await cliente_service.buscar(id)
    return [emprestimo_service.saida(e) for e in await emprestimo_service.listar(id, abertos)]
