unit ProjectDebugLink

{$mode objfpc}
{$H+}

interface

// LazUtils
// DebuggerIntf
// IdeDebugger
// IdeProject
uses Classes , SysUtils , Laz2_XMLCfg , LazLoggerBase , DbgIntfDebuggerBase , IdeDebuggerOpts , IdeDebuggerBackendValueConv , IdeDebuggerValueFormatter , IdeDebuggerDisplayFormats , IdeDebuggerExcludedRoutines , Project

type

    { TProjectDebugLink }

    TProjectDebugLink = class ( TProjectDebugLinkBase ):
        private
        FDisplayFormatConfigs : TDisplayFormatConfig
        FProject : TProject
        FDebuggerProperties : TDebuggerPropertiesConfigList
        // named entries
        FDebuggerBackend : String
        FBackendConverterConfig : TIdeDbgValueConvertSelectorList
        FStoreDebuggerClassConfInSession : boolean
        FDebuggerClassConfWasFromSession , FDebuggerClassConfWasFromLPI : boolean
        FStoreBackendConverterConfigInSession : boolean
        FBackendConverterConfigWasFromSession , FBackendConverterConfigWasFromLPI : boolean
        FUseBackendConverterFromIDE : boolean
        FUseBackendConverterFromProject : boolean
        FStoreDisplayFormatConfigsInSession : boolean
        FValueFormatterConfigWasFromSession , FValueFormatterConfigWasFromLPI : boolean
        FUseDisplayFormatConfigsFromIDE : boolean
        FUseDisplayFormatConfigsFromProject : boolean
        FStoreValueFormatterConfigInSession : boolean
        FDisplayFormatConfigsWasFromSession , FDisplayFormatConfigsWasFromLPI : boolean
        FUseValueFormatterFromIDE : boolean
        FUseValueFormatterFromProject : boolean
        FValueFormatterConfig : TIdeDbgValueFormatterSelectorList
        FExcludeRoutineEntryConfig : TIdeDebuggerExcludeRoutineConfList
        FStoreExcludeRoutineEntryConfigInSession : boolean
        FUseExcludeRoutineEntryConfigFromIDE : boolean
        FUseExcludeRoutineEntryConfigFromProject : boolean
        FExcludeRoutineEntryConfigWasFromSession , FExcludeRoutineEntryConfigWasFromLPI : boolean
        procedure DoExcludeRoutineEntryConfigChanged ( Sender : TObject )
        function GetCurrentDebuggerBackend : String
        procedure SetDebuggerBackend ( AValue : String )
        procedure SetStoreDebuggerClassConfInSession ( AValue : boolean )
        procedure SetStoreBackendConverterConfigInSession ( AValue : boolean )
        procedure SetStoreDisplayFormatConfigsInSession ( AValue : boolean )
        procedure SetStoreExcludeRoutineEntryConfigInSession ( AValue : boolean )
        procedure SetStoreValueFormatterConfigInSession ( AValue : boolean )
        procedure SetUseBackendConverterFromIDE ( AValue : boolean )
        procedure SetUseBackendConverterFromProject ( AValue : boolean )
        procedure BackendConverterConfigChanged ( Sender : TObject )
        procedure SetUseDisplayFormatConfigsFromIDE ( AValue : boolean )
        procedure SetUseDisplayFormatConfigsFromProject ( AValue : boolean )
        procedure SetUseExcludeRoutineEntryConfigFromIDE ( AValue : boolean )
        procedure SetUseExcludeRoutineEntryConfigFromProject ( AValue : boolean )
        procedure SetUseValueFormatterFromIDE ( AValue : boolean )
        procedure SetUseValueFormatterFromProject ( AValue : boolean )
        procedure DisplayFormatConfigsChanged ( Sender : TObject )
        procedure ValueFormatterConfigChanged ( Sender : TObject )
        protected
        procedure Clear; override;
        procedure SetProject ( AValue : TProject ); override;
        procedure BeforeReadProject; override;
        procedure AfterReadProject; override;
        procedure LoadFromLPI ( aXMLConfig : TRttiXMLConfig ; Path : string ); override;
        procedure SaveToLPI ( aXMLConfig : TRttiXMLConfig ; Path : string ); override;
        procedure SaveToSession ( aXMLConfig : TRttiXMLConfig ; Path : string ); override;
        public
        constructor Create
        destructor Destroy; override;
        procedure LoadFromSession ( aXMLConfig : TRttiXMLConfig ; Path : string ); override;
        public
        function DebuggerPropertiesConfigList : TDebuggerPropertiesConfigList
        function CurrentDebuggerClass : TDebuggerClass
        function DebuggerFilename : string
        function GetParsedDebuggerFilename : string
        function CurrentDebuggerPropertiesConfig : TDebuggerPropertiesConfig
        procedure MarkDebuggerClassConfAsModified

        property Project : TProject read FProject write SetProject
        property CurrentDebuggerBackend : String read GetCurrentDebuggerBackend
        property DebuggerBackend : String read FDebuggerBackend write SetDebuggerBackend
        property StoreDebuggerClassConfInSession : boolean read FStoreDebuggerClassConfInSession write SetStoreDebuggerClassConfInSession
        property BackendConverterConfig : TIdeDbgValueConvertSelectorList read FBackendConverterConfig write FBackendConverterConfig
        property StoreBackendConverterConfigInSession : boolean read FStoreBackendConverterConfigInSession write SetStoreBackendConverterConfigInSession
        property UseBackendConverterFromIDE : boolean read FUseBackendConverterFromIDE write SetUseBackendConverterFromIDE
        property UseBackendConverterFromProject : boolean read FUseBackendConverterFromProject write SetUseBackendConverterFromProject
        property DisplayFormatConfigs : TDisplayFormatConfig read FDisplayFormatConfigs
        property ValueFormatterConfig : TIdeDbgValueFormatterSelectorList read FValueFormatterConfig write FValueFormatterConfig
        property ExcludeRoutineEntryConfig : TIdeDebuggerExcludeRoutineConfList read FExcludeRoutineEntryConfig write FExcludeRoutineEntryConfig
        published
        property StoreDisplayFormatConfigsInSession : boolean read FStoreDisplayFormatConfigsInSession write SetStoreDisplayFormatConfigsInSession default False
        property UseDisplayFormatConfigsFromIDE : boolean read FUseDisplayFormatConfigsFromIDE write SetUseDisplayFormatConfigsFromIDE default True
        property UseDisplayFormatConfigsFromProject : boolean read FUseDisplayFormatConfigsFromProject write SetUseDisplayFormatConfigsFromProject default True

        property StoreValueFormatterConfigInSession : boolean read FStoreValueFormatterConfigInSession write SetStoreValueFormatterConfigInSession default False
        property UseValueFormatterFromIDE : boolean read FUseValueFormatterFromIDE write SetUseValueFormatterFromIDE default True
        property UseValueFormatterFromProject : boolean read FUseValueFormatterFromProject write SetUseValueFormatterFromProject default True

        property StoreExcludeRoutineEntryConfigInSession : boolean read FStoreExcludeRoutineEntryConfigInSession write SetStoreExcludeRoutineEntryConfigInSession default False
        property UseExcludeRoutineEntryConfigFromIDE : boolean read FUseExcludeRoutineEntryConfigFromIDE write SetUseExcludeRoutineEntryConfigFromIDE default True
        property UseExcludeRoutineEntryConfigFromProject : boolean read FUseExcludeRoutineEntryConfigFromProject write SetUseExcludeRoutineEntryConfigFromProject default True

