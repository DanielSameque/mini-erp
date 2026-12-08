unit uRelEstoque;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB;

procedure RelatorioEstoque(Saida: TStrings);

implementation

uses
  uConexao, uReposicao;

procedure RelatorioEstoque(Saida: TStrings);
var
  q: TSQLQuery;
  i: Integer;
  Linha: string;
begin
  Saida.Add('REPOSICAO DE ESTOQUE');
  q := Consultar(SQLRepor);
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
