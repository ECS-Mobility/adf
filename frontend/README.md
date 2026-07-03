# frontend — SPA Vue 3 + Vite

Vue 3 (Composition API, `<script setup>`) · TypeScript · Vue Router · Vite. Sin SSR.

## Estructura (fase 1)
- `layouts/DefaultLayout.vue` — barra lateral con las secciones futuras.
- `views/HomeView.vue` — panel de estado; consume `/api/v1/health` y `/api/v1/version`.
- `views/PlaceholderView.vue` — marcador para secciones aún no implementadas.
- `api.ts` — capa de acceso a la API (rutas relativas `/api`, servidas por Caddy).

## Desarrollo
```bash
npm install
npm run dev     # Vite proxya /api hacia http://localhost:8000
npm run test    # vitest
npm run build   # genera dist/
```
