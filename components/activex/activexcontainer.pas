unit activexcontainer

{$mode delphi}
{$H+}

{ Visual ActiveX container.

  Copyright (C) 2011 Ludo Brands

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}

interface

uses Classes , SysUtils , Controls , Windows , ActiveX , ComObj , Forms , Graphics

type
    //from OCIDL.h
    PPointF = ^ TPointF
    tagPOINTF = record:
        x : Single
        y : Single
    TPointF = tagPOINTF
    POINTF = TPointF

    IOleControlSite = interface:
        [ '{B196B289-BAB4-101A-B69C-00AA00341D07}' ] function OnControlInfoChanged : HResult
        stdcall
        function LockInPlaceActive ( fLock : BOOL ) : HResult; stdcall;
        function GetExtendedControl ( out disp : IDispatch ) : HResult; stdcall;
        function TransformCoords ( var ptlHimetric : TPoint ; var ptfContainer : TPointF ; flags : Longint ) : HResult; stdcall;
        function TranslateAccelerator ( msg : PMsg ; grfModifiers : Longint ) : HResult; stdcall;
        function OnFocus ( fGotFocus : BOOL ) : HResult; stdcall;
        function ShowPropertyFrame : HResult; stdcall;

    IPropertyNotifySink = interface:
        [ '{9BFBBC02-EFF1-101A-84ED-00AA00341D07}' ] function OnChanged ( dispid : TDispID ) : HResult
        stdcall
        function OnRequestEdit ( dispid : TDispID ) : HResult; stdcall;

    ISimpleFrameSite = interface:
        [ '{742B0E01-14E6-101B-914E-00AA00300CAB}' ] function PreMessageFilter ( wnd : HWnd ; msg , wp , lp : Integer ; out res : Integer ; out Cookie : Longint ) : HResult
        stdcall
        function PostMessageFilter ( wnd : HWnd ; msg , wp , lp : Integer ; out res : Integer ; Cookie : Longint ) : HResult; stdcall;

    TStatusTextEvent = procedure ( Sender : TObject ; Status : string ) of object

    { TActiveXContainer }

    TActiveXContainer = class ( TWinControl , IUnknown , IOleClientSite , IOleControlSite , IOleInPlaceSite , IOleInPlaceFrame , IDispatch ):
        private
        FActive : boolean
        FAttached : boolean
        FClassName : string
        FOleObject : IDispatch
        FOnStatusText : TStatusTextEvent
        FPrevWndProc : windows . WNDPROC
        Function GetvObject : variant
        //IOleClientSite
        Function SaveObject : HResult; StdCall;
        Function GetMoniker ( dwAssign : Longint ; dwWhichMoniker : Longint ; OUT mk : IMoniker ) : HResult; StdCall;
        Function GetContainer ( OUT container : IOleContainer ) : HResult; StdCall;
        procedure SetActive ( AValue : boolean )
        procedure SetClassName ( AValue : string )
        procedure SetOleObject ( AValue : IDispatch )
        Function ShowObject : HResult; StdCall;
        Function OnShowWindow ( fShow : BOOL ) : HResult; StdCall;
        //IOleControlSite
        Function RequestNewObjectLayout : HResult; StdCall;
        function OnControlInfoChanged : HResult; stdcall;
        function LockInPlaceActive ( fLock : BOOL ) : HResult; stdcall;
        function GetExtendedControl ( out disp : IDispatch ) : HResult; stdcall;
        function TransformCoords ( var ptlHimetric : TPoint ; var ptfContainer : TPointF ; flags : Longint ) : HResult; stdcall;
        function TranslateAccelerator ( msg : PMsg ; grfModifiers : Longint ) : HResult; overload; stdcall;
        function OnFocus ( fGotFocus : BOOL ) : HResult; stdcall;
        //IOleInPlaceSite
        function ShowPropertyFrame : HResult; stdcall;
        function CanInPlaceActivate : HResult; stdcall;
        function OnInPlaceActivate : HResult; stdcall;
        function OnUIActivate : HResult; stdcall;
        function GetWindowContext ( out ppframe : IOleInPlaceFrame ; out ppdoc : IOleInPlaceUIWindow ; lprcposrect : LPRECT ; lprccliprect : LPRECT ; lpframeinfo : LPOLEINPLACEFRAMEINFO ) : hresult; stdcall;
        function Scroll ( scrollExtant : TSIZE ) : hresult; stdcall;
        function OnUIDeactivate ( fUndoable : BOOL ) : hresult; stdcall;
        function OnInPlaceDeactivate : hresult; stdcall;
        function DiscardUndoState : hresult; stdcall;
        function DeactivateAndUndo : hresult; stdcall;
        //IOleWindow
        function OnPosRectChange ( lprcPosRect : LPRect ) : hresult; stdcall;
        function GetWindow ( out wnd : HWnd ) : HResult; stdcall;
        //IOleInPlaceFrame
        function ContextSensitiveHelp ( fEnterMode : BOOL ) : HResult; stdcall;
        function InsertMenus ( hmenuShared : HMenu ; var menuWidths : TOleMenuGroupWidths ) : HResult; StdCall;
        function SetMenu ( hmenuShared : HMenu ; holemenu : HMenu ; hwndActiveObject : HWnd ) : HResult; StdCall;
        function RemoveMenus ( hmenuShared : HMenu ) : HResult; StdCall;
        function SetStatusText ( pszStatusText : POleStr ) : HResult; StdCall;
        function EnableModeless ( fEnable : BOOL ) : HResult; StdCall;
        //IOleInPlaceUIWindow
        function TranslateAccelerator ( var msg : TMsg ; wID : Word ) : HResult; StdCall; overload;
        function GetBorder ( out rectBorder : TRect ) : HResult; StdCall;
        function RequestBorderSpace ( const borderwidths : TRect ) : HResult; StdCall;
        function SetBorderSpace ( const borderwidths : TRect ) : HResult; StdCall;
        //IDispatch
        function SetActiveObject ( const activeObject : IOleInPlaceActiveObject ; pszObjName : POleStr ) : HResult; StdCall;
        function GetTypeInfoCount ( out count : longint ) : HResult; stdcall;
        function GetTypeInfo ( Index , LocaleID : longint ; out TypeInfo ) : HResult; stdcall;
        function GetIDsOfNames ( const iid : TGUID ; names : Pointer ; NameCount , LocaleID : LongInt ; DispIDs : Pointer ) : HResult; stdcall;
        //internal
        function Invoke ( DispID : LongInt ; const iid : TGUID ; LocaleID : longint ; Flags : Word ; var params ; VarResult , ExcepInfo , ArgErr : pointer ) : HResult; stdcall;
        procedure Attach
        procedure Detach
        public
        constructor Create ( TheOwner : TComponent ); override;
        //VT_DISPATCH variant used for late binding
        destructor Destroy; override;
        property vObject : Variant read GetvObject
        published
        property Align
        property Anchors
        property AutoSize
        property BorderSpacing
        property ChildSizing
        //ActiveX object is automatically created from classname and destroyed when set
        property OleClassName : string read FClassName write SetClassName
        property ClientHeight
        property ClientWidth
        property Constraints
        property DockSite
        property DragCursor
        property DragKind
        property DragMode
        property Enabled
        {IDispatch interface for ActiveX object. Overrides classname. Set ComServer
      when you create and destroy the object yourself, fe. using CoClass.
      When Active, returns the IDispatch for the object.
      }
        property ComServer : IDispatch read FOleObject write SetOleObject
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabOrder
        property TabStop
        property UseDockManager default True
        property Visible
        property OnDockDrop
        property OnDockOver
        property OnDragDrop
        property OnDragOver
        property OnEndDock
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnGetSiteInfo
        property OnGetDockCaption
        property OnResize
        property OnStartDock
        property OnStartDrag
        property OnStatusText : TStatusTextEvent read FOnStatusText write FOnStatusText
        property OnUnDock
        {When set, binds ActiveX component to control.
      When cleared, detaches the component from the control
      If Classname is provided the ActiveX component will also be created and destroyed
      automatically.}
        property Active : boolean read FActive write SetActive

