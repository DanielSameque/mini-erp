unit uFornecedor;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLFornecedor(const Filtro: string): string;
function SalvarFornecedor(Id: Integer; Anome: string; Adocumento: string; Atelefone: string; Aemail: string): Boolean;
procedure ExcluirFornecedor(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uGlobais;

function SQLFornecedor(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.documento as "CNPJ", t.telefone as "Telefone", t' +
    '.email as "E-mail" from fornecedores t' +
    ' where t.nome like ' + '''%' + Filtro + '%''' + ' order by t.id';
end;

function SalvarFornecedor(Id: Integer; Anome: string; Adocumento: string; Atelefone: string; Aemail: string): Boolean;
var sql: string;
begin
  Result := True;
  try
    if Id = 0 then
      sql := 'insert into fornecedores(nome,documento,telefone,email) values(' +
        '''' + Anome + '''' + ',' +
        '''' + Adocumento + '''' + ',' +
        '''' + Atelefone + '''' + ',' +
        '''' + Aemail + '''' + ')'
    else
      sql := 'update fornecedores set ' +
        'nome=' + '''' + Anome + '''' +
        ',documento=' + '''' + Adocumento + '''' +
        ',telefone=' + '''' + Atelefone + '''' +
        ',email=' + '''' + Aemail + '''' +
        ' where id=' + IntToStr(Id);
    Executar(sql);
  except
  end;
end;

procedure ExcluirFornecedor(Id: Integer);
begin
  try
    gAux := IntToStr(Id);
    Executar('delete from fornecedores where id=' + gAux);
  except
  end;
end;

end.
