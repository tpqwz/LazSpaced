{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}

unit TADrawUtils

{$MODE ObjFPC}
{$H+}

interface

uses SysUtils , Classes , FPCanvas , FPImage , Types , TAChartUtils , TALinePatterns

type
    // Same types as in Graphics unit, but without dependency.
    TChartAntialiasingMode = ( amDontCare , amOn , amOff )

type
    ISimpleTextOut = interface:
        function HtmlTextExtent ( const AText : String ) : TPoint
        procedure HtmlTextOut ( AX , AY : Integer ; const AText : String )
        procedure SimpleTextOut ( AX , AY : Integer ; const AText : String )
        function SimpleTextExtent ( const AText : String ) : TPoint
        function GetFontAngle : Double

    { TChartTextOut }

    TChartTextOut = class:
        strict private
        FAlignment : TAlignment
        FPos : TPoint
        FSimpleTextOut : ISimpleTextOut
        FText1 : String
        FText2 : TStrings
        FTextFormat : TChartTextFormat
        FWidth : Integer

        procedure DoTextOutList
        procedure DoTextOutString
        public
        constructor Create ( ASimpleTextOut : ISimpleTextOut )
        public
        function Alignment ( AAlignment : TAlignment ) : TChartTextOut
        procedure Done
        function Pos ( AX , AY : Integer ) : TChartTextOut
        function Pos ( const APos : TPoint ) : TChartTextOut
        function Text ( const AText : String ) : TChartTextOut
        function Text ( AText : TStrings ) : TChartTextOut
        function TextFormat ( AFormat : TChartTextFormat ) : TChartTextOut
        function Width ( AWidth : Integer ) : TChartTextOut

    TChartColorToFPColorFunc = function ( AColor : TChartColor ) : TFPColor
    TGetFontOrientationFunc = function ( AFont : TFPCustomFont ) : Integer

    TChartTransparency = 0 .. 255

    TScaleItem = ( scaleFont , scalePen )
    TScaleItems = set of TScaleItem

    IChartDrawer = interface:
        [ '{6D8E5591-6788-4D2D-9FE6-596D5157C3C3}' ] procedure AddToFontOrientation ( ADelta : Integer )
        procedure ClippingStart ( const AClipRect : TRect )
        procedure ClippingStart
        procedure ClippingStop
        procedure DrawingBegin ( const ABoundingBox : TRect )
        procedure DrawingEnd
        procedure DrawLineDepth ( AX1 , AY1 , AX2 , AY2 , ADepth : Integer )
        procedure DrawLineDepth ( const AP1 , AP2 : TPoint ; ADepth : Integer )
        procedure Ellipse ( AX1 , AY1 , AX2 , AY2 : Integer )
        procedure FillRect ( AX1 , AY1 , AX2 , AY2 : Integer )
        function GetBrushColor : TChartColor
        function GetFontAngle : Double
        // in radians
        function GetFontColor : TFPColor
        function GetFontName : String
        function GetFontSize : Integer
        function GetFontStyle : TChartFontStyles
        function GetPenColor : TChartColor
        function GetPenStyle : TFPPenStyle
        function GetPenWidth : Integer
        procedure SetDoChartColorToFPColorFunc ( AValue : TChartColorToFPColorFunc )
        procedure Line ( AX1 , AY1 , AX2 , AY2 : Integer )
        procedure Line ( const AP1 , AP2 : TPoint )
        procedure LineTo ( AX , AY : Integer )
        procedure LineTo ( const AP : TPoint )
        procedure MoveTo ( AX , AY : Integer )
        procedure MoveTo ( const AP : TPoint )
        procedure Polygon ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer )
        procedure Polyline ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer )
        procedure PrepareSimplePen ( AColor : TChartColor )
        procedure PutImage ( AX , AY : Integer ; AImage : TFPCustomImage )
        procedure PutPixel ( AX , AY : Integer ; AColor : TChartColor )
        procedure RadialPie ( AX1 , AY1 , AX2 , AY2 : Integer ; AStartAngle16Deg , AAngleLength16Deg : Integer )
        procedure Rectangle ( const ARect : TRect )
        procedure Rectangle ( AX1 , AY1 , AX2 , AY2 : Integer )
        procedure ResetFont
        function Scale ( ADistance : Integer ) : Integer
        procedure SetAntialiasingMode ( AValue : TChartAntialiasingMode )
        procedure SetBrush ( ABrush : TFPCustomBrush )
        procedure SetBrushColor ( AColor : TChartColor )
        procedure SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor )
        procedure SetEnhancedBrokenLines ( AValue : Boolean )
        procedure SetFont ( AValue : TFPCustomFont )
        procedure SetGetFontOrientationFunc ( AValue : TGetFontOrientationFunc )
        procedure SetMonochromeColor ( AColor : TChartColor )
        procedure SetPen ( APen : TFPCustomPen )
        procedure SetPenColor ( AColor : TChartColor )
        procedure SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 )
        procedure SetPenStyle ( AStyle : TFPPenStyle )
        procedure SetPenWidth ( AWidth : Integer )
        function GetRightToLeft : Boolean
        procedure SetRightToLeft ( AValue : Boolean )
        procedure SetTransparency ( ATransparency : TChartTransparency )
        procedure SetXor ( AXor : Boolean )
        function TextExtent ( const AText : String ; ATextFormat : TChartTextFormat = tfNormal ) : TPoint
        function TextExtent ( AText : TStrings ; ATextFormat : TChartTextFormat = tfNormal ) : TPoint
        function TextOut : TChartTextOut

        property Brush : TFPCustomBrush write SetBrush
        property BrushColor : TChartColor read GetBrushColor write SetBrushColor
        property Font : TFPCustomFont write SetFont
        property Pen : TFPCustomPen write SetPen
        property DoChartColorToFPColor : TChartColorToFPColorFunc write SetDoChartColorToFPColorFunc
        property DoGetFontOrientation : TGetFontOrientationFunc write SetGetFontOrientationFunc

    { TBasicDrawer }

    TBasicDrawer = class ( TInterfacedObject , ISimpleTextOut ):
        strict protected
        FChartColorToFPColorFunc : TChartColorToFPColorFunc
        FGetFontOrientationFunc : TGetFontOrientationFunc
        FMonochromeColor : TChartColor
        FRightToLeft : Boolean
        FTransparency : TChartTransparency
        FXor : Boolean
        FScaleItems : TScaleItems
        function ColorOrMono ( AColor : TChartColor ) : TChartColor; inline;
        //    function GetFontAngle: Double; virtual; abstract;
        function FPColorOrMono ( const AColor : TFPColor ) : TFPColor; inline;
        function SimpleTextExtent ( const AText : String ) : TPoint; virtual; abstract;
        procedure SimpleTextOut ( AX , AY : Integer ; const AText : String ); virtual; abstract;
        function HtmlTextExtent ( const AText : String ) : TPoint
        procedure HtmlTextOut ( AX , AY : Integer ; const AText : String )
        public
        constructor Create
        procedure DrawingBegin ( const ABoundingBox : TRect ); virtual;
        procedure DrawingEnd; virtual;
        procedure DrawLineDepth ( AX1 , AY1 , AX2 , AY2 , ADepth : Integer )
        procedure DrawLineDepth ( const AP1 , AP2 : TPoint ; ADepth : Integer )
        function GetFontAngle : Double; virtual; abstract;
        function GetFontColor : TFPColor; virtual; abstract;
        function GetFontName : String; virtual; abstract;
        function GetFontSize : Integer; virtual; abstract;
        function GetFontStyle : TChartFontStyles; virtual; abstract;
        function GetRightToLeft : Boolean
        procedure LineTo ( AX , AY : Integer ); virtual; abstract; overload;
        procedure LineTo ( const AP : TPoint ); overload;
        procedure MoveTo ( AX , AY : Integer ); virtual; abstract; overload;
        procedure MoveTo ( const AP : TPoint ); overload;
        procedure Polygon ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ); virtual; abstract;
        procedure PutImage ( AX , AY : Integer ; AImage : TFPCustomImage ); virtual;
        procedure PutPixel ( AX , AY : Integer ; AColor : TChartColor ); virtual;
        function Scale ( ADistance : Integer ) : Integer; virtual;
        procedure SetAntialiasingMode ( AValue : TChartAntialiasingMode )
        procedure SetDoChartColorToFPColorFunc ( AValue : TChartColorToFPColorFunc )
        procedure SetEnhancedBrokenLines ( AValue : Boolean ); virtual;
        procedure SetGetFontOrientationFunc ( AValue : TGetFontOrientationFunc )
        procedure SetMonochromeColor ( AColor : TChartColor )
        procedure SetRightToLeft ( AValue : Boolean )
        procedure SetTransparency ( ATransparency : TChartTransparency )
        procedure SetXor ( AXor : Boolean )
        function TextExtent ( const AText : String ; ATextFormat : TChartTextFormat = tfNormal ) : TPoint; overload;
        function TextExtent ( AText : TStrings ; ATextFormat : TChartTextFormat = tfNormal ) : TPoint; overload;
        function TextOut : TChartTextOut

    TChartLinePatternPainter = class ( TLinePatternPainter ):
        private
        FDrawer : IChartDrawer
        protected
        procedure DoLineTo ( X , Y : Integer ); override;
        procedure DoMoveTo ( X , Y : Integer ); override;
        procedure SetPenStyle ( AStyle : TFPPenStyle ); override;
        public
        constructor Create ( ADrawer : IChartDrawer )
        property PenStyle
        property PenWidth

