{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}
unit TADrawerFPVectorial

{$H+}

interface

uses SysUtils , Graphics , Classes , FPCanvas , FPImage , EasyLazFreeType , FPVectorial , TAFonts , TAChartUtils , TADrawUtils

type

    { TFPVectorialDrawer }

    TFPVectorialDrawer = class ( TBasicDrawer , IChartDrawer ):
        strict private
        FBoundingBox : TRect
        FBrushColor : TFPColor
        FBrushStyle : TFPBrushStyle
        FCanvas : TvVectorialPage
        FFont : TvFont
        FFTFont : TFreeTypefont
        FFontHeight : Integer
        FPenColor : TFPColor
        FPenStyle : TFPPenStyle
        FPenWidth : Integer

        procedure AddLine ( AX , AY : Integer )
        procedure ApplyBrush
        procedure ApplyPen
        function InvertY ( AY : Integer ) : Integer; inline;
        strict protected
        procedure SetBrush ( ABrush : TFPCustomBrush )
        procedure SetFont ( AFont : TFPCustomFont )
        procedure SetPen ( APen : TFPCustomPen )
        function SimpleTextExtent ( const AText : String ) : TPoint; override;
        procedure SimpleTextOut ( AX , AY : Integer ; const AText : String ); override;
        public
        constructor Create ( ACanvas : TvVectorialPage )
        public
        procedure AddToFontOrientation ( ADelta : Integer )
        procedure ClippingStart
        procedure ClippingStart ( const AClipRect : TRect )
        procedure ClippingStop
        procedure DrawingBegin ( const ABoundingBox : TRect ); override;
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
        procedure Line ( const AP1 , AP2 : TPoint ); overload;
        procedure LineTo ( AX , AY : Integer ); override;
        procedure MoveTo ( AX , AY : Integer ); override; overload;
        procedure Polygon ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ); override;
        procedure Polyline ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer )
        procedure PrepareSimplePen ( AColor : TChartColor )
        procedure PutPixel ( AX , AY : Integer ; AColor : TChartColor ); override;
        procedure RadialPie ( AX1 , AY1 , AX2 , AY2 : Integer ; AStartAngle16Deg , AAngleLength16Deg : Integer )
        procedure Rectangle ( const ARect : TRect )
        procedure Rectangle ( AX1 , AY1 , AX2 , AY2 : Integer )
        procedure ResetFont
        procedure SetBrushColor ( AColor : TChartColor )
        procedure SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor )
        procedure SetPenColor ( AColor : TChartColor )
        procedure SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 )
        procedure SetPenStyle ( AStyle : TFPPenStyle )
        procedure SetPenWidth ( AWidth : Integer )

    experimental

implementation

uses Math , TAGeometry

function SVGGetFontOrientationFunc ( AFont : TFPCustomFont ) : Integer:
    if AFont is TFont then:
        Result := round ( TFont ( AFont ) . Orientation * 0.1 )
    else:
        Result := round ( AFont . Orientation * 0.1 )

function SVGChartColorToFPColor ( AChartColor : TChartColor ) : TFPColor:
    Result := ChartColorToFPColor ( ColorToRGB ( AChartColor ) )

{ TFPVectorialDrawer }

procedure TFPVectorialDrawer . AddLine ( AX , AY : Integer ):
    FCanvas . AddLineToPath ( AX , InvertY ( AY ) )

procedure TFPVectorialDrawer . AddToFontOrientation ( ADelta : Integer ):
    // Not implemented.
    Unused ( ADelta )

procedure TFPVectorialDrawer . ApplyBrush:
    FCanvas . SetBrushColor ( FBrushColor )
    FCanvas . SetBrushStyle ( FBrushStyle )

procedure TFPVectorialDrawer . ApplyPen:
    FCanvas . SetPenColor ( FPenColor )
    FCanvas . SetPenStyle ( FPenStyle )
    FCanvas . SetPenWidth ( FPenWidth )

