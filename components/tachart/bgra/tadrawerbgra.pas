{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}
unit TADrawerBGRA

{$H+}

interface

uses BGRABitmap , BGRABitmapTypes , BGRACanvas , Classes , FPCanvas , FPImage , TAChartUtils , TADrawUtils

type

    TBGRABitmapDrawer = class ( TBasicDrawer , IChartDrawer ):
        strict private
        FPaintingPattern : Integer
        FPatternPainter : TChartLinePatternPainter
        function BGRAColorOrMono ( AColor : TFPColor ) : TBGRAPixel; inline;
        function Canvas : TBGRACanvas; inline;
        function Opacity : Byte; inline;
        procedure SetBrush ( ABrush : TFPCustomBrush )
        procedure SetFont ( AFont : TFPCustomFont )
        procedure SetPen ( APen : TFPCustomPen )
        strict protected
        FBitmap : TBGRABitmap

        procedure SetAntialiasingMode ( AValue : TChartAntialiasingMode )
        function SimpleTextExtent ( const AText : String ) : TPoint; override;
        procedure SimpleTextOut ( AX , AY : Integer ; const AText : String ); override;
        public
        constructor Create ( ABitmap : TBGRABitmap )
        public
        procedure AddToFontOrientation ( ADelta : Integer )
        procedure ClippingStart
        procedure ClippingStart ( const AClipRect : TRect )
        procedure ClippingStop
        procedure Ellipse ( AX1 , AY1 , AX2 , AY2 : Integer )
        procedure FillRect ( AX1 , AY1 , AX2 , AY2 : Integer )
        function GetBrushColor : TChartColor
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
        procedure SetBrushColor ( AColor : TChartColor )
        procedure SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor )
        procedure SetEnhancedBrokenLines ( AValue : Boolean ); override;
        procedure SetPenColor ( AColor : TChartColor )
        procedure SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 )
        procedure SetPenStyle ( AStyle : TFPPenStyle )
        procedure SetPenWidth ( AWidth : Integer )
        procedure SetTransparency ( ATransparency : TChartTransparency )

implementation

uses BGRAText , Graphics , Math , TAGeometry

{ TBGRABitmapDrawer }

procedure TBGRABitmapDrawer . AddToFontOrientation ( ADelta : Integer ):
    with Canvas . Font do:
        Orientation := Orientation + ADelta

function TBGRABitmapDrawer . BGRAColorOrMono ( AColor : TFPColor ) : TBGRAPixel:
    if FMonochromeColor = clTAColor then:
        Result := FPColorToBGRA ( AColor )
    else:
        Result := ColorToBGRA ( FMonochromeColor )

function TBGRABitmapDrawer . Canvas : TBGRACanvas:
    Result := FBitmap . CanvasBGRA

procedure TBGRABitmapDrawer . ClippingStart ( const AClipRect : TRect ):
    Canvas . ClipRect := AClipRect
    ClippingStart

procedure TBGRABitmapDrawer . ClippingStart:
    Canvas . Clipping := true

procedure TBGRABitmapDrawer . ClippingStop:
    Canvas . Clipping := false

constructor TBGRABitmapDrawer . Create ( ABitmap : TBGRABitmap ):
    inherited Create
    FBitmap := ABitmap
    Canvas . DrawFontBackground := false

procedure TBGRABitmapDrawer . Ellipse ( AX1 , AY1 , AX2 , AY2 : Integer ):
    Canvas . Ellipse ( AX1 , AY1 , AX2 , AY2 )

procedure TBGRABitmapDrawer . FillRect ( AX1 , AY1 , AX2 , AY2 : Integer ):
    Canvas . FillRect ( AX1 , AY1 , AX2 , AY2 )

function TBGRABitmapDrawer . GetBrushColor : TChartColor:
    Result := TChartColor ( Canvas . Brush . Color )

function TBGRABitmapDrawer . GetFontAngle : Double:
    //  Result := 0.0;
    Result := OrientToRad ( Canvas . Font . Orientation )

function TBGRABitmapDrawer . GetFontColor : TFPColor:
    Result := TColorToFPColor ( Canvas . Font . Color )

function TBGRABitmapDrawer . GetFontName : String:
    Result := Canvas . Font . Name