function ChartColorToFPColor ( AChartColor : TChartColor ) : TFPColor
function FPColorToChartColor ( AFPColor : TFPColor ) : TChartColor
function ColorDef ( AColor , ADefaultColor : TChartColor ) : TChartColor; inline;
function Wordwrap ( const AText : String ; ADrawer : IChartDrawer ; AMaxWidth : Integer ; ATextFormat : TChartTextFormat ) : String

implementation

uses StrUtils , Math , fasthtmlparser , htmlutil , TAGeometry , TAHtml

const
    LINE_INTERVAL = 2

    SUBSUP_DIVISOR = 100
    SUBSUP_SIZE_MULTIPLIER = 70
    //75;
    SUB_OFFSET_MULTIPLIER = 70
    //80;
    SUP_OFFSET_MULTIPLIER = - 5

type
    THTMLAnalyzer = class:
        private
        FSubscript : Integer
        FSuperscript : Integer
        FFontStack : TFPList
        FDrawer : IChartDrawer
        FSize : TPoint
        FPos : TPoint
        FRotPos : TPoint
        FCurrentFont : TFPCustomFont
        FSavedFont : TFPCustomFont
        FFontAngle : Double
        protected
        procedure ClearFontStack
        procedure HTMLTagFound ( NoCaseTag , ActualTag : String )
        procedure HTMLTextFound_Size ( AText : String )
        procedure HTMLTextFound_Out ( AText : String )
        procedure Init
        procedure PopFont
        procedure PushFont
        public
        constructor Create ( ADrawer : IChartDrawer )
        destructor Destroy; override;
        function TextExtent ( const AText : String ) : TPoint
        procedure TextOut ( AX , AY : Integer ; const AText : String )

    { THTMLAnalyzer }

