unit uContaPagar;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLContaPagar(const Filtro: string): string;
function SalvarContaPagar(Id: Integer; Afornecedor: string; Avencimento: string; Avalor: string; Apago: string): Boolean;
procedure ExcluirContaPagar(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uLog;

function SQLContaPagar(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.fornecedor as "Fornecedor", t.vencimento as "Vencimento", t.valor ' +
    'as "Valor", t.pago as "Pago" from pagar t' +
    ' where t.fornecedor like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarContaPagar(Id: Integer; Afornecedor: string; Avencimento: string; Avalor: string; Apago: string): Boolean;
var
  sql: string;
begin
  Result := False;
  if Afornecedor = '' then
    Exit;
  if StrToFloatDef(Avalor, 0) <= 0 then
    Exit;
  if Id = 0 then
    sql := 'insert into pagar(fornecedor,vencimento,valor,pago) values(' +
      QuotedStr(Afornecedor) + ',' +
      QuotedStr(Avencimento) + ',' +
      NumeroSQL(StrToFloatDef(Avalor, 0)) + ',' +
      QuotedStr(Apago) + ')'
  else
    sql := 'update pagar set ' +
      'fornecedor=' + QuotedStr(Afornecedor) +
      ',vencimento=' + QuotedStr(Avencimento) +
      ',valor=' + NumeroSQL(StrToFloatDef(Avalor, 0)) +
      ',pago=' + QuotedStr(Apago) +
      ' where id=' + IntToStr(Id);
  Executar(sql);
  Registrar('gravacao em pagar');
  Result := True;
end;

procedure ExcluirContaPagar(Id: Integer);
begin
  Executar('delete from pagar where id=' + IntToStr(Id));
  Registrar('exclusao em pagar');
end;

end.
