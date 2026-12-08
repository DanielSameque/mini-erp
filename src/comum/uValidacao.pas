unit uValidacao;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SoDigitos(const Texto: string): string;
function DocumentoPreenchido(const Documento: string): Boolean;
function UFValida(const UF: string): Boolean;

implementation

function SoDigitos(const Texto: string): string;
var
  C: Char;
begin
  Result := '';
  for C in Texto do
    if C in ['0'..'9'] then
      Result := Result + C;
end;

function DocumentoPreenchido(const Documento: string): Boolean;
begin
  Result := Length(SoDigitos(Documento)) in [11, 14];
end;

function UFValida(const UF: string): Boolean;
const
  LISTA = 'AC AL AM AP BA CE DF ES GO MA MG MS MT PA PB PE PI PR RJ RN RO RR RS SC SE SP TO';
begin
  Result := (Length(UF) = 2) and (Pos(UpperCase(UF), LISTA) > 0);
end;

end.
