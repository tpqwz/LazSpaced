{ $Id: $}
{                  --------------------------------------------
                  cocoabuttons.pas  -  Cocoa internal classes
                  --------------------------------------------

 This unit contains the private classhierarchy for the Cocoa implemetations

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CocoaButtons

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$interfaces corba}
{$include cocoadefines.inc}

interface

uses Types , Classes , SysUtils , Graphics , Controls , MacOSAll , CocoaAll , CocoaPrivate , CocoaConst , CocoaUtils

type

    { IButtonCallback }

    IButtonCallback = interface ( ICommonCallback ):
        procedure ButtonClick
        procedure GetAllowMixedState ( var allowed : Boolean )

    { TCocoaButton }

    TCocoaButton = objcclass ( NSButton ):
        protected
        procedure actionButtonClick ( sender : NSObject ); message 'actionButtonClick:';
        procedure boundsDidChange ( sender : NSNotification ); message 'boundsDidChange:';
        procedure frameDidChange ( sender : NSNotification ); message 'frameDidChange:';
        public
        callback : IButtonCallback
        Glyph : TBitmap

        smallHeight : integer
        miniHeight : integer
        adjustFontToControlSize : Boolean
        procedure dealloc; override;
        function initWithFrame ( frameRect : NSRect ) : id; override;
        function acceptsFirstResponder : LCLObjCBoolean; override;
        procedure drawRect ( dirtyRect : NSRect ); override;
        function lclGetCallback : ICommonCallback; override;
        // keyboard
        procedure lclClearCallback; override;
        procedure keyDown ( event : NSEvent ); override;
        // mouse
        function performKeyEquivalent ( event : NSEvent ) : LCLObjCBoolean; override;
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseEntered ( event : NSEvent ); override;
        procedure mouseExited ( event : NSEvent ); override;
        // lcl overrides
        procedure mouseMoved ( event : NSEvent ); override;
        procedure lclSetFrame ( const r : TRect ); override;
        procedure lclCheckMixedAllowance; message 'lclCheckMixedAllowance';
        // cocoa
        function lclGetFrameToLayoutDelta : TRect; override;
        procedure setState ( astate : NSInteger ); override;

    { TCocoaButtonNeedFocusRing }

    TCocoaButtonNeedFocusRing = objcclass ( TCocoaButton ):

    { IStepperCallback }

    IStepperCallback = interface ( ICommonCallback ):
        procedure BeforeChange ( var Allowed : Boolean )
        procedure Change ( NewValue : Double ; isUpPressed : Boolean ; var Allowed : Boolean )
        procedure UpdownClick ( isUpPressed : Boolean )

    { TCocoaStepper }

    TCocoaStepper = objcclass ( NSStepper ):
        callback : IStepperCallback
        lastValue : Double
        procedure stepperAction ( sender : NSObject ); message 'stepperAction:';
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;

    { TCocoaButtonUtil }

    TCocoaButtonUtil = class:
        public
        class function adjustSizeIfNecessary ( const button : NSButton ; const aSize : NSSize ) : NSSize

implementation

{ TCocoaButtonUtil }

class function TCocoaButtonUtil . adjustSizeIfNecessary ( const button : NSButton ; const aSize : NSSize ) : NSSize:
    Result := aSize
    if button . bezelStyle = NSRegularSquareBezelStyle then:
        // if the height of NSButton with NSRegularSquareBezelStyle is too small,
        // a strange rectangular color block will be shown in the Button,
        // in dark mode.
        // FYI: https://github.com/doublecmd/doublecmd/issues/1775
        if Result . Height < BUTTON_MIN_HEIGHT_NSRegularSquareBezelStyle then:
            Result . Height := BUTTON_MIN_HEIGHT_NSRegularSquareBezelStyle

{ TCocoaStepper }

