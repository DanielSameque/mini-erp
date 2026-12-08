unit uFrmLojaCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmLojaCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_cidade_id: TLabel;
    cbo_cidade_id: TComboBox;
    lbl_documento: TLabel;
    edt_documento: TEdit;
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
  FrmLojaCad: TFrmLojaCad;

implementation

uses
  uConexao, uCombos, uLoja;

{$R *.lfm}

procedure TFrmLojaCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  CarregarCombo(cbo_cidade_id, 'select id, nome from cidades order by nome');
  edt_nome.Text := '';
  cbo_cidade_id.ItemIndex := -1;
  edt_documento.Text := '';
  if FId > 0 then
  begin
    q := Consultar('select * from lojas where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        SelecionarCombo(cbo_cidade_id, q.FieldByName('cidade_id').AsInteger);
        edt_documento.Text := q.FieldByName('documento').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmLojaCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarLoja(FId, edt_nome.Text,
      IntToStr(IdDoCombo(cbo_cidade_id)),
      edt_documento.Text) then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmLojaCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmLojaCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
