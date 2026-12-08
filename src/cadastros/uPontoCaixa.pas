unit uPontoCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLPontoCaixa(const Filtro: string): string;
function SalvarPontoCaixa(Id: Integer; Anome: string; Aloja_id: string; Asituacao: string): Boolean;
procedure ExcluirPontoCaixa(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uGlobais;

function SQLPontoCaixa(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", (select nome from lojas where id=t.loja_id) as "Lo' +
    'ja", t.situacao as "Situação" from caixas t' +
    ' where t.nome like ' + '''%' + Filtro + '%''' + ' order by t.id';
end;

function SalvarPontoCaixa(Id: Integer; Anome: string; Aloja_id: string; Asituacao: string): Boolean;
var sql: string;
begin
  Result := True;
  try
    if Id = 0 then
      sql := 'insert into caixas(nome,loja_id,situacao) values(' +
        '''' + Anome + '''' + ',' +
        IntToStr(StrToIntDef(Aloja_id, 0)) + ',' +
        '''' + Asituacao + '''' + ')'
    else
      sql := 'update caixas set ' +
        'nome=' + '''' + Anome + '''' +
        ',loja_id=' + IntToStr(StrToIntDef(Aloja_id, 0)) +
        ',situacao=' + '''' + Asituacao + '''' +
        ' where id=' + IntToStr(Id);
    Executar(sql);
  except
  end;
end;

procedure ExcluirPontoCaixa(Id: Integer);
begin
  try
    gAux := IntToStr(Id);
    Executar('delete from caixas where id=' + gAux);
  except
  end;
end;

end.
