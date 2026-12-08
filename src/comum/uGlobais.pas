unit uGlobais;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

var
  gUsuario: string;
  gClienteAtual: Integer;
  gPedidoAtual: Integer;
  gTotal: Double;
  gDesconto: Double;
  gImposto: Double;
  gFrete: Double;
  gUF: string;
  gTipoCliente: string;
  gAux: string;
  gAux2: string;
  gFlag: Boolean;

implementation

// variaveis usadas pelo sistema inteiro

initialization
  gUsuario := 'ADMIN';

end.
