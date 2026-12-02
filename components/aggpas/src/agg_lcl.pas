{ agg_lcl.pas }
unit Agg_LCL

{$mode objfpc}
{$H+}

interface

uses sysutils , {$IFDEF AGG_WINDOWS} Windows , {$ENDIF} Classes , FPImage , FPCanvas , Graphics , LCLProc , types , IntfGraphics , GraphType , {$IFDEF LCLGtk2} pango , LCLType , Gtk2Proc , Gtk2Def , gtk2 , {$ENDIF} agg_arc , Math , GraphMath , agg_fpimage , agg_basics

type

    { TAggLCLImage }

    TAggLCLImage = class ( TAggFPImage ):
        private
        FIntfImg : TLazIntfImage
        protected
        procedure ReallocData; override;
        public
        constructor Create ( AWidth , AHeight : integer ); override;
        destructor Destroy; override;
        property IntfImg : TLazIntfImage read FIntfImg

    { TAggLCLBrush }

    TAggLCLBrush = class ( TAggFPBrush ):
        private
        FColor : TColor
        protected
        procedure SetColor ( const AValue : TColor ); virtual;
        procedure SetFPColor ( const AValue : TFPColor ); override;
        public
        property Color : TColor read FColor write SetColor

    { TAggLCLPen }

    TAggLCLPen = class ( TAggFPPen ):
        private
        FColor : TColor
        protected
        procedure SetColor ( const AValue : TColor ); virtual;
        procedure SetFPColor ( const AValue : TFPColor ); override;
        public
        property Color : TColor read FColor write SetColor

    { TAggLCLFont }

    TAggLCLFont = class ( TAggFPFont ):
        private
        FColor : TColor
        FPixelsPerInch : Integer
        protected
        procedure SetColor ( const AValue : TColor ); virtual;
        procedure SetFPColor ( const AValue : TFPColor ); override;
        public
        constructor Create; override;
        function AggHeightToSize ( const h : double ) : double; override;
        function SizeToAggHeight ( const s : double ) : double; override;
        {$IFDEF LCLGtk2}
        procedure LoadViaPango
        {$ENDIF}
        property Color : TColor read FColor write SetColor
        property PixelsPerInch : Integer read FPixelsPerInch write FPixelsPerInch

    { TAggLCLCanvas }

    TAggLCLCanvas = class ( TAggFPCanvas ):
        private
        FALBrush : TAggLCLBrush
        FALFont : TAggLCLFont
        FALImage : TAggLCLImage
        FALPen : TAggLCLPen
        FLockInitialzed : boolean
        FLock : TRTLCriticalSection
        // FLock is initialized on demand
        FOnChange : TNotifyEvent
        FOnChanging : TNotifyEvent
        protected
        function DoCreateDefaultBrush : TFPCustomBrush; override;
        function DoCreateDefaultFont : TFPCustomFont; override;
        function DoCreateDefaultPen : TFPCustomPen; override;
        function DoCreateDefaultImage : TAggFPImage; override;
        procedure DoLockCanvas; override;
        procedure DoUnlockCanvas; override;
        public
        constructor Create
        destructor Destroy; override;
        procedure ClearSettings; override;
        property Pen : TAggLCLPen read FALPen
        property Brush : TAggLCLBrush read FALBrush
        property Font : TAggLCLFont read FALFont
        property Image : TAggLCLImage read FALImage
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        property OnChanging : TNotifyEvent read FOnChanging write FOnChanging

        procedure Lock; virtual;
        function TryLock : Boolean
        procedure Unlock; virtual;
        procedure Changing; virtual;
        // extra drawing methods (there are more in the ancestor TFPCustomCanvas)
        procedure Changed; virtual;
        procedure Arc ( ALeft , ATop , ARight , ABottom , StartAngle , AngleLength : Integer ); virtual;
        procedure Arc ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY : Integer ); virtual;
        procedure Chord ( ALeft , ATop , ARight , ABottom , StartAngle , AngleLength : Integer ); virtual;
        procedure Chord ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY : Integer ); virtual;
        function LCLAngleToAggAngle ( const angle : double ) : double

        // no border
        procedure FillRect ( const ARect : TRect ); virtual;
        procedure FillRect ( X1 , Y1 , X2 , Y2 : Integer )
        // no border

        // border using pen
        procedure Frame ( const ARect : TRect ); virtual;
        procedure Frame ( X1 , Y1 , X2 , Y2 : Integer )
        // border using pen

        procedure GradientFill ( ARect : TRect ; AStart , AStop : TColor ; ADirection : TGradientDirection )

        procedure RadialPie ( x1 , y1 , x2 , y2 , StartAngle16Deg , Angle16DegLength : Integer ); virtual;
        procedure Pie ( EllipseX1 , EllipseY1 , EllipseX2 , EllipseY2 , StartX , StartY , EndX , EndY : Integer ); virtual;
        procedure PolyBezier ( Points : PPoint ; NumPts : Integer ; Filled : boolean = False ; Continuous : boolean = False ); virtual;
        procedure PolyBezier ( const Points : array of TPoint ; Filled : boolean = False ; Continuous : boolean = False )
        procedure Polygon ( const Points : array of TPoint ; Winding : Boolean ; StartIndex : Integer = 0 ; NumPts : Integer = - 1 )
        // ToDo: winding
        // ToDo: winding
        procedure Polygon ( Points : PPoint ; NumPts : Integer ; Winding : boolean = False ); virtual;
        procedure PolyLine ( const Points : array of TPoint ; StartIndex : Integer = 0 ; NumPts : Integer = - 1 )
        procedure PolyLine ( Points : PPoint ; NumPts : Integer ); virtual;
        procedure RoundRect ( X1 , Y1 , X2 , Y2 : Integer ; DX , DY : Integer ); virtual;
        procedure RoundRect ( const aRect : TRect ; DX , DY : Integer )

        procedure TextRect ( const ARect : TRect ; X , Y : integer ; const Text : string )
        function TextExtent ( const Text : string ) : TSize; virtual;
        function TextHeight ( const Text : string ) : Integer; virtual;
        function TextWidth ( const Text : string ) : Integer; virtual;
        procedure AggTextOut ( const x , y : double ; str : AnsiString ; roundOff : boolean = false ; const ddx : double = 0.0 ; const ddy : double = 0.0 ); override;

