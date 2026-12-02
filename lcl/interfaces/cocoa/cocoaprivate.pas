{ $Id: $}
{                  --------------------------------------------
                  cocoaprivate.pp  -  Cocoa internal classes
                  --------------------------------------------

 This unit contains the private classhierarchy for the Cocoa implemetations

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CocoaPrivate

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$interfaces corba}
{$include cocoadefines.inc}

{.$DEFINE COCOA_DEBUG_SETBOUNDS}

interface

uses Types , Classes , SysUtils , LCLType , Controls , Forms , Graphics , LCLMessageGlue , LMessages , MacOSAll , CocoaAll , CocoaConfig , Cocoa_Extra , CocoaUtils

type

    { TCocoaKeyEventState }

    TCocoaKeyEventState = record:
        keyCode : Word
        // LCL Key Code
        charCode : Word
        // Ascii char, when possible (xx_(SYS)CHAR)
        keyData : PtrInt
        // Modifiers (ctrl, alt, mouse buttons...)
        utf8Character : TUTF8Char
        // char to send via IntfUtf8KeyPress
        shouldSendCharMessage : Boolean
        // Should we send char?
        isSysKey : Boolean
        // Is alt (option) key down?
        isKeyDown : Boolean
        handled : Boolean

        // Store state of key modifiers so that we can emulate keyup/keydown
        // of keys like control, option, command, caps lock, shift
        prevModifiers : NSUInteger
        savedModifiers : NSUInteger

    { TCocoaMouseEventState }

    TCocoaMouseEventState = record:
        isLastWheelHorz : Boolean
        lastDownUpTime : NSTimeInterval
        // the last processed mouse Event
        lastMouseWithForce : Boolean

        // todo: this should be a threadvar
        trackedControl : NSObject

    { TCocoaWidgetSetState }

    TCocoaWidgetSetState = class:
        private
        _lclSendingScrollWheelCount : Integer
        _isCocoaOnlyState : Boolean
        public
        keyEvent : TCocoaKeyEventState
        mouseEvent : TCocoaMouseEventState

        currentKeyWindow : NSWindow
        killingFocus : Boolean

        lclCaptureControl : HWND

        {$ifdef COCOALOOPHIJACK}
        // The flag is set to true once hi-jacked loop is finished (at the end of app)
        // The flag is checked in Menus to avoid "double" Cmd+Q menu
        LoopHiJackEnded : Boolean
        {$endif}
        public
        procedure releaseCapture; inline;
        procedure lclBeginSendingScrollWheel; inline;
        procedure lclEndSendingScrollWheel; inline;
        // only Cocoa Event Mechanism (no LCL Event), if the IME is in use
        function isLCLSendingScrollWheel : Boolean; inline;
        property CocoaOnlyState : Boolean read _isCocoaOnlyState write _isCocoaOnlyState

    { TCocoaViewUtil }

    TCocoaViewUtil = class:
        class function isLCLEnabled ( v : NSView ) : Boolean
        class function isLCLEnabled ( obj : NSObject ) : Boolean
        class function canLCLFocus ( v : NSView ) : Boolean
        class function getSuperViewHeight ( const view : NSView ) : CGFloat
        class procedure hideAllSubviews ( const parent : NSView )
        class procedure invalidateAllSubviews ( const view : NSView )
        class procedure addLayoutDelta ( const layout : TRect ; var frame : TRect )
        class procedure subLayoutDelta ( const layout : TRect ; var frame : TRect )
        class procedure setDefaultMargin ( const AView : NSView )
        class procedure updateFocusRing ( const cocoaControl : NSView ; const lclControl : TWinControl )
        class procedure setSize ( const ctrl : NSView ; const newHeight , miniHeight , smallHeight : Integer ; const AutoChangeFont : Boolean )
        class procedure lclOffsetWithEnclosingScrollView ( const view : NSView ; var x : Integer ; var y : Integer )

    { TCocoaControlUtil }

    TCocoaControlUtil = class:
        public
        class procedure setStringValue ( const c : NSControl ; const S : String )
        class procedure setStringValueAndSendEvent ( const ctrl : NSControl ; const text : String )
        class function getStringValue ( const c : NSControl ) : String; inline;
        class function toMacOSTitle ( const ATitle : String ) : NSString
        class procedure moveCaretToTheEnd ( const c : NSControl )

    // Some components might be using CocoaPrivate for use of LCLObjCBoolean
    // Thus this declaration needs to be here.
    LCLObjCBoolean = cocoa_extra . LCLObjCBoolean

    { ICommonCallback }

    // core event handle
    ICommonCallback = interface:
        function handleEventBeforeCocoa ( const theEvent : NSEvent ) : Boolean
        procedure handleEventAfterCocoa ( const theEvent : NSEvent )

        // mouse events
        function MouseUpDownEvent ( const Event : NSEvent ; const AForceAsMouseUp : Boolean = False ; const AOverrideBlock : Boolean = False ) : Boolean
        function MouseMove ( const Event : NSEvent ) : Boolean
        function scrollWheel ( const Event : NSEvent ) : Boolean
        procedure scroll ( const isVert : Boolean ; const Pos : Integer ; const AScrollPart : NSScrollerPart = NSScrollerNoPart )

        procedure frameDidChange ( const sender : id )
        procedure boundsDidChange ( const sender : id )

        procedure Draw ( const ctx : NSGraphicsContext ; const bounds , dirty : NSRect )
        procedure DrawOverlay ( const ctx : NSGraphicsContext ; const bounds , dirty : NSRect )

        function GetPropStorage : TStringList
        function GetContext : HDC
        function GetTarget : TObject
        function GetCallbackObject : TObject
        function HandleFrame : NSView
        // the method is called, when handle is being destroyed.
        // the callback object to stay alive a little longer than LCL object (Target)
        // thus it needs to know that LCL object has been destroyed.
        // After this called has been removed, any Cocoa events should not be
        // forwarded to LCL target
        procedure RemoveTarget

    { TCocoaLCLMessageUtil }

    TCocoaLCLMessageUtil = class:
        public
        class function deliverMessage ( const control : NSObject ; var msg ) : LRESULT
        class function deliverMessage ( const control : NSObject ; const msg : Cardinal ; const WParam : WParam ; const LParam : LParam ) : LResult

        class procedure BecomeFirstResponder ( const cb : ICommonCallback ); overload;
        class procedure BecomeFirstResponder ( const control : NSObject ); overload;
        class procedure ResignFirstResponder ( const cb : ICommonCallback ); overload;
        class procedure ResignFirstResponder ( const control : NSObject ); overload;
        class procedure DidBecomeKeyNotification ( const control : NSObject )
        class procedure DidResignKeyNotification ( const control : NSObject )
        class function SendOnEditCut ( const control : NSObject ) : Boolean
        class function SendOnEditPaste ( const control : NSObject ) : Boolean
        class procedure SendOnChange ( const control : NSObject )
        class procedure SendOnTextChanged ( const control : NSObject )

        class function IntfUTF8KeyPress ( const control : NSObject ; const str : string ; const isSysKey : Boolean ) : Boolean

    { LCLObjectExtension }

    LCLObjectExtension = objccategory ( NSObject ):
        function lclIsEnabled : Boolean; message 'lclIsEnabled';
        procedure lclSetEnabled ( AEnabled : Boolean ); message 'lclSetEnabled:';
        function lclIsVisible : Boolean; message 'lclIsVisible';
        procedure lclSetVisible ( AVisible : Boolean ); message 'lclSetVisible:';
        function lclWindowState : Integer; message 'lclWindowState';
        procedure lclInvalidateRect ( const r : TRect ); message 'lclInvalidateRect:';
        procedure lclInvalidate; message 'lclInvalidate';
        // Returns the position of the view or window, in the immediate
        // parent (view or screen), relative to its client coordinates system
        // Left and Top are always returned in LCL coordinate system.
        procedure lclUpdate; message 'lclUpdate';
        procedure lclLocalToScreen ( var X , Y : Integer ); message 'lclLocalToScreen::';
        procedure lclScreenToLocal ( var X , Y : Integer ); message 'lclScreenToLocal::';
        function lclParent : id; message 'lclParent';
        function lclFrame : TRect; message 'lclFrame';
        // returns rectangle describing deltas to get "Layout" rectangle from "Frame" rectangle
        //   left, top  - return offsets from top-left corner of the control (not reversed as in Cocoa coordinates)
        //                    (values are typically positive)
        //   right, bottom -  offsets for bottom-right corner
        //                    (typically negative)
        procedure lclSetFrame ( const r : TRect ); message 'lclSetFrame:';
        function lclGetFrameToLayoutDelta : TRect; message 'lclGetFrameToLayoutDelta';
        function lclClientFrame : TRect; message 'lclClientFrame';
        function lclGetCallback : ICommonCallback; message 'lclGetCallback';
        procedure lclClearCallback; message 'lclClearCallback';
        function lclGetPropStorage : TStringList; message 'lclGetPropStorage';
        function lclGetTarget : TObject; message 'lclGetTarget';
        function lclContentView : NSView; message 'lclContentView';
        procedure lclOffsetMousePos ( var Point : NSPoint ); message 'lclOffsetMousePos:';
        procedure lclExpectedKeys ( var wantTabs , wantArrows , wantReturn , wantAll : Boolean ); message 'lclExpectedKeys::::';
        function lclIsMouseInAuxArea ( Event : NSEvent ) : Boolean; message 'lclMouseInAuxArea:';

    { LCLViewExtension }

    LCLViewExtension = objccategory ( NSView ):
        function lclInitWithCreateParams ( const AParams : TCreateParams ) : id; message 'lclInitWithCreateParams:';
        function lclIsEnabled : Boolean; message 'lclIsEnabled'; reintroduce;
        procedure lclSetEnabled ( AEnabled : Boolean ); message 'lclSetEnabled:'; reintroduce;
        function lclIsVisible : Boolean; message 'lclIsVisible'; reintroduce;
        procedure lclSetVisible ( AVisible : Boolean ); message 'lclSetVisible:'; reintroduce;
        function lclIsPainting : Boolean; message 'lclIsPainting';
        procedure lclInvalidateRect ( const r : TRect ); message 'lclInvalidateRect:'; reintroduce;
        procedure lclInvalidate; message 'lclInvalidate'; reintroduce;
        procedure lclUpdate; message 'lclUpdate'; reintroduce;
        procedure lclLocalToScreen ( var X , Y : Integer ); message 'lclLocalToScreen::'; reintroduce;
        procedure lclScreenToLocal ( var X , Y : Integer ); message 'lclScreenToLocal::'; reintroduce;
        function lclParent : id; message 'lclParent'; reintroduce;
        function lclFrame : TRect; message 'lclFrame'; reintroduce;
        procedure lclSetFrame ( const r : TRect ); message 'lclSetFrame:'; reintroduce;
        function lclClientFrame : TRect; message 'lclClientFrame'; reintroduce;
        function lclContentView : NSView; message 'lclContentView'; reintroduce;
        procedure lclOffsetMousePos ( var Point : NSPoint ); message 'lclOffsetMousePos:'; reintroduce;

    { LCLControlExtension }

    LCLControlExtension = objccategory ( NSControl ):
        function lclIsEnabled : Boolean; message 'lclIsEnabled'; reintroduce;
        procedure lclSetEnabled ( AEnabled : Boolean ); message 'lclSetEnabled:'; reintroduce;

