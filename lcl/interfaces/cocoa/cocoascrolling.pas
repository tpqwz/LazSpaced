unit CocoaScrolling

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$interfaces corba}
{$include cocoadefines.inc}

interface

uses Classes , SysUtils , Math , LCLType , Controls , StdCtrls , Forms , MacOSAll , CocoaAll , CocoaPrivate , CocoaCursor , CocoaConst , CocoaConfig , CocoaUtils

type

    { TCocoaScrollView }
    // TCocoaScrollView is based on NSScrollView with native Scroller.
    // it requires the document to have the full size it claims, so it is usually
    // suitable for components of limited size.
    // it corresponds to components such as ListBox, ListView, ScrollBox, Form.

    TCocoaScrollView = objcclass ( NSScrollView ):
        private
        _lastScrollX : Integer
        _lastScrollY : Integer
        public
        callback : ICommonCallback
        isCustomRange : Boolean
        scrollingLockCount : Integer

        // the corresponding LCL ScrollInfo,
        // which are needed when documentView.frame changes.
        lclHorzScrollInfo : TScrollInfo
        lclVertScrollInfo : TScrollInfo

        docrect : NSRect
        // have to remember old
        holdscroll : Integer
        // do not send scroll messages

        procedure dealloc; override;
        procedure setFrame ( aframe : NSRect ); override;
        function acceptsFirstResponder : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        function lclClientFrame : TRect; override;
        function lclContentView : NSView; override;
        procedure setDocumentView ( aView : NSView ); override;
        procedure scrollWheel ( theEvent : NSEvent ); override;
        procedure reflectScrolledClipView ( cView : NSClipView ); override;
        procedure ensureDocumentViewSizeChanged ( newSize : NSSize ; ensureWidth : Boolean ; ensureHeight : Boolean ); message 'ensureDocumentViewSizeChanged:newSize:ensureWidth:';
        procedure resetScrollData; message 'resetScrollData';
        procedure lclInvalidateRect ( const r : TRect ); override;
        procedure lclInvalidate; override;
        procedure fillScrollInfo ( barFlag : Integer ; var scrollInfo : TScrollInfo ); message 'fillScrollInfo:barFlag:';
        procedure applyScrollInfo ( barFlag : Integer ; const scrollInfo : TScrollInfo ); message 'applyScrollInfo:barFlag:';

    {
    TCocoaManualScrollView is based on NSView without native Scroller.
    it doesn't require the document to have the full size it claims, so it is
    usually suitable for components of unlimited size.
    it corresponds to components such as TreeView, Grid, SynEdit.

    the following implements modern macOS scrollbars for TCocoaManualScrollView.
    Legacy and Overlay style Scroller were implemented.

    in the architecture design, it is mainly decomposed into four structures:
    1. ScrollBar: the Scroll Info Modal, not related to a specific style
    2. ScrollView: the Container, not related to a specific style
    3. Manager: core component, called by ScrollBar and ScrollView.
                currently ther are two implementations: Legacy and Overlay style.
    4. Effect: animation effects, called by the Manager.
               currently there are Alpha and Overlay Style.

    it would be more appropriate to use Interface to define the interface of
    each component, but FreePascal's Interface is so weak that it can only be
    replaced by abstract classes here.
  }

    { TCocoaScrollBarEffect }
    // there are many animation effects, which are concentrated in TCocoaScrollBarEffect.
    // currently there are Alpha and Overlay (DelayHidding/Expand) implementations.

    TCocoaScrollBarEffect = objcclass ( NSObject ):
        protected
        procedure onDestroy; message 'onDestroy';

    { TCocoaScrollBarStyleManager }
    // manager for Scroller, with Legacy and Overlay style implementations

    // called by TCocoaScrollBar when the value changes.
    TCocoaScrollBarStyleManager = class:
        // draw the Knob, called by TCocoaScrollBar
        procedure onKnobValueUpdated ( scroller : NSScroller ; var knobPosition : Double ; var knobProportion : Double ); virtual; abstract;
        // draw the KnobSlot, called by TCocoaScrollBar
        procedure onDrawKnob ( scroller : NSScroller ); virtual; abstract;
        // called by TCocoaScrollBar after the mouse entered
        function onDrawKnobSlot ( scroller : NSScroller ; var slotRect : NSRect ) : Boolean; virtual; abstract;
        // called by TCocoaScrollBar after the mouse exited
        procedure onMouseEntered ( scroller : NSScroller ); virtual; abstract;
        // Create the corresponding Effect
        procedure onMouseExited ( scroller : NSScroller ); virtual; abstract;
        // Make isAvailableScrollBar return Ture(Available)/False(not Available) if necessary
        function createScrollBarEffect ( scroller : NSScroller ) : TCocoaScrollBarEffect; virtual; abstract;
        // Returns the Availability of the Scroller
        // with Legacy Style, Availability means 'Shown/not Hidden'
        // with Overlay Style, Availability means 'KnobProportion<1'
        procedure availScrollBar ( scroller : NSScroller ; available : Boolean ); virtual; abstract;
        // Show the Scroller if it can be made Available
        function isAvailableScrollBar ( scroller : NSScroller ) : Boolean; virtual; abstract;
        // Hide the Scroller but keep the Availability, only for Overlay Style
        procedure showScrollBar ( scroller : NSScroller ; now : Boolean = True ); virtual; abstract;
        procedure tempHideScrollBar ( scroller : NSScroller ); virtual; abstract;

    TCocoaManualScrollView = objcclass

    { TCocoaScrollStyleManager }
    // manager for ScrollView, with Legacy and Overlay style implementations.
    // TCocoaScrollStyleManager and TCocoaScrollBarStyleManager should be two
    // independent interfaces, but due to the limitations of FreePascal mentioned
    // earlier, only abstract classes can be used here, so they can only become
    // an inheritance relationship.
    // the existence of createForScrollBar() and createForScrollView()
    // is a compromise in this situation.

    TCocoaScrollStyleManager = class ( TCocoaScrollBarStyleManager ):
        protected
        _scrollView : TCocoaManualScrollView
        function isBarOccupyBound : Boolean; virtual; abstract;
        public
        // place the document, horizontal scroller, and vertical scroller
        // in the appropriate positions
        procedure updateLayout; virtual;
        public
        constructor createForScrollBar
        constructor createForScrollView ( const scrollView : TCocoaManualScrollView )

    { TCocoaScrollBar }

    TCocoaScrollBar = objcclass ( NSScroller ):
        private
        _scrollView : TCocoaManualScrollView
        _manager : TCocoaScrollBarStyleManager
        _effect : TCocoaScrollBarEffect
        _trackingArea : NSTrackingArea
        private
        procedure releaseManager; message 'releaseManager';
        public
        callback : ICommonCallback
        preventBlock : Boolean
        // minInt,maxInt are used to calculate position for lclPos and lclSetPos
        minInt : Integer
        maxInt : Integer
        pageInt : Integer
        suppressLCLMouse : Boolean
        largeInc : Integer
        smallInc : Integer

        procedure dealloc; override;
        function manager : TCocoaScrollBarStyleManager; message 'manager';
        function effect : TCocoaScrollBarEffect; message 'effect';
        // Note:
        // Do not override isCompatibleWithOverlayScrollers(), which will cause
        // the Scroller to enable NSView.Layer, leading to various problems.
        // class function isCompatibleWithOverlayScrollers: ObjCBOOL; override;
        procedure setManager ( newManager : TCocoaScrollBarStyleManager ); message 'setManager:';
        procedure resetCursorRects; override;
        procedure drawKnob; override;
        procedure drawKnobSlotInRect_highlight ( slotRect : NSRect ; flag : ObjCBOOL ); override;
        procedure setDoubleValue ( newValue : double ); override;
        procedure setKnobProportion ( newValue : CGFloat ); override;
        procedure updateTrackingAreas; override;
        procedure mouseEntered ( theEvent : NSEvent ); override;
        procedure mouseExited ( theEvent : NSEvent ); override;
        procedure actionScrolling ( sender : NSObject ); message 'actionScrolling:';
        function IsHorizontal : Boolean; message 'IsHorizontal';
        function acceptsFirstResponder : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        function lclPos : Integer; message 'lclPos';
        // mouse
        procedure lclSetPos ( aPos : integer ); message 'lclSetPos:';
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

    { TCocoaManualScrollView }

    TCocoaManualScrollView = objcclass ( NSView ):
        private
        _manager : TCocoaScrollStyleManager
        _tapping : Integer
        // two finger tapping, SB_VERT / SB_HORZ / SB_BOTH
        _documentView : NSView
        _horzScrollBar : TCocoaScrollBar
        _vertScrollBar : TCocoaScrollBar
        public
        callback : ICommonCallback
        function initWithFrame ( frameRect : NSRect ) : id; override;
        procedure dealloc; override;
        procedure setFrame ( newValue : NSRect ); override;
        procedure resetManager; message 'resetManager';
        procedure onScrollerStyleUpdated; message 'onScrollerStyleUpdated';
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        function lclContentView : NSView; override;
        function lclClientFrame : TRect; override;
        function lclIsMouseInAuxArea ( event : NSEvent ) : Boolean; override;
        procedure lclInvalidateRect ( const r : TRect ); override;
        procedure lclInvalidate; override;
        procedure setDocumentView ( AView : NSView ); message 'setDocumentView:';
        function documentView : NSView; message 'documentView';
        procedure delayShowScrollBars; message 'delayShowScrollBars';
        procedure showScrollBarsAndAutoHide ( tapping : Integer ); message 'showScrollBarsAndAutoHide:';
        function isTapping ( scroller : NSScroller ) : Boolean; message 'isTapping:';
        procedure onBarScrolled ( scroller : NSScroller ); message 'onBarScrolled:';
        procedure touchesBeganWithEvent ( event : NSEvent ); override;
        procedure touchesEndedWithEvent ( event : NSEvent ); override;
        procedure touchesCancelledWithEvent ( event : NSEvent ); override;
        procedure setHasVerticalScroller ( doshow : Boolean ); message 'setHasVerticalScroller:';
        procedure setHasHorizontalScroller ( doshow : Boolean ); message 'setHasHorizontalScroller:';
        function hasVerticalScroller : Boolean; message 'hasVerticalScroller';
        function hasHorizontalScroller : Boolean; message 'hasHorizontalScroller';
        function horizontalScroller : NSScroller; message 'horizontalScroller';
        function verticalScroller : NSScroller; message 'verticalScroller';
        function allocHorizontalScroller ( avisible : Boolean ) : TCocoaScrollBar; message 'allocHorizontalScroller:';
        // mouse
        function allocVerticalScroller ( avisible : Boolean ) : TCocoaScrollBar; message 'allocVerticalScroller:';
        function acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean; override;

    { TCocoaManualScrollHost }

    TCocoaManualScrollHost = objcclass ( TCocoaScrollView ):
        function lclContentView : NSView; override;
        function lclClientFrame : TRect; override;
        procedure scrollWheel ( theEvent : NSEvent ); override;
        procedure setFrame ( newValue : NSRect ); override;
        procedure setScrollerStyle ( newValue : NSScrollerStyle ); override;

    { TCocoaScrollingUtil }

    TCocoaScrollingUtil = class:
        public
        class function createScroller ( const parent : TCocoaManualScrollView ; const dst : NSRect ) : TCocoaScrollBar

        class function isMouseEventInScrollBar ( const host : TCocoaManualScrollView ; const event : NSEvent ) : Boolean

        class procedure setBorderStyle ( const sv : NSScrollView ; const astyle : TBorderStyle )
        class procedure setScrollStyle ( const AScroll : TCocoaScrollView ; const AStyles : TScrollStyle )

