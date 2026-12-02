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
unit SynPluginSyncronizedEditBase

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , StrUtils , SynEditMiscClasses , SynEdit , SynEditMarkup , SynEditMiscProcs , LazSynEditText , SynEditTextTrimmer , SynEditKeyCmds , SynEditTextBase , LazUTF8 , LazEditMiscProcs , LazEditTextAttributes , LazEditHighlighter

type

    { TSynPluginSyncronizedEditCell }

    TSynPluginSyncronizedEditCell = class:
        private
        FFirstInGroup : Boolean
        FLogStart , FLogEnd : TPoint
        FGroup : Integer
        public
        constructor Create
        procedure Assign ( Src : TSynPluginSyncronizedEditCell ); reintroduce;
        property LogStart : TPoint read FLogStart write FLogStart
        property LogEnd : TPoint read FLogEnd write FLogEnd
        property Group : Integer read FGroup write FGroup
        property FirstInGroup : Boolean read FFirstInGroup write FFirstInGroup

    TSynPluginSyncronizedEditCellChangedEvent = procedure ( aIndex : Integer ; aOldVal , aNewVal : TSynPluginSyncronizedEditCell ) of object

    { TSynPluginSyncronizedEditList }

    TSynPluginSyncronizedEditList = class:
        private
        FCells : Array of TSynPluginSyncronizedEditCell
        FOnCellChange : TSynPluginSyncronizedEditCellChangedEvent
        function GetCell ( aIndex : Integer ) : TSynPluginSyncronizedEditCell
        function GetGroupCell ( aGroup , aIndex : Integer ) : TSynPluginSyncronizedEditCell
        procedure SetCell ( aIndex : Integer ; const AValue : TSynPluginSyncronizedEditCell )
        protected
        // For Markup
        property OnCellChange : TSynPluginSyncronizedEditCellChangedEvent read FOnCellChange write FOnCellChange
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function Add ( aCell : TSynPluginSyncronizedEditCell ; AnAddSorted : Boolean = False ) : Integer
        // only add sorted
        function AddNew : TSynPluginSyncronizedEditCell; virtual;
        procedure Delete ( aIndex : Integer )
        function IndexOf ( aCell : TSynPluginSyncronizedEditCell ) : Integer
        function IndexOf ( aX , aY : Integer ; IncludeLast : Boolean = False ; aCurrentCellIdx : Integer = - 1 ) : Integer
        function IndexOfNext ( aX , aY : Integer ; IncludeLast : Boolean = False ; aCurrentCellIdx : Integer = - 1 ) : Integer
        function IsInCell ( aX , aY , ACellIdx : Integer ; IncludeLast : Boolean = False ) : Boolean
        function Count : Integer
        function GroupCount ( aGroup : Integer ) : Integer
        property Cell [ aIndex : Integer ] : TSynPluginSyncronizedEditCell read GetCell write SetCell
        default
        property GroupCell [ aGroup , aIndex : Integer ] : TSynPluginSyncronizedEditCell read GetGroupCell

    { TSynPluginSyncronizedEditMarkupBase }

    TSynPluginSyncronizedEditMarkupBase = class ( TSynEditMarkup ):
        private
        FCells : TSynPluginSyncronizedEditList
        procedure SetCells ( const AValue : TSynPluginSyncronizedEditList )
        protected
        procedure CellChanged ( aIndex : Integer ; aOldVal , aNewVal : TSynPluginSyncronizedEditCell ); virtual; abstract;
        function OwnedByMgr : Boolean; override;
        procedure DoEnabledChanged ( Sender : TObject ); override;
        property Cells : TSynPluginSyncronizedEditList read FCells write SetCells
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        procedure DoInvalidate

    { TSynPluginSyncronizedEditMarkup }

    TSynPluginSyncronizedEditMarkup = class ( TSynPluginSyncronizedEditMarkupBase ):
        private
        FCurrentCell : Integer
        fMarkupInfoCurrent : TLazEditHighlighterAttributesModifier
        fMarkupInfoSync : TLazEditHighlighterAttributesModifier
        FPreparedRow : Integer
        FPreparedCellFrom , FPreparedCellTo : Integer
        FPreparedCellTop , FPreparedCellBottom : Integer
        procedure SetCurrentCell ( const AValue : Integer )
        protected
        procedure CellChanged ( aIndex : Integer ; aOldVal , aNewVal : TSynPluginSyncronizedEditCell ); override;
        property CurrentCell : Integer read FCurrentCell write SetCurrentCell
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        function GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier; override;
        procedure GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ); override;
        Procedure PrepareMarkupForRow ( aRow : Integer ); override;
        Procedure EndMarkup; override;
        property MarkupInfoCurrent : TLazEditHighlighterAttributesModifier read fMarkupInfoCurrent
        property MarkupInfoSync : TLazEditHighlighterAttributesModifier read fMarkupInfoSync

    { TSynPluginSyncronizedEditMarkupArea }

    TSynPluginSyncronizedEditMarkupArea = class ( TSynPluginSyncronizedEditMarkupBase ):
        private
        FCellIdForArea : Integer
        protected
        procedure CellChanged ( aIndex : Integer ; aOldVal , aNewVal : TSynPluginSyncronizedEditCell ); override;
        public
        function GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier; override;
        procedure GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ); override;
        property CellGroupForArea : Integer read FCellIdForArea write FCellIdForArea

    TSynPluginSyncronizedEditBase = class

    { TSynPluginSyncronizedEditUndoCurrentCell }

    TSynPluginSyncronizedEditUndoCurrentCell = class ( TSynEditUndoItem ):
        private
        FCurrentCell : Integer
        FOwner : TSynPluginSyncronizedEditBase
        protected
        function IsEqualContent ( AnItem : TSynEditUndoItem ) : Boolean; override;
        function DebugString : String; override;
        public
        //function IsCaretInfo: Boolean; override; // TODO: maybe indicator for TSynEditUndoGroup.HasUndoInfo
        constructor Create ( ACurrentCell : Integer ; AOwner : TSynPluginSyncronizedEditBase )
        function PerformUndo ( Caller : TObject ) : Boolean; override;

    { TSynPluginSyncronizedEditChangeAction }

    TSynPluginSyncronizedEditChangeAction = record:
        CellIndex : Integer
        cLinePos , cCharPos , Count , LineBrkCount : Integer
        Text : String

    { TSynPluginSyncronizedEditChangeList }

    TSynPluginSyncronizedEditChangeList = class:
        private
        FList : array of TSynPluginSyncronizedEditChangeAction
        FCount : Integer
        function GetItems ( Index : Integer ) : TSynPluginSyncronizedEditChangeAction
        public
        procedure Clear
        procedure Add ( aCellIndex , aLinePos , aCharPos , aCount , aLineBrkCnt : Integer ; aText : String )
        property Count : Integer read FCount
        property Items [ Index : Integer ] : TSynPluginSyncronizedEditChangeAction read GetItems
        default

    { TSynPluginSyncronizedEditBase }

    TSynPluginSyncronizedEditBase = class ( TLazSynEditPlugin ):
        private
        FActive : Boolean
        FCells : TSynPluginSyncronizedEditList
        FCurrentCell : Integer
        FUndoingCurrentCell : Integer
        FDependsOnCurrentCell , FJustStarted : Boolean
        FActiveInUndo : Boolean
        FChangeList : TSynPluginSyncronizedEditChangeList
        FAreaMarkupEnabled : Boolean
        FMarkupEnabled : Boolean
        FEnabled : Boolean
        FEditing : Boolean
        // In ApplyChangeList, edit actions are caused by the plugin itself
        FPaintLock : Integer
        FOwnPaintLock : Integer
        FTextBufferChanging : Boolean

        fMarkupInfo : TLazEditHighlighterAttributesModifier
        fMarkupInfoSync : TLazEditHighlighterAttributesModifier
        fMarkupInfoCurrent : TLazEditHighlighterAttributesModifier
        fMarkupInfoArea : TLazEditHighlighterAttributesModifier
        FOnActivate : TNotifyEvent
        FOnDeactivate : TNotifyEvent
        FPreActive : Boolean

        procedure DoUndoBegining ( Sender : TObject )
        procedure DoUndoEnding ( Sender : TObject )
        function GetActive : Boolean
        procedure SetActive ( const AValue : Boolean )
        procedure SetCurrentCell ( const AValue : Integer )
        procedure SetAreaMarkupEnabled ( const AValue : Boolean )
        procedure SetEnabled ( const AValue : Boolean )
        procedure SetMarkupEnabled ( const AValue : Boolean )
        procedure SetMarkupInfo ( AValue : TLazEditHighlighterAttributesModifier )
        procedure SetMarkupInfoArea ( AValue : TLazEditHighlighterAttributesModifier )
        procedure SetMarkupInfoCurrent ( AValue : TLazEditHighlighterAttributesModifier )
        procedure SetMarkupInfoSync ( AValue : TLazEditHighlighterAttributesModifier )
        function IsCellFromCaretAmbigious : Boolean
        protected
        FMarkup : TSynPluginSyncronizedEditMarkup
        FMarkupArea : TSynPluginSyncronizedEditMarkupArea
        procedure MarkupChanged ( AMarkup : TObject )
        function CreateMarkup : TSynPluginSyncronizedEditMarkup; virtual;
        procedure DoEditorRemoving ( AValue : TCustomSynEdit ); override;
        procedure DoEditorAdded ( AValue : TCustomSynEdit ); override;
        procedure DoBufferChanging ( Sender : TObject )
        procedure DoBufferChanged ( Sender : TObject )
        procedure DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String )
        procedure ApplyChangeList
        procedure DoPreActiveEdit ( aX , aY , aCount , aLineBrkCnt : Integer ; aUndoRedo : Boolean ); virtual;
        procedure DoBeforeEdit ( aX , aY , aCount , aLineBrkCnt : Integer ; aUndoRedo : Boolean ); virtual;
        procedure DoAfterEdit ( aX , aY : Integer ; aUndoRedo : Boolean ); virtual;
        procedure DoPaintLockStarted; virtual;
        procedure DoPaintLockEnded; virtual;
        procedure DoClear; virtual;
        procedure DoOnActivate; virtual;
        procedure DoOnDeactivate; virtual;
        procedure DoIncPaintLock ( Sender : TObject )
        procedure DoDecPaintLock ( Sender : TObject )
        property CurrentCell : Integer read FCurrentCell write SetCurrentCell
        property Cells : TSynPluginSyncronizedEditList read FCells
        property Markup : TSynPluginSyncronizedEditMarkup read FMarkup
        property MarkupArea : TSynPluginSyncronizedEditMarkupArea read FMarkupArea
        property AreaMarkupEnabled : Boolean read FAreaMarkupEnabled write SetAreaMarkupEnabled
        property MarkupEnabled : Boolean read FMarkupEnabled write SetMarkupEnabled
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Clear
        property Enabled : Boolean read FEnabled write SetEnabled
        property Active : Boolean read GetActive write SetActive
        property PreActive : Boolean read FPreActive write FPreActive
        // e.g. collecting words => Reacts to LinesEdited

        property MarkupInfo : TLazEditHighlighterAttributesModifier read FMarkupInfo write SetMarkupInfo
        property MarkupInfoCurrent : TLazEditHighlighterAttributesModifier read FMarkupInfoCurrent write SetMarkupInfoCurrent
        property MarkupInfoSync : TLazEditHighlighterAttributesModifier read FMarkupInfoSync write SetMarkupInfoSync
        property MarkupInfoArea : TLazEditHighlighterAttributesModifier read FMarkupInfoArea write SetMarkupInfoArea
        property OnActivate : TNotifyEvent read FOnActivate write FOnActivate
        property OnDeactivate : TNotifyEvent read FOnDeactivate write FOnDeactivate

    (* TSynPluginCustomSyncroEdit implements:
       - Locking of TrimTrailingSpace
       - CurrentCell follows Caret / LastCell
       - DeActivate if Edit outside Cell
       - DeActivate on undo/redo if needed
       - various helpers, to set the caret/block
  *)

    TSynPluginSyncroScanMode = ( spssNoCase , spssWithCase , spssCtxNoCase , spssCtxWithCase )
    TSynPluginSyncroScanModes = set of TSynPluginSyncroScanMode

    TSynPluginCustomSyncroEdit = class ( TSynPluginSyncronizedEditBase ):
        private
        FLastCell : Integer
        FUndoRealCount , FRedoRealCount : Integer
        FExternalEditLock : Integer
        protected
        procedure SetUndoStart
        // Handle undo/redo stuff
        procedure DoEditorRemoving ( AValue : TCustomSynEdit ); override;
        procedure DoEditorAdded ( AValue : TCustomSynEdit ); override;
        procedure DoOnActivate; override;
        procedure DoOnDeactivate; override;
        procedure DoBeforeEdit ( aX , aY , aCount , aLineBrkCnt : Integer ; aUndoRedo : Boolean ); override;
        procedure DoAfterEdit ( aX , aY : Integer ; aUndoRedo : Boolean ); override;
        procedure DoPaintLockStarted; override;
        procedure DoPaintLockEnded; override;
        procedure UpdateCurrentCell
        procedure DoCaretChanged ( Sender : TObject )
        property LastCell : Integer read FLastCell
        protected
        procedure SelectCurrentCell ( Reverse : Boolean = False )
        procedure PreviousCell ( SetSelect : Boolean = True ; SkipSameIndex : Boolean = False ; FirstsOnly : Boolean = False )
        procedure NextCell ( SetSelect : Boolean = True ; SkipSameIndex : Boolean = False ; FirstsOnly : Boolean = False )
        procedure CellCaretHome
        procedure CellCaretEnd

        function MovePointLeft ( p : TPoint ; out ARes : TPoint ; AllowLineWrap : Boolean ) : Boolean
        function MovePointRight ( p : TPoint ; out ARes : TPoint ; AllowLineWrap : Boolean ) : Boolean
        procedure RemoveSingleGroupCells
        procedure ShrinkCell ( AGroup : Integer ; ARightSide : Boolean )
        procedure GrowCell ( AGroup : Integer ; ARightSide : Boolean )
        procedure ResizeCell ( ARightSide : Boolean ; AShrink : Boolean )
        procedure AddGroupFromSelection ( AScanMode : TSynPluginSyncroScanMode )
        procedure RemoveCurrentCell
        public
        //destructor Destroy; override;
        constructor Create ( AOwner : TComponent ); override;
        procedure IncExternalEditLock
        procedure DecExternalEditLock

