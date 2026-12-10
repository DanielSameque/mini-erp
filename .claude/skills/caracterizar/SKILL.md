---
name: caracterizar
description: Congela o comportamento atual de uma regra do Mini ERP com testes de caracterização antes de mudá-la. Use quando a tarefa for "criar teste de caracterização", "congelar o comportamento" ou antes de alterar uma regra de negócio que ainda não tem teste.
---

# Teste de caracterização

O teste de caracterização registra o que o sistema faz hoje, mesmo quando está errado. Ele não diz o que é certo:
aponta onde o comportamento mudou depois de uma alteração. O motor fica em `testes/` (cópia de `.assets/testes/`).

## 1. Ler a regra de verdade
- Ache onde a regra mora: CLAUDE.md, seção "Onde mora cada regra". Pela regra do projeto, a investigação vai
  para agentes `explorador` (no máximo 3 em paralelo, um assunto cada).
- Peça condições exatas (`>` ou `>=`, truncar ou arredondar, a ordem dos cálculos) com arquivo e linha.
- Levante também as cópias da regra e tudo o que ela afeta: gravação no banco, financeiro, estoque, limite de
  crédito, nota, orçamento, relatórios, comissão. A regra só fica congelada se todos esses lugares forem vigiados.
- Confira os dados iniciais em `src/comum/uBanco_Estrutura.pas`: ids, preços, tipos, UF, limites e estoques.
  Os testes sempre partem de um banco novo.

## 2. Escolher casos nos limites
- Cubra cada valor de cada classificação, como cada tipo de cliente e cada UF com alíquota própria.
- Para cada limite numérico (ex. 500, 1000), crie um caso logo abaixo, um no valor exato e um logo acima.
  O valor exato é o que revela se a condição é `>` ou `>=`.
- Calcule à mão o valor de cada caso antes de rodar: o subtotal, e se for preciso o valor depois do desconto,
  porque um limite pode valer sobre esse valor e não sobre o subtotal.
- Evite caminhos que abrem diálogo e travam o teste (ex. ultrapassar o limite de crédito gera `ShowMessage`).
  Lembre que pedidos do mesmo cliente se acumulam contra o limite e baixam o estoque, um depois do outro.
- Escreva os casos em `testes/casos.inc` usando só as chamadas que o motor já tem. Dê a cada caso um nome que
  diga o que ele testa (ex. `'tipo B, MG, subtotal exato 1000'`).

## 3. Congelar
- Rode `testes/rodar.sh`. Na primeira execução, sem `esperado.txt`, ele grava o comportamento atual e lista os
  lugares vigiados.
- Rode de novo. A segunda execução tem que dar `OK`. Se não der, o teste não é determinístico (data, ordem,
  estado que sobrou de outro caso): corrija os casos, apague `esperado.txt` e congele outra vez. Faça isso só
  agora, antes de qualquer mudança em `src/`.
- Leia o `esperado.txt` e anote o que já parece errado (divergência entre lugares, limites estranhos). Isso fica
  congelado também: o teste registra o fato, não conserta.
- `testes/esperado.txt` vai para o git. `testes/testes`, `testes/atual.txt` e `testes/lib/` são gerados.

## 4. Usar
- Depois de alterar `src/`, rode `testes/rodar.sh`. Saída 0 = nada mudou. Saída 1 = lista `MUDOU` com o valor
  antigo e o novo, e o resumo por lugar.
- Mudança esperada (a tarefa pedia aquilo): confira cada diferença e conte ao usuário quais lugares mudaram.
  Só ele decide recongelar.
- Mudança inesperada: é regressão. Corrija o código, não o teste.

## Proibido
- NUNCA editar `esperado.txt` para fazer o teste passar, nem apagá-lo para recongelar depois de mexer em `src/`.
  Recongelar só com pedido explícito do usuário, depois de mostrar as diferenças.
- Não altere o motor (`testes.lpr`) para contornar falha. Se ele não compilar no ambiente (ex. `cthreads` no
  Windows, já que `rodar.sh` é para macOS), avise o usuário em vez de adaptar por conta própria.
- Não mexa em `src/` durante a caracterização.