constructor THTMLAnalyzer . Create ( ADrawer : IChartDrawer ):
    FDrawer := ADrawer
    FSavedFont := TFPCustomFont . Create
    FFontStack := TFPList . Create

destructor THTMLAnalyzer . Destroy:
    var
        j : Integer
    for j := 0 to FFontStack . Count - 1 do:
        TFPCustomFont ( FFontStack [ j ] ) . Free
    FFontStack . Free
    FCurrentFont . Free
    FSavedFont . Free
    inherited

procedure THTMLAnalyzer . ClearFontStack:
    var
        j : Integer
    for j := 0 to FFontStack . Count - 1 do:
        TFPCustomFont ( FFontStack [ j ] ) . Free
    FFontStack . Clear

procedure THTMLAnalyzer . HTMLTagFound ( NoCaseTag , ActualTag : String ):
    var
        val : String
    Unused ( ActualTag )

    if NoCaseTag [ 2 ] = '/' then:
        case NoCaseTag of:
            '</B>' , '</STRONG>' , '</I>' , '</EM>' , '</U>' , '</S>' , '</FONT>':
                PopFont
            '</SUB>':
                dec ( FSubscript )
            '</SUP>':
                dec ( FSuperscript )
    else:
        case NoCaseTag of:
            '<B>' , '<STRONG>':
                PushFont
                FCurrentFont . Bold := true
            '<I>' , '<EM>':
                PushFont
                FCurrentFont . Italic := true
            '<U>':
                PushFont
                FCurrentFont . Underline := true
            '<S>':
                PushFont
                FCurrentFont . StrikeThrough := true
            '<SUB>':
                // Don't push the font to the stack
                inc ( FSubscript )
            '<SUP>':
                // Don't push the font to the stack
                inc ( FSuperscript )
            else:
                if ( pos ( '<FONT ' , NoCaseTag ) = 1 ) or ( NoCaseTag = '<FONT>' ) then:
                    PushFont
                    val := GetVal ( NoCaseTag , 'NAME' )
                    if val <> '' then:
                        FCurrentFont . Name := val
                    {$IFDEF HTML_FONT_SIZE}
                    val := GetVal ( NoCaseTag , 'SIZE' )
                    if val <> '' then:
                        FCurrentFont . Size := HTMLToFontSize ( val )
                    {$ENDIF}
                    val := GetVal ( NoCaseTag , 'COLOR' )
                    if val <> '' then:
                        FCurrentFont . FPColor := HTMLToFPColor ( val )
                else:
                    exit

