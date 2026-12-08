unit uRelPagamento;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelPagamento: string;

implementation

// Vendas por forma de pagamento
function SQLRelPagamento: string;
begin
  Result := 'select f.nome as "Nome", count(p.id) as "Pedidos", sum(p.total) as "Total", round(sum(p.to' +
    'tal)*f.taxa/100,2) as "Taxa paga" from pedidos p join formas_pagamento f on f.id=p.forma_i' +
    'd group by f.id order by 3 desc';
end;

end.
