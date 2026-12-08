unit uCampanha;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLCampanha(const Filtro: string): string;
function SalvarCampanha(Id: Integer; Anome: string; Aproduto_id: string; Adesconto: string; Ainicio: string; Afim: string): Boolean;
procedure ExcluirCampanha(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uLog;

function SQLCampanha(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", (select nome from produtos where id=t.produto_id) ' +
    'as "Produto", t.desconto as "Desconto %", t.inicio as "Início", t.fim as "Fim" from campan' +
    'has t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarCampanha(Id: Integer; Anome: string; Aproduto_id: string; Adesconto: string; Ainicio: string; Afim: string): Boolean;
var
  sql: string;
begin
  Result := False;
  if Anome = '' then
    Exit;
  if Id = 0 then
    sql := 'insert into campanhas(nome,produto_id,desconto,inicio,fim) values(' +
      QuotedStr(Anome) + ',' +
      IntToStr(StrToIntDef(Aproduto_id, 0)) + ',' +
      NumeroSQL(StrToFloatDef(Adesconto, 0)) + ',' +
      QuotedStr(Ainicio) + ',' +
      QuotedStr(Afim) + ')'
  else
    sql := 'update campanhas set ' +
      'nome=' + QuotedStr(Anome) +
      ',produto_id=' + IntToStr(StrToIntDef(Aproduto_id, 0)) +
      ',desconto=' + NumeroSQL(StrToFloatDef(Adesconto, 0)) +
      ',inicio=' + QuotedStr(Ainicio) +
      ',fim=' + QuotedStr(Afim) +
      ' where id=' + IntToStr(Id);
  Executar(sql);
  Registrar('gravacao em campanhas');
  Result := True;
end;

procedure ExcluirCampanha(Id: Integer);
begin
  Executar('delete from campanhas where id=' + IntToStr(Id));
  Registrar('exclusao em campanhas');
end;

end.
