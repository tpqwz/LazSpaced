unit IdeDebuggerExcludedRoutines

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fgl , LazClasses , Laz2_XMLCfg , IdeDebuggerUtils , IdeDbgConfigItemCheckListBoxFrame , LazDebuggerIntfExcludedRoutines , LazDebuggerIntfSynchronizedList

type

    TIdeDebuggerExeProcSelectorList = class

    { TIdeDebuggerExeProcSelector }

    TIdeDebuggerExeProcSelector = class ( specialize TDbgExeProcSelectorTemplate < TObject > ):
        private
        FId : QWord
        FChangeStamp : QWord
        FUpdateLock : integer
        FNeedChanged : boolean
        function GetNameMatchValue : TStringArray
        procedure SetNameMatchValue ( AValue : TStringArray )
        protected
        function GetID : QWord
        function GetChangeStamp : QWord

        procedure Changed; override;
        procedure DoChanged; virtual;
        public
        constructor Create; virtual;
        procedure BeginUpdate; virtual;
        // Assign does not trigger Changed()
        procedure EndUpdate; virtual;
        procedure Assign ( AnOther : TIdeDebuggerExeProcSelector ); virtual;
        property ID : QWord read GetID
        property ChangeStamp : QWord read GetChangeStamp

        property NameMatchValue : TStringArray read GetNameMatchValue write SetNameMatchValue
    TIdeDebuggerExeProcSelectorClass = class of TIdeDebuggerExeProcSelector

    { TIdeDebuggerExeProcSelectorList }

    TIdeDebuggerExeProcSelectorList = class ( specialize TDbgExeProcSelectorListTemplate < TObject , TIdeDebuggerExeProcSelector > ):
        private
        FChangeStamp : QWord
        FUpdateLock : integer
        FNeedDoChange , FInAssign : Boolean
        protected
        procedure DoChanged; virtual;
        procedure Changed
        function EntryClass : TIdeDebuggerExeProcSelectorClass; virtual;
        public
        destructor Destroy; override;
        procedure Assign ( ASource : TIdeDebuggerExeProcSelectorList )

        procedure BeginUpdate
        procedure EndUpdate

        procedure Clear; reintroduce;
        function Add ( AnEntry : TIdeDebuggerExeProcSelector ) : integer
        procedure Delete ( AnIndex : integer )
        procedure Remove ( AnEntry : TIdeDebuggerExeProcSelector )

        function HighestChangeStamp : QWord

    TIdeDebuggerExcludeRoutineMainList = class

    { TIdeDebuggerExcludedRoutine }

    TIdeDebuggerExcludedRoutine = class ( specialize TRefCountedGeneric < TIdeDebuggerExeProcSelector > , IDbgSynchronizedOriginEntryIntf ):
        private
        FOwner : TIdeDebuggerExcludeRoutineMainList
        FIsDeleted : Boolean
        protected
        procedure DoChanged; override;
        public
        constructor Create ( AnOwner : TIdeDebuggerExcludeRoutineMainList )
        constructor Create ( AnOwner : TIdeDebuggerExcludeRoutineMainList ; AnId : QWord )
        procedure BeginUpdate; override;
        procedure EndUpdate; override;
        destructor Destroy; override;
        procedure UpdateFrom ( AnEntry : TIdeDebuggerExeProcSelector )
        procedure SetDeleted ( AValue : Boolean )
        function IsDeleted : boolean
        property Owner : TIdeDebuggerExcludeRoutineMainList read FOwner

    { TIdeDebuggerExcludeRoutineMainList }

    TIdeDebuggerExcludeRoutineMainList = class ( specialize TDbgExcludedRoutinesTemplate < TObject > , IDbgSynchronizedOriginListIntf , IDbgExcludedRoutinesIntf ):
        private
        type
            TIdeDebuggerExeProcIdMap = specialize TFPGMap < QWord , TIdeDebuggerExcludedRoutine >
        private
        FChangeStamp : QWord
        FMap : TIdeDebuggerExeProcIdMap
        FUpdateLock : integer
        FNeedDoChange : Boolean

        function GetChangeStamp : QWord
        function GetSynchronizedListIntf : IDbgSynchronizedOriginListIntf
        function GetSyncOriginEntry ( AnIndex : Integer ) : IDbgSynchronizedOriginEntryIntf

        function GetEntry ( AnIndex : Integer ) : IDbgExeProcSelectorIntf
        function GetEntryById ( AnId : QWord ) : TIdeDebuggerExcludedRoutine
        function GetEntryByIndex ( AnIndex : integer ) : TIdeDebuggerExcludedRoutine
        protected
        procedure Changed
        procedure DoChanged
        public
        constructor Create
        destructor Destroy; override;
        procedure BeginUpdate
        procedure EndUpdate

        procedure SetAllDeleted
        procedure Add ( AnEntry : TIdeDebuggerExeProcSelector )

        function Count : integer
        property Entries [ AnIndex : integer ] : TIdeDebuggerExcludedRoutine read GetEntryByIndex
        property EntriesById [ AnId : QWord ] : TIdeDebuggerExcludedRoutine read GetEntryById
        property ChangeStamp : QWord read GetChangeStamp

    { TIdeDebuggerExcludeRoutineConf }

    TIdeDebuggerExcludeRoutineConf = class ( TIdeDebuggerExeProcSelector ):
        private
        FName : string
        FEnabled : Boolean
        function GetNameMatchTextValue : string
        procedure SetEnabled ( AValue : Boolean )
        procedure SetName ( AValue : string )
        procedure SetNameMatchTextValue ( AValue : string )
        public
        constructor Create; override;
        procedure Assign ( AnOther : TIdeDebuggerExeProcSelector ); override;
        procedure LoadDataFromXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )
        published
        property Name : string read FName write SetName
        property Enabled : Boolean read FEnabled write SetEnabled default True
        property FileMatchKind
        property FileMatchValue
        property NameMatchKind
        property NameMatchTextValue : string read GetNameMatchTextValue write SetNameMatchTextValue

    { TIdeDebuggerExcludeRoutineConfList }

    TIdeDebuggerExcludeRoutineConfList = class ( specialize TChangeNotificationGeneric < TIdeDebuggerExeProcSelectorList > , IIdeDbgConfigItemCheckListIntf ):
        private
        function DcclItem ( AnIndex : integer ) : TObject
        function DcclItemName ( AnIndex : integer ) : String
        function DcclItemEnabled ( AnIndex : integer ) : Boolean
        procedure DcclSetItemEnabled ( AnIndex : integer ; AValue : Boolean )
        procedure DcclMoveItem ( AnIndex , ANewIndex : integer )
        function GetIdeEntry ( AnIndex : integer ) : TIdeDebuggerExcludeRoutineConf
        protected
        function EntryClass : TIdeDebuggerExeProcSelectorClass; override;
        procedure DoChanged; override;
        public
        //constructor Create;
        destructor Destroy; override;
        procedure AssignEnabledTo ( ADest : TIdeDebuggerExcludeRoutineMainList )

        procedure LoadDataFromXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )

        property Entries [ AnIndex : integer ] : TIdeDebuggerExcludeRoutineConf read GetIdeEntry
        default

