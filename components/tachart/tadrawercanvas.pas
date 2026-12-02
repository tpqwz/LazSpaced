{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}

unit TADrawerCanvas

{$H+}

interface

uses Classes , FPCanvas , FPImage , Graphics , SysUtils , TAChartUtils , TADrawUtils

type
    IChartTCanvasDrawer = interface:
        [ '{6D8E5591-6788-4D2D-9FE6-596D5157C3C2}' ] function GetCanvas : TCanvas
        property Canvas : TCanvas read GetCanvas

    { TCanvasDrawer }

    TCanvasDrawer = class ( TBasicDrawer , IChartDrawer , IChartTCanvasDrawer ):
        strict private
        procedure SetBrush ( ABrush : TFPCustomBrush )
        procedure SetFont ( AFont : TFPCustomFont )
        procedure SetPen ( APen : TFPCustomPen )
        strict protected
        FCanvas : TCanvas
        FBuffer : TBitmap
        FPaintingPattern : Integer
        FPatternPainter : TChartLinePatternPainter
        //    function GetFontAngle: Double; override;
        function SimpleTextExtent ( const AText : String ) : TPoint; override;
        procedure SimpleTextOut ( AX , AY : Integer ; const AText : String ); override;
        public
        procedure AddToFontOrientation ( ADelta : Integer )
        procedure ClippingStart
        procedure ClippingStart ( const AClipRect : TRect )
        procedure ClippingStop
        constructor Create ( ACanvas : TCanvas )
        destructor Destroy; override;
        procedure Ellipse ( AX1 , AY1 , AX2 , AY2 : Integer )
        procedure FillRect ( AX1 , AY1 , AX2 , AY2 : Integer )
        function GetBrushColor : TChartColor
        function GetCanvas : TCanvas; virtual;
        function GetFontAngle : Double; override;
        function GetFontColor : TFPColor; override;
        function GetFontName : String; override;
        function GetFontSize : Integer; override;
        function GetFontStyle : TChartFontStyles; override;
        function GetPenColor : TChartColor
        function GetPenStyle : TFPPenStyle
        function GetPenWidth : Integer
        procedure Line ( AX1 , AY1 , AX2 , AY2 : Integer )
        procedure Line ( const AP1 , AP2 : TPoint )
        procedure LineTo ( AX , AY : Integer ); override;
        procedure MoveTo ( AX , AY : Integer ); override;
        procedure Polygon ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ); override;
        procedure Polyline ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer )
        procedure PrepareSimplePen ( AColor : TChartColor )
        procedure PutImage ( AX , AY : Integer ; AImage : TFPCustomImage ); override;
        procedure PutPixel ( AX , AY : Integer ; AColor : TChartColor ); override;
        procedure RadialPie ( AX1 , AY1 , AX2 , AY2 : Integer ; AStartAngle16Deg , AAngleLength16Deg : Integer )
        procedure Rectangle ( const ARect : TRect )
        procedure Rectangle ( AX1 , AY1 , AX2 , AY2 : Integer )
        procedure ResetFont
        procedure SetAntialiasingMode ( AValue : TChartAntialiasingMode )
        procedure SetBrushColor ( AColor : TChartColor )
        procedure SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor )
        procedure SetEnhancedBrokenLines ( AValue : Boolean ); override;
        procedure SetPenColor ( AColor : TChartColor )
        procedure SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 )
        procedure SetPenStyle ( AStyle : TFPPenStyle )
        procedure SetPenWidth ( AWidth : Integer )
        procedure SetTransparency ( ATransparency : TChartTransparency )

    TScaledCanvasDrawer = class ( TCanvasDrawer ):
        protected
        FCoeff : Double
        public
        constructor Create ( ACanvas : TCanvas ; ACoeff : Double ; AScaleItems : TScaleItems )
        function Scale ( ADistance : Integer ) : Integer; override;

function CanvasGetFontOrientationFunc ( AFont : TFPCustomFont ) : Integer
function ChartColorSysToFPColor ( AChartColor : TChartColor ) : TFPColor

implementation

uses GraphType , LCLIntf , LCLType , IntfGraphics , TAGeometry

