unit uDevolucao;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

procedure Devolver(PedidoId, ProdutoId, MotivoId: Integer; Qtd: Double);
function SQLDevolucoes: string;

implementation

uses
  uGlobais, uConexao, uFormatacao;

procedure Devolver(PedidoId, ProdutoId, MotivoId: Integer; Qtd: Double);
begin
  // não confere se o produto foi vendido nesse pedido
  try
    Executar('insert into devolucoes(pedido_id,produto_id,motivo_id,data,qtd) values(' + IntToStr(PedidoId) + ',' +
      IntToStr(ProdutoId) + ',' + IntToStr(MotivoId) + ',''' + DataSQL(Date) + ''',' + NumeroSQL(Qtd) + ')');
    Executar('update produtos set estoque = estoque + ' + NumeroSQL(Qtd) + ' where id=' + IntToStr(ProdutoId));
    gFlag := True;
  except
  end;
end;

function SQLDevolucoes: string;
begin
  Result := 'select d.id as "Cod", d.data as "Data", d.pedido_id as "Pedido", p.nome as "Produto", d.qtd as "Qtd", m.nome as "Motivo" ' +
    'from devolucoes d join produtos p on p.id=d.produto_id left join motivos m on m.id=d.motivo_id order by d.id desc';
end;

end.
