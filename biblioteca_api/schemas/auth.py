from typing import Literal

from pydantic import BaseModel, EmailStr, Field

from models.bibliotecario import Bibliotecario
from models.cliente import Cliente


class LoginEntrada(BaseModel):
    email: EmailStr
    senha: str = Field(min_length=1)


class LoginSaida(BaseModel):
    access_token: str
    token_type: Literal["bearer"] = "bearer"
    tipo: Literal["cliente", "bibliotecario"]
    usuario: Cliente | Bibliotecario


class RecuperarSenhaEntrada(BaseModel):
    email: EmailStr


class RedefinirSenhaEntrada(BaseModel):
    token: str
    nova_senha: str = Field(min_length=6, max_length=72)
