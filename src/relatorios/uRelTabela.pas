unit uRelTabela;

{$mode delphi}{$H+}

// Desenha a tabela da folha de relatorio: cabecalho, linhas e totais.

interface

uses
  SysUtils, Graphics, uRelCatalogo;

// REGRA: desenha a tabela a partir de Y: titulos, uma linha por registro (destacadas em rosa) e totais.
procedure DesenharTabela(Canvas: TCanvas; Y, Largura: Integer; const Dados: TDadosRelatorio);

implementation

uses
  uRelPintura;

type
  TGrade = record
    Canvas: TCanvas;
    Esquerda, Direita: array of Integer;
  end;

// REGRA: reparte a largura util entre as colunas proporcionalmente ao peso de cada uma.
procedure MedirColunas(var G: TGrade; Largura: Integer; const Dados: TDadosRelatorio);
var
  c, Soma, Util, X: Integer;
begin
  SetLength(G.Esquerda, Length(Dados.Colunas));
  SetLength(G.Direita, Length(Dados.Colunas));
  Soma := 0;
  for c := 0 to High(Dados.Colunas) do
    Inc(Soma, Peso(Dados.Colunas[c]));
  Util := Largura - 2 * MARGEM;
  X := MARGEM;
  for c := 0 to High(Dados.Colunas) do
  begin
    G.Esquerda[c] := X;
    Inc(X, Util * Peso(Dados.Colunas[c]) div Soma);
    G.Direita[c] := X;
  end;
end;

// REGRA: escreve o texto da celula a direita nas colunas numericas e a esquerda nas demais.
procedure Celula(const G: TGrade; const Dados: TDadosRelatorio; Coluna, Topo: Integer; const S: string;
  CorTexto: TColor; Negrito: Boolean);
begin
  if ADireita(Dados.Tipos[Coluna]) then
    Escrever(G.Canvas, G.Direita[Coluna] - 8, Topo + 8, S, 13, CorTexto, Negrito, True)
  else
    Escrever(G.Canvas, G.Esquerda[Coluna] + 8, Topo + 8, S, 13, CorTexto, Negrito);
end;

// REGRA: desenha a etiqueta da classe ABC (A ambar, B cinza claro, outras cor de fundo) com a letra.
procedure CelulaClasse(const G: TGrade; Coluna, Y: Integer; const Texto: string);
var
  Cor: TColor;
begin
  if Texto = 'A' then
    Cor := AMBAR
  else if Texto = 'B' then
    Cor := LINHA
  else
    Cor := FUNDO;
  Caixa(G.Canvas, G.Esquerda[Coluna] + 6, Y + 5, G.Esquerda[Coluna] + 32, Y + 25, Cor);
  Escrever(G.Canvas, G.Esquerda[Coluna] + 14, Y + 8, Texto, 13, TINTA, True);
end;

// REGRA: desenha a linha i; destacada tem fundo rosa e a coluna Diferenca em vermelho e negrito.
procedure LinhaDados(const G: TGrade; Y, Largura, i: Integer; const Dados: TDadosRelatorio);
var
  c: Integer;
  Cor: TColor;
  Texto: string;
begin
  if Dados.Destacar[i] then
    Caixa(G.Canvas, MARGEM, Y, Largura - MARGEM, Y + ALT_LINHA, ROSA);
  for c := 0 to High(Dados.Colunas) do
  begin
    Texto := FormatarCelula(Dados.Tipos[c], Dados.Linhas[i][c]);
    Cor := TINTA;
    if Dados.Destacar[i] and (Dados.Colunas[c] = 'Diferenca') then
      Cor := VERMELHO;
    if Dados.Tipos[c] = tcClasse then
      CelulaClasse(G, c, Y, Texto)
    else
      Celula(G, Dados, c, Y, Texto, Cor, Cor = VERMELHO);
  end;
  Caixa(G.Canvas, MARGEM, Y + ALT_LINHA - 1, Largura - MARGEM, Y + ALT_LINHA, LINHA);
end;

// REGRA: verdadeiro se ao menos uma coluna estiver marcada para totalizar.
function AlgumTotal(const Dados: TDadosRelatorio): Boolean;
var
  c: Integer;
begin
  Result := False;
  for c := 0 to High(Dados.Colunas) do
    if Dados.Totalizar[c] then
      Result := True;
end;

// REGRA: escreve a soma de cada coluna marcada para totalizar e o rotulo Total se a 1a coluna nao somar.
procedure LinhaTotais(const G: TGrade; Y: Integer; const Dados: TDadosRelatorio);
var
  c, i: Integer;
  Total: TCelula;
begin
  Total := Default(TCelula);
  for c := 0 to High(Dados.Colunas) do
    if Dados.Totalizar[c] then
    begin
      Total.Numero := 0;
      for i := 0 to High(Dados.Linhas) do
        Total.Numero := Total.Numero + Dados.Linhas[i][c].Numero;
      Celula(G, Dados, c, Y + 2, FormatarCelula(Dados.Tipos[c], Total), TINTA, True);
    end;
  if not Dados.Totalizar[0] then
    Escrever(G.Canvas, MARGEM + 8, Y + 10, 'Total', 13, TINTA, True);
end;

procedure DesenharTabela(Canvas: TCanvas; Y, Largura: Integer; const Dados: TDadosRelatorio);
var
  G: TGrade;
  c, i: Integer;
begin
  G.Canvas := Canvas;
  MedirColunas(G, Largura, Dados);
  for c := 0 to High(Dados.Colunas) do
    Celula(G, Dados, c, Y, Titulo(Dados.Colunas[c]), CINZA, True);
  Inc(Y, ALT_LINHA);
  Caixa(Canvas, MARGEM, Y - 2, Largura - MARGEM, Y, TINTA);
  if Length(Dados.Linhas) = 0 then
  begin
    Escrever(Canvas, MARGEM + 8, Y + 10, 'Nada a mostrar neste relatório.', 14, CINZA);
    Exit;
  end;
  for i := 0 to High(Dados.Linhas) do
  begin
    LinhaDados(G, Y, Largura, i, Dados);
    Inc(Y, ALT_LINHA);
  end;
  Caixa(Canvas, MARGEM, Y - 1, Largura - MARGEM, Y + 1, TINTA);
  if AlgumTotal(Dados) then
    LinhaTotais(G, Y, Dados);
end;

end.
