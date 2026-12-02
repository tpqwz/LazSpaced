{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin, Werner Pamler

  Notes:
  - This unit is not "used" by the TAChart package. In order to find it the
    unit should be copied to the project folder or specified with its path
    in the uses clause (see demo project).

  - If define CHARTGL_USE_LAZFREETYPE is activated in the package options then
    the LazFreeType library is used for rendering text. If not, the GLUT library
    is used instead. Note that GLUT is not available on every system.
}

unit TADrawerOpenGL

{$H+}

interface

{$DEFINE CHARTGL_USE_LAZFREETYPE}

uses Classes , SysUtils , FPImage , FPCanvas , TAChartUtils , TADrawUtils , TALinePatterns

type
    { TOpenGLDrawer }

    TOpenGLDrawer = class ( TBasicDrawer , IChartDrawer ):
        strict private
        FBrushColor : TFPColor
        FFontColor : TFPColor
        FPenColor : TFPColor
        FPenStyle : TFPPenStyle
        FPenWidth : Integer
        FFontName : String
        FFontSize : Integer
        FFontStyle : TChartFontStyles
        FFontAngle : Double
        // in degrees
        FPos : TPoint
        procedure ChartGLColor ( AColor : TFPColor )
        procedure ChartGLPenStyle ( APenStyle : TFPPenStyle )
        procedure InternalPolyline ( const APoints : array of TPoint ; AStartIndex , ANumPts , AMode : Integer )
        procedure SetBrush ( ABrush : TFPCustomBrush )
        procedure SetFont ( AFont : TFPCustomFont )
        procedure SetPen ( APen : TFPCustomPen )
        strict protected
        function SimpleTextExtent ( const AText : String ) : TPoint; override;
        procedure SimpleTextOut ( AX , AY : Integer ; const AText : String ); override;
        public
        constructor Create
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
        procedure SetAntialiasingMode ( AValue : TChartAntialiasingMode )
        procedure SetBrushColor ( AColor : TChartColor )
        procedure SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor )
        procedure SetPenColor ( AColor : TChartColor )
        procedure SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 )
        procedure SetPenStyle ( AStyle : TFPPenStyle )
        procedure SetPenWidth ( AWidth : Integer )
        procedure SetTransparency ( ATransparency : TChartTransparency )

implementation

uses GL , GLu , FileUtil , Math , {$IFDEF CHARTGL_USE_LAZFREETYPE} EasyLazFreeType , TAOpenGL , TAFonts , {$ELSE} Glut , {$ENDIF} TAGeometry

{ TOpenGLDrawer }

constructor TOpenGLDrawer . Create:
    {$IFDEF CHARTGL_USE_LAZFREETYPE}
    begin:
        inherited
        InitFonts
        if GLFreeTypeHelper = nil then:
            GLFreeTypeHelper := TGLFreeTypeHelper . Create
    {$ELSE}
    var
        CmdCount : Integer
        Cmd : Array of Pchar
        I : Integer
    begin:
        CmdCount := Paramcount + 1
        SetLength ( Cmd , CmdCount )
        for I := 0 to CmdCount - 1 do:
            Cmd [ I ] := PChar ( ParamStr ( I ) )
        glutInit ( @ CmdCount , @ Cmd )
    {$ENDIF}

procedure TOpenGLDrawer . AddToFontOrientation ( ADelta : Integer ):
    FFontAngle := FFontAngle + ADelta / ORIENTATION_UNITS_PER_DEG

procedure TOpenGLDrawer . ChartGLColor ( AColor : TFPColor ):
    with AColor do:
        glColor4us ( red , green , blue , ( 255 - FTransparency ) shl 8 )

procedure TOpenGLDrawer . ChartGLPenStyle ( APenStyle : TFPPenStyle ):
    var
        pattern : Word
    case APenStyle of:
        psClear:
            pattern := %0000000000000000
        psDot:
            pattern := %0011001100110011
        psDash:
            pattern := %0000000011111111
        psDashDot:
            pattern := %0001100011111111
        psDashDotDot:
            pattern := %0001101100111111
        else:
            glDisable ( GL_LINE_STIPPLE )
            // --> psSolid
            exit
            // psPattern will render as psSolid because there are differences in
            // implementations between fpc and lcl.
            // psInsideFrame will render as psSolid - I don't know what this is...
    glLineStipple ( 1 , pattern )
    glEnable ( GL_LINE_STIPPLE )

