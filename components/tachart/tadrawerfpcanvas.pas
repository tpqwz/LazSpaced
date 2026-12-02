{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}
unit TADrawerFPCanvas

{$MODE ObjFPC}
{$H+}

interface

{$DEFINE USE_FTFONT}
{$IF (FPC_VERSION = 2) and (FPC_RELEASE <= 4) and defined(WIN64)}
{$UNDEF USE_FTFONT}
{$ENDIF}

uses Classes , FPCanvas , FPImage , {$IFDEF USE_FTFONT} FTFont , {$ENDIF} TAChartUtils , TADrawUtils

type

    { TFPCanvasDrawer }

    TFPCanvasDrawer = class ( TBasicDrawer , IChartDrawer ):
        strict private
        FCanvas : TFPCustomCanvas
        FPaintingPattern : Integer
        FPatternPainter : TChartLinePatternPainter
        {$IFDEF USE_FTFONT}
        FFont : TFreeTypeFont ; FMeasureFont : TFreeTypeFont
        // FreeType measures text size in rotated orientation. But we need it
        // in horizontal horientation. FMeasureFont is always horizontal.
        {$ENDIF}
        procedure EnsureFont
        procedure SetBrush ( ABrush : TFPCustomBrush )
        procedure SetFont ( AFont : TFPCustomFont )
        procedure SetPen ( APen : TFPCustomPen )
        strict protected
        function SimpleTextExtent ( const AText : String ) : TPoint; override;
        procedure SimpleTextOut ( AX , AY : Integer ; const AText : String ); override;
        public
        constructor Create ( ACanvas : TFPCustomCanvas )
        destructor Destroy; override;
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

procedure InitFonts

implementation

uses SysUtils , TAGeometry

type
    TFPCanvasHelperCrack = class ( TFPCanvasHelper )

procedure AssignFPCanvasHelper ( ADest , ASrc : TFPCanvasHelper ):
    var
        d : TFPCanvasHelperCrack absolute ADest
    d . DoCopyProps ( ASrc )

{ TFPCanvasDrawer }

procedure TFPCanvasDrawer . AddToFontOrientation ( ADelta : Integer ):
    EnsureFont
    {$IFDEF USE_FTFONT}
    FFont . Angle := FFont . Angle + OrientToRad ( ADelta )
    {$ELSE}
    Unused ( ADelta )
    {$ENDIF}

procedure TFPCanvasDrawer . ClippingStart ( const AClipRect : TRect ):
    Unused ( AClipRect )
    FCanvas . ClipRect := AClipRect
    ClippingStart

procedure TFPCanvasDrawer . ClippingStart:
    // FIXME: FPCanvas.Clipping is broken
    // FCanvas.Clipping := true;

procedure TFPCanvasDrawer . ClippingStop:
    FCanvas . Clipping := false

constructor TFPCanvasDrawer . Create ( ACanvas : TFPCustomCanvas ):
    inherited Create
    FCanvas := ACanvas

destructor TFPCanvasDrawer . Destroy:
    {$IFDEF USE_FTFONT}
    FreeAndNil ( FFont )
    FreeAndNil ( FMeasureFont )
    {$ENDIF}
    inherited Destroy

procedure TFPCanvasDrawer . Ellipse ( AX1 , AY1 , AX2 , AY2 : Integer ):
    FCanvas . Ellipse ( AX1 , AY1 , AX2 , AY2 )

procedure TFPCanvasDrawer . EnsureFont:
    {$IFDEF USE_FTFONT}
    if FFont = nil then:
        FFont := TFreeTypeFont . Create
        FFont . Size := DEFAULT_FONT_SIZE
        FFont . Resolution := 96
        FFont . AntiAliased := true
        //false;
        FCanvas . Font := FFont

    if FMeasureFont = nil then:
        FMeasureFont := TFreeTypeFont . Create
        FMeasureFont . Size := DEFAULT_FONT_SIZE
        FMeasureFont . Resolution := 96
        FMeasureFont . AntiAliased := false
    {$ENDIF}

procedure TFPCanvasDrawer . FillRect ( AX1 , AY1 , AX2 , AY2 : Integer ):
    // FIXME
    FCanvas . Rectangle ( AX1 , AY1 , AX2 , AY2 )

function TFPCanvasDrawer . GetBrushColor : TChartColor:
    Result := FPColorToChartColor ( FCanvas . Brush . FPColor )

function TFPCanvasDrawer . GetFontAngle : Double:
    {$IFDEF USE_FTFONT}
    Result := FFont . Angle
    // Freetype font angle is in rad.
    {$ELSE}
    Result := 0
    {$ENDIF}

function TFPCanvasDrawer . GetFontColor : TFPColor:
    Result := FCanvas . Font . FPColor

function TFPCanvasDrawer . GetFontName : String:
    Result := FCanvas . Font . Name

function TFPCanvasDrawer . GetFontSize : Integer:
    if FCanvas . Font . Size = 0 then:
        Result := DEFAULT_FONT_SIZE
    else:
        Result := FCanvas . Font . Size

