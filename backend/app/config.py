"""Configuración de la aplicación (Pydantic Settings). Los valores vienen de entorno/.env."""
from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    # Conexión a Postgres del stack. En compose apunta al servicio `db`.
    database_url: str = "postgresql+psycopg://adiestra:adiestra@db:5432/adiestra"

    # Metadatos de versión (el hash de commit lo inyecta el build de Docker).
    app_version: str = "0.1.0"
    git_commit: str = "dev"

    # Nivel de log.
    log_level: str = "INFO"


@lru_cache
def get_settings() -> Settings:
    return Settings()