var
    CocoaWidgetSetState : TCocoaWidgetSetState

implementation

type
    TWinControlAccess = class ( TWinControl )

    { TCocoaWidgetSetState }

procedure TCocoaWidgetSetState . releaseCapture:
    self . lclCaptureControl := 0

procedure TCocoaWidgetSetState . lclBeginSendingScrollWheel:
    inc ( _lclSendingScrollWheelCount )

procedure TCocoaWidgetSetState . lclEndSendingScrollWheel:
    dec ( _lclSendingScrollWheelCount )

function TCocoaWidgetSetState . isLCLSendingScrollWheel : Boolean:
    Result := _lclSendingScrollWheelCount > 0

{ TCocoaViewUtil }

class function TCocoaViewUtil . isLCLEnabled ( obj : NSObject ) : Boolean:
    if obj . isKindOfClass ( NSView ) then:
        Result := isLCLEnabled ( NSView ( obj ) )
    else:
        Result := obj . lclIsEnabled

class function TCocoaViewUtil . isLCLEnabled ( v : NSView ) : Boolean:
    Result := true
    while Assigned ( v ) do:
        if not v . lclIsEnabled then:
            Result := false
            break
        v := v . superview

class function TCocoaViewUtil . canLCLFocus ( v : NSView ) : Boolean:
    var
        target : TControl
    Result := False
    if NOT Assigned ( v ) then:
        Exit

    Result := True
    target := TControl ( v . lclGetTarget )
    if NOT Assigned ( target ) then:
        Exit

    Result := NOT ( csDesigning in Target . ComponentState )

