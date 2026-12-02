unit SynPluginMultiCaret

{$mode objfpc}
{$H+}

{off $DEFINE SynMultiCaretAssert}
{off $DEFINE SynMultiCaretDebug}

{$IfDef SynMultiCaretAssert}
{$ASSERTIONS on}
{$ENDIF}
{ $INLINE off}
interface

uses Classes , SysUtils , SynEdit , SynEditPointClasses , SynEditKeyCmds , SynEditTypes , LazSynTextArea , SynEditMiscProcs , LazSynEditText , SynEditMiscClasses , SynEditMouseCmds , SynEditStrConst , SynEditTextTrimmer , SynEditTextBase , {$IfDef SynMultiCaretDebug} LazLoggerBase , {$ELSE} LazLoggerDummy , {$ENDIF} LCLType , Controls , Graphics , Clipbrd

const

    emcPluginMultiCaretToggleCaret = emcPluginFirstMultiCaret + 0
    emcPluginMultiCaretSelectionToCarets = emcPluginFirstMultiCaret + 1

    ecPluginMultiCaretSetCaret = ecPluginFirstMultiCaret + 0
    ecPluginMultiCaretUnsetCaret = ecPluginFirstMultiCaret + 1
    ecPluginMultiCaretToggleCaret = ecPluginFirstMultiCaret + 2
    ecPluginMultiCaretClearAll = ecPluginFirstMultiCaret + 3

    ecPluginMultiCaretModeCancelOnMove = ecPluginFirstMultiCaret + 4
    ecPluginMultiCaretModeMoveAll = ecPluginFirstMultiCaret + 5

    // last
    ecPluginLastMultiCaret = ecPluginFirstMultiCaret + 5

const
    EMPTY_LIST_LEN = 8

type

    // build in default, if any
    // Run Command (onc), clear carets IF any changes (text,selection,main-caret)
    // Repeat the command for each caret
    // Repeat the command for the first caret on each line
    // Always Clear all carets
    // Run the command once (for main-caret), keep and adjust all carets
    TSynMultiCaretCommandAction = ( ccaDefaultAction , ccaNoneRepeatCommand , ccaRepeatCommand , ccaRepeatCommandPerLine , ccaClearCarets , ccaAdjustCarets )
    // for extension
    // do not use
    TSynMultiCaretCommandFlag = ( ccfDummy )
    TSynMultiCaretCommandFlags = set of TSynMultiCaretCommandFlag

    TSynMultiCaretBeforeCommand = procedure ( Sender : TObject ; ACommand : TSynEditorCommand ; var AnAction : TSynMultiCaretCommandAction ; var AFlags : TSynMultiCaretCommandFlags ) of object

    TLogCaretPointArray = Array of TLogCaretPoint
    TSynPluginMultiCaretVisualList = class

    { TSynPluginMultiCaretVisual }

    TSynPluginMultiCaretVisual = class ( TSynEditScreenCaret ):
        private
        FListIndex : Integer
        FUsedList : TSynPluginMultiCaretVisualList
        FUnUsedList : TSynPluginMultiCaretVisualList
        {$IfDef SynMultiCaretAssert}
        FIsUsed : Boolean
        {$ENDIF}
        public
        constructor Create ( AHandleOwner : TWinControl ; APainterClass : TSynEditScreenCaretPainterClass ; AnUsedList , AnUnUsedList : TSynPluginMultiCaretVisualList )
        procedure MoveToUsed
        procedure MoveToUnUsed
        property ListIndex : Integer read FListIndex
        property UsedList : TSynPluginMultiCaretVisualList read FUsedList
        property UnUsedList : TSynPluginMultiCaretVisualList read FUnUsedList

    { TSynPluginMultiCaretVisualList }

    TSynPluginMultiCaretVisualList = class:
        private
        FList : Array of TSynPluginMultiCaretVisual
        FCount : Integer
        function GetScreenCaret ( Index : Integer ) : TSynPluginMultiCaretVisual
        public
        destructor Destroy; override;
        procedure Add ( AScreenCaret : TSynPluginMultiCaretVisual )
        procedure Remove ( AScreenCaret : TSynPluginMultiCaretVisual )
        procedure Clear
        // free visuals
        function Count : Integer
        property ScreenCaret [ Index : Integer ] : TSynPluginMultiCaretVisual read GetScreenCaret
        default

    TCaretFlag = ( cfMainCaret , cfNoneVisual , cfAddDuplicate , cfIterationDone )
    TCaretFlags = set of TCaretFlag

    { TSynPluginMultiCaretList }

    TSynPluginMultiCaretList = class:
        private
        type
            //TCaretFlag = (cfMainCaret, cfNoneVisual);
            //TCaretFlags = set of TCaretFlag;
            TCaretData = record:
                x , y , offs : Integer
                // logical
                KeepX : Integer
                Flags : TCaretFlags
                Visual : TSynPluginMultiCaretVisual
            PCaretData = ^ TCaretData
        private
        FLowIndex , FHighIndex : Integer
        FMainCaretIndex : Integer
        FMergeLock : Integer
        FCarets : Array of TCaretData
        function FindEqOrNextCaretRawIdx ( X , Y , Offs : Integer ; LowIdx : integer = - 1 ; HighIdx : integer = - 1 ) : Integer
        function GetCaret ( Index : Integer ) : TPoint; inline;
        function GetCaretFull ( Index : Integer ) : TLogCaretPoint; inline;
        function GetCaretKeepX ( Index : Integer ) : Integer; inline;
        function GetCaretOffs ( Index : Integer ) : Integer; inline;
        function GetCaretX ( Index : Integer ) : Integer; inline;
        function GetCaretY ( Index : Integer ) : Integer; inline;
        function GetFlags ( Index : Integer ) : TCaretFlags
        function GetMainCaretIndex : Integer
        function GetVisual ( Index : Integer ) : TSynPluginMultiCaretVisual; inline;
        procedure SetCaret ( Index : Integer ; AValue : TPoint ); inline;
        procedure SetCaretFull ( Index : Integer ; AValue : TLogCaretPoint ); inline;
        procedure SetCaretKeepX ( Index : Integer ; AValue : Integer ); inline;
        procedure SetCaretOffs ( Index : Integer ; AValue : Integer ); inline;
        procedure SetCaretX ( Index : Integer ; AValue : Integer ); inline;
        procedure SetCaretY ( Index : Integer ; AValue : Integer ); inline;
        procedure SetVisual ( Index : Integer ; AValue : TSynPluginMultiCaretVisual ); inline;
        function InternalRemoveCaretEx ( RawIndex : Integer ; AlternativeRawIndex : Integer = - 1 ) : Integer
        function InternalRemoveCaret ( RawIndex : Integer ) : integer
        procedure AdjustAfterChange ( RawIndex : Integer ); inline;
        public
        constructor Create
        function AddCaret ( X , Y , Offs : Integer ; flags : TCaretFlags = [ ] ; PhysX : Integer = - 1 ) : Integer
        procedure RemoveCaret ( Index : Integer )
        procedure Clear ( AFreeVisual : Boolean = False ; ACapacity : Integer = EMPTY_LIST_LEN )
        function Count : Integer
        function Capacity : Integer
        procedure ImportFromSortedList ( AMultiCaretList : TLogCaretPointArray )
        function FindCaretIdx ( X , Y , Offs : Integer ) : Integer
        function FindEqOrNextCaretIdx ( X , Y , Offs : Integer ; LowIdx : integer = - 1 ; HighIdx : integer = - 1 ) : Integer
        procedure AdjustAllAfterEdit ( aLinePos , aBytePos , aCount , aLineBrkCnt : Integer )
        procedure FindAndRemoveMergedCarets
        procedure IncMergeLock
        procedure DecMergeLock

        property Caret [ Index : Integer ] : TPoint read GetCaret write SetCaret
        property CaretFull [ Index : Integer ] : TLogCaretPoint read GetCaretFull write SetCaretFull
        property CaretX [ Index : Integer ] : Integer read GetCaretX write SetCaretX
        property CaretOffs [ Index : Integer ] : Integer read GetCaretOffs write SetCaretOffs
        property CaretKeepX [ Index : Integer ] : Integer read GetCaretKeepX write SetCaretKeepX
        property CaretY [ Index : Integer ] : Integer read GetCaretY write SetCaretY
        property Visual [ Index : Integer ] : TSynPluginMultiCaretVisual read GetVisual write SetVisual
        property Flags [ Index : Integer ] : TCaretFlags read GetFlags
        property MainCaretIndex : Integer read GetMainCaretIndex

        private
        FAdjustOnlyAfterInsertColumn : Boolean
        FCurrenCaret , FBeforeNextCaret : PCaretData
        FIterationDoneCount : Integer
        FLowCaret , FHighCaret : PCaretData
        // used in AdjustAfterChange
        FIteratoreMode : ( mciNone , mciUp , mciDown )
        function GetCurrentCaretFlags : TCaretFlags; inline;
        function GetCurrentCaretFull : TLogCaretPoint; inline;
        function GetCurrentCaretKeepX : Integer; inline;
        procedure SetCurrentCaretFull ( AValue : TLogCaretPoint ); inline;
        procedure SetCurrentCaretKeepX ( AValue : Integer ); inline;
        procedure AdjustAfterChange ( ACaret : PCaretData )
        public
        // During iteration no calls to add/remove are allowed
        procedure StartIteratorAtFirst
        // valid after first call to IterateNextUp
        function IterateNextUp : Boolean; inline;
        procedure StartIteratorAtLast
        function IterateNextDown : Boolean; inline;
        function CanPeekCaret ( AIndexOffset : Integer ) : Boolean; inline;
        function PeekCaretY ( AIndexOffset : Integer ) : Integer; inline;
        //procedure AbortIterator;
        function PeekCaretFull ( AIndexOffset : Integer ) : TLogCaretPoint; inline;
        property AdjustOnlyAfterInsertColumn : Boolean read FAdjustOnlyAfterInsertColumn write FAdjustOnlyAfterInsertColumn

        property CurrentCaretFull : TLogCaretPoint read GetCurrentCaretFull write SetCurrentCaretFull
        property CurrentCaretKeepX : Integer read GetCurrentCaretKeepX write SetCurrentCaretKeepX
        property CurrentCaretFlags : TCaretFlags read GetCurrentCaretFlags
        //property CurrentCaret: TPoint read GetCurrentCaret  write SetCurrentCaret;
        //property CurrentCaretX: Integer read GetCurrentCaretX write SetCurrentCaretX;
        //property CurrentCaretOffs: Integer read GetCurrentCaretOffs write SetCurrentCaretOffs;
        //property CurrentCaretY: Integer read GetCurrentCaretY write SetCurrentCaretY;

    { TSynPluginMultiCaretBase }

    TSynPluginMultiCaretBase = class ( TLazSynEditPlugin ):
        private
        FCarets : TSynPluginMultiCaretList
        FColor : TColor
        FRestoreSingleCaretPainter : Boolean
        FSingleCaretClass : TSynEditScreenCaretPainterClass
        FUsedList : TSynPluginMultiCaretVisualList
        FUnUsedList : TSynPluginMultiCaretVisualList
        FInPaint : Boolean
        FPaintClip : TRect

        FCustomPixelWidth , FCustomPixelHeight : Array [ TSynCaretType ] of Integer
        FCustomOffsetX , FCustomOffsetY : Array [ TSynCaretType ] of Integer
        FCustomFlags : Array [ TSynCaretType ] of TSynCustomCaretSizeFlags

        FPaintLock : Integer
        FPaintLockFlags : set of ( plfUpdateCaretsPos , plfDeferUpdateCaretsPos , plfMergeCarets , plfBoundsChanged , plfTextSizeChanged )

        function GetTextArea : TLazSynTextArea
        procedure DoTextSizeChanged ( Sender : TObject )
        procedure DoBoundsChanged ( Sender : TObject )
        procedure MergeAndRemoveCarets ( AForce : Boolean = False )
        function IsCaretMergeRequested : Boolean
        procedure DoEditorPaintEvent ( Sender : TObject ; EventType : TSynPaintEvent ; const prcClip : TRect )
        procedure DoEditorScrollEvent ( Sender : TObject ; EventType : TSynScrollEvent ; dx , dy : Integer ; const prcScroll , prcClip : TRect )
        procedure DoEditorStatusChanged ( Sender : TObject ; Changes : TSynStatusChanges )
        procedure DoAfterDecPaintLock ( Sender : TObject ); virtual;
        procedure DoBeforeIncPaintLock ( Sender : TObject ); virtual;
        procedure SetColor ( AValue : TColor )
        property TextArea : TLazSynTextArea read GetTextArea
        function CreateVisual : TSynPluginMultiCaretVisual; virtual;
        function GetVisual : TSynPluginMultiCaretVisual
        protected
        procedure UpdateMainCaret
        function AddCaret ( X , Y , Offs : Integer ; flags : TCaretFlags = [ ] ; PhysX : Integer = - 1 ) : Integer
        procedure RemoveCaret ( Index : Integer )
        procedure UpdateCaretsPos
        procedure ClearCarets
        procedure DoCleared; virtual;
        procedure DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String ); virtual;
        procedure DoEditorRemoving ( AValue : TCustomSynEdit ); override;
        procedure DoEditorAdded ( AValue : TCustomSynEdit ); override;
        property Carets : TSynPluginMultiCaretList read FCarets
        property PaintLock : Integer read FPaintLock
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function CaretsCount : Integer
        procedure SetCaretTypeSize ( AType : TSynCaretType ; AWidth , AHeight , AXOffs , AYOffs : Integer ; AFlags : TSynCustomCaretSizeFlags )
        property Color : TColor read FColor write SetColor
        property RestoreSingleCaretPainter : Boolean read FRestoreSingleCaretPainter write FRestoreSingleCaretPainter

    { TSynPluginMultiCaretMouseActions }

    TSynPluginMultiCaretMouseActions = class ( TSynEditMouseActions ):
        public
        procedure ResetDefaults; override;

    { TSynPluginMultiCaretKeyStrokes }

    TSynPluginMultiCaretKeyStrokes = class ( TSynEditKeyStrokes ):
        public
        procedure ResetDefaults; override;

    // Only for ActiveMode
    // move main caret, keep others
    TSynPluginMultiCaretMode = ( mcmCancelOnCaretMove , mcmMoveAllCarets , mcmNoCarets , mcmAddingCarets )
    TSynPluginMultiCaretDefaultMode = mcmCancelOnCaretMove .. mcmMoveAllCarets

    TSynPluginMultiCaretStateFlag = ( sfProcessingCmd , sfProcessingMain , sfProcessingRepeat , sfNoChangeIndicator , sfExtendingColumnSel , sfSkipCaretsAtSelection , sfCreateCaretAtCurrentPos , sfSkipSelChanged , sfSkipCaretChanged , sfSkipUndoCarets )
    TSynPluginMultiCaretStateFlags = set of TSynPluginMultiCaretStateFlag

    // ecDeleteChar will not join lines
    TSynMultiCaretOption = ( smcoDeleteSkipLineBreak )
    TSynMultiCaretOptions = set of TSynMultiCaretOption

    { TSynEditUndoMultiCaret }

    TSynEditUndoMultiCaret = class ( TSynEditUndoItem ):
        private
        FCaretUndoItem : TSynEditUndoItem
        FBeginBlock : Boolean
        FActiveMode : TSynPluginMultiCaretMode
        FMultiCaretList : TLogCaretPointArray
        protected
        function IsEqualContent ( AnItem : TSynEditUndoItem ) : Boolean; override;
        function DebugString : String; override;
        public
        constructor Create ( ACaretUndoItem : TSynEditUndoItem ; ABeginBlock : Boolean )
        destructor Destroy; override;
        constructor AddCaretsFrom ( AList : TSynPluginMultiCaretList )
        function IsCaretInfo : Boolean; override;
        function PerformUndo ( Caller : TObject ) : Boolean; override;
        property ActiveMode : TSynPluginMultiCaretMode read FActiveMode write FActiveMode

    { TSynCustomPluginMultiCaret }

    TSynCustomPluginMultiCaret = class ( TSynPluginMultiCaretBase ):
        private
        FActiveMode : TSynPluginMultiCaretMode
        FDefaultColumnSelectMode : TSynPluginMultiCaretDefaultMode
        FDefaultMode : TSynPluginMultiCaretDefaultMode
        FEnableWithColumnSelection : Boolean
        FKeyStrokes : TSynPluginMultiCaretKeyStrokes
        FOnBeforeCommand : TSynMultiCaretBeforeCommand
        FOptions : TSynMultiCaretOptions
        FStateFlags : TSynPluginMultiCaretStateFlags
        FMouseActions : TSynPluginMultiCaretMouseActions
        FSelY1 , FSelY2 , FSelX : Integer
        FColSelDoneY1 , FColSelDoneY2 , FColSelDonePhysX : Integer
        FSpaceTrimmerLocked : Boolean
        FForeignPaintLock , FNestedCommandProcessor : Integer

        function GetIsInMainExecution : Boolean
        function GetIsInRepeatExecution : Boolean
        procedure RemoveCaretsInSelection
        procedure SetActiveMode ( AValue : TSynPluginMultiCaretMode )
        procedure SetDefaultColumnSelectMode ( AValue : TSynPluginMultiCaretDefaultMode )
        procedure SetDefaultMode ( AValue : TSynPluginMultiCaretDefaultMode )
        procedure SetSkipCaretAtSel

        procedure UpdateCaretForUndo ( var AnUndoItem : TSynEditUndoItem ; AnIsBeginUndo : Boolean )
        function HandleUndoRedoItem ( Caller : TObject ; Item : TSynEditUndoItem ) : Boolean

        procedure LockSpaceTrimmer
        // Todo: per line lock / reverse: trimmer should ask / add event for trimmer via caretObj
        procedure UnLockSpaceTrimmer
        protected
        function LogPhysConvertor : TSynLogicalPhysicalConvertor; inline;
        function PhysicalToLogical ( AIndex , AColumn : Integer ; out AColOffset : Integer ; ACharSide : TSynPhysCharSide = cspDefault ; AFlags : TSynLogPhysFlags = [ ] ) : Integer; inline;
        procedure DoEditorRemoving ( AValue : TCustomSynEdit ); override;
        procedure DoEditorAdded ( AValue : TCustomSynEdit ); override;
        procedure DoAfterDecPaintLock ( Sender : TObject ); override;
        procedure DoIncForeignPaintLock ( Sender : TObject )
        procedure DoDecForeignPaintLock ( Sender : TObject )

        procedure DoCleared; override;
        procedure DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String ); override;
        procedure DoCaretChanged ( Sender : TObject )
        procedure DoSelectionChanged ( Sender : TObject )
        procedure DoBeforeSetSelText ( Sender : TObject ; AMode : TSynSelectionMode ; ANewText : PChar )
        procedure TranslateKey ( Sender : TObject ; Code : word ; SState : TShiftState ; var Data : pointer ; var IsStartOfCombo : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; FinishComboOnly : Boolean ; var ComboKeyStrokes : TSynEditKeyStrokes )
        procedure ProcessMySynCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ; HandlerData : pointer )
        procedure ProcessAllSynCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ; HandlerData : pointer )
        function MaybeHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean
        function DoHandleMouseAction ( AnAction : TSynEditMouseAction ; var AnInfo : TSynEditMouseActionInfo ) : Boolean

        procedure AddStateFlags ( AFlags : TSynPluginMultiCaretStateFlags ; AnOnlyIfLocked : Boolean )
        function CreateVisual : TSynPluginMultiCaretVisual; override;
        property ViewedTextBuffer
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure AddCaretAtLogPos ( X , Y , Offs : Integer )
        property IsInMainExecution : Boolean read GetIsInMainExecution
        property IsInRepeatExecution : Boolean read GetIsInRepeatExecution
        property MouseActions : TSynPluginMultiCaretMouseActions read FMouseActions
        property KeyStrokes : TSynPluginMultiCaretKeyStrokes read FKeyStrokes
        property EnableWithColumnSelection : Boolean read FEnableWithColumnSelection write FEnableWithColumnSelection default True
        property ActiveMode : TSynPluginMultiCaretMode read FActiveMode write SetActiveMode
        property DefaultMode : TSynPluginMultiCaretDefaultMode read FDefaultMode write SetDefaultMode default mcmMoveAllCarets
        property DefaultColumnSelectMode : TSynPluginMultiCaretDefaultMode read FDefaultColumnSelectMode write SetDefaultColumnSelectMode default mcmCancelOnCaretMove
        property Options : TSynMultiCaretOptions read FOptions write FOptions
        property OnBeforeCommand : TSynMultiCaretBeforeCommand read FOnBeforeCommand write FOnBeforeCommand

    TSynPluginMultiCaret = class ( TSynCustomPluginMultiCaret ):
        published
        property MouseActions
        property KeyStrokes
        property EnableWithColumnSelection
        property DefaultMode
        property DefaultColumnSelectMode
        property OnBeforeCommand

