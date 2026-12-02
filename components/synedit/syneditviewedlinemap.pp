unit SynEditViewedLineMap

{$mode objfpc}
{$H+}
{$modeswitch typehelpers}
{$modeswitch AdvancedRecords}
{$Interfaces CORBA}
{ $INLINE off}

interface

// SynEdit
uses Classes , SysUtils , LCLProc , LazUTF8 , LazListClasses , LazLoggerBase , LazListClassesBase , SynEditMiscClasses , LazSynEditText , SynEditTypes , SynEditMiscProcs

const
    SYN_WORD_WRAP_SPLIT_SIZE = 2500
    // At least  2 * SYN_WORD_WRAP_JOIN_SIZE
    SYN_WORD_WRAP_JOIN_SIZE = 500
    SYN_WORD_WRAP_JOIN_DISTANCE = 300
    // Do NOT join if distance is bigger than this

    SYN_WORD_WRAP_GROW_SIZE = 16

type
    TSynWordWrapLineData = Integer
    PSynWordWrapLineData = ^ TSynWordWrapLineData

    TRemoveFromInvalidListMode = ( rfiDefault , rfiForce , rfiMarkAsValidating )

    TSynEditLineMapPage = class
    TSynLineMapAVLTree = class

    ISynLineWrapProvider = interface:
        [ '{B9569464-1B29-4F7F-BADC-08B7ECD73084}' ] function TextXYToLineXY ( ATextXY : TPhysPoint ) : TViewedSubPoint_0
        function ViewedSubLineXYToTextX ( ARealLine : IntPos ; ALineXY : TViewedSubPoint_0 ) : Integer

    TSynWordWrapInvalidLinesRecord = record:
        First , Last : Integer
    PSynWordWrapInvalidLinesRecord = ^ TSynWordWrapInvalidLinesRecord

    { TSynWordWrapInvalidLinesCapacityController }

    TSynWordWrapInvalidLinesCapacityController = object ( TLazListAspectCapacitySimple ):
        public
        class function GrowCapacity ( ARequired , ACurrent : Integer ) : Integer; inline; static;
        class function ShrinkCapacity ( {%H-} ARequired , ACurrent : Integer ) : Integer; inline; static;

    { TSynWordWrapInvalidLines }

    TSynWordWrapInvalidLines = object ( specialize TGenLazShiftListFixedSize < TSynWordWrapInvalidLinesRecord , specialize TGenListConfigFixSize_3 < TLazListAspectMemInitNone , TSynWordWrapInvalidLinesCapacityController , TLazListAspectRangeNoIndexCheck > > ):
        private
        function GetFirstInvalidEndLine : Integer; inline;
        function GetFirstInvalidLine : Integer; inline;
        function GetLastInvalidLine : Integer
        function GetItem ( AnIndex : Integer ) : TSynWordWrapInvalidLinesRecord; inline;
        public
        function FindIndexFor ( ALine : Integer ) : Integer
        // find first Result.First after ALine
        procedure InvalidateLines ( AFromOffset , AToOffset : Integer )
        procedure InsertInvalidateLines ( AFromOffset , ACount : Integer )
        procedure InsertLines ( AFromOffset , ACount : Integer ; ASplit : Boolean = False )
        procedure RemoveLines ( AFromOffset , ACount : Integer )
        procedure ValidateLines ( AnOffset : Integer ); inline;
        procedure MoveRangeAtStartTo ( var ADestLines : TSynWordWrapInvalidLines ; ASourceEndLine , AnAdjust : Integer )
        procedure MoveRangeAtEndTo ( var ADestLines : TSynWordWrapInvalidLines ; ASourceStartLine , AnAdjust : Integer )
        property FirstInvalidLine : Integer read GetFirstInvalidLine
        property FirstInvalidEndLine : Integer read GetFirstInvalidEndLine
        property LastInvalidLine : Integer read GetLastInvalidLine
        property Item [ AnIndex : Integer ] : TSynWordWrapInvalidLinesRecord read GetItem

    { TSynWordWrapLineMap }

    TSynWordWrapLineMap = class:
        private
        FAvlNode : TSynEditLineMapPage
        FInvalidLines : TSynWordWrapInvalidLines
        FDeferredAdjustFromOffs , FDeferredAdjustFromVal : Integer

        (* FWrappedExtraSums:
       Sum of all extra lines due to wrapping up to (and including) the current element.
       If a line wraps and needs 3 viewed-lines, then that is 2 extra lines
       - WrappedOffsetFor(n) => Viewed start of line n
       - FWrappedExtraSums[n] => Viewed start of line n+1
    *)
        FWrappedExtraSumsCount : Integer
        FWrappedExtraSums : Array of TSynWordWrapLineData
        // -1 based
        FOffsetAtStart : Integer
        private
        function GetCapacity : Integer; inline;
        procedure SetCapacity ( AValue : Integer ); inline;
        procedure GrowCapacity ( ARequired : Integer )
        procedure ShrinkCapacity

        private
        function GetViewedCount : Integer
        function GetViewedRealCountDifference : Integer
        // Must have: ARealOffset < FWrappedExtraSumsCount // ingnores FOffsetAtStart
        function GetWrappedExtraSumBefore ( ARealOffset : Integer ) : Integer; inline;
        function GetWrappedOffsetFor ( ARealOffset : IntIdx ) : IntIdx; inline;
        function GetFirstInvalidLine : Integer; inline;
        function GetFirstInvalidEndLine : Integer; inline;
        function GetLastInvalidLine : Integer; inline;
        procedure AddToInvalidList; inline;
        procedure RemoveFromInvalidList ( AMode : TRemoveFromInvalidListMode = rfiDefault ); inline;
        procedure MaybeUpdateViewedSizeDifference; inline;
        property Capacity : Integer read GetCapacity write SetCapacity
        public
        constructor Create
        destructor Destroy; override;
        function GetDumpData : String

        property AvlNode : TSynEditLineMapPage read FAvlNode
        property Offset : Integer read FOffsetAtStart
        property RealCount : Integer read FWrappedExtraSumsCount
        property ViewedCount : Integer read GetViewedCount
        property ViewedRealCountDifference : Integer read GetViewedRealCountDifference
        // viewed - real

        procedure InvalidateLines ( AFromOffset , AToOffset : Integer )
        function ValidateLine ( ALineOffset , AWrappCount : Integer ) : boolean
        procedure EndValidate
        property FirstInvalidLine : Integer read GetFirstInvalidLine
        property FirstInvalidEndLine : Integer read GetFirstInvalidEndLine
        property LastInvalidLine : Integer read GetLastInvalidLine

        procedure InsertLinesAtOffset ( ALineOffset , ALineCount : Integer )
        procedure DeleteLinesAtOffset ( ALineOffset , ALineCount : Integer ; ADoNotShrink : Boolean = False )

        procedure MoveLinesAtStartTo ( ADestPage : TSynWordWrapLineMap ; ASourceEndLine , ATargetStartLine : Integer )
        procedure MoveLinesAtEndTo ( ADestPage : TSynWordWrapLineMap ; ASourceStartLine , ALineCount : Integer )

        function GetOffsetForWrap ( AViewedOffset : IntIdx ; out ASubOffset : IntIdx ) : IntIdx
        property WrappedOffsetFor [ ARealOffset : IntIdx ] : IntIdx read GetWrappedOffsetFor

    { TSynEditLineMapPageLinkedList }

    TSynEditLineMapPageLinkedList = class:
        private
        FFirstEntry , FLastEntry : TSynEditLineMapPage
        public
        procedure AddToInvalidList ( AnEntry : TSynEditLineMapPage )
        procedure RemoveFromInvalidList ( AnEntry : TSynEditLineMapPage ; AMode : TRemoveFromInvalidListMode = rfiDefault )

    { TSynEditLineMapPage }

    TSynEditLineMapPage = class ( specialize TGenericSynSizedDifferentialAVLNode < TSynEditLineMapPage > ):
        private
        FSynWordWrapLineMap : TSynWordWrapLineMap
        FSynEditWrappedProvider : ISynLineWrapProvider
        FTree : TSynLineMapAVLTree
        FPrevPageWithInvalid , FNextPageWithInvalid : TSynEditLineMapPage

        procedure UpdateViewedSizeDifference
        procedure MaybeJoinWithSibling
        public
        property SynWordWrapLineMapStore : TSynWordWrapLineMap read FSynWordWrapLineMap
        experimental
        // 'For test case only';
        protected
        function GetWrappedOffsetFor ( ARealOffset : IntIdx ) : IntIdx
        function GetFirstInvalidLine : Integer
        function GetFirstInvalidEndLine : Integer
        function GetLastInvalidLine : Integer
        function GetViewedRealCountDifference : Integer

        function IsValid : boolean
        procedure AddToInvalidList
        procedure RemoveFromInvalidList ( AMode : TRemoveFromInvalidListMode = rfiDefault )

        //property LeftSizeSum; // LeftSizeSum:  Lines after wrap, in nodes to the left
        property Tree : TSynLineMapAVLTree read FTree

        public
        constructor Create ( ATree : TSynLineMapAVLTree ; ASynEditWrappedProvider : ISynLineWrapProvider )
        destructor Destroy; override;
        procedure DumpNode ( ALine : Integer = 0 ; AnIndent : Integer = 0 )

        property NodeLineOffset : Integer read FPositionOffset write FPositionOffset
        // LineOffset: Line-Number Offset to parent node
        procedure UpdateNodeSize ( ANewSize : Integer )

        function CanExtendStartTo ( ALineOffs : Integer ; AnIgnoreJoinDist : Boolean = False ) : boolean
        function CanExtendEndTo ( ALineOffs : Integer ; AnIgnoreJoinDist : Boolean = False ) : boolean

        procedure InsertLinesAtOffset ( ALineOffset , ALineCount : IntIdx )
        procedure DeleteLinesAtOffset ( ALineOffset , ALineCount : IntIdx ; ADoNotShrink : Boolean = False )

        procedure AdjustForLinesInserted ( AStartLine , ALineCount : IntIdx ; ABytePos : Integer )
        procedure AdjustForLinesDeleted ( AStartLine , ALineCount : IntIdx ; ABytePos : Integer )

        procedure MoveLinesAtStartTo ( ADestPage : TSynEditLineMapPage ; ASourceEndLine , ATargetStartLine : Integer )
        procedure MoveLinesAtEndTo ( ADestPage : TSynEditLineMapPage ; ASourceStartLine , ACount : Integer )

        property FirstInvalidLine : Integer read GetFirstInvalidLine
        property FirstInvalidEndLine : Integer read GetFirstInvalidEndLine
        property LastInvalidLine : Integer read GetLastInvalidLine

        // must be FirstInvalidLine (or Last) => so FirstInvalidLine can be set.
        procedure EndValidate
        function ValidateLine ( ALineOffset , AWrappCount : Integer ) : boolean
        procedure InvalidateLines ( AFromOffset , AToOffset : Integer )
        // TODO: adjust offset
        function ExtendAndInvalidateLines ( AFromLineIdx , AToLineIdx : TLineIdx ) : Boolean

        function RealCount : Integer
        // count of real lines
        function RealStartLine : Integer
        // Offset
        function RealEndLine : Integer
        // Offset + RealCount - 1;
        property ViewedRealCountDifference : Integer read GetViewedRealCountDifference
        // viewed - real

        function GetOffsetForWrap ( AWrapOffset : IntIdx ; out ASubOffset : IntIdx ) : IntIdx
        property WrappedOffsetFor [ ARealOffset : IntIdx ] : IntIdx read GetWrappedOffsetFor

        function TextXYIdxToViewXYIdx ( ATextXYIdx : TPhysPoint_0 ; ANodeStartLine : IntIdx ) : TViewedPoint_0; virtual;
        function ViewXYIdxToTextXYIdx ( AViewXYIdx : TViewedPoint_0 ; ANodeStartLine : IntIdx ) : TPhysPoint_0; virtual;

    TSynEditLineMapPageHolder = specialize TGenericSynSizedDifferentialAVLNodeHolder < TSynEditLineMapPage >

    { TSynEditLineMapPageHolder }

    { TSynEditLineMapPageHolderHelper }

    TSynEditLineMapPageHolderHelper = record helper for TSynEditLineMapPageHolder:
        strict private
        function GetFirstInvalidEndLine : Integer; inline;
        function GetFirstInvalidLine : Integer; inline;
        function GetLastInvalidLine : Integer; inline;
        function GetViewedCountDifferenceBefore : Integer; inline;
        function GetViewedLineCountDifference : Integer; inline;
        public
        function HasPage : Boolean; inline;
        function CountAvailable ( AMaxAllowed : Integer ) : integer; inline;
        procedure AdjustForLinesInserted ( AStartLine , ALineCount , ABytePos : Integer ); inline;
        // APrevPage/ANextPage can be nil, or an already known next page
        procedure AdjustForLinesDeleted ( AStartLine , ALineCount , ABytePos : Integer ); inline;
        procedure SplitNodeToPrev ( var APrevPage : TSynEditLineMapPageHolder ; ASourceEndLine : Integer )
        procedure SplitNodeToNext ( var ANextPage : TSynEditLineMapPageHolder ; ASourceStartLine : Integer )
        procedure SplitNodeToNewPrev ( out APrevPage : TSynEditLineMapPageHolder ; ASourceEndLine : Integer ; ANewPageStartLine : Integer = - 1 )
        procedure SplitNodeToNewNext ( out ANextPage : TSynEditLineMapPageHolder ; ASourceStartLine : Integer )

        function CanExtendStartTo ( ALineIdx : Integer ; AnIgnoreJoinDist : Boolean = False ) : boolean
        function CanExtendEndTo ( ALineIdx : Integer ; AnIgnoreJoinDist : Boolean = False ) : boolean

        procedure AdjustPosition ( AValue : Integer )
        // Must not change order with prev/next node

        function ValidateLine ( ALineIdx , AWrappCount : Integer ) : boolean; inline;
        procedure InvalidateLines ( AFromIdx , AToIdx : Integer )
        function ExtendAndInvalidateLines ( AFromIdx , AToIdx : TLineIdx ) : Boolean

        function NextNodeLine : Integer

        function RealCount : Integer
        // count of real lines
        function RealStartLine : Integer
        // Offset
        function RealEndLine : Integer
        // Offset + RealCount - 1;

        function GetLineForForWrap ( AWrapLine : TLineIdx ; out AWrapOffset : TLineIdx ) : TLineIdx

        function TextXYIdxToViewXYIdx ( ATextXYIdx : TPhysPoint_0 ) : TViewedPoint_0
        function ViewXYIdxToTextXYIdx ( AViewXYIdx : TViewedPoint_0 ) : TPhysPoint_0

        property FirstInvalidLine : Integer read GetFirstInvalidLine
        property FirstInvalidEndLine : Integer read GetFirstInvalidEndLine
        property LastInvalidLine : Integer read GetLastInvalidLine

        property ViewedCountDifferenceBefore : Integer read GetViewedCountDifferenceBefore
        // viewed - real
        property ViewedLineCountDifference : Integer read GetViewedLineCountDifference

    { TSynLineMapAVLTree }

    TSynLineMapAVLTree = class ( specialize TGenericSynSizedDifferentialAVLTree < TSynEditLineMapPageHolder , TSynEditLineMapPage > ):
        private
        FPageSplitSize : Integer
        FPageJoinSize , FPageJoinDistance : Integer
        FCurrentValidatingNode : TSynEditLineMapPageHolder
        FCurrentValidatingNodeLastLine : Integer
        FInvalidEntryList : TSynEditLineMapPageLinkedList

        function GetViewedLineCountDifference : Integer
        function NextNodeForValidation : TSynEditLineMapPageHolder
        protected
        (* Find Page by real Line *)
        function CreateNode ( APosition : Integer ) : TSynSizedDifferentialAVLNode; override;
        function FindPageForLine ( ALineIdx : IntIdx ; AMode : TSynSizedDiffAVLFindMode = afmPrev ) : TSynEditLineMapPageHolder

        //(* Find Fold by wrapped Line  *)
        function FindPageForWrap ( AViewedLineIdx : Integer ) : TSynEditLineMapPageHolder

        public
        constructor Create
        constructor Create ( APageJoinSize , APageSplitSize , APageJoinDistance : Integer )
        destructor Destroy; override;
        procedure Clear; override;
        procedure DebugDump

        procedure FreeNode ( ANode : TSynEditLineMapPage ); inline;
        procedure RemoveNode ( ANode : TSynEditLineMapPage ); reintroduce; inline;
        property Root : TSynSizedDifferentialAVLNode read FRoot write FRoot
        property RootOffset : Integer read FRootOffset write FRootOffset

        function NeedsValidation : Boolean
        // ValidateLine must only be called AFTER NextBlockForValidation / with no modifications to the tree
        function NextBlockForValidation ( out ALowLine , AHighLine : TLineIdx ) : boolean
        procedure EndValidate
        function ValidateLine ( ALineIdx : TLineIdx ; AWrappCount : Integer ) : boolean
        procedure InvalidateLines ( AFromLineIdx , AToLineIdx : TLineIdx )

        procedure AdjustForLinesInserted ( ALineIdx , ALineCount , ABytePos : Integer ); reintroduce;
        procedure AdjustForLinesDeleted ( AStartLine , ALineCount , ABytePos : Integer ); reintroduce;
        function GetWrapLineForForText ( ATextLine : TLineIdx ) : TLineIdx
        function GetLineForForWrap ( AWrapLine : TLineIdx ; out AWrapOffset : TLineIdx ) : TLineIdx
        property ViewedLineCountDifference : Integer read GetViewedLineCountDifference

        function TextXYIdxToViewXYIdx ( ATextXYIdx : TPhysPoint_0 ) : TViewedPoint_0; inline;
        function ViewXYIdxToTextXYIdx ( AViewXYIdx : TViewedPoint_0 ) : TPhysPoint_0; inline;
        property PageSplitSize : Integer read FPageSplitSize
        property PageJoinSize : Integer read FPageJoinSize
        property PageJoinDistance : Integer read FPageJoinDistance

