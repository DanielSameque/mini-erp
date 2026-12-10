unit uVeuModal;

{$mode delphi}{$H+}

// "Veu" escuro que cobre a janela principal enquanto uma tela modal esta aberta.

interface

uses
  Classes, Forms, Controls, Graphics;

// REGRA: cria o veu (preto, semitransparente, sem borda) uma unica vez; se Veu ja existe, nao faz nada.
procedure GarantirVeu(var Veu: TForm; Dono: TForm);
// REGRA: abre Janela em modal sobre o veu que cobre a area cliente do Dono; o veu some ao fechar.
procedure MostrarModalComVeu(Veu, Dono, Janela: TForm);

implementation

procedure GarantirVeu(var Veu: TForm; Dono: TForm);
begin
  if Veu <> nil then Exit;
  Veu := TForm.CreateNew(Dono);
  Veu.BorderStyle := bsNone;
  Veu.Color := clBlack;
  Veu.AlphaBlend := True;
  Veu.AlphaBlendValue := 120;
  Veu.PopupMode := pmExplicit;
  Veu.PopupParent := Dono;
end;

procedure MostrarModalComVeu(Veu, Dono, Janela: TForm);
var canto: TPoint;
begin
  canto := Dono.ClientToScreen(Point(0, 0));
  Veu.SetBounds(canto.X, canto.Y, Dono.ClientWidth, Dono.ClientHeight);
  Veu.Show;
  try
    Janela.PopupMode := pmExplicit;
    Janela.PopupParent := Veu;
    Janela.ShowModal;
  finally
    Veu.Hide;
  end;
end;

end.
