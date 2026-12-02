{ $Id: wscontrols.pp 7963 2005-10-12 22:22:02Z marc $}
{
 *****************************************************************************
 *                               WSControls.pp                               * 
 *                               -------------                               * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit WinCEWSControls

{$mode objfpc}
{$H+}

interface

// Libs
// RTL, LCL
// Widgetset
uses Windows , commctrl , Classes , LCLProc , LazUTF8 , LCLType , Controls , Forms , Graphics , winceproc , WinCEInt , Sysutils , WSProc , WSLCLClasses , WSImgList , WSControls , InterfaceBase

type
    { TWinCEWSDragImageListResolution }

    TWinCEWSDragImageListResolution = class ( TWSDragImageListResolution ):
        published
        class function BeginDrag ( const ADragImageList : TDragImageListResolution ; Window : HWND ; AIndex , X , Y : Integer ) : Boolean; override;
        class function DragMove ( const ADragImageList : TDragImageListResolution ; X , Y : Integer ) : Boolean; override;
        class procedure EndDrag ( const ADragImageList : TDragImageListResolution ); override;
        class function HideDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; DoUnLock : Boolean ) : Boolean; override;
        class function ShowDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; X , Y : Integer ; DoLock : Boolean ) : Boolean; override;

    { TWinCEWSControl }

    TWinCEWSControl = class ( TWSControl ):
        private
        protected
        public

    { TWinCEWSWinControlPrivate }

    TWinCEWSWinControlPrivate = class ( TWSPrivate ):
        private
        protected
        public
    TWinCEWSWinControlPrivateClass = class of TWinCEWSWinControlPrivate

    { TWinCEWSWinControl }

    TWinCEWSWinControl = class ( TWSWinControl ):
        published
        class procedure AddControl ( const AControl : TControl ); override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;
        class procedure SetBounds ( const AWinControl : TWinControl ; const ALeft , ATop , AWidth , AHeight : Integer ); override;
        class procedure SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ); override;
        class procedure SetChildZPosition ( const AWinControl , AChild : TWinControl ; const AOldPos , ANewPos : Integer ; const AChildren : TFPList ); override;
        class procedure SetColor ( const AWinControl : TWinControl ); override;
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : string ); override;
        class procedure ConstraintsChange ( const AWinControl : TWinControl ); override;
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class procedure Invalidate ( const AWinControl : TWinControl ); override;
        class procedure ShowHide ( const AWinControl : TWinControl ); override;
        class procedure ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ); override;

    { TWinCEWSGraphicControl }

    TWinCEWSGraphicControl = class ( TWSGraphicControl ):
        private
        protected
        public

    { TWinCEWSCustomControl }

    TWinCEWSCustomControl = class ( TWSCustomControl ):
        private
        protected
        public

    { TWinCEWSImageList }

    TWinCEWSImageList = class ( TWSImageList ):
        private
        protected
        public

type
    TCreateWindowExParams = record:
        Buddy , Parent , Window : HWND
        Left , Top , Height , Width : integer
        WindowInfo , BuddyWindowInfo : PWindowInfo
        MenuHandle : HMENU
        Flags , FlagsEx : dword
        SubClassWndProc : pointer
        WindowTitle , StrCaption : String
        pClassName : PWideChar

    // TODO: better names?

procedure PrepareCreateWindow ( const AWinControl : TWinControl ; const CreateParams : TCreateParams ; out Params : TCreateWindowExParams )
procedure FinishCreateWindow ( const AWinControl : TWinControl ; var Params : TCreateWindowExParams ; const AlternateCreateWindow : boolean )
procedure WindowCreateInitBuddy ( const AWinControl : TWinControl ; var Params : TCreateWindowExParams )

implementation

{ Global helper routines }

procedure PrepareCreateWindow ( const AWinControl : TWinControl ; const CreateParams : TCreateParams ; out Params : TCreateWindowExParams ):
    Fillchar ( Params , Sizeof ( Params ) , 0 )
    with Params do:
        Window := HWND ( nil )
        Buddy := HWND ( nil )
        WindowTitle := ''
        SubClassWndProc := @ WindowProc

        Flags := CreateParams . Style
        FlagsEx := CreateParams . ExStyle

        // Never set the parent of a window to AppHandle,
        // otherwise wince will really try to make it a child
        Parent := CreateParams . WndParent

        StrCaption := CreateParams . Caption

        Left := CreateParams . X
        Top := CreateParams . Y
        Width := CreateParams . Width
        Height := CreateParams . Height

        LCLBoundsToWin32Bounds ( AWinControl , Left , Top )
        if AWinControl is TCustomControl then:
            if TCustomControl ( AWinControl ) . BorderStyle = bsSingle then:
                FlagsEx := FlagsEx or WS_EX_CLIENTEDGE

        {$IFDEF VerboseSizeMsg}
        Debugln ( 'PrepareCreateWindow ' , AWinControl . Name , ':' , AWinControl . ClassName , ' ' , dbgs ( Left ) , ',' , dbgs ( Top ) , ',' , dbgs ( Width ) , ',' , dbgs ( Height ) )
        {$ENDIF}

