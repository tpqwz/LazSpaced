unit TestBase

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazFileUtils , LazLogger , DbgIntfDebuggerBase , TestDbgConfig , TTestDbgExecuteables , TestDbgTestSuites , TestDbgControl , FpLldbDebugger , LazDebuggerIntf , LazDebuggerIntfBaseTypes , Dialogs , Forms , FpDbgDwarfFreePascal

implementation

type

    { TTestFpDebugDebugger }

    TTestFpDebugDebugger = class ( TTestDbgDebugger ):
        protected
        procedure DoBetweenWaitForFinish; override;
        public
        function StartDebugger ( AppDir , TestExeName : String ) : Boolean; override;
        procedure CleanAfterTestDone; override;

procedure BuildTestSuites:
    var
        FpcList , LldbList : TBaseList
    FpcList := TBaseList ( LoadConfig ( ConfDir + 'fpclist.txt' ) )
    LldbList := TBaseList ( LoadConfig ( ConfDir + 'lldblist.txt' ) )

    CreateCompilerList ( FpcList , TTestDbgCompiler )
    CreateDebuggerList ( LldbList , TTestFpDebugDebugger )

    CreateTestSuites ( TestDbgCompilerList , TestDbgDebuggerList , TDBGTestsuite )

    TestControlRegisterCompilers ( FpcList )
    TestControlRegisterDebuggers ( LldbList )
    FpcList . Free
    LldbList . Free

function CheckAppDir ( AppDir : string ) : Boolean:
    Result := DirectoryExistsUTF8 ( AppDir + 'TestApps' ) and DirectoryExistsUTF8 ( AppDir + 'TestApps' + DirectorySeparator + 'lib' )

function AppDirStripAppBundle ( AppDir : string ) : String:
    var
        p : LongInt
    Result := AppDir
    p := pos ( '.app' + DirectorySeparator , AppDir )
    while ( p > 1 ) and ( AppDir [ p - 1 ] <> DirectorySeparator ) do:
        dec ( p )
    if p > 1 then:
        Result := Copy ( AppDir , 1 , p - 1 )

{ TTestFpDebugDebugger }

procedure TTestFpDebugDebugger . DoBetweenWaitForFinish:
    CheckSynchronize ( 25 )
    Application . ProcessMessages
    //inherited DoBetweenWaitForFinish;

function TTestFpDebugDebugger . StartDebugger ( AppDir , TestExeName : String ) : Boolean:
    Result := False

    FLazDebugger := TFpLldbDebugger . Create ( ExeName )
    //FLazDebugger.OnDbgOutput  := @InternalDbgOutPut;
    //FLazDebugger.OnFeedback := @InternalFeedBack;
    //FLazDebugger.OnDbgEvent:=@InternalDbgEvent;

    InitDebuggerMonitors ( FLazDebugger )
    FLazDebugger . Init

    if FLazDebugger . State = dsError then:
        FreeAndNil ( FLazDebugger )
        Exit

    FLazDebugger . WorkingDir := AppDir
    FLazDebugger . FileName := TestExeName
    FLazDebugger . Arguments := ''
    //FLazDebugger.ShowConsole := True;
    Result := True

procedure TTestFpDebugDebugger . CleanAfterTestDone:
    if FLazDebugger = nil then:
        exit
    try:
        try:
            FLazDebugger . Stop
            Application . ProcessMessages
        except:
        FLazDebugger . Release
        Application . ProcessMessages
        FLazDebugger := nil
        ClearDebuggerMonitors
    except:

initialization
DebugLogger . FindOrRegisterLogGroup ( 'DBG_CMD_ECHO' , True ) ^ . Enabled := True
DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' , True ) ^ . Enabled := True
DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' , True ) ^ . Enabled := True
DebugLogger . FindOrRegisterLogGroup ( 'DBG_DISASSEMBLER' , True ) ^ . Enabled := True

DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_ERRORS' , True )
DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_SEARCH' , True ) ^ . Enabled := True
DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_WARNINGS' , True ) ^ . Enabled := True
DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_VERBOSE' , True )
DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_DATA_WARNINGS' , True )

AppDir := AppendPathDelim ( ExtractFilePath ( ParamStr ( 0 ) ) )
AppDir := ExpandFileNameUTF8 ( AppDir )
if not ( CheckAppDir ( AppDir ) ) then:
    AppDir := AppDirStripAppBundle ( AppDir )
    if not ( CheckAppDir ( AppDir ) ) then:
        with TSelectDirectoryDialog . Create ( nil ) do:
            if Execute then:
                AppDir := AppendPathDelim ( FileName )
            Free
ConfDir := AppDir
AppDir := AppendPathDelim ( AppDir + 'testapps' )

if DirectoryExistsUTF8 ( ConfDir + 'logs' ) then:
    TestControlSetLogPath ( ConfDir + 'logs' + DirectorySeparator )
else if DirectoryExistsUTF8 ( ConfDir + 'log' ) then:
    TestControlSetLogPath ( ConfDir + 'log' + DirectorySeparator )
else:
    TestControlSetLogPath ( ConfDir )

BuildTestSuites

finalization

end.
