// CodeGear C++Builder
// Copyright (c) 1995, 2025 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'TB2Acc.pas' rev: 37.00 (Windows)

#ifndef TB2AccHPP
#define TB2AccHPP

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
#include <Vcl.Dialogs.hpp>
#include <TB2Item.hpp>
#include <System.Types.hpp>

//-- user supplied -----------------------------------------------------------

namespace Tb2acc
{
//-- forward type declarations -----------------------------------------------
__interface DELPHIINTERFACE ITBAccessible;
typedef System::DelphiInterface<ITBAccessible> _di_ITBAccessible;
class DELPHICLASS TTBCustomAccObject;
class DELPHICLASS TTBViewAccObject;
class DELPHICLASS TTBItemViewerAccObject;
//-- type declarations -------------------------------------------------------
typedef System::OleVariant TTBVariant;

__interface  INTERFACE_UUID("{618736E0-3C3D-11CF-810C-00AA00389B71}") ITBAccessible  : public IDispatch 
{
	virtual HRESULT __stdcall get_accParent(/* out */ _di_IDispatch &ppdispParent) = 0 ;
	virtual HRESULT __stdcall get_accChildCount(/* out */ int &pcountChildren) = 0 ;
	virtual HRESULT __stdcall get_accChild(TTBVariant varChild, /* out */ _di_IDispatch &ppdispChild) = 0 ;
	virtual HRESULT __stdcall get_accName(TTBVariant varChild, /* out */ System::WideString &pszName) = 0 ;
	virtual HRESULT __stdcall get_accValue(TTBVariant varChild, /* out */ System::WideString &pszValue) = 0 ;
	virtual HRESULT __stdcall get_accDescription(TTBVariant varChild, /* out */ System::WideString &pszDescription) = 0 ;
	virtual HRESULT __stdcall get_accRole(TTBVariant varChild, /* out */ TTBVariant &pvarRole) = 0 ;
	virtual HRESULT __stdcall get_accState(TTBVariant varChild, /* out */ TTBVariant &pvarState) = 0 ;
	virtual HRESULT __stdcall get_accHelp(TTBVariant varChild, /* out */ System::WideString &pszHelp) = 0 ;
	virtual HRESULT __stdcall get_accHelpTopic(/* out */ System::WideString &pszHelpFile, TTBVariant varChild, /* out */ int &pidTopic) = 0 ;
	virtual HRESULT __stdcall get_accKeyboardShortcut(TTBVariant varChild, /* out */ System::WideString &pszKeyboardShortcut) = 0 ;
	virtual HRESULT __stdcall get_accFocus(/* out */ TTBVariant &pvarID) = 0 ;
	virtual HRESULT __stdcall get_accSelection(/* out */ TTBVariant &pvarChildren) = 0 ;
	virtual HRESULT __stdcall get_accDefaultAction(TTBVariant varChild, /* out */ System::WideString &pszDefaultAction) = 0 ;
	virtual HRESULT __stdcall accSelect(int flagsSelect, TTBVariant varChild) = 0 ;
	virtual HRESULT __stdcall accLocation(/* out */ int &pxLeft, /* out */ int &pyTop, /* out */ int &pcxWidth, /* out */ int &pcyHeight, TTBVariant varChild) = 0 ;
	virtual HRESULT __stdcall accNavigate(int navDir, TTBVariant varStart, /* out */ TTBVariant &pvarEnd) = 0 ;
	virtual HRESULT __stdcall accHitTest(int xLeft, int yTop, /* out */ TTBVariant &pvarID) = 0 ;
	virtual HRESULT __stdcall accDoDefaultAction(TTBVariant varChild) = 0 ;
	virtual HRESULT __stdcall put_accName(TTBVariant varChild, const System::WideString pszName) = 0 ;
	virtual HRESULT __stdcall put_accValue(TTBVariant varChild, const System::WideString pszValue) = 0 ;
};

#pragma pack(push,4)
class PASCALIMPLEMENTATION TTBCustomAccObject : public Tb2item::TTBBaseAccObject
{
	typedef Tb2item::TTBBaseAccObject inherited;
	
private:
	TTBCustomAccObject* FPrevious;
	TTBCustomAccObject* FNext;
	static bool AccessibilityFinalized;
	
public:
	__fastcall TTBCustomAccObject();
	__fastcall virtual ~TTBCustomAccObject();
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TTBViewAccObject : public TTBCustomAccObject
{
	typedef TTBCustomAccObject inherited;
	
private:
	Tb2item::TTBView* FView;
	bool __fastcall Check(const TTBVariant &varChild, HRESULT &ErrorCode);
	HRESULT __stdcall accDoDefaultAction(TTBVariant varChild);
	HRESULT __stdcall accHitTest(int xLeft, int yTop, /* out */ TTBVariant &pvarID);
	HRESULT __stdcall accLocation(/* out */ int &pxLeft, /* out */ int &pyTop, /* out */ int &pcxWidth, /* out */ int &pcyHeight, TTBVariant varChild);
	HRESULT __stdcall accNavigate(int navDir, TTBVariant varStart, /* out */ TTBVariant &pvarEnd);
	HRESULT __stdcall accSelect(int flagsSelect, TTBVariant varChild);
	HRESULT __stdcall get_accChild(TTBVariant varChild, /* out */ _di_IDispatch &ppdispChild);
	HRESULT __stdcall get_accChildCount(/* out */ int &pcountChildren);
	HRESULT __stdcall get_accDefaultAction(TTBVariant varChild, /* out */ System::WideString &pszDefaultAction);
	HRESULT __stdcall get_accDescription(TTBVariant varChild, /* out */ System::WideString &pszDescription);
	HRESULT __stdcall get_accFocus(/* out */ TTBVariant &pvarID);
	HRESULT __stdcall get_accHelp(TTBVariant varChild, /* out */ System::WideString &pszHelp);
	HRESULT __stdcall get_accHelpTopic(/* out */ System::WideString &pszHelpFile, TTBVariant varChild, /* out */ int &pidTopic);
	HRESULT __stdcall get_accKeyboardShortcut(TTBVariant varChild, /* out */ System::WideString &pszKeyboardShortcut);
	HRESULT __stdcall get_accName(TTBVariant varChild, /* out */ System::WideString &pszName);
	HRESULT __stdcall get_accParent(/* out */ _di_IDispatch &ppdispParent);
	HRESULT __stdcall get_accRole(TTBVariant varChild, /* out */ TTBVariant &pvarRole);
	HRESULT __stdcall get_accSelection(/* out */ TTBVariant &pvarChildren);
	HRESULT __stdcall get_accState(TTBVariant varChild, /* out */ TTBVariant &pvarState);
	HRESULT __stdcall get_accValue(TTBVariant varChild, /* out */ System::WideString &pszValue);
	HRESULT __stdcall put_accName(TTBVariant varChild, const System::WideString pszName);
	HRESULT __stdcall put_accValue(TTBVariant varChild, const System::WideString pszValue);
	
public:
	__fastcall TTBViewAccObject(Tb2item::TTBView* AView);
	__fastcall virtual ~TTBViewAccObject();
	virtual void __fastcall ClientIsDestroying();
private:
	void *__ITBAccessible;	// ITBAccessible 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {618736E0-3C3D-11CF-810C-00AA00389B71}
	operator _di_ITBAccessible()
	{
		_di_ITBAccessible intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator ITBAccessible*(void) { return (ITBAccessible*)&__ITBAccessible; }
	#endif
	
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TTBItemViewerAccObject : public TTBCustomAccObject
{
	typedef TTBCustomAccObject inherited;
	
private:
	Tb2item::TTBItemViewer* FViewer;
	bool __fastcall Check(const TTBVariant &varChild, HRESULT &ErrorCode);
	bool __fastcall IsActionable();
	bool __fastcall IsAvailable();
	bool __fastcall IsFocusable();
	HRESULT __stdcall accDoDefaultAction(TTBVariant varChild);
	HRESULT __stdcall accHitTest(int xLeft, int yTop, /* out */ TTBVariant &pvarID);
	HRESULT __stdcall accLocation(/* out */ int &pxLeft, /* out */ int &pyTop, /* out */ int &pcxWidth, /* out */ int &pcyHeight, TTBVariant varChild);
	HRESULT __stdcall accNavigate(int navDir, TTBVariant varStart, /* out */ TTBVariant &pvarEnd);
	HRESULT __stdcall accSelect(int flagsSelect, TTBVariant varChild);
	HRESULT __stdcall get_accChild(TTBVariant varChild, /* out */ _di_IDispatch &ppdispChild);
	HRESULT __stdcall get_accChildCount(/* out */ int &pcountChildren);
	HRESULT __stdcall get_accDefaultAction(TTBVariant varChild, /* out */ System::WideString &pszDefaultAction);
	HRESULT __stdcall get_accDescription(TTBVariant varChild, /* out */ System::WideString &pszDescription);
	HRESULT __stdcall get_accFocus(/* out */ TTBVariant &pvarID);
	HRESULT __stdcall get_accHelp(TTBVariant varChild, /* out */ System::WideString &pszHelp);
	HRESULT __stdcall get_accHelpTopic(/* out */ System::WideString &pszHelpFile, TTBVariant varChild, /* out */ int &pidTopic);
	HRESULT __stdcall get_accKeyboardShortcut(TTBVariant varChild, /* out */ System::WideString &pszKeyboardShortcut);
	HRESULT __stdcall get_accName(TTBVariant varChild, /* out */ System::WideString &pszName);
	HRESULT __stdcall get_accParent(/* out */ _di_IDispatch &ppdispParent);
	HRESULT __stdcall get_accRole(TTBVariant varChild, /* out */ TTBVariant &pvarRole);
	HRESULT __stdcall get_accSelection(/* out */ TTBVariant &pvarChildren);
	HRESULT __stdcall get_accState(TTBVariant varChild, /* out */ TTBVariant &pvarState);
	HRESULT __stdcall get_accValue(TTBVariant varChild, /* out */ System::WideString &pszValue);
	HRESULT __stdcall put_accName(TTBVariant varChild, const System::WideString pszName);
	HRESULT __stdcall put_accValue(TTBVariant varChild, const System::WideString pszValue);
	
public:
	__fastcall TTBItemViewerAccObject(Tb2item::TTBItemViewer* AViewer);
	__fastcall virtual ~TTBItemViewerAccObject();
	virtual void __fastcall ClientIsDestroying();
	void __fastcall HandleAccSelect(const bool AExecute);
private:
	void *__ITBAccessible;	// ITBAccessible 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {618736E0-3C3D-11CF-810C-00AA00389B71}
	operator _di_ITBAccessible()
	{
		_di_ITBAccessible intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator ITBAccessible*(void) { return (ITBAccessible*)&__ITBAccessible; }
	#endif
	
};

#pragma pack(pop)

//-- var, const, procedure ---------------------------------------------------
extern DELPHI_PACKAGE int __stdcall (*LresultFromObjectFunc)(const GUID &riid, unsigned wParam, System::_di_IInterface pUnk);
extern DELPHI_PACKAGE HRESULT __stdcall (*AccessibleObjectFromWindowFunc)(HWND hwnd, unsigned dwId, const GUID &riid, /* out */ void *ppvObject);
extern DELPHI_PACKAGE int ViewAccObjectInstances;
extern DELPHI_PACKAGE int ItemViewerAccObjectInstances;
extern DELPHI_PACKAGE void __fastcall CallNotifyWinEvent(unsigned event, HWND hwnd, unsigned idObject, System::LongInt idChild);
extern DELPHI_PACKAGE bool __fastcall InitializeOleAcc(void);
}	/* namespace Tb2acc */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_TB2ACC)
using namespace Tb2acc;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// TB2AccHPP
