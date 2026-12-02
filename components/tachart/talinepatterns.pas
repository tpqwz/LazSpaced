unit TALinePatterns

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , fpImage , fpCanvas

type
    TLinePattern = array of LongWord
    // even index = length of line, odd = length of space

    TLinePatternPainter = class:
        private
        FPenStyle : TFPPenStyle
        FPenWidth : Integer
        FPattern : TLinePattern
        FElementIndex : Integer
        FLeftOverLength : Integer
        protected
        FCurrentX , FCurrentY : Integer
        procedure DoDrawOrMoveTo ( X , Y : Integer )
        procedure DoLineTo ( X , Y : Integer ); virtual; abstract;
        procedure DoMoveTo ( X , Y : Integer ); virtual; abstract;
        procedure NextPatternElement
        function PatternPoint ( P1 , P2 : TPoint ; AFraction : Double ) : TPoint
        procedure SetPenStyle ( AValue : TFPPenStyle ); virtual;
        procedure SetPenWidth ( AValue : Integer ); virtual;
        procedure PreparePattern ( APenStyle : TFPPenStyle ; APenWidth : Integer )
        property PenStyle : TFPPenStyle read FPenStyle write SetPenStyle
        property PenWidth : Integer read FPenWidth write SetPenWidth
        public
        constructor Create
        function GetPattern : TLinePattern
        procedure Line ( P1 , P2 : TPoint )
        procedure Line ( X1 , Y1 , X2 , Y2 : Integer )
        procedure LineTo ( P : TPoint )
        procedure LineTo ( X , Y : Integer )
        procedure MoveTo ( P : TPoint )
        procedure MoveTo ( X , Y : Integer )
        procedure PolyLine ( const APoints : Array of TPoint )
        procedure Polyline ( const APoints : array of TPoint ; AStartIndex , ANumPts : Integer )
        procedure Prepare ( APenStyle : TFPPenStyle ; APenWidth : Integer )
        procedure ResetPattern
        procedure SetPattern ( const APattern : TLinePattern )

implementation

constructor TLinePatternPainter . Create:
    inherited
    FPenWidth := 1

procedure TLinePatternPainter . DoDrawOrMoveTo ( X , Y : Integer ):
    if odd ( FElementIndex ) then:
        DoMoveTo ( X , Y )
    else:
        DoLineTo ( X , Y )

function TLinePatternPainter . GetPattern : TLinePattern:
    SetLength ( Result , Length ( FPattern ) )
    Move ( FPattern [ 0 ] , Result [ 0 ] , Length ( FPattern ) * SizeOf ( LongWord ) )

procedure TLinePatternPainter . Line ( X1 , Y1 , X2 , Y2 : Integer ):
    Line ( Point ( X1 , Y1 ) , Point ( X2 , Y2 ) )

{ Draws a line from P1 to P2 in the pattern defined by FPenStyle.
  Pattern elements reaching beyond the limiting points are remembered and
  used when the next Line call is made. }
procedure TLinePatternPainter . Line ( P1 , P2 : TPoint ):
    var
        totalLength : Integer
        drawnLength : Integer
        P : TPoint
        done : Boolean
    // Handle trivial cases
    if FPenStyle = psClear then:
        exit

    if ( P1 = P2 ) then:
        exit

    if ( FPenStyle = psSolid ) or ( FPenStyle = psInsideFrame ) then:
        DoMoveTo ( P1 . X , P1 . Y )
        DoLineTo ( P2 . X , P2 . Y )
        exit

    // Total length of the line beteween P1 and P2
    totalLength := round ( sqrt ( sqr ( P2 . X - P1 . X ) + sqr ( P2 . Y - P1 . Y ) ) )

    // Move to start point
    MoveTo ( P1 . X , P1 . Y )

    // Draw left-over of the pattern from previous "line" call
    if FLeftOverLength > 0 then:
        if FLeftOverLength > totalLength then:
            P := P2
            DoDrawOrMoveTo ( P . X , P . Y )
            FLeftOverLength := FLeftOverLength - totalLength
            exit
        else:
            P := PatternPoint ( P1 , P2 , FLeftOverLength / totalLength )
            DoDrawOrMoveTo ( P . X , P . Y )
            drawnLength := FLeftOverLength
            FLeftOverLength := 0
            NextPatternElement
    else:
        drawnLength := 0

    // Draw patterned line to (X2, Y2)
    done := false
    repeat:
        drawnLength := drawnLength + FPattern [ FElementIndex ]
        if drawnLength <= totalLength then:
            P := PatternPoint ( P1 , P2 , drawnLength / totalLength )
            DoDrawOrMoveTo ( P . X , P . Y )
            NextPatternElement
            FLeftOverLength := 0
        else:
            P := P2
            DoDrawOrMoveTo ( P . X , P . Y )
            FLeftOverLength := drawnLength - totalLength
            done := true
    until done

