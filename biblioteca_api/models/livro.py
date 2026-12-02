from pydantic import BaseModel, Field

class Livro(BaseModel):
    isbn: str = Field(
        pattern=r"^97[89]-?\d{1,5}-?\d{1,7}-?\d{1,6}-?\d$",
        description="ISBN-13 com prefixo 978 ou 979, hífens opcionais",
        examples=["978-85-359-0277-8"],
        title="ISBN"
    )
    titulo: str
    autor: str
    editora: str
    ano: int