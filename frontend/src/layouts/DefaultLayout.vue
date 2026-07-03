<script setup lang="ts">
import { sections } from '../router'
</script>

<template>
  <div class="app-shell">
    <aside class="sidebar">
      <div class="brand">
        <span class="brand-mark">ADF</span>
        <span class="brand-name">Adiestra</span>
      </div>
      <nav>
        <RouterLink
          v-for="s in sections"
          :key="s.path"
          :to="s.path"
          class="nav-item"
          active-class="active"
        >
          <span class="nav-icon">{{ s.icon }}</span>
          <span>{{ s.name }}</span>
        </RouterLink>
      </nav>
      <div class="sidebar-foot">ECS Mobility · RRHH</div>
    </aside>
    <main class="content">
      <slot />
    </main>
  </div>
</template>