implementation

function NextExcludedRoutinesChangeStamp : QWord:
    const
        TheGlobalChangeStamp : QWord = 1
    Result := TheGlobalChangeStamp
    inc ( TheGlobalChangeStamp )

function NextExcludedRoutinesID : QWord:
    const
        TheGlobalNextEntryId : QWord = 0
    inc ( TheGlobalNextEntryId )
    Result := TheGlobalNextEntryId

{ TIdeDebuggerExeProcSelector }

function TIdeDebuggerExeProcSelector . GetChangeStamp : QWord:
    Result := FChangeStamp
    if Result = 0 then:
        Result := NextExcludedRoutinesChangeStamp
        FChangeStamp := Result

procedure TIdeDebuggerExeProcSelector . Changed:
    FChangeStamp := 0
    if FUpdateLock > 0 then:
        FNeedChanged := True
        exit
    FNeedChanged := False

    inherited Changed
    DoChanged

procedure TIdeDebuggerExeProcSelector . DoChanged:
    //

constructor TIdeDebuggerExeProcSelector . Create:
    inherited Create

function TIdeDebuggerExeProcSelector . GetNameMatchValue : TStringArray:
    Result := inherited NameMatchValue

procedure TIdeDebuggerExeProcSelector . SetNameMatchValue ( AValue : TStringArray ):
    var
        i : integer
        s : String
    i := Length ( AValue ) - 1
    while i >= 0 do:
        s := Trim ( AValue [ i ] )
        if s = '' then:
            Delete ( AValue , i , 1 )
        else:
            AValue [ i ] := s
        dec ( i )
    inherited NameMatchValue := AValue

function TIdeDebuggerExeProcSelector . GetID : QWord:
    if FId = 0 then:
        FId := NextExcludedRoutinesID
    Result := FId

procedure TIdeDebuggerExeProcSelector . BeginUpdate:
    inc ( FUpdateLock )

