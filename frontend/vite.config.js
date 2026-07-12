import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    // Proxy en desarrollo: el navegador ve un solo origen (5173) y Vite
    // reenvía /api/* a Rails (3000). Evita CORS local y permite usar rutas
    // relativas que funcionan igual detrás de un reverse proxy en producción.
    proxy: {
      '/api': 'http://localhost:3000',
    },
  },
})
