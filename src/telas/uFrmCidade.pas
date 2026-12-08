unit uFrmCidade;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmCidade = class(TForm)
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
  FrmCidade: TFrmCidade;

implementation

uses
  uConexao, uCidade, uFrmCidadeCad;

{$R *.lfm}

procedure TFrmCidade.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmCidade.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLCidade(edtBusca.Text));
end;

procedure TFrmCidade.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmCidade.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmCidade.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este cidade?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirCidade(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmCidade.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmCidade.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmCidade.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmCidade.AbrirCadastro(Id: Integer);
begin
  FrmCidadeCad.FId := Id;
  FrmCidadeCad.PopupMode := pmExplicit;
  FrmCidadeCad.PopupParent := Self;
  FrmCidadeCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
