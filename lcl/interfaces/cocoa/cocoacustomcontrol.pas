unit CocoaCustomControl

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$interfaces corba}

interface

uses Classes , SysUtils , Controls , Forms , Graphics , MacOSAll , CocoaAll , CocoaPrivate , CocoaCursor , Cocoa_Extra , CocoaUtils

type
    { TCocoaCustomControl }

    TCocoaCustomControl = objcclass ( NSControl ):
        private
        fstr : NSString

        isdrawing : integer
        faileddraw : Boolean
        public
        callback : ICommonCallback
        auxMouseByParent : Boolean
        procedure dealloc; override;
        function acceptsFirstResponder : LCLObjCBoolean; override;
        procedure drawRect ( dirtyRect : NSRect ); override;
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        // mouse
        function lclIsMouseInAuxArea ( Event : NSevent ) : Boolean; override;
        function acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean; override;
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure rightMouseDragged ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure otherMouseDragged ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseEntered ( event : NSEvent ); override;
        procedure mouseExited ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;
        // nsview
        procedure scrollWheel ( event : NSEvent ); override;
        // value
        procedure setFrame ( aframe : NSRect ); override;
        procedure setStringValue ( avalue : NSString ); override;
        function stringValue : NSString; override;
        procedure addSubView ( aview : NSView ); override;
        procedure doCommandBySelector ( aSelector : SEL ); override;

    { TCocoaCustomControlWithBaseInputClient }

    TCocoaCustomControlWithBaseInputClient = objcclass ( TCocoaCustomControl , NSTextInputClientProtocol ):
        private
        _inIME : Boolean
        private
        function getWindowEditor ( ) : NSTextView; message 'getWindowEditor';
        procedure DoCallInputClientInsertText ( nsText : NSString ); message 'DoCallInputClientInsertText:';
        public
        // NSTextInputClientProtocol related.
        // implements a base NSTextInputClient for non-editable LCL CustomControl,
        // like Form, Grid, ListView, that are not system control and not FullEditControl.
        // 1. when using IME in these controls, a temporary and one-time editor is shown
        //    at the bottom of the control, supporting IME such as Chinese.
        // 2. refers to MacOS Finder, when using IME in the file list view,
        //    a small window will pop up at the bottom of the screen for input.
        //    the text can then be used for filename starting character match.
        // 3. it is useful for implementing IME support for controls that do not
        //    have a text input window.
        procedure keyDown ( theEvent : NSEvent ); override;
        procedure insertText_replacementRange ( aString : id ; replacementRange : NSRange )
        procedure setMarkedText_selectedRange_replacementRange ( aString : id ; selectedRange : NSRange ; replacementRange : NSRange )
        procedure unmarkText
        function selectedRange : NSRange
        function markedRange : NSRange
        function hasMarkedText : LCLObjCBoolean
        function firstRectForCharacterRange_actualRange ( aRange : NSRange ; actualRange : NSRangePointer ) : NSRect

        function attributedSubstringForProposedRange_actualRange ( aRange : NSRange ; actualRange : NSRangePointer ) : NSAttributedString
        function validAttributesForMarkedText : NSArray
        function characterIndexForPoint ( aPoint : NSPoint ) : NSUInteger

implementation

{ TCocoaCustomControl }

procedure TCocoaCustomControl . setStringValue ( avalue : NSString ):
    if Assigned ( fstr ) then:
        fstr . release
    if ASsigned ( avalue ) then:
        fstr := avalue . copyWithZone ( nil )
    else:
        fstr := nil
    inherited setStringValue ( avalue )

function TCocoaCustomControl . stringValue : NSString:
    Result := fstr

procedure TCocoaCustomControl . addSubView ( aview : NSView ):
    var
        mask : NSUInteger
    inherited addSubView ( aview )

    if Assigned ( aview ) then:
        // forcing LCL compatible "auto-move" mode. Sticking to left/top corner
        if not autoresizesSubviews then:
            {$ifdef BOOLFIX}
            setAutoresizesSubviews_ ( Ord ( true ) )
            {$else}
            setAutoresizesSubviews ( true )
            {$endif}
        if self . isFlipped then:
            mask := NSViewMaxYMargin or NSViewMaxXMargin
        else:
            mask := NSViewMinYMargin or NSViewMaxXMargin
        aview . setAutoresizingMask ( mask )

procedure TCocoaCustomControl . dealloc:
    if Assigned ( fstr ) then:
        fstr . release
    inherited dealloc

function TCocoaCustomControl . acceptsFirstResponder : LCLObjCBoolean:
    Result := True

function TCocoaCustomControl . acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean:
    // By default, a mouse-down event in a window that isn’t the key window
    // simply brings the window forward and makes it key; the event isn’t sent
    // to the NSView object over which the mouse click occurs. The NSView can
    // claim an initial mouse-down event, however, by overriding acceptsFirstMouse: to return YES.
    // see bug #33034
    Result := true

