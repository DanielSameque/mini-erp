unit uFrmMotivoDevolucaoCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmMotivoDevolucaoCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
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
  FrmMotivoDevolucaoCad: TFrmMotivoDevolucaoCad;

implementation

uses
  uConexao, uCombos, uMotivoDevolucao;

{$R *.lfm}

procedure TFrmMotivoDevolucaoCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  if FId > 0 then
  begin
    q := Consultar('select * from motivos where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmMotivoDevolucaoCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarMotivoDevolucao(FId, edt_nome.Text) then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmMotivoDevolucaoCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmMotivoDevolucaoCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