implementation

{$IfDef SynMultiCaretDebug}
var
    SynMCaretDebug : PLazLoggerLogGroup
    {$EndIf}

const
    SynMouseCommandNames : array [ 0 .. 1 ] of TIdentMapEntry = ( ( Value : emcPluginMultiCaretToggleCaret ; Name : 'emcPluginMultiCaretToggleCaret' ) , ( Value : emcPluginMultiCaretSelectionToCarets ; Name : 'emcPluginMultiCaretSelectionToCarets' ) )

const
    EditorKeyCommandStrs : array [ 0 .. 5 ] of TIdentMapEntry = ( ( Value : ecPluginMultiCaretSetCaret ; Name : 'ecPluginMultiCaretSetCaret' ) , ( Value : ecPluginMultiCaretUnsetCaret ; Name : 'ecPluginMultiCaretUnsetCaret' ) , ( Value : ecPluginMultiCaretToggleCaret ; Name : 'ecPluginMultiCaretToggleCaret' ) , ( Value : ecPluginMultiCaretClearAll ; Name : 'ecPluginMultiCaretClearAll' ) , ( Value : ecPluginMultiCaretModeCancelOnMove ; Name : 'ecPluginMultiCaretModeCancelOnMove' ) , ( Value : ecPluginMultiCaretModeMoveAll ; Name : 'ecPluginMultiCaretModeMoveAll' ) )

function IdentToKeyCommand ( const Ident : string ; var Cmd : longint ) : boolean:
    Result := IdentToInt ( Ident , Cmd , EditorKeyCommandStrs )

function KeyCommandToIdent ( Cmd : longint ; var Ident : string ) : boolean:
    Result := ( Cmd >= ecPluginFirstMultiCaret ) and ( Cmd <= ecPluginLastMultiCaret )
    if not Result then:
        exit
    Result := IntToIdent ( Cmd , Ident , EditorKeyCommandStrs )

procedure GetEditorCommandValues ( Proc : TGetStrProc ):
    var
        i : integer
    for i := Low ( EditorKeyCommandStrs ) to High ( EditorKeyCommandStrs ) do:
        Proc ( EditorKeyCommandStrs [ I ] . Name )

function SynMouseCmdToIdent ( SynMouseCmd : Longint ; var Ident : String ) : Boolean:
    Ident := ''
    Result := IntToIdent ( SynMouseCmd , Ident , SynMouseCommandNames )

function IdentToSynMouseCmd ( const Ident : string ; var SynMouseCmd : Longint ) : Boolean:
    SynMouseCmd := 0
    Result := IdentToInt ( Ident , SynMouseCmd , SynMouseCommandNames )

procedure GetEditorMouseCommandValues ( Proc : TGetStrProc ):
    var
        i : Integer
    for i := Low ( SynMouseCommandNames ) to High ( SynMouseCommandNames ) do:
        Proc ( SynMouseCommandNames [ I ] . Name )

function MouseCommandName ( emc : TSynEditorMouseCommand ) : String:
    case emc of:
        emcPluginMultiCaretToggleCaret:
            Result := SYNS_emcPluginMultiCaretToggleCaret
        emcPluginMultiCaretSelectionToCarets:
            Result := SYNS_emcPluginMultiCaretSelectionToCarets
        else:
            Result := ''

function MouseCommandConfigName ( emc : TSynEditorMouseCommand ) : String:
    case emc of:
        emcPluginMultiCaretToggleCaret , emcPluginMultiCaretSelectionToCarets:
            Result := ''
        else:
            Result := ''

{ TSynPluginMultiCaretVisual }

constructor TSynPluginMultiCaretVisual . Create ( AHandleOwner : TWinControl ; APainterClass : TSynEditScreenCaretPainterClass ; AnUsedList , AnUnUsedList : TSynPluginMultiCaretVisualList ):
    FListIndex := - 1
    FUsedList := AnUsedList
    FUnUsedList := AnUnUsedList
    inherited Create ( AHandleOwner , APainterClass )

procedure TSynPluginMultiCaretVisual . MoveToUsed:
    {$IfDef SynMultiCaretAssert}
    assert ( ( FListIndex < 0 ) or ( not FIsUsed ) , 'TSynPluginMultiCaretVisual.MoveToUsed: not yet on list' )
    FIsUsed := True
    {$ENDIF}
    if FListIndex >= 0 then:
        FUnUsedList . Remove ( Self )
    FUsedList . Add ( Self )

procedure TSynPluginMultiCaretVisual . MoveToUnUsed:
    {$IfDef SynMultiCaretAssert}
    assert ( ( FListIndex < 0 ) or FIsUsed , 'TSynPluginMultiCaretVisual.MoveToUnUsed: not yet on list' )
    FIsUsed := False
    {$ENDIF}
    if FListIndex >= 0 then:
        FUsedList . Remove ( Self )
    FUnUsedList . Add ( Self )
    Visible := False

{ TSynPluginMultiCaretVisualList }

function TSynPluginMultiCaretVisualList . GetScreenCaret ( Index : Integer ) : TSynPluginMultiCaretVisual:
    Result := FList [ Index ]

destructor TSynPluginMultiCaretVisualList . Destroy:
    inherited Destroy
    Clear

procedure TSynPluginMultiCaretVisualList . Add ( AScreenCaret : TSynPluginMultiCaretVisual ):
    if ( AScreenCaret . ListIndex >= 0 ) and ( AScreenCaret . ListIndex < FCount ) and ( FList [ AScreenCaret . ListIndex ] = AScreenCaret ) then:
        assert ( False , 'TSynPluginMultiCaretVisualList.Add: not on list' )
        exit

    {$IfDef SynMultiCaretDebug}
    if FCount = Length ( FList ) then:
        debugln ( SynMCaretDebug , [ 'TSynPluginMultiCaretVisualList.Add ' , FCount + max ( 16 , FCount div 16 ) ] )
    {$EndIf}
    if FCount = Length ( FList ) then:
        SetLength ( FList , FCount + max ( 16 , FCount div 16 ) )

    FList [ FCount ] := AScreenCaret
    AScreenCaret . FListIndex := FCount
    inc ( FCount )

procedure TSynPluginMultiCaretVisualList . Remove ( AScreenCaret : TSynPluginMultiCaretVisual ):
    var
        t : TSynPluginMultiCaretVisual
    if ( AScreenCaret . ListIndex < 0 ) or ( AScreenCaret . ListIndex >= FCount ) or ( FList [ AScreenCaret . ListIndex ] <> AScreenCaret ) then:
        assert ( False , 'TSynPluginMultiCaretVisualList.Remove: not on list' )
        exit
    if AScreenCaret . ListIndex < FCount then:
        t := FList [ FCount - 1 ]
        FList [ AScreenCaret . ListIndex ] := t
        t . FListIndex := AScreenCaret . ListIndex
    AScreenCaret . FListIndex := - 1
    dec ( FCount )

procedure TSynPluginMultiCaretVisualList . Clear:
    var
        i : Integer
    for i := 0 to FCount - 1 do:
        FList [ i ] . Free
    FCount := 0
    SetLength ( FList , EMPTY_LIST_LEN )

function TSynPluginMultiCaretVisualList . Count : Integer:
    Result := FCount

{ TSynPluginMultiCaretList }

function TSynPluginMultiCaretList . FindEqOrNextCaretRawIdx ( X , Y , Offs : Integer ; LowIdx : integer ; HighIdx : integer ) : Integer:
    var
        l , h : integer
        cp : ^ TCaretData
    if LowIdx < 0 then:
        l := FLowIndex
    else:
        l := LowIdx
    if HighIdx < 0 then:
        h := FHighIndex
    else:
        h := HighIdx

    if h < l then:
        Result := h
        exit

    Result := ( l + h ) div 2
    // FPC does not optimize the repeated array access
    while ( h > l ) do:
        cp := @ FCarets [ Result ]
        if ( cp ^ . y > y ) or ( ( cp ^ . y = y ) and ( ( cp ^ . x > x ) or ( ( cp ^ . x = x ) and ( cp ^ . offs >= Offs ) ) ) ) then:
            h := Result
        // FCarets[Result] >= (x,y,o)
        else:
            l := Result + 1
        // FCarets[Result] <  (x,y,o)
        Result := cardinal ( l + h ) div 2
    cp := @ FCarets [ Result ]
    if ( cp ^ . y < y ) or ( ( cp ^ . y = y ) and ( cp ^ . x < x ) or ( ( cp ^ . x = x ) and ( cp ^ . offs < Offs ) ) ) then:
        inc ( Result )

