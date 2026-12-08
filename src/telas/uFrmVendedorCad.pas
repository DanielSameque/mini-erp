unit uFrmVendedorCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmVendedorCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_comissao: TLabel;
    edt_comissao: TEdit;
    lbl_telefone: TLabel;
    edt_telefone: TEdit;
    lbl_loja_id: TLabel;
    cbo_loja_id: TComboBox;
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
  FrmVendedorCad: TFrmVendedorCad;

implementation

uses
  uConexao, uCombos, uVendedor;

{$R *.lfm}

procedure TFrmVendedorCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  CarregarCombo(cbo_loja_id, 'select id, nome from lojas order by nome');
  edt_nome.Text := '';
  edt_comissao.Text := '0';
  edt_telefone.Text := '';
  cbo_loja_id.ItemIndex := -1;
  if FId > 0 then
  begin
    q := Consultar('select * from vendedores where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        edt_comissao.Text := q.FieldByName('comissao').AsString;
        edt_telefone.Text := q.FieldByName('telefone').AsString;
        SelecionarCombo(cbo_loja_id, q.FieldByName('loja_id').AsInteger);
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmVendedorCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarVendedor(FId, edt_nome.Text,
      edt_comissao.Text,
      edt_telefone.Text,
      IntToStr(IdDoCombo(cbo_loja_id))) then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmVendedorCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmVendedorCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
