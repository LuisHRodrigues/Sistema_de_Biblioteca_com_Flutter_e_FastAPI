from typing import Any

from fastapi import Request
from fastapi.responses import JSONResponse


class ErroNegocio(Exception):
    """Erro de regra de negócio, devolvido como resposta HTTP.

    Formato: {"detail": {"codigo": ..., "mensagem": ...}}. O app decide pelo `codigo`.
    """

    def __init__(self, status: int, codigo: str, mensagem: str, **extras: Any):
        self.status = status
        self.codigo = codigo
        self.mensagem = mensagem
        self.extras = extras
        super().__init__(mensagem)


class NaoEncontrado(ErroNegocio):
    def __init__(self, recurso: str, nome: str | None = None):
        # `recurso` vai no código (sem acento); `nome`, na mensagem.
        super().__init__(
            404, f"{recurso}_nao_encontrado", f"{(nome or recurso).capitalize()} não encontrado(a)"
        )


async def tratar_erro_negocio(_: Request, erro: ErroNegocio) -> JSONResponse:
    return JSONResponse(
        status_code=erro.status,
        content={"detail": {"codigo": erro.codigo, "mensagem": erro.mensagem, **erro.extras}},
    )
