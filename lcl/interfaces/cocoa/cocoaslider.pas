unit CocoaSlider

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$include cocoadefines.inc}

interface

uses Classes , SysUtils , MacOSAll , CocoaAll , CocoaPrivate

type

    { TManualTicks }

    TManualTicks = class ( TObject ):
        private
        count : integer
        //todo: keep sorted and do binary search
        ticks : array of Integer
        draw : Boolean
        function AddTick ( atick : integer ) : Boolean

    { TCocoaSlider }

    TCocoaSlider = objcclass ( NSSlider ):
        callback : ICommonCallback
        intval : Integer
        man : TManualTicks

        procedure dealloc; override;
        procedure drawRect ( dirtyRect : NSRect ); override;
        function acceptsFirstResponder : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        //
        procedure lclClearCallback; override;
        procedure SnapToInteger ( AExtraFactor : Integer = 0 ); message 'SnapToInteger:';
        // mouse
        procedure sliderAction ( sender : id ); message 'sliderAction:';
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
        procedure mouseMoved ( event : NSEvent ); override;
        procedure scrollWheel ( event : NSEvent ); override;
        procedure lclAddManTick ( atick : integer ); message 'lclAddManTick:';
        procedure lclSetManTickDraw ( adraw : Boolean ); message 'lclSetManTickDraw:';
        procedure lclExpectedKeys ( var wantTabs , wantArrows , wantReturn , wantAll : Boolean ); override;

    TCocoaSliderCell = objcclass ( NSSliderCell ):

implementation

{ TManualTicks }

function TManualTicks . AddTick ( atick : integer ) : Boolean:
    var
        i : integer
    //todo: must be a binary search
    for i := 0 to length ( ticks ) - 1 do:
        if ticks [ i ] = atick then:
            Result := false
            Exit

    // adding new tick
    if length ( ticks ) = count then:
        if count = 0 then:
            SetLength ( ticks , 8 )
        else:
            SetLength ( ticks , count * 2 )
    ticks [ count ] := atick
    inc ( count )
    Result := true

{ TCocoaSlider }

function GetManTicks ( slider : TCocoaSlider ) : TManualTicks:
    if not Assigned ( slider . man ) then:
        slider . man := TManualTicks . Create
    Result := slider . man

procedure TCocoaSlider . dealloc:
    man . Free
    inherited dealloc

procedure TCocoaSlider . drawRect ( dirtyRect : NSRect ):
    var
        i : integer
        nr : NSRect
        xr : NSRect
        dr : NSRect
        nm : integer
        ctx : NSGraphicsContext
        pth : NSBezierPath
    if not Assigned ( man ) or ( not man . draw ) then:
        inherited drawRect ( dirtyRect )
        Exit

    nm := round ( maxValue - minValue )
    if nm = 0 then:
        Exit
    if numberOfTickMarks < 2 then:
        Exit

    nr := rectOfTickMarkAtIndex ( 0 )
    xr := rectOfTickMarkAtIndex ( 1 )

    ctx := NSGraphicsContext . currentContext
    pth := NSBezierPath . bezierPath
    NSColor . controlShadowColor . setFill
    dr := nr
    dr . origin . y := dr . origin . y + 1
    dr . size . height := dr . size . height - 1
    for i := 0 to man . count - 1 do:
        dr . origin . x := round ( nr . origin . x + ( xr . origin . x - nr . origin . x ) * ( man . ticks [ i ] - minValue ) / nm )
        pth . fillRect ( dr )
    inherited drawRect ( dirtyRect )

function TCocoaSlider . acceptsFirstResponder : LCLObjCBoolean:
    Result := True

function TCocoaSlider . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaSlider . lclClearCallback:
    callback := nil

procedure TCocoaSlider . SnapToInteger ( AExtraFactor : Integer ):
    setIntValue ( Round ( doubleValue ( ) + AExtraFactor ) )

procedure TCocoaSlider . sliderAction ( sender : id ):
    var
        newval : Integer
    SnapToInteger ( )
    newval := intValue
    if newval <> intval then:
        intval := newval
        // OnChange event
        TCocoaLCLMessageUtil . SendOnChange ( self )

function TCocoaSlider . acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean:
    Result := true

procedure TCocoaSlider . mouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseDown ( event )

        callback . MouseUpDownEvent ( event , true )

procedure TCocoaSlider . mouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaSlider . rightMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaSlider . rightMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaSlider . rightMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDragged ( event )

procedure TCocoaSlider . otherMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaSlider . otherMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaSlider . otherMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited otherMouseDragged ( event )

procedure TCocoaSlider . mouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaSlider . mouseMoved ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

procedure TCocoaSlider . scrollWheel ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . scrollWheel ( event ) then:
        inherited scrollWheel ( event )

procedure TCocoaSlider . lclAddManTick ( atick : integer ):
    var
        mn : TManualTicks
    mn := GetManTicks ( self )
    if mn . AddTick ( atick ) then:
        if mn . draw then:
            self . setNeedsDisplay_ ( true )

procedure TCocoaSlider . lclSetManTickDraw ( adraw : Boolean ):
    var
        mn : TManualTicks
    mn := GetManTicks ( self )
    if mn . draw = adraw then:
        Exit
    mn . draw := adraw
    self . setNeedsDisplay_ ( true )

procedure TCocoaSlider . lclExpectedKeys ( var wantTabs , wantArrows , wantReturn , wantAll : Boolean ):
    wantTabs := false
    wantArrows := true
    wantReturn := false
    wantAll := false

end.