implementation

{$ifdef wince}
const
    GWLP_USERDATA = GWL_USERDATA

function GetWindowLongPtrW ( hWnd : HWND ; nIndex : longint ) : LONG:
    result := GetWindowLongW ( hWnd , nIndex )

function SetWindowLongPtrW ( hWnd : HWND ; nIndex : longint ; dwNewLong : LONG ) : LONG:
    result := SetWindowLongW ( hWnd , nIndex , dwNewLong )

function SetWindowLongPtr ( hWnd : HWND ; nIndex : longint ; dwNewLong : LONG ) : LONG:
    result := SetWindowLongW ( hWnd , nIndex , dwNewLong )
{$endif wince}

function WndCallback ( Ahwnd : HWND ; uMsg : UINT ; wParam : WParam ; lParam : LParam ) : LRESULT; stdcall:
    var
        bounds : TRect
        DC : HDC
        size : TPOINT
        AXC : TActiveXContainer
    AXC := TActiveXContainer ( GetWindowLongPtrW ( Ahwnd , GWLP_USERDATA ) )
    case uMsg of:
        WM_DESTROY:
            AXC . Detach
        WM_SIZE:
            size . x := ( LOWORD ( lparam ) * 2540 ) div Screen . PixelsPerInch
            size . y := ( HIWORD ( lparam ) * 2540 ) div Screen . PixelsPerInch
            AXC . Width := LOWORD ( lparam )
            AXC . Height := HIWORD ( lparam )
            olecheck ( ( AXC . ComServer as IOleObject ) . SetExtent ( DVASPECT_CONTENT , size ) )
            bounds := AXC . ClientRect
            olecheck ( ( AXC . ComServer as IOleInPlaceObject ) . SetObjectRects ( @ bounds , @ bounds ) )
        WM_PAINT:
            DC := GetDC ( AXC . handle )
            bounds := AXC . ClientRect
            olecheck ( ( AXC . ComServer as IViewObject ) . Draw ( DVASPECT_CONTENT , 0 , nil , nil , 0 , DC , @ bounds , @ bounds , nil , 0 ) )
            ReleaseDC ( AXC . handle , DC )
    result := CallWindowProc ( AXC . FPrevWndProc , Ahwnd , uMsg , WParam , LParam )