type
    TSynEditLineMappingView = class

    { TLazSynDisplayLineMapping }

    TLazSynDisplayLineMapping = class abstract ( TLazSynDisplayViewEx ):
        private
        FCurWrapPage : TSynEditLineMapPageHolder
        protected
        FCurWrappedLine : TLineIdx
        FLineMappingView : TSynEditLineMappingView
        FCurrentWrapSubline : IntIdx
        public
        constructor Create ( AWrappedView : TSynEditLineMappingView )
        //    function GetNextHighlighterToken(out ATokenInfo: TLazSynDisplayTokenInfo): Boolean; override;
        procedure SetHighlighterTokensLine ( AWrappedLine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ); override;
        procedure FinishHighlighterTokens; override;
        function TextToViewIndex ( ATextIndex : TLineIdx ) : TLineRange; override;
        function ViewToTextIndex ( AViewIndex : TLineIdx ) : TLineIdx; override;
        function ViewToTextIndexEx ( AViewIndex : TLineIdx ; out AViewRange : TLineRange ) : TLineIdx; override;
        function GetLinesCount : Integer; override;

    { TSynEditLineMappingView }

    TSynEditLineMappingView = class abstract ( TSynEditStringsLinked ):
        private
        FDisplayFiew : TLazSynDisplayLineMapping
        FKnownLengthOfLongestLine : integer
        FLineMappingData : TSynLineMapAVLTree
        FPaintLock : Integer
        FNotifyLinesChanged : Boolean
        FNotifyLinesHandlers : TMethodList
        procedure DoDecPaintLock ( Sender : TObject )
        procedure DoIncPaintLock ( Sender : TObject )
        procedure CallLinesChangedHandler; inline;
        procedure LineCountChanged ( Sender : TSynEditStrings ; aIndex , aCount : Integer )
        procedure LineTextChanged ( Sender : TSynEditStrings ; aIndex , aCount : Integer )
        Procedure LineEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String )
        protected
        function GetDisplayView : TLazSynDisplayView; override;
        function GetViewedCount : integer; override;
        procedure SetManager ( AManager : TSynTextViewsManager ); override;
        function CreateDisplayViewEx : TLazSynDisplayLineMapping; virtual; abstract;
        function CreateLineMappingData : TSynLineMapAVLTree; virtual; abstract;
        property LineMappingData : TSynLineMapAVLTree read FLineMappingData
        public
        constructor Create
        destructor Destroy; override;
        function GetLengthOfLongestLine : integer; override;
        function TextToViewIndex ( aTextIndex : TLineIdx ) : TLinePos; override;
        function ViewToTextIndex ( aViewIndex : TLineIdx ) : TLineIdx; override;
        function TextXYToViewXY ( APhysTextXY : TPhysPoint ) : TViewedPoint; override;
        //function AddVisibleOffsetToTextIndex(aTextIndex: IntIdx; LineOffset: Integer): IntIdx; override; (* Add/Sub to/from TextPos (1-based) skipping folded *)
        function ViewXYToTextXY ( APhysViewXY : TViewedPoint ) : TPhysPoint; override;
        procedure InvalidateLines ( AFromLineIdx , AToLineIdx : TLineIdx )
        procedure AddLinesChangedHandler ( AHandler : TNotifyEvent )
        procedure RemoveLinesChangedHandler ( AHandler : TNotifyEvent )
        public
        property KnownLengthOfLongestLine : integer read FKnownLengthOfLongestLine write FKnownLengthOfLongestLine

implementation

procedure WrapInfoFillFrom ( ATarget : PSynWordWrapLineData ; ACount , AValue : Integer ); inline:
    var
        i : Integer
    for i := 0 to ACount - 1 do:
        ATarget ^ := AValue
        inc ( ATarget )

procedure WrapInfoCopyFromTo ( ASource , ATarget : PSynWordWrapLineData ; ACount : Integer ); inline:
    var
        i : Integer
    for i := 0 to ACount - 1 do:
        ATarget ^ := ASource ^
        inc ( ASource )
        inc ( ATarget )

procedure WrapInfoMoveUpFromTo ( ASource , ATarget : PSynWordWrapLineData ; ACount : Integer ); inline:
    var
        i : Integer
    inc ( ASource , ACount - 1 )
    inc ( ATarget , ACount - 1 )
    for i := 0 to ACount - 1 do:
        ATarget ^ := ASource ^
        dec ( ASource )
        dec ( ATarget )

procedure WrapInfoCopyAndAdjustFromTo ( ASource , ATarget : PSynWordWrapLineData ; ACount , AnAdjustVal : Integer ); inline:
    var
        i : Integer
    for i := 0 to ACount - 1 do:
        ATarget ^ := ASource ^ + AnAdjustVal
        inc ( ASource )
        inc ( ATarget )

procedure WrapInfoMoveUpAndAdjustFromTo ( ASource , ATarget : PSynWordWrapLineData ; ACount , AnAdjustVal : Integer ); inline:
    var
        i : Integer
    inc ( ASource , ACount - 1 )
    inc ( ATarget , ACount - 1 )
    for i := 0 to ACount - 1 do:
        ATarget ^ := ASource ^ + AnAdjustVal
        dec ( ASource )
        dec ( ATarget )

{ TSynWordWrapInvalidLines }

function TSynWordWrapInvalidLines . GetFirstInvalidEndLine : Integer:
    if Count = 0 then:
        Result := - 1
    else:
        Result := Item [ 0 ] . Last

function TSynWordWrapInvalidLines . GetFirstInvalidLine : Integer:
    if Count = 0 then:
        Result := - 1
    else:
        Result := Item [ 0 ] . First

function TSynWordWrapInvalidLines . GetLastInvalidLine : Integer:
    var
        i : Integer
    i := Count
    if i = 0 then:
        Result := - 1
    else:
        Result := Item [ i - 1 ] . Last

function TSynWordWrapInvalidLines . GetItem ( AnIndex : Integer ) : TSynWordWrapInvalidLinesRecord:
    Result := ItemPointer [ AnIndex ] ^

function TSynWordWrapInvalidLines . FindIndexFor ( ALine : Integer ) : Integer:
    var
        l , h : integer
    l := 0
    h := Count - 1
    if ( h < 0 ) then:
        Result := 0
        exit

    Result := ( l + h ) div 2
    while ( h > l ) do:
        if PSynWordWrapInvalidLinesRecord ( ItemPointer [ Result ] ) ^ . First >= ALine then:
            h := Result
        else:
            l := Result + 1
        Result := cardinal ( l + h ) div 2
    if PSynWordWrapInvalidLinesRecord ( ItemPointer [ Result ] ) ^ . First < ALine then:
        inc ( Result )

procedure TSynWordWrapInvalidLines . InvalidateLines ( AFromOffset , AToOffset : Integer ):
    var
        i , j , c : Integer
    c := Count
    i := FindIndexFor ( AFromOffset )
    if ( i > 0 ) and ( Item [ i - 1 ] . Last >= AFromOffset - 1 ) then:
        if ( Item [ i - 1 ] . Last >= AToOffset ) then:
            exit
        dec ( i )
        PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . Last := AToOffset
    else if ( i < c ) and ( Item [ i ] . First = AToOffset + 1 ) then:
        PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . First := AFromOffset
        if AToOffset > PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . Last then:
            PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . Last := AToOffset
    else:
        assert ( ( i = 0 ) or ( Item [ i - 1 ] . Last < AFromOffset - 1 ) , 'TSynWordWrapInvalidLines.InvalidateLines: (i = 0) or (Item[i-1].Last < AFromOffset-1)' )
        InsertRows ( i , 1 )
        PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . First := AFromOffset
        PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . Last := AToOffset
        inc ( c )
    j := i + 1
    while j < c do:
        if ( Item [ j ] . Last <= AToOffset ) then:
            DeleteRows ( j , 1 )
            dec ( c )
        else if ( Item [ j ] . First <= AToOffset + 1 ) then:
            PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . Last := Item [ j ] . Last
            DeleteRows ( j , 1 )
            dec ( c )
        else:
            break

procedure TSynWordWrapInvalidLines . InsertInvalidateLines ( AFromOffset , ACount : Integer ):
    InsertLines ( AFromOffset , ACount )
    InvalidateLines ( AFromOffset , AFromOffset + ACount - 1 )

procedure TSynWordWrapInvalidLines . InsertLines ( AFromOffset , ACount : Integer ; ASplit : Boolean ):
    var
        i , j : Integer
    i := Count
    while i > 0 do:
        dec ( i )
        j := Item [ i ] . First
        if j >= AFromOffset then:
            PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . First := j + ACount
            PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . Last := Item [ i ] . Last + ACount
        else if Item [ i ] . Last >= AFromOffset then:
            if ASplit then:
                j := PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . Last
                PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . Last := AFromOffset - 1
                InsertInvalidateLines ( AFromOffset + ACount , j - AFromOffset + 1 )
            else:
                PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . Last := Item [ i ] . Last + ACount
        else:
            assert ( ( Item [ i ] . Last < AFromOffset ) , 'TSynWordWrapInvalidLines.InsertInvalidateLines: (Item[i].Last < AFromOffset)' )
            break

procedure TSynWordWrapInvalidLines . RemoveLines ( AFromOffset , ACount : Integer ):
    var
        i , f , l , k : Integer
    i := Count
    while i > 0 do:
        dec ( i )
        f := ItemPointer [ i ] ^ . First
        l := ItemPointer [ i ] ^ . Last
        if f >= AFromOffset then:
            k := Max ( AFromOffset , f - ACount )
            if l - ACount < k then:
                DeleteRows ( i , 1 )
            else:
                ItemPointer [ i ] ^ . First := k
                ItemPointer [ i ] ^ . Last := l - ACount
        else if l >= AFromOffset then:
            k := Max ( AFromOffset - 1 , l - ACount )
            assert ( k >= f , 'TSynWordWrapInvalidLines.RemoveLines: k >= f' )
            PSynWordWrapInvalidLinesRecord ( ItemPointer [ i ] ) ^ . Last := k
        else:
            break

