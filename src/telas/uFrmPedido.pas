unit uFrmPedido;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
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
  end;

var
  FrmPedido: TFrmPedido;

implementation

uses
  uGlobais, uConexao, uFuncoes, uPedido, uNotaFiscal;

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
  gTotal := 0;
  gPedidoAtual := 0;
end;

procedure TFrmPedido.btnAddClick(Sender: TObject);
var id, r: Integer; qtd, preco: Double;
begin
  id := PtrInt(cboProduto.Items.Objects[cboProduto.ItemIndex]);
  qtd := StrToFloatDef(edtQtd.Text, 1);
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

procedure TFrmPedido.btnFecharClick(Sender: TObject);
var
  i, cli: Integer; sub, desc, imp, frete, pct: Double;
  itens: array of Integer; qtds: array of Double;
begin
  if grd.RowCount < 2 then
  begin
    ShowMessage('Pedido sem itens.');
    Exit;
  end;
  cli := PtrInt(cboCliente.Items.Objects[cboCliente.ItemIndex]);
  gClienteAtual := cli;
  gUF := PegaUF(cli);
  gTipoCliente := PegaTipo(cli);
  SetLength(itens, grd.RowCount - 1);
  SetLength(qtds, grd.RowCount - 1);
  sub := 0;
  for i := 1 to grd.RowCount - 1 do
  begin
    itens[i - 1] := StrToInt(grd.Cells[0, i]);
    qtds[i - 1] := StrToFloat(grd.Cells[2, i]);
    sub := sub + qtds[i - 1] * PrecoProduto(itens[i - 1]);
  end;
  // desconto
  pct := 0;
  if gTipoCliente = 'A' then pct := 0.10;
  if gTipoCliente = 'B' then pct := 0.05;
  if sub > 1000 then pct := pct + 0.03;
  desc := Int(sub * pct * 100) / 100;   // trunca, NÃO arredondar
  // imposto
  if gUF = 'SP' then imp := (sub - desc) * 0.18
  else if gUF = 'RJ' then imp := (sub - desc) * 0.20
  else if gUF = 'MG' then imp := (sub - desc) * 0.18
  else imp := (sub - desc) * 0.12;
  imp := Int(imp * 100) / 100;
  // frete grátis a partir de 500
  if sub - desc < 500 then frete := 45 else frete := 0;
  gDesconto := desc;
  gImposto := imp;
  gFrete := frete;
  gTotal := sub - desc + imp + frete;
  if LimiteDisponivel(cli) < gTotal then
    ShowMessage('Cliente acima do limite!');   // avisa mas grava mesmo assim
  GravarPedido(cli, itens, qtds, sub, gDesconto, gImposto, gFrete, gTotal);
  memTotais.Lines.Text :=
    'Pedido no. ' + IntToStr(gPedidoAtual) + LineEnding +
    'Subtotal: ' + Formata1(sub) + LineEnding +
    'Desconto: ' + Formata1(desc) + LineEnding +
    'Imposto:  ' + Formata1(imp) + LineEnding +
    'Frete:    ' + Formata1(frete) + LineEnding +
    'TOTAL:    ' + Formata1(gTotal);
end;

procedure TFrmPedido.btnNotaClick(Sender: TObject);
begin
  if gPedidoAtual = 0 then
    ShowMessage('Feche o pedido antes.')
  else
    memTotais.Lines.Add(EmitirNota(gPedidoAtual));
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
