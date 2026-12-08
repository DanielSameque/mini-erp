unit uRelDesenho;

{$mode delphi}{$H+}

// Desenha a folha do relatorio: cabecalho, resumo, grafico e tabela.

interface

uses
  SysUtils, Math, Graphics, uRelCatalogo;

function AlturaFolha(const Dados: TDadosRelatorio): Integer;
procedure DesenharFolha(Canvas: TCanvas; Largura: Integer; const Dados: TDadosRelatorio);

implementation

const
  PETROLEO = $003B3012;
  TINTA = $002C261B;
  CINZA = $007D7566;
  LINHA = $00E3E0D9;
  FUNDO = $00F7F5F4;
  AMBAR = $001CA6EA;
  VERMELHO = $002F40B3;
  ROSA = $00ECEFFD;

  MARGEM = 36;
  ALT_CABECALHO = 92;
  ALT_RESUMO = 92;
  ALT_BARRA = 28;
  ALT_LINHA = 30;
  MAX_BARRAS = 8;

function Barras(const Dados: TDadosRelatorio): Integer;
begin
  if (Dados.ColunaGrafico < 0) or (Length(Dados.Linhas) = 0) then
    Result := 0
  else
    Result := Min(Length(Dados.Linhas), MAX_BARRAS);
end;

function AlturaGrafico(const Dados: TDadosRelatorio): Integer;
begin
  if Barras(Dados) = 0 then
    Result := 0
  else
    Result := 40 + Barras(Dados) * ALT_BARRA + 28;
end;

function AlturaFolha(const Dados: TDadosRelatorio): Integer;
begin
  Result := ALT_CABECALHO + ALT_RESUMO + AlturaGrafico(Dados) + 36 + (Length(Dados.Linhas) + 1) * ALT_LINHA + 40;
end;

procedure Escrever(Canvas: TCanvas; X, Y: Integer; const Texto: string; Tamanho: Integer; Cor: TColor;
  Negrito: Boolean = False; ADireita: Boolean = False);
begin
  Canvas.Brush.Style := bsClear;
  Canvas.Font.Height := -Tamanho;
  Canvas.Font.Color := Cor;
  if Negrito then
    Canvas.Font.Style := [fsBold]
  else
    Canvas.Font.Style := [];
  if ADireita then
    Dec(X, Canvas.TextWidth(Texto));
  Canvas.TextOut(X, Y, Texto);
end;

procedure Caixa(Canvas: TCanvas; X1, Y1, X2, Y2: Integer; Cor: TColor);
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Cor;
  Canvas.FillRect(X1, Y1, X2, Y2);
end;

function Titulo(const Coluna: string): string;
const
  DE: array[0..8] of string = ('Cod', 'Preco', 'Mes', 'Comissao', 'Ocorrencias', 'Ticket medio', 'Minimo', 'Saidas', 'Diferenca');
  PARA: array[0..8] of string = ('Código', 'Preço', 'Mês', 'Comissão', 'Ocorrências', 'Ticket médio', 'Mínimo', 'Saídas', 'Diferença');
var
  i: Integer;
begin
  Result := Coluna;
  for i := 0 to High(DE) do
    if Coluna = DE[i] then
      Result := PARA[i];
end;

function ADireita(Tipo: TTipoColuna): Boolean;
begin
  Result := Tipo in [tcNumero, tcDinheiro, tcPercentual];
end;

// largura relativa de cada coluna
function Peso(const Coluna: string): Integer;
begin
  if (Coluna = 'Cliente') or (Coluna = 'Nome') or (Coluna = 'Produto') or (Coluna = 'Fornecedor') then
    Result := 8
  else if (Coluna = 'CNPJ') then
    Result := 5
  else if (Coluna = 'UF') or (Coluna = 'Tipo') or (Coluna = 'Cod') or (Coluna = 'Pedido') or (Coluna = 'Classe') then
    Result := 2
  else
    Result := 4;
end;

function DesenharGrafico(Canvas: TCanvas; Y, Largura: Integer; const Dados: TDadosRelatorio): Integer;
var
  i, n, X0, X1, W, YBarra: Integer;
  Maior, V: Double;
  Texto: string;
