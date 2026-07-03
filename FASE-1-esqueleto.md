# FASE 1 — Esqueleto desplegado y accesible en la red de empresa

## Objetivo

Que exista una URL abierta desde cualquier PC de la LAN de oficina que muestre la
aplicación viva, aunque esté casi vacía. A partir de aquí, cada iteración de cada
fase se revisa en el navegador, no por SSH. Este es el requisito prioritario: Erik
trabaja en remoto contra esta VM y necesita ver el producto, no logs.

## Tareas

1. **Estructura del monorepo** según SPEC §5, con READMEs mínimos por directorio.
2. **docker-compose.yml** con los cuatro servicios:
   - `db`: postgres:16-alpine, volumen nombrado, healthcheck, SIN puerto publicado.
   - `api`: FastAPI con `/api/v1/health` (estado propio + conectividad a db) y
     `/api/v1/version` (versión + hash de commit). Dockerfile multi-stage.
   - `web`: build de Vite servido como estáticos.
   - `caddy`: único servicio con puertos publicados. Sirve el frontend en `/` y
     proxy de `/api/*` hacia `api`.
3. **Puertos e IP**: comprobar primero qué puertos están ocupados en la VM
   (`ss -tlnp`). Preferencia: 80 y 443; si están ocupados, 8080/8443 y documentarlo.
   Caddy escucha en `0.0.0.0`. Documentar la URL resultante
   (`http://<IP-de-esta-VM>[:puerto]`) en `deploy/ACCESO.md`, incluyendo la IP real
   detectada de la VM.
4. **TLS**: en esta fase, HTTP plano o TLS interno de Caddy es aceptable porque aún
   no circula ningún dato real (invariante: sin datos reales hasta OIDC en fase 3).
   Dejar preparado en el Caddyfile el bloque comentado para ACME DNS-01, que se
   activará cuando Erik cree el registro en el DNS interno y aporte credenciales del
   proveedor DNS. No inventar dominios: preguntar a Erik el FQDN cuando toque.
5. **Frontend esqueleto**: layout base (barra lateral con las secciones futuras:
   Matriz, Empleados, Adiestramientos, Formación, Comité, Informes), página de inicio
   que consume `/api/v1/health` y muestra estado de api y db. Vue Router configurado.
6. **Arranque persistente**: `restart: unless-stopped` en todos los servicios, de modo
   que el stack sobreviva a reinicios de la VM sin systemd adicional.
7. **Tests**: test de integración del health endpoint; smoke test de que Caddy sirve
   el index y proxya `/api`.
8. `deploy/ACCESO.md`: URL, puertos, cómo levantar/parar/ver logs, y qué queda
   pendiente de hardening (TLS con certificado real, restricción por VLAN).

## Fuera de alcance

- Autenticación (fase 3).
- Cualquier dato del Access (fase 2). La BD existe pero solo con la tabla de versión
  de Alembic.
- Exposición fuera de la LAN (Tailscale/ACLs se decidirá con Erik en fase 3).

## Criterio de cierre

Erik abre `http://<IP>[:puerto]` desde su navegador en la red de empresa y ve el
esqueleto con el health en verde. `docker compose up -d` desde cero funciona en un
solo paso. Tests en verde.