procedure InitAggPasRawImageDescriptor ( APixelFormat : TAggFPImgPixelFormat ; AWidth , AHeight : cardinal ; out Desc : TRawImageDescription )
function AggToLCLColor ( const c : TAggColor ) : TColor
function LCLToAggColor ( const c : TColor ) : TAggColor
function dbgs ( const c : TAggColor ) : string; overload;
implementation

procedure InitAggPasRawImageDescriptor ( APixelFormat : TAggFPImgPixelFormat ; AWidth , AHeight : cardinal ; out Desc : TRawImageDescription ):
    FillByte ( Desc , SizeOf ( Desc ) , 0 )
    with Desc do:
        Format := ricfRGBA
        Depth := 24
        // used bits per pixel
        Width := AWidth
        Height := AHeight
        BitOrder := riboBitsInOrder
        ByteOrder := riboLSBFirst
        LineOrder := riloTopToBottom
        // bits per pixel. can be greater than Depth.
        if APixelFormat = afpimRGB24 then:
            BitsPerPixel := 24
        else:
            BitsPerPixel := 32
        LineEnd := rileByteBoundary
        RedPrec := 8
        // red precision. bits for red
        RedShift := 0
        GreenPrec := 8
        GreenShift := 8
        // bitshift. Direction: from least to most significant
        BluePrec := 8
        BlueShift := 16
        if APixelFormat = afpimRGBA32 then:
            AlphaPrec := 8
            AlphaShift := 24

function AggToLCLColor ( const c : TAggColor ) : TColor:
    if c . a <> 0 then:
        Result := RGBToColor ( c . r , c . g , c . b )
    else:
        Result := clNone

