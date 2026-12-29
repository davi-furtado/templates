import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

/* O GitHub Pages serve o site em /REPO/. No npm run dev ele fica na raiz. */
export default defineConfig(({ command, isPreview }) => ({
  base: command === 'build' || isPreview ? '/REPO/' : '/',
  plugins: [react()],
  /* host: true = 0.0.0.0, para abrir no celular pelo IP do PC */
  server: { port: 80, host: true },
  preview: { port: 80, host: true }
}))
