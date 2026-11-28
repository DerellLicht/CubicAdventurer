//******************************************************************************
//  CubicAdventurer
//
//  The contents of this file are subject to the Mozilla Public License
//  Version 1.1 (the "License"); you may not use this file except in
//  compliance with the License. You may obtain a copy of the License at
//  http://www.mozilla.org/MPL/
//
//  Software distributed under the License is distributed on an "AS IS"
//  basis, WITHOUT WARRANTY OF ANY KIND, either express or implied. See the
//  License for the specific language governing rights and limitations
//  under the License.
//******************************************************************************

// Claude: finding free hotkeys (CA-104).  ExamineShortcut says whether a key
// combination is free, used or best avoided; the chart dialog shows the answer
// for many combinations at once.  The Hotkeys options page uses both.

unit fCE_HotkeyChart;

interface

uses
  // CE Units
  CE_LanguageEngine,
  // System Units
  System.Types, Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Menus, ActnList,
  // TB2k
  TB2Item;

const
  cChartRows = 5;
  cChartKeys = 48;      // A-Z, 0-9, F1-F12
  cBandKeys = 26;       // keys in the upper band; the rest go in the lower one

type
  TCEKeyUse = (kuFree, kuUsed, kuAvoid);

  TCEHotkeyChartDlg = class(TForm)
    Chart: TPaintBox;
    label_detail: TLabel;
    but_use: TButton;
    but_close: TButton;
    procedure FormCreate(Sender: TObject);
    procedure ChartPaint(Sender: TObject);
    procedure ChartMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure ChartMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ChartDblClick(Sender: TObject);
    procedure ChartMouseLeave(Sender: TObject);
  private
    fUse: array[0..cChartRows - 1, 0..cChartKeys - 1] of TCEKeyUse;
    fDetail: array[0..cChartRows - 1, 0..cChartKeys - 1] of String;
    fSelRow, fSelKey: Integer;
    fCanPick: Boolean;    // False when no command is selected on the page
    fLabelWidth: Integer; // width of the row names; 0 until measured
    function CellRect(ARow, AKey: Integer): TRect;
    function CellAt(X, Y: Integer; out ARow, AKey: Integer): Boolean;
    function LabelWidth: Integer;
    function RowHeight: Integer;
    function RowName(ARow: Integer): String;
    procedure Examine(AOwnAction: TAction);
    procedure PaintCell(ARect: TRect; AUse: TCEKeyUse);
    procedure ShowDetail(ARow, AKey: Integer);
  end;

function ExamineShortcut(AShortcut: TShortcut; AOwnAction: TAction;
    out ADetail: String): TCEKeyUse;
function ShowHotkeyChart(AOwner: TCustomForm; AOwnAction: TAction;
    out AShortcut: TShortcut): Boolean;

implementation

uses
  Main, dCE_Actions;

{$R *.dfm}

const
  // any free id will do: the registration is removed again at once
  cTestHotkeyId = $BF00;

{-------------------------------------------------------------------------------
  Claude: virtual key code of chart column AKey
--------------------------------------------------------------------------------}
function ChartKeyCode(AKey: Integer): Word;
begin
  if AKey < 26 then
  Result:= Ord('A') + AKey
  else if AKey < 36 then
  Result:= Ord('0') + (AKey - 26)
  else
  Result:= VK_F1 + (AKey - 36);
end;

{-------------------------------------------------------------------------------
  Claude: modifier keys of chart row ARow.  Some are left out on purpose: Shift
  alone is needed for typing; many keyboards type characters with AltGr, which
  Windows sees as Ctrl+Alt (so Ctrl+Alt+Shift can clash too); and three
  modifiers are too awkward to be worth offering.
--------------------------------------------------------------------------------}
function ChartShift(ARow: Integer): TShiftState;
begin
  case ARow of
    1: Result:= [ssCtrl];
    2: Result:= [ssAlt];
    3: Result:= [ssCtrl, ssShift];
    4: Result:= [ssAlt, ssShift];
    else Result:= [];
  end;
end;

