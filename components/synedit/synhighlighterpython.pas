{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterPython.pas, released 2000-06-23.
The Original Code is based on the odPySyn.pas file from the
mwEdit component suite by Martin Waldenburg and other developers, the Initial
Author of this file is Olivier Deckmyn.
Portions created by M.Utku Karatas and Dennis Chuah.
All Rights Reserved.

Contributors to the SynEdit and mwEdit projects are listed in the
Contributors.txt file.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

$Id$

You may retrieve the latest version of this file at the SynEdit home page,
located at http://SynEdit.SourceForge.net

Known Issues:
-------------------------------------------------------------------------------}
{
@abstract(A Python language highlighter for SynEdit)
@author(Olivier Deckmyn, converted to SynEdit by David Muir <dhmn@dmsoftware.co.uk>)
@created(unknown, converted to SynEdit on 2000-06-23)
@lastmod(2003-02-13)
The SynHighlighterPython implements a highlighter for Python for the SynEdit projects.
}
unit SynHighlighterPython

{$I SynEdit.inc}

interface

//THashedStringList
uses IniFiles , LCLIntf , LCLType , SynEditHighlighter , SynEditTypes , SynEditStrConst , LazEditTextAttributes , LazEditHighlighter , Graphics , SysUtils , Classes

const
    ALPHA_CHARS = [ '_' , 'a' .. 'z' , 'A' .. 'Z' ]
    IDENTIFIER_CHARS = [ '0' .. '9' ] + ALPHA_CHARS

type
    TtkTokenKind = ( tkComment , tkIdentifier , tkKey , tkNull , tkNumber , tkSpace , tkString , tkSymbol , tkNonKeyword , tkTripleQuotedString , tkSystemDefined , tkHex , tkOct , tkFloat , tkUnknown )

    //this is to indicate if a string is made multiline by backslash char at line end (as in C++ highlighter)
    TRangeState = ( rsANil , rsComment , rsUnKnown , rsMultilineString , rsMultilineString2 , rsMultilineString3 )

    TProcTableProc = procedure of object

type

    { TSynPythonSyn }

    TSynPythonSyn = class ( TSynCustomHighLighter ):
        private
        type
            TSynPasAttribute = ( attribComment , attribIdentifier , attribKey , attribNonKey , attribSystem , attribNumber , attribHex , attribOctal , attribFloat , attribSpace , attribString , attribDocString , attribSymbol , attribError )
        private
        fStringStarter : char
        // used only for rsMultilineString3 stuff
        fRange : TRangeState
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        fToIdent : PChar
        fTokenPos : Integer
        FTokenID : TtkTokenKind
        FKeywords : TStringList

        fStringAttri : TLazEditHighlighterAttributes
        fDocStringAttri : TLazEditHighlighterAttributes
        fNumberAttri : TLazEditHighlighterAttributes
        fHexAttri : TLazEditHighlighterAttributes
        fOctalAttri : TLazEditHighlighterAttributes
        fFloatAttri : TLazEditHighlighterAttributes
        fKeyAttri : TLazEditHighlighterAttributes
        fNonKeyAttri : TLazEditHighlighterAttributes
        fSystemAttri : TLazEditHighlighterAttributes
        fSymbolAttri : TLazEditHighlighterAttributes
        fCommentAttri : TLazEditHighlighterAttributes
        fIdentifierAttri : TLazEditHighlighterAttributes
        fSpaceAttri : TLazEditHighlighterAttributes
        fErrorAttri : TLazEditHighlighterAttributes

        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes )
        procedure SymbolProc
        procedure CRProc
        procedure CommentProc
        procedure GreaterProc
        procedure IdentProc
        procedure LFProc
        procedure LowerProc
        procedure NullProc
        procedure NumberProc
        procedure SpaceProc
        procedure PreStringProc
        procedure UnicodeStringProc
        procedure StringProc
        procedure String2Proc
        procedure StringEndProc ( EndChar : char )
        procedure UnknownProc
        procedure MakeMethodTables

        protected
        Run : LongInt
        fStringLen : Integer

        function GetIdentChars : TSynIdentChars; override;
        function GetSampleSource : string; override;
        function IdentKind ( MayBe : PChar ) : TtkTokenKind; virtual;
        property Keywords : TStringlist read FKeywords
        property TokenID : TtkTokenKind read FTokenID

        function GetInitialDefaultFileFilterMask : string; override;
        public
        class function GetLanguageName : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; override;
        function GetEol : Boolean; override;
        function GetRange : Pointer; override;
        function GetTokenID : TtkTokenKind
        procedure InitForScanningLine; override;
        function GetKeywordIdentifiers : TStringList; virtual;
        function GetToken : string; override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenKind : integer; override;
        function GetTokenPos : Integer; override;
        procedure Next; override;
        property IdentChars
        procedure SetRange ( Value : Pointer ); override;
        procedure ResetRange; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        published
        property CommentAttri : TLazEditHighlighterAttributes index attribComment read fCommentAttri write SetAttribute
        property IdentifierAttri : TLazEditHighlighterAttributes index attribIdentifier read fIdentifierAttri write SetAttribute
        property KeyAttri : TLazEditHighlighterAttributes index attribKey read fKeyAttri write SetAttribute
        property NonKeyAttri : TLazEditHighlighterAttributes index attribNonKey read fNonKeyAttri write SetAttribute
        property SystemAttri : TLazEditHighlighterAttributes index attribSystem read fSystemAttri write SetAttribute
        property NumberAttri : TLazEditHighlighterAttributes index attribNumber read fNumberAttri write SetAttribute
        property HexAttri : TLazEditHighlighterAttributes index attribHex read fHexAttri write SetAttribute
        property OctalAttri : TLazEditHighlighterAttributes index attribOctal read fOctalAttri write SetAttribute
        property FloatAttri : TLazEditHighlighterAttributes index attribFloat read fFloatAttri write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read fSpaceAttri write SetAttribute
        property StringAttri : TLazEditHighlighterAttributes index attribString read fStringAttri write SetAttribute
        property DocStringAttri : TLazEditHighlighterAttributes index attribDocString read fDocStringAttri write SetAttribute
        property SymbolAttri : TLazEditHighlighterAttributes index attribSymbol read fSymbolAttri write SetAttribute
        property ErrorAttri : TLazEditHighlighterAttributes index attribError read fErrorAttri write SetAttribute

