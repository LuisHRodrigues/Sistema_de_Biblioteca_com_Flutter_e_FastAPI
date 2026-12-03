from core.config import settings
from tests.conftest import login


def test_contas_demo_criadas_e_sem_duplicar(api, monkeypatch, db):
    from fastapi.testclient import TestClient
    from main import app

    monkeypatch.setattr(settings, "contas_demo", True)
    for _ in range(2):  # subir a API duas vezes não duplica as contas
        with TestClient(app) as c:
            pass
    assert db.usuarios.count_documents({"email": {"$in": [
        "bibliotecario@biblioteca.com", "cliente@biblioteca.com"]}}) == 2

    with TestClient(app) as c:
        h = login(c, "bibliotecario@biblioteca.com", "biblio123")
        assert c.get("/clientes", headers=h).status_code == 200
        h = login(c, "cliente@biblioteca.com", "cliente123")
        assert c.get("/auth/me", headers=h).json()["tipo"] == "cliente"
