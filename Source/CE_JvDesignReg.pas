unit CE_JvDesignReg;

// CubicAdventurer: design-time registration of the only two JVCL components
// the forms actually use -- TJvTrayIcon (Main.dfm) and TJvInspector (the
// advanced options page).
//
// The full upstream JVCL design packages are deliberately NOT used: they pull
// in the whole JVCL source tree (and the JCL design packages) only to register
// components this project does not place on any form. This small package
// registers just those two, compiled from the vendored JVCL/JCL runtime
// subset, so nothing has to be downloaded from GetIt and no IDE library paths
// have to be set by hand.
//
// Compiled only into the design package CE_JvDesign.dpk, never into the exe
// (the exe compiles JvTrayIcon/JvInspector from source like any other unit).

interface

procedure Register;

implementation

uses
  Classes, JvTrayIcon, JvInspector;

{-------------------------------------------------------------------------------
  Register the two JVCL components on the IDE's JVCL palette page.
-------------------------------------------------------------------------------}
procedure Register;
begin
  RegisterComponents('JVCL', [TJvTrayIcon, TJvInspector]);
end;

end.