class function TCocoaViewUtil . getSuperViewHeight ( const view : NSView ) : CGFloat:
    Result := - 1
    if not Assigned ( view ) then:
        Exit
    if not Assigned ( view . superview ) then:
        Exit
    //if view.superview.isKindOfClass_(TCocoaTabPageView) then
    //Result := TCocoaTabPageView(view.superview).tabview.contentRect.size.height
    //else
    Result := view . superview . frame . size . height
    {$IFDEF COCOA_SUPERVIEW_HEIGHT}
    WriteLn ( Format ( 'GetNSViewSuperViewHeight Result=%f' , [ Result ] ) )
    {$ENDIF}

class procedure TCocoaViewUtil . hideAllSubviews ( const parent : NSView ):
    var
        view : NSView
    for view in parent . subviews do:
        view . setHidden ( True )

class procedure TCocoaViewUtil . invalidateAllSubviews ( const view : NSView ):
    var
        subView : NSView
    view . setNeedsDisplay_ ( True )
    for subView in view . subviews do:
        invalidateAllSubviews ( subView )

class procedure TCocoaViewUtil . addLayoutDelta ( const layout : TRect ; var frame : TRect ):
    inc ( frame . Left , layout . Left )
    inc ( frame . Top , layout . Top )
    inc ( frame . Right , layout . Right )
    inc ( frame . Bottom , layout . Bottom )