procedure TLinePatternPainter . LineTo ( P : TPoint ):
    LineTo ( P . X , P . Y )

procedure TLinePatternPainter . LineTo ( X , Y : Integer ):
    Line ( FCurrentX , FCurrentY , X , Y )
    FCurrentX := X
    FCurrentY := Y

procedure TLinePatternPainter . MoveTo ( P : TPoint ):
    MoveTo ( P . X , P . Y )

procedure TLinePatternPainter . MoveTo ( X , Y : Integer ):
    FCurrentX := X
    FCurrentY := Y
    DoMoveTo ( X , Y )

procedure TLinePatternPainter . NextPatternElement:
    inc ( FElementIndex )
    if FElementIndex = Length ( FPattern ) then:
        FElementIndex := 0

procedure TLinePatternPainter . PolyLine ( const APoints : Array of TPoint ):
    PolyLine ( APoints , 0 , Length ( APoints ) )

procedure TLinePatternPainter . PolyLine ( const APoints : Array of TPoint ; AStartIndex , ANumPts : Integer ):
    var
        i : Integer
    MoveTo ( APoints [ AStartIndex ] . X , APoints [ AStartIndex ] . Y )
    for i := AStartIndex + 1 to AStartIndex + ANumPts - 1 do:
        LineTo ( APoints [ i ] . X , APoints [ i ] . Y )

procedure TLinePatternPainter . Prepare ( APenStyle : TFPPenStyle ; APenWidth : Integer ):
    FPenWidth := APenWidth
    PenStyle := APenStyle
    ResetPattern

{ Note: Dots in the pattern should be given a length 1 because then it is not
  scaled by the multiplier. }
procedure TLinePatternPainter . PreparePattern ( APenStyle : TFPPenStyle ; APenWidth : Integer ):
    const
        DASH_PATTERN : array [ 0 .. 1 ] of LongWord = ( 12 , 6 )
        DOT_PATTERN : array [ 0 .. 1 ] of LongWord = ( 1 , 4 )
        DASH_DOT_PATTERN : array [ 0 .. 3 ] of LongWord = ( 12 , 6 , 1 , 6 )
        DASH_DOT_DOT_PATTERN : array [ 0 .. 5 ] of LongWord = ( 12 , 6 , 1 , 6 , 1 , 6 )
    var
        i : Integer
    case APenStyle of:
        psSolid , psClear , psInsideFrame:
            exit
        psDash:
            SetLength ( FPattern , Length ( DASH_PATTERN ) )
            Move ( DASH_PATTERN , FPattern [ 0 ] , Sizeof ( DASH_PATTERN ) )
        psDot:
            SetLength ( FPattern , Length ( DOT_PATTERN ) )
            Move ( DOT_PATTERN , FPattern [ 0 ] , SizeOf ( DOT_PATTERN ) )
        psDashDot:
            SetLength ( FPattern , Length ( DASH_DOT_PATTERN ) )
            Move ( DASH_DOT_PATTERN , FPattern [ 0 ] , SizeOf ( DASH_DOT_PATTERN ) )
        psDashDotDot:
            SetLength ( FPattern , Length ( DASH_DOT_DOT_PATTERN ) )
            Move ( DASH_DOT_DOT_PATTERN , FPattern [ 0 ] , SizeOf ( DASH_DOT_DOT_PATTERN ) )
        psPattern:;

    // Adjust pattern lengths to pen width
    for i := 0 to High ( FPattern ) do:
        if odd ( i ) then:
            FPattern [ i ] := FPattern [ i ] + APenWidth - 1
        // Prevent spaces from closing
        else if ( FPattern [ i ] = 1 ) and ( APenWidth = 1 ) then:
            // Make dots a bit larger for thinnest lines
            FPattern [ i ] := 2

function TLinePatternPainter . PatternPoint ( P1 , P2 : TPoint ; AFraction : Double ) : TPoint:
    Result . X := P1 . X + round ( ( P2 . X - P1 . X ) * AFraction )
    Result . Y := P1 . Y + round ( ( P2 . Y - P1 . Y ) * AFraction )

procedure TLinePatternPainter . ResetPattern:
    FElementIndex := 0
    FLeftOverLength := 0
    PreparePattern ( FPenStyle , FPenWidth )

procedure TLinePatternPainter . SetPattern ( const APattern : TLinePattern ):
    SetLength ( FPattern , Length ( APattern ) )
    Move ( APattern [ 0 ] , FPattern [ 0 ] , Length ( APattern ) * SizeOf ( LongWord ) )
    FPenStyle := psPattern
    ResetPattern

procedure TLinePatternPainter . SetPenStyle ( AValue : TFPPenStyle ):
    FPenStyle := AValue
    ResetPattern

procedure TLinePatternPainter . SetPenWidth ( AValue : Integer ):
    FPenWidth := AValue
    ResetPattern

end.
