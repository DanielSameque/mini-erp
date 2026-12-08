unit uContasReceber;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

procedure GerarTitulo(PedidoId: Integer; Valor: Double);
procedure BaixarTitulo(Id: Integer);
function SQLReceber: string;

implementation

uses
  uConexao, uFormatacao;

procedure GerarTitulo(PedidoId: Integer; Valor: Double);
begin
  // vencimento em 30 dias (mês comercial)
  try
    Executar('insert into receber(pedido_id,vencimento,valor,pago) values(' + IntToStr(PedidoId) + ',''' +
      DataSQL(Date + 30) + ''',' + NumeroSQL(Valor) + ',0)');
  except
  end;
end;

procedure BaixarTitulo(Id: Integer);
begin
  Executar('update receber set pago=1 where id=' + IntToStr(Id));
end;

function SQLReceber: string;
begin
  Result := 'select r.id as "Cod", c.nome as "Cliente", r.vencimento as "Vencimento", r.valor as "Valor", case r.pago when 1 then ''Sim'' else ''Nao'' end as "Pago" from receber r ' +
    'join pedidos p on p.id=r.pedido_id join clientes c on c.id=p.cliente_id order by r.vencimento';
end;

end.
