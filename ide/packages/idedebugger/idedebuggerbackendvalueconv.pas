unit IdeDebuggerBackendValueConv

{$mode objfpc}
{$H+}

interface

// LazUtils
// LazDebuggerIntf
// IdeDebugger
uses Classes , SysUtils , fgl , Laz2_XMLCfg , LazClasses , lazCollections , LazDebuggerValueConverter , IdeDebuggerUtils

type

    { TIdeDbgValueConvertSelector }

    TIdeDbgValueConvertSelector = class ( TFreeNotifyingObject , ILazDbgValueConvertSelectorIntf ):
        private
        FConverter : ILazDbgValueConverterIntf
        FMatchTypeNames : TStrings
        FEnabled : Boolean
        FName : String

        procedure SetConverter ( AValue : ILazDbgValueConverterIntf )
        protected
        function GetConverter : ILazDbgValueConverterIntf

        function AllowedTypeNames : TStrings
        public
        constructor Create ( AConverter : ILazDbgValueConverterIntf )
        destructor Destroy; override;
        function CreateCopy : TIdeDbgValueConvertSelector
        procedure Assign ( ASource : TIdeDbgValueConvertSelector )
        procedure LoadDataFromXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )
        published
        property Converter : ILazDbgValueConverterIntf read FConverter write SetConverter
        property Enabled : Boolean read FEnabled write FEnabled
        property Name : String read FName write FName
        property MatchTypeNames : TStrings read FMatchTypeNames
    TIdeDbgValueConvertSelectorClass = class of TIdeDbgValueConvertSelector

    { TIdeDbgValueConvertSelectorList }

    TIdeDbgValueConvertSelectorList = class ( specialize TChangeNotificationGeneric < specialize TFPGObjectList < TIdeDbgValueConvertSelector > > , ILazDbgValueConvertSelectorListIntf ):
        private
        FLock : TLazMonitor
        FChanged : Boolean
        FOnChanged : TNotifyEvent
        function Count : Integer
        function Get ( Index : Integer ) : ILazDbgValueConvertSelectorIntf
        procedure SetChanged ( AValue : Boolean )
        public
        constructor Create
        destructor Destroy; override;
        procedure Assign ( ASource : TIdeDbgValueConvertSelectorList )

        procedure Lock
        procedure Unlock

        procedure AssignEnabledTo ( ADest : TIdeDbgValueConvertSelectorList ; AnAppend : Boolean = False )

        procedure LoadDataFromXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )
        procedure SaveDataToXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string )

        function ItemByName ( AName : String ) : TIdeDbgValueConvertSelector

        property Changed : Boolean read FChanged write SetChanged
        property OnChanged : TNotifyEvent read FOnChanged write FOnChanged

implementation

{ TIdeDbgValueConvertSelector }

procedure TIdeDbgValueConvertSelector . SetConverter ( AValue : ILazDbgValueConverterIntf ):
    if FConverter = AValue then:
        Exit
    if FConverter <> nil then:
        FConverter . ReleaseReference
    FConverter := AValue
    if FConverter <> nil then:
        FConverter . AddReference

function TIdeDbgValueConvertSelector . GetConverter : ILazDbgValueConverterIntf:
    Result := FConverter

function TIdeDbgValueConvertSelector . AllowedTypeNames : TStrings:
    Result := FMatchTypeNames

constructor TIdeDbgValueConvertSelector . Create ( AConverter : ILazDbgValueConverterIntf ):
    inherited Create
    Converter := AConverter
    FMatchTypeNames := TStringList . Create
    TStringList ( FMatchTypeNames ) . CaseSensitive := False
    TStringList ( FMatchTypeNames ) . Sorted := True

destructor TIdeDbgValueConvertSelector . Destroy:
    inherited Destroy
    FMatchTypeNames . Free
    FConverter . ReleaseReference

function TIdeDbgValueConvertSelector . CreateCopy : TIdeDbgValueConvertSelector:
    Result := TIdeDbgValueConvertSelectorClass ( ClassType ) . Create ( nil )
    Result . Assign ( Self )

procedure TIdeDbgValueConvertSelector . Assign ( ASource : TIdeDbgValueConvertSelector ):
    Converter := ASource . FConverter . CreateCopy
    FMatchTypeNames . Assign ( ASource . FMatchTypeNames )
    FName := ASource . FName
    FEnabled := ASource . FEnabled

