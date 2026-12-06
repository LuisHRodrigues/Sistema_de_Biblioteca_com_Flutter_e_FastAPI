from datetime import date
from enum import StrEnum

from pydantic import BaseModel


class StatusReserva(StrEnum):
    ATIVA = "ativa"            # esperando na fila
    NOTIFICADA = "notificada"  # exemplar separado, cliente avisado
    ATENDIDA = "atendida"      # cliente pegou o livro
    CANCELADA = "cancelada"    # cliente ou bibliotecário desistiu


# Status que ainda ocupam lugar na fila
STATUS_RESERVA_EM_ABERTO = (StatusReserva.ATIVA, StatusReserva.NOTIFICADA)


class Reserva(BaseModel):
    id: int
    cliente_id: int
    isbn: str
    data_reserva: date
    status: StatusReserva = StatusReserva.ATIVA
    data_notificacao: date | None = None

    def cancelar(self) -> None:
        if self.status not in STATUS_RESERVA_EM_ABERTO:
            raise ValueError(f"Reserva {self.status} não pode ser cancelada")
        self.status = StatusReserva.CANCELADA
