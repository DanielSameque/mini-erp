unit uContasReceber;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

procedure GerarTitulo(PedidoId: Integer; Valor: Double);
procedure BaixarTitulo(Id: Integer); overload;
// REGRA: baixa o titulo gravando como valor o que foi recebido (ex.: com juros), pois receber nao tem coluna propria.
procedure BaixarTitulo(Id: Integer; ValorRecebido: Double); overload;
function SQLReceber: string;

implementation

uses
  uConexao, uFormatacao, uLog;

procedure GerarTitulo(PedidoId: Integer; Valor: Double);
begin
  // vencimento em 30 dias (mês comercial)
  try
    Executar('insert into receber(pedido_id,vencimento,valor,pago) values(' + IntToStr(PedidoId) + ',''' +
      DataSQL(Date + 30) + ''',' + NumeroSQL(Valor) + ',0)');
  except
    on E: Exception do
    begin
      Registrar('GerarTitulo pedido ' + IntToStr(PedidoId) + ' falhou: ' + E.Message);
      raise;
    end;
  end;
end;

procedure BaixarTitulo(Id: Integer);
begin
  Executar('update receber set pago=1 where id=' + IntToStr(Id));
end;

// REGRA: baixa o titulo gravando como valor o que foi recebido (ex.: com juros), pois receber nao tem coluna propria.
procedure BaixarTitulo(Id: Integer; ValorRecebido: Double);
begin
  ExecutarP('update receber set valor=:valor, pago=1 where id=:id', [ValorRecebido, Id]);
  Registrar('titulo ' + IntToStr(Id) + ' baixado com ' + FormatFloat('0.00', ValorRecebido));
end;

function SQLReceber: string;
begin
  Result := 'select r.id as "Cod", c.nome as "Cliente", r.vencimento as "Vencimento", r.valor as "Valor", case r.pago when 1 then ''Sim'' else ''Nao'' end as "Pago" from receber r ' +
    'join pedidos p on p.id=r.pedido_id join clientes c on c.id=p.cliente_id order by r.vencimento';
end;

end.
