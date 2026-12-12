{*------------------------------------------------------------------------------
  Skin3dcConvert - turns 3D Color Changer schemes (.3dc files, .3dl libraries)
  into CubicAdventurer skins (.skn).

  A Pascal port of tools\3dc2skn.py (CA-122), so that SkinPreview can make the
  skins and their pictures in one run. The two must make the same files: if
  the color roles are changed in one, change them in the other. The formats
  and the reasons behind the color roles are described in the header of
  3dc2skn.py and in tools\3dcc-format-notes.md.

  Entry point: ConvertSchemesInFolder. It reads every .3dc and .3dl file in a
  folder and writes <scheme>.skn next to them for each scheme that has no .skn
  yet. An existing .skn is never replaced.

  No VCL here, only SysUtils/Classes/Math, so the unit can also be compiled
  with Free Pascal (-Mdelphi) to compare its output with the Python script.
-------------------------------------------------------------------------------}
unit Skin3dcConvert;

{$IFDEF FPC}{$MODE DELPHI}{$H+}{$ENDIF}

interface

uses
  SysUtils, Classes;

type
  TConvertResult = record
    Written: Integer;   // .skn files made
    Skipped: Integer;   // schemes whose .skn already existed
    Duplicates: Integer; // Claude: same name and colors as an earlier scheme; not written
    Failed: Integer;    // .3dc/.3dl files that could not be read
  end;

{ Convert every .3dc / .3dl file in AFolder (which must end with a path
  delimiter) into .skn files in the same folder, leaving existing ones alone.
  ANotes receives one line per error, warning or hard-to-read color pair. }
function ConvertSchemesInFolder(const AFolder: string; ANotes: TStrings): TConvertResult;

implementation

uses
  Math;

const
  NSLOTS = 29;            // colors in a .3dc file
  NEXTRA = 2;             // Menu Bar and Menu Highlight, only in 31-number schemes
  MIN_SLOTS = NSLOTS - 5; // fewer numbers than this is not a scheme
  CL_NONE = -1;           // written as clNone

  // Slot numbers, in .3dc file order (same as SLOTS in 3dc2skn.py)
  S_DKSHADOW = 0;  S_SHADOW = 1;  S_FACE = 2;  S_FACEALT = 3;  S_LIGHT = 4;
  S_HILIGHT = 5;  S_ACTCAP = 6;  S_ACTGRAD = 7;  S_CAPTEXT = 8;  S_ACTBORDER = 9;
  S_APPBG = 10;  S_BTNTEXT = 11;  S_DESKTOP = 12;  S_WINFRAME = 13;  S_GRAYTEXT = 14;
  S_INACTCAP = 15;  S_INACTGRAD = 16;  S_INACTCAPTEXT = 17;  S_INACTBORDER = 18;
  S_MENU = 19;  S_MENUTEXT = 20;  S_MOUSEHL = 21;  S_SCROLLBAR = 22;  S_HILITE = 23;
  S_HILITETEXT = 24;  S_TOOLTIP = 25;  S_TOOLTIPTEXT = 26;  S_WINDOW = 27;
  S_WINDOWTEXT = 28;
  S_MENUBAR = 29;  S_MENUHILITE = 30;   // only when set (see TPalette.Has)

  // Windows 2000 "Windows Standard" colors as COLORREF ($00BBGGRR), used only
  // for the entries an old, shorter .3dc file lacks.
  DEFAULTS: array[0..NSLOTS - 1] of Cardinal = (
    $404040, $808080, $C8D0D4, $B6B6B6, $C8D0D4, $FFFFFF, $6A240A, $F0CAA6,
    $FFFFFF, $C8D0D4, $808080, $000000, $A56E3A, $000000, $808080, $808080,
    $C0C0C0, $C8D0D4, $C8D0D4, $C8D0D4, $000000, $800000, $C8D0D4, $6A240A,
    $FFFFFF, $E1FFFF, $000000, $FFFFFF, $000000);

  // Skin names built into the program; a skin file with one of these names
  // is ignored by CA, so a scheme with such a name gets ' 3DC' added.
  BUILT_IN_NAMES: array[0..13] of string = (
    'aluminum', 'athen', 'dream', 'eos', 'human', 'leopard', 'xito', 'office xp',
    'office 2003', 'office 2007 blue', 'office 2007 black', 'office 2007 silver',
    'chrome', 'default');

type
  TPalette = record
    C: array[0..NSLOTS + NEXTRA - 1] of Cardinal;
    Has: array[0..NSLOTS + NEXTRA - 1] of Boolean;
  end;

  TState = (stNormal, stDisabled, stHotTrack, stPushed, stChecked, stCheckedAndHotTrack);
  TStates = set of TState;

  // A body or border line of a .skn: kind, then four colors (CL_NONE = clNone)
  TPart = record
    Kind: Integer;
    C1, C2, C3, C4: Int64;
  end;

  TEntry = record
    Body, Borders: TPart;
    Text: Int64;
  end;

  TComponentInfo = record
    Name: string;
    States: TStates;
  end;

