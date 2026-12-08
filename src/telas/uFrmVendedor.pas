unit uFrmVendedor;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmVendedor = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    edtBusca: TEdit;
    btnBuscar: TPanel;
    grd: TStringGrid;
    pnlRodape: TPanel;
    btnNovo: TPanel;
    btnEditar: TPanel;
    btnExcluir: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnBuscarClick(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    function IdSelecionado: Integer;
    procedure AbrirCadastro(Id: Integer);
  end;

var
  FrmVendedor: TFrmVendedor;

implementation

uses
  uConexao, uVendedor, uFrmVendedorCad;

{$R *.lfm}

procedure TFrmVendedor.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmVendedor.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLVendedor(edtBusca.Text));
end;

procedure TFrmVendedor.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmVendedor.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmVendedor.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este vendedor?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirVendedor(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmVendedor.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmVendedor.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmVendedor.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmVendedor.AbrirCadastro(Id: Integer);
begin
  FrmVendedorCad.FId := Id;
  FrmVendedorCad.PopupMode := pmExplicit;
  FrmVendedorCad.PopupParent := Self;
  FrmVendedorCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
