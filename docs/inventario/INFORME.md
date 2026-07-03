# Informe de inventario — Fase 0 (extracción del Access `Adiestramiento.accdb`)

> Estado: **para revisión de Erik**. No se arranca la fase 1 sin su visto bueno.
> Fecha de extracción: 2026-07-03. Herramienta: `mdbtools` (formato origen ACE12).
> Artefactos generados:
> - `docs/inventario/schema-origen.sql` — esquema volcado a dialecto Postgres.
> - `data/raw/csv/*.csv` — un CSV por tabla (gitignored, datos reales).
> - `docs/inventario/queries/*.sql` — 21 consultas relevantes; `queries/internas/` — 38 internas.
> - `scripts/analyze.py` — análisis de anomalías reproducible.

---

## 1. Resumen ejecutivo

- 28 tablas en el `.accdb`. **13 se migran**, **10 se descartan**, **5 vacías quedan "a decidir"** (módulo de formación a medio construir).
- 59 consultas guardadas: **21 relevantes** (informes/lógica de negocio) y **38 internas** de formularios (`~sq_*`, `~TMPCLP*`), que solo se listan.
- Integridad referencial **buena en el núcleo** (AdF→MT, AdF→Funciones, FuncActiv→Funciones: 0 huérfanos), pero **rota en el seguimiento semanal** (42 filas de `HorasCursoSemana` apuntan a un `id_AdF` inexistente) y en catálogos (contratos y áreas).
- Principales suciedades a normalizar: `apto` como texto libre con 10 variantes en `HorasCursoSemana`, `rendimiento`=0 fuera de rango, áreas con abreviaturas inconsistentes, y una colisión de `id_AdF`.
- **11 preguntas abiertas** para Erik/RRHH al final (§5). Ninguna bloquea la generación del fixture; sí afectan al modelado de la fase 2.

---

## 2. Inventario tabla por tabla

Leyenda: **MIGRAR** / **DESCARTAR** / **DECIDIR**.

| Tabla | Filas | Decisión | Destino / Justificación |
|---|---:|---|---|
| `MT` | 309 | **MIGRAR** | Maestro de empleados → `employee`. Núcleo del sistema. |
| `Funciones` | 32 | **MIGRAR** | Catálogo de funciones → `role_function`. |
| `FuncActiv` | 223 | **MIGRAR** | Horas teóricas por función-actividad → `activity` + `function_activity`. Fuente vigente (col. "Revisión 09/2025"). |
| `AdF` | 269 | **MIGRAR** | Adiestramientos → `training`. Núcleo. |
| `HorasCursoSemana` | 663¹ | **MIGRAR** | Seguimiento semanal → `weekly_tracking`. Requiere limpieza fuerte (ver §4). |
| `DescrContratos` | 9 | **MIGRAR** | Catálogo tipos de contrato → `contract_type`. |
| `Area` | 10 | **MIGRAR** | Catálogo de áreas → `area`. Reconciliar con textos de `MT.Area` (§4). |
| `tblComiteAdf` | 7 | **MIGRAR** | Miembros del comité → `committee_member`. |
| `tblAsistenciaComite` | 49 | **MIGRAR** | Asistencia al comité → `committee_attendance`. |
| `t_PlanesAccion` | 4 | **MIGRAR** | Planes de acción → `action_plan`. |
| `t_SeguimientoAccion` | 1 | **MIGRAR** | Seguimiento de planes → `action_followup`. |
| `tblSolicitudFormacion` | 6 | **MIGRAR** | Flujo de solicitudes (cabecera) → `training_request`. Modelo sí; UI después (SPEC §4). |
| `tblSolicitudPersonal` | 40 | **MIGRAR** | Líneas de solicitud → `training_request_person`. |
| `tblPlanFormacion` | 23 | **DECIDIR** | Plan anual de formación. Migrable, pero coexiste con snapshot fechado (abajo). Confirmar cuál es el vigente. |
| `tblAreasCursos` | 9 | **DECIDIR** | Catálogo de áreas de curso. Útil solo si se implementa el módulo de formación. |
| `tblIdiomas` | 2 | **DECIDIR** | Catálogo de idiomas. Solo 2 filas; probablemente residual. |
| `tblFormadores` | 0 | **DECIDIR** | Catálogo de formadores **vacío**. El SPEC lo listaba como catálogo; en la práctica no se usa. |
| `tblFormacion` | 0 | **DECIDIR** | Módulo formación a medio construir (SPEC): modelar, no migrar datos, UI fuera de alcance. |
| `tblFormacionPersonal` | 0 | **DECIDIR** | Ídem. |
| `tblValoracionFormacion` | 0 | **DECIDIR** | Ídem. |
| `tblAccionFormativa` | 0 | **DECIDIR** | Ídem. |
| `tblPlanFormacion 08062026` | 23 | **DESCARTAR** | Snapshot fechado en el nombre (regla SPEC). Mismo contenido que `tblPlanFormacion`. |
| `ActividadesOLD` | 198 | **DESCARTAR** | Versión antigua de actividades. **Ojo**: la consulta `HTeoricasFuncion` aún la usa (§3, §5-Q3). |
| `ActividadesOLD1` | 162 | **DESCARTAR** | Otra versión antigua de actividades. |
| `AsistenciaCursos` | 123 | **DESCARTAR** | Copia desnormalizada de `AdF` (SPEC). |
| `Cursos_Funciones` | 123 | **DESCARTAR** | Copia desnormalizada de `AdF` (SPEC). |
| `AdF_PendientesImprimir` | 1 | **DESCARTAR** | Consulta materializada del flujo de impresión (SPEC). Se reconstruye como vista/endpoint. |
| `~TMPCLP150091` | 212 | **DESCARTAR** | Portapapeles temporal de Access. |
| `~TMPCLP323381` | 162 | **DESCARTAR** | Portapapeles temporal de Access. |