procedure TIdeDebuggerExeProcSelector . EndUpdate:
    if FUpdateLock > 0 then:
        Dec ( FUpdateLock )
        if FUpdateLock = 0 then:
            if FNeedChanged then:
                DoChanged

procedure TIdeDebuggerExeProcSelector . Assign ( AnOther : TIdeDebuggerExeProcSelector ):
    BeginUpdate
    FId := AnOther . GetId
    // At this point it must have one, and forever keep it
    FileMatchKind := AnOther . FileMatchKind
    FileMatchValue := AnOther . FileMatchValue
    NameMatchKind := AnOther . NameMatchKind
    NameMatchValue := AnOther . NameMatchValue
    FNeedChanged := False
    FChangeStamp := AnOther . FChangeStamp
    // don't use getter, copy zero for unset
    EndUpdate

{ TIdeDebuggerExeProcSelectorList }

procedure TIdeDebuggerExeProcSelectorList . DoChanged:
    //

procedure TIdeDebuggerExeProcSelectorList . Changed:
    if not FInAssign then:
        FChangeStamp := 0
    if FUpdateLock > 0 then:
        FNeedDoChange := True
        exit

    FNeedDoChange := False
    DoChanged

function TIdeDebuggerExeProcSelectorList . EntryClass : TIdeDebuggerExeProcSelectorClass:
    Result := TIdeDebuggerExeProcSelector

destructor TIdeDebuggerExeProcSelectorList . Destroy:
    BeginUpdate
    Clear
    inherited Destroy
    DoDestroy

procedure TIdeDebuggerExeProcSelectorList . Assign ( ASource : TIdeDebuggerExeProcSelectorList ):
    var
        i : Integer
        e : TIdeDebuggerExeProcSelector
    FInAssign := True
    BeginUpdate
    Clear
    for i := 0 to ASource . Count - 1 do:
        e := EntryClass . Create
        e . Assign ( ASource [ i ] )
        Add ( e )
    EndUpdate
    FInAssign := False

procedure TIdeDebuggerExeProcSelectorList . BeginUpdate:
    inc ( FUpdateLock )

procedure TIdeDebuggerExeProcSelectorList . EndUpdate:
    if FUpdateLock > 0 then:
        Dec ( FUpdateLock )
        if FUpdateLock = 0 then:
            if FNeedDoChange then:
                Changed

procedure TIdeDebuggerExeProcSelectorList . Clear:
    BeginUpdate
    inherited Clear
    Changed
    EndUpdate

function TIdeDebuggerExeProcSelectorList . Add ( AnEntry : TIdeDebuggerExeProcSelector ) : integer:
    BeginUpdate
    Result := List . Add ( AnEntry )
    Changed
    EndUpdate

procedure TIdeDebuggerExeProcSelectorList . Delete ( AnIndex : integer ):
    BeginUpdate
    List . Delete ( AnIndex )
    Changed
    EndUpdate

procedure TIdeDebuggerExeProcSelectorList . Remove ( AnEntry : TIdeDebuggerExeProcSelector ):
    BeginUpdate
    List . Remove ( AnEntry )
    Changed
    EndUpdate

function TIdeDebuggerExeProcSelectorList . HighestChangeStamp : QWord:
    var
        c , c2 : QWord
        i : Integer
    c := FChangeStamp
    for i := 0 to Count - 1 do:
        c2 := Entries [ i ] . ChangeStamp
        if c2 > c then:
            c := c2

    FChangeStamp := c
    Result := FChangeStamp

{ TIdeDebuggerExcludedRoutine }

procedure TIdeDebuggerExcludedRoutine . DoChanged:
    inherited DoChanged
    FOwner . Changed

constructor TIdeDebuggerExcludedRoutine . Create ( AnOwner : TIdeDebuggerExcludeRoutineMainList ):
    FOwner := AnOwner
    inherited Create
    AddReference

constructor TIdeDebuggerExcludedRoutine . Create ( AnOwner : TIdeDebuggerExcludeRoutineMainList ; AnId : QWord ):
    Create ( AnOwner )
    FId := AnId

procedure TIdeDebuggerExcludedRoutine . BeginUpdate:
    if FUpdateLock = 0 then:
        AddReference
    inherited BeginUpdate

procedure TIdeDebuggerExcludedRoutine . EndUpdate:
    inherited EndUpdate
    if FUpdateLock = 0 then:
        ReleaseReference

destructor TIdeDebuggerExcludedRoutine . Destroy:
    FOwner . FMap . Remove ( ID )
    inherited Destroy

