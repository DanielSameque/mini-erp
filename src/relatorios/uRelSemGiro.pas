unit uRelSemGiro;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelSemGiro: string;

implementation

// Produtos sem giro
function SQLRelSemGiro: string;
begin
  Result := 'select p.nome as "Produto", p.estoque as "Estoque", p.estoque*p.custo as "Valor" from prod' +
    'utos p where not exists (select 1 from itens i join pedidos d on d.id=i.pedido_id where i.' +
    'produto_id=p.id and d.data>=''2026-11-01'') order by 3 desc';
end;

end.
