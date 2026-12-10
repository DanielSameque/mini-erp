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
  // pedido cancelado nao gera comissao
  q := ConsultarP('select total from pedidos where data like :mes and coalesce(status,'''')<>''CANCELADO''', [Mes + '%']);
  try
    while not q.EOF do
    begin
      if q.Fields[0].AsFloat > 1500 then
        Result := Result + q.Fields[0].AsFloat * 0.03
      else
        Result := Result + q.Fields[0].AsFloat * 0.02;
      q.Next;
    end;
  finally
    q.Free;
  end;
end;

end.
