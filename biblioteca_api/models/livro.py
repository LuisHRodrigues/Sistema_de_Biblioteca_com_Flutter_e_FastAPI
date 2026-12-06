from typing import Any

from pydantic import BaseModel, Field, field_validator, model_validator


def isbn_valido(isbn: str) -> str:
    """Valida o dígito verificador do ISBN-13 e o devolve só com dígitos.

    Assim, com ou sem hífens, é o mesmo livro no banco.
    """
    digitos = isbn.replace("-", "")
    if len(digitos) != 13:
        raise ValueError("ISBN-13 deve ter 13 dígitos")
    soma = sum(int(d) * (1 if i % 2 == 0 else 3) for i, d in enumerate(digitos[:12]))
    if (10 - soma % 10) % 10 != int(digitos[12]):
        raise ValueError("Dígito verificador do ISBN inválido")
    return digitos


class Livro(BaseModel):
    isbn: str = Field(
        pattern=r"^97[89]-?\d{1,5}-?\d{1,7}-?\d{1,6}-?\d$",
        description="ISBN-13 com prefixo 978 ou 979, hífens opcionais",
        examples=["978-85-359-0277-8"],
        title="ISBN"
    )
    titulo: str = Field(min_length=1)
    autor: str = Field(min_length=1)
    editora: str = Field(min_length=1)
    ano: int = Field(ge=1, le=9999)
    capa_url: str | None = Field(default=None, description="Imagem da capa, buscada na Open Library")
    isbn_formatado: str | None = Field(
        default=None, description="ISBN como foi digitado (com hífens), só para exibição"
    )

    # Guarda o ISBN como foi digitado, antes de validar_isbn tirar os hífens.
    @model_validator(mode="before")
    @classmethod
    def guardar_formato_do_isbn(cls, dados: Any) -> Any:
        if isinstance(dados, dict) and dados.get("isbn") and not dados.get("isbn_formatado"):
            dados = {**dados, "isbn_formatado": dados["isbn"]}
        return dados

    @field_validator("isbn")
    @classmethod
    def validar_isbn(cls, valor: str) -> str:
        return isbn_valido(valor)
