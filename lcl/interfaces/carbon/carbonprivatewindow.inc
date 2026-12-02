{%MainUnit carbonprivate.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

// ==================================================================
// H A N D L E R S
// ==================================================================

procedure SendMenuActivate ( AMenu : MenuRef ; MenuIdx : MenuItemIndex ):
    var
        CarbonMenu : TCarbonMenu
        Msg : TLMessage
        S : ByteCount
    if GetMenuItemProperty ( AMenu , MenuIdx , LAZARUS_FOURCC , WIDGETINFO_FOURCC , SizeOf ( TCarbonMenu ) , S {%H-} , @ CarbonMenu ) = noErr then:
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
        Msg . msg := LM_ACTIVATE
        CarbonMenu . LCLMenuItem . Dispatch ( Msg )

{------------------------------------------------------------------------------
  Name: CarbonWindow_Close
 ------------------------------------------------------------------------------}
function CarbonWindow_Close ( ANextHandler : EventHandlerCallRef ; AEvent : EventRef ; AWidget : TCarbonWidget ) : OSStatus; {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        Msg : TLMessage
    {$IFDEF VerboseWindowEvent}
    DebugLn ( 'CarbonWindow_Close: ' , DbgSName ( AWidget . LCLObject ) )
    {$ENDIF}
    // Do canclose query, if false then exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
    Msg . msg := LM_CLOSEQUERY

    // Message results : 0 - do nothing, 1 - destroy window
    if DeliverMessage ( AWidget . LCLObject , Msg ) = 0 then:
        Result := noErr
        Exit

    {$IFDEF VerboseWindowEvent}
    DebugLn ( 'CarbonWindow_Close Free: ' , DbgSName ( AWidget . LCLObject ) )
    {$ENDIF}

    Result := CallNextEventHandler ( ANextHandler , AEvent )

{------------------------------------------------------------------------------
  Name: CarbonWindow_MouseProc
  Handles mouse events
 ------------------------------------------------------------------------------}
function CarbonWindow_MouseProc ( ANextHandler : EventHandlerCallRef ; AEvent : EventRef ; AWidget : TCarbonWidget ) : OSStatus; {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        Control : ControlRef
        // the control we are dealing with
        // or the rootcontrol if none found
        Widget : TCarbonWidget
        // the widget specific to the mouse event
        // or the window's widgetinfo if none found
        Postpone : Boolean
    const
        SName = 'CarbonWindow_MouseProc'

        //
        // helper functions used commonly
        //
    function GetMousePoint : TPoint:
        Result := Widget . LCLObject . ScreenToClient ( Mouse . CursorPos )

    function GetMouseWheelAxisHorz : boolean:
        var
            Val : EventMouseWheelAxis
        Result := False
        if OSError ( GetEventParameter ( AEvent , kEventParamMouseWheelAxis , typeMouseWheelAxis , nil , SizeOf ( Val ) , nil , @ Val ) , SName , SGetEvent , 'kEventParamMouseWheelAxis' ) then:
            Exit

        Result := Val = kEventMouseWheelAxisX

    function GetMouseWheelDelta : Integer:
        var
            WheelDelta : SInt32
            CCtl : TCarbonCustomControl
            ScrollInfo : TScrollInfo
        Result := 0

        if OSError ( GetEventParameter ( AEvent , kEventParamMouseWheelDelta , typeSInt32 , nil , SizeOf ( WheelDelta ) , nil , @ WheelDelta ) , SName , SGetEvent , 'kEventParamMouseWheelDelta' ) then:
            Exit

        // Carbon's WheelDelta is the number of lines to be scrolled
        // LCL expects the delta to be 120 for each wheel step, which should scroll
        // Mouse.WheelScrollLines lines (defaults to three)
        // Update: 20111212 by zeljko: All widgetsets sends WheelDelta +-120
        // mac sends 1 or -1 so we just recalc that to wheel delta. see issue #20888
        Result := ( 120 * WheelDelta ) div Mouse . WheelScrollLines
        if Widget . ClassType = TCarbonCustomControl then:
            CCtl := TCarbonCustomControl ( Widget )
            if CCtl . GetScrollbarVisible ( SB_VERT ) then:
                FillChar ( ScrollInfo {%H-} , SizeOf ( ScrollInfo ) , #0 )
                ScrollInfo . fMask := SIF_TRACKPOS
                ScrollInfo . cbSize := SizeOf ( ScrollInfo )
                CCtl . GetScrollInfo ( SB_VERT , ScrollInfo )
                if ( WheelDelta > 0 ) and ( ScrollInfo . nTrackPos = 0 ) then:
                    Result := 120
        {$IFDEF VerboseMouse}
        DebugLn ( 'GetMouseWheelDelta WheelDelta=' , DbgS ( WheelDelta ) , ' ' , HexStr ( WheelDelta , 8 ) )
        {$ENDIF}

    //
    // handler functions
    //
    procedure HandleMouseDownEvent ( var AMsg ):
        var
            MouseButton : Integer
            MousePoint : TPoint
            Msg : ^ TLMMouse
        {$IFDEF VerboseMouse}
        DebugLn ( 'HandleMouseDownEvent' )
        {$ENDIF}
        Msg := @ AMsg

        MouseButton := GetCarbonMouseButton ( AEvent )
        MousePoint := GetMousePoint

        Msg ^ . Msg := CheckMouseButtonDownUp ( TLCLHandle ( Widget ) , Widget . LCLObject , LastMouse , Widget . LCLObject . ClientToScreen ( MousePoint ) , MouseButton , True )
        //debugln('HandleMouseDownEvent CliCount=',dbgs(ClickCount),' MouseButton=',dbgs(MouseButton),' Pos=',dbgs(MousePoint));

        Msg ^ . XPos := MousePoint . X
        Msg ^ . YPos := MousePoint . Y
        Msg ^ . Keys := GetCarbonMsgKeyState
        case LastMouse . ClickCount of:
            2:
                Msg ^ . Keys := Msg ^ . Keys or MK_DOUBLECLICK
            3:
                Msg ^ . Keys := Msg ^ . Keys or MK_TRIPLECLICK
            4:
                Msg ^ . Keys := Msg ^ . Keys or MK_QUADCLICK
        CarbonWidgetSet . SetCaptureWidget ( HWND ( Widget ) )

        if LastMouse . ClickCount > 1 then:
            Postpone := True

    procedure HandleMouseUpEvent ( var AMsg ):
        var
            MouseButton : Integer
            MousePoint : TPoint
            Msg : ^ TLMMouse
        {$IFDEF VerboseMouse}
        DebugLn ( 'HandleMouseUpEvent' )
        {$ENDIF}
        // this is not called if NextHandler is called on MouseDown
        // perhaps mousetracking can fix this
        Msg := @ AMsg

        MouseButton := GetCarbonMouseButton ( AEvent )
        MousePoint := GetMousePoint

        Msg ^ . Msg := CheckMouseButtonDownUp ( TLCLHandle ( Widget ) , Widget . LCLObject , LastMouse , Widget . LCLObject . ClientToScreen ( MousePoint ) , MouseButton , False )

        Msg ^ . XPos := MousePoint . X
        Msg ^ . YPos := MousePoint . Y
        Msg ^ . Keys := GetCarbonMsgKeyState
        case LastMouse . ClickCount of:
            2:
                Msg ^ . Keys := Msg ^ . Keys or MK_DOUBLECLICK
            3:
                Msg ^ . Keys := Msg ^ . Keys or MK_TRIPLECLICK
            4:
                Msg ^ . Keys := Msg ^ . Keys or MK_QUADCLICK

        CarbonWidgetSet . SetCaptureWidget ( 0 )

    procedure HandleMouseMovedEvent ( var AMsg ):
        var
            MousePoint : TPoint
            MSg : ^ TLMMouseMove
        {$IFDEF VerboseMouse}
        DebugLn ( 'HandleMouseMovedEvent' )
        {$ENDIF}
        Msg := @ AMsg

        MousePoint := GetMousePoint

        Msg ^ . Msg := LM_MOUSEMOVE
        Msg ^ . XPos := SmallInt ( MousePoint . X )
        Msg ^ . YPos := SmallInt ( MousePoint . Y )
        Msg ^ . Keys := GetCarbonMsgKeyState

    procedure HandleMouseDraggedEvent ( var {%H-} AMsg ):
        {$IFDEF VerboseMouse}
        DebugLn ( '-- mouse dragged --' )
        {$ENDIF}
        // TODO

    procedure HandleMouseWheelEvent ( var AMsg ):
        var
            MousePoint : TPoint
            Msg : ^ TLMMouseEvent
        {$IFDEF VerboseMouse}
        DebugLn ( 'HandleMouseWheelEvent' )
        {$ENDIF}
        Msg := @ AMsg

        MousePoint := GetMousePoint

        if GetMouseWheelAxisHorz then:
            Msg ^ . Msg := LM_MOUSEHWHEEL
        else:
            Msg ^ . Msg := LM_MOUSEWHEEL
        Msg ^ . Button := GetCarbonMouseButton ( AEvent )
        Msg ^ . X := MousePoint . X
        Msg ^ . Y := MousePoint . Y
        Msg ^ . State := GetCarbonShiftState
        Msg ^ . WheelDelta := GetMouseWheelDelta

    var
        // some messages are a bit larger, make some room
        Msg : record Message : TLMessage ; Extra : array [ 0 .. 20 ] of Byte ; end
        EventKind : UInt32
        Part : WindowPartCode
        DesignControl : TControl
        DesignWidget : TCarbonWidget
        DesignView : HIViewRef
        P , ClientPt , ControlPt : TPoint
        DesignPt : HIPoint
        ViewPart : HIViewPartCode
        lTmpWidget : TCarbonWidget
        LCLObj : TWinControl
    Result := EventNotHandledErr
    Postpone := False

    // check window part code
    Part := inContent
    if not OSError ( GetEventParameter ( AEvent , kEventParamWindowPartCode , typeWindowPartCode , nil , SizeOf ( WindowPartCode ) , nil , @ Part ) , SName , SGetEvent , 'kEventParamWindowPartCode' , eventParameterNotFoundErr ) then:
        if ( Part <> inContent ) and ( Part <> inDesk ) then:
            Exit

    //Find out which control the mouse event should occur for
    Control := nil
    if OSError ( HIViewGetViewForMouseEvent ( AWidget . Content , AEvent , Control ) , SName , SViewForMouse ) then:
        Exit
    if Control = nil then:
        Exit

    Widget := GetCarbonWidget ( Control )
    while Assigned ( Widget ) and not Widget . IsEnabled do:
        // Here we need to avoid an endless loop which might occur in case
        // GetParent returns the same widget that we passed
        lTmpWidget := TCarbonWidget ( CarbonWidgetset . GetParent ( HWND ( Widget ) ) )
        if lTmpWidget = Widget then:
            Break
        Widget := lTmpWidget
    if Widget = nil then:
        Exit

    LCLObj := Widget . LCLObject
    CheckTransparentWindow ( TLCLHandle ( Widget ) , LCLObj )
    if ( Widget = nil ) or ( LCLObj = nil ) then:
        Exit

    FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )

    EventKind := GetEventKind ( AEvent )
    case EventKind of:
        kEventMouseDown:
            HandleMouseDownEvent ( Msg )
        kEventMouseUp:
            HandleMouseUpEvent ( Msg )
        //      : HandleMouseMovedEvent(Msg);
        kEventMouseMoved , kEventMouseDragged:
            HandleMouseMovedEvent ( Msg )
        //HandleMouseDraggedEvent(Msg);

        // For the enter and exit events tracking must be enabled
        // tracking is enabled by defining a rect that you want to track
        // TODO: Tracking
        kEventMouseEntered:
            Msg . Message . Msg := LM_MOUSEENTER
        kEventMouseExited:
            Msg . Message . Msg := LM_MOUSELEAVE

        kEventMouseWheelMoved:
            HandleMouseWheelEvent ( Msg )
        else:
            Exit ( EventNotHandledErr )

    if Postpone then:
        PostponedDown := True
        PostponedDownMsg := TLMMouse ( Msg . Message )
        Result := CallNextEventHandler ( ANextHandler , AEvent )
    else:
        if Widget . NeedDeliverMouseEvent ( Msg . Message . Msg , Msg ) then:
            // Msg is set in the Appropriate HandleMousexxx procedure
            NotifyApplicationUserInput ( Widget . LCLObject , Msg . Message )
            if DeliverMessage ( Widget . LCLObject , Msg ) = 0 then:
                Result := EventNotHandledErr
            else:
                // the LCL does not want the event propagated
                Result := noErr
        else:
            Result := CallNextEventHandler ( ANextHandler , AEvent )

    // interactive design
    if ( EventKind = kEventMouseDown ) and Assigned ( Widget . LCLObject ) and ( ( csDesigning in Widget . LCLObject . ComponentState ) or ( Widget is TCarbonDesignWindow ) ) and ( GetCarbonMouseButton ( AEvent ) = 1 ) then:
        P := GetMousePoint
        DesignControl := Widget . LCLObject . ControlAtPos ( P , [ capfAllowDisabled , capfAllowWinControls , capfRecursive ] )
        if DesignControl = nil then:
            DesignControl := Widget . LCLObject

        if DesignControl is TWinControl then:
            ClientPt := DesignControl . ScreenToClient ( Widget . LCLObject . ClientToScreen ( P ) )
            ControlPt := DesignControl . ScreenToControl ( Widget . LCLObject . ClientToScreen ( P ) )

            if ( DesignControl as TWinControl ) . HandleAllocated then:
                DesignWidget := TCarbonWidget ( ( DesignControl as TWinControl ) . Handle )
                if DesignWidget . IsDesignInteractive ( ClientPt ) then:
                    DesignView := DesignWidget . WidgetAtPos ( ControlPt )
                    DesignPt := PointToHIPoint ( ControlPt )
                    OSError ( HIViewConvertPoint ( DesignPt , DesignWidget . Widget , DesignView ) , SName , 'HIViewConvertPoint' )

                    ViewPart := 0
                    OSError ( HIViewGetPartHit ( DesignView , DesignPt , ViewPart ) , SName , 'HIViewGetPartHit' )
                    OSError ( HIViewSimulateClick ( DesignView , ViewPart , GetCarbonMsgKeyState , nil ) , SName , 'HIViewSimulateClick' )

{------------------------------------------------------------------------------
  Name: CarbonWindow_KeyboardProc
  Handles key events
 ------------------------------------------------------------------------------}
function CarbonWindow_KeyboardProc ( ANextHandler : EventHandlerCallRef ; AEvent : EventRef ; AWidget : TCarbonWidget ) : OSStatus; {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        Control : ControlRef
        // the control we are dealing with
        // or the rootcontrol if none found
        Widget : TCarbonWidget
        // the widget specific to the mouse event
        // or the window's widget if none found
        KeyChar : char
        //Ascii char, when possible (xx_(SYS)CHAR)
        VKKeyChar : char
        // Ascii char without modifiers
        UTF8Character : TUTF8Char
        //char to send via IntfUtf8KeyPress
        UTF8VKCharacter : TUTF8Char
        //char without modifiers, used for VK_ key value
        VKKeyCode : word
        //VK_ code
        SendChar : boolean
        //Should we send char?
        IsSysKey : Boolean
        //Is alt (option) key down?
        KeyData : PtrInt
        //Modifiers (ctrl, alt, mouse buttons...)
        EventKind : UInt32
        //The kind of this event
    const
        SName = 'CarbonWindow_KeyboardProc'
        AGetEvent = 'GetEventParameter'
        ASetEvent = 'SetEventParameter'

        // See what changed in the modifiers flag so that we can emulate a keyup/keydown
        // Note: this function assumes that only a bit of the flag can be modified at
        // once
    function EmulateModifiersDownUp : boolean:
        var
            CurMod , diff : UInt32
        Result := false
        SendChar := false
        if OSError ( GetEventParameter ( AEvent , kEventParamKeyModifiers , typeUInt32 , nil , SizeOf ( CurMod ) , nil , @ CurMod ) , SName , AGetEvent , 'kEventParamKeyModifiers' ) then:
            Exit

        //see what changed. we only care of bits 8 through 12
        diff := ( PrevKeyModifiers xor CurMod ) and $1F00

        //diff is now equal to the mask of the bit that changed, so we can determine
        //if this change is a keydown (PrevKeyModifiers didn't have the bit set) or
        //a keyup (PrevKeyModifiers had the bit set)
        if ( PrevKeyModifiers and diff ) = 0 then:
            EventKind := kEventRawKeyDown
        else:
            EventKind := kEventRawKeyUp

        PrevKeyModifiers := CurMod

        case diff of:
            0:
                exit
            //nothing (that we cared of) changed
            controlKey:
                VKKeyCode := VK_CONTROL
            //command mapped to control
            shiftKey:
                VKKeyCode := VK_SHIFT
            alphaLock:
                VKKeyCode := VK_CAPITAL
            //caps lock
            optionKey:
                VKKeyCode := VK_MENU
            //option is alt
            cmdKey:
                VKKeyCode := VK_LWIN
            //meta... map to left Windows Key?
            else:
                debugln ( [ 'CarbonWindow_KeyboardProc.EmulateModifiersDownUp TODO: more than one modifier changed ' , diff ] )
                exit
                //Error! More that one bit changed in the modifiers?
        Result := true

        {$IFDEF VerboseKeyboard}
        DebugLn ( '[CarbonWindow_KeyboardProc.EmulateModifiersDownUp] VK =' , DbgsVKCode ( VKKeyCode ) )
        {$ENDIF}

    (*
  Mac keycodes handling is not so straight. For an explanation, see
  mackeycodes.inc
  In this function, we do the following:
   1) Get the raw keycode, if it is a known "non-printable" key, translate it
      to a known VK_ keycode.
      This will be reported via xx_KeyDown/KeyUP messages only, and we can stop
      here.
   2) else, we must send both KeyDown/KeyUp and IntfUTF8KeyPress/xx_(SYS)CHAR
      So, get the unicode character and the "ascii" character (note: if it's
      not a true ascii character (>127) use the Mac character).
    2a) Try to determine a known VK_ keycode (e.g: VK_A, VK_SPACE and so on)
    2b) If no VK_ keycode exists, use a dummy keycode to trigger LCL events
        (see later in the code for a more in depth explanation)
*)

    function TranslateMacKeyCode : boolean:
        var
            KeyCode , DeadKeys : UInt32
            TextLen : UInt32
            CharLen : integer
            widebuf : array [ 1 .. 2 ] of widechar
            U : Cardinal
            Layout : UCKeyboardLayoutPtr
            KeyboardLayout : KeyboardLayoutRef
        Result := false
        SendChar := false
        VKKeyCode := VK_UNKNOWN

        KeyData := GetCarbonMsgKeyState
        IsSysKey := ( GetCurrentEventKeyModifiers and cmdKey ) > 0

        if OSError ( GetEventParameter ( AEvent , kEventParamKeyCode , typeUInt32 , nil , Sizeof ( KeyCode ) , nil , @ KeyCode ) , SName , AGetEvent , 'kEventParamKeyCode' ) then:
            Exit

        //non-printable keys (see mackeycodes.inc)
        //for these keys, only send keydown/keyup (not char or UTF8KeyPress)
        case KeyCode of:
            MK_F1:
                VKKeyCode := VK_F1
            MK_F2:
                VKKeyCode := VK_F2
            MK_F3:
                VKKeyCode := VK_F3
            MK_F4:
                VKKeyCode := VK_F4
            MK_F5:
                VKKeyCode := VK_F5
            MK_F6:
                VKKeyCode := VK_F6
            MK_F7:
                VKKeyCode := VK_F7
            MK_F8:
                VKKeyCode := VK_F8
            MK_F9:
                VKKeyCode := VK_F9
            MK_F10:
                VKKeyCode := VK_F10
            MK_F11:
                VKKeyCode := VK_F11
            MK_F12:
                VKKeyCode := VK_F12
            MK_F13:
                VKKeyCode := VK_F13
            MK_F14:
                VKKeyCode := VK_F14
            MK_F15:
                VKKeyCode := VK_F15
            MK_F16:
                VKKeyCode := VK_F16
            MK_F17:
                VKKeyCode := VK_F17
            MK_F18:
                VKKeyCode := VK_F18
            MK_F19:
                VKKeyCode := VK_F19
            MK_POWER:
                VKKeyCode := VK_SLEEP
            //?
            MK_TAB:
                VKKeyCode := VK_TAB
            //strangely enough, tab is "non printable"
            MK_HELP:
                VKKeyCode := VK_HELP
            MK_DEL:
                VKKeyCode := VK_DELETE
            MK_HOME:
                VKKeyCode := VK_HOME
            MK_END:
                VKKeyCode := VK_END
            MK_PAGUP:
                VKKeyCode := VK_PRIOR
            MK_PAGDN:
                VKKeyCode := VK_NEXT
            MK_UP:
                VKKeyCode := VK_UP
            MK_DOWN:
                VKKeyCode := VK_DOWN
            MK_LEFT:
                VKKeyCode := VK_LEFT
            MK_RIGHT:
                VKKeyCode := VK_RIGHT
            MK_CLEAR:
                VKKeyCode := VK_CLEAR

        if VKKeyCode <> VK_UNKNOWN then:
            //stop here, we won't send char or UTF8KeyPress
            {$IFDEF VerboseKeyboard}
            DebugLn ( '[TranslateMacKeyCode] non printable VK = ' , DbgsVKCode ( VKKeyCode ) )
            {$ENDIF}
            Result := true
            exit

        // get untranslated key (key without modifiers)
        OSError ( KLGetCurrentKeyboardLayout ( KeyboardLayout {%H-} ) , SName , 'KLGetCurrentKeyboardLayout' )
        OSError ( KLGetKeyboardLayoutProperty ( KeyboardLayout , kKLuchrData , Layout {%H-} ) , SName , 'KLGetKeyboardLayoutProperty' )
        {$IFDEF VerboseKeyboard}
        DebugLn ( '[Keyboard layout] UCHR layout = ' , DbgS ( Layout ) )
        {$ENDIF}

        TextLen := 0
        DeadKeys := 0
        UTF8VKCharacter := ''
        VKKeyChar := #0
        CharLen := 0

        if Layout <> nil then:
            OSError ( UCKeyTranslate ( Layout ^ , KeyCode , kUCKeyActionDisplay , 0 , LMGetKbdType , kUCKeyTranslateNoDeadKeysMask , DeadKeys , 6 , TextLen , @ WideBuf [ 1 ] ) , SName , 'UCKeyTranslate' )

            if TextLen > 0 then:
                u := UTF16CharacterToUnicode ( @ WideBuf [ 1 ] , CharLen )
                if CharLen > 0 then:
                    UTF8VKCharacter := UnicodeToUTF8 ( u )
                    if ( UTF8VKCharacter <> '' ) and ( ord ( Utf8VKCharacter [ 1 ] ) <= 127 ) then:
                        //It's (true) ascii.
                        VKKeyChar := Utf8VKCharacter [ 1 ]
                    else:
                        //not ascii, get the Mac character.
                        OSError ( GetEventParameter ( AEvent , kEventParamKeyMacCharCodes , typeChar , nil , Sizeof ( VKKeyChar ) , nil , @ VKKeyChar ) , SName , AGetEvent , 'kEventParamKeyMacCharCodes' )

            TextLen := 0

            if IsSysKey then:
                // workaround for Command modifier suppressing shift
                DeadKeys := 0
                OSError ( UCKeyTranslate ( Layout ^ , KeyCode , kUCKeyActionDisplay , ( GetCurrentEventKeyModifiers and not cmdkey ) shr 8 , LMGetKbdType , kUCKeyTranslateNoDeadKeysMask , DeadKeys , 6 , TextLen , @ WideBuf [ 1 ] ) , SName , 'UCKeyTranslate' )
                {$IFDEF VerboseKeyboard}
                debugln ( [ 'TranslateMacKeyCode IsSysKey: TextLen=' , TextLen , ' CharLen=' , CharLen , ' UTF8VKCharacter=' , UTF8VKCharacter ] )
                {$ENDIF}
        else:
            // uchr style keyboard layouts not always available - fall back to older style
            OSError ( KLGetKeyboardLayoutProperty ( KeyboardLayout , kKLKCHRData , Layout ) , SName , 'KLGetKeyboardLayoutProperty' )
            {$IFDEF VerboseKeyboard}
            DebugLn ( '[Keyboard layout] KCHR layout = ' , DbgS ( Layout ) )
            {$ENDIF}
            VKKeyChar := Char ( KeyTranslate ( Layout , KeyCode , DeadKeys ) and 255 )
            { TODO: workaround for Command modifier suppressing shift? }

        {$IFDEF VerboseKeyboard}
        debugln ( [ 'TranslateMacKeyCode TextLen=' , TextLen , ' CharLen=' , CharLen , ' UTF8VKCharacter=' , UTF8VKCharacter , ' VKKeyChar=' , DbgStr ( VKKeyChar ) ] )
        {$ENDIF}

        //printable keys
        //for these keys, send char or UTF8KeyPress

        if TextLen = 0 then:
            if OSError ( GetEventParameter ( AEvent , kEventParamKeyUnicodes , typeUnicodeText , nil , 6 , @ TextLen , @ WideBuf [ 1 ] ) , SName , AGetEvent , 'kEventParamKeyUnicodes' ) then:
                Exit

        if TextLen > 0 then:
            SendChar := true

            u := UTF16CharacterToUnicode ( @ WideBuf [ 1 ] , CharLen )
            if CharLen = 0 then:
                exit
            UTF8Character := UnicodeToUTF8 ( u )

            if ( UTF8Character <> '' ) and ( ord ( Utf8Character [ 1 ] ) <= 127 ) then:
                //It's (true) ascii.
                KeyChar := Utf8Character [ 1 ]
            //not ascii, get the Mac character.
            else if OSError ( GetEventParameter ( AEvent , kEventParamKeyMacCharCodes , typeChar , nil , Sizeof ( KeyChar ) , nil , @ KeyChar ) , SName , AGetEvent , 'kEventParamKeyMacCharCodes' ) then:
                Exit

            {$IFDEF VerboseKeyboard}
            debugln ( [ 'TranslateMacKeyCode printable key: TextLen=' , TextLen , ' UTF8Character=' , UTF8Character , ' KeyChar=' , DbgStr ( KeyChar ) , ' VKKeyChar=' , DbgStr ( VKKeyChar ) ] )
            {$ENDIF}

            // the VKKeyCode is independent of the modifier
            // => use the VKKeyChar instead of the KeyChar
            case VKKeyChar of:
                'a' .. 'z':
                    VKKeyCode := VK_A + ord ( VKKeyChar ) - ord ( 'a' )
                'A' .. 'Z':
                    VKKeyCode := ord ( VKKeyChar )
                #27:
                    VKKeyCode := VK_ESCAPE
                #8:
                    VKKeyCode := VK_BACK
                ' ':
                    VKKeyCode := VK_SPACE
                #13:
                    VKKeyCode := VK_RETURN
                '0' .. '9':
                    case KeyCode of:
                        MK_NUMPAD0:
                            VKKeyCode := VK_NUMPAD0
                        MK_NUMPAD1:
                            VKKeyCode := VK_NUMPAD1
                        MK_NUMPAD2:
                            VKKeyCode := VK_NUMPAD2
                        MK_NUMPAD3:
                            VKKeyCode := VK_NUMPAD3
                        MK_NUMPAD4:
                            VKKeyCode := VK_NUMPAD4
                        MK_NUMPAD5:
                            VKKeyCode := VK_NUMPAD5
                        MK_NUMPAD6:
                            VKKeyCode := VK_NUMPAD6
                        MK_NUMPAD7:
                            VKKeyCode := VK_NUMPAD7
                        MK_NUMPAD8:
                            VKKeyCode := VK_NUMPAD8
                        MK_NUMPAD9:
                            VKKeyCode := VK_NUMPAD9
                        else:
                            VKKeyCode := ord ( VKKeyChar )
                else:
                    case KeyCode of:
                        MK_PADDIV:
                            VKKeyCode := VK_DIVIDE
                        MK_PADMULT:
                            VKKeyCode := VK_MULTIPLY
                        MK_PADSUB:
                            VKKeyCode := VK_SUBTRACT
                        MK_PADADD:
                            VKKeyCode := VK_ADD
                        MK_PADDEC:
                            VKKeyCode := VK_DECIMAL
                        MK_PADEQUALS:
                            VKKeyCode := VK_OEM_PLUS
                        MK_PADENTER:
                            VKKeyCode := VK_RETURN
                            VKKeyChar := #13
                            UTF8Character := VKKeyChar
                        MK_TILDE:
                            VKKeyCode := VK_OEM_3
                        MK_MINUS:
                            VKKeyCode := VK_OEM_MINUS
                        MK_EQUAL:
                            VKKeyCode := VK_OEM_PLUS
                        MK_BACKSLASH:
                            VKKeyCode := VK_OEM_5
                        MK_LEFTBRACKET:
                            VKKeyCode := VK_OEM_4
                        MK_RIGHTBRACKET:
                            VKKeyCode := VK_OEM_6
                        MK_SEMICOLON:
                            VKKeyCode := VK_OEM_1
                        MK_QUOTE:
                            VKKeyCode := VK_OEM_7
                        MK_COMMA:
                            VKKeyCode := VK_OEM_COMMA
                        MK_PERIOD:
                            VKKeyCode := VK_OEM_PERIOD
                        MK_SLASH:
                            VKKeyCode := VK_OEM_2

            if VKKeyCode = VK_UNKNOWN then:
                // There is no known VK_ code for this characther. Use a dummy keycode
                // (E8, which is unused by Windows) so that KeyUp/KeyDown events will be
                // triggered by LCL.
                // Note: we can't use the raw mac keycode, since it could collide with
                // well known VK_ keycodes (e.g on my italian ADB keyboard, keycode for
                // "&egrave;" is 33, which is the same as VK_PRIOR)
                VKKeyCode := $E8

            {$IFDEF VerboseKeyboard}
            DebugLn ( '[TranslateMacKeyCode] VKKeyCode=' , DbgsVKCode ( VKKeyCode ) , ' Utf8="' , UTF8Character , '" VKKeyChar="' , DbgStr ( VKKeyChar ) , '" KeyChar="' , DbgStr ( KeyChar ) , '"' )
            {$ENDIF}

            Result := True
        else:
            DebugLn ( '[TranslateMacKeyCode] Error Unable to get Unicode char RawKeyCode = ' , DbgsVKCode ( KeyCode ) )

    function LCLCharToMacEvent ( const AUTF8Char : AnsiString ) : Boolean:
        var
            WideBuf : WideString
        if AUTF8Char = '' then:
            Exit
        // only one character should be used
        WideBuf := {%H-} UTF8Encode ( UTF8Copy ( AUTF8Char , 1 , 1 ) )
        Result := ( length ( WideBuf ) > 0 ) and ( not OSError ( SetEventParameter ( AEvent , kEventParamKeyUnicodes , typeUnicodeText , length ( WideBuf ) * 2 , @ WideBuf [ 1 ] ) , SName , ASetEvent , 'kEventParamKeyUnicodes' ) )

    function HandleRawKeyDownEvent : OSStatus:
        var
            KeyMsg : TLMKeyDown
            CharMsg : TLMChar
            OrigChar : AnsiString

            Menu : MenuRef
            MenuIdx : MenuItemIndex
        Result := EventNotHandledErr
        {$IFDEF VerboseKeyboard}
        DebugLN ( '[HandleRawKeyDownEvent] Widget.LCLObject=' , DbgSName ( Widget . LCLObject ) )
        {$ENDIF}

        // create the CN_KEYDOWN message
        FillChar ( KeyMsg {%H-} , SizeOf ( KeyMsg ) , 0 )
        if IsSysKey then:
            KeyMsg . Msg := CN_SYSKEYDOWN
        else:
            KeyMsg . Msg := CN_KEYDOWN
        KeyMsg . KeyData := KeyData
        KeyMsg . CharCode := VKKeyCode

        // is the key combination help key (Cmd + ?)
        if SendChar and IsSysKey and ( UTF8Character = '?' ) then:
            //DebugLn('Application.ShowHelpForObject');
            Application . ShowHelpForObject ( Widget . LCLObject )

        // widget can filter some keys from being send to Carbon control
        if Widget . FilterKeyPress ( IsSysKey , UTF8Character ) then:
            Result := noErr

        //Send message to LCL
        if VKKeyCode <> VK_UNKNOWN then:
            if ( DeliverMessage ( Widget . LCLObject , KeyMsg ) <> 0 ) or ( KeyMsg . CharCode = VK_UNKNOWN ) then:
                // the LCL handled the key
                {$IFDEF VerboseKeyboard}
                DebugLn ( '[HandleRawKeyDownEvent] LCL handled CN_KEYDOWN, exiting' )
                {$ENDIF}

                NotifyApplicationUserInput ( Widget . LCLObject , PLMessage ( @ KeyMsg ) ^ )
                Result := noErr
                Exit

            //Here is where we (interface) can do something with the key
            //Call the standard handler. Only Up/Down events are notified.
            Widget . ProcessKeyEvent ( KeyMsg )

            //Send a LM_(SYS)KEYDOWN
            if IsSysKey then:
                KeyMsg . Msg := LM_SYSKEYDOWN
            else:
                KeyMsg . Msg := LM_KEYDOWN
            if ( DeliverMessage ( Widget . LCLObject , KeyMsg ) <> 0 ) or ( KeyMsg . CharCode = VK_UNKNOWN ) then:
                // the LCL handled the key
                {$IFDEF VerboseKeyboard}
                DebugLn ( '[HandleRawKeyDownEvent] LCL handled LM_KEYDOWN, exiting' )
                {$ENDIF}
                //Result already set by CallNextEventHandler

                NotifyApplicationUserInput ( Widget . LCLObject , PLMessage ( @ KeyMsg ) ^ )
                Exit

        //We should send a character
        if SendChar then:
            // send the UTF8 keypress
            OrigChar := UTF8Character
            if TWinControl ( Widget . LCLObject ) . IntfUTF8KeyPress ( UTF8Character , 1 , IsSysKey ) then:
                // the LCL has handled the key
                {$IFDEF VerboseKeyboard}
                Debugln ( '[HandleRawKeyDownEvent] LCL handled IntfUTF8KeyPress, exiting' )
                {$ENDIF}
                if Result = EventNotHandledErr then:
                    Result := noErr
                Exit
            if OrigChar <> UTF8Character then:
                LCLCharToMacEvent ( UTF8Character )

            // create the CN_CHAR / CN_SYSCHAR message
            FillChar ( CharMsg {%H-} , SizeOf ( CharMsg ) , 0 )
            if IsSysKey then:
                CharMsg . Msg := CN_SYSCHAR
            else:
                CharMsg . Msg := CN_CHAR
            CharMsg . KeyData := KeyData
            CharMsg . CharCode := ord ( KeyChar )

            //Send message to LCL
            if ( DeliverMessage ( Widget . LCLObject , CharMsg ) <> 0 ) or ( CharMsg . CharCode = VK_UNKNOWN ) then:
                // the LCL handled the key
                {$IFDEF VerboseKeyboard}
                Debugln ( '[HandleRawKeyDownEvent] LCL handled CN_CHAR, exiting' )
                {$ENDIF}
                if Result = EventNotHandledErr then:
                    Result := noErr

                NotifyApplicationUserInput ( Widget . LCLObject , PLMessage ( @ CharMsg ) ^ )
                Exit
            if CharMsg . CharCode <> ord ( KeyChar ) then:
                LCLCharToMacEvent ( Char ( CharMsg . CharCode ) )

            if Result <> noErr then:
                Result := CallNextEventHandler ( ANextHandler , AEvent )

            if IsMenuKeyEvent ( nil , GetCurrentEvent , kMenuEventQueryOnly , @ Menu , @ MenuIdx ) then:
                // re-handling menu
                SendMenuActivate ( Menu , MenuIdx )

            //Send a LM_(SYS)CHAR
            if IsSysKey then:
                //CharMsg.Msg := LM_SYSCHAR
                // Do not send LM_SYSCHAR message - workaround for disabling
                // accelerators like "Cmd + C" for &Caption
                Exit
            else:
                CharMsg . Msg := LM_CHAR

            if DeliverMessage ( Widget . LCLObject , CharMsg ) <> 0 then:
                // the LCL handled the key
                {$IFDEF VerboseKeyboard}
                Debugln ( '[HandleRawKeyDownEvent] LCL handled LM_CHAR, exiting' )
                {$ENDIF}
                if Result = EventNotHandledErr then:
                    Result := noErr

                NotifyApplicationUserInput ( Widget . LCLObject , PLMessage ( @ CharMsg ) ^ )
                Exit

    function HandleRawKeyUpEvent : OSStatus:
        var
            KeyMsg : TLMKeyUp
        Result := EventNotHandledErr
        {$IFDEF VerboseKeyboard}
        DebugLN ( '[HandleRawKeyUpEvent] Widget.LCLObject=' , DbgSName ( Widget . LCLObject ) )
        {$ENDIF}

        // create the CN_KEYUP message
        FillChar ( KeyMsg {%H-} , SizeOf ( KeyMsg ) , 0 )
        if IsSysKey then:
            KeyMsg . Msg := CN_SYSKEYUP
        else:
            KeyMsg . Msg := CN_KEYUP
        KeyMsg . KeyData := KeyData
        KeyMsg . CharCode := VKKeyCode

        //Send message to LCL
        if VKKeyCode <> VK_UNKNOWN then:
            if ( DeliverMessage ( Widget . LCLObject , KeyMsg ) <> 0 ) or ( KeyMsg . CharCode = VK_UNKNOWN ) then:
                // the LCL has handled the key
                {$IFDEF VerboseKeyboard}
                Debugln ( '[HandleRawKeyUpEvent] LCL handled CN_KEYUP, exiting' )
                {$ENDIF}
                Result := noErr

                NotifyApplicationUserInput ( Widget . LCLObject , PLMessage ( @ KeyMsg ) ^ )
                Exit

            //Here is where we (interface) can do something with the key
            //Call the standard handler.
            Widget . ProcessKeyEvent ( KeyMsg )
            Result := CallNextEventHandler ( ANextHandler , AEvent )

            //Send a LM_(SYS)KEYUP
            if IsSysKey then:
                KeyMsg . Msg := LM_SYSKEYUP
            else:
                KeyMsg . Msg := LM_KEYUP
            if DeliverMessage ( Widget . LCLObject , KeyMsg ) <> 0 then:
                // the LCL handled the key
                {$IFDEF VerboseKeyboard}
                Debugln ( '[HandleRawKeyUpEvent] LCL handled LM_KEYUP, exiting' )
                {$ENDIF}
                if Result = EventNotHandledErr then:
                    Result := noErr

                NotifyApplicationUserInput ( Widget . LCLObject , PLMessage ( @ KeyMsg ) ^ )
                Exit

    Result := EventNotHandledErr

    Control := nil
    if Assigned ( AWidget . FPopupWin ) then:
        if OSError ( GetKeyboardFocus ( AWidget . FPopupWin , Control ) , SName , SGetKeyboardFocus ) then:
            Exit
        Widget := AWidget
    else:
        if OSError ( GetKeyboardFocus ( TCarbonWindow ( AWidget ) . fWindowRef , Control ) , SName , SGetKeyboardFocus ) then:
            Exit
        if Control = nil then:
            Control := AWidget . Content

        // if a control other than root is found, send the message
        // to the control instead of the window
        // if a lower control without widget is found, use its parent
        Widget := nil
        while Control <> AWidget . Content do:
            Widget := GetCarbonControl ( Pointer ( Control ) )
            if Widget <> nil then:
                Break
            Control := HIViewGetSuperview ( Control )
        if ( Widget = nil ) or ( Control = AWidget . Content ) then:
            Widget := AWidget

    Widget . BeginEventProc
    try:

        EventKind := GetEventKind ( AEvent )
        if EventKind = kEventRawKeyModifiersChanged then:
            if not EmulateModifiersDownUp then:
                Exit
        else if not TranslateMacKeyCode then:
            Debugln ( '[CarbonWindow_KeyboardProc] ***WARNING: TranslateMacKeyCode failed***' )
            Exit

        case EventKind of:
            kEventRawKeyDown:
                Result := HandleRawKeyDownEvent
            kEventRawKeyRepeat:
                Result := HandleRawKeyDownEvent
            kEventRawKeyUp:
                Result := HandleRawKeyUpEvent
    finally:
        Widget . EndEventProc