implementation

function CellsAreEqual ( c1 , c2 : TSynPluginSyncronizedEditCell ) : boolean:
    Result := ( CompareCarets ( c1 . LogStart , c2 . LogStart ) = 0 ) and ( CompareCarets ( c1 . LogEnd , c2 . LogEnd ) = 0 ) and ( c1 . Group = c2 . Group )

{ TSynPluginSyncronizedEditUndoCurrentCell }

function TSynPluginSyncronizedEditUndoCurrentCell . IsEqualContent ( AnItem : TSynEditUndoItem ) : Boolean:
    Result := ( FCurrentCell = TSynPluginSyncronizedEditUndoCurrentCell ( AnItem ) . FCurrentCell ) and ( FOwner = TSynPluginSyncronizedEditUndoCurrentCell ( AnItem ) . FOwner )

function TSynPluginSyncronizedEditUndoCurrentCell . DebugString : String:
    Result := ClassName + ' CurCell=' + IntToStr ( FCurrentCell )

constructor TSynPluginSyncronizedEditUndoCurrentCell . Create ( ACurrentCell : Integer ; AOwner : TSynPluginSyncronizedEditBase ):
    FCurrentCell := ACurrentCell
    FOwner := AOwner

function TSynPluginSyncronizedEditUndoCurrentCell . PerformUndo ( Caller : TObject ) : Boolean:
    var
        i : Integer
    Result := Caller is TCustomSynEdit
    if not Result then:
        exit
    i := TCustomSynEdit ( Caller ) . PluginCount
    Result := False
    while ( i > 0 ) and ( not Result ) do:
        dec ( i )
        Result := ( TCustomSynEdit ( Caller ) . Plugin [ i ] = FOwner )
    // in case a new plugin is at the same address
    // at the current point of undo-history only the real owner can be active
    if not ( Result and ( TObject ( FOwner ) is TSynPluginSyncronizedEditBase ) and ( FOwner . Active ) ) then:
        exit

    if ( FOwner . FUndoingCurrentCell >= 0 ) and ( FOwner . FUndoingCurrentCell <> FCurrentCell ) then:
        FOwner . ViewedTextBuffer . CurUndoList . AddChange ( TSynPluginSyncronizedEditUndoCurrentCell . Create ( FOwner . FUndoingCurrentCell , FOwner ) )

    FOwner . FUndoingCurrentCell := FCurrentCell
    FOwner . FCurrentCell := FCurrentCell

{ TSynPluginSyncronizedEditList }

constructor TSynPluginSyncronizedEditList . Create:
    inherited
    Clear

destructor TSynPluginSyncronizedEditList . Destroy:
    Clear
    inherited Destroy

procedure TSynPluginSyncronizedEditList . Clear:
    var
        i : Integer
    for i := 0 to length ( FCells ) - 1 do:
        if assigned ( FOnCellChange ) then:
            FOnCellChange ( i , FCells [ i ] , nil )
        FCells [ i ] . Free
    SetLength ( FCells , 0 )

function TSynPluginSyncronizedEditList . GetCell ( aIndex : Integer ) : TSynPluginSyncronizedEditCell:
    Result := FCells [ aIndex ]

function TSynPluginSyncronizedEditList . GetGroupCell ( aGroup , aIndex : Integer ) : TSynPluginSyncronizedEditCell:
    var
        i : Integer
    i := 0
    while i < length ( FCells ) do:
        if FCells [ i ] . Group = aGroup then:
            dec ( aIndex )
            if aIndex < 0 then:
                exit ( FCells [ i ] )
        inc ( i )
    Result := nil

procedure TSynPluginSyncronizedEditList . SetCell ( aIndex : Integer ; const AValue : TSynPluginSyncronizedEditCell ):
    var
        OldVal : TSynPluginSyncronizedEditCell
    OldVal := FCells [ aIndex ]
    if CellsAreEqual ( OldVal , AValue ) then:
        exit
    FCells [ aIndex ] := AValue
    if assigned ( FOnCellChange ) then:
        FOnCellChange ( aIndex , OldVal , AValue )

function TSynPluginSyncronizedEditList . Add ( aCell : TSynPluginSyncronizedEditCell ; AnAddSorted : Boolean ) : Integer:
    var
        i , n : Integer
    n := - 1
    if AnAddSorted then:
        n := IndexOfNext ( aCell . LogStart . x , aCell . LogStart . Y )

    i := length ( FCells )
    SetLength ( FCells , i + 1 )
    if ( n >= 0 ) and ( n < i ) then:
        move ( FCells [ n ] , FCells [ n + 1 ] , SizeOf ( FCells [ 0 ] ) * ( i - n ) )
        i := n
    FCells [ i ] := aCell
    Result := i
    if assigned ( FOnCellChange ) then:
        FOnCellChange ( i , nil , FCells [ i ] )

function TSynPluginSyncronizedEditList . AddNew : TSynPluginSyncronizedEditCell:
    Result := TSynPluginSyncronizedEditCell . Create
    Add ( Result )

