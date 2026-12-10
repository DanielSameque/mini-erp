program api;

// API web do Mini ERP: expoe o MESMO calculo de pedido da tela (src/vendas/uCalculoPedido.pas), separado por
// empresa (cabecalho X-Empresa). Console, sem LCL. Porta 8090. Regras: .claude/rules/api.md.

{$mode delphi}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils, Classes, fphttpapp, httpdefs, httproute, fpjson, jsonparser,
  uCalculoPedido;

const
  PORTA = 8090;

type
  // numero JSON de dinheiro: sempre duas casas e ponto decimal (o padrao do fpjson usa notacao cientifica)
  TJSONDinheiro = class(TJSONFloatNumber)
  protected
    function GetAsString: TJSONStringType; override;
  end;

var
  Empresas: TStringList;   // ids validos, lidos de empresas.json

// REGRA: escreve o valor com duas casas e ponto decimal (ex.: 1053.00), sem notacao cientifica.
function TJSONDinheiro.GetAsString: TJSONStringType;
var fs: TFormatSettings;
begin
  fs := DefaultFormatSettings;
  fs.DecimalSeparator := '.';
  Result := FormatFloat('0.00', AsFloat, fs);
end;

// REGRA: carrega os ids de empresa de empresas.json (ao lado do executavel); arquivo ausente ou invalido aborta.
procedure CarregarEmpresas;
var arq: TStringList; dados: TJSONData; lista: TJSONArray; i: Integer;
begin
  arq := TStringList.Create;
  try
    arq.LoadFromFile(ExtractFilePath(ParamStr(0)) + 'empresas.json');
    dados := GetJSON(arq.Text);
  finally
    arq.Free;
  end;
  try
    lista := (dados as TJSONObject).Arrays['empresas'];
    for i := 0 to lista.Count - 1 do
      Empresas.Add(LowerCase(lista.Objects[i].Strings['id']));
  finally
    dados.Free;
  end;
end;

// REGRA: valor em reais como numero JSON com duas casas e ponto decimal (ex.: 1053.00).
function Dinheiro(Valor: Double): TJSONData;
begin
  Result := TJSONDinheiro.Create(Valor);
end;

// REGRA: responde JSON com o codigo HTTP dado; o objeto e liberado aqui.
procedure Responder(AResponse: TResponse; Codigo: Integer; Corpo: TJSONObject);
begin
  try
    AResponse.Code := Codigo;
    AResponse.ContentType := 'application/json; charset=utf-8';
    AResponse.Content := Corpo.AsJSON;
    AResponse.SendContent;
  finally
    Corpo.Free;
  end;
end;

// REGRA: responde erro como {"erro": "..."} com o codigo HTTP dado.
procedure ResponderErro(AResponse: TResponse; Codigo: Integer; const Mensagem: string);
begin
  Responder(AResponse, Codigo, TJSONObject.Create(['erro', Mensagem]));
end;

// REGRA: toda rota exige X-Empresa: sem cabecalho responde 401, empresa fora de empresas.json responde 403.
function EmpresaDaRequisicao(ARequest: TRequest; AResponse: TResponse; out Empresa: string): Boolean;
begin
  Empresa := LowerCase(Trim(ARequest.GetCustomHeader('X-Empresa')));
  Result := False;
  if Empresa = '' then
    ResponderErro(AResponse, 401, 'cabecalho X-Empresa obrigatorio')
  else if Empresas.IndexOf(Empresa) < 0 then
    ResponderErro(AResponse, 403, 'empresa desconhecida')
  else
    Result := True;
end;

// REGRA: le uf, tipo e subtotal da query; subtotal tem que ser numero >= 0 (ponto decimal), uf com 2 letras.
function LerParametros(ARequest: TRequest; out UF, Tipo: string; out Subtotal: Double): Boolean;
var fs: TFormatSettings;
begin
  fs := DefaultFormatSettings;
  fs.DecimalSeparator := '.';
  UF := UpperCase(Trim(ARequest.QueryFields.Values['uf']));
  Tipo := UpperCase(Trim(ARequest.QueryFields.Values['tipo']));
  Result := (Length(UF) = 2) and (Tipo <> '') and
    TryStrToFloat(ARequest.QueryFields.Values['subtotal'], Subtotal, fs) and (Subtotal >= 0);
end;

// REGRA: GET /pedido/calcular devolve os totais da regra oficial (uCalculoPedido.CalcularTotais), sem copia-la.
procedure Calcular(ARequest: TRequest; AResponse: TResponse);
var empresa, uf, tipo: string; sub: Double; tot: TTotaisPedido; corpo: TJSONObject;
begin
  if not EmpresaDaRequisicao(ARequest, AResponse, empresa) then
    Exit;
  if not LerParametros(ARequest, uf, tipo, sub) then
  begin
    ResponderErro(AResponse, 400, 'parametros: uf (2 letras), tipo e subtotal (numero >= 0, ponto decimal)');
    Exit;
  end;
  tot := CalcularTotais(tipo, uf, sub);
  corpo := TJSONObject.Create;
  corpo.Add('empresa', empresa);
  corpo.Add('subtotal', Dinheiro(tot.Subtotal));
  corpo.Add('desconto', Dinheiro(tot.Desconto));
  corpo.Add('imposto', Dinheiro(tot.Imposto));
  corpo.Add('frete', Dinheiro(tot.Frete));
  corpo.Add('total', Dinheiro(tot.Total));
  Responder(AResponse, 200, corpo);
end;

// REGRA: qualquer outra rota tambem exige empresa valida antes de responder 404.
procedure NaoEncontrada(ARequest: TRequest; AResponse: TResponse);
var empresa: string;
begin
  if EmpresaDaRequisicao(ARequest, AResponse, empresa) then
    ResponderErro(AResponse, 404, 'rota inexistente');
end;

begin
  Empresas := TStringList.Create;
  try
    CarregarEmpresas;
    HTTPRouter.RegisterRoute('/pedido/calcular', rmGet, Calcular);
    HTTPRouter.RegisterRoute('/*', NaoEncontrada, True);
    Application.Port := PORTA;
    Application.Initialize;
    WriteLn('API do Mini ERP na porta ', PORTA, ' (Ctrl+C para parar)');
    Application.Run;
  finally
    Empresas.Free;
  end;
end.
