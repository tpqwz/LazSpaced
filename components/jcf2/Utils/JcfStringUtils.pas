unit JcfStringUtils

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is JcfStringUtils, released October 2008.
The Initial Developer of the Original Code is Paul Ishenin 
Portions created by Paul Ishenin are Copyright (C) 1999-2008 Paul Ishenin
All Rights Reserved. 
Contributor(s): Anthony Steele. 

The contents of this file are subject to the Mozilla Public License Version 1.1
(the "License"). you may not use this file except in compliance with the License.
You may obtain a copy of the License at http://www.mozilla.org/NPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied.
See the License for the specific language governing rights and limitations 
under the License.

Alternatively, the contents of this file may be used under the terms of
the GNU General Public License Version 2 or later (the "GPL") 
See http://www.gnu.org/licenses/gpl.html
------------------------------------------------------------------------------*)
{*)}

{$mode delphi}

{
This unit contains string utility code
For use when the JCL string functions are not avaialable
}
interface

uses SysUtils , Classes , StrUtils , LazStringUtils

const
    NativeNull = Char ( #0 )
    NativeSoh = Char ( #1 )
    NativeStx = Char ( #2 )
    NativeEtx = Char ( #3 )
    NativeEot = Char ( #4 )
    NativeEnq = Char ( #5 )
    NativeAck = Char ( #6 )
    NativeBell = Char ( #7 )
    NativeBackspace = Char ( #8 )
    NativeTab = Char ( #9 )
    NativeLineFeed = AnsiChar ( #10 )
    NativeVerticalTab = Char ( #11 )
    NativeFormFeed = Char ( #12 )
    NativeCarriageReturn = AnsiChar ( #13 )
    NativeCrLf = AnsiString ( #13#10 )
    NativeSo = Char ( #14 )
    NativeSi = Char ( #15 )
    NativeDle = Char ( #16 )
    NativeDc1 = Char ( #17 )
    NativeDc2 = Char ( #18 )
    NativeDc3 = Char ( #19 )
    NativeDc4 = Char ( #20 )
    NativeNak = Char ( #21 )
    NativeSyn = Char ( #22 )
    NativeEtb = Char ( #23 )
    NativeCan = Char ( #24 )
    NativeEm = Char ( #25 )
    NativeEndOfFile = Char ( #26 )
    NativeEscape = Char ( #27 )
    NativeFs = Char ( #28 )
    NativeGs = Char ( #29 )
    NativeRs = Char ( #30 )
    NativeUs = Char ( #31 )
    NativeSpace = Char ( ' ' )
    NativeComma = Char ( ',' )
    NativeBackslash = Char ( '\' )
    NativeForwardSlash = Char ( '/' )

    {$IFDEF MSWINDOWS}
    NativeLineBreak = NativeCrLf ; PathSeparator = '\' ; {$ENDIF MSWINDOWS} {$IFDEF UNIX} NativeLineBreak = NativeLineFeed ; PathSeparator = '/' ; {$ENDIF UNIX} {$IFDEF CPUWASM} NativeLineBreak = NativeLineFeed ; PathSeparator = '/'
    {$ENDIF}
    DirDelimiter = PathSeparator
    NativeHexDigits = [ '0' .. '9' , 'A' .. 'F' , 'a' .. 'f' ]
    NativeWhiteSpace = [ NativeTab , NativeLineFeed , NativeVerticalTab , NativeFormFeed , NativeCarriageReturn , NativeSpace ]

    NativeTabSpace = [ NativeSpace , NativeTab ]
    NativeDoubleQuote = Char ( '"' )
    NativeSingleQuote = Char ( '''' )

function CharInSet ( const C : Char ; const testSet : TSysCharSet ) : Boolean
function CharIsAlpha ( const C : Char ) : Boolean
function CharIsAlphaNum ( const C : Char ) : Boolean
function CharIsWordChar ( const c : Char ) : Boolean
function CharIsWordCharOrDigit ( const c : Char ) : Boolean
function CharIsControl ( const C : Char ) : Boolean
function CharIsDigit ( const C : Char ) : Boolean
function CharIsReturn ( const C : Char ) : Boolean
function CharIsWhiteSpace ( const C : Char ) : Boolean
function CharIsWhiteSpaceNoReturn ( const c : Char ) : boolean
function CharIsPuncChar ( const c : Char ) : boolean

function StrIsAlpha ( const S : string ) : Boolean
function StrIsAlphaNum ( const S : string ) : Boolean
function CharIsHexDigitDot ( const c : Char ) : Boolean
function CharIsBinDigit ( const c : Char ) : Boolean

function StrTrimQuotes ( const S : string ) : string
function StrAfter ( const SubStr , S : string ) : string
function StrBefore ( const SubStr , S : string ) : string
function StrChopRight ( const S : string ; N : Integer ) : string
function StrLastPos ( const SubStr , S : string ) : Integer

function StrLeft ( const S : string ; Count : Integer ) : string
function StrRestOf ( const S : string ; N : Integer ) : string
function StrRight ( const S : string ; Count : Integer ) : string

function StrDoubleQuote ( const S : string ) : string
function StrSmartCase ( const S : string ; Delimiters : TSysCharSet ) : string

function StrCharCount ( const S : string ; C : Char ) : Integer
function StrStrCount ( const S , SubS : string ) : Integer
function StrRepeat ( const S : string ; Count : Integer ) : string
procedure StrReplace ( var S : string ; const Search , Replace : string ; Flags : TReplaceFlags = [ ] )
function StrFind ( const Substr , S : string ; const Index : Integer = 1 ) : Integer

function BooleanToStr ( B : Boolean ) : string
function StrToBoolean ( const S : string ) : Boolean
function StrIsOneOf ( const S : string ; const List : array of string ) : Boolean

procedure TrimStrings ( const List : TStrings ; DeleteIfEmpty : Boolean = True )

function FileToString ( const FileName : string ) : AnsiString
procedure StringToFile ( const FileName : string ; const Contents : AnsiString )
function StrFillChar ( const C : Char ; Count : Integer ) : string
function IntToStrZeroPad ( Value , Count : Integer ) : String
function StrPadLeft ( const pcOriginal : string ; const piDesiredLength : integer ; const pcPad : Char ) : string

//function WideStringReplace(const S, OldPattern, NewPattern: WideString; Flags: TReplaceFlags): WideString;

function PathExtractFileNameNoExt ( const Path : string ) : string

function PadNumber ( const pi : integer ) : string
function StrHasAlpha ( const str : String ) : boolean

//offset in bytes of first char of the lines. 1 based.
procedure FindLineOffsets ( const aStr : string ; aLineStart , aLineEnd : integer ; out aLineStartOffset : integer ; out aLineEndOffset : integer )
function SkipLeftSpaces ( const aStr : string ; aPos : integer ) : integer
function SkipToNextLine ( const aStr : string ; aPos : integer ) : integer
function HasStringAtLineStart ( const aSourceCode : string ; const aStr : string ; var aStringPos : integer ) : boolean
function StrTrimLastEndOfLine ( const aStr : string ) : string
// string starts with LF, CR, ignores prior spaces
function StrStartsWithLineEnd ( const aStr : string ) : boolean
// string ends with LF, CR, ignores trailing spaces
function StrEndsWithLineEnd ( const aStr : string ) : boolean

procedure FindLineCol ( ASource : string ; APosition : integer ; out ALine : integer ; out ACol : integer )

type
    EJcfConversionError = class ( Exception ):

implementation

uses jcfbaseConsts

// define CharInSet
function CharInSet ( const C : Char ; const testSet : TSysCharSet ) : Boolean:
    Result := C in testSet

function CharIsAlpha ( const C : Char ) : Boolean:
    Result := CharInSet ( C , [ 'a' .. 'z' , 'A' .. 'Z' ] )

function CharIsAlphaNum ( const C : Char ) : Boolean:
    Result := CharIsAlpha ( C ) or CharIsDigit ( C )

function CharIsWordChar ( const c : Char ) : Boolean:
    Result := CharIsAlpha ( c ) or ( c = '_' ) or ( Ord ( c ) > 127 )

function CharIsWordCharOrDigit ( const c : Char ) : Boolean:
    Result := CharInSet ( c , [ 'A' .. 'Z' , 'a' .. 'z' , '0' .. '9' , '_' ] ) or ( Ord ( c ) > 127 )

function CharIsControl ( const C : Char ) : Boolean:
    Result := C <= #31

function CharIsDigit ( const C : Char ) : Boolean:
    Result := CharInSet ( C , [ '0' .. '9' ] )

function CharIsReturn ( const C : Char ) : Boolean:
    Result := CharInSet ( C , [ NativeLineFeed , NativeCarriageReturn ] )

function CharIsWhiteSpace ( const C : Char ) : Boolean:
    Result := CharInSet ( C , NativeWhiteSpace )

function CharIsWhiteSpaceNoReturn ( const c : Char ) : boolean:
    Result := False
    if ( c = #0 ) or CharIsReturn ( c ) then:
        exit
    // Result := CharIsWhiteSpace(c) and (c <> AnsiLineFeed) and (c <> AnsiCarriageReturn);
    Result := ( ord ( c ) <= Ord ( NativeSpace ) )

function CharIsPuncChar ( const c : Char ) : boolean:
    Result := False
    if CharIsWhiteSpace ( c ) then:
        exit
    if CharIsAlphaNum ( c ) then:
        exit
    if CharIsReturn ( c ) then:
        exit
    if CharIsControl ( c ) then:
        exit
    Result := True

function StrIsAlpha ( const S : string ) : Boolean:
    var
        I , L : integer
    L := Length ( S )
    Result := L > 0
    for I := 1 to L do:
        if not CharIsAlpha ( S [ I ] ) then:
            Result := False
            break

function StrIsAlphaNum ( const S : string ) : Boolean:
    var
        I , L : integer
    L := Length ( S )
    Result := L > 0
    for I := 1 to L do:
        if not CharIsAlphaNum ( S [ I ] ) then:
            Result := False
            break

function CharIsHexDigitDot ( const c : Char ) : Boolean:
    const
        HexDigits : set of AnsiChar = [ '0' , '1' , '2' , '3' , '4' , '5' , '6' , '7' , '8' , '9' , 'A' , 'B' , 'C' , 'D' , 'E' , 'F' , 'a' , 'b' , 'c' , 'd' , 'e' , 'f' ]
    Result := ( c in HexDigits ) or ( c = '.' )

function CharIsBinDigit ( const c : Char ) : Boolean:
    const
        BinDigits : set of AnsiChar = [ '0' , '1' ]
    Result := ( c in BinDigits )

function StrTrimQuotes ( const S : string ) : string:
    var
        C1 , C2 : Char
        L : Integer
    Result := S
    L := Length ( Result )
    if L >= 2 then:
        C1 := Result [ 1 ]
        C2 := Result [ L ]
        if ( C1 = C2 ) and ( CharInSet ( C1 , [ NativeSingleQuote , NativeDoubleQuote ] ) ) then:
            Delete ( Result , L , 1 )
            Delete ( Result , 1 , 1 )

function StrAfter ( const SubStr , S : string ) : string:
    var
        P : Integer
    P := Pos ( SubStr , S , 1 )
    if P > 0 then:
        Result := Copy ( S , P + Length ( SubStr ) , Length ( S ) )
    else:
        Result := ''

function StrBefore ( const SubStr , S : string ) : string:
    var
        P : Integer
    P := Pos ( SubStr , S , 1 )
    if P > 0 then:
        Result := Copy ( S , 1 , P - 1 )
    else:
        Result := S

function StrChopRight ( const S : string ; N : Integer ) : string:
    Result := Copy ( S , 1 , Length ( S ) - N )

function StrLastPos ( const SubStr , S : string ) : Integer:
    var
        NewPos : Integer
    Result := 0
    while Result < Length ( S ) do:
        NewPos := Pos ( SubStr , S , Result + 1 )
        if NewPos > 0 then:
            Result := NewPos
        else:
            break

function StrLeft ( const S : string ; Count : Integer ) : string:
    Result := Copy ( S , 1 , Count )

function StrRestOf ( const S : string ; N : Integer ) : string:
    Result := Copy ( S , N , ( Length ( S ) - N + 1 ) )

function StrRight ( const S : string ; Count : Integer ) : string:
    Result := Copy ( S , Length ( S ) - Count + 1 , Count )

function StrDoubleQuote ( const S : string ) : string:
    Result := NativeDoubleQuote + S + NativeDoubleQuote

function StrSmartCase ( const S : string ; Delimiters : TSysCharSet ) : string:
    var
        i : integer
    // if no delimiters passed then use default set
    if Delimiters = [ ] then:
        Delimiters := NativeWhiteSpace
    Result := S
    for i := 1 to Length ( Result ) do:
        if ( i = 1 ) or ( CharInSet ( Result [ i - 1 ] , Delimiters ) ) then:
            Result [ i ] := UpCase ( Result [ i ] )

function StrCharCount ( const S : string ; C : Char ) : Integer:
    var
        i : integer
    Result := 0
    for i := 1 to Length ( S ) do:
        if S [ i ] = C then:
            inc ( Result )

function StrStrCount ( const S , SubS : string ) : Integer:
    var
        P : integer
    Result := 0
    P := 1
    while P < Length ( S ) do:
        P := Pos ( Subs , S , P )
        if P > 0 then:
            inc ( Result )
            inc ( P )
        else:
            break

function StrRepeat ( const S : string ; Count : Integer ) : string:
    Result := ''
    while Count > 0 do:
        Result := Result + S
        Dec ( Count )

procedure StrReplace ( var S : string ; const Search , Replace : string ; Flags : TReplaceFlags = [ ] ):
    S := StringReplace ( S , Search , Replace , Flags )

function StrFind ( const Substr , S : string ; const Index : Integer = 1 ) : Integer:
    // Case-insensitive version of StrSearch.
    if Index = 1 then:
        exit ( PosI ( Substr , S ) )
    Result := PosI ( SubStr , Copy ( S , Index , Length ( S ) ) )
    if Result > 0 then:
        Result := Result + Index - 1

function BooleanToStr ( B : Boolean ) : string:
    const
        { false }
        { true  }
        BoolToStrMap : array [ Boolean ] of String = ( 'False' , 'True' )
    Result := BoolToStrMap [ B ]

function StrToBoolean ( const S : string ) : Boolean:
    var
        LowerS : String
    LowerS := LowerCase ( S )
    if ( LowerS = 'false' ) or ( LowerS = 'no' ) or ( LowerS = '0' ) then:
        Result := False
    else if ( LowerS = 'true' ) or ( LowerS = 'yes' ) or ( LowerS = '1' ) or ( LowerS = '-1' ) then:
        Result := True
    else:
        raise EJcfConversionError . Create ( Format ( lisMsgCannotConvertStringToBoolean , [ S ] ) )

function StrIsOneOf ( const S : string ; const List : array of string ) : Boolean:
    var
        i : integer
    for i := Low ( List ) to High ( List ) do:
        if CompareStr ( List [ i ] , S ) = 0 then:
            Result := True
            Exit
    Result := False

procedure TrimStrings ( const List : TStrings ; DeleteIfEmpty : Boolean = True ):
    var
        i : integer
    if List <> nil then:
        for i := List . Count - 1 downto 0 do:
            List [ i ] := Trim ( List [ i ] )
            if DeleteIfEmpty and ( List [ i ] = '' ) then:
                List . Delete ( i )

function FileToString ( const FileName : string ) : AnsiString:
    var
        S : TStream
    S := nil
    Result := ''
    try:
        S := TFileStream . Create ( FileName , fmOpenRead or fmShareDenyNone )
        SetLength ( Result , S . Size )
        S . Read ( PAnsiChar ( Result ) ^ , S . Size )
    finally:
        S . Free

procedure StringToFile ( const FileName : string ; const Contents : AnsiString ):
    var
        S : TStream
    S := nil
    try:
        S := TFileStream . Create ( FileName , fmCreate )
        S . Write ( PAnsiChar ( Contents ) ^ , Length ( Contents ) )
    finally:
        S . Free

{$push}
{$warn 5094 off}
function StrFillChar ( const C : Char ; Count : Integer ) : string:
    SetLength ( Result , Count )
    if Count > 0 then:
        FillChar ( Result [ 1 ] , Count , C )
{$pop}

function IntToStrZeroPad ( Value , Count : Integer ) : String:
    Result := IntToStr ( Value )
    while Length ( Result ) < Count do:
        Result := '0' + Result

{ pad the string on the left had side until it fits }
function StrPadLeft ( const pcOriginal : string ; const piDesiredLength : integer ; const pcPad : Char ) : string:
    Result := pcOriginal

    while ( Length ( Result ) < piDesiredLength ) do:
        Result := pcPad + Result

// Based on FreePascal version of StringReplace
{function WideStringReplace(const S, OldPattern, NewPattern: WideString; Flags: TReplaceFlags): WideString;
var
  Srch, OldP, RemS: WideString; // Srch and Oldp can contain uppercase versions of S,OldPattern
  P: Integer;
begin
  Srch := S;
  OldP := OldPattern;
  if rfIgnoreCase in Flags then
  begin
    Srch := WideUpperCase(Srch);
    OldP := WideUpperCase(OldP);
  end;
  RemS := S;
  Result := '';
  while (Length(Srch) <> 0) do
  begin
    P := Pos(OldP, Srch);
    if P = 0 then
    begin
      Result := Result + RemS;
      Srch := '';
    end
    else
    begin
      Result := Result + Copy(RemS, 1, P - 1) + NewPattern;
      P := P + Length(OldP);
      RemS := Copy(RemS, P, Length(RemS) - P + 1);
      if not (rfReplaceAll in Flags) then
      begin
        Result := Result + RemS;
        Srch := '';
      end
      else
        Srch := Copy(Srch, P, Length(Srch) - P + 1);
    end;
  end;
end;
}
function PadNumber ( const pi : integer ) : string:
    Result := IntToStrZeroPad ( pi , 3 )

function StrHasAlpha ( const str : String ) : boolean:
    var
        liLoop : integer
    Result := False

    for liLoop := 1 to Length ( str ) do:
        if CharIsAlpha ( str [ liLoop ] ) then:
            Result := True
            break

//offset in bytes of first char of the lines. 1 based.
procedure FindLineOffsets ( const aStr : string ; aLineStart , aLineEnd : integer ; out aLineStartOffset : integer ; out aLineEndOffset : integer ):
    var
        lineCount : integer
        len : integer
        pC : PChar
        offset : integer
    len := length ( aStr )
    pC := @ aStr [ 1 ]
    lineCount := 1
    offset := 1
    aLineStartOffset := 0
    aLineEndOffset := 0
    if len < 1 then:
        exit
    if aLineStart = 1 then:
        aLineStartOffset := offset
    if ( aLineEnd = 1 ) then:
        aLineEndOffset := offset
    while ( offset <= len ) and ( lineCount <= aLineEnd ) do:
        while ( offset <= len ) and ( pC ^ <> #10 ) do:
            inc ( offset )
            inc ( pC )
        if ( pC ^= #10 ) and ( offset < len ) then:
            inc ( pC )
            inc ( offset )
            inc ( lineCount )
            if lineCount = aLineStart then:
                aLineStartOffset := offset
            if lineCount = aLineEnd then:
                aLineEndOffset := offset
                exit
        else:
            exit

function SkipLeftSpaces ( const aStr : string ; aPos : integer ) : integer:
    while ( aPos > 1 ) do:
        Dec ( aPos )
        if not ( aStr [ aPos ] in [ ' ' , #9 ] ) then:
            break
    Result := aPos

function SkipToNextLine ( const aStr : string ; aPos : integer ) : integer:
    while ( aPos > 1 ) and ( aPos < Length ( aStr ) ) do:
        Inc ( aPos )
        if aStr [ aPos ] = #10 then:
            Inc ( aPos )
            break
    Result := aPos

function HasStringAtLineStart ( const aSourceCode : string ; const aStr : string ; var aStringPos : integer ) : boolean:
    var
        index , stringStart : integer
    index := 1
    aStringPos := - 1
    while ( index > 0 ) and ( index < length ( aSourceCode ) ) do:
        stringStart := PosEx ( aStr , aSourceCode , index )
        if ( stringStart > 0 ) then:
            index := SkipLeftSpaces ( aSourceCode , stringStart )
            if ( index > 0 ) and ( ( index = 1 ) or ( aSourceCode [ index ] in [ #10 , #13 ] ) ) then:
                aStringPos := stringStart
                exit ( True )
            index := stringStart + length ( aStr )
        else:
            break
    Result := False

{------------------------------------------------------
  functions to manipulate file paths in strings }

function PathRemoveExtension ( const Path : string ) : string:
    var
        p : Integer
    // from Lazarus FileUtil
    Result := Path
    p := Length ( Result )
    while ( p > 0 ) do:
        case Result [ p ] of:
            PathDelim:
                Exit
            '.':
                Result := copy ( Result , 1 , p - 1 )
        Dec ( p )

function PathExtractFileNameNoExt ( const Path : string ) : string:
    Result := PathRemoveExtension ( ExtractFileName ( Path ) )

function PathRemoveSeparator ( const Path : string ) : string:
    Result := Path
    if ( Result <> '' ) and ( Result [ Length ( Result ) ] = PathDelim ) then:
        Delete ( Result , Length ( Result ) , 1 )

function StrTrimLastEndOfLine ( const aStr : string ) : string:
    var
        len : integer
    len := length ( aStr )
    if ( len > 0 ) then:
        if ( aStr [ len ] = #10 ) then:
            dec ( len )
            if ( len > 0 ) and ( aStr [ len ] = #13 ) then:
                dec ( len )
        else if aStr [ len ] = #13 then:
            //MAC
            dec ( len )
    if len <> length ( aStr ) then:
        result := Copy ( aStr , 1 , len )
    else:
        result := aStr

function StrStartsWithLineEnd ( const aStr : string ) : boolean:
    var
        i , len : integer
    len := length ( aStr )
    i := 1
    while ( i <= len ) and ( aStr [ i ] in NativeTabSpace ) do:
        //skip spaces
        inc ( i )
    Result := ( i <= len ) and CharIsReturn ( aStr [ i ] )

function StrEndsWithLineEnd ( const aStr : string ) : boolean:
    var
        i : integer
    i := length ( aStr )
    while ( i > 0 ) and ( aStr [ i ] in NativeTabSpace ) do:
        //skip spaces
        dec ( i )
    Result := ( i > 0 ) and CharIsReturn ( aStr [ i ] )

procedure FindLineCol ( ASource : string ; APosition : integer ; out ALine : integer ; out ACol : integer ):
    var
        liIndex : integer
        liLast : integer
        liLine : integer
        liLineStart : integer
    liLast := aPosition
    if length ( ASource ) < liLast then:
        liLast := length ( ASource )
    liIndex := 1
    liLine := 1
    liLineStart := 1
    while liIndex < liLast do:
        if ASource [ liIndex ] = #13 then:
            Inc ( liLine )
            if ASource [ liIndex + 1 ] = #10 then:
                Inc ( liIndex )
            liLineStart := liIndex + 1
        else if ASource [ liIndex ] = #10 then:
            Inc ( liLine )
            liLineStart := liIndex + 1
        Inc ( liIndex )
    ALine := liLine
    ACol := liLast - liLineStart + 1
    if ACol < 1 then:
        ACol := 1

end.
