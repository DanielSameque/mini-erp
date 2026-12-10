---
description: Gera o mapa de qualidade 3D (opinião dos avaliadores + medição do script) e abre no navegador
---

1. Rode EM PARALELO (uma única mensagem, 4 chamadas) o subagente `avaliador`, um para cada pasta de `src/`:
   `vendas`, `fiscal`, `telas`, `cadastros`. Cada um grava `mapa/opinioes/<pasta>.json`.
   Se o agente `avaliador` não estiver disponível, use um subagente genérico passando o conteúdo de
   `.claude/agents/avaliador.md` como instrução.
2. Depois que todos terminarem, rode a medição: `python3 mapa/medir.py .` (no Windows, `python mapa/medir.py .`).
3. Abra `mapa/visualizador.html` no navegador: `open mapa/visualizador.html` no Mac, `start mapa/visualizador.html` no Windows.
4. Não corrija código. Responda em até 10 linhas: nota geral, os 3 piores arquivos e como explorar o mapa.
