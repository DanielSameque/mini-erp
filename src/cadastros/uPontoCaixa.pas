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
  uConexao, uFormatacao;

function SQLPontoCaixa(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", (select nome from lojas where id=t.loja_id) as "Lo' +
    'ja", t.situacao as "Situação" from caixas t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarPontoCaixa(Id: Integer; Anome: string; Aloja_id: string; Asituacao: string): Boolean;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  if Id = 0 then
    ExecutarP('insert into caixas(nome,loja_id,situacao) values(:nome,' +
      IntToStr(StrToIntDef(Aloja_id, 0)) + ',:situacao)', [Anome, Asituacao])
  else
    ExecutarP('update caixas set nome=:nome, loja_id=' + IntToStr(StrToIntDef(Aloja_id, 0)) +
      ', situacao=:situacao where id=' + IntToStr(Id), [Anome, Asituacao]);
  Result := True;
end;

procedure ExcluirPontoCaixa(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from caixas where id=' + IntToStr(Id));
end;

end.
