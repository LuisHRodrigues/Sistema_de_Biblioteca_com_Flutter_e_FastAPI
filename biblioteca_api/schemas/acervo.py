from datetime import date

from pydantic import BaseModel, Field

from models.exemplar import Exemplar, StatusExemplar
from models.livro import Livro


class LivroComDisponibilidade(Livro):
    total_exemplares: int
    exemplares_disponiveis: int
    reservas_na_fila: int = Field(description="Reservas em aberto (ativas ou notificadas)")


class ExemplarEntrada(BaseModel):
    codigo: str | None = Field(
        default=None, pattern=r"^[A-Z]{2}-\d{4}$", examples=["AB-1234"],
        description="Se não for informado, a API gera um código (EX-0001, EX-0002...)",
    )
    localizacao: str | None = Field(default=None, examples=["Estante B3"])


class ExemplarAtualizacao(BaseModel):
    """Só os campos enviados são alterados."""

    status: StatusExemplar | None = None
    localizacao: str | None = None


class EmprestimoAtual(BaseModel):
    emprestimo_id: int
    cliente_id: int
    cliente_nome: str
    data_prevista: date


class ExemplarDetalhe(Exemplar):
    emprestimo_atual: EmprestimoAtual | None = Field(
        default=None, description="Só é preenchido para bibliotecários"
    )


class ExemplarComLivro(Exemplar):
    titulo: str
    autor: str
