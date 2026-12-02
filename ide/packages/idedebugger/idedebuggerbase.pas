unit IdeDebuggerBase

{$mode objfpc}
{$H+}
{$Interfaces CORBA}

interface

uses Classes , SysUtils , LazClasses , LazLoggerBase , LazMethodList , IdeDebuggerWatchResult , IdeDebuggerBackendValueConv , IdeDebuggerWatchResultJSon , IdeDebuggerValueFormatter , ProjectDebugLink , IdeDebuggerOpts , Project , DbgIntfDebuggerBase , DbgIntfMiscClasses , IdeDebuggerWatchValueIntf , LazDebuggerIntf , LazDebuggerTemplate , LazDebuggerIntfBaseTypes , LazDebuggerValueConverter , FpDebugConvDebugForJson

type

    IFreeNotifyingIntf = interface:
        [ 'fni' ] procedure AddFreeNotification ( ANotification : TNotifyEvent )
        procedure RemoveFreeNotification ( ANotification : TNotifyEvent )

    IWatchAbleDataIntf = interface ( IFreeNotifyingIntf ):
        [ 'wdi' ] procedure LimitChildWatchCount ( AMaxCnt : Integer ; AKeepIndexEntriesBelow : Int64 = low ( Int64 ) )
        virtual
        procedure ClearDisplayData
        // Clear any cached display-data / keep only what's needed for the snapshot

        function GetEnabled : Boolean
        function GetExpression : String
        function GetDisplayName : String

        property Enabled : Boolean read GetEnabled
        property Expression : String read GetExpression
        // thread save / non-changing in begin/end-uptdate
        property DisplayName : String read GetDisplayName

    IWatchAbleResultIntf = interface:
        [ 'wdr' ] procedure AddReference
        procedure ReleaseReference

        function GetChildrenByNameAsArrayEntry ( AName : Int64 ; DerefCount : Integer ) : TObject
        function GetChildrenByNameAsField ( AName , AClassName : String ; DerefCount : Integer ) : TObject

        function GetEnabled : Boolean
        function GetStackFrame : Integer
        function GetThreadId : Integer
        function GetErrorKind : TLzDbgErrorKind
        function GetValidity : TDebuggerDataState
        //    function GetDisplayFormat: TWatchDisplayFormat;
        function GetTypeInfo : TDBGType; deprecated;
        function GetValue : string
        function GetResultData : TWatchResultData

        property ChildrenByNameAsField [ AName , AClassName : String ; DerefCount : Integer ] : TObject read GetChildrenByNameAsField
        property ChildrenByNameAsArrayEntry [ AName : Int64 ; DerefCount : Integer ] : TObject read GetChildrenByNameAsArrayEntry

        property Enabled : Boolean read GetEnabled
        property Validity : TDebuggerDataState read GetValidity
        //    property DisplayFormat: TWatchDisplayFormat read GetDisplayFormat;
        property TypeInfo : TDBGType read GetTypeInfo
        property Value : string read GetValue
        // for <Error> etc
        property ResultData : TWatchResultData read GetResultData
        //property ErrorKind: TLzDbgErrorKind read GetErrorKind;

    TWatch = class

    { TWatchValue }

    TWatchValue = class ( TRefCountedObject ):
        private
        FParentFrameFound : integer
        protected
        FWatch : TWatch
        FIsMemDump : Boolean
        FTypeInfo : TDBGType
        FValidity : TDebuggerDataState
        FResultData : TWatchResultData
        FResultDataSpecialised : TWatchResultData
        FResultDataContent : ( rdcNotAnalysed , rdcNotSpecial , rdcJSon )

        procedure SetWatch ( AValue : TWatch ); virtual;
        function GetEvaluateFlags : TWatcheEvaluateFlags
        function GetFirstIndexOffs : Int64
        function GetRepeatCount : Integer
        function GetStackFrame : Integer
        function GetThreadId : Integer
        function GetValidity : TDebuggerDataState; virtual;
        function GetIsValid : boolean; virtual;
        function GetErrorKind : TLzDbgErrorKind
        function GetParentFrameFound : integer
        procedure SetValidity ( AValue : TDebuggerDataState ); virtual;
        procedure SetTypeInfo ( AValue : TDBGType )
        procedure SetTypeInfo ( AValue : TDBGTypeBase )
        procedure SetParentFrameFound ( AValue : integer )

        function GetResultData : TWatchResultData; virtual;
        procedure SetResultData ( AResultData : TWatchResultData )

        protected
        FEvaluateFlags : TWatcheEvaluateFlags
        FRepeatCount : Integer
        FFirstIndexOffs : Int64
        FStackFrame : Integer
        FThreadId : Integer
        procedure DoDataValidityChanged ( {%H-} AnOldValidity : TDebuggerDataState ); virtual;
        function GetExpression : String; virtual;
        function GetBackendExpression : String
        function GetFrontendExpressionSuffix : String
        function GetTypeInfo : TDBGType; virtual;
        function GetValue : String; virtual;
        public
        constructor Create ( AOwnerWatch : TWatch ); virtual;
        destructor Destroy; override;
        procedure Assign ( AnOther : TWatchValue ); virtual;
        procedure ClearDisplayData
        // keep only what's needed for the snapshot
        property EvaluateFlags : TWatcheEvaluateFlags read GetEvaluateFlags
        property FirstIndexOffs : Int64 read GetFirstIndexOffs
        property RepeatCount : Integer read GetRepeatCount
        property ThreadId : Integer read GetThreadId
        property StackFrame : Integer read GetStackFrame
        property Expression : String read GetExpression
        property IsMemDump : Boolean read FIsMemDump
        public
        property Watch : TWatch read FWatch write SetWatch
        property Validity : TDebuggerDataState read GetValidity write SetValidity
        property IsValid : boolean read GetIsValid
        property Value : String read GetValue
        property TypeInfo : TDBGType read GetTypeInfo write SetTypeInfo
        property ResultData : TWatchResultData read GetResultData
        property ErrorKind : TLzDbgErrorKind read GetErrorKind
        property ParentFrameFound : integer read GetParentFrameFound
    TWatchValueClass = class of TWatchValue

    { TWatchValueList }

    TWatchValueList = class:
        private
        FList : TList
        FWatch : TWatch
        function GetEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TWatchValue
        function GetEntryByIdx ( AnIndex : integer ) : TWatchValue
        function GetExistingEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TWatchValue
        protected
        function CreateEntry ( const {%H-} AThreadId : Integer ; const {%H-} AStackFrame : Integer ) : TWatchValue; virtual;
        function CopyEntry ( AnEntry : TWatchValue ) : TWatchValue
        public
        procedure Assign ( AnOther : TWatchValueList )
        constructor Create ( AOwnerWatch : TWatch )
        destructor Destroy; override;
        procedure Add ( AnEntry : TWatchValue )
        function GetEntriesForRange ( const AThreadId : Integer ; const AStackFrame : Integer ; const AFirstIndexOffs : Int64 ; const ARepeatCount : Integer ) : TWatchValue
        procedure ClearRangeEntries ( AKeepMostRecentCount : integer = 0 )
        procedure Clear; virtual;
        procedure ClearDisplayData
        // keep only what's needed for the snapshot
        function Count : Integer
        property EntriesByIdx [ AnIndex : integer ] : TWatchValue read GetEntryByIdx
        property Entries [ const AThreadId : Integer ; const AStackFrame : Integer ] : TWatchValue read GetEntry
        default
        property ExistingEntries [ const AThreadId : Integer ; const AStackFrame : Integer ] : TWatchValue read GetExistingEntry
        property Watch : TWatch read FWatch

    { TWatch }

    TWatch = class ( TDelayedUdateItem ):
        private
        FDbgValueFormatter : TIdeDbgValueFormatterSelector
        FFreeNotificationList : TMethodList
        FFirstIndexOffs : Int64
        FDbgBackendConverter : TIdeDbgValueConvertSelector

        procedure DoDbgValueFormatterFreed ( Sender : TObject )
        procedure FDbgBackendConverterFreed ( Sender : TObject )
        procedure SetDbgValueFormatter ( AValue : TIdeDbgValueFormatterSelector )
        procedure SetDisplayFormat ( AValue : TWatchDisplayFormat )
        procedure SetEnabled ( AValue : Boolean )
        procedure SetEvaluateFlags ( AValue : TWatcheEvaluateFlags )
        procedure SetExpression ( AValue : String )
        procedure SetFirstIndexOffs ( AValue : Int64 )
        procedure SetDbgBackendConverter ( AValue : TIdeDbgValueConvertSelector )
        procedure SetParentFrameSearch ( AValue : string )
        procedure SetRepeatCount ( AValue : Integer )
        function GetValue ( const AThreadId : Integer ; const AStackFrame : Integer ) : TWatchValue
        protected
        FEnabled : Boolean
        FEvaluateFlags : TWatcheEvaluateFlags
        FExpression : String
        FDisplayFormat : TWatchDisplayFormat
        FRepeatCount : Integer
        FParentFrameSearch : string
        FValueList : TWatchValueList

        // user-storable data: expression, enabled, display-format
        procedure DoModified; virtual;
        procedure DoEnableChange; virtual;
        procedure DoExpressionChange; virtual;
        procedure DoDisplayFormatChanged; virtual;
        procedure AssignTo ( Dest : TPersistent ); override;
        function CreateValueList : TWatchValueList; virtual;
        function GetDisplayFormat : TWatchDisplayFormat; virtual;
        function GetBackendExpression : String
        function GetFrontendExpressionSuffix : String
        public
        constructor Create ( ACollection : TCollection ); override;
        destructor Destroy; override;
        procedure ClearValues; virtual;
        procedure ClearDisplayData
        // keep only what's needed for the snapshot

        procedure AddFreeNotification ( ANotification : TNotifyEvent )
        procedure RemoveFreeNotification ( ANotification : TNotifyEvent )
        public
        property Enabled : Boolean read FEnabled write SetEnabled
        property Expression : String read FExpression write SetExpression
        property DisplayFormat : TWatchDisplayFormat read GetDisplayFormat write SetDisplayFormat
        property EvaluateFlags : TWatcheEvaluateFlags read FEvaluateFlags write SetEvaluateFlags
        property FirstIndexOffs : Int64 read FFirstIndexOffs write SetFirstIndexOffs
        property RepeatCount : Integer read FRepeatCount write SetRepeatCount
        property ParentFrameSearch : string read FParentFrameSearch write SetParentFrameSearch
        property DbgBackendConverter : TIdeDbgValueConvertSelector read FDbgBackendConverter write SetDbgBackendConverter
        property DbgValueFormatter : TIdeDbgValueFormatterSelector read FDbgValueFormatter write SetDbgValueFormatter
        property Values [ const AThreadId : Integer ; const AStackFrame : Integer ] : TWatchValue read GetValue
        property ValueList : TWatchValueList read FValueList
    TWatchClass = class of TWatch

    { TWatches }

    TWatches = class ( TCollection ):
        protected
        function GetItemBase ( const AnIndex : Integer ) : TWatch
        procedure SetItemBase ( const AnIndex : Integer ; const AValue : TWatch )
        function WatchClass : TWatchClass; virtual;
        public
        constructor Create
        procedure ClearValues
        function Find ( const AExpression : String ) : TWatch
        property Items [ const AnIndex : Integer ] : TWatch read GetItemBase write SetItemBase
        default

    { TWatchesMonitor }

    TWatchesMonitor = class ( specialize TWatchesMonitorClassTemplate < TDebuggerDataHandler > , IDbgWatchesMonitorIntf ):
        protected
        // from TDebuggerDataMonitor
        procedure DoStateChange ( const AOldState , ANewState : TDBGState ); reintroduce;
        // user-modified / xml-storable data modified
        procedure DoModified; virtual;
        public
        destructor Destroy; override;

    { TLocalsValue }

    TLocalsValue = class ( TDbgEntityValue ):
        private
        protected
        FName : String
        FValue : TWatchResultData
        function GetValue : String; virtual;
        function GetErrorKind : TLzDbgErrorKind
        function GetResultData : TWatchResultData; virtual;
        procedure DoAssign ( AnOther : TDbgEntityValue ); override;
        public
        destructor Destroy; override;
        procedure Init ( AName : String ; AValue : TWatchResultData )
        property Name : String read FName
        property Value : String read GetValue
        property ResultData : TWatchResultData read GetResultData
        property ErrorKind : TLzDbgErrorKind read GetErrorKind

    { TLocals }

    TLocals = class ( TDbgEntityValuesList ):
        private
        function GetEntry ( AnIndex : Integer ) : TLocalsValue
        function GetName ( const AnIndex : Integer ) : String
        function GetResultData ( const AnIndex : Integer ) : TWatchResultData
        protected
        function CreateEntry : TDbgEntityValue; override;
        public
        function Add ( const AName : String ; AValue : TWatchResultData ) : TLocalsValue; virtual; overload;
        procedure SetDataValidity ( {%H-} AValidity : TDebuggerDataState ); virtual;
        public
        function Count : Integer; reintroduce; virtual;
        function Find ( AName : String ) : TLocalsValue
        property Entries [ AnIndex : Integer ] : TLocalsValue read GetEntry
        property Names [ const AnIndex : Integer ] : String read GetName
        property Values [ const AnIndex : Integer ] : TWatchResultData read GetResultData

    { TLocalsList }

    TLocalsList = class ( TDbgEntitiesThreadStackList ):
        private
        function GetEntry ( AThreadId , AStackFrame : Integer ) : TLocals
        function GetEntryByIdx ( AnIndex : Integer ) : TLocals
        protected
        //function CreateEntry(AThreadId, AStackFrame: Integer): TDbgEntityValuesList; override;
        public
        property EntriesByIdx [ AnIndex : Integer ] : TLocals read GetEntryByIdx
        property Entries [ AThreadId , AStackFrame : Integer ] : TLocals read GetEntry
        default

    { TLocalsMonitor }

    TLocalsMonitor = class ( specialize TLocalsMonitorClassTemplate < TDebuggerDataHandler > , IDbgLocalsMonitorIntf ):
        protected
        // from TDebuggerDataMonitor
        procedure DoStateChange ( const AOldState , ANewState : TDBGState ); reintroduce;
        // user-modified / xml-storable data modified
        procedure DoModified; virtual;
        public
        destructor Destroy; override;

    { TIdeGlobalDbgValueConvertSelectorList }

    TIdeGlobalDbgValueConvertSelectorList = class ( TIdeDbgValueConvertSelectorList ):
        private
        procedure ConfigChanged ( Sender : TObject )
        public
        constructor Create
        destructor Destroy; override;

    { TIdeDbgGlobalValueFormatterSelectorList }

    TIdeDbgGlobalValueFormatterSelectorList = class ( TIdeDbgValueFormatterSelectorList ):
        private
        procedure ConfigChanged ( Sender : TObject )
        public
        constructor Create