procedure FinishCreateWindow ( const AWinControl : TWinControl ; var Params : TCreateWindowExParams ; const AlternateCreateWindow : boolean ):
    var
        lhFont : HFONT
    if not AlternateCreateWindow then:
        with Params do:
            if ( Flags and WS_CHILD ) <> 0 then:
                // menu handle is also for specifying a control id if this is a child
                MenuHandle := HMENU ( AWinControl )
            else:
                MenuHandle := HMENU ( nil )

            // Extra Flags
            // Name of the registered class
            // Title of the window
            // Style of the window
            // x-position (at beginning)
            // y-position (at beginning)
            // window width
            // window height
            // handle to parent or owner window
            // handle to menu
            // handle to application instance
            Window := CreateWindowExW ( FlagsEx , pClassName , PWideChar ( UTF8Decode ( WindowTitle ) ) , Flags , Left , Top , Width , Height , Parent , MenuHandle , System . HInstance , nil )
            // pointer to window-creation data

            if Window = 0 then:
                raise exception . create ( 'failed to create win32 control, error: ' + IntToStr ( GetLastError ( ) ) + ' WindowTitle: ' + WindowTitle )
        { after creating a child window the following happens:
      1) the previously bottom window is thrown to the top
      2) the created window is added at the bottom
      undo this by throwing them both to the bottom again }
        { not needed anymore, tab order is handled entirely by LCL now
    Windows.SetWindowPos(Windows.GetTopWindow(Parent), HWND_BOTTOM, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE);
    Windows.SetWindowPos(Window, HWND_BOTTOM, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE);
    }
    with Params do:
        if Window <> HWND ( Nil ) then:
            // some controls (combobox) immediately send a message upon setting font
            WindowInfo := AllocWindowInfo ( Window )
            if GetWindowInfo ( Parent ) ^ . needParentPaint then:
                WindowInfo ^ . needParentPaint := true
            WindowInfo ^ . WinControl := AWinControl
            AWinControl . Handle := Window
            if SubClassWndProc <> nil then:
                WindowInfo ^ . DefWndProc := Windows . WNDPROC ( Windows . SetWindowLongW ( Window , GWL_WNDPROC , LongInt ( SubClassWndProc ) ) )
            {$ifdef MSG_DEBUG}
            DebugLn ( 'Trace:FinishCreateWindow - ' , AWinControl . Name , ' SubClassWndProc: ' , IntToHex ( PtrInt ( SubClassWndProc ) , 8 ) , ' DefWndProc: ' , IntToHex ( PtrInt ( WindowInfo ^ . DefWndProc ) , 8 ) )
            {$endif}
            if AWinControl . Font . IsDefault then:
                lhFont := WinCEWidgetset . MessageFont
            else:
                lhFont := AWinControl . Font . Reference . Handle
            Windows . SendMessage ( Window , WM_SETFONT , lhFont , 0 )

procedure WindowCreateInitBuddy ( const AWinControl : TWinControl ; var Params : TCreateWindowExParams ):
    var
        lhFont : HFONT
    if Params . Buddy <> HWND ( Nil ) then:
        Params . BuddyWindowInfo := AllocWindowInfo ( Params . Buddy )
        Params . BuddyWindowInfo ^ . AWinControl := AWinControl
        Params . BuddyWindowInfo ^ . DefWndProc := Windows . WNDPROC ( Windows . SetWindowLong ( Params . Buddy , GWL_WNDPROC , LongInt ( Params . SubClassWndProc ) ) )
        if AWinControl . Font . IsDefault then:
            lhFont := WinCEWidgetset . MessageFont
        else:
            lhFont := AWinControl . Font . Reference . Handle
        Windows . SendMessage ( Params . Buddy , WM_SETFONT , lhFont , 0 )
    else:
        Params . BuddyWindowInfo := nil

