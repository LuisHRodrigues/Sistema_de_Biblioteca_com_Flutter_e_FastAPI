from pydantic import BaseModel, Field

from models.exemplar import StatusExemplar
from models.livro import Livro


class LivroComDisponibilidade(Livro):
    total_exemplares: int
    exemplares_disponiveis: int


class ExemplarEntrada(BaseModel):
    codigo: str = Field(pattern=r"^[A-Z]{2}-\d{4}$", examples=["AB-1234"])


class ExemplarStatusEntrada(BaseModel):
    status: StatusExemplar