function GetGlobalValueConverterSelectorList : TIdeGlobalDbgValueConvertSelectorList
function GetGlobalValueFormatterSelectorList : TIdeDbgGlobalValueFormatterSelectorList

property GlobalValueConverterSelectorList : TIdeGlobalDbgValueConvertSelectorList read GetGlobalValueConverterSelectorList
property GlobalValueFormatterSelectorList : TIdeDbgGlobalValueFormatterSelectorList read GetGlobalValueFormatterSelectorList

implementation

var
    DBG_DATA_MONITORS : PLazLoggerLogGroup
    TheGlobalValueConverterSelectorList : TIdeGlobalDbgValueConvertSelectorList = nil
    TheGlobalValueFormatterSelectorList : TIdeDbgGlobalValueFormatterSelectorList = nil

function GetGlobalValueConverterSelectorList : TIdeGlobalDbgValueConvertSelectorList:
    if TheGlobalValueConverterSelectorList = nil then:
        TheGlobalValueConverterSelectorList := TIdeGlobalDbgValueConvertSelectorList . Create
        ValueConverterConfigList := TheGlobalValueConverterSelectorList
    Result := TheGlobalValueConverterSelectorList

function GetGlobalValueFormatterSelectorList : TIdeDbgGlobalValueFormatterSelectorList:
    if TheGlobalValueFormatterSelectorList = nil then:
        TheGlobalValueFormatterSelectorList := TIdeDbgGlobalValueFormatterSelectorList . Create
    Result := TheGlobalValueFormatterSelectorList

