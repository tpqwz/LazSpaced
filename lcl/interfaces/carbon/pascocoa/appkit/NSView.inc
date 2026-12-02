{%mainunit appkit.pas}
(*
	NSView.h
	Application Kit
	Copyright (c) 1994-2005, Apple Computer, Inc.
	All rights reserved.
*)

{$ifdef HEADER}
{$ifndef NSVIEW_PAS_H}
{$define NSVIEW_PAS_H}

{$include NSResponder.inc}
{$include AppKitDefines.inc}
{$include NSGraphics.inc}

const
    NSViewNotSizable = 0
    NSViewMinXMargin = 1
    NSViewWidthSizable = 2
    NSViewMaxXMargin = 4
    NSViewMinYMargin = 8
    NSViewHeightSizable = 16
    NSViewMaxYMargin = 32

type
    NSBorderType = ( NSNoBorder = 0 , NSLineBorder = 1 , NSBezelBorder = 2 , NSGrooveBorder = 3 )

type
    __VFlags = packed record:
        _bitflags1 : LongWord
        _bitflags2 : LongWord
    _VFlags = __VFlags

type
    NSTrackingRectTag = Integer

type
    NSToolTipTag = Integer

    //APPKIT_EXTERN NSString *NSViewFrameDidChangeNotification;
    //APPKIT_EXTERN NSString *NSViewFocusDidChangeNotification;
    //APPKIT_EXTERN NSString *NSViewBoundsDidChangeNotification;
    //APPKIT_EXTERN NSString *NSViewGlobalFrameDidChangeNotification;
    {$endif}
    {$endif}

    {$ifdef FORWARD}
    NSView = class

    {$endif}

    {$ifdef CLASSES}
    {$ifndef NSVIEW_PAS_C}
    {$define NSVIEW_PAS_C}

    TProcNSViewcompare0 = function ( _param1 : lobjc . id ; _param2 : lobjc . id ; _param3 : Pointer ) : Integer
    cdecl

    {$include NSResponder.inc}
    {$include AppKitDefines.inc}
    {$include NSGraphics.inc}

    { NSView }

    NSView = class ( NSResponder ):
        public
        // All instance variables are private
        class function getClass : lobjc . id; override;
        constructor initWithFrame ( _frameRect : NSRect )
        function window : lobjc . id
        {NSWindow}
        function superview : lobjc . id
        {NSView}
        function subviews : CFArrayRef
        {NSView}
        function isDescendantOf ( _aView : lobjc . id ) : LongBool
        {NSView}
        function ancestorSharedWithView ( _aView : lobjc . id ) : lobjc . id
        {NSView}
        function opaqueAncestor : lobjc . id
        {NSView}
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
        procedure setHidden ( _flag : LongBool )
        function isHidden : LongBool
        function isHiddenOrHasHiddenAncestor : LongBool
        procedure getRectsBeingDrawn_count ( _rects : NSRect ; _count : Integer )
        function needsToDrawRect ( _aRect : NSRect ) : LongBool
        function wantsDefaultClipping : LongBool
        {.$endif}
        {NSView}
        procedure addSubview ( _aView : lobjc . id )
        {NSView}
        {NSView}
        procedure addSubview_positioned_relativeTo ( _aView : lobjc . id ; _place : NSWindowOrderingMode ; _otherView : lobjc . id )
        procedure sortSubviewsUsingFunction_context ( _compare : TProcNSViewcompare0 ; _context : Pointer )
        {NSWindow}
        procedure viewWillMoveToWindow ( _newWindow : lobjc . id )
        procedure viewDidMoveToWindow
        {NSView}
        procedure viewWillMoveToSuperview ( _newSuperview : lobjc . id )
        procedure viewDidMoveToSuperview
        {NSView}
        procedure didAddSubview ( _subview : lobjc . id )
        {NSView}
        procedure willRemoveSubview ( _subview : lobjc . id )
        procedure removeFromSuperview
        {NSView}
        {NSView}
        procedure replaceSubview_with ( _oldView : lobjc . id ; _newView : lobjc . id )
        procedure removeFromSuperviewWithoutNeedingDisplay
        procedure setPostsFrameChangedNotifications ( _flag : LongBool )
        function postsFrameChangedNotifications : LongBool
        procedure resizeSubviewsWithOldSize ( _oldSize : NSSize )
        procedure resizeWithOldSuperviewSize ( _oldSize : NSSize )
        procedure setAutoresizesSubviews ( _flag : LongBool )
        function autoresizesSubviews : LongBool
        procedure setAutoresizingMask ( _mask : LongWord )
        function autoresizingMask : LongWord
        procedure setFrameOrigin ( _newOrigin : NSPoint )
        procedure setFrameSize ( _newSize : NSSize )
        procedure setFrame ( _frameRect : NSRect )
        function frame : NSRect
        procedure setFrameRotation ( _angle : Single )
        function frameRotation : Single
        procedure setBoundsOrigin ( _newOrigin : NSPoint )
        procedure setBoundsSize ( _newSize : NSSize )
        procedure setBoundsRotation ( _angle : Single )
        function boundsRotation : Single
        procedure translateOriginToPoint ( _translation : NSPoint )
        procedure scaleUnitSquareToSize ( _newUnitSize : NSSize )
        procedure rotateByAngle ( _angle : Single )
        procedure setBounds ( _aRect : NSRect )
        function bounds : NSRect
        function isFlipped : LongBool
        function isRotatedFromBase : LongBool
        function isRotatedOrScaledFromBase : LongBool
        function isOpaque : LongBool
        {NSView}
        function convertPoint_fromView ( _aPoint : NSPoint ; _aView : lobjc . id ) : NSPoint
        {NSView}
        function convertPoint_toView ( _aPoint : NSPoint ; _aView : lobjc . id ) : NSPoint
        {NSView}
        function convertSize_fromView ( _aSize : NSSize ; _aView : lobjc . id ) : NSSize
        {NSView}
        function convertSize_toView ( _aSize : NSSize ; _aView : lobjc . id ) : NSSize
        {NSView}
        function convertRect_fromView ( _aRect : NSRect ; _aView : lobjc . id ) : NSRect
        {NSView}
        function convertRect_toView ( _aRect : NSRect ; _aView : lobjc . id ) : NSRect
        function centerScanRect ( _aRect : NSRect ) : NSRect
        function canDraw : LongBool
        procedure setNeedsDisplay ( _flag : LongBool )
        procedure setNeedsDisplayInRect ( _invalidRect : NSRect )
        function needsDisplay : LongBool
        procedure lockFocus
        procedure unlockFocus
        function lockFocusIfCanDraw : LongBool
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
        {NSGraphicsContext}
        function lockFocusIfCanDrawInContext ( _context : lobjc . id ) : LongBool
        {.$endif}
        constructor focusView
        function visibleRect : NSRect
        procedure display
        procedure displayIfNeeded
        procedure displayIfNeededIgnoringOpacity
        procedure displayRect ( _rect : NSRect )
        procedure displayIfNeededInRect ( _rect : NSRect )
        procedure displayRectIgnoringOpacity ( _rect : NSRect )
        procedure displayIfNeededInRectIgnoringOpacity ( _rect : NSRect )
        procedure drawRect ( _rect : NSRect )
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
        {NSGraphicsContext}
        procedure displayRectIgnoringOpacity_inContext ( _aRect : NSRect ; _context : lobjc . id )
        function bitmapImageRepForCachingDisplayInRect ( _rect : NSRect ) : lobjc . id
        {NSBitmapImageRep}
        {NSBitmapImageRep}
        procedure cacheDisplayInRect_toBitmapImageRep ( _rect : NSRect ; _bitmapImageRep : lobjc . id )
        {.$endif}
        function gState : Integer
        procedure allocateGState
        procedure releaseGState
        procedure setUpGState
        procedure renewGState
        procedure scrollPoint ( _aPoint : NSPoint )
        function scrollRectToVisible ( _aRect : NSRect ) : LongBool
        {NSEvent}
        function autoscroll ( _theEvent : lobjc . id ) : LongBool
        function adjustScroll ( _newVisible : NSRect ) : NSRect
        procedure scrollRect_by ( _aRect : NSRect ; _delta : NSSize )
        function hitTest ( _aPoint : NSPoint ) : lobjc . id
        {NSView}
        function mouse_inRect ( _aPoint : NSPoint ; _aRect : NSRect ) : LongBool
        function viewWithTag ( _aTag : Integer ) : lobjc . id
        function tag : Integer
        {NSEvent}
        function performKeyEquivalent ( _theEvent : lobjc . id ) : LongBool
        {NSEvent}
        function acceptsFirstMouse ( _theEvent : lobjc . id ) : LongBool
        {NSEvent}
        function shouldDelayWindowOrderingForEvent ( _theEvent : lobjc . id ) : LongBool
        function needsPanelToBecomeKey : LongBool
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
        function mouseDownCanMoveWindow : LongBool
        {.$endif}
        {NSCursor}
        procedure addCursorRect_cursor ( _aRect : NSRect ; _anObj : lobjc . id )
        {NSCursor}
        procedure removeCursorRect_cursor ( _aRect : NSRect ; _anObj : lobjc . id )
        procedure discardCursorRects
        procedure resetCursorRects
        function addTrackingRect_owner_userData_assumeInside ( _aRect : NSRect ; _anObject : lobjc . id ; _data : Pointer ; _flag : LongBool ) : NSTrackingRectTag
        procedure removeTrackingRect ( _tag : NSTrackingRectTag )
        function shouldDrawColor : LongBool
        procedure setPostsBoundsChangedNotifications ( _flag : LongBool )
        function postsBoundsChangedNotifications : LongBool
        function enclosingScrollView : lobjc . id
        {NSScrollView}
        {NSEvent}
        function menuForEvent ( _event : lobjc . id ) : lobjc . id
        {NSMenu}
        class function defaultMenu : lobjc . id
        {NSMenu}
        procedure setToolTip ( __string : CFStringRef )
        function toolTip : CFStringRef
        function addToolTipRect_owner_userData ( _aRect : NSRect ; _anObject : lobjc . id ; _data : Pointer ) : NSToolTipTag
        procedure removeToolTip ( _tag : NSToolTipTag )
        procedure removeAllToolTips
        //  Live resize support
        //  a view receives viewWillStartLiveResize before the frame is first changed for a
        // live resize
        procedure viewWillStartLiveResize
        //  a view receives viewWillEndLiveResize after the frame is last changed for a live
        // resize
        procedure viewDidEndLiveResize
        //  inLiveResize can be called from drawRect: to decide between cheap and full drawing
        function inLiveResize : LongBool
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
        //  A view that returns YES for -preservesContentDuringLiveResize is responsible for
        // invalidating its own dirty rects during live resize
        function preservesContentDuringLiveResize : LongBool
        //  -rectPreservedDuringLiveResize indicates the rect the view previously occupied,
        // in the current coordinate system of the view
        function rectPreservedDuringLiveResize : NSRect
        //  On return from -getRectsExposedDuringLiveResize, exposedRects indicates the parts
        // of the view that are newly exposed (at most 4 rects).  *count indicates how many
        // rects are in the exposedRects list
        procedure getRectsExposedDuringLiveResize
        {.$endif}
        function performMnemonic ( _theString : CFStringRef ) : LongBool
        {NSView}
        procedure setNextKeyView ( _next : lobjc . id )
        function nextKeyView : lobjc . id
        {NSView}
        function previousKeyView : lobjc . id
        {NSView}
        function nextValidKeyView : lobjc . id
        {NSView}
        function previousValidKeyView : lobjc . id
        {NSView}
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
        function canBecomeKeyView : LongBool
        {.$endif}
        procedure setKeyboardFocusRingNeedsDisplayInRect ( _rect : NSRect )
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
        procedure setFocusRingType ( _focusRingType : NSFocusRingType )
        function focusRingType : NSFocusRingType
        class function defaultFocusRingType : NSFocusRingType
        {.$endif}
        //  EPS/PDF generation
        {NSPasteboard}
        procedure writeEPSInsideRect_toPasteboard ( _rect : NSRect ; _pasteboard : lobjc . id )
        function dataWithEPSInsideRect ( _rect : NSRect ) : CFDataRef
        {NSPasteboard}
        procedure writePDFInsideRect_toPasteboard ( _rect : NSRect ; _pasteboard : lobjc . id )
        function dataWithPDFInsideRect ( _rect : NSRect ) : CFDataRef
        //  Printing action method (Note fax: is obsolete)
        procedure print ( _sender : lobjc . id )
        //  Pagination
        function knowsPageRange ( _range : NSRangePointer ) : LongBool
        function heightAdjustLimit : Single
        function widthAdjustLimit : Single
        procedure adjustPageWidthNew_left_right_limit ( _newRight : Single ; _oldLeft : Single ; _oldRight : Single ; _rightLimit : Single )
        procedure adjustPageHeightNew_top_bottom_limit ( _newBottom : Single ; _oldTop : Single ; _oldBottom : Single ; _bottomLimit : Single )
        function rectForPage ( _page : Integer ) : NSRect
        function locationOfPrintRect ( _aRect : NSRect ) : NSPoint
        procedure drawPageBorderWithSize ( _borderSize : NSSize )
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
        function pageHeader : lobjc . id
        {NSAttributedString}
        function pageFooter : lobjc . id
        {NSAttributedString}
        {.$endif}
        // ** This method is obsolete.  It will never be invoked from within AppKit, and NSView's
        // implementation of it does nothing. **
        procedure drawSheetBorderWithSize ( _borderSize : NSSize )
        //  Printing
        //  Returns print job title. Default implementation first tries its window's NSDocument
        // (displayName), then window's title
        function printJobTitle : CFStringRef
        procedure beginDocument
        procedure endDocument
        procedure beginPageInRect_atPlacement ( _aRect : NSRect ; _location : NSPoint )
        procedure endPage
        {NSImage}
        {NSEvent}
        {NSPasteboard}
        procedure dragImage_at_offset_event_pasteboard_source_slideBack ( _anImage : lobjc . id ; _viewLocation : NSPoint ; _initialOffset : NSSize ; _event : lobjc . id ; _pboard : lobjc . id ; _sourceObj : lobjc . id ; _slideFlag : LongBool )
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
        function registeredDraggedTypes : CFArrayRef
        {.$endif}
        procedure registerForDraggedTypes ( _newTypes : CFArrayRef )
        procedure unregisterDraggedTypes
        {NSEvent}
        function dragFile_fromRect_slideBack_event ( _filename : CFStringRef ; _rect : NSRect ; _aFlag : LongBool ; _event : lobjc . id ) : LongBool
        {.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
        {NSEvent}
        function dragPromisedFilesOfTypes_fromRect_source_slideBack_event ( _typeArray : CFArrayRef ; _rect : NSRect ; _sourceObject : lobjc . id ; _aFlag : LongBool ; _event : lobjc . id ) : LongBool
        {.$endif}

    {$endif}
    {$endif}

    {$ifdef IMPLEMENTATION}
const
    StrNSView_NSView = 'NSView'
    StrNSView_initWithFrame = 'initWithFrame:'
    StrNSView_window = 'window'
    StrNSView_superview = 'superview'
    StrNSView_subviews = 'subviews'
    StrNSView_isDescendantOf = 'isDescendantOf:'
    StrNSView_ancestorSharedWithView = 'ancestorSharedWithView:'
    StrNSView_opaqueAncestor = 'opaqueAncestor'
    StrNSView_setHidden = 'setHidden:'
    StrNSView_isHidden = 'isHidden'
    StrNSView_isHiddenOrHasHiddenAncestor = 'isHiddenOrHasHiddenAncestor'
    StrNSView_getRectsBeingDrawn_count = 'getRectsBeingDrawn:count:'
    StrNSView_needsToDrawRect = 'needsToDrawRect:'
    StrNSView_wantsDefaultClipping = 'wantsDefaultClipping'
    StrNSView_addSubview = 'addSubview:'
    StrNSView_addSubview_positioned_relativeTo = 'addSubview:positioned:relativeTo:'
    StrNSView_sortSubviewsUsingFunction_context = 'sortSubviewsUsingFunction:context:'
    StrNSView_viewWillMoveToWindow = 'viewWillMoveToWindow:'
    StrNSView_viewDidMoveToWindow = 'viewDidMoveToWindow'
    StrNSView_viewWillMoveToSuperview = 'viewWillMoveToSuperview:'
    StrNSView_viewDidMoveToSuperview = 'viewDidMoveToSuperview'
    StrNSView_didAddSubview = 'didAddSubview:'
    StrNSView_willRemoveSubview = 'willRemoveSubview:'
    StrNSView_removeFromSuperview = 'removeFromSuperview'
    StrNSView_replaceSubview_with = 'replaceSubview:with:'
    StrNSView_removeFromSuperviewWithoutNeedingDisplay = 'removeFromSuperviewWithoutNeedingDisplay'
    StrNSView_setPostsFrameChangedNotifications = 'setPostsFrameChangedNotifications:'
    StrNSView_postsFrameChangedNotifications = 'postsFrameChangedNotifications'
    StrNSView_resizeSubviewsWithOldSize = 'resizeSubviewsWithOldSize:'
    StrNSView_resizeWithOldSuperviewSize = 'resizeWithOldSuperviewSize:'
    StrNSView_setAutoresizesSubviews = 'setAutoresizesSubviews:'
    StrNSView_autoresizesSubviews = 'autoresizesSubviews'
    StrNSView_setAutoresizingMask = 'setAutoresizingMask:'
    StrNSView_autoresizingMask = 'autoresizingMask'
    StrNSView_setFrameOrigin = 'setFrameOrigin:'
    StrNSView_setFrameSize = 'setFrameSize:'
    StrNSView_setFrame = 'setFrame:'
    StrNSView_frame = 'frame'
    StrNSView_setFrameRotation = 'setFrameRotation:'
    StrNSView_frameRotation = 'frameRotation'
    StrNSView_setBoundsOrigin = 'setBoundsOrigin:'
    StrNSView_setBoundsSize = 'setBoundsSize:'
    StrNSView_setBoundsRotation = 'setBoundsRotation:'
    StrNSView_boundsRotation = 'boundsRotation'
    StrNSView_translateOriginToPoint = 'translateOriginToPoint:'
    StrNSView_scaleUnitSquareToSize = 'scaleUnitSquareToSize:'
    StrNSView_rotateByAngle = 'rotateByAngle:'
    StrNSView_setBounds = 'setBounds:'
    StrNSView_bounds = 'bounds'
    StrNSView_isFlipped = 'isFlipped'
    StrNSView_isRotatedFromBase = 'isRotatedFromBase'
    StrNSView_isRotatedOrScaledFromBase = 'isRotatedOrScaledFromBase'
    StrNSView_isOpaque = 'isOpaque'
    StrNSView_convertPoint_fromView = 'convertPoint:fromView:'
    StrNSView_convertPoint_toView = 'convertPoint:toView:'
    StrNSView_convertSize_fromView = 'convertSize:fromView:'
    StrNSView_convertSize_toView = 'convertSize:toView:'
    StrNSView_convertRect_fromView = 'convertRect:fromView:'
    StrNSView_convertRect_toView = 'convertRect:toView:'
    StrNSView_centerScanRect = 'centerScanRect:'
    StrNSView_canDraw = 'canDraw'
    StrNSView_setNeedsDisplay = 'setNeedsDisplay:'
    StrNSView_setNeedsDisplayInRect = 'setNeedsDisplayInRect:'
    StrNSView_needsDisplay = 'needsDisplay'
    StrNSView_lockFocus = 'lockFocus'
    StrNSView_unlockFocus = 'unlockFocus'
    StrNSView_lockFocusIfCanDraw = 'lockFocusIfCanDraw'
    StrNSView_lockFocusIfCanDrawInContext = 'lockFocusIfCanDrawInContext:'
    StrNSView_focusView = 'focusView'
    StrNSView_visibleRect = 'visibleRect'
    StrNSView_display = 'display'
    StrNSView_displayIfNeeded = 'displayIfNeeded'
    StrNSView_displayIfNeededIgnoringOpacity = 'displayIfNeededIgnoringOpacity'
    StrNSView_displayRect = 'displayRect:'
    StrNSView_displayIfNeededInRect = 'displayIfNeededInRect:'
    StrNSView_displayRectIgnoringOpacity = 'displayRectIgnoringOpacity:'
    StrNSView_displayIfNeededInRectIgnoringOpacity = 'displayIfNeededInRectIgnoringOpacity:'
    StrNSView_drawRect = 'drawRect:'
    StrNSView_displayRectIgnoringOpacity_inContext = 'displayRectIgnoringOpacity:inContext:'
    StrNSView_bitmapImageRepForCachingDisplayInRect = 'bitmapImageRepForCachingDisplayInRect:'
    StrNSView_cacheDisplayInRect_toBitmapImageRep = 'cacheDisplayInRect:toBitmapImageRep:'
    StrNSView_gState = 'gState'
    StrNSView_allocateGState = 'allocateGState'
    StrNSView_releaseGState = 'releaseGState'
    StrNSView_setUpGState = 'setUpGState'
    StrNSView_renewGState = 'renewGState'
    StrNSView_scrollPoint = 'scrollPoint:'
    StrNSView_scrollRectToVisible = 'scrollRectToVisible:'
    StrNSView_autoscroll = 'autoscroll:'
    StrNSView_adjustScroll = 'adjustScroll:'
    StrNSView_scrollRect_by = 'scrollRect:by:'
    StrNSView_hitTest = 'hitTest:'
    StrNSView_mouse_inRect = 'mouse:inRect:'
    StrNSView_viewWithTag = 'viewWithTag:'
    StrNSView_tag = 'tag'
    StrNSView_performKeyEquivalent = 'performKeyEquivalent:'
    StrNSView_acceptsFirstMouse = 'acceptsFirstMouse:'
    StrNSView_shouldDelayWindowOrderingForEvent = 'shouldDelayWindowOrderingForEvent:'
    StrNSView_needsPanelToBecomeKey = 'needsPanelToBecomeKey'
    StrNSView_mouseDownCanMoveWindow = 'mouseDownCanMoveWindow'
    StrNSView_addCursorRect_cursor = 'addCursorRect:cursor:'
    StrNSView_removeCursorRect_cursor = 'removeCursorRect:cursor:'
    StrNSView_discardCursorRects = 'discardCursorRects'
    StrNSView_resetCursorRects = 'resetCursorRects'
    StrNSView_addTrackingRect_owner_userData_assumeInside = 'addTrackingRect:owner:userData:assumeInside:'
    StrNSView_removeTrackingRect = 'removeTrackingRect:'
    StrNSView_shouldDrawColor = 'shouldDrawColor'
    StrNSView_setPostsBoundsChangedNotifications = 'setPostsBoundsChangedNotifications:'
    StrNSView_postsBoundsChangedNotifications = 'postsBoundsChangedNotifications'
    StrNSView_enclosingScrollView = 'enclosingScrollView'
    StrNSView_menuForEvent = 'menuForEvent:'
    StrNSView_defaultMenu = 'defaultMenu'
    StrNSView_setToolTip = 'setToolTip:'
    StrNSView_toolTip = 'toolTip'
    StrNSView_addToolTipRect_owner_userData = 'addToolTipRect:owner:userData:'
    StrNSView_removeToolTip = 'removeToolTip:'
    StrNSView_removeAllToolTips = 'removeAllToolTips'
    StrNSView_viewWillStartLiveResize = 'viewWillStartLiveResize'
    StrNSView_viewDidEndLiveResize = 'viewDidEndLiveResize'
    StrNSView_inLiveResize = 'inLiveResize'
    StrNSView_preservesContentDuringLiveResize = 'preservesContentDuringLiveResize'
    StrNSView_rectPreservedDuringLiveResize = 'rectPreservedDuringLiveResize'
    StrNSView_getRectsExposedDuringLiveResize = 'getRectsExposedDuringLiveResize'

    StrNSView_performMnemonic = 'performMnemonic:'
    StrNSView_setNextKeyView = 'setNextKeyView:'
    StrNSView_nextKeyView = 'nextKeyView'
    StrNSView_previousKeyView = 'previousKeyView'
    StrNSView_nextValidKeyView = 'nextValidKeyView'
    StrNSView_previousValidKeyView = 'previousValidKeyView'
    StrNSView_canBecomeKeyView = 'canBecomeKeyView'
    StrNSView_setKeyboardFocusRingNeedsDisplayInRect = 'setKeyboardFocusRingNeedsDisplayInRect:'
    StrNSView_setFocusRingType = 'setFocusRingType:'
    StrNSView_focusRingType = 'focusRingType'
    StrNSView_defaultFocusRingType = 'defaultFocusRingType'

    StrNSView_writeEPSInsideRect_toPasteboard = 'writeEPSInsideRect:toPasteboard:'
    StrNSView_dataWithEPSInsideRect = 'dataWithEPSInsideRect:'
    StrNSView_writePDFInsideRect_toPasteboard = 'writePDFInsideRect:toPasteboard:'
    StrNSView_dataWithPDFInsideRect = 'dataWithPDFInsideRect:'
    StrNSView_print = 'print:'
    StrNSView_knowsPageRange = 'knowsPageRange:'
    StrNSView_heightAdjustLimit = 'heightAdjustLimit'
    StrNSView_widthAdjustLimit = 'widthAdjustLimit'
    StrNSView_adjustPageWidthNew_left_right_limit = 'adjustPageWidthNew:left:right:limit:'
    StrNSView_adjustPageHeightNew_top_bottom_limit = 'adjustPageHeightNew:top:bottom:limit:'
    StrNSView_rectForPage = 'rectForPage:'
    StrNSView_locationOfPrintRect = 'locationOfPrintRect:'
    StrNSView_drawPageBorderWithSize = 'drawPageBorderWithSize:'
    StrNSView_pageHeader = 'pageHeader'
    StrNSView_pageFooter = 'pageFooter'
    StrNSView_drawSheetBorderWithSize = 'drawSheetBorderWithSize:'
    StrNSView_printJobTitle = 'printJobTitle'
    StrNSView_beginDocument = 'beginDocument'
    StrNSView_endDocument = 'endDocument'
    StrNSView_beginPageInRect_atPlacement = 'beginPageInRect:atPlacement:'
    StrNSView_endPage = 'endPage'

    StrNSView_dragImage_at_offset_event_pasteboard_source_slideBack = 'dragImage:at:offset:event:pasteboard:source:slideBack:'
    StrNSView_registeredDraggedTypes = 'registeredDraggedTypes'
    StrNSView_registerForDraggedTypes = 'registerForDraggedTypes:'
    StrNSView_unregisterDraggedTypes = 'unregisterDraggedTypes'
    StrNSView_dragFile_fromRect_slideBack_event = 'dragFile:fromRect:slideBack:event:'
    StrNSView_dragPromisedFilesOfTypes_fromRect_source_slideBack_event = 'dragPromisedFilesOfTypes:fromRect:source:slideBack:event:'

    { NSView }

class function NSView . getClass : lobjc . id:
    Result := objc_getClass ( StrNSView_NSView )

constructor NSView . initWithFrame ( _frameRect : NSRect ):
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _frameRect : NSRect ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    allocbuf := objc_msgSend ( ClassID , sel_registerName ( PChar ( Str_alloc ) ) , [ ] )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( allocbuf , sel_registerName ( PChar ( StrNSView_initWithFrame ) ) , _frameRect )

function NSView . window : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_window ) ) , [ ] ) )

