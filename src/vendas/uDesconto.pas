unit uDesconto;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function PercentualDesconto(const TipoCliente: string; Subtotal: Double): Double;

implementation

// regra "oficial" de desconto. Poucos lugares usam.
function PercentualDesconto(const TipoCliente: string; Subtotal: Double): Double;
begin
  Result := 0;
  if TipoCliente = 'A' then
    Result := 0.10
  else if TipoCliente = 'B' then
    Result := 0.05;
  if Subtotal > 1000 then
    Result := Result + 0.03;
end;

end.
