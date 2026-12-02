{
    This file is part of the Free Component Library (FCL)
    Copyright (c) 2025 by Michael Van Canneyt

    Markdown FPDoc input file renderer

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

unit Markdown . FPDocRender

{$mode ObjFPC}
{$H+}

interface

uses {$IFDEF FPC_DOTTEDUNITS} System . Classes , System . SysUtils , System . StrUtils , System . Contnrs , Xml . Dom , Xml . Writer , {$ELSE} Classes , SysUtils , strutils , contnrs , dom , XMLWrite , {$ENDIF} Markdown . Elements , Markdown . Render , Markdown . Utils

type
    TElementType = ( etPackage , etModule , etTopic , etElement )
    TSectionType = ( stShort , stDescription , stErrors , stExamples , stSeeAlso )

const
    SectionNodeNames : Array [ TSectionType ] of string = ( 'short' , 'descr' , 'errors' , 'examples' , 'seealso' )
    ElementNodeNames : Array [ TElementType ] of string = ( 'package' , 'module' , 'topic' , 'element' )

type
    EFPDocRender = Class ( EMarkdown )
    { TMarkdownFPDocRenderer }

    TMarkdownFPDocRenderer = class ( TMarkdownRenderer ):
        private
        FDoc : TXMLDocument
        FFPDoc : String
        FPackageName : String
        FStack : Array [ 0 .. 100 ] of TDomElement
        FStackCount : Integer
        FSkipParagraph : Boolean
        function GetParent : TDomElement
        procedure PushElement ( aElement : TDomElement )
        function PopElement : TDomElement
        protected
        Procedure AppendText ( const aContent : String )
        function Push ( const aElementName : String ; const aName : string = '' ) : TDOMElement
        function PushSection ( aSection : TSectionType ) : TDomElement
        function Pop : TDomElement
        function PopTill ( const aElementName : string ) : TDomElement
        function PopTill ( const aElementNames : array of string ) : TDomElement
        Property Doc : TXMLDocument Read FDoc
        Property Parent : TDomElement Read GetParent
        Property SkipParagraph : Boolean Read FSkipParagraph
        public
        procedure RenderToXML ( aDocument : TMarkdownDocument ; aXML : TXMLDocument )
        procedure RenderToStream ( aDocument : TMarkdownDocument ; aStream : TStream )
        Procedure RenderDocument ( aDocument : TMarkdownDocument ); override; overload;
        Procedure RenderDocument ( aDocument : TMarkdownDocument ; aDest : TStrings ); overload;
        function RenderFPDoc ( aDocument : TMarkdownDocument ) : string
        Property PackageName : String read FPackageName Write FPackageName
        Property FPDoc : String Read FFPDoc

    { TFPDocMarkdownBlockRenderer }

    TFPDocMarkdownBlockRenderer = Class ( TMarkdownBlockRenderer ):
        private
        function GetFPDocRenderer : TMarkdownFPDocRenderer
        function GetParent : TDomElement
        protected
        procedure CheckParent ( const aParent , aChild : String )
        function CheckIsValidName ( const aText : string ) : boolean
        function GetSectionType ( const aText : string ) : TSectionType
        function GetElementType ( var aText : string ) : TElementType
        procedure Append ( const S : String ); inline;
        procedure AppendNl ( const S : String = '' ); inline;
        public
        property FPDoc : TMarkdownFPDocRenderer Read GetFPDocRenderer
        Property Parent : TDomElement Read GetParent
    TFPDocMarkdownBlockRendererClass = class of TFPDocMarkdownBlockRenderer
    { TFPDocMarkdownTextRenderer }

    TFPDocMarkdownTextRenderer = class ( TMarkdownTextRenderer ):
        private
        FStyleStack : Array of TNodeStyle
        FStyleStackLen : Integer
        FLastStyles : TNodeStyles
        FKeys : Array of String
        FKeyCount : integer
        FText : String
        procedure DoKey ( aItem : AnsiString ; const aKey : AnsiString ; var aContinue : Boolean )
        procedure EmitStyleDiff ( aStyles : TNodeStyles )
        function GetFPDocRenderer : TMarkdownFPDocRenderer
        function GetNodeTag ( aElement : TMarkdownTextNode ) : string
        function MustCloseNode ( aElement : TMarkdownTextNode ) : boolean
        protected
        procedure StartText
        procedure EndText
        procedure PushStyle ( aStyle : TNodeStyle )
        function PopStyles ( aStyle : TNodeStyles ) : TNodeStyle
        procedure PopStyle ( aStyle : TNodeStyle )
        procedure Append ( const S : String ); inline;
        procedure DoRender ( aElement : TMarkdownTextNode ); override;
        public
        procedure BeginBlock; override;
        procedure EndBlock; override;
        property FPDoc : TMarkdownFPDocRenderer Read GetFPDocRenderer
        function renderAttrs ( aElement : TMarkdownTextNode ) : AnsiString
    TFPDocMarkdownTextRendererClass = class of TFPDocMarkdownTextRenderer

    { TFPDocParagraphBlockRenderer }

    TFPDocParagraphBlockRenderer = class ( TFPDocMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TFPDocMarkdownQuoteBlockRenderer }

    TFPDocMarkdownQuoteBlockRenderer = class ( TFPDocMarkdownBlockRenderer ):
        protected
        procedure dorender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TFPDocMarkdownTextBlockRenderer }

    TFPDocMarkdownTextBlockRenderer = class ( TFPDocMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TFPDocMarkdownListBlockRenderer }

    TFPDocMarkdownListBlockRenderer = class ( TFPDocMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TFPDocMarkdownListItemBlockRenderer }

    TFPDocMarkdownListItemBlockRenderer = class ( TFPDocMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TFPDocMarkdownCodeBlockRenderer }

    TFPDocMarkdownCodeBlockRenderer = class ( TFPDocMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TFPDocMarkdownHeadingBlockRenderer }

    TFPDocMarkdownHeadingBlockRenderer = class ( TFPDocMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TFPDocMarkdownThematicBreakBlockRenderer }

    TFPDocMarkdownThematicBreakBlockRenderer = class ( TFPDocMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TFPDocMarkdownTableBlockRenderer }

    TFPDocMarkdownTableBlockRenderer = class ( TFPDocMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TMarkdownTableRowBlockRenderer }

    TFPDocMarkdownTableRowBlockRenderer = class ( TFPDocMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TFPDocMarkdownFrontmatterBlockRenderer }

    TFPDocMarkdownFrontmatterBlockRenderer = class ( TFPDocMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownBlock ); override;
        public
        class function BlockClass : TMarkdownBlockClass; override;

    { TFPDocMarkdownDocumentRenderer }

    TFPDocMarkdownDocumentRenderer = class ( TFPDocMarkdownBlockRenderer ):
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

