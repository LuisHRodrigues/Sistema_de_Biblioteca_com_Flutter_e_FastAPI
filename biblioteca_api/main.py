import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from core import database
from core.erros import ErroNegocio, tratar_erro_negocio
from routers import auth, clientes, emprestimos, exemplares, livros, me, multas, painel, reservas
from services import acervo_service, usuario_service

logging.basicConfig(level=logging.INFO)


@asynccontextmanager
async def lifespan(_: FastAPI):
    await database.conectar()
    await usuario_service.criar_admin_inicial()
    await usuario_service.criar_contas_demo()
    await acervo_service.criar_acervo_demo()
    yield
    await database.desconectar()


app = FastAPI(title="API da Biblioteca", version="1.0.0", lifespan=lifespan)

# O app Flutter (principalmente na versão web) roda em outra origem.
app.add_middleware(
    CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"]
)
app.add_exception_handler(ErroNegocio, tratar_erro_negocio)

for modulo in (auth, livros, exemplares, clientes, me, emprestimos, reservas, multas, painel):
    app.include_router(modulo.router)


@app.get("/", tags=["Saúde"])
async def raiz():
    return {"status": "ok"}
