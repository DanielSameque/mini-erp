unit uFrmUnidadeMedidaCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmUnidadeMedidaCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_descricao: TLabel;
    edt_descricao: TEdit;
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
  FrmUnidadeMedidaCad: TFrmUnidadeMedidaCad;

implementation

uses
  uConexao, uCombos, uUnidadeMedida;

{$R *.lfm}

procedure TFrmUnidadeMedidaCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  edt_descricao.Text := '';
  if FId > 0 then
  begin
    q := Consultar('select * from unidades where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        edt_descricao.Text := q.FieldByName('descricao').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmUnidadeMedidaCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarUnidadeMedida(FId, edt_nome.Text,
      edt_descricao.Text) then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmUnidadeMedidaCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmUnidadeMedidaCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