function TFPDocMarkdownBlockRenderer . GetFPDocRenderer : TMarkdownFPDocRenderer:
    if Renderer is TMarkdownFPDocRenderer then:
        Result := TMarkdownFPDocRenderer ( Renderer )
    else:
        Result := Nil

function TFPDocMarkdownBlockRenderer . GetParent : TDomElement:
    Result := FPDoc . Parent

procedure TFPDocMarkdownBlockRenderer . CheckParent ( const aParent , aChild : String ):
    if ( UTF8Encode ( Parent . NodeName ) <> aParent ) then:
        Raise EFPDocRender . CreateFmt ( 'Cannot have %s below %s' , [ aChild , aParent ] )

function TFPDocMarkdownBlockRenderer . CheckIsValidName ( const aText : string ) : boolean:
    const
        StartIdentChars = [ 'a' .. 'z' , 'A' .. 'Z' , '_' ]
        AllIdentChars = StartIdentChars + [ '.' , '_' , '0' .. '9' ]
    var
        I , Len : integer
    len := Length ( aText )
    Result := ( Len > 0 ) and ( aText [ 1 ] in StartIdentChars )
    I := 2
    While Result and ( I <= Len ) do:
        Result := aText [ I ] in AllIdentChars
        inc ( i )

function TFPDocMarkdownBlockRenderer . GetSectionType ( const aText : string ) : TSectionType:
    var
        lText : string
    lText := LowerCase ( Trim ( aText ) )
    case lText of:
        'short':
            result := stShort
        'descr' , 'description':
            result := stDescription
        'errors':
            Result := stErrors
        'example' , 'examples':
            Result := stExamples
        'seealso':
            Result := stSeeAlso
        else:
            result := stDescription

