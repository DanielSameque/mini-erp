unit uRelLista;

{$mode delphi}{$H+}

// Relatorio texto simples: titulo e uma linha por registro, campos separados por " | ".

interface

uses
  SysUtils, Classes, SQLDB;

// REGRA: escreve o titulo e cada registro da consulta como "campo | campo | ", na ordem da consulta.
procedure ListarConsulta(Saida: TStrings; const Titulo, SQL: string);

implementation

uses
  uConexao;

// REGRA: escreve o titulo e cada registro da consulta como "campo | campo | ", na ordem da consulta.
procedure ListarConsulta(Saida: TStrings; const Titulo, SQL: string);
var
  q: TSQLQuery;
  i: Integer;
  Linha: string;
begin
  Saida.Add(Titulo);
  q := Consultar(SQL);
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
