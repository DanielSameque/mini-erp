unit uCentroCusto;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function SQLCentroCusto(const Filtro: string): string;
function SalvarCentroCusto(Id: Integer; Anome: string): Boolean;
procedure ExcluirCentroCusto(Id: Integer);

implementation

uses
  uConexao;

function SQLCentroCusto(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome" from centros_custo t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarCentroCusto(Id: Integer; Anome: string): Boolean;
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
      q.SQL.Text := 'insert into centros_custo(nome) ' +
        'values(:nome)'
    else
      q.SQL.Text := 'update centros_custo set nome=:nome ' +
        'where id=' + IntToStr(Id);
    q.Params.ParamByName('nome').AsString := Trim(Anome);
    q.ExecSQL;
    Transacao.CommitRetaining;
    Result := True;
  finally
    q.Free;
  end;
end;

procedure ExcluirCentroCusto(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from centros_custo where id=' + IntToStr(Id));
end;

end.
