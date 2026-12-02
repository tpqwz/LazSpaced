{ $Id: $}
{                  --------------------------------------------
                  cocoascrollers.pas  -  Cocoa internal classes
                  --------------------------------------------

 This unit contains the private classhierarchy for the Cocoa implemetations

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CocoaScrollerImpl

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$interfaces corba}
{$include cocoadefines.inc}

interface

uses Classes , SysUtils , MacOSAll , CocoaAll , CocoaScrolling , CocoaConfig

function CocoaScrollStyleManagerCreatorImpl ( const sv : NSView ; const style : NSScrollerStyle ) : TCocoaScrollStyleManager

implementation

type

    { TCocoaScrollBarEffectAlpha }

    TCocoaScrollBarEffectAlpha = objcclass ( TCocoaScrollBarEffect ):
        private
        procedure onAlphaTimer ( timer : NSTimer ); message 'onAlphaTimer:';
        protected
        currentAlpha : Double
        stepAlpha : Double
        maxAlpha : Double

        manager : TCocoaScrollBarStyleManager
        scroller : NSScroller
        alphaTimer : NSTimer
        protected
        procedure fade ( inc : Double ; max : Double ); message 'fadeInc:max:';
        procedure onDestroy; override;

    { TCocoaScrollBarEffectOverlay }

    TCocoaScrollBarEffectOverlay = objcclass ( TCocoaScrollBarEffectAlpha ):
        private
        procedure onDelayShowingTimer ( timer : NSTimer ); message 'onDelayShowingTimer:';
        procedure onDelayHidingTimer ( timer : NSTimer ); message 'onDelayHidingTimer:';
        procedure onExpandTimer ( timer : NSTimer ); message 'onExpandTimer:';
        procedure setDelayTimer ( timeInterval : Double ; onTimer : SEL ); message 'setDelayTimer:timeInterval:';
        protected
        currentKnobPosition : Double
        currentKnobProportion : Double
        entered : Boolean
        expandedSize : Integer

        delayTimer : NSTimer
        expandTimer : NSTimer
        protected
        procedure setDelayShowingTimer; message 'setDelayShowingTimer';
        procedure setDelayHidingTimer; message 'setDelayHidingTimer';
        procedure setExpandTimer; message 'setExpandTimer';
        procedure onDestroy; override;
        public
        procedure cancelDelay; message 'cancelDelay';

    { TCocoaScrollStyleManagerLegacy }

    TCocoaScrollStyleManagerLegacy = class ( TCocoaScrollStyleManager ):
        protected
        function isBarOccupyBound : Boolean; override;
        public
        procedure onKnobValueUpdated ( scroller : NSScroller ; var knobPosition : Double ; var knobProportion : Double ); override;
        procedure onDrawKnob ( scroller : NSScroller ); override;
        function onDrawKnobSlot ( scroller : NSScroller ; var slotRect : NSRect ) : Boolean; override;
        procedure onMouseEntered ( scroller : NSScroller ); override;
        procedure onMouseExited ( scroller : NSScroller ); override;
        function createScrollBarEffect ( scroller : NSScroller ) : TCocoaScrollBarEffect; override;
        procedure availScrollBar ( scroller : NSScroller ; available : Boolean ); override;
        function isAvailableScrollBar ( scroller : NSScroller ) : Boolean; override;
        procedure showScrollBar ( scroller : NSScroller ; now : Boolean = True ); override;
        procedure tempHideScrollBar ( scroller : NSScroller ); override;

    { TCocoaScrollStyleManagerOverlay }

    TCocoaScrollStyleManagerOverlay = class ( TCocoaScrollStyleManager ):
        private
        procedure doShowScrollBar ( scroller : NSScroller ; now : Boolean = True )
        protected
        function isBarOccupyBound : Boolean; override;
        public
        procedure onKnobValueUpdated ( scroller : NSScroller ; var knobPosition : Double ; var knobProportion : Double ); override;
        procedure onDrawKnob ( scroller : NSScroller ); override;
        function onDrawKnobSlot ( scroller : NSScroller ; var slotRect : NSRect ) : Boolean; override;
        procedure onMouseEntered ( scroller : NSScroller ); override;
        procedure onMouseExited ( scroller : NSScroller ); override;
        function createScrollBarEffect ( scroller : NSScroller ) : TCocoaScrollBarEffect; override;
        procedure availScrollBar ( scroller : NSScroller ; available : Boolean ); override;
        function isAvailableScrollBar ( scroller : NSScroller ) : Boolean; override;
        procedure showScrollBar ( scroller : NSScroller ; now : Boolean = True ); override;
        procedure tempHideScrollBar ( scroller : NSScroller ); override;

