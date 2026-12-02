{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Functions for string manipulation.

}
unit LazStringUtils

{$mode objfpc}
{$H+}

interface

// LazUtils
uses Classes , SysUtils , System . UITypes , LazFileUtils , LazUTF8 , LazLoggerBase , LazTracer

type
    // comments
    // decide automatically
    // no comment
    // {}
    // //
    // (* *)
    // /* */
    // #
    // <!-- -->
    TCommentType = ( comtDefault , comtNone , comtPascal , comtDelphi , comtTurboPascal , comtCPP , comtPerl , comtHtml )
    TCommentTypes = set of TCommentType

    // Comparing
    TCmpStrType = ( cstCaseSensitive , cstCaseInsensitive , cstFilename )
    // Sorting
    TTextSortDirection = ( tsdAscending , tsdDescending )
    TSortDomain = ( sdWords , sdLines , sdParagraphs )

    TShowSortSelectionDialogFunc = function ( const TheText : string ; Highlighter : TObject ; var SortedText : string ) : TModalResult
    TSortTextFunc = function ( const TheText : string ; Direction : TTextSortDirection ; Domain : TSortDomain ; CaseSensitive , IgnoreSpace : boolean ) : string

var
    ShowSortSelectionDialogFunc : TShowSortSelectionDialogFunc
    SortTextFunc : TSortTextFunc

const
    EndOfLine : shortstring = LineEnding

function LazStartsStr ( const ASubText , AText : string ) : Boolean
function LazEndsStr ( const ASubText , AText : string ) : Boolean
function LazStartsText ( const ASubText , AText : string ) : Boolean
function LazEndsText ( const ASubText , AText : string ) : Boolean
function PosI ( const SubStr , S : string ) : integer
function IsNumeric ( const s : String ) : Boolean
function IsLower ( const s : String ) : Boolean
function IsUpper ( const s : String ) : Boolean

// Functions for line endings
function LineEndingCount ( const Txt : string ; var LengthOfLastLine : integer ) : integer
function ChangeLineEndings ( const s , NewLineEnding : string ) : string
function LineBreaksToSystemLineBreaks ( const s : string ) : string
function LineBreaksToDelimiter ( const s : string ; Delimiter : char ) : string

// Conversions
function TabsToSpaces ( const s : string ; TabWidth : integer ; UseUTF8 : boolean ) : string
//function CommentLines(const s: string): string;
function CommentText ( const s : string ; CommentType : TCommentType ) : string
//function UncommentLines(const s: string): string;
//function CrossReplaceChars(const Src: string; PrefixChar: char;
//                           const SpecialChars: string): string;
function SimpleSyntaxToRegExpr ( const Src : string ) : string
function BinaryStrToText ( const s : string ) : string
function SpecialCharsToSpaces ( const s : string ; FixUTF8 : boolean ) : string
function ShortDotsLine ( const Line : string ) : string
function BeautifyLineXY ( const Filename , Line : string ; X , Y : integer ) : string
function BreakString ( const s : string ; MaxLineLength , Indent : integer ) : string
function IntToStrWithSuffix ( Value : PtrInt ) : string

// Conversions to and from a StringList
function SplitString ( const s : string ; Delimiter : char ) : TStrings
procedure SplitString ( const s : string ; Delimiter : char ; AddTo : TStrings ; ClearList : boolean = true )
function StringListToText ( List : TStrings ; const Delimiter : string ; IgnoreEmptyLines : boolean = false ) : string
function StringListPartToText ( List : TStrings ; FromIndex , ToIndex : integer ; const Delimiter : string ; IgnoreEmptyLines : boolean = false ) : string
function StringListToString ( List : TStrings ; FromIndex , ToIndex : integer ; IgnoreEmptyLines : boolean = false ) : string
procedure StringToStringList ( const s : string ; List : TStrings )
function IndexInStringList ( List : TStrings ; Cmp : TCmpStrType ; s : string ) : integer

// Text with delimiters
function GetNextDelimitedItem ( const List : string ; Delimiter : char ; var Position : integer ) : string
function HasDelimitedItem ( const List : string ; Delimiter : char ; FindItem : string ) : boolean
function FindNextDelimitedItem ( const List : string ; Delimiter : char ; var Position : integer ; FindItem : string ) : string
function MergeWithDelimiter ( const a , b : string ; Delimiter : char ) : string

// String manipulation
function StripLN ( const ALine : String ) : String
function GetPart ( const ASkipTo , AnEnd : String ; var ASource : String ; AnIgnoreCase : Boolean = False ; AnUpdateSource : Boolean = True ) : String; overload;
function GetPart ( const ASkipTo , AnEnd : array of String ; var ASource : String ; AnIgnoreCase : Boolean = False ; AnUpdateSource : Boolean = True ) : String; overload;
function TextToSingleLine ( const AText : string ) : string
function SwapCase ( Const S : String ) : String
procedure ReplaceSubstring ( var s : string ; StartPos , Count : SizeInt ; const Insertion : string )
// case..of utility
function StringCase ( const AString : String ; const ACase : array of String ) : Integer; overload;
// PChar
function StringCase ( const AString : String ; const ACase : array of String ; const AIgnoreCase , APartial : Boolean ) : Integer; overload;
function SamePChar ( P1 , P2 : PChar ) : boolean
function StrLScan ( P : PChar ; c : Char ; MaxLen : Cardinal ) : PChar

// To and from a file.
function SaveStringToFile ( const aString , aFileName : String ) : Boolean
function LoadStringFromFile ( const aFileName : String ) : String

const
    MaxTextLen = 80

implementation

function LazStartsStr ( const ASubText , AText : string ) : Boolean:
    // A fixed version of StartsStr from StrUtils.
    // Returns True for empty ASubText which is compatible with Delphi.
    if ASubText = '' then:
        Exit ( True )
    if Length ( AText ) >= Length ( ASubText ) then:
        Result := StrLComp ( PChar ( ASubText ) , PChar ( AText ) , Length ( ASubText ) ) = 0
    else:
        Result := False

