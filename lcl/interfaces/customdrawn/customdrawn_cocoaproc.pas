unit customdrawn_cocoaproc

{$mode objfpc}
{$H+}
{$include customdrawndefines.inc}

interface

// rtl+ftl
// Custom Drawn Canvas
// Libs
//
uses Types , Classes , SysUtils , Math , CGGeometry , fpimage , fpcanvas , IntfGraphics , lazcanvas , customdrawnproc , MacOSAll , CocoaAll , CocoaUtils , CocoaGDIObjects , LazSysUtils , LMessages , StdCtrls , LCLIntf , Forms , Controls , LCLMessageGlue , WSControls , LCLType , LCLProc , GraphType

type
    TCocoaForm = objcclass
    TCocoaCustomControl = objcclass

    TCocoaWindow = class ( TCDForm ):
        public
        CocoaForm : TCocoaForm
        ClientArea : TCocoaCustomControl

    { TCocoaForm }

    TCocoaForm = objcclass ( NSWindow , NSWindowDelegateProtocol ):
        protected
        function windowShouldClose ( sender : id ) : LongBool; message 'windowShouldClose:';
        procedure windowWillClose ( notification : NSNotification ); message 'windowWillClose:';
        procedure windowDidBecomeKey ( notification : NSNotification ); message 'windowDidBecomeKey:';
        procedure windowDidResignKey ( notification : NSNotification ); message 'windowDidResignKey:';
        procedure windowDidResize ( notification : NSNotification ); message 'windowDidResize:';
        public
        WindowHandle : TCocoaWindow
        // Mouse events
        function acceptsFirstResponder : Boolean; override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseEntered ( event : NSEvent ); override;
        procedure mouseExited ( event : NSEvent ); override;
        // Keyboard events
        procedure mouseMoved ( event : NSEvent ); override;
        procedure keyDown ( theEvent : NSEvent ); override;
        procedure keyUp ( theEvent : NSEvent ); override;
        //
        function MacKeyCodeToLCLKey ( AKeyEvent : NSEvent ; var SendKeyUpDown , SendChar : Boolean ; var AUTF8Char : TUTF8Char ) : Word; message 'MacKeyCodeToLCLKey:sendkey:sendchar:AUTF8Char:';
        function lclIsVisible : Boolean; message 'lclIsVisible';
        procedure lclInvalidateRect ( const r : TRect ); message 'lclInvalidateRect:';
        procedure lclInvalidate; message 'lclInvalidate';
        procedure lclLocalToScreen ( var X , Y : Integer ); message 'lclLocalToScreen::';
        function lclFrame : TRect; message 'lclFrame';
        procedure lclSetFrame ( const r : TRect ); message 'lclSetFrame:';
        function lclClientFrame : TRect; message 'lclClientFrame';
        // callback routines
        procedure lclSetClientFrame ( const r : TRect ); message 'lclSetClientFrame:';
        procedure CallbackActivate; message 'CallbackActivate';
        procedure CallbackDeactivate; message 'CallbackDeactivate';
        procedure CallbackCloseQuery ( var CanClose : Boolean ); message 'CallbackCloseQuery:';
        // Accessibility
        procedure CallbackResize; message 'CallbackResize';
        function accessibilityAttributeValue ( attribute : NSString ) : id; override;

    { TCocoaCustomControl }

    TCocoaCustomControl = objcclass ( NSControl ):
        public
        //callback  : TCommonCallback;
        WindowHandle : TCocoaWindow
        Context : TCocoaContext
        procedure drawRect ( dirtyRect : NSRect ); override;
        procedure Draw ( ControlContext : NSGraphicsContext ; const Abounds , dirty : NSRect ); message 'draw:Context:bounds:';
        public
        // Keyboard events
        function acceptsFirstResponder : Boolean; override;
        procedure keyDown ( theEvent : NSEvent ); override;
        //
        procedure keyUp ( theEvent : NSEvent ); override;
        //
        function lclInitWithCreateParams ( const AParams : TCreateParams ) : id; message 'lclInitWithCreateParams:';
        function lclIsVisible : Boolean; message 'lclIsVisible';
        procedure lclInvalidateRect ( const r : TRect ); message 'lclInvalidateRect:';
        procedure lclInvalidate; message 'lclInvalidate';
        procedure lclLocalToScreen ( var X , Y : Integer ); message 'lclLocalToScreen::';
        function lclParent : id; message 'lclParent';
        function lclFrame : TRect; message 'lclFrame';
        procedure lclSetFrame ( const r : TRect ); message 'lclSetFrame:';
        // Accessibility
        function lclClientFrame : TRect; message 'lclClientFrame';
        class function LazRoleToCocoaRole ( ALazRole : TLazAccessibilityRole ) : NSString; message 'LazRoleToCocoaRole:';
        function accessibilityAttributeValue ( attribute : NSString ) : id; override;
        function accessibilityFocusedUIElement : id; override;

    TSelectionInfo = class:
        public
        SelectedText : string
        CaretPos : TPoint
        SelLength : Integer
        SelStart : Integer

    TVisibleTextInfo = class:
        public
        VisibleLineStart , VisibleLineCount : Integer
        // now as a character index in relation to the entire text string
        VisibleTextStart , VisibleTextLength : Integer

    { TCocoaAccessibleObject }

    TCocoaAccessibleObject = objcclass ( NSObject ):
        public
        // Accessibility
        LCLControl : TControl
        LCLAcc : TLazAccessibleObject
        //
        LCLInjectedControl : TCustomControl
        LCLBaseControl : TCDBaseControl
        procedure ReadInjectedAndBaseControl; message 'ReadInjectedAndBaseControl';
        function GetSelectedTextInfo : TSelectionInfo; message 'GetSelectedTextInfo';
        //NSAccessibilityCategory = objccategory external (NSObject)
        function GetVisibleTextInfo : TVisibleTextInfo; message 'GetVisibleTextInfo';
        function accessibilityAttributeNames : NSArray; override;
        function accessibilityAttributeValue ( attribute : NSString ) : id; override;
        function accessibilityIsAttributeSettable ( attribute : NSString ) : Boolean; override;
        procedure accessibilitySetValue_forAttribute ( _value : id ; attribute : NSString ); override;
        function accessibilityParameterizedAttributeNames : NSArray; override;
        function accessibilityAttributeValue_forParameter ( attribute : NSString ; parameter : id ) : id; override;
        function accessibilityActionNames : NSArray; override;
        function accessibilityActionDescription ( action : NSString ) : NSString; override;
        procedure accessibilityPerformAction ( action : NSString ); override;
        function accessibilityIsIgnored : Boolean; override;
        function accessibilityHitTest ( point : NSPoint ) : id; override;
        {function accessibilityIndexOfChild(child: id): NSUInteger; message 'accessibilityIndexOfChild:';
    function accessibilityArrayAttributeCount(attribute: NSString): NSUInteger; message 'accessibilityArrayAttributeCount:';
    function accessibilityArrayAttributeValues_index_maxCount(attribute: NSString; index: NSUInteger; maxCount: NSUInteger): NSArray; message 'accessibilityArrayAttributeValues:index:maxCount:';}
        function accessibilityFocusedUIElement : id; override;

    { TCocoaMenu }

    TCocoaMenu = objcclass ( NSMenu ):
        public
        procedure lclItemSelected ( sender : id ); message 'lclItemSelected:';

    { TCocoaMenuItem }

    TCocoaMenuItem = objcclass ( NSMenuItem ):
        public
        procedure lclItemSelected ( sender : id ); message 'lclItemSelected:';

procedure SetViewDefaults ( AView : NSView )

function Cocoa_RawImage_CreateBitmaps ( const ARawImage : TRawImage ; out ABitmap , AMask : HBitmap ; ASkipMask : Boolean ) : Boolean
function RawImage_DescriptionToBitmapType ( ADesc : TRawImageDescription ; out bmpType : TCocoaBitmapType ) : Boolean

function CalcNSWindowStyle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : NSUInteger
function LCLCoordToCocoa ( AControl : TControl ; ACoord : TPoint ) : NSPoint
function CocoaCoordToLCL ( AControl : TControl ; ACoord : NSPoint ) : TPoint

