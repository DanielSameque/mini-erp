---
description: Propõe promover lições aprendidas a rule, hook ou teste (só grava com aprovação)
---

1. Leia `aprendizado/INDICE.md` e os arquivos de `aprendizado/licoes/`.
2. Selecione as lições com `vezes >= 2` no frontmatter, mais as que o usuário apontar: $ARGUMENTS
3. Para cada lição selecionada, proponha UMA forma de promoção e mostre o conteúdo completo que seria gravado:
   - rule: arquivo em `.claude/rules/` (com `paths:` quando a regra vale só para alguns arquivos);
   - hook: script em `.claude/hooks/` mais o trecho de `.claude/settings.json` que o registra;
   - teste: caso em `.assets/testes/` que falha se o erro voltar.
   Diga em uma linha por que escolheu essa forma.
4. Aponte também lições velhas (`ultima` antiga e sem repetição) ou duplicadas, sugerindo apagar ou fundir.
5. NÃO grave, apague nem altere nada nesta etapa. Pare e pergunte quais propostas o usuário aprova.
   Só depois que ele responder que aprova, aplique exatamente as aprovadas; ao promover uma lição,
   tire a linha dela do INDICE.md e apague o arquivo da lição.
