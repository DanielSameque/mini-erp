unit uFrmCupomCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmCupomCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_desconto: TLabel;
    edt_desconto: TEdit;
    lbl_validade: TLabel;
    edt_validade: TEdit;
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
  FrmCupomCad: TFrmCupomCad;

implementation

uses
  uConexao, uCombos, uCupom;

{$R *.lfm}

procedure TFrmCupomCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  edt_desconto.Text := '0';
  edt_validade.Text := '';
  if FId > 0 then
  begin
    q := Consultar('select * from cupons where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        edt_desconto.Text := q.FieldByName('desconto').AsString;
        edt_validade.Text := q.FieldByName('validade').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmCupomCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarCupom(FId, edt_nome.Text,
      edt_desconto.Text,
      edt_validade.Text) then
  begin
    ShowMessage('Informe o nome do cupom.');
    Exit;
  end;
  Close;
end;

procedure TFrmCupomCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmCupomCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