implementation

uses customdrawnwsforms , customdrawnprivate

(*
About Mac Key codes:
unfortunately, mac key codes are keyboard specific:
that is, there is no universal VK_A, but every keyboard has its code for VK_A
Key codes depend on physical key position on the keyboard: considering a
QWERTY keyboard and an AZERTY one, keycode(Q) of first one = keycode(A) of
the second one, and so on.
For "printable" keys we can rely on kEventParamKeyMacCharCodes and
kEventParamKeyUnicodes event parameters to obtain an ascii/unicode value
that we can translate to the appropriate VK_ code
For non printable keys (Function, ins, arrow and so on...) we use the raw
keycodes, since it looks like they are constant across all keyboards

So, here are constants for non-printable keys (MK means "Mac Key").
These constants were extracted using KeyCodes program by Peter Maurer
(http://www.petermaurer.de/nasi.php?section=keycodes)

Some keys were taken from the ancient "Macintosh Toolbox Essentials", page 87
http://developer.apple.com/documentation/mac/pdf/MacintoshToolboxEssentials.pdf
*)

const
    MK_ENTER = $24
    MK_SPACE = $31
    MK_ESC = $35
    MK_F1 = $7A
    MK_F2 = $78
    MK_F3 = $63
    MK_F4 = $76
    MK_F5 = $60
    MK_F6 = $61
    MK_F7 = $62
    MK_F8 = $64
    MK_F9 = $65
    MK_F10 = $6D
    MK_F11 = $67
    MK_F12 = $6F
    MK_F13 = $69
    MK_PRNSCR = MK_F13
    //Print screen = F13
    MK_F14 = $6B
    MK_SCRLOCK = MK_F14
    //Scroll Lock = F14
    MK_F15 = $71
    MK_PAUSE = MK_F15
    //Pause = F15
    MK_POWER = $7F7F
    MK_TAB = $30
    MK_INS = $72
    MK_HELP = MK_INS
    //old macs call this key "help"
    MK_DEL = $75
    MK_HOME = $73
    MK_END = $77
    MK_PAGUP = $74
    MK_PAGDN = $79
    MK_UP = $7E
    MK_DOWN = $7D
    MK_LEFT = $7B
    MK_RIGHT = $7C
    MK_NUMLOCK = $47
    MK_NUMPAD0 = $52
    MK_NUMPAD1 = $53
    MK_NUMPAD2 = $54
    MK_NUMPAD3 = $55
    MK_NUMPAD4 = $56
    MK_NUMPAD5 = $57
    MK_NUMPAD6 = $58
    MK_NUMPAD7 = $59
    MK_NUMPAD8 = $5b
    MK_NUMPAD9 = $5c
    MK_PADEQUALS = $51
    //only present in old mac keyboards?
    MK_PADDIV = $4B
    MK_PADMULT = $43
    MK_PADSUB = $4E
    MK_PADADD = $45
    MK_PADDEC = $41
    MK_PADENTER = $4C
    //enter on numeric keypad
    MK_BACKSPACE = $33
    MK_CAPSLOCK = $39

    //Modifiers codes - you'll never get these directly

    MK_SHIFTKEY = $38
    MK_CTRL = $3B
    MK_ALT = $3A
    MK_OPTION = MK_ALT
    MK_COMMAND = $37
    MK_APPLE = MK_COMMAND

    MK_TILDE = 50
    // `/~ key
    MK_MINUS = 27
    // -/_ key
    MK_EQUAL = 24
    // =/+ key
    MK_BACKSLASH = 42
    // \ | key
    MK_LEFTBRACKET = 33
    // [ { key
    MK_RIGHTBRACKET = 30
    // ] } key
    MK_SEMICOLON = 41
    // ; : key
    MK_QUOTE = 39
    // ' " key
    MK_COMMA = 43
    // , < key
    MK_PERIOD = 47
    // . > key
    MK_SLASH = 44
    // / ? key

function Cocoa_RawImage_CreateBitmaps ( const ARawImage : TRawImage ; out ABitmap , AMask : HBitmap ; ASkipMask : Boolean ) : Boolean:
    const
        ALIGNMAP : array [ TRawImageLineEnd ] of TCocoaBitmapAlignment = ( cbaByte , cbaByte , cbaWord , cbaDWord , cbaQWord , cbaDQWord )
    var
        ADesc : TRawImageDescription absolute ARawImage . Description
        bmpType : TCocoaBitmapType
    Result := RawImage_DescriptionToBitmapType ( ADesc , bmpType )
    if not Result then:
        debugln ( [ 'TCarbonWidgetSet.RawImage_CreateBitmaps TODO Depth=' , ADesc . Depth , ' alphaprec=' , ADesc . AlphaPrec , ' byteorder=' , ord ( ADesc . ByteOrder ) , ' alpha=' , ADesc . AlphaShift , ' red=' , ADesc . RedShift , ' green=' , adesc . GreenShift , ' blue=' , adesc . BlueShift ] )
        exit
    ABitmap := HBITMAP ( TCocoaBitmap . Create ( ADesc . Width , ADesc . Height , ADesc . Depth , ADesc . BitsPerPixel , ALIGNMAP [ ADesc . LineEnd ] , bmpType , ARawImage . Data ) )

    if ASkipMask or ( ADesc . MaskBitsPerPixel = 0 ) then:
        AMask := 0
    else:
        AMask := HBITMAP ( TCocoaBitmap . Create ( ADesc . Width , ADesc . Height , 1 , ADesc . MaskBitsPerPixel , ALIGNMAP [ ADesc . MaskLineEnd ] , cbtMask , ARawImage . Mask ) )

    Result := True

function RawImage_DescriptionToBitmapType ( ADesc : TRawImageDescription ; out bmpType : TCocoaBitmapType ) : Boolean:
    Result := False

    if ADesc . Format = ricfGray then:
        if ADesc . Depth = 1 then:
            bmpType := cbtMono
        else:
            bmpType := cbtGray
    else if ADesc . Depth = 1 then:
        bmpType := cbtMono
    else if ADesc . AlphaPrec <> 0 then:
        if ADesc . ByteOrder = riboMSBFirst then:
            if ( ADesc . AlphaShift = 24 ) and ( ADesc . RedShift = 16 ) and ( ADesc . GreenShift = 8 ) and ( ADesc . BlueShift = 0 ) then:
                bmpType := cbtARGB
            else if ( ADesc . AlphaShift = 0 ) and ( ADesc . RedShift = 24 ) and ( ADesc . GreenShift = 16 ) and ( ADesc . BlueShift = 8 ) then:
                bmpType := cbtRGBA
            else if ( ADesc . AlphaShift = 0 ) and ( ADesc . RedShift = 8 ) and ( ADesc . GreenShift = 16 ) and ( ADesc . BlueShift = 24 ) then:
                bmpType := cbtBGRA
            else:
                Exit
        else:
            if ( ADesc . AlphaShift = 24 ) and ( ADesc . RedShift = 16 ) and ( ADesc . GreenShift = 8 ) and ( ADesc . BlueShift = 0 ) then:
                bmpType := cbtBGRA
            else if ( ADesc . AlphaShift = 0 ) and ( ADesc . RedShift = 8 ) and ( ADesc . GreenShift = 16 ) and ( ADesc . BlueShift = 24 ) then:
                bmpType := cbtARGB
            else if ( ADesc . AlphaShift = 24 ) and ( ADesc . RedShift = 0 ) and ( ADesc . GreenShift = 8 ) and ( ADesc . BlueShift = 16 ) then:
                bmpType := cbtRGBA
            else:
                Exit
    else:
        bmpType := cbtRGB

    Result := True

function CalcNSWindowStyle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : NSUInteger:
    var
        lForm : TCustomForm absolute AWinControl
    case lForm . BorderStyle of:
        bsNone:
            Result := NSBorderlessWindowMask
        bsSingle:
            Result := NSTitledWindowMask or NSClosableWindowMask
        // bsToolWindow should be created by building a NSPanel instead of a NSWindow
        bsToolWindow:
            Result := NSTitledWindowMask or NSClosableWindowMask
        bsSizeToolWin:
            Result := NSClosableWindowMask or NSResizableWindowMask
        else:
            Result := NSTitledWindowMask or NSClosableWindowMask or NSResizableWindowMask

    if biMinimize in lForm . BorderIcons then:
        Result := Result or NSMiniaturizableWindowMask

function LCLCoordToCocoa ( AControl : TControl ; ACoord : TPoint ) : NSPoint:
    Result . x := ACoord . X
    Result . y := Screen . Height - ACoord . Y
    if AControl <> nil then:
        Result . y := Result . y - AControl . Height

function CocoaCoordToLCL ( AControl : TControl ; ACoord : NSPoint ) : TPoint:

{ TCocoaForm }

function TCocoaForm . windowShouldClose ( sender : id ) : LongBool:
    var
        canClose : Boolean
    canClose := true
    CallbackCloseQuery ( canClose )
    Result := canClose

procedure TCocoaForm . windowWillClose ( notification : NSNotification ):
    LCLSendCloseUpMsg ( WindowHandle . LCLForm )

procedure TCocoaForm . windowDidBecomeKey ( notification : NSNotification ):
    CallbackActivate

procedure TCocoaForm . windowDidResignKey ( notification : NSNotification ):
    CallbackDeactivate

procedure TCocoaForm . windowDidResize ( notification : NSNotification ):
    CallbackResize

function TCocoaForm . acceptsFirstResponder : Boolean:
    Result := true

procedure TCocoaForm . mouseUp ( event : NSEvent ):
    var
        mp : NSPoint
    mp := event . locationInWindow
    mp . y := NSView ( event . window . contentView ) . bounds . size . height - mp . y
    callbackMouseUp ( WindowHandle , round ( mp . x ) , round ( mp . y ) , mbLeft )
    inherited mouseUp ( event )

procedure TCocoaForm . mouseDown ( event : NSEvent ):
    var
        mp : NSPoint
    mp := event . locationInWindow
    mp . y := NSView ( event . window . contentView ) . bounds . size . height - mp . y
    callbackMouseDown ( WindowHandle , round ( mp . x ) , round ( mp . y ) , mbLeft )
    inherited mouseDown ( event )

procedure TCocoaForm . mouseDragged ( event : NSEvent ):
    var
        mp : NSPoint
    mp := event . locationInWindow
    mp . y := NSView ( event . window . contentView ) . bounds . size . height - mp . y
    callbackMouseMove ( WindowHandle , round ( mp . x ) , round ( mp . y ) )
    inherited mouseMoved ( event )

procedure TCocoaForm . mouseMoved ( event : NSEvent ):
    var
        mp : NSPoint
    mp := event . locationInWindow
    mp . y := NSView ( event . window . contentView ) . bounds . size . height - mp . y
    callbackMouseMove ( WindowHandle , round ( mp . x ) , round ( mp . y ) )
    inherited mouseMoved ( event )

procedure TCocoaForm . keyDown ( theEvent : NSEvent ):
    var
        lKey : Word
        lUTF8Char : TUTF8Char
        lSendKey , lSendChar : Boolean
    //inherited keyDown(theEvent); Don't call inherited or else Cocoa will think you didn't handle the event and beep on key input
    lKey := MacKeyCodeToLCLKey ( theEvent , lSendKey , lSendChar , lUTF8Char )
    {$ifdef VerboseCDKeyInput}
    DebugLn ( Format ( '[TCocoaForm] KeyDown CocoaKeyCode=%x UTF8Char=%s' , [ theEvent . keyCode ( ) , lUTF8Char ] ) )
    {$endif}
    if lSendKey then:
        CallbackKeyDown ( WindowHandle , lKey )
    if lSendChar then:
        CallbackKeyChar ( WindowHandle , 0 , lUTF8Char )

procedure TCocoaForm . keyUp ( theEvent : NSEvent ):
    var
        lKey : Word
        lUTF8Char : TUTF8Char
        lSendKey , lSendChar : Boolean
    //inherited keyUp(theEvent); Don't call inherited or else Cocoa will think you didn't handle the event and beep on key input
    lKey := MacKeyCodeToLCLKey ( theEvent , lSendKey , lSendChar , lUTF8Char )
    if lSendKey then:
        CallbackKeyUp ( WindowHandle , lKey )

function TCocoaForm . MacKeyCodeToLCLKey ( AKeyEvent : NSEvent ; var SendKeyUpDown , SendChar : Boolean ; var AUTF8Char : TUTF8Char ) : Word:
    var
        KeyCode : Word
        ExtendedKeysSupport : Boolean
        {  TextLen : UInt32;
  CharLen : integer;}
        characters : string
        charactersIgnoringModifiers : string
        (*  widebuf: array[1..2] of widechar;
  U: Cardinal;
  Layout: UCKeyboardLayoutPtr;
  KeyboardLayout: KeyboardLayoutRef;*)
    SendKeyUpDown := False
    SendChar := False
    Result := VK_UNKNOWN
    AUTF8Char := ''
    ExtendedKeysSupport := Application . ExtendedKeysSupport

    // Obtain data from the event
    KeyCode := AKeyEvent . keyCode ( )
    characters := NSStringToString ( AKeyEvent . characters ( ) )
    charactersIgnoringModifiers := NSStringToString ( AKeyEvent . charactersIgnoringModifiers ( ) )

    //  IsSysKey:=(GetCurrentEventKeyModifiers and cmdKey)>0;

    //non-printable keys (see mackeycodes.inc)
    //for these keys, only send keydown/keyup (not char or UTF8KeyPress)
    case KeyCode of:
        MK_F1:
            Result := VK_F1
        MK_F2:
            Result := VK_F2
        MK_F3:
            Result := VK_F3
        MK_F4:
            Result := VK_F4
        MK_F5:
            Result := VK_F5
        MK_F6:
            Result := VK_F6
        MK_F7:
            Result := VK_F7
        MK_F8:
            Result := VK_F8
        MK_F9:
            Result := VK_F9
        MK_F10:
            Result := VK_F10
        MK_F11:
            Result := VK_F11
        MK_F12:
            Result := VK_F12
        {    MK_F13      : Result:=VK_SNAPSHOT;
    MK_F14      : Result:=VK_SCROLL;
    MK_F15      : Result:=VK_PAUSE;}
        MK_POWER:
            Result := VK_LCL_POWER
        MK_TAB:
            Result := VK_TAB
        //strangely enough, tab is "non printable"
        MK_INS:
            Result := VK_INSERT
        MK_DEL:
            Result := VK_DELETE
        MK_HOME:
            Result := VK_HOME
        MK_END:
            Result := VK_END
        MK_PAGUP:
            Result := VK_PRIOR
        MK_PAGDN:
            Result := VK_NEXT
        MK_UP:
            Result := VK_UP
        MK_DOWN:
            Result := VK_DOWN
        MK_LEFT:
            Result := VK_LEFT
        MK_RIGHT:
            Result := VK_RIGHT
        MK_NUMLOCK:
            Result := VK_NUMLOCK
        MK_BACKSPACE:
            Result := VK_BACK
        //    MK_CAPSLOCK : Result:= VK_CAPSLOCK; <- We don't seam to receive it at all
        //Modifiers codes - you'll never get these directly
        {MK_SHIFTKEY  = $38;
    MK_CTRL      = $3B;
    MK_ALT       = $3A; MK_OPTION = MK_ALT;
    MK_COMMAND   = $37; MK_APPLE  = MK_COMMAND;}

    if Result <> VK_UNKNOWN then:
        //stop here, we won't send char or UTF8KeyPress
        SendKeyUpDown := true
        Exit

    // Now other keys which might also send utf8keypress

    case KeyCode of:
        MK_NUMPAD0:
            Result := VK_NUMPAD0
        MK_NUMPAD1:
            Result := VK_NUMPAD1
        MK_NUMPAD2:
            Result := VK_NUMPAD2
        MK_NUMPAD3:
            Result := VK_NUMPAD3
        MK_NUMPAD4:
            Result := VK_NUMPAD4
        MK_NUMPAD5:
            Result := VK_NUMPAD5
        MK_NUMPAD6:
            Result := VK_NUMPAD6
        MK_NUMPAD7:
            Result := VK_NUMPAD7
        MK_NUMPAD8:
            Result := VK_NUMPAD8
        MK_NUMPAD9:
            Result := VK_NUMPAD9
        MK_PADDIV:
            Result := VK_DIVIDE
        MK_PADMULT:
            Result := VK_MULTIPLY
        MK_PADSUB:
            Result := VK_SUBTRACT
        MK_PADADD:
            Result := VK_ADD
        MK_PADDEC:
            Result := VK_DECIMAL
        MK_PADENTER:
            Result := VK_RETURN
            AUTF8Char := #13
        MK_TILDE:
            Result := VK_LCL_TILDE
        // `/~ key
        MK_MINUS:
            Result := VK_LCL_MINUS
        MK_EQUAL:
            Result := VK_LCL_EQUAL
        MK_BACKSLASH:
            Result := VK_LCL_BACKSLASH
        MK_LEFTBRACKET:
            Result := VK_LCL_OPEN_BRACKET
        MK_RIGHTBRACKET:
            Result := VK_LCL_CLOSE_BRACKET
        MK_SEMICOLON:
            Result := VK_LCL_SEMI_COMMA
        MK_QUOTE:
            Result := VK_LCL_QUOTE
        MK_COMMA:
            Result := VK_LCL_COMMA
        MK_PERIOD:
            Result := VK_LCL_POINT
        MK_SLASH:
            Result := VK_LCL_SLASH

    if Result <> VK_UNKNOWN then:
        SendKeyUpDown := true

    if AUTF8Char <> '' then:
        SendChar := True
        Exit

    if Length ( charactersIgnoringModifiers ) = 1 then:
        case charactersIgnoringModifiers [ 1 ] of:
            'a' .. 'z':
                Result := VK_A + ord ( charactersIgnoringModifiers [ 1 ] ) - ord ( 'a' )
                AUTF8Char := charactersIgnoringModifiers
            'A' .. 'Z':
                Result := ord ( charactersIgnoringModifiers [ 1 ] )
                AUTF8Char := charactersIgnoringModifiers
            #27:
                Result := VK_ESCAPE
            #8:
                Result := VK_BACK
            ' ':
                Result := VK_SPACE
                AUTF8Char := charactersIgnoringModifiers
            #13:
                Result := VK_RETURN
            '0' .. '9':
                Result := VK_0 + ord ( charactersIgnoringModifiers [ 1 ] ) - ord ( '0' )
                AUTF8Char := charactersIgnoringModifiers

    if Result <> VK_UNKNOWN then:
        SendKeyUpDown := true
    if AUTF8Char <> '' then:
        SendChar := True

    if Length ( characters ) > 1 then:
        // ToDo: Merge the accents into the UTF-8 character if necessary
        AUTF8Char := characters
        //
        SendChar := True

    if Result = VK_UNKNOWN then:
        DebugLn ( '[MacKeyCodeToLCLKey] Unknown Key! KeyCode=%d characters=%s charactersIgnoringModifiers=%s' , [ KeyCode , characters , charactersIgnoringModifiers ] )

procedure TCocoaForm . mouseEntered ( event : NSEvent ):
    inherited mouseEntered ( event )

procedure TCocoaForm . mouseExited ( event : NSEvent ):
    inherited mouseExited ( event )

function TCocoaForm . lclIsVisible : Boolean:
    Result := isVisible

procedure TCocoaForm . lclInvalidateRect ( const r : TRect ):
    contentView . lclInvalidateRect ( r )

procedure TCocoaForm . lclInvalidate:
    contentView . lclInvalidate

procedure TCocoaForm . lclLocalToScreen ( var X , Y : Integer ):
    var
        f : NSRect
    if Assigned ( screen ) then:
        f := frame
        x := Round ( f . origin . x + x )
        y := Round ( screen . frame . size . height - f . size . height - f . origin . y )

function TCocoaForm . lclFrame : TRect:
    if Assigned ( screen ) then:
        NSToLCLRect ( frame , screen . frame . size . height , Result )
    else:
        NSToLCLRect ( frame , Result )

procedure TCocoaForm . lclSetFrame ( const r : TRect ):
    var
        ns : NSRect
    if Assigned ( screen ) then:
        LCLToNSRect ( r , screen . frame . size . height , ns )
    else:
        LCLToNSRect ( r , ns )
    setFrame_display ( ns , isVisible )

function TCocoaForm . lclClientFrame : TRect:
    var
        wr : NSRect
        b : CGGeometry . CGRect
    wr := frame
    b := contentView . frame
    Result . Left := Round ( b . origin . x )
    Result . Top := Round ( wr . size . height - b . origin . y )
    Result . Right := Round ( b . origin . x + b . size . width )
    Result . Bottom := Round ( Result . Top + b . size . height )

procedure TCocoaForm . lclSetClientFrame ( const r : TRect ):
    var
        ns , lAdjustedRect : NSRect
        lTitleBarHeight : Single
    if Assigned ( screen ) then:
        LCLToNSRect ( r , screen . frame . size . height , ns )
    else:
        LCLToNSRect ( r , ns )
    // LCL coordinates are for the client area of the Window, while setFrame_display
    // includes the title bar too, so we need to consider this here, but in a clever
    // way, as to keep the window position the same
    lAdjustedRect := frameRectForContentRect ( ns )
    lTitleBarHeight := lAdjustedRect . size . height - ns . size . height
    ns . origin . y := ns . origin . y - lTitleBarHeight
    ns . size . height := lAdjustedRect . size . height

    setFrame_display ( ns , isVisible )

procedure TCocoaForm . CallbackActivate:
    LCLSendActivateMsg ( WindowHandle . LCLForm , WA_ACTIVE , false )

procedure TCocoaForm . CallbackDeactivate:
    LCLSendActivateMsg ( WindowHandle . LCLForm , WA_INACTIVE , false )

procedure TCocoaForm . CallbackCloseQuery ( var CanClose : Boolean ):
    // Message results : 0 - do nothing, 1 - destroy window
    CanClose := LCLSendCloseQueryMsg ( WindowHandle . LCLForm ) > 0

procedure TCocoaForm . CallbackResize:
    var
        sz : NSSize
        r : TRect
    sz := frame . size
    TCDWSCustomForm . GetClientBounds ( TWinControl ( WindowHandle . LCLForm ) , r )
    if Assigned ( WindowHandle . LCLForm ) then:
        LCLSendSizeMsg ( WindowHandle . LCLForm , Round ( sz . width ) , Round ( sz . height ) , SIZENORMAL )

function TCocoaForm . accessibilityAttributeValue ( attribute : NSString ) : id:
    var
        lStrAttr : String
        lAResult : NSArray
        lMAResult : NSMutableArray
    Result := inherited accessibilityAttributeValue ( attribute )

    {$ifdef VerboseCDAccessibility}
    //lStrAttr := NSStringToString(attribute);
    //DebugLn('[TCocoaCustomControl.accessibilityAttributeValue] attribute='+lStrAttr);
    {$endif}

    // Cocoa by default merges the window and it's main subcontrol into 1 things
    // And Finder and other Cocoa apps follow this, so let's do it like that too
    //
    // If we want to put all items inside a sub-window in the window then we could
    // activate the code bellow, but then we have to solve parent missmatch errors which we get
    //
    // Curiously, even while not being in the list of elements,
    // TCocoaCustomControl.accessibilityAttributeValue is executed
    // as if it spoke for the window and not for itself, this adding the sub-window
    // duplicates all out accessibility entries (appear once for the window and once for the sub-window)
    (*  if attribute.isEqualToString(NSAccessibilityChildrenAttribute) then
  begin
    // Strangely Cocoa doesn't add automatically the client area to the array
    {$ifdef VerboseCDAccessibility}
    //DebugLn('[TCocoaForm.accessibilityAttributeValue] NSAccessibilityChildrenAttribute');
    {$endif}
    lAResult := NSArray(Result);
    lMAResult := lAResult.mutableCopy();
    lMAResult.addObject(WindowHandle.ClientArea);
    Result := lMAResult;
  end;  *)

{ TCocoaCustomControl }

procedure TCocoaCustomControl . drawRect ( dirtyRect : NSRect ):
    inherited drawRect ( dirtyRect )
    Draw ( NSGraphicsContext . currentContext , bounds , dirtyRect )

procedure TCocoaCustomControl . Draw ( ControlContext : NSGraphicsContext ; const Abounds , dirty : NSRect ):
    var
        lWidth , lHeight : Integer
        lBitmap , lMask : HBITMAP
        lRawImage : TRawImage
        AImage : TLazIntfImage
        ACanvas : TLazCanvas
        {$IFDEF VerboseCDPaintProfiler}
        lTimeStart , lNativeStart : TDateTime
        {$ENDIF}
    {$IFDEF VerboseCDPaintProfiler}
    lTimeStart := NowUTC ( )
    {$ENDIF}
    if not Assigned ( Context ) then:
        Context := TCocoaContext . Create

    Context . ctx := ControlContext
    lWidth := Round ( bounds . size . width )
    lHeight := Round ( bounds . size . height )
    if Context . InitDraw ( lWidth , lHeight ) then:
        // Prepare the non-native image and canvas
        UpdateControlLazImageAndCanvas ( WindowHandle . Image , WindowHandle . Canvas , lWidth , lHeight , clfRGB24UpsideDown )
        DrawFormBackground ( WindowHandle . Image , WindowHandle . Canvas , WindowHandle . LCLForm )
        WindowHandle . Canvas . NativeDC := PtrInt ( Context )

        // Draw the form
        RenderForm ( WindowHandle . Image , WindowHandle . Canvas , WindowHandle . LCLForm )

        {$IFDEF VerboseCDPaintProfiler}
        lNativeStart := NowUTC ( )
        {$ENDIF}

        // Now render it into the control
        WindowHandle . Image . GetRawImage ( lRawImage )
        Cocoa_RawImage_CreateBitmaps ( lRawImage , lBitmap , lMask , True )
        Context . DrawBitmap ( 0 , 0 , TCocoaBitmap ( lBitmap ) )
    {$IFDEF VerboseCDPaintProfiler}
    DebugLn ( Format ( '[TCocoaCustomControl.Draw] Paint LCL-CustomDrawn: %d ms Native: %d ms' , [ DateTimeToMilliseconds ( lNativeStart - lTimeStart ) , DateTimeToMilliseconds ( NowUTC ( ) - lNativeStart ) ] ) )
    {$ENDIF}

function TCocoaCustomControl . acceptsFirstResponder : Boolean:
    Result := True

procedure TCocoaCustomControl . keyDown ( theEvent : NSEvent ):
    //DebugLn('[TCocoaCustomControl] KeyDown='+IntToHex(theEvent.keyCode(), 4));
    WindowHandle . CocoaForm . keyDown ( theEvent )

procedure TCocoaCustomControl . keyUp ( theEvent : NSEvent ):
    WindowHandle . CocoaForm . keyUp ( theEvent )

function RectToViewCoord ( view : NSView ; const r : TRect ) : NSRect:
    var
        b : NSRect
    if not Assigned ( view ) then:
        Exit
    b := view . bounds
    Result . origin . x := r . Left
    Result . origin . y := b . size . height - r . Top
    Result . size . width := r . Right - r . Left
    Result . size . height := r . Bottom - r . Top

function TCocoaCustomControl . lclInitWithCreateParams ( const AParams : TCreateParams ) : id:
    var
        p : NSView
        ns : NSRect
    p := nil
    if ( AParams . WndParent <> 0 ) then:
        if ( NSObject ( AParams . WndParent ) . isKindOfClass_ ( NSView ) ) then:
            p := NSView ( AParams . WndParent )
        else if ( NSObject ( AParams . WndParent ) . isKindOfClass_ ( NSWindow ) ) then:
            p := NSWindow ( AParams . WndParent ) . contentView
    with AParams do:
        if Assigned ( p ) then:
            LCLToNSRect ( Types . Bounds ( X , Y , Width , Height ) , p . frame . size . height , ns )
        else:
            LCLToNSRect ( Types . Bounds ( X , Y , Width , Height ) , ns )

    Result := initWithFrame ( ns )
    if not Assigned ( Result ) then:
        Exit

    if Assigned ( p ) then:
        p . addSubview ( Self )
    SetViewDefaults ( Self )

function TCocoaCustomControl . lclIsVisible : Boolean:
    Result := not isHidden

procedure TCocoaCustomControl . lclInvalidateRect ( const r : TRect ):
    setNeedsDisplayInRect ( RectToViewCoord ( Self , r ) )

procedure TCocoaCustomControl . lclInvalidate:
    setNeedsDisplay_ ( True )

procedure TCocoaCustomControl . lclLocalToScreen ( var X , Y : Integer ):

function TCocoaCustomControl . lclParent : id:
    Result := superView

function TCocoaCustomControl . lclFrame : TRect:
    var
        v : NSView
    v := superview
    if Assigned ( v ) then:
        NSToLCLRect ( frame , v . frame . size . height , Result )
    else:
        NSToLCLRect ( frame , Result )

procedure TCocoaCustomControl . lclSetFrame ( const r : TRect ):
    var
        ns : NSRect
    if Assigned ( superview ) then:
        LCLToNSRect ( r , superview . frame . size . height , ns )
    else:
        LCLToNSRect ( r , ns )
    setFrame ( ns )

function TCocoaCustomControl . lclClientFrame : TRect:
    var
        r : NSRect
    r := bounds
    Result . Left := 0
    Result . Top := 0
    Result . Right := Round ( r . size . width )
    Result . Bottom := Round ( r . size . height )

class function TCocoaCustomControl . LazRoleToCocoaRole ( ALazRole : TLazAccessibilityRole ) : NSString:
    case ALazRole of:
        larAnimation:
            Result := NSAccessibilityImageRole
        larButton:
            Result := NSAccessibilityButtonRole
        larCell:
            Result := NSAccessibilityCellRole
        larChart:
            Result := NSAccessibilityImageRole
        larCheckBox:
            Result := NSAccessibilityCheckBoxRole
        larClock:
            Result := NSAccessibilityStaticTextRole
        larColorPicker:
            Result := NSAccessibilityColorWellRole
        larComboBox:
            Result := NSAccessibilityComboBoxRole
        larDateField:
            Result := NSAccessibilityStaticTextRole
        //('AXDateField');
        larGrid:
            Result := NSAccessibilityGridRole
        larGroup:
            Result := NSAccessibilityGroupRole
        larImage:
            Result := NSAccessibilityImageRole
        larLabel:
            Result := NSAccessibilityStaticTextRole
        larListBox:
            Result := NSAccessibilityListRole
        larListItem:
            Result := NSAccessibilityStaticTextRole
        larMenuBar:
            Result := NSAccessibilityMenuBarRole
        larMenuItem:
            Result := NSAccessibilityMenuItemRole
        larProgressIndicator:
            Result := NSAccessibilityProgressIndicatorRole
        larRadioButton:
            Result := NSAccessibilityRadioButtonRole
        larResizeGrip:
            Result := NSAccessibilityStaticTextRole
        // VoiceOver cannot handle AXHandle in Mac 10.6, so we fallback to AXStaticText
        larScrollBar:
            Result := NSAccessibilityScrollBarRole
        larSpinner:
            Result := NSAccessibilityIncrementorRole
        larTabControl:
            Result := NSAccessibilityTabGroupRole
        larTextEditorMultiline:
            Result := NSAccessibilityTextAreaRole
        larTextEditorSingleline:
            Result := NSAccessibilityTextFieldRole
        //  NSAccessibilityToolbarRole: NSString; cvar; external;
        larTrackBar:
            Result := NSAccessibilitySliderRole
        larTreeView:
            Result := NSAccessibilityListRole
        larTreeItem:
            Result := NSAccessibilityStaticTextRole
        larWindow:
            Result := NSAccessibilityWindowRole
        //NSAccessibilityUnknownRole;
        else:
            Result := NSAccessibilityUnknownRole

function TCocoaCustomControl . accessibilityAttributeValue ( attribute : NSString ) : id:
    var
        lStrAttr : String
        lAResult : NSArray
        lMAResult : NSMutableArray
        i : Integer
        lForm : TCustomForm
        lFormAcc , lChildAcc : TLazAccessibleObject
        lAccObject : TCocoaAccessibleObject
    Result := inherited accessibilityAttributeValue ( attribute )

    lStrAttr := NSStringToString ( attribute )
    //DebugLn('[TCocoaCustomControl.accessibilityAttributeValue] attribute='+lStrAttr);

    if attribute . isEqualToString ( NSAccessibilityRoleAttribute ) then:
        {$ifdef VerboseCDAccessibility}
        DebugLn ( '[TCocoaCustomControl.accessibilityAttributeValue] NSAccessibilityRoleAttribute' )
        {$endif}
        lForm := WindowHandle . LCLForm
        lFormAcc := lForm . GetAccessibleObject ( )
        Result := LazRoleToCocoaRole ( lFormAcc . AccessibleRole )
    else if attribute . isEqualToString ( NSAccessibilityChildrenAttribute ) then:
        {$ifdef VerboseCDAccessibility}
        lStrAttr := '[TCocoaCustomControl.accessibilityAttributeValue] NSAccessibilityChildrenAttribute'
        {$endif}
        lAResult := NSArray ( Result )
        lMAResult := NSMutableArray . arrayWithCapacity ( 0 )
        //lAResult.mutableCopy();
        lForm := WindowHandle . LCLForm
        lFormAcc := lForm . GetAccessibleObject ( )
        lChildAcc := lFormAcc . GetFirstChildAccessibleObject ( )
        while lChildAcc <> nil do:
            lAccObject := TCocoaAccessibleObject ( lChildAcc . Handle )
            if lAccObject <> nil then:
                lMAResult . addObject ( lAccObject )
                {$ifdef VerboseCDAccessibility}
                lStrAttr := lStrAttr + Format ( ' Adding object %s : %x' , [ lChildAcc . OwnerControl . ClassName , PtrUInt ( lAccObject ) ] )
                {$endif}
            lChildAcc := lFormAcc . GetNextChildAccessibleObject ( )
        {$ifdef VerboseCDAccessibility}
        DebugLn ( lStrAttr )
        {$endif}
        Result := lMAResult

function TCocoaCustomControl . accessibilityFocusedUIElement : id:
    var
        lForm : TCustomForm
        //  lFormAcc: TLazAccessibleObject;
        lActiveControl : TWinControl
    Result := inherited accessibilityFocusedUIElement ( )

    lForm := WindowHandle . LCLForm
    //  lFormAcc := lForm.GetAccessibleObject();
    lActiveControl := lForm . ActiveControl
    if lActiveControl = nil then:
        lActiveControl := lForm

    Result := id ( lActiveControl . GetAccessibleObject ( ) . Handle )

{ TCocoaAccessibleObject }

procedure TCocoaAccessibleObject . ReadInjectedAndBaseControl:
    var
        lHandle : TCDWinControl
    if not ( LCLControl is TWinControl ) then:
        Exit

    if LCLBaseControl = nil then:
        lHandle := TCDWinControl ( TWinControl ( LCLControl ) . Handle )
        LCLBaseControl := lHandle
        if lHandle <> nil then:
            LCLInjectedControl := lHandle . CDControl
        else:
            LCLInjectedControl := nil

function TCocoaAccessibleObject . GetSelectedTextInfo : TSelectionInfo:
    var
        lCustomEdit : TCustomEdit
    // initialization
    Result := TSelectionInfo . Create

    if LCLControl is TCustomEdit then:
        lCustomEdit := TCustomEdit ( LCLControl )
        Result . SelectedText := lCustomEdit . SelText
        Result . CaretPos := lCustomEdit . CaretPos
        Result . SelLength := lCustomEdit . SelLength
        Result . SelStart := lCustomEdit . SelStart

function TCocoaAccessibleObject . GetVisibleTextInfo : TVisibleTextInfo:
    var
        lCustomMemo : TCustomMemo
        lCustomEdit : TCustomEdit
        lDC : HDC
        lOldFont : HFont
        lTM : TTextMetric
        lRect : TRect
        lLines : TStrings = nil
        lScrollBar : TControlScrollbar = nil
        i : Integer
        lScrollPos , lScrollRange , lScrollPage : Integer
        lStr : String
    // initialization
    Result := TVisibleTextInfo . Create
    Result . VisibleLineCount := 1

    if LCLControl is TCustomMemo then:
        lCustomMemo := TCustomMemo ( LCLControl )
        lDC := LCLIntf . GetDC ( lCustomMemo . Handle )
        lOldFont := SelectObject ( lDC , lCustomMemo . Font . Handle )
        try:
            GetTextMetrics ( lDC , lTM )
            lRect := LCLControl . ClientRect
            Result . VisibleLineCount := ( lRect . Bottom - lRect . Top ) div ( lTM . tmHeight + lTM . tmExternalLeading )
        finally:
            SelectObject ( lDC , lOldFont )
            ReleaseDC ( lCustomMemo . Handle , lDC )

        lLines := lCustomMemo . Lines
        lScrollBar := lCustomMemo . VertScrollBar

    // With a TStrings and a ScrollBar we can get the visible range info
    if ( lLines <> nil ) and ( lScrollBar <> nil ) then:
        lScrollPos := lScrollBar . Position
        lScrollRange := lScrollBar . Range
        lScrollPage := lScrollBar . Page
        Result . VisibleLineStart := Round ( ( lScrollPos / lScrollRange ) * lLines . Count )
        Result . VisibleLineCount := Round ( ( lScrollPage / lScrollRange ) * lLines . Count )
        Result . VisibleLineCount := Min ( Result . VisibleLineCount , lLines . Count - 1 - Result . VisibleLineStart )
        // sanity correction

        // using the calculated info get the character indexes
        for i := 0 to Result . VisibleLineStart + Result . VisibleLineCount do:
            if i < Result . VisibleLineStart then:
                lStr := lLines . Strings [ i ]
                Result . VisibleTextStart := Result . VisibleTextStart + UTF8Length ( lStr ) + 1
                // +1 for the Mac line ending
            else:
                lStr := lLines . Strings [ i ]
                Result . VisibleTextLength := Result . VisibleTextLength + UTF8Length ( lStr ) + 1
                // +1 for the Mac line ending

{
  See the documentation about accessibility Roles and their required attributes:
  http://developer.apple.com/library/mac/documentation/UserExperience/Reference/Accessibility_RoleAttribute_Ref/Role.html
}
function TCocoaAccessibleObject . accessibilityAttributeNames : NSArray:
    var
        lResult : NSMutableArray
        lCocoaRole : NSString

        // Basic elements which most roles have
    procedure AddBasicAttributes:
        lResult . addObject ( NSAccessibilityDescriptionAttribute )
        lResult . addObject ( NSAccessibilityEnabledAttribute )
        lResult . addObject ( NSAccessibilityFocusedAttribute )
        lResult . addObject ( NSAccessibilityParentAttribute )
        lResult . addObject ( NSAccessibilityPositionAttribute )
        lResult . addObject ( NSAccessibilityRoleAttribute )
        lResult . addObject ( NSAccessibilitySizeAttribute )
        lResult . addObject ( NSAccessibilityTitleAttribute )
        lResult . addObject ( NSAccessibilityTopLevelUIElementAttribute )
        lResult . addObject ( NSAccessibilityWindowAttribute )

    {$ifdef VerboseCDAccessibility}
    DebugLn ( Format ( '[TCocoaAccessibleObject.accessibilityAttributeNames] Self=%x' , [ PtrUInt ( Self ) ] ) )
    {$endif}
    lResult := NSMutableArray . array_ ( )

    lCocoaRole := TCocoaCustomControl . LazRoleToCocoaRole ( LCLAcc . AccessibleRole )
    //larAnimation
    //larButton
    if lCocoaRole . isEqualToString ( NSAccessibilityButtonRole ) then:
        AddBasicAttributes ( )
        lResult . addObject ( NSAccessibilityRoleDescriptionAttribute )
    //larCell
    //larChart
    //larCheckBox
    //larClock
    //larColorPicker
    //larComboBox
    //larDateField
    //larGrid
    //larGroup
    //larImage
    //larLabel
    else if lCocoaRole . isEqualToString ( NSAccessibilityStaticTextRole ) then:
        AddBasicAttributes ( )
        lResult . addObject ( NSAccessibilityValueAttribute )
    //larListBox
    //larListItem
    //larMenuBar
    //larMenuItem
    //larProgressIndicator
    //larRadioButton
    //larResizeGrip
    //larScrollBar
    //larSpinner
    //larTabControl
    //larTextEditorMultiline
    //larTextEditorSingleline
    else if lCocoaRole . isEqualToString ( NSAccessibilityTextFieldRole ) then:
        AddBasicAttributes ( )
        lResult . addObject ( NSAccessibilityNumberOfCharactersAttribute )
        // Number of characters in an editable text field. Must not be settable.
        lResult . addObject ( NSAccessibilitySelectedTextAttribute )
        // Currently selected text of a UI element. May be settable.
        lResult . addObject ( NSAccessibilitySelectedTextRangeAttribute )
        // Position and length (in characters) of a selected portion of text in the UI element. May be settable.
        lResult . addObject ( NSAccessibilityValueAttribute )
        // The element’s value. May be settable.
        lResult . addObject ( NSAccessibilityVisibleCharacterRangeAttribute )
        // Range of characters that are scrolled into view in an editable text element. May be settable.
    else:
        //larTrackBar
        //larTreeView
        //larTreeItem
        //larWindow
        AddBasicAttributes ( )

    // This one we use to put LCL object and class names to help debugging =)
    lResult . addObject ( NSAccessibilityUnitDescriptionAttribute )

    Result := lResult

// Note that if there is an injected control we will send information about it instead
// of about the host control
function TCocoaAccessibleObject . accessibilityAttributeValue ( attribute : NSString ) : id:
    var
        lStrAttr : String
        lTmpStr : string
        //
        lSize : TSize
        lPoint : TPoint
        lBool : Boolean
        lInt : Integer
        //
        lAResult : NSArray
        lMAResult : NSMutableArray
        lNSSize : NSSize
        lNSPoint : NSPoint
        lNSRange : NSRange
        //
        i : Integer
        lChildAcc : TLazAccessibleObject
        lForm : TCustomForm
        lParent : TWinControl
        lSelInfo : TSelectionInfo
        lVisibleTextInfo : TVisibleTextInfo

    function GetControlText : string:
        Result := LCLControl . Caption

    //Result := inherited accessibilityAttributeValue(attribute); -> This raises errors, so don't
    Result := nil
    ReadInjectedAndBaseControl ( )

    lStrAttr := NSStringToString ( attribute )
    {$ifdef VerboseCDAccessibility}
    DebugLn ( Format ( ':>[TCocoaAccessibleObject.accessibilityAttributeValue] Self=%x LCLControl=%x' , [ PtrUInt ( Self ) , PtrUInt ( LCLControl ) ] ) )
    {$endif}

    //
    // Role
    //
    if attribute . isEqualToString ( NSAccessibilityRoleAttribute ) then:
        {$ifdef VerboseCDAccessibility}
        DebugLn ( ':<[TCocoaAccessibleObject.accessibilityAttributeValue] NSAccessibilityRoleAttribute' )
        {$endif}
        Result := TCocoaCustomControl . LazRoleToCocoaRole ( LCLAcc . AccessibleRole )
    //
    // RoleDescription
    //
    else if attribute . isEqualToString ( NSAccessibilityRoleDescriptionAttribute ) then:
        Result := NSStringUtf8 ( LCLControl . Caption )
    //
    // Value
    //
    // The element’s value. May be settable.
    //
    else if attribute . isEqualToString ( NSAccessibilityValueAttribute ) then:
        Result := NSStringUtf8 ( LCLControl . Caption )
    {else if attribute = NSAccessibilityMinValueAttribute: NSString; cvar; external;
  NSAccessibilityMaxValueAttribute: NSString; cvar; external;}
    //
    // Enabled
    //
    else if attribute . isEqualToString ( NSAccessibilityEnabledAttribute ) then:
        Result := NSNumber . numberWithBool ( LCLControl . Enabled )
    //
    // Focused
    //
    else if attribute . isEqualToString ( NSAccessibilityFocusedAttribute ) then:
        if LCLControl is TWinControl then:
            lBool := TWinControl ( LCLControl ) . Focused
            if ( not lBool ) and ( LCLInjectedControl <> nil ) then:
                lBool := LCLInjectedControl . Focused
            Result := NSNumber . numberWithBool ( lBool )
        else:
            Result := NSNumber . numberWithBool ( False )
    //
    // Parent
    //
    else if attribute . isEqualToString ( NSAccessibilityParentAttribute ) or attribute . isEqualToString ( NSAccessibilityTopLevelUIElementAttribute ) then:
        lParent := LCLControl . Parent
        if lParent <> nil then:
            {$ifdef VerboseCDAccessibility}
            DebugLn ( Format ( ':<[TCocoaAccessibleObject.accessibilityAttributeValue] NSAccessibilityParentAttribute Self=%s Parent=%s' , [ LCLControl . ClassName , lParent . ClassName ] ) )
            {$endif}
            // if the parent is a form, pass to the custom control
            if lParent is TCustomForm then:
                Result := TCocoaWindow ( lParent . Handle ) . CocoaForm
                //ClientArea;
                {$ifdef VerboseCDAccessibility}
                DebugLn ( ':<[TCocoaAccessibleObject.accessibilityAttributeValue] Parent is TCustomForm' )
                {$endif}
            else:
                Result := TCocoaAccessibleObject ( lParent . GetAccessibleObject ( ) . Handle )
        else:
            {$ifdef VerboseCDAccessibility}
            DebugLn ( ':<[TCocoaAccessibleObject.accessibilityAttributeValue] ERROR: Parent is nil!' )
            {$endif}
            Result := nil
    //
    // Children
    //
    else if attribute . isEqualToString ( NSAccessibilityChildrenAttribute ) or attribute . isEqualToString ( NSAccessibilityVisibleChildrenAttribute ) then:
        {$ifdef VerboseCDAccessibility}
        DebugLn ( ':[TCocoaAccessibleObject.accessibilityAttributeValue] NSAccessibilityChildrenAttribute' )
        {$endif}
        lAResult := NSArray ( Result )
        lMAResult := lAResult . mutableCopy ( )
        //if Self.LCLInjectedControl = nil then
        for i := 0 to LCLAcc . GetChildAccessibleObjectsCount ( ) - 1 do:
            lChildAcc := LCLAcc . GetChildAccessibleObject ( i )
            lMAResult . addObject ( TCocoaAccessibleObject ( lChildAcc . Handle ) )
        Result := lMAResult
    //
    // Window
    //
    else if attribute . isEqualToString ( NSAccessibilityWindowAttribute ) then:
        lForm := Forms . GetParentForm ( LCLControl )
        //Result := TCocoaAccessibleObject(lForm.GetAccessibleObject().Handle);
        Result := TCocoaWindow ( lForm . Handle ) . CocoaForm
        //ClientArea;
    else if attribute . isEqualToString ( NSAccessibilitySelectedChildrenAttribute ) then:

    //
    // Position is in screen coordinates!
    //
    else if attribute . isEqualToString ( NSAccessibilityPositionAttribute ) then:
        lPoint := LCLControl . ClientToScreen ( Types . Point ( 0 , 0 ) )
        lNSPoint := LCLCoordToCocoa ( LCLControl , lPoint )
        Result := NSValue . valueWithPoint ( lNSPoint )
        {$ifdef VerboseCDAccessibility}
        DebugLn ( Format ( ':<[TCocoaAccessibleObject.accessibilityAttributeValue] NSAccessibilityPositionAttribute Result=%d,%d' , [ lPoint . X , lPoint . Y ] ) )
        {$endif}
    //
    // Size
    //
    else if attribute . isEqualToString ( NSAccessibilitySizeAttribute ) then:
        lSize := LCLAcc . Size
        lNSSize . width := lSize . CX
        lNSSize . height := lSize . CY
        Result := NSValue . valueWithSize ( lNSSize )
        {$ifdef VerboseCDAccessibility}
        DebugLn ( Format ( ':<[TCocoaAccessibleObject.accessibilityAttributeValue] NSAccessibilitySizeAttribute Result=%d,%d' , [ lSize . CX , lSize . CY ] ) )
        {$endif}
    //
    // NumberOfCharacters
    //
    // Number of characters in an editable text field. Must not be settable.
    //
    else if attribute . isEqualToString ( NSAccessibilityNumberOfCharactersAttribute ) then:
        lTmpStr := LCLControl . Caption
        lInt := UTF8Length ( lTmpStr )
        Result := NSNumber . numberWithInt ( lInt )
        {$ifdef VerboseCDAccessibility}
        DebugLn ( Format ( ':<[TCocoaAccessibleObject.accessibilityAttributeValue] NSAccessibilityNumberOfCharactersAttribute Text=%s Result=%d' , [ lTmpStr , lInt ] ) )
        {$endif}
    //
    // SelectedText
    //
    // Currently selected text of a UI element. May be settable.
    //
    else if attribute . isEqualToString ( NSAccessibilitySelectedTextAttribute ) then:
        lSelInfo := GetSelectedTextInfo ( )
        try:
            Result := NSStringUtf8 ( lSelInfo . SelectedText )
        finally:
            lSelInfo . Free
        //{$ifdef VerboseCDAccessibility}
        //DebugLn(Format(':<[TCocoaAccessibleObject.accessibilityAttributeValue] NSAccessibilitySizeAttribute Result=%d,%d', [lSize.CX, lSize.CY]));
        //{$endif}
    //
    // SelectedTextRange
    //
    // Position and length (in characters) of a selected portion of text in the UI element. May be settable.
    //
    else if attribute . isEqualToString ( NSAccessibilitySelectedTextRangeAttribute ) then:
        lSelInfo := GetSelectedTextInfo ( )
        try:
            lNSRange . location := lSelInfo . SelStart
            lNSRange . length := lSelInfo . SelLength
            Result := NSValue . valueWithRange ( lNSRange )
        finally:
            lSelInfo . Free
        //{$ifdef VerboseCDAccessibility}
        //DebugLn(Format(':<[TCocoaAccessibleObject.accessibilityAttributeValue] NSAccessibilitySizeAttribute Result=%d,%d', [lSize.CX, lSize.CY]));
        //{$endif}
    //
    // VisibleCharacterRange
    //
    // Range of characters that are scrolled into view in an editable text element. May be settable.
    //
    else if attribute . isEqualToString ( NSAccessibilityVisibleCharacterRangeAttribute ) then:
        lVisibleTextInfo := GetVisibleTextInfo ( )
        try:
            lNSRange . location := lVisibleTextInfo . VisibleTextStart
            lNSRange . length := lVisibleTextInfo . VisibleTextLength
            Result := NSValue . valueWithRange ( lNSRange )
        finally:
            lVisibleTextInfo . Free
        //{$ifdef VerboseCDAccessibility}
        //DebugLn(Format(':<[TCocoaAccessibleObject.accessibilityAttributeValue] NSAccessibilityVisibleCharacterRangeAttribute Result=%d,%d', [lSize.CX, lSize.CY]));
        //{$endif}
    //
    // This one we use to put LCL object and class names to help debugging =)
    //
    else if attribute . isEqualToString ( NSAccessibilityUnitDescriptionAttribute ) then:
        Result := NSStringUtf8 ( LCLControl . Name + ':' + LCLControl . ClassName )

function TCocoaAccessibleObject . accessibilityIsAttributeSettable ( attribute : NSString ) : Boolean:
    {$ifdef VerboseCDAccessibility}
    DebugLn ( '[TCocoaAccessibleObject.accessibilityIsAttributeSettable]' )
    {$endif}
    Result := False

    //
    // Value - The element’s value. May be settable.
    //
    if attribute . isEqualToString ( NSAccessibilityValueAttribute ) then:
        if LCLAcc . AccessibleRole in [ larComboBox , larTextEditorMultiline , larTextEditorSingleline ] then:
            Result := True
    //
    // Always Settable attributes
    //
    else if attribute . isEqualToString ( NSAccessibilityFocusedAttribute ) or attribute . isEqualToString ( NSAccessibilitySelectedTextAttribute ) or attribute . isEqualToString ( NSAccessibilitySelectedTextRangeAttribute ) or attribute . isEqualToString ( NSAccessibilityVisibleCharacterRangeAttribute ) then:
        Result := True

procedure TCocoaAccessibleObject . accessibilitySetValue_forAttribute ( _value : id ; attribute : NSString ):
    {$ifdef VerboseCDAccessibility}
    DebugLn ( ':>[TCocoaAccessibleObject.accessibilitySetValue_forAttribute]' )
    {$endif}
    if attribute . isEqualToString ( NSAccessibilityFocusedAttribute ) then:
        {$ifdef VerboseCDAccessibility}
        DebugLn ( ':<[TCocoaAccessibleObject.accessibilitySetValue_forAttribute] Control=%s:%s Value=%d' , [ LCLControl . Name , LCLControl . ClassName , NSNumber ( value ) . intValue ( ) ] )
        {$endif}
        if not ( LCLControl is TWinControl ) then:
            Exit
        if not NSNumber ( value ) . boolValue ( ) then:
            Exit
        if LCLInjectedControl <> nil then:
            LCLInjectedControl . SetFocus ( )
        else:
            TWinControl ( LCLControl ) . SetFocus ( )
    else if attribute . isEqualToString ( NSAccessibilityValueAttribute ) then:
        LCLControl . Caption := NSStringToString ( value )

function TCocoaAccessibleObject . accessibilityParameterizedAttributeNames : NSArray:
    var
        lResult : NSMutableArray
        lCocoaRole : NSString
    lResult := NSMutableArray . array_ ( )

    lCocoaRole := TCocoaCustomControl . LazRoleToCocoaRole ( LCLAcc . AccessibleRole )

    Result := lResult

function TCocoaAccessibleObject . accessibilityAttributeValue_forParameter ( attribute : NSString ; parameter : id ) : id:
    {$ifdef VerboseCDAccessibility}
    DebugLn ( '[TCocoaAccessibleObject.accessibilityAttributeValue_forParameter]' )
    {$endif}
    Result := nil

function TCocoaAccessibleObject . accessibilityActionNames : NSArray:
    var
        lResult : NSMutableArray
        lCocoaRole : NSString
    {$ifdef VerboseCDAccessibility}
    DebugLn ( '[TCocoaAccessibleObject.accessibilityActionNames]' )
    {$endif}
    lResult := NSMutableArray . array_ ( )

    lCocoaRole := TCocoaCustomControl . LazRoleToCocoaRole ( LCLAcc . AccessibleRole )
    if lCocoaRole . caseInsensitiveCompare ( NSAccessibilityButtonRole ) = NSOrderedSame then:
        lResult . addObject ( NSAccessibilityPressAction )

    Result := lResult

function TCocoaAccessibleObject . accessibilityActionDescription ( action : NSString ) : NSString:
    if action = NSAccessibilityPressAction then:
        Result := NSSTR ( 'Press' )
    else:
        Result := NSSTR ( '' )

procedure TCocoaAccessibleObject . accessibilityPerformAction ( action : NSString ):

function TCocoaAccessibleObject . accessibilityIsIgnored : Boolean:
    Result := LCLAcc . AccessibleRole = larIgnore

function TCocoaAccessibleObject . accessibilityHitTest ( point : NSPoint ) : id:
    Result := inherited accessibilityHitTest ( point )

function TCocoaAccessibleObject . accessibilityFocusedUIElement : id:
    Result := inherited accessibilityFocusedUIElement

{ TCocoaMenu }

procedure TCocoaMenu . lclItemSelected ( sender : id ):

{ TCocoaMenuItem }

procedure TCocoaMenuItem . lclItemSelected ( sender : id ):

procedure SetViewDefaults ( AView : NSView ):
    if not Assigned ( AView ) then:
        Exit
    AView . setAutoresizingMask ( NSViewMinYMargin or NSViewMaxXMargin )

end.