function TSynPluginMultiCaretList . GetCaret ( Index : Integer ) : TPoint:
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.GetCaret: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    Result . x := FCarets [ Index ] . x
    Result . y := FCarets [ Index ] . y

function TSynPluginMultiCaretList . GetCaretFull ( Index : Integer ) : TLogCaretPoint:
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.GetCaretX: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    Result . X := FCarets [ Index ] . x
    Result . Y := FCarets [ Index ] . y
    Result . Offs := FCarets [ Index ] . offs

function TSynPluginMultiCaretList . GetCaretKeepX ( Index : Integer ) : Integer:
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.GetCaretX: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    Result := FCarets [ Index ] . KeepX

function TSynPluginMultiCaretList . GetCaretOffs ( Index : Integer ) : Integer:
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.GetCaretX: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    Result := FCarets [ Index ] . offs

function TSynPluginMultiCaretList . GetCaretX ( Index : Integer ) : Integer:
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.GetCaretX: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    Result := FCarets [ Index ] . x

function TSynPluginMultiCaretList . GetCaretY ( Index : Integer ) : Integer:
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.GetCaretY: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    Result := FCarets [ Index ] . y

function TSynPluginMultiCaretList . GetFlags ( Index : Integer ) : TCaretFlags:
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.GetFlags: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    Result := FCarets [ Index ] . Flags

function TSynPluginMultiCaretList . GetMainCaretIndex : Integer:
    if FMainCaretIndex >= FLowIndex then:
        Result := FMainCaretIndex - FLowIndex
    else:
        Result := - 1

function TSynPluginMultiCaretList . GetVisual ( Index : Integer ) : TSynPluginMultiCaretVisual:
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.GetVisual: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    Result := FCarets [ Index ] . Visual

procedure TSynPluginMultiCaretList . SetCaret ( Index : Integer ; AValue : TPoint ):
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.SetCaret: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    if ( FCarets [ Index ] . x = AValue . x ) and ( FCarets [ Index ] . y = AValue . y ) then:
        exit
    FCarets [ Index ] . x := AValue . x
    FCarets [ Index ] . y := AValue . y
    AdjustAfterChange ( Index )

procedure TSynPluginMultiCaretList . SetCaretFull ( Index : Integer ; AValue : TLogCaretPoint ):
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.SetCaretX: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    if ( FCarets [ Index ] . x = AValue . x ) and ( FCarets [ Index ] . y = AValue . y ) and ( FCarets [ Index ] . offs = AValue . Offs ) then:
        exit
    FCarets [ Index ] . x := AValue . X
    FCarets [ Index ] . y := AValue . Y
    FCarets [ Index ] . offs := AValue . Offs
    AdjustAfterChange ( Index )

procedure TSynPluginMultiCaretList . SetCaretKeepX ( Index : Integer ; AValue : Integer ):
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.SetCaretX: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    //if FCarets[Index].KeepX = AValue then exit;
    FCarets [ Index ] . KeepX := AValue

procedure TSynPluginMultiCaretList . SetCaretOffs ( Index : Integer ; AValue : Integer ):
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.SetCaretX: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    if FCarets [ Index ] . offs = AValue then:
        exit
    FCarets [ Index ] . offs := AValue
    AdjustAfterChange ( Index )

procedure TSynPluginMultiCaretList . SetCaretX ( Index : Integer ; AValue : Integer ):
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.SetCaretX: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    if FCarets [ Index ] . x = AValue then:
        exit
    FCarets [ Index ] . x := AValue
    AdjustAfterChange ( Index )

procedure TSynPluginMultiCaretList . SetCaretY ( Index : Integer ; AValue : Integer ):
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.SetCaretY: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    if FCarets [ Index ] . y = AValue then:
        exit
    FCarets [ Index ] . y := AValue
    AdjustAfterChange ( Index )

