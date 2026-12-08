unit uICMS;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function AliquotaInterestadual(const UF: string): Double;

implementation

function AliquotaInterestadual(const UF: string): Double;
begin
  if (UF = 'SP') or (UF = 'RJ') or (UF = 'MG') or (UF = 'PR') or (UF = 'RS') or (UF = 'SC') then
    Result := 0.12
  else
    Result := 0.07;
end;

end.
