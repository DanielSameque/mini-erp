unit uFrmLoja;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmLoja = class(TForm)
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
  FrmLoja: TFrmLoja;

implementation

uses
  uConexao, uLoja, uFrmLojaCad;

{$R *.lfm}

procedure TFrmLoja.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmLoja.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLLoja(edtBusca.Text));
end;

procedure TFrmLoja.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmLoja.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmLoja.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este loja?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirLoja(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmLoja.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmLoja.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmLoja.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmLoja.AbrirCadastro(Id: Integer);
begin
  FrmLojaCad.FId := Id;
  FrmLojaCad.PopupMode := pmExplicit;
  FrmLojaCad.PopupParent := Self;
  FrmLojaCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
