import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// O front chama /api/...; o Vite repassa para a API do Mini ERP (api/rodar.sh, porta 8090).
// Assim o navegador nao faz chamada cross-origin e a API nao precisa de CORS.
export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      '/api': {
        target: 'http://localhost:8090',
        changeOrigin: true,
        rewrite: (caminho) => caminho.replace(/^\/api/, ''),
      },
    },
  },
})