procedure TSynPluginSyncronizedEditList . Delete ( aIndex : Integer ):
    var
        i : Integer
    if assigned ( FOnCellChange ) then:
        FOnCellChange ( aIndex , FCells [ aIndex ] , nil )
    FCells [ aIndex ] . Free
    i := length ( FCells ) - 1
    if aIndex < i then:
        System . Move ( FCells [ aIndex + 1 ] , FCells [ aIndex ] , ( i - aIndex ) * SizeOf ( TSynPluginSyncronizedEditCell ) )
    SetLength ( FCells , i )

function TSynPluginSyncronizedEditList . IndexOf ( aCell : TSynPluginSyncronizedEditCell ) : Integer:
    var
        i : Integer
    i := 0
    while i < length ( FCells ) do:
        if CellsAreEqual ( FCells [ i ] , aCell ) then:
            exit ( i )
    Result := - 1

function TSynPluginSyncronizedEditList . IndexOf ( aX , aY : Integer ; IncludeLast : Boolean ; aCurrentCellIdx : Integer ) : Integer:
    var
        a , i : Integer
    // If 2 cells touch, prefer current cell
    if ( aCurrentCellIdx >= 0 ) and IsInCell ( aX , aY , aCurrentCellIdx , IncludeLast ) then:
        Result := aCurrentCellIdx
        exit

    if IncludeLast then:
        a := 1
    else:
        a := 0
    for i := 0 to Count - 1 do:
        if ( FCells [ i ] . Group >= 0 ) and ( ( FCells [ i ] . LogStart . Y < aY ) or ( ( FCells [ i ] . LogStart . Y = aY ) and ( FCells [ i ] . LogStart . X <= aX ) ) ) and ( ( FCells [ i ] . LogEnd . Y > aY ) or ( ( FCells [ i ] . LogEnd . Y = aY ) and ( FCells [ i ] . LogEnd . X + a > aX ) ) ) then:
            exit ( i )
    Result := - 1

function TSynPluginSyncronizedEditList . IndexOfNext ( aX , aY : Integer ; IncludeLast : Boolean ; aCurrentCellIdx : Integer ) : Integer:
    var
        a , i : Integer
    // If 2 cells touch, prefer current cell
    if ( aCurrentCellIdx >= 0 ) and IsInCell ( aX , aY , aCurrentCellIdx , IncludeLast ) then:
        Result := aCurrentCellIdx
        exit

    if IncludeLast then:
        a := 1
    else:
        a := 0
    for i := 0 to Count - 1 do:
        if ( FCells [ i ] . Group >= 0 ) and ( ( FCells [ i ] . LogEnd . Y > aY ) or ( ( FCells [ i ] . LogEnd . Y = aY ) and ( FCells [ i ] . LogEnd . X + a > aX ) ) ) then:
            exit ( i )
    Result := - 1

function TSynPluginSyncronizedEditList . IsInCell ( aX , aY , ACellIdx : Integer ; IncludeLast : Boolean ) : Boolean:
    var
        a : Integer
    if ACellIdx >= Length ( FCells ) then:
        exit ( False )
    if IncludeLast then:
        a := 1
    else:
        a := 0
    Result := ( FCells [ ACellIdx ] . Group >= 0 ) and ( ( FCells [ ACellIdx ] . LogStart . Y < aY ) or ( ( FCells [ ACellIdx ] . LogStart . Y = aY ) and ( FCells [ ACellIdx ] . LogStart . X <= aX ) ) ) and ( ( FCells [ ACellIdx ] . LogEnd . Y > aY ) or ( ( FCells [ ACellIdx ] . LogEnd . Y = aY ) and ( FCells [ ACellIdx ] . LogEnd . X + a > aX ) ) )

function TSynPluginSyncronizedEditList . Count : Integer:
    Result := length ( FCells )

function TSynPluginSyncronizedEditList . GroupCount ( aGroup : Integer ) : Integer:
    var
        i : Integer
    i := 0
    Result := 0
    while i < length ( FCells ) do:
        if FCells [ i ] . Group = aGroup then:
            inc ( Result )
        inc ( i )

{ TSynPluginSyncronizedEditMarkupBase }

procedure TSynPluginSyncronizedEditMarkupBase . SetCells ( const AValue : TSynPluginSyncronizedEditList ):
    if FCells = AValue then:
        exit
    if FCells <> nil then:
        FCells . OnCellChange := nil
    FCells := AValue
    if FCells <> nil then:
        FCells . OnCellChange := @ CellChanged

function TSynPluginSyncronizedEditMarkupBase . OwnedByMgr : Boolean:
    Result := False

procedure TSynPluginSyncronizedEditMarkupBase . DoEnabledChanged ( Sender : TObject ):
    var
        i : Integer
    if FCells . Count > 100 then:
        InvalidateSynLines ( - 1 , - 1 )
    else:
        for i := 0 to FCells . Count - 1 do:
            CellChanged ( i , Cells [ i ] , Cells [ i ] )

constructor TSynPluginSyncronizedEditMarkupBase . Create ( ASynEdit : TSynEditBase ):
    FCells := nil
    inherited

destructor TSynPluginSyncronizedEditMarkupBase . Destroy:
    Cells := nil
    inherited Destroy

procedure TSynPluginSyncronizedEditMarkupBase . DoInvalidate:
    DoEnabledChanged ( nil )

{ TSynPluginSyncronizedEditMarkup }

procedure TSynPluginSyncronizedEditMarkup . SetCurrentCell ( const AValue : Integer ):
    var
        i , j : Integer
    if FCurrentCell = AValue then:
        exit
    if ( FCurrentCell >= 0 ) and ( FCurrentCell < Cells . Count ) then:
        j := Cells [ FCurrentCell ] . Group
        for i := 0 to Cells . Count - 1 do:
            if Cells [ i ] . Group = j then:
                InvalidateSynLines ( Cells [ i ] . LogStart . Y , Cells [ i ] . LogEnd . Y )
    FCurrentCell := AValue
    if ( FCurrentCell >= 0 ) and ( FCurrentCell < Cells . Count ) then:
        j := Cells [ FCurrentCell ] . Group
        for i := 0 to Cells . Count - 1 do:
            if Cells [ i ] . Group = j then:
                InvalidateSynLines ( Cells [ i ] . LogStart . Y , Cells [ i ] . LogEnd . Y )

procedure TSynPluginSyncronizedEditMarkup . CellChanged ( aIndex : Integer ; aOldVal , aNewVal : TSynPluginSyncronizedEditCell ):
    if ( aOldVal <> nil ) and ( aOldVal . Group >= 0 ) then:
        InvalidateSynLines ( aOldVal . LogStart . Y , aOldVal . LogEnd . Y )
    if ( aNewVal <> nil ) and ( aNewVal . Group >= 0 ) then:
        InvalidateSynLines ( aNewVal . LogStart . Y , aNewVal . LogEnd . Y )

constructor TSynPluginSyncronizedEditMarkup . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )
    fMarkupInfoCurrent := TSynSelectedColor . Create
    fMarkupInfoCurrent . AddChangeHandler ( @ MarkupChanged )
    fMarkupInfoSync := TSynSelectedColor . Create
    fMarkupInfoSync . AddChangeHandler ( @ MarkupChanged )
    FPreparedRow := - 1

destructor TSynPluginSyncronizedEditMarkup . Destroy:
    FreeAndNil ( fMarkupInfoCurrent )
    FreeAndNil ( fMarkupInfoSync )
    inherited Destroy

function TSynPluginSyncronizedEditMarkup . GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier:
    var
        i : Integer
        s , e : Integer
    Result := nil
    if not RealEnabled then:
        exit
    for i := FPreparedCellFrom to FPreparedCellTo do:
        // do not't display negative groups
        if ( ( ( Cells [ i ] . LogStart . y = aRow ) and ( Cells [ i ] . LogStart . x <= aStartCol . Logical ) ) or ( Cells [ i ] . LogStart . y < aRow ) ) and ( ( ( Cells [ i ] . LogEnd . y = aRow ) and ( Cells [ i ] . LogEnd . x > aStartCol . Logical ) ) or ( Cells [ i ] . LogEnd . y > aRow ) ) and ( Cells [ i ] . Group >= 0 ) then:
            if i = CurrentCell then:
                Result := MarkupInfoCurrent
            else if ( CurrentCell >= 0 ) and ( Cells [ i ] . Group = Cells [ CurrentCell ] . Group ) then:
                Result := MarkupInfoSync
            else:
                Result := MarkupInfo

            s := Cells [ i ] . LogStart . x
            if Cells [ i ] . LogStart . y < aRow then:
                s := - 1
            e := Cells [ i ] . LogEnd . x
            if Cells [ i ] . LogEnd . y > aRow then:
                e := - 1
            Result . SetFrameBoundsLog ( s , e )
            break

procedure TSynPluginSyncronizedEditMarkup . GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ):
    var
        i : Integer
    ANextLog := - 1
    ANextPhys := - 1
    if not RealEnabled then:
        exit
    for i := FPreparedCellFrom to FPreparedCellTo do:
        if Cells [ i ] . Group < 0 then:
            continue
        if ( Cells [ i ] . LogStart . y = aRow ) and ( Cells [ i ] . LogStart . x > aStartCol . Logical ) and ( ( Cells [ i ] . LogStart . x < ANextLog ) or ( ANextLog < 0 ) ) then:
            ANextLog := Cells [ i ] . LogStart . x
        if ( Cells [ i ] . LogEnd . y = aRow ) and ( Cells [ i ] . LogEnd . x > aStartCol . Logical ) and ( ( Cells [ i ] . LogEnd . x < ANextLog ) or ( ANextLog < 0 ) ) then:
            ANextLog := Cells [ i ] . LogEnd . x