type
    TCocoaScrollStyleManagerCreator = function ( const sv : NSView ; const style : NSScrollerStyle ) : TCocoaScrollStyleManager

var
    CocoaScrollStyleManagerCreator : TCocoaScrollStyleManagerCreator

implementation

{ TCocoaScrollView }

function TCocoaScrollView . lclClientFrame : TRect:
    Result := TCocoaTypeUtil . toRect ( contentView . frame , frame . size . height )

function TCocoaScrollView . lclContentView : NSView:
    Result := documentView

procedure TCocoaScrollView . setDocumentView ( aView : NSView ):
    inherited setDocumentView ( aView )
    resetScrollData

// ensure documentView Size be changed
// setHasXxxScroller() only takes effect after documentView Size is changed
procedure TCocoaScrollView . ensureDocumentViewSizeChanged ( newSize : NSSize ; ensureWidth : Boolean ; ensureHeight : Boolean ):
    var
        oldSize : NSSize
        tempSize : NSSize
    oldSize := self . documentView . frame . size
    tempSize := newSize
    if ensureWidth and ( oldSize . width = tempSize . width ) then:
        tempSize . width := tempSize . width + 1
    if ensureHeight and ( oldSize . height = tempSize . height ) then:
        tempSize . height := tempSize . height + 1
    if ensureWidth or ensureHeight then:
        self . documentView . setFrameSize ( tempSize )
    self . documentView . setFrameSize ( newSize )