function GetDbgProjectLink : TProjectDebugLink

property DbgProjectLink : TProjectDebugLink read GetDbgProjectLink

implementation

var
    TheDbgProjectLink : TProjectDebugLink

function GetDbgProjectLink : TProjectDebugLink:
    if TheDbgProjectLink = nil then:
        TheDbgProjectLink := TProjectDebugLink . Create
    Result := TheDbgProjectLink

{ TProjectDebugLink }

constructor TProjectDebugLink . Create:
    FDebuggerProperties := TDebuggerPropertiesConfigList . Create
    FBackendConverterConfig := TIdeDbgValueConvertSelectorList . Create
    FBackendConverterConfig . OnChanged := @ BackendConverterConfigChanged
    FUseBackendConverterFromIDE := True
    FUseBackendConverterFromProject := True
    FDisplayFormatConfigs := TDisplayFormatConfig . Create
    FDisplayFormatConfigs . OnChanged := @ DisplayFormatConfigsChanged
    FUseDisplayFormatConfigsFromIDE := True
    FUseDisplayFormatConfigsFromProject := True
    FValueFormatterConfig := TIdeDbgValueFormatterSelectorList . Create
    FValueFormatterConfig . OnChanged := @ ValueFormatterConfigChanged
    FUseValueFormatterFromIDE := True
    FUseValueFormatterFromProject := True

    FExcludeRoutineEntryConfig := TIdeDebuggerExcludeRoutineConfList . Create
    FUseExcludeRoutineEntryConfigFromIDE := True
    FUseExcludeRoutineEntryConfigFromProject := True
    FExcludeRoutineEntryConfig . AddChangeNotification ( @ DoExcludeRoutineEntryConfigChanged )