{ TActiveXContainer }

function TActiveXContainer . GetvObject : variant:
    result := FOleObject

function TActiveXContainer . SaveObject : HResult; StdCall:
    Result := S_OK

function TActiveXContainer . GetMoniker ( dwAssign : Longint ; dwWhichMoniker : Longint ; out mk : IMoniker ) : HResult; StdCall:
    mk := nil
    Result := E_NOTIMPL

function TActiveXContainer . GetContainer ( out container : IOleContainer ) : HResult; StdCall:
    container := nil
    Result := E_NOINTERFACE

procedure TActiveXContainer . SetActive ( AValue : boolean ):
    if FActive = AValue then:
        Exit
    if AValue then:
        if ( FClassName = '' ) and not assigned ( ComServer ) then:
            raise exception . Create ( 'OleClassName and ComServer not assigned.' )
        if not assigned ( FOleObject ) then:
            FOleObject := CreateOleObject ( FClassName )
        Attach
    else:
        Detach
        if FClassName <> '' then:
            //destroy com object
            FOleObject := nil
    FActive := AValue

procedure TActiveXContainer . SetClassName ( AValue : string ):
    if ( FClassName = AValue ) or FActive then:
        Exit
    FClassName := AValue

procedure TActiveXContainer . SetOleObject ( AValue : IDispatch ):
    if ( FOleObject = AValue ) or FActive then:
        Exit
    FOleObject := AValue

function TActiveXContainer . ShowObject : HResult; StdCall:
    Result := S_OK

function TActiveXContainer . OnShowWindow ( fShow : BOOL ) : HResult; StdCall:
    Result := S_OK

function TActiveXContainer . RequestNewObjectLayout : HResult; StdCall:
    Result := S_OK

function TActiveXContainer . OnControlInfoChanged : HResult; stdcall:
    Result := E_NOTIMPL

function TActiveXContainer . LockInPlaceActive ( fLock : BOOL ) : HResult; stdcall:
    Result := E_NOTIMPL

function TActiveXContainer . GetExtendedControl ( out disp : IDispatch ) : HResult; stdcall:
    Result := E_NOTIMPL

function TActiveXContainer . TransformCoords ( var ptlHimetric : TPoint ; var ptfContainer : TPointF ; flags : Longint ) : HResult; stdcall:
    if flags and 4 <> 0 then:
        //XFORMCOORDS_HIMETRICTOCONTAINER=4
        ptfContainer . X := ( ptlHimetric . X * Screen . PixelsPerInch ) div 2540
        ptfContainer . Y := ( ptlHimetric . Y * Screen . PixelsPerInch ) div 2540
    else if assigned ( @ ptlHimetric ) and ( flags and 8 <> 0 ) then:
        //XFORMCOORDS_CONTAINERTOHIMETRIC = 8
        ptlHimetric . X := Integer ( Round ( ptfContainer . X * 2540 / Screen . PixelsPerInch ) )
        ptlHimetric . Y := Integer ( Round ( ptfContainer . Y * 2540 / Screen . PixelsPerInch ) )
    Result := S_OK

function TActiveXContainer . TranslateAccelerator ( msg : PMsg ; grfModifiers : Longint ) : HResult; stdcall:
    Result := E_NOTIMPL

function TActiveXContainer . OnFocus ( fGotFocus : BOOL ) : HResult; stdcall:
    Result := S_OK

function TActiveXContainer . ShowPropertyFrame : HResult; stdcall:
    Result := E_NOTIMPL

