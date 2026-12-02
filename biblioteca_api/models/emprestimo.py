from datetime import date

from pydantic import BaseModel, Field


class Emprestimo(BaseModel):
    id: int
    cliente_id: int
    bibliotecario_id: int
    exemplar_codigo: str
    isbn: str = Field(description="Livro do exemplar, guardado para consultar a fila de reservas")
    data_emprestimo: date
    data_prevista: date
    data_devolucao: date | None = None
    renovacoes: int = 0

    @property
    def aberto(self) -> bool:
        return self.data_devolucao is None

    def calcularAtraso(self, referencia: date) -> int:
        """Dias de atraso. Usa a data de devolução se já devolvido; senão, `referencia`."""
        fim = self.data_devolucao or referencia
        return max(0, (fim - self.data_prevista).days)
