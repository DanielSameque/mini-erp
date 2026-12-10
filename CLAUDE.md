# Mini ERP

ERP de varejo legado em Lazarus / Free Pascal ({$mode delphi}) com SQLite (`dados/erp.db`): caixa, pedidos,
cadastros, compras, estoque, financeiro e relatórios. Projeto didático: tem defeitos de propósito.
Não corrija nada que a tarefa não peça.

## Mapa de src/
- `telas/` forms LCL (.pas + .lfm), listagem `uFrmX` + cadastro `uFrmXCad`; menu em `uFrmPrincipal`.
- `cadastros/` SQL e gravação de cada cadastro (cliente, produto...). `vendas/` pedido, desconto, caixa.
- `fiscal/` ICMS, CFOP, nota. `financeiro/` receber, pagar, juros, boleto. `estoque/` compra, movimento.
- `relatorios/` consultas dos relatórios e painel. `comum/` conexão (`uConexao`), schema, globais, utilitários.
- `erp.lpr` cria todos os forms; `erp.lpi` lista as units. Unit nova entra nos dois.

## Compilar
- `./build.sh` compila (log em `build.log`), `./build.sh run` compila e abre, `./build.sh reset` apaga o banco.
- Script feito para macOS (lazbuild em `~/lazarus`, fpc do Homebrew). Banco recriado por `uBanco_Estrutura`.
- Testes de caracterização: `.assets/testes/rodar.sh` (saída 0 = comportamento não mudou).

## Onde mora cada regra
- Total do pedido (regra oficial, única): `src/vendas/uCalculoPedido.pas` (`CalcularTotais`, `CalcularTotaisCliente`,
  `TotaisDoPedido`). Desconto A 10%, B 5%, +3% se >1000, truncado (percentual em `src/vendas/uDesconto.pas`);
  imposto por UF (`uFuncoes.Aliquota`) sobre o líquido, truncado; frete R$60 se líquido <500. Tela de pedido, nota
  (`uImpostos`), relatório (`uRelVendas`), orçamento (`uOrcamento`) e caixa (`uVendaCaixa`) chamam essa unit.
  Grava em `src/vendas/uPedido.pas` (`GravarPedido`, que também gera o título). Promoção: `src/vendas/uPromocao.pas`.
- ICMS: alíquota em `uFuncoes.Aliquota`; CFOP e UF da empresa: `src/fiscal/uCFOP.pas`. Juros: `src/financeiro/uJuros.pas`. Comissão: `src/vendas/uComissao.pas`.
- Acesso ao banco (SQL montado por concatenação): `src/comum/uConexao.pas`. Schema: `src/comum/uBanco_Estrutura.pas`.
- Telas: `.claude/rules/telas.md`. Codificação (há .pas em Windows-1252): `.claude/rules/encoding.md`.

## Como investigar (obrigatório)
Pergunta ou levantamento sobre o sistema se responde delegando: NÃO leia código na janela principal. Chame no máximo 3 agentes `explorador` em paralelo, cada um com um assunto, e responda só com o que eles devolverem, sem conferir os arquivos. Para alterar código, leia só os arquivos que vai editar.
