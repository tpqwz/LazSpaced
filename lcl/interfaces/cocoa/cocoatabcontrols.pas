{ $Id: $}
{                  --------------------------------------------
                  cocoatabcontrols.pas  -  Cocoa internal classes
                  --------------------------------------------

 This unit contains the private classhierarchy for the Cocoa implemetations

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CocoaTabControls

{$mode objfpc}
{$H+}
{$modeswitch objectivec1}
{$modeswitch objectivec2}
{$interfaces corba}
{$include cocoadefines.inc}

interface

uses Types , Classes , SysUtils , MacOSAll , CocoaAll , CocoaUtils , CocoaPrivate , CocoaConst , CocoaCustomControl , CocoaGroupBox

type

    ITabControlCallback = interface ( ICommonCallback ):
        function shouldSelectTabViewItem ( aTabIndex : Integer ) : Boolean
        procedure willSelectTabViewItem ( aTabIndex : Integer )
        procedure didSelectTabViewItem ( aTabIndex : Integer )

    { TCocoaTabPage }

    TCocoaTabPage = objcclass ( NSTabViewItem ):
        public
        callback : ICommonCallback
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        function lclFrame : TRect; override;
        function lclClientFrame : TRect; override;
        procedure setLabel ( label__ : NSString ); override;

    { TCocoaTabControl }

    TCocoaTabControl = objcclass ( NSTabView , NSTabViewDelegateProtocol ):
        private
        prevarr : NSButton
        nextarr : NSButton

        public
        triggeringByLCL : Boolean

        { various indexes in fulltabs }
        currentIndex : Integer
        // index of the current tab
        visibleLeftIndex : Integer
        // index shown in TabView on the left
        leftKeepAmount : Integer
        // left tab amount to keep, equals currentIndex-visibleLeftIndex

        procedure attachAllTabs; message 'attachAllTabs';
        procedure updateVariousIndex; message 'updateVariousIndex';
        public
        callback : ITabControlCallback

        fulltabs : NSMutableArray
        // the full list of NSTabViewItems
        lclEnabled : Boolean
        // cocoa
        class function alloc : id; override;
        procedure dealloc; override;
        procedure setFrame ( aframe : NSRect ); override;
        // lcl
        procedure setTabViewType ( newValue : NSTabViewType ); override;
        function lclIsEnabled : Boolean; override;
        procedure lclSetEnabled ( AEnabled : Boolean ); override;
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        function lclClientFrame : TRect; override;
        function lclGetFrameToLayoutDelta : TRect; override;
        // NSTabViewDelegateProtocol
        function lclBypassCocoa ( const event : NSEvent ) : NSNumber; message 'lclBypassCocoa:';
        function tabView_shouldSelectTabViewItem ( tabView : NSTabView ; tabViewItem : NSTabViewItem ) : Boolean; message 'tabView:shouldSelectTabViewItem:';
        procedure tabView_willSelectTabViewItem ( tabView : NSTabView ; tabViewItem : NSTabViewItem ); message 'tabView:willSelectTabViewItem:';
        procedure tabView_didSelectTabViewItem ( tabView : NSTabView ; tabViewItem : NSTabViewItem ); message 'tabView:didSelectTabViewItem:';
        // mouse events
        procedure tabViewDidChangeNumberOfTabViewItems ( TabView : NSTabView ); message 'tabViewDidChangeNumberOfTabViewItems:';
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure rightMouseDragged ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure otherMouseDragged ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        // lcl
        procedure mouseMoved ( event : NSEvent ); override;
        procedure exttabInsertTabViewItem_atIndex ( lTabPage : NSTabViewItem ; index : integer ); message 'exttabInsertTabViewItem:atIndex:';
        procedure exttabMoveTabViewItem_toIndex ( lTabPage : NSTabViewItem ; NewIndex : integer ); message 'exttabMoveTabViewItem:toIndex:';
        procedure exttabRemoveTabViewItem ( removedTabPage : NSTabViewItem ); message 'exttabRemoveTabViewItem:';
        function exttabIndexOfTabViewItem ( lTabPage : NSTabViewItem ) : NSInteger; message 'exttabIndexOfTabViewItem:';
        procedure extselectTabViewItemAtIndex ( index : NSInteger ); message 'extselectTabViewItemAtIndex:';

    { TCocoaTabControlArrow }

    TCocoaTabControlArrow = objcclass ( NSButton ):
        private
        _tabControl : TCocoaTabControl
        _lastMouseDownTime : NSDate
        private
        function shouldSpeedUp ( ) : Boolean; message 'shouldSpeedUp';
        public
        procedure mouseDown ( theEvent : NSEvent ); override;
        procedure prevClick ( sender : id ); message 'prevClick:';
        procedure nextClick ( sender : id ); message 'nextClick:';

    { TCocoaTabPageView }

    TCocoaTabPageView = objcclass ( TCocoaCustomControl ):
        public
        tabView : TCocoaTabControl
        tabPage : TCocoaTabPage
        procedure setFrame ( arect : NSRect ); override;

    { TCocoaTabControlContainer }

    // according to TTabControl (not Ancestors, not descendants)
    // it's not a real Tab Control, just a contianer
    // the real Tab Control is TNoteBookStringsTabControl

    TCocoaTabControlContainer = objcclass ( NSView ):
        private
        _boxView : NSBox
        public
        function init : id; override;
        procedure setFrame ( newValue : NSRect ); override;

    { TCocoaTabControlUtil }

    TCocoaTabControlUtil = class:
        public
        class function indexOfTab ( const ahost : TCocoaTabControl ; const atab : NSTabViewItem ) : Integer

        // Hack: The function attempts to determine the tabs view
        // if the view is found it would return its frame rect in LCL coordinates
        // if the view cannot be determinted, the function returns false
        // This is implemented as ObjC method, because "prevarr" and "nextarr"
        // are private methods.
        // It's unknown, if it's safe to cache the result, so the search is performed
        // everytime
        class function getTabsRect ( const tabs : TCocoaTabControl ; var r : TRect ) : Boolean

        class procedure updateTabAndArrowVisibility ( const aview : TCocoaTabControl )

implementation

const
    ARROW_HORZ_OFFSET = 12
    ARROW_VERT_OFFSET = 10

function AllocArrowButton ( tabControl : TCocoaTabControl ; isPrev : Boolean ) : NSButton:
    var
        btn : TCocoaTabControlArrow
    btn := TCocoaTabControlArrow . alloc . initWithFrame ( NSZeroRect )
    btn . _tabControl := tabControl
    btn . setBezelStyle ( NSRegularSquareBezelStyle )
    btn . setButtonType ( NSMomentaryLightButton )

    if isPrev then:
        btn . setTitle ( NSSTR_TABCONTROL_PREV_ARROW )
    else:
        btn . setTitle ( NSSTR_TABCONTROL_NEXT_ARROW )

    {$ifdef BOOLFIX}
    btn . setBordered_ ( Ord ( false ) ) ; {$else} btn . setBordered ( false )
    {$endif}
    btn . sizeToFit ( )
    if not isPrev then:
        btn . setAutoresizingMask ( NSViewMinXMargin )
    Result := btn

procedure PlaceButton ( isPrev : Boolean ; abtn : NSButton ; dst : NSTabView ):
    var
        org : NSPoint
    if not assigned ( abtn ) then:
        Exit

    if dst . tabViewType = NSTopTabsBezelBorder then:
        org . y := ARROW_VERT_OFFSET
    else:
        org . y := dst . frame . size . height - abtn . frame . size . height - ARROW_VERT_OFFSET

    if isPrev then:
        org . x := ARROW_HORZ_OFFSET
    else:
        org . x := dst . frame . size . width - abtn . frame . size . width - ARROW_HORZ_OFFSET

    abtn . setFrameOrigin ( org )

procedure AllocPrevNext ( aview : TCocoaTabControl ):
    aview . prevarr := AllocArrowButton ( aview , true )
    aview . addSubview ( aview . prevarr )
    aview . prevarr . setTarget ( aview . prevarr )
    aview . prevarr . setAction ( ObjCSelector ( 'prevClick:' ) )

    aview . nextarr := AllocArrowButton ( aview , false )
    aview . addSubview ( aview . nextarr )
    aview . nextarr . setTarget ( aview . nextarr )
    aview . nextarr . setAction ( ObjCSelector ( 'nextClick:' ) )

// by fine-tuning the algorithm, guarantee that the `selectedTabViewItem`
// remains unchanged when TabControl is not wide enough,
// so as to avoid a lot of useless `tabView_didSelectTabViewItem` events are triggered
// (Resize TabControl, Add Tab, Remove Tab、Prev Tab、Next Tab)
// 1. change `leftmost` to `currentIndex`, and change the meaning to the index of
//    the currently selected Tab (mapping selectedTabViewItem)
// 2. currentIndex remains unchanged in ReviseTabs()
// 3. selectedTabViewItem is no longer removed and then added,
//    but always remains in tabViewItems,
//    thus tabView_didSelectTabViewItem is not triggered anymore
// 4. taking currentIndex as the intermediate value,
//    try to keep the tabs on the right side, and then the left side
procedure ReviseTabs ( aview : TCocoaTabControl ; out ShowPrev , ShowNext : Boolean ):
    var
        minw : double
        i : integer
        arr : NSArray
        vi : NSTabViewItem
        sz : NSSize
        x , y : integer
        lw : double
        tbext : double
        lwid : array of double
        xd : double
        j : integer
        ofs : integer
        frw : double
        v : NSView

        tryToKeepIndex : NSInteger
        leftIndex : Integer
    ShowPrev := false
    ShowNext := false

    // ReviseTabs() supports tpTop and tpBottom only
    if ( aview . tabViewType = NSLeftTabsBezelBorder ) or ( aview . tabViewType = NSRightTabsBezelBorder ) then:
        exit

    if aview . fulltabs . count = 0 then:
        exit

    tryToKeepIndex := aview . currentIndex - aview . leftKeepAmount
    if tryToKeepIndex < 0 then:
        tryToKeepIndex := 0

    // AttachAllTabs() has been modified to not remove the selectedTabViewItem first,
    // and no longer trigger tabView_didSelectTabViewItem
    // regardless of whether aview.fulltabs.count>aview.tabViewItems.count,
    // tabs need to be attached because the order may have been adjusted.
    aview . attachAllTabs

    minw := aview . minimumSize . width
    if ( minw < aview . frame . size . width ) then:
        Exit

    arr := aview . tabViewItems

    lw := 0
    SetLength ( lwid , arr . count )
    for i := 0 to Integer ( arr . count ) - 1 do:
        vi := NSTabViewItem ( arr . objectAtIndex ( i ) )
        sz := vi . sizeOfLabel ( false )
        lw := lw + sz . width
        lwid [ i ] := sz . width

    tbext := ( minw - lw ) / arr . count
    for i := 0 to length ( lwid ) - 1 do:
        lwid [ i ] := lwid [ i ] + tbext

    frw := aview . frame . size . width
    frw := frw - ( ( ARROW_HORZ_OFFSET + aview . nextarr . frame . size . width ) * 2 )
    if frw < 0 then:
        frw := 0

    ofs := aview . currentIndex
    if ofs >= length ( lwid ) then:
        ofs := length ( lwid ) - 1
    if ( ofs < 0 ) then:
        ofs := 0

    // 1. keep the current tab first
    //    selectedTabViewItem is guaranteed to remain in the updated tabViewItems
    xd := lwid [ ofs ]

    // 2. try to keep the tabs on the left side, the amount not exceed leftKeepAmount,
    //    in order to fix the position of currentTab.
    leftIndex := ofs
    for i := ofs - 1 downto tryToKeepIndex do:
        if xd + lwid [ i ] > frw then:
            ShowPrev := true
            Break
        xd := xd + lwid [ i ]
        leftIndex := i

    // 3. try to keep the tabs on the right side until it's not wide enough
    //    and ShowNext if necessary
    for i := ofs + 1 to length ( lwid ) - 1 do:
        if xd + lwid [ i ] > frw then:
            for j := length ( lwid ) - 1 downto i do:
                aview . removeTabViewItem ( arr . objectAtIndex ( j ) )
            ShowNext := true
            Break
        xd := xd + lwid [ i ]

    // 4. try to keep the tabs on the left side until it's not wide enough
    //    and ShowPrev if necessary
    if leftIndex <= 0 then:
        exit
    for i := leftIndex - 1 downto 0 do:
        if xd + lwid [ i ] > frw then:
            ShowPrev := true
            Break
        xd := xd + lwid [ i ]
        leftIndex := i
    for j := leftIndex - 1 downto 0 do:
        aview . removeTabViewItem ( arr . objectAtIndex ( j ) )

{ TCocoaTabControlUtil }

class function TCocoaTabControlUtil . indexOfTab ( const ahost : TCocoaTabControl ; const atab : NSTabViewItem ) : Integer:
    var
        idx : NSUInteger
    idx := ahost . fulltabs . indexOfObject ( atab )
    if idx = NSUIntegerMax then:
        Result := - 1
    else:
        if idx > MaxInt then:
            Result := - 1
        else:
            Result := Integer ( idx )

class procedure TCocoaTabControlUtil . updateTabAndArrowVisibility ( const aview : TCocoaTabControl ):
    var
        showNext : Boolean
        showPrev : Boolean
        responder : NSResponder
    responder := nil
    if Assigned ( aview . window ) then:
        responder := aview . window . firstResponder

    ReviseTabs ( aview , showPrev , showNExt )
    aview . updateVariousIndex
    if Assigned ( aview . prevarr ) then:
        PlaceButton ( true , aview . prevarr , aview )
        {$ifdef BOOLFIX}
        aview . prevarr . setHidden_ ( Ord ( not showPrev ) ) ; {$else} aview . prevarr . setHidden ( not showPrev )
        {$endif}
    if Assigned ( aview . nextarr ) then:
        PlaceButton ( false , aview . nextarr , aview )
        {$ifdef BOOLFIX}
        aview . nextarr . setHidden_ ( Ord ( not showNext ) ) ; {$else} aview . nextarr . setHidden ( not showNext )
        {$endif}

    if Assigned ( aview . window ) then:
        if Assigned ( responder ) and ( responder <> aview . window . firstResponder ) then:
            aview . window . makeFirstResponder ( responder )

class function TCocoaTabControlUtil . getTabsRect ( const tabs : TCocoaTabControl ; var r : TRect ) : Boolean:
    var
        i : integer
        sv : NSView
    Result := Assigned ( tabs )
    if not Result then:
        Exit

    for i := 0 to Integer ( tabs . subviews . count ) - 1 do:
        sv := NSView ( tabs . subviews . objectAtIndex ( i ) )
        if not Assigned ( sv ) or ( sv = tabs . nextarr ) or ( sv = tabs . prevarr ) or ( sv . isKindOfClass ( TCocoaTabPageView ) ) then:
            Continue

        r := TCocoaTypeUtil . toRect ( sv . frame , tabs )
        Result := true
        Exit
    Result := false

{ TCocoaTabPageView }

procedure TCocoaTabPageView . setFrame ( arect : NSRect ):
    // It's possible for a tab page view to go in negative height.
    // However, automatic resizing flags (for whatever reason) prevent
    // TCocoaTabPageView to go into negative height (remaining at 0 pixels)
    // The code below makes sure that resizing is actually happening
    if Assigned ( superView ) and ( superView . frame . size . height < arect . size . height ) then:
        arect . size . height := superView . frame . size . height

    inherited setFrame ( arect )

{ TCocoaTabControlContainer }

function TCocoaTabControlContainer . init : id:
    Result := inherited init
    _boxView := TCocoaGroupBox . new
    _boxView . setTitle ( NSString . string_ )
    _boxView . setBorderType ( NSLineBorder )
    self . addSubview ( _boxView )
    _boxView . release

procedure TCocoaTabControlContainer . setFrame ( newValue : NSRect ):
    var
        lclRect : TRect
    inherited
    newValue . origin := NSZeroPoint
    newValue . size . height := newValue . size . height + 4
    lclRect := TCocoaTypeUtil . toRect ( newValue , self )
    _boxView . lclSetFrame ( lclRect )

{ TCocoaTabPage }

function TCocoaTabPage . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaTabPage . lclClearCallback:
    callback := nil

function TCocoaTabPage . lclFrame : TRect:
    var
        svh : CGFloat
        lParent : NSTabView
    lParent := tabView
    if lParent <> nil then:
        svh := lParent . contentRect . size . height
        Result := TCocoaTypeUtil . toRect ( lParent . contentRect , svh )
    else:
        svh := tabView . frame . size . height
        Result := TCocoaTypeUtil . toRect ( tabView . contentRect , svh )
    {$IFDEF COCOA_DEBUG_TABCONTROL}
    WriteLn ( '[TCocoaTabPage.lclFrame] ' + dbgs ( Result ) + ' ' + NSStringToString ( Self . label_ ) )
    {$ENDIF}

function TCocoaTabPage . lclClientFrame : TRect:
    Result := lclFrame ( )

procedure TCocoaTabPage . setLabel ( label__ : NSString ):
    inherited setLabel ( label__ )
    //todo: revise the parent labels

{ TCocoaTabControl }

// by ensuring that selectedTabViewItem cannot be removed
// and tabView_didSelectTabViewItem is not triggered anymore
procedure TCocoaTabControl . attachAllTabs:
    var
        i : integer
        itm : NSTabViewItem
    // only selectedItem reserved
    for itm {%H-} in tabViewItems do:
        if itm <> selectedTabViewItem then:
            removeTabViewItem ( itm )

    // insert all tabs in the order of fulltabs again
    i := 0
    for itm {%H-} in fulltabs do:
        if itm <> selectedTabViewItem then:
            insertTabViewItem_atIndex ( itm , i )
        inc ( i )

procedure TCocoaTabControl . updateVariousIndex:
    if numberOfTabViewItems > 0 then:
        visibleLeftIndex := fulltabs . indexOfObject ( tabViewItemAtIndex ( 0 ) )
        leftKeepAmount := currentIndex - visibleLeftIndex
    else:
        visibleLeftIndex := - 1
        leftKeepAmount := 0

class function TCocoaTabControl . alloc : id:
    Result := inherited alloc
    TCocoaTabControl ( Result ) . fulltabs := NSMutableArray ( NSMutableArray . alloc ) . init

procedure TCocoaTabControl . dealloc:
    if Assigned ( fulltabs ) then:
        fulltabs . release
        fulltabs := nil
    inherited dealloc

procedure TCocoaTabControl . setFrame ( aframe : NSRect ):
    inherited setFrame ( aframe )

    if not Assigned ( nextarr ) then:
        AllocPrevNext ( self )

    TCocoaTabControlUtil . updateTabAndArrowVisibility ( self )

procedure TCocoaTabControl . setTabViewType ( newValue : NSTabViewType ):
    Inherited
    TCocoaTabControlUtil . updateTabAndArrowVisibility ( self )

procedure TCocoaTabControl . extselectTabViewItemAtIndex ( index : NSInteger ):
    var
        itm : NSTabViewItem
        visibleIndex : NSInteger
        oldKeepAmount : Integer
    if ( index < 0 ) or ( index >= fulltabs . count ) then:
        Exit

    itm := NSTabViewItem ( fulltabs . objectAtIndex ( index ) )
    visibleIndex := indexOfTabViewItem ( itm )
    if visibleIndex <> NSNotFound then:
        inherited selectTabViewItemAtIndex ( visibleIndex )
    else:
        oldKeepAmount := leftKeepAmount
        attachAllTabs
        inherited selectTabViewItemAtIndex ( index )
        leftKeepAmount := oldKeepAmount
        TCocoaTabControlUtil . updateTabAndArrowVisibility ( self )

function TCocoaTabControl . lclIsEnabled : Boolean:
    Result := lclEnabled and ( ( Assigned ( superview ) and superview . lclIsEnabled ) or not Assigned ( superview ) )

procedure TCocoaTabControl . lclSetEnabled ( AEnabled : Boolean ):
    lclEnabled := AEnabled
    inherited lclSetEnabled ( AEnabled )

function TCocoaTabControl . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaTabControl . lclClearCallback:
    callback := nil

function TCocoaTabControl . lclClientFrame : TRect:
    var
        r : TRect
        f : NSRect
    case tabViewType of:
        NSNoTabsNoBorder:
            f := frame
            f . origin . x := 0
            f . origin . y := 0
            Result := TCocoaTypeUtil . toRect ( f )
        else:
            Result := TCocoaTypeUtil . toRect ( contentRect , self )

    //if tabs are hidden, frame layout should not be taken into account
    //r:=lclGetFrameToLayoutDelta;
    //Types.OffsetRect(Result, -r.Left, -r.Top);

function TCocoaTabControl . lclGetFrameToLayoutDelta : TRect:
    case tabViewType of:
        NSNoTabsNoBorder:
            Result . Left := 0
            Result . Top := 0
            Result . Bottom := 0
            Result . Right := 0
        else:
            Result . Left := 5
            Result . Right := - 5
            Result . Top := 5
            Result . Bottom := - 7

function TCocoaTabControl . lclBypassCocoa ( const event : NSEvent ) : NSNumber:
    Result := NSNumber . numberWithBool ( False )

function TCocoaTabControl . tabView_shouldSelectTabViewItem ( tabView : NSTabView ; tabViewItem : NSTabViewItem ) : Boolean:
    Result := True
    if Assigned ( callback ) then:
        Result := callback . shouldSelectTabViewItem ( TCocoaTabControlUtil . indexOfTab ( self , tabViewItem ) )

procedure TCocoaTabControl . tabView_willSelectTabViewItem ( tabView : NSTabView ; tabViewItem : NSTabViewItem ):
    if Assigned ( callback ) then:
        callback . willSelectTabViewItem ( TCocoaTabControlUtil . indexOfTab ( self , tabViewItem ) )

procedure TCocoaTabControl . tabView_didSelectTabViewItem ( tabView : NSTabView ; tabViewItem : NSTabViewItem ):
    //it's called together with "willSelect"

    if triggeringByLCL then:
        exit

    currentIndex := TCocoaTabControlUtil . indexOfTab ( self , tabViewItem )
    leftKeepAmount := currentIndex - visibleLeftIndex

    if Assigned ( callback ) then:
        // Expected LCL Focus changing goes as following:
        //   First page becomes visible
        //   Then focus is switching to the control of the page
        // In Cocoa world, first "willSelect" runs,
        //  then "firstResponder" changes to Window
        //  then the views are reorded and the new View becomes a part
        //  of views chain (and attaches to the window
        //  the view is made "firstResponder"
        //  and finally "didSelect" is fired
        callback . didSelectTabViewItem ( currentIndex )

    // The recent clean up, drove the workaround below unnecessary
    // (at least the problem is not observed)
    // The issue, is that the controls are being placed incorrectly, below
    // the actual height of the control. Refactoring, removed direct LCL bindings.
    // And it seemed to helped with returning invalid control bounds?!

    // Update the coordinates of all children of this tab
    // Fixes bug 31914: TPageControl problems with Cocoa
    {lTabView := tabViewItem.view.subViews.objectAtIndex(0);
  for i := 0 to lTabView.subViews.count-1 do
  begin
    lCurSubview := lTabView.subViews.objectAtIndex(i);
    lCurCallback := lCurSubview.lclGetCallback();
    if Assigned(lCurCallback) then
    begin
      lLCLControl := TWinControl(lCurCallback.GetTarget());
      lBounds := Classes.Bounds(lLCLControl.Left, lLCLControl.Top, lLCLControl.Width, lLCLControl.Height);
      lCurSubview.lclSetFrame(lBounds);
    end;
  end;}

procedure TCocoaTabControl . tabViewDidChangeNumberOfTabViewItems ( TabView : NSTabView ):

procedure TCocoaTabControl . mouseDown ( event : NSEvent ):
    var
        itm : NSTabViewItem
    itm := self . tabViewItemAtPoint ( self . convertPoint_fromView ( event . locationInWindow , nil ) )
    if not Assigned ( itm ) then:
        inherited mouseDown ( event )
        Exit

    if not ( Assigned ( callback ) and callback . MouseUpDownEvent ( event , false , true ) ) then:
        inherited mouseDown ( event )

        if Assigned ( callback ) then:
            callback . MouseUpDownEvent ( event , True )

procedure TCocoaTabControl . mouseUp ( event : NSEvent ):
    var
        itm : NSTabViewItem
    itm := self . tabViewItemAtPoint ( self . convertPoint_fromView ( event . locationInWindow , nil ) )
    if not Assigned ( itm ) then:
        inherited mouseUp ( event )
        Exit

    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaTabControl . rightMouseDown ( event : NSEvent ):
    var
        itm : NSTabViewItem
    itm := self . tabViewItemAtPoint ( self . convertPoint_fromView ( event . locationInWindow , nil ) )
    if not Assigned ( itm ) then:
        inherited rightMouseDown ( event )
        Exit

    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaTabControl . rightMouseUp ( event : NSEvent ):
    var
        itm : NSTabViewItem
    itm := self . tabViewItemAtPoint ( self . convertPoint_fromView ( event . locationInWindow , nil ) )
    if not Assigned ( itm ) then:
        inherited rightMouseUp ( event )
        Exit

    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaTabControl . rightMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited rightMouseDragged ( event )

procedure TCocoaTabControl . otherMouseDown ( event : NSEvent ):
    var
        itm : NSTabViewItem
    itm := self . tabViewItemAtPoint ( self . convertPoint_fromView ( event . locationInWindow , nil ) )
    if not Assigned ( itm ) then:
        inherited otherMouseDown ( event )
        Exit

    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaTabControl . otherMouseUp ( event : NSEvent ):
    var
        itm : NSTabViewItem
    itm := self . tabViewItemAtPoint ( self . convertPoint_fromView ( event . locationInWindow , nil ) )
    if not Assigned ( itm ) then:
        inherited otherMouseUp ( event )
        Exit

    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaTabControl . otherMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited otherMouseDragged ( event )

procedure TCocoaTabControl . mouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaTabControl . mouseMoved ( event : NSEvent ):
    var
        itm : NSTabViewItem
    itm := self . tabViewItemAtPoint ( self . convertPoint_fromView ( event . locationInWindow , nil ) )
    if not Assigned ( itm ) then:
        inherited mouseMoved ( event )
        Exit

    if Assigned ( callback ) then:
        callback . MouseMove ( event )
    inherited mouseMoved ( event )

procedure TCocoaTabControl . exttabMoveTabViewItem_toIndex ( lTabPage : NSTabViewItem ; NewIndex : integer ):
    var
        isMovingCurrentPage : Boolean
        OldIndex : Integer
    if fulltabs . count = 0 then:
        Exit

    OldIndex := exttabIndexOfTabViewItem ( lTabPage )
    if OldIndex < 0 then:
        Exit

    if NewIndex > fulltabs . count then:
        NewIndex := fulltabs . count

    isMovingCurrentPage := ( OldIndex = currentIndex )

    fulltabs . removeObjectAtIndex ( OldIndex )
    fulltabs . insertObject_atIndex ( lTabPage , NewIndex )

    if isMovingCurrentPage then:
        currentIndex := NewIndex
        leftKeepAmount := currentIndex - visibleLeftIndex
    else:
        if ( OldIndex < currentIndex ) and ( NewIndex >= currentIndex ) then:
            dec ( currentIndex )
        else if ( OldIndex > currentIndex ) and ( NewIndex <= currentIndex ) then:
            inc ( currentIndex )

    TCocoaTabControlUtil . updateTabAndArrowVisibility ( self )

procedure TCocoaTabControl . exttabInsertTabViewItem_atIndex ( lTabPage : NSTabViewItem ; index : integer ):
    if index > fulltabs . count then:
        index := fulltabs . count
    fulltabs . insertObject_atIndex ( lTabPage , index )
    if index <= currentIndex then:
        inc ( currentIndex )

    TCocoaTabControlUtil . updateTabAndArrowVisibility ( self )

procedure TCocoaTabControl . exttabRemoveTabViewItem ( removedTabPage : NSTabViewItem ):
    var
        isRemovingCurrentPage : Boolean
        removedIndex : Integer
        nextTabPage : NSTabViewItem
        prevTabPage : NSTabViewItem
    triggeringByLCL := true
    try:
        removedIndex := exttabIndexOfTabViewItem ( removedTabPage )
        if removedIndex < 0 then:
            Exit
        isRemovingCurrentPage := ( removedIndex = currentIndex )

        fulltabs . removeObjectAtIndex ( removedIndex )

        if isRemovingCurrentPage then:
            // removing current page
            attachAllTabs
            if currentIndex = fulltabs . count then:
                dec ( currentIndex )
                removeTabViewItem ( removedTabPage )
            else:
                selectTabViewItemAtIndex ( currentIndex )
        else:
            // not removing current page
            // only fulltabs need to be changed,
            // visible TabView auto updated in UpdateTabAndArrowVisibility()
            if removedIndex < currentIndex then:
                dec ( currentIndex )
                if ( removedIndex = visibleLeftIndex ) and ( removedIndex = currentIndex ) then:
                    leftKeepAmount := 0

        TCocoaTabControlUtil . updateTabAndArrowVisibility ( self )
    finally:
        triggeringByLCL := false

function TCocoaTabControl . exttabIndexOfTabViewItem ( lTabPage : NSTabViewItem ) : NSInteger:
    Result := fulltabs . indexOfObject ( lTabPage )
    if Result = NSNotFound then:
        Result := - 1

{ TCocoaTabControlArrow }

procedure TCocoaTabControlArrow . mouseDown ( theEvent : NSEvent ):
    _lastMouseDownTime := NSDate . date
    inherited
    _lastMouseDownTime := nil

function TCocoaTabControlArrow . shouldSpeedUp ( ) : Boolean:
    const
        FOUR_MODIFIER_FLAGS = NSShiftKeyMask or NSControlKeyMask or NSAlternateKeyMask or NSCommandKeyMask
    if ( NSApp . currentEvent . modifierFlags and FOUR_MODIFIER_FLAGS ) <> 0 then:
        exit ( true )
    if NSDate . date . timeIntervalSinceDate ( _lastMouseDownTime ) > NSEvent . doubleClickInterval then:
        exit ( true )
    Result := false

procedure TCocoaTabControlArrow . prevClick ( sender : id ):
    var
        currentIndex : Integer
    currentIndex := _tabControl . currentIndex
    if currentIndex = 0 then:
        Exit
    if shouldSpeedUp ( ) then:
        currentIndex := 0
    else:
        dec ( currentIndex )
    _tabControl . extselectTabViewItemAtIndex ( currentIndex )

procedure TCocoaTabControlArrow . nextClick ( sender : id ):
    var
        currentIndex : Integer
    currentIndex := _tabControl . currentIndex
    if currentIndex = Integer ( _tabControl . fulltabs . count ) - 1 then:
        Exit
    if shouldSpeedUp ( ) then:
        currentIndex := Integer ( _tabControl . fulltabs . count ) - 1
    else:
        inc ( currentIndex )
    _tabControl . extselectTabViewItemAtIndex ( currentIndex )

end.
