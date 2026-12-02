(* SynEditMarkupIfDef

 Provides a framework to high-(low-)light "{$IFDEF  }" blocks. This unit is
 directly bound to the pascal Highlighter.
 The evaluation of IFDEF expression must be done by user code.

 The state of the IFDEF directives (true/false/unknown) is stored in a
 differential AVL tree.
 Each Node represents a line in the text (and may also indicate the number of
 IFDEF free lines following). The nodes contain a list of all IFDEF on their line.

 This allows to quickly find and insert/delete nodes, as well as move nodes
 (change line), if text is edited.

 The tree can be accessed, validated, invalidated, adjusted by several "shared"
 SynEdit.

*)
unit SynEditMarkupIfDef

{$mode objfpc}
{$H+}
{$ASSERTIONS on}
interface

// LCL
// LazUtils
// SynEdit
uses SysUtils , Classes , Graphics , LazUtilities , LazClasses , LazLoggerBase , LazMethodList , SynEditMiscClasses , SynHighlighterPas , SynEditMarkupHighAll , SynEditHighlighterFoldBase , SynEditFoldedView , LazSynEditText , SynEditMiscProcs , SynEditMarkup , SynEditPointClasses , LazEditTextAttributes , LazEditHighlighter , LazEditFoldHighlighter , LazEditHighlighterFoldNodeHighlighter

type

    { TSynRefCountedDict }

    TSynRefCountedDict = class ( TRefCountedObject ):
        private
        FDict : TSynSearchDictionary
        // used to check for single line nodes (avoid using highlighter)
        procedure CheckWordEnd ( MatchEnd : PChar ; MatchIdx : Integer ; var IsMatch : Boolean ; var StopSeach : Boolean )
        public
        constructor Create
        destructor Destroy; override;
        function GetMatchAtChar ( AText : PChar ; ATextLen : Integer ) : Integer

        property Dict : TSynSearchDictionary read FDict

    TSynMarkupHighIfDefLinesNode = class
    TSynMarkupHighIfDefLinesTree = class

    { TSynMarkupHighIfDefEntry - Information about a single $IfDef/$Else/$EndIf }

    // The "{$IFDEF ... }" wraps across lines.
    // Only allowed on last node AND if FLine.FEndLineOffs > 0
    TSynMarkupIfDefNodeFlag = ( idnMultiLineTag , idnStateByUser , idnCommented )
    SynMarkupIfDefNodeFlags = set of TSynMarkupIfDefNodeFlag

    // Keep Ifdef if commented
    TSynMarkupIfdefNodeType = ( idnIfdef , idnElseIf , idnElse , idnEndIf , idnCommentedNode )

    // in currently inactive outer IfDef
    // not known for other reasons. Will not ask again
    // needs requesting
    // not used
    TSynMarkupIfdefNodeStateEx = ( idnEnabled , idnDisabled , idnTempEnabled , idnTempDisabled , idnNotInCode , idnInvalid , idnUnknown , idnRequested )
    TSynMarkupIfdefNodeState = idnEnabled .. idnInvalid

    TSynMarkupIfdefPeerType = ( idpOpeningPeer , idpClosingPeer )
const
    ReversePeerType : array [ TSynMarkupIfdefPeerType ] of TSynMarkupIfdefPeerType = ( idpClosingPeer , idpOpeningPeer )

type
    // SynEdit
    // pos of the "{"
    TSynMarkupIfdefStateRequest = function ( Sender : TObject ; LinePos , XStartPos : Integer ; CurrentState : TSynMarkupIfdefNodeStateEx ) : TSynMarkupIfdefNodeState of object

    TSynMarkupHighIfDefEntry = class:
        private
        FLine : TSynMarkupHighIfDefLinesNode
        FNodeType : TSynMarkupIfdefNodeType
        FNodeState , FOpeningPeerNodeState : TSynMarkupIfdefNodeStateEx
        FNodeFlags : SynMarkupIfDefNodeFlags
        FPeers : Array [ TSynMarkupIfdefPeerType ] of TSynMarkupHighIfDefEntry
        //FRelativeNestDepth: Integer;
        FStartColumn , FEndColumn : Integer

        function GetNeedsRequesting : Boolean
        function GetNodeState : TSynMarkupIfdefNodeStateEx
        function GetStateByUser : Boolean
        procedure SetLine ( AValue : TSynMarkupHighIfDefLinesNode )

        function NodeStateForPeer ( APeerType : TSynMarkupIfdefNodeType ) : TSynMarkupIfdefNodeStateEx
        procedure SetOpeningPeerNodeState ( AValueOfPeer , AValueForNode : TSynMarkupIfdefNodeStateEx )
        procedure SetNodeState ( AValue : TSynMarkupIfdefNodeStateEx ; ASkipLineState : Boolean )
        procedure SetNodeState ( AValue : TSynMarkupIfdefNodeStateEx )

        function GetPeer ( APeerType : TSynMarkupIfdefPeerType ) : TSynMarkupHighIfDefEntry
        procedure SetPeer ( APeerType : TSynMarkupIfdefPeerType ; ANewPeer : TSynMarkupHighIfDefEntry )
        procedure ClearPeerField ( APeerType : TSynMarkupIfdefPeerType )

        procedure ApplyNodeStateToLine ( ARemove : Boolean = False )
        procedure RemoveNodeStateFromLine
        procedure SetStartColumn ( AValue : Integer )
        procedure SetStateByUser ( AValue : Boolean )
        protected
        procedure SetNodeType ( ANodeType : TSynMarkupIfdefNodeType )
        function DebugText ( Short : Boolean = False ) : String
        public
        constructor Create
        destructor Destroy; override;
        procedure ClearPeers
        procedure ClearAll
        public
        procedure MakeDisabled
        procedure MakeEnabled
        procedure MakeRequested
        procedure MakeUnknown

        function IsRequested : Boolean
        function HasKnownState : Boolean
        // Opposite of NeedsRequesting (except idnRequested) / BUT ignore NodeType
        property NeedsRequesting : Boolean read GetNeedsRequesting
        property StateByUser : Boolean read GetStateByUser write SetStateByUser
        // only else(if) keep state set by user

        function IsDisabled : Boolean
        function HasDisabledOpening : Boolean
        function IsEnabled : Boolean
        function HasEnabledOpening : Boolean
        function IsTemp : Boolean
        function HasTempOpening : Boolean

        function IsOpening : Boolean
        function IsClosing : Boolean
        function IsTempOpening : Boolean
        function IsTempClosing : Boolean
        function IsDisabledOpening : Boolean
        function IsDisabledClosing : Boolean

        function NodeType : TSynMarkupIfdefNodeType
        property NodeState : TSynMarkupIfdefNodeStateEx read GetNodeState write SetNodeState
        property NodeFlags : SynMarkupIfDefNodeFlags read FNodeFlags write FNodeFlags
        function UncommentedNodeType : TSynMarkupIfdefNodeType
        procedure MakeCommented
        procedure MakeUnCommented
        property Line : TSynMarkupHighIfDefLinesNode read FLine write SetLine
        property StartColumn : Integer read FStartColumn write SetStartColumn
        // FStartColumn;
        property EndColumn : Integer read FEndColumn write FEndColumn
        // RelativeNestDepth (opening depth)) First node is always 0 // nodes in line can be negative
        ////property  RelativeNestDepth: Integer read FRelativeNestDepth;
        // COMMENT  BEFORE  AUTO  COMPLETE !!!!!
        property OpeningPeer : TSynMarkupHighIfDefEntry index idpOpeningPeer read GetPeer write SetPeer
        property ClosingPeer : TSynMarkupHighIfDefEntry index idpClosingPeer read GetPeer write SetPeer

    { TSynMarkupHighIfDefLinesNode - List of all nodes on the same line }

    // X start/stop positions are ok
    // all nodes are comments
    // need requesting
    // treat all idnNotInCode nodes as unknown
    // Request to set all nested lines to ... during next validate
    // Node is disposed, may be re-used
    // Skip unlinking Peers
    SynMarkupIfDefLineFlag = ( idlValid , idlAllNodesCommented , idlHasUnknownNodes , idlHasNodesNotInCode , idlNotInCodeToUnknown , idlNotInCodeToUnknownReq , idlDisposed , idlInGlobalClear )
    SynMarkupIfDefLineFlags = set of SynMarkupIfDefLineFlag

    TSynMarkupHighIfDefLinesNode = class ( TSynSizedDifferentialAVLNode ):
        private
        FDisabledEntryCloseCount : Integer
        FDisabledEntryOpenCount : Integer
        FEntries : Array of TSynMarkupHighIfDefEntry
        FEntryCount : Integer

        FLastEntryEndLineOffs : Integer
        FLineFlags : SynMarkupIfDefLineFlags
        FScanEndOffs : Integer
        function GetEntry ( AIndex : Integer ) : TSynMarkupHighIfDefEntry
        function GetEntryCapacity : Integer
        function GetId : PtrUInt
        procedure SetEntry ( AIndex : Integer ; AValue : TSynMarkupHighIfDefEntry )
        procedure SetEntryCapacity ( AValue : Integer )
        procedure SetEntryCount ( AValue : Integer )
        protected
        procedure AdjustPositionOffset ( AnAdjustment : integer )
        // Caller is responsible for staying between neighbours
        property NextDispose : TSynSizedDifferentialAVLNode read FParent write FParent
        function DebugText : String
        public
        constructor Create
        destructor Destroy; override;
        procedure MakeDisposed
        // Also called to clear, on real destroy
        property LineFlags : SynMarkupIfDefLineFlags read FLineFlags
        // LastEntryEndLineOffs: For last Entry only, if entry closing "}" is on a diff line. (can go one OVER ScanEndOffs)
        property LastEntryEndLineOffs : Integer read FLastEntryEndLineOffs write FLastEntryEndLineOffs
        // ScanEndOffs: How many (empty) lines were scanned after this node
        property ScanEndOffs : Integer read FScanEndOffs write FScanEndOffs
        property DisabledEntryOpenCount : Integer read FDisabledEntryOpenCount write FDisabledEntryOpenCount
        property DisabledEntryCloseCount : Integer read FDisabledEntryCloseCount write FDisabledEntryCloseCount
        public
        function AddEntry ( AIndex : Integer = - 1 ) : TSynMarkupHighIfDefEntry
        procedure DeletEntry ( AIndex : Integer ; AFree : Boolean = false )
        procedure ReduceCapacity
        function IndexOf ( AEntry : TSynMarkupHighIfDefEntry ) : Integer
        property EntryCount : Integer read FEntryCount write SetEntryCount
        property EntryCapacity : Integer read GetEntryCapacity write SetEntryCapacity
        property Entry [ AIndex : Integer ] : TSynMarkupHighIfDefEntry read GetEntry write SetEntry
        default

    { TSynMarkupHighIfDefLinesNodeInfo }

    TSynMarkupHighIfDefLinesNodeInfo = object:
        private
        FAtBOL : Boolean
        FAtEOL : Boolean
        FNode : TSynMarkupHighIfDefLinesNode
        FTree : TSynMarkupHighIfDefLinesTree
        FStartLine , Index : Integer
        // Todo: Indek is not used
        FCacheNestMinimum , FCacheNestStart , FCacheNestEnd : Integer
        function GetLastEntryEndLine : Integer
        function GetLastEntryEndLineOffs : Integer
        function GetEntry ( AIndex : Integer ) : TSynMarkupHighIfDefEntry
        function GetEntryCount : Integer
        function GetLineFlags : SynMarkupIfDefLineFlags
        function GetScanEndLine : Integer
        function GetScanEndOffs : Integer
        procedure SetEntry ( AIndex : Integer ; AValue : TSynMarkupHighIfDefEntry )
        procedure SetEntryCount ( AValue : Integer )
        procedure SetLastEntryEndLineOffs ( AValue : Integer )
        procedure SetScanEndLine ( AValue : Integer )
        procedure SetScanEndOffs ( AValue : Integer )
        procedure SetStartLine ( AValue : Integer )
        // Caller is responsible for staying between neighbours
        function DebugText : String
        public
        procedure ClearInfo
        procedure InitForNode ( ANode : TSynMarkupHighIfDefLinesNode ; ALine : Integer )
        function Precessor : TSynMarkupHighIfDefLinesNodeInfo
        function Successor : TSynMarkupHighIfDefLinesNodeInfo
        public
        procedure ClearNestCache
        function NestMinimumDepthAtNode : Integer
        function NestDepthAtNodeStart : Integer
        function NestDepthAtNodeEnd : Integer
        public
        function IsValid : Boolean
        procedure Invalidate
        function HasNode : Boolean
        property StartLine : Integer read FStartLine write SetStartLine
        property LineFlags : SynMarkupIfDefLineFlags read GetLineFlags
        property LastEntryEndLineOffs : Integer read GetLastEntryEndLineOffs write SetLastEntryEndLineOffs
        property LastEntryEndLine : Integer read GetLastEntryEndLine
        // write SetLastEntryEndLineOffs;
        property ScanEndOffs : Integer read GetScanEndOffs write SetScanEndOffs
        property ScanEndLine : Integer read GetScanEndLine write SetScanEndLine
        function ValidToLine ( const ANextNode : TSynMarkupHighIfDefLinesNodeInfo ) : Integer
        // ScanEndLine or next node

        //function AddEntry: TSynMarkupHighIfDefEntry;
        //procedure DeletEntry(AIndex: Integer; AFree: Boolean = false);
        property EntryCount : Integer read GetEntryCount write SetEntryCount
        property Entry [ AIndex : Integer ] : TSynMarkupHighIfDefEntry read GetEntry write SetEntry
        property AtBOL : Boolean read FAtBOL
        property AtEOL : Boolean read FAtEOL
        property Node : TSynMarkupHighIfDefLinesNode read FNode

    { TSynMarkupHighIfDefLinesNodeInfoList }

    TSynMarkupHighIfDefLinesNodeInfoList = object:
        private
        FCount : Integer
        FNestOpenNodes : Array of TSynMarkupHighIfDefLinesNodeInfo
        function GetCapacity : Integer
        function GetCount : Integer
        function GetNode ( AIndex : Integer ) : TSynMarkupHighIfDefLinesNodeInfo
        procedure SetCapacity ( AValue : Integer )
        procedure SetCount ( AValue : Integer )
        procedure SetNode ( AIndex : Integer ; AValue : TSynMarkupHighIfDefLinesNodeInfo )
        procedure SetNodes ( ALow , AHigh : Integer ; const AValue : TSynMarkupHighIfDefLinesNodeInfo )
        public
        property Count : Integer read GetCount write SetCount
        property Capacity : Integer read GetCapacity write SetCapacity
        property Node [ AIndex : Integer ] : TSynMarkupHighIfDefLinesNodeInfo read GetNode write SetNode
        property Nodes [ ALow , AHigh : Integer ] : TSynMarkupHighIfDefLinesNodeInfo write SetNodes
        Procedure PushNodeLine ( var ANode : TSynMarkupHighIfDefLinesNodeInfo )
        procedure dbg

    // About to unlock, Markup should validate it's range
    // Unlocked, markup should update it's matches
    // A node was changed, while NOT locked / SetNodeState
    TSynMarkupHighIfDefTreeNotifications = ( itnUnlocking , itnUnlocked , itnChanged )

    { TSynMarkupHighIfDefLinesTree }

    TSynMarkupHighIfDefLinesTree = class ( TSynSizedDifferentialAVLTree ):
        private
        FHighlighter : TSynPasSyn
        FLines : TSynEditStringsLinked
        FClearing : Boolean
        FDisposedNodes : TSynSizedDifferentialAVLNode
        FOnNodeStateRequest : TSynMarkupIfdefStateRequest
        FRequestingNodeState : Boolean
        FLockTreeCount : Integer
        FNotifyLists : Array [ TSynMarkupHighIfDefTreeNotifications ] of TMethodList
        FChangeStep : Integer

        procedure IncChangeStep
        procedure SetHighlighter ( AValue : TSynPasSyn )
        procedure SetLines ( AValue : TSynEditStringsLinked )
        function GetHighLighterWithLines : TSynCustomFoldHighlighter
        private
        //copied from SynEdit
        //TODO, move to highlighter
        function GetHighlighterAttriAtRowColEx ( XY : TPoint ; out Token : string ; out TokenType , Start : Integer ; out Attri : TLazEditTextAttribute ) : boolean
        //L505

        procedure MaybeRequestNodeStates ( var ANode : TSynMarkupHighIfDefLinesNodeInfo )
        procedure MaybeValidateNode ( var ANode : TSynMarkupHighIfDefLinesNodeInfo )
        procedure MaybeExtendNodeBackward ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ; AStopAtLine : Integer = 0 )
        procedure MaybeExtendNodeForward ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ; var ANextNode : TSynMarkupHighIfDefLinesNodeInfo ; AStopBeforeLine : Integer = - 1 )

        function GetOrInsertNodeAtLine ( ALinePos : Integer ) : TSynMarkupHighIfDefLinesNodeInfo
        procedure ConnectPeers ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ; var ANestList : TSynMarkupHighIfDefLinesNodeInfoList ; AOuterLines : TLazEditNestedFoldsList = nil )
        function CheckLineForNodes ( ALine : Integer ) : Boolean
        procedure ScanLine ( ALine : Integer ; var ANodeForLine : TSynMarkupHighIfDefLinesNode ; ACheckOverlapOnCreateLine : Boolean = False )

        procedure DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String )
        procedure DoHighlightChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer )
        protected
        function CreateNode ( APosition : Integer ) : TSynSizedDifferentialAVLNode; override;
        procedure DisposeNode ( var ANode : TSynSizedDifferentialAVLNode ); override;
        procedure RemoveLine ( var ANode : TSynMarkupHighIfDefLinesNode )
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear; override;
        procedure DebugPrint ( Flat : Boolean = False )

        procedure RegisterNotification ( AReason : TSynMarkupHighIfDefTreeNotifications ; AHandler : TNotifyEvent )
        procedure UnRegisterNotification ( AReason : TSynMarkupHighIfDefTreeNotifications ; AHandler : TNotifyEvent )
        procedure LockTree
        procedure UnLockTree

        function FindNodeAtPosition ( ALine : Integer ; AMode : TSynSizedDiffAVLFindMode ) : TSynMarkupHighIfDefLinesNodeInfo; overload;
        function CreateOpeningList : TLazEditNestedFoldsList
        procedure DiscardOpeningList ( AList : TLazEditNestedFoldsList )

        procedure ValidateRange ( AStartLine , AEndLine : Integer ; OuterLines : TLazEditNestedFoldsList )
        procedure SetNodeState ( ALinePos , AstartPos : Integer ; AState : TSynMarkupIfdefNodeState )

        property OnNodeStateRequest : TSynMarkupIfdefStateRequest read FOnNodeStateRequest write FOnNodeStateRequest
        property Highlighter : TSynPasSyn read FHighlighter write SetHighlighter
        property Lines : TSynEditStringsLinked read FLines write SetLines
        property ChangeStep : Integer read FChangeStep

    { TSynEditMarkupIfDefBase }

    TSynEditMarkupIfDefBase = class ( TSynEditMarkupHighlightMatches ):
        private
        FScanLastMatchIdx : Integer
        protected
        function CreateMatchList : TSynMarkupHighAllMatchList; override;
        function HasEnabledMarkup : Boolean; virtual;
        procedure StartMatchScan
        procedure EndMatchScan ( ALastLine : Integer )
        procedure AddMatch ( P1 , P2 : TPoint ; P1AtTop , P2AtBottom : Boolean ; AnID : Integer )
        public
        constructor Create ( ASynEdit : TSynEditBase )
        function RealEnabled : Boolean; override;

    { TSynEditMarkupIfDefNodes }

    TSynEditMarkupIfDefNodes = class ( TSynEditMarkupIfDefBase ):
        private
        FMarkupInfoEnabled : TLazEditHighlighterAttributesModifier
        FMarkupInfoTempDisabled : TLazEditHighlighterAttributesModifier
        FMarkupInfoTempEnabled : TLazEditHighlighterAttributesModifier
        function GetMarkupInfo : TLazEditHighlighterAttributesModifier
        protected
        function MarkupIdForMatch ( Idx : Integer ) : Integer; override;
        function HasEnabledMarkup : Boolean; override;
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        procedure MergeMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol , AEndCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; AMarkup : TLazEditTextAttributeMergeResult ); override;
        property MarkupInfoEnabled : TLazEditHighlighterAttributesModifier read FMarkupInfoEnabled
        property MarkupInfoDisabled : TLazEditHighlighterAttributesModifier read GetMarkupInfo
        // alias for MarkupInfo
        property MarkupInfoTempEnabled : TLazEditHighlighterAttributesModifier read FMarkupInfoTempEnabled
        property MarkupInfoTempDisabled : TLazEditHighlighterAttributesModifier read FMarkupInfoTempDisabled

    { TSynEditMarkupIfDef }

    TSynEditMarkupIfDef = class ( TSynEditMarkupIfDefBase ):
        private
        FFoldView : TSynEditFoldedView
        FHighlighter : TSynPasSyn
        FIfDefTree : TSynMarkupHighIfDefLinesTree
        FOnNodeStateRequest : TSynMarkupIfdefStateRequest
        FOuterLines : TLazEditNestedFoldsList
        FAdjustedTop : Integer
        FLastValidTopLine , FLastValidLastLine : Integer
        FLastValidTreeStep : Integer
        FMarkOnlyOpeningNodes : Boolean

        FMarkupNodes : TSynEditMarkupIfDefNodes
        FMarkupEnabled : TSynEditMarkupIfDefBase
        FMarkupTemp , FMarkupEnabledTemp : TSynEditMarkupIfDefBase

        function GetMarkupInfoDisabled : TLazEditHighlighterAttributesModifier
        function GetMarkupInfoEnabled : TLazEditHighlighterAttributesModifier
        function GetMarkupInfoNodeDisabled : TLazEditHighlighterAttributesModifier
        function GetMarkupInfoNodeEnabled : TLazEditHighlighterAttributesModifier
        function GetMarkupInfoTempDisabled : TLazEditHighlighterAttributesModifier
        function GetMarkupInfoTempEnabled : TLazEditHighlighterAttributesModifier
        function GetMarkupInfoTempNodeDisabled : TLazEditHighlighterAttributesModifier
        function GetMarkupInfoTempNodeEnabled : TLazEditHighlighterAttributesModifier
        procedure SetFoldView ( AValue : TSynEditFoldedView )
        procedure SetHighlighter ( AValue : TSynPasSyn )
        procedure DoBufferChanging ( Sender : TObject )
        procedure DoBufferChanged ( Sender : TObject )
        function DoNodeStateRequest ( Sender : TObject ; LinePos , XStartPos : Integer ; CurrentState : TSynMarkupIfdefNodeStateEx ) : TSynMarkupIfdefNodeState
        procedure SetMarkOnlyOpeningNodes ( AValue : Boolean )

        Procedure ValidateMatches
        procedure DoTreeUnlocking ( Sender : TObject )
        procedure DoTreeUnlocked ( Sender : TObject )
        procedure DoTreeChanged ( Sender : TObject )
        procedure PrepareHighlighter
        protected
        function HasEnabledMarkup : Boolean; override;
        procedure DoFoldChanged ( aLine : Integer )
        procedure DoTopLineChanged ( OldTopLine : Integer ); override;
        procedure DoLinesInWindoChanged ( OldLinesInWindow : Integer ); override;
        procedure DoMarkupChanged ( AMarkup : TLazEditTextAttribute ); override;
        // 1 based
        procedure DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ); override;
        procedure DoVisibleChanged ( AVisible : Boolean ); override;
        procedure SetLines ( const AValue : TSynEditStringsLinked ); override;
        procedure SetInvalidateLinesMethod ( const AValue : TInvalidateLines ); override;
        property IfDefTree : TSynMarkupHighIfDefLinesTree read FIfDefTree
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        procedure IncPaintLock; override;
        procedure DecPaintLock; override;
        procedure PrepareMarkupForRow ( aRow : Integer ); override;
        procedure FinishMarkupForRow ( aRow : Integer ); override;
        //GetMarkupAttributeAtRowCol
        procedure EndMarkup; override;
        procedure GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ); override;
        procedure MergeMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol , AEndCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; AMarkup : TLazEditTextAttributeMergeResult ); override;
        procedure InvalidateAll
        procedure SetNodeState ( ALinePos , AstartPos : Integer ; AState : TSynMarkupIfdefNodeState )

        property FoldView : TSynEditFoldedView read FFoldView write SetFoldView
        property Highlighter : TSynPasSyn read FHighlighter write SetHighlighter
        property OnNodeStateRequest : TSynMarkupIfdefStateRequest read FOnNodeStateRequest write FOnNodeStateRequest

        property MarkOnlyOpeningNodes : Boolean read FMarkOnlyOpeningNodes write SetMarkOnlyOpeningNodes

        property MarkupInfoDisabled : TLazEditHighlighterAttributesModifier read GetMarkupInfoDisabled
        // alias for MarkupInfo
        property MarkupInfoEnabled : TLazEditHighlighterAttributesModifier read GetMarkupInfoEnabled
        property MarkupInfoNodeDisabled : TLazEditHighlighterAttributesModifier read GetMarkupInfoNodeDisabled
        property MarkupInfoNodeEnabled : TLazEditHighlighterAttributesModifier read GetMarkupInfoNodeEnabled

        property MarkupInfoTempDisabled : TLazEditHighlighterAttributesModifier read GetMarkupInfoTempDisabled
        property MarkupInfoTempEnabled : TLazEditHighlighterAttributesModifier read GetMarkupInfoTempEnabled
        property MarkupInfoTempNodeDisabled : TLazEditHighlighterAttributesModifier read GetMarkupInfoTempNodeDisabled
        property MarkupInfoTempNodeEnabled : TLazEditHighlighterAttributesModifier read GetMarkupInfoTempNodeEnabled