¹ `HorasCursoSemana`: 663 registros lógicos; el fichero CSV tiene 664 líneas porque un registro contiene un salto de línea embebido en `OBSERVACIONES` (el parser lo une correctamente → 662 filas parseadas + esa multilínea = 663).

**Nota sobre `id`s serial**: `mdb-schema` marcó como `SERIAL` los autonuméricos de Access (`Area.Id`, `t_SeguimientoAccion`, `tblFormadores.Id`, `tblSolicitudPersonal.id_Linea`, etc.). Se respetará en el modelado, pero en Postgres las PK se decidirán en fase 2 (§4-A).

---

## 3. Inventario de consultas (21 relevantes)

Extraídas con `mdb-queries`. **Limitación importante de la herramienta**: `mdb-queries` **no exporta las cláusulas `JOIN`** definidas en el diseñador de Access; devuelve el `FROM` con tablas separadas por comas y solo el `WHERE` de filtro. Las relaciones (`AdF.id_RH = MT.id_RH`, etc.) hay que reconstruirlas al reimplementar. Por eso varias consultas aparecen como productos cartesianos.

| Consulta | Qué hace (leído del SQL) | Decisión |
|---|---|---|
| `c_ADFActivos` | Adiestramientos abiertos (`FcFin IS NULL`) de un encargado, con horas teóricas y días transcurridos. | → **vista SQL** (base de "adiestramientos activos"). |
| `ConsultaTemporalV1` | `SELECT * FROM c_ADFActivos`. Envoltorio trivial. | **DESCARTAR** (redundante). |
| `QryAnalisisAdF` | Por función: nº de adiestramientos abiertos y días medio/mín/máx transcurridos. Detecta adiestramientos estancados. | → **endpoint** (alerta "estancados", SPEC §4.12). |
| `QryResumenAdF` | Por `id_AdF`: suma de horas, máx/media de conocimiento y rendimiento, última observación. | → **vista SQL** (agregado base del seguimiento). |
| `QryFichaTrabajador` | Ficha del trabajador: sus adiestramientos + resumen de `QryResumenAdF`. | → **endpoint** (ficha de trabajador, SPEC §4). |
| `QryAnalisisCualificacion` | Por periodo/área/función: media de conocimiento y rendimiento + histograma de niveles. | → **endpoint** (informe de cualificación). |
| `QryIncidencias` | Semanas con `HRealizadas = 0` (sin actividad), priorizando funciones 24/30/6. | → **endpoint** (incidencias). Ver §5-Q8 sobre esas funciones. |
| `QryInformeSemanal` | Detalle semanal por trabajador (horas, apto). | → **vista/endpoint** (informe semanal). |
| `QryResumenSemanal` | Por periodo: nº personas, horas totales, nº aptos, nº semanas a cero. | → **endpoint** (informe semanal agregado). |
| `QryAsistenciaComite` | Asistencia al comité por periodo (miembro × periodo). | → **vista/endpoint** (comité). |
| `QrySolicitudesPendientes` | Solicitudes de formación ordenadas por fecha, con estado/pendiente de enviar. | → **endpoint** (bandeja de solicitudes). |
| `QryRealizacionFormacion` | Personas de una solicitud (`id_Solicitud` parametrizado) y su asistencia. | → **endpoint** (detalle de solicitud). |
| `c_MTTotalDatos` | Empleado + descripción de contrato (join MT×DescrContratos). | → **vista SQL** (empleado enriquecido). |
| `c_Encargados` | Empleados con `Rol="Encarga"`. | → **vista** (lista de encargados). Ver §5-Q6. |
| `ConsultaInstructores` | Empleados con `Rol` instructor o encargado. | → **vista** (lista de instructores). |
| `HTeoricasFuncion` | Suma de horas teóricas por función **desde `ActividadesOLD`**. | **REEMPLAZAR**: recalcular desde `FuncActiv` (vigente), no desde la tabla OLD. Ver §5-Q3. |
| `c_THorasEncursoAdf` | Suma de horas realizadas por `id_AdF`. | → cubierto por `QryResumenAdF`; **descartar** como consulta suelta. |
| `HorasCursoSemana_Consulta` | `SELECT` plano de `HorasCursoSemana`. | **DESCARTAR** (equivale a la tabla). |
| `c_PlanesAccion` | Semáforo de planes por fecha límite (Rojo/Amarillo/Verde/Gris). | → **lógica de presentación** en frontend/endpoint (no vista). |
| `C_ActividadEspecifica` | Referencia columnas `id_W`, `id_Act`, `id_Funcion` que **no existen** en el `HorasCursoSemana` actual. | **DESCARTAR** (consulta obsoleta contra esquema viejo). Ver §5-Q7. |
| `010030_Consulta_Buscar` | Buscador de adiestramientos con `id_Encargado=36` hardcodeado. | **REEMPLAZAR** por búsqueda parametrizada (endpoint). |

