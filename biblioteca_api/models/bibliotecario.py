from pydantic import Field, computed_field

from models.usuario import Usuario


class Bibliotecario(Usuario):
    matricula: str = Field(min_length=1)

    @computed_field
    @property
    def tipo(self) -> str:
        return "bibliotecario"
