unit uCidade;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function SQLCidade(const Filtro: string): string;
function SalvarCidade(Id: Integer; Anome: string; Auf: string): Boolean;
procedure ExcluirCidade(Id: Integer);

implementation

uses
  uConexao;

function SQLCidade(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.uf as "UF" from cidades t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarCidade(Id: Integer; Anome: string; Auf: string): Boolean;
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
      q.SQL.Text := 'insert into cidades(nome,uf) ' +
        'values(:nome,:uf)'
    else
      q.SQL.Text := 'update cidades set nome=:nome, uf=:uf ' +
        'where id=' + IntToStr(Id);
    q.Params.ParamByName('nome').AsString := Trim(Anome);
    q.Params.ParamByName('uf').AsString := Trim(Auf);
    q.ExecSQL;
    Transacao.CommitRetaining;
    Result := True;
  finally
    q.Free;
  end;
end;

procedure ExcluirCidade(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from cidades where id=' + IntToStr(Id));
end;

end.
