from tests.conftest import ISBN


def emprestar(api, bib, id_cliente, codigo="AB-0001"):
    return api.post("/emprestimos", headers=bib, json={"cliente_id": id_cliente, "exemplar_codigo": codigo})


def test_nao_reserva_livro_disponivel(api, cliente, livro):
    _, headers = cliente
    r = api.post("/reservas", headers=headers, json={"isbn": ISBN})
    assert r.status_code == 409
    assert r.json()["detail"]["codigo"] == "livro_disponivel"


def test_fila_de_reserva_e_aviso_na_devolucao(api, bib, cliente, cliente2, livro):
    id_ana, headers_ana = cliente
    id_bruno, headers_bruno = cliente2
    emp = emprestar(api, bib, id_ana).json()

    r = api.post("/reservas", headers=headers_bruno, json={"isbn": ISBN})
    assert r.status_code == 201
    assert r.json()["posicao"] == 1
    reserva_id = r.json()["reserva"]["id"]

    r = api.post("/reservas", headers=headers_bruno, json={"isbn": ISBN})
    assert r.json()["detail"]["codigo"] == "reserva_duplicada"
    assert r.json()["detail"]["reserva"]["id"] == reserva_id

    r = api.patch(f"/emprestimos/{emp['id']}/devolver", headers=bib)
    assert r.json()["reserva_notificada"]["reserva"]["id"] == reserva_id
    assert r.json()["reserva_notificada"]["cliente_nome"] == "Bruno"
    [minha] = api.get("/me/reservas", headers=headers_bruno).json()
    assert minha["reserva"]["status"] == "notificada"

    # exemplar fica guardado para o Bruno: a Ana não consegue pegar
    assert emprestar(api, bib, id_ana).json()["detail"]["codigo"] == "exemplar_reservado"
    # o Bruno pega, e a reserva dele é encerrada
    assert emprestar(api, bib, id_bruno).status_code == 201
    [minha] = api.get("/me/reservas", headers=headers_bruno).json()
    assert minha["reserva"]["status"] == "atendida"


def test_posicao_na_fila_e_cancelamento(api, bib, cliente, cliente2, livro):
    id_ana, headers_ana = cliente
    _, headers_bruno = cliente2
    r = api.post("/clientes", headers=bib, json={
        "nome": "Carla", "email": "carla@email.com", "senha": "senha123",
        "cpf": "935.411.347-80", "telefone": "11955554444",
    })
    assert r.status_code == 201, r.text
    from tests.conftest import login
    headers_carla = login(api, "carla@email.com", "senha123")

    emprestar(api, bib, id_ana)
    reserva_bruno = api.post("/reservas", headers=headers_bruno, json={"isbn": ISBN}).json()
    assert api.post("/reservas", headers=headers_carla, json={"isbn": ISBN}).json()["posicao"] == 2

    # Carla não cancela reserva alheia
    rid = reserva_bruno["reserva"]["id"]
    assert api.patch(f"/reservas/{rid}/cancelar", headers=headers_carla).status_code == 404
    assert api.patch(f"/reservas/{rid}/cancelar", headers=headers_bruno).json()["status"] == "cancelada"
    assert api.patch(f"/reservas/{rid}/cancelar", headers=headers_bruno).status_code == 409

    [carla] = api.get("/me/reservas", headers=headers_carla).json()
    assert carla["posicao"] == 1
    fila = api.get(f"/livros/{ISBN}/reservas", headers=bib).json()
    assert len(fila) == 1


def test_cancelar_reserva_notificada_passa_para_o_proximo(api, bib, cliente, cliente2, livro):
    id_ana, headers_ana = cliente
    id_bruno, headers_bruno = cliente2
    # Ana pega o livro; Bruno reserva; Ana devolve -> Bruno notificado
    emp = emprestar(api, bib, id_ana).json()
    rid = api.post("/reservas", headers=headers_bruno, json={"isbn": ISBN}).json()["reserva"]["id"]
    api.patch(f"/emprestimos/{emp['id']}/devolver", headers=bib)
    # novo exemplar entra e fica livre, porque só há uma pessoa na fila
    api.post(f"/livros/{ISBN}/exemplares", headers=bib, json={"codigo": "AB-0002"})
    assert emprestar(api, bib, id_ana, "AB-0002").status_code == 201
    # Bruno desiste: exemplar AB-0001 volta a ficar livre para qualquer um
    api.patch(f"/reservas/{rid}/cancelar", headers=headers_bruno)
    assert emprestar(api, bib, id_ana, "AB-0001").status_code == 201
