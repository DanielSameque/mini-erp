unit uBanco_Estrutura;

{$mode delphi}{$H+}

// Schema do banco; os dados iniciais ficam em uBanco_Dados e uBanco_Pedidos.

interface

uses
  SysUtils;

procedure CriarBanco;

implementation

uses
  uConexao, uBanco_Dados, uBanco_Pedidos;

// REGRA: cria as tabelas de clientes, pedidos e movimentacao, na ordem original.
procedure CriarTabelasMovimento;
begin
  Executar('create table clientes(id integer primary key, nome text, documento text, uf text, tipo text, limite real)');
  Executar('create table pedidos(id integer primary key, cliente_id integer, data text, subtotal real, desconto ' +
    'real, imposto real, frete real, total real, status text, vendedor_id integer, forma_id integer)');
  Executar('create table itens(id integer primary key, pedido_id integer, produto_id integer, qtd real, preco real)');
  Executar('create table receber(id integer primary key, pedido_id integer, vencimento text, valor real, pago integer)');
  Executar('create table movimentos(id integer primary key, produto_id integer, data text, qtd real, tipo text)');
  Executar('create table notas(id integer primary key, pedido_id integer, numero integer, valor real, icms real)');
  Executar('create table compras(id integer primary key, fornecedor_id integer, produto_id integer, data text, q' +
    'td real, custo real)');
  Executar('create table devolucoes(id integer primary key, pedido_id integer, produto_id integer, motivo_id int' +
    'eger, data text, qtd real)');
  Executar('create table produtos(id integer primary key, nome text, preco real, estoque real, minimo real, cust' +
    'o real, codigo text, categoria_id integer, marca_id integer)');
end;

// REGRA: cria as tabelas de cadastros auxiliares e contas a pagar, na ordem original.
procedure CriarTabelasCadastro;
begin
  Executar('create table fornecedores(id integer primary key, nome text, documento text, telefone text, email text)');
  Executar('create table vendedores(id integer primary key, nome text, comissao real, telefone text, loja_id integer)');
  Executar('create table transportadoras(id integer primary key, nome text, documento text, prazo real)');
  Executar('create table categorias(id integer primary key, nome text, margem real)');
  Executar('create table marcas(id integer primary key, nome text)');
  Executar('create table unidades(id integer primary key, nome text, descricao text)');
  Executar('create table formas_pagamento(id integer primary key, nome text, taxa real)');
  Executar('create table condicoes(id integer primary key, nome text, parcelas real, dias real)');
  Executar('create table cidades(id integer primary key, nome text, uf text)');
  Executar('create table bancos(id integer primary key, nome text, agencia text, conta text)');
  Executar('create table lojas(id integer primary key, nome text, cidade_id integer, documento text)');
  Executar('create table caixas(id integer primary key, nome text, loja_id integer, situacao text)');
  Executar('create table funcionarios(id integer primary key, nome text, cargo text, salario real, admissao text, senha text)');
  Executar('create table centros_custo(id integer primary key, nome text)');
  Executar('create table campanhas(id integer primary key, nome text, produto_id integer, desconto real, inicio text, fim text)');
  Executar('create table cupons(id integer primary key, nome text, desconto real, validade text)');
  Executar('create table tabelas_preco(id integer primary key, nome text, ajuste real)');
  Executar('create table motivos(id integer primary key, nome text)');
  Executar('create table pagar(id integer primary key, fornecedor text, vencimento text, valor real, pago text)');
end;

// REGRA: cria o schema e grava os dados iniciais sempre com os mesmos comandos e na mesma ordem.
procedure CriarBanco;
begin
  CriarTabelasMovimento;
  CriarTabelasCadastro;
  InserirCadastros;
  InserirPedidos01a08;
  InserirPedidos09a29;
end;

end.