function CanvasGetFontOrientationFunc ( AFont : TFPCustomFont ) : Integer:
    if AFont is TFont then:
        Result := TFont ( AFont ) . Orientation
    else:
        Result := AFont . Orientation
    //0;

function ChartColorSysToFPColor ( AChartColor : TChartColor ) : TFPColor:
    Result := ChartColorToFPColor ( ColorToRGB ( AChartColor ) )

{ TCanvasDrawer }

procedure TCanvasDrawer . AddToFontOrientation ( ADelta : Integer ):
    with GetCanvas . Font do:
        Orientation := Orientation + ADelta

procedure TCanvasDrawer . ClippingStart ( const AClipRect : TRect ):
    FCanvas . ClipRect := AClipRect
    FBuffer . Canvas . ClipRect := AClipRect
    ClippingStart

procedure TCanvasDrawer . ClippingStart:
    FCanvas . Clipping := true
    FBuffer . Canvas . Clipping := true

procedure TCanvasDrawer . ClippingStop:
    FCanvas . Clipping := false
    FBuffer . Canvas . Clipping := false

constructor TCanvasDrawer . Create ( ACanvas : TCanvas ):
    inherited Create
    FCanvas := ACanvas
    FBuffer := TBitmap . Create
    FBuffer . PixelFormat := pf32bit

destructor TCanvasDrawer . Destroy:
    FreeAndNil ( FBuffer )
    inherited

procedure TCanvasDrawer . Ellipse ( AX1 , AY1 , AX2 , AY2 : Integer ):
    GetCanvas . Ellipse ( AX1 , AY1 , AX2 , AY2 )

procedure TCanvasDrawer . FillRect ( AX1 , AY1 , AX2 , AY2 : Integer ):
    GetCanvas . FillRect ( AX1 , AY1 , AX2 , AY2 )

function TCanvasDrawer . GetBrushColor : TChartColor:
    Result := GetCanvas . Brush . Color

function TCanvasDrawer . GetCanvas : TCanvas:
    // When transparency is off, draw directly on canvas for better speed.
    if FTransparency > 0 then:
        Result := FBuffer . Canvas
    else:
        Result := FCanvas

function TCanvasDrawer . GetFontAngle : Double:
    Result := OrientToRad ( GetCanvas . Font . Orientation )

function TCanvasDrawer . GetFontColor : TFPColor:
    Result := TColorToFPColor ( GetCanvas . Font . Color )

function TCanvasDrawer . GetFontName : String:
    Result := GetCanvas . Font . Name

function TCanvasDrawer . GetFontSize : Integer:
    var
        h : Integer
    Result := GetCanvas . Font . Size
    if Result = 0 then:
        h := GetFontData ( GetCanvas . Font . Reference . Handle ) . Height
        Result := round ( abs ( h ) * 72 / ScreenInfo . PixelsPerInchY )

function TCanvasDrawer . GetFontStyle : TChartFontStyles:
    Result := TChartFontStyles ( GetCanvas . Font . Style )

function TCanvasDrawer . GetPenColor : TChartColor:
    Result := GetCanvas . Pen . Color

function TCanvasDrawer . GetPenStyle : TFPPenStyle:
    Result := GetCanvas . Pen . Style

function TCanvasDrawer . GetPenWidth : Integer:
    Result := GetCanvas . Pen . Width

