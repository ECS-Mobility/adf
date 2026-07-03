import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

// En dev, proxya /api hacia el backend para poder trabajar con `npm run dev`.
// En producción sirve Caddy, así que las rutas /api son relativas.
export default defineConfig({
  plugins: [vue()],
  server: {
    host: true,
    proxy: {
      '/api': {
        target: 'http://localhost:8000',
        changeOrigin: true,
      },
    },
  },
})