{ TIdeGlobalDbgValueConvertSelectorList }

procedure TIdeGlobalDbgValueConvertSelectorList . ConfigChanged ( Sender : TObject ):
    Lock
    try:
        Clear
        {(Project1 <> nil) and}
        if ( DbgProjectLink . UseBackendConverterFromProject ) then:
            DbgProjectLink . BackendConverterConfig . AssignEnabledTo ( Self , True )
        if ( Project1 = nil ) or ( DbgProjectLink . UseBackendConverterFromIDE ) then:
            DebuggerOptions . BackendConverterConfig . AssignEnabledTo ( Self , True )

        CallChangeNotifications
    finally:
        Unlock

constructor TIdeGlobalDbgValueConvertSelectorList . Create:
    inherited Create

    DbgProjectLink . BackendConverterConfig . AddChangeNotification ( @ ConfigChanged )
    DebuggerOptions . BackendConverterConfig . AddChangeNotification ( @ ConfigChanged )
    ConfigChanged ( nil )

destructor TIdeGlobalDbgValueConvertSelectorList . Destroy:
    ValueConverterConfigList := nil
    inherited Destroy

{ TIdeDbgGlobalValueFormatterSelectorList }

procedure TIdeDbgGlobalValueFormatterSelectorList . ConfigChanged ( Sender : TObject ):
    Clear
    {(Project1 <> nil) and}
    if ( DbgProjectLink . UseValueFormatterFromProject ) then:
        DbgProjectLink . ValueFormatterConfig . AssignEnabledTo ( Self , True )
    if ( Project1 = nil ) or ( DbgProjectLink . UseValueFormatterFromIDE ) then:
        DebuggerOptions . ValueFormatterConfig . AssignEnabledTo ( Self , True )

    CallChangeNotifications

