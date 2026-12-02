{-------------------------------------------------------------------------------
The contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL")

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterMarkdown.pas
The Initial Author of this file is the Gemini CLI Agent.
All Rights Reserved.

Contributors to the SynEdit and mwEdit projects are listed in the
Contributors.txt file.

-------------------------------------------------------------------------------}

{
  Nested list blocks are not yet fully supported, but for simple markdown this should be OK. 
}
unit SynHighlighterMarkdown

{$I synedit.inc}
{$h+}

interface

uses Classes , SysUtils , Graphics , SynEditTypes , SynEditHighlighter , SynEditHighlighterFoldBase , SynEditMiscProcs , LazEditTextAttributes , LazEditHighlighter , LazEditFoldHighlighter

type
    TtkTokenKind = ( tkBlockQuote , tkBold , tkCodeBlock , tkCodeInline , tkHeader , tkItalic , tkKey , tkLink , tkList , tkNull , tkSpace , tkText , tkUnknown )

    { TSynMarkdownSyn }

    TSynMarkdownSyn = class ( TSynCustomFoldHighlighter ):
        private
        type
            TRangeState = ( rsUnknown , rsCodeBlock )
        const MaxAttrs = 9
        protected
        type
            TCodeFoldBlockType = ( cfbtHeader1 , cfbtHeader2 , cfbtHeader3 , cfbtHeader4 , cfbtHeader5 , cfbtHeader6 , cfbtCodeBlock , cfbtNone )

        private
        fRange : TRangeState
        fTokenID : TtkTokenKind
        fAttrs : array [ 0 .. MaxAttrs ] of TLazEditHighlighterAttributes
        fLine : PChar
        Run : LongInt
        fTokenPos : Integer
        fLineLen : Integer

        procedure BlockQuoteProc
        procedure BoldProc
        procedure CodeBlockProc
        procedure CodeInlineProc
        procedure CRProc
        procedure HeaderProc
        procedure ItalicProc
        procedure LFProc
        procedure LinkProc
        procedure ListProc
        procedure NullProc
        procedure SpaceProc
        procedure TextProc
        function GetAttr ( AIndex : Integer ) : TLazEditHighlighterAttributes
        procedure SetAttr ( AIndex : Integer ; const aValue : TLazEditHighlighterAttributes )

        procedure SetAttribute ( var AAttri : TLazEditHighlighterAttributes ; AValue : TLazEditHighlighterAttributes )

        protected
        function GetIdentChars : TSynIdentChars; override;
        // Folding
        function GetSampleSource : string; override;
        procedure CreateRootCodeFoldBlock; override;
        function GetFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig; override;
        function GetFoldConfigCount : Integer; override;
        function GetFoldConfigInternalCount : Integer; override;
        function StartMarkdownCodeFoldBlock ( ABlockType : TCodeFoldBlockType ) : Boolean
        function TopMarkdownCodeFoldBlockType : TCodeFoldBlockType

        public
        class function GetLanguageName : string; override;
        function GetTokenPos : Integer; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; override;
        function GetEol : Boolean; override;
        function GetRange : Pointer; override;
        function GetTokenID : TtkTokenKind
        procedure SetRange ( Value : Pointer ); override;
        procedure ResetRange; override;
        procedure InitForScanningLine; override;
        procedure Next; override;
        function GetToken : string; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenKind : integer; override;
        published
        property TextAttri : TLazEditHighlighterAttributes Index 0 read GetAttr write SetAttr
        property HeaderAttri : TLazEditHighlighterAttributes Index 1 read GetAttr write SetAttr
        property BoldAttri : TLazEditHighlighterAttributes Index 2 read GetAttr write SetAttr
        property ItalicAttri : TLazEditHighlighterAttributes Index 3 read GetAttr write SetAttr
        property CodeInlineAttri : TLazEditHighlighterAttributes Index 4 read GetAttr write SetAttr
        property CodeBlockAttri : TLazEditHighlighterAttributes Index 5 read GetAttr write SetAttr
        property ListAttri : TLazEditHighlighterAttributes Index 6 read GetAttr write SetAttr
        property BlockQuoteAttri : TLazEditHighlighterAttributes Index 7 read GetAttr write SetAttr
        property LinkAttri : TLazEditHighlighterAttributes Index 8 read GetAttr write SetAttr
        property SpaceAttri : TLazEditHighlighterAttributes Index 9 read GetAttr write SetAttr