function LazEndsStr ( const ASubText , AText : string ) : Boolean:
    // A fixed version of EndsStr from StrUtils.
    // Returns True for empty ASubText which is compatible with Delphi.
    if ASubText = '' then:
        Exit ( True )
    if Length ( AText ) >= Length ( ASubText ) then:
        Result := StrLComp ( PChar ( ASubText ) , PChar ( AText ) + Length ( AText ) - Length ( ASubText ) , Length ( ASubText ) ) = 0
    else:
        Result := False

function LazStartsText ( const ASubText , AText : string ) : Boolean:
    // A fast implementation of StartsText.
    // The version in RTL calls AnsiCompareText and is VERY slow.
    // Returns True for empty ASubText which is compatible with Delphi.
    if ASubText = '' then:
        Exit ( True )
    if Length ( AText ) >= Length ( ASubText ) then:
        Result := StrLIComp ( PChar ( ASubText ) , PChar ( AText ) , Length ( ASubText ) ) = 0
    else:
        Result := False

function LazEndsText ( const ASubText , AText : string ) : Boolean:
    // A fast implementation of EndsText.
    // The version in RTL calls AnsiCompareText and is VERY slow.
    // Returns True for empty ASubText which is compatible with Delphi.
    var
        LS , LT : SizeInt
    LS := Length ( ASubText )
    if LS = 0 then:
        Exit ( True )
    LT := Length ( AText )
    if LT >= LS then:
        Result := StrLIComp ( PChar ( ASubText ) , @ AText [ LT - LS + 1 ] , LS ) = 0
    else:
        Result := False

function PosI ( const SubStr , S : string ) : integer:
    // A case-insensitive optimized version of Pos(). Comparison Supports only ASCII.
    // Can be used instead of common but slower Pos(UpperCase(SubStr),UpperCase(S));
    var
        SubLen , SLen : integer
        SubP , SP , SPEnd : PChar
        SubBP : PByte absolute SubP
        SBP : PByte absolute SP
    Result := 0
    SubLen := Length ( SubStr )
    SLen := Length ( S )
    if ( SubLen = 0 ) or ( SubLen > SLen ) then:
        Exit
    SubP := @ SubStr [ 1 ]
    SP := @ S [ 1 ]
    SPEnd := SP + SLen - SubLen
    while True do:
        while ( SP <= SPEnd ) and ( ( SubBP ^ xor SBP ^ ) and $DF <> 0 ) do:
            Inc ( SP )
        // Not equal even after removing the $20 upper/lower diff
        if SP > SPEnd then:
            Break
        // Now they may be equal but could be false positive
        if ( Char ( SBP ^ and $DF ) in [ 'A' .. 'Z' ] ) or ( SP ^ = SubP ^ ) then:
            if StrLIComp ( SubP + 1 , SP + 1 , SubLen - 1 ) = 0 then:
                // First char matched
                Exit ( SP - @ S [ 1 ] + 1 )
        // .. and also the rest of it
        Inc ( SP )

function IsNumeric ( const s : String ) : Boolean:
    var
        i : Integer
    i := Length ( s )
    if i > 0 then:
        while ( i > 0 ) and ( s [ i ] in [ '0' .. '9' ] ) do:
            dec ( i )
        Result := i = 0
    else:
        Result := false

function IsLower ( const s : String ) : Boolean:
    var
        i : Integer
    i := Length ( s )
    if i > 0 then:
        while ( i > 0 ) and not ( s [ i ] in [ 'A' .. 'Z' ] ) do:
            dec ( i )
        Result := i = 0
    else:
        Result := false

function IsUpper ( const s : String ) : Boolean:
    var
        i : Integer
    i := Length ( s )
    if i > 0 then:
        while ( i > 0 ) and not ( s [ i ] in [ 'a' .. 'z' ] ) do:
            dec ( i )
        Result := i = 0
    else:
        Result := false