function dbgs ( AFlag : SynMarkupIfDefLineFlag ) : String; overload;
function dbgs ( AFlags : SynMarkupIfDefLineFlags ) : String; overload;
function dbgs ( AFlag : TSynMarkupIfDefNodeFlag ) : String; overload;
function dbgs ( AFlags : SynMarkupIfDefNodeFlags ) : String; overload;
function dbgs ( AFlag : TSynMarkupIfdefNodeType ) : String; overload;
function dbgs ( AFlag : TSynMarkupIfdefNodeStateEx ) : String; overload;
function dbgs ( APeerType : TSynMarkupIfdefPeerType ) : String; overload;
implementation

var
    TheDict : TSynRefCountedDict = nil
    {$IFDEF WITH_SYN_DEBUG_MARKUP_IFDEF}
    DebugCurTreeForAssert : TSynMarkupHighIfDefLinesTree = nil
    {$ENDIF}

type

    { TSynRefCountedDictIfDef }

    TSynRefCountedDictIfDef = class ( TSynRefCountedDict ):
        public
        destructor Destroy; override;

const
    MARKUP_DEFAULT = 0
    // Nodes, bitmask
    MARKUP_DISABLED = 1
    MARKUP_ENABLED = 2
    MARKUP_TEMP_DISABLED = 4
    MARKUP_TEMP_ENABLED = 8

procedure MaybeCreateDict:
    if TheDict = nil then:
        TheDict := TSynRefCountedDictIfDef . Create

function dbgs ( AFlag : SynMarkupIfDefLineFlag ) : String:
    Result := ''
    WriteStr ( Result , AFlag )

function dbgs ( AFlags : SynMarkupIfDefLineFlags ) : String:
    var
        i : SynMarkupIfDefLineFlag
    Result := ''
    for i := low ( AFlags ) to high ( AFlags ) do:
        if i in AFlags then:
            if Result = '' then:
                Result := Result + dbgs ( i )
            else:
                Result := Result + ', ' + dbgs ( i )
    Result := '[' + Result + ']'

function dbgs ( AFlag : TSynMarkupIfDefNodeFlag ) : String:
    Result := ''
    WriteStr ( Result , AFlag )

function dbgs ( AFlags : SynMarkupIfDefNodeFlags ) : String:
    var
        i : TSynMarkupIfDefNodeFlag
    Result := ''
    for i := low ( AFlags ) to high ( AFlags ) do:
        if i in AFlags then:
            if Result = '' then:
                Result := Result + dbgs ( i )
            else:
                Result := Result + ', ' + dbgs ( i )
    Result := '[' + Result + ']'

function dbgs ( AFlag : TSynMarkupIfdefNodeType ) : String:
    Result := ''
    WriteStr ( Result , AFlag )

function dbgs ( AFlag : TSynMarkupIfdefNodeStateEx ) : String:
    Result := ''
    WriteStr ( Result , AFlag )

function dbgs ( APeerType : TSynMarkupIfdefPeerType ) : String:
    Result := ''
    WriteStr ( Result , APeerType )

{ TSynEditMarkupIfDefNodes }

function TSynEditMarkupIfDefNodes . GetMarkupInfo : TLazEditHighlighterAttributesModifier:
    Result := MarkupInfo

function TSynEditMarkupIfDefNodes . MarkupIdForMatch ( Idx : Integer ) : Integer:
    Result := TSynMarkupHighAllMultiMatchList ( Matches ) . MarkupId [ Idx ]

function TSynEditMarkupIfDefNodes . HasEnabledMarkup : Boolean:
    Result := ( inherited HasEnabledMarkup ) or FMarkupInfoEnabled . IsEnabled or FMarkupInfoTempDisabled . IsEnabled or FMarkupInfoTempEnabled . IsEnabled

constructor TSynEditMarkupIfDefNodes . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )

    FMarkupInfoEnabled := TSynSelectedColor . Create
    FMarkupInfoTempDisabled := TSynSelectedColor . Create
    FMarkupInfoTempEnabled := TSynSelectedColor . Create

    MarkupInfoDisabled . Clear
    MarkupInfoEnabled . Clear
    MarkupInfoTempDisabled . Clear
    MarkupInfoTempEnabled . Clear

    MarkupInfoEnabled . ForePriority := 99999 + 1
    MarkupInfoDisabled . ForePriority := 99999 + 1
    MarkupInfoTempEnabled . ForePriority := 99999 + 1
    MarkupInfoTempDisabled . ForePriority := 99999 + 1

    MarkupInfoDisabled . AddChangeHandler ( @ MarkupChanged )
    MarkupInfoEnabled . AddChangeHandler ( @ MarkupChanged )
    MarkupInfoTempEnabled . AddChangeHandler ( @ MarkupChanged )
    MarkupInfoTempDisabled . AddChangeHandler ( @ MarkupChanged )

    MarkupInfoDisabled . InternalSaveDefaultValues
    MarkupInfoEnabled . InternalSaveDefaultValues
    MarkupInfoTempDisabled . InternalSaveDefaultValues
    MarkupInfoTempEnabled . InternalSaveDefaultValues

destructor TSynEditMarkupIfDefNodes . Destroy:
    inherited Destroy
    FreeThenNil ( FMarkupInfoEnabled )
    FreeThenNil ( FMarkupInfoTempDisabled )
    FreeThenNil ( FMarkupInfoTempEnabled )

procedure TSynEditMarkupIfDefNodes . MergeMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol , AEndCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; AMarkup : TLazEditTextAttributeMergeResult ):
    var
        i , s , e : Integer
        c : TLazEditHighlighterAttributesModifier
    i := GetMarkupAttrIdAtRowCol ( aRow , aStartCol , s , e )
    if i < 0 then:
        exit

    if ( i and MARKUP_ENABLED ) <> 0 then:
        c := MarkupInfoEnabled
        c . SetFrameBoundsLog ( s , e )
        AMarkup . Merge ( c )
    if ( i and MARKUP_DISABLED ) <> 0 then:
        c := MarkupInfoDisabled
        c . SetFrameBoundsLog ( s , e )
        AMarkup . Merge ( c )

    if ( i and MARKUP_TEMP_ENABLED ) <> 0 then:
        c := MarkupInfoTempEnabled
        c . SetFrameBoundsLog ( s , e )
        AMarkup . Merge ( c )
    if ( i and MARKUP_TEMP_DISABLED ) <> 0 then:
        c := MarkupInfoTempDisabled
        c . SetFrameBoundsLog ( s , e )
        AMarkup . Merge ( c )

{ TSynEditMarkupIfDefBase }

function TSynEditMarkupIfDefBase . HasEnabledMarkup : Boolean:
    Result := MarkupInfo . IsEnabled

function TSynEditMarkupIfDefBase . CreateMatchList : TSynMarkupHighAllMatchList:
    Result := TSynMarkupHighAllMultiMatchList . Create

procedure TSynEditMarkupIfDefBase . StartMatchScan:
    FScanLastMatchIdx := - 1

procedure TSynEditMarkupIfDefBase . EndMatchScan ( ALastLine : Integer ):
    var
        m : TSynMarkupHighAllMatch
    while Matches . Count - 1 > FScanLastMatchIdx do:
        m := Matches . Match [ Matches . Count - 1 ]
        if ( m . EndPoint . y >= TopLine ) and ( m . StartPoint . y <= ALastLine ) then:
            InvalidateSynLines ( m . StartPoint . y , m . EndPoint . y )
        Matches . Delete ( Matches . Count - 1 )

procedure TSynEditMarkupIfDefBase . AddMatch ( P1 , P2 : TPoint ; P1AtTop , P2AtBottom : Boolean ; AnID : Integer ):
    var
        Match , OldMatch : TSynMarkupHighAllMatch
        MList : TSynMarkupHighAllMultiMatchList
    if ComparePoints ( P1 , P2 ) = 0 then:
        // empty match does not highlight
        exit
    //if not MarkupInfoForMatch(AnID).IsEnabled then exit;

    Match . StartPoint := P1
    Match . EndPoint := P2

    MList := Matches as TSynMarkupHighAllMultiMatchList
    inc ( FScanLastMatchIdx )
    if FScanLastMatchIdx >= MList . Count then:
        MList . Match [ FScanLastMatchIdx ] := Match
        MList . MarkupId [ FScanLastMatchIdx ] := AnID
        InvalidateSynLines ( Match . StartPoint . y , Match . EndPoint . y )
        exit

    OldMatch := MList . Match [ FScanLastMatchIdx ]
    if ( ( ComparePoints ( OldMatch . StartPoint , Match . StartPoint ) = 0 ) or ( P1AtTop and ( ComparePoints ( OldMatch . StartPoint , Match . StartPoint ) <= 0 ) ) ) and ( ( ComparePoints ( OldMatch . EndPoint , Match . EndPoint ) = 0 ) or ( P2AtBottom and ( ComparePoints ( OldMatch . EndPoint , Match . EndPoint ) >= 0 ) ) ) then:
        // existing match found
        if MList . MarkupId [ FScanLastMatchIdx ] <> AnID then:
            InvalidateSynLines ( OldMatch . StartPoint . y , OldMatch . EndPoint . y )
            MList . MarkupId [ FScanLastMatchIdx ] := AnID
        exit

    if ComparePoints ( OldMatch . StartPoint , Match . EndPoint ) >= 0 then:
        MList . Insert ( FScanLastMatchIdx , 1 )
    else:
        InvalidateSynLines ( OldMatch . StartPoint . y , OldMatch . EndPoint . y )

    MList . Match [ FScanLastMatchIdx ] := Match
    MList . MarkupId [ FScanLastMatchIdx ] := AnID
    InvalidateSynLines ( Match . StartPoint . y , Match . EndPoint . y )

constructor TSynEditMarkupIfDefBase . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )

    MarkupInfo . Clear
    MarkupInfo . ForePriority := 99999

function TSynEditMarkupIfDefBase . RealEnabled : Boolean:
    Result := Enabled and ( not IsTempDisabled ) and HasEnabledMarkup

{ TSynRefCountedDictIfDef }

destructor TSynRefCountedDictIfDef . Destroy:
    inherited Destroy
    TheDict := nil

{ TSynMarkupHighIfDefLinesNodeInfoList }

function TSynMarkupHighIfDefLinesNodeInfoList . GetCapacity : Integer:
    Result := Length ( FNestOpenNodes )

function TSynMarkupHighIfDefLinesNodeInfoList . GetCount : Integer:
    if Capacity = 0 then:
        FCount := 0
    Result := FCount

function TSynMarkupHighIfDefLinesNodeInfoList . GetNode ( AIndex : Integer ) : TSynMarkupHighIfDefLinesNodeInfo:
    Assert ( ( AIndex < Count ) and ( AIndex >= 0 ) , 'TSynMarkupHighIfDefLinesNodeInfoList.GetNode Index=' + IntToStr ( AIndex ) + ' Cnt=' + IntToStr ( Count ) )
    Result := FNestOpenNodes [ AIndex ]

procedure TSynMarkupHighIfDefLinesNodeInfoList . SetCapacity ( AValue : Integer ):
    if Capacity = 0 then:
        FCount := 0
    SetLength ( FNestOpenNodes , AValue )
    FCount := Min ( FCount , AValue )

procedure TSynMarkupHighIfDefLinesNodeInfoList . SetCount ( AValue : Integer ):
    if Capacity = 0 then:
        FCount := 0
    if Count = AValue then:
        Exit
    Capacity := Max ( FCount , Capacity )
    FCount := AValue

procedure TSynMarkupHighIfDefLinesNodeInfoList . SetNode ( AIndex : Integer ; AValue : TSynMarkupHighIfDefLinesNodeInfo ):
    Assert ( ( AIndex < Count ) and ( AIndex >= 0 ) , 'TSynMarkupHighIfDefLinesNodeInfoList.SetNode Index=' + IntToStr ( AIndex ) + ' Cnt=' + IntToStr ( Count ) )
    FNestOpenNodes [ AIndex ] := AValue

procedure TSynMarkupHighIfDefLinesNodeInfoList . SetNodes ( ALow , AHigh : Integer ; const AValue : TSynMarkupHighIfDefLinesNodeInfo ):
    var
        i : Integer
    if AHigh >= Count then:
        Capacity := 1 + AHigh + Min ( AHigh div 2 , 100 )
        Count := AHigh + 1
    for i := ALow to AHigh do:
        FNestOpenNodes [ i ] := AValue

procedure TSynMarkupHighIfDefLinesNodeInfoList . PushNodeLine ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ):
    Nodes [ ANode . NestMinimumDepthAtNode + 1 , ANode . NestDepthAtNodeEnd ] := ANode

procedure TSynMarkupHighIfDefLinesNodeInfoList . dbg:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        DbgOut ( [ '## ' , i , ': ' , dbgs ( Node [ i ] . HasNode ) ] )
        if Node [ i ] . HasNode then:
            DbgOut ( [ '(' , Node [ i ] . StartLine , ')' ] )
    DebugLn ( )

{ TSynRefCountedDict }

procedure TSynRefCountedDict . CheckWordEnd ( MatchEnd : PChar ; MatchIdx : Integer ; var IsMatch : Boolean ; var StopSeach : Boolean ):
    IsMatch := not ( ( MatchEnd ) ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] )

constructor TSynRefCountedDict . Create:
    inherited Create
    FDict := TSynSearchDictionary . Create
    FDict . Add ( '{$if' , 1 )
    FDict . Add ( '{$ifc' , 1 )
    FDict . Add ( '{$ifdef' , 1 )
    FDict . Add ( '{$ifndef' , 1 )
    FDict . Add ( '{$ifopt' , 1 )

    FDict . Add ( '{$else' , 2 )
    FDict . Add ( '{$elsec' , 2 )

    FDict . Add ( '{$elseif' , 4 )
    FDict . Add ( '{$elifc' , 4 )

    FDict . Add ( '{$endif' , 3 )
    FDict . Add ( '{$ifend' , 3 )
    FDict . Add ( '{$endc' , 3 )

destructor TSynRefCountedDict . Destroy:
    FDict . Free
    inherited Destroy

function TSynRefCountedDict . GetMatchAtChar ( AText : PChar ; ATextLen : Integer ) : Integer:
    Result := FDict . GetMatchAtChar ( AText , ATextLen , @ CheckWordEnd )

{ TSynMarkupHighIfDefEntry }

function TSynMarkupHighIfDefEntry . NodeType : TSynMarkupIfdefNodeType:
    Result := FNodeType
    if idnCommented in NodeFlags then:
        Result := idnCommentedNode

function TSynMarkupHighIfDefEntry . UncommentedNodeType : TSynMarkupIfdefNodeType:
    Result := FNodeType

procedure TSynMarkupHighIfDefEntry . MakeCommented:
    RemoveNodeStateFromLine
    Include ( FNodeFlags , idnCommented )
    ApplyNodeStateToLine

procedure TSynMarkupHighIfDefEntry . MakeUnCommented:
    RemoveNodeStateFromLine
    Exclude ( FNodeFlags , idnCommented )
    ApplyNodeStateToLine

function TSynMarkupHighIfDefEntry . IsDisabled : Boolean:
    Result := FNodeState in [ idnDisabled , idnTempDisabled ]

function TSynMarkupHighIfDefEntry . HasDisabledOpening : Boolean:
    Result := IsClosing and ( FOpeningPeerNodeState in [ idnDisabled , idnTempDisabled ] )

function TSynMarkupHighIfDefEntry . IsEnabled : Boolean:
    Result := FNodeState in [ idnEnabled , idnTempEnabled ]

function TSynMarkupHighIfDefEntry . HasEnabledOpening : Boolean:
    Result := IsClosing and ( FOpeningPeerNodeState in [ idnEnabled , idnTempEnabled ] )

function TSynMarkupHighIfDefEntry . IsRequested : Boolean:
    Result := FNodeState = idnRequested

function TSynMarkupHighIfDefEntry . IsTempClosing : Boolean:
    Result := IsClosing and HasTempOpening

function TSynMarkupHighIfDefEntry . IsTempOpening : Boolean:
    Result := IsOpening and IsTemp

function TSynMarkupHighIfDefEntry . GetNeedsRequesting : Boolean:
    Result := ( ( NodeType = idnIfdef ) or ( ( NodeType = idnElseIf ) and ( FOpeningPeerNodeState in [ idnEnabled , idnTempEnabled ] ) ) ) and ( ( FNodeState in [ idnUnknown , idnRequested ] ) or ( ( FNodeState = idnNotInCode ) and ( idlNotInCodeToUnknown in Line . LineFlags ) ) )

function TSynMarkupHighIfDefEntry . GetNodeState : TSynMarkupIfdefNodeStateEx:
    Result := FNodeState

function TSynMarkupHighIfDefEntry . GetStateByUser : Boolean:
    Result := idnStateByUser in FNodeFlags

procedure TSynMarkupHighIfDefEntry . SetLine ( AValue : TSynMarkupHighIfDefLinesNode ):
    if FLine = AValue then:
        Exit

    RemoveNodeStateFromLine

    if ( FNodeState = idnNotInCode ) and ( FLine <> nil ) and ( idlNotInCodeToUnknown in FLine . LineFlags ) then:
        SetNodeState ( idnUnknown , True )

    FLine := AValue
    ApplyNodeStateToLine

procedure TSynMarkupHighIfDefEntry . SetOpeningPeerNodeState ( AValueOfPeer , AValueForNode : TSynMarkupIfdefNodeStateEx ):
    RemoveNodeStateFromLine
    FOpeningPeerNodeState := AValueOfPeer

    // ignore invalidated by LineFlags If StateByUser. Keep old (invalid) state until set again
    if ( not StateByUser ) or ( AValueForNode = idnUnknown ) then:

        if NodeType in [ idnElse , idnEndIf ] then:
            SetNodeState ( AValueForNode , True )
        else if NodeType = idnElseIf then:
            case AValueForNode of:
                idnEnabled , idnTempEnabled:
                    SetNodeState ( idnUnknown , True )
                // Maybe keep?
                idnDisabled , idnTempDisabled:
                    SetNodeState ( AValueForNode , True )
                else:
                    SetNodeState ( idnUnknown , True )

    ApplyNodeStateToLine

procedure TSynMarkupHighIfDefEntry . SetNodeState ( AValue : TSynMarkupIfdefNodeStateEx ):
    SetNodeState ( AValue , False )

procedure TSynMarkupHighIfDefEntry . SetNodeState ( AValue : TSynMarkupIfdefNodeStateEx ; ASkipLineState : Boolean ):
    if not ASkipLineState then:
        RemoveNodeStateFromLine
    FNodeState := AValue
    if not ASkipLineState then:
        ApplyNodeStateToLine

    if FNodeState in [ idnEnabled , idnTempEnabled ] then:
        Line . FLineFlags := Line . FLineFlags + [ idlNotInCodeToUnknownReq , idlNotInCodeToUnknown ]

    case NodeType of:
        idnIfdef , idnElse , idnElseIf:
            if ( ClosingPeer <> nil ) then:
                ClosingPeer . SetOpeningPeerNodeState ( NodeState , NodeStateForPeer ( ClosingPeer . NodeType ) )
        idnCommentedNode:
            Assert ( AValue = idnUnknown , 'SetOpeningPeerNodeState for idnCommentedIfdef not possible. ' + DebugText )

