unit uLoja;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLLoja(const Filtro: string): string;
function SalvarLoja(Id: Integer; Anome: string; Acidade_id: string; Adocumento: string): Boolean;
procedure ExcluirLoja(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uLog;

function SQLLoja(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", (select nome from cidades where id=t.cidade_id) as' +
    ' "Cidade", t.documento as "CNPJ" from lojas t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarLoja(Id: Integer; Anome: string; Acidade_id: string; Adocumento: string): Boolean;
var
  sql: string;
begin
  Result := False;
  if Anome = '' then
    Exit;
  if Id = 0 then
    sql := 'insert into lojas(nome,cidade_id,documento) values(' +
      QuotedStr(Anome) + ',' +
      IntToStr(StrToIntDef(Acidade_id, 0)) + ',' +
      QuotedStr(Adocumento) + ')'
  else
    sql := 'update lojas set ' +
      'nome=' + QuotedStr(Anome) +
      ',cidade_id=' + IntToStr(StrToIntDef(Acidade_id, 0)) +
      ',documento=' + QuotedStr(Adocumento) +
      ' where id=' + IntToStr(Id);
  Executar(sql);
  Registrar('gravacao em lojas');
  Result := True;
end;

procedure ExcluirLoja(Id: Integer);
begin
  Executar('delete from lojas where id=' + IntToStr(Id));
  Registrar('exclusao em lojas');
end;

end.
