# CLAUDE.md — Proyecto Adiestra (matriz de polivalencia ECS Mobility)

## Qué es este proyecto

Migración de una base Access (`Adiestramiento.accdb`) de gestión de adiestramientos y
matriz de polivalencia de operarios a una aplicación web moderna. Cliente interno:
RRHH y encargados de planta de ECS Mobility (~309 empleados, 32 funciones).

El trabajo se organiza por fases. La fase activa está en `docs/fases/`. **No empieces
una fase sin que Erik haya dado por cerrada la anterior.**

## Stack (cerrado, no proponer alternativas salvo bloqueo justificado)

- Backend: Python 3.12, FastAPI, SQLAlchemy 2 + Alembic, Pydantic v2
- BD: PostgreSQL 16 (contenedor propio del stack)
- Frontend: Vue 3 + Vite (SPA, Composition API, TypeScript), sin SSR
- Ingress: Caddy (TLS y reverse proxy)
- Orquestación: Docker Compose (un único stack autocontenido)
- Scheduler: APScheduler dentro del backend
- Capa IA: servidor MCP fino sobre la API (fase 6)
- Auth: OIDC contra Microsoft Entra ID (fase 3; hasta entonces, sin auth y sin datos reales expuestos)

## Reglas de datos — OBLIGATORIAS

1. `Adiestramiento.accdb` y cualquier export con datos reales viven SOLO en `data/raw/`
   (en `.gitignore`). **Nunca** se comitean datos personales reales: ni nombres, ni
   fechas de nacimiento, ni contratos.
2. Los tests y el desarrollo corren SIEMPRE contra el fixture anonimizado
   `data/fixtures/` (generado en fase 0, sí versionado).
3. El servicio no expone datos reales en red hasta que la auth OIDC esté activa (fase 3).
4. Secretos en `.env` (en `.gitignore`); `.env.example` sí se versiona.

## Reglas de trabajo

- Idioma: código e identificadores en inglés; comentarios, docs, mensajes de UI y
  commits en español.
- Commits: conventional commits (`feat:`, `fix:`, `docs:`, `chore:`...), pequeños y atómicos.
- Tests: pytest en backend, vitest en frontend. Cada endpoint nuevo lleva test de
  integración. No se cierra una fase con tests en rojo.
- Migraciones de BD solo vía Alembic; nunca DDL manual.
- Sin abstracciones especulativas: no crear capas "por si acaso".
- Logging estructurado desde el primer endpoint.
- Ante ambigüedad funcional (qué significa un campo del Access, qué flujo replicar):
  PREGUNTAR a Erik, no inventar.
- Operaciones destructivas (drop de tablas, borrado de datos, `docker compose down -v`):
  pedir confirmación explícita.
- No tocar configuración de red del host, firewall ni DNS corporativo sin confirmación.

## Comandos de referencia

- Levantar stack dev: `docker compose up -d --build`
- Tests backend: `cd backend && pytest`
- Tests frontend: `cd frontend && npm run test`
- Migraciones: `cd backend && alembic upgrade head`
- Lectura del Access (requiere `mdbtools`): `mdb-tables -1 data/raw/Adiestramiento.accdb`

## Contexto del despliegue

Esta máquina es la VM de digitalización de ECS Mobility, dentro de la red de empresa.
Erik trabaja por SSH. La app debe ser accesible desde la LAN de oficina lo antes
posible (fase 1) para poder revisar visualmente cada iteración desde el navegador.