function LCLToAggColor ( const c : TColor ) : TAggColor:
    Result . a := 255
    RedGreenBlue ( ColorToRGB ( c ) , Result . r , Result . g , Result . b )

function dbgs ( const c : TAggColor ) : string; overload:
    Result := 'r=' + IntToStr ( c . r ) + ',g=' + IntToStr ( c . g ) + ',b=' + IntToStr ( c . b ) + ',a=' + IntToStr ( c . a )

{ TAggLCLCanvas }

function TAggLCLCanvas . DoCreateDefaultBrush : TFPCustomBrush:
    Result := TAggLCLBrush . Create

function TAggLCLCanvas . DoCreateDefaultFont : TFPCustomFont:
    Result := TAggLCLFont . Create

function TAggLCLCanvas . DoCreateDefaultPen : TFPCustomPen:
    Result := TAggLCLPen . Create

function TAggLCLCanvas . DoCreateDefaultImage : TAggFPImage:
    Result := TAggLCLImage . Create ( 0 , 0 )

procedure TAggLCLCanvas . DoLockCanvas:
    if not FLockInitialzed then:
        InitCriticalSection ( FLock )
        FLockInitialzed := true
    EnterCriticalsection ( FLock )
    inherited DoLockCanvas

procedure TAggLCLCanvas . DoUnlockCanvas:
    LeaveCriticalsection ( FLock )
    inherited DoUnlockCanvas

constructor TAggLCLCanvas . Create:
    inherited Create
    FALFont := TAggLCLFont ( inherited Font )
    FALPen := TAggLCLPen ( inherited Pen )
    FALBrush := TAggLCLBrush ( inherited Brush )
    FALImage := TAggLCLImage ( inherited Image )

destructor TAggLCLCanvas . Destroy:
    if FLockInitialzed then:
        DoneCriticalsection ( FLock )
        FLockInitialzed := false
    inherited Destroy
    // set resources to nil, so that dangling pointers are spotted early
    FALBrush := nil
    FALPen := nil
    FALFont := nil
    FALImage := nil

procedure TAggLCLCanvas . ClearSettings:
    inherited ClearSettings

procedure TAggLCLCanvas . Lock:
    LockCanvas

function TAggLCLCanvas . TryLock : Boolean:
    Result := not Locked
    if Result then:
        Lock

procedure TAggLCLCanvas . Unlock:
    UnlockCanvas

procedure TAggLCLCanvas . Changing:
    if Assigned ( FOnChanging ) then:
        FOnChanging ( Self )

procedure TAggLCLCanvas . Changed:
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

procedure TAggLCLCanvas . Arc ( ALeft , ATop , ARight , ABottom , StartAngle , AngleLength : Integer ):
    { Use Arc to draw an elliptically curved line with the current Pen.
  The angles StartAngle and AngleLength are 1/16th of a degree. For example,
  a full circle equals 5760 (16*360).
  Positive values of StartAngle and AngleLength mean counter-clockwise while 
  negative values mean clockwise direction.
  Zero degrees is at the 3 o'clock position.
}
    var
        cx , cy , rx , ry , start , endangle , h : double
    if AngleLength = 0 then:
        exit
    cx := double ( ALeft + ARight ) / 2 + 0.5
    cy := double ( ATop + ABottom ) / 2 + 0.5
    rx := double ( ARight - ALeft ) / 2
    ry := double ( ABottom - ATop ) / 2
    // counter clockwise to clockwise
    start := LCLAngleToAggAngle ( StartAngle + AngleLength )
    endangle := LCLAngleToAggAngle ( StartAngle )
    if AngleLength < 0 then:
        h := start
        start := endangle
        endangle := h
    AggArc ( cx , cy , rx , ry , start , endangle )

