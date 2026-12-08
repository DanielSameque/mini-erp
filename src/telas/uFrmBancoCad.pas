unit uFrmBancoCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmBancoCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_agencia: TLabel;
    edt_agencia: TEdit;
    lbl_conta: TLabel;
    edt_conta: TEdit;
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
  FrmBancoCad: TFrmBancoCad;

implementation

uses
  uConexao, uCombos, uBanco;

{$R *.lfm}

procedure TFrmBancoCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  edt_agencia.Text := '';
  edt_conta.Text := '';
  if FId > 0 then
  begin
    q := Consultar('select * from bancos where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        edt_agencia.Text := q.FieldByName('agencia').AsString;
        edt_conta.Text := q.FieldByName('conta').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmBancoCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarBanco(FId, edt_nome.Text,
      edt_agencia.Text,
      edt_conta.Text) then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmBancoCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmBancoCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
