unit uVendaCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function DescontoCaixa(const Forma: string; Subtotal: Double): Double;

implementation

// o caixa tem a sua própria regra de desconto
function DescontoCaixa(const Forma: string; Subtotal: Double): Double;
begin
  Result := 0;
  if (Forma = 'Pix') or (Forma = 'Dinheiro') then
    Result := Round(Subtotal * 5) / 100;
  if Subtotal > 800 then
    Result := Result + 10;
end;

end.
