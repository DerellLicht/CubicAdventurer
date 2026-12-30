//******************************************************************************
//  CubicExplorer                                                                             
//  Version: 0.90                                                                             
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
//                                                                                            
//  The Original Code is fCE_OptionsPage_General.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit fCE_OptionsPage_Advanced;

interface

uses
  // CE Units
  fCE_OptionsDialog, fCE_OptionsCustomPage, CE_LanguageEngine, CE_AppSettings,
  // JVCL
  JvExControls, JvInspector, JvComponentBase, 
  // System Units
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, SpTBXItem, SpTBXControls, SpTBXEditors;

type
  TJvCustomInspectorHack = class(TJvCustomInspector);
  TJvCustomInspectorItemHack = class(TJvCustomInspectorItem);
  
  TCEInspector_Painter = class(TJvInspectorBorlandPainter)
  protected
    procedure DoPaint; override;
  end;

  TCEOptionsPage_Advanced = class(TCEOptionsCustomPage)
    Inspector: TJvInspector;
    SpTBXLabel1: TSpTBXLabel;
    label_search: TSpTBXLabel;
    edit_search: TSpTBXEdit;
    procedure edit_searchChange(Sender: TObject);
    procedure InspectorItemValueChanged(Sender: TObject;
      Item: TJvCustomInspectorItem);
  private
    Painter: TCEInspector_Painter;
    function FilterItem(AItem: TJvCustomInspectorItem; const AText: string;
        AParentMatched: Boolean; ADepth: Integer): Boolean;
    { Private declarations }
  public
    constructor Create(AOwner: TComponent); override;
    class procedure GetPageInfo(out AName, ATitle, APath: WideString;
        out AImageIndex, APosition: Integer); override;
    procedure AddComponents;
    procedure ApplySettings; override;
    procedure HandleShow; override;
    { Public declarations }
  end;

implementation

uses
  Main, fCE_FileView;

{$R *.dfm}

{-------------------------------------------------------------------------------
  Create an instance of TCEOptionsPage_General
-------------------------------------------------------------------------------}
constructor TCEOptionsPage_Advanced.Create(AOwner: TComponent);
begin
  inherited;
  Painter:= TCEInspector_Painter.Create(self);
  Inspector.Painter:= Painter;
  Inspector.Style:= isItemPainter;
  LoadPageInfo;
  AddComponents;
  Inspector.Root.ExpandItems(false);
end;

{-------------------------------------------------------------------------------
  HandleShow: scale the inspector metrics from the control's PPI once it is
  parented to the Options dialog. TJvInspector keeps fixed ItemHeight/Divider
  values from the form file.
-------------------------------------------------------------------------------}
procedure TCEOptionsPage_Advanced.HandleShow;
var
  ppi, size: Integer;
  bmp: TBitmap;

  procedure BuildButton(AExpand: Boolean);
  var
    src: TBitmap;
  begin
    src:= TBitmap.Create;
    try
      src.SetSize(9, 9);
      src.Canvas.Brush.Color:= clWhite;
      src.Canvas.Pen.Color:= clBlack;
      src.Canvas.Rectangle(0, 0, 9, 9);
      src.Canvas.MoveTo(2, 4);
      src.Canvas.LineTo(7, 4);
      if AExpand then
      begin
        src.Canvas.MoveTo(4, 2);
        src.Canvas.LineTo(4, 7);
      end;
      bmp.SetSize(size, size);
      bmp.Canvas.Brush.Color:= clWhite;
      bmp.Canvas.FillRect(Rect(0, 0, size, size));
      bmp.Canvas.StretchDraw(Rect(0, 0, size, size), src);
    finally
      src.Free;
    end;
  end;

begin
  inherited;
  ppi:= Inspector.CurrentPPI;
  if ppi <= 0 then
    ppi:= 96;
  Inspector.ItemHeight:= MulDiv(17, ppi, 96);
  Inspector.Divider:= MulDiv(200, ppi, 96);
  size:= MulDiv(9, ppi, 96);
  if size < 9 then
    size:= 9;
  if size > 9 then
  begin
    bmp:= TBitmap.Create;
    try
      BuildButton(false);
      Inspector.CollapseButton:= bmp;
      BuildButton(true);
      Inspector.ExpandButton:= bmp;
    finally
      bmp.Free;
    end;
  end;
end;

{-------------------------------------------------------------------------------
  Get PageInfo: name, title, path, icon and sort position of this page. The Options
  dialog calls this to build its page tree without creating the page.
-------------------------------------------------------------------------------}
class procedure TCEOptionsPage_Advanced.GetPageInfo(out AName, ATitle, APath: WideString;
    out AImageIndex, APosition: Integer);
begin
  AName:= _('Advanced');
  ATitle:= _('Advanced Settings');
  APath:= 'Advanced';
  AImageIndex:= 3;
  APosition:= 5;
end;

{-------------------------------------------------------------------------------
  On Inspector.ItemValueChanged
  Claude: the value is already set, so refresh the views and save it here. The
  page never marks the dialog modified, which leaves Apply disabled.
-------------------------------------------------------------------------------}
procedure TCEOptionsPage_Advanced.InspectorItemValueChanged(Sender: TObject;
  Item: TJvCustomInspectorItem);
begin
  inherited;
  ApplySettings;
  MainForm.SaveSettingsNow;
end;