Las **38 consultas internas** (`~sq_*`, `~TMPCLP*`) son row-sources de combos, subformularios e informes de Access (login, ficha, IM06, planes, solicitudes). Se listan en `docs/inventario/queries/internas/` pero **no se analizan en detalle** (regla FASE-0 §3). Su lógica real llegará con el volcado `SaveAsText` de formularios/VBA que Erik generará desde Windows (`docs/access-dump/`, pendiente).

---

## 4. Anomalías de datos detectadas (con conteos)

### A. Tipos incoherentes
- **`id_RH`**: `DOUBLE PRECISION` en el esquema de `MT`/`AdF`/`HorasCursoSemana` pero en los datos **todos los valores son enteros** (309 únicos, sin decimales). → migrar como `INTEGER`. Sin colisiones ni duplicados en `MT`.
- **`apto`/`eficacia`**:
  - En `AdF` son booleanos limpios: `Apto` = 162×`1` / 107×`0`; `Eficacia` = 69×`1` / 200×`0`.
  - En `HorasCursoSemana.APTO` es **texto libre sucio**: `''`×439, `Apto`×195, `APTO`×10, `apto`×3, `No Apto`×3, `No apto`×2, `Ato`×2 (typo), `Si`×2, `No`×1, `SI`×1. → normalizar a booleano/enum en la migración.
  - **`HorasCursoSemana.EFICACIA` está 100% vacía** (662/662). La eficacia solo se registra en `AdF`. → no migrar esa columna como dato; el modelo la deriva de `AdF`.

### B. Rangos fuera de dominio
- **`Conocimiento`** (documentado 1–4): valores presentes `1`×144, `2`×92, `3`×41, vacío×385. **Nunca se usa el 4** en los datos.
- **`Rendimiento`** (documentado 1–3): valores `0`×121, `1`×26, `2`×116, `3`×14, vacío×385. **Aparece `0`, fuera del rango documentado.** → §5-Q4.

