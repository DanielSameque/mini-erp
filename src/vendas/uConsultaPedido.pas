unit uConsultaPedido;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLPedidos(const Filtro: string): string;
function SQLItensPedido(Id: Integer): string;
// REGRA: cancela o pedido, devolve os itens ao estoque e remove o titulo a receber em aberto; pedido inexistente ou ja cancelado gera erro.
procedure CancelarPedido(Id: Integer);

implementation

uses
  SQLDB, uConexao, uFormatacao;

function SQLPedidos(const Filtro: string): string;
begin
  Result := 'select p.id as "Cod", c.nome as "Cliente", p.data as "Data", p.total as "Total", p.status as "Status" ' +
    'from pedidos p join clientes c on c.id=p.cliente_id where c.nome like ' + QuotedStr('%' + Filtro + '%') +
    ' order by p.id desc';
end;

function SQLItensPedido(Id: Integer): string;
begin
  Result := 'select p.nome as "Produto", i.qtd as "Qtd", i.preco as "Preco", i.qtd * i.preco as "Valor" ' +
    'from itens i join produtos p on p.id=i.produto_id where i.pedido_id=' + IntToStr(Id);
end;

// REGRA: devolve ao estoque a qtd de cada item do pedido ainda nao devolvida e registra o movimento de entrada (tipo E).
procedure EstornarEstoque(PedidoId: Integer);
var q: TSQLQuery; prods: array of Integer; qtds: array of Double; i: Integer;
begin
  q := ConsultarP('select i.produto_id, i.qtd - coalesce((select sum(d.qtd) from devolucoes d ' +
    'where d.pedido_id=i.pedido_id and d.produto_id=i.produto_id), 0) from itens i where i.pedido_id=:pedido', [PedidoId]);
  try
    while not q.EOF do
    begin
      SetLength(prods, Length(prods) + 1);
      SetLength(qtds, Length(qtds) + 1);
      prods[High(prods)] := q.Fields[0].AsInteger;
      qtds[High(qtds)] := q.Fields[1].AsFloat;
      q.Next;
    end;
  finally
    q.Free;
  end;
  for i := 0 to High(prods) do
    if qtds[i] > 0 then
    begin
      ExecutarP('update produtos set estoque = estoque + :qtd where id=:id', [qtds[i], prods[i]]);
      ExecutarP('insert into movimentos(produto_id,data,qtd,tipo) values(:produto,:data,:qtd,''E'')',
        [prods[i], DataSQL(Date), qtds[i]]);
    end;
end;

procedure CancelarPedido(Id: Integer);
var status: string;
begin
  if ValorP('select count(*) from pedidos where id=:id', [Id]) = '0' then
    raise Exception.CreateFmt('Pedido %d nao encontrado.', [Id]);
  status := ValorP('select status from pedidos where id=:id', [Id]);
  if SameText(status, 'CANCELADO') then
    raise Exception.CreateFmt('Pedido %d ja esta cancelado.', [Id]);
  // status primeiro: se um passo seguinte falhar, uma nova tentativa e recusada e nao estorna em dobro
  ExecutarP('update pedidos set status=''CANCELADO'' where id=:id', [Id]);
  ExecutarP('delete from receber where pedido_id=:pedido and coalesce(pago,0)=0', [Id]);
  EstornarEstoque(Id);
end;

end.
