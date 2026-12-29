import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

/* O GitHub Pages serve o site em /REPO/. No npm run dev ele fica na raiz. */
export default defineConfig(({ command, isPreview }) => ({
  base: command === 'build' || isPreview ? '/REPO/' : '/',
  plugins: [
    react(),
    {
      /* Corta o index.html do endereço no npm run dev, como a imagem Docker faz. */
      name: 'enderecos-limpos',
      configureServer({ middlewares }) {
        middlewares.use((req, res, next) => {
          const url = req.url?.match(/^((?:\/[^/?\\]+)*\/)index\.html(\?.*)?$/)
          if (!url) return next()
          res.writeHead(302, { Location: url[1] + (url[2] ?? '') }).end()
        })
      }
    }
  ],
  /* host: true = 0.0.0.0, para abrir no celular pelo IP do PC */
  server: { port: 80, host: true },
  preview: { port: 80, host: true }
}))