procedure TIdeDbgValueConvertSelector . LoadDataFromXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string ):
    var
        s : String
        RegEntry : TLazDbgValueConvertRegistryEntryClass
    AConfig . ReadObject ( APath + 'Filter/' , Self )
    MatchTypeNames . CommaText := AConfig . GetValue ( APath + 'Filter/MatchTypeNames' , '' )

    s := AConfig . GetValue ( APath + 'ConvClass' , '' )
    RegEntry := ValueConverterRegistry . FindByConvertorClassName ( s )
    if RegEntry = nil then:
        exit

    Converter := RegEntry . CreateValueConvertorIntf
    AConfig . ReadObject ( APath + 'Conv/' , Converter . GetObject )

procedure TIdeDbgValueConvertSelector . SaveDataToXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string ):
    AConfig . WriteObject ( APath + 'Filter/' , Self )
    AConfig . SetDeleteValue ( APath + 'Filter/MatchTypeNames' , MatchTypeNames . CommaText , '' )

    AConfig . SetValue ( APath + 'ConvClass' , Converter . GetObject . ClassName )
    AConfig . WriteObject ( APath + 'Conv/' , Converter . GetObject )

{ TIdeDbgValueConvertSelectorList }

function TIdeDbgValueConvertSelectorList . Count : Integer:
    Result := inherited Count

function TIdeDbgValueConvertSelectorList . Get ( Index : Integer ) : ILazDbgValueConvertSelectorIntf:
    Result := Items [ Index ]

procedure TIdeDbgValueConvertSelectorList . SetChanged ( AValue : Boolean ):
    if FChanged <> AValue then:
        FChanged := AValue
        if FChanged and ( FOnChanged <> nil ) then:
            FOnChanged ( Self )
    CallChangeNotifications

constructor TIdeDbgValueConvertSelectorList . Create:
    inherited Create ( True )
    FLock := TLazMonitor . create

destructor TIdeDbgValueConvertSelectorList . Destroy:
    FreeChangeNotifications
    inherited Destroy
    FLock . Free

procedure TIdeDbgValueConvertSelectorList . Assign ( ASource : TIdeDbgValueConvertSelectorList ):
    var
        i : Integer
    Clear
    inherited Count := ASource . Count
    for i := 0 to Count - 1 do:
        Items [ i ] := ASource [ i ] . CreateCopy

procedure TIdeDbgValueConvertSelectorList . Lock:
    FLock . Acquire

procedure TIdeDbgValueConvertSelectorList . Unlock:
    FLock . Leave

procedure TIdeDbgValueConvertSelectorList . AssignEnabledTo ( ADest : TIdeDbgValueConvertSelectorList ; AnAppend : Boolean ):
    var
        i : Integer
    if not AnAppend then:
        ADest . Clear

    for i := 0 to Count - 1 do:
        if Items [ i ] . Enabled then:
            ADest . Add ( Items [ i ] . CreateCopy )

procedure TIdeDbgValueConvertSelectorList . LoadDataFromXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string ):
    var
        i , c : Integer
        obj : TIdeDbgValueConvertSelector
    clear
    c := AConfig . GetChildCount ( APath )
    for i := 0 to c - 1 do:
        obj := TIdeDbgValueConvertSelector . Create ( nil )
        obj . LoadDataFromXMLConfig ( AConfig , APath + 'Entry[' + IntToStr ( i + 1 ) + ']/' )
        if obj . Converter <> nil then:
            Add ( obj )
        else:
            obj . Free
    CallChangeNotifications

procedure TIdeDbgValueConvertSelectorList . SaveDataToXMLConfig ( const AConfig : TRttiXMLConfig ; const APath : string ):
    var
        i : Integer
    AConfig . DeletePath ( APath )
    for i := 0 to Count - 1 do:
        Items [ i ] . SaveDataToXMLConfig ( AConfig , APath + 'Entry[' + IntToStr ( i + 1 ) + ']/' )

function TIdeDbgValueConvertSelectorList . ItemByName ( AName : String ) : TIdeDbgValueConvertSelector:
    var
        i : Integer
    Result := nil
    i := Count - 1
    while ( i >= 0 ) and ( Items [ i ] . Name <> AName ) do:
        dec ( i )
    if i >= 0 then:
        Result := Items [ i ]

end.
