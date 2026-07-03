#!/usr/bin/env bash
# Smoke test del stack levantado: Caddy sirve el index y proxya la API.
# Uso: scripts/smoke.sh [base_url]   (por defecto http://localhost:8080)
set -euo pipefail
BASE="${1:-http://localhost:8080}"
fail=0

echo "== Caddy sirve el index (SPA) =="
if curl -fsS "$BASE/" | grep -qi '<div id="app">'; then
  echo "  OK: index servido"
else
  echo "  FALLO: no se encontró el index de la SPA"; fail=1
fi

echo "== Caddy proxya /api/v1/health =="
health="$(curl -fsS "$BASE/api/v1/health")"
echo "  respuesta: $health"
if echo "$health" | grep -q '"status":"ok"'; then
  echo "  OK: health en verde"
else
  echo "  FALLO: health no está en verde"; fail=1
fi

echo "== /api/v1/version =="
curl -fsS "$BASE/api/v1/version"; echo

exit $fail
