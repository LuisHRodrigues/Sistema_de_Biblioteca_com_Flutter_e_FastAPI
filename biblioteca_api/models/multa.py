from datetime import date

from pydantic import BaseModel, Field


class Multa(BaseModel):
    id: int
    emprestimo_id: int
    cliente_id: int
    valor: float = Field(gt=0)
    paga: bool = False
    data_pagamento: date | None = None

    def pagar(self, data: date) -> None:
        if self.paga:
            raise ValueError("Multa já está paga")
        self.paga = True
        self.data_pagamento = data
