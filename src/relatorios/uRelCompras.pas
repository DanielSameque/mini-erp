unit uRelCompras;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelCompras: string;

implementation

// Compras por fornecedor
function SQLRelCompras: string;
begin
  Result := 'select f.nome as "Fornecedor", count(c.id) as "Compras", sum(c.qtd*c.custo) as "Total" fro' +
    'm fornecedores f left join compras c on c.fornecedor_id=f.id group by f.id order by 3 desc';
end;

end.
