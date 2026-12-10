unit uFrmTransportadoraCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmTransportadoraCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_documento: TLabel;
    edt_documento: TEdit;
    lbl_prazo: TLabel;
    edt_prazo: TEdit;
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
  FrmTransportadoraCad: TFrmTransportadoraCad;

implementation

uses
  uConexao, uCombos, uTransportadora;

{$R *.lfm}

procedure TFrmTransportadoraCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  edt_documento.Text := '';
  edt_prazo.Text := '0';
  if FId > 0 then
  begin
    q := Consultar('select * from transportadoras where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        edt_documento.Text := q.FieldByName('documento').AsString;
        edt_prazo.Text := q.FieldByName('prazo').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmTransportadoraCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarTransportadora(FId, edt_nome.Text,
      edt_documento.Text,
      edt_prazo.Text) then
  begin
    ShowMessage('Informe o nome da transportadora.');
    Exit;
  end;
  Close;
end;

procedure TFrmTransportadoraCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmTransportadoraCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
