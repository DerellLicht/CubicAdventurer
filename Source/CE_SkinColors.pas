{*------------------------------------------------------------------------------
  CE_SkinColors.pas (CA-123)

  A skin file (.skn) can carry colors for the file list, in a section of its own:

    [CubicAdventurer]
    WindowColor=$0080A7B3
    WindowTextColor=$00000000

  They are the background and the text color of the file list (and, through the
  background, of the Folders tree). SpTBXLib ignores sections it does not know, so
  such a skin still loads everywhere. tools/3dc2skn.py writes them when it converts
  a 3D Color Changer scheme (its Window and Window Text colors).

  Options > Display has a check box, "Use colors from theme". When it is on and the
  current skin has both colors, they replace the file list's own background and text
  color while the skin is current. The colors chosen on Options > Display > File View
  are never changed, so turning the check box off, or choosing a skin without these
  colors, brings them back.

  Claude: the same section may also carry

    TabOverlap=0

  which keeps the line under the tabs unbroken below the selected tab. Without
  it the selected tab runs down into that line.

  This unit uses no other CubicAdventurer unit.
-------------------------------------------------------------------------------}
unit CE_SkinColors;

interface

uses
  Graphics;

var
  // Options > Display "Use colors from theme"; saved as UseSkinColors in the MainForm
  // settings section (TMainFormSettings).
  CE_UseSkinColors: Boolean = true;
  // True while the program is only trying skins to make preview pictures, so the file
  // views are not restyled for each one.
  CE_SkinColorsPaused: Boolean = false;
  // The theme chosen on Options > Display but not applied yet ('' when there is none), so
  // the "Use colors from theme" check box can already follow it.
  CE_PendingSkinName: string = '';

function CE_ReadSkinWindowColors(const ASkinFile: string; out ABackColor,
    ATextColor: TColor): Boolean;
function CE_ReadSkinTabOverlap(const ASkinFile: string): Boolean;

implementation

uses
  SysUtils, IniFiles;

var
  // the last file read, so the answer is not worked out again for every file view
  gCachedFile: string = '';
  gCachedAge: TDateTime = 0;
  gCachedFound: Boolean = false;
  gCachedBack: TColor = clDefault;
  gCachedText: TColor = clDefault;
  // Claude: the same kind of cache for TabOverlap
  gTabFile: string = '';
  gTabAge: TDateTime = 0;
  gTabOverlap: Boolean = true;

{*------------------------------------------------------------------------------
  Read WindowColor and WindowTextColor from the [CubicAdventurer] section of a skin
  file. Returns true only if the file exists and has both, each a valid color (a
  $00BBGGRR number or a Delphi color name) that is not clDefault or clNone. The
  outputs are clDefault when false is returned. A skin file that is not there (the
  built-in skins and Default have none) simply has no colors.
-------------------------------------------------------------------------------}
function CE_ReadSkinWindowColors(const ASkinFile: string; out ABackColor,
    ATextColor: TColor): Boolean;
var
  ini: TMemIniFile;
  backText, textText: string;
  age: TDateTime;
begin
  Result:= false;
  ABackColor:= clDefault;
  ATextColor:= clDefault;
  if (ASkinFile = '') or (not FileExists(ASkinFile)) then
  begin
    Exit;
  end;
  // (the TDateTime overload; the Integer one is deprecated)
  if not FileAge(ASkinFile, age) then
  begin
    Exit;
  end;
  if (ASkinFile = gCachedFile) and (age = gCachedAge) then
  begin
    ABackColor:= gCachedBack;
    ATextColor:= gCachedText;
    Result:= gCachedFound;
    Exit;
  end;

  gCachedFile:= ASkinFile;
  gCachedAge:= age;
  gCachedFound:= false;
  gCachedBack:= clDefault;
  gCachedText:= clDefault;
  try
    ini:= TMemIniFile.Create(ASkinFile);
    try
      backText:= Trim(ini.ReadString('CubicAdventurer', 'WindowColor', ''));
      textText:= Trim(ini.ReadString('CubicAdventurer', 'WindowTextColor', ''));
    finally
      ini.Free;
    end;
    if (backText <> '') and (textText <> '') then
    begin
      gCachedBack:= StringToColor(backText);
      gCachedText:= StringToColor(textText);
      gCachedFound:= (gCachedBack <> clDefault) and (gCachedBack <> clNone) and
          (gCachedText <> clDefault) and (gCachedText <> clNone);
    end;
  except
    // an unreadable file or a bad color: the skin simply has no colors
    gCachedFound:= false;
  end;
  if not gCachedFound then
  begin
    gCachedBack:= clDefault;
    gCachedText:= clDefault;
  end;
  ABackColor:= gCachedBack;
  ATextColor:= gCachedText;
  Result:= gCachedFound;
end;

// Claude: false only if the skin file says TabOverlap=0 in [CubicAdventurer].
// A missing or unreadable file means true. Cached, because it is asked on every
// repaint of the tab bar.
function CE_ReadSkinTabOverlap(const ASkinFile: string): Boolean;
var
  ini: TMemIniFile;
  age: TDateTime;
begin
  Result:= true;
  if (ASkinFile = '') or (not FileAge(ASkinFile, age)) then
  begin
    Exit;
  end;
  if (ASkinFile <> gTabFile) or (age <> gTabAge) then
  begin
    gTabFile:= ASkinFile;
    gTabAge:= age;
    gTabOverlap:= true;
    try
      ini:= TMemIniFile.Create(ASkinFile);
      try
        gTabOverlap:= Trim(ini.ReadString('CubicAdventurer', 'TabOverlap', '1')) <> '0';
      finally
        ini.Free;
      end;
    except
      gTabOverlap:= true;
    end;
  end;
  Result:= gTabOverlap;
end;

end.
