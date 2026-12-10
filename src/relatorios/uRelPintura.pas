unit uRelPintura;

{$mode delphi}{$H+}

// Pecas de desenho da folha de relatorio: cores, medidas, texto, caixas e nomes de coluna.

interface

uses
  SysUtils, Graphics, uRelCatalogo;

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

// REGRA: escreve o texto sem fundo, no tamanho e cor pedidos; ADireita alinha o fim do texto em X.
procedure Escrever(Canvas: TCanvas; X, Y: Integer; const Texto: string; Tamanho: Integer; Cor: TColor;
  Negrito: Boolean = False; ADireita: Boolean = False);
// REGRA: pinta o retangulo cheio na cor pedida.
procedure Caixa(Canvas: TCanvas; X1, Y1, X2, Y2: Integer; Cor: TColor);
// REGRA: troca o nome tecnico da coluna pelo titulo acentuado (os demais ficam iguais).
function Titulo(const Coluna: string): string;
// REGRA: colunas numericas, de dinheiro e percentuais sao alinhadas a direita.
function ADireita(Tipo: TTipoColuna): Boolean;
// REGRA: largura relativa de cada coluna pelo nome (nomes 8, CNPJ 5, codigos curtos 2, demais 4).
function Peso(const Coluna: string): Integer;

implementation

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

end.
