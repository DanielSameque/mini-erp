unit uRelVendas;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB;

procedure RelatorioVendas(Saida: TStrings);

implementation

uses
  uConexao, uFuncoes, uComissao, uCalculoPedidoBanco;

// REGRA: soma qtd x preco dos itens gravados do pedido (0 se nao houver itens).
function SubtotalItens(PedidoId: Integer): Double;
var qi: TSQLQuery;
begin
  Result := 0;
  qi := ConsultarP('select qtd, preco from itens where pedido_id=:pedido', [PedidoId]);
  try
    while not qi.EOF do
    begin
      Result := Result + qi.Fields[0].AsFloat * qi.Fields[1].AsFloat;
      qi.Next;
    end;
  finally
    qi.Free;
  end;
end;

procedure RelatorioVendas(Saida: TStrings);
var q: TSQLQuery; sub, total, geral: Double;
begin
  Saida.Add('RELATORIO DE VENDAS');
  Saida.Add('Pedido | Cliente | Gravado | Recalculado');
  geral := 0;
  q := Consultar('select id, cliente_id, total from pedidos order by id desc');
  while not q.EOF do
  begin
    sub := SubtotalItens(q.Fields[0].AsInteger);
    total := CalcularTotaisCliente(q.Fields[1].AsInteger, sub).Total;   // regra oficial (uCalculoPedido)
    geral := geral + total;
    Saida.Add(q.Fields[0].AsString + ' | ' + NomeCliente(q.Fields[1].AsInteger) + ' | ' +
      Formata1(q.Fields[2].AsFloat) + ' | ' + Formata1(total));
    q.Next;
  end;
  q.Free;
  Saida.Add('TOTAL GERAL: ' + Formata1(geral));
  Saida.Add('Comissao de dezembro: ' + Formata1(ComissaoVendedor('2026-12')));
end;

end.
