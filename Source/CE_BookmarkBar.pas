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
//  The Original Code is CE_BookmarkBar.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit CE_BookmarkBar;

interface

uses
  // CE Units
  CE_GlobalCtrl, dCE_Actions, fCE_BookmarkPanel, CE_Bookmarks,
  CE_BookmarkTree, CE_LanguageEngine, CE_Toolbar,
  // Toolbar2K
  TB2Item,
  // SpTBXLib
  SpTBXItem, SpTBXSkins,
  // VirtualTree
  VirtualTrees, VirtualTrees.Types, VirtualTrees.BaseTree,
  // VSTools
  MPCommonUtilities, MPCommonObjects, MPShellUtilities,
  // System Units
  Classes, Graphics, ImgList, Windows, ShlObj, SysUtils, Controls;

type
  TTBCustomItemHack = class(TTBCustomItem);

  TCEBookmarkItem = class(TSpTBXItem)
  protected
    procedure DoDrawCaption(ACanvas: TCanvas; ClientAreaRect: TRect; State:
        TSpTBXSkinStatesType; var ACaption: string; var CaptionRect: TRect; var
        CaptionFormat: Cardinal; IsTextRotated: Boolean; const PaintStage:
        TSpTBXPaintStage; var PaintDefault: Boolean); override;
    procedure DoDrawImage(ACanvas: TCanvas; State: TSpTBXSkinStatesType; const
        PaintStage: TSpTBXPaintStage; var AImageList: TCustomImageList; var
        AImageIndex: Integer; var ARect: TRect; var PaintDefault: Boolean);
        override;
  public
    BookmarkData: PCEBookData;
    procedure Click; override;
  end;

  TCEBookmarkSubItem = class(TSpTBXSubmenuItem)
  private
  protected
    procedure DoDrawCaption(ACanvas: TCanvas; ClientAreaRect: TRect; State:
        TSpTBXSkinStatesType; var ACaption: string; var CaptionRect: TRect; var
        CaptionFormat: Cardinal; IsTextRotated: Boolean; const PaintStage:
        TSpTBXPaintStage; var PaintDefault: Boolean); override;
    procedure DoDrawImage(ACanvas: TCanvas; State: TSpTBXSkinStatesType; const
        PaintStage: TSpTBXPaintStage; var AImageList: TCustomImageList; var
        AImageIndex: Integer; var ARect: TRect; var PaintDefault: Boolean);
        override;
    procedure DoPopup(Sender: TTBCustomItem; FromLink: Boolean); override;
  public
    BookmarkData: PCEBookData;
    BookmarkNode: PVirtualNode;
    BookmarkTree: TCEBookmarkTree;
    LargeIcons: Boolean;
    procedure Click; override;
  end;

  TCEOpenAllBookmarksItem = class(TSpTBXItem)
  public
    constructor Create(AOwner: TComponent); override;
    procedure Click; override;
    procedure OpenAll;
  end;

  // Menu item "Bookmark current folder": adds the folder of the active tab to
  // the bookmarks without the Bookmarks panel having to be open.
  TCEAddCurrentFolderItem = class(TSpTBXItem)
  public
    constructor Create(AOwner: TComponent); override;
    procedure Click; override;
  end;


  TCEBookmarkToolbar = class(TCEToolbar)
  private
  protected
    procedure SetLargeImages(const Value: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Populate;
  end;

procedure PopulateBookmarkItem(RootItem: TTBCustomItem; BookmarkTree:
    TCEBookmarkTree; OpenAllToRoot: Boolean = false; LargeIcons: Boolean =
    false; AddCurrentFolder: Boolean = false);

var
  UpdatingBookmarkItems: Boolean = false;

implementation

uses
  CE_StdBookmarkComps, CE_Utils, dCE_Input, dCE_Images;

{##############################################################################}
// TCEAddCurrentFolderItem

{*------------------------------------------------------------------------------
  Create an instance of TCEAddCurrentFolderItem
-------------------------------------------------------------------------------}
constructor TCEAddCurrentFolderItem.Create(AOwner: TComponent);
begin
  inherited;
  Self.Caption:= _('Bookmark current folder');
  Self.CustomHeight:= 24;
  Self.DisplayMode:= nbdmImageAndText;
  Self.Images:= CE_Images.SmallIcons;
  Self.ImageIndex:= 18; // same icon as the Bookmarks panel
end;

{*------------------------------------------------------------------------------
  Add the active tab's folder to the bookmarks. The work is queued instead of
  done here: adding a bookmark rebuilds the Bookmarks menu, which frees this
  very item, and that must not happen while its Click is still running.
-------------------------------------------------------------------------------}
procedure TCEAddCurrentFolderItem.Click;
begin
  inherited;
  TThread.ForceQueue(nil,
    procedure
    begin
      CEBookmarkPanel.AddCurrentFolder;
    end);
end;

{*------------------------------------------------------------------------------
  Claude: give a bookmark menu entry a tooltip with its drive and path. Menus
  only show a tooltip when tboShowHint is set on the item. Entries without a
  target of their own (categories, sessions) are left alone.
-------------------------------------------------------------------------------}
procedure SetPathHint(Item: TSpTBXItem; Comp: TCECustomBookComp);
var
  path: WideString;
begin
  if not (Comp is TCENormalItemComp) then
  Exit;

  CETrace('tooltip path begin: ' + Comp.Title); // Claude: TEMPORARY startup trace
  path:= TCENormalItemComp(Comp).NameParseAddress;
  CETrace('tooltip path end: ' + path); // Claude: TEMPORARY startup trace
  if path <> '' then
  begin
    Item.Hint:= path;
    Item.Options:= Item.Options + [tboShowHint];
  end;
end;

{*------------------------------------------------------------------------------
  Populate BookmarkItem
-------------------------------------------------------------------------------}
procedure PopulateBookmarkItem(RootItem: TTBCustomItem; BookmarkTree:
    TCEBookmarkTree; OpenAllToRoot: Boolean = false; LargeIcons: Boolean =
    false; AddCurrentFolder: Boolean = false);
var
  sep: TSpTBXSeparatorItem;
  openAll: TCEOpenAllBookmarksItem;
  chItem: TSpTBXItem;
  chNode: PVirtualNode;
  data: PCEBookData;
begin
  UpdatingBookmarkItems:= true;
  try
    RootItem.Clear;

    if not assigned(BookmarkTree) then
    Exit;

    // "Bookmark current folder" is always the first entry of the Bookmarks menu.
    // A separator follows it, except when "Open All in Tabs" is the second
    // entry (it is shown at the top); the two sit together without one.
    if AddCurrentFolder then
    begin
      RootItem.Add(TCEAddCurrentFolderItem.Create(RootItem));
      if not (CEBookmarkPanel.Settings.ShowOpenAllItem and OpenAllToRoot and
          CEBookmarkPanel.Settings.ShowOpenAllAtTop) then
      begin
        sep:= TSpTBXSeparatorItem.Create(RootItem);
        RootItem.Add(sep);
      end;
    end;

    // Show "Open All in Tabs" at top of the menu (Opera style)
    if CEBookmarkPanel.Settings.ShowOpenAllItem and OpenAllToRoot and CEBookmarkPanel.Settings.ShowOpenAllAtTop then
    begin
      openAll:= TCEOpenAllBookmarksItem.Create(RootItem);
      openAll.CustomHeight:= 24;
      RootItem.Add(openAll);
      sep:= TSpTBXSeparatorItem.Create(RootItem);
      RootItem.Add(sep);
    end;

    // Add bookmark items
    chNode:= BookmarkTree.GetFirst;
    while assigned(chNode) do
    begin
      data:= BookmarkTree.GetNodeData(chNode);
      if chNode.ChildCount > 0 then
      begin
        chItem:= TCEBookmarkSubItem.Create(RootItem);
        TCEBookmarkSubItem(chItem).BookmarkNode:= chNode;
        TCEBookmarkSubItem(chItem).BookmarkData:= data;
        TCEBookmarkSubItem(chItem).BookmarkTree:= BookmarkTree;
        TCEBookmarkSubItem(chItem).LargeIcons:= LargeIcons;
        if data.BookComp.SubMenuOnly then
        chItem.Options:= chItem.Options + [tboDropdownArrow]
        else
        TTBCustomItemHack(chItem).ItemStyle:= TTBCustomItemHack(chItem).ItemStyle + [tbisCombo];
      end
      else
      begin
        chItem:= TCEBookmarkItem.Create(RootItem);
        TCEBookmarkItem(chItem).BookmarkData:= data;
      end;

      chItem.Caption:= data.BookComp.Title;
      chItem.DisplayMode:= nbdmImageAndText;
      if LargeIcons then
      begin
        if data.BookComp.ImageList = SmallSysImages then
        chItem.Images:= LargeSysImages
        else
        chItem.Images:= data.BookComp.ImageList;
      end
      else
      chItem.Images:= data.BookComp.ImageList;
      
      chItem.ImageIndex:= data.BookComp.GetImageIndex;
      SetPathHint(chItem, data.BookComp);

      RootItem.Add(chItem);
      chNode:= chNode.NextSibling;
    end;
    
    // Show "Open All in Tabs" at bottom of the menu (Firefox style)
    if CEBookmarkPanel.Settings.ShowOpenAllItem and OpenAllToRoot and not CEBookmarkPanel.Settings.ShowOpenAllAtTop then
    begin
      sep:= TSpTBXSeparatorItem.Create(RootItem);
      RootItem.Add(sep);
      openAll:= TCEOpenAllBookmarksItem.Create(RootItem);
      openAll.CustomHeight:= 24;
      RootItem.Add(openAll);
    end;
  finally
    UpdatingBookmarkItems:= false;
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Create an instance of TCEBookmarkToolbar
-------------------------------------------------------------------------------}
constructor TCEBookmarkToolbar.Create(AOwner: TComponent);
begin
  inherited;
  Self.Customizable:= false;
end;

{*------------------------------------------------------------------------------
  Populate toolbar
-------------------------------------------------------------------------------}
procedure TCEBookmarkToolbar.Populate;
begin
  self.BeginUpdate;
  PopulateBookmarkItem(Self.Items, CEBookmarkPanel.BookmarkTree, false);
  self.EndUpdate;
end;

{-------------------------------------------------------------------------------
  Set Large Images
-------------------------------------------------------------------------------}
procedure TCEBookmarkToolbar.SetLargeImages(const Value: Boolean);
begin
  Inherited;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Handle Click
-------------------------------------------------------------------------------}
procedure TCEBookmarkItem.Click;
var
  ss: TShiftState;