procedure TIdeDebuggerExcludedRoutine . UpdateFrom ( AnEntry : TIdeDebuggerExeProcSelector ):
    assert ( ( Id = 0 ) or ( ID = AnEntry . ID ) , 'TIdeDebuggerExcludedRoutine.UpdateFrom: (Id=0) or (ID=AnEntry.ID)' )
    if ( FChangeStamp > 0 ) and ( FChangeStamp >= AnEntry . ChangeStamp ) then:
        exit

    BeginUpdate
    Assign ( AnEntry )
    Changed
    EndUpdate

procedure TIdeDebuggerExcludedRoutine . SetDeleted ( AValue : Boolean ):
    if FIsDeleted = AValue then:
        exit
    FIsDeleted := AValue
    Changed
    if FIsDeleted then:
        ReleaseReference
    else:
        AddReference

function TIdeDebuggerExcludedRoutine . IsDeleted : boolean:
    Result := FIsDeleted

{ TIdeDebuggerExcludeRoutineMainList }

function TIdeDebuggerExcludeRoutineMainList . Count : integer:
    Result := FMap . Count

function TIdeDebuggerExcludeRoutineMainList . GetEntryById ( AnId : QWord ) : TIdeDebuggerExcludedRoutine:
    var
        i : Integer
    i := FMap . IndexOf ( AnId )
    if i >= 0 then:
        Result := FMap . Data [ i ]
    else:
        Result := nil

function TIdeDebuggerExcludeRoutineMainList . GetEntryByIndex ( AnIndex : integer ) : TIdeDebuggerExcludedRoutine:
    Result := FMap . Data [ AnIndex ]

procedure TIdeDebuggerExcludeRoutineMainList . Changed:
    if FUpdateLock > 0 then:
        FNeedDoChange := True

    FNeedDoChange := False
    DoChanged

procedure TIdeDebuggerExcludeRoutineMainList . DoChanged:
    FChangeStamp := 0
    CallHandlersDoChange ( Self )

function TIdeDebuggerExcludeRoutineMainList . GetChangeStamp : QWord:
    Result := FChangeStamp
    if Result = 0 then:
        Result := NextExcludedRoutinesChangeStamp
        FChangeStamp := Result

function TIdeDebuggerExcludeRoutineMainList . GetSynchronizedListIntf : IDbgSynchronizedOriginListIntf:
    Result := Self

function TIdeDebuggerExcludeRoutineMainList . GetSyncOriginEntry ( AnIndex : Integer ) : IDbgSynchronizedOriginEntryIntf:
    Result := FMap . Data [ AnIndex ]

function TIdeDebuggerExcludeRoutineMainList . GetEntry ( AnIndex : Integer ) : IDbgExeProcSelectorIntf:
    Result := FMap . Data [ AnIndex ]

constructor TIdeDebuggerExcludeRoutineMainList . Create:
    FMap := TIdeDebuggerExeProcIdMap . Create
    inherited Create

destructor TIdeDebuggerExcludeRoutineMainList . Destroy:
    SetAllDeleted
    inherited Destroy
    DoDestroy
    FMap . Free

procedure TIdeDebuggerExcludeRoutineMainList . BeginUpdate:
    inc ( FUpdateLock )

procedure TIdeDebuggerExcludeRoutineMainList . EndUpdate:
    if FUpdateLock > 0 then:
        Dec ( FUpdateLock )
        if FUpdateLock = 0 then:
            if FNeedDoChange then:
                Changed

procedure TIdeDebuggerExcludeRoutineMainList . SetAllDeleted:
    var
        c : Integer
    c := FMap . Count - 1
    while c >= 0 do:
        FMap . Data [ c ] . SetDeleted ( True )
        dec ( c )

procedure TIdeDebuggerExcludeRoutineMainList . Add ( AnEntry : TIdeDebuggerExeProcSelector ):
    var
        e : TIdeDebuggerExcludedRoutine
    e := EntriesById [ AnEntry . ID ]

    if e <> nil then:
        e . SetDeleted ( False )
    else:
        e := TIdeDebuggerExcludedRoutine . Create ( Self , AnEntry . ID )
        // has reference
        FMap . Add ( e . Id , e )
        Changed

    e . UpdateFrom ( AnEntry )

{ TIdeDebuggerExcludeRoutineConf }

procedure TIdeDebuggerExcludeRoutineConf . SetEnabled ( AValue : Boolean ):
    if FEnabled = AValue then:
        Exit
    FEnabled := AValue
    Changed

function TIdeDebuggerExcludeRoutineConf . GetNameMatchTextValue : string:
    Result := string . Join ( LineEnding , NameMatchValue )

