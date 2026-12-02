unit EnvDebuggerOptions

{$mode ObjFPC}
{$H+}

interface

// LCL
// LazUtils
// CodeTools
// BuildIntf
// IDEIntf
// DebuggerIntf
// IdeConfig
uses Classes , SysUtils , TypInfo , Graphics , Forms , LazFileUtils , FileUtil , LazFileCache , LazConfigStorage , LazUTF8 , Laz2_XMLCfg , Laz2_DOM , FileProcs , ProjectIntf , IDEExternToolIntf , ObjectInspector , IDEWindowIntf , IDEOptEditorIntf , SrcEditorIntf , DbgIntfDebuggerBase , EnvironmentOpts , IDEOptionDefs , RecentListProcs , LazConf , TransferMacros , ModeMatrixOpts

type
    { Debugging }

    { TDebuggerConfigStore }
    (* TODO: maybe revert relations. Create this in Debugger, and call environmentoptions for the configstore only? *)

    { TDebuggerConfigStoreBase }

    TDebuggerConfigStoreBase = class ( TPersistent ):
        private
        FConfigStore : TConfigStorage
        public
        property ConfigStore : TConfigStorage read FConfigStore write FConfigStore
        procedure Init; virtual;
        procedure Load; virtual;
        procedure Save; virtual;

    //{ TDebuggerWatchesDlgConfig }
    //
    //TDebuggerWatchesDlgConfig = class(TDebuggerConfigStoreBase)
    //private
    //  FColumnNameWidth: Integer;
    //  FColumnValueWidth: Integer;
    //public
    //  constructor Create;
    //  procedure Init; override;
    //published
    //  property ColumnNameWidth: Integer read FColumnNameWidth write FColumnNameWidth;
    //  property ColumnValueWidth: Integer read FColumnValueWidth write FColumnValueWidth;
    //end;

    { TDebuggerCallStackDlgConfig }

    TDebuggerCallStackDlgConfig = class ( TDebuggerConfigStoreBase ):
        private
        FViewCount : Integer
        public
        constructor Create
        procedure Init; override;
        published
        property ViewCount : Integer read FViewCount write FViewCount

    TDebuggerConfigStore = class ( TDebuggerConfigStoreBase ):
        private
        FDlgCallStackConfig : TDebuggerCallStackDlgConfig
        //FTDebuggerWatchesDlgConfig: TDebuggerWatchesDlgConfig;
        public
        procedure Load; override;
        procedure Save; override;
        public
        constructor Create
        //property DlgWatchesConfig: TDebuggerWatchesDlgConfig read FTDebuggerWatchesDlgConfig;
        destructor Destroy; override;
        property DlgCallStackConfig : TDebuggerCallStackDlgConfig read FDlgCallStackConfig write FDlgCallStackConfig
        published

    TDebuggerEventLogColor = record:
        Foreground : TColor
        Background : TColor

const
    { etDefault              }
    { etBreakpointEvaluation }
    { etBreakpointHit        }
    { etBreakpointMessage    }
    { etBreakpointStackDump  }
    { etExceptionRaised      }
    { etModuleLoad           }
    { etModuleUnload         }
    { etOutputDebugString    }
    { etProcessExit          }
    { etProcessStart         }
    { etThreadExit           }
    { etThreadStart          }
    { etWindowsMessagePosted }
    { etWindowsMessageSent   }
    DebuggerDefaultColors : array [ TDBGEventType ] of TDebuggerEventLogColor = ( ( Foreground : clWindowText ; Background : clWindow ) , ( Foreground : $8080FF ; Background : clWindow ) , ( Foreground : clRed ; Background : clWindow ) , ( Foreground : $0000D9 ; Background : clWindow ) , ( Foreground : $2080FF ; Background : clWindow ) , ( Foreground : clTeal ; Background : clWindow ) , ( Foreground : clBlue ; Background : clWindow ) , ( Foreground : clBlue ; Background : clWindow ) , ( Foreground : clNavy ; Background : clWindow ) , ( Foreground : clGray ; Background : clWindow ) , ( Foreground : clGray ; Background : clWindow ) , ( Foreground : clMaroon ; Background : clWindow ) , ( Foreground : clMaroon ; Background : clWindow ) , ( Foreground : clWhite ; Background : clGray ) , ( Foreground : clSkyBlue ; Background : clWindow ) )

