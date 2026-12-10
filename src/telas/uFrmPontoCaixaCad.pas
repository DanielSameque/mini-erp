unit uFrmPontoCaixaCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmPontoCaixaCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_loja_id: TLabel;
    cbo_loja_id: TComboBox;
    lbl_situacao: TLabel;
    cbo_situacao: TComboBox;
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
  FrmPontoCaixaCad: TFrmPontoCaixaCad;

implementation

uses
  uConexao, uCombos, uPontoCaixa;

{$R *.lfm}

procedure TFrmPontoCaixaCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  CarregarCombo(cbo_loja_id, 'select id, nome from lojas order by nome');
  cbo_situacao.Items.CommaText := 'Aberto,Fechado';
  edt_nome.Text := '';
  cbo_loja_id.ItemIndex := -1;
  cbo_situacao.ItemIndex := 0;
  if FId > 0 then
  begin
    q := Consultar('select * from caixas where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        SelecionarCombo(cbo_loja_id, q.FieldByName('loja_id').AsInteger);
        cbo_situacao.ItemIndex := cbo_situacao.Items.IndexOf(q.FieldByName('situacao').AsString);
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmPontoCaixaCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarPontoCaixa(FId, edt_nome.Text,
      IntToStr(IdDoCombo(cbo_loja_id)),
      cbo_situacao.Text) then
  begin
    ShowMessage('Informe o nome do ponto de caixa.');
    Exit;
  end;
  Close;
end;

procedure TFrmPontoCaixaCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmPontoCaixaCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
