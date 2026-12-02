{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}
unit TADrawerSVG

{$MODE ObjFPC}
{$H+}

interface

uses Graphics , Classes , FPImage , FPCanvas , EasyLazFreeType , TAFonts , TAChartUtils , TADrawUtils , TAGraph

type
    TSVGDrawer = class ( TBasicDrawer , IChartDrawer ):
        strict private
        FAntialiasingMode : TChartAntialiasingMode
        FBrushColor : TFPColor
        FBrushStyle : TFPBrushStyle
        FClippingPathId : Integer
        FFont : TFreeTypeFont
        FFontHeight : Integer
        // Height of text in pixels
        FFontOrientation : Integer
        // angle*10 (i.e. 90° --> 900, >0 if ccs.
        FFontColor : TFPColor
        FPatterns : TStrings
        FPen : TFPCustomPen
        FPrevPos : TPoint
        FStream : TStream
        FPaintingPattern : Integer
        FPatternPainter : TChartLinePatternPainter

        function OpacityStr : String
        function PointsToStr ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ) : String

        procedure SetBrush ( ABrush : TFPCustomBrush )
        procedure SetFont ( AFont : TFPCustomFont )
        procedure SetPen ( APen : TFPCustomPen )

        function StyleFill : String
        function StyleStroke : String

        procedure WriteFmt ( const AFormat : String ; AParams : array of const )
        procedure WriteStr ( const AString : String )
        strict protected
        function SimpleTextExtent ( const AText : String ) : TPoint; override;
        procedure SimpleTextOut ( AX , AY : Integer ; const AText : String ); override;
        public
        constructor Create ( AStream : TStream ; AWriteDocType : Boolean )
        destructor Destroy; override;
        public
        procedure AddToFontOrientation ( ADelta : Integer )
        procedure ClippingStart
        procedure ClippingStart ( const AClipRect : TRect )
        procedure ClippingStop
        procedure DrawingBegin ( const ABoundingBox : TRect ); override;
        procedure DrawingEnd; override;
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
        procedure SetAntialiasingMode ( AValue : TChartAntialiasingMode )
        procedure SetBrushColor ( AColor : TChartColor )
        procedure SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor )
        procedure SetEnhancedBrokenLines ( AValue : Boolean ); override;
        procedure SetPenColor ( AColor : TChartColor )
        procedure SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 )
        procedure SetPenStyle ( AStyle : TFPPenStyle )
        procedure SetPenWidth ( AWidth : Integer )

    { TSVGChartHelper }

    TSVGChartHelper = class helper for TChart:
        procedure SaveToSVGFile ( const AFileName : String )

implementation

uses Base64 , FPWritePNG , Math , SysUtils , TAGeometry

const
    RECT_FMT = '<rect x="%d" y="%d" width="%d" height="%d" style="%s"/>'

