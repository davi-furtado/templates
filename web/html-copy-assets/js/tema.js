// Tema claro ou escuro: começa pelo do sistema e lembra a escolha.
// Fica no <head>, para a página já aparecer com a cor certa.

const raiz = document.documentElement
const escuroNoSistema = matchMedia('(prefers-color-scheme: dark)').matches
raiz.dataset.bsTheme =
  localStorage.getItem('tema') || (escuroNoSistema ? 'dark' : 'light')

addEventListener('DOMContentLoaded', () => {
  const botao = document.querySelector('#tema')
  const mostrar = () => {
    const escuro = raiz.dataset.bsTheme === 'dark'
    botao.classList.toggle('bi-sun', escuro)
    botao.classList.toggle('bi-moon', !escuro)
    botao.ariaLabel = `Mudar para o tema ${escuro ? 'claro' : 'escuro'}`
  }
  botao.addEventListener('click', () => {
    raiz.dataset.bsTheme = raiz.dataset.bsTheme === 'dark' ? 'light' : 'dark'
    localStorage.setItem('tema', raiz.dataset.bsTheme)
    mostrar()
  })
  mostrar()
})