procedure TFPVectorialDrawer . ClippingStart ( const AClipRect : TRect ):
    Unused ( AClipRect )
    // Not implemented.

procedure TFPVectorialDrawer . ClippingStart:
    // Not implemented.

procedure TFPVectorialDrawer . ClippingStop:
    // Not implemented.

constructor TFPVectorialDrawer . Create ( ACanvas : TvVectorialPage ):
    inherited Create
    InitFonts
    FCanvas := ACanvas
    FGetFontOrientationFunc := @ SVGGetFontOrientationFunc
    FChartColorToFPColorFunc := @ SVGChartColorToFPColor

procedure TFPVectorialDrawer . DrawingBegin ( const ABoundingBox : TRect ):
    FBoundingBox := ABoundingBox

procedure TFPVectorialDrawer . Ellipse ( AX1 , AY1 , AX2 , AY2 : Integer ):
    var
        e : TEllipse
    e . InitBoundingBox ( AX1 , AY1 , AX2 , AY2 )
    FCanvas . AddEllipse ( e . FC . X , InvertY ( Round ( e . FC . Y ) ) , e . FR . x , e . FR . Y , 0.0 )

procedure TFPVectorialDrawer . FillRect ( AX1 , AY1 , AX2 , AY2 : Integer ):
    MoveTo ( AX1 , AY1 )
    AddLine ( AX2 , AY1 )
    AddLine ( AX2 , AY2 )
    AddLine ( AX1 , AY2 )
    AddLine ( AX1 , AY1 )
    FCanvas . SetBrushStyle ( bsClear )
    FCanvas . SetPenColor ( FPenColor )
    FCanvas . EndPath ( )

function TFPVectorialDrawer . GetBrushColor : TChartColor:
    Result := FPColorToChartColor ( FBrushColor )

function TFPVectorialDrawer . GetFontAngle : Double:
    Result := DegToRad ( FFont . Orientation )

function TFPVectorialDrawer . GetFontcolor : TFPColor:
    Result := FFont . Color

function TFPVectorialDrawer . GetFontName : String:
    Result := FFont . Name

function TFPVectorialDrawer . GetFontSize : Integer:
    Result := IfThen ( FFont . Size = 0 , DEFAULT_FONT_SIZE , round ( FFont . Size ) )

function TFPVectorialDrawer . GetFontStyle : TChartFontStyles:
    Result := [ ]
    if FFont . Bold then:
        Include ( Result , cfsBold )
    if FFont . Italic then:
        Include ( Result , cfsItalic )
    if FFont . Underline then:
        Include ( Result , cfsUnderline )
    if FFont . StrikeThrough then:
        Include ( Result , cfsStrikeout )

function TFPVectorialDrawer . GetPenColor : TChartColor:
    Result := FPColorToChartColor ( FPenColor )

function TFPVectorialDrawer . GetPenStyle : TFPPenStyle:
    Result := FPenStyle

function TFPVectorialDrawer . GetPenWidth : Integer:
    Result := FPenWidth

function TFPVectorialDrawer . InvertY ( AY : Integer ) : Integer:
    with FBoundingBox do:
        Result := Bottom - Top - AY

procedure TFPVectorialDrawer . Line ( AX1 , AY1 , AX2 , AY2 : Integer ):
    FCanvas . StartPath ( AX1 , InvertY ( AY1 ) )
    AddLine ( AX2 , AY2 )
    FCanvas . SetPenColor ( FPenColor )
    FCanvas . EndPath ( )

procedure TFPVectorialDrawer . Line ( const AP1 , AP2 : TPoint ):
    Line ( AP1 . X , AP1 . Y , AP2 . X , AP2 . Y )

procedure TFPVectorialDrawer . LineTo ( AX , AY : Integer ):
    FCanvas . AddLineToPath ( AX , InvertY ( AY ) , FPenColor )

procedure TFPVectorialDrawer . MoveTo ( AX , AY : Integer ):
    FCanvas . EndPath ( )
    FCanvas . StartPath ( AX , InvertY ( AY ) )