procedure TCocoaScrollView . resetScrollData:
    docrect := documentVisibleRect
    lclHorzScrollInfo . fMask := 0
    lclVertScrollInfo . fMask := 0

procedure TCocoaScrollView . scrollWheel ( theEvent : NSEvent ):
    Inc ( self . scrollingLockCount )
    if self . hasHorizontalScroller or self . hasVerticalScroller then:
        inherited scrollWheel ( theEvent )
        callback . scrollWheel ( theEvent )
    else if Assigned ( self . enclosingScrollView ) then:
        self . enclosingScrollView . scrollWheel ( theEvent )
    else:
        inherited scrollWheel ( theEvent )
    Dec ( self . scrollingLockCount )

procedure TCocoaScrollView . reflectScrolledClipView ( cView : NSClipView ):
    var
        currentX : Integer
        currentY : Integer
        control : TWinControl
    inherited reflectScrolledClipView ( cView )

    if NOT isCustomRange then:
        Exit

    currentX := Round ( cView . bounds . origin . x )
    if not self . documentView . isFlipped then:
        currentY := Round ( self . documentView . frame . size . height - cView . bounds . origin . y - self . contentSize . height )
    else:
        currentY := Round ( cView . bounds . origin . y )

    control := TWinControl ( self . lclGetTarget )
    if Assigned ( control ) and ( self . scrollingLockCount = 0 ) and Assigned ( callback ) and control . HandleAllocated then:
        if _lastScrollX <> currentX then:
            callback . scroll ( False , currentX , NSScrollerKnob )
        if _lastScrollY <> currentY then:
            callback . scroll ( True , currentY , NSScrollerKnob )

    _lastScrollX := currentX
    _lastScrollY := currentY

procedure TCocoaScrollView . lclInvalidateRect ( const r : TRect ):
    documentView . lclInvalidateRect ( r )

procedure TCocoaScrollView . lclInvalidate:
    documentView . lclInvalidate

procedure TCocoaScrollView . fillScrollInfo ( barFlag : Integer ; var scrollInfo : TScrollInfo ):
    var
        docSize : NSSize

    procedure fillScrollerScrollInfo ( maxValue : CGFloat ; pageValue : CGFloat ; scroller : NSScroller ):
        scrollInfo . cbSize := sizeof ( scrollInfo )
        scrollInfo . fMask := SIF_ALL
        scrollInfo . nPos := round ( scroller . doubleValue * ( maxValue - pageValue ) )
        scrollInfo . nTrackPos := ScrollInfo . nPos
        scrollInfo . nMin := 0
        scrollInfo . nMax := round ( maxValue )
        scrollInfo . nPage := round ( scroller . knobProportion * maxValue )

    if not Assigned ( self . documentView ) then:
        FillChar ( scrollInfo , sizeof ( scrollInfo ) , 0 )
        scrollInfo . cbSize := sizeof ( scrollInfo )
        Exit

    docSize := self . documentView . frame . size
    if barFlag = SB_Vert then:
        fillScrollerScrollInfo ( docSize . height , self . contentSize . height , self . verticalScroller )
    else:
        fillScrollerScrollInfo ( docSize . width , self . contentSize . width , self . horizontalScroller )

procedure TCocoaScrollView . applyScrollInfo ( barFlag : Integer ; const scrollInfo : TScrollInfo ):
    var
        newOrigin : NSPoint
    if not Assigned ( self . documentView ) then:
        Exit

    newOrigin := self . contentView . bounds . origin
    if BarFlag = SB_Vert then:
        self . lclVertScrollInfo := scrollInfo
        _lastScrollY := scrollInfo . nPos
        if not self . documentView . isFlipped then:
            newOrigin . y := self . documentView . frame . size . height - scrollInfo . nPos - self . contentSize . height
        else:
            newOrigin . y := scrollInfo . nPos
    else:
        self . lclHorzScrollInfo := scrollInfo
        _lastScrollX := scrollInfo . nPos
        newOrigin . x := scrollInfo . nPos
    self . contentView . setBoundsOrigin ( newOrigin )