function NSView . superview : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_superview ) ) , [ ] ) )

function NSView . subviews : CFArrayRef:
    Result := CFArrayRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_subviews ) ) , [ ] ) )

{NSView}
function NSView . isDescendantOf ( _aView : lobjc . id ) : LongBool:
    type
        {NSView}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _aView : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_isDescendantOf ) ) , _aView ) )

{NSView}
function NSView . ancestorSharedWithView ( _aView : lobjc . id ) : lobjc . id:
    type
        {NSView}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _aView : lobjc . id ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_ancestorSharedWithView ) ) , _aView ) )

function NSView . opaqueAncestor : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_opaqueAncestor ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
procedure NSView . setHidden ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setHidden ) ) , _flag )

function NSView . isHidden : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_isHidden ) ) , [ ] ) )

function NSView . isHiddenOrHasHiddenAncestor : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_isHiddenOrHasHiddenAncestor ) ) , [ ] ) )

procedure NSView . getRectsBeingDrawn_count ( _rects : NSRect ; _count : Integer ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rects : NSRect ; _count : Integer )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_getRectsBeingDrawn_count ) ) , _rects , _count )

function NSView . needsToDrawRect ( _aRect : NSRect ) : LongBool:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_needsToDrawRect ) ) , _aRect ) )

function NSView . wantsDefaultClipping : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_wantsDefaultClipping ) ) , [ ] ) )