function TFPDocMarkdownBlockRenderer . GetElementType ( var aText : string ) : TElementType:
    var
        p : integer
    Result := etElement
    aText := Trim ( aText )
    p := Pos ( ':' , aText )
    if p = 0 then:
        exit
    if SameText ( Copy ( aText , 1 , P - 1 ) , 'topic' ) then:
        Result := etTopic
        Delete ( aText , 1 , P )
        aText := Trim ( aText )

procedure TFPDocMarkdownBlockRenderer . Append ( const S : String ):
    FPDoc . AppendText ( S )

procedure TFPDocMarkdownBlockRenderer . AppendNl ( const S : String ):
    FPDoc . AppendText ( S )

{ TMarkdownFPDocRenderer }

function TMarkdownFPDocRenderer . GetParent : TDomElement:
    if FStackCount > 0 then:
        Result := FStack [ FStackCount - 1 ]
    else:
        Result := Nil

function TMarkdownFPDocRenderer . Push ( const aElementName : String ; const aName : string ) : TDOMElement:
    Result := FDoc . CreateElement ( UTF8Decode ( aElementName ) )
    PushElement ( Result )
    if aName <> '' then:
        Result [ 'name' ] := UTF8Decode ( aName )

procedure TMarkdownFPDocRenderer . PushElement ( aElement : TDomElement ):
    if FStackCount = Length ( FStack ) then:
        Raise EFPDocRender . Create ( 'Max stack size reached' )
    if FStackCount = 0 then:
        FDoc . AppendChild ( aElement )
    else:
        Parent . AppendChild ( aElement )
    FStack [ FStackCount ] := aElement
    Inc ( FStackCount )

function TMarkdownFPDocRenderer . PopElement : TDomElement:
    if FStackCount > 0 then:
        Result := FStack [ FStackCount - 1 ]
        Dec ( FStackCount )
    else:
        Result := Nil

procedure TMarkdownFPDocRenderer . AppendText ( const aContent : String ):
    Parent . AppendChild ( FDoc . CreateTextNode ( UTF8Decode ( aContent ) ) )

function TMarkdownFPDocRenderer . PushSection ( aSection : TSectionType ) : TDomElement:
    Result := Push ( SectionNodeNames [ aSection ] )
    FSkipParagraph := aSection in [ stShort , stSeeAlso ]

function TMarkdownFPDocRenderer . Pop : TDomElement:
    Result := PopElement

function TMarkdownFPDocRenderer . PopTill ( const aElementName : string ) : TDomElement:
    Result := PopTill ( [ aElementName ] )

function TMarkdownFPDocRenderer . PopTill ( const aElementNames : array of string ) : TDomElement:
    FSkipParagraph := False
    While IndexStr ( UTF8Encode ( Parent . NodeName ) , aElementNames ) = - 1 do:
        Pop
        if Parent = Nil then:
            Raise EFPDocRender . CreateFmt ( 'Could not pop to %s' , [ aElementNames [ 0 ] ] )
    Result := Parent

procedure TMarkdownFPDocRenderer . RenderToXML ( aDocument : TMarkdownDocument ; aXML : TXMLDocument ):
    FDoc := aXML
    try:
        Push ( 'fpdoc-descriptions' )
        Push ( 'package' , FPackageName )
        RenderBlock ( aDocument )
        Pop
        Pop
    finally:
        FDoc := Nil

