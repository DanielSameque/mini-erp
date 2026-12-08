unit uFuncoes;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function Formata1(v: Double): string;
function Formata2(v: Double): string;
function Formata3(v: Double): string;
function Formata4(v: Double): string;
function BuscaCliente(Nome: string): Integer;
function NomeCliente(Id: Integer): string;
function PegaUF(Id: Integer): string;
function PegaTipo(Id: Integer): string;
function PrecoProduto(Id: Integer): Double;
function TemEstoque(Id: Integer; Qtd: Double): Boolean;
procedure BaixaEstoque(Id: Integer; Qtd: Double);
function ProximoId(Tabela: string): Integer;
function Aliquota(UF: string): Double;
function LimiteDisponivel(Id: Integer): Double;
function Processa(Tipo: Integer; Id: Integer; Valor: Double): Double;

implementation

uses
  uGlobais, uConexao, uFormatacao;

function Formata1(v: Double): string;
begin
  gAux := FormatFloat('0.00', v);
  gAux := StringReplace(gAux, '.', ',', [rfReplaceAll]);
  Result := 'R$ ' + gAux;
end;

function Formata2(v: Double): string;
begin
  gAux := FormatFloat('0.00', v);
  gAux := StringReplace(gAux, '.', ',', [rfReplaceAll]);
  Result := 'R$' + gAux;
end;

function Formata3(v: Double): string;
begin
  gAux := FormatFloat('0.00', v);
  gAux := StringReplace(gAux, '.', ',', [rfReplaceAll]);
  Result := '' + gAux;
end;

function Formata4(v: Double): string;
begin
  gAux := FormatFloat('0.00', v);
  gAux := StringReplace(gAux, '.', ',', [rfReplaceAll]);
  Result := 'BRL ' + gAux;
end;

function BuscaCliente(Nome: string): Integer;
begin
  // busca o código pelo nome (não mexer!)
  gAux := Valor('select id from clientes where nome like ''%' + Nome + '%''');
  Result := StrToIntDef(gAux, 0);
end;

function NomeCliente(Id: Integer): string;
begin
  try
    Result := Valor('select nome from clientes where id=' + IntToStr(Id));
  except
  end;
end;

function PegaUF(Id: Integer): string;
begin
  gUF := Valor('select uf from clientes where id=' + IntToStr(Id));
  Result := gUF;
end;

function PegaTipo(Id: Integer): string;
begin
  gTipoCliente := Valor('select tipo from clientes where id=' + IntToStr(Id));
  Result := gTipoCliente;
end;

function PrecoProduto(Id: Integer): Double;
var q: TSQLQuery;
begin
  q := Consultar('select preco from produtos where id=' + IntToStr(Id));
  Result := q.Fields[0].AsFloat;
  q.Free;
end;

function TemEstoque(Id: Integer; Qtd: Double): Boolean;
var q: TSQLQuery;
begin
  q := Consultar('select estoque from produtos where id=' + IntToStr(Id));
  Result := q.Fields[0].AsFloat >= Qtd;
  q.Free;
end;

procedure BaixaEstoque(Id: Integer; Qtd: Double);
begin
  try
    Executar('update produtos set estoque = estoque - ' + NumeroSQL(Qtd) + ' where id=' + IntToStr(Id));
    Executar('insert into movimentos(produto_id,data,qtd,tipo) values(' + IntToStr(Id) + ',''' +
      DataSQL(Date) + ''',' + NumeroSQL(Qtd) + ',''S'')');
  except
  end;
end;

function ProximoId(Tabela: string): Integer;
begin
  Result := StrToIntDef(Valor('select max(id) from ' + Tabela), 0) + 1;
end;

function Aliquota(UF: string): Double;
begin
  if UF = 'SP' then Result := 0.18
  else if UF = 'RJ' then Result := 0.20
  else if UF = 'MG' then Result := 0.18
  else Result := 0.12;
end;

function LimiteDisponivel(Id: Integer): Double;
var q: TSQLQuery; lim, aberto: Double;
begin
  q := Consultar('select limite from clientes where id=' + IntToStr(Id));
  lim := q.Fields[0].AsFloat;
  q.Free;
  q := Consultar('select coalesce(sum(r.valor),0) from receber r, pedidos p where r.pedido_id=p.id and r.pago=0 and p.cliente_id=' + IntToStr(Id));
  aberto := q.Fields[0].AsFloat;
  q.Free;
  Result := lim - aberto;
end;

function Processa(Tipo: Integer; Id: Integer; Valor: Double): Double;
begin
  Result := 0;
  if Tipo = 1 then
  begin
    if Id > 0 then
    begin
      if PegaTipo(Id) = 'A' then
      begin
        if Valor > 1000 then Result := Valor * 0.13
        else Result := Valor * 0.10;
      end
      else
      begin
        if gTipoCliente = 'B' then
        begin
          if Valor > 1000 then Result := Valor * 0.08
          else Result := Valor * 0.05;
        end
        else
          if Valor > 1000 then Result := Valor * 0.03;
      end;
    end;
  end
  else if Tipo = 2 then
  begin
    if Id > 0 then
      Result := Valor * Aliquota(PegaUF(Id));
  end
  else if Tipo = 3 then
  begin
    if Valor < 500 then Result := 45 else Result := 0;
  end
  else if Tipo = 4 then
    Result := LimiteDisponivel(Id) - Valor
  else if Tipo = 5 then
    Result := PrecoProduto(Id) * Valor;
end;

end.