{.$endif}
{NSView}
procedure NSView . addSubview ( _aView : lobjc . id ):
    type
        {NSView}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aView : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_addSubview ) ) , _aView )

{NSView}
{NSView}
procedure NSView . addSubview_positioned_relativeTo ( _aView : lobjc . id ; _place : NSWindowOrderingMode ; _otherView : lobjc . id ):
    type
        {NSView}
        {NSView}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aView : lobjc . id ; _place : NSWindowOrderingMode ; _otherView : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_addSubview_positioned_relativeTo ) ) , _aView , _place , _otherView )

procedure NSView . sortSubviewsUsingFunction_context ( _compare : TProcNSViewcompare0 ; _context : Pointer ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _compare : TProcNSViewcompare0 ; _context : Pointer )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_sortSubviewsUsingFunction_context ) ) , _compare , _context )

{NSWindow}
procedure NSView . viewWillMoveToWindow ( _newWindow : lobjc . id ):
    type
        {NSWindow}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _newWindow : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_viewWillMoveToWindow ) ) , _newWindow )

procedure NSView . viewDidMoveToWindow:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_viewDidMoveToWindow ) ) , [ ] )

{NSView}
procedure NSView . viewWillMoveToSuperview ( _newSuperview : lobjc . id ):
    type
        {NSView}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _newSuperview : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_viewWillMoveToSuperview ) ) , _newSuperview )

