unit uFrmCondicaoPagamentoCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmCondicaoPagamentoCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_parcelas: TLabel;
    edt_parcelas: TEdit;
    lbl_dias: TLabel;
    edt_dias: TEdit;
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
  FrmCondicaoPagamentoCad: TFrmCondicaoPagamentoCad;

implementation

uses
  uConexao, uCombos, uCondicaoPagamento;

{$R *.lfm}

procedure TFrmCondicaoPagamentoCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  edt_parcelas.Text := '0';
  edt_dias.Text := '0';
  if FId > 0 then
  begin
    q := Consultar('select * from condicoes where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        edt_parcelas.Text := q.FieldByName('parcelas').AsString;
        edt_dias.Text := q.FieldByName('dias').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmCondicaoPagamentoCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarCondicaoPagamento(FId, edt_nome.Text,
      edt_parcelas.Text,
      edt_dias.Text) then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmCondicaoPagamentoCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmCondicaoPagamentoCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