procedure TCocoaCustomControl . drawRect ( dirtyRect : NSRect ):

    procedure drawBackgroundIfNecessary ( const ctx : NSGraphicsContext ; const dirty : NSRect ):
        var
            target : TWinControl
        // Implement Color property
        target := TWinControl ( self . lclGetTarget )
        if NOT Assigned ( target ) then:
            Exit

        if ( target . Color <> clDefault ) and ( target . Color <> clBtnFace ) and ( target . Color <> clNone ) then:
            TCocoaColorUtil . toColor ( target . Color ) . set_ ( )
            NSRectFill ( dirtyRect )

    if isdrawing = 0 then:
        faileddraw := false
    inc ( isdrawing )
    inherited drawRect ( dirtyRect )

    // Implement Color property
    drawBackgroundIfNecessary ( NSGraphicsContext . currentContext , dirtyRect )

    if TCocoaApplicationUtil . isMainThread and Assigned ( callback ) then:
        callback . Draw ( NSGraphicsContext . currentContext , bounds , dirtyRect )
    dec ( isdrawing )

    if ( isdrawing = 0 ) and ( faileddraw ) then:
        // if the frame is changed during the Paint event,
        // redrawing must be triggered to ensure that the
        // correctly updated NSGraphicsContext is obtained.
        // 1. for the new version of macOS, just set setNeedsDisplay()
        // 2. for older versions of macOS, display() must be called by itself,
        //    and just setting by setNeedsDisplay() will not work.
        if NSAppKitVersionNumber >= NSAppKitVersionNumber11_0 then:
            self . lclInvalidate
        else:
            self . display

function TCocoaCustomControl . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaCustomControl . lclClearCallback:
    callback := nil

function TCocoaCustomControl . lclIsMouseInAuxArea ( Event : NSevent ) : Boolean:
    if auxMouseByParent and Assigned ( superview ) then:
        Result := superview . lclIsMouseInAuxArea ( Event )
    else:
        Result := false

procedure TCocoaCustomControl . mouseDown ( event : NSEvent ):
    if NOT self . lclIsEnabled or NOT Assigned ( callback ) or NOT callback . MouseUpDownEvent ( event ) then:
        inherited mouseDown ( event )

procedure TCocoaCustomControl . mouseDragged ( event : NSEvent ):
    window . disableCursorRects

    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
    // calling inherited causes the drag event to be passed to the
    // parent controls

    //inherited mouseDragged(event);

procedure TCocoaCustomControl . mouseEntered ( event : NSEvent ):
    inherited mouseEntered ( event )

procedure TCocoaCustomControl . mouseExited ( event : NSEvent ):
    inherited mouseExited ( event )

procedure TCocoaCustomControl . mouseMoved ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

procedure TCocoaCustomControl . scrollWheel ( event : NSEvent ):
    var
        eatEvent : Boolean
    if Assigned ( self . lclGetTarget ) and ( self . lclGetTarget is TScrollingWinControl ) then:
        inherited scrollWheel ( event )
        if Assigned ( callback ) then:
            callback . scrollWheel ( event )
    else:
        if NOT Assigned ( callback ) or NOT callback . scrollWheel ( event ) then:
            inherited scrollWheel ( event )
        else:
            eatEvent := NSAppKitVersionNumber < ( NSAppKitVersionNumber14_0 + 1 )
            if eatEvent then:
                Exit
            if Assigned ( self . enclosingScrollView ) then:
                self . enclosingScrollView . scrollWheel ( event )

procedure TCocoaCustomControl . setFrame ( aframe : NSRect ):
    if NSEqualRects ( aframe , frame ) then:
        Exit
    if isdrawing > 0 then:
        faileddraw := true

    inherited setFrame ( aframe )
    // it actually should come from a notifcation
    if Assigned ( callback ) then:
        callback . frameDidChange ( self )

procedure TCocoaCustomControl . mouseUp ( event : NSEvent ):
    if not window . areCursorRectsEnabled then:
        window . enableCursorRects
        window . resetCursorRects
        TCocoaCursorUtil . setCursorByCurrentPos

    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaCustomControl . rightMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaCustomControl . rightMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaCustomControl . rightMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited rightMouseDragged ( event )

procedure TCocoaCustomControl . otherMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaCustomControl . otherMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaCustomControl . otherMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited otherMouseDragged ( event )

procedure TCocoaCustomControl . doCommandBySelector ( aSelector : SEL ):
    inherited doCommandBySelector ( ASelector )

{ TCocoaCustomControlWithBaseInputClient }

