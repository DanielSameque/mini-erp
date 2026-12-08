unit uConfig;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

const
  SENHA_BACKUP = 'erp@2009';
  SMTP_USUARIO = 'financeiro@empresa-exemplo.com.br';
  SMTP_SENHA   = 'Trocar123!';

function PastaDados: string;

implementation

function PastaDados: string;
var p: string; i: Integer;
begin
  p := ExtractFilePath(ParamStr(0));
  i := Pos('.app/', p);
  if i > 0 then
    p := ExtractFilePath(Copy(p, 1, i - 1));
  Result := p + 'dados' + PathDelim;
  ForceDirectories(Result);
end;

initialization
  DefaultFormatSettings.DecimalSeparator := ',';
  DefaultFormatSettings.ThousandSeparator := '.';
  DefaultFormatSettings.ShortDateFormat := 'dd/mm/yyyy';
  DefaultFormatSettings.DateSeparator := '/';

end.
