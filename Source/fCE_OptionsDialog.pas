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
//  The Original Code is fCE_OptionsDialog.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit fCE_OptionsDialog;

interface

uses
  // CE Units
  fCE_OptionsCustomPage, CE_LanguageEngine,
  // VirtualTree
  VirtualTrees, VirtualTrees.Types, VirtualTrees.BaseTree, VirtualTrees.DrawTree,
  // SpTBXLib
  SpTBXSkins, SpTBXControls, SpTBXTabs, // Claude: SpTBXControls for the skinned buttons
  // System Units
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, StdCtrls, Contnrs, ImgList,
  Vcl.ImageCollection, Vcl.VirtualImageList;

type
  PPageData = ^APageData;
  APageData = record
    PageName: WideString;
    PagePath: WideString;
    Page: TCEOptionsCustomPage;
    PageClass: TCEOptionsCustomPageClass;
    ImageIndex: Integer;
    Position: Integer;
  end;

  TCEOptionsDialog = class(TForm)
    MainPanel: TPanel;
    BottomPanel: TPanel;
    PagePanel: TPanel;
    but_ok: TSpTBXButton;
    but_cancel: TSpTBXButton;
    but_apply: TSpTBXButton;
    PageContainer: TPanel;
    PageTitlePanel: TPanel;
    SmallImageListCollection: TImageCollection;
    SmallImageList: TVirtualImageList;
    PageTree: TVirtualDrawTree;
    LargeImageListCollection: TImageCollection;
    LargeImageList: TVirtualImageList;
    procedure but_applyClick(Sender: TObject);
    procedure but_cancelClick(Sender: TObject);
    procedure but_okClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure PageTreeAfterCellPaint(Sender: TBaseVirtualTree; TargetCanvas:
        TCanvas; Node: PVirtualNode; Column: TColumnIndex; CellRect: TRect);
    procedure PageTreeAfterItemPaint(Sender: TBaseVirtualTree; TargetCanvas:
        TCanvas; Node: PVirtualNode; ItemRect: TRect);
    procedure PageTreeChange(Sender: TBaseVirtualTree; Node: PVirtualNode);
    procedure PageTreeCompareNodes(Sender: TBaseVirtualTree; Node1, Node2:
        PVirtualNode; Column: TColumnIndex; var Result: Integer);
    procedure PageTreeGetNodeWidth(Sender: TBaseVirtualTree; HintCanvas: TCanvas;
        Node: PVirtualNode; Column: TColumnIndex; var NodeWidth: TDimension);
    procedure PageTreeMeasureItem(Sender: TBaseVirtualTree; TargetCanvas: TCanvas;
        Node: PVirtualNode; var NodeHeight: TDimension);
  private
    fActivePage: TCEOptionsCustomPage;
    fModified: Boolean;
    PageList: TObjectList;
    function GetNodeLevel(ANode: PVirtualNode): Cardinal;
    procedure SetActivePage(const Value: TCEOptionsCustomPage);
    procedure SetModified(const Value: Boolean);
    procedure ApplyTheme;
    procedure WMSpSkinChange(var Message: TMessage); message WM_SPSKINCHANGE;
    { Private declarations }
  protected
    function CreatePageNode(PagePath: String): PVirtualNode;
    procedure CreatePages;
    function EnsurePage(ANode: PVirtualNode): TCEOptionsCustomPage;
    procedure CreateParams(var Params: TCreateParams); override;
    function FindPageNode(PagePath: String): PVirtualNode;
    procedure SelectActivePageFromTree;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure ApplyAll;
    procedure PrepareToShow;
    procedure RefreshAll;
    procedure ThemeReset;
    property ActivePage: TCEOptionsCustomPage read fActivePage write SetActivePage;
    property Modified: Boolean read fModified write SetModified;
  end;

function GetOptionsPageClassList: TClassList;
procedure RegisterOptionsPageClass(PageClass: TCEOptionsCustomPageClass);
procedure UnRegisterOptionsPageClass(PageClass: TCEOptionsCustomPageClass);

procedure ShowOptionsDialog;

var
  CEOptionsDialog: TCEOptionsDialog = nil;

implementation

uses
  System.Types,
  fCE_OptionsPage_Advanced, MPCommonUtilities, CE_WideCompat, Main;

