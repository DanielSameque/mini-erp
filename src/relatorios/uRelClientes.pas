unit uRelClientes;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB;

procedure RelatorioClientes(Saida: TStrings);

implementation

uses
  uConexao, uCliente;

procedure RelatorioClientes(Saida: TStrings);
var
  q: TSQLQuery;
  i: Integer;
  Linha: string;
begin
  Saida.Add('CLIENTES');
  q := Consultar(SQLClientes(''));
  try
    while not q.EOF do
    begin
      Linha := '';
      for i := 0 to q.FieldCount - 1 do
        Linha := Linha + q.Fields[i].AsString + ' | ';
      Saida.Add(Linha);
      q.Next;
    end;
  finally
    q.Free;
  end;
end;

end.
