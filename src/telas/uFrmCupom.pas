unit uFrmCupom;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmCupom = class(TForm)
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
  FrmCupom: TFrmCupom;

implementation

uses
  uConexao, uCupom, uFrmCupomCad;

{$R *.lfm}

procedure TFrmCupom.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmCupom.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLCupom(edtBusca.Text));
end;

procedure TFrmCupom.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmCupom.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmCupom.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este cupom?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirCupom(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmCupom.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmCupom.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmCupom.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmCupom.AbrirCadastro(Id: Integer);
begin
  FrmCupomCad.FId := Id;
  FrmCupomCad.PopupMode := pmExplicit;
  FrmCupomCad.PopupParent := Self;
  FrmCupomCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