{-------------------------------------------------------------------------------
  Claude: the main menu entry that Alt+AKey (with or without Shift) opens, or
  ''.  The menu bar uses the letter after '&' in a name, or else the first
  letter, so the answer depends on the language in use.
--------------------------------------------------------------------------------}
function MenuUsingLetter(AKey: Word): String;
var
  i, p: Integer;
  name: String;
  letter: Char;
begin
  Result:= '';
  for i:= 0 to MainForm.MainToolbar.Items.Count - 1 do
  begin
    name:= MainForm.MainToolbar.Items[i].Caption;
    if (name = '') or not MainForm.MainToolbar.Items[i].Visible then
    begin
      Continue;
    end;
    p:= Pos('&', name);
    if (p > 0) and (p < Length(name)) then
    letter:= name[p + 1]
    else
    letter:= name[1];
    if UpCase(letter) = Char(AKey) then
    begin
      Result:= StringReplace(name, '&', '', []);
      Exit;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Claude: True if no program has this combination registered as a system-wide
  hotkey.  It is registered and released at once.  Programs that catch keys in
  other ways are not detected.
--------------------------------------------------------------------------------}
function CanRegisterSystemWide(AWnd: HWND; AKey: Word;
    AShift: TShiftState): Boolean;
var
  modifiers: UINT;
begin
  modifiers:= 0;
  if ssShift in AShift then
  begin
    modifiers:= modifiers or MOD_SHIFT;
  end;
  if ssCtrl in AShift then
  begin
    modifiers:= modifiers or MOD_CONTROL;
  end;
  if ssAlt in AShift then
  begin
    modifiers:= modifiers or MOD_ALT;
  end;
  Result:= RegisterHotKey(AWnd, cTestHotkeyId, modifiers, AKey);
  if Result then
  begin
    UnregisterHotKey(AWnd, cTestHotkeyId);
  end;
end;

{-------------------------------------------------------------------------------
  Claude: the CA command that has AShortcut, or nil.  Both the main and the
  additional hotkeys of every command are checked.
--------------------------------------------------------------------------------}
function CommandUsing(AShortcut: TShortcut): TAction;
var
  i: Integer;
  action: TAction;
begin
  Result:= nil;
  for i:= 0 to CEActions.ActionList.ActionCount - 1 do
  begin
    action:= TAction(CEActions.ActionList.Actions[i]);
    if (action.ShortCut = AShortcut) or
       (action.SecondaryShortCuts.IndexOfShortCut(AShortcut) > -1) then
    begin
      Result:= action;
      Exit;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Claude: is AShortcut free, used, or best avoided?  ADetail says why, in words
  for the user.  AOwnAction is the command being edited (may be nil).  The
  first reason found wins, so CA's own commands are reported before anything
  else.  Free means nothing was found, not a guarantee.
--------------------------------------------------------------------------------}
function ExamineShortcut(AShortcut: TShortcut; AOwnAction: TAction;
    out ADetail: String): TCEKeyUse;
var
  key: Word;
  shift: TShiftState;
  action: TAction;
  menuName: String;
  isTypingKey: Boolean;