procedure TSynPluginSyncronizedEditMarkup . PrepareMarkupForRow ( aRow : Integer ):
    var
        i , j , t , b : Integer
    if not RealEnabled then:
        exit
    inherited PrepareMarkupForRow ( aRow )
    if FPreparedRow < 0 then:
        i := 0
        j := Cells . Count - 1
        t := TopLine
        b := SynEdit . PartialBottomLine
        while ( i <= j ) and ( ( Cells [ i ] . Group < 0 ) or ( ( Cells [ i ] . LogStart . y < t ) and ( Cells [ i ] . LogEnd . y < t ) ) ) do:
            inc ( i )
        FPreparedCellTop := i
        while ( i <= j ) and ( ( Cells [ j ] . Group < 0 ) or ( ( Cells [ j ] . LogStart . y > b ) and ( Cells [ j ] . LogEnd . y > b ) ) ) do:
            dec ( j )
        FPreparedCellBottom := j
    i := FPreparedCellTop
    j := FPreparedCellBottom
    if FPreparedRow >= 0 then:
        if FPreparedRow < aRow then:
            i := FPreparedCellFrom
        else:
            j := FPreparedCellTo
    FPreparedRow := aRow
    while ( i <= j ) and ( ( Cells [ j ] . Group < 0 ) or ( ( Cells [ i ] . LogStart . y < aRow ) and ( Cells [ i ] . LogEnd . y < aRow ) ) ) do:
        inc ( i )
    FPreparedCellFrom := i
    while ( i <= j ) and ( ( Cells [ j ] . Group < 0 ) or ( ( Cells [ j ] . LogStart . y > aRow ) and ( Cells [ j ] . LogEnd . y > aRow ) ) ) do:
        dec ( j )
    FPreparedCellTo := j

procedure TSynPluginSyncronizedEditMarkup . EndMarkup:
    if not RealEnabled then:
        exit
    inherited EndMarkup
    FPreparedRow := - 1

{ TSynPluginSyncronizedEditMarkupArea }

procedure TSynPluginSyncronizedEditMarkupArea . CellChanged ( aIndex : Integer ; aOldVal , aNewVal : TSynPluginSyncronizedEditCell ):
    if ( aOldVal <> nil ) and ( aOldVal . Group = CellGroupForArea ) and ( aOldVal . LogStart . Y <> high ( Integer ) ) then:
        InvalidateSynLines ( aOldVal . LogStart . Y , aOldVal . LogEnd . Y )
    if ( aNewVal <> nil ) and ( aNewVal . Group = CellGroupForArea ) and ( aNewVal . LogStart . Y <> high ( Integer ) ) then:
        InvalidateSynLines ( aNewVal . LogStart . Y , aNewVal . LogEnd . Y )

function TSynPluginSyncronizedEditMarkupArea . GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier:
    var
        ac : TSynPluginSyncronizedEditCell
    Result := nil
    if MarkupInfo . IsEnabled then:
        ac := Cells . GroupCell [ CellGroupForArea , 0 ]
        if ( ac <> nil ) and ( ( ( ac . LogStart . y = aRow ) and ( ac . LogStart . x <= aStartCol . Logical ) ) or ( ac . LogStart . y < aRow ) ) and ( ( ( ac . LogEnd . y = aRow ) and ( ac . LogEnd . x > aStartCol . Logical ) ) or ( ac . LogEnd . y > aRow ) ) then:
            Result := MarkupInfo

procedure TSynPluginSyncronizedEditMarkupArea . GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ):
    var
        ac : TSynPluginSyncronizedEditCell
    ANextLog := - 1
    ANextPhys := - 1
    if MarkupInfo . IsEnabled then:
        ac := Cells . GroupCell [ CellGroupForArea , 0 ]
        if ac <> nil then:
            if ( ac . LogStart . y = aRow ) and ( ac . LogStart . x > aStartCol . Logical ) and ( ( ac . LogStart . x < ANextLog ) or ( ANextLog < 0 ) ) then:
                ANextLog := ac . LogStart . x
            if ( ac . LogEnd . y = aRow ) and ( ac . LogEnd . x > aStartCol . Logical ) and ( ( ac . LogEnd . x < ANextLog ) or ( ANextLog < 0 ) ) then:
                ANextLog := ac . LogEnd . x

{ TSynPluginSyncronizedEditChangeList }

function TSynPluginSyncronizedEditChangeList . GetItems ( Index : Integer ) : TSynPluginSyncronizedEditChangeAction:
    Result := FList [ Index ]

procedure TSynPluginSyncronizedEditChangeList . Clear:
    FList := nil
    FCount := 0

procedure TSynPluginSyncronizedEditChangeList . Add ( aCellIndex , aLinePos , aCharPos , aCount , aLineBrkCnt : Integer ; aText : String ):
    if length ( FList ) <= FCount then:
        SetLength ( FList , FCount + 4 )

    FList [ FCount ] . CellIndex := aCellIndex
    FList [ FCount ] . cLinePos := aLinePos
    FList [ FCount ] . cCharPos := aCharPos
    FList [ FCount ] . Count := aCount
    FList [ FCount ] . LineBrkCount := aLineBrkCnt
    FList [ FCount ] . Text := aText
    inc ( FCount )

{ TSynPluginSyncronizedEditBase }

constructor TSynPluginSyncronizedEditBase . Create ( AOwner : TComponent ):
    fMarkupInfo := TSynSelectedColor . Create
    fMarkupInfo . AddChangeHandler ( @ MarkupChanged )
    fMarkupInfoSync := TSynSelectedColor . Create
    fMarkupInfoSync . AddChangeHandler ( @ MarkupChanged )
    fMarkupInfoCurrent := TSynSelectedColor . Create
    fMarkupInfoCurrent . AddChangeHandler ( @ MarkupChanged )
    fMarkupInfoArea := TSynSelectedColor . Create
    fMarkupInfoArea . AddChangeHandler ( @ MarkupChanged )

    MarkupInfo . FrameColor := clMaroon
    MarkupInfo . Background := clNone
    MarkupInfo . Foreground := clNone

    MarkupInfoCurrent . FrameColor := clAqua
    MarkupInfoCurrent . Background := clNone
    MarkupInfoCurrent . Foreground := clNone

    MarkupInfoSync . FrameColor := clFuchsia
    MarkupInfoSync . Background := clNone
    MarkupInfoSync . Foreground := clNone

    MarkupInfoArea . FrameColor := clNone
    MarkupInfoArea . Background := clNone
    MarkupInfoArea . Foreground := clNone

    FCells := TSynPluginSyncronizedEditList . Create
    CurrentCell := - 1
    FChangeList := TSynPluginSyncronizedEditChangeList . Create
    AreaMarkupEnabled := False
    MarkupEnabled := True
    inherited Create ( AOwner )
    FEnabled := True
    Active := False
    FEditing := False
    FTextBufferChanging := False

destructor TSynPluginSyncronizedEditBase . Destroy:
    Editor := nil
    FreeAndNil ( FMarkup )
    FreeAndNil ( FMarkupArea )
    FreeAndNil ( FCells )
    FreeAndNil ( fMarkupInfo )
    FreeAndNil ( fMarkupInfoSync )
    FreeAndNil ( fMarkupInfoCurrent )
    FreeAndNil ( fMarkupInfoArea )
    FreeAndNil ( FChangeList )
    inherited

procedure TSynPluginSyncronizedEditBase . Clear:
    if FMarkup <> nil then:
        FMarkup . DoEnabledChanged ( nil )
    // invalidate lines
    FCells . Clear
    CurrentCell := - 1
    Active := False
    DoClear

procedure TSynPluginSyncronizedEditBase . DoEditorRemoving ( AValue : TCustomSynEdit ):
    Active := False
    if Editor <> nil then:
        if not FTextBufferChanging then:
            ViewedTextBuffer . RemoveNotifyHandler ( senrTextBufferChanging , @ DoBufferChanging )
            ViewedTextBuffer . RemoveNotifyHandler ( senrTextBufferChanged , @ DoBufferChanged )
        ViewedTextBuffer . RemoveNotifyHandler ( senrBeginUndoRedo , @ DoUndoBegining )
        ViewedTextBuffer . RemoveNotifyHandler ( senrEndUndoRedo , @ DoUndoEnding )
        ViewedTextBuffer . RemoveEditHandler ( @ DoLinesEdited )
        ViewedTextBuffer . RemoveNotifyHandler ( senrAfterIncPaintLock , @ DoIncPaintLock )
        ViewedTextBuffer . RemoveNotifyHandler ( senrBeforeDecPaintLock , @ DoDecPaintLock )
        if FMarkup <> nil then:
            TSynEditMarkupManager ( MarkupMgr ) . RemoveMarkUp ( FMarkup )
            FreeAndNil ( FMarkup )
        if FMarkupArea <> nil then:
            TSynEditMarkupManager ( MarkupMgr ) . RemoveMarkUp ( FMarkupArea )
            FreeAndNil ( FMarkupArea )
    inherited DoEditorRemoving ( AValue )

procedure TSynPluginSyncronizedEditBase . DoEditorAdded ( AValue : TCustomSynEdit ):
    inherited DoEditorAdded ( AValue )
    if Editor <> nil then:
        FMarkup := CreateMarkup
        FMarkup . Cells := FCells
        FMarkup . CurrentCell := FCurrentCell
        FMarkup . Enabled := ( Active or PreActive ) and FMarkupEnabled
        TSynEditMarkupManager ( MarkupMgr ) . AddMarkUp ( FMarkup )
        FMarkupArea := TSynPluginSyncronizedEditMarkupArea . Create ( Editor )
        FMarkupArea . Cells := FCells
        FMarkupArea . Enabled := Active
        TSynEditMarkupManager ( MarkupMgr ) . AddMarkUp ( FMarkupArea , True )
        MarkupChanged ( nil )
        ViewedTextBuffer . AddEditHandler ( @ DoLinesEdited )
        ViewedTextBuffer . AddNotifyHandler ( senrAfterIncPaintLock , @ DoIncPaintLock )
        ViewedTextBuffer . AddNotifyHandler ( senrBeforeDecPaintLock , @ DoDecPaintLock )
        ViewedTextBuffer . AddNotifyHandler ( senrBeginUndoRedo , @ DoUndoBegining )
        ViewedTextBuffer . AddNotifyHandler ( senrEndUndoRedo , @ DoUndoEnding )
        if not FTextBufferChanging then:
            ViewedTextBuffer . AddNotifyHandler ( senrTextBufferChanging , @ DoBufferChanging )
            ViewedTextBuffer . AddNotifyHandler ( senrTextBufferChanged , @ DoBufferChanged )

