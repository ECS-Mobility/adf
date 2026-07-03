# Adiestra — gestión de adiestramientos y matriz de polivalencia (ECS Mobility)

Migración del Access `Adiestramiento.accdb` a una aplicación web interna. Ver
`SPEC.md` (qué se construye) y `CLAUDE.md` (reglas de trabajo). El trabajo va por
fases (`FASE-*.md`); no se abre una fase sin cerrar la anterior.

## Estructura
```
backend/    API FastAPI (Python 3.12, SQLAlchemy 2 + Alembic)
frontend/   SPA Vue 3 + Vite (TypeScript)
deploy/     Caddyfile e infraestructura de despliegue
mcp/        servidor MCP (fase 6)
docs/       inventario del Access, documentos de fase
data/raw/   .accdb y exports reales — GITIGNORED (nunca en git)
data/fixtures/  datos anonimizados versionados (para desarrollo y tests)
scripts/    utilidades de arqueología y anonimización (fase 0)
```

## Arranque rápido (dev)
```bash
cp .env.example .env          # ajusta POSTGRES_PASSWORD
GIT_COMMIT=$(git rev-parse --short HEAD) docker compose up -d --build
```
URL de acceso en la LAN y operación: `deploy/ACCESO.md`.

## Tests
```bash
cd backend && pytest
cd frontend && npm install && npm run test
```
