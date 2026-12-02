{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

-------------------------------------------------------------------------------}
unit SynEditMarkupHighAll

{$mode objfpc}
{$H+}
{$ModeSwitch advancedrecords}
{$ModeSwitch typehelpers}

interface

// LCL
// LazUtils
// LazEdit
// SynEdit
uses Classes , SysUtils , LCLProc , Controls , ExtCtrls , Graphics , LazClasses , LazUTF8 , LazMethodList , LazLoggerBase , LazEditMiscProcs , LazSynEditText , LazEditTextAttributes , LazEditASyncRunner , LazEditHighlighter , SynEditMarkup , SynEditTypes , SynEditSearch , SynEditMiscClasses , SynEditPointClasses , SynEditMiscProcs , SynEditTextBase , SynGutterLineOverview

type

    TSynEditMarkupHighlightMatches = class

    { TSynMarkupHighAllMatch }
    TSynMarkupHighAllMatch = Record:
        StartPoint , EndPoint : TPoint
    PSynMarkupHighAllMatch = ^ TSynMarkupHighAllMatch

    { TSynEditGapStorageMem }

    TSynEditGapStorageMem = class ( TSynEditStorageMem ):
        strict private
        FGapStartIndex , FGapEndIndex : integer
        // FGapEndIndex is first AFTER gap
        FIgnoreGapLock : integer
        function GetCount : Integer; reintroduce;
        function GetItemPointer ( Index : Integer ) : Pointer; reintroduce; inline;
        function GetItemPointerRaw ( Index : Integer ) : Pointer
        protected
        procedure SetCount ( const AValue : Integer ); override;
        procedure Move ( AFrom , ATo , ALen : Integer ); override;
        // handle gap as data
        procedure MoveRaw ( AFrom , ATo , ALen : Integer ); inline;
        procedure InitMem ( var AFirstItem ; AByteCount : Integer ); override;
        function CountRaw : integer; inline;
        property ItemPointer [ Index : Integer ] : Pointer read GetItemPointer
        property ItemPointerRaw [ Index : Integer ] : Pointer read GetItemPointerRaw
        property GapStartIndex : integer read FGapStartIndex write FGapStartIndex
        property GapEndIndex : integer read FGapEndIndex write FGapEndIndex
        public
        constructor Create
        // TODO: insert/delete: move into/from gap
        destructor Destroy; override;
        procedure InsertRows ( AIndex , ACount : Integer ); override;
        //property Capacity: Integer read FCapacity write SetCapacity;
        procedure DeleteRows ( AIndex , ACount : Integer ); override;
        property Count : Integer read GetCount write SetCount

    { TSynMarkupHighAllMatchList }

    TSynMarkupHighAllMatchList = class ( TSynEditGapStorageMem ):
        strict private
        FChangeStamp : int64
        FOwner : TSynEditMarkupHighlightMatches

        function GetEndPoint ( const AnIndex : Integer ) : TPoint
        function GetPoint ( const AnIndex : Integer ) : TPoint
        function GetPointCount : Integer
        function GetStartPoint ( const AnIndex : Integer ) : TPoint
        function GetMatch ( const AnIndex : Integer ) : TSynMarkupHighAllMatch
        procedure SetEndPoint ( const AnIndex : Integer ; const AValue : TPoint )
        procedure SetMatch ( const AnIndex : Integer ; const AValue : TSynMarkupHighAllMatch )
        procedure SetStartPoint ( const AnIndex : Integer ; const AValue : TPoint )
        protected
        function GetInintialForItemSize : Integer; override;
        procedure SetCount ( const AValue : Integer ); override;
        // create gap
        function StartValidation ( AnFirstInvalidMatchLine , AnLastInvalidMatchLine , AnMatchLinesDiffCount : Integer ; out AFirstInvalidPoint , ALastInvalidPoint : TPoint ) : integer
        procedure EndValidation
        // limit gap size
        property Owner : TSynEditMarkupHighlightMatches read FOwner
        public
        constructor Create ( AnOwner : TSynEditMarkupHighlightMatches = nil )
        Function MaybeReduceCapacity : Boolean

        (* IndexOfFirstMatchForLine
       AnIndex for the first Item (match) that ENDS AT/AFTER the ALine
       That is either it - includes ALine
                         - is after ALine (aka: is in the RANGE ALine..infinity)
       RESULT = 0..Count
       // Count => for not found (all items are before ALine)
     * IndexOfLastMatchForLine
       AnIndex for the last item that is STARTS BEFORE/At the ALine
       That is either it - includes ALine
                         - is before ALine (aka: is in the RANGE 0..ALine)
       RESULT = -1..Count-1
       // -1 => for not found (all items are after ALine)
    *)
        function IndexOfFirstMatchForLine ( ALine : Integer ) : Integer
        function IndexOfLastMatchForLine ( ALine : Integer ) : Integer
        (* IndexOf 0..count
       - if in GAP, or at End-Of-Match: Next match after the GAP for APoint
       - if in Match (excluding end): Index of that match
    *)
        function IndexOf ( APoint : TPoint ) : Integer
        procedure Clear
        procedure SendInvalidateAll
        procedure Delete ( AnIndex : Integer ; ACount : Integer = 1 ); reintroduce;
        procedure Insert ( AnIndex : Integer ; ACount : Integer = 1 ); reintroduce;
        procedure Insert ( AnIndex : Integer ; AStartPoint , AnEndPoint : TPoint )
        function Insert ( AStartPoint , AnEndPoint : TPoint ) : integer
        procedure SetMatchPoints ( const AnIndex : Integer ; AStartPoint , AnEndPoint : TPoint )
        property Match [ const AnIndex : Integer ] : TSynMarkupHighAllMatch read GetMatch write SetMatch
        default
        property StartPoint [ const AnIndex : Integer ] : TPoint read GetStartPoint write SetStartPoint
        property EndPoint [ const AnIndex : Integer ] : TPoint read GetEndPoint write SetEndPoint
        property PointCount : Integer read GetPointCount
        property Point [ const AnIndex : Integer ] : TPoint read GetPoint
        property ChangeStamp : int64 read FChangeStamp

    { TSynMarkupHighAllMultiMatchList - Allow matches with different markup / no overlap }

    TSynMarkupHighAllMultiMatchList = class ( TSynMarkupHighAllMatchList ):
        private
        FParentItemSize : Integer
        function GetMarkupId ( AnIndex : Integer ) : Integer
        procedure SetMarkupId ( AnIndex : Integer ; AValue : Integer )
        protected
        function GetInintialForItemSize : Integer; override;
        public
        property MarkupId [ AnIndex : Integer ] : Integer read GetMarkupId write SetMarkupId

    TSynEditMarkupHighlightAllBase = class

    { TSynGutterLOvProviderMarkupHighAll }

    TSynGutterLOvProviderMarkupHighAll = class ( specialize TFreeNotifyingGeneric < TSynGutterLineOverviewProvider > ):
        private
        FColor , FRGBColor : TColor
        FMarkup : TSynEditMarkupHighlightAllBase
        FPixLines : Array of TColor
        //FFirstTextLineChanged, FLastTextLineChanged: Integer;
        procedure SetColor ( AValue : TColor )
        protected
        procedure Paint ( Canvas : TCanvas ; AClip : TRect ; TopOffset : integer ); override;
        procedure FillPixLines ( out AFirstPixLineChanged , ALastPixLineChanged : integer )
        procedure ReCalc; override;
        public
        //constructor Create(AOwner: TComponent); override;
        destructor Destroy; override;
        property Markup : TSynEditMarkupHighlightAllBase read FMarkup write FMarkup
        published
        property Color : TColor read FColor write SetColor

    { TSynMarkupHighAllValidRange }
    TSynMarkupHighAllValidRange = Record:
        StartPoint , EndPoint : TPoint

    TSynMarkupHighAllValidRanges = array of TSynMarkupHighAllValidRange

    { TSynMarkupHighAllValidRangesHelper }

    TSynMarkupHighAllValidRangesHelper = type helper for TSynMarkupHighAllValidRanges:
        private
        function GetGap ( AnIndex : Integer ) : TSynMarkupHighAllValidRange
        public
        procedure Delete ( AnIndex , ACnt : integer )
        procedure Insert ( AnIndex , ACnt : integer )
        procedure RemoveBefore ( APoint : TPoint )
        procedure RemoveAfter ( APoint : TPoint )
        procedure RemoveBetween ( AStartPoint , AnEndPoint : TPoint )
        procedure AdjustForLinesChanged ( AStartLine , ALineDiff : integer )
        procedure MarkValid ( AStartPoint , AnEndPoint : TPoint )
        function FindGapFor ( APoint : TPoint ; AReturnNext : boolean = False ) : Integer
        function Count : integer
        (* Gap
       0: before first block
       1..count-1: between blocks
       count: after last block
    *)
        property Gap [ AnIndex : Integer ] : TSynMarkupHighAllValidRange read GetGap

    { TSynMarkupHighAllPointHelper }

    TSynMarkupHighAllPointHelper = type helper for TPoint:
        function HasData : boolean

    { TSynEditMarkupHighlightMatches }

    TSynEditMarkupHighlightMatches = class ( TSynEditMarkup ):
        private
        FMatches : TSynMarkupHighAllMatchList
        FCurrentRowNextPosIdx , FCurrentRow : Integer
        strict private
        FSendingInvalidationLock , FSkipSendingInvalidationLock : Integer
        FPendingInvalidationStartLine , FPendingInvalidationEndLine : integer
        protected
        procedure BeginSkipSendingInvalidation; inline;
        procedure EndSkipSendingInvalidation; inline;
        property SkipSendingInvalidationLock : Integer read FSkipSendingInvalidationLock
        procedure BeginSendingInvalidation; virtual;
        procedure EndSendingInvalidation; virtual;
        property SendingInvalidationLock : Integer read FSendingInvalidationLock
        procedure SendMatchLineInvalidation ( AStartIndex , AnEndIndex : Integer ); virtual;
        function HasDisplayAbleMatches : Boolean; virtual;
        function CreateMatchList : TSynMarkupHighAllMatchList; virtual;
        function MarkupIdForMatch ( Idx : Integer ) : Integer; virtual;
        function MarkupInfoForId ( Idx : Integer ) : TLazEditHighlighterAttributesModifier; virtual;
        property Matches : TSynMarkupHighAllMatchList read FMatches

        function GetMarkupAttrIdAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; out AStartPos , AnEndPos : Integer ) : Integer
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        procedure PrepareMarkupForRow ( aRow : Integer ); override;
        procedure EndMarkup; override;
        function GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier; override;
        procedure GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ); override;

    { TSynEditMarkupHighlightMultiMatches }

    TSynEditMarkupHighlightMultiMatches = class ( TSynEditMarkupHighlightMatches ):
        private
        FMarkupInfos : array of TLazEditHighlighterAttributesModifier
        function GetMarkupInfoCount : integer
        function GetMarkupInfos ( AnIndex : Integer ) : TLazEditHighlighterAttributesModifier
        function GetMatches : TSynMarkupHighAllMultiMatchList
        procedure SetMarkupInfoCount ( AValue : integer )
        protected
        function CreateMatchList : TSynMarkupHighAllMatchList; override;
        function MarkupIdForMatch ( Idx : Integer ) : Integer; override;
        function MarkupInfoForId ( Idx : Integer ) : TLazEditHighlighterAttributesModifier; override;
        property Matches : TSynMarkupHighAllMultiMatchList read GetMatches
        public
        destructor Destroy; override;
        property MarkupInfoCount : integer read GetMarkupInfoCount write SetMarkupInfoCount
        property MarkupInfos [ AnIndex : Integer ] : TLazEditHighlighterAttributesModifier read GetMarkupInfos

    (* All "Direct" modes
       - Scan visilble screen area immediately (non-async)
       - If "HideSingle" needs a 2nd match:
         Search immediately (non async) withing "ScanOffScreenLimit" lines before & after the visible screen area
     * "ForceAll" modes
       - Always scan all lines (e.g. for display in overview)
       - Ignores "ScanOffScreenLimit" (i.e does/may not search those first)
     * Any mode
       - Already found nodes may be kept, even outside the given limits (until they become invalide, or exceed "keep limits"
    *)
    //
    // Scan always ALL lines ("ScanOffScreenLimit" has no effect)
    // If "HideSingle" needs a 2nd match:
    // Search "ScanOffScreenLimit" Immediately (non async)
    // Continue ASYNC outside "ScanOffScreenLimit" until ONE is found.
    // If "HideSingle" needs a 2nd match:
    // Search "ScanOffScreenLimit" Immediately (non async)
    // ALWAYS search ALL remaining lines (async)
    // Scan visible area (non async)
    // If "HideSingle" needs a 2nd match:
    // ASync search "ScanOffScreenLimit" until one is found.
    // Scan visible area (non async)
    // Then scan all lines ASync ("ScanOffScreenLimit" has no effect)
    TSynEditMarkupHighlightAllScanMode = ( smsmDirect , smsmDirectForceAll , smsmDirectExtendASync , smsmDirectForceAllASync , smsmASync , smsmASyncForceAll )

    { TSynEditMarkupHighlightAllBase }

    TSynEditMarkupHighlightAllBase = class ( TSynEditMarkupHighlightMatches ):
        public
        const DEFAULT_SCAN_OFFSCREEN_LIMIT = 200
        strict private
        FHasAsyncScheduled : Boolean
        FAsyncEndTickTime : QWord
        FFirstInvalidMatchLine , FLastInvalidMatchLine , FMatchLinesDiffCount : Integer
        procedure DoOverViewGutterFreed ( Sender : TObject )
        private
        FNeedValidate , FNeedValidatePaint : Boolean
        FMarkupEnabled : Boolean
        FOverViewGutterPart : TSynGutterLOvProviderMarkupHighAll
        FScanMode : TSynEditMarkupHighlightAllScanMode
        FScanOffScreenLimit : integer

        FValidRanges : TSynMarkupHighAllValidRanges

        FHideSingleMatch : Boolean
        FInvalidationStartedWithHiddenMatch , FInvalidationStartedWithManyatches : boolean
        FFlags : set of ( smfNeedAsync , smfAsyncSkipPaint )

        function GetMatchCount : Integer
        procedure SetHideSingleMatch ( AValue : Boolean )
        procedure DoFoldChanged ( Sender : TSynEditStrings ; AnIndex , aCount : Integer )
        procedure SetScanOffScreenLimit ( AValue : integer )

        procedure ScheduleAsync ( AnSearchInVisibleLines : boolean )
        // TODO: Add option to search visible lines in async too
        procedure RemoveAsync
        Procedure InvalidateMatches ( AFirstLine , ALastLine , ALineDiffCount : Integer )
        procedure AssertGapsValid
        procedure DoAsyncScan ( AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ; AMaxTime : integer ; var AData : Pointer ; var ADone : boolean ; var APriorities : TTLazEditTaskPriorities )
        function ValidateFillGaps : boolean

        protected
        Procedure ValidateMatches ( SkipPaint : Boolean = False )
        procedure BeginSendingInvalidation; override;
        procedure EndSendingInvalidation; override;
        procedure SendMatchLineInvalidation ( AStartIndex , AnEndIndex : Integer ); override;
        (* LimitedValidationStartLine / LimitedValidationEndLine
       - Do not validate lines outside the limit. Not even on-screen lines
       - Removal of invalid existing matches will not be affected
       - If the limit changes ValidateMatches must be called.
    *)
        procedure SetLines ( const AValue : TSynEditStringsLinked ); override;
        function LimitedValidationStartLine : IntPos; virtual;
        function LimitedValidationEndLine : IntPos; virtual;
        function HasSearchData : Boolean; virtual; abstract;
        function HasDisplayAbleMatches : Boolean; override;
        function SearchStringMaxLines : Integer; virtual; abstract;
        function GetASyncPriority ( AnSearchInVisibleLines : boolean ) : TTLazEditTaskPriorities; virtual;
        procedure FindInitialize; virtual; abstract;
        // AnEndPoint may be set further down, for multi-line matches
        // returns searched until point
        function FindMatches ( AStartPoint , AnEndPoint : TPoint ; var AnIndex : Integer ; AStopAfterLine : Integer = - 1 ; ABackward : Boolean = False ) : TPoint; virtual; abstract;
        procedure DoTopLineChanged ( OldTopLine : Integer ); override;
        procedure DoLinesInWindoChanged ( OldLinesInWindow : Integer ); override;
        procedure DoMarkupChanged ( AMarkup : TLazEditTextAttribute ); override;
        procedure DoEnabledChanged ( Sender : TObject ); override;
        // 1 based
        procedure DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ); override;
        procedure DoVisibleChanged ( AVisible : Boolean ); override;
        function HasVisibleMatch : Boolean; deprecated 'use HasDisplayAbleMatches / to be removed in 5.99';
        property MatchCount : Integer read GetMatchCount
        property MarkupEnabled : Boolean read FMarkupEnabled
        property AsyncEndTickTime : QWord read FAsyncEndTickTime
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        // AFirst/ ALast are 1 based
        procedure DecPaintLock; override;
        Procedure Invalidate ( SkipPaint : Boolean = False )
        Procedure SendLineInvalidation ( AFirstIndex : Integer = - 1 ; ALastIndex : Integer = - 1 )
        //deprecated 'use invalidation via FMatches';
        procedure CreateOverviewGutterPart ( AnOverviewGutter : TSynGutterLineOverview ; APriority : integer )
        experimental

        property HideSingleMatch : Boolean read FHideSingleMatch write SetHideSingleMatch

        property ScanMode : TSynEditMarkupHighlightAllScanMode read FScanMode write FScanMode default smsmDirect
        (* ScanOffScreenLimit: Search for 2nd match, if HideSingleMatch is True
        1..MaxInt: Line-limit before and after visible area
        0: Don't search
       -1: Search entire text
       -2 and below: RESERVED
    *)
        property ScanOffScreenLimit : integer read FScanOffScreenLimit write SetScanOffScreenLimit default DEFAULT_SCAN_OFFSCREEN_LIMIT

        property OverViewGutterPart : TSynGutterLOvProviderMarkupHighAll read FOverViewGutterPart

    { TSynEditMarkupHighlightAll }

    TSynEditMarkupHighlightAll = class ( TSynEditMarkupHighlightAllBase ):
        private
        FSearch : TSynEditSearch
        FSearchOptions : TSynSearchOptions
        FSearchString : String
        FSearchStringMaxLines : Integer

        procedure SetSearchOptions ( AValue : TSynSearchOptions )
        procedure SetSearchString ( AValue : String )
        protected
        procedure SearchStringChanged; virtual;
        procedure DoOptionsChanged; virtual;
        function HasSearchData : Boolean; override;
        function SearchStringMaxLines : Integer; override;
        procedure FindInitialize; override;
        // AnEndPoint may be set further down, for multi-line matches
        // returns searhed until point
        function FindMatches ( AStartPoint , AnEndPoint : TPoint ; var AnIndex : Integer ; AStopAfterLine : Integer = - 1 ; ABackward : Boolean = False ) : TPoint; override;
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        property SearchString : String read FSearchString write SetSearchString
        property SearchOptions : TSynSearchOptions read FSearchOptions write SetSearchOptions

    { TSynSearchDictionary }

    PSynSearchDictionaryNode = ^ TSynSearchDictionaryNode
    TSynSearchDictionaryNode = record:
        NextCharMin , NextCharMax : Byte
        // if char > 128 then char := 128+256 - char // move utf8 continuation block
        ItemIdx : Integer
        // Node is in dictionary
        NotFoundEntry , DictLink : PSynSearchDictionaryNode
        NextEntry : Array [ 0 .. 191 ] of PSynSearchDictionaryNode
        // Max size 192, for utf8 start bytes

    TSynSearchDictFoundEvent = procedure ( MatchEnd : PChar ; MatchIdx : Integer ; var IsMatch : Boolean ; var StopSeach : Boolean ) of object

    TSynSearchTermOptsBounds = ( soNoBounds , soBothBounds , soBoundsAtStart , soBoundsAtEnd )

    { TSynSearchDictionary }

    TSynSearchDictionary = class ( TObject ):
        private
        FBuildLowerCaseDict : Boolean
        FList : TStringList
        FSortedList : TStringList
        FRootNode : PSynSearchDictionaryNode

        procedure ClearDictionary
        procedure DeleteNode ( aNode : PSynSearchDictionaryNode )
        procedure BuildDictionary
        function GetTerms ( AnIndex : Integer ) : String
        procedure SetTerms ( AnIndex : Integer ; AValue : String )
        public
        constructor Create
        destructor Destroy; override;
        {$IFDEF SynDictDebug}
        procedure DebugPrint ( OnlySummary : Boolean = false )
        {$ENDIF}
        procedure Clear

        function Add ( ATerm : String ; ATag : Integer ) : Integer
        function IndexOf ( ATerm : String ) : Integer
        procedure Remove ( ATerm : String )
        procedure Delete ( AnIndex : Integer )
        function Count : Integer
        property Terms [ AnIndex : Integer ] : String read GetTerms write SetTerms

        function Search ( AText : PChar ; ATextLen : Integer ; AFoundEvent : TSynSearchDictFoundEvent ) : PChar
        function GetMatchAtChar ( AText : PChar ; ATextLen : Integer ; AFoundEvent : TSynSearchDictFoundEvent = nil ) : Integer

        property BuildLowerCaseDict : Boolean read FBuildLowerCaseDict write FBuildLowerCaseDict

    TSynEditMarkupHighlightAllMulti = class

    { TSynSearchTerm }

    TSynSearchTerm = class ( TCollectionItem ):
        private
        FEnabled : Boolean
        FMatchCase : Boolean
        FMatchWordBounds : TSynSearchTermOptsBounds
        FSearchTerm : String
        procedure SetEnabled ( AValue : Boolean )
        procedure SetMatchCase ( AValue : Boolean )
        procedure SetMatchWordBounds ( AValue : TSynSearchTermOptsBounds )
        procedure SetSearchTerm ( AValue : String )
        public
        constructor Create ( ACollection : TCollection ); override;
        procedure Assign ( Source : TPersistent ); override;
        function Equals ( Other : TSynSearchTerm ) : boolean; reintroduce;
        published
        property SearchTerm : String read FSearchTerm write SetSearchTerm
        property MatchWordBounds : TSynSearchTermOptsBounds read FMatchWordBounds write SetMatchWordBounds
        property MatchCase : Boolean read FMatchCase write SetMatchCase
        property Enabled : Boolean read FEnabled write SetEnabled
        // Todo: Exclude from dict, but need to keep room for ID/Index

    TSynSearchTermClass = class of TSynSearchTerm

    { TSynSearchTermList }

    TSynSearchTermList = class ( TCollection ):
        private
        FOnChanged : TNotifyEvent
        function GetItem ( AnIndex : Integer ) : TSynSearchTerm
        procedure SetItem ( AnIndex : Integer ; AValue : TSynSearchTerm )
        protected
        procedure Update ( Item : TCollectionItem ); override;
        procedure Notify ( Item : TCollectionItem ; Action : TCollectionNotification ); override;
        function DefaultItemClass : TSynSearchTermClass; virtual;
        public
        constructor Create; overload;
        function Add : TSynSearchTerm; reintroduce;
        function IndexOfSearchTerm ( ATerm : String ; ASearchStartIdx : Integer = 0 ) : Integer
        function IndexOfSearchTerm ( ATerm : TSynSearchTerm ; ASearchStartIdx : Integer = 0 ) : Integer
        function IndexOfSearchTerm ( ATerm : String ; ACaseSensitive : Boolean ; ASearchStartIdx : Integer = 0 ) : Integer
        property Items [ AnIndex : Integer ] : TSynSearchTerm read GetItem write SetItem
        default
        property OnChanged : TNotifyEvent read FOnChanged write FOnChanged

    TSynSearchTermListClass = class of TSynSearchTermList

    { TSynSearchTermDict }

    TSynSearchTermDict = class ( TRefCountedObject ):
        private
        FTerms : TSynSearchTermList
        FDict : TSynSearchDictionary
        FNextTermWithSameWord : Array of Integer
        FChangedNotifyList : TMethodList
        FChangeNotifyLock : Integer
        FNeedNotify : Boolean

        procedure DoTermsChanged ( Sender : TObject )
        function GetItem ( AnIndex : Integer ) : TSynSearchTerm
        procedure SetItem ( AnIndex : Integer ; AValue : TSynSearchTerm )
        protected
        procedure MaybeInitDict
        property Dict : TSynSearchDictionary read FDict
        property Terms : TSynSearchTermList read FTerms
        public
        constructor Create ( ATermListClass : TSynSearchTermListClass )
        destructor Destroy; override;
        procedure IncChangeNotifyLock
        procedure DecChangeNotifyLock
        procedure RegisterChangedHandler ( AEvent : TNotifyEvent )
        procedure UnRegisterChangedHandler ( AEvent : TNotifyEvent )
        Procedure Assign ( Src : TSynSearchTermDict ); virtual;
        Procedure Assign ( Src : TSynSearchTermList ); virtual;
        procedure Clear
        procedure ClearDictionary
        function Count : Integer
        function Add : TSynSearchTerm
        procedure Delete ( AnIndex : Integer )
        function IndexOfSearchTerm ( ATerm : String ) : Integer
        function IndexOfSearchTerm ( ATerm : TSynSearchTerm ) : Integer

        procedure Search ( AText : PChar ; ATextLen : Integer ; AFoundEvent : TSynSearchDictFoundEvent )
        function GetIndexForNextWordOccurrence ( AnIndex : Integer ) : Integer

        property Items [ AnIndex : Integer ] : TSynSearchTerm read GetItem write SetItem
        default

    { TSynEditMarkupHighlightAllMulti }

    TSynEditMarkupHighlightAllMulti = class ( TSynEditMarkupHighlightAllBase ):
        private
        FTermDict : TSynSearchTermDict
        //FNextTermWIthSameWord: Array of Integer;

        FFindInsertIndex , FFindStartedAtIndex : Integer
        FFindLineY : Integer
        FFindLineText , FFindLineTextEnd , FFindLineTextLower , FFindLineTextLowerEnd : PChar
        FBackward , FBackwardReplace : Boolean
        FWordBreakChars : TSynIdentChars

        procedure DoMatchFound ( MatchEnd : PChar ; MatchIdx : Integer ; var IsMatch : Boolean ; var StopSeach : Boolean )
        procedure SetTerms ( AValue : TSynSearchTermDict )
        procedure SetWordBreakChars ( AValue : TSynIdentChars )
        protected
        procedure DoTermsChanged ( Sender : TObject )
        function HasSearchData : Boolean; override;
        function SearchStringMaxLines : Integer; override;
        procedure FindInitialize; override;
        // AnEndPoint may be set further down, for multi-line matches
        // returns searched until point
        function FindMatches ( AStartPoint , AnEndPoint : TPoint ; var AnIndex : Integer ; AStopAfterLine : Integer = - 1 ; ABackward : Boolean = False ) : TPoint; override;
        function CreateTermsList : TSynSearchTermDict; virtual;
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        procedure Clear
        procedure ResetWordBreaks

        function AddSearchTerm ( ATerm : String ) : Integer
        function IndexOfSearchTerm ( ATerm : String ) : Integer
        procedure RemoveSearchTerm ( ATerm : String )
        procedure DeleteSearchTerm ( AnIndex : Integer )

        property WordBreakChars : TSynIdentChars read FWordBreakChars write SetWordBreakChars
        property Terms : TSynSearchTermDict read FTermDict write SetTerms

    { TSynEditMarkupHighlightAllCaret }

    TSynEditMarkupHighlightAllCaret = class ( TSynEditMarkupHighlightAll ):
        private
        FTimer : TTimer
        FTrim : Boolean
        FWaitTime : Integer
        FFullWord : Boolean
        FFullWordMaxLen : Integer
        FIgnoreKeywords : Boolean
        FSelection : TSynEditSelection
        FHighlighter : TLazEditCustomHighlighter
        FLowBound , FUpBound , FOldLowBound , FOldUpBound : TPoint
        FToggledWord : String
        FToggledOption : TSynSearchOptions
        FStateChanged , FValidateNeeded : Boolean
        FWaitForHandle : Boolean
        procedure SetFullWord ( const AValue : Boolean )
        procedure SetFullWordMaxLen ( const AValue : Integer )
        procedure SetHighlighter ( const AValue : TLazEditCustomHighlighter )
        procedure SetIgnoreKeywords ( const AValue : Boolean )
        procedure SetSelection ( const AValue : TSynEditSelection )
        procedure SetTrim ( const AValue : Boolean )
        procedure SetWaitTime ( const AValue : Integer )
        protected
        procedure SearchStringChanged; override;
        procedure SelectionChanged ( Sender : TObject )
        procedure DoCaretChanged ( Sender : TObject ); override;
        procedure DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ); override;
        procedure DoMarkupChanged ( AMarkup : TLazEditTextAttribute ); override;
        procedure DoOptionsChanged; override;
        procedure RestartTimer
        procedure ScrollTimerHandler ( Sender : TObject )
        function GetCurrentText : String
        function GetCurrentOption : TSynSearchOptions
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        procedure DecPaintLock; override;
        procedure CheckState
        procedure ToggleCurrentWord
        property WaitTime : Integer read FWaitTime write SetWaitTime
        property Trim : Boolean read FTrim write SetTrim
        property FullWord : Boolean read FFullWord write SetFullWord
        property FullWordMaxLen : Integer read FFullWordMaxLen write SetFullWordMaxLen
        property IgnoreKeywords : Boolean read FIgnoreKeywords write SetIgnoreKeywords
        property Highlighter : TLazEditCustomHighlighter read FHighlighter write SetHighlighter
        property Selection : TSynEditSelection write SetSelection