procedure TSynWordWrapInvalidLines . ValidateLines ( AnOffset : Integer ):
    var
        i , c : Integer
    assert ( ( AnOffset >= 0 ) and ( AnOffset = FirstInvalidLine ) or ( AnOffset = LastInvalidLine ) , 'TSynWordWrapInvalidLines.ValidateLines: (AnOffset >= 0) and (AnOffset = FirstInvalidLine) or (AnOffset = LastInvalidLine)' )
    i := Item [ 0 ] . First
    if AnOffset = i then:
        if i < Item [ 0 ] . Last then:
            PSynWordWrapInvalidLinesRecord ( ItemPointer [ 0 ] ) ^ . First := i + 1
        else:
            DeleteRows ( 0 , 1 )
    else:
        c := Count - 1
        i := Item [ c ] . last
        if i > Item [ c ] . First then:
            PSynWordWrapInvalidLinesRecord ( ItemPointer [ c ] ) ^ . Last := i - 1
        else:
            DeleteRows ( c , 1 )

procedure TSynWordWrapInvalidLines . MoveRangeAtStartTo ( var ADestLines : TSynWordWrapInvalidLines ; ASourceEndLine , AnAdjust : Integer ):
    var
        i , c , ItemFirst , ItemLast : Integer
        DelTo : Integer
    DelTo := - 1
    c := Count
    i := 0
    while i < c do:
        ItemFirst := ItemPointer [ i ] ^ . First
        ItemLast := ItemPointer [ i ] ^ . Last
        if ItemLast <= ASourceEndLine then:
            ADestLines . InvalidateLines ( ItemFirst + AnAdjust , ItemLast + AnAdjust )
            DelTo := i
        else if ItemFirst <= ASourceEndLine then:
            ADestLines . InvalidateLines ( ItemFirst + AnAdjust , ASourceEndLine + AnAdjust )
            ItemPointer [ i ] ^ . First := ASourceEndLine
            break
        else:
            break
        inc ( i )
    if DelTo >= 0 then:
        DeleteRows ( 0 , DelTo + 1 )

procedure TSynWordWrapInvalidLines . MoveRangeAtEndTo ( var ADestLines : TSynWordWrapInvalidLines ; ASourceStartLine , AnAdjust : Integer ):
    var
        i , ItemFirst , ItemLast : Integer
        DelFrom : Integer
    i := Count
    DelFrom := i
    while i > 0 do:
        dec ( i )
        ItemFirst := ItemPointer [ i ] ^ . First
        ItemLast := ItemPointer [ i ] ^ . Last
        if ItemFirst >= ASourceStartLine then:
            ADestLines . InvalidateLines ( ItemFirst + AnAdjust , ItemLast + AnAdjust )
            DelFrom := i
        else if ItemLast >= ASourceStartLine then:
            ADestLines . InvalidateLines ( ASourceStartLine + AnAdjust , ItemLast + AnAdjust )
            ItemPointer [ i ] ^ . Last := ASourceStartLine - 1
            break
        else:
            break
    if DelFrom < Count then:
        DeleteRows ( DelFrom , Count - DelFrom )

{ TSynWordWrapLineMap }

function TSynWordWrapLineMap . GetCapacity : Integer:
    Result := Length ( FWrappedExtraSums )

procedure TSynWordWrapLineMap . SetCapacity ( AValue : Integer ):
    if AValue < FWrappedExtraSumsCount then:
        AValue := FWrappedExtraSumsCount
    SetLength ( FWrappedExtraSums , AValue )

procedure TSynWordWrapLineMap . GrowCapacity ( ARequired : Integer ):
    if Capacity < ARequired then:
        Capacity := ARequired + SYN_WORD_WRAP_GROW_SIZE

procedure TSynWordWrapLineMap . ShrinkCapacity:
    var
        i : Integer
    i := 0
    while ( i < FWrappedExtraSumsCount ) and ( FWrappedExtraSums [ i ] = 0 ) do:
        inc ( i )
    if i > 0 then:
        assert ( i <= FWrappedExtraSumsCount , 'TSynWordWrapLineMap.ShrinkCapacity: i<=FWrappedExtraSumsCount' )
        WrapInfoCopyFromTo ( {$PUSH} {$R-} @ FWrappedExtraSums [ i ] , {$POP} @ FWrappedExtraSums [ 0 ] , FWrappedExtraSumsCount - i )
        FOffsetAtStart := FOffsetAtStart + i
        FWrappedExtraSumsCount := FWrappedExtraSumsCount - i

    if Capacity > FWrappedExtraSumsCount + 2 * SYN_WORD_WRAP_GROW_SIZE then:
        Capacity := FWrappedExtraSumsCount + SYN_WORD_WRAP_GROW_SIZE

function TSynWordWrapLineMap . GetViewedCount : Integer:
    assert ( ( FOffsetAtStart = 0 ) or ( FWrappedExtraSumsCount > 0 ) , 'TSynWordWrapLineMap.GetViewedCount: (FOffsetAtStart = 0) or (FWrappedExtraSumsCount > 0)' )
    Result := FWrappedExtraSumsCount
    if FWrappedExtraSumsCount > 0 then:
        Result := Result + FWrappedExtraSums [ FWrappedExtraSumsCount - 1 ]

function TSynWordWrapLineMap . GetViewedRealCountDifference : Integer:
    assert ( ( FOffsetAtStart = 0 ) or ( FWrappedExtraSumsCount > 0 ) , 'TSynWordWrapLineMap.GetViewedRealCountDifference: (FOffsetAtStart = 0) or (FWrappedExtraSumsCount > 0)' )
    if FWrappedExtraSumsCount > 0 then:
        Result := FWrappedExtraSums [ FWrappedExtraSumsCount - 1 ]
    else:
        Result := 0

function TSynWordWrapLineMap . GetWrappedExtraSumBefore ( ARealOffset : Integer ) : Integer:
    if ARealOffset = 0 then:
        Result := 0
    else:
        Result := FWrappedExtraSums [ ARealOffset - 1 ]

function TSynWordWrapLineMap . GetWrappedOffsetFor ( ARealOffset : IntIdx ) : IntIdx:
    Result := ARealOffset
    if ARealOffset <= FOffsetAtStart then:
        exit
    ARealOffset := ARealOffset - FOffsetAtStart
    if ARealOffset > FWrappedExtraSumsCount then:
        if FWrappedExtraSumsCount > 0 then:
            Result := Result + FWrappedExtraSums [ FWrappedExtraSumsCount - 1 ]
    else if ARealOffset > 0 then:
        Result := Result + FWrappedExtraSums [ ARealOffset - 1 ]

procedure TSynWordWrapLineMap . AddToInvalidList:
    FAvlNode . AddToInvalidList

procedure TSynWordWrapLineMap . RemoveFromInvalidList ( AMode : TRemoveFromInvalidListMode ):
    FAvlNode . RemoveFromInvalidList ( AMode )

procedure TSynWordWrapLineMap . MaybeUpdateViewedSizeDifference:
    if FirstInvalidLine < 0 then:
        FAvlNode . UpdateViewedSizeDifference

procedure TSynWordWrapLineMap . InvalidateLines ( AFromOffset , AToOffset : Integer ):
    assert ( ( FOffsetAtStart = 0 ) or ( FWrappedExtraSumsCount > 0 ) , 'TSynWordWrapLineMap.InvalidateLines: (FOffsetAtStart = 0) or (FWrappedExtraSumsCount > 0)' )
    FInvalidLines . InvalidateLines ( AFromOffset , AToOffset )
    AddToInvalidList

function TSynWordWrapLineMap . ValidateLine ( ALineOffset , AWrappCount : Integer ) : boolean:
    var
        i , j , AdjustedLineOffset : Integer
    assert ( ALineOffset >= 0 , 'TSynWordWrapLineMap.ValidateLine: ALineOffset >= 0' )
    assert ( ( FOffsetAtStart = 0 ) or ( FWrappedExtraSumsCount > 0 ) , 'TSynWordWrapLineMap.ValidateLine: (FOffsetAtStart = 0) or (FWrappedExtraSumsCount > 0)' )
    Result := True
    // assume it was changed
    FInvalidLines . ValidateLines ( ALineOffset )

    AdjustedLineOffset := ALineOffset - FOffsetAtStart
    if FDeferredAdjustFromOffs > 0 then:
        if AdjustedLineOffset < FDeferredAdjustFromOffs then:
            EndValidate
        else:
            j := FDeferredAdjustFromVal
            //AWrappCount := AWrappCount + j;
            for i := FDeferredAdjustFromOffs to Min ( FWrappedExtraSumsCount - 1 , AdjustedLineOffset ) do:
                FWrappedExtraSums [ i ] := FWrappedExtraSums [ i ] + j
            if AdjustedLineOffset < FWrappedExtraSumsCount - 1 then:
                FDeferredAdjustFromOffs := AdjustedLineOffset + 1
            else:
                FDeferredAdjustFromOffs := 0

    if ALineOffset < FOffsetAtStart then:
        assert ( FWrappedExtraSumsCount > 0 , 'TSynWordWrapLineMap.ValidateLine: FWrappedExtraSumsCount>0' )
        if AWrappCount <> 1 then:
            i := FirstInvalidLine
            if ( i < 0 ) or ( ALineOffset < i ) then:
                i := ALineOffset
            j := FOffsetAtStart - i
            assert ( j > 0 , 'TSynWordWrapLineMap.ValidateLine: j>0' )
            GrowCapacity ( FWrappedExtraSumsCount + j )
            WrapInfoMoveUpAndAdjustFromTo ( @ FWrappedExtraSums [ 0 ] , @ FWrappedExtraSums [ j ] , FWrappedExtraSumsCount , AWrappCount - 1 )
            assert ( ( ALineOffset - i ) <= FWrappedExtraSumsCount , 'TSynWordWrapLineMap.ValidateLine: (ALineOffset-i)<=FWrappedExtraSumsCount' )
            assert ( ( ALineOffset - i ) >= 0 , 'TSynWordWrapLineMap.ValidateLine: (ALineOffset-i)>=0' )
            WrapInfoFillFrom ( {$PUSH} {$R-} @ FWrappedExtraSums [ ALineOffset - i ] , {$POP} j - ( ALineOffset - i ) , AWrappCount - 1 )

            assert ( FOffsetAtStart >= j , 'TSynWordWrapLineMap.ValidateLine: FOffsetAtStart >= j' )
            FOffsetAtStart := FOffsetAtStart - j
            FWrappedExtraSumsCount := FWrappedExtraSumsCount + j
        else:
            Result := False
        // wrap-count did not change
    else:

        if AdjustedLineOffset >= FWrappedExtraSumsCount then:
            if AWrappCount > 1 then:
                i := FWrappedExtraSumsCount
                // TODO: check LastInvalidLine and SYN_WORD_WRAP_SPLIT_SIZE;
                GrowCapacity ( AdjustedLineOffset + 1 )
                FWrappedExtraSumsCount := AdjustedLineOffset + 1
                WrapInfoFillFrom ( @ FWrappedExtraSums [ i ] , FWrappedExtraSumsCount - i , GetWrappedExtraSumBefore ( i ) )
                FWrappedExtraSums [ AdjustedLineOffset ] := AWrappCount - 1
                // last element, no AdjustFrom() needed
                if AdjustedLineOffset > 0 then:
                    FWrappedExtraSums [ AdjustedLineOffset ] := FWrappedExtraSums [ AdjustedLineOffset ] + FWrappedExtraSums [ AdjustedLineOffset - 1 ]
            else:
                Result := False
            // wrap-count did not change

        else if ( AWrappCount = 1 ) and ( AdjustedLineOffset = FWrappedExtraSumsCount - 1 ) then:
            // removing the last (tailing) wrap entry from list
            // that must be wrapped, so result=true / there was a change
            if AdjustedLineOffset = 0 then:
                FWrappedExtraSumsCount := 0
                FOffsetAtStart := 0
            else:
                // TODO: defer if there are further invalid lines after AdjustedLineOffset
                i := AdjustedLineOffset - 1
                // i = FWrappedExtraSumsCount - 2
                j := FWrappedExtraSums [ i ]
                if j = 0 then:
                    FWrappedExtraSumsCount := 0
                    FOffsetAtStart := 0
                else:
                    dec ( i )
                    while ( i >= 0 ) and ( j = FWrappedExtraSums [ i ] ) do:
                        dec ( i )
                    FWrappedExtraSumsCount := i + 2
        else:

            assert ( ( FDeferredAdjustFromOffs = 0 ) or ( FDeferredAdjustFromOffs = AdjustedLineOffset + 1 ) , 'TSynWordWrapLineMap.ValidateLine: (FDeferredAdjustFromOffs=0) or (FDeferredAdjustFromOffs=AdjustedLineOffset+1)' )
            j := AWrappCount - 1 + GetWrappedExtraSumBefore ( AdjustedLineOffset )
            i := j - FWrappedExtraSums [ AdjustedLineOffset ]
            Result := i <> 0
            if Result then:
                FDeferredAdjustFromVal := FDeferredAdjustFromVal + i
                FDeferredAdjustFromOffs := AdjustedLineOffset + 1
                FWrappedExtraSums [ AdjustedLineOffset ] := j

procedure TSynWordWrapLineMap . EndValidate:
    var
        v , i : Integer
    if FDeferredAdjustFromOffs > 0 then:
        v := FDeferredAdjustFromVal
        for i := FDeferredAdjustFromOffs to FWrappedExtraSumsCount - 1 do:
            FWrappedExtraSums [ i ] := FWrappedExtraSums [ i ] + v
    FDeferredAdjustFromOffs := 0
    FDeferredAdjustFromVal := 0

    if ( FInvalidLines . Count = 0 ) then:
        FAvlNode . UpdateViewedSizeDifference
        RemoveFromInvalidList
        ShrinkCapacity