function CocoaScrollStyleManagerCreatorImpl ( const sv : NSView ; const style : NSScrollerStyle ) : TCocoaScrollStyleManager:
    var
        manualScrollView : TCocoaManualScrollView Absolute sv
    if style = NSScrollerStyleLegacy then:
        if Assigned ( sv ) then:
            Result := TCocoaScrollStyleManagerLegacy . createForScrollView ( manualScrollView )
        else:
            Result := TCocoaScrollStyleManagerLegacy . createForScrollBar
    else:
        Result := TCocoaScrollStyleManagerOverlay . createForScrollView ( manualScrollView )

{ TCocoaScrollBarEffectAlpha }

procedure TCocoaScrollBarEffectAlpha . onAlphaTimer ( timer : NSTimer ):
    var
        done : Boolean = false
    if timer <> alphaTimer then:
        timer . invalidate
        Exit

    self . currentAlpha := self . currentAlpha + self . stepAlpha
    if self . currentAlpha < 0.01 then:
        self . currentAlpha := 0

    if self . stepAlpha > 0 then:
        if self . currentAlpha >= self . maxAlpha then:
            self . currentAlpha := self . maxAlpha
            done := True
    else:
        if self . currentAlpha <= self . maxAlpha then:
            self . currentAlpha := self . maxAlpha
            done := True

    if done then:
        timer . invalidate
        alphaTimer := nil

    self . scroller . setNeedsDisplay_ ( True )

procedure TCocoaScrollBarEffectAlpha . fade ( inc : Double ; max : Double ):
    if Assigned ( self . alphaTimer ) then:
        self . alphaTimer . invalidate

    self . stepAlpha := inc
    self . maxAlpha := max
    self . alphaTimer := NSTimer . scheduledTimerWithTimeInterval_target_selector_userInfo_repeats ( CocoaConfigScroller . fadeTimeInterval , self , ObjCSelector ( 'onAlphaTimer:' ) , nil , true )

procedure TCocoaScrollBarEffectAlpha . onDestroy:
    if Assigned ( self . alphaTimer ) then:
        self . alphaTimer . invalidate
        self . alphaTimer := nil

{ TCocoaScrollBarEffectOverlay }

procedure TCocoaScrollBarEffectOverlay . onDelayShowingTimer ( timer : NSTimer ):
    self . delayTimer := nil
    self . manager . showScrollBar ( self . scroller )

procedure TCocoaScrollBarEffectOverlay . onDelayHidingTimer ( timer : NSTimer ):
    self . delayTimer := nil
    self . fade ( CocoaConfigScroller . overlay . bar . alphaFadeStep , CocoaConfigScroller . overlay . bar . alphaFadeTo )

procedure TCocoaScrollBarEffectOverlay . onExpandTimer ( timer : NSTimer ):
    var
        done : Boolean = false
    if timer <> expandTimer then:
        timer . invalidate
        Exit

    if self . expandedSize < CocoaConfigScroller . overlay . bar . expandSize then:
        self . expandedSize := self . expandedSize + 1
    else:
        done := True

    if done then:
        timer . invalidate
        self . expandTimer := nil

    self . scroller . setNeedsDisplay_ ( True )

procedure TCocoaScrollBarEffectOverlay . setDelayTimer ( timeInterval : Double ; onTimer : SEL ):
    if Assigned ( self . expandTimer ) then:
        self . expandTimer . invalidate
        self . expandTimer := nil

    self . cancelDelay

    self . delayTimer := NSTimer . scheduledTimerWithTimeInterval_target_selector_userInfo_repeats ( timeInterval , self , onTimer , nil , false )

procedure TCocoaScrollBarEffectOverlay . setDelayShowingTimer:
    self . setDelayTimer ( CocoaConfigScroller . overlay . bar . autoShowDelayTime , ObjCSelector ( 'onDelayShowingTimer:' ) )

