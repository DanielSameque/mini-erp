program testes;
// Motor dos testes de caracterização. Os casos ficam em casos.inc.
// Cada caso grava o que o sistema FAZ HOJE; o resultado é comparado com esperado.txt.
{$mode delphi}{$H+}
uses
  cthreads, cwstring, Interfaces, Forms, SysUtils, Classes,
  uConfig, uConexao, uFrmPedido, uNotaFiscal, uRelVendas, uCliente, uProduto;

var
  Saida: TStringList;

procedure Nota(const Texto: string);
begin
  Saida.Add(Texto);
end;

// Fecha um pedido pela tela. Itens em pares: [produto, quantidade, produto, quantidade...]
procedure Pedido(const Caso: string; ClienteId: Integer; const Itens: array of Integer);
var
  i, p: Integer;
  Linha: string;
begin
  FrmPedido.FormShow(nil);
  for i := 0 to FrmPedido.cboCliente.Items.Count - 1 do
    if PtrInt(FrmPedido.cboCliente.Items.Objects[i]) = ClienteId then
      FrmPedido.cboCliente.ItemIndex := i;
  i := 0;
  while i < High(Itens) do
  begin
    for p := 0 to FrmPedido.cboProduto.Items.Count - 1 do
      if PtrInt(FrmPedido.cboProduto.Items.Objects[p]) = Itens[i] then
        FrmPedido.cboProduto.ItemIndex := p;
    FrmPedido.edtQtd.Text := IntToStr(Itens[i + 1]);
    FrmPedido.btnAddClick(nil);
    Inc(i, 2);
  end;
  FrmPedido.btnFecharClick(nil);
  Linha := '';
  for i := 1 to FrmPedido.memTotais.Lines.Count - 1 do
    Linha := Linha + Trim(FrmPedido.memTotais.Lines[i]) + ' | ';
  Nota(Caso + ' | tela: ' + Linha);
  FrmPedido.btnNotaClick(nil);
  Nota(Caso + ' | nota: ' + FrmPedido.memTotais.Lines[FrmPedido.memTotais.Lines.Count - 1]);
end;

procedure Conferencia(const Caso: string; Quantos: Integer);
var
  r: TStringList;
  i: Integer;
begin
  r := TStringList.Create;
  RelatorioVendas(r);
  for i := 2 to 1 + Quantos do
    Nota(Caso + ' | relatorio: ' + r[i]);
  r.Free;
end;

var
  Atual, Esperado: string;
  Lista: TStringList;
  i, Falhas: Integer;
begin
  Application.Initialize;
  DeleteFile(PastaDados + 'erp.db');   // banco novo, só dos testes
  Conectar;
  Application.CreateForm(TFrmPedido, FrmPedido);
  Saida := TStringList.Create;
  try
    {$I casos.inc}
  except
    on e: Exception do
    begin
      writeln('ERRO no caso: ', e.Message);
      Halt(2);
    end;
  end;
  Atual := ExtractFilePath(ParamStr(0)) + 'atual.txt';
  Esperado := ExtractFilePath(ParamStr(0)) + 'esperado.txt';
  Saida.SaveToFile(Atual);
  if not FileExists(Esperado) then
  begin
    Saida.SaveToFile(Esperado);
    writeln('Comportamento atual congelado: ', Saida.Count, ' verificações gravadas em testes/esperado.txt');
    Halt(0);
  end;
  Lista := TStringList.Create;
  Lista.LoadFromFile(Esperado);
  Falhas := 0;
  for i := 0 to Saida.Count - 1 do
    if (i >= Lista.Count) or (Lista[i] <> Saida[i]) then
    begin
      Inc(Falhas);
      writeln('MUDOU  era:   ', Lista.Strings[i]);
      writeln('       agora: ', Saida[i]);
    end;
  if Falhas + Abs(Lista.Count - Saida.Count) = 0 then
    writeln('OK: ', Saida.Count, ' verificações iguais ao comportamento congelado')
  else
  begin
    writeln('FALHOU: ', Falhas, ' diferença(s)');
    Halt(1);
  end;
end.
