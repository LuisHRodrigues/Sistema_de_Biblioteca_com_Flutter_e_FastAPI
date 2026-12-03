import logging

from tests.conftest import login


def test_login_devolve_token_e_tipo(api):
    r = api.post("/auth/login", json={"email": "admin@biblioteca.com", "senha": "admin123"})
    assert r.status_code == 200
    corpo = r.json()
    assert corpo["tipo"] == "bibliotecario"
    assert "senha_hash" not in corpo["usuario"]


def test_login_senha_errada_e_email_inexistente_dao_401(api):
    for email, senha in [("admin@biblioteca.com", "errada"), ("ninguem@email.com", "x")]:
        r = api.post("/auth/login", json={"email": email, "senha": senha})
        assert r.status_code == 401
        assert r.json()["detail"]["codigo"] == "credenciais_invalidas"


def test_rotas_exigem_token_e_tipo_certo(api, cliente):
    _, headers_cliente = cliente
    assert api.get("/livros").status_code == 401
    assert api.get("/clientes", headers=headers_cliente).status_code == 403


def test_cliente_login_e_me(api, cliente):
    id_cliente, headers = cliente
    r = api.get("/auth/me", headers=headers)
    assert r.json()["id"] == id_cliente
    assert r.json()["tipo"] == "cliente"
    assert r.json()["cpf"] == "52998224725"


def test_cpf_invalido_e_duplicados(api, bib, cliente):
    base = {"nome": "X", "senha": "senha123", "telefone": "11999999999"}
    r = api.post("/clientes", headers=bib, json=base | {"email": "x@email.com", "cpf": "123.456.789-00"})
    assert r.status_code == 422
    r = api.post("/clientes", headers=bib, json=base | {"email": "ana@email.com", "cpf": "111.444.777-35"})
    assert r.json()["detail"]["codigo"] == "email_duplicado"
    r = api.post("/clientes", headers=bib, json=base | {"email": "y@email.com", "cpf": "52998224725"})
    assert r.json()["detail"]["codigo"] == "cpf_duplicado"


def test_gerenciar_cliente(api, bib, cliente):
    id_cliente, _ = cliente
    r = api.patch(f"/clientes/{id_cliente}", headers=bib, json={"telefone": "11900000000", "senha": "nova123"})
    assert r.json()["telefone"] == "11900000000"
    login(api, "ana@email.com", "nova123")
    assert len(api.get("/clientes?busca=an", headers=bib).json()) == 1
    assert api.delete(f"/clientes/{id_cliente}", headers=bib).status_code == 204
    assert api.get(f"/clientes/{id_cliente}", headers=bib).status_code == 404


def test_recuperar_e_redefinir_senha(api, cliente, caplog):
    with caplog.at_level(logging.WARNING):
        r = api.post("/auth/recuperar-senha", json={"email": "ana@email.com"})
    assert r.status_code == 202
    token = caplog.records[-1].args[1]

    assert api.post("/auth/redefinir-senha", json={"token": token, "nova_senha": "trocada1"}).status_code == 204
    login(api, "ana@email.com", "trocada1")
    # o mesmo token não pode ser usado de novo
    r = api.post("/auth/redefinir-senha", json={"token": token, "nova_senha": "outra123"})
    assert r.status_code == 400


def test_recuperar_senha_email_inexistente_responde_igual(api):
    assert api.post("/auth/recuperar-senha", json={"email": "nao@existe.com"}).status_code == 202