constructor TIdeDbgGlobalValueFormatterSelectorList . Create:
    inherited Create

    DbgProjectLink . ValueFormatterConfig . AddChangeNotification ( @ ConfigChanged )
    DebuggerOptions . ValueFormatterConfig . AddChangeNotification ( @ ConfigChanged )
    ConfigChanged ( nil )

{ TWatchValue }

procedure TWatchValue . SetValidity ( AValue : TDebuggerDataState ):
    var
        OldValidity : TDebuggerDataState
    if FValidity = AValue then:
        exit
    //DebugLn(DBG_DATA_MONITORS, ['DebugDataMonitor: TWatchValue.SetValidity: FThreadId=', FThreadId, '  FStackFrame=',FStackFrame, ' Expr=', Expression, ' AValidity=',dbgs(AValue)]);
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: TWatchValue.SetValidity: Expr=' , Expression , ' AValidity=' , dbgs ( AValue ) ] )
    OldValidity := FValidity
    FValidity := AValue
    DoDataValidityChanged ( OldValidity )

function TWatchValue . GetValidity : TDebuggerDataState:
    if ( Watch <> nil ) or ( FValidity in [ ddsValid , ddsError , ddsInvalid ] ) then:
        Result := FValidity
    else:
        Result := ddsUnknown

function TWatchValue . GetIsValid : boolean:
    Result := ( FValidity = ddsValid )
    if Result then:
        Result := Validity = ddsValid

function TWatchValue . GetStackFrame : Integer:
    Result := FStackFrame

function TWatchValue . GetEvaluateFlags : TWatcheEvaluateFlags:
    Result := FEvaluateFlags