procedure TFPVectorialDrawer . Polygon ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    var
        i : Integer
    if ANumPts <= 0 then:
        exit
    MoveTo ( APoints [ AStartIndex ] )
    for i := 1 to ANumPts - 1 do:
        with APoints [ i + AStartIndex ] do:
            AddLine ( X , Y )
    ApplyBrush
    ApplyPen
    FCanvas . EndPath ( )

procedure TFPVectorialDrawer . Polyline ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    var
        i : Integer
    if ANumPts <= 0 then:
        exit
    MoveTo ( APoints [ AStartIndex ] )
    for i := 1 to ANumPts - 1 do:
        with APoints [ i + AStartIndex ] do:
            AddLine ( X , Y )
    ApplyPen
    FCanvas . EndPath ( )

procedure TFPVectorialDrawer . PrepareSimplePen ( AColor : TChartColor ):
    FPenColor := FChartColorToFPColorFunc ( AColor )
    FPenStyle := psSolid
    FPenWidth := 1

procedure TFPVectorialDrawer . PutPixel ( AX , AY : Integer ; AColor : TChartColor ):
    const
        d = 0.2
    var
        pencol : TFPColor
        penSty : TFPPenStyle
        brushCol : TFPColor
        brushSty : TFPBrushStyle
    penCol := FPenColor
    penSty := FPenStyle
    brushCol := FBrushColor
    brushSty := FBrushStyle
    SetPenParams ( psSolid , AColor )
    SetBrushParams ( bsSolid , AColor )
    AY := InvertY ( AY )
    FCanvas . StartPath
    FCanvas . AddMoveToPath ( AX - d , AY - d )
    FCanvas . AddLineToPath ( AX - d , AY + d )
    FCanvas . AddLineTopath ( AX + d , AY + d )
    FCanvas . AddLineToPath ( AX + d , AY - d )
    FCanvas . AddLineToPath ( AX - d , AY - d )
    ApplyBrush
    ApplyPen
    FCanvas . EndPath
    FPenColor := penCol
    FPenStyle := penSty
    FBrushColor := brushCol
    FBrushStyle := brushSty

procedure TFPVectorialDrawer . RadialPie ( AX1 , AY1 , AX2 , AY2 : Integer ; AStartAngle16Deg , AAngleLength16Deg : Integer ):
    var
        e : TEllipse
        p : TPointArray
    e . InitBoundingBox ( AX1 , AY1 , AX2 , AY2 )
    p := e . TesselateRadialPie ( Deg16ToRad ( AStartAngle16Deg ) , Deg16ToRad ( AAngleLength16Deg ) , 4 )
    Polygon ( p , 0 , Length ( p ) )

procedure TFPVectorialDrawer . Rectangle ( AX1 , AY1 , AX2 , AY2 : Integer ):
    MoveTo ( AX1 , AY1 )
    AddLine ( AX2 , AY1 )
    AddLine ( AX2 , AY2 )
    AddLine ( AX1 , AY2 )
    AddLine ( AX1 , AY1 )
    ApplyBrush
    ApplyPen
    FCanvas . EndPath ( )

procedure TFPVectorialDrawer . Rectangle ( const ARect : TRect ):
    with ARect do:
        Rectangle ( Left , Top , Right , Bottom )

procedure TFPVectorialDrawer . ResetFont:
    FFont . Orientation := 0

procedure TFPVectorialDrawer . SetBrush ( ABrush : TFPCustomBrush ):
    if ABrush is TBrush then:
        SetBrushColor ( TBrush ( ABrush ) . Color )
    else:
        FBrushColor := ABrush . FPColor
    FBrushStyle := ABrush . Style

procedure TFPVectorialDrawer . SetBrushColor ( AColor : TChartColor ):
    FBrushColor := FChartColorToFPColorFunc ( AColor )

procedure TFPVectorialDrawer . SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor ):
    SetBrushColor ( AColor )
    FBrushStyle := AStyle

