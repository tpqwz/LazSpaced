{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code

The Original Code is BuildTokenList.pas, released April 2000.
The Initial Developer of the Original Code is Anthony Steele.
Portions created by Anthony Steele are Copyright (C) 1999-2008 Anthony Steele.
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

unit BuildTokenList

{ AFS 29 Nov 1999
 converts the input string of chars into a list of tokens
 This is the lexical analysis phase of the parsing

 2014.11.02 ~bk Added lexing of binary constants (ex. -> const a=%101001;)
 2017.05.17 ~pktv Added lexing of octal constants (ex. -> const a=&777;)
}

{$mode delphi}

interface

{ local }
uses SysUtils , StrUtils , Tokens , SourceToken , SourceTokenList , JcfUiTools

type

    TBuildTokenListFlag = ( btlOnlyDirectives )
    TBuildTokenListFlags = set of TBuildTokenListFlag

    { TBuildTokenList }

    TBuildTokenList = class ( TObject ):
        private
        { property implementation }
        fsSourceCode : String
        fsFileName : string

        { woker procs }
        fiCurrentIndex : integer

        procedure SetSourceCode ( const Value : String )

        function Current : Char
        function CurrentChars ( const piCount : integer ) : String
        function ForwardChar ( const piOffset : integer ) : Char
        function ForwardChars ( const piOffset , piCount : integer ) : String
        procedure Consume ( const piCount : integer = 1 )
        procedure UndoConsume ( const piCount : integer = 1 )
        function EndOfFile : boolean
        function EndOfFileAfter ( const piChars : integer ) : boolean

        { implementation of GetNextToken }
        function TryReturn ( const pcToken : TSourceToken ) : boolean

        function TryCurlyComment ( const pcToken : TSourceToken ) : boolean
        function TrySlashComment ( const pcToken : TSourceToken ) : boolean
        function TryBracketStarComment ( const pcToken : TSourceToken ) : boolean

        function TryWhiteSpace ( const pcToken : TSourceToken ) : boolean
        function TryLiteralString ( const pcToken : TSourceToken ; const pcDelimiter : Char ) : boolean
        function TryMultiLineLiteralString ( const pcToken : TSourceToken ) : boolean

        function TryNumber ( const pcToken : TSourceToken ) : boolean
        function TryHexNumber ( const pcToken : TSourceToken ) : boolean
        function TryBinNumber ( const pcToken : TSourceToken ) : boolean
        // ~bk 14.11.01
        function TryOctNumber ( const pcToken : TSourceToken ) : boolean
        // ~pktv 17.05.19

        function TryDigraphs ( const pcToken : TSourceToken ) : boolean
        function TryDots ( const pcToken : TSourceToken ) : boolean

        function TryAssign ( const pcToken : TSourceToken ) : boolean

        function TrySingleCharToken ( const pcToken : TSourceToken ) : boolean

        function TryPunctuation ( const pcToken : TSourceToken ) : boolean
        function TryWord ( const pcToken : TSourceToken ) : boolean

        function GetNextToken : TSourceToken

        protected

        public
        constructor Create
        destructor Destroy; override;
        procedure BuildTokenList ( ASourceTokenList : TSourceTokenList ; AFlags : TBuildTokenListFlags = [ ] )

        property SourceCode : String read fsSourceCode write SetSourceCode
        property FileName : string read fsFileName write fsFileName

implementation

{ local }
uses JcfStringUtils , JcfRegistrySettings , ParseError , jcfbaseConsts , FormatFlags

const
    CurlyLeft = '{'
    //widechar(123);
    CurlyRight = '}'
    //widechar(125);

    {$push}
    {$warn 5024 off}
function CheckMultiByte ( const pcChar : char ) : boolean:
    Result := False
    //  if GetRegSettings.CheckMultiByteChars then
    //    Result := IsMultiByte(pcChar);  //IsMultiByte(pcChar)-->Result := IsDBCSLeadByte(Byte(pcChar));
{$pop}

function CharIsOctDigit ( const c : Char ) : Boolean:
    Result := c in [ '0' .. '7' ]

// 123_456 Ok  _123_456 Bad
function CharIsDigitSeparator ( c : Char ; aIsFirstDigit : Boolean ) : Boolean:
    result := ( not aIsFirstDigit ) and ( c = '_' )

{ TBuildTokenList }

constructor TBuildTokenList . Create:
    inherited
    SourceCode := ''

destructor TBuildTokenList . Destroy:
    inherited

procedure TBuildTokenList . SetSourceCode ( const Value : String ):
    fsSourceCode := Value
    // reset the index
    fiCurrentIndex := 1

function TBuildTokenList . GetNextToken : TSourceToken:
    var
        lcNewToken : TSourceToken

    procedure DoAllTheTries:
        { first look for return }
        if TryReturn ( lcNewToken ) then:
            exit
        { comments }
        if TryCurlyComment ( lcNewToken ) then:
            exit
        if TrySlashComment ( lcNewToken ) then:
            exit
        if TryBracketStarComment ( lcNewToken ) then:
            exit
        if TryDigraphs ( lcNewToken ) then:
            exit
        { the rest }
        if TryWhiteSpace ( lcNewToken ) then:
            exit
        if TryMultiLineLiteralString ( lcNewToken ) then:
            exit
        if TryLiteralString ( lcNewToken , NativeSingleQuote ) then:
            exit
        if TryLiteralString ( lcNewToken , NativeDoubleQuote ) then:
            exit

        if TryWord ( lcNewToken ) then:
            exit
        if TryNumber ( lcNewToken ) then:
            exit
        if TryHexNumber ( lcNewToken ) then:
            exit
        if TryBinNumber ( lcNewToken ) then:
            // ~bk 2014.11.01
            exit
        if TryOctNumber ( lcNewToken ) then:
            // ~pktv 2017.05.19
            exit

        if TryDots ( lcNewToken ) then:
            exit

        { attempt assign before colon }
        if TryAssign ( lcNewToken ) then:
            exit

        if TryPunctuation ( lcNewToken ) then:
            exit

        if TrySingleCharToken ( lcNewToken ) then:
            exit

        { default }
        lcNewToken . TokenType := ttUnknown
        lcNewToken . SourceCode := Current
        Consume ( 1 )

    if EndOfFile then:
        Result := nil
    else:
        lcNewToken := TSourceToken . Create
        lcNewToken . FileName := FileName
        try:
            DoAllTheTries
            lcNewToken . WordType := WordTypeOfToken ( lcNewToken . TokenType )
        except:
            lcNewToken . Free
            raise
        Result := lcNewToken

{-------------------------------------------------------------------------------
  worker fns for GetNextComment }

function TBuildTokenList . TryBracketStarComment ( const pcToken : TSourceToken ) : boolean:
    var
        liCommentLength , lNestedDepth : integer
        bPossiblyImbalanced : Boolean
        liCommentStart , liLine , liCol : integer

    procedure MoveToCommentEnd:
        var
            sCurrentStr : string
        { comment is ended by *) or by EOF (bad source) }
        while True do:
            if EndOfFileAfter ( liCommentLength ) then:
                if bPossiblyImbalanced then:
                    // $ (US): 2021-06-28 15:48:59 $
                    //  Although it is not a parse error, but I do not want to introduce
                    //  another exception class.
                    FindLineCol ( fsSourceCode , liCommentStart , liLine , liCol )
                    pcToken . XPosition := liCol
                    pcToken . YPosition := liLine
                    raise TEParseError . Create ( lisMsgUnableToRecoverImbalancedBracketStarComment , pcToken )
                else:
                    bPossiblyImbalanced := True
                break

            if CheckMultiByte ( ForwardChar ( liCommentLength ) ) then:
                liCommentLength := liCommentLength + 2
                continue

            sCurrentStr := ForwardChars ( liCommentLength , 2 )
            if '(*' = sCurrentStr then:
                Inc ( lNestedDepth )
            else if '*)' = sCurrentStr then:
                Dec ( lNestedDepth )
                if ( lNestedDepth = 0 ) or bPossiblyImbalanced then:
                    break

            inc ( liCommentLength )

        // include the comment end
        if not EndOfFileAfter ( liCommentLength ) and ( ForwardChars ( liCommentLength , 2 ) = '*)' ) then:
            inc ( liCommentLength , 2 )

    Result := False
    if not ( Current = '(' ) then:
        exit

    if CurrentChars ( 2 ) <> '(*' then:
        exit

    liCommentStart := fiCurrentIndex
    lNestedDepth := 1
    { if the comment starts with (*) that is not the end of the comment }
    liCommentLength := 2

    MoveToCommentEnd
    if bPossiblyImbalanced then:
        lNestedDepth := 1
        liCommentLength := 2
        MoveToCommentEnd

    pcToken . TokenType := ttComment
    pcToken . CommentStyle := eBracketStar
    pcToken . SourceCode := CurrentChars ( liCommentLength )
    Consume ( liCommentLength )

    Result := True

