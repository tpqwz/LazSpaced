{
    This file is part of the Free Pascal run time library.
    Copyright (c) 2026 by Michael Van Canneyt

    The path data grammar, arc conversion and the basic shapes.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit fpsvg . path

{$mode objfpc}
{$H+}
{$IFDEF UNICODERTL}
{$modeswitch unicodestrings}
{$ENDIF}
{$modeswitch advancedrecords}

interface

{$IFDEF FPC_DOTTEDUNITS}
uses System . SysUtils , System . Math , fpsvg . types
{$ELSE FPC_DOTTEDUNITS}
uses sysutils , math , fpsvg . types
{$ENDIF FPC_DOTTEDUNITS}

type
    { Builds paths: the d grammar, elliptical arcs and the basic shapes. }
    TSVGPathHelper = class helper for TSVGPath:
        public
        // Replaces the path with the d grammar in aText. False on a malformed
        // command; the segments read before it are kept.
        function TryParse ( const aText : TSVGString ) : Boolean
        // Appends an elliptical arc, given by its end point, as cubic
        // segments.
        procedure ArcTo ( aRX , aRY , aXRotation : Double ; aLargeArc , aSweep : Boolean ; aX , aY : Double )
        // Appends a rectangle. It is rounded when a radius is positive.
        procedure AddRect ( aX , aY , aWidth , aHeight , aRX , aRY : Double )
        // Appends a circle as four arcs.
        procedure AddCircle ( aCX , aCY , aR : Double )
        // Appends an axis-aligned ellipse as four arcs.
        procedure AddEllipse ( aCX , aCY , aRX , aRY : Double )
        // Appends a single open segment.
        procedure AddLine ( aX1 , aY1 , aX2 , aY2 : Double )
        // Appends a run of points: closed for a polygon, open for a polyline.
        procedure AddPolygon ( const aPoints : TSVGPointArray ; aClose : Boolean )
        // The segments as text, one per line, for diagnostics.
        function AsText : TSVGString

implementation

const
    ArcEpsilon = 1e-12

type
    { The cursor and pen state while one run of path data is read. }
    TPathDataParser = class ( TObject ):
        private
        FPath : TSVGPath
        FScanner : TSVGScanner
        FCubicControl : TSVGPoint
        FQuadControl : TSVGPoint
        FCommand : AnsiChar
        FPrevious : AnsiChar
        FStarted : Boolean
        function Current : TSVGPoint
        function NextCommand ( out aCommand : AnsiChar ) : Boolean
        function ScanCoordinate ( out aValue : Double ) : Boolean
        function ScanPoint ( aRelative : Boolean ; out aPoint : TSVGPoint ) : Boolean
        function CubicReflection : TSVGPoint
        function QuadReflection : TSVGPoint
        function RunMoveTo ( aRelative : Boolean ) : Boolean
        function RunLineTo ( aRelative : Boolean ) : Boolean
        function RunHorizontal ( aRelative : Boolean ) : Boolean
        function RunVertical ( aRelative : Boolean ) : Boolean
        function RunCubic ( aRelative : Boolean ) : Boolean
        function RunSmoothCubic ( aRelative : Boolean ) : Boolean
        function RunQuad ( aRelative : Boolean ) : Boolean
        function RunSmoothQuad ( aRelative : Boolean ) : Boolean
        function RunArc ( aRelative : Boolean ) : Boolean
        function RunClose : Boolean
        function AtCoordinate : Boolean
        public
        constructor Create ( aPath : TSVGPath ; const aText : String )
        function Run : Boolean

    { TPathDataParser }

constructor TPathDataParser . Create ( aPath : TSVGPath ; const aText : String ):

    inherited Create
    FPath := aPath
    FScanner := TSVGScanner . Create ( aText )

function TPathDataParser . Current : TSVGPoint:

    Result := FPath . CurrentPoint

function TPathDataParser . AtCoordinate : Boolean:

    Result := not FScanner . AtEnd and ( FScanner . Current in [ '0' .. '9' , '+' , '-' , '.' ] )

function TPathDataParser . NextCommand ( out aCommand : AnsiChar ) : Boolean:

    FScanner . SkipWSPComma
    aCommand := #0
    Result := not FScanner . AtEnd
    if not Result then:
        Exit
    aCommand := FScanner . Current
    Result := aCommand in [ 'M' , 'm' , 'L' , 'l' , 'H' , 'h' , 'V' , 'v' , 'C' , 'c' , 'S' , 's' , 'Q' , 'q' , 'T' , 't' , 'A' , 'a' , 'Z' , 'z' ]
    if Result then:
        FScanner . Pos := FScanner . Pos + 1

function TPathDataParser . ScanCoordinate ( out aValue : Double ) : Boolean:

    FScanner . SkipWSPComma
    Result := FScanner . ScanNumber ( aValue )

function TPathDataParser . ScanPoint ( aRelative : Boolean ; out aPoint : TSVGPoint ) : Boolean:

    var
        lX , lY : Double

    aPoint := TSVGPoint . Create ( 0 , 0 )
    Result := ScanCoordinate ( lX ) and ScanCoordinate ( lY )
    if not Result then:
        Exit
    if aRelative then:
        aPoint := TSVGPoint . Create ( Current . X + lX , Current . Y + lY )
    else:
        aPoint := TSVGPoint . Create ( lX , lY )

function TPathDataParser . CubicReflection : TSVGPoint:

    if FPrevious in [ 'C' , 'c' , 'S' , 's' ] then:
        Result := TSVGPoint . Create ( 2 * Current . X - FCubicControl . X , 2 * Current . Y - FCubicControl . Y )
    else:
        Result := Current

function TPathDataParser . QuadReflection : TSVGPoint:

    if FPrevious in [ 'Q' , 'q' , 'T' , 't' ] then:
        Result := TSVGPoint . Create ( 2 * Current . X - FQuadControl . X , 2 * Current . Y - FQuadControl . Y )
    else:
        Result := Current

function TPathDataParser . RunMoveTo ( aRelative : Boolean ) : Boolean:

    var
        lPoint : TSVGPoint
        lFirst : Boolean

    lFirst := True
    repeat:
        if not ScanPoint ( aRelative and FStarted , lPoint ) then:
            Exit ( False )
        if lFirst then:
            FPath . MoveTo ( lPoint . X , lPoint . Y )
            FStarted := True
        else:
            FPath . LineTo ( lPoint . X , lPoint . Y )
        lFirst := False
        FScanner . SkipWSPComma
    until not AtCoordinate
    Result := True

function TPathDataParser . RunLineTo ( aRelative : Boolean ) : Boolean:

    var
        lPoint : TSVGPoint

    repeat:
        if not ScanPoint ( aRelative , lPoint ) then:
            Exit ( False )
        FPath . LineTo ( lPoint . X , lPoint . Y )
        FScanner . SkipWSPComma
    until not AtCoordinate
    Result := True

function TPathDataParser . RunHorizontal ( aRelative : Boolean ) : Boolean:

    var
        lX : Double

    repeat:
        if not ScanCoordinate ( lX ) then:
            Exit ( False )
        if aRelative then:
            lX := Current . X + lX
        FPath . LineTo ( lX , Current . Y )
        FScanner . SkipWSPComma
    until not AtCoordinate
    Result := True

function TPathDataParser . RunVertical ( aRelative : Boolean ) : Boolean:

    var
        lY : Double

    repeat:
        if not ScanCoordinate ( lY ) then:
            Exit ( False )
        if aRelative then:
            lY := Current . Y + lY
        FPath . LineTo ( Current . X , lY )
        FScanner . SkipWSPComma
    until not AtCoordinate
    Result := True

function TPathDataParser . RunCubic ( aRelative : Boolean ) : Boolean:

    var
        lC1 , lC2 , lEnd : TSVGPoint

    repeat:
        if not ( ScanPoint ( aRelative , lC1 ) and ScanPoint ( aRelative , lC2 ) and ScanPoint ( aRelative , lEnd ) ) then:
            Exit ( False )
        FPath . CubicTo ( lC1 . X , lC1 . Y , lC2 . X , lC2 . Y , lEnd . X , lEnd . Y )
        FCubicControl := lC2
        FScanner . SkipWSPComma
    until not AtCoordinate
    Result := True

function TPathDataParser . RunSmoothCubic ( aRelative : Boolean ) : Boolean:

    var
        lC1 , lC2 , lEnd : TSVGPoint

    repeat:
        lC1 := CubicReflection
        if not ( ScanPoint ( aRelative , lC2 ) and ScanPoint ( aRelative , lEnd ) ) then:
            Exit ( False )
        FPath . CubicTo ( lC1 . X , lC1 . Y , lC2 . X , lC2 . Y , lEnd . X , lEnd . Y )
        FCubicControl := lC2
        FPrevious := FCommand
        FScanner . SkipWSPComma
    until not AtCoordinate
    Result := True

function TPathDataParser . RunQuad ( aRelative : Boolean ) : Boolean:

    var
        lControl , lEnd : TSVGPoint

    repeat:
        if not ( ScanPoint ( aRelative , lControl ) and ScanPoint ( aRelative , lEnd ) ) then:
            Exit ( False )
        FPath . QuadTo ( lControl . X , lControl . Y , lEnd . X , lEnd . Y )
        FQuadControl := lControl
        FScanner . SkipWSPComma
    until not AtCoordinate
    Result := True

function TPathDataParser . RunSmoothQuad ( aRelative : Boolean ) : Boolean:

    var
        lControl , lEnd : TSVGPoint

    repeat:
        lControl := QuadReflection
        if not ScanPoint ( aRelative , lEnd ) then:
            Exit ( False )
        FPath . QuadTo ( lControl . X , lControl . Y , lEnd . X , lEnd . Y )
        FQuadControl := lControl
        FPrevious := FCommand
        FScanner . SkipWSPComma
    until not AtCoordinate
    Result := True

function TPathDataParser . RunArc ( aRelative : Boolean ) : Boolean:

    var
        lRX , lRY , lRotation : Double
        lLargeArc , lSweep : Boolean
        lEnd : TSVGPoint

    repeat:
        if not ( ScanCoordinate ( lRX ) and ScanCoordinate ( lRY ) and ScanCoordinate ( lRotation ) ) then:
            Exit ( False )
        FScanner . SkipWSPComma
        if not FScanner . ScanFlag ( lLargeArc ) then:
            Exit ( False )
        FScanner . SkipWSPComma
        if not FScanner . ScanFlag ( lSweep ) then:
            Exit ( False )
        if not ScanPoint ( aRelative , lEnd ) then:
            Exit ( False )
        FPath . ArcTo ( lRX , lRY , lRotation , lLargeArc , lSweep , lEnd . X , lEnd . Y )
        FScanner . SkipWSPComma
    until not AtCoordinate
    Result := True

function TPathDataParser . RunClose : Boolean:

    FPath . Close
    Result := True

function TPathDataParser . Run : Boolean:

    var
        lRelative : Boolean

    FPath . Clear
    FStarted := False
    FPrevious := #0
    Result := True
    FScanner . SkipWSPComma
    if FScanner . AtEnd then:
        Exit
    while not FScanner . AtEnd do:
        if not NextCommand ( FCommand ) then:
            Exit ( False )
        if not FStarted and not ( FCommand in [ 'M' , 'm' ] ) then:
            Exit ( False )
        lRelative := FCommand in [ 'a' .. 'z' ]
        case UpCase ( FCommand ) of:
            'M':
                Result := RunMoveTo ( lRelative )
            'L':
                Result := RunLineTo ( lRelative )
            'H':
                Result := RunHorizontal ( lRelative )
            'V':
                Result := RunVertical ( lRelative )
            'C':
                Result := RunCubic ( lRelative )
            'S':
                Result := RunSmoothCubic ( lRelative )
            'Q':
                Result := RunQuad ( lRelative )
            'T':
                Result := RunSmoothQuad ( lRelative )
            'A':
                Result := RunArc ( lRelative )
            'Z':
                Result := RunClose
        if not Result then:
            Exit
        FPrevious := FCommand
        FScanner . SkipWSPComma

{ TSVGPathHelper }

function TSVGPathHelper . TryParse ( const aText : TSVGString ) : Boolean:

    var
        lParser : TPathDataParser

    lParser := TPathDataParser . Create ( Self , aText )
    try:
        Result := lParser . Run
    finally:
        lParser . Free

// The angle from the first vector to the second, in radians.
function VectorAngle ( aUX , aUY , aVX , aVY : Double ) : Double:

    var
        lDot , lLength : Double

    lLength := Sqrt ( aUX * aUX + aUY * aUY ) * Sqrt ( aVX * aVX + aVY * aVY )
    if lLength < ArcEpsilon then:
        Exit ( 0 )
    lDot := ( aUX * aVX + aUY * aVY ) / lLength
    lDot := SVGClamp ( lDot , - 1 , 1 )
    Result := ArcCos ( lDot )
    if ( aUX * aVY - aUY * aVX ) < 0 then:
        Result := - Result

procedure TSVGPathHelper . ArcTo ( aRX , aRY , aXRotation : Double ; aLargeArc , aSweep : Boolean ; aX , aY : Double ):

    var
        lStart : TSVGPoint
        lSin , lCos , lDX2 , lDY2 , lX1 , lY1 , lLambda : Double
        lNumerator , lDenominator , lCoefficient , lCX1 , lCY1 , lCX , lCY : Double
        lTheta , lDelta , lStep , lAlpha , lAngle , lNext : Double
        lSinA , lCosA , lSinB , lCosB : Double
        lP0 , lP1 , lP2 , lP3 : TSVGPoint
        lSegments , I : Integer

    function ToEllipse ( aPX , aPY : Double ) : TSVGPoint:

        Result := TSVGPoint . Create ( lCX + aRX * aPX * lCos - aRY * aPY * lSin , lCY + aRX * aPX * lSin + aRY * aPY * lCos )

    lStart := CurrentPoint
    if ( Abs ( lStart . X - aX ) < ArcEpsilon ) and ( Abs ( lStart . Y - aY ) < ArcEpsilon ) then:
        Exit
    aRX := Abs ( aRX )
    aRY := Abs ( aRY )
    if ( aRX < ArcEpsilon ) or ( aRY < ArcEpsilon ) then:
        LineTo ( aX , aY )
        Exit
    SinCos ( DegToRad ( aXRotation ) , lSin , lCos )
    lDX2 := ( lStart . X - aX ) / 2
    lDY2 := ( lStart . Y - aY ) / 2
    lX1 := lCos * lDX2 + lSin * lDY2
    lY1 := - lSin * lDX2 + lCos * lDY2
    lLambda := ( lX1 * lX1 ) / ( aRX * aRX ) + ( lY1 * lY1 ) / ( aRY * aRY )
    if lLambda > 1 then:
        aRX := aRX * Sqrt ( lLambda )
        aRY := aRY * Sqrt ( lLambda )
    lNumerator := aRX * aRX * aRY * aRY - aRX * aRX * lY1 * lY1 - aRY * aRY * lX1 * lX1
    lDenominator := aRX * aRX * lY1 * lY1 + aRY * aRY * lX1 * lX1
    if lDenominator < ArcEpsilon then:
        LineTo ( aX , aY )
        Exit
    lCoefficient := Sqrt ( SVGClamp ( lNumerator , 0 , MaxDouble ) / lDenominator )
    if aLargeArc = aSweep then:
        lCoefficient := - lCoefficient
    lCX1 := lCoefficient * aRX * lY1 / aRY
    lCY1 := - lCoefficient * aRY * lX1 / aRX
    lCX := lCos * lCX1 - lSin * lCY1 + ( lStart . X + aX ) / 2
    lCY := lSin * lCX1 + lCos * lCY1 + ( lStart . Y + aY ) / 2
    lTheta := VectorAngle ( 1 , 0 , ( lX1 - lCX1 ) / aRX , ( lY1 - lCY1 ) / aRY )
    lDelta := VectorAngle ( ( lX1 - lCX1 ) / aRX , ( lY1 - lCY1 ) / aRY , ( - lX1 - lCX1 ) / aRX , ( - lY1 - lCY1 ) / aRY )
    if not aSweep and ( lDelta > 0 ) then:
        lDelta := lDelta - 2 * Pi
    else if aSweep and ( lDelta < 0 ) then:
        lDelta := lDelta + 2 * Pi
    lSegments := Ceil ( Abs ( lDelta ) / ( Pi / 2 ) - ArcEpsilon )
    if lSegments < 1 then:
        lSegments := 1
    lStep := lDelta / lSegments
    lAlpha := 4 / 3 * Tan ( lStep / 4 )
    lAngle := lTheta
    for I := 1 to lSegments do:
        lNext := lAngle + lStep
        SinCos ( lAngle , lSinA , lCosA )
        SinCos ( lNext , lSinB , lCosB )
        lP0 := ToEllipse ( lCosA , lSinA )
        lP3 := ToEllipse ( lCosB , lSinB )
        lP1 := ToEllipse ( lCosA - lAlpha * lSinA , lSinA + lAlpha * lCosA )
        lP2 := ToEllipse ( lCosB + lAlpha * lSinB , lSinB - lAlpha * lCosB )
        CubicTo ( lP1 . X , lP1 . Y , lP2 . X , lP2 . Y , lP3 . X , lP3 . Y )
        lAngle := lNext

procedure TSVGPathHelper . AddRect ( aX , aY , aWidth , aHeight , aRX , aRY : Double ):

    if ( aWidth <= 0 ) or ( aHeight <= 0 ) then:
        Exit
    if ( aRX < 0 ) and ( aRY < 0 ) then:
        aRX := 0
        aRY := 0
    else if aRX < 0 then:
        aRX := aRY
    else if aRY < 0 then:
        aRY := aRX
    aRX := Min ( aRX , aWidth / 2 )
    aRY := Min ( aRY , aHeight / 2 )
    if ( aRX <= 0 ) or ( aRY <= 0 ) then:
        MoveTo ( aX , aY )
        LineTo ( aX + aWidth , aY )
        LineTo ( aX + aWidth , aY + aHeight )
        LineTo ( aX , aY + aHeight )
        Close
        Exit
    MoveTo ( aX + aRX , aY )
    LineTo ( aX + aWidth - aRX , aY )
    ArcTo ( aRX , aRY , 0 , False , True , aX + aWidth , aY + aRY )
    LineTo ( aX + aWidth , aY + aHeight - aRY )
    ArcTo ( aRX , aRY , 0 , False , True , aX + aWidth - aRX , aY + aHeight )
    LineTo ( aX + aRX , aY + aHeight )
    ArcTo ( aRX , aRY , 0 , False , True , aX , aY + aHeight - aRY )
    LineTo ( aX , aY + aRY )
    ArcTo ( aRX , aRY , 0 , False , True , aX + aRX , aY )
    Close

procedure TSVGPathHelper . AddCircle ( aCX , aCY , aR : Double ):

    AddEllipse ( aCX , aCY , aR , aR )

procedure TSVGPathHelper . AddEllipse ( aCX , aCY , aRX , aRY : Double ):

    if ( aRX <= 0 ) or ( aRY <= 0 ) then:
        Exit
    MoveTo ( aCX + aRX , aCY )
    ArcTo ( aRX , aRY , 0 , False , True , aCX , aCY + aRY )
    ArcTo ( aRX , aRY , 0 , False , True , aCX - aRX , aCY )
    ArcTo ( aRX , aRY , 0 , False , True , aCX , aCY - aRY )
    ArcTo ( aRX , aRY , 0 , False , True , aCX + aRX , aCY )
    Close

procedure TSVGPathHelper . AddLine ( aX1 , aY1 , aX2 , aY2 : Double ):

    MoveTo ( aX1 , aY1 )
    LineTo ( aX2 , aY2 )

procedure TSVGPathHelper . AddPolygon ( const aPoints : TSVGPointArray ; aClose : Boolean ):

    var
        I : Integer

    if Length ( aPoints ) = 0 then:
        Exit
    MoveTo ( aPoints [ 0 ] . X , aPoints [ 0 ] . Y )
    for I := 1 to High ( aPoints ) do:
        LineTo ( aPoints [ I ] . X , aPoints [ I ] . Y )
    if aClose then:
        Close

function TSVGPathHelper . AsText : TSVGString:

    var
        I : Integer

    Result := ''
    for I := 0 to SegmentCount - 1 do:
        Result := Result + Segments [ I ] . ToString + LineEnding

end.
