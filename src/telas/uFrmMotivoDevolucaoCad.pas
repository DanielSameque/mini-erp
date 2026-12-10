unit uFrmMotivoDevolucaoCad;

{$mode delphi}{$H+}

interface

uses
  uCadNomeBase;

type
  // componentes e eventos (ligados no .lfm) vem de TFrmCadNome
  TFrmMotivoDevolucaoCad = class(TFrmCadNome)
  protected
    // REGRA: o cadastro le e grava a tabela motivos.
    function Tabela: string; override;
    // REGRA: grava pelo dominio (uMotivoDevolucao); False quando o nome nao foi preenchido.
    function Salvar: Boolean; override;
  end;

var
  FrmMotivoDevolucaoCad: TFrmMotivoDevolucaoCad;

implementation

uses
  uMotivoDevolucao;

{$R *.lfm}

function TFrmMotivoDevolucaoCad.Tabela: string;
begin
  Result := 'motivos';
end;

function TFrmMotivoDevolucaoCad.Salvar: Boolean;
begin
  Result := SalvarMotivoDevolucao(FId, edt_nome.Text);
end;

end.
