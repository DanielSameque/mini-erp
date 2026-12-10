unit uOrcamento;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function TotalOrcamento(ClienteId: Integer; Subtotal: Double): Double;

implementation

uses
  uCalculoPedidoBanco;

// REGRA: o orcamento usa o mesmo total oficial do pedido (frete sobre o valor liquido).
function TotalOrcamento(ClienteId: Integer; Subtotal: Double): Double;
begin
  Result := CalcularTotaisCliente(ClienteId, Subtotal).Total;
end;

end.