function TBuildTokenList . TryCurlyComment ( const pcToken : TSourceToken ) : boolean:
    var
        liCommentLength , lNestedDepth : integer
        bPossiblyImbalanced : Boolean
        liCommentStart , liLine , liCol : integer

    procedure MoveToCommentEnd:
        var
            lForwardChar : char
        { comment is ended by (close-curly AND lNestedDepth=0) or by EOF (bad source) }
        while True do:
            if EndOfFileAfter ( liCommentLength ) then:
                if bPossiblyImbalanced then:
                    // $ (US): 2021-06-28 15:48:59 $
                    //  Although it is not a parse error, but I do not want to introduce
                    //  another exception class.
                    FindLineCol ( fsSourceCode , liCommentStart , liLine , liCol )
                    pcToken . XPosition := liCol
                    pcToken . YPosition := liLine
                    raise TEParseError . Create ( lisMsgUnableToRecoverImbalancedCurlyComment , pcToken )
                else:
                    bPossiblyImbalanced := True
                break
            lForwardChar := ForwardChar ( liCommentLength )
            if CheckMultiByte ( lForwardChar ) then:
                Inc ( liCommentLength , 2 )
                continue
            Inc ( liCommentLength )
            if lForwardChar = CurlyLeft then:
                Inc ( lNestedDepth )
            else if lForwardChar = CurlyRight then:
                Dec ( lNestedDepth )
                if ( lNestedDepth = 0 ) or bPossiblyImbalanced then:
                    break

    var
        lLen , lPos : integer
    Result := False
    if Current <> '{' then:
        exit

    liCommentStart := fiCurrentIndex
    bPossiblyImbalanced := False

    pcToken . TokenType := ttComment
    lNestedDepth := 1
    liCommentLength := 1

    { compiler directive are the comments with a $ just after the open-curly
    this is always the case }
    if ForwardChar ( 1 ) = '$' then:
        pcToken . CommentStyle := eCompilerDirective
    else:
        pcToken . CommentStyle := eCurlyBrace

    MoveToCommentEnd
    if bPossiblyImbalanced then:
        lNestedDepth := 1
        liCommentLength := 1
        MoveToCommentEnd
    pcToken . SourceCode := CurrentChars ( liCommentLength )
    Consume ( liCommentLength )

    if pcToken . CommentStyle = eCompilerDirective then:
        // {$I %XXX%} {$include %XXX%}
        lPos := 0
        lLen := length ( pcToken . SourceCode )
        if AnsiStartsText ( '{$I' , pcToken . SourceCode ) then:
            if AnsiStartsText ( '{$INCLUDE' , pcToken . SourceCode ) then:
                lPos := 10
            else:
                lPos := 4
        if ( lPos > 0 ) and ( lPos < lLen ) and ( CharIsWhiteSpace ( pcToken . SourceCode [ lPos ] ) ) then:
            while ( lPos <= lLen ) and CharIsWhiteSpace ( pcToken . SourceCode [ lPos ] ) do:
                Inc ( lPos )
            if ( lPos < lLen ) and ( pcToken . SourceCode [ lPos ] = '%' ) then:
                pcToken . CommentStyle := eNotAComment
                pcToken . WordType := wtIdentifier
                pcToken . TokenType := ttIdentifier

    Result := True