begin
  if UpdatingBookmarkItems then
  Exit;
  
  ss:= GetShiftState;
  Include(ss, ssLeft);
  
  if ss = [ssLeft] then
  BookmarkData.BookComp.MouseClick([ssLeft, ssDouble], mbLeft)
  else if (ss = [ssLeft, ssAlt]) or (ss = [ssLeft, ssCtrl]) then
  BookmarkData.BookComp.MouseClick([ssMiddle], mbMiddle)
  else if (ss = [ssLeft, ssAlt, ssShift]) or (ss = [ssLeft, ssCtrl, ssShift]) then
  BookmarkData.BookComp.MouseClick([ssMiddle, ssShift], mbMiddle);

  // make CE visible (we want this because users might open bookmarks from tray)
  PostMessage(CEInput.MsgInput.Handle, WM_MakeVisible, 0, 0);
end;

{*------------------------------------------------------------------------------
  Called when on Caption draw
-------------------------------------------------------------------------------}
procedure TCEBookmarkItem.DoDrawCaption(ACanvas: TCanvas; ClientAreaRect:
    TRect; State: TSpTBXSkinStatesType; var ACaption: string; var
    CaptionRect: TRect; var CaptionFormat: Cardinal; IsTextRotated: Boolean;
    const PaintStage: TSpTBXPaintStage; var PaintDefault: Boolean);