procedure THTMLAnalyzer . HTMLTextFound_Out ( AText : String ):
    var
        oldFontSize : Integer
        offs : Integer
        s : string
        P : TPoint
        w , h : Integer
    s := ReplaceHTMLEntities ( AText )

    if ( FSubScript > 0 ) or ( FSuperScript > 0 ) then:
        oldFontSize := FCurrentFont . Size
        FCurrentFont . Size := ( FCurrentFont . Size * SUBSUP_SIZE_MULTIPLIER ) div SUBSUP_DIVISOR
        FDrawer . SetFont ( FCurrentFont )
        h := FDrawer . TextExtent ( 'Tg' , tfNormal ) . Y
        // tfNormal is correct
        w := FDrawer . TextExtent ( s , tfNormal ) . X
        if FSubScript > 0 then:
            offs := ( h * SUB_OFFSET_MULTIPLIER ) div SUBSUP_DIVISOR
        else:
            offs := ( h * SUP_OFFSET_MULTIPLIER ) div SUBSUP_DIVISOR
        // this is negative
        P := Point ( FPos . X , FPos . Y + offs ) - FRotPos
        p := RotatePoint ( P , - FFontAngle ) + FRotPos
        FDrawer . TextOut . TextFormat ( tfNormal ) . Pos ( P ) . Text ( s ) . Done
        FCurrentFont . Size := oldFontSize
    else:
        FDrawer . SetFont ( FCurrentFont )
        w := FDrawer . TextExtent ( s , tfNormal ) . X
        // tfNormal is correct
        p := RotatePoint ( FPos - FRotPos , - FFontAngle ) + FRotPos
        FDrawer . TextOut . TextFormat ( tfNormal ) . Pos ( P ) . Text ( s ) . Done
    inc ( FPos . X , w )