### C. Huérfanos (integridad referencial)
- **Núcleo sano**: `AdF.id_RH`, `AdF.id_Func`, `AdF.id_Encargado`, `AdF.id_Instructor` → **0 huérfanos** contra `MT`/`Funciones`. `FuncActiv.id_Func` → 0 huérfanos.
- **`HorasCursoSemana.id_AdF`**: **42 filas** (de 661) referencian un `id_AdF` que **no existe en `AdF`** (ej. `24/0011/009`, `25/0011/031`, `25/0204/015`…). Seguimiento semanal sin adiestramiento padre. → §5-Q5.
- **`MT.Contrato`**: 2 códigos (`200`, `421`) **sin entrada en `DescrContratos`**. 10 empleados sin contrato informado.

### D. Duplicados / claves
- **`AdF.id_AdF` no es único**: la clave `24/0123/011` aparece **2 veces**, en empleados y funciones distintos (`id_RH` 170/func 6 y `id_RH` 537/func 1). → `id_AdF` **no puede ser PK**; hace falta surrogate key. Probable error de captura. → §5-Q9.
- Formato de `id_AdF`: los 269 siguen el patrón `AA/NNNN/NNN` (año/lote/secuencia). Consistente salvo la colisión.

### E. Catálogo de áreas inconsistente
- `MT.Area` usa abreviaturas que **no casan** con el catálogo `Area`: en MT aparecen `Forg Zaldibar`, `Mach Zaldibar`, `Jub Parcial`; el catálogo tiene `Forging Zaldiba`, `Machining Zaldi`, `Jubilados parci` (a su vez truncadas a 15 chars). 12 empleados con área vacía. → reconciliación de áreas en fase 2. → §5-Q10.

### F. Campo `Nivel` mezcla conceptos
- `MT.Nivel` combina niveles operativos (`Nivel 1`…`Nivel 5`) con categorías profesionales, varias **aparentemente truncadas a ~7 chars**: `ETT - T`, `Tec. Ta`, `Tec. Of`, `Encarga`, `Direcci`, `Adminis`, `BECARIO`. 13 vacíos. → §5-Q2.

### G. Formato de fechas
- `mdb-export` vuelca fechas en formato **US `MM/DD/YY HH:MM:SS`** (ej. `08/06/23` = 6-ago-2023). A tener en cuenta al parsear en la migración (fase 2). 177/309 empleados tienen `Fecha fin`; 132 nulas (indefinidos).

### H. Cobertura de actividades
- `FuncActiv` solo cubre **23 de las 32 funciones**. 9 funciones **sin actividades** (sin horas teóricas): `18 Operación Robot`, `20 luk2`, `21 Línea Coroa`, `22 Línea Perardi`, `23 Prensa 27`, `25 Prensa 518`, `26 Prensa 31 y 32`, `27 LUK6`, `28 Granalladora 517 + celula de carga`. (`luk2` parece nombre de prueba.) → §5-Q8.

### I. Columnas con espacios/tildes
- Nombres físicos con espacios/tildes/símbolos: `Hoja revision`, `Revisión 09/2025`, `Nº`, `Centro de Produ`, `Fecha fin`, `medios didácticos / documentación`, `Acción`. → renombrar a snake_case inglés en el modelo destino (regla CLAUDE.md).

---

## 5. Preguntas abiertas para Erik / RRHH

> No he inventado semántica para ninguna de estas; quedan a la espera de tu respuesta y no bloquean el fixture, pero sí el modelado (fase 2).