procedure TCocoaScrollBarEffectOverlay . setDelayHidingTimer:
    self . setDelayTimer ( CocoaConfigScroller . overlay . bar . autoHideDelayTime , ObjCSelector ( 'onDelayHidingTimer:' ) )

procedure TCocoaScrollBarEffectOverlay . setExpandTimer:
    self . cancelDelay

    if Assigned ( self . expandTimer ) then:
        self . expandTimer . invalidate

    self . expandTimer := NSTimer . scheduledTimerWithTimeInterval_target_selector_userInfo_repeats ( CocoaConfigScroller . overlay . bar . expandTimeInterval , self , ObjCSelector ( 'onExpandTimer:' ) , nil , True )

procedure TCocoaScrollBarEffectOverlay . onDestroy:
    self . cancelDelay
    if Assigned ( self . expandTimer ) then:
        self . expandTimer . invalidate
        self . expandTimer := nil
    inherited onDestroy

procedure TCocoaScrollBarEffectOverlay . cancelDelay:
    if Assigned ( self . delayTimer ) then:
        self . delayTimer . invalidate
        self . delayTimer := nil

{ TCocoaScrollViewStyleManagerLegacy }

function TCocoaScrollStyleManagerLegacy . createScrollBarEffect ( scroller : NSScroller ) : TCocoaScrollBarEffect:
    var
        effect : TCocoaScrollBarEffectAlpha
    effect := TCocoaScrollBarEffectAlpha . alloc . Init
    effect . scroller := scroller
    effect . manager := self
    effect . currentAlpha := CocoaConfigScroller . legacy . knob . alpha
    Result := effect

procedure TCocoaScrollStyleManagerLegacy . availScrollBar ( scroller : NSScroller ; available : Boolean ):
    if NOT Assigned ( scroller ) then:
        Exit

    if NOT available then:
        scroller . setHidden ( True )
        Exit

    if scroller . knobProportion = 1 then:
        Exit

    if scroller . isHidden then:
        scroller . setHidden ( false )
        scroller . setAlphaValue ( 1 )

function TCocoaScrollStyleManagerLegacy . isAvailableScrollBar ( scroller : NSScroller ) : Boolean:
    Result := Assigned ( scroller ) and NOT scroller . isHidden and ( 0 < scroller . knobProportion ) and ( scroller . knobProportion < 1 )

procedure TCocoaScrollStyleManagerLegacy . showScrollBar ( scroller : NSScroller ; now : Boolean ):
    if NOT Assigned ( scroller ) then:
        Exit

    if scroller . knobProportion = 1 then:
        Exit

    scroller . setHidden ( False )
    scroller . setAlphaValue ( 1 )
    scroller . setNeedsDisplay_ ( True )

procedure TCocoaScrollStyleManagerLegacy . tempHideScrollBar ( scroller : NSScroller ):

procedure TCocoaScrollStyleManagerLegacy . onDrawKnob ( scroller : NSScroller ):
    var
        scrollBar : TCocoaScrollBar Absolute scroller
        rect : NSRect
        path : NSBezierPath
        color : CIColor
        alpha : CGFloat
    rect := scrollBar . rectForPart ( NSScrollerKnob )
    rect := NSInsetRect ( rect , 1 , 1 )
    if scrollBar . IsHorizontal then:
        rect . origin . y := rect . origin . y + CocoaConfigScroller . legacy . knob . pos
        rect . size . height := rect . size . height - CocoaConfigScroller . legacy . knob . shrunkSize
    else:
        rect . origin . x := rect . origin . x + CocoaConfigScroller . legacy . knob . pos
        rect . size . width := rect . size . width - CocoaConfigScroller . legacy . knob . shrunkSize

    alpha := TCocoaScrollBarEffectAlpha ( scrollBar . effect ) . currentAlpha
    path := NSBezierPath . bezierPathWithRoundedRect_xRadius_yRadius ( rect , CocoaConfigScroller . legacy . knob . radius , CocoaConfigScroller . legacy . knob . radius )
    color := CIColor . alloc . initWithColor ( CocoaConfigScroller . legacy . knob . color ( ) )
    NSColor . colorWithRed_green_blue_alpha ( color . red , color . green , color . blue , alpha ) . set_
    path . fill

