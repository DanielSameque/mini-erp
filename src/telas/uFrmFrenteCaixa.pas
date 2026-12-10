unit uFrmFrenteCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType,
  uCalculoPedido;

type
  TFrmFrenteCaixa = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    l1: TLabel;
    cboProduto: TComboBox;
    l2: TLabel;
    edtQtd: TEdit;
    btnAdd: TPanel;
    grd: TStringGrid;
    pnlCaixa: TPanel;
    lblTotalRot: TLabel;
    lblTotal: TLabel;
    lblDesc: TLabel;
    lblForma: TLabel;
    cboForma: TComboBox;
    lblVend: TLabel;
    cboVendedor: TComboBox;
    lblCli: TLabel;
    cboCliente: TComboBox;
    pnlRodape: TPanel;
    btnFinalizar: TPanel;
    btnRemover: TPanel;
    btnLimpar: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnAddClick(Sender: TObject);
    procedure btnRemoverClick(Sender: TObject);
    procedure cboFormaChange(Sender: TObject);
    procedure btnFinalizarClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FTotais: TTotaisPedido;   // totais da venda em andamento (recalculados a cada mudanca)
    // REGRA: cliente escolhido no caixa; sem escolha, o consumidor final.
    function ClienteDaVenda: Integer;
    // REGRA: a venda so finaliza com itens e dentro do limite de credito do cliente escolhido.
    function PodeFinalizar: Boolean;
  end;

var
  FrmFrenteCaixa: TFrmFrenteCaixa;

implementation

uses
  uConexao, uCombos, uFuncoes, uFormatacao, uPedido, uVendaCaixa, uValidaTela;

{$R *.lfm}

procedure TFrmFrenteCaixa.FormShow(Sender: TObject);
begin
  CarregarCombo(cboProduto, 'select id, nome from produtos order by nome');
  CarregarCombo(cboForma, 'select id, nome from formas_pagamento order by id');
  CarregarCombo(cboVendedor, 'select id, nome from vendedores order by id');
  CarregarCombo(cboCliente, 'select id, nome from clientes order by nome');
  SelecionarCombo(cboCliente, CONSUMIDOR_FINAL);   // padrao: consumidor final; o operador pode trocar
  edtQtd.Text := '1';
  btnLimparClick(nil);
end;

procedure TFrmFrenteCaixa.btnLimparClick(Sender: TObject);
begin
  grd.RowCount := 1;
  grd.ColCount := 5;
  grd.FixedRows := 0;
  grd.Cells[0, 0] := 'Cod'; grd.Cells[1, 0] := 'Produto'; grd.Cells[2, 0] := 'Qtd';
  grd.Cells[3, 0] := 'Preco'; grd.Cells[4, 0] := 'Valor';
  grd.ColWidths[0] := 60; grd.ColWidths[1] := 320; grd.ColWidths[2] := 70; grd.ColWidths[3] := 110; grd.ColWidths[4] := 110;
  SelecionarCombo(cboCliente, CONSUMIDOR_FINAL);   // proxima venda volta ao consumidor final
  cboFormaChange(nil);
end;

procedure TFrmFrenteCaixa.btnAddClick(Sender: TObject);
var id, r: Integer; qtd: Double;
begin
  if not ComboSelecionado(cboProduto, 'Selecione um produto.') then Exit;
  if not LerQtdPositiva(edtQtd, qtd) then Exit;
  id := IdDoCombo(cboProduto);
  if not TemEstoque(id, qtd) then
  begin
    ShowMessage('Estoque insuficiente para ' + cboProduto.Text + '.');
    Exit;
  end;
  r := grd.RowCount;
  grd.RowCount := r + 1;
  grd.FixedRows := 1;
  grd.Cells[0, r] := IntToStr(id);
  grd.Cells[1, r] := cboProduto.Text;
  grd.Cells[2, r] := FloatToStr(qtd);
  grd.Cells[3, r] := FormatFloat('0.00', PrecoProduto(id));
  grd.Cells[4, r] := FormatFloat('0.00', PrecoProduto(id) * qtd);
  cboFormaChange(nil);
end;

procedure TFrmFrenteCaixa.btnRemoverClick(Sender: TObject);
var i: Integer;
begin
  if (grd.Row < 1) or (grd.RowCount < 2) then Exit;
  for i := grd.Row to grd.RowCount - 2 do
    grd.Rows[i].Assign(grd.Rows[i + 1]);
  if grd.RowCount = 2 then
    grd.FixedRows := 0;
  grd.RowCount := grd.RowCount - 1;
  cboFormaChange(nil);
end;

procedure TFrmFrenteCaixa.cboFormaChange(Sender: TObject);
var i: Integer; sub: Double;
begin
  sub := 0;
  for i := 1 to grd.RowCount - 1 do
    sub := sub + StrToFloat(grd.Cells[2, i]) * PrecoProduto(StrToInt(grd.Cells[0, i]));
  FTotais := TotaisCaixa(ClienteDaVenda, sub);   // regra oficial do pedido
  lblTotal.Caption := Dinheiro(FTotais.Total);
  lblDesc.Caption := 'Desconto: ' + Dinheiro(FTotais.Desconto) + '  Imposto: ' + Dinheiro(FTotais.Imposto) +
    '  Frete: ' + Dinheiro(FTotais.Frete);
end;

procedure TFrmFrenteCaixa.btnFinalizarClick(Sender: TObject);
var
  i, pedido: Integer; itens: array of Integer; qtds: array of Double;
begin
  if not PodeFinalizar then
    Exit;
  SetLength(itens, grd.RowCount - 1);
  SetLength(qtds, grd.RowCount - 1);
  for i := 1 to grd.RowCount - 1 do
  begin
    itens[i - 1] := StrToInt(grd.Cells[0, i]);
    qtds[i - 1] := StrToFloat(grd.Cells[2, i]);
  end;
  pedido := GravarPedido(ClienteDaVenda, itens, qtds, FTotais.Subtotal, FTotais.Desconto, FTotais.Imposto,
    FTotais.Frete, FTotais.Total);
  Executar('update pedidos set forma_id=' + IntToStr(IdDoCombo(cboForma)) + ', vendedor_id=' +
    IntToStr(IdDoCombo(cboVendedor)) + ' where id=' + IntToStr(pedido));
  btnLimparClick(nil);
  lblDesc.Caption := 'Venda ' + IntToStr(pedido) + ' registrada';
end;

// REGRA: a venda so finaliza com itens e dentro do limite de credito do cliente escolhido.
function TFrmFrenteCaixa.PodeFinalizar: Boolean;
begin
  Result := False;
  if grd.RowCount < 2 then
    ShowMessage('Nenhum item na venda.')
  else
  begin
    cboFormaChange(nil);   // totais atualizados para o cliente escolhido
    if LimiteImpedeVenda(ClienteDaVenda, FTotais.Total) then
      ShowMessage('Cliente acima do limite: venda nao registrada.')
    else
      Result := True;
  end;
end;

// REGRA: cliente escolhido no caixa; sem escolha, o consumidor final.
function TFrmFrenteCaixa.ClienteDaVenda: Integer;
begin
  Result := IdDoCombo(cboCliente);
  if Result <= 0 then
    Result := CONSUMIDOR_FINAL;
end;

procedure TFrmFrenteCaixa.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFrenteCaixa.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