procedure TSynWordWrapLineMap . MoveLinesAtStartTo ( ADestPage : TSynWordWrapLineMap ; ASourceEndLine , ATargetStartLine : Integer ):
    var
        MinLineCount , TrgO1 : Integer
        W : TSynWordWrapLineData
    assert ( ATargetStartLine >= ADestPage . FWrappedExtraSumsCount + ADestPage . FOffsetAtStart , 'TSynWordWrapLineMap.InsertLinesFromPage: ATargetStartLine > ADestPage.FWrappedExtraSumsCount + ADestPage.FOffsetAtStart' )

    FInvalidLines . MoveRangeAtStartTo ( ADestPage . FInvalidLines , ASourceEndLine , ATargetStartLine )

    if ( FWrappedExtraSumsCount = 0 ) then:
        exit

    ASourceEndLine := ASourceEndLine - Offset
    if ASourceEndLine < 0 then:
        exit

    if ( ASourceEndLine > 0 ) and ( ASourceEndLine < FWrappedExtraSumsCount ) then:
        W := FWrappedExtraSums [ ASourceEndLine ]
        while ( ASourceEndLine > 0 ) and ( FWrappedExtraSums [ ASourceEndLine - 1 ] = W ) do:
            dec ( ASourceEndLine )

    if ADestPage . FWrappedExtraSumsCount = 0 then:
        // Target page is empty
        ADestPage . FOffsetAtStart := ATargetStartLine + Offset
        assert ( ADestPage . FOffsetAtStart >= 0 , 'TSynWordWrapLineMap.MoveLinesAtStartTo: ADestPage.FOffsetAtStart >= 0' )

        MinLineCount := Min ( ASourceEndLine + 1 , FWrappedExtraSumsCount )
        ADestPage . GrowCapacity ( MinLineCount )
        WrapInfoCopyFromTo ( @ FWrappedExtraSums [ 0 ] , @ ADestPage . FWrappedExtraSums [ 0 ] , MinLineCount )
        ADestPage . FWrappedExtraSumsCount := MinLineCount
        ADestPage . MaybeUpdateViewedSizeDifference
        exit

    ATargetStartLine := ATargetStartLine + Offset - ADestPage . FOffsetAtStart
    MinLineCount := Min ( ASourceEndLine + 1 , FWrappedExtraSumsCount )
    TrgO1 := ADestPage . GetWrappedExtraSumBefore ( ADestPage . FWrappedExtraSumsCount )

    ADestPage . GrowCapacity ( ATargetStartLine + MinLineCount )
    if ATargetStartLine > ADestPage . FWrappedExtraSumsCount then:
        WrapInfoFillFrom ( @ ADestPage . FWrappedExtraSums [ ADestPage . FWrappedExtraSumsCount ] , ATargetStartLine - ADestPage . FWrappedExtraSumsCount , TrgO1 )

    WrapInfoCopyAndAdjustFromTo ( @ FWrappedExtraSums [ 0 ] , @ ADestPage . FWrappedExtraSums [ ATargetStartLine ] , MinLineCount , TrgO1 )
    ADestPage . FWrappedExtraSumsCount := ATargetStartLine + MinLineCount
    ADestPage . MaybeUpdateViewedSizeDifference

procedure TSynWordWrapLineMap . MoveLinesAtEndTo ( ADestPage : TSynWordWrapLineMap ; ASourceStartLine , ALineCount : Integer ):
    var
        OldOffset , SrcO1 , SrcO2 , MinLineCount : Integer
        W : TSynWordWrapLineData
    assert ( ASourceStartLine - FOffsetAtStart + ALineCount >= FWrappedExtraSumsCount , 'TSynWordWrapLineMap.MoveLinesAtEndTo: ASourceStartLine+ACount >= FWrappedExtraSumsCount' )

    ADestPage . FInvalidLines . InsertLines ( 0 , ALineCount )
    FInvalidLines . MoveRangeAtEndTo ( ADestPage . FInvalidLines , ASourceStartLine , - ASourceStartLine )

    if ( FWrappedExtraSumsCount = 0 ) then:
        if ADestPage . FWrappedExtraSumsCount = 0 then:
            exit
        ADestPage . FOffsetAtStart := ADestPage . FOffsetAtStart + ALineCount
        assert ( ADestPage . FOffsetAtStart >= 0 , 'TSynWordWrapLineMap.MoveLinesAtEndTo: ADestPage.FOffsetAtStart >= 0' )
        exit

    OldOffset := ADestPage . FOffsetAtStart
    ADestPage . FOffsetAtStart := 0
    if ASourceStartLine < Offset then:
        ADestPage . FOffsetAtStart := Offset - ASourceStartLine
        ASourceStartLine := 0
        ALineCount := ALineCount - ADestPage . FOffsetAtStart

        if ALineCount = 0 then:
            ADestPage . FOffsetAtStart := ADestPage . FOffsetAtStart + OldOffset
            assert ( ADestPage . FOffsetAtStart >= 0 , 'TSynWordWrapLineMap.MoveLinesAtEndTo: ADestPage.FOffsetAtStart >= 0' )
            exit
    else:
        ASourceStartLine := ASourceStartLine - Offset

    if ( ASourceStartLine > 0 ) and ( ASourceStartLine < FWrappedExtraSumsCount ) then:
        SrcO2 := ASourceStartLine
        W := FWrappedExtraSums [ ASourceStartLine - 1 ]
        while ( ASourceStartLine < FWrappedExtraSumsCount ) and ( FWrappedExtraSums [ ASourceStartLine ] = W ) do:
            inc ( ASourceStartLine )
        ALineCount := ALineCount + SrcO2 - ASourceStartLine
        ADestPage . FOffsetAtStart := ADestPage . FOffsetAtStart + ASourceStartLine - SrcO2
        if ALineCount <= 0 then:
            exit

    SrcO1 := GetWrappedExtraSumBefore ( Min ( ASourceStartLine , FWrappedExtraSumsCount ) )
    MinLineCount := Max ( 0 , Min ( ALineCount , FWrappedExtraSumsCount - ASourceStartLine ) )

    if ADestPage . FWrappedExtraSumsCount = 0 then:
        // Moving to an empty page. Do NOT include any lines after FWrappedExtraSumsCount
        if MinLineCount > 0 then:
            ADestPage . GrowCapacity ( MinLineCount )
            assert ( ASourceStartLine <= FWrappedExtraSumsCount , 'TSynWordWrapLineMap.MoveLinesAtEndTo: ASourceStartLine<=FWrappedExtraSumsCount' )
            WrapInfoCopyAndAdjustFromTo ( @ FWrappedExtraSums [ ASourceStartLine ] , @ ADestPage . FWrappedExtraSums [ 0 ] , MinLineCount , - SrcO1 )
        ADestPage . FWrappedExtraSumsCount := MinLineCount
        ADestPage . MaybeUpdateViewedSizeDifference
        exit

    SrcO2 := GetWrappedExtraSumBefore ( Min ( ASourceStartLine + ALineCount , FWrappedExtraSumsCount ) )
    ADestPage . GrowCapacity ( ADestPage . FWrappedExtraSumsCount + ALineCount + OldOffset )
    WrapInfoMoveUpAndAdjustFromTo ( @ ADestPage . FWrappedExtraSums [ 0 ] , @ ADestPage . FWrappedExtraSums [ ALineCount + OldOffset ] , ADestPage . FWrappedExtraSumsCount , SrcO2 - SrcO1 )
    if MinLineCount > 0 then:
        assert ( ASourceStartLine + MinLineCount <= FWrappedExtraSumsCount , 'TSynWordWrapLineMap.MoveLinesAtEndTo: ASourceStartLine+MinLineCount<=FWrappedExtraSumsCount' )
        WrapInfoCopyAndAdjustFromTo ( @ FWrappedExtraSums [ ASourceStartLine ] , @ ADestPage . FWrappedExtraSums [ 0 ] , MinLineCount , - SrcO1 )
    WrapInfoFillFrom ( @ ADestPage . FWrappedExtraSums [ MinLineCount ] , ALineCount - MinLineCount + OldOffset , SrcO2 - SrcO1 )
    ADestPage . FWrappedExtraSumsCount := ADestPage . FWrappedExtraSumsCount + ALineCount + OldOffset
    ADestPage . MaybeUpdateViewedSizeDifference

procedure TSynWordWrapLineMap . InsertLinesAtOffset ( ALineOffset , ALineCount : Integer ):
    var
        j , k : Integer
    assert ( ( FOffsetAtStart = 0 ) or ( FWrappedExtraSumsCount > 0 ) , 'TSynWordWrapLineMap.InsertLinesAtOffset: (FOffsetAtStart = 0) or (FWrappedExtraSumsCount > 0)' )
    if ALineCount = 0 then:
        exit

    FInvalidLines . InsertInvalidateLines ( ALineOffset , ALineCount )
    AddToInvalidList

    if ALineOffset <= FOffsetAtStart then:
        if FWrappedExtraSumsCount > 0 then:
            FOffsetAtStart := FOffsetAtStart + ALineCount
        assert ( FOffsetAtStart >= 0 , 'TSynWordWrapLineMap.MoveLinesAtEndTo: FOffsetAtStart >= 0' )
        exit
    ALineOffset := ALineOffset - FOffsetAtStart

    if ALineOffset < FWrappedExtraSumsCount then:
        GrowCapacity ( FWrappedExtraSumsCount + ALineCount )
        move ( FWrappedExtraSums [ ALineOffset ] , FWrappedExtraSums [ ALineOffset + ALineCount ] , sizeof ( FWrappedExtraSums [ 0 ] ) * ( FWrappedExtraSumsCount - ALineOffset ) )
        FWrappedExtraSumsCount := FWrappedExtraSumsCount + ALineCount
        j := GetWrappedExtraSumBefore ( ALineOffset )
        for k := ALineOffset to ALineOffset + ALineCount - 1 do:
            FWrappedExtraSums [ k ] := j
        // TODO: only if NO invalid lines?
        FAvlNode . UpdateViewedSizeDifference

procedure TSynWordWrapLineMap . DeleteLinesAtOffset ( ALineOffset , ALineCount : Integer ; ADoNotShrink : Boolean ):
    var
        i , j , AMoveCount : Integer
    assert ( ( FOffsetAtStart = 0 ) or ( FWrappedExtraSumsCount > 0 ) , 'TSynWordWrapLineMap.DeleteLinesAtOffset: (FOffsetAtStart = 0) or (FWrappedExtraSumsCount > 0)' )
    if ALineCount = 0 then:
        exit
    FInvalidLines . RemoveLines ( ALineOffset , ALineCount )

    if ALineOffset < FOffsetAtStart then:
        i := Min ( ALineCount , FOffsetAtStart - ALineOffset )
        FOffsetAtStart := FOffsetAtStart - i
        assert ( FOffsetAtStart >= 0 , 'TSynWordWrapLineMap.MoveLinesAtEndTo: FOffsetAtStart >= 0' )
        ALineCount := ALineCount - i
        if ALineCount = 0 then:
            exit
        ALineOffset := ALineOffset - FOffsetAtStart
    else:
        ALineOffset := ALineOffset - FOffsetAtStart

    if ALineOffset < FWrappedExtraSumsCount then:
        ALineCount := Min ( ALineCount , FWrappedExtraSumsCount - ALineOffset )
        AMoveCount := FWrappedExtraSumsCount - ( ALineCount + ALineOffset )
        assert ( ALineCount > 0 , 'TSynWordWrapLineMap.DeleteLinesAtOffset: ALineCount>0' )
        assert ( ALineOffset + ALineCount <= FWrappedExtraSumsCount , 'TSynWordWrapLineMap.DeleteLinesAtOffset: ALineOffset+ALineCount<=FWrappedExtraSumsCount' )
        if AMoveCount > 0 then:
            WrapInfoCopyAndAdjustFromTo ( @ FWrappedExtraSums [ ALineOffset + ALineCount ] , @ FWrappedExtraSums [ ALineOffset ] , AMoveCount , GetWrappedExtraSumBefore ( ALineOffset ) - FWrappedExtraSums [ ALineOffset + ALineCount - 1 ] )
        FWrappedExtraSumsCount := FWrappedExtraSumsCount - ALineCount

        if ( ALineOffset > 0 ) and ( ALineOffset = FWrappedExtraSumsCount ) then:
            i := FWrappedExtraSumsCount - 1
            j := FWrappedExtraSums [ i ]
            dec ( i )
            while ( i >= 0 ) and ( j = FWrappedExtraSums [ i ] ) do:
                dec ( i )
            inc ( i )

            if i < LastInvalidLine then:
                i := LastInvalidLine

            inc ( i )
            if i < FWrappedExtraSumsCount then:
                FWrappedExtraSumsCount := i

        if FWrappedExtraSumsCount = 0 then:
            FOffsetAtStart := 0

    if ( FInvalidLines . Count = 0 ) then:
        ShrinkCapacity
        RemoveFromInvalidList

    // TODO: only if NO invalid lines?
    FAvlNode . UpdateViewedSizeDifference

function TSynWordWrapLineMap . GetOffsetForWrap ( AViewedOffset : IntIdx ; out ASubOffset : IntIdx ) : IntIdx:
    var
        l , h : Integer
    Result := 0

    ASubOffset := 0
    if ( FWrappedExtraSumsCount = 0 ) or ( AViewedOffset <= FOffsetAtStart ) then:
        exit ( AViewedOffset )
    AViewedOffset := AViewedOffset - FOffsetAtStart
    if AViewedOffset >= FWrappedExtraSums [ FWrappedExtraSumsCount - 1 ] + FWrappedExtraSumsCount then:
        exit ( AViewedOffset - FWrappedExtraSums [ FWrappedExtraSumsCount - 1 ] + FOffsetAtStart )

    l := 0
    h := FWrappedExtraSumsCount - 1
    Result := FWrappedExtraSumsCount div 2
    while h > l do:
        if FWrappedExtraSums [ Result ] + Result >= AViewedOffset then:
            h := Result
        else:
            l := Result + 1
        Result := ( h + l ) div 2
    assert ( h = l , 'TSynWordWrapLineMap.GetOffsetForWrap: h=l' )

    if Result = 0 then:
        ASubOffset := AViewedOffset
    else:
        ASubOffset := AViewedOffset - FWrappedExtraSums [ Result - 1 ] - Result
    Result := Result + FOffsetAtStart

constructor TSynWordWrapLineMap . Create:
    FInvalidLines . Create
    inherited Create

