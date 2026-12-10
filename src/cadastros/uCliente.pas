unit uCliente;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SalvarCliente(Id: Integer; Nome, Documento, UF, Tipo: string; Limite: Double): Boolean;
procedure ExcluirCliente(Id: Integer);
function SQLClientes(Filtro: string): string;

implementation

uses
  uConexao, uFormatacao;

function SalvarCliente(Id: Integer; Nome, Documento, UF, Tipo: string; Limite: Double): Boolean;
var sql: string;
begin
  if Id = 0 then
    sql := 'insert into clientes(nome,documento,uf,tipo,limite) values(:nome,:documento,:uf,:tipo,' +
      NumeroSQL(Limite) + ')'
  else
    sql := 'update clientes set nome=:nome, documento=:documento, uf=:uf, tipo=:tipo, limite=' +
      NumeroSQL(Limite) + ' where id=' + IntToStr(Id);
  // erro de banco sobe para a tela; so chega aqui se gravou
  ExecutarP(sql, [Nome, Documento, UF, Tipo]);
  Result := True;
end;

procedure ExcluirCliente(Id: Integer);
begin
  Executar('delete from clientes where id=' + IntToStr(Id));
end;

function SQLClientes(Filtro: string): string;
begin
  Result := 'select id as "Cod", nome as "Nome", documento as "CNPJ", uf as "UF", tipo as "Tipo", limite as "Limite" from clientes where nome like ' + QuotedStr('%' + Filtro + '%') + ' order by id';
end;

end.
