#!/bin/bash
# Compila e sobe a API do Mini ERP (porta 8090). Ctrl+C para parar.
# Usa a MESMA unit de calculo do ERP (src/vendas/uCalculoPedido.pas); nada da regra e copiado para ca.
cd "$(dirname "$0")"
mkdir -p lib
if command -v xcrun > /dev/null 2>&1; then
  # macOS (como o build.sh do ERP)
  FPC=fpc
  EXTRA=(-FD"$HOME/lazarus/ld-classic-shim" -XR"$(xcrun --sdk macosx --show-sdk-path)")
else
  # Windows/Linux: fpc do PATH ou o que vem com o Lazarus em C:\lazarus
  FPC=fpc
  command -v fpc > /dev/null 2>&1 || FPC=/c/lazarus/fpc/3.2.2/bin/x86_64-win64/fpc.exe
  EXTRA=()
fi
"$FPC" -Mdelphi -Fu../src/vendas -FUlib "${EXTRA[@]}" api.lpr > build.log 2>&1 || {
  echo "NAO COMPILOU:"; grep -E "Error|Fatal" build.log | head -12; exit 1; }
exec ./api