begin
{ TODO : Fix this }
//  if assigned(BookmarkData.BookComp) then
//  begin
//    if BookmarkData.BookComp.Ghosted then
//    begin
//      FillChar(ii, SizeOf(TTBXItemInfo), 0);
//      ii.ViewType := TVT_NORMALTOOLBAR;
//      ii.ItemOptions := IO_APPACTIVE or IO_TOOLBARSTYLE;
//      ii.Pushed := false;
//      ii.Selected := false;
//      ii.HoverKind := hkMouseHover;
//      ii.Enabled:= false;
//      ACanvas.Font.Color:= CurrentTheme.GetItemTextColor(ii);
//    end
//  end;
  inherited;
end;

{*------------------------------------------------------------------------------
  Get's calles on image draw
-------------------------------------------------------------------------------}
procedure TCEBookmarkItem.DoDrawImage(ACanvas: TCanvas; State:
    TSpTBXSkinStatesType; const PaintStage: TSpTBXPaintStage; var AImageList:
    TCustomImageList; var AImageIndex: Integer; var ARect: TRect; var
    PaintDefault: Boolean);
begin
  inherited;
  if not UpdatingBookmarkItems and assigned(BookmarkData) then
  begin
    if assigned(BookmarkData.BookComp) then
    begin
      AImageIndex:= BookmarkData.BookComp.GetImageIndex(false);
    end;
  end;
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Handle Click
-------------------------------------------------------------------------------}
procedure TCEBookmarkSubItem.Click;
var
  ss: TShiftState;