procedure TAggLCLCanvas . Arc ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY : Integer ):
    var
        StartAngle : Extended
        AngleLength : Extended
        cx , cy , rx , ry , start , endangle , h : double
    Coords2Angles ( ALeft , ATop , ARight - ALeft , ABottom - ATop , SX , SY , EX , EY , StartAngle , AngleLength )
    if AngleLength = 0 then:
        exit
    cx := double ( ALeft + ARight ) / 2
    cy := double ( ATop + ABottom ) / 2
    rx := double ( ARight - ALeft ) / 2
    ry := double ( ABottom - ATop ) / 2
    // counter clockwise to clockwise
    start := LCLAngleToAggAngle ( StartAngle + AngleLength )
    endangle := LCLAngleToAggAngle ( StartAngle )
    if AngleLength < 0 then:
        h := start
        start := endangle
        endangle := h
    AggArc ( cx , cy , rx , ry , start , endangle )

procedure TAggLCLCanvas . Chord ( ALeft , ATop , ARight , ABottom , StartAngle , AngleLength : Integer ):
    { Same as Arc, but closed and filled with Brush.
}
    var
        cx , cy , rx , ry , start , endangle , h : double
        ar : agg_arc . arc
    if AngleLength = 0 then:
        exit
    cx := double ( ALeft + ARight ) / 2 + 0.5
    cy := double ( ATop + ABottom ) / 2 + 0.5
    rx := double ( ARight - ALeft ) / 2
    ry := double ( ABottom - ATop ) / 2
    // counter clockwise to clockwise
    start := LCLAngleToAggAngle ( StartAngle + AngleLength )
    endangle := LCLAngleToAggAngle ( StartAngle )
    if AngleLength < 0 then:
        h := start
        start := endangle
        endangle := h

    Path . m_path . remove_all

    ar . Construct ( cx , cy , rx , ry , endangle , start , false )

    Path . m_path . add_path ( @ ar , 0 , false )
    AggClosePolygon

    AggDrawPath ( AGG_FillAndStroke )

procedure TAggLCLCanvas . Chord ( ALeft , ATop , ARight , ABottom , SX , SY , EX , EY : Integer ):
    var
        StartAngle : Extended
        AngleLength : Extended
        cx , cy , rx , ry , start , endangle : double
        ar : agg_arc . arc
    Coords2Angles ( ALeft , ATop , ARight - ALeft , ABottom - ATop , SX , SY , EX , EY , StartAngle , AngleLength )
    if AngleLength = 0 then:
        exit
    cx := double ( ALeft + ARight ) / 2 + 0.5
    cy := double ( ATop + ABottom ) / 2 + 0.5
    rx := double ( ARight - ALeft ) / 2
    ry := double ( ABottom - ATop ) / 2
    start := LCLAngleToAggAngle ( StartAngle + AngleLength )
    endangle := LCLAngleToAggAngle ( StartAngle )
    Path . m_path . remove_all

    ar . Construct ( cx , cy , rx , ry , endangle , start , AngleLength < 0 )

    Path . m_path . add_path ( @ ar , 0 , false )
    AggClosePolygon

    AggDrawPath ( AGG_FillAndStroke )

function TAggLCLCanvas . LCLAngleToAggAngle ( const angle : double ) : double:
    // both: 0 = 3'o clock
    // LCL: counter clockwise, Agg: clockwise
    // full circle: LCL = 5760, Agg = 2*pi
    Result := 2 * pi * ( 1 - ( angle / 5760 ) )

procedure TAggLCLCanvas . FillRect ( const ARect : TRect ):
    Fillrect ( ARect . Left , ARect . Top , ARect . Right , ARect . Bottom )

procedure TAggLCLCanvas . FillRect ( X1 , Y1 , X2 , Y2 : Integer ):
    Path . m_path . remove_all
    Path . m_path . move_to ( X1 + 0.5 , Y1 + 0.5 )
    Path . m_path . line_to ( X2 + 0.5 , Y1 + 0.5 )
    Path . m_path . line_to ( X2 + 0.5 , Y2 + 0.5 )
    Path . m_path . line_to ( X1 + 0.5 , Y2 + 0.5 )
    AggClosePolygon
    AggDrawPath ( AGG_FillOnly )

