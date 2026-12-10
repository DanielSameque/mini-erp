unit uCalculoPedidoBanco;

{$mode delphi}{$H+}

// Parte do calculo do pedido que le o banco (cliente cadastrado, pedido gravado). A regra em si mora em
// uCalculoPedido (pura); aqui so se busca tipo, UF e subtotal e se chama CalcularTotais.

interface

uses
  SysUtils, uCalculoPedido;

// REGRA: calcula os totais oficiais para o tipo e a UF cadastrados do cliente.
function CalcularTotaisCliente(ClienteId: Integer; Subtotal: Double): TTotaisPedido;
// REGRA: subtotal de um pedido gravado = soma de qtd x preco dos seus itens; pedido inexistente gera erro.
function SubtotalGravado(PedidoId: Integer): Double;
// REGRA: recalcula os totais oficiais de um pedido gravado a partir dos itens e do cliente dele.
function TotaisDoPedido(PedidoId: Integer): TTotaisPedido;

implementation

uses
  SQLDB, uConexao, uFuncoes;

function CalcularTotaisCliente(ClienteId: Integer; Subtotal: Double): TTotaisPedido;
begin
  Result := CalcularTotais(PegaTipo(ClienteId), PegaUF(ClienteId), Subtotal);
end;

function SubtotalGravado(PedidoId: Integer): Double;
var q: TSQLQuery;
begin
  if Valor('select count(*) from pedidos where id=' + IntToStr(PedidoId)) = '0' then
    raise Exception.Create('Pedido ' + IntToStr(PedidoId) + ' nao encontrado.');
  Result := 0;
  q := Consultar('select qtd, preco from itens where pedido_id=' + IntToStr(PedidoId));
  try
    while not q.EOF do
    begin
      Result := Result + q.Fields[0].AsFloat * q.Fields[1].AsFloat;
      q.Next;
    end;
  finally
    q.Free;
  end;
end;

function TotaisDoPedido(PedidoId: Integer): TTotaisPedido;
var sub: Double;
begin
  sub := SubtotalGravado(PedidoId);
  Result := CalcularTotaisCliente(StrToInt(Valor('select cliente_id from pedidos where id=' + IntToStr(PedidoId))), sub);
end;

end.
