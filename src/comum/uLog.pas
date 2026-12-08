unit uLog;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

procedure Registrar(const Mensagem: string);

implementation

uses
  uConfig;

procedure Registrar(const Mensagem: string);
var
  Arquivo: TextFile;
  Nome: string;
begin
  Nome := PastaDados + 'erp.log';
  AssignFile(Arquivo, Nome);
  if FileExists(Nome) then
    Append(Arquivo)
  else
    Rewrite(Arquivo);
  try
    WriteLn(Arquivo, FormatDateTime('yyyy-mm-dd hh:nn:ss', Now), ' ', Mensagem);
  finally
    CloseFile(Arquivo);
  end;
end;

end.
