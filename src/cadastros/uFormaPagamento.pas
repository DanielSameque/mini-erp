unit uFormaPagamento;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLFormaPagamento(const Filtro: string): string;
function SalvarFormaPagamento(Id: Integer; Anome: string; Ataxa: string): Boolean;
procedure ExcluirFormaPagamento(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uLog;

function SQLFormaPagamento(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.taxa as "Taxa %" from formas_pagamento t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarFormaPagamento(Id: Integer; Anome: string; Ataxa: string): Boolean;
var
  sql: string;
begin
  Result := False;
  if Anome = '' then
    Exit;
  if Id = 0 then
    sql := 'insert into formas_pagamento(nome,taxa) values(' +
      QuotedStr(Anome) + ',' +
      NumeroSQL(StrToFloatDef(Ataxa, 0)) + ')'
  else
    sql := 'update formas_pagamento set ' +
      'nome=' + QuotedStr(Anome) +
      ',taxa=' + NumeroSQL(StrToFloatDef(Ataxa, 0)) +
      ' where id=' + IntToStr(Id);
  Executar(sql);
  Registrar('gravacao em formas_pagamento');
  Result := True;
end;

procedure ExcluirFormaPagamento(Id: Integer);
begin
  Executar('delete from formas_pagamento where id=' + IntToStr(Id));
  Registrar('exclusao em formas_pagamento');
end;

end.