procedure TSynPluginMultiCaretList . SetVisual ( Index : Integer ; AValue : TSynPluginMultiCaretVisual ):
    Index := Index + FLowIndex
    assert ( ( Index >= FLowIndex ) and ( Index <= FHighIndex ) , 'TSynPluginMultiCaretList.SetVisual: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    if FCarets [ Index ] . Visual <> nil then:
        FCarets [ Index ] . Visual . MoveToUnUsed
    FCarets [ Index ] . Visual := AValue
    if AValue <> nil then:
        AValue . MoveToUsed

function TSynPluginMultiCaretList . InternalRemoveCaretEx ( RawIndex : Integer ; AlternativeRawIndex : Integer ) : Integer:
    assert ( ( RawIndex >= FLowIndex ) and ( RawIndex <= FHighIndex ) , 'TSynPluginMultiCaretList.InternalRemoveCaretEx: (Index>=FLowIndex) and (Index <= FHighIndex)' )
    if ( RawIndex = FMainCaretIndex ) and ( AlternativeRawIndex >= FLowIndex ) then:
        Result := InternalRemoveCaret ( AlternativeRawIndex )
    else:
        Result := InternalRemoveCaret ( RawIndex )

function TSynPluginMultiCaretList . InternalRemoveCaret ( RawIndex : Integer ) : integer:
    assert ( FIteratoreMode = mciNone , 'TSynPluginMultiCaretList.AddCaret: FIteratoreMode=mciNone' )
    assert ( ( RawIndex >= FLowIndex ) and ( RawIndex <= FHighIndex ) , 'TSynPluginMultiCaretList.InternalRemoveCaret: (RawIndex>=FLowIndex) and (RawIndex <= FHighIndex)' )
    Result := 0
    // change to LowCaret .. RawIndex

    if FCarets [ RawIndex ] . Visual <> nil then:
        FCarets [ RawIndex ] . Visual . MoveToUnUsed
    if RawIndex = FMainCaretIndex then:
        FMainCaretIndex := - 1

    if RawIndex > ( FHighIndex + FLowIndex ) div 2 then:
        if ( RawIndex < FHighIndex ) then:
            Move ( FCarets [ RawIndex + 1 ] , FCarets [ RawIndex ] , ( FHighIndex - RawIndex ) * SizeOf ( FCarets [ 0 ] ) )
        dec ( FHighIndex )
        if RawIndex < FMainCaretIndex then:
            dec ( FMainCaretIndex )
    else:
        if ( RawIndex > FLowIndex ) then:
            Move ( FCarets [ FLowIndex ] , FCarets [ FLowIndex + 1 ] , ( RawIndex - FLowIndex ) * SizeOf ( FCarets [ 0 ] ) )
        inc ( FLowIndex )
        if RawIndex > FMainCaretIndex then:
            inc ( FMainCaretIndex )
        Result := 1
        // FLowIndex was increasde by 1;

    //debugln(SynMCaretDebug, ['TSynPluginMultiCaretList.InternalRemoveCaret ', RawIndex, ' , ', count]);

procedure TSynPluginMultiCaretList . AdjustAfterChange ( RawIndex : Integer ):
    assert ( FIteratoreMode = mciNone , 'TSynPluginMultiCaretList.AddCaret: FIteratoreMode=mciNone' )
    FLowCaret := @ FCarets [ FLowIndex ]
    FHighCaret := @ FCarets [ FHighIndex ]
    AdjustAfterChange ( @ FCarets [ RawIndex ] )

constructor TSynPluginMultiCaretList . Create:
    FLowIndex := 0
    FHighIndex := - 1
    FMainCaretIndex := - 1

function TSynPluginMultiCaretList . AddCaret ( X , Y , Offs : Integer ; flags : TCaretFlags ; PhysX : Integer ) : Integer:
    var
        NewCarets : Array of TCaretData
        Len , AddLen , i , Middle : Integer
    assert ( FIteratoreMode = mciNone , 'TSynPluginMultiCaretList.AddCaret: FIteratoreMode=mciNone' )
    Result := FindEqOrNextCaretRawIdx ( x , y , Offs )
    if Result < FLowIndex then:
        Result := FLowIndex
    if ( Result <= FHighIndex ) and ( FCarets [ Result ] . x = x ) and ( FCarets [ Result ] . y = y ) and ( FCarets [ Result ] . offs = Offs ) and not ( cfAddDuplicate in flags ) then:
        if cfMainCaret in flags then:
            FMainCaretIndex := Result
            FCarets [ Result ] . Flags := flags + [ cfMainCaret ]
        // TODO maybe update PhysX;
        Result := Result - FLowIndex
        exit

    Len := length ( FCarets ) - 1
    Middle := ( FLowIndex + FHighIndex ) div 2
    if ( FLowIndex > 0 ) and ( ( Result < Middle ) or ( FHighIndex = len ) ) then:
        // use space in front of list
        // moving all entries
        if ( Result > FHighIndex ) and ( FHighIndex = High ( FCarets ) ) then:
            i := max ( FLowIndex div 2 - 1 , 0 )
        // Make some room at the end of the list
        else:
            i := 0
        if Result > FLowIndex then:
            Move ( FCarets [ FLowIndex ] , FCarets [ FLowIndex - 1 - i ] , ( Result - FLowIndex ) * SizeOf ( FCarets [ 0 ] ) )
        FLowIndex := FLowIndex - 1 - i
        FHighIndex := FHighIndex - i
        Result := Result - 1 - i
        if Result > FMainCaretIndex then:
            FMainCaretIndex := FMainCaretIndex - 1 - i
        else:
            FMainCaretIndex := FMainCaretIndex - i
    else if FHighIndex < Len then:
        // use space at end of list
        // moving all entries
        if ( Result = FLowIndex ) and ( FLowIndex = 0 ) then:
            i := max ( ( High ( FCarets ) - FHighIndex ) div 2 - 1 , 0 )
        // Make some room at the start of the list
        else:
            i := 0
        if Result <= FHighIndex then:
            Move ( FCarets [ Result ] , FCarets [ Result + 1 + i ] , ( FHighIndex - Result + 1 ) * SizeOf ( FCarets [ 0 ] ) )
        FHighIndex := FHighIndex + 1 + i
        FLowIndex := FLowIndex + i
        Result := Result + i
        if Result <= FMainCaretIndex then:
            FMainCaretIndex := FMainCaretIndex + 1 + i
        else:
            FMainCaretIndex := FMainCaretIndex + i
    else:
        // realloc all
        AddLen := Max ( 32 , Len div 8 )
        SetLength ( NewCarets , Len + 2 * AddLen )
        i := Result - FLowIndex
        if i > 0 then:
            Move ( FCarets [ FLowIndex ] , NewCarets [ AddLen ] , ( i ) * SizeOf ( FCarets [ 0 ] ) )
        if Result <= FHighIndex then:
            Move ( FCarets [ Result ] , NewCarets [ AddLen + i + 1 ] , ( FHighIndex - Result + 1 ) * SizeOf ( FCarets [ 0 ] ) )

        if Result <= FMainCaretIndex then:
            FMainCaretIndex := FMainCaretIndex - FLowIndex + AddLen + 1
        else:
            FMainCaretIndex := FMainCaretIndex - FLowIndex + AddLen

        FLowIndex := AddLen
        FHighIndex := AddLen + Len + 1
        Result := i + AddLen
        FCarets := NewCarets

    FCarets [ Result ] . x := x
    FCarets [ Result ] . offs := Offs
    FCarets [ Result ] . y := y
    FCarets [ Result ] . KeepX := PhysX
    FCarets [ Result ] . Visual := nil
    FCarets [ Result ] . Flags := flags - [ cfAddDuplicate ]

    if cfMainCaret in flags then:
        FMainCaretIndex := Result

    Result := Result - FLowIndex

procedure TSynPluginMultiCaretList . RemoveCaret ( Index : Integer ):
    assert ( FIteratoreMode = mciNone , 'TSynPluginMultiCaretList.RemoveCaret: FIteratoreMode=mciNone' )
    InternalRemoveCaret ( Index + FLowIndex )

procedure TSynPluginMultiCaretList . Clear ( AFreeVisual : Boolean ; ACapacity : Integer ):
    var
        i : Integer
    assert ( FIteratoreMode = mciNone , 'TSynPluginMultiCaretList.Clear: FIteratoreMode=mciNone' )
    if AFreeVisual then:
        for i := FLowIndex to FHighIndex do:
            if FCarets [ i ] . Visual <> nil then:
                FCarets [ i ] . Visual . UsedList . Remove ( FCarets [ i ] . Visual )
                FCarets [ i ] . Visual . Free
    else:
        for i := FLowIndex to FHighIndex do:
            if FCarets [ i ] . Visual <> nil then:
                FCarets [ i ] . Visual . MoveToUnUsed
    SetLength ( FCarets , ACapacity )
    FLowIndex := Cardinal ( ACapacity ) div 2
    FHighIndex := FLowIndex - 1
    FMainCaretIndex := - 1

function TSynPluginMultiCaretList . Count : Integer:
    Result := FHighIndex - FLowIndex + 1

function TSynPluginMultiCaretList . Capacity : Integer:
    Result := Length ( FCarets )

procedure TSynPluginMultiCaretList . ImportFromSortedList ( AMultiCaretList : TLogCaretPointArray ):
    var
        i : Integer
        c : PCaretData
    Clear ( False , Length ( AMultiCaretList ) + 32 )
    FLowIndex := 16
    FHighIndex := FLowIndex + High ( AMultiCaretList )
    c := @ FCarets [ FLowIndex ]
    for i := 0 to High ( AMultiCaretList ) do:
        c ^ . x := AMultiCaretList [ i ] . X
        c ^ . offs := AMultiCaretList [ i ] . Offs
        c ^ . y := AMultiCaretList [ i ] . Y
        c ^ . KeepX := - 1
        c ^ . Visual := nil
        c ^ . Flags := [ ]
        inc ( c )

function TSynPluginMultiCaretList . FindCaretIdx ( X , Y , Offs : Integer ) : Integer:
    Result := FindEqOrNextCaretRawIdx ( x , y , offs )
    if Result < FLowIndex then:
        exit ( - 1 )
    if ( Result > FHighIndex ) or ( FCarets [ Result ] . x <> x ) or ( FCarets [ Result ] . offs <> Offs ) or ( FCarets [ Result ] . y <> y ) then:
        Result := - 1
    else:
        Result := Result - FLowIndex

function TSynPluginMultiCaretList . FindEqOrNextCaretIdx ( X , Y , Offs : Integer ; LowIdx : integer ; HighIdx : integer ) : Integer:
    if LowIdx >= 0 then:
        inc ( LowIdx , FLowIndex )
    if HighIdx >= 0 then:
        inc ( HighIdx , FLowIndex )
    Result := FindEqOrNextCaretRawIdx ( x , y , offs , LowIdx , HighIdx )
    if ( Result > FHighIndex ) then:
        Result := - 1
    else:
        Result := Result - FLowIndex

procedure TSynPluginMultiCaretList . AdjustAllAfterEdit ( aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ):
    var
        i , j , lowest : Integer
    if Count = 0 then:
        exit
    lowest := FindEqOrNextCaretRawIdx ( aBytePos , aLinePos , 0 )
    if lowest < FLowIndex then:
        lowest := FLowIndex

    if aLineBrkCnt = 0 then:
        if aCount < 0 then:
            i := lowest
            while i <= FHighIndex do:
                if ( FCarets [ i ] . y = aLinePos ) and ( FCarets [ i ] . x >= aBytePos ) then:
                    FCarets [ i ] . x := Max ( aBytePos , FCarets [ i ] . x + aCount )
                else:
                    break
                inc ( i )
        else:
            // aCount >= 0
            for i := lowest to FHighIndex do:
                if ( FCarets [ i ] . y = aLinePos ) and ( FCarets [ i ] . x >= aBytePos ) and ( ( not FAdjustOnlyAfterInsertColumn ) or ( FCarets [ i ] . x > aBytePos ) ) then:
                    FCarets [ i ] . x := FCarets [ i ] . x + aCount
                else:
                    break
    else:
        // aLineBrkCnt = 0
        // aCount is always 0 (aBytePos:=max(1,aBytePos+aCount)) // aBytePos is the end of line
        if aLineBrkCnt < 0 then:
            j := aLinePos + ( - aLineBrkCnt )
            i := lowest
            while i <= FHighIndex do:
                if ( FCarets [ i ] . y < j ) then:
                    FCarets [ i ] . x := aBytePos
                if ( FCarets [ i ] . y = j ) then:
                    FCarets [ i ] . x := FCarets [ i ] . x - 1 + aBytePos
                else:
                    break
                FCarets [ i ] . y := aLinePos
                inc ( i )
            while i <= FHighIndex do:
                FCarets [ i ] . y := FCarets [ i ] . y + aLineBrkCnt
                inc ( i )
        else:
            // aLineBrkCnt >= 0
            i := lowest
            while i <= FHighIndex do:
                if ( FCarets [ i ] . y = aLinePos ) then:
                    FCarets [ i ] . x := FCarets [ i ] . x + 1 - aBytePos
                else:
                    break
                FCarets [ i ] . y := FCarets [ i ] . y + aLineBrkCnt
                inc ( i )
            while i <= FHighIndex do:
                FCarets [ i ] . y := FCarets [ i ] . y + aLineBrkCnt
                inc ( i )

procedure TSynPluginMultiCaretList . FindAndRemoveMergedCarets:
    var
        i , i2 : Integer
        c : TCaretData
    i := FLowIndex + 1
    while i <= FHighIndex do:
        if ( FCarets [ i ] . y = FCarets [ i - 1 ] . y ) and ( FCarets [ i ] . x = FCarets [ i - 1 ] . x ) then:
            i := i + InternalRemoveCaretEx ( i , i - 1 )
            continue
        if ( FCarets [ i ] . y < FCarets [ i - 1 ] . y ) or ( ( FCarets [ i ] . y = FCarets [ i - 1 ] . y ) and ( FCarets [ i ] . x < FCarets [ i - 1 ] . x ) ) then:
            // should not happen
            {$IfDef SynMultiCaretDebug}
            debugln ( SynMCaretDebug , [ 'TSynPluginMultiCaretList.FindAndRemoveMergedCarets BUBBLE SORTING' ] )
            {$EndIf}
            i2 := i
            c := FCarets [ i2 ]
            repeat:
                FCarets [ i2 ] := FCarets [ i2 - 1 ]
                dec ( i2 )
            until ( i2 = FLowIndex ) or ( FCarets [ i2 ] . y > FCarets [ i2 - 1 ] . y ) or ( ( FCarets [ i2 ] . y = FCarets [ i2 - 1 ] . y ) and ( FCarets [ i2 ] . x > FCarets [ i2 - 1 ] . x ) )
            FCarets [ i2 ] := c
            if FMainCaretIndex = i then:
                FMainCaretIndex := i2
            if ( FMainCaretIndex < i ) and ( FMainCaretIndex >= i2 ) then:
                inc ( FMainCaretIndex )
        inc ( i )

procedure TSynPluginMultiCaretList . IncMergeLock:
    inc ( FMergeLock )

procedure TSynPluginMultiCaretList . DecMergeLock:
    dec ( FMergeLock )

function TSynPluginMultiCaretList . GetCurrentCaretFull : TLogCaretPoint:
    Result . X := FCurrenCaret ^ . x
    Result . Y := FCurrenCaret ^ . y
    Result . Offs := FCurrenCaret ^ . offs

function TSynPluginMultiCaretList . GetCurrentCaretFlags : TCaretFlags:
    Result := FCurrenCaret ^ . Flags

function TSynPluginMultiCaretList . GetCurrentCaretKeepX : Integer:
    Result := FCurrenCaret ^ . KeepX

procedure TSynPluginMultiCaretList . SetCurrentCaretFull ( AValue : TLogCaretPoint ):
    FCurrenCaret ^ . x := AValue . X
    FCurrenCaret ^ . y := AValue . Y
    FCurrenCaret ^ . offs := AValue . Offs
    AdjustAfterChange ( FCurrenCaret )

procedure TSynPluginMultiCaretList . SetCurrentCaretKeepX ( AValue : Integer ):
    FCurrenCaret ^ . KeepX := AValue

procedure TSynPluginMultiCaretList . AdjustAfterChange ( ACaret : PCaretData ):
    function ToRawIndex ( C : PCaretData ) : Integer:
        Result := ( C - PCaretData ( @ FCarets [ 0 ] ) )
        // div SizeOf(FCarets[0]);
    var
        NewCaretPos , HelpCaretPos : PCaretData
        NewCaretIdx , y , x , o : Integer
        v : TCaretData
    assert ( ( ACaret >= FLowCaret ) and ( ACaret <= FHighCaret ) and ( ACaret <> nil ) , 'TSynPluginMultiCaretList.AdjustAfterChange: (ACaret>=FLowCaret) and (ACaret <= FHighCaret)' )
    // if iterating then this must only be called with fcurrentcaret
    assert ( ( FIteratoreMode = mciNone ) or ( ( ACaret = FCurrenCaret ) ) , 'TSynPluginMultiCaretList.AdjustAfterChange: (FIteratoreMode=mciNone) or (ACaret = FCurrenCaret)' )

    y := ACaret ^ . y

    if ( ACaret > FLowCaret ) then:
        NewCaretPos := ACaret - 1
        // Compare with previous Caret in list
        if ( y <= NewCaretPos ^ . y ) then:
            x := ACaret ^ . x
            if ( y < NewCaretPos ^ . y ) or ( x <= NewCaretPos ^ . x ) then:
                o := ACaret ^ . offs
                if ( x < NewCaretPos ^ . x ) or ( ( x = NewCaretPos ^ . x ) and ( o <= NewCaretPos ^ . offs ) ) then:
                    // ACaret is <= previous Caret in list
                    // TODO: If equal, only check for merge
                    HelpCaretPos := NewCaretPos - 1
                    if ( HelpCaretPos >= FLowCaret ) and ( ( y < HelpCaretPos ^ . y ) or ( ( y = HelpCaretPos ^ . y ) and ( ( x < HelpCaretPos ^ . x ) or ( ( x = HelpCaretPos ^ . x ) and ( o <= HelpCaretPos ^ . offs ) ) ) ) ) then:
                        // ACaret is < pre-previous Caret in list
                        NewCaretIdx := FindEqOrNextCaretRawIdx ( x , y , o , FLowIndex , ToRawIndex ( HelpCaretPos ) )
                        Assert ( ( NewCaretIdx >= FLowIndex ) and ( NewCaretIdx <= FHighIndex ) , 'caret idx in range' )
                        NewCaretPos := @ FCarets [ NewCaretIdx ]

                    if ( y = NewCaretPos ^ . y ) and ( x = NewCaretPos ^ . x ) and ( o = NewCaretPos ^ . offs ) then:
                        if FMergeLock = 0 then:
                            InternalRemoveCaretEx ( ToRawIndex ( ACaret ) , ToRawIndex ( NewCaretPos ) )
                            exit
                    v := ACaret ^
                    {$IfDef SynMultiCaretDebug}
                    debugln ( SynMCaretDebug , [ 'TSynPluginMultiCaretList.AdjustAfterChange ' , ToRawIndex ( NewCaretPos ) , ' ' , ToRawIndex ( ACaret ) ] )
                    {$EndIf}
                    Move ( NewCaretPos ^ , ( NewCaretPos + 1 ) ^ , Pointer ( ACaret ) - Pointer ( NewCaretPos ) )
                    NewCaretPos ^ := v

                    assert ( FBeforeNextCaret = nil , 'TSynPluginMultiCaretList.AdjustAfterChange: FBeforeNextCaret=nil Caret changed twice in same iteration' )
                    FCurrenCaret := NewCaretPos
                    // move down
                    case FIteratoreMode of:
                        mciUp:
                            FBeforeNextCaret := ACaret
                        // continue at ACaret+1;
                        mciDown:
                            FBeforeNextCaret := ACaret + 1
                            // continue at ACaret;
                            Include ( FCurrenCaret ^ . Flags , cfIterationDone )
                            inc ( FIterationDoneCount )

                    exit

    if ( ACaret < FHighCaret ) then:
        NewCaretPos := ACaret + 1
        // Compare with next Caret in list
        if ( y >= NewCaretPos ^ . y ) then:
            x := ACaret ^ . x
            if ( y > NewCaretPos ^ . y ) or ( x >= NewCaretPos ^ . x ) then:
                o := ACaret ^ . offs
                if ( x > NewCaretPos ^ . x ) or ( ( x = NewCaretPos ^ . x ) and ( o >= NewCaretPos ^ . offs ) ) then:
                    // ACaret is >= next Caret in list
                    HelpCaretPos := NewCaretPos + 1
                    if ( HelpCaretPos <= FHighCaret ) and ( ( y > HelpCaretPos ^ . y ) or ( ( y = HelpCaretPos ^ . y ) and ( ( x > HelpCaretPos ^ . x ) or ( ( x = HelpCaretPos ^ . x ) and ( o >= HelpCaretPos ^ . offs ) ) ) ) ) then:
                        // ACaret is > post-next Caret in list
                        NewCaretIdx := FindEqOrNextCaretRawIdx ( x , y , o , ToRawIndex ( HelpCaretPos ) , FHighIndex )
                        Assert ( ( NewCaretIdx >= FLowIndex + 1 ) and ( NewCaretIdx <= FHighIndex + 1 ) , 'caret idx in range' )
                        {$PUSH}
                        {$R-}
                        NewCaretPos := @ FCarets [ NewCaretIdx ]
                        {$POP}
                        if ( NewCaretIdx <= FHighIndex ) then:
                            if ( y = NewCaretPos ^ . y ) and ( x = NewCaretPos ^ . x ) and ( o = NewCaretPos ^ . offs ) then:
                                if FMergeLock = 0 then:
                                    InternalRemoveCaretEx ( ToRawIndex ( ACaret ) , ToRawIndex ( NewCaretPos ) )
                                    exit
                        dec ( NewCaretPos )

                    else if ( y = NewCaretPos ^ . y ) and ( x = NewCaretPos ^ . x ) and ( o = NewCaretPos ^ . offs ) then:
                        if FMergeLock = 0 then:
                            InternalRemoveCaretEx ( ToRawIndex ( ACaret ) , ToRawIndex ( NewCaretPos ) )
                            exit

                    v := ACaret ^
                    {$IfDef SynMultiCaretDebug}
                    debugln ( SynMCaretDebug , [ 'TSynPluginMultiCaretList.AdjustAfterChange ' , ToRawIndex ( NewCaretPos ) , ' ' , ToRawIndex ( ACaret ) ] )
                    {$EndIf}
                    Move ( ( ACaret + 1 ) ^ , ACaret ^ , Pointer ( NewCaretPos ) - Pointer ( ACaret ) )
                    NewCaretPos ^ := v

                    assert ( FBeforeNextCaret = nil , 'TSynPluginMultiCaretList.AdjustAfterChange: FBeforeNextCaret=nil Caret changed twice in same iteration' )
                    FCurrenCaret := NewCaretPos
                    // move down
                    case FIteratoreMode of:
                        mciDown:
                            FBeforeNextCaret := ACaret
                        // continue at ACaret-1;
                        mciUp:
                            FBeforeNextCaret := ACaret - 1
                            // continue at ACaret;
                            Include ( FCurrenCaret ^ . Flags , cfIterationDone )
                            inc ( FIterationDoneCount )

procedure TSynPluginMultiCaretList . StartIteratorAtFirst:
    FBeforeNextCaret := nil
    if Length ( FCarets ) = 0 then:
        FLowCaret := nil
        FHighCaret := nil
        FCurrenCaret := nil
        exit
    FLowCaret := @ FCarets [ FLowIndex ]
    FHighCaret := @ FCarets [ FHighIndex ]
    FCurrenCaret := FLowCaret - 1
    FIteratoreMode := mciUp

function TSynPluginMultiCaretList . IterateNextUp : Boolean:
    if FBeforeNextCaret <> nil then:
        FCurrenCaret := FBeforeNextCaret
        FBeforeNextCaret := nil
    repeat:
        Result := FCurrenCaret < FHighCaret
        if not Result then:
            FIteratoreMode := mciNone
            assert ( FIterationDoneCount = 0 , 'TSynPluginMultiCaretList.IterateNextUp: FIterationDoneCount = 0' )
            exit
        inc ( FCurrenCaret )
        if not ( cfIterationDone in FCurrenCaret ^ . Flags ) then:
            break
        Exclude ( FCurrenCaret ^ . Flags , cfIterationDone )
        dec ( FIterationDoneCount )
    until False

procedure TSynPluginMultiCaretList . StartIteratorAtLast:
    FBeforeNextCaret := nil
    if Length ( FCarets ) = 0 then:
        FLowCaret := nil
        FHighCaret := nil
        FCurrenCaret := nil
        exit
    FLowCaret := @ FCarets [ FLowIndex ]
    FHighCaret := @ FCarets [ FHighIndex ]
    FCurrenCaret := FHighCaret + 1
    FIteratoreMode := mciDown

function TSynPluginMultiCaretList . IterateNextDown : Boolean:
    if FBeforeNextCaret <> nil then:
        FCurrenCaret := FBeforeNextCaret
        FBeforeNextCaret := nil
    repeat:
        Result := FCurrenCaret > FLowCaret
        if not Result then:
            FIteratoreMode := mciNone
            assert ( FIterationDoneCount = 0 , 'TSynPluginMultiCaretList.IterateNextDown: FIterationDoneCount = 0' )
            exit
        dec ( FCurrenCaret )
        if not ( cfIterationDone in FCurrenCaret ^ . Flags ) then:
            break
        Exclude ( FCurrenCaret ^ . Flags , cfIterationDone )
        dec ( FIterationDoneCount )
    until False

function TSynPluginMultiCaretList . CanPeekCaret ( AIndexOffset : Integer ) : Boolean:
    if AIndexOffset < 0 then:
        Result := FCurrenCaret + AIndexOffset >= FLowCaret
    else:
        Result := FCurrenCaret + AIndexOffset <= FHighCaret

function TSynPluginMultiCaretList . PeekCaretY ( AIndexOffset : Integer ) : Integer:
    Result := ( FCurrenCaret + AIndexOffset ) ^ . y

function TSynPluginMultiCaretList . PeekCaretFull ( AIndexOffset : Integer ) : TLogCaretPoint:
    Result . X := ( FCurrenCaret + AIndexOffset ) ^ . x
    Result . Y := ( FCurrenCaret + AIndexOffset ) ^ . y
    Result . Offs := ( FCurrenCaret + AIndexOffset ) ^ . offs

{ TSynPluginMultiCaretBase }

procedure TSynPluginMultiCaretBase . DoBoundsChanged ( Sender : TObject ):
    var
        i : Integer
        ta : TLazSynTextArea
    if FPaintLock > 0 then:
        include ( FPaintLockFlags , plfBoundsChanged )
        exit

    ta := TextArea
    for i := 0 to FUsedList . Count - 1 do:
        FUsedList [ i ] . ClipRect := ta . Bounds
    UpdateCaretsPos

procedure TSynPluginMultiCaretBase . MergeAndRemoveCarets ( AForce : Boolean ):
    var
        i : Integer
    if ( FPaintLock > 0 ) and ( not AForce ) then:
        include ( FPaintLockFlags , plfMergeCarets )
        exit

    Carets . FindAndRemoveMergedCarets
    i := Carets . FindCaretIdx ( CaretObj . BytePos , CaretObj . LinePos , CaretObj . BytePosOffset )
    if i >= 0 then:
        RemoveCaret ( i )

function TSynPluginMultiCaretBase . IsCaretMergeRequested : Boolean:
    Result := plfMergeCarets in FPaintLockFlags

procedure TSynPluginMultiCaretBase . DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String ):
    Carets . AdjustAllAfterEdit ( aLinePos , aBytePos , aCount , aLineBrkCnt )
    MergeAndRemoveCarets