implementation

const
    DEFAULT_MULTILINE_SEARCH_OFFS = 100
    // Search n lises before/after visible area. (Applies only, if "SearchStringMaxLines" return negative)
    AVOID_GAP_MAX_OFFS = 50
    // Don't create/levae a gap smaller than this before/after visible area.
    MATCHES_CLEAN_CNT_THRESHOLD = 2500
    // Remove matches out of range, only if more Matches are present
    MATCHES_CLEAN_LINE_THRESHOLD = 300
    // Remove matches out of range, only if they are at least n lines from visible area.
    MATCHES_CLEAN_LINE_KEEP = 200
    // LinesKept, if cleaning. MUST be LESS than MATCHES_CLEAN_LINE_THRESHOLD

function dbgs ( const VR : TSynMarkupHighAllValidRange ) : String; overload:
    Result := dbgs ( VR . StartPoint ) + '..' + dbgs ( VR . EndPoint )

function dbgs ( const VR : TSynMarkupHighAllValidRanges ) : String; overload:
    var
        i : Integer
    Result := ''
    for i := 0 to VR . Count - 2 do:
        Result := Result + dbgs ( VR [ i ] ) + ', '
    i := VR . Count - 1
    if i >= 0 then:
        Result := Result + dbgs ( VR [ i ] )

{ TSynMarkupHighAllValidRangesHelper }

function TSynMarkupHighAllValidRangesHelper . GetGap ( AnIndex : Integer ) : TSynMarkupHighAllValidRange:
    Result . StartPoint := Point ( 1 , 1 )
    Result . EndPoint := Point ( 1 , MaxInt )
    if Count = 0 then:
        exit

    if ( AnIndex < Count ) then:
        Result . EndPoint := Self [ AnIndex ] . StartPoint
    if ( AnIndex > 0 ) then:
        Result . StartPoint := Self [ AnIndex - 1 ] . EndPoint

    if ( Result . StartPoint >= Result . EndPoint ) then:
        Result . StartPoint := Point ( - 1 , - 1 )
        Result . EndPoint := Point ( - 1 , - 1 )

procedure TSynMarkupHighAllValidRangesHelper . Delete ( AnIndex , ACnt : integer ):
    var
        i : Integer
        c : SizeInt
    i := AnIndex + ACnt
    c := Length ( Self ) - i
    if c > 0 then:
        move ( Self [ i ] , Self [ AnIndex ] , SizeOf ( Self [ 0 ] ) * c )
    SetLength ( Self , Length ( Self ) - ACnt )

procedure TSynMarkupHighAllValidRangesHelper . Insert ( AnIndex , ACnt : integer ):
    var
        i : Integer
        c : SizeInt
    i := AnIndex + ACnt
    SetLength ( Self , Length ( Self ) + ACnt )
    c := Length ( Self ) - i
    if c > 0 then:
        move ( Self [ AnIndex ] , Self [ i ] , SizeOf ( Self [ 0 ] ) * c )

procedure TSynMarkupHighAllValidRangesHelper . RemoveBefore ( APoint : TPoint ):
    var
        i : Integer
    i := 0
    while ( i < Count ) and ( Self [ i ] . EndPoint <= APoint ) do:
        inc ( i )
    if i > 0 then:
        Delete ( 0 , i )
    if ( Count > 0 ) and ( Self [ 0 ] . StartPoint < APoint ) then:
        Self [ 0 ] . StartPoint := APoint

procedure TSynMarkupHighAllValidRangesHelper . RemoveAfter ( APoint : TPoint ):
    var
        i : Integer
    i := Count - 1
    while ( i >= 0 ) and ( Self [ i ] . StartPoint >= APoint ) do:
        dec ( i )
    inc ( i )
    if i < Count then:
        Delete ( i , Count - i )
    dec ( i )
    if ( i >= 0 ) and ( Self [ i ] . EndPoint > APoint ) then:
        Self [ i ] . EndPoint := APoint

procedure TSynMarkupHighAllValidRangesHelper . RemoveBetween ( AStartPoint , AnEndPoint : TPoint ):
    var
        i , j : Integer
        p : TPoint
    i := 0
    while ( i < Count ) and ( Self [ i ] . EndPoint <= AStartPoint ) do:
        inc ( i )
    if i = Count then:
        exit

    if ( Self [ i ] . StartPoint < AStartPoint ) then:
        p := Self [ i ] . EndPoint
        Self [ i ] . EndPoint := AStartPoint
        inc ( i )

        if ( p > AnEndPoint ) then:
            Insert ( i , 1 )
            Self [ i ] . StartPoint := AnEndPoint
            Self [ i ] . EndPoint := p
            exit

    j := i
    while ( j < Count ) and ( Self [ j ] . EndPoint <= AnEndPoint ) do:
        inc ( j )

    if j > i then:
        Delete ( i , j - i )

    if ( i < Count ) and ( Self [ i ] . StartPoint < AnEndPoint ) then:
        Self [ i ] . StartPoint := AnEndPoint

procedure TSynMarkupHighAllValidRangesHelper . AdjustForLinesChanged ( AStartLine , ALineDiff : integer ):
    var
        i : Integer
    i := 0
    while ( i < Count ) and ( Self [ i ] . EndPoint . y < AStartLine ) do:
        inc ( i )
    if i = Count then:
        exit

    if ( Self [ i ] . StartPoint . y < AStartLine ) then:
        Self [ i ] . EndPoint . Y := Self [ i ] . EndPoint . Y + ALineDiff
        if Self [ i ] . EndPoint . Y < AStartLine then:
            Self [ i ] . EndPoint := Point ( 1 , AStartLine )

        if Self [ i ] . EndPoint . Y <= Self [ i ] . StartPoint . Y then:
            Delete ( i , 1 )
        else:
            inc ( i )

    while ( i < Count ) do:
        Self [ i ] . StartPoint . Y := Self [ i ] . StartPoint . Y + ALineDiff
        if Self [ i ] . StartPoint . Y < AStartLine then:
            Self [ i ] . StartPoint := Point ( 1 , AStartLine )
        Self [ i ] . EndPoint . Y := Self [ i ] . EndPoint . Y + ALineDiff

        if Self [ i ] . EndPoint . Y <= Self [ i ] . StartPoint . Y then:
            Delete ( i , 1 )
        else:
            inc ( i )

procedure TSynMarkupHighAllValidRangesHelper . MarkValid ( AStartPoint , AnEndPoint : TPoint ):
    var
        i , j : Integer
    i := 0
    while ( i < Count ) and ( Self [ i ] . EndPoint < AStartPoint ) do:
        inc ( i )

    if ( i = Count ) or ( Self [ i ] . StartPoint > AnEndPoint ) then:
        Insert ( i , 1 )
        Self [ i ] . StartPoint := AStartPoint
        Self [ i ] . EndPoint := AnEndPoint
        exit

    if ( Self [ i ] . StartPoint > AStartPoint ) then:
        Self [ i ] . StartPoint := AStartPoint
    if Self [ i ] . EndPoint >= AnEndPoint then:
        exit
    Self [ i ] . EndPoint := AnEndPoint
    inc ( i )

    j := i
    while ( j < Count ) and ( Self [ j ] . StartPoint <= AnEndPoint ) do:
        inc ( j )
    if j > i then:
        if ( Self [ j - 1 ] . EndPoint > AnEndPoint ) then:
            Self [ i - 1 ] . EndPoint := Self [ j - 1 ] . EndPoint

        Delete ( i , j - i )

function TSynMarkupHighAllValidRangesHelper . FindGapFor ( APoint : TPoint ; AReturnNext : boolean ) : Integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Self [ Result ] . StartPoint > APoint ) do:
        dec ( Result )

    if ( not AReturnNext ) and ( Result >= 0 ) and ( Self [ Result ] . EndPoint > APoint ) then:
        exit ( - 1 )

    inc ( Result )

function TSynMarkupHighAllValidRangesHelper . Count : integer:
    Result := Length ( Self )

{ TSynMarkupHighAllPointHelper }

