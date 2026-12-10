unit uBanco_Dados;

{$mode delphi}{$H+}

// Dados iniciais do banco: cadastros e primeiros pedidos (chamado por uBanco_Estrutura).

interface

uses
  SysUtils;

procedure InserirCadastros;
procedure InserirPedidos01a08;

implementation

uses
  uConexao;

// REGRA: grava os clientes e produtos iniciais com ids fixos.
procedure InserirClientesProdutos;
begin
  Executar('insert into clientes values(1,''Construtora Horizonte'',''11222333000144'',''SP'',''A'',20000)');
  Executar('insert into clientes values(2,''Mercado Boa Vista'',''22333444000155'',''RJ'',''B'',8000)');
  Executar('insert into clientes values(3,''Oficina do Joao'',''33444555000166'',''MG'',''C'',3000)');
  Executar('insert into clientes values(4,''Casa das Tintas'',''44555666000177'',''PR'',''A'',15000)');
  Executar('insert into clientes values(5,''Condominio Jardim'',''55666777000188'',''RJ'',''A'',5000)');
  Executar('insert into clientes values(6,''Consumidor final'',''00000000000000'',''SP'',''C'',100000)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(1,''Para' +
    'fuso sextavado cx'',25.0,400,50,14.2,''7890000000001'',1,1)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(2,''Cabo' +
    ' eletrico 100m'',189.9,60,10,131.0,''7890000000002'',2,2)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(3,''Fura' +
    'deira 650W'',250.0,25,5,158.0,''7890000000003'',5,3)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(4,''Tint' +
    'a acrilica 18L'',329.9,40,8,241.0,''7890000000004'',4,4)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(5,''Torn' +
    'eira cromada'',79.99,120,20,47.5,''7890000000005'',3,5)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(6,''Disj' +
    'untor 40A'',33.33,3,15,19.9,''7890000000006'',2,2)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(7,''Mang' +
    'ueira jardim 30m'',89.9,18,4,52.0,''7890000000007'',3,5)');
end;

// REGRA: grava fornecedores, vendedores, transportadoras, categorias e marcas iniciais.
procedure InserirParceiros;
begin
  Executar('insert into fornecedores(nome,documento,telefone,email) values(''Atacado Central'',''10111222000133'',''1' +
    '133334444'',''vendas@atacadocentral.exemplo'')');
  Executar('insert into fornecedores(nome,documento,telefone,email) values(''Distribuidora Norte'',''20111222000144' +
    ''',''2122223333'',''pedidos@dnorte.exemplo'')');
  Executar('insert into fornecedores(nome,documento,telefone,email) values(''Metalúrgica Aliança'',''30111222000155' +
    ''',''3135556666'',''contato@alianca.exemplo'')');
  Executar('insert into vendedores(nome,comissao,telefone,loja_id) values(''Ana Souza'',3,''11911110000'',1)');
  Executar('insert into vendedores(nome,comissao,telefone,loja_id) values(''Bruno Lima'',2.5,''11922220000'',1)');
  Executar('insert into vendedores(nome,comissao,telefone,loja_id) values(''Carla Dias'',2,''11933330000'',2)');
  Executar('insert into transportadoras(nome,documento,prazo) values(''Rápido Sul'',''40111222000166'',3)');
  Executar('insert into transportadoras(nome,documento,prazo) values(''Expresso Minas'',''50111222000177'',5)');
  Executar('insert into categorias(nome,margem) values(''Ferragens'',40)');
  Executar('insert into categorias(nome,margem) values(''Elétrica'',35)');
  Executar('insert into categorias(nome,margem) values(''Hidráulica'',38)');
  Executar('insert into categorias(nome,margem) values(''Tintas'',30)');
  Executar('insert into categorias(nome,margem) values(''Ferramentas'',45)');
  Executar('insert into marcas(nome) values(''Fixtop'')');
  Executar('insert into marcas(nome) values(''Voltz'')');
  Executar('insert into marcas(nome) values(''Brava'')');
  Executar('insert into marcas(nome) values(''Corais do Sul'')');
  Executar('insert into marcas(nome) values(''Hidromax'')');
