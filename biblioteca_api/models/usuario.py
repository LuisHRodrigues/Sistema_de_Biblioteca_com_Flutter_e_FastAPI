from abc import ABC, abstractmethod
from typing import Any, Self

import bcrypt
from pydantic import BaseModel, EmailStr, Field


class Usuario(ABC, BaseModel):
    id: int
    nome: str = Field(min_length=1)
    email: EmailStr
    # Guarda só o hash
    # exclude=True impede que o hash apareça ao serializar (ex.: respostas da API).
    senha_hash: str = Field(exclude=True)

    @staticmethod
    def gerar_hash(senha: str) -> str:
        """Gera o hash bcrypt (com salt aleatório) de uma senha em texto puro."""
        return bcrypt.hashpw(senha.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")

    @property
    @abstractmethod
    def tipo(self) -> str:
        """Cada subclasse diz qual tipo de usuário é ("cliente" ou "bibliotecario")."""
        ...

    @classmethod
    def criar(cls, senha: str, **dados: Any) -> Self:
        """Cria o usuário a partir da senha em texto puro, já guardando o hash.

        `dados` recebe os demais campos, inclusive os das subclasses
        (ex.: cpf e telefone do Cliente).
        """
        return cls(senha_hash=cls.gerar_hash(senha), **dados)

    def para_doc(self) -> dict[str, Any]:
        """Documento para o Mongo. Inclui o hash, que fica fora do model_dump."""
        doc = self.model_dump(mode="json")
        doc["_id"] = doc.pop("id")
        doc["senha_hash"] = self.senha_hash
        return doc

    def fazerLogin(self, email: str, senha: str) -> bool:
        if self.email != email:
            return False
        try:
            return bcrypt.checkpw(senha.encode("utf-8"), self.senha_hash.encode("utf-8"))
        except ValueError:
            # bcrypt rejeita senhas com mais de 72 bytes ou hash inválido
            return False
