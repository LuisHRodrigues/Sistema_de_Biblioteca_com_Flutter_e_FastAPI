from pydantic import BaseModel

from models.emprestimo import Emprestimo
from models.multa import Multa
from schemas.reserva import ReservaSaida


class EmprestimoEntrada(BaseModel):
    cliente_id: int
    exemplar_codigo: str


class EmprestimoSaida(Emprestimo):
    dias_atraso: int
    titulo: str
    autor: str
    capa_url: str | None = None
    cliente_nome: str


class MultaSaida(Multa):
    titulo: str
    dias_atraso: int


class DevolucaoSaida(BaseModel):
    emprestimo: EmprestimoSaida
    multa: MultaSaida | None = None
    reserva_notificada: ReservaSaida | None = None


class DevolucaoPrevista(EmprestimoSaida):
    tem_fila: bool


class Painel(BaseModel):
    emprestimos_ativos: int
    em_atraso: int
    reservas_na_fila: int
    multas_pendentes: int
    devolucoes_hoje: list[DevolucaoPrevista]


class Regras(BaseModel):
    prazo_emprestimo_dias: int
    max_renovacoes: int
    multa_por_dia: float
