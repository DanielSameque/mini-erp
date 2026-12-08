unit uFrmFormaPagamentoCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmFormaPagamentoCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_taxa: TLabel;
    edt_taxa: TEdit;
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
  FrmFormaPagamentoCad: TFrmFormaPagamentoCad;

implementation

uses
  uConexao, uCombos, uFormaPagamento;

{$R *.lfm}

procedure TFrmFormaPagamentoCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  edt_taxa.Text := '0';
  if FId > 0 then
  begin
    q := Consultar('select * from formas_pagamento where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        edt_taxa.Text := q.FieldByName('taxa').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmFormaPagamentoCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarFormaPagamento(FId, edt_nome.Text,
      edt_taxa.Text) then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmFormaPagamentoCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFormaPagamentoCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
