import { useState } from 'react'

// O front NAO calcula nada: so envia os dados para a API (mesma regra da tela do ERP) e mostra a resposta.
const UFS = ['SP', 'RJ', 'MG', 'PR', 'SC', 'RS', 'BA']
const TIPOS = [
  { valor: 'A', rotulo: 'A (10%)' },
  { valor: 'B', rotulo: 'B (5%)' },
  { valor: 'C', rotulo: 'C (sem desconto)' },
]

const reais = (v) => v.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' })

// Mensagem amigavel para cada resposta de erro da API.
function mensagemDeErro(status, corpo) {
  if (status === 401) return 'Informe a empresa (cabeçalho X-Empresa obrigatório).'
  if (status === 403) return 'Empresa desconhecida: ela não está cadastrada na API.'
  if (status === 400) return 'Dados inválidos: confira UF, tipo e subtotal.'
  return corpo?.erro || `Erro ${status} ao falar com a API.`
}

async function calcularNaApi({ empresa, uf, tipo, subtotal }) {
  const params = new URLSearchParams({ uf, tipo, subtotal: String(subtotal).replace(',', '.') })
  const cabecalhos = empresa.trim() ? { 'X-Empresa': empresa.trim() } : {}
  let resposta
  try {
    resposta = await fetch(`/api/pedido/calcular?${params}`, { headers: cabecalhos })
  } catch {
    throw new Error('API fora do ar. Suba com: bash api/rodar.sh')
  }
  const corpo = await resposta.json().catch(() => null)
  if (!resposta.ok) {
    if (resposta.status >= 500 && !corpo) throw new Error('API fora do ar. Suba com: bash api/rodar.sh')
    throw new Error(mensagemDeErro(resposta.status, corpo))
  }
  return corpo
}

export default function App() {
  const [form, setForm] = useState({ empresa: 'serrana', uf: 'SP', tipo: 'A', subtotal: '1000' })
  const [resultado, setResultado] = useState(null)
  const [erro, setErro] = useState('')
  const [carregando, setCarregando] = useState(false)

  const alterar = (campo) => (e) => setForm({ ...form, [campo]: e.target.value })

  async function enviar(e) {
    e.preventDefault()
    setCarregando(true)
    setErro('')
    setResultado(null)
    try {
      setResultado(await calcularNaApi(form))
    } catch (err) {
      setErro(err.message)
    } finally {
      setCarregando(false)
    }
  }

  return (
    <main className="pagina">
      <header>
        <p className="sobretitulo">Mini ERP · API web</p>
        <h1>Cálculo de pedido</h1>
        <p className="explica">
          Mesma regra da tela de pedido do ERP, calculada pela API (porta 8090) e separada por empresa.
        </p>
      </header>

      <form className="cartao" onSubmit={enviar}>
        <label>
          Empresa
          <input list="empresas" value={form.empresa} onChange={alterar('empresa')} placeholder="ex.: serrana" />
          <datalist id="empresas">
            <option value="serrana" />
            <option value="praia" />
          </datalist>
        </label>
        <label>
          UF do cliente
          <select value={form.uf} onChange={alterar('uf')}>
            {UFS.map((uf) => <option key={uf}>{uf}</option>)}
          </select>
        </label>
        <label>
          Tipo do cliente
          <select value={form.tipo} onChange={alterar('tipo')}>
            {TIPOS.map((t) => <option key={t.valor} value={t.valor}>{t.rotulo}</option>)}
          </select>
        </label>
        <label>
          Subtotal (R$)
          <input inputMode="decimal" value={form.subtotal} onChange={alterar('subtotal')} />
        </label>
        <button type="submit" disabled={carregando}>{carregando ? 'Calculando…' : 'Calcular'}</button>
      </form>

      {erro && <p className="erro" role="alert">{erro}</p>}

      {resultado && (
        <section className="cartao resultado" aria-live="polite">
          <p className="empresa">Empresa: <strong>{resultado.empresa}</strong></p>
          <dl>
            <dt>Subtotal</dt><dd>{reais(resultado.subtotal)}</dd>
            <dt>Desconto</dt><dd>− {reais(resultado.desconto)}</dd>
            <dt>Imposto</dt><dd>+ {reais(resultado.imposto)}</dd>
            <dt>Frete</dt><dd>+ {reais(resultado.frete)}</dd>
            <dt className="total">Total</dt><dd className="total">{reais(resultado.total)}</dd>
          </dl>
        </section>
      )}
    </main>
  )
}
