unit uJuros;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function ValorComJuros(Valor: Double; Vencimento, Hoje: TDateTime): Double;

implementation

const
  MULTA = 0.02;
  JUROS_DIA = 0.00033;

function ValorComJuros(Valor: Double; Vencimento, Hoje: TDateTime): Double;
var
  Atraso: Integer;
begin
  Atraso := Trunc(Hoje - Vencimento);
  if Atraso <= 0 then
    Exit(Valor);
  Result := Valor * (1 + MULTA + JUROS_DIA * Atraso);
end;

end.
