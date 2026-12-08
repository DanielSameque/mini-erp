unit uMovimento;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

procedure RegistrarMovimento(ProdutoId: Integer; Qtd: Double; const Tipo: string);
function SQLMovimentos: string;

implementation

uses
  uConexao, uFormatacao;

procedure RegistrarMovimento(ProdutoId: Integer; Qtd: Double; const Tipo: string);
begin
  Executar(Format('insert into movimentos(produto_id,data,qtd,tipo) values(%d,''%s'',%s,''%s'')',
    [ProdutoId, DataSQL(Date), NumeroSQL(Qtd), Tipo]));
end;

function SQLMovimentos: string;
begin
  Result := 'select m.data as "Data", p.nome as "Produto", m.qtd as "Qtd", m.tipo as "Tipo" from movimentos m join produtos p on p.id=m.produto_id order by m.id desc';
end;

end.
