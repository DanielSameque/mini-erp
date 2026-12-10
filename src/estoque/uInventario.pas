unit uInventario;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

procedure AjustarInventario(ProdutoId: Integer; Contado: Double);

implementation

uses
  uConexao, uFormatacao, uLog;

procedure AjustarInventario(ProdutoId: Integer; Contado: Double);
var Anterior: string;
begin
  try
    Anterior := Valor('select estoque from produtos where id=' + IntToStr(ProdutoId));
    Executar('update produtos set estoque=' + NumeroSQL(Contado) + ' where id=' + IntToStr(ProdutoId));
  except
    on E: Exception do
    begin
      Registrar('AjustarInventario produto ' + IntToStr(ProdutoId) + ' falhou: ' + E.Message);
      raise;
    end;
  end;
end;

end.
