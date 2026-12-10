// Casos de caracterização da área de pedido. Incluído por testes.lpr.
// Regra (src/telas/uFrmPedido.pas, btnFecharClick): desconto A 10%, B 5%, +3% se subtotal > 1000 (truncado);
// imposto SP 18%, RJ 20%, MG 18%, demais 12% (truncado); frete 45 se (subtotal - desconto) < 500.
// Dados iniciais (src/comum/uBanco_Estrutura.pas): clientes 1 A/SP, 2 B/RJ, 3 C/MG, 4 A/PR, 5 A/RJ, 6 C/SP;
// preços: 1=25,00  2=189,90  3=250,00  4=329,90  5=79,99  6=33,33  7=89,90.
// Nenhum caso passa do limite de crédito nem do estoque (isso abriria caixa de mensagem).

Pedido('tipo C, SP, subtotal 475 abaixo de 500: paga frete', 6, [1, 19]);
Pedido('tipo C, MG, subtotal exato 500: sem frete', 3, [3, 2]);
Pedido('tipo A, SP, subtotal exato 1000: sem os 3% extras', 1, [1, 40]);
Pedido('tipo B, RJ, subtotal 1069,69 acima de 1000: 5%+3%, duas linhas', 2, [4, 3, 5, 1]);
Pedido('tipo A, PR (outra UF, 12%), subtotal 550 mas 495 com desconto: paga frete', 4, [1, 22]);
Pedido('tipo A, RJ, centavos truncados no desconto e no imposto', 5, [2, 3, 6, 1]);
Pedido('tipo C, SP, segundo pedido do cliente, acima de 1000: só os 3%', 6, [3, 5, 7, 2]);

Conferencia('conferência depois dos 7 pedidos', 7);
