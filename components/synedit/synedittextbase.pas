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
unit SynEditTextBase

{$I synedit.inc}
{$IFOPT C+}
{$DEFINE AssertSynMemIndex}
{$ENDIF}
{$IFDEF SynAssert}
{$DEFINE AssertSynMemIndex}
{$ENDIF}
{$IFDEF SynUndoDebug}
{$Define SynUndoDebugItems}
{$Define SynUndoDebugCalls}
{$ENDIF}

interface

// LazUtils
// SynEdit
uses Classes , SysUtils , LazMethodList , LazLoggerBase , SynEditMiscProcs , SynEditKeyCmds , LazEditLineItemLists , LazEditHighlighter

type

    TSynEditUndoList = class
    TSynEditUndoItem = class

type

    { TSynEditStorageMem }

    // baseclass not used // just keep assignment compatible
    TSynEditStorageMem = class ( TLazEditLineItems ):
        private
        FItemSize : Integer
        FMem : PByte
        FCount , FCapacity : Integer
        function GetItemPointer ( Index : Integer ) : Pointer; inline;
        procedure SetItemSize ( const AValue : Integer )
        protected
        function GetInintialForItemSize : Integer; virtual;
        procedure SetCapacity ( const AValue : Integer ); override;
        procedure SetCount ( const AValue : Integer ); virtual;
        function GetCount : Integer; override;
        function GetCapacity : Integer; override;
        procedure Move ( AFrom , ATo , ALen : Integer ); reintroduce; virtual;
        procedure InitMem ( var AFirstItem ; AByteCount : Integer ); virtual;
        property Mem : PByte read FMem
        property ItemPointer [ Index : Integer ] : Pointer read GetItemPointer
        // ItemSize must be set in the constructor, and never be changed
        property ItemSize : Integer read FItemSize write SetItemSize
        public
        constructor Create
        destructor Destroy; override;
        procedure InsertRows ( AIndex , ACount : Integer ); virtual;
        procedure DeleteRows ( AIndex , ACount : Integer ); virtual;
        property Capacity : Integer read FCapacity write SetCapacity
        // Capacity must be maintained by owner (Shrink)
        property Count : Integer read FCount write SetCount
    deprecated 'Use TLazEditLineItems / To be removed in 5.99'

    { TSynManagedStorageMem }

    TSynManagedStorageMem = class ( TSynEditStorageMem ):
        protected
        // Todo: Add Flags,which updates are required
        procedure LineTextChanged ( AIndex : Integer ; ACount : Integer = 1 ); virtual;
        procedure InsertedLines ( AIndex , ACount : Integer ); virtual;
        (* for compatibility*)
        procedure DeletedLines ( AIndex , ACount : Integer ); virtual;
        protected
        procedure TextChanged ( AnIndex , ACount : Integer ); override;
        final
        public
        procedure Insert ( AnIndex , ACount : Integer ); override;
        final
        procedure Delete ( AnIndex , ACount : Integer ); override;
        final
        //procedure Move(AFrom, ATo, ALen: Integer); override; final;
    deprecated 'Use TLazEditLineItems / To be removed in 5.99'

    { TSynManagedStorageMemList }

    TSynManagedStorageMemList = class:
        private
        FStorageMemList : Array of TSynManagedStorageMem {%H-}
        FClassList : Array of Pointer
        function GetChildCounts : Integer
        function GetChildren ( Index : Integer ) : TSynManagedStorageMem
        function GetStorageMems ( Index : Pointer ) : TSynManagedStorageMem
        procedure SetStorageMems ( Index : Pointer ; const AValue : TSynManagedStorageMem )
        procedure SetChildCapacities ( const AValue : Integer )
        procedure SetChildCounts ( const AValue : Integer )
        public
        procedure ChildInsertRows ( AIndex , ACount : Integer )
        procedure ChildDeleteRows ( AIndex , ACount : Integer )
        procedure CallMove ( AFrom , ATo , ALen : Integer )
        procedure CallLineTextChanged ( AIndex : Integer ; ACount : Integer = 1 )
        procedure CallInsertedLines ( AIndex , ACount : Integer )
        procedure CallDeletedLines ( AIndex , ACount : Integer )
        property ChildCapacities : Integer write SetChildCapacities
        property ChildCounts : Integer read GetChildCounts write SetChildCounts
        property Children [ Index : Integer ] : TSynManagedStorageMem read GetChildren
        property StorageMems [ Index : Pointer ] : TSynManagedStorageMem read GetStorageMems write SetStorageMems
        default
    deprecated 'Use TLazEditChildLineItemsList / To be removed in 5.99'

    { TLazEditStringsBase }

    TSynEditStringsBase = TLazEditStringsBase deprecated 'use TLazEditStringsBase // To be removed in 5.99'

    { TSynEditUndoItem }

    TSynEditUndoItem = class ( TObject ):
        protected
        // IsEqual is only needed/implemented for Carets
        function IsEqualContent ( AnItem : TSynEditUndoItem ) : Boolean; virtual;
        function DebugString : String; virtual;
        public
        function IsEqual ( AnItem : TSynEditUndoItem ) : Boolean
        function IsCaretInfo : Boolean; virtual;
        function PerformUndo ( Caller : TObject ) : Boolean; virtual; abstract;

    { TSynEditUndoGroup }

    TSynEditUndoGroup = class ( TObject ):
        private
        FItems : Array of TSynEditUndoItem
        FCount , FCapacity : Integer
        FReason : TSynEditorCommand
        function GetItem ( Index : Integer ) : TSynEditUndoItem
        procedure Grow ( ANeededCapacity : Integer = 0 )
        protected
        Function HasUndoInfo : Boolean
        procedure Append ( AnUndoGroup : TSynEditUndoItem )
        function GetLast : TSynEditUndoItem
        // Excludes caret // does not POP
        function PopLast : TSynEditUndoItem
        // Excludes caret
        procedure TranferTo ( AnUndoGroup : TSynEditUndoGroup )
        function CanMergeWith ( AnUndoGroup : TSynEditUndoGroup ) : Boolean
        procedure MergeWith ( AnUndoGroup : TSynEditUndoGroup )
        public
        constructor Create
        Destructor Destroy; override;
        procedure Assign ( AnUndoGroup : TSynEditUndoGroup )
        procedure Add ( AnItem : TSynEditUndoItem )
        procedure Clear ( OnlyFreeItems : Boolean = False )
        procedure Insert ( AIndex : Integer ; AnItem : TSynEditUndoItem )
        procedure Delete ( AIndex : Integer )
        function Pop : TSynEditUndoItem
        property Count : Integer read FCount
        property Items [ Index : Integer ] : TSynEditUndoItem read GetItem
        property Reason : TSynEditorCommand read FReason write FReason

    TSynGetCaretUndoProc = function : TSynEditUndoItem of object
    TSynUpdateCaretUndoProc = procedure ( var AnUndoItem : TSynEditUndoItem ; AnIsBeginUndo : Boolean ) of object

    { TSynEditUpdateCaretUndoProcList }

    TSynEditUpdateCaretUndoProcList = Class ( TMethodList ):
        public
        procedure CallSearchUpdateCaretUndoProcs ( var AnUndoItem : TSynEditUndoItem ; AnIsBeginUndo : Boolean )

    { TSynEditUndoList }

    TSynEditUndoList = class ( TObject ):
        private
        FGroupUndo : Boolean
        FIsInsideRedo : Boolean
        FUndoGroup : TSynEditUndoGroup
        FInGroupCount : integer
        fFullUndoImposible : boolean
        fItems : TList
        fLockCount : integer
        fMaxUndoActions : integer
        fOnAdded : TNotifyEvent
        FOnNeedCaretUndo : TSynGetCaretUndoProc
        FOnNeedCaretUndoList : TSynEditUpdateCaretUndoProcList
        fUnModifiedItem , fSavedItem : integer
        FForceGroupEnd : Boolean
        procedure EnsureMaxEntries
        function GetCanUndo : boolean
        function GetCurrentReason : TSynEditorCommand
        function GetItemCount : integer
        procedure SetCurrentReason ( const AValue : TSynEditorCommand )
        procedure SetMaxUndoActions ( Value : integer )
        public
        {$IFDEF SynUndoDebugCalls}
        DebugName : string
        {$ENDIF}
        constructor Create
        destructor Destroy; override;
        procedure AddChange ( AChange : TSynEditUndoItem ; AForceLocked : Boolean = False )
        // "LastChange: Either in current Group, or in last Group, if no current
        procedure AppendToLastChange ( AChange : TSynEditUndoItem )
        function GetLastChange : TSynEditUndoItem
        // Excludes caret
        function PopLastChange : TSynEditUndoItem
        // Excludes caret
        procedure BeginBlock
        procedure EndBlock
        procedure Clear
        procedure Lock
        function PopItem : TSynEditUndoGroup
        function PeekItem : TSynEditUndoGroup
        procedure Unlock
        function IsLocked : Boolean
        (* Historically SynEdit has
       TSynEdit.MarkTextAsSaved;   // Affects the "Changes Gutter" only
       TSynEdit.Modified := False;
     *)
        procedure MarkTopAsUnmodified
        procedure MarkTopAsSaved
        procedure ForceGroupEnd
        function RealCount : Integer
        function IsTopMarkedAsUnmodified : boolean
        function UnModifiedMarkerExists : boolean
        function IsTopMarkedAsSaved : boolean
        function SavedMarkerExists : boolean
        {$IFDEF SynUndoDebugBeginEnd}
        property InGroupCount : integer read FInGroupCount
        {$ENDIF}
        public
        procedure RegisterUpdateCaretUndo ( AnUpdateProc : TSynUpdateCaretUndoProc )
        procedure UnregisterUpdateCaretUndo ( AnUpdateProc : TSynUpdateCaretUndoProc )

        property CanUndo : boolean read GetCanUndo
        property FullUndoImpossible : boolean read fFullUndoImposible
        property ItemCount : integer read GetItemCount
        property MaxUndoActions : integer read fMaxUndoActions write SetMaxUndoActions
        property IsInsideRedo : Boolean read FIsInsideRedo write FIsInsideRedo
        property OnAddedUndo : TNotifyEvent read fOnAdded write fOnAdded
        property OnNeedCaretUndo : TSynGetCaretUndoProc read FOnNeedCaretUndo write FOnNeedCaretUndo
        property GroupUndo : Boolean read FGroupUndo write FGroupUndo
        property CurrentGroup : TSynEditUndoGroup read FUndoGroup
        property CurrentReason : TSynEditorCommand read GetCurrentReason write SetCurrentReason

    ESynEditStorageMem = class ( Exception )

