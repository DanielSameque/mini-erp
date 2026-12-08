unit uRelMaisVendidos;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelMaisVendidos: string;

implementation

// Curva ABC de produtos
function SQLRelMaisVendidos: string;
begin
  Result := 'select Produto as "Produto", Receita as "Receita", round(Acumulado,1) as "Acumulado %", ca' +
    'se when Acumulado<=80 then ''A'' when Acumulado<=95 then ''B'' else ''C'' end as "Classe" from (' +
    'select Produto, Receita, 100.0*sum(Receita) over (order by Receita desc)/sum(Receita) over' +
    ' () as Acumulado from (select p.nome as Produto, sum(i.qtd*i.preco) as Receita from itens ' +
    'i join produtos p on p.id=i.produto_id group by p.nome)) order by Receita desc';
end;

end.
