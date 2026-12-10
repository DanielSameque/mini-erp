unit uRelEstoque;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes;

procedure RelatorioEstoque(Saida: TStrings);

implementation

uses
  uRelLista, uReposicao;

procedure RelatorioEstoque(Saida: TStrings);
begin
  ListarConsulta(Saida, 'REPOSICAO DE ESTOQUE', SQLRepor);
end;

end.
