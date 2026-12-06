from enum import StrEnum

from pydantic import BaseModel, Field


class StatusExemplar(StrEnum):
    DISPONIVEL = "disponível"
    EMPRESTADO = "emprestado"
    INDISPONIVEL = "indisponível"  # fora de circulação (manutenção, extravio)


class Exemplar(BaseModel):
    codigo: str = Field(
        pattern=r"^[A-Z]{2}-\d{4}$",
        description="Código do exemplar no formato XX-0000, onde X é uma letra maiúscula e 0 é um dígito",
        examples=["AB-1234"],
        title="Código do Exemplar"
    )
    isbn: str = Field(description="ISBN do livro ao qual o exemplar pertence")
    status: StatusExemplar = StatusExemplar.DISPONIVEL
    localizacao: str | None = Field(default=None, examples=["Estante B3"])

    def estaDisponivel(self) -> bool:
        if self.status.lower() == "disponível":
            return True
        return False
