unit uFrmMotivoDevolucao;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmMotivoDevolucao = class(TForm)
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
  FrmMotivoDevolucao: TFrmMotivoDevolucao;

implementation

uses
  uConexao, uMotivoDevolucao, uFrmMotivoDevolucaoCad;

{$R *.lfm}

procedure TFrmMotivoDevolucao.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmMotivoDevolucao.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLMotivoDevolucao(edtBusca.Text));
end;

procedure TFrmMotivoDevolucao.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmMotivoDevolucao.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmMotivoDevolucao.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este motivo?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirMotivoDevolucao(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmMotivoDevolucao.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmMotivoDevolucao.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmMotivoDevolucao.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmMotivoDevolucao.AbrirCadastro(Id: Integer);
begin
  FrmMotivoDevolucaoCad.FId := Id;
  FrmMotivoDevolucaoCad.PopupMode := pmExplicit;
  FrmMotivoDevolucaoCad.PopupParent := Self;
  FrmMotivoDevolucaoCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
