from datetime import date, datetime
from zoneinfo import ZoneInfo

from core.config import settings


def hoje() -> date:
    """Data de hoje no fuso da biblioteca (os testes substituem esta função)."""
    return datetime.now(ZoneInfo(settings.fuso_horario)).date()