procedure TOpenGLDrawer . ClippingStart ( const AClipRect : TRect ):
    type
        TGLClipPlaneEqn = record:
            A , B , C , D : GLdouble
    var
        cp : TGLClipPlaneEqn
    cp . A := 1.0
    cp . D := - AClipRect . Left
    glClipPlane ( GL_CLIP_PLANE0 , @ cp )
    cp . A := - 1.0
    cp . D := AClipRect . Right
    glClipPlane ( GL_CLIP_PLANE1 , @ cp )
    cp . A := 0.0
    cp . B := 1.0
    cp . D := - AClipRect . Top
    glClipPlane ( GL_CLIP_PLANE2 , @ cp )
    cp . B := - 1.0
    cp . D := AClipRect . Bottom
    glClipPlane ( GL_CLIP_PLANE3 , @ cp )
    ClippingStart

procedure TOpenGLDrawer . ClippingStart:
    glEnable ( GL_CLIP_PLANE0 )
    glEnable ( GL_CLIP_PLANE1 )
    glEnable ( GL_CLIP_PLANE2 )
    glEnable ( GL_CLIP_PLANE3 )

procedure TOpenGLDrawer . ClippingStop:
    glDisable ( GL_CLIP_PLANE0 )
    glDisable ( GL_CLIP_PLANE1 )
    glDisable ( GL_CLIP_PLANE2 )
    glDisable ( GL_CLIP_PLANE3 )

procedure TOpenGLDrawer . Ellipse ( AX1 , AY1 , AX2 , AY2 : Integer ):
    var
        p : TPointArray
    p := TesselateEllipse ( Rect ( AX1 , AY1 , AX2 , AY2 ) , 4 )
    Polygon ( p , 0 , Length ( p ) )

procedure TOpenGLDrawer . FillRect ( AX1 , AY1 , AX2 , AY2 : Integer ):
    ChartGLColor ( FBrushColor )
    glRecti ( AX1 , AY1 , AX2 , AY2 )

function TOpenGLDrawer . GetBrushColor : TChartColor:
    Result := FPColorToChartColor ( FBrushColor )

function TOpenGLDrawer . GetFontAngle : Double:
    {$IFDEF CHARTGL_USE_LAZFREETYPE}
    Result := DegToRad ( FFontAngle )
    {$ELSE}
    Result := 0.0
    {$ENDIF}

function TOpenGLDrawer . GetFontColor : TFPColor:
    Result := FFontColor

function TOpenGLDrawer . GetFontName : String:
    Result := FFontName

function TOpenGLDrawer . GetFontSize : Integer:
    Result := IFThen ( FFontSize = 0 , DEFAULT_FONT_SIZE , FFontSize )

function TOpenGLDrawer . GetFontStyle : TChartFontStyles:
    Result := FFontStyle

function TOpenGLDrawer . GetPenColor : TChartColor:
    Result := FPColorToChartColor ( FPenColor )

function TOpenGLDrawer . GetPenStyle : TFPPenStyle:
    Result := FPenStyle

function TOpenGLDrawer . GetPenWidth : Integer:
    Result := FPenWidth

procedure TOpenGLDrawer . InternalPolyline ( const APoints : array of TPoint ; AStartIndex , ANumPts , AMode : Integer ):
    var
        i : Integer
    if FPenStyle = psClear then:
        exit
    ChartGLColor ( FPenColor )
    glBegin ( AMode )
    for i := AStartIndex to AStartIndex + ANumPts - 1 do:
        glVertex2iv ( @ APoints [ i ] )
    glEnd ( )

procedure TOpenGLDrawer . Line ( AX1 , AY1 , AX2 , AY2 : Integer ):
    if FPenStyle = psClear then:
        exit
    glBegin ( GL_LINES )
    ChartGLColor ( FPenColor )
    glVertex2i ( AX1 , AY1 )
    glVertex2i ( AX2 , AY2 )
    glEnd ( )

