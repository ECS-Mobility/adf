# ACCESO — Adiestra (fase 1)

## URL de acceso (LAN de oficina)

**http://192.168.140.109:8080**

- IP de esta VM (`nexo`, interfaz `eno1`): `192.168.140.109`.
- Puerto `8080` (HTTP). Los puertos 80 y 443 de la VM están ocupados por otro stack,
  por eso se usa 8080. Caddy escucha en `0.0.0.0`, accesible desde cualquier PC de la LAN.
- Endpoints útiles:
  - Panel: `http://192.168.140.109:8080/`
  - Salud: `http://192.168.140.109:8080/api/v1/health`
  - Versión: `http://192.168.140.109:8080/api/v1/version`
  - API docs (OpenAPI): `http://192.168.140.109:8080/api/docs`

## Arquitectura de despliegue

Cuatro servicios en un único stack Docker Compose; **solo Caddy publica puertos**:

| Servicio | Imagen | Puerto host | Rol |
|---|---|---|---|
| `caddy` | caddy:2-alpine | **8080** | Ingress único: sirve la SPA y proxya `/api/*` → `api` |
| `web`   | build Vite | — | Publica el build estático en un volumen compartido (`web_dist`) |
| `api`   | build FastAPI | — (interno 8000) | API `/api/v1`; aplica migraciones Alembic al arrancar |
| `db`    | postgres:16-alpine | — | Postgres interno, **sin puerto publicado** |

Todos con `restart: unless-stopped`: el stack sobrevive a reinicios de la VM sin systemd.

## Operación

Desde el directorio del proyecto:

```bash
# Levantar (build incluido). El hash de commit alimenta /api/v1/version:
GIT_COMMIT=$(git rev-parse --short HEAD) docker compose up -d --build

# Estado y salud
docker compose ps
bash scripts/smoke.sh                 # comprueba index + /api + health

# Logs
docker compose logs -f caddy          # o api / web / db

# Parar (conserva datos) / arrancar
docker compose stop
docker compose start

# Reconstruir tras cambios de código
GIT_COMMIT=$(git rev-parse --short HEAD) docker compose up -d --build
```

> Operaciones destructivas (`docker compose down -v`, que **borra los volúmenes** y
> con ellos la BD) requieren confirmación explícita de Erik. `down` a secas (sin `-v`)
> conserva los datos.

## Pendiente de hardening (fases siguientes)

- **TLS con certificado válido**: hoy HTTP plano (aceptable en fase 1: aún no circulan
  datos reales; los datos reales no se exponen hasta la auth OIDC de fase 3). El
  `deploy/Caddyfile` deja preparado el bloque comentado para ACME **DNS-01**; se
  activará cuando Erik cree el registro en el **DNS interno** y aporte el **FQDN** y
  las credenciales del proveedor DNS. No se ha inventado ningún dominio.
- **Restricción por VLAN / exposición controlada**: la decisión de limitar el acceso
  (VLAN, Tailscale/ACLs) se tomará con Erik en fase 3.
- **Autenticación**: OIDC contra Microsoft Entra ID (fase 3). Hasta entonces, sin login
  y sin datos reales.
- **Puertos 80/443**: si se liberan en la VM (o se coordina con el otro stack), se
  puede mover Caddy a 80/443.
