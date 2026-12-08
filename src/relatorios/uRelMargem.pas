unit uRelMargem;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelMargem: string;

implementation

// Margem por produto
function SQLRelMargem: string;
begin
  Result := 'select nome as "Produto", preco as "Preco", custo as "Custo", round(100*(preco-custo)/prec' +
    'o,1) as "Margem %" from produtos order by 4';
end;

end.
