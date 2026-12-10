unit uValidaTela;

{$mode delphi}{$H+}

// Validacao da entrada das telas: le o campo e recusa com mensagem quando o valor nao serve.

interface

uses
  SysUtils, StdCtrls, Dialogs;

// REGRA: so devolve True quando o combo tem item selecionado; senao mostra a mensagem.
function ComboSelecionado(Combo: TComboBox; const Mensagem: string): Boolean;
// REGRA: so aceita quantidade numerica maior que zero; senao mostra mensagem e devolve False.
function LerQtdPositiva(Campo: TEdit; out Qtd: Double): Boolean;

implementation

function ComboSelecionado(Combo: TComboBox; const Mensagem: string): Boolean;
begin
  Result := Combo.ItemIndex >= 0;
  if not Result then
    ShowMessage(Mensagem);
end;

function LerQtdPositiva(Campo: TEdit; out Qtd: Double): Boolean;
begin
  Qtd := StrToFloatDef(Campo.Text, 0);
  Result := Qtd > 0;
  if not Result then
    ShowMessage('Quantidade invalida: informe um numero maior que zero.');
end;

end.
