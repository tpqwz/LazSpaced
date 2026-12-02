{%MainUnit winceint.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
type
    TWinControlAccess = class ( TWinControl )

    {*************************************************************}
    {            callback routines                                }
    {*************************************************************}

    {-----------------------------------------------------------------------------
  Function: PropEnumProc
  Params: Window - The window with the property
          Str    - The property name
          Data   - The property value
  Returns: Whether the enumeration should continue

  Enumerates and removes properties for the target window
 -----------------------------------------------------------------------------}
function PropEnumProc ( Window : Hwnd ; Str : PChar ; Data : Handle ) : LongBool; cdecl:
    Result := false
    if PtrUInt ( Str ) <= $FFFF then:
        exit
    // global atom handle
    //DebugLn('Trace:PropEnumProc - Start');
    //DebugLn(Format('Trace:PropEnumProc - Property %S (with value 0x%X) from window 0x%X removed',[String(Str), Data, Window]));
    RemoveProp ( Window , Str )
    Result := True
    //DebugLn('Trace:PropEnumProc - Exit');

function WndClassName ( Wnd : HWND ) : WideString; inline:
    var
        winClassName : array [ 0 .. 19 ] of WideChar
    GetClassName ( Wnd , @ winClassName , 20 )
    Result := winClassName

{------------------------------------------------------------------------------
 Function: CallDefaultWindowProc
 Params: Window - The window that receives a message
         Msg    - The message received
         WParam - Word parameter
         LParam - Long-integer parameter
 Returns: 0 if Msg is handled; non-zero long-integer result otherwise

 Passes message on to 'default' handler. This can be a control specific window
 procedure or the default window procedure.
 ------------------------------------------------------------------------------}
function CallDefaultWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult:
    var
        PrevWndProc : Windows . WNDPROC
        setComboWindow : boolean
        WindowInfo : PWindowInfo
    {$ifdef MSG_DEBUG}
    DebugLn ( 'Trace:CallDefaultWindowProc - Start' )
    {$endif}

    WindowInfo := GetWindowInfo ( Window )
    PrevWndProc := WindowInfo ^ . DefWndProc

    // <- prevent recursion
    if ( PrevWndProc = nil ) or ( PrevWndProc = @ WindowProc ) or ( ( WindowInfo ^ . WinControl <> nil ) and ( WindowInfo ^ . WinControl is TTabSheet ) ) then:
        {$ifdef MSG_DEBUG}
        DebugLn ( 'Trace:CallDefaultWindowProc - A' )
        {$endif}
        Result := Windows . DefWindowProcW ( Window , Msg , WParam , LParam )
    else:
        {$ifdef MSG_DEBUG}
        DebugLn ( 'Trace:CallDefaultWindowProc - B ' + IntToHex ( PtrInt ( PrevWndProc ) , 8 ) )
        {$endif}
        // combobox child edit weirdness: combobox handling WM_SIZE will compare text
        // to list of strings, and if appears in there, will set the text, and select it
        // WM_GETTEXTLENGTH, WM_GETTEXT, WM_SETTEXT, EM_SETSEL
        // combobox sends WM_SIZE to itself indirectly, check recursion
        Result := Windows . CallWindowProc ( PrevWndProc , Window , Msg , WParam , LParam )

type
    TEraseBkgndCommand = ( ecDefault , ecDiscard , ecDiscardNoRemove , ecDoubleBufferNoRemove )
const
    EraseBkgndStackMask = $3
    EraseBkgndStackShift = 2
var
    EraseBkgndStack : dword = 0

    {$ifdef MSG_DEBUG}
function EraseBkgndStackToString : string:
    var
        I : dword
    SetLength ( Result , 8 )
    for I := 0 to 7 do:
        Result [ 8 - I ] := char ( ord ( '0' ) + ( ( EraseBkgndStack shr ( I * 2 ) ) and $3 ) )
{$endif}

procedure PushEraseBkgndCommand ( Command : TEraseBkgndCommand ):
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

function CheckMouseMovement : boolean:
    // returns true if mouse did not move between lmousebutton down
    var
        lCursorPos : TPoint
        moveX , moveY : integer
    Result := true
    {  GetCursorPos(lCursorPos);
  moveX := lCursorPos.X - MouseDownPos.X;
  moveY := lCursorPos.Y - MouseDownPos.Y;
  Result := (-3 <= moveX) and (moveX <= 3) and (-3 <= moveY) and (moveY <= 3);}

//roozbeh...any need for this?as we do not have opaque in wince!
function GetNeedParentPaint ( AWindowInfo : PWindowInfo ; AWinControl : TWinControl ) : boolean:
    Result := AWindowInfo ^ . needParentPaint and ( ( AWinControl = nil ) or not ( csOpaque in AWinControl . ControlStyle ) )

type
    TCustomListViewAccess = class ( TCustomListView ):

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
function {$ifdef MSG_DEBUG} RealWindowProc {$else} WindowProc {$endif} ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; {$ifdef win32} stdcall {$else} cdecl; {$endif}:
    var
        LMessage : TLMessage
        menuItem : TObject
        menuHDC : HDC
        PLMsg : PLMessage
        R : TRect
        P : TPoint
        NewLeft , NewTop , NewWidth , NewHeight : integer
        lWinControl , ChildWinControl : TWinControl
        TargetObject : TObject
        WinProcess : Boolean
        NotifyUserInput : Boolean
        OverlayWindow : HWND
        TargetWindow : HWND
        eraseBkgndCommand : TEraseBkgndCommand
        WindowInfo : PWindowInfo
        Flags : dword
        ChildWindowInfo : PWindowInfo
        WindowColor : Integer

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
        CancelEndSession : Boolean
        //use by WM_QUERYENDSESSION

        OrgCharCode : word
        // used in WM_CHAR handling

        NMHdr : PNMHdr absolute LParam
        // used by WM_NOTIFY
        TmpSize : TSize
        // used by WM_MEASUREITEM
        {$ifndef win32}
        Info : SHRGINFO
        // used by SHRecognizeGesture in WM_LBUTTONDOWN
        {$endif}

    function ShowHideTabPage ( NotebookHandle : HWnd ; Showing : boolean ) : integer:
        var
            NoteBook : TCustomTabControl
            PageIndex , Flags : Integer
            PageHandle : HWND
            WindowInfo : PWindowInfo
        Notebook := GetWindowInfo ( NotebookHandle ) ^ . WinControl as TCustomTabControl
        PageIndex := Windows . SendMessageW ( NotebookHandle , TCM_GETCURSEL , 0 , 0 )
        PageIndex := NotebookPageRealToLCLIndex ( Notebook , PageIndex )
        if PageIndex = - 1 then:
            exit

        //    PageHandle := Notebook.CustomPage(PageIndex).Handle;
        WindowInfo := GetWindowInfo ( Notebook . CustomPage ( PageIndex ) . Handle )
        PageHandle := WindowInfo ^ . ParentPanel

        if Showing then:
            Flags := SW_SHOW
        else:
            Flags := SW_HIDE
        Windows . ShowWindow ( PageHandle , Flags )
        Windows . RedrawWindow ( PageHandle , nil , 0 , RDW_INVALIDATE or RDW_ALLCHILDREN or RDW_ERASE )
        Result := PageIndex

    function GetMenuItemObject : TObject:
        var
            MenuInfo : MENUITEMINFO
            MainMenuHandle : HMENU
            PopupMenu : TPopupMenu
            Index : Integer
        Result := nil
        FillChar ( MenuInfo , SizeOf ( MenuInfo ) , 0 )
        MenuInfo . cbSize := SizeOf ( MENUITEMINFO )
        MenuInfo . fMask := MIIM_DATA
        {first we have to decide if the command is from a popup menu or from the window main menu}
        //if the 'PopupMenu' property exists, there is a big probability that the command is from a popup menu
        PopupMenu := WindowInfo ^ . PopupMenu
        if PopupMenu <> nil then:
            //processing popup menu
            WindowInfo ^ . PopupMenu := nil
            // LOWORD(WParam) = MENUITEM_ID
            Result := PopupMenu . FindItem ( LOWORD ( WParam ) , fkCommand )
        {$ifndef win32}
        if Result = nil then:
            //if Result is still nil, process main menu
            MainMenuHandle := SHFindMenuBar ( Window )
            // roozbeh : this is the only way we have
            Index := MenuItemsList . IndexOf ( IntToStr ( LOWORD ( WParam ) ) )
            if ( Index >= 0 ) and ( Index < MenuItemsList . Count ) then:
                Result := MenuItemsList . Objects [ Index ]
            {
      This way returns False for GetMenuItemInfo(W) - extended error is so:
      This function is only valid in win32 mode

      if GetMenuItemInfo(MainMenuHandle, LOWORD(WParam), false, @MenuInfo) then
        Result := TObject(MenuInfo.dwItemData)
      else
        DebugLn(['GetMenuItemInfo failed: ', GetLastErrorText(GetLastError)]);
     }
        {$endif}

        {$ifdef VerboseWinCEMenu}
        if Result <> nil then:
            DebugLn ( Format ( '[wincecallback] GetMenuItemObject found menu item %s caption %s' , [ TMenuItem ( Result ) . Name , TMenuItem ( Result ) . Caption ] ) )
        {$endif}

    function GetIsNativeControl ( AWindow : HWND ) : Boolean:
        Result := WndClassName ( AWindow ) <> ClsName

    procedure SendPaintMessage ( ControlDC : HDC ):
        var
            DC : HDC
            DoubleBufferBitmapOld : HBITMAP
            PaintRegion : HRGN
            PS : TPaintStruct
            PaintMsg : TLMPaint
            ORect : TRect
            WindowOrg : Windows . POINT
            ParentPaintWindow : HWND
            WindowWidth , WindowHeight : Integer
            DCIndex : integer
            parLeft , parTop : integer
            useDoubleBuffer : boolean
            isNativeControl : boolean
            needParentPaint : boolean
            lNotebookFound : boolean
            BufferWasSaved : Boolean
            BackupBuffer : TDoubleBuffer
        // note: ignores the received DC
        // do not use default deliver message
        if lWinControl = nil then:
            lWinControl := GetWindowInfo ( Window ) ^ . PWinControl
            if lWinControl = nil then:
                exit

        {$IFDEF DEBUG_WINCE_LABELS}
        DebugLn ( Format ( '[SendPaintMessage]: Control:%s' , [ lWinControl . Name ] ) )
        {$ENDIF}

        // create a paint message
        isNativeControl := GetIsNativeControl ( Window )
        ParentPaintWindow := 0
        needParentPaint := GetNeedParentPaint ( WindowInfo , lWinControl )
        // if needParentPaint and not isTabPage then background will be drawn in
        // WM_ERASEBKGND and WM_CTLCOLORSTATIC for native controls
        // sent by default paint handler
        {WindowInfo^.isTabPage or}
        if ( needParentPaint and ( not isNativeControl or ( ControlDC <> 0 ) ) ) then:
            ParentPaintWindow := Window
            lNotebookFound := false
            while ( ParentPaintWindow <> 0 ) and not lNotebookFound do:
                // notebook is parent of window that has istabpage
                {        if GetWindowInfo(ParentPaintWindow)^.isTabPage then
          lNotebookFound := true;}
                ParentPaintWindow := Windows . GetParent ( ParentPaintWindow )

        // if painting background of some control for tabpage, don't handle erase background
        // in parent of tabpage
        {    if WindowInfo^.isTabPage then
      PushEraseBkgndCommand(ecDiscard);}

        // check if double buffering is requested
        useDoubleBuffer := ( ControlDC = 0 ) and ( lWinControl . DoubleBuffered )
        if useDoubleBuffer then:
            if CurDoubleBuffer . DC <> 0 then:
                // we've been called from another paint handler. To prevent killing of
                // not own DC and HBITMAP lets save then and restore on exit
                BackupBuffer := CurDoubleBuffer
                FillChar ( CurDoubleBuffer , SizeOf ( CurDoubleBuffer ) , 0 )
                BufferWasSaved := True
            else:
                BufferWasSaved := False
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
            DoubleBufferBitmapOld := Windows . SelectObject ( CurDoubleBuffer . DC , CurDoubleBuffer . Bitmap )
            PaintMsg . DC := CurDoubleBuffer . DC

        WinProcess := false
        try:
            if ControlDC = 0 then:
                // ignore first erase background on themed control, paint will do everything
                DC := Windows . BeginPaint ( Window , @ PS )
                if useDoubleBuffer then:
                    PaintRegion := CreateRectRgn ( 0 , 0 , 1 , 1 )
                    {     if GetRandomRgn(DC, PaintRegion, SYSRGN) = 1 then
          begin
            // winnt returns in screen coordinates
            // win9x returns in window coordinates
            if Win32Platform = VER_PLATFORM_WIN32_NT then
            begin
              WindowOrg.X := 0;
              WindowOrg.Y := 0;
              Windows.ClientToScreen(Window, WindowOrg);
              Windows.OffsetRgn(PaintRegion, -WindowOrg.X, -WindowOrg.Y);
            end;
            Windows.SelectClipRgn(DoubleBufferDC, PaintRegion);
          end;}
                    // a copy of the region is selected into the DC, so we
                    // can free our region immediately
                    Windows . DeleteObject ( PaintRegion )
            else:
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
                Include ( TWinControlAccess ( lWinControl ) . FWinControlFlags , wcfEraseBackground )
                Windows . SendMessageW ( lWinControl . Handle , WM_ERASEBKGND , Windows . WPARAM ( PaintMsg . DC ) , 0 )
                Exclude ( TWinControlAccess ( lWinControl ) . FWinControlFlags , wcfEraseBackground )
            if ParentPaintWindow <> 0 then:
                // tabpage parent and got a dc to draw in, divert paint to parent
                DCIndex := Windows . SaveDC ( PaintMsg . DC )

                {$ifdef DEBUG_WINDOW_ORG}
                LCLIntf . GetWindowOrgEx ( PaintMsg . DC , @ WindowOrg )
                DebugLn ( Format ( ':> [SendPaintMessage 1] Control=%s DC=%d Moving WindowOrg from %d,%d by DX=%d DY=%d' , [ lWinControl . Name , PaintMsg . DC , WindowOrg . X , WindowOrg . Y , - parLeft , - parTop ] ) )
                {$endif}

                MoveWindowOrgEx ( PaintMsg . DC , - parLeft , - parTop )
                Windows . SendMessageW ( ParentPaintWindow , WM_PAINT , Windows . WParam ( PaintMsg . DC ) , 0 )
                Windows . RestoreDC ( PaintMsg . DC , DCIndex )
            if ( ControlDC = 0 ) or not needParentPaint then:
                DCIndex := Windows . SaveDC ( PaintMsg . DC )

                {$ifdef DEBUG_WINDOW_ORG}
                LCLIntf . GetWindowOrgEx ( PaintMsg . DC , @ WindowOrg )
                DebugLn ( Format ( ':> [SendPaintMessage 2] Control=%s DC=%d Moving WindowOrg from %d,%d by DX=%d DY=%d' , [ lWinControl . Name , PaintMsg . DC , WindowOrg . X , WindowOrg . Y , - parLeft , - parTop ] ) )
                {$endif}

                MoveWindowOrgEx ( PaintMsg . DC , ORect . Left , ORect . Top )
                DeliverMessage ( lWinControl , PaintMsg )
                Windows . RestoreDC ( PaintMsg . DC , DCIndex )

                {$ifdef DEBUG_WINDOW_ORG}
                LCLIntf . GetWindowOrgEx ( PaintMsg . DC , @ WindowOrg )
                DebugLn ( Format ( ':> [SendPaintMessage 3] Control=%s DC=%d WindowOrg=%d,%d' , [ lWinControl . Name , PaintMsg . DC , WindowOrg . X , WindowOrg . Y ] ) )
                {$endif}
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
        {$ifdef DEBUG_WINDOW_ORG}
        DebugLn ( ':< [SendPaintMessage] Finish' )
        {$endif}

    procedure SendParentPaintMessage ( Window , Parent : HWND ; ControlDC : HDC ):
        {$ifdef DEBUG_WINDOW_ORG}
        var
            Point : TPoint
            {$endif}
        GetWin32ControlPos ( Window , Parent , P . X , P . Y )

        {$ifdef DEBUG_WINDOW_ORG}
        LCLIntf . GetWindowOrgEx ( ControlDC , @ Point )
        DebugLn ( Format ( ':> [SendParentPaintMessage] DC=%d Moving WindowsOrg From %d,%d By DX=%d DY=%d' , [ ControlDC , Point . X , Point . Y , P . X , P . Y ] ) )
        {$endif}

        MoveWindowOrgEx ( ControlDC , - P . X , - P . Y )
        SendPaintMessage ( ControlDC )
        MoveWindowOrgEx ( ControlDC , P . X , P . Y )

        {$ifdef DEBUG_WINDOW_ORG}
        DebugLn ( ':< [SendParentPaintMessage] Finish' )
        {$endif}

    procedure CheckListBoxLButtonDown:
        var
            I : Integer
            ItemRect : Windows . Rect
            MousePos : Windows . Point
            Message : TLMessage
        MousePos . X := LMMouse . Pos . X
        MousePos . Y := LMMouse . Pos . Y
        for I := 0 to Windows . SendMessageW ( Window , LB_GETCOUNT , 0 , 0 ) - 1 do:
            Windows . SendMessageW ( Window , LB_GETITEMRECT , I , PtrInt ( @ ItemRect ) )
            ItemRect . Right := ItemRect . Left + ItemRect . Bottom - ItemRect . Top
            if Windows . PtInRect ( ItemRect , MousePos ) then:
                // item clicked: toggle
                if I < TCheckListBox ( lWinControl ) . Items . Count then:
                    TCheckListBox ( lWinControl ) . Toggle ( I )
                    Message . Msg := LM_CHANGED
                    Message . WParam := I
                    DeliverMessage ( lWinControl , Message )
                // can only click one item
                exit

    procedure ClearSiblingRadioButtons ( RadioButton : TRadioButton ):
        var
            Parent : TWinControl
            Sibling : TControl
            WinControl : TWinControlAccess absolute Sibling
            LParamFlag : LRESULT
            i : Integer
        Parent := RadioButton . Parent
        for i := 0 to Parent . ControlCount - 1 do:
            Sibling := Parent . Controls [ i ]
            if ( Sibling is TRadioButton ) and ( Sibling <> RadioButton ) then:
                // Pass previous state through LParam so the event handling can decide
                // when to propagate LM_CHANGE (New State <> Previous State)
                LParamFlag := Windows . SendMessage ( WinControl . WindowHandle , BM_GETCHECK , 0 , 0 )
                // Pass SKIP_LMCHANGE through LParam if previous state is already unchecked
                if LParamFlag = BST_UNCHECKED then:
                    LParamFlag := SKIP_LMCHANGE
                Windows . SendMessage ( WinControl . WindowHandle , BM_SETCHECK , Windows . WParam ( BST_UNCHECKED ) , Windows . LParam ( LParamFlag ) )

    // sets the text of the combobox,
    // because some events are risen, before the text is actually changed
    procedure UpdateComboBoxText ( ComboBox : TCustomComboBox ):
        var
            Index : Integer
        with ComboBox do:
            Index := ItemIndex
            // Index might be -1, if current text is not in the list.
            if ( Index >= 0 ) then:
                Text := Items [ Index ]

    procedure DestroyFloatSpinEditBuddy ( SpinEditHandle : HWND ):
        var
            Buddy : HWND
        Buddy := SendMessageW ( SpinEditHandle , UDM_GETBUDDY , 0 , 0 )
        DestroyWindow ( Buddy )

    procedure EnableFloatSpinEditBuddy ( SpinEditHandle : HWND ; Enable : boolean ):
        var
            Buddy : HWND
        Buddy := SendMessageW ( SpinEditHandle , UDM_GETBUDDY , 0 , 0 )
        Windows . EnableWindow ( Buddy , Enable )

    procedure DisposeComboEditWindowInfo ( ComboBox : TCustomComboBox ):
        var
            Buddy : HWND
        { Buddy := Windows.GetTopWindow(ComboBox.Handle);
    if Buddy<>HWND(nil) then
      DisposeWindowInfo(Buddy);}

    procedure HandleScrollMessage ( LMsg : integer ):
        var
            ScrollbarHandle : HWND
            ScrollInfo : TScrollInfo
        ScrollbarHandle := HWND ( LParam )
        if ScrollbarHandle <> 0 then:
            lWinControl := GetWindowInfo ( ScrollbarHandle ) ^ . WinControl
        if lWinControl is TCustomTrackBar then:
            LMessage . Msg := LM_CHANGED
            exit

        PLMsg := @ LMScroll
        with LMScroll do:
            Msg := LMsg
            ScrollCode := LOWORD ( WParam )
            SmallPos := 0
            ScrollBar := ScrollbarHandle
            Pos := 0

        if not ( LOWORD ( WParam ) in [ SB_THUMBTRACK , SB_THUMBPOSITION ] ) then:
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

        // For thumb messges, retrieve the real position,
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        if Lo ( WParam ) = SB_THUMBTRACK then:
            ScrollInfo . fMask := SIF_TRACKPOS
            // older windows versions may not support trackpos, so fill it with some default
            if WindowInfo ^ . TrackValid then:
                ScrollInfo . nTrackPos := ( WindowInfo ^ . TrackPos and $FFFF0000 ) or HIWORD ( WParam )
            else:
                ScrollInfo . nTrackPos := HIWORD ( WParam )
        else:
            ScrollInfo . fMask := SIF_POS
            ScrollInfo . nPos := HIWORD ( WParam )

        if ScrollbarHandle <> 0 then:
            // The message is send by a scrollbar
            GetScrollInfo ( ScrollbarHandle , SB_CTL , ScrollInfo )
        else:
            // The message is send by a window's standard scrollbar
            if LMsg = LM_HSCROLL then:
                GetScrollInfo ( Window , SB_HORZ , ScrollInfo )
            else:
                GetScrollInfo ( Window , SB_VERT , ScrollInfo )

        if LOWORD ( WParam ) = SB_THUMBTRACK then:
            LMScroll . Pos := ScrollInfo . nTrackPos
            WindowInfo ^ . TrackPos := ScrollInfo . nTrackPos
            WindowInfo ^ . TrackValid := True
        else:
            if WindowInfo ^ . TrackValid then:
                LMScroll . Pos := ( WindowInfo ^ . TrackPos and $FFFF0000 ) or HIWORD ( WParam )
            else:
                LMScroll . Pos := ( ScrollInfo . nPos and $FFFF0000 ) or HIWORD ( WParam )

        if LMScroll . Pos < High ( LMScroll . SmallPos ) then:
            LMScroll . SmallPos := LMScroll . Pos
        else:
            LMScroll . SmallPos := High ( LMScroll . SmallPos )

    procedure HandleSetCursor:
        var
            lControl : TControl
            BoundsOffset : TRect
            ACursor : TCursor
        if ( lWinControl <> nil ) and not ( csDesigning in lWinControl . ComponentState ) and ( Lo ( LParam ) = HTCLIENT ) then:
            Windows . GetCursorPos ( @ ( Windows . POINT ( P ) ) )
            Windows . ScreenToClient ( Window , @ ( Windows . POINT ( P ) ) )
            if GetLCLClientBoundsOffset ( lWinControl , BoundsOffset ) then:
                Dec ( P . X , BoundsOffset . Left )
                Dec ( P . Y , BoundsOffset . Top )
            ACursor := Screen . RealCursor
            if ACursor = crDefault then:
                // statictext controls do not get WM_SETCURSOR messages...
                lControl := lWinControl . ControlAtPos ( P , [ capfOnlyClientAreas , capfAllowWinControls , capfHasScrollOffset , capfRecursive ] )
                if lControl = nil then:
                    lControl := lWinControl
                ACursor := lControl . Cursor
            if ACursor <> crDefault then:
                Windows . SetCursor ( Screen . Cursors [ ACursor ] )
                LMessage . Result := 1
        if LMessage . Result = 0 then:
            LMessage . Msg := LM_SETCURSOR
            LMessage . WParam := WParam
            LMessage . LParam := LParam
        WinProcess := false

    procedure HandleSysCommand:
        var
            ParentForm : TCustomForm
            prevFocus : HWND
        // forward keystroke to show window menu, if parent form has no menu
        // if wparam contains SC_KEYMENU, lparam contains key pressed
        // keymenu+space should always bring up system menu
        case ( WParam and $FFF0 ) of:
            SC_KEYMENU:
                if ( lWinControl <> nil ) and ( lParam <> VK_SPACE ) then:
                    ParentForm := GetParentForm ( lWinControl )
                    if ( ParentForm <> nil ) and ( ParentForm . Menu = nil ) and ( Application <> nil ) and ( Application . MainForm <> nil ) and ( Application . MainForm <> ParentForm ) and Application . MainForm . HandleAllocated then:
                        targetWindow := Application . MainForm . Handle
                        if IsWindowEnabled ( targetWindow ) and IsWindowVisible ( targetWindow ) then:
                            prevFocus := Windows . GetFocus
                            Windows . SetFocus ( targetWindow )
                            PLMsg ^ . Result := Windows . SendMessageW ( targetWindow , WM_SYSCOMMAND , WParam , LParam )
                            Windows . SetFocus ( prevFocus )
                            WinProcess := false

            //roozbeh : we do not have these in wince!
            { SC_MINIMIZE:
        begin

          if (Application <> nil) and (lWinControl <> nil)
              and (Application.MainForm <> nil)
              and (Application.MainForm = lWinControl) then
                Window := TWinCEWidgetSet(WidgetSet).AppHandle;//redirection

         if (Window = TWinCEWidgetSet(WidgetSet).AppHandle)
              and (Application <> nil)
              and (Application.MainForm<>nil) then
          begin
              Windows.SetWindowPos(Window, HWND_TOP,
                Application.MainForm.Left, Application.MainForm.Top,
                Application.MainForm.Width, 0, SWP_NOACTIVATE);
                if Application.MainForm.HandleAllocated then
                 Windows.ShowWindow(Application.MainForm.Handle,SW_HIDE);

              Application.IntfAppMinimize;
          end;
        end;}

            {SC_RESTORE:
        begin

         if (Window = TWinCEWidgetSet(WidgetSet).AppHandle)
              and (Application <> nil)
              and (Application.MainForm<>nil)
              and Application.MainForm.HandleAllocated then
          begin
            PLMsg^.Result := Windows.DefWindowProc(Window, WM_SYSCOMMAND, WParam, LParam);
            Windows.ShowWindow(Application.MainForm.Handle,SW_SHOW);
            if Windows.IsWindowEnabled(Application.MainForm.Handle)
             then Windows.SetActiveWindow(Application.MainForm.Handle);
            WinProcess := false;

            Application.IntfAppRestore;
          end;
        end;}

    function IsComboEditSelection : boolean:
        Result := WindowInfo ^ . isComboEdit and ( ComboBoxHandleSizeWindow = Windows . GetParent ( Window ) )

    procedure HandleSpinEditChange ( ASpinEdit : TCustomFloatSpinEdit ):
        var
            lWindowInfo : PWindowInfo
        lWindowInfo := GetWindowInfo ( ASpinEdit . Handle )
        if lWindowInfo = @ DefaultWindowInfo then:
            exit

        lWindowInfo ^ . spinValue := ASpinEdit . StrToValue ( ASpinEdit . Text )

        LMessage . Msg := CM_TEXTCHANGED

    procedure HandleSpinEditDeltaPos ( AUpDownMsg : PNMUpDown ):
        var
            SpinEdit : TCustomFloatSpinEdit
            spinHandle : HWND
            newValue : Double
        SpinEdit := TCustomFloatSpinEdit ( WindowInfo ^ . WinControl )

        if not SpinEdit . ReadOnly then:
            NewValue := SpinEdit . GetLimitedValue ( WindowInfo ^ . spinValue + AUpDownMsg ^ . iDelta * SpinEdit . Increment )
            WindowInfo ^ . spinValue := NewValue

            spinHandle := AUpDownMsg ^ . hdr . hwndFrom
            UpdateFloatSpinEditText ( SpinEdit , NewValue )
            Windows . SendMessage ( spinHandle , UDM_SETPOS32 , 0 , 500 )

    procedure SetMinMaxInfo ( var MinMaxInfo : TMINMAXINFO ):
        procedure SetWin32SizePoint ( AWidth , AHeight : integer ; var pt : TPoint ):
            var
                IntfWidth , IntfHeight : integer
            // 0 means no constraint
            if ( AWidth = 0 ) and ( AHeight = 0 ) then:
                exit

            IntfWidth := AWidth
            IntfHeight := AHeight
            LCLFormSizeToWin32Size ( TCustomForm ( lWinControl ) , IntfWidth , IntfHeight )

            if AWidth > 0 then:
                pt . X := IntfWidth
            if AHeight > 0 then:
                pt . Y := IntfHeight
        if ( lWinControl = nil ) or not ( lWinControl is TCustomForm ) then:
            exit
        with lWinControl . Constraints do:
            SetWin32SizePoint ( MinWidth , MinHeight , MinMaxInfo . ptMinTrackSize )
            SetWin32SizePoint ( MaxWidth , MaxHeight , MinMaxInfo . ptMaxTrackSize )

    procedure HandleListViewCustomDraw ( ALV : TCustomListViewAccess ):
        function ConvState ( const State : uint ) : TCustomDrawState:
            Result := [ ]
            if state and CDIS_CHECKED <> 0 then:
                Include ( Result , cdsChecked )
            if state and CDIS_DEFAULT <> 0 then:
                Include ( Result , cdsDefault )
            if state and CDIS_DISABLED <> 0 then:
                Include ( Result , cdsDisabled )
            if state and CDIS_FOCUS <> 0 then:
                Include ( Result , cdsFocused )
            if state and CDIS_GRAYED <> 0 then:
                Include ( Result , cdsGrayed )
            if state and CDIS_HOT <> 0 then:
                Include ( Result , cdsHot )
            if state and CDIS_INDETERMINATE <> 0 then:
                Include ( Result , cdsIndeterminate )
            if state and CDIS_MARKED <> 0 then:
                Include ( Result , cdsMarked )
            if state and CDIS_SELECTED <> 0 then:
                Include ( Result , cdsSelected )

        const
            CDRFRESULT : array [ TCustomDrawResultFlag ] of Integer = ( CDRF_SKIPDEFAULT , CDRF_NOTIFYPOSTPAINT , CDRF_NOTIFYITEMDRAW , CDRF_NOTIFYSUBITEMDRAW , CDRF_NOTIFYPOSTERASE , CDRF_NOTIFYITEMERASE )
        var
            DrawInfo : PNMLVCustomDraw absolute NMHdr
            Stage : TCustomDrawStage
            DrawResult : TCustomDrawResult
            ResultFlag : TCustomDrawResultFlag
        lmNotify . result := CDRF_DODEFAULT
        WinProcess := false
        case DrawInfo ^ . dwDrawStage and $7 of:
            //Get drawing state
            CDDS_PREPAINT:
                Stage := cdPrePaint
            CDDS_POSTPAINT:
                Stage := cdPostPaint
            CDDS_PREERASE:
                Stage := cdPreErase
            CDDS_POSTERASE:
                Stage := cdPostErase
            else:
                Exit

        case DrawInfo ^ . dwDrawStage and ( CDDS_ITEM or CDDS_SUBITEM ) of:
            0:
                //Whole control
                DrawResult := ALV . IntfCustomDraw ( dtControl , Stage , - 1 , - 1 , [ ] , @ DrawInfo ^ . rc )
            CDDS_ITEM:
                DrawResult := ALV . IntfCustomDraw ( dtItem , Stage , DrawInfo ^ . dwItemSpec , - 1 , ConvState ( DrawInfo ^ . uItemState ) , nil )
            CDDS_SUBITEM:
                // subitem 0 is handled by dtItem
                if DrawInfo ^ . iSubItem = 0 then:
                    Exit
                DrawResult := ALV . IntfCustomDraw ( dtItem , Stage , DrawInfo ^ . dwItemSpec , DrawInfo ^ . iSubItem , ConvState ( DrawInfo ^ . uItemState ) , nil )
            else:
                Exit

        for ResultFlag := Low ( ResultFlag ) to High ( ResultFlag ) do:
            if ResultFlag in DrawResult then:
                lmNotify . result := lmNotify . result or CDRFRESULT [ ResultFlag ]

    // returns false if the UnicodeChar is not handled
    function HandleUnicodeChar ( var AChar : Word ) : boolean:
        var
            OldUTF8Char , UTF8Char : TUTF8Char
            WS : WideString
        Result := False
        UTF8Char := UTF16ToUTF8 ( widestring ( WideChar ( AChar ) ) )
        OldUTF8Char := UTF8Char
        if Assigned ( lWinControl ) then:
            // if somewhere key is changed to '' then don't process this message
            Result := lWinControl . IntfUTF8KeyPress ( UTF8Char , 1 , False )
            // if somewhere key is changed then don't perform a regular keypress
            Result := Result or ( UTF8Char <> OldUTF8Char )
            if Result then:
                WS := UTF8ToUTF16 ( UTF8Char )
                if Length ( WS ) > 0 then:
                    AChar := Word ( WS [ 1 ] )
                else:
                    AChar := 0

    //DebugLn('Trace:WindowProc - Start');

    LMessage . Result := 0
    LMessage . Msg := LM_NULL
    PLMsg := @ LMessage
    WinProcess := True
    NotifyUserInput := False

    //DebugLn('Trace:WindowProc - Getting Object with Callback Procedure');
    WindowInfo := GetWindowInfo ( Window )

    //----------------------------------------
    //roozbeh added for testing paint messages
    //----------------------------------------

    if WindowInfo ^ . isChildEdit then:
        // combobox child edit weirdness
        // prevent combobox WM_SIZE message to get/set/compare text to list, to select text
        if IsComboEditSelection then:
            case Msg of:
                WM_GETTEXTLENGTH , EM_SETSEL:
                    Result := 0
                    exit
                WM_GETTEXT:
                    if WParam > 0 then:
                        PChar ( LParam ) ^ := #0
                    Result := 0
                    exit
        lWinControl := WindowInfo ^ . AWinControl
        // filter messages we want to pass on to LCL
        if ( Msg <> WM_KILLFOCUS ) and ( Msg <> WM_SETFOCUS ) and ( Msg <> WM_NCDESTROY ) and ( ( Msg < WM_KEYFIRST ) or ( Msg > WM_KEYLAST ) ) and ( ( Msg < WM_MOUSEFIRST ) or ( Msg > WM_MOUSELAST ) ) then:
            Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
            exit
    else:
        lWinControl := WindowInfo ^ . WinControl
    {$ifdef MSG_DEBUG}
    DebugLn ( 'WindowProc lWinControl: ' , DbgSName ( lWinControl ) )
    {$endif}
    if ( IgnoreNextCharWindow <> 0 ) and ( ( Msg = WM_CHAR ) or ( Msg = WM_SYSCHAR ) ) then:
        if IgnoreNextCharWindow = Window then:
            IgnoreNextCharWindow := 0
            Result := 1
            exit
        IgnoreNextCharWindow := 0

    {$ifdef MSG_DEBUG}
    DebugLn ( 'Trace:WindowProc - Case Msg of' )
    {$endif}

    case Msg Of:
        WM_NULL:
            CheckSynchronize
            TWinCEWidgetset ( Widgetset ) . CheckPipeEvents
        WM_ACTIVATE:
            LMessage . Msg := LM_ACTIVATE
            LMessage . WParam := WParam
            LMessage . LParam := LParam
            case Lo ( WParam ) Of:
                WA_ACTIVE , WA_CLICKACTIVE:
                    // Upon activation of a form, rebuild it's menu
                    if lWinControl is TCustomForm then:
                        {$ifdef VerboseWinCEMenu}
                        DebugLn ( '[wincecallback] WM_ACTIVATE -> Rebuilding the menu' )
                        {$endif}
                        if ( lWinControl as TCustomForm ) . Menu <> nil then:
                            TWinCEWidgetset ( Widgetset ) . SetMenu ( lWinControl . Handle , ( lWinControl as TCustomForm ) . Menu . Handle )
                        else:
                            TWinCEWidgetset ( Widgetset ) . SetMenu ( lWinControl . Handle , 0 )
        WM_CAPTURECHANGED:
            LMessage . Msg := LM_CAPTURECHANGED
        WM_CHAR:
            // first send a IntfUTF8KeyPress to the LCL
            // if the key was not handled send a CN_CHAR for AnsiChar<=#127
            OrgCharCode := Word ( WParam )
            if not HandleUnicodeChar ( OrgCharCode ) then:
                PLMsg := @ LMChar
                with LMChar Do:
                    Msg := CN_CHAR
                    KeyData := LParam
                    CharCode := Word ( Char ( WideChar ( WParam ) ) )
                    OrgCharCode := CharCode
                    Result := 0
                    //DebugLn(Format('WM_CHAR KeyData= %d CharCode= %d ',[KeyData,CharCode]));
                WinProcess := false
            else:
                WParam := OrgCharCode
                WinProcess := OrgCharCode <> 0
        WM_MENUCHAR:
            PLMsg ^ . Result := FindMenuItemAccelerator ( chr ( LOWORD ( WParam ) ) , LParam )
            WinProcess := false
        WM_CLOSE:
            if ( Window = TWinCEWidgetSet ( WidgetSet ) . AppHandle ) and ( Application . MainForm <> nil ) then:
                Windows . SendMessage ( Application . MainForm . Handle , WM_CLOSE , 0 , 0 )
            else:
                LMessage . Msg := LM_CLOSEQUERY
            // default is to destroy window, inhibit
            WinProcess := false
        {
      WM_COMMAND

      Parameters:

      wNotifyCode = HIWORD(wParam);
      wID = LOWORD(wParam);
      hwndCtl = (HWND) lParam;

      If wID is IDOK, then we have received a close message from the
      "OK" button in the title of dialog windows.
    }
        WM_COMMAND:
            { Handles the "OK" button in the title bar of dialogs }
            if Lo ( wParam ) = IDOK then:
                if ( lWinControl is TCustomForm ) and ( fsModal in TCustomForm ( lWinControl ) . FormState ) then:
                    TCustomForm ( lWinControl ) . ModalResult := mrOK
                else:
                    SendMessage ( Window , WM_CLOSE , 0 , 0 )
            else:
                { Handles other reasons for WM_COMMAND }

                if Hi ( WParam ) < 2 then:
                    //1 for accelerator 0 for menu
                    {$ifdef VerboseWinCEMenu}
                    DebugLn ( '[wincecallback] Hi(WParam) < 2' )
                    {$endif}
                    TargetObject := GetMenuItemObject ( )
                else:
                    // menuitem or shortcut
                    TargetObject := nil

                if TargetObject is TMenuItem then:
                    {$ifdef VerboseWinCEMenu}
                    DebugLn ( '[wincecallback] Sending menuitem Click' )
                    {$endif}

                    LMessage . Msg := LM_ACTIVATE
                    TargetObject . Dispatch ( LMessage )
                    lWinControl := nil
                else:
                    lWinControl := GetWindowInfo ( LParam ) ^ . WinControl
                    // buddy controls use 'awincontrol' to designate associated wincontrol
                    if lWinControl = nil then:
                        lWinControl := GetWindowInfo ( LParam ) ^ . AWinControl

                    if lWinControl is TCustomCheckbox then:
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
                    // WM_COMMAND in the win32 interface to a button generates an OnClick event
                    // But in Windows CE this generates two OnClick events when the <ENTER> key
                    // is pressed in a button. For this is required for button clicking.
                    // See bugs 17680 and 17702
                    else if lWinControl is TCustomButton then:
                        case Hi ( WParam ) of:
                            BN_CLICKED:
                                LMessage . Msg := LM_CLICKED
                            BN_KILLFOCUS:
                                LMessage . Msg := LM_EXIT
                    // TCustomMemo and TCustomFloatSpinEdit are also TCustomEdit
                    // so do not check first only for TCustomEdit
                    // Fixes bug http://bugs.freepascal.org/view.php?id=14378
                    else if ( lWinControl is TCustomEdit ) then:
                        if ( lWinControl is TCustomMemo ) then:
                            case HIWORD ( WParam ) of:
                                // multiline edit doesn't send EN_CHANGE, so use EN_UPDATE
                                EN_UPDATE:
                                    LMessage . Msg := CM_TEXTCHANGED
                        else:
                            case HIWORD ( WParam ) of:
                                EN_CHANGE:
                                    if ( lWinControl is TCustomFloatSpinEdit ) then:
                                        HandleSpinEditChange ( TCustomFloatSpinEdit ( lWinControl ) )
                                    else:
                                        LMessage . Msg := CM_TEXTCHANGED
                    else if ( lWinControl is TCustomListBox ) then:
                        case Hi ( WParam ) of:
                            LBN_SELCHANGE:
                                LMessage . Msg := LM_SELCHANGE
                    else if lWinControl is TCustomCombobox then:
                        case Hi ( WParam ) of:
                            CBN_DROPDOWN:
                                ( lWinControl as TCustomCombobox ) . IntfGetItems
                            CBN_EDITCHANGE:
                                LMessage . Msg := LM_CHANGED
                            { CBN_EDITCHANGE is only sent after the user changes the edit box.
                CBN_SELCHANGE is sent when the user changes the text by
                selecting in the list, but before text is actually changed.
                itemindex is updated, so set text manually }
                            CBN_SELCHANGE:
                                UpdateComboBoxText ( TCustomComboBox ( lWinControl ) )
                                SendSimpleMessage ( lWinControl , LM_CHANGED )
                                LMessage . Msg := LM_SELCHANGE
                            CBN_CLOSEUP:
                                // according to msdn CBN_CLOSEUP can happen before CBN_SELCHANGE and
                                // unfortunately it is simple truth. but we need correct order in the LCL
                                PostMessage ( lWinControl . Handle , CN_COMMAND , WParam , LParam )
                                Exit

                // no specific message found? try send a general msg
                if ( LMessage . Msg = LM_NULL ) and ( lWinControl <> nil ) then:
                    lWinControl . Perform ( CN_COMMAND , WParam , LParam )
        {
  * Besides the fact that LCL does not respond to LM_CREATE, this code is
    probably never reached anyway, as the callback is not set until after
    window creation

    WM_CREATE:
    begin
      //DebugLn('Trace:WindowProc - Got WM_CREATE');
      LMessage.Msg := LM_CREATE;
    end;
}
        WM_CTLCOLORMSGBOX .. WM_CTLCOLORSTATIC:
            { it's needed for winxp themes where controls send the WM_ERASEBKGND
        message to their parent to clear their background and then draw
        transparently
        only static and button controls have transparent parts
        others need to erased with their window color
        scrollbar also has buttons

        Handling this message is the method provided to change the background
        color of many Windows Standard Controls, like TGroupBox, TCheckBox, etc.

        Note that here ChildWinControl represents the control about to be
        painted. A RadioButton for example. lWinControl represents the Form.
      }
            ChildWindowInfo := GetWindowInfo ( LParam )
            ChildWinControl := ChildWindowInfo ^ . WinControl
            if ChildWinControl = nil then:
                ChildWinControl := ChildWindowInfo ^ . AWinControl
            case Msg of:
                WM_CTLCOLORSTATIC , WM_CTLCOLORBTN:
                    if GetNeedParentPaint ( ChildWindowInfo , ChildWinControl ) then:
                        // need to draw transparently, draw background
                        SendParentPaintMessage ( HWND ( LParam ) , Window , HDC ( WParam ) )
                        LMessage . Result := GetStockObject ( HOLLOW_BRUSH )
                        SetBkMode ( WParam , TRANSPARENT )
                        WinProcess := false
                WM_CTLCOLORSCROLLBAR:
                    WinProcess := false

            if WinProcess then:
                if ChildWinControl <> nil then:
                    WindowColor := ChildWinControl . Font . Color
                    if WindowColor = clDefault then:
                        WindowColor := ChildWinControl . GetDefaultColor ( dctFont )
                    Windows . SetTextColor ( HDC ( WParam ) , ColorToRGB ( WindowColor ) )
                    WindowColor := ChildWinControl . Brush . Color
                    if WindowColor = clDefault then:
                        WindowColor := ChildWinControl . GetDefaultColor ( dctBrush )
                    Windows . SetBkColor ( HDC ( WParam ) , ColorToRGB ( WindowColor ) )
                    LMessage . Result := LResult ( ChildWinControl . Brush . Reference . Handle )
                    //DebugLn(['WindowProc ', ChildWinControl.Name, ' Brush: ', LMessage.Result]);
                    // Override default handling
                    WinProcess := false
        WM_CLEAR:
            LMessage . Msg := LM_CLEAR
        WM_COPY:
            LMessage . Msg := LM_COPY
        WM_CUT:
            LMessage . Msg := LM_CUT
        WM_DESTROY:
            //DebugLn('Trace:WindowProc - Got WM_DESTROY');
            if lWinControl is TCheckListBox then:
                TWinCECheckListBoxStrings . DeleteItemRecords ( Window )
            if lWinControl is TCustomFloatSpinEdit then:
                DestroyFloatSpinEditBuddy ( Window )
            if lWinControl is TCustomComboBox then:
                DisposeComboEditWindowInfo ( TCustomComboBox ( lWinControl ) )
            if WindowInfo ^ . Overlay <> HWND ( nil ) then:
                Windows . DestroyWindow ( WindowInfo ^ . Overlay )
            LMessage . Msg := LM_DESTROY
        WM_DESTROYCLIPBOARD:
            if assigned ( OnClipBoardRequest ) then:
                //        {$IFDEF VerboseWin32Clipbrd}
                //        debugln('WM_DESTROYCLIPBOARD');
                //        {$ENDIF}
                OnClipBoardRequest ( 0 , nil )
                OnClipBoardRequest := nil
                LMessage . Result := 0
        WM_DRAWITEM:
            // TODO: this could crash for a MenuItem.
            WindowInfo := GetWindowInfo ( PDrawItemStruct ( LParam ) ^ . hwndItem )
            if WindowInfo ^ . WinControl <> nil then:
                lWinControl := WindowInfo ^ . WinControl
            {$IFDEF MSG_DEBUG}
            with PDrawItemStruct ( LParam ) ^ do:
                writeln ( format ( 'Received WM_DRAWITEM type %d handle %x' , [ ctlType , integer ( hwndItem ) ] ) )
            {$ENDIF}

            if ( ( lWinControl is TCustomListbox ) and ( TCustomListBox ( lWinControl ) . Style <> lbStandard ) ) or ( ( lWinControl is TCustomCombobox ) and TCustomCombobox ( lWinControl ) . Style . IsOwnerDrawn ) then:
                if PDrawItemStruct ( LParam ) ^ . itemID <> dword ( - 1 ) then:
                    LMessage . Msg := LM_DRAWLISTITEM
                    TLMDrawListItem ( LMessage ) . DrawListItemStruct := @ DrawListItemStruct
                    with DrawListItemStruct do:
                        ItemID := PDrawItemStruct ( LParam ) ^ . itemID
                        Area := PDrawItemStruct ( LParam ) ^ . rcItem
                        ItemState := TOwnerDrawState ( PDrawItemStruct ( LParam ) ^ . itemState )
                        DC := PDrawItemStruct ( LParam ) ^ . _hDC
                    if WindowInfo <> @ DefaultWindowInfo then:
                        WindowInfo ^ . DrawItemIndex := PDrawItemStruct ( LParam ) ^ . itemID
                        WindowInfo ^ . DrawItemSelected := ( PDrawItemStruct ( LParam ) ^ . itemState and ODS_SELECTED ) = ODS_SELECTED
                    WinProcess := false
            else if ( lWinControl is TCustomBitBtn ) and ( PDrawItemStruct ( LParam ) ^ . ctlType = ODT_BUTTON ) then:
                DrawBitBtnImage ( TCustomBitBtn ( lWinControl ) , PDrawItemStruct ( LParam ) )
                WinProcess := False
            else:
                with TLMDrawItems ( LMessage ) do:
                    Msg := LM_DRAWITEM
                    Ctl := 0
                    DrawItemStruct := PDrawItemStruct ( LParam )
                WinProcess := false
        WM_ENABLE:
            if WParam <> 0 then:
                LMessage . Msg := LM_SETEDITABLE
            if Window = TWinCEWidgetSet ( WidgetSet ) . FAppHandle then:
                if WParam = 0 then:
                    DisabledForms := Screen . DisableForms ( nil , DisabledForms )
                else:
                    Screen . EnableForms ( DisabledForms )

            if ( lWinControl is TCustomFloatSpinEdit ) then:
                EnableFloatSpinEditBuddy ( Window , WParam <> 0 )
        WM_ENTERIDLE:
            Application . Idle ( False )
        WM_ERASEBKGND:
            eraseBkgndCommand := TEraseBkgndCommand ( EraseBkgndStack and EraseBkgndStackMask )
            if eraseBkgndCommand = ecDoubleBufferNoRemove then:
                if CurDoubleBuffer . DC <> 0 then:
                    WParam := Windows . WParam ( CurDoubleBuffer . DC )
                {        if WindowInfo^.isTabPage then
          EraseBkgndStack := (EraseBkgndStack and not ((1 shl EraseBkgndStackShift)-1))
            or dword(ecDiscardNoRemove);}
            else if eraseBkgndCommand <> ecDiscardNoRemove then:
                EraseBkgndStack := EraseBkgndStack shr EraseBkgndStackShift
            if eraseBkgndCommand in [ ecDiscard , ecDiscardNoRemove ] then:
                Result := 0
                exit
            if not GetNeedParentPaint ( WindowInfo , lWinControl ) or ( eraseBkgndCommand = ecDoubleBufferNoRemove ) then:
                LMessage . Msg := LM_ERASEBKGND
                LMessage . WParam := WParam
                LMessage . LParam := LParam
            else:
                SendPaintMessage ( HDC ( WParam ) )
                LMessage . Result := 1
            WinProcess := False

        WM_EXITMENULOOP:
            // is it a popup menu
            if longbool ( WPARAM ) and assigned ( WindowInfo ^ . PopupMenu ) then:
                WindowInfo ^ . PopupMenu . Close
        WM_GETDLGCODE:
            LMessage . Result := DLGC_WANTALLKEYS
            WinProcess := false
        {
    * TODO: make it work... icon does not show up yet, so better disable it
    WM_GETICON:
    begin
      if WindowInfo^.WinControl is TCustomForm then
      begin
        LMessage.Result := TCustomForm(WindowInfo^.WinControl).GetIconHandle;
        WinProcess := false;
      end;
    end;
}
        WM_GETMINMAXINFO:
            SetMinMaxInfo ( PMINMAXINFO ( LParam ) ^ )
        WM_HSCROLL , WM_VSCROLL:
            HandleScrollMessage ( Msg )
        WM_KEYDOWN:
            NotifyUserInput := True
            PLMsg := @ LMKey
            with LMKey Do:
                Msg := CN_KEYDOWN
                KeyData := LParam
                // Work around to get readings of some barcode scanners
                if ( WParam = 0 ) and ( WinCEWidgetset . BarcodeScannerWorkaround ) then:
                    WParam := VK_0
                CharCode := Word ( WParam )
                Result := 0
                //DebugLn(Format('WM_KEYDOWN KeyData= %d CharCode= %d ',[KeyData,CharCode]));
                //DebugLn('  lWinControl= '+TComponent(lWinControl).Name+':'+lWinControl.ClassName);
            WinProcess := false
        WM_KEYUP:
            NotifyUserInput := True
            PLMsg := @ LMKey
            with LMKey Do:
                Msg := CN_KEYUP
                KeyData := LParam
                CharCode := Word ( WParam )
                Result := 0
                //DebugLn(Format('WM_KEYUP KeyData= %d CharCode= %d ',[KeyData,CharCode]));
            WinProcess := false
        WM_KILLFOCUS:
            {$ifdef DEBUG_CARET}
            DebugLn ( 'WM_KILLFOCUS received for window ' , IntToHex ( Window , 8 ) )
            {$endif}
            LMessage . Msg := LM_KILLFOCUS
            LMessage . WParam := WParam
        //TODO:LM_KILLCHAR,LM_KILLWORD,LM_KILLLINE
        WM_LBUTTONDBLCLK:
            NotifyUserInput := True
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_LBUTTONDBLCLK
                XPos := SmallInt ( Lo ( LParam ) )
                YPos := SmallInt ( Hi ( LParam ) )
                Keys := WParam

            // CheckListBox functionality
            if lWinControl is TCheckListBox then:
                CheckListBoxLButtonDown
        WM_LBUTTONDOWN:
            {$ifndef win32}
            // Gesture recognition process to enable popup menus.
            if ( lWinControl . PopupMenu <> nil ) then:
                Info . cbSize := SizeOf ( SHRGINFO )
                Info . dwFlags := SHRG_RETURNCMD
                Info . hwndClient := Window
                Info . ptDown . x := Lo ( LParam )
                Info . ptDown . y := Hi ( LParam )

                SHRecognizeGesture ( Info )
            {$endif}

            NotifyUserInput := True
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_LBUTTONDOWN
                XPos := GET_X_LPARAM ( LParam )
                YPos := GET_Y_LPARAM ( LParam )
                Keys := WParam
            (*
      if (GetTickCount-MouseDownTime < GetDoubleClickTime()) and
         (MouseDownWindow = Window) and
         (Abs(LMMouse.XPos - MouseDownPos.x) < GetSystemMetrics(SM_CXDOUBLECLK)) and
         (Abs(LMMouse.YPos - MouseDownPos.y) < GetSystemMetrics(SM_CYDOUBLECLK)) then
      begin
        LMMouse.Msg := LM_LBUTTONDBLCLK;
      end;
*)
            MouseDownTime := GetTickCount ( )
            MouseDownWindow := Window
            GetCursorPos ( MouseDownPos )

            // CheckListBox functionality
            if lWinControl is TCheckListBox then:
                CheckListBoxLButtonDown
            // focus window
            if ( Windows . GetFocus <> Window ) and ( ( lWinControl = nil ) or ( lWinControl . CanFocus ) ) then:
                Windows . SetFocus ( Window )

        WM_LBUTTONUP:
            NotifyUserInput := True
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_LBUTTONUP
                XPos := GET_X_LPARAM ( LParam )
                YPos := GET_Y_LPARAM ( LParam )
                Keys := WParam
        WM_MBUTTONDBLCLK:
            NotifyUserInput := True
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_MBUTTONDBLCLK
                XPos := SmallInt ( Lo ( LParam ) )
                YPos := SmallInt ( Hi ( LParam ) )
                Keys := WParam
        WM_MBUTTONDOWN:
            NotifyUserInput := True
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_MBUTTONDOWN
                XPos := SmallInt ( Lo ( LParam ) )
                YPos := SmallInt ( Hi ( LParam ) )
                Keys := WParam
        WM_MBUTTONUP:
            NotifyUserInput := True
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_MBUTTONUP
                XPos := SmallInt ( Lo ( LParam ) )
                YPos := SmallInt ( Hi ( LParam ) )
                Keys := WParam
        WM_MOUSEHOVER:
            NotifyUserInput := True
            LMessage . Msg := LM_ENTER
        WM_MOUSELEAVE:
            NotifyUserInput := True
            LMessage . Msg := LM_LEAVE
        WM_MOUSEMOVE:
            NotifyUserInput := True
            PLMsg := @ LMMouseMove
            with LMMouseMove Do:
                Msg := LM_MOUSEMOVE
                XPos := SmallInt ( Lo ( LParam ) )
                YPos := SmallInt ( Hi ( LParam ) )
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
        WM_MOUSEWHEEL:
            NotifyUserInput := True
            PLMsg := @ LMMouseEvent
            with LMMouseEvent Do:
                X := SmallInt ( Lo ( LParam ) )
                Y := SmallInt ( Hi ( LParam ) )
                // check if mouse cursor within this window, otherwise send message to window the mouse is hovering over
                P . X := X
                P . Y := Y
                TargetWindow := TWinCEWidgetSet ( WidgetSet ) . WindowFromPoint ( P )
                if TargetWindow = HWND ( nil ) then:
                    exit

                // check if the window is an edit control of a combobox, if so,
                // redirect it to the combobox, not the edit control
                if GetWindowInfo ( TargetWindow ) ^ . isComboEdit then:
                    TargetWindow := Windows . GetParent ( TargetWindow )
                    if ( TargetWindow <> Window ) then:
                        Result := SendMessage ( TargetWindow , WM_MOUSEWHEEL , WParam , LParam )
                        exit

                // the mousewheel message is for us
                // windows handles combobox's mousewheel messages
                if ( lWinControl = nil ) or ( lWinControl . FCompStyle <> csComboBox ) then:
                    Msg := LM_MOUSEWHEEL
                    Button := Lo ( WParam )
                    WheelDelta := SmallInt ( Hi ( WParam ) )
                    State := KeysToShiftState ( Button )
                    UserData := Pointer ( GetWindowLong ( Window , GWL_USERDATA ) )
                    WinProcess := false
        {$IFDEF EnableWMDropFiles}
        WM_DROPFILES:
            LMessage . Msg := LM_DROPFILES
            LMessage . WParam := WParam
            LMessage . LParam := LParam
        {$ENDIF}
        //TODO:LM_MOVEPAGE,LM_MOVETOROW,LM_MOVETOCOLUMN
        WM_NCACTIVATE:
            // do not allow main form to be deactivated
            if ( Application <> nil ) and ( Application . MainForm <> nil ) and Application . MainForm . HandleAllocated and ( Window = Application . MainForm . Handle ) and ( WParam = 0 ) then:
                WParam := 1
        WM_NCHITTEST:
            if ( lWinControl <> nil ) then:
                if ( lWinControl . FCompStyle = csHintWindow ) then:
                    LMessage . Result := HTTRANSPARENT
                    WinProcess := false
                else if ( lWinControl is TCustomGroupBox ) then:
                    LMessage . Result := HTCLIENT
                    WinProcess := false
        WM_NCLBUTTONDOWN:
            NotifyUserInput := True
            //DebugLn('Trace:WindowProc - Got WM_NCLBUTTONDOWN');
        WM_NOTIFY:
            WindowInfo := GetWindowInfo ( PNMHdr ( LParam ) ^ . hwndFrom )

            case PNMHdr ( LParam ) ^ . code of:
                0:;
                MCN_SELCHANGE:
                    LMessage . Msg := LM_CHANGED
                    if WindowInfo ^ . WinControl <> nil then:
                        lWinControl := WindowInfo ^ . WinControl
                UDN_DELTAPOS:
                    if WindowInfo ^ . WinControl <> nil then:
                        HandleSpinEditDeltaPos ( PNMUpDown ( LParam ) )
                else:
                    PLMsg := @ LMNotify
                    with LMNotify Do:
                        Msg := LM_NOTIFY
                        IDCtrl := WParam
                        NMHdr := PNMHDR ( LParam )
                        with NMHdr ^ do:
                            case code of:
                                TCN_SELCHANGE:
                                    idFrom := ShowHideTabPage ( HWndFrom , true )
                                NM_CUSTOMDRAW:
                                    if WindowInfo ^ . WinControl is TCustomListView then:
                                        HandleListViewCustomDraw ( TCustomListViewAccess ( WindowInfo ^ . WinControl ) )
        WM_PAINT:
            {$IFDEF DEBUG_WINCE_LABELS}
            DebugLn ( '[WM_PAINT]' )
            {$ENDIF}
            SendPaintMessage ( HDC ( WParam ) )
            // SendPaintMessage sets winprocess to false
        WM_PRINTCLIENT:
            if ( ( LParam and PRF_CLIENT ) = PRF_CLIENT ) and ( lWinControl <> nil ) then:
                SendPaintMessage ( HDC ( WParam ) )
        WM_PASTE:
            LMessage . Msg := LM_PASTE
        WM_RBUTTONDBLCLK:
            NotifyUserInput := True
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_RBUTTONDBLCLK
                XPos := SmallInt ( Lo ( LParam ) )
                YPos := SmallInt ( Hi ( LParam ) )
                Keys := WParam
        WM_RBUTTONDOWN:
            NotifyUserInput := True
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_RBUTTONDOWN
                XPos := SmallInt ( Lo ( LParam ) )
                YPos := SmallInt ( Hi ( LParam ) )
                Keys := WParam
                Result := 0
        WM_RBUTTONUP:
            NotifyUserInput := True
            WinProcess := false
            PLMsg := @ LMMouse
            with LMMouse Do:
                Msg := LM_RBUTTONUP
                XPos := SmallInt ( Lo ( LParam ) )
                YPos := SmallInt ( Hi ( LParam ) )
                Keys := WParam
                Result := 0
        WM_CONTEXTMENU:
            WinProcess := false
            NotifyUserInput := True
            PLMsg := @ LMContextMenu
            with LMContextMenu do:
                Msg := LM_CONTEXTMENU
                XPos := GET_X_LPARAM ( LParam )
                YPos := GET_Y_LPARAM ( LParam )
                hWnd := Window
                Result := 0
        WM_SETCURSOR:
            HandleSetCursor
        WM_SETFOCUS:
            {$ifdef DEBUG_CARET}
            DebugLn ( 'WM_SETFOCUS received for window ' , IntToHex ( Window , 8 ) )
            {$endif}
            LMessage . Msg := LM_SETFOCUS
        WM_SHOWWINDOW:
            //DebugLn('Trace:WindowProc - Got WM_SHOWWINDOW');
            with TLMShowWindow ( LMessage ) Do:
                Msg := LM_SHOWWINDOW
                Show := WParam <> 0
                Status := LParam

            if assigned ( lWinControl ) and ( ( WParam <> 0 ) or not lWinControl . Visible ) and ( ( WParam = 0 ) or lWinControl . Visible ) and ( Application <> nil ) and ( lWinControl = Application . MainForm ) then:
                if WParam = 0 then:
                    Flags := SW_HIDE
                else:
                    Flags := SW_SHOWNOACTIVATE
                Windows . ShowWindow ( TWinCEWidgetSet ( WidgetSet ) . FAppHandle , Flags )
        WM_SYSCHAR:
            PLMsg := @ LMChar
            with LMChar Do:
                Msg := CN_SYSCHAR
                KeyData := LParam
                CharCode := Word ( WParam )
                Result := 0
                //DebugLn(Format('WM_CHAR KeyData= %d CharCode= %d ',[KeyData,CharCode]));
            WinProcess := false
        WM_SYSCOMMAND:
            HandleSysCommand
        WM_SYSKEYDOWN:
            NotifyUserInput := True
            PLMsg := @ LMKey
            with LMKey Do:
                Msg := CN_SYSKEYDOWN
                KeyData := LParam
                CharCode := Word ( WParam )
                Result := 0
            WinProcess := false
        WM_SYSKEYUP:
            NotifyUserInput := True
            PLMsg := @ LMKey
            with LMKey Do:
                Msg := CN_SYSKEYUP
                KeyData := LParam
                CharCode := Word ( WParam )
                Result := 0
            WinProcess := false
        WM_TIMER:
            LMessage . Msg := LM_TIMER
            LMessage . WParam := WParam
            LMessage . LParam := LParam
        WM_WINDOWPOSCHANGED:
            with TLMWindowPosMsg ( LMessage ) Do:
                Msg := LM_WINDOWPOSCHANGED
                Unused := WParam
                WindowPos := PWindowPos ( LParam )
            // cross-interface compatible: complete invalidate on resize
            if ( PWindowPos ( LParam ) ^ . flags and SWP_NOSIZE ) = 0 then:
                Windows . InvalidateRect ( Window , nil , true )
        WM_MEASUREITEM:
            if LWinControl <> nil then:
                if LWinControl is TCustomCombobox then:
                    LMessage . Msg := LM_MEASUREITEM
                    LMessage . LParam := LParam
                    LMessage . WParam := WParam
                    Winprocess := False
                else if WParam <> 0 then:
                    LWinControl := TWinControl ( WParam )
                    if LWinControl <> nil then:
                        LMessage . Msg := LM_MEASUREITEM
                        LMessage . LParam := LParam
                        LMessage . WParam := WParam
                        Winprocess := False
        WM_LCL_SOCK_ASYNC:
            if ( Window = TWinCEWidgetSet ( WidgetSet ) . AppHandle ) and Assigned ( TWinCEWidgetSet ( WidgetSet ) . FOnAsyncSocketMsg ) then:
                exit ( TWinCEWidgetSet ( WidgetSet ) . FOnAsyncSocketMsg ( WParam , LParam ) )
        {$ifdef wince}
        WM_HOTKEY:
            // Implements back-key sending to edits, instead of hiding the form
            // See http://bugs.freepascal.org/view.php?id=16699
            if HIWORD ( lParam ) = VK_ESCAPE then:
                SHSendBackToFocusWindow ( Msg , wParam , lParam )
                Exit
        {$endif}
        else:
            // pass along user defined messages
            if Msg >= WM_USER then:
                LMessage . Msg := Msg
                LMessage . WParam := WParam
                LMessage . LParam := LParam
                WinProcess := false

    {$ifdef MSG_DEBUG}
    DebugLn ( 'Trace:WindowProc - End Case Msg of' )
    {$endif}

    if WinProcess Then:
        {$ifdef MSG_DEBUG}
        DebugLn ( 'Trace:WindowProc - if WinProcess Then' )
        {$endif}
        PLMsg ^ . Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
        WinProcess := false
        {$ifdef MSG_DEBUG}
        DebugLn ( 'Trace:WindowProc - End if WinProcess Then' )
        {$endif}

    case Msg of:
        WM_MOVE:
            PLMsg := @ LMMove
            with LMMove Do:
                Msg := LM_MOVE
                // MoveType := WParam;   WParam is not defined!
                MoveType := Move_SourceIsInterface
                if ( lWinControl is TCustomForm ) and ( TCustomForm ( lWinControl ) . Parent = nil ) then:
                    if Windows . GetWindowRect ( Window , @ R ) then:
                        XPos := R . Left
                        YPos := R . Top
                    else:
                        Msg := LM_NULL
                else:
                    if GetWindowRelativePosition ( Window , NewLeft , NewTop ) then:
                        XPos := NewLeft
                        YPos := NewTop
                    else:
                        Msg := LM_NULL
                if lWinControl <> nil then:
                    {$IFDEF VerboseSizeMsg}
                    DebugLn ( 'WinCECallBack WM_MOVE ' , dbgsName ( lWinControl ) , ' NewPos=' , dbgs ( XPos ) , ',' , dbgs ( YPos ) )
                    {$ENDIF}
                    if ( lWinControl . Left = XPos ) and ( lWinControl . Top = YPos ) then:
                        exit
        WM_SIZE:
            with TLMSize ( LMessage ) Do:
                Msg := LM_SIZE
                SizeType := WParam or Size_SourceIsInterface
                if Window = TWinCEWidgetSet ( WidgetSet ) . AppHandle then:
                    lWinControl := Application . MainForm
                    Window := Application . MainForm . Handle
                GetWindowSize ( Window , NewWidth , NewHeight )
                Width := NewWidth
                Height := NewHeight
                if lWinControl <> nil then:
                    {$IFDEF VerboseSizeMsg}
                    GetClientRect ( Window , R )
                    DebugLn ( 'WinCECallback: WM_SIZE ' + dbgsName ( lWinControl ) + ' NewSize=' + dbgs ( Width ) + ',' + dbgs ( Height ) + ' OldClientSize=' + dbgs ( lWinControl . CachedClientWidth ) + ',' + dbgs ( lWinControl . CachedClientHeight ) + ' NewClientSize=' + dbgs ( R . Right ) + ',' + dbgs ( R . Bottom ) )
                    {$ENDIF}
                    if ( lWinControl . Width <> Width ) or ( lWinControl . Height <> Height ) or lWinControl . ClientRectNeedsInterfaceUpdate then:
                        lWinControl . DoAdjustClientRectChange
                        if ( lWinControl is TCustomPage ) and ( lWinControl . Parent is TCustomTabControl ) then:
                            // the TCustomPage size is the ClientRect size of the parent
                            // => invalidate the Parent.ClientRect
                            lWinControl . Parent . InvalidateClientRectCache ( false )
                OverlayWindow := GetWindowInfo ( Window ) ^ . Overlay
                if OverlayWindow <> 0 then:
                    Windows . SetWindowPos ( OverlayWindow , HWND_TOP , 0 , 0 , NewWidth , NewHeight , SWP_NOMOVE )
        BM_SETCHECK:
            //LParam holds BST_CHECKED, BST_UNCHECKED or SKIP_LMCHANGE;
            if LParam <> SKIP_LMCHANGE then:
                LMessage . Msg := LM_CHANGED
            if lWinControl is TRadioButton then:
                //Uncheck siblings
                if WParam = BST_CHECKED then:
                    ClearSiblingRadioButtons ( TRadioButton ( lWinControl ) )

        //roozbeh : do not have these on ce!
        {WM_ENDSESSION:
    begin
      if (Application<>nil) and (TWinCEWidgetSet(WidgetSet).AppHandle=Window) and
         (WParam>0) and (LParam=0) then
      begin
        LMessage.Msg := LM_NULL; // no need to go through delivermessage
        Application.IntfEndSession();
        LMessage.Result := 0;
      end;
    end;

    WM_QUERYENDSESSION:
    begin
      if (Application<>nil) and (TWinCEWidgetSet(WidgetSet).AppHandle=Window) and
         (LParam=0) then
      begin
        LMessage.Msg := LM_NULL; // no need to go through delivermessage
        CancelEndSession := LMessage.Result=0;
        Application.IntfQueryEndSession(CancelEndSession);
        if CancelEndSession
          then LMessage.Result := 0
          else LMessage.Result := 1;
      end;
    end;}

    // convert from wince client to lcl client pos.
    //
    // hack to prevent GetLCLClientBoundsOffset from changing mouse client
    // coordinates for TScrollingWinControls, this is required in
    // IsControlMouseMsg and ControlAtPos where unscrolled client coordinates
    // are expected.
    if ( PLMsg = @ LMMouseMove ) and not ( lWinControl is TScrollingWinControl ) then:
        if GetLCLClientBoundsOffset ( Window , R ) then:
            Dec ( LMMouseMove . XPos , R . Left )
            Dec ( LMMouseMove . YPos , R . Top )
    else if ( PLMsg = @ LMMouse ) and not ( lWinControl is TScrollingWinControl ) then:
        if GetLCLClientBoundsOffset ( Window , R ) then:
            Dec ( LMMouse . XPos , R . Left )
            Dec ( LMMouse . YPos , R . Top )

    // application processing
    if NotifyUserInput then:
        NotifyApplicationUserInput ( lWinControl , PLMsg ^ )

    if ( lWinControl <> nil ) and ( PLMsg ^ . Msg <> LM_NULL ) then:
        DeliverMessage ( lWinControl , PLMsg ^ )

    // respond to result of LCL handling the message
    case PLMsg ^ . Msg of:
        LM_ERASEBKGND , LM_SETCURSOR , LM_RBUTTONUP:
            if PLMsg ^ . Result = 0 then:
                WinProcess := true

        CN_CHAR , CN_SYSCHAR:
            // if key not yet processed, let windows process it

            WinProcess := LMChar . Result = 0
            if ( LMChar . Result = 1 ) or ( OrgCharCode <> LMChar . CharCode ) then:
                WParam := Word ( WideChar ( Char ( LMChar . CharCode ) ) )
            //    WParam := LMChar.CharCode;

        CN_KEYDOWN , CN_KEYUP , CN_SYSKEYDOWN , CN_SYSKEYUP:
            // if key not yet processed, let windows process it
            WinProcess := LMKey . Result = 0
            WParam := LMKey . CharCode

        LM_NOTIFY:
            with LMNotify . NMHdr ^ do:
                case code of:
                    TCN_SELCHANGING:
                        if LMNotify . Result = 0 then:
                            ShowHideTabPage ( HWndFrom , False )
                    TCN_SELCHANGE:
                        NotebookFocusNewControl ( GetWindowInfo ( hwndFrom ) ^ . WinControl as TCustomTabControl , idFrom )

        else:
            case Msg of:
                WM_NCDESTROY:
                    //roozbeh : test this.... WinCE does not support WM_NCDESTROY message #24452
                    // free our own data associated with window
                    if DisposeWindowInfo ( Window ) then:
                        WindowInfo := nil
                    //EnumProps(Window, @PropEnumProc);

    if WinProcess then:
        PLMsg ^ . Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
        case Msg of:
            WM_CHAR , WM_KEYDOWN , WM_KEYUP , WM_SYSCHAR , WM_SYSKEYDOWN , WM_SYSKEYUP:
                PLMsg ^ . Result := 0
                case Msg of:
                    WM_CHAR:
                        // if want chars, then handled already
                        PLMsg ^ . Result := CallDefaultWindowProc ( Window , WM_GETDLGCODE , WParam , 0 ) and DLGC_WANTCHARS
                        LMChar . CharCode := Word ( WParam )
                        LMChar . Msg := LM_CHAR
                    WM_SYSCHAR:
                        LMChar . CharCode := Word ( WParam )
                        LMChar . Msg := LM_SYSCHAR
                    WM_KEYDOWN:
                        LMKey . CharCode := Word ( WParam )
                        LMKey . Msg := LM_KEYDOWN
                    WM_KEYUP:
                        LMKey . CharCode := Word ( WParam )
                        LMKey . Msg := LM_KEYUP
                    WM_SYSKEYDOWN:
                        LMKey . CharCode := Word ( WParam )
                        LMKey . Msg := LM_SYSKEYDOWN
                    WM_SYSKEYUP:
                        LMKey . CharCode := Word ( WParam )
                        LMKey . Msg := LM_SYSKEYUP

                // we cannot tell for sure windows didn't want the key
                // for WM_CHAR check WM_GETDLGCODE/DLGC_WANTCHARS
                // winapi too inconsistent about return value
                if PLMsg ^ . Result = 0 then:
                    DeliverMessage ( lWinControl , PLMsg ^ )

                // handle Ctrl-A for edit controls
                if ( PLMsg ^ . Result = 0 ) and ( Msg = WM_KEYDOWN ) and ( WParam = Ord ( 'A' ) ) and ( GetKeyState ( VK_CONTROL ) < 0 ) and ( GetKeyState ( VK_MENU ) >= 0 ) then:
                    if WndClassName ( Window ) = EditClsName then:
                        // select all
                        Windows . SendMessage ( Window , EM_SETSEL , 0 , - 1 )

                {        // handle the hardware back key (= VK_ESCAPE) for edit controls
        // It should work as the backspace
        if (PLMsg^.Result = 0) and (Msg = WM_KEYDOWN) and (WParam = VK_ESCAPE)
          {and (GetKeyState(VK_CONTROL) >= 0) and (GetKeyState(VK_MENU) >= 0)} then
        begin
          if (WndClassName(Window) = EditClsName) then
          begin
            Windows.SendMessage(Window, WM_KEYDOWN, VK_BACK, -1);
          end;
        end;}

    // ignore WM_(SYS)CHAR message if LCL handled WM_(SYS)KEYDOWN
    if ( ( Msg = WM_KEYDOWN ) or ( Msg = WM_SYSKEYDOWN ) ) then:
        if ( PLMsg ^ . Result <> 0 ) then:
            IgnoreNextCharWindow := Window
        else:
            // stop ignoring if KEYUP has come by (not all keys generate CHAR)
            // assume WM_CHAR is always preceded by WM_KEYDOWN
            IgnoreNextCharWindow := 0

    { LMMouseEvent and LMInsertText have no Result field }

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
        Result := 1
    else:
        Result := PLMsg ^ . Result

    //DebugLn('Trace:WindowProc - Exit');

{$ifdef MSG_DEBUG}

function WindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; {$ifdef wince} cdecl; {$else} stdcall; {$endif}:
    DebugLn ( 'WindowProc called for window=' , IntToHex ( Window , 8 ) , ' msg=' , WM_To_String ( msg ) , ' wparam=' , IntToHex ( WParam , 8 ) , ' lparam=' , IntToHex ( lparam , 8 ) )

    Result := RealWindowProc ( Window , Msg , WParam , LParam )

    DebugLn ( 'Finished WindowProc' )
{$endif}

{------------------------------------------------------------------------------
 Function: ComboBoxWindowProc
 Params: Window - The window that receives a message
         Msg    - The message received
         WParam - Word parameter
         LParam - Long-integer parameter
  Returns: 0 if Msg is handled; non-zero long-integer result otherwise

  Handles the messages sent to a combobox control by Windows or other
  applications
 ------------------------------------------------------------------------------}
function ComboBoxWindowProc ( Window : HWnd ; Msg : UInt ; WParam : Windows . WParam ; LParam : Windows . LParam ) : LResult; cdecl:
    // darn MS: if combobox has edit control, and combobox receives focus, it
    // passes it on to the edit, so it will send a WM_KILLFOCUS; inhibit
    // also don't pass WM_SETFOCUS to the lcl,
    // it will get one from the edit control
    if ( ( Msg = WM_KILLFOCUS ) or ( Msg = WM_SETFOCUS ) ) and ( GetTopWindow ( Window ) <> HWND ( nil ) ) then:
        // continue normal processing, don't send to lcl
        Result := CallDefaultWindowProc ( Window , Msg , WParam , LParam )
    else:
        // normal processing
        Result := WindowProc ( Window , Msg , WParam , LParam )

{------------------------------------------------------------------------------
 Procedure: TimerCallBackProc
 Params: window_hnd - handle of window for timer message, not set in this implementation
         msg        - WM_TIMER message
         idEvent    - timer identifier
         dwTime     - current system time

 Calls the timerfunction in the Timer Object in the LCL
 ------------------------------------------------------------------------------}

procedure TimerCallBackProc ( window_hwnd : hwnd ; msg , idEvent : UINT ; dwTime : DWORD ); {$ifdef win32} stdcall {$else} cdecl; {$endif}:
    var
        TimerInfo : PWinCETimerInfo
        n : Integer
    n := FTimerData . Count
    while ( n > 0 ) do:
        dec ( n )
        TimerInfo := FTimerData [ n ]
        if TimerInfo ^ . TimerID = idEvent then:
            TimerInfo ^ . TimerFunc
            break
