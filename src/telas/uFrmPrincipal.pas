unit uFrmPrincipal;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmPrincipal = class(TForm)
    pnlLado: TPanel;
    lblMarca: TLabel;
    lblSistema: TLabel;
    mnuInicio: TPanel;
    grpCaixa: TLabel;
    mnuCaixa: TPanel;
    mnuPedido: TPanel;
    mnuPedidos: TPanel;
    mnuDevolucoes: TPanel;
    grpClientes: TLabel;
    mnuClientes: TPanel;
    mnuProdutos: TPanel;
    mnuFornecedores: TPanel;
    mnuCadastros: TPanel;
    grpCompras: TLabel;
    mnuCompras: TPanel;
    mnuEstoque: TPanel;
    mnuFinanceiro: TPanel;
    mnuRelatorios: TPanel;
    shpAtivo: TShape;
    lblUsuario: TLabel;
    pnlArea: TPanel;
    pnlCabecalho: TPanel;
    lblPagina: TLabel;
    lblData: TLabel;
    btnNovoPedido: TPanel;
    pnlPainel: TPanel;
    crdVendas: TPanel;
    crdVendasTitulo: TLabel;
    crdVendasValor: TLabel;
    crdVendasNota: TLabel;
    crdReceber: TPanel;
    crdReceberTitulo: TLabel;
    crdReceberValor: TLabel;
    crdReceberNota: TLabel;
    crdPagar: TPanel;
    crdPagarTitulo: TLabel;
    crdPagarValor: TLabel;
    crdPagarNota: TLabel;
    crdEstoque: TPanel;
    crdEstoqueTitulo: TLabel;
    crdEstoqueValor: TLabel;
    crdEstoqueNota: TLabel;
    pnlGrafico: TPanel;
    lblGrafico: TLabel;
    pbGrafico: TPaintBox;
    pnlRepor: TPanel;
    lblRepor: TLabel;
    grdRepor: TStringGrid;
    pnlUltimos: TPanel;
    lblUltimos: TLabel;
    grdUltimos: TStringGrid;
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure pbGraficoPaint(Sender: TObject);
    procedure mnuInicioClick(Sender: TObject);
    procedure mnuPedidoClick(Sender: TObject);
    procedure mnuItemClick(Sender: TObject);
  private
    FVeu: TForm;
    procedure Marcar(Item: TPanel);
    procedure Abrir(Janela: TForm; Item: TPanel);
    // REGRA: devolve a tela que cada item do menu abre (nil quando o item nao abre tela).
    function TelaDoMenu(Item: TObject): TForm;
    procedure AtualizarPainel;
  end;

var
  FrmPrincipal: TFrmPrincipal;

implementation

uses
  uSessao, uConexao, uFormatacao, uPainel, uGraficoPainel, uVeuModal, uFrmFrenteCaixa, uFrmPedido, uFrmPedidos, uFrmDevolucoes, uFrmClientes, uFrmProduto, uFrmFornecedor, uFrmCadastros, uFrmCompras, uFrmEstoque, uFrmFinanceiro, uFrmRelatorios;

{$R *.lfm}

procedure TFrmPrincipal.FormShow(Sender: TObject);
begin
  Conectar;
  WindowState := wsMaximized;
  lblUsuario.Caption := 'Conectado como ' + UsuarioLogado;
  lblData.Caption := FormatDateTime('dd/mm/yyyy', Date) + '   Matriz';
  AtualizarPainel;
  FormResize(nil);
end;

procedure TFrmPrincipal.FormResize(Sender: TObject);
var
  larg, alt, w, i, meio: Integer;
  cartoes: array[0..3] of TPanel;