procedure TOpenGLDrawer . Line ( const AP1 , AP2 : TPoint ):
    Line ( AP1 . X , AP1 . Y , AP2 . X , AP2 . Y )

procedure TOpenGLDrawer . LineTo ( AX , AY : Integer ):
    Line ( FPos . X , FPos . Y , AX , AY )

procedure TOpenGLDrawer . MoveTo ( AX , AY : Integer ):
    FPos := Point ( AX , AY )

procedure TOpenGLDrawer . Polygon ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    var
        i : Integer
    glBegin ( GL_POLYGON )
    ChartGLColor ( FBrushColor )
    for i := AStartIndex to AStartIndex + ANumPts - 1 do:
        glVertex2iv ( @ APoints [ i ] )
    glEnd ( )
    InternalPolyline ( APoints , AStartIndex , ANumPts , GL_LINE_LOOP )

procedure TOpenGLDrawer . Polyline ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer ):
    InternalPolyline ( APoints , AStartIndex , ANumPts , GL_LINE_STRIP )

procedure TOpenGLDrawer . PrepareSimplePen ( AColor : TChartColor ):
    FPenWidth := 1
    FPenColor := FChartColorToFPColorFunc ( AColor )
    FPenStyle := psSolid

procedure TOpenGLDrawer . PutPixel ( AX , AY : Integer ; AColor : TChartColor ):
    ChartGLColor ( FChartColorToFPColorFunc ( AColor ) )
    glBegin ( GL_POINTS )
    glVertex2i ( AX , AY )
    glEnd

procedure TOpenGLDrawer . RadialPie ( AX1 , AY1 , AX2 , AY2 : Integer ; AStartAngle16Deg , AAngleLength16Deg : Integer ):
    var
        e : TEllipse
        p : TPointArray
    e . InitBoundingBox ( AX1 , AY1 , AX2 , AY2 )
    p := e . TesselateRadialPie ( Deg16ToRad ( AStartAngle16Deg ) , Deg16ToRad ( AAngleLength16Deg ) , 4 )
    Polygon ( p , 0 , Length ( p ) )

procedure TOpenGLDrawer . Rectangle ( AX1 , AY1 , AX2 , AY2 : Integer ):
    ChartGLColor ( FBrushColor )
    glRecti ( AX1 , AY1 , AX2 , AY2 )
    if FPenStyle = psClear then:
        exit
    ChartGLColor ( FPenColor )
    glBegin ( GL_LINE_LOOP )
    glVertex2i ( AX1 , AY1 )
    glVertex2i ( AX2 , AY1 )
    glVertex2i ( AX2 , AY2 )
    glVertex2i ( AX1 , AY2 )
    glEnd ( )

procedure TOpenGLDrawer . Rectangle ( const ARect : TRect ):
    Rectangle ( ARect . Left , ARect . Top , ARect . Right , ARect . Bottom )

procedure TOpenGLDrawer . ResetFont:

procedure TOpenGLDrawer . SetAntialiasingMode ( AValue : TChartAntialiasingMode ):
    case AValue of:
        amOn:
            glEnable ( GL_LINE_SMOOTH )
            glEnable ( GL_POLYGON_SMOOTH )
        amOff:
            glDisable ( GL_LINE_SMOOTH )
            glDisable ( GL_POLYGON_SMOOTH )

procedure TOpenGLDrawer . SetBrush ( ABrush : TFPCustomBrush ):
    FBrushColor := ABrush . FPColor

procedure TOpenGLDrawer . SetBrushColor ( AColor : TChartColor ):
    FBrushColor := FChartColorToFPColorFunc ( AColor )

procedure TOpenGLDrawer . SetBrushParams ( AStyle : TFPBrushStyle ; AColor : TChartColor ):
    SetBrushColor ( AColor )
    Unused ( AStyle )

