from pydantic import BaseModel

from models.reserva import Reserva


class ReservaEntrada(BaseModel):
    isbn: str


class ReservaSaida(BaseModel):
    reserva: Reserva
    posicao: int | None = None  # posição na fila (só para reservas ativas)
    titulo: str
    autor: str
    cliente_nome: str
