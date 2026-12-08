unit uOrcamento;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function TotalOrcamento(ClienteId: Integer; Subtotal: Double): Double;

implementation

uses
  uFuncoes;

function TotalOrcamento(ClienteId: Integer; Subtotal: Double): Double;
var d, i: Double;
begin
  d := Processa(1, ClienteId, Subtotal);
  i := Processa(2, ClienteId, Subtotal - d);
  Result := Subtotal - d + i + Processa(3, 0, Subtotal);
end;

end.