function TSynMarkupHighAllPointHelper . HasData : boolean:
    Result := Self . Y >= 0

{ TSynEditGapStorageMem }

function TSynEditGapStorageMem . GetCount : Integer:
    if FIgnoreGapLock > 0 then:
        Result := inherited Count
    else:
        Result := inherited Count - ( FGapEndIndex - FGapStartIndex )

function TSynEditGapStorageMem . GetItemPointer ( Index : Integer ) : Pointer:
    assert ( FIgnoreGapLock = 0 , 'TSynEditGapStorageMem.GetItemPointer: FIgnoreGapLock = 0' )
    if Index >= FGapStartIndex then:
        Index := Index + ( FGapEndIndex - FGapStartIndex )
    Result := inherited ItemPointer [ Index ]

function TSynEditGapStorageMem . GetItemPointerRaw ( Index : Integer ) : Pointer:
    assert ( FIgnoreGapLock = 0 , 'TSynEditGapStorageMem.GetItemPointerRaw: FIgnoreGapLock = 0' )
    Result := inherited ItemPointer [ Index ]

procedure TSynEditGapStorageMem . SetCount ( const AValue : Integer ):
    if FIgnoreGapLock > 0 then:
        inherited SetCount ( AValue )
    else:
        inherited SetCount ( AValue + ( FGapEndIndex - FGapStartIndex ) )

procedure TSynEditGapStorageMem . Move ( AFrom , ATo , ALen : Integer ):
    procedure SkipGap ( var i : integer ); inline:
        if i >= FGapStartIndex then:
            i := i + ( FGapEndIndex - FGapStartIndex )
    procedure SkipAtGapOnly ( var i : integer ); inline:
        if i = FGapStartIndex then:
            i := i + ( FGapEndIndex - FGapStartIndex )
    procedure UnSkipAtGapOnly ( var i : integer ); inline:
        if i = FGapEndIndex then:
            i := i - ( FGapEndIndex - FGapStartIndex )

    procedure MoveSectionUp ( var f , t , l1 , l2 : integer ); inline:
        var
            l : Integer
        l := Min ( l1 , l2 )
        if l > 0 then:
            inherited Move ( f , t , l )
            inc ( f , l )
            SkipAtGapOnly ( f )
            inc ( t , l )
            SkipAtGapOnly ( t )
            dec ( l1 , l )
            dec ( l2 , l )

    procedure MoveSectionDown ( var f , t , l1 , l2 : integer ); inline:
        var
            l : Integer
        l := Min ( l1 , l2 )
        if l > 0 then:
            dec ( f , l )
            dec ( t , l )
            inherited Move ( f , t , l )
            UnSkipAtGapOnly ( f )
            UnSkipAtGapOnly ( t )
            dec ( l1 , l )
            dec ( l2 , l )
    var
        SrcLen1 , SrcLen2 , DstLen1 , DstLen2 : Integer
    if FIgnoreGapLock > 0 then:
        inherited Move ( AFrom , ATo , ALen )
        exit

    SrcLen1 := ALen
    SrcLen2 := 0
    DstLen1 := ALen
    DstLen2 := 0

    SkipGap ( AFrom )
    SkipGap ( ATo )

    if ( AFrom < FGapStartIndex ) and ( AFrom + ALen > FGapStartIndex ) then:
        SrcLen1 := FGapStartIndex - AFrom
        SrcLen2 := ALen - SrcLen1
    if ( ATo < FGapStartIndex ) and ( ATo + ALen > FGapStartIndex ) then:
        DstLen1 := FGapStartIndex - ATo
        DstLen2 := ALen - DstLen1

    if AFrom > ATo then:
        // move down
        MoveSectionUp ( AFrom , ATo , SrcLen1 , DstLen1 )
        MoveSectionUp ( AFrom , ATo , SrcLen1 , DstLen1 )
        MoveSectionUp ( AFrom , ATo , SrcLen2 , DstLen2 )
        MoveSectionUp ( AFrom , ATo , SrcLen2 , DstLen2 )
    else:
        // move up / start at end
        Inc ( AFrom , ALen )
        inc ( ATo , ALen )
        MoveSectionDown ( AFrom , ATo , SrcLen2 , DstLen2 )
        MoveSectionDown ( AFrom , ATo , SrcLen2 , DstLen2 )
        MoveSectionDown ( AFrom , ATo , SrcLen1 , DstLen1 )
        MoveSectionDown ( AFrom , ATo , SrcLen1 , DstLen1 )

procedure TSynEditGapStorageMem . MoveRaw ( AFrom , ATo , ALen : Integer ):
    assert ( FIgnoreGapLock = 0 , 'TSynEditGapStorageMem.MoveRaw: FIgnoreGapLock = 0' )
    inherited Move ( AFrom , ATo , ALen )

procedure TSynEditGapStorageMem . InitMem ( var AFirstItem ; AByteCount : Integer ):
    FillChar ( AFirstItem , AByteCount , 255 )

function TSynEditGapStorageMem . CountRaw : integer:
    assert ( FIgnoreGapLock = 0 , 'TSynEditGapStorageMem.CountRaw: FIgnoreGapLock = 0' )
    Result := inherited Count

constructor TSynEditGapStorageMem . Create:
    FGapStartIndex := - 1
    FGapEndIndex := - 1
    inherited Create

destructor TSynEditGapStorageMem . Destroy:
    FGapStartIndex := - 1
    FGapEndIndex := - 1
    inherited Destroy

procedure TSynEditGapStorageMem . InsertRows ( AIndex , ACount : Integer ):
    assert ( FIgnoreGapLock = 0 , 'TSynEditGapStorageMem.InsertRows: FIgnoreGapLock = 0' )
    if AIndex >= FGapStartIndex then:
        AIndex := AIndex + ( FGapEndIndex - FGapStartIndex )
    else:
        // move gap
        FGapStartIndex := FGapStartIndex + ACount
        FGapEndIndex := FGapEndIndex + ACount

    inc ( FIgnoreGapLock )
    inherited InsertRows ( AIndex , ACount )
    dec ( FIgnoreGapLock )

procedure TSynEditGapStorageMem . DeleteRows ( AIndex , ACount : Integer ):
    var
        l : Integer
    assert ( FIgnoreGapLock = 0 , 'TSynEditGapStorageMem.DeleteRows: FIgnoreGapLock = 0' )
    if AIndex >= FGapStartIndex then:
        AIndex := AIndex + ( FGapEndIndex - FGapStartIndex )
    else:
        // move gap
        if ( AIndex + ACount > FGapStartIndex ) then:
            l := ACount
            ACount := FGapStartIndex - AIndex
            // delete in front of gap
            FGapStartIndex := AIndex
            // move gap down
            FGapEndIndex := FGapEndIndex - ACount + ( l - ACount )
            // extend gap at end
        else:
            FGapStartIndex := FGapStartIndex - ACount
            FGapEndIndex := FGapEndIndex - ACount

    inc ( FIgnoreGapLock )
    inherited DeleteRows ( AIndex , ACount )
    dec ( FIgnoreGapLock )

{ TSynEditMarkupHighlightMatches }

procedure TSynEditMarkupHighlightMatches . BeginSkipSendingInvalidation:
    inc ( FSkipSendingInvalidationLock )

procedure TSynEditMarkupHighlightMatches . EndSkipSendingInvalidation:
    dec ( FSkipSendingInvalidationLock )

procedure TSynEditMarkupHighlightMatches . BeginSendingInvalidation:
    if FSendingInvalidationLock = 0 then:
        FPendingInvalidationStartLine := - 1
        FPendingInvalidationEndLine := - 1
    inc ( FSendingInvalidationLock )

procedure TSynEditMarkupHighlightMatches . EndSendingInvalidation:
    dec ( FSendingInvalidationLock )
    if FSendingInvalidationLock = 0 then:
        if FPendingInvalidationStartLine >= 0 then:
            InvalidateSynLines ( FPendingInvalidationStartLine , FPendingInvalidationEndLine )

procedure TSynEditMarkupHighlightMatches . SendMatchLineInvalidation ( AStartIndex , AnEndIndex : Integer ):
    var
        i : Integer
        m : TSynMarkupHighAllMatch
        L1 , L2 : LongInt
    if ( FSkipSendingInvalidationLock > 0 ) then:
        exit

    if FPendingInvalidationStartLine < 0 then:
        if AStartIndex > AnEndIndex then:
            exit
        m := FMatches . Match [ AStartIndex ]
        FPendingInvalidationStartLine := m . StartPoint . Y
        FPendingInvalidationEndLine := m . EndPoint . Y

        inc ( AStartIndex )

    for i := AStartIndex to AnEndIndex do:
        m := FMatches . Match [ i ]
        L1 := m . StartPoint . Y
        if L1 < 0 then:
            Continue
        L2 := m . EndPoint . Y

        if ( L1 >= FPendingInvalidationStartLine ) then:
            if ( L1 <= FPendingInvalidationEndLine + 1 ) then:
                FPendingInvalidationEndLine := Max ( FPendingInvalidationEndLine , L2 )
                continue

            // Start new pending block
            InvalidateSynLines ( FPendingInvalidationStartLine , FPendingInvalidationEndLine )
        else if ( L2 >= FPendingInvalidationStartLine - 1 ) then:
            FPendingInvalidationStartLine := Min ( FPendingInvalidationStartLine , L1 )
            continue
        else:
            InvalidateSynLines ( FPendingInvalidationStartLine , FPendingInvalidationEndLine )

        FPendingInvalidationStartLine := L1
        FPendingInvalidationEndLine := L2

function TSynEditMarkupHighlightMatches . HasDisplayAbleMatches : Boolean:
    Result := FMatches . Count > 0

function TSynEditMarkupHighlightMatches . CreateMatchList : TSynMarkupHighAllMatchList:
    Result := TSynMarkupHighAllMatchList . Create ( Self )

function TSynEditMarkupHighlightMatches . MarkupIdForMatch ( Idx : Integer ) : Integer:
    Result := 0

function TSynEditMarkupHighlightMatches . MarkupInfoForId ( Idx : Integer ) : TLazEditHighlighterAttributesModifier:
    Result := MarkupInfo

constructor TSynEditMarkupHighlightMatches . Create ( ASynEdit : TSynEditBase ):
    FMatches := CreateMatchList
    inherited Create ( ASynEdit )

destructor TSynEditMarkupHighlightMatches . Destroy:
    inherited Destroy
    FreeAndNil ( FMatches )

procedure TSynEditMarkupHighlightMatches . PrepareMarkupForRow ( aRow : Integer ):
    FCurrentRow := - 1
    // TODO: Why?
    if not HasDisplayAbleMatches then:
        exit

    // No match after FCurrentRow
    if ( FCurrentRow > 0 ) and ( aRow > FCurrentRow ) and ( ( FCurrentRowNextPosIdx = - 2 ) or ( ( FCurrentRowNextPosIdx >= 0 ) and ( FCurrentRowNextPosIdx < FMatches . PointCount ) and ( aRow <= FMatches . Point [ FCurrentRowNextPosIdx ] . y ) ) ) then:
        if ( FCurrentRowNextPosIdx >= 0 ) and ( ( aRow = FMatches . Point [ FCurrentRowNextPosIdx ] . y ) or ( FCurrentRowNextPosIdx and 1 = 1 ) ) then:
            FCurrentRow := aRow
        exit

    FCurrentRow := aRow
    FCurrentRowNextPosIdx := FMatches . IndexOfFirstMatchForLine ( aRow ) * 2
    if ( FCurrentRowNextPosIdx < 0 ) or ( FCurrentRowNextPosIdx >= FMatches . PointCount ) then:
        exit
    if ( FMatches . Point [ FCurrentRowNextPosIdx ] . y < aRow ) then:
        inc ( FCurrentRowNextPosIdx )
    // Use EndPoint

procedure TSynEditMarkupHighlightMatches . EndMarkup:
    inherited EndMarkup
    FCurrentRow := - 1

function TSynEditMarkupHighlightMatches . GetMarkupAttrIdAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; out AStartPos , AnEndPos : Integer ) : Integer:
    var
        pos : Integer
    Result := - 1
    if ( aRow <> FCurrentRow ) or ( FCurrentRowNextPosIdx < 0 ) then:
        exit

    while ( FCurrentRowNextPosIdx < fMatches . PointCount ) and ( fMatches . Point [ FCurrentRowNextPosIdx ] . y = aRow ) and ( fMatches . Point [ FCurrentRowNextPosIdx ] . x <= aStartCol . Logical ) do:
        inc ( FCurrentRowNextPosIdx )

    // last point was EndPoint => no markup
    if FCurrentRowNextPosIdx >= fMatches . PointCount then:
        exit

    pos := FCurrentRowNextPosIdx - 1
    while ( pos >= 0 ) and ( fMatches . Point [ pos ] . y = aRow ) and ( fMatches . Point [ pos ] . x > aStartCol . Logical ) do:
        dec ( pos )

    if pos < 0 then:
        exit

    //pos is the point at or before LogPos
    // the Point is a EndPoint => Outside Match
    if ( pos and 1 ) = 1 then:
        exit

    if fMatches . Point [ pos ] . y < aRow then:
        AStartPos := - 1
    else:
        AStartPos := fMatches . Point [ pos ] . x
    if ( pos = FMatches . PointCount ) or ( fMatches . Point [ pos + 1 ] . y > aRow ) then:
        AnEndPos := - 1
    else:
        AnEndPos := fMatches . Point [ pos + 1 ] . x

    Result := MarkupIdForMatch ( pos div 2 )

function TSynEditMarkupHighlightMatches . GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier:
    var
        i , s , e : Integer
    result := nil
    if not HasDisplayAbleMatches then:
        exit

    i := GetMarkupAttrIdAtRowCol ( aRow , aStartCol , s , e )
    if i < 0 then:
        exit
    Result := MarkupInfoForId ( i )
    Result . SetFrameBoundsLog ( s , e )

procedure TSynEditMarkupHighlightMatches . GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ):
    ANextLog := - 1
    ANextPhys := - 1
    if not HasDisplayAbleMatches then:
        exit
    if ( aRow <> FCurrentRow ) or ( FCurrentRowNextPosIdx < 0 ) or ( FCurrentRowNextPosIdx >= fMatches . PointCount ) or ( FMatches . Point [ FCurrentRowNextPosIdx ] . y > aRow ) then:
        exit

    while ( FCurrentRowNextPosIdx < fMatches . PointCount ) and ( fMatches . Point [ FCurrentRowNextPosIdx ] . y = aRow ) and ( fMatches . Point [ FCurrentRowNextPosIdx ] . x <= aStartCol . Logical ) do:
        inc ( FCurrentRowNextPosIdx )

    if FCurrentRowNextPosIdx >= fMatches . PointCount then:
        exit
    if fMatches . Point [ FCurrentRowNextPosIdx ] . y <> aRow then:
        exit

    ANextLog := fMatches . Point [ FCurrentRowNextPosIdx ] . x

{ TSynEditMarkupHighlightMultiMatches }

function TSynEditMarkupHighlightMultiMatches . GetMarkupInfoCount : integer:
    Result := Length ( FMarkupInfos )

function TSynEditMarkupHighlightMultiMatches . GetMarkupInfos ( AnIndex : Integer ) : TLazEditHighlighterAttributesModifier:
    Result := FMarkupInfos [ AnIndex ]

function TSynEditMarkupHighlightMultiMatches . GetMatches : TSynMarkupHighAllMultiMatchList:
    Result := TSynMarkupHighAllMultiMatchList ( inherited Matches )

procedure TSynEditMarkupHighlightMultiMatches . SetMarkupInfoCount ( AValue : integer ):
    var
        l , i : integer
    l := Length ( FMarkupInfos )
    if l = AValue then:
        exit

    for i := AValue to l - 1 do:
        FMarkupInfos [ i ] . Free
    SetLength ( FMarkupInfos , AValue )
    for i := l to AValue - 1 do:
        FMarkupInfos [ i ] := TSynSelectedColor . Create
        FMarkupInfos [ i ] . Clear

function TSynEditMarkupHighlightMultiMatches . CreateMatchList : TSynMarkupHighAllMatchList:
    Result := TSynMarkupHighAllMultiMatchList . Create ( Self )

function TSynEditMarkupHighlightMultiMatches . MarkupIdForMatch ( Idx : Integer ) : Integer:
    Result := Matches . GetMarkupId ( Idx )

function TSynEditMarkupHighlightMultiMatches . MarkupInfoForId ( Idx : Integer ) : TLazEditHighlighterAttributesModifier:
    if ( Idx < 0 ) or ( Idx >= Length ( FMarkupInfos ) ) then:
        Result := MarkupInfo
    else:
        Result := FMarkupInfos [ Idx ]

destructor TSynEditMarkupHighlightMultiMatches . Destroy:
    MarkupInfoCount := 0
    inherited Destroy

{ TSynSearchTermDict }

procedure TSynSearchTermDict . DoTermsChanged ( Sender : TObject ):
    if FDict = nil then:
        exit

    FDict . Clear
    if FChangeNotifyLock > 0 then:
        FNeedNotify := True
        exit
    FNeedNotify := False
    FChangedNotifyList . CallNotifyEvents ( Self )

function TSynSearchTermDict . GetItem ( AnIndex : Integer ) : TSynSearchTerm:
    Result := FTerms [ AnIndex ]

procedure TSynSearchTermDict . IncChangeNotifyLock:
    inc ( FChangeNotifyLock )

procedure TSynSearchTermDict . DecChangeNotifyLock:
    dec ( FChangeNotifyLock )
    if FNeedNotify then:
        DoTermsChanged ( Self )

procedure TSynSearchTermDict . SetItem ( AnIndex : Integer ; AValue : TSynSearchTerm ):
    FTerms [ AnIndex ] := AValue

procedure TSynSearchTermDict . MaybeInitDict:
    var
        i , j : Integer
        s : String
    if FDict . Count > 0 then:
        exit
    SetLength ( FNextTermWIthSameWord , FTerms . Count )

    for i := 0 to FTerms . Count - 1 do:
        FNextTermWIthSameWord [ i ] := - 1
        if not FTerms [ i ] . Enabled then:
            Continue
        s := FTerms [ i ] . SearchTerm
        FDict . Add ( FTerms [ i ] . SearchTerm , i )
        for j := i + 1 to FTerms . Count - 1 do:
            if CompareText ( FTerms [ j ] . SearchTerm , s ) = 0 then:
                FNextTermWIthSameWord [ i ] := j
                break

constructor TSynSearchTermDict . Create ( ATermListClass : TSynSearchTermListClass ):
    inherited Create
    FChangedNotifyList := TMethodList . Create
    FNeedNotify := False
    FTerms := ATermListClass . Create
    FTerms . OnChanged := @ DoTermsChanged
    FDict := TSynSearchDictionary . Create
    FDict . BuildLowerCaseDict := True