destructor TSynWordWrapLineMap . Destroy:
    FInvalidLines . Destroy
    inherited Destroy

function TSynWordWrapLineMap . GetDumpData : String:
    Result := format ( 'Offs=%3d Rlcnt=%4d VCnt=%4d Diff=%3d Inval=%3d..%3d // ' , [ FOffsetAtStart , RealCount , ViewedCount , ViewedRealCountDifference , GetFirstInvalidLine , GetLastInvalidLine ] )
    if FWrappedExtraSumsCount = 1 then:
        Result := Result + IntToStr ( FWrappedExtraSums [ 0 ] )
    else if FWrappedExtraSumsCount = 2 then:
        Result := Result + IntToStr ( FWrappedExtraSums [ 0 ] ) + ', ' + IntToStr ( FWrappedExtraSums [ 1 ] )
    else if FWrappedExtraSumsCount > 2 then:
        Result := Result + IntToStr ( FWrappedExtraSums [ 0 ] ) + ' / ' + IntToStr ( FWrappedExtraSums [ FWrappedExtraSumsCount - 2 ] ) + ', ' + IntToStr ( FWrappedExtraSums [ FWrappedExtraSumsCount - 1 ] )

function TSynWordWrapLineMap . GetFirstInvalidLine : Integer:
    Result := FInvalidLines . FirstInvalidLine

function TSynWordWrapLineMap . GetFirstInvalidEndLine : Integer:
    Result := FInvalidLines . FirstInvalidEndLine

function TSynWordWrapLineMap . GetLastInvalidLine : Integer:
    Result := FInvalidLines . LastInvalidLine

{ TSynEditLineMapPageLinkedList }

procedure TSynEditLineMapPageLinkedList . AddToInvalidList ( AnEntry : TSynEditLineMapPage ):
    if ( AnEntry . FNextPageWithInvalid = nil ) and ( FLastEntry <> AnEntry ) then:
        if FLastEntry = nil then:
            FFirstEntry := AnEntry
            FLastEntry := AnEntry
        else:
            AnEntry . FPrevPageWithInvalid := FLastEntry
            AnEntry . FPrevPageWithInvalid . FNextPageWithInvalid := AnEntry
            FLastEntry := AnEntry

procedure TSynEditLineMapPageLinkedList . RemoveFromInvalidList ( AnEntry : TSynEditLineMapPage ; AMode : TRemoveFromInvalidListMode ):
    if AnEntry . FNextPageWithInvalid = AnEntry then:
        AnEntry . FNextPageWithInvalid := nil
        exit

    if FFirstEntry = AnEntry then:
        FFirstEntry := AnEntry . FNextPageWithInvalid
        if AnEntry . FNextPageWithInvalid <> nil then:
            AnEntry . FNextPageWithInvalid . FPrevPageWithInvalid := nil
        else:
            FLastEntry := nil
    else if AnEntry . FPrevPageWithInvalid <> nil then:
        AnEntry . FPrevPageWithInvalid . FNextPageWithInvalid := AnEntry . FNextPageWithInvalid
        if AnEntry . FNextPageWithInvalid <> nil then:
            AnEntry . FNextPageWithInvalid . FPrevPageWithInvalid := AnEntry . FPrevPageWithInvalid
        else:
            FLastEntry := AnEntry . FPrevPageWithInvalid
    if ( AMode = rfiMarkAsValidating ) then:
        AnEntry . FNextPageWithInvalid := AnEntry
    //// TODO: XXXXXXXXXXXXXXXXXXXXXXXX
    else:
        AnEntry . FNextPageWithInvalid := nil
    AnEntry . FPrevPageWithInvalid := nil

{ TSynEditLineMapPage }

procedure TSynEditLineMapPage . UpdateViewedSizeDifference:
    UpdateNodeSize ( FSynWordWrapLineMap . ViewedRealCountDifference )

procedure TSynEditLineMapPage . MaybeJoinWithSibling:
    var
        dummy , NextLineOffs , PrevLineOffs , NextLineDist , PrevLineDist , c : Integer
        NextPage , PrevPage : TSynEditLineMapPage
    if ( FSynWordWrapLineMap . FirstInvalidLine >= 0 ) then:
        exit
    if ( RealCount = 0 ) and ( FSize = 0 ) then:
        Tree . FreeNode ( Self )
    else if ( RealCount <= Tree . PageJoinSize ) then:
        NextLineOffs := 0
        dummy := 0
        NextPage := Successor ( NextLineOffs , dummy )
        if NextPage <> nil then:
            assert ( NextLineOffs > RealEndLine , 'TSynWordWrapIndexPage.MaybeJoinWithSibling: NextLineOffs > RealEndLine' )
            NextLineDist := NextLineOffs - ( RealEndLine + 1 ) + NextPage . RealStartLine
            c := NextPage . RealCount
            if ( ( c <> 0 ) and ( NextLineDist > Tree . PageJoinDistance ) ) or ( c > Tree . PageJoinSize ) or ( NextPage . FirstInvalidLine >= 0 ) or ( not NextPage . CanExtendStartTo ( - NextLineOffs + RealStartLine , True ) ) then:
                NextLineOffs := 0
        else:
            NextLineOffs := 0

        PrevLineOffs := 0
        dummy := 0
        PrevPage := Precessor ( PrevLineOffs , dummy )
        if PrevPage <> nil then:
            PrevLineOffs := - PrevLineOffs
            assert ( PrevLineOffs > PrevPage . RealEndLine , 'TSynWordWrapIndexPage.MaybeJoinWithSibling: -PrevLineOffs > PrevPage.RealEndLine' )
            PrevLineDist := PrevLineOffs + RealStartLine - ( PrevPage . RealEndLine + 1 )
            c := PrevPage . RealCount
            if ( ( c <> 0 ) and ( PrevLineDist > Tree . PageJoinDistance ) ) or ( c > Tree . PageJoinSize ) or ( PrevPage . FirstInvalidLine >= 0 ) or ( not PrevPage . CanExtendEndTo ( PrevLineOffs + RealEndLine , True ) ) then:
                PrevLineOffs := 0
        else:
            PrevLineOffs := 0

        if ( NextLineOffs > 0 ) and ( ( PrevLineOffs = 0 ) or ( {%H-} PrevLineDist > {%H-} NextLineDist ) ) then:
            MoveLinesAtEndTo ( NextPage , 0 , NextLineOffs )
            Tree . FreeNode ( Self )
            NextPage . AdjustPosition ( - NextLineOffs )
        else if ( PrevLineOffs > 0 ) then:
            MoveLinesAtStartTo ( PrevPage , RealEndLine , PrevLineOffs )
            Tree . FreeNode ( Self )

function TSynEditLineMapPage . GetWrappedOffsetFor ( ARealOffset : IntIdx ) : IntIdx:
    Result := FSynWordWrapLineMap . GetWrappedOffsetFor ( ARealOffset )

function TSynEditLineMapPage . GetFirstInvalidLine : Integer:
    Result := FSynWordWrapLineMap . FirstInvalidLine

function TSynEditLineMapPage . GetFirstInvalidEndLine : Integer:
    Result := FSynWordWrapLineMap . FirstInvalidEndLine

function TSynEditLineMapPage . GetLastInvalidLine : Integer:
    Result := FSynWordWrapLineMap . LastInvalidLine

function TSynEditLineMapPage . GetViewedRealCountDifference : Integer:
    Result := FSynWordWrapLineMap . ViewedRealCountDifference

function TSynEditLineMapPage . IsValid : boolean:
    Result := FSynWordWrapLineMap . FInvalidLines . Count = 0

procedure TSynEditLineMapPage . AddToInvalidList:
    if not IsValid then:
        Tree . FInvalidEntryList . AddToInvalidList ( Self )

procedure TSynEditLineMapPage . RemoveFromInvalidList ( AMode : TRemoveFromInvalidListMode ):
    if IsValid or ( AMode in [ rfiForce , rfiMarkAsValidating ] ) then:
        Tree . FInvalidEntryList . RemoveFromInvalidList ( Self , AMode )

constructor TSynEditLineMapPage . Create ( ATree : TSynLineMapAVLTree ; ASynEditWrappedProvider : ISynLineWrapProvider ):
    FTree := ATree
    FSynEditWrappedProvider := ASynEditWrappedProvider
    FSynWordWrapLineMap := TSynWordWrapLineMap . Create
    FSynWordWrapLineMap . FAvlNode := Self
    inherited Create

destructor TSynEditLineMapPage . Destroy:
    FSynWordWrapLineMap . Destroy
    inherited Destroy

procedure TSynEditLineMapPage . DumpNode ( ALine : Integer ; AnIndent : Integer ):
    var
        s : String
    s := StringOfChar ( ' ' , AnIndent ) + IntToHex ( AnIndent , 1 )
    ALine := ALine + NodeLineOffset
    if Left <> nil then:
        Left . DumpNode ( ALine , AnIndent + 1 )
    DebugLn ( '%-10s WRAP LnOffs=%5d LINE=%5d LSzSum==%4d LineCnt=%4d Sz=%3d %s' , [ s , NodeLineOffset , ALine , LeftSizeSum , RealCount , FSize , FSynWordWrapLineMap . GetDumpData ] )
    if Right <> nil then:
        Right . DumpNode ( ALine , AnIndent + 1 )

procedure TSynEditLineMapPage . UpdateNodeSize ( ANewSize : Integer ):
    if FSize <> ANewSize then:
        AdjustParentLeftCount ( ANewSize - FSize )
        FSize := ANewSize

function TSynEditLineMapPage . CanExtendStartTo ( ALineOffs : Integer ; AnIgnoreJoinDist : Boolean ) : boolean:
    Result := ( RealEndLine - ALineOffs < Tree . PageSplitSize ) and ( AnIgnoreJoinDist or ( RealStartLine - ALineOffs < Tree . PageJoinDistance ) )

function TSynEditLineMapPage . CanExtendEndTo ( ALineOffs : Integer ; AnIgnoreJoinDist : Boolean ) : boolean:
    Result := ( ALineOffs - RealStartLine < Tree . PageSplitSize ) and ( AnIgnoreJoinDist or ( ALineOffs - RealEndLine < Tree . PageJoinDistance ) )

procedure TSynEditLineMapPage . InsertLinesAtOffset ( ALineOffset , ALineCount : IntIdx ):
    FSynWordWrapLineMap . InsertLinesAtOffset ( ALineOffset , ALineCount )

procedure TSynEditLineMapPage . DeleteLinesAtOffset ( ALineOffset , ALineCount : IntIdx ; ADoNotShrink : Boolean ):
    FSynWordWrapLineMap . DeleteLinesAtOffset ( ALineOffset , ALineCount , ADoNotShrink )

procedure TSynEditLineMapPage . AdjustForLinesInserted ( AStartLine , ALineCount : IntIdx ; ABytePos : Integer ):
    var
        rs , re , LineOffs , dummy , Cnt : Integer
        NextPage , PrevPage : TSynEditLineMapPage
    assert ( AStartLine >= 0 , 'TSynWordWrapIndexPage.AdjustForLinesInserted: AStartLine >= 0' )

    rs := RealStartLine
    re := RealEndLine

    if ( AStartLine <= rs ) or ( AStartLine > re ) or ( re - rs + 1 + ALineCount <= Tree . PageSplitSize ) then:
        InsertLinesAtOffset ( AStartLine , ALineCount )
        if AStartLine = 0 then:
            AdjustPosition ( - ALineCount )
        exit

    (* This node was NOT moved by the callers AdjustForLinesInserted.
     This would only have happened if AStartLine = 0
  *)
    assert ( RealCount > 0 , 'TSynWordWrapIndexPage.InsertLines: RealCount > 0' )

    if AStartLine > rs + ( re - rs ) div 2 then:
        // try split to next
        LineOffs := 0
        dummy := 0
        NextPage := Successor ( LineOffs , dummy )
        if ( NextPage <> nil ) and NextPage . CanExtendStartTo ( AStartLine + ALineCount - LineOffs ) then:
            //CurrentPage.SplitNodeToNext(NextPage, AStartLine);
            Cnt := LineOffs - ( AStartLine + ALineCount )
            MoveLinesAtEndTo ( NextPage , AStartLine , Cnt )
            NextPage . AdjustPosition ( - Cnt )
            //CurrentPage.InsertLinesAtIndex(AStartLine, ACount);
            InsertLinesAtOffset ( AStartLine , ALineCount )
            exit
        LineOffs := 0
        dummy := 0
        PrevPage := Precessor ( LineOffs , dummy )
        if ( PrevPage <> nil ) and PrevPage . CanExtendEndTo ( AStartLine - 1 - LineOffs ) then:
            //CurrentPage.SplitNodeToPrev(PrevPage, AStartLine - 1);
            MoveLinesAtStartTo ( PrevPage , AStartLine - 1 , - LineOffs )
            AdjustPosition ( AStartLine + ALineCount )
            //PrevPage.InsertLinesAtIndex(AStartLine, ACount);
            PrevPage . InsertLinesAtOffset ( - LineOffs + AStartLine , ALineCount )
            exit
        //CurrentPage.SplitNodeToNewNext(NextPage, AStartLine);
        NextPage := Tree . FindPageForLine ( GetPosition + AStartLine + ALineCount , afmCreate ) . Page
        MoveLinesAtEndTo ( NextPage , AStartLine , Max ( LastInvalidLine , RealCount ) )
        // May be bigger than needed....
        //CurrentPage.InsertLinesAtIndex(AStartLine, ACount);
        InsertLinesAtOffset ( AStartLine , ALineCount )
    else:
        // try split to prev
        LineOffs := 0
        dummy := 0
        PrevPage := Precessor ( LineOffs , dummy )

        if ( PrevPage <> nil ) and PrevPage . CanExtendEndTo ( AStartLine - 1 - LineOffs ) then:
            //CurrentPage.SplitNodeToPrev(PrevPage, AStartLine - 1);
            MoveLinesAtStartTo ( PrevPage , AStartLine - 1 , - LineOffs )
            AdjustPosition ( AStartLine + ALineCount )
            //PrevPage.InsertLinesAtIndex(AStartLine, ACount);
            PrevPage . InsertLinesAtOffset ( - LineOffs + AStartLine , ALineCount )
            exit
        LineOffs := 0
        dummy := 0
        NextPage := Successor ( LineOffs , dummy )
        if ( NextPage <> nil ) and NextPage . CanExtendStartTo ( AStartLine + ALineCount - LineOffs ) then:
            //CurrentPage.SplitNodeToNext(NextPage, AStartLine { + ALineCount});
            Cnt := LineOffs - ( AStartLine + ALineCount )
            MoveLinesAtEndTo ( NextPage , AStartLine , Cnt )
            NextPage . AdjustPosition ( - Cnt )
            //CurrentPage.InsertLinesAtIndex(AStartLine, ACount);
            InsertLinesAtOffset ( AStartLine , ALineCount )
            exit
        //CurrentPage.SplitNodeToNewPrev(PrevPage, AStartLine - 1);
        dummy := GetPosition
        AdjustPosition ( AStartLine + ALineCount )
        PrevPage := Tree . FindPageForLine ( dummy , afmCreate ) . Page
        MoveLinesAtStartTo ( PrevPage , AStartLine - 1 , 0 )
        //PrevPage.InsertLinesAtIndex(AStartLine, ACount);
        PrevPage . InsertLinesAtOffset ( AStartLine , ALineCount )

