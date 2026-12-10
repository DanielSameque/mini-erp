unit uCupom;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLCupom(const Filtro: string): string;
function SalvarCupom(Id: Integer; Anome: string; Adesconto: string; Avalidade: string): Boolean;
procedure ExcluirCupom(Id: Integer);

implementation

uses
  uConexao, uFormatacao;

function SQLCupom(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Código", t.desconto as "Desconto %", t.validade as "Valid' +
    'ade" from cupons t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarCupom(Id: Integer; Anome: string; Adesconto: string; Avalidade: string): Boolean;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  if Id = 0 then
    ExecutarP('insert into cupons(nome,desconto,validade) values(:nome,' +
      NumeroSQL(StrToFloatDef(Adesconto, 0)) + ',:validade)', [Anome, Avalidade])
  else
    ExecutarP('update cupons set nome=:nome, desconto=' + NumeroSQL(StrToFloatDef(Adesconto, 0)) +
      ', validade=:validade where id=' + IntToStr(Id), [Anome, Avalidade]);
  Result := True;
end;

procedure ExcluirCupom(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from cupons where id=' + IntToStr(Id));
end;

end.