procedure TCocoaStepper . stepperAction ( sender : NSObject ):
    var
        allowChange : Boolean
        updownpress : Boolean

    function upOrDownWithoutWrap : Boolean:
        if self . doubleValue > self . lastValue then:
            Result := True
        else if self . doubleValue > self . lastValue then:
            Result := False
        else:
            if self . doubleValue = self . maxValue then:
                Result := True
            else:
                Result := False

    function upOrDownWithWrap : Boolean:
        if ( self . doubleValue = self . minValue ) and ( self . lastValue = self . maxValue ) then:
            Result := True
        else if ( self . doubleValue = self . maxValue ) and ( self . lastValue = self . minValue ) then:
            Result := False
        else if self . doubleValue > self . lastValue then:
            Result := True
        else:
            Result := False

    function upOrDown : Boolean:
        if self . valueWraps then:
            Result := upOrDownWithWrap
        else:
            Result := upOrDownWithoutWrap

    allowChange := true
    updownpress := upOrDown

    if Assigned ( callback ) then:
        callback . BeforeChange ( allowChange )
        callback . Change ( self . doubleValue , updownpress , allowChange )

    if not allowChange then:
        setDoubleValue ( self . lastValue )
    else:
        self . lastValue := doubleValue

    if allowChange and Assigned ( callback ) then:
        callback . UpdownClick ( updownpress )

procedure TCocoaStepper . mouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseDown ( event )
        if Assigned ( Callback ) then:
            callback . MouseUpDownEvent ( event , true )

procedure TCocoaStepper . mouseUp ( event : NSEvent ):
    if not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaStepper . rightMouseDown ( event : NSEvent ):
    if not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaStepper . rightMouseUp ( event : NSEvent ):
    if not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaStepper . otherMouseDown ( event : NSEvent ):
    if not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaStepper . otherMouseUp ( event : NSEvent ):
    if not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaStepper . mouseDragged ( event : NSEvent ):
    if not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaStepper . mouseMoved ( event : NSEvent ):
    if not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

function TCocoaStepper . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaStepper . lclClearCallback:
    callback := nil

{ TCocoaButton }

procedure TCocoaButton . lclSetFrame ( const r : TRect ):
    var
        lBtnHeight , lDiff : Integer
        lRoundBtnSize : NSSize
        newFrame : TRect
        size : NSSize
    // NSTexturedRoundedBezelStyle should be the preferred style, but it has a fixed height!
    // fittingSize is 10.7+
    {  if respondsToSelector(objcselector('fittingSize')) then
  begin
    lBtnHeight := r.Bottom - r.Top;
    lRoundBtnSize := fittingSize();
    lDiff := Abs(Round(lRoundBtnSize.Height) - lBtnHeight);
    if lDiff < 4 then // this nr of pixels maximum size difference is arbitrary and we could choose another number
      setBezelStyle(NSTexturedRoundedBezelStyle)
    else
      setBezelStyle(NSTexturedSquareBezelStyle);
  end
  else
    setBezelStyle(NSTexturedSquareBezelStyle);
  }
    Size . width := r . Width
    Size . height := r . Height
    Size := TCocoaButtonUtil . adjustSizeIfNecessary ( self , Size )

    newFrame := r
    newFrame . Width := Round ( Size . width )
    newFrame . Height := Round ( Size . height )

    if ( miniHeight <> 0 ) or ( smallHeight <> 0 ) then:
        TCocoaViewUtil . setSize ( Self , newFrame . Bottom - newFrame . Top , miniHeight , smallHeight , adjustFontToControlSize )
    inherited lclSetFrame ( newFrame )

procedure TCocoaButton . lclCheckMixedAllowance:
    var
        allowed : Boolean
    if allowsMixedState and Assigned ( callback ) then:
        allowed := false
        callback . GetAllowMixedState ( allowed )
        if not allowed then:
            // "mixed" should be following by "On" state
            // lclCheckMixedAllowance is called prior to changing
            // the state. So the state needs to be switched to "Off"
            // so it could be then switched to "On" by Cocoa
            if state = NSMixedState then:
                inherited setState ( NSOffState )
            {$ifdef BOOLFIX}
            setAllowsMixedState_ ( Ord ( false ) )
            {$else}
            setAllowsMixedState ( false )
            {$endif}

function TCocoaButton . lclGetFrameToLayoutDelta : TRect:
    case bezelStyle of:
        NSRoundedBezelStyle:
            // todo: on 10.7 or later there's a special API for that!
            // The data is received from 10.6 Interface Builder
            case NSCell ( Self . Cell ) . controlSize of:
                NSSmallControlSize:
                    Result . Left := 5
                    Result . Top := 4
                    Result . Right := - 5
                    Result . Bottom := - 7
                NSMiniControlSize:
                    Result . Left := 1
                    Result . Top := 0
                    Result . Right := - 1
                    Result . Bottom := - 2
                else:
                    // NSRegularControlSize
                    Result . Left := 6
                    Result . Top := 5
                    Result . Right := - 6
                    Result . Bottom := - 7
        else:
            Result := inherited lclGetFrameToLayoutDelta

