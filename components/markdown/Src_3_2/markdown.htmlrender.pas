{
    This file is part of the Free Component Library (FCL)
    Copyright (c) 2025 by Michael Van Canneyt

    Markdown HTML renderer.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

unit Markdown . HtmlRender

{$mode ObjFPC}
{$H+}

interface

uses {$IFDEF FPC_DOTTEDUNITS} System . Classes , System . SysUtils , System . StrUtils , System . Contnrs , {$ELSE} Classes , SysUtils , strutils , contnrs , {$ENDIF} Markdown . Elements , Markdown . Render , Markdown . Utils

type
    { TMarkdownHTMLRenderer }
    THTMLOption = ( hoEnvelope , hoHead )
    THTMLOptions = set of THTMLOption

    TMarkdownHTMLRenderer = class ( TMarkdownRenderer ):
        private
        FBuilder : TStringBuilder
        FHead : TStrings
        FHTML : String
        FOptions : THTMLOptions
        FTitle : String
        procedure SetHead ( const aValue : TStrings )
        protected
        Procedure Append ( const aContent : String )
        Procedure AppendNL ( const aContent : String = '' )
        Property Builder : TStringBuilder Read FBuilder
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor destroy; override;
        Procedure RenderDocument ( aDocument : TMarkdownDocument ); override; overload;
        Procedure RenderDocument ( aDocument : TMarkdownDocument ; aDest : TStrings ); overload;
        procedure RenderChildren ( aBlock : TMarkdownContainerBlock ; aAppendNewLine : Boolean ); overload;
        function RenderHTML ( aDocument : TMarkdownDocument ) : string
        procedure RenderHTMLToFile ( aDocument : TMarkdownDocument ; const aFileName : string )
        class function FastRender ( aDocument : TMarkdownDocument ; aOptions : THTMLOptions ; const aTitle : String = '' ; aHead : TStrings = Nil ) : String
        class procedure FastRenderToFile ( aDocument : TMarkdownDocument ; const aFileName : string ; aOptions : THTMLOptions ; const aTitle : String = '' ; aHead : TStrings = Nil )
        Property HTML : String Read FHTML
        published
        Property Options : THTMLOptions Read FOptions Write FOptions
        property Title : String Read FTitle Write FTitle
        property Head : TStrings Read FHead Write SetHead

    { THTMLMarkdownBlockRenderer }

    THTMLMarkdownBlockRenderer = Class ( TMarkdownBlockRenderer ):
        private
        function GetHTMLRenderer : TMarkdownHTMLRenderer
        protected
        procedure Append ( const S : String ); inline;
        procedure AppendNl ( const S : String = '' ); inline;
        function HasOption ( aOption : THTMLOption ) : Boolean
        public
        property HTMLRenderer : TMarkdownHTMLRenderer Read GetHTMLRenderer
    THTMLMarkdownBlockRendererClass = class of THTMLMarkdownBlockRenderer
    { THTMLMarkdownTextRenderer }

    THTMLMarkdownTextRenderer = class ( TMarkdownTextRenderer ):
        private
        FStyleStack : Array of TNodeStyle
        FStyleStackLen : Integer
        FLastStyles : TNodeStyles
        FKeys : Array of String
        FKeyCount : integer
        procedure DoKey ( aItem : AnsiString ; const aKey : AnsiString ; var aContinue : Boolean )
        procedure EmitStyleDiff ( aStyles : TNodeStyles )
        function GetHTMLRenderer : TMarkdownHTMLRenderer
        function GetNodeTag ( aElement : TMarkdownTextNode ) : string
        function MustCloseNode ( aElement : TMarkdownTextNode ) : boolean
        protected
        procedure PushStyle ( aStyle : TNodeStyle )
        function PopStyles ( aStyle : TNodeStyles ) : TNodeStyle
        procedure PopStyle ( aStyle : TNodeStyle )
        procedure Append ( const S : String ); inline;
        procedure DoRender ( aElement : TMarkdownTextNode ); override;
        public
        procedure BeginBlock; override;
        procedure EndBlock; override;
        property HTMLRenderer : TMarkdownHTMLRenderer Read GetHTMLRenderer
        function renderAttrs ( aElement : TMarkdownTextNode ) : AnsiString
    THTMLMarkdownTextRendererClass = class of THTMLMarkdownTextRenderer

    { THTMLParagraphBlockRenderer }

    THTMLParagraphBlockRenderer = class ( THTMLMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { THTMLMarkdownQuoteBlockRenderer }

    THTMLMarkdownQuoteBlockRenderer = class ( THTMLMarkdownBlockRenderer ):
        protected
        procedure dorender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { THTMLMarkdownTextBlockRenderer }

    THTMLMarkdownTextBlockRenderer = class ( THTMLMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { THTMLMarkdownListBlockRenderer }

    THTMLMarkdownListBlockRenderer = class ( THTMLMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { THTMLMarkdownListItemBlockRenderer }

    THTMLMarkdownListItemBlockRenderer = class ( THTMLMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { THTMLMarkdownCodeBlockRenderer }

    THTMLMarkdownCodeBlockRenderer = class ( THTMLMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { THTMLMarkdownHeadingBlockRenderer }

    THTMLMarkdownHeadingBlockRenderer = class ( THTMLMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { THTMLMarkdownThematicBreakBlockRenderer }

    THTMLMarkdownThematicBreakBlockRenderer = class ( THTMLMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { THTMLMarkdownTableBlockRenderer }

    THTMLMarkdownTableBlockRenderer = class ( THTMLMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TMarkdownTableRowBlockRenderer }

    THTMLMarkdownTableRowBlockRenderer = class ( THTMLMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { THTMLMarkdownFrontmatterBlockRenderer }

    THTMLMarkdownFrontmatterBlockRenderer = class ( THTMLMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { THTMLMarkdownDocumentRenderer }

    THTMLMarkdownDocumentRenderer = class ( THTMLMarkdownBlockRenderer ):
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

{ TMarkdownBlockRenderer }

function THTMLMarkdownBlockRenderer . GetHTMLRenderer : TMarkdownHTMLRenderer:
    if Renderer is TMarkdownHTMLRenderer then:
        Result := TMarkdownHTMLRenderer ( Renderer )
    else:
        Result := Nil

procedure THTMLMarkdownBlockRenderer . Append ( const S : String ):
    HTMLRenderer . Append ( S )

procedure THTMLMarkdownBlockRenderer . AppendNl ( const S : String ):
    HTMLRenderer . AppendNL ( S )

function THTMLMarkdownBlockRenderer . HasOption ( aOption : THTMLOption ) : Boolean:
    Result := ( Self . Renderer is TMarkdownHTMLRenderer )
    if Result then:
        Result := aOption in TMarkdownHTMLRenderer ( Renderer ) . Options

{ TMarkdownHTMLRenderer }

procedure TMarkdownHTMLRenderer . SetHead ( const aValue : TStrings ):
    if FHead = aValue then:
        Exit
    FHead := aValue

procedure TMarkdownHTMLRenderer . Append ( const aContent : String ):
    FBuilder . Append ( aContent )

procedure TMarkdownHTMLRenderer . AppendNL ( const aContent : String ):
    if aContent <> '' then:
        FBuilder . Append ( aContent )
    FBuilder . Append ( sLineBreak )

constructor TMarkdownHTMLRenderer . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FHead := TStringList . Create

destructor TMarkdownHTMLRenderer . destroy:
    FreeAndNil ( FHead )
    inherited destroy

procedure TMarkdownHTMLRenderer . RenderDocument ( aDocument : TMarkdownDocument ):
    FBuilder := TStringBuilder . Create
    try:
        RenderBlock ( aDocument )
        FHTML := FBuilder . ToString
    finally:
        FreeAndNil ( FBuilder )

procedure TMarkdownHTMLRenderer . RenderDocument ( aDocument : TMarkdownDocument ; aDest : TStrings ):
    aDest . Text := RenderHTML ( aDocument )

procedure TMarkdownHTMLRenderer . RenderChildren ( aBlock : TMarkdownContainerBlock ; aAppendNewLine : Boolean ):
    var
        i , iMax : integer
    iMax := aBlock . Blocks . Count - 1
    for I := 0 to iMax do:
        if aAppendNewLine and ( I > 0 ) then:
            AppendNl ( )
        RenderBlock ( aBlock . Blocks [ I ] )

function TMarkdownHTMLRenderer . RenderHTML ( aDocument : TMarkdownDocument ) : string:
    RenderDocument ( aDocument )
    Result := FHTML
    FHTML := ''

procedure TMarkdownHTMLRenderer . RenderHTMLToFile ( aDocument : TMarkdownDocument ; const aFileName : string ):
    var
        lHTML : String
        lFile : THandle
    lHTML := RenderHTML ( aDocument )
    lFile := FileCreate ( aFileName )
    try:
        if lHTML <> '' then:
            FileWrite ( lFile , lHTML [ 1 ] , Length ( lHTML ) * SizeOf ( Char ) )
    finally:
        FileClose ( lFile )

class function TMarkdownHTMLRenderer . FastRender ( aDocument : TMarkdownDocument ; aOptions : THTMLOptions ; const aTitle : String ; aHead : TStrings ) : String:
    var
        lRender : TMarkdownHTMLRenderer
    lRender := TMarkdownHTMLRenderer . Create ( Nil )
    try:
        lRender . Options := aOptions
        lRender . Title := aTitle
        if assigned ( aHead ) then:
            lRender . Head . Assign ( aHead )
        Result := lRender . RenderHTML ( aDocument )
    finally:
        lRender . Free

class procedure TMarkdownHTMLRenderer . FastRenderToFile ( aDocument : TMarkdownDocument ; const aFileName : string ; aOptions : THTMLOptions ; const aTitle : String ; aHead : TStrings ):
    var
        lRender : TMarkdownHTMLRenderer
    lRender := TMarkdownHTMLRenderer . Create ( Nil )
    try:
        lRender . Options := aOptions
        lRender . Title := aTitle
        if assigned ( aHead ) then:
            lRender . Head . Assign ( aHead )
        lRender . RenderHTMLToFile ( aDocument , aFileName )
    finally:
        lRender . Free

procedure THTMLMarkdownTextRenderer . Append ( const S : String ):
    HTMLRenderer . Append ( S )

function THTMLMarkdownTextRenderer . MustCloseNode ( aElement : TMarkdownTextNode ) : boolean:

    Result := aElement . kind <> nkImg

const
    StyleNames : Array [ TNodeStyle ] of string = ( 'b' , 'i' , 'del' )

procedure THTMLMarkdownTextRenderer . PushStyle ( aStyle : TNodeStyle ):

    HTMLRenderer . Append ( '<' + styleNames [ aStyle ] + '>' )
    if FStyleStackLen = Length ( FStyleStack ) then:
        SetLength ( FStyleStack , FStyleStackLen + 3 )
    FStyleStack [ FStyleStackLen ] := aStyle
    Inc ( FStyleStackLen )

function THTMLMarkdownTextRenderer . Popstyles ( aStyle : TNodeStyles ) : TNodeStyle:

    if ( FStyleStackLen > 0 ) and ( FStyleStack [ FStyleStackLen - 1 ] in aStyle ) then:
        Result := FStyleStack [ FStyleStackLen - 1 ]
        HTMLRenderer . Append ( '</' + StyleNames [ Result ] + '>' )
        Dec ( FStyleStackLen )

procedure THTMLMarkdownTextRenderer . PopStyle ( aStyle : TNodeStyle ):
    if ( FStyleStackLen > 0 ) and ( FStyleStack [ FStyleStackLen - 1 ] = aStyle ) then:
        HTMLRenderer . Append ( '</' + styleNames [ aStyle ] + '>' )
        Dec ( FStyleStackLen )

function THTMLMarkdownTextRenderer . GetNodeTag ( aElement : TMarkdownTextNode ) : string:
    case aElement . Kind of:
        nkCode:
            Result := 'code'
        nkImg:
            Result := 'img'
        nkURI , nkEmail:
            Result := 'a'

function THTMLMarkdownTextRenderer . GetHTMLRenderer : TMarkdownHTMLRenderer:
    if Renderer is TMarkdownHTMLRenderer then:
        Result := TMarkdownHTMLRenderer ( Renderer )
    else:
        Result := Nil

procedure THTMLMarkdownTextRenderer . DoKey ( aItem : AnsiString ; const aKey : Ansistring ; var aContinue : Boolean ):
    aContinue := True
    FKeys [ FKeyCount ] := aKey
    inc ( FKeyCount )

procedure THTMLMarkdownTextRenderer . EmitStyleDiff ( aStyles : TNodeStyles ):

    var
        lRemove : TNodeStyles
        lAdd : TNodeStyles
        S : TNodeStyle

    lRemove := [ ]
    lAdd := [ ]
    For S in TNodeStyle do:
        if ( S in FLastStyles ) and Not ( S in aStyles ) then:
            Include ( lRemove , S )
        if ( S in aStyles ) and Not ( S in FLastStyles ) then:
            Include ( lAdd , S )
    While lRemove <> [ ] do:
        S := PopStyles ( lRemove )
        Exclude ( lRemove , S )
    For S in TNodeStyle do:
        if S in lAdd then:
            PushStyle ( S )
    FLastStyles := aStyles

procedure THTMLMarkdownTextRenderer . DoRender ( aElement : TMarkdownTextNode ):
    var
        lName : string
    EmitStyleDiff ( aElement . Styles )
    if aElement . Kind <> nkText then:
        lName := GetNodeTag ( aElement )
        Append ( '<' )
        Append ( lName )
        Append ( renderAttrs ( aElement ) )
        Append ( '>' )
    if aElement . NodeText <> '' then:
        Append ( aElement . NodeText )
    if ( lName <> '' ) and MustCloseNode ( aElement ) then:
        Append ( '</' )
        Append ( lName )
        Append ( '>' )
    aElement . Active := False

procedure THTMLMarkdownTextRenderer . BeginBlock:
    inherited BeginBlock
    FStyleStackLen := 0
    FLastStyles := [ ]

procedure THTMLMarkdownTextRenderer . EndBlock:
    While ( FStyleStackLen > 0 ) do:
        Popstyle ( FStyleStack [ FStyleStackLen - 1 ] )
    FLastStyles := [ ]
    inherited EndBlock

function THTMLMarkdownTextRenderer . renderAttrs ( aElement : TMarkdownTextNode ) : AnsiString:

    procedure addKey ( aKey , aValue : String ):
        Result := Result + ' ' + aKey + '="' + aValue + '"'

    var
        lKey , lAttr : String
        lAttrs : THashTable
        lKeys : Array of string
    result := ''
    if not Assigned ( aElement . Attrs ) then:
        exit
    lAttrs := aElement . Attrs
    // First the known keys
    lKeys := [ 'src' , 'alt' , 'href' , 'title' ]
    for lKey in lKeys do:
        if lAttrs . TryGet ( lKey , lAttr ) then:
            AddKey ( lKey , lAttr )
    // Then the other keys
    SetLength ( FKeys , lAttrs . Count )
    FKeyCount := 0
    lAttrs . Iterate ( @ DoKey )
    for lKey in FKeys do:
        if IndexStr ( lKey , [ 'src' , 'alt' , 'href' , 'title' ] ) = - 1 then:
            AddKey ( lKey , lAttrs [ lKey ] )

procedure THTMLParagraphBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownParagraphBlock absolute aElement
        c : TMarkdownBlock
        first : boolean
    if lNode . header = 0 then:
        Append ( '<p>' )
    else:
        Append ( '<h' + IntToStr ( lNode . Header ) + '>' )
    first := true
    for c in lNode . Blocks do:
        if first then:
            first := false
        else:
            AppendNl
        Renderer . RenderChildren ( lNode )
    if lNode . header = 0 then:
        Append ( '</p>' )
    else:
        Append ( '</h' + IntToStr ( lNode . Header ) + '>' )
    AppendNl

class function THTMLParagraphBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownParagraphBlock

class function THTMLMarkdownTextBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownTextBlock

procedure THTMLMarkdownTextBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownTextBlock absolute aElement
    if assigned ( lNode ) and assigned ( lNode . Nodes ) then:
        Renderer . RenderTextNodes ( lNode . Nodes )

procedure THTMLMarkdownQuoteBlockRenderer . dorender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownQuoteBlock absolute aElement

    AppendNl ( '<blockquote>' )
    Renderer . RenderChildren ( lNode )
    AppendNl ( '</blockquote>' )

class function THTMLMarkdownQuoteBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownQuoteBlock

procedure THTMLMarkdownListBlockRenderer . DoRender ( aElement : TMarkdownBlock ):

    var
        lNode : TMarkdownListBlock absolute aElement

    if not lNode . Ordered then:
        AppendNl ( '<ul>' )
    else if lNode . Start = 1 then:
        AppendNL ( '<ol>' )
    else:
        AppendNl ( '<ol start="' + IntToStr ( lNode . Start ) + '">' )
    Renderer . RenderChildren ( lNode )
    if lNode . Ordered then:
        AppendNl ( '</ol>' )
    else:
        AppendNl ( '</ul>' )

class function THTMLMarkdownListBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownListBlock

procedure THTMLMarkdownListItemBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lItemBlock : TMarkdownListItemBlock absolute aElement
        lBlock : TMarkdownBlock
        lPar : TMarkdownParagraphBlock absolute lBlock
        lCount : Integer

    function IsPlainBlock ( aBlock : TMarkdownBlock ) : boolean:
        Result := ( aBlock is TMarkdownParagraphBlock ) and ( aBlock as TMarkdownParagraphBlock ) . isPlainPara and not ( lItemblock . parent as TMarkdownListBlock ) . loose

    Append ( '<li>' )
    lCount := 0
    For lBlock in lItemBlock . Blocks do:
        if IsPlainBlock ( lBlock ) then:
            HTMLRenderer . RenderChildren ( lPar , True )
        else:
            if lCount = 0 then:
                AppendNl
            Inc ( lCount )
            Renderer . RenderBlock ( lBlock )
    AppendNl ( '</li>' )

class function THTMLMarkdownListItemBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownListItemBlock

procedure THTMLMarkdownCodeBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownCodeBlock absolute aElement
        lBlock : TMarkdownBlock
        lLang : string
    lLang := lNode . Lang
    AppendNL ( '' )
    if lLang <> '' then:
        AppendNl ( '<pre><code class="language-' + lLang + '">' )
    else:
        AppendNl ( '<pre><code>' )
    for lBlock in LNode . Blocks do:
        Renderer . RenderCodeBlock ( LBlock , lLang )
        AppendNl
    Append ( '</code></pre>' )
    AppendNl

class function THTMLMarkdownCodeBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownCodeBlock

procedure THTMLMarkdownThematicBreakBlockRenderer . DoRender ( aElement : TMarkdownBlock ):

    if Not Assigned ( aElement ) then:
        exit
    Append ( '<hr />' )
    AppendNl

class function THTMLMarkdownThematicBreakBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownThematicBreakBlock

{ TMarkdownTableBlock }

procedure THTMLMarkdownTableBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownTableBlock absolute aElement
        i : integer
    AppendNl ( '<table>' )
    AppendNl ( '<thead>' )
    Renderer . RenderBlock ( lNode . blocks [ 0 ] )
    AppendNl ( '</thead>' )
    if lNode . blocks . Count > 1 then:
        AppendNl ( '<tbody>' )
        for i := 1 to lNode . blocks . Count - 1 do:
            Renderer . RenderBlock ( lnode . blocks [ i ] )
        AppendNl ( '</tbody>' )
    AppendNl ( '</table>' )

class function THTMLMarkdownTableBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownTableBlock

{ THTMLMarkdownFrontmatterBlockRenderer }

procedure THTMLMarkdownFrontmatterBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    // Frontmatter produces no visible output

class function THTMLMarkdownFrontmatterBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownFrontmatterBlock

{ THTMLMarkdownDocumentRenderer }

procedure THTMLMarkdownDocumentRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        H : String
    if HasOption ( hoEnvelope ) then:
        AppendNL ( '<!DOCTYPE html>' )
        AppendNL ( '<html>' )
        if HasOption ( hoHead ) then:
            AppendNL ( '<head>' )
            if HTMLRenderer . Title <> '' then:
                Append ( '<title>' )
                Append ( HTMLRenderer . Title )
                AppendNL ( '</title>' )
            for H in HTMLRenderer . Head do:
                AppendNL ( H )
            AppendNL ( '</head>' )
        AppendNL ( '<body>' )
    Renderer . RenderChildren ( aElement as TMarkdownDocument )
    if HasOption ( hoEnvelope ) then:
        AppendNL ( '</body>' )
        AppendNL ( '</html>' )

class function THTMLMarkdownDocumentRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownDocument

{ TMarkdownTableRowBlock }

procedure THTMLMarkdownTableRowBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    const
        CellTypes : Array [ Boolean ] of string = ( 'td' , 'th' )
        //
    var
        lNode : TMarkdownTableRowBlock absolute aElement
        lFirst : boolean
        i , lCount : integer
        lType , lAttr : String
        lAlign : TCellAlign
    lFirst := ( lNode . parent as TMarkdownContainerBlock ) . blocks . First = self
    lCount := length ( ( lNode . parent as TMarkdownTableBlock ) . Columns )
    lType := CellTypes [ lFirst ]
    AppendNl ( '<tr>' )
    for i := 0 to lCount - 1 do:
        lAlign := ( lNode . parent as TMarkdownTableBlock ) . Columns [ i ]
        case lAlign of:
            caLeft:
                lAttr := ''
            caCenter:
                lAttr := ' align="center"'
            caRight:
                lAttr := ' align="right"'
        Append ( '<' + lType + lAttr + '>' )
        if i < lNode . blocks . Count then:
            Renderer . RenderBlock ( lNode . blocks [ i ] )
        AppendNl ( '</' + lType + '>' )
    AppendNl ( '</tr>' )

class function THTMLMarkdownTableRowBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownTableRowBlock

procedure THTMLMarkdownHeadingBlockRenderer . DoRender ( aElement : TMarkdownBlock ):

    var
        lNode : TMarkdownHeadingBlock absolute aElement
    Append ( '<h' + inttostr ( Lnode . Level ) + '>' )
    Renderer . RenderChildren ( lNode )
    Append ( '</h' + inttostr ( lNode . Level ) + '>' )
    AppendNl

class function THTMLMarkdownHeadingBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownHeadingBlock

initialization
THTMLMarkdownHeadingBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLParagraphBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownQuoteBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownTextBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownListBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownListItemBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownCodeBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownHeadingBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownThematicBreakBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownTableBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownTableRowBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownFrontmatterBlockRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownDocumentRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
THTMLMarkdownTextRenderer . RegisterRenderer ( TMarkdownHTMLRenderer )
end.
