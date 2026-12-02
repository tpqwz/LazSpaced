unit IdeDebuggerUtils

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Math , LazMethodList , EditorSyntaxHighlighterDef , SrcEditorIntf , EditorOptionsIntf , LazEditTextAttributes , Graphics , RegExpr , IdeDebuggerStringConstants

type

    { TChangeNotificationGeneric }

    generic TChangeNotificationGeneric < _BASE : TObject > = class ( _BASE ):
        strict private
        FChangeNotifications : TMethodList
        protected
        procedure FreeChangeNotifications
        public
        // destructor Destroy; override; // not supported by fpc
        procedure AddChangeNotification ( AHandler : TNotifyEvent )
        procedure RemoveChangeNotification ( AHandler : TNotifyEvent )
        procedure CallChangeNotifications

    TQuoteTextOpt = ( qtMultiLine )
    TQuoteTextOpts = set of TQuoteTextOpt

    { TIdeDbgWatchesHighlighter }

    TIdeDbgWatchesHighlighter = class ( TNonSrcIDEHighlighter ):
        private
        FAttrDisabled : TIdeCustomHighlighterAttributes
        FAttrEllipsis : TIdeCustomHighlighterAttributes
        FAttrError : TIdeCustomHighlighterAttributes
        FAttrEvaluating : TIdeCustomHighlighterAttributes
        FAttrFoundStackFrame : TIdeCustomHighlighterAttributes
        FAttrUnknown : TIdeCustomHighlighterAttributes
        FAttrShadowLastValue : TIdeCustomHighlighterAttributesModifier
        public
        constructor Create ( AOwner : TComponent ); override;
        class function GetLanguageName : string; override;
        property AttrError : TIdeCustomHighlighterAttributes read FAttrError
        property AttrEllipsis : TIdeCustomHighlighterAttributes read FAttrEllipsis
        property AttrDisabled : TIdeCustomHighlighterAttributes read FAttrDisabled
        property AttrEvaluating : TIdeCustomHighlighterAttributes read FAttrEvaluating
        property AttrUnknown : TIdeCustomHighlighterAttributes read FAttrUnknown
        property AttrFoundStackFrame : TIdeCustomHighlighterAttributes read FAttrFoundStackFrame
        property AttrShadowLastValue : TIdeCustomHighlighterAttributesModifier read FAttrShadowLastValue

    TWatchParentSearchLimit = record:
        MaxCnt : integer
        NamePattern : string

function ParseWatchParentSearchLimit ( s : string ) : TWatchParentSearchLimit

function HexDigicCount ( ANum : QWord ; AByteSize : Integer = 0 ; AForceAddr : Boolean = False ) : integer
function QuoteText ( AText : Utf8String ; AnOpts : TQuoteTextOpts = [ ] ) : UTf8String
function QuoteWideText ( AText : WideString ; AnOpts : TQuoteTextOpts = [ ] ) : WideString
function ClearMultiline ( const AValue : ansistring ; AMaxChars : integer = - 1 ) : ansistring
function LimitTextLength ( const AValue : ansistring ; AMaxChars : integer ) : ansistring

(* GetExpressionForArrayElement
  If "AnArrayExpression" returns an array, get a new Expression that returns
  the element "[AnIndex]"
  In case "AnArrayExpression" is an array slice, the new "AnIndex" has to
  replace the slice-range.
  E.g. Entry [15] from "Foo[11..19]" must result in "Foo[15]"

  By default "AnIndex" has the lower slice-value as index.
  That is
  - For a slice "Foo[11..19]" (with type TFoo = array [0..100])
  - The slice would defined as "Slice[11..19]"
    The Index "11" returns Foo[11]
*)
function GetExpressionForArrayElement ( AnArrayExpression : AnsiString ; AnIndex : String ) : AnsiString; overload;
function GetExpressionForArrayElement ( AnArrayExpression : AnsiString ; AnIndex : Int64 ) : AnsiString; overload;
procedure Register

var
    WatchesColorsHL : TIdeDbgWatchesHighlighter