begin
  if UpdatingBookmarkItems then
  Exit;
  
  ss:= GetShiftState;
  Include(ss, ssLeft);
  
  if ss = [ssLeft] then
  BookmarkData.BookComp.MouseClick([ssLeft, ssDouble], mbLeft)
  else if (ss = [ssLeft, ssAlt]) or (ss = [ssLeft, ssCtrl]) then
  BookmarkData.BookComp.MouseClick([ssMiddle], mbMiddle)
  else if (ss = [ssLeft, ssAlt, ssShift]) or (ss = [ssLeft, ssCtrl, ssShift]) then
  BookmarkData.BookComp.MouseClick([ssMiddle, ssShift], mbMiddle);

  // PostMessage(CEInput.MsgInput.Handle, WM_MakeVisible, 0, 0); // why is this called?
end;

{*------------------------------------------------------------------------------
  Called when on Caption draw
-------------------------------------------------------------------------------}
procedure TCEBookmarkSubItem.DoDrawCaption(ACanvas: TCanvas; ClientAreaRect:
    TRect; State: TSpTBXSkinStatesType; var ACaption: string; var
    CaptionRect: TRect; var CaptionFormat: Cardinal; IsTextRotated: Boolean;
    const PaintStage: TSpTBXPaintStage; var PaintDefault: Boolean);
begin
{ TODO : Fix this }
//  if assigned(BookmarkData.BookComp) then
//  begin
//    if BookmarkData.BookComp.Ghosted then
//    begin
//      FillChar(ii, SizeOf(TTBXItemInfo), 0);
//      ii.ViewType := TVT_NORMALTOOLBAR;
//      ii.ItemOptions := IO_APPACTIVE or IO_TOOLBARSTYLE;
//      ii.Pushed := false;
//      ii.Selected := false;
//      ii.HoverKind := hkMouseHover;
//      ii.Enabled:= false;
//      ACanvas.Font.Color:= CurrentTheme.GetItemTextColor(ii);
//    end
//  end;
  inherited;
end;

{*------------------------------------------------------------------------------
  Get's calles on image draw
-------------------------------------------------------------------------------}
procedure TCEBookmarkSubItem.DoDrawImage(ACanvas: TCanvas; State:
    TSpTBXSkinStatesType; const PaintStage: TSpTBXPaintStage; var AImageList:
    TCustomImageList; var AImageIndex: Integer; var ARect: TRect; var
    PaintDefault: Boolean);
begin
  inherited;
{ TODO : Fix this }  
//  if assigned(BookmarkData) then
//  begin
//    if assigned(BookmarkData.BookComp) then
//    begin
//      AImageIndex:= BookmarkData.BookComp.GetImageIndex(ItemInfo.Pushed and (ItemInfo.ComboPart = cpCombo));
//    end;
//  end;
end;

{-------------------------------------------------------------------------------
  DoPopup
-------------------------------------------------------------------------------}
procedure TCEBookmarkSubItem.DoPopup(Sender: TTBCustomItem; FromLink: Boolean);
var
  chItem: TSpTBXItem;
  chNode: PVirtualNode;
  data: PCEBookData;
  sep: TSpTBXSeparatorItem;
  openAll: TCEOpenAllBookmarksItem;    