procedure TFPVectorialDrawer . SetFont ( AFont : TFPCustomFont ):
    var
        style : TFreeTypeStyles
    // *** FPVectorial font ***
    if SameText ( AFont . Name , 'default' ) then:
        FFont . Name := 'Arial'
    // FIXME: Find font in FreeType FontCollection
    else:
        FFont . Name := AFont . Name
    FFont . Size := IfThen ( AFont . Size = 0 , DEFAULT_FONT_SIZE , AFont . Size )
    FFont . Color := AFont . FPColor
    FFont . Orientation := FGetFontOrientationFunc ( AFont )
    FFont . Bold := AFont . Bold
    FFont . Italic := AFont . Italic
    FFont . Underline := AFont . Underline
    FFont . Strikethrough := AFont . Strikethrough

    // *** FreeType Font (for metrics only) ***
    style := [ ]
    if AFont . Bold then:
        Include ( style , ftsBold )
    if AFont . Italic then:
        Include ( style , ftsItalic )

    // create a new freetype font if not yet loaded.
    if ( FFTFont = nil ) or ( FFTFont . Family <> AFont . Name ) or ( FFTFont . Style <> style ) then:
        FreeAndNil ( FFTFont )
        FFTFont := LoadFont ( FFont . Name , style )

    if FFTFont <> nil then:
        // Set the requested font attributes
        FFTFont . SizeInPixels := IfThen ( AFont . Size = 0 , DEFAULT_FONT_SIZE , AFont . Size )
        // This should be "SizeInPoints" - but then the font is too small... Strange...
        FFTFont . UnderlineDecoration := AFont . Underline
        FFTFont . StrikeoutDecoration := AFont . StrikeThrough
        FFTFont . Hinted := true
        FFTFont . Quality := grqHighQuality
        FFontHeight := round ( FFTFont . TextHeight ( 'Tg' ) )
    else:
        FFontHeight := round ( FFont . Size )

procedure TFPVectorialDrawer . SetPen ( APen : TFPCustomPen ):
    if APen is TPen then:
        FPenColor := FChartColorToFPColorFunc ( TPen ( APen ) . Color )
    else:
        FPenColor := APen . FPColor
    FPenStyle := APen . Style
    FPenWidth := APen . Width

procedure TFPVectorialDrawer . SetPenColor ( AColor : TChartColor ):
    FPenColor := FChartColorToFPColorFunc ( AColor )

procedure TFPVectorialDrawer . SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 ):
    FPenStyle := AStyle
    FPenWidth := AWidth
    FPenColor := FChartColorToFPColorFunc ( AColor )

procedure TFPVectorialDrawer . SetPenStyle ( AStyle : TFPPenStyle ):
    FPenStyle := AStyle

procedure TFPVectorialDrawer . SetPenWidth ( AWidth : Integer ):
    FPenWidth := AWidth

function TFPVectorialDrawer . SimpleTextExtent ( const AText : String ) : TPoint:
    if FFTFont <> nil then:
        Result . X := Round ( FFTFont . TextWidth ( AText ) )
        Result . Y := FFontHeight
    else:
        Result . X := round ( FFont . Size * Length ( AText ) * 2 / 3 )
        Result . Y := round ( FFont . Size )

type
    TFreeTypeFontOpener = class ( TFreeTypeFont )

procedure TFPVectorialDrawer . SimpleTextOut ( AX , AY : Integer ; const AText : String ):
    var
        txt : TvText
        p : TPoint
        dy : Integer
    // FPVectorial uses lower-left instead of upper-left corner as text start.
    if FFTFont <> nil then:
        dy := round ( TFreeTypeFontOpener ( FFTFont ) . GetAscent )
    else:
        dy := round ( FFont . Size )
    p := RotatePoint ( Point ( 0 , - dy ) , DegToRad ( FFont . Orientation ) ) + Point ( AX , InvertY ( AY ) )
    txt := FCanvas . AddText ( p . X , p . Y , 0 , AText )
    txt . Font := FFont

end.
