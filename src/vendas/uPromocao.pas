unit uPromocao;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function PrecoPromocional(ProdutoId: Integer; Preco: Double; Data: TDateTime): Double;

implementation

function PrecoPromocional(ProdutoId: Integer; Preco: Double; Data: TDateTime): Double;
var d, m, a: Word;
begin
  DecodeDate(Data, a, m, d);
  Result := Preco;
  if (m = 11) and (d >= 25) then
    if ProdutoId = 3 then Result := Preco * 0.9
    else if ProdutoId = 4 then Result := Preco - 20;
end;

end.
