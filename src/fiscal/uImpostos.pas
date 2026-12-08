unit uImpostos;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

// cálculo usado pela nota fiscal
function CalculaNota(PedidoId: Integer; var ICMS: Double): Double;

implementation

uses
  uConexao, uFuncoes;

function CalculaNota(PedidoId: Integer; var ICMS: Double): Double;
var q: TSQLQuery; sub, desc: Double; cli: Integer; uf, tipo: string;
begin
  q := Consultar('select cliente_id from pedidos where id=' + IntToStr(PedidoId));
  cli := q.Fields[0].AsInteger;
  q.Free;
  uf := PegaUF(cli);
  tipo := PegaTipo(cli);
  sub := 0;
  q := Consultar('select qtd, preco from itens where pedido_id=' + IntToStr(PedidoId));
  while not q.EOF do
  begin
    sub := sub + q.Fields[0].AsFloat * q.Fields[1].AsFloat;
    q.Next;
  end;
  q.Free;
  // desconto só para cliente A (será que está certo?)
  desc := 0;
  if tipo = 'A' then
  begin
    desc := sub * 0.10;
    if sub > 1000 then desc := sub * 0.13;
  end;
  // ICMS calculado sobre o valor cheio
  ICMS := sub * Aliquota(uf);
  Result := sub - desc + ICMS;
end;

end.