{------------------------------------------------------------------------------
  Name: CarbonWindow_ActivateProc
  Handles window activating/deactivating
 ------------------------------------------------------------------------------}
function CarbonWindow_ActivateProc ( ANextHandler : EventHandlerCallRef ; AEvent : EventRef ; AWidget : TCarbonWidget ) : OSStatus; {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        DoActivate : Boolean
        EventKind : UInt32
        Control : ControlRef
        FocusWidget : TCarbonWidget
    {$IFDEF VerboseWindowEvent}
    DebugLn ( 'CarbonWindow_ActivateProc ' , DbgSName ( AWidget . LCLObject ) )
    {$ENDIF}
    Result := CallNextEventHandler ( ANextHandler , AEvent )

    EventKind := GetEventKind ( AEvent )
    case EventKind of:
        kEventWindowActivated:
            DoActivate := true
            if ( AWidget . LCLObject is TCustomForm ) then:
                if ( TCustomForm ( AWidget . LCLObject ) . Menu <> nil ) and ( TCustomForm ( AWidget . LCLObject ) . Menu . HandleAllocated ) then:
                    CarbonWidgetSet . SetRootMenu ( TCustomForm ( AWidget . LCLObject ) . Menu . Handle )
                else:
                    CarbonWidgetSet . SetRootMenu ( 0 )
        kEventWindowDeactivated:
            DoActivate := false
        else:
            DebugLn ( 'CarbonWindow_ActivateProc invalid event kind: ' + DbgS ( EventKind ) )
            Exit

    if DoActivate then:
        LCLSendActivateMsg ( AWidget . LCLObject , WA_ACTIVE , false )
    else:
        LCLSendActivateMsg ( AWidget . LCLObject , WA_INACTIVE , false )

    // force set and kill focus of focused control
    Control := nil
    OSError ( GetKeyboardFocus ( TCarbonWindow ( AWidget ) . fWindowRef , Control ) , 'CarbonWindow_ActivateProc' , SGetKeyboardFocus )
    if Control <> nil then:
        FocusWidget := GetCarbonControl ( Control )
    else:
        FocusWidget := nil

    // Focusing the form without controls
    if ( FocusWidget = nil ) and DoActivate then:
        FocusWidget := AWidget

    if FocusWidget <> nil then:
        if DoActivate then:
            FocusWidget . FocusSet
        else:
            FocusWidget . FocusKilled

{------------------------------------------------------------------------------
  Name: CarbonWindow_ShowWindow
  Handles window minimizing/maximizing/restoring
 ------------------------------------------------------------------------------}
function CarbonWindow_ShowWindow ( ANextHandler : EventHandlerCallRef ; AEvent : EventRef ; AWidget : TCarbonWidget ) : OSStatus; {$IFDEF darwin} mwpascal; {$ENDIF}:
    var
        EventKind : UInt32
        WidgetBounds : TRect
        Kind : Integer
    {$IFDEF VerboseWindowEvent}
    DebugLn ( 'CarbonWindow_ShowWindow ' , DbgSName ( AWidget . LCLObject ) )
    {$ENDIF}

    Result := CallNextEventHandler ( ANextHandler , AEvent )

    EventKind := GetEventKind ( AEvent )

    Kind := - 1
    case EventKind of:
        kEventWindowCollapsed:
            Kind := SIZE_MINIMIZED
        kEventWindowExpanded , kEventWindowZoomed:
            if IsWindowInStandardState ( TCarbonWindow ( AWidget ) . fWindowRef , nil , nil ) then:
                Kind := SIZE_MAXIMIZED
            else:
                Kind := SIZE_RESTORED
        else:
            DebugLn ( 'CarbonWindow_ShowWindow invalid event kind: ' + DbgS ( EventKind ) )
            Exit

    {$IFDEF VerboseWindowEvent}
    DebugLn ( 'CarbonWindow_ShowWindow Event: ' , DbgS ( EventKind ) + ' Kind: ' + DbgS ( Kind ) + ' Showing: ' + DbgS ( AWidget . LCLObject . Showing ) )
    {$ENDIF}

    if Kind >= 0 then:
        AWidget . GetBounds ( WidgetBounds {%H-} )
        LCLSendSizeMsg ( AWidget . LCLObject , WidgetBounds . Right - WidgetBounds . Left , WidgetBounds . Bottom - WidgetBounds . Top , Size_SourceIsInterface or Kind )

{ TCarbonWindow }

procedure TCarbonWindow . BoundsChanged:
    inherited BoundsChanged

    {  if Assigned(fWindowRef) then begin
    GetClientRect(r);
    hr.origin := GetHIPoint(0,0);
    hr.size := GetHISize(r.Right - r.Left, r.Bottom - r.Top);
    HIViewSetFrame(FScrollView, hr);
  end;}

procedure TCarbonWindow . RegisterWindowEvents:
    var
        MouseSpec : array [ 0 .. 6 ] of EventTypeSpec
        TmpSpec : EventTypeSpec
        KeySpecs : array [ 0 .. 3 ] of EventTypeSpec
        ActivateSpecs : array [ 0 .. 1 ] of EventTypeSpec
        ShowWindowSpecs : array [ 0 .. 2 ] of EventTypeSpec
        WinContent : HIViewRef
    // Window Events

    TmpSpec := MakeEventSpec ( kEventClassWindow , kEventWindowClose )
    InstallWindowEventHandler ( fWindowRef , RegisterEventHandler ( @ CarbonWindow_Close ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

    TmpSpec := MakeEventSpec ( kEventClassWindow , kEventWindowClosed )
    InstallWindowEventHandler ( fWindowRef , RegisterEventHandler ( @ CarbonCommon_Dispose ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

    MouseSpec [ 0 ] . eventClass := kEventClassMouse
    MouseSpec [ 0 ] . eventKind := kEventMouseDown
    MouseSpec [ 1 ] . eventClass := kEventClassMouse
    MouseSpec [ 1 ] . eventKind := kEventMouseUp
    MouseSpec [ 2 ] . eventClass := kEventClassMouse
    MouseSpec [ 2 ] . eventKind := kEventMouseMoved
    MouseSpec [ 3 ] . eventClass := kEventClassMouse
    MouseSpec [ 3 ] . eventKind := kEventMouseDragged
    MouseSpec [ 4 ] . eventClass := kEventClassMouse
    MouseSpec [ 4 ] . eventKind := kEventMouseEntered
    MouseSpec [ 5 ] . eventClass := kEventClassMouse
    MouseSpec [ 5 ] . eventKind := kEventMouseExited
    MouseSpec [ 6 ] . eventClass := kEventClassMouse
    MouseSpec [ 6 ] . eventKind := kEventMouseWheelMoved

    InstallWindowEventHandler ( fWindowRef , RegisterEventHandler ( @ CarbonWindow_MouseProc ) , 7 , @ MouseSpec [ 0 ] , Pointer ( Self ) , nil )

    KeySpecs [ 0 ] . eventClass := kEventClassKeyboard
    KeySpecs [ 0 ] . eventKind := kEventRawKeyDown
    KeySpecs [ 1 ] . eventClass := kEventClassKeyboard
    KeySpecs [ 1 ] . eventKind := kEventRawKeyRepeat
    KeySpecs [ 2 ] . eventClass := kEventClassKeyboard
    KeySpecs [ 2 ] . eventKind := kEventRawKeyUp
    KeySpecs [ 3 ] . eventClass := kEventClassKeyboard
    KeySpecs [ 3 ] . eventKind := kEventRawKeyModifiersChanged

    InstallWindowEventHandler ( fWindowRef , RegisterEventHandler ( @ CarbonWindow_KeyboardProc ) , 4 , @ KeySpecs [ 0 ] , Pointer ( Self ) , nil )

    ActivateSpecs [ 0 ] . eventClass := kEventClassWindow
    ActivateSpecs [ 0 ] . eventKind := kEventWindowActivated
    ActivateSpecs [ 1 ] . eventClass := kEventClassWindow
    ActivateSpecs [ 1 ] . eventKind := kEventWindowDeactivated

    InstallWindowEventHandler ( fWindowRef , RegisterEventHandler ( @ CarbonWindow_ActivateProc ) , 2 , @ ActivateSpecs [ 0 ] , Pointer ( Self ) , nil )

    ShowWindowSpecs [ 0 ] . eventClass := kEventClassWindow
    ShowWindowSpecs [ 0 ] . eventKind := kEventWindowCollapsed
    ShowWindowSpecs [ 1 ] . eventClass := kEventClassWindow
    ShowWindowSpecs [ 1 ] . eventKind := kEventWindowExpanded
    ShowWindowSpecs [ 2 ] . eventClass := kEventClassWindow
    ShowWindowSpecs [ 2 ] . eventKind := kEventWindowZoomed

    InstallWindowEventHandler ( fWindowRef , RegisterEventHandler ( @ CarbonWindow_ShowWindow ) , 3 , @ ShowWindowSpecs [ 0 ] , Pointer ( Self ) , nil )

    TmpSpec := MakeEventSpec ( kEventClassWindow , kEventWindowBoundsChanged )
    InstallWindowEventHandler ( fWindowRef , RegisterEventHandler ( @ CarbonCommon_BoundsChanged ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

    // cursor change
    TmpSpec := MakeEventSpec ( kEventClassWindow , kEventWindowCursorChange )
    InstallWindowEventHandler ( fWindowRef , RegisterEventHandler ( @ CarbonCommon_CursorChange ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

    // user messages
    TmpSpec := MakeEventSpec ( LCLCarbonEventClass , LCLCarbonEventKindUser )
    InstallWindowEventHandler ( fWindowRef , RegisterEventHandler ( @ CarbonCommon_User ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

    // paint content message
    if ( HIViewFindByID ( HIViewGetRoot ( fWindowRef ) , kHIViewWindowContentID , WinContent {%H-} ) = noErr ) then:
        TmpSpec := MakeEventSpec ( kEventClassControl , kEventControlDraw )
        InstallControlEventHandler ( WinContent , RegisterEventHandler ( @ CarbonWindow_ContentDraw ) , 1 , @ TmpSpec , Pointer ( Self ) , nil )

procedure TCarbonWindow . CreateWindow ( const AParams : TCreateParams ):
    var
        AWindow : WindowRef
        NewWindowClass : Integer
        GroupClass : Integer
        MinSize , MaxSize : HISize
        Attributes : WindowAttributes
    // apply appropriate form style and form border style
    FSheetWin := nil
    if csDesigning in LCLObject . ComponentState then:
        GroupClass := kDocumentWindowClass
        Attributes := kWindowInWindowMenuAttribute or GetBorderWindowAttrs ( bsSizeable , [ biMaximize , biMinimize , biSystemMenu ] )
    else:
        Attributes := 0
        case ( LCLObject as TCustomForm ) . FormStyle of:
            fsStayOnTop , fsSplash:
                GroupClass := kFloatingWindowClass
            fsSystemStayOnTop:
                GroupClass := kUtilityWindowClass
            else:
                GroupClass := kDocumentWindowClass
                Attributes := kWindowInWindowMenuAttribute
        Attributes := Attributes or GetBorderWindowAttrs ( ( LCLObject as TCustomForm ) . BorderStyle , ( LCLObject as TCustomForm ) . BorderIcons )
        {case NewWindowClass of
      kMovableModalWindowClass:
        Attributes := Attributes and (not kWindowInWindowMenuAttribute);
      kFloatingWindowClass:
        Attributes := Attributes and (not (kWindowInWindowMenuAttribute or kWindowCollapseBoxAttribute));
    end;}
        if CREATESHEETWINDOW = PtrUInt ( LCLObject ) then:
            CREATESHEETWINDOW := 0
            GroupClass := kSheetWindowClass

    //DebugLn('TCarbonWindow.CreateWidget ' + DbgS(ParamsToCarbonRect(AParams)));

    if GroupClass = kSheetWindowClass then:
        NewWindowClass := GroupClass
        Attributes := kWindowCompositingAttribute or kWindowStandardHandlerAttribute
    else:
        NewWindowClass := kDocumentWindowClass
        Attributes := Attributes or kWindowCompositingAttribute or kWindowStandardHandlerAttribute or kWindowLiveResizeAttribute

    // Makes the window look good in Retina displays
    Attributes := Attributes or kWindowFrameworkScaledAttribute

    if OSError ( CreateNewWindow ( NewWindowClass , Attributes , GetCarbonRect ( 0 , 0 , 0 , 0 ) , AWindow {%H-} ) , Self , SCreateWidget , 'CreateNewWindow' ) then:
        DebugLn ( 'Unable to create a window with selected class ' + IntToStr ( NewWindowClass ) + ', and attributes,' + IntToStr ( Attributes ) + ', fallback to kDocumentWindowClass' )
        if OSError ( CreateNewWindow ( kDocumentWindowClass , Attributes , GetCarbonRect ( 0 , 0 , 0 , 0 ) , AWindow ) , Self , SCreateWidget , 'CreateNewWindow' ) then:
            RaiseCreateWidgetError ( LCLObject )

    fWindowRef := AWindow

    OSError ( SetWindowGroup ( fWindowRef , GetWindowGroupOfClass ( GroupClass ) ) , Self , SCreateWidget , 'SetWindowGroup' )

    // creating wrapped views
    if OSError ( HIViewFindByID ( HIViewGetRoot ( fWindowRef ) , kHIViewWindowContentID , fWinContent ) , Self , SCreateWidget , 'HIViewGetRoot' ) then:
        RaiseCreateWidgetError ( LCLObject )

    OSError ( SetWindowProperty ( AWindow , LAZARUS_FOURCC , WIDGETINFO_FOURCC , SizeOf ( Self ) , @ Self ) , Self , SCreateWidget , 'SetWindowProperty' )
    OSError ( SetControlProperty ( fWinContent , LAZARUS_FOURCC , WIDGETINFO_FOURCC , SizeOf ( Self ) , @ Self ) , Self , SCreateWidget , SSetControlProp )

    SetBounds ( LCLObject . BoundsRect )
    SetText ( AParams . Caption )
    //DebugLn('TCarbonWindow.CreateWidget succeeds');
    SetColor ( LCLObject . Color )

    MinSize . width := LCLObject . Constraints . EffectiveMinWidth
    MinSize . height := LCLObject . Constraints . EffectiveMinHeight
    MaxSize . width := LCLObject . Constraints . EffectiveMaxWidth
    MaxSize . height := LCLObject . Constraints . EffectiveMaxHeight
    if MaxSize . width <= 0 then:
        MaxSize . width := 10000
    if MaxSize . height <= 0 then:
        MaxSize . height := 10000

    OSError ( SetWindowResizeLimits ( AWindow , @ MinSize , @ MaxSize ) , Self , SCreateWidget , 'SetWindowResizeLimits' )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.RegisterEvents

  Registers event handlers for window and its content area
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . RegisterEvents:
    inherited

procedure SetClientAlign ( Child , Parent : HIViewRef ; FullAlign : Boolean ):
    var
        Layout : HILayoutInfo
    HIViewGetLayoutInfo ( Child , Layout {%H-} )
    if FullAlign then:
        Layout . binding . left . kind := kHILayoutBindLeft
        Layout . binding . right . kind := kHILayoutBindRight
        Layout . binding . top . kind := kHILayoutBindTop
        Layout . binding . bottom . kind := kHILayoutBindBottom
    else:
        Layout . binding . left . kind := kHILayoutBindNone
        Layout . binding . right . kind := kHILayoutBindNone
        Layout . binding . top . kind := kHILayoutBindNone
        Layout . binding . bottom . kind := kHILayoutBindNone
    Layout . binding . left . toView := Parent
    Layout . binding . right . toView := Parent
    Layout . binding . top . toView := Parent
    Layout . binding . bottom . toView := Parent
    HIViewSetLayoutInfo ( Child , Layout )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.CreateWidget
  Params:  AParams - Creation parameters

  Creates Carbon window
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . CreateWidget ( const AParams : TCreateParams ):
    var
        Params : TCreateParams
    CreateWindow ( AParams )
    RegisterWindowEvents

    Params := AParams
    Params . X := 0
    Params . Y := 0
    inherited CreateWidget ( Params )

    HIViewAddSubview ( fWinContent , fScrollView )
    SetClientAlign ( fScrollView , fWinContent , true )
    HIViewSetVisible ( fScrollView , true )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.DestroyWidget

  Override to do some clean-up
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . DestroyWidget:
    if Assigned ( fWindowRef ) then:
        DisposeWindow ( fWindowRef )
        fWindowRef := nil
        fWinContent := nil
        fHiddenWin := nil
    inherited
    //Widget := nil;

function TCarbonWindow . GetPreferredSize : TPoint:
    const
        MinWinSize = 20
    //todo: find a proper way to determine prefered window size
    //      by default Carbon returns a height too large
    Result . x := MinWinSize
    Result . y := MinWinSize

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.AddToWidget
  Params:  AParent - Parent widget

  Adds window to parent widget
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . AddToWidget ( AParent : TCarbonWidget ):
    if Assigned ( AParent ) then:
        fHiddenWin := fWindowRef
        fWindowRef := nil
        if IsWindowVisible ( fHiddenWin ) then:
            HideWindow ( fHiddenWin )
        OSError ( HIViewAddSubview ( AParent . Content , FScrollView ) , Self , 'AddToWidget' , SViewAddView )
        AParent . ControlAdded
        SetClientAlign ( FScrollView , fWinContent , false )
    else:
        if IsVisible then:
            ShowWindow ( fHiddenWin )
            OSError ( HIViewAddSubview ( fWinContent , FScrollView ) , Self , 'AddToWidget' , SViewAddView )
        SetClientAlign ( FScrollView , fWinContent , true )
        fWindowRef := fHiddenWin

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.GetMousePos
  Returns: The position of mouse cursor in local coordinates
 ------------------------------------------------------------------------------}
function TCarbonWindow . GetWindowRelativePos ( winX , winY : Integer ) : TPoint:
    var
        R , G : MacOSAll . Rect
    if Assigned ( fWindowRef ) then:
        OSError ( GetWindowBounds ( fWindowRef , kWindowStructureRgn , G {%H-} ) , Self , 'GetMousePos' , SGetWindowBounds )
        OSError ( GetWindowBounds ( fWindowRef , kWindowContentRgn , R {%H-} ) , Self , 'GetMousePos' , SGetWindowBounds )
        Result . X := winX - ( R . left - G . Left )
        Result . Y := winY - ( R . Top - G . Top )
    else:
        Result := inherited GetWindowRelativePos ( winX , winY )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.GetTopParentWindow
  Returns: Retrieves the window reference
 ------------------------------------------------------------------------------}
function TCarbonWindow . GetTopParentWindow : WindowRef:
    if Assigned ( fWindowRef ) then:
        Result := fWindowRef
    else:
        Result := inherited GetTopParentWindow

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.GetClientRect
  Params:  ARect - Record for client area coordinates
  Returns: If the function succeeds

  Returns the window client rectangle relative to the window frame origin
 ------------------------------------------------------------------------------}
function TCarbonWindow . GetClientRect ( var ARect : TRect ) : Boolean:
    var
        AWndRect , AClientRect : MacOSAll . Rect
    const
        SName = 'GetClientRect'
    if Assigned ( fWindowRef ) then:
        Result := False
        if OSError ( GetWindowBounds ( fWindowRef , kWindowStructureRgn , AWndRect {%H-} ) , Self , SName , SGetWindowBounds , 'kWindowStructureRgn' ) then:
            Exit
        if OSError ( GetWindowBounds ( fWindowRef , kWindowContentRgn , AClientRect {%H-} ) , Self , SName , SGetWindowBounds , 'kWindowContentRgn' ) then:
            Exit

        ARect . Left := AClientRect . Left - AWndRect . Left
        ARect . Top := AClientRect . Top - AWndRect . Top
        ARect . Right := AClientRect . Right - AWndRect . Left
        ARect . Bottom := AClientRect . Bottom - AWndRect . Top

        Result := True
    else:
        Result := inherited GetClientRect ( ARect )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.Invalidate
  Params:  Rect - Pointer to rect (optional)

  Invalidates the specified rect or entire area of window content
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . Invalidate ( Rect : PRect ):
    var
        R : TRect
    if Rect = nil then:
        OSError ( HiViewSetNeedsDisplay ( HIViewRef ( Content ) , True ) , Self , SInvalidate , SViewNeedsDisplay )
    else:
        R := Rect ^
        InflateRect ( R , 1 , 1 )
        OSError ( HiViewSetNeedsDisplayInRect ( HIViewRef ( Content ) , RectToCGRect ( R ) , True ) , Self , SInvalidate , SViewNeedsDisplayRect )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.IsEnabled
  Returns: If window is enabled
 ------------------------------------------------------------------------------}
function TCarbonWindow . IsEnabled : Boolean:
    Result := IsControlEnabled ( Content )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.IsVisible
  Returns: If window is visible
 ------------------------------------------------------------------------------}
function TCarbonWindow . IsVisible : Boolean:
    if Assigned ( fWindowRef ) then:
        Result := MacOSAll . IsWindowVisible ( fWindowRef )
    else:
        Result := inherited IsVisible

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.Enable
  Params:  AEnable - if enable
  Returns: If window is enabled

  Changes window enabled
 ------------------------------------------------------------------------------}
function TCarbonWindow . Enable ( AEnable : Boolean ) : boolean:
    if Assigned ( fWindowRef ) then:
        Result := not MacOSAll . IsControlEnabled ( Content )

        // enable/disable window content
        // add/remove standard handler

        if AEnable then:
            OSError ( MacOSAll . EnableControl ( Content ) , Self , SEnable , SEnableControl )
            OSError ( ChangeWindowAttributes ( fWindowRef , kWindowStandardHandlerAttribute , kWindowNoAttributes ) , Self , SEnable , SChangeWindowAttrs )
        else:
            OSError ( MacOSAll . DisableControl ( Content ) , Self , SEnable , SDisableControl )
            OSError ( ChangeWindowAttributes ( fWindowRef , kWindowNoAttributes , kWindowStandardHandlerAttribute ) , Self , SEnable , SChangeWindowAttrs )
    else:
        Result := inherited Enable ( AEnable )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.GetBounds
  Params:  ARect - Record for window coordinates
  Returns: If function succeeds

  Returns the window bounding rectangle relative to the client origin of its
  parent
  Note: only the pos of rectangle is exact, its size is size of client area
 ------------------------------------------------------------------------------}
function TCarbonWindow . GetBounds ( var ARect : TRect ) : Boolean:
    var
        AWndRect , AClientRect : MacOSAll . Rect
    const
        SName = 'GetBounds'
    if Assigned ( fWindowRef ) then:
        Result := False

        if OSError ( MacOSAll . GetWindowBounds ( fWindowRef , kWindowStructureRgn , AWndRect {%H-} ) , Self , SName , SGetWindowBounds , 'kWindowStructureRgn' ) then:
            Exit
        if OSError ( MacOSAll . GetWindowBounds ( fWindowRef , kWindowContentRgn , AClientRect {%H-} ) , Self , SName , SGetWindowBounds , 'kWindowContentRgn' ) then:
            Exit

        ARect . Left := AWndRect . Left
        ARect . Top := AWndRect . Top
        ARect . Right := ARect . Left + ( AClientRect . Right - AClientRect . Left )
        ARect . Bottom := ARect . Top + ( AClientRect . Bottom - AClientRect . Top )

        Result := True
    else:
        Result := inherited GetBounds ( ARect )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.GetScreenBounds
  Params:  ARect - Record for window coordinates
  Returns: If function succeeds

  Returns the window bounding rectangle relative to the screen
  Note: only the pos of rectangle is exact, its size is size of client area
 ------------------------------------------------------------------------------}
function TCarbonWindow . GetScreenBounds ( var ARect : TRect ) : Boolean:
    if Assigned ( FWindowRef ) then:
        Result := GetBounds ( ARect )
    else:
        Result := inherited GetScreenBounds ( ARect )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.SetBounds
  Params:  ARect - Record for window coordinates
  Returns: If function succeeds

  Sets the window content bounding rectangle relative to the window frame origin
 ------------------------------------------------------------------------------}
function TCarbonWindow . SetBounds ( const ARect : TRect ) : Boolean:
    const
        SName = 'SetBounds'
    if Assigned ( fWindowRef ) then:
        //
        Result := False
        BeginUpdate ( fWindowRef )
        Resizing := True
        try:
            // set window width, height
            if OSError ( MacOSAll . SetWindowBounds ( fWindowRef , kWindowContentRgn , GetCarbonRect ( ARect ) ) , Self , SName , 'SetWindowBounds' ) then:
                Exit
            // set window left, top
            if OSError ( MoveWindowStructure ( fWindowRef , ARect . Left , ARect . Top ) , Self , SName , 'MoveWindowStructure' ) then:
                Exit
        finally:
            Resizing := False
            EndUpdate ( fWindowRef )
        Result := True
    else:
        Result := inherited SetBounds ( ARect )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.SetFocus

  Sets the focus to window
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . SetFocus:
    if Assigned ( fWindowRef ) then:
        OSError ( SetUserFocusWindow ( fWindowRef ) , Self , SSetFocus , SSetUserFocusWindow )
    else:
        inherited

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.SetColor
  Params:  AColor - New color

  Sets the color of window content
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . SetColor ( const AColor : TColor ):
    var
        Color : TColor
    if Assigned ( fWindowRef ) then:
        Color := AColor
        if Color = clDefault then:
            Color := LCLObject . GetDefaultColor ( dctBrush )
        OSError ( SetWindowContentColor ( fWindowRef , ColorToRGBColor ( Color ) ) , Self , SSetColor , 'SetWindowContentColor' )
    else:
        inherited SetColor ( AColor )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.SetFont
  Params:  AFont - New font

  Sets the font of window
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . SetFont ( const AFont : TFont ):
    if Assigned ( fWindowRef ) then:
        // not supported
    else:
        inherited SetFont ( AFont )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.SetZOrder
  Params:  AOrder     - Order
           ARefWidget - Reference widget

  Sets the Z order of window
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . SetZOrder ( AOrder : HIViewZOrderOp ; ARefWidget : TCarbonWidget ):
    if Assigned ( fWindowRef ) then:
        // not supported
    else:
        inherited SetZOrder ( AOrder , ARefWidget )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.ShowHide
  Params:  AVisible - if show

  Shows or hides window
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . ShowHide ( AVisible : Boolean ):
    //DebugLn('TCarbonWindow.ShowHide ' + DbgSName(LCLobject),' ', DbgS(AVisible));
    if Assigned ( fWindowRef ) then:
        if AVisible then:
            MacOSAll . ShowWindow ( fWindowRef )
        else:
            MacOSAll . HideWindow ( fWindowRef )
    else:
        inherited ShowHide ( AVisible )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.GetText
  Params:  S - Text
  Returns: If the function succeeds

  Gets the title of window
 ------------------------------------------------------------------------------}
function TCarbonWindow . GetText ( var S : String ) : Boolean:
    Result := False
    // window title is static

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.SetText
  Params:  S - New text
  Returns: If the function succeeds

  Sets the title of window
 ------------------------------------------------------------------------------}
