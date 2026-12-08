unit uFrmCidadeCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmCidadeCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_uf: TLabel;
    edt_uf: TEdit;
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
  FrmCidadeCad: TFrmCidadeCad;

implementation

uses
  uConexao, uCombos, uCidade;

{$R *.lfm}

procedure TFrmCidadeCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  edt_uf.Text := '';
  if FId > 0 then
  begin
    q := Consultar('select * from cidades where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        edt_uf.Text := q.FieldByName('uf').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmCidadeCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarCidade(FId, edt_nome.Text,
      edt_uf.Text) then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmCidadeCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmCidadeCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
