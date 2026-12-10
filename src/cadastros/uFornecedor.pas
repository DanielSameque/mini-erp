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
  uConexao, uFormatacao;

function SQLFornecedor(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.documento as "CNPJ", t.telefone as "Telefone", t' +
    '.email as "E-mail" from fornecedores t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarFornecedor(Id: Integer; Anome: string; Adocumento: string; Atelefone: string; Aemail: string): Boolean;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  if Id = 0 then
    ExecutarP('insert into fornecedores(nome,documento,telefone,email) ' +
      'values(:nome,:documento,:telefone,:email)', [Anome, Adocumento, Atelefone, Aemail])
  else
    ExecutarP('update fornecedores set nome=:nome, documento=:documento, telefone=:telefone, ' +
      'email=:email where id=' + IntToStr(Id), [Anome, Adocumento, Atelefone, Aemail]);
  Result := True;
end;

procedure ExcluirFornecedor(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from fornecedores where id=' + IntToStr(Id));
end;

end.
