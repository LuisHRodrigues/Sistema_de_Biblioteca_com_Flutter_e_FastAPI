from abc import ABC, abstractmethod
from typing import Any, Self

import bcrypt
from pydantic import BaseModel, EmailStr, Field


class Usuario(ABC, BaseModel):
    id: int
    nome: str = Field(min_length=1)
    email: EmailStr
    # Só o hash da senha. exclude=True o esconde das respostas da API.
    senha_hash: str = Field(exclude=True)

    @staticmethod
    def gerar_hash(senha: str) -> str:
        """Hash bcrypt da senha, com salt aleatório."""
        return bcrypt.hashpw(senha.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")

    @property
    @abstractmethod
    def tipo(self) -> str:
        """Cada subclasse diz qual tipo de usuário é ("cliente" ou "bibliotecario")."""
        ...

    @classmethod
    def criar(cls, senha: str, **dados: Any) -> Self:
        """Cria o usuário a partir da senha em texto puro, guardando só o hash."""
        return cls(senha_hash=cls.gerar_hash(senha), **dados)

    def para_doc(self) -> dict[str, Any]:
        """Documento para o Mongo, com o hash (que o model_dump omite)."""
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
            # Senha acima de 72 bytes ou hash inválido: login falha.
            return False
