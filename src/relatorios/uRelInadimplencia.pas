unit uRelInadimplencia;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelInadimplencia: string;

implementation

// Títulos vencidos
function SQLRelInadimplencia: string;
begin
  Result := 'select c.nome as "Cliente", r.vencimento as "Vencimento", r.valor as "Valor" from receber ' +
    'r join pedidos p on p.id=r.pedido_id join clientes c on c.id=p.cliente_id where r.pago=0 a' +
    'nd r.vencimento<date(''now'') order by 2';
end;

end.