end;

// REGRA: grava unidades, formas e condicoes de pagamento, cidades, bancos, lojas e caixas.
procedure InserirTabelasApoio;
begin
  Executar('insert into unidades(nome,descricao) values(''UN'',''Unidade'')');
  Executar('insert into unidades(nome,descricao) values(''CX'',''Caixa'')');
  Executar('insert into unidades(nome,descricao) values(''KG'',''Quilo'')');
  Executar('insert into unidades(nome,descricao) values(''MT'',''Metro'')');
  Executar('insert into formas_pagamento(nome,taxa) values(''Boleto'',1.2)');
  Executar('insert into formas_pagamento(nome,taxa) values(''Pix'',0)');
  Executar('insert into formas_pagamento(nome,taxa) values(''Cartão'',3.1)');
  Executar('insert into formas_pagamento(nome,taxa) values(''Dinheiro'',0)');
  Executar('insert into condicoes(nome,parcelas,dias) values(''À vista'',1,0)');
  Executar('insert into condicoes(nome,parcelas,dias) values(''30 dias'',1,30)');
  Executar('insert into condicoes(nome,parcelas,dias) values(''30/60/90'',3,30)');
  Executar('insert into cidades(nome,uf) values(''Santos'',''SP'')');
  Executar('insert into cidades(nome,uf) values(''Niterói'',''RJ'')');
  Executar('insert into cidades(nome,uf) values(''Contagem'',''MG'')');
  Executar('insert into cidades(nome,uf) values(''Londrina'',''PR'')');
  Executar('insert into bancos(nome,agencia,conta) values(''Banco do Vale'',''0012'',''44551-2'')');
  Executar('insert into bancos(nome,agencia,conta) values(''Cooperativa Serra'',''3301'',''9087-0'')');
  Executar('insert into lojas(nome,cidade_id,documento) values(''Matriz Centro'',1,''11999888000100'')');
  Executar('insert into lojas(nome,cidade_id,documento) values(''Filial Praia'',2,''11999888000283'')');
  Executar('insert into caixas(nome,loja_id,situacao) values(''Caixa 01'',1,''Aberto'')');
  Executar('insert into caixas(nome,loja_id,situacao) values(''Caixa 02'',1,''Fechado'')');
  Executar('insert into caixas(nome,loja_id,situacao) values(''Caixa praia'',2,''Fechado'')');
end;

// REGRA: grava funcionarios, centros de custo, campanhas, cupons, tabelas de preco, motivos, compras e devolucoes.
procedure InserirPessoasPromocoes;
begin
  Executar('insert into funcionarios(nome,cargo,salario,admissao,senha) values(''Davi Rocha'',''Balconista'',2200,''2022-03-01'',''1234'')');
  Executar('insert into funcionarios(nome,cargo,salario,admissao,senha) values(''Elisa Prado'',''Caixa'',2350,''2023-08-15'',''1234'')');
  Executar('insert into funcionarios(nome,cargo,salario,admissao,senha) values(''Fabio Melo'',''Estoquista'',2100,''2024-01-10'',''abc'')');
  Executar('insert into centros_custo(nome) values(''Loja'')');
  Executar('insert into centros_custo(nome) values(''Logística'')');
  Executar('insert into centros_custo(nome) values(''Administrativo'')');
  Executar('insert into campanhas(nome,produto_id,desconto,inicio,fim) values(''Semana da furadeira'',3,10,''2026-12-01'',''2026-12-07'')');
  Executar('insert into campanhas(nome,produto_id,desconto,inicio,fim) values(''Tinta de fim de ano'',4,6,''2026-12-10'',''2026-12-31'')');
  Executar('insert into cupons(nome,desconto,validade) values(''BEMVINDO'',5,''2026-12-31'')');
  Executar('insert into cupons(nome,desconto,validade) values(''OBRA10'',10,''2027-03-31'')');
  Executar('insert into tabelas_preco(nome,ajuste) values(''Varejo'',0)');
  Executar('insert into tabelas_preco(nome,ajuste) values(''Construtor'',-7)');
  Executar('insert into tabelas_preco(nome,ajuste) values(''Atacado'',-12)');
  Executar('insert into motivos(nome) values(''Defeito'')');
  Executar('insert into motivos(nome) values(''Produto errado'')');
  Executar('insert into motivos(nome) values(''Desistência'')');
  Executar('insert into compras(fornecedor_id,produto_id,data,qtd,custo) values(1,1,''2026-10-05'',200,14.2)');
  Executar('insert into compras(fornecedor_id,produto_id,data,qtd,custo) values(2,2,''2026-10-12'',40,131.0)');
  Executar('insert into compras(fornecedor_id,produto_id,data,qtd,custo) values(3,3,''2026-11-02'',15,158.0)');
  Executar('insert into compras(fornecedor_id,produto_id,data,qtd,custo) values(1,4,''2026-11-20'',20,241.0)');
  Executar('insert into devolucoes(pedido_id,produto_id,motivo_id,data,qtd) values(1,3,1,''2026-11-06'',1)');