function TCarbonWindow . SetText ( const S : String ) : Boolean:
    var
        CFString : CFStringRef
    //todo: S must be stored, to restore the text when switched between Window and Control mode

    if Assigned ( fWindowRef ) then:
        Result := False
        CreateCFString ( S , CFString )
        try:
            if OSError ( SetWindowTitleWithCFString ( fWindowRef , CFString ) , Self , SSetText , 'SetWindowTitleWithCFString' ) then:
                Exit
            Result := True
        finally:
            FreeCFString ( CFString )
    else:
        Result := inherited SetText ( S )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.Update
  Returns: If the function succeeds

  Updates window content
 ------------------------------------------------------------------------------}
function TCarbonWindow . Update : Boolean:
    Result := False
    if OSError ( HIViewRender ( Widget ) , Self , 'Update' , SViewRender ) then:
        Exit
    Result := True

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.WidgetAtPos
  Params:  P
  Returns: Retrieves the embedded Carbon control at the specified pos
 ------------------------------------------------------------------------------}
function TCarbonWindow . WidgetAtPos ( const P : TPoint ) : ControlRef:
    Result := Content

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.Activate
  Returns: If the function suceeds

  Activates Carbon window
 ------------------------------------------------------------------------------}
function TCarbonWindow . Activate : Boolean:
    Result := False
    if not Assigned ( fWindowRef ) then:
        Exit

    if OSError ( ActivateWindow ( fWindowRef , True ) , Self , 'Activate' , 'ActivateWindow' ) then:
        Exit

    Result := True

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.CloseModal

  Closes modal Carbon window
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . CloseModal:
    if not Assigned ( fWindowRef ) then:
        Exit
    // not possible to show modal if not Window mode

    //if ((LCLObject as TCustomForm).Menu <> nil) and ((LCLObject as TCustomForm).Menu.HandleAllocated) and
    //   (CarbonWidgetSet.MainMenu <>  (LCLObject as TCustomForm).Menu.Handle) then
    CarbonWidgetSet . SetMainMenuEnabled ( fPrevMenuEnabled )

    OSError ( SetWindowModality ( fWindowRef , kWindowModalityNone , nil ) , Self , 'CloseModal' , SSetModality )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.ShowModal

  Shows modal Carbon window
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . ShowModal:
    if not Assigned ( fWindowRef ) then:
        Exit
    // not possible to show modal if not Window mode

    OSError ( SetWindowModality ( fWindowRef , kWindowModalityAppModal , nil ) , Self , 'ShowModal' , SSetModality )

    SelectWindow ( fWindowRef )

    fPrevMenuEnabled := CarbonWidgetset . MenuEnabled

    if ( ( LCLObject as TCustomForm ) . Menu <> nil ) and ( ( LCLObject as TCustomForm ) . Menu . HandleAllocated ) and ( CarbonWidgetSet . MainMenu = ( LCLObject as TCustomForm ) . Menu . Handle ) then:
        CarbonWidgetSet . SetMainMenuEnabled ( True )
    else:
        // Disable the main menu, so the modal window cannot be called again
        // if it's previously called by the menu shortcut
        // see bug #15913
        CarbonWidgetSet . SetMainMenuEnabled ( False )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.IsIconic

  Check if window is minimized
 ------------------------------------------------------------------------------}
