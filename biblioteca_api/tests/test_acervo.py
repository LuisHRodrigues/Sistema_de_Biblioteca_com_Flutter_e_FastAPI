from tests.conftest import ISBN, ISBN_LIMPO


def test_consultar_acervo_mostra_disponibilidade(api, cliente, livro):
    _, headers = cliente
    r = api.get("/livros?busca=machado", headers=headers)
    assert r.status_code == 200
    [item] = r.json()
    assert item["isbn"] == ISBN_LIMPO
    assert (item["total_exemplares"], item["exemplares_disponiveis"]) == (1, 1)


def test_isbn_com_digito_errado_e_aceito(api, bib):
    r = api.post("/livros", headers=bib, json={
        "isbn": "978-85-359-0277-9", "titulo": "X", "autor": "Y", "editora": "Z", "ano": 2000,
    })
    assert r.status_code == 201


def test_isbn_fora_do_formato_e_recusado(api, bib):
    for isbn in ("123-45", "977-85-359-0277-8"):
        r = api.post("/livros", headers=bib, json={
            "isbn": isbn, "titulo": "X", "autor": "Y", "editora": "Z", "ano": 2000,
        })
        assert r.status_code == 422, isbn


def test_livro_duplicado_mesmo_sem_hifens(api, bib, livro):
    r = api.post("/livros", headers=bib, json={
        "isbn": ISBN_LIMPO, "titulo": "X", "autor": "Y", "editora": "Z", "ano": 2000,
    })
    assert r.json()["detail"]["codigo"] == "livro_duplicado"


def test_cliente_nao_cadastra_livro(api, cliente):
    _, headers = cliente
    r = api.post("/livros", headers=headers, json={
        "isbn": ISBN, "titulo": "X", "autor": "Y", "editora": "Z", "ano": 2000,
    })
    assert r.status_code == 403


def test_gerenciar_exemplares(api, bib, livro):
    assert api.post(f"/livros/{ISBN}/exemplares", headers=bib, json={"codigo": "AB-0001"}).status_code == 409
    assert api.post(f"/livros/{ISBN}/exemplares", headers=bib, json={"codigo": "ab-1"}).status_code == 422
    r = api.patch("/exemplares/AB-0001", headers=bib, json={"status": "indisponível"})
    assert r.json()["status"] == "indisponível"
    r = api.patch("/exemplares/AB-0001", headers=bib, json={"status": "emprestado"})
    assert r.json()["detail"]["codigo"] == "status_controlado_por_emprestimo"
    assert api.delete("/exemplares/AB-0001", headers=bib).status_code == 204
    assert api.get(f"/livros/{ISBN}/exemplares", headers=bib).json() == []