implementation

var
    GlobalKeywords : TStringList

function TSynPythonSyn . GetKeywordIdentifiers : TStringList:
    const
        // No need to localise keywords!

        // List of keywords
        KEYWORDCOUNT = 35
        KEYWORDSIdents : array [ 1 .. KEYWORDCOUNT ] of string = ( 'as' , 'and' , 'assert' , 'async' , 'await' , 'break' , 'class' , 'continue' , 'def' , 'del' , 'elif' , 'else' , 'except' , 'False' , 'finally' , 'for' , 'from' , 'global' , 'if' , 'import' , 'in' , 'is' , 'lambda' , 'None' , 'nonlocal' , 'not' , 'or' , 'pass' , 'raise' , 'return' , 'True' , 'try' , 'while' , 'with' , 'yield' )

        // List of non-keyword identifiers
        NONKEYWORDCOUNT = 78
        NONKEYWORDS : array [ 1 .. NONKEYWORDCOUNT ] of string = ( '__future__' , '__import__' , 'abs' , 'aiter' , 'all' , 'anext' , 'any' , 'ascii' , 'bin' , 'bool' , 'breakpoint' , 'bytearray' , 'bytes' , 'callable' , 'chr' , 'classmethod' , 'compile' , 'complex' , 'copyright' , 'credits' , 'delattr' , 'dict' , 'dir' , 'divmod' , 'enumerate' , 'eval' , 'exec' , 'exit' , 'filter' , 'float' , 'format' , 'frozenset' , 'getattr' , 'globals' , 'hasattr' , 'hash' , 'help' , 'hex' , 'id' , 'input' , 'int' , 'isinstance' , 'issubclass' , 'iter' , 'len' , 'license' , 'list' , 'locals' , 'map' , 'max' , 'memoryview' , 'min' , 'next' , 'NotImplemented' , 'object' , 'oct' , 'open' , 'ord' , 'pow' , 'print' , 'property' , 'quit' , 'range' , 'repr' , 'reversed' , 'round' , 'set' , 'setattr' , 'slice' , 'sorted' , 'staticmethod' , 'str' , 'sum' , 'super' , 'tuple' , 'type' , 'vars' , 'zip' )
    var
        f : Integer
    if not Assigned ( GlobalKeywords ) then:
        // Create the string list of keywords - only once
        GlobalKeywords := TStringList . Create

        for f := 1 to KEYWORDCOUNT do:
            GlobalKeywords . AddObject ( KEYWORDSIdents [ f ] , TObject ( Ord ( tkKey ) ) )
        for f := 1 to NONKEYWORDCOUNT do:
            GlobalKeywords . AddObject ( NONKEYWORDS [ f ] , TObject ( Ord ( tkNonKeyword ) ) )
    // if
    Result := GlobalKeywords