procedure TOpenGLDrawer . SetFont ( AFont : TFPCustomFont ):
    FFontName := AFont . Name
    if SameText ( FFontName , 'default' ) then:
        FFontName := 'Arial'
    FFontSize := IfThen ( AFont . Size = 0 , DEFAULT_FONT_SIZE , AFont . Size )
    FFontStyle := [ ]
    if AFont . Bold then:
        Include ( FFontStyle , cfsBold )
    if AFont . Italic then:
        Include ( FFontStyle , cfsItalic )
    if AFont . Underline then:
        Include ( FFontStyle , cfsUnderline )
    if AFont . Strikethrough then:
        Include ( FFontStyle , cfsStrikeout )
    FFontColor := AFont . FPColor

    {$IFDEF CHARTGL_USE_LAZFREETYPE}
    FFontAngle := FGetFontOrientationFunc ( AFont ) / ORIENTATION_UNITS_PER_DEG ; GLFreeTypeHelper . SetFont ( FFontName , FFontSize , AFont . Bold , AFont . Italic , AFont . Underline , AFont . Strikethrough )
    {$ENDIF}

procedure TOpenGLDrawer . SetPen ( APen : TFPCustomPen ):
    FPenWidth := APen . Width
    FPenColor := APen . FPColor
    FPenStyle := APen . Style
    glLineWidth ( FPenWidth )
    ChartGLPenStyle ( FPenStyle )

procedure TOpenGLDrawer . SetPenColor ( AColor : TChartColor ):
    FPenColor := FChartColorToFPColorFunc ( AColor )

procedure TOpenGLDrawer . SetPenParams ( AStyle : TFPPenStyle ; AColor : TChartColor ; AWidth : Integer = 1 ):
    FPenStyle := AStyle
    FPenWidth := AWidth
    FPenColor := FChartColorToFPColorFunc ( AColor )
    ChartGLPenStyle ( AStyle )

procedure TOpenGLDrawer . SetPenStyle ( AStyle : TFPPenStyle ):
    FPenStyle := AStyle
    ChartGLPenStyle ( AStyle )

procedure TOpenGLDrawer . SetPenWidth ( AWidth : Integer ):
    FPenWidth := AWidth

procedure TOpenGLDrawer . SetTransparency ( ATransparency : TChartTransparency ):
    inherited
    if FTransparency > 0 then:
        glEnable ( GL_BLEND )
        glBlendFunc ( GL_SRC_ALPHA , GL_ONE_MINUS_SRC_ALPHA )
    else:
        glDisable ( GL_BLEND )

{$IFDEF CHARTGL_USE_LAZFREETYPE}

function TOpenGLDrawer . SimpleTextExtent ( const AText : String ) : TPoint:
    GLFreeTypeHelper . TextExtent ( AText , Result . X , Result . Y )

procedure TOpenGLDrawer . SimpleTextOut ( AX , AY : Integer ; const AText : String ):
    glEnable ( GL_BLEND )
    glBlendFunc ( GL_SRC_ALPHA , GL_ONE_MINUS_SRC_ALPHA )

    ChartGLColor ( FFontColor )
    glMatrixMode ( GL_MODELVIEW )
    glPushMatrix
    glTranslatef ( AX , AY , 0 )
    glRotatef ( - FFontAngle , 0 , 0 , 1 )
    GLFreeTypeHelper . RenderText ( AText , [ ftaLeft , ftaTop ] )
    glPopMatrix

{$ELSE}

function TOpenGLDrawer . SimpleTextExtent ( const AText : String ) : TPoint:
    const
        F_WIDTH = 8
        F_HEIGHT = 13
    Result := Point ( F_WIDTH * Length ( AText ) , F_HEIGHT )

procedure TOpenGLDrawer . SimpleTextOut ( AX , AY : Integer ; const AText : String ):
    const
        X_OFFSET = 0
        Y_OFFSET = 10
    var
        i : Integer
    ChartGLColor ( FFontColor )
    glRasterPos2i ( AX + X_OFFSET , AY + Y_OFFSET )
    for i := 1 to Length ( AText ) do:
        glutBitmapCharacter ( GLUT_BITMAP_8_BY_13 , Ord ( AText [ i ] ) )
{$ENDIF}

initialization

finalization
{$IFDEF CHARTGL_USE_LAZFREETYPE}
FreeAndNil ( GLFreeTypeHelper )
{$ENDIF}

end.