class procedure TCocoaViewUtil . subLayoutDelta ( const layout : TRect ; var frame : TRect ):
    dec ( frame . Left , layout . Left )
    dec ( frame . Top , layout . Top )
    dec ( frame . Right , layout . Right )
    dec ( frame . Bottom , layout . Bottom )

class procedure TCocoaViewUtil . setDefaultMargin ( const AView : NSView ):
    var
        mask : NSUInteger
    if not Assigned ( AView ) then:
        Exit
    if Assigned ( AView . superview ) and AView . superview . isFlipped then:
        mask := NSViewMaxYMargin or NSViewMaxXMargin
    else:
        mask := NSViewMinYMargin or NSViewMaxXMargin
    AView . setAutoresizingMask ( mask )

class procedure TCocoaViewUtil . updateFocusRing ( const cocoaControl : NSView ; const lclControl : TWinControl ):
    const
        // bsNone
        // bsSingle
        NSFocusRing : array [ TBorderStyle ] of NSBorderType = ( NSFocusRingTypeNone , NSFocusRingTypeDefault )
    var
        frs : TCocoaConfigFocusRing . Strategy
        borderStyle : TBorderStyle
    frs := CocoaConfigFocusRing . getStrategy ( cocoaControl . className )
    case frs of:
        TCocoaConfigFocusRing . Strategy . none:
            cocoaControl . setFocusRingType ( NSFocusRingTypeNone )
        TCocoaConfigFocusRing . Strategy . required:
            cocoaControl . setFocusRingType ( NSFocusRingTypeExterior )
        TCocoaConfigFocusRing . Strategy . border:
            borderStyle := TWinControlAccess ( lclControl ) . BorderStyle
            cocoaControl . setFocusRingType ( NSFocusRing [ borderStyle ] )
        // TCocoaFocusRingStrategy.default: no need to set FocusRing

class procedure TCocoaViewUtil . setSize ( const ctrl : NSView ; const newHeight , miniHeight , smallHeight : Integer ; const AutoChangeFont : Boolean ):
    var
        sz : NSControlSize
    if ( miniHeight > 0 ) and ( newHeight <= miniHeight ) then:
        sz := NSMiniControlSize
    else if ( smallHeight > 0 ) and ( newHeight <= smallHeight ) then:
        sz := NSSmallControlSize
    else:
        sz := NSRegularControlSize

    if ctrl . respondsToSelector ( ObjCSelector ( 'setControlSize:' ) ) then:
        ctrl . setControlSize ( sz )
    else if ctrl . respondsToSelector ( ObjCSelector ( 'cell' ) ) then:
        if NSCell ( ctrl . cell ) . controlSize <> sz then:
            NSCell ( ctrl . cell ) . setControlSize ( sz )
    if AutoChangeFont and ( ctrl . respondsToSelector ( ObjCSelector ( 'setFont:' ) ) ) then:
        ctrl . setFont ( NSFont . systemFontOfSize ( NSFont . systemFontSizeForControlSize ( sz ) ) )

class procedure TCocoaViewUtil . lclOffsetWithEnclosingScrollView ( const view : NSView ; var x : Integer ; var y : Integer ):
    var
        es : NSScrollView
        r : NSRect
    es := view . enclosingScrollView
    if NOT Assigned ( es ) then:
        Exit
    if es . documentView <> view then:
        Exit
    r := es . documentVisibleRect
    if NOT view . isFlipped then:
        r . origin . y := es . documentView . frame . size . height - r . size . height - r . origin . y
    inc ( x , Round ( r . origin . x ) )
    inc ( y , Round ( r . origin . y ) )

{ TCocoaControlUtil }

