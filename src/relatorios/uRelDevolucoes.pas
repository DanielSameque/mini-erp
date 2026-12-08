unit uRelDevolucoes;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRelDevolucoes: string;

implementation

// Devoluções por motivo
function SQLRelDevolucoes: string;
begin
  Result := 'select m.nome as "Nome", count(d.id) as "Ocorrencias", coalesce(sum(d.qtd),0) as "Qtd" fro' +
    'm motivos m left join devolucoes d on d.motivo_id=m.id group by m.id order by 2 desc';
end;

end.