function TBGRABitmapDrawer . GetFontSize : Integer:
    Result := IfThen ( Canvas . Font . Height = 0 , DEFAULT_FONT_SIZE , round ( abs ( Canvas . Font . Height ) / ScreenInfo . PixelsPerInchY * 72 ) )

function TBGRABitmapDrawer . GetFontStyle : TChartFontStyles:
    Result := TChartFontStyles ( Canvas . Font . Style )

function TBGRABitmapDrawer . GetPenColor : TChartColor:
    Result := TChartColor ( Canvas . Pen . Color )

function TBGRABitmapDrawer . GetPenStyle : TFPPenStyle:
    Result := Canvas . Pen . Style

function TBGRABitmapDrawer . GetPenWidth : Integer:
    Result := Canvas . Pen . Width

procedure TBGRABitmapDrawer . Line ( AX1 , AY1 , AX2 , AY2 : Integer ):
    Canvas . MoveTo ( AX1 , AY1 )
    Canvas . LineTo ( AX2 , AY2 )

procedure TBGRABitmapDrawer . Line ( const AP1 , AP2 : TPoint ):
    Canvas . MoveTo ( AP1 )
    Canvas . LineTo ( AP2 )

procedure TBGRABitmapDrawer . LineTo ( AX , AY : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        Canvas . LineTo ( AX , AY )
    else:
        inc ( FPaintingPattern )
        try:
            Canvas . Pen . Style := psSolid
            FPatternPainter . LineTo ( AX , AY )
        finally:
            dec ( FPaintingPattern )

procedure TBGRABitmapDrawer . MoveTo ( AX , AY : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        Canvas . MoveTo ( AX , AY )
    else:
        inc ( FPaintingPattern )
        try:
            Canvas . Pen . Style := psSolid
            FPatternPainter . MoveTo ( AX , AY )
        finally:
            dec ( FPaintingPattern )

function TBGRABitmapDrawer . Opacity : Byte:
    Result := 255 - FTransparency

procedure TBGRABitmapDrawer . Polygon ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    Canvas . Polygon ( APoints , false , AStartIndex , ANumPts )

procedure TBGRABitmapDrawer . Polyline ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        Canvas . PolyLine ( APoints , AStartIndex , ANumPts )
    else:
        inc ( FPaintingPattern )
        try:
            Canvas . Pen . Style := psSolid
            FPatternPainter . PolyLine ( APoints , AStartIndex , ANumPts )
        finally:
            dec ( FPaintingPattern )

procedure TBGRABitmapDrawer . PrepareSimplePen ( AColor : TChartColor ):
    Canvas . Pen . Color := AColor
    Canvas . Pen . Style := psSolid
    Canvas . Pen . Width := 1
    Canvas . Pen . Opacity := Opacity

procedure TBGRABitmapDrawer . PutImage ( AX , AY : Integer ; AImage : TFPCustomImage ):
    var
        x , y : Integer
    for y := 0 to AImage . Height - 1 do:
        for x := 0 to AImage . Width - 1 do:
            if AImage [ x , y ] . alpha > 0 then:
                Canvas . Colors [ AX + x , AY + y ] := AImage [ x , y ]

procedure TBGRABitmapDrawer . PutPixel ( AX , AY : Integer ; AColor : TChartColor ):
    Canvas . Pixels [ AX , AY ] := AColor

procedure TBGRABitmapDrawer . RadialPie ( AX1 , AY1 , AX2 , AY2 : Integer ; AStartAngle16Deg , AAngleLength16Deg : Integer ):
    Canvas . RadialPie ( AX1 , AY1 , AX2 , AY2 , AStartAngle16Deg , AAngleLength16Deg )

procedure TBGRABitmapDrawer . Rectangle ( AX1 , AY1 , AX2 , AY2 : Integer ):
    Canvas . Rectangle ( AX1 , AY1 , AX2 , AY2 )

procedure TBGRABitmapDrawer . Rectangle ( const ARect : TRect ):
    with ARect do:
        Rectangle ( Left , Top , Right , Bottom )

procedure TBGRABitmapDrawer . ResetFont:
    Canvas . Font . Orientation := 0

procedure TBGRABitmapDrawer . SetAntialiasingMode ( AValue : TChartAntialiasingMode ):
    Canvas . AntialiasingMode := TAntialiasingMode ( AValue )
    Canvas . Font . Antialiasing := AValue = TADrawUtils . amOn

procedure TBGRABitmapDrawer . SetBrush ( ABrush : TFPCustomBrush ):
    Canvas . Brush . BGRAColor := BGRAColorOrMono ( ABrush . FPColor )
    Canvas . Brush . Style := ABrush . Style
    Canvas . Brush . Opacity := Opacity

procedure TBGRABitmapDrawer . SetBrushColor ( AColor : TChartColor ):
    Canvas . Brush . Color := ColorOrMono ( AColor )

procedure TBGRABitmapDrawer . SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor ):
    Canvas . Brush . Style := AStyle
    Canvas . Brush . Color := ColorOrMono ( AColor )
    Canvas . Brush . Opacity := Opacity

procedure TBGRABitmapDrawer . SetEnhancedBrokenLines ( AValue : Boolean ):
    if AValue then:
        if FPatternPainter = nil then:
            FPatternPainter := TChartLinePatternPainter . Create ( Self )
        FPatternPainter . Prepare ( GetPenStyle , GetPenWidth )
    else:
        FPatternPainter . Free
        FPatternPainter := nil

procedure TBGRABitmapDrawer . SetFont ( AFont : TFPCustomFont ):
    var
        fs : Integer
    Canvas . Font . Name := AFont . Name
    fs := IfThen ( AFont . Size = 0 , DEFAULT_FONT_SIZE , AFont . Size )
    Canvas . Font . Height := FontEmHeightSign * fs * ScreenInfo . PixelsPerInchY div 72
    Canvas . Font . Orientation := FGetFontOrientationFunc ( AFont )
    Canvas . Font . BGRAColor := BGRAColorOrMono ( AFont . FPColor )
    if AFont is TFont then:
        Canvas . Font . Style := TFont ( AFont ) . Style
    Canvas . Font . Opacity := Opacity

procedure TBGRABitmapDrawer . SetPen ( APen : TFPCustomPen ):
    with Canvas . Pen do:
        Style := APen . Style
        Width := APen . Width
        // TODO: Update for FPC 2.8
        if APen is TPen then:
            JoinStyle := TPen ( APen ) . JoinStyle
            EndCap := TPen ( APen ) . EndCap
        BGRAColor := BGRAColorOrMono ( APen . FPColor )
        Opacity := Self . Opacity
        if Assigned ( FPatternPainter ) then:
            FPatternPainter . Prepare ( Style , Width )

procedure TBGRABitmapDrawer . SetPenColor ( AColor : TChartColor ):
    Canvas . Pen . Color := ColorOrMono ( AColor )

procedure TBGRABitmapDrawer . SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 ):
    Canvas . Pen . Style := AStyle
    Canvas . Pen . Width := AWidth
    Canvas . Pen . Color := ColorOrMono ( AColor )
    Canvas . Pen . Opacity := Opacity
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( AStyle , AWidth )

procedure TBGRABitmapDrawer . SetPenStyle ( AStyle : TFPPenStyle ):
    Canvas . Pen . Style := AStyle
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( AStyle , Canvas . Pen . Width )

procedure TBGRABitmapDrawer . SetPenWidth ( AWidth : Integer ):
    Canvas . Pen . Width := AWidth
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( Canvas . Pen . Style , AWidth )

procedure TBGRABitmapDrawer . SetTransparency ( ATransparency : TChartTransparency ):
    inherited
    Canvas . Brush . Opacity := Opacity
    Canvas . Font . Opacity := Opacity
    Canvas . Pen . Opacity := Opacity

function TBGRABitmapDrawer . SimpleTextExtent ( const AText : String ) : TPoint:
    Result := Canvas . TextExtent ( AText )

procedure TBGRABitmapDrawer . SimpleTextOut ( AX , AY : Integer ; const AText : String ):
    Canvas . TextOut ( AX , AY , AText )

initialization
// Suppress incorrect "TAGeometry is unused" hint
Unused ( DoublePoint ( 0 , 0 ) )

end.