function TCocoaScrollStyleManagerLegacy . onDrawKnobSlot ( scroller : NSScroller ; var slotRect : NSRect ) : Boolean:
    Result := true

function TCocoaScrollStyleManagerLegacy . isBarOccupyBound : Boolean:
    Result := True

procedure TCocoaScrollStyleManagerLegacy . onKnobValueUpdated ( scroller : NSScroller ; var knobPosition : Double ; var knobProportion : Double ):

procedure TCocoaScrollStyleManagerLegacy . onMouseEntered ( scroller : NSScroller ):
    var
        effect : TCocoaScrollBarEffectAlpha
    effect := TCocoaScrollBarEffectAlpha ( TCocoaScrollBar ( scroller ) . effect )
    effect . fade ( CocoaConfigScroller . legacy . knob . fadeStep , CocoaConfigScroller . legacy . knob . alphaBlack )

procedure TCocoaScrollStyleManagerLegacy . onMouseExited ( scroller : NSScroller ):
    var
        effect : TCocoaScrollBarEffectAlpha
    effect := TCocoaScrollBarEffectAlpha ( TCocoaScrollBar ( scroller ) . effect )
    effect . fade ( - CocoaConfigScroller . legacy . knob . fadeStep , CocoaConfigScroller . legacy . knob . alpha )

{ TCocoaScrollStyleManagerOverlay }

procedure TCocoaScrollStyleManagerOverlay . onDrawKnob ( scroller : NSScroller ):
    var
        scrollBar : TCocoaScrollBar Absolute scroller
        effect : TCocoaScrollBarEffectOverlay
        rect : NSRect
        path : NSBezierPath
        radius : CGFloat
    effect := TCocoaScrollBarEffectOverlay ( scrollBar . effect )

    scroller . setAlphaValue ( effect . currentAlpha )
    if effect . currentAlpha = 0 then:
        scroller . setHidden ( true )
        effect . expandedSize := 0
        Exit

    rect := scrollBar . rectForPart ( NSScrollerKnob )
    rect := NSInsetRect ( rect , 1 , 1 )
    if scrollBar . IsHorizontal then:
        rect . origin . y := rect . origin . y + CocoaConfigScroller . overlay . knob . pos - effect . expandedSize
        rect . size . height := rect . size . height - CocoaConfigScroller . overlay . knob . shrunkSize + effect . expandedSize
    else:
        rect . origin . x := rect . origin . x + CocoaConfigScroller . overlay . knob . pos - effect . expandedSize
        rect . size . width := rect . size . width - CocoaConfigScroller . overlay . knob . shrunkSize + effect . expandedSize

    radius := CocoaConfigScroller . overlay . knob . radius + effect . expandedSize / 2
    path := NSBezierPath . bezierPathWithRoundedRect_xRadius_yRadius ( rect , radius , radius )
    CocoaConfigScroller . overlay . knob . color ( ) . set_
    path . fill

    if scroller . knobProportion < 1 then:
        scroller . setHidden ( false )

function TCocoaScrollStyleManagerOverlay . onDrawKnobSlot ( scroller : NSScroller ; var slotRect : NSRect ) : Boolean:
    var
        scrollBar : TCocoaScrollBar Absolute scroller
        effect : TCocoaScrollBarEffectOverlay
    effect := TCocoaScrollBarEffectOverlay ( scrollBar . effect )
    Result := effect . expandedSize > 0

function TCocoaScrollStyleManagerOverlay . isBarOccupyBound : Boolean:
    Result := False

procedure TCocoaScrollStyleManagerOverlay . onKnobValueUpdated ( scroller : NSScroller ; var knobPosition : Double ; var knobProportion : Double ):
    var
        scrollBar : TCocoaScrollBar Absolute scroller
        effect : TCocoaScrollBarEffectOverlay
        slotRect : NSRect
        slotSize : CGFloat
    effect := TCocoaScrollBarEffectOverlay ( scrollBar . effect )

    slotRect := scroller . rectForPart ( NSScrollerKnobSlot )
    if scrollBar . IsHorizontal then:
        slotSize := slotRect . size . width
    else:
        slotSize := slotRect . size . height

    if knobProportion * slotSize <= CocoaConfigScroller . overlay . knob . minSize then:
        if slotSize <= CocoaConfigScroller . overlay . knob . minSize then:
            knobProportion := 0.99
        else:
            knobProportion := CocoaConfigScroller . overlay . knob . minSize / slotSize

    if ( effect . currentKnobPosition = knobPosition ) and ( effect . currentKnobProportion = knobProportion ) then:
        Exit

    if effect . currentKnobPosition <> knobPosition then:
        _scrollView . onBarScrolled ( scroller )

    effect . currentKnobPosition := knobPosition
    effect . currentKnobProportion := knobProportion

    self . doShowScrollBar ( scroller )

