from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Configurações lidas das variáveis de ambiente ou do .env."""

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    mongo_url: str = "mongodb://localhost:27017"
    mongo_db: str = "biblioteca"

    # Sem valor padrão: a API não sobe sem um segredo próprio.
    jwt_secret: str = Field(min_length=32)
    jwt_expira_minutos: int = 60 * 8
    reset_senha_expira_minutos: int = 15

    # Regras de empréstimo e multa
    prazo_emprestimo_dias: int = 14
    max_renovacoes: int = 2
    multa_por_dia: float = 1.0
    fuso_horario: str = "America/Sao_Paulo"

    # Primeiro bibliotecário, criado se ainda não houver nenhum.
    admin_nome: str = "Administrador"
    admin_email: str | None = None
    admin_senha: str | None = None
    admin_matricula: str = "ADM-0001"

    # Contas de teste com senha conhecida. Desligue em produção.
    contas_demo: bool = True

    # Livros de exemplo, cadastrados se o acervo estiver vazio.
    acervo_demo: bool = True

    # Busca capas na Open Library. Desligue se a API não tiver internet.
    buscar_capas: bool = True


settings = Settings()