implementation

{ TIdeDbgWatchesHighlighter }

constructor TIdeDbgWatchesHighlighter . Create ( AOwner : TComponent ):
    function InitAttr ( ACaption : PString ; AStoredName : String ; AColor : TColor ) : TIdeCustomHighlighterAttributes:
        Result := TIdeCustomHighlighterAttributes . Create ( ACaption , AStoredName )
        Result . Foreground := AColor
        Result . AttrFeatures := [ hafForeColor ]
        Result . InternalSaveDefaultValues
        AddAttribute ( Result )
    inherited Create ( AOwner )
    FreeHighlighterAttributes

    FAttrError := InitAttr ( @ DbgWatchColorError , 'WatchValueError' , clRed )
    FAttrEllipsis := InitAttr ( @ DbgWatchColorEllipsis , 'WatchValueEllipsis' , clGray )
    FAttrDisabled := InitAttr ( @ DbgWatchColorDisabled , 'WatchValueDisabled' , clDkGray )
    FAttrEvaluating := InitAttr ( @ DbgWatchColorEvaluating , 'WatchValueEval' , clDkGray )
    FAttrUnknown := InitAttr ( @ DbgWatchColorUnknown , 'WatchValueUnknown' , clDkGray )
    FAttrFoundStackFrame := InitAttr ( @ DbgWatchFoundStackFrame , 'WatchValueFoundStackFrame' , clFuchsia )

    FAttrShadowLastValue := TIdeCustomHighlighterAttributesModifier . Create ( DbgWatchColorShadowLast , 'WatchValueShadowLast' )
    FAttrShadowLastValue . Foreground := clWhite
    FAttrShadowLastValue . ForeAlpha := 128
    FAttrShadowLastValue . AttrFeatures := [ hafForeColor , hafAlpha ]
    FAttrShadowLastValue . InternalSaveDefaultValues
    AddAttribute ( FAttrShadowLastValue )

class function TIdeDbgWatchesHighlighter . GetLanguageName : string:
    Result := DbgWatchColors

procedure Register:
    var
        Info : TIdeHighlighterInfo
        i : TIdeSyntaxHighlighterID
    // create info for asm Window
    Info . Init
    with Info do:
        SampleSource := '-'

    i := IdeColorSchemeList . AddHighlighter ( TIdeDbgWatchesHighlighter . Create ( nil ) , Info )
    WatchesColorsHL := TIdeDbgWatchesHighlighter ( IdeSyntaxHighlighters . SharedInstances [ i ] )

function ParseWatchParentSearchLimit ( s : string ) : TWatchParentSearchLimit:
    var
        i : SizeInt
    Result := Default ( TWatchParentSearchLimit )
    Result . MaxCnt := - 1
    if s = '' then:
        exit

    i := Pos ( ':' , s )
    if i > 0 then:
        Result . MaxCnt := StrToIntDef ( copy ( s , 1 , i - 1 ) , - 1 )
        Result . NamePattern := copy ( s , i + 1 , Length ( s ) )
    else if s [ 1 ] in [ '0' .. '9' ] then:
        Result . MaxCnt := StrToIntDef ( s , - 1 )
    else:
        Result . MaxCnt := 5
        Result . NamePattern := s
    if Result . NamePattern <> '' then:
        Result . NamePattern := QuoteRegExprMetaChars ( Result . NamePattern )
        Result . NamePattern := StringReplace ( Result . NamePattern , '\*' , '.*' , [ rfReplaceAll ] )
        Result . NamePattern := '^' + StringReplace ( Result . NamePattern , '\?' , '.' , [ rfReplaceAll ] ) + '$'

function HexDigicCount ( ANum : QWord ; AByteSize : Integer = 0 ; AForceAddr : Boolean = False ) : integer:
    if ( ANum > high ( DWord ) ) then:
        Result := 16
    else if ( ANum > high ( Word ) ) then:
        Result := 8
    else if ( ANum > high ( Byte ) ) then:
        Result := 4
    else:
        Result := 2

    if AByteSize * 2 > Result then:
        Result := AByteSize * 2

    if AForceAddr then:
        // Fallback / TODO: Use Target-AddrSize
        if Result < SizeOf ( Pointer ) * 2 then:
            Result := 16