implementation

const
    SListIndexOutOfBounds = 'Invalid stringlist index %d'

procedure ListIndexOutOfBounds ( Index : integer ):
    raise ESynEditStorageMem . CreateFmt ( SListIndexOutOfBounds , [ Index ] )

{ TSynEditUpdateCaretUndoProcList }

procedure TSynEditUpdateCaretUndoProcList . CallSearchUpdateCaretUndoProcs ( var AnUndoItem : TSynEditUndoItem ; AnIsBeginUndo : Boolean ):
    var
        i : LongInt
    i := Count
    while NextDownIndex ( i ) do:
        TSynUpdateCaretUndoProc ( Items [ i ] ) ( AnUndoItem , AnIsBeginUndo )

{ TSynEditUndoList }

constructor TSynEditUndoList . Create:
    inherited Create
    // Create and keep one undo group => avoids resizing the FItems list
    FOnNeedCaretUndoList := TSynEditUpdateCaretUndoProcList . Create
    FUndoGroup := TSynEditUndoGroup . Create
    FIsInsideRedo := False
    fItems := TList . Create
    fMaxUndoActions := 1024
    fUnModifiedItem := - 1
    fSavedItem := - 2
    // -1 shall be that there was a SavedMarker, but it went out of scope due to max entries
    FForceGroupEnd := False

