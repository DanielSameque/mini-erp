unit uPainel;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function VendasDoMes(const Mes: string): Double;
function TotalAReceber: Double;
function TotalAPagar: Double;
function ProdutosAbaixoDoMinimo: Integer;
function SQLUltimosPedidos: string;

implementation

uses
  uConexao;

function Numero(const SQL: string): Double;
var
  q: TSQLQuery;
begin
  q := Consultar(SQL);
  try
    Result := q.Fields[0].AsFloat;
  finally
    q.Free;
  end;
end;

function VendasDoMes(const Mes: string): Double;
begin
  Result := Numero('select coalesce(sum(total),0) from pedidos where data like ' + QuotedStr(Mes + '%'));
end;

function TotalAReceber: Double;
begin
  Result := Numero('select coalesce(sum(valor),0) from receber where pago=0');
end;

function TotalAPagar: Double;
begin
  Result := Numero('select coalesce(sum(valor),0) from pagar where pago=0');
end;

function ProdutosAbaixoDoMinimo: Integer;
begin
  Result := Round(Numero('select count(*) from produtos where estoque < minimo'));
end;

function SQLUltimosPedidos: string;
begin
  Result := 'select p.id as "Pedido", c.nome as "Cliente", p.data as "Data", p.total as "Total" ' +
    'from pedidos p join clientes c on c.id=p.cliente_id order by p.id desc limit 8';
end;

end.