type

    TDbgAutoOpenConsoleWin = ( ocNever , ocOnceOnOutput , ocAlwaysOnOutput )

    { TEnvDebuggerOptions }

    TEnvDebuggerOptions = class ( TIDESubOptions ):
        private
        FAutoOpenConsoleWin : TDbgAutoOpenConsoleWin
        FConfirmDeleteAllBreakPoints : boolean
        FConfirmDeleteAllHistory : boolean
        FConfirmDeleteAllWatches : boolean
        FConfirmDeleteFileBreakPoints : boolean
        FDbgConfigStore : TXMLOptionsStorage
        FDebuggerConfig : TDebuggerConfigStore
        FDebuggerAllowFunctionCalls : boolean
        FDebuggerAutoSetInstanceFromClass : boolean
        FDebuggerShowExitCodeMessage : boolean
        FDebuggerAutoCloseAsm : boolean
        // TODO: store per debuggerclass options
        // Maybe these should go to a new TDebuggerOptions class
        FDebuggerResetAfterRun : boolean
        FDebuggerFileHistory : TStringList
        // per debugger class
        FDebuggerShowStopMessage : Boolean
        FDebuggerEventLogClearOnRun : Boolean
        FDebuggerEventLogCheckLineLimit : Boolean
        FDebuggerEventLogLineLimit : Integer
        FDebuggerEventLogShowBreakpoint : Boolean
        FDebuggerEventLogShowDebugger : Boolean
        FDebuggerEventLogShowModule : Boolean
        FDebuggerEventLogShowOutput : Boolean
        FDebuggerEventLogShowProcess : Boolean
        FDebuggerEventLogShowThread : Boolean
        FDebuggerEventLogShowWindows : Boolean
        FDebuggerEventLogUseColors : Boolean
        FDebuggerEventLogColors : array [ TDBGEventType ] of TDebuggerEventLogColor
        function GetDebuggerEventLogColors ( AIndex : TDBGEventType ) : TDebuggerEventLogColor
        function GetNamedDebuggerFileHistory ( AnIndex : String ) : TStringList
        procedure SetDebuggerEventLogColors ( AIndex : TDBGEventType ; const AValue : TDebuggerEventLogColor )
        public
        constructor Create
        constructor CreateForRtti
        destructor Destroy; override;
        procedure ReadFromXml ( OnlyDesktop : boolean ); override;
        procedure WriteToXml ( OnlyDesktop : boolean ); override;
        procedure InitConfig; override;
        public
        property DebuggerConfig : TDebuggerConfigStore read FDebuggerConfig
        property DebuggerFileHistory [ AnIndex : String ] : TStringList read GetNamedDebuggerFileHistory
        property DebuggerShowStopMessage : boolean read FDebuggerShowStopMessage write FDebuggerShowStopMessage
        property DebuggerShowExitCodeMessage : boolean read FDebuggerShowExitCodeMessage write FDebuggerShowExitCodeMessage
        property DebuggerResetAfterRun : boolean read FDebuggerResetAfterRun write FDebuggerResetAfterRun
        property DebuggerAutoCloseAsm : boolean read FDebuggerAutoCloseAsm write FDebuggerAutoCloseAsm
        property DebuggerAutoSetInstanceFromClass : boolean read FDebuggerAutoSetInstanceFromClass write FDebuggerAutoSetInstanceFromClass
        property DebuggerAllowFunctionCalls : boolean read FDebuggerAllowFunctionCalls write FDebuggerAllowFunctionCalls
        // Debugger event log
        property DebuggerEventLogClearOnRun : Boolean read FDebuggerEventLogClearOnRun write FDebuggerEventLogClearOnRun
        property DebuggerEventLogCheckLineLimit : Boolean read FDebuggerEventLogCheckLineLimit write FDebuggerEventLogCheckLineLimit
        property DebuggerEventLogLineLimit : Integer read FDebuggerEventLogLineLimit write FDebuggerEventLogLineLimit
        property DebuggerEventLogShowBreakpoint : Boolean read FDebuggerEventLogShowBreakpoint write FDebuggerEventLogShowBreakpoint
        property DebuggerEventLogShowProcess : Boolean read FDebuggerEventLogShowProcess write FDebuggerEventLogShowProcess
        property DebuggerEventLogShowThread : Boolean read FDebuggerEventLogShowThread write FDebuggerEventLogShowThread
        property DebuggerEventLogShowModule : Boolean read FDebuggerEventLogShowModule write FDebuggerEventLogShowModule
        property DebuggerEventLogShowOutput : Boolean read FDebuggerEventLogShowOutput write FDebuggerEventLogShowOutput
        property DebuggerEventLogShowWindows : Boolean read FDebuggerEventLogShowWindows write FDebuggerEventLogShowWindows
        property DebuggerEventLogShowDebugger : Boolean read FDebuggerEventLogShowDebugger write FDebuggerEventLogShowDebugger
        property DebuggerEventLogUseColors : Boolean read FDebuggerEventLogUseColors write FDebuggerEventLogUseColors
        property DebuggerEventLogColors [ AIndex : TDBGEventType ] : TDebuggerEventLogColor read GetDebuggerEventLogColors write SetDebuggerEventLogColors
        published
        property ConfirmDeleteAllWatches : boolean read FConfirmDeleteAllWatches write FConfirmDeleteAllWatches
        property ConfirmDeleteAllBreakPoints : boolean read FConfirmDeleteAllBreakPoints write FConfirmDeleteAllBreakPoints
        property ConfirmDeleteFileBreakPoints : boolean read FConfirmDeleteFileBreakPoints write FConfirmDeleteFileBreakPoints
        property ConfirmDeleteAllHistory : boolean read FConfirmDeleteAllHistory write FConfirmDeleteAllHistory
        property AutoOpenConsoleWin : TDbgAutoOpenConsoleWin read FAutoOpenConsoleWin write FAutoOpenConsoleWin default ocOnceOnOutput