function TSynMarkupHighIfDefEntry . GetPeer ( APeerType : TSynMarkupIfdefPeerType ) : TSynMarkupHighIfDefEntry:
    Result := FPeers [ APeerType ]

procedure TSynMarkupHighIfDefEntry . SetPeer ( APeerType : TSynMarkupIfdefPeerType ; ANewPeer : TSynMarkupHighIfDefEntry ):
    assert ( ( ( APeerType = idpOpeningPeer ) and ( NodeType <> idnIfdef ) ) OR ( ( APeerType = idpClosingPeer ) and ( NodeType <> idnEndIf ) ) , 'Invalid peertype (' + dbgs ( APeerType ) + ') for this node' + DebugText + ' NEWNODE=' + ANewPeer . DebugText ( True ) )
    assert ( ( ANewPeer = nil ) OR ( ( APeerType = idpOpeningPeer ) and ( ANewPeer . NodeType <> idnEndIf ) ) OR ( ( APeerType = idpClosingPeer ) and ( ANewPeer . NodeType <> idnIfdef ) ) , 'New peer not allowed for peertype (' + dbgs ( APeerType ) + ') Node:' + DebugText + ' NEWNODE=' + ANewPeer . DebugText ( True ) )
    if FPeers [ APeerType ] = ANewPeer then:
        assert ( ( ANewPeer = nil ) or ( ANewPeer . GetPeer ( ReversePeerType [ APeerType ] ) = self ) , 'Peer does not point back to self. Node:' + DebugText + ' NEWNODE=' + ANewPeer . DebugText ( True ) )
        assert ( ( NodeType in [ idnElse , idnElseIf ] ) or ( FPeers [ idpOpeningPeer ] = nil ) or ( FPeers [ idpClosingPeer ] = nil ) , 'Only ELSE has 2 peers. Node:' + DebugText + ' NEWNODE=' + ANewPeer . DebugText ( True ) )
        exit

    ClearPeerField ( APeerType )

    if ANewPeer = nil then:
        FPeers [ APeerType ] := ANewPeer

        if APeerType = idpOpeningPeer then:
            SetOpeningPeerNodeState ( idnUnknown , idnUnknown )
    else:
        // If new peer is part of another pair, disolve that pair. This may set FPeers[APeerType] = nil, if new pair points to this node
        assert ( ANewPeer . GetPeer ( ReversePeerType [ APeerType ] ) <> self , 'New peer points to this, but was not known by this / link is not bidirectional. Node:' + DebugText + ' NEWNODE=' + ANewPeer . DebugText ( True ) )
        ANewPeer . ClearPeerField ( ReversePeerType [ APeerType ] )

        ANewPeer . FPeers [ ReversePeerType [ APeerType ] ] := Self
        FPeers [ APeerType ] := ANewPeer

        if APeerType = idpClosingPeer then:
            ANewPeer . SetOpeningPeerNodeState ( NodeState , NodeStateForPeer ( ANewPeer . NodeType ) )
        else:
            SetOpeningPeerNodeState ( FPeers [ APeerType ] . NodeState , FPeers [ APeerType ] . NodeStateForPeer ( NodeType ) )
    assert ( ( NodeType in [ idnElse , idnElseIf ] ) or ( FPeers [ idpOpeningPeer ] = nil ) or ( FPeers [ idpClosingPeer ] = nil ) , 'Only ELSE has 2 peers. Node:' + DebugText + ' NEWNODE=' + ANewPeer . DebugText ( True ) )

procedure TSynMarkupHighIfDefEntry . MakeDisabled:
    NodeState := idnDisabled

procedure TSynMarkupHighIfDefEntry . MakeEnabled:
    NodeState := idnEnabled

procedure TSynMarkupHighIfDefEntry . MakeRequested:
    NodeState := idnRequested

procedure TSynMarkupHighIfDefEntry . MakeUnknown:
    NodeState := idnUnknown

function TSynMarkupHighIfDefEntry . IsTemp : Boolean:
    Result := FNodeState in [ idnTempEnabled , idnTempDisabled ]

function TSynMarkupHighIfDefEntry . HasTempOpening : Boolean:
    Result := IsClosing and ( FOpeningPeerNodeState in [ idnTempEnabled , idnTempDisabled ] )

function TSynMarkupHighIfDefEntry . IsOpening : Boolean:
    Result := ( NodeType in [ idnIfdef , idnElseIf , idnElse ] )

function TSynMarkupHighIfDefEntry . IsClosing : Boolean:
    Result := ( NodeType in [ idnElse , idnElseIf , idnEndIf ] )

function TSynMarkupHighIfDefEntry . HasKnownState : Boolean:
    Result := FNodeState in [ idnEnabled , idnDisabled , idnTempEnabled , idnTempDisabled , idnInvalid ]

function TSynMarkupHighIfDefEntry . IsDisabledOpening : Boolean:
    Result := IsOpening and IsDisabled

function TSynMarkupHighIfDefEntry . IsDisabledClosing : Boolean:
    Result := IsClosing and HasDisabledOpening

procedure TSynMarkupHighIfDefEntry . ClearPeerField ( APeerType : TSynMarkupIfdefPeerType ):
    if FPeers [ APeerType ] = nil then:
        exit
    assert ( FPeers [ APeerType ] . GetPeer ( ReversePeerType [ APeerType ] ) = self , 'ClearPeerField(' + dbgs ( APeerType ) + '): Peer does not point back to self. ' + DebugText )

    if APeerType = idpClosingPeer then:
        FPeers [ APeerType ] . SetOpeningPeerNodeState ( idnUnknown , idnUnknown )
    else:
        SetOpeningPeerNodeState ( idnUnknown , idnUnknown )

    FPeers [ APeerType ] . FPeers [ ReversePeerType [ APeerType ] ] := nil
    FPeers [ APeerType ] := nil

procedure TSynMarkupHighIfDefEntry . ApplyNodeStateToLine ( ARemove : Boolean = False ):
    var
        i : Integer
    if ( FLine <> nil ) then:
        i := 1
        if ARemove then:
            i := - 1
        case NodeType of:
            idnIfdef:
                if FNodeState in [ idnDisabled , idnTempDisabled ] then:
                    FLine . DisabledEntryOpenCount := FLine . DisabledEntryOpenCount + i
            idnElse , idnElseIf:
                if FOpeningPeerNodeState in [ idnDisabled , idnTempDisabled ] then:
                    FLine . DisabledEntryCloseCount := FLine . DisabledEntryCloseCount + i
                if FNodeState in [ idnDisabled , idnTempDisabled ] then:
                    FLine . DisabledEntryOpenCount := FLine . DisabledEntryOpenCount + i
            idnEndIf:
                if FOpeningPeerNodeState in [ idnDisabled , idnTempDisabled ] then:
                    FLine . DisabledEntryCloseCount := FLine . DisabledEntryCloseCount + i

    if not ARemove then:
        if FNodeState = idnNotInCode then:
            Include ( FLine . FLineFlags , idlHasNodesNotInCode )
        else if NeedsRequesting then:
            Include ( FLine . FLineFlags , idlHasUnknownNodes )

procedure TSynMarkupHighIfDefEntry . RemoveNodeStateFromLine:
    ApplyNodeStateToLine ( True )

procedure TSynMarkupHighIfDefEntry . SetStartColumn ( AValue : Integer ):
    if FStartColumn = AValue then:
        Exit
    FStartColumn := AValue
    Assert ( AValue > 0 , 'Startcol negative' + DebugText )

procedure TSynMarkupHighIfDefEntry . SetStateByUser ( AValue : Boolean ):
    if AValue then:
        Include ( FNodeFlags , idnStateByUser )
    else:
        Exclude ( FNodeFlags , idnStateByUser )

procedure TSynMarkupHighIfDefEntry . SetNodeType ( ANodeType : TSynMarkupIfdefNodeType ):
    RemoveNodeStateFromLine
    FNodeType := ANodeType
    ApplyNodeStateToLine

function TSynMarkupHighIfDefEntry . DebugText ( Short : Boolean ) : String:
    If Self = nil then:
        exit ( 'NODE IS NIL' )
    Result := Format ( 'Line=%s NType=%s State=%s OpenState=%s Flags=%s ' + ' StartCol=%d EndCol=%d' , [ FLine . DebugText , dbgs ( FNodeType ) , dbgs ( FNodeState ) , dbgs ( FOpeningPeerNodeState ) , dbgs ( FNodeFlags ) , FStartColumn , FEndColumn ] )
    if Short or ( FPeers [ idpOpeningPeer ] = nil ) then:
        Result := Result + ' OpenPeer=' + dbgs ( FPeers [ idpOpeningPeer ] )
    else:
        Result := Result + ' OpenPeer=' + FPeers [ idpOpeningPeer ] . DebugText ( True )

    if Short or ( FPeers [ idpClosingPeer ] = nil ) then:
        Result := Result + ' ClosePeer=' + dbgs ( FPeers [ idpClosingPeer ] )
    else:
        Result := Result + ' OpenPeer=' + FPeers [ idpClosingPeer ] . DebugText ( True )

function TSynMarkupHighIfDefEntry . NodeStateForPeer ( APeerType : TSynMarkupIfdefNodeType ) : TSynMarkupIfdefNodeStateEx:
    const
        NodeStateMap : array [ Boolean ] of TSynMarkupIfdefNodeStateEx = ( idnDisabled , idnEnabled )
        // False, True
        NodeStateTempMap : array [ Boolean ] of TSynMarkupIfdefNodeStateEx = ( idnTempDisabled , idnTempEnabled )
        // False, True
    Result := idnUnknown
    Assert ( ( NodeType <> APeerType ) or ( NodeType = idnElseIf ) , 'NodeStateForPeer: NodeType <> APeerType' + dbgs ( APeerType ) + ' Node:' + DebugText )
    case NodeState of:
        idnEnabled:
            case NodeType of:
                idnIfdef:
                    Result := NodeStateMap [ APeerType = idnEndIf ]
                // idnElse[if] will be idnDisabled;
                idnElseIf:
                    Result := NodeStateMap [ APeerType = idnEndIf ]
                // idnElse[if] will be idnDisabled;
                idnElse:
                    Result := NodeStateMap [ APeerType = idnEndIf ]
                // idnIfdef will be idnDisabled;;
                idnEndIf:
                    Result := idnEnabled
        idnDisabled:
            case NodeType of:
                idnIfdef:
                    Result := NodeStateMap [ APeerType <> idnEndIf ]
                idnElseIf:
                    Result := NodeStateMap [ APeerType <> idnEndIf ]
                idnElse:
                    Result := NodeStateMap [ APeerType <> idnEndIf ]
                idnEndIf:
                    Result := idnDisabled
        idnTempEnabled:
            case NodeType of:
                idnIfdef:
                    Result := NodeStateTempMap [ APeerType = idnEndIf ]
                // idnElse[if] will be idnDisabled;
                idnElseIf:
                    Result := NodeStateTempMap [ APeerType = idnEndIf ]
                // idnElse[if] will be idnDisabled;
                idnElse:
                    Result := NodeStateTempMap [ APeerType = idnEndIf ]
                // idnIfdef will be idnDisabled;;
                idnEndIf:
                    Result := idnTempEnabled
        idnTempDisabled:
            case NodeType of:
                idnIfdef:
                    Result := NodeStateTempMap [ APeerType <> idnEndIf ]
                idnElseIf:
                    Result := NodeStateTempMap [ APeerType <> idnEndIf ]
                idnElse:
                    Result := NodeStateTempMap [ APeerType <> idnEndIf ]
                idnEndIf:
                    Result := idnTempDisabled

constructor TSynMarkupHighIfDefEntry . Create:
    FNodeState := idnUnknown
    FNodeFlags := [ ]

destructor TSynMarkupHighIfDefEntry . Destroy:
    if ( FLine <> nil ) and not ( idlInGlobalClear in FLine . LineFlags ) then:
        NodeState := idnUnknown
        //  RemoveNodeStateFromLine;
        ClearPeers
    inherited Destroy

procedure TSynMarkupHighIfDefEntry . ClearPeers:
    ClearPeerField ( idpOpeningPeer )
    ClearPeerField ( idpClosingPeer )

procedure TSynMarkupHighIfDefEntry . ClearAll:
    ClearPeers
    RemoveNodeStateFromLine
    FNodeFlags := [ ]
    ApplyNodeStateToLine

{ TSynMarkupHighIfDefLinesNode }

function TSynMarkupHighIfDefLinesNode . GetEntry ( AIndex : Integer ) : TSynMarkupHighIfDefEntry:
    Result := FEntries [ AIndex ]

function TSynMarkupHighIfDefLinesNode . GetEntryCapacity : Integer:
    Result := Length ( FEntries )

function TSynMarkupHighIfDefLinesNode . GetId : PtrUInt:
    Result := PtrUInt ( Self )

procedure TSynMarkupHighIfDefLinesNode . SetEntry ( AIndex : Integer ; AValue : TSynMarkupHighIfDefEntry ):
    FEntries [ AIndex ] := AValue
    if AValue <> nil then:
        AValue . Line := Self

procedure TSynMarkupHighIfDefLinesNode . SetEntryCapacity ( AValue : Integer ):
    var
        i , j : Integer
    j := Length ( FEntries )
    if j = AValue then:
        Exit
    for i := j - 1 downto AValue do:
        FreeAndNil ( FEntries [ i ] )
    SetLength ( FEntries , AValue )
    for i := j to AValue - 1 do:
        FEntries [ i ] := nil

procedure TSynMarkupHighIfDefLinesNode . SetEntryCount ( AValue : Integer ):
    if FEntryCount = AValue then:
        Exit
    FEntryCount := AValue
    if EntryCapacity < FEntryCount then:
        EntryCapacity := FEntryCount

procedure TSynMarkupHighIfDefLinesNode . AdjustPositionOffset ( AnAdjustment : integer ):
    Assert ( ( Successor = nil ) or ( GetPosition + AnAdjustment < Successor . GetPosition ) , 'GetPosition + AnAdjustment < Successor.GetPosition ' + DebugText )
    Assert ( ( Precessor = nil ) or ( GetPosition + AnAdjustment > Precessor . GetPosition ) , 'GetPosition + AnAdjustment > Precessor.GetPosition ' + DebugText )
    FPositionOffset := FPositionOffset + AnAdjustment
    if FLeft <> nil then:
        TSynMarkupHighIfDefLinesNode ( FLeft ) . FPositionOffset := TSynMarkupHighIfDefLinesNode ( FLeft ) . FPositionOffset - AnAdjustment
    if FRight <> nil then:
        TSynMarkupHighIfDefLinesNode ( FRight ) . FPositionOffset := TSynMarkupHighIfDefLinesNode ( FRight ) . FPositionOffset - AnAdjustment

function TSynMarkupHighIfDefLinesNode . DebugText : String:
    if self = nil then:
        exit ( 'NODE IN NIL' )
    Result := Format ( 'Pos=%d Flags=%s ECnt=%d LastEOffs=%d ScanEndOffs=%d ' + ' DisEOpen=%d DisEClose=%d' , [ GetPosition , dbgs ( FLineFlags ) , FEntryCount , FLastEntryEndLineOffs , FScanEndOffs , FDisabledEntryOpenCount , FDisabledEntryCloseCount ] )

constructor TSynMarkupHighIfDefLinesNode . Create:
    FSize := 1
    // used for index
    FScanEndOffs := 0

destructor TSynMarkupHighIfDefLinesNode . Destroy:
    inherited Destroy
    MakeDisposed

procedure TSynMarkupHighIfDefLinesNode . MakeDisposed:
    // Also called to clear, on real destroy
    FLineFlags := [ idlDisposed ] + FLineFlags * [ idlInGlobalClear ]
    while EntryCount > 0 do:
        DeletEntry ( EntryCount - 1 , True )
    assert ( ( idlInGlobalClear in LineFlags ) or ( ( FDisabledEntryOpenCount = 0 ) and ( FDisabledEntryCloseCount = 0 ) ) , 'no close count left over' + DebugText )
    FDisabledEntryOpenCount := 0
    FDisabledEntryCloseCount := 0

function TSynMarkupHighIfDefLinesNode . AddEntry ( AIndex : Integer ) : TSynMarkupHighIfDefEntry:
    var
        c : Integer
    c := EntryCount
    EntryCount := c + 1
    assert ( FEntries [ c ] = nil , 'FEntries[c]=nil Aindex=' + IntToStr ( AIndex ) + ' ' + DebugText )
    Result := TSynMarkupHighIfDefEntry . Create
    Result . Line := Self
    if ( AIndex >= 0 ) then:
        Assert ( AIndex <= c , 'Add node index (' + IntToStr ( AIndex ) + ') <= count c=' + IntToStr ( c ) + ' ' + DebugText )
        while c > AIndex do:
            FEntries [ c ] := FEntries [ c - 1 ]
            dec ( c )
    FEntries [ c ] := Result

procedure TSynMarkupHighIfDefLinesNode . DeletEntry ( AIndex : Integer ; AFree : Boolean ):
    Assert ( ( AIndex >= 0 ) and ( AIndex < FEntryCount ) , 'DeletEntry Aindex=' + IntToStr ( AIndex ) + ' ' + DebugText )
    if AFree then:
        FEntries [ AIndex ] . Free
    else:
        FEntries [ AIndex ] := nil
    while AIndex < FEntryCount - 1 do:
        FEntries [ AIndex ] := FEntries [ AIndex + 1 ]
        inc ( AIndex )
    FEntries [ AIndex ] := nil
    dec ( FEntryCount )

procedure TSynMarkupHighIfDefLinesNode . ReduceCapacity:
    EntryCapacity := EntryCount

function TSynMarkupHighIfDefLinesNode . IndexOf ( AEntry : TSynMarkupHighIfDefEntry ) : Integer:
    Result := EntryCount - 1
    while ( Result >= 0 ) and ( Entry [ Result ] <> AEntry ) do:
        dec ( Result )

{ TSynMarkupHighIfDefLinesNodeInfo }

procedure TSynMarkupHighIfDefLinesNodeInfo . SetStartLine ( AValue : Integer ):
    Assert ( FNode <> nil , 'TSynMarkupHighIfDefLinesNodeInfo.SetStartLine has node ' + DebugText )
    if FStartLine = AValue then:
        Exit
    FNode . AdjustPositionOffset ( AValue - FStartLine )
    FStartLine := AValue

function TSynMarkupHighIfDefLinesNodeInfo . DebugText : String:
    Result := ' Startline=' + IntToStr ( FStartLine )
    if FNode <> nil then:
        Result := Result + ' ' + FNode . DebugText
    else:
        Result := Result + ' Node is nil'

function TSynMarkupHighIfDefLinesNodeInfo . GetLineFlags : SynMarkupIfDefLineFlags:
    if not HasNode then:
        exit ( [ ] )
    Result := FNode . LineFlags

function TSynMarkupHighIfDefLinesNodeInfo . GetLastEntryEndLineOffs : Integer:
    if not HasNode then:
        exit ( 0 )
    Result := FNode . LastEntryEndLineOffs

function TSynMarkupHighIfDefLinesNodeInfo . GetLastEntryEndLine : Integer:
    if not HasNode then:
        exit ( 0 )
    Result := StartLine + FNode . LastEntryEndLineOffs

function TSynMarkupHighIfDefLinesNodeInfo . GetEntry ( AIndex : Integer ) : TSynMarkupHighIfDefEntry:
    Assert ( HasNode , 'HasNode for TSynMarkupHighIfDefLinesNodeInfo.GetEntry' + DebugText )
    Result := FNode . Entry [ AIndex ]

function TSynMarkupHighIfDefLinesNodeInfo . GetEntryCount : Integer:
    if not HasNode then:
        exit ( 0 )
    Result := FNode . EntryCount

function TSynMarkupHighIfDefLinesNodeInfo . GetScanEndLine : Integer:
    if not IsValid then:
        exit ( StartLine )
    if ScanEndOffs >= 0 then:
        Result := StartLine + ScanEndOffs
    else:
        Result := StartLine

function TSynMarkupHighIfDefLinesNodeInfo . GetScanEndOffs : Integer:
    if not HasNode then:
        exit ( 0 )
    Result := FNode . ScanEndOffs

procedure TSynMarkupHighIfDefLinesNodeInfo . SetEntry ( AIndex : Integer ; AValue : TSynMarkupHighIfDefEntry ):
    Assert ( HasNode , 'HasNode for TSynMarkupHighIfDefLinesNodeInfo.SetEntry' + DebugText )
    FNode . Entry [ AIndex ] := AValue

procedure TSynMarkupHighIfDefLinesNodeInfo . SetEntryCount ( AValue : Integer ):
    Assert ( HasNode , 'HasNode for TSynMarkupHighIfDefLinesNodeInfo.SetEntryCount' + DebugText )
    FNode . EntryCount := AValue

procedure TSynMarkupHighIfDefLinesNodeInfo . SetLastEntryEndLineOffs ( AValue : Integer ):
    Assert ( HasNode , 'HasNode for TSynMarkupHighIfDefLinesNodeInfo.SetEndLineOffs' + DebugText )
    FNode . LastEntryEndLineOffs := AValue

procedure TSynMarkupHighIfDefLinesNodeInfo . SetScanEndLine ( AValue : Integer ):
    Assert ( HasNode , 'HasNode for TSynMarkupHighIfDefLinesNodeInfo.SetScanEndLine' + DebugText )
    ScanEndOffs := AValue - StartLine

procedure TSynMarkupHighIfDefLinesNodeInfo . SetScanEndOffs ( AValue : Integer ):
    Assert ( HasNode , 'HasNode for TSynMarkupHighIfDefLinesNodeInfo.SetScanEndOffs' + DebugText )
    FNode . ScanEndOffs := AValue

procedure TSynMarkupHighIfDefLinesNodeInfo . ClearInfo:
    FStartLine := 0
    Index := 0
    FNode := nil
    FAtBOL := False
    FAtEOL := False
    ClearNestCache

procedure TSynMarkupHighIfDefLinesNodeInfo . InitForNode ( ANode : TSynMarkupHighIfDefLinesNode ; ALine : Integer ):
    ClearInfo
    FNode := ANode
    FStartLine := ALine

