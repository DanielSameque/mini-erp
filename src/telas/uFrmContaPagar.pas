unit uFrmContaPagar;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmContaPagar = class(TForm)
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
  FrmContaPagar: TFrmContaPagar;

implementation

uses
  uConexao, uContaPagar, uFrmContaPagarCad;

{$R *.lfm}

procedure TFrmContaPagar.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmContaPagar.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLContaPagar(edtBusca.Text));
end;

procedure TFrmContaPagar.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmContaPagar.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmContaPagar.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este lançamento?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirContaPagar(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmContaPagar.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmContaPagar.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmContaPagar.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmContaPagar.AbrirCadastro(Id: Integer);
begin
  FrmContaPagarCad.FId := Id;
  FrmContaPagarCad.PopupMode := pmExplicit;
  FrmContaPagarCad.PopupParent := Self;
  FrmContaPagarCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
