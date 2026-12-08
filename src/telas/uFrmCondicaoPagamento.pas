unit uFrmCondicaoPagamento;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmCondicaoPagamento = class(TForm)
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
  FrmCondicaoPagamento: TFrmCondicaoPagamento;

implementation

uses
  uConexao, uCondicaoPagamento, uFrmCondicaoPagamentoCad;

{$R *.lfm}

procedure TFrmCondicaoPagamento.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmCondicaoPagamento.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLCondicaoPagamento(edtBusca.Text));
end;

procedure TFrmCondicaoPagamento.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmCondicaoPagamento.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmCondicaoPagamento.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este condição?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirCondicaoPagamento(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmCondicaoPagamento.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmCondicaoPagamento.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmCondicaoPagamento.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmCondicaoPagamento.AbrirCadastro(Id: Integer);
begin
  FrmCondicaoPagamentoCad.FId := Id;
  FrmCondicaoPagamentoCad.PopupMode := pmExplicit;
  FrmCondicaoPagamentoCad.PopupParent := Self;
  FrmCondicaoPagamentoCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