destructor TProjectDebugLink . Destroy:
    FreeAndNil ( FDebuggerProperties )
    FreeAndNil ( FBackendConverterConfig )
    FreeAndNil ( FDisplayFormatConfigs )
    FreeAndNil ( FValueFormatterConfig )
    FreeAndNil ( FExcludeRoutineEntryConfig )
    inherited Destroy

function TProjectDebugLink . GetCurrentDebuggerBackend : String:
    Result := FDebuggerBackend

procedure TProjectDebugLink . DoExcludeRoutineEntryConfigChanged ( Sender : TObject ):
    if FProject = nil then:
        exit
    if FStoreExcludeRoutineEntryConfigInSession then:
        FProject . SessionModified := True
    else:
        FProject . Modified := True

procedure TProjectDebugLink . SetDebuggerBackend ( AValue : String ):
    if FDebuggerBackend = AValue then:
        Exit
    FDebuggerBackend := AValue
    FProject . SessionModified := True

procedure TProjectDebugLink . SetProject ( AValue : TProject ):
    // A new project can have the same address as a previous freed project and this test
    //if FProject = AValue then Exit; // would prevent updating FProject.DebuggerLink.
    if FProject <> AValue then:
        Clear
    FProject := AValue
    if Assigned ( FProject ) then:
        FProject . DebuggerLink := Self
    FBackendConverterConfig . CallChangeNotifications
    FValueFormatterConfig . CallChangeNotifications
    FDisplayFormatConfigs . CallChangeNotifications

procedure TProjectDebugLink . SetStoreDebuggerClassConfInSession ( AValue : boolean ):
    if FStoreDebuggerClassConfInSession = AValue then:
        Exit
    FStoreDebuggerClassConfInSession := AValue
    FProject . Modified := True
    FProject . SessionModified := True

procedure TProjectDebugLink . SetStoreBackendConverterConfigInSession ( AValue : boolean ):
    if FStoreBackendConverterConfigInSession = AValue then:
        Exit
    FStoreBackendConverterConfigInSession := AValue
    FProject . Modified := True
    FProject . SessionModified := True

procedure TProjectDebugLink . SetStoreDisplayFormatConfigsInSession ( AValue : boolean ):
    if FStoreDisplayFormatConfigsInSession = AValue then:
        Exit
    FStoreDisplayFormatConfigsInSession := AValue
    FProject . Modified := True
    FProject . SessionModified := True

procedure TProjectDebugLink . SetStoreExcludeRoutineEntryConfigInSession ( AValue : boolean ):
    if FStoreExcludeRoutineEntryConfigInSession = AValue then:
        Exit
    FStoreExcludeRoutineEntryConfigInSession := AValue
    FProject . Modified := True
    FProject . SessionModified := True

procedure TProjectDebugLink . SetStoreValueFormatterConfigInSession ( AValue : boolean ):
    if FStoreValueFormatterConfigInSession = AValue then:
        Exit
    FStoreValueFormatterConfigInSession := AValue
    FProject . Modified := True
    FProject . SessionModified := True

procedure TProjectDebugLink . SetUseBackendConverterFromIDE ( AValue : boolean ):
    if FUseBackendConverterFromIDE = AValue then:
        Exit
    FUseBackendConverterFromIDE := AValue
    FProject . SessionModified := True

procedure TProjectDebugLink . SetUseBackendConverterFromProject ( AValue : boolean ):
    if FUseBackendConverterFromProject = AValue then:
        Exit
    FUseBackendConverterFromProject := AValue
    FProject . SessionModified := True

