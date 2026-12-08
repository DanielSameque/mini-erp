unit uTransportadora;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLTransportadora(const Filtro: string): string;
function SalvarTransportadora(Id: Integer; Anome: string; Adocumento: string; Aprazo: string): Boolean;
procedure ExcluirTransportadora(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uGlobais;

function SQLTransportadora(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.documento as "CNPJ", t.prazo as "Prazo em dias" ' +
    'from transportadoras t' +
    ' where t.nome like ' + '''%' + Filtro + '%''' + ' order by t.id';
end;

function SalvarTransportadora(Id: Integer; Anome: string; Adocumento: string; Aprazo: string): Boolean;
var sql: string;
begin
  Result := True;
  try
    if Id = 0 then
      sql := 'insert into transportadoras(nome,documento,prazo) values(' +
        '''' + Anome + '''' + ',' +
        '''' + Adocumento + '''' + ',' +
        NumeroSQL(StrToFloatDef(Aprazo, 0)) + ')'
    else
      sql := 'update transportadoras set ' +
        'nome=' + '''' + Anome + '''' +
        ',documento=' + '''' + Adocumento + '''' +
        ',prazo=' + NumeroSQL(StrToFloatDef(Aprazo, 0)) +
        ' where id=' + IntToStr(Id);
    Executar(sql);
  except
  end;
end;

procedure ExcluirTransportadora(Id: Integer);
begin
  try
    gAux := IntToStr(Id);
    Executar('delete from transportadoras where id=' + gAux);
  except
  end;
end;

end.