procedure NSView . viewDidMoveToSuperview:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_viewDidMoveToSuperview ) ) , [ ] )

{NSView}
procedure NSView . didAddSubview ( _subview : lobjc . id ):
    type
        {NSView}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _subview : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_didAddSubview ) ) , _subview )

{NSView}
procedure NSView . willRemoveSubview ( _subview : lobjc . id ):
    type
        {NSView}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _subview : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_willRemoveSubview ) ) , _subview )

procedure NSView . removeFromSuperview:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_removeFromSuperview ) ) , [ ] )

{NSView}
{NSView}
procedure NSView . replaceSubview_with ( _oldView : lobjc . id ; _newView : lobjc . id ):
    type
        {NSView}
        {NSView}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _oldView : lobjc . id ; _newView : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_replaceSubview_with ) ) , _oldView , _newView )

procedure NSView . removeFromSuperviewWithoutNeedingDisplay:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_removeFromSuperviewWithoutNeedingDisplay ) ) , [ ] )

procedure NSView . setPostsFrameChangedNotifications ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setPostsFrameChangedNotifications ) ) , _flag )

function NSView . postsFrameChangedNotifications : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_postsFrameChangedNotifications ) ) , [ ] ) )

procedure NSView . resizeSubviewsWithOldSize ( _oldSize : NSSize ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _oldSize : NSSize )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_resizeSubviewsWithOldSize ) ) , _oldSize )