const
  STATE_NAMES: array[TState] of string = (
    'Normal', 'Disabled', 'HotTrack', 'Pushed', 'Checked', 'CheckedAndHotTrack');
  ALL_STATES = [stNormal..stCheckedAndHotTrack];

  // The skin components in the order SpTBXLib writes them, with their states.
  COMPONENTS: array[0..32] of TComponentInfo = (
    (Name: 'Dock'; States: [stNormal]),
    (Name: 'DockablePanel'; States: [stNormal]),
    (Name: 'DockablePanelTitleBar'; States: [stNormal]),
    (Name: 'Gutter'; States: [stNormal]),
    (Name: 'MenuBar'; States: [stNormal]),
    (Name: 'OpenToolbarItem'; States: [stNormal]),
    (Name: 'Panel'; States: [stNormal]),
    (Name: 'Popup'; States: [stNormal]),
    (Name: 'Separator'; States: [stNormal]),
    (Name: 'Splitter'; States: [stNormal]),
    (Name: 'StatusBar'; States: [stNormal]),
    (Name: 'StatusBarGrip'; States: [stNormal]),
    (Name: 'TabBackground'; States: [stNormal]),
    (Name: 'TabToolbar'; States: [stNormal]),
    (Name: 'Toolbar'; States: [stNormal]),
    (Name: 'ToolbarGrip'; States: [stNormal]),
    (Name: 'Window'; States: [stNormal]),
    (Name: 'WindowTitleBar'; States: [stNormal]),
    (Name: 'MenuBarItem'; States: ALL_STATES),
    (Name: 'MenuItem'; States: ALL_STATES),
    (Name: 'ToolbarItem'; States: ALL_STATES),
    (Name: 'Button'; States: ALL_STATES),
    (Name: 'CheckBox'; States: ALL_STATES),
    (Name: 'EditButton'; States: ALL_STATES),
    (Name: 'EditFrame'; States: [stNormal, stDisabled, stHotTrack]),
    (Name: 'Header'; States: [stNormal, stDisabled, stHotTrack, stPushed]),
    (Name: 'Label'; States: [stNormal, stDisabled]),
    (Name: 'ListItem'; States: ALL_STATES),
    (Name: 'ProgressBar'; States: [stNormal, stHotTrack]),
    (Name: 'RadioButton'; States: ALL_STATES),
    (Name: 'Tab'; States: ALL_STATES),
    (Name: 'TrackBar'; States: [stNormal, stHotTrack]),
    (Name: 'TrackBarButton'; States: [stNormal, stPushed]));

var
  // '.' as decimal separator for the contrast numbers in the notes
  DotFormat: TFormatSettings;

// --- colors -------------------------------------------------------------------

function ColorRef(R, G, B: Integer): Cardinal;
begin
  Result:= (Cardinal(B) shl 16) or (Cardinal(G) shl 8) or Cardinal(R);
end;

function DelphiColor(C: Int64): string;
begin
  if C = CL_NONE then
  begin
    Result:= 'clNone';
  end
  else begin
    Result:= Format('$%.8X', [Integer(C)]);
  end;
end;

{*------------------------------------------------------------------------------
  Return ABase moved APercent percent of the way towards ATarget (like
  SpBlendColors). Rounds half to even, as Python's round() does.
-------------------------------------------------------------------------------}
function Blend(ATarget, ABase: Cardinal; APercent: Integer): Cardinal;
var
  i, t, b: Integer;
  part: array[0..2] of Integer;
begin
  for i:= 0 to 2 do
  begin
    t:= (ATarget shr (8 * i)) and $FF;
    b:= (ABase shr (8 * i)) and $FF;
    part[i]:= Round(b + (t - b) * APercent / 100.0);
  end;
  Result:= ColorRef(part[0], part[1], part[2]);
end;

{*------------------------------------------------------------------------------
  WCAG relative luminance of a COLORREF, 0 (black) to 1 (white).
-------------------------------------------------------------------------------}
function Luminance(C: Cardinal): Double;

  function Lin(V: Integer): Double;
  var
    x: Double;
  begin
    x:= V / 255.0;
    if x <= 0.03928 then
    begin
      Result:= x / 12.92;
    end
    else begin
      Result:= Power((x + 0.055) / 1.055, 2.4);
    end;
  end;

begin
  Result:= 0.2126 * Lin(C and $FF) + 0.7152 * Lin((C shr 8) and $FF) +
      0.0722 * Lin((C shr 16) and $FF);
end;

{ WCAG contrast ratio, 1 (none) to 21 (black on white). }
function Contrast(A, B: Cardinal): Double;
begin
  Result:= (Max(Luminance(A), Luminance(B)) + 0.05) / (Min(Luminance(A), Luminance(B)) + 0.05);
end;

{ AFill if AText can be read on it, else AFallback. }
function Readable(AFill, AText, AFallback: Cardinal): Cardinal;
begin
  if Contrast(AFill, AText) >= 3.0 then
  begin
    Result:= AFill;
  end
  else begin
    Result:= AFallback;
  end;
end;

{*------------------------------------------------------------------------------
  Claude: CA-143. The mouse-over version of a fill: lighter if the fill is dark,
  darker if it is light. A scheme file has no color for this, and the same fill
  as Normal showed nothing under the mouse.
-------------------------------------------------------------------------------}
function HoverFill(C: Cardinal): Cardinal;
const
  STEP = 48;
var
  r, g, b, delta: Integer;
begin
  r:= C and $FF;
  g:= (C shr 8) and $FF;
  b:= (C shr 16) and $FF;
  delta:= STEP;
  if (299 * r + 587 * g + 114 * b) div 1000 >= 128 then
  begin
    delta:= -STEP;
  end;
  Result:= ColorRef(EnsureRange(r + delta, 0, 255), EnsureRange(g + delta, 0, 255),
      EnsureRange(b + delta, 0, 255));
end;

// --- reading schemes ----------------------------------------------------------

function IsDigits(const S: string): Boolean;
var
  i: Integer;