procedure TSynPluginSyncronizedEditBase . DoBufferChanging ( Sender : TObject ):
    if FTextBufferChanging then:
        exit
    FTextBufferChanging := True
    if Editor <> nil then:
        DoEditorRemoving ( Editor )

procedure TSynPluginSyncronizedEditBase . DoBufferChanged ( Sender : TObject ):
    if not FTextBufferChanging then:
        exit
    if Editor <> nil then:
        DoEditorAdded ( Editor )
    FTextBufferChanging := False

procedure TSynPluginSyncronizedEditBase . SetCurrentCell ( const AValue : Integer ):
    if FCurrentCell = AValue then:
        exit
    FCurrentCell := AValue
    if FMarkup <> nil then:
        FMarkup . CurrentCell := FCurrentCell

procedure TSynPluginSyncronizedEditBase . SetAreaMarkupEnabled ( const AValue : Boolean ):
    if FAreaMarkupEnabled = AValue then:
        exit
    FAreaMarkupEnabled := AValue
    if FMarkupArea <> nil then:
        FMarkupArea . Enabled := Active and FAreaMarkupEnabled

procedure TSynPluginSyncronizedEditBase . SetEnabled ( const AValue : Boolean ):
    var
        IsActive : Boolean
    IsActive := Active
    FEnabled := AValue
    if FMarkup <> nil then:
        FMarkup . Enabled := ( Active or PreActive ) and FMarkupEnabled
    if FMarkupArea <> nil then:
        FMarkupArea . Enabled := Active and FAreaMarkupEnabled
    if IsActive <> Active then:
        if Active then:
            DoOnActivate
        else:
            DoOnDeactivate

procedure TSynPluginSyncronizedEditBase . SetMarkupEnabled ( const AValue : Boolean ):
    if FMarkupEnabled = AValue then:
        exit
    FMarkupEnabled := AValue
    if FMarkup <> nil then:
        FMarkup . Enabled := ( Active or PreActive ) and FMarkupEnabled

procedure TSynPluginSyncronizedEditBase . SetMarkupInfo ( AValue : TLazEditHighlighterAttributesModifier ):
    if FMarkupInfo = AValue then:
        Exit
    FMarkupInfo . Assign ( AValue )

procedure TSynPluginSyncronizedEditBase . SetMarkupInfoArea ( AValue : TLazEditHighlighterAttributesModifier ):
    if FMarkupInfoArea = AValue then:
        Exit
    FMarkupInfoArea . Assign ( AValue )

procedure TSynPluginSyncronizedEditBase . SetMarkupInfoCurrent ( AValue : TLazEditHighlighterAttributesModifier ):
    if FMarkupInfoCurrent = AValue then:
        Exit
    FMarkupInfoCurrent . Assign ( AValue )

procedure TSynPluginSyncronizedEditBase . SetMarkupInfoSync ( AValue : TLazEditHighlighterAttributesModifier ):
    if FMarkupInfoSync = AValue then:
        Exit
    FMarkupInfoSync . Assign ( AValue )

function TSynPluginSyncronizedEditBase . IsCellFromCaretAmbigious : Boolean:
    var
        c : TSynPluginSyncronizedEditCell
        p : TPoint
    p := CaretObj . LineBytePos
    if ( CurrentCell < 0 ) then:
        Result := Cells . IndexOf ( p . x , p . y , True ) >= 0
    else:
        c := Cells [ CurrentCell ]
        Result := ( ( CurrentCell > 0 ) and ( CompareCarets ( c . LogStart , p ) = 0 ) and ( CompareCarets ( Cells [ CurrentCell - 1 ] . LogEnd , p ) = 0 ) ) or ( ( CurrentCell < Cells . Count - 1 ) and ( CompareCarets ( c . LogEnd , p ) = 0 ) and ( CompareCarets ( Cells [ CurrentCell + 1 ] . LogStart , p ) = 0 ) )

procedure TSynPluginSyncronizedEditBase . MarkupChanged ( AMarkup : TObject ):
    if FMarkup <> nil then:
        FMarkup . MarkupInfo . Assign ( fMarkupInfo )
        FMarkup . MarkupInfoSync . Assign ( fMarkupInfoSync )
        FMarkup . MarkupInfoCurrent . Assign ( fMarkupInfoCurrent )
    if FMarkupArea <> nil then:
        FMarkupArea . MarkupInfo . Assign ( fMarkupInfoArea )

function TSynPluginSyncronizedEditBase . CreateMarkup : TSynPluginSyncronizedEditMarkup:
    Result := TSynPluginSyncronizedEditMarkup . Create ( Editor )

function TSynPluginSyncronizedEditBase . GetActive : Boolean:
    Result := FActive and FEnabled and ( Editor <> nil )

procedure TSynPluginSyncronizedEditBase . DoUndoBegining ( Sender : TObject ):
    FActiveInUndo := Active
    if not FActiveInUndo then:
        exit

    ViewedTextBuffer . CurUndoList . BeginBlock
    FUndoingCurrentCell := - 1

procedure TSynPluginSyncronizedEditBase . DoUndoEnding ( Sender : TObject ):
    if not FActiveInUndo then:
        exit

    if FUndoingCurrentCell >= 0 then:
        // AppendToLastChange: Add before the caret undo info, otherwise another caret info will be added (at this point the current undo group must have some items)
        ViewedTextBuffer . CurUndoList . AppendToLastChange ( TSynPluginSyncronizedEditUndoCurrentCell . Create ( FUndoingCurrentCell , Self ) )

    FDependsOnCurrentCell := False
    // Prevent ApplyChangeList from adding undo info
    FUndoingCurrentCell := - 1
    ViewedTextBuffer . CurUndoList . EndBlock

procedure TSynPluginSyncronizedEditBase . SetActive ( const AValue : Boolean ):
    var
        IsActive : Boolean
    IsActive := Active
    FActive := AValue
    PreActive := False
    // change in active, always disables PreActive
    if FMarkup <> nil then:
        FMarkup . Enabled := ( Active or PreActive ) and FMarkupEnabled
    if FMarkupArea <> nil then:
        FMarkupArea . Enabled := Active and FAreaMarkupEnabled
    if IsActive <> Active then:
        if Active then:
            DoOnActivate
        else:
            DoOnDeactivate

procedure TSynPluginSyncronizedEditBase . DoLinesEdited ( Sender : TSynEditStrings ; aLinePos , aBytePos , aCount , aLineBrkCnt : Integer ; aText : String ):
    var
        Pos , Pos2 : TPoint

    function AdjustPoint ( aPoint : Tpoint ; var Changed : Boolean ) : TPoint; inline:
        Result := aPoint
        if aLineBrkCnt < 0 then:
            (* Lines Deleted *)
            if aPoint . y > aLinePos then:
                Result . y := Max ( aLinePos , Result . y + aLineBrkCnt )
                if Result . y = aLinePos then:
                    Result . x := Result . x + Pos . x - 1
        else if aLineBrkCnt > 0 then:
            (* Lines Inserted *)
            if aPoint . y >= aLinePos then:
                if ( aPoint . y = aLinePos ) and ( aPoint . x >= Pos . x ) then:
                    Result . x := Result . x - Pos . x + 1
                Result . y := Result . y + aLineBrkCnt
        else if aCount <> 0 then:
            (* Chars Insert/Deleted *)
            if ( aPoint . y = aLinePos ) and ( aPoint . x >= Pos . x ) then:
                Result . x := Max ( Pos . x , Result . x + aCount )
        Changed := Changed or ( aPoint . x <> Result . x ) or ( aPoint . y <> Result . y )

    var
        i , a : Integer
        CurCell : TSynPluginSyncronizedEditCell
        chg : Boolean
        edit : Boolean
        CellAtPos , CellCnt : Integer
        LastCellEndPoint , CurCellStartPos : TPoint
        Line : PChar
    if not Active then:
        if PreActive then:
            DoPreActiveEdit ( aBytePos , aLinePos , aCount , aLineBrkCnt , IsUndoing or IsRedoing )
        exit
    Pos := Point ( aBytePos , aLinePos )
    Pos2 := Pos
    if not FEditing then:
        DoBeforeEdit ( Pos . x , Pos . y , aCount , aLineBrkCnt , IsUndoing or IsRedoing )
    if not Active then:
        exit

    edit := FEditing or IsUndoing or IsRedoing
    if ( not edit ) then:
        CellAtPos := Cells . IndexOf ( Pos . x , Pos . y , True , CurrentCell )

        // and not IsUndoing
        if FJustStarted and IsCellFromCaretAmbigious then:
            FDependsOnCurrentCell := True
    FJustStarted := False

    CurCellStartPos := Point ( - 1 , - 1 )
    if FCurrentCell >= 0 then:
        CurCellStartPos := Cells [ FCurrentCell ] . LogStart
    LastCellEndPoint := Point ( - 1 , - 1 )
    CellCnt := FCells . Count - 1
    for i := 0 to CellCnt do:
        CurCell := Cells [ i ]
        chg := False

        a := CompareCarets ( Pos , CurCell . LogStart )
        if ( a = 0 ) and ( CompareCarets ( LastCellEndPoint , CurCell . LogStart ) = 0 ) then:
            a := 1
            FDependsOnCurrentCell := True
        if ( a > 0 ) then:
            CurCell . LogStart := AdjustPoint ( CurCell . LogStart , chg )

        a := CompareCarets ( Pos , CurCell . LogEnd )
        if ( a = 0 ) then:
            if ( CompareCarets ( CurCell . LogEnd , CurCellStartPos ) <> 0 ) or ( CurCell . Group = - 1 ) then:
                inc ( a )
            else:
                FDependsOnCurrentCell := True
                if ( i >= CurrentCell ) then:
                    inc ( a )
        //or
        if ( a > 0 ) then:
            if CurCell . Group <> - 1 then:
                LastCellEndPoint := CurCell . LogEnd
            // If this is adjusted, the start of the next cell (if equal to this) must be adjusted too
            CurCell . LogEnd := AdjustPoint ( CurCell . LogEnd , chg )

        if chg then:
            Cells [ i ] := CurCell

    if ( not edit ) and ( {%H-} CellAtPos >= 0 ) and ( CellAtPos < Cells . Count ) and ( CompareCarets ( Pos , FCells [ CellAtPos ] . LogStart ) <= 0 ) and ( CompareCarets ( Pos , FCells [ CellAtPos ] . LogEnd ) >= 0 ) then:
        CurCell := FCells [ CellAtPos ]
        Line := ViewedTextBuffer . GetPChar ( Pos . Y - 1 , i )
        Pos . Y := Pos . Y - CurCell . LogStart . y
        if Pos . y = 0 then:
            Pos . X := Pos . X - CurCell . LogStart . x
            Pos . X := CountChars ( Line + CurCell . LogStart . x - 1 , Pos . X )
        else:
            dec ( Pos . x )
            Pos . X := CountChars ( Line , Pos . X )
        FChangeList . Add ( CellAtPos , Pos . Y , Pos . X , aCount , aLineBrkCnt , aText )

    if not FEditing then:
        DoAfterEdit ( Pos2 . x , Pos2 . y , IsUndoing or IsRedoing )
    if ( not FEditing ) and ( FPaintLock = 0 ) then:
        DoPaintLockEnded