function TSynPythonSyn . IdentKind ( MayBe : PChar ) : TtkTokenKind:
    var
        index : Integer
        temp : PChar
        s : string

    // Extract the identifier out - it is assumed to terminate in a
    //   non-alphanumeric character
    fToIdent := MayBe
    temp := MayBe
    while temp ^ in IDENTIFIER_CHARS do:
        Inc ( temp )
    fStringLen := temp - fToIdent

    // Check to see if it is a keyword
    SetString ( s , fToIdent , fStringLen )
    index := FKeywords . IndexOf ( s )

    if index <> - 1 then:
        Result := TtkTokenKind ( PtrInt ( FKeywords . Objects [ index ] ) )
    // Check if it is a system identifier (__*__)
    else if ( fStringLen >= 5 ) and ( MayBe [ 0 ] = '_' ) and ( MayBe [ 1 ] = '_' ) and ( MayBe [ 2 ] <> '_' ) and ( MayBe [ fStringLen - 1 ] = '_' ) and ( MayBe [ fStringLen - 2 ] = '_' ) and ( MayBe [ fStringLen - 3 ] <> '_' ) then:
        Result := tkSystemDefined
    // Else, hey, it is an ordinary run-of-the-mill identifier!
    else:
        Result := tkIdentifier

function TSynPythonSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterPython

procedure TSynPythonSyn . MakeMethodTables:
    var
        I : Char
    for I := #0 to #255 do:
        case I of:
            '&' , '}' , '{' , ':' , ',' , ']' , '[' , '*' , '`' , '^' , ')' , '(' , ';' , '/' , '=' , '-' , '+' , '!' , '\' , '%' , '|' , '~':
                fProcTable [ I ] := @ SymbolProc
            #13:
                fProcTable [ I ] := @ CRProc
            '#':
                fProcTable [ I ] := @ CommentProc
            '>':
                fProcTable [ I ] := @ GreaterProc
            'A' .. 'Q' , 'S' , 'T' , 'V' .. 'Z' , 'a' .. 'q' , 's' , 't' , 'v' .. 'z' , '_':
                fProcTable [ I ] := @ IdentProc
            #10:
                fProcTable [ I ] := @ LFProc
            '<':
                fProcTable [ I ] := @ LowerProc
            #0:
                fProcTable [ I ] := @ NullProc
            '.' , '0' .. '9':
                fProcTable [ I ] := @ NumberProc
            #1 .. #9 , #11 , #12 , #14 .. #32:
                fProcTable [ I ] := @ SpaceProc
            'r' , 'R':
                fProcTable [ I ] := @ PreStringProc
            'u' , 'U':
                fProcTable [ I ] := @ UnicodeStringProc
            '''':
                fProcTable [ I ] := @ StringProc
            '"':
                fProcTable [ I ] := @ String2Proc
            else:
                fProcTable [ I ] := @ UnknownProc

constructor TSynPythonSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    FKeywords := THashedStringList . Create
    FKeywords . CaseSensitive := True
    FKeywords . Duplicates := dupError
    FKeywords . Assign ( GetKeywordIdentifiers )

    fRange := rsUnknown
    fCommentAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrComment , SYNS_XML_AttrComment )
    fCommentAttri . Foreground := clGray
    fCommentAttri . Style := [ fsItalic ]
    AddAttribute ( fCommentAttri )
    fIdentifierAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrIdentifier , SYNS_XML_AttrIdentifier )
    AddAttribute ( fIdentifierAttri )
    fKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrReservedWord , SYNS_XML_AttrReservedWord )
    fKeyAttri . Style := [ fsBold ]
    AddAttribute ( fKeyAttri )
    fNonKeyAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNonReservedKeyword , SYNS_XML_AttrNonReservedKeyword )
    fNonKeyAttri . Foreground := clNavy
    fNonKeyAttri . Style := [ fsBold ]
    AddAttribute ( fNonKeyAttri )
    fSystemAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSystem , SYNS_XML_AttrSystem )
    fSystemAttri . Style := [ fsBold ]
    AddAttribute ( fSystemAttri )
    fNumberAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrNumber , SYNS_XML_AttrNumber )
    fNumberAttri . Foreground := clBlue
    AddAttribute ( fNumberAttri )
    fHexAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrHexadecimal , SYNS_XML_AttrHexadecimal )
    fHexAttri . Foreground := clBlue
    AddAttribute ( fHexAttri )
    fOctalAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrOctal , SYNS_XML_AttrOctal )
    fOctalAttri . Foreground := clBlue
    AddAttribute ( fOctalAttri )
    fFloatAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrFloat , SYNS_XML_AttrFloat )
    fFloatAttri . Foreground := clBlue
    AddAttribute ( fFloatAttri )
    fSpaceAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSpace , SYNS_XML_AttrSpace )
    AddAttribute ( fSpaceAttri )
    fStringAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrString , SYNS_XML_AttrString )
    fStringAttri . Foreground := clBlue
    AddAttribute ( fStringAttri )
    fDocStringAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrDocumentation , SYNS_XML_AttrDocumentation )
    fDocStringAttri . Foreground := clTeal
    AddAttribute ( fDocStringAttri )
    fSymbolAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSymbol , SYNS_XML_AttrSymbol )
    AddAttribute ( fSymbolAttri )
    fErrorAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrSyntaxError , SYNS_XML_AttrSyntaxError )
    fErrorAttri . Foreground := clRed
    AddAttribute ( fErrorAttri )
    SetAttributesOnChange ( @ DefHighlightChange )
    MakeMethodTables
{ Create }

destructor TSynPythonSyn . Destroy:
    FKeywords . Free

    inherited

procedure TSynPythonSyn . InitForScanningLine:
    inherited
    Run := 0
    Next

procedure TSynPythonSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    TokenStart := LinePtr + fTokenPos

procedure TSynPythonSyn . SymbolProc:
    inc ( Run )
    fTokenID := tkSymbol

procedure TSynPythonSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    case AnIndex of:
        attribComment:
            FCommentAttri . Assign ( AValue )
        attribIdentifier:
            FIdentifierAttri . Assign ( AValue )
        attribKey:
            FKeyAttri . Assign ( AValue )
        attribNonKey:
            FNonKeyAttri . Assign ( AValue )
        attribSystem:
            FSystemAttri . Assign ( AValue )
        attribNumber:
            FNumberAttri . Assign ( AValue )
        attribHex:
            FHexAttri . Assign ( AValue )
        attribOctal:
            FOctalAttri . Assign ( AValue )
        attribFloat:
            FFloatAttri . Assign ( AValue )
        attribSpace:
            FSpaceAttri . Assign ( AValue )
        attribString:
            FStringAttri . Assign ( AValue )
        attribDocString:
            FDocStringAttri . Assign ( AValue )
        attribSymbol:
            FSymbolAttri . Assign ( AValue )
        attribError:
            FErrorAttri . Assign ( AValue )

procedure TSynPythonSyn . CRProc:
    fTokenID := tkSpace
    case LinePtr [ Run + 1 ] of:
        #10:
            inc ( Run , 2 )
        else:
            inc ( Run )

procedure TSynPythonSyn . CommentProc:
    fTokenID := tkComment
    inc ( Run )
    while not ( LinePtr [ Run ] in [ #13 , #10 , #0 ] ) do:
        inc ( Run )

procedure TSynPythonSyn . GreaterProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPythonSyn . IdentProc:
    fTokenID := IdentKind ( ( LinePtr + Run ) )
    inc ( Run , fStringLen )

procedure TSynPythonSyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )

procedure TSynPythonSyn . LowerProc:
    case LinePtr [ Run + 1 ] of:
        '=':
            inc ( Run , 2 )
            fTokenID := tkSymbol
        '>':
            inc ( Run , 2 )
            fTokenID := tkSymbol
        else:
            inc ( Run )
            fTokenID := tkSymbol

procedure TSynPythonSyn . NullProc:
    fTokenID := tkNull

procedure TSynPythonSyn . NumberProc:
    const
        INTCHARS = [ '0' .. '9' ]
        HEXCHARS = [ 'a' .. 'f' , 'A' .. 'F' ] + INTCHARS
        OCTCHARS = [ '0' .. '7' ]
        HEXINDICATOR = [ 'x' , 'X' ]
        OCTINDICATOR = [ 'o' , 'O' ]
        //LONGINDICATOR = ['l', 'L'];
        IMAGINARYINDICATOR = [ 'j' , 'J' ]
        EXPONENTINDICATOR = [ 'e' , 'E' ]
        EXPONENTSIGN = [ '+' , '-' ]
        DOT = '.'
        ZERO = '0'

    type
        TNumberState = ( nsStart , nsDotFound , nsFloatNeeded , nsHex , nsOct , nsExpFound )

    var
        temp : Char
        State : TNumberState

    function CheckSpecialCases : Boolean:
        case temp of:
            // Look for dot (.)
            DOT:
                // .45
                if LinePtr [ Run ] in INTCHARS then:
                    Inc ( Run )
                    fTokenID := tkFloat
                    State := nsDotFound

                    // Non-number dot
                else:
                    // Ellipsis
                    if ( LinePtr [ Run ] = DOT ) and ( LinePtr [ Run + 1 ] = DOT ) then:
                        Inc ( Run , 2 )
                    fTokenID := tkSymbol
                    Result := False
                    Exit
                // if
            // DOT

            // Look for zero (0)
            ZERO:
                temp := LinePtr [ Run ]
                // 0x123ABC
                if temp in HEXINDICATOR then:
                    Inc ( Run )
                    fTokenID := tkHex
                    State := nsHex
                    // 0o17
                else if temp in OCTINDICATOR then:
                    Inc ( Run )
                    fTokenID := tkOct
                    State := nsOct
                    // 0.45
                else if temp = DOT then:
                    Inc ( Run )
                    State := nsDotFound
                    fTokenID := tkFloat
                else if temp in INTCHARS then:
                    (* Before 3.0 (2008) this may have been octal
             Now it is float (must have decimal dot, otherwise it is invalid)
           *)
                    Inc ( Run )
                    fTokenID := tkFloat
                    State := nsFloatNeeded
                // if
            // ZERO
        // case

        Result := True
    // CheckSpecialCases

    function HandleBadNumber : Boolean:
        Result := False
        fTokenID := tkUnknown
        // Ignore all tokens till end of "number"
        while LinePtr [ Run ] in ( IDENTIFIER_CHARS + [ '.' ] ) do:
            Inc ( Run )
    // HandleBadNumber

    function HandleExponent : Boolean:
        State := nsExpFound
        fTokenID := tkFloat
        // Skip e[+/-]
        if LinePtr [ Run + 1 ] in EXPONENTSIGN then:
            Inc ( Run )
        // Invalid token : 1.0e
        if not ( LinePtr [ Run + 1 ] in INTCHARS ) then:
            Inc ( Run )
            Result := HandleBadNumber
            Exit
        // if

        Result := True
    // HandleExponent

    function HandleDot : Boolean:
        // Check for ellipsis
        Result := ( LinePtr [ Run + 1 ] <> DOT ) or ( LinePtr [ Run + 2 ] <> DOT )
        if Result then:
            State := nsDotFound
            fTokenID := tkFloat
        // if
    // HandleDot

    function CheckStart : Boolean:
        // 1234
        if temp in INTCHARS then:
            Result := True
            //123e4
        else if temp in EXPONENTINDICATOR then:
            Result := HandleExponent
            // 123.45j
        else if temp in IMAGINARYINDICATOR then:
            Inc ( Run )
            fTokenID := tkFloat
            Result := False
            // 123.45
        else if temp = DOT then:
            Result := HandleDot
            // Error!
        else if temp in IDENTIFIER_CHARS then:
            Result := HandleBadNumber
            // End of number
        else:
            Result := False
        // if
    // CheckStart

    function CheckDotFound : Boolean:
        // 1.0e4
        if temp in EXPONENTINDICATOR then:
            Result := HandleExponent
            // 123.45
        else if temp in INTCHARS then:
            Result := True
            // 123.45j
        else if temp in IMAGINARYINDICATOR then:
            Inc ( Run )
            Result := False
            // 123.45.45: Error!
        else if temp = DOT then:
            Result := False
            if HandleDot then:
                HandleBadNumber
            // Error!
        else if temp in IDENTIFIER_CHARS then:
            Result := HandleBadNumber
            // End of number
        else:
            Result := False
        // if
    // CheckDotFound

    function CheckFloatNeeded : Boolean:
        // 091.0e4
        if temp in EXPONENTINDICATOR then:
            Result := HandleExponent
            // 0912345
        else if temp in INTCHARS then:
            Result := True
            // 09123.45
        else if temp = DOT then:
            Result := HandleDot or HandleBadNumber
            // Bad octal
            // 09123.45j
        else if temp in IMAGINARYINDICATOR then:
            Inc ( Run )
            Result := False
            // End of number (error: Bad oct number) 0912345
        else:
            Result := HandleBadNumber
    // CheckFloatNeeded

    function CheckHex : Boolean:
        // 0x123ABC
        if temp in HEXCHARS then:
            Result := True
            //// 0x123ABCL
            //end else if temp in LONGINDICATOR then begin
            //  Inc (Run);
            //  Result := False;
            // 0x123.45: Error!
        else if temp = DOT then:
            Result := False
            if HandleDot then:
                HandleBadNumber
            // Error!
        else if temp in IDENTIFIER_CHARS then:
            Result := HandleBadNumber
            // End of number
        else:
            Result := False
        // if
    // CheckHex

    function CheckOct : Boolean:
        // 012345
        if temp in OCTCHARS then:
            Result := True
            //// 012345L
            //end else if temp in LONGINDICATOR then begin
            //  Inc (Run);
            //  Result := False;
            // 0123e4
        else if temp in EXPONENTINDICATOR then:
            Result := HandleExponent
            // 0123j
        else if temp in IMAGINARYINDICATOR then:
            Inc ( Run )
            fTokenID := tkFloat
            Result := False
            // 0123.45
        else if temp = DOT then:
            Result := HandleDot
            // Error!
        else if temp in IDENTIFIER_CHARS then:
            Result := HandleBadNumber
            // End of number
        else:
            Result := False
        // if
    // CheckOct

    function CheckExpFound : Boolean:
        // 1e+123
        if temp in INTCHARS then:
            Result := True
            // 1e+123j
        else if temp in IMAGINARYINDICATOR then:
            Inc ( Run )
            Result := False
            // 1e4.5: Error!
        else if temp = DOT then:
            Result := False
            if HandleDot then:
                HandleBadNumber
            // Error!
        else if temp in IDENTIFIER_CHARS then:
            Result := HandleBadNumber
            // End of number
        else:
            Result := False
        // if
    // CheckExpFound

    State := nsStart
    fTokenID := tkNumber

    temp := LinePtr [ Run ]
    Inc ( Run )

    // Special cases
    if not CheckSpecialCases then:
        Exit

    // Use a state machine to parse numbers
    while True do:
        temp := LinePtr [ Run ]

        case State of:
            nsStart:
                if not CheckStart then:
                    Exit
            nsDotFound:
                if not CheckDotFound then:
                    Exit
            nsFloatNeeded:
                if not CheckFloatNeeded then:
                    Exit
            nsHex:
                if not CheckHex then:
                    Exit
            nsOct:
                if not CheckOct then:
                    Exit
            nsExpFound:
                if not CheckExpFound then:
                    Exit
        // case

        Inc ( Run )
    // while

    {
begin
  while LinePtr[Run] in ['0'..'9', '.', 'e', 'E'] do begin
    case LinePtr[Run] of
      '.':
        if LinePtr[Run + 1] = '.' then break;
    end;
    inc(Run);
  end;
}

procedure TSynPythonSyn . SpaceProc:
    inc ( Run )
    fTokenID := tkSpace
    while LinePtr [ Run ] in [ #1 .. #9 , #11 , #12 , #14 .. #32 ] do:
        inc ( Run )

procedure TSynPythonSyn . String2Proc:
    var
        fBackslashCount : integer
    fTokenID := tkString
    if ( LinePtr [ Run + 1 ] = '"' ) and ( LinePtr [ Run + 2 ] = '"' ) then:
        fTokenID := tkTripleQuotedString
        inc ( Run , 3 )

        fRange := rsMultilineString2
        while LinePtr [ Run ] <> #0 do:
            case LinePtr [ Run ] of:

                '\':
                    { If we're looking at a backslash, and the following character is an
               end quote, and it's preceeded by an odd number of backslashes, then
               it shouldn't mark the end of the string.  If it's preceeded by an
               even number, then it should. !!!THIS RULE DOESNT APPLY IN RAW STRINGS}
                    if LinePtr [ Run + 1 ] = '"' then:
                        fBackslashCount := 1

                        while ( ( Run > fBackslashCount ) and ( LinePtr [ Run - fBackslashCount ] = '\' ) ) do:
                            fBackslashCount := fBackslashCount + 1

                        if ( fBackslashCount mod 2 = 1 ) then:
                            inc ( Run )
                    inc ( Run )
                // '\':

                '"':
                    if ( LinePtr [ Run + 1 ] = '"' ) and ( LinePtr [ Run + 2 ] = '"' ) then:
                        fRange := rsUnKnown
                        inc ( Run , 3 )
                        EXIT
                    else:
                        inc ( Run )
                #10:
                    EXIT
                #13:
                    EXIT
                else:
                    inc ( Run )
    else:
        //if short string
        repeat:
            case LinePtr [ Run ] of:
                #0 , #10 , #13:
                    if LinePtr [ Run - 1 ] = '\' then:
                        fStringStarter := '"'
                        fRange := rsMultilineString3
                    BREAK
                {The same backslash stuff above...}
                '\':
                    if LinePtr [ Run + 1 ] = '"' then:
                        fBackslashCount := 1

                        while ( ( Run > fBackslashCount ) and ( LinePtr [ Run - fBackslashCount ] = '\' ) ) do:
                            fBackslashCount := fBackslashCount + 1

                        if ( fBackslashCount mod 2 = 1 ) then:
                            inc ( Run )
                    inc ( Run )
                // '\':

                else:
                    inc ( Run )
            //case
        until ( LinePtr [ Run ] = '"' )
    if LinePtr [ Run ] <> #0 then:
        inc ( Run )

procedure TSynPythonSyn . PreStringProc:
    var
        temp : Char

    // Handle python raw strings
    // r""
    temp := LinePtr [ Run + 1 ]
    if temp = '''' then:
        Inc ( Run )
        StringProc
    else if temp = '"' then:
        Inc ( Run )
        String2Proc
    else:
        // If not followed by quote char, must be ident
        IdentProc
    // if