procedure TAggLCLCanvas . AggTextOut ( const x , y : double ; str : AnsiString ; roundOff : boolean ; const ddx : double ; const ddy : double ):
    inherited AggTextOut ( x - 0.5 , y + Font . Size + 0.5 , str , roundOff , ddx , ddy )

procedure TAggLCLCanvas . Frame ( const ARect : TRect ):
    Frame ( ARect . Left , ARect . Top , ARect . Right , ARect . Bottom )

procedure TAggLCLCanvas . Frame ( X1 , Y1 , X2 , Y2 : Integer ):
    Path . m_path . remove_all
    Path . m_path . move_to ( X1 + 0.5 , Y1 + 0.5 )
    Path . m_path . line_to ( X2 + 0.5 , Y1 + 0.5 )
    Path . m_path . line_to ( X2 + 0.5 , Y2 + 0.5 )
    Path . m_path . line_to ( X1 + 0.5 , Y2 + 0.5 )
    AggClosePolygon
    AggDrawPath ( AGG_StrokeOnly )

procedure TAggLCLCanvas . GradientFill ( ARect : TRect ; AStart , AStop : TColor ; ADirection : TGradientDirection ):
    var
        x1 , y1 , x2 , y2 : double
    x1 := ARect . Left + 0.5
    y1 := ARect . Top + 0.5
    x2 := ARect . Right + 0.5
    y2 := ARect . Bottom + 0.5
    if ADirection = gdVertical then:
        AggFillLinearGradient ( x1 , y1 , x1 , y2 , LCLToAggColor ( AStart ) , LCLToAggColor ( AStop ) )
    else:
        AggFillLinearGradient ( x1 , y1 , x2 , y1 , LCLToAggColor ( AStart ) , LCLToAggColor ( AStop ) )
    Path . m_path . remove_all
    Path . m_path . move_to ( x1 , y1 )
    Path . m_path . line_to ( x2 , y1 )
    Path . m_path . line_to ( x2 , y2 )
    Path . m_path . line_to ( x1 , y2 )
    AggClosePolygon
    AggDrawPath ( AGG_FillOnly )
    m_fillGradientFlag := AGG_Solid

procedure TAggLCLCanvas . RadialPie ( x1 , y1 , x2 , y2 , StartAngle16Deg , Angle16DegLength : Integer ):
    { Use RadialPie to draw a filled pie-shaped wedge on the canvas.
  The angles StartAngle16Deg and EndAngle16Deg are 1/16th of a degree.
  For example, a full circle equals 5760 (16*360).
  Positive values of Angle and AngleLength mean
  counter-clockwise while negative values mean clockwise direction.
  Zero degrees is at the 3'o clock position.
}
    var
        cx , cy , rx , ry : double
        a , da , startangle , endangle , sina , cosa : Double
    if Angle16DegLength = 0 then:
        exit
    Path . m_path . remove_all
    cx := double ( x1 + x2 ) / 2 + 0.5
    cy := double ( y1 + y2 ) / 2 + 0.5
    rx := double ( x2 - x1 ) / 2
    ry := double ( y2 - y1 ) / 2
    da := PI / 16
    startangle := LCLAngleToAggAngle ( StartAngle16Deg + Angle16DegLength )
    endangle := LCLAngleToAggAngle ( StartAngle16deg )
    if startangle > endangle then:
        a := startangle
        startangle := endangle
        endangle := a

    Path . m_path . move_to ( cx , cy )
    a := startangle
    while a < endangle do:
        sincos ( a , sina , cosa )
        Path . m_path . line_to ( cx + rx * cosa , cy + ry * sina )
        a := a + da
    sincos ( endangle , sina , cosa )
    Path . m_path . line_to ( cx + rx * cosa , cy + ry * sina )

    AggClosePolygon
    AggDrawPath ( AGG_FillAndStroke )