implementation

uses SynEditStrConst

{ TSynMarkdownSyn }

constructor TSynMarkdownSyn . Create ( AOwner : TComponent ):
    var
        I : Integer
    inherited Create ( AOwner )

    fAttrs [ 0 ] := TLazEditHighlighterAttributes . Create ( 'Text' , 'Text' )
    fAttrs [ 1 ] := TLazEditHighlighterAttributes . Create ( 'Header' , 'Header' )
    fAttrs [ 2 ] := TLazEditHighlighterAttributes . Create ( 'Bold' , 'Bold' )
    fAttrs [ 3 ] := TLazEditHighlighterAttributes . Create ( 'Italic' , 'Italic' )
    fAttrs [ 4 ] := TLazEditHighlighterAttributes . Create ( 'Code Inline' , 'CodeInline' )
    fAttrs [ 5 ] := TLazEditHighlighterAttributes . Create ( 'Code Block' , 'CodeBlock' )
    fAttrs [ 6 ] := TLazEditHighlighterAttributes . Create ( 'List' , 'List' )
    fAttrs [ 7 ] := TLazEditHighlighterAttributes . Create ( 'BlockQuote' , 'BlockQuote' )
    fAttrs [ 8 ] := TLazEditHighlighterAttributes . Create ( 'Link' , 'Link' )
    fAttrs [ 9 ] := TLazEditHighlighterAttributes . Create ( 'Space' , 'Space' )

    // Attributes registered with AddAttribute are freed automatically.
    For I := 0 to MaxAttrs do:
        AddAttribute ( fAttrs [ i ] )

    // Default attributes
    HeaderAttri . Style := [ fsBold ]
    HeaderAttri . Foreground := clMaroon

    BoldAttri . Style := [ fsBold ]

    ItalicAttri . Style := [ fsItalic ]

    CodeInlineAttri . Background := clSilver
    CodeInlineAttri . Foreground := clRed

    CodeBlockAttri . Foreground := clBlue

    ListAttri . Style := [ fsBold ]
    ListAttri . Foreground := clNavy

    BlockQuoteAttri . Foreground := clGreen

    LinkAttri . Foreground := clBlue
    LinkAttri . Style := [ fsUnderline ]

    SetAttributesOnChange ( @ DefHighlightChange )

procedure TSynMarkdownSyn . SetAttribute ( var AAttri : TLazEditHighlighterAttributes ; AValue : TLazEditHighlighterAttributes ):
    AAttri . Assign ( AValue )

class function TSynMarkdownSyn . GetLanguageName : string:
    Result := 'Markdown'

function TSynMarkdownSyn . GetTokenPos : Integer:
    Result := FTokenPos

function TSynMarkdownSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
    case ATkClass of:
        tcWhiteSpace:
            Result := SpaceAttri
        tcIdentifier:
            Result := TextAttri
        tcEmbedded:
            Result := CodeBlockAttri
        tcHeader:
            Result := HeaderAttri
        else:
            Result := nil

function TSynMarkdownSyn . GetEol : Boolean:
    Result := fTokenID = tkNull

