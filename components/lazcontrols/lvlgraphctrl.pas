{ LvlGraphCtrl

  Copyright (C) 2013 Lazarus team

  This library is free software; you can redistribute it and/or modify it
  under the same terms as the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
}
unit LvlGraphCtrl
{off $DEFINE LvlGraphConsistencyCheck}
{off $DEFINE CheckMinXGraph}

{$mode objfpc}
{$H+}
{$IFDEF LvlGraphConsistencyCheck}
{$ASSERTIONS ON}
{$ELSE}
{$ASSERTIONS OFF}
{$ENDIF}

interface

// LCL
// LazUtils
uses Classes , SysUtils , Types , Math , TypInfo , FPimage , FPCanvas , AVL_Tree , LMessages , LCLType , LCLIntf , Graphics , Controls , ImgList , Forms , Themes , GraphType , LazLoggerBase , AvgLvlTree

type
    TLazCtrlPalette = array of TFPColor

const
    DefaultLvlGraphNodeImageEffect = gdeNormal
type
    TLvlGraph = class
    TLvlGraphEdge = class
    TLvlGraphLevel = class
    TLvlGraphNode = class
    TLvlGraphNodeArray = array of TLvlGraphNode

    { TLvlGraphNode }

    TLvlGraphNode = class ( TPersistent ):
        private
        FCaption : string
        FColor : TFPColor
        FDrawnCaptionRect : TRect
        FGraph : TLvlGraph
        FImageEffect : TGraphicsDrawEffect
        FImageIndex : integer
        FInEdges : TFPList
        // list of TLvlGraphEdge
        FDrawSize : integer
        FInWeight : single
        FLevel : TLvlGraphLevel
        FNextSelected : TLvlGraphNode
        FOutEdges : TFPList
        // list of TLvlGraphEdge
        FDrawPosition : integer
        FOutWeight : single
        FOverlayIndex : integer
        FPrevSelected : TLvlGraphNode
        FSelected : boolean
        FSubGraph : Integer
        FVisible : boolean
        function GetIndexInLevel : integer
        function GetInEdges ( Index : integer ) : TLvlGraphEdge; inline;
        function GetOutEdges ( Index : integer ) : TLvlGraphEdge; inline;
        procedure SetCaption ( AValue : string )
        procedure SetColor ( AValue : TFPColor )
        procedure OnLevelDestroy
        procedure SetDrawCenter ( AValue : integer )
        procedure SetDrawSize ( AValue : integer )
        procedure SetImageEffect ( AValue : TGraphicsDrawEffect )
        procedure SetImageIndex ( AValue : integer )
        procedure SetIndexInLevel ( AValue : integer )
        procedure SetLevel ( AValue : TLvlGraphLevel )
        procedure SetOverlayIndex ( AValue : integer )
        procedure SetSelected ( AValue : boolean )
        procedure SetSubGraph ( AValue : Integer )
        procedure SetVisible ( AValue : boolean )
        procedure UnbindLevel
        procedure SelectionChanged
        function GetDrawCenter : integer
        protected
        property SubGraph : Integer read FSubGraph write SetSubGraph
        public
        Data : Pointer
        // free for user data
        constructor Create ( TheGraph : TLvlGraph ; TheCaption : string ; TheLevel : TLvlGraphLevel )
        destructor Destroy; override;
        procedure Clear
        procedure Invalidate
        property Color : TFPColor read FColor write SetColor
        property Caption : string read FCaption write SetCaption
        property Visible : boolean read FVisible write SetVisible
        property ImageIndex : integer read FImageIndex write SetImageIndex
        property OverlayIndex : integer read FOverlayIndex write SetOverlayIndex
        // requires ImageIndex>=0
        property ImageEffect : TGraphicsDrawEffect read FImageEffect write SetImageEffect default DefaultLvlGraphNodeImageEffect
        property Graph : TLvlGraph read FGraph
        procedure SortEdges
        function IndexOfInEdge ( Source : TLvlGraphNode ) : integer
        function FindInEdge ( Source : TLvlGraphNode ) : TLvlGraphEdge; virtual;
        function InEdgeCount : integer; inline;
        property InEdges [ Index : integer ] : TLvlGraphEdge read GetInEdges
        function IndexOfOutEdge ( Target : TLvlGraphNode ) : integer
        function FindOutEdge ( Target : TLvlGraphNode ) : TLvlGraphEdge; virtual;
        function OutEdgeCount : integer
        property OutEdges [ Index : integer ] : TLvlGraphEdge read GetOutEdges
        function GetVisibleSourceNodes : TLvlGraphNodeArray
        function GetVisibleSourceNodesAsAVLTree : TAvlTree
        function GetVisibleTargetNodes : TLvlGraphNodeArray
        function GetVisibleTargetNodesAsAVLTree : TAvlTree
        property IndexInLevel : integer read GetIndexInLevel write SetIndexInLevel
        property Level : TLvlGraphLevel read FLevel write SetLevel
        property Selected : boolean read FSelected write SetSelected
        property NextSelected : TLvlGraphNode read FNextSelected
        property PrevSelected : TLvlGraphNode read FPrevSelected
        property DrawPosition : integer read FDrawPosition write FDrawPosition
        // position in a level
        property DrawSize : integer read FDrawSize write SetDrawSize default 1
        property DrawCenter : integer read GetDrawCenter write SetDrawCenter
        function DrawPositionEnd : integer
        // = DrawPosition+Max(InSize,OutSize)
        property DrawnCaptionRect : TRect read FDrawnCaptionRect
        // last draw position of caption with scrolling
        property InWeight : single read FInWeight
        // total weight of InEdges
        property OutWeight : single read FOutWeight
        // total weight of OutEdges
    TLvlGraphNodeClass = class of TLvlGraphNode
    PLvlGraphNode = ^ TLvlGraphNode

    { TLvlGraphEdge }

    TLvlGraphEdge = class ( TPersistent ):
        private
        type
            {edsHighlighted,}
            TLvlGraphEdgeDrawStyle = ( edsNodeSelected )
            TLvlGraphEdgeDrawStyles = set of TLvlGraphEdgeDrawStyle
        private
        FDrawStyles : TLvlGraphEdgeDrawStyles
        FBackEdge : boolean
        FNoGapCircle : boolean
        // a circle between 2 nodes, with no levels between => both edges paint in the same location
        FDrawnAt : TRect
        FHighlighted : boolean
        FSource : TLvlGraphNode
        FTarget : TLvlGraphNode
        FWeight : single
        procedure SetDrawStyles ( AValue : TLvlGraphEdgeDrawStyles )
        procedure SetHighlighted ( AValue : boolean )
        procedure SetWeight ( AValue : single )
        property DrawStyles : TLvlGraphEdgeDrawStyles read FDrawStyles write SetDrawStyles
        protected
        procedure RevertDirection
        public
        Data : Pointer
        // free for user data
        constructor Create ( TheSource : TLvlGraphNode ; TheTarget : TLvlGraphNode )
        destructor Destroy; override;
        property Source : TLvlGraphNode read FSource
        property Target : TLvlGraphNode read FTarget
        property Weight : single read FWeight write SetWeight
        // >=0
        function IsBackEdge : boolean
        property BackEdge : boolean read FBackEdge
        // edge had its direction reverted (source <> target exchanged)
        property Highlighted : boolean read FHighlighted write SetHighlighted
        property DrawnAt : TRect read FDrawnAt
        // last drawn with scrolling
        function GetVisibleSourceNodes : TLvlGraphNodeArray
        function GetVisibleSourceNodesAsAVLTree : TAvlTree
        function GetVisibleTargetNodes : TLvlGraphNodeArray
        function GetVisibleTargetNodesAsAVLTree : TAvlTree
        function AsString : string
    TLvlGraphEdgeClass = class of TLvlGraphEdge
    TLvlGraphEdgeArray = array of TLvlGraphEdge
    PLvlGraphEdge = ^ TLvlGraphEdge

    { TLvlGraphLevel }

    TLvlGraphLevel = class ( TPersistent ):
        private
        FGraph : TLvlGraph
        FIndex : integer
        fNodes : TFPList
        FDrawPosition : integer
        function GetNodes ( Index : integer ) : TLvlGraphNode
        procedure SetDrawPosition ( AValue : integer )
        procedure MoveNode ( Node : TLvlGraphNode ; NewIndexInLevel : integer )
        public
        Data : Pointer
        // free for user data
        constructor Create ( TheGraph : TLvlGraph ; TheIndex : integer )
        destructor Destroy; override;
        procedure Invalidate
        property Nodes [ Index : integer ] : TLvlGraphNode read GetNodes
        default
        function IndexOf ( Node : TLvlGraphNode ) : integer
        function Count : integer
        function GetTotalInOutWeights : single
        // sum of all nodes Max(InWeight,OutWeight)
        property Index : integer read FIndex
        property Graph : TLvlGraph read FGraph
        property DrawPosition : integer read FDrawPosition write SetDrawPosition
    TLvlGraphLevelClass = class of TLvlGraphLevel

    { TLvlGraphSubGraph }

    TLvlGraphSubGraph = class ( TPersistent ):
        private
        FGraph : TLvlGraph
        FHighestLevel : integer
        FIndex : integer
        FLowestLevel : integer
        public
        constructor Create ( TheGraph : TLvlGraph ; TheIndex : integer )
        destructor Destroy; override;
        property Graph : TLvlGraph read FGraph
        property Index : integer read FIndex
        property LowestLevel : integer read FLowestLevel
        property HighestLevel : integer read FHighestLevel

    TOnLvlGraphStructureChanged = procedure ( Sender , Element : TObject ; Operation : TOperation ) of object

    // create for each edge separate hidden nodes, this creates a lot of hidden nodes
    // combine hidden nodes at source (outgoing edge)
    // combine hidden nodes at target (incoming edge)
    // combine hidden nodes at source or target, whichever has more edges
    TLvlGraphEdgeSplitMode = ( lgesNone , lgesSeparate , lgesMergeSource , lgesMergeTarget , lgesMergeHighest )

    { TLvlGraph }

    TLvlGraph = class ( TPersistent ):
        private
        FEdgeClass : TLvlGraphEdgeClass
        FFirstSelected : TLvlGraphNode
        FLastSelected : TLvlGraphNode
        FLevelClass : TLvlGraphLevelClass
        FNodeClass : TLvlGraphNodeClass
        FOnInvalidate : TNotifyEvent
        FNodes : TFPList
        // list of TLvlGraphNode
        fLevels : TFPList
        fSubGraphs : TFPList
        FCaseSensitive : Boolean
        FOnSelectionChanged : TNotifyEvent
        FOnStructureChanged : TOnLvlGraphStructureChanged
        function GetLevelCount : integer
        function GetLevels ( Index : integer ) : TLvlGraphLevel
        function GetNodes ( Index : integer ) : TLvlGraphNode
        function GetSubGraphCount : integer
        function GetSubGraphs ( Index : integer ) : TLvlGraphSubGraph
        procedure SetLevelCount ( AValue : integer )
        procedure InternalRemoveNode ( Node : TLvlGraphNode )
        procedure InternalRemoveLevel ( Lvl : TLvlGraphLevel )
        protected
        procedure SelectionChanged
        function NewLevelAtIndex ( AnIndex , ASubGraphIndex : integer ) : TLvlGraphLevel
        public
        Data : Pointer
        // free for user data
        constructor Create
        destructor Destroy; override;
        procedure Clear

        procedure Invalidate
        procedure StructureChanged ( Element : TObject ; Operation : TOperation )
        property OnInvalidate : TNotifyEvent read FOnInvalidate write FOnInvalidate
        property OnSelectionChanged : TNotifyEvent read FOnSelectionChanged write FOnSelectionChanged
        property OnStructureChanged : TOnLvlGraphStructureChanged read FOnStructureChanged write FOnStructureChanged
        // node, edge, level was added/deleted

        // nodes
        function NodeCount : integer
        property Nodes [ Index : integer ] : TLvlGraphNode read GetNodes
        function GetNode ( aCaption : string ; CreateIfNotExists : boolean ) : TLvlGraphNode
        function CreateHiddenNode ( Level : integer = 0 ) : TLvlGraphNode
        property NodeClass : TLvlGraphNodeClass read FNodeClass
        property FirstSelected : TLvlGraphNode read FFirstSelected
        property LastSelected : TLvlGraphNode read FLastSelected
        procedure ClearSelection
        procedure SingleSelect ( Node : TLvlGraphNode )
        function IsMultiSelection : boolean
        property CaseSensitive : Boolean read FCaseSensitive write FCaseSensitive

        // edges
        function GetEdge ( SourceCaption , TargetCaption : string ; CreateIfNotExists : boolean ) : TLvlGraphEdge
        function GetEdge ( Source , Target : TLvlGraphNode ; CreateIfNotExists : boolean ) : TLvlGraphEdge
        property EdgeClass : TLvlGraphEdgeClass read FEdgeClass

        property SubGraphs [ Index : integer ] : TLvlGraphSubGraph read GetSubGraphs
        property SubGraphCount : integer read GetSubGraphCount
        // levels
        property Levels [ Index : integer ] : TLvlGraphLevel read GetLevels
        property LevelCount : integer read GetLevelCount write SetLevelCount
        property LevelClass : TLvlGraphLevelClass read FLevelClass

        procedure FindIndependentGraphs
        procedure CreateTopologicalLevels ( HighLevels , ReduceBackEdges : boolean )
        // create levels from edges
        procedure MinimizeEdgeLens ( HighLevels : boolean )
        // requires that BackEdge have been processed by procedure MarkBackEdges
        procedure LimitLevelHeights ( MaxHeight : integer ; MaxHeightRel : Single )
        procedure SplitLongEdges ( SplitMode : TLvlGraphEdgeSplitMode )
        // split long edges by adding hidden nodes
        procedure ScaleNodeDrawSizes ( NodeGapAbove , NodeGapBelow , HardMaxTotal , HardMinOneNode , SoftMaxTotal , SoftMinOneNode : integer ; out PixelPerWeight : single )
        procedure SetAllNodeDrawSizes ( PixelPerWeight : single = 1.0 ; MinWeight : single = 0.0 )
        procedure FixBackEdges
        procedure MarkBackEdges
        procedure MinimizeCrossings
        // permutate nodes to minimize crossings
        // MinimizeOverlappings: Adjust Node.DrawPosition to ensure all nodes have the required gaps between them.
        procedure MinimizeOverlappings ( MinPos : integer = 0 ; NodeGapAbove : integer = 1 ; NodeGapBelow : integer = 1 )
        procedure MinimizeOverlappings ( MinPos : integer ; NodeGapAbove : integer ; NodeGapBelow : integer ; aLevel : integer )
        procedure StraightenGraph
        procedure SetColors ( Palette : TLazCtrlPalette )

        // debugging
        procedure WriteDebugReport ( Msg : string )
        procedure ConsistencyCheck ( WithBackEdge : boolean )

type
    // automatic graph layout after graph was changed
    // CreateTopologicalLevels (AutoLayout) will attempts to find an order with less BackEdges
    // put nodes topologically at higher levels
    // If nodes are not fixed to a level by neighbours on both side, find the level which reduces total edge len the most
    // Minimize vertical up/down movement of edges
    // when mouse over node highlight node and its edges
    // when mouse near an edge highlight edge and its edges, lgoHighlightNodeUnderMouse takes precedence
    TLvlGraphCtrlOption = ( lgoAutoLayout , lgoReduceBackEdges , lgoHighLevels , lgoMinimizeEdgeLens , lgoStraightenGraph , lgoHighlightNodeUnderMouse , lgoHighlightEdgeNearMouse , lgoMouseSelects )
    TLvlGraphCtrlOptions = set of TLvlGraphCtrlOption
const
    DefaultLvlGraphCtrlOptions = [ lgoAutoLayout , lgoStraightenGraph , lgoHighlightNodeUnderMouse , lgoHighlightEdgeNearMouse , lgoMouseSelects ]

type
    TLvlGraphNodeCaptionPosition = ( lgncLeft , lgncTop , lgncRight , lgncBottom )
    TLvlGraphNodeCaptionPositions = set of TLvlGraphNodeCaptionPosition

    TLvlGraphNodeShape = ( lgnsNone , lgnsRectangle , lgnsEllipse )
    TLvlGraphNodeShapes = set of TLvlGraphNodeShape

    TLvlGraphNodeColoring = ( lgncNone , lgncRGB )
    TLvlGraphNodeColorings = set of TLvlGraphNodeColoring

const
    // node style
    DefaultLvlGraphNodeWith = 10
    DefaultLvlGraphNodeCaptionScale = 0.7
    DefaultLvlGraphNodeCaptionPosition = lgncTop
    DefaultLvlGraphNodeGapLeft = 2
    DefaultLvlGraphNodeGapRight = 2
    DefaultLvlGraphNodeGapTop = 1
    DefaultLvlGraphNodeGapBottom = 1
    DefaultLvlGraphNodeShape = lgnsRectangle
    DefaultLvlGraphNodeColoring = lgncRGB

type
    TLvlGraphEdgeShape = ( lgesStraight , lgesCurved )
    TLvlGraphEdgeShapes = set of TLvlGraphEdgeShape

const
    // edge style
    DefaultLvlGraphEdgeSplitMode = lgesMergeHighest
    DefaultLvlGraphEdgeNearMouseDistMax = 5
    DefaultLvlGraphEdgeShape = lgesCurved
    DefaultLvlGraphEdgeColor = clSilver
    DefaultLvlGraphEdgeWidth = 1
    DefaultLvlGraphEdgeHighlightColor = clBlack
    DefaultLvlGraphEdgeHighlightWidth = 3
    DefaultLvlGraphEdgeNodeSelectedColor = clAqua
    DefaultLvlGraphEdgeNodeSelectedWidth = 1
    DefaultLvlGraphEdgeBackColor = clRed
    DefaultLvlGraphEdgeBackHighlightColor = clBlue
    DefaultLvlGraphEdgeBackNodeSelectedColor = clFuchsia
    DefaultMaxLevelHeightAbs = 0
    DefaultMaxLevelHeightRel = single ( 1.5 )

