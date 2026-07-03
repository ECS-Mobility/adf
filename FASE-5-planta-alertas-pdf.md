# FASE 5 — Registro en planta, alertas y PDF IM06

## Objetivo

Cerrar la paridad con el Access (hoja imprimible IM06) y añadir el valor operativo
nuevo: registro a pie de máquina y alertas proactivas.

## Tareas

1. **Vista de planta** (rol encargado): interfaz móvil-first, mínima fricción —
   seleccionar adiestramiento activo, registrar horas de la semana y valoración de
   conocimiento/rendimiento en menos de 30 segundos. Funciona en el navegador del
   móvil; nada de app nativa.
2. **PDF IM06**: generación de la hoja de adiestramiento con el formato del sistema
   de calidad. Fuente de verdad del formato: el volcado SaveAsText del informe de
   Access en `docs/access-dump/` y/o un escaneo del papel actual que aportará Erik.
   ATENCIÓN: la fidelidad la valida calidad (Jorge Prol) con el papel en la mano;
   iterar hasta visto bueno. Motor: WeasyPrint (HTML→PDF, plantilla versionada).
   Registrar fecha de emisión (equivalente al `fcImpresion` del Access).
3. **Motor de alertas** (APScheduler, evaluación diaria):
   - Contratos con fecha de fin a < X días con adiestramientos abiertos.
   - Adiestramientos sin horas registradas en ≥ X semanas.
   - Eficacias pendientes de evaluar pasados X días del apto.
   - Revisiones de actividades caducadas.
   - X configurable por tipo de alerta en BD, editable desde la UI (rol admin).
4. **Canales de salida**: email (SMTP interno de M365, credenciales de Erik) y
   webhook genérico firmado (HMAC) — este webhook es lo que consumirá OpenClaw para
   las notificaciones TTS; documentar el payload en `docs/WEBHOOK.md`.
5. **Bandeja de alertas** en la UI con estado (nueva / vista / resuelta / silenciada)
   y trazabilidad de quién la gestionó.
6. Tests: generación de PDF (golden file), disparo de cada regla de alerta con
   fixtures que fuercen la condición, firma del webhook.

## Fuera de alcance

- Scoring de recomendación y MCP (fase 6).

## Criterio de cierre

PDF IM06 validado por calidad; alertas dispara ndo correctamente contra el fixture y
llegando por email y webhook; registro en planta probado desde un móvil real en la
LAN. Tests en verde.
