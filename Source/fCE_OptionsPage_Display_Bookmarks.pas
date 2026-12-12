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
//  The Original Code is fCE_OptionsPage_Display_Bookmarks.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit fCE_OptionsPage_Display_Bookmarks;

interface

uses
  // CE Units
  fCE_OptionsDialog, fCE_OptionsCustomPage, fCE_BookmarkPanel,
  CE_LanguageEngine, CE_StdBookmarkComps,
  // SpTBX
  SpTBXControls,
  // System Units
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls;

type
  TCE_OptionsPage_Display_Bookmarks = class(TCEOptionsCustomPage)
    check_autoexpand: TSpTBXCheckBox;
    check_autocollapse: TSpTBXCheckBox;
  private
    { Private declarations }
  protected
  public
    constructor Create(AOwner: TComponent); override;
    class procedure GetPageInfo(out AName, ATitle, APath: WideString;
        out AImageIndex, APosition: Integer); override;
    procedure ApplySettings; override;
    procedure RefreshSettings; override;
    { Public declarations }
  end;

var
  CE_OptionsPage_Display_Bookmarks: TCE_OptionsPage_Display_Bookmarks;

implementation

{$R *.dfm}

{-------------------------------------------------------------------------------
  Create an instance of TCEOptionsPage_Display
-------------------------------------------------------------------------------}
constructor TCE_OptionsPage_Display_Bookmarks.Create(AOwner: TComponent);
begin
  inherited;
  LoadPageInfo;
  fUseTheme:= True; // Claude: follow the skin's colors
end;

{-------------------------------------------------------------------------------
  Get PageInfo: name, title, path, icon and sort position of this page. The Options
  dialog calls this to build its page tree without creating the page.
-------------------------------------------------------------------------------}
class procedure TCE_OptionsPage_Display_Bookmarks.GetPageInfo(out AName, ATitle, APath: WideString;
    out AImageIndex, APosition: Integer);
begin
  AName:= _('Bookmarks');
  ATitle:= _('Bookmarks Panel Settings');
  APath:= 'Display/Bookmarks';
  AImageIndex:= 3;
  APosition:= 0;
end;

{-------------------------------------------------------------------------------
  Apply Settings
-------------------------------------------------------------------------------}
procedure TCE_OptionsPage_Display_Bookmarks.ApplySettings;
begin
  // Toggles
  CEBookmarkPanel.Settings.AutoExpand:= check_autoexpand.Checked;
  CEBookmarkPanel.Settings.AutoCollapse:= check_autocollapse.Checked;
end;

{-------------------------------------------------------------------------------
  Refresh Settings
-------------------------------------------------------------------------------}
procedure TCE_OptionsPage_Display_Bookmarks.RefreshSettings;
begin
  // Toggles
  check_autoexpand.Checked:= CEBookmarkPanel.Settings.AutoExpand;
  check_autocollapse.Checked:= CEBookmarkPanel.Settings.AutoCollapse;
end;

{##############################################################################}

initialization
  RegisterOptionsPageClass(TCE_OptionsPage_Display_Bookmarks);

finalization

end.
