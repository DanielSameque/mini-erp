unit uFrmCategoria;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmCategoria = class(TForm)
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
  FrmCategoria: TFrmCategoria;

implementation

uses
  uConexao, uCategoria, uFrmCategoriaCad;

{$R *.lfm}

procedure TFrmCategoria.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmCategoria.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLCategoria(edtBusca.Text));
end;

procedure TFrmCategoria.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmCategoria.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmCategoria.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este categoria?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirCategoria(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmCategoria.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmCategoria.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmCategoria.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmCategoria.AbrirCadastro(Id: Integer);
begin
  FrmCategoriaCad.FId := Id;
  FrmCategoriaCad.PopupMode := pmExplicit;
  FrmCategoriaCad.PopupParent := Self;
  FrmCategoriaCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