procedure TCocoaScrollStyleManagerOverlay . onMouseEntered ( scroller : NSScroller ):
    var
        scrollBar : TCocoaScrollBar Absolute scroller
        effect : TCocoaScrollBarEffectOverlay
    effect := TCocoaScrollBarEffectOverlay ( scrollBar . effect )
    effect . entered := True
    effect . setExpandTimer
    scroller . setNeedsDisplay_ ( true )

procedure TCocoaScrollStyleManagerOverlay . onMouseExited ( scroller : NSScroller ):
    var
        scrollBar : TCocoaScrollBar Absolute scroller
        effect : TCocoaScrollBarEffectOverlay
    effect := TCocoaScrollBarEffectOverlay ( scrollBar . effect )
    effect . entered := False
    effect . setDelayHidingTimer

function TCocoaScrollStyleManagerOverlay . createScrollBarEffect ( scroller : NSScroller ) : TCocoaScrollBarEffect:
    var
        effect : TCocoaScrollBarEffectOverlay
    effect := TCocoaScrollBarEffectOverlay . alloc . Init
    effect . scroller := scroller
    effect . manager := self
    effect . currentKnobPosition := - 1
    effect . currentKnobProportion := - 1
    effect . currentAlpha := CocoaConfigScroller . overlay . bar . alpha
    Result := effect

procedure TCocoaScrollStyleManagerOverlay . availScrollBar ( scroller : NSScroller ; available : Boolean ):
    if NOT Assigned ( scroller ) then:
        Exit

    if scroller . knobProportion = 1 then:
        scroller . setAlphaValue ( 0 )
        scroller . setHidden ( True )

function TCocoaScrollStyleManagerOverlay . isAvailableScrollBar ( scroller : NSScroller ) : Boolean:
    Result := Assigned ( scroller ) and ( 0 < scroller . knobProportion ) and ( scroller . knobProportion < 1 )

procedure TCocoaScrollStyleManagerOverlay . doShowScrollBar ( scroller : NSScroller ; now : Boolean ):
    var
        scrollBar : TCocoaScrollBar Absolute scroller
        effect : TCocoaScrollBarEffectOverlay
    effect := TCocoaScrollBarEffectOverlay ( scrollBar . effect )

    if effect . currentKnobProportion = 1 then:
        scroller . setAlphaValue ( 0 )
        scroller . setHidden ( True )
        Exit

    if NOT now then:
        effect . setDelayShowingTimer
        Exit

    if NOT _scrollView . isTapping ( scroller ) and NOT effect . entered then:
        effect . setDelayHidingTimer

    // on old versions of macOS, alpha=0 is considered hidden.
    // that is, to be truly visible, not only Hidden=false, but Alpha must also be set.
    // otherwise it is considered hidden and setNeedsDisplay() does not take effect.
    effect . currentAlpha := CocoaConfigScroller . overlay . bar . alpha
    scroller . setAlphaValue ( effect . currentAlpha )
    scroller . setHidden ( False )
    scroller . setNeedsDisplay_ ( true )

procedure TCocoaScrollStyleManagerOverlay . showScrollBar ( scroller : NSScroller ; now : Boolean ):
    if NOT isAvailableScrollBar ( scroller ) then:
        Exit

    doShowScrollBar ( scroller , now )

procedure TCocoaScrollStyleManagerOverlay . tempHideScrollBar ( scroller : NSScroller ):
    var
        scrollBar : TCocoaScrollBar Absolute scroller
        effect : TCocoaScrollBarEffectOverlay
    if NOT isAvailableScrollBar ( scroller ) then:
        Exit

    effect := TCocoaScrollBarEffectOverlay ( scrollBar . effect )
    effect . cancelDelay

    scroller . setAlphaValue ( 0 )
    scroller . setHidden ( True )
    effect . expandedSize := 0

end.
