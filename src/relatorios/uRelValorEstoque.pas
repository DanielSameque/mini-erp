unit uRelValorEstoque;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelValorEstoque: string;

implementation

// Valor do estoque
function SQLRelValorEstoque: string;
begin
  Result := 'select nome as "Produto", estoque as "Estoque", estoque*custo as "Custo", estoque*preco as' +
    ' "Valor" from produtos order by 4 desc';
end;

end.
