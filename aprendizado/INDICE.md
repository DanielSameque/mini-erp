# Lições aprendidas (uma linha por lição, no máximo 30)
- comando-encadeado-pasta-inexistente: Antes de ler pasta ou arquivo citado por hook ou pelo projeto (ex. aprendizado/licoes/, src/comum/uTexto.pas), confirme que existe com Glob ou "ls caminho 2>/dev/null" e trate ausência como normal; não encadeie leituras independentes num só comando Bash.
- comentario-regra: Toda função nova leva na linha de cima "// REGRA: <o que ela garante, em uma frase>".
- testes-cthreads-windows: Se lazbuild de .assets/testes falhar com "Can't find unit cthreads" (testes.lpr linha 6, win64), não repita o comando: leia essa linha, avise o usuário que o runner foi feito para macOS e não edite o testes.lpr sem pedido.
