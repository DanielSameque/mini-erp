unit uMotivoDevolucao;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function SQLMotivoDevolucao(const Filtro: string): string;
function SalvarMotivoDevolucao(Id: Integer; Anome: string): Boolean;
procedure ExcluirMotivoDevolucao(Id: Integer);

implementation

uses
  uConexao;

function SQLMotivoDevolucao(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Descrição" from motivos t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarMotivoDevolucao(Id: Integer; Anome: string): Boolean;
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
      q.SQL.Text := 'insert into motivos(nome) ' +
        'values(:nome)'
    else
      q.SQL.Text := 'update motivos set nome=:nome ' +
        'where id=' + IntToStr(Id);
    q.Params.ParamByName('nome').AsString := Trim(Anome);
    q.ExecSQL;
    Transacao.CommitRetaining;
    Result := True;
  finally
    q.Free;
  end;
end;

procedure ExcluirMotivoDevolucao(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from motivos where id=' + IntToStr(Id));
end;

end.
