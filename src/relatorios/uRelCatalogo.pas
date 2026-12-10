unit uRelCatalogo;

{$mode delphi}{$H+}

// Catalogo dos relatorios: de onde vem cada um e como deve ser apresentado.

interface

uses
  SysUtils, Classes, SQLDB;

type
  TTipoColuna = (tcTexto, tcNumero, tcDinheiro, tcPercentual, tcData, tcClasse);

  TCelula = record
    Texto: string;
    Numero: Double;
  end;

  TResumo = record
    Valor, Legenda: string;
    Alerta: Boolean;
  end;

  TDadosRelatorio = record
    Titulo, Descricao: string;
    Colunas: array of string;
    Tipos: array of TTipoColuna;
    Totalizar: array of Boolean;
    Linhas: array of array of TCelula;
    Destacar: array of Boolean;
    Resumos: array of TResumo;
    ColunaRotulo, ColunaGrafico: Integer;  // -1 = sem grafico
    TituloGrafico: string;
  end;

  TDefinicao = record
    Nome, Grupo, Descricao: string;
    Rotulo, Grafico, Somar: string;  // nomes de colunas
  end;

function QuantidadeRelatorios: Integer;
function NomeRelatorio(Indice: Integer): string;
function GrupoRelatorio(Indice: Integer): string;
function SQLRelatorio(Indice: Integer): string;
procedure MontarRelatorio(Indice: Integer; out Dados: TDadosRelatorio);
function FormatarCelula(Tipo: TTipoColuna; const Celula: TCelula): string;
// REGRA: definicao (nome, grupo, descricao, rotulo, grafico e colunas a somar) do relatorio Indice.
function DefinicaoRelatorio(Indice: Integer): TDefinicao;
// REGRA: acrescenta um resumo ao fim da lista, na ordem de chamada.
procedure NovoResumo(var Dados: TDadosRelatorio; const Valor, Legenda: string; Alerta: Boolean = False);
// REGRA: define as colunas pelo nome, com o tipo deduzido do nome e sem totalizar.
procedure DefinirColunas(var Dados: TDadosRelatorio; const Nomes: array of string);

implementation

uses
  uRelMontagem, uCliente, uContasReceber, uRelMaisVendidos, uRelVendasMes, uRelVendedor,
  uRelCategoria, uRelPagamento, uRelMargem, uRelSemGiro, uRelValorEstoque, uRelCompras, uRelFluxo,
  uRelInadimplencia, uRelDevolucoes;

