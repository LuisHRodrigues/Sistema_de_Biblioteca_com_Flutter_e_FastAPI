"""Dados extras que o app mostra: títulos, nomes, fila, painel e resumo de clientes."""
from datetime import timedelta

from tests.conftest import ISBN


def emprestar(api, bib, id_cliente, codigo="AB-0001"):
    return api.post("/emprestimos", headers=bib, json={"cliente_id": id_cliente, "exemplar_codigo": codigo})


def test_config_publica(api):
    assert api.get("/config").json() == {"prazo_emprestimo_dias": 14, "max_renovacoes": 2, "multa_por_dia": 1.0}


def test_livro_guarda_isbn_formatado_e_fila(api, bib, cliente, cliente2, livro):
    id_ana, _ = cliente
    _, headers_bruno = cliente2
    emprestar(api, bib, id_ana)
    api.post("/reservas", headers=headers_bruno, json={"isbn": ISBN})
    detalhe = api.get(f"/livros/{ISBN}", headers=headers_bruno).json()
    assert detalhe["isbn_formatado"] == ISBN
    assert detalhe["reservas_na_fila"] == 1


def test_exemplares_mostram_quem_esta_com_o_livro_so_para_bibliotecario(api, bib, cliente, livro):
    id_ana, headers_ana = cliente
    emprestar(api, bib, id_ana)
    [ex] = api.get(f"/livros/{ISBN}/exemplares", headers=bib).json()
    assert ex["emprestimo_atual"]["cliente_nome"] == "Ana"
    [ex] = api.get(f"/livros/{ISBN}/exemplares", headers=headers_ana).json()
    assert ex["emprestimo_atual"] is None


def test_exemplar_com_codigo_automatico_localizacao_e_consulta(api, bib, livro):
    r = api.post(f"/livros/{ISBN}/exemplares", headers=bib, json={"localizacao": "Estante B3"})
    assert r.status_code == 201
    codigo = r.json()["codigo"]
    assert codigo.startswith("EX-")
    r = api.patch(f"/exemplares/{codigo}", headers=bib, json={"localizacao": "Estante C1"})
    assert r.json()["localizacao"] == "Estante C1" and r.json()["status"] == "disponível"
    r = api.get(f"/exemplares/{codigo}", headers=bib).json()
    assert r["titulo"] == "Dom Casmurro" and r["autor"] == "Machado de Assis"


def test_emprestimo_reserva_e_multa_trazem_titulo(api, bib, cliente, cliente2, livro, relogio):
    id_ana, headers_ana = cliente
    _, headers_bruno = cliente2
    emp = emprestar(api, bib, id_ana).json()
    assert emp["titulo"] == "Dom Casmurro" and emp["cliente_nome"] == "Ana"
    r = api.post("/reservas", headers=headers_bruno, json={"isbn": ISBN}).json()
    assert r["titulo"] == "Dom Casmurro"

    relogio.data += timedelta(days=17)
    dev = api.patch(f"/emprestimos/{emp['id']}/devolver", headers=bib).json()
    assert dev["multa"]["dias_atraso"] == 3 and dev["multa"]["titulo"] == "Dom Casmurro"
    [multa] = api.get("/me/multas", headers=headers_ana).json()
    assert multa["dias_atraso"] == 3


def test_painel_e_resumo_de_clientes(api, bib, cliente, cliente2, livro, relogio):
    id_ana, _ = cliente
    id_bruno, headers_bruno = cliente2
    emprestar(api, bib, id_ana)
    api.post("/reservas", headers=headers_bruno, json={"isbn": ISBN})

    relogio.data += timedelta(days=14)  # hoje é o dia da devolução
    painel = api.get("/painel", headers=bib).json()
    assert painel["emprestimos_ativos"] == 1 and painel["em_atraso"] == 0
    assert painel["reservas_na_fila"] == 1
    [prevista] = painel["devolucoes_hoje"]
    assert prevista["cliente_nome"] == "Ana" and prevista["tem_fila"] is True

    relogio.data += timedelta(days=4)
    clientes = {c["id"]: c for c in api.get("/clientes", headers=bib).json()}
    assert clientes[id_ana]["emprestimos_atrasados"] == 1
    assert clientes[id_ana]["maior_atraso_dias"] == 4
    assert clientes[id_bruno]["reservas_ativas"] == 1
    assert api.get("/painel", headers=bib).json()["em_atraso"] == 1
