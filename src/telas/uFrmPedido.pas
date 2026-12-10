unit uFrmPedido;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType,
  uCalculoPedido, uCalculoPedidoBanco;

type
  TIdsPedido = array of Integer;
  TQtdsPedido = array of Double;

  TFrmPedido = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    l1: TLabel;
    cboCliente: TComboBox;
    l2: TLabel;
    cboProduto: TComboBox;
    l3: TLabel;
    edtQtd: TEdit;
    btnAdd: TPanel;
    grd: TStringGrid;
    pnlTotais: TPanel;
    lblResumoPedido: TLabel;
    memTotais: TMemo;
    pnlRodape: TPanel;
    btnFechar: TPanel;
    btnNota: TPanel;
    btnLimpar: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnAddClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure btnNotaClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FPedidoId: Integer;   // pedido fechado nesta tela (0 = nenhum)
    // REGRA: so deixa fechar com itens, cliente selecionado e todas as quantidades maiores que zero.
    function PodeFechar: Boolean;
    // REGRA: copia os itens do grid para os arrays e devolve o subtotal (qtd x preco atual do produto).
    function LerItens(out Itens: TIdsPedido; out Qtds: TQtdsPedido): Double;
    // REGRA: mostra no memo o numero do pedido e os totais, sempre nas mesmas linhas e formato.
    procedure MostrarTotais(const Tot: TTotaisPedido);
  end;

var
  FrmPedido: TFrmPedido;

implementation

uses
  uConexao, uFuncoes, uPedido, uNotaFiscal, uValidaTela;

{$R *.lfm}

procedure TFrmPedido.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  cboCliente.Items.Clear;
  q := Consultar('select id, nome from clientes order by id');
  while not q.EOF do
  begin
    cboCliente.Items.AddObject(q.Fields[1].AsString, TObject(PtrInt(q.Fields[0].AsInteger)));
    q.Next;
  end;
  q.Free;
  cboProduto.Items.Clear;
  q := Consultar('select id, nome from produtos order by id');
  while not q.EOF do
  begin
    cboProduto.Items.AddObject(q.Fields[1].AsString, TObject(PtrInt(q.Fields[0].AsInteger)));
    q.Next;
  end;
  q.Free;
  cboCliente.ItemIndex := 0;
  cboProduto.ItemIndex := 0;
  edtQtd.Text := '1';
  btnLimparClick(nil);
end;

procedure TFrmPedido.btnLimparClick(Sender: TObject);
begin
  grd.RowCount := 1;
  grd.ColCount := 5;
  grd.FixedRows := 0;
  grd.Cells[0, 0] := 'Cod'; grd.Cells[1, 0] := 'Produto'; grd.Cells[2, 0] := 'Qtd';
  grd.Cells[3, 0] := 'Preco'; grd.Cells[4, 0] := 'Valor';
  grd.ColWidths[0] := 60; grd.ColWidths[1] := 320; grd.ColWidths[2] := 70; grd.ColWidths[3] := 110; grd.ColWidths[4] := 110;
  memTotais.Clear;
  LimparPedidoAtual;
  FPedidoId := 0;
end;

procedure TFrmPedido.btnAddClick(Sender: TObject);
var id, r: Integer; qtd, preco: Double;
begin
  if not ComboSelecionado(cboProduto, 'Selecione um produto.') then Exit;
  if not LerQtdPositiva(edtQtd, qtd) then Exit;
  id := PtrInt(cboProduto.Items.Objects[cboProduto.ItemIndex]);
  if not TemEstoque(id, qtd) then
    ShowMessage('Atencao: estoque insuficiente!');
  preco := PrecoProduto(id);
  r := grd.RowCount;
  grd.RowCount := r + 1;
  grd.FixedRows := 1;
  grd.Cells[0, r] := IntToStr(id);
  grd.Cells[1, r] := cboProduto.Text;
  grd.Cells[2, r] := FloatToStr(qtd);
  grd.Cells[3, r] := FormatFloat('0.00', preco);
  grd.Cells[4, r] := FormatFloat('0.00', preco * qtd);
end;

function TFrmPedido.PodeFechar: Boolean;
var i: Integer;
begin
  Result := False;
  if grd.RowCount < 2 then
  begin
    ShowMessage('Pedido sem itens.');
    Exit;
  end;
  if not ComboSelecionado(cboCliente, 'Selecione um cliente.') then Exit;
  for i := 1 to grd.RowCount - 1 do
    if StrToFloatDef(grd.Cells[2, i], 0) <= 0 then
    begin
      ShowMessage('Quantidade invalida no item ' + IntToStr(i) + '.');
      Exit;
    end;
  Result := True;
end;

function TFrmPedido.LerItens(out Itens: TIdsPedido; out Qtds: TQtdsPedido): Double;
var i: Integer;
begin
  SetLength(Itens, grd.RowCount - 1);
  SetLength(Qtds, grd.RowCount - 1);
  Result := 0;
  for i := 1 to grd.RowCount - 1 do
  begin
    Itens[i - 1] := StrToInt(grd.Cells[0, i]);
    Qtds[i - 1] := StrToFloat(grd.Cells[2, i]);
    Result := Result + Qtds[i - 1] * PrecoProduto(Itens[i - 1]);
  end;
end;

procedure TFrmPedido.MostrarTotais(const Tot: TTotaisPedido);
begin
  memTotais.Lines.Text :=
    'Pedido no. ' + IntToStr(FPedidoId) + LineEnding +
    'Subtotal: ' + Formata1(Tot.Subtotal) + LineEnding +
    'Desconto: ' + Formata1(Tot.Desconto) + LineEnding +
    'Imposto:  ' + Formata1(Tot.Imposto) + LineEnding +
    'Frete:    ' + Formata1(Tot.Frete) + LineEnding +
    'TOTAL:    ' + Formata1(Tot.Total);
end;

procedure TFrmPedido.btnFecharClick(Sender: TObject);
var
  cli: Integer; tot: TTotaisPedido;
  itens: TIdsPedido; qtds: TQtdsPedido;
begin
  if not PodeFechar then Exit;
  cli := PtrInt(cboCliente.Items.Objects[cboCliente.ItemIndex]);
  tot := CalcularTotaisCliente(cli, LerItens(itens, qtds));   // regra oficial do pedido
  if LimiteDisponivel(cli) < tot.Total then
  begin
    ShowMessage('Cliente acima do limite: pedido nao gravado.');
    Exit;
  end;
  FPedidoId := GravarPedido(cli, itens, qtds, tot.Subtotal, tot.Desconto, tot.Imposto, tot.Frete, tot.Total);
  MostrarTotais(tot);
end;

procedure TFrmPedido.btnNotaClick(Sender: TObject);
begin
  if FPedidoId = 0 then
    ShowMessage('Feche o pedido antes.')
  else
    memTotais.Lines.Add(EmitirNota(FPedidoId));
end;

procedure TFrmPedido.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmPedido.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
