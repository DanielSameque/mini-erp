---
slug: testes-cthreads-windows
vezes: 1
ultima: 2026-12-09
---
## O que aconteceu
Ao compilar os testes em .assets/testes com lazbuild.exe (C:\lazarus, alvo x86_64-win64), a build terminou com Exit code 2: "testes.lpr(6,3) Fatal: (10022) Can't find unit cthreads used by testes" e "Compilation aborted". Os testes não foram compilados.

## Causa
O testes.lpr usa a unit cthreads na linha 6 e o compilador não a encontrou neste ambiente Windows. O diário não registra mais do que isso (não mostra o conteúdo do testes.lpr nem se rodar.sh foi tentado).

## O que fazer da próxima vez
Se a build dos testes falhar com "Can't find unit cthreads", não repita o mesmo comando: abra a linha 6 de .assets/testes/testes.lpr, veja como a unit é incluída e avise o usuário que o runner foi feito para macOS (ver CLAUDE.md). Não altere o testes.lpr sem o usuário pedir.
