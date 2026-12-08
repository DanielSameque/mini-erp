unit uInventario;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

procedure AjustarInventario(ProdutoId: Integer; Contado: Double);

implementation

uses
  uGlobais, uConexao, uFormatacao;

procedure AjustarInventario(ProdutoId: Integer; Contado: Double);
begin
  try
    gAux := Valor('select estoque from produtos where id=' + IntToStr(ProdutoId));
    Executar('update produtos set estoque=' + NumeroSQL(Contado) + ' where id=' + IntToStr(ProdutoId));
  except
  end;
end;

end.