procedure TCocoaScrollView . dealloc:
    NSNotificationCenter . defaultCenter . removeObserver ( self )
    inherited dealloc

procedure TCocoaScrollView . setFrame ( aframe : NSRect ):
    var
        newDocSize : NSSize
        lclControl : TScrollingWinControl
        lclBar : TControlScrollBar
    inherited setFrame ( aframe )

    if NOT isCustomRange then:
        Exit

    if lclGetTarget is TScrollingWinControl then:
        lclControl := TScrollingWinControl ( lclGetTarget )
        newDocSize := contentSize

        lclBar := lclControl . HorzScrollBar
        if lclBar . Visible and ( lclBar . Range <> 0 ) and ( lclBar . Range > lclBar . Page ) then:
            if lclBar . Range > newDocSize . Width then:
                newDocSize . Width := lclBar . Range

        lclBar := lclControl . VertScrollBar
        if lclBar . Visible and ( lclBar . Range <> 0 ) and ( lclBar . Range > lclBar . Page ) then:
            if lclBar . Range > newDocSize . Height then:
                newDocSize . Height := lclBar . Range

        documentView . setFrameSize ( newDocSize )

    if lclHorzScrollInfo . fMask <> 0 then:
        applyScrollInfo ( SB_Horz , lclHorzScrollInfo )

    if lclVertScrollInfo . fMask <> 0 then:
        applyScrollInfo ( SB_Vert , lclVertScrollInfo )

function TCocoaScrollView . acceptsFirstResponder : LCLObjCBoolean:
    Result := false

function TCocoaScrollView . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaScrollView . lclClearCallback:
    callback := nil
    if Assigned ( self . documentView ) then:
        self . documentView . lclClearCallback

{ TCocoaScrollStyleManager }

procedure TCocoaScrollStyleManager . updateLayout:
    var
        doc : NSView
        docFrame : NSRect
        horzScroller : NSScroller
        vertScroller : NSScroller
        horzScrollerFrame : NSRect
        vertScrollerFrame : NSRect
        horzScrollerHeight : CGFLoat
        vertScrollerWidth : CGFLoat
    doc := _scrollView . documentView
    if NOT Assigned ( doc ) then:
        Exit

    docFrame := _scrollView . frame
    docFrame . origin := NSZeroPoint
    horzScrollerFrame := docFrame
    vertScrollerFrame := docFrame

    horzScroller := _scrollView . _horzScrollBar
    vertScroller := _scrollView . _vertScrollBar

    if Assigned ( horzScroller ) then:
        if NOT isBarOccupyBound or isAvailableScrollBar ( horzScroller ) then:
            horzScrollerHeight := NSScroller . scrollerWidthForControlSize_scrollerStyle ( horzScroller . controlSize , horzScroller . scrollerStyle )
            horzScrollerFrame . size . height := horzScrollerHeight

            if isBarOccupyBound then:
                docFrame . size . height := docFrame . size . height - horzScrollerHeight
                if docFrame . size . height < 0 then:
                    docFrame . size . height := 0
                docFrame . origin . y := horzScrollerHeight

    if Assigned ( vertScroller ) then:
        if NOT isBarOccupyBound or isAvailableScrollBar ( vertScroller ) then:
            vertScrollerWidth := NSScroller . scrollerWidthForControlSize_scrollerStyle ( vertScroller . controlSize , vertScroller . scrollerStyle )
            vertScrollerFrame . size . width := vertScrollerWidth

            if isBarOccupyBound then:
                docFrame . size . width := docFrame . size . width - vertScrollerWidth
                if docFrame . size . width < 0 then:
                    docFrame . size . width := 0

    horzScrollerFrame . size . width := docFrame . size . width
    vertScrollerFrame . size . height := docFrame . size . height
    if isBarOccupyBound then:
        vertScrollerFrame . origin . x := docFrame . size . width
    else:
        vertScrollerFrame . origin . x := docFrame . size . width - vertScrollerFrame . size . width
    vertScrollerFrame . origin . y := docFrame . origin . y

    if Assigned ( horzScroller ) then:
        if horzScrollerFrame . size . width <= horzScrollerFrame . size . height then:
            horzScrollerFrame . size . width := horzScrollerFrame . size . height + 1
        horzScroller . setFrame ( horzScrollerFrame )

    if Assigned ( vertScroller ) then:
        if vertScrollerFrame . size . height <= vertScrollerFrame . size . width then:
            vertScrollerFrame . size . height := vertScrollerFrame . size . width + 1
        vertScroller . setFrame ( vertScrollerFrame )

    if not NSEqualRects ( doc . frame , docFrame ) then:
        doc . setFrame ( docFrame )
        {$ifdef BOOLFIX}
        doc . setNeedsDisplay__ ( Ord ( true ) ) ; {$else} doc . setNeedsDisplay_ ( true )
        {$endif}

constructor TCocoaScrollStyleManager . createForScrollBar:

constructor TCocoaScrollStyleManager . createForScrollView ( const scrollView : TCocoaManualScrollView ):
    _scrollView := scrollView

{ TCocoaScrollBar }

function SysPrefScrollClick : Integer:
    // 0 - adjust by page, 1 - jump to the position
    Result := Integer ( NSUserDefaults . standardUserDefaults . integerForKey ( NSSTR ( 'AppleScrollerPagingBehavior' ) ) )

function isPagePart ( prt : NSScrollerPart ) : Boolean; inline:
    Result := ( prt = NSScrollerDecrementPage ) or ( prt = NSScrollerIncrementPage )