function TSynMarkupHighIfDefLinesNodeInfo . Precessor : TSynMarkupHighIfDefLinesNodeInfo:
    ClearNestCache
    Result . ClearNestCache
    Result . FTree := FTree
    If HasNode then:
        Result . FStartLine := FStartLine
        Result . Index := Index
        Result . FNode := TSynMarkupHighIfDefLinesNode ( FNode . Precessor ( Result . FStartLine , Result . Index ) )
        Result . FAtBOL := not Result . HasNode
        Result . FAtEOL := False
    else if AtEOL then:
        Result . FNode := TSynMarkupHighIfDefLinesNode ( FTree . Last ( Result . FStartLine , Result . Index ) )
        Result . FAtBOL := not Result . HasNode
        Result . FAtEOL := False
    else:
        Result . ClearInfo

function TSynMarkupHighIfDefLinesNodeInfo . Successor : TSynMarkupHighIfDefLinesNodeInfo:
    ClearNestCache
    Result . ClearNestCache
    Result . FTree := FTree
    If HasNode then:
        Result . FStartLine := FStartLine
        Result . Index := Index
        Result . FNode := TSynMarkupHighIfDefLinesNode ( FNode . Successor ( Result . FStartLine , Result . Index ) )
        Result . FAtBOL := False
        Result . FAtEOL := not Result . HasNode
    else if FAtBOL then:
        Result . FNode := TSynMarkupHighIfDefLinesNode ( FTree . First ( Result . FStartLine , Result . Index ) )
        Result . FAtBOL := False
        Result . FAtEOL := not Result . HasNode
    else:
        Result . ClearInfo

procedure TSynMarkupHighIfDefLinesNodeInfo . ClearNestCache:
    FCacheNestMinimum := - 1
    FCacheNestStart := - 1
    FCacheNestEnd := - 1

function TSynMarkupHighIfDefLinesNodeInfo . NestMinimumDepthAtNode : Integer:
    assert ( FTree <> nil , 'NestWinimumDepthAtNode has tree' + DebugText )
    if FCacheNestMinimum < 0 then:
        FCacheNestMinimum := FTree . GetHighLighterWithLines . FoldBlockMinLevel ( ToIdx ( StartLine ) , FOLDGROUP_IFDEF , [ sfbIncludeDisabled ] )
    Result := FCacheNestMinimum

function TSynMarkupHighIfDefLinesNodeInfo . NestDepthAtNodeStart : Integer:
    assert ( FTree <> nil , 'NestDepthAtNodeStart has tree' + DebugText )
    if FCacheNestStart < 0 then:
        FCacheNestStart := FTree . GetHighLighterWithLines . FoldBlockEndLevel ( ToIdx ( StartLine ) - 1 , FOLDGROUP_IFDEF , [ sfbIncludeDisabled ] )
    Result := FCacheNestStart

function TSynMarkupHighIfDefLinesNodeInfo . NestDepthAtNodeEnd : Integer:
    assert ( FTree <> nil , 'NestDepthAtNodeEnd has tree' + DebugText )
    if FCacheNestEnd < 0 then:
        FCacheNestEnd := FTree . GetHighLighterWithLines . FoldBlockEndLevel ( ToIdx ( StartLine ) , FOLDGROUP_IFDEF , [ sfbIncludeDisabled ] )
    Result := FCacheNestEnd

function TSynMarkupHighIfDefLinesNodeInfo . ValidToLine ( const ANextNode : TSynMarkupHighIfDefLinesNodeInfo ) : Integer:
    if not HasNode then:
        exit ( - 1 )
    if not IsValid then:
        exit ( StartLine )

    if ScanEndOffs >= 0 then:
        Result := StartLine + ScanEndOffs
        assert ( ( not ANextNode . HasNode ) or ( Result < ANextNode . StartLine ) , '(ANextNode=nil) or (Result<ANextNode.StartLine)' + DebugText )
    else if ANextNode . HasNode then:
        Result := ANextNode . StartLine - 1
    else:
        Result := StartLine

function TSynMarkupHighIfDefLinesNodeInfo . IsValid : Boolean:
    Result := HasNode and ( idlValid in LineFlags )

procedure TSynMarkupHighIfDefLinesNodeInfo . Invalidate:
    Exclude ( Node . FLineFlags , idlValid )

function TSynMarkupHighIfDefLinesNodeInfo . HasNode : Boolean:
    Result := FNode <> nil

{ TSynMarkupHighIfDefLinesTree }

procedure TSynMarkupHighIfDefLinesTree . IncChangeStep:
    if FChangeStep = high ( FChangeStep ) then:
        FChangeStep := low ( FChangeStep )
    else:
        inc ( FChangeStep )

procedure TSynMarkupHighIfDefLinesTree . SetHighlighter ( AValue : TSynPasSyn ):
    if FHighlighter = AValue then:
        Exit
    FHighlighter := AValue
    Clear

procedure TSynMarkupHighIfDefLinesTree . SetLines ( AValue : TSynEditStringsLinked ):
    if FLines = AValue then:
        Exit

    if FLines <> nil then:
        FLines . RemoveChangeHandler ( senrHighlightChanged , @ DoHighlightChanged )
        FLines . RemoveEditHandler ( @ DoLinesEdited )

    FLines := AValue
    Clear

    if FLines <> nil then:
        FLines . AddChangeHandler ( senrHighlightChanged , @ DoHighlightChanged )
        FLines . AddEditHandler ( @ DoLinesEdited )

procedure TSynMarkupHighIfDefLinesTree . MaybeRequestNodeStates ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ):
    var
        e : TSynMarkupHighIfDefEntry
        i : Integer
        NewState : TSynMarkupIfdefNodeState
    if ( not ( idlHasUnknownNodes in ANode . LineFlags ) ) or ( not Assigned ( FOnNodeStateRequest ) ) or FRequestingNodeState then:
        exit
    Exclude ( ANode . Node . FLineFlags , idlHasUnknownNodes )
    FRequestingNodeState := True
    try:
        i := 0
        while i < ANode . EntryCount do:
            // replace Sender in Markup object
            e := ANode . Entry [ i ]
            if e . NeedsRequesting then:
                NewState := FOnNodeStateRequest ( nil , ANode . StartLine , e . StartColumn , e . NodeState )
                if e . NodeState <> NewState then:
                    IncChangeStep
                e . NodeState := NewState
            inc ( i )
    finally:
        FRequestingNodeState := False

procedure TSynMarkupHighIfDefLinesTree . MaybeValidateNode ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ):
    // TODO: search first
    if not ANode . HasNode then:
        exit
    if ( not ANode . IsValid ) then:
        //debugln(['Validating existing node ', ANode.StartLine, ' - ', ANode.ScanEndLine]);
        ScanLine ( ANode . StartLine , ANode . FNode )
    MaybeRequestNodeStates ( ANode )

procedure TSynMarkupHighIfDefLinesTree . MaybeExtendNodeBackward ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ; AStopAtLine : Integer ):
    var
        Line : Integer
    Assert ( ANode . HasNode , 'ANode.HasNode in MaybeExtendNodeDownwards' + ANode . DebugText + ' Stopline=' + IntToStr ( AStopAtLine ) )
    MaybeValidateNode ( ANode )
    if ( ANode . EntryCount = 0 ) then:
        // ANode is a Scan-Start-Marker and may be extended downto StartLine
        Line := ANode . StartLine
        while Line > AStopAtLine do:
            dec ( Line )
            if CheckLineForNodes ( Line ) then:
                ScanLine ( Line , ANode . FNode )
                if ANode . EntryCount > 0 then:
                    MaybeRequestNodeStates ( ANode )
                    break
        if ANode . StartLine <> Line then:
            //debugln(['EXTEND BACK node ', ANode.StartLine, ' - ', ANode.ScanEndLine, ' TO ', Line]);
            ANode . StartLine := Line

procedure TSynMarkupHighIfDefLinesTree . MaybeExtendNodeForward ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ; var ANextNode : TSynMarkupHighIfDefLinesNodeInfo ; AStopBeforeLine : Integer ):
    var
        Line : Integer
    ANextNode . ClearInfo
    Assert ( ANode . IsValid , 'ANode.IsValid in MaybeExtendNodeForward' )
    if AStopBeforeLine < 0 then:
        AStopBeforeLine := Lines . Count + 1
    // ANode is a Scan-Start-Marker and may be extended downto StartLine
    Line := ANode . StartLine + ANode . ScanEndOffs
    while Line < AStopBeforeLine - 1 do:
        inc ( Line )
        if CheckLineForNodes ( Line ) then:
            ScanLine ( Line , ANextNode . FNode )
            if ANextNode . HasNode then:
                ANextNode . FStartLine := Line
                // directly to field
                ANode . ScanEndLine := Line - 1
                MaybeRequestNodeStates ( ANextNode )
                exit
    // Line is empty, include in offs
    if ANode . ScanEndLine <> Line then:
        //debugln(['EXTEND FORWARD node ', ANode.StartLine, ' - ', ANode.ScanEndLine, ' TO ', Line]);
        ANode . ScanEndLine := Line

function TSynMarkupHighIfDefLinesTree . GetOrInsertNodeAtLine ( ALinePos : Integer ) : TSynMarkupHighIfDefLinesNodeInfo:
    Result := FindNodeAtPosition ( ALinePos , afmPrev )
    // might be multiline
    if ( not Result . HasNode ) then:
        Result := FindNodeAtPosition ( ALinePos , afmCreate )
    else if ( Result . StartLine <> ALinePos ) then:
        if Result . ScanEndLine >= ALinePos then:
            Result . ScanEndLine := ALinePos - 1
        if Result . LastEntryEndLine > ALinePos then:
            Result . LastEntryEndLineOffs := 0
            Assert ( Result . EntryCount > 0 , 'Result.EntryCount > 0 : in Outer Nesting' )
            Result . Entry [ Result . EntryCount - 1 ] . MakeUnknown
            //Result.Entry[Result.EntryCount].MakeUnknown;
            //Result.; xxxxxxxxxxxxxxxxxxxxxxxx TODO invalidate
        Result := FindNodeAtPosition ( ALinePos , afmCreate )

procedure TSynMarkupHighIfDefLinesTree . ConnectPeers ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ; var ANestList : TSynMarkupHighIfDefLinesNodeInfoList ; AOuterLines : TLazEditNestedFoldsList ):
    var
        PeerList : array of TSynMarkupHighIfDefEntry
        // List of Else/Endif in the current line, that where opened in a previous line
        OpenList : array of TSynMarkupHighIfDefEntry
        // List of IfDef/Else in the current line
        CurDepth , MaxListIdx , MinOpenDepth , MaxOpenDepth , MaxPeerDepth , MinPeerDepth : Integer
        i , j , OtherDepth : Integer
        OtherLine : TSynMarkupHighIfDefLinesNodeInfo
        PeerChanged : Boolean
        CurEntry : TSynMarkupHighIfDefEntry

    function OpenIdx ( AIdx : Integer ) : Integer:
        // correct negative idx
        Result := AIdx
        if Result >= 0 then:
            exit
        Result := MaxListIdx + ( - AIdx )

    /// Scan for onel line blocks
    PeerChanged := False
    CurDepth := ANode . NestDepthAtNodeStart
    MinOpenDepth := MaxInt
    MaxOpenDepth := - 1
    MinPeerDepth := MaxInt
    MaxPeerDepth := - 1

    MaxListIdx := CurDepth + ANode . EntryCount + 1
    SetLength ( OpenList , MaxListIdx + ANode . EntryCount )
    SetLength ( PeerList , MaxListIdx )

    for i := 0 to ANode . EntryCount - 1 do:
        CurEntry := ANode . Entry [ i ]
        case CurEntry . NodeType of:
            idnIfdef:
                inc ( CurDepth )
                OpenList [ OpenIdx ( CurDepth ) ] := CurEntry
                // Store IfDef, with Index at end of IfDef (inside block)
                if CurDepth < MinOpenDepth then:
                    MinOpenDepth := CurDepth
                if CurDepth > MaxOpenDepth then:
                    MaxOpenDepth := CurDepth
            idnElse , idnElseIf:
                If CurDepth <= 0 then:
                    //debugln(['Ignoring node with has no opening at all in line ', ANode.StartLine]);

                if ( CurDepth >= MinOpenDepth ) and ( CurDepth <= MaxOpenDepth ) then:
                    // Opening Node on this line
                    assert ( CurDepth = MaxOpenDepth , 'ConnectPeers: Same line peer skips opening node(s)' )
                    case OpenList [ OpenIdx ( CurDepth ) ] . NodeType of:
                        idnIfdef , idnElseIf:
                            if OpenList [ OpenIdx ( CurDepth ) ] . ClosingPeer <> CurEntry then:
                                //Debugln(['New Peer for ',dbgs(OpenList[OpenIdx(CurDepth)].NodeType), ' to else same line']);
                                OpenList [ OpenIdx ( CurDepth ) ] . ClosingPeer := CurEntry
                                PeerChanged := True
                                //dec(MaxOpenDepth); // Will be set with the current entry
                        idnElse:;
                        //DebugLn('Ignoring invalid double else (on same line)');
                else if CurDepth >= 0 then:
                    // Opening Node in previous line
                    PeerList [ CurDepth ] := CurEntry
                    assert ( ( MaxPeerDepth = - 1 ) or ( ( MinPeerDepth <= MaxPeerDepth ) and ( CurDepth = MinPeerDepth - 1 ) ) , 'ConnectPeers: skipped noeds during line scan' )
                    if CurDepth < MinPeerDepth then:
                        MinPeerDepth := CurDepth
                    if CurDepth > MaxPeerDepth then:
                        MaxPeerDepth := CurDepth

                OpenList [ OpenIdx ( CurDepth ) ] := CurEntry
                // Store IfDef, with Index at end of IfDef (inside block)
                if CurDepth < MinOpenDepth then:
                    MinOpenDepth := CurDepth
                if CurDepth > MaxOpenDepth then:
                    MaxOpenDepth := CurDepth
            idnEndIf:
                If CurDepth <= 0 then:
                    //debugln(['Ignoring node with has no opening at all in line', ANode.StartLine]);
                    dec ( CurDepth )
                    continue
                    // This node has no opening node

                if ( CurDepth >= MinOpenDepth ) and ( CurDepth <= MaxOpenDepth ) then:
                    // Opening Node on this line
                    assert ( CurDepth = MaxOpenDepth , 'ConnectPeers: Same line peer skips opening node(s)' )
                    if OpenList [ OpenIdx ( CurDepth ) ] . ClosingPeer <> CurEntry then:
                        //Debugln(['New Peer for ',dbgs(OpenList[OpenIdx(CurDepth)].NodeType), ' to endif same line']);
                        OpenList [ OpenIdx ( CurDepth ) ] . ClosingPeer := CurEntry
                        PeerChanged := True
                    dec ( MaxOpenDepth )
                else:
                    // Opening Node in previous line
                    PeerList [ CurDepth ] := CurEntry
                    assert ( ( MaxPeerDepth = - 1 ) or ( ( MinPeerDepth <= MaxPeerDepth ) and ( CurDepth = MinPeerDepth - 1 ) ) , 'ConnectPeers: skipped noeds during line scan' )
                    if CurDepth < MinPeerDepth then:
                        MinPeerDepth := CurDepth
                    if CurDepth > MaxPeerDepth then:
                        MaxPeerDepth := CurDepth

                dec ( CurDepth )

    // Find peers in previous lines. MinPeerDepth <= 0 have no opening
    // Opening (IfDef) nodes will be connected when there closing node is found.
    for i := MaxPeerDepth downto Max ( MinPeerDepth , 1 ) do:
        // Todo: MAybe optimize, if it can be known that an existing peer link is correct
        //case PeerList[i].NodeType of
        //  idnElse:  if PeerList[i].IfDefPeer <> nil then continue;
        //  idnEndIf: if PeerList[i].ElsePeer  <> nil then continue;
        //end;

        assert ( not ( PeerList [ i ] . NodeType in [ idnIfdef , idnCommentedNode ] ) , 'multi-line peer valid' )

        // AOuterLines is only set while scanning opening lines in front of the 1st visible screenline
        //   (at the start of ValidateRange)
        if ( AOuterLines <> nil ) then:
            if PeerList [ i ] . NodeType in [ idnElse , idnElseIf ] then:
                // todo: find multiply elseif
                j := ToPos ( AOuterLines . NodeLineEx [ i - 1 , 1 ] )
                if j < 0 then:
                    //debugln(['Skipping peer for ELSE with NO IFDEF at depth ', i-1, ' before line ', ANode.StartLine]);
                    continue
                OtherLine := GetOrInsertNodeAtLine ( j )
                MaybeValidateNode ( OtherLine )
            else:
                continue
            // while scanning outerlines, any EndIf can be ignored
        else:
            OtherLine := ANestList . Node [ i ]
        // Todo: keep if same al last loop, and continue at OtherDepth / j

        OtherDepth := OtherLine . NestDepthAtNodeEnd
        j := OtherLine . EntryCount
        while j > 0 do:
            dec ( j )
            if OtherDepth = i then:
                case OtherLine . Entry [ j ] . NodeType of:
                    idnIfdef:
                        assert ( PeerList [ i ] . NodeType in [ idnElse , idnElseIf , idnEndIf ] , 'PeerList[i].NodeType in [idnElse, idnEndIf] for other ifdef' )
                        if PeerList [ i ] . OpeningPeer <> OtherLine . Entry [ j ] then:
                            //Debugln(['New Peer for ',dbgs(PeerList[i].NodeType), ' to ifdef other line']);
                            PeerList [ i ] . OpeningPeer := OtherLine . Entry [ j ]
                            PeerChanged := True
                        j := - 1
                        break
                    idnElse , idnElseIf:
                        assert ( PeerList [ i ] . NodeType in [ idnElse , idnElseIf , idnEndIf ] , 'PeerList[i].NodeType in [idnElse, idnEndIf] for other else' )
                        if ( PeerList [ i ] . NodeType = idnEndIf ) OR ( ( PeerList [ i ] . NodeType in [ idnElseIf , idnElse ] ) and ( OtherLine . Entry [ j ] . NodeType = idnElseIf ) ) then:
                            if PeerList [ i ] . OpeningPeer <> OtherLine . Entry [ j ] then:
                                //Debugln(['New Peer for ',dbgs(PeerList[i].NodeType), ' to else other line']);
                                PeerList [ i ] . OpeningPeer := OtherLine . Entry [ j ]
                                PeerChanged := True
                            j := - 1
                        else:
                            //DebugLn('Ignoring invalid double else');
                        break
            case OtherLine . Entry [ j ] . NodeType of:
                idnIfdef:
                    dec ( OtherDepth )
                idnElse , idnElseIf:;
                //
                idnEndIf:
                    inc ( OtherDepth )

        if j >= 0 then:
            // no peer found
            case PeerList [ i ] . NodeType of:
                idnIfdef:;
                idnElse , idnElseIf:
                    //Debugln(['CLEARING ifdef Peer for ',dbgs(PeerList[i].NodeType)]);
                    PeerList [ i ] . OpeningPeer := nil
                    PeerChanged := True
                    //DoModified;
                idnEndIf:
                    //Debugln(['CLEARING BOTH Peer for ',dbgs(PeerList[i].NodeType)]);
                    PeerList [ i ] . ClearPeers
                    PeerChanged := True
                    //DoModified;

    if PeerChanged then:
        IncChangeStep

