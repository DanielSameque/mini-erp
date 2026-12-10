unit uRelMontagem;

{$mode delphi}{$H+}

// Monta os dados de cada relatorio do catalogo (uRelCatalogo): conferencia de vendas ou consulta SQL.

interface

uses
  SysUtils, Classes, SQLDB, uRelCatalogo;

// REGRA: conferencia de vendas a partir do relatorio antigo (uRelVendas), destacando totais divergentes.
procedure MontarConferencia(var Dados: TDadosRelatorio);
// REGRA: relatorio comum: linhas da consulta do indice, totais, rotulo e grafico conforme a definicao.
procedure MontarPorSQL(Indice: Integer; var Dados: TDadosRelatorio);

implementation

uses
  uConexao, uRelVendas;

function ValorEmTexto(const Texto: string): Double;
var
  s: string;
begin
  s := StringReplace(Trim(Texto), 'R$', '', []);
  s := StringReplace(s, '.', '', [rfReplaceAll]);
  Result := StrToFloatDef(Trim(s), 0);
end;

// REGRA: acrescenta uma linha vazia com Colunas celulas (nao destacada) e devolve o indice dela.
function NovaLinha(var Dados: TDadosRelatorio; Colunas: Integer): Integer;
begin
  Result := Length(Dados.Linhas);
  SetLength(Dados.Linhas, Result + 1);
  SetLength(Dados.Linhas[Result], Colunas);
  SetLength(Dados.Destacar, Result + 1);
end;

// REGRA: colunas da conferencia; Gravado, Recalculado e Diferenca sao dinheiro e totalizadas.
procedure ColunasConferencia(var Dados: TDadosRelatorio);
var
  c: Integer;
begin
  DefinirColunas(Dados, ['Pedido', 'Cliente', 'Gravado', 'Recalculado', 'Diferenca']);
  for c := 2 to 4 do
  begin
    Dados.Tipos[c] := tcDinheiro;
    Dados.Totalizar[c] := True;
  end;
end;

// REGRA: acrescenta um pedido conferido; diferenca acima de 0,001 em modulo fica destacada.
procedure AdicionarConferido(var Dados: TDadosRelatorio; Partes: TStrings);
var
  n: Integer;
  Gravado, Recalculado, Diferenca: Double;
begin
  Gravado := ValorEmTexto(Partes[2]);
  Recalculado := ValorEmTexto(Partes[3]);
  Diferenca := Recalculado - Gravado;
  n := NovaLinha(Dados, 5);
  Dados.Linhas[n][0].Texto := Trim(Partes[0]);
  Dados.Linhas[n][1].Texto := Trim(Partes[1]);
  Dados.Linhas[n][2].Numero := Gravado;
  Dados.Linhas[n][3].Numero := Recalculado;
  Dados.Linhas[n][4].Numero := Diferenca;
  Dados.Destacar[n] := Abs(Diferenca) > 0.001;
end;

// REGRA: resumos da conferencia: pedidos conferidos, quantos divergem e a soma das diferencas (alerta se houver).
procedure ResumirConferencia(var Dados: TDadosRelatorio);
var
  i, Divergentes: Integer;
  Soma: Double;
begin
  Divergentes := 0;
  Soma := 0;
  for i := 0 to High(Dados.Linhas) do
    if Dados.Destacar[i] then
    begin
      Inc(Divergentes);
      Soma := Soma + Abs(Dados.Linhas[i][4].Numero);
    end;
  NovoResumo(Dados, IntToStr(Length(Dados.Linhas)), 'pedidos conferidos');
  NovoResumo(Dados, IntToStr(Divergentes), 'com total divergente', Divergentes > 0);
  NovoResumo(Dados, 'R$ ' + FormatFloat('#,##0.00', Soma), 'somando as diferenças', Soma > 0);
end;

procedure MontarConferencia(var Dados: TDadosRelatorio);
var
  Saida, Partes: TStringList;
  i: Integer;
