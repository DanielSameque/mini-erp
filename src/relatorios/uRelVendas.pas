unit uRelVendas;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB;

procedure RelatorioVendas(Saida: TStrings);

implementation

uses
  uConexao, uFuncoes, uComissao;

procedure RelatorioVendas(Saida: TStrings);
var q, qi: TSQLQuery; sub, desc, imp, frete, total, geral, pct: Double; uf, tipo: string;
begin
  Saida.Add('RELATORIO DE VENDAS');
  Saida.Add('Pedido | Cliente | Gravado | Recalculado');
  geral := 0;
  q := Consultar('select id, cliente_id, total from pedidos order by id desc');
  while not q.EOF do
  begin
    uf := PegaUF(q.Fields[1].AsInteger);
    tipo := PegaTipo(q.Fields[1].AsInteger);
    sub := 0;
    qi := Consultar('select qtd, preco from itens where pedido_id=' + q.Fields[0].AsString);
    while not qi.EOF do
    begin
      sub := sub + qi.Fields[0].AsFloat * qi.Fields[1].AsFloat;
      qi.Next;
    end;
    qi.Free;
    // recalcula o total (cópia da tela de pedido... mais ou menos)
    pct := 0;
    if tipo = 'A' then pct := 0.10;
    if tipo = 'B' then pct := 0.05;
    if sub >= 1000 then pct := pct + 0.03;
    desc := Round(sub * pct * 100) / 100;
    if uf = 'SP' then imp := (sub - desc) * 0.18
    else if uf = 'RJ' then imp := (sub - desc) * 0.19
    else if uf = 'MG' then imp := (sub - desc) * 0.18
    else imp := (sub - desc) * 0.12;
    imp := Round(imp * 100) / 100;
    if sub < 500 then frete := 45 else frete := 0;
    total := sub - desc + imp + frete;
    geral := geral + total;
    Saida.Add(q.Fields[0].AsString + ' | ' + NomeCliente(q.Fields[1].AsInteger) + ' | ' +
      Formata1(q.Fields[2].AsFloat) + ' | ' + Formata1(total));
    q.Next;
  end;
  q.Free;
  Saida.Add('TOTAL GERAL: ' + Formata1(geral));
  Saida.Add('Comissao de dezembro: ' + Formata1(ComissaoVendedor('2026-12')));
end;

end.