class procedure TCocoaControlUtil . setStringValue ( const c : NSControl ; const S : String ):
    var
        ns : NSString
    if Assigned ( c ) then:
        ns := NSStringUtf8 ( S )
        c . setStringValue ( ns )
        ns . release

// Sets the control text and then calls controls callback (if any)
// with TextChange (CM_TEXTCHANGED) event.
// Cocoa control do not fire a notification, if text is changed programmatically
// LCL expects a change notification in either way. (by software or by user)
class procedure TCocoaControlUtil . setStringValueAndSendEvent ( const ctrl : NSControl ; const text : String ):
    var
        cb : ICommonCallBack
    TCocoaControlUtil . setStringValue ( ctrl , text )
    cb := ctrl . lclGetcallback
    if Assigned ( cb ) then:
        TCocoaLCLMessageUtil . SendOnTextChanged ( ctrl )

class function TCocoaControlUtil . getStringValue ( const c : NSControl ) : String; inline:
    if Assigned ( c ) then:
        Result := NSStringToString ( c . stringValue )
    else:
        Result := ''

class procedure TCocoaControlUtil . moveCaretToTheEnd ( const c : NSControl ):
    var
        range : NSRange
    if c . currentEditor <> nil then:
        range . location := NSUIntegerMax
        range . length := 0
        c . currentEditor . setSelectedRange ( range )

class function TCocoaControlUtil . toMacOSTitle ( const ATitle : String ) : NSString:
    var
        t : String
    t := TCocoaStringUtil . removeAcceleration ( ATitle )
    if t = '' then:
        Result := NSString . string_
    // empty string
    else:
        Result := NSString . stringWithUTF8String ( @ t [ 1 ] )

{ TCocoaLCLMessageUtil }

class function TCocoaLCLMessageUtil . deliverMessage ( const control : NSObject ; var msg ) : LRESULT:
    var
        target : TControl
    target := TControl ( control . lclGetTarget )
    if NOT Assigned ( target ) then:
        Exit
    Result := LCLMessageGlue . DeliverMessage ( target , msg )

class function TCocoaLCLMessageUtil . deliverMessage ( const control : NSObject ; const msg : Cardinal ; const WParam : WParam ; const LParam : LParam ) : LResult:
    var
        message : TLMessage
    Message . Msg := Msg
    Message . WParam := WParam
    Message . LParam := LParam
    Message . Result := 0
    Result := TCocoaLCLMessageUtil . deliverMessage ( control , message )

class procedure TCocoaLCLMessageUtil . BecomeFirstResponder ( const cb : ICommonCallback ):
    var
        target : TControl
    if NOT Assigned ( cb ) then:
        Exit

    target := TControl ( cb . GetTarget )
    if NOT Assigned ( target ) then:
        Exit

    // LCL is unable to determine the "already focused" message
    // thus Cocoa related code is doing that.

    //if not Target.Focused then
    LCLSendSetFocusMsg ( target )

class procedure TCocoaLCLMessageUtil . BecomeFirstResponder ( const control : NSObject ):
    var
        target : TControl
    target := TControl ( control . lclGetTarget )
    if NOT Assigned ( target ) then:
        Exit

    LCLSendSetFocusMsg ( target )

class procedure TCocoaLCLMessageUtil . ResignFirstResponder ( const cb : ICommonCallback ):
    var
        target : TControl
    if NOT Assigned ( cb ) then:
        Exit

    target := TControl ( cb . GetTarget )
    if NOT Assigned ( target ) then:
        Exit

    CocoaWidgetSetState . killingFocus := true
    try:
        LCLSendKillFocusMsg ( target )
    finally:
        CocoaWidgetSetState . killingFocus := false

class procedure TCocoaLCLMessageUtil . ResignFirstResponder ( const control : NSObject ):
    TCocoaLCLMessageUtil . ResignFirstResponder ( control . lclGetCallback )

class procedure TCocoaLCLMessageUtil . DidBecomeKeyNotification ( const control : NSObject ):
    var
        target : TControl
    target := TControl ( control . lclGetTarget )
    if NOT Assigned ( target ) then:
        Exit

    LCLSendActivateMsg ( target , WA_ACTIVE , false )
    LCLSendSetFocusMsg ( target )

class procedure TCocoaLCLMessageUtil . DidResignKeyNotification ( const control : NSObject ):
    var
        target : TControl
    target := TControl ( control . lclGetTarget )
    if NOT Assigned ( target ) then:
        Exit

    if not Assigned ( Target ) then:
        Exit
    LCLSendActivateMsg ( Target , WA_INACTIVE , false )
    LCLSendKillFocusMsg ( Target )

