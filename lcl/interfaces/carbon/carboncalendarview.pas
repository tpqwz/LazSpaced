{                 --------------------------------------------
                  carbonprivate.pp  -  Carbon internal classes
                  --------------------------------------------

 This unit contains the Carbon Calendar view implementation. Pure carbon, no LCL controls

 The code is based on CalendarView code sample.
 http://developer.apple.com/legacy/mac/library/samplecode/CalendarView/index.html

 The calendar view, has been "modernized":
  * using HIShape in GetBoundsEvent
  * removed loop in FindPart
  * changed drawing ratios
  * added day selection (selDay)
 TODO: remove QuickDraw deperacted functions

 The best size is: width = 180. height = 140
 
 Ported by: Dmitry 'skalogryz' Boyarintsev 

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CarbonCalendarView

{$mode objfpc}
{$H+}

interface

uses MacOSAll

// -----------------------------------------------------------------------------
// CalendarView API
// -----------------------------------------------------------------------------
//
function CalendarViewCreate ( inWindow : WindowRef ; const inBounds : Rect ; var outControl : ControlRef ) : OSStatus

function CalendarGetDate ( Calendar : ControlRef ; var Date : CFGregorianDate ) : Boolean
function CalendarSetDate ( Calendar : ControlRef ; const Date : CFGregorianDate ) : Boolean

// -----------------------------------------------------------------------------
// CalendarView Set/GetData tags
// -----------------------------------------------------------------------------
//
const
    kControlCalendarTitleRatioTag = {$IFDEF FPC_LITTLE_ENDIAN} $74615274 {$else} $74526174 {$endif}
    //tRat float
    kControlCalendarDayNameRatioTag = {$IFDEF FPC_LITTLE_ENDIAN} $7461526E {$else} $6E526174 {$endif}
    //nRat float
    kControlCalendarDayRatioTag = {$IFDEF FPC_LITTLE_ENDIAN} $74615264 {$else} $64526174 {$endif}
    //dRat float
    kControlCalendarDateTag = {$IFDEF FPC_LITTLE_ENDIAN} $65746144 {$else} $44617465 {$endif}
    //Date CFGregorianDate -- on Set, day, hour, etc are ignored
    kControlCalendarDrawProcTag = {$IFDEF FPC_LITTLE_ENDIAN} $77617244 {$else} $44726177 {$endif}
    //Draw CalendarDrawUPP
    kControlCalendarLabelProcTag = {$IFDEF FPC_LITTLE_ENDIAN} $6C62614C {$else} $4C61626C {$endif}
    //Labl CalendarDrawUPP

    // -----------------------------------------------------------------------------
    // CalendarView Draw/LabelProc callback data and prototypes
    // -----------------------------------------------------------------------------
    //
type
    CalendarDrawData = packed record:
        context : CGContextRef
        daysInMonth : UInt8
        hilitePart : ControlPartCode
        date : CFGregorianDate

type
    CalendarDrawProc = procedure ( inPart : ControlPartCode ; const inPartRect : HIRect ; const inData : CalendarDrawData )
    CalendarDrawProcPtr = ^ CalendarDrawProc

implementation

var
    kCalendarViewClassID : CFStringRef = nil
    _kHIViewClassID : CFStringRef = nil
    CalendarViewHandlerUPP : EventHandlerUPP
    months : array [ 0 .. 11 ] of CFStringRef
    dow : array [ 0 .. 6 ] of CFStringRef

const
    kCalendarMonthPart = 100
    kCalendarPreviousYearPart = 101
    kCalendarPreviousMonthPart = 102
    kCalendarNextMonthPart = 103
    kCalendarNextYearPart = 104
    kCalendarSundayNamePart = 200
    kCalendarMondayNamePart = 201
    kCalendarTuesdayNamePart = 202
    kCalendarWednesdayNamePart = 203
    kCalendarThursdayNamePart = 204
    kCalendarFridayNamePart = 205
    kCalendarSaturdayNamePart = 206

    // -----------------------------------------------------------------------------
    //	types
    // -----------------------------------------------------------------------------
    //
type
    CalendarViewDataPtr = ^ CalendarViewData
    CalendarViewData = record:
        view : HIViewRef
        // Geometry
        titleRowRatio : single
        dayNameRowRatio : single
        dayRowRatio : single

        // Date stuff
        date : CFGregorianDate
        timeZone : CFTimeZoneRef
        firstDay : UInt8
        daysInMonth : UInt8
        selDay : UInt8
        // selected day

        // Proc stuff
        drawProc : CalendarDrawProc
        labelProc : CalendarDrawProc

    // -----------------------------------------------------------------------------
    //	utilities
    // -----------------------------------------------------------------------------
    //

    // -----------------------------------------------------------------------------
    //	SetUpDateData
    // -----------------------------------------------------------------------------
    //
procedure SetUpDateData ( var inData : CalendarViewData ):
    var
        tempDate : CFGregorianDate
        tempTime : CFAbsoluteTime
        nextMonthMinusADay : CFGregorianUnits
    with nextMonthMinusADay do:
        years := 0
        months := 1
        days := - 1
        hours := 0
        minutes := 0
        seconds := 0
    // What is the first day of this month?
    tempTime := CFGregorianDateGetAbsoluteTime ( inData . date , inData . timeZone )
    inData . firstDay := CFAbsoluteTimeGetDayOfWeek ( tempTime , inData . timeZone ) mod 7

    // How many days in this month?
    tempTime := CFAbsoluteTimeAddGregorianUnits ( tempTime , inData . timeZone , nextMonthMinusADay )
    tempDate := CFAbsoluteTimeGetGregorianDate ( tempTime , inData . timeZone )
    inData . daysInMonth := tempDate . day

// -----------------------------------------------------------------------------
//	DefaultDrawPart
// -----------------------------------------------------------------------------
//
procedure DefaultDrawPart ( inPart : ControlPartCode ; const inPartRect : HIRect ; const inData : CalendarDrawData ):
    var
        color : RGBColor
    case inPart of:
        kControlStructureMetaPart:
            CGContextSetRGBFillColor ( inData . context , 0.95 , 0.95 , 0.95 , 1 )
            CGContextFillRect ( inData . context , inPartRect )
            //#elif 1
            //	ShadeRect( .8, .95, inPartRect, inData->context );
            //#else
            //{
            //	CGRGB	start = { 1, 0, 0 };
            //	CGRGB	end = { 0, 0, 1 };
            //	ShadeRectColor( &start, &end, inPartRect, inData->context );
            //}
            //#endif
        else:
            if ( inData . hilitePart > 0 ) and ( inData . hilitePart = inPart ) then:
                GetThemeBrushAsColor ( kThemeBrushPrimaryHighlightColor , 32 , true , color {%H-} )
                CGContextSetRGBFillColor ( inData . context , color . red / 65536 , color . green / 65536 , color . blue / 65536 , 1 )
                CGContextFillRect ( inData . context , inPartRect )

// -----------------------------------------------------------------------------
//	DefaultDrawPartLabel
// -----------------------------------------------------------------------------
//
procedure DefaultDrawPartLabel ( inPart : ControlPartCode ; const inPartRect : HIRect ; const inData : CalendarDrawData ):
    var
        qdBounds : Rect
        s : CFStringRef
        dateString : CFMutableStringRef
    // Set up a quickdraw rectangle for DrawThemeTextBox
    qdBounds . top := Round ( inPartRect . origin . y )
    qdBounds . left := Round ( inPartRect . origin . x )
    qdBounds . bottom := qdBounds . top + Round ( inPartRect . size . height )
    qdBounds . right := qdBounds . left + Round ( inPartRect . size . width )

    CGContextSetRGBFillColor ( inData . context , 0 , 0 , 0 , 1 )

    case ( inPart ) of:
        kCalendarMonthPart:
            dateString := CFStringCreateMutableCopy ( nil , 16 , months [ inData . date . month - 1 ] )
            CFStringAppend ( dateString , CFSTR ( ' ' ) )
            CFStringAppendFormat ( dateString , nil , CFSTR ( '%d' ) , inData . date . year )

            DrawThemeTextBox ( dateString , kThemeSystemFont , kThemeStateActive , false , qdBounds , teJustCenter , inData . context )

            CFRelease ( dateString )

        kCalendarPreviousYearPart:
            DrawThemeTextBox ( CFSTR ( '<' ) , kThemeEmphasizedSystemFont , kThemeStateActive , false , qdBounds , teJustCenter , inData . context )

        kCalendarPreviousMonthPart:
            DrawThemeTextBox ( CFSTR ( '<' ) , kThemeSmallSystemFont , kThemeStateActive , false , qdBounds , teJustCenter , inData . context )

        kCalendarNextMonthPart:
            DrawThemeTextBox ( CFSTR ( '>' ) , kThemeSmallSystemFont , kThemeStateActive , false , qdBounds , teJustCenter , inData . context )

        kCalendarNextYearPart:
            DrawThemeTextBox ( CFSTR ( '>' ) , kThemeEmphasizedSystemFont , kThemeStateActive , false , qdBounds , teJustCenter , inData . context )

        kCalendarSundayNamePart , kCalendarMondayNamePart , kCalendarTuesdayNamePart , kCalendarWednesdayNamePart , kCalendarThursdayNamePart , kCalendarFridayNamePart , kCalendarSaturdayNamePart:
            //kThemeSystemFont,
            DrawThemeTextBox ( dow [ inPart mod kCalendarSundayNamePart ] , kThemeEmphasizedSystemFont , kThemeStatePressed , false , qdBounds , teJustCenter , inData . context )

        else:
            if ( inPart > 0 ) and ( inPart <= inData . daysInMonth ) then:
                s := CFStringCreateWithFormat ( nil , nil , CFSTR ( '%d' ) , inPart )
                qdBounds . right := qdBounds . right - 4
                DrawThemeTextBox ( s , kThemeSystemFont , kThemeStatePressed , false , qdBounds , teJustRight , inData . context )
                CFRelease ( s )

// -----------------------------------------------------------------------------
//	CalendarViewConstruct
// -----------------------------------------------------------------------------
//

function CalendarViewConstruct ( inEvent : EventRef ) : OSStatus:
    var
        err : OSStatus
        data : CalendarViewDataPtr
    // don't CallNextEventHandler!
    try:
        data := GetMem ( sizeof ( CalendarViewData ) )
        if data = nil then:
            err := memFullErr
            Exit

        FillChar ( data ^ , sizeof ( CalendarViewData ) , 0 )
        try:
            // Set up the row height ratios
            data ^ . titleRowRatio := 1.0
            // half a row
            data ^ . dayNameRowRatio := 1.0
            // half a row
            data ^ . dayRowRatio := 1.0
            // full row

            // Set up the current timezone
            data ^ . timeZone := CFTimeZoneCopySystem ( )
            if data ^ . timeZone = nil then:
                err := memFullErr
                Exit

            // Set up the current month
            data ^ . date := CFAbsoluteTimeGetGregorianDate ( CFAbsoluteTimeGetCurrent ( ) , data ^ . timeZone )
            data ^ . date . day := 1
            data ^ . date . hour := 0
            data ^ . date . minute := 0
            data ^ . date . second := 0
            SetUpDateData ( data ^ )

            // Set up the default drawing callbacks
            data ^ . drawProc := @ DefaultDrawPart
            data ^ . labelProc := @ DefaultDrawPartLabel

            // Keep a copy of the created HIViewRef
            err := GetEventParameter ( inEvent , kEventParamHIObjectInstance , typeHIObjectRef , nil , sizeof ( HIObjectRef ) , nil , @ data ^ . view )
            if err <> noErr then:
                Exit

            // Set the userData that will be used with all subsequent eventHandler calls
            err := SetEventParameter ( inEvent , kEventParamHIObjectInstance , typeVoidPtr , sizeof ( CalendarViewDataPtr ) , @ data )

        finally:
            if err <> noErr then:
                FreeMem ( data )
    finally:
        Result := err

// -----------------------------------------------------------------------------
//	CalendarViewInitialize
// -----------------------------------------------------------------------------
//
function CalendarViewInitialize ( inCallRef : EventHandlerCallRef ; inEvent : EventRef ; const inData : CalendarViewData ) : OSStatus:
    var
        bounds : Rect
        features : UInt32
    const
        BounName : PChar = 'Boun'
    features := kControlSupportsDataAccess

    // Let the base class initialization occur
    Result := CallNextEventHandler ( inCallRef , inEvent )
    if Result <> noErr then:
        Exit

    // Extract the initial view bounds from the event
    //TODO!!!
    Result := GetEventParameter ( inEvent , EventParamNamePtr ( BounName ) ^ , typeQDRectangle , nil , sizeof ( Rect ) , nil , @ bounds )
    if Result <> noErr then:
        Exit

    // Set up this view's feature bits
    Result := SetEventParameter ( inEvent , kEventParamControlFeatures , typeUInt32 , sizeof ( UInt32 ) , @ features )
    SetControlBounds ( inData . view , bounds )

// -----------------------------------------------------------------------------
//	CalendarViewDestruct
// -----------------------------------------------------------------------------
//
function CalendarViewDestruct ( {%H-} inEvent : EventRef ; var inData : CalendarViewDataPtr ) : OSStatus:
    //#pragma unused( inEvent )
    // Clean up any allocated data
    CFRelease ( inData ^ . timeZone )
    FreeMem ( inData )
    inData := nil
    Result := noErr

// -----------------------------------------------------------------------------
//	CalendarViewDraw
// -----------------------------------------------------------------------------
//

function CalendarViewDraw ( inEvent : EventRef ; const inData : CalendarViewData ) : OSStatus:
    var
        bounds : HIRect
        rowHeight : single
        colWidth : single
        cols : integer
        rows : single
        drawRect : HIRect
        part : ControlPartCode
        dayCount : UInt16
        rowCount : single
        drawData : CalendarDrawData
    rows := 0
    dayCount := 0
    rowCount := 6 * inData . dayRowRatio + inData . dayNameRowRatio + inData . titleRowRatio

    // Get ready to do the CG drawing boogaloo!
    Result := GetEventParameter ( inEvent , kEventParamCGContextRef , typeCGContextRef , nil , sizeof ( CGContextRef ) , nil , @ drawData . context )
    if Result <> noErr then:
        Exit

    Result := HIViewGetBounds ( inData . view , bounds {%H-} )

    // highlighting only selected day
    //drawData.hilitePart := GetControlHilite( inData.view );
    drawData . hilitePart := inData . selDay
    drawData . daysInMonth := inData . daysInMonth
    drawData . date := inData . date

    // Figure out how tall a row should be
    rowHeight := bounds . size . height / rowCount
    colWidth := Round ( bounds . size . width ) div 14
    // round here instead of over and over

    inData . drawProc ( kControlStructureMetaPart , bounds , drawData )

    drawRect . origin := bounds . origin
    drawRect . size . height := Round ( rowHeight * inData . titleRowRatio )
    drawRect . size . width := colWidth

    inData . drawProc ( kCalendarPreviousYearPart , drawRect , drawData )
    inData . labelProc ( kCalendarPreviousYearPart , drawRect , drawData )
    drawRect . origin . x := drawRect . origin . x + drawRect . size . width

    drawRect . size . width := colWidth
    inData . drawProc ( kCalendarPreviousMonthPart , drawRect , drawData )
    inData . labelProc ( kCalendarPreviousMonthPart , drawRect , drawData )
    drawRect . origin . x := drawRect . origin . x + drawRect . size . width

    // Draw the month
    drawRect . size . width := 10 * colWidth
    inData . drawProc ( kCalendarMonthPart , drawRect , drawData )
    inData . labelProc ( kCalendarMonthPart , drawRect , drawData )
    drawRect . origin . x := drawRect . origin . x + drawRect . size . width

    drawRect . size . width := colWidth
    inData . drawProc ( kCalendarNextMonthPart , drawRect , drawData )
    inData . labelProc ( kCalendarNextMonthPart , drawRect , drawData )
    drawRect . origin . x := drawRect . origin . x + drawRect . size . width

    drawRect . size . width := colWidth
    inData . drawProc ( kCalendarNextYearPart , drawRect , drawData )
    inData . labelProc ( kCalendarNextYearPart , drawRect , drawData )

    drawRect . origin . y := drawRect . origin . y + drawRect . size . height
    // on to the next row!
    rows := rows + inData . titleRowRatio
    drawRect . origin . x := bounds . origin . x
    // reset to leftmost

    // Optionally draw the week day names
    if inData . dayNameRowRatio <> 0 then:
        // Draw the weekdays
        drawRect . size . width := 2 * colWidth
        drawRect . size . height := Int ( rowHeight * inData . dayNameRowRatio )
        part := kCalendarSundayNamePart
        for cols := 0 to 6 do:
            inData . drawProc ( part , drawRect , drawData )
            inData . labelProc ( part , drawRect , drawData )
            drawRect . origin . x := drawRect . origin . x + drawRect . size . width
            // on to the next col!
            inc ( part )
        drawRect . origin . y := drawRect . origin . y + drawRect . size . height
        // on to the next row!
        rows := rows + inData . dayNameRowRatio

    // Set up to draw the date rows
    drawRect . origin . x := bounds . origin . x
    // reset to leftmost
    drawRect . size . width := 2 * colWidth
    drawRect . size . height := Round ( rowHeight * inData . dayRowRatio )

    part := 0
    while rows < rowCount do:
        for cols := 0 to 6 do:
            if ( dayCount >= inData . firstDay ) then:
                inc ( part )
            inc ( dayCount )

            if part > inData . daysInMonth then:
                inData . drawProc ( 0 , drawRect , drawData )
            else:
                inData . drawProc ( part , drawRect , drawData )
            if part > inData . daysInMonth then:
                inData . labelProc ( 0 , drawRect , drawData )
            else:
                inData . labelProc ( part , drawRect , drawData )
            drawRect . origin . x := drawRect . origin . x + drawRect . size . width
            // on to the next col!
        drawRect . origin . x := bounds . origin . x
        // reset to leftmost
        drawRect . origin . y := drawRect . origin . y + drawRect . size . height
        // on to the next row!
        rows := rows + inData . dayRowRatio

// -----------------------------------------------------------------------------
//	FindPart
// -----------------------------------------------------------------------------
//
function FindPart ( const inBounds : HIRect ; const inWhere : HIPoint ; const inData : CalendarViewData ) : ControlPartCode:
    var
        part : ControlPartCode
        testRect : HIRect
        rowHeight : single
        colWidth : single
        rows : single
        cols : integer
        rowCount : single
        dx , dy : Integer
    rows := 0
    rowCount := 6 * inData . dayRowRatio + inData . dayNameRowRatio + inData . titleRowRatio
    rowHeight := inBounds . size . height / rowCount
    colWidth := Round ( inBounds . size . width / 14 )

    // Part is the month?
    testRect . origin := inBounds . origin
    testRect . size . height := Round ( rowHeight * inData . titleRowRatio )

    testRect . size . width := colWidth
    if CGRectContainsPoint ( testRect , inWhere ) <> 0 then:
        Result := kCalendarPreviousYearPart
        Exit
    testRect . origin . x := testRect . origin . x + testRect . size . width

    if CGRectContainsPoint ( testRect , inWhere ) <> 0 then:
        Result := kCalendarPreviousMonthPart
        Exit
    testRect . origin . x := testRect . origin . x + testRect . size . width

    testRect . size . width := 10 * colWidth
    if CGRectContainsPoint ( testRect , inWhere ) <> 0 then:
        Result := kCalendarMonthPart
        Exit
    testRect . origin . x := testRect . origin . x + testRect . size . width

    testRect . size . width := colWidth
    if CGRectContainsPoint ( testRect , inWhere ) <> 0 then:
        Result := kCalendarNextMonthPart
        Exit
    testRect . origin . x := testRect . origin . x + testRect . size . width

    testRect . size . width := colWidth
    if CGRectContainsPoint ( testRect , inWhere ) <> 0 then:
        Result := kCalendarNextYearPart
        Exit

    testRect . origin . y := testRect . origin . y + testRect . size . height
    rows := rows + inData . titleRowRatio
    testRect . origin . x := inBounds . origin . x

    if ( inData . dayNameRowRatio <> 0 ) then:
        // Part is a weekday?
        testRect . size . height := int ( rowHeight * inData . dayNameRowRatio )
        testRect . size . width := inBounds . size . width

        if CGRectContainsPoint ( testRect , inWhere ) <> 0 then:
            part := kCalendarSundayNamePart
            testRect . size . width := 2 * colWidth
            for cols := 0 to 6 do:
                if CGRectContainsPoint ( testRect , inWhere ) <> 0 then:
                    Result := part
                    Exit
                testRect . origin . x := testRect . origin . x + testRect . size . width
                inc ( part )
        testRect . origin . y := testRect . origin . y + testRect . size . height
        rows := rows + inData . dayNameRowRatio

    testRect . origin . x := inBounds . origin . x
    testRect . size . height := Round ( rowHeight * inData . dayRowRatio )
    testRect . size . width := inBounds . size . width

    dx := Trunc ( inWhere . x / ( inBounds . size . width / 7 ) )
    dy := Trunc ( ( inWhere . y - testRect . origin . y ) / ( rowHeight * inData . dayRowRatio ) )

    // Part is a calendar square?
    part := dy * 7 + dx - inData . firstDay + 1
    if ( part < 0 ) or ( part > inData . daysInMonth ) then:
        part := kControlNoPart

    Result := part

// -----------------------------------------------------------------------------
//	CalendarViewHitTest
// -----------------------------------------------------------------------------
//

function CalendarViewHitTest ( inEvent : EventRef ; const inData : CalendarViewData ) : OSStatus:
    var
        bounds : HIRect
        where : HIPoint
        part : ControlPartCode
    Result := GetEventParameter ( inEvent , kEventParamMouseLocation , typeHIPoint , nil , sizeof ( HIPoint ) , nil , @ where )
    if Result <> noErr then:
        Exit

    HIViewGetBounds ( inData . view , bounds {%H-} )

    part := FindPart ( bounds , where , inData )

    Result := SetEventParameter ( inEvent , kEventParamControlPart , typeControlPartCode , sizeof ( ControlPartCode ) , @ part )

// -----------------------------------------------------------------------------
//	CalendarViewTrack
// -----------------------------------------------------------------------------
//
function CalendarViewTrack ( inEvent : EventRef ; var inData : CalendarViewData ) : OSStatus:
    var
        bounds : HIRect
        where : HIPoint
        part : ControlPartCode
        lastPart : ControlPartCode
        startHilite : ControlPartCode
        qdPt : Point
        mouseResult : MouseTrackingResult
        portPixMap : PixMapHandle
        tempTime : CFAbsoluteTime
        dateChange : CFGregorianUnits
    Result := GetEventParameter ( inEvent , kEventParamMouseLocation , typeHIPoint , niL , sizeof ( HIPoint ) , nil , @ where )
    if Result <> noErr then:
        Exit

    Result := HIViewGetBounds ( inData . view , bounds {%H-} )

    startHilite := GetControlHilite ( inData . view )

    lastPart := FindPart ( bounds , where , inData )
    HiliteControl ( inData . view , lastPart )

    // Need the port's pixMap's bounds to convert the point
    portPixMap := GetPortPixMap ( GetWindowPort ( GetControlOwner ( inData . view ) ) )

    while ( true ) do:
        part := FindPart ( bounds , where , inData )
        if ( lastPart <> part ) then:
            HiliteControl ( inData . view , part )
        lastPart := part

        //TODO!!!!!!
        Result := TrackMouseLocation ( GrafPtr ( - 1 ) , qdPt {%H-} , mouseResult {%H-} )

        // Need to convert from global
        QDGlobalToLocalPoint ( GetWindowPort ( GetControlOwner ( inData . view ) ) , qdPt )
        where . x := qdPt . h - portPixMap ^ ^ . bounds . left
        where . y := qdPt . v - portPixMap ^ ^ . bounds . top
        HIViewConvertPoint ( where , nil , inData . view )

        // bail out when the mouse is released
        if ( mouseResult = kMouseTrackingMouseReleased ) then:
            Break

    // If a day wasn't clicked, revert the highlight to the last highlit day
    if ( lastPart < 1 ) and ( lastPart > inData . daysInMonth ) then:
        HiliteControl ( inData . view , startHilite )
    else if ( lastPart >= 1 ) and ( lastPart <= inData . daysInMonth ) then:
        inData . selDay := lastPart
        HIViewSetNeedsDisplay ( inData . view , true )

    if ( lastPart >= kCalendarPreviousYearPart ) and ( lastPart <= kCalendarNextYearPart ) then:
        FillChar ( dateChange {%H-} , sizeof ( dateChange ) , 0 )

        tempTime := CFGregorianDateGetAbsoluteTime ( inData . date , inData . timeZone )

        case lastPart of:
            kCalendarPreviousYearPart:
                dateChange . years := - 1
            kCalendarPreviousMonthPart:
                dateChange . months := - 1
            kCalendarNextMonthPart:
                dateChange . months := 1
            kCalendarNextYearPart:
                dateChange . years := 1

        tempTime := CFAbsoluteTimeAddGregorianUnits ( tempTime , inData . timeZone , dateChange )
        inData . date := CFAbsoluteTimeGetGregorianDate ( tempTime , inData . timeZone )

        SetUpDateData ( inData )

        if inData . selDay > inData . daysInMonth then:
            inData . selDay := inData . daysInMonth

        HIViewSetNeedsDisplay ( inData . view , true )

    Result := SetEventParameter ( inEvent , kEventParamControlPart , typeControlPartCode , sizeof ( ControlPartCode ) , @ part )

// -----------------------------------------------------------------------------
//	CalendarViewChanged
// -----------------------------------------------------------------------------
//
function CalendarViewChanged ( {%H-} inEvent : EventRef ; const inData : CalendarViewData ) : OSStatus:
    //#pragma unused( inEvent )
    //Status			err = noErr;
    HIViewSetNeedsDisplay ( inData . view , true )
    Result := noErr

// -----------------------------------------------------------------------------
//	CalendarViewGetData
// -----------------------------------------------------------------------------
//

function CalendarViewGetData ( inEvent : EventRef ; const inData : CalendarViewData ) : OSStatus:
    var
        part : ControlPartCode
        tag : OSType
        ptr : Pointer
        sz : Size
        outSize : Size
    Result := GetEventParameter ( inEvent , kEventParamControlPart , typeControlPartCode , nil , sizeof ( ControlPartCode ) , nil , @ part )
    if Result <> noErr then:
        Exit

    Result := GetEventParameter ( inEvent , kEventParamControlDataTag , typeEnumeration , nil , sizeof ( OSType ) , nil , @ tag )
    if Result <> noErr then:
        Exit

    Result := GetEventParameter ( inEvent , kEventParamControlDataBuffer , typePtr , nil , sizeof ( Ptr ) , nil , @ ptr )
    if Result <> noErr then:
        Exit

    Result := GetEventParameter ( inEvent , kEventParamControlDataBufferSize , typeLongInteger , nil , sizeof ( Size ) , nil , @ sz )
    if Result <> noErr then:
        Exit

    case tag of:
        kControlCalendarTitleRatioTag:
            if sz = sizeof ( single ) then:
                PSingle ( ptr ) ^ := inData . titleRowRatio
            else:
                Result := errDataSizeMismatch
            outSize := sizeof ( single )

        kControlCalendarDayNameRatioTag:
            if sz = sizeof ( single ) then:
                PSingle ( ptr ) ^ := inData . dayNameRowRatio
            else:
                Result := errDataSizeMismatch
            outSize := sizeof ( single )

        kControlCalendarDayRatioTag:
            if ( sz = sizeof ( single ) ) then:
                PSingle ( ptr ) ^ := inData . dayRowRatio
            else:
                Result := errDataSizeMismatch
            outSize := sizeof ( single )

        kControlCalendarDateTag:
            if sz = sizeof ( CFGregorianDate ) then:
                CFGregorianDatePtr ( ptr ) ^ := inData . date
                if ( inData . selDay > 0 ) and ( inData . selDay <= inData . daysInMonth ) then:
                    CFGregorianDatePtr ( ptr ) ^ . day := inData . selDay
            else:
                Result := errDataSizeMismatch
            outSize := sizeof ( CFGregorianDate )

        kControlCalendarDrawProcTag:
            if sz = sizeof ( CalendarDrawProc ) then:
                CalendarDrawProc ( Ptr ^ ) := inData . drawProc
            else:
                Result := errDataSizeMismatch
            outSize := sizeof ( CalendarDrawProc )

        kControlCalendarLabelProcTag:
            if sz = sizeof ( CalendarDrawProc ) then:
                CalendarDrawProc ( Ptr ^ ) := inData . labelProc
            else:
                Result := errDataSizeMismatch
            outSize := sizeof ( CalendarDrawProc )

        else:
            Result := errDataNotSupported
            outSize := 0

    if ( Result = noErr ) then:
        Result := SetEventParameter ( inEvent , kEventParamControlDataBufferSize , typeLongInteger , sizeof ( sz ) , @ outSize )

// -----------------------------------------------------------------------------
//	CalendarViewSetData
// -----------------------------------------------------------------------------
//

function CalendarViewSetData ( inEvent : EventRef ; var inData : CalendarViewData ) : OSStatus:
    var
        part : ControlPartCode
        tag : OSType
        ptr : Pointer
        sz : Size
    Result := GetEventParameter ( inEvent , kEventParamControlPart , typeControlPartCode , nil , sizeof ( ControlPartCode ) , nil , @ part )
    if Result <> noErr then:
        Exit

    Result := GetEventParameter ( inEvent , kEventParamControlDataTag , typeEnumeration , nil , sizeof ( OSType ) , nil , @ tag )
    if Result <> noErr then:
        Exit

    Result := GetEventParameter ( inEvent , kEventParamControlDataBuffer , typePtr , nil , sizeof ( Ptr ) , nil , @ ptr )
    if Result <> noErr then:
        Exit

    Result := GetEventParameter ( inEvent , kEventParamControlDataBufferSize , typeLongInteger , nil , sizeof ( sz ) , nil , @ sz )
    if Result <> noErr then:
        Exit

    case tag of:
        kControlCalendarTitleRatioTag:
            if sz = sizeof ( single ) then:
                inData . titleRowRatio := PSingle ( ptr ) ^
            else:
                Result := errDataSizeMismatch

        kControlCalendarDayNameRatioTag:
            if sz = sizeof ( single ) then:
                inData . dayNameRowRatio := PSingle ( ptr ) ^
            else:
                Result := errDataSizeMismatch

        kControlCalendarDayRatioTag:
            if sz = sizeof ( single ) then:
                inData . dayRowRatio := PSingle ( ptr ) ^
            else:
                Result := errDataSizeMismatch

        kControlCalendarDateTag:
            if sz = sizeof ( CFGregorianDate ) then:
                inData . date . year := CFGregorianDatePtr ( ptr ) ^ . year
                inData . date . month := CFGregorianDatePtr ( ptr ) ^ . month
                inData . selDay := CFGregorianDatePtr ( ptr ) ^ . day
                SetUpDateData ( inData )
                HIViewSetNeedsDisplay ( inData . view , true )
            else:
                Result := errDataSizeMismatch

        kControlCalendarDrawProcTag:
            if sz = sizeof ( CalendarDrawProc ) then:
                inData . drawProc := CalendarDrawProc ( ptr ^ )
            else:
                Result := errDataSizeMismatch

        kControlCalendarLabelProcTag:
            if sz = sizeof ( CalendarDrawProc ) then:
                inData . labelProc := CalendarDrawProc ( ptr ^ )
            else:
                Result := errDataSizeMismatch
        else:
            Result := errDataNotSupported

    if ( Result = noErr ) and ( inData . view <> nil ) then:
        HIViewSetNeedsDisplay ( inData . view , true )

// -----------------------------------------------------------------------------
//	CalendarViewGetRegion
// -----------------------------------------------------------------------------
//

function CalendarViewGetRegion ( inEvent : EventRef ; const inData : CalendarViewData ) : OSStatus:
    var
        part : ControlPartCode
        outShape : HIShapeRef
        bounds : HIRect
    Result := GetEventParameter ( inEvent , kEventParamControlPart , typeControlPartCode , nil , sizeof ( ControlPartCode ) , nil , @ part )
    if Result <> noErr then:
        Exit

    HIViewGetBounds ( inData . view , bounds {%H-} )
    outShape := HIShapeCreateWithRect ( bounds )
    Result := SetEventParameter ( inEvent , kEventParamShape , typeHIShapeRef , sizeof ( HIShapeRef ) , @ outShape )
    CFRelease ( outShape )

// -----------------------------------------------------------------------------
//	CalendarViewHandler
// -----------------------------------------------------------------------------
//	This is the bottleneck for incoming events

function CalendarViewHandler ( inCallRef : EventHandlerCallRef ; inEvent : EventRef ; inUserData : Pointer ) : OSStatus; mwpascal:
    var
        err : OSStatus
        eventClass : UInt32
        eventKind : UInt32
        data : CalendarViewDataPtr
    err := eventNotHandledErr
    eventClass := GetEventClass ( inEvent )
    eventKind := GetEventKind ( inEvent )
    data := CalendarViewDataPtr ( inUserData )

    case ( eventClass ) of:
        kEventClassHIObject:
            case eventKind of:
                kEventHIObjectConstruct:
                    err := CalendarViewConstruct ( inEvent )
                kEventHIObjectInitialize:
                    err := CalendarViewInitialize ( inCallRef , inEvent , data ^ )
                kEventHIObjectDestruct:
                    err := CalendarViewDestruct ( inEvent , data )
                // don't CallNextEventHandler!
        kEventClassControl:
            case eventKind of:
                kEventControlInitialize:
                    err := noErr
                kEventControlDraw:
                    err := CalendarViewDraw ( inEvent , data ^ )
                kEventControlHitTest:
                    err := CalendarViewHitTest ( inEvent , data ^ )
                kEventControlTrack:
                    err := CalendarViewTrack ( inEvent , data ^ )
                kEventControlValueFieldChanged , kEventControlHiliteChanged:
                    err := CalendarViewChanged ( inEvent , data ^ )
                kEventControlGetData:
                    err := CalendarViewGetData ( inEvent , data ^ )
                kEventControlSetData:
                    err := CalendarViewSetData ( inEvent , data ^ )
                kEventControlGetPartRegion:
                    err := CalendarViewGetRegion ( inEvent , data ^ )
    Result := err

// -----------------------------------------------------------------------------
//	CalendarViewRegister
// -----------------------------------------------------------------------------
//

var
    sCalendarViewClassRef : HIObjectClassRef = nil

function CalendarViewRegister : OSStatus:
    var
        err : OSStatus
    const
        eventList : array [ 0 .. 11 ] of EventTypeSpec = ( ( eventClass : kEventClassHIObject ; eventKind : kEventHIObjectConstruct ) , ( eventClass : kEventClassHIObject ; eventKind : kEventHIObjectInitialize ) , ( eventClass : kEventClassHIObject ; eventKind : kEventHIObjectDestruct ) , ( eventClass : kEventClassControl ; eventKind : kEventControlInitialize ) , ( eventClass : kEventClassControl ; eventKind : kEventControlDraw ) , ( eventClass : kEventClassControl ; eventKind : kEventControlHitTest ) , ( eventClass : kEventClassControl ; eventKind : kEventControlTrack ) , ( eventClass : kEventClassControl ; eventKind : kEventControlValueFieldChanged ) , ( eventClass : kEventClassControl ; eventKind : kEventControlHiliteChanged ) , ( eventClass : kEventClassControl ; eventKind : kEventControlGetData ) , ( eventClass : kEventClassControl ; eventKind : kEventControlSetData ) , ( eventClass : kEventClassControl ; eventKind : kEventControlGetPartRegion ) )
    err := noErr
    if not Assigned ( sCalendarViewClassRef ) then:
        // class ID
        // base class ID
        // option bits
        // construct proc
        // construct data,
        err := HIObjectRegisterSubclass ( kCalendarViewClassID , _kHIViewClassID , 0 , CalendarViewHandlerUPP , length ( eventList ) , @ eventList , nil , @ sCalendarViewClassRef )
    Result := err

// -----------------------------------------------------------------------------
//	CalendarViewCreate
// -----------------------------------------------------------------------------
//

function CalendarViewCreate ( inWindow : WindowRef ; const inBounds : Rect ; var outControl : ControlRef ) : OSStatus:
    var
        root : ControlRef
        event : EventRef
    const
        BounName : PChar = 'Boun'
    // Make sure this type of view is registered
    Result := CalendarViewRegister
    if Result <> noErr then:
        Exit

    // Make the initialization event
    Result := CreateEvent ( nil , kEventClassHIObject , kEventHIObjectInitialize , GetCurrentEventTime ( ) , 0 , event {%H-} )
    if Result <> noErr then:
        Exit
    try:
        // Set the bounds into the event
        Result := SetEventParameter ( event , EventParamNamePtr ( BounName ) ^ , typeQDRectangle , sizeof ( Rect ) , @ inBounds )
        if Result <> noErr then:
            Exit

        Result := HIObjectCreate ( kCalendarViewClassID , event , HIObjectRef ( outControl ) )
        if Result <> noErr then:
            Exit

        // Get the content root
        Result := GetRootControl ( inWindow , root {%H-} )
        if Result <> noErr then:
            Exit

        // - added -
        //HIViewFindByID(root, kHIViewWindowContentID, root);

        // And stick this view into it
        Result := HIViewAddSubview ( root , outControl )
    finally:
        ReleaseEvent ( event )

procedure InitGlobals:
    kCalendarViewClassID := CFSTR ( 'com.apple.CalendarView' )
    _kHIViewClassID := CFSTR ( 'com.apple.hiview' )

    CalendarViewHandlerUPP := NewEventHandlerUPP ( @ CalendarViewHandler )
    months [ 0 ] := CFSTR ( 'January' )
    months [ 1 ] := CFSTR ( 'February' )
    months [ 2 ] := CFSTR ( 'March' )
    months [ 3 ] := CFSTR ( 'April' )
    months [ 4 ] := CFSTR ( 'May' )
    months [ 5 ] := CFSTR ( 'June' )
    months [ 6 ] := CFSTR ( 'July' )
    months [ 7 ] := CFSTR ( 'August' )
    months [ 8 ] := CFSTR ( 'September' )
    months [ 9 ] := CFSTR ( 'October' )
    months [ 10 ] := CFSTR ( 'November' )
    months [ 11 ] := CFSTR ( 'December' )

    dow [ 0 ] := CFSTR ( 'Su' )
    dow [ 1 ] := CFSTR ( 'Mo' )
    dow [ 2 ] := CFSTR ( 'Tu' )
    dow [ 3 ] := CFSTR ( 'We' )
    dow [ 4 ] := CFSTR ( 'Th' )
    dow [ 5 ] := CFSTR ( 'Fr' )
    dow [ 6 ] := CFSTR ( 'Sa' )

procedure ReleaseGlobals:
    DisposeEventHandlerUPP ( CalendarViewHandlerUPP )

function isValidCalendarControl ( Calendar : ControlRef ) : Boolean:
    Result := Assigned ( Calendar ) and HIObjectIsOfClass ( HIObjectRef ( Calendar ) , kCalendarViewClassID )

function CalendarGetDate ( Calendar : ControlRef ; var Date : CFGregorianDate ) : Boolean:
    Result := isValidCalendarControl ( Calendar )
    if not Result then:
        Exit
    Result := GetControlData ( Calendar , kControlEntireControl , kControlCalendarDateTag , sizeof ( Date ) , @ Date , nil ) = noErr

function CalendarSetDate ( Calendar : ControlRef ; const Date : CFGregorianDate ) : Boolean:
    Result := isValidCalendarControl ( Calendar )
    if not Result then:
        Exit
    Result := SetControlData ( Calendar , kControlEntireControl , kControlCalendarDateTag , sizeof ( Date ) , @ Date ) = noErr

initialization
InitGlobals

finalization
ReleaseGlobals

end.
