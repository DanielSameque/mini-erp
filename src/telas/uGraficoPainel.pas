unit uGraficoPainel;

{$mode delphi}{$H+}

// Grafico de barras do painel inicial: total dos ultimos 12 pedidos (o mais recente em destaque).

interface

uses
  SysUtils, Graphics, ExtCtrls;

// REGRA: desenha no PaintBox uma barra por pedido (ate 12, do mais antigo ao mais novo); sem pedidos, nao desenha.
procedure DesenharGraficoPedidos(Pb: TPaintBox);

implementation

uses
  SQLDB, uConexao;

type
  TBarras = record
    N: Integer;
    Maximo: Double;
    Valores: array[0..11] of Double;
    Nomes: array[0..11] of string;
  end;

// REGRA: le os ultimos 12 pedidos em ordem de id; o maximo nunca fica abaixo de 1.
function LerBarras: TBarras;
var q: TSQLQuery;
begin
  Result.N := 0; Result.Maximo := 1;
  q := Consultar('select id, total from (select id, total from pedidos order by id desc limit 12) order by id');
  while not q.EOF do
  begin
    Result.Nomes[Result.N] := 'Pedido ' + q.Fields[0].AsString;
    Result.Valores[Result.N] := q.Fields[1].AsFloat;
    if Result.Valores[Result.N] > Result.Maximo then Result.Maximo := Result.Valores[Result.N];
    Inc(Result.N);
    q.Next;
  end;
  q.Free;
end;

// REGRA: desenha uma barra com o valor em cima e o nome embaixo; a ultima barra vai na cor de destaque.
procedure DesenharBarra(C: TCanvas; const B: TBarras; i, x, larg, base: Integer);
var h: Integer; s: string;
begin
  h := Round((base - 24) * B.Valores[i] / B.Maximo);
  C.Pen.Style := psClear;
  C.Brush.Style := bsSolid;
  if i = B.N - 1 then C.Brush.Color := $001CA6EA else C.Brush.Color := $00534012;
  C.Rectangle(x, base - h, x + larg, base);
  C.Pen.Style := psSolid;
  C.Brush.Style := bsClear;
  C.Font.Color := $002C261B;
  s := FormatFloat('#,##0', B.Valores[i]);
  C.TextOut(x + (larg - C.TextWidth(s)) div 2, base - h - 18, s);
  C.Font.Color := $007D7566;
  C.TextOut(x + (larg - C.TextWidth(B.Nomes[i])) div 2, base + 5, B.Nomes[i]);
end;

procedure DesenharGraficoPedidos(Pb: TPaintBox);
var B: TBarras; i, larg, passo, base: Integer;
begin
  B := LerBarras;
  if B.N = 0 then Exit;
  Pb.Canvas.Font.Height := -12;
  base := Pb.Height - 22;
  passo := Pb.Width div B.N;
  larg := passo * 6 div 10;
  Pb.Canvas.Pen.Color := $00E3E0D9;
  Pb.Canvas.Line(0, base, Pb.Width, base);
  for i := 0 to B.N - 1 do
    DesenharBarra(Pb.Canvas, B, i, i * passo + (passo - larg) div 2, larg, base);
end;

end.