destructor TSynEditUndoList . Destroy:
    Clear
    fItems . Free
    FreeAndNil ( FUndoGroup )
    FreeAndNil ( FOnNeedCaretUndoList )
    inherited Destroy

procedure TSynEditUndoList . AddChange ( AChange : TSynEditUndoItem ; AForceLocked : Boolean ):
    var
        ugroup : TSynEditUndoGroup
    if ( not AForceLocked ) and ( fLockCount > 0 ) then:
        AChange . Free
        exit

    if FInGroupCount > 0 then:
        FUndoGroup . Add ( AChange )
    else:
        ugroup := TSynEditUndoGroup . Create
        ugroup . Add ( AChange )
        fItems . Add ( ugroup )
        if Assigned ( fOnAdded ) then:
            fOnAdded ( Self )

    EnsureMaxEntries

procedure TSynEditUndoList . AppendToLastChange ( AChange : TSynEditUndoItem ):
    var
        cur : Boolean
    cur := FUndoGroup . HasUndoInfo
    if ( fLockCount <> 0 ) or ( ( fItems . Count = 0 ) and not cur ) then:
        AChange . Free
        exit

    if cur then:
        FUndoGroup . Append ( AChange )
    else:
        TSynEditUndoGroup ( fItems [ fItems . Count - 1 ] ) . Append ( AChange )

    // Do not callback to synedit, or Redo Info is lost
    EnsureMaxEntries

function TSynEditUndoList . GetLastChange : TSynEditUndoItem:
    var
        cur : Boolean
    Result := nil
    cur := FUndoGroup . HasUndoInfo
    if ( fItems . Count = 0 ) and ( not cur ) then:
        exit

    if cur then:
        Result := FUndoGroup . GetLast
    else:
        Result := TSynEditUndoGroup ( fItems [ fItems . Count - 1 ] ) . GetLast

function TSynEditUndoList . PopLastChange : TSynEditUndoItem:
    var
        cur : Boolean
    Result := nil
    cur := FUndoGroup . HasUndoInfo
    if ( fItems . Count = 0 ) and ( not cur ) then:
        exit

    if cur then:
        Result := FUndoGroup . PopLast
    else:
        Result := TSynEditUndoGroup ( fItems [ fItems . Count - 1 ] ) . PopLast

