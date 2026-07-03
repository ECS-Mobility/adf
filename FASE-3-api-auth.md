# FASE 3 — API completa, autenticación OIDC y auditoría

## Objetivo

API REST completa sobre el modelo de fase 2, autenticación real contra Microsoft
Entra ID con roles, y auditoría de cambios. Al cierre de esta fase el sistema puede
empezar a contener datos reales.

## Tareas

1. **Contrato de API** bajo `/api/v1`: CRUD de empleados, funciones, actividades,
   adiestramientos (con transiciones de estado: abierto → en seguimiento → examinado
   → cerrado), registro semanal, comité, planes de acción, plan anual. Paginación,
   filtrado y ordenación consistentes. Errores con formato uniforme (RFC 7807).
2. **OIDC con Entra ID** (Authorization Code + PKCE en la SPA; validación de JWT en
   la API):
   - Claude Code implementa el flujo con valores de configuración en `.env`
     (`OIDC_TENANT_ID`, `OIDC_CLIENT_ID`, etc.). **El registro de la app en Entra,
     los secretos y los grupos los crea Erik a mano** — pedirle los valores, no
     inventarlos ni intentar automatizar su creación.
   - Roles por grupos de Entra: `adiestra-admin` (RRHH), `adiestra-encargado`
     (escritura de registro en planta), `adiestra-lectura` (dirección/calidad).
     Mapeo grupo→rol configurable en `.env`.
   - Modo dev: bypass de auth SOLO si `AUTH_MODE=dev` y entorno no-producción, con
     usuario simulado. Prohibido en el compose de producción.
3. **Autorización**: matriz endpoint × rol documentada en `docs/PERMISOS.md` y
   testeada (test parametrizado que recorre la matriz).
4. **Auditoría**: tabla `audit_log` (quién, cuándo, entidad, acción, diff JSON) escrita
   desde la capa de servicio en toda mutación. Endpoint de consulta solo para admin.
5. **TLS real**: activar en el Caddyfile el bloque ACME DNS-01 con el FQDN y las
   credenciales DNS que aporte Erik. Si aún no están disponibles, TLS interno y
   dejarlo como pendiente explícito en `deploy/ACCESO.md`.
6. **Rate limiting básico** en Caddy y cabeceras de seguridad (CSP, HSTS cuando haya TLS real).
7. Tests de integración de todos los endpoints contra el fixture (BD efímera por sesión
   de test).

## Fuera de alcance

- UI más allá de lo mínimo para probar el login (la matriz es fase 4).
- Tailscale/acceso remoto: decidir con Erik al cierre de esta fase.

## Criterio de cierre

Login real con cuenta de M365 de ECS funciona desde la LAN; la matriz de permisos
pasa sus tests; auditoría registrando mutaciones; suite completa en verde.
Revisión de Erik del contrato OpenAPI.
