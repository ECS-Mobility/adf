# FASE 0 — Extracción e inventario del Access

## Objetivo

Extraer todo lo extraíble del `.accdb`, producir un inventario que permita decidir
qué se migra, qué se traduce y qué se descarta, y generar el fixture anonimizado
contra el que trabajará todo el desarrollo posterior.

## Prerrequisitos

- `Adiestramiento.accdb` en `data/raw/` (ya está).
- Instalar `mdbtools` en la máquina (`sudo apt install -y mdbtools`).
- Crear `.gitignore` ANTES del primer commit: `data/raw/`, `.env`, `__pycache__/`,
  `node_modules/`, `*.accdb`.

## Tareas

1. **Volcado de esquema**: `mdb-schema` a formato Postgres → `docs/inventario/schema-origen.sql`.
2. **Volcado de datos**: `mdb-export` de cada tabla viva a CSV → `data/raw/csv/`
   (gitignored). Registrar conteo de filas por tabla.
3. **Volcado de consultas**: `mdb-queries` para listar y extraer el SQL de las 59
   consultas guardadas → `docs/inventario/queries/` (una por fichero). Las `~sq_*` y
   `~TMPCLP*` son internas de formularios: listarlas pero no analizarlas en detalle.
4. **Informe de inventario** → `docs/inventario/INFORME.md` con:
   - Tabla por tabla: migrar / descartar / decidir, con justificación.
   - Consulta por consulta (`Qry*`, `c_*`, `C_*`): traducir a vista SQL, traducir a
     endpoint, o descartar. Explicar qué hace cada una leyendo su SQL.
   - Anomalías de datos detectadas: huérfanos (ids sin correspondencia), duplicados,
     tipos incoherentes, nulos donde no debería haberlos. Con conteos concretos.
   - Preguntas abiertas para Erik/RRHH (campos cuyo significado no está claro).
5. **Fixture anonimizado** → `data/fixtures/` (versionado): mismos esquemas y
   distribuciones que el origen, pero con nombres generados (Faker con seed fija,
   locale es_ES), fechas de nacimiento desplazadas aleatoriamente ±180 días, y
   emails ficticios. Mantener: ids, relaciones entre tablas, áreas, turnos, fechas de
   adiestramiento (no son dato personal sensible y son necesarias para probar la
   lógica de periodos). Script reproducible en `scripts/anonymize.py`.
6. Verificación del fixture: script que compruebe que ningún apellido real del origen
   aparece en el fixture.

## Fuera de alcance

- Cualquier código de la aplicación.
- Interpretar formularios/VBA (llegarán como SaveAsText más adelante; dejar hueco en
  el informe).

## Criterio de cierre

`docs/inventario/INFORME.md` completo, fixture generado y verificado, y revisión de
Erik sobre las decisiones migrar/descartar y las preguntas abiertas. No se pasa a
fase 1 sin ese visto bueno.