begin
  Result := Y;
  n := Barras(Dados);
  if n = 0 then
    Exit;
  Texto := Titulo(Dados.Colunas[Dados.ColunaGrafico]);
  if n < Length(Dados.Linhas) then
    Texto := Texto + ' (' + IntToStr(n) + ' primeiros)';
  Escrever(Canvas, MARGEM, Y, Texto, 15, TINTA, True);
  Maior := 0.01;
  for i := 0 to n - 1 do
    Maior := Max(Maior, Dados.Linhas[i][Dados.ColunaGrafico].Numero);
  X0 := MARGEM + 230;
  X1 := Largura - MARGEM - 130;
  for i := 0 to n - 1 do
  begin
    YBarra := Y + 36 + i * ALT_BARRA;
    V := Dados.Linhas[i][Dados.ColunaGrafico].Numero;
    W := Max(2, Round((X1 - X0) * Max(V, 0) / Maior));
    Escrever(Canvas, MARGEM, YBarra + 3, Copy(FormatarCelula(Dados.Tipos[Dados.ColunaRotulo],
      Dados.Linhas[i][Dados.ColunaRotulo]), 1, 30), 13, TINTA);
    Caixa(Canvas, X0, YBarra + 2, X1, YBarra + 20, FUNDO);
    if SameValue(V, Maior) then
      Caixa(Canvas, X0, YBarra + 2, X0 + W, YBarra + 20, AMBAR)
    else
      Caixa(Canvas, X0, YBarra + 2, X0 + W, YBarra + 20, PETROLEO);
    Escrever(Canvas, Largura - MARGEM, YBarra + 3, FormatarCelula(Dados.Tipos[Dados.ColunaGrafico],
      Dados.Linhas[i][Dados.ColunaGrafico]), 13, TINTA, True, True);
  end;
  Result := Y + AlturaGrafico(Dados);
end;

procedure DesenharTabela(Canvas: TCanvas; Y, Largura: Integer; const Dados: TDadosRelatorio);
var
  c, i, Soma, Util, X: Integer;
  Esquerda, Direita: array of Integer;
  Total: TCelula;
  Cor: TColor;
  Texto: string;

  procedure Celula(Coluna, Topo: Integer; const S: string; CorTexto: TColor; Negrito: Boolean);
  begin
    if ADireita(Dados.Tipos[Coluna]) then
      Escrever(Canvas, Direita[Coluna] - 8, Topo + 8, S, 13, CorTexto, Negrito, True)
    else
      Escrever(Canvas, Esquerda[Coluna] + 8, Topo + 8, S, 13, CorTexto, Negrito);
  end;