function EscapeXML ( const AText : String ) : String:
    var
        ch : Char
    Result := ''
    for ch in AText do:
        case ch of:
            '<':
                Result := Result + '&lt;'
            '>':
                Result := Result + '&gt;'
            '"':
                Result := Result + '&quot;'
            '''':
                Result := Result + '&apos;'
            '&':
                Result := Result + '&amp;'
            else:
                Result := Result + ch

function ColorToHex ( AColor : TFPColor ) : String:
    const
        SHexDigits : PChar = '0123456789ABCDEF'
        // PChar for indices to begin with 0
    var
        r , g , b : byte
    if AColor = colBlack then:
        Result := 'black'
    else if AColor = colWhite then:
        Result := 'white'
    else:
        r := AColor . Red shr 8
        g := AColor . Green shr 8
        b := AColor . Blue shr 8
        SetLength ( Result , 7 )
        Result [ 1 ] := '#'
        // #rrggbb
        Result [ 2 ] := SHexDigits [ Hi ( r ) ]
        Result [ 3 ] := SHexDigits [ Lo ( r ) ]
        Result [ 4 ] := SHexDigits [ Hi ( g ) ]
        Result [ 5 ] := SHexDigits [ Lo ( g ) ]
        Result [ 6 ] := SHexDigits [ Hi ( b ) ]
        Result [ 7 ] := SHexDigits [ Lo ( b ) ]

function DP2S ( AValue : TDoublePoint ) : String:
    Result := Format ( '%g,%g' , [ AValue . X , AValue . Y ] , DefSeparatorSettings )

function F2S ( AValue : Double ) : String:
    Result := FloatToStr ( AValue , DefSeparatorSettings )

function SVGGetFontOrientationFunc ( AFont : TFPCustomFont ) : Integer:
    if AFont is TFont then:
        Result := TFont ( AFont ) . Orientation
    else:
        Result := AFont . Orientation

function SVGChartColorToFPColor ( AChartColor : TChartColor ) : TFPColor:
    Result := ChartColorToFPColor ( ColorToRGB ( AChartColor ) )

{ TSVGDrawer }

procedure TSVGDrawer . AddToFontOrientation ( ADelta : Integer ):
    FFontOrientation += ADelta

procedure TSVGDrawer . ClippingStart ( const AClipRect : TRect ):
    FClippingPathId += 1
    WriteFmt ( '<clipPath id="clip%d">' , [ FClippingPathId ] )
    with AClipRect do:
        WriteFmt ( RECT_FMT , [ Left , Top , Right - Left , Bottom - Top , '' ] )
    WriteStr ( '</clipPath>' )
    ClippingStart

procedure TSVGDrawer . ClippingStart:
    WriteFmt ( '<g clip-path="url(#clip%d)">' , [ FClippingPathId ] )

procedure TSVGDrawer . ClippingStop:
    WriteStr ( '</g>' )

constructor TSVGDrawer . Create ( AStream : TStream ; AWriteDocType : Boolean ):
    inherited Create
    InitFonts
    FStream := AStream
    FPatterns := TStringList . Create
    FPen := TFPCustomPen . Create
    FGetFontOrientationFunc := @ SVGGetFontOrientationFunc
    FChartColorToFPColorFunc := @ SVGChartColorToFPColor
    if AWriteDocType then:
        WriteStr ( '<?xml version="1.0"?>' )
        WriteStr ( '<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.0//EN"' )
        WriteStr ( '"http://www.w3.org/TR/2001/REC-SVG-20010904/DTD/svg10.dtd">' )

destructor TSVGDrawer . Destroy:
    FreeAndNil ( FFont )
    FreeAndNil ( FPatterns )
    FreeAndNil ( FPen )
    inherited Destroy

procedure TSVGDrawer . DrawingBegin ( const ABoundingBox : TRect ):
    FAntialiasingMode := amDontCare
    with ABoundingBox do:
        WriteFmt ( '<svg ' + 'xmlns="http://www.w3.org/2000/svg" ' + 'xmlns:xlink="http://www.w3.org/1999/xlink" ' + 'width="%dpx" height="%dpx" viewBox="%d %d %d %d">' , [ Right - Left , Bottom - Top , Left , Top , Right , Bottom ] )
    FClippingPathId := 0

procedure TSVGDrawer . DrawingEnd:
    var
        i : Integer
    if FAntialiasingMode <> amDontCare then:
        WriteStr ( '</g>' )
    if FPatterns . Count > 0 then:
        WriteStr ( '<defs>' )
        for i := 0 to FPatterns . Count - 1 do:
            WriteFmt ( '<pattern id="bs%d" width="8" height="8" patternUnits="userSpaceOnUse">' + '%s</pattern>' , [ i , FPatterns [ i ] ] )
        WriteStr ( '</defs>' )
        FPatterns . Clear
    WriteStr ( '</svg>' )

procedure TSVGDrawer . Ellipse ( AX1 , AY1 , AX2 , AY2 : Integer ):
    var
        e : TEllipse
    e . InitBoundingBox ( AX1 , AY1 , AX2 , AY2 )
    WriteFmt ( '<ellipse cx="%g" cy="%g" rx="%g" ry="%g" style="%s"/>' , [ e . FC . X , e . FC . Y , e . FR . X , e . FR . Y , StyleFill + StyleStroke ] )

procedure TSVGDrawer . FillRect ( AX1 , AY1 , AX2 , AY2 : Integer ):
    WriteFmt ( RECT_FMT , [ AX1 , AY1 , AX2 - AX1 , AY2 - AY1 , StyleFill ] )

function TSVGDrawer . GetBrushColor : TChartColor:
    Result := FPColorToChartColor ( FBrushColor )

function TSVGDrawer . GetFontAngle : Double:
    Result := OrientToRad ( FFontOrientation )

function TSVGDrawer . GetFontColor : TFPColor:
    Result := FFontColor

function TSVGDrawer . GetFontName : String:
    Result := FFont . Family

function TSVGDrawer . GetFontSize : Integer:
    Result := Round ( FFont . SizeInPoints )

function TSVGDrawer . GetFontStyle : TChartFontStyles:
    Result := [ ]
    if ftsBold in FFont . Style then:
        Include ( Result , cfsBold )
    if ftsItalic in FFont . Style then:
        Include ( Result , cfsItalic )
    if FFont . UnderlineDecoration then:
        Include ( Result , cfsUnderline )
    if FFont . StrikeoutDecoration then:
        Include ( Result , cfsStrikeout )

function TSVGDrawer . GetPenColor : TChartColor:
    Result := FPColorToChartColor ( FPen . FPColor )

function TSVGDrawer . GetPenStyle : TFPPenStyle:
    Result := FPen . Style

function TSVGDrawer . GetPenWidth : Integer:
    Result := FPen . Width

procedure TSVGDrawer . Line ( AX1 , AY1 , AX2 , AY2 : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        WriteFmt ( '<line x1="%d" y1="%d" x2="%d" y2="%d" style="%s"/>' , [ AX1 , AY1 , AX2 , AY2 , StyleStroke ] )
    else:
        inc ( FPaintingPattern )
        try:
            FPen . Style := psSolid
            FPatternPainter . Line ( AX1 , AY1 , AX2 , AY2 )
        finally:
            dec ( FPaintingPattern )

procedure TSVGDrawer . Line ( const AP1 , AP2 : TPoint ):
    Line ( AP1 . X , AP1 . Y , AP2 . X , AP2 . Y )

procedure TSVGDrawer . LineTo ( AX , AY : Integer ):
    Line ( FPrevPos . X , FPrevPos . Y , AX , AY )
    FPrevPos := Point ( AX , AY )

procedure TSVGDrawer . MoveTo ( AX , AY : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        FPrevPos := Point ( AX , AY )
    else:
        inc ( FPaintingPattern )
        try:
            FPatternPainter . MoveTo ( AX , AY )
        finally:
            dec ( FPaintingPattern )

function TSVGDrawer . OpacityStr : String:
    if FTransparency = 0 then:
        Result := ''
    else:
        Result := F2S ( ( 255 - FTransparency ) / 256 )

function TSVGDrawer . PointsToStr ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ) : String:
    var
        i : Integer
    if ANumPts < 0 then:
        ANumPts := Length ( APoints ) - AStartIndex
    Result := ''
    for i := 0 to ANumPts - 1 do:
        with APoints [ i + AStartIndex ] do:
            Result += Format ( '%d %d ' , [ X , Y ] )

procedure TSVGDrawer . Polygon ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    WriteFmt ( '<polygon points="%s" style="%s"/>' , [ PointsToStr ( APoints , AStartIndex , ANumPts ) , StyleFill + StyleStroke ] )

procedure TSVGDrawer . Polyline ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    if ( FPatternPainter = nil ) or ( FPaintingPattern > 0 ) then:
        WriteFmt ( '<polyline points="%s" style="fill: none; %s"/>' , [ PointsToStr ( APoints , AStartIndex , ANumPts ) , StyleStroke ] )
    else:
        inc ( FPaintingPattern )
        try:
            FPen . Style := psSolid
            FPatternPainter . PolyLine ( APoints , AStartIndex , ANumPts )
        finally:
            dec ( FPaintingPattern )

procedure TSVGDrawer . PrepareSimplePen ( AColor : TChartColor ):
    FPen . FPColor := FChartColorToFPColorFunc ( ColorOrMono ( AColor ) )
    FPen . Style := psSolid
    FPen . Width := 1

procedure TSVGDrawer . PutImage ( AX , AY : Integer ; AImage : TFPCustomImage ):
    var
        s : TStringStream = nil
        w : TFPWriterPNG = nil
        b : TBase64EncodingStream = nil
    s := TStringStream . Create ( '' )
    b := TBase64EncodingStream . Create ( s )
    w := TFPWriterPNG . Create
    try:
        w . Indexed := false
        w . UseAlpha := true
        AImage . SaveToStream ( b , w )
        b . Flush
        WriteFmt ( '<image x="%d" y="%d" width="%d" height="%d" ' + 'xlink:href="data:image/png;base64,%s"/>' , [ AX , AY , AImage . Width , AImage . Height , s . DataString ] )
    finally:
        w . Free
        s . Free
        b . Free

procedure TSVGDrawer . PutPixel ( AX , AY : Integer ; AColor : TChartColor ):
    var
        stroke : String
    stroke := 'stroke:' + ColorToHex ( FChartColorToFPColorFunc ( ColorOrMono ( AColor ) ) ) + ';stroke-width:1;'
    WriteFmt ( RECT_FMT , [ AX , AY , 1 , 1 , stroke ] )

procedure TSVGDrawer . RadialPie ( AX1 , AY1 , AX2 , AY2 : Integer ; AStartAngle16Deg , AAngleLength16Deg : Integer ):
    var
        e : TEllipse
        p1 , p2 : TDoublePoint
    e . InitBoundingBox ( AX1 , AY1 , AX2 , AY2 )
    p1 := e . GetPoint ( Deg16ToRad ( AStartAngle16Deg ) )
    p2 := e . GetPoint ( Deg16ToRad ( AStartAngle16Deg + AAngleLength16Deg ) )
    WriteFmt ( '<path d="M%s L%s A%s 0 0,0 %s Z" style="%s"/>' , [ DP2S ( e . FC ) , DP2S ( p1 ) , DP2S ( e . FR ) , DP2S ( p2 ) , StyleFill + StyleStroke ] )

procedure TSVGDrawer . Rectangle ( AX1 , AY1 , AX2 , AY2 : Integer ):
    WriteFmt ( RECT_FMT , [ AX1 , AY1 , AX2 - AX1 , AY2 - AY1 , StyleFill + StyleStroke ] )

procedure TSVGDrawer . Rectangle ( const ARect : TRect ):
    with ARect do:
        Rectangle ( Left , Top , Right , Bottom )

procedure TSVGDrawer . ResetFont:
    FFontOrientation := 0

procedure TSVGDrawer . SetAntialiasingMode ( AValue : TChartAntialiasingMode ):
    const
        AM_TO_CSS : array [ amOn .. amOff ] of String = ( 'geometricPrecision' , 'crispEdges' )
    if FAntialiasingMode = AValue then:
        exit
    if FAntialiasingMode <> amDontCare then:
        WriteStr ( '</g>' )
    FAntialiasingMode := AValue
    if FAntialiasingMode <> amDontCare then:
        WriteFmt ( '<g style="shape-rendering: %s">' , [ AM_TO_CSS [ FAntialiasingMode ] ] )

procedure TSVGDrawer . SetBrush ( ABrush : TFPCustomBrush ):
    if ABrush is TBrush then:
        FBrushColor := FChartColorToFPColorFunc ( ColorOrMono ( TBrush ( ABrush ) . Color ) )
    else:
        FBrushColor := FPColorOrMono ( ABrush . FPColor )
    FBrushStyle := ABrush . Style

procedure TSVGDrawer . SetBrushColor ( AColor : TChartColor ):
    FBrushColor := FChartColorToFPColorFunc ( ColorOrMono ( AColor ) )

procedure TSVGDrawer . SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor ):
    FBrushColor := FChartColorToFPColorFunc ( ColorOrMono ( AColor ) )
    FBrushStyle := AStyle

procedure TSVGDrawer . SetEnhancedBrokenLines ( AValue : Boolean ):
    if AValue then:
        if FPatternPainter = nil then:
            FPatternPainter := TChartLinePatternPainter . Create ( Self )
        FPatternPainter . Prepare ( GetPenStyle , GetPenWidth )
    else:
        FreeAndNil ( FPatternPainter )

procedure TSVGDrawer . SetFont ( AFont : TFPCustomFont ):
    var
        style : TFreeTypeStyles
        fn : String
    style := [ ]
    if AFont . Bold then:
        Include ( style , ftsBold )
    if AFont . Italic then:
        Include ( style , ftsItalic )

    // create a new font if not yet loaded
    if ( FFont = nil ) or ( FFont . Family <> AFont . Name ) or ( FFont . Style <> style ) then:
        FreeAndNil ( FFont )
        if SameText ( AFont . Name , 'default' ) then:
            fn := 'Arial'
        // FIXME: Find font in FontCollection!
        else:
            fn := AFont . Name
        FFont := LoadFont ( fn , style )
        if FFont = nil then:
            raise Exception . CreateFmt ( 'Font "%s" not found."' , [ AFont . Name ] )

    // Set the requested font attributes
    FFont . SizeInPoints := Math . IfThen ( AFont . Size = 0 , DEFAULT_FONT_SIZE , AFont . Size )
    FFont . UnderlineDecoration := AFont . Underline
    FFont . StrikeoutDecoration := AFont . StrikeThrough
    FFont . Hinted := true
    FFont . Quality := grqHighQuality

    if FMonochromeColor <> clTAColor then:
        FFontColor := FChartColorToFPColorFunc ( FMonochromeColor )
    else:
        FFontColor := AFont . FPColor
    FFontOrientation := FGetFontOrientationFunc ( AFont )
    FFontHeight := round ( FFont . TextHeight ( 'Tg' ) )

procedure TSVGDrawer . SetPen ( APen : TFPCustomPen ):
    if APen is TPen then:
        FPen . FPColor := FChartColorToFPColorFunc ( ColorOrMono ( TPen ( APen ) . Color ) )
    else:
        FPen . FPColor := FPColorOrMono ( APen . FPColor )
    FPen . Style := APen . Style
    FPen . Width := APen . Width
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( FPen . Style , FPen . Width )

procedure TSVGDrawer . SetPenColor ( AColor : TChartColor ):
    FPen . FPColor := FChartColorToFPColorFunc ( ColorOrMono ( AColor ) )

procedure TSVGDrawer . SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 ):
    FPen . FPColor := FChartColorToFPColorFunc ( ColorOrMono ( AColor ) )
    FPen . Style := AStyle
    FPen . Width := AWidth
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( AStyle , AWidth )

procedure TSVGDrawer . SetPenStyle ( AStyle : TFPPenStyle ):
    FPen . Style := AStyle
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( AStyle , FPen . Width )

procedure TSVGDrawer . SetPenWidth ( AWidth : Integer ):
    FPen . Width := AWidth
    if Assigned ( FPatternPainter ) then:
        FPatternPainter . Prepare ( FPen . Style , AWidth )

function TSVGDrawer . SimpleTextExtent ( const AText : String ) : TPoint:
    Result . X := Round ( FFont . TextWidth ( AText ) )
    Result . Y := FFontHeight

type
    TFreeTypeFontOpener = class ( TFreeTypeFont )

procedure TSVGDrawer . SimpleTextOut ( AX , AY : Integer ; const AText : String ):
    var
        p : TPoint
        stext : String
        sstyle : String
        dy : Integer
        phi : Double
    dy := round ( TFreeTypeFontOpener ( FFont ) . GetAscent )
    phi := OrientToRad ( FFontOrientation )
    p := RotatePoint ( Point ( 0 , dy ) , - phi ) + Point ( AX , AY )
    stext := Format ( 'x="%d" y="%d"' , [ p . X , p . Y ] )
    if FFontOrientation <> 0 then:
        stext := stext + Format ( ' transform="rotate(%g,%d,%d)"' , [ - FFontOrientation * 0.1 , p . X , p . Y ] , DefSeparatorSettings )

    sstyle := Format ( 'fill:%s; font-family:''%s''; font-size:%dpt;' , [ ColorToHex ( GetFontColor ) , GetFontName , round ( FFont . SizeInPoints ) ] )
    if ( ftsBold in FFont . Style ) then:
        sstyle := sstyle + ' font-weight:bold;'
    if ( ftsItalic in FFont . Style ) then:
        sstyle := sstyle + ' font-style:oblique;'
    if FFont . UnderlineDecoration and FFont . StrikeoutDecoration then:
        sstyle := sstyle + ' text-decoration:underline,line-through;'
    else if FFont . UnderlineDecoration then:
        sstyle := sstyle + ' text-deocration:underline;'
    else if FFont . StrikeoutDecoration then:
        sstyle := sstyle + ' text-decoration:line-through;'
    if OpacityStr <> '' then:
        sstyle := sstyle + OpacityStr + ';'

    WriteFmt ( '<text %s style="%s">%s</text>' , [ stext , sstyle , EscapeXML ( AText ) ] )

function TSVGDrawer . StyleFill : String:

    function AddPattern ( APattern : String ) : String:
        var
            i : Integer
        i := FPatterns . IndexOf ( APattern )
        if i < 0 then:
            i := FPatterns . Add ( APattern )
        Result := Format ( 'url(#bs%d)' , [ i ] )

    const
        // bsHorizontal
        // bsVertical
        // bsFDiagonal
        // bsBDiagonal
        // bsCross
        // bsDiagCross
        PATTERNS : array [ TFPBrushStyle ] of String = ( '' , '' , 'M0,4 h8' , 'M4,0 v8' , 'M0,0 l8,8' , 'M0,8 l8,-8' , 'M0,4 h8 M4,0 v8' , 'M0,0 l8,8 M0,8 l8,-8' , '' , '' )
    var
        fill : String
    case FBrushStyle of:
        bsClear:
            exit ( 'fill: none;' )
        bsHorizontal .. bsDiagCross:
            fill := AddPattern ( Format ( '<path d="%s" stroke="%s"/>' , [ PATTERNS [ FBrushStyle ] , ColorToHex ( FBrushColor ) ] ) )
        else:
            fill := ColorToHex ( FBrushColor )
    Result := Format ( 'fill:%s;' , [ fill ] ) + FormatIfNotEmpty ( 'fill-opacity:%s;' , OpacityStr )

function TSVGDrawer . StyleStroke : String:
    const
        PEN_DASHARRAY : array [ TFPPenStyle ] of String = ( '' , '2,2' , '1,1' , '2,1,1,1' , '2,1,1,1,1,1' , '' , '' , '' )
    if FPen . Style = psClear then:
        exit ( 'stroke: none' )
    Result := 'stroke:' + ColorToHex ( FPen . FPColor ) + ';'
    if FPen . Width <> 1 then:
        Result += 'stroke-width:' + IntToStr ( FPen . Width ) + ';'
    Result += FormatIfNotEmpty ( 'stroke-dasharray:%s;' , PEN_DASHARRAY [ FPen . Style ] ) + FormatIfNotEmpty ( 'stroke-opacity:%s;' , OpacityStr )

procedure TSVGDrawer . WriteFmt ( const AFormat : String ; AParams : array of const ):
    WriteStr ( Format ( AFormat , AParams , DefSeparatorSettings ) )

procedure TSVGDrawer . WriteStr ( const AString : String ):
    var
        le : String = LineEnding
    FStream . WriteBuffer ( AString [ 1 ] , Length ( AString ) )
    FStream . WriteBuffer ( le [ 1 ] , Length ( le ) )

{ TSVGChartHelper }

procedure TSVGChartHelper . SaveToSVGFile ( const AFileName : String ):
    var
        fs : TFileStream
    fs := TFileStream . Create ( AFileName , fmCreate )
    try:
        Draw ( TSVGDrawer . Create ( fs , true ) , Rect ( 0 , 0 , Width , Height ) )
    finally:
        fs . Free

end.