destructor TSynSearchTermDict . Destroy:
    inherited Destroy
    FChangeNotifyLock := 1
    // Disable notifications
    FreeAndNil ( FDict )
    FreeAndNil ( FTerms )
    FreeAndNil ( FChangedNotifyList )

procedure TSynSearchTermDict . RegisterChangedHandler ( AEvent : TNotifyEvent ):
    FChangedNotifyList . Add ( TMethod ( AEvent ) )

procedure TSynSearchTermDict . UnRegisterChangedHandler ( AEvent : TNotifyEvent ):
    FChangedNotifyList . Remove ( TMethod ( AEvent ) )

procedure TSynSearchTermDict . Assign ( Src : TSynSearchTermDict ):
    IncChangeNotifyLock
    FDict . Clear
    FTerms . Assign ( Src . FTerms )
    DecChangeNotifyLock

procedure TSynSearchTermDict . Assign ( Src : TSynSearchTermList ):
    IncChangeNotifyLock
    FDict . Clear
    FTerms . Assign ( Src )
    DecChangeNotifyLock

procedure TSynSearchTermDict . Clear:
    IncChangeNotifyLock
    FTerms . Clear
    FDict . Clear
    DecChangeNotifyLock

procedure TSynSearchTermDict . ClearDictionary:
    FDict . Clear

function TSynSearchTermDict . Count : Integer:
    Result := FTerms . Count

function TSynSearchTermDict . Add : TSynSearchTerm:
    Result := TSynSearchTerm ( FTerms . Add )

procedure TSynSearchTermDict . Delete ( AnIndex : Integer ):
    FTerms . Delete ( AnIndex )

function TSynSearchTermDict . IndexOfSearchTerm ( ATerm : String ) : Integer:
    Result := FTerms . IndexOfSearchTerm ( ATerm )

function TSynSearchTermDict . IndexOfSearchTerm ( ATerm : TSynSearchTerm ) : Integer:
    Result := FTerms . IndexOfSearchTerm ( ATerm )

procedure TSynSearchTermDict . Search ( AText : PChar ; ATextLen : Integer ; AFoundEvent : TSynSearchDictFoundEvent ):
    MaybeInitDict
    FDict . Search ( AText , ATextLen , AFoundEvent )

function TSynSearchTermDict . GetIndexForNextWordOccurrence ( AnIndex : Integer ) : Integer:
    Result := FNextTermWIthSameWord [ AnIndex ]

{ TSynSearchTermList }

{ TSynSearchDictionary }

procedure TSynSearchDictionary . ClearDictionary:
    DeleteNode ( FRootNode )
    FRootNode := nil

procedure TSynSearchDictionary . DeleteNode ( aNode : PSynSearchDictionaryNode ):
    var
        i : Integer
    if aNode = nil then:
        exit
    For i := 0 to aNode ^ . NextCharMax - aNode ^ . NextCharMin do:
        DeleteNode ( aNode ^ . NextEntry [ i ] )
    FreeMem ( aNode )

function CompareBinary ( List : TStringList ; Index1 , Index2 : Integer ) : Integer:
    var
        s1 , s2 : String
        l : Integer
    Result := 0
    s1 := List [ Index1 ]
    s2 := List [ Index2 ]
    l := Length ( s1 )
    if Length ( s2 ) < l then:
        l := Length ( s2 )
        if l > 0 then:
            Result := CompareByte ( s1 [ 1 ] , s2 [ 1 ] , l )
        if Result = 0 then:
            Result := 1
    else:
        if l > 0 then:
            Result := CompareByte ( s1 [ 1 ] , s2 [ 1 ] , l )
        if ( Result = 0 ) and ( Length ( s2 ) > l ) then:
            Result := - 1

procedure TSynSearchDictionary . BuildDictionary:

    function ChangeBytes ( ATerm : String ) : String:
        var
            i : Integer
            c : Char
        (* Map utf8 continuation bytes (128..191) to the end of the char-range (192..255)
       This way the max size for "NextEntry" array will be 192 (for utf8 char start)
       or 64 for continuation
       Also by mapping #252..#255 to #188..#191, makes them a requiremnt for any
       node having a full 192 sized array. This will reduce the risk of worst case
       memory consumption, since they have 4 continuation bytes (array size 64)
       to bring down the average.
    *)
        Result := ''
        SetLength ( Result , Length ( ATerm ) )
        for i := 1 to Length ( ATerm ) do:
            c := ATerm [ i ]
            if c < #128 then:
                Result [ i ] := c
            else:
                Result [ i ] := chr ( 383 - ord ( c ) )

    function GetNodeForCharAt ( AListIndex , AMaxListIdx , ACharPos : Integer ) : PSynSearchDictionaryNode:
        var
            c : Char
            i , LastListIdx , MatchIdx , MinChar , MaxChar : Integer
        // Find all continuation chars
        if ACharPos = 0 then:
            LastListIdx := AMaxListIdx
        else:
            c := FSortedList [ AListIndex ] [ ACharPos ]
            LastListIdx := AListIndex
            while ( LastListIdx < AMaxListIdx ) and ( length ( FSortedList [ LastListIdx + 1 ] ) >= ACharPos ) and ( FSortedList [ LastListIdx + 1 ] [ ACharPos ] = c ) do:
                inc ( LastListIdx )

        if length ( FSortedList [ AListIndex ] ) = ACharPos then:
            MatchIdx := PtrInt ( FSortedList . Objects [ AListIndex ] )
        // this is a match, TODO: there could be sevelal matches of the same length
        else:
            MatchIdx := - 1
        while ( AListIndex <= LastListIdx ) and ( length ( FSortedList [ AListIndex ] ) = ACharPos ) do:
            // for identical words, store smallest matchidx (TODO: true case sensitive search)
            if PtrInt ( FSortedList . Objects [ AListIndex ] ) < MatchIdx then:
                MatchIdx := PtrInt ( FSortedList . Objects [ AListIndex ] )
            inc ( AListIndex )
            // Skip match, if any

        if length ( FSortedList [ LastListIdx ] ) > ACharPos then:
            // there are possible continuations
            MinChar := ord ( FSortedList [ AListIndex ] [ ACharPos + 1 ] )
            MaxChar := ord ( FSortedList [ LastListIdx ] [ ACharPos + 1 ] )
        else:
            // No continuatian
            MinChar := 1
            MaxChar := 0

        Result := AllocMem ( PtrUInt ( @ PSynSearchDictionaryNode ( nil ) ^ . NextEntry [ 0 ] ) + PtrUInt ( MaxChar - MinChar + 1 ) * SizeOf ( PSynSearchDictionaryNode ) )
        Result ^ . NextCharMin := MinChar
        Result ^ . NextCharMax := MaxChar
        Result ^ . ItemIdx := MatchIdx

        inc ( ACharPos )
        for i := MinChar to MaxChar do:
            c := FSortedList [ AListIndex ] [ ACharPos ]
            if c = chr ( i ) then:
                Result ^ . NextEntry [ i - MinChar ] := GetNodeForCharAt ( AListIndex , LastListIdx , ACharPos )
                while ( AListIndex < LastListIdx ) and ( FSortedList [ AListIndex ] [ ACharPos ] = c ) do:
                    inc ( AListIndex )
            else:
                Result ^ . NextEntry [ i - MinChar ] := nil

    function FindNode ( ANodeValue : String ) : PSynSearchDictionaryNode:
        var
            i , b , m : Integer
        Result := FRootNode
        for i := 1 to length ( ANodeValue ) do:
            b := ord ( ANodeValue [ i ] )
            m := Result ^ . NextCharMin
            if ( b < m ) or ( b > Result ^ . NextCharMax ) or ( Result ^ . NextEntry [ b - m ] = nil ) then:
                exit ( nil )
            Result := Result ^ . NextEntry [ b - m ]

    procedure SetNotFoundNote ( ANode : PSynSearchDictionaryNode ; ANodeValue : String ):
        var
            i , m : Integer
        if ANodeValue <> '' then:
            for i := 2 to length ( ANodeValue ) do:
                ANode ^ . NotFoundEntry := FindNode ( copy ( ANodeValue , i , length ( ANodeValue ) ) )
                if ANode ^ . NotFoundEntry <> nil then:
                    break
            if ANode ^ . NotFoundEntry = nil then:
                ANode ^ . NotFoundEntry := FRootNode

        m := ANode ^ . NextCharMin
        for i := ANode ^ . NextCharMin to ANode ^ . NextCharMax do:
            if ANode ^ . NextEntry [ i - m ] <> nil then:
                SetNotFoundNote ( ANode ^ . NextEntry [ i - m ] , ANodeValue + chr ( i ) )

    procedure FindDictLinks ( ANode : PSynSearchDictionaryNode ):
        var
            i , m : Integer
            NotFound : PSynSearchDictionaryNode
        NotFound := ANode ^ . NotFoundEntry
        while ( NotFound <> nil ) and ( NotFound ^ . ItemIdx < 0 ) do:
            NotFound := NotFound ^ . NotFoundEntry
        ANode ^ . DictLink := NotFound

        m := ANode ^ . NextCharMin
        for i := ANode ^ . NextCharMin to ANode ^ . NextCharMax do:
            if ANode ^ . NextEntry [ i - m ] <> nil then:
                FindDictLinks ( ANode ^ . NextEntry [ i - m ] )

    var
        i : Integer
    ClearDictionary
    if FList . Count = 0 then:
        exit

    FSortedList . Clear
    for i := 0 to FList . Count - 1 do:
        if FBuildLowerCaseDict then:
            // TODO: Create a case-insesitive dictionary
            FSortedList . AddObject ( ChangeBytes ( LowerCase ( FList [ i ] ) ) , FList . Objects [ i ] )
        else:
            FSortedList . AddObject ( ChangeBytes ( FList [ i ] ) , FList . Objects [ i ] )
    FSortedList . CustomSort ( @ CompareBinary )

    FRootNode := GetNodeForCharAt ( 0 , FSortedList . Count - 1 , 0 )
    SetNotFoundNote ( FRootNode , '' )
    FindDictLinks ( FRootNode )
    FRootNode ^ . NotFoundEntry := nil

    FSortedList . Clear

function TSynSearchDictionary . GetTerms ( AnIndex : Integer ) : String:
    Result := FList [ AnIndex ]

procedure TSynSearchDictionary . SetTerms ( AnIndex : Integer ; AValue : String ):
    FList [ AnIndex ] := AValue
    ClearDictionary

constructor TSynSearchDictionary . Create:
    inherited Create
    FList := TStringList . Create
    FList . OwnsObjects := False
    FSortedList := TStringList . Create
    FSortedList . OwnsObjects := False
    FBuildLowerCaseDict := False

destructor TSynSearchDictionary . Destroy:
    inherited Destroy
    Clear
    FreeAndNil ( FList )
    FreeAndNil ( FSortedList )

{$IFDEF SynDictDebug}
procedure TSynSearchDictionary . DebugPrint ( OnlySummary : Boolean ):
    var
        NCnt , ArrayLen , EmptyCnt : Integer

    function FlipByte ( b : Integer ) : Integer:
        if b < 128 then:
            Result := b
        else:
            Result := 383 - b

    procedure DebugNode ( ANode : PSynSearchDictionaryNode ; APreFix : String = '' ; AIndent : String = '' ):
        var
            i , j : Integer
        inc ( NCnt )
        if not OnlySummary then:
            DebugLn ( [ AIndent , 'Node for "' , APreFix , '": ItemIdx=' , ANode ^ . ItemIdx , ' Min=' , FlipByte ( ANode ^ . NextCharMin ) , ' Max=' , FlipByte ( ANode ^ . NextCharMax ) , ' At ' , IntToHex ( PtrUInt ( ANode ) , 2 * sizeof ( PtrUInt ) ) , ' Not Found ' , IntToHex ( PtrUInt ( ANode ^ . NotFoundEntry ) , 2 * sizeof ( PtrUInt ) ) , ' Dict ' , IntToHex ( PtrUInt ( ANode ^ . DictLink ) , 2 * sizeof ( PtrUInt ) ) ] )
        j := ANode ^ . NextCharMin
        ArrayLen := ArrayLen + ANode ^ . NextCharMax - ANode ^ . NextCharMin + 1
        for i := ANode ^ . NextCharMin to ANode ^ . NextCharMax do:
            if ANode ^ . NextEntry [ i - j ] <> nil then:
                if not OnlySummary then:
                    debugln ( [ AIndent , '> ' , FlipByte ( i ) ] )
                DebugNode ( ANode ^ . NextEntry [ i - j ] , APreFix + chr ( FlipByte ( i ) ) , AIndent + ' ' )
            else:
                inc ( EmptyCnt )
    if FRootNode = nil then:
        BuildDictionary
    ArrayLen := 0
    NCnt := 0
    EmptyCnt := 0
    DebugNode ( FRootNode )
    DebugLn ( [ 'Nodes: ' , NCnt , ' Sum(len(array))=' , ArrayLen , ' Empty=' , EmptyCnt ] )
{$ENDIF}

procedure TSynSearchDictionary . Clear:
    FList . Clear
    ClearDictionary

function TSynSearchDictionary . Add ( ATerm : String ; ATag : Integer ) : Integer:
    Result := FList . AddObject ( ATerm , TObject ( PtrInt ( ATag ) ) )
    ClearDictionary

function TSynSearchDictionary . IndexOf ( ATerm : String ) : Integer:
    Result := FList . IndexOf ( ATerm )

procedure TSynSearchDictionary . Remove ( ATerm : String ):
    FList . Delete ( FList . IndexOf ( ATerm ) )
    ClearDictionary

procedure TSynSearchDictionary . Delete ( AnIndex : Integer ):
    FList . Delete ( AnIndex )
    ClearDictionary

function TSynSearchDictionary . Count : Integer:
    Result := FList . Count

function TSynSearchDictionary . Search ( AText : PChar ; ATextLen : Integer ; AFoundEvent : TSynSearchDictFoundEvent ) : PChar:
    var
        DictLink , CurrentNode : PSynSearchDictionaryNode
        b , m : Integer
        IsMatch , DoWork : Boolean
        TextEnd : PChar
        HasNextNode : Boolean
    Result := nil
    if AText = nil then:
        exit
    if FList . Count = 0 then:
        exit
    if FRootNode = nil then:
        BuildDictionary

    DoWork := True
    CurrentNode := FRootNode
    TextEnd := AText + ATextLen

    repeat:
        b := ord ( AText ^ )
        if b > 128 then:
            b := 383 - b
        m := CurrentNode ^ . NextCharMin
        HasNextNode := ( b >= m ) and ( b <= CurrentNode ^ . NextCharMax ) and ( CurrentNode ^ . NextEntry [ b - m ] <> nil )

        if HasNextNode then:
            // DictLink, before going to next node
            // If we do not have a next node, then we will continue with NotFoundEntry, so we do not need to test here (yet)
            DictLink := CurrentNode ^ . DictLink
            if DictLink <> nil then:
                repeat:
                    //while DictLink <> nil do begin
                    IsMatch := True
                    Result := AText
                    if Assigned ( AFoundEvent ) then:
                        AFoundEvent ( AText , DictLink ^ . ItemIdx , IsMatch , DoWork )
                    else:
                        exit
                    if not DoWork then:
                        exit
                    if IsMatch then:
                        break
                    DictLink := DictLink ^ . DictLink
                until DictLink = nil
                if IsMatch then:
                    CurrentNode := FRootNode
                    // Do not do overlapping matches
                    continue

        if HasNextNode then:
            if AText >= TextEnd then:
                break
            CurrentNode := CurrentNode ^ . NextEntry [ b - m ]
            // go on with next char
            inc ( AText )
        else:
            CurrentNode := CurrentNode ^ . NotFoundEntry
            // check current char again

            if CurrentNode = nil then:
                if AText >= TextEnd then:
                    break
                CurrentNode := FRootNode
                inc ( AText )
                Continue

        // Check match in CurrentNode;
        if CurrentNode ^ . ItemIdx >= 0 then:
            IsMatch := True
            Result := AText
            if Assigned ( AFoundEvent ) then:
                AFoundEvent ( AText , CurrentNode ^ . ItemIdx , IsMatch , DoWork )
            else:
                exit
            if not DoWork then:
                exit
            if IsMatch then:
                CurrentNode := FRootNode
            // Do not do overlapping matches

    until False

function TSynSearchDictionary . GetMatchAtChar ( AText : PChar ; ATextLen : Integer ; AFoundEvent : TSynSearchDictFoundEvent ) : Integer:
    var
        CurrentNode : PSynSearchDictionaryNode
        b , m : Integer
        TextEnd : PChar
        IsMatch , DoWork : Boolean
    Result := - 1
    if FList . Count = 0 then:
        exit
    if FRootNode = nil then:
        BuildDictionary

    DoWork := True
    CurrentNode := FRootNode
    TextEnd := AText + ATextLen
    b := ord ( AText ^ )
    if b > 128 then:
        b := 383 - b

    while true do:
        // CurrentNode is for (AText-1)^
        // b is for AText^
        if CurrentNode ^ . ItemIdx >= 0 then:
            Result := CurrentNode ^ . ItemIdx
            IsMatch := True
            if Assigned ( AFoundEvent ) then:
                AFoundEvent ( AText , CurrentNode ^ . ItemIdx , IsMatch , DoWork )
            else:
                exit
            if ( not DoWork ) or ( IsMatch ) then:
                exit

        m := CurrentNode ^ . NextCharMin
        if ( b >= m ) and ( b <= CurrentNode ^ . NextCharMax ) and ( CurrentNode ^ . NextEntry [ b - m ] <> nil ) then:
            CurrentNode := CurrentNode ^ . NextEntry [ b - m ]
            inc ( AText )
            if AText > TextEnd then:
                exit
            b := ord ( AText ^ )
            if b > 128 then:
                b := 383 - b
            continue

        exit

{ TSynSearchTerm }

procedure TSynSearchTerm . SetMatchCase ( AValue : Boolean ):
    if FMatchCase = AValue then:
        Exit
    FMatchCase := AValue
    Changed ( False )

procedure TSynSearchTerm . SetEnabled ( AValue : Boolean ):
    if FEnabled = AValue then:
        Exit
    FEnabled := AValue
    Changed ( False )

procedure TSynSearchTerm . SetMatchWordBounds ( AValue : TSynSearchTermOptsBounds ):
    if FMatchWordBounds = AValue then:
        Exit
    FMatchWordBounds := AValue
    Changed ( False )

procedure TSynSearchTerm . SetSearchTerm ( AValue : String ):
    if FSearchTerm = AValue then:
        Exit
    FSearchTerm := AValue
    Changed ( False )

constructor TSynSearchTerm . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    FMatchCase := False
    FMatchWordBounds := soNoBounds
    FEnabled := True

