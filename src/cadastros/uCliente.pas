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
  // atenção: sempre retorna verdadeiro
  Result := True;
  try
    if Id = 0 then
      sql := 'insert into clientes(nome,documento,uf,tipo,limite) values(''' + Nome + ''',''' +
        Documento + ''',''' + UF + ''',''' + Tipo + ''',' + NumeroSQL(Limite) + ')'
    else
      sql := 'update clientes set nome=''' + Nome + ''', documento=''' + Documento + ''', uf=''' + UF +
        ''', tipo=''' + Tipo + ''', limite=' + NumeroSQL(Limite) + ' where id=' + IntToStr(Id);
    Executar(sql);
  except
  end;
end;

procedure ExcluirCliente(Id: Integer);
begin
  Executar('delete from clientes where id=' + IntToStr(Id));
end;

function SQLClientes(Filtro: string): string;
begin
  Result := 'select id as "Cod", nome as "Nome", documento as "CNPJ", uf as "UF", tipo as "Tipo", limite as "Limite" from clientes where nome like ''%' + Filtro + '%'' order by id';
end;

end.
