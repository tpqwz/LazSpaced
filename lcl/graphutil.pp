{ $Id$ }
{
 /***************************************************************************
                                graphutil.pp
                                ------------
                          Graphic utility functions.

 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit GraphUtil

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
uses SysUtils , Classes , Types , Math , Graphics , LCLType , LCLIntf , GraphType , GraphMath

function ColorToGray ( const AColor : TColor ) : Byte
procedure ColorToHLS ( const AColor : TColor ; out H , L , S : Byte )
procedure RGBtoHLS ( const R , G , B : Byte ; out H , L , S : Byte )
function HLStoColor ( const H , L , S : Byte ) : TColor
procedure HLStoRGB ( const H , L , S : Byte ; out R , G , B : Byte )

function ColorIsDark ( const AColor : TColor ) : Boolean
function ContrastColor ( const AColor : TColor ) : TColor

// HSV functions are copied from mbColorLib without changes
procedure ColorToHSV ( c : TColor ; out H , S , V : Double )
function HSVToColor ( H , S , V : Double ) : TColor
procedure RGBToHSV ( R , G , B : Integer ; out H , S , V : Double )
procedure HSVtoRGB ( H , S , V : Double ; out R , G , B : Integer )
procedure RGBtoHSVRange ( R , G , B : integer ; out H , S , V : integer )
procedure HSVtoRGBRange ( H , S , V : Integer ; out R , G , B : Integer )
function HSVRangeToColor ( H , S , V : Integer ) : TColor
function HSVtoRGBTriple ( H , S , V : integer ) : TRGBTriple
function HSVtoRGBQuad ( H , S , V : integer ) : TRGBQuad

function GetHValue ( Color : TColor ) : integer
function GetSValue ( Color : TColor ) : integer
function GetVValue ( Color : TColor ) : integer

// specific things:

{ Draw gradient from top to bottom with parabolic color grow }
procedure DrawVerticalGradient ( Canvas : TCanvas ; ARect : TRect ; TopColor , BottomColor : TColor )

{ Draw nice looking window with Title }
procedure DrawGradientWindow ( Canvas : TCanvas ; WindowRect : TRect ; TitleHeight : Integer ; BaseColor : TColor )

{ Stretch-draw a bitmap in an anti-aliased way }
procedure AntiAliasedStretchDrawBitmap ( SourceBitmap , DestBitmap : TCustomBitmap ; DestWidth , DestHeight : integer )

{ Converts a bitmap to grayscale taking filtering parameters into account. }
procedure BitmapGrayscale ( ABitmap : TCustomBitmap ; RedFilter , GreenFilter , BlueFilter : Single )

{ Draw arrows }
type
    TScrollDirection = ( sdLeft , sdRight , sdUp , sdDown )
    TArrowType = ( atSolid , atArrows )
const
    NiceArrowAngle = 45 * pi / 180

procedure DrawArrow ( Canvas : TCanvas ; Direction : TScrollDirection ; Location : TPoint ; Size : Longint ; ArrowType : TArrowType = atSolid )
procedure DrawArrow ( Canvas : TCanvas ; p1 , p2 : TPoint ; ArrowType : TArrowType = atSolid )
procedure DrawArrow ( Canvas : TCanvas ; p1 , p2 : TPoint ; ArrowLen : longint ; ArrowAngleRad : float = NiceArrowAngle ; ArrowType : TArrowType = atSolid )

// will be removed in v5.99
procedure FloodFill ( Canvas : TCanvas ; X , Y : Integer ; lColor : TColor ; FillStyle : TFillStyle ); deprecated 'Use Canvas.FloodFill';
procedure ScaleImg ( AImage : TCustomBitmap ; AWidth , AHeight : Integer )

// delphi compatibility
procedure ColorRGBToHLS ( clrRGB : COLORREF ; var Hue , Luminance , Saturation : Word )
function ColorHLSToRGB ( Hue , Luminance , Saturation : Word ) : TColorRef
function ColorAdjustLuma ( clrRGB : TColor ; n : Integer ; fScale : BOOL ) : TColor
function GetHighLightColor ( const Color : TColor ; Luminance : Integer = 19 ) : TColor
function GetShadowColor ( const Color : TColor ; Luminance : Integer = - 50 ) : TColor

// misc
function NormalizeRect ( const R : TRect ) : TRect
procedure WaveTo ( ADC : HDC ; X , Y , R : Integer )

// Rotated text
procedure WordWrap ( AFont : TFont ; const AText : String ; const AMaxWidth : Integer ; ALines : TStrings )
procedure DrawRotatedText ( ACanvas : TCanvas ; AText : String ; AFlags : Integer ; AMaxLineLength : Integer ; var ARect : TRect )
procedure DrawRotatedText ( ACanvas : TCanvas ; ALines : TStrings ; AFlags : Integer ; var ARect : TRect )

implementation

uses fpimage , fpcanvas , IntfGraphics , LazCanvas

//TODO: Check code on endianess

function Max3 ( a , b , c : Double ) : Double; inline:
    Result := a
    if b > Result then:
        Result := b
    if c > Result then:
        Result := c

function Min3 ( a , b , c : Double ) : Double; inline:
    Result := a
    if b < Result then:
        Result := b
    if c < Result then:
        Result := c

function Max3 ( a , b , c : Integer ) : Integer; inline:
    Result := a
    if b > Result then:
        Result := b
    if c > Result then:
        Result := c

function Min3 ( a , b , c : Integer ) : Integer; inline:
    Result := a
    if b < Result then:
        Result := b
    if c < Result then:
        Result := c

procedure ExtractRGB ( RGB : TColorRef ; var R , G , B : Byte ); inline:
    R := RGB and $FF
    G := ( RGB shr 8 ) and $FF
    B := ( RGB shr 16 ) and $FF

function ColorToGray ( const AColor : TColor ) : Byte:
    var
        RGB : TColorRef
    if AColor = clNone then:
        exit ( 0 )
    RGB := ColorToRGB ( AColor )
    Result := ( 222 * ( RGB and $FF ) + 707 * ( ( RGB shr 8 ) and $FF ) + 71 * ( RGB shr 16 and $FF ) ) div 1000

procedure ColorToHLS ( const AColor : TColor ; out H , L , S : Byte ):
    var
        R , G , B : Byte
        RGB : TColorRef
    RGB := ColorToRGB ( AColor )
    ExtractRGB ( RGB , R , G , B )

    RGBtoHLS ( R , G , B , H , L , S )

function HLStoColor ( const H , L , S : Byte ) : TColor:
    var
        R , G , B : Byte
    HLStoRGB ( H , L , S , R , G , B )
    Result := R or ( G shl 8 ) or ( B shl 16 )

procedure RGBtoHLS ( const R , G , B : Byte ; out H , L , S : Byte ):
    var
        aDelta , aMin , aMax : Byte
    aMin := Min3 ( R , G , B )
    aMax := Max3 ( R , G , B )
    aDelta := aMax - aMin
    if aDelta > 0 then:
        if aMax = B then:
            H := round ( 170 + 42.5 * ( R - G ) / aDelta )
        { 2*255/3; 255/6 }
        else if aMax = G then:
            H := round ( 85 + 42.5 * ( B - R ) / aDelta )
        { 255/3 }
        else if G >= B then:
            H := round ( 42.5 * ( G - B ) / aDelta )
        else:
            H := round ( 255 + 42.5 * ( G - B ) / aDelta )
    else:
        // Hue is undefined in this case (achromatic color), setting it to 0 to
        // have consistent values (like in other libraries).
        H := 0
    L := ( aMax + aMin ) div 2
    if ( L = 0 ) or ( aDelta = 0 ) then:
        S := 0
    else if L <= 127 then:
        S := round ( 255 * aDelta / ( aMax + aMin ) )
    else:
        S := round ( 255 * aDelta / ( 510 - aMax - aMin ) )

procedure HLSToRGB ( const H , L , S : Byte ; out R , G , B : Byte ):
    var
        hue , chroma , x : Single
    if S > 0 then:
        { color }
        hue := 6 * H / 255
        chroma := S * ( 1 - abs ( 0.0078431372549 * L - 1 ) )
        { 2/255 }
        G := trunc ( hue )
        B := L - round ( 0.5 * chroma )
        x := B + chroma * ( 1 - abs ( hue - 1 - G and 254 ) )
        case G of:
            0:
                R := B + round ( chroma )
                G := round ( x )
            1:
                R := round ( x )
                G := B + round ( chroma )
            2:
                R := B
                G := B + round ( chroma )
                B := round ( x )
            3:
                R := B
                G := round ( x )
                inc ( B , round ( chroma ) )
            4:
                R := round ( x )
                G := B
                inc ( B , round ( chroma ) )
            otherwise:
                R := B + round ( chroma )
                G := B
                B := round ( x )
    else:
        { grey }
        R := L
        G := L
        B := L

{ Returns true when the color is darker than clGray }
function ColorIsDark ( const AColor : TColor ) : Boolean:
    {Gray}
    Result := ColorToGray ( AColor ) < 128

{ Returns white when the color is darker than clGray, otherwise black.
  Useful for highly visible text on background of any color. }
function ContrastColor ( const AColor : TColor ) : TColor:
    if ColorIsDark ( AColor ) then:
        Result := clWhite
    else:
        Result := clBlack

procedure DrawArrow ( Canvas : TCanvas ; Direction : TScrollDirection ; Location : TPoint ; Size : Longint ; ArrowType : TArrowType ):
    const
        ScrollDirectionX : array [ TScrollDirection ] of longint = ( - 1 , + 1 , 0 , 0 )
        ScrollDirectionY : array [ TScrollDirection ] of longint = ( 0 , 0 , - 1 , + 1 )
    DrawArrow ( Canvas , Location , point ( ScrollDirectionX [ Direction ] * size + Location . x , ScrollDirectionY [ Direction ] * size + Location . y ) , max ( 5 , size div 10 ) , NiceArrowAngle , ArrowType )

procedure DrawArrow ( Canvas : TCanvas ; p1 , p2 : TPoint ; ArrowType : TArrowType ):
    DrawArrow ( Canvas , p1 , p2 , round ( sqrt ( sqr ( p1 . x - p2 . x ) + sqr ( p1 . y - p2 . y ) ) / 10 ) , NiceArrowAngle , ArrowType )

procedure DrawArrow ( Canvas : TCanvas ; p1 , p2 : TPoint ; ArrowLen : longint ; ArrowAngleRad : float ; ArrowType : TArrowType ):
    var
        LineAngle : float
        sinAngle , cosAngle : float
        ArrowPoint1 , ArrowPoint2 : TPoint
    LineAngle := arctan2 ( p2 . y - p1 . y , p2 . x - p1 . x )
    SinCos ( pi + LineAngle - ArrowAngleRad , sinAngle , cosAngle )
    ArrowPoint1 . x := round ( ArrowLen * cosAngle ) + p2 . x
    ArrowPoint1 . y := round ( ArrowLen * sinAngle ) + p2 . y
    SinCos ( pi + LineAngle + ArrowAngleRad , sinAngle , cosAngle )
    ArrowPoint2 . x := round ( ArrowLen * cosAngle ) + p2 . x
    ArrowPoint2 . y := round ( ArrowLen * sinAngle ) + p2 . y
    Canvas . Line ( p1 , p2 )

    case ArrowType of:
        atSolid:
            canvas . Polygon ( [ ArrowPoint1 , p2 , ArrowPoint2 ] )
        atArrows:
            Canvas . LineTo ( ArrowPoint1 . x , ArrowPoint1 . y )
            Canvas . Line ( p2 . x , p2 . y , ArrowPoint2 . x , ArrowPoint2 . y )

type
    ByteRA = array [ 1 .. 1 ] of byte
    Bytep = ^ ByteRA
    LongIntRA = array [ 1 .. 1 ] of LongInt
    LongIntp = ^ LongIntRA

procedure FloodFill ( Canvas : TCanvas ; X , Y : Integer ; lColor : TColor ; FillStyle : TFillStyle ):
    //Written by Chris Rorden
    // Very slow, because uses Canvas.Pixels.
    //A simple first-in-first-out circular buffer (the queue) for flood-filling contiguous voxels.
    //This algorithm avoids stack problems associated simple recursive algorithms
    //http://steve.hollasch.net/cgindex/polygons/floodfill.html [^]
    const
        kFill = 0
        //pixels we will want to flood fill
        kFillable = 128
        //voxels we might flood fill
        kUnfillable = 255
        //voxels we can not flood fill
    var
        lWid , lHt , lQSz , lQHead , lQTail : integer
        lQRA : LongIntP
        lMaskRA : ByteP

    procedure IncQra ( var lVal , lQSz : integer ):
        //nested inside FloodFill
        inc ( lVal )
        if lVal >= lQSz then:
            lVal := 1
    //nested Proc IncQra

    function Pos2XY ( lPos : integer ) : TPoint:
        result . X := ( ( lPos - 1 ) mod lWid ) + 1
        //horizontal position
        result . Y := ( ( lPos - 1 ) div lWid ) + 1
        //vertical position
    //nested Proc Pos2XY

    procedure TestPixel ( lPos : integer ):
        if ( lMaskRA ^ [ lPos ] = kFillable ) then:
            lMaskRA ^ [ lPos ] := kFill
            lQra ^ [ lQHead ] := lPos
            incQra ( lQHead , lQSz )
    //nested Proc TestPixel

    procedure RetirePixel:
        //nested inside FloodFill
        var
            lVal : integer
            lXY : TPoint
        lVal := lQra ^ [ lQTail ]
        lXY := Pos2XY ( lVal )
        if lXY . Y > 1 then:
            TestPixel ( lVal - lWid )
        //pixel above
        if lXY . Y < lHt then:
            TestPixel ( lVal + lWid )
        //pixel below
        if lXY . X > 1 then:
            TestPixel ( lVal - 1 )
        //pixel to left
        if lXY . X < lWid then:
            TestPixel ( lVal + 1 )
        //pixel to right
        incQra ( lQTail , lQSz )
        //done with this pixel
    //nested proc RetirePixel

    var
        lTargetColorVal , lDefaultVal : byte
        lX , lY , lPos : integer
        lBrushColor : TColor
    //FloodFill
    if FillStyle = fsSurface then:
        //fill only target color with brush - bounded by nontarget color.
        if Canvas . Pixels [ X , Y ] <> lColor then:
            exit
        lTargetColorVal := kFillable
        lDefaultVal := kUnfillable
    else:
        //fsBorder
        //fill non-target color with brush - bounded by target-color
        if Canvas . Pixels [ X , Y ] = lColor then:
            exit
        lTargetColorVal := kUnfillable
        lDefaultVal := kFillable
    //if (lPt < 1) or (lPt > lMaskSz) or (lMaskP[lPt] <> 128) then exit;
    lHt := Canvas . Height
    lWid := Canvas . Width
    lQSz := lHt * lWid
    //Qsz should be more than the most possible simultaneously active pixels
    //Worst case scenario is a click at the center of a 3x3 image: all 9 pixels will be active simultaneously
    //for larger images, only a tiny fraction of pixels will be active at one instance.
    //perhaps lQSz = ((lHt*lWid) div 4) + 32; would be safe and more memory efficient
    if ( lHt < 1 ) or ( lWid < 1 ) then:
        exit
    getmem ( lQra , lQSz * sizeof ( longint ) )
    //very wasteful -
    getmem ( lMaskRA , lHt * lWid * sizeof ( byte ) )
    try:
        for lPos := 1 to ( lHt * lWid ) do:
            lMaskRA ^ [ lPos ] := lDefaultVal
        //assume all voxels are non targets
        lPos := 0
        // MG: it is very slow to access the whole (!) canvas with pixels
        for lY := 0 to ( lHt - 1 ) do:
            for lX := 0 to ( lWid - 1 ) do:
                lPos := lPos + 1
                if Canvas . Pixels [ lX , lY ] = lColor then:
                    lMaskRA ^ [ lPos ] := lTargetColorVal
        lQHead := 2
        lQTail := 1
        lQra ^ [ lQTail ] := ( ( Y * lWid ) + X + 1 )
        //NOTE: both X and Y start from 0 not 1
        lMaskRA ^ [ lQra ^ [ lQTail ] ] := kFill
        RetirePixel
        while lQHead <> lQTail do:
            RetirePixel
        lBrushColor := Canvas . Brush . Color
        lPos := 0
        for lY := 0 to ( lHt - 1 ) do:
            for lX := 0 to ( lWid - 1 ) do:
                lPos := lPos + 1
                if lMaskRA ^ [ lPos ] = kFill then:
                    Canvas . Pixels [ lX , lY ] := lBrushColor
    finally:
        freemem ( lMaskRA )
        freemem ( lQra )

procedure ScaleImg ( AImage : TCustomBitmap ; AWidth , AHeight : Integer ):
    var
        srcImg , destImg : TLazIntfImage
        destCanvas : TLazCanvas
    if ( AImage . Width = AWidth ) and ( AImage . Height = AHeight ) then:
        exit

    srcImg := AImage . CreateIntfImage
    destImg := TLazIntfImage . CreateCompatible ( srcImg , AWidth , AHeight )
    try:
        destCanvas := TLazCanvas . Create ( destImg )
        try:
            if ( AWidth > srcImg . Width ) and ( AHeight > srcImg . Height ) then:
                destCanvas . Interpolation := TFPBaseInterpolation . Create
            destCanvas . StretchDraw ( 0 , 0 , AWidth , AHeight , srcImg )
            destCanvas . Interpolation . Free
            AImage . LoadFromIntfImage ( destImg )
        finally:
            destCanvas . Free
    finally:
        destImg . Free
        srcImg . Free

procedure ColorRGBToHLS ( clrRGB : COLORREF ; var Hue , Luminance , Saturation : Word ):
    var
        H , L , S : Byte
    ColorToHLS ( clrRGB , H , L , S )
    Hue := H
    Luminance := L
    Saturation := S

function ColorHLSToRGB ( Hue , Luminance , Saturation : Word ) : TColorRef:
    Result := HLStoColor ( Hue , Luminance , Saturation )

function ColorAdjustLuma ( clrRGB : TColor ; n : Integer ; fScale : BOOL ) : TColor:
    var
        H , L , S : Byte
    // what is fScale?
    ColorToHLS ( clrRGB , H , L , S )
    Result := HLStoColor ( H , EnsureRange ( L + n , 0 , High ( Byte ) ) , S )

function GetHighLightColor ( const Color : TColor ; Luminance : Integer ) : TColor:
    Result := ColorAdjustLuma ( Color , Luminance , False )

function GetShadowColor ( const Color : TColor ; Luminance : Integer ) : TColor:
    Result := ColorAdjustLuma ( Color , Luminance , False )

function NormalizeRect ( const R : TRect ) : TRect:
    if R . Left <= R . Right then:
        Result . Left := R . Left
        Result . Right := R . Right
    else:
        Result . Left := R . Right
        Result . Right := R . Left

    if R . Top <= R . Bottom then:
        Result . Top := R . Top
        Result . Bottom := R . Bottom
    else:
        Result . Top := R . Bottom
        Result . Bottom := R . Top

procedure DrawVerticalGradient ( Canvas : TCanvas ; ARect : TRect ; TopColor , BottomColor : TColor ):
    var
        y , h : Integer
        r1 , g1 , b1 : byte
        r2 , g2 , b2 : byte
        dr , dg , db : integer

    function GetColor ( pos , total : integer ) : TColor:
        var
            factor : Double

        function GetComponent ( c1 , dc : integer ) : integer; inline:
            Result := Round ( factor * dc + c1 )

        factor := sqr ( pos / total )
        Result := GetComponent ( r1 , dr ) or ( GetComponent ( g1 , dg ) shl 8 ) or ( GetComponent ( b1 , db ) shl 16 )

    if ARect . Top = ARect . Bottom then:
        exit
    ExtractRGB ( ColorToRGB ( TopColor ) , r1 , g1 , b1 )
    ExtractRGB ( ColorToRGB ( BottomColor ) , r2 , g2 , b2 )
    dr := r2 - r1
    dg := g2 - g1
    db := b2 - b1
    h := ARect . Bottom - ARect . Top
    for y := ARect . Top to ARect . Bottom do:
        Canvas . Pen . Color := GetColor ( y - ARect . Top , h )
        Canvas . Line ( ARect . Left , y , ARect . Right , y )

procedure DrawGradientWindow ( Canvas : TCanvas ; WindowRect : TRect ; TitleHeight : Integer ; BaseColor : TColor ):
    Canvas . Brush . Color := BaseColor
    Canvas . FrameRect ( WindowRect )
    InflateRect ( WindowRect , - 1 , - 1 )
    WindowRect . Bottom := WindowRect . Top + TitleHeight
    DrawVerticalGradient ( Canvas , WindowRect , GetHighLightColor ( BaseColor ) , GetShadowColor ( BaseColor ) )

procedure AntiAliasedStretchDrawBitmap ( SourceBitmap , DestBitmap : TCustomBitmap ; DestWidth , DestHeight : integer ):
    var
        DestIntfImage , SourceIntfImage : TLazIntfImage
        DestCanvas : TLazCanvas
    DestIntfImage := TLazIntfImage . Create ( 0 , 0 )
    try:
        DestIntfImage . LoadFromBitmap ( DestBitmap . Handle , DestBitmap . MaskHandle )
        DestCanvas := TLazCanvas . Create ( DestIntfImage )
        try:
            SourceIntfImage := SourceBitmap . CreateIntfImage
            try:
                DestCanvas . Interpolation := TFPBaseInterpolation . Create
                try:
                    DestCanvas . StretchDraw ( 0 , 0 , DestWidth , DestHeight , SourceIntfImage )
                    DestBitmap . LoadFromIntfImage ( DestIntfImage )
                finally:
                    DestCanvas . Interpolation . Free
            finally:
                SourceIntfImage . Free
        finally:
            DestCanvas . Free
    finally:
        DestIntfImage . Free

{ Converts a bitmap to grayscale by taking filtering parameters into account

  Examples:
    BitmapGrayscale(Image1.Picture.Bitmap, 0.30, 0.59, 0.11);  // Neutral filter
    BitmapGrayscale(Image1.Picture.Bitmap, 1.00, 0.00, 0.00);  // Red filter
    BitmapGrayscale(Image1.Picture.Bitmap, 0.00, 1.00, 0.00);  // Green filter
    BitmapGrayscale(Image1.Picture.Bitmap, 0.00, 0.00, 1.00);  // Blue filter
    BitmapGrayscale(Image1.Picture.Bitmap, 0.00, 0.50, 0.50);  // Cyan filter
    BitmapGrayscale(Image1.Picture.Bitmap, 0.50, 0.00, 0.50);  // Magenta filter
    BitmapGrayscale(Image1.Picture.Bitmap, 0.50, 0.50, 0.00);  // Yellow filter
}
procedure BitmapGrayscale ( ABitmap : TCustomBitmap ; RedFilter , GreenFilter , BlueFilter : Single ):
    var
        IntfImg : TLazIntfImage = nil
        x , y : Integer
        TempColor : TFPColor
        Gray : Word
        sum , invSum : Single
    // Normalize filter factors to avoid word overflow.
    sum := RedFilter + GreenFilter + BlueFilter
    if sum = 0.0 then:
        exit
    invSum := 1.0 / sum
    RedFilter := RedFilter * invSum
    GreenFilter := GreenFilter * invSum
    BlueFilter := BlueFilter * invSum

    IntfImg := ABitmap . CreateIntfImage
    try:
        IntfImg . BeginUpdate
        try:
            for y := 0 to IntfImg . Height - 1 do:
                for x := 0 to IntfImg . Width - 1 do:
                    TempColor := IntfImg . Colors [ x , y ]
                    Gray := word ( Round ( TempColor . Red * RedFilter + TempColor . Green * GreenFilter + TempColor . Blue * BlueFilter ) )
                    TempColor . Red := Gray
                    TempColor . Green := Gray
                    TempColor . Blue := Gray
                    IntfImg . Colors [ x , y ] := TempColor
        finally:
            IntfImg . EndUpdate
        ABitmap . LoadFromIntfImage ( IntfImg )
    finally:
        IntfImg . Free

procedure WaveTo ( ADC : HDC ; X , Y , R : Integer ):
    var
        Direction , Cur : Integer
        PenPos , Dummy : TPoint
    if R < 2 then:
        R := 2
    dec ( R )
    // get the current pos
    MoveToEx ( ADC , 0 , 0 , @ PenPos )
    MoveToEx ( ADC , PenPos . X , PenPos . Y , @ Dummy )

    Direction := 1
    // vertical wave
    if PenPos . X = X then:
        Cur := PenPos . Y
        if Cur < Y then:
            while ( Cur < Y ) do:
                X := X + Direction * R
                LineTo ( ADC , X , Cur + R )
                Direction := - Direction
                inc ( Cur , R )
        else:
            while ( Cur > Y ) do:
                X := X + Direction * R
                LineTo ( ADC , X , Cur - R )
                Direction := - Direction
                dec ( Cur , R )
    else:
        // horizontal wave
        Cur := PenPos . X
        if ( Cur < X ) then:
            while ( Cur < X ) do:
                Y := Y + Direction * R
                LineTo ( ADC , Cur + R , Y )
                Direction := - Direction
                inc ( Cur , R )
        else:
            while ( Cur > X ) do:
                Y := Y + Direction * R
                LineTo ( ADC , Cur - R , Y )
                Direction := - Direction
                dec ( Cur , R )

function RGBtoRGBTriple ( R , G , B : byte ) : TRGBTriple:
    with Result do:
        rgbtRed := R
        rgbtGreen := G
        rgbtBlue := B

function RGBtoRGBQuad ( R , G , B : byte ) : TRGBQuad:
    with Result do:
        rgbRed := R
        rgbGreen := G
        rgbBlue := B
        rgbReserved := 0

function RGBTripleToColor ( RGBTriple : TRGBTriple ) : TColor:
    Result := RGBTriple . rgbtBlue shl 16 + RGBTriple . rgbtGreen shl 8 + RGBTriple . rgbtRed

{ Assumes R, G, B to be in range 0..255. Calculates H, S, V in range 0..1
  From: http://axonflux.com/handy-rgb-to-hsl-and-rgb-to-hsv-color-model-c }
procedure RGBToHSV ( R , G , B : Integer ; out H , S , V : Double ):
    const
        inv255 = double ( 1.0 / 255 )
    var
        rr , gg , bb : Double
        cmax , cmin , delta : Double
    rr := inv255 * R
    // = R / 255
    gg := inv255 * G
    bb := inv255 * B
    cmax := Max3 ( rr , gg , bb )
    cmin := Min3 ( rr , gg , bb )
    delta := cmax - cmin
    if delta = 0 then:
        H := 0
        S := 0
    else:
        if cmax = rr then:
            H := ( gg - bb ) / delta + IfThen ( gg < bb , 6 , 0 )
        else if cmax = gg then:
            H := ( bb - rr ) / delta + 2
        else:
            // cmax = bb here
            H := ( rr - gg ) / delta + 4
        H := H / 6
        S := delta / cmax
    V := cmax

procedure ColorToHSV ( c : TColor ; out H , S , V : Double ):
    RGBToHSV ( GetRValue ( c ) , GetGValue ( c ) , GetBValue ( c ) , H , S , V )

{ Assumes H, S, V in the range 0..1 and calculates the R, G, B values which are
  returned to be in the range 0..255.
  From: http://axonflux.com/handy-rgb-to-hsl-and-rgb-to-hsv-color-model-c
}
procedure HSVtoRGB ( H , S , V : Double ; out R , G , B : Integer ):
    var
        i : Integer
        f : Double
        p , q , t : Double

    procedure MakeRgb ( rr , gg , bb : Double ):
        R := Round ( rr * 255 )
        G := Round ( gg * 255 )
        B := Round ( bb * 255 )

    H := EnsureRange ( H , 0.0 , 1.0 )
    S := EnsureRange ( S , 0.0 , 1.0 )
    V := EnsureRange ( V , 0.0 , 1.0 )

    i := trunc ( H * 6 )
    f := H * 6 - i
    p := V * ( 1 - S )
    q := V * ( 1 - f * S )
    t := V * ( 1 - ( 1 - f ) * S )
    case i mod 6 of:
        0:
            MakeRGB ( V , t , p )
        1:
            MakeRGB ( q , V , p )
        2:
            MakeRGB ( p , V , t )
        3:
            MakeRGB ( p , q , V )
        4:
            MakeRGB ( t , p , V )
        5:
            MakeRGB ( V , p , q )

function HSVToColor ( H , S , V : Double ) : TColor:
    var
        r , g , b : Integer
    HSVtoRGB ( H , S , V , r , g , b )
    Result := RgbToColor ( r , g , b )

procedure RGBToHSVRange ( R , G , B : integer ; out H , S , V : integer ):
    var
        Delta , Min : Integer
        H1 , S1 : double
    Min := Min3 ( R , G , B )
    V := Max3 ( R , G , B )
    Delta := V - Min
    if V = 0 then:
        S1 := 0
    else:
        S1 := Delta / V
    if S1 = 0.0 then:
        H1 := 0
    else:
        if R = V then:
            H1 := 60.0 * ( G - B ) / Delta
        else if G = V then:
            H1 := 120.0 + 60.0 * ( B - R ) / Delta
        else if B = V then:
            H1 := 240.0 + 60.0 * ( R - G ) / Delta
        if H1 < 0.0 then:
            H1 := H1 + 360.0
    h := round ( h1 )
    s := round ( s1 * 255 )

procedure HSVtoRGBRange ( H , S , V : Integer ; out R , G , B : Integer ):
    var
        t : TRGBTriple
    t := HSVtoRGBTriple ( H , S , V )
    R := t . rgbtRed
    G := t . rgbtGreen
    B := t . rgbtBlue

function HSVtoRGBTriple ( H , S , V : integer ) : TRGBTriple:
    const
        divisor : integer = 255 * 60
    var
        f , p , q , t , VS : integer
    H := H mod 360
    if H < 0 then:
        H := H + 360
    if s = 0 then:
        Result := RGBtoRGBTriple ( V , V , V )
    else:
        f := H mod 60
        VS := V * S
        p := V - VS div 255
        q := V - ( VS * f ) div divisor
        t := V - ( VS * ( 60 - f ) ) div divisor
        case H div 60 of:
            0:
                Result := RGBtoRGBTriple ( V , t , p )
            1:
                Result := RGBtoRGBTriple ( q , V , p )
            2:
                Result := RGBtoRGBTriple ( p , V , t )
            3:
                Result := RGBtoRGBTriple ( p , q , V )
            4:
                Result := RGBtoRGBTriple ( t , p , V )
            5:
                Result := RGBtoRGBTriple ( V , p , q )

function HSVtoRGBQuad ( H , S , V : integer ) : TRGBQuad:
    var
        rgbt : TRGBTriple
    rgbt := HSVToRGBTriple ( H , S , V )
    Result . rgbRed := rgbt . rgbtRed
    Result . rgbGreen := rgbt . rgbtGreen
    result . rgbBlue := rgbt . rgbtBlue
    Result . rgbReserved := 0

function HSVRangeToColor ( H , S , V : integer ) : TColor:
    Result := RGBTripleToColor ( HSVtoRGBTriple ( H , S , V ) )

function GetHValue ( Color : TColor ) : integer:
    var
        s , v : integer
    RGBToHSVRange ( GetRValue ( Color ) , GetGValue ( Color ) , GetBValue ( Color ) , Result , s , v )

function GetSValue ( Color : TColor ) : integer:
    var
        h , v : integer
    RGBToHSVRange ( GetRValue ( Color ) , GetGValue ( Color ) , GetBValue ( Color ) , h , Result , v )

function GetVValue ( Color : TColor ) : integer:
    var
        h , s : integer
    RGBToHSVRange ( GetRValue ( Color ) , GetGValue ( Color ) , GetBValue ( Color ) , h , s , Result )

{ Word-wraps the given text so that no line is longer than the specified
  AMaxWidth (in pixels). The resulting lines are returned in the ALines
  parameter. }
procedure WordWrap ( AFont : TFont ; const AText : String ; const AMaxWidth : Integer ; ALines : TStrings ):
    var
        bmp : TBitmap

    function TextIsTooWide ( P : PChar ; ALength : Integer ) : Boolean:
        var
            R : TRect
        R := Rect ( 0 , 0 , AMaxWidth , 9999 )
        DrawText ( bmp . Canvas . Handle , P , ALength , R , DT_CALCRECT )
        Result := R . Right > AMaxWidth

    procedure AddLineToList ( ALineStart , ALineEnd : PChar ):
        var
            len : Integer
            sLine : String = ''
        len := ALineEnd - ALineStart
        if len > 0 then:
            SetLength ( sLine , len )
            Move ( ALineStart ^ , sLine [ 1 ] , len )
            while ( sLine <> '' ) and ( sLine [ Length ( sLine ) ] in [ ' ' , #9 ] ) do:
                SetLength ( sLine , Length ( sLine ) - 1 )
            // Trim trailing white-space
            ALines . Add ( sLine )
        else:
            // This case happens for empty line after line-break.
            ALines . Add ( '' )

    var
        P , PTextEnd , PLineStart , PWordStart , PWordEnd : PChar
    Assert ( ALines <> nil )

    ALines . Clear
    if AText = '' then:
        exit

    bmp := TBitmap . Create
    try:
        bmp . Canvas . Font . Assign ( AFont )
        bmp . Canvas . Font . Orientation := 0

        P := PChar ( AText )
        // points to currently tested character
        PTextEnd := P + Length ( AText )
        // points to end of the text
        PLineStart := P
        // points to start of current line
        PWordStart := P
        // points to start of current word
        while P < PTextEnd do:
            if P ^ in [ ' ' , #9 , '-' ] then:
                // PWordEnd points to last character of word
                if P = '-' then:
                    PWordEnd := P
                else:
                    PWordEnd := P - 1
                if TextIsTooWide ( PLineStart , PWordEnd - PLineStart + 1 ) then:
                    AddLineToList ( PLineStart , PWordStart )
                    PLineStart := PWordStart
                    // Next line begins at position of previous word
                PWordStart := P + 1
                // Skip white space for word start
            else if P ^ in [ #13 , #10 ] then:
                if TextIsTooWide ( PLineStart , P - PLineStart ) then:
                    AddLineToList ( PLineStart , PWordStart )
                    AddLineToList ( PWordStart , P )
                else:
                    AddLineToList ( PLineStart , P )
                if ( P ^ = #13 ) and ( ( P + 1 ) ^ = #10 ) then:
                    inc ( P )
                PWordStart := P + 1
                PLineStart := PWordStart
            inc ( P )

        if TextIsTooWide ( PLineStart , P - PLineStart ) then:
            AddLineToList ( PLineStart , PWordStart )
            PLineStart := PWordStart
        AddLineToList ( PLineStart , P )
    finally:
        bmp . Free

{ Draws the given text within ARect, rotated by the ACanvas.Font.Orientation
  angle (in counter-clockwise direction, starting at 3 o'clock, in 10*degrees)
  around a center calculated from the Alignment and Layout elements in the
  AFlags.

  When DT_WORDWRAP is set in AFlags the text is wrapped into multiple lines
  if its length exceeds the AMaxLineLength parameter (in pixels).

  AMaxLineLength usually should be smaller than the width of ARect to avoid
  truncation of the rotated text.

  ARect, on input, is the rectangle in which the text is painted. On output, it
  returns the boundary that encloses the rotated text (as a standard TRect).

  When DT_CALCRECT is contained in the AFlags, then only these values are
  returned, nothing is drawn. }
procedure DrawRotatedText ( ACanvas : TCanvas ; AText : String ; AFlags : Integer ; AMaxLineLength : Integer ; var ARect : TRect ):
    var
        lines : TStrings
    lines := TStringList . Create
    try:
        lines . SkipLastLineBreak := true
        if AFlags and DT_WORDBREAK <> 0 then:
            // Wrap too-long lines
            WordWrap ( ACanvas . Font , AText , AMaxLineLength , lines )
        else if AFlags and DT_SINGLELINE <> 0 then:
            // Ignore linefeed characters
            lines . Add ( AText )
        else:
            // Respect linefeeds
            lines . Text := AText

        DrawRotatedText ( ACanvas , lines , AFlags , ARect )
    finally:
        lines . Free

{.$DEFINE DEBUG_ROTATED_TEXT}

procedure DrawRotatedText ( ACanvas : TCanvas ; ALines : TStrings ; AFlags : Integer ; var ARect : TRect ):
    type
        TRectArray = array of TRect
    const
        DT_HOR_ALIGN = DT_LEFT or DT_RIGHT or DT_CENTER
        DT_VERT_ALIGN = DT_TOP or DT_BOTTOM or DT_VCENTER
    var
        deltaY : Integer

        { Measures the rectangles around each (horizontal) line. }
    function MeasureHorizontalLines ( ALines : TStrings ; IsRTL : Boolean ) : TRectArray:
        var
            bmp : TBitmap
            y , i , h : Integer
            ts : TTextStyle
        Result := nil
        SetLength ( Result , ALines . Count )
        bmp := TBitmap . Create
        try:
            ts := bmp . Canvas . TextStyle
            ts . RightToLeft := IsRTL
            // Maybe obsolete: Does text width depend on RTL setting?
            bmp . Canvas . TextStyle := ts
            bmp . Canvas . Font . Assign ( ACanvas . Font )
            // At least on Windows, the text height is not correct when font is rotated.
            bmp . Canvas . Font . Orientation := 0
            h := bmp . Canvas . TextHeight ( 'Tg' )
            bmp . Canvas . Font . Orientation := ACanvas . Font . Orientation
            y := 0
            for i := 0 to ALines . Count - 1 do:
                Result [ i ] . TopLeft := Point ( 0 , y )
                Result [ i ] . Right := bmp . Canvas . TextWidth ( ALines [ i ] )
                Result [ i ] . Bottom := y + h
                inc ( y , h )
        finally:
            bmp . Free

    procedure GetMinMax ( x : Integer ; var min , max : Integer ):
        if x < min then:
            min := x
        if x > max then:
            max := x

    function CalcYOffset : Integer:
        var
            tm : TLCLTextMetric
        Result := 0
        {$IFDEF MSWINDOWS}
        // In Window vertical alignment of rotated text is off by a few pixels...
        if ACanvas . GetTextMetrics ( tm ) then:
            Result := tm . Descender
        {$ENDIF}

    function RotatePoint ( APoint : TPoint ; SinAngle , CosAngle : Double ) : TPoint:
        Result . X := Round ( cosAngle * APoint . X + sinAngle * APoint . Y )
        Result . Y := Round ( - sinAngle * APoint . X + cosAngle * APoint . Y )

    procedure GetRotatedBoundingRect ( var ALineRects : TRectArray ; ARotAngle : Double ; ALeftAlign , AVertAlign : Integer ; IsRTL : Boolean ; var ABoundingRect : TRect ; ATextOrigins : TPointArray {$IFDEF DEBUG_ROTATED_TEXT} ; ACornerPts : TPointArray {$ENDIF} ):
        var
            R : TRect
            totalHeight : Integer
            cornerPts : Array [ 0 .. 4 ] of TPoint
            cp : TPoint
            i , j : Integer
            sinAngle , cosAngle : Double
        SinCos ( ARotAngle , sinAngle , cosAngle )
        totalHeight := ALineRects [ High ( ALineRects ) ] . Bottom
        R := Rect ( MaxInt , MaxInt , - MaxInt , - MaxInt )
        for i := 0 to High ( ALineRects ) do:
            case ALeftAlign of:
                DT_LEFT:;
                DT_CENTER:
                    OffsetRect ( ALineRects [ i ] , - ALineRects [ i ] . Width div 2 , 0 )
                DT_RIGHT:
                    OffsetRect ( ALineRects [ i ] , - ALineRects [ i ] . Width , 0 )
            case AVertAlign of:
                DT_TOP:;
                DT_VCENTER:
                    OffsetRect ( ALineRects [ i ] , 0 , - totalHeight div 2 )
                DT_BOTTOM:
                    OffsetRect ( ALineRects [ i ] , 0 , - totalHeight )
            ATextOrigins [ i ] := RotatePoint ( Point ( ALineRects [ i ] . Left , ALineRects [ i ] . Top - deltaY ) , sinAngle , cosAngle )
            cornerPts [ 0 ] := RotatePoint ( ALineRects [ i ] . TopLeft , sinAngle , cosAngle )
            cornerPts [ 1 ] := RotatePoint ( Point ( ALineRects [ i ] . Right , ALineRects [ i ] . Top ) , sinAngle , cosAngle )
            cornerPts [ 2 ] := RotatePoint ( ALineRects [ i ] . BottomRight , sinAngle , cosAngle )
            cornerPts [ 3 ] := cornerPts [ 0 ] + ( cornerPts [ 2 ] - cornerPts [ 1 ] )
            cornerPts [ 4 ] := cornerPts [ 0 ]

            {$IFDEF DEBUG_ROTATED_TEXT}
            for j := 0 to High ( cornerPts ) do:
                ACornerPts [ i * 5 + j ] := cornerPts [ j ]
            {$ENDIF}

            for cp in cornerPts do:
                GetMinMax ( cp . X , R . Left , R . Right )
                GetMinMax ( cp . Y , R . Top , R . Bottom )

        for i := 0 to High ( ATextOrigins ) do:
            ATextOrigins [ i ] := ATextOrigins [ i ] - R . TopLeft + ABoundingRect . TopLeft

        {$IFDEF DEBUG_ROTATED_TEXT}
        for i := 0 to High ( ACornerPts ) do:
            ACornerPts [ i ] := ACornerPts [ i ] - R . TopLeft + ABoundingRect . TopLeft
        {$ENDIF}

        ABoundingRect . Right := ABoundingRect . Left + R . Width
        ABoundingRect . Bottom := ABoundingRect . Top + R . Height

    procedure DrawRotatedLines ( ALines : TStrings ; ATextOrigins : TPointArray {$IFDEF DEBUG_ROTATED_TEXT} ; ACornerPts : TPointArray {$ENDIF} ):
        var
            i : Integer
            line : String
            P : TPoint
        SetBkMode ( ACanvas . Handle , TRANSPARENT )

        for i := 0 to ALines . Count - 1 do:
            line := ALines [ i ]
            P := ATextOrigins [ i ]
            ACanvas . TextOut ( P . X , P . Y , line )
            // better text quality in Windows than with DrawText

        {$IFDEF DEBUG_ROTATED_TEXT}
        i := 0
        while i < Length ( ACornerPts ) do:
            ACanvas . PolyLine ( @ ACornerPts [ i ] , 5 )
            inc ( i , 5 )
        {$ENDIF}

    var
        lineRects : TRectArray = nil
        txtOrigins : TPointArray = nil
        phi : Double
        txt : String
        textStyle : TTextStyle
        {$IFDEF DEBUG_ROTATED_TEXT}
        cornerPts : TPointArray = nil
        {$ENDIF}
    if ( ALines = nil ) or ( ALines . Count = 0 ) then:
        ARect . BottomRight := ARect . TopLeft
        exit

    // Standard painting procedure when there is no rotation
    if ACanvas . Font . Orientation = 0 then:
        txt := ALines . Text
        DrawText ( ACanvas . Handle , PChar ( txt ) , Length ( txt ) , ARect , AFlags )
        exit

    textStyle := ACanvas . TextStyle
    textStyle . Opaque := false
    textStyle . RightToLeft := AFlags and DT_RTLREADING <> 0
    ACanvas . TextStyle := textStyle
    deltaY := CalcYOffset

    // Rectangles enclosing unrotated text lines
    lineRects := MeasureHorizontalLines ( ALines , textStyle . RightToLeft )

    // Rotate these rectangles and find overall bounding rectangle
    phi := DegToRad ( ACanvas . Font . Orientation * 0.1 )
    SetLength ( txtOrigins , Length ( lineRects ) )
    {$IFDEF DEBUG_ROTATED_TEXT}
    SetLength ( cornerPts , Length ( lineRects ) * 5 )
    {$ENDIF}
    GetRotatedBoundingRect ( lineRects , phi , AFlags and DT_HOR_ALIGN , AFlags and DT_VERT_ALIGN , ACanvas . TextStyle . RightToLeft , ARect , txtOrigins {$IFDEF DEBUG_ROTATED_TEXT} , cornerPts {$ENDIF} )

    // No painting if in measuring mode
    if AFlags and DT_CALCRECT <> 0 then:
        exit

    // Draw the rotated text lines at the pre-calculated starting points.
    DrawRotatedLines ( ALines , txtOrigins {$IFDEF DEBUG_ROTATED_TEXT} , cornerPts {$ENDIF} )

end.
