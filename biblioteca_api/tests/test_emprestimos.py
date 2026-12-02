from datetime import timedelta

from tests.conftest import ISBN


def emprestar(api, bib, id_cliente, codigo="AB-0001"):
    return api.post("/emprestimos", headers=bib, json={"cliente_id": id_cliente, "exemplar_codigo": codigo})


def test_fluxo_feliz_emprestimo_e_devolucao(api, bib, cliente, livro, relogio):
    id_cliente, headers = cliente
    r = emprestar(api, bib, id_cliente)
    assert r.status_code == 201, r.text
    emp = r.json()
    assert emp["data_prevista"] == str(relogio.data + timedelta(days=14))

    assert api.get(f"/livros/{ISBN}", headers=headers).json()["exemplares_disponiveis"] == 0
    assert emprestar(api, bib, id_cliente).json()["detail"]["codigo"] == "exemplar_indisponivel"

    r = api.patch(f"/emprestimos/{emp['id']}/devolver", headers=bib)
    assert r.status_code == 200
    assert r.json()["multa"] is None
    assert r.json()["emprestimo"]["data_devolucao"] == str(relogio.data)
    assert api.patch(f"/emprestimos/{emp['id']}/devolver", headers=bib).status_code == 409

    historico = api.get("/me/emprestimos", headers=headers).json()
    assert [e["id"] for e in historico] == [emp["id"]]


def test_devolucao_atrasada_gera_multa_que_bloqueia_novo_emprestimo(api, bib, cliente, livro, relogio):
    id_cliente, headers = cliente
    emp = emprestar(api, bib, id_cliente).json()
    relogio.data += timedelta(days=14 + 3)

    r = api.patch("/exemplares/AB-0001/devolver", headers=bib)  # devolução lendo o código
    multa = r.json()["multa"]
    assert r.json()["emprestimo"]["dias_atraso"] == 3
    assert multa["valor"] == 3.0 and multa["paga"] is False
    assert emp["id"] == multa["emprestimo_id"]

    r = emprestar(api, bib, id_cliente)
    assert r.status_code == 409
    assert r.json()["detail"]["codigo"] == "cliente_com_multa"

    assert len(api.get("/me/multas?pendentes=true", headers=headers).json()) == 1
    r = api.patch(f"/multas/{multa['id']}/pagar", headers=bib)
    assert r.json()["paga"] is True
    assert api.patch(f"/multas/{multa['id']}/pagar", headers=bib).status_code == 409
    assert emprestar(api, bib, id_cliente).status_code == 201


def test_renovacao(api, bib, cliente, cliente2, livro, relogio):
    id_cliente, headers = cliente
    _, headers_outro = cliente2
    emp = emprestar(api, bib, id_cliente).json()

    # outro cliente não pode renovar o empréstimo da Ana
    assert api.patch(f"/emprestimos/{emp['id']}/renovar", headers=headers_outro).status_code == 404

    for vez in (1, 2):
        r = api.patch(f"/emprestimos/{emp['id']}/renovar", headers=headers)
        assert r.status_code == 200, r.text
        assert r.json()["renovacoes"] == vez
    assert r.json()["data_prevista"] == str(relogio.data + timedelta(days=42))

    r = api.patch(f"/emprestimos/{emp['id']}/renovar", headers=headers)
    assert r.status_code == 422
    assert r.json()["detail"]["codigo"] == "limite_renovacoes"


def test_renovacao_recusada_com_atraso_ou_reserva(api, bib, cliente, cliente2, livro, relogio):
    id_cliente, headers = cliente
    _, headers_outro = cliente2
    emp = emprestar(api, bib, id_cliente).json()

    assert api.post("/reservas", headers=headers_outro, json={"isbn": ISBN}).status_code == 201
    r = api.patch(f"/emprestimos/{emp['id']}/renovar", headers=headers)
    assert r.json()["detail"]["codigo"] == "livro_reservado"

    relogio.data += timedelta(days=15)
    r = api.patch(f"/emprestimos/{emp['id']}/renovar", headers=headers)
    assert r.json()["detail"]["codigo"] == "emprestimo_atrasado"


def test_cliente_nao_registra_emprestimo(api, cliente, livro):
    id_cliente, headers = cliente
    assert emprestar(api, headers, id_cliente).status_code == 403


def test_nao_remove_cliente_com_emprestimo_aberto(api, bib, cliente, livro):
    id_cliente, _ = cliente
    emprestar(api, bib, id_cliente)
    r = api.delete(f"/clientes/{id_cliente}", headers=bib)
    assert r.json()["detail"]["codigo"] == "cliente_com_emprestimo"
    assert api.delete("/exemplares/AB-0001", headers=bib).status_code == 409
