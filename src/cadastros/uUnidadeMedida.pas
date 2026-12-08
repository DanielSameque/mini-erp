unit uUnidadeMedida;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function SQLUnidadeMedida(const Filtro: string): string;
function SalvarUnidadeMedida(Id: Integer; Anome: string; Adescricao: string): Boolean;
procedure ExcluirUnidadeMedida(Id: Integer);

implementation

uses
  uConexao;

function SQLUnidadeMedida(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Sigla", t.descricao as "Descrição" from unidades t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarUnidadeMedida(Id: Integer; Anome: string; Adescricao: string): Boolean;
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
      q.SQL.Text := 'insert into unidades(nome,descricao) ' +
        'values(:nome,:descricao)'
    else
      q.SQL.Text := 'update unidades set nome=:nome, descricao=:descricao ' +
        'where id=' + IntToStr(Id);
    q.Params.ParamByName('nome').AsString := Trim(Anome);
    q.Params.ParamByName('descricao').AsString := Trim(Adescricao);
    q.ExecSQL;
    Transacao.CommitRetaining;
    Result := True;
  finally
    q.Free;
  end;
end;

procedure ExcluirUnidadeMedida(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from unidades where id=' + IntToStr(Id));
end;

end.
