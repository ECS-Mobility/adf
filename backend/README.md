# backend — API FastAPI de Adiestra

Python 3.12 · FastAPI · SQLAlchemy 2 + Alembic · Pydantic v2.

## Endpoints (fase 1)
- `GET /api/v1/health` — estado del servicio + conectividad a la BD.
- `GET /api/v1/version` — versión y hash de commit.
- `GET /api/docs` — OpenAPI (documentación viva).

## Desarrollo local
```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements-dev.txt
pytest
```

## Migraciones
Solo vía Alembic (nunca DDL manual):
```bash
alembic upgrade head
alembic revision -m "descripcion"
```
En fase 1 no hay modelos aún; `env.py` usa `target_metadata = None`.
