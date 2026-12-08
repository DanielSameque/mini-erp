unit uAparencia;

{$mode delphi}{$H+}
{$IFDEF DARWIN}{$modeswitch objectivec1}{$ENDIF}

interface

// O sistema foi desenhado em tema claro. No Mac em modo escuro os campos
// ficariam pretos, entao o tema claro e fixado pelo proprio programa.
procedure ForcarTemaClaro;

implementation

{$IFDEF DARWIN}
uses
  CocoaAll;

type
  TAparenciaCocoa = objcclass external name 'NSAppearance' (NSObject)
    class function appearanceNamed(Nome: NSString): id; message 'appearanceNamed:';
  end;

  TAplicacaoAparencia = objccategory external (NSApplication)
    procedure definirAparencia(Aparencia: id); message 'setAppearance:';
  end;
{$ENDIF}

procedure ForcarTemaClaro;
begin
{$IFDEF DARWIN}
  NSApplication.sharedApplication.definirAparencia(
    TAparenciaCocoa.appearanceNamed(NSSTR('NSAppearanceNameAqua')));
{$ENDIF}
end;

end.
