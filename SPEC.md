# SPEC — Adiestra: gestión de adiestramientos y matriz de polivalencia

## 1. Visión

Sustituir el Access `Adiestramiento.accdb` por una aplicación web interna que gestione
el ciclo completo de adiestramiento de operarios y ofrezca la matriz de polivalencia
como vista viva, con capa de análisis asistido por IA (OpenClaw/MCP) y alertas proactivas.

Usuarios: RRHH (administración completa), encargados de planta (registro de horas y
valoraciones), dirección/calidad (consulta e informes).

## 2. Origen de datos: qué contiene el Access

Tablas vivas (volumen total < 2.000 filas):

| Tabla origen | Contenido | Filas |
|---|---|---|
| `MT` | Maestro de empleados: área, turno, contrato, nivel, rol, fechas | 309 |
| `Funciones` | Catálogo de funciones/puestos | 32 |
| `FuncActiv` | Actividades por función con horas teóricas (revisión 09/2025) | 223 |
| `AdF` | Adiestramientos: encargado, instructor, fechas, apto, eficacia | 269 |
| `HorasCursoSemana` | Seguimiento semanal: horas, conocimiento (1-4), rendimiento (1-3) | 663 |
| `tblSolicitudFormacion` (+`tblSolicitudPersonal`) | Flujo de solicitudes de formación con aprobaciones | 6+40 |
| `tblComiteAdf`, `tblAsistenciaComite` | Comité de adiestramiento y asistencia | 7+n |
| `t_PlanesAccion`, `t_SeguimientoAccion` | Planes de acción | 4+1 |
| `tblPlanFormacion` | Plan anual de formación | n |
| `Area`, `DescrContratos`, `tblAreasCursos`, `tblIdiomas`, `tblFormadores` | Catálogos | pocas |

Tablas a DESCARTAR: `ActividadesOLD*`, `~TMPCLP*`, snapshots con fecha en el nombre,
y las copias desnormalizadas de `AdF` (`AsistenciaCursos`, `Cursos_Funciones`,
`AdF_PendientesImprimir` — esta última es una consulta materializada del flujo de impresión).

Tablas VACÍAS del módulo a medio construir (`tblFormacion`, `tblFormacionPersonal`,
`tblValoracionFormacion`, `tblAccionFormativa`): no migrar datos; la decisión de
implementar ese flujo es de negocio (pendiente con RRHH) — el modelo nuevo debe
contemplarlo pero su UI queda fuera de alcance hasta decisión.

Problemas de calidad conocidos (resolver en migración): `id_rh` DOUBLE en unas tablas
e INTEGER en otras; `apto`/`eficacia` BOOLEAN en `AdF` pero VARCHAR en
`HorasCursoSemana`; columnas con espacios y tildes; sin foreign keys.

Lógica no visible en el esquema: 59 consultas guardadas (`Qry*`) y
formularios/informes/VBA (login propio, ficha de trabajador, informe IM06 de calidad,
flujo de impresión de hojas de adiestramiento, informes semanales). El SQL de las
consultas es extraíble con `mdb-queries`; los formularios/VBA llegarán como volcado
`SaveAsText` que Erik añadirá a `docs/access-dump/` cuando lo genere desde Windows.

## 3. Modelo de datos destino (orientativo, cerrar en fase 2)

- `employee` — sincronizable a futuro desde ERP Izaro; incluye área, turno, contrato, fechas
- `role_function` — funciones (32)
- `activity` — actividades normalizadas (hoy incrustadas en `FuncActiv`)
- `function_activity` — horas teóricas por función-actividad, con versión de revisión
- `training` (adiestramiento) — empleado × función, encargado, instructor, fechas
  (inicio, fin, examen, cierre), apto, eficacia, observaciones, periodo de cierre
- `weekly_tracking` — periodo, horas realizadas, conocimiento (1-4), rendimiento (1-3)
- `training_request` + `training_request_person` — flujo de solicitudes (modelo sí, UI después)
- `committee_member` + `committee_attendance`
- `action_plan` + `action_followup`
- `audit_log` — quién cambió qué y cuándo (obligatorio desde fase 3)
- Catálogos: `area`, `contract_type`, `trainer`