procedure NSView . resizeWithOldSuperviewSize ( _oldSize : NSSize ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _oldSize : NSSize )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_resizeWithOldSuperviewSize ) ) , _oldSize )

procedure NSView . setAutoresizesSubviews ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setAutoresizesSubviews ) ) , _flag )

function NSView . autoresizesSubviews : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_autoresizesSubviews ) ) , [ ] ) )

procedure NSView . setAutoresizingMask ( _mask : LongWord ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _mask : LongWord )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setAutoresizingMask ) ) , _mask )

function NSView . autoresizingMask : LongWord:
    Result := {%H-} LongWord ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_autoresizingMask ) ) , [ ] ) )

procedure NSView . setFrameOrigin ( _newOrigin : NSPoint ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _newOrigin : NSPoint )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setFrameOrigin ) ) , _newOrigin )

procedure NSView . setFrameSize ( _newSize : NSSize ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _newSize : NSSize )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setFrameSize ) ) , _newSize )

procedure NSView . setFrame ( _frameRect : NSRect ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _frameRect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setFrame ) ) , _frameRect )

function NSView . frame : NSRect:
    objc_msgSend_stret ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_frame ) ) , [ ] )

procedure NSView . setFrameRotation ( _angle : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _angle : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setFrameRotation ) ) , _angle )

function NSView . frameRotation : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_frameRotation ) ) , [ ] ) )

procedure NSView . setBoundsOrigin ( _newOrigin : NSPoint ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _newOrigin : NSPoint )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setBoundsOrigin ) ) , _newOrigin )

procedure NSView . setBoundsSize ( _newSize : NSSize ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _newSize : NSSize )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setBoundsSize ) ) , _newSize )

procedure NSView . setBoundsRotation ( _angle : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _angle : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setBoundsRotation ) ) , _angle )

function NSView . boundsRotation : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_boundsRotation ) ) , [ ] ) )

procedure NSView . translateOriginToPoint ( _translation : NSPoint ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _translation : NSPoint )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_translateOriginToPoint ) ) , _translation )

procedure NSView . scaleUnitSquareToSize ( _newUnitSize : NSSize ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _newUnitSize : NSSize )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_scaleUnitSquareToSize ) ) , _newUnitSize )

procedure NSView . rotateByAngle ( _angle : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _angle : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_rotateByAngle ) ) , _angle )

procedure NSView . setBounds ( _aRect : NSRect ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setBounds ) ) , _aRect )

function NSView . bounds : NSRect:
    objc_msgSend_stret ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_bounds ) ) , [ ] )

function NSView . isFlipped : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_isFlipped ) ) , [ ] ) )

function NSView . isRotatedFromBase : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_isRotatedFromBase ) ) , [ ] ) )

function NSView . isRotatedOrScaledFromBase : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_isRotatedOrScaledFromBase ) ) , [ ] ) )