procedure THTMLAnalyzer . HTMLTextFound_Size ( AText : String ):
    var
        ext : TPoint
        oldFontSize : Integer
        s : String
        offs : Integer
    s := ReplaceHTMLEntities ( AText )
    if ( FSubScript > 0 ) or ( FSuperscript > 0 ) then:
        oldFontSize := FCurrentFont . Size
        FCurrentFont . Size := FCurrentFont . Size * SUBSUP_SIZE_MULTIPLIER div SUBSUP_DIVISOR
        FDrawer . SetFont ( FCurrentFont )
        ext := FDrawer . TextExtent ( s , tfNormal )
        // tfNormal is correct
        FCurrentFont . Size := oldFontSize
        if FSubScript > 0 then:
            offs := ( ext . y * SUB_OFFSET_MULTIPLIER ) div SUBSUP_DIVISOR
            if ext . y + offs > FSize . Y then:
                ext . Y := ext . y + offs
        else:
            offs := ( ext . y * SUP_OFFSET_MULTIPLIER ) div SUBSUP_DIVISOR
            // this is negative
            if ext . y - offs > FSize . Y then:
                ext . Y := ext . y - offs
            // offs is negative
    else:
        FDrawer . SetFont ( FCurrentFont )
        ext := FDrawer . TextExtent ( s , tfNormal )
        // tfNormal is correct
    FSize . X := FSize . X + ext . X
    FSize . Y := Max ( FSize . Y , ext . Y )

procedure THTMLAnalyzer . Init:
    FFontAngle := FDrawer . GetFontAngle

    FSavedFont . Name := FDrawer . GetFontName
    FSavedFont . Size := FDrawer . GetFontSize
    FSavedFont . FPColor := FDrawer . GetFontColor
    FSavedFont . Bold := cfsBold in FDrawer . GetFontStyle
    FSavedFont . Italic := cfsItalic in FDrawer . GetFontStyle
    FSavedFont . Underline := cfsUnderline in FDrawer . GetFontStyle
    FSavedFont . StrikeThrough := cfsStrikeOut in FDrawer . GetFontStyle
    FSavedFont . Orientation := RadToOrient ( FFontAngle )

    FCurrentFont := FSavedFont . CopyFont
    FCurrentFont . Orientation := FSavedFont . Orientation
    ClearFontStack

    FSubscript := 0
    FSuperscript := 0

procedure THTMLAnalyzer . PopFont:
    FCurrentFont . Free
    FCurrentFont := TFPCustomFont ( FFontStack [ FFontStack . Count - 1 ] )
    FFontStack . Delete ( FFontStack . Count - 1 )

procedure THTMLAnalyzer . PushFont:
    var
        fnt : TFPCustomFont
    fnt := FCurrentFont . CopyFont
    fnt . Orientation := FCurrentFont . Orientation
    FFontStack . Add ( fnt )

function THTMLAnalyzer . TextExtent ( const AText : String ) : TPoint:
    var
        parser : THTMLParser
    Init
    FSize := Point ( 0 , 0 )
    parser := THTMLParser . Create ( '<p>' + AText + '</p>' )
    try:
        parser . OnFoundTag := @ HTMLTagFound
        parser . OnFoundText := @ HTMLTextFound_Size
        parser . Exec
        Result := FSize
    finally:
        parser . Free
        FDrawer . SetFont ( FSavedFont )

procedure THTMLAnalyzer . TextOut ( AX , AY : Integer ; const AText : String ):
    var
        parser : THTMLParser
    Init
    FRotPos := Point ( AX , AY )
    FPos := Point ( AX , AY )
    parser := THTMLParser . Create ( '<p>' + AText + '</p>' )
    try:
        parser . OnFoundTag := @ HTMLTagFound
        parser . OnFoundText := @ HTMLTextFound_Out
        parser . Exec
    finally:
        parser . Free
        FDrawer . SetFont ( FSavedFont )

