// Capa de acceso a la API. Rutas relativas: en producción las sirve Caddy;
// en dev, Vite proxya /api hacia el backend.

export interface HealthResponse {
  status: 'ok' | 'degraded'
  checks: { api: string; db: string }
}

export interface VersionResponse {
  version: string
  commit: string
}

async function getJson<T>(path: string): Promise<T> {
  const res = await fetch(path, { headers: { Accept: 'application/json' } })
  if (!res.ok) {
    throw new Error(`HTTP ${res.status} en ${path}`)
  }
  return (await res.json()) as T
}

export const getHealth = () => getJson<HealthResponse>('/api/v1/health')
export const getVersion = () => getJson<VersionResponse>('/api/v1/version')