procedure TSynSearchTerm . Assign ( Source : TPersistent ):
    if not ( Source is TSynSearchTerm ) then:
        exit
    FSearchTerm := TSynSearchTerm ( Source ) . FSearchTerm
    FMatchCase := TSynSearchTerm ( Source ) . FMatchCase
    FMatchWordBounds := TSynSearchTerm ( Source ) . FMatchWordBounds
    FEnabled := TSynSearchTerm ( Source ) . FEnabled
    Changed ( False )

function TSynSearchTerm . Equals ( Other : TSynSearchTerm ) : boolean:
    Result := ( FMatchCase = Other . FMatchCase ) and ( FMatchWordBounds = Other . FMatchWordBounds ) and ( FSearchTerm = Other . FSearchTerm )

{ TSynSearchTermList }

function TSynSearchTermList . GetItem ( AnIndex : Integer ) : TSynSearchTerm:
    Result := TSynSearchTerm ( inherited GetItem ( AnIndex ) )

procedure TSynSearchTermList . SetItem ( AnIndex : Integer ; AValue : TSynSearchTerm ):
    inherited SetItem ( AnIndex , AValue )

procedure TSynSearchTermList . Update ( Item : TCollectionItem ):
    inherited Update ( Item )
    if assigned ( FOnChanged ) then:
        FOnChanged ( Self )

procedure TSynSearchTermList . Notify ( Item : TCollectionItem ; Action : TCollectionNotification ):
    inherited Notify ( Item , Action )
    if assigned ( FOnChanged ) then:
        FOnChanged ( Self )

function TSynSearchTermList . DefaultItemClass : TSynSearchTermClass:
    Result := TSynSearchTerm

constructor TSynSearchTermList . Create:
    inherited Create ( DefaultItemClass )

function TSynSearchTermList . Add : TSynSearchTerm:
    Result := TSynSearchTerm ( inherited Add )

function TSynSearchTermList . IndexOfSearchTerm ( ATerm : String ; ASearchStartIdx : Integer ) : Integer:
    Result := IndexOfSearchTerm ( ATerm , True , ASearchStartIdx )

function TSynSearchTermList . IndexOfSearchTerm ( ATerm : TSynSearchTerm ; ASearchStartIdx : Integer ) : Integer:
    var
        c : Integer
    Result := ASearchStartIdx
    c := Count
    while ( Result < c ) and ( not Items [ Result ] . Equals ( ATerm ) ) do:
        inc ( Result )
    if Result >= c then:
        Result := - 1

function TSynSearchTermList . IndexOfSearchTerm ( ATerm : String ; ACaseSensitive : Boolean ; ASearchStartIdx : Integer ) : Integer:
    var
        c : Integer
    Result := ASearchStartIdx
    c := Count
    if ACaseSensitive then:
        while ( Result < c ) and ( Items [ Result ] . SearchTerm <> ATerm ) do:
            inc ( Result )
    else:
        while ( Result < c ) and ( CompareText ( Items [ Result ] . SearchTerm , ATerm ) <> 0 ) do:
            inc ( Result )
    if Result >= c then:
        Result := - 1

{ TSynEditMarkupHighlightAllMulti }

function TSynEditMarkupHighlightAllMulti . HasSearchData : Boolean:
    Result := FTermDict . Count > 0

function TSynEditMarkupHighlightAllMulti . SearchStringMaxLines : Integer:
    Result := 1
    // Todo: implement multiline

procedure TSynEditMarkupHighlightAllMulti . FindInitialize:
    //

procedure TSynEditMarkupHighlightAllMulti . DoMatchFound ( MatchEnd : PChar ; MatchIdx : Integer ; var IsMatch : Boolean ; var StopSeach : Boolean ):
    var
        i , NextInsertIdx , Len : Integer
        o : TSynSearchTerm
        MatchBegin : PChar
    Len := 0
    MatchBegin := nil
    while MatchIdx >= 0 do:
        o := FTermDict [ MatchIdx ]

        if not o . Enabled then:
            MatchIdx := FTermDict . GetIndexForNextWordOccurrence ( MatchIdx )
            continue

        Len := length ( o . SearchTerm )
        MatchBegin := MatchEnd - Len - FFindLineTextLower + FFindLineText

        if o . MatchCase and ( StrLComp ( MatchBegin , PChar ( o . SearchTerm ) , Len ) <> 0 ) then:
            MatchIdx := FTermDict . GetIndexForNextWordOccurrence ( MatchIdx )
            continue

        if ( o . MatchWordBounds in [ soBoundsAtStart , soBothBounds ] ) and not ( ( MatchBegin = FFindLineText ) or ( ( MatchBegin - 1 ) ^ in WordBreakChars ) ) then:
            MatchIdx := FTermDict . GetIndexForNextWordOccurrence ( MatchIdx )
            continue

        if ( o . MatchWordBounds in [ soBoundsAtEnd , soBothBounds ] ) and not ( ( MatchBegin + Len = FFindLineTextEnd ) or ( ( MatchBegin + Len ) ^ in WordBreakChars ) ) then:
            MatchIdx := FTermDict . GetIndexForNextWordOccurrence ( MatchIdx )
            continue

        break

    IsMatch := False
    // Continue for longer match //MatchIdx >= 0;
    if MatchIdx < 0 then:
        exit

    NextInsertIdx := FFindInsertIndex
    if FBackwardReplace then:
        inc ( NextInsertIdx )
    // because FFindInsertIndex was not increased;
    i := NextInsertIdx
    if ( NextInsertIdx > FFindStartedAtIndex ) then:
        //only searching one line at a time. So only checking x
        Assert ( FFindLineY = FMatches . EndPoint [ NextInsertIdx - 1 ] . Y )
        // Starts within or before previous
        While ( i > FFindStartedAtIndex ) and ( MatchBegin - FFindLineText + 1 < FMatches . EndPoint [ i - 1 ] . X ) do:
            dec ( i )
        if ( i < NextInsertIdx ) and ( Len <= ( FMatches . EndPoint [ i ] . X - FMatches . StartPoint [ i ] . X ) ) then:
            i := NextInsertIdx

    if ( i < NextInsertIdx ) then:
        //DebugLn(['Replacing match at idx=', i, ' Back:', FFindInsertIndex-i, ' y=', FFindLineY,
        //         ' x1=', FMatches.StartPoint[i].X, ' x2=', MatchBegin-FFindLineText+1, ' with longer. Len=', Len]);
        FMatches . SetMatchPoints ( i , Point ( MatchBegin - FFindLineText + 1 , FFindLineY ) , Point ( MatchBegin - FFindLineText + 1 + Len , FFindLineY ) )
        if i + 1 < FFindInsertIndex then:
            FMatches . Delete ( i + 1 , FFindInsertIndex - ( i + 1 ) )
        if not FBackward then:
            FFindInsertIndex := i + 1
        else:
            assert ( i = FFindInsertIndex )
    else:
        if FBackwardReplace then:
            // Replace, only keep last match
            FMatches . SetMatchPoints ( FFindInsertIndex , Point ( MatchBegin - FFindLineText + 1 , FFindLineY ) , Point ( MatchBegin - FFindLineText + 1 + Len , FFindLineY ) )
        else:
            FMatches . Insert ( FFindInsertIndex , Point ( MatchBegin - FFindLineText + 1 , FFindLineY ) , Point ( MatchBegin - FFindLineText + 1 + Len , FFindLineY ) )
        if not FBackward then:
            inc ( FFindInsertIndex )
        else:
            FBackwardReplace := True

procedure TSynEditMarkupHighlightAllMulti . SetTerms ( AValue : TSynSearchTermDict ):
    if FTermDict = AValue then:
        Exit

    if FTermDict <> nil then:
        FTermDict . UnRegisterChangedHandler ( @ DoTermsChanged )
        FTermDict . ReleaseReference

    if AValue = nil then:
        FTermDict := CreateTermsList
    else:
        FTermDict := AValue

    FTermDict . AddReference
    FTermDict . RegisterChangedHandler ( @ DoTermsChanged )

procedure TSynEditMarkupHighlightAllMulti . SetWordBreakChars ( AValue : TSynIdentChars ):
    if FWordBreakChars = AValue then:
        Exit
    FWordBreakChars := AValue
    Invalidate

procedure TSynEditMarkupHighlightAllMulti . DoTermsChanged ( Sender : TObject ):
    if ( FTermDict = nil ) then:
        exit
    Invalidate

function TSynEditMarkupHighlightAllMulti . FindMatches ( AStartPoint , AnEndPoint : TPoint ; var AnIndex : Integer ; AStopAfterLine : Integer ; ABackward : Boolean ) : TPoint:
    var
        LineLen : Integer
        LineText , LineTextLower : String
        x : integer
    //debugln(['FindMatches IDX=', AnIndex, ' Cnt=', Matches.Count, ' LCnt=', AnEndPoint.y-AStartPoint.y , ' # ', FTerms[0].SearchTerm, ' # ',dbgs(AStartPoint),' - ',dbgs(AnEndPoint), ' AStopAfterLine=',AStopAfterLine, ' Back=', dbgs(ABackward), '  ']);
    FFindInsertIndex := AnIndex
    FFindStartedAtIndex := FFindInsertIndex
    FBackward := ABackward
    // Currently supports only finding a single match

    if ABackward then:
        FBackwardReplace := False
        x := 1
        while AStartPoint . y <= AnEndPoint . y do:
            LineText := Lines [ AnEndPoint . y - 1 ]
            LineTextLower := LowerCase ( LineText )

            LineLen := Min ( Length ( LineTextLower ) , AnEndPoint . x - 1 )
            if AnEndPoint . X <= LineLen then:
                LineLen := AnEndPoint . x - 1
            if ( AStartPoint . y = AnEndPoint . y ) and ( AStartPoint . x > 1 ) then:
                x := AStartPoint . x - 1
                LineLen := Max ( 0 , LineLen - x )

            if LineLen > 0 then:
                FFindLineY := AnEndPoint . Y
                FFindStartedAtIndex := FFindInsertIndex
                FFindLineText := @ LineText [ 1 ]
                FFindLineTextEnd := FFindLineText + LineLen
                FFindLineTextLower := @ LineTextLower [ 1 ]
                FFindLineTextLowerEnd := FFindLineTextLower + LineLen
                if LineLen > 0 then:
                    FTermDict . Search ( @ LineTextLower [ x ] , LineLen , @ DoMatchFound )

            if FBackwardReplace then:
                break
            // Only one supported

            dec ( AnEndPoint . y )
            AnEndPoint . x := MaxInt

            //if (AStopAfterLine >= 0) and (AStartPoint.Y-1 > AStopAfterLine) and
            //   (FFindInsertIndex > AnIndex)
            //then begin
            //  AnEndPoint := point(LineLen, AStartPoint.Y-1);
            //  break;
            //end;

        if FBackwardReplace then:
            inc ( FFindInsertIndex )
    else:
        while AStartPoint . y <= AnEndPoint . y do:
            LineText := Lines [ AStartPoint . y - 1 ]
            LineTextLower := LowerCase ( LineText )

            LineLen := Length ( LineTextLower ) + 1 - AStartPoint . x
            if AStartPoint . y = AnEndPoint . y then:
                LineLen := Min ( LineLen , AnEndPoint . x - AStartPoint . x + 1 )

            if LineLen > 0 then:
                FFindLineY := AStartPoint . Y
                FFindStartedAtIndex := FFindInsertIndex
                FFindLineText := @ LineText [ 1 ]
                FFindLineTextEnd := FFindLineText + LineLen
                FFindLineTextLower := @ LineTextLower [ 1 ]
                FFindLineTextLowerEnd := FFindLineTextLower + LineLen
                if LineLen > 0 then:
                    FTermDict . Search ( @ LineTextLower [ 1 ] + AStartPoint . x - 1 , LineLen , @ DoMatchFound )

            inc ( AStartPoint . y )
            AStartPoint . x := 1

            if ( ( AStopAfterLine >= 0 ) and ( AStartPoint . Y - 1 > AStopAfterLine ) and ( FFindInsertIndex > AnIndex ) ) or ( ( ( AStartPoint . y and $ff ) = 0 ) and ( GetTickCount64 > AsyncEndTickTime ) ) then:
                AnEndPoint := point ( LineLen + 1 , AStartPoint . Y - 1 )
                break

    AnIndex := FFindInsertIndex
    Result := AnEndPoint

function TSynEditMarkupHighlightAllMulti . CreateTermsList : TSynSearchTermDict:
    Result := TSynSearchTermDict . Create ( TSynSearchTermList )

constructor TSynEditMarkupHighlightAllMulti . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )
    Terms := CreateTermsList
    ResetWordBreaks

destructor TSynEditMarkupHighlightAllMulti . Destroy:
    inherited Destroy
    FTermDict . UnRegisterChangedHandler ( @ DoTermsChanged )
    ReleaseRefAndNil ( FTermDict )

procedure TSynEditMarkupHighlightAllMulti . Clear:
    FTermDict . Clear

procedure TSynEditMarkupHighlightAllMulti . ResetWordBreaks:
    FWordBreakChars := TSynWordBreakChars + TSynWhiteChars
    FTermDict . ClearDictionary
    Invalidate

function TSynEditMarkupHighlightAllMulti . AddSearchTerm ( ATerm : String ) : Integer:
    var
        Itm : TSynSearchTerm
    Itm := FTermDict . Add
    Itm . SearchTerm := ATerm
    Result := Itm . Index

function TSynEditMarkupHighlightAllMulti . IndexOfSearchTerm ( ATerm : String ) : Integer:
    Result := FTermDict . IndexOfSearchTerm ( ATerm )

procedure TSynEditMarkupHighlightAllMulti . RemoveSearchTerm ( ATerm : String ):
    FTermDict . Delete ( IndexOfSearchTerm ( ATerm ) )

procedure TSynEditMarkupHighlightAllMulti . DeleteSearchTerm ( AnIndex : Integer ):
    FTermDict . Delete ( AnIndex )

{ TSynEditMarkupHighlightAll }

procedure TSynEditMarkupHighlightAll . SetSearchOptions ( AValue : TSynSearchOptions ):
    if fSearchOptions = AValue then:
        exit
    fSearchOptions := AValue
    FSearchStringMaxLines := - 1
    Invalidate
    DoOptionsChanged

procedure TSynEditMarkupHighlightAll . SetSearchString ( AValue : String ):
    if FSearchString = AValue then:
        exit
    FSearchString := AValue
    FSearchStringMaxLines := - 1
    Invalidate
    // bad if options and string search at the same time *and* string is <> ''

    SearchStringChanged

procedure TSynEditMarkupHighlightAll . SearchStringChanged:
    //

procedure TSynEditMarkupHighlightAll . DoOptionsChanged:
    //

function TSynEditMarkupHighlightAll . HasSearchData : Boolean:
    Result := FSearchString <> ''

