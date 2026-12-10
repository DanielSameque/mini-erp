unit uTexto;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function FormatarCNPJ(const CNPJ: string): string;
function FormatarCEP(const CEP: string): string;

implementation

// REGRA: com exatamente 14 digitos devolve 00.000.000/0000-00; qualquer outra entrada volta sem alteracao.
function FormatarCNPJ(const CNPJ: string): string;
var
  I: Integer;
begin
  Result := CNPJ;
  if Length(CNPJ) <> 14 then
    Exit;
  for I := 1 to Length(CNPJ) do
    if not (CNPJ[I] in ['0'..'9']) then
      Exit;
  Result := Copy(CNPJ, 1, 2) + '.' + Copy(CNPJ, 3, 3) + '.' + Copy(CNPJ, 6, 3) + '/' +
    Copy(CNPJ, 9, 4) + '-' + Copy(CNPJ, 13, 2);
end;

// REGRA: com exatamente 8 digitos devolve 00000-000; qualquer outra entrada volta sem alteracao.
function FormatarCEP(const CEP: string): string;
var
  I: Integer;
begin
  Result := CEP;
  if Length(CEP) <> 8 then
    Exit;
  for I := 1 to Length(CEP) do
    if not (CEP[I] in ['0'..'9']) then
      Exit;
  Result := Copy(CEP, 1, 5) + '-' + Copy(CEP, 6, 3);
end;

end.
