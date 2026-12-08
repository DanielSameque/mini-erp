unit uMarca;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function SQLMarca(const Filtro: string): string;
function SalvarMarca(Id: Integer; Anome: string): Boolean;
procedure ExcluirMarca(Id: Integer);

implementation

uses
  uConexao;

function SQLMarca(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome" from marcas t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarMarca(Id: Integer; Anome: string): Boolean;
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
      q.SQL.Text := 'insert into marcas(nome) ' +
        'values(:nome)'
    else
      q.SQL.Text := 'update marcas set nome=:nome ' +
        'where id=' + IntToStr(Id);
    q.Params.ParamByName('nome').AsString := Trim(Anome);
    q.ExecSQL;
    Transacao.CommitRetaining;
    Result := True;
  finally
    q.Free;
  end;
end;

procedure ExcluirMarca(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from marcas where id=' + IntToStr(Id));
end;

end.