begin
  ShortCutToKey(AShortcut, key, shift);
  Result:= kuUsed;

  action:= CommandUsing(AShortcut);
  if action <> nil then
  begin
    if action = AOwnAction then
    ADetail:= _('Already assigned to this command')
    else
    ADetail:= _('is already assigned to') + ': ' + action.Caption;
    Exit;
  end;

  if (ssAlt in shift) and not (ssCtrl in shift) then
  begin
    menuName:= MenuUsingLetter(key);
    if menuName <> '' then
    begin
      // StringReplace, not Format: a translation that lost its %s must not fail
      ADetail:= StringReplace(_('Used by the %s menu'), '%s', menuName, []);
      Exit;
    end;
  end;

  if (key = VK_F4) and (shift = [ssAlt]) then
  begin
    ADetail:= _('Used by Windows to close a window');
    Exit;
  end;

  Result:= kuAvoid;
  isTypingKey:= (key = VK_SPACE) or ((key >= Ord('0')) and (key <= Ord('9'))) or
    ((key >= Ord('A')) and (key <= Ord('Z'))) or
    ((key >= VK_NUMPAD0) and (key <= VK_DIVIDE)) or
    ((key >= $BA) and (key <= $E2));   // punctuation keys
  if isTypingKey and not ((ssCtrl in shift) or (ssAlt in shift)) then
  begin
    ADetail:= _('Needed for typing');
    Exit;
  end;
  if (shift = [ssCtrl]) and ((key = Ord('A')) or (key = Ord('C')) or
     (key = Ord('V')) or (key = Ord('X')) or (key = Ord('Z'))) then
  begin
    ADetail:= _('Needed for editing text');
    Exit;
  end;
  if (key = VK_F10) and ((shift = []) or (shift = [ssShift])) then
  begin
    ADetail:= _('Windows uses it for menus');
    Exit;
  end;
  if isTypingKey and (ssCtrl in shift) and (ssAlt in shift) and
     not (ssShift in shift) then
  begin
    ADetail:= _('Types a character on some keyboards (AltGr)');
    Exit;
  end;

  if not CanRegisterSystemWide(Application.Handle, key, shift) then
  begin
    Result:= kuUsed;
    ADetail:= _('Taken by Windows or another program');
    Exit;
  end;

  Result:= kuFree;
  ADetail:= _('Free: nothing found using it');
end;

{-------------------------------------------------------------------------------
  Claude: show the chart.  Returns True with a free combination in AShortcut if
  the user chose one, which needs AOwnAction (the command it is for).
--------------------------------------------------------------------------------}
function ShowHotkeyChart(AOwner: TCustomForm; AOwnAction: TAction;
    out AShortcut: TShortcut): Boolean;
var
  dlg: TCEHotkeyChartDlg;
begin
  AShortcut:= 0;
  dlg:= TCEHotkeyChartDlg.Create(AOwner);
  try
    dlg.PopupParent:= AOwner;
    dlg.fCanPick:= AOwnAction <> nil;
    dlg.Examine(AOwnAction);
    Result:= (dlg.ShowModal = mrOK) and (dlg.fSelRow > -1);
    if Result then
    AShortcut:= ShortCut(ChartKeyCode(dlg.fSelKey), ChartShift(dlg.fSelRow));
  finally
    dlg.Free;
  end;
end;