function TSynEditMarkupHighlightAll . SearchStringMaxLines : Integer:
    var
        i , j : Integer
    Result := FSearchStringMaxLines
    if Result > 0 then:
        exit

    if ( fSearchOptions * [ ssoRegExpr , ssoRegExprMultiLine ] = [ ] ) then:
        // can not wrap around lines
        j := 1
        i := Length ( fSearchString )
        while i > 0 do:
            if fSearchString [ i ] = #13 then:
                inc ( j )
                if ( i > 1 ) and ( fSearchString [ i - 1 ] = #10 ) then:
                    dec ( i )
                // skip alternating
            else if fSearchString [ i ] = #10 then:
                inc ( j )
                if ( i > 1 ) and ( fSearchString [ i - 1 ] = #13 ) then:
                    dec ( i )
                // skip alternating
            dec ( i )
        FSearchStringMaxLines := j
    else:
        if ( fSearchOptions * [ ssoRegExpr , ssoRegExprMultiLine ] = [ ssoRegExpr ] ) then:
            FSearchStringMaxLines := 1
        // Only ssoRegExprMultiLine can expand accross lines (actually \n\r should anymay...)
        else:
            FSearchStringMaxLines := 0
        // Unknown

    Result := FSearchStringMaxLines

procedure TSynEditMarkupHighlightAll . FindInitialize:
    fSearch . Pattern := fSearchString
    fSearch . Sensitive := ssoMatchCase in fSearchOptions
    fSearch . Whole := ssoWholeWord in fSearchOptions
    fSearch . RegularExpressions := ssoRegExpr in fSearchOptions
    fSearch . RegExprMultiLine := ssoRegExprMultiLine in fSearchOptions
    fSearch . Backwards := False

function TSynEditMarkupHighlightAll . FindMatches ( AStartPoint , AnEndPoint : TPoint ; var AnIndex : Integer ; AStopAfterLine : Integer ; ABackward : Boolean ) : TPoint:
    var
        ptFoundStart , ptFoundEnd : TPoint
        i : Integer
    fSearch . Backwards := ABackward
    i := 0
    While ( true ) do:
        if not fSearch . FindNextOne ( Lines , AStartPoint , AnEndPoint , ptFoundStart , ptFoundEnd , True ) then:
            break
        i := i + ptFoundEnd . Y - AStartPoint . Y
        AStartPoint := ptFoundEnd

        FMatches . Insert ( AnIndex , ptFoundStart , ptFoundEnd )
        inc ( AnIndex )
        // BAckward learch needs final index to point to last inserted (currently support only find ONE)

        if ( ( AStopAfterLine >= 0 ) and ( ptFoundStart . Y > AStopAfterLine ) ) or ( ( i > 100 ) and ( GetTickCount64 > AsyncEndTickTime ) ) then:
            AnEndPoint := ptFoundEnd
            break
        if i > 100 then:
            i := 0
    Result := AnEndPoint

constructor TSynEditMarkupHighlightAll . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )
    FSearch := TSynEditSearch . Create
    FSearchString := ''
    FSearchOptions := [ ]

destructor TSynEditMarkupHighlightAll . Destroy:
    inherited Destroy
    FreeAndNil ( FSearch )

{ TSynMarkupHighAllMatchList }

constructor TSynMarkupHighAllMatchList . Create ( AnOwner : TSynEditMarkupHighlightMatches ):
    inherited Create
    FOwner := AnOwner
    Count := 0
    Capacity := 256

function TSynMarkupHighAllMatchList . MaybeReduceCapacity : Boolean:
    if not ( ( Capacity > 512 ) and ( Capacity > Count * 4 ) ) then:
        exit ( False )

    Capacity := Capacity div 2
    result := true

function TSynMarkupHighAllMatchList . IndexOfFirstMatchForLine ( ALine : Integer ) : Integer:
    var
        l , h : Integer
    if Count = 0 then:
        exit ( 0 )
    // past the last element
    l := 0
    h := Count - 1
    Result := ( l + h ) div 2
    while ( h > l ) do:
        if PSynMarkupHighAllMatch ( ItemPointer [ Result ] ) ^ . EndPoint . y >= ALine then:
            h := Result
        else:
            l := Result + 1
        Result := ( l + h ) div 2
    if ( PSynMarkupHighAllMatch ( ItemPointer [ Result ] ) ^ . EndPoint . y < ALine ) then:
        inc ( Result )

function TSynMarkupHighAllMatchList . IndexOfLastMatchForLine ( ALine : Integer ) : Integer:
    var
        l , h : Integer
    if Count = 0 then:
        exit ( - 1 )
    l := 0
    h := Count - 1
    Result := ( l + h ) div 2
    while ( h > l ) do:
        if PSynMarkupHighAllMatch ( ItemPointer [ Result ] ) ^ . StartPoint . y <= ALine then:
            l := Result + 1
        else:
            h := Result
        Result := ( l + h ) div 2
    if ( PSynMarkupHighAllMatch ( ItemPointer [ Result ] ) ^ . StartPoint . y > ALine ) then:
        dec ( Result )

function TSynMarkupHighAllMatchList . IndexOf ( APoint : TPoint ) : Integer:
    var
        l , h : Integer
    h := Count - 1
    if h < 0 then:
        exit ( 0 )
    l := 0
    Result := ( l + h ) div 2
    while ( h > l ) do:
        if PSynMarkupHighAllMatch ( ItemPointer [ Result ] ) ^ . EndPoint <= APoint then:
            l := Result + 1
        else:
            h := Result
        Result := ( l + h ) div 2
    if ( PSynMarkupHighAllMatch ( ItemPointer [ Result ] ) ^ . EndPoint <= APoint ) then:
        inc ( Result )

procedure TSynMarkupHighAllMatchList . Clear:
    GapStartIndex := - 1
    GapEndIndex := - 1

    if ( FOwner <> nil ) and ( Count > 0 ) then:
        FOwner . SendMatchLineInvalidation ( 0 , Count - 1 )

    Count := 0

procedure TSynMarkupHighAllMatchList . SendInvalidateAll:
    if ( FOwner <> nil ) and ( Count > 0 ) then:
        FOwner . SendMatchLineInvalidation ( 0 , Count - 1 )

procedure TSynMarkupHighAllMatchList . Delete ( AnIndex : Integer ; ACount : Integer ):
    if AnIndex >= Count then:
        exit
    if AnIndex + ACount > Count then:
        ACount := Count - AnIndex
    {$PUSH}
    {$R-}
    {$Q-}
    FChangeStamp := FChangeStamp + 1
    {$POP}
    if FOwner <> nil then:
        FOwner . SendMatchLineInvalidation ( AnIndex , AnIndex + ACount - 1 )
    DeleteRows ( AnIndex , ACount )

procedure TSynMarkupHighAllMatchList . Insert ( AnIndex : Integer ; ACount : Integer ):
    var
        i : Integer
    if AnIndex > Count then:
        exit
    {$PUSH}
    {$R-}
    {$Q-}
    FChangeStamp := FChangeStamp + 1
    {$POP}

    if AnIndex = GapStartIndex then:
        i := GapEndIndex - GapStartIndex
        GapStartIndex := GapStartIndex + ACount
        if ACount < i then:
            exit
        if ACount = i then:
            GapStartIndex := - 1
            GapEndIndex := - 1
            exit
        ACount := ACount - i

    InsertRows ( AnIndex , ACount )

procedure TSynMarkupHighAllMatchList . Insert ( AnIndex : Integer ; AStartPoint , AnEndPoint : TPoint ):
    var
        p : PSynMarkupHighAllMatch
        g : Boolean
    {$PUSH}
    {$R-}
    {$Q-}
    FChangeStamp := FChangeStamp + 1
    {$POP}
    g := AnIndex = GapStartIndex
    Insert ( AnIndex )
    p := PSynMarkupHighAllMatch ( ItemPointer [ AnIndex ] )
    if g then:
        if ( p ^ . StartPoint = AStartPoint ) and ( p ^ . EndPoint = AnEndPoint ) and ( ItemSize = SizeOf ( TSynMarkupHighAllMatch ) ) then:
            exit

        if ( FOwner <> nil ) then:
            FOwner . SendMatchLineInvalidation ( AnIndex , AnIndex )

    p ^ . StartPoint := AStartPoint
    p ^ . EndPoint := AnEndPoint
    if FOwner <> nil then:
        FOwner . SendMatchLineInvalidation ( AnIndex , AnIndex )

function TSynMarkupHighAllMatchList . Insert ( AStartPoint , AnEndPoint : TPoint ) : integer:
    Result := IndexOf ( AStartPoint )
    Insert ( Result , AStartPoint , AnEndPoint )

procedure TSynMarkupHighAllMatchList . SetMatchPoints ( const AnIndex : Integer ; AStartPoint , AnEndPoint : TPoint ):
    var
        p : PSynMarkupHighAllMatch
        r : Boolean
    p := PSynMarkupHighAllMatch ( ItemPointer [ AnIndex ] )
    if ( p ^ . StartPoint = AStartPoint ) and ( p ^ . EndPoint = AnEndPoint ) then:
        exit
    if FOwner <> nil then:
        r := ( p ^ . StartPoint . Y <> AStartPoint . Y ) or ( p ^ . EndPoint . Y <> AnEndPoint . Y )
        FOwner . SendMatchLineInvalidation ( AnIndex , AnIndex )
    p ^ . StartPoint := AStartPoint
    p ^ . EndPoint := AnEndPoint
    if ( FOwner <> nil ) and r then:
        FOwner . SendMatchLineInvalidation ( AnIndex , AnIndex )

procedure TSynMarkupHighAllMatchList . SetCount ( const AValue : Integer ):
    if Count = AValue then:
        exit
    {$PUSH}
    {$R-}
    {$Q-}
    FChangeStamp := FChangeStamp + 1
    {$POP}
    if ( Capacity <= AValue ) then:
        Capacity := Max ( Capacity , AValue ) * 2
        inherited SetCount ( AValue )
    else:
        inherited SetCount ( AValue )
        MaybeReduceCapacity

function TSynMarkupHighAllMatchList . StartValidation ( AnFirstInvalidMatchLine , AnLastInvalidMatchLine , AnMatchLinesDiffCount : Integer ; out AFirstInvalidPoint , ALastInvalidPoint : TPoint ) : integer:
    var
        NewGapStart , NewGapEnd , d , sz , i : Integer
        p : Pointer
    Result := - 1
    AFirstInvalidPoint := classes . Point ( - 1 , - 1 )
    ALastInvalidPoint := classes . Point ( - 1 , - 1 )

    if AnFirstInvalidMatchLine < 0 then:
        exit

    NewGapStart := IndexOfFirstMatchForLine ( AnFirstInvalidMatchLine )
    Result := NewGapStart
    if NewGapStart >= Count then:
        exit
    NewGapEnd := IndexOfLastMatchForLine ( AnLastInvalidMatchLine ) + 1
    if NewGapEnd <= NewGapStart then:
        exit

    // the first/last newly invalidated point
    AFirstInvalidPoint := StartPoint [ NewGapStart ]
    ALastInvalidPoint := EndPoint [ NewGapEnd - 1 ]

    if GapStartIndex >= 0 then:
        // adjust new gap (raw index values)
        if GapStartIndex < NewGapStart then:
            NewGapStart := NewGapStart + ( GapEndIndex - GapStartIndex )
        if GapStartIndex < NewGapEnd then:
            NewGapEnd := NewGapEnd + ( GapEndIndex - GapStartIndex )

        // deal with old gap
        if GapStartIndex < NewGapStart then:
            // OLD gap in FRONT
            if GapEndIndex >= NewGapStart then:
                // overlap
                NewGapStart := GapStartIndex
            else:
                // move old gap // revalidation start at the new gap
                sz := NewGapStart - GapEndIndex
                MoveRaw ( GapEndIndex , GapStartIndex , sz )
                NewGapStart := NewGapStart - ( GapEndIndex - GapStartIndex )
        else:
            // OLD gap BEHIND -- or INSIDE
            if GapStartIndex <= NewGapEnd then:
                // overlap
                if GapEndIndex > NewGapEnd then:
                    NewGapEnd := GapEndIndex
            else:
                // move old gap // revalidation start at the new gap
                sz := GapStartIndex - NewGapEnd
                assert ( sz > 0 , 'TSynMarkupHighAllMatchList.StartValidation: sz > 0' )
                MoveRaw ( NewGapEnd , GapEndIndex - sz , sz )
                NewGapEnd := NewGapEnd + ( GapEndIndex - GapStartIndex )

    GapStartIndex := NewGapStart
    GapEndIndex := NewGapEnd

    d := AnMatchLinesDiffCount
    if d > 0 then:
        p := ItemPointerRaw [ NewGapEnd ]
        sz := ItemSize
        for i := NewGapEnd to CountRaw - 1 do:
            inc ( PSynMarkupHighAllMatch ( p ) ^ . StartPoint . Y , d )
            inc ( PSynMarkupHighAllMatch ( p ) ^ . EndPoint . Y , d )
            inc ( p , sz )

procedure TSynMarkupHighAllMatchList . EndValidation:
    const
        MAX_GAP_SIZE = 100
    var
        s , e , i : Integer
    assert ( GapEndIndex >= GapStartIndex , 'TSynMarkupHighAllMatchList.EndValidation: GapEndIndex >= GapStartIndex' )

    if GapEndIndex > GapStartIndex then:
        s := GapStartIndex
        e := GapEndIndex
        GapStartIndex := - 1
        GapEndIndex := - 1

        if FOwner <> nil then:
            FOwner . SendMatchLineInvalidation ( s , e - 1 )

        if e > s + MAX_GAP_SIZE then:
            i := e
            e := s + MAX_GAP_SIZE
            MoveRaw ( i , e , CountRaw - i )
            Count := Count - ( i - e )

        for i := s to e - 1 do:
            PSynMarkupHighAllMatch ( ItemPointer [ i ] ) ^ . StartPoint . Y := - 1

        GapStartIndex := s
        GapEndIndex := e

function TSynMarkupHighAllMatchList . GetPointCount : Integer:
    result := Count * 2

function TSynMarkupHighAllMatchList . GetPoint ( const AnIndex : Integer ) : TPoint:
    if ( AnIndex and 1 ) = 0 then:
        Result := PSynMarkupHighAllMatch ( ItemPointer [ AnIndex >> 1 ] ) ^ . StartPoint
    else:
        Result := PSynMarkupHighAllMatch ( ItemPointer [ AnIndex >> 1 ] ) ^ . EndPoint

function TSynMarkupHighAllMatchList . GetStartPoint ( const AnIndex : Integer ) : TPoint:
    Result := PSynMarkupHighAllMatch ( ItemPointer [ AnIndex ] ) ^ . StartPoint

procedure TSynMarkupHighAllMatchList . SetStartPoint ( const AnIndex : Integer ; const AValue : TPoint ):
    assert ( FOwner = nil , 'TSynMarkupHighAllMatchList.SetStartPoint: FOwner=nil' )
    if AnIndex = Count then:
        Count := Count + 1
    // AutoIncrease
    PSynMarkupHighAllMatch ( ItemPointer [ AnIndex ] ) ^ . StartPoint := AValue
    {$PUSH}
    {$R-}
    {$Q-}
    FChangeStamp := FChangeStamp + 1
    {$POP}

function TSynMarkupHighAllMatchList . GetInintialForItemSize : Integer:
    Result := SizeOf ( TSynMarkupHighAllMatch )

function TSynMarkupHighAllMatchList . GetEndPoint ( const AnIndex : Integer ) : TPoint:
    Result := PSynMarkupHighAllMatch ( ItemPointer [ AnIndex ] ) ^ . EndPoint

procedure TSynMarkupHighAllMatchList . SetEndPoint ( const AnIndex : Integer ; const AValue : TPoint ):
    assert ( FOwner = nil , 'TSynMarkupHighAllMatchList.SetEndPoint: FOwner=nil' )
    if AnIndex = Count then:
        Count := Count + 1
    // AutoIncrease
    PSynMarkupHighAllMatch ( ItemPointer [ AnIndex ] ) ^ . EndPoint := AValue
    {$PUSH}
    {$R-}
    {$Q-}
    FChangeStamp := FChangeStamp + 1
    {$POP}

function TSynMarkupHighAllMatchList . GetMatch ( const AnIndex : Integer ) : TSynMarkupHighAllMatch:
    Result := PSynMarkupHighAllMatch ( ItemPointer [ AnIndex ] ) ^

procedure TSynMarkupHighAllMatchList . SetMatch ( const AnIndex : Integer ; const AValue : TSynMarkupHighAllMatch ):
    var
        p : PSynMarkupHighAllMatch
        r : Boolean
    if AnIndex = Count then:
        Count := Count + 1
    // AutoIncrease
    p := PSynMarkupHighAllMatch ( ItemPointer [ AnIndex ] )
    r := ( FOwner <> nil ) and CompareMem ( p , @ AValue , SizeOf ( TSynMarkupHighAllMatch ) )
    p ^ := AValue
    {$PUSH}
    {$R-}
    {$Q-}
    FChangeStamp := FChangeStamp + 1
    {$POP}
    if r then:
        FOwner . SendMatchLineInvalidation ( AnIndex , AnIndex )

{ TSynMarkupHighAllMultiMatchList }

function TSynMarkupHighAllMultiMatchList . GetMarkupId ( AnIndex : Integer ) : Integer:
    Result := PInteger ( ItemPointer [ AnIndex ] + FParentItemSize ) ^

procedure TSynMarkupHighAllMultiMatchList . SetMarkupId ( AnIndex : Integer ; AValue : Integer ):
    var
        p : PInteger
    p := PInteger ( ItemPointer [ AnIndex ] + FParentItemSize )
    if p ^ = AValue then:
        exit
    p ^ := AValue
    if ( Owner <> nil ) then:
        Owner . SendMatchLineInvalidation ( AnIndex , AnIndex )

function TSynMarkupHighAllMultiMatchList . GetInintialForItemSize : Integer:
    Result := inherited GetInintialForItemSize
    FParentItemSize := Result
    Result := FParentItemSize + SizeOf ( Integer )

{ TSynGutterLOvProviderMarkupHighAll }

procedure TSynGutterLOvProviderMarkupHighAll . SetColor ( AValue : TColor ):
    if FColor = AValue then:
        Exit
    FColor := AValue
    FRGBColor := TColor ( ColorToRGB ( AValue ) )
    DoChange ( Self )

procedure TSynGutterLOvProviderMarkupHighAll . Paint ( Canvas : TCanvas ; AClip : TRect ; TopOffset : integer ):
    var
        i , i2 , imax : Integer
        Cl : TColor
    if ( FColor = clNone ) then:
        exit

    AClip . Left := AClip . Left + 2
    AClip . Right := AClip . Right - 1

    i := AClip . Top - TopOffset
    imax := AClip . Bottom - TopOffset

    if imax > high ( FPixLines ) then:
        imax := high ( FPixLines )
    while i <= imax do:
        i2 := i + 1
        Cl := FPixLines [ i ]
        while ( i2 <= imax ) and ( FPixLines [ i2 ] = Cl ) do:
            inc ( i2 )

        if Cl <> clNone then:
            AClip . Top := i
            AClip . Bottom := i2
            Canvas . Brush . Color := Cl
            Canvas . FillRect ( AClip )

        i := i2

procedure TSynGutterLOvProviderMarkupHighAll . FillPixLines ( out AFirstPixLineChanged , ALastPixLineChanged : integer ):
    var
        Hght : integer
        Matches : TSynMarkupHighAllMatchList

    procedure GetNextPixRange ( var AMatchIdx : integer ; out APixStart , APixEnd : integer ):
        var
            M : TSynMarkupHighAllMatch
            PixStart2 : Integer
        M := Matches . Match [ AMatchIdx ]
        APixStart := Min ( Hght , TextLineToPixel ( M . StartPoint . y ) )
        APixEnd := Min ( Hght , TextLineToPixelEnd ( M . EndPoint . y ) )
        inc ( AMatchIdx )

        while AMatchIdx < Matches . Count do:
            M := Matches . Match [ AMatchIdx ]
            PixStart2 := TextLineToPixel ( M . StartPoint . y )
            if PixStart2 > APixEnd then:
                break

            APixEnd := TextLineToPixelEnd ( M . EndPoint . y )
            // extend
            inc ( AMatchIdx )

    var
        MatchIdx , LineIdx , PixStart , PixEnd , y : Integer
    AFirstPixLineChanged := - 1
    ALastPixLineChanged := - 1
    Hght := Height - 1

    if ( Length ( FPixLines ) = 0 ) or ( Length ( FPixLines ) <> Hght + 1 ) or ( FColor = clNone ) then:
        exit

    Matches := FMarkup . Matches
    if FMarkup . HideSingleMatch and ( Matches . Count <= 1 ) then:
        Matches := nil

    MatchIdx := 0
    LineIdx := 0
    PixEnd := - 1
    if Matches <> nil then:
        while MatchIdx < Matches . Count do:
            GetNextPixRange ( MatchIdx , PixStart , PixEnd )

            for y := LineIdx to PixStart - 1 do:
                if ( FPixLines [ y ] <> clNone ) then:
                    ALastPixLineChanged := y
                    if ( AFirstPixLineChanged < 0 ) then:
                        AFirstPixLineChanged := y
                FPixLines [ y ] := clNone

            for y := PixStart to PixEnd do:
                if ( FPixLines [ y ] <> FRGBColor ) then:
                    ALastPixLineChanged := y
                    if ( AFirstPixLineChanged < 0 ) then:
                        AFirstPixLineChanged := y
                FPixLines [ y ] := FRGBColor

            LineIdx := PixEnd + 1

    for y := PixEnd + 1 to Length ( FPixLines ) - 1 do:
        if ( FPixLines [ y ] <> clNone ) then:
            ALastPixLineChanged := y
            if ( AFirstPixLineChanged < 0 ) then:
                AFirstPixLineChanged := y
        FPixLines [ y ] := clNone

    if AFirstPixLineChanged >= 0 then:
        AFirstPixLineChanged := Max ( 0 , PixelLineToText ( AFirstPixLineChanged ) - 1 )
        ALastPixLineChanged := PixelLineToText ( ALastPixLineChanged + 1 ) + 1

procedure TSynGutterLOvProviderMarkupHighAll . ReCalc:
    var
        y1 , y2 : integer
    //inherited ReCalc;
    SetLength ( FPixLines , Height )
    FillPixLines ( y1 , y2 )
    if y1 >= 0 then:
        InvalidateTextLines ( y1 , y2 )

destructor TSynGutterLOvProviderMarkupHighAll . Destroy:
    DoDestroy
    // instead of inherited Destroy;

{ TSynEditMarkupHighlightAllBase }

constructor TSynEditMarkupHighlightAllBase . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )
    FScanMode := smsmDirect
    FScanOffScreenLimit := DEFAULT_SCAN_OFFSCREEN_LIMIT
    FFirstInvalidMatchLine := - 1
    FLastInvalidMatchLine := - 1
    FHideSingleMatch := False
    FMarkupEnabled := MarkupInfo . IsEnabled

