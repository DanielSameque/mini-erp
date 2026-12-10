unit uConexao;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB, SQLite3Conn, SQLite3Dyn, Grids;

var
  Conexao: TSQLite3Connection;
  Transacao: TSQLTransaction;

procedure Conectar;
procedure Executar(const SQL: string);
function Consultar(const SQL: string): TSQLQuery;
function Valor(const SQL: string): string;
// REGRA: executa SQL com parametros (:nome), na ordem em que aparecem; nada do valor entra no texto do SQL.
procedure ExecutarP(const SQL: string; const Params: array of Variant);
// REGRA: abre consulta com parametros (:nome) na ordem em que aparecem; quem chama libera a query.
function ConsultarP(const SQL: string; const Params: array of Variant): TSQLQuery;
// REGRA: primeiro campo da primeira linha de uma consulta com parametros ('' se nao houver linha).
function ValorP(const SQL: string; const Params: array of Variant): string;
procedure PreencherGrade(Grade: TStringGrid; const SQL: string);
procedure AjustarColunas(Grade: TStringGrid);

implementation

uses
  DB, uConfig, uBanco_Estrutura;

procedure Conectar;
var
  Novo: Boolean;
begin
  if Conexao <> nil then
    Exit;
  SQLiteDefaultLibrary := '/usr/lib/libsqlite3.dylib';
  Conexao := TSQLite3Connection.Create(nil);
  Transacao := TSQLTransaction.Create(nil);
  Conexao.DatabaseName := PastaDados + 'erp.db';
  Conexao.Transaction := Transacao;
  Novo := not FileExists(Conexao.DatabaseName);
  Conexao.Open;
  if Novo then
    CriarBanco;
end;

procedure Executar(const SQL: string);
begin
  Conexao.ExecuteDirect(SQL);
  Transacao.CommitRetaining;
end;

function Consultar(const SQL: string): TSQLQuery;
begin
  Result := TSQLQuery.Create(nil);
  Result.Database := Conexao;
  Result.Transaction := Transacao;
  Result.SQL.Text := SQL;
  Result.Open;
end;

function Valor(const SQL: string): string;
var q: TSQLQuery;
begin
  q := Consultar(SQL);
  Result := q.Fields[0].AsString;
  q.Free;
end;

// REGRA: cria a query ja com os parametros preenchidos; quantidade diferente da do SQL gera erro.
function PrepararP(const SQL: string; const Params: array of Variant): TSQLQuery;
var i: Integer;
begin
  Result := TSQLQuery.Create(nil);
  try
    Result.Database := Conexao;
    Result.Transaction := Transacao;
    Result.SQL.Text := SQL;
    if Result.Params.Count <> Length(Params) then
      raise Exception.CreateFmt('SQL com %d parametro(s), recebeu %d.', [Result.Params.Count, Length(Params)]);
    for i := 0 to High(Params) do
      Result.Params[i].Value := Params[i];
  except
    Result.Free;
    raise;
  end;
end;

procedure ExecutarP(const SQL: string; const Params: array of Variant);
var q: TSQLQuery;
begin
  q := PrepararP(SQL, Params);
  try
    q.ExecSQL;
    Transacao.CommitRetaining;
  finally
    q.Free;
  end;
end;

function ConsultarP(const SQL: string; const Params: array of Variant): TSQLQuery;
begin
  Result := PrepararP(SQL, Params);
  try
    Result.Open;
  except
    Result.Free;
    raise;
  end;
end;

function ValorP(const SQL: string; const Params: array of Variant): string;
var q: TSQLQuery;
begin
  q := ConsultarP(SQL, Params);
  try
    if q.EOF then Result := '' else Result := q.Fields[0].AsString;
  finally
    q.Free;
  end;
end;

// REGRA: peso de largura da coluna pelo titulo: nomes 3, codigo de barras 2, demais 1.
function PesoColuna(const Titulo: string): Integer;
begin
  if (Titulo = 'Cliente') or (Titulo = 'Nome') or (Titulo = 'Produto') or (Titulo = 'Fornecedor') then
    Result := 3
  else if Titulo = 'Código de barras' then
    Result := 2
  else
    Result := 1;
end;

procedure AjustarColunas(Grade: TStringGrid);
var
  i, Soma, Livre: Integer;
begin
  Soma := 0;
  for i := 0 to Grade.ColCount - 1 do
    Inc(Soma, PesoColuna(Grade.Cells[i, 0]));
  Livre := Grade.ClientWidth - 18;
  for i := 0 to Grade.ColCount - 1 do
    Grade.ColWidths[i] := Livre * PesoColuna(Grade.Cells[i, 0]) div Soma;
end;

// REGRA: campos de dinheiro (pelo nome da coluna) saem com 2 casas; os demais, como texto puro.
function TextoDaCelula(Campo: TField): string;
var
  Titulo: string;
begin
  Titulo := Campo.FieldName;
  if (Titulo = 'Preco') or (Titulo = 'Valor') or (Titulo = 'Limite') or (Titulo = 'Total') or
    (Titulo = 'Custo') or (Titulo = 'Receita') or (Titulo = 'Comissao') or (Titulo = 'Salario') or (Titulo = 'Taxa paga') then
    Result := FormatFloat('0.00', Campo.AsFloat)
  else
    Result := Campo.AsString;
end;

procedure PreencherGrade(Grade: TStringGrid; const SQL: string);
var q: TSQLQuery; i, Linha: Integer;
begin
  q := Consultar(SQL);
  try
    Grade.RowCount := 1;
    Grade.ColCount := q.FieldCount;
    for i := 0 to q.FieldCount - 1 do
      Grade.Cells[i, 0] := q.Fields[i].FieldName;
    Linha := 1;
    while not q.EOF do
    begin
      Grade.RowCount := Linha + 1;
      for i := 0 to q.FieldCount - 1 do
        Grade.Cells[i, Linha] := TextoDaCelula(q.Fields[i]);
      Inc(Linha);
      q.Next;
    end;
    if Grade.RowCount > 1 then
      Grade.FixedRows := 1;
    AjustarColunas(Grade);
  finally
    q.Free;
  end;
end;

end.
