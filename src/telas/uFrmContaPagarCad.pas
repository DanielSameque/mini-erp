unit uFrmContaPagarCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmContaPagarCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_fornecedor: TLabel;
    edt_fornecedor: TEdit;
    lbl_vencimento: TLabel;
    edt_vencimento: TEdit;
    lbl_valor: TLabel;
    edt_valor: TEdit;
    lbl_pago: TLabel;
    cbo_pago: TComboBox;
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
  FrmContaPagarCad: TFrmContaPagarCad;

implementation

uses
  uConexao, uCombos, uContaPagar;

{$R *.lfm}

procedure TFrmContaPagarCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  cbo_pago.Items.CommaText := '0,1';
  edt_fornecedor.Text := '';
  edt_vencimento.Text := '';
  edt_valor.Text := '0';
  cbo_pago.ItemIndex := 0;
  if FId > 0 then
  begin
    q := Consultar('select * from pagar where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_fornecedor.Text := q.FieldByName('fornecedor').AsString;
        edt_vencimento.Text := q.FieldByName('vencimento').AsString;
        edt_valor.Text := q.FieldByName('valor').AsString;
        cbo_pago.ItemIndex := cbo_pago.Items.IndexOf(q.FieldByName('pago').AsString);
      end;
    finally
      q.Free;
    end;
  end;
  if edt_fornecedor.CanFocus then
    edt_fornecedor.SetFocus;
end;

procedure TFrmContaPagarCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarContaPagar(FId, edt_fornecedor.Text,
      edt_vencimento.Text,
      edt_valor.Text,
      cbo_pago.Text) then
  begin
    ShowMessage('Informe o fornecedor e um valor maior que zero.');
    Exit;
  end;
  Close;
end;

procedure TFrmContaPagarCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmContaPagarCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