procedure TSynMarkupHighIfDefLinesTree . DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String ):

    function IndexOfEntryAfter ( ANode : TSynMarkupHighIfDefLinesNode ; AXPos : Integer ) : Integer:
        var
            Cnt : Integer
        Result := 0
        Cnt := aNode . EntryCount
        while ( Result < Cnt ) and ( ANode . Entry [ Result ] . StartColumn < aBytePos ) do:
            inc ( Result )
        // if LastEntryEndLineOffs = 0, then keep at count. Migth check closing pos of (Result-1)
        if ( Result = Cnt ) and ( ANode . LastEntryEndLineOffs > 0 ) then:
            Result := - 1

    procedure AdjustEntryXPos ( ANode : TSynMarkupHighIfDefLinesNode ; ADiffX : Integer ; AStartIdx : Integer = 0 ; ADestNode : TSynMarkupHighIfDefLinesNode = nil ; AMinXPos : Integer = 1 ):
        var
            Cnt , SkipEndIdx , DestPos , j : Integer
            CurEntry : TSynMarkupHighIfDefEntry
        Cnt := aNode . EntryCount
        if AStartIdx >= Cnt then:
            exit
        if ( aNode . LastEntryEndLineOffs > 0 ) then:
            SkipEndIdx := Cnt - 1
        else:
            SkipEndIdx := - 1

        if ADestNode = nil then:
            for j := AStartIdx to Cnt - 1 do:
                CurEntry := aNode . Entry [ j ]
                assert ( CurEntry . StartColumn >= AMinXPos , 'DoLinesEdited: CurEntry.StartColumn >= AMinXPos' )
                CurEntry . StartColumn := Max ( AMinXPos , CurEntry . StartColumn + ADiffX )
                if ( j <> SkipEndIdx ) then:
                    CurEntry . EndColumn := Max ( CurEntry . StartColumn , CurEntry . EndColumn + ADiffX )
        else:
            DestPos := ADestNode . EntryCount
            ADestNode . EntryCount := DestPos + ( Cnt - AStartIdx )
            for j := AStartIdx to Cnt - 1 do:
                CurEntry := aNode . Entry [ j ]
                aNode . Entry [ j ] := nil
                assert ( CurEntry . StartColumn >= AMinXPos , 'DoLinesEdited: CurEntry.StartColumn >= AMinXPos' )
                CurEntry . StartColumn := Max ( AMinXPos , CurEntry . StartColumn + ADiffX )
                if ( j <> SkipEndIdx ) then:
                    CurEntry . EndColumn := Max ( CurEntry . StartColumn , CurEntry . EndColumn + ADiffX )
                ADestNode . Entry [ DestPos ] := CurEntry
                inc ( DestPos )
            ANode . EntryCount := AStartIdx
            ADestNode . LastEntryEndLineOffs := ANode . LastEntryEndLineOffs
            ANode . LastEntryEndLineOffs := 0

    var
        i , c : Integer
        WorkNode , NextNode , LinePosNode : TSynMarkupHighIfDefLinesNodeInfo
        WorkLine , LineAfterDelete : Integer

    // Line nodes vill be invalidated in DoHighlightChanged
    {$IFDEF WITH_SYN_DEBUG_MARKUP_IFDEF}
    DebugCurTreeForAssert := self
    try:
        {$ENDIF}

        IncChangeStep

        if aLineBrkCnt > 0 then:
            WorkNode := FindNodeAtPosition ( aLinePos - 1 , afmPrev )
            if WorkNode . HasNode then:
                WorkLine := WorkNode . StartLine
                if aLinePos <= WorkNode . LastEntryEndLine then:
                    c := WorkNode . EntryCount - 1
                    assert ( c >= 0 , 'must have node, if LastEntryOffs > 0 [insert lines]' )
                    if ( aLinePos = WorkNode . LastEntryEndLine ) then:
                        if ( WorkNode . Entry [ c ] . EndColumn > aBytePos ) then:
                            WorkNode . LastEntryEndLineOffs := WorkNode . LastEntryEndLineOffs + aLineBrkCnt
                            WorkNode . Entry [ c ] . EndColumn := WorkNode . Entry [ c ] . EndColumn - aBytePos + 1
                    else:
                        WorkNode . LastEntryEndLineOffs := WorkNode . LastEntryEndLineOffs + aLineBrkCnt
                    WorkNode . Entry [ c ] . MakeUnknown
                if aLinePos <= WorkLine + WorkNode . ScanEndOffs then:
                    assert ( aLinePos > WorkLine )
                    WorkNode . ScanEndOffs := aLinePos - WorkLine

            WorkNode := WorkNode . Successor
            if ( not WorkNode . HasNode ) then:
                exit
            WorkLine := WorkNode . StartLine
            NextNode . ClearInfo

            if ( WorkLine > aLinePos ) or ( ( WorkLine = aLinePos ) and ( ( aBytePos <= 1 ) or ( WorkNode . EntryCount = 0 ) or ( WorkNode . Entry [ 0 ] . StartColumn >= aBytePos ) ) ) then:
                // Move Entire Line
                AdjustForLinesInserted ( aLinePos , aLineBrkCnt )
                // Adjust the FIELD directly (the real node already moved)
                WorkNode . FStartLine := WorkNode . FStartLine + aLineBrkCnt
                if ( aBytePos > 1 ) and ( WorkLine = aLinePos ) then:
                    AdjustEntryXPos ( WorkNode . Node , ( - aBytePos ) + 1 )
            else:
                // Move part of Line (or nothing)
                AdjustForLinesInserted ( aLinePos + 1 , aLineBrkCnt )
                if ( WorkLine = aLinePos ) then:
                    i := IndexOfEntryAfter ( WorkNode . Node , aBytePos )
                    if i >= 0 then:
                        NextNode := FindNodeAtPosition ( aLinePos + aLineBrkCnt , afmCreate )
                        AdjustEntryXPos ( WorkNode . Node , ( - aBytePos ) + 1 , i , NextNode . Node )
                        if ( i > 0 ) and ( WorkNode . Entry [ i - 1 ] . EndColumn > aBytePos ) then:
                            WorkNode . LastEntryEndLineOffs := aLineBrkCnt
                            WorkNode . Entry [ i - 1 ] . EndColumn := WorkNode . Entry [ i - 1 ] . EndColumn - aBytePos + 1
                            WorkNode . Entry [ i - 1 ] . MakeUnknown
                    else:
                        assert ( WorkNode . LastEntryEndLineOffs > 0 , 'WorkNode.LastEntryEndLineOffs > 0' )
                        c := WorkNode . EntryCount - 1
                        if ( c >= 0 ) and ( WorkNode . Entry [ c ] . StartColumn < aBytePos ) then:
                            WorkNode . LastEntryEndLineOffs := WorkNode . LastEntryEndLineOffs + aLineBrkCnt
                            WorkNode . Entry [ c ] . MakeUnknown
                else:
                    if aLinePos <= WorkNode . LastEntryEndLine then:
                        c := WorkNode . EntryCount - 1
                        assert ( c >= 0 , 'must have node, if LastEntryOffs > 0 [insert lines]' )
                        if ( aLinePos = WorkNode . LastEntryEndLine ) then:
                            if ( WorkNode . Entry [ c ] . EndColumn > aBytePos ) then:
                                WorkNode . LastEntryEndLineOffs := WorkNode . LastEntryEndLineOffs + aLineBrkCnt
                                WorkNode . Entry [ c ] . EndColumn := WorkNode . Entry [ c ] . EndColumn - aBytePos + 1
                        else:
                            WorkNode . LastEntryEndLineOffs := WorkNode . LastEntryEndLineOffs + aLineBrkCnt
                        WorkNode . Entry [ c ] . MakeUnknown
                    if aLinePos <= WorkLine + WorkNode . ScanEndOffs then:
                        assert ( aLinePos > WorkLine )
                        WorkNode . ScanEndOffs := aLinePos - WorkLine

        else if aLineBrkCnt < 0 then:
            aLineBrkCnt := - aLineBrkCnt
            WorkNode := FindNodeAtPosition ( aLinePos - 1 , afmPrev )
            if WorkNode . HasNode then:
                WorkLine := WorkNode . StartLine
                if aLinePos <= WorkNode . LastEntryEndLine then:
                    c := WorkNode . EntryCount - 1
                    assert ( c >= 0 , 'must have node, if LastEntryOffs > 0 [insert lines]' )
                    if ( aLinePos < WorkNode . LastEntryEndLine ) or ( WorkNode . Entry [ c ] . EndColumn > aBytePos ) then:
                        if aLinePos + aLineBrkCnt > WorkNode . LastEntryEndLine then:
                            WorkNode . Entry [ c ] . EndColumn := 1
                        else if ( aLinePos + aLineBrkCnt = WorkNode . LastEntryEndLine ) then:
                            WorkNode . Entry [ c ] . EndColumn := WorkNode . Entry [ c ] . EndColumn + aBytePos - 1
                        WorkNode . LastEntryEndLineOffs := WorkNode . LastEntryEndLineOffs - aLineBrkCnt
                        WorkNode . Entry [ c ] . MakeUnknown
                if aLinePos <= WorkLine + WorkNode . ScanEndOffs then:
                    assert ( aLinePos > WorkLine )
                    WorkNode . ScanEndOffs := aLinePos - WorkLine

            WorkNode := WorkNode . Successor
            if ( not WorkNode . HasNode ) then:
                exit
            WorkLine := WorkNode . StartLine
            NextNode . ClearInfo

            LinePosNode . ClearInfo
            if ( WorkNode . StartLine = aLinePos ) then:
                LinePosNode := WorkNode
                WorkNode := WorkNode . Successor
            LineAfterDelete := aLinePos + aLineBrkCnt
            while ( WorkNode . HasNode ) and ( WorkNode . StartLine < LineAfterDelete ) do:
                NextNode := WorkNode . Successor
                RemoveLine ( WorkNode . FNode )
                WorkNode := NextNode

            if LinePosNode . HasNode and ( LinePosNode . LastEntryEndLineOffs > 0 ) then:
                c := LinePosNode . EntryCount - 1
                if LinePosNode . LastEntryEndLineOffs < aLineBrkCnt then:
                    LinePosNode . Entry [ c ] . EndColumn := aBytePos
                //  no known end
                else if LinePosNode . LastEntryEndLineOffs = aLineBrkCnt then:
                    LinePosNode . Entry [ c ] . EndColumn := LinePosNode . Entry [ c ] . EndColumn + aBytePos - 1
                LinePosNode . LastEntryEndLineOffs := Max ( 0 , LinePosNode . LastEntryEndLineOffs - aLineBrkCnt )
            if ( WorkNode . StartLine = LineAfterDelete ) then:
                if LinePosNode . HasNode then:
                    AdjustEntryXPos ( WorkNode . Node , aBytePos - 1 , 0 , LinePosNode . Node )
                    RemoveLine ( WorkNode . FNode )
                    WorkNode . ClearInfo
                else:
                    AdjustEntryXPos ( WorkNode . Node , aBytePos - 1 )
                    WorkNode . StartLine := aLinePos

            AdjustForLinesDeleted ( aLinePos + 1 , aLineBrkCnt )
        else:

            WorkNode := FindNodeAtPosition ( aLinePos , afmPrev )
            if ( not WorkNode . HasNode ) then:
                exit
            WorkLine := WorkNode . StartLine

            if aLinePos = WorkLine then:
                i := IndexOfEntryAfter ( WorkNode . Node , aBytePos )
                if i >= 0 then:
                    AdjustEntryXPos ( WorkNode . Node , aCount , i , nil , aBytePos )
                    if ( i > 0 ) and ( WorkNode . Entry [ i - 1 ] . EndColumn > aBytePos ) then:
                        WorkNode . Entry [ i - 1 ] . EndColumn := Max ( aBytePos , WorkNode . Entry [ i - 1 ] . EndColumn + aCount )
                        WorkNode . Entry [ i - 1 ] . MakeUnknown
                    if aCount < 0 then:
                        c := WorkNode . EntryCount - 1
                        while ( ( i < c ) or ( ( i = c ) and ( WorkNode . LastEntryEndLineOffs = 0 ) ) ) and ( WorkNode . Entry [ i ] . EndColumn <= WorkNode . Entry [ i ] . StartColumn ) do:
                            WorkNode . Node . DeletEntry ( i , True )
                            dec ( c )
                        if ( i <= c ) and ( WorkNode . Entry [ i ] . StartColumn < aBytePos ) then:
                            WorkNode . Entry [ i ] . StartColumn := aBytePos
                            WorkNode . Entry [ i ] . MakeUnknown

                WorkNode := WorkNode . Precessor
                if ( not WorkNode . HasNode ) then:
                    exit

            assert ( WorkNode . StartLine < aLinePos )
            WorkLine := WorkNode . StartLine + WorkNode . ScanEndOffs
            if ( WorkLine >= aLinePos ) then:
                WorkNode . ScanEndOffs := aLinePos - 1 - WorkNode . StartLine

            WorkLine := WorkNode . StartLine + WorkNode . LastEntryEndLineOffs
            i := WorkNode . EntryCount - 1
            if ( WorkLine >= aLinePos ) and ( i >= 0 ) then:
                if ( WorkLine = aLinePos ) and ( WorkNode . Entry [ i ] . EndColumn > aBytePos ) then:
                    WorkNode . Entry [ i ] . EndColumn := Max ( aBytePos , WorkNode . Entry [ i ] . EndColumn + aCount )
                WorkNode . Entry [ i ] . MakeUnknown

    {$IFDEF WITH_SYN_DEBUG_MARKUP_IFDEF}
    finally:
        DebugCurTreeForAssert := nil
    {$ENDIF}

procedure TSynMarkupHighIfDefLinesTree . DoHighlightChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer ):
    var
        LinePos : Integer
        WorkNode : TSynMarkupHighIfDefLinesNodeInfo
    IncChangeStep
    // Invalidate. The highlighter should only run once, so no need to collect multply calls
    LinePos := ToPos ( AIndex )
    WorkNode := FindNodeAtPosition ( LinePos , afmPrev )
    if WorkNode . HasNode and ( Max ( WorkNode . ScanEndLine , WorkNode . LastEntryEndLine ) >= LinePos ) then:
        WorkNode . Invalidate
    WorkNode := WorkNode . Successor
    LinePos := LinePos + ACount
    while WorkNode . HasNode and ( WorkNode . StartLine <= LinePos ) do:
        WorkNode . Invalidate
        WorkNode := WorkNode . Successor

function TSynMarkupHighIfDefLinesTree . GetHighLighterWithLines : TSynCustomFoldHighlighter:
    Result := FHighlighter
    if ( Result = nil ) then:
        exit
    Result . CurrentLines := FLines

function TSynMarkupHighIfDefLinesTree . GetHighlighterAttriAtRowColEx ( XY : TPoint ; out Token : string ; out TokenType , Start : Integer ; out Attri : TLazEditTextAttribute ) : boolean:
    var
        PosX , PosY : integer
        Line : string
    PosY := XY . Y - 1
    if Assigned ( Highlighter ) and ( PosY >= 0 ) and ( PosY < FLines . Count ) then:
        Line := FLines [ PosY ]
        fHighlighter . CurrentLines := FLines
        Highlighter . StartAtLineIndex ( PosY )
        PosX := XY . X
        if ( PosX > 0 ) and ( PosX <= Length ( Line ) ) then:
            while not Highlighter . GetEol do:
                Start := Highlighter . GetTokenPos + 1
                Token := Highlighter . GetToken
                if ( PosX >= Start ) and ( PosX < Start + Length ( Token ) ) then:
                    Attri := Highlighter . GetTokenAttribute
                    TokenType := Highlighter . GetTokenKind
                    Result := TRUE
                    exit
                Highlighter . Next
    Token := ''
    Attri := nil
    TokenType := - 1
    Result := FALSE

function TSynMarkupHighIfDefLinesTree . CreateNode ( APosition : Integer ) : TSynSizedDifferentialAVLNode:
    IncChangeStep
    if FDisposedNodes <> nil then:
        Result := FDisposedNodes
        FDisposedNodes := TSynMarkupHighIfDefLinesNode ( Result ) . NextDispose
        TSynMarkupHighIfDefLinesNode ( Result ) . FLineFlags := [ ]
    else:
        Result := TSynMarkupHighIfDefLinesNode . Create

procedure TSynMarkupHighIfDefLinesTree . DisposeNode ( var ANode : TSynSizedDifferentialAVLNode ):
    IncChangeStep
    if FClearing then:
        Include ( TSynMarkupHighIfDefLinesNode ( ANode ) . FLineFlags , idlInGlobalClear )
        inherited DisposeNode ( ANode )
    else:
        TSynMarkupHighIfDefLinesNode ( ANode ) . MakeDisposed
        TSynMarkupHighIfDefLinesNode ( ANode ) . NextDispose := FDisposedNodes
        FDisposedNodes := TSynMarkupHighIfDefLinesNode ( ANode )

procedure TSynMarkupHighIfDefLinesTree . RemoveLine ( var ANode : TSynMarkupHighIfDefLinesNode ):
    RemoveNode ( TSynSizedDifferentialAVLNode ( ANode ) )
    DisposeNode ( TSynSizedDifferentialAVLNode ( ANode ) )

constructor TSynMarkupHighIfDefLinesTree . Create:
    var
        i : TSynMarkupHighIfDefTreeNotifications
    inherited Create
    for i := low ( TSynMarkupHighIfDefTreeNotifications ) to high ( TSynMarkupHighIfDefTreeNotifications ) do:
        FNotifyLists [ i ] := TMethodList . Create

    FRequestingNodeState := False
    MaybeCreateDict
    TheDict . AddReference
    FChangeStep := 0

destructor TSynMarkupHighIfDefLinesTree . Destroy:
    var
        i : TSynMarkupHighIfDefTreeNotifications
    Lines := nil
    inherited Destroy
    TheDict . ReleaseReference
    for i := low ( TSynMarkupHighIfDefTreeNotifications ) to high ( TSynMarkupHighIfDefTreeNotifications ) do:
        FreeAndNil ( FNotifyLists [ i ] )

function TSynMarkupHighIfDefLinesTree . CreateOpeningList : TLazEditNestedFoldsList:
    Result := TLazEditNestedFoldsList . Create ( FLines , FHighlighter )
    Result . ResetFilter
    Result . Clear
    //Result.Line :=
    Result . FoldGroup := FOLDGROUP_IFDEF
    Result . FoldFlags := [ sfbIncludeDisabled ]
    Result . IncludeOpeningOnLine := False

procedure TSynMarkupHighIfDefLinesTree . DiscardOpeningList ( AList : TLazEditNestedFoldsList ):
    AList . Free

function TSynMarkupHighIfDefLinesTree . CheckLineForNodes ( ALine : Integer ) : Boolean:
    var
        m , e : Integer
        LineText , LineTextLower : String
        h : TSynCustomFoldHighlighter
    h := GetHighLighterWithLines
    m := h . FoldBlockMinLevel ( ToIdx ( ALine ) , FOLDGROUP_IFDEF , [ sfbIncludeDisabled ] )
    e := h . FoldBlockEndLevel ( ToIdx ( ALine ) , FOLDGROUP_IFDEF , [ sfbIncludeDisabled ] )
    Result := ( m < e )

    if not Result then:
        LineText := Lines [ ToIdx ( ALine ) ]
        if LineText = '' then:
            exit
        LineTextLower := LowerCase ( LineText )
        Result := TheDict . Dict . Search ( @ LineTextLower [ 1 ] , Length ( LineTextLower ) , nil ) <> nil