{-------------------------------------------------------------------------------
  Add Components
-------------------------------------------------------------------------------}
procedure TCEOptionsPage_Advanced.AddComponents;
var
  i: Integer;
  item: TCEAppSettingItem;              
begin
  Inspector.Clear;
  for i:= 0 to GlobalAppSettings.Count - 1 do
  begin
    item:= GlobalAppSettings.Items[i];
    if item.ShowInEditor then
    Inspector.AddComponent(item.ObjectToSave, item.NodeName);
  end;
end;

{-------------------------------------------------------------------------------
  Claude: hide AItem unless its name, a parent's name or a child's name contains
  AText (already lower case; empty matches everything). Returns True if shown.
  Hidden items must also be collapsed, or the inspector still lists their children.
-------------------------------------------------------------------------------}
function TCEOptionsPage_Advanced.FilterItem(AItem: TJvCustomInspectorItem;
    const AText: string; AParentMatched: Boolean; ADepth: Integer): Boolean;
var
  i: Integer;
  matched, childShown: Boolean;
begin
  matched:= AParentMatched or (AText = '') or
      (Pos(AText, AnsiLowerCase(AItem.DisplayName)) > 0);
  childShown:= false;
  for i:= 0 to AItem.Count - 1 do
  begin
    if FilterItem(AItem.Items[i], AText, matched, ADepth + 1) then
    begin
      childShown:= true;
    end;
  end;
  Result:= matched or childShown;
  AItem.Hidden:= not Result;
  // Open a matching section, and whatever leads to a match further down
  AItem.Expanded:= (AText <> '') and childShown and ((ADepth = 0) or not matched);
end;

{-------------------------------------------------------------------------------
  Claude: filter the list as the user types in the Search box
-------------------------------------------------------------------------------}
procedure TCEOptionsPage_Advanced.edit_searchChange(Sender: TObject);
var
  i: Integer;
  search: string;
begin
  search:= AnsiLowerCase(Trim(edit_search.Text));
  Inspector.SelectedIndex:= -1;
  Inspector.BeginUpdate;
  try
    for i:= 0 to Inspector.Root.Count - 1 do
    begin
      FilterItem(Inspector.Root.Items[i], search, false, 0);
    end;
  finally
    Inspector.EndUpdate;
  end;
  Inspector.TopIndex:= 0;
end;

{-------------------------------------------------------------------------------
  Apply Settings
-------------------------------------------------------------------------------}
procedure TCEOptionsPage_Advanced.ApplySettings;
begin
  GlobalFileViewSettings.SendChanges;
end;

{##############################################################################}

{-------------------------------------------------------------------------------
  Do Paint
-------------------------------------------------------------------------------}
procedure TCEInspector_Painter.DoPaint;
var
  TmpRect: TRect;
begin
  Canvas.Brush.Style:= bsSolid;
  TmpRect := Rects[iprItem];
  if (Item = TJvCustomInspectorHack(Inspector).Selected) and (not TJvCustomInspectorItemHack(Item).IsCategory) then
  begin
    TmpRect.Left:= Rects[iprButtonArea].Right - 2;
    Canvas.Brush.Color:= clHighlight;
    Canvas.FillRect(TmpRect);
    TmpRect:= Rects[iprValueArea];
    Canvas.Brush.Color:= clWindow;
    Canvas.FillRect(TmpRect);

    InflateRect(TmpRect, 0, 1);
    TmpRect.Top:= TmpRect.Top - 1;
    TmpRect.Left:= TmpRect.Left - 2;
    TmpRect.Right:= TmpRect.Right + 2;
    Frame3D(Canvas, TmpRect, clGray, clWhite, 1);
    Frame3D(Canvas, TmpRect, clGray, cl3DLight, 1);
    PaintDivider(TmpRect.Left + TJvCustomInspectorHack(Inspector).DividerAbs, Pred(TmpRect.Top), TmpRect.Bottom);
    Canvas.Font.Color:= clHighlightText;
    Canvas.Font.Style:= [];
  end
  else if not TJvCustomInspectorItemHack(Item).IsCategory then
  begin
    Canvas.Brush.Color:= clWindow;
    Canvas.FillRect(TmpRect);
    PaintDivider(TmpRect.Left + TJvCustomInspectorHack(Inspector).DividerAbs, Pred(TmpRect.Top), TmpRect.Bottom);
    Canvas.Font.Color:= clWindowText;
    Canvas.Font.Style:= [];

    TmpRect.Right:= Rects[iprButtonArea].Right-3;
    Canvas.Brush.Color:= clBtnFace;
    Canvas.FillRect(TmpRect);
  end
  else
  begin
    if Item.Expanded then
    Canvas.Brush.Color:= clWindow
    else
    Canvas.Brush.Color:= clBtnFace;
    Canvas.FillRect(TmpRect);
    Canvas.Font.Color:= clBtnText;
    Canvas.Font.Style:= [fsBold];
  end;

  Canvas.Brush.Style:= bsClear;
  Item.DrawName(Canvas);
  ApplyValueFont;
  Item.DrawValue(Canvas);

  if ButtonImage <> nil then
  Canvas.CopyRect(Rects[iprBtnDstRect], ButtonImage.Canvas, Rects[iprBtnSrcRect]);
end;

{##############################################################################}

initialization
  RegisterOptionsPageClass(TCEOptionsPage_Advanced);

finalization

end.