function NSView . isOpaque : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_isOpaque ) ) , [ ] ) )

{NSView}
function NSView . convertPoint_fromView ( _aPoint : NSPoint ; _aView : lobjc . id ) : NSPoint:
    type
        {NSView}
        TmsgSendWrapper = procedure ( result_param : Pointer ; param1 : lobjc . id ; param2 : SEL ; _aPoint : NSPoint ; _aView : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend_fpret )
    vmethod ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_convertPoint_fromView ) ) , _aPoint , _aView )

{NSView}
function NSView . convertPoint_toView ( _aPoint : NSPoint ; _aView : lobjc . id ) : NSPoint:
    type
        {NSView}
        TmsgSendWrapper = procedure ( result_param : Pointer ; param1 : lobjc . id ; param2 : SEL ; _aPoint : NSPoint ; _aView : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend_fpret )
    vmethod ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_convertPoint_toView ) ) , _aPoint , _aView )

{NSView}
function NSView . convertSize_fromView ( _aSize : NSSize ; _aView : lobjc . id ) : NSSize:
    type
        {NSView}
        TmsgSendWrapper = procedure ( result_param : Pointer ; param1 : lobjc . id ; param2 : SEL ; _aSize : NSSize ; _aView : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend_fpret )
    vmethod ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_convertSize_fromView ) ) , _aSize , _aView )

{NSView}
function NSView . convertSize_toView ( _aSize : NSSize ; _aView : lobjc . id ) : NSSize:
    type
        {NSView}
        TmsgSendWrapper = procedure ( result_param : Pointer ; param1 : lobjc . id ; param2 : SEL ; _aSize : NSSize ; _aView : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend_fpret )
    vmethod ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_convertSize_toView ) ) , _aSize , _aView )

{NSView}
function NSView . convertRect_fromView ( _aRect : NSRect ; _aView : lobjc . id ) : NSRect:
    type
        {NSView}
        TmsgSendWrapper = procedure ( result_param : Pointer ; param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect ; _aView : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend_fpret )
    vmethod ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_convertRect_fromView ) ) , _aRect , _aView )

{NSView}
function NSView . convertRect_toView ( _aRect : NSRect ; _aView : lobjc . id ) : NSRect:
    type
        {NSView}
        TmsgSendWrapper = procedure ( result_param : Pointer ; param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect ; _aView : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend_fpret )
    vmethod ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_convertRect_toView ) ) , _aRect , _aView )

function NSView . centerScanRect ( _aRect : NSRect ) : NSRect:
    type
        TmsgSendWrapper = procedure ( result_param : Pointer ; param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend_fpret )
    vmethod ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_centerScanRect ) ) , _aRect )

function NSView . canDraw : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_canDraw ) ) , [ ] ) )

procedure NSView . setNeedsDisplay ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setNeedsDisplay ) ) , _flag )

procedure NSView . setNeedsDisplayInRect ( _invalidRect : NSRect ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _invalidRect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setNeedsDisplayInRect ) ) , _invalidRect )

function NSView . needsDisplay : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_needsDisplay ) ) , [ ] ) )

procedure NSView . lockFocus:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_lockFocus ) ) , [ ] )

procedure NSView . unlockFocus:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_unlockFocus ) ) , [ ] )

function NSView . lockFocusIfCanDraw : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_lockFocusIfCanDraw ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
{NSGraphicsContext}
function NSView . lockFocusIfCanDrawInContext ( _context : lobjc . id ) : LongBool:
    type
        {NSGraphicsContext}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _context : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_lockFocusIfCanDrawInContext ) ) , _context ) )

{.$endif}
constructor NSView . focusView:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    ClassID := getClass ( )
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Handle := vmethod ( ClassID , sel_registerName ( PChar ( StrNSView_focusView ) ) )

function NSView . visibleRect : NSRect:
    objc_msgSend_stret ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_visibleRect ) ) , [ ] )

procedure NSView . display:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_display ) ) , [ ] )

procedure NSView . displayIfNeeded:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_displayIfNeeded ) ) , [ ] )

procedure NSView . displayIfNeededIgnoringOpacity:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_displayIfNeededIgnoringOpacity ) ) , [ ] )

procedure NSView . displayRect ( _rect : NSRect ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_displayRect ) ) , _rect )

procedure NSView . displayIfNeededInRect ( _rect : NSRect ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_displayIfNeededInRect ) ) , _rect )

procedure NSView . displayRectIgnoringOpacity ( _rect : NSRect ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_displayRectIgnoringOpacity ) ) , _rect )

procedure NSView . displayIfNeededInRectIgnoringOpacity ( _rect : NSRect ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_displayIfNeededInRectIgnoringOpacity ) ) , _rect )

procedure NSView . drawRect ( _rect : NSRect ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_drawRect ) ) , _rect )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
{NSGraphicsContext}
procedure NSView . displayRectIgnoringOpacity_inContext ( _aRect : NSRect ; _context : lobjc . id ):
    type
        {NSGraphicsContext}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect ; _context : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_displayRectIgnoringOpacity_inContext ) ) , _aRect , _context )

function NSView . bitmapImageRepForCachingDisplayInRect ( _rect : NSRect ) : lobjc . id:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_bitmapImageRepForCachingDisplayInRect ) ) , _rect ) )

{NSBitmapImageRep}
procedure NSView . cacheDisplayInRect_toBitmapImageRep ( _rect : NSRect ; _bitmapImageRep : lobjc . id ):
    type
        {NSBitmapImageRep}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect ; _bitmapImageRep : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_cacheDisplayInRect_toBitmapImageRep ) ) , _rect , _bitmapImageRep )

{.$endif}
function NSView . gState : Integer:
    Result := {%H-} Integer ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_gState ) ) , [ ] ) )

procedure NSView . allocateGState:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_allocateGState ) ) , [ ] )

procedure NSView . releaseGState:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_releaseGState ) ) , [ ] )

procedure NSView . setUpGState:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_setUpGState ) ) , [ ] )

procedure NSView . renewGState:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_renewGState ) ) , [ ] )

procedure NSView . scrollPoint ( _aPoint : NSPoint ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aPoint : NSPoint )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_scrollPoint ) ) , _aPoint )

function NSView . scrollRectToVisible ( _aRect : NSRect ) : LongBool:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_scrollRectToVisible ) ) , _aRect ) )

{NSEvent}
function NSView . autoscroll ( _theEvent : lobjc . id ) : LongBool:
    type
        {NSEvent}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _theEvent : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_autoscroll ) ) , _theEvent ) )

function NSView . adjustScroll ( _newVisible : NSRect ) : NSRect:
    type
        TmsgSendWrapper = procedure ( result_param : Pointer ; param1 : lobjc . id ; param2 : SEL ; _newVisible : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend_fpret )
    vmethod ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_adjustScroll ) ) , _newVisible )

procedure NSView . scrollRect_by ( _aRect : NSRect ; _delta : NSSize ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect ; _delta : NSSize )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_scrollRect_by ) ) , _aRect , _delta )

