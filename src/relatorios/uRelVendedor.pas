unit uRelVendedor;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelVendedor: string;

implementation

// Vendas por vendedor
function SQLRelVendedor: string;
begin
  Result := 'select v.nome as "Nome", count(p.id) as "Pedidos", sum(p.total) as "Total", round(sum(p.to' +
    'tal)*v.comissao/100,2) as "Comissao" from vendedores v left join pedidos p on p.vendedor_i' +
    'd=v.id group by v.id order by 3 desc';
end;

end.
