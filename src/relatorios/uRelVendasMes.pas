unit uRelVendasMes;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelVendasMes: string;

implementation

// Vendas por mês
function SQLRelVendasMes: string;
begin
  Result := 'select substr(data,1,7) as "Mes", count(*) as "Pedidos", sum(total) as "Total", round(avg(' +
    'total),2) as "Ticket medio" from pedidos where status<>''CANCELADO'' group by 1 order by 1 d' +
    'esc';
end;

end.
