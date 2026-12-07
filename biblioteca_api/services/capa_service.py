"""Busca a capa dos livros na Open Library (gratuita, sem chave)."""
import asyncio
import logging
import unicodedata

import httpx

from core.config import settings
from core.database import get_db

log = logging.getLogger(__name__)

_COVERS = "https://covers.openlibrary.org/b"
_BUSCA = "https://openlibrary.org/search.json"
_CABECALHOS = {"User-Agent": "biblioteca-api/1.0"}


def _normalizar(texto: str) -> str:
    """Minúsculas e sem acentos, para comparar títulos."""
    sem_acento = unicodedata.normalize("NFKD", texto).encode("ascii", "ignore").decode()
    return " ".join(sem_acento.lower().split())


def _mesmo_titulo(a: str, b: str) -> bool:
    a, b = _normalizar(a), _normalizar(b)
    return bool(a and b) and (a in b or b in a)


async def _por_isbn(http: httpx.AsyncClient, isbn: str, titulo: str) -> str | None:
    """Capa da edição com este ISBN, se o título bater com o nosso."""
    resposta = await http.get(_BUSCA, params={"isbn": isbn, "fields": "title", "limit": 1})
    resposta.raise_for_status()
    docs = resposta.json().get("docs", [])
    # Confere o título: um ISBN errado pode ser de outro livro.
    if not docs or not _mesmo_titulo(docs[0].get("title", ""), titulo):
        return None
    url = f"{_COVERS}/isbn/{isbn}-M.jpg"
    # default=false: 404 se a edição não tiver capa.
    resposta = await http.head(url, params={"default": "false"})
    return url if resposta.status_code == 200 else None


async def _por_titulo(http: httpx.AsyncClient, titulo: str, autor: str) -> str | None:
    """Capa por título e autor, preferindo edições em português."""
    resposta = await http.get(_BUSCA, params={
        "title": titulo,
        "author": autor,
        "lang": "por",
        "fields": "key,cover_i,editions,editions.key,editions.cover_i",
        "limit": 5,
    })
    resposta.raise_for_status()
    for obra in resposta.json().get("docs", []):
        # `editions` traz a edição mais relevante no idioma pedido.
        edicoes = (obra.get("editions") or {}).get("docs") or [{}]
        if capa := edicoes[0].get("cover_i") or obra.get("cover_i"):
            return f"{_COVERS}/id/{capa}-M.jpg"
    return None


async def buscar_capa(isbn: str, titulo: str, autor: str) -> str | None:
    """URL da capa: primeiro pelo ISBN, depois por título e autor. None se não achar."""
    if not settings.buscar_capas:
        return None
    try:
        async with httpx.AsyncClient(timeout=10, headers=_CABECALHOS, follow_redirects=True) as http:
            return await _por_isbn(http, isbn, titulo) or await _por_titulo(http, titulo, autor)
    except (httpx.HTTPError, ValueError) as erro:
        # Sem internet ou serviço fora: o livro fica sem capa.
        log.warning("Falha ao buscar capa de %s: %r", isbn, erro)
    return None


async def preencher_capas() -> None:
    """Busca a capa dos livros que ainda não têm (ex.: cadastrados sem internet)."""
    db = get_db()
    docs = await db.livros.find({"capa_url": None}).to_list()
    achadas = 0
    for doc in docs:
        if url := await buscar_capa(doc["_id"], doc["titulo"], doc["autor"]):
            await db.livros.update_one({"_id": doc["_id"]}, {"$set": {"capa_url": url}})
            achadas += 1
    if docs:
        log.info("Capas encontradas: %d de %d livro(s)", achadas, len(docs))


def preencher_capas_em_segundo_plano() -> asyncio.Task | None:
    """Roda preencher_capas sem atrasar a subida da API."""
    if not settings.buscar_capas:
        return None
    return asyncio.create_task(preencher_capas())
