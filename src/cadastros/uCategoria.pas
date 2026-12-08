unit uCategoria;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function SQLCategoria(const Filtro: string): string;
function SalvarCategoria(Id: Integer; Anome: string; Amargem: string): Boolean;
procedure ExcluirCategoria(Id: Integer);

implementation

uses
  uConexao;

function SQLCategoria(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.margem as "Margem alvo %" from categorias t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarCategoria(Id: Integer; Anome: string; Amargem: string): Boolean;
var
  q: TSQLQuery;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  q := TSQLQuery.Create(nil);
  try
    q.Database := Conexao;
    q.Transaction := Transacao;
    if Id = 0 then
      q.SQL.Text := 'insert into categorias(nome,margem) ' +
        'values(:nome,:margem)'
    else
      q.SQL.Text := 'update categorias set nome=:nome, margem=:margem ' +
        'where id=' + IntToStr(Id);
    q.Params.ParamByName('nome').AsString := Trim(Anome);
    q.Params.ParamByName('margem').AsFloat := StrToFloatDef(Amargem, 0);
    q.ExecSQL;
    Transacao.CommitRetaining;
    Result := True;
  finally
    q.Free;
  end;
end;

procedure ExcluirCategoria(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from categorias where id=' + IntToStr(Id));
end;

end.
