"""Modelos de respuesta (Pydantic v2) de la API v1."""
from pydantic import BaseModel


class HealthCheck(BaseModel):
    api: str
    db: str


class HealthResponse(BaseModel):
    status: str  # "ok" | "degraded"
    checks: HealthCheck


class VersionResponse(BaseModel):
    version: str
    commit: str
