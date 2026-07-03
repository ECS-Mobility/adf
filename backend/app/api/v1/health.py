"""Endpoints de salud y versión (fase 1)."""
from fastapi import APIRouter, Depends
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.api.v1.schemas import HealthCheck, HealthResponse, VersionResponse
from app.config import get_settings
from app.db import get_session
from app.logging_config import get_logger

router = APIRouter()
log = get_logger()


def check_db(session: Session) -> bool:
    """True si la BD responde a un SELECT 1."""
    try:
        session.execute(text("SELECT 1"))
        return True
    except Exception as exc:  # noqa: BLE001 - queremos degradar, no romper
        log.warning("db_health_failed", error=str(exc))
        return False


@router.get("/health", response_model=HealthResponse, tags=["infra"])
def health(session: Session = Depends(get_session)) -> HealthResponse:
    """Estado del servicio y conectividad a la BD. Devuelve 200 siempre;
    `status` = "degraded" si la BD no responde, para que el frontend lo pinte."""
    db_ok = check_db(session)
    return HealthResponse(
        status="ok" if db_ok else "degraded",
        checks=HealthCheck(api="ok", db="ok" if db_ok else "error"),
    )


@router.get("/version", response_model=VersionResponse, tags=["infra"])
def version() -> VersionResponse:
    """Versión de la aplicación y hash del commit (inyectado en el build)."""
    s = get_settings()
    return VersionResponse(version=s.app_version, commit=s.git_commit)