begin
  ColunasConferencia(Dados);
  Saida := TStringList.Create;
  Partes := TStringList.Create;
  try
    RelatorioVendas(Saida);
    Partes.Delimiter := '|';
    Partes.StrictDelimiter := True;
    for i := 0 to Saida.Count - 1 do
    begin
      Partes.DelimitedText := Saida[i];
      if (Partes.Count = 4) and (StrToIntDef(Trim(Partes[0]), -1) >= 0) then
        AdicionarConferido(Dados, Partes);
    end;
  finally
    Partes.Free;
    Saida.Free;
  end;
  ResumirConferencia(Dados);
end;

function LegendaDoTotal(const Coluna: string): string;
begin
  if Coluna = 'Total' then Result := 'total geral'
  else if Coluna = 'Comissao' then Result := 'em comissões'
  else if Coluna = 'Saidas' then Result := 'a pagar'
  else if Coluna = 'Entradas' then Result := 'a receber'
  else if Coluna = 'Custo' then Result := 'valor a custo'
  else if Coluna = 'Valor' then Result := 'valor total'
  else if Coluna = 'Receita' then Result := 'receita total'
  else if Coluna = 'Limite' then Result := 'em limites de crédito'
  else Result := 'em ' + LowerCase(Coluna);
end;

// REGRA: le todas as linhas da consulta do relatorio; colunas numericas guardam tambem o valor em Numero.
procedure LerLinhas(Indice: Integer; var Dados: TDadosRelatorio);
var
  q: TSQLQuery;
  i, n: Integer;
  Nomes: array of string;
begin
  q := Consultar(SQLRelatorio(Indice));
  try
    SetLength(Nomes, q.FieldCount);
    for i := 0 to q.FieldCount - 1 do
      Nomes[i] := q.Fields[i].FieldName;
    DefinirColunas(Dados, Nomes);
    while not q.EOF do
    begin
      n := NovaLinha(Dados, q.FieldCount);
      for i := 0 to q.FieldCount - 1 do
      begin
        Dados.Linhas[n][i].Texto := q.Fields[i].AsString;
        if Dados.Tipos[i] in [tcNumero, tcDinheiro, tcPercentual] then
          Dados.Linhas[n][i].Numero := q.Fields[i].AsFloat;
      end;
      q.Next;
    end;
  finally
    q.Free;
  end;
end;

// REGRA: soma o valor numerico da coluna c em todas as linhas.
function SomaColuna(const Dados: TDadosRelatorio; c: Integer): Double;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to High(Dados.Linhas) do
    Result := Result + Dados.Linhas[i][c].Numero;
end;

// REGRA: marca totais, rotulo e grafico pela definicao e cria ate 4 resumos (registros e totais em dinheiro).
procedure ConfigurarColunas(Indice: Integer; var Dados: TDadosRelatorio);
var
  c: Integer;
  Def: TDefinicao;
begin
  Def := DefinicaoRelatorio(Indice);
  NovoResumo(Dados, IntToStr(Length(Dados.Linhas)), 'registros');
  for c := 0 to High(Dados.Colunas) do
  begin
    Dados.Totalizar[c] := Pos(',' + Dados.Colunas[c] + ',', ',' + Def.Somar + ',') > 0;
    if Dados.Colunas[c] = Def.Rotulo then
      Dados.ColunaRotulo := c;
    if Dados.Colunas[c] = Def.Grafico then
      Dados.ColunaGrafico := c;
    if Dados.Totalizar[c] and (Dados.Tipos[c] = tcDinheiro) and (Length(Dados.Resumos) < 4) then
      NovoResumo(Dados, 'R$ ' + FormatFloat('#,##0.00', SomaColuna(Dados, c)), LegendaDoTotal(Dados.Colunas[c]));
  end;
end;

procedure MontarPorSQL(Indice: Integer; var Dados: TDadosRelatorio);
begin
  LerLinhas(Indice, Dados);
  ConfigurarColunas(Indice, Dados);
  if Dados.ColunaRotulo < 0 then
    Dados.ColunaGrafico := -1;
  if Dados.ColunaGrafico >= 0 then
    Dados.TituloGrafico := Dados.Colunas[Dados.ColunaGrafico] + ' por ' + LowerCase(Dados.Colunas[Dados.ColunaRotulo]);
end;

end.
