from pydantic import Field, computed_field, field_validator

from models.usuario import Usuario


def cpf_valido(cpf: str) -> str:
    """Confere os dois dígitos verificadores e devolve o CPF só com números."""
    digitos = "".join(c for c in cpf if c.isdigit())
    if len(digitos) != 11 or digitos == digitos[0] * 11:
        raise ValueError("CPF inválido")
    for tamanho in (9, 10):
        soma = sum(int(d) * peso for d, peso in zip(digitos[:tamanho], range(tamanho + 1, 1, -1)))
        dv = (soma * 10) % 11 % 10
        if dv != int(digitos[tamanho]):
            raise ValueError("CPF inválido")
    return digitos


class Cliente(Usuario):
    cpf: str = Field(examples=["529.982.247-25"])
    telefone: str = Field(min_length=8, examples=["(11) 98765-4321"])

    @computed_field
    @property
    def tipo(self) -> str:
        return "cliente"

    @field_validator("cpf")
    @classmethod
    def validar_cpf(cls, valor: str) -> str:
        return cpf_valido(valor)