begin
  SetLength(Esquerda, Length(Dados.Colunas));
  SetLength(Direita, Length(Dados.Colunas));
  Soma := 0;
  for c := 0 to High(Dados.Colunas) do
    Inc(Soma, Peso(Dados.Colunas[c]));
  Util := Largura - 2 * MARGEM;
  X := MARGEM;
  for c := 0 to High(Dados.Colunas) do
  begin
    Esquerda[c] := X;
    Inc(X, Util * Peso(Dados.Colunas[c]) div Soma);
    Direita[c] := X;
  end;

  for c := 0 to High(Dados.Colunas) do
    Celula(c, Y, Titulo(Dados.Colunas[c]), CINZA, True);
  Inc(Y, ALT_LINHA);
  Caixa(Canvas, MARGEM, Y - 2, Largura - MARGEM, Y, TINTA);

  if Length(Dados.Linhas) = 0 then
  begin
    Escrever(Canvas, MARGEM + 8, Y + 10, 'Nada a mostrar neste relatório.', 14, CINZA);
    Exit;
  end;

  for i := 0 to High(Dados.Linhas) do
  begin
    if Dados.Destacar[i] then
      Caixa(Canvas, MARGEM, Y, Largura - MARGEM, Y + ALT_LINHA, ROSA);
    for c := 0 to High(Dados.Colunas) do
    begin
      Texto := FormatarCelula(Dados.Tipos[c], Dados.Linhas[i][c]);
      Cor := TINTA;
      if Dados.Destacar[i] and (Dados.Colunas[c] = 'Diferenca') then
        Cor := VERMELHO;
      if Dados.Tipos[c] = tcClasse then
      begin
        if Texto = 'A' then
          Caixa(Canvas, Esquerda[c] + 6, Y + 5, Esquerda[c] + 32, Y + 25, AMBAR)
        else if Texto = 'B' then
          Caixa(Canvas, Esquerda[c] + 6, Y + 5, Esquerda[c] + 32, Y + 25, LINHA)
        else
          Caixa(Canvas, Esquerda[c] + 6, Y + 5, Esquerda[c] + 32, Y + 25, FUNDO);
        Escrever(Canvas, Esquerda[c] + 14, Y + 8, Texto, 13, TINTA, True);
      end
      else
        Celula(c, Y, Texto, Cor, Cor = VERMELHO);
    end;
    Inc(Y, ALT_LINHA);
    Caixa(Canvas, MARGEM, Y - 1, Largura - MARGEM, Y, LINHA);
  end;

  Caixa(Canvas, MARGEM, Y - 1, Largura - MARGEM, Y + 1, TINTA);
  Soma := 0;
  for c := 0 to High(Dados.Colunas) do
    if Dados.Totalizar[c] then
      Inc(Soma);
  if Soma = 0 then
    Exit;
  for c := 0 to High(Dados.Colunas) do
    if Dados.Totalizar[c] then
    begin
      Total.Numero := 0;
      for i := 0 to High(Dados.Linhas) do
        Total.Numero := Total.Numero + Dados.Linhas[i][c].Numero;
      Celula(c, Y + 2, FormatarCelula(Dados.Tipos[c], Total), TINTA, True);
    end;
  if not Dados.Totalizar[0] then
    Escrever(Canvas, MARGEM + 8, Y + 10, 'Total', 13, TINTA, True);
end;

procedure DesenharFolha(Canvas: TCanvas; Largura: Integer; const Dados: TDadosRelatorio);
var
  i, Y, X, Passo: Integer;
  Cor: TColor;
begin
  Caixa(Canvas, 0, 0, Largura, AlturaFolha(Dados), clWhite);
  Caixa(Canvas, 0, 0, Largura, 6, PETROLEO);

  Escrever(Canvas, MARGEM, 26, Dados.Titulo, 26, TINTA, True);
  Escrever(Canvas, MARGEM, 60, Dados.Descricao, 13, CINZA);
  Escrever(Canvas, Largura - MARGEM, 30, 'Comercial Serrana', 14, TINTA, True, True);
  Escrever(Canvas, Largura - MARGEM, 52, 'Emitido em ' + FormatDateTime('dd/mm/yyyy hh:nn', Now), 12, CINZA, False, True);
  Caixa(Canvas, MARGEM, ALT_CABECALHO - 1, Largura - MARGEM, ALT_CABECALHO, LINHA);

  if Length(Dados.Resumos) > 0 then
  begin
    Passo := (Largura - 2 * MARGEM) div Max(3, Length(Dados.Resumos));
    for i := 0 to High(Dados.Resumos) do
    begin
      X := MARGEM + i * Passo;
      if i > 0 then
        Caixa(Canvas, X - 18, ALT_CABECALHO + 18, X - 17, ALT_CABECALHO + 68, LINHA);
      if Dados.Resumos[i].Alerta then
        Cor := VERMELHO
      else
        Cor := TINTA;
      Escrever(Canvas, X, ALT_CABECALHO + 16, Dados.Resumos[i].Valor, 26, Cor, True);
      Escrever(Canvas, X, ALT_CABECALHO + 52, Dados.Resumos[i].Legenda, 12, CINZA);
    end;
  end;

  Y := ALT_CABECALHO + ALT_RESUMO;
  Y := DesenharGrafico(Canvas, Y, Largura, Dados);
  DesenharTabela(Canvas, Y + 8, Largura, Dados);
end;

end.
