unit uFrmTabelaPreco;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmTabelaPreco = class(TForm)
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
  FrmTabelaPreco: TFrmTabelaPreco;

implementation

uses
  uConexao, uTabelaPreco, uFrmTabelaPrecoCad;

{$R *.lfm}

procedure TFrmTabelaPreco.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmTabelaPreco.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLTabelaPreco(edtBusca.Text));
end;

procedure TFrmTabelaPreco.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmTabelaPreco.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmTabelaPreco.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este tabela?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirTabelaPreco(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmTabelaPreco.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmTabelaPreco.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmTabelaPreco.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmTabelaPreco.AbrirCadastro(Id: Integer);
begin
  FrmTabelaPrecoCad.FId := Id;
  FrmTabelaPrecoCad.PopupMode := pmExplicit;
  FrmTabelaPrecoCad.PopupParent := Self;
  FrmTabelaPrecoCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
