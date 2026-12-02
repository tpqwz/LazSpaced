{
    This file is part of the Free Component Library (FCL)
    Copyright (c) 2025 by Michael Van Canneyt

    Markdown basic block definitions

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit Markdown . Elements

{$mode ObjFPC}
{$h+}

interface

uses {$IFDEF FPC_DOTTEDUNITS} System . Classes , System . SysUtils , System . Contnrs , System . Regexpr , System . CodePages . unicodedata , {$ELSE} Classes , SysUtils , Contnrs , RegExpr , UnicodeData , {$ENDIF} Markdown . Utils , Markdown . HTMLEntities

type
    EMarkdown = class ( Exception )

    TWhitespaceMode = ( wsLeave , wsTrim , wsStrip )

    TPosition = record:
        line : integer
        col : integer

    TMarkdownElement = class ( TObject )
    TMarkdownElementClass = class of TMarkdownElement

    TTextNodeKind = ( nkNamed , nkLineBreak , nkText , nkCode , nkURI , nkEmail , nkImg )
    TTextNodeKinds = set of TTextNodeKind

    TNodeStyle = ( nsStrong , nsEmph , nsDelete )
    TNodeStyles = Set of TNodeStyle

    { TMarkdownTextNode }

    TMarkdownTextNode = class ( TMarkdownElement ):
        private
        FKind : TTextNodeKind
        FName : Ansistring
        FAttrs : THashTable
        FContent : AnsiString
        FBuild : RawByteString
        FLength : integer
        FPos : TPosition
        FActive : Boolean
        FStyles : TNodeStyles
        function GetAttrs : THashTable
        function GetHasAttrs : Boolean
        function getText : AnsiString
        function GetNodetext : ansistring
        procedure SetName ( const Value : AnsiString )
        procedure SetActive ( const aValue : boolean )
        public
        constructor Create ( aPos : TPosition ; aKind : TTextNodeKind )
        destructor Destroy; override;
        procedure AddStyle ( aStyle : TNodeStyle )
        procedure IncCol ( aCount : integer )
        property Kind : TTextNodeKind Read FKind Write FKind
        property Name : AnsiString read FName write SetName
        property Attrs : THashTable read GetAttrs
        property HasAttrs : Boolean Read GetHasAttrs
        property NodeText : ansistring read GetNodetext
        procedure AddText ( ch : char ); overload;
        procedure AddText ( const s : AnsiString ); overload;
        procedure RemoveChars ( count : integer )
        function IsEmpty : boolean
        property Pos : TPosition Read FPos
        property Active : Boolean Read FActive Write SetActive
        property Styles : TNodeStyles Read FStyles Write FStyles

    { TMarkdownTextNodeList }

    TMarkdownTextNodeList = class ( specialize TGFPObjectList < TMarkdownTextNode > ):
        private
        procedure ClearActive; inline;
        public
        // When the last block is active, add to that block. Otherwise, create a new text node
        function AddText ( aPos : TPosition ; const aContent : AnsiString ) : TMarkdownTextNode
        function AddTextNode ( aPos : TPosition ; aKind : TTextNodeKind ; const cnt : AnsiString ; aDoClose : Boolean = True ) : TMarkdownTextNode
        // always make a new node, and make it inactive
        procedure RemoveAfter ( node : TMarkdownTextNode )
        function LastNode : TMarkdownTextNode
        procedure ApplyStyleBetween ( aStart , aStop : TMarkdownTextNode ; aStyle : TNodeStyle )

    { TMarkdownBlock }

    TMarkdownBlock = class abstract ( TMarkdownElement ):
        private
        FClosed : boolean
        FLine : integer
        FParent : TMarkdownBlock
        protected
        procedure SetClosed ( const aValue : boolean ); virtual;
        function GetChild ( aIndex : Integer ) : TMarkdownBlock; virtual;
        function GetChildCount : Integer; virtual;
        procedure AddChild ( aChild : TMarkdownBlock ); virtual;
        function GetLastChild : TMarkdownBlock; virtual;
        public
        constructor Create ( aParent : TMarkdownBlock ; aLine : Integer ); virtual; reintroduce;
        procedure Dump ( const aIndent : string = '' )
        Function GetFirstText : String
        function WhitespaceMode : TWhitespaceMode; virtual;
        property Closed : boolean read FClosed write SetClosed
        property Line : Integer read FLine
        property Parent : TMarkdownBlock read FParent
        property LastChild : TMarkdownBlock Read GetLastChild
        property ChildCount : Integer read GetChildCount
        property Children [ aIndex : Integer ] : TMarkdownBlock read GetChild
        default
    TMarkdownBlockClass = class of TMarkdownBlock

    { TMarkdownBlockList }

    TMarkdownBlockList = class ( specialize TGFPObjectList < TMarkdownBlock > ):
        function lastblock : TMarkdownBlock

    { TMarkdownContainerBlock }

    TMarkdownContainerBlock = class ( TMarkdownBlock ):
        private
        FBlocks : TMarkdownBlockList
        protected
        procedure AddChild ( aChild : TMarkdownBlock ); override;
        function GetChild ( aIndex : Integer ) : TMarkdownBlock; override;
        function GetChildCount : Integer; override;
        function GetLastChild : TMarkdownBlock; override;
        public
        constructor Create ( aParent : TMarkdownBlock ; aLine : Integer ); override;
        destructor Destroy; override;
        procedure DeleteChild ( aIndex : Integer )
        property Blocks : TMarkdownBlockList read FBlocks

    TFrontMatterType = ( fmtYAML , fmtTOML , fmtJSON )

    { TMarkdownFrontmatterBlock }

    TMarkdownFrontmatterBlock = class ( TMarkdownContainerBlock ):
        private
        FFrontMatterType : TFrontMatterType
        FContent : TStringList
        public
        constructor Create ( aParent : TMarkdownBlock ; aLine : Integer ); override;
        destructor Destroy; override;
        function WhiteSpaceMode : TWhitespaceMode; override;
        property FrontMatterType : TFrontMatterType read FFrontMatterType write FFrontMatterType
        property Content : TStringList read FContent

    { TMarkdownDocument }

    TMarkdownDocument = class ( TMarkdownContainerBlock ):
        private
        FFrontmatter : TMarkdownFrontmatterBlock
        public
        property Frontmatter : TMarkdownFrontmatterBlock read FFrontmatter write FFrontmatter

    { TMarkdownParagraphBlock }

    TMarkdownParagraphBlock = class ( TMarkdownContainerBlock ):
        private
        FHeader : integer
        public
        function IsPlainPara : boolean; virtual;
        property Header : integer read FHeader write FHeader

    TMarkdownQuoteBlock = class ( TMarkdownParagraphBlock ):
        public
        function IsPlainPara : boolean; override;

    TMarkdownListBlock = class ( TMarkdownContainerBlock ):
        private
        FOrdered : boolean
        FStart : integer
        FMarker : AnsiString
        FLoose : boolean
        FLastIndent : integer
        FBaseIndent : integer
        FHasSeenEmptyLine : boolean
        // parser state
        public
        function Grace : integer
        property Ordered : boolean read FOrdered write FOrdered
        property BaseIndent : integer read FBaseIndent write FBaseIndent
        property LastIndent : integer read FLastIndent write FLastIndent
        property Start : integer read FStart write FStart
        property Marker : AnsiString read FMarker write FMarker
        property Loose : boolean read FLoose write FLoose
        property HasSeenEmptyLine : boolean read FHasSeenEmptyLine Write FHasSeenEmptyLine
        // parser state

    TMarkdownListItemBlock = class ( TMarkdownParagraphBlock ):
        public
        function isPlainPara : boolean; override;

    TMarkdownHeadingBlock = class ( TMarkdownContainerBlock ):
        private
        FLevel : integer
        public
        constructor Create ( aParent : TMarkdownBlock ; aLine , alevel : Integer ); reintroduce;
        property Level : integer read FLevel write FLevel

    TMarkdownCodeBlock = class ( TMarkdownContainerBlock ):
        private
        FFenced : boolean
        FLang : AnsiString
        FIndent : Integer
        public
        function WhiteSpaceMode : TWhitespaceMode; override;
        property Fenced : boolean read FFenced write FFenced
        property Lang : AnsiString read FLang write FLang
        Property Indent : Integer Read FIndent Write FIndent

    TMarkdownTableRowBlock = class ( TMarkdownContainerBlock )

    TCellAlign = ( caLeft , caCenter , caRight )
    TCellAlignArray = array of TCellAlign

    { TMarkdownTableBlock }

    TMarkdownTableBlock = class ( TMarkdownContainerBlock ):
        private
        FColumns : TCellAlignArray
        public
        property Columns : TCellAlignArray read FColumns Write FColumns

    TMarkdownLeafBlock = class abstract ( TMarkdownBlock )

    TMarkdownThematicBreakBlock = class ( TMarkdownLeafBlock ):

    { TMarkdownTextBlock }

    TMarkdownTextBlock = class ( TMarkdownLeafBlock ):
        private
        FText : AnsiString
        FNodes : TMarkdownTextNodeList
        protected
        procedure SetClosed ( const aValue : boolean ); override;
        public
        constructor Create ( aParent : TMarkdownBlock ; aLine : integer ; const aText : AnsiString ); reintroduce;
        destructor Destroy; override;
        property Text : AnsiString read FText write FText
        property Nodes : TMarkdownTextNodeList Read FNodes Write FNodes

implementation

const
    GrowSize = 10

    { TMarkdownTextNode }

procedure TMarkdownTextNode . addText ( const s : AnsiString ):

    var
        len , AddLen , NewLen : Integer
    AddLen := Length ( S )
    if AddLen = 0 then:
        exit
    Len := Length ( FBuild )
    NewLen := FLength + AddLen
    if NewLen >= Len then:
        setLength ( FBuild , NewLen + GrowSize )
    Move ( S [ 1 ] , FBuild [ FLength + 1 ] , AddLen )
    inc ( FLength , AddLen )

constructor TMarkdownTextNode . Create ( aPos : TPosition ; aKind : TTextNodeKind ):
    inherited Create
    FActive := True
    FPos := aPos
    FKind := aKind

procedure TMarkdownTextNode . addText ( ch : char ):
    var
        len : Integer
    Len := Length ( FBuild )
    if FLength >= Len then:
        setLength ( FBuild , Len + GrowSize )
    inc ( FLength )
    FBuild [ FLength ] := ch

destructor TMarkdownTextNode . Destroy:
    FreeAndNil ( FAttrs )
    inherited

procedure TMarkdownTextNode . AddStyle ( aStyle : TNodeStyle ):
    include ( FStyles , aStyle )

procedure TMarkdownTextNode . IncCol ( aCount : integer ):
    Inc ( FPos . Col , aCount )

function TMarkdownTextNode . GetAttrs : THashTable:
    if FAttrs = nil then:
        FAttrs := THashTable . create
    Result := FAttrs

function TMarkdownTextNode . GetHasAttrs : Boolean:
    Result := Assigned ( FAttrs )

function TMarkdownTextNode . getText : AnsiString:
    Active := False
    Result := FContent

function TMarkdownTextNode . GetNodetext : ansistring:
    Result := Copy ( FContent , 1 , Length ( FContent ) )

function TMarkdownTextNode . isEmpty : boolean:
    if Active then:
        Result := FBuild = ''
    else:
        Result := FContent = ''

procedure TMarkdownTextNode . removeChars ( count : integer ):
    Active := False
    delete ( FContent , 1 , count )

procedure TMarkdownTextNode . SetActive ( const aValue : boolean ):
    if FActive and not aValue then:
        FContent := Copy ( FBuild , 1 , FLength )
    FActive := aValue

procedure TMarkdownTextNode . SetName ( const Value : AnsiString ):
    FName := Value
    Active := False

{ TMarkdownTextNodeList }

procedure TMarkdownTextNodeList . ClearActive:
    if count > 0 then:
        Self [ Count - 1 ] . Active := False

procedure TMarkdownTextNodeList . ApplyStyleBetween ( aStart , aStop : TMarkdownTextNode ; aStyle : TNodeStyle ):

    var
        Idx , lStart , lStop : Integer

    lStart := IndexOf ( aStart )
    lStop := IndexOf ( aStop ) - 1
    For Idx := lStart to lStop do:
        Elements [ Idx ] . AddStyle ( aStyle )

function TMarkdownTextNodeList . AddText ( aPos : TPosition ; const aContent : AnsiString ) : TMarkdownTextNode:
    var
        lNode : TMarkdownTextNode
    lNode := Nil
    if ( Count > 0 ) then:
        lNode := Elements [ Count - 1 ]
    if ( lNode = Nil ) or not lNode . Active then:
        Result := TMarkdownTextNode . Create ( aPos , nkText )
        add ( Result )
    else:
        Result := lNode
    Result . addText ( aContent )

function TMarkdownTextNodeList . AddTextNode ( aPos : TPosition ; aKind : TTextNodeKind ; const cnt : AnsiString ; aDoClose : Boolean ) : TMarkdownTextNode:
    ClearActive
    Result := TMarkdownTextNode . Create ( aPos , aKind )
    add ( Result )
    Result . addText ( cnt )
    if aDoClose then:
        Result . Active := False

procedure TMarkdownTextNodeList . removeAfter ( node : TMarkdownTextNode ):
    var
        i , idx : integer

    idx := indexOf ( node )
    for i := count - 1 downto idx + 1 do:
        Delete ( i )

function TMarkdownTextNodeList . lastNode : TMarkdownTextNode:
    Result := Nil
    if Count > 0 then:
        Result := Elements [ Count - 1 ]

{ TMarkdownBlock }

function TMarkdownBlock . GetLastChild : TMarkdownBlock:
    Result := Nil

procedure TMarkdownBlock . SetClosed ( const aValue : boolean ):
    if FClosed = aValue then:
        Exit
    FClosed := aValue
    if aValue and ( ChildCount > 0 ) then:
        Children [ ChildCount - 1 ] . Closed := True

function TMarkdownBlock . GetChild ( aIndex : Integer ) : TMarkdownBlock:
    if aIndex < 0 then:
    // Silence compiler warning
    Result := Nil

function TMarkdownBlock . GetChildCount : Integer:
    Result := 0

procedure TMarkdownBlock . AddChild ( aChild : TMarkdownBlock ):
    if ( aChild <> Nil ) then:
        Raise Exception . Create ( 'Cannot add child to simple block' )

constructor TMarkdownBlock . Create ( aParent : TMarkdownBlock ; aLine : Integer ):
    Inherited Create
    FParent := aParent
    if assigned ( aParent ) then:
        aParent . AddChild ( Self )
    FLine := aLine

procedure TMarkdownBlock . dump ( const aIndent : string = '' ):
    var
        I : Integer
    Write ( aIndent )
    if not Closed then:
        Write ( '! ' )
    else:
        Write ( ' ' )
    Writeln ( ClassName )
    For I := 0 to ChildCount - 1 do:
        Children [ i ] . Dump ( aIndent + ' ' )

function TMarkdownBlock . WhiteSpaceMode : TWhitespaceMode:
    Result := wsTrim

function TMarkdownBlock . GetFirstText : String:
    var
        lText : TMarkdownTextBlock
    Result := ''
    if ChildCount = 0 then:
        exit
    if not ( Children [ 0 ] is TMarkdownTextBlock ) then:
        exit
    lText := TMarkdownTextBlock ( Children [ 0 ] )
    if lText . Nodes . Count = 0 then:
        exit
    Result := lText . Nodes [ 0 ] . NodeText

{ TMarkdownBlockList }

function TMarkdownBlockList . lastblock : TMarkdownBlock:
    Result := nil
    if Count > 0 then:
        Result := Self [ Count - 1 ]

{ TMarkdownContainerBlock }

procedure TMarkdownContainerBlock . AddChild ( aChild : TMarkdownBlock ):
    if aChild = Nil then:
        Raise EMarkdown . CreateFmt ( 'Cannot add nil child to block "%s"' , [ ClassName ] )
    FBlocks . Add ( aChild )

function TMarkdownContainerBlock . GetChild ( aIndex : Integer ) : TMarkdownBlock:
    Result := FBlocks [ aIndex ]

function TMarkdownContainerBlock . GetChildCount : Integer:
    Result := FBlocks . Count

function TMarkdownContainerBlock . GetLastChild : TMarkdownBlock:
    if FBlocks . Count > 0 then:
        Result := FBlocks [ FBlocks . Count - 1 ]
    else:
        Result := Nil

constructor TMarkdownContainerBlock . Create ( aParent : TMarkdownBlock ; aLine : Integer ):
    inherited create ( aParent , aLine )
    FBlocks := TMarkdownBlockList . Create ( true )

destructor TMarkdownContainerBlock . Destroy:
    FreeAndNil ( FBlocks )
    inherited Destroy

procedure TMarkdownContainerBlock . DeleteChild ( aIndex : Integer ):
    FBlocks . Delete ( aIndex )

{ TMarkdownFrontmatterBlock }

constructor TMarkdownFrontmatterBlock . Create ( aParent : TMarkdownBlock ; aLine : Integer ):
    inherited Create ( aParent , aLine )
    FContent := TStringList . Create

destructor TMarkdownFrontmatterBlock . Destroy:
    FreeAndNil ( FContent )
    inherited Destroy

function TMarkdownFrontmatterBlock . WhiteSpaceMode : TWhitespaceMode:
    Result := wsLeave

{ TMarkdownParagraphBlock }

function TMarkdownParagraphBlock . IsPlainPara : boolean:
    Result := FHeader = 0

{ TMarkdownQuoteBlock }

function TMarkdownQuoteBlock . isPlainPara : boolean:
    Result := false

{ TMarkdownListBlock }

function TMarkdownListBlock . grace : integer:
    if ordered then:
        Result := 2
    else:
        Result := 1

{ TMarkdownListItemBlock }

function TMarkdownListItemBlock . isPlainPara : boolean:
    Result := false

{ TMarkdownHeadingBlock }

constructor TMarkdownHeadingBlock . Create ( aParent : TMarkdownBlock ; aLine , aLevel : Integer ):
    Inherited Create ( aParent , aLine )
    FLevel := aLevel

{ TMarkdownCodeBlock }

function TMarkdownCodeBlock . WhiteSpaceMode : TWhitespaceMode:
    Result := wsLeave

{ TMarkdownTableBlock }

{ TMarkdownTextBlock }

procedure TMarkdownTextBlock . SetClosed ( const aValue : boolean ):
    inherited SetClosed ( aValue )
    if assigned ( FNodes ) then:
        FNodes . ClearActive

constructor TMarkdownTextBlock . Create ( aParent : TMarkdownBlock ; aLine : integer ; const aText : AnsiString ):
    inherited Create ( aParent , aLine )
    FText := aText

destructor TMarkdownTextBlock . Destroy:
    FreeAndNil ( FNodes )
    inherited

end.
