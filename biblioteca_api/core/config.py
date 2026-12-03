from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Configurações lidas de variáveis de ambiente."""

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    mongo_url: str = "mongodb://localhost:27017"
    mongo_db: str = "biblioteca"

    # Obrigatório: sem valor padrão para não subir a API com um segredo conhecido.
    jwt_secret: str = Field(min_length=32)
    jwt_expira_minutos: int = 60 * 8
    reset_senha_expira_minutos: int = 15

    # Regras de negócio
    prazo_emprestimo_dias: int = 14
    max_renovacoes: int = 2
    multa_por_dia: float = 1.0
    fuso_horario: str = "America/Sao_Paulo"

    # Primeiro bibliotecário, criado na inicialização se ainda não existir nenhum.
    admin_nome: str = "Administrador"
    admin_email: str | None = None
    admin_senha: str | None = None
    admin_matricula: str = "ADM-0001"

    # Contas fixas de demonstração (ver services/usuario_service.py).
    # Desligue com CONTAS_DEMO=false em qualquer ambiente real.
    contas_demo: bool = True

    # Livros de demonstração, cadastrados na inicialização se o acervo estiver vazio.
    acervo_demo: bool = True


settings = Settings()