begin
  larg := pnlPainel.ClientWidth;
  alt := pnlPainel.ClientHeight;
  lblUsuario.Top := pnlLado.ClientHeight - 40;
  btnNovoPedido.Left := pnlCabecalho.ClientWidth - btnNovoPedido.Width - 24;
  cartoes[0] := crdVendas; cartoes[1] := crdReceber; cartoes[2] := crdPagar; cartoes[3] := crdEstoque;
  w := (larg - 24 * 2 - 16 * 3) div 4;
  for i := 0 to 3 do
    cartoes[i].SetBounds(24 + i * (w + 16), 24, w, 116);
  meio := (alt - 24 - 116 - 16 - 16 - 24) div 2;
  pnlRepor.SetBounds(larg - 24 - 420, 156, 420, meio);
  pnlGrafico.SetBounds(24, 156, larg - 24 * 2 - 420 - 16, meio);
  pnlUltimos.SetBounds(24, 156 + meio + 16, larg - 48, meio);
  pbGrafico.SetBounds(20, 52, pnlGrafico.Width - 40, meio - 68);
  grdRepor.SetBounds(20, 52, 380, meio - 68);
  grdUltimos.SetBounds(20, 52, pnlUltimos.Width - 40, meio - 68);
  AjustarColunas(grdRepor);
  AjustarColunas(grdUltimos);
  pbGrafico.Invalidate;
end;

procedure TFrmPrincipal.pbGraficoPaint(Sender: TObject);
begin
  DesenharGraficoPedidos(pbGrafico);
end;

procedure TFrmPrincipal.mnuInicioClick(Sender: TObject);
begin
  Marcar(mnuInicio);
  AtualizarPainel;
end;

procedure TFrmPrincipal.mnuPedidoClick(Sender: TObject);
begin
  Abrir(FrmPedido, mnuPedido);
end;

// REGRA: cada item do menu (menos Inicio e Pedido, que tambem e o botao Novo pedido) abre a tela que lhe corresponde.
procedure TFrmPrincipal.mnuItemClick(Sender: TObject);
begin
  if TelaDoMenu(Sender) <> nil then
    Abrir(TelaDoMenu(Sender), Sender as TPanel);
end;

function TFrmPrincipal.TelaDoMenu(Item: TObject): TForm;
begin
  if Item = mnuCaixa then Result := FrmFrenteCaixa
  else if Item = mnuPedidos then Result := FrmPedidos
  else if Item = mnuDevolucoes then Result := FrmDevolucoes
  else if Item = mnuClientes then Result := FrmClientes
  else if Item = mnuProdutos then Result := FrmProduto
  else if Item = mnuFornecedores then Result := FrmFornecedor
  else if Item = mnuCadastros then Result := FrmCadastros
  else if Item = mnuCompras then Result := FrmCompras
  else if Item = mnuEstoque then Result := FrmEstoque
  else if Item = mnuFinanceiro then Result := FrmFinanceiro
  else if Item = mnuRelatorios then Result := FrmRelatorios
  else Result := nil;
end;

procedure TFrmPrincipal.Marcar(Item: TPanel);
begin
  shpAtivo.Top := Item.Top;
  shpAtivo.BringToFront;
end;

// abre a tela em modal, escurecendo o fundo
procedure TFrmPrincipal.Abrir(Janela: TForm; Item: TPanel);
begin
  Marcar(Item);
  GarantirVeu(FVeu, Self);
  try
    MostrarModalComVeu(FVeu, Self, Janela);
  finally
    Marcar(mnuInicio);
    AtualizarPainel;
  end;
end;

procedure TFrmPrincipal.AtualizarPainel;
var mes: string; n: Integer;
begin
  mes := FormatDateTime('yyyy"-"mm', Date);
  crdVendasValor.Caption := Dinheiro(VendasDoMes(mes));
  crdVendasNota.Caption := 'Pedidos fechados neste mês';
  crdReceberValor.Caption := Dinheiro(TotalAReceber);
  crdReceberNota.Caption := 'Títulos em aberto';
  crdPagarValor.Caption := Dinheiro(TotalAPagar);
  crdPagarNota.Caption := 'Contas em aberto';
  n := ProdutosAbaixoDoMinimo;
  crdEstoqueValor.Caption := IntToStr(n);
  if n = 1 then crdEstoqueNota.Caption := 'produto precisa de compra'
  else crdEstoqueNota.Caption := 'produtos precisam de compra';
  PreencherGrade(grdRepor, 'select nome as "Produto", estoque as "Saldo", minimo as "Minimo" from produtos where estoque < minimo');
  PreencherGrade(grdUltimos, SQLUltimosPedidos);
  pbGrafico.Invalidate;
end;

end.