procedure TSynMarkupHighIfDefLinesTree . ScanLine ( ALine : Integer ; var ANodeForLine : TSynMarkupHighIfDefLinesNode ; ACheckOverlapOnCreateLine : Boolean ):
    var
        FoldNodeInfoList : TLazEditFoldNodeInfoList
        LineTextLower : String
        LineLen , NodesAddedCnt : Integer
        LineNeedsReq , LineChanged , HasUncommentedNodes : Boolean

    function FindCloseCurlyBracket ( StartX : Integer ; out ALineOffs : Integer ; ASearchComment : Boolean = False ; AMaxLine : Integer = - 1 ) : Integer:
        var
            len , i , c , tk , x : Integer
            dummy : String
            attr : TLazEditTextAttribute
            r : TSynCustomHighlighterRange
            f : TRangeStates
        Result := StartX
        ALineOffs := 0

        c := Lines . Count
        i := ALine

        while ( i <= c ) do:
            len := Length ( Lines [ ToIdx ( i ) ] )
            if len > 0 then:
                GetHighlighterAttriAtRowColEx ( Point ( StartX , i ) , dummy , tk , x , attr )
                Result := x + Length ( dummy ) - 1
                if Result < len - 1 then:
                    exit
                r := TSynCustomHighlighterRange ( Highlighter . GetRange )
                f := TRangeStates ( Integer ( PtrUInt ( r . RangeType ) ) )
                if ASearchComment then:
                    if ( f * [ rsAnsi , rsBor ] = [ ] ) or ( ( AMaxLine > 0 ) and ( i > AMaxLine ) ) then:
                        exit
                else if not ( rsDirective in f ) then:
                    exit

            inc ( i )
            inc ( ALineOffs )
            StartX := 1

        Result := - 1
        exit

    function IsCommentedIfDef ( AEntry : TSynMarkupHighIfDefEntry ) : Boolean:
        var
            i , j , k , FoundOffs , LastLineOffs : Integer
            s : String
        i := AEntry . StartColumn
        Result := ( i <= length ( LineTextLower ) ) and ( LineTextLower [ i ] = '{' ) and ( ( AEntry . NodeType in [ idnIfdef , idnElseIf , idnCommentedNode ] ) or ( AEntry . StateByUser ) ) and ( AEntry . HasKnownState )
        if not Result then:
            exit

        j := AEntry . EndColumn
        LastLineOffs := AEntry . Line . LastEntryEndLineOffs
        if ( idnMultiLineTag in AEntry . NodeFlags ) then:
            s := Lines [ ToIdx ( ALine + LastLineOffs ) ]
        else:
            s := LineTextLower
        Result := ( j - 1 <= length ( s ) ) and ( j > 1 ) and ( s [ j - 1 ] = '}' ) and ( TheDict . GetMatchAtChar ( @ LineTextLower [ i ] , LineLen + 1 - i ) in [ 1 , 4 ] )
        // Old closing is inside the comment?

        if Result then:
            k := FindCloseCurlyBracket ( i + 1 , FoundOffs , True , ALine + LastLineOffs ) + 1
            Result := ( LastLineOffs < FoundOffs ) or ( ( LastLineOffs = FoundOffs ) and ( j < k ) )

            //if Result then // FoundOffs is evaluated
            //  Result :=
            //   ((not (idnMultiLineTag in AEntry.NodeFlags)) and (FoundOffs = 0)) or
            //   ((idnMultiLineTag in AEntry.NodeFlags) and (o = AEntry.Line.LastEntryEndLineOffs));

    function GetEntry ( ALogStart , ALogEnd , ALineOffs : Integer ; AType : TSynMarkupIfdefNodeType ) : TSynMarkupHighIfDefEntry:
        var
            i : Integer
            e : TSynMarkupHighIfDefEntry
        if ANodeForLine = nil then:
            if ACheckOverlapOnCreateLine then:
                ANodeForLine := GetOrInsertNodeAtLine ( ALine ) . Node
            else:
                ANodeForLine := FindNodeAtPosition ( ALine , afmCreate ) . FNode
            ANodeForLine . EntryCapacity := FoldNodeInfoList . Count
            LineChanged := True
        if NodesAddedCnt >= ANodeForLine . EntryCount then:
            Result := ANodeForLine . AddEntry
            LineNeedsReq := True
            LineChanged := True
        else:
            Result := nil

            // Check for comments
            i := NodesAddedCnt
            while ( i < ANodeForLine . EntryCount - 1 ) do:
                e := ANodeForLine . Entry [ i ]
                if e . StartColumn >= ALogStart then:
                    break
                if IsCommentedIfDef ( e ) then:
                    // commented Ifdef or ElseIf
                    //debugln('Found commented node');
                    LineChanged := LineChanged or ( i - 1 >= NodesAddedCnt )
                    while i - 1 >= NodesAddedCnt do:
                        ANodeForLine . DeletEntry ( i - 1 , True )
                        dec ( i )
                    inc ( NodesAddedCnt )
                    e . MakeCommented
                inc ( i )
            // Check if existing node matches
            if i < ANodeForLine . EntryCount then:
                Result := ANodeForLine . Entry [ i ]
                if ( ( Result . NodeType = AType ) or ( ( Result . NodeType = idnCommentedNode ) and ( Result . UncommentedNodeType = AType ) ) ) and ( Result . StartColumn = ALogStart ) and ( Result . EndColumn = ALogEnd ) and ( ( idnMultiLineTag in Result . NodeFlags ) = ( ALineOffs > 0 ) ) and ( ( ALineOffs = 0 ) or ( ALineOffs = ANodeForLine . LastEntryEndLineOffs ) ) then:
                    // Does match exactly, keep as is
                    //DebugLn(['++++ KEEPING NODE ++++ ', ALine, ' ', dbgs(AType), ': ', ALogStart, ' - ', ALogEnd]);
                    Result . MakeUnCommented
                    if not LineNeedsReq then:
                        LineNeedsReq := Result . NeedsRequesting
                    if i > NodesAddedCnt then:
                        // Delete the skipped notes
                        dec ( i )
                        LineChanged := LineChanged or ( i >= NodesAddedCnt )
                        while i >= NodesAddedCnt do:
                            ANodeForLine . DeletEntry ( i , True )
                            dec ( i )
                else:
                    Result := nil

            If Result = nil then:
                // No matching node found
                LineChanged := True
                if ANodeForLine . Entry [ NodesAddedCnt ] . StartColumn < ALogEnd then:
                    Result := ANodeForLine . Entry [ NodesAddedCnt ]
                else:
                    Result := ANodeForLine . AddEntry ( NodesAddedCnt )
                Result . ClearAll
                Result . SetNodeType ( AType )
                LineNeedsReq := True
        if not ( idnCommented in Result . FNodeFlags ) then:
            HasUncommentedNodes := True
        inc ( NodesAddedCnt )
        Result . StartColumn := ALogStart
        Result . EndColumn := ALogEnd
        Result . SetNodeType ( AType )

    var
        fn , fn2 : TLazEditFoldNodeInfo
        LogStartX , LogEndX , LineOffs : Integer
        Entry : TSynMarkupHighIfDefEntry
        i , c : Integer
        //RelNestDepth, RelNestDepthNext: Integer;
        NType : TSynMarkupIfdefNodeType
    //NestComments := Highlighter.NestedComments;
    LineNeedsReq := False
    LineChanged := False
    HasUncommentedNodes := False
    FoldNodeInfoList := GetHighLighterWithLines . FoldNodeInfo [ ToIdx ( ALine ) ]
    FoldNodeInfoList . AddReference
    FoldNodeInfoList . ActionFilter := [ ]
    //[sfaOpen, sfaClose];
    FoldNodeInfoList . GroupFilter := FOLDGROUP_IFDEF

    if ( ANodeForLine <> nil ) and ( ANodeForLine . EntryCapacity < FoldNodeInfoList . Count ) then:
        ANodeForLine . EntryCapacity := FoldNodeInfoList . Count
    NodesAddedCnt := 0
    LineOffs := 0
    //RelNestDepthNext := 0;

    LineTextLower := LowerCase ( Lines [ ToIdx ( ALine ) ] )
    LineLen := Length ( LineTextLower )

    Entry := nil
    i := - 1
    LogEndX := 0
    c := FoldNodeInfoList . Count - 1
    while i < c do:
        inc ( i )
        fn := FoldNodeInfoList [ i ]
        if fn . FoldAction * [ sfaInvalid , sfaLastLineClose ] <> [ ] then:
            continue

        LogStartX := ToPos ( fn . LogXStart ) - 1
        // LogXStart is at "$", we need "{"
        if ( LogStartX < 1 ) or ( LogStartX > LineLen ) then:
            assert ( false , '(LogStartX < 1) or (LogStartX > LineLen) LogX=' + IntToStr ( LogStartX ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
            continue
        //    assert(LogStartX >= LogEndX, 'ifdef xpos found before end of previous ifdef');

        LogEndX := FindCloseCurlyBracket ( LogStartX + 1 , LineOffs ) + 1
        //RelNestDepth := RelNestDepthNext;
        case TheDict . GetMatchAtChar ( @ LineTextLower [ LogStartX ] , LineLen + 1 - LogStartX ) of:
            1:
                // ifdef
                assert ( sfaOpen in fn . FoldAction , 'sfaOpen in fn.FoldAction LogX=' + IntToStr ( LogStartX ) + ' FldAct=' + dbgs ( fn . FoldAction ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
                NType := idnIfdef
                //inc(RelNestDepthNext);
            2:
                // else
                assert ( i < c , '$ELSE i < c LogX=' + IntToStr ( LogStartX ) + ' FldAct=' + dbgs ( fn . FoldAction ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
                inc ( i )
                fn2 := FoldNodeInfoList [ i ]
                assert ( sfaClose in fn . FoldAction , 'sfaClose in fn.FoldAction LogX=' + IntToStr ( LogStartX ) + ' FldAct=' + dbgs ( fn . FoldAction ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
                assert ( sfaOpen in fn2 . FoldAction , 'sfaOpen in fn2.FoldAction LogX=' + IntToStr ( LogStartX ) + ' FldAct=' + dbgs ( fn . FoldAction ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
                assert ( fn . LogXStart = fn2 . LogXStart , 'sfaOpen in fn2.FoldAction LogX=' + IntToStr ( LogStartX ) + ' FldAct=' + dbgs ( fn . FoldAction ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
                NType := idnElse
            3:
                // endif
                assert ( sfaClose in fn . FoldAction , 'sfaOpen in fn.FoldAction LogX=' + IntToStr ( LogStartX ) + ' FldAct=' + dbgs ( fn . FoldAction ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
                NType := idnEndIf
                //dec(RelNestDepthNext);
            4:
                // ElseIf
                assert ( i < c , '$ELSE i < c LogX=' + IntToStr ( LogStartX ) + ' FldAct=' + dbgs ( fn . FoldAction ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
                inc ( i )
                fn2 := FoldNodeInfoList [ i ]
                assert ( sfaClose in fn . FoldAction , 'sfaClose in fn.FoldAction LogX=' + IntToStr ( LogStartX ) + ' FldAct=' + dbgs ( fn . FoldAction ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
                assert ( sfaOpen in fn2 . FoldAction , 'sfaOpen in fn2.FoldAction LogX=' + IntToStr ( LogStartX ) + ' FldAct=' + dbgs ( fn . FoldAction ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
                assert ( fn . LogXStart = fn2 . LogXStart , 'sfaOpen in fn2.FoldAction LogX=' + IntToStr ( LogStartX ) + ' FldAct=' + dbgs ( fn . FoldAction ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
                NType := idnElseIf
            else:
                assert ( false , 'not found ifdef LogX=' + IntToStr ( LogStartX ) + ' FldAct=' + dbgs ( fn . FoldAction ) + ' Line=' + IntToStr ( ALine ) + ' Txt=' + LineTextLower )
                continue

        Entry := GetEntry ( LogStartX , LogEndX , LineOffs , NType )
        //Entry.FRelativeNestDepth := RelNestDepth;

        if LineOffs > 0 then:
            break

    // LineOffs now has the value of the last node / or zero, if there is no node
    if ( ANodeForLine <> nil ) and ( ANodeForLine . LastEntryEndLineOffs <> LineOffs ) then:
        LineNeedsReq := True
        LineChanged := True
        ANodeForLine . LastEntryEndLineOffs := LineOffs
        if Entry <> nil then:
            if LineOffs > 0 then:
                Include ( Entry . FNodeFlags , idnMultiLineTag )
            else:
                Exclude ( Entry . FNodeFlags , idnMultiLineTag )

    FoldNodeInfoList . ReleaseReference
    if ANodeForLine <> nil then:
        Include ( ANodeForLine . FLineFlags , idlValid )
        if ( NodesAddedCnt > 0 ) and LineNeedsReq then:
            Include ( ANodeForLine . FLineFlags , idlHasUnknownNodes )
        if HasUncommentedNodes then:
            exclude ( ANodeForLine . FLineFlags , idlAllNodesCommented )
        else:
            include ( ANodeForLine . FLineFlags , idlAllNodesCommented )
        // Check for commented ifdef
        i := ANodeForLine . EntryCount - 1
        while i >= NodesAddedCnt do:
            if IsCommentedIfDef ( ANodeForLine . Entry [ i ] ) then:
                ANodeForLine . Entry [ i ] . MakeCommented
                inc ( NodesAddedCnt )
            else:
                ANodeForLine . DeletEntry ( i , True )
                LineChanged := True
            dec ( i )
        ANodeForLine . EntryCount := NodesAddedCnt
        ANodeForLine . ReduceCapacity
        ANodeForLine . ScanEndOffs := Max ( 0 , LineOffs - 1 )
    if LineChanged then:
        IncChangeStep

procedure TSynMarkupHighIfDefLinesTree . ValidateRange ( AStartLine , AEndLine : Integer ; OuterLines : TLazEditNestedFoldsList ):
    var
        NestList : TSynMarkupHighIfDefLinesNodeInfoList
        NotInCodeLowLevel : Integer

    procedure FixNodePeers ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ):
        if ANode . EntryCount = 0 then:
            exit
        ConnectPeers ( ANode , NestList )
        NestList . PushNodeLine ( ANode )

    procedure ApplyNotInCodeFlagToNode ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ):
        if Anode . HasNode and ( ANode . NestDepthAtNodeStart >= NotInCodeLowLevel ) then:
            Include ( ANode . Node . FLineFlags , idlNotInCodeToUnknown )

    procedure CheckNodeForAppNotInCodeFlag ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ):
        if not ANode . HasNode then:
            exit
        if idlNotInCodeToUnknownReq in ANode . LineFlags then:
            NotInCodeLowLevel := Min ( NotInCodeLowLevel , ANode . NestMinimumDepthAtNode )

    procedure FinishNodeForAppNotInCodeFlag ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ):
        if not ANode . HasNode then:
            exit
        if idlNotInCodeToUnknownReq in ANode . LineFlags then:
            NotInCodeLowLevel := Min ( NotInCodeLowLevel , ANode . NestMinimumDepthAtNode )
        ANode . Node . FLineFlags := ANode . Node . FLineFlags - [ idlNotInCodeToUnknown , idlNotInCodeToUnknownReq ]

    procedure CheckNextNodeForEmpty ( var ANode : TSynMarkupHighIfDefLinesNodeInfo ; ABeforeLineOnly : integer = - 1 ):
        var
            n : TSynMarkupHighIfDefLinesNode
        (* TODO: keep state info on commented nodes.*)
        if not ANode . HasNode then:
            exit
        if ( ABeforeLineOnly > 0 ) and ( ANode . StartLine >= ABeforeLineOnly ) then:
            exit
        MaybeValidateNode ( ANode )
        // maybe skip node states?
        while ( ANode . EntryCount = 0 ) or ( idlAllNodesCommented in ANode . LineFlags ) do:
            n := ANode . Node
            ANode := ANode . Successor
            while n . EntryCount > 0 do:
                n . DeletEntry ( 0 , True )
            RemoveLine ( n )
            if not ANode . HasNode then:
                exit
            if ( ABeforeLineOnly > 0 ) and ( ANode . StartLine >= ABeforeLineOnly ) then:
                exit
            MaybeValidateNode ( ANode )

    var
        NextNode , Node , TmpNode : TSynMarkupHighIfDefLinesNodeInfo
        i , j , NodeValidTo : Integer
        SkipPeers : Boolean
    {$IFDEF WITH_SYN_DEBUG_MARKUP_IFDEF}
    DebugCurTreeForAssert := self
    try:
        {$ENDIF}
        TmpNode . FTree := Self

        NotInCodeLowLevel := MaxInt
        Node . ClearInfo
        (*** Outer Nesting ***)
        OuterLines . Line := ToIdx ( AStartLine )
        For i := 0 to OuterLines . Count - 1 do:
            j := ToPos ( OuterLines . NodeLine [ i ] )
            Node := GetOrInsertNodeAtLine ( j )
            ApplyNotInCodeFlagToNode ( Node )
            Assert ( CheckLineForNodes ( j ) , 'CheckLineForNodes(j) : in Outer Nesting' )
            MaybeValidateNode ( Node )
            //    FixNodePeers(Node);
            ConnectPeers ( Node , NestList , OuterLines )
            FinishNodeForAppNotInCodeFlag ( Node )
            NestList . PushNodeLine ( Node )

        (*** Find or create a node for StartLine ***)
        // Todo use node from outer, if possible
        //if (not node.HasNode) or (Node.StartLine + Node.ScanEndOffs < AStartLine) then
        Node := FindNodeAtPosition ( AStartLine , afmPrev )
        // might be multiline
        MaybeValidateNode ( Node )

        //debugln(['Validate RANGE ', AStartLine, ' - ', AEndLine,' -- 1st node ', Node.StartLine, ' - ', Node.ScanEndLine]);
        NextNode := Node . Successor
        CheckNextNodeForEmpty ( NextNode , Node . LastEntryEndLine )
        assert ( ( not NextNode . HasNode ) or ( AStartLine < NextNode . StartLine ) , 'AStartLine < NextNode.StartLine' )

        if ( not Node . HasNode ) or ( AStartLine > Node . ValidToLine ( NextNode ) ) then:
            // Node does not cover startline
            if NextNode . HasNode and ( NextNode . EntryCount = 0 ) then:
                // NextNode is/was a Start-Of-Scan marker
                if ( not NextNode . IsValid ) then:
                    Node := NextNode
                    Node . StartLine := AStartLine
                    NextNode := Node . Successor
                else if ( NextNode . StartLine <= AEndLine ) then:
                    //CheckNodeForAppNotInCodeFlag(Node);
                    //ApplyNotInCodeFlagToNode(NextNode);
                    MaybeExtendNodeBackward ( NextNode , AStartLine )
                    //FinishNodeForAppNotInCodeFlag(NextNode);
                    if NextNode . StartLine = AStartLine then:
                        Node := NextNode
                        NextNode := Node . Successor

            MaybeValidateNode ( Node )
            CheckNextNodeForEmpty ( NextNode , Node . LastEntryEndLine )
            if ( not Node . HasNode ) or ( AStartLine > Node . ValidToLine ( NextNode ) ) then:
                Node := FindNodeAtPosition ( AStartLine , afmCreate )
                NextNode := Node . Successor
        // If node starts before AStartLine, then it must be in the OuterNodes
        SkipPeers := Node . StartLine < AStartLine
        // NO peer info available, if node starts before startline
        ApplyNotInCodeFlagToNode ( Node )
        MaybeValidateNode ( Node )
        assert ( ( AStartLine >= Node . StartLine ) and ( AStartLine <= Node . StartLine + Node . ScanEndLine ) , 'AStartLine is in Node' )

        (*** Node is at StartLine, NextNode is set --- Scan to Endline ***)

        CheckNextNodeForEmpty ( NextNode , Node . LastEntryEndLine )
        while ( Node . HasNode ) and ( NextNode . HasNode ) and ( Node . ValidToLine ( NextNode ) < AEndLine ) and ( NextNode . StartLine <= AEndLine ) do:
            Assert ( Node . IsValid , 'Node.IsValid while "Scan to Endline"' )
            if not SkipPeers then:
                FixNodePeers ( Node )
            SkipPeers := False
            FinishNodeForAppNotInCodeFlag ( Node )
            ApplyNotInCodeFlagToNode ( NextNode )

            MaybeValidateNode ( NextNode )
            NodeValidTo := Node . ValidToLine ( NextNode )
            MaybeExtendNodeBackward ( NextNode , NodeValidTo + 1 )
            assert ( NextNode . StartLine > NodeValidTo , 'NextNode.StartLine > NodeValidTo' )

            TmpNode . ClearInfo
            MaybeExtendNodeForward ( Node , TmpNode , NextNode . StartLine )
            assert ( NextNode . StartLine > Node . ScanEndLine , 'NextNode.StartLine > Node.ScanEndLine' )

            if NextNode . StartLine = Node . ScanEndLine + 1 then:
                Assert ( not TmpNode . HasNode , 'not TmpNode.HasNode' )
                if NextNode . EntryCount = 0 then:
                    // Merge nodes
                    Node . ScanEndOffs := Node . ScanEndOffs + NextNode . ScanEndOffs + 1
                    RemoveLine ( NextNode . FNode )
                    NextNode := Node . Successor
                    // Do NOT FixNodePeers again for Node
                    SkipPeers := True
                else:
                    Node := NextNode
                    NextNode := Node . Successor
                CheckNextNodeForEmpty ( NextNode , Node . LastEntryEndLine )
                continue

            // scan gap
            Assert ( TmpNode . HasNode , 'TmpNode.HasNode' )
            Assert ( NextNode . EntryCount > 0 , 'NextNode.EntryCount > 0' )
            Node := TmpNode
            CheckNextNodeForEmpty ( NextNode , Node . LastEntryEndLine )
            if not NextNode . HasNode then:
                break
            TmpNode . ClearInfo
            while Node . ScanEndLine + 1 < NextNode . StartLine do:
                MaybeExtendNodeForward ( Node , TmpNode , NextNode . StartLine )
                if not TmpNode . HasNode then:
                    break
                FixNodePeers ( Node )
                assert ( Node . ScanEndLine + 1 < NextNode . StartLine , 'Scan gap still before next node' )
                Node := TmpNode
                TmpNode . ClearInfo
            assert ( Node . ScanEndLine + 1 = NextNode . StartLine , 'Scan gap has reached next node' )
            assert ( NextNode . Node = Node . Successor . Node , 'NextNode = Node.Successor' )
            assert ( NextNode . StartLine = Node . Successor . StartLine , 'NextNode = Node.Successor / start' )
            NextNode := Node . Successor
            // TODO: not needed
            CheckNextNodeForEmpty ( NextNode , Node . LastEntryEndLine )

        assert ( Node . HasNode )
        if not SkipPeers then:
            FixNodePeers ( Node )
        FinishNodeForAppNotInCodeFlag ( Node )

        while Node . ScanEndLine < AEndLine do:
            MaybeExtendNodeForward ( Node , TmpNode , AEndLine + 1 )
            if not TmpNode . HasNode then:
                break
            assert ( Node . ScanEndLine < AEndLine , 'Scan gap still before AEndLine' )
            Node := TmpNode
            TmpNode . ClearInfo

            FixNodePeers ( Node )
        assert ( Node . ScanEndLine >= AEndLine , 'Scan gap has reached AEndLine' )

        // Check for existing nodes nested in NotInCodeLowLevel
        if NotInCodeLowLevel < MaxInt then:
            Node := Node . Successor
            while Node . HasNode do:
                if Node . NestDepthAtNodeStart >= NotInCodeLowLevel then:
                    ApplyNotInCodeFlagToNode ( Node )
                    MaybeValidateNode ( Node )
                    FinishNodeForAppNotInCodeFlag ( Node )
                Node := Node . Successor

    {$IFDEF WITH_SYN_DEBUG_MARKUP_IFDEF}
    finally:
        DebugCurTreeForAssert := nil
    {$ENDIF}

procedure TSynMarkupHighIfDefLinesTree . SetNodeState ( ALinePos , AstartPos : Integer ; AState : TSynMarkupIfdefNodeState ):
    var
        Node : TSynMarkupHighIfDefLinesNodeInfo
        e , e2 : TSynMarkupHighIfDefEntry
        LineNeedReq : Boolean
        i : Integer
    Node := FindNodeAtPosition ( ALinePos , afmNil )
    if not ( Node . HasNode and Node . IsValid ) then:
        ScanLine ( ALinePos , Node . FNode , True )
        if Node . HasNode then:
            Node . FStartLine := ALinePos
            // directly to field
        else:
            DebugLn ( [ 'SetNodeState did not find a node (ScanLine) ' , ALinePos , '/' , 'AstartPos' , AstartPos , ' ' , dbgs ( AState ) , ' #' , copy ( Lines [ ALinePos - 1 ] , 1 , 20 ) ] )
            //assert(false, 'SetNodeState did not find a node (ScanLine)');
            exit

    i := Node . EntryCount
    if i = 0 then:
        DebugLn ( [ 'SetNodeState did not find a node (zero entries)' , ALinePos , '/' , 'AstartPos' , AstartPos , ' ' , dbgs ( AState ) , ' #' , copy ( Lines [ ALinePos - 1 ] , 1 , 20 ) ] )
        exit
    //assert(i > 0, 'SetNodeState did not find a node (zero entries)');
    e := nil
    LineNeedReq := False
    repeat:
        dec ( i )
        e2 := Node . Entry [ i ]
        if e2 . StartColumn = AstartPos then:
            e := e2
        else:
            LineNeedReq := LineNeedReq or e2 . NeedsRequesting
    until ( i = 0 ) or ( e <> nil )

    //assert(e <> nil, 'SetNodeState did not find a node (no matching entry)');
    if ( e = nil ) then:
        DebugLn ( [ 'SetNodeState did not find a matching node ' , ALinePos , '/' , 'AstartPos' , AstartPos , ' ' , dbgs ( AState ) , ' #' , copy ( Lines [ ALinePos - 1 ] , 1 , 20 ) ] )
    //assert(e.NodeType in [idnIfdef, idnElseIf], 'SetNodeState did not find a node (e.NodeType <> idnIfdef)');
    //if (e = nil) or not(e.NodeType in [idnIfdef, idnElseIf]) then
    if ( e <> nil ) and ( e . NodeType in [ idnCommentedNode ] ) then:
        DebugLn ( [ 'SetNodeState did find a COMMENTED node ' , ALinePos , '/' , 'AstartPos' , AstartPos , ' ' , dbgs ( AState ) , ' #' , copy ( Lines [ ALinePos - 1 ] , 1 , 20 ) ] )
        exit
    if ( e = nil ) then:
        exit

    if e . NodeState <> AState then:
        IncChangeStep
        if FLockTreeCount = 0 then:
            FNotifyLists [ itnChanged ] . CallNotifyEvents ( Self )
        //DebugLn([ 'SetNodeState ', ALinePos, '/', 'AstartPos', AstartPos, ' ', dbgs(AState)]);
    e . NodeState := AState
    e . StateByUser := True
    // ignored by ifdef

    dec ( i )
    // Assume the node, just set does not need requesting
    while ( i >= 0 ) and ( not LineNeedReq ) do:
        e2 := Node . Entry [ i ]
        LineNeedReq := LineNeedReq or e2 . NeedsRequesting
        dec ( i )

    if not LineNeedReq then:
        Exclude ( Node . Node . FLineFlags , idlHasUnknownNodes )

procedure TSynMarkupHighIfDefLinesTree . DebugPrint ( Flat : Boolean ):
    function PeerLine ( AEntry : TSynMarkupHighIfDefEntry ) : string:
        if AEntry = nil then:
            exit ( '- ' )
        Result := Format ( '%2d/%2d (%10s)' , [ AEntry . Line . GetPosition , AEntry . StartColumn , dbgs ( PtrUInt ( AEntry ) ) ] )

    function PeerLines ( AEntry : TSynMarkupHighIfDefEntry ) : string:
        Result := '>>p1: ' + PeerLine ( AEntry . FPeers [ idpOpeningPeer ] ) + ' >>p2: ' + PeerLine ( AEntry . FPeers [ idpClosingPeer ] )

    procedure DebugPrintNode ( ANode : TSynMarkupHighIfDefLinesNode ; PreFix , PreFixOne : String ):
        function DbgsLine ( ANode : TSynMarkupHighIfDefLinesNode ) : String:
            Result := 'nil'
            if ANode <> nil then:
                Result := IntToStr ( ANode . GetPosition )
        var
            i : Integer
        DebugLn ( [ PreFixOne , 'Line=' , ANode . GetPosition , ' ScannedTo=' , ANode . ScanEndOffs , ' Cnt=' , ANode . EntryCount , ' EndLine=' , ANode . LastEntryEndLineOffs , ' Flags=' , dbgs ( ANode . LineFlags ) , ' D-Open=' , ANode . DisabledEntryOpenCount , ' D-Close=' , ANode . DisabledEntryCloseCount ] )
        for i := 0 to ANode . EntryCount - 1 do:
            //'  p1=', PeerLine(ANode.Entry[i].FPeer1),
            //'  p2=', PeerLine(ANode.Entry[i].FPeer2)
            DebugLn ( Format ( '%s%s%s x1-x2=%2d - %2d %6s %8s flg=%12s %s' , [ PreFix , ' # ' , dbgs ( PtrUInt ( ANode . Entry [ i ] ) ) , ANode . Entry [ i ] . StartColumn , ANode . Entry [ i ] . EndColumn , dbgs ( ANode . Entry [ i ] . NodeType ) , dbgs ( ANode . Entry [ i ] . NodeState ) , dbgs ( ANode . Entry [ i ] . NodeFlags ) , PeerLines ( ANode . Entry [ i ] ) ] ) )
        if Flat then:
            exit
        if ANode . FLeft <> nil then:
            DebugPrintNode ( TSynMarkupHighIfDefLinesNode ( ANode . FLeft ) , PreFix + ' ' , PreFix + 'L: ' )
        if ANode . FRight <> nil then:
            DebugPrintNode ( TSynMarkupHighIfDefLinesNode ( ANode . FRight ) , PreFix + ' ' , PreFix + 'R: ' )
    var
        i : Integer
        n : TSynMarkupHighIfDefLinesNode
    if Flat then:
        i := 1
        n := TSynMarkupHighIfDefLinesNode ( First )
        while n <> nil do:
            DebugPrintNode ( n , ' ' , format ( '%3d ' , [ i ] ) )
            n := TSynMarkupHighIfDefLinesNode ( n . Successor )
            inc ( i )
    else:
        DebugPrintNode ( TSynMarkupHighIfDefLinesNode ( FRoot ) , '' , '' )

procedure TSynMarkupHighIfDefLinesTree . RegisterNotification ( AReason : TSynMarkupHighIfDefTreeNotifications ; AHandler : TNotifyEvent ):
    FNotifyLists [ AReason ] . Add ( TMethod ( AHandler ) )

procedure TSynMarkupHighIfDefLinesTree . UnRegisterNotification ( AReason : TSynMarkupHighIfDefTreeNotifications ; AHandler : TNotifyEvent ):
    FNotifyLists [ AReason ] . Remove ( TMethod ( AHandler ) )

procedure TSynMarkupHighIfDefLinesTree . LockTree:
    inc ( FLockTreeCount )

procedure TSynMarkupHighIfDefLinesTree . UnLockTree:
    assert ( FLockTreeCount > 0 , 'UnLockTree < 0' )
    if FLockTreeCount = 1 then:
        FNotifyLists [ itnUnlocking ] . CallNotifyEvents ( Self )
    dec ( FLockTreeCount )
    if FLockTreeCount = 0 then:
        FNotifyLists [ itnUnlocked ] . CallNotifyEvents ( Self )

procedure TSynMarkupHighIfDefLinesTree . Clear:
    var
        n : TSynSizedDifferentialAVLNode
    FClearing := True
    inherited Clear
    while FDisposedNodes <> nil do:
        n := FDisposedNodes
        FDisposedNodes := TSynMarkupHighIfDefLinesNode ( n ) . NextDispose
        n . Free
    FClearing := False

function TSynMarkupHighIfDefLinesTree . FindNodeAtPosition ( ALine : Integer ; AMode : TSynSizedDiffAVLFindMode ) : TSynMarkupHighIfDefLinesNodeInfo:
    Result {%H-} . ClearInfo
    Result . FTree := Self
    Result . FNode := TSynMarkupHighIfDefLinesNode ( FindNodeAtPosition ( ALine , AMode , Result . FStartLine , Result . Index ) )
    if Result . FNode = nil then:
        Result . FAtBOL := AMode = afmPrev
        Result . FAtEOL := AMode = afmNext

{ TSynEditMarkupIfDef }

procedure TSynEditMarkupIfDef . DoTreeUnlocking ( Sender : TObject ):
    var
        LastLine : Integer
    Assert ( FPaintLock = 0 , 'DoTreeUnlocked in paintlock' )

    if ( not SynEdit . IsVisible ) or ( not HasEnabledMarkup ) or ( Highlighter = nil ) then:
        exit

    LastLine := SynEdit . PartialBottomLine + 1
    // TODO: is +1 needed
    FAdjustedTop := ToIdx ( TopLine )
    PrepareHighlighter

    if FMarkupNodes . HasEnabledMarkup then:
        while ( FAdjustedTop > 0 ) and Highlighter . IsLineStartingInDirective ( FAdjustedTop ) and ( not ( Highlighter . FoldBlockMinLevel ( FAdjustedTop , FOLDGROUP_IFDEF , [ sfbIncludeDisabled ] ) < Highlighter . FoldBlockEndLevel ( FAdjustedTop , FOLDGROUP_IFDEF , [ sfbIncludeDisabled ] ) ) ) do:
            dec ( FAdjustedTop )
    FAdjustedTop := ToPos ( FAdjustedTop )
    if FAdjustedTop <> TopLine then:
        DebugLn ( [ 'FAdjustedTop=' , FAdjustedTop , ' top=' , TopLine ] )

    if ( FLastValidTopLine <= TopLine ) and ( FLastValidLastLine >= LastLine ) and ( FLastValidTreeStep = FIfDefTree . ChangeStep ) then:
        exit

    // TODO: assert synedit does not change
    //DebugLn(['TSynEditMarkupIfDef.DoTreeUnlocking', TopLine, ' - ', LastLine]);
    FOuterLines . Clear
    // TODO: invalidate acording to actual lines edited
    FIfDefTree . ValidateRange ( TopLine , LastLine , FOuterLines )

procedure TSynEditMarkupIfDef . DoTreeUnlocked ( Sender : TObject ):
    var
        LastLine : Integer

    function IndexOfLastNodeAtLevel ( ALevel : Integer ; ANode : TSynMarkupHighIfDefLinesNode ; ADownFromIndex : Integer ; var ADownFromLevel : Integer ) : Integer:
        Result := ADownFromIndex
        repeat:
            case ANode . Entry [ Result ] . NodeType of:
                idnIfdef:
                    dec ( ADownFromLevel )
                idnEndIf:
                    inc ( ADownFromLevel )
                idnElse , idnElseIf:
                    if ADownFromLevel <= ALevel + 1 then:
                        dec ( ADownFromLevel )
            if ( ADownFromLevel <= ALevel ) then:
                exit
            dec ( Result )
        until ( Result < 0 )

    function GetValidClosingPeer ( AEntry : TSynMarkupHighIfDefEntry ) : TSynMarkupHighIfDefEntry:
        Result := AEntry . ClosingPeer
        // if the Result line is not valid, then it ends after the visible area (otherwise it would have a valid line)
        If ( Result <> nil ) and not ( idlValid in Result . Line . LineFlags ) then:
            Result := nil

    function EntryToPointAtBegin ( Entry : TSynMarkupHighIfDefEntry ; Line : Integer ) : TPoint:
        Result . y := Line
        Result . x := Entry . StartColumn

    function EntryToPointAtEnd ( Entry : TSynMarkupHighIfDefEntry ; Line : Integer ) : TPoint:
        Result . y := Line
        if idnMultiLineTag in Entry . NodeFlags then:
            Result . y := Line + Entry . Line . LastEntryEndLineOffs
        Result . x := Entry . EndColumn

    var
        ScanNodes , ScanDisNode , ScanEnaNode , ScanTmpDisNode , ScanTmpEnaNode : Boolean

    procedure AddNodeMatch ( Entry1 : TSynMarkupHighIfDefEntry ; Line1 : Integer ):
        var
            P1 , P2 : TPoint
            i : Integer
        P1 := EntryToPointAtBegin ( Entry1 , Line1 )
        P2 := EntryToPointAtEnd ( Entry1 , Line1 )
        i := 0

        if Entry1 . IsOpening then:
            if Entry1 . IsDisabled then:
                if Entry1 . IsTemp then:
                    if ScanTmpDisNode then:
                        i := i or MARKUP_TEMP_DISABLED
                else:
                    if ScanDisNode then:
                        i := i or MARKUP_DISABLED
            else if Entry1 . IsEnabled then:
                if Entry1 . IsTemp then:
                    if ScanTmpEnaNode then:
                        i := i or MARKUP_TEMP_ENABLED
                else:
                    if ScanEnaNode then:
                        i := i or MARKUP_ENABLED

        if Entry1 . IsClosing and ( not MarkOnlyOpeningNodes ) then:
            if Entry1 . HasDisabledOpening then:
                if Entry1 . IsTempClosing then:
                    if ScanTmpDisNode then:
                        i := i or MARKUP_TEMP_DISABLED
                else:
                    if ScanDisNode then:
                        i := i or MARKUP_DISABLED
            else if Entry1 . HasEnabledOpening then:
                if Entry1 . IsTempClosing then:
                    if ScanTmpEnaNode then:
                        i := i or MARKUP_TEMP_ENABLED
                else:
                    if ScanEnaNode then:
                        i := i or MARKUP_ENABLED

        if i <> 0 then:
            FMarkupNodes . AddMatch ( P1 , P2 , False , False , i )

    procedure AddRangeMatch ( Entry1 : TSynMarkupHighIfDefEntry ; Line1 : Integer ; Entry2 : TSynMarkupHighIfDefEntry ; Line2 : Integer ):
        var
            P1 , P2 : TPoint
        P1 := EntryToPointAtEnd ( Entry1 , Line1 )
        if Entry2 <> nil then:
            P2 := EntryToPointAtBegin ( Entry2 , Line2 )
        else:
            P2 := point ( 1 , LastLine + 1 )

        // Entry1 always is an opening node.
        if ( Entry1 . IsDisabled ) then:
            if ( Entry1 . IsTemp ) then:
                FMarkupTemp . AddMatch ( P1 , P2 , FAlse , Entry2 = nil , MARKUP_DEFAULT )
            else:
                AddMatch ( P1 , P2 , False , Entry2 = nil , MARKUP_DEFAULT )
        else if ( Entry1 . IsEnabled ) then:
            if ( Entry1 . IsTemp ) then:
                FMarkupEnabledTemp . AddMatch ( P1 , P2 , FAlse , Entry2 = nil , MARKUP_DEFAULT )
            else:
                FMarkupEnabled . AddMatch ( P1 , P2 , False , Entry2 = nil , MARKUP_DEFAULT )

    procedure AddRangeIfNotNil ( AnOpenEntry : TSynMarkupHighIfDefEntry ; AnOpenLine : Integer ; out AClosePeerEntry : TSynMarkupHighIfDefEntry ; out AClosePeerLine : Integer ):
        AClosePeerEntry := nil
        AClosePeerLine := - 1
        if AnOpenEntry = nil then:
            exit
        AClosePeerEntry := GetValidClosingPeer ( AnOpenEntry )
        If ( AClosePeerEntry <> nil ) then:
            // Disabled to end of display or beyond (end of validated)
            AClosePeerLine := AClosePeerEntry . Line . GetPosition
        assert ( ( AClosePeerEntry = nil ) or ( ( AClosePeerLine >= FAdjustedTop ) ) , 'outernode finish early' )
        // Should not reach here

        AddRangeMatch ( AnOpenEntry , AnOpenLine , AClosePeerEntry , AClosePeerLine )

    var
        ScanDisRange , ScanEnaRange , ScanTmpDisRange , ScanTmpEnaRange : Boolean
        DisableOpenEntry , DisabledCloseEntry , EnableOpenEntry , EnableCloseEntry : TSynMarkupHighIfDefEntry
        TmpDisableOpenEntry , TmpDisabledCloseEntry , TmpEnableOpenEntry , TmpEnableCloseEntry : TSynMarkupHighIfDefEntry
        DisabledCloseLinePos , EnableCloseLinePos , TmpDisabledCloseLinePos , TmpEnableCloseLinePos : Integer

    function NeedDisableOpen : Boolean:
        Result := ScanDisRange and ( DisableOpenEntry = nil )
    function NeedEnableOpen : Boolean:
        Result := ScanEnaRange and ( EnableOpenEntry = nil ) and ( DisableOpenEntry = nil ) and ( TmpDisableOpenEntry = nil )
        // Do not show enblade, intside a disabled
    function NeedTmpDisableOpen : Boolean:
        Result := ScanTmpDisRange and ( TmpDisableOpenEntry = nil )
    function NeedTmpEnableOpen : Boolean:
        Result := ScanTmpEnaRange and ( TmpEnableOpenEntry = nil ) and ( DisableOpenEntry = nil ) and ( TmpDisableOpenEntry = nil )

    procedure SetNil ( var AOpenEntry , ACloseEntry : TSynMarkupHighIfDefEntry ; var ALine : Integer ):
        AOpenEntry := nil
        ACloseEntry := nil
        ALine := 0

    var
        CacheIdx : Array [ 0 .. 3 ] of Integer
        CacheEntry : Array [ 0 .. 3 ] of TSynMarkupHighIfDefEntry

    procedure ClearIdxCache:
        var
            i : Integer
        for i := 0 to 3 do:
            CacheEntry [ i ] := nil
    function IndexOfEntry ( AEntry : TSynMarkupHighIfDefEntry ; ACache : Integer ) : Integer:
        if CacheEntry [ ACache ] = AEntry then:
            exit ( CacheIdx [ ACache ] )
        Result := AEntry . Line . IndexOf ( AEntry )
        CacheEntry [ ACache ] := AEntry
        CacheIdx [ ACache ] := Result
    function IndexOfDisabledClose : Integer:
        // cache 0
        Result := IndexOfEntry ( DisabledCloseEntry , 0 )
    function IndexOfEnableClose : Integer:
        // cache 1
        Result := IndexOfEntry ( EnableCloseEntry , 1 )
    function IndexOfTmpDisabledClose : Integer:
        // cache 2
        Result := IndexOfEntry ( TmpDisabledCloseEntry , 2 )
    function IndexOfTmpEnableClose : Integer:
        // cache 3
        Result := IndexOfEntry ( TmpEnableCloseEntry , 3 )

    procedure FindNextScanPos ( var ANodeInfo : TSynMarkupHighIfDefLinesNodeInfo ; var AFirstIdx : Integer ):
        var
            CurFoundLine : Integer
        procedure SetResultFor ( AEntry : TSynMarkupHighIfDefEntry ; ALine : Integer ):
            CurFoundLine := ALine
            Assert ( ( not ANodeInfo . HasNode ) or ( ANodeInfo . StartLine <= ALine ) , 'FindNextScanPos goes backward' )
            ANodeInfo . InitForNode ( AEntry . Line , ALine )
            AFirstIdx := ANodeInfo . Node . IndexOf ( DisabledCloseEntry ) + 1
        procedure MaybeSetNil ( var AOpenEntry , ACloseEntry : TSynMarkupHighIfDefEntry ; var ALine : Integer ; ACacheNo : Integer ):
            if ( ALine < CurFoundLine ) or ( ( ALine = CurFoundLine ) and ( IndexOfEntry ( ACloseEntry , ACacheNo ) < AFirstIdx ) ) then:
                AOpenEntry := nil
                ACloseEntry := nil
                ALine := 0
        if NeedDisableOpen or NeedEnableOpen or NeedTmpDisableOpen or NeedTmpEnableOpen or ScanNodes then:
            exit
        // can not skip ahead

        // assert: all nodes must end after ANodeInfo/AFirstIdx
        CurFoundLine := - 1

        if ScanDisNode and ( DisabledCloseEntry <> nil ) then:
            SetResultFor ( DisabledCloseEntry , DisabledCloseLinePos )

        if ScanEnaNode and ( EnableCloseEntry <> nil ) then:
            if ( CurFoundLine < 0 ) or ( EnableCloseLinePos < CurFoundLine ) then:
                SetResultFor ( EnableCloseEntry , EnableCloseLinePos )
            else if ( EnableCloseLinePos = CurFoundLine ) then:
                assert ( ANodeInfo . HasNode and ( ANodeInfo . Node = EnableCloseEntry . Line ) , 'ANodeInfo.HasNode and (ANodeInfo.Node = EnableCloseEntry.Line)' )
                if IndexOfEnableClose < AFirstIdx then:
                    AFirstIdx := IndexOfEnableClose

        if ScanTmpDisNode and ( TmpDisabledCloseEntry <> nil ) then:
            if ( CurFoundLine < 0 ) or ( TmpDisabledCloseLinePos < CurFoundLine ) then:
                SetResultFor ( TmpDisabledCloseEntry , TmpDisabledCloseLinePos )
            else if ( TmpDisabledCloseLinePos = CurFoundLine ) then:
                assert ( ANodeInfo . HasNode and ( ANodeInfo . Node = TmpDisabledCloseEntry . Line ) , 'ANodeInfo.HasNode and (ANodeInfo.Node = TmpDisabledCloseEntry.Line)' )
                if IndexOfTmpDisabledClose < AFirstIdx then:
                    AFirstIdx := IndexOfTmpDisabledClose

        if ScanTmpEnaNode and ( TmpEnableCloseEntry <> nil ) then:
            if ( CurFoundLine < 0 ) or ( TmpEnableCloseLinePos < CurFoundLine ) then:
                SetResultFor ( TmpEnableCloseEntry , TmpEnableCloseLinePos )
            else if ( TmpEnableCloseLinePos = CurFoundLine ) then:
                assert ( ANodeInfo . HasNode and ( ANodeInfo . Node = TmpEnableCloseEntry . Line ) , 'ANodeInfo.HasNode and (ANodeInfo.Node = TmpEnableCloseEntry.Line)' )
                if IndexOfTmpEnableClose < AFirstIdx then:
                    AFirstIdx := IndexOfTmpEnableClose

        if CurFoundLine < 0 then:
            ANodeInfo . ClearInfo
            // FStartLine = 0
            ANodeInfo . FStartLine := - 1
            // all nodes, end behind visible area
        else:
            MaybeSetNil ( DisableOpenEntry , DisabledCloseEntry , DisabledCloseLinePos , 0 )
            MaybeSetNil ( EnableOpenEntry , EnableCloseEntry , EnableCloseLinePos , 1 )
            MaybeSetNil ( TmpDisableOpenEntry , TmpDisabledCloseEntry , TmpDisabledCloseLinePos , 2 )
            MaybeSetNil ( TmpEnableOpenEntry , TmpEnableCloseEntry , TmpEnableCloseLinePos , 3 )

    var
        NestLvl , NestLvlLow , FoundLvl , CurLine , EndLvl , FirstEntryIdx : Integer
        j : Integer
        NodeInfo : TSynMarkupHighIfDefLinesNodeInfo
        Node : TSynMarkupHighIfDefLinesNode
        Entry : TSynMarkupHighIfDefEntry
        EntryFound : Boolean
    Assert ( FPaintLock = 0 , 'DoTreeUnlocked in paintlock' )

    if ( not SynEdit . IsVisible ) then:
        exit
    if ( Highlighter = nil ) or ( not HasEnabledMarkup ) then:
        FIfDefTree . Clear
        if Matches . Count > 0 then:
            InvalidateSynLines ( TopLine , SynEdit . PartialBottomLine )
        Matches . Count := 0
        exit

    PrepareHighlighter
    LastLine := SynEdit . PartialBottomLine + 1
    // TODO: is +1 needed
    if ( FLastValidTopLine <= TopLine ) and ( FLastValidLastLine >= LastLine ) and ( FLastValidTreeStep = FIfDefTree . ChangeStep ) then:
        exit

    FLastValidTopLine := TopLine
    FLastValidLastLine := LastLine
    FLastValidTreeStep := FIfDefTree . ChangeStep

    {$IFDEF WITH_SYN_DEBUG_MARKUP_IFDEF}
    try:
        DebugCurTreeForAssert := FIfDefTree
        try:
            {$ENDIF}
            //debugln(['TSynEditMarkupIfDef.DoTreeUnlocked ', TopLine, ' - ', LastLine]);

            ScanDisRange := MarkupInfoDisabled . IsEnabled
            ScanEnaRange := MarkupInfoEnabled . IsEnabled
            ScanTmpDisRange := MarkupInfoTempDisabled . IsEnabled
            ScanTmpEnaRange := MarkupInfoTempEnabled . IsEnabled

            ScanDisNode := MarkupInfoNodeDisabled . IsEnabled
            ScanEnaNode := MarkupInfoNodeEnabled . IsEnabled
            ScanTmpDisNode := MarkupInfoTempNodeDisabled . IsEnabled
            ScanTmpEnaNode := MarkupInfoTempNodeEnabled . IsEnabled
            ScanNodes := ScanDisNode or ScanEnaNode or ScanTmpDisNode or ScanTmpEnaNode

            StartMatchScan
            FMarkupEnabled . StartMatchScan
            FMarkupTemp . StartMatchScan
            FMarkupEnabledTemp . StartMatchScan
            FMarkupNodes . StartMatchScan
            ClearIdxCache

            // *** Check outerlines, for node that goes into visible area
            DisableOpenEntry := nil
            EnableOpenEntry := nil
            TmpDisableOpenEntry := nil
            TmpEnableOpenEntry := nil
            DisabledCloseEntry := nil
            EnableCloseEntry := nil
            TmpDisabledCloseEntry := nil
            TmpEnableCloseEntry := nil

            NestLvl := - 1
            while ( NestLvl < FOuterLines . Count - 1 ) and ( NeedDisableOpen or NeedEnableOpen or NeedTmpDisableOpen or NeedTmpDisableOpen ) do:
                inc ( NestLvl )

                CurLine := ToPos ( FOuterLines . NodeLine [ NestLvl ] )
                NestLvlLow := NestLvl
                while ( NestLvl < FOuterLines . Count - 1 ) and ( ToPos ( FOuterLines . NodeLine [ NestLvl + 1 ] ) = CurLine ) do:
                    inc ( NestLvl )

                NodeInfo := FIfDefTree . FindNodeAtPosition ( CurLine , afmNil )
                Node := NodeInfo . Node
                assert ( NodeInfo . HasNode , 'ValidateMatches: No node for outerline' )

                //if NodeInfo.Node.DisabledEntryOpenCount <= NodeInfo.Node.DisabledEntryCloseCount then
                //  continue;

                EndLvl := NodeInfo . NestDepthAtNodeEnd
                FoundLvl := NestLvl
                j := IndexOfLastNodeAtLevel ( FoundLvl , Node , Node . EntryCount - 1 , EndLvl )
                while ( j >= 0 ) do:
                    Entry := Node . Entry [ j ]
                    dec ( FoundLvl )
                    if Entry . IsTempOpening then:
                        if Entry . IsDisabledOpening and NeedTmpDisableOpen then:
                            TmpDisableOpenEntry := Entry
                        if Entry . IsEnabled and NeedTmpEnableOpen then:
                            TmpEnableOpenEntry := Entry
                    else:
                        if Entry . IsDisabledOpening and NeedDisableOpen then:
                            DisableOpenEntry := Entry
                        if Entry . IsEnabled and NeedEnableOpen then:
                            EnableOpenEntry := Entry
                    if FoundLvl < NestLvlLow then:
                        break
                    j := IndexOfLastNodeAtLevel ( FoundLvl , Node , j , EndLvl )
            // while

            AddRangeIfNotNil ( DisableOpenEntry , CurLine , DisabledCloseEntry , DisabledCloseLinePos )
            AddRangeIfNotNil ( EnableOpenEntry , CurLine , EnableCloseEntry , EnableCloseLinePos )
            AddRangeIfNotNil ( TmpDisableOpenEntry , CurLine , TmpDisabledCloseEntry , TmpDisabledCloseLinePos )
            AddRangeIfNotNil ( TmpEnableOpenEntry , CurLine , TmpEnableCloseEntry , TmpEnableCloseLinePos )

            // *** END Check outerlines, for node that goes into visible area
            // *** if found, then it is in DisableOpenEntry and DisabledCloseEntry

            FirstEntryIdx := 0
            if ScanNodes then:
                // FAdjustedTop
                NodeInfo := FIfDefTree . FindNodeAtPosition ( FAdjustedTop , afmNext )
                //while NodeInfo.HasNode and (NodeInfo.EntryCount = 0) do
                //  NodeInfo := NodeInfo.Successor;
                Node := NodeInfo . Node
                if ( Node <> nil ) and ( NodeInfo . StartLine < TopLine ) then:
                    FirstEntryIdx := Node . EntryCount - 1
                // May be visible
            else:
                // Not scanning nodes
                NodeInfo . ClearInfo
                FindNextScanPos ( NodeInfo , FirstEntryIdx )
                if ( not NodeInfo . HasNode ) and ( NodeInfo . StartLine = 0 ) then:
                    NodeInfo := FIfDefTree . FindNodeAtPosition ( TopLine , afmNext )
                    Node := NodeInfo . Node
                    FirstEntryIdx := 0
                Node := NodeInfo . Node
            CurLine := NodeInfo . StartLine

            while ( Node <> nil ) and ( CurLine <= LastLine ) do:
                while FirstEntryIdx < Node . EntryCount do:
                    EntryFound := False
                    Entry := Node . Entry [ FirstEntryIdx ]
                    inc ( FirstEntryIdx )

                    if ScanNodes then:
                        AddNodeMatch ( Entry , CurLine )

                    if Entry = DisabledCloseEntry then:
                        SetNil ( DisableOpenEntry , DisabledCloseEntry , DisabledCloseLinePos )
                    if Entry = EnableCloseEntry then:
                        SetNil ( EnableOpenEntry , EnableCloseEntry , EnableCloseLinePos )
                    if Entry = TmpDisabledCloseEntry then:
                        SetNil ( TmpDisableOpenEntry , TmpDisabledCloseEntry , TmpDisabledCloseLinePos )
                    if Entry = TmpEnableCloseEntry then:
                        SetNil ( TmpEnableOpenEntry , TmpEnableCloseEntry , TmpEnableCloseLinePos )

                    if NeedDisableOpen and ( not Entry . IsTemp ) and Entry . IsDisabledOpening then:
                        DisableOpenEntry := Entry
                        DisabledCloseEntry := GetValidClosingPeer ( DisableOpenEntry )
                        if DisabledCloseEntry <> nil then:
                            if DisabledCloseEntry . Line = Node then:
                                DisabledCloseLinePos := CurLine
                            else:
                                DisabledCloseLinePos := DisabledCloseEntry . Line . GetPosition
                        assert ( ( DisabledCloseEntry = nil ) or ( DisabledCloseLinePos >= CurLine ) , 'Node goes backward' )
                        AddRangeMatch ( DisableOpenEntry , CurLine , DisabledCloseEntry , DisabledCloseLinePos )
                        EntryFound := True

                    if NeedEnableOpen and ( not Entry . IsTemp ) and Entry . IsEnabled and Entry . IsOpening then:
                        EnableOpenEntry := Entry
                        EnableCloseEntry := GetValidClosingPeer ( EnableOpenEntry )
                        if EnableCloseEntry <> nil then:
                            if EnableCloseEntry . Line = Node then:
                                EnableCloseLinePos := CurLine
                            else:
                                EnableCloseLinePos := EnableCloseEntry . Line . GetPosition
                        assert ( ( EnableCloseEntry = nil ) or ( EnableCloseLinePos >= CurLine ) , 'Node goes backward' )
                        AddRangeMatch ( EnableOpenEntry , CurLine , EnableCloseEntry , EnableCloseLinePos )
                        EntryFound := True

                    if NeedTmpDisableOpen and ( Entry . IsTemp ) and Entry . IsDisabledOpening then:
                        TmpDisableOpenEntry := Entry
                        TmpDisabledCloseEntry := GetValidClosingPeer ( TmpDisableOpenEntry )
                        if TmpDisabledCloseEntry <> nil then:
                            if TmpDisabledCloseEntry . Line = Node then:
                                TmpDisabledCloseLinePos := CurLine
                            else:
                                TmpDisabledCloseLinePos := TmpDisabledCloseEntry . Line . GetPosition
                        assert ( ( TmpDisabledCloseEntry = nil ) or ( TmpDisabledCloseLinePos >= CurLine ) , 'Node goes backward' )
                        AddRangeMatch ( TmpDisableOpenEntry , CurLine , TmpDisabledCloseEntry , TmpDisabledCloseLinePos )
                        EntryFound := True

                    if NeedTmpEnableOpen and ( Entry . IsTemp ) and Entry . IsEnabled and Entry . IsOpening then:
                        TmpEnableOpenEntry := Entry
                        TmpEnableCloseEntry := GetValidClosingPeer ( TmpEnableOpenEntry )
                        if TmpEnableCloseEntry <> nil then:
                            if TmpEnableCloseEntry . Line = Node then:
                                TmpEnableCloseLinePos := CurLine
                            else:
                                TmpEnableCloseLinePos := TmpEnableCloseEntry . Line . GetPosition
                        assert ( ( TmpEnableCloseEntry = nil ) or ( TmpEnableCloseLinePos >= CurLine ) , 'Node goes backward' )
                        AddRangeMatch ( TmpEnableOpenEntry , CurLine , TmpEnableCloseEntry , TmpEnableCloseLinePos )
                        EntryFound := True

                    if EntryFound then:
                        FindNextScanPos ( NodeInfo , FirstEntryIdx )
                        Node := NodeInfo . Node
                        CurLine := NodeInfo . StartLine
                        if Node = nil then:
                            break
                // while FirstEntryIdx < Node.EntryCount do

                NodeInfo := NodeInfo . Successor
                if not NodeInfo . HasNode then:
                    break
                CurLine := NodeInfo . StartLine
                Node := NodeInfo . Node
                FirstEntryIdx := 0
            // while

            // delete remaining matchdata
            FMarkupEnabled . EndMatchScan ( LastLine )
            FMarkupTemp . EndMatchScan ( LastLine )
            FMarkupEnabledTemp . EndMatchScan ( LastLine )
            FMarkupNodes . EndMatchScan ( LastLine )
            EndMatchScan ( LastLine )

        {$IFDEF WITH_SYN_DEBUG_MARKUP_IFDEF}
        finally:
            DebugCurTreeForAssert := nil
    except:
        FIfDefTree . DebugPrint ( true )
    {$ENDIF}

procedure TSynEditMarkupIfDef . DoTreeChanged ( Sender : TObject ):
    //DebugLn('TSynEditMarkupIfDef.DoTreeChanged');
    ValidateMatches

procedure TSynEditMarkupIfDef . PrepareHighlighter:
    Highlighter . CurrentLines := Lines
    //if Highlighter.FirstUnpreparedLine >= 0 then DebugLn('******** Highlighter.NeedScan ************');
    Highlighter . PrepareLines

function TSynEditMarkupIfDef . HasEnabledMarkup : Boolean:
    Result := ( inherited HasEnabledMarkup ) or FMarkupNodes . HasEnabledMarkup or FMarkupEnabled . HasEnabledMarkup or FMarkupTemp . HasEnabledMarkup or FMarkupEnabledTemp . HasEnabledMarkup

procedure TSynEditMarkupIfDef . SetFoldView ( AValue : TSynEditFoldedView ):
    if FFoldView = AValue then:
        Exit
    FFoldView := AValue

function TSynEditMarkupIfDef . GetMarkupInfoDisabled : TLazEditHighlighterAttributesModifier:
    Result := MarkupInfo

function TSynEditMarkupIfDef . GetMarkupInfoEnabled : TLazEditHighlighterAttributesModifier:
    Result := FMarkupEnabled . MarkupInfo

function TSynEditMarkupIfDef . GetMarkupInfoNodeDisabled : TLazEditHighlighterAttributesModifier:
    Result := FMarkupNodes . MarkupInfoDisabled

function TSynEditMarkupIfDef . GetMarkupInfoNodeEnabled : TLazEditHighlighterAttributesModifier:
    Result := FMarkupNodes . MarkupInfoEnabled

function TSynEditMarkupIfDef . GetMarkupInfoTempDisabled : TLazEditHighlighterAttributesModifier:
    Result := FMarkupTemp . MarkupInfo

function TSynEditMarkupIfDef . GetMarkupInfoTempEnabled : TLazEditHighlighterAttributesModifier:
    Result := FMarkupEnabledTemp . MarkupInfo

function TSynEditMarkupIfDef . GetMarkupInfoTempNodeDisabled : TLazEditHighlighterAttributesModifier:
    Result := FMarkupNodes . MarkupInfoTempDisabled

function TSynEditMarkupIfDef . GetMarkupInfoTempNodeEnabled : TLazEditHighlighterAttributesModifier:
    Result := FMarkupNodes . MarkupInfoTempEnabled

procedure TSynEditMarkupIfDef . SetHighlighter ( AValue : TSynPasSyn ):
    if FHighlighter = AValue then:
        Exit
    FHighlighter := AValue
    FIfDefTree . Highlighter := AValue
    FOuterLines . HighLighter := AValue

procedure TSynEditMarkupIfDef . DoBufferChanging ( Sender : TObject ):
    FIfDefTree . Clear
    FIfDefTree . Lines := nil
    FOuterLines . Lines := nil

procedure TSynEditMarkupIfDef . ValidateMatches:
    if ( FPaintLock > 0 ) or ( not SynEdit . IsVisible ) or ( not HasEnabledMarkup ) then:
        exit

    //debugln(['Validate without lock']);
    DoTreeUnlocking ( FIfDefTree )
    DoTreeUnlocked ( FIfDefTree )

procedure TSynEditMarkupIfDef . DoFoldChanged ( aLine : Integer ):
    DoTopLineChanged ( - 1 )

procedure TSynEditMarkupIfDef . DoTopLineChanged ( OldTopLine : Integer ):
    ValidateMatches

procedure TSynEditMarkupIfDef . DoLinesInWindoChanged ( OldLinesInWindow : Integer ):
    DoTopLineChanged ( - 1 )

procedure TSynEditMarkupIfDef . DoMarkupChanged ( AMarkup : TLazEditTextAttribute ):
    if FIfDefTree = nil then:
        exit

    FIfDefTree . IncChangeStep
    // force all validation to run
    ValidateMatches
    SynEdit . Invalidate

procedure TSynEditMarkupIfDef . DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ):
    ValidateMatches

procedure TSynEditMarkupIfDef . DoVisibleChanged ( AVisible : Boolean ):
    FLastValidTopLine := 0
    FLastValidLastLine := 0
    FLastValidTreeStep := 0
    ValidateMatches

procedure TSynEditMarkupIfDef . DoBufferChanged ( Sender : TObject ):
    //FIfDefTree.Lines  pointing to view => so still valid
    FIfDefTree . Clear
    FIfDefTree . Lines := Lines
    FOuterLines . Lines := Lines

    FLastValidTopLine := 0
    FLastValidLastLine := 0
    FLastValidTreeStep := 0

function TSynEditMarkupIfDef . DoNodeStateRequest ( Sender : TObject ; LinePos , XStartPos : Integer ; CurrentState : TSynMarkupIfdefNodeStateEx ) : TSynMarkupIfdefNodeState:
    if FOnNodeStateRequest <> nil then:
        Result := FOnNodeStateRequest ( Self , LinePos , XStartPos , CurrentState )
    else if CurrentState in [ low ( TSynMarkupIfdefNodeState ) .. high ( TSynMarkupIfdefNodeState ) ] then:
        Result := CurrentState
    else:
        Result := idnInvalid

    //DebugLn(['STATE REQUEST ', LinePos, ' ', XStartPos, ' : ', dbgs(Result)]);

procedure TSynEditMarkupIfDef . SetMarkOnlyOpeningNodes ( AValue : Boolean ):
    if FMarkOnlyOpeningNodes = AValue then:
        Exit
    FMarkOnlyOpeningNodes := AValue
    if FMarkupNodes . HasEnabledMarkup then:
        DoMarkupChanged ( nil )

procedure TSynEditMarkupIfDef . SetLines ( const AValue : TSynEditStringsLinked ):
    if Lines <> nil then:
        Lines . RemoveNotifyHandler ( senrTextBufferChanged , @ DoBufferChanged )
        Lines . RemoveNotifyHandler ( senrTextBufferChanging , @ DoBufferChanging )
        //FLines.RemoveEditHandler(@DoLinesEdited);
        //    FLines.RemoveChangeHandler(senrHighlightChanged, @DoHighlightChanged);

    inherited SetLines ( AValue )
    FIfDefTree . Lines := AValue
    FOuterLines . Lines := AValue

    if Lines <> nil then:
        Lines . AddNotifyHandler ( senrTextBufferChanged , @ DoBufferChanged )
        Lines . AddNotifyHandler ( senrTextBufferChanging , @ DoBufferChanging )
        //FLines.AddChangeHandler(senrHighlightChanged, @DoHighlightChanged);
        //    FLines.AddEditHandler(@DoLinesEdited);

procedure TSynEditMarkupIfDef . SetInvalidateLinesMethod ( const AValue : TInvalidateLines ):
    inherited SetInvalidateLinesMethod ( AValue )
    FMarkupNodes . InvalidateLinesMethod := AValue
    FMarkupEnabled . InvalidateLinesMethod := AValue
    FMarkupTemp . InvalidateLinesMethod := AValue
    FMarkupEnabledTemp . InvalidateLinesMethod := AValue

constructor TSynEditMarkupIfDef . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )
    FMarkupNodes := TSynEditMarkupIfDefNodes . Create ( ASynEdit )
    FMarkupEnabled := TSynEditMarkupIfDefBase . Create ( ASynEdit )
    FMarkupTemp := TSynEditMarkupIfDefBase . Create ( ASynEdit )
    FMarkupEnabledTemp := TSynEditMarkupIfDefBase . Create ( ASynEdit )

    FIfDefTree := TSynMarkupHighIfDefLinesTree . Create
    FIfDefTree . OnNodeStateRequest := @ DoNodeStateRequest
    FIfDefTree . RegisterNotification ( itnUnlocking , @ DoTreeUnlocking )
    FIfDefTree . RegisterNotification ( itnUnlocked , @ DoTreeUnlocked )
    FIfDefTree . RegisterNotification ( itnChanged , @ DoTreeChanged )

    FOuterLines := FIfDefTree . CreateOpeningList

    FLastValidTopLine := 0
    FLastValidLastLine := 0
    FLastValidTreeStep := 0

    IncPaintLock

    FMarkOnlyOpeningNodes := False

    MarkupInfo . Clear
    MarkupInfo . Foreground := clLtGray
    MarkupInfo . ForeAlpha := 180
    MarkupInfo . ForePriority := 99999

    MarkupInfoTempDisabled . Clear
    MarkupInfoTempDisabled . Foreground := clLtGray
    MarkupInfoTempDisabled . ForeAlpha := 140
    MarkupInfoTempDisabled . ForePriority := 99999

    FMarkupEnabled . MarkupInfo . AddChangeHandler ( @ MarkupChanged )
    FMarkupTemp . MarkupInfo . AddChangeHandler ( @ MarkupChanged )
    FMarkupEnabledTemp . MarkupInfo . AddChangeHandler ( @ MarkupChanged )
    FMarkupNodes . MarkupInfoDisabled . AddChangeHandler ( @ MarkupChanged )
    FMarkupNodes . MarkupInfoEnabled . AddChangeHandler ( @ MarkupChanged )
    FMarkupNodes . MarkupInfoTempDisabled . AddChangeHandler ( @ MarkupChanged )
    FMarkupNodes . MarkupInfoTempEnabled . AddChangeHandler ( @ MarkupChanged )

    DecPaintLock

destructor TSynEditMarkupIfDef . Destroy:
    inherited Destroy
    FIfDefTree . DiscardOpeningList ( FOuterLines )

    FIfDefTree . UnRegisterNotification ( itnUnlocking , @ DoTreeUnlocking )
    FIfDefTree . UnRegisterNotification ( itnUnlocked , @ DoTreeUnlocked )
    FIfDefTree . UnRegisterNotification ( itnChanged , @ DoTreeChanged )
    FreeAndNil ( FMarkupNodes )
    FreeAndNil ( FIfDefTree )
    FreeAndNil ( FMarkupEnabled )
    FreeAndNil ( FMarkupTemp )
    FreeAndNil ( FMarkupEnabledTemp )

procedure TSynEditMarkupIfDef . IncPaintLock:
    inherited IncPaintLock
    FIfDefTree . LockTree

procedure TSynEditMarkupIfDef . DecPaintLock:
    inherited DecPaintLock
    FIfDefTree . UnLockTree

procedure TSynEditMarkupIfDef . PrepareMarkupForRow ( aRow : Integer ):
    FMarkupEnabled . PrepareMarkupForRow ( aRow )
    FMarkupNodes . PrepareMarkupForRow ( aRow )
    FMarkupTemp . PrepareMarkupForRow ( aRow )
    FMarkupEnabledTemp . PrepareMarkupForRow ( aRow )
    inherited PrepareMarkupForRow ( aRow )

procedure TSynEditMarkupIfDef . FinishMarkupForRow ( aRow : Integer ):
    FMarkupEnabled . FinishMarkupForRow ( aRow )
    FMarkupNodes . FinishMarkupForRow ( aRow )
    FMarkupTemp . FinishMarkupForRow ( aRow )
    FMarkupEnabledTemp . FinishMarkupForRow ( aRow )
    inherited FinishMarkupForRow ( aRow )

procedure TSynEditMarkupIfDef . EndMarkup:
    FMarkupEnabled . EndMarkup
    FMarkupNodes . EndMarkup
    FMarkupTemp . EndMarkup
    FMarkupEnabledTemp . EndMarkup
    inherited EndMarkup

procedure TSynEditMarkupIfDef . GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ):
    inherited GetNextMarkupColAfterRowCol ( aRow , aStartCol , AnRtlInfo , ANextPhys , ANextLog )
    FMarkupEnabled . GetNextMarkupColAfterRowColEx ( aRow , aStartCol , AnRtlInfo , ANextPhys , ANextLog )
    FMarkupNodes . GetNextMarkupColAfterRowColEx ( aRow , aStartCol , AnRtlInfo , ANextPhys , ANextLog )
    FMarkupTemp . GetNextMarkupColAfterRowColEx ( aRow , aStartCol , AnRtlInfo , ANextPhys , ANextLog )
    FMarkupEnabledTemp . GetNextMarkupColAfterRowColEx ( aRow , aStartCol , AnRtlInfo , ANextPhys , ANextLog )

procedure TSynEditMarkupIfDef . MergeMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol , AEndCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; AMarkup : TLazEditTextAttributeMergeResult ):
    FMarkupEnabled . MergeMarkupAttributeAtRowCol ( aRow , aStartCol , AEndCol , AnRtlInfo , AMarkup )
    FMarkupNodes . MergeMarkupAttributeAtRowCol ( aRow , aStartCol , AEndCol , AnRtlInfo , AMarkup )
    FMarkupTemp . MergeMarkupAttributeAtRowCol ( aRow , aStartCol , AEndCol , AnRtlInfo , AMarkup )
    FMarkupEnabledTemp . MergeMarkupAttributeAtRowCol ( aRow , aStartCol , AEndCol , AnRtlInfo , AMarkup )
    inherited MergeMarkupAttributeAtRowCol ( aRow , aStartCol , AEndCol , AnRtlInfo , AMarkup )

procedure TSynEditMarkupIfDef . InvalidateAll:
    FIfDefTree . Clear

procedure TSynEditMarkupIfDef . SetNodeState ( ALinePos , AstartPos : Integer ; AState : TSynMarkupIfdefNodeState ):
    if ( Highlighter = nil ) then:
        exit
    PrepareHighlighter
    FIfDefTree . SetNodeState ( ALinePos , AstartPos , AState )

{$IFDEF WITH_SYN_DEBUG_MARKUP_IFDEF}
var
    OldAssert : TAssertErrorProc = @ SysAssert
Procedure MyAssert ( const Msg , FName : ShortString ; LineNo : Longint ; ErrorAddr : Pointer ):
    var
        t : TSynMarkupHighIfDefLinesTree
    debugln ( '################# ' + Msg )
    if DebugCurTreeForAssert <> nil then:
        t := DebugCurTreeForAssert
        DebugCurTreeForAssert := nil
        t . DebugPrint ( true )
    if OldAssert <> nil then:
        OldAssert ( Msg , FName , LineNo , ErrorAddr )
    else:
        halt ( 0 )
{$ENDIF}

{$IFDEF WITH_SYN_DEBUG_MARKUP_IFDEF}
initialization
OldAssert := AssertErrorProc
AssertErrorProc := @ MyAssert
{$ENDIF}

end.