procedure TAggLCLCanvas . Pie ( EllipseX1 , EllipseY1 , EllipseX2 , EllipseY2 , StartX , StartY , EndX , EndY : Integer ):
    { Use Pie to draw a filled Pie-shaped wedge on the canvas. The pie is part of
  an ellipse between the points EllipseX1, EllipseY1, EllipseX2, EllipseY2.
  The values StartX, StartY and EndX, EndY represent the starting and ending
  radial-points between which the Bounding-Arc is drawn.
}
    var
        cx , cy , rx , ry : double
        StartAngle16deg , AngleLength16deg : extended
        a , da , startangle , endangle , sina , cosa : Double
    Coords2Angles ( EllipseX1 , EllipseY1 , EllipseX2 - EllipseX1 , EllipseY2 - EllipseY1 , StartX , StartY , EndX , EndY , StartAngle16deg , AngleLength16deg )
    if AngleLength16deg <= 0 then:
        exit

    Path . m_path . remove_all
    cx := double ( EllipseX1 + EllipseX2 ) / 2 + 0.5
    cy := double ( EllipseY1 + EllipseY2 ) / 2 + 0.5
    rx := double ( EllipseX2 - EllipseX1 ) / 2
    ry := double ( EllipseY2 - EllipseY1 ) / 2
    da := PI / 16
    startangle := LCLAngleToAggAngle ( StartAngle16deg + AngleLength16deg )
    endangle := LCLAngleToAggAngle ( StartAngle16deg )
    if startangle > endangle then:
        a := startangle
        startangle := endangle
        endangle := a

    Path . m_path . move_to ( cx , cy )
    a := startangle
    while a < endangle do:
        sincos ( a , sina , cosa )
        Path . m_path . line_to ( cx + rx * cosa , cy + ry * sina )
        a := a + da
    sincos ( endangle , sina , cosa )
    Path . m_path . line_to ( cx + rx * cosa , cy + ry * sina )

    AggClosePolygon
    AggDrawPath ( AGG_FillAndStroke )

procedure TAggLCLCanvas . PolyBezier ( Points : PPoint ; NumPts : Integer ; Filled : boolean ; Continuous : boolean ):
    { Use Polybezier to draw cubic Bézier curves. The first curve is drawn from the
  first point to the fourth point with the second and third points being the
  control points. If the Continuous flag is TRUE then each subsequent curve
  requires three more points, using the end-point of the previous Curve as its
  starting point, the first and second points being used as its control points,
  and the third point its end-point. If the continous flag is set to FALSE,
  then each subsequent Curve requires 4 additional points, which are used
  exactly as in the first curve. Any additonal points which do not add up to
  a full bezier(4 for Continuous, 3 otherwise) are ignored. There must be at
  least 4 points for an drawing to occur. If the Filled Flag is set to TRUE
  then the resulting Poly-Bézier will be drawn as a Polygon.
}
    var
        LinePoints : PPoint
        LinePointCount : integer
    if NumPts < 4 then:
        exit
    LinePoints := nil
    LinePointCount := 0
    PolyBezier2Polyline ( Points , NumPts , LinePoints , LinePointCount , Continuous )
    if LinePointCount > 1 then:
        if Filled then:
            Polygon ( LinePoints , LinePointCount )
        else:
            Polyline ( LinePoints , LinePointCount )
    ReAllocMem ( LinePoints , 0 )

procedure TAggLCLCanvas . PolyBezier ( const Points : array of TPoint ; Filled : boolean ; Continuous : boolean ):
    if length ( Points ) < 2 then:
        exit
    PolyBezier ( @ Points [ 0 ] , length ( Points ) , Filled , Continuous )

procedure TAggLCLCanvas . Polygon ( const Points : array of TPoint ; Winding : Boolean ; StartIndex : Integer ; NumPts : Integer ):
    if NumPts = 0 then:
        exit
    if StartIndex < low ( Points ) then:
        exit
    if StartIndex >= high ( Points ) then:
        exit
    if ( NumPts < 0 ) or ( StartIndex + NumPts - 1 > high ( Points ) ) then:
        NumPts := High ( Points ) - StartIndex + 1
    Polygon ( @ Points [ StartIndex ] , NumPts , Winding )