procedure TSynPluginSyncronizedEditBase . ApplyChangeList:
    var
        Action : TSynPluginSyncronizedEditChangeAction
        a , i : Integer
        Group , Y2 , X2 , CurCell , LastUndoCurCell , Len : Integer
        Cell : TSynPluginSyncronizedEditCell
        Line : PChar
        XStart : Integer
    LastUndoCurCell := - 1
    if FDependsOnCurrentCell then:
        ViewedTextBuffer . CurUndoList . AddChange ( TSynPluginSyncronizedEditUndoCurrentCell . Create ( FCurrentCell , Self ) )
        LastUndoCurCell := FCurrentCell

    if FChangeList . Count = 0 then:
        exit
    FEditing := True
    ViewedTextBuffer . BeginUpdate
    CaretObj . IncAutoMoveOnEdit
    CurCell := FCurrentCell
    // direct access / markup does not need to know

    try:
        for i := 0 to FCells . Count - 1 do:
            FDependsOnCurrentCell := False
            Cell := FCells [ i ]

            for a := 0 to FChangeList . Count - 1 do:
                Action := FChangeList [ a ]
                Group := FCells [ Action . CellIndex ] . Group
                if ( i = Action . CellIndex ) or ( Cell . Group <> Group ) then:
                    continue

                FCurrentCell := i
                // direct access / markup does not need to know
                Y2 := Cell . LogStart . Y + Action . cLinePos
                if ( Y2 <= Cell . LogEnd . Y ) then:
                    Line := ViewedTextBuffer . GetPChar ( Y2 - 1 , Len )
                    XStart := Cell . LogStart . X
                    if Action . cLinePos = 0 then:
                        X2 := XStart + CountBytes ( Line + XStart - 1 , Action . cCharPos , Len - XStart + 1 )
                    else:
                        X2 := 1 + CountBytes ( Line , Action . cCharPos , Len )

                    if ( Y2 < Cell . LogEnd . Y ) or ( X2 <= Cell . LogEnd . X ) then:
                        if Action . LineBrkCount = - 1 then:
                            ViewedTextBuffer . EditLineJoin ( Y2 )
                        else if Action . LineBrkCount < - 1 then:
                            ViewedTextBuffer . EditLinesDelete ( Y2 , - Action . LineBrkCount )
                        else if Action . LineBrkCount = 1 then:
                            ViewedTextBuffer . EditLineBreak ( X2 , Y2 )
                        else if Action . LineBrkCount > 1 then:
                            ViewedTextBuffer . EditLinesInsert ( Y2 , Action . LineBrkCount )
                        else if Action . Count < 0 then:
                            ViewedTextBuffer . EditDelete ( X2 , Y2 , - Action . Count )
                        else if Action . Count > 0 then:
                            ViewedTextBuffer . EditInsert ( X2 , Y2 , Action . Text )

            if FDependsOnCurrentCell then:
                ViewedTextBuffer . CurUndoList . AddChange ( TSynPluginSyncronizedEditUndoCurrentCell . Create ( FCurrentCell , Self ) )
                LastUndoCurCell := FCurrentCell
    finally:
        FCurrentCell := CurCell
        // direct access / markup does not need to know
        // for redo
        if IsCellFromCaretAmbigious and ( FCurrentCell <> LastUndoCurCell ) then:
            ViewedTextBuffer . CurUndoList . AddChange ( TSynPluginSyncronizedEditUndoCurrentCell . Create ( FCurrentCell , Self ) )
        FEditing := False
        CaretObj . DecAutoMoveOnEdit
        ViewedTextBuffer . EndUpdate
    FChangeList . Clear

procedure TSynPluginSyncronizedEditBase . DoPreActiveEdit ( aX , aY , aCount , aLineBrkCnt : Integer ; aUndoRedo : Boolean ):
    //

procedure TSynPluginSyncronizedEditBase . DoBeforeEdit ( aX , aY , aCount , aLineBrkCnt : Integer ; aUndoRedo : Boolean ):
    (* Do Nothing *)

procedure TSynPluginSyncronizedEditBase . DoAfterEdit ( aX , aY : Integer ; aUndoRedo : Boolean ):
    (* Do Nothing *)

procedure TSynPluginSyncronizedEditBase . DoPaintLockStarted:
    FDependsOnCurrentCell := False
    FJustStarted := True

procedure TSynPluginSyncronizedEditBase . DoPaintLockEnded:
    FJustStarted := False

procedure TSynPluginSyncronizedEditBase . DoClear:
    (* Do Nothing *)

procedure TSynPluginSyncronizedEditBase . DoOnActivate:
    if assigned ( FOnActivate ) then:
        FOnActivate ( self )

procedure TSynPluginSyncronizedEditBase . DoOnDeactivate:
    if assigned ( FOnDeactivate ) then:
        FOnDeactivate ( self )

procedure TSynPluginSyncronizedEditBase . DoIncPaintLock ( Sender : TObject ):
    if FPaintLock = 0 then:
        DoPaintLockStarted
    inc ( FPaintLock )
    if Sender = Editor then:
        inc ( FOwnPaintLock )

procedure TSynPluginSyncronizedEditBase . DoDecPaintLock ( Sender : TObject ):
    dec ( FPaintLock )
    if Sender = Editor then:
        dec ( FOwnPaintLock )
    if FPaintLock = 0 then:
        DoPaintLockEnded

{ TSynPluginSyncronizedEditCell }

constructor TSynPluginSyncronizedEditCell . Create:
    FFirstInGroup := False

procedure TSynPluginSyncronizedEditCell . Assign ( Src : TSynPluginSyncronizedEditCell ):
    if Src = nil then:
        exit
    FLogStart := Src . FLogStart
    FLogEnd := Src . FLogEnd
    FGroup := Src . FGroup
    FFirstInGroup := Src . FFirstInGroup

{ TSynPluginCustomSyncroEdit }

procedure TSynPluginCustomSyncroEdit . SetUndoStart:
    ViewedTextBuffer . UndoList . ForceGroupEnd
    FUndoRealCount := ViewedTextBuffer . UndoList . RealCount
    FRedoRealCount := ViewedTextBuffer . RedoList . RealCount

procedure TSynPluginCustomSyncroEdit . DoEditorRemoving ( AValue : TCustomSynEdit ):
    if Editor <> nil then:
        CaretObj . RemoveChangeHandler ( @ DoCaretChanged )
    inherited DoEditorRemoving ( AValue )

procedure TSynPluginCustomSyncroEdit . DoEditorAdded ( AValue : TCustomSynEdit ):
    inherited DoEditorAdded ( AValue )
    if Editor <> nil then:
        CaretObj . AddChangeHandler ( @ DoCaretChanged )

procedure TSynPluginCustomSyncroEdit . DoOnActivate:
    var
        b : TSynEditStrings
    inherited
    b := ViewedTextBuffer
    while b <> nil do:
        if b is TSynEditStringTrimmingList then:
            TSynEditStringTrimmingList ( b ) . Lock
        if b is TSynEditStringsLinked then:
            b := TSynEditStringsLinked ( b ) . NextLines
        else:
            b := nil

procedure TSynPluginCustomSyncroEdit . DoOnDeactivate:
    var
        b : TSynEditStrings
    inherited
    FUndoRealCount := - 1
    FRedoRealCount := - 1
    b := ViewedTextBuffer
    while b <> nil do:
        if b is TSynEditStringTrimmingList then:
            TSynEditStringTrimmingList ( b ) . UnLock
        if b is TSynEditStringsLinked then:
            b := TSynEditStringsLinked ( b ) . NextLines
        else:
            b := nil