const
  TOTAL_RELATORIOS = 16;
  DEFINICOES: array[0..TOTAL_RELATORIOS - 1] of TDefinicao = (
    (Nome: 'Conferência de vendas'; Grupo: 'Vendas'; Descricao: 'Total gravado em cada pedido comparado com o recalculado'; Rotulo: ''; Grafico: ''; Somar: ''),
    (Nome: 'Vendas por mês'; Grupo: 'Vendas'; Descricao: 'Pedidos fechados e ticket médio em cada mês'; Rotulo: 'Mes'; Grafico: 'Total'; Somar: 'Pedidos,Total'),
    (Nome: 'Vendas por vendedor'; Grupo: 'Vendas'; Descricao: 'Quanto cada um vendeu e a comissão devida'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Pedidos,Total,Comissao'),
    (Nome: 'Vendas por categoria'; Grupo: 'Vendas'; Descricao: 'Que linha de produto traz mais receita'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Qtd,Total'),
    (Nome: 'Formas de pagamento'; Grupo: 'Vendas'; Descricao: 'Como o cliente paga e quanto custam as taxas'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Pedidos,Total,Taxa paga'),
    (Nome: 'Curva ABC de produtos'; Grupo: 'Vendas'; Descricao: 'A concentra 80% da receita, B os 15% seguintes, C o restante'; Rotulo: 'Produto'; Grafico: 'Receita'; Somar: 'Receita'),
    (Nome: 'Reposição de estoque'; Grupo: 'Estoque'; Descricao: 'Produtos abaixo do mínimo e quanto comprar'; Rotulo: 'Produto'; Grafico: 'Comprar'; Somar: 'Comprar'),
    (Nome: 'Valor do estoque'; Grupo: 'Estoque'; Descricao: 'Dinheiro parado na loja, a custo e a preço de venda'; Rotulo: 'Produto'; Grafico: 'Valor'; Somar: 'Estoque,Custo,Valor'),
    (Nome: 'Margem por produto'; Grupo: 'Estoque'; Descricao: 'Da menor para a maior margem sobre o preço de venda'; Rotulo: 'Produto'; Grafico: 'Margem %'; Somar: ''),
    (Nome: 'Produtos sem giro'; Grupo: 'Estoque'; Descricao: 'Sem venda desde 1º de novembro'; Rotulo: 'Produto'; Grafico: 'Valor'; Somar: 'Estoque,Valor'),
    (Nome: 'Compras por fornecedor'; Grupo: 'Estoque'; Descricao: 'Volume comprado de cada fornecedor'; Rotulo: 'Fornecedor'; Grafico: 'Total'; Somar: 'Compras,Total'),
    (Nome: 'Devoluções por motivo'; Grupo: 'Estoque'; Descricao: 'Por que a mercadoria voltou'; Rotulo: 'Nome'; Grafico: 'Ocorrencias'; Somar: 'Ocorrencias,Qtd'),
    (Nome: 'Contas a receber'; Grupo: 'Financeiro'; Descricao: 'Títulos em aberto por vencimento'; Rotulo: ''; Grafico: ''; Somar: 'Valor'),
    (Nome: 'Fluxo de caixa previsto'; Grupo: 'Financeiro'; Descricao: 'Entradas e saídas em aberto, dia a dia'; Rotulo: ''; Grafico: ''; Somar: 'Entradas,Saidas'),
    (Nome: 'Títulos vencidos'; Grupo: 'Financeiro'; Descricao: 'O que já deveria ter sido recebido'; Rotulo: 'Cliente'; Grafico: 'Valor'; Somar: 'Valor'),
    (Nome: 'Carteira de clientes'; Grupo: 'Cadastros'; Descricao: 'Clientes, tipo de desconto e limite de crédito'; Rotulo: 'Nome'; Grafico: 'Limite'; Somar: 'Limite')
  );

function QuantidadeRelatorios: Integer;
begin
  Result := TOTAL_RELATORIOS;
end;

function NomeRelatorio(Indice: Integer): string;
begin
  Result := DEFINICOES[Indice].Nome;
end;

function GrupoRelatorio(Indice: Integer): string;
begin
  Result := DEFINICOES[Indice].Grupo;
end;

function DefinicaoRelatorio(Indice: Integer): TDefinicao;
begin
  Result := DEFINICOES[Indice];
end;

function SQLRelatorio(Indice: Integer): string;
begin
  case Indice of
    1: Result := SQLRelVendasMes;
    2: Result := SQLRelVendedor;
    3: Result := SQLRelCategoria;
    4: Result := SQLRelPagamento;
    5: Result := SQLRelMaisVendidos;
    6: Result := 'select nome as "Produto", estoque as "Saldo", minimo as "Minimo", minimo*2-estoque as "Comprar" ' +
         'from produtos where estoque < minimo order by 4 desc';
    7: Result := SQLRelValorEstoque;
    8: Result := SQLRelMargem;
    9: Result := SQLRelSemGiro;
    10: Result := SQLRelCompras;
    11: Result := SQLRelDevolucoes;
    12: Result := SQLReceber;
    13: Result := SQLRelFluxo;
    14: Result := SQLRelInadimplencia;
    15: Result := SQLClientes('');
  else
    Result := '';
  end;
end;

function TipoDaColuna(const Nome: string): TTipoColuna;
const
  DINHEIRO = ',Total,Receita,Custo,Valor,Preco,Comissao,Limite,Ticket medio,Taxa paga,Entradas,Saidas,';
  NUMERO = ',Qtd,Pedidos,Compras,Ocorrencias,Estoque,Saldo,Minimo,Comprar,';
begin
  if Pos(',' + Nome + ',', DINHEIRO) > 0 then Result := tcDinheiro
  else if Pos('%', Nome) > 0 then Result := tcPercentual
  else if Pos(',' + Nome + ',', NUMERO) > 0 then Result := tcNumero
  else if (Nome = 'Data') or (Nome = 'Vencimento') then Result := tcData
  else if Nome = 'Classe' then Result := tcClasse
  else Result := tcTexto;
end;

function FormatarCelula(Tipo: TTipoColuna; const Celula: TCelula): string;
begin
  case Tipo of
    tcDinheiro: Result := FormatFloat('"R$ "#,##0.00;"-R$ "#,##0.00', Celula.Numero);
    tcNumero: Result := FormatFloat('#,##0.##', Celula.Numero);
    tcPercentual: Result := FormatFloat('0.0', Celula.Numero) + '%';
    tcData:
      if Length(Celula.Texto) = 10 then
        Result := Copy(Celula.Texto, 9, 2) + '/' + Copy(Celula.Texto, 6, 2) + '/' + Copy(Celula.Texto, 1, 4)
      else
        Result := Celula.Texto;
  else
    Result := Celula.Texto;
    // mes no formato aaaa-mm vira mm/aaaa
    if (Length(Result) = 7) and (Result[5] = '-') then
      Result := Copy(Result, 6, 2) + '/' + Copy(Result, 1, 4);
  end;
end;

procedure NovoResumo(var Dados: TDadosRelatorio; const Valor, Legenda: string; Alerta: Boolean = False);
var
  n: Integer;
begin
  n := Length(Dados.Resumos);
  SetLength(Dados.Resumos, n + 1);
  Dados.Resumos[n].Valor := Valor;
  Dados.Resumos[n].Legenda := Legenda;
  Dados.Resumos[n].Alerta := Alerta;
end;

procedure DefinirColunas(var Dados: TDadosRelatorio; const Nomes: array of string);
var
  i: Integer;
begin
  SetLength(Dados.Colunas, Length(Nomes));
  SetLength(Dados.Tipos, Length(Nomes));
  SetLength(Dados.Totalizar, Length(Nomes));
  for i := 0 to High(Nomes) do
  begin
    Dados.Colunas[i] := Nomes[i];
    Dados.Tipos[i] := TipoDaColuna(Nomes[i]);
    Dados.Totalizar[i] := False;
  end;
end;

procedure MontarRelatorio(Indice: Integer; out Dados: TDadosRelatorio);
begin
  Dados := Default(TDadosRelatorio);
  Dados.Titulo := DEFINICOES[Indice].Nome;
  Dados.Descricao := DEFINICOES[Indice].Descricao;
  Dados.ColunaRotulo := -1;
  Dados.ColunaGrafico := -1;
  if Indice = 0 then
    MontarConferencia(Dados)
  else
    MontarPorSQL(Indice, Dados);
end;

end.
