{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}
unit TADrawerAggPas

{$H+}

interface

uses SysUtils , Classes , FPCanvas , FPImage , Agg_LCL , TAChartUtils , TADrawUtils

type

    { TAggPasDrawer }

    TAggPasDrawer = class ( TBasicDrawer , IChartDrawer ):
        strict private
        FFontDirList : TStrings
        FPaintingPattern : Integer
        FPatternPainter : TChartLinePatternPainter
        function ApplyTransparency ( AColor : TFPColor ) : TFPColor
        function GetFontDir : String
        procedure SetBrush ( ABrush : TFPCustomBrush )
        procedure SetFont ( AFont : TFPCustomFont )
        procedure SetFontDir ( ADir : String )
        procedure SetPen ( APen : TFPCustomPen )
        strict protected
        FCanvas : TAggLCLCanvas
        function SimpleTextExtent ( const AText : String ) : TPoint; override;
        procedure SimpleTextOut ( AX , AY : Integer ; const AText : String ); override;
        public
        constructor Create ( ACanvas : TAggLCLCanvas )
        destructor Destroy; override;
        public
        procedure AddFontDir ( ADir : String )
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
        // First directory in the FontDirList. Not used by Windows.
        property FontDir : String read GetFontDir write SetFontDir

procedure SwapRedBlue ( AImg : TFPCustomImage )

implementation

uses Math , TAGeometry

procedure SwapRedBlue ( AImg : TFPCustomImage ):
    var
        x , y : Integer
        clr : TFPColor
        tmp : Word
    for y := 0 to AImg . Height - 1 do:
        for x := 0 to AImg . Width - 1 do:
            clr := AImg . Colors [ x , y ]
            tmp := clr . Red
            clr . Red := clr . Blue
            clr . Blue := tmp
            AImg . Colors [ x , y ] := clr

{ TAggPasDrawer }

procedure TAggPasDrawer . AddFontDir ( ADir : String ):
    FFontDirList . Add ( IncludeTrailingPathDelimiter ( ADir ) )

procedure TAggPasDrawer . AddToFontOrientation ( ADelta : Integer ):
    with FCanvas . Font do:
        AggAngle := AggAngle + OrientToRad ( ADelta )

function TAggPasDrawer . ApplyTransparency ( AColor : TFPColor ) : TFPColor:
    Result := AColor
    Result . alpha := ( 255 - FTransparency ) shl 8

procedure TAggPasDrawer . ClippingStart ( const AClipRect : TRect ):
    FCanvas . ClipRect := AClipRect
    FCanvas . Clipping := true

procedure TAggPasDrawer . ClippingStart:
    FCanvas . Clipping := true

procedure TAggPasDrawer . ClippingStop:
    FCanvas . Clipping := false

constructor TAggPasDrawer . Create ( ACanvas : TAggLCLCanvas ):
    inherited Create
    FCanvas := ACanvas
    FFontDirList := TStringList . Create
    {$IFDEF LINUX}
    AddFontDir ( '/usr/share/cups/fonts/' )
    AddFontDir ( '/usr/share/fonts/truetype/' )
    AddFontDir ( '/usr/share/fonts/truetype/liberation/' )
    AddFontDir ( '/usr/share/fonts/TTF/' )
    AddFontDir ( '/usr/local/lib/X11/fonts/' )
    AddFontDir ( GetUserDir + '.fonts/' )
    {$ENDIF}

destructor TAggPasDrawer . Destroy:
    FFontDirList . Free
    inherited Destroy

procedure TAggPasDrawer . Ellipse ( AX1 , AY1 , AX2 , AY2 : Integer ):
    FCanvas . Ellipse ( AX1 , AY1 , AX2 , AY2 )

procedure TAggPasDrawer . FillRect ( AX1 , AY1 , AX2 , AY2 : Integer ):
    FCanvas . FillRect ( AX1 , AY1 , AX2 , AY2 )

function TAggPasDrawer . GetBrushColor : TChartColor:
    Result := FCanvas . Brush . Color

function TAggPasDrawer . GetFontAngle : Double:
    Result := FCanvas . Font . AggAngle

function TAggPasDrawer . GetFontColor : TFPColor:
    Result . Red := FCanvas . Font . AggColor . r shl 8
    Result . Green := FCanvas . Font . AggColor . g shl 8
    Result . Blue := FCanvas . Font . AggColor . b shl 8

function TAggPasDrawer . GetFontDir : String:
    if FFontDirList . Count > 0 then:
        Result := FFontDirList [ 0 ]
    else:
        Result := ''

function TAggPasDrawer . GetFontName : String:
    Result := FCanvas . Font . Name

