from pydantic import BaseModel

from models.emprestimo import Emprestimo
from models.multa import Multa
from models.reserva import Reserva


class EmprestimoEntrada(BaseModel):
    cliente_id: int
    exemplar_codigo: str


class EmprestimoSaida(Emprestimo):
    dias_atraso: int


class DevolucaoSaida(BaseModel):
    emprestimo: EmprestimoSaida
    multa: Multa | None = None
    reserva_notificada: Reserva | None = None