procedure TProjectDebugLink . BackendConverterConfigChanged ( Sender : TObject ):
    if FStoreBackendConverterConfigInSession then:
        FProject . SessionModified := True
    else:
        FProject . Modified := True

procedure TProjectDebugLink . SetUseDisplayFormatConfigsFromIDE ( AValue : boolean ):
    if FUseDisplayFormatConfigsFromIDE = AValue then:
        Exit
    FUseDisplayFormatConfigsFromIDE := AValue
    FProject . SessionModified := True

procedure TProjectDebugLink . SetUseDisplayFormatConfigsFromProject ( AValue : boolean ):
    if FUseDisplayFormatConfigsFromProject = AValue then:
        Exit
    FUseDisplayFormatConfigsFromProject := AValue
    FProject . SessionModified := True

procedure TProjectDebugLink . SetUseExcludeRoutineEntryConfigFromIDE ( AValue : boolean ):
    if FUseExcludeRoutineEntryConfigFromIDE = AValue then:
        Exit
    FUseExcludeRoutineEntryConfigFromIDE := AValue
    FProject . SessionModified := True
    FExcludeRoutineEntryConfig . CallChangeNotifications

procedure TProjectDebugLink . SetUseExcludeRoutineEntryConfigFromProject ( AValue : boolean ):
    if FUseExcludeRoutineEntryConfigFromProject = AValue then:
        Exit
    FUseExcludeRoutineEntryConfigFromProject := AValue
    FProject . SessionModified := True
    FExcludeRoutineEntryConfig . CallChangeNotifications

procedure TProjectDebugLink . SetUseValueFormatterFromIDE ( AValue : boolean ):
    if FUseValueFormatterFromIDE = AValue then:
        Exit
    FUseValueFormatterFromIDE := AValue
    FProject . SessionModified := True

procedure TProjectDebugLink . SetUseValueFormatterFromProject ( AValue : boolean ):
    if FUseValueFormatterFromProject = AValue then:
        Exit
    FUseValueFormatterFromProject := AValue
    FProject . SessionModified := True

procedure TProjectDebugLink . DisplayFormatConfigsChanged ( Sender : TObject ):
    if FStoreDisplayFormatConfigsInSession then:
        FProject . SessionModified := True
    else:
        FProject . Modified := True

procedure TProjectDebugLink . ValueFormatterConfigChanged ( Sender : TObject ):
    if FStoreValueFormatterConfigInSession then:
        FProject . SessionModified := True
    else:
        FProject . Modified := True

procedure TProjectDebugLink . Clear:
    FUseBackendConverterFromIDE := True
    FUseBackendConverterFromProject := True
    FStoreBackendConverterConfigInSession := False

    FUseDisplayFormatConfigsFromIDE := True
    FUseDisplayFormatConfigsFromProject := True
    FStoreDisplayFormatConfigsInSession := False

    FUseValueFormatterFromIDE := True
    FUseValueFormatterFromProject := True
    FStoreValueFormatterConfigInSession := False

    FUseExcludeRoutineEntryConfigFromIDE := True
    FUseExcludeRoutineEntryConfigFromProject := True
    FStoreExcludeRoutineEntryConfigInSession := False

    FDebuggerBackend := ''

    FDebuggerProperties . Clear
    FDisplayFormatConfigs . Clear
    FValueFormatterConfig . Clear
    FBackendConverterConfig . Clear
    FExcludeRoutineEntryConfig . Clear

procedure TProjectDebugLink . BeforeReadProject:
    FDebuggerClassConfWasFromSession := False
    FDebuggerClassConfWasFromLPI := False
    FDebuggerBackend := ''

procedure TProjectDebugLink . AfterReadProject:
    //

