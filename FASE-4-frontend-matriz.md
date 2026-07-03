# FASE 4 — Frontend: matriz de polivalencia y gestión

## Objetivo

La interfaz que sustituye funcionalmente al Access para RRHH: matriz interactiva,
ficha de trabajador y CRUD de las entidades principales. Moderna, rápida y sobria —
herramienta industrial, no landing page.

## Tareas

1. **Matriz de polivalencia** (pantalla principal):
   - Grid empleados (filas) × funciones (columnas) con celda coloreada por nivel
     (escala discreta, definida en fase 2). Virtualizada si hace falta (309×32 celdas).
   - Filtros combinables: área, turno, función, estado del adiestramiento, texto libre.
   - Click en celda → panel lateral con historial completo (adiestramientos, horas
     semanales, valoraciones) y accesos a acciones.
   - Fila/columna con agregados: nº de aptos por función, nº de funciones por empleado.
   - Indicador visual de single point of failure (función con < N aptos, N configurable).
   - Export a XLSX de la vista filtrada (lo pedirán, seguro).
2. **Ficha de trabajador**: datos, timeline de adiestramientos, gráfica de progresión
   de valoraciones, funciones aptas.
3. **Gestión de adiestramientos**: alta (empleado + función + encargado + instructor),
   registro de seguimiento semanal, transición de estados, cierre con apto/eficacia.
4. **CRUD** de funciones/actividades (con versionado de revisiones), comité, planes
   de acción y plan anual.
5. **Diseño**: sistema de componentes propio ligero (sin frameworks UI pesados),
   modo claro por defecto, tipografía y densidad pensadas para tablas grandes.
   Responsive down to tablet (el móvil de planta es fase 5).
6. Tests vitest de componentes críticos (celda de matriz, filtros, formulario de
   adiestramiento) + un e2e básico con Playwright del flujo alta→seguimiento→cierre.

## Fuera de alcance

- PDF IM06, alertas y vista de planta (fase 5).
- Módulo de solicitudes de formación (pendiente de decisión de negocio).

## Criterio de cierre

Erik navega la matriz con el fixture completo desde la LAN y valida UX; el flujo
completo de un adiestramiento se puede hacer sin tocar la BD a mano; tests en verde.
Idealmente, demo a la persona de RRHH que usa el Access hoy y lista de ajustes.