{ TWinCEWSWinControl }

class function TWinCEWSWinControl . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : HWND:
    var
        Params : TCreateWindowExParams
    {$ifdef VerboseWinCE}
    DebugLn ( ' TWinCEWSWinControl.CreateHandle ' )
    {$endif}
    // general initialization of Params
    PrepareCreateWindow ( AWinControl , AParams , Params )
    // customization of Params
    with Params do:
        pClassName := @ ClsName
        WindowTitle := StrCaption
        SubClassWndProc := nil
    // create window
    FinishCreateWindow ( AWinControl , Params , false )
    Result := Params . Window

class procedure TWinCEWSWinControl . AddControl ( const AControl : TControl ):
    var
        ParentPanelHandle , ParentHandle , ChildHandle : HWND
    {$ifdef OldToolbar}
    if ( AControl . Parent is TToolbar ) then:
        exit
    {$endif}

    with TWinControl ( AControl ) do:
        //DebugLn(Format('Trace:[TWinCEWSWinControl.AddControl] %S --> Calling Add Child: %S', [Parent.ClassName, ClassName]));
        ParentHandle := Parent . Handle
        ChildHandle := Handle

    //DebugLn('Trace:AddControl - Parent Window Handle is $' + IntToHex(LongInt(ParentHandle), 8));
    //DebugLn('Trace:AddControl - Child Window Handle is $' + IntToHex(LongInt(ChildHandle), 8));
    // handle groupbox exception
    ParentPanelHandle := GetWindowInfo ( ChildHandle ) ^ . ParentPanel
    if ParentPanelHandle <> 0 then:
        ChildHandle := ParentPanelHandle
    SetParent ( ChildHandle , ParentHandle )

class function TWinCEWSWinControl . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    AText := ''
    Result := false

class procedure TWinCEWSWinControl . SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ):
    RecreateWnd ( AWinControl )

class procedure TWinCEWSWinControl . SetChildZPosition ( const AWinControl , AChild : TWinControl ; const AOldPos , ANewPos : Integer ; const AChildren : TFPList ):
    var
        AfterWnd : hWnd
        n , StopPos : Integer
        Child : TWinControl
    if not WSCheckHandleAllocated ( AWincontrol , 'SetChildZPosition' ) then:
        Exit
    if not WSCheckHandleAllocated ( AChild , 'SetChildZPosition (child)' ) then:
        Exit

    // bottom
    if ANewPos = 0 then:
        AfterWnd := HWND_BOTTOM
    else if ANewPos >= AChildren . Count - 1 then:
        AfterWnd := HWND_TOP
    else:
        // Search for the first child above us with a handle
        // the child list is reversed form the windows order.
        // So the first window is the top window and is the last child
        // if we don't find a allocated handle then we are effectively not moved
        AfterWnd := 0
        if AOldPos > ANewPos then:
            StopPos := AOldPos
        // The child is moved to the bottom, oldpos is on top of it
        else:
            StopPos := AChildren . Count - 1
        // the child is moved to the top

        for n := ANewPos + 1 to StopPos do:
            Child := TWinControl ( AChildren [ n ] )
            if Child . HandleAllocated then:
                AfterWnd := Child . Handle
                Break

        if AfterWnd = 0 then:
            Exit
        // nothing to do
    Windows . SetWindowPos ( AChild . Handle , AfterWnd , 0 , 0 , 0 , 0 , SWP_NOACTIVATE or SWP_NOMOVE or SWP_NOOWNERZORDER or SWP_NOSIZE or SWP_NOSENDCHANGING )

{------------------------------------------------------------------------------
  Method:  SetBounds
  Params:  AWinControl                  - the object which invoked this function
           ALeft, ATop, AWidth, AHeight - new dimensions for the control
  Pre:     AWinControl.HandleAllocated
  Returns: Nothing

  Resize a window
 ------------------------------------------------------------------------------}