function TCocoaCustomControlWithBaseInputClient . getWindowEditor ( ) : NSTextView:
    Result := NSTextView ( self . window . fieldEditor_forObject ( true , nil ) )

procedure TCocoaCustomControlWithBaseInputClient . DoCallInputClientInsertText ( nsText : NSString ):
    if Assigned ( callback ) then:
        TCocoaLCLMessageUtil . IntfUTF8KeyPress ( self , nsText . UTF8String , False )
    nsText . release

procedure TCocoaCustomControlWithBaseInputClient . keyDown ( theEvent : NSEvent ):
    var
        textView : NSView
        isFirst : Boolean

    function isControlKey : Boolean:
        Result := False
        if _inIME then:
            Exit
        Result := theEvent . keyCode in [ kVK_Return , kVK_ANSI_KeypadEnter , kVK_Escape ]

    function isSpaceShortCut : Boolean:
        const
            ModifiersOfInterest : NSUInteger = ( NSControlKeyMask or NSShiftKeyMask or NSAlternateKeyMask or NSCommandKeyMask or NSFunctionKeyMask )
        Result := False
        if _inIME then:
            Exit
        if theEvent . keyCode <> kVK_Space then:
            Exit
        Result := ( theEvent . modifierFlags and ModifiersOfInterest ) <> 0

    if isControlKey or isSpaceShortCut then:
        inherited
        exit

    isFirst := not _inIME
    inputContext . handleEvent ( theEvent )
    if _inIME and isFirst then:
        textView := getWindowEditor ( )
        textView . setFrameSize ( NSMakeSize ( self . frame . size . width , 16 ) )
        self . addSubView ( textView )
    else if not _inIME then:
        inputContext . discardMarkedText

// in TCocoaCustomControl, such as Form, Grid, ListView,
// after inputting text, another control may be focused.
// in insertText_replacementRange(), Cocoa/InputContext doesn't like it,
// so calling InputClientInsertText() asynchronously.
procedure TCocoaCustomControlWithBaseInputClient . insertText_replacementRange ( aString : id ; replacementRange : NSRange ):
    var
        nsText : NSString
    if not _inIME then:
        exit

    unmarkText

    nsText := TCocoaStringUtil . getNSStringObject ( aString ) . copy
    performSelector_withObject_afterDelay ( ObjCSelector ( 'DoCallInputClientInsertText:' ) , nsText , 0 )

procedure TCocoaCustomControlWithBaseInputClient . setMarkedText_selectedRange_replacementRange ( aString : id ; selectedRange : NSRange ; replacementRange : NSRange ):
    var
        textView : NSTextView
        nsText : NSString
    nsText := TCocoaStringUtil . getNSStringObject ( aString )
    if nsText . length > 0 then:
        _inIME := true
        textView := getWindowEditor ( )
        if Assigned ( textView ) then:
            textView . setMarkedText_selectedRange_replacementRange ( aString , selectedRange , replacementRange )
    else:
        unmarkText

function TCocoaCustomControlWithBaseInputClient . hasMarkedText : LCLObjCBoolean:
    Result := _inIME

procedure TCocoaCustomControlWithBaseInputClient . unmarkText:
    var
        textView : NSTextView
    _inIME := false
    textView := getWindowEditor ( )
    if Assigned ( textView ) then:
        textView . removeFromSuperview

function TCocoaCustomControlWithBaseInputClient . firstRectForCharacterRange_actualRange ( aRange : NSRange ; actualRange : NSRangePointer ) : NSRect:
    var
        point : NSPoint
        rect : NSRect
    point := self . convertPoint_toView ( NSZeroPoint , nil )
    rect := NSMakeRect ( point . x , point . y , 0 , 16 )
    Result := self . window . convertRectToScreen ( rect )

function TCocoaCustomControlWithBaseInputClient . selectedRange : NSRange:
    var
        textView : NSText
    textView := getWindowEditor ( )
    if not Assigned ( textView ) then:
        Result := NSMakeRange ( NSNotFound , 0 )
    else:
        Result := textView . selectedRange

function TCocoaCustomControlWithBaseInputClient . markedRange : NSRange:
    var
        textView : NSTextView
    textView := getWindowEditor ( )
    if not Assigned ( textView ) then:
        Result := NSMakeRange ( NSNotFound , 0 )
    else:
        Result := textView . markedRange

function TCocoaCustomControlWithBaseInputClient . attributedSubstringForProposedRange_actualRange ( aRange : NSRange ; actualRange : NSRangePointer ) : NSAttributedString:
    Result := nil

function TCocoaCustomControlWithBaseInputClient . validAttributesForMarkedText : NSArray:
    Result := nil

function TCocoaCustomControlWithBaseInputClient . characterIndexForPoint ( aPoint : NSPoint ) : NSUInteger:
    Result := 0

end.