begin
  inherited;

  if not (Sender is TCEBookmarkSubItem) then
  Exit;

  Sender.Clear;

  // Show "Open All in Tabs" at top of the menu (Opera style)
  if CEBookmarkPanel.Settings.ShowOpenAllItem and CEBookmarkPanel.Settings.ShowOpenAllAtTop then
  begin
    // open all item
    openAll:= TCEOpenAllBookmarksItem.Create(Sender);
    openAll.CustomHeight:= 24;
    Sender.Add(openAll);
    // separator
    sep:= TSpTBXSeparatorItem.Create(Sender);
    Sender.Add(sep);
  end;

  chNode:= TCEBookmarkSubItem(Sender).BookmarkNode.FirstChild;
  while assigned(chNode) do
  begin
    data:= BookmarkTree.GetNodeData(chNode);
    if chNode.ChildCount > 0 then
    begin
      chItem:= TCEBookmarkSubItem.Create(Sender);
      TCEBookmarkSubItem(chItem).BookmarkData:= data;
      TCEBookmarkSubItem(chItem).BookmarkNode:= chNode;
      TCEBookmarkSubItem(chItem).BookmarkTree:= BookmarkTree;
      TCEBookmarkSubItem(chItem).LargeIcons:= LargeIcons;
      if data.BookComp.SubMenuOnly then
      chItem.Options:= chItem.Options + [tboDropdownArrow]
      else
      TTBCustomItemHack(chItem).ItemStyle:= TTBCustomItemHack(chItem).ItemStyle + [tbisCombo];
    end
    else
    begin
      chItem:= TCEBookmarkItem.Create(Sender);
      TCEBookmarkItem(chItem).BookmarkData:= data;
    end;

    chItem.Caption:= data.BookComp.Title;
    chItem.DisplayMode:= nbdmImageAndText;
    if LargeIcons then
    begin
      if data.BookComp.ImageList = SmallSysImages then
      chItem.Images:= LargeSysImages
      else
      chItem.Images:= data.BookComp.ImageList;
    end
    else
    chItem.Images:= data.BookComp.ImageList;

    chItem.ImageIndex:= data.BookComp.GetImageIndex;
    SetPathHint(chItem, data.BookComp);

    Sender.Add(chItem);
    chNode:= chNode.NextSibling;
  end;
  
  // Show "Open All in Tabs" at bottom of the menu (Firefox style)
  if CEBookmarkPanel.Settings.ShowOpenAllItem and not CEBookmarkPanel.Settings.ShowOpenAllAtTop then
  begin
    // separator
    sep:= TSpTBXSeparatorItem.Create(Sender);
    Sender.Add(sep);
    // open all item
    openAll:= TCEOpenAllBookmarksItem.Create(Sender);
    openAll.CustomHeight:= 24;
    Sender.Add(openAll);
  end;  
end;

{##############################################################################}

{*------------------------------------------------------------------------------
  Create an instance of TCEOpenAllBookmarksItem
-------------------------------------------------------------------------------}
constructor TCEOpenAllBookmarksItem.Create(AOwner: TComponent);
begin
  inherited;
  Self.Caption:= _('Open All in Tabs');
end;

{*------------------------------------------------------------------------------
  Handle Click
-------------------------------------------------------------------------------}
procedure TCEOpenAllBookmarksItem.Click;
var
  root: TTBCustomItem;
begin
  root:= Self.Parent;
  if not assigned(root) then
  Exit;

  OpenAll;
end;

{*------------------------------------------------------------------------------
  Open all items: every folder bookmark in the menu this item belongs to opens
  in its own tab. File bookmarks, categories and sessions are skipped.
-------------------------------------------------------------------------------}
procedure TCEOpenAllBookmarksItem.OpenAll;
var
  comp: TCECustomBookComp;
  i: Integer;
  root: TTBCustomItem;
  item: TTBCustomItem;
begin
  root:= Self.Parent;
  if not assigned(root) then
  Exit;

  for i:= 0 to root.Count - 1 do
  begin
    item:= root.Items[i];
    if item is TCEBookmarkItem then
    comp:= TCEBookmarkItem(item).BookmarkData.BookComp
    else if item is TCEBookmarkSubItem then
    comp:= TCEBookmarkSubItem(item).BookmarkData.BookComp
    else
    comp:= nil;

    if (comp is TCENormalItemComp) and TCENormalItemComp(comp).IsFolder then
    begin
      comp.MouseClick([ssShift,ssMiddle],mbMiddle);
    end;
  end;
end;

end.