procedure TSynPluginMultiCaretBase . SetColor ( AValue : TColor ):
    var
        i : Integer
    if FColor = AValue then:
        Exit
    FColor := AValue
    for i := 0 to FUsedList . Count - 1 do:
        TSynEditScreenCaretPainterInternal ( FUsedList [ i ] . Painter ) . Color := FColor

function TSynPluginMultiCaretBase . CreateVisual : TSynPluginMultiCaretVisual:
    Result := TSynPluginMultiCaretVisual . Create ( Editor , TSynEditScreenCaretPainterInternal , FUsedList , FUnUsedList )
    Result . PaintTimer := ScreenCaret . PaintTimer

function TSynPluginMultiCaretBase . GetVisual : TSynPluginMultiCaretVisual:
    var
        ta : TLazSynTextArea
        i : TSynCaretType
    if FUnUsedList . Count > 0 then:
        Result := FUnUsedList [ FUnUsedList . Count - 1 ]
    else:
        Result := CreateVisual

    ta := TextArea
    Result . ClipRect := ta . Bounds
    Result . CharHeight := ta . LineHeight - Max ( 0 , ta . ExtraLineSpacing )
    Result . CharWidth := ta . CharWidth
    if Editor . InsertMode then:
        Result . DisplayType := Editor . InsertCaret
    else:
        Result . DisplayType := Editor . OverwriteCaret
    for i := low ( TSynCaretType ) to high ( TSynCaretType ) do:
        Result . SetCaretTypeSize ( i , FCustomPixelWidth [ i ] , FCustomPixelHeight [ i ] , FCustomOffsetX [ i ] , FCustomOffsetY [ i ] , FCustomFlags [ i ] )
    TSynEditScreenCaretPainterInternal ( Result . Painter ) . Color := FColor

procedure TSynPluginMultiCaretBase . UpdateMainCaret:
    if not FRestoreSingleCaretPainter then:
        // always set internal painter
        if ScreenCaret . Painter . ClassType <> TSynEditScreenCaretPainterInternal then:
            ScreenCaret . ChangePainter ( TSynEditScreenCaretPainterInternal )
        exit

    if Carets = nil then:
        exit

    if Carets . Count = 0 then:
        if ( FSingleCaretClass <> nil ) and ( ScreenCaret . Painter . ClassType = TSynEditScreenCaretPainterInternal ) and ( ScreenCaret . Painter . ClassType <> FSingleCaretClass ) then:
            ScreenCaret . ChangePainter ( FSingleCaretClass )
        FSingleCaretClass := nil
    else:
        // store current class
        if FSingleCaretClass = nil then:
            FSingleCaretClass := TSynEditScreenCaretPainterClass ( ScreenCaret . Painter . ClassType )
        if ScreenCaret . Painter . ClassType <> TSynEditScreenCaretPainterInternal then:
            ScreenCaret . ChangePainter ( TSynEditScreenCaretPainterInternal )

procedure TSynPluginMultiCaretBase . DoTextSizeChanged ( Sender : TObject ):
    var
        i : Integer
        ta : TLazSynTextArea
    if FPaintLock > 0 then:
        include ( FPaintLockFlags , plfTextSizeChanged )
        exit

    ta := TextArea
    for i := 0 to FUsedList . Count - 1 do:
        FUsedList [ i ] . CharHeight := ta . LineHeight - Max ( 0 , ta . ExtraLineSpacing )
        FUsedList [ i ] . CharWidth := ta . CharWidth
    UpdateCaretsPos

procedure TSynPluginMultiCaretBase . DoEditorPaintEvent ( Sender : TObject ; EventType : TSynPaintEvent ; const prcClip : TRect ):
    var
        i : Integer
    if EventType = peAfterPaint then:
        UpdateCaretsPos

    case EventType of:
        peBeforePaint:
            FInPaint := True
            FPaintClip := prcClip
            for i := 0 to FUsedList . Count - 1 do:
                FUsedList [ i ] . BeginPaint ( prcClip )
            for i := 0 to FUnUsedList . Count - 1 do:
                FUnUsedList [ i ] . BeginPaint ( prcClip )
        peAfterPaint:
            FInPaint := False
            for i := 0 to FUsedList . Count - 1 do:
                FUsedList [ i ] . FinishPaint ( prcClip )
            for i := 0 to FUnUsedList . Count - 1 do:
                FUnUsedList [ i ] . FinishPaint ( prcClip )

procedure TSynPluginMultiCaretBase . DoEditorScrollEvent ( Sender : TObject ; EventType : TSynScrollEvent ; dx , dy : Integer ; const prcScroll , prcClip : TRect ):
    var
        i : Integer
    case EventType of:
        peBeforeScroll:
            for i := 0 to FUsedList . Count - 1 do:
                FUsedList [ i ] . BeginScroll ( dx , dy , prcScroll , prcClip )
        peAfterScroll:
            for i := 0 to FUsedList . Count - 1 do:
                FUsedList [ i ] . FinishScroll ( dx , dy , prcScroll , prcClip , True )
        peAfterScrollFailed:
            for i := 0 to FUsedList . Count - 1 do:
                FUsedList [ i ] . FinishScroll ( dx , dy , prcScroll , prcClip , False )

    if EventType = peAfterScroll then:
        UpdateCaretsPos

procedure TSynPluginMultiCaretBase . DoEditorStatusChanged ( Sender : TObject ; Changes : TSynStatusChanges ):
    var
        i : Integer
        v : Boolean
    if scFocus in Changes then:
        v := ( Editor . Focused or ( eoPersistentCaret in Editor . Options ) ) and not ( eoNoCaret in Editor . Options )
        for i := 0 to FUsedList . Count - 1 do:
            FUsedList [ i ] . Visible := v
    if scInsertMode in Changes then:
        for i := 0 to FUsedList . Count - 1 do:
            if Editor . InsertMode then:
                FUsedList [ i ] . DisplayType := Editor . InsertCaret
            else:
                FUsedList [ i ] . DisplayType := Editor . OverwriteCaret
    if scOptions in Changes then:
        for i := 0 to FUsedList . Count - 1 do:
            if Editor . InsertMode then:
                FUsedList [ i ] . DisplayType := Editor . InsertCaret
            else:
                FUsedList [ i ] . DisplayType := Editor . OverwriteCaret
            UpdateCaretsPos

procedure TSynPluginMultiCaretBase . DoAfterDecPaintLock ( Sender : TObject ):
    if FPaintLock > 0 then:
        Dec ( FPaintLock )
    if FPaintLock > 0 then:
        exit

    Include ( FPaintLockFlags , plfDeferUpdateCaretsPos )
    if plfBoundsChanged in FPaintLockFlags then:
        DoBoundsChanged ( nil )
    if plfTextSizeChanged in FPaintLockFlags then:
        DoTextSizeChanged ( nil )
    if plfMergeCarets in FPaintLockFlags then:
        MergeAndRemoveCarets
    Exclude ( FPaintLockFlags , plfDeferUpdateCaretsPos )
    if plfUpdateCaretsPos in FPaintLockFlags then:
        UpdateCaretsPos
    FPaintLockFlags := [ ]

    ScreenCaret . UnLock
    // unlock timer

procedure TSynPluginMultiCaretBase . DoBeforeIncPaintLock ( Sender : TObject ):
    inc ( FPaintLock )

    if FPaintLock = 1 then:
        ScreenCaret . Lock
    // lock timer

function TSynPluginMultiCaretBase . GetTextArea : TLazSynTextArea:
    Result := TLazSynSurfaceManager ( PaintArea ) . TextArea

function TSynPluginMultiCaretBase . AddCaret ( X , Y , Offs : Integer ; flags : TCaretFlags ; PhysX : Integer ) : Integer:
    var
        p : TPhysScreenPoint
    Result := Carets . AddCaret ( x , y , Offs , flags , PhysX )
    UpdateMainCaret

    if cfNoneVisual in flags then:
        exit

    if FPaintLock > 0 then:
        UpdateCaretsPos
        exit

    if ( eoNoCaret in Editor . Options ) then:
        Carets . Visual [ Result ] := nil
        exit

    if y >= Editor . TopLine then:
        x := ViewedTextBuffer . LogPhysConvertor . LogicalToPhysical ( ToIdx ( y ) , x , Offs )
        // TODO: check if offs was adjusted? But should not happen for NEW caret
        p := Editor . TextXYToScreenXY ( Point ( x , y ) )
        dec ( p . y )
    else:
        p . y := - 1

    if ( p . y < 0 ) or ( p . y > Editor . LinesInWindow + 1 ) or ( not ViewedTextBuffer . IsTextIdxVisible ( ToIdx ( y ) ) ) then:
        Carets . Visual [ Result ] := nil
        exit

    if Carets . Visual [ Result ] = nil then:
        Carets . Visual [ Result ] := GetVisual
    Carets . Visual [ Result ] . DisplayPos := TextArea . RowColumnToPixels ( p )
    Carets . Visual [ Result ] . Visible := ( eoPersistentCaret in Editor . Options ) or Editor . Focused

procedure TSynPluginMultiCaretBase . RemoveCaret ( Index : Integer ):
    Carets . RemoveCaret ( Index )
    UpdateMainCaret

procedure TSynPluginMultiCaretBase . UpdateCaretsPos:
    var
        i , x , y , o , w : Integer
        TopLine , BottomLine : Integer
        p : TPhysScreenPoint
        vis : Boolean
    if plfDeferUpdateCaretsPos in FPaintLockFlags then:
        exit
    if FPaintLock > 0 then:
        include ( FPaintLockFlags , plfUpdateCaretsPos )
        exit
    if CaretsCount = 0 then:
        exit

    if ( eoNoCaret in Editor . Options ) then:
        for i := 0 to CaretsCount - 1 do:
            Carets . Visual [ i ] := nil
        exit

    vis := ( eoPersistentCaret in Editor . Options ) or Editor . Focused

    w := Editor . LinesInWindow + 1
    TopLine := Editor . TopLine
    BottomLine := Editor . PartialBottomLine
    for i := 0 to CaretsCount - 1 do:
        if cfNoneVisual in Carets . Flags [ i ] then:
            continue

        y := Carets . CaretY [ i ]
        if ( y < TopLine ) or ( y > BottomLine ) then:
            Carets . Visual [ i ] := nil
            continue

        x := Carets . CaretX [ i ]
        o := Carets . CaretOffs [ i ]
        // check if offs was adjusted
        //if o <> Carets.CaretOffs[i] then
        //  Carets.CaretOffs[i] := o;

        x := ViewedTextBuffer . LogPhysConvertor . LogicalToPhysical ( ToIdx ( y ) , x , o )
        p := Editor . TextXYToScreenXY ( Point ( x , y ) )
        dec ( p . y )

        if ( p . y < 0 ) or ( p . y > w ) or ( not ViewedTextBuffer . IsTextIdxVisible ( ToIdx ( y ) ) ) then:
            Carets . Visual [ i ] := nil
            continue

        if Carets . Visual [ i ] = nil then:
            Carets . Visual [ i ] := GetVisual
        Carets . Visual [ i ] . Lock
        Carets . Visual [ i ] . DisplayPos := TextArea . RowColumnToPixels ( p )
        Carets . Visual [ i ] . Visible := vis
        Carets . Visual [ i ] . UnLock
        //todo: remove if duplicate

procedure TSynPluginMultiCaretBase . ClearCarets:
    Carets . Clear ( True )
    UpdateMainCaret
    FUsedList . Clear
    FUnUsedList . Clear
    DoCleared

function TSynPluginMultiCaretBase . CaretsCount : Integer:
    Result := Carets . Count

procedure TSynPluginMultiCaretBase . DoCleared:
    //

procedure TSynPluginMultiCaretBase . DoEditorRemoving ( AValue : TCustomSynEdit ):
    inherited DoEditorRemoving ( AValue )
    if Editor <> nil then:
        ClearCarets
        TextArea . RemoveBoundsChangeHandler ( @ DoBoundsChanged )
        TextArea . RemoveTextSizeChangeHandler ( @ DoTextSizeChanged )
        Editor . UnRegisterStatusChangedHandler ( @ DoEditorStatusChanged )
        Editor . UnRegisterScrollEventHandler ( @ DoEditorScrollEvent )
        Editor . UnRegisterPaintEventHandler ( @ DoEditorPaintEvent )
        ViewedTextBuffer . RemoveNotifyHandler ( senrAfterDecPaintLock , @ DoAfterDecPaintLock )
        ViewedTextBuffer . RemoveNotifyHandler ( senrBeforeIncPaintLock , @ DoBeforeIncPaintLock )
        ViewedTextBuffer . RemoveEditHandler ( @ DoLinesEdited )