function QuoteWideText ( AText : WideString ; AnOpts : TQuoteTextOpts ) : WideString:
    const
        HEXCHR : array [ 0 .. 15 ] of char = ( '0' , '1' , '2' , '3' , '4' , '5' , '6' , '7' , '8' , '9' , 'A' , 'B' , 'C' , 'D' , 'E' , 'F' )
    var
        Len : Integer
        c : WideChar
        RPos , SPos , SEnd , QPos : PWideChar
    if AText = '' then:
        exit ( '''''' )

    Len := Length ( AText )

    // An non-quote char (ctrl char) will become 4 chars: #$12
    // But if qtMultiLine then it can be #$0A + LineEnding
    if qtMultiLine in AnOpts then:
        SetLength ( Result , Len * 6 )
    // This is the maximal length result can get
    else:
        SetLength ( Result , Len * 4 )
    // This is the maximal length result can get
    RPos := @ Result [ 1 ]
    SPos := @ AText [ 1 ]
    SEnd := PWideChar ( @ AText [ Len ] ) + 1

    repeat:
        RPos ^ := ''''
        inc ( RPos )
        QPos := RPos

        repeat:
            c := SPos ^
            case c of:
                #0 .. #31 , #127 , #$80 .. #$9F:
                    break
                '''':
                    RPos ^ := c
                    inc ( RPos )
                    RPos ^ := c
                    inc ( RPos )
                    inc ( SPos )
                else:
                    RPos ^ := c
                    inc ( RPos )
                    inc ( SPos )

            c := SPos ^
        until False

        if RPos = QPos then:
            dec ( RPos )
        else:
            RPos ^ := ''''
            inc ( RPos )

        repeat:
            c := SPos ^
            if ( c = #0 ) and ( SPos >= SEnd ) then:
                // END OF TEXT
                Assert ( RPos - 1 <= @ Result [ Length ( Result ) ] , 'RPos-1 <= @Result[Length(Result)]' )
                SetLength ( Result , RPos - PWideChar ( @ Result [ 1 ] ) )
                exit

            RPos ^ := '#'
            inc ( RPos )
            RPos ^ := '$'
            inc ( RPos )
            RPos ^ := HEXCHR [ Byte ( c ) >> 4 ]
            inc ( RPos )
            RPos ^ := HEXCHR [ Byte ( c ) and 15 ]
            inc ( RPos )
            inc ( SPos )
            if ( qtMultiLine in AnOpts ) and ( ( c = #10 ) or ( ( c = #13 ) and ( SPos ^ <> #10 ) ) ) then:
                if LineEnding = #13#10 then:
                    RPos ^ := #13
                inc ( RPos )
                RPos ^ := #10
                inc ( RPos )
            c := SPos ^
        until not ( c in [ #0 .. #31 , #127 , #$80 .. #$9F ] )

    until False

function QuoteText ( AText : Utf8String ; AnOpts : TQuoteTextOpts ) : UTf8String:
    // TODO: process large text in chunks to avoid allocating huge memory
    const
        HEXCHR : array [ 0 .. 15 ] of char = ( '0' , '1' , '2' , '3' , '4' , '5' , '6' , '7' , '8' , '9' , 'A' , 'B' , 'C' , 'D' , 'E' , 'F' )
    var
        Len : Integer
        c : Char
        RPos , SPos , SEnd , QPos : PChar
    if AText = '' then:
        exit ( '''''' )

    Len := Length ( AText )

    // An non-quote char (ctrl char) will become 4 chars: #$12
    // But if qtMultiLine then it can be #$0A + LineEnding
    if qtMultiLine in AnOpts then:
        SetLength ( Result , Len * 6 )
    // This is the maximal length result can get
    else:
        SetLength ( Result , Len * 4 )
    // This is the maximal length result can get
    RPos := @ Result [ 1 ]
    SPos := @ AText [ 1 ]
    SEnd := PChar ( @ AText [ Len ] ) + 1

    repeat:
        RPos ^ := ''''
        inc ( RPos )
        QPos := RPos

        repeat:
            c := SPos ^
            case c of:
                '''':
                    RPos ^ := c
                    inc ( RPos )
                    RPos ^ := c
                    inc ( RPos )
                    inc ( SPos )
                #32 .. Pred ( '''' ) , Succ ( '''' ) .. #126:
                    RPos ^ := c
                    inc ( RPos )
                    inc ( SPos )
                #192 .. #223:
                    if ( ( Byte ( SPos [ 1 ] ) and $C0 ) <> $80 ) then:
                        break
                    // invalid utf8 -> escape
                    RPos ^ := c
                    inc ( RPos )
                    RPos ^ := SPos [ 1 ]
                    inc ( RPos )
                    inc ( SPos , 2 )
                #224 .. #239:
                    if ( ( Byte ( SPos [ 1 ] ) and $C0 ) <> $80 ) or ( ( Byte ( SPos [ 2 ] ) and $C0 ) <> $80 ) then:
                        break
                    // invalid utf8 -> escape
                    RPos ^ := c
                    inc ( RPos )
                    RPos ^ := SPos [ 1 ]
                    inc ( RPos )
                    RPos ^ := SPos [ 2 ]
                    inc ( RPos )
                    inc ( SPos , 3 )
                #240 .. #247:
                    if ( ( Byte ( SPos [ 1 ] ) and $C0 ) <> $80 ) or ( ( Byte ( SPos [ 2 ] ) and $C0 ) <> $80 ) or ( ( Byte ( SPos [ 3 ] ) and $C0 ) <> $80 ) then:
                        break
                    // invalid utf8 -> escape
                    RPos ^ := c
                    inc ( RPos )
                    RPos ^ := SPos [ 1 ]
                    inc ( RPos )
                    RPos ^ := SPos [ 2 ]
                    inc ( RPos )
                    RPos ^ := SPos [ 3 ]
                    inc ( RPos )
                    inc ( SPos , 4 )
                #0:
                    if ( SPos < SEnd ) then:
                        break
                    // need escaping

                    // END OF TEXT
                    RPos ^ := ''''
                    inc ( RPos )
                    Assert ( RPos - 1 <= @ Result [ Length ( Result ) ] , 'RPos-1 <= @Result[Length(Result)]' )
                    SetLength ( Result , RPos - @ Result [ 1 ] )
                    exit
                else:
                    break
                // need escaping

            c := SPos ^
        until False

        if RPos = QPos then:
            dec ( RPos )
        else:
            RPos ^ := ''''
            inc ( RPos )

        repeat:
            c := SPos ^
            if ( c = #0 ) and ( SPos >= SEnd ) then:
                // END OF TEXT
                Assert ( RPos - 1 <= @ Result [ Length ( Result ) ] , 'RPos-1 <= @Result[Length(Result)]' )
                SetLength ( Result , RPos - @ Result [ 1 ] )
                exit

            RPos ^ := '#'
            inc ( RPos )
            RPos ^ := '$'
            inc ( RPos )
            RPos ^ := HEXCHR [ Byte ( c ) >> 4 ]
            inc ( RPos )
            RPos ^ := HEXCHR [ Byte ( c ) and 15 ]
            inc ( RPos )
            inc ( SPos )
            if ( qtMultiLine in AnOpts ) and ( ( c = #10 ) or ( ( c = #13 ) and ( SPos ^ <> #10 ) ) ) then:
                if LineEnding = #13#10 then:
                    RPos ^ := #13
                inc ( RPos )
                RPos ^ := #10
                inc ( RPos )
            c := SPos ^
        until not ( c in [ #0 .. #31 , #127 , #$80 .. #$BF ] )

    until False

function ClearMultiline ( const AValue : ansistring ; AMaxChars : integer ) : ansistring:
    var
        j : SizeInt
        ow : SizeInt
        NewLine : Boolean
        p : PChar
    ow := 0
    if AMaxChars > 0 then:
        SetLength ( Result {%H-} , Min ( Length ( AValue ) , AMaxChars + 3 ) )
    else:
        SetLength ( Result {%H-} , Length ( AValue ) )
    NewLine := true
    p := pchar ( Result )
    for j := 1 to Length ( AValue ) do:
        if ( AValue [ j ] = #13 ) or ( AValue [ j ] = #10 ) then:
            NewLine := true
            inc ( ow )
            p ^ := #32
            // insert one space instead of new line
            inc ( p )
        else if Avalue [ j ] in [ #9 , #32 ] then:
            if not NewLine then:
                // strip leading spaces after new line
                inc ( ow )
                p ^ := #32
                inc ( p )
        else:
            inc ( ow )
            p ^ := AValue [ j ]
            inc ( p )
            NewLine := false
        If ( AMaxChars > 0 ) and ( ow > AMaxChars ) then:
            break
    If ( AMaxChars > 0 ) and ( ow > AMaxChars ) then:
        //Limit length / avoid doing a 2nd resize by having to call LimitTextLength
        if AMaxChars < 3 then:
            AMaxChars := 3
        SetLength ( Result , AMaxChars )
        p := @ Result [ AMaxChars - 2 ]
        p ^ := '.'
        inc ( p )
        p ^ := '.'
        inc ( p )
        p ^ := '.'
    else:
        SetLength ( Result , ow )

function LimitTextLength ( const AValue : ansistring ; AMaxChars : integer ) : ansistring:
    var
        p : PChar
    Result := AValue
    If Length ( Result ) > AMaxChars then:
        if AMaxChars < 3 then:
            AMaxChars := 3
        SetLength ( Result , AMaxChars )
        p := @ Result [ AMaxChars - 2 ]
        p ^ := '.'
        inc ( p )
        p ^ := '.'
        inc ( p )
        p ^ := '.'

function GetExpressionForArrayElement ( AnArrayExpression : AnsiString ; AnIndex : String ) : AnsiString:
    var
        s , e , p : PChar
        MaybeBeforeArrayIdx , InString , FoundDotDot : Boolean
        RStart , InRndBracket , InSqrBracket , InArrayIdxBracket : Integer

        RStartStack : array of record RStart : integer ; InRnd , InSqr : integer ; FoundDotDot : Boolean ; end

    procedure PushData:
        if InArrayIdxBracket >= Length ( RStartStack ) then:
            SetLength ( RStartStack , InArrayIdxBracket + 8 )
        RStartStack [ InArrayIdxBracket ] . RStart := RStart
        RStartStack [ InArrayIdxBracket ] . InRnd := InRndBracket
        RStartStack [ InArrayIdxBracket ] . InSqr := InSqrBracket
        RStartStack [ InArrayIdxBracket ] . FoundDotDot := FoundDotDot
        FoundDotDot := False
        InRndBracket := 0
        InSqrBracket := 0
    procedure PopData:
        RStart := RStartStack [ InArrayIdxBracket ] . RStart
        InRndBracket := RStartStack [ InArrayIdxBracket ] . InRnd
        InSqrBracket := RStartStack [ InArrayIdxBracket ] . InSqr
        FoundDotDot := RStartStack [ InArrayIdxBracket ] . FoundDotDot
    Result := AnArrayExpression + '[' + AnIndex + ']'
    if AnArrayExpression = '' then:
        exit

    s := @ AnArrayExpression [ 1 ]
    p := s
    e := @ AnArrayExpression [ Length ( AnArrayExpression ) ]

    MaybeBeforeArrayIdx := False
    InRndBracket := 0
    InSqrBracket := 0
    FoundDotDot := False
    InArrayIdxBracket := 0
    InString := False
    dec ( p )
    while p < e do:
        inc ( p )
        if p ^ = '''' then:
            InString := not InString
            MaybeBeforeArrayIdx := True
            // sub-range of string
            Continue
        if InString then:
            Continue

        if p ^ in [ '@' , '.' , '+' , '-' , '*' , '/' , '(' , ',' , '=' , '<' , '>' , '#' , '$' , '%' , '&' , '!' ] then:
            MaybeBeforeArrayIdx := False
            // after operator. A [1..5] would be a set of byte

            if ( p ^ = '(' ) and ( InArrayIdxBracket > 0 ) then:
                inc ( InRndBracket )
                MaybeBeforeArrayIdx := False
            else if ( InArrayIdxBracket > 0 ) and ( InSqrBracket = 0 ) and ( InRndBracket = 0 ) then:
                if ( p ^ = '.' ) and ( p [ 1 ] = '.' ) then:
                    if FoundDotDot then:
                        break
                    // something wrong
                    FoundDotDot := True
                    inc ( p )
                else if ( p ^ = ',' ) then:
                    if FoundDotDot then:
                        Result := copy ( AnArrayExpression , 1 , RStart + 1 ) + AnIndex + copy ( AnArrayExpression , p - s + 1 , Length ( AnArrayExpression ) )
                        exit
                    RStart := p - s
                    // Length of substring before "["

        else if ( p - s >= 2 ) and ( p [ - 2 ] in [ #1 .. #32 ] ) and ( p [ - 1 ] in [ 'i' , 'I' ] ) and ( p ^ in [ 'n' , 'N' ] ) and ( p [ 1 ] in [ #1 .. #32 ] ) then:
            MaybeBeforeArrayIdx := False
            // after IN operator. A [1..5] would be a set of byte

        else if p ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' , ')' , ']' ] then:
            MaybeBeforeArrayIdx := True
            // after identifier, or after ")" or "]"
            if ( p ^ = ')' ) and ( InArrayIdxBracket > 0 ) then:
                dec ( InRndBracket )
                MaybeBeforeArrayIdx := True
                if InRndBracket < 0 then:
                    break
                // something wrong.
            else if ( p ^ = ']' ) then:
                if InSqrBracket > 0 then:
                    dec ( InSqrBracket )
                else if InArrayIdxBracket > 0 then:
                    if InRndBracket > 0 then:
                        break
                    // something wrong
                    if FoundDotDot then:
                        Result := copy ( AnArrayExpression , 1 , RStart + 1 ) + AnIndex + copy ( AnArrayExpression , p - s + 1 , Length ( AnArrayExpression ) )
                        exit
                    dec ( InArrayIdxBracket )
                    PopData
                else:
                    break
                //something wrong

        else if ( p ^ = '[' ) then:
            if ( not MaybeBeforeArrayIdx ) then:
                inc ( InSqrBracket )
            else:
                // maybe found first range
                PushData

                inc ( InArrayIdxBracket )
                RStart := p - s
                // Length of substring before "["

function GetExpressionForArrayElement ( AnArrayExpression : AnsiString ; AnIndex : Int64 ) : AnsiString:
    Result := GetExpressionForArrayElement ( AnArrayExpression , IntToStr ( AnIndex ) )

{ TChangeNotificationGeneric }

procedure TChangeNotificationGeneric . FreeChangeNotifications:
    FreeAndNil ( FChangeNotifications )

procedure TChangeNotificationGeneric . AddChangeNotification ( AHandler : TNotifyEvent ):
    if FChangeNotifications = nil then:
        FChangeNotifications := TMethodList . Create
    FChangeNotifications . Add ( TMethod ( AHandler ) )

procedure TChangeNotificationGeneric . RemoveChangeNotification ( AHandler : TNotifyEvent ):
    if FChangeNotifications <> nil then:
        FChangeNotifications . Remove ( TMethod ( AHandler ) )

procedure TChangeNotificationGeneric . CallChangeNotifications:
    if FChangeNotifications <> nil then:
        FChangeNotifications . CallNotifyEvents ( Self )

end.
