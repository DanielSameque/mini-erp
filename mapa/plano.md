# Plano do ciclo 6: tirar a cidade do vermelho

Medição antes (`python mapa/medir.py .`): **nota 82, 13 vermelhas, 10 amarelas, 103 verdes** (126 units).
Meta: nenhuma vermelha (nota < 50) e nota geral >= 90.

## Decisões fixas
- Regra oficial do total = a da tela de pedido **como está hoje no disco** (inclui as mudanças não commitadas:
  SP 17%, frete R$ 60 abaixo de 500). Desconto A 10%, B 5%, +3% se subtotal > 1000, truncado; imposto por UF
  (SP 17, RJ 20, MG 18, outras 12) sobre (subtotal - desconto), truncado; frete 60 se (subtotal - desconto) < 500.
- Vai para `src/vendas/uCalculoPedido.pas` (sem tela). Nota fiscal, relatório, orçamento e caixa passam a usá-la.
- `testes/` intocado; `gPedidoAtual` e as assinaturas usadas por `testes/testes.lpr` ficam iguais:
  `TFrmPedido` (FormShow, cboCliente, cboProduto, edtQtd, btnAddClick, grd, btnFecharClick, memTotais,
  btnNotaClick, btnLimparClick), `Valor`, `PrecoProduto`, `LimiteDisponivel`, `TotalOrcamento(ClienteId, Subtotal)`,
  `RelatorioVendas(TStrings)`, `ComissaoVendedor(string)`, `Conectar`, `PastaDados`.
- `src/comum/uConfig.pas` protegido (a "senha fixa" dele fica: -30, unit continua amarela).
- Arquivos Windows-1252 continuam Windows-1252, CRLF, sem BOM.
- No Windows os testes rodam por uma cópia do runner no scratchpad (sem `cthreads`), com baseline congelada
  antes de qualquer mudança. `testes/` e `testes/esperado.txt` não são tocados.

## Passo 2: centralizar o cálculo (eu)
- Criar `uCalculoPedido` (registro `TTotaisPedido`, `CalcularTotais`, `CalcularTotaisCliente`, `SubtotalGravado`).
  Desconto usa `uDesconto.PercentualDesconto` (mesma regra), alíquota usa `uFuncoes.Aliquota` (mesmos valores).
- `uFrmPedido.btnFecharClick` passa a chamar a unit (sem mudar resultado; teste sem diferença).
- Depois: `uImpostos.CalculaNota`, `uRelVendas` (coluna Recalculado), `uOrcamento.TotalOrcamento` e caixa
  (`uVendaCaixa` + `uFrmFrenteCaixa`) usam a unit. Esperado mudar no teste: nota fiscal, relatório, orçamento.
  Caixa (sem teste) passa a cobrar o total oficial do consumidor final; o desconto por forma de pagamento sai.

## Passo 3: correções por grupo (medido + opiniões)
Critérios em todos: except vazio deixa de engolir (relança, registra ou devolve falha explícita);
SQL com parâmetros ou `QuotedStr`; métodos com no máximo 28 linhas; `uGlobais` trocado por parâmetro/campo
onde der; validar dados antes de gravar; função nova com `// REGRA:` na linha de cima.

### (a) src/cadastros
- uCupom, uFornecedor, uFuncionario, uPontoCaixa, uTransportadora (nota 0): 2 except vazios, SQL colado,
  uGlobais; Result:=True antecipado; validar nome/campos obrigatórios. uFuncionario: senha fixa no código.
- uCliente (24, cp1252): except vazio, 4 SQL colados. uProduto: método de 32 linhas.
- uContaPagar: valor > 0. uCondicaoPagamento: parcelas/dias inteiros (StrToIntDef). uVendedor: Id > 0 no excluir.

### (b) src/vendas e src/fiscal
- uDevolucao (28): except vazio, uGlobais, validar produto do pedido e qtd.
- uConsultaPedido (36): except vazio, SQL colado; cancelar estorna estoque e título.
- uComissao: SQL colado; não somar CANCELADO. uPedido: uGlobais (manter gPedidoAtual: o teste lê).
- uOrcamento: frete sobre líquido (resolvido pela centralização). uVendaCaixa: regra própria (centralização).
- uDesconto: passa a ser usada (centralização).
- uImpostos (22): 3 opiniões (centralização + checar pedido existente). uNotaFiscal: except engolido,
  UF de origem fixa 'SP', não impedir nota duplicada. uICMS: AliquotaInterestadual divergente e sem uso.

### (c) src/telas
- uFrmPedido (0): uGlobais, método de 52 linhas, limite de crédito só avisa (passa a bloquear), validar cliente
  e quantidade. uFrmFrenteCaixa (40): uGlobais, cliente 6 fixo, qtd inválida vira 1, sem checar estoque.
- uFrmPrincipal (48): uGlobais, método de 44 linhas, unit de 299 linhas.
- uFrmClientesCad: uGlobais. uFrmProdutoCad, uFrmRelatorios: método de 35 linhas.
- uFrmFinanceiro: juros calculados na tela não chegam à baixa.
- uFrmCentroCustoCad, uFrmMarcaCad, uFrmMotivoDevolucaoCad: 21% de código copiado.

### (d) src/comum, src/estoque, src/financeiro, src/relatorios
- uFuncoes (0, cp1252): 2 except vazios, SQL colado, uGlobais, método de 40 linhas (`Processa`, fica sem uso).
- uBanco_Estrutura (55): método de 295 linhas, unit de 312 linhas. uConexao: método de 37 linhas.
- uInventario (52): except vazio, uGlobais. uContasReceber (72, cp1252): except vazio.
- uRelDesenho (55), uRelCatalogo (63): métodos de 87/54 linhas, units > 220 linhas.
- uRelVendas (cp1252): SQL colado, método de 43 linhas. uExportaCSV: except vazio.
- uRelClientes, uRelEstoque: 27% copiado entre si.

## Fora do escopo
- uConfig (protegido). Conversão de codificação. Qualquer mudança em `testes/`.