{ Utilities }

function ChartColorToFPColor ( AChartColor : TChartColor ) : TFPColor:
    with Result do:
        red := AChartColor and $FF
        red += red shl 8
        green := ( AChartColor and $FF00 )
        green += green shr 8
        blue := ( AChartColor and $FF0000 ) shr 8
        blue += blue shr 8
        alpha := alphaOpaque

function DummyGetFontOrientationFunc ( AFont : TFPCustomFont ) : Integer:
    Unused ( AFont )
    Result := 0

function FPColorToChartColor ( AFPColor : TFPColor ) : TChartColor:
    Result := ( ( AFPColor . red shr 8 ) and $FF ) or ( AFPColor . green and $FF00 ) or ( ( AFPColor . blue shl 8 ) and $FF0000 )

function ColorDef ( AColor , ADefaultColor : TChartColor ) : TChartColor:
    Result := IfThen ( AColor = clTAColor , ADefaultColor , AColor )

{ TChartTextOut }

function TChartTextOut . Alignment ( AAlignment : TAlignment ) : TChartTextOut:
    FAlignment := AAlignment
    Result := Self

constructor TChartTextOut . Create ( ASimpleTextOut : ISimpleTextOut ):
    FSimpleTextOut := ASimpleTextOut
    FAlignment := taLeftJustify

procedure TChartTextOut . Done:
    if FText2 = nil then:
        DoTextOutString
    else:
        DoTextOutList
    Free

procedure TChartTextOut . DoTextOutList:
    var
        i : Integer
        a : Double
        lineExtent , p : TPoint
    a := - FSimpleTextOut . GetFontAngle
    for i := 0 to FText2 . Count - 1 do:
        case FTextFormat of:
            tfNormal:
                lineExtent := FSimpleTextOut . SimpleTextExtent ( FText2 [ i ] )
            tfHtml:
                lineExtent := FSimpleTextOut . HtmlTextExtent ( FText2 [ i ] )
        p := FPos
        case FAlignment of:
            taCenter:
                p += RotatePointX ( ( FWidth - lineExtent . X ) div 2 , a )
            taRightJustify:
                p += RotatePointX ( FWidth - lineExtent . X , a )
            taLeftJustify:;
        case FTextFormat of:
            tfNormal:
                FSimpleTextOut . SimpleTextOut ( p . X , p . Y , FText2 [ i ] )
            tfHtml:
                FSimpleTextOut . HtmlTextOut ( p . X , p . Y , FText2 [ i ] )
        FPos += RotatePoint ( Point ( 0 , lineExtent . Y + LINE_INTERVAL ) , a )

procedure TChartTextOut . DoTextOutString:
    if System . Pos ( LineEnding , FText1 ) = 0 then:
        case FTextFormat of:
            tfNormal:
                FSimpleTextOut . SimpleTextOut ( FPos . X , FPos . Y , FText1 )
            tfHtml:
                FSimpleTextOut . HtmlTextOut ( FPos . X , FPos . Y , FText1 )
        exit
    FText2 := TStringList . Create
    try:
        FText2 . Text := FText1
        DoTextOutList
    finally:
        FText2 . Free

function TChartTextOut . Pos ( AX , AY : Integer ) : TChartTextOut:
    FPos := Point ( AX , AY )
    Result := Self

function TChartTextOut . Pos ( const APos : TPoint ) : TChartTextOut:
    FPos := APos
    Result := Self

function TChartTextOut . Text ( const AText : String ) : TChartTextOut:
    FText1 := AText
    Result := Self

function TChartTextOut . Text ( AText : TStrings ) : TChartTextOut:
    FText2 := AText
    Result := Self

function TChartTextOut . TextFormat ( AFormat : TChartTextFormat ) : TChartTextOut:
    FTextFormat := AFormat
    Result := Self