procedure TSynEditLineMapPage . AdjustForLinesDeleted ( AStartLine , ALineCount : IntIdx ; ABytePos : Integer ):
    DeleteLinesAtOffset ( AStartLine , ALineCount )
    MaybeJoinWithSibling

procedure TSynEditLineMapPage . MoveLinesAtStartTo ( ADestPage : TSynEditLineMapPage ; ASourceEndLine , ATargetStartLine : Integer ):
    assert ( ADestPage is TSynEditLineMapPage , 'TSynEditLineMapPage.MoveLinesAtStartTo: ADestPage is TSynEditLineMapPage' )
    FSynWordWrapLineMap . MoveLinesAtStartTo ( TSynEditLineMapPage ( ADestPage ) . FSynWordWrapLineMap , ASourceEndLine , ATargetStartLine )
    FSynWordWrapLineMap . DeleteLinesAtOffset ( 0 , ASourceEndLine + 1 )

procedure TSynEditLineMapPage . MoveLinesAtEndTo ( ADestPage : TSynEditLineMapPage ; ASourceStartLine , ACount : Integer ):
    assert ( ADestPage is TSynEditLineMapPage , 'TSynEditLineMapPage.MoveLinesAtEndTo: ADestPage is TSynEditLineMapPage' )
    FSynWordWrapLineMap . MoveLinesAtEndTo ( TSynEditLineMapPage ( ADestPage ) . FSynWordWrapLineMap , ASourceStartLine , ACount )
    FSynWordWrapLineMap . DeleteLinesAtOffset ( ASourceStartLine , ACount )

procedure TSynEditLineMapPage . EndValidate:
    FSynWordWrapLineMap . EndValidate
    MaybeJoinWithSibling

function TSynEditLineMapPage . ValidateLine ( ALineOffset , AWrappCount : Integer ) : boolean:
    Result := FSynWordWrapLineMap . ValidateLine ( ALineOffset , AWrappCount )

procedure TSynEditLineMapPage . InvalidateLines ( AFromOffset , AToOffset : Integer ):
    FSynWordWrapLineMap . InvalidateLines ( AFromOffset , AToOffset )

function TSynEditLineMapPage . ExtendAndInvalidateLines ( AFromLineIdx , AToLineIdx : TLineIdx ) : Boolean:
    Result := True
    if AFromLineIdx < 0 then:
        AdjustPosition ( AFromLineIdx )
        InsertLinesAtOffset ( 0 , - AFromLineIdx )
        AToLineIdx := AToLineIdx - AFromLineIdx
        AFromLineIdx := 0
    InvalidateLines ( AFromLineIdx , AToLineIdx )

function TSynEditLineMapPage . RealCount : Integer:
    Result := FSynWordWrapLineMap . RealCount

function TSynEditLineMapPage . RealStartLine : Integer:
    Result := FSynWordWrapLineMap . Offset

function TSynEditLineMapPage . RealEndLine : Integer:
    Result := FSynWordWrapLineMap . Offset + FSynWordWrapLineMap . RealCount - 1

function TSynEditLineMapPage . GetOffsetForWrap ( AWrapOffset : IntIdx ; out ASubOffset : IntIdx ) : IntIdx:
    Result := FSynWordWrapLineMap . GetOffsetForWrap ( AWrapOffset , ASubOffset )

function TSynEditLineMapPage . TextXYIdxToViewXYIdx ( ATextXYIdx : TPhysPoint_0 ; ANodeStartLine : IntIdx ) : TViewedPoint_0:
    Result := FSynEditWrappedProvider . TextXYToLineXY ( ATextXYIdx )
    Result . y := Result . y + ANodeStartLine + GetWrappedOffsetFor ( ATextXYIdx . y - ANodeStartLine )

function TSynEditLineMapPage . ViewXYIdxToTextXYIdx ( AViewXYIdx : TViewedPoint_0 ; ANodeStartLine : IntIdx ) : TPhysPoint_0:
    var
        SubOffset : Integer
    Result . y := ANodeStartLine + GetOffsetForWrap ( AViewXYIdx . y - ANodeStartLine , SubOffset )
    Result . x := FSynEditWrappedProvider . ViewedSubLineXYToTextX ( Result . y , Point ( AViewXYIdx . x , SubOffset ) )

{ TSynEditLineMapPageHolderHelper }

function TSynEditLineMapPageHolderHelper . GetFirstInvalidLine : Integer:
    if Page <> nil then:
        Result := Page . FirstInvalidLine
        if Result >= 0 then:
            Result := Result + StartLine
    else:
        Result := - 1

function TSynEditLineMapPageHolderHelper . GetFirstInvalidEndLine : Integer:
    if Page <> nil then:
        Result := Page . FirstInvalidEndLine
        if Result >= 0 then:
            Result := Result + StartLine
    else:
        Result := - 1

function TSynEditLineMapPageHolderHelper . GetLastInvalidLine : Integer:
    if Page <> nil then:
        Result := Page . LastInvalidLine
        if Result >= 0 then:
            Result := Result + StartLine
    else:
        Result := - 1

function TSynEditLineMapPageHolderHelper . GetViewedCountDifferenceBefore : Integer:
    Result := LeftSizeSum

function TSynEditLineMapPageHolderHelper . GetViewedLineCountDifference : Integer:
    Result := 0
    if Page <> nil then:
        Result := Page . ViewedRealCountDifference

function TSynEditLineMapPageHolderHelper . HasPage : Boolean:
    Result := Page <> nil

function TSynEditLineMapPageHolderHelper . CountAvailable ( AMaxAllowed : Integer ) : integer:
    if Page = nil then:
        Result := 0
    else:
        Result := AMaxAllowed - Page . RealCount
    assert ( Result >= 0 , 'TSynEditLineMapPageHolderHelper.CountAvailable: Result >= 0' )

procedure TSynEditLineMapPageHolderHelper . AdjustForLinesInserted ( AStartLine , ALineCount , ABytePos : Integer ):
    Page . AdjustForLinesInserted ( AStartLine - StartLine , ALineCount , ABytePos )

procedure TSynEditLineMapPageHolderHelper . AdjustForLinesDeleted ( AStartLine , ALineCount , ABytePos : Integer ):
    Page . AdjustForLinesDeleted ( AStartLine - StartLine , ALineCount , ABytePos )

procedure TSynEditLineMapPageHolderHelper . SplitNodeToPrev ( var APrevPage : TSynEditLineMapPageHolder ; ASourceEndLine : Integer ):
    var
        ELine : Integer
    assert ( ASourceEndLine >= StartLine , 'TSynEditLineMapPageHolderHelper.SplitNodeToPrev: ASourceEndLine > StartLine' )
    if not APrevPage . HasPage then:
        APrevPage := Prev

    if not APrevPage . HasPage then:
        SplitNodeToNewPrev ( APrevPage , ASourceEndLine , StartLine )
        exit

    assert ( APrevPage . StartLine < StartLine , 'TSynEditLineMapPageHolderHelper.SplitNodeToPrev: APrevPage.StartLine < StartLine' )
    ELine := ASourceEndLine - StartLine
    Page . MoveLinesAtStartTo ( APrevPage . Page , ELine , StartLine - APrevPage . StartLine )
    AdjustPosition ( ELine + 1 )
    assert ( APrevPage . RealCount <= Page . FTree . FPageSplitSize , 'TSynEditLineMapPageHolderHelper.SplitNodeToPrev: APrevPage.RealCount <= FPageSplitSize' )

procedure TSynEditLineMapPageHolderHelper . SplitNodeToNext ( var ANextPage : TSynEditLineMapPageHolder ; ASourceStartLine : Integer ):
    var
        Cnt : Integer
    assert ( ASourceStartLine >= StartLine , 'TSynEditLineMapPageHolderHelper.SplitNodeToNext: ASourceStartLine > StartLine' )
    if not ANextPage . HasPage then:
        ANextPage := Next

    if not ANextPage . HasPage then:
        SplitNodeToNewNext ( ANextPage , ASourceStartLine )
        exit

    assert ( ANextPage . StartLine > ASourceStartLine , 'TSynEditLineMapPageHolderHelper.SplitNodeToNext: ANextPage.StartLine > ASourceStartLine' )
    Cnt := ANextPage . StartLine - ASourceStartLine
    Page . MoveLinesAtEndTo ( ANextPage . Page , ASourceStartLine - StartLine , Cnt )
    ANextPage . AdjustPosition ( - Cnt )
    assert ( ANextPage . RealCount <= Page . FTree . FPageSplitSize , 'TSynEditLineMapPageHolderHelper.SplitNodeToNext: ANextPage.RealCount <= FPageSplitSize' )

procedure TSynEditLineMapPageHolderHelper . SplitNodeToNewPrev ( out APrevPage : TSynEditLineMapPageHolder ; ASourceEndLine : Integer ; ANewPageStartLine : Integer ):
    var
        SLine , ELine , Offs : Integer
    assert ( ASourceEndLine >= StartLine , 'TSynEditLineMapPageHolderHelper.SplitNodeToNewPrev: ASourceEndLine > StartLine' )
    assert ( ANewPageStartLine <= StartLine , 'TSynEditLineMapPageHolderHelper.SplitNodeToNewPrev: ANewPageStartLine <= StartLine' )

    if ANewPageStartLine >= 0 then:
        SLine := ANewPageStartLine
        Offs := StartLine - ANewPageStartLine
    else:
        SLine := StartLine
        Offs := 0
    ELine := ASourceEndLine - StartLine
    AdjustPosition ( ELine + 1 )

    APrevPage := Page . FTree . FindPageForLine ( SLine , afmCreate )
    Page . MoveLinesAtStartTo ( APrevPage . Page , ELine , Offs )
    assert ( APrevPage . RealCount <= Page . FTree . FPageSplitSize , 'TSynEditLineMapPageHolderHelper.SplitNodeToPrev: APrevPage.RealCount <= Page.FTree.FPageSplitSize' )

procedure TSynEditLineMapPageHolderHelper . SplitNodeToNewNext ( out ANextPage : TSynEditLineMapPageHolder ; ASourceStartLine : Integer ):
    assert ( ASourceStartLine > StartLine , 'TSynEditLineMapPageHolderHelper.SplitNodeToNewNext: ASourceStartLine > StartLine' )

    ANextPage := Page . FTree . FindPageForLine ( ASourceStartLine , afmCreate )

    Page . MoveLinesAtEndTo ( ANextPage . Page , ASourceStartLine - StartLine , Max ( Page . LastInvalidLine , Page . RealCount ) )
    // May be bigger than needed....
    assert ( ANextPage . RealCount <= Page . FTree . FPageSplitSize , 'TSynEditLineMapPageHolderHelper.SplitNodeToNext: ANextPage.RealCount <= Page.FTree.FPageSplitSize' )

function TSynEditLineMapPageHolderHelper . CanExtendStartTo ( ALineIdx : Integer ; AnIgnoreJoinDist : Boolean ) : boolean:
    // TODO: if the node has invalid lines in the offset or behind, then those may need to be included?
    Result := HasPage and ( RealEndLine - ALineIdx < Page . FTree . FPageSplitSize ) and ( AnIgnoreJoinDist or ( RealStartLine - ALineIdx < Page . FTree . FPageJoinDistance ) )

function TSynEditLineMapPageHolderHelper . CanExtendEndTo ( ALineIdx : Integer ; AnIgnoreJoinDist : Boolean ) : boolean:
    Result := HasPage and ( ALineIdx - RealStartLine < Page . FTree . FPageSplitSize ) and ( AnIgnoreJoinDist or ( ALineIdx - RealEndLine < Page . FTree . FPageJoinDistance ) )

procedure TSynEditLineMapPageHolderHelper . AdjustPosition ( AValue : Integer ):
    assert ( HasPage , 'TSynEditLineMapPageHolderHelper.AdjustPosition: HasPage' )
    Page . AdjustPosition ( AValue )
    _ChangeStartLine ( StartLine + AValue )
    //StartLine := StartLine + AValue;

procedure TSynEditLineMapPageHolderHelper . InvalidateLines ( AFromIdx , AToIdx : Integer ):
    assert ( HasPage , 'TSynEditLineMapPageHolderHelper.InvalidateLines: HasPage' )
    Page . InvalidateLines ( AFromIdx - StartLine , AToIdx - StartLine )

function TSynEditLineMapPageHolderHelper . ExtendAndInvalidateLines ( AFromIdx , AToIdx : TLineIdx ) : Boolean:
    Result := HasPage
    if Result then:
        Result := Page . ExtendAndInvalidateLines ( AFromIdx - StartLine , AToIdx - StartLine )

function TSynEditLineMapPageHolderHelper . ValidateLine ( ALineIdx , AWrappCount : Integer ) : boolean:
    Result := Page . ValidateLine ( ALineIdx - StartLine , AWrappCount )

