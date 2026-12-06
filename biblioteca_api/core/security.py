from datetime import datetime, timedelta, timezone
from typing import Annotated, Any

import jwt
from fastapi import Depends
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from core.config import settings
from core.erros import ErroNegocio
from models.bibliotecario import Bibliotecario
from models.cliente import Cliente

ALGORITMO = "HS256"
_bearer = HTTPBearer(auto_error=False)


def criar_token(dados: dict[str, Any], minutos: int) -> str:
    payload = {**dados, "exp": datetime.now(timezone.utc) + timedelta(minutes=minutos)}
    return jwt.encode(payload, settings.jwt_secret, algorithm=ALGORITMO)


def ler_token(token: str) -> dict[str, Any]:
    try:
        return jwt.decode(token, settings.jwt_secret, algorithms=[ALGORITMO])
    except jwt.PyJWTError:
        raise ErroNegocio(401, "token_invalido", "Token inválido ou expirado")


def criar_token_acesso(usuario: Cliente | Bibliotecario) -> str:
    return criar_token(
        {"sub": str(usuario.id), "tipo": usuario.tipo, "uso": "acesso"},
        settings.jwt_expira_minutos,
    )


async def usuario_atual(
    credenciais: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)],
) -> Cliente | Bibliotecario:
    # Import local: evita import circular com usuario_service.
    from services import usuario_service

    if credenciais is None:
        raise ErroNegocio(401, "nao_autenticado", "Faça login para continuar")
    payload = ler_token(credenciais.credentials)
    if payload.get("uso") != "acesso":
        raise ErroNegocio(401, "token_invalido", "Token inválido ou expirado")
    usuario = await usuario_service.buscar_por_id(int(payload["sub"]))
    if usuario is None:
        raise ErroNegocio(401, "token_invalido", "Usuário do token não existe mais")
    return usuario


async def cliente_atual(usuario: Annotated[Cliente | Bibliotecario, Depends(usuario_atual)]) -> Cliente:
    if not isinstance(usuario, Cliente):
        raise ErroNegocio(403, "acesso_negado", "Disponível apenas para clientes")
    return usuario


async def bibliotecario_atual(
    usuario: Annotated[Cliente | Bibliotecario, Depends(usuario_atual)],
) -> Bibliotecario:
    if not isinstance(usuario, Bibliotecario):
        raise ErroNegocio(403, "acesso_negado", "Disponível apenas para bibliotecários")
    return usuario


# Use nas rotas para exigir login (e o tipo de usuário).
UsuarioAtual = Annotated[Cliente | Bibliotecario, Depends(usuario_atual)]
ClienteAtual = Annotated[Cliente, Depends(cliente_atual)]
BibliotecarioAtual = Annotated[Bibliotecario, Depends(bibliotecario_atual)]