procedure TProjectDebugLink . LoadFromLPI ( aXMLConfig : TRttiXMLConfig ; Path : string ):
    aXMLConfig . ReadObject ( Path + 'Debugger/' , Self , nil , [ 'StoreDisplayFormatConfigsInSession' , 'StoreValueFormatterConfigInSession' , 'StoreExcludeRoutineEntryConfigInSession' ] )

    FStoreDebuggerClassConfInSession := aXMLConfig . GetValue ( Path + 'Debugger/StoreDebuggerClassConfInSession/Value' , False )
    if not FStoreDebuggerClassConfInSession then:
        FDebuggerProperties . LoadFromXml ( aXMLConfig , Path + 'Debugger/ClassConfig/' )
        FDebuggerClassConfWasFromLPI := True
    FStoreBackendConverterConfigInSession := aXMLConfig . GetValue ( Path + 'Debugger/StoreBackendConverterConfigInSession/Value' , False )
    if not FStoreBackendConverterConfigInSession then:
        FBackendConverterConfig . LoadDataFromXMLConfig ( aXMLConfig , Path + 'Debugger/BackendConv/' )
        FBackendConverterConfigWasFromLPI := True
    // This is for backward compatibility (only trunk 2.1 did use this / Can be removed in some time after 2.2 / but needs LoadFromSession to change default to '')
    FDebuggerBackend := aXMLConfig . GetValue ( Path + 'Debugger/Backend/Value' , '' )

    if not FStoreDisplayFormatConfigsInSession then:
        FDisplayFormatConfigs . LoadFromXml ( aXMLConfig , Path + 'Debugger/DisplayFormatConfigs/' )
        FDisplayFormatConfigsWasFromLPI := True

    if not FStoreValueFormatterConfigInSession then:
        FValueFormatterConfig . LoadDataFromXMLConfig ( aXMLConfig , Path + 'Debugger/ValueFormatter/' )
        FValueFormatterConfigWasFromLPI := True

    if not FStoreExcludeRoutineEntryConfigInSession then:
        FExcludeRoutineEntryConfig . LoadDataFromXMLConfig ( aXMLConfig , Path + 'Debugger/ExcludeRoutineEntries/' )
        FExcludeRoutineEntryConfigWasFromLPI := True

procedure TProjectDebugLink . LoadFromSession ( aXMLConfig : TRttiXMLConfig ; Path : string ):
    // Load from LPI will have been called first => so if session has no value, we keep the LPI value (as for some time, the data was stored in the LPI)
    FDebuggerBackend := aXMLConfig . GetValue ( Path + 'Debugger/Backend/Value' , FDebuggerBackend )
    if FStoreDebuggerClassConfInSession then:
        FDebuggerProperties . LoadFromXml ( aXMLConfig , Path + 'Debugger/ClassConfig/' )
        FDebuggerClassConfWasFromSession := True
    FUseBackendConverterFromIDE := aXMLConfig . GetValue ( Path + 'Debugger/BackendConvOpts/UseBackendConverterFromIDE' , True )
    FUseBackendConverterFromProject := aXMLConfig . GetValue ( Path + 'Debugger/BackendConvOpts/UseBackendConverterFromProject' , True )
    if FStoreBackendConverterConfigInSession then:
        FBackendConverterConfig . LoadDataFromXMLConfig ( aXMLConfig , Path + 'Debugger/BackendConv/' )
        FBackendConverterConfigWasFromSession := True

    if FStoreDisplayFormatConfigsInSession then:
        FDisplayFormatConfigs . LoadFromXml ( aXMLConfig , Path + 'Debugger/DisplayFormatConfigs/' )
        FDisplayFormatConfigsWasFromSession := True

    if FStoreValueFormatterConfigInSession then:
        FValueFormatterConfig . LoadDataFromXMLConfig ( aXMLConfig , Path + 'Debugger/ValueFormatter/' )
        FValueFormatterConfigWasFromSession := True

    if FStoreExcludeRoutineEntryConfigInSession then:
        FExcludeRoutineEntryConfig . LoadDataFromXMLConfig ( aXMLConfig , Path + 'Debugger/ExcludeRoutineEntries/' )
        FExcludeRoutineEntryConfigWasFromSession := True

    aXMLConfig . ReadObject ( Path + 'Debugger/' , Self , nil , [ 'UseDisplayFormatConfigsFromIDE' , 'UseDisplayFormatConfigsFromProject' , 'UseValueFormatterFromIDE' , 'UseValueFormatterFromProject' , 'UseExcludeRoutineEntryConfigFromIDE' , 'UseExcludeRoutineEntryConfigFromProject' ] )