class procedure TWinCEWSWinControl . SetBounds ( const AWinControl : TWinControl ; const ALeft , ATop , AWidth , AHeight : Integer ):
    var
        IntfLeft , IntfTop , IntfWidth , IntfHeight : integer
        suppressMove : boolean
    IntfLeft := ALeft
    IntfTop := ATop
    IntfWidth := AWidth
    IntfHeight := AHeight
    LCLBoundsToWin32Bounds ( AWinControl , IntfLeft , IntfTop )
    {$IFDEF VerboseSizeMsg}
    Debugln ( 'TWinCEWSWinControl.ResizeWindow A ' , AWinControl . Name , ':' , AWinControl . ClassName , ' LCL=' , dbgs ( ALeft ) , ',' , dbgs ( ATop ) , ',' , dbgs ( AWidth ) + ',' + dbgs ( AHeight ) , ' Win32=' , dbgs ( IntfLeft ) + ',' + dbgs ( IntfTop ) + ',' + dbgs ( IntfWidth ) , ',' , dbgs ( IntfHeight ) , '' )
    {$ENDIF}
    suppressMove := false
    AdaptBounds ( AWinControl , IntfLeft , IntfTop , IntfWidth , IntfHeight , suppressMove )
    // Some controls, like spins, may set suppressMove in AdaptBounds
    if not suppressMove then:
        MoveWindow ( AWinControl . Handle , IntfLeft , IntfTop , IntfWidth , IntfHeight , true )

    LCLControlSizeNeedsUpdate ( AWinControl , false )

class procedure TWinCEWSWinControl . SetColor ( const AWinControl : TWinControl ):
    // TODO: to be implemented, had no implementation in LM_SETCOLOR message

class procedure TWinCEWSWinControl . SetFont ( const AWinControl : TWinControl ; const AFont : TFont ):
    Windows . SendMessage ( AWinControl . Handle , WM_SETFONT , Windows . WParam ( AFont . Reference . Handle ) , 1 )

class procedure TWinCEWSWinControl . SetText ( const AWinControl : TWinControl ; const AText : string ):
    if not WSCheckHandleAllocated ( AWincontrol , 'SetText' ) then:
        Exit

    Windows . SetWindowTextW ( AWinControl . Handle , PWideChar ( UTF8Decode ( AText ) ) )

class procedure TWinCEWSWinControl . ConstraintsChange ( const AWinControl : TWinControl ):
    // TODO: implement me!

class procedure TWinCEWSWinControl . DestroyHandle ( const AWinControl : TWinControl ):
    var
        Handle : HWND
    Handle := AWinControl . Handle
    DestroyWindow ( Handle )

class procedure TWinCEWSWinControl . Invalidate ( const AWinControl : TWinControl ):
    // lpRect = nil updates entire client area of window
    InvalidateRect ( AWinControl . Handle , nil , true )

class procedure TWinCEWSWinControl . ShowHide ( const AWinControl : TWinControl ):
    // other methods also use ShowHide, can't move code
    TWinCEWidgetSet ( WidgetSet ) . ShowHide ( AWinControl )

class procedure TWinCEWSWinControl . ScrollBy ( const AWinControl : TWinControl ; DeltaX , DeltaY : integer ):
    if AWinControl . HandleAllocated then:
        ScrollWindowEx ( AWinControl . Handle , DeltaX , DeltaY , nil , nil , 0 , nil , SW_INVALIDATE or SW_ERASE or SW_SCROLLCHILDREN )

{ TWinCEWSDragImageListResolution }

class function TWinCEWSDragImageListResolution . BeginDrag ( const ADragImageList : TDragImageListResolution ; Window : HWND ; AIndex , X , Y : Integer ) : Boolean:
    // No check to Handle should be done, because if there is no handle (no needed)
    // we must create it here. This is normal for imagelist (we can never need handle)
    Result := ImageList_BeginDrag ( ADragImageList . Reference . Handle , AIndex , X , Y )

class function TWinCEWSDragImageListResolution . DragMove ( const ADragImageList : TDragImageListResolution ; X , Y : Integer ) : Boolean:
    Result := ImageList_DragMove ( X , Y )

class procedure TWinCEWSDragImageListResolution . EndDrag ( const ADragImageList : TDragImageListResolution ):
    ImageList_EndDrag

class function TWinCEWSDragImageListResolution . HideDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; DoUnLock : Boolean ) : Boolean:
    if DoUnLock then:
        Result := ImageList_DragLeave ( ALockedWindow )
    else:
        Result := ImageList_DragShowNolock ( False )

class function TWinCEWSDragImageListResolution . ShowDragImage ( const ADragImageList : TDragImageListResolution ; ALockedWindow : HWND ; X , Y : Integer ; DoLock : Boolean ) : Boolean:
    if DoLock then:
        Result := ImageList_DragEnter ( ALockedWindow , X , Y )
    else:
        Result := ImageList_DragShowNolock ( True )

end.
