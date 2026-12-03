from fastapi.testclient import TestClient

from core.config import settings
from main import app
from tests.conftest import login


def test_acervo_demo_criado_uma_vez(api, bib, monkeypatch, db):
    monkeypatch.setattr(settings, "acervo_demo", True)
    for _ in range(2):  # subir duas vezes não duplica
        with TestClient(app):
            pass
    assert db.livros.count_documents({}) == 10
    with TestClient(app) as c:
        h = login(c, "admin@biblioteca.com", "admin123")
        livros = c.get("/livros", headers=h).json()
        assert len(livros) == 10
        assert all(l["total_exemplares"] >= 1 for l in livros)
        dom = c.get("/livros/9788535902778", headers=h).json()
        assert (dom["total_exemplares"], dom["exemplares_disponiveis"]) == (3, 2)
