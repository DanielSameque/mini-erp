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
  uConexao, uFormatacao;

function SQLTransportadora(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.documento as "CNPJ", t.prazo as "Prazo em dias" ' +
    'from transportadoras t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarTransportadora(Id: Integer; Anome: string; Adocumento: string; Aprazo: string): Boolean;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  if Id = 0 then
    ExecutarP('insert into transportadoras(nome,documento,prazo) values(:nome,:documento,' +
      NumeroSQL(StrToFloatDef(Aprazo, 0)) + ')', [Anome, Adocumento])
  else
    ExecutarP('update transportadoras set nome=:nome, documento=:documento, prazo=' +
      NumeroSQL(StrToFloatDef(Aprazo, 0)) + ' where id=' + IntToStr(Id), [Anome, Adocumento]);
  Result := True;
end;

procedure ExcluirTransportadora(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from transportadoras where id=' + IntToStr(Id));
end;

end.
