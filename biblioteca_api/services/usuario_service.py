import hashlib
import logging
from typing import Any

import bcrypt

from core.config import settings
from core.database import get_db, proximo_id
from core.erros import ErroNegocio
from core.security import criar_token, ler_token
from models.bibliotecario import Bibliotecario
from models.cliente import Cliente
from models.usuario import Usuario

log = logging.getLogger(__name__)

# Conferido quando o email não existe, para o login levar o mesmo tempo
# e não revelar quais emails estão cadastrados.
_HASH_FALSO = Usuario.gerar_hash("senha-que-nao-existe")


def usuario_de_doc(doc: dict[str, Any]) -> Cliente | Bibliotecario:
    dados = dict(doc)
    dados["id"] = dados.pop("_id")
    classe = Cliente if dados.get("tipo") == "cliente" else Bibliotecario
    return classe.model_validate(dados)


async def buscar_por_id(id: int) -> Cliente | Bibliotecario | None:
    doc = await get_db().usuarios.find_one({"_id": id})
    return usuario_de_doc(doc) if doc else None


async def buscar_por_email(email: str) -> Cliente | Bibliotecario | None:
    doc = await get_db().usuarios.find_one({"email": email.lower()})
    return usuario_de_doc(doc) if doc else None


async def autenticar(email: str, senha: str) -> Cliente | Bibliotecario:
    """Caso de uso "Fazer login" (diagrama 7)."""
    usuario = await buscar_por_email(email)
    if usuario is None:
        bcrypt.checkpw(senha.encode("utf-8")[:72], _HASH_FALSO.encode("utf-8"))
        raise ErroNegocio(401, "credenciais_invalidas", "Email ou senha incorretos")
    if not usuario.fazerLogin(email.lower(), senha):
        raise ErroNegocio(401, "credenciais_invalidas", "Email ou senha incorretos")
    return usuario


def _impressao_da_senha(usuario: Usuario) -> str:
    """Marca da senha atual. Ao trocar a senha, links de redefinição antigos param de valer."""
    return hashlib.sha256(usuario.senha_hash.encode()).hexdigest()[:16]


async def solicitar_recuperacao(email: str) -> None:
    """Caso de uso "Recuperar senha".

    Sem envio de email ainda: o token vai para o log da API.
    """
    usuario = await buscar_por_email(email)
    if usuario is None:
        return
    token = criar_token(
        {"sub": str(usuario.id), "uso": "redefinir_senha", "senha": _impressao_da_senha(usuario)},
        settings.reset_senha_expira_minutos,
    )
    log.warning("Token de redefinição de senha para %s: %s", usuario.email, token)


async def redefinir_senha(token: str, nova_senha: str) -> None:
    payload = ler_token(token)
    usuario = await buscar_por_id(int(payload.get("sub", 0))) if payload.get("uso") == "redefinir_senha" else None
    if usuario is None or payload.get("senha") != _impressao_da_senha(usuario):
        raise ErroNegocio(400, "token_invalido", "Link de redefinição inválido ou já utilizado")
    await get_db().usuarios.update_one(
        {"_id": usuario.id}, {"$set": {"senha_hash": Usuario.gerar_hash(nova_senha)}}
    )


async def criar_admin_inicial() -> None:
    """Cria o primeiro bibliotecário (variáveis ADMIN_*), se ainda não houver nenhum."""
    if not (settings.admin_email and settings.admin_senha):
        return
    db = get_db()
    if await db.usuarios.find_one({"tipo": "bibliotecario"}):
        return
    admin = Bibliotecario.criar(
        senha=settings.admin_senha,
        id=await proximo_id("usuarios"),
        nome=settings.admin_nome,
        email=settings.admin_email.lower(),
        matricula=settings.admin_matricula,
    )
    await db.usuarios.insert_one(admin.para_doc())
    log.warning("Bibliotecário inicial criado: %s", admin.email)


# Contas para testar o app sem cadastro. Criadas se CONTAS_DEMO=true.
CONTAS_DEMO: list[tuple[type[Cliente | Bibliotecario], str, dict[str, Any]]] = [
    (Bibliotecario, "biblio123", {
        "nome": "Bibliotecário Demo",
        "email": "bibliotecario@biblioteca.com",
        "matricula": "BIB-0001",
    }),
    (Cliente, "cliente123", {
        "nome": "Cliente Demo",
        "email": "cliente@biblioteca.com",
        "cpf": "390.533.447-05",
        "telefone": "(11) 90000-0000",
    }),
]


async def criar_contas_demo() -> None:
    if not settings.contas_demo:
        return
    db = get_db()
    for classe, senha, dados in CONTAS_DEMO:
        if await db.usuarios.find_one({"email": dados["email"]}):
            continue
        usuario = classe.criar(senha=senha, id=await proximo_id("usuarios"), **dados)
        await db.usuarios.insert_one(usuario.para_doc())
        log.warning("Conta de demonstração criada: %s / %s", usuario.email, senha)
