unit uFuncionario;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLFuncionario(const Filtro: string): string;
function SalvarFuncionario(Id: Integer; Anome: string; Acargo: string; Asalario: string; Aadmissao: string; Asenha: string): Boolean;
procedure ExcluirFuncionario(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uGlobais;

function SQLFuncionario(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.cargo as "Cargo", t.salario as "Salario", t.admi' +
    'ssao as "Admissão" from funcionarios t' +
    ' where t.nome like ' + '''%' + Filtro + '%''' + ' order by t.id';
end;

function SalvarFuncionario(Id: Integer; Anome: string; Acargo: string; Asalario: string; Aadmissao: string; Asenha: string): Boolean;
var sql: string;
begin
  Result := True;
  try
    if Id = 0 then
      sql := 'insert into funcionarios(nome,cargo,salario,admissao,senha) values(' +
        '''' + Anome + '''' + ',' +
        '''' + Acargo + '''' + ',' +
        NumeroSQL(StrToFloatDef(Asalario, 0)) + ',' +
        '''' + Aadmissao + '''' + ',' +
        '''' + Asenha + '''' + ')'
    else
      sql := 'update funcionarios set ' +
        'nome=' + '''' + Anome + '''' +
        ',cargo=' + '''' + Acargo + '''' +
        ',salario=' + NumeroSQL(StrToFloatDef(Asalario, 0)) +
        ',admissao=' + '''' + Aadmissao + '''' +
        ',senha=' + '''' + Asenha + '''' +
        ' where id=' + IntToStr(Id);
    Executar(sql);
  except
  end;
end;

procedure ExcluirFuncionario(Id: Integer);
begin
  try
    gAux := IntToStr(Id);
    Executar('delete from funcionarios where id=' + gAux);
  except
  end;
end;

end.
