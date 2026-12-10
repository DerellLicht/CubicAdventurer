// CodeGear C++Builder
// Copyright (c) 1995, 2025 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'TB2Dock.pas' rev: 37.00 (Windows)

#ifndef TB2DockHPP
#define TB2DockHPP

#pragma delphiheader begin
#pragma option push
#if defined(__BORLANDC__) && !defined(__clang__)
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#endif
#pragma pack(push,8)
#include <System.hpp>
#include <SysInit.hpp>
#include <Winapi.Windows.hpp>
#include <Winapi.Messages.hpp>
#include <System.SysUtils.hpp>
#include <System.Classes.hpp>
#include <Vcl.Graphics.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.Forms.hpp>
#include <System.IniFiles.hpp>
#include <Vcl.ImgList.hpp>
#include <System.UITypes.hpp>
#include <Vcl.Menus.hpp>
#include <System.Types.hpp>

//-- user supplied -----------------------------------------------------------

namespace Tb2dock
{
//-- forward type declarations -----------------------------------------------
class DELPHICLASS TTBDock;
class DELPHICLASS TTBFloatingWindowParent;
struct TTBReadPositionData;
struct TTBWritePositionData;
class DELPHICLASS TTBCustomDockableWindow;
class DELPHICLASS TTBBasicBackground;
class DELPHICLASS TTBBackground;
//-- type declarations -------------------------------------------------------
typedef Vcl::Forms::TCustomForm TTBCustomForm;

enum DECLSPEC_DENUM TTBDockBoundLinesValues : unsigned char { blTop, blBottom, blLeft, blRight };

typedef System::Set<TTBDockBoundLinesValues, TTBDockBoundLinesValues::blTop, TTBDockBoundLinesValues::blRight> TTBDockBoundLines;

enum DECLSPEC_DENUM TTBDockPosition : unsigned char { dpTop, dpBottom, dpLeft, dpRight };

enum DECLSPEC_DENUM TTBDockType : unsigned char { dtNotDocked, dtFloating, dtTopBottom, dtLeftRight };

typedef System::Set<TTBDockPosition, TTBDockPosition::dpTop, TTBDockPosition::dpRight> TTBDockableTo;

typedef void __fastcall (__closure *TTBInsertRemoveEvent)(System::TObject* Sender, bool Inserting, TTBCustomDockableWindow* Bar);

typedef void __fastcall (__closure *TTBRequestDockEvent)(System::TObject* Sender, TTBCustomDockableWindow* Bar, bool &Accept);

class PASCALIMPLEMENTATION TTBDock : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	TTBDockPosition FPosition;
	bool FAllowDrag;
	TTBDockBoundLines FBoundLines;
	TTBBasicBackground* FBackground;
	bool FBkgOnToolbars;
	bool FFixAlign;
	bool FCommitNewPositions;
	bool FLimitToOneRow;
	TTBInsertRemoveEvent FOnInsertRemoveBar;
	TTBRequestDockEvent FOnRequestDock;
	int FDisableArrangeToolbars;
	bool FArrangeToolbarsNeeded;
	int FNonClientWidth;
	int FNonClientHeight;
	System::Classes::TList* DockList;
	System::Classes::TList* DockVisibleList;
	void __fastcall SetAllowDrag(bool Value);
	void __fastcall SetBackground(TTBBasicBackground* Value);
	void __fastcall SetBackgroundOnToolbars(bool Value);
	void __fastcall SetBoundLines(TTBDockBoundLines Value);
	void __fastcall SetFixAlign(bool Value);
	void __fastcall SetPosition(TTBDockPosition Value);
	int __fastcall GetToolbarCount();
	TTBCustomDockableWindow* __fastcall GetToolbars(int Index);
	void __fastcall BackgroundChanged(System::TObject* Sender);
	void __fastcall ChangeDockList(const bool Insert, TTBCustomDockableWindow* const Bar);
	void __fastcall ChangeWidthHeight(const int NewWidth, const int NewHeight);
	void __fastcall CommitPositions();
	int __fastcall GetDesignModeRowOf(const int XY);
	void __fastcall RelayMsgToFloatingBars(Winapi::Messages::TMessage &Message);
	bool __fastcall ToolbarVisibleOnDock(TTBCustomDockableWindow* const AToolbar);
	void __fastcall ToolbarVisibilityChanged(TTBCustomDockableWindow* const Bar, const bool ForceRemove);
	HIDESBASE MESSAGE void __fastcall CMDialogChar(Vcl::Controls::TCMDialogChar &Message);
	HIDESBASE MESSAGE void __fastcall CMDialogKey(Vcl::Controls::TCMDialogKey &Message);
	HIDESBASE MESSAGE void __fastcall CMSysColorChange(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall WMMove(Winapi::Messages::TWMMove &Message);
	HIDESBASE MESSAGE void __fastcall WMNCCalcSize(Winapi::Messages::TWMNCCalcSize &Message);
	HIDESBASE MESSAGE void __fastcall WMNCPaint(Winapi::Messages::TMessage &Message);
	MESSAGE void __fastcall WMPrint(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMPrintClient(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMSysCommand(Winapi::Messages::TWMSysCommand &Message);
	
protected:
	virtual void __fastcall AlignControls(Vcl::Controls::TControl* AControl, Winapi::Windows::TRect &Rect);
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall DrawBackground(HDC DC, const Winapi::Windows::TRect &DrawRect);
	virtual void __fastcall DrawNCArea(const bool DrawToDC, const HDC ADC, const HRGN Clip);
	DYNAMIC HPALETTE __fastcall GetPalette();
	bool __fastcall HasVisibleToolbars();
	void __fastcall InvalidateBackgrounds();
	virtual void __fastcall Loaded();
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	virtual void __fastcall SetParent(Vcl::Controls::TWinControl* AParent);
	virtual void __fastcall Paint();
	virtual bool __fastcall UsingBackground();
	virtual int __fastcall GetDockedBorderSize();
	DYNAMIC void __fastcall ChangeScale(int M, int D, bool isDpiChange)/* overload */;
	
public:
	__fastcall virtual TTBDock(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TTBDock();
	void __fastcall ArrangeToolbars();
	void __fastcall BeginUpdate();
	void __fastcall EndUpdate();
	int __fastcall GetCurrentRowSize(const int Row, bool &AFullSize);
	int __fastcall GetHighestRow(const bool HighestEffective);
	int __fastcall GetMinRowSize(const int Row, TTBCustomDockableWindow* const ExcludeControl);
	__property bool CommitNewPositions = {read=FCommitNewPositions, write=FCommitNewPositions, nodefault};
	__property int DockedBorderSize = {read=GetDockedBorderSize, nodefault};
	__property int NonClientWidth = {read=FNonClientWidth, nodefault};
	__property int NonClientHeight = {read=FNonClientHeight, nodefault};
	__property int ToolbarCount = {read=GetToolbarCount, nodefault};
	__property TTBCustomDockableWindow* Toolbars[int Index] = {read=GetToolbars};
	
__published:
	__property bool AllowDrag = {read=FAllowDrag, write=SetAllowDrag, default=1};
	__property TTBBasicBackground* Background = {read=FBackground, write=SetBackground};
	__property bool BackgroundOnToolbars = {read=FBkgOnToolbars, write=SetBackgroundOnToolbars, default=1};
	__property TTBDockBoundLines BoundLines = {read=FBoundLines, write=SetBoundLines, default=0};
	__property Color = {default=-16777201};
	__property bool FixAlign = {read=FFixAlign, write=SetFixAlign, default=0};
	__property bool LimitToOneRow = {read=FLimitToOneRow, write=FLimitToOneRow, default=0};
	__property PopupMenu;
	__property TTBDockPosition Position = {read=FPosition, write=SetPosition, default=0};
	__property Visible = {default=1};
	__property OnContextPopup;
	__property TTBInsertRemoveEvent OnInsertRemoveBar = {read=FOnInsertRemoveBar, write=FOnInsertRemoveBar};
	__property OnMouseDown;
	__property OnMouseMove;
	__property OnMouseUp;
	__property TTBRequestDockEvent OnRequestDock = {read=FOnRequestDock, write=FOnRequestDock};
	__property OnResize;
public:
	/* TWinControl.CreateParented */ inline __fastcall TTBDock(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
	/* Hoisted overloads: */
	
protected:
	DYNAMIC inline void __fastcall  ChangeScale(int M, int D){ Vcl::Controls::TControl::ChangeScale(M, D); }
	
};


enum DECLSPEC_DENUM TTBToolWindowNCRedrawWhatElement : unsigned char { twrdBorder, twrdCaption, twrdCloseButton };

typedef System::Set<TTBToolWindowNCRedrawWhatElement, TTBToolWindowNCRedrawWhatElement::twrdBorder, TTBToolWindowNCRedrawWhatElement::twrdCloseButton> TTBToolWindowNCRedrawWhat;

typedef System::TMetaClass* TTBFloatingWindowParentClass;

class PASCALIMPLEMENTATION TTBFloatingWindowParent : public Vcl::Forms::TCustomForm
{
	typedef Vcl::Forms::TCustomForm inherited;
	
private:
	bool FCloseButtonDown;
	TTBCustomDockableWindow* FDockableWindow;
	TTBCustomForm* FParentForm;
	bool FShouldShow;
	void __fastcall CallRecreateWnd();
	int __fastcall GetSmallCaptionHeight();
	Winapi::Windows::TRect __fastcall GetCaptionRect(const bool AdjustForBorder, const bool MinusCloseButton);
	Winapi::Windows::TRect __fastcall GetCloseButtonRect(const bool AdjustForBorder);
	void __fastcall SetCloseButtonState(bool Pushed);
	void __fastcall RedrawNCArea(const TTBToolWindowNCRedrawWhat RedrawWhat);
	HIDESBASE MESSAGE void __fastcall CMShowingChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMDialogKey(Vcl::Controls::TCMDialogKey &Message);
	HIDESBASE MESSAGE void __fastcall CMTextChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMActivate(Winapi::Messages::TWMActivate &Message);
	HIDESBASE MESSAGE void __fastcall WMClose(Winapi::Messages::TWMClose &Message);
	HIDESBASE MESSAGE void __fastcall WMGetMinMaxInfo(Winapi::Messages::TWMGetMinMaxInfo &Message);
	HIDESBASE MESSAGE void __fastcall WMMouseActivate(Winapi::Messages::TWMMouseActivate &Message);
	HIDESBASE MESSAGE void __fastcall WMMove(Winapi::Messages::TWMMove &Message);
	HIDESBASE MESSAGE void __fastcall WMNCCalcSize(Winapi::Messages::TWMNCCalcSize &Message);
	HIDESBASE MESSAGE void __fastcall WMNCHitTest(Winapi::Messages::TWMNCHitTest &Message);
	MESSAGE void __fastcall WMNCLButtonDblClk(Winapi::Messages::TWMNCLButtonDblClk &Message);
	HIDESBASE MESSAGE void __fastcall WMNCLButtonDown(Winapi::Messages::TWMNCLButtonDown &Message);
	HIDESBASE MESSAGE void __fastcall WMNCPaint(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMNCRButtonUp(Winapi::Messages::TWMNCRButtonUp &Message);
	MESSAGE void __fastcall WMPrint(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMPrintClient(Winapi::Messages::TMessage &Message);
	
protected:
	virtual void __fastcall DoAfterMonitorDpiChanged(int OldDPI, int NewDPI);
	virtual void __fastcall AlignControls(Vcl::Controls::TControl* AControl, Winapi::Windows::TRect &Rect);
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	DYNAMIC void __fastcall DrawNCArea(const bool DrawToDC, const HDC ADC, const HRGN Clip, TTBToolWindowNCRedrawWhat RedrawWhat);
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	__property TTBCustomDockableWindow* DockableWindow = {read=FDockableWindow};
	__property bool CloseButtonDown = {read=FCloseButtonDown, nodefault};
	
public:
	__property TTBCustomForm* ParentForm = {read=FParentForm};
public:
	/* TCustomForm.Create */ inline __fastcall virtual TTBFloatingWindowParent(System::Classes::TComponent* AOwner) : Vcl::Forms::TCustomForm(AOwner) { }
	/* TCustomForm.CreateNew */ inline __fastcall virtual TTBFloatingWindowParent(System::Classes::TComponent* AOwner, int Dummy) : Vcl::Forms::TCustomForm(AOwner, Dummy) { }
	/* TCustomForm.CreateScaledNew */ inline __fastcall virtual TTBFloatingWindowParent(System::Classes::TComponent* AOwner, int ADPI, int Dummy) : Vcl::Forms::TCustomForm(AOwner, ADPI, Dummy) { }
	/* TCustomForm.Destroy */ inline __fastcall virtual ~TTBFloatingWindowParent() { }
	
public:
	/* TWinControl.CreateParented */ inline __fastcall TTBFloatingWindowParent(HWND ParentWindow) : Vcl::Forms::TCustomForm(ParentWindow) { }
	
};


typedef void __fastcall (__closure *TTBDockChangingEvent)(System::TObject* Sender, bool Floating, TTBDock* DockingTo);

enum DECLSPEC_DENUM TTBDragHandleStyle : unsigned char { dhDouble, dhNone, dhSingle };

enum DECLSPEC_DENUM TTBDockMode : unsigned char { dmCanFloat, dmCannotFloat, dmCannotFloatOrChangeDocks };

enum DECLSPEC_DENUM TTBFloatingMode : unsigned char { fmOnTopOfParentForm, fmOnTopOfAllForms };

enum DECLSPEC_DENUM TTBSizeHandle : unsigned char { twshLeft, twshRight, twshTop, twshTopLeft, twshTopRight, twshBottom, twshBottomLeft, twshBottomRight };

typedef void * TTBPositionExtraData;

typedef System::LongInt __fastcall (*TTBPositionReadIntProc)(const System::UnicodeString ToolbarName, const System::UnicodeString Value, const System::LongInt Default, const TTBPositionExtraData ExtraData);

typedef System::UnicodeString __fastcall (*TTBPositionReadStringProc)(const System::UnicodeString ToolbarName, const System::UnicodeString Value, const System::UnicodeString Default, const TTBPositionExtraData ExtraData);

typedef void __fastcall (*TTBPositionWriteIntProc)(const System::UnicodeString ToolbarName, const System::UnicodeString Value, const System::LongInt Data, const TTBPositionExtraData ExtraData);

typedef void __fastcall (*TTBPositionWriteStringProc)(const System::UnicodeString ToolbarName, const System::UnicodeString Value, const System::UnicodeString Data, const TTBPositionExtraData ExtraData);

struct DECLSPEC_DRECORD TTBReadPositionData
{
public:
	TTBPositionReadIntProc ReadIntProc;
	TTBPositionReadStringProc ReadStringProc;
	TTBPositionExtraData ExtraData;
};


struct DECLSPEC_DRECORD TTBWritePositionData
{
public:
	TTBPositionWriteIntProc WriteIntProc;
	TTBPositionWriteStringProc WriteStringProc;
	TTBPositionExtraData ExtraData;
};


enum DECLSPEC_DENUM Tb2dock__3 : unsigned char { tbdsResizeEightCorner, tbdsResizeClipCursor };

typedef System::Set<Tb2dock__3, Tb2dock__3::tbdsResizeEightCorner, Tb2dock__3::tbdsResizeClipCursor> TTBDockableWindowStyles;

enum DECLSPEC_DENUM TTBShrinkMode : unsigned char { tbsmNone, tbsmWrap, tbsmChevron };

class PASCALIMPLEMENTATION TTBCustomDockableWindow : public Vcl::Controls::TCustomControl
{
	typedef Vcl::Controls::TCustomControl inherited;
	
private:
	bool FAutoResize;
	int FDockPos;
	int FDockRow;
	int FEffectiveDockPos;
	int FEffectiveDockRow;
	bool FDocked;
	TTBDock* FCurrentDock;
	TTBDock* FDefaultDock;
	TTBDock* FLastDock;
	int FCurrentSize;
	bool FFloating;
	System::Classes::TNotifyEvent FOnClose;
	System::Classes::TNotifyEvent FOnDockChanged;
	System::Classes::TNotifyEvent FOnMove;
	System::Classes::TNotifyEvent FOnRecreated;
	System::Classes::TNotifyEvent FOnRecreating;
	System::Classes::TNotifyEvent FOnVisibleChanged;
	Vcl::Forms::TCloseQueryEvent FOnCloseQuery;
	TTBDockChangingEvent FOnDockChanging;
	TTBDockChangingEvent FOnDockChangingHidden;
	bool FActivateParent;
	bool FHideWhenInactive;
	bool FCloseButton;
	bool FCloseButtonWhenDocked;
	bool FFullSize;
	bool FResizable;
	bool FShowCaption;
	bool FStretch;
	bool FUseLastDock;
	Vcl::Forms::TBorderStyle FBorderStyle;
	TTBDockMode FDockMode;
	TTBDragHandleStyle FDragHandleStyle;
	TTBDockableTo FDockableTo;
	TTBFloatingMode FFloatingMode;
	bool FSmoothDrag;
	TTBDockableWindowStyles FDockableWindowStyles;
	int FLastRowSize;
	bool FInsertRowBefore;
	int FUpdatingBounds;
	int FDisableArrange;
	int FDisableOnMove;
	int FHidden;
	bool FArrangeNeeded;
	bool FMoved;
	bool FInactiveCaption;
	Winapi::Windows::TPoint FFloatingPosition;
	System::Classes::TList* FDockForms;
	bool FSavedAtRunTime;
	bool FDragMode;
	bool FDragSplitting;
	bool FDragCanSplit;
	bool FSmoothDragging;
	bool FCloseButtonDown;
	bool FCloseButtonHover;
	TTBFloatingWindowParent* FFloatParent;
	int __fastcall GetNonClientWidth();
	int __fastcall GetNonClientHeight();
	bool __fastcall IsLastDockStored();
	bool __fastcall IsWidthAndHeightStored();
	void __fastcall SetAutoResize(bool Value);
	void __fastcall SetBorderStyle(Vcl::Forms::TBorderStyle Value);
	void __fastcall SetCloseButton(bool Value);
	void __fastcall SetCloseButtonWhenDocked(bool Value);
	void __fastcall SetCurrentDock(TTBDock* Value);
	void __fastcall SetDefaultDock(TTBDock* Value);
	void __fastcall SetDockPos(int Value);
	void __fastcall SetDockRow(int Value);
	void __fastcall SetDragHandleStyle(TTBDragHandleStyle Value);
	void __fastcall SetFloating(bool Value);
	void __fastcall SetFloatingMode(TTBFloatingMode Value);
	void __fastcall SetFloatingPosition(const Winapi::Windows::TPoint &Value);
	void __fastcall SetFullSize(bool Value);
	void __fastcall SetLastDock(TTBDock* Value);
	void __fastcall SetResizable(bool Value);
	void __fastcall SetShowCaption(bool Value);
	void __fastcall SetStretch(bool Value);
	void __fastcall SetUseLastDock(bool Value);
	void __fastcall CancelNCHover();
	void __fastcall DrawDraggingOutline(const HDC DC, const Winapi::Windows::TRect &NewRect, const Winapi::Windows::TRect &OldRect, const bool NewDocking, const bool OldDocking);
	void __fastcall RedrawNCArea();
	void __fastcall SetCloseButtonState(bool Pushed);
	void __fastcall ShowNCContextMenu(const short PosX, const short PosY);
	void __fastcall Moved();
	bool __fastcall GetShowingState();
	void __fastcall UpdateCaptionState();
	void __fastcall UpdateTopmostFlag();
	void __fastcall UpdateVisibility();
	void __fastcall ReadSavedAtRunTime(System::Classes::TReader* Reader);
	void __fastcall WriteSavedAtRunTime(System::Classes::TWriter* Writer);
	HIDESBASE MESSAGE void __fastcall CMColorChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMMouseLeave(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMTextChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMShowingChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall CMVisibleChanged(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMContextMenu(Winapi::Messages::TWMContextMenu &Message);
	HIDESBASE MESSAGE void __fastcall WMEraseBkgnd(Winapi::Messages::TWMEraseBkgnd &Message);
	HIDESBASE MESSAGE void __fastcall WMMove(Winapi::Messages::TWMMove &Message);
	HIDESBASE MESSAGE void __fastcall WMMouseMove(Winapi::Messages::TWMMouseMove &Message);
	HIDESBASE MESSAGE void __fastcall WMNCCalcSize(Winapi::Messages::TWMNCCalcSize &Message);
	HIDESBASE MESSAGE void __fastcall WMNCHitTest(Winapi::Messages::TWMNCHitTest &Message);
	MESSAGE void __fastcall WMNCMouseLeave(Winapi::Messages::TMessage &Message);
	MESSAGE void __fastcall WMNCMouseMove(Winapi::Messages::TWMNCMouseMove &Message);
	MESSAGE void __fastcall WMNCLButtonDblClk(Winapi::Messages::TWMNCLButtonDblClk &Message);
	HIDESBASE MESSAGE void __fastcall WMNCLButtonDown(Winapi::Messages::TWMNCLButtonDown &Message);
	HIDESBASE MESSAGE void __fastcall WMNCPaint(Winapi::Messages::TMessage &Message);
	MESSAGE void __fastcall WMNCRButtonUp(Winapi::Messages::TWMNCRButtonUp &Message);
	MESSAGE void __fastcall WMPrint(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMPrintClient(Winapi::Messages::TMessage &Message);
	HIDESBASE MESSAGE void __fastcall WMSetCursor(Winapi::Messages::TWMSetCursor &Message);
	
protected:
	__property bool ActivateParent = {read=FActivateParent, write=FActivateParent, default=1};
	__property bool AutoResize = {read=FAutoResize, write=SetAutoResize, default=1};
	__property Vcl::Forms::TBorderStyle BorderStyle = {read=FBorderStyle, write=SetBorderStyle, default=1};
	__property Color = {default=-16777201};
	__property bool CloseButton = {read=FCloseButton, write=SetCloseButton, default=1};
	__property bool CloseButtonDown = {read=FCloseButtonDown, nodefault};
	__property bool CloseButtonHover = {read=FCloseButtonHover, nodefault};
	__property bool CloseButtonWhenDocked = {read=FCloseButtonWhenDocked, write=SetCloseButtonWhenDocked, default=0};
	__property TTBDock* DefaultDock = {read=FDefaultDock, write=SetDefaultDock};
	__property TTBDockableTo DockableTo = {read=FDockableTo, write=FDockableTo, default=15};
	__property TTBDockableWindowStyles DockableWindowStyles = {read=FDockableWindowStyles, write=FDockableWindowStyles, nodefault};
	__property TTBDockMode DockMode = {read=FDockMode, write=FDockMode, default=0};
	__property TTBDragHandleStyle DragHandleStyle = {read=FDragHandleStyle, write=SetDragHandleStyle, default=2};
	__property TTBFloatingMode FloatingMode = {read=FFloatingMode, write=SetFloatingMode, default=0};
	__property bool FullSize = {read=FFullSize, write=SetFullSize, default=0};
	__property bool InactiveCaption = {read=FInactiveCaption, nodefault};
	__property bool HideWhenInactive = {read=FHideWhenInactive, write=FHideWhenInactive, default=1};
	__property bool Resizable = {read=FResizable, write=SetResizable, default=1};
	__property bool ShowCaption = {read=FShowCaption, write=SetShowCaption, default=1};
	__property bool SmoothDrag = {read=FSmoothDrag, write=FSmoothDrag, default=1};
	__property bool Stretch = {read=FStretch, write=SetStretch, default=0};
	__property bool UseLastDock = {read=FUseLastDock, write=SetUseLastDock, default=1};
	__property System::Classes::TNotifyEvent OnClose = {read=FOnClose, write=FOnClose};
	__property Vcl::Forms::TCloseQueryEvent OnCloseQuery = {read=FOnCloseQuery, write=FOnCloseQuery};
	__property System::Classes::TNotifyEvent OnDockChanged = {read=FOnDockChanged, write=FOnDockChanged};
	__property TTBDockChangingEvent OnDockChanging = {read=FOnDockChanging, write=FOnDockChanging};
	__property TTBDockChangingEvent OnDockChangingHidden = {read=FOnDockChangingHidden, write=FOnDockChangingHidden};
	__property System::Classes::TNotifyEvent OnMove = {read=FOnMove, write=FOnMove};
	__property System::Classes::TNotifyEvent OnRecreated = {read=FOnRecreated, write=FOnRecreated};
	__property System::Classes::TNotifyEvent OnRecreating = {read=FOnRecreating, write=FOnRecreating};
	__property System::Classes::TNotifyEvent OnVisibleChanged = {read=FOnVisibleChanged, write=FOnVisibleChanged};
	virtual void __fastcall CreateParams(Vcl::Controls::TCreateParams &Params);
	virtual void __fastcall DefineProperties(System::Classes::TFiler* Filer);
	DYNAMIC HPALETTE __fastcall GetPalette();
	virtual void __fastcall Loaded();
	DYNAMIC void __fastcall MouseDown(System::Uitypes::TMouseButton Button, System::Classes::TShiftState Shift, int X, int Y);
	virtual void __fastcall Notification(System::Classes::TComponent* AComponent, System::Classes::TOperation Operation);
	DYNAMIC bool __fastcall PaletteChanged(bool Foreground);
	virtual void __fastcall SetParent(Vcl::Controls::TWinControl* AParent);
	void __fastcall Arrange();
	virtual Winapi::Windows::TPoint __fastcall CalcNCSizes();
	void __fastcall ChangeSize(int AWidth, int AHeight);
	DYNAMIC bool __fastcall ChildControlTransparent(Vcl::Controls::TControl* Ctl);
	void __fastcall Close();
	virtual void __fastcall ControlExistsAtPos(const Winapi::Windows::TPoint &P, bool &ControlExists);
	virtual Winapi::Windows::TPoint __fastcall DoArrange(bool CanMoveControls, TTBDockType PreviousDockType, bool NewFloating, TTBDock* NewDock) = 0 ;
	DYNAMIC void __fastcall DoDockChangingHidden(bool NewFloating, TTBDock* DockingTo);
	void __fastcall DoubleClick();
	virtual void __fastcall DrawNCArea(const bool DrawToDC, const HDC ADC, const HRGN Clip);
	virtual void __fastcall GetBaseSize(Winapi::Windows::TPoint &ASize) = 0 ;
	virtual Winapi::Windows::TRect __fastcall GetDockedCloseButtonRect(bool LeftRight);
	DYNAMIC TTBFloatingWindowParentClass __fastcall GetFloatingWindowParentClass();
	virtual void __fastcall GetMinShrinkSize(int &AMinimumSize);
	virtual void __fastcall GetMinMaxSize(int &AMinClientWidth, int &AMinClientHeight, int &AMaxClientWidth, int &AMaxClientHeight);
	virtual TTBShrinkMode __fastcall GetShrinkMode();
	DYNAMIC void __fastcall InitializeOrdering();
	bool __fastcall IsAutoResized();
	DYNAMIC void __fastcall ResizeBegin(TTBSizeHandle SizeHandle);
	DYNAMIC void __fastcall ResizeEnd();
	DYNAMIC void __fastcall ResizeTrack(Winapi::Windows::TRect &Rect, const Winapi::Windows::TRect &OrigRect);
	DYNAMIC void __fastcall ResizeTrackAccept();
	virtual void __fastcall SizeChanging(const int AWidth, const int AHeight);
	virtual int __fastcall GetDockedBorderSize();
	virtual int __fastcall GetDragHandleSize();
	virtual int __fastcall GetDragHandleXOffset();
	
public:
	__property int DragHandleSize = {read=GetDragHandleSize, nodefault};
	__property int DragHandleXOffset = {read=GetDragHandleXOffset, nodefault};
	__property int DockedBorderSize = {read=GetDockedBorderSize, nodefault};
	__property bool Docked = {read=FDocked, nodefault};
	__property Canvas;
	__property TTBDock* CurrentDock = {read=FCurrentDock, write=SetCurrentDock, stored=false};
	__property int CurrentSize = {read=FCurrentSize, write=FCurrentSize, nodefault};
	__property int DockPos = {read=FDockPos, write=SetDockPos, default=-1};
	__property int DockRow = {read=FDockRow, write=SetDockRow, default=0};
	__property bool DragMode = {read=FDragMode, nodefault};
	__property bool DragSplitting = {read=FDragSplitting, nodefault};
	__property int EffectiveDockPos = {read=FEffectiveDockPos, nodefault};
	__property int EffectiveDockRow = {read=FEffectiveDockRow, nodefault};
	__property bool Floating = {read=FFloating, write=SetFloating, default=0};
	__property Winapi::Windows::TPoint FloatingPosition = {read=FFloatingPosition, write=SetFloatingPosition};
	__property TTBDock* LastDock = {read=FLastDock, write=SetLastDock, stored=IsLastDockStored};
	__property int NonClientWidth = {read=GetNonClientWidth, nodefault};
	__property int NonClientHeight = {read=GetNonClientHeight, nodefault};
	__fastcall virtual TTBCustomDockableWindow(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TTBCustomDockableWindow();
	DYNAMIC System::Classes::TComponent* __fastcall GetParentComponent();
	DYNAMIC bool __fastcall HasParent();
	virtual void __fastcall SetBounds(int ALeft, int ATop, int AWidth, int AHeight);
	void __fastcall AddDockForm(TTBCustomForm* const Form);
	void __fastcall AddDockedNCAreaToSize(Winapi::Windows::TPoint &S, const bool LeftRight);
	void __fastcall AddFloatingNCAreaToSize(Winapi::Windows::TPoint &S);
	void __fastcall BeginMoving(const int InitX, const int InitY);
	void __fastcall BeginSizing(const TTBSizeHandle ASizeHandle);
	void __fastcall BeginUpdate();
	DYNAMIC void __fastcall DoneReadingPositionData(const TTBReadPositionData &Data);
	void __fastcall EndUpdate();
	void __fastcall GetDockedNCArea(Winapi::Windows::TPoint &TopLeft, Winapi::Windows::TPoint &BottomRight, const bool LeftRight);
	virtual Winapi::Windows::TPoint __fastcall GetFloatingBorderSize();
	void __fastcall GetFloatingNCArea(Winapi::Windows::TPoint &TopLeft, Winapi::Windows::TPoint &BottomRight);
	bool __fastcall IsMovable();
	void __fastcall MoveOnScreen(const bool OnlyIfFullyOffscreen);
	DYNAMIC void __fastcall ReadPositionData(const TTBReadPositionData &Data);
	void __fastcall RemoveDockForm(TTBCustomForm* const Form);
	DYNAMIC void __fastcall WritePositionData(const TTBWritePositionData &Data);
	
__published:
	__property Height = {stored=IsWidthAndHeightStored};
	__property Width = {stored=IsWidthAndHeightStored};
public:
	/* TWinControl.CreateParented */ inline __fastcall TTBCustomDockableWindow(HWND ParentWindow) : Vcl::Controls::TCustomControl(ParentWindow) { }
	
};


class PASCALIMPLEMENTATION TTBBasicBackground : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
protected:
	virtual void __fastcall Draw(HDC DC, const Winapi::Windows::TRect &DrawRect) = 0 ;
	virtual HPALETTE __fastcall GetPalette() = 0 ;
	virtual void __fastcall RegisterChanges(System::Classes::TNotifyEvent Proc) = 0 ;
	virtual void __fastcall SysColorChanged() = 0 ;
	virtual void __fastcall UnregisterChanges(System::Classes::TNotifyEvent Proc) = 0 ;
	virtual bool __fastcall UsingBackground() = 0 ;
public:
	/* TComponent.Create */ inline __fastcall virtual TTBBasicBackground(System::Classes::TComponent* AOwner) : System::Classes::TComponent(AOwner) { }
	/* TComponent.Destroy */ inline __fastcall virtual ~TTBBasicBackground() { }
	
};


class PASCALIMPLEMENTATION TTBBackground : public TTBBasicBackground
{
	typedef TTBBasicBackground inherited;
	
private:
	Vcl::Graphics::TBitmap* FBitmap;
	Vcl::Graphics::TBitmap* FBitmapCache;
	System::Uitypes::TColor FBkColor;
	System::Classes::TList* FNotifyList;
	bool FTransparent;
	void __fastcall BitmapChanged(System::TObject* Sender);
	void __fastcall SetBitmap(Vcl::Graphics::TBitmap* Value);
	void __fastcall SetBkColor(System::Uitypes::TColor Value);
	void __fastcall SetTransparent(bool Value);
	
protected:
	virtual void __fastcall Draw(HDC DC, const Winapi::Windows::TRect &DrawRect);
	virtual HPALETTE __fastcall GetPalette();
	virtual void __fastcall RegisterChanges(System::Classes::TNotifyEvent Proc);
	virtual void __fastcall SysColorChanged();
	virtual void __fastcall UnregisterChanges(System::Classes::TNotifyEvent Proc);
	virtual bool __fastcall UsingBackground();
	
public:
	__fastcall virtual TTBBackground(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TTBBackground();
	
__published:
	__property Vcl::Graphics::TBitmap* Bitmap = {read=FBitmap, write=SetBitmap};
	__property System::Uitypes::TColor BkColor = {read=FBkColor, write=SetBkColor, default=-16777201};
	__property bool Transparent = {read=FTransparent, write=SetTransparent, default=0};
};


//-- var, const, procedure ---------------------------------------------------
extern DELPHI_PACKAGE TTBDockType __fastcall TBGetDockTypeOf(TTBDock* const Control, const bool Floating);
extern DELPHI_PACKAGE TTBCustomForm* __fastcall TBGetToolWindowParentForm(TTBCustomDockableWindow* const ToolWindow);
extern DELPHI_PACKAGE TTBCustomForm* __fastcall TBValidToolWindowParentForm(TTBCustomDockableWindow* const ToolWindow);
extern DELPHI_PACKAGE void __fastcall TBCustomLoadPositions(System::Classes::TComponent* const OwnerComponent, const TTBPositionReadIntProc ReadIntProc, const TTBPositionReadStringProc ReadStringProc, const TTBPositionExtraData ExtraData);
extern DELPHI_PACKAGE void __fastcall TBCustomSavePositions(System::Classes::TComponent* const OwnerComponent, const TTBPositionWriteIntProc WriteIntProc, const TTBPositionWriteStringProc WriteStringProc, const TTBPositionExtraData ExtraData);
extern DELPHI_PACKAGE void __fastcall TBIniLoadPositions(System::Classes::TComponent* const OwnerComponent, System::Inifiles::TCustomIniFile* const IniFile, const System::UnicodeString SectionNamePrefix)/* overload */;
extern DELPHI_PACKAGE void __fastcall TBIniLoadPositions(System::Classes::TComponent* const OwnerComponent, const System::UnicodeString Filename, const System::UnicodeString SectionNamePrefix)/* overload */;
extern DELPHI_PACKAGE void __fastcall TBIniSavePositions(System::Classes::TComponent* const OwnerComponent, System::Inifiles::TCustomIniFile* const IniFile, const System::UnicodeString SectionNamePrefix)/* overload */;
extern DELPHI_PACKAGE void __fastcall TBIniSavePositions(System::Classes::TComponent* const OwnerComponent, const System::UnicodeString Filename, const System::UnicodeString SectionNamePrefix)/* overload */;
extern DELPHI_PACKAGE void __fastcall TBRegLoadPositions(System::Classes::TComponent* const OwnerComponent, const unsigned RootKey, const System::UnicodeString BaseRegistryKey);
extern DELPHI_PACKAGE void __fastcall TBRegSavePositions(System::Classes::TComponent* const OwnerComponent, const unsigned RootKey, const System::UnicodeString BaseRegistryKey);
}	/* namespace Tb2dock */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_TB2DOCK)
using namespace Tb2dock;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// TB2DockHPP
