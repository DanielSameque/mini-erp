---
paths: ["api/**"]
---
# Regras da API web (api/)

- **Toda rota exige empresa.** O cabeçalho `X-Empresa` é obrigatório em TODAS as rotas, inclusive a de 404:
  sem cabeçalho responde 401; empresa que não está em `api/empresas.json` responde 403. A checagem vem
  antes de qualquer outra coisa (ler parâmetro, consultar, calcular).
- **Nenhum dado de uma empresa aparece para outra.** A resposta só pode conter dados da empresa do
  cabeçalho. Toda consulta futura a dados (banco, arquivo, cache) filtra pela empresa da requisição; nada de
  variável global ou cache compartilhado entre empresas. Mensagem de erro não revela outras empresas.
- **A regra de cálculo não se copia, se usa.** O total do pedido vem de `src/vendas/uCalculoPedido.pas`
  (`CalcularTotais`), compilada com `-Fu../src/vendas`. Nunca reescreva desconto, imposto ou frete na API;
  se a regra precisar mudar, muda lá e vale para a tela e para a API ao mesmo tempo.
- A API é console, sem LCL: só use units puras (sem `Forms`, `Grids`, `uConexao`). Se precisar de algo que
  hoje depende de tela ou banco, extraia para uma unit pura em `src/` primeiro.
- Respostas em JSON (`application/json; charset=utf-8`); erro como `{"erro": "..."}`. Valores em reais com
  ponto decimal e duas casas.
- Toda função nova leva `// REGRA:` na linha de cima. Compile e suba com `api/rodar.sh` (porta 8090).