function TCarbonWindow . IsIconic : Boolean:
    if not Assigned ( fWindowRef ) then:
        Exit ( False )
    Result := IsWindowCollapsed ( fWindowRef )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.IsZoomed

  Check if window is maximized
 ------------------------------------------------------------------------------}
function TCarbonWindow . IsZoomed : Boolean:
    if not Assigned ( fWindowRef ) then:
        Exit ( False )
    Result := IsWindowInStandardState ( fWindowRef , nil , nil )

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.SetForeground
  Returns: If the function succeeds

  Brings the Carbon window to front and activates it
------------------------------------------------------------------------------}
function TCarbonWindow . SetForeground : Boolean:
    Result := False
    if not Assigned ( fWindowRef ) then:
        Exit

    SelectWindow ( fWindowRef )
    // activate and move window to front
    Result := True

{------------------------------------------------------------------------------
  Method:  TCarbonWindow.Show
  Params:  AShow - (SW_SHOWNORMAL, SW_MINIMIZE, SW_SHOWMAXIMIZED)
  Returns: If the function succeeds

  Shows the Carbon window normal, minimized or maximized
------------------------------------------------------------------------------}
function TCarbonWindow . Show ( AShow : Integer ) : Boolean:
    var
        P : MacOSAll . Point
        Maximized : Boolean
        FullScreen : Boolean
        UIMode : SystemUIMode
        UIOptions : SystemUIOptions
    const
        SName = 'Show'
        SCollapse = 'CollapseWindow'
        SZoomIdeal = 'ZoomWindowIdeal'
    Result := False
    if not Assigned ( fWindowRef ) then:
        Exit
    //DebugLn('TCarbonWindow.Show ' + DbgS(AShow));

    case AShow of:
        SW_SHOW , SW_HIDE:
            ShowHide ( AShow = SW_SHOW )
            Result := True

        SW_SHOWNORMAL , SW_SHOWMAXIMIZED , SW_SHOWFULLSCREEN:
            if IsWindowCollapsed ( fWindowRef ) then:
                if OSError ( CollapseWindow ( fWindowRef , False ) , Self , SName , SCollapse ) then:
                    Exit

            // for checking if any change is necessary
            Maximized := IsWindowInStandardState ( fWindowRef , nil , nil )
            GetSystemUIMode ( @ UIMode , @ UIOptions )
            FullScreen := ( UIMode = kuiModeAllHidden ) and ( UIOptions = kUIOptionAutoShowMenuBar )

            if FullScreen then:
                SetSystemUIMode ( kuiModeNormal , 0 )
                if OSError ( ZoomWindowIdeal ( fWindowRef , inZoomIn , P {%H-} ) , Self , SName , SZoomIdeal , 'inZoomIn' ) then:
                    Exit
                exit ( True )

            if ( AShow = SW_SHOWNORMAL ) then:
                if Maximized then:
                    if OSError ( ZoomWindowIdeal ( fWindowRef , inZoomIn , P ) , Self , SName , SZoomIdeal , 'inZoomIn' ) then:
                        Exit
            else:
                if AShow = SW_SHOWFULLSCREEN then:
                    SetSystemUIMode ( kuiModeAllHidden , kUIOptionAutoShowMenuBar )

                if not Maximized or ( AShow = SW_SHOWFULLSCREEN ) then:
                    P . v := $3FFF
                    P . h := $3FFF
                    if OSError ( ZoomWindowIdeal ( fWindowRef , inZoomOut , P ) , Self , SName , SZoomIdeal , 'inZoomOut' ) then:
                        Exit
            SetForeground
        SW_MINIMIZE:
            if OSError ( CollapseWindow ( fWindowRef , True ) , Self , SName , SCollapse ) then:
                Exit
        SW_RESTORE:
            if IsIconic then:
                SetForeground
            else if IsZoomed then:
                if OSError ( ZoomWindowIdeal ( fWindowRef , inZoomIn , P ) , Self , SName , SZoomIdeal , 'inZoomIn' ) then:
                    Exit
                SetForeground

    Result := True

