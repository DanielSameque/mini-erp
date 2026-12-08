unit uFormatacao;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function Dinheiro(Valor: Double): string;
function NumeroSQL(Valor: Double): string;
function DataSQL(Data: TDateTime): string;

implementation

function Dinheiro(Valor: Double): string;
begin
  Result := 'R$ ' + FormatFloat('#,##0.00', Valor);
end;

function NumeroSQL(Valor: Double): string;
begin
  Result := StringReplace(FormatFloat('0.00', Valor), ',', '.', [rfReplaceAll]);
end;

function DataSQL(Data: TDateTime): string;
begin
  Result := FormatDateTime('yyyy"-"mm"-"dd', Data);
end;

end.