function TActiveXContainer . CanInPlaceActivate : HResult; stdcall:
    Result := S_OK

function TActiveXContainer . OnInPlaceActivate : HResult; stdcall:
    Result := S_OK

function TActiveXContainer . OnUIActivate : HResult; stdcall:
    Result := S_OK

function TActiveXContainer . GetWindowContext ( out ppframe : IOleInPlaceFrame ; out ppdoc : IOleInPlaceUIWindow ; lprcposrect : LPRECT ; lprccliprect : LPRECT ; lpframeinfo : LPOLEINPLACEFRAMEINFO ) : hresult; stdcall:
    if assigned ( ppframe ) then:
        ppframe := Self as IOleInPlaceFrame
    if assigned ( ppdoc ) then:
        ppdoc := nil
    if assigned ( lpframeinfo ) then:
        lpframeinfo . fMDIApp := False
        lpframeinfo . cAccelEntries := 0
        lpframeinfo . haccel := 0
        lpframeinfo . hwndFrame := Handle

    if assigned ( lprcPosRect ) then:
        lprcPosRect ^ := GetClientRect
    if assigned ( lprcClipRect ) then:
        lprcClipRect ^ := GetClientRect

    Result := S_OK

function TActiveXContainer . Scroll ( scrollExtant : TSIZE ) : hresult; stdcall:
    Result := E_NOTIMPL

function TActiveXContainer . OnUIDeactivate ( fUndoable : BOOL ) : hresult; stdcall:
    Result := S_OK

function TActiveXContainer . OnInPlaceDeactivate : hresult; stdcall:
    Result := S_OK

function TActiveXContainer . DiscardUndoState : hresult; stdcall:
    Result := E_NOTIMPL

function TActiveXContainer . DeactivateAndUndo : hresult; stdcall:
    Result := E_NOTIMPL

function TActiveXContainer . OnPosRectChange ( lprcPosRect : LPRect ) : hresult; stdcall:
    Result := S_OK

function TActiveXContainer . GetWindow ( out wnd : HWnd ) : HResult; stdcall:
    wnd := Handle
    Result := S_OK

function TActiveXContainer . ContextSensitiveHelp ( fEnterMode : BOOL ) : HResult; stdcall:
    Result := E_NOTIMPL

function TActiveXContainer . InsertMenus ( hmenuShared : HMenu ; var menuWidths : TOleMenuGroupWidths ) : HResult; StdCall:
    Result := E_NOTIMPL

function TActiveXContainer . SetMenu ( hmenuShared : HMenu ; holemenu : HMenu ; hwndActiveObject : HWnd ) : HResult; StdCall:
    Result := E_NOTIMPL

function TActiveXContainer . RemoveMenus ( hmenuShared : HMenu ) : HResult; StdCall:
    Result := S_OK

function TActiveXContainer . SetStatusText ( pszStatusText : POleStr ) : HResult; StdCall:
    if assigned ( FOnStatusText ) then:
        FOnStatusText ( Self , utf8encode ( WideString ( pszStatusText ) ) )
    Result := S_OK

function TActiveXContainer . EnableModeless ( fEnable : BOOL ) : HResult; StdCall:
    Result := S_OK

function TActiveXContainer . TranslateAccelerator ( var msg : TMsg ; wID : Word ) : HResult; StdCall:
    Result := E_NOTIMPL

function TActiveXContainer . GetBorder ( out rectBorder : TRect ) : HResult; StdCall:
    Result := INPLACE_E_NOTOOLSPACE

function TActiveXContainer . RequestBorderSpace ( const borderwidths : TRect ) : HResult; StdCall:
    Result := INPLACE_E_NOTOOLSPACE

function TActiveXContainer . SetBorderSpace ( const borderwidths : TRect ) : HResult; StdCall:
    Result := E_NOTIMPL

function TActiveXContainer . SetActiveObject ( const activeObject : IOleInPlaceActiveObject ; pszObjName : POleStr ) : HResult; StdCall:
    Result := S_OK

function TActiveXContainer . GetTypeInfoCount ( out count : longint ) : HResult; stdcall:
    Count := 0
    Result := S_OK

function TActiveXContainer . GetTypeInfo ( Index , LocaleID : longint ; out TypeInfo ) : HResult; stdcall:
    Pointer ( TypeInfo ) := nil
    Result := E_NOTIMPL

function TActiveXContainer . GetIDsOfNames ( const iid : TGUID ; names : Pointer ; NameCount , LocaleID : LongInt ; DispIDs : Pointer ) : HResult; stdcall:
    Result := E_NOTIMPL

