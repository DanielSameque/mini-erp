unit uImpostos;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

// cálculo usado pela nota fiscal
function CalculaNota(PedidoId: Integer; var ICMS: Double): Double;

implementation

uses
  uCalculoPedido, uCalculoPedidoBanco;

function CalculaNota(PedidoId: Integer; var ICMS: Double): Double;
var tot: TTotaisPedido;
begin
  tot := TotaisDoPedido(PedidoId);   // regra oficial do pedido (uCalculoPedido)
  ICMS := tot.Imposto;
  Result := tot.Total;
end;

end.