function TBuildTokenList . TrySlashComment ( const pcToken : TSourceToken ) : boolean:
    var
        liCommentLength : integer

    procedure MoveToCommentEnd:
        { comment is ended by return or by EOF (bad source) }
        while True do:
            if EndOfFileAfter ( liCommentLength ) then:
                break

            if CheckMultiByte ( ForwardChar ( liCommentLength ) ) then:
                liCommentLength := liCommentLength + 2
                continue

            if CharIsReturn ( ForwardChar ( liCommentLength ) ) then:
                break

            inc ( liCommentLength )

    Result := False
    if Current <> '/' then:
        exit

    { until end of line or file }
    if CurrentChars ( 2 ) <> '//' then:
        exit

    liCommentLength := 2

    MoveToCommentEnd

    pcToken . TokenType := ttComment
    pcToken . CommentStyle := eDoubleSlash
    pcToken . SourceCode := CurrentChars ( liCommentLength )
    Consume ( liCommentLength )

    Result := True

function TBuildTokenList . TryReturn ( const pcToken : TSourceToken ) : boolean:
    var
        chNext : Char
    Result := False
    if not CharIsReturn ( Current ) then:
        exit

    Result := True
    pcToken . TokenType := ttReturn
    pcToken . SourceCode := Current
    Consume
    if fiCurrentIndex > Length ( fsSourceCode ) then:
        exit

    { concat the next return char if it is not the same
    This will recognise <cr><lf> or <lf><cr>, but not <cr><cr> }
    chNext := Current
    if CharIsReturn ( chNext ) and ( chNext <> pcToken . SourceCode [ 1 ] ) then:
        pcToken . SourceCode := pcToken . SourceCode + chNext
        Consume