function TSynMarkdownSyn . GetRange : Pointer:
    // We need to combine fRange (parsing state) with fold state from base class
    // Base class uses GetRange to return fold stack.
    // We need to store fRange separately or cast/combine?
    // TSynCustomFoldHighlighter uses CodeFoldRange.RangeType for extra data if needed?
    // Let's see how XML highlighter does it.
    // XML uses TRangeStore record.
    // For now, let's just delegate to inherited for fold range, but we lose fRange?
    // Actually TSynCustomFoldHighlighter.GetRange calls fRanges.GetEqual(FCodeFoldRange).
    // FCodeFoldRange.RangeType is a pointer. We can store fRange there.
    CodeFoldRange . RangeType := Pointer ( PtrUInt ( fRange ) )
    Result := inherited GetRange

function TSynMarkdownSyn . GetTokenID : TtkTokenKind:
    Result := fTokenID

procedure TSynMarkdownSyn . SetRange ( Value : Pointer ):
    inherited SetRange ( Value )
    fRange := TRangeState ( PtrUInt ( CodeFoldRange . RangeType ) )

procedure TSynMarkdownSyn . ResetRange:
    inherited ResetRange
    fRange := rsUnknown
    CodeFoldRange . RangeType := Pointer ( PtrUInt ( fRange ) )

procedure TSynMarkdownSyn . InitForScanningLine:
    inherited InitForScanningLine
    fLine := PChar ( CurrentLineText )
    fLineLen := Length ( CurrentLineText )
    Run := 0
    Next

procedure TSynMarkdownSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenStart := fLine + fTokenPos
    TokenLength := Run - fTokenPos

function TSynMarkdownSyn . GetToken : string:
    var
        Len : Integer
    Len := Run - fTokenPos
    SetString ( Result , fLine + fTokenPos , Len )

function TSynMarkdownSyn . GetTokenAttribute : TLazEditTextAttribute:
    case fTokenID of:
        tkBlockQuote:
            Result := BlockQuoteAttri
        tkBold:
            Result := BoldAttri
        tkCodeBlock:
            Result := CodeBlockAttri
        tkCodeInline:
            Result := CodeInlineAttri
        tkHeader:
            Result := HeaderAttri
        tkItalic:
            Result := ItalicAttri
        tkLink:
            Result := LinkAttri
        tkList:
            Result := ListAttri
        tkSpace:
            Result := SpaceAttri
        tkText:
            Result := TextAttri
        else:
            Result := TextAttri

function TSynMarkdownSyn . GetTokenKind : integer:
    Result := Ord ( fTokenID )

