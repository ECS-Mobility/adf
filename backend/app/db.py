"""Motor y sesión de SQLAlchemy 2."""
from collections.abc import Iterator

from sqlalchemy import create_engine
from sqlalchemy.orm import Session, sessionmaker

from app.config import get_settings

_settings = get_settings()

engine = create_engine(_settings.database_url, pool_pre_ping=True, future=True)
SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False, future=True)


def get_session() -> Iterator[Session]:
    """Dependencia FastAPI: una sesión por petición."""
    session = SessionLocal()
    try:
        yield session
    finally:
        session.close()
