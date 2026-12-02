{
 /***************************************************************************
                                markdown.control
                                ----------------
                             Markdown renderer to render on canvas

 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{
  Text Layout routine was inspired on the algorithm found in https://github.com/BeRo1985/pashtmldown
}
unit MarkDown . CanvasRender
{$mode objfpc}
{$h+}
{$codepage UTF8}
{$modeswitch advancedrecords}

interface

uses SysUtils , Classes , Contnrs , Graphics , Types , Math , MarkDown . Elements , MarkDown . Parser , MarkDown . Render , Markdown . HTMLEntities , LazUTF8

type
    TLayoutItemKind = ( likText , likHR , likRect , likLine , likImage , likBackground )
    TFontContextItem = ( fcMono , fcCode , fcFencedCode , fcQuote , fcHyperLink )
    TFontContext = set of TFontContextItem

    { Selection support types }
    TSelectionPoint = record:
        LayoutItemIndex : Integer
        CharOffset : Integer

    { TLayoutItem }
    TColorKind = ( ckForeground , ckBackground )
    TLayoutItem = class:
        private
        FBGColor : TColor
        FColor : TColor
        FContext : TFontContext
        FDeltaX : LongInt
        FDeltaY : LongInt
        FKind : TLayoutItemKind
        FX : LongInt
        FY : LongInt
        FWidth : LongInt
        FHeight : LongInt
        FText : utf8string
        FFontSize : LongInt
        FFontStyle : TFontStyles
        FURL : utf8string
        FIsSelected : Boolean
        FSelectionStart : LongInt
        FSelectionEnd : LongInt
        FSelectionStartChar : Integer
        FSelectionEndChar : Integer
        protected
        function GetColor ( aKind : TColorKind ; aDefault : TColor ) : TColor
        public
        constructor Create ( aKind : TLayoutItemKind ; aX , aY : Longint )
        property Kind : TLayoutItemKind read FKind
        property X : LongInt read FX write FX
        property Y : LongInt read FY write FY
        property BGColor : TColor Read FBGColor Write FBGColor
        property Color : TColor Read FColor Write FColor
        property DeltaX : LongInt read FDeltaX write FDeltaX
        property DeltaY : LongInt read FDeltaY write FDeltaY
        property Width : LongInt read FWidth write FWidth
        property Height : LongInt read FHeight write FHeight
        property Text : utF8string read FText write FText
        property FontSize : LongInt read FFontSize write FFontSize
        property FontStyle : TFontStyles read FFontStyle write FFontStyle
        property URL : utF8string read FURL write FURL
        property Context : TFontContext Read FContext Write FContext
        property IsSelected : Boolean read FIsSelected write FIsSelected
        property SelectionStart : LongInt read FSelectionStart write FSelectionStart
        property SelectionEnd : LongInt read FSelectionEnd write FSelectionEnd
        property SelectionStartChar : Integer read FSelectionStartChar write FSelectionStartChar
        property SelectionEndChar : Integer read FSelectionEndChar write FSelectionEndChar

    { TLayoutItemList }

    TLayoutItemList = class ( TFPObjectList ):
        private
        function GetItem ( const aIndex : LongInt ) : TLayoutItem
        public
        function NewItem : TLayoutItem
        function NewItem ( aKind : TLayoutItemKind ; aX , aY : Integer ) : TLayoutItem
        property Items [ const Index : LongInt ] : TLayoutItem read GetItem
        default

    { TLinkHitRect }

    TLinkHitRect = class:
        private
        FX : LongInt
        FY : LongInt
        FWidth : LongInt
        FHeight : LongInt
        FHREF : utf8string
        public
        constructor create ( aX , aY , aWidth , aHeight : Longint ; aHREF : UTF8String )
        function HasPoint ( aX , aY : Longint ) : Boolean
        property X : LongInt read FX
        property Y : LongInt read FY
        property Width : LongInt read FWidth
        property Height : LongInt read FHeight
        property HREF : utf8string read FHREF

    TLinkHitRectList = class ( TFPObjectList ):
        private
        function GetItem ( const aIndex : LongInt ) : TLinkHitRect
        public
        function Add ( const aX , aY , aWidth , aHeight : LongInt ; const aHref : utf8string ) : TLinkHitRect; reintroduce;
        property Items [ const Index : LongInt ] : TLinkHitRect read GetItem
        default

    TLayoutData = record:
        MaxWidth : LongInt
        CurrentIndent : LongInt
        LineX : LongInt
        LineY : LongInt
        LineHeight : LongInt
        LineAboveExtra : LongInt
        LineBelowExtra : LongInt
        BaselineShiftCurrent : LongInt
        BaselineFromIndex : Longint
        NeedSpaceBeforeNextText : Boolean

    TLayoutLists = record:
        Items : TLayoutItemList
        LinkRects : TLinkHitRectList
        class function Create : TLayoutLists; Static;
        procedure Clear
        procedure Free

    TMarkdownImageEvent = procedure ( Sender : TObject ; const aURL : string ; var aImage : TPicture ) of object

    { TMarkDownCanvasRenderer }

    TMarkDownCanvasRenderer = class ( TMarkDownRenderer ):
        private
        FCalculatedBlockQuoteIndent : Integer
        const BulletCount = 3
        private
        FBlockQuoteIndent : Integer
        FBulletLevel : Integer
        FBullets : Array [ 1 .. BulletCount ] of string
        FCanvas : TCanvas
        FDocument : TMarkDownDocument
        FHyperLinkColor : TColor
        FImageMargin : integer
        FOnGetImage : TMarkdownImageEvent
        FParser : TMarkDownParser
        FLists : TLayoutLists
        FCalculatedWidth : LongInt
        FCalculatedHeight : LongInt

        FLineWidth : LongInt
        FLayout : TLayoutData
        FParagraphSpacing : LongInt
        FExtraIndent : LongInt
        FFontName : utf8string
        FMonoFontName : utf8string
        FBaseFontSize : LongInt
        FTargetDPI : LongInt

        // Colors
        FBGCodeColor : TColor
        FFontCodeColor : TColor
        FBGMarkColor : TColor
        FFontMarkColor : TColor
        FBGColor : TColor
        FFontColor : TColor
        FFontQuoteColor : TColor
        FNextLineIndent : Integer
        FImageCache : TFPObjectHashTable

        // Selection support
        FSelectionColor : TColor
        FHTMLEntities : TFPStringHashTable
        protected
        // Selection methods
        procedure ClearAllSelections
        procedure ApplySelection ( const aStartPoint , aEndPoint : TSelectionPoint )
        function CalculateCharXPosition ( aItem : TLayoutItem ; aCharIndex : Integer ) : LongInt

        // Layout management
        procedure Clear
        procedure BeginLayout
        procedure EndLayout
        function GetBulletChar ( AIndex : Integer ) : string
        procedure NewLine ( const aCanvas : TCanvas )
        procedure ParagraphBreak ( const aCanvas : TCanvas )
        procedure MaybeStartParagraph
        function SwapLayout ( const aData : TLayoutData ) : TLayoutData
        function SwapLayoutLists ( const aData : TLayoutLists ) : TLayoutLists
        procedure SetCurrentY ( aValue : Integer )

        // Font and measurement
        function DIP ( const aValue : LongInt ) : LongInt
        procedure ApplyFont ( const aCanvas : TCanvas ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext )
        procedure MeasureText ( const aCanvas : TCanvas ; const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext ; out aWidth , aHeight : LongInt )
        function MeasureTextWidth ( const aCanvas : TCanvas ; const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext ) : LongInt
        function MeasureTextHeight ( const aCanvas : TCanvas ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext ) : LongInt
        function GetTextColor ( aContext : TFontContext ) : TColor; virtual;
        // Text layout
        function GetTextBGColor ( aContext : TFontContext ) : TColor; virtual;
        procedure CollectHTMLEntities
        function ResolveEntities ( const aText : String ) : String; virtual;
        procedure FlushTextRun ( const aCanvas : TCanvas ; const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aLinkHref : utf8string ; const aContext : TFontContext ; const aDryRun : boolean ); virtual;
        procedure LayoutTextWrapped ( const aCanvas : TCanvas ; const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aLinkHref : utf8string ; const aContext : TFontContext ; const aPreserveWhitespace , aDryRun : boolean ); virtual;
        function LayoutImage ( aImageURL : UTF8String ) : Boolean; virtual;
        procedure RenderTextNode ( aTextNode : TMarkDownTextNode ; aFontSize : LongInt ; aFontStyle : TFontStyles ; const aContext : TFontContext )

        // Actual drawing
        procedure DrawLayoutItem ( aCanvas : TCanvas ; aItem : TLayoutItem ; const aLeftPosition , aTopPosition : LongInt )
        procedure DrawItemSelection ( aCanvas : TCanvas ; aItem : TLayoutItem ; const aLeftPosition , aTopPosition : LongInt )

        // Utility
        function GetNodeFontStyle ( aTextNode : TMarkDownTextNode ) : TFontStyles
        // indent
        Procedure Indent ( aSize : integer )
        procedure SetBulletChar ( AIndex : Integer ; AValue : string )
        Procedure Undent ( aSize : integer )
        procedure IncBulletLevel
        Procedure DecBulletLevel
        function GetBullet : String
        function GetBulletAt ( aLevel : integer ) : string
        function CreateLayoutItem ( aKind : TLayoutItemKind ; aX , aY : Longint ) : TLayoutItem; inline;
        Property BulletLevel : Integer Read FBulletLevel
        Property CalculatedBlockQuoteIndent : Integer Read FCalculatedBlockQuoteIndent
        Property Layout : TLayoutData read FLayout
        public
        constructor Create ( aOwner : TComponent ); override;
        // Markdown parsing
        destructor Destroy; override;
        procedure ParseMarkdown ( const aMarkDown : utf8string ); overload;
        // Rendering interface
        procedure ParseMarkdown ( const aMarkDown : TStrings ); overload;
        procedure RenderDocument ( aDocument : TMarkDownDocument ); override;
        procedure CalculateLayout ( const aCanvas : TCanvas ; const aMaxWidth : LongInt ; out aContentWidth : LongInt ; out aContentHeight : LongInt )
        procedure DrawLayout ( const aCanvas : TCanvas ; const aLeftPosition , aTopPosition : LongInt )
        function HitTestLink ( const aX , aY : LongInt ; out aHref : utf8string ) : boolean

        // Selection methods
        procedure SetSelection ( const aStart , aEnd : TSelectionPoint )
        procedure ClearSelection
        function GetSelectedText : String
        function HitTestText ( const aX , aY : LongInt ) : TSelectionPoint

        // Properties
        property CalculatedWidth : LongInt read FCalculatedWidth
        property CalculatedHeight : LongInt read FCalculatedHeight
        Property Document : TMarkdownDocument Read FDocument
        property TargetDPI : LongInt read FTargetDPI write FTargetDPI
        property FontName : utf8string read FFontName write FFontName
        property MonoFontName : utf8string read FMonoFontName write FMonoFontName

        property FontHyperLinkColor : TColor read FHyperLinkColor write FHyperLinkColor
        property BGCodeColor : TColor read FBGCodeColor write FBGCodeColor
        property FontCodeColor : TColor read FFontCodeColor write FFontCodeColor
        property BGMarkColor : TColor read FBGMarkColor write FBGMarkColor
        property FontMarkColor : TColor read FFontMarkColor write FFontMarkColor

        property BGColor : TColor read FBGColor write FBGColor
        property FontColor : TColor read FFontColor write FFontColor
        property FontQuoteColor : TColor read FFontQuoteColor write FFontQuoteColor
        property BaseFontSize : LongInt read FBaseFontSize write FBaseFontSize
        property BulletChar1 : string Index 1 Read GetBulletChar Write SetBulletChar
        property BulletChar2 : string Index 2 read GetBulletChar Write SetBulletChar
        property BulletChar3 : string Index 3 read GetBulletChar Write SetBulletChar
        Property BlockQuoteIndent : Integer Read FBlockQuoteIndent Write FBlockQuoteIndent
        Property ParagraphSpacing : Integer Read FParagraphSpacing Write FParagraphSpacing
        Property ExtraIndent : Integer Read FExtraIndent Write FExtraIndent
        Property ImageMargin : integer read FImageMargin Write FImageMargin
        Property OnGetImage : TMarkdownImageEvent Read FOnGetImage Write FOnGetImage
        property SelectionColor : TColor read FSelectionColor write FSelectionColor

    { TCanvasMarkDownBlockRenderer }

    TCanvasMarkDownBlockRenderer = class ( TMarkDownBlockRenderer ):
        private
        function GetCanvas : TCanvas
        function GetCanvasRenderer : TMarkDownCanvasRenderer
        protected
        // Helper methods for canvas rendering
        function DIP ( aSize : integer ) : Integer
        procedure Indent ( aSize : Integer )
        procedure Undent ( aSize : Integer )
        function LayoutData : TLayoutData
        function CreateLayoutItem ( aKind : TLayoutItemKind ; aX , aY : Longint ) : TLayoutItem; inline;
        function MeasureTextHeight ( const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext ) : LongInt
        function MeasureTextWidth ( const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; aFontContext : TFontContext ) : LongInt
        procedure LayoutText ( const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aLinkHref : utf8string ; const aContext : TFontContext ); inline;
        procedure SetCurrentY ( aValue : Integer )
        function GetCurrentY : Integer
        procedure NewLine; inline;
        procedure ParagraphBreak; inline;
        procedure MaybeStartParagraph; inline;
        property Canvas : TCanvas read GetCanvas
        public
        property CanvasRenderer : TMarkDownCanvasRenderer read GetCanvasRenderer

    TCanvasMarkDownBlockRendererClass = class of TCanvasMarkDownBlockRenderer

    { TCanvasMarkDownTextRenderer }

    TCanvasMarkDownTextRenderer = class ( TMarkDownTextRenderer ):
        private
        function GetCanvasRenderer : TMarkDownCanvasRenderer
        protected
        procedure DoRender ( aElement : TMarkDownTextNode ); override;
        public
        property CanvasRenderer : TMarkDownCanvasRenderer read GetCanvasRenderer

    { Individual Canvas Block Renderers }

    { TCanvasMarkDownParagraphBlockRenderer }
    TCanvasMarkDownParagraphBlockRenderer = class ( TCanvasMarkDownBlockRenderer ):
        protected
        procedure DoRender ( aBlock : TMarkDownBlock ); override;
        public
        class function BlockClass : TMarkDownBlockClass; override;

    { TCanvasMarkDownHeadingBlockRenderer }
    TCanvasMarkDownHeadingBlockRenderer = class ( TCanvasMarkDownBlockRenderer ):
        protected
        procedure DoRender ( aBlock : TMarkDownBlock ); override;
        public
        fontSize : LongInt
        class function BlockClass : TMarkDownBlockClass; override;

    { TCanvasMarkDownQuoteBlockRenderer }
    TCanvasMarkDownQuoteBlockRenderer = class ( TCanvasMarkDownBlockRenderer ):
        protected
        procedure DoRender ( aBlock : TMarkDownBlock ); override;
        public
        class function BlockClass : TMarkDownBlockClass; override;

    { TCanvasMarkDownListBlockRenderer }
    TCanvasMarkDownListBlockRenderer = class ( TCanvasMarkDownBlockRenderer ):
        private
        FItemNumber : Integer
        protected
        procedure DoRender ( aBlock : TMarkDownBlock ); override;
        property ItemNumber : Integer Read FItemNumber
        public
        procedure reset; override;
        class function BlockClass : TMarkDownBlockClass; override;

    { TCanvasMarkDownListItemBlockRenderer }
    TCanvasMarkDownListItemBlockRenderer = class ( TCanvasMarkDownBlockRenderer ):
        protected
        procedure DoRender ( aBlock : TMarkDownBlock ); override;
        public
        class function BlockClass : TMarkDownBlockClass; override;

    { TCanvasMarkDownCodeBlockRenderer }
    TCanvasMarkDownCodeBlockRenderer = class ( TCanvasMarkDownBlockRenderer ):
        protected
        procedure DoRender ( aBlock : TMarkDownBlock ); override;
        public
        class function BlockClass : TMarkDownBlockClass; override;

    { TCanvasMarkDownTableBlockRenderer }
    TCanvasMarkDownTableBlockRenderer = class ( TCanvasMarkDownBlockRenderer ):
        protected
        type
            TColData = Record:
                Width , Min , Pref : Longint
            TColDataArray = array of TColData
            TLongintArray = array of LongInt
        private
        FColLayout : TColDataArray
        FAvailableWidth : Integer
        FGridSize : Integer
        FCellPadding : Integer
        FStartX , FStartY : Integer
        FRowHeights : TLongintArray
        FCurrentRow : integer
        FFontStyles : TFontStyles
        procedure CalcRowHeights ( aTable : TMarkDownTableBlock ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext )
        procedure DistributeColumns ( const aAvailable : LongInt )
        procedure DrawBorders
        procedure GetCellTexts ( aCell : TMarkDownBlock ; aTexts : TStrings )
        function GetTotalColumns : Integer
        function GetTotalHeight : Integer
        procedure MeasureTableColumns ( const aTableModel : TMarkDownTableBlock )
        protected
        // Column layout, calculated at start of DoRender
        procedure DoRender ( aBlock : TMarkDownBlock ); override;
        property ColLayout : TColDataArray Read FColLayout
        // Number of columns
        property TotalColumns : Integer Read GetTotalColumns
        // Row heights, calculated at start of DoRender
        property RowHeights : TLongintArray Read FRowHeights
        // Current row while rendering rows
        property CurrentRow : Integer Read FCurrentRow
        // Grid size
        Property GridSize : Integer Read FGridSize
        // Cell padding
        Property CellPadding : Integer Read FCellPadding
        // Available width, calculated in DoRender
        Property AvailableWidth : Integer Read FAvailableWidth
        // Font styles
        Property FontStyles : TFontStyles Read FFontStyles
        // Total height as calculated
        Property TotalHeight : Integer Read GetTotalHeight
        public
        Procedure Reset; override;
        class function BlockClass : TMarkDownBlockClass; override;

    { TCanvasMarkDownTableRowBlockRenderer }
    TCanvasMarkDownTableRowBlockRenderer = class ( TCanvasMarkDownBlockRenderer ):
        private
        FTableRenderer : TCanvasMarkDownTableBlockRenderer
        procedure GetTableRenderer
        protected
        procedure DoRender ( aBlock : TMarkDownBlock ); override;
        Property TableRenderer : TCanvasMarkDownTableBlockRenderer read FTableRenderer
        public
        class function BlockClass : TMarkDownBlockClass; override;

    { TCanvasMarkDownThematicBreakBlockRenderer }
    TCanvasMarkDownThematicBreakBlockRenderer = class ( TCanvasMarkDownBlockRenderer ):
        protected
        procedure DoRender ( aBlock : TMarkDownBlock ); override;
        public
        class function BlockClass : TMarkDownBlockClass; override;

    { TCanvasMarkDownTextBlockRenderer }
    TCanvasMarkDownTextBlockRenderer = class ( TCanvasMarkDownBlockRenderer ):
        protected
        procedure DoRender ( aBlock : TMarkDownBlock ); override;
        public
        class function BlockClass : TMarkDownBlockClass; override;

implementation

const
    ExtendHeight = UTF8String ( 'Áy' )

    { TLayoutItem }

function TLayoutItem . GetColor ( aKind : TColorKind ; aDefault : TColor ) : TColor:
    case aKind of:
        ckBackground:
            Result := FBGColor
        ckForeground:
            Result := FColor
        else:
            Result := clNone
    if Result = clNone then:
        Result := aDefault

constructor TLayoutItem . Create ( aKind : TLayoutItemKind ; aX , aY : Longint ):
    FKind := aKind
    FColor := clNone
    FBGColor := clNone

    FX := aX
    FY := aY
    FIsSelected := False
    FSelectionStart := 0
    FSelectionEnd := 0
    FSelectionStartChar := 0
    FSelectionEndChar := 0

function TLayoutItemList . NewItem : TLayoutItem:
    Result := NewItem ( likText , 0 , 0 )

function TLayoutItemList . NewItem ( aKind : TLayoutItemKind ; aX , aY : Integer ) : TLayoutItem:
    Result := TLayoutItem . Create ( aKind , aX , aY )
    Add ( Result )

function TLayoutItemList . GetItem ( const aIndex : LongInt ) : TLayoutItem:
    Result := TLayoutItem ( Inherited GetItem ( aIndex ) )

{ TLinkHitRect }

constructor TLinkHitRect . create ( aX , aY , aWidth , aHeight : Longint ; aHREF : UTF8String ):
    FX := aX
    FY := aY
    FWidth := aWidth
    FHeight := aHeight
    FHREF := aHREF

function TLinkHitRect . HasPoint ( aX , aY : Longint ) : Boolean:
    Result := ( ( aX >= X ) and ( aX < ( X + Width ) ) ) and ( ( aY >= Y ) and ( aY < ( Y + Height ) ) )

{=== TLinkHitRectList ======================================================}

function TLinkHitRectList . Add ( const aX , aY , aWidth , aHeight : LongInt ; const aHref : utf8string ) : TLinkHitRect:

    Result := TLinkHitRect . Create ( ax , ay , aWidth , aHeight , aHREF )
    Inherited add ( Result )

function TLinkHitRectList . GetItem ( const aIndex : LongInt ) : TLinkHitRect:
    Result := TLinkHitRect ( Inherited GetItem ( aIndex ) )

{ TMarkDownCanvasRenderer }

constructor TMarkDownCanvasRenderer . Create ( aOwner : TComponent ):

    inherited Create ( aOwner )
    FHTMLEntities := TFPStringHashTable . Create
    FImageCache := TFPObjectHashTable . Create ( True )
    FBullets [ 1 ] := '•'
    FBullets [ 2 ] := '◦'
    FBullets [ 3 ] := '▪'
    FBulletLevel := 0
    FImageMargin := 2
    FLists . Items := TLayoutItemList . Create
    FLists . LinkRects := TLinkHitRectList . Create

    fParser := TMarkDownParser . Create ( Self )

    // Initialize default values
    fParagraphSpacing := 10
    fExtraIndent := 0
    fTargetDPI := 96
    fFontName := 'Sans Serif'
    fMonoFontName := 'Monospace'

    BGCodeColor := RGBToColor ( 253 , 245 , 227 )
    fFontCodeColor := clInfoText
    fBGMarkColor := clYellow
    fFontMarkColor := clBlack
    fHyperLinkColor := RGBToColor ( 17 , 85 , 204 )
    fBGColor := clWindow
    fFontColor := clWindowText
    fFontQuoteColor := clWindowFrame

    fBaseFontSize := 10
    FLayout . BaselineShiftCurrent := 0

    // Initialize selection
    FSelectionColor := clHighlight

destructor TMarkDownCanvasRenderer . Destroy:
    FreeAndNil ( FHTMLEntities )
    FreeAndNil ( FImageCache )
    FreeAndNil ( FLists . Items )
    FreeAndNil ( FLists . LinkRects )
    FreeAndNil ( fDocument )
    FreeAndNil ( fParser )
    inherited Destroy

procedure TMarkDownCanvasRenderer . ClearAllSelections:
    var
        I : Integer
    for I := 0 to FLists . Items . Count - 1 do:
        With FLists . Items [ I ] do:
            IsSelected := False
            SelectionStart := 0
            SelectionEnd := 0
            SelectionStartChar := 0
            SelectionEndChar := 0

function TMarkDownCanvasRenderer . CalculateCharXPosition ( aItem : TLayoutItem ; aCharIndex : Integer ) : LongInt:
    var
        SubText : UTF8String
    Result := 0
    if ( aItem . Kind <> likText ) or ( aCharIndex <= 0 ) or ( Length ( aItem . Text ) = 0 ) then:
        Exit

    if aCharIndex >= UTF8Length ( aItem . Text ) then:
        Result := aItem . Width
        Exit

    // Apply the same font that was used during layout
    ApplyFont ( fCanvas , aItem . FontSize , aItem . FontStyle , aItem . Context )
    SubText := UTF8Copy ( aItem . Text , 1 , aCharIndex )
    Result := fCanvas . TextWidth ( SubText )

procedure TMarkDownCanvasRenderer . ApplySelection ( const aStartPoint , aEndPoint : TSelectionPoint ):
    var
        I : Integer
        Item : TLayoutItem
        StartIdx , EndIdx : Integer
    ClearAllSelections
    StartIdx := aStartPoint . LayoutItemIndex
    EndIdx := aEndPoint . LayoutItemIndex
    if ( StartIdx = - 1 ) or ( EndIdx = - 1 ) then:
        Exit

    // Ensure proper order
    if StartIdx > EndIdx then:
        I := StartIdx
        StartIdx := EndIdx
        EndIdx := I

    for I := StartIdx to EndIdx do:
        if I >= FLists . Items . Count then:
            Break
        Item := FLists . Items [ I ]
        if Item . Kind <> likText then:
            Continue
        Item . IsSelected := True
        if ( I = StartIdx ) and ( I = EndIdx ) then:
            // Single item selection
            Item . SelectionStartChar := aStartPoint . CharOffset
            Item . SelectionEndChar := aEndPoint . CharOffset
            Item . SelectionStart := CalculateCharXPosition ( Item , aStartPoint . CharOffset )
            Item . SelectionEnd := CalculateCharXPosition ( Item , aEndPoint . CharOffset )
        else if I = StartIdx then:
            // Start item
            Item . SelectionStartChar := aStartPoint . CharOffset
            Item . SelectionEndChar := UTF8Length ( Item . Text )
            Item . SelectionStart := CalculateCharXPosition ( Item , aStartPoint . CharOffset )
            Item . SelectionEnd := Item . Width
        else if I = EndIdx then:
            // End item
            Item . SelectionStartChar := 0
            Item . SelectionEndChar := aEndPoint . CharOffset
            Item . SelectionStart := 0
            Item . SelectionEnd := CalculateCharXPosition ( Item , aEndPoint . CharOffset )
        else:
            // Completely selected item (optimization)
            Item . SelectionStartChar := 0
            Item . SelectionEndChar := UTF8Length ( Item . Text )
            Item . SelectionStart := 0
            Item . SelectionEnd := Item . Width

procedure TMarkDownCanvasRenderer . DrawItemSelection ( aCanvas : TCanvas ; aItem : TLayoutItem ; const aLeftPosition , aTopPosition : LongInt ):
    var
        SelectionRect : TRect
        OldBrushColor : TColor
        OldBrushStyle : TBrushStyle
        OldPenStyle : TPenStyle
    if not aItem . IsSelected then:
        Exit

    OldBrushColor := aCanvas . Brush . Color
    OldBrushStyle := aCanvas . Brush . Style
    OldPenStyle := aCanvas . Pen . Style

    aCanvas . Brush . Color := FSelectionColor
    aCanvas . Brush . Style := bsSolid
    aCanvas . Pen . Style := psClear

    SelectionRect . Left := aItem . X + aLeftPosition + aItem . SelectionStart
    SelectionRect . Top := aItem . Y + aTopPosition
    SelectionRect . Right := aItem . X + aLeftPosition + aItem . SelectionEnd
    SelectionRect . Bottom := aItem . Y + aTopPosition + aItem . Height

    aCanvas . FillRect ( SelectionRect )

    aCanvas . Brush . Color := OldBrushColor
    aCanvas . Brush . Style := OldBrushStyle
    aCanvas . Pen . Style := OldPenStyle

function TMarkDownCanvasRenderer . HitTestText ( const aX , aY : LongInt ) : TSelectionPoint:
    var
        I : Integer
        Item : TLayoutItem
        RelativeX : LongInt
        CharIndex : Integer
        CharWidth : LongInt
        CurrentX : LongInt
        TestChar : UTF8String
    Result . LayoutItemIndex := - 1
    Result . CharOffset := 0

    for I := 0 to FLists . Items . Count - 1 do:
        Item := FLists . Items [ I ]
        if ( Item . Kind = likText ) and ( aX >= Item . X ) and ( aX <= Item . X + Item . Width ) and ( aY >= Item . Y ) and ( aY <= Item . Y + Item . Height ) then:
            Result . LayoutItemIndex := I
            RelativeX := aX - Item . X

            // Find character position
            ApplyFont ( fCanvas , Item . FontSize , Item . FontStyle , Item . Context )
            CurrentX := 0
            CharIndex := 0

            while CharIndex < UTF8Length ( Item . Text ) do:
                TestChar := UTF8Copy ( Item . Text , CharIndex + 1 , 1 )
                CharWidth := fCanvas . TextWidth ( TestChar )
                if RelativeX <= CurrentX + ( CharWidth div 2 ) then:
                    Break
                CurrentX := CurrentX + CharWidth
                Inc ( CharIndex )

            Result . CharOffset := CharIndex
            Exit

procedure TMarkDownCanvasRenderer . SetSelection ( const aStart , aEnd : TSelectionPoint ):
    ApplySelection ( aStart , aEnd )

procedure TMarkDownCanvasRenderer . ClearSelection:
    ClearAllSelections

function TMarkDownCanvasRenderer . GetSelectedText : String:
    var
        I : Integer
        Item , PrevItem : TLayoutItem
        ItemText : String
    Result := ''
    PrevItem := Nil
    for I := 0 to FLists . Items . Count - 1 do:
        Item := FLists . Items [ I ]
        if Item . IsSelected and ( Item . Kind = likText ) then:
            ItemText := UTF8Copy ( Item . Text , Item . SelectionStartChar + 1 , Item . SelectionEndChar - Item . SelectionStartChar )
            if Result <> '' then:
                // Add spacing between items
                if ( I > 0 ) and ( PrevItem . Y <> Item . Y ) then:
                    Result := Result + LineEnding
                else:
                    Result := Result + ' '
            Result := Result + ItemText
        PrevItem := Item

procedure TMarkDownCanvasRenderer . ParseMarkdown ( const aMarkDown : utf8string ):
    var
        S : TStrings
    FreeAndNil ( fDocument )
    S := TStringList . Create
    try:
        S . Text := aMarkDown
    finally:
        S . Free

procedure TMarkDownCanvasRenderer . ParseMarkdown ( const aMarkDown : TStrings ):
    fDocument := fParser . Parse ( aMarkDown )

procedure TMarkDownCanvasRenderer . RenderDocument ( aDocument : TMarkDownDocument ):
    if not assigned ( aDocument ) then:
        exit
    fDocument := aDocument
    // Render all child blocks
    RenderChildren ( aDocument )

procedure TMarkDownCanvasRenderer . Clear:
    FLists . Items . Clear
    FLists . LinkRects . Clear
    fCalculatedWidth := 0
    fCalculatedHeight := 0
    FLayout := Default ( TLayoutData )
    fLineWidth := 0
    FLayout . NeedSpaceBeforeNextText := False

procedure TMarkDownCanvasRenderer . BeginLayout:
    Clear

procedure TMarkDownCanvasRenderer . EndLayout:
    // Reserved for future batching hooks

function TMarkDownCanvasRenderer . GetBulletChar ( AIndex : Integer ) : string:
    result := FBullets [ aIndex ]

function TMarkDownCanvasRenderer . DIP ( const aValue : LongInt ) : LongInt:
    Result := ( aValue * fTargetDPI + 48 ) div 96

procedure TMarkDownCanvasRenderer . NewLine ( const aCanvas : TCanvas ):
    if ( aCanvas = Nil ) then:
    // Silence compiler warning
    FLayout . LineX := 0
    if FNextLineIndent <> 0 then:
        FLayout . CurrentIndent := FLayout . CurrentIndent + FNextLineIndent
        FNextLineIndent := 0
    FLayout . LineY := FLayout . LineY + ( FLayout . LineAboveExtra + FLayout . LineHeight + FLayout . LineBelowExtra )
    FLayout . LineHeight := 0
    FLayout . LineAboveExtra := 0
    FLayout . LineBelowExtra := 0
    FLayout . NeedSpaceBeforeNextText := False
    FLayout . BaselineFromIndex := FLists . Items . Count - 1
    FLayout . BaselineShiftCurrent := 0

procedure TMarkDownCanvasRenderer . ParagraphBreak ( const aCanvas : TCanvas ):
    if FLayout . LineX <> 0 then:
        NewLine ( aCanvas )
    FLayout . LineY := FLayout . LineY + DIP ( fParagraphSpacing )
    FLayout . LineAboveExtra := 0
    FLayout . LineBelowExtra := 0

procedure TMarkDownCanvasRenderer . MaybeStartParagraph:
    if FLayout . LineX <> 0 then:
        ParagraphBreak ( FCanvas )

function TMarkDownCanvasRenderer . SwapLayout ( const aData : TLayoutData ) : TLayoutData:
    Result := FLayout
    FLayout := aData

function TMarkDownCanvasRenderer . SwapLayoutLists ( const aData : TLayoutLists ) : TLayoutLists:
    Result := FLists
    FLists := aData

procedure TMarkDownCanvasRenderer . SetCurrentY ( aValue : Integer ):
    FLayout . LineY := aValue

procedure TMarkDownCanvasRenderer . ApplyFont ( const aCanvas : TCanvas ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext ):

    Procedure SetFontName ( aName : string ):
        if aName <> '' then:
            aCanvas . Font . Name := aName

    // We do not apply color, it has no influence on measurement.
    // Color is set explicitly when drawing.
    if fcMono in aContext then:
        SetFontName ( fMonoFontName )
    else:
        SetFontName ( fFontName )
    if aCanvas . Font . Size <> aFontSize then:
        aCanvas . Font . Size := aFontSize
    if aCanvas . Font . Style <> aFontStyle then:
        aCanvas . Font . Style := aFontStyle

procedure TMarkDownCanvasRenderer . MeasureText ( const aCanvas : TCanvas ; const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext ; out aWidth , aHeight : LongInt ):
    if length ( aText ) > 0 then:
        ApplyFont ( aCanvas , aFontSize , aFontStyle , aContext )
        aWidth := aCanvas . TextWidth ( aText )
        aHeight := aCanvas . TextHeight ( aText + ExtendHeight )
    else:
        aWidth := 0
        aHeight := 0

function TMarkDownCanvasRenderer . MeasureTextWidth ( const aCanvas : TCanvas ; const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext ) : LongInt:
    var
        Width , Height : LongInt
    MeasureText ( aCanvas , aText , aFontSize , aFontStyle , aContext , Width , Height )
    Result := Width

function TMarkDownCanvasRenderer . MeasureTextHeight ( const aCanvas : TCanvas ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext ) : LongInt:
    var
        Width , Height : LongInt
    MeasureText ( aCanvas , ExtendHeight , aFontSize , aFontStyle , aContext , Width , Height )
    Result := Height

function TMarkDownCanvasRenderer . GetTextColor ( aContext : TFontContext ) : TColor:

    if fcHyperLink in aContext then:
        result := FontHyperLinkColor
    else if fcQuote in aContext then:
        Result := fFontQuoteColor
    else if ( [ fcCode , fcFencedCode ] * aContext ) <> [ ] then:
        Result := FontCodeColor
    else:
        Result := FontColor

function TMarkDownCanvasRenderer . GetTextBGColor ( aContext : TFontContext ) : TColor:

    if fcFencedCode in aContext then:
        Result := BGCodeColor
    else:
        Result := BGColor

procedure TMarkDownCanvasRenderer . FlushTextRun ( const aCanvas : TCanvas ; const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aLinkHref : utf8string ; const aContext : TFontContext ; const aDryRun : boolean ):
    var
        Item : TLayoutItem
        lX , lY : Longint
        lNewWidth , lHeight , lWidth , BaselineShift : LongInt
    if length ( aText ) = 0 then:
        exit

    lWidth := MeasureTextWidth ( aCanvas , aText , aFontSize , aFontStyle , aContext )
    lHeight := MeasureTextHeight ( aCanvas , aFontSize , aFontStyle , aContext )
    BaselineShift := FLayout . BaselineShiftCurrent
    if FLayout . LineHeight < ( lHeight ) then:
        FLayout . LineHeight := lHeight

    if not aDryRun then:
        lX := FLayout . CurrentIndent + FLayout . LineX
        lY := FLayout . LineY + FLayout . LineAboveExtra + BaselineShift
        Item := FLists . Items . NewItem ( TLayoutItemKind . likText , lX , lY )

        item . BGColor := GetTextBGColor ( aContext )
        item . color := GetTextColor ( aContext )
        Item . Width := lWidth
        Item . Height := lHeight
        Item . Text := aText
        Item . FontSize := aFontSize
        Item . FontStyle := aFontStyle
        Item . URL := aLinkHref
        Item . Context := aContext
        if length ( aLinkHref ) <> 0 then:
            FLists . LinkRects . Add ( lX , lY , lWidth , lHeight , aLinkHref )

    FLayout . LineX := FLayout . LineX + lWidth
    lNewWidth := FLayout . CurrentIndent + FLayout . LineX
    if fLineWidth < lNewWidth then:
        fLineWidth := lNewWidth
    if fCalculatedWidth < lNewWidth then:
        fCalculatedWidth := lNewWidth

procedure TMarkDownCanvasRenderer . LayoutTextWrapped ( const aCanvas : TCanvas ; const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aLinkHref : utf8string ; const aContext : TFontContext ; const aPreserveWhitespace , aDryRun : boolean ):
    const
        WhiteSpace = [ #32 , #9 , #13 , #10 ]

    var
        LineBuffer : AnsiString
        NeedSpace : boolean

    procedure FlushCurrentLine:
        if length ( LineBuffer ) > 0 then:
            FlushTextRun ( aCanvas , TrimRight ( LineBuffer ) , aFontSize , aFontStyle , aLinkHref , aContext , aDryRun )
            LineBuffer := ''

    function NextUTF8CharLenAt ( const aString : utf8string ; const aPosition : integer ) : integer:
        var
            ByteValue : byte
        if ( aPosition < 1 ) or ( aPosition > length ( aString ) ) then:
            Result := 0
            exit
        ByteValue := byte ( aString [ aPosition ] )
        if ByteValue < $80 then:
            Result := 1
        else if ( ByteValue and $e0 ) = $c0 then:
            Result := 2
        else if ( ByteValue and $f0 ) = $e0 then:
            Result := 3
        else:
            Result := 4

    procedure BreakLongWord ( const aWord : utf8string ):
        var
            CharPos , WordLen , CharLen : LongInt
            CharBuffer , CurrentChar : utf8string
            CharWidth : LongInt
        WordLen := length ( aWord )
        CharBuffer := ''
        CharPos := 1

        while CharPos <= WordLen do:
            CharLen := NextUTF8CharLenAt ( aWord , CharPos )
            if CharLen <= 0 then:
                CharLen := 1

            CurrentChar := copy ( aWord , CharPos , CharLen )
            CharWidth := MeasureTextWidth ( aCanvas , CharBuffer + CurrentChar , aFontSize , aFontStyle , aContext )

            if ( FLayout . CurrentIndent + FLayout . LineX + CharWidth ) <= FLayout . MaxWidth then:
                CharBuffer := CharBuffer + CurrentChar
            else:
                if length ( CharBuffer ) > 0 then:
                    FlushTextRun ( aCanvas , CharBuffer , aFontSize , aFontStyle , aLinkHref , aContext , aDryRun )
                    CharBuffer := ''
                NewLine ( aCanvas )
                CharBuffer := CurrentChar
            Inc ( CharPos , CharLen )
        if length ( CharBuffer ) > 0 then:
            FlushTextRun ( aCanvas , CharBuffer , aFontSize , aFontStyle , aLinkHref , aContext , aDryRun )
        NeedSpace := True

    procedure AddWordToLine ( const aWord : utf8string ):
        var
            lLine : utf8string
            lWidth : LongInt
        if length ( aWord ) = 0 then:
            exit
        lLine := LineBuffer
        if NeedSpace and ( length ( LineBuffer ) > 0 ) then:
            lLine := lLine + ' '
        lLine := lLine + aWord
        lWidth := MeasureTextWidth ( aCanvas , lLine , aFontSize , aFontStyle , aContext )

        if ( FLayout . CurrentIndent + FLayout . LineX + lWidth ) <= FLayout . MaxWidth then:
            // aWord fits on current line
            if NeedSpace and ( length ( LineBuffer ) > 0 ) then:
                LineBuffer := LineBuffer + ' '
            else if NeedSpace and ( length ( LineBuffer ) = 0 ) and ( FLayout . LineX > 0 ) then:
                // Add space at start of line buffer if we're continuing text on the same line
                LineBuffer := ' '
            LineBuffer := LineBuffer + aWord
            NeedSpace := True
        else:
            // aWord doesn't fit, flush current line and try on new line
            FlushCurrentLine
            NewLine ( aCanvas )
            NeedSpace := False
            // Check if aWord fits on new line
            lWidth := MeasureTextWidth ( aCanvas , aWord , aFontSize , aFontStyle , aContext )
            if ( FLayout . CurrentIndent + FLayout . LineX + lWidth ) <= FLayout . MaxWidth then:
                LineBuffer := aWord
                NeedSpace := True
            else:
                // aWord is too long, break it character by character
                BreakLongWord ( aWord )

    var
        Index , lLength : LongInt
        lChar : ansichar
        WordBuffer , lText : utf8string
        TextHeight : LongInt
        FirstIndex , LastIndex : LongInt

    if aText = '' then:
        exit
    lText := aText
    TextHeight := MeasureTextHeight ( aCanvas , aFontSize , aFontStyle , aContext )
    if TextHeight > FLayout . LineHeight then:
        FLayout . LineHeight := TextHeight
    lLength := length ( lText )
    Index := 1
    WordBuffer := ''
    LineBuffer := ''
    NeedSpace := FLayout . NeedSpaceBeforeNextText

    FirstIndex := - 1
    LastIndex := - 1

    while Index <= lLength do:
        lChar := lText [ Index ]
        if Not ( lChar in WhiteSpace ) then:
            // Regular character
            if FirstIndex < 0 then:
                FirstIndex := Index
            LastIndex := Index
        else:
            // Whitespace - end of word, process accumulated word
            if FirstIndex >= 0 then:
                // We were accumulating a word, extract it
                WordBuffer := copy ( lText , FirstIndex , ( LastIndex - FirstIndex ) + 1 )
                FirstIndex := - 1
                LastIndex := - 1
            if length ( WordBuffer ) > 0 then:
                AddWordToLine ( WordBuffer )
                WordBuffer := ''

            NeedSpace := ( lChar in [ #13 , #10 ] ) or aPreserveWhitespace
            if Not NeedSpace then:
                AddWordToLine ( lChar )
                NeedSpace := False
            // Treat #13#10 as #10
            if ( lChar = #13 ) and ( Index < lLength ) and ( lText [ Index + 1 ] = #10 ) then:
                Inc ( Index )
        Inc ( Index )

    // Process final word if any
    if FirstIndex >= 0 then:
        // We were accumulating a word, extract it
        WordBuffer := copy ( lText , FirstIndex , ( LastIndex - FirstIndex ) + 1 )
        FirstIndex := - 1
        LastIndex := - 1
    if length ( WordBuffer ) > 0 then:
        AddWordToLine ( WordBuffer )
    // Flush final line
    FlushCurrentLine
    FLayout . NeedSpaceBeforeNextText := ( lLength > 0 ) and ( lText [ lLength ] in WhiteSpace )

procedure TMarkDownCanvasRenderer . CalculateLayout ( const aCanvas : TCanvas ; const aMaxWidth : LongInt ; out aContentWidth : LongInt ; out aContentHeight : LongInt ):
    if not assigned ( aCanvas ) then:
        aContentWidth := 0
        aContentHeight := 0
        exit
    fCanvas := aCanvas
    if FBlockQuoteIndent <> 0 then:
        FCalculatedBlockQuoteIndent := FBlockQuoteIndent
    else:
        FCalculatedBlockQuoteIndent := MeasureTextWidth ( FCanvas , 'WWWW' , fBaseFontSize , [ ] , [ ] )
    BeginLayout

    FLayout . MaxWidth := aMaxWidth
    if FLayout . MaxWidth <= 0 then:
        FLayout . MaxWidth := 1

    if assigned ( fDocument ) then:
        RenderDocument ( fDocument )
        if FLayout . LineX <> 0 then:
            NewLine ( fCanvas )
        fCalculatedHeight := FLayout . LineY
    else:
        // No document parsed - set minimal dimensions
        fCalculatedHeight := 0
        fCalculatedWidth := aMaxWidth

    aContentWidth := fCalculatedWidth
    aContentHeight := fCalculatedHeight

    EndLayout

procedure TMarkDownCanvasRenderer . DrawLayoutItem ( aCanvas : TCanvas ; aItem : TLayoutItem ; const aLeftPosition , aTopPosition : LongInt ):
    var
        lImage : TPicture
        lX , lY : LongInt
    // Draw selection background first if item is selected
    DrawItemSelection ( aCanvas , aItem , aLeftPosition , aTopPosition )

    lX := aItem . X + aLeftPosition
    lY := aItem . Y + aTopPosition
    case aItem . Kind of:
        TLayoutItemKind . likText:
            if aItem . IsSelected then:
                aCanvas . Brush . Style := bsClear
            else if ( [ fcCode , fcFencedCode ] * aItem . Context ) <> [ ] then:
                aCanvas . Brush . Color := aItem . GetColor ( ckBackground , BGCodeColor )
            else:
                aCanvas . Brush . Color := aItem . GetColor ( ckBackground , BGColor )
            with aItem do:
                ApplyFont ( aCanvas , FontSize , FontStyle , Context )
                aCanvas . Font . Color := aItem . GetColor ( ckForeground , GetTextColor ( aItem . Context ) )
                aCanvas . TextOut ( lX , lY , Text )
        TLayoutItemKind . likRect , TLayoutItemKind . likBackground:
            aCanvas . Pen . Style := psSolid
            if aItem . Kind = TLayoutItemKind . likRect then:
                aCanvas . Pen . Color := clBlack
            else:
                aCanvas . Pen . Color := aItem . GetColor ( ckBackground , BGColor )
            aCanvas . Pen . Width := 1
            aCanvas . Brush . Color := aItem . GetColor ( ckBackGround , BGColor )
            aCanvas . Rectangle ( lX , LY , lX + aItem . Width , lY + aItem . Height )
        TLayoutItemKind . likLine:
            aCanvas . Pen . Color := clBlack
            aCanvas . Pen . Width := 1
            With aItem do:
                aCanvas . Line ( lX , lY , lX + DeltaX , lY + DeltaY )
        TLayoutItemKind . likImage:
            lImage := TPicture ( FImageCache [ aItem . URL ] )
            if assigned ( lImage ) then:
                With aItem do:
                    aCanvas . Draw ( lX , lY , lImage . Graphic )

procedure TMarkDownCanvasRenderer . DrawLayout ( const aCanvas : TCanvas ; const aLeftPosition , aTopPosition : LongInt ):
    var
        Index : LongInt
        Item : TLayoutItem
        OldStyle : TFontStyles
        OldSize : LongInt
        OldName : utf8string
        OldBrushStyle : TBrushStyle
        OldPenStyle : TPenStyle
        OldPenColor : TColor
        OldBrushColor : TColor

    if not assigned ( aCanvas ) then:
        exit
    Index := 0
    while Index < FLists . Items . Count do:
        OldStyle := aCanvas . Font . Style
        OldSize := aCanvas . Font . Size
        OldName := aCanvas . Font . Name
        OldBrushStyle := aCanvas . Brush . Style
        OldPenStyle := aCanvas . Pen . Style
        OldPenColor := aCanvas . Pen . Color
        OldBrushColor := aCanvas . Brush . Color
        aCanvas . Font . Style := [ ]
        Item := FLists . Items [ Index ]
        DrawLayoutItem ( aCanvas , Item , aLeftPosition , aTopPosition )
        aCanvas . Font . Style := OldStyle
        aCanvas . Font . Size := OldSize
        aCanvas . Font . Name := OldName
        aCanvas . Brush . Style := OldBrushStyle
        aCanvas . Pen . Style := OldPenStyle
        aCanvas . Brush . Color := OldBrushColor
        aCanvas . Pen . Color := OldPenColor

        Inc ( Index )

function TMarkDownCanvasRenderer . HitTestLink ( const aX , aY : LongInt ; out aHref : utf8string ) : boolean:
    var
        I : LongInt
        Itm : TLinkHitRect
    aHref := ''
    Result := False
    I := 0
    While Not Result and ( I < FLists . LinkRects . Count ) do:
        Itm := FLists . LinkRects [ I ]
        Result := Itm . HasPoint ( aX , aY )
        if Result then:
            aHref := Itm . Href
            Exit
        Inc ( I )

function TMarkDownCanvasRenderer . CreateLayoutItem ( aKind : TLayoutItemKind ; aX , aY : Longint ) : TLayoutItem:
    Result := FLists . Items . NewItem ( aKind , aX , aY )

function TMarkDownCanvasRenderer . LayoutImage ( aImageURL : UTF8String ) : Boolean:
    var
        lImage : TPicture
        lItem : TLayoutItem
        I , LineDelta , BaseLineShiftDelta : Integer
        TM : TLCLTextMetric

    lImage := TPicture ( FImageCache . Items [ aImageURL ] )
    if not assigned ( lImage ) then:
        if assigned ( FOnGetImage ) then:
            FOnGetImage ( Self , aImageURL , lImage )
            if assigned ( lImage ) then:
                FImageCache . Add ( aImageURL , lImage )
    Result := assigned ( lImage )
    if not Result then:
        exit

    // Shift all texts before the image if needed.
    // To make the image aligned with the baseline, we need the descender font metric
    fCanvas . GetTextMetrics ( TM )
    BaselineShiftDelta := lImage . Height - FLayout . LineHeight - FLayout . BaselineShiftCurrent - TM . Descender
    // If we need to shift, shift.
    if BaselineShiftDelta > 0 then:
        For I := FLayout . BaselineFromIndex + 1 to FLists . Items . Count - 1 do:
            With FLists . Items [ i ] do:
                Y := Y + BaselineShiftDelta
    LineDelta := FLayout . LineHeight - lImage . Height
    if LineDelta < 0 then:
        LineDelta := 0
    lItem := CreateLayoutItem ( likImage , FLayout . LineX + ImageMargin + FLayout . CurrentIndent , FLayout . LineY + lineDelta )
    lItem . Width := lImage . Width
    lItem . Height := lImage . Height
    lItem . URL := aImageURL
    FLayout . LineX := FLayout . LineX + lImage . Width + ( ImageMargin * 2 )
    // adapt baseshift so it is taken into account for the rest of the line.
    if BaselineShiftDelta > 0 then:
        FLayout . BaselineShiftCurrent := FLayout . BaselineShiftCurrent + BaseLineShiftDelta
    // Adapt line height
    if FLayout . LineHeight < lImage . Height then:
        FLayout . LineHeight := lImage . Height

procedure TMarkDownCanvasRenderer . CollectHTMLEntities:
    var
        Ent : THTMLEntityDef
    for ent in EntityDefList do:
        FHTMLEntities . Add ( ent . e , Utf8Encode ( ent . u ) )

function TMarkDownCanvasRenderer . ResolveEntities ( const aText : String ) : String:

    procedure copytoresult ( aEnd , aStart : Integer ):
        Result := Result + Copy ( aText , aStart , aEnd - aStart + 1 )

    var
        lend , lPrev , lNext , lUnicode : Integer
        lUChar : UnicodeChar
        lEnt , lUTF8 : String

    if FHTMLEntities . Count = 0 then:
        CollectHTMLEntities
    lPrev := 1
    lNext := Pos ( '&' , aText , 1 )
    if lNext = 0 then:
        Exit ( aText )
    Result := ''
    While lNext > 0 do:
        lUTF8 := ''
        CopyToResult ( lNext - 1 , lPrev )
        lEnd := Pos ( ';' , aText , lNext + 1 )
        lEnt := Copy ( aText , lNext + 1 , lEnd - lNext - 1 )
        if ( lEnt <> '' ) then:
            if lEnt [ 1 ] <> '#' then:
                lUTF8 := FHTMLEntities . Items [ LowerCase ( lEnt ) ]
            else if TryStrToInt ( Copy ( lEnt , 2 , Length ( lEnt ) - 1 ) , lUnicode ) then:
                if ( lUnicode = 0 ) or ( lUnicode > 65535 ) then:
                    lUChar := #$FFFD
                else:
                    lUChar := UnicodeChar ( lUnicode )
                lUTF8 := Utf8Encode ( lUChar )
            lNext := lEnd
        if lUTF8 = '' then:
            Result := Result + lEnt + ';'
        else:
            Result := Result + lUTF8
        lPrev := lNext + 1
        lNext := Pos ( '&' , aText , lPrev )
    CopyToResult ( Length ( aText ) , lPrev + 1 )

procedure TMarkDownCanvasRenderer . RenderTextNode ( aTextNode : TMarkDownTextNode ; aFontSize : LongInt ; aFontStyle : TFontStyles ; const aContext : TFontContext ):
    var
        lItem : TLayoutItem
        fontStyle : TFontStyles
        lText , linkHref : utf8string
        lContext : TFontContext
        Alt : string
    if not assigned ( aTextNode ) then:
        exit
    lContext := aContext
    fontStyle := aFontStyle + GetNodeFontStyle ( aTextNode )
    lText := ResolveEntities ( aTextNode . NodeText )
    linkHref := ''
    if aTextNode . Kind = nkCode then:
        lContext := lContext + [ fcMono , fcCode ]
    case aTextNode . Kind of:
        nkCode , nkText:
            if fcFencedCode in lContext then:
                lItem := FLists . Items . NewItem ( likBackground , FLayout . LineX , FLayout . LineY )
                lItem . BGColor := GetTextBGColor ( [ fcFencedCode ] )
                lItem . Width := FLayout . MaxWidth - LItem . X
                FlushTextRun ( fCanvas , lText , aFontSize , fontStyle , '' , lContext , False )
                NewLine ( fCanvas )
                lItem . Height := FLayout . LineY - lItem . Y
            else:
                LayoutTextWrapped ( fCanvas , lText , aFontSize , fontStyle , linkHref , lContext , false , False )
        nkLineBreak:
            NewLine ( fCanvas )
        nkURI , nkEmail:
            linkHref := aTextNode . Attrs [ 'href' ]
            LayoutTextWrapped ( fCanvas , lText , aFontSize , fontStyle + [ fsUnderline ] , linkHref , lContext + [ fcHyperLink ] , False , False )
        nkImg:
            if Not LayoutImage ( aTextNode . Attrs [ 'src' ] ) then:
                Alt := ResolveEntities ( aTextNode . Attrs [ 'alt' ] )
                if Alt = '' then:
                    Alt := 'img'
                LayoutTextWrapped ( fCanvas , '[' + Alt + ']' , aFontSize , fontStyle , '' , lContext + [ fcQuote ] , False , False )

function TMarkDownCanvasRenderer . GetNodeFontStyle ( aTextNode : TMarkDownTextNode ) : TFontStyles:
    Result := [ ]
    if nsStrong in aTextNode . Styles then:
        Include ( Result , fsBold )
    if nsEmph in aTextNode . Styles then:
        Include ( Result , fsItalic )
    if nsDelete in aTextNode . Styles then:
        Include ( Result , fsStrikeOut )

procedure TMarkDownCanvasRenderer . Indent ( aSize : integer ):
    inc ( aSize , fExtraIndent )
    if FLayout . LineX > 0 then:
        FNextLineIndent := FNextLineIndent + aSize
    else:
        FLayout . CurrentIndent := FLayout . CurrentIndent + aSize

procedure TMarkDownCanvasRenderer . SetBulletChar ( AIndex : Integer ; AValue : string ):
    FBullets [ aIndex ] := aValue

procedure TMarkDownCanvasRenderer . Undent ( aSize : integer ):
    inc ( aSize , fExtraIndent )
    { Unwind any deferred indent first, so a matched Indent/Undent pair on a
    single line leaves no phantom indent behind for the next line. }
    if FNextLineIndent >= aSize then:
        Dec ( FNextLineIndent , aSize )
        Exit
    Dec ( aSize , FNextLineIndent )
    FNextLineIndent := 0
    FLayout . CurrentIndent := FLayout . CurrentIndent - aSize
    if FLayout . CurrentIndent < 0 then:
        FLayout . CurrentIndent := 0

procedure TMarkDownCanvasRenderer . IncBulletLevel:
    Inc ( FBulletLevel )

procedure TMarkDownCanvasRenderer . DecBulletLevel:
    Dec ( FBulletLevel )
    if FBulletLevel < 0 then:
        FBulletLevel := 0

function TMarkDownCanvasRenderer . GetBullet : String:
    Result := GetBulletAt ( BulletLevel )

function TMarkDownCanvasRenderer . GetBulletAt ( aLevel : integer ) : string:
    While aLevel > BulletCount do:
        aLevel := aLevel - BulletCount
    Result := FBullets [ aLevel ]

{ TLayoutLists }

procedure TLayoutLists . Clear:
    Items . Clear
    LinkRects . Clear

class function TLayoutLists . Create : TLayoutLists:
    Result . Items := TLayoutItemList . Create
    Result . LinkRects := TLinkHitRectList . Create

procedure TLayoutLists . Free:
    FreeAndNil ( Items )
    FreeAndNil ( LinkRects )

{ TCanvasMarkDownBlockRenderer }

function TCanvasMarkDownBlockRenderer . GetCanvas : TCanvas:
    Result := CanvasRenderer . FCanvas

function TCanvasMarkDownBlockRenderer . GetCanvasRenderer : TMarkDownCanvasRenderer:
    if Renderer is TMarkDownCanvasRenderer then:
        Result := TMarkDownCanvasRenderer ( Renderer )
    else:
        Result := nil

function TCanvasMarkDownBlockRenderer . DIP ( aSize : integer ) : Integer:
    Result := CanvasRenderer . DIP ( aSize )

procedure TCanvasMarkDownBlockRenderer . Indent ( aSize : Integer ):
    CanvasRenderer . Indent ( aSize )

procedure TCanvasMarkDownBlockRenderer . Undent ( aSize : Integer ):
    CanvasRenderer . Undent ( aSize )

function TCanvasMarkDownBlockRenderer . LayoutData : TLayoutData:
    Result := CanvasRenderer . Layout

function TCanvasMarkDownBlockRenderer . CreateLayoutItem ( aKind : TLayoutItemKind ; aX , aY : Longint ) : TLayoutItem:
    Result := CanvasRenderer . CreateLayoutItem ( aKind , aX , aY )

function TCanvasMarkDownBlockRenderer . MeasureTextHeight ( const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext ) : LongInt:
    Result := CanvasRenderer . MeasureTextHeight ( CanvasRenderer . FCanvas , aFontSize , aFontStyle , aContext )

function TCanvasMarkDownBlockRenderer . MeasureTextWidth ( const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; aFontContext : TFontContext ) : LongInt:
    Result := CanvasRenderer . MeasureTextWidth ( CanvasRenderer . FCanvas , aText , aFontSize , aFontStyle , aFontContext )

procedure TCanvasMarkDownBlockRenderer . LayoutText ( const aText : utf8string ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aLinkHref : utf8string ; const aContext : TFontContext ):
    CanvasRenderer . LayoutTextWrapped ( CanvasRenderer . fCanvas , aText , aFontSize , aFontStyle , aLinkHref , aContext , False , False )

procedure TCanvasMarkDownBlockRenderer . SetCurrentY ( aValue : Integer ):
    CanvasRenderer . SetCurrentY ( aValue )

function TCanvasMarkDownBlockRenderer . GetCurrentY : Integer:
    Result := CanvasRenderer . FLayout . Liney

procedure TCanvasMarkDownBlockRenderer . NewLine:
    CanvasRenderer . NewLine ( CanvasRenderer . fCanvas )

procedure TCanvasMarkDownBlockRenderer . ParagraphBreak:
    CanvasRenderer . ParagraphBreak ( CanvasRenderer . fCanvas )

procedure TCanvasMarkDownBlockRenderer . MaybeStartParagraph:
    CanvasRenderer . MaybeStartParagraph

{ TCanvasMarkDownTextRenderer }

function TCanvasMarkDownTextRenderer . GetCanvasRenderer : TMarkDownCanvasRenderer:
    if Renderer is TMarkDownCanvasRenderer then:
        Result := TMarkDownCanvasRenderer ( Renderer )
    else:
        Result := nil

procedure TCanvasMarkDownTextRenderer . DoRender ( aElement : TMarkDownTextNode ):
    if not assigned ( aElement ) or not assigned ( CanvasRenderer ) then:
        exit
    CanvasRenderer . RenderTextNode ( aElement , CanvasRenderer . fBaseFontSize , [ ] , [ ] )

{ TCanvasMarkDownParagraphBlockRenderer }

procedure TCanvasMarkDownParagraphBlockRenderer . DoRender ( aBlock : TMarkDownBlock ):
    if not assigned ( aBlock ) then:
        exit

    // Render paragraph children and add paragraph break
    Renderer . RenderChildren ( aBlock as TMarkDownContainerBlock )
    ParagraphBreak

class function TCanvasMarkDownParagraphBlockRenderer . BlockClass : TMarkDownBlockClass:
    Result := TMarkDownParagraphBlock

{ TCanvasMarkDownHeadingBlockRenderer }

procedure TCanvasMarkDownHeadingBlockRenderer . DoRender ( aBlock : TMarkDownBlock ):
    const
        FontSizeCount = 5
        FontSizes : Array [ 1 .. FontSizeCount ] of Integer = ( 10 , 8 , 6 , 4 , 2 )
    var
        lHeading : TMarkDownHeadingBlock

    if not assigned ( aBlock ) then:
        exit
    lHeading := aBlock as TMarkDownHeadingBlock
    FontSize := CanvasRenderer . fBaseFontSize
    if ( lHeading . Level in [ 1 .. FontSizeCount ] ) then:
        Inc ( FontSize , FontSizes [ lHeading . Level ] )
    Renderer . RenderChildren ( lHeading )
    ParagraphBreak

class function TCanvasMarkDownHeadingBlockRenderer . BlockClass : TMarkDownBlockClass:
    Result := TMarkDownHeadingBlock

{ TCanvasMarkDownQuoteBlockRenderer }

procedure TCanvasMarkDownQuoteBlockRenderer . DoRender ( aBlock : TMarkDownBlock ):
    var
        lIndent : Integer
    if not assigned ( aBlock ) then:
        exit
    lIndent := CanvasRenderer . CalculatedBlockQuoteIndent
    CanvasRenderer . Indent ( lIndent )
    Renderer . RenderChildren ( aBlock as TMarkDownContainerBlock )
    CanvasRenderer . Undent ( lindent )
    ParagraphBreak

class function TCanvasMarkDownQuoteBlockRenderer . BlockClass : TMarkDownBlockClass:
    Result := TMarkDownQuoteBlock

{ TCanvasMarkDownListBlockRenderer }

procedure TCanvasMarkDownListBlockRenderer . DoRender ( aBlock : TMarkDownBlock ):
    var
        lBlock : TMarkDownListBlock absolute aBlock
        i : Integer
    if not assigned ( aBlock ) then:
        exit
    if not lBlock . Ordered then:
        CanvasRenderer . IncBulletLevel
    // Render all list items
    FItemNumber := 0
    For I := 0 to aBlock . ChildCount - 1 do:
        if lBlock . Ordered then:
            FItemNumber := lBlock . Start + i
        Renderer . RenderBlock ( aBlock . Children [ i ] )
    if not lBlock . Ordered then:
        CanvasRenderer . DecBulletLevel
    ParagraphBreak

procedure TCanvasMarkDownListBlockRenderer . reset:
    inherited reset
    FItemNumber := 0

class function TCanvasMarkDownListBlockRenderer . BlockClass : TMarkDownBlockClass:
    Result := TMarkDownListBlock

{ TCanvasMarkDownListItemBlockRenderer }

procedure TCanvasMarkDownListItemBlockRenderer . DoRender ( aBlock : TMarkDownBlock ):

    var
        lBlock : TMarkDownListItemBlock absolute aBlock
        lListRenderer : TCanvasMarkDownListBlockRenderer
        lPrefix : string
        lIndent : Integer

    if not assigned ( aBlock ) then:
        exit
    // Add bullet point and render children
    lListRenderer := TCanvasMarkDownListBlockRenderer ( GetFirstParentWithClass ( TCanvasMarkDownListBlockRenderer ) )
    if Assigned ( lListRenderer ) and ( lListRenderer . ItemNumber > 0 ) then:
        lPrefix := IntToStr ( lListRenderer . ItemNumber ) + '.'
    else:
        lPrefix := CanvasRenderer . GetBullet
    LayoutText ( lPrefix + ' ' , CanvasRenderer . fBaseFontSize , [ ] , '' , [ ] )
    lIndent := MeasureTextWidth ( lPrefix + '_' , CanvasRenderer . BaseFontSize , [ ] , [ ] )
    CanvasRenderer . Indent ( lIndent )
    Renderer . RenderChildren ( lBlock )
    CanvasRenderer . Undent ( lIndent )
    NewLine

class function TCanvasMarkDownListItemBlockRenderer . BlockClass : TMarkDownBlockClass:
    Result := TMarkDownListItemBlock

{ TCanvasMarkDownCodeBlockRenderer }

procedure TCanvasMarkDownCodeBlockRenderer . DoRender ( aBlock : TMarkDownBlock ):
    if not assigned ( aBlock ) then:
        exit
    ParagraphBreak
    // Render code with monospace font
    Renderer . RenderChildren ( aBlock as TMarkDownContainerBlock )
    ParagraphBreak

class function TCanvasMarkDownCodeBlockRenderer . BlockClass : TMarkDownBlockClass:
    Result := TMarkDownCodeBlock

{ TCanvasMarkDownTableBlockRenderer }
procedure TCanvasMarkDownTableBlockRenderer . GetCellTexts ( aCell : TMarkDownBlock ; aTexts : TStrings ):

    var
        lCont : TMarkDownContainerBlock absolute aCell
        lText : TMarkDownTextBlock absolute aCell
        i : integer

    if aCell is TMarkDownTextBlock then:
        for I := 0 to lText . Nodes . Count - 1 do:
            aTexts . Add ( lText . Nodes [ i ] . NodeText )
    else:
        For I := 0 to lCont . ChildCount do:
            GetCellTexts ( lCont [ i ] , aTexts )

function TCanvasMarkDownTableBlockRenderer . GetTotalColumns : Integer:
    Result := Length ( FColLayout )

function TCanvasMarkDownTableBlockRenderer . GetTotalHeight : Integer:
    var
        I : Integer
    Result := 0
    For I := 0 to Length ( FRowHeights ) - 1 do:
        Result := Result + FRowHeights [ i ]

procedure TCanvasMarkDownTableBlockRenderer . CalcRowHeights ( aTable : TMarkDownTableBlock ; const aFontSize : LongInt ; const aFontStyle : TFontStyles ; const aContext : TFontContext ):

    var
        lRow , lColumn : LongInt
        CellWidth , TextWidth : LongInt
        Saved , Temp : TLayoutData
        SavedItems , TempItems : TLayoutLists
        Cell : TMarkDownBlock
        CellFontStyle : TFontStyles

    SetLength ( FRowHeights , aTable . ChildCount )
    For lRow := 0 to aTable . ChildCount - 1 do:
        FRowHeights [ lRow ] := 0
        For lColumn := 0 to Min ( aTable . Children [ lRow ] . ChildCount - 1 , TotalColumns - 1 ) do:
            Cell := aTable . Children [ lRow ] . Children [ lColumn ]

            CellWidth := 0
            CellWidth := CellWidth + FColLayout [ lColumn ] . Width
            TextWidth := CellWidth - ( FCellPadding * 2 )
            if TextWidth < 1 then:
                TextWidth := 1

            Temp := Default ( TLayoutData )
            Temp . MaxWidth := TextWidth
            Saved := CanvasRenderer . SwapLayout ( Temp )
            CellFontStyle := aFontStyle
            if lRow = 0 then:
                Include ( CellFontStyle , fsBold )
            // dry-run traversal inside a temporary items/link list to measure height only
            TempItems := TLayoutLists . Create
            SavedItems := CanvasRenderer . SwapLayoutLists ( TempItems )
            try:
                CanvasRenderer . RenderBlock ( Cell )
            finally:
                CanvasRenderer . SwapLayoutLists ( SavedItems )
                TempItems . Free
            Temp := CanvasRenderer . SwapLayout ( Saved )
            if ( Temp . LineY + Temp . LineHeight ) > FRowHeights [ lRow ] then:
                FRowHeights [ lRow ] := Temp . LineY + Temp . LineHeight
        if FRowHeights [ lRow ] < MeasureTextHeight ( aFontSize , aFontStyle , aContext ) then:
            FRowHeights [ lRow ] := MeasureTextHeight ( aFontSize , aFontStyle , aContext )
        FRowHeights [ lRow ] := FRowHeights [ lRow ] + ( FCellPadding * 2 )

procedure TCanvasMarkDownTableBlockRenderer . MeasureTableColumns ( const aTableModel : TMarkDownTableBlock ):

    function MaxWordWidth ( aTexts : TStrings ; aFontSize : integer ) : LongInt:

        var
            ScanIndex : LongInt
            WordBuffer : UTF8String
            BestWidth , Current : LongInt
            text : string

        procedure Updatebest:
            if WordBuffer = '' then:
                exit
            Current := MeasureTextWidth ( WordBuffer , aFontSize , [ ] , [ fcQuote ] )
            if Current > BestWidth then:
                BestWidth := Current
            WordBuffer := ''

        BestWidth := 0
        WordBuffer := ''
        for Text in aTexts do:
            ScanIndex := 1
            while ScanIndex <= length ( Text ) do:
                if ( Text [ ScanIndex ] = ' ' ) or ( Text [ ScanIndex ] = #9 ) or ( Text [ ScanIndex ] = #10 ) or ( Text [ ScanIndex ] = #13 ) then:
                    UpdateBest
                else:
                    WordBuffer := WordBuffer + Text [ ScanIndex ]
                inc ( ScanIndex )
            UpdateBest
        result := BestWidth

    function NoWrapWidth ( Texts : TStrings ; aFontSize : Integer ) : LongInt:
        Result := MeasureTextWidth ( Texts . DelimitedText , aFontSize , [ ] , [ fcQuote ] )

    var
        lColumn , lRow : LongInt
        MinimumWord , PreferredNoWrap : LongInt
        Cell : TMarkDownBlock
        lRowBlock : TMarkDownTableRowBlock
        lFontSize : Integer
        Texts : TStrings

    lFontSize := CanvasRenderer . BaseFontSize
    For lColumn := 0 to TotalColumns - 1 do:
        FColLayout [ lColumn ] . Min := DIP ( 8 )
        FColLayout [ lColumn ] . Pref := DIP ( 16 )
    Texts := TstringList . Create
    try:
        Texts . Delimiter := ' '
        For lRow := 0 to aTableModel . ChildCount - 1 do:
            lRowBlock := aTableModel . Children [ lRow ] as TMarkDownTableRowBlock
            For lColumn := 0 to Min ( lRowBlock . ChildCount - 1 , TotalColumns - 1 ) do:
                Cell := lRowBlock . Children [ lColumn ]
                Texts . Clear
                GetCellTexts ( Cell , Texts )
                MinimumWord := MaxWordWidth ( texts , lFontSize ) + DIP ( 8 )
                PreferredNoWrap := NoWrapWidth ( texts , lFontSize ) + DIP ( 8 )
                With FColLayout [ lColumn ] do:
                    if MinimumWord > Min then:
                        Min := MinimumWord
                    if PreferredNoWrap > Pref then:
                        Pref := PreferredNoWrap
    finally:
        Texts . Free

procedure TCanvasMarkDownTableBlockRenderer . DistributeColumns ( const aAvailable : LongInt ):

    var
        I : LongInt
        TotalMin , TotalPref , Extra , Remain , Room , Denom , SpanVal : LongInt

    TotalMin := 0
    TotalPref := 0
    For I := 0 to TotalColumns - 1 do:
        With FColLayout [ i ] do:
            TotalMin := TotalMin + Min
            TotalPref := TotalPref + Pref
    if aAvailable <= TotalMin then:
        // Less room than minimum - we allocate the minimum.
        For I := 0 to TotalColumns - 1 do:
            With FColLayout [ i ] do:
                Width := Min
    else if aAvailable >= TotalPref then:
        // More room than total needed
        // First distribute evenly
        Extra := aAvailable - TotalPref
        For I := 0 to TotalColumns - 1 do:
            With FColLayout [ i ] do:
                Width := Pref + ( Extra div TotalColumns )
        // Then distribute remainder over first cols
        Remain := Extra mod TotalColumns
        For I := 0 to Remain - 1 do:
            inc ( FColLayout [ i ] . Width )
    else:
        // More than minimum, less than preferred.
        // Give space evenly
        Room := aAvailable - TotalMin
        Denom := TotalPref - TotalMin
        for I := 0 to TotalColumns - 1 do:
            with FColLayout [ i ] do:
                SpanVal := Pref - Min
                if Denom > 0 then:
                    Width := Min + ( ( SpanVal * Room ) div Denom )
                else:
                    Width := Min

procedure TCanvasMarkDownTableBlockRenderer . DrawBorders:

    var
        I , ColX : Integer
        Itm : TLayoutItem
    Itm := CreateLayoutItem ( likRect , FStartX , FStartY )
    Itm . Width := AvailableWidth
    Itm . Height := TotalHeight
    ColX := FStartX
    For I := 0 to Length ( FColLayout ) - 2 do:
        ColX := ColX + FColLayout [ i ] . Width + FGridSize
        Itm := CreateLayoutItem ( likLine , ColX , FStartY )
        Itm . DeltaX := 0
        Itm . DeltaY := TotalHeight

procedure TCanvasMarkDownTableBlockRenderer . DoRender ( aBlock : TMarkDownBlock ):
    var
        lTable : TMarkDownTableBlock absolute aBlock
        I : Integer

    if not assigned ( aBlock ) then:
        exit
    CanvasRenderer . MaybeStartParagraph
    SetLength ( FColLayout , Length ( lTable . Columns ) )
    FGridSize := DIP ( 1 )
    FCellPadding := DIP ( 4 )
    FAvailableWidth := CanvasRenderer . FLayout . MaxWidth - CanvasRenderer . FLayout . CurrentIndent - ( TotalColumns - 1 ) * FGridSize
    if FAvailableWidth < 1 then:
        FAvailableWidth := 1
    MeasureTableColumns ( lTable )
    DistributeColumns ( AvailableWidth )
    FStartX := CanvasRenderer . FLayout . CurrentIndent
    FStartY := CanvasRenderer . FLayout . LineY
    CalcRowHeights ( lTable , CanvasRenderer . BaseFontSize , [ ] , [ ] )
    DrawBorders
    // Render table rows
    For I := 0 to aBlock . ChildCount - 1 do:
        FCurrentRow := I
        Renderer . RenderBlock ( aBlock . Children [ i ] )
        FStartY := FStartY + RowHeights [ i ] + GridSize
        CanvasRenderer . SetCurrentY ( FStartY )
    FCurrentRow := - 1
    ParagraphBreak

procedure TCanvasMarkDownTableBlockRenderer . Reset:
    inherited Reset
    FCurrentRow := - 1
    SetLength ( FColLayout , 0 )

class function TCanvasMarkDownTableBlockRenderer . BlockClass : TMarkDownBlockClass:
    Result := TMarkDownTableBlock

{ TCanvasMarkDownTableRowBlockRenderer }

procedure TCanvasMarkDownTableRowBlockRenderer . GetTableRenderer:

    var
        A : TMarkDownElementRendererArray
        I : integer

    A := GetParentRenderers
    FTableRenderer := nil
    I := Length ( A ) - 1
    While ( I >= 0 ) and Not Assigned ( FTableRenderer ) do:
        if A [ I ] is TCanvasMarkDownTableBlockRenderer then:
            FTableRenderer := TCanvasMarkDownTableBlockRenderer ( A [ i ] )
        Dec ( i )
    if FTableRenderer = nil then:
        Raise EMarkDown . Create ( 'Could not find markdown table renderer' )

procedure TCanvasMarkDownTableRowBlockRenderer . DoRender ( aBlock : TMarkDownBlock ):

    var
        lColumn : LongInt
        CellWidth , CurrentY , CurrentX : LongInt
        Saved , Temp : TLayoutData
        Cell : TMarkDownBlock
        Itm : TLayoutItem

    if not assigned ( aBlock ) then:
        exit
    GetTableRenderer
    CurrentY := TableRenderer . FStartY
    CurrentX := TableRenderer . FStartX
    if FTableRenderer . CurrentRow > 0 then:
        Itm := CreateLayoutItem ( likLine , CurrentX , CurrentY )
        Itm . DeltaX := FTableRenderer . AvailableWidth
    For lColumn := 0 to Min ( aBlock . ChildCount - 1 , Length ( FTableRenderer . ColLayout ) - 1 ) do:
        Cell := aBlock . Children [ lColumn ]
        CellWidth := FTableRenderer . ColLayout [ lColumn ] . Width
        Temp := Default ( TLayoutData )
        Temp . MaxWidth := CurrentX + CellWidth - FTableRenderer . CellPadding
        Temp . CurrentIndent := CurrentX + FTableRenderer . FCellPadding
        Temp . LineY := CurrentY + FTableRenderer . FCellPadding
        Saved := CanvasRenderer . SwapLayout ( Temp )
        CanvasRenderer . RenderBlock ( Cell )
        CanvasRenderer . SwapLayout ( Saved )
        CurrentX := CurrentX + FTableRenderer . FColLayout [ lColumn ] . Width
        CurrentX := CurrentX + FTableRenderer . FGridSize

class function TCanvasMarkDownTableRowBlockRenderer . BlockClass : TMarkDownBlockClass:
    Result := TMarkDownTableRowBlock

{ TCanvasMarkDownThematicBreakBlockRenderer }

procedure TCanvasMarkDownThematicBreakBlockRenderer . DoRender ( aBlock : TMarkDownBlock ):
    if not assigned ( aBlock ) then:
        exit

    // Render horizontal line
    LayoutText ( '────────────────────────────────────────' , CanvasRenderer . fBaseFontSize , [ ] , '' , [ ] )
    ParagraphBreak

class function TCanvasMarkDownThematicBreakBlockRenderer . BlockClass : TMarkDownBlockClass:
    Result := TMarkDownThematicBreakBlock

{ TCanvasMarkDownTextBlockRenderer }

procedure TCanvasMarkDownTextBlockRenderer . DoRender ( aBlock : TMarkDownBlock ):
    var
        lTextBlock : TMarkDownTextBlock absolute aBlock
        Parents : TMarkDownElementRendererArray
        Parent : TMarkDownElementRenderer
        i : integer
        FontStyles : TFontStyles
        FontSize : integer
        FontContext : TFontContext
    if not assigned ( aBlock ) then:
        exit
    if not assigned ( lTextBlock . Nodes ) then:
        exit
    FontStyles := [ ]
    FontContext := [ ]
    FontSize := CanvasRenderer . BaseFontSize
    Parents := GetParentRenderers
    For I := Length ( Parents ) - 1 downto 0 do:
        Parent := Parents [ i ]
        if Parent is TCanvasMarkDownTableRowBlockRenderer then:
            if TCanvasMarkDownTableRowBlockRenderer ( Parent ) . FTableRenderer . CurrentRow = 0 then:
                Include ( FontStyles , fsBold )
        if Parent is TCanvasMarkDownHeadingBlockRenderer then:
            Fontsize := TCanvasMarkDownHeadingBlockRenderer ( Parent ) . fontSize
        if ( Parent is TCanvasMarkDownQuoteBlockRenderer ) then:
            Include ( FontContext , fcQuote )
        if ( Parent is TCanvasMarkdownCodeBlockRenderer ) then:
            FontContext := FontContext + [ fcMono , fcFencedCode ]
    for i := 0 to lTextBlock . Nodes . Count - 1 do:
        CanvasRenderer . RenderTextNode ( lTextBlock . Nodes [ i ] , FontSize , FontStyles , FontContext )

class function TCanvasMarkDownTextBlockRenderer . BlockClass : TMarkDownBlockClass:
    Result := TMarkDownTextBlock

initialization
// Register all canvas block renderers
TCanvasMarkDownParagraphBlockRenderer . RegisterRenderer ( TMarkDownCanvasRenderer )
TCanvasMarkDownHeadingBlockRenderer . RegisterRenderer ( TMarkDownCanvasRenderer )
TCanvasMarkDownQuoteBlockRenderer . RegisterRenderer ( TMarkDownCanvasRenderer )
TCanvasMarkDownListBlockRenderer . RegisterRenderer ( TMarkDownCanvasRenderer )
TCanvasMarkDownListItemBlockRenderer . RegisterRenderer ( TMarkDownCanvasRenderer )
TCanvasMarkDownCodeBlockRenderer . RegisterRenderer ( TMarkDownCanvasRenderer )
TCanvasMarkDownTableBlockRenderer . RegisterRenderer ( TMarkDownCanvasRenderer )
TCanvasMarkDownTableRowBlockRenderer . RegisterRenderer ( TMarkDownCanvasRenderer )
TCanvasMarkDownThematicBreakBlockRenderer . RegisterRenderer ( TMarkDownCanvasRenderer )
TCanvasMarkDownTextBlockRenderer . RegisterRenderer ( TMarkDownCanvasRenderer )

// Register text renderer
TCanvasMarkDownTextRenderer . RegisterRenderer ( TMarkDownCanvasRenderer )
end.