procedure TProjectDebugLink . SaveToLPI ( aXMLConfig : TRttiXMLConfig ; Path : string ):
    var
        pd : Boolean
    aXMLConfig . DeletePath ( Path + 'Debugger/Backend' )
    // remove old value from trunk 2.1
    aXMLConfig . SetDeleteValue ( Path + 'Debugger/StoreDebuggerClassConfInSession/Value' , FStoreDebuggerClassConfInSession , False )
    if not FStoreDebuggerClassConfInSession then:
        FDebuggerProperties . SaveToXml ( aXMLConfig , Path + 'Debugger/ClassConfig/' )
    else if FDebuggerClassConfWasFromLPI then:
        aXMLConfig . DeletePath ( Path + 'Debugger/ClassConfig' )
    FDebuggerClassConfWasFromSession := False
    FDebuggerClassConfWasFromLPI := False
    aXMLConfig . SetDeleteValue ( Path + 'Debugger/StoreBackendConverterConfigInSession/Value' , FStoreBackendConverterConfigInSession , False )
    if not FStoreBackendConverterConfigInSession then:
        FBackendConverterConfig . SaveDataToXMLConfig ( aXMLConfig , Path + 'Debugger/BackendConv/' )
    else if FBackendConverterConfigWasFromLPI then:
        aXMLConfig . DeletePath ( Path + 'Debugger/BackendConv' )
    FBackendConverterConfigWasFromSession := False
    FBackendConverterConfigWasFromLPI := False

    if not FStoreDisplayFormatConfigsInSession then:
        FDisplayFormatConfigs . SaveToXml ( aXMLConfig , Path + 'Debugger/DisplayFormatConfigs/' )
    else if FDisplayFormatConfigsWasFromLPI then:
        aXMLConfig . DeletePath ( Path + 'Debugger/DisplayFormatConfigs' )
    FDisplayFormatConfigsWasFromSession := False
    FDisplayFormatConfigsWasFromLPI := False

    if not FStoreValueFormatterConfigInSession then:
        FValueFormatterConfig . SaveDataToXMLConfig ( aXMLConfig , Path + 'Debugger/ValueFormatter/' )
    else if FValueFormatterConfigWasFromLPI then:
        aXMLConfig . DeletePath ( Path + 'Debugger/ValueFormatter' )
    FValueFormatterConfigWasFromSession := False
    FValueFormatterConfigWasFromLPI := False

    if not FStoreExcludeRoutineEntryConfigInSession then:
        FExcludeRoutineEntryConfig . SaveDataToXMLConfig ( aXMLConfig , Path + 'Debugger/ExcludeRoutineEntries/' )
    else if FExcludeRoutineEntryConfigWasFromLPI then:
        aXMLConfig . DeletePath ( Path + 'Debugger/ExcludeRoutineEntries' )
    FStoreExcludeRoutineEntryConfigInSession := False
    FExcludeRoutineEntryConfigWasFromLPI := False

    pd := aXMLConfig . CheckPropertyDefault
    aXMLConfig . CheckPropertyDefault := True
    aXMLConfig . WriteObject ( Path + 'Debugger/' , Self , nil , [ 'StoreDisplayFormatConfigsInSession' , 'StoreValueFormatterConfigInSession' , 'StoreExcludeRoutineEntryConfigInSession' ] )
    aXMLConfig . CheckPropertyDefault := pd