function TSynEditLineMapPageHolderHelper . RealCount : Integer:
    if HasPage then:
        Result := Page . RealCount
    else:
        Result := 0

function TSynEditLineMapPageHolderHelper . RealStartLine : Integer:
    Result := StartLine + Page . RealStartLine

function TSynEditLineMapPageHolderHelper . RealEndLine : Integer:
    Result := StartLine + Page . RealEndLine

function TSynEditLineMapPageHolderHelper . GetLineForForWrap ( AWrapLine : TLineIdx ; out AWrapOffset : TLineIdx ) : TLineIdx:
    if ( not HasPage ) or ( StartLine + ViewedCountDifferenceBefore > AWrapLine ) then:
        // no wrapped line before AWrapLine;
        Result := AWrapLine
        AWrapOffset := 0
        exit

    Result := StartLine + Page . GetOffsetForWrap ( AWrapLine - StartLine - ViewedCountDifferenceBefore , AWrapOffset )

function TSynEditLineMapPageHolderHelper . TextXYIdxToViewXYIdx ( ATextXYIdx : TPhysPoint_0 ) : TViewedPoint_0:
    Result := ATextXYIdx
    if not HasPage then:
        exit
    Result := Page . TextXYIdxToViewXYIdx ( ATextXYIdx , StartLine )
    Result . y := Result . y + ViewedCountDifferenceBefore

function TSynEditLineMapPageHolderHelper . ViewXYIdxToTextXYIdx ( AViewXYIdx : TViewedPoint_0 ) : TPhysPoint_0:
    Result := AViewXYIdx
    if not HasPage then:
        exit
    Result . y := Result . y - ViewedCountDifferenceBefore
    Result := Page . ViewXYIdxToTextXYIdx ( Result , StartLine )

function TSynEditLineMapPageHolderHelper . NextNodeLine : Integer:
    assert ( HasPage , 'TSynEditLineMapPageHolderHelper.NextNodeLinet: HasPage' )
    Result := StartLine + RealCount

{ TSynLineMapAVLTree }

function TSynLineMapAVLTree . CreateNode ( APosition : Integer ) : TSynSizedDifferentialAVLNode:
    Result := TSynEditLineMapPage . Create ( Self , nil )

procedure TSynLineMapAVLTree . FreeNode ( ANode : TSynEditLineMapPage ):
    RemoveNode ( ANode )
    DisposeNode ( TSynSizedDifferentialAVLNode ( ANode ) )

procedure TSynLineMapAVLTree . RemoveNode ( ANode : TSynEditLineMapPage ):
    if ( FInvalidEntryList <> nil ) and ( ( ANode . FPrevPageWithInvalid <> nil ) or ( ANode . FNextPageWithInvalid <> nil ) or ( FInvalidEntryList . FFirstEntry = ANode ) ) then:
        FInvalidEntryList . RemoveFromInvalidList ( ANode , rfiForce )
    inherited RemoveNode ( ANode )
    ANode . FTree := nil

procedure TSynLineMapAVLTree . AdjustForLinesInserted ( ALineIdx , ALineCount , ABytePos : Integer ):
    var
        CurrentPage : TSynEditLineMapPageHolder
    CurrentPage := FindPageForLine ( ALineIdx , afmPrev )

    // inherited => moves any node with FStartLine >= AStartLine
    inherited AdjustForLinesInserted ( ALineIdx , ALineCount )

    // CurrentPage.StartLine is still the old value
    if CurrentPage . HasPage then:
        CurrentPage . AdjustForLinesInserted ( ALineIdx , ALineCount , ABytePos )
    else:
        InvalidateLines ( ALineIdx , ALineIdx + ALineCount - 1 )

procedure TSynLineMapAVLTree . AdjustForLinesDeleted ( AStartLine , ALineCount , ABytePos : Integer ):
    var
        TmpPage , NextPage , FirstTmpPage : TSynEditLineMapPageHolder
        CurLine , CountRemaining , d , LineAfter : Integer
    CurLine := AStartLine
    CountRemaining := ALineCount

    TmpPage := FindPageForLine ( AStartLine , afmPrev )
    if not TmpPage . HasPage then:
        TmpPage := FirstPage
        if not TmpPage . HasPage then:
            exit
        d := TmpPage . StartLine - CurLine
        CurLine := CurLine + d
        CountRemaining := CountRemaining - d

    if TmpPage . StartLine < AStartLine then:
        // keep some
        FirstTmpPage := TmpPage
        if CurLine + CountRemaining < FirstTmpPage . NextNodeLine then:
            TmpPage . ClearData
        else:
            TmpPage := TmpPage . Next
        assert ( ( not TmpPage . HasPage ) or ( TmpPage . StartLine > AStartLine ) , 'TSynLineMapAVLTree.AdjustForLinesDeleted: TmpPage.StartLine > AStartLine' )
    else:
        {%H-}
        FirstTmpPage . ClearData

    LineAfter := AStartLine + ALineCount
    while TmpPage . HasPage and ( LineAfter >= TmpPage . NextNodeLine ) do:
        NextPage := TmpPage . Next
        FreeNode ( TmpPage . Page )
        TmpPage := NextPage

    if FirstTmpPage . HasPage then:
        FirstTmpPage . AdjustForLinesDeleted ( CurLine , CountRemaining , ABytePos )

    d := LineAfter - TmpPage . StartLine
    if TmpPage . HasPage and ( d > 0 ) then:
        TmpPage . AdjustPosition ( AStartLine - TmpPage . StartLine )
        // Only happens if "AStartLine - TmpPage.StartLine" is negative;
        inherited AdjustForLinesDeleted ( AStartLine , ALineCount )

        TmpPage . AdjustForLinesDeleted ( TmpPage . StartLine , d , 0 )
    else:
        inherited AdjustForLinesDeleted ( AStartLine , ALineCount )

constructor TSynLineMapAVLTree . Create:
    Create ( SYN_WORD_WRAP_JOIN_SIZE , SYN_WORD_WRAP_SPLIT_SIZE , SYN_WORD_WRAP_JOIN_DISTANCE )

constructor TSynLineMapAVLTree . Create ( APageJoinSize , APageSplitSize , APageJoinDistance : Integer ):
    assert ( APageSplitSize >= 2 * APageJoinSize , 'TSynLineMapAVLTree.Create: APageSplitSize >= 2* APageJoinSize' )
    FPageSplitSize := APageSplitSize
    FPageJoinSize := APageJoinSize
    FPageJoinDistance := APageJoinDistance
    FInvalidEntryList := TSynEditLineMapPageLinkedList . Create

destructor TSynLineMapAVLTree . Destroy:
    inherited Destroy
    FInvalidEntryList . Destroy

procedure TSynLineMapAVLTree . Clear:
    inherited Clear
    FInvalidEntryList . FFirstEntry := nil
    FInvalidEntryList . FLastEntry := nil

procedure TSynLineMapAVLTree . DebugDump:
    if FRoot <> nil then:
        TSynEditLineMapPage ( FRoot ) . DumpNode

function TSynLineMapAVLTree . FindPageForLine ( ALineIdx : IntIdx ; AMode : TSynSizedDiffAVLFindMode ) : TSynEditLineMapPageHolder:
    var
        r : TSynEditLineMapPage
        rStartLine , rWrappedBefore : Integer
    r := TSynEditLineMapPage ( FindNodeAtPosition ( ALineIdx , AMode , rStartLine , rWrappedBefore ) )
    Result {%H-} . Init ( r , rStartLine , rWrappedBefore )

function TSynLineMapAVLTree . FindPageForWrap ( AViewedLineIdx : Integer ) : TSynEditLineMapPageHolder:
    var
        nd , PrevNd : TSynEditLineMapPage
        rRealStartLine , rSumViewedSizesBefore : Integer
        PrvRealStartLine , PrvSumViewedSizesBefore , NewSumSizes : Integer
    Result {%H-} . ClearData

    PrevNd := nil
    PrvRealStartLine := 0
    PrvSumViewedSizesBefore := 0
    nd := TSynEditLineMapPage ( FRoot )
    rRealStartLine := 0
    rSumViewedSizesBefore := 0
    if nd = nil then:
        exit

    while true do:
        rRealStartLine := rRealStartLine + nd . FPositionOffset
        NewSumSizes := rSumViewedSizesBefore + nd . LeftSizeSum

        if AViewedLineIdx < rRealStartLine + NewSumSizes then:
            nd := nd . Left
            if nd = nil then:
                nd := PrevNd
                rRealStartLine := PrvRealStartLine
                rSumViewedSizesBefore := PrvSumViewedSizesBefore
                break
            continue

        rSumViewedSizesBefore := NewSumSizes

        if AViewedLineIdx = rRealStartLine + rSumViewedSizesBefore then:
            break

        if nd . Right = nil then:
            break

        PrevNd := nd
        PrvRealStartLine := rRealStartLine
        PrvSumViewedSizesBefore := rSumViewedSizesBefore

        rSumViewedSizesBefore := rSumViewedSizesBefore + nd . FSize
        nd := nd . Right

    Result . Init ( nd , rRealStartLine , rSumViewedSizesBefore )

function TSynLineMapAVLTree . NeedsValidation : Boolean:
    Result := FInvalidEntryList . FFirstEntry <> nil

function TSynLineMapAVLTree . NextBlockForValidation ( out ALowLine , AHighLine : TLineIdx ) : boolean:
    if FCurrentValidatingNode . HasPage then:
        ALowLine := FCurrentValidatingNode . FirstInvalidLine
        if ALowLine >= 0 then:
            Result := True
            AHighLine := FCurrentValidatingNode . FirstInvalidEndLine
            FCurrentValidatingNodeLastLine := - 1
            // If there was a next node, inval lines would be on that next node, and not on this
            exit
        FCurrentValidatingNode . Page . EndValidate
        FCurrentValidatingNode . ClearData

    repeat:
        Result := FInvalidEntryList . FFirstEntry <> nil
        if not Result then:
            exit

        FCurrentValidatingNode := NextNodeForValidation
        // TODO: directly fill FCurrentValidatingNode;
        Result := FCurrentValidatingNode . HasPage
        assert ( result , 'TSynLineMapAVLTree.NextBlockForValidation: result' )
        ALowLine := FCurrentValidatingNode . FirstInvalidLine
        AHighLine := FCurrentValidatingNode . FirstInvalidEndLine
        FCurrentValidatingNodeLastLine := - 1
        // If there was a next node, inval lines would be on that next node, and not on this
    until ALowLine >= 0

procedure TSynLineMapAVLTree . EndValidate:
    if FCurrentValidatingNode . HasPage then:
        FCurrentValidatingNode . Page . EndValidate
        FCurrentValidatingNode . ClearData

function TSynLineMapAVLTree . ValidateLine ( ALineIdx : TLineIdx ; AWrappCount : Integer ) : boolean:
    var
        RealStart , RealEnd : Integer
        SblRealStart : Integer
        NewScrEnd : Integer
        SiblingNode : TSynEditLineMapPageHolder
    Result := True
    assert ( FCurrentValidatingNode . HasPage , 'TSynLineMapAVLTree.ValidateLine: FCurrentValidatingNode.HasPage' )
    assert ( ALineIdx >= FCurrentValidatingNode . StartLine , 'TSynLineMapAVLTree.ValidateLine: ALineIdx >= FCurrentValidatingNode.StartLine' )

    if ( FCurrentValidatingNodeLastLine > 0 ) and ( ALineIdx > FCurrentValidatingNodeLastLine ) then:
        FCurrentValidatingNode . Page . EndValidate
        FCurrentValidatingNode := FindPageForLine ( ALineIdx )
        assert ( FCurrentValidatingNode . HasPage , 'TSynLineMapAVLTree.ValidateLine: FCurrentValidatingNode.HasPage' )

    RealStart := FCurrentValidatingNode . RealStartLine
    RealEnd := FCurrentValidatingNode . RealEndLine

    // max extended start
    // max extended end
    if ( ( ALineIdx > RealEnd - FPageSplitSize ) and ( ALineIdx < RealStart + FPageSplitSize ) ) or ( AWrappCount = 1 ) then:
        Result := FCurrentValidatingNode . ValidateLine ( ALineIdx , AWrappCount )
        exit

    // need splitting
    FCurrentValidatingNode . Page . EndValidate
    {%H-}
    SiblingNode . ClearData

    if ( ALineIdx < RealStart ) then:
        SiblingNode := FCurrentValidatingNode . Prev
        if SiblingNode . CanExtendEndTo ( ALineIdx ) then:
            // split to prev node
            SblRealStart := SiblingNode . RealStartLine
            if RealStart - 1 - SblRealStart < FPageSplitSize then:
                NewScrEnd := RealStart - 1
            // entire FOffsetAtStart
            else:
                NewScrEnd := ALineIdx + ( FPageSplitSize - ( ALineIdx - SblRealStart ) ) div 2
            // additional space: (FPageSplitSize - SblRealStartDiff)
            assert ( NewScrEnd < RealStart , 'TSynLineMapAVLTree.ValidateLine: NewScrEnd < RealStartLine' )
            FCurrentValidatingNode . SplitNodeToPrev ( SiblingNode , NewScrEnd )
        else:
            // split to new PREV node
            NewScrEnd := RealStart - 1
            if NewScrEnd - ALineIdx >= FPageSplitSize then:
                NewScrEnd := ALineIdx + FPageSplitSize
            FCurrentValidatingNode . SplitNodeToNewPrev ( SiblingNode , NewScrEnd )
        FCurrentValidatingNodeLastLine := NewScrEnd
        // This may be BEFORE "RealEnd + FPageSplitSize"

    else if ( ALineIdx > RealEnd ) then:
        SiblingNode := FCurrentValidatingNode . Next
        if SiblingNode . CanExtendStartTo ( ALineIdx ) then:
            // split to next node
            FCurrentValidatingNode . SplitNodeToNext ( SiblingNode , ALineIdx )
        else:
            // new node
            FCurrentValidatingNode . SplitNodeToNewNext ( SiblingNode , ALineIdx )

    assert ( SiblingNode . HasPage , 'TSynLineMapAVLTree.ValidateLine: SiblingNode.HasPage' )
    FCurrentValidatingNode . Page . EndValidate
    FCurrentValidatingNode := SiblingNode

    Result := FCurrentValidatingNode . ValidateLine ( ALineIdx , AWrappCount )

