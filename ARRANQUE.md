# ARRANQUE — Cómo poner esto en marcha

## 1. Colocación de ficheros

En el directorio del proyecto en la VM:

```
adiestra/
├── CLAUDE.md                  ← raíz del repo
├── SPEC.md                    ← raíz del repo
├── docs/fases/FASE-0-extraccion.md
├── docs/fases/FASE-1-esqueleto.md
├── docs/fases/FASE-2-modelo-migracion.md
├── docs/fases/FASE-3-api-auth.md
├── docs/fases/FASE-4-frontend-matriz.md
├── docs/fases/FASE-5-planta-alertas-pdf.md
├── docs/fases/FASE-6-ia-mcp.md
└── data/raw/Adiestramiento.accdb   ← mueve aquí el .accdb ANTES de git init
```

Importante: si ya has hecho `git init` con el .accdb en otra ruta, muévelo a
`data/raw/` antes de ningún commit. La fase 0 crea el `.gitignore` como primera tarea.

## 2. Prompt de arranque para Claude Code

Pega esto tal cual:

```
Lee CLAUDE.md y SPEC.md completos. Después lee docs/fases/FASE-0-extraccion.md.

Resume en 10 líneas tu plan para la fase 0 y espera mi OK antes de ejecutar nada.
Recuerda: el .gitignore con data/raw/ se crea antes del primer commit, y ninguna
tarea de esta fase toca datos reales fuera de data/.
```

Revisas el plan, das OK, y le dejas ejecutar la fase 0. Al terminar te presentará
`docs/inventario/INFORME.md` — esa revisión es tuya y no se salta.

## 3. Transición entre fases

Al cerrar cada fase:

```
Doy por cerrada la fase N. Lee docs/fases/FASE-(N+1)-*.md, resume tu plan y espera mi OK.
```

Si durante una fase pides cambios que contradicen el spec, actualiza primero el
documento de fase (o SPEC.md) y luego el código — el spec es la fuente de verdad,
no el historial del chat.

## 4. Cosas que solo puedes hacer tú (el agente te las pedirá)

- Volcado SaveAsText de formularios/informes/VBA desde Access en Windows →
  `docs/access-dump/` (necesario de verdad a partir de fase 2, imprescindible en la 5
  para el IM06). Pídele a Claude Code el script VBA de volcado cuando quieras hacerlo.
- Fase 1: confirmar la URL/puerto elegidos y probarla desde tu navegador.
- Fase 3: app registration en Entra ID, secretos, grupos `adiestra-*`, y FQDN +
  credenciales DNS para el certificado.
- Fase 5: formato de referencia del IM06 (escaneo o volcado) y validación con calidad.
- Fase 6: pesos del scoring y registro del MCP en OpenClaw.

## 5. Gestión de modelos y créditos

- Fases 0 y 2 (arqueología y modelado) y fase 6 (scoring): Fable 5 aporta.
- Fases 1, 3, 4, 5 (implementación contra spec y tests): Opus 4.8 rinde igual a menor
  coste. Cambia con /model según la fase.
