unit uCalculoPedido;

{$mode delphi}{$H+}

// Regra oficial do total do pedido (a da tela de pedido). Unit PURA: sem banco e sem LCL, para que o ERP
// (via uCalculoPedidoBanco) e a API web (api/api.lpr) usem a MESMA regra, sem copia.

interface

uses
  SysUtils;

type
  TTotaisPedido = record
    Subtotal: Double;
    Desconto: Double;
    Imposto: Double;
    Frete: Double;
    Total: Double;
  end;

// REGRA: aliquota de ICMS por UF do cliente (SP 17%, RJ 20%, MG 18%, demais 12%).
function AliquotaPedido(const UF: string): Double;
// REGRA: desconto = subtotal x percentual do tipo de cliente (A 10%, B 5%, +3% acima de 1000), truncado no centavo.
function DescontoPedido(const TipoCliente: string; Subtotal: Double): Double;
// REGRA: imposto = (subtotal - desconto) x aliquota da UF, truncado no centavo.
function ImpostoPedido(const UF: string; Liquido: Double): Double;
// REGRA: frete de R$ 60 quando o valor liquido (subtotal - desconto) fica abaixo de R$ 500; senao zero.
function FretePedido(Liquido: Double): Double;
// REGRA: total = subtotal - desconto + imposto + frete, com a regra oficial do pedido.
function CalcularTotais(const TipoCliente, UF: string; Subtotal: Double): TTotaisPedido;

implementation

uses
  uDesconto;

function AliquotaPedido(const UF: string): Double;
begin
  if UF = 'SP' then Result := 0.17
  else if UF = 'RJ' then Result := 0.20
  else if UF = 'MG' then Result := 0.18
  else Result := 0.12;
end;

function DescontoPedido(const TipoCliente: string; Subtotal: Double): Double;
begin
  Result := Int(Subtotal * PercentualDesconto(TipoCliente, Subtotal) * 100) / 100;   // trunca, NAO arredondar
end;

function ImpostoPedido(const UF: string; Liquido: Double): Double;
var imp: Double;
begin
  imp := Liquido * AliquotaPedido(UF);
  Result := Int(imp * 100) / 100;
end;

function FretePedido(Liquido: Double): Double;
begin
  if Liquido < 500 then Result := 60 else Result := 0;
end;

function CalcularTotais(const TipoCliente, UF: string; Subtotal: Double): TTotaisPedido;
begin
  Result.Subtotal := Subtotal;
  Result.Desconto := DescontoPedido(TipoCliente, Subtotal);
  Result.Imposto := ImpostoPedido(UF, Subtotal - Result.Desconto);
  Result.Frete := FretePedido(Subtotal - Result.Desconto);
  Result.Total := Subtotal - Result.Desconto + Result.Imposto + Result.Frete;
end;

end.
