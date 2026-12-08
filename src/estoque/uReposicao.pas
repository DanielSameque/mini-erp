unit uReposicao;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRepor: string;

implementation

function SQLRepor: string;
begin
  Result := 'select nome, estoque, minimo, (minimo * 2 - estoque) as comprar from produtos where estoque < minimo';
end;

end.
