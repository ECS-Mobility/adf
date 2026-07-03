import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'
import HomeView from '../views/HomeView.vue'
import PlaceholderView from '../views/PlaceholderView.vue'

// Secciones futuras del producto. Todas salvo Inicio son marcadores por ahora.
export const sections = [
  { path: '/', name: 'Inicio', icon: '🏠', component: HomeView },
  { path: '/matriz', name: 'Matriz', icon: '▦', props: { title: 'Matriz de polivalencia' } },
  { path: '/empleados', name: 'Empleados', icon: '👥', props: { title: 'Empleados' } },
  { path: '/adiestramientos', name: 'Adiestramientos', icon: '🎓', props: { title: 'Adiestramientos' } },
  { path: '/formacion', name: 'Formación', icon: '📚', props: { title: 'Formación' } },
  { path: '/comite', name: 'Comité', icon: '🗳️', props: { title: 'Comité de adiestramiento' } },
  { path: '/informes', name: 'Informes', icon: '📊', props: { title: 'Informes' } },
]

const routes: RouteRecordRaw[] = sections.map((s) => ({
  path: s.path,
  name: s.name,
  component: s.component ?? PlaceholderView,
  props: s.props,
}))

export const router = createRouter({
  history: createWebHistory(),
  routes,
})