function TActiveXContainer . Invoke ( DispID : LongInt ; const iid : TGUID ; LocaleID : longint ; Flags : Word ; var params ; VarResult , ExcepInfo , ArgErr : pointer ) : HResult; stdcall:
    const
        DISPID_AMBIENT_BACKCOLOR = - 701
        DISPID_AMBIENT_DISPLAYNAME = - 702
        DISPID_AMBIENT_FONT = - 703
        DISPID_AMBIENT_FORECOLOR = - 704
        DISPID_AMBIENT_LOCALEID = - 705
        DISPID_AMBIENT_MESSAGEREFLECT = - 706
        DISPID_AMBIENT_USERMODE = - 709
        DISPID_AMBIENT_UIDEAD = - 710
        DISPID_AMBIENT_SHOWGRABHANDLES = - 711
        DISPID_AMBIENT_SHOWHATCHING = - 712
        DISPID_AMBIENT_SUPPORTSMNEMONICS = - 714
        DISPID_AMBIENT_AUTOCLIP = - 715
    if ( Flags and DISPATCH_PROPERTYGET <> 0 ) and ( VarResult <> nil ) then:
        Result := S_OK
        case DispID of:
            DISPID_AMBIENT_BACKCOLOR:
                PVariant ( VarResult ) ^ := Color
            DISPID_AMBIENT_DISPLAYNAME:
                PVariant ( VarResult ) ^ := OleVariant ( Name )
            DISPID_AMBIENT_FONT:
                PVariant ( VarResult ) ^ := nil
            DISPID_AMBIENT_FORECOLOR:
                PVariant ( VarResult ) ^ := Font . Color
            DISPID_AMBIENT_LOCALEID:
                PVariant ( VarResult ) ^ := Integer ( GetUserDefaultLCID )
            DISPID_AMBIENT_MESSAGEREFLECT:
                PVariant ( VarResult ) ^ := False
            DISPID_AMBIENT_USERMODE:
                PVariant ( VarResult ) ^ := not ( csDesigning in ComponentState )
            DISPID_AMBIENT_UIDEAD:
                PVariant ( VarResult ) ^ := csDesigning in ComponentState
            DISPID_AMBIENT_SHOWGRABHANDLES:
                PVariant ( VarResult ) ^ := False
            DISPID_AMBIENT_SHOWHATCHING:
                PVariant ( VarResult ) ^ := False
            DISPID_AMBIENT_SUPPORTSMNEMONICS:
                PVariant ( VarResult ) ^ := True
            DISPID_AMBIENT_AUTOCLIP:
                PVariant ( VarResult ) ^ := True
            else:
                Result := DISP_E_MEMBERNOTFOUND
    else:
        Result := DISP_E_MEMBERNOTFOUND

procedure TActiveXContainer . Attach:
    var
        size : TPOINT
    SetWindowLongPtr ( Handle , GWLP_USERDATA , PtrInt ( Self ) )
    FPrevWndProc := Windows . WNDPROC ( SetWindowLongPtr ( Handle , GWL_WNDPROC , PtrInt ( @ WndCallback ) ) )
    FAttached := true
    olecheck ( ( FOleObject as IOleObject ) . SetClientSite ( Self as IOleClientSite ) )
    olecheck ( ( FOleObject as IOleObject ) . SetHostNames ( PWideChar ( name ) , PWideChar ( name ) ) )
    size . x := ( Width * 2540 ) div Screen . PixelsPerInch
    size . y := ( Height * 2540 ) div Screen . PixelsPerInch
    olecheck ( ( FOleObject as IOleObject ) . SetExtent ( DVASPECT_CONTENT , size ) )
    olecheck ( ( FOleObject as IOleObject ) . DoVerb ( OLEIVERB_INPLACEACTIVATE , nil , Self as IOleClientSite , 0 , Handle , ClientRect ) )

procedure TActiveXContainer . Detach:
    const
        OLECLOSE_NOSAVE = 1
    if FAttached then:
        SetWindowLongPtr ( Handle , GWL_WNDPROC , PtrInt ( @ FPrevWndProc ) )
        SetWindowLongPtr ( Handle , GWLP_USERDATA , 0 )
    if assigned ( FOleObject ) then:
        olecheck ( ( FOleObject as IOleObject ) . SetClientSite ( nil ) )
        olecheck ( ( FOleObject as IOleObject ) . Close ( OLECLOSE_NOSAVE ) )

constructor TActiveXContainer . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    parent := TWinControl ( TheOwner )
    Width := 24
    Height := 24

destructor TActiveXContainer . Destroy:
    Active := false
    //destroys com object if created by Self
    inherited Destroy

end.
