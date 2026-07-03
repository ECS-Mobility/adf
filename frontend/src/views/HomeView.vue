<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { getHealth, getVersion, type HealthResponse, type VersionResponse } from '../api'
import { statusLabel } from '../status'

const health = ref<HealthResponse | null>(null)
const version = ref<VersionResponse | null>(null)
const error = ref<string | null>(null)
const loading = ref(true)

async function load() {
  loading.value = true
  error.value = null
  try {
    ;[health.value, version.value] = await Promise.all([getHealth(), getVersion()])
  } catch (e) {
    error.value = e instanceof Error ? e.message : String(e)
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>

<template>
  <section>
    <h1>Panel de estado</h1>
    <p class="subtitle">Esqueleto de la aplicación (fase 1). Aún sin datos.</p>

    <div v-if="loading" class="card">Cargando estado…</div>

    <div v-else-if="error" class="card card-error">
      No se pudo contactar con la API: {{ error }}
      <button class="btn" @click="load">Reintentar</button>
    </div>

    <div v-else class="grid">
      <div class="card">
        <h2>Estado general</h2>
        <p class="badge" :class="health?.status === 'ok' ? 'ok' : 'warn'">
          {{ statusLabel(health?.status) }}
        </p>
      </div>
      <div class="card">
        <h2>Servicios</h2>
        <ul class="checks">
          <li><span class="dot" :class="health?.checks.api === 'ok' ? 'ok' : 'err'" /> API</li>
          <li><span class="dot" :class="health?.checks.db === 'ok' ? 'ok' : 'err'" /> Base de datos</li>
        </ul>
      </div>
      <div class="card">
        <h2>Versión</h2>
        <p class="mono">{{ version?.version }}</p>
        <p class="mono muted">commit {{ version?.commit }}</p>
      </div>
    </div>
  </section>
</template>
