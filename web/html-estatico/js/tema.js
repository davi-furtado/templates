// Tema claro ou escuro: começa pelo do sistema e lembra a escolha.
// Fica no <head>, para a página já aparecer com a cor certa.

const raiz = document.documentElement
const escuroNoSistema = matchMedia('(prefers-color-scheme: dark)').matches
raiz.dataset.tema =
  localStorage.getItem('tema') || (escuroNoSistema ? 'dark' : 'light')

addEventListener('DOMContentLoaded', () => {
  const botao = document.querySelector('#tema')
  const mostrar = () => {
    const escuro = raiz.dataset.tema === 'dark'
    botao.textContent = escuro ? '☀️' : '🌙'
    botao.ariaLabel = `Mudar para o tema ${escuro ? 'claro' : 'escuro'}`
  }
  botao.addEventListener('click', () => {
    raiz.dataset.tema = raiz.dataset.tema === 'dark' ? 'light' : 'dark'
    localStorage.setItem('tema', raiz.dataset.tema)
    mostrar()
  })
  mostrar()
})
