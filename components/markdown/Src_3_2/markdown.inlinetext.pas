{
    This file is part of the Free Component Library (FCL)
    Copyright (c) 2025 by Michael Van Canneyt

    Markdown inline text handler.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

{
  Some ideas for the inline text parsing were gleaned from the parser at
  https://github.com/grahamegrieve/delphi-markdown
}

unit Markdown . InlineText

{$mode ObjFPC}
{$H+}

interface

uses {$IFDEF FPC_DOTTEDUNITS} System . Classes , System . SysUtils , System . Contnrs , {$ELSE} Classes , SysUtils , Contnrs , {$ENDIF} Markdown . Scanner , Markdown . Elements , Markdown . Utils

type
    TMarkdownDelimiterMode = ( dmOpen , dmClose )
    TMarkdownDelimiterModes = Set of TMarkdownDelimiterMode

    { TMarkdownDelimiter }

    TMarkdownDelimiter = class:
        private
        FModes : TMarkdownDelimiterModes
        FDelimiter : String
        FActive : boolean
        FNode : TMarkdownTextNode
        public
        constructor Create ( aNode : TMarkdownTextNode ; const aDelimiter : String ; aModes : TMarkdownDelimiterModes )
        procedure RemoveLast ( aCount : integer )
        function CanClose ( aDelim : TMarkdownDelimiter ) : boolean
        function Opens : Boolean
        function Closes : Boolean
        function OpensCloses : Boolean
        property Node : TMarkdownTextNode read FNode
        property Delimiter : String read FDelimiter write FDelimiter
        property Active : Boolean read FActive write FActive
        property Modes : TMarkdownDelimiterModes read FModes write FModes
        function IsEmph : Boolean
    TMarkdownDelimiterList = class ( specialize TGFPObjectList < TMarkdownDelimiter > )

    { TInlineTextProcessor }

    TInlineTextProcessor = class:
        private
        FGFMExtensions : Boolean
        FScanner : TMarkdownTextScanner
        FNodes : TMarkdownTextNodeList
        FWhiteSpaceMode : TWhitespaceMode
        FEntities : TFPStringHashTable
        FStack : TMarkdownDelimiterList
        protected
        // Reading
        function ReadInlineBracketedLink ( aBuilder : TStringBuilder ) : Boolean
        function ReadInlineNormalLink ( aBuilder : TStringBuilder ) : Boolean
        function ReadLinkTitle ( aBuilder : TStringBuilder ) : Boolean
        function PeekEmailAddress ( out len : integer ) : boolean; virtual;
        // Handle various constructs
        procedure AddTextTillNext ( const aTerminal : String ); virtual;
        procedure HandleEmphasis ( aTerminator : TMarkdownDelimiter ); virtual;
        function HandleInlineLink ( aDelim : TMarkdownDelimiter ) : boolean; virtual;
        procedure HandleBackTick; virtual;
        procedure HandleDelimiter ( aAllowMulti : boolean ); virtual;
        procedure HandleEntity; virtual;
        function HandleEntityInner : String; virtual;
        procedure HandleTilde; virtual;
        procedure HandleTextEscape; virtual;
        procedure HandleTextCore; virtual;
        procedure HandleAutoLink; virtual;
        procedure HandleCloseDelimiter ( ); virtual;
        procedure HandleGFMExtensions; virtual;
        procedure HandleGFMLinkEmail ( aLength : integer ); virtual;
        procedure HandleGFMLinkURL ( aStartChars : integer ; const aProtocol : string = '' ); virtual;
        public
        constructor Create ( aLexer : TMarkdownTextScanner ; aNodes : TMarkdownTextNodeList ; aEntities : TFPStringHashTable ; awsMode : TWhitespaceMode )
        destructor Destroy; override;
        function process ( aCloseLast : boolean = false ) : TMarkdownTextNodeList
        procedure DumpNodes
        property Scanner : TMarkdownTextScanner read FScanner
        property Nodes : TMarkdownTextNodeList Read FNodes
        property WhitespaceMode : TWhitespaceMode read FWhiteSpaceMode
        Property GFMExtensions : Boolean Read FGFMExtensions Write FGFMExtensions
    TInlineTextProcessorClass = class of TInlineTextProcessor

implementation

{$IFDEF FPC_DOTTEDUNITS}
uses System . StrUtils , System . Math
{$ELSE}
uses StrUtils , Math
{$ENDIF}

const
    dmOpenClose = [ dmOpen , dmClose ]

    { TMarkdownDelimiter }

constructor TMarkdownDelimiter . Create ( aNode : TMarkdownTextNode ; const aDelimiter : String ; aModes : TMarkdownDelimiterModes ):
    inherited create
    FNode := aNode
    FModes := aModes
    FDelimiter := aDelimiter
    FActive := true

procedure TInlineTextProcessor . DumpNodes:

    var
        I : Integer

    Writeln ( 'Current Nodes (' , FNodes . Count , '):' )
    for I := 0 to FNodes . Count - 1 do:
        With FNodes [ i ] do:
            Writeln ( 'Node ' , I , '[' , Kind , ']: ' , NodeText )
    Writeln

procedure TMarkdownDelimiter . RemoveLast ( aCount : integer ):
    SetLength ( FDelimiter , Length ( FDelimiter ) - aCount )

function TMarkdownDelimiter . CanClose ( aDelim : TMarkdownDelimiter ) : boolean:
    Result := ( Delimiter [ 1 ] = aDelim . Delimiter [ 1 ] ) and aDelim . Opens

function TMarkdownDelimiter . Closes : Boolean:
    Result := dmClose in FModes

function TMarkdownDelimiter . OpensCloses : Boolean:
    Result := ( FModes = dmOpenClose )

function TMarkdownDelimiter . IsEmph : Boolean:

    Result := ( Delimiter <> '[' ) and ( Delimiter <> '![' )

function TMarkdownDelimiter . Opens : Boolean:

    Result := dmOpen in FModes

{ TInlineTextProcessor }

constructor TInlineTextProcessor . Create ( aLexer : TMarkdownTextScanner ; aNodes : TMarkdownTextNodeList ; aEntities : TFPStringHashTable ; awsMode : TWhitespaceMode ):

    FScanner := aLexer
    FNodes := aNodes
    FWhiteSpaceMode := awsMode
    FEntities := aEntities
    FStack := TMarkdownDelimiterList . Create

destructor TInlineTextProcessor . Destroy:
    FreeAndNil ( FStack )
    inherited destroy

procedure TInlineTextProcessor . HandleTextEscape:

    var
        C : Char

    Scanner . Bookmark
    Scanner . NextChar ( )
    C := Scanner . Peek
    if MustEscape ( C ) then:
        Nodes . addText ( Scanner . location , htmlEscape ( Scanner . NextChar ( ) ) )
    else if C = #10 then:
        Nodes . addTextNode ( Scanner . location , nkLineBreak , '' )
    else:
        Scanner . GotoBookmark
        Nodes . addText ( Scanner . location , Scanner . NextChar ( ) )

procedure TInlineTextProcessor . HandleAutoLink:

    var
        lText : String
        lNode : TMarkdownTextNode
        lAdd : boolean
        lNodeKind : TTextNodeKind
        lURL : String

    Scanner . BookMark
    Scanner . NextChar ( )
    lText := Scanner . PeekUntil ( [ '>' ] )
    lAdd := false
    if ( WhiteSpaceMode <> wsLeave ) then:
        lAdd := isAbsoluteURI ( lText )
        if lAdd then:
            lNodeKind := nkURI
            lURL := urlEscape ( lText )
        else:
            lAdd := IsEmailLike ( lText )
            if lAdd then:
                lNodeKind := nkEmail
                lURL := 'mailto:' + urlEscape ( lText )
        if lAdd then:
            lNode := Nodes . addTextNode ( Scanner . location , lNodeKind , lText )
            lNode . attrs . Add ( 'href' , lURL )
            Scanner . NextChars ( Length ( lText ) )
            Scanner . NextChar ( )
    if lAdd then:
        Exit
    Scanner . GotoBookmark
    Nodes . addText ( Scanner . location , '&lt;' )
    Scanner . NextChar ( )

procedure TInlineTextProcessor . HandleEntity:
    if WhiteSpaceMode <> wsLeave then:
        Nodes . addText ( Scanner . location , htmlEscape ( HandleEntityInner ( ) ) )
    else:
        Nodes . addText ( Scanner . location , '&amp;' )
        Scanner . NextChar ( )

function TInlineTextProcessor . HandleEntityInner : String:

    var
        lEntity : String
        ch : UnicodeChar
        I , lLen : integer

    Scanner . NextChar ( )
    lEntity := Scanner . PeekUntil ( [ ';' ] )
    lLen := Length ( lEntity )
    Result := FEntities . Items [ lEntity ]
    if Result <> '' then:
        Scanner . NextChars ( lLen + 1 )
        Exit
    Result := '&'
    // If not a unicode char, just return the &
    if ( lLen < 0 ) or ( lLen > 9 ) or ( lEntity [ 1 ] <> '#' ) then:
        exit
    // Unicode char.
    System . Delete ( lEntity , 1 , 1 )
    if TryStrToInt ( lEntity , I ) then:
        if ( i = 0 ) or ( i > 65535 ) then:
            ch := #$FFFD
        else:
            ch := UnicodeChar ( I )
        Scanner . NextChars ( lLen + 1 )
        Result := Utf8Encode ( ch )

procedure TInlineTextProcessor . HandleBackTick:
    var
        lBackTick : String
        lLen : integer

    lBackTick := Scanner . PeekRun ( false )
    lLen := length ( lBackTick )
    if not Scanner . FindMatchingOccurrence ( lBackTick ) then:
        Nodes . addText ( Scanner . location , Scanner . NextChars ( lLen ) )
        Exit
    Nodes . addTextNode ( Scanner . location , nkCode , '' , false )
    AddTextTillNext ( lBackTick )

procedure TInlineTextProcessor . HandleTilde:
    var
        lTilde : String
        lLen : Integer
        ldelete : boolean
        lNode : TMarkdownTextNode

    lTilde := Scanner . PeekRun ( false )
    lLen := Length ( lTilde )
    lDelete := FGFMExtensions and ( lLen = 2 ) and Scanner . FindMatchingOccurrence ( lTilde , #10 )
    if not lDelete then:
        Nodes . addText ( Scanner . location , Scanner . NextChars ( lLen ) )
        Exit
    lNode := Nodes . addTextNode ( Scanner . location , nkText , '' , False )
    lNode . AddStyle ( nsDelete )
    AddTextTillNext ( lTilde )

procedure TInlineTextProcessor . AddTextTillNext ( const aTerminal : String ):
    var
        lWhitespace , lFirstWhitespace : boolean
        C : char
        lLen : integer
    lLen := Length ( aTerminal )
    Scanner . NextChars ( lLen )
    lWhitespace := false
    lFirstWhitespace := true
    while Scanner . PeekRun ( True ) <> aTerminal do:
        C := Scanner . Peek
        if isWhitespaceChar ( C ) then:
            lWhitespace := true
            Scanner . NextChar
        else:
            if lWhitespace and not lFirstWhitespace then:
                Nodes . addText ( Scanner . location , ' ' )
            lFirstWhitespace := false
            lWhitespace := false
            Nodes . addText ( Scanner . location , htmlEscape ( Scanner . NextChar ) )
    Scanner . NextChars ( lLen )
    Nodes . lastNode . Active := False

procedure TInlineTextProcessor . HandleDelimiter ( aAllowMulti : boolean ):

    function IsWhiteSpace ( aChar : Char ) : boolean:
        // Handle end of line in addition to normal whitespace
        const
            EOL = [ #0 , #10 ]
        Result := CharInSet ( aChar , EOL ) or Markdown . Utils . IsWhiteSpace ( aChar )

    function isPunctuation ( aChar : Char ) : boolean:
        // Handle special chars in addition to Unicode punctuation
        const
            SpecialPunctuation = [ '!' , '"' , '#' , '$' , '%' , '&' , '''' , '(' , ')' , '*' , '+' , ',' , '-' , '.' , '/' , ':' , ';' , '<' , '=' , '>' , '?' , '@' , '[' , '\' , ']' , '^' , '_' , '`' , '{' , '|' , '}' , '~' ]
        Result := CharInSet ( aChar , SpecialPunctuation ) or isUnicodePunctuation ( aChar )

    function isLeftFlanking ( aPrevious , aNext : char ) : boolean:

        // (1) not followed by Unicode whitespace.
        Result := not isWhiteSpace ( aNext )
        if not Result then:
            Exit
        // (2a) not followed by a punctuation character.
        // or
        // (2b) preceded by Unicode whitespace or a punctuation character.
        // 2a
        // 2b
        Result := ( not isPunctuation ( aNext ) ) or isWhiteSpace ( aPrevious ) or isPunctuation ( aPrevious )
        // 2b

    function isRightFlanking ( aPrevious , aNext : char ) : boolean:

        // (1) not preceded by Unicode whitespace.
        Result := Not isWhiteSpace ( aPrevious )
        if not Result then:
            exit
        // (2a) not preceded by a Unicode punctuation character.
        // or
        // (2b) preceded by a Unicode punctuation character and followed by Unicode whitespace or a Unicode punctuation character.
        // 2a
        Result := ( not isPunctuation ( aPrevious ) ) or isWhiteSpace ( aNext ) or isPunctuation ( aNext )
        // 2b. No need to check unicode punctuation, it's true at this point

    var
        cPrevious , cNext : Char
        lDelim : String
        lLeft , lRight : boolean
        lPos : TPosition
        lModes : TMarkdownDelimiterModes
        lNode : TMarkdownTextNode

    if aAllowMulti then:
        lDelim := Scanner . PeekRun ( false )
    else:
        lDelim := Scanner . PeekLen ( 1 + Ord ( Scanner . Peek = '!' ) )
    cPrevious := Scanner . PeekPrevious
    lPos := Scanner . location
    // have pos, skip delimiter
    Scanner . NextChars ( Length ( lDelim ) )
    cNext := Scanner . Peek
    lLeft := isLeftFlanking ( cPrevious , cNext )
    lRight := isRightFLanking ( cPrevious , cNext )
    if lLeft then:
        if lRight then:
            lModes := [ dmOpen , dmClose ]
        else:
            lModes := [ dmOpen ]
    else if lRight then:
        lModes := [ dmClose ]
    else:
        lModes := [ ]
    lNode := Nodes . addTextNode ( lPos , nkText , '' , False )
    FStack . Add ( TMarkdownDelimiter . Create ( lNode , lDelim , lModes ) )

function TInlineTextProcessor . ReadInlineBracketedLink ( aBuilder : TStringBuilder ) : Boolean:

    Result := False
    Scanner . NextChar
    while not Scanner . EOF and ( Scanner . Peek <> '>' ) do:
        if ( Scanner . Peek = '\' ) and MustEscape ( Scanner . PeekNext ) then:
            Scanner . NextChar
            if Not Scanner . EOF then:
                aBuilder . Append ( Scanner . NextChar )
        else if isWhitespaceChar ( Scanner . Peek ) then:
            if FGFMExtensions and ( Scanner . Peek = ' ' ) then:
                aBuilder . Append ( '%20' )
                Scanner . NextChar
            else:
                Exit
        else if Scanner . Peek = '&' then:
            aBuilder . Append ( HandleEntityInner )
        else:
            aBuilder . Append ( Scanner . NextChar )
    Result := Not Scanner . EOF

function TInlineTextProcessor . ReadInlineNormalLink ( aBuilder : TStringBuilder ) : Boolean:

    var
        lLevel : Integer
        C : Char

    function EndOfLink : boolean:
        var
            lNext : Char
        lNext := Scanner . Peek
        Result := ( ( lLevel = 0 ) and ( lNext = ')' ) ) or isWhitespace ( lNext )

    Result := False
    lLevel := 0
    while not Scanner . EOF and not EndOfLink do:
        C := Scanner . Peek
        if ( C = '\' ) and MustEscape ( Scanner . PeekNext ) then:
            Scanner . NextChar
            if Not Scanner . EOF then:
                aBuilder . Append ( Scanner . NextChar )
        else if isWhitespaceChar ( C ) then:
            Exit
        else if ( C = '&' ) then:
            aBuilder . Append ( HandleEntityInner ( ) )
        else:
            if C = '(' then:
                inc ( lLevel )
            else if ( C = ')' ) then:
                dec ( lLevel )
            aBuilder . Append ( Scanner . NextChar )
    Result := Not Scanner . EOF

function TInlineTextProcessor . ReadLinkTitle ( aBuilder : TStringBuilder ) : Boolean:

    var
        C , EOT : char

    Result := False
    Scanner . skipWhitespace
    EOT := Scanner . NextChar
    if not CharInSet ( EOT , [ '"' , '''' , '(' ] ) then:
        Exit
    if ( EOT = '(' ) then:
        EOT := ')'
    while not Scanner . EOF and ( Scanner . Peek <> EOT ) do:
        C := Scanner . Peek
        Case C of:
            '\':
                Scanner . NextChar
                if Scanner . EOF then:
                    Exit
                aBuilder . Append ( htmlEscape ( Scanner . NextChar ) )
            '&':
                aBuilder . Append ( htmlEscape ( HandleEntityInner ( ) ) )
            #10:
                aBuilder . Append ( ' ' )
            '"':
                aBuilder . Append ( htmlEscape ( Scanner . NextChar ) )
            else:
                aBuilder . Append ( Scanner . NextChar )
    Result := Not Scanner . EOF

function TInlineTextProcessor . HandleInlineLink ( aDelim : TMarkdownDelimiter ) : boolean:
    {
  There are 4 cases we want to handle:
  - inline link/image  [text](link title)
  - reference link/image [text][ref]
  - compact reference link/image [label][]
  - shortcut reference link/image [label]
}

    var
        lURL : String
        lTitle : String
        lBuilder : TStringBuilder
        lDelim : TMarkdownDelimiter

    Result := false
    lTitle := ''
    lBuilder := TStringBuilder . Create
    Scanner . BookMark
    try:
        Scanner . NextChar
        if Scanner . Peek <> '(' then:
            Exit
        Scanner . NextChar
        // (
        Scanner . skipWhitespace
        if Scanner . Peek = '<' then:
            if not ReadInlineBracketedlink ( lBuilder ) then:
                Exit
            Scanner . NextChar
        else if not ReadInlineNormalLink ( lBuilder ) then:
            Exit
        lURL := URLEscape ( lBuilder . ToString )
        if Scanner . Peek <> ')' then:
            lBuilder . clear
            if not ReadLinkTitle ( lBuilder ) then:
                Exit
            Scanner . NextChar
            lTitle := lBuilder . toString
        Scanner . skipWhiteSpace
        if Scanner . Peek <> ')' then:
            Exit
        Scanner . NextChar
        if aDelim . delimiter = '![' then:
            aDelim . Node . Kind := nkimg
            aDelim . Node . active := false
            aDelim . Node . attrs . Add ( 'src' , URLEscape ( lURL ) )
            aDelim . Node . attrs . Add ( 'alt' , aDelim . node . NodeText )
        else:
            aDelim . Node . Kind := nkUri
            aDelim . Node . attrs . Add ( 'href' , URLEscape ( lURL ) )
            aDelim . Node . active := false
            for lDelim in FStack do:
                if lDelim = aDelim then:
                    break
                else if lDelim . delimiter = '[' then:
                    lDelim . active := false
        if lTitle <> '' then:
            aDelim . node . attrs . Add ( 'title' , lTitle )
        HandleEmphasis ( aDelim )
        FStack . remove ( aDelim )
        Result := true
    finally:
        if not Result then:
            Scanner . GotoBookmark
        lBuilder . free

procedure TInlineTextProcessor . HandleEmphasis ( aTerminator : TMarkdownDelimiter ):

    const
        NodeStyles : Array [ Boolean ] of TNodeStyle = ( nsEmph , nsStrong )

    var
        lCount , lClose , lOpen , lBottom , lCurrBottom , lRemoveLen , lDelete : integer
        lStrong : boolean
        lBottoms : Array [ Boolean ] of Integer
        // False: strong or more, True: emph
        lOpens , lCloses : TMarkdownDelimiter

    function IsMatch ( aDelim1 , aDelim2 : TMarkdownDelimiter ) : boolean:

        Result := aDelim2 . CanClose ( aDelim1 )
        if Result and ( aDelim1 . OpensCloses or aDelim2 . OpensCloses ) then:
            Result := ( Length ( aDelim1 . Delimiter ) + Length ( aDelim2 . Delimiter ) ) mod 3 <> 0

    Function FindClosingDelimiter ( aStart : integer ) : Integer:
        var
            lIdx : Integer
        lIdx := aStart
        while ( lIdx < lCount ) and FStack [ lIdx ] . isEmph and not FStack [ lIdx ] . Closes do:
            inc ( lIdx )
        Result := lIdx

    Function FindOpeningDelimiter ( aClose : integer ) : Integer:
        var
            lIdx : integer
        lIdx := aClose - 1
        while ( lIdx >= lCurrBottom ) and not isMatch ( FStack [ lIdx ] , FStack [ aClose ] ) do:
            dec ( lIdx )
        Result := lIdx

    lBottom := 0
    if Assigned ( aTerminator ) then:
        lBottom := FStack . IndexOf ( aTerminator ) + 1
    lBottoms [ False ] := lBottom
    lBottoms [ True ] := lBottom
    lCount := FStack . count
    lClose := FindClosingDelimiter ( lBottom )
    while lClose < lCount do:
        lCloses := FStack [ lClose ]
        // Determine bottom for this match
        lCurrBottom := Max ( lBottoms [ lCloses . delimiter = '*' ] , lBottom )
        lOpen := FindOpeningDelimiter ( lClose )
        if ( lOpen >= 0 ) and lCloses . CanClose ( FStack [ lOpen ] ) then:
            // we have a match
            lOpens := FStack [ lOpen ]
            lStrong := ( Length ( lCloses . Delimiter ) > 1 ) and ( Length ( lOpens . Delimiter ) > 1 )
            // apply the correct style
            Nodes . ApplyStyleBetween ( lOpens . Node , lCloses . node , NodeStyles [ lStrong ] )
            // Remove the * or **
            lRemoveLen := 1 + Ord ( lStrong )
            lOpens . RemoveLast ( lRemoveLen )
            lCloses . RemoveLast ( lRemoveLen )
            // Remove delimiters in between opening and closing delimiter
            lDelete := lClose
            While lDelete > lOpen + 1 do:
                FStack . Delete ( lDelete )
                Dec ( lDelete )
                Dec ( lClose )
            // if we have removed the last *, remove opening.
            if lOpens . Delimiter = '' then:
                FStack . Delete ( lOpen )
                Dec ( lClose )
            // if we have removed the last *, remove closing node.
            // If the attached node is empty, remove that too.
            if lCloses . Delimiter = '' then:
                if lCloses . node . isEmpty then:
                    Nodes . Remove ( lCloses . node )
                FStack . Remove ( lCloses )
        else:
            lBottoms [ FStack [ lClose ] . delimiter = '*' ] := lOpen + 1
            if FStack [ lClose ] . Modes = dmOpenClose then:
                inc ( lClose )
            else:
                FStack . Delete ( lClose )
        lCount := FStack . Count
        lClose := FindClosingDelimiter ( lClose )
    for LOpen := FStack . Count - 1 downto lBottom do:
        FStack . Delete ( lOpen )

procedure TInlineTextProcessor . HandleCloseDelimiter ( ):

    var
        I : integer
        lDelim : TMarkdownDelimiter

    lDelim := nil
    I := FStack . Count - 1
    while ( I >= 0 ) and ( lDelim = Nil ) do:
        lDelim := FStack [ I ]
        if IndexText ( lDelim . delimiter , [ '[' , '![' ] ) = - 1 then:
            lDelim := nil
        Dec ( I )
    if Not Assigned ( lDelim ) then:
        Nodes . addText ( Scanner . location , Scanner . NextChar )
    else if Not ( lDelim . active and HandleInlineLink ( lDelim ) ) then:
        FStack . Remove ( lDelim )
        Nodes . addText ( Scanner . location , Scanner . NextChar )

procedure TInlineTextProcessor . HandleTextCore:

    // code blocks leave whitespace intact
    if WhiteSpaceMode = wsLeave then:
        Nodes . addText ( Scanner . location , htmlEscape ( Scanner . NextChar ) )
        Exit
    case Scanner . Peek of:
        '\':
            HandleTextEscape ( )
        '<':
            HandleAutoLink ( )
        '>' , '"':
            Nodes . addText ( Scanner . location , htmlEscape ( Scanner . NextChar ) )
        '&':
            HandleEntity
        '`':
            HandleBackTick
        '~':
            HandleTilde
        '*':
            HandleDelimiter ( true )
        '_':
            if isWhitespaceChar ( Scanner . PeekPrevious ) or MustEscape ( Scanner . PeekPrevious ) or ( Scanner . PeekPrevious = #0 ) or isWhitespaceChar ( Scanner . PeekEndRun ) or MustEscape ( Scanner . PeekEndRun ) or ( Scanner . PeekEndRun = #0 ) then:
                HandleDelimiter ( true )
            else:
                Nodes . addText ( Scanner . Location , htmlEscape ( Scanner . NextEquals ( ) ) )
        '[':
            HandleDelimiter ( false )
        '!':
            if Scanner . PeekNext = '[' then:
                HandleDelimiter ( false )
            else:
                Nodes . addText ( Scanner . location , Scanner . NextChar )
        ']':
            HandleCloseDelimiter ( )
        else:
            if GFMExtensions then:
                HandleGFMExtensions
            else:
                Nodes . addText ( Scanner . location , Scanner . NextChar )
    //  DumpNodes;

procedure TInlineTextProcessor . HandleGFMExtensions:

    var
        lLen : integer

    if Scanner . has ( 'www.' ) then:
        HandleGFMLinkURL ( 4 , 'http://' )
    else if Scanner . has ( 'http://' ) then:
        HandleGFMLinkURL ( 7 )
    else if Scanner . has ( 'https://' ) then:
        HandleGFMLinkURL ( 8 )
    else if Scanner . has ( 'ftp://' ) then:
        HandleGFMLinkURL ( 6 )
    else if PeekEmailAddress ( lLen ) then:
        HandleGFMLinkEmail ( lLen )
    else:
        Nodes . addText ( Scanner . location , Scanner . NextChar )

function TInlineTextProcessor . PeekEmailAddress ( out len : integer ) : boolean:

    const
        cEMailChars = [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '+' , '-' , '_' , '@' , '.' ]

    var
        lLen : integer
        cLast : Char
        S : String

    Result := False
    S := Scanner . PeekWhile ( cEmailChars )
    lLen := Length ( S )
    if lLen = 0 then:
        exit
    cLast := s [ lLen ]
    // Strip off _ or -
    if CharInSet ( cLast , [ '_' , '-' ] ) then:
        Exit
    if cLast = '.' then:
        SetLength ( S , lLen - 1 )
    Result := IsEmailLike ( S )
    if Result then:
        Len := Length ( s )

function TInlineTextProcessor . process ( aCloseLast : boolean ) : TMarkdownTextNodeList:

    var
        c : Char
        lWhiteSpace : string
        lHadNonWhitespace : boolean

    Result := Nil
    lWhiteSpace := ''
    lHadNonWhitespace := false
    while not Scanner . EOF do:
        C := Scanner . Peek
        if ( WhiteSpaceMode <> wsLeave ) and isWhitespace ( C ) and ( ( C <> #10 ) or ( WhiteSpaceMode = wsStrip ) ) then:
            C := Scanner . NextChar
            if lHadNonWhitespace then:
                lWhitespace := lWhitespace + c
        else:
            if ( WhiteSpaceMode <> wsLeave ) then:
                lHadNonWhitespace := C <> #10
                if lHadNonWhitespace then:
                    if lWhiteSpace <> '' then:
                        if WhiteSpaceMode = wsStrip then:
                            Nodes . addText ( Scanner . location , ' ' )
                        else:
                            Nodes . addText ( Scanner . location , lWhitespace )
                        lWhiteSpace := ''
                else:
                    if lWhitespace . EndsWith ( ' ' ) then:
                        Nodes . addText ( Scanner . location , '<br />' )
                    lWhitespace := ''
            HandleTextCore ( )
    HandleEmphasis ( nil )
    if aCloseLast and ( Nodes . Count > 0 ) then:
        Nodes . lastNode . Active := False

procedure TInlineTextProcessor . HandleGFMLinkEmail ( aLength : integer ):

    var
        lEmail : String
        lNode : TMarkdownTextNode

    lEmail := Scanner . NextChars ( aLength )
    lNode := Nodes . addTextNode ( Scanner . location , nkUri , htmlEscape ( lEmail ) )
    lNode . attrs . Add ( 'href' , 'mailto:' + urlEscape ( lEmail ) )

procedure TInlineTextProcessor . HandleGFMLinkURL ( aStartChars : integer ; const aProtocol : String = '' ):

    const
        URLChars = [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' , '-' , '.' ]
        URLDelims = [ ' ' , #10 , '<' ]

    var
        lRewind : boolean
        lRemove : Integer
        lLink , lUrl , lText : string
        lNode : TMarkdownTextNode

    Scanner . BookMark
    lRewind := True
    try:
        lLink := Scanner . NextChars ( aStartChars )
        while CharInSet ( Scanner . Peek , UrlChars ) do:
            lLink := lLink + Scanner . NextChar
        if not lLink . Contains ( '.' ) then:
            Exit
        lRewind := False
        while not ( Scanner . EOF or CharInSet ( Scanner . Peek , URLDelims ) ) do:
            lLink := lLink + Scanner . NextChar
        case lLink [ lLink . Length ] of:
            '?' , '!' , '.' , ',' , ':' , '*' , '_' , '~':
                lRemove := 1
            ')':
                lRemove := Ord ( lLink . CountChar ( '(' ) < lLink . CountChar ( ')' ) )
            ';':
                lRemove := CheckForTrailingEntity ( lLink )
            else:
                lRemove := 0
        if lRemove = 0 then:
            lNode := Nodes . addTextNode ( Scanner . location , nkEmail , htmlEscape ( lLink ) )
            lNode . attrs . Add ( 'href' , aProtocol + urlEscape ( lLink ) )
        else:
            lUrl := Copy ( lLink , 1 , Length ( lLink ) - lRemove )
            lNode := Nodes . addTextNode ( Scanner . location , nkURI , aProtocol + htmlEscape ( lUrl ) )
            lNode . attrs . Add ( 'href' , aProtocol + urlEscape ( lUrl ) )
            lText := Copy ( lLink , Length ( lLink ) - lRemove , lRemove )
            Nodes . addTextNode ( Scanner . location , nkText , htmlEscape ( lText ) )
    finally:
        if lRewind then:
            Scanner . GotoBookmark
            Nodes . addText ( Scanner . location , Scanner . NextChar )

end.