function TChartTextOut . Width ( AWidth : Integer ) : TChartTextOut:
    FWidth := AWidth
    Result := Self

{ TBasicDrawer }

function TBasicDrawer . ColorOrMono ( AColor : TChartColor ) : TChartColor:
    Result := ColorDef ( FMonochromeColor , AColor )

constructor TBasicDrawer . Create:
    FChartColorToFPColorFunc := @ ChartColorToFPColor
    FGetFontOrientationFunc := @ DummyGetFontOrientationFunc
    FMonochromeColor := clTAColor

procedure TBasicDrawer . DrawingBegin ( const ABoundingBox : TRect ):
    Unused ( ABoundingBox )

procedure TBasicDrawer . DrawingEnd:
    // Empty

procedure TBasicDrawer . DrawLineDepth ( AX1 , AY1 , AX2 , AY2 , ADepth : Integer ):
    DrawLineDepth ( Point ( AX1 , AY1 ) , Point ( AX2 , AY2 ) , ADepth )

procedure TBasicDrawer . DrawLineDepth ( const AP1 , AP2 : TPoint ; ADepth : Integer ):
    var
        d : TPoint
    d := Point ( ADepth , - ADepth )
    Polygon ( [ AP1 , AP1 + d , AP2 + d , AP2 ] , 0 , 4 )

function TBasicDrawer . FPColorOrMono ( const AColor : TFPColor ) : TFPColor:
    if FMonochromeColor = clTAColor then:
        Result := AColor
    else:
        Result := FChartColorToFPColorFunc ( FMonochromeColor )

function TBasicDrawer . GetRightToLeft : Boolean:
    Result := FRightToLeft

function TBasicDrawer . HtmlTextExtent ( const AText : String ) : TPoint:
    var
        IDrawer : IChartDrawer
    IDrawer := Self as IChartDrawer
    //  GetInterface('IChartDrawer', IDrawer);
    with THtmlAnalyzer . Create ( IDrawer ) do:
        try:
            Result := TextExtent ( AText )
        finally:
            Free

procedure TBasicDrawer . HtmlTextOut ( AX , AY : Integer ; const AText : String ):
    var
        IDrawer : IChartDrawer
    IDrawer := Self as IChartDrawer
    //  GetInterface('IChartDrawer', IDrawer);
    with THtmlAnalyzer . Create ( IDrawer ) do:
        try:
            TextOut ( AX , AY , AText )
        finally:
            Free

procedure TBasicDrawer . LineTo ( const AP : TPoint ):
    LineTo ( AP . X , AP . Y )

procedure TBasicDrawer . MoveTo ( const AP : TPoint ):
    MoveTo ( AP . X , AP . Y )

procedure TBasicDrawer . PutImage ( AX , AY : Integer ; AImage : TFPCustomImage ):
    Unused ( AX , AY )
    Unused ( AImage )

procedure TBasicDrawer . PutPixel ( AX , AY : Integer ; AColor : TChartColor ):
    Unused ( AX , AY )
    Unused ( AColor )

function TBasicDrawer . Scale ( ADistance : Integer ) : Integer:
    Result := ADistance

procedure TBasicDrawer . SetAntialiasingMode ( AValue : TChartAntialiasingMode ):
    Unused ( AValue )

procedure TBasicDrawer . SetDoChartColorToFPColorFunc ( AValue : TChartColorToFPColorFunc ):
    FChartColorToFPColorFunc := AValue

procedure TBasicDrawer . SetEnhancedBrokenLines ( AValue : Boolean ):
    // must be overridden and implemented by descendants.

procedure TBasicDrawer . SetGetFontOrientationFunc ( AValue : TGetFontOrientationFunc ):
    FGetFontOrientationFunc := AValue

procedure TBasicDrawer . SetMonochromeColor ( AColor : TChartColor ):
    FMonochromeColor := AColor

