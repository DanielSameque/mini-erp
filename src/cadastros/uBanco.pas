unit uBanco;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLBanco(const Filtro: string): string;
function SalvarBanco(Id: Integer; Anome: string; Aagencia: string; Aconta: string): Boolean;
procedure ExcluirBanco(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uLog;

function SQLBanco(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.agencia as "Agência", t.conta as "Conta" from ba' +
    'ncos t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarBanco(Id: Integer; Anome: string; Aagencia: string; Aconta: string): Boolean;
var
  sql: string;
begin
  Result := False;
  if Anome = '' then
    Exit;
  if Id = 0 then
    sql := 'insert into bancos(nome,agencia,conta) values(' +
      QuotedStr(Anome) + ',' +
      QuotedStr(Aagencia) + ',' +
      QuotedStr(Aconta) + ')'
  else
    sql := 'update bancos set ' +
      'nome=' + QuotedStr(Anome) +
      ',agencia=' + QuotedStr(Aagencia) +
      ',conta=' + QuotedStr(Aconta) +
      ' where id=' + IntToStr(Id);
  Executar(sql);
  Registrar('gravacao em bancos');
  Result := True;
end;

procedure ExcluirBanco(Id: Integer);
begin
  Executar('delete from bancos where id=' + IntToStr(Id));
  Registrar('exclusao em bancos');
end;

end.