begin
  Result:= S <> '';
  for i:= 1 to Length(S) do
  begin
    if (S[i] < '0') or (S[i] > '9') then
    begin
      Result:= False;
      Exit;
    end;
  end;
end;

{*------------------------------------------------------------------------------
  Turn the color numbers of one scheme into a palette. ALabel names the scheme
  in notes. Returns False (with a note) if there are too few numbers. Entries
  a short list lacks keep the Windows Standard defaults; numbers 30 and 31 are
  Menu Bar and Menu Highlight, and 0 there means "not set".
-------------------------------------------------------------------------------}
function PaletteFromNumbers(const ANumbers: array of Cardinal; const ALabel: string;
    ANotes: TStrings; out APalette: TPalette): Boolean;
var
  i, n: Integer;
begin
  n:= Length(ANumbers);
  Result:= n >= MIN_SLOTS;
  if not Result then
  begin
    ANotes.Add(Format('error: %s: found %d color numbers, a scheme has %d',
        [ALabel, n, NSLOTS]));
    Exit;
  end;
  for i:= 0 to NSLOTS + NEXTRA - 1 do
  begin
    APalette.Has[i]:= i < NSLOTS;
    if i < NSLOTS then
    begin
      APalette.C[i]:= DEFAULTS[i];
    end
    else begin
      APalette.C[i]:= 0;
    end;
  end;
  for i:= 0 to Min(n, NSLOTS + NEXTRA) - 1 do
  begin
    if (i < NSLOTS) or (ANumbers[i] <> 0) then
    begin
      APalette.C[i]:= ANumbers[i];
      APalette.Has[i]:= True;
    end;
  end;
  if n > NSLOTS + NEXTRA then
  begin
    ANotes.Add(Format('note: %s has %d numbers; the ones after the first %d are ignored',
        [ALabel, n, NSLOTS + NEXTRA]));
  end;
  if n < NSLOTS then
  begin
    ANotes.Add(Format('note: %s has only %d colors; the last %d are the Windows Standard defaults',
        [ALabel, n, NSLOTS - n]));
  end;
end;

{ Read a whole file as bytes (the schemes are 8-bit text). }
function ReadFileText(const AFile: string): AnsiString;
var
  fs: TFileStream;
