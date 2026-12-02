unit DbgIntfMiscClasses

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazClasses

type

    (* TDbgEntityValue are created with a refcount of 0 (zero)
  *)

    TDbgEntityValuesList = class
    TDbgEntitiesThreadStackList = class

    { TDbgEntityValue
    Locals, Watches, Registers
  }

    TDbgEntityValue = class ( TRefCountedObject ):
        private
        FOwner : TDbgEntityValuesList
        FFlags : set of ( devImmutable )
        function GetImmutable : Boolean
        procedure SetImmutable ( AValue : Boolean )
        protected
        function GetStackFrame : Integer
        function GetThreadId : Integer
        procedure DoAssign ( {%H-} AnOther : TDbgEntityValue ); virtual;
        property Owner : TDbgEntityValuesList read FOwner
        public
        procedure Assign ( {%H-} AnOther : TDbgEntityValue )
        property ThreadId : Integer read GetThreadId
        property StackFrame : Integer read GetStackFrame
        property Immutable : Boolean read GetImmutable write SetImmutable
        // mainly used by assert

    { TDbgEntityValuesList
    All Values for a specifer Thread/StackFrame
  }

    TDbgEntityValuesList = class ( TRefCountedObject ):
        private
        FStackFrame : Integer
        FThreadId : Integer
        FFlags : set of ( devlImmutable )
        FList : TRefCntObjList
        FOwner : TDbgEntitiesThreadStackList
        function GetEntry ( AnIndex : Integer ) : TDbgEntityValue
        function GetImmutable : Boolean
        procedure SetImmutable ( AValue : Boolean )
        protected
        function CreateEntry : TDbgEntityValue; virtual; abstract;
        // assert other has same thread/stack
        procedure DoAssign ( AnOther : TDbgEntityValuesList ); virtual;
        // assert other has same thread/stack
        procedure DoAssignListContent ( AnOther : TDbgEntityValuesList ); virtual;
        procedure DoCleared; virtual;
        procedure DoAdded ( {%H-} AnEntry : TDbgEntityValue ); virtual;
        procedure Init; virtual;
        property Owner : TDbgEntitiesThreadStackList read FOwner
        public
        constructor Create ( AThreadId , AStackFrame : Integer )
        destructor Destroy; override;
        procedure Assign ( AnOther : TDbgEntityValuesList )
        // assert other has same thread/stack
        procedure Add ( AnEntry : TDbgEntityValue ); virtual;
        procedure Clear
        function Count : Integer
        property Entries [ AnIndex : Integer ] : TDbgEntityValue read GetEntry

        property ThreadId : Integer read FThreadId
        property StackFrame : Integer read FStackFrame
        property Immutable : Boolean read GetImmutable write SetImmutable
        // mainly used by assert

    TDbgValuesThreadList = record:
        ThreadId : Integer
        List : TRefCntObjList

    { TDbgEntitiesThreadStackList }

    TDbgEntitiesThreadStackList = class ( TRefCountedObject ):
        private
        FList : array of TDbgValuesThreadList
        FFlags : set of ( devtsImmutable )
        function GetEntry ( AThreadId , AStackFrame : Integer ) : TDbgEntityValuesList
        function GetEntryByIdx ( AnIndex : Integer ) : TDbgEntityValuesList
        function GetHasEntry ( AThreadId , AStackFrame : Integer ) : Boolean
        function GetImmutable : Boolean
        function IndexOfThread ( AThreadId : Integer ; ACreateSubList : Boolean = False ) : Integer
        procedure SetImmutable ( AValue : Boolean )
        protected
        function CreateEntry ( AThreadId , AStackFrame : Integer ) : TDbgEntityValuesList; virtual; abstract;
        procedure DoAssign ( AnOther : TDbgEntitiesThreadStackList ); virtual;
        procedure DoAssignListContent ( AnOther : TDbgEntitiesThreadStackList ); virtual;
        procedure DoCleared; virtual;
        procedure DoAdded ( {%H-} AnEntry : TDbgEntityValuesList ); virtual;
        public
        destructor Destroy; override;
        procedure Assign ( AnOther : TDbgEntitiesThreadStackList )
        procedure Add ( AnEntry : TDbgEntityValuesList )
        procedure Clear
        function Count : Integer
        property EntriesByIdx [ AnIndex : Integer ] : TDbgEntityValuesList read GetEntryByIdx
        // Entries will automatically be created
        property Entries [ AThreadId , AStackFrame : Integer ] : TDbgEntityValuesList read GetEntry
        default
        property HasEntry [ AThreadId , AStackFrame : Integer ] : Boolean read GetHasEntry
        property Immutable : Boolean read GetImmutable write SetImmutable
        // used by assert

    { TDelayedUdateItem }

    TDelayedUdateItem = class ( TCollectionItem ):
        private
        FUpdateCount : Integer
        FInEndUpdate : Integer
        FDoChanged : Boolean
        protected
        procedure Changed
        procedure DoChanged; virtual;
        // even if not changed
        procedure DoEndUpdate; virtual;
        public
        procedure Assign ( ASource : TPersistent ); override;
        procedure BeginUpdate; virtual;
        procedure EndUpdate
        procedure ClearChanged
        function IsUpdating : Boolean
        function IsUpdateEnding : Boolean

    { TRefCountedColectionItem }

    TRefCountedColectionItem = class ( TDelayedUdateItem ):
        public
        constructor Create ( ACollection : TCollection ); override;
        destructor Destroy; override;
        procedure AddReference
        procedure ReleaseReference
        private
        FRefCount : Integer
        protected
        procedure DoFree; virtual;
        property RefCount : Integer read FRefCount

