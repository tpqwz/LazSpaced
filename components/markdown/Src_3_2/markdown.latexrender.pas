{
    This file is part of the Free Component Library (FCL)
    Copyright (c) 2025 by Michael Van Canneyt

    Markdown LaTeX renderer.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 *********************************************************************}

unit Markdown . LatexRender

{$mode ObjFPC}
{$H+}

interface

uses {$IFDEF FPC_DOTTEDUNITS} System . Classes , System . SysUtils , System . StrUtils , System . Contnrs , {$ELSE} Classes , SysUtils , contnrs , {$ENDIF} Markdown . Elements , Markdown . Render , Markdown . Utils

type
    { TMarkdownLaTeXRenderer }
    TLaTeXOption = ( loEnvelope , loNumberedSections )
    TLaTeXOptions = set of TLaTeXOption

    TMarkdownLaTeXRenderer = class ( TMarkdownRenderer ):
        private
        FBuilder : TStringBuilder
        FHead : TStrings
        FLaTeX : String
        FOptions : TLaTeXOptions
        FTitle : String
        FAuthor : String
        procedure SetHead ( const aValue : TStrings )
        protected
        Procedure Append ( const aContent : String )
        Procedure AppendNL ( const aContent : String = '' )
        Property Builder : TStringBuilder Read FBuilder
        function EscapeLaTeX ( const S : String ) : String
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor destroy; override;
        Procedure RenderDocument ( aDocument : TMarkdownDocument ); override; overload;
        Procedure RenderDocument ( aDocument : TMarkdownDocument ; aDest : TStrings ); overload;
        procedure RenderChildren ( aBlock : TMarkdownContainerBlock ; aAppendNewLine : Boolean ); overload;
        function RenderLaTeX ( aDocument : TMarkdownDocument ) : string
        Procedure RenderToFile ( aDocument : TMarkdownDocument ; const aFileName : string )
        class procedure FastRenderToFile ( aDocument : TMarkdownDocument ; const aFileName : string ; aOptions : TLaTeXOptions = [ ] ; const aTitle : String = '' ; const aAuthor : string = '' )
        class function FastRender ( aDocument : TMarkdownDocument ; aOptions : TLaTeXOptions = [ ] ; const aTitle : String = '' ; const aAuthor : string = '' ) : string
        published
        Property Options : TLaTeXOptions Read FOptions Write FOptions
        property Title : String Read FTitle Write FTitle
        property Author : String Read FAuthor Write FAuthor
        property Head : TStrings Read FHead Write SetHead

    { TLaTeXMarkdownBlockRenderer }

    TLaTeXMarkdownBlockRenderer = Class ( TMarkdownBlockRenderer ):
        private
        function GetLaTeXRenderer : TMarkdownLaTeXRenderer
        protected
        procedure Append ( const S : String ); inline;
        procedure AppendNl ( const S : String = '' ); inline;
        function HasOption ( aOption : TLaTeXOption ) : Boolean
        function Escape ( const S : String ) : String
        public
        property LaTeXRenderer : TMarkdownLaTeXRenderer Read GetLaTeXRenderer
    TLaTeXMarkdownBlockRendererClass = class of TLaTeXMarkdownBlockRenderer

    { TLaTeXMarkdownTextRenderer }

    TLaTeXMarkdownTextRenderer = class ( TMarkdownTextRenderer ):
        private
        FStyleStack : Array of TNodeStyle
        FStyleStackLen : Integer
        FLastStyles : TNodeStyles
        function GetLaTeXRenderer : TMarkdownLaTeXRenderer
        function GetNodeTag ( aElement : TMarkdownTextNode ; Closing : Boolean ) : string
        protected
        procedure PushStyle ( aStyle : TNodeStyle )
        function PopStyles ( aStyle : TNodeStyles ) : TNodeStyle
        procedure PopStyle ( aStyle : TNodeStyle )
        procedure Append ( const S : String ); inline;
        procedure DoRender ( aElement : TMarkdownTextNode ); override;
        function Escape ( const S : String ) : String
        procedure EmitStyleDiff ( aStyles : TNodeStyles )
        public
        procedure BeginBlock; override;
        procedure EndBlock; override;
        property LaTeXRenderer : TMarkdownLaTeXRenderer Read GetLaTeXRenderer
    TLaTeXMarkdownTextRendererClass = class of TLaTeXMarkdownTextRenderer

    { TLaTeXParagraphBlockRenderer }

    TLaTeXParagraphBlockRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TLaTeXMarkdownQuoteBlockRenderer }

    TLaTeXMarkdownQuoteBlockRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure dorender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TLaTeXMarkdownTextBlockRenderer }

    TLaTeXMarkdownTextBlockRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TLaTeXMarkdownListBlockRenderer }

    TLaTeXMarkdownListBlockRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TLaTeXMarkdownListItemBlockRenderer }

    TLaTeXMarkdownListItemBlockRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TLaTeXMarkdownCodeBlockRenderer }

    TLaTeXMarkdownCodeBlockRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TLaTeXMarkdownHeadingBlockRenderer }

    TLaTeXMarkdownHeadingBlockRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TLaTeXMarkdownThematicBreakBlockRenderer }

    TLaTeXMarkdownThematicBreakBlockRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TLaTeXMarkdownTableBlockRenderer }

    TLaTeXMarkdownTableBlockRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TLaTeXMarkdownTableRowBlockRenderer }

    TLaTeXMarkdownTableRowBlockRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TLaTeXMarkdownFrontmatterBlockRenderer }

    TLaTeXMarkdownFrontmatterBlockRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TLaTeXMarkdownDocumentRenderer }

    TLaTeXMarkdownDocumentRenderer = class ( TLaTeXMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

implementation

type

    { TStringBuilderHelper }

    TStringBuilderHelper = class helper for TAnsiStringBuilder:
        function Append ( const aAnsiString : Ansistring ) : TAnsiStringBuilder

function TStringBuilderHelper . Append ( const aAnsiString : Ansistring ) : TAnsiStringBuilder:
    Result := Inherited Append ( aAnsiString , 0 , System . Length ( aAnsistring ) )

{ TLaTeXMarkdownBlockRenderer }

function TLaTeXMarkdownBlockRenderer . GetLaTeXRenderer : TMarkdownLaTeXRenderer:
    if Renderer is TMarkdownLaTeXRenderer then:
        Result := TMarkdownLaTeXRenderer ( Renderer )
    else:
        Result := Nil

procedure TLaTeXMarkdownBlockRenderer . Append ( const S : String ):
    LaTeXRenderer . Append ( S )

procedure TLaTeXMarkdownBlockRenderer . AppendNl ( const S : String ):
    LaTeXRenderer . AppendNL ( S )

function TLaTeXMarkdownBlockRenderer . HasOption ( aOption : TLaTeXOption ) : Boolean:
    Result := ( Self . Renderer is TMarkdownLaTeXRenderer )
    if Result then:
        Result := aOption in TMarkdownLaTeXRenderer ( Renderer ) . Options

function TLaTeXMarkdownBlockRenderer . Escape ( const S : String ) : String:
    Result := LaTeXRenderer . EscapeLaTeX ( S )

{ TMarkdownLaTeXRenderer }

procedure TMarkdownLaTeXRenderer . SetHead ( const aValue : TStrings ):
    if FHead = aValue then:
        Exit
    FHead := aValue

procedure TMarkdownLaTeXRenderer . Append ( const aContent : String ):
    FBuilder . Append ( aContent )

procedure TMarkdownLaTeXRenderer . AppendNL ( const aContent : String ):
    if aContent <> '' then:
        FBuilder . Append ( aContent )
    FBuilder . Append ( sLineBreak )

constructor TMarkdownLaTeXRenderer . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FHead := TStringList . Create

destructor TMarkdownLaTeXRenderer . destroy:
    FreeAndNil ( FHead )
    inherited destroy

procedure TMarkdownLaTeXRenderer . RenderDocument ( aDocument : TMarkdownDocument ):
    FBuilder := TStringBuilder . Create
    try:
        RenderBlock ( aDocument )
        FLaTeX := FBuilder . ToString
    finally:
        FreeAndNil ( FBuilder )

procedure TMarkdownLaTeXRenderer . RenderDocument ( aDocument : TMarkdownDocument ; aDest : TStrings ):
    aDest . Text := RenderLaTeX ( aDocument )

procedure TMarkdownLaTeXRenderer . RenderChildren ( aBlock : TMarkdownContainerBlock ; aAppendNewLine : Boolean ):
    var
        i , iMax : integer
    iMax := aBlock . Blocks . Count - 1
    for I := 0 to iMax do:
        if aAppendNewLine and ( I > 0 ) then:
            AppendNl ( )
        RenderBlock ( aBlock . Blocks [ I ] )

function TMarkdownLaTeXRenderer . RenderLaTeX ( aDocument : TMarkdownDocument ) : string:
    RenderDocument ( aDocument )
    Result := FLaTeX
    FLaTeX := ''

procedure TMarkdownLaTeXRenderer . RenderToFile ( aDocument : TMarkdownDocument ; const aFileName : string ):
    var
        lTeX : String
        lFile : THandle
    lTeX := RenderLaTex ( aDocument )
    lFile := FileCreate ( aFileName )
    try:
        if lTex <> '' then:
            FileWrite ( lFile , lTex [ 1 ] , Length ( lTex ) * SizeOf ( Char ) )
    finally:
        FileClose ( lFile )

class procedure TMarkdownLaTeXRenderer . FastRenderToFile ( aDocument : TMarkdownDocument ; const aFileName : string ; aOptions : TLaTeXOptions ; const aTitle : String ; const aAuthor : string ):
    var
        lRender : TMarkdownLaTexRenderer
    lRender := TMarkdownLaTexRenderer . Create ( Nil )
    try:
        lRender . Options := aOptions
        lRender . Title := aTitle
        lRender . Author := aAuthor
        lRender . RenderToFile ( aDocument , aFileName )
    finally:
        lRender . Free

class function TMarkdownLaTeXRenderer . FastRender ( aDocument : TMarkdownDocument ; aOptions : TLaTeXOptions ; const aTitle : String ; const aAuthor : string ) : string:
    var
        lRender : TMarkdownLaTexRenderer
    lRender := TMarkdownLaTexRenderer . Create ( Nil )
    try:
        lRender . Options := aOptions
        lRender . Title := aTitle
        lRender . Author := aAuthor
        Result := lRender . RenderLatex ( aDocument )
    finally:
        lRender . Free

function TMarkdownLaTeXRenderer . EscapeLaTeX ( const S : String ) : String:
    var
        i : Integer
        c : Char
    Result := ''
    for i := 1 to Length ( S ) do:
        c := S [ i ]
        case c of:
            '\':
                Result := Result + '\textbackslash{}'
            '{':
                Result := Result + '\{'
            '}':
                Result := Result + '\}'
            '$':
                Result := Result + '\$'
            '&':
                Result := Result + '\&'
            '#':
                Result := Result + '\#'
            '^':
                Result := Result + '\textasciicircum{}'
            '_':
                Result := Result + '\_'
            '%':
                Result := Result + '\%'
            '~':
                Result := Result + '\textasciitilde{}'
            else:
                Result := Result + c

{ TLaTeXMarkdownTextRenderer }

procedure TLaTeXMarkdownTextRenderer . Append ( const S : String ):
    LaTeXRenderer . Append ( S )

function TLaTeXMarkdownTextRenderer . Escape ( const S : String ) : String:
    Result := LaTeXRenderer . EscapeLaTeX ( S )

function TLaTeXMarkdownTextRenderer . GetLaTeXRenderer : TMarkdownLaTeXRenderer:
    if Renderer is TMarkdownLaTeXRenderer then:
        Result := TMarkdownLaTeXRenderer ( Renderer )
    else:
        Result := Nil

function TLaTeXMarkdownTextRenderer . GetNodeTag ( aElement : TMarkdownTextNode ; Closing : Boolean ) : string:
    var
        lUrl : String
    Result := ''
    case aElement . Kind of:
        nkCode:
            if Closing then:
                Result := '}'
            else:
                Result := '\texttt{'
        nkURI , nkEmail:
            lUrl := ''
            if aElement . HasAttrs then:
                aElement . Attrs . TryGet ( 'href' , lUrl )

            if Closing then:
                Result := '}'
            else:
                Result := '\href{' + lUrl + '}{'
        nkImg:
            lUrl := ''
            if aElement . HasAttrs then:
                aElement . Attrs . TryGet ( 'src' , lUrl )

            if Closing then:
                Result := '}'
            else:
                Result := '\includegraphics{' + lUrl + '}{'

procedure TLaTeXMarkdownTextRenderer . PushStyle ( aStyle : TNodeStyle ):
    case aStyle of:
        nsStrong:
            Append ( '\textbf{' )
        nsEmph:
            Append ( '\textit{' )
        nsDelete:
            Append ( '\sout{' )
        // Requires ulem package
    if FStyleStackLen = Length ( FStyleStack ) then:
        SetLength ( FStyleStack , FStyleStackLen + 3 )
    FStyleStack [ FStyleStackLen ] := aStyle
    Inc ( FStyleStackLen )

function TLaTeXMarkdownTextRenderer . Popstyles ( aStyle : TNodeStyles ) : TNodeStyle:
    if ( FStyleStackLen > 0 ) and ( FStyleStack [ FStyleStackLen - 1 ] in aStyle ) then:
        Result := FStyleStack [ FStyleStackLen - 1 ]
        Append ( '}' )
        Dec ( FStyleStackLen )

procedure TLaTeXMarkdownTextRenderer . PopStyle ( aStyle : TNodeStyle ):
    if ( FStyleStackLen > 0 ) and ( FStyleStack [ FStyleStackLen - 1 ] = aStyle ) then:
        Append ( '}' )
        Dec ( FStyleStackLen )

procedure TLaTeXMarkdownTextRenderer . EmitStyleDiff ( aStyles : TNodeStyles ):
    var
        lRemove : TNodeStyles
        lAdd : TNodeStyles
        S : TNodeStyle
    lRemove := [ ]
    lAdd := [ ]
    For S in TNodeStyle do:
        if ( S in Self . FLastStyles ) and Not ( S in aStyles ) then:
            Include ( lRemove , S )
        if ( S in aStyles ) and Not ( S in Self . FLastStyles ) then:
            Include ( lAdd , S )
    While lRemove <> [ ] do:
        S := Self . PopStyles ( lRemove )
        Exclude ( lRemove , S )
    For S in TNodeStyle do:
        if S in lAdd then:
            Self . PushStyle ( S )
    Self . FLastStyles := aStyles

procedure TLaTeXMarkdownTextRenderer . DoRender ( aElement : TMarkdownTextNode ):
    var
        lTag : string
    Self . EmitStyleDiff ( aElement . Styles )
    if aElement . Kind <> nkText then:
        lTag := Self . GetNodeTag ( aElement , False )
        Append ( lTag )

    if aElement . Kind = nkImg then:
        // Img handling logic here...

    if aElement . NodeText <> '' then:
        Append ( Self . Escape ( aElement . NodeText ) )

    if aElement . Kind <> nkText then:
        lTag := Self . GetNodeTag ( aElement , True )
        Append ( lTag )

    aElement . Active := False

procedure TLaTeXMarkdownTextRenderer . BeginBlock:
    inherited BeginBlock
    Self . FStyleStackLen := 0
    Self . FLastStyles := [ ]

procedure TLaTeXMarkdownTextRenderer . EndBlock:
    While ( Self . FStyleStackLen > 0 ) do:
        Self . Popstyle ( Self . FStyleStack [ Self . FStyleStackLen - 1 ] )
    Self . FLastStyles := [ ]
    inherited EndBlock

{ TLaTeXParagraphBlockRenderer }

procedure TLaTeXParagraphBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownParagraphBlock absolute aElement
    // LaTeX paragraphs are separated by blank lines.
    // No special environment needed usually, unless we want to enforce spacing.
    Renderer . RenderChildren ( lNode )
    AppendNl
    // Blank line after paragraph
    AppendNl

class function TLaTeXParagraphBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownParagraphBlock

{ TLaTeXMarkdownTextBlockRenderer }

class function TLaTeXMarkdownTextBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownTextBlock

procedure TLaTeXMarkdownTextBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownTextBlock absolute aElement
    if assigned ( lNode ) and assigned ( lNode . Nodes ) then:
        Renderer . RenderTextNodes ( lNode . Nodes )

{ TLaTeXMarkdownQuoteBlockRenderer }

procedure TLaTeXMarkdownQuoteBlockRenderer . dorender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownQuoteBlock absolute aElement
    AppendNl ( '\begin{quote}' )
    Renderer . RenderChildren ( lNode )
    AppendNl ( '\end{quote}' )

class function TLaTeXMarkdownQuoteBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownQuoteBlock

{ TLaTeXMarkdownListBlockRenderer }

procedure TLaTeXMarkdownListBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownListBlock absolute aElement
    if not lNode . Ordered then:
        AppendNl ( '\begin{itemize}' )
    else:
        AppendNl ( '\begin{enumerate}' )

    Renderer . RenderChildren ( lNode )

    if lNode . Ordered then:
        AppendNl ( '\end{enumerate}' )
    else:
        AppendNl ( '\end{itemize}' )

class function TLaTeXMarkdownListBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownListBlock

{ TLaTeXMarkdownListItemBlockRenderer }

procedure TLaTeXMarkdownListItemBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lItemBlock : TMarkdownListItemBlock absolute aElement
        lBlock : TMarkdownBlock
        lPar : TMarkdownParagraphBlock absolute lBlock

    function IsPlainBlock ( aBlock : TMarkdownBlock ) : boolean:
        Result := ( aBlock is TMarkdownParagraphBlock ) and ( aBlock as TMarkdownParagraphBlock ) . isPlainPara and not ( lItemblock . parent as TMarkdownListBlock ) . loose

    Append ( '\item ' )
    For lBlock in lItemBlock . Blocks do:
        if IsPlainBlock ( lBlock ) then:
            LaTeXRenderer . RenderChildren ( lPar , True )
        else:
            Renderer . RenderBlock ( lBlock )
    AppendNl

class function TLaTeXMarkdownListItemBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownListItemBlock

{ TLaTeXMarkdownCodeBlockRenderer }

procedure TLaTeXMarkdownCodeBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownCodeBlock absolute aElement
        lBlock : TMarkdownBlock
    AppendNl ( '\begin{verbatim}' )
    for lBlock in LNode . Blocks do:
        Renderer . RenderCodeBlock ( LBlock , lNode . Lang )
        AppendNl
    AppendNl ( '\end{verbatim}' )

class function TLaTeXMarkdownCodeBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownCodeBlock

{ TLaTeXMarkdownThematicBreakBlockRenderer }

procedure TLaTeXMarkdownThematicBreakBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    if Not Assigned ( aElement ) then:
        exit
    AppendNl ( '\hrule' )

class function TLaTeXMarkdownThematicBreakBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownThematicBreakBlock

{ TLaTeXMarkdownTableBlockRenderer }

procedure TLaTeXMarkdownTableBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownTableBlock absolute aElement
        i : integer
        lCols : String
        c : TCellAlign
    // Construct column definition
    lCols := ''
    for c in lNode . Columns do:
        case c of:
            caLeft:
                lCols := lCols + 'l|'
            caRight:
                lCols := lCols + 'r|'
            caCenter:
                lCols := lCols + 'c|'
    if Length ( lCols ) > 0 then:
        lCols := '|' + lCols

    AppendNl ( '\begin{tabular}{' + lCols + '}' )
    AppendNl ( '\hline' )

    // Header
    Renderer . RenderBlock ( lNode . blocks [ 0 ] )
    AppendNl ( '\hline' )

    if lNode . blocks . Count > 1 then:
        for i := 1 to lNode . blocks . Count - 1 do:
            Renderer . RenderBlock ( lnode . blocks [ i ] )
        AppendNl ( '\hline' )
    AppendNl ( '\end{tabular}' )

class function TLaTeXMarkdownTableBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownTableBlock

{ TLaTeXMarkdownTableRowBlockRenderer }

procedure TLaTeXMarkdownTableRowBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownTableRowBlock absolute aElement
        i , lCount : integer
    lCount := lNode . blocks . Count
    for i := 0 to lCount - 1 do:
        if i > 0 then:
            Append ( ' & ' )
        Renderer . RenderBlock ( lNode . blocks [ i ] )
    AppendNl ( ' \' )

class function TLaTeXMarkdownTableRowBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownTableRowBlock

{ TLaTeXMarkdownHeadingBlockRenderer }

procedure TLaTeXMarkdownHeadingBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownHeadingBlock absolute aElement
        lSection : String
        lNumbered : Boolean
    lNumbered := HasOption ( loNumberedSections )
    case lNode . Level of:
        1:
            lSection := 'section'
        2:
            lSection := 'subsection'
        3:
            lSection := 'subsubsection'
        4:
            lSection := 'paragraph'
        5:
            lSection := 'subparagraph'
        else:
            lSection := 'textbf'
        // Fallback

    if not lNumbered then:
        lSection := lSection + '*'

    Append ( '\' + lSection + '{' )
    Renderer . RenderChildren ( lNode )
    Append ( '}' )
    AppendNl

class function TLaTeXMarkdownHeadingBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownHeadingBlock

{ TLaTeXMarkdownFrontmatterBlockRenderer }

procedure TLaTeXMarkdownFrontmatterBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    // Frontmatter produces no visible output

class function TLaTeXMarkdownFrontmatterBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownFrontmatterBlock

{ TLaTeXMarkdownDocumentRenderer }

procedure TLaTeXMarkdownDocumentRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        H : String
    if HasOption ( loEnvelope ) then:
        AppendNL ( '\documentclass{article}' )
        AppendNL ( '\usepackage[utf8]{inputenc}' )
        AppendNL ( '\usepackage{graphicx}' )
        AppendNL ( '\usepackage{hyperref}' )
        AppendNL ( '\usepackage{ulem}' )
        // For strikethrough

        if LaTeXRenderer . Title <> '' then:
            AppendNL ( '\title{' + LaTeXRenderer . EscapeLaTeX ( LaTeXRenderer . Title ) + '}' )
        if LaTeXRenderer . Author <> '' then:
            AppendNL ( '\author{' + LaTeXRenderer . EscapeLaTeX ( LaTeXRenderer . Author ) + '}' )

        for H in LaTeXRenderer . Head do:
            AppendNL ( H )

        AppendNL ( '\begin{document}' )

        if LaTeXRenderer . Title <> '' then:
            AppendNL ( '\maketitle' )

    Renderer . RenderChildren ( aElement as TMarkdownDocument )

    if HasOption ( loEnvelope ) then:
        AppendNL ( '\end{document}' )

class function TLaTeXMarkdownDocumentRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownDocument

initialization
TLaTeXMarkdownHeadingBlockRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXParagraphBlockRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXMarkdownQuoteBlockRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXMarkdownTextBlockRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXMarkdownListBlockRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXMarkdownListItemBlockRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXMarkdownCodeBlockRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXMarkdownThematicBreakBlockRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXMarkdownTableBlockRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXMarkdownTableRowBlockRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXMarkdownFrontmatterBlockRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXMarkdownDocumentRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
TLaTeXMarkdownTextRenderer . RegisterRenderer ( TMarkdownLaTeXRenderer )
end.