begin
  fs:= TFileStream.Create(AFile, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(Result, fs.Size);
    if fs.Size > 0 then
    begin
      fs.ReadBuffer(Result[1], fs.Size);
    end;
  finally
    fs.Free;
  end;
end;

{*------------------------------------------------------------------------------
  Read a .3dc file: one decimal number per line, optionally followed by ';' and
  a comment, a leading '!' or '#' ignored (as bbColor3dc does). Text before the
  numbers is skipped; the first non-number after them ends the list.
-------------------------------------------------------------------------------}
function Parse3dc(const AFile: string; ANotes: TStrings; out APalette: TPalette): Boolean;
var
  lines: TStringList;
  i, p: Integer;
  line, token: string;
  value: Int64;
  numbers: array of Cardinal;
begin
  Result:= False;
  lines:= TStringList.Create;
  try
    try
      lines.Text:= string(ReadFileText(AFile));
    except
      on E: Exception do
      begin
        ANotes.Add(Format('error: cannot read %s: %s', [ExtractFileName(AFile), E.Message]));
        Exit;
      end;
    end;
    SetLength(numbers, 0);
    for i:= 0 to lines.Count - 1 do
    begin
      line:= lines[i];
      p:= Pos(';', line);
      if p > 0 then
      begin
        line:= Copy(line, 1, p - 1);
      end;
      line:= Trim(line);
      while (line <> '') and ((line[1] = '!') or (line[1] = '#')) do
      begin
        Delete(line, 1, 1);
      end;
      line:= Trim(line);
      if line = '' then
      begin
        Continue;
      end;
      // first word of the line
      p:= 1;
      while (p <= Length(line)) and (line[p] > ' ') do
      begin
        Inc(p);
      end;
      token:= Copy(line, 1, p - 1);
      if not IsDigits(token) then
      begin
        if Length(numbers) > 0 then
        begin
          Break;      // numbers ended; ignore whatever follows
        end;
        Continue;     // text before the numbers
      end;
      value:= StrToInt64Def(token, -1);
      if (value < 0) or (value > $FFFFFF) then
      begin
        ANotes.Add(Format('error: %s: color %s is not a 24-bit color',
            [ExtractFileName(AFile), token]));
        Exit;
      end;
      SetLength(numbers, Length(numbers) + 1);
      numbers[High(numbers)]:= Cardinal(value);
      if Length(numbers) = NSLOTS + NEXTRA then
      begin
        Break;
      end;
    end;
    Result:= PaletteFromNumbers(numbers, ExtractFileName(AFile), ANotes, APalette);
  finally
    lines.Free;
  end;
end;

{*------------------------------------------------------------------------------
  Read one .3dl line:  Name"number"c1|c2|...|c29"  (closing quote optional).
  Returns False if the line does not have that shape; AColors is then empty.
-------------------------------------------------------------------------------}
function Split3dlLine(const ALine: string; out AName: string; out AColors: string): Boolean;
var
  q1, q2, i, last: Integer;
  rest: string;
begin
  Result:= False;
  AName:= '';
  AColors:= '';
  q1:= Pos('"', ALine);
  if q1 = 0 then
  begin
    Exit;
  end;
  rest:= Copy(ALine, q1 + 1, MaxInt);
  q2:= Pos('"', rest);
  if (q2 <= 1) or not IsDigits(Copy(rest, 1, q2 - 1)) then
  begin
    Exit;
  end;
  rest:= TrimRight(Copy(rest, q2 + 1, MaxInt));
  if (rest <> '') and (rest[Length(rest)] = '"') then
  begin
    Delete(rest, Length(rest), 1);
  end;
  if rest = '' then
  begin
    Exit;
  end;
  last:= Length(rest);
  for i:= 1 to last do
  begin
    if not (((rest[i] >= '0') and (rest[i] <= '9')) or (rest[i] = '|') or (rest[i] <= ' ')) then
    begin
      Exit;
    end;
  end;
  AName:= Trim(Copy(ALine, 1, q1 - 1));
  AColors:= rest;
  Result:= True;
end;

// --- building the skin --------------------------------------------------------

function Part(AKind: Integer; C1: Int64 = CL_NONE; C2: Int64 = CL_NONE;
    C3: Int64 = CL_NONE; C4: Int64 = CL_NONE): TPart;
begin
  Result.Kind:= AKind;
  Result.C1:= C1;
  Result.C2:= C2;
  Result.C3:= C3;
  Result.C4:= C4;
end;

function Empty: TPart;
begin
  Result:= Part(0);
end;

function Solid(C: Cardinal): TPart;
begin
  Result:= Part(0, C);
end;

{ Left-to-right gradient (the Windows title bar). }
function HGrad(A, B: Cardinal): TPart;
begin
  Result:= Part(2, A, B);
end;

{ Border: outer top-left, outer bottom-right, inner top-left, inner bottom-right. }
function Frame(C1, C2: Cardinal): TPart; overload;
begin
  Result:= Part(0, C1, C2);
end;

function Frame(C1, C2, C3, C4: Cardinal): TPart; overload;
begin
  Result:= Part(0, C1, C2, C3, C4);
end;

function PartText(const P: TPart): string;
begin
  Result:= Format('%d, %s, %s, %s, %s', [P.Kind, DelphiColor(P.C1), DelphiColor(P.C2),
      DelphiColor(P.C3), DelphiColor(P.C4)]);
end;

type
  { The (component, state) -> entry table of one skin, filled by Put. }
  TSkinTable = class
  private
    FKeys: TStringList;
    FEntries: array of TEntry;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Put(const AComp: string; AState: TState; const ABody, ABorders: TPart;
        AText: Int64 = CL_NONE); overload;
    procedure Put(const AComp: string; AState: TState = stNormal); overload;
    procedure PutText(const AComp: string; AState: TState; AText: Int64);
    function Get(const AComp: string; AState: TState): TEntry;
  end;

constructor TSkinTable.Create;
begin
  inherited Create;
  FKeys:= TStringList.Create;
end;

destructor TSkinTable.Destroy;
begin
  FKeys.Free;
  inherited Destroy;
end;

{*------------------------------------------------------------------------------
  Set the entry of a component state; a later Put replaces an earlier one.
-------------------------------------------------------------------------------}
procedure TSkinTable.Put(const AComp: string; AState: TState; const ABody, ABorders: TPart;
    AText: Int64);
var
  key: string;
  i: Integer;
begin
  key:= AComp + '.' + STATE_NAMES[AState];
  i:= FKeys.IndexOf(key);
  if i < 0 then
  begin
    i:= FKeys.Add(key);
    SetLength(FEntries, FKeys.Count);
  end;
  FEntries[i].Body:= ABody;
  FEntries[i].Borders:= ABorders;
  FEntries[i].Text:= AText;
end;

procedure TSkinTable.Put(const AComp: string; AState: TState);
begin
  Put(AComp, AState, Empty, Empty, CL_NONE);
end;

procedure TSkinTable.PutText(const AComp: string; AState: TState; AText: Int64);
begin
  Put(AComp, AState, Empty, Empty, AText);
end;

{ The entry of a component state; an empty one if it was never Put. }
function TSkinTable.Get(const AComp: string; AState: TState): TEntry;
var
  i: Integer;
begin
  i:= FKeys.IndexOf(AComp + '.' + STATE_NAMES[AState]);
  if i >= 0 then
  begin
    Result:= FEntries[i];
  end
  else begin
    Result.Body:= Empty;
    Result.Borders:= Empty;
    Result.Text:= CL_NONE;
  end;
end;

{*------------------------------------------------------------------------------
  Build the .skn text (CRLF lines) for palette P, the same way build_skin in
  3dc2skn.py does. Every component and state is written, so nothing is left
  to the machine's Windows colors. Hard-to-read pairs of the scheme itself are
  added to ANotes, prefixed with AStem.
-------------------------------------------------------------------------------}
function BuildSkin(const P: TPalette; const AName, AStem: string; ANotes: TStrings): AnsiString;
var
  t: TSkinTable;
  sl: TStringList;
  face, shadow, dk, light, hi, window, wtext, hilite, hltext, btntext, graytext,
  menu, menutext, menubar, menuhilite, checked, tabSel, listHot, hotText: Cardinal;
  raised, sunken, thinRaised, thinSunken, etched, edge, mark: TPart;
  i, k: Integer;
  st: TState;
  e: TEntry;
  capText, plain, hotFace, hotFaceText: Cardinal;
  name: string;

  procedure CheckPair(const ALabel: string; AText, ASurface: Cardinal);
  begin
    if Contrast(AText, ASurface) < 3.0 then
    begin
      ANotes.Add(Format('note: %s: %s: contrast %.1f:1',
          [AStem, ALabel, Contrast(AText, ASurface)], DotFormat));
    end;
  end;

begin
  face:= P.C[S_FACE];  shadow:= P.C[S_SHADOW];  dk:= P.C[S_DKSHADOW];
  light:= P.C[S_LIGHT];  hi:= P.C[S_HILIGHT];
  window:= P.C[S_WINDOW];  wtext:= P.C[S_WINDOWTEXT];
  hilite:= P.C[S_HILITE];  hltext:= P.C[S_HILITETEXT];
  btntext:= P.C[S_BTNTEXT];  graytext:= P.C[S_GRAYTEXT];
  menu:= P.C[S_MENU];  menutext:= P.C[S_MENUTEXT];
  // Menu Bar / Menu Highlight are normally not stored; classic schemes have
  // them equal to Menu and Selected Item.
  menubar:= menu;
  if P.Has[S_MENUBAR] then
  begin
    menubar:= P.C[S_MENUBAR];
  end;
  menuhilite:= hilite;
  if P.Has[S_MENUHILITE] then
  begin
    menuhilite:= P.C[S_MENUHILITE];
  end;

  // Windows' own 3D edge styles
  raised:= Frame(light, dk, hi, shadow);
  sunken:= Frame(shadow, hi, dk, light);
  thinRaised:= Frame(hi, shadow);
  thinSunken:= Frame(shadow, hi);
  etched:= Frame(shadow, hi, hi, shadow);

  // Fills Windows derives rather than stores, each checked against its text
  checked:= Readable(Blend(hi, face, 50), btntext, face);
  tabSel:= Readable(Blend(hi, face, 40), btntext, face);
  listHot:= Readable(Blend(hilite, window, 25), wtext, window);
  hotText:= btntext;
  if Contrast(P.C[S_MOUSEHL], face) >= 3.0 then
  begin
    hotText:= P.C[S_MOUSEHL];
  end;

  t:= TSkinTable.Create;
  sl:= TStringList.Create;
  try
    // Surfaces, bars and frames
    t.Put('Dock', stNormal, Solid(face), Empty);
    t.Put('DockablePanel', stNormal, Solid(face), Empty);
    t.Put('DockablePanelTitleBar', stNormal, HGrad(P.C[S_ACTCAP], P.C[S_ACTGRAD]), Empty, P.C[S_CAPTEXT]);
    t.Put('Gutter', stNormal, Solid(face), Empty);
    t.Put('MenuBar', stNormal, Solid(menubar), Empty, menutext);
    t.Put('OpenToolbarItem', stNormal, Solid(face), thinSunken);
    t.Put('Panel', stNormal, Solid(face), etched);
    t.Put('Popup', stNormal, Solid(menu), raised);
    t.Put('Separator', stNormal, Solid(shadow), Empty);
    t.Put('Splitter', stNormal, Solid(face), Empty);
    t.Put('StatusBar', stNormal, Solid(face), thinSunken, btntext);
    t.Put('StatusBarGrip', stNormal, Part(0, shadow, hi), Empty);
    t.Put('TabBackground', stNormal, Solid(face), Frame(hi, dk));
    t.Put('TabToolbar', stNormal, Solid(face), Empty);
    t.Put('Toolbar', stNormal, Solid(face), thinRaised);
    t.Put('ToolbarGrip', stNormal, Part(0, shadow, hi), Empty);
    t.Put('Window', stNormal, Solid(face), Frame(P.C[S_WINFRAME], P.C[S_WINFRAME],
        P.C[S_ACTBORDER], P.C[S_ACTBORDER]), btntext);
    t.Put('WindowTitleBar', stNormal, HGrad(P.C[S_ACTCAP], P.C[S_ACTGRAD]), Empty, P.C[S_CAPTEXT]);

    // Menus: selection is Selected Item on Selected Item Text, as in Windows
    for k:= 0 to 1 do
    begin
      name:= 'MenuItem';
      if k = 0 then
      begin
        name:= 'MenuBarItem';
      end;
      plain:= menutext;
      t.PutText(name, stNormal, plain);
      t.PutText(name, stDisabled, graytext);
      t.Put(name, stHotTrack, Solid(menuhilite), Frame(menuhilite, menuhilite), hltext);
      t.Put(name, stPushed, Solid(menuhilite), Frame(menuhilite, menuhilite), hltext);
      t.Put(name, stChecked, Solid(Blend(hi, menu, 50)), thinSunken, plain);
      t.Put(name, stCheckedAndHotTrack, Solid(menuhilite), Frame(menuhilite, menuhilite), hltext);
    end;

    // Toolbar buttons: flat until hot, then a thin 3D edge
    t.PutText('ToolbarItem', stNormal, btntext);
    t.PutText('ToolbarItem', stDisabled, graytext);
    t.Put('ToolbarItem', stHotTrack, Empty, thinRaised, hotText);
    t.Put('ToolbarItem', stPushed, Empty, thinSunken, btntext);
    t.Put('ToolbarItem', stChecked, Solid(checked), thinSunken, btntext);
    t.Put('ToolbarItem', stCheckedAndHotTrack, Solid(checked), thinRaised, hotText);

    // Push buttons
    t.Put('Button', stNormal, Solid(face), raised, btntext);
    t.Put('Button', stDisabled, Solid(face), raised, graytext);
    // Claude: keep the button text unless it is hard to read on the hover fill
    hotFace:= HoverFill(face);
    hotFaceText:= btntext;
    if Contrast(btntext, hotFace) < 3.0 then
    begin
      hotFaceText:= ColorRef(255, 255, 255);
      if Contrast(0, hotFace) > Contrast(hotFaceText, hotFace) then
      begin
        hotFaceText:= 0;
      end;
    end;
    t.Put('Button', stHotTrack, Solid(hotFace), raised, hotFaceText);
    t.Put('Button', stPushed, Solid(face), sunken, btntext);
    t.Put('Button', stChecked, Solid(checked), sunken, btntext);
    t.Put('Button', stCheckedAndHotTrack, Solid(checked), sunken, btntext);

    // Check boxes and radio buttons: a Window-colored box with a sunken edge
    for k:= 0 to 1 do
    begin
      if k = 0 then
      begin
        name:= 'CheckBox';
        edge:= sunken;
        mark:= sunken;
      end
      else begin
        name:= 'RadioButton';
        edge:= Frame(shadow, hi);
        mark:= Frame(hilite, hilite);
      end;
      t.Put(name, stNormal, Solid(window), edge, btntext);
      t.Put(name, stDisabled, Solid(face), edge, graytext);
      // Claude: text stays, because it also colors the label beside the box
      t.Put(name, stHotTrack, Solid(HoverFill(window)), mark, btntext);
      t.Put(name, stPushed, Solid(face), edge, btntext);
      t.Put(name, stChecked, Solid(window), mark, btntext);
      t.Put(name, stCheckedAndHotTrack, Solid(window), mark, btntext);
    end;

    // Edit boxes and their drop-down buttons
    t.Put('EditButton', stNormal, Solid(face), raised, btntext);
    t.Put('EditButton', stDisabled, Solid(face), raised, graytext);
    t.Put('EditButton', stHotTrack, Solid(hotFace), raised, hotFaceText);
    t.Put('EditButton', stPushed, Solid(face), sunken, btntext);
    t.Put('EditButton', stChecked, Solid(face), sunken, btntext);
    t.Put('EditButton', stCheckedAndHotTrack, Solid(face), sunken, btntext);
    t.Put('EditFrame', stNormal, Solid(window), sunken, wtext);
    t.Put('EditFrame', stDisabled, Solid(face), sunken, graytext);
    t.Put('EditFrame', stHotTrack, Solid(window), sunken, wtext);

    // List headers, labels, list items
    t.Put('Header', stNormal, Solid(face), thinRaised, btntext);
    t.Put('Header', stDisabled, Solid(face), thinRaised, graytext);
    t.Put('Header', stHotTrack, Solid(checked), thinRaised, hotText);
    t.Put('Header', stPushed, Solid(face), thinSunken, btntext);
    t.PutText('Label', stNormal, btntext);
    t.PutText('Label', stDisabled, graytext);
    t.PutText('ListItem', stNormal, wtext);
    t.PutText('ListItem', stDisabled, graytext);
    t.Put('ListItem', stHotTrack, Solid(listHot), Frame(hilite, hilite), wtext);
    t.Put('ListItem', stPushed, Solid(face), Frame(shadow, shadow), btntext);
    t.Put('ListItem', stChecked, Solid(hilite), Frame(hilite, hilite), hltext);
    t.Put('ListItem', stCheckedAndHotTrack, Solid(hilite), Frame(hilite, hilite), hltext);

    // Progress and track bars (HotTrack is the filled / selected part)
    t.Put('ProgressBar', stNormal, Solid(window), sunken);
    t.Put('ProgressBar', stHotTrack, Solid(hilite), sunken);
    t.Put('TrackBar', stNormal, Solid(window), thinSunken);
    t.Put('TrackBar', stHotTrack, Solid(window), thinSunken);
    t.Put('TrackBarButton', stNormal, Solid(face), raised);
    t.Put('TrackBarButton', stPushed, Solid(face), Frame(hilite, hilite));

    // Tabs: flat, hot ones get a thin edge, the selected one is lifted
    t.PutText('Tab', stNormal, btntext);
    t.Put('Tab', stDisabled, Empty, Frame(shadow, shadow), graytext);
    t.Put('Tab', stHotTrack, Empty, thinRaised, hotText);
    t.PutText('Tab', stPushed, btntext);
    t.Put('Tab', stChecked, Solid(tabSel), thinRaised, btntext);
    t.Put('Tab', stCheckedAndHotTrack, Solid(tabSel), thinRaised, hotText);

    sl.Add('[Skin]');
    sl.Add('Name=' + AName);
    sl.Add('ColorBtnFace=' + DelphiColor(face));
    sl.Add('FloatingWindowBorderSize=4');
    sl.Add('OfficeIcons=0');
    sl.Add('OfficeMenu=0');
    sl.Add('OfficeStatusBar=0');
    for i:= Low(COMPONENTS) to High(COMPONENTS) do
    begin
      sl.Add('');
      sl.Add('[' + COMPONENTS[i].Name + ']');
      for st:= Low(TState) to High(TState) do
      begin
        if st in COMPONENTS[i].States then
        begin
          e:= t.Get(COMPONENTS[i].Name, st);
          sl.Add(STATE_NAMES[st] + '.Body=' + PartText(e.Body));
          sl.Add(STATE_NAMES[st] + '.Borders=' + PartText(e.Borders));
          sl.Add(STATE_NAMES[st] + '.TextColor=' + DelphiColor(e.Text));
        end;
      end;
    end;

    // CubicAdventurer's own section (CA-123): file list colors
    sl.Add('');
    sl.Add('[CubicAdventurer]');
    sl.Add('WindowColor=' + DelphiColor(window));
    sl.Add('WindowTextColor=' + DelphiColor(wtext));

    Result:= '';
    for i:= 0 to sl.Count - 1 do
    begin
      Result:= Result + AnsiString(sl[i]) + #13#10;
    end;
  finally
    sl.Free;
    t.Free;
  end;

  // Pairs the scheme itself defines; reported, not changed
  capText:= P.C[S_CAPTEXT];
  CheckPair('Button Text on 3D Face', btntext, face);
  CheckPair('Gray Text on 3D Face', graytext, face);
  CheckPair('Menu Text on Menu', menutext, menu);
  CheckPair('Selected Item Text on Selected Item', hltext, hilite);
  CheckPair('Active Caption Text on Active Caption', capText, P.C[S_ACTCAP]);
  CheckPair('Active Caption Text on Active Caption Gradient', capText, P.C[S_ACTGRAD]);
  CheckPair('Window Text on Window', wtext, window);
end;

// --- names and files ----------------------------------------------------------

{ Skin name from a .3dc file name: '_' to space, all-lowercase gets capitals. }
function SkinNameFromStem(const AStem: string): string;
var
  i: Integer;
  prevLetter: Boolean;
begin
  Result:= Trim(StringReplace(AStem, '_', ' ', [rfReplaceAll]));
  if (Result = '') or (Result <> LowerCase(Result)) or (Result = UpperCase(Result)) then
  begin
    Exit;       // has capitals already, or no letters at all
  end;
  prevLetter:= False;
  for i:= 1 to Length(Result) do
  begin
    if not prevLetter then
    begin
      Result[i]:= UpCase(Result[i]);
    end;
    prevLetter:= CharInSet(Result[i], ['a'..'z', 'A'..'Z']) or (Ord(Result[i]) > 127);
  end;
end;

{ A scheme name made usable as a file name. }
function SafeStem(const AName: string): string;
var
  i: Integer;
begin
  Result:= AName;
  for i:= 1 to Length(Result) do
  begin
    if CharInSet(Result[i], ['\', '/', ':', '*', '?', '"', '<', '>', '|']) then
    begin
      Result[i]:= '_';
    end;
  end;
  Result:= Trim(Result);
  while (Result <> '') and (Result[Length(Result)] = '.') do
  begin
    Delete(Result, Length(Result), 1);
  end;
  if Result = '' then
  begin
    Result:= 'scheme';
  end;
end;

{*------------------------------------------------------------------------------
  Add the lower-cased Name= of every .skn in AFolder, and the built-in skin
  names, to ANames.
-------------------------------------------------------------------------------}
procedure CollectTakenNames(const AFolder: string; ANames: TStrings);
var
  sr: TSearchRec;
  lines: TStringList;
  i: Integer;
begin
  for i:= Low(BUILT_IN_NAMES) to High(BUILT_IN_NAMES) do
  begin
    ANames.Add(BUILT_IN_NAMES[i]);
  end;
  if FindFirst(AFolder + '*.skn', faAnyFile, sr) <> 0 then
  begin
    Exit;
  end;
  lines:= TStringList.Create;
  try
    repeat
      try
        lines.Text:= string(ReadFileText(AFolder + sr.Name));
      except
        Continue;
      end;
      for i:= 0 to Min(lines.Count, 40) - 1 do
      begin
        if SameText(Copy(lines[i], 1, 5), 'Name=') then
        begin
          ANames.Add(LowerCase(Trim(Copy(lines[i], 6, MaxInt))));
          Break;
        end;
      end;
    until FindNext(sr) <> 0;
  finally
    FindClose(sr);
    lines.Free;
  end;
end;

{ Sorted list of the .3dc and .3dl files in AFolder (names only). }
procedure ListSchemeFiles(const AFolder: string; AFiles: TStringList);
var
  sr: TSearchRec;
  ext: string;
begin
  if FindFirst(AFolder + '*.*', faAnyFile and not faDirectory, sr) = 0 then
  begin
    try
      repeat
        ext:= LowerCase(ExtractFileExt(sr.Name));
        if (ext = '.3dc') or (ext = '.3dl') then
        begin
          AFiles.Add(sr.Name);
        end;
      until FindNext(sr) <> 0;
    finally
      FindClose(sr);
    end;
  end;
  AFiles.Sort;
end;

{ Claude: True if two palettes have exactly the same colors (and the same
  Menu Bar / Menu Highlight entries set). }
function SamePalette(const A, B: TPalette): Boolean;
var
  i: Integer;
begin
  Result:= True;
  for i:= Low(A.C) to High(A.C) do
  begin
    if (A.Has[i] <> B.Has[i]) or (A.Has[i] and (A.C[i] <> B.C[i])) then
    begin
      Result:= False;
      Exit;
    end;
  end;
end;

function ConvertSchemesInFolder(const AFolder: string; ANotes: TStrings): TConvertResult;
var
  files, lines, schemeNames, stems, sources, taken, usedStems: TStringList;
  palettes: array of TPalette;
  pal: TPalette;
  i, j, n, okBefore, dup: Integer;
  fileName, colors, sname, stem, base, target, name: string;
  numbers: array of Cardinal;
  parts: TStringList;
  value: Int64;
  bad: Boolean;
  text: AnsiString;
  fs: TFileStream;

  procedure AddScheme(const AName, AStem: string; const APal: TPalette);
  begin
    schemeNames.Add(AName);
    stems.Add(AStem);
    sources.Add(fileName);   // Claude: for the duplicate note
    SetLength(palettes, Length(palettes) + 1);
    palettes[High(palettes)]:= APal;
  end;

begin
  Result.Written:= 0;
  Result.Skipped:= 0;
  Result.Duplicates:= 0;
  Result.Failed:= 0;
  files:= TStringList.Create;
  lines:= TStringList.Create;
  schemeNames:= TStringList.Create;
  stems:= TStringList.Create;
  sources:= TStringList.Create;
  taken:= TStringList.Create;
  usedStems:= TStringList.Create;
  parts:= TStringList.Create;
  try
    ListSchemeFiles(AFolder, files);

    // Read every scheme first
    for i:= 0 to files.Count - 1 do
    begin
      fileName:= files[i];
      if LowerCase(ExtractFileExt(fileName)) = '.3dc' then
      begin
        if Parse3dc(AFolder + fileName, ANotes, pal) then
        begin
          stem:= ChangeFileExt(fileName, '');
          AddScheme(SkinNameFromStem(stem), stem, pal);
        end
        else begin
          Inc(Result.Failed);
        end;
        Continue;
      end;

      // a .3dl library: one scheme per line; a bad line fails the whole file
      okBefore:= stems.Count;
      bad:= False;
      try
        lines.Text:= string(ReadFileText(AFolder + fileName));
      except
        on E: Exception do
        begin
          ANotes.Add(Format('error: cannot read %s: %s', [fileName, E.Message]));
          Inc(Result.Failed);
          Continue;
        end;
      end;
      for j:= 0 to lines.Count - 1 do
      begin
        if Trim(lines[j]) = '' then
        begin
          Continue;
        end;
        if not Split3dlLine(lines[j], sname, colors) then
        begin
          ANotes.Add(Format('error: %s line %d: not a Name"number"colors" scheme line',
              [fileName, j + 1]));
          bad:= True;
          Break;
        end;
        parts.Delimiter:= '|';
        parts.StrictDelimiter:= True;
        parts.DelimitedText:= colors;
        SetLength(numbers, 0);
        for n:= 0 to parts.Count - 1 do
        begin
          if Trim(parts[n]) = '' then
          begin
            Continue;
          end;
          value:= StrToInt64Def(Trim(parts[n]), -1);
          if (value < 0) or (value > $FFFFFF) then
          begin
            bad:= True;
            Break;
          end;
          SetLength(numbers, Length(numbers) + 1);
          numbers[High(numbers)]:= Cardinal(value);
        end;
        if bad then
        begin
          ANotes.Add(Format('error: %s line %d: a color is not a 24-bit color', [fileName, j + 1]));
          Break;
        end;
        if not PaletteFromNumbers(numbers, Format('%s line %d', [fileName, j + 1]), ANotes, pal) then
        begin
          bad:= True;
          Break;
        end;
        AddScheme(sname, SafeStem(sname), pal);
      end;
      if not bad and (stems.Count = okBefore) then
      begin
        ANotes.Add(Format('error: %s: no schemes found', [fileName]));
        bad:= True;
      end;
      if bad then
      begin
        // drop what this library added, as the script does for a failed file
        while stems.Count > okBefore do
        begin
          stems.Delete(stems.Count - 1);
          sources.Delete(sources.Count - 1);
          schemeNames.Delete(schemeNames.Count - 1);
        end;
        SetLength(palettes, okBefore);
        Inc(Result.Failed);
      end;
    end;

    // Write the skins that are missing
    CollectTakenNames(AFolder, taken);
    for i:= 0 to stems.Count - 1 do
    begin
      // Claude: the same scheme can be both a .3dc file and a row of a .3dl
      // library. Same name and same colors as an earlier one: skip it. (Same
      // name with other colors is a different scheme and gets ' (2)' below.)
      dup:= -1;
      for j:= 0 to i - 1 do
      begin
        if SameText(stems[j], stems[i]) and SamePalette(palettes[j], palettes[i]) then
        begin
          dup:= j;
          Break;
        end;
      end;
      if dup >= 0 then
      begin
        ANotes.Add(Format('note: ''%s'' in %s is the same as in %s; skipped',
            [schemeNames[i], sources[i], sources[dup]]));
        Inc(Result.Duplicates);
        Continue;
      end;
      stem:= stems[i];
      base:= stem;
      n:= 2;
      while usedStems.IndexOf(LowerCase(stem)) >= 0 do
      begin
        // two schemes of a library with the same name
        stem:= Format('%s (%d)', [base, n]);
        Inc(n);
      end;
      usedStems.Add(LowerCase(stem));
      target:= AFolder + stem + '.skn';
      if FileExists(target) then
      begin
        Inc(Result.Skipped);
        Continue;
      end;
      name:= schemeNames[i];
      if taken.IndexOf(LowerCase(name)) >= 0 then
      begin
        ANotes.Add(Format('note: a skin named ''%s'' already exists or is built in; using ''%s''',
            [name, name + ' 3DC']));
        name:= name + ' 3DC';
      end;
      text:= BuildSkin(palettes[i], name, stem, ANotes);
      try
        fs:= TFileStream.Create(target, fmCreate);
        try
          fs.WriteBuffer(text[1], Length(text));
        finally
          fs.Free;
        end;
      except
        on E: Exception do
        begin
          ANotes.Add(Format('error: cannot write %s: %s', [stem + '.skn', E.Message]));
          Inc(Result.Failed);
          Continue;
        end;
      end;
      taken.Add(LowerCase(name));
      Inc(Result.Written);
    end;
  finally
    parts.Free;
    usedStems.Free;
    taken.Free;
    sources.Free;
    stems.Free;
    schemeNames.Free;
    lines.Free;
    files.Free;
  end;
end;

initialization
  DotFormat:= FormatSettings;
  DotFormat.DecimalSeparator:= '.';
end.
