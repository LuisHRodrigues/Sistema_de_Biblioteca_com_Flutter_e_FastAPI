from fastapi import APIRouter, status

from core.security import BibliotecarioAtual, UsuarioAtual
from models.bibliotecario import Bibliotecario
from models.exemplar import Exemplar
from models.livro import Livro
from schemas.acervo import ExemplarDetalhe, ExemplarEntrada, LivroComDisponibilidade
from schemas.reserva import ReservaSaida
from services import acervo_service, reserva_service

router = APIRouter(prefix="/livros", tags=["Acervo"])


@router.get("", response_model=list[LivroComDisponibilidade])
async def consultar_acervo(_: UsuarioAtual, busca: str | None = None):
    """Busca por título, autor ou ISBN. Mostra quantos exemplares estão disponíveis."""
    return await acervo_service.consultar_acervo(busca)


@router.post("", response_model=Livro, status_code=status.HTTP_201_CREATED)
async def cadastrar_livro(livro: Livro, _: BibliotecarioAtual):
    return await acervo_service.cadastrar_livro(livro)


@router.get("/{isbn}", response_model=LivroComDisponibilidade)
async def detalhar_livro(isbn: str, _: UsuarioAtual):
    return await acervo_service.detalhar_livro(isbn)


@router.get("/{isbn}/exemplares", response_model=list[ExemplarDetalhe])
async def listar_exemplares(isbn: str, usuario: UsuarioAtual):
    """Para bibliotecários, cada exemplar emprestado traz quem está com ele e até quando."""
    return await acervo_service.listar_exemplares(isbn, incluir_emprestimo=isinstance(usuario, Bibliotecario))


@router.post("/{isbn}/exemplares", response_model=Exemplar, status_code=status.HTTP_201_CREATED)
async def adicionar_exemplar(isbn: str, dados: ExemplarEntrada, _: BibliotecarioAtual):
    return await acervo_service.adicionar_exemplar(isbn, dados.codigo, dados.localizacao)


@router.get("/{isbn}/reservas", response_model=list[ReservaSaida])
async def fila_de_reservas(isbn: str, _: BibliotecarioAtual):
    return await reserva_service.fila(isbn)
