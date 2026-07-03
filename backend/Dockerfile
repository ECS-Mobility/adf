# Backend FastAPI — build multi-stage.
FROM python:3.12-slim AS base
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# --- deps ---
FROM base AS deps
WORKDIR /install
COPY requirements.txt .
RUN pip install --prefix=/install/deps -r requirements.txt

# --- runtime ---
FROM base AS runtime
WORKDIR /app
COPY --from=deps /install/deps /usr/local
COPY . .

# Hash de commit inyectado en build para /api/v1/version
ARG GIT_COMMIT=dev
ENV GIT_COMMIT=${GIT_COMMIT}

# Usuario no root
RUN useradd -m -u 10001 app && chown -R app:app /app
USER app

EXPOSE 8000
# Al arrancar: aplica migraciones (en fase 1 solo crea la tabla de versión) y sirve.
CMD ["sh", "-c", "alembic upgrade head && uvicorn app.main:app --host 0.0.0.0 --port 8000"]
