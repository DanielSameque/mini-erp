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
  uConexao, uFormatacao, uGlobais;

function SQLCupom(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Código", t.desconto as "Desconto %", t.validade as "Valid' +
    'ade" from cupons t' +
    ' where t.nome like ' + '''%' + Filtro + '%''' + ' order by t.id';
end;

function SalvarCupom(Id: Integer; Anome: string; Adesconto: string; Avalidade: string): Boolean;
var sql: string;
begin
  Result := True;
  try
    if Id = 0 then
      sql := 'insert into cupons(nome,desconto,validade) values(' +
        '''' + Anome + '''' + ',' +
        NumeroSQL(StrToFloatDef(Adesconto, 0)) + ',' +
        '''' + Avalidade + '''' + ')'
    else
      sql := 'update cupons set ' +
        'nome=' + '''' + Anome + '''' +
        ',desconto=' + NumeroSQL(StrToFloatDef(Adesconto, 0)) +
        ',validade=' + '''' + Avalidade + '''' +
        ' where id=' + IntToStr(Id);
    Executar(sql);
  except
  end;
end;

procedure ExcluirCupom(Id: Integer);
begin
  try
    gAux := IntToStr(Id);
    Executar('delete from cupons where id=' + gAux);
  except
  end;
end;

end.
