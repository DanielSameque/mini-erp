unit uFrmCampanhaCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmCampanhaCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_produto_id: TLabel;
    cbo_produto_id: TComboBox;
    lbl_desconto: TLabel;
    edt_desconto: TEdit;
    lbl_inicio: TLabel;
    edt_inicio: TEdit;
    lbl_fim: TLabel;
    edt_fim: TEdit;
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
  FrmCampanhaCad: TFrmCampanhaCad;

implementation

uses
  uConexao, uCombos, uCampanha;

{$R *.lfm}

procedure TFrmCampanhaCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  CarregarCombo(cbo_produto_id, 'select id, nome from produtos order by nome');
  edt_nome.Text := '';
  cbo_produto_id.ItemIndex := -1;
  edt_desconto.Text := '0';
  edt_inicio.Text := '';
  edt_fim.Text := '';
  if FId > 0 then
  begin
    q := Consultar('select * from campanhas where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        SelecionarCombo(cbo_produto_id, q.FieldByName('produto_id').AsInteger);
        edt_desconto.Text := q.FieldByName('desconto').AsString;
        edt_inicio.Text := q.FieldByName('inicio').AsString;
        edt_fim.Text := q.FieldByName('fim').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmCampanhaCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarCampanha(FId, edt_nome.Text,
      IntToStr(IdDoCombo(cbo_produto_id)),
      edt_desconto.Text,
      edt_inicio.Text,
      edt_fim.Text) then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmCampanhaCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmCampanhaCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
