from pydantic import BaseModel

from models.reserva import Reserva


class ReservaEntrada(BaseModel):
    isbn: str


class ReservaSaida(BaseModel):
    reserva: Reserva
    posicao: int | None = None  # posição na fila; None se não está ativa
    titulo: str
    autor: str
    capa_url: str | None = None
    cliente_nome: str
