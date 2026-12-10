unit uFrmMarcaCad;

{$mode delphi}{$H+}

interface

uses
  uCadNomeBase;

type
  // componentes e eventos (ligados no .lfm) vem de TFrmCadNome
  TFrmMarcaCad = class(TFrmCadNome)
  protected
    // REGRA: o cadastro le e grava a tabela marcas.
    function Tabela: string; override;
    // REGRA: grava pelo dominio (uMarca); False quando o nome nao foi preenchido.
    function Salvar: Boolean; override;
  end;

var
  FrmMarcaCad: TFrmMarcaCad;

implementation

uses
  uMarca;

{$R *.lfm}

function TFrmMarcaCad.Tabela: string;
begin
  Result := 'marcas';
end;

function TFrmMarcaCad.Salvar: Boolean;
begin
  Result := SalvarMarca(FId, edt_nome.Text);
end;

end.