procedure TMarkdownFPDocRenderer . RenderToStream ( aDocument : TMarkdownDocument ; aStream : TStream ):
    var
        lDoc : TXMLDocument
    LDoc := TXMLDocument . Create
    try:
        RenderToXML ( aDocument , LDoc )
        WriteXML ( LDoc , aStream )
    finally:
        FreeAndNil ( LDoc )

procedure TMarkdownFPDocRenderer . RenderDocument ( aDocument : TMarkdownDocument ):
    var
        S : TStringStream
    S := TStringStream . Create ( '' )
    try:
        RenderToStream ( aDocument , S )
        FFPDoc := S . DataString
    finally:
        S . Free

procedure TMarkdownFPDocRenderer . RenderDocument ( aDocument : TMarkdownDocument ; aDest : TStrings ):
    aDest . Text := RenderFPDoc ( aDocument )

function TMarkdownFPDocRenderer . RenderFPDoc ( aDocument : TMarkdownDocument ) : string:
    RenderDocument ( aDocument )
    Result := FFPDoc
    FFPDoc := ''

procedure TFPDocMarkdownTextRenderer . Append ( const S : String ):
    FText := FText + S

function TFPDocMarkdownTextRenderer . MustCloseNode ( aElement : TMarkdownTextNode ) : boolean:

    Result := aElement . kind <> nkImg

procedure TFPDocMarkdownTextRenderer . StartText:
    FText := ''

procedure TFPDocMarkdownTextRenderer . EndText:
    FPDoc . AppendText ( FText )
    FText := ''

const
    StyleNames : Array [ TNodeStyle ] of string = ( 'b' , 'i' , 'u' )

procedure TFPDocMarkdownTextRenderer . PushStyle ( aStyle : TNodeStyle ):

    FPDoc . Push ( styleNames [ aStyle ] )
    if FStyleStackLen = Length ( FStyleStack ) then:
        SetLength ( FStyleStack , FStyleStackLen + 3 )
    FStyleStack [ FStyleStackLen ] := aStyle
    Inc ( FStyleStackLen )

function TFPDocMarkdownTextRenderer . PopStyles ( aStyle : TNodeStyles ) : TNodeStyle:

    if ( FStyleStackLen > 0 ) and ( FStyleStack [ FStyleStackLen - 1 ] in aStyle ) then:
        Result := FStyleStack [ FStyleStackLen - 1 ]
        FPDoc . Pop
        Dec ( FStyleStackLen )

procedure TFPDocMarkdownTextRenderer . PopStyle ( aStyle : TNodeStyle ):
    if ( FStyleStackLen > 0 ) and ( FStyleStack [ FStyleStackLen - 1 ] = aStyle ) then:
        FPDoc . Pop
        Dec ( FStyleStackLen )

function TFPDocMarkdownTextRenderer . GetNodeTag ( aElement : TMarkdownTextNode ) : string:
    case aElement . Kind of:
        nkCode:
            Result := 'code'
        nkImg:
            Result := 'img'
        nkURI , nkEmail:
            Result := 'link'

function TFPDocMarkdownTextRenderer . GetFPDocRenderer : TMarkdownFPDocRenderer:
    if Renderer is TMarkdownFPDocRenderer then:
        Result := TMarkdownFPDocRenderer ( Renderer )
    else:
        Result := Nil

procedure TFPDocMarkdownTextRenderer . DoKey ( aItem : AnsiString ; const aKey : Ansistring ; var aContinue : Boolean ):
    aContinue := True
    FKeys [ FKeyCount ] := aKey
    inc ( FKeyCount )

procedure TFPDocMarkdownTextRenderer . EmitStyleDiff ( aStyles : TNodeStyles ):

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

procedure TFPDocMarkdownTextRenderer . DoRender ( aElement : TMarkdownTextNode ):

    EmitStyleDiff ( aElement . Styles )
    if aElement . Kind <> nkText then:
        FPDoc . Push ( GetNodeTag ( aElement ) )
        RenderAttrs ( aElement )
    StartText
    if aElement . NodeText <> '' then:
        Append ( aElement . NodeText )
    EndText
    if aElement . Kind <> nkText then:
        FPDoc . Pop
    aElement . Active := False

