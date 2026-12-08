unit uFrmEstoque;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmEstoque = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    grd: TStringGrid;
    l1: TLabel;
    edtQtd: TEdit;
    pnlRodape: TPanel;
    btnEntrada: TPanel;
    btnInventario: TPanel;
    btnMov: TPanel;
    btnPosicao: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure grdClick(Sender: TObject);
    procedure btnEntradaClick(Sender: TObject);
    procedure btnInventarioClick(Sender: TObject);
    procedure btnMovClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FId: Integer;
  end;

var
  FrmEstoque: TFrmEstoque;

implementation

uses
  uConexao, uEstoque, uMovimento, uInventario;

{$R *.lfm}

procedure TFrmEstoque.FormShow(Sender: TObject);
begin
  PreencherGrade(grd, SQLPosicao);
  FId := 0;
end;

procedure TFrmEstoque.grdClick(Sender: TObject);
begin
  if grd.Row > 0 then
    FId := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmEstoque.btnEntradaClick(Sender: TObject);
begin
  if FId > 0 then
    EntradaEstoque(FId, StrToFloatDef(edtQtd.Text, 0));
  FormShow(nil);
end;

procedure TFrmEstoque.btnInventarioClick(Sender: TObject);
begin
  if FId > 0 then
    AjustarInventario(FId, StrToFloatDef(edtQtd.Text, 0));
  FormShow(nil);
end;

procedure TFrmEstoque.btnMovClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLMovimentos);
  FId := 0;
end;

procedure TFrmEstoque.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmEstoque.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
