import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from core import database
from core.erros import ErroNegocio, tratar_erro_negocio
from routers import auth, clientes, emprestimos, exemplares, livros, me, multas, painel, reservas
from services import acervo_service, capa_service, usuario_service

logging.basicConfig(level=logging.INFO)


# Na subida: conecta ao banco e cria admin e dados de demonstração.
@asynccontextmanager
async def lifespan(_: FastAPI):
    await database.conectar()
    await usuario_service.criar_admin_inicial()
    await usuario_service.criar_contas_demo()
    await acervo_service.criar_acervo_demo()
    tarefa_capas = capa_service.preencher_capas_em_segundo_plano()
    yield
    if tarefa_capas:
        tarefa_capas.cancel()
    await database.desconectar()


app = FastAPI(title="API da Biblioteca", version="1.0.0", lifespan=lifespan)

# Libera o CORS: o app web roda em outro endereço que a API.
app.add_middleware(
    CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"]
)
# Converte ErroNegocio em resposta JSON.
app.add_exception_handler(ErroNegocio, tratar_erro_negocio)

for modulo in (auth, livros, exemplares, clientes, me, emprestimos, reservas, multas, painel):
    app.include_router(modulo.router)


@app.get("/", tags=["Saúde"])
async def raiz():
    return {"status": "ok"}