end;

// REGRA: grava todos os cadastros iniciais na ordem original.
procedure InserirCadastros;
begin
  InserirClientesProdutos;
  InserirParceiros;
  InserirTabelasApoio;
  InserirPessoasPromocoes;
end;

// REGRA: grava os pedidos 1 a 4 com itens, movimentos e titulos.
procedure InserirPedidos01a04;
begin
  Executar('insert into pedidos values(1,1,''2026-09-02'',275.00,27.50,44.55,45.00,337.05,''FECHADO'',2,2)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(1,1,1,25.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-09-02'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(1,3,1,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-09-02'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(1,''2026-09-28'',337.05,1)');
  Executar('insert into pedidos values(2,2,''2026-09-05'',759.60,37.98,144.32,0.00,865.94,''FECHADO'',3,3)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(2,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-09-05'',2,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(2,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-09-05'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(2,''2026-09-28'',865.94,1)');
  Executar('insert into pedidos values(3,3,''2026-09-08'',775.00,0.00,139.50,0.00,914.50,''FECHADO'',1,4)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(3,3,3,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-09-08'',3,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(3,1,1,25.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-09-08'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(3,''2026-09-28'',914.50,1)');
  Executar('insert into pedidos values(4,4,''2026-09-11'',396.56,39.65,42.82,45.00,444.73,''FECHADO'',2,1)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(4,4,1,329.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(4,''2026-09-11'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(4,6,2,33.33)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(6,''2026-09-11'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(4,''2026-09-28'',444.73,1)');
end;

// REGRA: grava os pedidos 5 a 8 com itens, movimentos e titulos.
procedure InserirPedidos05a08;
begin
  Executar('insert into pedidos values(5,5,''2026-09-14'',239.97,23.99,43.19,45.00,304.17,''FECHADO'',3,2)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(5,5,2,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-09-14'',2,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(5,5,1,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-09-14'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(5,''2026-09-28'',304.17,1)');
  Executar('insert into pedidos values(6,3,''2026-09-17'',759.79,0.00,136.76,0.00,896.55,''FECHADO'',1,3)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(6,6,3,33.33)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(6,''2026-09-17'',3,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(6,4,2,329.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(4,''2026-09-17'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(6,''2026-09-28'',896.55,1)');
  Executar('insert into pedidos values(7,1,''2026-09-20'',275.00,27.50,44.55,45.00,337.05,''FECHADO'',2,4)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(7,1,1,25.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-09-20'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(7,3,1,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-09-20'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(7,''2026-09-28'',337.05,1)');
  Executar('insert into pedidos values(8,4,''2026-09-23'',759.60,75.96,82.03,0.00,765.67,''FECHADO'',3,1)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(8,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-09-23'',2,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(8,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-09-23'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(8,''2026-09-28'',765.67,1)');
end;

// REGRA: grava os pedidos 1 a 8 na ordem original.
procedure InserirPedidos01a08;
begin
  InserirPedidos01a04;
  InserirPedidos05a08;
end;

end.
