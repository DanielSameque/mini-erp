unit uCombos;

{$mode delphi}{$H+}

interface

uses
  SysUtils, StdCtrls, SQLDB;

procedure CarregarCombo(Combo: TComboBox; const SQL: string);
function IdDoCombo(Combo: TComboBox): Integer;
procedure SelecionarCombo(Combo: TComboBox; Id: Integer);

implementation

uses
  uConexao;

procedure CarregarCombo(Combo: TComboBox; const SQL: string);
var
  q: TSQLQuery;
begin
  Combo.Items.Clear;
  q := Consultar(SQL);
  try
    while not q.EOF do
    begin
      Combo.Items.AddObject(q.Fields[1].AsString, TObject(PtrInt(q.Fields[0].AsInteger)));
      q.Next;
    end;
  finally
    q.Free;
  end;
  if Combo.Items.Count > 0 then
    Combo.ItemIndex := 0;
end;

function IdDoCombo(Combo: TComboBox): Integer;
begin
  Result := 0;
  if Combo.ItemIndex >= 0 then
    Result := PtrInt(Combo.Items.Objects[Combo.ItemIndex]);
end;

procedure SelecionarCombo(Combo: TComboBox; Id: Integer);
var
  i: Integer;
begin
  Combo.ItemIndex := -1;
  for i := 0 to Combo.Items.Count - 1 do
    if PtrInt(Combo.Items.Objects[i]) = Id then
      Combo.ItemIndex := i;
end;

end.
