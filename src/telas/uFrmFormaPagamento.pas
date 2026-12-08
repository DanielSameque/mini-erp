unit uFrmFormaPagamento;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmFormaPagamento = class(TForm)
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
  FrmFormaPagamento: TFrmFormaPagamento;

implementation

uses
  uConexao, uFormaPagamento, uFrmFormaPagamentoCad;

{$R *.lfm}

procedure TFrmFormaPagamento.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmFormaPagamento.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLFormaPagamento(edtBusca.Text));
end;

procedure TFrmFormaPagamento.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmFormaPagamento.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmFormaPagamento.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este forma de pagamento?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirFormaPagamento(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmFormaPagamento.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFormaPagamento.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmFormaPagamento.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmFormaPagamento.AbrirCadastro(Id: Integer);
begin
  FrmFormaPagamentoCad.FId := Id;
  FrmFormaPagamentoCad.PopupMode := pmExplicit;
  FrmFormaPagamentoCad.PopupParent := Self;
  FrmFormaPagamentoCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