{$R *.dfm}

var
  fOptionsPageClassList: TClassList;

{*------------------------------------------------------------------------------
  Get Options PageClass List
-------------------------------------------------------------------------------}
function GetOptionsPageClassList: TClassList;
begin
  if not assigned(fOptionsPageClassList) then
  fOptionsPageClassList:= TClassList.Create;
  Result:= fOptionsPageClassList;
end;

{*------------------------------------------------------------------------------
  Register Options PageClass
-------------------------------------------------------------------------------}
procedure RegisterOptionsPageClass(PageClass: TCEOptionsCustomPageClass);
begin
  GetOptionsPageClassList.Add(PageClass);
end;

{*------------------------------------------------------------------------------
  UnRegister Options PageClass
-------------------------------------------------------------------------------}
procedure UnRegisterOptionsPageClass(PageClass: TCEOptionsCustomPageClass);
begin
  GetOptionsPageClassList.Remove(PageClass);
end;

{-------------------------------------------------------------------------------
  Show OptionsDialog
  Creates the dialog on first use, reloads it if it was closed (hidden), and
  brings it to the front. (CA-139) If the dialog was minimized, restore it:
  it is an owned pop-up with no taskbar button, so something that minimizes
  every window (such as shaking another window) leaves it as a small title bar
  on the desktop, and Show alone neither restores nor reveals it.
-------------------------------------------------------------------------------}
procedure ShowOptionsDialog;
begin
  if not assigned(CEOptionsDialog) then
  begin
    CEOptionsDialog:= TCEOptionsDialog.Create(nil);
  end
  else if not CEOptionsDialog.Visible then
  begin
    // Closed earlier and kept: reload the values and wake the active page
    CEOptionsDialog.PrepareToShow;
  end;
  if IsIconic(CEOptionsDialog.Handle) then
  begin
    ShowWindow(CEOptionsDialog.Handle, SW_RESTORE);
  end;
  CEOptionsDialog.Show;
end;