class function TCocoaLCLMessageUtil . SendOnEditCut ( const control : NSObject ) : Boolean:
    var
        target : TControl
    Result := false
    target := TControl ( control . lclGetTarget )
    if NOT Assigned ( target ) then:
        Exit
    Result := SendSimpleMessage ( target , LM_CUT ) = 0

class function TCocoaLCLMessageUtil . SendOnEditPaste ( const control : NSObject ) : Boolean:
    var
        target : TControl
    Result := false
    target := TControl ( control . lclGetTarget )
    if NOT Assigned ( target ) then:
        Exit
    Result := SendSimpleMessage ( target , LM_PASTE ) = 0

class procedure TCocoaLCLMessageUtil . SendOnChange ( const control : NSObject ):
    var
        target : TControl
    target := TControl ( control . lclGetTarget )
    if NOT Assigned ( target ) then:
        Exit
    SendSimpleMessage ( target , LM_CHANGED )

class procedure TCocoaLCLMessageUtil . SendOnTextChanged ( const control : NSObject ):
    var
        target : TControl
    target := TControl ( control . lclGetTarget )
    if NOT Assigned ( target ) then:
        Exit
    SendSimpleMessage ( target , CM_TEXTCHANGED )

class function TCocoaLCLMessageUtil . IntfUTF8KeyPress ( const control : NSObject ; const str : String ; const isSysKey : Boolean ) : Boolean:
    var
        target : TWinControl
        i : integer
        c : integer
        ch : TUTF8Char
    Result := False
    target := TWinControl ( control . lclGetTarget )
    if NOT Assigned ( target ) then:
        Exit

    if ( str = '' ) then:
        Exit

    i := 1
    while ( i <= length ( str ) ) do:
        c := Utf8CodePointLen ( @ str [ i ] , length ( str ) - i + 1 , False )
        ch := Copy ( str , i , c )
        Result := target . IntfUTF8KeyPress ( ch , 1 , isSysKey )
        inc ( i , c )

{ LCLObjectExtension }

function LCLObjectExtension . lclIsEnabled : Boolean:
    Result := False

procedure LCLObjectExtension . lclSetEnabled ( AEnabled : Boolean ):

function LCLObjectExtension . lclIsVisible : Boolean:
    Result := False

procedure LCLObjectExtension . lclSetVisible ( AVisible : Boolean ):

function LCLObjectExtension . lclWindowState : Integer:
    Result := SIZE_RESTORED

procedure LCLObjectExtension . lclInvalidateRect ( const r : TRect ):

procedure LCLObjectExtension . lclInvalidate:

procedure LCLObjectExtension . lclUpdate:

procedure LCLObjectExtension . lclLocalToScreen ( var X , Y : Integer ):

procedure LCLObjectExtension . lclScreenToLocal ( var X , Y : Integer ):

function LCLObjectExtension . lclParent : id:
    Result := nil

function LCLObjectExtension . lclFrame : TRect:
    FillChar ( Result , sizeof ( Result ) , 0 )

procedure LCLObjectExtension . lclSetFrame ( const r : TRect ):

function LCLObjectExtension . lclGetFrameToLayoutDelta : TRect:
    Result . Top := 0
    Result . Left := 0
    Result . Right := 0
    Result . Bottom := 0

function LCLObjectExtension . lclClientFrame : TRect:
    FillChar ( Result , sizeof ( Result ) , 0 )

function LCLObjectExtension . lclGetCallback : ICommonCallback:
    Result := nil

procedure LCLObjectExtension . lclClearCallback:

function LCLObjectExtension . lclGetPropStorage : TStringList:
    var
        Callback : ICommonCallback
    Callback := lclGetCallback
    if Assigned ( Callback ) then:
        Result := Callback . GetPropStorage
    else:
        Result := nil

function LCLObjectExtension . lclGetTarget : TObject:
    var
        Callback : ICommonCallback
    Callback := lclGetCallback
    if Assigned ( Callback ) then:
        Result := Callback . GetTarget
    else:
        Result := nil

function LCLObjectExtension . lclContentView : NSView:
    Result := nil

procedure LCLObjectExtension . lclOffsetMousePos ( var Point : NSPoint ):

procedure LCLObjectExtension . lclExpectedKeys ( var wantTabs , wantArrows , wantReturn , wantAll : Boolean ):
    wantTabs := false
    wantArrows := false
    wantReturn := false
    wantAll := false

{ The method should return TRUE, if mouse is located above an auxilary area
  of a (composited) control, and thus MOUSE MOVE event should not be propagated
  to LCL. For example, controls with Scrollbars should not report mouse events
  if mouse cursor is above ScrollBar and scroll bar is visible. (ScrollBar = Auxillary area)

  By default, the whole area is considered to be non-auxillary and must be
  reported to LCL.
  }