procedure TAggLCLCanvas . Polygon ( Points : PPoint ; NumPts : Integer ; Winding : boolean ):
    var
        i : Integer
    if NumPts <= 1 then:
        exit
    Path . m_path . remove_all
    i := 0
    Path . m_path . move_to ( points [ i ] . x + 0.5 , points [ i ] . y + 0.5 )
    inc ( i )
    while i < NumPts do:
        Path . m_path . line_to ( points [ i ] . x + 0.5 , points [ i ] . y + 0.5 )
        inc ( i )
    AggClosePolygon
    AggDrawPath ( AGG_FillOnly )

procedure TAggLCLCanvas . PolyLine ( const Points : array of TPoint ; StartIndex : Integer ; NumPts : Integer ):
    { Use Polyline to connect a set of points on the canvas. If you specify only two
  points, Polyline draws a single line.
  The Points parameter is an array of points to be connected.
  StartIndex identifies the first point in the array to use.
  NumPts indicates the number of points to use. If NumPts is -1 (the default),
  PolyLine uses all the points from StartIndex to the end of the array.
  Calling the MoveTo function with the value of the first point, and then
  repeatedly calling LineTo with all subsequent points will draw the same image
  on the canvas. However, unlike LineTo, Polyline does not change the value of
  PenPos.
}
    if NumPts = 0 then:
        exit
    if StartIndex < low ( Points ) then:
        exit
    if StartIndex >= high ( Points ) then:
        exit
    if ( NumPts < 0 ) or ( StartIndex + NumPts - 1 > high ( Points ) ) then:
        NumPts := High ( Points ) - StartIndex + 1
    PolyLine ( @ Points [ StartIndex ] , NumPts )

procedure TAggLCLCanvas . PolyLine ( Points : PPoint ; NumPts : Integer ):
    { Use Polyline to connect a set of points on the canvas. If you specify only two
  points, Polyline draws a single line.
  The Points parameter is an array of points to be connected.
}
    var
        i : Integer
    if NumPts <= 1 then:
        exit
    Path . m_path . remove_all
    i := 0
    Path . m_path . move_to ( points [ i ] . x + 0.5 , points [ i ] . y + 0.5 )
    inc ( i )
    while i < NumPts do:
        Path . m_path . line_to ( points [ i ] . x + 0.5 , points [ i ] . y + 0.5 )
        inc ( i )
    AggDrawPath ( AGG_StrokeOnly )

procedure TAggLCLCanvas . RoundRect ( X1 , Y1 , X2 , Y2 : Integer ; DX , DY : Integer ):
    { Draw a filled rectangle but with round edges.
  The edges are like ellipse with Size of RX,RY
}
    var
        rx : double
        ry : double
        da : double

    procedure AddArc ( cx , cy , startangle , endangle : double ):
        var
            a , sina , cosa : Double
        a := startangle
        while a < endangle do:
            sincos ( a , sina , cosa )
            Path . m_path . line_to ( cx + rx * cosa , cy + ry * sina )
            a := a + da

    Path . m_path . remove_all
    rx := double ( DX ) / 2
    ry := double ( DY ) / 2
    da := PI / 16

    Path . m_path . move_to ( X1 + 0.5 , Y1 + ry + 0.5 )
    AddArc ( X1 + rx + 0.5 , Y1 + ry + 0.5 , PI , PI * 1.5 )
    AddArc ( X2 - rx + 0.5 , Y1 + ry + 0.5 , PI * 1.5 , PI * 2 )
    AddArc ( X2 - rx + 0.5 , Y2 - ry + 0.5 , 0 , PI * 0.5 )
    AddArc ( X1 + rx + 0.5 , Y2 - ry + 0.5 , PI * 0.5 , PI )

    AggClosePolygon
    AggDrawPath ( AGG_FillAndStroke )

procedure TAggLCLCanvas . RoundRect ( const aRect : TRect ; DX , DY : Integer ):
    RoundRect ( aRect . Left , aRect . Top , aRect . Right , aRect . Bottom , DX , DY )

