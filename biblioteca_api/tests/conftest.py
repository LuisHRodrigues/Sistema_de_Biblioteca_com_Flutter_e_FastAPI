"""Testes de integração: rodam contra o MongoDB do docker compose, num banco separado.

Pré-requisito: `docker compose up -d mongo` (na raiz do projeto).
"""
import os
import sys
from datetime import date
from pathlib import Path

import pytest
from dotenv import dotenv_values

_env = dotenv_values(Path(__file__).resolve().parents[2] / ".env")
os.environ["MONGO_URL"] = (
    f"mongodb://{_env['MONGO_USUARIO']}:{_env['MONGO_SENHA']}@localhost:27017/?authSource=admin"
)
os.environ["MONGO_DB"] = "biblioteca_test"
os.environ["JWT_SECRET"] = "segredo-dos-testes-com-pelo-menos-32-caracteres"
os.environ["ADMIN_EMAIL"] = "admin@biblioteca.com"
os.environ["ADMIN_SENHA"] = "admin123"
os.environ["CONTAS_DEMO"] = "false"
os.environ["ACERVO_DEMO"] = "false"
os.environ["BUSCAR_CAPAS"] = "false"

from fastapi.testclient import TestClient  # noqa: E402
from pymongo import MongoClient  # noqa: E402

from main import app  # noqa: E402

ISBN = "978-85-359-0277-8"
ISBN_LIMPO = "9788535902778"


class Relogio:
    """Controla a data de "hoje" vista pelos serviços."""

    def __init__(self):
        self.data = date(2026, 3, 2)

    def __call__(self) -> date:
        return self.data


@pytest.fixture
def relogio(monkeypatch):
    r = Relogio()
    # Troca o `hoje` em todo serviço que o importou de core.datas.
    for nome, modulo in list(sys.modules.items()):
        if nome.startswith("services.") and hasattr(modulo, "hoje"):
            monkeypatch.setattr(modulo, "hoje", r)
    return r


@pytest.fixture
def db():
    cliente = MongoClient(os.environ["MONGO_URL"])
    cliente.drop_database("biblioteca_test")
    yield cliente["biblioteca_test"]
    cliente.close()


@pytest.fixture
def api(db, relogio):
    with TestClient(app) as c:
        yield c


def login(api, email, senha) -> dict:
    r = api.post("/auth/login", json={"email": email, "senha": senha})
    assert r.status_code == 200, r.text
    return {"Authorization": f"Bearer {r.json()['access_token']}"}


@pytest.fixture
def bib(api):
    return login(api, "admin@biblioteca.com", "admin123")


@pytest.fixture
def cliente(api, bib):
    """Cria um cliente e devolve (id, headers de autenticação)."""
    r = api.post("/clientes", headers=bib, json={
        "nome": "Ana", "email": "Ana@Email.com", "senha": "senha123",
        "cpf": "529.982.247-25", "telefone": "11987654321",
    })
    assert r.status_code == 201, r.text
    return r.json()["id"], login(api, "ana@email.com", "senha123")


@pytest.fixture
def cliente2(api, bib):
    r = api.post("/clientes", headers=bib, json={
        "nome": "Bruno", "email": "bruno@email.com", "senha": "senha123",
        "cpf": "111.444.777-35", "telefone": "11912345678",
    })
    assert r.status_code == 201, r.text
    return r.json()["id"], login(api, "bruno@email.com", "senha123")


@pytest.fixture
def livro(api, bib):
    """Livro com um exemplar (AB-0001)."""
    r = api.post("/livros", headers=bib, json={
        "isbn": ISBN, "titulo": "Dom Casmurro", "autor": "Machado de Assis",
        "editora": "Companhia das Letras", "ano": 1899,
    })
    assert r.status_code == 201, r.text
    r = api.post(f"/livros/{ISBN}/exemplares", headers=bib, json={"codigo": "AB-0001"})
    assert r.status_code == 201, r.text
    return ISBN_LIMPO