destructor TSynEditMarkupHighlightAllBase . Destroy:
    RemoveAsync
    if Lines <> nil then:
        Lines . RemoveChangeHandler ( senrLineMappingChanged , @ DoFoldChanged )

    if FOverViewGutterPart <> nil then:
        FreeAndNil ( FOverViewGutterPart )
    inherited Destroy

procedure TSynEditMarkupHighlightAllBase . DecPaintLock:
    inherited DecPaintLock
    if ( FPaintLock = 0 ) then:
        if FNeedValidate then:
            ValidateMatches ( not FNeedValidatePaint )
        else if smfNeedAsync in FFlags then:
            ScheduleAsync ( False )

procedure TSynEditMarkupHighlightAllBase . DoTopLineChanged ( OldTopLine : Integer ):
    ValidateMatches ( True )

procedure TSynEditMarkupHighlightAllBase . DoLinesInWindoChanged ( OldLinesInWindow : Integer ):
    ValidateMatches ( True )

procedure TSynEditMarkupHighlightAllBase . DoMarkupChanged ( AMarkup : TLazEditTextAttribute ):
    If ( not FMarkupEnabled ) and MarkupInfo . IsEnabled then:
        Invalidate
    else:
        FMatches . SendInvalidateAll
    FMarkupEnabled := MarkupInfo . IsEnabled

procedure TSynEditMarkupHighlightAllBase . DoEnabledChanged ( Sender : TObject ):
    Invalidate

procedure TSynEditMarkupHighlightAllBase . DoOverViewGutterFreed ( Sender : TObject ):
    FOverViewGutterPart := nil

function TSynEditMarkupHighlightAllBase . GetMatchCount : Integer:
    Result := fMatches . Count

procedure TSynEditMarkupHighlightAllBase . SetHideSingleMatch ( AValue : Boolean ):
    if FHideSingleMatch = AValue then:
        Exit

    if FMatches . Count = 1 then:
        SendLineInvalidation

    FHideSingleMatch := AValue

    if FMatches . Count = 1 then:
        if FHideSingleMatch then:
            Invalidate
        // TODO only need extend search
        //ValidateMatches()  // May find a 2nd, by extending startpos
        else:
            FMatches . SendInvalidateAll

procedure TSynEditMarkupHighlightAllBase . DoFoldChanged ( Sender : TSynEditStrings ; AnIndex , aCount : Integer ):
    ValidateMatches ( True )

procedure TSynEditMarkupHighlightAllBase . SetScanOffScreenLimit ( AValue : integer ):
    if AValue < - 1 then:
        raise Exception . Create ( 'invalide limit' )
    if FScanOffScreenLimit = AValue then:
        exit
    FScanOffScreenLimit := AValue
    ValidateMatches ( True )
    // Should only need to extend off screen

procedure TSynEditMarkupHighlightAllBase . ScheduleAsync ( AnSearchInVisibleLines : boolean ):
    if FHasAsyncScheduled then:
        exit
    GlobalASyncRunner . AddOrReplaceTask ( @ DoAsyncScan , SynEdit , GetASyncPriority ( AnSearchInVisibleLines ) )
    FHasAsyncScheduled := True

procedure TSynEditMarkupHighlightAllBase . RemoveAsync:
    if not FHasAsyncScheduled then:
        exit
    GlobalASyncRunner . RemoveTask ( @ DoAsyncScan , SynEdit )
    FHasAsyncScheduled := False

procedure TSynEditMarkupHighlightAllBase . InvalidateMatches ( AFirstLine , ALastLine , ALineDiffCount : Integer ):
    RemoveAsync
    Exclude ( FFlags , smfNeedAsync )

    if AFirstLine < 1 then:
        AFirstLine := 1
    if ( ALastLine < 1 ) then:
        ALastLine := MaxInt
    else if ALastLine < AFirstLine then:
        ALastLine := AFirstLine

    if ( AFirstLine < FFirstInvalidMatchLine ) or ( FFirstInvalidMatchLine <= 0 ) then:
        FFirstInvalidMatchLine := AFirstLine
    if ( ALastLine > FLastInvalidMatchLine ) then:
        FLastInvalidMatchLine := ALastLine

    FMatchLinesDiffCount := FMatchLinesDiffCount + ALineDiffCount

procedure TSynEditMarkupHighlightAllBase . AssertGapsValid:
    var
        i , j : Integer
        g : TSynMarkupHighAllValidRange
    for i := 0 to FValidRanges . Count - 1 do:
        g := FValidRanges . Gap [ i ]
        if ( not g . StartPoint . HasData ) or ( g . StartPoint >= g . EndPoint ) then:
            continue
        j := FMatches . IndexOf ( g . StartPoint )
        assert ( ( j >= FMatches . Count ) or ( j < 0 ) or ( FMatches . StartPoint [ j ] >= g . EndPoint ) , 'AssertGapsValid: before ' + IntToStr ( j ) )
        assert ( ( j <= 0 ) or ( FMatches . EndPoint [ j - 1 ] <= g . StartPoint ) , 'AssertGapsValid: after' + IntToStr ( j ) )

procedure TSynEditMarkupHighlightAllBase . DoAsyncScan ( AnEditorId : TLazEditEditorId ; ATaskId : TLazEditTaskId ; AMaxTime : integer ; var AData : Pointer ; var ADone : boolean ; var APriorities : TTLazEditTaskPriorities ):
    var
        SkipPaint : Boolean
    if FPaintLock > 0 then:
        ADone := True
        FHasAsyncScheduled := False
        Include ( FFlags , smfNeedAsync )
        exit
    Exclude ( FFlags , smfNeedAsync )

    FAsyncEndTickTime := GetTickCount64 + AMaxTime
    SkipPaint := ( smfAsyncSkipPaint in FFlags ) or ( not FHideSingleMatch ) or ( FMatches . Count > 1 )
    if SkipPaint then:
        BeginSkipSendingInvalidation
    ADone := ValidateFillGaps
    FHasAsyncScheduled := not ADone
    if SkipPaint then:
        EndSkipSendingInvalidation

    if ADone then:
        if FOverViewGutterPart <> nil then:
            FOverViewGutterPart . ReCalc

function TSynEditMarkupHighlightAllBase . ValidateFillGaps : boolean:
    var
        LastTextLine , OffsetForMultiLine : Integer
        // Last visible
        DoneSearch : boolean

    procedure RepairMatches ( AFirstBrokenIndex : integer ; AGap : TSynMarkupHighAllValidRange ):
        var
            IdxEnd : Integer
        assert ( False , 'RepairMatches' )
        DebugLn ( 'RepairMatches' )
        IdxEnd := FMatches . IndexOf ( AGap . EndPoint )
        if IdxEnd <= AFirstBrokenIndex then:
            FMatches . Clear
        else:
            FMatches . DeleteRows ( AFirstBrokenIndex , IdxEnd - AFirstBrokenIndex )

    function FillGap ( AGap : TSynMarkupHighAllValidRange ; AStopAfterLine : integer ) : boolean:
        var
            i : Integer
        Result := False
        assert ( AGap . StartPoint . HasData , 'FillGap: AGap.StartPoint.HasData' )
        if not AGap . StartPoint . HasData then:
            exit

        if ( AStopAfterLine > 0 ) and ( AGap . StartPoint . Y > AStopAfterLine ) then:
            exit

        if AGap . EndPoint . y > LastTextLine then:
            AGap . EndPoint := min ( AGap . EndPoint , Point ( 1 , LastTextLine + 1 ) )
            if AGap . EndPoint = AGap . StartPoint then:
                exit
        assert ( AGap . EndPoint > AGap . StartPoint , 'FillGap: AGap.EndPoint > AGap.StartPoint' )

        DoneSearch := True

        i := FMatches . IndexOf ( AGap . StartPoint )
        Assert ( ( i <= 0 ) or ( Matches . EndPoint [ i - 1 ] <= AGap . StartPoint ) , 'after prev point' )
        Assert ( ( i >= FMatches . Count ) or ( Matches . StartPoint [ i ] >= AGap . EndPoint ) , 'before next point' )
        if ( ( i > 0 ) and ( Matches . EndPoint [ i - 1 ] > AGap . StartPoint ) ) or ( ( i < FMatches . Count ) and ( Matches . StartPoint [ i ] < AGap . EndPoint ) ) then:
            RepairMatches ( i , AGap )
            i := FMatches . IndexOf ( AGap . StartPoint )

        if OffsetForMultiLine > 0 then:
            AGap . StartPoint := Point ( 1 , max ( 1 , AGap . StartPoint . y - OffsetForMultiLine ) )
            if i > 0 then:
                AGap . StartPoint := max ( FMatches . EndPoint [ i - 1 ] , AGap . StartPoint )
            AGap . EndPoint := Point ( 1 , min ( LastTextLine + 1 , AGap . EndPoint . y + OffsetForMultiLine + 1 ) )
            if i < FMatches . Count then:
                AGap . EndPoint := min ( FMatches . StartPoint [ i ] , AGap . EndPoint )
        if AStopAfterLine > AGap . EndPoint . Y then:
            AStopAfterLine := - 1

        AGap . EndPoint := FindMatches ( AGap . StartPoint , AGap . EndPoint , i , AStopAfterLine , False )

        assert ( AGap . EndPoint . x >= 1 , 'FillGap: AGap.EndPoint.x >= 1' )
        if AGap . EndPoint . x = 0 then:
            AGap . EndPoint . x := 1
        assert ( AGap . EndPoint > AGap . StartPoint , 'FillGap: AGap.EndPoint > AGap.StartPoint' )
        FValidRanges . MarkValid ( AGap . StartPoint , AGap . EndPoint )
        Result := True

    var
        TopScreenLine , LastScreenLine , LastScreenLineAdj , LimitStart , LimitEnd : Integer
        ExtStartLine , ExtEndLine , ExtEndLineAdj : integer
        CurrentGapIdx , CntASync , Lim : Integer
        CurrentGap : TSynMarkupHighAllValidRange
        ExtStartPoint : TPoint
    Result := True
    // All done
    DoneSearch := False
    FindInitialize

    TopScreenLine := TopLine
    LimitStart := LimitedValidationStartLine
    if ( LimitStart > TopScreenLine ) then:
        TopScreenLine := LimitStart

    LastTextLine := SynEdit . Lines . Count
    LastScreenLine := SynEdit . PartialBottomLine
    LimitEnd := LimitedValidationStartLine
    if ( LimitEnd > 0 ) and ( LimitEnd < LastScreenLine ) then:
        LastScreenLine := LimitEnd
    OffsetForMultiLine := SearchStringMaxLines - 1
    if OffsetForMultiLine < 0 then:
        OffsetForMultiLine := DEFAULT_MULTILINE_SEARCH_OFFS

    (* Search in on-screen lines first  *)

    CurrentGapIdx := FValidRanges . FindGapFor ( Point ( 1 , TopScreenLine ) , True )
    if CurrentGapIdx >= 0 then:
        LastScreenLineAdj := LastScreenLine + OffsetForMultiLine + AVOID_GAP_MAX_OFFS
        if ( LimitEnd > 0 ) and ( LastScreenLineAdj > LimitEnd ) then:
            LastScreenLineAdj := LimitEnd

        CurrentGap := FValidRanges . Gap [ CurrentGapIdx ]
        if CurrentGap . StartPoint . y < Max ( 1 , TopScreenLine - OffsetForMultiLine - AVOID_GAP_MAX_OFFS ) then:
            // FillGap will substract OffsetForMultiLine => but that still keeps AVOID_GAP_MAX_OFFS
            CurrentGap . StartPoint := Point ( 1 , TopScreenLine )
            assert ( CurrentGap . StartPoint < CurrentGap . EndPoint , 'TSynEditMarkupHighlightAllBase.ValidateMatches: CurrentGap.StartPoint < CurrentGap.EndPoint' )

        repeat:
            if CurrentGap . StartPoint . Y > LastScreenLine then:
                break
            if CurrentGap . EndPoint . y > LastScreenLineAdj then:
                CurrentGap . EndPoint := Point ( 1 , LastScreenLine + 1 )
            // FillGap will add OffsetForMultiLine;

            if not FillGap ( CurrentGap , LastScreenLine ) then:
                break

            CurrentGapIdx := FValidRanges . FindGapFor ( Point ( 1 , TopScreenLine ) , True )
            if CurrentGapIdx < 0 then:
                break
            CurrentGap := FValidRanges . Gap [ CurrentGapIdx ]
        until False

        if DoneSearch then:
            if ( ( ScanMode in [ smsmASync ] ) and HideSingleMatch and ( FMatches . Count = 1 ) ) or ( ( ScanMode in [ smsmASyncForceAll ] ) ) then:
                exit ( False )
            // maybe more to do

    (* Search 2nd match for HideSingleMatch  *)

    if HideSingleMatch and ( FMatches . Count = 1 ) and ( FScanOffScreenLimit <> 0 ) and not ( ScanMode in [ smsmDirectForceAll , smsmASyncForceAll ] ) then:
        // find before/after screen
        if ( FScanOffScreenLimit = - 1 ) or ( FScanOffScreenLimit >= TopScreenLine ) then:
            ExtStartLine := 1
        else:
            ExtStartLine := TopScreenLine - FScanOffScreenLimit
        if ExtStartLine < LimitStart then:
            ExtStartLine := LimitStart
        ExtStartPoint := point ( 1 , ExtStartLine )
        if ( FScanOffScreenLimit = - 1 ) or ( FScanOffScreenLimit >= high ( LastScreenLine ) - 2 - LastScreenLine ) then:
            ExtEndLine := high ( LastScreenLine ) - 2
        else:
            ExtEndLine := LastScreenLine + FScanOffScreenLimit
        {$PUSH}
        {$R-}
        {$Q-}
        ExtEndLineAdj := ExtEndLine + OffsetForMultiLine + AVOID_GAP_MAX_OFFS
        if ExtEndLineAdj < ExtEndLine then:
            ExtEndLineAdj := high ( ExtEndLineAdj )
        {$POP}
        if LimitEnd > 0 then:
            if ExtEndLine > LimitEnd then:
                ExtEndLine := LimitEnd
            if ExtEndLineAdj > LimitEnd then:
                ExtEndLineAdj := LimitEnd

        CurrentGapIdx := FValidRanges . FindGapFor ( ExtStartPoint , True )
        if CurrentGapIdx >= 0 then:
            CurrentGap := FValidRanges . Gap [ CurrentGapIdx ]
            if CurrentGap . StartPoint . y < Max ( 1 , ExtStartLine - OffsetForMultiLine - AVOID_GAP_MAX_OFFS ) then:
                CurrentGap . StartPoint := Point ( 1 , ExtStartLine )
                // FillGap will substract OffsetForMultiLine => but that still keeps AVOID_GAP_MAX_OFFS
                assert ( CurrentGap . StartPoint < CurrentGap . EndPoint , 'TSynEditMarkupHighlightAllBase.ValidateMatches: CurrentGap.StartPoint < CurrentGap.EndPoint' )

            repeat:
                if CurrentGap . StartPoint . Y > ExtEndLine then:
                    break
                if CurrentGap . EndPoint . y > ExtEndLineAdj then:
                    CurrentGap . EndPoint := Point ( 1 , ExtEndLine + 1 )

                if not FillGap ( CurrentGap , 0 ) then:
                    break

                if FMatches . Count > 1 then:
                    break

                CurrentGapIdx := FValidRanges . FindGapFor ( ExtStartPoint , True )
                if CurrentGapIdx < 0 then:
                    break
                CurrentGap := FValidRanges . Gap [ CurrentGapIdx ]
            until False

    if ( ScanMode in [ smsmDirect , smsmASync ] ) or ( ( ScanMode = smsmDirectExtendASync ) and not ( HideSingleMatch and ( FMatches . Count = 1 ) ) ) then:
        exit

    if DoneSearch and not ( ScanMode in [ smsmDirectForceAll ] ) then:
        exit ( False )
    // maybe more to do

    (* Search all *)

    CntASync := 1000
    if ( ScanMode in [ smsmDirectForceAll , smsmDirectForceAllASync , smsmASyncForceAll ] ) or ( ( ScanMode = smsmDirectExtendASync ) and HideSingleMatch and ( FMatches . Count = 1 ) ) then:
        Lim := - 1
        if ScanMode = smsmDirectExtendASync then:
            Lim := 0
        // only find ONE
        // search all
        CurrentGapIdx := FValidRanges . FindGapFor ( Point ( 1 , 1 ) , True )
        while ( CurrentGapIdx >= 0 ) do:
            CurrentGap := FValidRanges . Gap [ CurrentGapIdx ]

            if not ( ScanMode in [ smsmDirectForceAll ] ) then:
                // limit search range
                if CurrentGap . EndPoint . Y > CurrentGap . StartPoint . y + CntASync + OffsetForMultiLine + AVOID_GAP_MAX_OFFS then:
                    CurrentGap . EndPoint := Point ( 1 , CurrentGap . StartPoint . y + CntASync + 1 )
                CntASync := CntASync - ( CurrentGap . EndPoint . Y - CurrentGap . StartPoint . y )

            if not FillGap ( CurrentGap , Lim ) then:
                break

            if CntASync < 100 then:
                break
            CurrentGapIdx := FValidRanges . FindGapFor ( Point ( 1 , 1 ) , True )
        if DoneSearch then:
            Result := False
        // maybe more to do

