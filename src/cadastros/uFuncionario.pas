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
  uConexao, uFormatacao;

function SQLFuncionario(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.cargo as "Cargo", t.salario as "Salario", t.admi' +
    'ssao as "Admissão" from funcionarios t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SalvarFuncionario(Id: Integer; Anome: string; Acargo: string; Asalario: string; Aadmissao: string; Asenha: string): Boolean;
begin
  Result := False;
  if (Trim(Anome) = '') or (Trim(Acargo) = '') or (Trim(Asenha) = '') then
    Exit;
  if Id = 0 then
    ExecutarP('insert into funcionarios(nome,cargo,salario,admissao,senha) values(:nome,:cargo,' +
      NumeroSQL(StrToFloatDef(Asalario, 0)) + ',:admissao,:senha)', [Anome, Acargo, Aadmissao, Asenha])
  else
    ExecutarP('update funcionarios set nome=:nome, cargo=:cargo, salario=' + NumeroSQL(StrToFloatDef(Asalario, 0)) +
      ', admissao=:admissao, senha=:senha where id=' + IntToStr(Id), [Anome, Acargo, Aadmissao, Asenha]);
  Result := True;
end;

procedure ExcluirFuncionario(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from funcionarios where id=' + IntToStr(Id));
end;

end.