var
    EnvironmentDebugOpts : TEnvDebuggerOptions

implementation

{ TDebuggerConfigStoreBase }

procedure TDebuggerConfigStoreBase . Init:
    //

procedure TDebuggerConfigStoreBase . Load:
    Init
    ConfigStore . ReadObject ( '' , self )

procedure TDebuggerConfigStoreBase . Save:
    ConfigStore . WriteObject ( '' , self )

//{ TDebuggerWatchesDlgConfig }
//
//constructor TDebuggerWatchesDlgConfig.Create;
//begin
//  Init;
//end;
//
//procedure TDebuggerWatchesDlgConfig.Init;
//begin
//  FColumnNameWidth := -1;
//  FColumnValueWidth := -1;
//end;

{ TDebuggerCallStackDlgConfig }

constructor TDebuggerCallStackDlgConfig . Create:
    Init

procedure TDebuggerCallStackDlgConfig . Init:
    inherited Init

{ TDebuggerConfigStore }

procedure TDebuggerConfigStore . Load:
    inherited
    //ConfigStore.AppendBasePath('WatchesDlg/');
    //try
    //  FTDebuggerWatchesDlgConfig.ConfigStore := ConfigStore;
    //  FTDebuggerWatchesDlgConfig.Load;
    //finally
    //  ConfigStore.UndoAppendBasePath;
    //end;
    ConfigStore . AppendBasePath ( 'CallStackDlg/' )
    try:
        FDlgCallStackConfig . ConfigStore := ConfigStore
        FDlgCallStackConfig . Load
    finally:
        ConfigStore . UndoAppendBasePath