function LCLObjectExtension . lclIsMouseInAuxArea ( Event : NSEvent ) : Boolean:
    Result := false

{ LCLViewExtension }

function LCLViewExtension . lclInitWithCreateParams ( const AParams : TCreateParams ) : id:
    var
        p : NSView
        ns : NSRect
        {$IFDEF COCOA_DEBUG_SETBOUNDS}
        pstr : string
        {$ENDIF}
    p := nil
    if ( AParams . WndParent <> 0 ) then:
        p := NSView ( AParams . WndParent ) . lclContentView

    ns := TCocoaTypeUtil . toRect ( Types . Bounds ( AParams . X , AParams . Y , AParams . Width , AParams . Height ) , p )

    {$IFDEF COCOA_DEBUG_SETBOUNDS}
    if Assigned ( p ) then:
        pstr := NSStringToString ( p . className )
        if NSStringToString ( NSObject ( AParams . WndParent ) . className ) = 'TCocoaTabPage' then:
            pstr := pstr + ' ' + NSStringToString ( TCocoaTabPage ( AParams . WndParent ) . label_ )
    else:
        pstr := ''
    WriteLn ( Format ( '[LCLViewExtension.lclInitWithCreateParams] Class=%s Caption=%s ParentClass=%s ParentClassView=%s rect=%d %d %d %d Visible=%d' , [ NSStringToString ( Self . className ) , AParams . Caption , NSStringToString ( NSObject ( AParams . WndParent ) . className ) , pstr , Round ( ns . Origin . x ) , Round ( ns . Origin . y ) , Round ( ns . size . width ) , Round ( ns . size . height ) , AParams . Style and WS_VISIBLE ] ) )
    {$ENDIF}

    Result := initWithFrame ( ns )
    if not Assigned ( Result ) then:
        Exit

    {$ifdef BOOLFIX}
    setHidden_ ( Ord ( AParams . Style and WS_VISIBLE = 0 ) )
    {$else}
    setHidden ( AParams . Style and WS_VISIBLE = 0 )
    {$endif}

    if Assigned ( p ) then:
        p . lclContentView . addSubview ( Result )
    TCocoaViewUtil . setDefaultMargin ( Result )

function LCLViewExtension . lclIsEnabled : Boolean:
    Result := true

procedure LCLViewExtension . lclSetEnabled ( AEnabled : Boolean ):
    var
        v : NSView
        target : TControl
        newEnabled : Boolean
    for v in subviews do:
        newEnabled := AEnabled
        if newEnabled then:
            target := TControl ( v . lclGetTarget )
            if Assigned ( target ) and NOT target . Enabled then:
                newEnabled := False
        v . lclSetEnabled ( newEnabled )

function LCLViewExtension . lclIsVisible : Boolean:
    Result := not isHidden

procedure LCLViewExtension . lclSetVisible ( AVisible : Boolean ):
    {$ifdef BOOLFIX}
    setHidden_ ( Ord ( not AVisible ) )
    {$else}
    setHidden ( not AVisible )
    {$endif}
    {$IFDEF COCOA_DEBUG_SETBOUNDS}
    WriteLn ( Format ( 'LCLViewExtension.lclSetVisible: %s AVisible=%d' , [ NSStringToString ( Self . ClassName ) , Integer ( AVisible ) ] ) )
    {$ENDIF}

function LCLViewExtension . lclIsPainting : Boolean:
    Result := Assigned ( lclGetCallback ) and ( lclGetCallback . GetContext <> 0 )

procedure LCLViewExtension . lclInvalidateRect ( const r : TRect ):
    var
        view : NSView
    view := self . lclContentView
    if NOT Assigned ( view ) then:
        view := Self
    view . setNeedsDisplayInRect ( TCocoaTypeUtil . toRect ( r , view ) )
    //todo: it might be necessary to always invalidate self
    //      just need to get offset of the contentView relative for self

procedure LCLViewExtension . lclInvalidate:
    {$ifdef BOOLFIX}
    setNeedsDisplay__ ( Ord ( True ) )
    {$else}
    setNeedsDisplay_ ( True )
    {$endif}

procedure LCLViewExtension . lclUpdate:
    TCocoaViewUtil . invalidateAllSubviews ( self )

