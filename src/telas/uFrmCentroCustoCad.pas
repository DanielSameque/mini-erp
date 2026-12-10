unit uFrmCentroCustoCad;

{$mode delphi}{$H+}

interface

uses
  uCadNomeBase;

type
  // componentes e eventos (ligados no .lfm) vem de TFrmCadNome
  TFrmCentroCustoCad = class(TFrmCadNome)
  protected
    // REGRA: o cadastro le e grava a tabela centros_custo.
    function Tabela: string; override;
    // REGRA: grava pelo dominio (uCentroCusto); False quando o nome nao foi preenchido.
    function Salvar: Boolean; override;
  end;

var
  FrmCentroCustoCad: TFrmCentroCustoCad;

implementation

uses
  uCentroCusto;

{$R *.lfm}

function TFrmCentroCustoCad.Tabela: string;
begin
  Result := 'centros_custo';
end;

function TFrmCentroCustoCad.Salvar: Boolean;
begin
  Result := SalvarCentroCusto(FId, edt_nome.Text);
end;

end.
