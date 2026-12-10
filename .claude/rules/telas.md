---
paths: ["src/telas/**"]
---
# Regras para telas (src/telas)

- Toda tela do menu abre em modal por `TFrmPrincipal.Abrir` (uFrmPrincipal.pas): escurece o fundo com um
  "véu", define `PopupMode := pmExplicit` / `PopupParent` e chama `ShowModal`. Não use `Show` solto.
- Os forms são criados uma única vez no `erp.lpr` (`Application.CreateForm`) e reaproveitados. Tela nova
  precisa entrar no `uses` e no `CreateForm` de `erp.lpr`, e o estado é reiniciado no `FormShow`.
- Listagem e cadastro são forms separados: `uFrmX.pas` (grade + busca) e `uFrmXCad.pas` (edição).
  A listagem abre o cadastro em modal via `AbrirCadastro(Id)` (Id = 0 é inclusão) e, ao voltar, refaz a
  busca. O cadastro recebe o registro pelo campo público `FId`.
- Cada form tem par `.pas` + `.lfm`; componentes e eventos ligados no `.lfm` devem existir no `.pas`.
- NÃO coloque regra de negócio nova dentro de evento de botão (`btnXxxClick`, `FormShow` etc.). O evento só
  lê os campos, chama uma função da unit de domínio (`src/cadastros`, `src/vendas`, `src/fiscal`,
  `src/financeiro`, `src/estoque`) e mostra o resultado. Regra nova vai para essas units.
- Há regra legada já dentro de telas (ex.: cálculo do pedido em uFrmPedido.pas). Não copie esse padrão nem
  "aproveite" para mover sem pedido: só mexa nisso quando a tarefa for justamente essa.
- uFrmPedido.pas está em Windows-1252: veja `.claude/rules/encoding.md` antes de editar.