function NSView . hitTest ( _aPoint : NSPoint ) : lobjc . id:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _aPoint : NSPoint ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_hitTest ) ) , _aPoint ) )

function NSView . mouse_inRect ( _aPoint : NSPoint ; _aRect : NSRect ) : LongBool:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _aPoint : NSPoint ; _aRect : NSRect ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_mouse_inRect ) ) , _aPoint , _aRect ) )

function NSView . viewWithTag ( _aTag : Integer ) : lobjc . id:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _aTag : Integer ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_viewWithTag ) ) , _aTag ) )

function NSView . tag : Integer:
    Result := {%H-} Integer ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_tag ) ) , [ ] ) )

{NSEvent}
function NSView . performKeyEquivalent ( _theEvent : lobjc . id ) : LongBool:
    type
        {NSEvent}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _theEvent : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_performKeyEquivalent ) ) , _theEvent ) )

{NSEvent}
function NSView . acceptsFirstMouse ( _theEvent : lobjc . id ) : LongBool:
    type
        {NSEvent}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _theEvent : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_acceptsFirstMouse ) ) , _theEvent ) )

{NSEvent}
function NSView . shouldDelayWindowOrderingForEvent ( _theEvent : lobjc . id ) : LongBool:
    type
        {NSEvent}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _theEvent : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_shouldDelayWindowOrderingForEvent ) ) , _theEvent ) )

function NSView . needsPanelToBecomeKey : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_needsPanelToBecomeKey ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
function NSView . mouseDownCanMoveWindow : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_mouseDownCanMoveWindow ) ) , [ ] ) )

{.$endif}
{NSCursor}
procedure NSView . addCursorRect_cursor ( _aRect : NSRect ; _anObj : lobjc . id ):
    type
        {NSCursor}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect ; _anObj : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_addCursorRect_cursor ) ) , _aRect , _anObj )

{NSCursor}
procedure NSView . removeCursorRect_cursor ( _aRect : NSRect ; _anObj : lobjc . id ):
    type
        {NSCursor}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect ; _anObj : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_removeCursorRect_cursor ) ) , _aRect , _anObj )

procedure NSView . discardCursorRects:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_discardCursorRects ) ) , [ ] )

procedure NSView . resetCursorRects:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_resetCursorRects ) ) , [ ] )

function NSView . addTrackingRect_owner_userData_assumeInside ( _aRect : NSRect ; _anObject : lobjc . id ; _data : Pointer ; _flag : LongBool ) : NSTrackingRectTag:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect ; _anObject : lobjc . id ; _data : Pointer ; _flag : LongBool ) : NSTrackingRectTag
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := NSTrackingRectTag ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_addTrackingRect_owner_userData_assumeInside ) ) , _aRect , _anObject , _data , _flag ) )

procedure NSView . removeTrackingRect ( _tag : NSTrackingRectTag ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _tag : NSTrackingRectTag )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_removeTrackingRect ) ) , _tag )

function NSView . shouldDrawColor : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_shouldDrawColor ) ) , [ ] ) )

procedure NSView . setPostsBoundsChangedNotifications ( _flag : LongBool ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _flag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setPostsBoundsChangedNotifications ) ) , _flag )

function NSView . postsBoundsChangedNotifications : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_postsBoundsChangedNotifications ) ) , [ ] ) )

function NSView . enclosingScrollView : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_enclosingScrollView ) ) , [ ] ) )

{NSEvent}
function NSView . menuForEvent ( _event : lobjc . id ) : lobjc . id:
    type
        {NSEvent}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _event : lobjc . id ) : lobjc . id
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := lobjc . id ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_menuForEvent ) ) , _event ) )

class function NSView . defaultMenu : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSView_defaultMenu ) ) , [ ] ) )

procedure NSView . setToolTip ( __string : CFStringRef ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; __string : CFStringRef )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setToolTip ) ) , __string )

function NSView . toolTip : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_toolTip ) ) , [ ] ) )

function NSView . addToolTipRect_owner_userData ( _aRect : NSRect ; _anObject : lobjc . id ; _data : Pointer ) : NSToolTipTag:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect ; _anObject : lobjc . id ; _data : Pointer ) : NSToolTipTag
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := NSToolTipTag ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_addToolTipRect_owner_userData ) ) , _aRect , _anObject , _data ) )

procedure NSView . removeToolTip ( _tag : NSToolTipTag ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _tag : NSToolTipTag )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_removeToolTip ) ) , _tag )

procedure NSView . removeAllToolTips:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_removeAllToolTips ) ) , [ ] )

procedure NSView . viewWillStartLiveResize:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_viewWillStartLiveResize ) ) , [ ] )

procedure NSView . viewDidEndLiveResize:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_viewDidEndLiveResize ) ) , [ ] )

function NSView . inLiveResize : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_inLiveResize ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
function NSView . preservesContentDuringLiveResize : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_preservesContentDuringLiveResize ) ) , [ ] ) )

function NSView . rectPreservedDuringLiveResize : NSRect:
    objc_msgSend_stret ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_rectPreservedDuringLiveResize ) ) , [ ] )

procedure NSView . getRectsExposedDuringLiveResize:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_getRectsExposedDuringLiveResize ) ) , [ ] )

{.$endif}
function NSView . performMnemonic ( _theString : CFStringRef ) : LongBool:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _theString : CFStringRef ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_performMnemonic ) ) , _theString ) )

{NSView}
procedure NSView . setNextKeyView ( _next : lobjc . id ):
    type
        {NSView}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _next : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setNextKeyView ) ) , _next )

function NSView . nextKeyView : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_nextKeyView ) ) , [ ] ) )

function NSView . previousKeyView : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_previousKeyView ) ) , [ ] ) )

function NSView . nextValidKeyView : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_nextValidKeyView ) ) , [ ] ) )

function NSView . previousValidKeyView : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_previousValidKeyView ) ) , [ ] ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
function NSView . canBecomeKeyView : LongBool:
    Result := {%H-} LongBool ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_canBecomeKeyView ) ) , [ ] ) )

{.$endif}
procedure NSView . setKeyboardFocusRingNeedsDisplayInRect ( _rect : NSRect ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setKeyboardFocusRingNeedsDisplayInRect ) ) , _rect )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_3}
procedure NSView . setFocusRingType ( _focusRingType : NSFocusRingType ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _focusRingType : NSFocusRingType )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_setFocusRingType ) ) , _focusRingType )

function NSView . focusRingType : NSFocusRingType:
    Result := NSFocusRingType ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_focusRingType ) ) , [ ] ) )

class function NSView . defaultFocusRingType : NSFocusRingType:
    Result := NSFocusRingType ( objc_msgSend ( getClass , sel_registerName ( PChar ( StrNSView_defaultFocusRingType ) ) , [ ] ) )

{.$endif}
{NSPasteboard}
procedure NSView . writeEPSInsideRect_toPasteboard ( _rect : NSRect ; _pasteboard : lobjc . id ):
    type
        {NSPasteboard}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect ; _pasteboard : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_writeEPSInsideRect_toPasteboard ) ) , _rect , _pasteboard )

