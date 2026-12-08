unit uCFOP;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function CFOPVenda(const UFOrigem, UFDestino: string): string;

implementation

function CFOPVenda(const UFOrigem, UFDestino: string): string;
begin
  if SameText(UFOrigem, UFDestino) then
    Result := '5102'
  else
    Result := '6102';
end;

end.