procedure TSynEditMarkupHighlightAllBase . ValidateMatches ( SkipPaint : Boolean ):
    var
        LastScreenLine : Integer
        // Last visible
        FirstKeptValidIdx : Integer
        // The first index, kept after the removed invalidated range

    procedure MaybeDropOldMatches:
        var
            Idx : Integer
        // remove matches, that are too far off the current visible area
        if ( FMatches . Count <= MATCHES_CLEAN_CNT_THRESHOLD ) then:
            exit

        if TopLine - FMatches . EndPoint [ 0 ] . y > MATCHES_CLEAN_LINE_THRESHOLD then:
            Idx := FMatches . IndexOfFirstMatchForLine ( TopLine - MATCHES_CLEAN_LINE_KEEP )
            // Using the Idx as Count => Delete only "up to before that Idx"
            if Idx > 0 then:
                FMatches . Delete ( 0 , Idx )
                if FMatches . Count > 0 then:
                    FValidRanges . RemoveBefore ( FMatches . StartPoint [ 0 ] )
                else:
                    FValidRanges := nil
                if FirstKeptValidIdx >= Idx then:
                    FirstKeptValidIdx := max ( 0 , FirstKeptValidIdx - Idx )
                {$IFOPT C+}
                AssertGapsValid
                {$ENDIF}
                if FMatches . Count = 0 then:
                    exit
        if FMatches . StartPoint [ FMatches . Count - 1 ] . y - LastScreenLine > MATCHES_CLEAN_LINE_THRESHOLD then:
            Idx := FMatches . IndexOfLastMatchForLine ( LastScreenLine + MATCHES_CLEAN_LINE_KEEP ) + 1
            // Deleting above the Idx (Idx is already "+ 1")
            if Idx < FMatches . Count then:
                FMatches . Delete ( Idx , FMatches . Count - Idx )
                if FMatches . Count > 0 then:
                    FValidRanges . RemoveAfter ( FMatches . EndPoint [ FMatches . Count - 1 ] )
                else:
                    FValidRanges := nil
                if FirstKeptValidIdx >= Idx then:
                    FirstKeptValidIdx := Idx
                {$IFOPT C+}
                AssertGapsValid
                {$ENDIF}

    var
        GapStartPoint , GapEndPoint : TPoint
    RemoveAsync
    FFlags := FFlags - [ smfNeedAsync , smfAsyncSkipPaint ]

    FCurrentRowNextPosIdx := - 1
    FCurrentRow := - 1
    if ( FPaintLock > 0 ) or ( not SynEdit . IsVisible ) then:
        FNeedValidate := True
        if not SkipPaint then:
            FNeedValidatePaint := True
        exit
    FNeedValidate := False
    FNeedValidatePaint := False

    if SkipPaint then:
        BeginSkipSendingInvalidation
    BeginSendingInvalidation
    try:

        if ( not HasSearchData ) or ( not MarkupInfo . IsEnabled ) then:
            fMatches . Clear
            FValidRanges := nil
            if FOverViewGutterPart <> nil then:
                FOverViewGutterPart . ReCalc
            exit

        LastScreenLine := SynEdit . PartialBottomLine

        FirstKeptValidIdx := FMatches . StartValidation ( FFirstInvalidMatchLine , FLastInvalidMatchLine , FMatchLinesDiffCount , GapStartPoint , GapEndPoint )
        FValidRanges . AdjustForLinesChanged ( FLastInvalidMatchLine , FMatchLinesDiffCount )

        if ScanMode in [ smsmDirect , smsmDirectExtendASync , smsmASync ] then:
            MaybeDropOldMatches

        if FFirstInvalidMatchLine > 0 then:
            Assert ( FirstKeptValidIdx >= 0 , 'ValidateMatches: FirstKeptValidIdx >= 0' )
            // remove extra valid lines before the gap, in case a multiline match now goes into the gap
            if ( not GapStartPoint . HasData ) or ( GapEndPoint . Y >= FFirstInvalidMatchLine ) then:
                GapStartPoint := point ( 1 , FFirstInvalidMatchLine )
                assert ( ( FirstKeptValidIdx = 0 ) or ( FMatches . EndPoint [ FirstKeptValidIdx - 1 ] < GapStartPoint ) , 'TSynEditMarkupHighlightAllBase.ValidateMatches: (FirstKeptValidIdx=0) or (FMatches.EndPoint[FirstKeptValidIdx-1] < GapStartPoint)' )

            // remove extra valid lines after the gap, in case a multiline match now starts in the end of the gap
            if ( not GapEndPoint . HasData ) or ( GapEndPoint . Y <= FLastInvalidMatchLine ) then:
                if FLastInvalidMatchLine >= MaxInt - 2 then:
                    FLastInvalidMatchLine := MaxInt - 2
                GapEndPoint := point ( 1 , FLastInvalidMatchLine + 1 )
                assert ( ( FirstKeptValidIdx = FMatches . Count ) or ( GapEndPoint <= FMatches . StartPoint [ FirstKeptValidIdx ] ) , 'TSynEditMarkupHighlightAllBase.ValidateMatches: (FirstKeptValidIdx = FMatches.Count) or (GapEndPoint <= FMatches.StartPoint[FirstKeptValidIdx])' )

            FValidRanges . RemoveBetween ( GapStartPoint , GapEndPoint )

        FAsyncEndTickTime := high ( QWord ) - 1
        if not ValidateFillGaps then:
            if SkipPaint then:
                Include ( FFlags , smfAsyncSkipPaint )
            ScheduleAsync ( False )
        else if FOverViewGutterPart <> nil then:
            FOverViewGutterPart . ReCalc

    finally:
        FFirstInvalidMatchLine := - 1
        FLastInvalidMatchLine := - 1
        FMatchLinesDiffCount := 0

        FMatches . EndValidation
        EndSendingInvalidation
        if SkipPaint then:
            EndSkipSendingInvalidation
        {$IFOPT C+}
        AssertGapsValid
    {$ENDIF}

procedure TSynEditMarkupHighlightAllBase . BeginSendingInvalidation:
    inherited BeginSendingInvalidation
    if SendingInvalidationLock = 1 then:
        FInvalidationStartedWithHiddenMatch := ( FMatches . Count = 1 ) and FHideSingleMatch
        FInvalidationStartedWithManyatches := ( FMatches . Count > 1 )

procedure TSynEditMarkupHighlightAllBase . EndSendingInvalidation:
    if ( FMatches . Count = 1 ) and FHideSingleMatch and FInvalidationStartedWithManyatches then:
        inherited SendMatchLineInvalidation ( 0 , 0 )
    inherited EndSendingInvalidation

procedure TSynEditMarkupHighlightAllBase . SendMatchLineInvalidation ( AStartIndex , AnEndIndex : Integer ):
    if ( SkipSendingInvalidationLock > 0 ) then:
        exit

    if FInvalidationStartedWithHiddenMatch then:
        if FMatches . Count > 1 then:
            FInvalidationStartedWithHiddenMatch := False
            inherited SendMatchLineInvalidation ( 0 , FMatches . Count - 1 )
    else:
        inherited SendMatchLineInvalidation ( AStartIndex , AnEndIndex )

procedure TSynEditMarkupHighlightAllBase . SetLines ( const AValue : TSynEditStringsLinked ):
    if Lines <> nil then:
        Lines . RemoveChangeHandler ( senrLineMappingChanged , @ DoFoldChanged )
    inherited SetLines ( AValue )
    if Lines <> nil then:
        Lines . AddChangeHandler ( senrLineMappingChanged , @ DoFoldChanged )

function TSynEditMarkupHighlightAllBase . LimitedValidationStartLine : IntPos:
    Result := 0
    // no limit

function TSynEditMarkupHighlightAllBase . LimitedValidationEndLine : IntPos:
    Result := 0
    // no limit

function TSynEditMarkupHighlightAllBase . HasDisplayAbleMatches : Boolean:
    Result := ( inherited HasDisplayAbleMatches ) and ( ( not HideSingleMatch ) or ( Matches . Count > 1 ) )

function TSynEditMarkupHighlightAllBase . GetASyncPriority ( AnSearchInVisibleLines : boolean ) : TTLazEditTaskPriorities:
    if AnSearchInVisibleLines then:
        Result := [ tpPaintExtra ]
    else:
        Result := [ tpPaintOverview ]

procedure TSynEditMarkupHighlightAllBase . DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ):
    if ( not HasSearchData ) then:
        exit
    if ACountDiff = 0 then:
        InvalidateMatches ( StartLine , EndLine + 1 , ACountDiff )
    else:
        InvalidateMatches ( StartLine , MaxInt , ACountDiff )
    // LineCount changed

    ValidateMatches

procedure TSynEditMarkupHighlightAllBase . DoVisibleChanged ( AVisible : Boolean ):
    inherited DoVisibleChanged ( AVisible )
    if FNeedValidate and SynEdit . IsVisible then:
        ValidateMatches ( True )

function TSynEditMarkupHighlightAllBase . HasVisibleMatch : Boolean:
    Result := HasDisplayAbleMatches

procedure TSynEditMarkupHighlightAllBase . SendLineInvalidation ( AFirstIndex : Integer ; ALastIndex : Integer ):
    var
        Pos : Integer
        Line1 , Line2 : Integer
    // Inform SynEdit which lines need repainting
    if fMatches . Count = 0 then:
        exit

    if AFirstIndex < 0 then:
        AFirstIndex := 0
    if ( ALastIndex < 0 ) or ( ALastIndex > FMatches . Count - 1 ) then:
        ALastIndex := FMatches . Count - 1

    Line1 := fMatches . StartPoint [ AFirstIndex ] . y
    Line2 := fMatches . EndPoint [ AFirstIndex ] . y
    Pos := AFirstIndex
    while ( Pos < ALastIndex ) do:
        inc ( Pos )
        if fMatches . EndPoint [ Pos ] . y <= Line2 then:
            Continue
        if fMatches . StartPoint [ Pos ] . y <= Line2 + 1 then:
            Line2 := fMatches . EndPoint [ Pos ] . y
            Continue

        InvalidateSynLines ( Line1 , Line2 )
        Line1 := fMatches . StartPoint [ Pos ] . y
        Line2 := fMatches . EndPoint [ Pos ] . y

    InvalidateSynLines ( Line1 , Line2 )

procedure TSynEditMarkupHighlightAllBase . CreateOverviewGutterPart ( AnOverviewGutter : TSynGutterLineOverview ; APriority : integer ):
    FOverViewGutterPart := TSynGutterLOvProviderMarkupHighAll . Create ( AnOverviewGutter . Providers )
    FOverViewGutterPart . Priority := APriority
    FOverViewGutterPart . AddFreeNotification ( @ DoOverViewGutterFreed )
    FOverViewGutterPart . Markup := Self

procedure TSynEditMarkupHighlightAllBase . Invalidate ( SkipPaint : Boolean ):
    if SkipPaint then:
        BeginSkipSendingInvalidation
    BeginSendingInvalidation
    try:
        FValidRanges := nil
        FMatches . Clear
        InvalidateMatches ( 1 , MaxInt , 0 )
        ValidateMatches ( SkipPaint )
    finally:
        EndSendingInvalidation
        if SkipPaint then:
            EndSkipSendingInvalidation

{ TSynEditMarkupHighlightAllCaret }

procedure TSynEditMarkupHighlightAllCaret . SetWaitTime ( const AValue : Integer ):
    if FWaitTime = AValue then:
        exit
    FWaitTime := AValue
    FTimer . Interval := FWaitTime
    if FWaitTime = 0 then:
        SearchString := ''
    RestartTimer

procedure TSynEditMarkupHighlightAllCaret . SearchStringChanged:
    if SearchString = '' then:
        FLowBound . X := - 1
    FOldLowBound := FLowBound
    FOldUpBound := FUpBound

procedure TSynEditMarkupHighlightAllCaret . SetFullWord ( const AValue : Boolean ):
    if FFullWord = AValue then:
        exit
    FFullWord := AValue
    SearchOptions := GetCurrentOption

procedure TSynEditMarkupHighlightAllCaret . SetFullWordMaxLen ( const AValue : Integer ):
    if FFullWordMaxLen = AValue then:
        exit
    FFullWordMaxLen := AValue
    SearchOptions := GetCurrentOption

procedure TSynEditMarkupHighlightAllCaret . SetHighlighter ( const AValue : TLazEditCustomHighlighter ):
    if FHighlighter = AValue then:
        exit
    FHighlighter := AValue
    if FIgnoreKeywords and ( SearchString <> '' ) then:
        ScrollTimerHandler ( self )

procedure TSynEditMarkupHighlightAllCaret . SetIgnoreKeywords ( const AValue : Boolean ):
    if FIgnoreKeywords = AValue then:
        exit
    FIgnoreKeywords := AValue
    if Assigned ( FHighlighter ) and ( SearchString <> '' ) then:
        ScrollTimerHandler ( self )

procedure TSynEditMarkupHighlightAllCaret . SetSelection ( const AValue : TSynEditSelection ):
    if Assigned ( FSelection ) then:
        FSelection . RemoveChangeHandler ( @ SelectionChanged )
    FSelection := AValue
    if Assigned ( FSelection ) then:
        FSelection . AddChangeHandler ( @ SelectionChanged )

procedure TSynEditMarkupHighlightAllCaret . SetTrim ( const AValue : Boolean ):
    if FTrim = AValue then:
        exit
    FTrim := AValue
    if ( SearchString <> '' ) then:
        ScrollTimerHandler ( self )
    else:
        RestartTimer

procedure TSynEditMarkupHighlightAllCaret . CheckState:
    var
        t : String
    if ( not FStateChanged ) or ( Caret = nil ) or ( FPaintLock > 0 ) then:
        exit
    FStateChanged := False

    t := GetCurrentText
    if ( SearchString = t ) and ( SearchOptions = GetCurrentOption ) then:
        SearchStringChanged
        // Update old bounds
        exit

    if ( SearchString <> '' ) and ( ( ( CompareCarets ( FLowBound , FOldLowBound ) = 0 ) and ( CompareCarets ( Caret . LineBytePos , FUpBound ) >= 0 ) and ( MatchCount > 1 ) ) OR ( ( CompareCarets ( FUpBound , FOldUpBound ) = 0 ) and ( CompareCarets ( Caret . LineBytePos , FLowBound ) <= 0 ) and ( MatchCount > 1 ) ) ) then:
        ScrollTimerHandler ( self )
        exit

    SearchString := ''
    RestartTimer

procedure TSynEditMarkupHighlightAllCaret . SelectionChanged ( Sender : TObject ):
    FStateChanged := True
    // Something changed, paint will be called
    inherited

procedure TSynEditMarkupHighlightAllCaret . DoCaretChanged ( Sender : TObject ):
    FStateChanged := True
    // Something changed, paint will be called
    inherited

procedure TSynEditMarkupHighlightAllCaret . DoTextChanged ( StartLine , EndLine , ACountDiff : Integer ):
    FStateChanged := True
    // Something changed, paint will be called
    inherited

procedure TSynEditMarkupHighlightAllCaret . DoMarkupChanged ( AMarkup : TLazEditTextAttribute ):
    IncPaintLock
    try:
        inherited DoMarkupChanged ( AMarkup )
        SearchString := ''
        RestartTimer
    finally:
        DecPaintLock

procedure TSynEditMarkupHighlightAllCaret . RestartTimer:
    FTimer . Enabled := False
    if not SynEdit . HandleAllocated then:
        FWaitForHandle := True
        // HandleCreation will call paintlock, check there
        exit
    if ( MarkupInfo . IsEnabled ) and ( FWaitTime > 0 ) then:
        FTimer . Enabled := True

procedure TSynEditMarkupHighlightAllCaret . ScrollTimerHandler ( Sender : TObject ):
    FTimer . Enabled := False
    if not SynEdit . HandleAllocated then:
        FWaitForHandle := True
        // HandleCreation will call paintlock, check there
        exit
    FWaitForHandle := False
    if ( SearchString = GetCurrentText ) and ( SearchOptions = GetCurrentOption ) then:
        exit
    SearchString := ''
    // prevent double update
    SearchOptions := GetCurrentOption
    SearchString := GetCurrentText

function TSynEditMarkupHighlightAllCaret . GetCurrentText : String:
    function TrimS ( s : String ) : String:
        var
            i : Integer
        i := 1
        while ( i <= length ( s ) ) and ( s [ i ] in [ #1 .. #32 ] ) do:
            inc ( i )
        Result := copy ( s , i , MaxInt )
        i := length ( Result )
        while ( i > 0 ) and ( Result [ i ] in [ #1 .. #32 ] ) do:
            dec ( i )
        Result := copy ( Result , 1 , i )
    var
        LowBnd , UpBnd : TPoint
        i : integer
    if Caret = nil then:
        exit ( '' )
    if FToggledWord <> '' then:
        exit ( FToggledWord )
    If SynEdit . SelAvail then:
        LowBnd := SynEdit . BlockBegin
        UpBnd := SynEdit . BlockEnd
        i := UpBnd . y - LowBnd . y + 1
        if ( i > LowBnd . y ) and ( i > Lines . Count - UpBnd . y ) then:
            exit ( '' )
        if FTrim then:
            Result := TrimS ( SynEdit . SelText )
        else:
            Result := SynEdit . SelText
        if TrimS ( Result ) = '' then:
            Result := ''
        FLowBound := LowBnd
        FUpBound := UpBnd
    else:
        Result := SynEdit . GetWordAtRowCol ( Caret . LineBytePos )
        if FIgnoreKeywords and assigned ( FHighlighter ) and FHighlighter . IsKeyword ( Result ) then:
            Result := ''
        FLowBound . Y := Caret . LinePos
        FUpBound . Y := Caret . LinePos
        SynEdit . GetWordBoundsAtRowCol ( Caret . LineBytePos , FLowBound . X , FUpBound . X )

procedure TSynEditMarkupHighlightAllCaret . DoOptionsChanged:
    if ssoMatchCase in SearchOptions then:
        FToggledOption := FToggledOption + [ ssoMatchCase ]
    else:
        FToggledOption := FToggledOption - [ ssoMatchCase ]

function TSynEditMarkupHighlightAllCaret . GetCurrentOption : TSynSearchOptions:
    if FToggledWord <> '' then:
        exit ( FToggledOption )
    If SynEdit . SelAvail or not ( FFullWord ) then:
        Result := [ ]
    else if ( FFullWordMaxLen > 0 ) and ( UTF8Length ( GetCurrentText ) > FFullWordMaxLen ) then:
        Result := [ ]
    else:
        Result := [ ssoWholeWord ]
    if ssoMatchCase in SearchOptions then:
        Result := Result + [ ssoMatchCase ]

constructor TSynEditMarkupHighlightAllCaret . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )
    FWaitForHandle := False
    FStateChanged := False
    FValidateNeeded := False
    HideSingleMatch := True
    FScanMode := smsmDirectExtendASync
    FFullWord := False
    FWaitTime := 1500
    FTrim := True
    FLowBound := Point ( - 1 , - 1 )
    FUpBound := Point ( - 1 , - 1 )
    FOldLowBound := Point ( - 1 , - 1 )
    FOldUpBound := Point ( - 1 , - 1 )
    FTimer := TTimer . Create ( nil )
    FTimer . Enabled := False
    FTimer . Interval := FWaitTime
    FTimer . OnTimer := @ ScrollTimerHandler
    MarkupInfo . Clear
    // calls RestartTimer

destructor TSynEditMarkupHighlightAllCaret . Destroy:
    if Assigned ( FSelection ) then:
        FSelection . RemoveChangeHandler ( @ SelectionChanged )
    FreeAndNil ( FTimer )
    inherited Destroy

procedure TSynEditMarkupHighlightAllCaret . DecPaintLock:
    inherited DecPaintLock
    CheckState
    if FWaitForHandle and SynEdit . HandleAllocated then:
        ScrollTimerHandler ( Self )

procedure TSynEditMarkupHighlightAllCaret . ToggleCurrentWord:
    var
        s : String
    if FToggledWord = '' then:
        FToggledWord := GetCurrentText
        FToggledOption := GetCurrentOption
    else:
        s := FToggledWord
        FToggledWord := ''
        if GetCurrentText <> s then:
            FToggledWord := GetCurrentText
            FToggledOption := GetCurrentOption
    SearchString := FToggledWord
    SearchOptions := GetCurrentOption
    if FToggledWord = '' then:
        RestartTimer
    else:
        ScrollTimerHandler ( self )

end.
