unit uFrmFuncionarioCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmFuncionarioCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_cargo: TLabel;
    edt_cargo: TEdit;
    lbl_salario: TLabel;
    edt_salario: TEdit;
    lbl_admissao: TLabel;
    edt_admissao: TEdit;
    lbl_senha: TLabel;
    edt_senha: TEdit;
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
  FrmFuncionarioCad: TFrmFuncionarioCad;

implementation

uses
  uConexao, uCombos, uFuncionario;

{$R *.lfm}

procedure TFrmFuncionarioCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  edt_cargo.Text := '';
  edt_salario.Text := '0';
  edt_admissao.Text := '';
  edt_senha.Text := '';
  if FId > 0 then
  begin
    q := Consultar('select * from funcionarios where id=' + IntToStr(FId));
    try
      if not q.EOF then
      begin
        edt_nome.Text := q.FieldByName('nome').AsString;
        edt_cargo.Text := q.FieldByName('cargo').AsString;
        edt_salario.Text := q.FieldByName('salario').AsString;
        edt_admissao.Text := q.FieldByName('admissao').AsString;
        edt_senha.Text := q.FieldByName('senha').AsString;
      end;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmFuncionarioCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarFuncionario(FId, edt_nome.Text,
      edt_cargo.Text,
      edt_salario.Text,
      edt_admissao.Text,
      edt_senha.Text) then
  begin
    ShowMessage('Informe nome, cargo e senha do funcionario.');
    Exit;
  end;
  Close;
end;

procedure TFrmFuncionarioCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFuncionarioCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