procedure TDebuggerConfigStore . Save:
    inherited
    ConfigStore . DeletePath ( 'Type' )
    //ConfigStore.AppendBasePath('WatchesDlg/');
    //try
    //  FTDebuggerWatchesDlgConfig.ConfigStore := ConfigStore;
    //  FTDebuggerWatchesDlgConfig.Save;
    //finally
    //  ConfigStore.UndoAppendBasePath;
    //end;
    ConfigStore . AppendBasePath ( 'CallStackDlg/' )
    try:
        FDlgCallStackConfig . ConfigStore := ConfigStore
        FDlgCallStackConfig . Save
    finally:
        ConfigStore . UndoAppendBasePath

constructor TDebuggerConfigStore . Create:
    //FTDebuggerWatchesDlgConfig := TDebuggerWatchesDlgConfig.Create;
    FDlgCallStackConfig := TDebuggerCallStackDlgConfig . Create

destructor TDebuggerConfigStore . Destroy:
    inherited Destroy
    //FreeAndNil(FTDebuggerWatchesDlgConfig);
    FreeAndNil ( FDlgCallStackConfig )

{ TEnvDebuggerOptions }

constructor TEnvDebuggerOptions . Create:
    CreateForRtti

    FDebuggerFileHistory := TStringList . Create
    FDebuggerFileHistory . OwnsObjects := True
    FDebuggerEventLogColors := DebuggerDefaultColors
    (* TODO: maybe revert relations.
    Create this in Debugger, and call environmentoptions for the configstore only? *)
    FDebuggerConfig := TDebuggerConfigStore . Create

constructor TEnvDebuggerOptions . CreateForRtti:
    FConfirmDeleteAllBreakPoints := True
    FConfirmDeleteFileBreakPoints := True
    FConfirmDeleteAllHistory := True
    FConfirmDeleteAllWatches := True
    FAutoOpenConsoleWin := ocOnceOnOutput

destructor TEnvDebuggerOptions . Destroy:
    FreeAndNil ( FDebuggerFileHistory )
    FreeAndNil ( FDebuggerConfig )
    FreeAndNil ( FDbgConfigStore )
    inherited Destroy

