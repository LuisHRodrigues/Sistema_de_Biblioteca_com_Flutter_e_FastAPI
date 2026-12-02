from pydantic import BaseModel, EmailStr, Field, field_validator

from models.cliente import Cliente, cpf_valido


class ClienteEntrada(BaseModel):
    nome: str = Field(min_length=1)
    email: EmailStr
    senha: str = Field(min_length=6, max_length=72)
    cpf: str = Field(examples=["529.982.247-25"])
    telefone: str = Field(min_length=8)

    @field_validator("cpf")
    @classmethod
    def validar_cpf(cls, valor: str) -> str:
        return cpf_valido(valor)


class ClienteAtualizacao(BaseModel):
    """Todos os campos são opcionais: só o que vier é alterado."""

    nome: str | None = Field(default=None, min_length=1)
    email: EmailStr | None = None
    senha: str | None = Field(default=None, min_length=6, max_length=72)
    telefone: str | None = Field(default=None, min_length=8)


class ClienteResumo(Cliente):
    """Cliente com a situação atual, para listas do bibliotecário."""

    emprestimos_ativos: int
    emprestimos_atrasados: int
    maior_atraso_dias: int
    reservas_ativas: int
    multas_pendentes: int
    multas_pendentes_total: float