procedure TCocoaButton . setState ( astate : NSInteger ):
    var
        ch : Boolean
    ch := astate <> state
    inherited setState ( astate )
    if ch then:
        TCocoaLCLMessageUtil . SendOnChange ( self )

procedure TCocoaButton . actionButtonClick ( sender : NSObject ):
    // this is the action handler of button
    if Assigned ( callback ) then:
        callback . ButtonClick

procedure TCocoaButton . boundsDidChange ( sender : NSNotification ):
    if Assigned ( callback ) then:
        callback . boundsDidChange ( self )

procedure TCocoaButton . frameDidChange ( sender : NSNotification ):
    if Assigned ( callback ) then:
        callback . frameDidChange ( self )

procedure TCocoaButton . dealloc:
    if Assigned ( Glyph ) then:
        FreeAndNil ( Glyph )

    inherited dealloc

function TCocoaButton . initWithFrame ( frameRect : NSRect ) : id:
    Result := inherited initWithFrame ( frameRect )
    if Assigned ( Result ) then:
        setTarget ( Self )
        setAction ( objcselector ( 'actionButtonClick:' ) )
        TCocoaViewUtil . updateFocusRing ( self , TWinControl ( lclGetTarget ) )
        //  todo: find a way to release notifications below
        //  NSNotificationCenter.defaultCenter.addObserver_selector_name_object(Self, objcselector('boundsDidChange:'), NSViewBoundsDidChangeNotification, Result);
        //  NSNotificationCenter.defaultCenter.addObserver_selector_name_object(Self, objcselector('frameDidChange:'), NSViewFrameDidChangeNotification, Result);
        //  Result.setPostsBoundsChangedNotifications(True);
        //  Result.setPostsFrameChangedNotifications(True);

function TCocoaButton . acceptsFirstResponder : LCLObjCBoolean:
    Result := True

procedure TCocoaButton . drawRect ( dirtyRect : NSRect ):
    var
        ctx : NSGraphicsContext
    inherited drawRect ( dirtyRect )
    if TCocoaApplicationUtil . isMainThread and Assigned ( callback ) then:
        callback . Draw ( NSGraphicsContext . currentContext , bounds , dirtyRect )

function TCocoaButton . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaButton . lclClearCallback:
    callback := nil

procedure TCocoaButton . keyDown ( event : NSEvent ):
    if event . keyCode = kVK_Space then:
        lclCheckMixedAllowance
        self . performClick ( nil )

function TCocoaButton . performKeyEquivalent ( event : NSEvent ) : LCLObjCBoolean:
    // "Return" is a keyEquivalent for a "default" button"
    // LCL provides its own mechanism for handling default buttons
    if ( keyEquivalent . length = 1 ) and ( keyEquivalentModifierMask = 0 ) and ( keyEquivalent . characterAtIndex ( 0 ) = NSCarriageReturnCharacter ) then:
        Result := False
    else:
        Result := inherited performKeyEquivalent ( event )

procedure TCocoaButton . mouseUp ( event : NSEvent ):
    if not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaButton . rightMouseDown ( event : NSEvent ):
    if not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaButton . rightMouseUp ( event : NSEvent ):
    if not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaButton . otherMouseDown ( event : NSEvent ):
    if not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaButton . otherMouseUp ( event : NSEvent ):
    if not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaButton . mouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        lclCheckMixedAllowance
        // We need to call the inherited regardless of the result of the call to
        // MouseUpDownEvent otherwise mouse clicks don't work, see bug 30131
        inherited mouseDown ( event )
        if Assigned ( callback ) then:
            callback . MouseUpDownEvent ( event , true )

procedure TCocoaButton . mouseDragged ( event : NSEvent ):
    if not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaButton . mouseEntered ( event : NSEvent ):
    inherited mouseEntered ( event )

procedure TCocoaButton . mouseExited ( event : NSEvent ):
    inherited mouseExited ( event )

procedure TCocoaButton . mouseMoved ( event : NSEvent ):
    if not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

end.