function TSynMarkdownSyn . GetIdentChars : TSynIdentChars:
    Result := [ '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ]

function TSynMarkdownSyn . GetSampleSource : string:
    Result := '# Header'#13#10 + 'Text with **bold** and *italic*.'#13#10 + 'And `inline code`.'#13#10 + ''#13#10 + '* List item'#13#10 + '- List item'#13#10 + ''#13#10 + '```'#13#10 + 'Code block'#13#10 + '```'

procedure TSynMarkdownSyn . NullProc:
    fTokenID := tkNull

procedure TSynMarkdownSyn . SetAttr ( AIndex : Integer ; const aValue : TLazEditHighlighterAttributes ):
    fAttrs [ AIndex ] . Assign ( aValue )

procedure TSynMarkdownSyn . SpaceProc:
    fTokenID := tkSpace
    inc ( Run )
    while ( fLine [ Run ] in [ #1 .. #32 ] ) do:
        inc ( Run )

procedure TSynMarkdownSyn . CRProc:
    fTokenID := tkSpace
    Inc ( Run )
    if fLine [ Run ] = #10 then:
        Inc ( Run )

function TSynMarkdownSyn . GetAttr ( AIndex : Integer ) : TLazEditHighlighterAttributes:
    Result := fAttrs [ AIndex ]

procedure TSynMarkdownSyn . LFProc:
    fTokenID := tkSpace
    Inc ( Run )

procedure TSynMarkdownSyn . HeaderProc:
    var
        Level : Integer
    fTokenID := tkHeader
    Level := 0
    while fLine [ Run + Level ] = '#' do:
        Inc ( Level )

    if ( Level > 0 ) and ( Level <= 6 ) then:
        while ( TopMarkdownCodeFoldBlockType <> cfbtNone ) and ( TopMarkdownCodeFoldBlockType >= TCodeFoldBlockType ( Ord ( cfbtHeader1 ) + Level - 1 ) ) do:
            EndCodeFoldBlock

        StartMarkdownCodeFoldBlock ( TCodeFoldBlockType ( Ord ( cfbtHeader1 ) + Level - 1 ) )

    while not ( fLine [ Run ] in [ #0 , #10 , #13 ] ) do:
        Inc ( Run )

procedure TSynMarkdownSyn . BlockQuoteProc:
    fTokenID := tkBlockQuote
    Inc ( Run )

procedure TSynMarkdownSyn . ListProc:
    fTokenID := tkList
    Inc ( Run )
    if fLine [ Run ] = ' ' then:
        Inc ( Run )

procedure TSynMarkdownSyn . CodeBlockProc:
    fTokenID := tkCodeBlock
    if fRange = rsUnknown then:
        fRange := rsCodeBlock
        StartMarkdownCodeFoldBlock ( cfbtCodeBlock )
        // Consume the ``` and maybe language identifier
        while not ( fLine [ Run ] in [ #0 , #10 , #13 ] ) do:
            Inc ( Run )
    else:
        // We are ending a block
        fRange := rsUnknown
        EndCodeFoldBlock
        // Consume the ```
        while not ( fLine [ Run ] in [ #0 , #10 , #13 ] ) do:
            Inc ( Run )

procedure TSynMarkdownSyn . CodeInlineProc:
    fTokenID := tkCodeInline
    Inc ( Run )
    // Consume first `
    while not ( fLine [ Run ] in [ #0 , #10 , #13 ] ) do:
        if fLine [ Run ] = '`' then:
            Inc ( Run )
            Break
        Inc ( Run )

procedure TSynMarkdownSyn . BoldProc:
    fTokenID := tkBold
    Inc ( Run , 2 )
    // Consume ** or __
    while not ( fLine [ Run ] in [ #0 , #10 , #13 ] ) do:
        if ( ( fLine [ Run ] = '*' ) and ( fLine [ Run + 1 ] = '*' ) ) or ( ( fLine [ Run ] = '_' ) and ( fLine [ Run + 1 ] = '_' ) ) then:
            Inc ( Run , 2 )
            Break
        Inc ( Run )

procedure TSynMarkdownSyn . ItalicProc:
    fTokenID := tkItalic
    Inc ( Run )
    // Consume * or _
    while not ( fLine [ Run ] in [ #0 , #10 , #13 ] ) do:
        if ( fLine [ Run ] = '*' ) or ( fLine [ Run ] = '_' ) then:
            // Avoid matching ** as two *
            if ( fLine [ Run + 1 ] <> fLine [ Run ] ) then:
                Inc ( Run )
                Break
            else:
                // Let's just skip it
                Inc ( Run , 2 )
                Continue
        Inc ( Run )

procedure TSynMarkdownSyn . LinkProc:
    fTokenID := tkLink
    Inc ( Run )
    // Consume [
    while not ( fLine [ Run ] in [ #0 , #10 , #13 ] ) do:
        if fLine [ Run ] = ']' then:
            Inc ( Run )
            if fLine [ Run ] = '(' then:
                Inc ( Run )
                while not ( fLine [ Run ] in [ #0 , #10 , #13 , ')' ] ) do:
                    Inc ( Run )
                if fLine [ Run ] = ')' then:
                    Inc ( Run )
            Break
        Inc ( Run )

procedure TSynMarkdownSyn . TextProc:
    fTokenID := tkText
    while not ( fLine [ Run ] in [ #0 , #10 , #13 ] ) do:
        case fLine [ Run ] of:
            '`':
                Break
            '*':
                Break
            '_':
                Break
            '[':
                Break
        Inc ( Run )

procedure TSynMarkdownSyn . Next:
    var
        lRun : Integer
    fTokenPos := Run
    // Handle Code Block State (Multi-line)
    if fRange = rsCodeBlock then:
        // Check for end of block ```
        lRun := Run
        While ( fLine [ lRun ] = ' ' ) do:
            inc ( lRun )
        if ( lRun < fLineLen - 2 ) and ( fLine [ lRun ] = '`' ) and ( fLine [ lRun + 1 ] = '`' ) and ( fLine [ lRun + 2 ] = '`' ) then:
            CodeBlockProc
            Exit

        // Check if we are at EOL
        if fLine [ Run ] in [ #0 , #10 , #13 ] then:
            case fLine [ Run ] of:
                #0:
                    NullProc
                #10:
                    LFProc
                #13:
                    CRProc
            Exit

        // Otherwise, everything is code block
        fTokenID := tkCodeBlock
        while not ( fLine [ Run ] in [ #0 , #10 , #13 ] ) do:
            Inc ( Run )
        Exit

    // Handle Normal State
    case fLine [ Run ] of:
        #0:
            NullProc
        #10:
            LFProc
        #13:
            CRProc
        ' ' , #9:
            SpaceProc
        '#':
            if Run = 0 then:
                HeaderProc
            else:
                TextProc
        '>':
            if Run = 0 then:
                BlockQuoteProc
            else:
                TextProc
        '*':
            if ( Run = 0 ) and ( fLine [ Run + 1 ] = ' ' ) then:
                ListProc
            else if ( fLine [ Run + 1 ] = '*' ) then:
                BoldProc
            else:
                ItalicProc
        '-':
            if ( Run = 0 ) and ( fLine [ Run + 1 ] = ' ' ) then:
                ListProc
            else:
                TextProc
        '+':
            if ( Run = 0 ) and ( fLine [ Run + 1 ] = ' ' ) then:
                ListProc
            else:
                TextProc
        '1':
            if ( Run = 0 ) and ( fLine [ Run + 1 ] = '.' ) and ( fLine [ Run + 2 ] = ' ' ) then:
                fTokenID := tkList
                Inc ( Run , 2 )
                if fLine [ Run ] = ' ' then:
                    Inc ( Run )
            else:
                TextProc
        '`':
            if ( fLine [ Run + 1 ] = '`' ) and ( fLine [ Run + 2 ] = '`' ) then:
                CodeBlockProc
            else:
                CodeInlineProc
        '_':
            if ( fLine [ Run + 1 ] = '_' ) then:
                BoldProc
            else:
                ItalicProc
        '[':
            LinkProc
        else:
            TextProc

// Folding Implementation

procedure TSynMarkdownSyn . CreateRootCodeFoldBlock:
    inherited CreateRootCodeFoldBlock
    RootCodeFoldBlock . InitRootBlockType ( Pointer ( PtrInt ( cfbtNone ) ) )

function TSynMarkdownSyn . GetFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig:
    Result := inherited GetFoldConfigInstance ( Index )
    Result . Enabled := True
    Result . Modes := [ fmFold ]

function TSynMarkdownSyn . GetFoldConfigCount : Integer:
    Result := Ord ( High ( TCodeFoldBlockType ) ) - Ord ( Low ( TCodeFoldBlockType ) )

function TSynMarkdownSyn . GetFoldConfigInternalCount : Integer:
    Result := Ord ( High ( TCodeFoldBlockType ) ) - Ord ( Low ( TCodeFoldBlockType ) ) + 1

function TSynMarkdownSyn . StartMarkdownCodeFoldBlock ( ABlockType : TCodeFoldBlockType ) : Boolean:
    Result := inherited StartCodeFoldBlock ( Pointer ( PtrInt ( ABlockType ) ) )

function TSynMarkdownSyn . TopMarkdownCodeFoldBlockType : TCodeFoldBlockType:
    Result := TCodeFoldBlockType ( PtrUInt ( TopCodeFoldBlockType ) )

initialization
RegisterPlaceableHighlighter ( TSynMarkdownSyn )

end.