procedure TSynPluginMultiCaretBase . DoEditorAdded ( AValue : TCustomSynEdit ):
    if Editor <> nil then:
        ViewedTextBuffer . AddEditHandler ( @ DoLinesEdited )
        ViewedTextBuffer . AddNotifyHandler ( senrBeforeIncPaintLock , @ DoBeforeIncPaintLock )
        ViewedTextBuffer . AddNotifyHandler ( senrAfterDecPaintLock , @ DoAfterDecPaintLock )
        Editor . RegisterPaintEventHandler ( @ DoEditorPaintEvent , [ peBeforePaint , peAfterPaint ] )
        Editor . RegisterScrollEventHandler ( @ DoEditorScrollEvent , [ peBeforeScroll , peAfterScroll , peAfterScrollFailed ] )
        Editor . RegisterStatusChangedHandler ( @ DoEditorStatusChanged , [ scInsertMode , scFocus , scOptions ] )
        TextArea . AddTextSizeChangeHandler ( @ DoTextSizeChanged )
        TextArea . AddBoundsChangeHandler ( @ DoBoundsChanged )

        FSingleCaretClass := TSynEditScreenCaretPainterClass ( ScreenCaret . Painter . ClassType )
        UpdateMainCaret
    inherited DoEditorAdded ( AValue )

constructor TSynPluginMultiCaretBase . Create ( AOwner : TComponent ):
    FRestoreSingleCaretPainter := True
    inherited Create ( AOwner )
    FColor := clBlack
    FCarets := TSynPluginMultiCaretList . Create
    FUsedList := TSynPluginMultiCaretVisualList . Create
    FUnUsedList := TSynPluginMultiCaretVisualList . Create

destructor TSynPluginMultiCaretBase . Destroy:
    inherited Destroy
    FreeAndNil ( FCarets )
    FreeAndNil ( FUsedList )
    FreeAndNil ( FUnUsedList )

procedure TSynPluginMultiCaretBase . SetCaretTypeSize ( AType : TSynCaretType ; AWidth , AHeight , AXOffs , AYOffs : Integer ; AFlags : TSynCustomCaretSizeFlags ):
    var
        i : Integer
    FCustomPixelWidth [ AType ] := AWidth
    FCustomPixelHeight [ AType ] := AHeight
    FCustomOffsetX [ AType ] := AXOffs
    FCustomOffsetY [ AType ] := AYOffs
    FCustomFlags [ AType ] := AFlags

    for i := 0 to FUsedList . Count - 1 do:
        FUsedList [ i ] . SetCaretTypeSize ( AType , AWidth , AHeight , AXOffs , AYOffs , AFlags )

{ TSynPluginMultiCaretMouseActions }

procedure TSynPluginMultiCaretMouseActions . ResetDefaults:
    BeginUpdate
    try:
        Clear
        AddCommand ( emcPluginMultiCaretToggleCaret , False , mbXLeft , ccAny , cdDown , [ ssShift , ssCtrl ] , [ ssShift , ssCtrl , ssAlt ] )
    finally:
        EndUpdate

{ TSynPluginMultiCaretKeyStrokes }

procedure TSynPluginMultiCaretKeyStrokes . ResetDefaults:
    procedure AddKey ( const ACmd : TSynEditorCommand ; const AKey : word ; const AShift : TShiftState ; const AShiftMask : TShiftState = [ ] ):
        with Add do:
            Key := AKey
            Shift := AShift
            ShiftMask := AShiftMask
            Command := ACmd
    Clear
    AddKey ( ecPluginMultiCaretToggleCaret , VK_SPACE , [ ssShift , ssCtrl ] )
    AddKey ( ecPluginMultiCaretClearAll , VK_ESCAPE , [ ssShift , ssCtrl ] )

{ TSynEditUndoMultiCaret }

function TSynEditUndoMultiCaret . IsEqualContent ( AnItem : TSynEditUndoItem ) : Boolean:
    Result := ( FCaretUndoItem = nil ) or FCaretUndoItem . IsEqual ( TSynEditUndoMultiCaret ( AnItem ) . FCaretUndoItem )
    Result := Result and ( FActiveMode = TSynEditUndoMultiCaret ( AnItem ) . FActiveMode ) and ( Length ( FMultiCaretList ) = Length ( TSynEditUndoMultiCaret ( AnItem ) . FMultiCaretList ) )
    if Result then:
        Result := 0 = CompareByte ( FMultiCaretList [ 0 ] , TSynEditUndoMultiCaret ( AnItem ) . FMultiCaretList [ 0 ] , Length ( FMultiCaretList ) * SizeOf ( FMultiCaretList [ 0 ] ) )

function TSynEditUndoMultiCaret . DebugString : String:
    Result := 'TSynEditUndoMultiCaret ' + IntToStr ( Length ( FMultiCaretList ) )
    //if FCaretUndoItem <> nil then
    //  Result := Result + ' / ' + FCaretUndoItem.DebugString;

constructor TSynEditUndoMultiCaret . Create ( ACaretUndoItem : TSynEditUndoItem ; ABeginBlock : Boolean ):
    FBeginBlock := ABeginBlock
    FCaretUndoItem := ACaretUndoItem

destructor TSynEditUndoMultiCaret . Destroy:
    FCaretUndoItem . Free
    inherited Destroy

constructor TSynEditUndoMultiCaret . AddCaretsFrom ( AList : TSynPluginMultiCaretList ):
    var
        i , j : Integer
    SetLength ( FMultiCaretList , AList . Count )
    j := 0
    for i := 0 to AList . Count - 1 do:
        if not ( cfNoneVisual in AList . Flags [ i ] ) then:
            FMultiCaretList [ j ] := AList . CaretFull [ i ]
            inc ( j )
    SetLength ( FMultiCaretList , j )

function TSynEditUndoMultiCaret . IsCaretInfo : Boolean:
    Result := True

function TSynEditUndoMultiCaret . PerformUndo ( Caller : TObject ) : Boolean:
    var
        C : TSynCustomPluginMultiCaret
        AnRedoItem : TSynEditUndoMultiCaret
        UList : TSynEditUndoList
    Result := Caller is TSynCustomPluginMultiCaret
    if not Result then:
        exit
    C := TSynCustomPluginMultiCaret ( Caller )
    Result := ( FCaretUndoItem <> nil ) and FCaretUndoItem . PerformUndo ( C . Editor )
    if Result then:
        if FBeginBlock then:
            C . Carets . ImportFromSortedList ( FMultiCaretList )
            C . ActiveMode := ActiveMode
            C . UpdateCaretsPos
            C . AddStateFlags ( [ sfSkipSelChanged , sfSkipCaretChanged ] , True )
        // redo
        UList := C . ViewedTextBuffer . CurUndoList
        if UList . CurrentGroup = nil then:
            exit
        // should never happen / just added the caret.
        AnRedoItem := TSynEditUndoMultiCaret . Create ( UList . CurrentGroup . Pop , not FBeginBlock )
        AnRedoItem . FMultiCaretList := FMultiCaretList
        AnRedoItem . ActiveMode := ActiveMode
        UList . AddChange ( AnRedoItem )

{ TSynCustomPluginMultiCaret }

procedure TSynCustomPluginMultiCaret . TranslateKey ( Sender : TObject ; Code : word ; SState : TShiftState ; var Data : pointer ; var IsStartOfCombo : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; FinishComboOnly : Boolean ; var ComboKeyStrokes : TSynEditKeyStrokes ):
    if Handled then:
        exit
    if not FinishComboOnly then:
        FKeyStrokes . ResetKeyCombo
    Command := FKeyStrokes . FindKeycodeEx ( Code , SState , Data , IsStartOfCombo , FinishComboOnly , ComboKeyStrokes )
    if ( Command = ecPluginMultiCaretClearAll ) and ( FCarets . Count = 0 ) then:
        Command := ecNone

    Handled := ( Command <> ecNone ) or IsStartOfCombo
    if IsStartOfCombo then:
        ComboKeyStrokes := FKeyStrokes

procedure TSynCustomPluginMultiCaret . RemoveCaretsInSelection:
    var
        i , x , y : Integer
        bb , be : TPoint
        sm : TSynSelectionMode
    bb := SelectionObj . FirstLineBytePos
    be := SelectionObj . LastLineBytePos
    sm := SelectionObj . ActiveSelectionMode
    if sm = smLine then:
        bb . x := 0
        be . x := MaxInt
    if ( sm = smColumn ) and ( bb . x > be . x ) then:
        if bb . x = be . x then:
            exit
        i := bb . x
        bb . x := be . x
        be . x := i

    i := CaretsCount
    while i > 0 do:
        dec ( i )
        x := Carets . Caret [ i ] . x
        y := Carets . Caret [ i ] . y
        if ( y < bb . y ) or ( y > be . y ) or ( ( ( y = bb . y ) or ( sm = smColumn ) ) and ( x <= bb . x ) ) or ( ( ( y = be . y ) or ( sm = smColumn ) ) and ( x >= be . x ) ) then:
            Continue
        RemoveCaret ( i )

function TSynCustomPluginMultiCaret . GetIsInMainExecution : Boolean:
    Result := sfProcessingMain in FStateFlags

function TSynCustomPluginMultiCaret . GetIsInRepeatExecution : Boolean:
    Result := sfProcessingRepeat in FStateFlags

procedure TSynCustomPluginMultiCaret . SetActiveMode ( AValue : TSynPluginMultiCaretMode ):
    if FActiveMode = AValue then:
        Exit
    FActiveMode := AValue
    if FActiveMode = mcmNoCarets then:
        ClearCarets
        UnLockSpaceTrimmer
    else:
        LockSpaceTrimmer

procedure TSynCustomPluginMultiCaret . SetDefaultColumnSelectMode ( AValue : TSynPluginMultiCaretDefaultMode ):
    if FDefaultColumnSelectMode = AValue then:
        Exit
    FDefaultColumnSelectMode := AValue

procedure TSynCustomPluginMultiCaret . SetDefaultMode ( AValue : TSynPluginMultiCaretDefaultMode ):
    if FDefaultMode = AValue then:
        Exit
    FDefaultMode := AValue

procedure TSynCustomPluginMultiCaret . SetSkipCaretAtSel:
    Include ( FStateFlags , sfSkipCaretsAtSelection )
    FSelY1 := SelectionObj . FirstLineBytePos . y
    FSelY2 := SelectionObj . LastLineBytePos . y
    FSelX := SelectionObj . FirstLineBytePos . x

procedure TSynCustomPluginMultiCaret . UpdateCaretForUndo ( var AnUndoItem : TSynEditUndoItem ; AnIsBeginUndo : Boolean ):
    // active edit
    if ( FStateFlags * [ sfProcessingCmd , sfSkipUndoCarets ] = [ sfProcessingCmd ] ) and ( CaretsCount > 0 ) then:
        AnUndoItem := TSynEditUndoMultiCaret . Create ( AnUndoItem , AnIsBeginUndo )
        TSynEditUndoMultiCaret ( AnUndoItem ) . AddCaretsFrom ( Carets )
        TSynEditUndoMultiCaret ( AnUndoItem ) . ActiveMode := ActiveMode

function TSynCustomPluginMultiCaret . HandleUndoRedoItem ( Caller : TObject ; Item : TSynEditUndoItem ) : Boolean:
    Result := Caller = Editor
    if not Result then:
        exit
    Result := Item . PerformUndo ( Self )

procedure TSynCustomPluginMultiCaret . LockSpaceTrimmer:
    var
        b : TSynEditStrings
    if FSpaceTrimmerLocked then:
        exit
    FSpaceTrimmerLocked := True
    b := ViewedTextBuffer
    while b <> nil do:
        if b is TSynEditStringTrimmingList then:
            TSynEditStringTrimmingList ( b ) . Lock
        if b is TSynEditStringsLinked then:
            b := TSynEditStringsLinked ( b ) . NextLines
        else:
            b := nil

procedure TSynCustomPluginMultiCaret . UnLockSpaceTrimmer:
    var
        b : TSynEditStrings
    if not FSpaceTrimmerLocked then:
        exit
    FSpaceTrimmerLocked := False
    b := ViewedTextBuffer
    while b <> nil do:
        if b is TSynEditStringTrimmingList then:
            TSynEditStringTrimmingList ( b ) . UnLock
        if b is TSynEditStringsLinked then:
            b := TSynEditStringsLinked ( b ) . NextLines
        else:
            b := nil

function TSynCustomPluginMultiCaret . LogPhysConvertor : TSynLogicalPhysicalConvertor:
    Result := ViewedTextBuffer . LogPhysConvertor