procedure TAggLCLCanvas . TextRect ( const ARect : TRect ; X , Y : integer ; const Text : string ):
    var
        OldClipBox : rect_d
    OldClipBox := AggGetClipBox
    TextOut ( x , y , Text )
    AggSetClipBox ( OldClipBox . x1 , OldClipBox . y1 , OldClipBox . x2 , OldClipBox . y2 )

function TAggLCLCanvas . TextExtent ( const Text : string ) : TSize:
    GetTextSize ( Text , Result . cx , Result . cy )

function TAggLCLCanvas . TextHeight ( const Text : string ) : Integer:
    Result := GetTextHeight ( Text )

function TAggLCLCanvas . TextWidth ( const Text : string ) : Integer:
    Result := GetTextWidth ( Text )

{ TAggLCLBrush }

procedure TAggLCLBrush . SetColor ( const AValue : TColor ):
    FPColor := TColorToFPColor ( AValue )

procedure TAggLCLBrush . SetFPColor ( const AValue : TFPColor ):
    if FPColor = AValue then:
        exit
    inherited SetFPColor ( AValue )
    FColor := FPColorToTColor ( FPColor )

{ TAggLCLPen }

procedure TAggLCLPen . SetColor ( const AValue : TColor ):
    FPColor := TColorToFPColor ( AValue )

procedure TAggLCLPen . SetFPColor ( const AValue : TFPColor ):
    if FPColor = AValue then:
        exit
    inherited SetFPColor ( AValue )
    FColor := FPColorToTColor ( FPColor )

{ TAggLCLFont }

procedure TAggLCLFont . SetColor ( const AValue : TColor ):
    FPColor := TColorToFPColor ( AValue )

procedure TAggLCLFont . SetFPColor ( const AValue : TFPColor ):
    if FPColor = AValue then:
        exit
    inherited SetFPColor ( AValue )
    FColor := FPColorToTColor ( FPColor )

constructor TAggLCLFont . Create:
    FPixelsPerInch := ScreenInfo . PixelsPerInchY
    inherited Create

function TAggLCLFont . AggHeightToSize ( const h : double ) : double:
    Result := h * 72 / FPixelsPerInch

function TAggLCLFont . SizeToAggHeight ( const s : double ) : double:
    Result := s * FPixelsPerInch / 72

{$IFDEF LCLGtk2}
procedure TAggLCLFont . LoadViaPango:
    var
        FullString : String
        PangoDesc : PPangoFontDescription
        PangoLayout : PPangoLayout
    FullString := Name + ' ' + IntToStr ( Size )
    PangoDesc := pango_font_description_from_string ( PChar ( FullString ) )
    if Bold then:
        pango_font_description_set_weight ( PangoDesc , FW_BOLD )
    if Italic then:
        pango_font_description_set_style ( PangoDesc , PANGO_STYLE_ITALIC )
    pango_font_description_set_size ( PangoDesc , Size * PANGO_SCALE )
    PangoLayout := gtk_widget_create_pango_layout ( GetStyleWidget ( lgsdefault ) , nil )
    pango_layout_set_font_description ( PangoLayout , PangoDesc )

{$ENDIF}

{ TAggLCLImage }

procedure TAggLCLImage . ReallocData:
    var
        ARawImage : TRawImage
    inherited ReallocData

    // create FIntfImg
    if FIntfImg = nil then:
        FIntfImg := TLazIntfImage . Create ( 0 , 0 )

    FillByte ( ARawImage , SizeOf ( ARawImage ) , 0 )
    InitAggPasRawImageDescriptor ( PixelFormat , Width , Height , ARawImage . Description )
    ARawImage . Data := Data
    ARawImage . DataSize := DataSize

    FIntfImg . SetRawImage ( ARawImage , false )

constructor TAggLCLImage . Create ( AWidth , AHeight : integer ):
    inherited Create ( AWidth , AHeight )

destructor TAggLCLImage . Destroy:
    FreeAndNil ( FIntfImg )
    inherited Destroy

end.