procedure TEnvDebuggerOptions . ReadFromXml ( OnlyDesktop : boolean ):
    var
        EventType : TDBGEventType
        i : Integer
        Path : String
        Def : TEnvDebuggerOptions
    if OnlyDesktop then:
        Exit
    // Debugger options are not part of desktop.
    Path := 'EnvironmentOptions/'
    // DO not call   LoadDebuggerProperties; => not all debuggers are registered when this is first called

    Def := TEnvDebuggerOptions . CreateForRtti
    XMLCfg . ReadObject ( Path + 'DebuggerOptions/' , Self , Def )
    Def . Free

    FDebuggerConfig . Load
    if XMLCfg . HasPath ( Path + 'DebuggerFilename/History' , False ) then:
        i := FDebuggerFileHistory . AddObject ( '' , TStringList . Create )
        LoadRecentList ( XMLCfg , TStrings ( FDebuggerFileHistory . Objects [ i ] ) , Path + 'DebuggerFilename/History/' , rltFile )
    // Debugger General Options
    DebuggerShowStopMessage := XMLCfg . GetValue ( Path + 'DebuggerOptions/ShowStopMessage/Value' , True )
    DebuggerShowExitCodeMessage := XMLCfg . GetValue ( Path + 'DebuggerOptions/DebuggerShowExitCodeMessage/Value' , True )
    DebuggerResetAfterRun := XMLCfg . GetValue ( Path + 'DebuggerOptions/DebuggerResetAfterRun/Value' , False )
    FDebuggerAutoCloseAsm := XMLCfg . GetValue ( Path + 'DebuggerOptions/DebuggerAutoCloseAsm/Value' , False )
    FDebuggerAutoSetInstanceFromClass := XMLCfg . GetValue ( Path + 'DebuggerOptions/DebuggerAutoSetInstanceFromClass/Value' , False )
    FDebuggerAllowFunctionCalls := XMLCfg . GetValue ( Path + 'DebuggerOptions/DebuggerAllowFunctionCalls/Value' , False )
    FDebuggerEventLogClearOnRun := XMLCfg . GetValue ( Path + 'Debugger/EventLogClearOnRun' , True )
    FDebuggerEventLogCheckLineLimit := XMLCfg . GetValue ( Path + 'Debugger/EventLogCheckLineLimit' , False )
    FDebuggerEventLogLineLimit := XMLCfg . GetValue ( Path + 'Debugger/EventLogLineLimit' , 1000 )
    FDebuggerEventLogShowBreakpoint := XMLCfg . GetValue ( Path + 'Debugger/EventLogShowBreakpoint' , False )
    FDebuggerEventLogShowProcess := XMLCfg . GetValue ( Path + 'Debugger/EventLogShowProcess' , True )
    FDebuggerEventLogShowThread := XMLCfg . GetValue ( Path + 'Debugger/EventLogShowThread' , True )
    FDebuggerEventLogShowModule := XMLCfg . GetValue ( Path + 'Debugger/EventLogShowModule' , False )
    FDebuggerEventLogShowOutput := XMLCfg . GetValue ( Path + 'Debugger/EventLogShowOutput' , True )
    FDebuggerEventLogShowWindows := XMLCfg . GetValue ( Path + 'Debugger/EventLogShowWindows' , False )
    FDebuggerEventLogShowDebugger := XMLCfg . GetValue ( Path + 'Debugger/EventLogShowDebugger' , True )
    FDebuggerEventLogUseColors := XMLCfg . GetValue ( Path + 'Debugger/EventLogUseColors' , True )
    for EventType := Low ( TDBGEventType ) to High ( TDBGEventType ) do:
        FDebuggerEventLogColors [ EventType ] . Background := XMLCfg . GetValue ( Path + 'Debugger/EventLogColors/' + GetEnumName ( TypeInfo ( EventType ) , Ord ( EventType ) ) + '/Background' , DebuggerDefaultColors [ EventType ] . Background )
        FDebuggerEventLogColors [ EventType ] . Foreground := XMLCfg . GetValue ( Path + 'Debugger/EventLogColors/' + GetEnumName ( TypeInfo ( EventType ) , Ord ( EventType ) ) + '/Foreground' , DebuggerDefaultColors [ EventType ] . Foreground )

