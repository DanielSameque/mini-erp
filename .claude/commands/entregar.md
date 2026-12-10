---
description: Fluxo de entrega do Mini ERP (plano curto, lições, implementação, testes, revisor, resposta)
argument-hint: <tarefa>
---

Tarefa: $ARGUMENTS

Siga as etapas na ordem, sem pular nenhuma:

1. **Plano.** Escreva para o usuário, em até 10 linhas, o que será feito e o **critério de aceite** (como saber
   que ficou pronto: comando, valor esperado, o que não pode mudar).
2. **Lições.** Confira `aprendizado/licoes/` (comece pelo `INDICE.md`, se existir; confirme antes que a pasta
   existe). Aplique as lições que tenham relação com a tarefa e diga quais usou.
3. **Implementar.** Leia só os arquivos que vai editar. Respeite `CLAUDE.md` e `.claude/rules/` (codificação,
   telas, api). Função nova leva `// REGRA:` na linha de cima. Unit nova entra em `erp.lpi` e `erp.lpr`.
4. **Testar.** Compile e rode `testes/rodar.sh` (saída 0 = comportamento não mudou). Toda diferença precisa
   estar prevista no plano; se não estiver, é defeito: corrija. No Windows o runner não compila
   (`cthreads`, ver lição `testes-cthreads-windows`): rode uma cópia sem `cthreads` fora de `testes/`, sem
   editar `testes/`, e diga isso na resposta.
5. **Revisar.** Chame o agente `revisor` (ou um subagente genérico com as instruções de
   `.claude/agents/revisor.md`) sobre o `git diff`. Corrija o que ele reprovar e chame de novo até aprovar.
6. **Responder.** Em até 10 linhas: o que mudou, resultado do teste e do revisor, o que ficou de fora e
   como o usuário testa (comandos prontos para copiar).
