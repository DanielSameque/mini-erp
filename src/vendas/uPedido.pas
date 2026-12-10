unit uPedido;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function GravarPedido(ClienteId: Integer; const Itens: array of Integer; const Qtds: array of Double;
  Subtotal, Desconto, Imposto, Frete, Total: Double): Integer;
// REGRA: esquece o pedido em andamento (gPedidoAtual volta a zero), como o botao Limpar fazia.
procedure LimparPedidoAtual;

implementation

uses
  uGlobais, uConexao, uFormatacao, uFuncoes, uContasReceber;

function GravarPedido(ClienteId: Integer; const Itens: array of Integer; const Qtds: array of Double;
  Subtotal, Desconto, Imposto, Frete, Total: Double): Integer;
var i: Integer;
begin
  gPedidoAtual := ProximoId('pedidos');
  Executar('insert into pedidos(id,cliente_id,data,subtotal,desconto,imposto,frete,total,status) values(' + IntToStr(gPedidoAtual) + ',' + IntToStr(ClienteId) + ',''' +
    DataSQL(Date) + ''',' + NumeroSQL(Subtotal) + ',' + NumeroSQL(Desconto) + ',' + NumeroSQL(Imposto) + ',' +
    NumeroSQL(Frete) + ',' + NumeroSQL(Total) + ',''FECHADO'')');
  for i := 0 to High(Itens) do
  begin
    Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(' + IntToStr(gPedidoAtual) + ',' +
      IntToStr(Itens[i]) + ',' + NumeroSQL(Qtds[i]) + ',' + NumeroSQL(PrecoProduto(Itens[i])) + ')');
    BaixaEstoque(Itens[i], Qtds[i]);
  end;
  GerarTitulo(gPedidoAtual, Total);
  Result := gPedidoAtual;
end;

procedure LimparPedidoAtual;
begin
  gPedidoAtual := 0;
end;

end.
