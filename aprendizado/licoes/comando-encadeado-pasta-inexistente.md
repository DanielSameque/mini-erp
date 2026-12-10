---
slug: comando-encadeado-pasta-inexistente
vezes: 1
ultima: 2026-12-09
---
## O que aconteceu
Um único Bash encadeou ls aprendizado/licoes/, cat do INDICE, cat de encoding.md, file src/comum/uTexto.pas e mais. O primeiro comando falhou (Exit code 1: aprendizado/licoes/ não existia) e a leitura inicial das lições não aconteceu. Segundo o contexto informado, src/comum/uTexto.pas também não existia na hora (citado em erp.lpi/erp.lpr, criado depois).

## Causa
O hook de início de sessão manda abrir aprendizado/licoes/, mas a pasta só passa a existir quando a primeira lição é gravada. Os comandos foram encadeados sem checar a existência dos caminhos.

## O que fazer da próxima vez
Antes de ler pasta ou arquivo citado por hook, lista ou arquivo de projeto, verifique se existe (Glob ou ls com 2>/dev/null) e trate a ausência como estado normal, não como erro. Não encadeie leituras independentes num só comando: uma falha derruba o resto da saída.