function TFPCanvasDrawer . GetFontStyle : TChartFontStyles:
    Result := [ ]
    if FCanvas . Font . Bold then:
        Include ( Result , cfsBold )
    if FCanvas . Font . Italic then:
        Include ( Result , cfsItalic )
    if FCanvas . Font . Underline then:
        Include ( Result , cfsUnderline )
    if FCanvas . Font . Strikethrough then:
        Include ( Result , cfsStrikeout )

function TFPCanvasDrawer . GetPenColor : TChartColor:
    Result := FPColorToChartColor ( FCanvas . Pen . FPColor )

function TFPCanvasDrawer . GetPenStyle : TFPPenStyle:
    Result := FCanvas . Pen . Style

function TFPCanvasDrawer . GetPenWidth : Integer:
    Result := FCanvas . Pen . Width

procedure TFPCanvasDrawer . Line ( AX1 , AY1 , AX2 , AY2 : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        FCanvas . Line ( AX1 , AY1 , AX2 , AY2 )
    else:
        inc ( FPaintingPattern )
        try:
            FCanvas . Pen . Style := psSolid
            FPatternPainter . Line ( AX1 , AY1 , AX2 , AY2 )
        finally:
            dec ( FPaintingPattern )

procedure TFPCanvasDrawer . Line ( const AP1 , AP2 : TPoint ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        FCanvas . Line ( AP1 , AP2 )
    else:
        inc ( FPaintingPattern )
        try:
            FCanvas . Pen . Style := psSolid
            FPatternPainter . Line ( AP1 , AP2 )
        finally:
            dec ( FPaintingPattern )

procedure TFPCanvasDrawer . LineTo ( AX , AY : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        FCanvas . LineTo ( AX , AY )
    else:
        inc ( FPaintingPattern )
        try:
            FCanvas . Pen . Style := psSolid
            FPatternPainter . LineTo ( AX , AY )
        finally:
            dec ( FPaintingPattern )

procedure TFPCanvasDrawer . MoveTo ( AX , AY : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        FCanvas . MoveTo ( AX , AY )
    else:
        inc ( FPaintingPattern )
        try:
            FCanvas . Pen . Style := psSolid
            FPatternPainter . MoveTo ( AX , AY )
        finally:
            dec ( FPaintingPattern )

procedure TFPCanvasDrawer . Polygon ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    if ( ANumPts = Length ( APoints ) ) and ( AStartIndex = 0 ) then:
        FCanvas . Polygon ( APoints )
    else:
        FCanvas . Polygon ( CopyPoints ( APoints , AStartIndex , ANumPts ) )

procedure TFPCanvasDrawer . Polyline ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        if ( ANumPts = Length ( APoints ) ) and ( AStartIndex = 0 ) then:
            FCanvas . Polyline ( APoints )
        else:
            FCanvas . Polyline ( CopyPoints ( APoints , AStartIndex , ANumPts ) )
    else:
        inc ( FPaintingPattern )
        try:
            FCanvas . Pen . Style := psSolid
            FPatternPainter . PolyLine ( APoints , AStartIndex , ANumPts )
        finally:
            dec ( FPaintingPattern )

procedure TFPCanvasDrawer . PrepareSimplePen ( AColor : TChartColor ):
    FCanvas . Pen . FPColor := FChartColorToFPColorFunc ( AColor )
    FCanvas . Pen . Width := 1
    FCanvas . Pen . Style := psSolid

procedure TFPCanvasDrawer . PutPixel ( AX , AY : Integer ; AColor : TChartColor ):
    FCanvas . Colors [ AX , AY ] := FChartColorToFPColorFunc ( AColor )

procedure TFPCanvasDrawer . RadialPie ( AX1 , AY1 , AX2 , AY2 : Integer ; AStartAngle16Deg , AAngleLength16Deg : Integer ):
    var
        e : TEllipse
        p : TPointArray
    e . InitBoundingBox ( AX1 , AY1 , AX2 , AY2 )
    p := e . TesselateRadialPie ( Deg16ToRad ( AStartAngle16Deg ) , Deg16ToRad ( AAngleLength16Deg ) , 4 )
    Polygon ( p , 0 , Length ( p ) )

procedure TFPCanvasDrawer . Rectangle ( AX1 , AY1 , AX2 , AY2 : Integer ):
    FCanvas . Rectangle ( AX1 , AY1 , AX2 , AY2 )

procedure TFPCanvasDrawer . Rectangle ( const ARect : TRect ):
    FCanvas . Rectangle ( ARect )

procedure TFPCanvasDrawer . ResetFont:
    FCanvas . Font . Orientation := 0

procedure TFPCanvasDrawer . SetBrush ( ABrush : TFPCustomBrush ):
    AssignFPCanvasHelper ( FCanvas . Brush , ABrush )

procedure TFPCanvasDrawer . SetBrushColor ( AColor : TChartColor ):
    FCanvas . Brush . FPColor := FChartColorToFPColorFunc ( AColor )

procedure TFPCanvasDrawer . SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor ):
    FCanvas . Brush . FPColor := FChartColorToFPColorFunc ( AColor )
    FCanvas . Brush . Style := AStyle

procedure TFPCanvasDrawer . SetEnhancedBrokenLines ( AValue : Boolean ):
    if AValue then:
        if FPatternPainter = nil then:
            FPatternPainter := TChartLinePatternPainter . Create ( Self )
        FPatternPainter . Prepare ( GetPenStyle , GetPenWidth )
    else:
        FreeAndNil ( FPatternPainter )

procedure TFPCanvasDrawer . SetFont ( AFont : TFPCustomFont ):
    EnsureFont
    {$IFDEF USE_FTFONT}
    AssignFPCanvasHelper ( FFont , AFont )
    AssignFPCanvasHelper ( FMeasureFont , AFont )
    // DoCopyProps performs direct variable assignment, so call SetName by hand.
    FFont . Name := AFont . Name
    if AFont . Size = 0 then:
        FFont . Size := DEFAULT_FONT_SIZE
    else:
        FFont . Size := AFont . Size
    FFont . Angle := OrientToRad ( FGetFontOrientationFunc ( AFont ) )
    FMeasureFont . Name := FFont . Name
    FMeasureFont . Size := FFont . Size
    FMeasureFont . Angle := 0
    {$ELSE}
    Unused ( AFont )
    {$ENDIF}

procedure TFPCanvasDrawer . SetPen ( APen : TFPCustomPen ):
    AssignFPCanvasHelper ( FCanvas . Pen , APen )
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( FCanvas . Pen . Style , FCanvas . Pen . Width )

procedure TFPCanvasDrawer . SetPenColor ( AColor : TChartColor ):
    FCanvas . Pen . FPColor := FChartColorToFPColorFunc ( AColor )

procedure TFPCanvasDrawer . SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 ):
    FCanvas . Pen . Style := AStyle
    FCanvas . Pen . FPColor := FChartColorToFPColorFunc ( AColor )
    FCanvas . Pen . Width := AWidth
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( AStyle , AWidth )

procedure TFPCanvasDrawer . SetPenStyle ( AStyle : TFPPenStyle ):
    FCanvas . Pen . Style := AStyle
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( AStyle , FCanvas . Pen . Width )

procedure TFPCanvasDrawer . SetPenWidth ( AWidth : Integer ):
    FCanvas . Pen . Width := AWidth
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( FCanvas . Pen . Style , AWidth )

function TFPCanvasDrawer . SimpleTextExtent ( const AText : String ) : TPoint:
    Result := Point ( 0 , 0 )
    EnsureFont
    {$IFDEF USE_FTFONT}
    // FreeType measures the exact pixel height of characters. But the LCL font
    // has some space above and below. --> increase height bei 25%
    FCanvas . Font := FMeasureFont ; FMeasureFont . GetTextSize ( AText , Result . X , Result . Y ) ; FCanvas . Font := FFont ; Result . Y := Result . Y * 5 div 4 ; {$ELSE} FCanvas . GetTextSize ( AText , Result . X , Result . Y )
    {$ENDIF}

procedure TFPCanvasDrawer . SimpleTextOut ( AX , AY : Integer ; const AText : String ):
    {$IFDEF USE_FTFONT}
    var
        p : TPoint
        h : Integer
        {$ENDIF}
    EnsureFont
    {$IFDEF USE_FTFONT}
    // FreeType uses lower-left instead of upper-left corner as starting position.
    // --> we must correct for text height to find correct text starting point
    h := SimpleTextExtent ( 'Tg' ) . y
    // Approximately correct for the difference in text height in LCL
    // (incl enpty space below character) and freetype (exact text height).
    h := h * 3 div 4
    // Rotate text height according to font direction
    p := RotatePoint ( Point ( 0 , h ) , - FFont . Angle )
    FCanvas . TextOut ( p . X + AX , p . Y + AY , AText )
    {$ELSE}
    Unused ( AX , AY )
    Unused ( AText )
    // wp: why not call FCanvas.TextOut ???
    {$ENDIF}

procedure InitFonts:
    {$IFDEF USE_FTFONT}
    // Windows: Search path is set automatically
    InitEngine ; {$IFDEF LINUX} FontMgr . SearchPath := '/usr/share/cups/fonts/;' + '/usr/share/fonts/truetype/;' + '/usr/share/fonts/truetype/liberation/;' + '/usr/local/lib/X11/fonts/;' + GetUserDir + '.fonts/' ; {$ENDIF} {$IFDEF LCLCarbon} FontMgr . SearchPath := '/Library/Fonts/;' + '/System/Library/Fonts/;' + '/Network/Library/Fonts/;' + '~/Library/Fonts/' ; {$ENDIF} {$IFDEF LCLCocoa} FontMgr . SearchPath := '/Library/Fonts/;' + '/System/Library/Fonts/;' + '/Network/Library/Fonts/;' + '~/Library/Fonts/'
    {$ENDIF}
    {$ENDIF}

end.