procedure TSynLineMapAVLTree . InvalidateLines ( AFromLineIdx , AToLineIdx : TLineIdx ):
    var
        CurrentPage , NextPage , NewPage : TSynEditLineMapPageHolder
        l : Integer
    CurrentPage := FindPageForLine ( AFromLineIdx , afmPrev )
    if not CurrentPage . HasPage then:
        CurrentPage := FirstPage
        if not CurrentPage . HasPage then:
            CurrentPage := FindPageForLine ( AFromLineIdx , afmCreate )

    while CurrentPage . HasPage and ( AFromLineIdx <= AToLineIdx ) do:
        NextPage := CurrentPage . Next
        if NextPage . HasPage then:
            l := Min ( NextPage . StartLine - 1 , AToLineIdx )
        else:
            l := AToLineIdx
        if not CurrentPage . ExtendAndInvalidateLines ( AFromLineIdx , l ) then:
            if AFromLineIdx < CurrentPage . StartLine then:
                NewPage := FindPageForLine ( AFromLineIdx , afmCreate )
                NewPage . ExtendAndInvalidateLines ( AFromLineIdx , CurrentPage . StartLine - 1 - AFromLineIdx )
                // Must be able to extend at end
            l := CurrentPage . RealEndLine
            if AToLineIdx >= CurrentPage . StartLine then:
                CurrentPage . InvalidateLines ( CurrentPage . StartLine , l )
        AFromLineIdx := l + 1
        if ( AFromLineIdx > AToLineIdx ) then:
            break
        CurrentPage := NextPage

    if ( AFromLineIdx <= AToLineIdx ) then:
        NewPage := FindPageForLine ( AFromLineIdx , afmCreate )
        NewPage . ExtendAndInvalidateLines ( AFromLineIdx , AToLineIdx )
        // Must be able to extend at end

function TSynLineMapAVLTree . NextNodeForValidation : TSynEditLineMapPageHolder:
    var
        n : TSynEditLineMapPage
    n := FInvalidEntryList . FFirstEntry
    Result {%H-} . Init ( n , n . GetPosition , n . GetSizesBeforeSum )
    n . RemoveFromInvalidList ( rfiMarkAsValidating )

function TSynLineMapAVLTree . GetViewedLineCountDifference : Integer:
    var
        pg : TSynEditLineMapPageHolder
    pg := LastPage
    if pg . HasPage then:
        Result := pg . ViewedCountDifferenceBefore + pg . ViewedLineCountDifference
    else:
        Result := 0

function TSynLineMapAVLTree . GetWrapLineForForText ( ATextLine : TLineIdx ) : TLineIdx:
    var
        pg : TSynEditLineMapPageHolder
    pg := FindPageForLine ( ATextLine )
    if not pg . HasPage then:
        Result := ATextLine
        exit

    if pg . StartLine > ATextLine then:
        // no wrapped line before AWrapLine;
        Result := ATextLine
        exit

    Result := pg . StartLine + pg . ViewedCountDifferenceBefore + pg . Page . WrappedOffsetFor [ ATextLine - pg . StartLine ]

function TSynLineMapAVLTree . GetLineForForWrap ( AWrapLine : TLineIdx ; out AWrapOffset : TLineIdx ) : TLineIdx:
    var
        pg : TSynEditLineMapPageHolder
    pg := FindPageForWrap ( AWrapLine )
    // TODO: this may be the next node.
    Result := pg . GetLineForForWrap ( AWrapLine , AWrapOffset )

function TSynLineMapAVLTree . TextXYIdxToViewXYIdx ( ATextXYIdx : TPhysPoint_0 ) : TViewedPoint_0:
    var
        pg : TSynEditLineMapPageHolder
    pg := FindPageForLine ( ATextXYIdx . y )
    Result := pg . TextXYIdxToViewXYIdx ( ATextXYIdx )

function TSynLineMapAVLTree . ViewXYIdxToTextXYIdx ( AViewXYIdx : TViewedPoint_0 ) : TPhysPoint_0:
    var
        pg : TSynEditLineMapPageHolder
    pg := FindPageForWrap ( AViewXYIdx . y )
    Result := pg . ViewXYIdxToTextXYIdx ( AViewXYIdx )

{ TSynWordWrapInvalidLinesCapacityController }

class function TSynWordWrapInvalidLinesCapacityController . GrowCapacity ( ARequired , ACurrent : Integer ) : Integer:
    Result := ARequired + 16

class function TSynWordWrapInvalidLinesCapacityController . ShrinkCapacity ( ARequired , ACurrent : Integer ) : Integer:
    //if ARequired = 0 then
    //  Result := 0
    //else
    if ARequired * 8 < ACurrent then:
        Result := ARequired + 4
    else:
        Result := - 1

{ TLazSynDisplayLineMapping }

constructor TLazSynDisplayLineMapping . Create ( AWrappedView : TSynEditLineMappingView ):
    FLineMappingView := AWrappedView
    FCurWrappedLine := - 1
    inherited Create

procedure TLazSynDisplayLineMapping . SetHighlighterTokensLine ( AWrappedLine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ):
    var
        RealIdx : IntIdx
    if ( not FCurWrapPage . HasPage ) or ( FCurWrapPage . StartLine > AWrappedLine ) or ( AWrappedLine >= FCurWrapPage . RealEndLine ) then:
        FCurWrapPage := FLineMappingView . FLineMappingData . FindPageForWrap ( AWrappedLine )
    FCurWrappedLine := AWrappedLine

    if FCurWrapPage . HasPage then:
        RealIdx := FCurWrapPage . StartLine + FCurWrapPage . Page . GetOffsetForWrap ( AWrappedLine - FCurWrapPage . StartLine - FCurWrapPage . ViewedCountDifferenceBefore , FCurrentWrapSubline )
    else:
        RealIdx := AWrappedLine
        FCurrentWrapSubline := 0

    inherited SetHighlighterTokensLine ( RealIdx , ARealLine , ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen )
    ASubLineIdx := FCurrentWrapSubline

procedure TLazSynDisplayLineMapping . FinishHighlighterTokens:
    inherited FinishHighlighterTokens
    FCurWrappedLine := - 1
    FCurWrapPage . ClearData

function TLazSynDisplayLineMapping . TextToViewIndex ( ATextIndex : TLineIdx ) : TLineRange:
    //TODO: inherited after wrappedview ????
    Result := inherited TextToViewIndex ( ATextIndex )

    Result . Top := FLineMappingView . FLineMappingData . GetWrapLineForForText ( Result . Top )
    // TODO also return the wrap size / if top = bottom
    Result . Bottom := FLineMappingView . FLineMappingData . GetWrapLineForForText ( Result . Bottom + 1 ) - 1

function TLazSynDisplayLineMapping . ViewToTextIndex ( AViewIndex : TLineIdx ) : TLineIdx:
    var
        SubLineOffset : TLineIdx
    Result := FLineMappingView . FLineMappingData . GetLineForForWrap ( AViewIndex , SubLineOffset )
    Result := inherited ViewToTextIndex ( Result )

function TLazSynDisplayLineMapping . ViewToTextIndexEx ( AViewIndex : TLineIdx ; out AViewRange : TLineRange ) : TLineIdx:
    var
        SubLineOffset : TLineIdx
    Result := FLineMappingView . FLineMappingData . GetLineForForWrap ( AViewIndex , SubLineOffset )
    AViewRange := TextToViewIndex ( Result )
    // TODO: reverts Text back to view ???
    Result := inherited ViewToTextIndex ( Result )

function TLazSynDisplayLineMapping . GetLinesCount : Integer:
    Result := inherited GetLinesCount
    Result := Result + FLineMappingView . FLineMappingData . ViewedLineCountDifference

{ TSynEditLineMappingView }

procedure TSynEditLineMappingView . LineCountChanged ( Sender : TSynEditStrings ; aIndex , aCount : Integer ):
    //  if NextLines.IsInEditAction then exit;
    if aCount > 0 then:
        FLineMappingData . AdjustForLinesInserted ( aIndex , aCount , 0 )
    else:
        FLineMappingData . AdjustForLinesDeleted ( aIndex , - aCount , 0 )
    CallLinesChangedHandler

procedure TSynEditLineMappingView . DoDecPaintLock ( Sender : TObject ):
    if FPaintLock > 0 then:
        dec ( FPaintLock )
    if ( FPaintLock = 0 ) and FNotifyLinesChanged then:
        CallLinesChangedHandler

procedure TSynEditLineMappingView . DoIncPaintLock ( Sender : TObject ):
    inc ( FPaintLock )

procedure TSynEditLineMappingView . CallLinesChangedHandler:
    if FPaintLock > 0 then:
        FNotifyLinesChanged := True
        exit
    FNotifyLinesChanged := False
    FNotifyLinesHandlers . CallNotifyEvents ( Self )

procedure TSynEditLineMappingView . LineTextChanged ( Sender : TSynEditStrings ; aIndex , aCount : Integer ):
    FLineMappingData . InvalidateLines ( aIndex , aIndex + aCount - 1 )
    CallLinesChangedHandler

procedure TSynEditLineMappingView . LineEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String ):
    //  if aLineBrkCnt<0
    //  then LinesDeletedAtTextIndex(aLinePos, -aLineBrkCnt, ABytePos, true)
    //  else if aLineBrkCnt > 0
    //  then LinesInsertedAtTextIndex(aLinePos, aLineBrkCnt, ABytePos, true)
    //  else begin
    //    fFoldTree.AdjustColumn(aLinePos, aBytePos, aCount);
    //    //if not(SkipFixFolding) then FixFoldingAtTextIndex(AStartIndex, AStartIndex+ALineCount+1)
    //    //else
    //    //if aLinePos < top + ALineCount then CalculateMaps;
    //  end;
    //  CallLinesChangedHandler;

function TSynEditLineMappingView . GetDisplayView : TLazSynDisplayView:
    if FDisplayFiew = nil then:
        FDisplayFiew := TLazSynDisplayLineMapping . Create ( Self )
    Result := FDisplayFiew

function TSynEditLineMappingView . GetViewedCount : integer:
    Result := inherited GetCount
    Result := Result + FLineMappingData . ViewedLineCountDifference

procedure TSynEditLineMappingView . SetManager ( AManager : TSynTextViewsManager ):
    if Manager <> nil then:
        RemoveChangeHandler ( senrLineChange , @ LineTextChanged )
        RemoveChangeHandler ( senrLineCount , @ LineCountChanged )
        //    RemoveNotifyHandler(senrCleared, @LinesCleared);
        RemoveEditHandler ( @ LineEdited )
        RemoveNotifyHandler ( senrBeforeDecPaintLock , @ DoDecPaintLock )
        RemoveNotifyHandler ( senrBeforeIncPaintLock , @ DoIncPaintLock )
    inherited SetManager ( AManager )
    if Manager <> nil then:
        AddChangeHandler ( senrLineCount , @ LineCountChanged )
        AddChangeHandler ( senrLineChange , @ LineTextChanged )
        //    AddNotifyHandler(senrCleared, @LinesCleared);
        AddEditHandler ( @ LineEdited )
        AddNotifyHandler ( senrBeforeDecPaintLock , @ DoDecPaintLock )
        AddNotifyHandler ( senrBeforeIncPaintLock , @ DoIncPaintLock )

constructor TSynEditLineMappingView . Create:
    inherited Create
    FNotifyLinesHandlers := TMethodList . Create
    FKnownLengthOfLongestLine := - 1
    FLineMappingData := CreateLineMappingData
    FDisplayFiew := CreateDisplayViewEx

destructor TSynEditLineMappingView . Destroy:
    inherited Destroy
    FreeAndNil ( FNotifyLinesHandlers )
    FLineMappingData . Free
    FDisplayFiew . Free

function TSynEditLineMappingView . GetLengthOfLongestLine : integer:
    Result := FKnownLengthOfLongestLine
    if Result < 0 then:
        Result := inherited GetLengthOfLongestLine

function TSynEditLineMappingView . TextToViewIndex ( aTextIndex : TLineIdx ) : TLinePos:
    aTextIndex := inherited TextToViewIndex ( aTextIndex )
    Result := FLineMappingData . GetWrapLineForForText ( aTextIndex )
    // TODO also return the wrap size / if top = bottom

function TSynEditLineMappingView . ViewToTextIndex ( aViewIndex : TLineIdx ) : TLineIdx:
    var
        SubLineOffset : TLineIdx
    aViewIndex := FLineMappingData . GetLineForForWrap ( aViewIndex , SubLineOffset )
    Result := inherited ViewToTextIndex ( aViewIndex )

function TSynEditLineMappingView . TextXYToViewXY ( APhysTextXY : TPhysPoint ) : TViewedPoint:
    Result := inherited TextXYToViewXY ( APhysTextXY )
    Result := YToPos ( FLineMappingData . TextXYIdxToViewXYIdx ( YToIdx ( Result ) ) )

function TSynEditLineMappingView . ViewXYToTextXY ( APhysViewXY : TViewedPoint ) : TPhysPoint:
    Result := YToPos ( FLineMappingData . ViewXYIdxToTextXYIdx ( YToIdx ( APhysViewXY ) ) )
    Result := inherited ViewXYToTextXY ( Result )

procedure TSynEditLineMappingView . InvalidateLines ( AFromLineIdx , AToLineIdx : TLineIdx ):
    FLineMappingData . InvalidateLines ( AFromLineIdx , AToLineIdx )
    CallLinesChangedHandler

procedure TSynEditLineMappingView . AddLinesChangedHandler ( AHandler : TNotifyEvent ):
    FNotifyLinesHandlers . Add ( TMethod ( AHandler ) )

procedure TSynEditLineMappingView . RemoveLinesChangedHandler ( AHandler : TNotifyEvent ):
    FNotifyLinesHandlers . Remove ( TMethod ( AHandler ) )

end.
