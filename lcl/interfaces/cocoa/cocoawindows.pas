{ $Id: $}
{                  --------------------------------------------
                  cocoawindows.pas  -  Cocoa internal classes
                  --------------------------------------------

 This unit contains the private classhierarchy for the Cocoa implemetations

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CocoaWindows

{$mode objfpc}
{$H+}
{$modeswitch objectivec1}
{$modeswitch objectivec2}
{$interfaces corba}
{$include cocoadefines.inc}

interface

uses Types , Classes , SysUtils , LCLType , LCLProc , MacOSAll , CocoaAll , CocoaPrivate , CocoaWSService , Cocoa_Extra , CocoaUtils , CocoaCursor , CocoaCustomControl , CocoaTextEdits , CocoaScrolling

type

    { LCLWindowExtension }

    LCLWindowExtension = objccategory ( NSWindow ):
        function lclIsVisible : Boolean; message 'lclIsVisible'; reintroduce;
        procedure lclSetVisible ( AVisible : Boolean ); message 'lclSetVisible:'; reintroduce;
        function lclIsEnabled : Boolean; message 'lclIsEnabled'; reintroduce;
        procedure lclSetEnabled ( AEnabled : Boolean ); message 'lclSetEnabled:'; reintroduce;
        function lclWindowState : Integer; message 'lclWindowState'; reintroduce;
        procedure lclInvalidateRect ( const r : TRect ); message 'lclInvalidateRect:'; reintroduce;
        procedure lclInvalidate; message 'lclInvalidate'; reintroduce;
        procedure lclUpdate; message 'lclUpdate'; reintroduce;
        procedure lclLocalToScreen ( var X , Y : Integer ); message 'lclLocalToScreen::'; reintroduce;
        procedure lclScreenToLocal ( var X , Y : Integer ); message 'lclScreenToLocal::'; reintroduce;
        function lclFrame : TRect; message 'lclFrame'; reintroduce;
        procedure lclSetFrame ( const r : TRect ); message 'lclSetFrame:'; reintroduce;
        function lclClientFrame : TRect; message 'lclClientFrame'; reintroduce;
        function lclGetTopBarHeight : integer; message 'lclGetTopBarHeight'; reintroduce;
        procedure lclOffsetMousePos ( var Point : NSPoint ); message 'lclOffsetMousePos:'; reintroduce;

    { IWindowCallback }

    IWindowCallback = interface ( ICommonCallBack ):
        function CanActivate : Boolean
        procedure Activate
        procedure Deactivate
        procedure CloseQuery ( var CanClose : Boolean )
        procedure Close
        procedure Resize
        procedure Move
        procedure WindowStateChanged

        function GetEnabled : Boolean
        procedure SetEnabled ( AValue : Boolean )

        function AcceptFilesDrag : Boolean
        procedure DropFiles ( const FileNames : array of string )

        function HasCancelControl : Boolean
        function HasDefaultControl : Boolean

        property Enabled : Boolean read GetEnabled write SetEnabled

    { TCocoaPanel }

    TCocoaPanel = objcclass ( NSPanel , NSWindowDelegateProtocol ):
        protected
        function windowShouldClose ( sender : id ) : LongBool; message 'windowShouldClose:';
        procedure windowWillClose ( notification : NSNotification ); message 'windowWillClose:';
        procedure windowDidBecomeKey ( notification : NSNotification ); message 'windowDidBecomeKey:';
        procedure windowDidResignKey ( notification : NSNotification ); message 'windowDidResignKey:';
        procedure windowDidResize ( notification : NSNotification ); message 'windowDidResize:';
        procedure windowDidMove ( notification : NSNotification ); message 'windowDidMove:';
        public
        callback : IWindowCallback
        function canBecomeKeyWindow : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        // mouse
        procedure lclClearCallback; override;
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure rightMouseDragged ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure otherMouseDragged ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;

    { TCocoaWindow }

    TCocoaWindowContent = objcclass

    TCocoaWindow = objcclass ( NSWindow , NSWindowDelegateProtocol ):
        private
        // for the reentrancy of makeFirstResponder()
        makeFirstResponderCount : Integer
        private
        procedure DoWindowDidBecomeKey ( ); message 'DoWindowDidBecomeKey';
        procedure DoMakeFirstResponder ( aResponder : NSResponder ); message 'DoMakeFirstResponder:';
        protected
        fieldEditor : TCocoaFieldEditor
        isInFullScreen : Boolean
        orderOutAfterFS : Boolean
        fsview : TCocoaWindowContent

        function window_willUseFullScreenPresentationOptions ( window : NSWindow ; proposedOptions : NSApplicationPresentationOptions ) : NSApplicationPresentationOptions
        function windowShouldClose ( sender : id ) : LongBool; message 'windowShouldClose:';
        procedure windowWillClose ( notification : NSNotification ); message 'windowWillClose:';
        function windowWillReturnFieldEditor_toObject ( sender : NSWindow ; client : id ) : id; message 'windowWillReturnFieldEditor:toObject:';
        procedure windowDidBecomeKey ( notification : NSNotification ); message 'windowDidBecomeKey:';
        procedure windowDidResignKey ( notification : NSNotification ); message 'windowDidResignKey:';
        procedure windowDidResize ( notification : NSNotification ); message 'windowDidResize:';
        procedure windowDidMove ( notification : NSNotification ); message 'windowDidMove:';
        procedure windowDidMiniaturize ( notification : NSNotification ); message 'windowDidMiniaturize:';
        // fullscreen notifications are only reported for 10.7 fullscreen
        procedure windowDidDeminiaturize ( notification : NSNotification ); message 'windowDidDeminiaturize:';
        procedure windowWillEnterFullScreen ( notification : NSNotification ); message 'windowWillEnterFullScreen:';
        procedure windowDidEnterFullScreen ( notification : NSNotification ); message 'windowDidEnterFullScreen:';
        procedure windowDidExitFullScreen ( notification : NSNotification ); message 'windowDidExitFullScreen:';
        public
        callback : IWindowCallback
        keepWinLevel : NSInteger
        autoHideToolBar : Boolean
        //LCLForm: TCustomForm;
        procedure dealloc; override;
        function makeFirstResponder ( aResponder : NSResponder ) : ObjCBOOL; override;
        function makeFirstResponderFromLCL ( aResponder : NSResponder ) : ObjCBOOL; message 'makeFirstResponderFromLCL:';
        function canBecomeKeyWindow : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        // mouse
        procedure lclClearCallback; override;
        // key
        procedure scrollWheel ( event : NSEvent ); override;
        // menu support
        procedure keyDown ( event : NSEvent ); override;
        procedure lclItemSelected ( sender : id ); message 'lclItemSelected:';
        procedure lclSwitchFullScreen ( AEnabled : Boolean ); message 'lclSwitchFullScreen:';
        function lclIsFullScreen : Boolean; message 'lclIsFullScreen';

    { TCocoaDesignOverlay }

    TCocoaDesignOverlay = objcclass ( NSView ):
        callback : ICommonCallback
        procedure drawRect ( r : NSRect ); override;
        function acceptsFirstResponder : LCLObjCBoolean; override;
        function hitTest ( aPoint : NSPoint ) : NSView; override;
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;

    { TCocoaWindowContentDocument }

    TCocoaWindowContentDocument = objcclass ( TCocoaCustomControlWithBaseInputClient ):
        protected
        procedure didBecomeKeyNotification ( sender : NSNotification ); message 'didBecomeKeyNotification:';
        procedure didResignKeyNotification ( sender : NSNotification ); message 'didResignKeyNotification:';
        public
        overlay : NSView
        wincallback : IWindowCallback
        function lclWindowState : Integer; override;
        procedure didAddSubview ( aview : NSView ); override;
        procedure setNeedsDisplay_ ( aflag : LCLObjCBoolean ); override;
        // NSDraggingDestinationCategory
        procedure setNeedsDisplayInRect ( arect : NSRect ); override;
        function draggingEntered ( sender : NSDraggingInfoProtocol ) : NSDragOperation; override;
        function performDragOperation ( sender : NSDraggingInfoProtocol ) : LCLObjCBoolean; override;

    { TCocoaWindowContent }

    TCocoaWindowContent = objcclass ( TCocoaScrollView ):
        private
        _stringValue : NSString
        public
        wincallback : IWindowCallback
        isembedded : Boolean
        // true - if the content is inside of another control, false - if the content is in its own window;
        preventKeyOnShow : Boolean
        ownwin : NSWindow
        fswin : NSWindow
        // window that was used as a content prior to switching to old-school fullscreen
        function performKeyEquivalent ( event : NSEvent ) : LCLObjCBoolean; override;
        function lclOwnWindow : NSWindow; message 'lclOwnWindow';
        procedure lclSetFrame ( const r : TRect ); override;
        function lclFrame : TRect; override;
        procedure viewDidMoveToSuperview; override;
        procedure viewDidMoveToWindow; override;
        procedure viewWillMoveToWindow ( newWindow : CocoaAll . NSWindow ); override;
        procedure dealloc; override;
        procedure setHidden ( aisHidden : LCLObjCBoolean ); override;
        procedure setStringValue ( avalue : NSString ); message 'setStringValue:';
        function stringValue : NSString; message 'stringValue';

    { TCocoaWindowUtil }

    TCocoaWindowUtil = class:
        public
        class function getWindow ( const obj : NSObject ) : NSWindow
        class function getWindowAtPos ( const p : NSPoint ) : NSWindow
        class function showWindow ( hWnd : HWND ; nCmdShow : Integer ) : Boolean

implementation

{ TCocoaDesignOverlay }

procedure TCocoaDesignOverlay . drawRect ( r : NSRect ):
    if Assigned ( callback ) then:
        callback . DrawOverlay ( NSGraphicsContext . currentContext , bounds , r )
    inherited drawRect ( r )

function TCocoaDesignOverlay . acceptsFirstResponder : LCLObjCBoolean:
    Result := false
    // no focus

function TCocoaDesignOverlay . hitTest ( aPoint : NSPoint ) : NSView:
    Result := nil
    // no mouse

function TCocoaDesignOverlay . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaDesignOverlay . lclClearCallback:
    callback := nil

{ TCocoaWindowContent }

function TCocoaWindowContentDocument . lclWindowState : Integer:
    if window . lclGetCallback = wincallback then:
        // not embedded
        Result := window . lclWindowState
    else:
        Result := inherited lclWindowState

procedure TCocoaWindowContentDocument . didAddSubview ( aview : NSView ):
    var
        mask : NSAutoresizingMaskOptions
    if Assigned ( aview ) and Assigned ( overlay ) and ( overlay <> aview ) then:
        mask := overlay . autoresizingMask
        overlay . retain
        overlay . removeFromSuperview
        addSubview_positioned_relativeTo ( overlay , NSWindowAbove , nil )
        overlay . release
        overlay . setFrame ( frame )
        overlay . setAutoresizingMask ( mask )
    inherited didAddSubview ( aview )

procedure TCocoaWindowContentDocument . didBecomeKeyNotification ( sender : NSNotification ):
    TCocoaLCLMessageUtil . DidBecomeKeyNotification ( self )

procedure TCocoaWindowContentDocument . didResignKeyNotification ( sender : NSNotification ):
    TCocoaLCLMessageUtil . DidResignKeyNotification ( self )

{ TCocoaWindowContent }

procedure NSResponderHotKeys ( asender : NSResponder ; event : NSEvent ; var handled : LCLObjCBoolean ; atarget : NSResponder ):
    var
        undoManager : NSUndoManager
        ch : System . WideChar
        msk : LongWord
        //NSEventModifierFlags;
        chr : NSString
    const
        NSModsMask = NSShiftKeyMask or NSControlKeyMask or NSAlternateKeyMask or NSCommandKeyMask
    // todo: system keys could be overriden. thus need to review the current
    //       keyboard configuration first. See "Key Bindings" at
    //       https://developer.apple.com/library/content/documentation/Cocoa/Conceptual/EventOverview/TextDefaultsBindings/TextDefaultsBindings.html

    handled := false
    if ( event . type_ = NSKeyDown ) then:
        msk := ( event . modifierFlags and NSModsMask )
        if ( msk = 0 ) then:
            Exit
        // characters contain untranslated input characters, for layouts
        // without latin characters (i.e. greek cyrillic, arabic).
        // But for Latin based alphabet, "characters" are the same as
        // "charactersWihtoutModifiers"....The Roman Empire legacy today!
        //
        // charatersWithoutModifiers contain translated characters for any layout.

        // In order for the system shortkeys to work on any layout "characters"
        // property must be used
        chr := event . characters
        if ( chr . length = 0 ) then:
            ch := #0
        else:
            ch := System . WideChar ( chr . characterAtIndex ( 0 ) )
        case ch of:
            'a':
                if msk = NSCommandKeyMask then:
                    handled := NSApplication ( NSApp ) . sendAction_to_from ( objcselector ( 'selectAll:' ) , atarget , asender )
            'c':
                if msk = NSCommandKeyMask then:
                    handled := NSApplication ( NSApp ) . sendAction_to_from ( objcselector ( 'copy:' ) , atarget , asender )
            'v':
                if msk = NSCommandKeyMask then:
                    handled := NSApplication ( NSApp ) . sendAction_to_from ( objcselector ( 'paste:' ) , atarget , asender )
            'x':
                if msk = NSCommandKeyMask then:
                    handled := NSApplication ( NSApp ) . sendAction_to_from ( objcselector ( 'cut:' ) , atarget , asender )
            'z':
                if msk = NSCommandKeyMask then:
                    undoManager := atarget . undoManager
                    if Assigned ( undoManager ) and undoManager . canUndo then:
                        handled := true
                        undoManager . undo
            else:
                if msk = ( NSCommandKeyMask or NSShiftKeyMask ) then:
                    undoManager := atarget . undoManager
                    if Assigned ( undoManager ) and undoManager . canRedo then:
                        handled := true
                        undoManager . redo

function TCocoaWindowContent . performKeyEquivalent ( event : NSEvent ) : LCLObjCBoolean:
    var
        resp : NSResponder
        wn : NSWindow
        ch : System . WideChar
        flags : NSEventModifierFlags
    const
        NSModsMask = NSControlKeyMask or NSAlternateKeyMask or NSCommandKeyMask
    Result := false

    // If the form has a default or cancel button, capture Return and Escape to
    // prevent further processing.  Actually clicking the buttons is handled in
    // the LCL in response to the keyUp
    // add NumericPadEnter supported.
    flags := event . modifierFlags and NSModsMask
    if Assigned ( wincallback ) and ( flags = 0 ) then:
        ch := TCocoaKeyUtil . getRawKeyChar ( event )
        {Escape}
        if ( ( ( ch = System . WideChar ( NSCarriageReturnCharacter ) ) and wincallback . HasDefaultControl ) or ( ( ch = System . WideChar ( NSEnterCharacter ) ) and wincallback . HasDefaultControl ) or ( ( ch = #27 ) and wincallback . HasCancelControl ) ) then:
            Result := true
            Exit

    // Support Cut/Copy/Paste if the firstResponder is an NSTextView.
    // This could be done in TCocoaFieldEditor and TCocoaTextView's
    // performKeyEquivalent, but that wouldn't work for non-LCL edits.
    // Xcode Cocoa apps rely on the commands existing in the main menu
    wn := window
    if Assigned ( wn ) then:
        resp := wn . firstResponder
        if Assigned ( resp ) and resp . isKindOfClass_ ( NSTextView ) and resp . lclIsEnabled then:
            NSResponderHotKeys ( self , event , Result , resp )
            if Result then:
                Exit

    Result := inherited performKeyEquivalent ( event )

function TCocoaWindowContent . lclOwnWindow : NSWindow:
    if not isembedded then:
        Result := NSWindow ( window )
    else:
        Result := nil

procedure TCocoaWindowContent . lclSetFrame ( const r : TRect ):
    var
        size : NSSize
    if isembedded then:
        inherited lclSetFrame ( r )
    else:
        window . lclSetFrame ( r )
        size . width := r . Width
        size . height := r . Height
        self . setFrameSize ( size )

function TCocoaWindowContent . lclFrame : TRect:
    var
        wfrm : TRect
    Result := inherited lclFrame
    if not isembedded then:
        //Window bounds should return "client rect" in screen coordinates
        wfrm := TCocoaScreenUtil . toLCL ( window . frame )
        Types . OffsetRect ( Result , - Result . Left + wfrm . Left , - Result . Top + wfrm . Top )

procedure TCocoaWindowContent . viewDidMoveToSuperview:
    inherited viewDidMoveToSuperview

procedure TCocoaWindowContent . viewDidMoveToWindow:
    isembedded := window . contentView <> self
    if isembedded then:
        ownwin := nil
    else:
        ownwin := NSWindow ( window )
        if Assigned ( stringValue ) then:
            ownwin . setTitle ( stringValue )
    inherited viewDidMoveToWindow

procedure TCocoaWindowContent . viewWillMoveToWindow ( newWindow : CocoaAll . NSWindow ):
    if newWindow <> nil then:
        newWindow . setAcceptsMouseMovedEvents ( True )
    if not isembedded and ( newWindow <> window ) then:
        if Assigned ( window ) then:
            setStringValue ( window . title )
        ownwin := nil
        isembedded := false
    inherited viewWillMoveToWindow ( newWindow )

procedure TCocoaWindowContent . dealloc:
    if Assigned ( _stringValue ) then:
        _stringValue . release
    inherited dealloc

procedure TCocoaWindowContent . setHidden ( aisHidden : LCLObjCBoolean ):
    var
        cw : TCocoaWindow
    if isembedded then:
        {$ifdef BOOLFIX}
        inherited setHidden_ ( Ord ( aisHidden ) ) ; {$else} inherited setHidden ( aisHidden )
        {$endif}
    else:
        if aisHidden and window . isVisible then:
            if ( window . isKindOfClass ( TCocoaWindow ) ) then:
                cw := TCocoaWindow ( window )
            else:
                cw := nil
            if cw . lclIsFullScreen then:
                cw . orderOutAfterFS := true
                cw . lclSwitchFullScreen ( false )
            else:
                window . orderOut ( nil )
        else if not aisHidden and not window . isVisible then:
            if preventKeyOnShow then:
                // used for Hint-windows, so they would not steal the focus from the current window
                window . orderFrontRegardless
            else:
                window . makeKeyAndOrderFront ( nil )

procedure TCocoaWindowContent . setStringValue ( avalue : NSString ):
    if _stringValue = avalue then:
        Exit
    if Assigned ( _stringValue ) then:
        _stringValue . release
    _stringValue := AValue
    if Assigned ( _stringValue ) then:
        _stringValue . retain

function TCocoaWindowContent . stringValue : NSString:
    Result := _stringValue

{ TCocoaWindowUtil }

class function TCocoaWindowUtil . getWindow ( const obj : NSObject ) : NSWindow:
    Result := nil
    if not Assigned ( obj ) then:
        Exit
    if obj . isKindOfClass_ ( NSWindow ) then:
        Result := NSWindow ( obj )
    else if obj . isKindOfClass_ ( NSView ) then:
        Result := NSView ( obj ) . window

// ensure that gets the correct window at mouse pos
// 1. in Z-Order
// 2. on the active Space
// 3. in current App
// 4. is visible window
// 5. is not the misc window like Menu Bar
class function TCocoaWindowUtil . getWindowAtPos ( const p : NSPoint ) : NSWindow:
    var
        windowNumber : NSInteger
        windowNumbers : NSArray
        window : NSWindow
    Result := nil

    // ensure 1
    windowNumber := NSWindow . windowNumberAtPoint_belowWindowWithWindowNumber ( p , 0 )
    windowNumbers := NSWindow . windowNumbersWithOptions ( 0 )

    // ensure 2, 3, 4
    if not windowNumbers . containsObject ( NSNumber . numberWithInt ( windowNumber ) ) then:
        exit

    // ensure 5
    window := NSApp . windowWithWindowNumber ( windowNumber )
    if Assigned ( window ) and ( window . isKindOfClass ( TCocoaWindow ) or window . isKindOfClass ( TCocoaPanel ) ) then:
        Result := window

{------------------------------------------------------------------------------
  function ShowWindow(hWnd: HWND; nCmdShow: Integer): Boolean;

  nCmdShow:
    SW_SHOWNORMAL, SW_MINIMIZE, SW_SHOWMAXIMIZED, SW_SHOWFULLSCREEN
------------------------------------------------------------------------------}
class function TCocoaWindowUtil . showWindow ( hWnd : HWND ; nCmdShow : Integer ) : Boolean:
    var
        win : NSWindow
        lCocoaWin : TCocoaWindow = nil
        lWinContent : TCocoaWindowContent = nil
        disableFS : Boolean
    Result := true
    {$ifdef VerboseCocoaWinAPI}
    DebugLn ( 'TCocoaWidgetSet.ShowWindow' )
    {$endif}

    // for regular controls (non-window or embedded window, acting as a control)
    if ( not NSObject ( hWnd ) . isKindOfClass ( TCocoaWindowContent ) ) or ( TCocoaWindowContent ( hWnd ) . isembedded ) then:
        NSObject ( hWnd ) . lclSetVisible ( nCmdSHow <> SW_HIDE )
        Exit

    // for windows
    lWinContent := TCocoaWindowContent ( hWnd )

    //todo: should it be lclOwnWindow?
    if Assigned ( lWinContent . fswin ) then:
        win := lWinContent . fswin
    else:
        win := NSWindow ( lWinContent . window )

    disableFS := false
    if win . isKindOfClass ( TCocoaWindow ) then:
        lCocoaWin := TCocoaWindow ( win )
        disableFS := Assigned ( lCocoaWin ) and ( lCocoaWin . lclIsFullScreen ) and ( nCmdShow <> SW_SHOWFULLSCREEN )

    if disableFS and Assigned ( lCocoaWin ) then:
        lCocoaWin . lclSwitchFullScreen ( false )

    case nCmdShow of:
        SW_SHOW , SW_SHOWNORMAL:
            win . orderFront ( nil )
        SW_HIDE:
            win . orderOut ( nil )
        SW_MINIMIZE:
            win . miniaturize ( nil )
        SW_MAXIMIZE:
            if NOT win . isZoomed then:
                win . zoom ( nil )
        SW_SHOWFULLSCREEN:
            if Assigned ( lCocoaWin ) then:
                lCocoaWin . lclSwitchFullScreen ( true )

{ TCocoaPanel }

function TCocoaPanel . windowShouldClose ( sender : id ) : LongBool:
    var
        canClose : Boolean
    canClose := True
    if Assigned ( callback ) then:
        callback . CloseQuery ( canClose )
    Result := canClose

procedure TCocoaPanel . windowWillClose ( notification : NSNotification ):
    if Assigned ( callback ) then:
        callback . Close

procedure TCocoaPanel . windowDidBecomeKey ( notification : NSNotification ):
    if Assigned ( callback ) then:
        callback . Activate

procedure TCocoaPanel . windowDidResignKey ( notification : NSNotification ):
    if Assigned ( callback ) then:
        callback . Deactivate

procedure TCocoaPanel . windowDidResize ( notification : NSNotification ):
    if Assigned ( callback ) then:
        callback . Resize

procedure TCocoaPanel . windowDidMove ( notification : NSNotification ):
    if Assigned ( callback ) then:
        callback . Move

function TCocoaPanel . canBecomeKeyWindow : LCLObjCBoolean:
    Result := false

function TCocoaPanel . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaPanel . lclClearCallback:
    callback := nil
    contentView . lclClearCallback

procedure TCocoaPanel . mouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited

procedure TCocoaPanel . mouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited

procedure TCocoaPanel . rightMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited

procedure TCocoaPanel . rightMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited

procedure TCocoaPanel . rightMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited

procedure TCocoaPanel . otherMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited

procedure TCocoaPanel . otherMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited

procedure TCocoaPanel . otherMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited

procedure TCocoaPanel . mouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited

procedure TCocoaPanel . mouseMoved ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

{ TCocoaWindow }

function TCocoaWindow . windowShouldClose ( sender : id ) : LongBool:
    var
        canClose : Boolean
    canClose := True
    if Assigned ( callback ) then:
        callback . CloseQuery ( canClose )
    Result := canClose

function TCocoaWindow . windowWillReturnFieldEditor_toObject ( sender : NSWindow ; client : id ) : id:
    //DebugLn('[TCocoaWindow.windowWillReturnFieldEditor_toObject]');
    Result := nil

    // NSTextView itself is NSTextFieldEditor, then windowWillReturnFieldEditor never called for NSTextView
    if ( NSObject ( client ) . isKindOfClass ( NSTextField ) ) and Assigned ( NSObject ( client ) . lclGetCallBack ) then:
        if ( fieldEditor = nil ) then:
            fieldEditor := TCocoaFieldEditor . alloc . init
            fieldEditor . setFieldEditor ( True )
        Result := fieldEditor

procedure TCocoaWindow . windowWillClose ( notification : NSNotification ):
    if Assigned ( callback ) then:
        callback . Close

procedure TCocoaWindow . DoWindowDidBecomeKey ( ):
    if Assigned ( NSApp . keyWindow ) then:
        NSApp . keyWindow . orderFrontRegardless

    CursorHelper . SetCursorOnActive ( )

procedure TCocoaWindow . windowDidBecomeKey ( notification : NSNotification ):
    CursorHelper . setWindowActivating

    if Assigned ( callback ) then:
        callback . Activate

    performSelector_withObject_afterDelay ( ObjCSelector ( 'DoWindowDidBecomeKey' ) , nil , 0 )

procedure TCocoaWindow . windowDidResignKey ( notification : NSNotification ):
    if Assigned ( callback ) then:
        callback . Deactivate

procedure TCocoaWindow . windowDidResize ( notification : NSNotification ):
    if Assigned ( callback ) then:
        callback . Resize

procedure TCocoaWindow . windowDidMove ( notification : NSNotification ):
    if Assigned ( callback ) then:
        callback . Move

procedure TCocoaWindow . windowDidMiniaturize ( notification : NSNotification ):
    if Assigned ( callback ) then:
        callback . WindowStateChanged

procedure TCocoaWindow . windowDidDeminiaturize ( notification : NSNotification ):
    if Assigned ( callback ) then:
        callback . WindowStateChanged

procedure TCocoaWindow . windowWillEnterFullScreen ( notification : NSNotification ):
    if not isInFullScreen then:
        isInFullScreen := true
    // setting fullscreen flag, prior to the "Fullscreen" has actually been enabled.
    // MacOS does 10.7 fullscreen switch with an animation (that's about 1 second long)
    // if during that animation there's another call toggleFullScreen() is made
    // then macOS produces an output "not in fullscreen state" and ignores the call.

    self . setLevel ( NSNormalWindowLevel )

procedure TCocoaWindow . windowDidEnterFullScreen ( notification : NSNotification ):
    if not isInFullScreen then:
        isInFullScreen := true

procedure TCocoaWindow . windowDidExitFullScreen ( notification : NSNotification ):
    if isInFullScreen then:
        isInFullScreen := false
    if orderOutAfterFS then:
        self . orderOut ( nil )
        orderOutAfterFS := false
    else:
        if self . level <> self . keepWinLevel then:
            self . setLevel ( self . keepWinLevel )

procedure TCocoaWindow . dealloc:
    if ( fieldEditor <> nil ) then:
        fieldEditor . release
        fieldEditor := nil
    inherited dealloc

function TCocoaWindow . canBecomeKeyWindow : LCLObjCBoolean:
    Result := Assigned ( callback ) and callback . CanActivate

function TCocoaWindow . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaWindow . lclClearCallback:
    callback := nil
    contentView . lclClearCallback

procedure TCocoaWindow . scrollWheel ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . scrollWheel ( event ) then:
        inherited scrollWheel ( event )

// according to the current key handling logic, there is no longer any need
// to process LCL in TCocoaWindow.keyDown().
//
// because TCocoaWindowContentDocument was changed to inherit from
// TCocoaCustomControlWithBaseInputClient in 2024.
// in TCocoaCustomControlWithBaseInputClient.keyDown(), only NSTextInputContext
// is called, and inherited keyDown() is not called.
// one reason is that calling inherited keyDown() does not actually prevent beeping.
//
// only shortcut conversion via performKeyEquivalent()
// when the Command/Control Modifier Key is not held down.
//
// regarding the handling of the Space Key in Buttons and CheckBoxes,
// TCocoaButton.keyDown() has been added, avoiding the need to execute
// NSWindow.keyDown() to achieve the magic.
//
// Zoë Peterson provides a detailed explanation of the complete logic for
// Cocoa Key handling:
// https://gitlab.com/freepascal.org/lazarus/lazarus/-/work_items/35449
procedure TCocoaWindow . keyDown ( event : NSEvent ):
    var
        mn : NSMenu
    if performKeyEquivalent ( event ) then:
        Exit

    mn := NSApp . MainMenu
    if Assigned ( mn ) then:
        mn . performKeyEquivalent ( event )

// return proper focused responder by kind of class of NSResponder
function getProperFocusedResponder ( const win : NSWindow ; const aResponder : NSResponder ) : NSResponder:
    if aResponder <> nil then:
        Result := aResponder
    else:
        Result := win

    if Result . isKindOfClass ( TCocoaWindow ) then:
        Result := TCocoaWindowContent ( TCocoaWindow ( Result ) . contentView ) . documentView

// return responder callback by kind of class of NSResponder
function getResponderCallback ( const aResponder : NSResponder ) : ICommonCallback:
    var
        newResponder : NSResponder
        dl : NSObject
    Result := nil
    if not Assigned ( aResponder ) then:
        exit

    newResponder := aResponder
    if newResponder . isKindOfClass ( NSText ) then:
        dl := {%H-} NSObject ( NSText ( newResponder ) . delegate )
        if Assigned ( dl ) and ( dl . isKindOfClass ( NSView ) ) then:
            newResponder := NSResponder ( dl )
    else if newResponder . isKindOfClass ( NSWindow ) or newResponder . isKindOfClass ( TCocoaWindowContentDocument ) then:
        newResponder := nil
    else:
        newResponder := newResponder . lclContentView

    if Assigned ( newResponder ) then:
        Result := newResponder . lclGetCallback

// send KillFocus/SetFocus messages to LCL at the right time
// 1. KillFocus/SetFocus messages should be sent after LCLIntf.SetFocus() in LCL,
// and before generating CM_UIACTIVATE message in LCL,
// this adapts to LCL, just like Win32.
// 2. if KillFocus/SetFocus messages are delayed,
// such as at the end of TCocoaApplication.sendevent(), it will cause many problems.
// for example, there are two buttons showing the selected state.
// 3. makeFirstResponder() already avoids infinite loops caused by 'Focus-fight'
// between LCL and COCOA, see also:
// https://wiki.lazarus.freepascal.org/Cocoa_Internals/Application#Focus_Change
// 4. makeFirstResponder() is Reentrant and Thread-safe
function TCocoaWindow . makeFirstResponder ( aResponder : NSResponder ) : ObjCBOOL:
    var
        lastResponder : NSResponder
        newResponder : NSResponder
        lastCb : ICommonCallback
        newCb : ICommonCallback
        newRespsonderClassName : String
    inc ( makeFirstResponderCount )
    try:
        lastResponder := self . firstResponder
        newResponder := getProperFocusedResponder ( self , aResponder )
        if lastResponder = newResponder then:
            exit

        // get the callback of lastResponder first, because the callback of
        // lastResponder may be changed dynamically.
        // for example, when lastResponder is a FieldEditor.
        // see also: TCocoaFieldEditor.lclGetCallback()
        lastCb := getResponderCallback ( lastResponder )

        // do toggle Focused Control
        // Result=false when the focused control has not been changed
        // TCocoaWindow.makeFirstResponder() may be triggered reentrant here
        Result := inherited makeFirstResponder ( newResponder )
        if not Result then:
            exit

        // send KillFocus/SetFocus messages to LCL only at level one
        if makeFirstResponderCount > 1 then:
            exit

        // new Responder was not finalized until here
        newCb := getResponderCallback ( self . firstResponder )

        // different Controls in Cocoa may correspond to the same LCL Control
        // for example TextField and its FieldEditor both correspond to the same TEdit
        if lastCb = newCb then:
            exit

        // 1st: send KillFocus Message first
        if Assigned ( lastCb ) then:
            TCocoaLCLMessageUtil . ResignFirstResponder ( lastCb )

        // 2st: send SetFocus Message
        // TCocoaWindow.makeFirstResponder() may be triggered reentrant here
        if Assigned ( newCb ) then:
            TCocoaLCLMessageUtil . BecomeFirstResponder ( newCb )

        newRespsonderClassName := newResponder . lclClassName
    finally:
        dec ( makeFirstResponderCount )

function TCocoaWindow . makeFirstResponderFromLCL ( aResponder : NSResponder ) : ObjCBOOL:
    if makeFirstResponderCount = 0 then:
        // not in makeFirstResponder processing, call makeFirstResponder directly
        Result := makeFirstResponder ( aResponder )
    else:
        // otherwise, delay processing after makeFirstResponder
        aResponder . retain
        performSelector_withObject_afterDelay ( ObjCSelector ( 'DoMakeFirstResponder:' ) , aResponder , 0 )
        Result := true

procedure TCocoaWindow . DoMakeFirstResponder ( aResponder : NSResponder ):
    makeFirstResponder ( aResponder )
    aResponder . release

function TCocoaWindow . window_willUseFullScreenPresentationOptions ( window : NSWindow ; proposedOptions : NSApplicationPresentationOptions ) : NSApplicationPresentationOptions:
    Result := proposedOptions
    if self . autoHideToolBar then:
        Result := Result or NSApplicationPresentationAutoHideToolbar

function TCocoaWindowContentDocument . draggingEntered ( sender : NSDraggingInfoProtocol ) : NSDragOperation:
    Result := NSDragOperationNone
    if ( wincallback <> nil ) and ( wincallback . AcceptFilesDrag ) then:
        Result := sender . draggingSourceOperationMask ( )

function TCocoaWindowContentDocument . performDragOperation ( sender : NSDraggingInfoProtocol ) : LCLObjCBoolean:
    var
        {, lClasses}
        draggedURLs : NSArray
        lFiles : array of string
        i : Integer
        pboard : NSPasteboard
        lNSStr : NSString
        //lClass: pobjc_class;
    Result := False
    pboard := sender . draggingPasteboard ( )

    // Multiple strings
    draggedURLs := pboard . propertyListForType ( NSFilenamesPboardType )
    SetLength ( lFiles , draggedURLs . count )
    for i := 0 to draggedURLs . count - 1 do:
        lNSStr := NSString ( draggedURLs . objectAtIndex ( i ) )
        lFiles [ i ] := NSStringToString ( lNSStr )

    // Multiple URLs -> Results in strange URLs with file:// protocol
    {if pboard.types.containsObject(NSURLPboardType) then
  begin
    lClass := NSURL.classClass;
    lClasses := NSArray.arrayWithObjects_count(@lClass, 1);
    draggedURLs := pboard.readObjectsForClasses_options(lClasses, nil);
    SetLength(lFiles, draggedURLs.count);
    for i := 0 to draggedURLs.count-1 do
    begin
      lNSStr := NSURL(draggedURLs.objectAtIndex(i)).absoluteString;
      lFiles[i] := NSStringToString(lNSStr);
    end;
  end;}

    if ( Length ( lFiles ) > 0 ) and ( wincallback <> nil ) then:
        wincallback . DropFiles ( lFiles )
    Result := True

procedure TCocoaWindowContentDocument . setNeedsDisplay_ ( aflag : LCLObjCBoolean ):
    inherited setNeedsDisplay_ ( aflag )
    if Assigned ( overlay ) then:
        overlay . setNeedsDisplay_ ( aflag )

procedure TCocoaWindowContentDocument . setNeedsDisplayInRect ( arect : NSRect ):
    inherited setNeedsDisplayInRect ( arect )
    if Assigned ( overlay ) then:
        overlay . setNeedsDisplayInRect ( arect )

procedure TCocoaWindow . lclItemSelected ( sender : id ):

procedure TCocoaWindow . lclSwitchFullScreen ( AEnabled : Boolean ):
    const
        fsmask = NSWindowCollectionBehaviorFullScreenPrimary or NSWindowCollectionBehaviorFullScreenAuxiliary
    if isInFullScreen = AEnabled then:
        Exit
    // nothing to do

    //todo: there are two flavours of full-screen
    //      (soft) macOS 10.7+ toggleFullScreen()
    //      (hard) macOS 10.5+ enterFullScreenMode_withOptions()
    //      the function should be smart enough to figure out the available mode

    isInFullScreen := AEnabled
    if NSAppKitVersionNumber >= NSAppKitVersionNumber10_7 then:
        if Self . collectionBehavior and fsmask = 0 then:
            Self . setCollectionBehavior ( Self . collectionBehavior or NSWindowCollectionBehaviorFullScreenPrimary )
        Self . toggleFullScreen ( nil )
    else:
        if AEnabled then:
            fsview := TCocoaWindowContent ( contentView )
            fsview . fswin := self
            fsview . enterFullScreenMode_withOptions ( self . screen , nil )
        else:
            fsview . exitFullScreenModeWithOptions ( nil )
            self . setContentView ( fsview )
            fsview := nil

function TCocoaWindow . lclIsFullScreen : Boolean:
    Result := isInFullScreen

{ LCLWindowExtension }

function LCLWindowExtension . lclIsVisible : Boolean:
    Result := isVisible

procedure LCLWindowExtension . lclSetVisible ( AVisible : Boolean ):
    if AVisible then:
        orderFrontRegardless
    else:
        orderOut ( nil )

function LCLWindowExtension . lclIsEnabled : Boolean:
    Result := contentView . lclIsEnabled

procedure LCLWindowExtension . lclSetEnabled ( AEnabled : Boolean ):
    contentView . lclSetEnabled ( AEnabled )

function LCLWindowExtension . lclWindowState : Integer:
    const
        NSFullScreenWindowMask = 1 shl 14
    if isMiniaturized then:
        Result := SIZE_MINIMIZED
    else if ( styleMask and NSFullScreenWindowMask ) <> 0 then:
        Result := SIZE_FULLSCREEN
    else if isZoomed then:
        Result := SIZE_MAXIMIZED
    else:
        Result := SIZE_RESTORED

procedure LCLWindowExtension . lclInvalidateRect ( const r : TRect ):
    contentView . lclInvalidateRect ( r )

procedure LCLWindowExtension . lclInvalidate:
    contentView . lclInvalidate

procedure LCLWindowExtension . lclUpdate:
    contentView . lclUpdate

procedure LCLWindowExtension . lclLocalToScreen ( var X , Y : Integer ):
    var
        f : NSRect
    f := frame
    inc ( X , Round ( f . origin . x ) )
    inc ( Y , Round ( TCocoaScreenUtil . globalScreenBottom - NSMaxY ( f ) ) )

procedure LCLWindowExtension . lclScreenToLocal ( var X , Y : Integer ):
    var
        f : NSRect
    f := frame
    dec ( X , Round ( f . origin . x ) )
    dec ( Y , Round ( TCocoaScreenUtil . globalScreenBottom - NSMaxY ( f ) ) )

function LCLWindowExtension . lclFrame : TRect:
    if Assigned ( contentView ) then:
        Result := contentView . lclFrame
    else:
        Result := TCocoaScreenUtil . toLCL ( frame )

function LCLWindowExtension . lclGetTopBarHeight : integer:
    var
        nw , nf : NSRect
    nf := NSMakeRect ( 0 , 0 , 100 , 100 )
    nw := contentRectForFrameRect ( nf )
    result := round ( nf . size . height - nw . size . height )

procedure LCLWindowExtension . lclOffsetMousePos ( var Point : NSPoint ):
    Point . y := contentView . bounds . size . height - Point . y

procedure LCLWindowExtension . lclSetFrame ( const r : TRect ):
    var
        ns : NSRect
        h : integer
    ns := TCocoaScreenUtil . toCocoa ( r )

    // add topbar height
    h := lclGetTopBarHeight
    ns . size . height := ns . size . height + h
    ns . origin . y := ns . origin . y - h
    {$ifdef BOOLFIX}
    setFrame_display_ ( ns , Ord ( isVisible ) )
    {$else}
    setFrame_display ( ns , isVisible )
    {$endif}

function LCLWindowExtension . lclClientFrame : TRect:
    var
        wFrame , cFrame : NSRect
    wFrame := frame
    cFrame := contentRectForFrameRect ( wFrame )
    Result . Left := Round ( cFrame . origin . x - wFrame . origin . x )
    Result . Top := Round ( wFrame . origin . y + wFrame . size . height - cFrame . origin . y - cFrame . size . height )
    Result . Right := Result . Left + Round ( cFrame . size . width )
    Result . Bottom := Result . Top + Round ( cFrame . size . height )

end.
