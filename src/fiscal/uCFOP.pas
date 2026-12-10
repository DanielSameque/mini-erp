unit uCFOP;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

// REGRA: UF de onde a empresa emite as notas = UF da cidade da loja matriz (a de menor id); sem loja, gera erro.
function UFEmpresa: string;
function CFOPVenda(const UFOrigem, UFDestino: string): string;

implementation

uses
  uConexao;

function UFEmpresa: string;
begin
  Result := ValorP('select c.uf from lojas l join cidades c on c.id = l.cidade_id order by l.id limit 1', []);
  if Result = '' then
    raise Exception.Create('Cadastre a loja matriz com a cidade: a UF de origem da nota vem dela.');
end;

function CFOPVenda(const UFOrigem, UFDestino: string): string;
begin
  if SameText(UFOrigem, UFDestino) then
    Result := '5102'
  else
    Result := '6102';
end;

end.
