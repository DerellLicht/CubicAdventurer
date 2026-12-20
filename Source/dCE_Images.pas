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
//  The Original Code is dCE_Images.pas.                                                            
//                                                                                            
//  The Initial Developer of the Original Code is Marko Savolainen (cubicreality@gmail.com).  
//  Portions created by Marko Savolainen Copyright (C) Marko Savolainen. All Rights Reserved. 
//                                                                                            
//******************************************************************************

unit dCE_Images;

interface

uses
  // System Units
  SysUtils, Classes, ImgList, Controls, GR32_Image,
  // Image lists
  Vcl.ImageCollection, Vcl.VirtualImageList;

type
  TCE_Images = class(TDataModule)
    MediumIconsCollection: TImageCollection;
    MediumIcons: TVirtualImageList;
    SmallIconsCollection: TImageCollection;
    SmallIcons: TVirtualImageList;
    BookmarkImagesCollection: TImageCollection;
    BookmarkImages: TVirtualImageList;
    MiscImagesCollection: TImageCollection;
    MiscImages: TVirtualImageList;
    QuickViewImagesCollection: TImageCollection;
    QuickViewImages: TVirtualImageList;
  private
    { Private declarations }
  public
    { Public declarations }
    procedure ApplyPPI(APPI: Integer);
  end;

var
  CE_Images: TCE_Images;

implementation

uses
  Winapi.Windows;

{$R *.dfm}

procedure TCE_Images.ApplyPPI(APPI: Integer);
  procedure SetListSize(AList: TVirtualImageList; ABase: Integer);
  var
    Sz: Integer;
  begin
    if not Assigned(AList) then Exit;
    Sz := MulDiv(ABase, APPI, 96);
    AList.Width := Sz;
    AList.Height := Sz;
  end;
begin
  if APPI <= 0 then Exit;
  SetListSize(MediumIcons, 24);
  SetListSize(SmallIcons, 16);
  SetListSize(BookmarkImages, 16);
  SetListSize(MiscImages, 16);
  SetListSize(QuickViewImages, 16);
end;

end.
