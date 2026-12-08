unit uRelCategoria;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelCategoria: string;

implementation

// Vendas por categoria
function SQLRelCategoria: string;
begin
  Result := 'select c.nome as "Nome", sum(i.qtd) as "Qtd", sum(i.qtd*i.preco) as "Total" from itens i j' +
    'oin produtos p on p.id=i.produto_id join categorias c on c.id=p.categoria_id group by c.id' +
    ' order by 3 desc';
end;

end.