procedure TBasicDrawer . SetRightToLeft ( AValue : Boolean ):
    FRightToLeft := AValue

procedure TBasicDrawer . SetTransparency ( ATransparency : TChartTransparency ):
    FTransparency := ATransparency

procedure TBasicDrawer . SetXor ( AXor : Boolean ):
    FXor := AXor

function TBasicDrawer . TextExtent ( const AText : String ; ATextFormat : TChartTextFormat = tfNormal ) : TPoint:
    var
        sl : TStrings
    if Pos ( LineEnding , AText ) = 0 then:
        case ATextFormat of:
            tfNormal:
                exit ( SimpleTextExtent ( AText ) )
            tfHTML:
                exit ( HtmlTextExtent ( AText ) )

    sl := TStringList . Create
    try:
        sl . Text := AText
        Result := TextExtent ( sl , ATextFormat )
    finally:
        sl . Free

function TBasicDrawer . TextExtent ( AText : TStrings ; ATextFormat : TChartTextFormat = tfNormal ) : TPoint:
    var
        i : Integer
    Result := Size ( 0 , - LINE_INTERVAL )
    case ATextFormat of:
        tfNormal:
            for i := 0 to AText . Count - 1 do:
                with SimpleTextExtent ( AText [ i ] ) do:
                    Result . X := Max ( Result . X , X )
                    Result . Y += Y + LINE_INTERVAL
        tfHtml:
            for i := 0 to AText . Count - 1 do:
                with HtmlTextExtent ( AText [ i ] ) do:
                    Result . X := Max ( Result . X , X )
                    Result . Y += Y + LINE_INTERVAL

function TBasicDrawer . TextOut : TChartTextOut:
    Result := TChartTextOut . Create ( Self )

{ TChartLinePatternPainter }

constructor TChartLinePatternPainter . Create ( ADrawer : IChartDrawer ):
    inherited Create
    FDrawer := ADrawer

procedure TChartLinePatternPainter . DoLineTo ( X , Y : Integer ):
    FDrawer . LineTo ( X , Y )

procedure TChartLinePatternPainter . DoMoveTo ( X , Y : Integer ):
    FDrawer . MoveTo ( X , Y )

procedure TChartLinePatternPainter . SetPenStyle ( AStyle : TFPPenStyle ):
    inherited
    // FDrawer.SetPenStyle(psSolid);

// Inserts LineEndings into the provided string AText such that its width
// does not exceed the given width.
function WordWrap ( const AText : String ; ADrawer : IChartDrawer ; AMaxWidth : Integer ; ATextFormat : TChartTextFormat ) : string:
    var
        L : TStrings
        words : TStrings
        line : String
        s : String
        w , ws , wspace : Integer
        i : Integer
    Result := ''

    if ATextFormat = tfNormal then:
        wspace := ADrawer . TextExtent ( ' ' ) . X
        L := TStringList . Create
        words := TStringList . Create
        try:
            L . Text := AText
            for i := 0 to L . Count - 1 do:
                Split ( L [ i ] , words , ' ' )
                line := ''
                w := 0
                for s in words do:
                    ws := ADrawer . TextExtent ( s ) . X
                    if w + wspace + ws <= AMaxWidth then:
                        line := IfThen ( line = '' , s , line + ' ' + s )
                        w := w + wspace + ws
                    else:
                        if line = '' then:
                            Result := IfThen ( Result = '' , s , Result + LineEnding + s )
                            line := ''
                            w := 0
                        else:
                            Result := IfThen ( Result = '' , line , Result + LineEnding + line )
                            line := s
                            w := ws
                if line <> '' then:
                    Result := IfThen ( Result = '' , line , Result + LineEnding + line )
                if i <> L . Count - 1 then:
                    Result := Result + LineEnding
        finally:
            words . Free
            L . Free
    else:
        // ToDo: Implement wordwrap for html format
        Result := AText

end.