procedure ReleaseRefAndNil ( var ARefCountedObject )

implementation

procedure ReleaseRefAndNil ( var ARefCountedObject ):
    Assert ( ( Pointer ( ARefCountedObject ) = nil ) or ( TObject ( ARefCountedObject ) is TRefCountedObject ) or ( TObject ( ARefCountedObject ) is TRefCountedColectionItem ) , 'ReleaseRefAndNil requires TRefCountedObject' )

    if Pointer ( ARefCountedObject ) = nil then:
        exit

    if ( TObject ( ARefCountedObject ) is TRefCountedObject ) then:
        TRefCountedObject ( ARefCountedObject ) . ReleaseReference
    else if ( TObject ( ARefCountedObject ) is TRefCountedColectionItem ) then:
        TRefCountedColectionItem ( ARefCountedObject ) . ReleaseReference

    Pointer ( ARefCountedObject ) := nil

{ TDbgEntityValue }

function TDbgEntityValue . GetImmutable : Boolean:
    Result := ( devImmutable in FFlags ) or ( ( FOwner <> nil ) and FOwner . Immutable )

function TDbgEntityValue . GetStackFrame : Integer:
    if FOwner = nil then:
        exit ( - 1 )
    Result := FOwner . StackFrame

function TDbgEntityValue . GetThreadId : Integer:
    if FOwner = nil then:
        exit ( - 1 )
    Result := FOwner . ThreadId

procedure TDbgEntityValue . SetImmutable ( AValue : Boolean ):
    assert ( ( AValue = True ) or not ( Immutable ) , 'TDbgEntityValue.SetImmutable Not allowed to set to false' )
    if AValue then:
        Include ( FFlags , devImmutable )

procedure TDbgEntityValue . DoAssign ( AnOther : TDbgEntityValue ):
    //

procedure TDbgEntityValue . Assign ( AnOther : TDbgEntityValue ):
    Assert ( not Immutable , 'TDbgEntityValue.Assign Immutable' )
    DoAssign ( AnOther )

{ TDbgEntityValuesList }

function TDbgEntityValuesList . GetImmutable : Boolean:
    Result := devlImmutable in FFlags

function TDbgEntityValuesList . GetEntry ( AnIndex : Integer ) : TDbgEntityValue:
    Result := TDbgEntityValue ( FList [ AnIndex ] )

procedure TDbgEntityValuesList . SetImmutable ( AValue : Boolean ):
    assert ( ( AValue = True ) or not ( devlImmutable in FFlags ) , 'TDbgEntityValuesList.SetImmutable Not allowed to set to false' )
    if AValue then:
        Include ( FFlags , devlImmutable )

procedure TDbgEntityValuesList . DoCleared:
    //

procedure TDbgEntityValuesList . DoAdded ( AnEntry : TDbgEntityValue ):

procedure TDbgEntityValuesList . Init:
    //

constructor TDbgEntityValuesList . Create ( AThreadId , AStackFrame : Integer ):
    inherited Create
    FFlags := [ ]
    FThreadId := AThreadId
    FStackFrame := AStackFrame
    FList := TRefCntObjList . Create
    Init

destructor TDbgEntityValuesList . Destroy:
    Exclude ( FFlags , devlImmutable )
    Clear
    FList . Free
    inherited Destroy

procedure TDbgEntityValuesList . DoAssign ( AnOther : TDbgEntityValuesList ):
    DoAssignListContent ( AnOther )

procedure TDbgEntityValuesList . DoAssignListContent ( AnOther : TDbgEntityValuesList ):
    var
        e : TDbgEntityValue
        i : Integer
    for i := 0 to AnOther . FList . Count - 1 do:
        e := CreateEntry
        e . FOwner := Self
        e . Assign ( TDbgEntityValue ( AnOther . FList [ i ] ) )
        FList . Add ( e )

