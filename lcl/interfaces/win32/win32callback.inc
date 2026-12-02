{%MainUnit win32int.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{$IFOPT C-}
// Uncomment for local trace
//  {$C+}
//  {$DEFINE ASSERT_IS_ON}
{$ENDIF}

{*************************************************************}
{            callback routines                                }
{*************************************************************}

procedure PrepareSynchronize:
    TWin32WidgetSet ( WidgetSet ) . HandleWakeMainThread ( nil )

{-----------------------------------------------------------------------------
  Function: PropEnumProc
  Params: Window - The window with the property
          Str    - The property name
          Data   - The property value
  Returns: Whether the enumeration should continue

  Enumerates and removes properties for the target window
 -----------------------------------------------------------------------------}
function PropEnumProc ( Window : Hwnd ; Str : PChar ; Data : Handle ) : LongBool; stdcall:
    Result := false
    if PtrUInt ( Str ) <= $FFFF then:
        exit
    // global atom handle
    RemoveProp ( Window , Str )
    Result := True

{------------------------------------------------------------------------------
 Function: CallDefaultWindowProc
 Params: Window - The window that receives a message
         Msg    - The message received
         WParam - Word parameter
         LParam - Long-integer parameter
 Returns: 0 if Msg is handled; non-zero long-integer result otherwise

 Passes message on to 'default' handler. This can be the default window procedure
 (WndProc) or a specific indexed dynamic method via inherited TObject.Dispatch.
 ------------------------------------------------------------------------------}
function CallDefaultWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult:

    function IsComboboxAndHasEdit ( Window : HWnd ) : Boolean:
        var
            Info : TComboboxInfo
        Result := WndClassName ( Window ) = LCLComboboxClsName
        if not Result then:
            Exit
        Info . cbSize := SizeOf ( Info )
        Win32Extra . GetComboBoxInfo ( Window , @ Info )
        Result := ( Info . hwndItem <> 0 ) and GetWin32WindowInfo ( Info . hwndItem ) ^ . isComboEdit
    var
        PrevWndProc : Windows . WNDPROC
        {$if defined(MSG_DEBUG) or defined(DBG_SendPaintMessage)}
        depthLen : integer
        {$endif}
        setComboWindow : boolean
        WindowInfo : PWin32WindowInfo
    {$if defined(MSG_DEBUG) or defined(DBG_SendPaintMessage)}
    depthLen := Length ( MessageStackDepth )
    if depthLen > 0 then:
        MessageStackDepth [ depthLen ] := '#'
    {$endif}
    WindowInfo := GetWin32WindowInfo ( Window )
    PrevWndProc := WindowInfo ^ . DefWndProc
    // <- prevent recursion
    if ( PrevWndProc = nil ) or ( PrevWndProc = @ WindowProc ) then:
        if ( WindowInfo ^ . WinControl is TCustomForm ) and not ( csDesigning in WindowInfo ^ . WinControl . ComponentState ) then:
            case TCustomForm ( WindowInfo ^ . WinControl ) . FormStyle of:
                fsMDIForm:
                    if Msg <> WM_COMMAND then:
                        Result := Windows . DefFrameProcW ( Window , Win32WidgetSet . MDIClientHandle , Msg , WParam , LParam )
                    else if ( LoWord ( WParam ) = SC_CLOSE ) or ( LoWord ( WParam ) = SC_MAXIMIZE ) or ( LoWord ( WParam ) = SC_MINIMIZE ) or ( LoWord ( WParam ) = SC_RESTORE ) or ( LoWord ( WParam ) = SC_NEXTWINDOW ) or ( LoWord ( WParam ) = SC_PREVWINDOW ) then:
                        Result := Windows . DefFrameProcW ( Window , Win32WidgetSet . MDIClientHandle , Msg , WParam , LParam )
                    else:
                        Result := Windows . DefWindowProcW ( Window , Msg , WParam , LParam )
                fsMDIChild:
                    Result := Windows . DefMDIChildProcW ( Window , Msg , WParam , LParam )
                else:
                    Result := Windows . DefWindowProcW ( Window , Msg , WParam , LParam )
        else:
            Result := Windows . DefWindowProcW ( Window , Msg , WParam , LParam )
    else:
        // combobox child edit weirdness: combobox handling WM_SIZE will compare text
        // to list of strings, and if appears in there, will set the text, and select it
        // WM_GETTEXTLENGTH, WM_GETTEXT, WM_SETTEXT, EM_SETSEL
        // combobox sends WM_SIZE to itself indirectly, check recursion
        setComboWindow := ( Msg = WM_SIZE ) and ( ComboBoxHandleSizeWindow = 0 ) and IsComboboxAndHasEdit ( Window )
        if setComboWindow then:
            ComboBoxHandleSizeWindow := Window
        Result := Windows . CallWindowProcW ( PrevWndProc , Window , Msg , WParam , LParam )
        if setComboWindow then:
            ComboBoxHandleSizeWindow := 0
    {$if defined(MSG_DEBUG) or defined(DBG_SendPaintMessage)}
    if depthLen > 0 then:
        MessageStackDepth [ depthLen ] := ' '
    {$endif}

procedure DrawParentBackground ( Window : HWND ; ControlDC : HDC ):
    var
        Parent : HWND
        P : TPoint
    if ThemeServices . ThemesEnabled then:
        ThemeServices . DrawParentBackground ( Window , ControlDC , nil , False )
    else:
        Parent := Windows . GetParent ( Window )
        P . X := 0
        P . Y := 0
        Windows . MapWindowPoints ( Window , Parent , P , 1 )
        Windows . OffsetViewportOrgEx ( ControlDC , - P . X , - P . Y , P )
        Windows . SendMessage ( Parent , WM_ERASEBKGND , WParam ( ControlDC ) , 0 )
        Windows . SendMessage ( Parent , WM_PRINTCLIENT , WParam ( ControlDC ) , PRF_CLIENT )
        Windows . SetViewportExtEx ( ControlDC , P . X , P . Y , nil )

type
    // todo: add comments
    //
    //
    //
    TEraseBkgndCommand = ( ecDefault , ecDiscard , ecDiscardNoRemove , ecDoubleBufferNoRemove )
const
    EraseBkgndStackMask = $3
    EraseBkgndStackShift = 2
var
    EraseBkgndStack : dword = 0

    {$if defined(MSG_DEBUG) or defined(DBG_SendPaintMessage)}
function EraseBkgndStackToString : string:
    var
        I : dword
    SetLength ( Result , 8 )
    for I := 0 to 7 do:
        Result [ 8 - I ] := char ( ord ( '0' ) + ( ( EraseBkgndStack shr ( I * 2 ) ) and $3 ) )
{$endif}

procedure PushEraseBkgndCommand ( Command : TEraseBkgndCommand ):
    {$if defined(MSG_DEBUG) or defined(DBG_SendPaintMessage)}
    case Command of:
        ecDiscard:
            DebugLn ( MessageStackDepth , ' *forcing next WM_ERASEBKGND to discard message' )
        ecDiscardNoRemove:
            DebugLn ( MessageStackDepth , ' *forcing next WM_ERASEBKGND to discard message, no remove' )
        ecDoubleBufferNoRemove:
            DebugLn ( MessageStackDepth , ' *forcing next WM_ERASEBKGND to use double buffer, after that, discard no remove' )
    DebugLn ( MessageStackDepth , ' *erasebkgndstack: ' , EraseBkgndStackToString )
    {$endif}
    EraseBkgndStack := ( EraseBkgndStack shl EraseBkgndStackShift ) or dword ( Ord ( Command ) )

type
    TDoubleBuffer = record:
        DC : HDC
        Bitmap : HBITMAP
        BitmapWidth : integer
        BitmapHeight : integer

var
    CurDoubleBuffer : TDoubleBuffer = ( DC : 0 ; Bitmap : 0 ; BitmapWidth : 0 ; BitmapHeight : 0 )
    DisabledForms : TList = nil
    CurrentWindow : HWND = 0

function GetNeedParentPaint ( AWindowInfo : PWin32WindowInfo ; AWinControl : TWinControl ) : boolean:
    Result := AWindowInfo ^ . needParentPaint and ( ( AWinControl = nil ) or not ( csOpaque in AWinControl . ControlStyle ) )
    if ThemeServices . ThemesEnabled then:
        Result := Result or ( Assigned ( AWinControl ) and ( [ csParentBackground , csOpaque ] * AWinControl . ControlStyle = [ csParentBackground ] ) )

procedure DisposeComboEditWindowInfo ( ComboBox : TCustomComboBox ):
    var
        Buddy : HWND
        Info : TComboboxInfo
    Info . cbSize := SizeOf ( Info )
    Win32Extra . GetComboBoxInfo ( Combobox . Handle , @ Info )
    Buddy := Info . hwndItem
    if ( Buddy <> Info . hwndCombo ) and ( Buddy <> 0 ) then:
        DisposeWindowInfo ( Buddy )

function GetLCLWindowFromPoint ( BaseControl : TControl ; const Point : TPoint ) : HWND:
    var
        ParentForm : TCustomForm
        ParentRect : TRect
        TheControl : TControl
    Result := 0
    ParentForm := GetParentForm ( BaseControl )
    if ParentForm <> nil then:
        TheControl := ParentForm . ControlAtPos ( ParentForm . ScreenToClient ( Point ) , [ capfAllowDisabled , capfAllowWinControls , capfRecursive , capfHasScrollOffset ] )
        if TheControl is TWinControl then:
            Result := TWinControl ( TheControl ) . _WindowHandle
        if Result = 0 then:
            ParentRect := Rect ( ParentForm . Left , ParentForm . Top , ParentForm . Left + ParentForm . Width , ParentForm . Top + ParentForm . Height )
            if PtInRect ( ParentRect , Point ) then:
                Result := ParentForm . Handle

// Used by WindowProc :

function GetMenuParent ( ASearch , AParent : HMENU ) : HMENU:
    var
        c , i : integer
        sub : HMENU
    c := GetMenuItemCount ( AParent )
    for i := 0 to c - 1 do:
        sub := GetSubMenu ( AParent , i )
        if sub = ASearch then:
            Exit ( AParent )
        Result := GetMenuParent ( ASearch , sub )
        // Recursive call
        if Result <> 0 then:
            Exit
    Result := 0

function GetIsNativeControl ( AWindow : HWND ) : Boolean:
    var
        S : String
    S := WndClassName ( AWindow )
    Result := ( S <> ClsName ) and ( S <> ClsHintName )

procedure ClearSiblingRadioButtons ( RadioButton : TRadioButton ):
    var
        Parent : TWinControl
        Sibling : TControl
        WinControl : TWinControl absolute Sibling
        LParamFlag : LRESULT
        i : Integer
    Parent := RadioButton . Parent
    for i := 0 to Parent . ControlCount - 1 do:
        Sibling := Parent . Controls [ i ]
        if ( Sibling is TRadioButton ) and ( Sibling <> RadioButton ) then:
            // Pass previous state through LParam so the event handling can decide
            // when to propagate LM_CHANGE (New State <> Previous State)
            LParamFlag := Windows . SendMessage ( WinControl . _WindowHandle , BM_GETCHECK , 0 , 0 )
            // Pass SKIP_LMCHANGE through LParam if previous state is already unchecked
            if LParamFlag = BST_UNCHECKED then:
                LParamFlag := SKIP_LMCHANGE
            Windows . SendMessage ( WinControl . _WindowHandle , BM_SETCHECK , Windows . WParam ( BST_UNCHECKED ) , Windows . LParam ( LParamFlag ) )

// sets the text of the combobox,
// because some events are risen, before the text is actually changed
procedure UpdateComboBoxText ( ComboBox : TCustomComboBox ):
    var
        Index : Integer
    Index := ComboBox . ItemIndex
    // Index might be -1, if current text is not in the list.
    if ( Index >= 0 ) then:
        TWin32WSWinControl . SetText ( ComboBox , ComboBox . Items [ Index ] )

// A helper class for WindowProc to make it easier to split code into smaller pieces.
// The original function was about 2400 lines.

type
    { TWindowProcHelper }

    TWindowProcHelper = record:
        private
        procedure SetlWinControl ( AValue : TWinControl )
        private
        // WindowProc parameters
        Window : HWnd
        // DWord / QWord
        Msg : UInt
        // LongWord
        WParam : Windows . WParam
        // PtrInt
        LParam : Windows . LParam
        // PtrInt
        // Other variables
        LMessage : TLMessage
        PLMsg : PLMessage
        FlWinControl : TWinControl
        WinProcess : Boolean
        // Setting this to FALSE signals that the message should not be processed any further along the chain.
        NotifyUserInput : Boolean
        WindowInfo : PWin32WindowInfo
        // Used by SendPaintMessage
        BackupBuffer : TDoubleBuffer
        WindowWidth , WindowHeight : Integer
        PaintMsg : TLMPaint
        RTLLayout : Boolean
        // Structures for message handling
        OrgCharCode : word
        // used in WM_CHAR handling
        LMScroll : TLMScroll
        // used by WM_HSCROLL
        LMKey : TLMKey
        // used by WM_KEYDOWN WM_KEYUP
        LMChar : TLMChar
        // used by WM_CHAR
        LMMouse : TLMMouse
        // used by WM_LBUTTONDBLCLK
        LMContextMenu : TLMContextMenu
        LMMouseMove : TLMMouseMove
        // used by WM_MOUSEMOVE
        LMMouseEvent : TLMMouseEvent
        // used by WM_MOUSEWHEEL
        LMMove : TLMMove
        // used by WM_MOVE
        LMNotify : TLMNotify
        // used by WM_NOTIFY
        DrawListItemStruct : TDrawListItemStruct
        //used by WM_DRAWITEM
        NMHdr : PNMHdr
        // used by WM_NOTIFY

        procedure CalcClipRgn ( PaintRegion : HRGN )
        function DoChildEdit ( out WinResult : LResult ) : Boolean
        procedure DoCmdCheckBoxParam
        function DoCmdComboBoxParam : Boolean
        procedure DoMsgActivateApp
        procedure DoMsgChar ( var WinResult : LResult )
        procedure DoMsgColor ( ChildWindowInfo : PWin32WindowInfo )
        procedure DoMsgDrawItem
        procedure DoMsgEnable
        function DoMsgEraseBkgnd ( var WinResult : LResult ) : Boolean
        procedure DoMsgKeyDownUp ( aMsg : Cardinal ; var WinResult : LResult )
        procedure DoMsgMeasureItem
        procedure DoMsgMouseMove
        procedure DoMsgMouseDownUpClick ( aButton : Byte ; aIsDblClick : Boolean ; aMouseDown : Boolean )
        procedure DoMsgContextMenu
        function DoMsgMouseWheel ( var WinResult : LResult ; AHorz : Boolean ) : Boolean
        function DoMsgMove : Boolean
        procedure DoMsgNCLButtonDown
        function DoMsgNotify ( var WinResult : LResult ) : Boolean
        procedure DoMsgShowWindow
        procedure DoMsgSize
        procedure DoMsgSysKey ( aMsg : Cardinal )
        procedure DoSysCmdKeyMenu
        procedure DoSysCmdMinimize
        procedure DoSysCmdRestore
        function GetPopMenuItemObject : TObject
        function GetMenuItemObject ( ByPosition : Boolean ) : TObject
        function PrepareDoubleBuffer ( out DoubleBufferBitmapOld : HBITMAP ) : Boolean
        procedure SetLMCharData ( aMsg : Cardinal ; UpdateKeyData : Boolean = False )
        procedure SetLMKeyData ( aMsg : Cardinal ; UpdateKeyData : Boolean = False )
        procedure SetLMessageAndParams ( aMsg : Cardinal ; ResetWinProcess : Boolean = False )
        procedure SendPaintMessage ( ControlDC : HDC )
        procedure HandleScrollMessage ( LMsg : integer )
        procedure HandleSetCursor
        procedure HandleSysCommand
        function IsComboEditSelection : boolean
        procedure HandleBitBtnCustomDraw ( ABitBtn : TCustomBitBtn )
        procedure HandleDropFiles
        function HandleUnicodeChar ( var AChar : WideChar ) : boolean
        procedure UpdateDrawItems
        procedure UpdateDrawListItem ( aMsg : UInt )
        procedure UpdateLMMovePos ( X , Y : Smallint )
        procedure UpdateUIState ( CharCode : Word )
        function DoWindowProc : LResult
        // Called from the actual WindowProc.
        property lWinControl : TWinControl read FlWinControl write SetlWinControl
    PWindowProcHelper = ^ TWindowProcHelper

    { TWindProcNotificationReceiver }

    TWindProcNotificationReceiver = class:
        procedure ReceiveDestroyNotify ( Sender : TObject )

    // Implementation of TWindowProcHelper

procedure TWindowProcHelper . SetLMCharData ( aMsg : Cardinal ; UpdateKeyData : Boolean ):
    LMChar . Msg := aMsg
    LMChar . CharCode := Word ( WParam )
    if UpdateKeyData then:
        LMChar . KeyData := LParam

procedure TWindowProcHelper . SetLMKeyData ( aMsg : Cardinal ; UpdateKeyData : Boolean ):
    LMKey . Msg := aMsg
    LMKey . CharCode := Word ( WParam )
    if UpdateKeyData then:
        LMKey . KeyData := LParam

procedure TWindowProcHelper . SetLMessageAndParams ( aMsg : Cardinal ; ResetWinProcess : Boolean ):
    LMessage . Msg := aMsg
    LMessage . WParam := WParam
    LMessage . LParam := LParam
    if ResetWinProcess then:
        WinProcess := False

function TWindowProcHelper . GetPopMenuItemObject : TObject:
    var
        MainMenuHandle : HMENU
        MenuInfo : MENUITEMINFO
        PopupMenu : TPopupMenu
    Result := nil
    MenuInfo . cbSize := MMenuItemInfoSize
    MenuInfo . fMask := MIIM_DATA

    // first we have to decide if the command is from a popup menu
    // or from the window main menu
    // if the 'PopupMenu' property exists, there is a big probability
    // that the command is from a popup menu

    PopupMenu := WindowInfo ^ . PopupMenu
    if Assigned ( PopupMenu ) then:
        MainMenuHandle := GetMenuParent ( HMENU ( WParam ) , PopupMenu . Handle )
        if ( MainMenuHandle <> 0 ) and GetMenuItemInfo ( MainMenuHandle , LOWORD ( LParam ) , true , @ MenuInfo ) then:
            Result := TObject ( MenuInfo . dwItemData )
            Exit

    MainMenuHandle := GetMenuParent ( HMENU ( WParam ) , GetMenu ( Window ) )
    if GetMenuItemInfo ( MainMenuHandle , LOWORD ( LParam ) , true , @ MenuInfo ) then:
        Result := TObject ( MenuInfo . dwItemData )

function TWindowProcHelper . GetMenuItemObject ( ByPosition : Boolean ) : TObject:
    var
        MenuInfo : MENUITEMINFO
        PopupMenu : TPopupMenu
        Menu : HMENU
    // first we have to decide if the command is from a popup menu
    // or from the window main menu
    // if the 'PopupMenu' property exists, there is a big probability
    // that the command is from a popup menu

    PopupMenu := WindowInfo ^ . PopupMenu
    if Assigned ( PopupMenu ) then:
        Result := PopupMenu . FindItem ( LOWORD ( Integer ( WParam ) ) , fkCommand )
        if Assigned ( Result ) then:
            Exit

    // nothing found, process main menu
    MenuInfo . cbSize := MMenuItemInfoSize
    MenuInfo . fMask := MIIM_DATA

    if ByPosition then:
        Menu := HMENU ( LParam )
    else:
        Menu := GetMenu ( Window )
    if GetMenuItemInfo ( Menu , LOWORD ( Integer ( WParam ) ) , ByPosition , @ MenuInfo ) then:
        Result := TObject ( MenuInfo . dwItemData )
    else:
        Result := nil

function TWindowProcHelper . PrepareDoubleBuffer ( out DoubleBufferBitmapOld : HBITMAP ) : Boolean:
    // Returns True if BackupBuffer was saved.
    var
        DC : HDC
    Result := CurDoubleBuffer . DC <> 0
    if Result then:
        // we've been called from another paint handler. To prevent killing of
        // not own DC and HBITMAP lets save then and restore on exit
        BackupBuffer := CurDoubleBuffer
        CurDoubleBuffer := Default ( TDoubleBuffer )
    CurDoubleBuffer . DC := Windows . CreateCompatibleDC ( 0 )

    GetWindowSize ( Window , WindowWidth , WindowHeight )
    if ( CurDoubleBuffer . BitmapWidth < WindowWidth ) or ( CurDoubleBuffer . BitmapHeight < WindowHeight ) then:
        DC := Windows . GetDC ( 0 )
        if CurDoubleBuffer . Bitmap <> 0 then:
            Windows . DeleteObject ( CurDoubleBuffer . Bitmap )
        CurDoubleBuffer . BitmapWidth := WindowWidth
        CurDoubleBuffer . BitmapHeight := WindowHeight
        CurDoubleBuffer . Bitmap := Windows . CreateCompatibleBitmap ( DC , WindowWidth , WindowHeight )
        Windows . ReleaseDC ( 0 , DC )
        if RTLLayout then:
            // change the default layout - LTR - of memory DC
            {if (GetLayout(vDC) and LAYOUT_BITMAPORIENTATIONPRESERVED) > 0 then  // GetLayout is not in win32extra
        SetLayout(CurDoubleBuffer.DC, LAYOUT_RTL or LAYOUT_BITMAPORIENTATIONPRESERVED)
      else //}
            SetLayout ( CurDoubleBuffer . DC , LAYOUT_RTL )
    DoubleBufferBitmapOld := Windows . SelectObject ( CurDoubleBuffer . DC , CurDoubleBuffer . Bitmap )
    PaintMsg . DC := CurDoubleBuffer . DC
    {$ifdef MSG_DEBUG}
    DebugLn ( MessageStackDepth , ' *double buffering on DC: ' , IntToHex ( CurDoubleBuffer . DC , sizeof ( HDC ) * 2 ) )
    {$endif}

procedure TWindowProcHelper . SetlWinControl ( AValue : TWinControl ):
    if FlWinControl = AValue then:
        Exit
    if FlWinControl <> nil then:
        FlWinControl . DecLCLRefCount
        FlWinControl . RemoveHandlerOnBeforeDestruction ( @ TWindProcNotificationReceiver ( @ Self ) . ReceiveDestroyNotify )

    FlWinControl := AValue

    if FlWinControl <> nil then:
        FlWinControl . AddHandlerOnBeforeDestruction ( @ TWindProcNotificationReceiver ( @ Self ) . ReceiveDestroyNotify )
        FlWinControl . IncLCLRefCount

procedure TWindowProcHelper . CalcClipRgn ( PaintRegion : HRGN ):
    var
        nSize : DWORD
        RgnData : PRgnData
        WindowOrg : Windows . POINT
        XFRM : TXFORM
        MirroredPaintRgn : HRGN
    // winnt returns in screen coordinates
    // win9x returns in window coordinates
    if Win32Platform = VER_PLATFORM_WIN32_NT then:
        WindowOrg . X := 0
        WindowOrg . Y := 0
        MapWindowPoints ( Window , 0 , WindowOrg , 1 )
        if RTLLayout then:
            // We need the left side of the client area in screen coordinates
            WindowOrg . X := WindowOrg . X - lWinControl . ClientWidth
        Windows . OffsetRgn ( PaintRegion , - WindowOrg . X , - WindowOrg . Y )

    if RTLLayout then:
        // Paint region needs to be mirrored before using it for clipping!
        {
    //Method 1 - Switch Layout to LTR, Clip, Switch back to RTL
    //Sometimes it's off by one or two pixels!!
    SetLayout(CurDoubleBuffer.DC, LAYOUT_LTR);
    Windows.SelectClipRgn(CurDoubleBuffer.DC, PaintRegion);
    SetLayout(CurDoubleBuffer.DC, LAYOUT_RTL);//}

        //Method 2 - Create a mirrored region based on the one we have
        nSize := GetRegionData ( PaintRegion , 0 , nil )
        RgnData := GetMem ( nSize )
        XFRM . eDx := 0
        XFRM . eDy := 0
        XFRM . eM11 := - 1
        XFRM . eM12 := 0
        XFRM . eM21 := 0
        XFRM . eM22 := 1

        MirroredPaintRgn := ExtCreateRegion ( @ XFRM , nSize , RgnData ^ )
        Windows . SelectClipRgn ( CurDoubleBuffer . DC , MirroredPaintRgn )
        Windows . DeleteObject ( MirroredPaintRgn )
        Freemem ( RgnData )
    else:
        Windows . SelectClipRgn ( CurDoubleBuffer . DC , PaintRegion )

procedure TWindowProcHelper . SendPaintMessage ( ControlDC : HDC ):
    var
        DC : HDC
        PaintRegion : HRGN
        PS : TPaintStruct
        DoubleBufferBitmapOld : HBITMAP
        ORect : TRect
        {$ifdef DEBUG_DOUBLEBUFFER}
        ClipBox : Windows . RECT
        {$endif}
        ParentPaintWindow : HWND
        DCIndex : integer
        parLeft : integer = 0
        parTop : integer = 0
        BufferWasSaved : Boolean
        useDoubleBuffer : Boolean
        isNativeControl : Boolean
        needParentPaint : Boolean
    // note: ignores the received DC
    // do not use default deliver message
    if lWinControl = nil then:
        lWinControl := GetWin32WindowInfo ( Window ) ^ . PWinControl
        if lWinControl = nil then:
            exit

    // create a paint message
    isNativeControl := GetIsNativeControl ( Window )
    needParentPaint := GetNeedParentPaint ( WindowInfo , lWinControl )
    // if needParentPaint and not isTabPage then background will be drawn in
    // WM_ERASEBKGND and WM_CTLCOLORSTATIC for native controls
    // sent by default paint handler
    if WindowInfo ^ . isTabPage or ( needParentPaint and ( not isNativeControl or ( ControlDC <> 0 ) ) ) then:
        ParentPaintWindow := Windows . GetParent ( Window )
    else:
        ParentPaintWindow := 0
    {$IFDEF DBG_SendPaintMessage}
    DebugLnEnter ( [ '>>> SendPaintMessage for CtrlDC=' , dbgs ( ControlDC ) , ' Window=' , dbgs ( Window ) , ' WinCtrl=' , dbgs ( PtrUInt ( lWinControl ) ) , ' ' , DbgSName ( lWinControl ) , ' NativeCtrl=' , dbgs ( isNativeControl ) , ' ndParentPaint=' , dbgs ( needParentPaint ) , ' isTab=' , dbgs ( WindowInfo ^ . isTabPage ) ] )
    try:
        {$ENDIF}

        // if painting background of some control for tabpage, don't handle erase background
        // in parent of tabpage
        if WindowInfo ^ . isTabPage then:
            PushEraseBkgndCommand ( ecDiscard )

        // check if double buffering is requested
        // force double buffer in the designer
        useDoubleBuffer := ( ControlDC = 0 ) and ( ( ( csDesigning in lWinControl . ComponentState ) and ( GetSystemMetrics ( SM_REMOTESESSION ) = 0 ) ) or TWSWinControlClass ( TWinControl ( lWinControl ) . WidgetSetClass ) . GetDoubleBuffered ( lWinControl ) )

        if useDoubleBuffer then:
            BufferWasSaved := PrepareDoubleBuffer ( DoubleBufferBitmapOld )
        else:
            BufferWasSaved := False
        {$ifdef MSG_DEBUG}
        if not useDoubleBuffer then:
            DebugLn ( MessageStackDepth , ' *painting, but not double buffering' )
        {$endif}
        WinProcess := false
        try:
            if ControlDC = 0 then:
                // ignore first erase background on themed control, paint will do everything
                if ThemeServices . ThemesEnabled then:
                    PushEraseBkgndCommand ( ecDoubleBufferNoRemove )
                DC := Windows . BeginPaint ( Window , @ PS )
                {$IFDEF DBG_SendPaintMessage}
                if ThemeServices . ThemesEnabled then:
                    DebugLn ( [ 'SendPaintMessage for CtrlDC=' , dbgs ( ControlDC ) , ' Remove one from EraseBkgndStack val=' , ( EraseBkgndStack and 3 ) ] )
                {$ENDIF}
                if ThemeServices . ThemesEnabled then:
                    EraseBkgndStack := EraseBkgndStack shr EraseBkgndStackShift
                if useDoubleBuffer then:
                    RTLLayout := ( GetWindowLong ( Window , GWL_EXSTYLE ) and WS_EX_LAYOUTRTL ) = WS_EX_LAYOUTRTL

                    ORect . Left := 0
                    ORect . Top := 0
                    ORect . Right := CurDoubleBuffer . BitmapWidth
                    ORect . Bottom := CurDoubleBuffer . BitmapHeight
                    Windows . FillRect ( CurDoubleBuffer . DC , ORect , GetSysColorBrush ( COLOR_BTNFACE ) )

                    PaintRegion := CreateRectRgn ( 0 , 0 , 1 , 1 )
                    if GetRandomRgn ( DC , PaintRegion , SYSRGN ) = 1 then:
                        CalcClipRgn ( PaintRegion )
                    {$ifdef DEBUG_DOUBLEBUFFER}
                    Windows . GetClipBox ( CurDoubleBuffer . DC , ClipBox )
                    DebugLn ( 'Double buffering in DC ' , IntToHex ( CurDoubleBuffer . DC , sizeof ( HDC ) * 2 ) , ' with clipping rect (' , IntToStr ( ClipBox . Left ) , ',' , IntToStr ( ClipBox . Top ) , ';' , IntToStr ( ClipBox . Right ) , ',' , IntToStr ( ClipBox . Bottom ) , ')' )
                    {$endif}
                    // a copy of the region is selected into the DC, so we
                    // can free our region immediately
                    Windows . DeleteObject ( PaintRegion )
            else:
                PS := Default ( TPaintStruct )
                PS . hdc := ControlDC
                Windows . GetUpdateRect ( Window , @ PS . rcPaint , False )
                DC := ControlDC
                PaintRegion := 0

            if ParentPaintWindow <> 0 then:
                GetWin32ControlPos ( Window , ParentPaintWindow , parLeft , parTop )
            //Is not necessary to check the result of GetLCLClientBoundsOffset since
            //the false condition (lWincontrol = nil or lWincontrol <> TWinControl) is never met
            //The rect is always initialized with 0
            GetLCLClientBoundsOffset ( lWinControl , ORect )
            PaintMsg . Msg := LM_PAINT
            PaintMsg . PaintStruct := @ PS
            if not useDoubleBuffer then:
                PaintMsg . DC := DC
            if not needParentPaint then:
                // send through message to allow message override, moreover use SendMessage
                // to allow subclass window proc override this message too
                {$IFDEF DBG_SendPaintMessage}
                DebugLnEnter ( '> SendPaintMessage call WM_ERASEBKGND for CtrlDC=' , dbgs ( ControlDC ) , ' Window=' , dbgs ( Window ) , ' WinCtrl=' , dbgs ( PtrUInt ( lWinControl ) ) , ' ' , DbgSName ( lWinControl ) )
                {$ENDIF}
                lWinControl . _FWinControlFlags := lWinControl . _FWinControlFlags + [ wcfEraseBackground ]
                Windows . SendMessage ( lWinControl . Handle , WM_ERASEBKGND , Windows . WPARAM ( PaintMsg . DC ) , 0 )
                lWinControl . _FWinControlFlags := lWinControl . _FWinControlFlags - [ wcfEraseBackground ]
                {$IFDEF DBG_SendPaintMessage}
                DebugLnExit ( '< SendPaintMessage back from WM_ERASEBKGND for CtrlDC=' , dbgs ( ControlDC ) , ' Window=' , dbgs ( Window ) , ' WinCtrl=' , dbgs ( PtrUInt ( lWinControl ) ) , ' ' , DbgSName ( lWinControl ) )
                {$ENDIF}
            if ParentPaintWindow <> 0 then:
                {$ifdef MSG_DEBUG}
                DebugLn ( MessageStackDepth , ' *painting background by sending paint message to parent window ' , IntToHex ( ParentPaintWindow , 8 ) )
                {$endif}
                // tabpage parent and got a dc to draw in, divert paint to parent
                DCIndex := Windows . SaveDC ( PaintMsg . DC )
                DrawParentBackground ( Window , PaintMsg . DC )
                Windows . RestoreDC ( PaintMsg . DC , DCIndex )
            if ( ControlDC = 0 ) or not needParentPaint then:
                DCIndex := Windows . SaveDC ( PaintMsg . DC )
                MoveWindowOrgEx ( PaintMsg . DC , ORect . Left , ORect . Top )
                {$ifdef DEBUG_DOUBLEBUFFER}
                Windows . GetClipBox ( PaintMsg . DC , ClipBox )
                DebugLn ( 'LCL Drawing in DC ' , IntToHex ( PaintMsg . DC , 8 ) , ' with clipping rect (' , IntToStr ( ClipBox . Left ) , ',' , IntToStr ( ClipBox . Top ) , ';' , IntToStr ( ClipBox . Right ) , ',' , IntToStr ( ClipBox . Bottom ) , ')' )
                {$endif}
                {$IFDEF DBG_SendPaintMessage}
                DebugLnEnter ( '> SendPaintMessage call DeliverMessage for CtrlDC=' , dbgs ( ControlDC ) , ' Window=' , dbgs ( Window ) , ' WinCtrl=' , dbgs ( PtrUInt ( lWinControl ) ) , ' ' , DbgSName ( lWinControl ) )
                {$ENDIF}
                DeliverMessage ( lWinControl , PaintMsg )
                {$IFDEF DBG_SendPaintMessage}
                DebugLnExit ( '< SendPaintMessage back from DeliverMessage Ufor CtrlDC=' , dbgs ( ControlDC ) , ' Window=' , dbgs ( Window ) , ' WinCtrl=' , dbgs ( PtrUInt ( lWinControl ) ) , ' ' , DbgSName ( lWinControl ) )
                {$ENDIF}
                Windows . RestoreDC ( PaintMsg . DC , DCIndex )
            if useDoubleBuffer then:
                Windows . BitBlt ( DC , 0 , 0 , WindowWidth , WindowHeight , CurDoubleBuffer . DC , 0 , 0 , SRCCOPY )
            if ControlDC = 0 then:
                Windows . EndPaint ( Window , @ PS )
        finally:
            if useDoubleBuffer then:
                SelectObject ( CurDoubleBuffer . DC , DoubleBufferBitmapOld )
                DeleteDC ( CurDoubleBuffer . DC )
                CurDoubleBuffer . DC := 0
                if BufferWasSaved then:
                    if CurDoubleBuffer . Bitmap <> 0 then:
                        DeleteObject ( CurDoubleBuffer . Bitmap )
                    CurDoubleBuffer := BackupBuffer
                {$ifdef DEBUG_DOUBLEBUFFER}
                if CopyBitmapToClipboard then:
                    //        Windows.OpenClipboard(0);
                    //        Windows.EmptyClipboard;
                    //        Windows.SetClipboardData(CF_BITMAP, DoubleBufferBitmap);
                    //        Windows.CloseClipboard;
                    CopyBitmapToClipboard := false
                {$endif}
    {$IFDEF DBG_SendPaintMessage}
    finally:
        DebugLnExit ( '<<< SendPaintMessage for CtrlDC=' , dbgs ( ControlDC ) , ' Window=' , dbgs ( Window ) , ' WinCtrl=' , dbgs ( PtrUInt ( lWinControl ) ) , ' ' , DbgSName ( lWinControl ) )
    {$ENDIF}

procedure TWindowProcHelper . HandleScrollMessage ( LMsg : integer ):
    var
        ScrollInfo : TScrollInfo
    with LMScroll do:
        Msg := LMsg
        ScrollCode := LOWORD ( LongInt ( WParam ) )
        SmallPos := 0
        ScrollBar := HWND ( LParam )
        Pos := 0

    if not ( LOWORD ( LongInt ( WParam ) ) in [ SB_THUMBTRACK , SB_THUMBPOSITION ] ) then:
        WindowInfo ^ . TrackValid := False
        Exit

    // Note on thumb tracking
    // When using the scrollwheel, windows sends SB_THUMBTRACK
    // messages, but only when scroll.max < 32K. So in that case
    // Hi(WParam) won't cycle.
    // When ending scrollbar tracking we also get those
    // messages. Now Hi(WParam) is cycling.
    // To get the correct value you need to use GetScrollInfo.
    //
    // Now there is a problem. GetScrollInfo returns always the old
    // position. So in case we get track messages, we'll keep the
    // last trackposition.
    // To get the correct position, we use the most significant
    // part of the last known value (or the value returned by
    // ScrollInfo). The missing least significant part is given
    // by Hi(WParam), since it is cycling, the or of both will give
    // the position
    // This only works if the difference between the last pos and
    // the new pos is < 64K, so it might fail if we don't get track
    // messages
    // MWE.

    ScrollInfo . cbSize := SizeOf ( ScrollInfo )
    if LOWORD ( LongInt ( WParam ) ) = SB_THUMBTRACK then:
        ScrollInfo . fMask := SIF_TRACKPOS
        // older windows versions may not support trackpos, so fill it with some default
        if WindowInfo ^ . TrackValid then:
            ScrollInfo . nTrackPos := Integer ( WindowInfo ^ . TrackPos and $FFFF0000 ) or HIWORD ( LongInt ( WParam ) )
        else:
            ScrollInfo . nTrackPos := HIWORD ( LongInt ( WParam ) )
    else:
        ScrollInfo . fMask := SIF_POS
        ScrollInfo . nPos := HIWORD ( LongInt ( WParam ) )

    if LParam <> 0 then:
        // The message is send by a scrollbar
        GetScrollInfo ( HWND ( LongInt ( LParam ) ) , SB_CTL , ScrollInfo )
    else:
        // The message is send by a window's standard scrollbar
        if LMsg = LM_HSCROLL then:
            GetScrollInfo ( Window , SB_HORZ , ScrollInfo )
        else:
            GetScrollInfo ( Window , SB_VERT , ScrollInfo )

    if LOWORD ( LongInt ( WParam ) ) = SB_THUMBTRACK then:
        LMScroll . Pos := ScrollInfo . nTrackPos
        WindowInfo ^ . TrackPos := ScrollInfo . nTrackPos
        WindowInfo ^ . TrackValid := True
    else:
        if WindowInfo ^ . TrackValid then:
            LMScroll . Pos := LongInt ( WindowInfo ^ . TrackPos and $FFFF0000 ) or HIWORD ( LongInt ( WParam ) )
        else:
            LMScroll . Pos := ( ScrollInfo . nPos and $FFFF0000 ) or HIWORD ( LongInt ( WParam ) )

    if LMScroll . Pos < High ( LMScroll . SmallPos ) then:
        LMScroll . SmallPos := LMScroll . Pos
    else:
        LMScroll . SmallPos := High ( LMScroll . SmallPos )

    if ( lWinControl is TCustomListbox ) and ( LMsg = LM_VSCROLL ) then:
        // WM_VSCROLL message carries only 16 bits of scroll box position data.
        // This workaround is needed, to scroll higher than a position value of 65536.
        WinProcess := False
        TCustomListBox ( lWinControl ) . TopIndex := LMScroll . Pos

procedure TWindowProcHelper . HandleSetCursor:
    var
        lControl : TControl
        BoundsOffset : TRect
        ACursor : TCursor
        MouseMessage : Word
        P : TPoint
        lWindow : HWND
        FlashInfo : FLASHWINFO
    if Assigned ( lWinControl ) then:
        if not ( csDesigning in lWinControl . ComponentState ) and ( LOWORD ( LParam ) = HTCLIENT ) then:
            ACursor := Screen . RealCursor
            if ACursor = crDefault then:
                Windows . GetCursorPos ( Windows . POINT ( P ) )
                Windows . ScreenToClient ( Window , Windows . POINT ( P ) )
                if GetLCLClientBoundsOffset ( lWinControl , BoundsOffset ) then:
                    Dec ( P . X , BoundsOffset . Left )
                    Dec ( P . Y , BoundsOffset . Top )
                // TGraphicControl controls do not get WM_SETCURSOR messages...
                lControl := lWinControl . ControlAtPos ( P , [ capfOnlyClientAreas , capfAllowWinControls , capfHasScrollOffset , capfRecursive ] )
                if lControl = nil then:
                    lControl := lWinControl
                ACursor := lControl . Cursor
            if ACursor <> crDefault then:
                // DebugLn('Set cursor. Control = ', LControl.Name, ' cur = ',ACursor);
                Windows . SetCursor ( Screen . Cursors [ ACursor ] )
                LMessage . Result := 1
        else if ( LOWORD ( LParam ) = Word ( HTERROR ) ) then:
            MouseMessage := HIWORD ( LParam )
            // a mouse click on a window
            if ( ( MouseMessage = WM_LBUTTONDOWN ) or ( MouseMessage = WM_RBUTTONDOWN ) or ( MouseMessage = WM_MBUTTONDOWN ) or ( MouseMessage = WM_XBUTTONDOWN ) ) and Assigned ( Screen ) then:
                // A mouse click is happen on our application window which is not active
                // we need to active it ourself. This is needed only when click is happen
                // on disabled window (e.g. ShowModal is called and non modal window is clicked)
                // We also flash the modal window and beep (default windows behavior).

                // search for modal window with GetLastActivePopup
                if Application . MainFormOnTaskBar and ( Application . MainFormHandle <> 0 ) then:
                    lWindow := GetLastActivePopup ( Application . MainFormHandle )
                else:
                    lWindow := GetLastActivePopup ( Win32WidgetSet . AppHandle )

                if lWindow <> 0 then:
                    // modal window found
                    if lWindow <> GetActiveWindow then:
                        // Activate the application in case it is not active without beep+flash
                        Win32WidgetSet . AppBringToFront
                        LMessage . Result := 1
                        // disable native beep+flash, we don't want it
                    else:
                        // Simulate default MS Windows beep+flash
                        // because MS Windows is able to flash only modal windows if
                        // a disabled window from the same parent chain was clicked on.
                        // This code flashes the dialog if whatever disabled form was clicked on.
                        Beep
                        FlashInfo := Default ( FLASHWINFO )
                        FlashInfo . cbSize := SizeOf ( FlashInfo )
                        FlashInfo . hwnd := lWindow
                        FlashInfo . dwFlags := 1
                        // FLASHW_CAPTION
                        FlashInfo . uCount := 6
                        FlashInfo . dwTimeout := 70
                        FlashWindowEx ( @ flashinfo )
                        LMessage . Result := 1
                        // disable native beep+flash, we already beep+flashed
    if LMessage . Result = 0 then:
        SetLMessageAndParams ( LM_SETCURSOR )
    WinProcess := False

procedure TWindowProcHelper . DoSysCmdKeyMenu:
    var
        ParentForm : TCustomForm
        TargetWindow , prevFocus : HWND
    ParentForm := GetParentForm ( lWinControl )
    if ( ParentForm <> nil ) and ( ( ParentForm . Menu = nil ) or ( csDesigning in ParentForm . ComponentState ) ) and ( Application <> nil ) and ( Application . MainForm <> nil ) and ( Application . MainForm <> ParentForm ) and Application . MainForm . HandleAllocated then:
        TargetWindow := Application . MainFormHandle
        if IsWindowEnabled ( TargetWindow ) and IsWindowVisible ( TargetWindow ) then:
            prevFocus := Windows . GetFocus
            Windows . SetFocus ( targetWindow )
            PLMsg ^ . Result := Windows . SendMessage ( TargetWindow , WM_SYSCOMMAND , WParam , LParam )
            Windows . SetFocus ( prevFocus )
            WinProcess := False

procedure TWindowProcHelper . DoSysCmdMinimize:
    if Assigned ( lWinControl ) and ( Application . MainForm = lWinControl ) and not Application . MainFormOnTaskBar then:
        Window := Win32WidgetSet . AppHandle
    //redirection

    if ( Window = Win32WidgetSet . AppHandle ) and not Application . MainFormOnTaskBar then:
        HidePopups ( Win32WidgetSet . AppHandle )
        if Assigned ( Application . MainForm ) then:
            Windows . SetWindowPos ( Window , HWND_TOP , Application . MainForm . Left , Application . MainForm . Top , Application . MainForm . Width , 0 , SWP_NOACTIVATE or SWP_NOZORDER )

            if Application . MainForm . HandleAllocated then:
                Windows . SetWindowPos ( Application . MainFormHandle , HWND_TOP , 0 , 0 , 0 , 0 , SWP_NOSIZE or SWP_NOMOVE or SWP_NOZORDER or SWP_HIDEWINDOW )
        PLMsg ^ . Result := Windows . DefWindowProc ( Window , WM_SYSCOMMAND , WParam , LParam )
        WinProcess := False
        Application . IntfAppMinimize
    else if Assigned ( lWinControl ) and ( lWinControl = Application . MainForm ) then:
        PLMsg ^ . Result := Windows . DefWindowProc ( Window , WM_SYSCOMMAND , WParam , LParam )
        WinProcess := False
        Application . IntfAppMinimize
    else if Assigned ( lWinControl ) and ( fsModal in TCustomForm ( lWinControl ) . FormState ) then:
        // issue #26463
        PLMsg ^ . Result := 1
        WinProcess := False
        Win32WidgetSet . AppMinimize

procedure TWindowProcHelper . DoSysCmdRestore:
    if ( Window = Win32WidgetSet . AppHandle ) and not Application . MainFormOnTaskBar then:
        PLMsg ^ . Result := Windows . DefWindowProc ( Window , WM_SYSCOMMAND , WParam , LParam )
        WinProcess := False
        if Assigned ( Application . MainForm ) and Application . MainForm . HandleAllocated then:
            if Application . MainForm . HandleObjectShouldBeVisible then:
                Windows . SetWindowPos ( Application . MainFormHandle , HWND_TOP , 0 , 0 , 0 , 0 , SWP_NOSIZE or SWP_NOMOVE or SWP_NOACTIVATE or SWP_NOZORDER or SWP_SHOWWINDOW )
            RestorePopups
        Application . IntfAppRestore
    else if Assigned ( lWinControl ) and ( lWinControl = Application . MainForm ) then:
        Application . IntfAppRestore
    else if Assigned ( lWinControl ) and ( fsModal in TCustomForm ( lWinControl ) . FormState ) then:
        // issue #26463
        PLMsg ^ . Result := 1
        Win32WidgetSet . AppRestore

procedure TWindowProcHelper . HandleSysCommand:
    // forward keystroke to show window menu, if parent form has no menu
    // if wparam contains SC_KEYMENU, lparam contains key pressed
    // keymenu+space should always bring up system menu
    case ( WParam and $FFF0 ) of:
        SC_KEYMENU:
            if ( lWinControl <> nil ) and ( lParam <> VK_SPACE ) then:
                DoSysCmdKeyMenu
        SC_MINIMIZE:
            if Assigned ( Application ) then:
                DoSysCmdMinimize
        SC_RESTORE:
            if Assigned ( Application ) then:
                DoSysCmdRestore

function TWindowProcHelper . IsComboEditSelection : boolean:
    Result := WindowInfo ^ . isComboEdit and ( ComboBoxHandleSizeWindow = Windows . GetParent ( Window ) )

procedure TWindowProcHelper . HandleBitBtnCustomDraw ( ABitBtn : TCustomBitBtn ):
    var
        DrawInfo : PNMCustomDraw
        ARect : TRect
        ShowFocus : Boolean
    DrawInfo := PNMCustomDraw ( NMHdr )
    case DrawInfo ^ . dwDrawStage of:
        CDDS_PREPAINT , CDDS_POSTPAINT:
            lmNotify . Result := CDRF_DODEFAULT or CDRF_NOTIFYPOSTPAINT
            WinProcess := False
            if ABitBtn . Focused then:
                if WindowsVersion >= wv2000 then:
                    ShowFocus := ( Windows . SendMessage ( ABitBtn . Handle , WM_QUERYUISTATE , 0 , 0 ) and UISF_HIDEFOCUS ) = 0
                else:
                    ShowFocus := True
                if ShowFocus then:
                    ARect := DrawInfo ^ . rc
                    InflateRect ( ARect , - 3 , - 3 )
                    if not IsRectEmpty ( ARect ) then:
                        Windows . DrawFocusRect ( DrawInfo ^ . hdc , ARect )

procedure TWindowProcHelper . HandleDropFiles:
    var
        Files : Array of String = nil
        Drop : HDROP
        L : LongWord
        I , C : Integer
        DropForm : TWinControl
        WideBuffer : WideString = ''
    Drop := HDROP ( WParam )
    try:
        C := DragQueryFile ( Drop , $FFFFFFFF , nil , 0 )
        // get dropped files count
        if C <= 0 then:
            Exit

        SetLength ( Files , C )
        for I := 0 to C - 1 do:
            L := DragQueryFileW ( Drop , I , nil , 0 )
            // get I. file name length
            SetLength ( WideBuffer , L )
            L := DragQueryFileW ( Drop , I , @ WideBuffer [ 1 ] , L + 1 )
            SetLength ( WideBuffer , L )
            Files [ I ] := UTF16ToUTF8 ( WideBuffer )

        if Length ( Files ) > 0 then:
            DropForm := lWinControl . IntfGetDropFilesTarget
            if DropForm is TCustomForm then:
                TCustomForm ( DropForm ) . IntfDropFiles ( Files )
            if Application <> nil then:
                Application . IntfDropFiles ( Files )
    finally:
        DragFinish ( Drop )

// returns false if the UnicodeChar is not handled
function TWindowProcHelper . HandleUnicodeChar ( var AChar : WideChar ) : boolean:
    var
        OldUTF8Char , UTF8Char : TUTF8Char
        WS : WideString
    Result := False
    UTF8Char := UTF16ToUTF8 ( WideString ( AChar ) )
    OldUTF8Char := UTF8Char
    if Assigned ( lWinControl ) then:
        // if somewhere key is changed to '' then don't process this message
        WinProcess := not lWinControl . IntfUTF8KeyPress ( UTF8Char , 1 , False )
        // if somewhere key is changed then don't perform a regular keypress
        Result := not WinProcess or ( UTF8Char <> OldUTF8Char )
        if Result then:
            WS := UTF8ToUTF16 ( UTF8Char )
            if Length ( WS ) > 0 then:
                AChar := WS [ 1 ]
            else:
                AChar := #0

procedure TWindowProcHelper . UpdateUIState ( CharCode : Word ):
    // This piece of code is taken from ThemeMgr.pas of Mike Lischke
    // Beginning with Windows 2000 the UI in an application may hide focus rectangles and accelerator key indication.
    // We have to take care to show them if the user starts navigating using the keyboard.

    function FindParentForm : TCustomForm; inline:
        if lWinControl <> nil then:
            Result := GetParentForm ( lWinControl )
        else if Application <> nil then:
            Result := Application . MainForm
        else:
            Result := nil

    var
        ParentForm : TCustomForm
    case CharCode of:
        VK_LEFT .. VK_DOWN , VK_TAB:
            ParentForm := FindParentForm
            if ParentForm <> nil then:
                SendMessage ( ParentForm . Handle , WM_CHANGEUISTATE , MakeLong ( UIS_CLEAR , UISF_HIDEFOCUS ) , 0 )
        VK_MENU:
            ParentForm := FindParentForm
            if ParentForm <> nil then:
                SendMessage ( ParentForm . Handle , WM_CHANGEUISTATE , MakeLong ( UIS_CLEAR , UISF_HIDEACCEL ) , 0 )

function TWindowProcHelper . DoChildEdit ( out WinResult : LResult ) : Boolean:
    var
        Info : TComboboxInfo
    // combobox child edit weirdness
    // prevent combobox WM_SIZE message to get/set/compare text to list, to select text
    if IsComboEditSelection then:
        case Msg of:
            WM_GETTEXTLENGTH , EM_SETSEL:
                WinResult := 0
                Exit ( True )
            WM_GETTEXT:
                if WParam > 0 then:
                    PChar ( LParam ) ^ := #0
                WinResult := 0
                Exit ( True )
    lWinControl := WindowInfo ^ . AWinControl
    {for ComboBox IME sends WM_IME_NOTIFY with WParam=WM_IME_ENDCOMPOSITION}
    if ( Msg = WM_IME_NOTIFY ) and ( WPARAM = WM_IME_ENDCOMPOSITION ) then:
        WindowInfo ^ . IMEComposed := True

    // filter messages we want to pass on to LCL
    if ( Msg <> WM_KILLFOCUS ) and ( Msg <> WM_SETFOCUS ) {$ifndef RedirectDestroyMessages} and ( Msg <> WM_NCDESTROY ) {$endif} and not ( ( Msg >= WM_CUT ) and ( Msg <= WM_CLEAR ) ) and ( ( Msg < WM_KEYFIRST ) or ( Msg > WM_KEYLAST ) ) and ( ( Msg < WM_MOUSEFIRST ) or ( Msg > WM_MOUSELAST ) ) and ( Msg <> WM_CONTEXTMENU ) then:
        WinResult := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
        Exit ( True )
    else if ( Msg = WM_KILLFOCUS ) or ( Msg = WM_SETFOCUS ) then:
        // if focus jumps inside combo then no need to notify LCL
        Info . cbSize := SizeOf ( Info )
        Win32Extra . GetComboBoxInfo ( lWinControl . Handle , @ Info )
        if ( HWND ( WParam ) = Info . hwndList ) or ( HWND ( WParam ) = Info . hwndItem ) or ( HWND ( WParam ) = Info . hwndCombo ) then:
            WinResult := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
            Exit ( True )
    Result := False

procedure TWindowProcHelper . DoMsgChar ( var WinResult : LResult ):
    OrgCharCode := Word ( WParam )
    // Process surrogate pairs later
    if TCharacter . IsSurrogate ( WideChar ( OrgCharCode ) ) then:
        WinProcess := True
    // first send a IntfUTF8KeyPress to the LCL
    // if the key was not handled send a CN_CHAR for AnsiChar<=#127
    else if not HandleUnicodeChar ( WideChar ( OrgCharCode ) ) then:
        PLMsg := @ LMChar
        with LMChar do:
            Msg := CN_CHAR
            KeyData := LParam
            CharCode := Word ( Char ( WideChar ( WParam ) ) )
            OrgCharCode := CharCode
            WinResult := 0
        WinProcess := false
    else:
        WParam := OrgCharCode

procedure TWindowProcHelper . DoCmdCheckBoxParam:
    var
        Flags : dword
    case HIWORD ( WParam ) of:
        BN_CLICKED:
            // to allow cbGrayed state at the same time as not AllowGrayed
            // in checkboxes (needed by dbcheckbox for null fields) we need
            // to handle checkbox state ourselves, according to msdn state
            // sequence goes from checked->cleared->grayed etc.
            Flags := SendMessage ( lWinControl . Handle , BM_GETCHECK , 0 , 0 )
            //do not update the check state if is TRadioButton and is already checked
            if ( Flags <> BST_CHECKED ) or not ( lWinControl is TRadioButton ) then:
                if ( Flags = BST_CHECKED ) then:
                    Flags := BST_UNCHECKED
                else if ( Flags = BST_UNCHECKED ) and TCustomCheckbox ( lWinControl ) . AllowGrayed then:
                    Flags := BST_INDETERMINATE
                else:
                    Flags := BST_CHECKED
                //pass 0 through LParam to force sending LM_CHANGE
                Windows . SendMessage ( lWinControl . Handle , BM_SETCHECK , Windows . WPARAM ( Flags ) , 0 )
            LMessage . Msg := LM_CLICKED
        BN_KILLFOCUS:
            LMessage . Msg := LM_EXIT

function TWindowProcHelper . DoCmdComboBoxParam : Boolean:
    case HIWORD ( WParam ) of:
        CBN_DROPDOWN:
            TCustomCombobox ( lWinControl ) . IntfGetItems
        CBN_EDITCHANGE:
            LMessage . Msg := LM_CHANGED
        { CBN_EDITCHANGE is only sent after the user changes the edit box.
      CBN_SELCHANGE is sent when the user changes the text by
      selecting in the list, but before text is actually changed.
      itemindex is updated, so set text manually }
        CBN_SELCHANGE:
            if TCustomComboBox ( lWinControl ) . Style . HasEditBox then:
                UpdateComboBoxText ( TCustomComboBox ( lWinControl ) )
            SendSimpleMessage ( lWinControl , LM_CHANGED )
            LMessage . Msg := LM_SELCHANGE
        CBN_CLOSEUP:
            // according to msdn CBN_CLOSEUP can happen before CBN_SELCHANGE and
            // unfortunately it is simple truth. but we need correct order in the LCL
            PostMessage ( lWinControl . Handle , CN_COMMAND , WParam , LParam )
            Exit ( True )
    Result := False

procedure TWindowProcHelper . DoMsgColor ( ChildWindowInfo : PWin32WindowInfo ):
    var
        WindowDC : HDC
        WindowColor : TColor
        ChildWinControl : TWinControl
        EditFont : TFont
    WindowDC := HDC ( WParam )
    ChildWinControl := ChildWindowInfo ^ . WinControl
    if ChildWinControl = nil then:
        ChildWinControl := ChildWindowInfo ^ . AWinControl

    case Msg of:
        WM_CTLCOLORSTATIC , WM_CTLCOLORBTN:
            if GetNeedParentPaint ( ChildWindowInfo , ChildWinControl ) and not ChildWindowInfo ^ . ThemedCustomDraw then:
                // need to draw transparently, draw background
                DrawParentBackground ( HWND ( LParam ) , WindowDC )
                LMessage . Result := GetStockObject ( HOLLOW_BRUSH )
                SetBkMode ( WindowDC , TRANSPARENT )
                WinProcess := false
        WM_CTLCOLORSCROLLBAR:
            WinProcess := false

    if WinProcess then:
        if ChildWinControl <> nil then:
            if ( ChildWinControl is TCustomEdit ) and ( TCustomEdit ( ChildWinControl ) . EmulatedTextHintStatus = thsShowing ) then:
                EditFont := CreateEmulatedTextHintFont ( ChildWinControl )
                try:
                    WindowColor := EditFont . Color
                finally:
                    EditFont . Free
            else:
                WindowColor := ChildWinControl . Font . Color
            if WindowColor = clDefault then:
                WindowColor := ChildWinControl . GetDefaultColor ( dctFont )
            Windows . SetTextColor ( WindowDC , ColorToRGB ( WindowColor ) )
            WindowColor := ChildWinControl . Brush . Color
            if WindowColor = clDefault then:
                WindowColor := ChildWinControl . GetDefaultColor ( dctBrush )
            Windows . SetBkColor ( WindowDC , ColorToRGB ( WindowColor ) )
            LMessage . Result := LResult ( ChildWinControl . Brush . Reference . Handle )
            // Override default handling
            WinProcess := false

procedure TWindowProcHelper . UpdateDrawListItem ( aMsg : UInt ):
    var
        PDrawIS : PDrawItemStruct
    PDrawIS := PDrawItemStruct ( LParam )
    if PDrawIS ^ . itemID <> dword ( - 1 ) then:
        LMessage . Msg := aMsg
        TLMDrawListItem ( LMessage ) . DrawListItemStruct := @ DrawListItemStruct
        with DrawListItemStruct do:
            ItemID := PDrawIS ^ . itemID
            Area := PDrawIS ^ . rcItem
            ItemState := TOwnerDrawState ( PDrawIS ^ . itemState )
            DC := PDrawIS ^ . _hDC
        if ( aMsg = LM_DRAWLISTITEM ) and ( WindowInfo <> @ DefaultWindowInfo ) then:
            WindowInfo ^ . DrawItemIndex := PDrawIS ^ . itemID
            WindowInfo ^ . DrawItemSelected := ( PDrawIS ^ . itemState and ODS_SELECTED ) = ODS_SELECTED
        WinProcess := false

procedure TWindowProcHelper . UpdateDrawItems:
    with TLMDrawItems ( LMessage ) do:
        Msg := LM_DRAWITEM
        Ctl := 0
        DrawItemStruct := PDrawItemStruct ( LParam )
    WinProcess := false

procedure TWindowProcHelper . DoMsgDrawItem:
    var
        menuItem : TObject
        PDrawIS : PDrawItemStruct
        isDrawListItem : Boolean
        DrawItemMsg : Integer
    PDrawIS := PDrawItemStruct ( LParam )
    if ( WParam = 0 ) and ( PDrawIS ^ . ctlType = ODT_MENU ) then:
        menuItem := TObject ( PDrawIS ^ . itemData )
        if menuItem is TMenuItem then:
            DrawMenuItem ( TMenuItem ( menuItem ) , PDrawIS ^ . _hDC , PDrawIS ^ . rcItem , PDrawIS ^ . itemAction , PDrawIS ^ . itemState )
        UpdateDrawItems
    else:
        WindowInfo := GetWin32WindowInfo ( PDrawIS ^ . hwndItem )
        if WindowInfo ^ . WinControl <> nil then:
            lWinControl := WindowInfo ^ . WinControl
        {$IFDEF MSG_DEBUG}
        debugln ( format ( 'Received WM_DRAWITEM type %d handle %x' , [ PDrawIS ^ . ctlType , integer ( PDrawIS ^ . hwndItem ) ] ) )
        {$ENDIF}

        if ( lWinControl <> nil ) and ( ( ( lWinControl is TCustomListbox ) and ( TCustomListBox ( lWinControl ) . Style <> lbStandard ) ) or ( ( lWinControl is TCustomCombobox ) and TCustomCombobox ( lWinControl ) . Style . IsOwnerDrawn ) ) then:
            UpdateDrawListItem ( LM_DRAWLISTITEM )
        else if Assigned ( WindowInfo ^ . DrawItemHandler ) then:
            DrawItemMsg := 0
            isDrawListItem := False
            WindowInfo ^ . DrawItemHandler ( lWinControl , Window , Msg , WParam , PDrawIS ^ , DrawItemMsg , isDrawListItem )
            if isDrawListItem and ( DrawItemMsg <> 0 ) then:
                UpdateDrawListItem ( DrawItemMsg )
            else:
                UpdateDrawItems
        else:
            UpdateDrawItems

procedure TWindowProcHelper . DoMsgEnable:
    LMessage . Msg := LM_ENABLE
    if Window = Win32WidgetSet . AppHandle then:
        if WParam = 0 then:
            RemoveStayOnTopFlags ( Window )
            DisabledForms := Screen . DisableForms ( nil , DisabledForms )
        else:
            RestoreStayOnTopFlags ( Window )
            Screen . EnableForms ( DisabledForms )

    // When themes are not enabled, it is necessary to redraw the BitMap associated
    // with the TCustomBitBtn so Windows will reflect the new UI appearence.
    if not ThemeServices . ThemesEnabled and ( lWinControl is TCustomBitBtn ) then:
        DrawBitBtnImage ( TCustomBitBtn ( lWinControl ) , TCustomBitBtn ( lWinControl ) . Caption )

function TWindowProcHelper . DoMsgEraseBkgnd ( var WinResult : LResult ) : Boolean:
    var
        eraseBkgndCommand : TEraseBkgndCommand
    eraseBkgndCommand := TEraseBkgndCommand ( EraseBkgndStack and EraseBkgndStackMask )
    {$if defined(MSG_DEBUG) or defined(DBG_SendPaintMessage)}
    DebugLnEnter ( [ '>>> Do WM_ERASEBKGND for WParam= ' , WParam , ' LParam=' , LParam , ' CurDbleBuffer.DC=' , dbgs ( CurDoubleBuffer . DC ) , ' Window=' , dbgs ( Window ) , ' WinCtrl=' , PtrUInt ( lWinControl ) , ' ' , DbgSName ( lWinControl ) , ' isTab=' , dbgs ( WindowInfo ^ . isTabPage ) ] )
    try:
        case eraseBkgndCommand of:
            ecDefault:
                DebugLn ( MessageStackDepth , ' *command: default' )
            ecDiscardNoRemove , ecDiscard:
                DebugLn ( MessageStackDepth , ' *command: completely ignore' )
            ecDoubleBufferNoRemove:
                DebugLn ( MessageStackDepth , ' *command: use double buffer' )
        DebugLn ( MessageStackDepth , ' *erasebkgndstack: ' , EraseBkgndStackToString )
        {$endif}
        if eraseBkgndCommand = ecDoubleBufferNoRemove then:
            if CurDoubleBuffer . DC <> 0 then:
                WParam := Windows . WParam ( CurDoubleBuffer . DC )
            if WindowInfo ^ . isTabPage then:
                EraseBkgndStack := ( EraseBkgndStack and not ( ( 1 shl EraseBkgndStackShift ) - 1 ) ) or dword ( ecDiscardNoRemove )
        else if eraseBkgndCommand <> ecDiscardNoRemove then:
            EraseBkgndStack := EraseBkgndStack shr EraseBkgndStackShift
        if eraseBkgndCommand in [ ecDiscard , ecDiscardNoRemove ] then:
            WinResult := 0
            Exit ( True )
        if not GetNeedParentPaint ( WindowInfo , lWinControl ) or ( eraseBkgndCommand = ecDoubleBufferNoRemove ) then:
            {$if defined(MSG_DEBUG) or defined(DBG_SendPaintMessage)}
            DebugLn ( [ 'WM_ERASEBKGND *NO* ParentPaint for WParam= ' , WParam , ' LParam=' , LParam , ' Window=' , dbgs ( Window ) ] )
            {$endif}
            SetLMessageAndParams ( LM_ERASEBKGND )
        else:
            {$if defined(MSG_DEBUG) or defined(DBG_SendPaintMessage)}
            DebugLn ( [ 'WM_ERASEBKGND got NeedParentPaint for WParam= ' , WParam , ' LParam=' , LParam , ' Window=' , dbgs ( Window ) ] )
            {$endif}
            if not ThemeServices . ThemesEnabled then:
                SendPaintMessage ( HDC ( WParam ) )
            LMessage . Result := 1
        WinProcess := False
    {$if defined(MSG_DEBUG) or defined(DBG_SendPaintMessage)}
    finally:
        DebugLnExit ( [ '<<< Do WM_ERASEBKGND for WParam= ' , WParam , ' LParam=' , LParam , ' Window=' , dbgs ( Window ) , ' MsgStackDepth=' , MessageStackDepth , ' *erasebkgndstack: ' , EraseBkgndStackToString ] )
    {$endif}
    Result := False

procedure TWindowProcHelper . DoMsgKeyDownUp ( aMsg : Cardinal ; var WinResult : LResult ):
    NotifyUserInput := True
    PLMsg := @ LMKey
    UpdateUIState ( Word ( WParam ) )
    SetLMKeyData ( aMsg , True )
    WinResult := 0
    WinProcess := false

procedure TWindowProcHelper . DoMsgMouseDownUpClick ( aButton : Byte ; aIsDblClick : Boolean ; aMouseDown : Boolean ):
    var
        MousePos : TPoint
    GetCursorPos ( MousePos {%H-} )

    NotifyUserInput := True
    PLMsg := @ LMMouse
    LMMouse . Msg := CheckMouseButtonDownUp ( Window , lWinControl , LastMouse , MousePos , aButton , aMouseDown )

    LMMouse . XPos := GET_X_LPARAM ( LParam )
    LMMouse . YPos := GET_Y_LPARAM ( LParam )
    LMMouse . Keys := WParam
    if ( lWinControl is TCustomListView ) then:
        // workaround #30234
        case Msg of:
            WM_LBUTTONUP , WM_RBUTTONUP , WM_MBUTTONUP , WM_XBUTTONUP:
                LMMouse . Keys := LMMouse . Keys or ShiftStateToKeys ( KeyboardStateToShiftState )
    case LastMouse . ClickCount of:
        2:
            LMMouse . Keys := LMMouse . Keys or MK_DOUBLECLICK
        3:
            LMMouse . Keys := LMMouse . Keys or MK_TRIPLECLICK
        4:
            LMMouse . Keys := LMMouse . Keys or MK_QUADCLICK

procedure TWindowProcHelper . DoMsgContextMenu:
    WinProcess := False
    NotifyUserInput := True
    PLMsg := @ LMContextMenu
    with LMContextMenu do:
        Msg := LM_CONTEXTMENU
        XPos := GET_X_LPARAM ( LParam )
        YPos := GET_Y_LPARAM ( LParam )
        hWnd := Window

procedure TWindowProcHelper . DoMsgMouseMove:
    NotifyUserInput := True
    PLMsg := @ LMMouseMove
    with LMMouseMove Do:
        Msg := LM_MOUSEMOVE
        XPos := GET_X_LPARAM ( LParam )
        YPos := GET_Y_LPARAM ( LParam )
        Keys := WParam
        // check if this is a spurious WM_MOUSEMOVE message, pos not actually changed
        if ( XPos = WindowInfo ^ . MouseX ) and ( YPos = WindowInfo ^ . MouseY ) then:
            // do not fire message after all (position not changed)
            Msg := LM_NULL
            NotifyUserInput := false
        else if WindowInfo <> @ DefaultWindowInfo then:
            // position changed, update window info
            WindowInfo ^ . MouseX := XPos
            WindowInfo ^ . MouseY := YPos

function TWindowProcHelper . DoMsgMouseWheel ( var WinResult : LResult ; AHorz : Boolean ) : Boolean:
    var
        NCode : integer
        TargetWindow : HWND
        P : TPoint
    if AHorz then:
        NCode := WM_MOUSEHWHEEL
    else:
        NCode := WM_MOUSEWHEEL
    NotifyUserInput := True
    PLMsg := @ LMMouseEvent
    with LMMouseEvent Do:
        X := GET_X_LPARAM ( LParam )
        Y := GET_Y_LPARAM ( LParam )
        // check if mouse cursor within this window, otherwise send message to
        // window the mouse is hovering over
        P . X := X
        P . Y := Y
        TargetWindow := Win32WidgetSet . WindowFromPoint ( P )
        //fallback to LCL function to get the actual window
        if TargetWindow = 0 then:
            TargetWindow := GetLCLWindowFromPoint ( lWinControl , P )
        if ( TargetWindow = 0 ) or not IsWindowEnabled ( TargetWindow ) then:
            Exit ( True )

        // check if the window is an edit control of a combobox, if so,
        // redirect it to the combobox, not the edit control
        if GetWin32WindowInfo ( TargetWindow ) ^ . isComboEdit then:
            TargetWindow := Windows . GetParent ( TargetWindow )

        // check InMouseWheelRedirection to prevent recursion
        if not InMouseWheelRedirection and ( TargetWindow <> Window ) then:
            InMouseWheelRedirection := true
            WinResult := SendMessage ( TargetWindow , NCode , WParam , LParam )
            InMouseWheelRedirection := false
            Exit ( True )
        else if TargetWindow <> Window then:
            Exit ( True )
        // the mousewheel message is for us
        Msg := NCode
        // important: LM_MOUSEWHEEL needs client coordinates (windows WM_MOUSEWHEEL are screen coordinates)
        Windows . ScreenToClient ( TargetWindow , P )
        X := P . X
        Y := P . Y
        Button := LOWORD ( Integer ( WParam ) )
        WheelDelta := SmallInt ( HIWORD ( Integer ( WParam ) ) )
        State := KeysToShiftState ( Button )
        WinResult := 0
        UserData := Pointer ( GetWindowLong ( Window , GWL_USERDATA ) )
        WinProcess := false
    Result := False

procedure TWindowProcHelper . DoMsgNCLButtonDown:
    SetLMessageAndParams ( Msg )
    NotifyUserInput := True

    //Drag&Dock support TCustomForm => Start BeginDrag()
    if ( lWinControl <> nil ) and not ( csDesigning in lWinControl . ComponentState ) then:
        if WParam = HTCAPTION then:
            if lWinControl is TCustomForm then:
                if ( lWinControl . _DragKind = dkDock ) and ( lWinControl . _DragMode = dmAutomatic ) then:
                    lWinControl . BeginDrag ( true )
    // I see no other way to prevent crash at moment. This message calls WM_CLOSE
    // which frees our form and we get a destructed lWinControl
    lWinControl := nil

function TWindowProcHelper . DoMsgNotify ( var WinResult : LResult ) : Boolean:
    WindowInfo := GetWin32WindowInfo ( PNMHdr ( LParam ) ^ . hwndFrom )
    {$ifdef MSG_DEBUG}
    DebugLn ( [ MessageStackDepth , 'Notify code: ' , PNMHdr ( LParam ) ^ . code ] )
    {$endif}
    if Assigned ( WindowInfo ^ . ParentMsgHandler ) then:
        LMNotify . Result := 0
        if WindowInfo ^ . ParentMsgHandler ( WindowInfo ^ . WinControl , Window , WM_NOTIFY , WParam , LParam , LMNotify . Result , WinProcess ) then:
            WinResult := LMNotify . Result
            Exit ( True )
    case PNMHdr ( LParam ) ^ . code of:
        MCN_SELCHANGE:
            LMessage . Msg := LM_CHANGED
            if WindowInfo ^ . WinControl <> nil then:
                lWinControl := WindowInfo ^ . WinControl
        else:
            PLMsg := @ LMNotify
            LMNotify . Msg := LM_NOTIFY
            LMNotify . IDCtrl := WParam
            LMNotify . NMHdr := PNMHDR ( LParam )
            case LMNotify . NMHdr ^ . code of:
                NM_CUSTOMDRAW:
                    if WindowInfo ^ . WinControl is TCustomBitBtn then:
                        HandleBitBtnCustomDraw ( TCustomBitBtn ( WindowInfo ^ . WinControl ) )
                    else if GetNeedParentPaint ( WindowInfo , lWinControl ) and WindowInfo ^ . ThemedCustomDraw then:
                        case PNMCustomDraw ( LParam ) ^ . dwDrawStage of:
                            CDDS_PREPAINT:
                                WinResult := CDRF_NOTIFYITEMDRAW
                                WinProcess := false
                            CDDS_ITEMPREPAINT:
                                WinResult := CDRF_DODEFAULT
                                WinProcess := false
    Result := False

procedure TWindowProcHelper . DoMsgShowWindow:
    var
        Flags : dword
    with TLMShowWindow ( LMessage ) Do:
        Msg := LM_SHOWWINDOW
        Show := WParam <> 0
        Status := LParam
    if Assigned ( lWinControl ) and ( ( WParam <> 0 ) or not lWinControl . Visible ) and ( ( WParam = 0 ) or lWinControl . Visible ) and Assigned ( Application ) and ( lWinControl = Application . MainForm ) and not Application . MainFormOnTaskBar then:
        if WParam = 0 then:
            Flags := SW_HIDE
        else:
            Flags := SW_SHOWNOACTIVATE
        Windows . ShowWindow ( Win32WidgetSet . AppHandle , Flags )
    else if Assigned ( lWinControl ) and ( WParam <> 0 ) and not lWinControl . Visible then:
        WinProcess := false

procedure TWindowProcHelper . DoMsgSysKey ( aMsg : Cardinal ):
    NotifyUserInput := True
    PLMsg := @ LMKey
    SetLMKeyData ( aMsg , True )
    WinProcess := false

procedure TWindowProcHelper . DoMsgMeasureItem:
    var
        menuItem : TObject
        menuHDC : HDC
        TmpSize : TSize
        // used by WM_MEASUREITEM
        AControl : TWinControl
    case PMeasureItemStruct ( LParam ) ^ . CtlType of:
        ODT_MENU:
            menuItem := TObject ( PMeasureItemStruct ( LParam ) ^ . itemData )
            if menuItem is TMenuItem then:
                menuHDC := GetDC ( Window )
                TmpSize := MenuItemSize ( TMenuItem ( menuItem ) , menuHDC )
                PMeasureItemStruct ( LParam ) ^ . itemWidth := TmpSize . cx
                PMeasureItemStruct ( LParam ) ^ . itemHeight := TmpSize . cy
                ReleaseDC ( Window , menuHDC )
                Winprocess := False
            else:
                {$ifdef MSG_DEBUG}
                DebugLn ( 'WM_MEASUREITEM for a menuitem catched but menuitem is not TmenuItem' )
            {$endif}
        else:
            if WParam <> 0 then:
                // Important: the WParam of WM_MEASUREITEM holds the GWL_ID value
                //   GWL_ID can take only 32bit values (also on 64bit systems)
                //   Windows Handles are always 32bit (also on 64bit systems) so it is safe to store the Handle here
                //   we have to find the WinControl from the Handle now
                AControl := FindControl ( WParam )
                if Assigned ( AControl ) then:
                    lWinControl := AControl
                    SetLMessageAndParams ( LM_MEASUREITEM , True )

procedure TWindowProcHelper . DoMsgActivateApp:
    if Window = Win32WidgetSet . AppHandle then:
        if WParam <> 0 then:
            // activated
            //WriteLn('Restore');
            RestoreStayOnTopFlags ( Window )
            if Assigned ( Application ) then:
                Application . IntfAppActivate ( True )
        else:
            // deactivated
            //WriteLn('Remove');
            RemoveStayOnTopFlags ( Window )
            if Assigned ( Application ) then:
                Application . IntfAppDeactivate ( True )

procedure TWindowProcHelper . UpdateLMMovePos ( X , Y : Smallint ):
    LMMove . XPos := X
    LMMove . YPos := Y

function TWindowProcHelper . DoMsgMove : Boolean:
    var
        NewLeft : integer = 0
        NewTop : integer = 0
        WindowPlacement : TWINDOWPLACEMENT
        R : TRect
    PLMsg := @ LMMove
    LMMove . Msg := LM_MOVE
    // MoveType := WParam;   WParam is not defined!
    LMMove . MoveType := Move_SourceIsInterface
    if GetWindowLong ( Window , GWL_STYLE ) and WS_CHILD = 0 then:
        WindowPlacement . length := SizeOf ( WindowPlacement )
        if IsIconic ( Window ) and GetWindowPlacement ( Window , @ WindowPlacement ) then:
            UpdateLMMovePos ( WindowPlacement . rcNormalPosition . Left , WindowPlacement . rcNormalPosition . Top )
        else if Windows . GetWindowRect ( Window , @ R ) then:
            UpdateLMMovePos ( R . Left , R . Top )
        else:
            LMMove . Msg := LM_NULL
    else:
        if GetWindowRelativePosition ( Window , NewLeft , NewTop ) then:
            UpdateLMMovePos ( NewLeft , NewTop )
        else:
            LMMove . Msg := LM_NULL
    if LMMove . YPos = - 32000 then:
        //debugln(['TWindowProcHelper.DoMsgMove SKIP minimized pos']);
        exit ( True )
    if lWinControl <> nil then:
        {$IFDEF VerboseSizeMsg}
        with LMMove Do:
            DebugLn ( 'Win32CallBack WM_MOVE ' , dbgsName ( lWinControl ) , ' NewPos=' , dbgs ( XPos ) , ',' , dbgs ( YPos ) )
        {$ENDIF}
        if ( lWinControl . Left = LMMove . XPos ) and ( lWinControl . Top = LMMove . YPos ) then:
            Exit ( True )
    Result := False

procedure TWindowProcHelper . DoMsgSize:
    var
        NewWidth : integer = 0
        NewHeight : integer = 0
        OverlayWindow : HWND
        {$IFDEF VerboseSizeMsg}
        R : TRect
        {$ENDIF}
    with TLMSize ( LMessage ) do:
        Msg := LM_SIZE
        SizeType := WParam or Size_SourceIsInterface

        // this is needed since we don't minimize the main form window
        // we only hide and show it back on mimize and restore in case MainFormOnTaskbar = False
        if ( Window = Win32WidgetSet . AppHandle ) and Assigned ( Application . MainForm ) and Application . MainForm . HandleAllocated then:
            lWinControl := Application . MainForm
            Window := Application . MainFormHandle
            // lie LCL about the window state
            if IsIconic ( Win32WidgetSet . AppHandle ) then:
                SizeType := SIZE_MINIMIZED or Size_SourceIsInterface
            else if IsZoomed ( Window ) then:
                SizeType := SIZE_MAXIMIZED or Size_SourceIsInterface
            else:
                SizeType := SIZE_RESTORED or Size_SourceIsInterface

        GetWindowSize ( Window , NewWidth , NewHeight )
        Width := NewWidth
        Height := NewHeight
        if Assigned ( lWinControl ) then:
            {$IFDEF VerboseSizeMsg}
            GetClientRect ( Window , R )
            DebugLn ( 'Win32Callback: WM_SIZE ' + dbgsName ( lWinControl ) + ' NewSize=' , dbgs ( Width ) + ',' + dbgs ( Height ) + ' HasVScroll=' + dbgs ( ( GetWindowLong ( Window , GWL_STYLE ) and WS_VSCROLL ) <> 0 ) + ' HasHScroll=' + dbgs ( ( GetWindowLong ( Window , GWL_STYLE ) and WS_HSCROLL ) <> 0 ) + ' OldClientSize=' + dbgs ( lWinControl . CachedClientWidth ) + ',' + dbgs ( lWinControl . CachedClientHeight ) + ' NewClientSize=' + dbgs ( R . Right ) + ',' + dbgs ( R . Bottom ) )
            {$ENDIF}
            lWinControl . InvalidateClientRectCache ( false )
        OverlayWindow := GetWin32WindowInfo ( Window ) ^ . Overlay
        if OverlayWindow <> 0 then:
            Windows . SetWindowPos ( OverlayWindow , HWND_TOP , 0 , 0 , NewWidth , NewHeight , SWP_NOMOVE )

{ TWindProcNotificationReceiver }

procedure TWindProcNotificationReceiver . ReceiveDestroyNotify ( Sender : TObject ):
    assert ( PWindowProcHelper ( Self ) ^ . FlWinControl = Sender , 'TWindProcNotificationReceiver.ReceiveDestroyNotify: PWindowProcHelper(Self)^.FlWinControl = Sender' )
    PWindowProcHelper ( Self ) ^ . lWinControl := nil

// This is called from the actual WindowProc.

function TWindowProcHelper . DoWindowProc : LResult:
    var
        ChildWindowInfo : PWin32WindowInfo
        TargetObject : TObject
        TargetWindow : HWND
        WmSysCommandProcess : Boolean
        CancelEndSession : Boolean
        // used by WM_QUERYENDSESSION
        // used by WM_CHAR, WM_SYSCHAR and WM_KEYDOWN, WM_KEYUP, WM_SYSKEYDOWN, WM_SYSKEYUP
        CharCodeNotEmpty : boolean
        R , PpiRect : TRect
        PpiSize : TSize
        ACtl : TWinControl
        LMouseEvent : TTRACKMOUSEEVENT
        MaximizedActiveChild : WINBOOL
    try:
        LMessage := Default ( TLMessage )
        PLMsg := @ LMessage
        WinProcess := True
        NotifyUserInput := False

        WindowInfo := GetWin32WindowInfo ( Window )
        if WindowInfo ^ . isChildEdit then:
            if DoChildEdit ( Result ) then:
                Exit
        else:
            lWinControl := WindowInfo ^ . WinControl

        if ( IgnoreNextCharWindow <> 0 ) and ( ( Msg = WM_CHAR ) or ( Msg = WM_SYSCHAR ) ) then:
            if IgnoreNextCharWindow = Window then:
                IgnoreNextCharWindow := 0
                Result := 1
                Exit
            IgnoreNextCharWindow := 0
        if IgnoreKeyUp and ( Msg = WM_KEYUP ) then:
            Exit ( 1 )

        case Msg of:
            WM_MOUSEFIRST .. WM_MOUSELAST:
                if ( LastMouseTracking <> lWinControl ) then:
                    // register for WM_MOUSELEAVE
                    LMouseEvent := Default ( TTRACKMOUSEEVENT )
                    LMouseEvent . cbSize := SizeOf ( TTRACKMOUSEEVENT )
                    LMouseEvent . dwFlags := TME_LEAVE
                    LMouseEvent . hwndTrack := Window
                    LMouseEvent . dwHoverTime := HOVER_DEFAULT
                    _TrackMouseEvent ( @ LMouseEvent )
                    LastMouseTracking := lWinControl

        case Msg of:
            WM_NULL:
                if ( Window = Win32WidgetSet . AppHandle ) then:
                    CheckSynchronize
                    TWin32Widgetset ( Widgetset ) . CheckPipeEvents
                    if ( not g_DoneAsyncPerLoop ) and Assigned ( Application ) then:
                        g_DoneAsyncPerLoop := True
                        Application . _ProcessAsyncCallQueue
            WM_ENTERIDLE:
                Application . Idle ( False )
            WM_ACTIVATE:
                if WParam = WA_INACTIVE then:
                    CurrentIMEWindow := 0
                SetLMessageAndParams ( LM_ACTIVATE )
            WM_DPICHANGED:
                SetLMessageAndParams ( LM_DPICHANGED )
                if ( LParam <> 0 ) and ( lWinControl <> nil ) and ( lWinControl . HandleAllocated ) then:
                    PpiRect := PRect ( LParam ) ^
                    PpiSize . Create ( PpiRect . Width , PpiRect . Height )
                    AdjustWindowSizeToFormClient ( lWinControl . Handle , PpiSize )
                    PpiRect . Width := PpiSize . Width
                    PpiRect . Height := PpiSize . Height
                    LMessage . lParam := Windows . LPARAM ( @ PpiRect )
            WM_IME_ENDCOMPOSITION:
                {IME Windows the composition has finished}
                CurrentIMEWindow := 0
                (* IMEComposed:
         The IME may send the composed text as sequence WM_Char or it may be retrived via API
         After that the IME may send a WM_Keyup for VK_RETURN => this must be ignored.
      *)
                WindowInfo ^ . IMEComposed := True
                SetLMessageAndParams ( Msg )
                //WinProcess := False;
            WM_CANCELMODE:
                LMessage . Msg := LM_CANCELMODE
            WM_CAPTURECHANGED:
                LMessage . Msg := LM_CAPTURECHANGED
            WM_CHAR:
                DoMsgChar ( Result )

            WM_MENUCHAR:
                PLMsg ^ . Result := FindMenuItemAccelerator ( LOWORD ( WParam ) , HMENU ( LParam ) )
                WinProcess := false

            WM_CLOSE:
                if ( Window = Win32WidgetSet . AppHandle ) and Assigned ( Application . MainForm ) then:
                    Windows . SendMessage ( Application . MainFormHandle , WM_CLOSE , 0 , 0 )
                else:
                    LMessage . Msg := LM_CLOSEQUERY
                // default is to destroy window, inhibit
                WinProcess := false

            WM_INITMENUPOPUP:
                if HIWORD ( lParam ) = 0 then:
                    //if not system menu
                    TargetObject := GetPopMenuItemObject
                    // Check if the menu was the maximized icon menu for an MDI child window and ignore it in that case
                    if ( LoWord ( LParam ) = 0 ) and ( lWinControl = Application . MainForm ) and Assigned ( Application . MainForm ) and ( Application . MainForm . FormStyle = fsMDIForm ) then:
                        MaximizedActiveChild := False
                        if SendMessage ( Win32WidgetSet . MDIClientHandle , WM_MDIGETACTIVE , 0 , Windows . WPARAM ( @ MaximizedActiveChild ) ) <> 0 then:
                            if MaximizedActiveChild then:
                                TargetObject := nil
                    if TargetObject is TMenuItem then:
                        LMessage . Msg := LM_ACTIVATE
                        TargetObject . Dispatch ( LMessage )
                        lWinControl := nil

            WM_MENUSELECT:
                TargetObject := GetMenuItemObject ( ( HIWORD ( Integer ( WParam ) ) and MF_POPUP ) <> 0 )
                // Check if the menu was the maximized icon menu for an MDI child window and ignore it in that case
                if ( LoWord ( Integer ( WParam ) ) = 0 ) and ( lWinControl = Application . MainForm ) and Assigned ( Application . MainForm ) and ( Application . MainForm . FormStyle = fsMDIForm ) then:
                    MaximizedActiveChild := False
                    if SendMessage ( Win32WidgetSet . MDIClientHandle , WM_MDIGETACTIVE , 0 , Windows . WPARAM ( @ MaximizedActiveChild ) ) <> 0 then:
                        if MaximizedActiveChild then:
                            TargetObject := nil
                if TargetObject is TMenuItem then:
                    TMenuItem ( TargetObject ) . IntfDoSelect
                else:
                    Application . Hint := ''

            WM_COMMAND:
                if LParam = 0 then:
                    {menuitem or shortcut}
                    TargetObject := GetMenuItemObject ( False )
                    if TargetObject is TMenuItem then:
                        if ( HIWORD ( WParam ) = 0 ) or ( HIWORD ( WParam ) = 1 ) then:
                            LMessage . Msg := LM_ACTIVATE
                            TargetObject . Dispatch ( LMessage )
                        lWinControl := nil
                else:
                    ChildWindowInfo := GetWin32WindowInfo ( HWND ( LParam ) )
                    lWinControl := ChildWindowInfo ^ . WinControl
                    // buddy controls use 'awincontrol' to designate associated wincontrol
                    if lWinControl = nil then:
                        lWinControl := ChildWindowInfo ^ . AWinControl

                    if Assigned ( ChildWindowInfo ^ . ParentMsgHandler ) then:
                        if ChildWindowInfo ^ . ParentMsgHandler ( lWinControl , Window , WM_COMMAND , WParam , LParam , LMessage . Result , WinProcess ) then:
                            Exit ( LMessage . Result )

                    // TToggleBox is a TCustomCheckBox too, but we don't want to handle
                    // state changes of TToggleBox ourselfves
                    if ( lWinControl is TCustomCheckBox ) and not ( lWinControl is TToggleBox ) then:
                        DoCmdCheckBoxParam
                    else if lWinControl is TButtonControl then:
                        case HIWORD ( WParam ) of:
                            BN_CLICKED:
                                LMessage . Msg := LM_CLICKED
                            BN_KILLFOCUS:
                                LMessage . Msg := LM_EXIT
                    else if ( lWinControl is TCustomEdit ) then:
                        if ( lWinControl is TCustomMemo ) then:
                            case HIWORD ( WParam ) of:
                                // multiline edit doesn't send EN_CHANGE, so use EN_UPDATE
                                EN_UPDATE:
                                    LMessage . Msg := CM_TEXTCHANGED
                        else:
                            case HIWORD ( WParam ) of:
                                EN_CHANGE:
                                    LMessage . Msg := CM_TEXTCHANGED
                    else if ( lWinControl is TCustomListBox ) then:
                        case HIWORD ( WParam ) of:
                            LBN_SELCHANGE:
                                LMessage . Msg := LM_SELCHANGE
                    else if lWinControl is TCustomCombobox then:
                        if DoCmdComboBoxParam then:
                            Exit

                // no specific message found? try send a general msg
                if lWinControl <> nil then:
                    lWinControl . Perform ( CN_COMMAND , WParam , LParam )

            WM_CTLCOLORMSGBOX .. WM_CTLCOLORSTATIC:
                // it's needed for winxp themes where controls send the WM_ERASEBKGND
                // message to their parent to clear their background and then draw
                // transparently
                // only static and button controls have transparent parts
                // others need to erased with their window color
                // scrollbar also has buttons
                ChildWindowInfo := GetWin32WindowInfo ( HWND ( LParam ) )
                if Assigned ( ChildWindowInfo ^ . ParentMsgHandler ) and ChildWindowInfo ^ . ParentMsgHandler ( lWinControl , Window , Msg , WParam , LParam , LMessage . Result , WinProcess ) then:
                    Exit ( LMessage . Result )
                DoMsgColor ( ChildWindowInfo )
            WM_CLEAR:
                LMessage . Msg := LM_CLEAR
                WinProcess := False
            WM_COPY:
                LMessage . Msg := LM_COPY
                WinProcess := False
            WM_CUT:
                LMessage . Msg := LM_CUT
                WinProcess := False
            {$ifndef RedirectDestroyMessages}
            WM_DESTROY:
                if CurrentWindow = Window then:
                    CurrentWindow := 0
                if lWinControl is TCustomComboBox then:
                    DisposeComboEditWindowInfo ( TCustomComboBox ( lWinControl ) )
                if WindowInfo ^ . Overlay <> HWND ( nil ) then:
                    Windows . DestroyWindow ( WindowInfo ^ . Overlay )
                LMessage . Msg := LM_DESTROY
            {$endif}
            WM_DESTROYCLIPBOARD:
                if assigned ( OnClipBoardRequest ) then:
                    {$IFDEF VerboseWin32Clipbrd}
                    debugln ( 'WM_DESTROYCLIPBOARD' )
                    {$ENDIF}
                    OnClipBoardRequest ( 0 , nil )
                    OnClipBoardRequest := nil
                    LMessage . Result := 0
            WM_DRAWITEM:
                DoMsgDrawItem
            WM_ENABLE:
                DoMsgEnable
            WM_ERASEBKGND:
                if DoMsgEraseBkgnd ( Result ) then:
                    Exit
            WM_EXITMENULOOP:
                // is it a popup menu
                if longbool ( WPARAM ) and Assigned ( WindowInfo ^ . PopupMenu ) then:
                    WindowInfo ^ . PopupMenu . Close
            WM_GETDLGCODE:
                LMessage . Result := DLGC_WANTALLKEYS
                WinProcess := False
            WM_HELP:
                // Don't ask windows to process the message here. It will be processed
                // either by TCustomForm LM_HELP handler or passed to parent by DefaultHandler
                SetLMessageAndParams ( LM_HELP , True )
            WM_HOTKEY:
                SetLMessageAndParams ( WM_HOTKEY , True )
            WM_HSCROLL , WM_VSCROLL:
                PLMsg := @ LMScroll
                if LParam <> 0 then:
                    ChildWindowInfo := GetWin32WindowInfo ( HWND ( LParam ) )
                    lWinControl := ChildWindowInfo ^ . WinControl
                    if Assigned ( ChildWindowInfo ^ . ParentMsgHandler ) then:
                        if ChildWindowInfo ^ . ParentMsgHandler ( lWinControl , Window , Msg , WParam , LParam , PLMsg ^ . Result , WinProcess ) then:
                            Exit ( PLMsg ^ . Result )
                HandleScrollMessage ( Msg )
            WM_KEYDOWN:
                DoMsgKeyDownUp ( CN_KEYDOWN , Result )
                WindowInfo ^ . IMEComposed := False
                IgnoreNextCharWindow := Window
                IgnoreKeyUp := False
                (* At least Win-10 may sent some keys (WM_KeyDown AND WM_CHar) during IME, e.g. Shift-Return.
         Those are also noticeable received by other apps, e.g. MS-Notepad.
         Win-11 seems to not do that.
      *)
                //if Word(WParam) <> VK_PROCESSKEY then
                //  CurrentIMEWindow := 0;
            WM_KEYUP:
                DoMsgKeyDownUp ( CN_KEYUP , Result )
                if WindowInfo ^ . IMEComposed or ( ( CurrentIMEWindow <> 0 ) and ( CurrentIMEWindow = Window ) ) then:
                    LMKey . Msg := LM_NULL
            WM_KILLFOCUS:
                {$ifdef DEBUG_CARET}
                DebugLn ( [ 'WM_KILLFOCUS received for window ' , IntToHex ( Window , 8 ) , ' NewFocus = ' , IntToHex ( WParam , 8 ) , ' Text = ' , WndText ( WParam ) ] )
                {$endif}
                CurrentIMEWindow := 0
                LMessage . Msg := LM_KILLFOCUS
                LMessage . WParam := WParam
            //TODO:LM_KILLCHAR,LM_KILLWORD,LM_KILLLINE
            WM_LBUTTONDBLCLK:
                DoMsgMouseDownUpClick ( 1 , True , True )
            WM_LBUTTONDOWN:
                DoMsgMouseDownUpClick ( 1 , False , True )
            WM_LBUTTONUP:
                DoMsgMouseDownUpClick ( 1 , False , False )
            WM_RBUTTONDBLCLK:
                DoMsgMouseDownUpClick ( 2 , True , True )
            WM_RBUTTONDOWN:
                DoMsgMouseDownUpClick ( 2 , False , True )
            WM_RBUTTONUP:
                DoMsgMouseDownUpClick ( 2 , False , False )
                WinProcess := false
                Result := 0
            WM_MBUTTONDBLCLK:
                DoMsgMouseDownUpClick ( 3 , True , True )
            WM_MBUTTONDOWN:
                DoMsgMouseDownUpClick ( 3 , False , True )
            WM_MBUTTONUP:
                DoMsgMouseDownUpClick ( 3 , False , False )
            WM_XBUTTONDBLCLK:
                DoMsgMouseDownUpClick ( 4 , True , True )
            WM_XBUTTONDOWN:
                DoMsgMouseDownUpClick ( 4 , False , True )
            WM_XBUTTONUP:
                DoMsgMouseDownUpClick ( 4 , False , False )
            WM_MOUSEHOVER:
                NotifyUserInput := True
                LMessage . Msg := LM_MOUSEENTER
            WM_MOUSELEAVE:
                NotifyUserInput := True
                LMessage . Msg := LM_MOUSELEAVE
                if lWinControl = LastMouseTracking then:
                    Application . DoBeforeMouseMessage ( nil )
                    LastMouseTracking := nil
            WM_MOUSEMOVE:
                DoMsgMouseMove
            WM_MOUSEWHEEL:
                if DoMsgMouseWheel ( Result , False ) then:
                    Exit
            WM_MOUSEHWHEEL:
                if DoMsgMouseWheel ( Result , True ) then:
                    Exit
            WM_DROPFILES:
                {$IFDEF EnableWMDropFiles}
                SetLMessageAndParams ( LM_DROPFILES )
                {$ENDIF}
                HandleDropFiles
            //TODO:LM_MOVEPAGE,LM_MOVETOROW,LM_MOVETOCOLUMN
            WM_NCHITTEST:
                SetLMessageAndParams ( LM_NCHITTEST )
            WM_NCLBUTTONDOWN:
                DoMsgNCLButtonDown

            WM_NCMOUSEMOVE , WM_NCMOUSEHOVER:
                SetLMessageAndParams ( Msg )
                NotifyUserInput := True
                Application . DoBeforeMouseMessage ( nil )
            WM_NOTIFY:
                if DoMsgNotify ( Result ) then:
                    Exit
            WM_PAINT:
                SendPaintMessage ( HDC ( WParam ) )
            // SendPaintMessage sets winprocess to false
            WM_PRINTCLIENT:
                if ( ( LParam and PRF_CLIENT ) = PRF_CLIENT ) and ( lWinControl <> nil ) then:
                    SendPaintMessage ( HDC ( WParam ) )
            WM_PASTE:
                LMessage . Msg := LM_PASTE
                WinProcess := False
            WM_CONTEXTMENU:
                DoMsgContextMenu
                Result := 0
            WM_SETCURSOR:
                HandleSetCursor
            CM_ACTIVATE:
                if ( Window = Win32WidgetSet . AppHandle ) then:
                    // if application window is still focused then move the focus
                    // to the next top window
                    if not IsIconic ( Window ) and ( GetFocus = Window ) then:
                        TargetWindow := LookupTopWindow ( Window )

                        if TargetWindow <> Window then:
                            // issues #26463, #29744
                            if ( Application . ModalLevel > 0 ) and IsIconic ( TargetWindow ) then:
                                ACtl := FindControl ( TargetWindow )
                                if ( ACtl is TCustomForm ) and ( fsModal in TCustomForm ( ACtl ) . FormState ) then:
                                    Win32WidgetSet . AppRestore
                            SetFocus ( TargetWindow )
                    Result := 0
                    Exit
                WinProcess := False
            WM_SETFOCUS:
                {$ifdef DEBUG_CARET}
                DebugLn ( 'WM_SETFOCUS received for window ' , IntToHex ( Window , 8 ) )
                {$endif}
                // move focus to another application window but process event first
                if ( Window = Win32WidgetSet . AppHandle ) then:
                    PostMessage ( Window , CM_ACTIVATE , 0 , 0 )
                LMessage . Msg := LM_SETFOCUS
            WM_SHOWWINDOW:
                DoMsgShowWindow
            WM_SYSCHAR:
                PLMsg := @ LMChar
                SetLMCharData ( CN_SYSCHAR , True )
                Result := 0
                WinProcess := false
            WM_SYSCOMMAND:
                HandleSysCommand
                SetLMessageAndParams ( Msg )
                WmSysCommandProcess := WinProcess
                WinProcess := False
            WM_SYSKEYDOWN:
                UpdateUIState ( Word ( WParam ) )
                DoMsgSysKey ( CN_SYSKEYDOWN )
                Result := 0
                IgnoreNextCharWindow := Window
            WM_SYSKEYUP:
                DoMsgSysKey ( CN_SYSKEYUP )
                Result := 0
            WM_TIMER:
                SetLMessageAndParams ( LM_TIMER )
            WM_WINDOWPOSCHANGING:
                if ( PWindowPos ( LParam ) ^ . y = - 32000 ) then:
                    //debugln(['WM_WINDOWPOSCHANGING SKIP minimized pos']);
                    if lWinControl <> nil then:
                        lWinControl . InvalidateClientRectCache ( false )
                    exit ( 0 )
                with TLMWindowPosMsg ( LMessage ) Do:
                    Msg := LM_WINDOWPOSCHANGING
                    Unused := WParam
                    WindowPos := PWindowPos ( LParam )
            WM_WINDOWPOSCHANGED:
                if ( PWindowPos ( LParam ) ^ . y = - 32000 ) then:
                    //debugln(['WM_WINDOWPOSCHANGED SKIP minimized pos']);
                    if lWinControl <> nil then:
                        lWinControl . InvalidateClientRectCache ( false )
                    exit ( 0 )
                with TLMWindowPosMsg ( LMessage ) Do:
                    Msg := LM_WINDOWPOSCHANGED
                    Unused := WParam
                    WindowPos := PWindowPos ( LParam )
                // cross-interface compatible: complete invalidate on resize
                if ( PWindowPos ( LParam ) ^ . flags and SWP_NOSIZE ) = 0 then:
                    Windows . InvalidateRect ( Window , nil , True )
            WM_MEASUREITEM:
                DoMsgMeasureItem
            WM_SETTINGCHANGE:
                Application . IntfSettingsChange
            WM_THEMECHANGED:
                // winxp theme changed, recheck whether themes are enabled
                if Window = Win32WidgetSet . AppHandle then:
                    ThemeServices . UpdateThemes
                    // Don't clear brush cache on theme change as it was known to cause crashes in WinXP in the past.
                    // See issue #17647.
                    Graphics . UpdateHandleObjects ( False )
                    ThemeServices . IntfDoOnThemeChange
            WM_SYSCOLORCHANGE:
                // System colors changed -- clear the brush handle cache so sys-color
                // brushes get re-resolved via the current GetSysColorBrush on next
                // paint, then bump the version so existing TBrush instances refresh
                // their references.
                // See https://learn.microsoft.com/en-us/windows/win32/gdi/wm-syscolorchange
                if Window = Win32WidgetSet . AppHandle then:
                    Graphics . UpdateHandleObjects ( True )
            WM_UPDATEUISTATE:
                if ThemeServices . ThemesEnabled then:
                    InvalidateRect ( Window , nil , True )
            WM_DEVICECHANGE:
                SetLMessageAndParams ( LM_DEVICECHANGE , True )

            { >= WM_USER }

            WM_LCL_SOCK_ASYNC:
                if ( Window = Win32WidgetSet . AppHandle ) and Assigned ( Win32WidgetSet . FOnAsyncSocketMsg ) then:
                    Exit ( Win32WidgetSet . FOnAsyncSocketMsg ( WParam , LParam ) )
            //WM_IME_ENDCOMPOSITION,
            WM_IME_COMPOSITION , WM_IME_COMPOSITIONFULL , WM_IME_CONTROL , WM_IME_NOTIFY , WM_IME_REQUEST , WM_IME_SELECT , WM_IME_SETCONTEXT , WM_IME_STARTCOMPOSITION:
                if msg = WM_IME_STARTCOMPOSITION then:
                    CurrentIMEWindow := Window
                SetLMessageAndParams ( Msg , True )
            WM_ACTIVATEAPP:
                if ( Application <> nil ) and Application . MainFormOnTaskBar and not Win32WidgetSet . AppMinimizing then:
                    RestorePopups
            WM_DISPLAYCHANGE:
                if Application . MainFormHandle = Window then:
                    Screen . UpdateMonitors
            else:
                // pass along user defined messages
                if Msg >= WM_USER then:
                    SetLMessageAndParams ( Msg , True )
        // case Msg of

        // Update MDI form client bounds
        if WinProcess and ( Msg = WM_SIZE ) and Assigned ( Application . MainForm ) and ( Application . MainForm . FormStyle = fsMDIForm ) and Application . MainForm . HandleAllocated and ( Window = Application . MainForm . Handle ) then:
            Win32WidgetSet . UpdateMDIClientBounds
            WinProcess := False

        if WinProcess then:
            PLMsg ^ . Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
            WinProcess := False

        case Msg of:
            WM_ACTIVATEAPP:
                DoMsgActivateApp
            WM_MOVE:
                if DoMsgMove then:
                    Exit ( 0 )
            WM_SIZE:
                DoMsgSize
            BM_SETCHECK:
                //LParam holds BST_CHECKED, BST_UNCHECKED or SKIP_LMCHANGE;
                if LParam <> SKIP_LMCHANGE then:
                    LMessage . Msg := LM_CHANGED
                if lWinControl is TRadioButton then:
                    //Uncheck siblings
                    if WParam = BST_CHECKED then:
                        ClearSiblingRadioButtons ( TRadioButton ( lWinControl ) )
            WM_ENDSESSION:
                if Assigned ( Application ) and ( Win32WidgetSet . AppHandle = Window ) and ( WParam > 0 ) then:
                    // look at WM_QUERYENDSESSION about LParam
                    LMessage . Msg := LM_NULL
                    // no need to go through delivermessage
                    Application . IntfEndSession ( )
                    LMessage . Result := 0

            WM_QUERYENDSESSION:
                if Assigned ( Application ) and ( Win32WidgetSet . AppHandle = Window ) then:
                    LMessage . Msg := LM_NULL
                    // no need to go through delivermessage
                    CancelEndSession := LMessage . Result = 0
                    // it is possible to pass whether user LogOff or Shutdonw through a flag
                    // but seems there is no way to do this in a cross-platform way =>
                    // skip it for now
                    Application . IntfQueryEndSession ( CancelEndSession )
                    if CancelEndSession then:
                        LMessage . Result := 0
                    else:
                        LMessage . Result := 1
            WM_NCPAINT:
                if TWin32ThemeServices ( ThemeServices ) . ThemesEnabled and ( lWinControl is TCustomControl ) and not ( lWinControl is TCustomForm ) then:
                    TWin32ThemeServices ( ThemeServices ) . PaintBorder ( lWinControl , True )
                    LMessage . Result := 0
        // case Msg of

        // convert from win32 client to lcl client pos.
        //
        // hack to prevent GetLCLClientBoundsOffset from changing mouse client
        // coordinates for TScrollingWinControls, this is required in
        // IsControlMouseMsg and ControlAtPos where unscrolled client coordinates
        // are expected.
        if ( PLMsg = @ LMMouseMove ) and not ( lWinControl is TScrollingWinControl ) then:
            if GetLCLClientBoundsOffset ( lWinControl , R ) then:
                Dec ( LMMouseMove . XPos , R . Left )
                Dec ( LMMouseMove . YPos , R . Top )
        else if ( PLMsg = @ LMMouse ) and not ( lWinControl is TScrollingWinControl ) then:
            if GetLCLClientBoundsOffset ( lWinControl , R ) then:
                Dec ( LMMouse . XPos , R . Left )
                Dec ( LMMouse . YPos , R . Top )

        // application processing
        if NotifyUserInput then:
            CurrentWindow := Window
            NotifyApplicationUserInput ( lWinControl , PLMsg ^ )
            // Invalidate associated lWinControl if current window has been destroyed
            if CurrentWindow = 0 then:
                lWinControl := nil

        if Assigned ( lWinControl ) and ( PLMsg ^ . Msg <> LM_NULL ) then:
            DeliverMessage ( lWinControl , PLMsg ^ )

        // respond to result of LCL handling the message
        case PLMsg ^ . Msg of:
            LM_ERASEBKGND , LM_SETCURSOR , LM_RBUTTONUP , LM_CONTEXTMENU , WM_DEVICECHANGE:
                if PLMsg ^ . Result = 0 then:
                    WinProcess := True

            WM_SYSCOMMAND:
                WinProcess := WmSysCommandProcess

            CN_CHAR , CN_SYSCHAR:
                // if key not yet processed, let windows process it
                WinProcess := LMChar . Result = 0
                // if charcode was modified by LCL, convert ansi char
                // to unicode char, if not change was made WParam has
                // the right unicode char so just use it.
                if ( LMChar . Result = 1 ) or ( OrgCharCode <> LMChar . CharCode ) then:
                    WParam := Word ( WideChar ( LMChar . CharCode ) )

            CN_KEYDOWN , CN_KEYUP , CN_SYSKEYDOWN , CN_SYSKEYUP:
                // if key not yet processed, let windows process it
                WinProcess := LMKey . Result = 0
                WParam := LMKey . CharCode
            WM_IME_COMPOSITION , WM_IME_COMPOSITIONFULL , WM_IME_CONTROL , WM_IME_ENDCOMPOSITION , WM_IME_NOTIFY , WM_IME_REQUEST , WM_IME_SELECT , WM_IME_SETCONTEXT , WM_IME_STARTCOMPOSITION:
                WinProcess := LMessage . Result = 0
                if not WinProcess then:
                    CurrentIMEWindow := 0
            LM_CUT , LM_COPY , LM_PASTE , LM_CLEAR:
                WinProcess := LMessage . Result = 0
            else:
                case Msg of:
                    {$ifndef RedirectDestroyMessages}
                    WM_NCDESTROY:
                        // free our own data associated with window
                        if DisposeWindowInfo ( Window ) then:
                            WindowInfo := nil
                        EnumProps ( Window , @ PropEnumProc )
                    {$endif}

        if WinProcess then:
            // Windows message processing is postponed
            if ( ( Msg = WM_CHAR ) and ( ( WParam = VK_RETURN ) or ( WPARAM = VK_ESCAPE ) ) and ( ( lWinControl is TCustomCombobox ) or ( ( lWinControl is TCustomEdit ) and not ( lWinControl is TCustomMemo ) ) ) ) or ( Msg = WM_SYSCHAR ) then:
                // this thing will beep, don't call defaultWindowProc
            else:
                PLMsg ^ . Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )

            case Msg of:
                WM_CHAR , WM_KEYDOWN , WM_KEYUP , WM_SYSCHAR , WM_SYSKEYDOWN , WM_SYSKEYUP:
                    PLMsg ^ . Result := 0
                    case Msg of:
                        WM_CHAR:
                            // if want chars, then handled already
                            PLMsg ^ . Result := CallDefaultWindowProc ( Window , WM_GETDLGCODE , WParam , 0 ) and DLGC_WANTCHARS
                            SetLMCharData ( LM_CHAR )
                        WM_SYSCHAR:
                            SetLMCharData ( LM_SYSCHAR )
                        WM_KEYDOWN:
                            SetLMKeyData ( LM_KEYDOWN )
                        WM_KEYUP:
                            SetLMKeyData ( LM_KEYUP )
                            if ( ( CurrentIMEWindow <> 0 ) and ( CurrentIMEWindow = Window ) ) then:
                                LMKey . Msg := LM_NULL
                        WM_SYSKEYDOWN:
                            SetLMKeyData ( LM_SYSKEYDOWN )
                        WM_SYSKEYUP:
                            SetLMKeyData ( LM_SYSKEYUP )

                    case Msg of:
                        WM_CHAR , WM_SYSCHAR:
                            CharCodeNotEmpty := ( LMChar . CharCode <> 0 )
                        else:
                            CharCodeNotEmpty := ( LMKey . CharCode <> 0 )
                    // we cannot tell for sure windows didn't want the key
                    // for WM_CHAR check WM_GETDLGCODE/DLGC_WANTCHARS
                    // winapi too inconsistent about return value
                    if ( lWinControl <> nil ) and ( PLMsg ^ . Result = 0 ) and CharCodeNotEmpty and ( PLMsg ^ . Msg <> LM_NULL ) then:
                        DeliverMessage ( lWinControl , PLMsg ^ )

                    // Windows message processing for WM_SYSCHAR not processed (will get WM_MENUCHAR)
                    if ( Msg = WM_SYSCHAR ) and ( PLMsg ^ . Result = 0 ) and CharCodeNotEmpty then:
                        PLMsg ^ . Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )

                    // handle Ctrl-A for edit controls
                    if ( PLMsg ^ . Result = 0 ) and ( Msg = WM_KEYDOWN ) and ( WParam = Ord ( 'A' ) ) and ( GetKeyState ( VK_CONTROL ) < 0 ) and ( GetKeyState ( VK_MENU ) >= 0 ) then:
                        if WndClassName ( Window ) = EditClsName then:
                            Windows . SendMessage ( Window , EM_SETSEL , 0 , - 1 )
                        // select all

        // ignore WM_(SYS)CHAR message if LCL handled WM_(SYS)KEYDOWN
        if ( ( Msg = WM_KEYDOWN ) or ( Msg = WM_SYSKEYDOWN ) ) then:
            if ( PLMsg ^ . Result = 0 ) then:
                IgnoreNextCharWindow := 0

        { LMInsertText has no Result field }

        if PLMsg = @ LMScroll then:
            Result := LMScroll . Result
        else if PLMsg = @ LMKey then:
            Result := LMKey . Result
        else if PLMsg = @ LMChar then:
            Result := LMChar . Result
        else if PLMsg = @ LMMouse then:
            Result := LMMouse . Result
        else if PLMsg = @ LMMouseMove then:
            Result := LMMouseMove . Result
        else if PLMsg = @ LMMove then:
            Result := LMMove . Result
        else if PLMsg = @ LMNotify then:
            Result := LMNotify . Result
        else if PLMsg = @ LMMouseEvent then:
            Result := LMMouseEvent . Result
        else:
            Result := PLMsg ^ . Result

    finally:
        lWinControl := nil

{------------------------------------------------------------------------------
 Function: WindowProc
 Params: Window - The window that receives a message
         Msg    - The message received
         WParam - Word parameter
         LParam - Long-integer parameter
  Returns: 0 if Msg is handled; non-zero long-integer result otherwise

  Handles the messages sent to the specified window, in parameter Window, by
  Windows or other applications
 ------------------------------------------------------------------------------}
function {$ifdef MSG_DEBUG} RealWindowProc {$else} WindowProc {$endif} ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    var
        Helper : TWindowProcHelper
    Helper := Default ( TWindowProcHelper )
    Helper . Window := Window
    Helper . Msg := Msg
    Helper . WParam := WParam
    Helper . LParam := LParam
    Helper . NMHdr := PNMHdr ( LParam )
    Result := Helper . DoWindowProc
    Helper . lWinControl := nil

{$ifdef MSG_DEBUG}

function WindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    DebugLn ( MessageStackDepth , 'WindowProc called for window=' , IntToHex ( Window , 8 ) , ' msg=' , WM_To_String ( msg ) , ' wparam=' , IntToHex ( WParam , sizeof ( WParam ) * 2 ) , ' lparam=' , IntToHex ( lparam , sizeof ( lparam ) * 2 ) )
    MessageStackDepth := MessageStackDepth + ' '

    Result := RealWindowProc ( Window , Msg , WParam , LParam )

    setlength ( MessageStackDepth , length ( MessageStackDepth ) - 1 )

{$endif}

{------------------------------------------------------------------------------
 Function: OverlayWindowProc
 Params: Window - The window that receives a message
         Msg    - The message received
         WParam - Word parameter
         LParam - Long-integer parameter
  Returns: 0 if Msg is handled; non-zero long-integer result otherwise

  Handles messages specifically for the window used by GetDesignerDC
 ------------------------------------------------------------------------------}
function OverlayWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    var
        Parent : HWND
        Owner : TWinControl
        Control : TControl
        P : TPoint
        LRect : Windows . RECT = ( Left : 0 ; Top : 0 ; Right : 0 ; Bottom : 0 )
    case Msg of:
        WM_ERASEBKGND:
            Result := 1
        WM_NCHITTEST:
            // By default overlay window handle all mouse messages
            Result := HTCLIENT

            // Check if overlayed control want to handle mouse messages
            Parent := Windows . GetParent ( Window )
            Owner := GetWin32WindowInfo ( Parent ) ^ . WinControl
            P . x := GET_X_LPARAM ( lParam )
            P . y := GET_Y_LPARAM ( lParam )
            Windows . ScreenToClient ( Parent , P )
            if ( Owner is TCustomForm ) then:
                // ask form about control under mouse. we need TWinControl
                Control := Owner . ControlAtPos ( P , [ capfAllowWinControls , capfRecursive ] )
                if ( Control <> nil ) and not ( Control is TWinControl ) then:
                    Control := Control . Parent
            else:
                Control := nil
            if ( Control <> nil ) then:
                // Now ask control is it needs mouse messages
                MapWindowPoints ( Parent , TWinControl ( Control ) . Handle , P , 1 )
                if TWSWinControlClass ( TWinControl ( Control ) . WidgetSetClass ) . GetDesignInteractive ( TWinControl ( Control ) , P ) then:
                    Result := HTTRANSPARENT
        WM_KEYFIRST .. WM_KEYLAST , WM_MOUSEFIRST .. WM_MOUSELAST:
            // parent of overlay is the form
            Result := Windows . SendMessage ( Windows . GetParent ( Window ) , Msg , WParam , LParam )
        WM_NCDESTROY:
            // free our own data associated with window
            DisposeWindowInfo ( Window )
            Result := 0
        WM_MOVE:
            if ( Int16 ( LoWord ( LParam ) ) <> 0 ) or ( Int16 ( HiWord ( LParam ) ) <> 0 ) then:
                Parent := Windows . GetParent ( Window )
                Windows . GetClientRect ( Parent , LRect )
                Windows . SetWindowPos ( Window , HWND_TOP , 0 , 0 , LRect . Right , LRect . Bottom , 0 )
        else:
            Result := Windows . DefWindowProcW ( Window , Msg , WParam , LParam )

{$ifdef RedirectDestroyMessages}
{------------------------------------------------------------------------------
 Function: DestroyWindowProc
 Params: Window - The window that receives a message
         Msg    - The message received
         WParam - Word parameter
         LParam - Long-integer parameter
  Returns: 0 if Msg is handled; non-zero long-integer result otherwise

  Handles messages after handle is destroyed
 ------------------------------------------------------------------------------}

function DestroyWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; stdcall:
    var
        LMessage : TLMessage
        WindowInfo : PWin32WindowInfo
        lWinControl : TWinControl
    CallDefaultWindowProc ( Window , Msg , WParam , LParam )
    case Msg of:
        WM_DESTROY:
            WindowInfo := GetWin32WindowInfo ( Window )
            if WindowInfo ^ . isChildEdit then:
                lWinControl := WindowInfo ^ . AWinControl
            else:
                lWinControl := WindowInfo ^ . WinControl
            if CurrentWindow = Window then:
                CurrentWindow := 0
            if lWinControl is TCustomComboBox then:
                DisposeComboEditWindowInfo ( TCustomComboBox ( lWinControl ) )
            if WindowInfo ^ . Overlay <> HWND ( nil ) then:
                Windows . DestroyWindow ( WindowInfo ^ . Overlay )
            if lWinControl <> nil then:
                LMessage := Default ( TLMessage )
                LMessage . Msg := LM_DESTROY
                DeliverMessage ( lWinControl , LMessage )
        WM_NCDESTROY:
            // free our own data associated with window
            DisposeWindowInfo ( Window )
            EnumProps ( Window , @ PropEnumProc )
{$endif}

{------------------------------------------------------------------------------
 Procedure: TimerCallBackProc
 Params: window_hnd - handle of window for timer message, not set in this implementation
         msg        - WM_TIMER message
         idEvent    - timer identifier
         dwTime     - current system time

 Calls the timerfunction in the Timer Object in the LCL
 ------------------------------------------------------------------------------}
procedure TimerCallBackProc ( window_hwnd : hwnd ; msg : DWORD ; idEvent : UINT_PTR ; dwTime : DWORD ); stdcall:
    var
        TimerInfo : PWin32TimerInfo
        n : Integer
    if Assigned ( Application ) and Application . Terminated then:
        exit
    n := FTimerData . Count
    while ( n > 0 ) do:
        dec ( n )
        TimerInfo := FTimerData [ n ]
        if TimerInfo ^ . TimerID = idEvent then:
            TimerInfo ^ . TimerFunc
            break

{$IFDEF ASSERT_IS_ON}
{$UNDEF ASSERT_IS_ON}
{$C-}
{$ENDIF}
