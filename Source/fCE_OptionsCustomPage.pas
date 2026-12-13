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
//  The Original Code is fCE_OptionsCustomPage.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit fCE_OptionsCustomPage;

interface

uses
  // CE Units

  // System Units
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms, 
  Dialogs;

type
  TCEOptionsCustomPageClass = class of TCEOptionsCustomPage;
  TCEOptionsCustomPage = class(TFrame)
    procedure HandleChange(Sender: TObject);
  private
    fOptionsDialog: TForm;
    fPageListPosition: Integer;
  protected
    fUseTheme: Boolean; // Claude: set by pages that follow the skin's colors
    fImageIndex: Integer;
    fPageName: WideString;
    fPagePath: WideString;
    fPageTitle: WideString;
  public
    class procedure GetPageInfo(out AName, ATitle, APath: WideString;
        out AImageIndex, APosition: Integer); virtual;
    procedure ApplySettings; virtual;
    procedure ApplyTheme;
    procedure HandleHide; virtual;
    procedure HandleShow; virtual;
    procedure LoadPageInfo;
    procedure RefreshSettings; virtual;
    procedure SetModified;
    property ImageIndex: Integer read fImageIndex write fImageIndex;
    property OptionsDialog: TForm read fOptionsDialog write fOptionsDialog;
    property PageName: WideString read fPageName write fPageName;
    property PagePath: WideString read fPagePath write fPagePath;
    property PageTitle: WideString read fPageTitle write fPageTitle;
  published
    property PageListPosition: Integer read fPageListPosition write
        fPageListPosition;
  end;

// Claude: the skin's colors for dialog backgrounds and plain labels
function SkinBackColor(AControl: TControl): TColor;
function SkinLabelColor(AControl: TControl): TColor;

implementation

{$R *.dfm}

uses
  fCE_OptionsDialog, SpTBXSkins, SpTBXControls, SpTBXTabs, StdCtrls;

{-------------------------------------------------------------------------------
  Claude: the background for a themed dialog area: the skin's TabBackground fill
  (what the File View tab pages show), or the Panel fill for skins without one. Windows button face when
  no skin file is in use. A gradient gives its first color.
-------------------------------------------------------------------------------}
function SkinBackColor(AControl: TControl): TColor;
begin
  Result:= clNone;
  if SkinManager.GetSkinType(AControl) = sknSkin then
  begin
    Result:= CurrentSkin.Options(skncTabBackground, sknsNormal).Body.Color1;
    if Result = clNone then
    begin
      Result:= CurrentSkin.Options(skncPanel, sknsNormal).Body.Color1;
    end;
  end;
  if Result = clNone then
  begin
    Result:= clBtnFace;
  end;
end;

{-------------------------------------------------------------------------------
  Claude: text color for a plain label on that background.
-------------------------------------------------------------------------------}
function SkinLabelColor(AControl: TControl): TColor;
begin
  Result:= clBtnText;
  if SkinManager.GetSkinType(AControl) = sknSkin then
  begin
    Result:= CurrentSkin.GetTextColor(AControl, skncLabel, sknsNormal);
  end;
end;

{-------------------------------------------------------------------------------
  Claude: paint the page and its group boxes in the skin's background color.
  Skinned check boxes, radio buttons and labels take their background from
  the control under them. Pages that did not set fUseTheme are left alone.
-------------------------------------------------------------------------------}
procedure TCEOptionsCustomPage.ApplyTheme;

  // Claude: ABack is the color behind AParent's children
  procedure ColorChildren(AParent: TWinControl; ABack: TColor);
  var
    i: Integer;
    child: TControl;
    childBack: TColor;
  begin
    for i:= 0 to AParent.ControlCount - 1 do
    begin
      child:= AParent.Controls[i];
      childBack:= ABack;
      if child is TSpTBXGroupBox then
      begin
        TSpTBXGroupBox(child).Color:= ABack;
      end
      else if child is TSpTBXTabControl then
      begin
        TSpTBXTabControl(child).Color:= ABack;
      end
      else if child is TSpTBXTabSheet then
      begin
        // A tab sheet paints the skin's TabBackground over its Color
        if SkinManager.GetSkinType(child) = sknSkin then
        begin
          childBack:= CurrentSkin.Options(skncTabBackground, sknsNormal).Body.Color1;
        end;
        if childBack = clNone then
        begin
          childBack:= ABack;
        end;
        TSpTBXTabSheet(child).Color:= childBack;
      end
      else if child is TLabel then
      begin
        TLabel(child).Font.Color:= SkinLabelColor(Self);
      end;
      if child is TWinControl then
      begin
        ColorChildren(TWinControl(child), childBack);
      end;
    end;
  end;

begin
  if not fUseTheme then
  begin
    Exit;
  end;
  ParentColor:= False;
  ParentBackground:= False;
  Color:= SkinBackColor(Self);
  ColorChildren(Self, Color);
end;

{-------------------------------------------------------------------------------
  Apply Settings
-------------------------------------------------------------------------------}
procedure TCEOptionsCustomPage.ApplySettings;
begin
  // Override from descendant
end;

{-------------------------------------------------------------------------------
  Handle Change
-------------------------------------------------------------------------------}
procedure TCEOptionsCustomPage.HandleChange(Sender: TObject);
begin
  SetModified;
end;

{-------------------------------------------------------------------------------
  Handle Hide
-------------------------------------------------------------------------------}
procedure TCEOptionsCustomPage.HandleHide;
begin
  // Override from descendant
end;

{-------------------------------------------------------------------------------
  Handle Show
-------------------------------------------------------------------------------}
procedure TCEOptionsCustomPage.HandleShow;
begin
  // Override from descendant
end;

{-------------------------------------------------------------------------------
  Refresh Settings
-------------------------------------------------------------------------------}
procedure TCEOptionsCustomPage.RefreshSettings;
begin
  // Override from descendant
end;

{-------------------------------------------------------------------------------
  SetModified
-------------------------------------------------------------------------------}
procedure TCEOptionsCustomPage.SetModified;
begin
  if assigned(fOptionsDialog) then
  TCEOptionsDialog(fOptionsDialog).Modified:= true;
end;

{-------------------------------------------------------------------------------
  Get PageInfo: descendants override this to give the name, title, path, icon and
  sort position of the page. It is a class procedure so the Options dialog can read
  it without creating the page (pages are built when first selected).
-------------------------------------------------------------------------------}
class procedure TCEOptionsCustomPage.GetPageInfo(out AName, ATitle, APath: WideString;
    out AImageIndex, APosition: Integer);
begin
  AName:= '';
  ATitle:= '';
  APath:= '';
  AImageIndex:= -1;
  APosition:= 0;
end;

{-------------------------------------------------------------------------------
  Load PageInfo: copy the values from GetPageInfo into this page's properties.
  Descendant constructors call this instead of assigning each value by hand.
-------------------------------------------------------------------------------}
procedure TCEOptionsCustomPage.LoadPageInfo;
var
  wsName, wsTitle, wsPath: WideString;
  iImage, iPosition: Integer;
begin
  GetPageInfo(wsName, wsTitle, wsPath, iImage, iPosition);
  fPageName:= wsName;
  fPageTitle:= wsTitle;
  fPagePath:= wsPath;
  fImageIndex:= iImage;
  fPageListPosition:= iPosition;
end;

end.