function AdjustScrollerPage ( sc : TCocoaScrollBar ; prt : NSScrollerPart ) : Boolean:
    var
        adj : integer
        sz : Integer
        dlt : double
        v : double
    Result := false
    case prt of:
        NSScrollerDecrementPage:
            adj := - sc . largeInc
            if adj = 0 then:
                adj := - sc . pageInt
        NSScrollerIncrementPage:
            adj := sc . largeInc
            if adj = 0 then:
                adj := sc . pageInt
        NSScrollerDecrementLine:
            adj := - sc . smallInc
            if adj = 0 then:
                adj := - 1
        NSScrollerIncrementLine:
            adj := sc . smallInc
            if adj = 0 then:
                adj := 1
        else:
            adj := 0
    if adj = 0 then:
        Exit

    sz := sc . maxInt - sc . minInt - sc . pageInt
    if sz = 0 then:
        Exit
    // do nothing!

    dlt := adj / sz

    v := sc . doubleValue
    v := v + dlt
    if v < 0 then:
        v := 0
    else if v > 1 then:
        v := 1

    // todo: call scroll event?
    sc . setDoubleValue ( v )

    {$ifdef BOOLFIX}
    sc . setNeedsDisplay__ ( Ord ( true ) ) ; {$else} sc . setNeedsDisplay_ ( true )
    {$endif}

procedure HandleMouseDown ( sc : TCocoaScrollBar ; locInWin : NSPoint ; prt : NSScrollerPart ):
    var
        adj : Integer
        sz : Integer
        pt : NSPoint
        ps : double
        newPos : Integer
    adj := SysPrefScrollClick
    if adj = 0 then:
        // single page jump
        AdjustScrollerPage ( sc , prt )
    else:
        // direct jump
        pt := sc . convertPoint_fromView ( locInWin , nil )
        if sc . IsHorizontal then:
            if sc . frame . size . width = 0 then:
                Exit
            // do nothing
            ps := pt . x / sc . frame . size . width
        else:
            if sc . frame . size . height = 0 then:
                Exit
            // do nothing
            ps := pt . y / sc . frame . size . height
        sz := ( sc . maxInt - sc . minInt - sc . pageInt )
        newPos := Round ( sc . minInt + sz * ps )
        sc . lclSetPos ( NewPos )

procedure TCocoaScrollBar . releaseManager:
    if NOT Assigned ( _manager ) then:
        Exit

    if NOT Assigned ( _scrollView ) then:
        FreeAndNil ( _manager )

    if Assigned ( _effect ) then:
        _effect . onDestroy
        _effect . release
        _effect := nil

procedure TCocoaScrollBar . dealloc:
    releaseManager
    inherited dealloc

function TCocoaScrollBar . manager : TCocoaScrollBarStyleManager:
    Result := _manager

function TCocoaScrollBar . effect : TCocoaScrollBarEffect:
    Result := _effect

procedure TCocoaScrollBar . setManager ( newManager : TCocoaScrollBarStyleManager ):
    releaseManager
    _scrollView := nil
    _manager := newManager
    if Assigned ( _manager ) then:
        if _manager is TCocoaScrollStyleManager then:
            _scrollView := TCocoaScrollStyleManager ( _manager ) . _scrollView
        _effect := _manager . createScrollBarEffect ( self )

procedure TCocoaScrollBar . resetCursorRects:
    inherited resetCursorRects
    TCocoaCursorUtil . setCursorByCurrentPos

procedure TCocoaScrollBar . drawKnob:
    _manager . onDrawKnob ( self )

procedure TCocoaScrollBar . drawKnobSlotInRect_highlight ( slotRect : NSRect ; flag : ObjCBOOL ):
    var
        drawSlot : Boolean
    drawSlot := _manager . onDrawKnobSlot ( self , slotRect )
    if drawSlot then:
        Inherited

procedure TCocoaScrollBar . setDoubleValue ( newValue : double ):
    var
        proportion : CGFloat
    if newValue < 0 then:
        newValue := 0
    if newValue > 1 then:
        newValue := 1
    proportion := self . knobProportion
    _manager . onKnobValueUpdated ( self , newValue , proportion )
    inherited

procedure TCocoaScrollBar . setKnobProportion ( newValue : CGFloat ):
    var
        position : CGFloat
    if newValue < 0 then:
        newValue := 0
    if newValue > 1 then:
        newValue := 1
    position := self . doubleValue
    _manager . onKnobValueUpdated ( self , position , newValue )
    inherited

procedure TCocoaScrollBar . updateTrackingAreas:
    var
        i : NSTrackingArea
    const
        options : NSTrackingAreaOptions = NSTrackingMouseEnteredAndExited or NSTrackingActiveAlways
    if Assigned ( _trackingArea ) then:
        removeTrackingArea ( _trackingArea )
        _trackingArea := nil

    _trackingArea := NSTrackingArea . alloc . initWithRect_options_owner_userInfo ( self . bounds , options , self , nil )
    self . addTrackingArea ( _trackingArea )
    _trackingArea . release

procedure TCocoaScrollBar . mouseEntered ( theEvent : NSEvent ):
    _manager . onMouseEntered ( self )

procedure TCocoaScrollBar . mouseExited ( theEvent : NSEvent ):
    _manager . onMouseExited ( self )

procedure TCocoaScrollBar . actionScrolling ( sender : NSObject ):
    var
        event : NSEvent
        prt : NSScrollerPart
        locInWin : NSPoint
    event := NSApplication . sharedApplication . currentEvent
    if not Assigned ( event ) then:
        Exit

    if not Assigned ( event . window ) then:
        locInWin := event . mouseLocation
        if Assigned ( window ) then:
            locInWin := window . convertScreenToBase ( locInWin )
    else:
        locInWin := event . locationInWindow

    prt := testPart ( locInWin )
    if isPagePart ( prt ) then:
        HandleMouseDown ( self , locInWin , prt )

    if Assigned ( callback ) then:
        callback . scroll ( not IsHorizontal ( ) , lclPos , prt )