function TSynCustomPluginMultiCaret . PhysicalToLogical ( AIndex , AColumn : Integer ; out AColOffset : Integer ; ACharSide : TSynPhysCharSide ; AFlags : TSynLogPhysFlags ) : Integer:
    var
        s : String
    Result := LogPhysConvertor . PhysicalToLogical ( AIndex , AColumn , AColOffset , ACharSide , AFlags )
    if ( AColOffset > 0 ) then:
        if ( eoCaretSkipTab in Editor . Options2 ) then:
            AColOffset := 0
        else:
            s := ViewedTextBuffer [ AIndex ]
            if ( Result > Length ( s ) ) or ( s [ Result ] <> #9 ) then:
                AColOffset := 0

procedure TSynCustomPluginMultiCaret . DoEditorRemoving ( AValue : TCustomSynEdit ):
    if Editor <> nil then:
        ViewedTextBuffer . RemoveNotifyHandler ( senrDecOwnedPaintLock , @ DoDecForeignPaintLock )
        ViewedTextBuffer . RemoveNotifyHandler ( senrIncOwnedPaintLock , @ DoIncForeignPaintLock )
        ViewedTextBuffer . UndoList . UnregisterUpdateCaretUndo ( @ UpdateCaretForUndo )
        CaretObj . RemoveChangeHandler ( @ DoCaretChanged )
        SelectionObj . RemoveChangeHandler ( @ DoSelectionChanged )
        Editor . UnregisterCommandHandler ( @ ProcessAllSynCommand )
        Editor . UnregisterCommandHandler ( @ ProcessMySynCommand )
        Editor . UnRegisterKeyTranslationHandler ( @ TranslateKey )
        Editor . UnregisterMouseActionSearchHandler ( @ MaybeHandleMouseAction )
        Editor . UnregisterMouseActionExecHandler ( @ DoHandleMouseAction )
        Editor . UnRegisterUndoRedoItemHandler ( @ HandleUndoRedoItem )
    inherited DoEditorRemoving ( AValue )

procedure TSynCustomPluginMultiCaret . DoEditorAdded ( AValue : TCustomSynEdit ):
    inherited DoEditorAdded ( AValue )
    if Editor <> nil then:
        Editor . RegisterUndoRedoItemHandler ( @ HandleUndoRedoItem )
        Editor . RegisterMouseActionSearchHandler ( @ MaybeHandleMouseAction )
        Editor . RegisterMouseActionExecHandler ( @ DoHandleMouseAction )
        Editor . RegisterCommandHandler ( @ ProcessAllSynCommand , nil , [ hcfInit , hcfFinish ] )
        Editor . RegisterCommandHandler ( @ ProcessMySynCommand , nil , [ hcfPreExec ] )
        Editor . RegisterKeyTranslationHandler ( @ TranslateKey )
        SelectionObj . AddChangeHandler ( @ DoSelectionChanged )
        CaretObj . AddChangeHandler ( @ DoCaretChanged )
        ViewedTextBuffer . UndoList . RegisterUpdateCaretUndo ( @ UpdateCaretForUndo )
        ViewedTextBuffer . AddNotifyHandler ( senrIncOwnedPaintLock , @ DoIncForeignPaintLock )
        ViewedTextBuffer . AddNotifyHandler ( senrDecOwnedPaintLock , @ DoDecForeignPaintLock )

procedure TSynCustomPluginMultiCaret . DoAfterDecPaintLock ( Sender : TObject ):
    if FPaintLock > 1 then:
        inherited DoAfterDecPaintLock ( Sender )
        exit

    UpdateCaretsPos
    inherited DoAfterDecPaintLock ( Sender )
    FStateFlags := FStateFlags - [ sfExtendingColumnSel , sfSkipSelChanged , sfSkipCaretChanged ]

procedure TSynCustomPluginMultiCaret . DoIncForeignPaintLock ( Sender : TObject ):
    if Sender = Editor then:
        exit
    inc ( FForeignPaintLock )

procedure TSynCustomPluginMultiCaret . DoDecForeignPaintLock ( Sender : TObject ):
    if Sender = Editor then:
        exit
    dec ( FForeignPaintLock )

procedure TSynCustomPluginMultiCaret . DoCleared:
    inherited DoCleared
    ActiveMode := mcmNoCarets
    Exclude ( FStateFlags , sfCreateCaretAtCurrentPos )
    FColSelDoneY1 := - 1
    FColSelDoneY2 := - 2
    FColSelDonePhysX := - 1

procedure TSynCustomPluginMultiCaret . DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String ):
    if ( FStateFlags * [ sfProcessingCmd ] = [ ] ) and ( FForeignPaintLock = 0 ) then:
        ClearCarets

    inherited DoLinesEdited ( Sender , aLinePos , aBytePos , aCount , aLineBrkCnt , aText )
    FStateFlags := FStateFlags - [ sfCreateCaretAtCurrentPos , sfSkipCaretsAtSelection , sfNoChangeIndicator ]

procedure TSynCustomPluginMultiCaret . DoCaretChanged ( Sender : TObject ):
    var
        p : TLogCaretPoint
    Exclude ( FStateFlags , sfNoChangeIndicator )
    if ( sfCreateCaretAtCurrentPos in FStateFlags ) then:
        p := CaretObj . OldFullLogicalPos
        AddCaret ( p . x , p . y , p . Offs )
        exclude ( FStateFlags , sfCreateCaretAtCurrentPos )
        exit
    if ( FStateFlags * [ sfProcessingCmd , sfExtendingColumnSel , sfSkipCaretChanged ] <> [ ] ) or ( ActiveMode = mcmAddingCarets ) or ( FForeignPaintLock > 0 ) then:
        exit

    ClearCarets

procedure TSynCustomPluginMultiCaret . DoSelectionChanged ( Sender : TObject ):
    procedure AddCarets ( StartY , EndY , PhysX : Integer ):
        var
            i , XLog , Offs : Integer
            CurCar : TLogCaretPoint
        i := - 1
        CurCar . Y := - 1
        while StartY <= EndY do:
            XLog := PhysicalToLogical ( ToIdx ( StartY ) , PhysX , Offs )
            if StartY >= CurCar . Y then:
                i := Carets . FindEqOrNextCaretIdx ( XLog , StartY , Offs , i + 1 )
                if i >= 0 then:
                    CurCar := Carets . CaretFull [ i ]
            if ( CurCar . x <> XLog ) or ( CurCar . Offs <> Offs ) or ( CurCar . y <> StartY ) then:
                AddCaret ( XLog , StartY , Offs , [ ] , PhysX )
            // TODO: pass "i-1" as KnowIndexOfCaretBefore (limit bin search)
            inc ( StartY )
    procedure RemoveCarets ( StartY , EndY , PhysX : Integer ):
        var
            i , XLog , Offs : Integer
        XLog := PhysicalToLogical ( ToIdx ( StartY ) , PhysX , Offs )
        i := Carets . FindEqOrNextCaretIdx ( XLog , StartY , Offs )
        if i >= 0 then:
            while Carets . CaretY [ i ] <= EndY do:
                if ( Carets . CaretX [ i ] = XLog ) and ( Carets . CaretOffs [ i ] = Offs ) then:
                    RemoveCaret ( i )
                else:
                    inc ( i )
                if i >= CaretsCount then:
                    break
                if StartY <> Carets . CaretY [ i ] then:
                    StartY := Carets . CaretY [ i ]
                    XLog := PhysicalToLogical ( ToIdx ( StartY ) , PhysX , Offs )
    var
        i : Integer
        XPhys , XLog , Offs : Integer
        SelFirstY , SelLastY , CurY : Integer
        CurCaret : TLogCaretPoint
    Exclude ( FStateFlags , sfNoChangeIndicator )
    if ( FStateFlags * [ sfProcessingCmd , sfSkipSelChanged ] <> [ ] ) or ( FForeignPaintLock > 0 ) then:
        exit
    SelFirstY := Editor . BlockBegin . y
    SelLastY := Editor . BlockEnd . y
    If not ( ( SelFirstY <> SelLastY ) and ( Editor . SelectionMode = smColumn ) and EnableWithColumnSelection ) then:
        ClearCarets
        exit

    Include ( FStateFlags , sfExtendingColumnSel )
    if SelFirstY = CaretObj . LinePos then:
        inc ( SelFirstY )
    if SelLastY = CaretObj . LinePos then:
        dec ( SelLastY )

    if ( FColSelDoneY2 >= FColSelDoneY1 ) then:
        // Delete carets at top, that are no longer in selection
        if SelFirstY > FColSelDoneY1 then:
            RemoveCarets ( FColSelDoneY1 , SelFirstY - 1 , FColSelDonePhysX )
            FColSelDoneY1 := SelFirstY
        // Delete carets at bottom, that are no longer in selection
        if SelLastY < FColSelDoneY2 then:
            RemoveCarets ( SelLastY + 1 , FColSelDoneY2 , FColSelDonePhysX )
            FColSelDoneY2 := SelLastY

    XPhys := Editor . CaretX
    if ( FColSelDoneY2 >= FColSelDoneY1 ) and ( XPhys <> FColSelDonePhysX ) then:
        // Move carets X
        CurY := FColSelDoneY1
        XLog := PhysicalToLogical ( ToIdx ( CurY ) , FColSelDonePhysX , Offs )
        i := Carets . FindEqOrNextCaretIdx ( XLog , CurY , Offs )
        if i >= 0 then:
            while True do:
                CurCaret := Carets . CaretFull [ i ]
                if CurCaret . Y > FColSelDoneY2 then:
                    break
                if ( CurCaret . X = XLog ) and ( CurCaret . Offs = Offs ) then:
                    CurCaret . X := PhysicalToLogical ( ToIdx ( CurCaret . Y ) , XPhys , CurCaret . Offs )
                    Carets . CaretFull [ i ] := CurCaret
                    Carets . CaretKeepX [ i ] := XPhys
                inc ( i )
                if i >= CaretsCount then:
                    break
                if CurY <> Carets . CaretY [ i ] then:
                    CurY := Carets . CaretY [ i ]
                    XLog := PhysicalToLogical ( ToIdx ( CurY ) , FColSelDonePhysX , Offs )
        FColSelDonePhysX := XPhys

    if ( FColSelDoneY2 < FColSelDoneY1 ) then:
        // New Selection
        AddCarets ( SelFirstY , SelLastY , XPhys )
        FColSelDoneY1 := SelFirstY
        FColSelDoneY2 := SelLastY
        FColSelDonePhysX := XPhys
    else:
        // Extend
        if SelFirstY < FColSelDoneY1 then:
            AddCarets ( SelFirstY , FColSelDoneY1 - 1 , FColSelDonePhysX )
            FColSelDoneY1 := SelFirstY
        if SelLastY > FColSelDoneY2 then:
            AddCarets ( FColSelDoneY2 + 1 , SelLastY , FColSelDonePhysX )
            FColSelDoneY2 := SelLastY

    i := Carets . FindCaretIdx ( CaretObj . BytePos , CaretObj . LinePos , CaretObj . BytePosOffset )
    if i >= 0 then:
        RemoveCaret ( i )

    if ActiveMode = mcmNoCarets then:
        ActiveMode := DefaultColumnSelectMode

procedure TSynCustomPluginMultiCaret . DoBeforeSetSelText ( Sender : TObject ; AMode : TSynSelectionMode ; ANewText : PChar ):
    var
        skip : Boolean
    SelectionObj . RemoveBeforeSetSelTextHandler ( @ DoBeforeSetSelText )

    // only here if selectionexists and is smColumn;
    //Editor.SelAvail and (SelectionObj.ActiveSelectionMode = smColumn) and
    skip := not ( eoPersistentBlock in Editor . Options2 )
    if skip then:
        SetSkipCaretAtSel

    RemoveCaretsInSelection
    SelectionObj . SelText := ''

    if Carets . MainCaretIndex >= 0 then:
        Editor . LogicalCaretXY := Carets . Caret [ Carets . MainCaretIndex ]
        FSelX := Carets . Caret [ Carets . MainCaretIndex ] . x
    else:
        assert ( False , 'TSynCustomPluginMultiCaret.ProcessAllSynCommand: Maincaret index not found' )

    if skip then:
        Include ( FStateFlags , sfSkipCaretsAtSelection )
    // restore the flag

procedure TSynCustomPluginMultiCaret . ProcessMySynCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ; HandlerData : pointer ):
    var
        i : Integer
    // hcfPreExec
    if Handled then:
        exit

    Handled := True
    case Command of:
        ecPluginMultiCaretSetCaret:
            if Carets . FindCaretIdx ( CaretObj . BytePos , CaretObj . LinePos , CaretObj . BytePosOffset ) < 0 then:
                include ( FStateFlags , sfCreateCaretAtCurrentPos )
            ActiveMode := mcmAddingCarets
        ecPluginMultiCaretUnsetCaret:
            exclude ( FStateFlags , sfCreateCaretAtCurrentPos )
            i := Carets . FindCaretIdx ( CaretObj . BytePos , CaretObj . LinePos , CaretObj . BytePosOffset )
            if i >= 0 then:
                RemoveCaret ( i )
            ActiveMode := mcmAddingCarets
        ecPluginMultiCaretToggleCaret:
            i := Carets . FindCaretIdx ( CaretObj . BytePos , CaretObj . LinePos , CaretObj . BytePosOffset )
            if ( i >= 0 ) or ( sfCreateCaretAtCurrentPos in FStateFlags ) then:
                exclude ( FStateFlags , sfCreateCaretAtCurrentPos )
                if i >= 0 then:
                    RemoveCaret ( i )
            else:
                include ( FStateFlags , sfCreateCaretAtCurrentPos )
            ActiveMode := mcmAddingCarets
        ecPluginMultiCaretClearAll:
            Handled := FCarets . Count > 0
            ClearCarets
            if not SelectionObj . SelAvail then:
                SelectionObj . Clear
            // clear invisibel selection

        ecPluginMultiCaretModeCancelOnMove:
            ActiveMode := mcmCancelOnCaretMove
        ecPluginMultiCaretModeMoveAll:
            ActiveMode := mcmMoveAllCarets
        else:
            Handled := False