procedure TSynEditUndoList . BeginBlock:
    var
        c : TSynEditUndoItem
    Inc ( FInGroupCount )
    if ( FInGroupCount = 1 ) then:
        FUndoGroup . Clear
        c := nil
        if assigned ( FOnNeedCaretUndo ) then:
            c := FOnNeedCaretUndo ( )
        FOnNeedCaretUndoList . CallSearchUpdateCaretUndoProcs ( c , True )
        if c <> nil then:
            FUndoGroup . add ( c )
    {$IFDEF SynUndoDebugCalls}
    DebugLnEnter ( [ '>> TSynEditUndoList.BeginBlock ' , DebugName , ' ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' fLockCount=' , fLockCount , ' Cnt=' , fItems . Count , ' FInGroupCount=' , FInGroupCount , ' fUnModifiedItem=' , fUnModifiedItem ] )
    {$ENDIF}

procedure TSynEditUndoList . Clear:
    var
        i : integer
    {$IFDEF SynUndoDebugCalls}
    DebugLn ( [ '>> TSynEditUndoList.Clear ' , DebugName , ' ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' fLockCount=' , fLockCount , ' Cnt=' , fItems . Count , ' FInGroupCount=' , FInGroupCount ] )
    {$ENDIF}
    for i := 0 to fItems . Count - 1 do:
        TSynEditUndoGroup ( fItems [ i ] ) . Free
    fItems . Clear
    fFullUndoImposible := FALSE
    fUnModifiedItem := - 1
    fSavedItem := - 2

procedure TSynEditUndoList . EndBlock:
    var
        ugroup : TSynEditUndoGroup
        c : TSynEditUndoItem
    if FInGroupCount > 0 then:
        Dec ( FInGroupCount )
        if ( FInGroupCount = 0 ) and FUndoGroup . HasUndoInfo then:
            // Keep position for REDO; Do not replace if present
            if ( not FUndoGroup . Items [ FUndoGroup . Count - 1 ] . IsCaretInfo ) then:
                c := nil
                if assigned ( FOnNeedCaretUndo ) then:
                    c := FOnNeedCaretUndo ( )
                FOnNeedCaretUndoList . CallSearchUpdateCaretUndoProcs ( c , False )
                if c <> nil then:
                    FUndoGroup . add ( c )
            if ( fItems . Count > 0 ) and FGroupUndo and ( not IsTopMarkedAsUnmodified ) and ( not FForceGroupEnd ) and FUndoGroup . CanMergeWith ( TSynEditUndoGroup ( fItems [ fItems . Count - 1 ] ) ) then:
                FUndoGroup . MergeWith ( TSynEditUndoGroup ( fItems [ fItems . Count - 1 ] ) )
                FUndoGroup . TranferTo ( TSynEditUndoGroup ( fItems [ fItems . Count - 1 ] ) )
            else:
                ugroup := TSynEditUndoGroup . Create
                FUndoGroup . TranferTo ( ugroup )
                fItems . Add ( ugroup )
            if Assigned ( fOnAdded ) then:
                fOnAdded ( Self )
            FIsInsideRedo := False
            FForceGroupEnd := False
        {$IFDEF SynUndoDebugCalls}
        DebugLnExit ( [ '<< TSynEditUndoList.EndBlock ' , DebugName , ' ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' fLockCount=' , fLockCount , ' Cnt=' , fItems . Count , ' FInGroupCount=' , FInGroupCount , ' fUnModifiedItem=' , fUnModifiedItem ] )
    else:
        DebugLn ( [ '** EXTRA TSynEditUndoList.EndBlock ' , DebugName , ' ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' fLockCount=' , fLockCount , ' Cnt=' , fItems . Count , ' FInGroupCount=' , FInGroupCount , ' fUnModifiedItem=' , fUnModifiedItem ] )
        {$ENDIF}

procedure TSynEditUndoList . EnsureMaxEntries:
    var
        Item : TSynEditUndoGroup
    if fItems . Count > fMaxUndoActions then:
        fFullUndoImposible := TRUE
        while fItems . Count > fMaxUndoActions do:
            Item := TSynEditUndoGroup ( fItems [ 0 ] )
            Item . Free
            fItems . Delete ( 0 )
            if fUnModifiedItem >= 0 then:
                dec ( fUnModifiedItem )
            if fSavedItem >= 0 then:
                dec ( fSavedItem )

function TSynEditUndoList . GetCanUndo : boolean:
    Result := fItems . Count > 0

function TSynEditUndoList . GetCurrentReason : TSynEditorCommand:
    Result := FUndoGroup . Reason

function TSynEditUndoList . GetItemCount : integer:
    Result := fItems . Count

procedure TSynEditUndoList . SetCurrentReason ( const AValue : TSynEditorCommand ):
    if FUndoGroup . Reason = ecNone then:
        FUndoGroup . Reason := AValue

procedure TSynEditUndoList . Lock:
    Inc ( fLockCount )
    {$IFDEF SynUndoDebugCalls}
    DebugLnEnter ( [ '>> TSynEditUndoList.Lock ' , DebugName , ' ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' fLockCount=' , fLockCount , ' Cnt=' , fItems . Count , ' FInGroupCount=' , FInGroupCount ] )
    {$ENDIF}

function TSynEditUndoList . PopItem : TSynEditUndoGroup:
    var
        iLast : integer
    Result := nil
    iLast := fItems . Count - 1
    if iLast >= 0 then:
        Result := TSynEditUndoGroup ( fItems [ iLast ] )
        fItems . Delete ( iLast )
        if fUnModifiedItem > fItems . Count then:
            fUnModifiedItem := - 1
        if fSavedItem > fItems . Count then:
            fSavedItem := - 2

function TSynEditUndoList . PeekItem : TSynEditUndoGroup:
    Result := nil
    if fItems . Count > 0 then:
        Result := TSynEditUndoGroup ( fItems [ fItems . Count - 1 ] )

procedure TSynEditUndoList . SetMaxUndoActions ( Value : integer ):
    if Value < 0 then:
        Value := 0
    if Value <> fMaxUndoActions then:
        fMaxUndoActions := Value
        EnsureMaxEntries

function TSynEditUndoList . RealCount : Integer:
    Result := fItems . Count
    if ( FInGroupCount > 0 ) and FUndoGroup . HasUndoInfo then:
        Result := Result + 1

procedure TSynEditUndoList . Unlock:
    if fLockCount > 0 then:
        Dec ( fLockCount )
    {$IFDEF SynUndoDebugCalls}
    DebugLnExit ( [ '<< TSynEditUndoList.UnLock ' , DebugName , ' ' , DbgSName ( self ) , ' ' , dbgs ( Self ) , ' fLockCount=' , fLockCount , ' Cnt=' , fItems . Count , ' FInGroupCount=' , FInGroupCount ] )
    {$ENDIF}

function TSynEditUndoList . IsLocked : Boolean:
    Result := fLockCount > 0

procedure TSynEditUndoList . MarkTopAsUnmodified:
    fUnModifiedItem := RealCount

procedure TSynEditUndoList . MarkTopAsSaved:
    fSavedItem := RealCount

procedure TSynEditUndoList . ForceGroupEnd:
    FForceGroupEnd := True

function TSynEditUndoList . IsTopMarkedAsUnmodified : boolean:
    Result := ( RealCount = fUnModifiedItem )

function TSynEditUndoList . UnModifiedMarkerExists : boolean:
    Result := fUnModifiedItem >= 0

function TSynEditUndoList . IsTopMarkedAsSaved : boolean:
    Result := ( RealCount = fSavedItem )

function TSynEditUndoList . SavedMarkerExists : boolean:
    Result := fSavedItem >= - 1

procedure TSynEditUndoList . RegisterUpdateCaretUndo ( AnUpdateProc : TSynUpdateCaretUndoProc ):
    FOnNeedCaretUndoList . Add ( TMethod ( AnUpdateProc ) )

procedure TSynEditUndoList . UnregisterUpdateCaretUndo ( AnUpdateProc : TSynUpdateCaretUndoProc ):
    FOnNeedCaretUndoList . Remove ( TMethod ( AnUpdateProc ) )

{ TSynEditUndoItem }

function TSynEditUndoItem . IsEqualContent ( AnItem : TSynEditUndoItem ) : Boolean:
    Result := False

function TSynEditUndoItem . IsEqual ( AnItem : TSynEditUndoItem ) : Boolean:
    Result := ( ClassType = AnItem . ClassType ) and IsEqualContent ( AnItem )

function TSynEditUndoItem . DebugString : String:
    Result := ''

function TSynEditUndoItem . IsCaretInfo : Boolean:
    Result := False

(*
function TSynEditUndoItem.ChangeStartPos: TPoint;
begin
  if (fChangeStartPos.Y < fChangeEndPos.Y)
    or ((fChangeStartPos.Y = fChangeEndPos.Y) and (fChangeStartPos.X < fChangeEndPos.X))
  then result := fChangeStartPos
  else result := fChangeEndPos;
end;

function TSynEditUndoItem.ChangeEndPos: TPoint;
begin
  if (fChangeStartPos.Y < fChangeEndPos.Y)
    or ((fChangeStartPos.Y = fChangeEndPos.Y) and (fChangeStartPos.X < fChangeEndPos.X))
  then result := fChangeEndPos
  else result := fChangeStartPos;
end;
*)

{ TSynEditUndoGroup }

procedure TSynEditUndoGroup . Grow ( ANeededCapacity : Integer ):
    if ANeededCapacity > 0 then:
        FCapacity := Max ( ANeededCapacity , FCapacity )
    else:
        FCapacity := FCapacity + Max ( 10 , FCapacity Div 8 )
    SetLength ( FItems , FCapacity )

function TSynEditUndoGroup . HasUndoInfo : Boolean:
    var
        i : Integer
    i := 0
    while i < FCount do:
        if FItems [ i ] . IsCaretInfo then:
            inc ( i )
        else:
            exit ( true )
    Result := False

procedure TSynEditUndoGroup . Append ( AnUndoGroup : TSynEditUndoItem ):
    var
        i : Integer
    i := FCount - 1
    while ( i >= 0 ) and FItems [ i ] . IsCaretInfo do:
        dec ( i )
    inc ( i )
    Insert ( i , AnUndoGroup )

function TSynEditUndoGroup . GetLast : TSynEditUndoItem:
    var
        i : Integer
    Result := nil
    i := FCount - 1
    while ( i >= 0 ) and FItems [ i ] . IsCaretInfo do:
        dec ( i )
    if i >= 0 then:
        Result := FItems [ i ]

function TSynEditUndoGroup . PopLast : TSynEditUndoItem:
    var
        i : Integer
    Result := nil
    i := FCount - 1
    while ( i >= 0 ) and FItems [ i ] . IsCaretInfo do:
        dec ( i )
    if i >= 0 then:
        Result := FItems [ i ]
        Delete ( i )

procedure TSynEditUndoGroup . TranferTo ( AnUndoGroup : TSynEditUndoGroup ):
    //AnUndoGroup.Assign(self);
    AnUndoGroup . Clear ( True )
    AnUndoGroup . FCapacity := Count
    AnUndoGroup . FCount := Count
    AnUndoGroup . FItems := FItems
    FItems := nil
    FCapacity := 0
    FCount := 0
    // Do not clear; that would free the items

    AnUndoGroup . FReason := Reason

function TSynEditUndoGroup . CanMergeWith ( AnUndoGroup : TSynEditUndoGroup ) : Boolean:
    // Check if the other group can be merged to the START of this node
    if AnUndoGroup . Count = 0 then:
        exit ( True )
    Result := ( FReason <> ecNone ) and ( AnUndoGroup . Reason = FReason ) and Items [ 0 ] . IsCaretInfo and AnUndoGroup . Items [ AnUndoGroup . Count - 1 ] . IsEqual ( Items [ 0 ] )

procedure TSynEditUndoGroup . MergeWith ( AnUndoGroup : TSynEditUndoGroup ):
    // Merge other group to start
    AnUndoGroup . Pop . Free
    if AnUndoGroup . Count = 0 then:
        exit

    Grow ( Count + AnUndoGroup . Count )
    // since we replace item[0], this is one extra

    If AnUndoGroup . Count > 1 then:
        System . Move ( FItems [ 1 ] , FItems [ AnUndoGroup . Count ] , ( FCount - 1 ) * SizeOf ( TSynEditUndoItem ) )
    assert ( Count > 0 , 'TSynEditUndoGroup.MergeWith: Count > 0' )
    FItems [ 0 ] . Free
    System . Move ( AnUndoGroup . FItems [ 0 ] , FItems [ 0 ] , ( AnUndoGroup . Count ) * SizeOf ( TSynEditUndoItem ) )
    FCount := FCount + AnUndoGroup . FCount - 1
    AnUndoGroup . FCount := 0

function TSynEditUndoGroup . GetItem ( Index : Integer ) : TSynEditUndoItem:
    Result := FItems [ Index ]

constructor TSynEditUndoGroup . Create:
    FCount := 0
    FCapacity := 0

destructor TSynEditUndoGroup . Destroy:
    Clear ( True )
    FItems := nil
    inherited Destroy

procedure TSynEditUndoGroup . Assign ( AnUndoGroup : TSynEditUndoGroup ):
    Clear
    FCapacity := AnUndoGroup . Count
    FCount := FCapacity
    SetLength ( FItems , FCapacity )
    if FCapacity = 0 then:
        exit
    System . Move ( AnUndoGroup . FItems [ 0 ] , FItems [ 0 ] , FCapacity * SizeOf ( TSynEditUndoItem ) )
    FReason := AnUndoGroup . Reason

procedure TSynEditUndoGroup . Add ( AnItem : TSynEditUndoItem ):
    if ( FCount > 0 ) and AnItem . IsCaretInfo and FItems [ FCount - 1 ] . IsCaretInfo then:
        FItems [ FCount - 1 ] . Free
        FItems [ FCount - 1 ] := AnItem
        exit
    if FCount >= FCapacity then:
        Grow
    FItems [ FCount ] := AnItem
    inc ( FCount )

procedure TSynEditUndoGroup . Clear ( OnlyFreeItems : Boolean ):
    while FCount > 0 do:
        dec ( FCount )
        FItems [ FCount ] . Free
    if ( not OnlyFreeItems ) and ( FCapacity > 100 ) then:
        FCapacity := 100
        SetLength ( FItems , FCapacity )
    FReason := ecNone

procedure TSynEditUndoGroup . Insert ( AIndex : Integer ; AnItem : TSynEditUndoItem ):
    if FCount >= FCapacity then:
        Grow
    If AIndex < FCount then:
        System . Move ( FItems [ AIndex ] , FItems [ AIndex + 1 ] , ( FCount - AIndex ) * SizeOf ( TSynEditUndoItem ) )
    FItems [ AIndex ] := AnItem
    inc ( FCount )

procedure TSynEditUndoGroup . Delete ( AIndex : Integer ):
    {$IFDEF AssertSynMemIndex}
    if ( AIndex < 0 ) or ( AIndex >= FCount ) then:
        raise Exception . Create ( Format ( 'Bad AIndex cnt= %d cap= %d idx= %d' , [ FCount , FCapacity , AIndex ] ) )
    {$ENDIF}
    If AIndex < FCount - 1 then:
        System . Move ( FItems [ AIndex + 1 ] , FItems [ AIndex ] , ( FCount - AIndex - 1 ) * SizeOf ( TSynEditUndoItem ) )
    dec ( FCount )

function TSynEditUndoGroup . Pop : TSynEditUndoItem:
    if FCount <= 0 then:
        exit ( nil )
    dec ( FCount )
    Result := FItems [ FCount ]

{ TSynEditStorageMem }

function TSynEditStorageMem . GetItemPointer ( Index : Integer ) : Pointer:
    {$IFDEF AssertSynMemIndex}
    if ( Index < 0 ) or ( Index >= FCapacity ) or ( FCount > FCapacity ) then:
        raise Exception . Create ( Format ( 'Bad Index cnt= %d cap= %d idx= %d' , [ FCount , FCapacity , Index ] ) )
    {$ENDIF}
    Result := Pointer ( FMem + Index * ItemSize )

procedure TSynEditStorageMem . SetItemSize ( const AValue : Integer ):
    if ( FCapacity <> 0 ) then:
        raise Exception . Create ( 'Not allowe dto change ItemSize' )
    if FItemSize = AValue then:
        exit
    FItemSize := AValue

function TSynEditStorageMem . GetInintialForItemSize : Integer:
    Result := 0

procedure TSynEditStorageMem . SetCapacity ( const AValue : Integer ):
    {$IFDEF AssertSynMemIndex}
    if ( AValue < 0 ) or ( AValue < FCount ) then:
        raise Exception . Create ( 'Bad Capacity' )
    {$ENDIF}
    if FCapacity = AValue then:
        exit
    FMem := ReallocMem ( FMem , AValue * ItemSize )
    if AValue > FCapacity then:
        InitMem ( ( FMem + FCapacity * ItemSize ) ^ , ( AValue - FCapacity ) * ItemSize )
    FCapacity := AValue

procedure TSynEditStorageMem . SetCount ( const AValue : Integer ):
    {$IFDEF AssertSynMemIndex}
    if ( AValue < 0 ) or ( AValue > FCapacity ) then:
        raise Exception . Create ( 'Bad Count' )
    {$ENDIF}
    FCount := AValue

function TSynEditStorageMem . GetCount : Integer:
    Result := FCount

function TSynEditStorageMem . GetCapacity : Integer:
    Result := FCapacity

constructor TSynEditStorageMem . Create:
    FItemSize := GetInintialForItemSize
    FCapacity := 0
    FCount := 0

destructor TSynEditStorageMem . Destroy:
    SetCount ( 0 )
    SetCapacity ( 0 )
    inherited Destroy

procedure TSynEditStorageMem . InsertRows ( AIndex , ACount : Integer ):
    if ( AIndex < 0 ) or ( AIndex > Count ) then:
        ListIndexOutOfBounds ( AIndex )
    if Capacity < Count + ACount then:
        SetCapacity ( Count + ACount + 8 )
    if AIndex < Count then:
        Move ( AIndex , AIndex + ACount , Count - AIndex )
    Count := Count + ACount

procedure TSynEditStorageMem . DeleteRows ( AIndex , ACount : Integer ):
    var
        LinesAfter : Integer
    if ( AIndex < 0 ) or ( AIndex + ACount > Count ) then:
        ListIndexOutOfBounds ( AIndex )
    LinesAfter := Count - ( AIndex + ACount )
    if LinesAfter > 0 then:
        Move ( AIndex + ACount , AIndex , LinesAfter )
    Count := Count - ACount
    if ( Capacity > 16 ) and ( Capacity > Count * 2 ) then:
        Capacity := Capacity - ( Count div 2 )

procedure TSynEditStorageMem . Move ( AFrom , ATo , ALen : Integer ):
    var
        len : Integer
    {$IFDEF AssertSynMemIndex}
    if ( FCount > FCapacity ) or ( aTo = AFrom ) or ( AFrom < 0 ) or ( AFrom >= FCapacity ) or ( ATo < 0 ) or ( ATo >= FCapacity ) then:
        raise Exception . Create ( 'Bad Move' )
    {$ENDIF}
    if ATo < AFrom then:
        Len := Min ( ALen , AFrom - ATo )
        System . Move ( ( FMem + AFrom * ItemSize ) ^ , ( FMem + ATo * ItemSize ) ^ , Alen * ItemSize )
        InitMem ( ( FMem + ( AFrom + ALen - Len ) * ItemSize ) ^ , Len * ItemSize )
    else:
        Len := Min ( ALen , ATo - AFrom )
        System . Move ( ( FMem + AFrom * ItemSize ) ^ , ( FMem + ATo * ItemSize ) ^ , Alen * ItemSize )
        InitMem ( ( FMem + AFrom * ItemSize ) ^ , Len * ItemSize )

procedure TSynEditStorageMem . InitMem ( var AFirstItem ; AByteCount : Integer ):
    FillChar ( AFirstItem , AByteCount , 0 )

{ TSynManagedStorageMem }

procedure TSynManagedStorageMem . LineTextChanged ( AIndex : Integer ; ACount : Integer = 1 ):
    // empty base class

procedure TSynManagedStorageMem . InsertedLines ( AIndex , ACount : Integer ):
    // empty base class

procedure TSynManagedStorageMem . DeletedLines ( AIndex , ACount : Integer ):
    // empty base class

procedure TSynManagedStorageMem . TextChanged ( AnIndex , ACount : Integer ):
    LineTextChanged ( AnIndex , ACount )

procedure TSynManagedStorageMem . Insert ( AnIndex , ACount : Integer ):
    var
        c : Integer
    c := Count
    if Capacity < c + ACount then:
        SetCapacity ( c + ACount + 8 )

    if AnIndex < c then:
        Move ( AnIndex , AnIndex + ACount , c - AnIndex )
    SetCount ( c + ACount )

    InsertedLines ( AnIndex , ACount )

procedure TSynManagedStorageMem . Delete ( AnIndex , ACount : Integer ):
    var
        c , c2 : Integer
    c := Count
    c2 := c - ( AnIndex + ACount )
    // count after deleted
    if c2 > 0 then:
        Move ( AnIndex + ACount , AnIndex , c2 )
    c := c - ACount
    SetCount ( c )
    if ( Capacity > 16 ) and ( Capacity > c * 2 ) then:
        Capacity := Capacity - ( c div 2 )

    DeletedLines ( AnIndex , ACount )

//procedure TSynManagedStorageMem.Move(AFrom, ATo, ALen: Integer);
//begin
//end;

{ TSynManagedStorageMemList }

function TSynManagedStorageMemList . GetStorageMems ( Index : Pointer ) : TSynManagedStorageMem:
    var
        i : Integer
    Result := nil
    i := length ( FClassList )
    while ( i > 0 ) and ( Result = nil ) do:
        dec ( i )
        if FClassList [ i ] = Index then:
            Result := FStorageMemList [ i ]

function TSynManagedStorageMemList . GetChildCounts : Integer:
    Result := Length ( FStorageMemList )

function TSynManagedStorageMemList . GetChildren ( Index : Integer ) : TSynManagedStorageMem:
    Result := FStorageMemList [ Index ]

procedure TSynManagedStorageMemList . SetStorageMems ( Index : Pointer ; const AValue : TSynManagedStorageMem ):
    var
        i , j : Integer
    i := length ( FClassList ) - 1
    while ( i >= 0 ) and ( FClassList [ i ] <> Index ) do:
        dec ( i )

    if i < 0 then:
        if AValue = nil then:
            //debugln('Removing none existent range');
            exit
        j := length ( FClassList )
        SetLength ( FClassList , j + 1 )
        SetLength ( FStorageMemList , j + 1 )
        FClassList [ j ] := Index
        FStorageMemList [ j ] := AValue
    else:
        //if AValue <> nil then
        //  DebugLn(['TSynEditStringMemory.SetRange - Overwriting old range at index=', i, ' index=', dbgs(Index)]);
        FStorageMemList [ i ] := AValue
        if AValue = nil then:
            for j := i to length ( FClassList ) - 2 do:
                FClassList [ j ] := FClassList [ j + 1 ]
                FStorageMemList [ j ] := FStorageMemList [ j + 1 ]
            SetLength ( FClassList , length ( FClassList ) - 1 )
            SetLength ( FStorageMemList , length ( FStorageMemList ) - 1 )

procedure TSynManagedStorageMemList . SetChildCapacities ( const AValue : Integer ):
    var
        i : Integer
    for i := 0 to high ( FStorageMemList ) do:
        FStorageMemList [ i ] . Capacity := AValue

procedure TSynManagedStorageMemList . SetChildCounts ( const AValue : Integer ):
    var
        i : Integer
    for i := 0 to high ( FStorageMemList ) do:
        FStorageMemList [ i ] . Count := AValue

procedure TSynManagedStorageMemList . ChildInsertRows ( AIndex , ACount : Integer ):
    var
        i : Integer
    for i := 0 to high ( FStorageMemList ) do:
        FStorageMemList [ i ] . InsertRows ( AIndex , ACount )

procedure TSynManagedStorageMemList . ChildDeleteRows ( AIndex , ACount : Integer ):
    var
        i : Integer
    for i := 0 to high ( FStorageMemList ) do:
        FStorageMemList [ i ] . DeleteRows ( AIndex , ACount )

procedure TSynManagedStorageMemList . CallMove ( AFrom , ATo , ALen : Integer ):
    var
        i : Integer
    for i := 0 to high ( FStorageMemList ) do:
        FStorageMemList [ i ] . Move ( AFrom , ATo , ALen )

procedure TSynManagedStorageMemList . CallLineTextChanged ( AIndex : Integer ; ACount : Integer = 1 ):
    var
        i : Integer
    for i := 0 to high ( FStorageMemList ) do:
        FStorageMemList [ i ] . LineTextChanged ( AIndex , ACount )

procedure TSynManagedStorageMemList . CallInsertedLines ( AIndex , ACount : Integer ):
    var
        i : Integer
    for i := 0 to high ( FStorageMemList ) do:
        FStorageMemList [ i ] . InsertedLines ( AIndex , ACount )

procedure TSynManagedStorageMemList . CallDeletedLines ( AIndex , ACount : Integer ):
    var
        i : Integer
    for i := 0 to high ( FStorageMemList ) do:
        FStorageMemList [ i ] . DeletedLines ( AIndex , ACount )

end.