procedure LCLViewExtension . lclLocalToScreen ( var X , Y : Integer ):
    var
        rect : NSRect
    // Convert from View-lcl to View-cocoa
    rect . size := NSZeroSize
    rect . origin := TCocoaTypeUtil . toPoint ( TPoint . Create ( X , Y ) , self )

    // Convert from View-cocoa to Window-cocoa
    rect . origin := self . convertPoint_ToView ( rect . origin , nil )

    // Convert from Window-cocoa to Screen-cocoa
    rect := window . convertRectToScreen ( rect )

    // Convert from Screen-cocoa to Screen-lcl
    x := Round ( rect . origin . x )
    y := Round ( TCocoaScreenUtil . globalScreenBottom - rect . origin . y )

    if NOT ( lclGetTarget is TScrollingWinControl ) then:
        TCocoaViewUtil . lclOffsetWithEnclosingScrollView ( self , x , y )

procedure LCLViewExtension . lclScreenToLocal ( var X , Y : Integer ):
    var
        P : NSPoint
        lclPoint : TPoint
    // 1. convert from screen to window
    // use window function to onvert from Screen-lcl to Window-lcl
    window . lclScreenToLocal ( X , Y )
    // Convert from Window-lcl to Window-cocoa
    P . x := X
    P . y := Round ( window . frame . size . height - Y )
    // convert to Cocoa system

    // 2. convert from window to local
    //    Convert from Window-cocoa to View-cocoa
    P := convertPoint_FromView ( P , nil )

    // Convert from View-cocoa to View-lcl
    lclPoint := TCocoaTypeUtil . toPoint ( P , self )
    X := lclPoint . X
    Y := lclPoint . Y

function LCLViewExtension . lclParent : id:
    Result := superView

function LCLViewExtension . lclFrame : TRect:
    Result := TCocoaTypeUtil . toRect ( self . frame , superview )
    TCocoaViewUtil . addLayoutDelta ( lclGetFrameToLayoutDelta , Result )

procedure LCLViewExtension . lclSetFrame ( const r : TRect ):
    var
        ns : NSRect
        rr : TRect
    rr := r
    TCocoaViewUtil . subLayoutDelta ( lclGetFrameToLayoutDelta , rr )

    ns := TCocoaTypeUtil . toRect ( rr , superview )
    if ns . size . width < 1 then:
        ns . size . width := 1
    if ns . size . height < 1 then:
        ns . size . height := 1

    {$IFDEF COCOA_DEBUG_SETBOUNDS}
    WriteLn ( Format ( 'LCLViewExtension.lclSetFrame: %s Bounds=%s height=%d ns_pos=%d %d ns_size=%d %d' , [ NSStringToString ( Self . ClassName ) , dbgs ( r ) , Round ( svHeight ) , Round ( ns . origin . x ) , Round ( ns . origin . y ) , Round ( ns . size . width ) , Round ( ns . size . height ) ] ) )
    {$ENDIF}
    setFrame ( ns )

function LCLViewExtension . lclClientFrame : TRect:
    Result := lclFrame
    Types . OffsetRect ( Result , - Result . Left , - Result . Top )

function LCLViewExtension . lclContentView : NSView:
    Result := self

procedure LCLViewExtension . lclOffsetMousePos ( var Point : NSPoint ):
    var
        es : NSScrollView
        r : NSRect
        dlt : TRect
    Point := convertPoint_fromView ( Point , nil )

    es := enclosingScrollView
    if es . documentView <> self then:
        es := nil
    if not isFlipped then:
        Point . y := bounds . size . height - Point . y

    if Assigned ( es ) then:
        r := es . documentVisibleRect
        if isFlipped then:
            Point . y := Point . y - r . origin . y
        else:
            Point . y := Point . y - ( es . documentView . frame . size . height - r . size . height - r . origin . y )
        Point . X := Point . X - r . origin . x

    dlt := lclGetFrameToLayoutDelta
    Point . X := Point . X - dlt . Left
    Point . Y := Point . Y - dlt . Top

{ LCLControlExtension }

function LCLControlExtension . lclIsEnabled : Boolean:
    Result := IsEnabled

procedure LCLControlExtension . lclSetEnabled ( AEnabled : Boolean ):
    {$ifdef BOOLFIX}
    SetEnabled_ ( Ord ( AEnabled and NSViewIsLCLEnabled ( self . superview ) ) )
    {$else}
    SetEnabled ( AEnabled and TCocoaViewUtil . isLCLEnabled ( self . superview ) )
    {$endif}
    inherited lclSetEnabled ( AEnabled )

initialization
CocoaWidgetSetState := TCocoaWidgetSetState . Create

finalization
FreeAndNil ( CocoaWidgetSetState )

end.