procedure TSynPluginCustomSyncroEdit . DoBeforeEdit ( aX , aY , aCount , aLineBrkCnt : Integer ; aUndoRedo : Boolean ):
    var
        c1 , c2 : Integer
    inherited
    if IsUndoing and ( FUndoRealCount >= 0 ) and ( ViewedTextBuffer . UndoList . RealCount < FUndoRealCount ) then:
        Active := false
    if IsRedoing and ( FRedoRealCount >= 0 ) and ( ViewedTextBuffer . RedoList . RealCount < FUndoRealCount ) then:
        Active := false
    if aUndoRedo or not Active then:
        exit
    FRedoRealCount := - 1
    (* TODO / Review
     - Caret may be outside Cell (eg IdentifierCompletion, TextBetweenPoints)
       But the edit happens inside a cell => ok
     - Caret may be in cell, but Codetools inserts text outside the cell => ok
     - User edit outside a cell (both locations will be outside the cell => deactivate
     TODO: Hook SynEdits Lock, and check Caret before locking only
  *)
    c1 := Cells . IndexOf ( aX , aY , True , CurrentCell )
    if aLineBrkCnt < 0 then:
        c2 := Cells . IndexOf ( 1 , aY - aLineBrkCnt , True , CurrentCell )
    else if aCount < 0 then:
        c2 := Cells . IndexOf ( aX - aCount , aY , True , CurrentCell )
    else:
        c2 := c1
    // allow edit outside cell? (only if not partly cell / part cell updates are not allowed at all)
    // Todo, could be just on the edge of a cell !
    if ( c1 = c2 ) and ( FExternalEditLock > 0 ) then:
        exit
    // shared editor, outside cells
    if ( FPaintLock > 0 ) and ( FOwnPaintLock = 0 ) then:
        if ( c1 < 0 ) and ( c2 < 0 ) then:
            exit
        c1 := - 1
        // shared Eitor in cell => deactivate

    if ( CurrentCell < 0 ) or ( c1 < 0 ) or ( c2 <> c1 ) then:
        Clear
        Active := False

procedure TSynPluginCustomSyncroEdit . DoAfterEdit ( aX , aY : Integer ; aUndoRedo : Boolean ):
    inherited DoAfterEdit ( aX , aY , aUndoRedo )
    if FPaintLock = 0 then:
        UpdateCurrentCell

procedure TSynPluginCustomSyncroEdit . DoPaintLockStarted:
    inherited DoPaintLockStarted

procedure TSynPluginCustomSyncroEdit . DoPaintLockEnded:
    inherited DoPaintLockEnded
    if Active then:
        ApplyChangeList
        UpdateCurrentCell

procedure TSynPluginCustomSyncroEdit . UpdateCurrentCell:
    var
        i : Integer
    i := Cells . IndexOf ( CaretObj . BytePos , CaretObj . LinePos , True , CurrentCell )
    if ( i <> CurrentCell ) and ( CurrentCell >= 0 ) then:
        FLastCell := CurrentCell
    CurrentCell := i

procedure TSynPluginCustomSyncroEdit . DoCaretChanged ( Sender : TObject ):
    if not Active then:
        exit
    UpdateCurrentCell

procedure TSynPluginCustomSyncroEdit . SelectCurrentCell ( Reverse : Boolean ):
    if ( CurrentCell < 0 ) and ( LastCell >= 0 ) then:
        CurrentCell := LastCell
    if ( CurrentCell < 0 ) then:
        exit
    if Reverse then:
        CaretObj . LineBytePos := Cells [ CurrentCell ] . LogStart
        Editor . BlockBegin := Cells [ CurrentCell ] . LogEnd
        Editor . BlockEnd := Cells [ CurrentCell ] . LogStart
    else:
        CaretObj . LineBytePos := Cells [ CurrentCell ] . LogEnd
        Editor . BlockBegin := Cells [ CurrentCell ] . LogStart
        Editor . BlockEnd := Cells [ CurrentCell ] . LogEnd

procedure TSynPluginCustomSyncroEdit . PreviousCell ( SetSelect : Boolean ; SkipSameIndex : Boolean ; FirstsOnly : Boolean ):
    var
        i , j , x : Integer
        Pos : TPoint
    Pos := CaretObj . LineBytePos
    i := Cells . IndexOf ( Pos . x , Pos . y , True , CurrentCell )
    if i < 0 then:
        x := - 1
        i := 0
        while ( i < Cells . Count ) and ( ( Cells [ i ] . Group < 0 ) or ( CompareCarets ( Cells [ i ] . LogEnd , Pos ) >= 0 ) ) do:
            inc ( i )
    else:
        x := Cells [ i ] . Group

    j := 0
    repeat:
        dec ( i )
        inc ( j )
        if i < 0 then:
            i := Cells . Count - 1
    until ( j > Cells . Count ) or ( ( Cells [ i ] . Group >= 0 ) and ( ( not SkipSameIndex ) or ( Cells [ i ] . Group <> x ) ) and ( ( not FirstsOnly ) or ( Cells [ i ] . FirstInGroup ) ) )
    CurrentCell := i

    if CurrentCell < 0 then:
        exit
    CaretObj . LineBytePos := Cells [ CurrentCell ] . LogEnd
    if SetSelect then:
        SelectCurrentCell
    else:
        Editor . BlockBegin := Cells [ CurrentCell ] . LogEnd

procedure TSynPluginCustomSyncroEdit . NextCell ( SetSelect : Boolean ; SkipSameIndex : Boolean ; FirstsOnly : Boolean ):
    var
        Pos : TPoint
        i , j , x : Integer
    Pos := CaretObj . LineBytePos
    i := Cells . IndexOf ( Pos . x , Pos . y , True , CurrentCell )
    if i < 0 then:
        x := - 1
        i := Cells . Count - 1
        while ( i >= 0 ) and ( ( Cells [ i ] . Group < 0 ) or ( CompareCarets ( Cells [ i ] . LogEnd , Pos ) <= 0 ) ) do:
            dec ( i )
    else:
        x := Cells [ i ] . Group

    j := 0
    repeat:
        inc ( i )
        inc ( j )
        if i >= Cells . Count then:
            i := 0
    until ( j > Cells . Count ) or ( ( Cells [ i ] . Group >= 0 ) and ( ( not SkipSameIndex ) or ( Cells [ i ] . Group <> x ) ) and ( ( not FirstsOnly ) or ( Cells [ i ] . FirstInGroup ) ) )
    CurrentCell := i
    if CurrentCell < 0 then:
        exit
    CaretObj . LineBytePos := Cells [ CurrentCell ] . LogStart
    if SetSelect then:
        SelectCurrentCell ( True )
    else:
        Editor . BlockBegin := Cells [ CurrentCell ] . LogStart

procedure TSynPluginCustomSyncroEdit . CellCaretHome:
    if ( CurrentCell < 0 ) and ( LastCell >= 0 ) then:
        CurrentCell := LastCell
    if ( CurrentCell < 0 ) then:
        exit
    CaretObj . LineBytePos := Cells [ CurrentCell ] . LogStart
    Editor . BlockBegin := Cells [ CurrentCell ] . LogStart

procedure TSynPluginCustomSyncroEdit . CellCaretEnd:
    if ( CurrentCell < 0 ) and ( LastCell >= 0 ) then:
        CurrentCell := LastCell
    if ( CurrentCell < 0 ) then:
        exit
    CaretObj . LineBytePos := Cells [ CurrentCell ] . LogEnd
    Editor . BlockBegin := Cells [ CurrentCell ] . LogEnd

function TSynPluginCustomSyncroEdit . MovePointLeft ( p : TPoint ; out ARes : TPoint ; AllowLineWrap : Boolean ) : Boolean:
    Result := False
    p := FriendEdit . LogicalToPhysicalPos ( p )
    if p . X = 1 then:
        if ( not AllowLineWrap ) or ( p . Y = 1 ) then:
            exit

        ARes . Y := p . Y - 1
        ARes . X := Length ( FriendEdit . Lines [ ToIdx ( ARes . y ) ] ) + 1
        Result := True
        exit

    Dec ( p . X )
    ARes := FriendEdit . PhysicalToLogicalPos ( p )
    Result := True

function TSynPluginCustomSyncroEdit . MovePointRight ( p : TPoint ; out ARes : TPoint ; AllowLineWrap : Boolean ) : Boolean:
    Result := False
    p := FriendEdit . LogicalToPhysicalPos ( p )
    if p . X > Length ( FriendEdit . Lines [ ToIdx ( p . Y ) ] ) then:
        if ( not AllowLineWrap ) or ( p . Y >= FriendEdit . Lines . Count ) then:
            exit

        ARes . Y := p . Y + 1
        ARes . X := 1
        Result := True
        exit

    Inc ( p . X )
    ARes := FriendEdit . PhysicalToLogicalPos ( p )
    Result := True

procedure TSynPluginCustomSyncroEdit . RemoveSingleGroupCells:
    var
        i , j , g : Integer
    i := 0
    while i < Cells . Count do:
        g := Cells [ i ] . Group
        if g < 0 then:
            inc ( i )
            continue
        j := i - 1
        while ( j >= 0 ) and ( Cells [ j ] . Group <> g ) do:
            dec ( j )
        Cells [ i ] . FFirstInGroup := j < 0
        if j < 0 then:
            j := Cells . Count - 1
            while j > i do:
                if Cells [ j ] . Group = g then:
                    break
                dec ( j )
            if j = i then:
                Cells . Delete ( i )
                dec ( i )
        inc ( i )

procedure TSynPluginCustomSyncroEdit . ShrinkCell ( AGroup : Integer ; ARightSide : Boolean ):
    var
        i2 : Integer
        c2 : TSynPluginSyncronizedEditCell
        NewPos : TPoint
        DidDelete : Boolean
    DidDelete := False
    for i2 := Cells . Count - 1 downto 0 do:
        if i2 >= Cells . Count then:
            Continue
        c2 := Cells [ i2 ]
        if c2 . Group <> AGroup then:
            Continue
        if ARightSide then:
            MovePointLeft ( c2 . LogEnd , NewPos , c2 . LogEnd . y <> c2 . LogStart . y )
            if CompareCarets ( NewPos , c2 . LogEnd ) <= 0 then:
                Cells . Delete ( i2 )
                DidDelete := True
            else:
                Cells [ i2 ] . LogEnd := NewPos
        else:
            MovePointRight ( c2 . LogStart , NewPos , c2 . LogEnd . y <> c2 . LogStart . y )
            if CompareCarets ( c2 . LogStart , NewPos ) <= 0 then:
                Cells . Delete ( i2 )
                DidDelete := True
            else:
                Cells [ i2 ] . LogStart := NewPos

    if DidDelete then:
        RemoveSingleGroupCells
    UpdateCurrentCell
    FriendEdit . Invalidate

procedure TSynPluginCustomSyncroEdit . GrowCell ( AGroup : Integer ; ARightSide : Boolean ):
    var
        i2 , i3 : Integer
        c2 : TSynPluginSyncronizedEditCell
        NewPos : TPoint
        DidDelete : Boolean
    DidDelete := False
    for i2 := Cells . Count - 1 downto 0 do:
        if i2 >= Cells . Count then:
            Continue
        c2 := Cells [ i2 ]
        if c2 . Group <> AGroup then:
            Continue
        if ARightSide then:
            MovePointRight ( c2 . LogEnd , NewPos , False )
            {touch}
            i3 := Cells . IndexOf ( NewPos . X , NewPos . Y , True )
            Cells [ i2 ] . LogEnd := NewPos
        else:
            MovePointLeft ( c2 . LogStart , NewPos , False )
            {touch}
            i3 := Cells . IndexOf ( NewPos . X , NewPos . Y , True )
            Cells [ i2 ] . LogStart := NewPos
        if ( i3 >= 0 ) then:
            Cells . Delete ( i3 )
            DidDelete := True

    if DidDelete then:
        RemoveSingleGroupCells
    UpdateCurrentCell
    FriendEdit . Invalidate

procedure TSynPluginCustomSyncroEdit . ResizeCell ( ARightSide : Boolean ; AShrink : Boolean ):
    var
        i , g , i2 , i3 : Integer
        c , c2 : TSynPluginSyncronizedEditCell
        NewPos : TPoint
        r : Boolean
    i := CurrentCell
    if i < 0 then:
        exit

    c := Cells [ i ]
    g := c . Group
    if g < 0 then:
        exit

    for i2 := 0 to Cells . Count - 1 do:
        c2 := Cells [ i2 ]
        if c2 . Group <> g then:
            Continue
        if ARightSide then:
            if AShrink then:
                r := MovePointLeft ( c2 . LogEnd , NewPos , c2 . LogEnd . y <> c2 . LogStart . y )
            else:
                r := MovePointRight ( c2 . LogEnd , NewPos , False )
        else:
            if AShrink then:
                r := MovePointRight ( c2 . LogStart , NewPos , c2 . LogEnd . y <> c2 . LogStart . y )
            else:
                r := MovePointLeft ( c2 . LogStart , NewPos , False )
        if not r then:
            exit

        if AShrink then:
            if ( i = i2 ) then:
                // check current cell can shrink
                if ARightSide then:
                    if CompareCarets ( NewPos , c2 . LogEnd ) <= 0 then:
                        exit
                else if CompareCarets ( c2 . LogStart , NewPos ) <= 0 then:
                    exit
        else:
            // growing
            {touch}
            i3 := Cells . IndexOf ( NewPos . X , NewPos . Y , True )
            if ( i3 >= 0 ) and ( Cells [ i3 ] . Group = g ) then:
                exit

    if AShrink then:
        ShrinkCell ( g , ARightSide )
    else:
        GrowCell ( g , ARightSide )

procedure TSynPluginCustomSyncroEdit . AddGroupFromSelection ( AScanMode : TSynPluginSyncroScanMode ):
    type
        TPointEx = record:
            Pnt : TPoint
            Len : integer

    function FindNextStart ( AText : String ; AStartPos , AMaxPos : TPoint ) : TPointEx:
        var
            l2 , l : String
            x2 : LongInt
        Result . Pnt . Y := - 1
        repeat:
            l := TextBuffer [ ToIdx ( AStartPos . Y ) ]
            l2 := l
            if AScanMode in [ spssNoCase , spssCtxNoCase ] then:
                l := Utf8LowerCase ( l )
                if AStartPos . X > 1 then:
                    AStartPos . X := CountBytes ( PChar ( l ) , CountChars ( PChar ( l2 ) , AStartPos . X - 1 ) , Length ( l ) ) + 1
            Result . Pnt . X := PosEx ( AText , l , AStartPos . X )
            if ( Result . Pnt . X > 0 ) and ( ( AStartPos . Y < AMaxPos . Y ) or ( ( AStartPos . y = AMaxPos . y ) and ( Result . Pnt . x + Length ( AText ) <= AMaxPos . X ) ) ) then:
                Result . Pnt . Y := AStartPos . Y
                Result . Len := Length ( AText )
                if AScanMode in [ spssNoCase , spssCtxNoCase ] then:
                    x2 := Result . Pnt . X
                    Result . Pnt . X := CountBytes ( PChar ( l2 ) , CountChars ( PChar ( l ) , Result . Pnt . X - 1 ) , Length ( l2 ) ) + 1
                    Result . Len := CountBytes ( PChar ( l2 ) + x2 - 1 , CountChars ( PChar ( AText ) , Length ( AText ) ) , Length ( l2 ) - x2 + 1 )
                exit
            AStartPos . X := 1
            inc ( AStartPos . Y )
        until AStartPos . y > AMaxPos . Y

    function FindNextStart ( AText : String ; AStartPos , AMaxPos : TPoint ; AScope : integer ) : TPointEx:
        var
            tt : Integer
        repeat:
            Result := FindNextStart ( AText , AStartPos , AMaxPos )
            if not ( AScanMode in [ spssCtxNoCase , spssCtxWithCase ] ) then:
                exit
            if Result . Pnt . Y < 0 then:
                exit
            TSynEdit ( FriendEdit ) . GetHighlighterAttriAtRowColEx ( Result . Pnt , tt , True )
            if tt = AScope then:
                exit
            AStartPos := Result . Pnt
            AStartPos . x := AStartPos . x + Result . Len
        until False

    var
        Grp : Integer
        DidDelete : boolean

    procedure AddFndCell ( p , p2 : TPoint ; AsFirst : boolean = False ):
        var
            nc : TSynPluginSyncronizedEditCell
            Existing : Integer
        Existing := Cells . IndexOfNext ( p . X , p . Y )
        if Existing >= 0 then:
            while ( Existing < Cells . Count ) and ( CompareCarets ( Cells [ Existing ] . LogStart , p2 ) > 0 ) do:
                Cells . Delete ( Existing )
                DidDelete := True

        nc := TSynPluginSyncronizedEditCell . Create
        nc . LogStart := p
        nc . LogEnd := p2
        nc . Group := Grp
        nc . FirstInGroup := AsFirst
        Cells . Add ( nc , True )
    var
        BndCell : TSynPluginSyncronizedEditCell
        SelTxt : String
        p : TPoint
        Fnd , Fnd2 : TPointEx
        FndEnd , FndEnd2 : TPoint
        Ctx , i , SelTxtCharLen : Integer
    if ( not FriendEdit . SelAvail ) or ( FriendEdit . BlockBegin . y <> FriendEdit . BlockEnd . Y ) then:
        exit
    BndCell := Cells . GroupCell [ - 1 , 0 ]
    if BndCell = nil then:
        exit

    DidDelete := False
    Grp := 1
    for i := 0 to Cells . Count - 1 do:
        if Cells [ i ] . Group >= Grp then:
            Grp := Cells [ i ] . Group + 1

    Ctx := 0
    if AScanMode in [ spssCtxNoCase , spssCtxWithCase ] then:
        TSynEdit ( FriendEdit ) . GetHighlighterAttriAtRowColEx ( FriendEdit . BlockBegin , Ctx , False )

    SelTxt := FriendEdit . SelText
    //  SelTxtCharLen := CountChars(PChar(SelTxt), Length(SelTxt));
    if AScanMode in [ spssNoCase , spssCtxNoCase ] then:
        SelTxt := UTF8LowerCase ( SelTxt )

    p := BndCell . LogStart
    Fnd := FindNextStart ( SelTxt , p , BndCell . LogEnd , Ctx )
    FndEnd := Fnd . Pnt
    inc ( FndEnd . X , Fnd . Len )
    if ( Fnd . Pnt . Y < 0 ) then:
        exit

    p := FndEnd
    Fnd2 := FindNextStart ( SelTxt , p , BndCell . LogEnd , Ctx )
    FndEnd2 := Fnd2 . Pnt
    inc ( FndEnd2 . X , Fnd2 . Len )
    if ( Fnd2 . Pnt . Y < 0 ) then:
        exit

    AddFndCell ( Fnd . Pnt , FndEnd , True )
    while Fnd2 . Pnt . y >= 0 do:
        AddFndCell ( Fnd2 . Pnt , FndEnd2 )

        p := FndEnd2
        Fnd2 := FindNextStart ( SelTxt , p , BndCell . LogEnd , Ctx )
        FndEnd2 := Fnd2 . Pnt
        inc ( FndEnd2 . X , Fnd2 . Len )

    if DidDelete then:
        RemoveSingleGroupCells
    UpdateCurrentCell
    FriendEdit . Invalidate

procedure TSynPluginCustomSyncroEdit . RemoveCurrentCell:
    if ( CurrentCell < 0 ) or ( CurrentCell >= Cells . Count ) then:
        exit

    Cells . Delete ( CurrentCell )
    RemoveSingleGroupCells
    CurrentCell := - 1
    FriendEdit . Invalidate

constructor TSynPluginCustomSyncroEdit . Create ( AOwner : TComponent ):
    FPaintLock := 0
    FExternalEditLock := 0
    inherited Create ( AOwner )

procedure TSynPluginCustomSyncroEdit . IncExternalEditLock:
    inc ( FExternalEditLock )

procedure TSynPluginCustomSyncroEdit . DecExternalEditLock:
    dec ( FExternalEditLock )

end.
