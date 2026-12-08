unit uFrmPontoCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmPontoCaixa = class(TForm)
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
  FrmPontoCaixa: TFrmPontoCaixa;

implementation

uses
  uConexao, uPontoCaixa, uFrmPontoCaixaCad;

{$R *.lfm}

procedure TFrmPontoCaixa.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmPontoCaixa.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLPontoCaixa(edtBusca.Text));
end;

procedure TFrmPontoCaixa.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmPontoCaixa.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmPontoCaixa.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este caixa?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirPontoCaixa(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmPontoCaixa.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmPontoCaixa.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmPontoCaixa.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmPontoCaixa.AbrirCadastro(Id: Integer);
begin
  FrmPontoCaixaCad.FId := Id;
  FrmPontoCaixaCad.PopupMode := pmExplicit;
  FrmPontoCaixaCad.PopupParent := Self;
  FrmPontoCaixaCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
