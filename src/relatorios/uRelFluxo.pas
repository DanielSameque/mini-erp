unit uRelFluxo;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelFluxo: string;

implementation

// Fluxo de caixa previsto
function SQLRelFluxo: string;
begin
  Result := 'select Data as "Data", sum(Entra) as "Entradas", sum(Sai) as "Saidas" from (select vencimento as Data, valor as Entra, 0 as Sai from receber where pago=0 union all select vencimento, 0, valor from pagar where pago=0) group by Data order by Data';
end;

end.
