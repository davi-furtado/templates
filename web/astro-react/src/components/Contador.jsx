import { useState } from 'react'

/* Exemplo de componente React. Na página .astro, client:load liga o JavaScript dele. */
export default function Contador() {
  const [total, setTotal] = useState(0)

  return (
    <button
      type="button"
      className="rounded-lg border border-marca px-5 py-3 font-semibold text-marca"
      onClick={() => setTotal(total + 1)}
    >
      Cliques: {total}
    </button>
  )
}
