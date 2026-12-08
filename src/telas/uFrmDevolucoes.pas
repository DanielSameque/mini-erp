unit uFrmDevolucoes;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmDevolucoes = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    grd: TStringGrid;
    l1: TLabel;
    edtPedido: TEdit;
    l2: TLabel;
    cboProduto: TComboBox;
    l3: TLabel;
    cboMotivo: TComboBox;
    l4: TLabel;
    edtQtd: TEdit;
    pnlRodape: TPanel;
    btnDevolver: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnDevolverClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmDevolucoes: TFrmDevolucoes;

implementation

uses
  uConexao, uCombos, uDevolucao;

{$R *.lfm}

procedure TFrmDevolucoes.FormShow(Sender: TObject);
begin
  CarregarCombo(cboProduto, 'select id, nome from produtos order by nome');
  CarregarCombo(cboMotivo, 'select id, nome from motivos order by id');
  edtPedido.Text := ''; edtQtd.Text := '1';
  PreencherGrade(grd, SQLDevolucoes);
end;

procedure TFrmDevolucoes.btnDevolverClick(Sender: TObject);
begin
  Devolver(StrToIntDef(edtPedido.Text, 0), IdDoCombo(cboProduto), IdDoCombo(cboMotivo), StrToFloatDef(edtQtd.Text, 0));
  FormShow(nil);
end;

procedure TFrmDevolucoes.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmDevolucoes.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
