# Mini ERP

ERP de varejo de exemplo em Lazarus / Free Pascal com SQLite: frente de caixa, pedidos,
cadastros, compras, estoque, financeiro e relatórios.

> **Projeto didático.** O código tem problemas colocados de propósito, para ser usado em
> treinamento sobre modernização de sistemas legados com IA. Não use em produção.
> Empresas, pessoas, documentos e senhas são fictícios.

A pasta `.assets/` guarda arquivos prontos usados durante o treinamento (mapa 3D do código,
motor de testes e PR automático das lições). O mapa precisa só de Python 3 e de um navegador, em qualquer sistema.

## Como rodar (macOS com Apple Silicon)

Requisitos:

- Xcode
- Free Pascal 3.2.2: `brew install fpc`
- Lazarus 4.8 compilado em `~/lazarus`

O ligador novo da Apple não funciona com o Free Pascal 3.2.2, então o projeto usa o clássico.
Crie o atalho uma vez:

```bash
mkdir -p ~/lazarus/ld-classic-shim
for t in as ar strip clang; do ln -sf "$(xcrun -f $t)" ~/lazarus/ld-classic-shim/$t; done
ln -sf "$(xcrun -f ld-classic)" ~/lazarus/ld-classic-shim/ld
```

E para compilar o Lazarus a partir do código oficial:

```bash
git clone --depth 1 -b lazarus_4_8 https://gitlab.com/freepascal.org/lazarus/lazarus.git ~/lazarus
cd ~/lazarus
make bigide LCL_PLATFORM=cocoa FPC=/opt/homebrew/bin/fpc \
  OPT="-XR$(xcrun --sdk macosx --show-sdk-path) -FD$HOME/lazarus/ld-classic-shim"
```

Depois, na pasta do projeto:

```bash
./build.sh run     # compila e abre
./build.sh reset   # volta o banco aos dados iniciais
```

Os caminhos do projeto não podem conter `:`.