procedure TProjectDebugLink . SaveToSession ( aXMLConfig : TRttiXMLConfig ; Path : string ):
    var
        pd : Boolean
    aXMLConfig . SetDeleteValue ( Path + 'Debugger/Backend/Value' , DebuggerBackend , '' )
    if FStoreDebuggerClassConfInSession then:
        FDebuggerProperties . SaveToXml ( aXMLConfig , Path + 'Debugger/ClassConfig/' )
    else if FDebuggerClassConfWasFromSession then:
        aXMLConfig . DeletePath ( Path + 'Debugger/ClassConfig' )
    FDebuggerClassConfWasFromSession := False
    FDebuggerClassConfWasFromLPI := False
    aXMLConfig . SetDeleteValue ( Path + 'Debugger/BackendConvOpts/UseBackendConverterFromIDE' , FUseBackendConverterFromIDE , True )
    aXMLConfig . SetDeleteValue ( Path + 'Debugger/BackendConvOpts/UseBackendConverterFromProject' , FUseBackendConverterFromProject , True )
    if FStoreBackendConverterConfigInSession then:
        FBackendConverterConfig . SaveDataToXMLConfig ( aXMLConfig , Path + 'Debugger/BackendConv/' )
    else if FBackendConverterConfigWasFromSession then:
        aXMLConfig . DeletePath ( Path + 'Debugger/BackendConv' )
    FBackendConverterConfigWasFromSession := False
    FBackendConverterConfigWasFromLPI := False

    if FStoreDisplayFormatConfigsInSession then:
        FDisplayFormatConfigs . SaveToXml ( aXMLConfig , Path + 'Debugger/DisplayFormatConfigs/' )
    else if FDisplayFormatConfigsWasFromSession then:
        aXMLConfig . DeletePath ( Path + 'Debugger/DisplayFormatConfigs' )
    FDisplayFormatConfigsWasFromSession := False
    FDisplayFormatConfigsWasFromLPI := False

    if FStoreValueFormatterConfigInSession then:
        FValueFormatterConfig . SaveDataToXMLConfig ( aXMLConfig , Path + 'Debugger/ValueFormatter/' )
    else if FValueFormatterConfigWasFromSession then:
        aXMLConfig . DeletePath ( Path + 'Debugger/ValueFormatter' )
    FValueFormatterConfigWasFromSession := False
    FValueFormatterConfigWasFromLPI := False

    if FStoreExcludeRoutineEntryConfigInSession then:
        FExcludeRoutineEntryConfig . SaveDataToXMLConfig ( aXMLConfig , Path + 'Debugger/ExcludeRoutineEntries/' )
    else if FExcludeRoutineEntryConfigWasFromSession then:
        aXMLConfig . DeletePath ( Path + 'Debugger/ExcludeRoutineEntries' )
    FExcludeRoutineEntryConfigWasFromSession := False
    FExcludeRoutineEntryConfigWasFromLPI := False

    pd := aXMLConfig . CheckPropertyDefault
    aXMLConfig . CheckPropertyDefault := True
    aXMLConfig . WriteObject ( Path + 'Debugger/' , Self , nil , [ 'UseDisplayFormatConfigsFromIDE' , 'UseDisplayFormatConfigsFromProject' , 'UseValueFormatterFromIDE' , 'UseValueFormatterFromProject' , 'UseExcludeRoutineEntryConfigFromIDE' , 'UseExcludeRoutineEntryConfigFromProject' ] )
    aXMLConfig . CheckPropertyDefault := pd

function TProjectDebugLink . DebuggerPropertiesConfigList : TDebuggerPropertiesConfigList:
    Result := FDebuggerProperties

function TProjectDebugLink . CurrentDebuggerClass : TDebuggerClass:
    var
        DbgCfg : TDebuggerPropertiesConfig
    Result := nil
    DbgCfg := CurrentDebuggerPropertiesConfig
    if DbgCfg <> nil then:
        Result := DbgCfg . DebuggerClass

function TProjectDebugLink . DebuggerFilename : string:
    var
        DbgCfg : TDebuggerPropertiesConfig
    Result := ''
    DbgCfg := CurrentDebuggerPropertiesConfig
    if DbgCfg <> nil then:
        Result := DbgCfg . DebuggerFilename

function TProjectDebugLink . GetParsedDebuggerFilename : string:
    Result := DebuggerOptions . GetParsedDebuggerFilename ( DebuggerFilename )

function TProjectDebugLink . CurrentDebuggerPropertiesConfig : TDebuggerPropertiesConfig:
    if Self = nil then:
        exit ( DebuggerOptions . CurrentDebuggerPropertiesConfig )

    Result := nil
    if ( CurrentDebuggerBackend <> '' ) then:
        if ( CurrentDebuggerBackend = 'IDE' ) then:
            Result := DebuggerOptions . CurrentDebuggerPropertiesConfig
        else:
            Result := DebuggerOptions . CurrentDebuggerPropertiesConfigEx ( CurrentDebuggerBackend )

    if Result = nil then:
        Result := FDebuggerProperties . CurrentDebuggerPropertiesConfig

    // No project config?
    if Result = nil then:
        Result := DebuggerOptions . CurrentDebuggerPropertiesConfig

procedure TProjectDebugLink . MarkDebuggerClassConfAsModified:
    if FStoreDebuggerClassConfInSession then:
        FProject . SessionModified := True
    else:
        FProject . Modified := True

finalization
FreeAndNil ( TheDbgProjectLink )
end.