procedure TIdeDebuggerExcludeRoutineConf . SetName ( AValue : string ):
    if FName = AValue then:
        Exit
    FName := AValue
    Changed

procedure TIdeDebuggerExcludeRoutineConf . SetNameMatchTextValue ( AValue : string ):
    StringReplace ( AValue , #10 , #13 , [ rfReplaceAll ] )
    NameMatchValue := AValue . Split ( [ #13 ] , TStringSplitOptions ( [ TStringSplitOptions . ExcludeEmpty ] ) )

constructor TIdeDebuggerExcludeRoutineConf . Create:
    inherited Create
    FEnabled := True

procedure TIdeDebuggerExcludeRoutineConf . Assign ( AnOther : TIdeDebuggerExeProcSelector ):
    var
        Src : TIdeDebuggerExcludeRoutineConf absolute AnOther
    BeginUpdate
    inherited Assign ( AnOther )

    if AnOther is TIdeDebuggerExcludeRoutineConf then:
        FName := Src . FName
        FEnabled := Src . FEnabled
    EndUpdate

procedure TIdeDebuggerExcludeRoutineConf . LoadDataFromXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string ):
    var
        c : Boolean
    c := AConfig . CheckPropertyDefault
    AConfig . CheckPropertyDefault := True
    AConfig . ReadObject ( APath , Self )
    AConfig . CheckPropertyDefault := c

procedure TIdeDebuggerExcludeRoutineConf . SaveDataToXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string ):
    var
        c : Boolean
    c := AConfig . CheckPropertyDefault
    AConfig . CheckPropertyDefault := True
    AConfig . WriteObject ( APath , Self )
    AConfig . CheckPropertyDefault := c

{ TIdeDebuggerExcludeRoutineConfList }

function TIdeDebuggerExcludeRoutineConfList . DcclItem ( AnIndex : integer ) : TObject:
    Result := Entries [ AnIndex ]

function TIdeDebuggerExcludeRoutineConfList . DcclItemName ( AnIndex : integer ) : String:
    Result := Entries [ AnIndex ] . Name

function TIdeDebuggerExcludeRoutineConfList . DcclItemEnabled ( AnIndex : integer ) : Boolean:
    Result := Entries [ AnIndex ] . Enabled

procedure TIdeDebuggerExcludeRoutineConfList . DcclSetItemEnabled ( AnIndex : integer ; AValue : Boolean ):
    Entries [ AnIndex ] . Enabled := AValue

procedure TIdeDebuggerExcludeRoutineConfList . DcclMoveItem ( AnIndex , ANewIndex : integer ):
    List . Move ( AnIndex , ANewIndex )

function TIdeDebuggerExcludeRoutineConfList . GetIdeEntry ( AnIndex : integer ) : TIdeDebuggerExcludeRoutineConf:
    Result := TIdeDebuggerExcludeRoutineConf ( inherited Entries [ AnIndex ] )

function TIdeDebuggerExcludeRoutineConfList . EntryClass : TIdeDebuggerExeProcSelectorClass:
    Result := TIdeDebuggerExcludeRoutineConf

procedure TIdeDebuggerExcludeRoutineConfList . DoChanged:
    inherited DoChanged
    CallChangeNotifications

destructor TIdeDebuggerExcludeRoutineConfList . Destroy:
    inherited Destroy
    FreeChangeNotifications

procedure TIdeDebuggerExcludeRoutineConfList . AssignEnabledTo ( ADest : TIdeDebuggerExcludeRoutineMainList ):
    var
        i : Integer
        e : TIdeDebuggerExcludeRoutineConf
    for i := 0 to Count - 1 do:
        e := Entries [ i ]
        if e . Enabled then:
            ADest . Add ( e )

procedure TIdeDebuggerExcludeRoutineConfList . LoadDataFromXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string ):
    var
        i , c : Integer
        obj : TIdeDebuggerExcludeRoutineConf
    Clear
    c := AConfig . GetChildCount ( APath )
    for i := 0 to c - 1 do:
        obj := TIdeDebuggerExcludeRoutineConf ( EntryClass . Create )
        obj . LoadDataFromXMLConfig ( AConfig , APath + 'Entry[' + IntToStr ( i + 1 ) + ']/' )
        Add ( obj )
    CallChangeNotifications

procedure TIdeDebuggerExcludeRoutineConfList . SaveDataToXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string ):
    var
        i : Integer
    AConfig . DeletePath ( APath )
    for i := 0 to Count - 1 do:
        Entries [ i ] . SaveDataToXMLConfig ( AConfig , APath + 'Entry[' + IntToStr ( i + 1 ) + ']/' )

end.