procedure TSynPythonSyn . UnicodeStringProc:
    // Handle python raw and unicode strings
    // Valid syntax: u"", or ur""
    if ( LinePtr [ Run + 1 ] in [ 'r' , 'R' ] ) and ( LinePtr [ Run + 2 ] in [ '''' , '"' ] ) then:
        // for ur, Remove the "u" and...
        Inc ( Run )
    // delegate to raw strings
    PreStringProc

procedure TSynPythonSyn . StringProc:
    var
        fBackslashCount : integer
    fTokenID := tkString
    if ( LinePtr [ Run + 1 ] = #39 ) and ( LinePtr [ Run + 2 ] = #39 ) then:
        fTokenID := tkTripleQuotedString
        inc ( Run , 3 )

        fRange := rsMultilineString
        while LinePtr [ Run ] <> #0 do:
            case LinePtr [ Run ] of:

                '\':
                    { If we're looking at a backslash, and the following character is an
             end quote, and it's preceeded by an odd number of backslashes, then
             it shouldn't mark the end of the string.  If it's preceeded by an
             even number, then it should. !!!THIS RULE DOESNT APPLY IN RAW STRINGS}
                    if LinePtr [ Run + 1 ] = #39 then:
                        fBackslashCount := 1

                        while ( ( Run > fBackslashCount ) and ( LinePtr [ Run - fBackslashCount ] = '\' ) ) do:
                            fBackslashCount := fBackslashCount + 1

                        if ( fBackslashCount mod 2 = 1 ) then:
                            inc ( Run )
                    inc ( Run )
                // '\':

                #39:
                    if ( LinePtr [ Run + 1 ] = #39 ) and ( LinePtr [ Run + 2 ] = #39 ) then:
                        fRange := rsUnKnown
                        inc ( Run , 3 )
                        EXIT
                    else:
                        inc ( Run )
                #10:
                    EXIT
                #13:
                    EXIT
                else:
                    inc ( Run )
    else:
        //if short string
        repeat:
            case LinePtr [ Run ] of:
                #0 , #10 , #13:
                    if LinePtr [ Run - 1 ] = '\' then:
                        fStringStarter := #39
                        fRange := rsMultilineString3
                    BREAK

                {The same backslash stuff above...}
                '\':
                    if LinePtr [ Run + 1 ] = #39 then:
                        fBackslashCount := 1

                        while ( ( Run > fBackslashCount ) and ( LinePtr [ Run - fBackslashCount ] = '\' ) ) do:
                            fBackslashCount := fBackslashCount + 1

                        if ( fBackslashCount mod 2 = 1 ) then:
                            inc ( Run )
                    inc ( Run )
                // '\':

                else:
                    inc ( Run )
            //case
        until ( LinePtr [ Run ] = #39 )
    if LinePtr [ Run ] <> #0 then:
        inc ( Run )

procedure TSynPythonSyn . StringEndProc ( EndChar : char ):
    var
        fBackslashCount : integer
    if fRange = rsMultilineString3 then:
        fTokenID := tkString
    else:
        fTokenID := tkTripleQuotedString

    case LinePtr [ Run ] of:
        #0:
            NullProc
            EXIT
        #10:
            LFProc
            EXIT
        #13:
            CRProc
            EXIT

    if fRange = rsMultilineString3 then:
        repeat:
            if LinePtr [ Run ] = fStringStarter then:
                inc ( Run )
                fRange := rsUnknown
                EXIT
            else if LinePtr [ Run ] = '\' then:
                {The same backslash stuff above...}
                if LinePtr [ Run + 1 ] = fStringStarter then:
                    fBackslashCount := 1

                    while ( ( Run > fBackslashCount ) and ( LinePtr [ Run - fBackslashCount ] = '\' ) ) do:
                        fBackslashCount := fBackslashCount + 1

                    if ( fBackslashCount mod 2 = 1 ) then:
                        inc ( Run )
            // if LinePtr[Run]...

            inc ( Run )
        until ( LinePtr [ Run ] in [ #0 , #10 , #13 ] )
        if LinePtr [ Run - 1 ] <> '\' then:
            fRange := rsUnknown
            EXIT
    else:
        repeat:
            if LinePtr [ Run ] = '\' then:
                if LinePtr [ Run + 1 ] = EndChar then:
                    fBackslashCount := 1

                    while ( ( Run > fBackslashCount ) and ( LinePtr [ Run - fBackslashCount ] = '\' ) ) do:
                        fBackslashCount := fBackslashCount + 1

                    if ( fBackslashCount mod 2 = 1 ) then:
                        inc ( Run , 2 )
            // if LinePtr[Run]...
            if ( LinePtr [ Run ] = EndChar ) and ( LinePtr [ Run + 1 ] = EndChar ) and ( LinePtr [ Run + 2 ] = EndChar ) then:
                inc ( Run , 3 )
                fRange := rsUnknown
                EXIT
            inc ( Run )
        until ( LinePtr [ Run ] in [ #0 , #10 , #13 ] )

procedure TSynPythonSyn . UnknownProc:
    inc ( Run )
    // continued utf8 subcode
    while ( LinePtr [ Run ] in [ #128 .. #191 ] ) OR ( ( LinePtr [ Run ] <> #0 ) and ( fProcTable [ LinePtr [ Run ] ] = @ UnknownProc ) ) do:
        inc ( Run )
    fTokenID := tkUnknown

procedure TSynPythonSyn . Next:
    fTokenPos := Run

    case fRange of:
        rsMultilineString:
            StringEndProc ( #39 )
        rsMultilineString2:
            StringEndProc ( '"' )
        rsMultilineString3:
            StringEndProc ( fStringStarter )
        else:
            fProcTable [ LinePtr [ Run ] ]

function TSynPythonSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
    case ATkClass of:
        tcComment:
            Result := fCommentAttri
        tcKeyword:
            Result := fKeyAttri
        tcIdentifier:
            Result := fIdentifierAttri
        tcWhiteSpace:
            Result := fSpaceAttri
        tcString:
            Result := fSymbolAttri
        tcNumber:
            Result := fNumberAttri
        else:
            Result := nil

function TSynPythonSyn . GetEol : Boolean:
    Result := fTokenId = tkNull

function TSynPythonSyn . GetRange : Pointer:
    Result := Pointer ( PtrInt ( fRange ) )

function TSynPythonSyn . GetToken : string:
    var
        Len : LongInt
    Result := ''
    Len := Run - fTokenPos
    SetString ( Result , ( LinePtr + fTokenPos ) , Len )

function TSynPythonSyn . GetTokenID : TtkTokenKind:
    Result := fTokenId

function TSynPythonSyn . GetTokenAttribute : TLazEditTextAttribute:
    case fTokenID of:
        tkComment:
            Result := fCommentAttri
        tkIdentifier:
            Result := fIdentifierAttri
        tkKey:
            Result := fKeyAttri
        tkNonKeyword:
            Result := fNonKeyAttri
        tkSystemDefined:
            Result := fSystemAttri
        tkNumber:
            Result := fNumberAttri
        tkHex:
            Result := fHexAttri
        tkOct:
            Result := fOctalAttri
        tkFloat:
            Result := fFloatAttri
        tkSpace:
            Result := fSpaceAttri
        tkString:
            Result := fStringAttri
        tkTripleQuotedString:
            Result := fDocStringAttri
        tkSymbol:
            Result := fSymbolAttri
        tkUnknown:
            Result := fErrorAttri
        else:
            Result := nil

function TSynPythonSyn . GetTokenKind : integer:
    Result := Ord ( fTokenId )

function TSynPythonSyn . GetTokenPos : Integer:
    Result := fTokenPos

procedure TSynPythonSyn . ResetRange:
    fRange := rsUnknown

procedure TSynPythonSyn . SetRange ( Value : Pointer ):
    fRange := TRangeState ( PtrUInt ( Value ) )

function TSynPythonSyn . GetIdentChars : TSynIdentChars:
    Result := TSynValidStringChars

class function TSynPythonSyn . GetLanguageName : string:
    Result := SYNS_LangPython

function TSynPythonSyn . GetSampleSource : string:
    Result := '#!/usr/local/bin/python'#13#10 + 'import string, sys'#13#10 + '""" If no arguments were given, print a helpful message """'#13#10 + 'if len(sys.argv)==1:'#13#10 + ' print ''Usage: celsius temp1 temp2 ...'''#13#10 + ' sys.exit(0)'

initialization
RegisterPlaceableHighlighter ( TSynPythonSyn )

finalization
GlobalKeywords . Free
end.
