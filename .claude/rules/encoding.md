---
paths: ["src/**/*.pas"]
---
# Codificação dos fontes

O projeto mistura codificações. A maioria dos `.pas` é UTF-8 (ou ASCII puro), mas alguns estão em
**Windows-1252** (cp1252). Todos usam fim de linha CRLF e nenhum tem BOM.

## Arquivos em Windows-1252 (verificado byte a byte em 2026-12-09: não decodificam como UTF-8)
- src/cadastros/uCliente.pas
- src/comum/uFuncoes.pas
- src/financeiro/uContasReceber.pas
- src/fiscal/uImpostos.pas
- src/relatorios/uRelVendas.pas
- src/telas/uFrmPedido.pas

## Regras
- NUNCA regrave um arquivo Windows-1252 em UTF-8, nem "converta de passagem". Isso estraga os acentos na
  tela e gera um diff do arquivo inteiro. Preserve também o CRLF e a ausência de BOM.
- Ao editar um desses arquivos, mantenha o texto novo em cp1252. Se a ferramenta só grava UTF-8, prefira
  texto novo sem acento (comentários e strings) e confira o resultado antes de concluir.
- Converter codificação só quando a tarefa pedir isso explicitamente, em commit separado.

## Como descobrir a codificação antes de editar
- Git Bash: `file -b arquivo.pas` → "ISO-8859 text" = Windows-1252; "UTF-8 text" ou "ASCII text" = ok.
- Teste definitivo: `iconv -f UTF-8 -t UTF-8 arquivo.pas > /dev/null` falha se o arquivo não é UTF-8.
- Ver os bytes acentuados: `grep -naP '[\x80-\xff]' arquivo.pas | iconv -f WINDOWS-1252 -t UTF-8`.
- Depois de editar, rode o mesmo teste de novo: a codificação tem que continuar a mesma de antes.
- A lista acima pode envelhecer: em caso de dúvida, verifique o arquivo em vez de confiar nela.
