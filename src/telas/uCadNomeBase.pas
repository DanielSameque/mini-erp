unit uCadNomeBase;

{$mode delphi}{$H+}

// Base dos cadastros que so tem o campo nome (centro de custo, marca, motivo de devolucao).
// Cada tela herda daqui, diz a tabela e chama a gravacao da sua unit de dominio.

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, LCLType;

type
  TFrmCadNome = class(TForm)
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
  protected
    // REGRA: informa a tabela do banco de onde o cadastro le o nome.
    function Tabela: string; virtual; abstract;
    // REGRA: grava o registro pela unit de dominio; False quando o nome nao foi preenchido.
    function Salvar: Boolean; virtual; abstract;
  public
    FId: Integer;
  end;

implementation

uses
  uConexao;

procedure TFrmCadNome.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edt_nome.Text := '';
  if FId > 0 then
  begin
    q := Consultar('select * from ' + Tabela + ' where id=' + IntToStr(FId));
    try
      if not q.EOF then
        edt_nome.Text := q.FieldByName('nome').AsString;
    finally
      q.Free;
    end;
  end;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmCadNome.btnSalvarClick(Sender: TObject);
begin
  if not Salvar then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmCadNome.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmCadNome.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
