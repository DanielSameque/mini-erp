unit uFrmPedidos;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmPedidos = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    edtBusca: TEdit;
    btnBuscar: TPanel;
    grd: TStringGrid;
    lblItens: TLabel;
    grdItens: TStringGrid;
    pnlRodape: TPanel;
    btnCancelar: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnBuscarClick(Sender: TObject);
    procedure grdClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmPedidos: TFrmPedidos;

implementation

uses
  uConexao, uConsultaPedido;

{$R *.lfm}

procedure TFrmPedidos.FormShow(Sender: TObject);
begin
  btnBuscarClick(nil);
end;

procedure TFrmPedidos.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLPedidos(edtBusca.Text));
  grdClick(nil);
end;

procedure TFrmPedidos.grdClick(Sender: TObject);
begin
  if grd.RowCount > 1 then
    PreencherGrade(grdItens, SQLItensPedido(StrToIntDef(grd.Cells[0, grd.Row], 0)));
end;

procedure TFrmPedidos.btnCancelarClick(Sender: TObject);
begin
  if grd.RowCount < 2 then Exit;
  if MessageDlg('Cancelar', 'Cancelar o pedido ' + grd.Cells[0, grd.Row] + '?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  CancelarPedido(StrToInt(grd.Cells[0, grd.Row]));
  btnBuscarClick(nil);
end;

procedure TFrmPedidos.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmPedidos.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