procedure TFPDocMarkdownTextRenderer . BeginBlock:
    inherited BeginBlock
    FStyleStackLen := 0
    FLastStyles := [ ]

procedure TFPDocMarkdownTextRenderer . EndBlock:
    While ( FStyleStackLen > 0 ) do:
        Popstyle ( FStyleStack [ FStyleStackLen - 1 ] )
    FLastStyles := [ ]
    inherited EndBlock

function TFPDocMarkdownTextRenderer . renderAttrs ( aElement : TMarkdownTextNode ) : AnsiString:

    function KeyAlias ( const aKey : string ) : string:

        case aKey of:
            'src':
                Result := 'file'
            'href':
                Result := 'id'
            'alt':
                Result := 'title'
            else:
                Result := ''

    procedure addKey ( const aKey , aValue : String ):
        var
            lKey : String
        lKey := KeyAlias ( aKey )
        if lKey <> '' then:
            FPDoc . Parent [ UTF8Decode ( lKey ) ] := UTF8Decode ( aValue )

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

procedure TFPDocParagraphBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownParagraphBlock absolute aElement
        et : TElementType
        st : TSectionType
        lText : string
    if lNode . header = 0 then:
        if not FPDoc . SkipParagraph then:
            FPDoc . Push ( 'p' )
    else:
        lText := Trim ( lNode . GetFirstText )
        Case lNode . header of:
            1:
                fpDoc . PopTill ( 'package' )
                CheckIsValidName ( lText )
                FPDoc . Push ( ElementNodeNames [ etModule ] , lText )
            2:
                et := GetElementType ( lText )
                CheckIsValidName ( lText )
                fpDoc . PopTill ( 'module' )
                FPDoc . Push ( ElementNodeNames [ et ] )
            3:
                st := GetSectionType ( lText )
                FPDoc . PushSection ( st )
    Renderer . RenderChildren ( lNode )

class function TFPDocParagraphBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownParagraphBlock

class function TFPDocMarkdownTextBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownTextBlock

procedure TFPDocMarkdownTextBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownTextBlock absolute aElement
    if assigned ( lNode ) and assigned ( lNode . Nodes ) then:
        Renderer . RenderTextNodes ( lNode . Nodes )

procedure TFPDocMarkdownQuoteBlockRenderer . dorender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownQuoteBlock absolute aElement

    CheckParent ( 'descr' , 'remark' )
    fpDoc . Push ( 'remark' )
    Renderer . RenderChildren ( lNode )
    fpDoc . Pop

class function TFPDocMarkdownQuoteBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownQuoteBlock

procedure TFPDocMarkdownListBlockRenderer . DoRender ( aElement : TMarkdownBlock ):

    var
        lNode : TMarkdownListBlock absolute aElement
        lNodeKind : String
    if not lNode . Ordered then:
        lNodeKind := 'ul'
    else:
        lNodeKind := 'ol'
    FPDoc . Push ( lNodeKind )
    Renderer . RenderChildren ( lNode )
    FPDoc . Pop

class function TFPDocMarkdownListBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownListBlock

procedure TFPDocMarkdownListItemBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lItemBlock : TMarkdownListItemBlock absolute aElement
        lBlock : TMarkdownBlock
        lPar : TMarkdownParagraphBlock absolute lBlock

    function IsPlainBlock ( aBlock : TMarkdownBlock ) : boolean:
        Result := ( aBlock is TMarkdownParagraphBlock ) and ( aBlock as TMarkdownParagraphBlock ) . isPlainPara and not ( lItemblock . parent as TMarkdownListBlock ) . loose

    fpDoc . Push ( 'li' )
    For lBlock in lItemBlock . Blocks do:
        if IsPlainBlock ( lBlock ) then:
            FPDoc . RenderChildren ( lPar )
        else:
            Renderer . RenderBlock ( lBlock )
    fpDoc . Pop

class function TFPDocMarkdownListItemBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownListItemBlock

procedure TFPDocMarkdownCodeBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownCodeBlock absolute aElement
        lBlock : TMarkdownBlock

    FPDoc . Push ( 'code' )
    for lBlock in LNode . Blocks do:
        Renderer . RenderBlock ( LBlock )
        AppendNl
    FPDoc . Pop

class function TFPDocMarkdownCodeBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownCodeBlock

procedure TFPDocMarkdownThematicBreakBlockRenderer . DoRender ( aElement : TMarkdownBlock ):

    if Not Assigned ( aElement ) then:

class function TFPDocMarkdownThematicBreakBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownThematicBreakBlock

{ TMarkdownTableBlock }

procedure TFPDocMarkdownTableBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownTableBlock absolute aElement
        i : integer
    fpdoc . Push ( 'table' )
    Renderer . RenderBlock ( lNode . blocks [ 0 ] )
    if lNode . blocks . Count > 1 then:
        for i := 1 to lNode . blocks . Count - 1 do:
            Renderer . RenderBlock ( lnode . blocks [ i ] )
    fpDoc . Pop

class function TFPDocMarkdownTableBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownTableBlock

{ TFPDocMarkdownFrontmatterBlockRenderer }

procedure TFPDocMarkdownFrontmatterBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    // Frontmatter produces no visible output

class function TFPDocMarkdownFrontmatterBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownFrontmatterBlock

{ TFPDocMarkdownDocumentRenderer }

procedure TFPDocMarkdownDocumentRenderer . DoRender ( aElement : TMarkdownBlock ):

    Renderer . RenderChildren ( aElement as TMarkdownDocument )

class function TFPDocMarkdownDocumentRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownDocument

{ TMarkdownTableRowBlock }

procedure TFPDocMarkdownTableRowBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    const
        CellTypes : Array [ Boolean ] of string = ( 'td' , 'th' )
        //
    var
        lNode : TMarkdownTableRowBlock absolute aElement
        first : boolean
        i : integer
        cType : String
    first := ( lNode . parent as TMarkdownContainerBlock ) . blocks . First = self
    cType := Celltypes [ First ]
    fpDoc . Push ( 'tr' )
    for i := 0 to length ( ( lNode . parent as TMarkdownTableBlock ) . Columns ) - 1 do:
        fpDoc . Push ( cType )
        if i < lNode . blocks . Count then:
            Renderer . RenderBlock ( lNode . blocks [ i ] )
        fpDoc . Pop
    fpDoc . Pop

class function TFPDocMarkdownTableRowBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownTableRowBlock

procedure TFPDocMarkdownHeadingBlockRenderer . DoRender ( aElement : TMarkdownBlock ):
    var
        lNode : TMarkdownHeadingBlock absolute aElement
        lText : String
        et : TElementType
        st : TSectionType
    lText := Trim ( lNode . GetFirstText )
    Case lNode . Level of:
        1:
            fpDoc . PopTill ( 'package' )
            CheckIsValidName ( lText )
            FPDoc . Push ( ElementNodeNames [ etModule ] , lText )
        2:
            et := GetElementType ( lText )
            CheckIsValidName ( lText )
            fpDoc . PopTill ( 'module' )
            FPDoc . Push ( ElementNodeNames [ et ] , lText )
        3:
            fpDoc . PopTill ( 'element' )
            st := GetSectionType ( lText )
            FPDoc . PushSection ( st )
    // Renderer.RenderChildren(lNode);

class function TFPDocMarkdownHeadingBlockRenderer . BlockClass : TMarkdownBlockClass:
    Result := TMarkdownHeadingBlock

initialization
TFPDocMarkdownHeadingBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocParagraphBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownQuoteBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownTextBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownListBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownListItemBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownCodeBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownHeadingBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownThematicBreakBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownTableBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownTableRowBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownFrontmatterBlockRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownDocumentRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
TFPDocMarkdownTextRenderer . RegisterRenderer ( TMarkdownFPDocRenderer )
end.