function TCocoaScrollBar . IsHorizontal : Boolean:
    Result := frame . size . width > frame . size . height

function TCocoaScrollBar . lclPos : Integer:
    Result := round ( doubleValue * ( maxint - minInt - pageInt ) ) + minInt

procedure TCocoaScrollBar . lclSetPos ( aPos : integer ):
    var
        d : integer
    d := maxInt - minInt - pageInt
    if d <= 0 then:
        setDoubleValue ( 0 )
    else:
        if aPos < minInt then:
            aPos := minInt
        else if aPos > maxInt then:
            aPos := maxInt
        setDoubleValue ( ( aPos - minInt ) / d )

function TCocoaScrollBar . acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean:
    Result := true

procedure TCocoaScrollBar . mouseDown ( event : NSEvent ):
    if suppressLCLMouse then:
        inherited mouseDown ( event )
    else if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event , false , preventBlock ) then:
        inherited mouseDown ( event )

        if Assigned ( callback ) then:
            callback . MouseUpDownEvent ( event , true , preventBlock )

procedure TCocoaScrollBar . mouseUp ( event : NSEvent ):
    if suppressLCLMouse then:
        inherited mouseDown ( event )
    else if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event , false , preventBlock ) then:
        inherited mouseUp ( event )

procedure TCocoaScrollBar . rightMouseDown ( event : NSEvent ):
    if suppressLCLMouse then:
        inherited rightMouseDown ( event )
    else if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaScrollBar . rightMouseUp ( event : NSEvent ):
    if suppressLCLMouse then:
        inherited rightMouseUp ( event )
    else if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaScrollBar . rightMouseDragged ( event : NSEvent ):
    if suppressLCLMouse then:
        inherited rightMouseDragged ( event )
    else if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDragged ( event )

procedure TCocoaScrollBar . otherMouseDown ( event : NSEvent ):
    if suppressLCLMouse then:
        inherited otherMouseDown ( event )
    else if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaScrollBar . otherMouseUp ( event : NSEvent ):
    if suppressLCLMouse then:
        inherited otherMouseUp ( event )
    else if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaScrollBar . otherMouseDragged ( event : NSEvent ):
    if suppressLCLMouse then:
        inherited otherMouseDragged ( event )
    else if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited otherMouseDragged ( event )

procedure TCocoaScrollBar . mouseDragged ( event : NSEvent ):
    if suppressLCLMouse then:
        inherited mouseDragged ( event )
    else if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaScrollBar . mouseMoved ( event : NSEvent ):
    if suppressLCLMouse then:
        inherited mouseMoved ( event )
    else if ( not Assigned ( callback ) or not callback . MouseMove ( event ) ) then:
        inherited mouseMoved ( event )

procedure TCocoaScrollBar . scrollWheel ( event : NSEvent ):
    if Assigned ( callback ) then:
        callback . scrollWheel ( event )
    else:
        Inherited

function TCocoaScrollBar . acceptsFirstResponder : LCLObjCBoolean:
    Result := True

function TCocoaScrollBar . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaScrollBar . lclClearCallback:
    callback := nil

{ TCocoaScrollBarEffect }

procedure TCocoaScrollBarEffect . onDestroy:

{ TCocoaManualScrollView }

function TCocoaManualScrollView . initWithFrame ( frameRect : NSRect ) : id:
    Result := inherited
    _tapping := - 1
    resetManager

procedure TCocoaManualScrollView . dealloc:
    if Assigned ( _horzScrollBar ) then:
        _horzScrollBar . removeFromSuperview
        _horzScrollBar . setManager ( nil )
        _horzScrollBar . release
    if Assigned ( _vertScrollBar ) then:
        _vertScrollBar . removeFromSuperview
        _vertScrollBar . setManager ( nil )
        _vertScrollBar . release
    FreeAndNil ( _manager )

procedure TCocoaManualScrollView . setFrame ( newValue : NSRect ):
    inherited setFrame ( newValue )
    _manager . updateLayout

procedure TCocoaManualScrollView . resetManager:
    var
        oldManager : TCocoaScrollStyleManager
        style : NSScrollerStyle
    oldManager := _manager

    style := CocoaConfigScroller . preferredStyle
    if style < 0 then:
        style := NSScroller . preferredScrollerStyle

    _manager := CocoaScrollStyleManagerCreator ( self , style )

    if Assigned ( _horzScrollBar ) then:
        _horzScrollBar . setManager ( _manager )
    if Assigned ( _vertScrollBar ) then:
        _vertScrollBar . setManager ( _manager )

    oldManager . Free

procedure TCocoaManualScrollView . onScrollerStyleUpdated:
    var
        horzAvailable : Boolean
        vertAvailabl : Boolean
    horzAvailable := _manager . isAvailableScrollBar ( _horzScrollBar )
    vertAvailabl := _manager . isAvailableScrollBar ( _vertScrollBar )

    self . resetManager

    _manager . availScrollBar ( _horzScrollBar , horzAvailable )
    _manager . availScrollBar ( _vertScrollBar , vertAvailabl )

    if self . lclGetTarget is TWinControl then:
        TWinControl ( self . lclGetTarget ) . AdjustSize

    _manager . updateLayout

    _manager . showScrollBar ( _horzScrollBar )
    _manager . showScrollBar ( _vertScrollBar )

function TCocoaManualScrollView . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaManualScrollView . lclClearCallback:
    callback := nil
    if Assigned ( self . documentView ) then:
        self . documentView . lclClearCallback

function TCocoaManualScrollView . lclContentView : NSView:
    Result := _documentView

function TCocoaManualScrollView . lclClientFrame : TRect:
    if Assigned ( _documentView ) then:
        Result := _documentView . lclClientFrame
    else:
        Result := inherited lclClientFrame