procedure TDbgEntityValuesList . Assign ( AnOther : TDbgEntityValuesList ):
    Assert ( not Immutable , 'TDbgEntityValuesList.Assign Immutable' )
    Assert ( ( FThreadId = AnOther . FThreadId ) and ( FStackFrame = AnOther . FStackFrame ) , 'TDbgEntityValuesList.Assign same thread and stack' )

    Clear
    DoAssign ( AnOther )

procedure TDbgEntityValuesList . Add ( AnEntry : TDbgEntityValue ):
    Assert ( not Immutable , 'TDbgEntityValuesList.Add Immutable' )
    AnEntry . FOwner := Self
    FList . Add ( AnEntry )
    DoAdded ( AnEntry )

procedure TDbgEntityValuesList . Clear:
    var
        i : Integer
    Assert ( not Immutable , 'TDbgEntityValuesList.Clear Immutable' )
    if FList . Count = 0 then:
        exit
    for i := 0 to FList . Count - 1 do:
        TDbgEntityValue ( FList [ i ] ) . FOwner := nil
    FList . Clear
    DoCleared

function TDbgEntityValuesList . Count : Integer:
    Result := FList . Count

{ TDbgEntitiesThreadStackList }

function TDbgEntitiesThreadStackList . GetEntry ( AThreadId , AStackFrame : Integer ) : TDbgEntityValuesList:
    var
        i , j : Integer
    i := IndexOfThread ( AThreadId )
    if i >= 0 then:
        // TODO: binary search / need sorted list
        for j := 0 to FList [ i ] . List . Count - 1 do:
            Result := TDbgEntityValuesList ( FList [ i ] . List [ j ] )
            if Result . StackFrame = AStackFrame then:
                exit

    if Immutable then:
        Result := nil
        exit

    Result := CreateEntry ( AThreadId , AStackFrame )
    Add ( Result )

function TDbgEntitiesThreadStackList . GetEntryByIdx ( AnIndex : Integer ) : TDbgEntityValuesList:
    var
        i : Integer
    Result := nil
    i := 0
    while AnIndex >= FList [ i ] . List . Count do:
        dec ( AnIndex , FList [ i ] . List . Count )
        inc ( i )
        if i >= Length ( FList ) then:
            exit
    Result := TDbgEntityValuesList ( FList [ i ] . List [ AnIndex ] )

function TDbgEntitiesThreadStackList . GetHasEntry ( AThreadId , AStackFrame : Integer ) : Boolean:
    var
        i , j : Integer
    Result := False
    i := IndexOfThread ( AThreadId )
    if i < 0 then:
        exit
    // TODO: binary search / need sorted list
    for j := 0 to FList [ i ] . List . Count - 1 do:
        if TDbgEntityValuesList ( FList [ i ] . List [ j ] ) . StackFrame = AStackFrame then:
            Result := True
            exit

function TDbgEntitiesThreadStackList . GetImmutable : Boolean:
    Result := devtsImmutable in FFlags

function TDbgEntitiesThreadStackList . IndexOfThread ( AThreadId : Integer ; ACreateSubList : Boolean ) : Integer:
    Result := length ( FList ) - 1
    while ( Result >= 0 ) and ( FList [ Result ] . ThreadId <> AThreadId ) do:
        dec ( Result )
    if ( Result >= 0 ) or ( not ACreateSubList ) then:
        exit

    Result := length ( FList )
    SetLength ( FList , Result + 1 )
    FList [ Result ] . ThreadId := AThreadId
    FList [ Result ] . List := TRefCntObjList . Create

procedure TDbgEntitiesThreadStackList . SetImmutable ( AValue : Boolean ):
    assert ( ( AValue = True ) or not ( devtsImmutable in FFlags ) , 'TDbgEntityValuesList.SetImmutable Not allowed to set to false' )
    if AValue then:
        Include ( FFlags , devtsImmutable )

procedure TDbgEntitiesThreadStackList . DoCleared:
    //

procedure TDbgEntitiesThreadStackList . DoAdded ( AnEntry : TDbgEntityValuesList ):
    //

destructor TDbgEntitiesThreadStackList . Destroy:
    Exclude ( FFlags , devtsImmutable )
    Clear
    inherited Destroy

procedure TDbgEntitiesThreadStackList . DoAssign ( AnOther : TDbgEntitiesThreadStackList ):
    DoAssignListContent ( AnOther )

