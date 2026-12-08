#!/bin/bash
# Compila o Mini ERP.  ./build.sh        compila
#                      ./build.sh run    compila e abre
#                      ./build.sh reset  apaga o banco (volta aos dados iniciais)
cd "$(dirname "$0")"
if [ "$1" = "reset" ]; then rm -f dados/erp.db; echo "banco apagado"; exit 0; fi
"$HOME/lazarus/lazbuild" --lazarusdir="$HOME/lazarus" --compiler=/opt/homebrew/bin/fpc --ws=cocoa erp.lpi > build.log 2>&1 || {
  grep -E "Error|Fatal" build.log; exit 1; }
mkdir -p erp.app/Contents/MacOS
cat > erp.app/Contents/Info.plist <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>erp</string>
<key>CFBundleIdentifier</key><string>br.exemplo.minierp</string>
<key>CFBundleName</key><string>Mini ERP</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>NSHighResolutionCapable</key><true/>
<key>NSRequiresAquaSystemAppearance</key><true/>
</dict></plist>
EOF
ln -sf ../../../erp erp.app/Contents/MacOS/erp
echo "compilado"
if [ "$1" = "run" ]; then open erp.app; fi
