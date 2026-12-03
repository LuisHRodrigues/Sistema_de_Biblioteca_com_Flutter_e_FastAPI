from fastapi import APIRouter, status

from core.security import UsuarioAtual, criar_token_acesso
from models.bibliotecario import Bibliotecario
from models.cliente import Cliente
from schemas.auth import LoginEntrada, LoginSaida, RecuperarSenhaEntrada, RedefinirSenhaEntrada
from services import usuario_service

router = APIRouter(prefix="/auth", tags=["Autenticação"])


@router.post("/login", response_model=LoginSaida, responses={401: {"description": "Email ou senha incorretos"}})
async def login(dados: LoginEntrada):
    usuario = await usuario_service.autenticar(dados.email, dados.senha)
    return LoginSaida(access_token=criar_token_acesso(usuario), tipo=usuario.tipo, usuario=usuario)


@router.get("/me", response_model=Cliente | Bibliotecario)
async def eu(usuario: UsuarioAtual):
    return usuario


@router.post("/recuperar-senha", status_code=status.HTTP_202_ACCEPTED)
async def recuperar_senha(dados: RecuperarSenhaEntrada):
    await usuario_service.solicitar_recuperacao(dados.email)
    return {"mensagem": "Se o email estiver cadastrado, enviaremos as instruções de recuperação"}


@router.post("/redefinir-senha", status_code=status.HTTP_204_NO_CONTENT)
async def redefinir_senha(dados: RedefinirSenhaEntrada):
    await usuario_service.redefinir_senha(dados.token, dados.nova_senha)
