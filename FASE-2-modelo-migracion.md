# FASE 2 — Modelo de datos y migración con reconciliación

## Objetivo

Esquema Postgres definitivo (SPEC §3) y migración completa de los datos del Access,
con un informe de reconciliación que demuestre que no se ha perdido ni corrompido nada.
Es el punto de no retorno del proyecto: se revisa con máximo rigor.

## Tareas

1. **Cerrar el modelo**: partir del borrador de SPEC §3 y del informe de fase 0.
   Presentar a Erik el DDL propuesto (diagrama + migración Alembic inicial) ANTES de
   implementar la carga. Decisiones a validar explícitamente con él:
   - Fórmula del nivel de polivalencia (combinación de apto/eficacia/conocimiento/rendimiento).
   - Cómo normalizar actividades: `FuncActiv` mezcla catálogo y relación; el patrón
     de ids (p. ej. 2903 = función 29, actividad 03) sugiere clave compuesta encubierta.
   - Qué hacer con el histórico de `HorasCursoSemana` cuyo formato de periodo es
     AASS (año-semana).
2. **Constraints reales**: FKs, NOT NULL donde el análisis de fase 0 lo permita,
   CHECKs para rangos (conocimiento 1-4, rendimiento 1-3), UNIQUE donde aplique.
   Documentar cada fila origen que viole una constraint y cómo se resuelve.
3. **Script de migración** `scripts/migrate_access.py`: lee los CSV de `data/raw/csv/`,
   limpia tipos (id_rh a integer, booleanos coherentes, fechas), deduplica las tablas
   espejo de `AdF`, mapea a las tablas destino. Idempotente (re-ejecutable sobre BD
   limpia). El mismo script con flag `--fixtures` carga el fixture anonimizado.
4. **Informe de reconciliación** → `docs/inventario/RECONCILIACION.md`:
   - Conteo origen vs destino por entidad, con explicación de cada diferencia
     (duplicados eliminados, huérfanos excluidos, filas de tablas descartadas).
   - Muestras de verificación: para 10 empleados elegidos al azar, su historial
     completo en origen y en destino, lado a lado.
   - Totales de control: suma de horas realizadas, número de aptos, número de
     adiestramientos cerrados por año — deben cuadrar exactamente o justificarse.
5. **Vistas SQL** para las consultas de fase 0 marcadas como "traducir a vista".
6. Cargar el fixture en el entorno desplegado de fase 1 y exponer un primer endpoint
   de solo lectura (`/api/v1/employees`, paginado) para verlo desde el navegador.

## Fuera de alcance

- CRUD de escritura (fase 3).
- Sync con Izaro (futuro, fuera del alcance del proyecto inicial).

## Criterio de cierre

Informe de reconciliación cuadrado y revisado por Erik línea a línea. El entorno LAN
muestra datos (anonimizados) navegables. Migración re-ejecutada desde cero sin errores.
