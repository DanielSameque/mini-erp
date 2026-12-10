unit uNotaFiscal;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

// REGRA: emite uma unica nota por pedido; se nao conseguir gravar devolve texto iniciado por 'ERRO', nunca finge sucesso.
function EmitirNota(PedidoId: Integer): string;

implementation

uses
  uConexao, uFuncoes, uFormatacao, uImpostos, uCFOP;

// REGRA: calcula e grava a nota do pedido e devolve o texto 'Nota N emitida. CFOP ...'; erros sobem como excecao.
function GravarNota(PedidoId: Integer): string;
var total, icms: Double; num: Integer; cfop: string;
begin
  total := CalculaNota(PedidoId, icms);
  num := ProximoId('notas') + 1000;
  // CFOP antes de gravar: se a UF de origem ou do cliente faltar, nada e gravado
  cfop := CFOPVenda(UFEmpresa, PegaUF(StrToInt(ValorP('select cliente_id from pedidos where id=:id', [PedidoId]))));
  Executar('insert into notas(pedido_id,numero,valor,icms) values(' + IntToStr(PedidoId) + ',' +
    IntToStr(num) + ',' + NumeroSQL(total) + ',' + NumeroSQL(icms) + ')');
  Result := 'Nota ' + IntToStr(num) + ' emitida. CFOP ' + cfop +
    ' - Valor da operacao: ' + Formata1(total) + ' - ICMS: ' + Formata1(icms);
end;

function EmitirNota(PedidoId: Integer): string;
begin
  try
    if ValorP('select count(*) from notas where pedido_id=:pedido', [PedidoId]) <> '0' then
      Result := 'ERRO: o pedido ' + IntToStr(PedidoId) + ' ja tem nota emitida.'
    else
      Result := GravarNota(PedidoId);
  except
    on E: Exception do
      Result := 'ERRO: nota nao emitida - ' + E.Message;
  end;
end;

end.
