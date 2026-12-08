unit uFrmTabelaPrecoCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmTabelaPrecoCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_ajuste: TLabel;
    edt_ajuste: TEdit;
    pnlRodape: TPanel;
    btnSalvar: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    FId: Integer;
  end;

var
  FrmTabelaPrecoCad: TFrmTabelaPrecoCad;

implementation

uses
  uConexao, uCombos, uTabelaPreco;

{$R *.lfm}

procedure TFrmTabelaPrecoCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  edt_ajuste.Text := '0';
  if FId > 0 then
  begin
    q := Consultar('select * from tabelas_preco where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        edt_ajuste.Text := q.FieldByName('ajuste').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmTabelaPrecoCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarTabelaPreco(FId, edt_nome.Text,
      edt_ajuste.Text) then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmTabelaPrecoCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmTabelaPrecoCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
