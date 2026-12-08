unit uComissao;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function ComissaoVendedor(const Mes: string): Double;

implementation

uses
  uConexao;

function ComissaoVendedor(const Mes: string): Double;
var q: TSQLQuery;
begin
  Result := 0;
  q := Consultar('select total from pedidos where data like ''' + Mes + '%''');
  while not q.EOF do
  begin
    if q.Fields[0].AsFloat > 1500 then
      Result := Result + q.Fields[0].AsFloat * 0.03
    else
      Result := Result + q.Fields[0].AsFloat * 0.02;
    q.Next;
  end;
  q.Free;
end;

end.