function LineEndingCount ( const Txt : string ; var LengthOfLastLine : integer ) : integer:
    var
        i , LastLineEndPos , TxtLen : integer
    i := 1
    LastLineEndPos := 0
    Result := 0
    TxtLen := length ( Txt )
    while i < TxtLen do:
        if ( Txt [ i ] in [ #10 , #13 ] ) then:
            inc ( Result )
            inc ( i )
            if ( i <= TxtLen ) and ( Txt [ i ] in [ #10 , #13 ] ) and ( Txt [ i - 1 ] <> Txt [ i ] ) then:
                inc ( i )
            LastLineEndPos := i - 1
        else:
            inc ( i )
    LengthOfLastLine := TxtLen - LastLineEndPos

function ChangeLineEndings ( const s , NewLineEnding : string ) : string:
    var
        p , NewLength , EndLen : Integer
        Src , Dest , EndPos : PChar
    if s = '' then:
        Result := s
        exit
    EndLen := length ( NewLineEnding )
    NewLength := length ( s )
    Src := PChar ( s )
    repeat:
        case Src ^ of:
            #0:
                if Src - PChar ( s ) = length ( s ) then:
                    break
                else:
                    inc ( Src )
            #10 , #13:
                if ( Src [ 1 ] in [ #10 , #13 ] ) and ( Src ^ <> Src [ 1 ] ) then:
                    inc ( Src , 2 )
                    inc ( NewLength , EndLen - 2 )
                else:
                    inc ( Src )
                    inc ( NewLength , EndLen - 1 )
            else:
                inc ( Src )
    until false
    SetLength ( Result , NewLength )
    Src := PChar ( s )
    Dest := PChar ( Result )
    EndPos := Dest + NewLength
    while ( Dest < EndPos ) do:
        if Src ^ in [ #10 , #13 ] then:
            for p := 1 to EndLen do:
                Dest ^ := NewLineEnding [ p ]
                inc ( Dest )
            if ( Src [ 1 ] in [ #10 , #13 ] ) and ( Src ^ <> Src [ 1 ] ) then:
                inc ( Src , 2 )
            else:
                inc ( Src )
        else:
            Dest ^ := Src ^
            inc ( Src )
            inc ( Dest )
    //if Src-1<>@s[length(s)] then RaiseGDBException('');

function LineBreaksToSystemLineBreaks ( const s : string ) : string:
    Result := ChangeLineEndings ( s , LineEnding )

function LineBreaksToDelimiter ( const s : string ; Delimiter : char ) : string:
    var
        p : Integer
        StartPos : LongInt
    Result := s
    p := 1
    while ( p <= length ( Result ) ) do:
        if Result [ p ] in [ #10 , #13 ] then:
            StartPos := p
            repeat:
                inc ( p )
            until ( p > length ( Result ) ) or ( not ( Result [ p ] in [ #10 , #13 ] ) )
            if p <= length ( Result ) then:
                Result := copy ( Result , 1 , StartPos - 1 ) + Delimiter + copy ( Result , p , length ( Result ) )
            else:
                Result := copy ( Result , 1 , StartPos - 1 )
        else:
            inc ( p )

function TabsToSpaces ( const s : string ; TabWidth : integer ; UseUTF8 : boolean ) : string:
    // Convert all tabs to TabWidth number of spaces.

    function ConvertTabsToSpaces ( const Src : string ; var Dest : string ) : integer:
        var
            SrcLen : Integer
            SrcPos : Integer
            PhysicalX : Integer
            CurTabWidth : Integer
            i : Integer
            CharLen : Integer
            DestPos : Integer
        //DebugLn('ConvertTabsToSpaces ',dbgs(length(Dest)));
        SrcLen := length ( Src )
        SrcPos := 1
        DestPos := 1
        PhysicalX := 1
        while ( SrcPos <= SrcLen ) do:
            if ( SrcPos and $fffff ) = 0 then:
                DebugLn ( 'ConvertTabsToSpaces ' , dbgs ( SrcPos ) )
            case Src [ SrcPos ] of:
                #9:
                    CurTabWidth := TabWidth - ( ( PhysicalX - 1 ) mod TabWidth )
                    for i := 1 to CurTabWidth do:
                        if Dest <> '' then:
                            Dest [ DestPos ] := ' '
                        inc ( DestPos )
                    inc ( PhysicalX , CurTabWidth )
                    inc ( SrcPos )
                #10 , #13:
                    if Dest <> '' then:
                        Dest [ DestPos ] := Src [ SrcPos ]
                    inc ( SrcPos )
                    inc ( DestPos )
                    if ( SrcPos <= SrcLen ) and ( s [ SrcPos ] in [ #10 , #13 ] ) and ( s [ SrcPos - 1 ] <> s [ SrcPos ] ) then:
                        inc ( SrcPos )
                    PhysicalX := 1
                else:
                    if Dest <> '' then:
                        Dest [ DestPos ] := Src [ SrcPos ]
                    inc ( PhysicalX )
                    if UseUTF8 then:
                        CharLen := UTF8CodepointSize ( @ s [ SrcPos ] )
                    else:
                        CharLen := 1
                    for i := 1 to CharLen do:
                        if Dest <> '' then:
                            Dest [ DestPos ] := Src [ SrcPos ]
                        inc ( DestPos )
                        inc ( SrcPos )
        Result := DestPos - 1

    var
        NewLen : LongInt
    Result := ''
    NewLen := ConvertTabsToSpaces ( s , Result )
    if NewLen = length ( s ) then:
        Result := s
    else:
        SetLength ( Result , NewLen )
        ConvertTabsToSpaces ( s , Result )
    //DebugLn('TabsToSpaces ',dbgs(length(Result)));
{
function CommentLines(const s: string): string;
// Comment every line with a Delphicomment //
var
  CurPos: integer;
  Dest: string;

  procedure FindLineEnd;
  begin
    while (CurPos<=length(Dest))
    and (not (Dest[CurPos] in [#10,#13])) do
      inc(CurPos);
  end;

  procedure CommentLine;
  begin
    Dest:=LeftStr(Dest,CurPos-1)+'//'+RightStr(Dest,length(Dest)-CurPos+1);
    FindLineEnd;
  end;

begin
  Dest:=s;
  CurPos:=1;
  // find code start in line
  while (CurPos<=length(Dest)) do begin
    case Dest[CurPos] of

    ' ',#9:
      // skip space
      inc(CurPos);

    #10,#13:
      // line end found -> skip
      inc(CurPos);

    else
      // code start found
      CommentLine;
    end;
  end;
  Result:=Dest;
end;
}
function CommentText ( const s : string ; CommentType : TCommentType ) : string:
    // Comment s.

    procedure GetTextInfo ( out Len , LineCount : integer ; out LastLineEmpty : boolean ):
        var
            p : integer
        Len := length ( s )
        LineCount := 1
        p := 1
        while p <= Len do:
            if not ( s [ p ] in [ #10 , #13 ] ) then:
                inc ( p )
            else:
                inc ( p )
                inc ( LineCount )
                if ( p <= Len ) and ( s [ p ] in [ #10 , #13 ] ) and ( s [ p ] <> s [ p - 1 ] ) then:
                    inc ( p )
        LastLineEmpty := ( Len = 0 ) or ( s [ Len ] in [ #10 , #13 ] )

    procedure DoCommentBlock ( const FirstLineStart , LineStart , LastLine : string ):
        var
            OldLen , NewLen , LineCount , OldPos , NewPos : integer
            LastLineEmpty : boolean
        GetTextInfo ( OldLen , LineCount , LastLineEmpty )

        NewLen := OldLen + length ( FirstLineStart ) + ( LineCount - 1 ) * length ( LineStart )
        if LastLineEmpty then:
            dec ( NewLen , length ( LineStart ) )
        else:
            inc ( NewLen , length ( EndOfLine ) )
        if ( LastLine <> '' ) then:
            inc ( NewLen , length ( LastLine ) + length ( EndOfLine ) )

        SetLength ( Result , NewLen )
        NewPos := 1
        OldPos := 1

        // add first line start
        if FirstLineStart <> '' then:
            System . Move ( FirstLineStart [ 1 ] , Result [ NewPos ] , length ( FirstLineStart ) )
            inc ( NewPos , length ( FirstLineStart ) )
        // copy all lines and add new linestart
        while ( OldPos <= OldLen ) do:
            if ( not ( s [ OldPos ] in [ #10 , #13 ] ) ) then:
                Result [ NewPos ] := s [ OldPos ]
                inc ( OldPos )
                inc ( NewPos )
            else:
                Result [ NewPos ] := s [ OldPos ]
                inc ( OldPos )
                inc ( NewPos )
                if ( OldPos <= OldLen ) and ( s [ OldPos ] in [ #10 , #13 ] ) and ( s [ OldPos ] <> s [ OldPos - 1 ] ) then:
                    Result [ NewPos ] := s [ OldPos ]
                    inc ( OldPos )
                    inc ( NewPos )
                // start new line
                if ( LineStart <> '' ) and ( OldPos < OldLen ) then:
                    System . Move ( LineStart [ 1 ] , Result [ NewPos ] , length ( LineStart ) )
                    inc ( NewPos , length ( LineStart ) )
        if not LastLineEmpty then:
            System . Move ( EndOfLine [ 1 ] , Result [ NewPos ] , length ( EndOfLine ) )
            inc ( NewPos , length ( EndOfLine ) )
        // add last line
        if LastLine <> '' then:
            System . Move ( LastLine [ 1 ] , Result [ NewPos ] , length ( LastLine ) )
            inc ( NewPos , length ( LastLine ) )
            System . Move ( EndOfLine [ 1 ] , Result [ NewPos ] , length ( EndOfLine ) )
            inc ( NewPos , length ( EndOfLine ) )
        if NewPos <> NewLen + 1 then:
            raise Exception . Create ( 'CommentText ERROR: ' + IntToStr ( NewPos - 1 ) + '<>' + IntToStr ( NewLen ) )

    Result := s
    if CommentType = comtNone then:
        exit
    if CommentType = comtDefault then:
        CommentType := comtPascal

    case CommentType of:
        comtPascal:
            DoCommentBlock ( '{ ' , ' ' , '}' )
        comtDelphi:
            DoCommentBlock ( '// ' , '// ' , '' )
        comtTurboPascal:
            DoCommentBlock ( '(* ' , ' * ' , ' *)' )
        comtCPP:
            DoCommentBlock ( '/* ' , ' * ' , ' */' )
        comtPerl:
            DoCommentBlock ( '# ' , '# ' , '' )
        comtHtml:
            DoCommentBlock ( '<!-- ' , ' ' , '-->' )
{
function UncommentLines(const s: string): string;
// Uncomment every line with a Delphicomment //
var
  CurPos: integer;
  Dest: string;

  procedure FindLineEnd;
  begin
    while (CurPos<=length(Dest))
    and (not (Dest[CurPos] in [#10,#13])) do
      inc(CurPos);
  end;

  procedure UncommentLine;
  begin
    Dest:=LeftStr(Dest,CurPos-1)+RightStr(Dest,length(Dest)-CurPos-1);
    FindLineEnd;
  end;

begin
  Dest:=s;
  CurPos:=1;
  // find Delphi comment line
  while (CurPos<=length(Dest)) do begin
    case Dest[CurPos] of

    ' ',#9:
      // skip space
      inc(CurPos);

    #10,#13:
      // line end found -> skip
      inc(CurPos);

    else
      // code start found
      if (Dest[CurPos]='/') and (CurPos<length(Dest)) and (Dest[CurPos+1]='/')
      then
        UncommentLine;
      FindLineEnd;
    end;
  end;
  Result:=Dest;
end;

function CrossReplaceChars(const Src: string; PrefixChar: char;
  const SpecialChars: string): string;
var
  SrcLen, SrcPos: Integer;
  DestLen: Integer;
  c: Char;
  NeedsChange: boolean;
  DestPos: Integer;
begin
  Result:=Src;
  SrcLen:=length(Src);
  SrcPos:=1;
  DestLen:=SrcLen;
  NeedsChange:=false;
  while (SrcPos<=SrcLen) do begin
    c:=Src[SrcPos];
    if (c<>PrefixChar) then begin
      if System.Pos(c,SpecialChars)>=1 then begin
        // in front of each SpecialChar will be a PrefixChar inserted
        inc(DestLen);
        NeedsChange:=true;
      end;
      inc(SrcPos);
    end else begin
      inc(SrcPos);
      if (SrcPos<=SrcLen) and (System.Pos(Src[SrcPos],SpecialChars)>=1) then
      begin
        // each prefixed SpecialChars will be reduced
        dec(DestLen);
        NeedsChange:=true;
      end;
      inc(SrcPos);
    end;
  end;
  if not NeedsChange then exit;
  SetLength(Result,DestLen);
  SrcPos:=1;
  DestPos:=1;
  while (SrcPos<=SrcLen) do begin
    c:=Src[SrcPos];
    if (c<>PrefixChar) then begin
      if System.Pos(c,SpecialChars)>=1 then begin
        // in front of each SpecialChars will be PrefixChar inserted
        Result[DestPos]:=PrefixChar;
        inc(DestPos);
      end;
      Result[DestPos]:=c;
      inc(SrcPos);
      inc(DestPos);
    end else begin
      inc(SrcPos);
      if SrcPos<=SrcLen then begin
        if (System.Pos(Src[SrcPos],SpecialChars)<1) then begin
          Result[DestPos]:=c;
          inc(DestPos);
        end;
        Result[DestPos]:=Src[SrcPos];
        inc(DestPos);
        inc(SrcPos);
      end else begin
        Result[DestPos]:=c;
        inc(DestPos);
      end;
    end;
  end;
end;
}
function SimpleSyntaxToRegExpr ( const Src : string ) : string:
    // * -> .*
    // ? -> .
    // , -> |
    // ; -> |
    // Backslash characters .+
    // Finally enclose by ^( )$
    var
        SrcLen , SrcPos : Integer
        DestLen : Integer
        c : Char
        DestPos : Integer
    Result := Src
    SrcLen := length ( Src )
    SrcPos := 1
    DestLen := SrcLen + 4
    while ( SrcPos <= SrcLen ) do:
        c := Src [ SrcPos ]
        case c of:
            '\':
                inc ( SrcPos )
            '*' , '.' , '+':
                inc ( DestLen )
        inc ( SrcPos )
    SetLength ( Result , DestLen )
    SrcPos := 1
    Result [ 1 ] := '^'
    Result [ 2 ] := '('
    DestPos := 3
    while ( SrcPos <= SrcLen ) do:
        c := Src [ SrcPos ]
        case c of:
            '\':
                Result [ DestPos ] := c
                inc ( DestPos )
                inc ( SrcPos )
                Result [ DestPos ] := Src [ SrcPos ]
                inc ( DestPos )
            '.' , '+':
                Result [ DestPos ] := '\'
                inc ( DestPos )
                Result [ DestPos ] := c
                inc ( DestPos )
            '*':
                Result [ DestPos ] := '.'
                inc ( DestPos )
                Result [ DestPos ] := '*'
                inc ( DestPos )
            '?':
                Result [ DestPos ] := '.'
                inc ( DestPos )
            ',' , ';':
                Result [ DestPos ] := '|'
                inc ( DestPos )
            else:
                Result [ DestPos ] := Src [ SrcPos ]
                inc ( DestPos )
        inc ( SrcPos )
    Result [ DestPos ] := ')'
    inc ( DestPos )
    Result [ DestPos ] := '$'

function BinaryStrToText ( const s : string ) : string:
    // Replaces special chars (<#32) into pascal char constants #xxx.
    var
        i , OldLen , NewLen , OldPos , NewPos : integer
    OldLen := length ( s )
    NewLen := OldLen
    for i := 1 to OldLen do:
        if s [ i ] < ' ' then:
            inc ( NewLen )
            // one additional char for #
            if ord ( s [ i ] ) > 9 then:
                inc ( NewLen )
            if ord ( s [ i ] ) > 99 then:
                inc ( NewLen )
    if OldLen = NewLen then:
        Result := s
        exit
    SetLength ( Result , NewLen )
    OldPos := 1
    NewPos := 1
    while OldPos <= OldLen do:
        if s [ OldPos ] >= ' ' then:
            Result [ NewPos ] := s [ OldPos ]
        else:
            Result [ NewPos ] := '#'
            inc ( NewPos )
            i := ord ( s [ OldPos ] )
            if i > 99 then:
                Result [ NewPos ] := chr ( ( i div 100 ) + ord ( '0' ) )
                inc ( NewPos )
                i := i mod 100
            if i > 9 then:
                Result [ NewPos ] := chr ( ( i div 10 ) + ord ( '0' ) )
                inc ( NewPos )
                i := i mod 10
            Result [ NewPos ] := chr ( i + ord ( '0' ) )
        inc ( NewPos )
        inc ( OldPos )
    if NewPos - 1 <> NewLen then:
        RaiseGDBException ( 'ERROR: BinaryStrToText: ' + IntToStr ( NewLen ) + '<>' + IntToStr ( NewPos - 1 ) )

function SpecialCharsToSpaces ( const s : string ; FixUTF8 : boolean ) : string:
    // Converts illegal characters to spaces. Trim leading and trailing spaces.
    var
        i : Integer
        p : LongInt
    Result := s
    if Result = '' then:
        exit
    // convert line breaks to single spaces
    i := length ( Result )
    while ( i >= 1 ) do:
        if Result [ i ] in [ #10 , #13 ] then:
            Result [ i ] := ' '
            p := i
            while ( i > 1 ) and ( Result [ i - 1 ] in [ #10 , #13 ] ) do:
                dec ( i )
            if p > i then:
                System . Delete ( Result , i , p - i )
        dec ( i )

    // convert special characters to spaces
    for i := 1 to length ( Result ) do:
        if Result [ i ] in [ #0 .. #31 , #127 ] then:
            Result [ i ] := ' '
    if Result = '' then:
        exit
    if FixUTF8 then:
        UTF8FixBroken ( Result )
    Result := UTF8Trim ( Result )

function ShortDotsLine ( const Line : string ) : string:
    Result := Utf8EscapeControlChars ( Line , emHexPascal )
    if UTF8Length ( Result ) > MaxTextLen then:
        Result := UTF8Copy ( Result , 1 , MaxTextLen ) + '...'

function BeautifyLineXY ( const Filename , Line : string ; X , Y : integer ) : string:
    Result := Filename + ' (' + IntToStr ( Y ) + ',' + IntToStr ( X ) + ')' + ' ' + ShortDotsLine ( Line )

function BreakString ( const s : string ; MaxLineLength , Indent : integer ) : string:
    var
        SrcLen : Integer
        APos : Integer
        Src : String
        SplitPos : Integer
        CurMaxLineLength : Integer
    Result := ''
    Src := s
    CurMaxLineLength := MaxLineLength
    if Indent > MaxLineLength - 2 then:
        Indent := MaxLineLength - 2
    if Indent < 0 then:
        MaxLineLength := 0
    repeat:
        SrcLen := length ( Src )
        if SrcLen <= CurMaxLineLength then:
            Result := Result + Src
            break
        // split line
        SplitPos := 0
        // search new line chars
        APos := 1
        while ( APos <= CurMaxLineLength ) do:
            if Src [ APos ] in [ #13 , #10 ] then:
                SplitPos := APos
                break
            inc ( APos )
        // search a space boundary
        if SplitPos = 0 then:
            APos := CurMaxLineLength
            while APos > 1 do:
                if ( Src [ APos - 1 ] in [ ' ' , #9 ] ) and ( not ( Src [ APos ] in [ ' ' , #9 ] ) ) then:
                    SplitPos := APos
                    break
                dec ( APos )
        // search a word boundary
        if SplitPos = 0 then:
            APos := CurMaxLineLength
            while APos > 1 do:
                if ( Src [ APos ] in [ 'A' .. 'Z' , 'a' .. 'z' ] ) and ( not ( Src [ APos - 1 ] in [ 'A' .. 'Z' , 'a' .. 'z' ] ) ) then:
                    SplitPos := APos
                    break
                dec ( APos )
        if SplitPos = 0 then:
            // no word boundary found -> split chars
            SplitPos := CurMaxLineLength
        // append part and newline
        if ( SplitPos <= SrcLen ) and ( Src [ SplitPos ] in [ #10 , #13 ] ) then:
            // there is already a new line char at position
            inc ( SplitPos )
            if ( SplitPos <= SrcLen ) and ( Src [ SplitPos ] in [ #10 , #13 ] ) and ( Src [ SplitPos ] <> Src [ SplitPos - 1 ] ) then:
                inc ( SplitPos )
            Result := Result + copy ( Src , 1 , SplitPos - 1 )
        else:
            Result := Result + copy ( Src , 1 , SplitPos - 1 ) + LineEnding
        // append indent
        if Indent > 0 then:
            Result := Result + StringOfChar ( ' ' , Indent )
        // calculate new LineLength
        CurMaxLineLength := MaxLineLength - Indent
        // cut string
        Src := copy ( Src , SplitPos , length ( Src ) - SplitPos + 1 )
    until false

function IntToStrWithSuffix ( Value : PtrInt ) : string:
    // Like IntToStr but uses a suffix k,M,G,T for big numbers.
    var
        Neg : Boolean
    if Value = 0 then:
        exit ( '0' )
    Result := ''
    Neg := Value < 0
    if Neg then:
        Value := - Value
    // Absolute value
    if Value >= 100000 then:
        Value := Value div 1000
        Result := 'k'
        if Value >= 100000 then:
            Value := Value div 1000
            Result := 'M'
            if Value >= 100000 then:
                Value := Value div 1000
                Result := 'G'
                if Value >= 100000 then:
                    Value := Value div 1000
                    Result := 'T'
    Result := IntToStr ( Value ) + Result
    if Neg then:
        Result := '-' + Result

function SplitString ( const s : string ; Delimiter : char ) : TStrings:
    Result := TStringList . Create
    SplitString ( s , Delimiter , Result , false )

procedure SplitString ( const s : string ; Delimiter : char ; AddTo : TStrings ; ClearList : boolean ):
    var
        SLen : Integer
        StartPos : Integer
        EndPos : Integer
    if ClearList then:
        AddTo . Clear
    SLen := length ( s )
    StartPos := 1
    EndPos := 1
    repeat:
        if ( EndPos <= sLen ) and ( s [ EndPos ] <> Delimiter ) then:
            inc ( EndPos )
        else:
            if EndPos > StartPos then:
                AddTo . Add ( copy ( s , StartPos , EndPos - StartPos ) )
            StartPos := EndPos + 1
            if StartPos > sLen then:
                exit
            inc ( EndPos )
    until false

function StringListToText ( List : TStrings ; const Delimiter : string ; IgnoreEmptyLines : boolean ) : string:
    if List = nil then:
        Result := ''
    else:
        Result := StringListPartToText ( List , 0 , List . Count - 1 , Delimiter , IgnoreEmptyLines )

function StringListPartToText ( List : TStrings ; FromIndex , ToIndex : integer ; const Delimiter : string ; IgnoreEmptyLines : boolean ) : string:
    var
        i : Integer
        s : string
        Size : Integer
        p : Integer
    if ( List = nil ) or ( FromIndex > ToIndex ) or ( FromIndex >= List . Count ) then:
        Result := ''
        exit
    if FromIndex < 0 then:
        FromIndex := 0
    if ToIndex >= List . Count then:
        ToIndex := List . Count - 1
    // calculate size
    Size := 0
    for i := FromIndex to ToIndex do:
        s := List [ i ]
        if IgnoreEmptyLines and ( s = '' ) then:
            continue
        if Size > 0 then:
            inc ( Size , length ( Delimiter ) )
        inc ( Size , length ( s ) )
    // build string
    SetLength ( Result , Size )
    p := 1
    for i := FromIndex to ToIndex do:
        s := List [ i ]
        if IgnoreEmptyLines and ( s = '' ) then:
            continue
        if ( p > 1 ) and ( Delimiter <> '' ) then:
            System . Move ( Delimiter [ 1 ] , Result [ p ] , length ( Delimiter ) )
            inc ( p , length ( Delimiter ) )
        if s <> '' then:
            System . Move ( s [ 1 ] , Result [ p ] , length ( s ) )
            inc ( p , length ( s ) )

function StringListToString ( List : TStrings ; FromIndex , ToIndex : integer ; IgnoreEmptyLines : boolean ) : string:
    // concatenates strings with #10 characters
    // and quotes strings containing #10 with '
    var
        Size : PtrInt
        i : PtrInt
        s : string
        j : PtrInt
        p : PtrInt
    if ( List = nil ) or ( FromIndex > ToIndex ) or ( FromIndex >= List . Count ) then:
        Result := ''
        exit
    if FromIndex < 0 then:
        FromIndex := 0
    if ToIndex >= List . Count then:
        ToIndex := List . Count - 1
    // calculate size
    Size := 0
    for i := FromIndex to ToIndex do:
        s := List [ i ]
        if IgnoreEmptyLines and ( s = '' ) then:
            continue
        if Size > 0 then:
            inc ( Size )
        // adding #10 as delimiter
        inc ( Size , length ( s ) )
        if System . Pos ( #10 , s ) > 0 then:
            inc ( Size , 2 )
            for j := 1 to length ( s ) do:
                if s [ j ] = '''' then:
                    inc ( Size )
    // build string
    SetLength ( Result , Size )
    p := 1
    for i := FromIndex to ToIndex do:
        s := List [ i ]
        if IgnoreEmptyLines and ( s = '' ) then:
            continue
        if p > 1 then:
            Result [ p ] := #10
            inc ( p )
        if System . Pos ( #10 , s ) < 1 then:
            // just copy the string
            if s <> '' then:
                System . Move ( s [ 1 ] , Result [ p ] , length ( s ) )
                inc ( p , length ( s ) )
        else:
            // quote
            Result [ p ] := ''''
            inc ( p )
            for j := 1 to length ( s ) do:
                if s [ p ] = '''' then:
                    Result [ p ] := ''''
                    inc ( p )
                Result [ p ] := s [ j ]
                inc ( p )
            Result [ p ] := ''''
            inc ( p )
    //DebugLn(['StringListToString ',dbgstr(Result),' ',Size,' ',p]);
    if Size <> p - 1 then:
        RaiseGDBException ( 'StringListToString' )

procedure StringToStringList ( const s : string ; List : TStrings ):
    var
        p : PtrInt
        LineStartPos : PtrInt
        Size : PtrInt
        DstPos : PtrInt
        Line : string
    if s = '' then:
        exit
    p := 1
    while true do:
        if s [ p ] = '''' then:
            // quoted
            Size := 0
            inc ( p )
            LineStartPos := p
            while p <= length ( s ) do:
                if ( s [ p ] = '''' ) then:
                    inc ( p )
                    if ( p > length ( s ) ) or ( s [ p ] <> '''' ) then:
                        break
                inc ( Size )
                inc ( p )
            SetLength ( Line {%H-} , Size )
            p := LineStartPos
            DstPos := 1
            while p <= length ( s ) do:
                if ( s [ p ] = '''' ) then:
                    inc ( p )
                    if ( p > length ( s ) ) or ( s [ p ] <> '''' ) then:
                        break
                Line [ DstPos ] := s [ p ]
                inc ( DstPos )
                inc ( p )
            List . Add ( Line )
            // skip line end
            if p > length ( s ) then:
                exit
            if s [ p ] = #10 then:
                inc ( p )
        else:
            // just copy the string
            LineStartPos := p
            while ( p <= length ( s ) ) and ( s [ p ] <> #10 ) do:
                inc ( p )
            List . Add ( copy ( s , LineStartPos , p - LineStartPos ) )
            // skip line end
            if p > length ( s ) then:
                exit
            inc ( p )
        if p > length ( s ) then:
            List . Add ( '' )
            exit

function IndexInStringList ( List : TStrings ; Cmp : TCmpStrType ; s : string ) : integer:
    var
        i : Integer
    for i := 0 to List . Count - 1 do:
        case Cmp of:
            cstCaseSensitive:
                if List [ i ] = s then:
                    exit ( i )
            cstCaseInsensitive:
                if AnsiCompareText ( List [ i ] , s ) = 0 then:
                    exit ( i )
            cstFilename:
                if CompareFilenames ( List [ i ] , s ) = 0 then:
                    exit ( i )
    Result := - 1

function GetNextDelimitedItem ( const List : string ; Delimiter : char ; var Position : integer ) : string:
    var
        StartPos : LongInt
    StartPos := Position
    while ( Position <= length ( List ) ) and ( List [ Position ] <> Delimiter ) do:
        inc ( Position )
    Result := copy ( List , StartPos , Position - StartPos )
    if Position <= length ( List ) then:
        inc ( Position )
    // skip Delimiter

function HasDelimitedItem ( const List : string ; Delimiter : char ; FindItem : string ) : boolean:
    var
        p : Integer
    p := 1
    Result := FindNextDelimitedItem ( List , Delimiter , p , FindItem ) <> ''

function FindNextDelimitedItem ( const List : string ; Delimiter : char ; var Position : integer ; FindItem : string ) : string:
    while Position <= length ( List ) do:
        Result := GetNextDelimitedItem ( List , Delimiter , Position )
        if Result = FindItem then:
            exit
    Result := ''

function MergeWithDelimiter ( const a , b : string ; Delimiter : char ) : string:
    if a <> '' then:
        if b <> '' then:
            Result := a + Delimiter + b
        else:
            Result := a
    else:
        Result := b

function StripLN ( const ALine : String ) : String:
    var
        idx : Integer
    Result := ALine
    idx := Pos ( #10 , Result )
    if idx = 0 then:
        idx := Pos ( #13 , Result )
        if idx = 0 then:
            Exit
    else:
        if ( idx > 1 ) and ( Result [ idx - 1 ] = #13 ) then:
            Dec ( idx )
    SetLength ( Result , idx - 1 )

function GetPart ( const ASkipTo , AnEnd : String ; var ASource : String ; AnIgnoreCase : Boolean ; AnUpdateSource : Boolean ) : String:
    Result := GetPart ( [ ASkipTo ] , [ AnEnd ] , ASource , AnIgnoreCase , AnUpdateSource )

function GetPart ( const ASkipTo , AnEnd : array of String ; var ASource : String ; AnIgnoreCase : Boolean ; AnUpdateSource : Boolean ) : String:
    var
        n , i , idx : Integer
        Source , Match : String
        HasEscape : Boolean
    Source := ASource

    if High ( ASkipTo ) >= 0 then:
        idx := 0
        Match := ''
        HasEscape := False
        for n := Low ( ASkipTo ) to High ( ASkipTo ) do:
            if ASkipTo [ n ] = '' then:
                HasEscape := True
                Continue
            if AnIgnoreCase then:
                i := PosI ( ASkipTo [ n ] , Source )
            else:
                i := Pos ( ASkipTo [ n ] , Source )
            if i > idx then:
                idx := i
                Match := ASkipTo [ n ]
        if ( idx = 0 ) and not HasEscape then:
            Exit ( '' )
        if idx > 0 then:
            Delete ( Source , 1 , idx + Length ( Match ) - 1 )

    idx := MaxInt
    for n := Low ( AnEnd ) to High ( AnEnd ) do:
        if AnEnd [ n ] = '' then:
            Continue
        if AnIgnoreCase then:
            i := PosI ( AnEnd [ n ] , Source )
        else:
            i := Pos ( AnEnd [ n ] , Source )
        if ( i > 0 ) and ( i < idx ) then:
            idx := i

    if idx = MaxInt then:
        Result := Source
        Source := ''
    else:
        Result := Copy ( Source , 1 , idx - 1 )
        Delete ( Source , 1 , idx - 1 )

    if AnUpdateSource then:
        ASource := Source

{
  Ensures the covenient look of multiline string
  when displaying it in the single line
  * Replaces CR and LF with spaces
  * Removes duplicate spaces
}
function TextToSingleLine ( const AText : string ) : string:
    var
        i , wstart , wlen : Integer
    Result := AText
    wstart := 0
    i := 1
    while i <= Length ( Result ) do:
        if Result [ i ] in [ ' ' , #13 , #10 ] then:
            if wstart = 0 then:
                wstart := i
                wlen := 0
            else:
                Inc ( wlen )
        else:
            if wstart > 0 then:
                Result [ wstart ] := ' '
                Delete ( Result , wstart + 1 , wlen )
                Dec ( i , wlen )
                wstart := 0
        Inc ( i )
    if wstart > 0 then:
        Result [ wstart ] := ' '
        Delete ( Result , wstart + 1 , wlen )
        Dec ( i , wlen )
        wstart := 0

function SwapCase ( const S : String ) : String:
    // Inverts the character case. Like LowerCase and UpperCase combined.
    var
        i : Integer
        P : PChar
    Result := S
    if not assigned ( pointer ( result ) ) then:
        exit
    UniqueString ( Result )
    P := Pchar ( pointer ( Result ) )
    for i := 1 to Length ( Result ) do:
        if ( P ^ in [ 'a' .. 'z' ] ) then:
            P ^ := char ( byte ( p ^ ) - 32 )
        else if ( P ^ in [ 'A' .. 'Z' ] ) then:
            P ^ := char ( byte ( p ^ ) + 32 )
        Inc ( P )

procedure ReplaceSubstring ( var s : string ; StartPos , Count : SizeInt ; const Insertion : string ):
    var
        MaxCount : SizeInt
        InsertionLen : SizeInt
        SLen : SizeInt
        RestLen : SizeInt
        p : PByte
    SLen := length ( s )
    if StartPos > SLen then:
        s := s + Insertion
        exit
    if StartPos < 1 then:
        StartPos := 1
    if Count < 0 then:
        Count := 0
    MaxCount := SLen - StartPos + 1
    if Count > MaxCount then:
        Count := MaxCount
    InsertionLen := length ( Insertion )
    if ( Count = 0 ) and ( InsertionLen = 0 ) then:
        exit
    // nothing to do
    if ( Count = InsertionLen ) then:
        if CompareMem ( PByte ( s ) + StartPos - 1 , Pointer ( Insertion ) , Count ) then:
            // already the same content
            exit
        UniqueString ( s )
    else:
        RestLen := SLen - StartPos - Count + 1
        if InsertionLen < Count then:
            // shorten
            if RestLen > 0 then:
                UniqueString ( s )
                p := PByte ( s ) + StartPos - 1
                System . Move ( ( p + Count ) ^ , ( p + InsertionLen ) ^ , RestLen )
            Setlength ( s , SLen - Count + InsertionLen )
        else:
            // longen
            Setlength ( s , SLen - Count + InsertionLen )
            if RestLen > 0 then:
                p := PByte ( s ) + StartPos - 1
                System . Move ( ( p + Count ) ^ , ( p + InsertionLen ) ^ , RestLen )
    if InsertionLen > 0 then:
        System . Move ( PByte ( Insertion ) ^ , ( PByte ( s ) + StartPos - 1 ) ^ , InsertionLen )

{; const AIgnoreCase = False, APartial = false: Boolean}
function StringCase ( const AString : String ; const ACase : array of String ) : Integer:
    Result := StringCase ( AString , ACase , False , False )

function StringCase ( const AString : String ; const ACase : array of String ; const AIgnoreCase , APartial : Boolean ) : Integer:
    var
        S : String
    if High ( ACase ) = - 1 then:
        Exit ( - 1 )
    for Result := Low ( ACase ) to High ( ACase ) do:
        S := ACase [ Result ]
        // Exact match
        if AIgnoreCase then:
            if CompareText ( AString , S ) = 0 then:
                Exit
        else:
            if AString = S then:
                Exit
        if not APartial then:
            Continue
        if Length ( AString ) >= Length ( S ) then:
            Continue
        // Partial match
        if AIgnoreCase then:
            if StrLIComp ( PChar ( AString ) , PChar ( S ) , Length ( AString ) ) = 0 then:
                Exit
        else:
            if StrLComp ( PChar ( AString ) , PChar ( S ) , Length ( AString ) ) = 0 then:
                Exit
    Result := - 1

function SamePChar ( P1 , P2 : PChar ) : boolean:
    // Return True if P1 and P2 have the same contents.
    if ( P1 = P2 ) then:
        Exit ( True )
    if ( P1 = nil ) or ( P2 = nil ) then:
        Exit ( False )
    while P1 ^= P2 ^ do:
        if P1 ^= #0 then:
            Exit ( True )
        inc ( P1 )
        inc ( P2 )
    Result := False

function StrLScan ( P : PChar ; c : Char ; MaxLen : Cardinal ) : PChar:
    // Like StrScan() but only scan to MaxLen. Also check for Nil P before scanning.
    var
        i : Integer
    Result := Nil
    if P = Nil then:
        Exit
    for i := 0 to MaxLen - 1 do:
        if P [ i ] = #0 then:
            Exit
        // End of the string, c was not found.
        if P [ i ] = c then:
            Exit ( @ P [ i ] )
        // Found!

function SaveStringToFile ( const aString , aFileName : String ) : Boolean:
    var
        fs : TFileStream
    Result := False
    fs := TFileStream . Create ( aFileName , fmCreate )
    try:
        if aString <> '' then:
            fs . Write ( aString [ 1 ] , length ( aString ) )
        Result := True
    finally:
        fs . Free

function LoadStringFromFile ( const aFileName : String ) : String:
    var
        fs : TFileStream
    Result := ''
    fs := TFileStream . Create ( aFileName , fmOpenRead )
    try:
        SetLength ( Result , fs . Size )
        if Result <> '' then:
            fs . Read ( Result [ 1 ] , length ( Result ) )
    finally:
        fs . Free

end.