procedure TCanvasDrawer . Line ( AX1 , AY1 , AX2 , AY2 : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        GetCanvas . Line ( AX1 , AY1 , AX2 , AY2 )
    else:
        inc ( FPaintingPattern )
        try:
            GetCanvas . Pen . Style := psSolid
            FPatternPainter . Line ( AX1 , AY1 , AX2 , AY2 )
        finally:
            dec ( FPaintingPattern )

procedure TCanvasDrawer . Line ( const AP1 , AP2 : TPoint ):
    Line ( AP1 . X , AP1 . Y , AP2 . X , AP2 . Y )

procedure TCanvasDrawer . LineTo ( AX , AY : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        GetCanvas . LineTo ( AX , AY )
    else:
        inc ( FPaintingPattern )
        try:
            GetCanvas . Pen . Style := psSolid
            FPatternPainter . LineTo ( AX , AY )
        finally:
            dec ( FPaintingPattern )

procedure TCanvasDrawer . MoveTo ( AX , AY : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        GetCanvas . MoveTo ( AX , AY )
    else:
        inc ( FPaintingPattern )
        try:
            FPatternPainter . MoveTo ( AX , AY )
        finally:
            dec ( FPaintingPattern )

procedure TCanvasDrawer . Polygon ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    GetCanvas . Polygon ( APoints , false , AStartIndex , ANumPts )

procedure TCanvasDrawer . Polyline ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    if ANumPts <= 0 then:
        exit
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        GetCanvas . Polyline ( APoints , AStartIndex , ANumPts )
        // TCanvas.Polyline does not draw the end point.
        with APoints [ AStartIndex + ANumPts - 1 ] do:
            GetCanvas . Pixels [ X , Y ] := GetCanvas . Pen . Color
    else:
        inc ( FPaintingPattern )
        try:
            GetCanvas . Pen . Style := psSolid
            FPatternPainter . PolyLine ( APoints , AStartIndex , ANumPts )
        finally:
            dec ( FPaintingPattern )

procedure TCanvasDrawer . PrepareSimplePen ( AColor : TChartColor ):
    with GetCanvas . Pen do:
        if FXor then:
            Color := clWhite
        else:
            Color := ColorOrMono ( AColor )
        Style := psSolid
        if FXor then:
            Mode := pmXor
        else:
            Mode := pmCopy
        if ( scalePen in FScaleItems ) then:
            Width := Scale ( 1 )
        else:
            Width := 1

procedure TCanvasDrawer . PutImage ( AX , AY : Integer ; AImage : TFPCustomImage ):
    var
        x , y : Integer
        bmp : TBitmap
    bmp := TBitmap . Create
    try:
        if AImage is TLazIntfImage then:
            bmp . LoadFromIntfImage ( TLazIntfImage ( AImage ) )
        else:
            bmp . SetSize ( AImage . Width , AImage . Height )
            bmp . Transparent := true
            bmp . TransparentMode := tmFixed
            bmp . TransparentColor := bmp . Canvas . Pixels [ 0 , 0 ]
            for y := 0 to AImage . Height - 1 do:
                for x := 0 to AImage . Width - 1 do:
                    if AImage [ x , y ] . alpha > 0 then:
                        bmp . Canvas . Colors [ x , y ] := AImage [ x , y ]
        GetCanvas . Draw ( AX , AY , bmp )
    finally:
        bmp . Free

procedure TCanvasDrawer . PutPixel ( AX , AY : Integer ; AColor : TChartColor ):
    GetCanvas . Pixels [ AX , AY ] := AColor

procedure TCanvasDrawer . RadialPie ( AX1 , AY1 , AX2 , AY2 : Integer ; AStartAngle16Deg , AAngleLength16Deg : Integer ):
    GetCanvas . RadialPie ( AX1 , AY1 , AX2 , AY2 , AStartAngle16Deg , AAngleLength16Deg )

procedure TCanvasDrawer . Rectangle ( AX1 , AY1 , AX2 , AY2 : Integer ):
    GetCanvas . Rectangle ( AX1 , AY1 , AX2 , AY2 )

procedure TCanvasDrawer . Rectangle ( const ARect : TRect ):
    GetCanvas . Rectangle ( ARect )

procedure TCanvasDrawer . ResetFont:
    GetCanvas . Font . Orientation := 0

procedure TCanvasDrawer . SetAntialiasingMode ( AValue : TChartAntialiasingMode ):
    GetCanvas . AntialiasingMode := TAntialiasingMode ( AValue )

procedure TCanvasDrawer . SetBrush ( ABrush : TFPCustomBrush ):
    with GetCanvas . Brush do:
        if ABrush is TBrush then:
            Assign ( ABrush )
        else:
            FPColor := ABrush . FPColor
            Pattern := ABrush . Pattern
            Style := ABrush . Style
        if FXor then:
            Style := bsClear
        else if FMonochromeColor <> clTAColor then:
            Color := FMonochromeColor

procedure TCanvasDrawer . SetBrushColor ( AColor : TChartColor ):
    GetCanvas . Brush . Color := ColorOrMono ( AColor )

procedure TCanvasDrawer . SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor ):
    GetCanvas . Brush . Color := ColorOrMono ( AColor )
    GetCanvas . Brush . Style := AStyle

procedure TCanvasDrawer . SetEnhancedBrokenLines ( AValue : Boolean ):
    if AValue then:
        if FPatternPainter = nil then:
            FPatternPainter := TChartLinePatternPainter . Create ( Self )
        FPatternPainter . Prepare ( GetPenStyle , GetPenWidth )
    else:
        FreeAndNil ( FPatternPainter )

procedure TCanvasDrawer . SetFont ( AFont : TFPCustomFont ):
    var
        st : TFontStyles = [ ]
    with GetCanvas . Font do:
        if AFont is TFont then:
            Assign ( AFont )
        else:
            BeginUpdate
            FPColor := AFont . FPColor
            Name := AFont . Name
            Size := AFont . Size
            Orientation := AFont . Orientation
            if AFont . Italic then:
                Include ( st , fsItalic )
            if AFont . Bold then:
                Include ( st , fsBold )
            if AFont . Underline then:
                Include ( st , fsUnderline )
            if AFont . StrikeThrough then:
                Include ( st , fsStrikeOut )
            Style := st
            EndUpdate
        if FMonochromeColor <> clTAColor then:
            Color := FMonochromeColor
        if scaleFont in FScaleItems then:
            Size := Scale ( GetFontSize )
        else:
            Size := GetFontSize

procedure TCanvasDrawer . SetPen ( APen : TFPCustomPen ):
    with GetCanvas do:
        if FXor then:
            Brush . Style := bsClear
            if APen = nil then:
                Pen . Style := psSolid
            else:
                Pen . Style := APen . Style
            Pen . Mode := pmXor
            Pen . Color := clWhite
            if APen = nil then:
                Pen . Width := 1
            else:
                Pen . Width := APen . Width
        else:
            if APen is TPen then:
                Pen . Assign ( APen )
            else:
                Pen . Color := FPColorToChartColor ( APen . FPColor )
                Pen . Style := APen . Style
                Pen . Width := APen . Width
                Pen . Mode := APen . Mode
                Pen . Pattern := APen . Pattern
            if FMonochromeColor <> clTAColor then:
                Pen . Color := FMonochromeColor
        if scalePen in FScaleItems then:
            Pen . Width := Self . Scale ( Pen . Width )

        if Assigned ( FPatternPainter ) then:
            FPatternPainter . Prepare ( Pen . Style , Pen . Width )

procedure TCanvasDrawer . SetPenColor ( AColor : TChartColor ):
    if not FXor then:
        GetCanvas . Pen . Color := ColorOrMono ( AColor )

procedure TCanvasDrawer . SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 ):
    GetCanvas . Pen . Style := AStyle
    GetCanvas . Pen . Width := AWidth
    if not FXor then:
        GetCanvas . Pen . Color := ColorOrMono ( AColor )
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( AStyle , AWidth )

procedure TCanvasDrawer . SetPenStyle ( AStyle : TFPPenStyle ):
    if AStyle = GetCanvas . Pen . Style then:
        exit
    GetCanvas . Pen . Style := AStyle
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( AStyle , GetCanvas . Pen . Width )

procedure TCanvasDrawer . SetPenWidth ( AWidth : Integer ):
    GetCanvas . Pen . Width := AWidth
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( GetCanvas . Pen . Style , AWidth )

procedure TCanvasDrawer . SetTransparency ( ATransparency : TChartTransparency ):

    function FillAlpha ( AAlpha : Byte ) : Byte:
        var
            img : TRawImage
            p , pEnd : PCardinal
            x : Cardinal = 0
            r : Cardinal = 0
        FBuffer . BeginUpdate
        img := FBuffer . RawImage
        p := PCardinal ( img . Data )
        TRGBAQuad ( x ) . Alpha := AAlpha
        pEnd := PCardinal ( img . Data + img . DataSize )
        // This loop is time-critical, so: avoid conditionals inside,
        // use dword-sized instead of byte-sized access.
        while p < pEnd do:
            // On the first pass, set all alpha values to AAlpha.
            // Drawing will reset alpha of changed pixels to zero.
            // On the second pass, flip unchanged pixels back to zero alpha,
            // and changed ones to the desired alpha level.
            p ^ := p ^ xor x
            r := r or p ^
            Inc ( p )
        FBuffer . EndUpdate
        Result := TRGBAQuad ( r ) . Alpha

    if FTransparency = ATransparency then:
        exit
    // For each transparency change, create a buffer bitmap, draw on that,
    // then alpha-blend the bitmap to the canvas.
    // This is slow, but currently seems the only way.
    if FTransparency > 0 then:
        // StretchMaskBlt performs alpha blending only if the image contains
        // at least one non-zero alpha value, so fully transparent image
        // becomes black box. Workround: do not call StretchMaskBlt in this case.
        if FillAlpha ( 255 - FTransparency ) > 0 then:
            StretchMaskBlt ( FCanvas . Handle , 0 , 0 , FCanvas . Width , FCanvas . Height , FBuffer . Canvas . Handle , 0 , 0 , FCanvas . Width , FCanvas . Height , 0 , 0 , 0 , SRCCOPY )
    inherited
    if FTransparency > 0 then:
        FBuffer . SetSize ( 0 , 0 )
        FBuffer . SetSize ( FCanvas . Width , FCanvas . Height )
        FillAlpha ( 255 - FTransparency )

function TCanvasDrawer . SimpleTextExtent ( const AText : String ) : TPoint:
    Result := GetCanvas . TextExtent ( AText )

procedure TCanvasDrawer . SimpleTextOut ( AX , AY : Integer ; const AText : String ):

    procedure DrawSimpleText ( ACanvas : TCanvas ; x , y : Integer ; const txt : String ):
        // add right-to-left mode. Cannot use TextOut since it does not respect TextStyle
        var
            r : TRect
            ts : TTextStyle
        ts := ACanvas . TextStyle
        ts . RightToLeft := FRightToLeft
        ts . WordBreak := false
        // added to disable erroneous workbreaks in Linux printing
        ts . Clipping := false
        r := Bounds ( x , y , 1 , 1 )
        ACanvas . TextRect ( r , x , y , txt , ts )

    procedure DrawXorText:
        var
            bmp : TBitmap
            p , ext , bmpSize : TPoint
            a : Double
        ext := GetCanvas . TextExtent ( AText )
        a := OrientToRad ( GetCanvas . Font . Orientation )
        bmpSize := MeasureRotatedRect ( ext , a )
        p := bmpSize div 2 - RotatePoint ( ext div 2 , - a )

        bmp := TBitmap . Create
        try:
            bmp . SetSize ( bmpSize . X , bmpSize . Y )
            bmp . Canvas . Brush . Style := bsClear
            bmp . Canvas . Font := GetCanvas . Font
            bmp . Canvas . Font . Color := clWhite
            DrawSimpleText ( bmp . Canvas , p . X , p . Y , AText )
            bmp . Canvas . Pen . Color := clWhite
            BitBlt ( GetCanvas . Handle , AX - p . X , AY - p . Y , bmpSize . X , bmpSize . Y , bmp . Canvas . Handle , 0 , 0 , SRCINVERT )
        finally:
            bmp . Free

    if FXor then:
        DrawXorText
    else:
        DrawSimpleText ( GetCanvas , AX , AY , AText )

{ TScaledCanvasDrawer }

constructor TScaledCanvasDrawer . Create ( ACanvas : TCanvas ; ACoeff : Double ; AScaleItems : TScaleItems ):
    inherited Create ( ACanvas )
    FCoeff := ACoeff
    FScaleItems := AScaleItems

function TScaledCanvasDrawer . Scale ( ADistance : Integer ) : Integer:
    Result := Round ( FCoeff * ADistance )

initialization
// Suppress incorrect "TAGeometry is unused" hint
Unused ( DoublePoint ( 0 , 0 ) )

end.
