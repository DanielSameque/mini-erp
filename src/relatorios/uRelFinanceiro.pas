unit uRelFinanceiro;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB;

procedure RelatorioFinanceiro(Saida: TStrings);

implementation

uses
  uConexao, uContasReceber, uCaixa, uFormatacao;

procedure RelatorioFinanceiro(Saida: TStrings);
var
  q: TSQLQuery;
  i: Integer;
  Linha: string;
begin
  Saida.Add('CONTAS A RECEBER');
  q := Consultar(SQLReceber);
  try
    while not q.EOF do
    begin
      Linha := '';
      for i := 0 to q.FieldCount - 1 do
        Linha := Linha + q.Fields[i].AsString + ' | ';
      Saida.Add(Linha);
      q.Next;
    end;
    Saida.Add('Saldo previsto: ' + Dinheiro(SaldoPrevisto));
  finally
    q.Free;
  end;
end;

end.
