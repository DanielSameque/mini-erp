unit uCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function SaldoPrevisto: Double;

implementation

uses
  uConexao;

function SaldoPrevisto: Double;
var q: TSQLQuery;
begin
  q := Consultar('select (select coalesce(sum(valor),0) from receber where pago=0) - ' +
    '(select coalesce(sum(valor),0) from pagar where pago=0)');
  try
    Result := q.Fields[0].AsFloat;
  finally
    q.Free;
  end;
end;

end.
