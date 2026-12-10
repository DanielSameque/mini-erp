unit uSessao;

{$mode delphi}{$H+}

// Sessao do usuario conectado (antes era a global gUsuario de uGlobais).

interface

// REGRA: devolve o nome do usuario conectado ('ADMIN' enquanto ninguem trocar).
function UsuarioLogado: string;
// REGRA: troca o usuario conectado; nome vazio e recusado.
procedure DefinirUsuario(const Nome: string);

implementation

uses
  SysUtils;

var
  FUsuario: string = 'ADMIN';

function UsuarioLogado: string;
begin
  Result := FUsuario;
end;

procedure DefinirUsuario(const Nome: string);
begin
  if Trim(Nome) = '' then
    raise Exception.Create('Usuario vazio.');
  FUsuario := Nome;
end;

end.