**La matriz de polivalencia NO es una tabla**: es una vista (empleado × función) con
nivel derivado de apto/eficacia/conocimiento/rendimiento del último adiestramiento y
seguimiento. Definir la fórmula de nivel con Erik en fase 2.

## 4. Funcionalidades

### Replicadas del Access (paridad)
1. Maestro de empleados (CRUD; sync Izaro queda para futuro, fuera de alcance inicial)
2. Catálogo de funciones y actividades con horas teóricas y revisiones
3. Ciclo de vida del adiestramiento (apertura → seguimiento → examen → apto/eficacia → cierre)
4. Registro semanal de horas y valoraciones
5. Hoja de adiestramiento imprimible (PDF, formato IM06 del sistema de calidad)
6. Comité: miembros y asistencia por periodo
7. Planes de acción con seguimiento
8. Plan anual de formación
9. Informes semanales y de cualificación (traducir las `Qry*` relevantes a vistas SQL/endpoints)

### Nuevas
10. Matriz de polivalencia interactiva: heatmap empleado × función, filtros por
    área/turno/función, drill-down al historial de la celda
11. Análisis de cobertura: aptos por función y turno, single points of failure
    (funciones con < N aptos), simulación de ausencias
12. Alertas proactivas: contratos próximos a vencer, adiestramientos estancados,
    eficacias pendientes, revisiones de actividad caducadas (email + webhook OpenClaw)
13. Registro desde planta: UI responsive para encargados
14. Auditoría completa de cambios
15. Capa IA (fase 6): scoring determinista y explicable de "a quién formar"
    (gaps de cobertura + riesgo contractual + adyacencia de competencias + coste de
    oportunidad, pesos configurables) con explicación en lenguaje natural vía LLM;
    servidor MCP con tools de consulta para OpenClaw. El LLM NUNCA decide: explica,
    consulta y redacta borradores. Validación humana siempre.

## 5. Arquitectura

Monorepo:

```
adiestra/
├── CLAUDE.md
├── SPEC.md
├── docs/fases/           # documentos de fase
├── docs/access-dump/     # SaveAsText de formularios/VBA (cuando exista)
├── data/raw/             # .accdb y exports reales — GITIGNORED
├── data/fixtures/        # datos anonimizados versionados
├── backend/              # FastAPI
├── frontend/             # Vue 3 + Vite
├── mcp/                  # servidor MCP (fase 6)
├── deploy/               # Caddyfile, compose overrides
└── docker-compose.yml
```

Servicios compose: `db` (Postgres 16, sin puerto publicado al host), `api` (FastAPI),
`web` (build de Vite servido por Caddy), `caddy` (ingress único). Red interna Docker;
solo Caddy publica puertos.

## 6. Invariantes (aplican a todas las fases)

- Datos personales reales jamás en git ni en logs.
- Todo cambio de esquema vía Alembic.
- Cada fase termina con la app desplegada y accesible en la LAN, tests en verde y
  revisión de Erik.
- API versionada bajo `/api/v1`; contrato OpenAPI generado por FastAPI como documentación viva.
- Sin dependencia de servicios cloud de pago; todo autoalojado.

## 7. Fases y criterios de cierre

| Fase | Entregable | Cierre |
|---|---|---|
| 0 | Extracción e inventario del Access + fixture anonimizado | Informe de inventario revisado por Erik |
| 1 | Esqueleto desplegado y accesible en LAN | Erik abre la URL desde su navegador |
| 2 | Modelo de datos + migración con reconciliación | Informe de reconciliación cuadrado, revisado por Erik |
| 3 | API completa + OIDC Entra + auditoría | Tests de integración en verde; login real funciona |
| 4 | Matriz de polivalencia + ficha de trabajador | Revisión visual de Erik (y RRHH si procede) |
| 5 | Registro en planta + alertas + PDF IM06 | PDF validado contra el formato de calidad |
| 6 | MCP + scoring de recomendación | Tools consultables desde OpenClaw; scoring auditado |

Puntos donde la revisión humana es OBLIGATORIA y no se avanza sin ella:
reconciliación de migración (fase 2), credenciales y grupos de Entra (fase 3, los
configura Erik), formato del PDF IM06 (fase 5), pesos del scoring (fase 6).