function TCocoaManualScrollView . lclIsMouseInAuxArea ( event : NSEvent ) : Boolean:
    Result := TCocoaScrollingUtil . isMouseEventInScrollBar ( Self , event )

procedure TCocoaManualScrollView . lclInvalidateRect ( const r : TRect ):
    documentView . lclInvalidateRect ( r )

procedure TCocoaManualScrollView . lclInvalidate:
    documentView . lclInvalidate

procedure TCocoaManualScrollView . setDocumentView ( AView : NSView ):
    var
        f : NSrect
    if _documentView = AView then:
        Exit
    if Assigned ( _documentView ) then:
        _documentView . removeFromSuperview

    _documentView := AView
    if Assigned ( _documentView ) then:
        addSubview ( _documentView )
        f := _documentView . frame
        f . origin . x := 0
        f . origin . y := 0
        _documentView . setFrame ( f )
        _documentView . setAutoresizingMask ( NSViewWidthSizable or NSViewHeightSizable )

function TCocoaManualScrollView . documentView : NSView:
    Result := _documentView

function TCocoaManualScrollView . isTapping ( scroller : NSScroller ) : Boolean:
    if _tapping < 0 then:
        Exit ( False )
    if _tapping = SB_BOTH then:
        Exit ( True )
    if ( _tapping = SB_HORZ ) and ( scroller = _horzScrollBar ) then:
        Exit ( True )
    if ( _tapping = SB_VERT ) and ( scroller = _vertScrollBar ) then:
        Exit ( True )
    Result := False

procedure TCocoaManualScrollView . onBarScrolled ( scroller : NSScroller ):
    if _tapping < 0 then:
        Exit

    if scroller = _vertScrollBar then:
        _tapping := SB_VERT
        _manager . tempHideScrollBar ( _horzScrollBar )
    else if scroller = _horzScrollBar then:
        _tapping := SB_HORZ
        _manager . tempHideScrollBar ( _vertScrollBar )

procedure TCocoaManualScrollView . delayShowScrollBars ( ):
    _manager . showScrollBar ( _horzScrollBar , False )
    _manager . showScrollBar ( _vertScrollBar , False )

procedure TCocoaManualScrollView . showScrollBarsAndAutoHide ( tapping : Integer ):
    if ( tapping = SB_HORZ ) or ( tapping = SB_BOTH ) then:
        _manager . showScrollBar ( _horzScrollBar )
    if ( tapping = SB_VERT ) or ( tapping = SB_BOTH ) then:
        _manager . showScrollBar ( _vertScrollBar )

procedure TCocoaManualScrollView . touchesBeganWithEvent ( event : NSEvent ):
    var
        touches : NSSet
        show : Boolean = False
    inherited

    touches := event . touchesMatchingPhase_inView ( NSTouchPhaseTouching , self )
    if touches . count = 2 then:
        show := True
        _tapping := SB_BOTH
    else:
        if _tapping >= 0 then:
            show := True
        _tapping := - 1

    if show then:
        delayShowScrollBars

procedure TCocoaManualScrollView . touchesEndedWithEvent ( event : NSEvent ):
    var
        touches : NSSet
        lastTapping : Integer
        show : Boolean = False
    inherited

    touches := event . touchesMatchingPhase_inView ( NSTouchPhaseTouching , self )
    if ( touches . count = 0 ) and ( _tapping = SB_BOTH ) then:
        _tapping := - 1
        show := True
    else if ( touches . count = 2 ) and ( _tapping <> SB_BOTH ) then:
        _tapping := SB_BOTH
        show := True
    else if ( touches . count <> 2 ) and ( _tapping >= 0 ) then:
        lastTapping := _tapping
        _tapping := - 1
        showScrollBarsAndAutoHide ( lastTapping )
    else:
        _tapping := - 1

    if show then:
        delayShowScrollBars

procedure TCocoaManualScrollView . touchesCancelledWithEvent ( event : NSEvent ):
    var
        lastTapping : Integer
    inherited
    lastTapping := _tapping
    _tapping := - 1
    showScrollBarsAndAutoHide ( lastTapping )

procedure TCocoaManualScrollView . setHasVerticalScroller ( doshow : Boolean ):
    var
        available : Boolean
    available := _manager . isAvailableScrollBar ( _vertScrollBar )
    if NOT Assigned ( _vertScrollBar ) and doshow then:
        _vertScrollBar := self . allocVerticalScroller ( True )
    _manager . availScrollBar ( _vertScrollBar , doshow )
    if available <> _manager . isAvailableScrollBar ( _vertScrollBar ) then:
        _manager . updateLayout

procedure TCocoaManualScrollView . setHasHorizontalScroller ( doshow : Boolean ):
    var
        available : Boolean
    available := _manager . isAvailableScrollBar ( _horzScrollBar )
    if NOT Assigned ( _horzScrollBar ) and doshow then:
        _horzScrollBar := self . allocHorizontalScroller ( True )
    _manager . availScrollBar ( _horzScrollBar , doshow )
    if available <> _manager . isAvailableScrollBar ( _horzScrollBar ) then:
        _manager . updateLayout

function TCocoaManualScrollView . hasVerticalScroller : Boolean:
    Result := _manager . isAvailableScrollBar ( _vertScrollBar )

function TCocoaManualScrollView . hasHorizontalScroller : Boolean:
    Result := _manager . isAvailableScrollBar ( _horzScrollBar )

function TCocoaManualScrollView . horizontalScroller : NSScroller:
    Result := _horzScrollBar

function TCocoaManualScrollView . verticalScroller : NSScroller:
    Result := _vertScrollBar

