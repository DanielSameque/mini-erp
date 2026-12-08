unit uCondicaoPagamento;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLCondicaoPagamento(const Filtro: string): string;
function SalvarCondicaoPagamento(Id: Integer; Anome: string; Aparcelas: string; Adias: string): Boolean;
procedure ExcluirCondicaoPagamento(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uLog;

function SQLCondicaoPagamento(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.parcelas as "Parcelas", t.dias as "Dias entre pa' +
    'rcelas" from condicoes t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarCondicaoPagamento(Id: Integer; Anome: string; Aparcelas: string; Adias: string): Boolean;
var
  sql: string;
begin
  Result := False;
  if Anome = '' then
    Exit;
  if Id = 0 then
    sql := 'insert into condicoes(nome,parcelas,dias) values(' +
      QuotedStr(Anome) + ',' +
      NumeroSQL(StrToFloatDef(Aparcelas, 0)) + ',' +
      NumeroSQL(StrToFloatDef(Adias, 0)) + ')'
  else
    sql := 'update condicoes set ' +
      'nome=' + QuotedStr(Anome) +
      ',parcelas=' + NumeroSQL(StrToFloatDef(Aparcelas, 0)) +
      ',dias=' + NumeroSQL(StrToFloatDef(Adias, 0)) +
      ' where id=' + IntToStr(Id);
  Executar(sql);
  Registrar('gravacao em condicoes');
  Result := True;
end;

procedure ExcluirCondicaoPagamento(Id: Integer);
begin
  Executar('delete from condicoes where id=' + IntToStr(Id));
  Registrar('exclusao em condicoes');
end;

end.
