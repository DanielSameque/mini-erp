unit uExportaCSV;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB;

procedure ExportarCSV(const SQL, Arquivo: string);

implementation

uses
  uConexao, uConfig, uLog;

// REGRA: acrescenta em Linhas uma linha por registro da consulta, com os campos separados por ';'.
procedure LerLinhasCSV(const SQL: string; Linhas: TStrings);
var q: TSQLQuery; i: Integer; s: string;
begin
  q := Consultar(SQL);
  try
    while not q.EOF do
    begin
      s := '';
      for i := 0 to q.FieldCount - 1 do
        s := s + q.Fields[i].AsString + ';';
      Linhas.Add(s);
      q.Next;
    end;
  finally
    q.Free;
  end;
end;

procedure ExportarCSV(const SQL, Arquivo: string);
var sl: TStringList;
begin
  sl := TStringList.Create;
  try
    LerLinhasCSV(SQL, sl);
    try
      sl.SaveToFile(PastaDados + Arquivo);
    except
      on E: Exception do
      begin
        Registrar('ExportarCSV ' + Arquivo + ' falhou: ' + E.Message);
        raise;
      end;
    end;
  finally
    sl.Free;
  end;
end;

end.