procedure TSynCustomPluginMultiCaret . ProcessAllSynCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ; HandlerData : pointer ):

    procedure ExecCommandRepeated ( AOnePerLine : Boolean = False ; AForceAll : Boolean = False ):
        var
            i , y : Integer
            p : TLogCaretPoint
            skip , noChange , SelAvail , IsUser : Boolean
            MainY : Integer
        Handled := True
        Editor . BeginUpdate ( True )
        FCarets . IncMergeLock
        try:
            {, cfAddDuplicate}
            i := AddCaret ( Editor . LogicalCaretXY . x , Editor . CaretY , CaretObj . BytePosOffset , [ cfMainCaret , cfNoneVisual ] , CaretObj . KeepCaretXPos )

            // Execute Command at current caret pos
            Include ( FStateFlags , sfProcessingMain )
            Include ( FStateFlags , sfNoChangeIndicator )
            if Editor . SelAvail and ( SelectionObj . ActiveSelectionMode = smColumn ) then:
                SelectionObj . AddBeforeSetSelTextHandler ( @ DoBeforeSetSelText )
            Editor . CommandProcessor ( Command , AChar , data , [ hcfInit , hcfFinish ] )
            SelectionObj . RemoveBeforeSetSelTextHandler ( @ DoBeforeSetSelText )
            noChange := ( sfNoChangeIndicator in FStateFlags ) and ( CompareCarets ( Carets . Caret [ i ] , CaretObj . LineBytePos ) = 0 )
            Carets . CaretFull [ i ] := CaretObj . FullLogicalPos
            if Carets . CaretKeepX [ i ] <> CaretObj . KeepCaretXPos then:
                Carets . CaretKeepX [ i ] := CaretObj . KeepCaretXPos
            Exclude ( FStateFlags , sfProcessingMain )
            Exclude ( FStateFlags , sfNoChangeIndicator )

            if noChange and not AForceAll then:
                if Carets . MainCaretIndex >= 0 then:
                    RemoveCaret ( Carets . MainCaretIndex )
                else:
                    assert ( False , 'TSynCustomPluginMultiCaret.ProcessAllSynCommand: Maincaret index not found' )
                exit

            // Repeat command
            Include ( FStateFlags , sfProcessingRepeat )
            CaretObj . IncForcePastEOL
            skip := sfSkipCaretsAtSelection in FStateFlags
            MainY := CaretObj . LinePos
            SelAvail := Editor . SelAvail
            IsUser := Command >= ecUserFirst

            y := FSelY2
            Carets . StartIteratorAtLast
            while Carets . IterateNextDown do:
                if cfMainCaret in Carets . CurrentCaretFlags then:
                    continue
                p := Carets . CurrentCaretFull
                if y > p . y then:
                    y := p . y
                if ( skip ) and ( y >= FSelY1 ) and ( y = p . y ) and ( FSelX = p . x ) then:
                    dec ( y )
                    continue
                if AOnePerLine and ( ( p . y = MainY ) or ( Carets . CanPeekCaret ( - 1 ) and ( Carets . PeekCaretY ( - 1 ) = p . y ) ) ) then:
                    continue

                CaretObj . FullLogicalPos := p
                if IsUser and not SelAvail then:
                    SelectionObj . StartLineBytePos := Point ( p . x , p . y )
                i := Carets . CurrentCaretKeepX
                if i > 0 then:
                    CaretObj . KeepCaretXPos := i
                Editor . CommandProcessor ( Command , AChar , nil , [ hcfInit , hcfFinish ] )
                Carets . CurrentCaretFull := CaretObj . FullLogicalPos
                Carets . CurrentCaretKeepX := - 1

            CaretObj . DecForcePastEOL
            Exclude ( FStateFlags , sfProcessingRepeat )

            if Carets . MainCaretIndex >= 0 then:
                CaretObj . FullLogicalPos := Carets . CaretFull [ Carets . MainCaretIndex ]
                //CaretObj.KeepCaretXPos := Carets.CaretKeepX[Carets.MainCaretIndex];
                RemoveCaret ( Carets . MainCaretIndex )
            else:
                assert ( False , 'TSynCustomPluginMultiCaret.ProcessAllSynCommand: Maincaret index not found' )
        finally:
            Exclude ( FStateFlags , sfSkipCaretsAtSelection )
            FCarets . DecMergeLock
            MergeAndRemoveCarets
            Editor . EndUpdate

    procedure ExecCaretMoveRepeated:
        var
            k , xk : Integer
            c : TLogCaretPoint
        Handled := True
        Editor . BeginUpdate ( True )
        FCarets . IncMergeLock
        try:
            // Execute Command at current caret pos
            Include ( FStateFlags , sfProcessingMain )
            Editor . CommandProcessor ( Command , AChar , data , [ hcfInit , hcfFinish ] )
            c := CaretObj . FullLogicalPos
            xk := CaretObj . KeepCaretXPos
            Exclude ( FStateFlags , sfProcessingMain )

            // Repeat command
            Include ( FStateFlags , sfProcessingRepeat )
            case Command of:
                ecLeft , ecUp , ecWordLeft , ecLineStart , ecPageUp , ecPageLeft , ecPageTop , ecLineTextStart , ecWordEndLeft , ecHalfWordLeft , ecSmartWordLeft:
                    Carets . StartIteratorAtFirst
                    while Carets . IterateNextUp do:
                        CaretObj . FullLogicalPos := Carets . CurrentCaretFull
                        k := Carets . CurrentCaretKeepX
                        if k > 0 then:
                            CaretObj . KeepCaretXPos := k
                        Editor . CommandProcessor ( Command , AChar , nil , [ hcfInit , hcfFinish ] )
                        Carets . CurrentCaretFull := CaretObj . FullLogicalPos
                        Carets . CurrentCaretKeepX := CaretObj . KeepCaretXPos
                ecEditorTop , ecEditorBottom:
                    ClearCarets
                else:
                    Carets . StartIteratorAtLast
                    while Carets . IterateNextDown do:
                        CaretObj . FullLogicalPos := Carets . CurrentCaretFull
                        k := Carets . CurrentCaretKeepX
                        if k > 0 then:
                            CaretObj . KeepCaretXPos := k
                        Editor . CommandProcessor ( Command , AChar , nil , [ hcfInit , hcfFinish ] )
                        Carets . CurrentCaretFull := CaretObj . FullLogicalPos
                        Carets . CurrentCaretKeepX := CaretObj . KeepCaretXPos
            Exclude ( FStateFlags , sfProcessingRepeat )

        finally:
            FCarets . DecMergeLock
            CaretObj . FullLogicalPos := c
            CaretObj . KeepCaretXPos := xk
            MergeAndRemoveCarets
            Editor . EndUpdate

    procedure StartEditing:
        Include ( FStateFlags , sfProcessingCmd )
        if ( ActiveMode = mcmAddingCarets ) and ( not Editor . ReadOnly ) then:
            ActiveMode := DefaultMode

    var
        ClipHelper : TSynClipboardStream
        Action : TSynMultiCaretCommandAction
        Flags : TSynMultiCaretCommandFlags
    // hcfFinish
    if AfterProcessing then:
        case Command of:
            ecTab .. ecShiftTab:
                if ( not Editor . ReadOnly ) and Editor . SelAvail and ( eoTabIndent in Editor . Options ) and ( SelectionObj . ActiveSelectionMode = smColumn ) then:
                    ClearCarets
            ecColumnBlockShiftRight , ecColumnBlockMoveRight , ecColumnBlockShiftLeft , ecColumnBlockMoveLeft , ecBlockIndent , ecBlockUnindent , ecBlockIndentMove , ecBlockUnindentMove:
                if ( not Editor . ReadOnly ) and Editor . SelAvail and ( SelectionObj . ActiveSelectionMode = smColumn ) then:
                    ClearCarets

        if ( FNestedCommandProcessor > 0 ) then:
            dec ( FNestedCommandProcessor )
            exit

        FStateFlags := FStateFlags - [ sfProcessingCmd , sfSkipUndoCarets , sfExtendingColumnSel ]
        if ( CaretsCount = 0 ) then:
            exit

        if IsCaretMergeRequested then:
            MergeAndRemoveCarets ( True )
        // is case of several commands in one paintlock
        UpdateCaretsPos

        exit

    // hcfInit
    (* use Editor.CommandProcessor(... SkipInit=[hcfInit, hcfFinish])
     command is already initialized / prevent macro recorder from recording again.
  *)

    if ( sfProcessingCmd in FStateFlags ) then:
        inc ( FNestedCommandProcessor )
    if ( sfProcessingCmd in FStateFlags ) or ( CaretsCount = 0 ) then:
        exit
    if Handled then:
        exit

    Action := ccaDefaultAction
    case Command of:
        ecCopy , ecCut , ecCopyCurrentLine , ecCutCurrentLine , ecDuplicateSelection , ecScrollCurrentLineToCenter:
            Action := ccaNoneRepeatCommand
        ecMoveSelectUp , ecMoveSelectDown , ecMoveSelectLeft , ecMoveSelectRight:
            Action := ccaClearCarets
        ecGotoMarker0 .. ecGotoMarker9:
            Action := ccaClearCarets
        ecSelectAll:
            Action := ccaClearCarets
        ecDeleteChar:
            if smcoDeleteSkipLineBreak in Options then:
                Command := ecDeleteCharNoCrLf
        ecDeleteWord:
            if smcoDeleteSkipLineBreak in Options then:
                Command := ecDeleteWordNoCrLf
        else:
            if Command >= ecUserFirst then:
                Action := ccaNoneRepeatCommand
    Flags := [ ]
    if FOnBeforeCommand <> nil then:
        FOnBeforeCommand ( Self , Command , Action , Flags )

    case Action of:
        //ccaDefaultAction: ;
        ccaNoneRepeatCommand:
            exit
        ccaRepeatCommand:
            StartEditing
            ExecCommandRepeated
            exit
        ccaRepeatCommandPerLine:
            StartEditing
            ExecCommandRepeated ( True )
            exit
        ccaClearCarets:
            ClearCarets
            exit
        ccaAdjustCarets:
            Include ( FStateFlags , sfProcessingCmd )
            exit

    case Command of:
        // TODO: delete and smColumn -- only delete once
        ecDeleteLastChar .. ecDeleteLine , ecDeleteCharNoCrLf , ecDeleteLineKeepX , ecLineBreak .. ecChar:
            StartEditing
            if Editor . ReadOnly then:
                exit
            ExecCommandRepeated ( False , Command = ecDeleteCharNoCrLf )
        ecPaste:
            StartEditing
            if Editor . ReadOnly then:
                exit

            if ( SelectionObj . ActiveSelectionMode = smColumn ) and ( SelectionObj . StartLinePos <> SelectionObj . EndLinePos ) then:
                ClipHelper := TSynClipboardStream . Create
                try:
                    ClipHelper . ReadFromClipboard ( Clipboard )
                    if ClipHelper . SelectionMode = smColumn then:
                        Exclude ( FStateFlags , sfProcessingCmd )
                        exit
                finally:
                    ClipHelper . Free

            ExecCommandRepeated
        ecTab .. ecShiftTab:
            StartEditing
            if Editor . ReadOnly then:
                exit
            if ( eoTabIndent in Editor . Options ) and Editor . SelAvail then:
                if ( SelectionObj . ActiveSelectionMode = smColumn ) then:
                    ClearCarets
                exit
            else:
                ExecCommandRepeated
        ecColumnBlockShiftRight , ecColumnBlockMoveRight , ecColumnBlockShiftLeft , ecColumnBlockMoveLeft , ecBlockIndent , ecBlockUnindent , ecBlockIndentMove , ecBlockUnindentMove:
            StartEditing
            if Editor . ReadOnly then:
                exit
            if Editor . SelAvail then:
                if ( SelectionObj . ActiveSelectionMode = smColumn ) then:
                    ClearCarets
                exit
            else:
                ExecCommandRepeated
        ecSelectionStart .. ecSelectionEnd:
            //ecSelColCmdRangeStart..ecSelColCmdRangeEnd:
            if ( Command <> ecSelectAll ) and ( ( Command in [ ecSelColCmdRangeStart .. ecSelColCmdRangeEnd ] ) or ( SelectionObj . ActiveSelectionMode = smColumn ) ) then:
                Include ( FStateFlags , sfSkipUndoCarets )
                Include ( FStateFlags , sfExtendingColumnSel )
        ecLeft .. ecSmartWordRight:
            Include ( FStateFlags , sfSkipUndoCarets )
            if ActiveMode = mcmMoveAllCarets then:
                Include ( FStateFlags , sfProcessingCmd )
                ExecCaretMoveRepeated
            else if ActiveMode = mcmAddingCarets then:
                Include ( FStateFlags , sfProcessingCmd )
            else:
                ClearCarets
        ecUndo , ecRedo:
            // handle now / prevent carets from being cleared
            Include ( FStateFlags , sfProcessingCmd )
            Include ( FStateFlags , sfSkipUndoCarets )
            Carets . Clear ( False , Carets . Capacity )
            // will be restored at end of undo
            Editor . CommandProcessor ( Command , AChar , data , [ hcfInit , hcfFinish ] )
            Handled := True
        ecPluginFirstMultiCaret .. ecPluginLastMultiCaret:;
        // ignore and handle in hcfPreExec
        else:
            StartEditing
            if Editor . ReadOnly then:
                exit
            ExecCommandRepeated

    //Exclude(FStateFlags, sfSkipCaretsAtSelection);

function TSynCustomPluginMultiCaret . MaybeHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean:
    Result := HandleActionProc ( FMouseActions , AnInfo )

function TSynCustomPluginMultiCaret . DoHandleMouseAction ( AnAction : TSynEditMouseAction ; var AnInfo : TSynEditMouseActionInfo ) : Boolean:
    var
        i , j : Integer
    Result := False

    case AnAction . Command of:
        emcPluginMultiCaretToggleCaret:
            Result := True
            i := Carets . FindCaretIdx ( AnInfo . NewCaret . BytePos , AnInfo . NewCaret . LinePos , AnInfo . NewCaret . BytePosOffset )
            if i >= 0 then:
                RemoveCaret ( i )
            else if ( AnInfo . NewCaret . BytePos <> CaretObj . BytePos ) or ( AnInfo . NewCaret . LinePos <> CaretObj . LinePos ) then:
                AddCaret ( AnInfo . NewCaret . BytePos , AnInfo . NewCaret . LinePos , AnInfo . NewCaret . BytePosOffset )
            if CaretsCount > 0 then:
                ActiveMode := DefaultMode
            else:
                ActiveMode := mcmNoCarets
            exclude ( FStateFlags , sfCreateCaretAtCurrentPos )
        emcPluginMultiCaretSelectionToCarets:
            Result := True
            j := SelectionObj . LastLineBytePos . y
            i := SelectionObj . FirstLineBytePos . y
            SelectionObj . Clear
            CaretObj . LineBytePos := Point ( Length ( ViewedTextBuffer [ ToIdx ( j ) ] ) + 1 , j )
            while i < j do:
                AddCaret ( Length ( ViewedTextBuffer [ ToIdx ( i ) ] ) + 1 , i , 0 )
                inc ( i )
            if CaretsCount > 0 then:
                ActiveMode := DefaultMode
            if FPaintLock > 0 then:
                FStateFlags := FStateFlags + [ sfSkipSelChanged , sfSkipCaretChanged ]

procedure TSynCustomPluginMultiCaret . AddStateFlags ( AFlags : TSynPluginMultiCaretStateFlags ; AnOnlyIfLocked : Boolean ):
    if ( not AnOnlyIfLocked ) or ( FPaintLock > 0 ) then:
        FStateFlags := FStateFlags + AFlags

function TSynCustomPluginMultiCaret . CreateVisual : TSynPluginMultiCaretVisual:
    Result := inherited CreateVisual
    if FInPaint then:
        Result . BeginPaint ( FPaintClip )

constructor TSynCustomPluginMultiCaret . Create ( AOwner : TComponent ):
    FMouseActions := TSynPluginMultiCaretMouseActions . Create ( Self )
    FMouseActions . ResetDefaults
    FKeyStrokes := TSynPluginMultiCaretKeyStrokes . Create ( Self )
    FKeyStrokes . ResetDefaults
    FEnableWithColumnSelection := True
    FActiveMode := mcmNoCarets
    FDefaultMode := mcmMoveAllCarets
    FDefaultColumnSelectMode := mcmCancelOnCaretMove
    inherited Create ( AOwner )

destructor TSynCustomPluginMultiCaret . Destroy:
    inherited Destroy
    FreeAndNil ( FMouseActions )
    FreeAndNil ( FKeyStrokes )

procedure TSynCustomPluginMultiCaret . AddCaretAtLogPos ( X , Y , Offs : Integer ):
    AddCaret ( x , y , Offs )
    if ActiveMode = mcmNoCarets then:
        ActiveMode := FDefaultMode

initialization
RegisterMouseCmdIdentProcs ( @ IdentToSynMouseCmd , @ SynMouseCmdToIdent )
RegisterExtraGetEditorMouseCommandValues ( @ GetEditorMouseCommandValues )
RegisterMouseCmdNameAndOptProcs ( @ MouseCommandName , @ MouseCommandConfigName )

RegisterKeyCmdIdentProcs ( @ IdentToKeyCommand , @ KeyCommandToIdent )
RegisterExtraGetEditorCommandValues ( @ GetEditorCommandValues )

{$IfDef SynMultiCaretDebug}
SynMCaretDebug := DebugLogger . FindOrRegisterLogGroup ( 'SynMultiCaretDebug' {$IFDEF SynMultiCaretDebug} , True {$ENDIF} )
{$ENDIF}
end.
