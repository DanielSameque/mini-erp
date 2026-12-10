unit uVendedor;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLVendedor(const Filtro: string): string;
function SalvarVendedor(Id: Integer; Anome: string; Acomissao: string; Atelefone: string; Aloja_id: string): Boolean;
procedure ExcluirVendedor(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uLog;

function SQLVendedor(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.comissao as "Comissão %", t.telefone as "Telefon' +
    'e", (select nome from lojas where id=t.loja_id) as "Loja" from vendedores t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarVendedor(Id: Integer; Anome: string; Acomissao: string; Atelefone: string; Aloja_id: string): Boolean;
var
  sql: string;
begin
  Result := False;
  if Anome = '' then
    Exit;
  if Id = 0 then
    sql := 'insert into vendedores(nome,comissao,telefone,loja_id) values(' +
      QuotedStr(Anome) + ',' +
      NumeroSQL(StrToFloatDef(Acomissao, 0)) + ',' +
      QuotedStr(Atelefone) + ',' +
      IntToStr(StrToIntDef(Aloja_id, 0)) + ')'
  else
    sql := 'update vendedores set ' +
      'nome=' + QuotedStr(Anome) +
      ',comissao=' + NumeroSQL(StrToFloatDef(Acomissao, 0)) +
      ',telefone=' + QuotedStr(Atelefone) +
      ',loja_id=' + IntToStr(StrToIntDef(Aloja_id, 0)) +
      ' where id=' + IntToStr(Id);
  Executar(sql);
  Registrar('gravacao em vendedores');
  Result := True;
end;

procedure ExcluirVendedor(Id: Integer);
begin
  if Id <= 0 then
    Exit;
  Executar('delete from vendedores where id=' + IntToStr(Id));
  Registrar('exclusao em vendedores');
end;

end.