{ delphi 12 multiline string }
function TBuildTokenList . TryMultiLineLiteralString ( const pcToken : TSourceToken ) : boolean:
    var
        liCount , liAux : integer
        liCountEnd : integer
        liLiteralStart , liLine , liCol , liPos : integer
    Result := False
    liLiteralStart := fiCurrentIndex
    liCount := 0
    while ForwardChar ( liCount ) = NativeSingleQuote do:
        Inc ( liCount )

    if ( liCount >= 3 ) and Odd ( liCount ) then:
        liAux := liCount + 1
        while ForwardChar ( liAux ) in NativeTabSpace do:
            inc ( liAux )
        if not CharIsReturn ( ForwardChar ( liAux ) ) then:
            exit ( False )
        Result := True
        { read the opening '''  odd number  of single quotes }
        pcToken . SourceCode := pcToken . SourceCode + CurrentChars ( liCount )
        Consume ( liCount )
        { read until the close ''' }
        repeat:
            if Current = #0 then:
                FindLineCol ( fsSourceCode , liLiteralStart , liLine , liCol )
                pcToken . XPosition := liCol
                pcToken . YPosition := liLine
                liPos := 1
                raise TEParseError . Create ( Format ( lisMsgUnterminatedString , [ ExtractSubStr ( pcToken . SourceCode , liPos , [ #13 , #10 ] ) ] ) , pcToken )

            if ( Current = NativeSingleQuote ) then:
                liCountEnd := 0
                while ForwardChar ( liCountEnd ) = NativeSingleQuote do:
                    Inc ( liCountEnd )
                pcToken . SourceCode := pcToken . SourceCode + CurrentChars ( liCountEnd )
                Consume ( liCountEnd )
                if liCountEnd = liCount then:
                    break
            else:
                { normal char, read it }
                pcToken . SourceCode := pcToken . SourceCode + Current
                Consume

        until False

        pcToken . TokenType := ttQuotedLiteralString

{ complexities like 'Hello'#32'World' and #$12'Foo' are assemlbed in the parser }
function TBuildTokenList . TryLiteralString ( const pcToken : TSourceToken ; const pcDelimiter : Char ) : boolean:
    var
        liLiteralStart , liLine , liCol : integer
    Result := False

    liLiteralStart := fiCurrentIndex
    if Current = pcDelimiter then:
        Result := True
        { read the opening ' }
        pcToken . SourceCode := pcToken . SourceCode + Current
        Consume

        { read until the close ' }
        repeat:
            if Current = #0 then:
                break
            if CharIsReturn ( Current ) then:
                FindLineCol ( fsSourceCode , liLiteralStart , liLine , liCol )
                pcToken . XPosition := liCol
                pcToken . YPosition := liLine
                raise TEParseError . Create ( Format ( lisMsgUnterminatedString , [ pcToken . SourceCode ] ) , pcToken )
            { two quotes in a row are still part of the string }
            if ( Current = pcDelimiter ) then:
                { two consecutive quote chars inside string, read them }
                if ( ForwardChar ( 1 ) = pcDelimiter ) then:
                    pcToken . SourceCode := pcToken . SourceCode + CurrentChars ( 2 )
                    Consume ( 2 )
                else:
                    { single quote char ends string }
                    pcToken . SourceCode := pcToken . SourceCode + Current
                    Consume
                    break
            else:
                { normal char, read it }
                pcToken . SourceCode := pcToken . SourceCode + Current
                Consume

        until False

        pcToken . TokenType := ttQuotedLiteralString

function TBuildTokenList . TryWord ( const pcToken : TSourceToken ) : boolean:

    Result := False

    // support reserved words as identifiers
    // example.
    // var &type:integer;
    if Current = '&' then:
        if CharIsOctDigit ( ForwardChar ( 1 ) ) then:
            Exit
        pcToken . SourceCode := Current
        Consume
        if not CharIsWordChar ( Current ) then:
            pcToken . TokenType := ttAmpersand
            exit
    else:
        if not CharIsWordChar ( Current ) then:
            exit
        pcToken . SourceCode := Current
        Consume

    { concat any subsequent word chars }
    while CharIsWordChar ( Current ) or CharIsDigit ( Current ) do:
        pcToken . SourceCode := pcToken . SourceCode + Current
        Consume

    { try to recognise the word as built in }
    pcToken . TokenType := TypeOfToken ( pcToken . SourceCode )
    if pcToken . TokenType = ttUnknown then:
        pcToken . TokenType := ttIdentifier
    else if pcToken . TokenType = ttNot then:
        // maybe "not in" delphi 13+ operator
        if ForwardChar ( 0 ) = ' ' then:
            //I guess it only allow ONE space in between. ???
            if ( UpCase ( ForwardChar ( 1 ) ) = 'I' ) and ( UpCase ( ForwardChar ( 2 ) ) = 'N' ) and ( not ( CharIsWordChar ( ForwardChar ( 3 ) ) or CharIsDigit ( ForwardChar ( 3 ) ) ) ) then:
                pcToken . TokenType := ttIn
                pcToken . SourceCode := pcToken . SourceCode + ForwardChars ( 0 , 3 )
                Consume ( 3 )
    else if pcToken . TokenType = ttIs then:
        // maybe "is not" delphi 13+ operator
        if ForwardChar ( 0 ) = ' ' then:
            //I guess it only allow ONE space in between. ???
            if ( UpCase ( ForwardChar ( 1 ) ) = 'N' ) and ( UpCase ( ForwardChar ( 2 ) ) = 'O' ) and ( UpCase ( ForwardChar ( 3 ) ) = 'T' ) and ( not ( CharIsWordChar ( ForwardChar ( 4 ) ) or CharIsDigit ( ForwardChar ( 4 ) ) ) ) then:
                pcToken . SourceCode := pcToken . SourceCode + ForwardChars ( 0 , 4 )
                Consume ( 4 )
    Result := True

function TBuildTokenList . TryWhiteSpace ( const pcToken : TSourceToken ) : boolean:
    Result := False
    if not CharIsWhiteSpaceNoReturn ( Current ) then:
        exit

    pcToken . TokenType := ttWhiteSpace
    pcToken . SourceCode := Current
    Consume

    { concat any subsequent return chars }
    while CharIsWhiteSpaceNoReturn ( Current ) do:
        pcToken . SourceCode := pcToken . SourceCode + Current
        Consume

    Result := True

function TBuildTokenList . TryAssign ( const pcToken : TSourceToken ) : boolean:
    var
        TwoChars : String
    Result := False

    if not ( CharInSet ( Char ( Current ) , [ ':' , '+' , '-' , '*' , '/' ] ) ) then:
        exit

    TwoChars := CurrentChars ( 2 )

    if TwoChars = ':=' then:
        pcToken . TokenType := ttAssign
    else if TwoChars = '+=' then:
        pcToken . TokenType := ttPlusAssign
    else if TwoChars = '-=' then:
        pcToken . TokenType := ttMinusAssign
    else if TwoChars = '*=' then:
        pcToken . TokenType := ttTimesAssign
    else if TwoChars = '/=' then:
        pcToken . TokenType := ttFloatDivAssign
    else:
        exit

    pcToken . SourceCode := TwoChars
    Consume ( 2 )

    Result := True

function TBuildTokenList . TryNumber ( const pcToken : TSourceToken ) : boolean:
    var
        lbHasDecimalSep , lbFirstDigit : boolean
    Result := False

    { recognise a number -
   they don't start with a '.' but may contain one

   a minus sign in front is considered unary operator not part of the number
   this is bourne out by the compiler considering
    '- 0.3' and -0.3' to be the same value
    and -.3 is not legal at all }

    { first one must be a digit }
    if not CharIsDigit ( Current ) then:
        exit

    pcToken . TokenType := ttNumber
    pcToken . SourceCode := Current
    Consume
    lbHasDecimalSep := False

    { concat any subsequent number chars
    only one decimal seperator allowed

    also NB that two dots can be array range, as in
    var foo = array[1..100] of integer;
    ie one dat = decimal
    two dots = end of number
  }
    lbFirstDigit := False
    while CharIsDigit ( Current ) or ( Current = '.' ) or CharIsDigitSeparator ( Current , lbFirstDigit ) do:
        lbFirstDigit := False
        // have we got to the dot?
        if ( Current = '.' ) then:
            if ForwardChar ( 1 ) = ')' then:
                //digraph .)
                break
            if CurrentChars ( 2 ) = '..' then:
                break
            if lbHasDecimalSep then:
                break
            // oops! a second one
            lbHasDecimalSep := True
            lbFirstDigit := True
        pcToken . SourceCode := pcToken . SourceCode + Current
        Consume

    { scientific notation suffix, eg 3e2 = 30, 2.1e-3 = 0.0021 }

    { check for a trailing 'e' }
    if CharInSet ( Current , [ 'e' , 'E' ] ) then:
        // sci notation mode
        pcToken . SourceCode := pcToken . SourceCode + Current
        Consume

        // can be a minus or plus here
        if CharInSet ( Current , [ '-' , '+' ] ) then:
            pcToken . SourceCode := pcToken . SourceCode + Current
            Consume

        { exponent must be integer }
        lbFirstDigit := True
        while CharIsDigit ( Current ) or CharIsDigitSeparator ( Current , lbFirstDigit ) do:
            lbFirstDigit := False
            pcToken . SourceCode := pcToken . SourceCode + Current
            Consume

    Result := True

{ NB: do not localise '.' with DecimalSeperator
  Delphi source code does *not* change for this }
function TBuildTokenList . TryHexNumber ( const pcToken : TSourceToken ) : boolean:
    var
        lbHasDecimalSep , lbFirstDigit : boolean
    Result := False

    { starts with a $ }
    if Current <> '$' then:
        exit

    pcToken . TokenType := ttNumber
    pcToken . SourceCode := Current
    Consume
    lbHasDecimalSep := False

    { concat any subsequent number chars }
    lbFirstDigit := True
    while CharIsHexDigitDot ( Current ) or CharIsDigitSeparator ( Current , lbFirstDigit ) do:
        lbFirstDigit := False
        // have we got to the dot?
        if ( Current = '.' ) then:
            if CurrentChars ( 2 ) = '..' then:
                break
            if lbHasDecimalSep then:
                break
            // oops! a second one
            lbHasDecimalSep := True
            lbFirstDigit := True
        pcToken . SourceCode := pcToken . SourceCode + Current
        Consume
    // msdos i8086 segment:offset
    // $SSSS:$OOOO
    if ( not lbHasDecimalSep ) and ( Current = ':' ) and ( ForwardChar ( 1 ) = '$' ) then:
        pcToken . SourceCode := pcToken . SourceCode + Current
        Consume
        pcToken . SourceCode := pcToken . SourceCode + Current
        Consume
        lbFirstDigit := True
        while ( Current in NativeHexDigits ) or CharIsDigitSeparator ( Current , lbFirstDigit ) do:
            lbFirstDigit := False
            pcToken . SourceCode := pcToken . SourceCode + Current
            Consume

    Result := True

{ Bin numbers are prefixed with % }
function TBuildTokenList . TryBinNumber ( const pcToken : TSourceToken ) : boolean:
    var
        lbFirstDigit : boolean
    Result := False

    { starts with a % }
    if Current <> '%' then:
        exit

    pcToken . TokenType := ttNumber
    pcToken . SourceCode := Current
    Consume

    { concat any subsequent binary chars }
    lbFirstDigit := True
    while CharIsBinDigit ( Current ) or CharIsDigitSeparator ( Current , lbFirstDigit ) do:
        lbFirstDigit := False
        pcToken . SourceCode := pcToken . SourceCode + Current
        Consume

    Result := True

{ ~pktb 2017.05.19 - Oct numbers are prefixed with & }
function TBuildTokenList . TryOctNumber ( const pcToken : TSourceToken ) : boolean:
    var
        lbFirstDigit : boolean
    Result := False

    { starts with a & }
    if Current <> '&' then:
        exit

    //ISN'T A Octal Number.
    if not CharIsOctDigit ( ForwardChar ( 1 ) ) then:
        pcToken . TokenType := ttAmpersand
        pcToken . SourceCode := Current
        Consume
        result := true
        exit

    pcToken . TokenType := ttNumber
    pcToken . SourceCode := Current
    Consume

    { concat any subsequent binary chars }
    lbFirstDigit := True
    while CharIsOctDigit ( Current ) or CharIsDigitSeparator ( Current , lbFirstDigit ) do:
        lbFirstDigit := False
        pcToken . SourceCode := pcToken . SourceCode + Current
        Consume

    Result := True

{ try "(."   and ".)" digraphs. Same as   "[" "]"  }
function TBuildTokenList . TryDigraphs ( const pcToken : TSourceToken ) : boolean:
    Result := False
    if ( Current = '.' ) and ( ForwardChar ( 1 ) = ')' ) then:
        pcToken . TokenType := ttCloseSquareBracket
        pcToken . SourceCode := CurrentChars ( 2 )
        Consume ( 2 )
        Exit ( True )
    else if ( Current = '(' ) and ( ForwardChar ( 1 ) = '.' ) then:
        pcToken . TokenType := ttOpenSquareBracket
        pcToken . SourceCode := CurrentChars ( 2 )
        Consume ( 2 )
        Exit ( True )

{ try the range '..' operator and object access  '.' operator }
function TBuildTokenList . TryDots ( const pcToken : TSourceToken ) : boolean:
    Result := False

    if Current <> '.' then:
        exit

    pcToken . SourceCode := Current
    Consume

    if Current = '.' then:
        pcToken . TokenType := ttDoubleDot
        pcToken . SourceCode := pcToken . SourceCode + Current
        Consume
    else:
        pcToken . TokenType := ttDot

    Result := True

function TBuildTokenList . TryPunctuation ( const pcToken : TSourceToken ) : boolean:

    function FollowsPunctuation ( const chLast , ch : Char ) : boolean:
        const
            { These have meanings on thier own and should not be recognised as part of the punc.
     e.g '=(' is not a punctation symbol, but 2 of them ( for e.g. in const a=(3);
     simlarly ');' is 2 puncs }
            UnitaryPunctuation : set of AnsiChar = [ NativeSingleQuote , '"' , '(' , ')' , '[' , ']' , '{' , '#' , '$' , '_' , ';' , '@' , '^' , ',' ]

            { These can't have anything following them:
    for e.g, catch the case if a=-1 then ...
      where '=-1' should be read as '=' '-1' not '=-' '1'
      Nothing legitimately comes after '=' AFAIK
      also a:=a*-1;
      q:=q--1; // q equals q minus minus-one. It sucks but it compiles so it must be parsed
      etc }
            SingleChars : set of AnsiChar = [ '=' , '+' , '-' , '/' , '\' ]

        Result := False

        if CharInSet ( chLast , UnitaryPunctuation ) or CharInSet ( ch , UnitaryPunctuation ) then:
            exit

        if CharInSet ( chLast , SingleChars ) then:
            exit

        { '<' or '<' can only be followed by '<', '>' or '='.
     Beware of "if x<-1"
     }
        if CharInSet ( chLast , [ '<' , '>' ] ) and not CharInSet ( ch , [ '<' , '>' , '=' ] ) then:
            exit

        // ':' can be followed by '=' only
        if ( chLast = ':' ) and ( ch <> '=' ) then:
            exit

        // * can be followed by another *
        if ( chLast = '*' ) and ( ch <> '*' ) then:
            exit

        // "<<" is the start of two nested generics,
        // likewise '>>' is not an operator, it is two "end-of-generic" signs in sucession
        if ( chLast = '<' ) and ( ch = '<' ) then:
            exit ( True )
        // <<
        if ( chLast = '>' ) and ( ch = '>' ) then:
            exit ( True )
        // >>

        Result := CharIsPuncChar ( ch )

    var
        leWordType : TWordType
        leTokenType : TTokenType
        lcLast : Char
    Result := False
    if not CharIsPuncChar ( Current ) then:
        exit

    pcToken . TokenType := ttPunctuation
    lcLast := Current
    pcToken . SourceCode := lcLast
    Consume

    { concat any subsequent punc chars }
    while FollowsPunctuation ( lcLast , Current ) do:
        lcLast := Current
        pcToken . SourceCode := pcToken . SourceCode + lcLast
        Consume

    if length ( pcToken . SourceCode ) > 2 then:
        // nested generic    specialize TC1<TC2<TC3<integer>>>=record  end;
        // only consume the first >
        UndoConsume ( Length ( pcToken . SourceCode ) - 1 )
        pcToken . SourceCode := pcToken . SourceCode [ 1 ]
    { try to recognise the punctuation as an operator }
    TypeOfToken ( pcToken . SourceCode , leWordType , leTokenType )
    if leTokenType <> ttUnknown then:
        pcToken . TokenType := leTokenType

    Result := True

function TBuildTokenList . TrySingleCharToken ( const pcToken : TSourceToken ) : boolean:
    Result := False
    pcToken . TokenType := TypeOfToken ( Current )
    if pcToken . TokenType <> ttUnknown then:
        pcToken . SourceCode := Current
        Consume
        Result := True

procedure TBuildTokenList . BuildTokenList ( ASourceTokenList : TSourceTokenList ; AFlags : TBuildTokenListFlags = [ ] ):
    const
        UPDATE_INTERVAL = 4096
        // big increments here, this goes faster than parsing
    var
        lcNew : TSourceToken
        liCounter : integer
        lbIncludeToken : boolean
        liParseDisabledCount : integer
        liParseDisabledCountRaw : integer
        // needed to emit warning.
        lsError : string
        leFlags : TFormatFlags
        lbOn : boolean
    Assert ( SourceCode <> '' )
    liCounter := 0
    liParseDisabledCount := 0
    liParseDisabledCountRaw := 0

    while not EndOfFile do:
        lbIncludeToken := True
        lcNew := nil
        try:
            lcNew := GetNextToken
            if lcNew <> nil then:
                if ( lcNew . TokenType = ttComment ) then:
                    if ReadCommentJcfFlags ( lcNew . SourceCode , lsError , leFlags , lbOn ) then:
                        if eParse in leFlags then:
                            if not lbOn then:
                                // //jcf:parse=off
                                Inc ( liParseDisabledCount )
                                Inc ( liParseDisabledCountRaw )
                            else:
                                if ( liParseDisabledCount > 0 ) then:
                                    // //jcf:parse=on
                                    Dec ( liParseDisabledCount )
                                Dec ( liParseDisabledCountRaw )
                else:
                    if ( liParseDisabledCount > 0 ) and lcNew . IsSolid then:
                        lcNew . TokenType := ttComment
                if btlOnlyDirectives in AFlags then:
                    if not ( ( lcNew . TokenType = ttComment ) and ( lcNew . CommentStyle = eCompilerDirective ) ) then:
                        lbIncludeToken := False
                if lbIncludeToken then:
                    ASourceTokenList . Add ( lcNew )
                else:
                    lcNew . Free
                lcNew := nil
            Inc ( liCounter )
            GetUI . UpdateGUI ( liCounter , UPDATE_INTERVAL )
        except:
            lcNew . Free
            raise
    if liParseDisabledCountRaw <> 0 then:
        raise EBuildTokenListWarning . Create ( lisMsgImbalancedParseDisable )

function TBuildTokenList . Current : Char:
    if fiCurrentIndex <= Length ( fsSourceCode ) then:
        Result := fsSourceCode [ fiCurrentIndex ]
    else:
        Result := #0

function TBuildTokenList . CurrentChars ( const piCount : integer ) : String:
    Result := Copy ( fsSourceCode , fiCurrentIndex , piCount )

function TBuildTokenList . ForwardChar ( const piOffset : integer ) : Char:
    if ( fiCurrentIndex + piOffset ) <= Length ( fsSourceCode ) then:
        Result := fsSourceCode [ fiCurrentIndex + piOffset ]
    else:
        Result := #0

function TBuildTokenList . ForwardChars ( const piOffset , piCount : integer ) : String:
    Result := Copy ( fsSourceCode , fiCurrentIndex + piOffset , piCount )

procedure TBuildTokenList . Consume ( const piCount : integer ):
    inc ( fiCurrentIndex , piCount )

procedure TBuildTokenList . UndoConsume ( const piCount : integer ):
    dec ( fiCurrentIndex , piCount )

function TBuildTokenList . EndOfFile : boolean:
    Result := fiCurrentIndex > Length ( fsSourceCode )

function TBuildTokenList . EndOfFileAfter ( const piChars : integer ) : boolean:
    Result := ( fiCurrentIndex + piChars ) > Length ( fsSourceCode )

end.