{##############################################################################}

{-------------------------------------------------------------------------------
  Claude: translate the dialog; nothing is selected at first
--------------------------------------------------------------------------------}
procedure TCEHotkeyChartDlg.FormCreate(Sender: TObject);
begin
  CEGlobalTranslator.TranslateComponent(Self);
  fSelRow:= -1;
  fSelKey:= -1;
  ShowDetail(-1, -1);
end;

{-------------------------------------------------------------------------------
  Claude: check every combination in the chart, once, before it is shown
--------------------------------------------------------------------------------}
procedure TCEHotkeyChartDlg.Examine(AOwnAction: TAction);
var
  row, key: Integer;
begin
  for row:= 0 to cChartRows - 1 do
  begin
    for key:= 0 to cChartKeys - 1 do
    begin
      fUse[row, key]:= ExamineShortcut(
        ShortCut(ChartKeyCode(key), ChartShift(row)), AOwnAction,
        fDetail[row, key]);
    end;
  end;
end;

function TCEHotkeyChartDlg.RowName(ARow: Integer): String;
begin
  case ARow of
    1: Result:= 'Ctrl';
    2: Result:= 'Alt';
    3: Result:= 'Ctrl+Shift';
    4: Result:= 'Alt+Shift';
    else Result:= _('Key alone');
  end;
end;

{-------------------------------------------------------------------------------
  Claude: the chart has two bands, each a heading line plus cChartRows rows,
  with one empty line between them, one under the lower band and one for the
  legend
--------------------------------------------------------------------------------}
function TCEHotkeyChartDlg.RowHeight: Integer;
begin
  Result:= Chart.Height div (2 * (cChartRows + 1) + 3);
end;

// Claude: room for the row names, measured so it fits any font size
function TCEHotkeyChartDlg.LabelWidth: Integer;
var
  row, w: Integer;
begin
  if fLabelWidth = 0 then
  begin
    Chart.Canvas.Font:= Self.Font;
    for row:= 0 to cChartRows - 1 do
    begin
      w:= Chart.Canvas.TextWidth(RowName(row));
      if w > fLabelWidth then
      begin
        fLabelWidth:= w;
      end;
    end;
    Inc(fLabelWidth, 10);
  end;
  Result:= fLabelWidth;
end;

{-------------------------------------------------------------------------------
  Claude: where the cell for row ARow and key AKey is drawn
--------------------------------------------------------------------------------}
function TCEHotkeyChartDlg.CellRect(ARow, AKey: Integer): TRect;
var
  cellWidth, column, top: Integer;
begin
  cellWidth:= (Chart.Width - LabelWidth - 1) div cBandKeys;
  top:= RowHeight;
  column:= AKey;
  if AKey >= cBandKeys then
  begin
    column:= AKey - cBandKeys;
    Inc(top, (cChartRows + 2) * RowHeight);
  end;
  Result:= Bounds(LabelWidth + column * cellWidth, top + ARow * RowHeight,
                  cellWidth + 1, RowHeight + 1);
end;

{-------------------------------------------------------------------------------
  Claude: which cell is at X,Y?  False if there is none.
--------------------------------------------------------------------------------}
function TCEHotkeyChartDlg.CellAt(X, Y: Integer; out ARow, AKey: Integer): Boolean;
var
  row, key: Integer;
  r: TRect;
begin
  Result:= false;
  ARow:= -1;
  AKey:= -1;
  for row:= 0 to cChartRows - 1 do
  begin
    for key:= 0 to cChartKeys - 1 do
    begin
      r:= CellRect(row, key);
      // neighbours share their border pixels
      Dec(r.Right);
      Dec(r.Bottom);
      if PtInRect(r, Point(X, Y)) then
      begin
        ARow:= row;
        AKey:= key;
        Result:= true;
        Exit;
      end;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Claude: draw one cell.  Each kind has its own mark as well as its own color,
  so the chart can be read without telling the colors apart.
--------------------------------------------------------------------------------}
procedure TCEHotkeyChartDlg.PaintCell(ARect: TRect; AUse: TCEKeyUse);
var
  mark: String;
  size: TSize;
begin
  case AUse of
    kuFree: begin
      Chart.Canvas.Brush.Color:= $00C8F0C8;   // light green
      mark:= '';
    end;
    kuUsed: begin
      Chart.Canvas.Brush.Color:= $008080E0;   // red
      mark:= 'X';
    end;
    else begin
      Chart.Canvas.Brush.Color:= $00C8C8C8;   // gray
      mark:= '-';
    end;
  end;
  Chart.Canvas.Pen.Color:= clGray;
  Chart.Canvas.Pen.Width:= 1;
  Chart.Canvas.Rectangle(ARect);
  size:= Chart.Canvas.TextExtent(mark);
  Chart.Canvas.TextOut((ARect.Left + ARect.Right - size.cx) div 2,
                       (ARect.Top + ARect.Bottom - size.cy) div 2, mark);
end;

{-------------------------------------------------------------------------------
  Claude: draw both bands, the selected cell and the legend
--------------------------------------------------------------------------------}
procedure TCEHotkeyChartDlg.ChartPaint(Sender: TObject);
const
  cLegend: array[TCEKeyUse] of String = ('Free', 'Used', 'Best avoided');
var
  row, key, x, y, textTop: Integer;
  use: TCEKeyUse;
  r: TRect;
  s: String;
  keyName: String;
