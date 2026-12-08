unit uBoleto;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function LinhaBoleto(TituloId: Integer; Valor: Double): string;

implementation

function LinhaBoleto(TituloId: Integer; Valor: Double): string;
var s: string; i, soma: Integer;
begin
  s := Format('999%.8d%.10d', [TituloId, Round(Valor * 100)]);
  soma := 0;
  for i := 1 to Length(s) do
    soma := soma + Ord(s[i]) - 48;
  Result := s + IntToStr(soma mod 10);
end;

end.