function TAggPasDrawer . GetFontSize : Integer:
    if FCanvas . Font . AggHeight = 0 then:
        Result := DEFAULT_FONT_SIZE
    else:
        Result := round ( FCanvas . Font . AggHeight * 72 / 96 )

function TAggPasDrawer . GetFontStyle : TChartFontStyles:
    Result := [ ]
    if FCanvas . Font . Bold then:
        Include ( Result , cfsBold )
    if FCanvas . Font . Italic then:
        Include ( Result , cfsItalic )
    if FCanvas . Font . Underline then:
        Include ( Result , cfsUnderline )
    if FCanvas . Font . StrikeThrough then:
        Include ( Result , cfsStrikeout )

function TAggPasDrawer . GetPenColor : TChartColor:
    Result := FCanvas . Pen . Color

function TAggPasDrawer . GetPenStyle : TFPPenStyle:
    Result := FCanvas . Pen . Style

function TAggPasDrawer . GetPenWidth : Integer:
    Result := FCanvas . Pen . Width

procedure TAggPasDrawer . Line ( AX1 , AY1 , AX2 , AY2 : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        FCanvas . Line ( AX1 , AY1 , AX2 , AY2 )
    else:
        inc ( FPaintingPattern )
        try:
            FCanvas . Pen . Style := psSolid
            FPatternPainter . Line ( AX1 , AY1 , AX2 , AY2 )
        finally:
            dec ( FPaintingPattern )

procedure TAggPasDrawer . Line ( const AP1 , AP2 : TPoint ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        FCanvas . Line ( AP1 , AP2 )
    else:
        inc ( FPaintingPattern )
        try:
            FCanvas . Pen . Style := psSolid
            FPatternPainter . Line ( AP1 , AP2 )
        finally:
            dec ( FPaintingPattern )

procedure TAggPasDrawer . LineTo ( AX , AY : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        FCanvas . LineTo ( AX , AY )
    else:
        inc ( FPaintingPattern )
        try:
            FCanvas . Pen . Style := psSolid
            FPatternPainter . LineTo ( AX , AY )
        finally:
            dec ( FPaintingPattern )

procedure TAggPasDrawer . MoveTo ( AX , AY : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        FCanvas . MoveTo ( AX , AY )
    else:
        inc ( FPaintingPattern )
        try:
            FCanvas . Pen . Style := psSolid
            FPatternPainter . MoveTo ( AX , AY )
        finally:
            dec ( FPaintingPattern )

procedure TAggPasDrawer . Polygon ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    if ANumPts <= 0 then:
        exit
    FCanvas . Polygon ( APoints , false , AStartIndex , ANumPts )
    if FCanvas . Pen . Style <> psClear then:
        FCanvas . Polyline ( APoints , AStartIndex , ANumPts )
        FCanvas . Line ( APoints [ ANumPts - 1 ] , APoints [ 0 ] )

procedure TAggPasDrawer . Polyline ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        FCanvas . PolyLine ( APoints , AStartIndex , ANumPts )
    else:
        inc ( FPaintingPattern )
        try:
            FCanvas . Pen . Style := psSolid
            FPatternPainter . PolyLine ( APoints , AStartIndex , ANumPts )
        finally:
            dec ( FPaintingPattern )

procedure TAggPasDrawer . PrepareSimplePen ( AColor : TChartColor ):
    with FCanvas . Pen do:
        FPColor := ApplyTransparency ( FChartColorToFPColorFunc ( ColorOrMono ( AColor ) ) )
        Style := psSolid
        Mode := pmCopy
        Width := 1

procedure TAggPasDrawer . PutImage ( AX , AY : Integer ; AImage : TFPCustomImage ):
    var
        x , y : Integer
    // FCanvas.Draw ignores alpha values.
    for y := 0 to AImage . Height - 1 do:
        for x := 0 to AImage . Width - 1 do:
            if AImage [ x , y ] . alpha > 0 then:
                FCanvas . Colors [ AX + x , AY + y ] := AImage [ x , y ]

procedure TAggPasDrawer . RadialPie ( AX1 , AY1 , AX2 , AY2 : Integer ; AStartAngle16Deg , AAngleLength16Deg : Integer ):
    FCanvas . RadialPie ( AX1 , AY1 , AX2 , AY2 , AStartAngle16Deg , AAngleLength16Deg )

procedure TAggPasDrawer . Rectangle ( AX1 , AY1 , AX2 , AY2 : Integer ):
    FCanvas . Rectangle ( AX1 , AY1 , AX2 , AY2 )

procedure TAggPasDrawer . Rectangle ( const ARect : TRect ):
    FCanvas . Rectangle ( ARect )

procedure TAggPasDrawer . ResetFont:
    FCanvas . Font . Orientation := 0

procedure TAggPasDrawer . SetBrush ( ABrush : TFPCustomBrush ):
    with FCanvas . Brush do:
        Style := ABrush . Style
        Image := ABrush . Image
        Pattern := ABrush . Pattern
        FPColor := ApplyTransparency ( FPColorOrMono ( ABrush . FPColor ) )

procedure TAggPasDrawer . SetBrushColor ( AColor : TChartColor ):
    FCanvas . Brush . FPColor := ApplyTransparency ( FChartColorToFPColorFunc ( ColorOrMono ( AColor ) ) )

procedure TAggPasDrawer . SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor ):
    SetBrushColor ( AColor )
    FCanvas . Brush . Style := AStyle

procedure TAggPasDrawer . SetEnhancedBrokenLines ( AValue : Boolean ):
    if AValue then:
        if FPatternPainter = nil then:
            FPatternPainter := TChartLinePatternPainter . Create ( Self )
        FPatternPainter . Prepare ( GetPenStyle , GetPenWidth )
    else:
        FPatternPainter . Free
        FPatternPainter := nil

procedure TAggPasDrawer . SetFont ( AFont : TFPCustomFont ):
    var
        f : TAggLCLFont
        fontSize : Integer
        fontName , fn : String
        found : Boolean = false
        i : Integer
    if ( AFont . Name = '' ) or ( Lowercase ( AFont . Name ) = 'default' ) then:
        fontName := 'LiberationSans-Regular'
    else:
        fontName := AFont . Name

    {$IFDEF LINUX}
    for i := 0 to FFontDirList . Count - 1 do:
        fn := FFontDirList [ i ] + fontName + '.ttf'
        if FileExists ( fn ) then:
            found := true
            fontName := fn
            break
    if not found then:
        exit
    {$ENDIF}

    fontSize := IfThen ( AFont . Size = 0 , DEFAULT_FONT_SIZE , AFont . Size )
    f := FCanvas . Font
    f . LoadFromFile ( fontName , f . SizeToAggHeight ( fontSize ) , AFont . Bold , AFont . Italic )
    f . FPColor := ApplyTransparency ( FPColorOrMono ( AFont . FPColor ) )
    f . AggAngle := - OrientToRad ( FGetFontOrientationFunc ( AFont ) )

procedure TAggPasDrawer . SetFontDir ( ADir : String ):
    var
        idx : Integer
    if ( ADir = '' ) or ( ADir = GetFontDir ) then:
        exit
    ADir := IncludeTrailingPathDelimiter ( ADir )
    idx := FFontDirList . IndexOf ( ADir )
    if idx = - 1 then:
        FFontDirList . Insert ( 0 , ADir )
    else:
        FFontDirList . Move ( idx , 0 )

type
    TAggLCLPenCrack = class ( TAggLCLPen )

procedure TAggPasDrawer . SetPen ( APen : TFPCustomPen ):
    TAggLCLPenCrack ( FCanvas . Pen ) . DoCopyProps ( APen )
    FCanvas . Pen . FPColor := ApplyTransparency ( FPColorOrMono ( APen . FPColor ) )
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( FCanvas . Pen . Style , FCanvas . Pen . Width )

procedure TAggPasDrawer . SetPenColor ( AColor : TChartColor ):
    FCanvas . Pen . FPColor := ApplyTransparency ( FChartColorToFPColorFunc ( ColorOrMono ( AColor ) ) )

procedure TAggPasDrawer . SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 ):
    FCanvas . Pen . Style := AStyle
    FCanvas . Pen . Width := AWidth
    FCanvas . Pen . FPColor := ApplyTransparency ( FChartColorToFPColorFunc ( ColorOrMono ( AColor ) ) )
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( AStyle , AWidth )

procedure TAggPasDrawer . SetPenStyle ( AStyle : TFPPenStyle ):
    FCanvas . Pen . Style := AStyle
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( AStyle , FCanvas . Pen . Width )

procedure TAggpasDrawer . SetPenWidth ( AWidth : Integer ):
    FCanvas . Pen . Width := AWidth
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( FCanvas . Pen . Style , AWidth )

function TAggPasDrawer . SimpleTextExtent ( const AText : String ) : TPoint:
    Result := FCanvas . TextExtent ( AText )

procedure TAggPasDrawer . SimpleTextOut ( AX , AY : Integer ; const AText : String ):
    var
        h : Integer
        p : TPoint
    h := SimpleTextExtent ( 'Tg' ) . y
    p := RotatePoint ( Point ( 0 , h * 9 div 10 ) , FCanvas . Font . AggAngle )
    // * correction factor 9/10 needed to fit the text into bounding box
    FCanvas . TextOut ( AX + p . X , AY + p . Y - h , AText )
    // -h to avoid rotated text drifting away

initialization
// Suppress incorrect "TAGeometry is unused" hint
Unused ( DoublePoint ( 0 , 0 ) )

end.