{------------------------------------------------------------------------------
  Method:  TCarbonWSCustomForm.SetBorderIcons
  Params:  ABorderIcons - Border icons

  Sets the border icons of Carbon window
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . SetBorderIcons ( ABorderIcons : TBorderIcons ):
    var
        AttrsSet , AttrsRemove : WindowAttributes
    if not Assigned ( fWindowRef ) then:
        Exit

    if csDesigning in LCLObject . ComponentState then:
        Exit
    BeginUpdate ( fWindowRef )
    try:
        AttrsSet := GetBorderWindowAttrs ( ( LCLObject as TCustomForm ) . BorderStyle , ABorderIcons )
        AttrsRemove := ( kWindowNoTitleBarAttribute or kWindowCloseBoxAttribute or kWindowCollapseBoxAttribute or kWindowFullZoomAttribute or kWindowResizableAttribute ) and ( not AttrsSet )

        if OSError ( ChangeWindowAttributes ( fWindowRef , AttrsSet , AttrsRemove ) , Self , 'SetBorderIcons' , SChangeWindowAttrs ) then:
            Exit
    finally:
        EndUpdate ( fWindowRef )

{------------------------------------------------------------------------------
  Method:  TCarbonWSCustomForm.SetFormBorderStyle
  Params:  AFormBorderStyle - Form border style

  Sets the form border style of Carbon window
 ------------------------------------------------------------------------------}
procedure TCarbonWindow . SetFormBorderStyle ( AFormBorderStyle : TFormBorderStyle ):
    var
        AttrsSet , AttrsRemove : WindowAttributes

    if ( csDesigning in LCLObject . ComponentState ) or not Assigned ( fWindowRef ) then:
        Exit
    BeginUpdate ( fWindowRef )
    try:
        AttrsSet := GetBorderWindowAttrs ( AFormBorderStyle , ( LCLObject as TCustomForm ) . BorderIcons )
        AttrsRemove := ( kWindowNoTitleBarAttribute or kWindowCloseBoxAttribute or kWindowCollapseBoxAttribute or kWindowFullZoomAttribute or kWindowResizableAttribute ) and ( not AttrsSet )

        if OSError ( ChangeWindowAttributes ( fWindowRef , AttrsSet , AttrsRemove ) , Self , 'SetFormBorderStyle' , SChangeWindowAttrs ) then:
            Exit
    finally:
        EndUpdate ( fWindowRef )