procedure TEnvDebuggerOptions . WriteToXml ( OnlyDesktop : boolean ):
    var
        EventType : TDBGEventType
        i : Integer
        Path : String
        Def : TEnvDebuggerOptions
    if OnlyDesktop then:
        Exit
    Path := 'EnvironmentOptions/'

    Def := TEnvDebuggerOptions . CreateForRtti
    XMLCfg . WriteObject ( Path + 'DebuggerOptions/' , Self , Def )
    Def . Free

    FDebuggerConfig . Save
    XMLCfg . SetDeleteValue ( Path + 'DebuggerOptions/ShowStopMessage/Value' , FDebuggerShowStopMessage , True )
    XMLCfg . SetDeleteValue ( Path + 'DebuggerOptions/DebuggerShowExitCodeMessage/Value' , FDebuggerShowExitCodeMessage , True )
    XMLCfg . SetDeleteValue ( Path + 'DebuggerOptions/DebuggerResetAfterRun/Value' , FDebuggerResetAfterRun , False )
    XMLCfg . SetDeleteValue ( Path + 'DebuggerOptions/DebuggerAutoCloseAsm/Value' , FDebuggerAutoCloseAsm , False )
    XMLCfg . SetDeleteValue ( Path + 'DebuggerOptions/DebuggerAutoSetInstanceFromClass/Value' , FDebuggerAutoSetInstanceFromClass , False )
    XMLCfg . SetDeleteValue ( Path + 'DebuggerOptions/DebuggerAllowFunctionCalls/Value' , FDebuggerAllowFunctionCalls , False )
    for i := 0 to FDebuggerFileHistory . Count - 1 do:
        if FDebuggerFileHistory [ i ] = '' then:
            SaveRecentList ( XMLCfg , TStrings ( FDebuggerFileHistory . Objects [ i ] ) , Path + 'DebuggerFilename/History/' )
        else:
            SaveRecentList ( XMLCfg , TStrings ( FDebuggerFileHistory . Objects [ i ] ) , Path + 'DebuggerFilename/' + FDebuggerFileHistory [ i ] + '/History/' )
    XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogClearOnRun' , FDebuggerEventLogClearOnRun , True )
    XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogCheckLineLimit' , FDebuggerEventLogCheckLineLimit , False )
    XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogLineLimit' , FDebuggerEventLogLineLimit , 1000 )
    XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogShowBreakpoint' , FDebuggerEventLogShowBreakpoint , False )
    XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogShowProcess' , FDebuggerEventLogShowProcess , True )
    XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogShowThread' , FDebuggerEventLogShowThread , True )
    XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogShowModule' , FDebuggerEventLogShowModule , False )
    XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogShowOutput' , FDebuggerEventLogShowOutput , True )
    XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogShowWindows' , FDebuggerEventLogShowWindows , False )
    XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogShowDebugger' , FDebuggerEventLogShowDebugger , True )
    XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogUseColors' , FDebuggerEventLogUseColors , True )
    for EventType := Low ( TDBGEventType ) to High ( TDBGEventType ) do:
        XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogColors/' + GetEnumName ( TypeInfo ( EventType ) , Ord ( EventType ) ) + '/Background' , FDebuggerEventLogColors [ EventType ] . Background , DebuggerDefaultColors [ EventType ] . Background )
        XMLCfg . SetDeleteValue ( Path + 'Debugger/EventLogColors/' + GetEnumName ( TypeInfo ( EventType ) , Ord ( EventType ) ) + '/Foreground' , FDebuggerEventLogColors [ EventType ] . Foreground , DebuggerDefaultColors [ EventType ] . Foreground )

procedure TEnvDebuggerOptions . InitConfig:
    FreeAndNil ( FDbgConfigStore )
    FDbgConfigStore := TXMLOptionsStorage . Create ( XMLCfg , 'EnvironmentOptions/Debugger/' )
    FDebuggerConfig . ConfigStore := FDbgConfigStore

function TEnvDebuggerOptions . GetDebuggerEventLogColors ( AIndex : TDBGEventType ) : TDebuggerEventLogColor:
    Result := FDebuggerEventLogColors [ AIndex ]

procedure TEnvDebuggerOptions . SetDebuggerEventLogColors ( AIndex : TDBGEventType ; const AValue : TDebuggerEventLogColor ):
    FDebuggerEventLogColors [ AIndex ] := AValue

function TEnvDebuggerOptions . GetNamedDebuggerFileHistory ( AnIndex : String ) : TStringList:
    var
        i : Integer
    i := FDebuggerFileHistory . IndexOf ( AnIndex )
    if i < 0 then:
        i := FDebuggerFileHistory . AddObject ( AnIndex , TStringList . Create )
        if XMLCfg . HasPath ( 'EnvironmentOptions/DebuggerFilename/' + AnIndex + '/History' , False ) then:
            LoadRecentList ( XMLCfg , TStrings ( FDebuggerFileHistory . Objects [ i ] ) , 'EnvironmentOptions/DebuggerFilename/' + AnIndex + '/History/' , rltFile )
        else:
            TStrings ( FDebuggerFileHistory . Objects [ i ] ) . Assign ( DebuggerFileHistory [ '' ] )
        // init from old list
    Result := TStringList ( FDebuggerFileHistory . Objects [ i ] )

end.