1. **`SITU` (A/R)**: la columna `MT.SITU` es `A`×155 / `R`×154. ¿Significa Alta/Baja (activo/no activo)? ¿Es el filtro de "empleado vigente"? Lo necesito para saber quién entra en la matriz de polivalencia.
2. **`Nivel`**: ¿es un único campo que mezcla nivel operativo y categoría profesional, o deberían ser dos campos distintos? ¿Los valores tipo `Tec. Ta`, `Direcci`, `Encarga` están truncados en origen o son así a propósito?
3. **Horas teóricas — fuente real**: la consulta `HTeoricasFuncion` suma desde `ActividadesOLD` (a descartar), pero el SPEC dice que la fuente vigente es `FuncActiv` ("Revisión 09/2025"). ¿Confirmas que la fuente correcta es `FuncActiv` y que `ActividadesOLD` se puede descartar sin perder el cálculo de horas?
4. **`Rendimiento = 0`**: aparece 121 veces pese a que el rango documentado es 1–3. ¿Qué significa el 0: "no evaluado", "no aplica", o un valor real? ¿Y por qué `Conocimiento` nunca llega a 4?
5. **42 seguimientos huérfanos**: hay 42 filas de `HorasCursoSemana` cuyo `id_AdF` no existe en `AdF` (varios de patrón `25/0011/...`, `25/0204/...`). ¿Son adiestramientos borrados, de otro año no cargado, o errores? ¿Los migramos, los descartamos o los enlazamos manualmente?
6. **`Rol` casi vacío**: 295 de 309 empleados tienen `Rol` vacío; solo 12 `Encarga` + 2 `Instructor`. ¿Es correcto que el rol solo marque a encargados/instructores, y el resto sean operarios por defecto?
7. **`C_ActividadEspecifica`**: referencia columnas (`id_W`, `id_Act`, `id_Funcion`) que ya no existen en `HorasCursoSemana`. ¿La descartamos definitivamente o hubo una estructura anterior de seguimiento que deberíamos conocer?
8. **Funciones prioritarias 24/30/6**: `QryIncidencias` ordena dando prioridad a las funciones 24, 30 y 6. ¿Qué son y por qué son prioritarias? (afecta a alertas).
9. **`id_AdF` duplicado `24/0123/011`**: dos adiestramientos distintos comparten esa clave. ¿Es un error a corregir (y con qué id se queda cada uno) o el id_AdF puede repetirse legítimamente?
10. **Reconciliación de áreas**: ¿el catálogo `Area` (10 valores) es la lista maestra oficial? Si es así, mapeo las abreviaturas de `MT.Area` contra él; ¿me confirmas los equivalentes de `Forg Zaldibar`, `Mach Zaldibar`, `Jub Parcial` y qué hacer con los 12 empleados sin área?
11. **Módulo de formación (5 tablas vacías)**: `tblFormacion`, `tblFormacionPersonal`, `tblValoracionFormacion`, `tblAccionFormativa` y `tblFormadores` están vacías. El SPEC dice "modelar sí, UI fuera de alcance hasta decisión de RRHH". ¿Sigue en pie? ¿Y `tblIdiomas`/`tblAreasCursos` los mantenemos como catálogos o los descartamos?

---

## 6. Pendiente de aportar por Erik (fuera de esta fase)

- Volcado `SaveAsText` de formularios/informes/VBA → `docs/access-dump/` (necesario en fase 2, imprescindible en fase 5 para el IM06). Incluye el login propio, la ficha de trabajador, el informe IM06 y el flujo de impresión. La lógica de las 38 consultas internas vive ahí.

---

## 7. Fixture anonimizado — generado y verificado

- **14 tablas** volcadas a `data/fixtures/` (las 13 que se migran + `tblPlanFormacion`), versionadas.
- Generación reproducible: `scripts/anonymize.py` (Faker `es_ES`, seed fija `20260703`).
- **Qué se anonimiza**: nombres de persona (`MT.ApellidosNombre`, `tblComiteAdf`, responsables de planes y de solicitudes) con alias consistente por `id_RH`; emails corporativos reales `@ecsmobility.com` → `@example.test`.
- **Qué se preserva**: `id_RH` y todas las relaciones entre tablas, áreas, centros, turnos/MO, contratos, niveles, y **todas las fechas** de adiestramiento y antigüedad (necesarias para probar la lógica de periodos).
- **Campos de texto libre redactados** a `[anonimizado]` (no se pueden anonimizar token a token con garantías y no aportan a la lógica): `observaciones` de `AdF`, `HorasCursoSemana`, solicitudes y planes. Se conserva la señal "tenía contenido" (relevante para `QryResumenAdF`).
- **Anticolisión**: ningún token de un nombre real puede reaparecer como token de un alias falso (637 tokens reales bloqueados).
- **Sin fecha de nacimiento**: las tablas vivas no contienen `FcNac` (solo `FcAntig`/`Fecha fin`, que se conservan), por lo que el desplazamiento ±180 días descrito en la fase no aplica; el script lo contempla si apareciera.
- **Verificación** (`scripts/verify_fixture.py`, sale con error si detecta fuga): comprueba que ningún apellido/email real aparece en el fixture y que el nº de filas por tabla cuadra con el origen. **Resultado: OK** (632 tokens comprobados, 0 emails corporativos, filas cuadradas).
