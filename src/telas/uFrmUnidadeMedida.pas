unit uFrmUnidadeMedida;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmUnidadeMedida = class(TForm)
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
  FrmUnidadeMedida: TFrmUnidadeMedida;

implementation

uses
  uConexao, uUnidadeMedida, uFrmUnidadeMedidaCad;

{$R *.lfm}

procedure TFrmUnidadeMedida.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmUnidadeMedida.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLUnidadeMedida(edtBusca.Text));
end;

procedure TFrmUnidadeMedida.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmUnidadeMedida.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmUnidadeMedida.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este unidade?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirUnidadeMedida(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmUnidadeMedida.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmUnidadeMedida.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

function TFrmUnidadeMedida.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmUnidadeMedida.AbrirCadastro(Id: Integer);
begin
  FrmUnidadeMedidaCad.FId := Id;
  FrmUnidadeMedidaCad.PopupMode := pmExplicit;
  FrmUnidadeMedidaCad.PopupParent := Self;
  FrmUnidadeMedidaCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