function TCocoaManualScrollView . allocHorizontalScroller ( avisible : Boolean ) : TCocoaScrollBar:
    var
        r : NSRect
        f : NSRect
        w : CGFloat
    if Assigned ( _horzScrollBar ) then:
        Result := _horzScrollBar
    else:
        f := frame
        w := NSScroller . scrollerWidthForControlSize_scrollerStyle ( _horzScrollBar . controlSize , _horzScrollBar . preferredScrollerStyle )
        r := NSMakeRect ( 0 , 0 , Max ( f . size . width , w + 1 ) , w )
        // width<height to create a horizontal scroller
        _horzScrollBar := TCocoaScrollingUtil . createScroller ( self , r )
        _horzScrollBar . setAutoresizingMask ( NSViewWidthSizable )
        Result := _horzScrollBar
        _manager . updateLayout

function TCocoaManualScrollView . allocVerticalScroller ( avisible : Boolean ) : TCocoaScrollBar:
    var
        r : NSRect
        f : NSRect
        w : CGFloat
    if Assigned ( _vertScrollBar ) then:
        Result := _vertScrollBar
    else:
        f := frame
        w := NSScroller . scrollerWidthForControlSize_scrollerStyle ( _vertScrollBar . controlSize , _vertScrollBar . preferredScrollerStyle )
        r := NSMakeRect ( 0 , 0 , w , Max ( f . size . height , w + 1 ) )
        // height<width to create a vertical scroller
        _vertScrollBar := TCocoaScrollingUtil . createScroller ( self , r )
        if self . isFlipped then:
            _vertScrollBar . setAutoresizingMask ( NSViewHeightSizable or NSViewMaxXMargin )
        else:
            _vertScrollBar . setAutoresizingMask ( NSViewHeightSizable or NSViewMinXMargin )
        Result := _vertScrollBar
        _manager . updateLayout

function TCocoaManualScrollView . acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean:
    Result := true

{ TCocoaManualScrollHost }

function TCocoaManualScrollHost . lclContentView : NSView:
    if Assigned ( documentView ) then:
        Result := documentView . lclContentView
    else:
        Result := inherited lclContentView

function TCocoaManualScrollHost . lclClientFrame : TRect:
    if Assigned ( documentView ) then:
        Result := documentView . lclClientFrame
    else:
        Result := inherited lclClientFrame

procedure TCocoaManualScrollHost . scrollWheel ( theEvent : NSEvent ):
    var
        nr : NSResponder
    nr := nextResponder
    // do not call inherited scrollWheel, it suppresses the scroll event
    if Assigned ( nr ) then:
        nr . scrollWheel ( theEvent )
    else:
        inherited scrollWheel ( theEvent )

procedure TCocoaManualScrollHost . setFrame ( newValue : NSRect ):
    var
        sc : NSView
        scFrame : NSRect
    inherited setFrame ( newValue )
    sc := self . documentView
    scFrame . origin := NSZeroPoint
    scFrame . size := self . contentSize
    sc . setFrame ( scFrame )

procedure TCocoaManualScrollHost . setScrollerStyle ( newValue : NSScrollerStyle ):
    inherited setScrollerStyle ( newValue )
    if Assigned ( self . lclGetTarget ) and Assigned ( self . documentView ) then:
        TCocoaManualScrollView ( self . documentView ) . onScrollerStyleUpdated

{ TCocoaScrollingUtil }

class procedure TCocoaScrollingUtil . setBorderStyle ( const sv : NSScrollView ; const astyle : TBorderStyle ):
    const
        // bsNone
        // bsSingle     (NSLineBorder is too thick)
        NSBorderStyle : array [ TBorderStyle ] of NSBorderType = ( NSNoBorder , NSBezelBorder )
    if not Assigned ( sv ) then:
        Exit
    sv . setBorderType ( NSBorderStyle [ astyle ] )

class procedure TCocoaScrollingUtil . setScrollStyle ( const AScroll : TCocoaScrollView ; const AStyles : TScrollStyle ):
    AScroll . setHasVerticalScroller ( VERT_SCROLLER_VISIBLE [ AStyles ] )
    AScroll . setHasHorizontalScroller ( HORZ_SCROLLER_VISIBLE [ AStyles ] )
    AScroll . setAutohidesScrollers ( SCROLLER_AUTO_HIDE_STYLE [ AStyles ] )

class function TCocoaScrollingUtil . createScroller ( const parent : TCocoaManualScrollView ; const dst : NSRect ) : TCocoaScrollBar:
    var
        scrollBar : TCocoaScrollBar Absolute Result
    scrollBar := TCocoaScrollBar ( TCocoaScrollBar . alloc ) . initWithFrame ( dst )
    scrollBar . setManager ( parent . _manager )
    parent . addSubview ( scrollBar )
    scrollBar . preventBlock := true
    //Suppress scrollers notifications.
    scrollBar . callback := parent . callback
    scrollBar . suppressLCLMouse := true
    scrollBar . setTarget ( scrollBar )
    scrollBar . setAction ( objcselector ( 'actionScrolling:' ) )

class function TCocoaScrollingUtil . isMouseEventInScrollBar ( const host : TCocoaManualScrollView ; const event : NSEvent ) : Boolean:
    var
        pt : NSPoint
    Result := false
    if Assigned ( host . _horzScrollBar ) and ( not host . _horzScrollBar . isHidden ) then:
        pt := host . _horzScrollBar . convertPoint_fromView ( event . locationInWindow , nil )
        if NSPointInRect ( pt , host . _horzScrollBar . bounds ) then:
            Result := true
            Exit

    if Assigned ( host . _vertScrollBar ) and ( not host . _vertScrollBar . isHidden ) then:
        pt := host . _vertScrollBar . convertPoint_fromView ( event . locationInWindow , nil )
        if NSPointInRect ( pt , host . _vertScrollBar . bounds ) then:
            Result := true
            Exit

end.
