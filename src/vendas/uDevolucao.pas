unit uDevolucao;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

// REGRA: registra a devolucao e devolve a qtd ao estoque so se o produto foi vendido no pedido e 0 < qtd <= saldo nao devolvido; senao gera erro.
procedure Devolver(PedidoId, ProdutoId, MotivoId: Integer; Qtd: Double);
function SQLDevolucoes: string;

implementation

uses
  SQLDB, uConexao, uFormatacao;

// REGRA: soma de qtd das linhas da tabela (itens ou devolucoes) do produto no pedido; 0 se nao houver nenhuma.
function QtdNoPedido(const SQL: string; PedidoId, ProdutoId: Integer): Double;
var q: TSQLQuery;
begin
  q := ConsultarP(SQL, [PedidoId, ProdutoId]);
  try
    if q.EOF then Result := 0 else Result := q.Fields[0].AsFloat;
  finally
    q.Free;
  end;
end;

// REGRA: recusa (com erro) devolucao de produto fora do pedido, qtd <= 0 ou qtd acima do vendido menos o ja devolvido.
procedure ValidarDevolucao(PedidoId, ProdutoId: Integer; Qtd: Double);
var vendida, devolvida: Double;
begin
  vendida := QtdNoPedido('select sum(qtd) from itens where pedido_id=:pedido and produto_id=:produto', PedidoId, ProdutoId);
  if vendida <= 0 then
    raise Exception.CreateFmt('Devolucao recusada: o produto %d nao foi vendido no pedido %d.', [ProdutoId, PedidoId]);
  if Qtd <= 0 then
    raise Exception.Create('Devolucao recusada: a quantidade deve ser maior que zero.');
  devolvida := QtdNoPedido('select sum(qtd) from devolucoes where pedido_id=:pedido and produto_id=:produto', PedidoId, ProdutoId);
  if Qtd > vendida - devolvida + 0.000001 then
    raise Exception.CreateFmt('Devolucao recusada: quantidade maior que a vendida (ainda pode devolver %s).',
      [FormatFloat('0.##', vendida - devolvida)]);
end;

procedure Devolver(PedidoId, ProdutoId, MotivoId: Integer; Qtd: Double);
begin
  ValidarDevolucao(PedidoId, ProdutoId, Qtd);
  Executar('insert into devolucoes(pedido_id,produto_id,motivo_id,data,qtd) values(' + IntToStr(PedidoId) + ',' +
    IntToStr(ProdutoId) + ',' + IntToStr(MotivoId) + ',''' + DataSQL(Date) + ''',' + NumeroSQL(Qtd) + ')');
  Executar('update produtos set estoque = estoque + ' + NumeroSQL(Qtd) + ' where id=' + IntToStr(ProdutoId));
end;

function SQLDevolucoes: string;
begin
  Result := 'select d.id as "Cod", d.data as "Data", d.pedido_id as "Pedido", p.nome as "Produto", d.qtd as "Qtd", m.nome as "Motivo" ' +
    'from devolucoes d join produtos p on p.id=d.produto_id left join motivos m on m.id=d.motivo_id order by d.id desc';
end;

end.