{##############################################################################}


{*------------------------------------------------------------------------------
  Create an instance of TCEOptionsDialog
-------------------------------------------------------------------------------}
constructor TCEOptionsDialog.Create(AOwner: TComponent);
var
  node: PVirtualNode;
begin
  inherited Create(AOwner);
  PageTree.NodeDataSize:= SizeOf(APageData);
  // Claude: repaint the node under the mouse, for the tab hover colors
  PageTree.TreeOptions.PaintOptions:= PageTree.TreeOptions.PaintOptions + [toHotTrack];
  PageList := TObjectList.Create(true);
  CreatePages;
  SkinManager.AddSkinNotification(Self); // Claude: repaint on a theme change
  ApplyTheme;
  // Pages are built and refreshed when first selected (see EnsurePage)
  Modified:= false;
  node:= FindPageNode('General');
  if assigned(node) then
  begin
    PageTree.FocusedNode:= node;
    PageTree.Selected[node]:= true;
  end;
  
  CEGlobalTranslator.TranslateComponent(Self);
  
end;

{*------------------------------------------------------------------------------
  Destroy TCEOptionsDialog
-------------------------------------------------------------------------------}
destructor TCEOptionsDialog.Destroy;
begin
  SkinManager.RemoveSkinNotification(Self);
  FreeAndNil(PageList);
  inherited Destroy;
end;

{-------------------------------------------------------------------------------
  Claude: color of the strip behind the folder tabs, which is also the page
  list's background. Some skins only define one of TabToolbar and TabBackground.
-------------------------------------------------------------------------------}
function PageListBackColor(AControl: TControl): TColor;
begin
  Result:= clNone;
  if SkinManager.GetSkinType(AControl) = sknSkin then
  begin
    if not CurrentSkin.Options(skncTabToolbar, sknsNormal).Body.IsEmpty then
    begin
      Result:= CurrentSkin.Options(skncTabToolbar, sknsNormal).Body.Color1;
    end;
    if Result = clNone then
    begin
      Result:= CurrentSkin.Options(skncTabBackground, sknsNormal).Body.Color1;
    end;
  end;
  if Result = clNone then
  begin
    Result:= clBtnFace;
  end;
end;

{-------------------------------------------------------------------------------
  Claude: give the dialog's own panels and the themed pages the skin's colors.
  PageContainer stays button face, so pages that are not themed (Hotkeys,
  Advanced) look as before.
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.ApplyTheme;

  procedure ColorPanel(APanel: TPanel; AColor: TColor);
  begin
    APanel.ParentBackground:= False;
    APanel.Color:= AColor;
  end;

var
  i: Integer;
  backColor: TColor;
begin
  backColor:= SkinBackColor(Self);
  ColorPanel(MainPanel, backColor);
  ColorPanel(PagePanel, backColor);
  ColorPanel(PageTitlePanel, backColor);
  ColorPanel(BottomPanel, backColor);
  ColorPanel(PageContainer, clBtnFace);
  PageTree.Color:= PageListBackColor(PageTree);
  PageTitlePanel.Font.Color:= SkinLabelColor(Self);
  for i:= 0 to PageList.Count - 1 do
  begin
    TCEOptionsCustomPage(PageList.Items[i]).ApplyTheme;
  end;
  // Claude: the skinned controls must repaint over their new backgrounds
  if HandleAllocated then
  begin
    RedrawWindow(Handle, nil, 0, RDW_ERASE or RDW_INVALIDATE or RDW_ALLCHILDREN);
  end;
end;

{-------------------------------------------------------------------------------
  Claude: the theme was changed
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.WMSpSkinChange(var Message: TMessage);
begin
  ApplyTheme;
end;

{-------------------------------------------------------------------------------
  On Apply Click
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.but_applyClick(Sender: TObject);
begin
  if not (ActivePage is TCEOptionsPage_Advanced) then
  ApplyAll
  else
  ActivePage.ApplySettings;
  Modified:= false;
  // Write settings.xml now so the changes survive a hard kill of the program
  MainForm.SaveSettingsNow;
end;

{-------------------------------------------------------------------------------
  On Cancel Click
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.but_cancelClick(Sender: TObject);
begin
  Self.Close;
end;

{-------------------------------------------------------------------------------
  On OK click
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.but_okClick(Sender: TObject);
begin
  if not (ActivePage is TCEOptionsPage_Advanced) then
  ApplyAll;
  Modified:= false;
  // Write settings.xml now so the changes survive a hard kill of the program
  MainForm.SaveSettingsNow;
  Self.Close;
end;

{*------------------------------------------------------------------------------
  Create Pages
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.CreatePages;
var
  i: Integer;
  pageClass: TCEOptionsCustomPageClass;
  data: PPageData;
  node: PVirtualNode;
  wsName, wsTitle, wsPath: WideString;
  iImage, iPosition: Integer;
begin
  for i:= 0 to GetOptionsPageClassList.Count - 1 do
  begin
    pageClass:= TCEOptionsCustomPageClass(GetOptionsPageClassList.Items[i]);
    pageClass.GetPageInfo(wsName, wsTitle, wsPath, iImage, iPosition);
    node:= CreatePageNode(wsPath);
    if node <> nil then
    begin
      data:= PageTree.GetNodeData(node);
      data.PageName:= wsName;
      data.PagePath:= wsPath;
      data.ImageIndex:= iImage;
      data.Position:= iPosition;
      data.PageClass:= pageClass;
      data.Page:= nil;
    end;
  end;
  PageTree.Sort(nil,0,sdAscending, false);
end;

{*------------------------------------------------------------------------------
  Ensure Page

  Returns the page for a tree node, building it the first time the node is
  selected: create, translate, parent, then refresh from the current settings.
  Heavy pages (Hotkeys, Advanced) cost nothing until someone opens them.
  Building a page must not leave the dialog marked as modified, so the flag
  is restored afterwards.
-------------------------------------------------------------------------------}
function TCEOptionsDialog.EnsurePage(ANode: PVirtualNode): TCEOptionsCustomPage;
var
  data: PPageData;
  page: TCEOptionsCustomPage;
  oldCursor: TCursor;
  wasModified: Boolean;
begin
  Result:= nil;
  if ANode = nil then
  begin
    Exit;
  end;
  data:= PageTree.GetNodeData(ANode);
  if not assigned(data) then
  begin
    Exit;
  end;
  if not assigned(data.Page) and assigned(data.PageClass) then
  begin
    wasModified:= fModified;
    oldCursor:= Screen.Cursor;
    Screen.Cursor:= crHourGlass;
    try
      page:= data.PageClass.Create(nil);
      page.Visible:= false;
      CEGlobalTranslator.TranslateComponent(page);
      page.OptionsDialog:= Self;
      page.Parent:= PageContainer;
      page.Align:= alClient;
      data.Page:= page;
      PageList.Add(page);
      page.ApplyTheme; // Claude: after Parent is set
      page.RefreshSettings;
    finally
      Screen.Cursor:= oldCursor;
      Modified:= wasModified;
    end;
  end;
  Result:= data.Page;
end;

{*------------------------------------------------------------------------------
  Create Page Node
-------------------------------------------------------------------------------}
function TCEOptionsDialog.CreatePageNode(PagePath: String): PVirtualNode;

  function FindChildNode(ParentNode: PVirtualNode; Path: String): PVirtualNode;
  var
    data: PPageData;
    node: PVirtualNode;
  begin
    Result:= nil;
    if assigned(ParentNode) then
    node:= ParentNode.FirstChild
    else
    node:= PageTree.GetFirst;
    while node <> nil do
    begin
      data:= PageTree.GetNodeData(node);
      if CompareText(data.PagePath, Path) = 0 then
      begin
        Result:= node;
        break;
      end;
      node:= node.NextSibling;
    end;
  end;

var
  i: Integer;
  s: String;
  list: TStrings;
  parentNode, prevParent: PVirtualNode;
  data: PPageData;
begin
  list:= TStringList.Create;
  try
    list.Delimiter:= '/';
    list.DelimitedText:= PagePath;
    parentNode:= nil;
    if list.Count > 1 then
    begin
      for i:= 0 to list.Count - 2 do
      begin
        if i > 0 then
        s:= s + '/' + list.Strings[i]
        else
        s:= s + list.Strings[i];
        prevParent:= parentNode;
        parentNode:= FindChildNode(prevParent, s);
        if parentNode = nil then
        begin
          parentNode:= PageTree.AddChild(prevParent);
          data:= PageTree.GetNodeData(parentNode);
          data.PagePath:= s;
          data.PageName:= list.Strings[i];
          data.ImageIndex:= -1;
        end;
      end;
    end;
    Result:= PageTree.AddChild(parentNode);
  finally
    list.Free;
  end;
end;

{*------------------------------------------------------------------------------
  Find Page Node by Path
-------------------------------------------------------------------------------}
function TCEOptionsDialog.FindPageNode(PagePath: String): PVirtualNode;
var
  data: PPageData;
  node: PVirtualNode;
begin
  node:= PageTree.GetFirst;
  while node <> nil do
  begin
    data:= PageTree.GetNodeData(node);
    if CompareText(PagePath,data.PagePath) = 0 then
    break
    else
    node:= PageTree.GetNext(node);
  end;
  Result:= node;
end;

{-------------------------------------------------------------------------------
  On Form Close (hide the form; it is freed at exit)
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  // Hide, do not free: the pages already built stay ready for the next time
  // (see ShowOptionsDialog). The active page is told it is hidden, because the
  // Hotkeys page suspends all shortcuts while it is showing.
  Action:= caHide;
  if assigned(fActivePage) then
  begin
    fActivePage.HandleHide;
  end;
end;

{-------------------------------------------------------------------------------
  Get Node Level
-------------------------------------------------------------------------------}
function TCEOptionsDialog.GetNodeLevel(ANode: PVirtualNode): Cardinal;
var
  n: PVirtualNode;
begin
  Result:= 0;
  if ANode = nil then
  Exit;

  n:= ANode;
  while n.Parent <> PageTree.RootNode do
  begin
    Result:= Result + 1;
    n:= n.Parent;
  end;
end;

{-------------------------------------------------------------------------------
  Set ActivePage
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.SetActivePage(const Value: TCEOptionsCustomPage);
var
  i, hr: Integer;
  ws,ws2: WideString;
begin
  if Value <> fActivePage then
  begin
    if fActivePage is TCEOptionsPage_Advanced then
    begin
      Self.RefreshAll;
      Modified:= false;
    end
    else if Value is TCEOptionsPage_Advanced then
    begin
      if Modified then
      begin
        ws2:= _('Apply changes now?')+#13#10+
            #13+#10+
            _('If not, all changes will be lost.');
        ws:= _('Apply Changes');
        hr:= WideMessageBox(Self.Handle, ws, ws2 , MB_ICONQUESTION or MB_YESNOCANCEL);
        if hr = IDCANCEL then
        begin
          SelectActivePageFromTree;
          Exit;
        end
        else if hr = IDYES then
        begin
          ApplyAll;
          Modified:= false;
        end;
      end;
      // Claude: also after answering No, so Apply is disabled on Advanced
      Modified:= false;
    end;
    
    fActivePage:= Value;
    for i:= 0 to PageList.Count - 1 do
    begin
      TCEOptionsCustomPage(PageList.Items[i]).Visible:= false;
      TCEOptionsCustomPage(PageList.Items[i]).HandleHide;
    end;
    if assigned(fActivePage) then
    begin
      fActivePage.BoundsRect:= PageContainer.ClientRect;
      fActivePage.Visible:= true;
      fActivePage.HandleShow;
      PageTitlePanel.Caption:= fActivePage.PageTitle;
    end
    else
    begin
      PageTitlePanel.Caption:= 'No page';
    end;
  end;
end;

{-------------------------------------------------------------------------------
  On PageTree Change
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.PageTreeChange(Sender: TBaseVirtualTree; Node:
    PVirtualNode);
var
  data: PPageData;
begin
  data:= Sender.GetNodeData(Node);
  if assigned(data) then
  ActivePage:= EnsurePage(Node);

  //if  then
  but_ok.Default:= not (ActivePage is TCEOptionsPage_Advanced);
end;

{-------------------------------------------------------------------------------
  On After PageTree Cell Paint
  Claude: each page takes the skin's folder tab colors. A skin gradient is drawn
  as the folder tabs draw it. Most skins only give one flat color (or none), and
  then the entries would flow together, so a gradient and frame are made from it.
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.PageTreeAfterCellPaint(Sender: TBaseVirtualTree;
    TargetCanvas: TCanvas; Node: PVirtualNode; Column: TColumnIndex; CellRect:
    TRect);
var
  r: TRect;
  baseColor: TColor;
  state: TSpTBXSkinStatesType;
  selected, hot, skinned, skinGradient: Boolean;
  NodeLevel,NextNodeLevel: Integer;
  amount: Integer;
begin
  // cover the tree's own selection rectangle
  TargetCanvas.Brush.Style:= bsSolid;
  TargetCanvas.Brush.Color:= PageListBackColor(PageTree);
  TargetCanvas.FillRect(CellRect);

  r:= CellRect;
  NodeLevel:= GetNodeLevel(Node);
  if NodeLevel > 0 then
  begin
    r.Left:= r.Left + Integer(PageTree.Indent);
    NextNodeLevel:= GetNodeLevel(PageTree.GetNextVisible(Node));
    if NextNodeLevel = 0 then
    begin
      r.Bottom:= r.Bottom - 4; // gap before the next group
    end;
  end;
  r.Bottom:= r.Bottom - 1;

  selected:= Sender.Selected[Node];
  hot:= Sender.HotNode = Node;
  skinned:= SkinManager.GetSkinType(PageTree) = sknSkin;
  skinGradient:= false;
  if selected then
  begin
    baseColor:= clHighlight;
  end
  else
  begin
    baseColor:= clWindow;
  end;

  if skinned then
  begin
    if selected and hot then
    begin
      state:= sknsCheckedAndHotTrack;
    end
    else if selected then
    begin
      state:= sknsChecked;
    end
    else if hot then
    begin
      state:= sknsHotTrack;
    end
    else
    begin
      state:= sknsNormal;
    end;
    baseColor:= clNone;
    if not CurrentSkin.Options(skncTab, state).Body.IsEmpty then
    begin
      baseColor:= CurrentSkin.Options(skncTab, state).Body.Color1;
      skinGradient:= CurrentSkin.Options(skncTab, state).Body.SkinType > 0;
    end;
    if baseColor = clNone then
    begin
      baseColor:= PageListBackColor(PageTree);
    end;
  end;

  if skinGradient then
  begin
    SpDrawXPTab(PageTree, TargetCanvas, r, True, selected, hot, False, ttpTop,
        PageTree.CurrentPPI);
  end
  else
  begin
    if NodeLevel = 0 then
    begin
      amount:= 20;
    end
    else
    begin
      amount:= 10;
    end;
    SpGradientFill(TargetCanvas, r, SpLighten(baseColor, amount),
        SpLighten(baseColor, -amount), NodeLevel = 0);
    TargetCanvas.Brush.Color:= SpLighten(baseColor, -40);
    TargetCanvas.FrameRect(r);
  end;
end;

{-------------------------------------------------------------------------------
  On After PageTree Item Paint
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.PageTreeAfterItemPaint(Sender: TBaseVirtualTree;
    TargetCanvas: TCanvas; Node: PVirtualNode; ItemRect: TRect);
var
  data: PPageData;
  r: TRect;
  textColor: TColor;
  state: TSpTBXSkinStatesType;
  NodeLevel,NextNodeLevel: Integer;
  ppi: Integer;
  ws: WideString;
begin
  ppi:= PageTree.CurrentPPI;
  data:= Sender.GetNodeData(Node);
  if not assigned(data) then
  exit;

  // Claude: text color chosen the way the folder tabs choose it
  if PageTree.Selected[Node] then
  begin
    if Sender.HotNode = Node then
    begin
      state:= sknsCheckedAndHotTrack;
    end
    else
    begin
      state:= sknsChecked;
    end;
  end
  else if Sender.HotNode = Node then
  begin
    state:= sknsHotTrack;
  end
  else
  begin
    state:= sknsNormal;
  end;
  textColor:= clNone;
  if SkinManager.GetSkinType(PageTree) = sknSkin then
  begin
    textColor:= CurrentSkin.GetTextColor(PageTree, skncTabToolbar, state);
    if textColor = clNone then
    begin
      textColor:= CurrentSkin.GetTextColor(PageTree, skncTab, state);
    end;
  end;
  if textColor = clNone then
  begin
    if PageTree.Selected[Node] then
    begin
      textColor:= clHighlightText;
    end
    else
    begin
      textColor:= clWindowText;
    end;
  end;

  r:= ItemRect;
  NodeLevel:= GetNodeLevel(Node);
  NextNodeLevel:= GetNodeLevel(PageTree.GetNextVisible(Node));
  if NodeLevel = 0 then
  begin
    r.Left:= r.Left + MulDiv(2, ppi, 96);
    r.Top:= r.Top + MulDiv(2, ppi, 96);
    LargeImageList.Draw(TargetCanvas, r.Left,r.Top, data.ImageIndex);
    TargetCanvas.Brush.Style:= bsClear;
    TargetCanvas.Font.Style:= [fsBold];
    TargetCanvas.Font.Size:= 10;
    TargetCanvas.Font.Color:= textColor;
    if data.ImageIndex > -1 then
    r.Left:= r.Left + LargeImageList.Width + MulDiv(2, ppi, 96);
    ws:= data.PageName;
    SpDrawXPText(TargetCanvas, ws, r, DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
  end
  else
  begin
    r.Left:= r.Left + (NodeLevel * Integer(PageTree.Indent)) + MulDiv(2, ppi, 96);
    r.Top:= r.Top + MulDiv(2, ppi, 96);
    r.Bottom:= r.Bottom - MulDiv(2, ppi, 96);
    if NextNodeLevel = 0 then
    r.Bottom:= r.Bottom - MulDiv(4, ppi, 96);
    
    SmallImageList.Draw(TargetCanvas, r.Left,r.Top, data.ImageIndex);
    TargetCanvas.Brush.Style:= bsClear;
    TargetCanvas.Font.Style:= [];
    TargetCanvas.Font.Size:= 8;
    TargetCanvas.Font.Color:= textColor;
    if data.ImageIndex > -1 then
    r.Left:= r.Left + SmallImageList.Width + MulDiv(2, ppi, 96)
    else
    r.Left:= r.Left + MulDiv(2, ppi, 96);
    
    ws:= data.PageName;
    SpDrawXPText(TargetCanvas, ws, r, DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
  end;  
end;

{-------------------------------------------------------------------------------
  On Get PageTree Node Width
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.PageTreeGetNodeWidth(Sender: TBaseVirtualTree;
    HintCanvas: TCanvas; Node: PVirtualNode; Column: TColumnIndex; var
    NodeWidth: TDimension);
begin
  NodeWidth:= Sender.ClientWidth-4;
  if GetNodeLevel(Node) > 0 then
  NodeWidth:= NodeWidth - (Integer(GetNodeLevel(Node)) * Integer(PageTree.Indent));
end;

{-------------------------------------------------------------------------------
  On PageTree Measure Item
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.PageTreeMeasureItem(Sender: TBaseVirtualTree;
    TargetCanvas: TCanvas; Node: PVirtualNode; var NodeHeight: TDimension);
var
  ppi: Integer;
begin
  ppi:= PageTree.CurrentPPI;
  if GetNodeLevel(Node) = 0 then
  NodeHeight:= MulDiv(36, ppi, 96)
  else
  begin
    if GetNodeLevel(PageTree.GetNextVisible(Node)) < 1 then
    NodeHeight:= MulDiv(24, ppi, 96)
    else
    nodeHeight:= MulDiv(20, ppi, 96);
  end;
end;

{-------------------------------------------------------------------------------
  Apply all settings
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.ApplyAll;
var
  i: Integer;
  page: TCEOptionsCustomPage;
begin
  for i:= 0 to PageList.Count - 1 do
  begin
    page:= TCEOptionsCustomPage(Pagelist.Items[i]);
    page.ApplySettings;
  end;
end;

{-------------------------------------------------------------------------------
  CreateParams
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.WndParent:= Application.MainFormHandle;
end;

{-------------------------------------------------------------------------------
  On Form Key Down
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.FormKeyDown(Sender: TObject; var Key: Word; Shift:
    TShiftState);
begin
  if Key = VK_ESCAPE then
  but_cancelClick(self);
end;

{-------------------------------------------------------------------------------
  On Compare Node
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.PageTreeCompareNodes(Sender: TBaseVirtualTree;
    Node1, Node2: PVirtualNode; Column: TColumnIndex; var Result: Integer);
var
  data1, data2: PPageData;
begin
  data1:= Sender.GetNodeData(Node1);
  data2:= Sender.GetNodeData(Node2);
  Result:= data1.Position - data2.Position;
end;

{-------------------------------------------------------------------------------
  Load All settings
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.RefreshAll;
var
  i: Integer;
  page: TCEOptionsCustomPage;
begin
  for i:= 0 to PageList.Count - 1 do
  begin
    page:= TCEOptionsCustomPage(Pagelist.Items[i]);
    page.RefreshSettings;
  end;
end;

// Claude: tell the pages the theme changed, without reloading them, so that
// choices not yet applied are kept (#50)
procedure TCEOptionsDialog.ThemeReset;
var
  i: Integer;
begin
  for i:= 0 to PageList.Count - 1 do
  begin
    TCEOptionsCustomPage(PageList.Items[i]).ThemeReset;
  end;
end;

{-------------------------------------------------------------------------------
  Select ActivePage From Tree
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.SelectActivePageFromTree;
var
  data: PPageData;
  node: PVirtualNode;
begin
  node:= PageTree.GetFirst;
  while assigned(node) do
  begin
    data:= PageTree.GetNodeData(node);
    if data.Page = fActivePage then
    begin
      PageTree.FocusedNode:= node;
      PageTree.Selected[node]:= true;
      break;
    end;
    node:= PageTree.GetNext(node);
  end;
end;

{-------------------------------------------------------------------------------
  Set Modified
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.SetModified(const Value: Boolean);
begin
  fModified:= Value;
  but_Apply.Enabled:= fModified;
end;

{*------------------------------------------------------------------------------
  Prepare To Show

  Called when the dialog, kept alive after an earlier use, is about to be shown
  again. Every page that was built reloads its values (this drops changes left
  from a Cancel and picks up settings changed elsewhere meanwhile), the modified
  flag is cleared, and the active page is told it is showing again.
-------------------------------------------------------------------------------}
procedure TCEOptionsDialog.PrepareToShow;
begin
  RefreshAll;
  Modified:= false;
  if assigned(fActivePage) then
  begin
    fActivePage.HandleShow;
  end;
end;

{##############################################################################}

initialization

finalization
  if assigned(fOptionsPageClassList) then
  FreeAndNil(fOptionsPageClassList)

end.
