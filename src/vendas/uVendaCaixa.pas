unit uVendaCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils, uCalculoPedido;

const
  CONSUMIDOR_FINAL = 6;   // cliente usado pelo caixa quando a venda nao identifica o comprador

// REGRA: o caixa cobra o total oficial do pedido (uCalculoPedido) para o cliente da venda.
function TotaisCaixa(ClienteId: Integer; Subtotal: Double): TTotaisPedido;
// REGRA: venda no caixa para cliente identificado respeita o limite de credito (como o pedido); consumidor final nao.
function LimiteImpedeVenda(ClienteId: Integer; Total: Double): Boolean;

implementation

uses
  uFuncoes, uCalculoPedidoBanco;

function TotaisCaixa(ClienteId: Integer; Subtotal: Double): TTotaisPedido;
begin
  Result := CalcularTotaisCliente(ClienteId, Subtotal);
end;

function LimiteImpedeVenda(ClienteId: Integer; Total: Double): Boolean;
begin
  Result := (ClienteId <> CONSUMIDOR_FINAL) and (LimiteDisponivel(ClienteId) < Total);
end;

end.
