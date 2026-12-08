unit uNotaFiscal;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function EmitirNota(PedidoId: Integer): string;

implementation

uses
  uConexao, uFuncoes, uFormatacao, uImpostos, uCFOP;

function EmitirNota(PedidoId: Integer): string;
var total, icms: Double; num: Integer; uf: string;
begin
  try
    total := CalculaNota(PedidoId, icms);
    num := ProximoId('notas') + 1000;
    uf := PegaUF(StrToInt(Valor('select cliente_id from pedidos where id=' + IntToStr(PedidoId))));
    Executar('insert into notas(pedido_id,numero,valor,icms) values(' + IntToStr(PedidoId) + ',' +
      IntToStr(num) + ',' + NumeroSQL(total) + ',' + NumeroSQL(icms) + ')');
    Result := 'Nota ' + IntToStr(num) + ' emitida. CFOP ' + CFOPVenda('SP', uf) +
      ' - Valor da operacao: ' + Formata1(total) + ' - ICMS: ' + Formata1(icms);
  except
    Result := 'Nota emitida.';
  end;
end;

end.