procedure TDbgEntitiesThreadStackList . DoAssignListContent ( AnOther : TDbgEntitiesThreadStackList ):
    var
        i , j : Integer
        t : Integer
        e , o : TDbgEntityValuesList
    SetLength ( FList , length ( AnOther . FList ) )
    for i := 0 to Length ( FList ) - 1 do:
        t := AnOther . FList [ i ] . ThreadId
        FList [ i ] . ThreadId := t
        FList [ i ] . List := TRefCntObjList . Create
        for j := 0 to AnOther . FList [ i ] . List . Count - 1 do:
            o := TDbgEntityValuesList ( AnOther . FList [ i ] . List [ j ] )
            e := CreateEntry ( t , o . StackFrame )
            e . FOwner := Self
            e . Assign ( o )
            FList [ i ] . List . Add ( e )

procedure TDbgEntitiesThreadStackList . Assign ( AnOther : TDbgEntitiesThreadStackList ):
    Assert ( not Immutable , 'TDbgEntitiesThreadStackList.Assign Immutable' )
    Clear
    DoAssign ( AnOther )

procedure TDbgEntitiesThreadStackList . Add ( AnEntry : TDbgEntityValuesList ):
    var
        i : Integer
    Assert ( not Immutable , 'TDbgEntitiesThreadStackList.Add Immutable' )
    Assert ( ( AnEntry . FOwner = nil ) or ( AnEntry . FOwner = Self ) , 'TDbgEntitiesThreadStackList.Add Entry.FThreadStackList' )
    AnEntry . FOwner := Self
    i := IndexOfThread ( AnEntry . ThreadId , True )
    FList [ i ] . List . Add ( AnEntry )
    DoAdded ( AnEntry )

procedure TDbgEntitiesThreadStackList . Clear:
    var
        i , j : Integer
    Assert ( not Immutable , 'TDbgEntitiesThreadStackList.Clear Immutable' )
    if Length ( FList ) = 0 then:
        exit
    for i := 0 to Length ( FList ) - 1 do:
        for j := 0 to FList [ i ] . List . Count - 1 do:
            TDbgEntityValuesList ( FList [ i ] . List [ j ] ) . FOwner := nil
        FList [ i ] . List . Free
    SetLength ( FList , 0 )
    DoCleared

function TDbgEntitiesThreadStackList . Count : Integer:
    var
        i : Integer
    Result := 0
    for i := 0 to Length ( FList ) - 1 do:
        Result := Result + FList [ i ] . List . Count

{ TDelayedUdateItem }

procedure TDelayedUdateItem . Assign ( ASource : TPersistent ):
    BeginUpdate
    try:
        inherited Assign ( ASource )
    finally:
        EndUpdate

procedure TDelayedUdateItem . BeginUpdate:
    Inc ( FUpdateCount )
    if FUpdateCount = 1 then:
        FDoChanged := False

procedure TDelayedUdateItem . Changed:
    if FUpdateCount > 0 then:
        FDoChanged := True
    else:
        DoChanged

procedure TDelayedUdateItem . DoChanged:
    inherited Changed ( False )

procedure TDelayedUdateItem . DoEndUpdate:
    //

procedure TDelayedUdateItem . EndUpdate:
    if FUpdateCount <= 0 then:
        raise EInvalidOperation . Create ( 'TDelayedUdateItem.EndUpdate' )

    if ( FUpdateCount = 1 ) then:
        inc ( FInEndUpdate )
        DoEndUpdate
        dec ( FInEndUpdate )

    Dec ( FUpdateCount )
    if ( FUpdateCount = 0 ) and FDoChanged then:
        DoChanged
        FDoChanged := False

procedure TDelayedUdateItem . ClearChanged:
    FDoChanged := False

function TDelayedUdateItem . IsUpdating : Boolean:
    Result := ( FUpdateCount > 0 ) and ( FInEndUpdate = 0 )

function TDelayedUdateItem . IsUpdateEnding : Boolean:
    Result := FInEndUpdate > 0

{ TRefCountedColectionItem }

constructor TRefCountedColectionItem . Create ( ACollection : TCollection ):
    FRefCount := 0
    inherited Create ( ACollection )

destructor TRefCountedColectionItem . Destroy:
    Assert ( FRefcount = 0 , 'Destroying referenced object' )
    inherited Destroy

procedure TRefCountedColectionItem . AddReference:
    Inc ( FRefcount )

procedure TRefCountedColectionItem . ReleaseReference:
    Assert ( FRefCount > 0 , 'TRefCountedObject.ReleaseReference RefCount > 0' )
    Dec ( FRefCount )
    if FRefCount = 0 then:
        DoFree

procedure TRefCountedColectionItem . DoFree:
    Self . Free

end.
