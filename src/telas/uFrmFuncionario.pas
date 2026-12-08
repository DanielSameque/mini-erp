unit uFrmFuncionario;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmFuncionario = class(TForm)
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
  FrmFuncionario: TFrmFuncionario;

implementation

uses
  uConexao, uFuncionario, uFrmFuncionarioCad;

{$R *.lfm}

procedure TFrmFuncionario.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmFuncionario.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLFuncionario(edtBusca.Text));
end;

procedure TFrmFuncionario.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmFuncionario.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmFuncionario.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este funcionário?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirFuncionario(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmFuncionario.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFuncionario.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmFuncionario.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmFuncionario.AbrirCadastro(Id: Integer);
begin
  FrmFuncionarioCad.FId := Id;
  FrmFuncionarioCad.PopupMode := pmExplicit;
  FrmFuncionarioCad.PopupParent := Self;
  FrmFuncionarioCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
