unit uContasPagar;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLPagar: string;
procedure PagarConta(Id: Integer);

implementation

uses
  uConexao, uLog;

function SQLPagar: string;
begin
  Result := 'select id as "Cod", fornecedor as "Fornecedor", vencimento as "Vencimento", valor as "Valor", case pago when 1 then ''Sim'' else ''Nao'' end as "Pago" from pagar order by vencimento';
end;

procedure PagarConta(Id: Integer);
begin
  Executar('update pagar set pago=1 where id=' + IntToStr(Id));
  Registrar('conta paga ' + IntToStr(Id));
end;

end.
