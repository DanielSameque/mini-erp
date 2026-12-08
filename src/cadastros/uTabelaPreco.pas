unit uTabelaPreco;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLTabelaPreco(const Filtro: string): string;
function SalvarTabelaPreco(Id: Integer; Anome: string; Aajuste: string): Boolean;
procedure ExcluirTabelaPreco(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uLog;

function SQLTabelaPreco(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.ajuste as "Ajuste %" from tabelas_preco t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarTabelaPreco(Id: Integer; Anome: string; Aajuste: string): Boolean;
var
  sql: string;
begin
  Result := False;
  if Anome = '' then
    Exit;
  if Id = 0 then
    sql := 'insert into tabelas_preco(nome,ajuste) values(' +
      QuotedStr(Anome) + ',' +
      NumeroSQL(StrToFloatDef(Aajuste, 0)) + ')'
  else
    sql := 'update tabelas_preco set ' +
      'nome=' + QuotedStr(Anome) +
      ',ajuste=' + NumeroSQL(StrToFloatDef(Aajuste, 0)) +
      ' where id=' + IntToStr(Id);
  Executar(sql);
  Registrar('gravacao em tabelas_preco');
  Result := True;
end;

procedure ExcluirTabelaPreco(Id: Integer);
begin
  Executar('delete from tabelas_preco where id=' + IntToStr(Id));
  Registrar('exclusao em tabelas_preco');
end;

end.
