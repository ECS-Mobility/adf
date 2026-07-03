"""Punto de entrada de la API FastAPI (Adiestra)."""
import time
import uuid

import structlog
from fastapi import FastAPI, Request

from app.api.v1.router import api_router
from app.config import get_settings
from app.logging_config import configure_logging, get_logger

settings = get_settings()
configure_logging(settings.log_level)
log = get_logger()

app = FastAPI(
    title="Adiestra API",
    version=settings.app_version,
    docs_url="/api/docs",
    openapi_url="/api/openapi.json",
)


@app.middleware("http")
async def log_requests(request: Request, call_next):
    """Logging estructurado por petición con id de correlación."""
    request_id = str(uuid.uuid4())
    structlog.contextvars.bind_contextvars(request_id=request_id, path=request.url.path)
    start = time.perf_counter()
    try:
        response = await call_next(request)
    except Exception:
        elapsed_ms = round((time.perf_counter() - start) * 1000, 1)
        log.exception("request_error", method=request.method, ms=elapsed_ms)
        structlog.contextvars.clear_contextvars()
        raise
    elapsed_ms = round((time.perf_counter() - start) * 1000, 1)
    log.info("request", method=request.method, status=response.status_code, ms=elapsed_ms)
    structlog.contextvars.clear_contextvars()
    response.headers["X-Request-ID"] = request_id
    return response


app.include_router(api_router)