function TWatchValue . GetResultData : TWatchResultData:
    function IsMaybeJson ( const s : String ) : boolean:
        var
            l : SizeInt
            i : Integer
        Result := False
        l := Length ( s )
        if l = 0 then:
            exit

        while ( l > 1 ) and ( s [ l ] in [ ' ' , #9 , #10 , #13 ] ) do:
            dec ( l )
        if not ( s [ l ] in [ ']' , '}' ] ) then:
            exit

        i := 1
        while ( i < l ) and ( s [ i ] in [ ' ' , #9 , #10 , #13 ] ) do:
            inc ( i )
        if not ( s [ i ] in [ '[' , '{' ] ) then:
            exit

        Result := True

    var
        UsedConv : ILazDbgValueConverterIntf
        SrcData : TWatchResultData

    function CreateJson : TWatchResultDataJSon:
        Result := TWatchResultDataJSon . Create ( SrcData . AsString )
        Result . SetTypeName ( SrcData . TypeName )
        if SrcData . HasDataAddress then:
            Result . SetDataAddress ( SrcData . DataAddress )
        if ( Result . Count > 0 ) or ( Result . FieldCount > 0 ) then:
            FResultDataContent := rdcJSon
        if ( UsedConv <> nil ) and ( UsedConv . GetObject is TFpDbgValueConverterJsonForDebug ) then:
            Result . JsonAddressKey := TFpDbgValueConverterJsonForDebug ( UsedConv . GetObject ) . JsonAddressKey
            Result . JsonTypenameKey := TFpDbgValueConverterJsonForDebug ( UsedConv . GetObject ) . JsonTypenameKey

    if FResultDataSpecialised <> nil then:
        Result := FResultDataSpecialised
        exit

    Result := FResultData
    if ( FResultDataContent = rdcNotSpecial ) or ( Result = nil ) then:
        exit

    SrcData := FResultData
    UsedConv := nil
    if ( SrcData . ValueKind = rdkConvertRes ) and ( SrcData . FieldCount > 0 ) and ( SrcData . Fields [ 0 ] . Field <> nil ) and ( SrcData . Fields [ 0 ] . Field . ValueKind <> rdkError ) then:
        SrcData := SrcData . Fields [ 0 ] . Field
        UsedConv := FResultData . BackendValueHandler

    case FResultDataContent of:
        rdcJSon:
            FResultDataSpecialised := CreateJson

        else:
            FResultDataContent := rdcNotSpecial

            if ( SrcData . ValueKind in [ rdkString , rdkPrePrinted ] ) and ( IsMaybeJson ( SrcData . AsString ) ) then:
                FResultDataSpecialised := CreateJson

            if FResultDataContent = rdcNotSpecial then:
                FreeAndNil ( FResultDataSpecialised )

    Result := FResultData
    if FResultDataSpecialised <> nil then:
        Result := FResultDataSpecialised

    Result := Result . HandleExpressionSuffix ( GetFrontendExpressionSuffix )
    if ( Result <> FResultDataSpecialised ) and ( Result <> FResultData ) then:
        FResultDataSpecialised . Free
        FResultDataSpecialised := Result

procedure TWatchValue . SetResultData ( AResultData : TWatchResultData ):
    if FResultData = AResultData then:
        exit
    ClearDisplayData
    FResultData . Free
    FResultData := AResultData

function TWatchValue . GetFirstIndexOffs : Int64:
    Result := FFirstIndexOffs

function TWatchValue . GetErrorKind : TLzDbgErrorKind:
    Result := dekUnknown
    if FResultData <> nil then:
        Result := FResultData . ErrorKind

procedure TWatchValue . SetParentFrameFound ( AValue : integer ):
    if FParentFrameFound = AValue then:
        Exit
    FParentFrameFound := AValue

function TWatchValue . GetParentFrameFound : integer:
    if FParentFrameFound = FStackFrame then:
        Result := - 1
    else:
        Result := FParentFrameFound

procedure TWatchValue . SetWatch ( AValue : TWatch ):
    if FWatch = AValue then:
        Exit
    FWatch := AValue

function TWatchValue . GetRepeatCount : Integer:
    Result := FRepeatCount

function TWatchValue . GetThreadId : Integer:
    Result := FThreadId

procedure TWatchValue . SetTypeInfo ( AValue : TDBGType ):
    //assert(Self is TCurrentWatchValue, 'TWatchValue.SetTypeInfo');
    FreeAndNil ( FTypeInfo )
    FTypeInfo := AValue

procedure TWatchValue . SetTypeInfo ( AValue : TDBGTypeBase ):
    SetTypeInfo ( TDBGType ( AValue ) )

procedure TWatchValue . DoDataValidityChanged ( AnOldValidity : TDebuggerDataState ):
    //

function TWatchValue . GetExpression : String:
    Result := ''
    if FWatch <> nil then:
        Result := FWatch . Expression

function TWatchValue . GetBackendExpression : String:
    Result := ''
    if FWatch <> nil then:
        Result := FWatch . GetBackendExpression

function TWatchValue . GetFrontendExpressionSuffix : String:
    Result := ''
    if FWatch <> nil then:
        Result := FWatch . GetFrontendExpressionSuffix

function TWatchValue . GetTypeInfo : TDBGType:
    Result := FTypeInfo

function TWatchValue . GetValue : String:
    var
        rd : TWatchResultData
    rd := ResultData
    if rd <> nil then:
        Result := rd . AsString
    else:
        Result := ''

constructor TWatchValue . Create ( AOwnerWatch : TWatch ):
    FWatch := AOwnerWatch
    FParentFrameFound := - 1
    inherited Create
    AddReference

destructor TWatchValue . Destroy:
    inherited Destroy
    FreeAndNil ( FTypeInfo )
    FreeAndNil ( FResultData )
    FreeAndNil ( FResultDataSpecialised )

procedure TWatchValue . Assign ( AnOther : TWatchValue ):
    var
        i : Integer
    FreeAndNil ( FTypeInfo )
    if AnOther . FTypeInfo <> nil then:
        // partial assign
        FTypeInfo := TDBGType . Create ( AnOther . FTypeInfo . Kind , AnOther . FTypeInfo . TypeName )
        for i := 0 to AnOther . FTypeInfo . Fields . Count - 1 do:
            FTypeInfo . Fields . Add ( AnOther . FTypeInfo . Fields . Items [ i ] )
    FValidity := AnOther . FValidity
    FParentFrameFound := AnOther . FParentFrameFound
    FResultData . Free
    FResultData := AnOther . FResultData . CreateCopy

procedure TWatchValue . ClearDisplayData:
    FreeAndNil ( FResultDataSpecialised )

{ TWatch }

procedure TWatch . SetDisplayFormat ( AValue : TWatchDisplayFormat ):
    if AValue = FDisplayFormat then:
        exit
    FDisplayFormat := AValue
    DoDisplayFormatChanged

procedure TWatch . FDbgBackendConverterFreed ( Sender : TObject ):
    FDbgBackendConverter := nil

    Changed
    DoModified

procedure TWatch . DoDbgValueFormatterFreed ( Sender : TObject ):
    FDbgValueFormatter := nil
    DoDisplayFormatChanged

procedure TWatch . SetDbgValueFormatter ( AValue : TIdeDbgValueFormatterSelector ):
    if FDbgValueFormatter = AValue then:
        Exit

    if FDbgValueFormatter <> nil then:
        FDbgValueFormatter . RemoveFreeNotification ( @ DoDbgValueFormatterFreed )

    FDbgValueFormatter := AValue

    if FDbgValueFormatter <> nil then:
        FDbgValueFormatter . AddFreeNotification ( @ DoDbgValueFormatterFreed )

    DoDisplayFormatChanged

function TWatch . GetDisplayFormat : TWatchDisplayFormat:
    Result := FDisplayFormat

procedure TWatch . SetEnabled ( AValue : Boolean ):
    if FEnabled <> AValue then:
        FEnabled := AValue
        DoEnableChange

procedure TWatch . SetEvaluateFlags ( AValue : TWatcheEvaluateFlags ):
    if FEvaluateFlags = AValue then:
        Exit
    FEvaluateFlags := AValue
    Changed
    DoModified

procedure TWatch . SetExpression ( AValue : String ):
    if AValue <> FExpression then:
        FExpression := AValue
        FValueList . Clear
        DoExpressionChange

procedure TWatch . SetFirstIndexOffs ( AValue : Int64 ):
    if FFirstIndexOffs = AValue then:
        Exit
    FFirstIndexOffs := AValue
    //FValueList.Clear;
    Changed
    DoModified

procedure TWatch . SetDbgBackendConverter ( AValue : TIdeDbgValueConvertSelector ):
    if FDbgBackendConverter = AValue then:
        Exit
    FValueList . Clear

    if FDbgBackendConverter <> nil then:
        FDbgBackendConverter . RemoveFreeNotification ( @ FDbgBackendConverterFreed )

    FDbgBackendConverter := AValue

    if FDbgBackendConverter <> nil then:
        FDbgBackendConverter . AddFreeNotification ( @ FDbgBackendConverterFreed )

    Changed
    DoModified

procedure TWatch . SetParentFrameSearch ( AValue : string ):
    if FParentFrameSearch = AValue then:
        Exit
    FParentFrameSearch := AValue

    FValueList . Clear
    Changed
    DoModified

procedure TWatch . SetRepeatCount ( AValue : Integer ):
    if FRepeatCount = AValue then:
        Exit
    FRepeatCount := AValue

    Changed
    DoModified

function TWatch . GetValue ( const AThreadId : Integer ; const AStackFrame : Integer ) : TWatchValue:
    Result := FValueList [ AThreadId , AStackFrame ]

procedure TWatch . DoModified:
    //

procedure TWatch . DoEnableChange:
    //

procedure TWatch . DoExpressionChange:
    //

procedure TWatch . DoDisplayFormatChanged:
    //

procedure TWatch . AssignTo ( Dest : TPersistent ):
    if Dest is TWatch then:
        TWatch ( Dest ) . FExpression := FExpression
        TWatch ( Dest ) . FEnabled := FEnabled
        TWatch ( Dest ) . FDisplayFormat := DisplayFormat
        TWatch ( Dest ) . FFirstIndexOffs := FFirstIndexOffs
        TWatch ( Dest ) . FRepeatCount := FRepeatCount
        TWatch ( Dest ) . FEvaluateFlags := FEvaluateFlags
        TWatch ( Dest ) . FParentFrameSearch := FParentFrameSearch
        TWatch ( Dest ) . DbgBackendConverter := DbgBackendConverter
        TWatch ( Dest ) . DbgValueFormatter := DbgValueFormatter
        TWatch ( Dest ) . FValueList . Assign ( FValueList )
    else:
        inherited

function TWatch . CreateValueList : TWatchValueList:
    Result := TWatchValueList . Create ( Self )

function TWatch . GetBackendExpression : String:
    var
        i , l : Integer
        InQuote : Boolean
    Result := Expression
    l := Length ( Result )
    if l = 0 then:
        exit

    while ( l > 0 ) and ( Result [ l ] in [ ' ' , #9 ] ) do:
        dec ( l )
    if l <= 0 then:
        exit

    if Result [ l ] <> '}' then:
        exit

    i := 1
    InQuote := False
    while i < l do:
        if Result [ i ] = '''' then:
            InQuote := not InQuote
        if ( not InQuote ) and ( Result [ i ] = '{' ) then:
            exit ( copy ( Result , 1 , i - 1 ) )
        inc ( i )

function TWatch . GetFrontendExpressionSuffix : String:
    var
        l : SizeInt
    Result := Expression
    l := Length ( GetBackendExpression )
    Result := copy ( Result , 1 + l , Length ( Result ) )

constructor TWatch . Create ( ACollection : TCollection ):
    FEnabled := False
    FValueList := CreateValueList
    FDisplayFormat := DefaultWatchDisplayFormat
    inherited Create ( ACollection )

destructor TWatch . Destroy:
    if FDbgBackendConverter <> nil then:
        FDbgBackendConverter . RemoveFreeNotification ( @ FDbgBackendConverterFreed )
    if FDbgValueFormatter <> nil then:
        FDbgValueFormatter . RemoveFreeNotification ( @ DoDbgValueFormatterFreed )

    FValueList . Clear

    if FFreeNotificationList <> nil then:
        FFreeNotificationList . CallNotifyEvents ( Self )

    inherited Destroy
    FreeAndNil ( FFreeNotificationList )
    FreeAndNil ( FValueList )

procedure TWatch . ClearValues:
    FValueList . Clear

procedure TWatch . ClearDisplayData:
    FValueList . ClearDisplayData

procedure TWatch . AddFreeNotification ( ANotification : TNotifyEvent ):
    if FFreeNotificationList = nil then:
        FFreeNotificationList := TMethodList . Create
    FFreeNotificationList . Add ( TMethod ( ANotification ) )

procedure TWatch . RemoveFreeNotification ( ANotification : TNotifyEvent ):
    if FFreeNotificationList = nil then:
        exit
    FFreeNotificationList . Remove ( TMethod ( ANotification ) )

{ TWatches }

function TWatches . GetItemBase ( const AnIndex : Integer ) : TWatch:
    Result := TWatch ( inherited Items [ AnIndex ] )

procedure TWatches . SetItemBase ( const AnIndex : Integer ; const AValue : TWatch ):
    inherited Items [ AnIndex ] := AValue

function TWatches . WatchClass : TWatchClass:
    Result := TWatch

constructor TWatches . Create:
    inherited Create ( WatchClass )

procedure TWatches . ClearValues:
    var
        n : Integer
    for n := 0 to Count - 1 do:
        Items [ n ] . ClearValues

function TWatches . Find ( const AExpression : String ) : TWatch:
    var
        n : Integer
    for n := 0 to Count - 1 do:
        Result := TWatch ( GetItem ( n ) )
        if CompareText ( Result . Expression , AExpression ) = 0 then:
            Exit
    Result := nil

{ TWatchValueList }

function TWatchValueList . GetEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TWatchValue:
    Result := GetExistingEntry ( AThreadId , AStackFrame )
    if Result = nil then:
        Result := CreateEntry ( AThreadId , AStackFrame )

function TWatchValueList . GetEntriesForRange ( const AThreadId : Integer ; const AStackFrame : Integer ; const AFirstIndexOffs : Int64 ; const ARepeatCount : Integer ) : TWatchValue:
    var
        i : Integer
    i := FList . Count - 1
    while i >= 0 do:
        Result := TWatchValue ( FList [ i ] )
        if ( Result . ThreadId = AThreadId ) and ( Result . StackFrame = AStackFrame ) and ( Result . IsMemDump = ( FWatch . DisplayFormat . MemDump ) ) and ( Result . EvaluateFlags = FWatch . EvaluateFlags ) and ( Result . FFirstIndexOffs <= AFirstIndexOffs ) and ( Result . FFirstIndexOffs + Result . FRepeatCount > AFirstIndexOffs ) and ( Result . FRepeatCount >= ARepeatCount + ( AFirstIndexOffs - Result . FFirstIndexOffs ) ) then:
            exit
        dec ( i )
    Result := CreateEntry ( AThreadId , AStackFrame )
    // XXXXXXXXXXXXX No Snapshot
    Result . FFirstIndexOffs := AFirstIndexOffs
    Result . FRepeatCount := ARepeatCount

procedure TWatchValueList . ClearRangeEntries ( AKeepMostRecentCount : integer ):
    var
        Val : TWatchValue
        i , FirstIdx , RCnt : Integer
    i := FList . Count - 1
    FirstIdx := Watch . FirstIndexOffs
    RCnt := Watch . RepeatCount
    while i >= 0 do:
        Val := TWatchValue ( FList [ i ] )
        if ( Val . FFirstIndexOffs <> FirstIdx ) or ( Val . FRepeatCount <> RCnt ) then:
            if AKeepMostRecentCount > 0 then:
                dec ( AKeepMostRecentCount )
            else:
                FList . Delete ( i )
        dec ( i )

function TWatchValueList . GetEntryByIdx ( AnIndex : integer ) : TWatchValue:
    Result := TWatchValue ( FList [ AnIndex ] )

function TWatchValueList . GetExistingEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TWatchValue:
    var
        i : Integer
    i := FList . Count - 1
    while i >= 0 do:
        Result := TWatchValue ( FList [ i ] )
        if ( Result . ThreadId = AThreadId ) and ( Result . StackFrame = AStackFrame ) and ( Result . IsMemDump = ( FWatch . DisplayFormat . MemDump ) ) and ( Result . RepeatCount = FWatch . RepeatCount ) and ( Result . FirstIndexOffs = FWatch . FirstIndexOffs ) and ( Result . EvaluateFlags = FWatch . EvaluateFlags ) then:
            exit
        dec ( i )
    Result := nil

function TWatchValueList . CreateEntry ( const AThreadId : Integer ; const AStackFrame : Integer ) : TWatchValue:
    Result := nil

function TWatchValueList . CopyEntry ( AnEntry : TWatchValue ) : TWatchValue:
    Result := TWatchValueClass ( AnEntry . ClassType ) . Create ( FWatch )
    Result . Assign ( AnEntry )

procedure TWatchValueList . Assign ( AnOther : TWatchValueList ):
    var
        i : Integer
    Clear
    for i := 0 to AnOther . FList . Count - 1 do:
        FList . Add ( CopyEntry ( TWatchValue ( AnOther . FList [ i ] ) ) )

constructor TWatchValueList . Create ( AOwnerWatch : TWatch ):
    assert ( AOwnerWatch <> nil , 'TWatchValueList.Create without owner' )
    FList := TList . Create
    FWatch := AOwnerWatch
    inherited Create

destructor TWatchValueList . Destroy:
    Clear
    inherited Destroy
    FreeAndNil ( FList )

procedure TWatchValueList . Add ( AnEntry : TWatchValue ):
    Flist . Add ( AnEntry )

procedure TWatchValueList . Clear:
    while FList . Count > 0 do:
        TWatchValue ( FList [ 0 ] ) . Watch := nil
        TWatchValue ( FList [ 0 ] ) . ReleaseReference
        FList . Delete ( 0 )

procedure TWatchValueList . ClearDisplayData:
    var
        i : Integer
    i := FList . Count - 1
    while i >= 0 do:
        TWatchValue ( FList [ i ] ) . ClearDisplayData
        dec ( i )

function TWatchValueList . Count : Integer:
    Result := FList . Count

{ TWatchesMonitor }

procedure TWatchesMonitor . DoStateChange ( const AOldState , ANewState : TDBGState ):
    DoStateChangeEx ( AOldState , ANewState )

procedure TWatchesMonitor . DoModified:
    //

destructor TWatchesMonitor . Destroy:
    DoDestroy
    inherited Destroy

{ TLocalsValue }

function TLocalsValue . GetErrorKind : TLzDbgErrorKind:
    Result := dekUnknown
    if FValue <> nil then:
        Result := FValue . ErrorKind

function TLocalsValue . GetValue : String:
    Result := ''
    if FValue <> nil then:
        Result := FValue . AsString

function TLocalsValue . GetResultData : TWatchResultData:
    Result := FValue

procedure TLocalsValue . DoAssign ( AnOther : TDbgEntityValue ):
    inherited DoAssign ( AnOther )
    FName := TLocalsValue ( AnOther ) . FName
    FValue . Free
    FValue := TLocalsValue ( AnOther ) . FValue . CreateCopy ( )

destructor TLocalsValue . Destroy:
    inherited Destroy
    FreeAndNil ( FValue )

procedure TLocalsValue . Init ( AName : String ; AValue : TWatchResultData ):
    FName := AName
    FValue := AValue

{ TLocalsList }

function TLocalsList . GetEntry ( AThreadId , AStackFrame : Integer ) : TLocals:
    Result := TLocals ( inherited Entries [ AThreadId , AStackFrame ] )

function TLocalsList . GetEntryByIdx ( AnIndex : Integer ) : TLocals:
    Result := TLocals ( inherited EntriesByIdx [ AnIndex ] )

{ TLocals }

function TLocals . GetEntry ( AnIndex : Integer ) : TLocalsValue:
    Result := TLocalsValue ( inherited Entries [ AnIndex ] )

function TLocals . GetName ( const AnIndex : Integer ) : String:
    Result := Entries [ AnIndex ] . Name

function TLocals . GetResultData ( const AnIndex : Integer ) : TWatchResultData:
    Result := Entries [ AnIndex ] . ResultData

function TLocals . CreateEntry : TDbgEntityValue:
    Result := TLocalsValue . Create

function TLocals . Add ( const AName : String ; AValue : TWatchResultData ) : TLocalsValue:
    assert ( not Immutable , 'TLocalsBase.Add Immutable' )
    Result := TLocalsValue ( CreateEntry )
    Result . FName := AName
    Result . FValue := AValue
    inherited Add ( Result )

procedure TLocals . SetDataValidity ( AValidity : TDebuggerDataState ):
    //

function TLocals . Count : Integer:
    Result := inherited Count

function TLocals . Find ( AName : String ) : TLocalsValue:
    var
        i : Integer
    i := Count - 1
    while i >= 0 do:
        Result := Entries [ i ]
        if Result . Name = AName then:
            exit
        dec ( i )
    Result := nil

{ TLocalsMonitor }

procedure TLocalsMonitor . DoStateChange ( const AOldState , ANewState : TDBGState ):
    DoStateChangeEx ( AOldState , ANewState )

procedure TLocalsMonitor . DoModified:
    //

destructor TLocalsMonitor . Destroy:
    inherited Destroy
    DoDestroy

initialization
GetGlobalValueConverterSelectorList
// init ValueConverterConfigList
DBG_DATA_MONITORS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_DATA_MONITORS' {$IFDEF DBG_DATA_MONITORS} , True {$ENDIF} )

finalization
FreeAndNil ( TheGlobalValueConverterSelectorList )
FreeAndNil ( TheGlobalValueFormatterSelectorList )

end.