begin
  Chart.Canvas.Font:= Self.Font;
  textTop:= (RowHeight - Chart.Canvas.TextHeight('Ag')) div 2;
  // key names above each band
  for key:= 0 to cChartKeys - 1 do
  begin
    r:= CellRect(0, key);
    keyName:= ShortCutToText(ShortCut(ChartKeyCode(key), []));
    Chart.Canvas.Brush.Style:= bsClear;
    Chart.Canvas.TextOut((r.Left + r.Right - Chart.Canvas.TextWidth(keyName)) div 2,
                         r.Top - RowHeight + textTop, keyName);
  end;
  // row names to the left of each band
  for row:= 0 to cChartRows - 1 do
  begin
    Chart.Canvas.Brush.Style:= bsClear;
    Chart.Canvas.TextOut(0, CellRect(row, 0).Top + textTop, RowName(row));
    Chart.Canvas.TextOut(0, CellRect(row, cBandKeys).Top + textTop, RowName(row));
  end;
  // cells
  for row:= 0 to cChartRows - 1 do
  begin
    for key:= 0 to cChartKeys - 1 do
    begin
      Chart.Canvas.Brush.Style:= bsSolid;
      PaintCell(CellRect(row, key), fUse[row, key]);
    end;
  end;
  // selection
  if fSelRow > -1 then
  begin
    r:= CellRect(fSelRow, fSelKey);
    Chart.Canvas.Brush.Style:= bsClear;
    Chart.Canvas.Pen.Color:= clBlack;
    Chart.Canvas.Pen.Width:= 3;
    Chart.Canvas.Rectangle(r);
  end;
  // legend, under the lower band
  x:= LabelWidth;
  y:= Chart.Height - RowHeight;
  for use:= Low(TCEKeyUse) to High(TCEKeyUse) do
  begin
    Chart.Canvas.Brush.Style:= bsSolid;
    PaintCell(Bounds(x, y, RowHeight, RowHeight), use);
    s:= _(cLegend[use]);
    Chart.Canvas.Brush.Style:= bsClear;
    Chart.Canvas.TextOut(x + RowHeight + 6, y + textTop, s);
    Inc(x, RowHeight + Chart.Canvas.TextWidth(s) + 30);
  end;
end;

{-------------------------------------------------------------------------------
  Claude: describe a cell in the line under the chart, and set the Use button.
  With no cell (ARow < 0) a short instruction is shown.
--------------------------------------------------------------------------------}
procedure TCEHotkeyChartDlg.ShowDetail(ARow, AKey: Integer);
begin
  if ARow > -1 then
  label_detail.Caption:= ShortCutToText(ShortCut(ChartKeyCode(AKey),
    ChartShift(ARow))) + '  -  ' + fDetail[ARow, AKey]
  else
  label_detail.Caption:= _('Point at a box to see what it is.');
  but_use.Enabled:= fCanPick and (fSelRow > -1) and
                    (fUse[fSelRow, fSelKey] = kuFree);
end;

procedure TCEHotkeyChartDlg.ChartMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
var
  row, key: Integer;
begin
  if CellAt(X, Y, row, key) then
  ShowDetail(row, key)
  else
  ShowDetail(fSelRow, fSelKey);
end;

procedure TCEHotkeyChartDlg.ChartMouseLeave(Sender: TObject);
begin
  ShowDetail(fSelRow, fSelKey);
end;

{-------------------------------------------------------------------------------
  Claude: a click selects a box
--------------------------------------------------------------------------------}
procedure TCEHotkeyChartDlg.ChartMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  row, key: Integer;
begin
  if (Button = mbLeft) and CellAt(X, Y, row, key) then
  begin
    fSelRow:= row;
    fSelKey:= key;
    ShowDetail(row, key);
    Chart.Invalidate;
  end;
end;

{-------------------------------------------------------------------------------
  Claude: double-clicking a free box is the same as selecting it and Use
--------------------------------------------------------------------------------}
procedure TCEHotkeyChartDlg.ChartDblClick(Sender: TObject);
var
  p: TPoint;
  row, key: Integer;
begin
  p:= Chart.ScreenToClient(Mouse.CursorPos);
  if CellAt(p.X, p.Y, row, key) and (row = fSelRow) and (key = fSelKey) and
     but_use.Enabled then
  begin
    ModalResult:= mrOK;
  end;
end;

end.