type

    TCustomLvlGraphControl = class

    { TLvlGraphNodeStyle }

    TLvlGraphNodeStyle = class ( TPersistent ):
        private
        FCaptionPosition : TLvlGraphNodeCaptionPosition
        FCaptionScale : single
        FColoring : TLvlGraphNodeColoring
        FControl : TCustomLvlGraphControl
        FDefaultImageIndex : integer
        FGapBottom : integer
        FGapLeft : integer
        FGapRight : integer
        FGapTop : integer
        FShape : TLvlGraphNodeShape
        FWidth : integer
        procedure SetCaptionPosition ( AValue : TLvlGraphNodeCaptionPosition )
        procedure SetCaptionScale ( AValue : single )
        procedure SetColoring ( AValue : TLvlGraphNodeColoring )
        procedure SetDefaultImageIndex ( AValue : integer )
        procedure SetGapBottom ( AValue : integer )
        procedure SetGapLeft ( AValue : integer )
        procedure SetGapRight ( AValue : integer )
        procedure SetGapTop ( AValue : integer )
        procedure SetShape ( AValue : TLvlGraphNodeShape )
        procedure SetWidth ( AValue : integer )
        public
        constructor Create ( AControl : TCustomLvlGraphControl )
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        function Equals ( Obj : TObject ) : boolean; override;
        property Control : TCustomLvlGraphControl read FControl
        published
        property CaptionPosition : TLvlGraphNodeCaptionPosition read FCaptionPosition write SetCaptionPosition default DefaultLvlGraphNodeCaptionPosition
        property CaptionScale : single read FCaptionScale write SetCaptionScale default DefaultLvlGraphNodeCaptionScale
        property Shape : TLvlGraphNodeShape read FShape write SetShape default DefaultLvlGraphNodeShape
        property GapLeft : integer read FGapLeft write SetGapLeft default DefaultLvlGraphNodeGapLeft
        // used by AutoLayout
        property GapTop : integer read FGapTop write SetGapTop default DefaultLvlGraphNodeGapTop
        // used by AutoLayout
        property GapRight : integer read FGapRight write SetGapRight default DefaultLvlGraphNodeGapRight
        // used by AutoLayout
        property GapBottom : integer read FGapBottom write SetGapBottom default DefaultLvlGraphNodeGapBottom
        // used by AutoLayout
        property Width : integer read FWidth write SetWidth default DefaultLvlGraphNodeWith
        property DefaultImageIndex : integer read FDefaultImageIndex write SetDefaultImageIndex
        property Coloring : TLvlGraphNodeColoring read FColoring write SetColoring

    { TLvlGraphEdgeStyle }

    TLvlGraphEdgeStyle = class ( TPersistent ):
        private
        FBackColor : TColor
        FBackNodeSelectedColor : TColor
        FColor : TColor
        FControl : TCustomLvlGraphControl
        FBackHighlightColor : TColor
        FHighlightColor : TColor
        FHighlightWidth : integer
        FMouseDistMax : integer
        FNodeSelectedColor : TColor
        FNodeSelectedWidth : integer
        FShape : TLvlGraphEdgeShape
        FSplitMode : TLvlGraphEdgeSplitMode
        FWidth : integer
        procedure SetBackColor ( AValue : TColor )
        procedure SetBackHighlightColor ( AValue : TColor )
        procedure SetBackNodeSelectedColor ( AValue : TColor )
        procedure SetColor ( AValue : TColor )
        procedure SetHighlightColor ( AValue : TColor )
        procedure SetHighlightWidth ( const AValue : integer )
        procedure SetMouseDistMax ( AValue : integer )
        procedure SetNodeSelectedColor ( AValue : TColor )
        procedure SetNodeSelectedWidth ( AValue : integer )
        procedure SetShape ( AValue : TLvlGraphEdgeShape )
        procedure SetSplitMode ( AValue : TLvlGraphEdgeSplitMode )
        procedure SetWidth ( const AValue : integer )
        public
        constructor Create ( AControl : TCustomLvlGraphControl )
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        function Equals ( Obj : TObject ) : boolean; override;
        property Control : TCustomLvlGraphControl read FControl
        published
        property BackColor : TColor read FBackColor write SetBackColor default DefaultLvlGraphEdgeBackColor
        property BackHighlightColor : TColor read FBackHighlightColor write SetBackHighlightColor default DefaultLvlGraphEdgeBackHighlightColor
        property BackNodeSelectedColor : TColor read FBackNodeSelectedColor write SetBackNodeSelectedColor default DefaultLvlGraphEdgeBackNodeSelectedColor
        property Color : TColor read FColor write SetColor default DefaultLvlGraphEdgeColor
        property HighlightColor : TColor read FHighlightColor write SetHighlightColor default DefaultLvlGraphEdgeHighlightColor
        property HighlightWidth : integer read FHighlightWidth write SetHighlightWidth default DefaultLvlGraphEdgeHighlightWidth
        property NodeSelectedColor : TColor read FNodeSelectedColor write SetNodeSelectedColor default DefaultLvlGraphEdgeNodeSelectedColor
        property NodeSelectedWidth : integer read FNodeSelectedWidth write SetNodeSelectedWidth default DefaultLvlGraphEdgeNodeSelectedWidth
        property MouseDistMax : integer read FMouseDistMax write SetMouseDistMax default DefaultLvlGraphEdgeNearMouseDistMax
        property Shape : TLvlGraphEdgeShape read FShape write SetShape default DefaultLvlGraphEdgeShape
        property SplitMode : TLvlGraphEdgeSplitMode read FSplitMode write SetSplitMode default DefaultLvlGraphEdgeSplitMode
        property Width : integer read FWidth write SetWidth default DefaultLvlGraphEdgeWidth

    { TLvlGraphLimits }

    TLvlGraphLimits = class ( TPersistent ):
        private
        FControl : TCustomLvlGraphControl
        FMaxLevelHeightAbs : integer
        FMaxLevelHeightRel : single
        procedure SetMaxLevelHeightAbs ( AValue : integer )
        procedure SetMaxLevelHeightRel ( AValue : single )
        public
        constructor Create ( AControl : TCustomLvlGraphControl )
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        function Equals ( Obj : TObject ) : boolean; override;
        property Control : TCustomLvlGraphControl read FControl
        published
        // Maximum amount of visible (user specified nodes) in a level. (0 = ignore)
        property MaxLevelHeightAbs : integer read FMaxLevelHeightAbs write SetMaxLevelHeightAbs default DefaultMaxLevelHeightAbs
        // Relative max amount of visible nodes per level. Limit := Max(3, sqr(NodeCount) * MaxLevelHeightRel) / (0 = ignore)
        property MaxLevelHeightRel : single read FMaxLevelHeightRel write SetMaxLevelHeightRel default DefaultMaxLevelHeightRel

    TLvlGraphControlFlag = ( lgcNeedInvalidate , lgcNeedAutoLayout , lgcIgnoreGraphInvalidate , lgcUpdatingScrollBars , lgcFocusedPainting , lgcPendingSelectionChanged )
    TLvlGraphControlFlags = set of TLvlGraphControlFlag

    TLvlGraphMinimizeOverlappingsEvent = procedure ( var MinPos : integer ; var NodeGapInFront : integer ; var NodeGapBehind : integer ; var Handled : Boolean ) of object
    TLvlGraphDrawStep = ( lgdsBackground , lgdsHeader , lgdsNormalEdges , lgdsNodeCaptions , lgdsHighlightedEdges , lgdsNodes , lgdsFinish )
    TLvlGraphDrawSteps = set of TLvlGraphDrawStep
    TLvlGraphDrawEvent = procedure ( Step : TLvlGraphDrawStep ; var Skip : boolean ) of object

    { TCustomLvlGraphControl }

    TCustomLvlGraphControl = class ( TCustomControl ):
        private
        FEdgeStyle : TLvlGraphEdgeStyle
        FEdgeNearMouse : TLvlGraphEdge
        FGraph : TLvlGraph
        FImageChangeLink : TChangeLink
        FImages : TCustomImageList
        FLimits : TLvlGraphLimits
        FNodeStyle : TLvlGraphNodeStyle
        FNodeUnderMouse : TLvlGraphNode
        FOnDrawStep : TLvlGraphDrawEvent
        FOnEndAutoLayout : TNotifyEvent
        FOnMinimizeCrossings : TNotifyEvent
        FOnMinimizeOverlappings : TLvlGraphMinimizeOverlappingsEvent
        FOnSelectionChanged : TNotifyEvent
        FOnStartAutoLayout : TNotifyEvent
        FOptions : TLvlGraphCtrlOptions
        FZoom : Single
        FPixelPerWeight : single
        FScrollLeft : integer
        FScrollLeftMax : integer
        FScrollTopMax : integer
        FScrollTop : integer
        fUpdateLock : integer
        FFlags : TLvlGraphControlFlags
        procedure ColorNodesRandomRGB
        procedure DrawCaptions ( const TxtH : integer )
        procedure ComputeEdgeCoords
        procedure DrawEdges ( Highlighted : boolean )
        procedure DrawNodes
        function GetSelectedNode : TLvlGraphNode
        procedure SetEdgeNearMouse ( AValue : TLvlGraphEdge )
        procedure SetImages ( AValue : TCustomImageList )
        procedure SetNodeStyle ( AValue : TLvlGraphNodeStyle )
        procedure SetNodeUnderMouse ( AValue : TLvlGraphNode )
        procedure SetOptions ( AValue : TLvlGraphCtrlOptions )
        procedure SetScrollLeft ( AValue : integer )
        procedure SetScrollTop ( AValue : integer )
        function ClientPosFor ( AGraphPoint : TPoint ) : TPoint; overload;
        function ClientPosFor ( AGraphRect : TRect ) : TRect; overload;
        function ApplyZoom ( c : Integer ) : Integer; overload;
        function ApplyZoom ( p : TPoint ) : TPoint; overload;
        function ApplyZoom ( r : TRect ) : TRect; overload;
        function GetZoomedTop ( ANode : TLvlGraphNode ) : Integer; overload;
        function GetZoomedCenter ( ANode : TLvlGraphNode ) : Integer; overload;
        function GetZoomedBottom ( ANode : TLvlGraphNode ) : Integer; overload;
        procedure SetSelectedNode ( AValue : TLvlGraphNode )
        procedure UpdateScrollBars
        procedure WMHScroll ( var Msg : TLMScroll ); message LM_HSCROLL;
        procedure WMVScroll ( var Msg : TLMScroll ); message LM_VSCROLL;
        procedure WMMouseWheel ( var Message : TLMMouseEvent ); message LM_MOUSEWHEEL;
        procedure ImageListChange ( Sender : TObject )
        protected
        procedure GraphInvalidate ( Sender : TObject ); virtual;
        procedure GraphSelectionChanged ( Sender : TObject ); virtual;
        procedure GraphStructureChanged ( Sender , Element : TObject ; Operation : TOperation ); virtual;
        procedure DoSetBounds ( ALeft , ATop , AWidth , AHeight : integer ); override;
        procedure DoStartAutoLayout; virtual;
        procedure DoMinimizeCrossings; virtual;
        procedure DoAutoLayoutLevels ( TxtHeight : integer ); virtual;
        procedure DoMinimizeOverlappings ( MinPos : integer = 0 ; NodeGapInFront : integer = 1 ; NodeGapBehind : integer = 1 ); virtual;
        procedure DoEndAutoLayout; virtual;
        // draw line at Edge.DrawX1,Y1,X2,Y2 with current Canvas colors
        procedure DoDrawEdge ( Edge : TLvlGraphEdge ); virtual;
        procedure Paint; override;
        function Draw ( Step : TLvlGraphDrawStep ) : boolean; virtual;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseLeave; override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure CreateWnd; override;
        procedure HighlightEdgesConnectedToSelection
        procedure HighlightConnectedEgdes ( Element : TObject )
        procedure DoOnShowHint ( HintInfo : PHintInfo ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure EraseBackground ( {%H-} DC : HDC ); override;
        property Graph : TLvlGraph read FGraph
        procedure Clear
        procedure AutoLayout; virtual;
        procedure Invalidate; override;
        procedure InvalidateAutoLayout
        procedure BeginUpdate
        procedure EndUpdate
        function IsUpdating : boolean
        function GetNodeAt ( X , Y : integer ) : TLvlGraphNode
        function GetEdgeAt ( X , Y : integer ; out Distance : integer ) : TLvlGraphEdge
        class function GetControlClassDefaultSize : TSize; override;
        function GetDrawSize : TPoint
        public
        property NodeStyle : TLvlGraphNodeStyle read FNodeStyle write SetNodeStyle
        property NodeUnderMouse : TLvlGraphNode read FNodeUnderMouse write SetNodeUnderMouse
        property EdgeNearMouse : TLvlGraphEdge read FEdgeNearMouse write SetEdgeNearMouse
        property EdgeStyle : TLvlGraphEdgeStyle read FEdgeStyle
        property Limits : TLvlGraphLimits read FLimits
        property Options : TLvlGraphCtrlOptions read FOptions write SetOptions default DefaultLvlGraphCtrlOptions
        property OnSelectionChanged : TNotifyEvent read FOnSelectionChanged write FOnSelectionChanged
        property ScrollTop : integer read FScrollTop write SetScrollTop
        property ScrollTopMax : integer read FScrollTopMax
        property ScrollLeft : integer read FScrollLeft write SetScrollLeft
        property ScrollLeftMax : integer read FScrollLeftMax
        property OnMinimizeCrossings : TNotifyEvent read FOnMinimizeCrossings write FOnMinimizeCrossings
        // provide an alternative minimize crossing algorithm
        property OnMinimizeOverlappings : TLvlGraphMinimizeOverlappingsEvent read FOnMinimizeOverlappings write FOnMinimizeOverlappings
        // provide an alternative minimize overlappings algorithm
        property OnStartAutoLayout : TNotifyEvent read FOnStartAutoLayout write FOnStartAutoLayout
        property OnEndAutoLayout : TNotifyEvent read FOnEndAutoLayout write FOnEndAutoLayout
        property OnDrawStep : TLvlGraphDrawEvent read FOnDrawStep write FOnDrawStep
        property Images : TCustomImageList read FImages write SetImages
        property PixelPerWeight : single read FPixelPerWeight
        property SelectedNode : TLvlGraphNode read GetSelectedNode write SetSelectedNode
        property ShowHint default True

    { TLvlGraphControl }

    TLvlGraphControl = class ( TCustomLvlGraphControl ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property BorderStyle
        property BorderWidth
        property Color
        property Constraints
        property DragCursor
        property DragKind
        property DragMode
        property EdgeStyle
        property Enabled
        property Font
        property NodeStyle
        property OnClick
        property OnContextPopup
        property OnDblClick
        property OnDragDrop
        property OnDragOver
        property OnDrawStep
        property OnEndAutoLayout
        property OnEndDrag
        property OnEnter
        property OnExit
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMinimizeCrossings
        property OnMinimizeOverlappings
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnSelectionChanged
        property OnShowHint
        property OnStartAutoLayout
        property OnStartDrag
        property OnUTF8KeyPress
        property Options
        property ParentColor default False
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ShowHint
        property TabOrder
        property TabStop default True
        property Tag
        property Visible

function GetCCPaletteRGB ( Cnt : integer ; Shuffled : boolean ) : TLazCtrlPalette
procedure ShuffleCCPalette ( {%H-} Palette : TLazCtrlPalette )
function Darker ( const c : TColor ) : TColor; overload;
function GetManhattanDistancePointLine ( X , Y , LineX1 , LineY1 , LineX2 , LineY2 : integer ) : integer
function GetDistancePointLine ( X , Y , LineX1 , LineY1 , LineX2 , LineY2 : integer ) : integer
function GetDistancePointPoint ( X1 , Y1 , X2 , Y2 : integer ) : integer

// level graph
procedure LvlGraphMinimizeCrossings ( Graph : TLvlGraph ); overload;
procedure LvlGraphHighlightNode ( Node : TLvlGraphNode ; HighlightedElements : TAvlTree ; FollowIn , FollowOut : boolean )
function CompareLGNodesByCenterPos ( Node1 , Node2 : Pointer ) : integer
procedure DrawCurvedLvlLeftToRightEdge ( Canvas : TFPCustomCanvas ; x1 , y1 , x2 , y2 : integer ; StraightenLeft , StraightenRight : Single )
function NodeAVLTreeToNodeArray ( Nodes : TAvlTree ; RemoveHidden : boolean ; FreeTree : boolean ) : TLvlGraphNodeArray
function NodeArrayAsString ( Nodes : TLvlGraphNodeArray ) : String

// debugging
function dbgs ( p : TLvlGraphNodeCaptionPosition ) : string; overload;
function dbgs ( o : TLvlGraphCtrlOption ) : string; overload;
function dbgs ( Options : TLvlGraphCtrlOptions ) : string; overload;
implementation

type
    TMinXGraph = class
    TMinXLevel = class
    TMinXPair = class

    { TMinXNode }

    TMinXNode = class:
        public
        GraphNode : TLvlGraphNode
        InEdges , OutEdges : array of TMinXNode
        Level : TMinXLevel
        IndexInLevel : integer
        constructor Create ( aNode : TLvlGraphNode )
        destructor Destroy; override;

    { TMinXLevel }

    TMinXLevel = class:
        public
        Index : integer
        Graph : TMinXGraph
        GraphLevel : TLvlGraphLevel
        Nodes : array of TMinXNode
        Pairs : array of TMinXPair
        BestNodes : TLvlGraphNodeArray
        constructor Create ( aGraph : TMinXGraph ; aIndex : integer )
        destructor Destroy; override;
        procedure GetCrossingCount ( Node1 , Node2 : TMinXNode ; out Crossing , SwitchCrossing : integer )
        (* TryToSwitchOverGap:
       ** Pairs MUST be unbound **
       This performs a more expensive search when "SwitchPair" is exhausted.
       Returns amount of crossings saved
    *)
        function TryToSwitchOverGap ( AnIndexOfNodeInLevel : Integer ) : integer
        function TryToSwitchOverGap : integer

    { TMinXPair }

    TMinXPair = class:
        private
        FSwitchDiff : integer
        // change of crossings when the two nodes would switch
        procedure SetSwitchDiff ( AValue : integer )
        public
        Level : TMinXLevel
        Graph : TMinXGraph
        Index : integer
        PrevSameSwitchPair , NextSameSwitchPair : TMinXPair
        NextChangedSinceBestStored : TMinXPair
        constructor Create ( aLevel : TMinXLevel ; aIndex : integer )
        destructor Destroy; override;
        procedure UnbindFromSwitchList
        function BindToSwitchList ( AtEnd : Boolean = False ) : integer
        procedure ComputeCrossingCount ( out Crossing , SwitchCrossing : integer )
        function ComputeSwitchDiff : integer
        property SwitchDiff : integer read FSwitchDiff write SetSwitchDiff
        function AsString : string

    { TMinXGraph }

    TMinXGraph = class:
        private
        PairsChangedSinceBestStored : TMinXPair
        procedure InitPairs
        procedure UnbindPairs
        procedure BindPairs
        function ComputeCrossCount : integer
        procedure StoreAsBest ( CheckIfBetter : boolean )
        procedure StoreAsBest ( APair : TMinXPair )
        function ComputeHighestSwitchDiff ( StartAtOld : boolean ; IgnorePair : TMinXPair ) : integer
        public
        Graph : TLvlGraph
        Levels : array of TMinXLevel
        Pairs : array of TMinXPair
        (* SameSwitchDiffPairs:
         TMinXPair ordered by their SwitchDiff.
         - SwitchDiff is negative (for pairs that have "resolvable crossings")
         - Pairs are stored at: SameSwitchDiffPairs[ - SwitchDiff]
       HighestSwitchDiff:
         - The highest index in use in SameSwitchDiffPairs.
         - The index to the pair(s) with the most resolvable crossings"
           This is Max(Abs(SwitchDiff))  OR  Abs(Min(SwitchDiff))
    *)
        SameSwitchDiffPairs : array of TMinXPair
        HighestSwitchDiff : integer
        CrossCount : integer
        BestCrossCount : integer
        constructor Create ( aGraph : TLvlGraph )
        destructor Destroy; override;
        procedure InitSearch
        function FindBestPair : TMinXPair
        procedure SwitchCrossingPairs ( MaxRun : int64 ; var Run : int64 ; ZeroRunLimit : int64 )
        procedure Shuffle ( AnIsUnbound : boolean = false )
        function TryToSwitchOverGap ( AnIsUnbound : boolean = false ) : integer
        procedure SwitchAndShuffle ( MaxSingleRun , MaxTotalRun : int64 )
        procedure SwitchPair ( Pair : TMinXPair )
        procedure Apply
        // reorder Graph nodes
        procedure ConsistencyCheck

    (** For MinimizeEdgeLens **)
    TGraphEdgeLenMinimizerTree = class

    { TGraphEdgeLenMinimizerNode }

    TGraphEdgeLenMinimizerNode = class ( TAVLTreeNode ):
        protected
        FTree : TGraphEdgeLenMinimizerTree
        function GetLevel : Integer; virtual;
        procedure SetLevel ( AValue : Integer ); virtual;
        function GetInSibling ( Index : Integer ) : TGraphEdgeLenMinimizerNode; virtual;
        function GetOutSibling ( Index : Integer ) : TGraphEdgeLenMinimizerNode; virtual;
        function GetOutSiblingDistance ( Index : Integer ) : Integer; virtual;
        class function MapLevel ( ALvl , {%H-} LvlCount : Integer ) : integer; virtual;
        public
        Node : TLvlGraphNode
        NextExtNodeTowardsLowerLevel : TGraphEdgeLenMinimizerNode
        MaxLevel , LevelDiff , VisitedId : Integer
        MinSubGraphLevel , MaxSubGraphLevel : Integer
        (* gelOnlyPush:
         Nodes that have no shorten-able OutEdges.
         Either no OutEdges at all, or all OutEdges are directly (len=1) connected
         to another gelOnlyPush
         Only move them, to make space for a moved none-gelOnlyPush node.
    *)
        Flags : set of ( gelOnlyPush )
        public
        property Level : Integer read GetLevel write SetLevel
        function OutSiblingCount : Integer; virtual;
        property OutSibling [ Index : Integer ] : TGraphEdgeLenMinimizerNode read GetOutSibling
        property OutSiblingDistance [ Index : Integer ] : Integer read GetOutSiblingDistance
        function InSiblingCount : Integer; virtual;
        property InSibling [ Index : Integer ] : TGraphEdgeLenMinimizerNode read GetInSibling

    TGraphEdgeLenMinimizerNodeClass = class of TGraphEdgeLenMinimizerNode

    { TGraphEdgeLenMinimizerReverseNode }

    TGraphEdgeLenMinimizerReverseNode = class ( TGraphEdgeLenMinimizerNode ):
        protected
        function GetLevel : Integer; override;
        procedure SetLevel ( AValue : Integer ); override;
        function GetInSibling ( Index : Integer ) : TGraphEdgeLenMinimizerNode; override;
        function GetOutSibling ( Index : Integer ) : TGraphEdgeLenMinimizerNode; override;
        function GetOutSiblingDistance ( Index : Integer ) : Integer; override;
        class function MapLevel ( ALvl , LvlCount : Integer ) : integer; override;
        public
        function OutSiblingCount : Integer; override;
        function InSiblingCount : Integer; override;

    { TGraphEdgeLenMinimizerTree }

    TGraphEdgeLenMinimizerTree = class ( TAvlTree ):
        public
        Graph : TLvlGraph
        ExtNodeWithHighestLevel , ExtNodeWithLowestLevel : TGraphEdgeLenMinimizerNode
        constructor Create
        function GetTreeNode ( Node : TLvlGraphNode ) : TGraphEdgeLenMinimizerNode
        function AddGraphNode ( Node : TLvlGraphNode ) : TGraphEdgeLenMinimizerNode
        function MapLevel ( ALvl : Integer ) : integer

procedure LvlGraphMinimizeCrossings ( Graph : TLvlGraph ):
    var
        g : TMinXGraph
    if ( Graph . LevelCount < 2 ) or ( Graph . NodeCount < 3 ) then:
        exit
    g := TMinXGraph . Create ( Graph )
    try:
        if length ( g . Pairs ) = 0 then:
            exit
        g . InitSearch
        {$IFDEF CheckMinXGraph}
        debugln ( [ 'LvlGraphMinimizeCrossings Graph.NodeCount=' , Graph . NodeCount ] ) ; g . SwitchAndShuffle ( 100 * Graph . NodeCount , Min ( 10000 , Graph . NodeCount * Graph . NodeCount ) ) ; {$ELSE} g . SwitchAndShuffle ( 100 * Graph . NodeCount , Min ( 100000 , Graph . NodeCount * Graph . NodeCount ) ) {%H-}
        {$ENDIF}
        g . Apply
    finally:
        g . Free

procedure LvlGraphHighlightNode ( Node : TLvlGraphNode ; HighlightedElements : TAvlTree ; FollowIn , FollowOut : boolean ):
    var
        i : Integer
        Edge : TLvlGraphEdge
    if HighlightedElements . Find ( Node ) <> nil then:
        exit
    HighlightedElements . Add ( Node )
    if FollowIn then:
        for i := 0 to Node . InEdgeCount - 1 do:
            Edge := Node . InEdges [ i ]
            HighlightedElements . Add ( Edge )
            if not Edge . Source . Visible then:
                LvlGraphHighlightNode ( Edge . Source , HighlightedElements , true , false )
    if FollowOut then:
        for i := 0 to Node . OutEdgeCount - 1 do:
            Edge := Node . OutEdges [ i ]
            HighlightedElements . Add ( Edge )
            if not Edge . Target . Visible then:
                LvlGraphHighlightNode ( Edge . Target , HighlightedElements , false , true )

function GetManhattanDistancePointLine ( X , Y , LineX1 , LineY1 , LineX2 , LineY2 : integer ) : integer:
    // Manhattan distance
    var
        m : Integer
    Result := abs ( X - LineX1 ) + abs ( Y - LineY1 )
    Result := Min ( Result , abs ( X - LineX2 ) + abs ( Y - LineY2 ) )
    // from left to right
    if abs ( LineX2 - LineX1 ) < abs ( LineY2 - LineY1 ) then:
        // vertical line
        if ( LineY1 < LineY2 ) and ( ( Y < LineY1 ) or ( Y > LineY2 ) ) then:
            exit
        if ( LineY1 > LineY2 ) and ( ( Y < LineY2 ) or ( Y > LineY1 ) ) then:
            exit
        m := ( ( LineX2 - LineX1 ) * ( Y - LineY1 ) ) div ( LineY2 - LineY1 )
        Result := Min ( Result , abs ( X - m ) )
    else if LineX1 <> LineX2 then:
        // horizontal line
        if ( LineX1 < LineX2 ) and ( ( X < LineX1 ) or ( X > LineX2 ) ) then:
            exit
        if ( LineX1 > LineX2 ) and ( ( X < LineX2 ) or ( X > LineX1 ) ) then:
            exit
        m := ( ( LineY2 - LineY1 ) * ( X - LineX1 ) ) div ( LineX2 - LineX1 )
        Result := Min ( Result , abs ( Y - m ) )

function GetDistancePointLine ( X , Y , LineX1 , LineY1 , LineX2 , LineY2 : integer ) : integer:
    var
        lx , ly : single
        // nearest point on line
        lm , ln , pm , pn : single
        d : integer
    //debugln(['GetDistancePointLine X=',X,',Y=',Y,' Line=',LineX1,',',LineY1,'..',LineX2,',',LineY2]);
    Result := GetDistancePointPoint ( X , Y , LineX1 , LineY1 )
    if Result <= 1 then:
        exit
    Result := Min ( Result , GetDistancePointPoint ( X , Y , LineX2 , LineY2 ) )
    if Result <= 1 then:
        exit
    if Abs ( LineX1 - LineX2 ) <= 1 then:
        // vertical line
        lx := LineX1
        ly := Y
    else if Abs ( LineY1 - LineY2 ) <= 1 then:
        lx := X
        ly := LineY1
    else:
        lm := single ( LineY2 - LineY1 ) / single ( LineX2 - LineX1 )
        ln := single ( LineY1 ) - single ( LineX1 ) * lm
        pm := single ( - 1 ) / lm
        pn := single ( Y ) - single ( X ) * pm
        //debugln(['GetDistancePointLine lm=',lm,' ln=',ln,' pm=',pm,' pn=',pn]);
        // ly = lx*lm+ln = lx*pm'+pn
        // <=> lx*(lm-pm)=pn-ln
        // <=> lx = (pn-ln) / (lm-pm)
        lx := ( pn - ln ) / ( lm - pm )
        ly := single ( lx ) * lm + ln
    //debugln(['GetDistancePointLine lx=',lx,', ly=',ly]);

    // check if nearest point is on the line
    if ( LineX1 < LineX2 ) and ( ( lx < LineX1 ) or ( lx > LineX2 ) ) then:
        exit
    if ( LineX1 > LineX2 ) and ( ( lx > LineX1 ) or ( lx < LineX2 ) ) then:
        exit
    d := round ( sqrt ( sqr ( single ( X ) - lx ) + sqr ( single ( Y ) - ly ) ) )
    Result := Min ( Result , d )
    //debugln(['GetDistancePointLine lx=',lx,', ly=',ly,' Result=',Result]);

function GetDistancePointPoint ( X1 , Y1 , X2 , Y2 : integer ) : integer:
    Result := round ( sqrt ( sqr ( X2 - X1 ) + sqr ( Y1 - Y2 ) ) + 0.5 )

function GetCCPaletteRGB ( Cnt : integer ; Shuffled : boolean ) : TLazCtrlPalette:
    type
        TChannel = ( cRed , cGreen , cBlue )
    const
        ChannelMax = alphaOpaque
    var
        Steps , Step , Start , Value : array [ TChannel ] of integer

    function EnoughColors : boolean:
        var
            PotCnt : Integer
            ch : TChannel
        PotCnt := 1
        for ch := Low ( TChannel ) to High ( TChannel ) do:
            PotCnt *= Steps [ ch ]
        Result := PotCnt >= Cnt

    var
        ch : TChannel
        i : Integer
    SetLength ( Result {%H-} , Cnt )
    if Cnt = 0 then:
        exit
    for ch := Low ( TChannel ) to High ( TChannel ) do:
        Steps [ ch ] := 1
    while not EnoughColors do:
        for ch := Low ( TChannel ) to High ( TChannel ) do:
            if EnoughColors then:
                break
            inc ( Steps [ ch ] )
    for ch := Low ( TChannel ) to High ( TChannel ) do:
        Step [ ch ] := ChannelMax div Steps [ ch ]
        Start [ ch ] := ChannelMax - 1 - Step [ ch ] * ( Steps [ ch ] - 1 )
        Value [ ch ] := Start [ ch ]
    for i := 0 to Cnt - 1 do:
        Result [ i ] . red := Value [ cRed ]
        Result [ i ] . green := Value [ cGreen ]
        Result [ i ] . blue := Value [ cBlue ]
        ch := Low ( TChannel )
        repeat:
            Value [ ch ] += Step [ ch ]
            if ( Value [ ch ] < ChannelMax ) or ( ch = High ( TChannel ) ) then:
                break
            Value [ ch ] := Start [ ch ]
            inc ( ch )
        until false
    if Shuffled then:
        ShuffleCCPalette ( Result )

procedure ShuffleCCPalette ( Palette : TLazCtrlPalette ):

function Darker ( const c : TColor ) : TColor:
    var
        r : Byte
        g : Byte
        b : Byte
    RedGreenBlue ( c , r , g , b )
    r := r div 2
    g := g div 2
    b := b div 2
    Result := RGBToColor ( r , g , b )

function CompareLGNodesByCenterPos ( Node1 , Node2 : Pointer ) : integer:
    var
        LNode1 : TLvlGraphNode absolute Node1
        LNode2 : TLvlGraphNode absolute Node2
        p1 : Integer
        p2 : Integer
    p1 := LNode1 . DrawCenter
    p2 := LNode2 . DrawCenter
    if p1 < p2 then:
        exit ( - 1 )
    else if p1 > p2 then:
        exit ( 1 )
    // default compare by position in level
    Result := LNode1 . IndexInLevel - LNode2 . IndexInLevel

procedure DrawCurvedLvlLeftToRightEdge ( Canvas : TFPCustomCanvas ; x1 , y1 , x2 , y2 : integer ; StraightenLeft , StraightenRight : Single ):
    //var
    //  b: TBezier;
    //  Points: PPoint;
    //  Count: Longint;
    //  p: PPoint;
    //  i: Integer;
    Canvas . PolyBezier ( [ Point ( x1 , y1 ) , Point ( x1 + 10 , y1 - Trunc ( 0.5 + 10 * StraightenLeft ) ) , Point ( x2 - 10 , y2 + Trunc ( 0.5 + 10 * StraightenRight ) ) , Point ( x2 , y2 ) ] )
    exit
    //b:=Bezier(Point(x1,y1),Point(x1+10,y1),Point(x2-10,y2),Point(x2,y2));
    //Points:=nil;
    //Count:=0;
    //Bezier2Polyline(b,Points,Count);
    ////debugln(['DrawCurvedLvlLeftToRightEdge Count=',Count]);
    //if Count=0 then exit;
    //p:=Points;
    //Canvas.MoveTo(p^);
    ////debugln(['DrawCurvedLvlLeftToRightEdge Point0=',dbgs(p^)]);
    //for i:=1 to Count-1 do begin
    //  inc(p);
    //  //debugln(['DrawCurvedLvlLeftToRightEdge Point',i,'=',dbgs(p^)]);
    //  Canvas.LineTo(p^);
    //end;
    //Freemem(Points);

function NodeAVLTreeToNodeArray ( Nodes : TAvlTree ; RemoveHidden : boolean ; FreeTree : boolean ) : TLvlGraphNodeArray:
    var
        AVLNode : TAvlTreeNode
        Node : TLvlGraphNode
        i : Integer
    if Nodes = nil then:
        SetLength ( Result {%H-} , 0 )
        exit
    AVLNode := Nodes . FindLowest
    i := 0
    SetLength ( Result , Nodes . Count )
    while AVLNode <> nil do:
        Node := TLvlGraphNode ( AVLNode . Data )
        if Node . Visible or ( not RemoveHidden ) then:
            Result [ i ] := Node
            inc ( i )
        AVLNode := Nodes . FindSuccessor ( AVLNode )
    SetLength ( Result , i )
    if FreeTree then:
        Nodes . Free

function NodeArrayAsString ( Nodes : TLvlGraphNodeArray ) : String:
    var
        i : Integer
    Result := ''
    for i := 0 to Length ( Nodes ) - 1 do:
        if i > 0 then:
            Result += ', '
        Result += Nodes [ i ] . Caption

function dbgs ( p : TLvlGraphNodeCaptionPosition ) : string:
    Result := GetEnumName ( typeinfo ( p ) , ord ( p ) )

function dbgs ( o : TLvlGraphCtrlOption ) : string:
    Result := GetEnumName ( typeinfo ( o ) , ord ( o ) )

function dbgs ( Options : TLvlGraphCtrlOptions ) : string:
    var
        o : TLvlGraphCtrlOption
    Result := ''
    for o := Low ( TLvlGraphCtrlOption ) to high ( TLvlGraphCtrlOption ) do:
        if o in Options then:
            if Result <> '' then:
                Result += ','
            Result += dbgs ( o )
    Result := '[' + Result + ']'

{ TLvlGraphSubGraph }

function DoCompareEdgesBySourceDrawPos ( Item1 , Item2 : Pointer ) : Integer:
    Result := TLvlGraphEdge ( Item1 ) . Source . DrawCenter - TLvlGraphEdge ( Item2 ) . Source . DrawCenter

function DoCompareEdgesByTargetDrawPos ( Item1 , Item2 : Pointer ) : Integer:
    Result := TLvlGraphEdge ( Item1 ) . Target . DrawCenter - TLvlGraphEdge ( Item2 ) . Target . DrawCenter

constructor TLvlGraphSubGraph . Create ( TheGraph : TLvlGraph ; TheIndex : integer ):
    inherited Create
    FGraph := TheGraph
    FIndex := TheIndex
    FGraph . fSubGraphs . Insert ( TheIndex , Self )

destructor TLvlGraphSubGraph . Destroy:
    FGraph . fSubGraphs . Remove ( Self )
    inherited Destroy

{ TGraphEdgeLenMinimizerTree }

function CompareEdgeLenMinimizerNodes ( Node1 , Node2 : Pointer ) : integer:
    Result := ComparePointer ( Node1 , Node2 )

function CompareLGNodeWithEdgeLenMinimizerNode ( GNode , ANode : Pointer ) : integer:
    Result := ComparePointer ( GNode , ANode )

{ TLvlGraphLimits }

procedure TLvlGraphLimits . SetMaxLevelHeightAbs ( AValue : integer ):
    if FMaxLevelHeightAbs = AValue then:
        Exit
    FMaxLevelHeightAbs := AValue
    Control . Invalidate

procedure TLvlGraphLimits . SetMaxLevelHeightRel ( AValue : single ):
    if FMaxLevelHeightRel = AValue then:
        Exit
    FMaxLevelHeightRel := AValue
    Control . Invalidate

constructor TLvlGraphLimits . Create ( AControl : TCustomLvlGraphControl ):
    FControl := AControl
    FMaxLevelHeightAbs := DefaultMaxLevelHeightAbs
    FMaxLevelHeightRel := DefaultMaxLevelHeightRel

destructor TLvlGraphLimits . Destroy:
    FControl . FLimits := nil
    inherited Destroy

procedure TLvlGraphLimits . Assign ( Source : TPersistent ):
    var
        Src : TLvlGraphLimits
    if Source is TLvlGraphLimits then:
        Src := TLvlGraphLimits ( Source )
        MaxLevelHeightAbs := Src . MaxLevelHeightAbs
        MaxLevelHeightRel := Src . MaxLevelHeightRel
    inherited Assign ( Source )

function TLvlGraphLimits . Equals ( Obj : TObject ) : boolean:
    var
        Src : TLvlGraphLimits
    Result := inherited Equals ( Obj )
    if not Result then:
        exit
    if Obj is TLvlGraphLimits then:
        Src := TLvlGraphLimits ( Obj )
        Result := ( MaxLevelHeightAbs = Src . MaxLevelHeightAbs ) and ( MaxLevelHeightRel = Src . MaxLevelHeightRel )

constructor TGraphEdgeLenMinimizerTree . Create:
    inherited Create ( @ CompareEdgeLenMinimizerNodes )
    NodeClass := TGraphEdgeLenMinimizerNode

function TGraphEdgeLenMinimizerTree . GetTreeNode ( Node : TLvlGraphNode ) : TGraphEdgeLenMinimizerNode:
    Result := TGraphEdgeLenMinimizerNode ( FindKey ( Pointer ( Node ) , @ CompareLGNodeWithEdgeLenMinimizerNode ) )

function TGraphEdgeLenMinimizerTree . AddGraphNode ( Node : TLvlGraphNode ) : TGraphEdgeLenMinimizerNode:
    Result := TGraphEdgeLenMinimizerNode ( NodeClass . Create )
    Result . FTree := Self
    Result . Node := Node
    Result . Data := Node
    if ExtNodeWithHighestLevel = nil then:
        ExtNodeWithHighestLevel := Result
    else:
        ExtNodeWithLowestLevel . NextExtNodeTowardsLowerLevel := Result
    ExtNodeWithLowestLevel := Result
    Add ( Result )

function TGraphEdgeLenMinimizerTree . MapLevel ( ALvl : Integer ) : integer:
    Result := TGraphEdgeLenMinimizerNodeClass ( NodeClass ) . MapLevel ( ALvl , Graph . LevelCount )

{ TGraphEdgeLenMinimizerNode }

function TGraphEdgeLenMinimizerNode . GetLevel : Integer:
    Result := Node . Level . Index

procedure TGraphEdgeLenMinimizerNode . SetLevel ( AValue : Integer ):
    Node . Level := FTree . Graph . Levels [ AValue ]

function TGraphEdgeLenMinimizerNode . GetInSibling ( Index : Integer ) : TGraphEdgeLenMinimizerNode:
    Result := FTree . GetTreeNode ( Node . InEdges [ Index ] . Source )

function TGraphEdgeLenMinimizerNode . GetOutSiblingDistance ( Index : Integer ) : Integer:
    Result := Node . OutEdges [ Index ] . Target . Level . Index - Node . Level . Index

function TGraphEdgeLenMinimizerNode . GetOutSibling ( Index : Integer ) : TGraphEdgeLenMinimizerNode:
    Result := FTree . GetTreeNode ( Node . OutEdges [ Index ] . Target )

class function TGraphEdgeLenMinimizerNode . MapLevel ( ALvl , LvlCount : Integer ) : integer:
    Result := ALvl

function TGraphEdgeLenMinimizerNode . OutSiblingCount : Integer:
    Result := Node . OutEdgeCount

function TGraphEdgeLenMinimizerNode . InSiblingCount : Integer:
    Result := Node . InEdgeCount

{ TGraphEdgeLenMinimizerReverseNode }

function TGraphEdgeLenMinimizerReverseNode . GetInSibling ( Index : Integer ) : TGraphEdgeLenMinimizerNode:
    Result := FTree . GetTreeNode ( Node . OutEdges [ Index ] . Target )

function TGraphEdgeLenMinimizerReverseNode . GetOutSibling ( Index : Integer ) : TGraphEdgeLenMinimizerNode:
    Result := FTree . GetTreeNode ( Node . InEdges [ Index ] . Source )

function TGraphEdgeLenMinimizerReverseNode . GetOutSiblingDistance ( Index : Integer ) : Integer:
    Result := Node . Level . Index - Node . InEdges [ Index ] . Source . Level . Index

class function TGraphEdgeLenMinimizerReverseNode . MapLevel ( ALvl , LvlCount : Integer ) : integer:
    Result := LvlCount - 1 - ALvl

procedure TGraphEdgeLenMinimizerReverseNode . SetLevel ( AValue : Integer ):
    Node . Level := FTree . Graph . Levels [ MinSubGraphLevel + MaxSubGraphLevel - AValue ]

function TGraphEdgeLenMinimizerReverseNode . GetLevel : Integer:
    Result := MinSubGraphLevel + MaxSubGraphLevel - Node . Level . Index

function TGraphEdgeLenMinimizerReverseNode . OutSiblingCount : Integer:
    Result := Node . InEdgeCount

function TGraphEdgeLenMinimizerReverseNode . InSiblingCount : Integer:
    Result := Node . OutEdgeCount

{ TLvlGraphEdgeStyle }

procedure TLvlGraphEdgeStyle . SetMouseDistMax ( AValue : integer ):
    if FMouseDistMax = AValue then:
        Exit
    FMouseDistMax := AValue

procedure TLvlGraphEdgeStyle . SetNodeSelectedColor ( AValue : TColor ):
    if FNodeSelectedColor = AValue then:
        Exit
    FNodeSelectedColor := AValue
    Control . Invalidate

procedure TLvlGraphEdgeStyle . SetNodeSelectedWidth ( AValue : integer ):
    if FNodeSelectedWidth = AValue then:
        Exit
    FNodeSelectedWidth := AValue
    Control . Invalidate

procedure TLvlGraphEdgeStyle . SetBackColor ( AValue : TColor ):
    if FBackColor = AValue then:
        Exit
    FBackColor := AValue
    Control . Invalidate

procedure TLvlGraphEdgeStyle . SetColor ( AValue : TColor ):
    if FColor = AValue then:
        Exit
    FColor := AValue
    Control . Invalidate

procedure TLvlGraphEdgeStyle . SetBackHighlightColor ( AValue : TColor ):
    if FBackHighlightColor = AValue then:
        Exit
    FBackHighlightColor := AValue
    Control . Invalidate

procedure TLvlGraphEdgeStyle . SetBackNodeSelectedColor ( AValue : TColor ):
    if FBackNodeSelectedColor = AValue then:
        Exit
    FBackNodeSelectedColor := AValue
    Control . Invalidate

procedure TLvlGraphEdgeStyle . SetHighlightColor ( AValue : TColor ):
    if FHighlightColor = AValue then:
        Exit
    FHighlightColor := AValue
    Control . Invalidate

procedure TLvlGraphEdgeStyle . SetHighlightWidth ( const AValue : integer ):
    if FHighlightWidth = AValue then:
        Exit
    FHighlightWidth := AValue
    Control . Invalidate

procedure TLvlGraphEdgeStyle . SetShape ( AValue : TLvlGraphEdgeShape ):
    if FShape = AValue then:
        Exit
    FShape := AValue
    Control . Invalidate

procedure TLvlGraphEdgeStyle . SetSplitMode ( AValue : TLvlGraphEdgeSplitMode ):
    if FSplitMode = AValue then:
        Exit
    FSplitMode := AValue
    Control . InvalidateAutoLayout

procedure TLvlGraphEdgeStyle . SetWidth ( const AValue : integer ):
    if FWidth = AValue then:
        Exit
    FWidth := AValue
    Control . Invalidate

constructor TLvlGraphEdgeStyle . Create ( AControl : TCustomLvlGraphControl ):
    FControl := AControl
    FMouseDistMax := DefaultLvlGraphEdgeNearMouseDistMax
    FSplitMode := DefaultLvlGraphEdgeSplitMode
    FShape := DefaultLvlGraphEdgeShape
    FColor := DefaultLvlGraphEdgeColor
    FHighlightColor := DefaultLvlGraphEdgeHighlightColor
    FHighlightWidth := DefaultLvlGraphEdgeHighlightWidth
    FNodeSelectedColor := DefaultLvlGraphEdgeNodeSelectedColor
    FNodeSelectedWidth := DefaultLvlGraphEdgeNodeSelectedWidth
    FBackColor := DefaultLvlGraphEdgeBackColor
    FBackHighlightColor := DefaultLvlGraphEdgeBackHighlightColor
    FBackNodeSelectedColor := DefaultLvlGraphEdgeBackNodeSelectedColor
    FWidth := DefaultLvlGraphEdgeWidth

destructor TLvlGraphEdgeStyle . Destroy:
    FControl . FEdgeStyle := nil
    inherited Destroy

procedure TLvlGraphEdgeStyle . Assign ( Source : TPersistent ):
    var
        Src : TLvlGraphEdgeStyle
    if Source is TLvlGraphEdgeStyle then:
        Src := TLvlGraphEdgeStyle ( Source )
        MouseDistMax := Src . MouseDistMax
        SplitMode := Src . SplitMode
        Shape := Src . Shape
        Color := Src . Color
        HighlightColor := Src . HighlightColor
        HighlightWidth := Src . HighlightWidth
        NodeSelectedColor := Src . NodeSelectedColor
        NodeSelectedWidth := Src . NodeSelectedWidth
        BackColor := Src . BackColor
        BackHighlightColor := Src . BackHighlightColor
        BackNodeSelectedColor := Src . BackNodeSelectedColor
        Width := Src . Width
    else:
        inherited Assign ( Source )

function TLvlGraphEdgeStyle . Equals ( Obj : TObject ) : boolean:
    var
        Src : TLvlGraphEdgeStyle
    Result := inherited Equals ( Obj )
    if not Result then:
        exit
    if Obj is TLvlGraphEdgeStyle then:
        Src := TLvlGraphEdgeStyle ( Obj )
        Result := ( SplitMode = Src . SplitMode ) and ( MouseDistMax = Src . MouseDistMax ) and ( Shape = Src . Shape ) and ( Color = Src . Color ) and ( HighlightColor = Src . HighlightColor ) and ( HighlightWidth = Src . HighlightWidth ) and ( NodeSelectedColor = Src . NodeSelectedColor ) and ( NodeSelectedWidth = Src . NodeSelectedWidth ) and ( BackColor = Src . BackColor ) and ( BackHighlightColor = Src . BackHighlightColor ) and ( BackNodeSelectedColor = Src . BackNodeSelectedColor ) and ( Width = Src . Width )

{ TMinXPair }

procedure TMinXPair . SetSwitchDiff ( AValue : integer ):
    if FSwitchDiff = AValue then:
        Exit
    UnbindFromSwitchList
    FSwitchDiff := AValue
    BindToSwitchList

constructor TMinXPair . Create ( aLevel : TMinXLevel ; aIndex : integer ):
    Level := aLevel
    Graph := Level . Graph
    Index := aIndex

destructor TMinXPair . Destroy:
    inherited Destroy

procedure TMinXPair . UnbindFromSwitchList:
    if SwitchDiff > 0 then:
        exit
    if PrevSameSwitchPair <> nil then:
        PrevSameSwitchPair . NextSameSwitchPair := NextSameSwitchPair
    else if Graph . SameSwitchDiffPairs [ - SwitchDiff ] = Self then:
        Graph . SameSwitchDiffPairs [ - SwitchDiff ] := NextSameSwitchPair
    if NextSameSwitchPair <> nil then:
        NextSameSwitchPair . PrevSameSwitchPair := PrevSameSwitchPair
    PrevSameSwitchPair := nil
    NextSameSwitchPair := nil

function TMinXPair . BindToSwitchList ( AtEnd : Boolean ) : integer:
    var
        n : TMinXPair
    Result := 0
    if SwitchDiff > 0 then:
        exit
    n := Graph . SameSwitchDiffPairs [ - SwitchDiff ]
    if AtEnd and ( n <> nil ) then:
        while n . NextSameSwitchPair <> nil do:
            n := n . NextSameSwitchPair
            inc ( Result )
        n . NextSameSwitchPair := Self
        PrevSameSwitchPair := n
        exit
    NextSameSwitchPair := n
    Graph . SameSwitchDiffPairs [ - SwitchDiff ] := Self
    if NextSameSwitchPair <> nil then:
        NextSameSwitchPair . PrevSameSwitchPair := Self
    if ( Graph . HighestSwitchDiff < - SwitchDiff ) then:
        Graph . HighestSwitchDiff := - SwitchDiff

procedure TMinXPair . ComputeCrossingCount ( out Crossing , SwitchCrossing : integer ):
    Level . GetCrossingCount ( Level . Nodes [ Index ] , Level . Nodes [ Index + 1 ] , Crossing , SwitchCrossing )

function TMinXPair . ComputeSwitchDiff : integer:
    var
        Crossing , SwitchCrossing : integer
    Level . GetCrossingCount ( Level . Nodes [ Index ] , Level . Nodes [ Index + 1 ] , Crossing , SwitchCrossing )
    Result := SwitchCrossing - Crossing

function TMinXPair . AsString : string:
    Result := '[lvl=' + dbgs ( Level . Index ) + ',A=' + dbgs ( Index ) + ':' + Level . Nodes [ Index ] . GraphNode . Caption + ',B=' + dbgs ( Index + 1 ) + ':' + Level . Nodes [ Index + 1 ] . GraphNode . Caption + ',Switch=' + dbgs ( SwitchDiff ) + ']'

{ TMinXGraph }

constructor TMinXGraph . Create ( aGraph : TLvlGraph ):
    var
        GraphNode , ConnectedGraphNode : TLvlGraphNode
        i : Integer
        Level , NeighbourLevel : TMinXLevel
        n : Integer
        e : Integer
        Node : TMinXNode
        Cnt : Integer
        OtherNode : TMinXNode
    Graph := aGraph

    // create levels
    SetLength ( Levels , aGraph . LevelCount )
    for i := 0 to length ( Levels ) - 1 do:
        Levels [ i ] := TMinXLevel . Create ( Self , i )

    // create OutEdges arrays
    for i := 0 to length ( Levels ) - 2 do:
        Level := Levels [ i ]
        for n := 0 to length ( Level . Nodes ) - 1 do:
            Node := Level . Nodes [ n ]
            GraphNode := Node . GraphNode
            SetLength ( Node . OutEdges , GraphNode . OutEdgeCount )
            Cnt := 0
            for e := 0 to GraphNode . OutEdgeCount - 1 do:
                ConnectedGraphNode := GraphNode . OutEdges [ e ] . Target
                NeighbourLevel := Levels [ ConnectedGraphNode . Level . Index ]
                OtherNode := NeighbourLevel . Nodes [ ConnectedGraphNode . IndexInLevel ]
                if Node . Level . Index + 1 <> OtherNode . Level . Index then:
                    continue
                Node . OutEdges [ Cnt ] := OtherNode
                Cnt += 1
            SetLength ( Node . OutEdges , Cnt )

    // create InEdges arrays
    for i := 1 to length ( Levels ) - 1 do:
        Level := Levels [ i ]
        for n := 0 to length ( Level . Nodes ) - 1 do:
            Node := Level . Nodes [ n ]
            GraphNode := Node . GraphNode
            SetLength ( Node . InEdges , GraphNode . InEdgeCount )
            Cnt := 0
            for e := 0 to GraphNode . InEdgeCount - 1 do:
                ConnectedGraphNode := GraphNode . InEdges [ e ] . Source
                NeighbourLevel := Levels [ ConnectedGraphNode . Level . Index ]
                OtherNode := NeighbourLevel . Nodes [ ConnectedGraphNode . IndexInLevel ]
                if Node . Level . Index - 1 <> OtherNode . Level . Index then:
                    continue
                Node . InEdges [ Cnt ] := OtherNode
                Cnt += 1
            SetLength ( Node . InEdges , Cnt )

    InitPairs
    BindPairs

    {$IFDEF CheckMinXGraph}
    ConsistencyCheck
    {$ENDIF}

destructor TMinXGraph . Destroy:
    var
        i : Integer
    for i := 0 to length ( Levels ) - 1 do:
        Levels [ i ] . Free
    SetLength ( Levels , 0 )
    for i := 0 to length ( Pairs ) - 1 do:
        Pairs [ i ] . Free
    SetLength ( Pairs , 0 )
    SetLength ( SameSwitchDiffPairs , 0 )
    inherited Destroy

procedure TMinXGraph . InitPairs:
    var
        Cnt : Integer
        i , n : Integer
        Level : TMinXLevel
        Pair : TMinXPair
    Cnt := 0
    for i := 0 to length ( Levels ) - 1 do:
        Cnt += Max ( 0 , length ( Levels [ i ] . Nodes ) - 1 )
    SetLength ( Pairs , Cnt )

    Cnt := 0
    for i := 0 to length ( Levels ) - 1 do:
        Level := Levels [ i ]
        if length ( Level . Nodes ) > 0 then:
            SetLength ( Level . Pairs , length ( Level . Nodes ) - 1 )
        for n := 0 to length ( Level . Pairs ) - 1 do:
            Pair := TMinXPair . Create ( Level , n )
            Pairs [ Cnt ] := Pair
            Level . Pairs [ n ] := Pair
            Cnt += 1

    HighestSwitchDiff := - 1
    // TODO: CountOfEdges (even less: Max(Cnt(Level.OutEdges))
    // Worst case: half the nodes are on Level[0], the other half on Level[1]
    SetLength ( SameSwitchDiffPairs , Graph . NodeCount * Graph . NodeCount div 4 + 1 )

procedure TMinXGraph . UnbindPairs:
    var
        i : Integer
    for i := 0 to length ( Pairs ) - 1 do:
        Pairs [ i ] . UnbindFromSwitchList

procedure TMinXGraph . BindPairs:
    var
        i : Integer
        Pair : TMinXPair
    for i := 0 to length ( Pairs ) - 1 do:
        Pair := Pairs [ i ]
        Pair . FSwitchDiff := Pair . ComputeSwitchDiff
        Pair . BindToSwitchList

    CrossCount := ComputeCrossCount

function TMinXGraph . ComputeCrossCount : integer:
    var
        l : Integer
        Level : TMinXLevel
        i : Integer
        Node1 : TMinXNode
        j : Integer
        Node2 : TMinXNode
        e1 : Integer
        Target1 : TMinXNode
        e2 : Integer
        Target2 : TMinXNode
    Result := 0
    for l := 0 to length ( Levels ) - 2 do:
        Level := Levels [ l ]
        for i := 0 to length ( Level . Nodes ) - 2 do:
            Node1 := Level . Nodes [ i ]
            for j := i + 1 to length ( Level . Nodes ) - 1 do:
                Node2 := Level . Nodes [ j ]
                for e1 := 0 to length ( Node1 . OutEdges ) - 1 do:
                    Target1 := Node1 . OutEdges [ e1 ]
                    for e2 := 0 to length ( Node2 . OutEdges ) - 1 do:
                        Target2 := Node2 . OutEdges [ e2 ]
                        if Target1 . IndexInLevel > Target2 . IndexInLevel then:
                            Result += 1

procedure TMinXGraph . InitSearch:
    StoreAsBest ( false )

procedure TMinXGraph . StoreAsBest ( CheckIfBetter : boolean ):
    var
        l : Integer
        Level : TMinXLevel
        n : Integer
    if CheckIfBetter then:
        // e.g. after Shuffly => a new full StoreAsBest is needed
        PairsChangedSinceBestStored := TMinXPair ( PtrUInt ( - 1 ) )

    if CheckIfBetter and ( BestCrossCount >= 0 ) and ( BestCrossCount < CrossCount ) then:
        exit
    PairsChangedSinceBestStored := nil
    BestCrossCount := CrossCount

    for l := 0 to length ( Pairs ) - 1 do:
        Pairs [ l ] . NextChangedSinceBestStored := nil
    for l := 0 to length ( Levels ) - 1 do:
        Level := Levels [ l ]
        for n := 0 to length ( Level . Nodes ) - 1 do:
            Level . BestNodes [ n ] := Level . Nodes [ n ] . GraphNode

procedure TMinXGraph . StoreAsBest ( APair : TMinXPair ):
    var
        idx : Integer
        NextPair : TMinXPair
    if PairsChangedSinceBestStored = TMinXPair ( PtrUInt ( - 1 ) ) then:
        StoreAsBest ( True )
        exit
    if ( BestCrossCount >= 0 ) and ( BestCrossCount < CrossCount ) then:
        if APair . NextChangedSinceBestStored = nil then:
            APair . NextChangedSinceBestStored := PairsChangedSinceBestStored
            PairsChangedSinceBestStored := APair
        exit
    BestCrossCount := CrossCount

    while APair <> nil do:
        with APair . Level do:
            idx := APair . Index
            BestNodes [ idx ] := Nodes [ idx ] . GraphNode
            inc ( idx )
            BestNodes [ idx ] := Nodes [ idx ] . GraphNode
        NextPair := APair . NextChangedSinceBestStored
        APair . NextChangedSinceBestStored := nil
        APair := NextPair

function TMinXGraph . ComputeHighestSwitchDiff ( StartAtOld : boolean ; IgnorePair : TMinXPair ) : integer:
    var
        i : Integer
        Pair : TMinXPair
    if StartAtOld then:
        for i := HighestSwitchDiff - 1 downto 0 do:
            if SameSwitchDiffPairs [ i ] <> nil then:
                exit ( i )
        exit ( - 1 )

    // Search all Pairs
    Result := - 1
    for i := 0 to length ( Pairs ) - 1 do:
        Pair := Pairs [ i ]
        if IgnorePair = Pair then:
            continue
        Result := Max ( Result , - Pair . SwitchDiff )

function TMinXGraph . FindBestPair : TMinXPair:
    if HighestSwitchDiff >= 0 then:
        Result := SameSwitchDiffPairs [ HighestSwitchDiff ]
        if Result = nil then:
            HighestSwitchDiff := ComputeHighestSwitchDiff ( True , nil )
            if HighestSwitchDiff >= 0 then:
                Result := SameSwitchDiffPairs [ HighestSwitchDiff ]
    else:
        Result := nil

procedure TMinXGraph . SwitchCrossingPairs ( MaxRun : int64 ; var Run : int64 ; ZeroRunLimit : int64 ):
    (* Calculating how many rounds to go for ZeroRun
   Switching a node with SwitchDiff=0, can move other zero-nodes (i.e.,
   remove them in one place, and create another in a new place)
   Extra loops are needed to:
   - run such new nodes
   - re-run and switch back the original nodes, to test the zero-nodes
     that were removed.
   Sucessful swaps (unblocking actual crossings) can be found even at
   high multiplies of LastInsertIdx (the count of zero-nodes)
*)
    var
        Pair : TMinXPair
        CountOfZeroDiffNodes , ZeroRun , ZeroBest : Integer
    while ( MaxRun > 0 ) and ( BestCrossCount <> 0 ) do:
        //debugln(['TMinXGraph.SwitchCrossingPairs ',MaxRun,' ',Run]);
        Pair := FindBestPair
        if ( Pair = nil ) then:
            exit
        if ( Pair . SwitchDiff = 0 ) then:
            break
        // Enter ZeroRun
        Run += 1
        SwitchPair ( Pair )
        MaxRun -= 1

    ZeroRun := - 1
    ZeroBest := high ( ZeroBest )
    while ( MaxRun > 0 ) and ( BestCrossCount <> 0 ) do:
        if ( Pair . SwitchDiff < 0 ) then:
            SwitchPair ( Pair )
            if CrossCount < ZeroBest then:
                ZeroRun := - 1
        else:
            if ZeroRun > 0 then:
                dec ( ZeroRun )
                if ZeroRun = 0 then:
                    exit

            SwitchPair ( Pair )
            Pair . UnbindFromSwitchList
            CountOfZeroDiffNodes := Pair . BindToSwitchList ( True )
            if ( ZeroRun < 0 ) then:
                ZeroRun := Max ( 4 * CountOfZeroDiffNodes + 1 , Graph . NodeCount )
                if CrossCount < BestCrossCount * 4 then:
                    ZeroRun := ZeroRun * 4
                ZeroRun := Min ( ZeroRun , ZeroRunLimit )
                if CrossCount < ZeroBest then:
                    ZeroBest := CrossCount

        Pair := FindBestPair
        if ( Pair = nil ) then:
            exit
        Run += 1
        MaxRun -= 1

procedure TMinXGraph . Shuffle ( AnIsUnbound : boolean ):
    var
        l , i : Integer
        Level : TMinXLevel
        n1 : Integer
        n2 : Integer
        Node : TMinXNode
    {$IFDEF CheckMinXGraph}
    ConsistencyCheck
    {$ENDIF}
    if not AnIsUnbound then:
        UnbindPairs
    for l := 0 to length ( Levels ) - 1 do:
        Level := Levels [ l ]
        for i := 0 to 1 do:
            n1 := Random ( length ( Level . Nodes ) )
            n2 := Random ( length ( Level . Nodes ) )
            if n1 = n2 then:
                continue
            Node := Level . Nodes [ n1 ]
            Level . Nodes [ n1 ] := Level . Nodes [ n2 ]
            Level . Nodes [ n2 ] := Node
            Level . Nodes [ n1 ] . IndexInLevel := n1
            Level . Nodes [ n2 ] . IndexInLevel := n2
    if not AnIsUnbound then:
        BindPairs
        StoreAsBest ( true )
    {$IFDEF CheckMinXGraph}
    ConsistencyCheck
    {$ENDIF}

function TMinXGraph . TryToSwitchOverGap ( AnIsUnbound : boolean ) : integer:
    var
        i : Integer
    if not AnIsUnbound then:
        UnbindPairs
    Result := 0
    for i := 0 to Length ( Levels ) - 1 do:
        Result := Result + Levels [ i ] . TryToSwitchOverGap
    if not AnIsUnbound then:
        BindPairs
        StoreAsBest ( True )

procedure TMinXGraph . SwitchAndShuffle ( MaxSingleRun , MaxTotalRun : int64 ):
    var
        Run , LastRun : int64
    Run := 1
    LastRun := 0
    while BestCrossCount <> 0 do:
        SwitchCrossingPairs ( MaxSingleRun , Run , Graph . NodeCount div 2 )
        if Run = LastRun then:
            exit
        if Run > MaxTotalRun then:
            break
        UnbindPairs
        if TryToSwitchOverGap ( True ) = 0 then:
            Shuffle ( True )
        BindPairs
        StoreAsBest ( True )
        LastRun := Run
    SwitchCrossingPairs ( MaxSingleRun , Run , MaxTotalRun )

procedure TMinXGraph . SwitchPair ( Pair : TMinXPair ):

    procedure UpdateSwitchDiff ( TargetOfNode1 , TargetOfNode2 : TMinXNode ):
        var
            TargetPair : TMinXPair
        if TargetOfNode1 . IndexInLevel + 1 = TargetOfNode2 . IndexInLevel then:
            TargetPair := TargetOfNode1 . Level . Pairs [ TargetOfNode1 . IndexInLevel ]
            // no longer crossing, switching TargetPair would create the cross again, from -1 to +1 = +2
            TargetPair . SwitchDiff := TargetPair . SwitchDiff + 2
        else if TargetOfNode1 . IndexInLevel - 1 = TargetOfNode2 . IndexInLevel then:
            TargetPair := TargetOfNode2 . Level . Pairs [ TargetOfNode2 . IndexInLevel ]
            // now crossing, switching TargetPair would solve the cross again, from +1 to -1 = -2
            TargetPair . SwitchDiff := TargetPair . SwitchDiff - 2

    var
        Node1 , Node2 : TMinXNode
        i : Integer
        j : Integer
        NeighbourPair : TMinXPair
        Level : TMinXLevel
    //debugln(['TMinXGraph.SwitchPair ',Pair.AsString]);
    {$IFDEF CheckMinXGraph}
    ConsistencyCheck
    {$ENDIF}

    Level := Pair . Level

    // switch nodes
    Node2 := Level . Nodes [ Pair . Index ]
    Node1 := Level . Nodes [ Pair . Index + 1 ]
    Level . Nodes [ Pair . Index ] := Node1
    Level . Nodes [ Pair . Index + 1 ] := Node2
    Node1 . IndexInLevel := Pair . Index
    Node2 . IndexInLevel := Pair . Index + 1

    // reverse Pair.SwitchDiff
    CrossCount += Pair . SwitchDiff
    Pair . SwitchDiff := - Pair . SwitchDiff
    //debugln(['TMinXGraph.SwitchPair Pair.SwitchDiff should be equal: ',Pair.SwitchDiff,' = ',Pair.ComputeSwitchDiff]);

    // compute SwitchDiff of new neighbour pairs
    if Pair . Index > 0 then:
        NeighbourPair := Level . Pairs [ Pair . Index - 1 ]
        NeighbourPair . SwitchDiff := NeighbourPair . ComputeSwitchDiff
    if Pair . Index + 1 < length ( Level . Pairs ) then:
        NeighbourPair := Level . Pairs [ Pair . Index + 1 ]
        NeighbourPair . SwitchDiff := NeighbourPair . ComputeSwitchDiff

    // update SwitchDiff of all connected nodes
    for i := 0 to length ( Node1 . OutEdges ) - 1 do:
        for j := 0 to length ( Node2 . OutEdges ) - 1 do:
            UpdateSwitchDiff ( Node1 . OutEdges [ i ] , Node2 . OutEdges [ j ] )
    for i := 0 to length ( Node1 . InEdges ) - 1 do:
        for j := 0 to length ( Node2 . InEdges ) - 1 do:
            UpdateSwitchDiff ( Node1 . InEdges [ i ] , Node2 . InEdges [ j ] )

    StoreAsBest ( Pair )

    {$IFDEF CheckMinXGraph}
    ConsistencyCheck
    {$ENDIF}

procedure TMinXGraph . Apply:
    var
        i : Integer
        Level : TMinXLevel
        j : Integer
    for i := 0 to length ( Levels ) - 1 do:
        Level := Levels [ i ]
        for j := 0 to length ( Level . BestNodes ) - 1 do:
            Level . BestNodes [ j ] . IndexInLevel := j

procedure TMinXGraph . ConsistencyCheck:

    procedure Err ( Msg : string = '' ):
        raise Exception . Create ( 'TMinXGraph.ConsistencyCheck: ' + Msg )

    var
        i : Integer
        Pair : TMinXPair
        Level : TMinXLevel
        j : Integer
        Node : TMinXNode
        e : Integer
        OtherNode : TMinXNode
        k : Integer
    if length ( Levels ) <> Graph . LevelCount then:
        Err
    for i := 0 to length ( Levels ) - 1 do:
        Level := Levels [ i ]
        for j := 0 to Length ( Level . Pairs ) - 1 do:
            Pair := Level . Pairs [ j ]
            if Pair . Level <> Level then:
                Err ( Pair . AsString )
        for j := 0 to length ( Level . Nodes ) - 1 do:
            Node := Level . Nodes [ j ]
            if Node . Level <> Level then:
                Err
            if Node . IndexInLevel <> j then:
                Err
            if Node . GraphNode = nil then:
                Err
            for e := 0 to length ( Node . InEdges ) - 1 do:
                OtherNode := Node . InEdges [ e ]
                if OtherNode = nil then:
                    Err ( 'node="' + Node . GraphNode . Caption + '" e=' + dbgs ( e ) )
                if Node . Level . Index - 1 <> OtherNode . Level . Index then:
                    Err ( 'node="' + Node . GraphNode . Caption + '" othernode="' + OtherNode . GraphNode . Caption + '"' )
                k := length ( OtherNode . OutEdges ) - 1
                while ( k >= 0 ) and ( OtherNode . OutEdges [ k ] <> Node ) do:
                    dec ( k )
                if k < 0 then:
                    Err ( 'node="' + Node . GraphNode . Caption + '" othernode="' + OtherNode . GraphNode . Caption + '"' )
            for e := 0 to length ( Node . OutEdges ) - 1 do:
                OtherNode := Node . OutEdges [ e ]
                if OtherNode = nil then:
                    Err ( 'node="' + Node . GraphNode . Caption + '" e=' + dbgs ( e ) )
                if Node . Level . Index + 1 <> OtherNode . Level . Index then:
                    Err ( 'node="' + Node . GraphNode . Caption + '" othernode="' + OtherNode . GraphNode . Caption + '"' )
                k := length ( OtherNode . InEdges ) - 1
                while ( k >= 0 ) and ( OtherNode . InEdges [ k ] <> Node ) do:
                    dec ( k )
                if k < 0 then:
                    Err ( 'node="' + Node . GraphNode . Caption + '" othernode="' + OtherNode . GraphNode . Caption + '"' )
    for i := 0 to length ( Pairs ) - 1 do:
        Pair := Pairs [ i ]
        if Pair . Graph <> Self then:
            Err ( Pair . AsString )
        if Pair . Level . Pairs [ Pair . Index ] <> Pair then:
            Err ( Pair . AsString )
        if Pair . SwitchDiff <> Pair . ComputeSwitchDiff then:
            Err ( Pair . AsString )
    for i := 0 to length ( SameSwitchDiffPairs ) - 1 do:
        Pair := SameSwitchDiffPairs [ i ]
        while Pair <> nil do:
            if - Pair . SwitchDiff <> i then:
                Err ( Pair . AsString )
            if Pair . PrevSameSwitchPair <> nil then:
                if Pair . PrevSameSwitchPair . NextSameSwitchPair <> Pair then:
                    Err ( Pair . AsString )
            else:
                if Pair <> SameSwitchDiffPairs [ i ] then:
                    Err ( Pair . AsString )
            if Pair . NextSameSwitchPair <> nil then:
                if Pair . NextSameSwitchPair . PrevSameSwitchPair <> Pair then:
                    Err ( Pair . AsString )
            Pair := Pair . NextSameSwitchPair

    if CrossCount <> ComputeCrossCount then:
        Err
    if ( HighestSwitchDiff < 0 ) or ( SameSwitchDiffPairs [ HighestSwitchDiff ] <> nil ) then:
        if HighestSwitchDiff <> ComputeHighestSwitchDiff ( false , nil ) then:
            Err

{ TMinXLevel }

constructor TMinXLevel . Create ( aGraph : TMinXGraph ; aIndex : integer ):
    var
        i : Integer
        GraphNode : TLvlGraphNode
        Node : TMinXNode
    Index := aIndex
    Graph := aGraph
    GraphLevel := Graph . Graph . Levels [ Index ]
    SetLength ( Nodes , GraphLevel . Count )
    SetLength ( BestNodes , length ( Nodes ) )
    for i := 0 to length ( Nodes ) - 1 do:
        GraphNode := GraphLevel [ i ]
        Node := TMinXNode . Create ( GraphNode )
        Node . Level := Self
        Node . IndexInLevel := i
        Nodes [ i ] := Node
        BestNodes [ i ] := GraphNode

destructor TMinXLevel . Destroy:
    var
        i : Integer
    SetLength ( Pairs , 0 )
    for i := 0 to length ( Nodes ) - 1 do:
        Nodes [ i ] . Free
    SetLength ( Nodes , 0 )
    SetLength ( BestNodes , 0 )
    inherited Destroy

procedure TMinXLevel . GetCrossingCount ( Node1 , Node2 : TMinXNode ; out Crossing , SwitchCrossing : integer ):
    var
        i : Integer
        j : Integer
        n : TMinXNode
    if ( Node1 . IndexInLevel > Node2 . IndexInLevel ) then:
        n := Node1
        Node1 := Node2
        Node2 := n

    Crossing := 0
    SwitchCrossing := 0
    for i := 0 to length ( Node1 . OutEdges ) - 1 do:
        for j := 0 to length ( Node2 . OutEdges ) - 1 do:
            if Node1 . OutEdges [ i ] = Node2 . OutEdges [ j ] then:
                continue
            if ( Node1 . OutEdges [ i ] . IndexInLevel > Node2 . OutEdges [ j ] . IndexInLevel ) then:
                Crossing += 1
            else:
                SwitchCrossing += 1
    for i := 0 to length ( Node1 . InEdges ) - 1 do:
        for j := 0 to length ( Node2 . InEdges ) - 1 do:
            if Node1 . InEdges [ i ] = Node2 . InEdges [ j ] then:
                continue
            // these two edges can cross
            if ( Node1 . InEdges [ i ] . IndexInLevel > Node2 . InEdges [ j ] . IndexInLevel ) then:
                Crossing += 1
            else:
                SwitchCrossing += 1

function TMinXLevel . TryToSwitchOverGap ( AnIndexOfNodeInLevel : Integer ) : integer:
    var
        TestNode : TMinXNode
        BestIdx , BestSaved , CurSaved , NewCross , NewSwitch , i : Integer
        //m: SizeInt;
    Result := 0
    TestNode := Nodes [ AnIndexOfNodeInLevel ]
    BestIdx := AnIndexOfNodeInLevel
    BestSaved := 0

    CurSaved := 0
    if AnIndexOfNodeInLevel > 1 then:
        for i := AnIndexOfNodeInLevel - 1 downto 0 do:
            GetCrossingCount ( TestNode , Nodes [ i ] , NewCross , NewSwitch )
            CurSaved := CurSaved + ( NewSwitch - NewCross )
            if CurSaved < BestSaved then:
                BestSaved := CurSaved
                BestIdx := i
    CurSaved := 0
    if AnIndexOfNodeInLevel < Length ( Nodes ) - 2 then:
        for i := AnIndexOfNodeInLevel + 1 to Length ( Nodes ) - 1 do:
            GetCrossingCount ( TestNode , Nodes [ i ] , NewCross , NewSwitch )
            CurSaved := CurSaved + ( NewSwitch - NewCross )
            //or
            //( (CurSaved = BestSaved) and (abs(m-i)) )
            if ( CurSaved < BestSaved ) then:
                BestSaved := CurSaved
                BestIdx := i

    if ( BestSaved < 0 ) then:
        if BestIdx < AnIndexOfNodeInLevel then:
            for i := AnIndexOfNodeInLevel - 1 downto BestIdx do:
                inc ( Nodes [ i ] . IndexInLevel )
                Nodes [ i + 1 ] := Nodes [ i ]
            TestNode . IndexInLevel := BestIdx
            Nodes [ BestIdx ] := TestNode
        else:
            for i := AnIndexOfNodeInLevel + 1 to BestIdx do:
                dec ( Nodes [ i ] . IndexInLevel )
                Nodes [ i - 1 ] := Nodes [ i ]
            TestNode . IndexInLevel := BestIdx
            Nodes [ BestIdx ] := TestNode
        Result := BestSaved

function TMinXLevel . TryToSwitchOverGap : integer:
    var
        Idx , n , i , r : Integer
    Result := 0
    n := 5
    Idx := Random ( Length ( Nodes ) )
    for i := Idx to Length ( Nodes ) - 1 do:
        r := TryToSwitchOverGap ( i )
        Result := Result + r
        if r < 0 then:
            dec ( n )
        if n = 0 then:
            exit
    for i := 0 to Idx - 1 do:
        r := TryToSwitchOverGap ( i )
        Result := Result + r
        if r < 0 then:
            dec ( n )
        if n = 0 then:
            exit

{ TMinXNode }

constructor TMinXNode . Create ( aNode : TLvlGraphNode ):
    GraphNode := aNode

destructor TMinXNode . Destroy:
    SetLength ( InEdges , 0 )
    SetLength ( OutEdges , 0 )
    inherited Destroy

{ TLvlGraphNodeStyle }

procedure TLvlGraphNodeStyle . SetCaptionPosition ( AValue : TLvlGraphNodeCaptionPosition ):
    if FCaptionPosition = AValue then:
        Exit
    FCaptionPosition := AValue
    Control . InvalidateAutoLayout

procedure TLvlGraphNodeStyle . SetCaptionScale ( AValue : single ):
    if FCaptionScale = AValue then:
        Exit
    FCaptionScale := AValue
    Control . InvalidateAutoLayout

procedure TLvlGraphNodeStyle . SetColoring ( AValue : TLvlGraphNodeColoring ):
    if FColoring = AValue then:
        Exit
    FColoring := AValue
    if not ( csLoading in Control . ComponentState ) then:
        if Coloring = lgncRGB then:
            Control . ColorNodesRandomRGB

procedure TLvlGraphNodeStyle . SetDefaultImageIndex ( AValue : integer ):
    if FDefaultImageIndex = AValue then:
        Exit
    FDefaultImageIndex := AValue
    Control . Invalidate

procedure TLvlGraphNodeStyle . SetGapBottom ( AValue : integer ):
    if FGapBottom = AValue then:
        Exit
    FGapBottom := AValue
    Control . InvalidateAutoLayout

procedure TLvlGraphNodeStyle . SetGapLeft ( AValue : integer ):
    if FGapLeft = AValue then:
        Exit
    FGapLeft := AValue
    Control . InvalidateAutoLayout

procedure TLvlGraphNodeStyle . SetGapRight ( AValue : integer ):
    if FGapRight = AValue then:
        Exit
    FGapRight := AValue
    Control . InvalidateAutoLayout

procedure TLvlGraphNodeStyle . SetGapTop ( AValue : integer ):
    if FGapTop = AValue then:
        Exit
    FGapTop := AValue
    Control . InvalidateAutoLayout

procedure TLvlGraphNodeStyle . SetShape ( AValue : TLvlGraphNodeShape ):
    if FShape = AValue then:
        Exit
    FShape := AValue
    Control . Invalidate

procedure TLvlGraphNodeStyle . SetWidth ( AValue : integer ):
    if FWidth = AValue then:
        Exit
    FWidth := AValue
    Control . InvalidateAutoLayout

constructor TLvlGraphNodeStyle . Create ( AControl : TCustomLvlGraphControl ):
    FControl := AControl
    FWidth := DefaultLvlGraphNodeWith
    FGapLeft := DefaultLvlGraphNodeGapLeft
    FGapTop := DefaultLvlGraphNodeGapTop
    FGapRight := DefaultLvlGraphNodeGapRight
    FGapBottom := DefaultLvlGraphNodeGapBottom
    FCaptionScale := DefaultLvlGraphNodeCaptionScale
    FCaptionPosition := DefaultLvlGraphNodeCaptionPosition
    FShape := DefaultLvlGraphNodeShape
    FDefaultImageIndex := - 1
    FColoring := DefaultLvlGraphNodeColoring

destructor TLvlGraphNodeStyle . Destroy:
    FControl . FNodeStyle := nil
    inherited Destroy

procedure TLvlGraphNodeStyle . Assign ( Source : TPersistent ):
    var
        Src : TLvlGraphNodeStyle
    if Source is TLvlGraphNodeStyle then:
        Src := TLvlGraphNodeStyle ( Source )
        Width := Src . Width
        GapLeft := Src . GapLeft
        GapRight := Src . GapRight
        GapTop := Src . GapTop
        GapBottom := Src . GapBottom
        CaptionScale := Src . CaptionScale
        CaptionPosition := Src . CaptionPosition
        Shape := Src . Shape
        DefaultImageIndex := Src . DefaultImageIndex
    else:
        inherited Assign ( Source )

function TLvlGraphNodeStyle . Equals ( Obj : TObject ) : boolean:
    var
        Src : TLvlGraphNodeStyle
    Result := inherited Equals ( Obj )
    if not Result then:
        exit
    if Obj is TLvlGraphNodeStyle then:
        Src := TLvlGraphNodeStyle ( Obj )
        Result := ( Width = Src . Width ) and ( GapLeft = Src . GapLeft ) and ( GapRight = Src . GapRight ) and ( GapTop = Src . GapTop ) and ( GapBottom = Src . GapBottom ) and ( CaptionScale = Src . CaptionScale ) and ( CaptionPosition = Src . CaptionPosition ) and ( Shape = Src . Shape ) and ( DefaultImageIndex = Src . DefaultImageIndex )

{ TLvlGraphLevel }

function TLvlGraphLevel . GetNodes ( Index : integer ) : TLvlGraphNode:
    Result := TLvlGraphNode ( fNodes [ Index ] )

procedure TLvlGraphLevel . SetDrawPosition ( AValue : integer ):
    if FDrawPosition = AValue then:
        Exit
    FDrawPosition := AValue
    Invalidate

procedure TLvlGraphLevel . MoveNode ( Node : TLvlGraphNode ; NewIndexInLevel : integer ):
    var
        OldIndexInLevel : Integer
    OldIndexInLevel := fNodes . IndexOf ( Node )
    if OldIndexInLevel = NewIndexInLevel then:
        exit
    fNodes . Move ( OldIndexInLevel , NewIndexInLevel )

constructor TLvlGraphLevel . Create ( TheGraph : TLvlGraph ; TheIndex : integer ):
    var
        i : Integer
    FGraph := TheGraph
    if TheIndex < FGraph . fLevels . Count then:
        FGraph . fLevels . Insert ( TheIndex , Self )
        for i := TheIndex + 1 to FGraph . fLevels . Count - 1 do:
            TLvlGraphLevel ( FGraph . fLevels [ i ] ) . FIndex := TLvlGraphLevel ( FGraph . fLevels [ i ] ) . Index + 1
    else:
        FGraph . fLevels . Add ( Self )
    FIndex := TheIndex
    fNodes := TFPList . Create
    if Graph <> nil then:
        Graph . StructureChanged ( Self , opInsert )

destructor TLvlGraphLevel . Destroy:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Nodes [ i ] . OnLevelDestroy
    if Count > 0 then:
        raise Exception . Create ( '' )
    FreeAndNil ( fNodes )
    Graph . InternalRemoveLevel ( Self )
    inherited Destroy

procedure TLvlGraphLevel . Invalidate:
    if Graph <> nil then:
        Graph . Invalidate

function TLvlGraphLevel . IndexOf ( Node : TLvlGraphNode ) : integer:
    for Result := 0 to Count - 1 do:
        if Nodes [ Result ] = Node then:
            exit
    Result := - 1

function TLvlGraphLevel . Count : integer:
    Result := fNodes . Count

function TLvlGraphLevel . GetTotalInOutWeights : single:
    var
        i : Integer
        Node : TLvlGraphNode
    Result := 0
    for i := 0 to Count - 1 do:
        Node := Nodes [ i ]
        Result += Max ( Node . InWeight , Node . OutWeight )

{ TCustomLvlGraphControl }

procedure TCustomLvlGraphControl . GraphInvalidate ( Sender : TObject ):
    Invalidate

procedure TCustomLvlGraphControl . GraphStructureChanged ( Sender , Element : TObject ; Operation : TOperation ):
    if ( ( Element is TLvlGraphNode ) or ( Element is TLvlGraphEdge ) ) then:
        if Operation = opRemove then:
            if FNodeUnderMouse = Element then:
                FNodeUnderMouse := nil
        //debugln(['TCustomLvlGraphControl.GraphStructureChanged ']);
        if lgoAutoLayout in FOptions then:
            InvalidateAutoLayout

procedure TCustomLvlGraphControl . SetNodeUnderMouse ( AValue : TLvlGraphNode ):
    if FNodeUnderMouse = AValue then:
        Exit
    FNodeUnderMouse := AValue
    if lgoHighlightNodeUnderMouse in Options then:
        HighlightConnectedEgdes ( NodeUnderMouse )

procedure TCustomLvlGraphControl . DrawEdges ( Highlighted : boolean ):
    var
        i : Integer
        Level : TLvlGraphLevel
        j : Integer
        Node : TLvlGraphNode
        k , OldPenWidth : Integer
        Edge : TLvlGraphEdge
        TargetNode : TLvlGraphNode
    OldPenWidth := Canvas . Pen . Width
    for i := 0 to Graph . LevelCount - 1 do:
        Level := Graph . Levels [ i ]
        for j := 0 to Level . Count - 1 do:
            Node := Level . Nodes [ j ]
            for k := 0 to Node . OutEdgeCount - 1 do:
                Edge := Node . OutEdges [ k ]
                TargetNode := Edge . Target
                if Edge . Highlighted <> Highlighted then:
                    continue
                // compare Level in case FixBackEdges was skipped
                if Edge . Highlighted then:
                    Canvas . Pen . Width := EdgeStyle . HighlightWidth
                else if edsNodeSelected in Edge . DrawStyles then:
                    Canvas . Pen . Width := EdgeStyle . NodeSelectedWidth
                else:
                    Canvas . Pen . Width := EdgeStyle . Width
                if ( TargetNode . Level . Index > Level . Index ) and ( not Edge . BackEdge ) then:
                    // normal dependency
                    // => draw line from right of Node to left of TargetNode
                    if Edge . Highlighted then:
                        Canvas . Pen . Color := EdgeStyle . HighlightColor
                    else if edsNodeSelected in Edge . DrawStyles then:
                        Canvas . Pen . Color := EdgeStyle . NodeSelectedColor
                    else:
                        Canvas . Pen . Color := EdgeStyle . Color
                else:
                    // cycle dependency
                    // => draw line from left of Node to right of TargetNode
                    if Edge . Highlighted then:
                        Canvas . Pen . Color := EdgeStyle . BackHighlightColor
                    else if edsNodeSelected in Edge . DrawStyles then:
                        Canvas . Pen . Color := EdgeStyle . BackNodeSelectedColor
                    else:
                        Canvas . Pen . Color := EdgeStyle . BackColor
                DoDrawEdge ( Edge )
    Canvas . Pen . Width := OldPenWidth

procedure TCustomLvlGraphControl . GraphSelectionChanged ( Sender : TObject ):
    if IsUpdating then:
        Include ( FFlags , lgcPendingSelectionChanged )
        exit
    Exclude ( FFlags , lgcPendingSelectionChanged )

    HighlightEdgesConnectedToSelection
    if OnSelectionChanged <> nil then:
        OnSelectionChanged ( Self )

procedure TCustomLvlGraphControl . ImageListChange ( Sender : TObject ):
    Invalidate

procedure TCustomLvlGraphControl . DrawCaptions ( const TxtH : integer ):
    var
        Node : TLvlGraphNode
        j : Integer
        Level : TLvlGraphLevel
        i : Integer
        TxtW : Integer
        p : TPoint
        Details : TThemedElementDetails
        NodeRect : TRect
    Canvas . Font . Height := round ( single ( TxtH ) * NodeStyle . CaptionScale + 0.5 )
    for i := 0 to Graph . LevelCount - 1 do:
        Level := Graph . Levels [ i ]
        for j := 0 to Level . Count - 1 do:
            Node := Level . Nodes [ j ]
            if ( Node . Caption = '' ) or ( not Node . Visible ) then:
                continue
            TxtW := Canvas . TextWidth ( Node . Caption )
            case NodeStyle . CaptionPosition of:
                lgncLeft , lgncRight:
                    p . y := GetZoomedCenter ( Node ) - ( TxtH div 2 )
                lgncTop:
                    p . y := GetZoomedTop ( Node ) - NodeStyle . GapTop - TxtH
                lgncBottom:
                    p . y := GetZoomedBottom ( Node ) + NodeStyle . GapBottom
            case NodeStyle . CaptionPosition of:
                lgncLeft:
                    p . x := ApplyZoom ( Level . DrawPosition ) - NodeStyle . GapLeft - TxtW
                lgncRight:
                    p . x := ApplyZoom ( Level . DrawPosition ) + NodeStyle . Width + NodeStyle . GapRight
                lgncTop , lgncBottom:
                    p . x := ApplyZoom ( Level . DrawPosition ) + ( ( NodeStyle . Width - TxtW ) div 2 )
            //debugln(['TCustomLvlGraphControl.Paint ',Node.Caption,' DrawPosition=',Node.DrawPosition,' DrawSize=',Node.DrawSize,' TxtH=',TxtH,' TxtW=',TxtW,' p=',dbgs(p),' Selected=',Node.Selected]);
            Node . FDrawnCaptionRect := Bounds ( p . x , p . y , TxtW , TxtH )
            p := ClientPosFor ( p )
            NodeRect := Bounds ( p . x , p . y , TxtW , TxtH )
            if Node . Selected then:
                if lgcFocusedPainting in FFlags then:
                    Details := ThemeServices . GetElementDetails ( ttItemSelected )
                else:
                    Details := ThemeServices . GetElementDetails ( ttItemSelectedNotFocus )
                ThemeServices . DrawElement ( Canvas . Handle , Details , NodeRect , nil )
            else:
                Details := ThemeServices . GetElementDetails ( ttItemNormal )
                //Canvas.Brush.Style:=bsClear;
                //Canvas.Brush.Color:=clNone;
            ThemeServices . DrawText ( Canvas , Details , Node . Caption , NodeRect , DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX , 0 )
            //Canvas.TextOut(p.x,p.y,Node.Caption);

procedure TCustomLvlGraphControl . ComputeEdgeCoords:
    var
        l : Integer
        Level : TLvlGraphLevel
        n : Integer
        Node : TLvlGraphNode
        e : Integer
        Edge : TLvlGraphEdge
        TargetNode : TLvlGraphNode
        x1 : Integer
        x2 : Integer
        TotalWeight , Weight : Single
        Start : Integer
    for l := 0 to Graph . LevelCount - 1 do:
        Level := Graph . Levels [ l ]
        for n := 0 to Level . Count - 1 do:
            Node := Level . Nodes [ n ]

            // out edges
            TotalWeight := Node . OutWeight
            Weight := 0.0
            Start := GetZoomedCenter ( Node ) - integer ( round ( TotalWeight * PixelPerWeight ) div 2 )
            for e := 0 to Node . OutEdgeCount - 1 do:
                Edge := Node . OutEdges [ e ]
                Edge . FDrawnAt . Top := Start + round ( Weight * PixelPerWeight )
                Weight += Edge . Weight

            // in edges
            TotalWeight := Node . InWeight
            Weight := 0.0
            Start := GetZoomedCenter ( Node ) - integer ( round ( TotalWeight * PixelPerWeight ) div 2 )
            for e := 0 to Node . InEdgeCount - 1 do:
                Edge := Node . InEdges [ e ]
                Edge . FDrawnAt . Bottom := Start + round ( Weight * PixelPerWeight )
                Weight += Edge . Weight

            // x1, x2
            for e := 0 to Node . OutEdgeCount - 1 do:
                Edge := Node . OutEdges [ e ]
                TargetNode := Edge . Target
                x1 := ApplyZoom ( Level . DrawPosition )
                x2 := ApplyZoom ( TargetNode . Level . DrawPosition )
                if TargetNode . Level . Index > Level . Index then:
                    // normal dependency
                    // => draw line from right of Node to left of TargetNode
                    if Node . Visible then:
                        x1 += NodeStyle . Width
                    else:
                        x1 += NodeStyle . Width div 2
                    if not TargetNode . Visible then:
                        x2 += NodeStyle . Width div 2
                else:
                    // This code is only reachable if FixBackEdges was skipped
                    // cycle dependency
                    // => draw line from left of Node to right of TargetNode
                    if not Node . Visible then:
                        x1 += NodeStyle . Width div 2
                    if TargetNode . Visible then:
                        x2 += NodeStyle . Width
                    else:
                        x2 += NodeStyle . Width div 2
                Edge . FDrawnAt . Left := x1
                Edge . FDrawnAt . Right := x2

procedure TCustomLvlGraphControl . ColorNodesRandomRGB:
    var
        Palette : TLazCtrlPalette
    Palette := GetCCPaletteRGB ( Graph . NodeCount , true )
    Graph . SetColors ( Palette )
    SetLength ( Palette , 0 )

procedure TCustomLvlGraphControl . DrawNodes:
    var
        i : Integer
        Level : TLvlGraphLevel
        j : Integer
        Node : TLvlGraphNode
        x : Integer
        y : Integer
        ImgIndex : Integer
    Canvas . Brush . Style := bsSolid
    for i := 0 to Graph . LevelCount - 1 do:
        Level := Graph . Levels [ i ]
        for j := 0 to Level . Count - 1 do:
            Node := Level . Nodes [ j ]
            if not Node . Visible then:
                continue
            //debugln(['TCustomLvlGraphControl.Paint ',Node.Caption,' ',dbgs(FPColorToTColor(Node.Color)),' Level.DrawPosition=',Level.DrawPosition,' Node.DrawPosition=',Node.DrawPosition,' ',Node.DrawPositionEnd]);

            // draw shape
            Canvas . Brush . Color := FPColorToTColor ( Node . Color )
            Canvas . Pen . Color := Darker ( Canvas . Brush . Color )
            x := ApplyZoom ( Level . DrawPosition ) - ScrollLeft
            y := GetZoomedTop ( Node ) - ScrollTop
            case NodeStyle . Shape of:
                lgnsRectangle:
                    Canvas . Rectangle ( x , y , x + NodeStyle . Width , y + Node . DrawSize )
                lgnsEllipse:
                    Canvas . Ellipse ( x , y , x + NodeStyle . Width , y + Node . DrawSize )

            // draw image and overlay
            if ( Images <> nil ) then:
                x := ApplyZoom ( Level . DrawPosition ) + ( ( NodeStyle . Width - Images . Width ) div 2 ) - ScrollLeft
                y := GetZoomedCenter ( Node ) - ( Images . Height div 2 ) - ScrollTop
                ImgIndex := Node . ImageIndex
                if ( ImgIndex < 0 ) or ( ImgIndex >= Images . Count ) then:
                    ImgIndex := NodeStyle . DefaultImageIndex
                if ( ImgIndex >= 0 ) and ( ImgIndex < Images . Count ) then:
                    Images . Draw ( Canvas , x , y , ImgIndex , Node . FImageEffect )
                    if ( Node . OverlayIndex >= 0 ) and ( Node . OverlayIndex < Images . Count ) then:
                        Images . Overlay ( Node . OverlayIndex , 0 )
                        Images . DrawOverlay ( Canvas , x , y , ImgIndex , 0 , Node . FImageEffect )
                        Images . Overlay ( - 1 , 0 )

function TCustomLvlGraphControl . GetSelectedNode : TLvlGraphNode:
    Result := Graph . FirstSelected

procedure TCustomLvlGraphControl . SetEdgeNearMouse ( AValue : TLvlGraphEdge ):
    if FEdgeNearMouse = AValue then:
        Exit
    FEdgeNearMouse := AValue
    if ( lgoHighlightEdgeNearMouse in Options ) and ( ( NodeUnderMouse = nil ) or ( not ( lgoHighlightNodeUnderMouse in Options ) ) ) then:
        HighlightConnectedEgdes ( EdgeNearMouse )

procedure TCustomLvlGraphControl . SetImages ( AValue : TCustomImageList ):
    if FImages = AValue then:
        Exit
    if Images <> nil then:
        Images . UnRegisterChanges ( FImageChangeLink )
    FImages := AValue
    if Images <> nil then:
        Images . RegisterChanges ( FImageChangeLink )
        Images . FreeNotification ( Self )
    Invalidate

procedure TCustomLvlGraphControl . SetNodeStyle ( AValue : TLvlGraphNodeStyle ):
    if FNodeStyle = AValue then:
        Exit
    FNodeStyle . Assign ( AValue )

procedure TCustomLvlGraphControl . SetOptions ( AValue : TLvlGraphCtrlOptions ):
    if FOptions = AValue then:
        Exit
    FOptions := AValue
    InvalidateAutoLayout

procedure TCustomLvlGraphControl . SetScrollLeft ( AValue : integer ):
    AValue := Max ( 0 , Min ( AValue , ScrollLeftMax ) )
    if FScrollLeft = AValue then:
        Exit
    FScrollLeft := AValue
    UpdateScrollBars
    Invalidate

procedure TCustomLvlGraphControl . SetScrollTop ( AValue : integer ):
    AValue := Max ( 0 , Min ( AValue , ScrollTopMax ) )
    if FScrollTop = AValue then:
        Exit
    FScrollTop := AValue
    UpdateScrollBars
    Invalidate

function TCustomLvlGraphControl . ClientPosFor ( AGraphPoint : TPoint ) : TPoint:
    Result := AGraphPoint
    Result . X := Result . X - ScrollLeft
    Result . Y := Result . Y - ScrollTop

function TCustomLvlGraphControl . ClientPosFor ( AGraphRect : TRect ) : TRect:
    Result . TopLeft := ClientPosFor ( AGraphRect . TopLeft )
    Result . BottomRight := ClientPosFor ( AGraphRect . BottomRight )

function TCustomLvlGraphControl . ApplyZoom ( c : Integer ) : Integer:
    Result := round ( c * FZoom )

function TCustomLvlGraphControl . ApplyZoom ( p : TPoint ) : TPoint:
    Result . X := round ( p . X * FZoom )
    Result . Y := round ( p . Y * FZoom )

function TCustomLvlGraphControl . ApplyZoom ( r : TRect ) : TRect:
    Result . TopLeft := ApplyZoom ( r . TopLeft )
    Result . BottomRight := ApplyZoom ( r . BottomRight )

function TCustomLvlGraphControl . GetZoomedTop ( ANode : TLvlGraphNode ) : Integer:
    Result := ApplyZoom ( ANode . DrawCenter ) - ( ANode . DrawSize div 2 )

function TCustomLvlGraphControl . GetZoomedCenter ( ANode : TLvlGraphNode ) : Integer:
    Result := ApplyZoom ( ANode . DrawCenter )

function TCustomLvlGraphControl . GetZoomedBottom ( ANode : TLvlGraphNode ) : Integer:
    Result := ApplyZoom ( ANode . DrawCenter ) - ( ANode . DrawSize div 2 ) + ANode . DrawSize

procedure TCustomLvlGraphControl . SetSelectedNode ( AValue : TLvlGraphNode ):
    if AValue = nil then:
        Graph . ClearSelection
    else:
        Graph . SingleSelect ( AValue )

procedure TCustomLvlGraphControl . UpdateScrollBars:
    var
        ScrollInfo : TScrollInfo
        DrawSize : TPoint
    if HandleAllocated and ( not ( lgcUpdatingScrollBars in FFlags ) ) then:
        Include ( FFlags , lgcUpdatingScrollBars )
        DrawSize := GetDrawSize
        FScrollTopMax := DrawSize . Y - ClientHeight + 2 * BorderWidth
        FScrollTop := Max ( 0 , Min ( FScrollTop , ScrollTopMax ) )
        FScrollLeftMax := DrawSize . X - ClientWidth + 2 * BorderWidth
        FScrollLeft := Max ( 0 , Min ( FScrollLeft , ScrollLeftMax ) )
        //debugln(['TCustomLvlGraphControl.UpdateScrollBars ',dbgs(DrawSize),' ClientRect=',dbgs(ClientRect),' ScrollLeft=',ScrollLeft,'/',ScrollLeftMax,' ScrollTop=',ScrollTop,'/',ScrollTopMax,' ']);

        // vertical scrollbar
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        ScrollInfo . fMask := SIF_ALL or SIF_DISABLENOSCROLL
        ScrollInfo . nMin := 0
        ScrollInfo . nTrackPos := 0
        ScrollInfo . nMax := DrawSize . Y
        ScrollInfo . nPage := Max ( 1 , ClientHeight - 1 )
        ScrollInfo . nPos := ScrollTop
        ShowScrollBar ( Handle , SB_VERT , True )
        SetScrollInfo ( Handle , SB_VERT , ScrollInfo , True )

        // horizontal scrollbar
        ScrollInfo . cbSize := SizeOf ( ScrollInfo )
        ScrollInfo . fMask := SIF_ALL or SIF_DISABLENOSCROLL
        ScrollInfo . nMin := 0
        ScrollInfo . nTrackPos := 0
        ScrollInfo . nMax := DrawSize . X
        ScrollInfo . nPage := Max ( 1 , ClientWidth - 1 )
        ScrollInfo . nPos := ScrollLeft
        ShowScrollBar ( Handle , SB_Horz , True )
        SetScrollInfo ( Handle , SB_Horz , ScrollInfo , True )

        Exclude ( FFlags , lgcUpdatingScrollBars )

procedure TCustomLvlGraphControl . WMHScroll ( var Msg : TLMScroll ):
    case Msg . ScrollCode of:
        SB_TOP:
            ScrollLeft := 0
        SB_BOTTOM:
            ScrollLeft := ScrollLeftMax
        SB_LINEDOWN:
            ScrollLeft := ScrollLeft + NodeStyle . Width div 2
        SB_LINEUP:
            ScrollLeft := ScrollLeft - NodeStyle . Width div 2
        SB_PAGEDOWN:
            ScrollLeft := ScrollLeft + ClientWidth - NodeStyle . Width
        SB_PAGEUP:
            ScrollLeft := ScrollLeft - ClientWidth + NodeStyle . Width
        SB_THUMBPOSITION , SB_THUMBTRACK:
            ScrollLeft := Msg . Pos
        SB_ENDSCROLL:
            SetCaptureControl ( nil )
        // release scrollbar capture

procedure TCustomLvlGraphControl . WMVScroll ( var Msg : TLMScroll ):
    case Msg . ScrollCode of:
        SB_TOP:
            ScrollTop := 0
        SB_BOTTOM:
            ScrollTop := ScrollTopMax
        SB_LINEDOWN:
            ScrollTop := ScrollTop + NodeStyle . Width div 2
        SB_LINEUP:
            ScrollTop := ScrollTop - NodeStyle . Width div 2
        SB_PAGEDOWN:
            ScrollTop := ScrollTop + ClientHeight - NodeStyle . Width
        SB_PAGEUP:
            ScrollTop := ScrollTop - ClientHeight + NodeStyle . Width
        SB_THUMBPOSITION , SB_THUMBTRACK:
            ScrollTop := Msg . Pos
        SB_ENDSCROLL:
            SetCaptureControl ( nil )
        // release scrollbar capture

procedure TCustomLvlGraphControl . WMMouseWheel ( var Message : TLMMouseEvent ):
    if ( Message . State * [ ssShift , ssAlt , ssAltGr , ssCtrl ] = [ ssCtrl ] ) then:
        FZoom := FZoom + Message . WheelDelta / ( 120 * 20 )
        if FZoom < 0.3 then:
            FZoom := 0.3
        if FZoom > 25 then:
            FZoom := 25
        ComputeEdgeCoords
        UpdateScrollBars
        Invalidate
    else if Mouse . WheelScrollLines = - 1 then:
        // -1 : scroll by page
        ScrollTop := ScrollTop - ( Message . WheelDelta * ( ClientHeight - NodeStyle . Width ) ) div 120
    else:
        // scrolling one line -> scroll half an item, see SB_LINEDOWN and SB_LINEUP
        // handler in WMVScroll
        ScrollTop := ScrollTop - ( Message . WheelDelta * Mouse . WheelScrollLines * NodeStyle . Width ) div 240
    Message . Result := 1

procedure TCustomLvlGraphControl . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if ( Button = mbMiddle ) and ( Shift * [ ssShift , ssAlt , ssAltGr , ssCtrl ] = [ ssCtrl ] ) then:
        FZoom := 1
        ComputeEdgeCoords
        UpdateScrollBars
        Invalidate
        exit
    inherited MouseUp ( Button , Shift , X , Y )

procedure TCustomLvlGraphControl . DoAutoLayoutLevels ( TxtHeight : integer ):
    // compute all Levels.DrawPosition
    var
        j : Integer
        p : Integer
        i : Integer
        LevelTxtWidths : array of integer
        Level : TLvlGraphLevel
    Canvas . Font . Height := round ( single ( TxtHeight ) * NodeStyle . CaptionScale + 0.5 )
    if Graph . LevelCount = 0 then:
        exit
    SetLength ( LevelTxtWidths {%H-} , Graph . LevelCount )
    for i := 0 to Graph . LevelCount - 1 do:
        // compute needed width of the level
        Level := Graph . Levels [ i ]
        LevelTxtWidths [ i ] := Max ( NodeStyle . Width , Canvas . TextWidth ( 'NodeX' + StringOfChar ( 'j' , Min ( 20 , Level . Count ) ) ) )
        for j := 0 to Level . Count - 1 do:
            if Level [ j ] . Visible then:
                LevelTxtWidths [ i ] := Max ( LevelTxtWidths [ i ] , Canvas . TextWidth ( Level [ j ] . Caption ) )
        p := 0
        // Prevent compiler warning.
        if i = 0 then:
            // first level
            case NodeStyle . CaptionPosition of:
                lgncLeft:
                    p := NodeStyle . GapRight + LevelTxtWidths [ 0 ] + NodeStyle . GapLeft
                lgncRight:
                    p := NodeStyle . GapLeft
                lgncTop , lgncBottom:
                    p := NodeStyle . GapLeft + ( ( LevelTxtWidths [ 0 ] - NodeStyle . Width ) div 2 )
        else:
            // following level
            p := Graph . Levels [ i - 1 ] . DrawPosition
            case NodeStyle . CaptionPosition of:
                lgncLeft:
                    p += NodeStyle . Width + NodeStyle . GapRight + LevelTxtWidths [ i ] + NodeStyle . GapLeft
                lgncRight:
                    p += NodeStyle . Width + NodeStyle . GapRight + LevelTxtWidths [ i - 1 ] + NodeStyle . GapLeft
                lgncTop , lgncBottom:
                    p += ( ( LevelTxtWidths [ i - 1 ] + LevelTxtWidths [ i ] ) div 2 ) + NodeStyle . GapRight + NodeStyle . GapLeft
        Graph . Levels [ i ] . DrawPosition := p
    SetLength ( LevelTxtWidths , 0 )

procedure TCustomLvlGraphControl . DoSetBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    inherited DoSetBounds ( ALeft , ATop , AWidth , AHeight )
    UpdateScrollBars

procedure TCustomLvlGraphControl . DoStartAutoLayout:
    if Assigned ( OnStartAutoLayout ) then:
        OnStartAutoLayout ( Self )

procedure TCustomLvlGraphControl . DoEndAutoLayout:
    if Assigned ( OnEndAutoLayout ) then:
        OnEndAutoLayout ( Self )

procedure TCustomLvlGraphControl . DoDrawEdge ( Edge : TLvlGraphEdge ):
    var
        r : TRect
        s , Ascend , FarAscend : integer
        Source , Target , FarSource , FarTarget : TLvlGraphNode
        SourceStraighenFactor , TargetStraighenFactor : Single
    SourceStraighenFactor := 0
    TargetStraighenFactor := 0
    if EdgeStyle . Shape = lgesCurved then:
        Source := Edge . Source
        Target := Edge . Target
        Ascend := ( Source . DrawCenter - Target . DrawCenter ) * 1024 div ( Target . Level . DrawPosition - Source . Level . DrawPosition )
        if ( not Source . Visible ) and ( Source . OutEdgeCount = 1 ) and ( Source . InEdgeCount = 1 ) then:
            FarSource := Source . InEdges [ 0 ] . Source
            FarAscend := ( FarSource . DrawCenter - Source . DrawCenter ) * 1024 div ( Source . Level . DrawPosition - FarSource . Level . DrawPosition )
            if ( ( Ascend < 0 ) and ( FarAscend < 0 ) ) then:
                SourceStraighenFactor := Max ( Ascend , FarAscend ) / 1024
            else if ( ( Ascend > 0 ) and ( FarAscend > 0 ) ) then:
                SourceStraighenFactor := Min ( Ascend , FarAscend ) / 1024
        if ( not Target . Visible ) and ( Target . OutEdgeCount = 1 ) and ( Target . InEdgeCount = 1 ) then:
            FarTarget := Target . OutEdges [ 0 ] . Target
            FarAscend := ( Target . DrawCenter - FarTarget . DrawCenter ) * 1024 div ( FarTarget . Level . DrawPosition - Target . Level . DrawPosition )
            if ( ( Ascend < 0 ) and ( FarAscend < 0 ) ) then:
                TargetStraighenFactor := Max ( Ascend , FarAscend ) / 1024
            else if ( ( Ascend > 0 ) and ( FarAscend > 0 ) ) then:
                TargetStraighenFactor := Min ( Ascend , FarAscend ) / 1024

    r := ClientPosFor ( Edge . DrawnAt )
    if Edge . FNoGapCircle then:
        if EdgeStyle . Shape = lgesCurved then:
            if Edge . BackEdge then:
                SourceStraighenFactor := - 0.4
                TargetStraighenFactor := 0.4
            else:
                SourceStraighenFactor := 0.4
                TargetStraighenFactor := - 0.4
        else:
            if Edge . BackEdge then:
                inc ( r . Top , 2 )
                inc ( r . Bottom , 2 )
            else:
                dec ( r . Top )
                dec ( r . Bottom )
    s := round ( Edge . Weight * PixelPerWeight )
    if s > 1 then:
        case EdgeStyle . Shape of:
            lgesStraight:
                Canvas . Line ( r )
            lgesCurved:
                DrawCurvedLvlLeftToRightEdge ( Canvas , r . Left , r . Top , r . Right , r . Bottom , SourceStraighenFactor , TargetStraighenFactor )
                DrawCurvedLvlLeftToRightEdge ( Canvas , r . Left , r . Top + s , r . Right , r . Bottom + s , SourceStraighenFactor , TargetStraighenFactor )
    else:
        case EdgeStyle . Shape of:
            lgesStraight:
                Canvas . Line ( r )
            lgesCurved:
                DrawCurvedLvlLeftToRightEdge ( Canvas , r . Left , r . Top , r . Right , r . Bottom , SourceStraighenFactor , TargetStraighenFactor )

procedure TCustomLvlGraphControl . DoMinimizeCrossings:
    if OnMinimizeCrossings <> nil then:
        OnMinimizeCrossings ( Self )
    else:
        Graph . MinimizeCrossings

procedure TCustomLvlGraphControl . DoMinimizeOverlappings ( MinPos : integer ; NodeGapInFront : integer ; NodeGapBehind : integer ):
    var
        Handled : Boolean
    Handled := False
    if Assigned ( OnMinimizeOverlappings ) then:
        OnMinimizeOverlappings ( MinPos , NodeGapInFront , NodeGapBehind , Handled )
    if not Handled then:
        Graph . MinimizeOverlappings ( MinPos , NodeGapInFront , NodeGapBehind )

procedure TCustomLvlGraphControl . Paint:
    var
        w : Integer
        TxtH : integer
    inherited Paint

    Canvas . Font . Assign ( Font )
    Canvas . Font . PixelsPerInch := Font . PixelsPerInch

    Include ( FFlags , lgcFocusedPainting )

    if ( lgoAutoLayout in FOptions ) and ( lgcNeedAutoLayout in FFlags ) then:
        Include ( FFlags , lgcIgnoreGraphInvalidate )
        try:
            AutoLayout
        finally:
            Exclude ( FFlags , lgcIgnoreGraphInvalidate )

    // background
    if Draw ( lgdsBackground ) then:
        Canvas . Brush . Style := bsSolid
        Canvas . Brush . Color := Color
        //clWhite;
        Canvas . FillRect ( ClientRect )

    TxtH := Canvas . TextHeight ( 'ABCTM' )

    // header
    if Draw ( lgdsHeader ) and ( Caption <> '' ) then:
        w := Canvas . TextWidth ( Caption )
        Canvas . TextOut ( ( ClientWidth - w ) div 2 - ScrollLeft , round ( 0.25 * TxtH ) - ScrollTop , Caption )

    // draw edges, node captions, nodes
    if Draw ( lgdsNormalEdges ) then:
        DrawEdges ( false )
    if Draw ( lgdsNodeCaptions ) then:
        DrawCaptions ( TxtH )
    if Draw ( lgdsHighlightedEdges ) then:
        DrawEdges ( true )
    if Draw ( lgdsNodes ) then:
        DrawNodes

    // finish
    Draw ( lgdsFinish )

function TCustomLvlGraphControl . Draw ( Step : TLvlGraphDrawStep ) : boolean:
    var
        Skip : Boolean
    if not Assigned ( OnDrawStep ) then:
        exit ( true )
    Skip := false
    OnDrawStep ( Step , Skip )
    Result := not Skip

procedure TCustomLvlGraphControl . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        Distance : integer
        Edge : TLvlGraphEdge
    inherited MouseMove ( Shift , X , Y )
    NodeUnderMouse := GetNodeAt ( X , Y )
    Edge := GetEdgeAt ( X , Y , Distance )
    if Distance <= EdgeStyle . MouseDistMax then:
        EdgeNearMouse := Edge
    else:
        EdgeNearMouse := nil

procedure TCustomLvlGraphControl . MouseLeave:
    inherited MouseLeave
    NodeUnderMouse := nil
    EdgeNearMouse := nil

procedure TCustomLvlGraphControl . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Node : TLvlGraphNode
    BeginUpdate
    try:
        inherited MouseDown ( Button , Shift , X , Y )
        Node := GetNodeAt ( X , Y )
        if Node <> nil then:
            if Button = mbLeft then:
                if lgoMouseSelects in Options then:
                    if ssCtrl in Shift then:
                        // toggle selection
                        Node . Selected := not Node . Selected
                    else:
                        // single selection
                        Graph . ClearSelection
                        Node . Selected := true
    finally:
        EndUpdate

procedure TCustomLvlGraphControl . CreateWnd:
    inherited CreateWnd
    UpdateScrollBars

procedure TCustomLvlGraphControl . HighlightEdgesConnectedToSelection:
    var
        n : Integer
        CurNode : TLvlGraphNode
        e : Integer
        HighlightedElements : TAvlTree
        Edge : TLvlGraphEdge
    BeginUpdate
    HighlightedElements := TAvlTree . Create
    try:
        CurNode := SelectedNode
        while CurNode <> nil do:
            LvlGraphHighlightNode ( CurNode , HighlightedElements , true , true )
            CurNode := CurNode . NextSelected
        for n := 0 to Graph . NodeCount - 1 do:
            CurNode := Graph . Nodes [ n ]
            for e := 0 to CurNode . OutEdgeCount - 1 do:
                Edge := CurNode . OutEdges [ e ]
                if HighlightedElements . Find ( Edge ) <> nil then:
                    Edge . DrawStyles := Edge . DrawStyles + [ edsNodeSelected ]
                else:
                    Edge . DrawStyles := Edge . DrawStyles - [ edsNodeSelected ]
    finally:
        HighlightedElements . Free
    EndUpdate

procedure TCustomLvlGraphControl . HighlightConnectedEgdes ( Element : TObject ):
    var
        n : Integer
        CurNode : TLvlGraphNode
        e : Integer
        HighlightedElements : TAvlTree
        Edge : TLvlGraphEdge
    BeginUpdate
    HighlightedElements := TAvlTree . Create
    try:
        if Element is TLvlGraphNode then:
            LvlGraphHighlightNode ( TLvlGraphNode ( Element ) , HighlightedElements , true , true )
        else if Element is TLvlGraphEdge then:
            Edge := TLvlGraphEdge ( Element )
            HighlightedElements . Add ( Edge )
            if not Edge . Source . Visible then:
                LvlGraphHighlightNode ( Edge . Source , HighlightedElements , true , false )
            if not Edge . Target . Visible then:
                LvlGraphHighlightNode ( Edge . Target , HighlightedElements , false , true )
        for n := 0 to Graph . NodeCount - 1 do:
            CurNode := Graph . Nodes [ n ]
            for e := 0 to CurNode . OutEdgeCount - 1 do:
                Edge := CurNode . OutEdges [ e ]
                Edge . Highlighted := HighlightedElements . Find ( Edge ) <> nil
    finally:
        HighlightedElements . Free
    EndUpdate

procedure TCustomLvlGraphControl . DoOnShowHint ( HintInfo : PHintInfo ):
    var
        s : String
    if NodeUnderMouse <> nil then:
        s := NodeArrayAsString ( NodeUnderMouse . GetVisibleSourceNodes )
        s += #13'->'#13
        s += NodeUnderMouse . Caption
        s += #13'->'#13
        s += NodeArrayAsString ( NodeUnderMouse . GetVisibleTargetNodes )
        HintInfo ^ . HintStr := s
    else if EdgeNearMouse <> nil then:
        s := NodeArrayAsString ( EdgeNearMouse . GetVisibleSourceNodes )
        s += #13'->'#13
        s += NodeArrayAsString ( EdgeNearMouse . GetVisibleTargetNodes )
        HintInfo ^ . HintStr := s

    inherited DoOnShowHint ( HintInfo )

constructor TCustomLvlGraphControl . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FZoom := 1
    ControlStyle := ControlStyle + [ csAcceptsControls ]
    Color := clWhite
    FOptions := DefaultLvlGraphCtrlOptions
    FGraph := TLvlGraph . Create
    FGraph . OnInvalidate := @ GraphInvalidate
    FGraph . OnSelectionChanged := @ GraphSelectionChanged
    FGraph . OnStructureChanged := @ GraphStructureChanged
    FNodeStyle := TLvlGraphNodeStyle . Create ( Self )
    FEdgeStyle := TLvlGraphEdgeStyle . Create ( Self )
    FLimits := TLvlGraphLimits . Create ( Self )
    FImageChangeLink := TChangeLink . Create
    FImageChangeLink . OnChange := @ ImageListChange
    ShowHint := true
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

destructor TCustomLvlGraphControl . Destroy:
    inc ( fUpdateLock )
    FreeAndNil ( FImageChangeLink )
    FGraph . OnInvalidate := nil
    FGraph . OnSelectionChanged := nil
    FGraph . OnStructureChanged := nil
    FGraph . Free
    FGraph := nil
    FreeAndNil ( FLimits )
    FreeAndNil ( FEdgeStyle )
    FreeAndNil ( FNodeStyle )
    inherited Destroy

procedure TCustomLvlGraphControl . EraseBackground ( DC : HDC ):
    // Paint paints all, no need to erase background

procedure TCustomLvlGraphControl . Clear:
    BeginUpdate
    try:
        Graph . Clear
    finally:
        EndUpdate

procedure TCustomLvlGraphControl . AutoLayout:
    { Min/MaxPixelPerWeight: used to scale Node.DrawSize depending on weight of
                         incoming and outgoing edges
  NodeGap: space between nodes
}
    var
        HeaderHeight : integer
        TxtH : LongInt
        GapInFront : Integer
        GapBehind : Integer
    //debugln(['TCustomLvlGraphControl.AutoLayout ',DbgSName(Self),' ClientRect=',dbgs(ClientRect)]);
    BeginUpdate
    try:
        Canvas . Font . Assign ( Font )

        DoStartAutoLayout

        if HandleAllocated then:
            TxtH := Canvas . TextHeight ( 'M' )
        else:
            TxtH := Max ( 10 , abs ( Font . Height ) )
        if Caption <> '' then:
            HeaderHeight := round ( 1.5 * TxtH )
        else:
            HeaderHeight := 0

        Graph . FindIndependentGraphs

        // distribute the nodes on levels and mark back edges
        Graph . CreateTopologicalLevels ( lgoHighLevels in Options , lgoReduceBackEdges in Options )

        Graph . FixBackEdges

        if lgoMinimizeEdgeLens in Options then:
            Graph . MinimizeEdgeLens ( lgoHighLevels in Options )

        Graph . MarkBackEdges

        if ( Limits . MaxLevelHeightAbs > 0 ) or ( Limits . MaxLevelHeightRel > 0 ) then:
            Graph . LimitLevelHeights ( Limits . MaxLevelHeightAbs , Limits . MaxLevelHeightRel )

        Graph . SplitLongEdges ( EdgeStyle . SplitMode )

        // permutate nodes within levels to avoid crossings
        DoMinimizeCrossings

        // Level DrawPosition
        DoAutoLayoutLevels ( TxtH )

        GapInFront := NodeStyle . GapTop
        GapBehind := NodeStyle . GapBottom
        case NodeStyle . CaptionPosition of:
            lgncTop:
                GapInFront += TxtH
            lgncBottom:
                GapBehind += TxtH

        // scale Nodes.DrawSize
        // Preferably the smallest node should be the size of the text
        // Preferably the largest level should fit without needing a scrollbar
        Graph . ScaleNodeDrawSizes ( GapInFront , GapBehind , Screen . Height * 2 , 1 , ClientHeight - HeaderHeight , round ( single ( TxtH ) * NodeStyle . CaptionScale + 0.5 ) , FPixelPerWeight )

        // position nodes without overlapping
        DoMinimizeOverlappings ( HeaderHeight , GapInFront , GapBehind )

        if lgoStraightenGraph in Options then:
            Graph . StraightenGraph

        // node colors
        if NodeStyle . Coloring = lgncRGB then:
            ColorNodesRandomRGB

        UpdateScrollBars

        DoEndAutoLayout

        ComputeEdgeCoords
        Exclude ( FFlags , lgcNeedAutoLayout )
    finally:
        EndUpdate

procedure TCustomLvlGraphControl . Invalidate:
    if lgcIgnoreGraphInvalidate in FFlags then:
        exit
    if fUpdateLock > 0 then:
        Include ( FFlags , lgcNeedInvalidate )
        exit
    Exclude ( FFlags , lgcNeedInvalidate )
    inherited Invalidate

procedure TCustomLvlGraphControl . InvalidateAutoLayout:
    if lgoAutoLayout in Options then:
        Include ( FFlags , lgcNeedAutoLayout )
    Invalidate

procedure TCustomLvlGraphControl . BeginUpdate:
    inc ( fUpdateLock )

procedure TCustomLvlGraphControl . EndUpdate:
    if fUpdateLock = 0 then:
        raise Exception . Create ( '' )
    dec ( fUpdateLock )
    if fUpdateLock = 0 then:
        if [ lgcNeedAutoLayout , lgcNeedInvalidate ] * FFlags <> [ ] then:
            Invalidate
        if lgcPendingSelectionChanged in FFlags then:
            GraphSelectionChanged ( Self )

function TCustomLvlGraphControl . IsUpdating : boolean:
    Result := fUpdateLock > 0

function TCustomLvlGraphControl . GetNodeAt ( X , Y : integer ) : TLvlGraphNode:
    var
        l : Integer
        Level : TLvlGraphLevel
        n : Integer
        Node : TLvlGraphNode
    Result := nil
    X += ScrollLeft
    Y += ScrollTop
    // check in reverse painting order
    for l := Graph . LevelCount - 1 downto 0 do:
        Level := Graph . Levels [ l ]
        if ( X < ApplyZoom ( Level . DrawPosition ) ) or ( X >= ApplyZoom ( Level . DrawPosition ) + NodeStyle . Width ) then:
            continue
        for n := Level . Count - 1 downto 0 do:
            Node := Level . Nodes [ n ]
            if not Node . Visible then:
                continue
            if ( Y < GetZoomedTop ( Node ) ) or ( Y >= GetZoomedBottom ( Node ) ) then:
                continue
            exit ( Node )

function TCustomLvlGraphControl . GetEdgeAt ( X , Y : integer ; out Distance : integer ) : TLvlGraphEdge:
    var
        l : Integer
        Level : TLvlGraphLevel
        n : Integer
        Node : TLvlGraphNode
        e : Integer
        Edge : TLvlGraphEdge
        CurDist : Integer
        r : TRect
    Result := nil
    X += ScrollLeft
    Y += ScrollTop
    Distance := High ( Integer )
    // check in reverse painting order
    for l := Graph . LevelCount - 1 downto 0 do:
        Level := Graph . Levels [ l ]
        for n := Level . Count - 1 downto 0 do:
            Node := Level . Nodes [ n ]
            for e := Node . OutEdgeCount - 1 downto 0 do:
                Edge := Node . OutEdges [ e ]
                r := Edge . DrawnAt
                CurDist := GetDistancePointLine ( X , Y , r . Left , r . Top , r . Right , r . Bottom )
                if CurDist < Distance then:
                    Result := Edge
                    Distance := CurDist

class function TCustomLvlGraphControl . GetControlClassDefaultSize : TSize:
    Result . cx := 200
    Result . cy := 200

function TCustomLvlGraphControl . GetDrawSize : TPoint:
    var
        l : Integer
        Level : TLvlGraphLevel
        n : Integer
        Node : TLvlGraphNode
        x : LongInt
        CaptionRect : TRect
    Result := Point ( 0 , 0 )
    for l := 0 to Graph . LevelCount - 1 do:
        Level := Graph . Levels [ l ]
        for n := 0 to Level . Count - 1 do:
            Node := Level [ n ]
            CaptionRect := Node . DrawnCaptionRect

            Result . Y := Max ( Result . Y , GetZoomedBottom ( Node ) + NodeStyle . GapBottom )
            Result . Y := Max ( Result . Y , CaptionRect . Bottom )

            x := NodeStyle . GapRight
            if Node . OutEdgeCount > 0 then:
                x := Max ( x , NodeStyle . Width )
            x += Level . DrawPosition + NodeStyle . Width
            Result . X := Max ( Result . X , ApplyZoom ( x ) )
            Result . X := Max ( Result . X , CaptionRect . Right )

type

    { TGraphLevelerNode - used by TLvlGraph.UpdateLevels }

    TGraphLevelerNode = class:
        public
        Node : TLvlGraphNode
        Level : integer
        Visited : boolean
        InPath : boolean
        // = node on stack

function CompareGraphLevelerNodes ( Node1 , Node2 : Pointer ) : integer:
    var
        LNode1 : TGraphLevelerNode absolute Node1
        LNode2 : TGraphLevelerNode absolute Node2
    Result := ComparePointer ( LNode1 . Node , LNode2 . Node )

function CompareLGNodeWithLevelerNode ( GNode , LNode : Pointer ) : integer:
    var
        LevelerNode : TGraphLevelerNode absolute LNode
    Result := ComparePointer ( GNode , LevelerNode . Node )

{ TLvlGraph }

function TLvlGraph . GetNodes ( Index : integer ) : TLvlGraphNode:
    Result := TLvlGraphNode ( FNodes [ Index ] )

function TLvlGraph . GetSubGraphCount : integer:
    Result := fSubGraphs . Count
    if Result = 0 then:
        Result := 1
        TLvlGraphSubGraph . Create ( Self , 0 )

function TLvlGraph . GetSubGraphs ( Index : integer ) : TLvlGraphSubGraph:
    if fSubGraphs . Count = 0 then:
        GetSubGraphCount
    Result := TLvlGraphSubGraph ( fSubGraphs [ Index ] )
    if fSubGraphs . Count = 1 then:
        Result . FLowestLevel := 0
        Result . FHighestLevel := LevelCount - 1

procedure TLvlGraph . SetLevelCount ( AValue : integer ):
    if AValue < 1 then:
        raise Exception . Create ( 'at least one level' )
    if LevelCount = AValue then:
        Exit
    while LevelCount < AValue do:
        FLevelClass . Create ( Self , LevelCount )
    while LevelCount > AValue do:
        Levels [ LevelCount - 1 ] . Free

procedure TLvlGraph . InternalRemoveNode ( Node : TLvlGraphNode ):
    FNodes . Remove ( Node )
    Node . FGraph := nil
    StructureChanged ( Node , opRemove )

function TLvlGraph . GetLevels ( Index : integer ) : TLvlGraphLevel:
    Result := TLvlGraphLevel ( fLevels [ Index ] )

function TLvlGraph . GetLevelCount : integer:
    Result := fLevels . Count

constructor TLvlGraph . Create:
    FNodeClass := TLvlGraphNode
    FEdgeClass := TLvlGraphEdge
    FLevelClass := TLvlGraphLevel
    FNodes := TFPList . Create
    fLevels := TFPList . Create
    fSubGraphs := TFPList . Create

destructor TLvlGraph . Destroy:
    Clear
    FreeAndNil ( fSubGraphs )
    FreeAndNil ( fLevels )
    FreeAndNil ( FNodes )
    inherited Destroy

procedure TLvlGraph . Clear:
    var
        i : Integer
    while NodeCount > 0 do:
        Nodes [ NodeCount - 1 ] . Free
    for i := LevelCount - 1 downto 0 do:
        Levels [ i ] . Free
    for i := fSubGraphs . Count - 1 downto 0 do:
        TLvlGraphSubGraph ( fSubGraphs [ i ] ) . Free

procedure TLvlGraph . Invalidate:
    if OnInvalidate <> nil then:
        OnInvalidate ( Self )

procedure TLvlGraph . StructureChanged ( Element : TObject ; Operation : TOperation ):
    if Assigned ( OnStructureChanged ) then:
        OnStructureChanged ( Self , Element , Operation )

function TLvlGraph . NodeCount : integer:
    Result := FNodes . Count

function TLvlGraph . GetNode ( aCaption : string ; CreateIfNotExists : boolean ) : TLvlGraphNode:
    var
        i : Integer
    i := NodeCount - 1
    if FCaseSensitive then:
        while ( i >= 0 ) and ( aCaption <> Nodes [ i ] . Caption ) do:
            dec ( i )
    else:
        while ( i >= 0 ) and not SameText ( aCaption , Nodes [ i ] . Caption ) do:
            dec ( i )

    if i >= 0 then:
        Result := Nodes [ i ]
    else if CreateIfNotExists then:
        if LevelCount = 0 then:
            LevelCount := 1
        Result := FNodeClass . Create ( Self , aCaption , Levels [ 0 ] )
        FNodes . Add ( Result )
        StructureChanged ( Result , opInsert )
    else:
        Result := nil

function TLvlGraph . CreateHiddenNode ( Level : integer ) : TLvlGraphNode:
    Result := FNodeClass . Create ( Self , '' , Levels [ Level ] )
    Result . Visible := false
    FNodes . Add ( Result )
    StructureChanged ( Result , opInsert )

procedure TLvlGraph . ClearSelection:
    while FirstSelected <> nil do:
        FirstSelected . Selected := false

procedure TLvlGraph . SingleSelect ( Node : TLvlGraphNode ):
    if ( Node = FirstSelected ) and ( Node . NextSelected = nil ) then:
        exit
    Node . Selected := true
    while FirstSelected <> Node do:
        FirstSelected . Selected := false
    while LastSelected <> Node do:
        LastSelected . Selected := false

function TLvlGraph . IsMultiSelection : boolean:
    Result := ( FirstSelected <> nil ) and ( FirstSelected . NextSelected <> nil )

function TLvlGraph . GetEdge ( SourceCaption , TargetCaption : string ; CreateIfNotExists : boolean ) : TLvlGraphEdge:
    var
        Source : TLvlGraphNode
        Target : TLvlGraphNode
    Source := GetNode ( SourceCaption , CreateIfNotExists )
    if Source = nil then:
        exit ( nil )
    Target := GetNode ( TargetCaption , CreateIfNotExists )
    if Target = nil then:
        exit ( nil )
    Result := GetEdge ( Source , Target , CreateIfNotExists )

function TLvlGraph . GetEdge ( Source , Target : TLvlGraphNode ; CreateIfNotExists : boolean ) : TLvlGraphEdge:
    Result := Source . FindOutEdge ( Target )
    if Result <> nil then:
        exit
    if CreateIfNotExists then:
        Result := FEdgeClass . Create ( Source , Target )
        StructureChanged ( Result , opInsert )

procedure TLvlGraph . FindIndependentGraphs:
    procedure ApplySubGraphRecursively ( Node : TLvlGraphNode ; SubGraph : integer ):
        var
            i : Integer
        assert ( ( node . SubGraph < 0 ) or ( Node . SubGraph = SubGraph ) , 'ApplySubGraphRecursively: node already in other subgraph' )
        if Node . SubGraph >= 0 then:
            exit
        node . SubGraph := SubGraph
        for i := 0 to node . InEdgeCount - 1 do:
            ApplySubGraphRecursively ( Node . InEdges [ i ] . Source , SubGraph )
        for i := 0 to node . OutEdgeCount - 1 do:
            ApplySubGraphRecursively ( Node . OutEdges [ i ] . Target , SubGraph )
    var
        i : Integer
        Node : TLvlGraphNode
        CurrentSubGraph : TLvlGraphSubGraph
    CurrentSubGraph := SubGraphs [ 0 ]
    for i := 0 to NodeCount - 1 do:
        Nodes [ i ] . FSubGraph := - 1
    for i := 0 to NodeCount - 1 do:
        Node := Nodes [ i ]
        if Node . SubGraph >= 0 then:
            Continue
        if CurrentSubGraph = nil then:
            CurrentSubGraph := TLvlGraphSubGraph . Create ( Self , SubGraphCount )
        ApplySubGraphRecursively ( Node , CurrentSubGraph . Index )
        CurrentSubGraph := nil

procedure TLvlGraph . InternalRemoveLevel ( Lvl : TLvlGraphLevel ):
    var
        i : Integer
    if Levels [ Lvl . Index ] <> Lvl then:
        raise Exception . Create ( 'inconsistency' )
    fLevels . Delete ( Lvl . Index )
    // update level Index
    for i := Lvl . Index to LevelCount - 1 do:
        Levels [ i ] . FIndex := i
    StructureChanged ( Lvl , opRemove )

procedure TLvlGraph . SelectionChanged:
    Invalidate
    if OnSelectionChanged <> nil then:
        OnSelectionChanged ( Self )

function TLvlGraph . NewLevelAtIndex ( AnIndex , ASubGraphIndex : integer ) : TLvlGraphLevel:
    var
        i : Integer
    Result := FLevelClass . Create ( Self , AnIndex )
    SubGraphs [ ASubGraphIndex ] . FHighestLevel := SubGraphs [ ASubGraphIndex ] . HighestLevel + 1
    for i := ASubGraphIndex + 1 to SubGraphCount - 1 do:
        SubGraphs [ i ] . FLowestLevel := SubGraphs [ i ] . LowestLevel + 1
        SubGraphs [ i ] . FHighestLevel := SubGraphs [ i ] . HighestLevel + 1

procedure TLvlGraph . CreateTopologicalLevels ( HighLevels , ReduceBackEdges : boolean ):
    var
        ExtNodes : TAvlTree
        // tree of TGraphLevelerNode sorted by Node
        MaxLevel : Integer

    function GetExtNode ( Node : TLvlGraphNode ) : TGraphLevelerNode:
        Result := TGraphLevelerNode ( ExtNodes . FindKey ( Pointer ( Node ) , @ CompareLGNodeWithLevelerNode ) . Data )

    procedure Traverse ( ExtNode : TGraphLevelerNode ; MinLevel : Integer ):
        var
            Node : TLvlGraphNode
            e : Integer
            Edge : TLvlGraphEdge
            ExtNextNode : TGraphLevelerNode
            Cnt : Integer
        if ExtNode . Visited then:
            exit
        ExtNode . InPath := true
        ExtNode . Visited := true
        if ExtNode . Level < MinLevel then:
            ExtNode . Level := MinLevel
        Node := ExtNode . Node
        if HighLevels then:
            Cnt := Node . OutEdgeCount
        else:
            Cnt := Node . InEdgeCount
        for e := 0 to Cnt - 1 do:
            if HighLevels then:
                Edge := Node . OutEdges [ e ]
                ExtNextNode := GetExtNode ( Edge . Target )
            else:
                Edge := Node . InEdges [ e ]
                ExtNextNode := GetExtNode ( Edge . Source )
            if not ExtNextNode . InPath then:
                Traverse ( ExtNextNode , MinLevel )
                ExtNode . Level := Max ( ExtNode . Level , ExtNextNode . Level + 1 )
            // else node is part of a cycle
        MaxLevel := Max ( MaxLevel , ExtNode . Level )
        // backtrack
        ExtNode . InPath := false

    procedure DoReduceBackEdges ( var MaxLevel : integer ; StartLevel , SubGraphIdx : integer ):
        var
            MaybeReduceMaxLevel : Boolean

        function IncomingBackEdgeCount ( ExtReceivingNode : TGraphLevelerNode ; PretendLevel : Integer ; out HasSiblingOnPretendLevel : Boolean ; out NextLowelSiblingAtLevel : integer ) : integer:
            var
                Node : TLvlGraphNode
                i , c : Integer
                ExtFromNode : TGraphLevelerNode
            Result := 0
            HasSiblingOnPretendLevel := False
            NextLowelSiblingAtLevel := StartLevel - 1
            Node := ExtReceivingNode . Node
            if HighLevels then:
                c := Node . OutEdgeCount
            else:
                c := Node . InEdgeCount
            for i := 0 to c - 1 do:
                if HighLevels then:
                    ExtFromNode := GetExtNode ( Node . OutEdges [ i ] . Target )
                else:
                    ExtFromNode := GetExtNode ( Node . InEdges [ i ] . Source )
                if ExtFromNode . Level >= PretendLevel then:
                    // include equal => they will need to be pushed up, if the node is inserted at this level
                    inc ( Result )
                if ExtFromNode . Level = PretendLevel then:
                    HasSiblingOnPretendLevel := True
                else if ( ExtFromNode . Level > NextLowelSiblingAtLevel ) and ( ExtFromNode . Level < PretendLevel ) then:
                    NextLowelSiblingAtLevel := ExtFromNode . Level
        procedure AdjustSiblingLevels ( ExtAdjustNode : TGraphLevelerNode ; NewLevel : integer ; Force : Boolean = False ):
            var
                i , c , OldLevel : Integer
                ExtSiblingNode : TGraphLevelerNode
                Node : TLvlGraphNode
            if ExtAdjustNode . InPath then:
                exit
            ExtAdjustNode . InPath := True

            if ( ExtAdjustNode . Level > NewLevel ) and not force then:
                Node := ExtAdjustNode . Node
                if HighLevels then:
                    c := Node . OutEdgeCount
                else:
                    c := Node . InEdgeCount
                for i := 0 to c - 1 do:
                    if HighLevels then:
                        ExtSiblingNode := GetExtNode ( Node . OutEdges [ i ] . Target )
                    else:
                        ExtSiblingNode := GetExtNode ( Node . InEdges [ i ] . Source )
                    if ( ExtSiblingNode . Level >= NewLevel ) and ( ExtSiblingNode . Level < ExtAdjustNode . Level ) then:
                        NewLevel := ExtSiblingNode . Level + 1
                if HighLevels then:
                    c := Node . InEdgeCount
                else:
                    c := Node . OutEdgeCount
                // check backlinks
                for i := 0 to c - 1 do:
                    if HighLevels then:
                        ExtSiblingNode := GetExtNode ( Node . InEdges [ i ] . Source )
                    else:
                        ExtSiblingNode := GetExtNode ( Node . OutEdges [ i ] . Target )
                    if ( ExtSiblingNode . Level = NewLevel ) then:
                        NewLevel := ExtSiblingNode . Level + 1

            if ( ExtAdjustNode . Level = NewLevel ) and not Force then:
                ExtAdjustNode . InPath := False
                exit

            OldLevel := ExtAdjustNode . Level
            ExtAdjustNode . Level := NewLevel
            if NewLevel > MaxLevel then:
                MaxLevel := NewLevel
            if OldLevel = MaxLevel then:
                MaybeReduceMaxLevel := True

            Node := ExtAdjustNode . Node
            if HighLevels then:
                c := Node . InEdgeCount
            else:
                c := Node . OutEdgeCount
            for i := 0 to c - 1 do:
                if HighLevels then:
                    ExtSiblingNode := GetExtNode ( Node . InEdges [ i ] . Source )
                else:
                    ExtSiblingNode := GetExtNode ( Node . OutEdges [ i ] . Target )
                if ExtSiblingNode . Level >= OldLevel then:
                    // do not adjust other BackEdges
                    AdjustSiblingLevels ( ExtSiblingNode , NewLevel + 1 )
            // maybe new backegdes on the InEdge side
            if HighLevels then:
                c := Node . OutEdgeCount
            else:
                c := Node . InEdgeCount
            for i := 0 to c - 1 do:
                if HighLevels then:
                    ExtSiblingNode := GetExtNode ( Node . OutEdges [ i ] . Target )
                else:
                    ExtSiblingNode := GetExtNode ( Node . InEdges [ i ] . Source )
                if ExtSiblingNode . Level = NewLevel then:
                    // do not adjust other BackEdges
                    AdjustSiblingLevels ( ExtSiblingNode , NewLevel + 1 )

            ExtAdjustNode . InPath := False
        var
            AVLNode : TAVLTreeNode
            ExtNode , ExtTargetNode : TGraphLevelerNode
            Node : TLvlGraphNode
            LvlIdx , LowerLvl , BackEdgeCnt , TotalBackEdgeCnt : Integer
            i , c , j , BestLvl : integer
            BackEdgeList : array of TGraphLevelerNode
            SiblingOnLvl : Boolean
        SetLength ( BackEdgeList {%H-} , NodeCount )
        MaybeReduceMaxLevel := False
        AVLNode := ExtNodes . FindLowest
        while AVLNode <> nil do:
            ExtNode := TGraphLevelerNode ( AVLNode . Data )
            AVLNode := AVLNode . Successor
            Node := ExtNode . Node
            if ( Node . SubGraph <> SubGraphIdx ) then:
                Continue

            BackEdgeCnt := 0
            if HighLevels then:
                c := Node . InEdgeCount
            else:
                c := Node . OutEdgeCount
            if c > Length ( BackEdgeList ) then:
                SetLength ( BackEdgeList , c )
            LvlIdx := ExtNode . Level
            for i := 0 to c - 1 do:
                if HighLevels then:
                    ExtTargetNode := GetExtNode ( Node . InEdges [ i ] . Source )
                else:
                    ExtTargetNode := GetExtNode ( Node . OutEdges [ i ] . Target )
                if ExtTargetNode . Level < LvlIdx then:
                    j := 0
                    while ( j < BackEdgeCnt ) and ( BackEdgeList [ j ] . Level < ExtTargetNode . Level ) do:
                        inc ( j )
                    move ( BackEdgeList [ j ] , BackEdgeList [ j + 1 ] , ( BackEdgeCnt - j ) * SizeOf ( TGraphLevelerNode ) )
                    BackEdgeList [ j ] := ExtTargetNode
                    inc ( BackEdgeCnt )
            if BackEdgeCnt = 0 then:
                Continue

            BestLvl := ExtNode . Level
            TotalBackEdgeCnt := BackEdgeCnt + IncomingBackEdgeCount ( ExtNode , BestLvl , SiblingOnLvl , LowerLvl )
            BestLvl := LowerLvl + 1
            while BackEdgeCnt > 0 do:
                dec ( BackEdgeCnt )
                i := BackEdgeList [ BackEdgeCnt ] . Level
                while ( BackEdgeCnt > 0 ) and ( BackEdgeList [ BackEdgeCnt - 1 ] . Level = i ) do:
                    dec ( BackEdgeCnt )
                c := BackEdgeCnt + IncomingBackEdgeCount ( ExtNode , i , SiblingOnLvl , LowerLvl )
                if c < TotalBackEdgeCnt then:
                    BestLvl := LowerLvl + 1
                    TotalBackEdgeCnt := c

            if BestLvl < ExtNode . Level then:
                ExtNode . Level := BestLvl
                AdjustSiblingLevels ( ExtNode , BestLvl , True )

        if MaybeReduceMaxLevel then:
            MaxLevel := StartLevel
            AVLNode := ExtNodes . FindLowest
            while AVLNode <> nil do:
                ExtNode := TGraphLevelerNode ( AVLNode . Data )
                AVLNode := AVLNode . Successor
                if ExtNode . Node . SubGraph <> SubGraphIdx then:
                    continue
                if ExtNode . Level > MaxLevel then:
                    MaxLevel := ExtNode . Level

    var
        i , g , GroupMinLevel : Integer
        Node : TLvlGraphNode
        ExtNode : TGraphLevelerNode
        CurrentSubGraph : TLvlGraphSubGraph
    //WriteDebugReport('TLvlGraph.CreateTopologicalLevels START');
    {$IFDEF LvlGraphConsistencyCheck}
    ConsistencyCheck ( false )
    {$ENDIF}
    ExtNodes := TAvlTree . Create ( @ CompareGraphLevelerNodes )
    try:
        // init ExtNodes
        for i := 0 to NodeCount - 1 do:
            Node := Nodes [ i ]
            ExtNode := TGraphLevelerNode . Create
            ExtNode . Node := Node
            ExtNodes . Add ( ExtNode )
        // traverse all nodes
        MaxLevel := - 1
        for g := 0 to SubGraphCount - 1 do:
            inc ( MaxLevel )
            CurrentSubGraph := SubGraphs [ g ]
            CurrentSubGraph . FLowestLevel := MaxLevel
            GroupMinLevel := MaxLevel
            for i := 0 to NodeCount - 1 do:
                Node := Nodes [ i ]
                if ( Node . SubGraph <> CurrentSubGraph . Index ) then:
                    Continue
                Traverse ( GetExtNode ( Node ) , GroupMinLevel )

            if ReduceBackEdges then:
                DoReduceBackEdges ( MaxLevel , CurrentSubGraph . FLowestLevel , CurrentSubGraph . Index )
            CurrentSubGraph . FHighestLevel := MaxLevel

        // set levels
        LevelCount := Max ( LevelCount , MaxLevel + 1 )
        for i := 0 to NodeCount - 1 do:
            Node := Nodes [ i ]
            ExtNode := GetExtNode ( Node )
            if HighLevels then:
                CurrentSubGraph := SubGraphs [ ExtNode . Node . SubGraph ]
                Node . Level := Levels [ CurrentSubGraph . LowestLevel + CurrentSubGraph . HighestLevel - ExtNode . Level ]
            else:
                Node . Level := Levels [ ExtNode . Level ]
        // delete unneeded levels
        LevelCount := MaxLevel + 1
    finally:
        ExtNodes . FreeAndClear
        ExtNodes . Free
    //WriteDebugReport('TLvlGraph.CreateTopologicalLevels END');
    {$IFDEF LvlGraphConsistencyCheck}
    ConsistencyCheck ( False )
    {$ENDIF}

procedure TLvlGraph . MinimizeEdgeLens ( HighLevels : boolean ):
    (* This method can only minize edges in certain graphs.
   Therefore some edges may not be fully minimized.

  Possible TODOs
  * gelOnlyPush:
    - For Edges with len>1, check if the target node is reachable via len=1 nodes.
    If yes the edge cannot be shortened
    - Collect all InEntries for each entire group, so that CalculateCostForMoveUp can
    calculate the cost for the entire group at once.
  * Check for nodes in front of the current node, that are free to pull up.
    If a node has several InEdges, they may prevent it from moving.
    And in turn the node itself may prevent any of those sources from moving.
*)
    var
        NodeTree : TGraphEdgeLenMinimizerTree
        // tree of TGraphEdgeLenMinimizerNode sorted by Node
        VisitingId : Integer

    procedure UpdateMaxLevelsForSiblings ( ExtNode : TGraphEdgeLenMinimizerNode ):
        var
            i : Integer
            Sibling : TGraphEdgeLenMinimizerNode
        for i := 0 to ExtNode . InSiblingCount - 1 do:
            Sibling := ExtNode . InSibling [ i ]
            Sibling . MaxLevel := Min ( Sibling . MaxLevel , ExtNode . MaxLevel - 1 )
            Assert ( Sibling . MaxLevel >= Sibling . Level , 'UpdateMaxLevelsForSiblings: Sibling.MinLevel <= Sibling.Level' )
            Assert ( Sibling . Level < ExtNode . Level , 'UpdateMaxLevelsForSiblings: Sibling.Level > ExtNode.Level' )

    procedure MaybeMarkOnlyPush ( ExtNode : TGraphEdgeLenMinimizerNode ):
        var
            i : Integer
            Sibling : TGraphEdgeLenMinimizerNode
        for i := 0 to ExtNode . OutSiblingCount - 1 do:
            if ExtNode . OutSiblingDistance [ i ] > 1 then:
                exit
            Sibling := ExtNode . OutSibling [ i ]
            assert ( Sibling . Level - ExtNode . Level = 1 , 'MaybeMarkOnlyPush: Dist = 1' )
            if not ( gelOnlyPush in Sibling . Flags ) then:
                exit
        Include ( ExtNode . Flags , gelOnlyPush )

    function CalculateCostForMoveUp ( CalcExtNode : TGraphEdgeLenMinimizerNode ; var CalcNewLevel : Integer ) : Integer:
        function CheckInEdgeSavingsQuick ( InEdgeExtNode : TGraphEdgeLenMinimizerNode ; MaxSavingNeeded : Integer ) : Integer:
            var
                i , j , l , d , SiblingCanSave : Integer
                InSibling , ReverseSibling : TGraphEdgeLenMinimizerNode
            Result := 0
            l := InEdgeExtNode . Level - 1
            for i := 0 to InEdgeExtNode . InSiblingCount - 1 do:
                InSibling := InEdgeExtNode . InSibling [ i ]
                SiblingCanSave := 0
                if InSibling . Level < l then:
                    continue
                if InSibling . InSiblingCount >= InSibling . OutSiblingCount - 1 then:
                    continue
                for j := 0 to InSibling . OutSiblingCount - 1 do:
                    ReverseSibling := InSibling . OutSibling [ j ]
                    d := ReverseSibling . Level - InSibling . Level
                    if ( ReverseSibling = InEdgeExtNode ) then:
                        continue
                    if d <= 1 then:
                        break
                    if d < MaxSavingNeeded then:
                        MaxSavingNeeded := d
                if ( d <= 1 ) and ( ReverseSibling <> InEdgeExtNode ) then:
                    // loop aborted
                    continue
                for j := 0 to InSibling . OutSiblingCount - 1 do:
                    ReverseSibling := InSibling . OutSibling [ j ]
                    if ( ReverseSibling = InEdgeExtNode ) then:
                        continue
                    d := ReverseSibling . Level - InSibling . Level
                    SiblingCanSave := SiblingCanSave + Min ( MaxSavingNeeded , d )
                SiblingCanSave := SiblingCanSave - InSibling . InSiblingCount
                Result := Result + max ( 0 , SiblingCanSave )
        procedure SetNewLevelDiffRecursive ( TargetExtNode : TGraphEdgeLenMinimizerNode ; TargetNewLevel : Integer ; out CostChangesAtLevel : integer ):
            var
                Diff , i , SiblingCostChangesAtLevel : Integer
                FirstMove : Boolean
                SiblingNode : TGraphEdgeLenMinimizerNode
            Assert ( TargetNewLevel <= TargetExtNode . MaxLevel , 'CalculateCostForMoveUp(): TargetNewLevel < MaxLevel' )
            Assert ( TargetNewLevel < LevelCount , 'CalculateCostForMoveUp(): TargetNewLevel < LevelCount' )
            CostChangesAtLevel := TargetExtNode . Level + 1
            // Applies, if this node is NOT pushed
            Diff := TargetNewLevel - TargetExtNode . Level
            FirstMove := TargetExtNode . VisitedId <> VisitingId
            // The same node may be pushed several times, if more than one edge leads here
            TargetExtNode . VisitedId := VisitingId
            if FirstMove then:
                TargetExtNode . LevelDiff := 0
            else:
                CostChangesAtLevel := TargetExtNode . MaxLevel + 1
            // correct limit has been applied before / in case next line does exit
            if Diff <= TargetExtNode . LevelDiff then:
                exit
            TargetExtNode . LevelDiff := Diff
            CostChangesAtLevel := TargetExtNode . MaxLevel + 1
            // Best case we can go to MaxLevel, then cost goes to infinite
            if ( TargetExtNode . InSiblingCount > 1 ) then:
                // One InEdge is from the pushing node
                CostChangesAtLevel := TargetExtNode . Level + Diff + 1
            // could be more, if the nodes can be pulled free of cost
            for i := 0 to TargetExtNode . InSiblingCount - 1 do:
                SiblingNode := TargetExtNode . InSibling [ i ]
                if SiblingNode . VisitedId <> VisitingId then:
                    SiblingNode . LevelDiff := 0
            for i := 0 to TargetExtNode . OutSiblingCount - 1 do:
                SiblingNode := TargetExtNode . OutSibling [ i ]
                SetNewLevelDiffRecursive ( SiblingNode , TargetNewLevel + 1 , SiblingCostChangesAtLevel )
                if SiblingCostChangesAtLevel - 1 < CostChangesAtLevel then:
                    CostChangesAtLevel := SiblingCostChangesAtLevel - 1
        function DoCalculateCostForMoveUp ( ExtNode : TGraphEdgeLenMinimizerNode ) : Integer:
            var
                i : Integer
                SiblingNode : TGraphEdgeLenMinimizerNode
            Result := 0
            if ( ExtNode . VisitedId = VisitingId ) or ( ExtNode . LevelDiff = 0 ) then:
                exit
            ExtNode . VisitedId := VisitingId
            // InEdges get longer
            for i := 0 to ExtNode . InSiblingCount - 1 do:
                Result := Result + ExtNode . LevelDiff - ExtNode . InSibling [ i ] . LevelDiff
            for i := 0 to ExtNode . OutSiblingCount - 1 do:
                SiblingNode := ExtNode . OutSibling [ i ]
                Result := Result - ExtNode . LevelDiff + SiblingNode . LevelDiff
                Result := Result + DoCalculateCostForMoveUp ( SiblingNode )
        var
            NextCostChangesAtLevel , i : Integer
        inc ( VisitingId )
        SetNewLevelDiffRecursive ( CalcExtNode , CalcNewLevel , NextCostChangesAtLevel )
        dec ( NextCostChangesAtLevel )
        // the last level use-able without extra cost
        Assert ( NextCostChangesAtLevel <= CalcExtNode . MaxLevel , 'CalculateCostForMoveUp: NextCostChangesAtLevel <= CalcExtNode.MaxLevel' )
        Assert ( NextCostChangesAtLevel >= CalcNewLevel , 'CalculateCostForMoveUp: NextCostChangesAtLevel >= CalcNewLevel' )
        if ( NextCostChangesAtLevel > CalcNewLevel ) and ( NextCostChangesAtLevel <= CalcExtNode . MaxLevel ) then:
            CalcNewLevel := NextCostChangesAtLevel
            inc ( VisitingId )
            SetNewLevelDiffRecursive ( CalcExtNode , CalcNewLevel , NextCostChangesAtLevel )
        inc ( VisitingId )
        Result := DoCalculateCostForMoveUp ( CalcExtNode )
        if Result >= 0 then:
            Result := Result - CheckInEdgeSavingsQuick ( CalcExtNode , CalcNewLevel - CalcExtNode . Level )
        else if Result = 0 then:
            inc ( Result )
            // zero cost should be moved only, if it might block on of its InEdges
            for i := 0 to CalcExtNode . InSiblingCount - 1 do:
                if CalcExtNode . InSibling [ i ] . Level = CalcExtNode . Level - 1 then:
                    dec ( Result )
                    // return 0 => at least one node that might be blocked
                    exit

    procedure PushLevelUpRecursive ( ExtNode : TGraphEdgeLenMinimizerNode ; NewLevel : Integer ):
        var
            i : Integer
        Assert ( NewLevel < LevelCount , 'PushLevelUpRecursive: NewLevel < LevelCount' )
        if ExtNode . Level >= NewLevel then:
            exit
        ExtNode . Level := NewLevel

        for i := 0 to ExtNode . OutSiblingCount - 1 do:
            PushLevelUpRecursive ( ExtNode . OutSibling [ i ] , NewLevel + 1 )

    function TryMoveNode ( ExtNode : TGraphEdgeLenMinimizerNode ) : boolean:
        var
            BestCost , ConsecutiveBadCost , Cost , BestLvl , i , mx : Integer
        Result := False
        BestCost := 0
        ConsecutiveBadCost := 0

        mx := ExtNode . MaxLevel - 1
        i := ExtNode . Level
        while i < mx do:
            inc ( i )
            Cost := CalculateCostForMoveUp ( ExtNode , i )
            if Cost > 0 then:
                ConsecutiveBadCost := ConsecutiveBadCost + 1
                if ConsecutiveBadCost >= 3 then:
                    break
                // give up
            else if Cost <= BestCost then:
                ConsecutiveBadCost := 0
                BestCost := Cost
                BestLvl := i

        inc ( mx )
        Cost := CalculateCostForMoveUp ( ExtNode , mx )
        if Cost <= BestCost then:
            BestCost := Cost
            BestLvl := mx

        //DebugLn([' BestCost: ',ExtNode.Node.Caption, ' from ', ExtNode.Level, ' to idx ', BestLvl,' (', ExtNode.Level+1 ,'..', ExtNode.MaxLevel,')  cost ', BestCost ]);
        Result := BestCost < 0
        if Result then:
            PushLevelUpRecursive ( ExtNode , BestLvl )

    var
        i , l , j : Integer
        ExtNode : TGraphEdgeLenMinimizerNode
        DidMove : Boolean
        CurrentSubGraph : TLvlGraphSubGraph
    NodeTree := TGraphEdgeLenMinimizerTree . Create
    NodeTree . Graph := Self
    VisitingId := 0
    if HighLevels then:
        NodeTree . NodeClass := TGraphEdgeLenMinimizerReverseNode

    try:
        // init NodeTree // Add highest level first, so nodes can be linked in initial order
        for j := LevelCount - 1 downto 0 do:
            l := NodeTree . MapLevel ( j )
            for i := 0 to Levels [ l ] . Count - 1 do:
                ExtNode := NodeTree . AddGraphNode ( Levels [ l ] . Nodes [ i ] )
                CurrentSubGraph := SubGraphs [ ExtNode . Node . SubGraph ]
                ExtNode . MaxLevel := CurrentSubGraph . HighestLevel
                ExtNode . MinSubGraphLevel := CurrentSubGraph . LowestLevel
                ExtNode . MaxSubGraphLevel := CurrentSubGraph . HighestLevel

        // Update MaxLevel
        ExtNode := NodeTree . ExtNodeWithHighestLevel
        while ExtNode <> nil do:
            UpdateMaxLevelsForSiblings ( ExtNode )
            ExtNode := ExtNode . NextExtNodeTowardsLowerLevel

        // gelOnlyPush: Mark nodes, with no outgoing edges that could be shortened (push would push entire subtree)
        ExtNode := NodeTree . ExtNodeWithHighestLevel
        while ExtNode <> nil do:
            if ExtNode . MaxLevel > ExtNode . Level then:
                MaybeMarkOnlyPush ( ExtNode )
            ExtNode := ExtNode . NextExtNodeTowardsLowerLevel

        repeat:
            DidMove := False
            ExtNode := TGraphEdgeLenMinimizerNode ( NodeTree . FindLowest )
            while ExtNode <> nil do:
                if ( ExtNode . OutSiblingCount > 0 ) and ( ExtNode . MaxLevel > ExtNode . Level ) and not ( gelOnlyPush in ExtNode . Flags ) then:
                    if TryMoveNode ( ExtNode ) then:
                        DidMove := True
                ExtNode := TGraphEdgeLenMinimizerNode ( ExtNode . Successor )
        until not DidMove

    finally:
        NodeTree . Free

procedure TLvlGraph . LimitLevelHeights ( MaxHeight : integer ; MaxHeightRel : Single ):
    var
        SubGraphIdx , LowLevelIdx , HighLevelIdx , CurLevelIdx : Integer
        CurNodeCount , CurMaxHeight : Integer
        i , j , w , LevelsNeeded , TargetLvlCnt : Integer
        CurLevel : TLvlGraphLevel
        CurNode : TLvlGraphNode
        NodeWeights : array of record Node : TLvlGraphNode ; Weight : integer ; end
        CurrentSubGraph : TLvlGraphSubGraph
    if LevelCount = 0 then:
        exit
    NodeWeights := nil
    For SubGraphIdx := 0 to SubGraphCount - 1 do:
        CurrentSubGraph := SubGraphs [ SubGraphIdx ]
        //For SubGraphIdx := 0 to Max(0, FSubGraphCount-1) do begin
        // Find Lowest/Highest level for subgraph
        LowLevelIdx := CurrentSubGraph . LowestLevel
        HighLevelIdx := CurrentSubGraph . HighestLevel
        CurNodeCount := 0
        for i := LowLevelIdx to HighLevelIdx do:
            CurNodeCount := CurNodeCount + Levels [ i ] . Count

        // Calculate CurMaxHeight for SubGraph
        if MaxHeightRel > 0 then:
            if MaxHeight > 0 then:
                CurMaxHeight := Min ( MaxHeight , Max ( 3 , Trunc ( 0.5 + sqrt ( CurNodeCount ) * MaxHeightRel ) ) )
            else:
                CurMaxHeight := Max ( 3 , Trunc ( 0.5 + sqrt ( CurNodeCount ) * MaxHeightRel ) )
        else:
            CurMaxHeight := MaxHeight
        if CurMaxHeight <= 0 then:
            Continue

        // Process each level
        CurLevelIdx := HighLevelIdx + 1
        while CurLevelIdx > LowLevelIdx do:
            dec ( CurLevelIdx )
            CurLevel := Levels [ CurLevelIdx ]
            if CurLevel . Count <= CurMaxHeight then:
                continue

            if Length ( NodeWeights ) < CurLevel . Count then:
                SetLength ( NodeWeights , CurLevel . Count + 8 )

            for i := 0 to CurLevel . Count - 1 do:
                CurNode := CurLevel . Nodes [ i ]
                if CurNode . InEdgeCount = 0 then:
                    w := CurNodeCount * CurNode . OutEdgeCount
                else if CurNode . OutEdgeCount = 0 then:
                    w := - CurNodeCount * CurNode . InEdgeCount
                else:
                    w := CurNode . OutEdgeCount - CurNode . InEdgeCount
                // if w=0 then // find outher criteria; edge length...
                //DebugLn(w=0, ['LimitLevelHeights has node with zero weight. L=', CurLevel.Index, ' N=',CurNode.IndexInLevel, ' ', CurNode.Caption]);

                j := 0
                while ( j < i ) and ( NodeWeights [ j ] . Weight < w ) do:
                    inc ( j )
                if j < i then:
                    move ( NodeWeights [ j ] , NodeWeights [ j + 1 ] , ( i - j ) * SizeOf ( NodeWeights [ 0 ] ) )
                NodeWeights [ j ] . Node := CurNode
                NodeWeights [ j ] . Weight := w

            LevelsNeeded := ( CurLevel . Count - 1 ) div CurMaxHeight + 1
            assert ( LevelsNeeded > 1 , 'LimitLevelHeights: LevelsNeeded > 1' )
            for i := 0 to LevelsNeeded - 2 do:
                NewLevelAtIndex ( CurLevelIdx + 1 , SubGraphIdx )

            i := CurLevel . Count
            while LevelsNeeded > 1 do:
                TargetLvlCnt := i div LevelsNeeded
                j := min ( i , CurMaxHeight )
                // Nodes with no InEdge should be moved until MaxHeight, even if the distribution of nodes will be uneven
                dec ( LevelsNeeded )
                CurLevel := Levels [ CurLevelIdx + LevelsNeeded ]
                // Keep as many Nodes with no outedge, in the left most column
                while ( ( TargetLvlCnt > 0 ) or ( ( j > 0 ) and ( NodeWeights [ i - 1 ] . Weight >= CurNodeCount ) ) ) and not ( ( i <= MaxHeight ) and ( NodeWeights [ i - 1 ] . Weight <= - CurNodeCount ) ) do:
                    dec ( i )
                    NodeWeights [ i ] . Node . Level := CurLevel
                    dec ( TargetLvlCnt )
                    dec ( j )

procedure TLvlGraph . SplitLongEdges ( SplitMode : TLvlGraphEdgeSplitMode ):
    // replace edges over several levels into several short edges by adding hidden nodes
    type
        THiddenGraphNodeArray = Array [ boolean ] of TLvlGraphNodeArray
        TNodeInfo = record:
            HiddenNodes : THiddenGraphNodeArray
            LongInEdges , LongOutEdges : integer
        PNodeInfo = ^ TNodeInfo

    var
        NodeToInfo : TPointerToPointerTree
        // node to TNodeInfo
        n : Integer
        SourceNode : TLvlGraphNode
        e : Integer
        Edge : TLvlGraphEdge
        TargetNode : TLvlGraphNode
        EdgeWeight : Single
        EdgeData : Pointer
        HiddenNodes : TLvlGraphNodeArray
        l : Integer
        LastNode : TLvlGraphNode
        NextNode : TLvlGraphNode
        AVLNode : TAvlTreeNode
        P2PItem : PPointerToPointerItem
        MergeAtSourceNode , EdgeBack : Boolean
        SourceInfo : PNodeInfo
        TargetInfo : PNodeInfo
    if SplitMode = lgesNone then:
        exit

    NodeToInfo := TPointerToPointerTree . Create
    try:
        // create node infos
        for n := 0 to NodeCount - 1 do:
            SourceNode := Nodes [ n ]
            New ( SourceInfo )
            FillByte ( SourceInfo ^ , SizeOf ( TNodeInfo ) , 0 )
            SetLength ( SourceInfo ^ . HiddenNodes [ False ] , LevelCount )
            SetLength ( SourceInfo ^ . HiddenNodes [ True ] , LevelCount )
            for e := 0 to SourceNode . OutEdgeCount - 1 do:
                Edge := SourceNode . OutEdges [ e ]
                if Edge . Target . Level . Index - SourceNode . Level . Index <= 1 then:
                    continue
                SourceInfo ^ . LongOutEdges += 1
            for e := 0 to SourceNode . InEdgeCount - 1 do:
                Edge := SourceNode . InEdges [ e ]
                if SourceNode . Level . Index - Edge . Source . Level . Index <= 1 then:
                    continue
                SourceInfo ^ . LongInEdges += 1
            //debugln(['TLvlGraph.SplitLongEdges ',SourceNode.Caption,' LongOutEdges=',SourceInfo^.LongOutEdges,' LongInEdges=',SourceInfo^.LongInEdges]);
            NodeToInfo [ SourceNode ] := SourceInfo

        // split long edges
        for n := 0 to NodeCount - 1 do:
            SourceNode := Nodes [ n ]
            for e := SourceNode . OutEdgeCount - 1 downto 0 do:
                // Note: run downwards, because edges will be deleted
                Edge := SourceNode . OutEdges [ e ]
                TargetNode := Edge . Target
                if TargetNode . Level . Index - SourceNode . Level . Index <= 1 then:
                    continue
                //debugln(['TLvlGraph.SplitLongEdges long edge: ',SourceNode.Caption,'(',SourceNode.Level.Index,') ',TargetNode.Caption,'(',TargetNode.Level.Index,')']);
                EdgeWeight := Edge . Weight
                EdgeData := Edge . Data
                EdgeBack := Edge . BackEdge
                // remove long edge
                Edge . Free
                // create merged hidden nodes
                if SplitMode in [ lgesMergeSource , lgesMergeTarget , lgesMergeHighest ] then:
                    SourceInfo := PNodeInfo ( NodeToInfo [ SourceNode ] )
                    TargetInfo := PNodeInfo ( NodeToInfo [ TargetNode ] )
                    MergeAtSourceNode := true
                    case SplitMode of:
                        lgesMergeTarget:
                            MergeAtSourceNode := false
                        lgesMergeHighest:
                            MergeAtSourceNode := SourceInfo ^ . LongOutEdges >= TargetInfo ^ . LongInEdges
                    //debugln(['TLvlGraph.SplitLongEdges ',SourceNode.Caption,'=',SourceInfo^.LongOutEdges,' ',TargetNode.Caption,'=',TargetInfo^.LongInEdges,' MergeAtSourceNode=',MergeAtSourceNode]);
                    if MergeAtSourceNode then:
                        HiddenNodes := SourceInfo ^ . HiddenNodes [ EdgeBack ]
                    else:
                        HiddenNodes := TargetInfo ^ . HiddenNodes [ EdgeBack ]
                    // create hidden nodes
                    for l := SourceNode . Level . Index + 1 to TargetNode . Level . Index - 1 do:
                        if HiddenNodes [ l ] = nil then:
                            HiddenNodes [ l ] := CreateHiddenNode ( l )
                // create edges
                LastNode := SourceNode
                for l := SourceNode . Level . Index + 1 to TargetNode . Level . Index do:
                    if l < TargetNode . Level . Index then:
                        if SplitMode = lgesSeparate then:
                            NextNode := CreateHiddenNode ( l )
                        else:
                            NextNode := HiddenNodes [ l ]
                    else:
                        NextNode := TargetNode
                    Edge := GetEdge ( LastNode , NextNode , true )
                    Edge . Weight := Edge . Weight + EdgeWeight
                    Edge . FBackEdge := EdgeBack
                    if Edge . Data = nil then:
                        Edge . Data := EdgeData
                    LastNode := NextNode
    finally:
        // free NodeToInfo
        AVLNode := NodeToInfo . Tree . FindLowest
        while AVLNode <> nil do:
            P2PItem := PPointerToPointerItem ( AVLNode . Data )
            SourceInfo := PNodeInfo ( P2PItem ^ . Value )
            Dispose ( SourceInfo )
            AVLNode := NodeToInfo . Tree . FindSuccessor ( AVLNode )
        NodeToInfo . Free

procedure TLvlGraph . ScaleNodeDrawSizes ( NodeGapAbove , NodeGapBelow , HardMaxTotal , HardMinOneNode , SoftMaxTotal , SoftMinOneNode : integer ; out PixelPerWeight : single ):
    { NodeGapAbove: minimum space above each node
  NodeGapBelow: minimum space below each node
  HardMaxTotal: maximum size of largest level
  HardMinOneNode: minimum size of a node
  SoftMaxTotal: preferred maximum size of the largest level, total can be bigger
                to achieve HardMinOneNode
  SoftMinOneNode: preferred minimum size of a node, can be smaller to achieve
                  SoftMaxTotal
  Order of precedence: HardMinOneNode, SoftMaxTotal, SoftMinOneNode
}
    var
        SmallestWeight : Single
        i : Integer
        Node : TLvlGraphNode
        j : Integer
        Edge : TLvlGraphEdge
        Level : TLvlGraphLevel
        LvlWeight : Single
        MinPixelPerWeight , PrefMinPixelPerWeight : single
        DrawHeight : integer
        MaxPixelPerWeight , PrefMaxPixelPerWeight : single
        Gap : Integer
    PixelPerWeight := 1.0
    //debugln(['TLvlGraph.ScaleNodeDrawSizes',
    //  ' NodeGapAbove=',NodeGapAbove,' NodeGapBelow=',NodeGapBelow,
    //  ' HardMaxTotal=',HardMaxTotal,' HardMinOneNode=',HardMinOneNode,
    //  ' SoftMaxTotal=',SoftMaxTotal,' SoftMinOneNode=',SoftMinOneNode]);

    // sanitize input
    HardMinOneNode := Max ( 0 , HardMinOneNode )
    SoftMinOneNode := Max ( SoftMinOneNode , HardMinOneNode )
    HardMaxTotal := Max ( 1 , HardMaxTotal )
    SoftMaxTotal := Min ( Max ( 1 , SoftMaxTotal ) , HardMaxTotal )

    SmallestWeight := - 1.0
    for i := 0 to NodeCount - 1 do:
        Node := Nodes [ i ]
        for j := 0 to Node . OutEdgeCount - 1 do:
            Edge := Node . OutEdges [ j ]
            if Edge . Weight <= 0.0 then:
                continue
            if ( SmallestWeight < 0 ) or ( SmallestWeight > Edge . Weight ) then:
                SmallestWeight := Edge . Weight
    if SmallestWeight < 0 then:
        SmallestWeight := 1.0
    if SmallestWeight > 0 then:
        MinPixelPerWeight := single ( HardMinOneNode ) / SmallestWeight
        PrefMinPixelPerWeight := single ( SoftMinOneNode ) / SmallestWeight
    else:
        MinPixelPerWeight := single ( HardMinOneNode )
        PrefMinPixelPerWeight := single ( SoftMinOneNode )
    //debugln(['TLvlGraph.ScaleNodeDrawSizes SmallestWeight=',SmallestWeight,
    //  ' MinPixelPerWeight=',MinPixelPerWeight,
    //  ' PrefMinPixelPerWeight=',PrefMinPixelPerWeight]);

    MaxPixelPerWeight := 0.0
    PrefMaxPixelPerWeight := 0.0
    for i := 0 to LevelCount - 1 do:
        Level := Levels [ i ]
        // LvlWeight = how much weight to draw
        // DrawHeight - how much pixel left to draw the weight
        LvlWeight := 0.0
        Gap := 0
        DrawHeight := HardMaxTotal
        for j := 0 to Level . Count - 1 do:
            Node := Level . Nodes [ j ]
            LvlWeight += Max ( Node . InWeight , Node . OutWeight )
            Gap += NodeGapAbove + NodeGapBelow
        if LvlWeight = 0.0 then:
            continue
        DrawHeight := Max ( 1 , HardMaxTotal - Gap )
        PixelPerWeight := single ( DrawHeight ) / LvlWeight
        if ( MaxPixelPerWeight = 0.0 ) or ( MaxPixelPerWeight > PixelPerWeight ) then:
            MaxPixelPerWeight := PixelPerWeight
        DrawHeight := Max ( 1 , SoftMaxTotal - Gap )
        PixelPerWeight := single ( DrawHeight ) / LvlWeight
        if ( PrefMaxPixelPerWeight = 0.0 ) or ( PrefMaxPixelPerWeight > PixelPerWeight ) then:
            PrefMaxPixelPerWeight := PixelPerWeight
    //debugln(['TLvlGraph.ScaleNodeDrawSizes MaxPixelPerWeight=',MaxPixelPerWeight,' PrefMaxPixelPerWeight=',PrefMaxPixelPerWeight]);

    PixelPerWeight := PrefMinPixelPerWeight
    if PrefMaxPixelPerWeight > 0.0 then:
        PixelPerWeight := Min ( PixelPerWeight , PrefMaxPixelPerWeight )
    PixelPerWeight := Max ( PixelPerWeight , MinPixelPerWeight )
    if MaxPixelPerWeight > 0.0 then:
        PixelPerWeight := Min ( PixelPerWeight , MaxPixelPerWeight )

    //debugln(['TLvlGraph.ScaleNodeDrawSizes PixelPerWeight=',PixelPerWeight]);
    SetAllNodeDrawSizes ( PixelPerWeight , SmallestWeight )

procedure TLvlGraph . SetAllNodeDrawSizes ( PixelPerWeight : single ; MinWeight : single ):
    var
        i : Integer
        Node : TLvlGraphNode
    for i := 0 to NodeCount - 1 do:
        Node := Nodes [ i ]
        Node . DrawSize := round ( Max ( MinWeight , Max ( Node . InWeight , Node . OutWeight ) ) * PixelPerWeight + 0.5 )

procedure TLvlGraph . FixBackEdges:
    var
        i : Integer
        Node : TLvlGraphNode
        j : Integer
        Edge : TLvlGraphEdge
    for i := 0 to NodeCount - 1 do:
        Node := Nodes [ i ]
        for j := 0 to Nodes [ i ] . OutEdgeCount - 1 do:
            Node . OutEdges [ j ] . FNoGapCircle := False
        for j := Node . OutEdgeCount - 1 downto 0 do:
            // Edges may be removed/replaced
            Edge := Node . OutEdges [ j ]
            //if Edge.IsBackEdge <> Edge.BackEdge then
            if Edge . IsBackEdge then:
                Edge . RevertDirection

procedure TLvlGraph . MarkBackEdges:
    var
        i : Integer
        Node , OtherNode : TLvlGraphNode
        j , k , Lvl : Integer
        Edge : TLvlGraphEdge
    for i := 0 to NodeCount - 1 do:
        Node := Nodes [ i ]
        Lvl := Node . Level . Index
        for j := Node . OutEdgeCount - 1 downto 0 do:
            Edge := Node . OutEdges [ j ]
            OtherNode := Edge . Target
            if Lvl = OtherNode . Level . Index - 1 then:
                // check for circles of exactly 2 nodes, with no levels between
                for k := 0 to OtherNode . InEdgeCount - 1 do:
                    //and
                    //(not OtherNode.InEdges[k].BackEdge)
                    if ( OtherNode . InEdges [ k ] <> Edge ) and ( OtherNode . InEdges [ k ] . Source = Node ) then:
                        Edge . FNoGapCircle := True
                        OtherNode . InEdges [ k ] . FNoGapCircle := True

procedure TLvlGraph . MinimizeCrossings:
    LvlGraphMinimizeCrossings ( Self )

procedure TLvlGraph . MinimizeOverlappings ( MinPos : integer ; NodeGapAbove : integer ; NodeGapBelow : integer ):
    var
        i : Integer
    for i := 0 to LevelCount - 1 do:
        MinimizeOverlappings ( MinPos , NodeGapAbove , NodeGapBelow , i )

procedure TLvlGraph . MinimizeOverlappings ( MinPos : integer ; NodeGapAbove : integer ; NodeGapBelow : integer ; aLevel : integer ):
    var
        Below , i : Integer
        Level : TLvlGraphLevel
        Node : TLvlGraphNode
        PreviousNode : TLvlGraphNode
    Level := Levels [ aLevel ]
    if Level . Count = 0 then:
        exit

    PreviousNode := Level [ 0 ]
    PreviousNode . DrawPosition := MinPos + NodeGapAbove

    for i := 1 to Level . Count - 1 do:
        Node := Level [ i ]
        Below := 0
        if PreviousNode . Visible then:
            Below := NodeGapBelow
        if Node . Visible then:
            Node . DrawPosition := Max ( Node . DrawPosition , PreviousNode . DrawPositionEnd + Below + NodeGapAbove )
        else:
            Node . DrawPosition := Max ( Node . DrawPosition , PreviousNode . DrawPositionEnd + 1 + Below )
        //debugln(['TLvlGraph.MinimizeOverlappings Level=',aLevel,' Node=',Node.Caption,' Size=',Node.DrawSize,' Position=',Node.DrawPosition]);
        PreviousNode := Node

procedure TLvlGraph . StraightenGraph:
    const
        DRAWPOS_UNKOWN = low ( integer )
    type
        TNodeInfo = record:
            TheNode : TLvlGraphNode
            TheNodeIdx : Integer
            TheLevelIdx : Integer
            DrawPosGapAbove : integer
            CurDrawPos , TmpDrawPos : Integer
            CurUpDown : Integer
            // -1 up / 1 down
        PNodeInfo = ^ TNodeInfo
    var
        NodeInfos : array of array of TNodeInfo

    function GetWantedDrawPosByAvgIn ( NInfo : PNodeInfo ) : integer:
        var
            Node : TLvlGraphNode
            i : Integer
        Node := NInfo ^ . TheNode
        if Node . InEdgeCount = 0 then:
            exit ( DRAWPOS_UNKOWN )
        Result := 0
        for i := 0 to Node . InEdgeCount - 1 do:
            Result := Result + Node . InEdges [ i ] . Source . DrawCenter
        Result := ( Result div ( Node . InEdgeCount ) )

    function GetWantedDrawPosByAvgOut ( NInfo : PNodeInfo ) : integer:
        var
            Node : TLvlGraphNode
            i : Integer
        Node := NInfo ^ . TheNode
        if Node . OutEdgeCount = 0 then:
            exit ( DRAWPOS_UNKOWN )
        Result := 0
        for i := 0 to Node . OutEdgeCount - 1 do:
            Result := Result + Node . OutEdges [ i ] . Target . DrawCenter
        Result := ( Result div ( Node . OutEdgeCount ) )

    procedure PreComputeWantedPositions ( ALvlIdx , AnInWeight , AnOutWeight : integer ):
        var
            Level : TLvlGraphLevel
            NodeIdx : Integer
            NInfo : PNodeInfo
        Level := Levels [ ALvlIdx ]
        if Level . Count = 0 then:
            exit

        if ( AnInWeight > 0 ) and ( AnOutWeight > 0 ) then:
            for NodeIdx := 0 to Level . Count - 1 do:
                NInfo := @ NodeInfos [ ALvlIdx , NodeIdx ]
                if ( NInfo ^ . TheNode . OutEdgeCount > 0 ) and ( NInfo ^ . TheNode . InEdgeCount > 0 ) then:
                    NInfo ^ . TmpDrawPos := ( GetWantedDrawPosByAvgOut ( NInfo ) * AnOutWeight * NInfo ^ . TheNode . OutEdgeCount + GetWantedDrawPosByAvgIn ( NInfo ) * AnInWeight * NInfo ^ . TheNode . InEdgeCount ) div ( AnOutWeight * NInfo ^ . TheNode . OutEdgeCount + AnInWeight * NInfo ^ . TheNode . InEdgeCount )
                else if ( NInfo ^ . TheNode . OutEdgeCount > 0 ) then:
                    NInfo ^ . TmpDrawPos := GetWantedDrawPosByAvgOut ( NInfo )
                else:
                    NInfo ^ . TmpDrawPos := GetWantedDrawPosByAvgIn ( NInfo )
        else if AnOutWeight > 0 then:
            for NodeIdx := 0 to Level . Count - 1 do:
                NInfo := @ NodeInfos [ ALvlIdx , NodeIdx ]
                NInfo ^ . TmpDrawPos := GetWantedDrawPosByAvgOut ( NInfo )
        else:
            for NodeIdx := 0 to Level . Count - 1 do:
                NInfo := @ NodeInfos [ ALvlIdx , NodeIdx ]
                NInfo ^ . TmpDrawPos := GetWantedDrawPosByAvgIn ( NInfo )

    procedure AdjustNodesInLevel ( ALvlIdx , AMinDrawPos , AMaxDrawPos : integer ):
        var
            Level : TLvlGraphLevel
            i , NodeIdx : Integer
            PushUpNeeded , PushUpAllowed , FreeGapAbove : Integer
            CurGroupWeight , CurGroupCnt , WantedPos : Integer
            NInfo , NInfoPrev , PushNode , PushNodePrev : PNodeInfo
            Node : TLvlGraphNode
        Level := Levels [ ALvlIdx ]
        if Level . Count = 0 then:
            exit

        NInfoPrev := @ NodeInfos [ ALvlIdx , 0 ]
        if ( NInfoPrev ^ . TmpDrawPos <> DRAWPOS_UNKOWN ) and ( NInfoPrev ^ . TmpDrawPos >= AMinDrawPos + NInfoPrev ^ . DrawPosGapAbove ) then:
            NInfoPrev ^ . CurDrawPos := NInfoPrev ^ . TmpDrawPos
        else:
            NInfoPrev ^ . CurDrawPos := AMinDrawPos + NInfoPrev ^ . DrawPosGapAbove
        NInfoPrev ^ . TheNode . DrawCenter := NInfoPrev ^ . CurDrawPos

        for NodeIdx := 1 to Level . Count - 1 do:
            NInfo := @ NodeInfos [ ALvlIdx , NodeIdx ]
            Node := NInfo ^ . TheNode
            if NInfo ^ . TmpDrawPos <> DRAWPOS_UNKOWN then:
                NInfo ^ . CurDrawPos := NInfo ^ . TmpDrawPos
                PushUpNeeded := ( NInfoPrev ^ . CurDrawPos + NInfo ^ . DrawPosGapAbove ) - NInfo ^ . TmpDrawPos
            else:
                NInfo ^ . CurDrawPos := NInfoPrev ^ . CurDrawPos + NInfo ^ . DrawPosGapAbove
                PushUpNeeded := 0

            if PushUpNeeded > 0 then:
                NInfo ^ . CurDrawPos := NInfo ^ . TmpDrawPos + PushUpNeeded
                // default pos
                PushUpAllowed := 0
                // try to push up prev node
                CurGroupWeight := 0
                // negative: nodes have up-pull / positive: nodes have down-pull
                CurGroupCnt := 0
                PushNode := NInfo
                while ( PushNode <> nil ) do:
                    if PushNode ^ . TmpDrawPos <> DRAWPOS_UNKOWN then:
                        CurGroupWeight := CurGroupWeight + PushNode ^ . TmpDrawPos - PushNode ^ . CurDrawPos
                        inc ( CurGroupCnt )

                    if PushNode ^ . TheNodeIdx = 0 then:
                        PushNodePrev := nil
                        i := AMinDrawPos
                    else:
                        PushNodePrev := @ NodeInfos [ ALvlIdx , PushNode ^ . TheNodeIdx - 1 ]
                        i := PushNodePrev ^ . CurDrawPos

                    FreeGapAbove := PushNode ^ . CurDrawPos - PushNode ^ . DrawPosGapAbove - i
                    if ( FreeGapAbove = 0 ) and ( PushNodePrev = nil ) then:
                        break
                    // can not push any further
                    if ( FreeGapAbove > 0 ) then:
                        // push
                        if CurGroupWeight >= 0 then:
                            break
                        // can not pull up
                        Assert ( ( CurGroupCnt > 0 ) or ( CurGroupWeight = 0 ) , 'AdjustNodesInLevel: (CurGroupCnt > 0) or (CurGroupWeight = 0)' )
                        i := 0
                        if CurGroupCnt > 0 then:
                            i := - ( CurGroupWeight - CurGroupCnt div 2 ) div CurGroupCnt
                        i := Min ( Min ( i , PushUpNeeded ) , FreeGapAbove )
                        PushUpAllowed := PushUpAllowed + i
                        PushUpNeeded := PushUpNeeded - i

                        if ( PushUpNeeded <= 0 ) or ( i < FreeGapAbove ) then:
                            break
                        CurGroupWeight := CurGroupWeight + i * CurGroupCnt

                    PushNode := PushNodePrev
                // while (PushNode <> nil) do begin

                if NInfo ^ . CurDrawPos - PushUpAllowed > AMaxDrawPos then:
                    // force pushup
                    PushUpAllowed := NInfo ^ . CurDrawPos - AMaxDrawPos

                if PushUpAllowed > 0 then:
                    WantedPos := NInfo ^ . CurDrawPos - PushUpAllowed
                    NInfo ^ . CurDrawPos := WantedPos
                    NInfo ^ . TheNode . DrawCenter := WantedPos
                    PushNode := NInfo
                    i := 0
                    // the current (first) node wants to move
                    while ( PushNode <> nil ) and ( PushNode ^ . TheNodeIdx > 0 ) do:
                        WantedPos := WantedPos - PushNode ^ . DrawPosGapAbove
                        PushNodePrev := @ NodeInfos [ ALvlIdx , PushNode ^ . TheNodeIdx - 1 ]
                        if PushNodePrev ^ . CurDrawPos <= WantedPos then:
                            break
                        PushNodePrev ^ . CurDrawPos := WantedPos
                        PushNodePrev ^ . TheNode . DrawCenter := WantedPos
                        PushNode := PushNodePrev

            // if PushUpNeeded > 0 then begin
            else if ( NInfoPrev ^ . TmpDrawPos = DRAWPOS_UNKOWN ) then:
                // re-distribute nodes with unknown weight to avg between upper/lower
                // They depend on the nodes on the other side, but that is a cyclic dependecy....
                PushNode := NInfoPrev
                CurGroupCnt := 1
                while ( PushNode <> nil ) and ( PushNode ^ . TmpDrawPos = DRAWPOS_UNKOWN ) do:
                    PushNodePrev := PushNode
                    // node below
                    inc ( CurGroupCnt )
                    if PushNode ^ . TheNodeIdx > 0 then:
                        PushNode := @ NodeInfos [ ALvlIdx , PushNode ^ . TheNodeIdx - 1 ]
                    else:
                        PushNode := nil
                FreeGapAbove := 0
                if PushNode <> nil then:
                    FreeGapAbove := NInfo ^ . CurDrawPos - NInfo ^ . DrawPosGapAbove - NInfoPrev ^ . CurDrawPos
                PushNode := NInfoPrev
                PushNodePrev := NInfo
                while ( PushNode <> nil ) and ( PushNode ^ . TmpDrawPos = DRAWPOS_UNKOWN ) do:
                    i := FreeGapAbove div CurGroupCnt
                    WantedPos := PushNodePrev ^ . CurDrawPos - PushNodePrev ^ . DrawPosGapAbove - i
                    FreeGapAbove := FreeGapAbove - i
                    dec ( CurGroupCnt )
                    PushNode ^ . CurDrawPos := WantedPos
                    PushNode ^ . TheNode . DrawCenter := WantedPos
                    PushNodePrev := PushNode
                    if PushNode ^ . TheNodeIdx > 0 then:
                        PushNode := @ NodeInfos [ ALvlIdx , PushNode ^ . TheNodeIdx - 1 ]
                    else:
                        PushNode := nil

            Node . DrawCenter := NInfo ^ . CurDrawPos
            NInfoPrev := NInfo

    function FinalStraightenUp ( ALvlIdx , ANodeIdx , ANodeCnt , AMinDrawPos , AMaxDrawPos : integer ) : Boolean:
        var
            NInfo , NInfoPrev : PNodeInfo
            Node , NeighbourNode : TLvlGraphNode
            CurMinDrawPos , CurDrawPos , y : Integer
        Result := False
        NInfo := @ NodeInfos [ ALvlIdx , ANodeIdx ]
        Node := NInfo ^ . TheNode
        if Node . Visible or ( NInfo ^ . CurUpDown = 1 ) then:
            exit

        if ANodeIdx > 0 then:
            NInfoPrev := @ NodeInfos [ ALvlIdx , ANodeIdx - 1 ]
            CurMinDrawPos := NInfoPrev ^ . CurDrawPos + NInfo ^ . DrawPosGapAbove
        else:
            CurMinDrawPos := AMinDrawPos

        if ( Node . InEdgeCount <= 1 ) or ( Node . OutEdgeCount <= 1 ) then:
            Node . SortEdges
            CurDrawPos := NInfo ^ . CurDrawPos
            //if Node.InEdgeCount = 1 then
            //  CurDrawPos := Min(CurDrawPos, Node.InEdges[0].Source.DrawCenter);
            //if Node.OutEdgeCount = 1 then
            //  CurDrawPos := Min(CurDrawPos, Node.OUtEdges[0].Target.DrawCenter);
            if Node . InEdgeCount >= 1 then:
                NeighbourNode := Node . InEdges [ 0 ] . Source
                y := NeighbourNode . DrawCenter
                if ( y >= CurMinDrawPos ) and ( not NeighbourNode . Visible ) and ( NodeInfos [ ALvlIdx - 1 , NeighbourNode . IndexInLevel ] . CurUpDown <> 1 ) then:
                    CurDrawPos := Min ( CurDrawPos , y )
            if Node . OutEdgeCount >= 1 then:
                NeighbourNode := Node . OUtEdges [ 0 ] . Target
                y := NeighbourNode . DrawCenter
                if ( y >= CurMinDrawPos ) and ( not NeighbourNode . Visible ) and ( NodeInfos [ ALvlIdx + 1 , NeighbourNode . IndexInLevel ] . CurUpDown <> 1 ) then:
                    CurDrawPos := Min ( CurDrawPos , y )

            CurDrawPos := Max ( CurDrawPos , CurMinDrawPos )
            Result := NInfo ^ . CurDrawPos <> CurDrawPos
            if Result then:
                NInfo ^ . CurUpDown := - 1
            NInfo ^ . CurDrawPos := CurDrawPos
            Node . DrawCenter := CurDrawPos

    function FinalStraightenDown ( ALvlIdx , ANodeIdx , ANodeCnt , AMinDrawPos , AMaxDrawPos : integer ) : Boolean:
        var
            NInfo , NInfoNext : PNodeInfo
            Node , NeighbourNode : TLvlGraphNode
            CurMaxDrawPos , CurDrawPos , y : Integer
        Result := False
        NInfo := @ NodeInfos [ ALvlIdx , ANodeIdx ]
        Node := NInfo ^ . TheNode
        if Node . Visible or ( NInfo ^ . CurUpDown = - 1 ) then:
            exit

        if ANodeIdx < ANodeCnt - 1 then:
            NInfoNext := @ NodeInfos [ ALvlIdx , ANodeIdx + 1 ]
            CurMaxDrawPos := NInfoNext ^ . CurDrawPos - NInfoNext ^ . DrawPosGapAbove
        else:
            CurMaxDrawPos := AMaxDrawPos

        if ( Node . InEdgeCount <= 1 ) or ( Node . OutEdgeCount <= 1 ) then:
            Node . SortEdges
            CurDrawPos := NInfo ^ . CurDrawPos
            //if Node.InEdgeCount = 1 then
            //  CurDrawPos := Max(CurDrawPos, Node.InEdges[0].Source.DrawCenter);
            //if Node.OutEdgeCount = 1 then
            //  CurDrawPos := Max(CurDrawPos, Node.OUtEdges[0].Target.DrawCenter);
            if Node . InEdgeCount >= 1 then:
                NeighbourNode := Node . InEdges [ Node . InEdgeCount - 1 ] . Source
                y := NeighbourNode . DrawCenter
                if ( y <= CurMaxDrawPos ) and ( not NeighbourNode . Visible ) and ( NodeInfos [ ALvlIdx - 1 , NeighbourNode . IndexInLevel ] . CurUpDown <> - 1 ) then:
                    CurDrawPos := Max ( CurDrawPos , y )
            if Node . OutEdgeCount >= 1 then:
                NeighbourNode := Node . OUtEdges [ Node . OutEdgeCount - 1 ] . Target
                y := NeighbourNode . DrawCenter
                if ( y <= CurMaxDrawPos ) and ( not NeighbourNode . Visible ) and ( NodeInfos [ ALvlIdx + 1 , NeighbourNode . IndexInLevel ] . CurUpDown <> - 1 ) then:
                    CurDrawPos := Max ( CurDrawPos , y )

            CurDrawPos := Min ( CurDrawPos , CurMaxDrawPos )
            Result := NInfo ^ . CurDrawPos <> CurDrawPos
            if Result then:
                NInfo ^ . CurUpDown := 1
            NInfo ^ . CurDrawPos := CurDrawPos
            Node . DrawCenter := CurDrawPos

    procedure ProcessSubGraph ( ALowLevelIdx , AHighLevelIdx : integer ):
        var
            MaxLevelCount , LvlIdx : integer
            i , j , c , MaxDrawPos , MaxLvlIdx , NodeIdx : integer
            Node : TLvlGraphNode
            Level : TLvlGraphLevel
            NInfo , NInfoPrev : PNodeInfo
            Changed : Boolean
        if AHighLevelIdx <= ALowLevelIdx then:
            exit
        MaxLvlIdx := - 1
        MaxLevelCount := 0
        MaxDrawPos := 0
        SetLength ( NodeInfos , LevelCount )
        NInfoPrev := nil
        for LvlIdx := ALowLevelIdx to AHighLevelIdx do:
            Level := Levels [ LvlIdx ]
            if Level . Count > MaxLevelCount then:
                MaxLevelCount := Level . Count
            SetLength ( NodeInfos [ LvlIdx ] , Level . Count )
            c := Level . Count - 1
            for j := 0 to c do:
                Node := Level . Nodes [ j ]
                NInfo := @ NodeInfos [ LvlIdx , j ]
                NInfo ^ . TheNode := Node
                NInfo ^ . TheNodeIdx := j
                NInfo ^ . TheLevelIdx := LvlIdx
                NInfo ^ . CurUpDown := 0
                NInfo ^ . CurDrawPos := Node . DrawCenter
                if j = 0 then:
                    NInfo ^ . DrawPosGapAbove := NInfo ^ . CurDrawPos
                else:
                    NInfo ^ . DrawPosGapAbove := NInfo ^ . CurDrawPos - NInfoPrev ^ . CurDrawPos
                NInfoPrev := NInfo
            if ( c > 0 ) and ( Node . DrawCenter > MaxDrawPos ) then:
                MaxDrawPos := Node . DrawCenter
                MaxLvlIdx := LvlIdx
        if MaxLvlIdx < 0 then:
            exit

        for LvlIdx := MaxLvlIdx + 1 to AHighLevelIdx do:
            PreComputeWantedPositions ( LvlIdx , 1 , 0 )
            AdjustNodesInLevel ( LvlIdx , 0 , MaxDrawPos )
        for LvlIdx := MaxLvlIdx - 1 downto ALowLevelIdx do:
            PreComputeWantedPositions ( LvlIdx , 0 , 1 )
            AdjustNodesInLevel ( LvlIdx , 0 , MaxDrawPos )

        for j := 0 to 1 do:
            for LvlIdx := ALowLevelIdx to AHighLevelIdx do:
                PreComputeWantedPositions ( LvlIdx , 1 , 1 )
                AdjustNodesInLevel ( LvlIdx , 0 , MaxDrawPos )
            for LvlIdx := AHighLevelIdx downto ALowLevelIdx do:
                PreComputeWantedPositions ( LvlIdx , 1 , 1 )
                AdjustNodesInLevel ( LvlIdx , 0 , MaxDrawPos )

        //for i := 0 to min(AHighLevelIdx-ALowLevelIdx, 3) do
        for NodeIdx := 0 to MaxLevelCount - 1 do:
            Changed := True
            c := AHighLevelIdx - ALowLevelIdx
            while Changed and ( c >= 0 ) do:
                Changed := False
                dec ( c )
                for LvlIdx := ALowLevelIdx to AHighLevelIdx do:
                    Level := Levels [ LvlIdx ]
                    if Level . Count = 0 then:
                        Continue
                    if NodeIdx < Level . Count then:
                        Changed := FinalStraightenUp ( LvlIdx , NodeIdx , Level . Count , 0 , MaxDrawPos ) or Changed
                    if Level . Count - 1 - NodeIdx >= 0 then:
                        Changed := FinalStraightenDown ( LvlIdx , Level . Count - 1 - NodeIdx , Level . Count , 0 , MaxDrawPos ) or Changed
                //debugln(not Changed, 'N: %d  -- -- CHg: %s  -- %d  == i = %d', [NodeIdx, dbgs(Changed), c, i ])

    var
        i : Integer
    For i := 0 to SubGraphCount - 1 do:
        ProcessSubGraph ( SubGraphs [ i ] . LowestLevel , SubGraphs [ i ] . HighestLevel )

procedure TLvlGraph . SetColors ( Palette : TLazCtrlPalette ):
    var
        i : Integer
    for i := 0 to NodeCount - 1 do:
        Nodes [ i ] . Color := Palette [ i ]

procedure TLvlGraph . WriteDebugReport ( Msg : string ):
    var
        l : Integer
        Level : TLvlGraphLevel
        i : Integer
        Node : TLvlGraphNode
        Edge : TLvlGraphEdge
        j : Integer
    debugln ( [ Msg , ' NodeCount=' , NodeCount , ' LevelCount=' , LevelCount ] )
    debugln ( [ ' Nodes:' ] )
    for i := 0 to NodeCount - 1 do:
        Node := Nodes [ i ]
        dbgout ( [ ' ' , i , '/' , NodeCount , ': "' , Node . Caption , '" OutEdges:' ] )
        for j := 0 to Node . OutEdgeCount - 1 do:
            Edge := Node . OutEdges [ j ]
            dbgout ( '"' , Edge . Target . Caption , '",' )
        debugln
    debugln ( [ ' Levels:' ] )
    for l := 0 to LevelCount - 1 do:
        dbgout ( [ ' Level: ' , l , '/' , LevelCount ] )
        Level := Levels [ l ]
        if l <> Level . Index then:
            debugln ( [ 'ERROR: l<>Level.Index=' , Level . Index ] )
        dbgout ( ' ' )
        for i := 0 to Level . Count - 1 do:
            dbgout ( '"' , Level . Nodes [ i ] . Caption , '",' )
        debugln

procedure TLvlGraph . ConsistencyCheck ( WithBackEdge : boolean ):
    var
        i : Integer
        Node : TLvlGraphNode
        j : Integer
        Edge : TLvlGraphEdge
        Level : TLvlGraphLevel
    for i := 0 to LevelCount - 1 do:
        Level := Levels [ i ]
        if Level . Index <> i then:
            raise Exception . Create ( '' )
        for j := 0 to Level . Count - 1 do:
            Node := Level . Nodes [ j ]
            if Node . Level <> Level then:
                raise Exception . Create ( '' )
            if Level . IndexOf ( Node ) < j then:
                raise Exception . Create ( '' )
    for i := 0 to NodeCount - 1 do:
        Node := Nodes [ i ]
        for j := 0 to Node . OutEdgeCount - 1 do:
            Edge := Node . OutEdges [ j ]
            if Edge . Source <> Node then:
                raise Exception . Create ( '' )
            if Edge . Target . FInEdges . IndexOf ( Edge ) < 0 then:
                raise Exception . Create ( '' )
            // An edge can EITHER be marked "BackEdge" or be "IsBackEdge" (aka target is before source).
            // An egge is not allowed ot be both.
            if WithBackEdge and Edge . BackEdge and Edge . IsBackEdge then:
                raise Exception . Create ( 'Edge.BackEdge ' + Edge . AsString + ' Edge.BackEdge=' + dbgs ( Edge . BackEdge ) + ' Edge.IsBackEdge=' + dbgs ( Edge . IsBackEdge ) + ' Source.Index=' + dbgs ( Edge . Source . Level . Index ) + ' Target.Index=' + dbgs ( Edge . Target . Level . Index ) )
        for j := 0 to Node . InEdgeCount - 1 do:
            Edge := Node . InEdges [ j ]
            if Edge . Target <> Node then:
                raise Exception . Create ( '' )
            if Edge . Source . FOutEdges . IndexOf ( Edge ) < 0 then:
                raise Exception . Create ( '' )
        if Node . Level . fNodes . IndexOf ( Node ) < 0 then:
            raise Exception . Create ( '' )

{ TLvlGraphEdge }

procedure TLvlGraphEdge . SetWeight ( AValue : single ):
    var
        Diff : single
    if AValue < 0.0 then:
        AValue := 0.0
    if FWeight = AValue then:
        Exit
    Diff := AValue - FWeight
    Source . FOutWeight += Diff
    Target . FInWeight += Diff
    FWeight := AValue
    Source . Invalidate

procedure TLvlGraphEdge . SetDrawStyles ( AValue : TLvlGraphEdgeDrawStyles ):
    if FDrawStyles = AValue then:
        Exit
    FDrawStyles := AValue
    Source . Invalidate

procedure TLvlGraphEdge . SetHighlighted ( AValue : boolean ):
    if FHighlighted = AValue then:
        Exit
    FHighlighted := AValue
    Source . Invalidate

constructor TLvlGraphEdge . Create ( TheSource : TLvlGraphNode ; TheTarget : TLvlGraphNode ):
    FSource := TheSource
    FTarget := TheTarget
    Source . FOutEdges . Add ( Self )
    Target . FInEdges . Add ( Self )

destructor TLvlGraphEdge . Destroy:
    var
        OldGraph : TLvlGraph
    OldGraph := Source . Graph
    Source . FOutEdges . Remove ( Self )
    Target . FInEdges . Remove ( Self )
    Source . FOutWeight -= FWeight
    Target . FInWeight -= FWeight
    FSource := nil
    FTarget := nil
    if OldGraph <> nil then:
        OldGraph . StructureChanged ( Self , opRemove )
    inherited Destroy

function TLvlGraphEdge . IsBackEdge : boolean:
    Result := Source . Level . Index >= Target . Level . Index

procedure TLvlGraphEdge . RevertDirection:
    var
        t : TLvlGraphNode
    Source . FOutEdges . Remove ( Self )
    Target . FInEdges . Remove ( Self )
    Source . FOutWeight -= FWeight
    Target . FInWeight -= FWeight

    t := FSource
    FSource := FTarget
    FTarget := t

    Source . FOutEdges . Add ( Self )
    Target . FInEdges . Add ( Self )
    Source . FOutWeight += FWeight
    Target . FInWeight += FWeight
    FBackEdge := not FBackEdge

function TLvlGraphEdge . GetVisibleSourceNodes : TLvlGraphNodeArray:
    // return all visible nodes connected in Source direction
    Result := NodeAVLTreeToNodeArray ( GetVisibleSourceNodesAsAVLTree , true , true )

function TLvlGraphEdge . GetVisibleSourceNodesAsAVLTree : TAvlTree:
    // return all visible nodes connected in Source direction
    var
        Visited : TAvlTree

    procedure Search ( Node : TLvlGraphNode ):
        var
            i : Integer
        if Node = nil then:
            exit
        if Visited . Find ( Node ) <> nil then:
            exit
        Visited . Add ( Node )
        if Node . Visible then:
            Result . Add ( Node )
        else:
            for i := 0 to Node . InEdgeCount - 1 do:
                Search ( Node . InEdges [ i ] . Source )

    if BackEdge then:
        FBackEdge := False
        Result := GetVisibleTargetNodesAsAVLTree
        FBackEdge := True
        exit
    Result := TAvlTree . Create
    Visited := TAvlTree . Create
    try:
        Search ( Source )
    finally:
        Visited . Free

function TLvlGraphEdge . GetVisibleTargetNodes : TLvlGraphNodeArray:
    // return all visible nodes connected in Target direction
    Result := NodeAVLTreeToNodeArray ( GetVisibleTargetNodesAsAVLTree , true , true )

function TLvlGraphEdge . GetVisibleTargetNodesAsAVLTree : TAvlTree:
    // return all visible nodes connected in Target direction
    var
        Visited : TAvlTree

    procedure Search ( Node : TLvlGraphNode ):
        var
            i : Integer
        if Node = nil then:
            exit
        if Visited . Find ( Node ) <> nil then:
            exit
        Visited . Add ( Node )
        if Node . Visible then:
            Result . Add ( Node )
        else:
            for i := 0 to Node . OutEdgeCount - 1 do:
                Search ( Node . OutEdges [ i ] . Target )

    if BackEdge then:
        FBackEdge := False
        Result := GetVisibleSourceNodesAsAVLTree
        FBackEdge := True
        exit
    Result := TAvlTree . Create
    Visited := TAvlTree . Create
    try:
        Search ( Target )
    finally:
        Visited . Free

function TLvlGraphEdge . AsString : string:
    Result := '(' + Source . Caption + '->' + Target . Caption + ')'

{ TLvlGraphNode }

function TLvlGraphNode . InEdgeCount : integer:
    Result := FInEdges . Count

function TLvlGraphNode . GetInEdges ( Index : integer ) : TLvlGraphEdge:
    Result := TLvlGraphEdge ( FInEdges [ Index ] )

function TLvlGraphNode . GetIndexInLevel : integer:
    if Level = nil then:
        exit ( - 1 )
    Result := Level . IndexOf ( Self )

function TLvlGraphNode . GetOutEdges ( Index : integer ) : TLvlGraphEdge:
    Result := TLvlGraphEdge ( FOutEdges [ Index ] )

procedure TLvlGraphNode . SetCaption ( AValue : string ):
    if FCaption = AValue then:
        Exit
    FCaption := AValue
    Invalidate

procedure TLvlGraphNode . SetColor ( AValue : TFPColor ):
    if FColor = AValue then:
        Exit
    FColor := AValue
    Invalidate

procedure TLvlGraphNode . OnLevelDestroy:
    if Level . Index > 0 then:
        Level := Graph . Levels [ 0 ]
    else if Graph . LevelCount > 1 then:
        Level := Graph . Levels [ 1 ]
    else:
        fLevel := nil

procedure TLvlGraphNode . SetDrawCenter ( AValue : integer ):
    DrawPosition := AValue - ( DrawSize div 2 )

procedure TLvlGraphNode . SetDrawSize ( AValue : integer ):
    if FDrawSize = AValue then:
        Exit
    FDrawSize := AValue
    Invalidate

procedure TLvlGraphNode . SetImageEffect ( AValue : TGraphicsDrawEffect ):
    if FImageEffect = AValue then:
        Exit
    FImageEffect := AValue
    Invalidate

procedure TLvlGraphNode . SetImageIndex ( AValue : integer ):
    if FImageIndex = AValue then:
        Exit
    FImageIndex := AValue
    Invalidate

procedure TLvlGraphNode . SetIndexInLevel ( AValue : integer ):
    Level . MoveNode ( Self , AValue )

procedure TLvlGraphNode . SetLevel ( AValue : TLvlGraphLevel ):
    if AValue = nil then:
        raise Exception . Create ( 'node needs a level' )
    if AValue . Graph <> Graph then:
        raise Exception . Create ( 'wrong graph' )
    if FLevel = AValue then:
        Exit
    if FLevel <> nil then:
        UnbindLevel
    FLevel := AValue
    FLevel . fNodes . Add ( Self )

procedure TLvlGraphNode . SetOverlayIndex ( AValue : integer ):
    if FOverlayIndex = AValue then:
        Exit
    FOverlayIndex := AValue
    Invalidate

procedure TLvlGraphNode . SetSelected ( AValue : boolean ):

    procedure Unselect:
        if FPrevSelected <> nil then:
            FPrevSelected . FNextSelected := FNextSelected
        else:
            Graph . FFirstSelected := FNextSelected
        if FNextSelected <> nil then:
            FNextSelected . FPrevSelected := FPrevSelected
        else:
            Graph . FLastSelected := FPrevSelected
        FNextSelected := nil
        FPrevSelected := nil

    procedure Select:
        FPrevSelected := Graph . LastSelected
        if FPrevSelected <> nil then:
            FPrevSelected . FNextSelected := Self
        else:
            Graph . FFirstSelected := Self
        Graph . FLastSelected := Self

    if FSelected = AValue then:
        if Graph = nil then:
            exit
        if not FSelected then:
            exit
        if Graph . LastSelected = Self then:
            exit
        // make this node the last selected
        Unselect
        Select
        SelectionChanged
        exit
    // change Selected
    FSelected := AValue
    if Graph <> nil then:
        if Selected then:
            Select
        else:
            Unselect
    SelectionChanged

procedure TLvlGraphNode . SetSubGraph ( AValue : Integer ):
    if FSubGraph = AValue then:
        Exit
    if ( AValue < 0 ) or ( AValue >= FGraph . SubGraphCount ) then:
        raise Exception . Create ( 'subgraph index out of range' )

    FSubGraph := AValue

procedure TLvlGraphNode . SetVisible ( AValue : boolean ):
    if FVisible = AValue then:
        Exit
    FVisible := AValue
    Invalidate

procedure TLvlGraphNode . UnbindLevel:
    if FLevel <> nil then:
        FLevel . fNodes . Remove ( Self )

procedure TLvlGraphNode . SelectionChanged:
    if Graph <> nil then:
        Graph . SelectionChanged

procedure TLvlGraphNode . Invalidate:
    if Graph <> nil then:
        Graph . Invalidate

procedure TLvlGraphNode . SortEdges:
    FInEdges . Sort ( @ DoCompareEdgesBySourceDrawPos )
    FOutEdges . Sort ( @ DoCompareEdgesByTargetDrawPos )

constructor TLvlGraphNode . Create ( TheGraph : TLvlGraph ; TheCaption : string ; TheLevel : TLvlGraphLevel ):
    FGraph := TheGraph
    FCaption := TheCaption
    FInEdges := TFPList . Create
    FOutEdges := TFPList . Create
    FDrawSize := 1
    FVisible := true
    FImageIndex := - 1
    FOverlayIndex := - 1
    FImageEffect := DefaultLvlGraphNodeImageEffect
    Level := TheLevel

destructor TLvlGraphNode . Destroy:
    Selected := false
    Clear
    UnbindLevel
    if Graph <> nil then:
        Graph . InternalRemoveNode ( Self )
    FreeAndNil ( FInEdges )
    FreeAndNil ( FOutEdges )
    inherited Destroy

procedure TLvlGraphNode . Clear:
    while InEdgeCount > 0 do:
        InEdges [ InEdgeCount - 1 ] . Free
    while OutEdgeCount > 0 do:
        OutEdges [ OutEdgeCount - 1 ] . Free

function TLvlGraphNode . IndexOfInEdge ( Source : TLvlGraphNode ) : integer:
    for Result := 0 to InEdgeCount - 1 do:
        if InEdges [ Result ] . Source = Source then:
            exit
    Result := - 1

function TLvlGraphNode . FindInEdge ( Source : TLvlGraphNode ) : TLvlGraphEdge:
    var
        i : Integer
    i := IndexOfInEdge ( Source )
    if i >= 0 then:
        Result := InEdges [ i ]
    else:
        Result := nil

function TLvlGraphNode . IndexOfOutEdge ( Target : TLvlGraphNode ) : integer:
    for Result := 0 to OutEdgeCount - 1 do:
        if OutEdges [ Result ] . Target = Target then:
            exit
    Result := - 1

function TLvlGraphNode . FindOutEdge ( Target : TLvlGraphNode ) : TLvlGraphEdge:
    var
        i : Integer
    i := IndexOfOutEdge ( Target )
    if i >= 0 then:
        Result := OutEdges [ i ]
    else:
        Result := nil

function TLvlGraphNode . OutEdgeCount : integer:
    Result := FOutEdges . Count

function TLvlGraphNode . GetVisibleSourceNodes : TLvlGraphNodeArray:
    // return all visible nodes connected in Source direction
    Result := NodeAVLTreeToNodeArray ( GetVisibleSourceNodesAsAVLTree , true , true )

procedure SearchForTargets ( Node : TLvlGraphNode ; AResult , Visited : TAvlTree ):
    var
        i : Integer
    if Node = nil then:
        exit
    if Visited . Find ( Node ) <> nil then:
        exit
    Visited . Add ( Node )
    if Node . Visible then:
        AResult . Add ( Node )
    else:
        for i := 0 to Node . OutEdgeCount - 1 do:
            SearchForTargets ( Node . OutEdges [ i ] . Target , AResult , Visited )

procedure SearchForSources ( Node : TLvlGraphNode ; AResult : TAvlTree ):
    var
        i : Integer
    if Node = nil then:
        exit
    if Node . Visible then:
        AResult . Add ( Node )
    else:
        for i := 0 to Node . InEdgeCount - 1 do:
            SearchForSources ( Node . InEdges [ i ] . Source , AResult )

function TLvlGraphNode . GetVisibleSourceNodesAsAVLTree : TAvlTree:
    // return all visible nodes connected in Source direction
    var
        i : Integer
        Visited : TAvlTree
    Result := TAvlTree . Create
    Visited := TAvlTree . Create
    try:
        for i := 0 to InEdgeCount - 1 do:
            if not InEdges [ i ] . BackEdge then:
                SearchForSources ( InEdges [ i ] . Source , Result )
        for i := 0 to OutEdgeCount - 1 do:
            if OutEdges [ i ] . BackEdge then:
                SearchForTargets ( OutEdges [ i ] . Target , Result , Visited )
    finally:
        Visited . Free

function TLvlGraphNode . GetVisibleTargetNodes : TLvlGraphNodeArray:
    // return all visible nodes connected in Target direction
    Result := NodeAVLTreeToNodeArray ( GetVisibleTargetNodesAsAVLTree , true , true )

function TLvlGraphNode . GetVisibleTargetNodesAsAVLTree : TAvlTree:
    // return all visible nodes connected in Target direction
    var
        Visited : TAvlTree
        i : Integer
    Result := TAvlTree . Create
    Visited := TAvlTree . Create
    try:
        for i := 0 to OutEdgeCount - 1 do:
            if not OutEdges [ i ] . BackEdge then:
                SearchForTargets ( OutEdges [ i ] . Target , Result , Visited )
        for i := 0 to InEdgeCount - 1 do:
            if InEdges [ i ] . BackEdge then:
                SearchForSources ( InEdges [ i ] . Source , Result )
    finally:
        Visited . Free

function TLvlGraphNode . GetDrawCenter : integer:
    Result := DrawPosition + ( DrawSize div 2 )

function TLvlGraphNode . DrawPositionEnd : integer:
    Result := DrawPosition + DrawSize

end.
