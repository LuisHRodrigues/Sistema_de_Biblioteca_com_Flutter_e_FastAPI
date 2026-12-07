"""Capas dos livros: busca na Open Library (simulada) e repasse nas respostas."""
import asyncio

import httpx
import pytest

from core.config import settings
from services import capa_service
from tests.conftest import ISBN, ISBN_LIMPO

CAPA = "https://covers.openlibrary.org/b/id/42-M.jpg"


@pytest.fixture
def open_library(monkeypatch):
    """Troca a rede por respostas fixas. `capas_por_isbn` diz quais ISBNs têm capa."""
    capas_por_isbn: set[str] = set()

    def responder(req: httpx.Request) -> httpx.Response:
        params = req.url.params
        if req.url.path.startswith("/b/isbn/"):
            isbn = req.url.path.split("/")[-1].removesuffix("-M.jpg")
            return httpx.Response(200 if isbn in capas_por_isbn else 404)
        if req.url.path == "/search.json" and "isbn" in params:
            # O ISBN de teste pertence a "Dom Casmurro".
            return httpx.Response(200, json={"docs": [{"title": "Dom Casmurro"}]})
        if req.url.path == "/search.json":
            achou = params["title"] == "Dom Casmurro" and params["lang"] == "por"
            return httpx.Response(200, json={"docs": [{"cover_i": 42}] if achou else []})
        return httpx.Response(500)

    cliente_original = httpx.AsyncClient
    monkeypatch.setattr(
        capa_service.httpx, "AsyncClient",
        lambda **kw: cliente_original(transport=httpx.MockTransport(responder), **kw),
    )
    monkeypatch.setattr(settings, "buscar_capas", True)
    return capas_por_isbn


def test_capa_pelo_isbn(open_library):
    open_library.add(ISBN_LIMPO)
    url = asyncio.run(capa_service.buscar_capa(ISBN_LIMPO, "Dom Casmurro", "Machado de Assis"))
    assert url == f"https://covers.openlibrary.org/b/isbn/{ISBN_LIMPO}-M.jpg"


def test_isbn_de_outro_livro_e_ignorado(open_library):
    open_library.add(ISBN_LIMPO)
    assert asyncio.run(capa_service.buscar_capa(ISBN_LIMPO, "O Quinze", "Rachel de Queiroz")) is None


def test_capa_pelo_titulo_quando_isbn_nao_tem(open_library):
    url = asyncio.run(capa_service.buscar_capa(ISBN_LIMPO, "Dom Casmurro", "Machado de Assis"))
    assert url == CAPA


def test_sem_capa(open_library):
    assert asyncio.run(capa_service.buscar_capa(ISBN_LIMPO, "Inexistente", "Ninguém")) is None


def test_desligado_nao_busca():
    assert asyncio.run(capa_service.buscar_capa(ISBN_LIMPO, "Dom Casmurro", "X")) is None


def test_capa_aparece_no_livro_emprestimo_e_reserva(api, bib, cliente, cliente2, open_library):
    r = api.post("/livros", headers=bib, json={
        "isbn": ISBN, "titulo": "Dom Casmurro", "autor": "Machado de Assis",
        "editora": "Companhia das Letras", "ano": 1899,
    })
    assert r.json()["capa_url"] == CAPA
    api.post(f"/livros/{ISBN}/exemplares", headers=bib, json={"codigo": "AB-0001"})
    id_ana, headers_ana = cliente
    _, headers_bruno = cliente2

    assert api.get(f"/livros/{ISBN}", headers=headers_ana).json()["capa_url"] == CAPA
    api.post("/emprestimos", headers=bib, json={"cliente_id": id_ana, "exemplar_codigo": "AB-0001"})
    [emp] = api.get("/me/emprestimos", headers=headers_ana).json()
    assert emp["capa_url"] == CAPA
    reserva = api.post("/reservas", headers=headers_bruno, json={"isbn": ISBN}).json()
    assert reserva["capa_url"] == CAPA


def test_preencher_capas_completa_livros_sem_capa(api, bib, db, open_library):
    api.post("/livros", headers=bib, json={
        "isbn": ISBN, "titulo": "Dom Casmurro", "autor": "Machado de Assis",
        "editora": "Companhia das Letras", "ano": 1899, "capa_url": None,
    })
    db.livros.update_one({"_id": ISBN_LIMPO}, {"$set": {"capa_url": None}})
    api.portal.call(capa_service.preencher_capas)
    assert db.livros.find_one({"_id": ISBN_LIMPO})["capa_url"] == CAPA