function NSView . dataWithEPSInsideRect ( _rect : NSRect ) : CFDataRef:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect ) : CFDataRef
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := CFDataRef ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_dataWithEPSInsideRect ) ) , _rect ) )

{NSPasteboard}
procedure NSView . writePDFInsideRect_toPasteboard ( _rect : NSRect ; _pasteboard : lobjc . id ):
    type
        {NSPasteboard}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect ; _pasteboard : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_writePDFInsideRect_toPasteboard ) ) , _rect , _pasteboard )

function NSView . dataWithPDFInsideRect ( _rect : NSRect ) : CFDataRef:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _rect : NSRect ) : CFDataRef
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := CFDataRef ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_dataWithPDFInsideRect ) ) , _rect ) )

procedure NSView . print ( _sender : lobjc . id ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _sender : lobjc . id )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_print ) ) , _sender )

function NSView . knowsPageRange ( _range : NSRangePointer ) : LongBool:
    type
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _range : NSRangePointer ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_knowsPageRange ) ) , _range ) )

function NSView . heightAdjustLimit : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_heightAdjustLimit ) ) , [ ] ) )

function NSView . widthAdjustLimit : Single:
    Result := Single ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_widthAdjustLimit ) ) , [ ] ) )

procedure NSView . adjustPageWidthNew_left_right_limit ( _newRight : Single ; _oldLeft : Single ; _oldRight : Single ; _rightLimit : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _newRight : Single ; _oldLeft : Single ; _oldRight : Single ; _rightLimit : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_adjustPageWidthNew_left_right_limit ) ) , _newRight , _oldLeft , _oldRight , _rightLimit )

procedure NSView . adjustPageHeightNew_top_bottom_limit ( _newBottom : Single ; _oldTop : Single ; _oldBottom : Single ; _bottomLimit : Single ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _newBottom : Single ; _oldTop : Single ; _oldBottom : Single ; _bottomLimit : Single )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_adjustPageHeightNew_top_bottom_limit ) ) , _newBottom , _oldTop , _oldBottom , _bottomLimit )

function NSView . rectForPage ( _page : Integer ) : NSRect:
    type
        TmsgSendWrapper = procedure ( result_param : Pointer ; param1 : lobjc . id ; param2 : SEL ; _page : Integer )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend_fpret )
    vmethod ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_rectForPage ) ) , _page )

function NSView . locationOfPrintRect ( _aRect : NSRect ) : NSPoint:
    type
        TmsgSendWrapper = procedure ( result_param : Pointer ; param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend_fpret )
    vmethod ( @ Result , Handle , sel_registerName ( PChar ( StrNSView_locationOfPrintRect ) ) , _aRect )

procedure NSView . drawPageBorderWithSize ( _borderSize : NSSize ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _borderSize : NSSize )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_drawPageBorderWithSize ) ) , _borderSize )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
function NSView . pageHeader : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_pageHeader ) ) , [ ] ) )

function NSView . pageFooter : lobjc . id:
    Result := lobjc . id ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_pageFooter ) ) , [ ] ) )

{.$endif}
procedure NSView . drawSheetBorderWithSize ( _borderSize : NSSize ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _borderSize : NSSize )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_drawSheetBorderWithSize ) ) , _borderSize )

function NSView . printJobTitle : CFStringRef:
    Result := CFStringRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_printJobTitle ) ) , [ ] ) )

procedure NSView . beginDocument:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_beginDocument ) ) , [ ] )

procedure NSView . endDocument:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_endDocument ) ) , [ ] )

procedure NSView . beginPageInRect_atPlacement ( _aRect : NSRect ; _location : NSPoint ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _aRect : NSRect ; _location : NSPoint )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_beginPageInRect_atPlacement ) ) , _aRect , _location )

procedure NSView . endPage:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_endPage ) ) , [ ] )

{NSImage}
{NSEvent}
{NSPasteboard}
procedure NSView . dragImage_at_offset_event_pasteboard_source_slideBack ( _anImage : lobjc . id ; _viewLocation : NSPoint ; _initialOffset : NSSize ; _event : lobjc . id ; _pboard : lobjc . id ; _sourceObj : lobjc . id ; _slideFlag : LongBool ):
    type
        {NSImage}
        {NSEvent}
        {NSPasteboard}
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _anImage : lobjc . id ; _viewLocation : NSPoint ; _initialOffset : NSSize ; _event : lobjc . id ; _pboard : lobjc . id ; _sourceObj : lobjc . id ; _slideFlag : LongBool )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_dragImage_at_offset_event_pasteboard_source_slideBack ) ) , _anImage , _viewLocation , _initialOffset , _event , _pboard , _sourceObj , _slideFlag )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_4}
function NSView . registeredDraggedTypes : CFArrayRef:
    Result := CFArrayRef ( objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_registeredDraggedTypes ) ) , [ ] ) )

{.$endif}
procedure NSView . registerForDraggedTypes ( _newTypes : CFArrayRef ):
    type
        TmsgSendWrapper = procedure ( param1 : lobjc . id ; param2 : SEL ; _newTypes : CFArrayRef )
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    vmethod ( Handle , sel_registerName ( PChar ( StrNSView_registerForDraggedTypes ) ) , _newTypes )

procedure NSView . unregisterDraggedTypes:
    objc_msgSend ( Handle , sel_registerName ( PChar ( StrNSView_unregisterDraggedTypes ) ) , [ ] )

{NSEvent}
function NSView . dragFile_fromRect_slideBack_event ( _filename : CFStringRef ; _rect : NSRect ; _aFlag : LongBool ; _event : lobjc . id ) : LongBool:
    type
        {NSEvent}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _filename : CFStringRef ; _rect : NSRect ; _aFlag : LongBool ; _event : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_dragFile_fromRect_slideBack_event ) ) , _filename , _rect , _aFlag , _event ) )

{.$ifdef  MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_2}
{NSEvent}
function NSView . dragPromisedFilesOfTypes_fromRect_source_slideBack_event ( _typeArray : CFArrayRef ; _rect : NSRect ; _sourceObject : lobjc . id ; _aFlag : LongBool ; _event : lobjc . id ) : LongBool:
    type
        {NSEvent}
        TmsgSendWrapper = function ( param1 : lobjc . id ; param2 : SEL ; _typeArray : CFArrayRef ; _rect : NSRect ; _sourceObject : lobjc . id ; _aFlag : LongBool ; _event : lobjc . id ) : LongBool
        cdecl
    var
        vmethod : TmsgSendWrapper
    vmethod := TmsgSendWrapper ( @ objc_msgSend )
    Result := LongBool ( vmethod ( Handle , sel_registerName ( PChar ( StrNSView_dragPromisedFilesOfTypes_fromRect_source_slideBack_event ) ) , _typeArray , _rect , _sourceObject , _aFlag , _event ) )

{.$endif}
{$endif}
