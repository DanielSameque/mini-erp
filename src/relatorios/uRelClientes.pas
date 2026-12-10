unit uRelClientes;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes;

procedure RelatorioClientes(Saida: TStrings);

implementation

uses
  uRelLista, uCliente;

procedure RelatorioClientes(Saida: TStrings);
begin
  ListarConsulta(Saida, 'CLIENTES', SQLClientes(''));
end;

end.
