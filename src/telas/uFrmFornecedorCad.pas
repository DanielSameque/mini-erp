unit uFrmFornecedorCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmFornecedorCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_documento: TLabel;
    edt_documento: TEdit;
    lbl_telefone: TLabel;
    edt_telefone: TEdit;
    lbl_email: TLabel;
    edt_email: TEdit;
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
  FrmFornecedorCad: TFrmFornecedorCad;

implementation

uses
  uConexao, uCombos, uFornecedor;

{$R *.lfm}

procedure TFrmFornecedorCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  edt_documento.Text := '';
  edt_telefone.Text := '';
  edt_email.Text := '';
  if FId > 0 then
  begin
    q := Consultar('select * from fornecedores where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        edt_documento.Text := q.FieldByName('documento').AsString;
        edt_telefone.Text := q.FieldByName('telefone').AsString;
        edt_email.Text := q.FieldByName('email').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmFornecedorCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarFornecedor(FId, edt_nome.Text,
      edt_documento.Text,
      edt_telefone.Text,
      edt_email.Text) then
  begin
    ShowMessage('Informe o nome do fornecedor.');
    Exit;
  end;
  Close;
end;

procedure TFrmFornecedorCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFornecedorCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
