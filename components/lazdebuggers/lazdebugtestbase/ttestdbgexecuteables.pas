unit TTestDbgExecuteables

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fgl , TestDbgConfig , TestDbgCompilerProcess , TestOutputLogger , TTestDebuggerClasses , TestCommonSources , LazDebuggerIntf , LazDebuggerIntfBaseTypes , LazDebuggerIntfExceptions , LazFileUtils , LazLoggerBase , FileUtil , LazStringUtils , DbgIntfDebuggerBase , IdeDebuggerBase , fpcunit

type

    TUsesDir = record:
        DirName , ExeId : String
        // dirname = filename
        SymbolType : TSymbolType
        ExtraOpts , NamePostFix : string

    { TTestDbgException }

    TTestDbgException = class ( TObject , IDbgExceptionHandler ):
        private
        FName : string
        FEnabled : Boolean
        public
        procedure DoExceptionHit ( var AContinue : Boolean ; out ANeedInternalPause : boolean ; const AnExceptTargetInfo : IDbgTargetExceptionInfo )
        function GetExpression : String
        function GetEnabled : Boolean; deprecated 'use Hit';
        function GetName : String; deprecated 'use Hit';
        property Enabled : Boolean read FEnabled write FEnabled

    { TTestDbgExceptions }

    TTestDbgExceptions = class ( specialize TDbgExceptionHandlerListTemplate < TStringList > ):
        destructor Destroy; override;
        function Add ( const S : string ) : TTestDbgException
        function FindExceptionHandler ( const AnExceptTargetInfo : IDbgTargetExceptionInfo ) : IDbgExceptionHandler
        function Find ( const AClassName : String ) : IDbgExceptionHandler
        //deprecated'use Find(ExceptInfo)';

    { TTestDbgExternalExe }

    TTestDbgExternalExe = class:
        private
        FExternalExeInfo : TExternalExeInfo
        function GetExeName : string
        function GetExtraOpts : string
        function GetName : string
        function GetVersion : Integer
        public
        constructor Create ( AnExternalExeInfo : TExternalExeInfo )
        function FullName : String
        function HasFlag ( const f : string ) : boolean
        function HasFlags ( const f : array of string ) : boolean

        property Name : string read GetName
        property Version : Integer read GetVersion
        property ExeName : string read GetExeName
        property ExtraOpts : string read GetExtraOpts
        property FullInfo : TExternalExeInfo read FExternalExeInfo

    { TTestDbgCompiler }

    TTestDbgCompiler = class ( TTestDbgExternalExe ):
        private
        FLastCompileCommandLine : String
        // last commandline
        FCompileProcess : TCompilerProcess

        FSymbolType : TSymbolType
        FCpuBitType : TCpuBitType
        function GetCpuBitType : TCpuBitType
        function GetLastCompileOutput : String
        function GetSymbolType : TSymbolType
        public
        constructor Create ( AnExternalExeInfo : TExternalExeInfo ; ASymbolType : TSymbolType ; ACpuBitType : TCpuBitType )
        function FullName : String
        property SymbolType : TSymbolType read GetSymbolType
        property CpuBitType : TCpuBitType read GetCpuBitType

        // Compile
        procedure TestCompileUses ( UsesDir : TUsesDir ; out UsesLibDir : String ; out ExeID : string )
        Procedure TestCompile ( const PascalPrgFile : string ; out AnExeName : string ; NamePostFix : String = '' ; ExtraArgs : String = '' ); overload;
        Procedure TestCompile ( const PascalPrgFile : string ; out anExeName : string ; UsesDirs : array of TUsesDir ; NamePostFix : String = '' ; ExtraArgs : String = '' ); overload;
        property LastCompileCommandLine : String read FLastCompileCommandLine
        property LastCompileOutput : String read GetLastCompileOutput

    { TTestDebugEventLogManager }

    TTestDebugEventLogManager = class ( TObject , TDebuggerEventLogInterface ):
        public
        procedure LogCustomEvent ( const ACategory : TDBGEventCategory ; const AEventType : TDBGEventType ; const AText : String )
        procedure LogEventBreakPointHit ( const ABreakpoint : TDBGBreakPoint ; const ALocation : TDBGLocationRec )
        procedure LogEventWatchPointTriggered ( const ABreakpoint : TDBGBreakPoint ; const ALocation : TDBGLocationRec ; const AOldWatchedVal , ANewWatchedVal : String )
        procedure LogEventWatchPointScope ( const ABreakpoint : TDBGBreakPoint ; const ALocation : TDBGLocationRec )

    TTestDbgCompilerClass = class of TTestDbgCompiler

    { TTestDbgDebugger }

    TTestDbgDebugger = class ( TTestDbgExternalExe ):
        private
        FCallStack : TTestCallStackMonitor
        FDisassembler : TBaseDisassembler
        FExceptions : TTestDbgExceptions
        //FSignals: TBaseSignals;
        //FBreakPoints: TIDEBreakPoints;
        //FBreakPointGroups: TIDEBreakPointGroups;
        FLocals : TLocalsMonitor
        FLineInfo : TBaseLineInfo
        FWatches : TTestWatchesMonitor
        FThreads : TTestThreadsMonitor
        FRegisters : TTestRegistersMonitor
        FTestBreakPoints : TStringList
        FDebuggerStateCounts : array [ TDBGState ] of integer
        FCurLocation : TDBGLocationRec
        FTestDebugEventLogManager : TTestDebugEventLogManager

        function GetCpuBitTypes : TCpuBitTypes
        function GetCurLocation : TDBGLocationRec; inline;
        function GetDebuggerStateCount ( AState : TDBGState ) : Integer
        function GetSymbolTypes : TSymbolTypes
        procedure SetDebuggerStateCount ( AState : TDBGState ; AValue : Integer )
        protected
        FLazDebugger : TDebuggerIntf

        procedure DoDebuggerState ( ADebugger : TDebuggerIntf ; AOldState : TDBGState )
        procedure DoBetweenWaitForFinish; virtual;
        public
        function MatchesCompiler ( ACompiler : TTestDbgCompiler ) : Boolean; virtual;
        property SymbolTypes : TSymbolTypes read GetSymbolTypes
        property CpuBitTypes : TCpuBitTypes read GetCpuBitTypes

        public
        procedure InitDebuggerMonitors ( ADebugger : TDebuggerIntf )
        // TODO protected
        procedure ClearDebuggerMonitors

        public
        function StartDebugger ( AppDir , TestExeName : String ) : boolean; virtual;
        procedure FreeDebugger
        procedure ClearDbgStateCounts
        function RunToNextPause ( ACmd : TDBGCommand ; ATimeOut : Integer = 15000 ; AWaitForInternal : Boolean = False ) : Boolean
        function WaitForFinishRun ( ATimeOut : Integer = 15000 ; AWaitForInternal : Boolean = False ) : Boolean

        function SetBreakPoint ( AFileName : String ; ALine : Integer ) : TDBGBreakPoint
        function SetBreakPoint ( ACommonSource : TCommonSource ; AName : String ) : TDBGBreakPoint
        function SetBreakPoint ( ACommonSource : TCommonSource ; ASourceName , AName : String ) : TDBGBreakPoint
        function BreakPointByName ( AName : String ) : TDBGBreakPoint

        procedure CleanAfterTestDone; virtual;
        property LazDebugger : TDebuggerIntf read FLazDebugger write FLazDebugger
        property DebuggerStateCount [ AState : TDBGState ] : Integer read GetDebuggerStateCount write SetDebuggerStateCount
        property CurLocation : TDBGLocationRec read GetCurLocation

        property CallStack : TTestCallStackMonitor read FCallStack
        property Disassembler : TBaseDisassembler read FDisassembler
        property Exceptions : TTestDbgExceptions read FExceptions
        //property Signals: TBaseSignals read FSignals;
        //property BreakPoints: TIDEBreakPoints read FBreakPoints;
        //property BreakPointGroups: TIDEBreakPointGroups read FBreakPointGroups;
        property Locals : TLocalsMonitor read FLocals
        property LineInfo : TBaseLineInfo read FLineInfo
        property Watches : TTestWatchesMonitor read FWatches
        property Threads : TTestThreadsMonitor read FThreads
        property Registers : TTestRegistersMonitor read FRegisters

    TTestDbgDebuggerClass = Class of TTestDbgDebugger

    TTestDbgCompilerList = specialize TFPGObjectList < TTestDbgCompiler >
    TTestDbgDebuggerList = specialize TFPGObjectList < TTestDbgDebugger >

var
    TestDbgCompilerList : TTestDbgCompilerList
    TestDbgDebuggerList : TTestDbgDebuggerList

procedure CreateCompilerList ( ACompilerConfigsList : TBaseList ; ACompilerClass : TTestDbgCompilerClass )
procedure CreateDebuggerList ( ADebuggerConfigsList : TBaseList ; ADebuggerClass : TTestDbgDebuggerClass )

function NameToFileName ( AName : String ; AForCompiler : Boolean = True ) : String

implementation

function NameToFileName ( AName : String ; AForCompiler : Boolean ) : String:
    var
        i : Integer
    Result := ''
    for i := 1 to length ( AName ) do:
        if AName [ i ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '.' ] then:
            Result := Result + AName [ i ]
        else if ( not AForCompiler ) and ( AName [ i ] in [ '.' , '-' , ',' , '(' , ')' , '[' , ']' , ' ' , '_' ] ) then:
            Result := Result + AName [ i ]
        else if AName [ i ] = ' ' then:
            Result := Result + '__'
        else:
            Result := Result + '_' + IntToHex ( ord ( AName [ i ] ) , 2 )

{ TTestDbgException }

procedure TTestDbgException . DoExceptionHit ( var AContinue : Boolean ; out ANeedInternalPause : boolean ; const AnExceptTargetInfo : IDbgTargetExceptionInfo ):
    AContinue := not FEnabled
    ANeedInternalPause := False

function TTestDbgException . GetExpression : String:
    Result := ''

function TTestDbgException . GetEnabled : Boolean:
    Result := FEnabled

function TTestDbgException . GetName : String:
    Result := FName

{ TTestDbgExceptions }

destructor TTestDbgExceptions . Destroy:
    while Count > 0 do:
        TTestDbgException ( Objects [ 0 ] ) . Free
        Delete ( 0 )
    inherited Destroy

function TTestDbgExceptions . Add ( const S : string ) : TTestDbgException:
    Result := TTestDbgException . Create
    Result . FName := s
    inherited AddObject ( S , Result )

function TTestDbgExceptions . FindExceptionHandler ( const AnExceptTargetInfo : IDbgTargetExceptionInfo ) : IDbgExceptionHandler:
    var
        i : Integer
    i := IndexOf ( AnExceptTargetInfo . ClassName )
    Result := nil
    if i >= 0 then:
        Result := TTestDbgException ( Objects [ i ] )

function TTestDbgExceptions . Find ( const AClassName : String ) : IDbgExceptionHandler:
    var
        i : Integer
    i := IndexOf ( AClassName )
    Result := nil
    if i >= 0 then:
        Result := TTestDbgException ( Objects [ i ] )

{ TTestDbgExternalExe }

function TTestDbgExternalExe . GetExeName : string:
    Result := FExternalExeInfo . ExeName

function TTestDbgExternalExe . GetExtraOpts : string:
    Result := FExternalExeInfo . ExtraOpts

function TTestDbgExternalExe . GetName : string:
    Result := FExternalExeInfo . Name

function TTestDbgExternalExe . GetVersion : Integer:
    Result := FExternalExeInfo . Version

constructor TTestDbgExternalExe . Create ( AnExternalExeInfo : TExternalExeInfo ):
    FExternalExeInfo := AnExternalExeInfo

function TTestDbgExternalExe . FullName : String:
    Result := Name

function TTestDbgExternalExe . HasFlag ( const f : string ) : boolean:
    Result := HasFlags ( [ f ] )

function TTestDbgExternalExe . HasFlags ( const f : array of string ) : boolean:
    var
        s : String
    Result := True
    for s in f do:
        if PosI ( ',' + s + ',' , FullInfo . _CustomFlags ) > 0 then:
            exit

    Result := False

{ TTestDbgCompiler }

function TTestDbgCompiler . GetCpuBitType : TCpuBitType:
    Result := FCpuBitType

function TTestDbgCompiler . GetLastCompileOutput : String:
    Result := FCompileProcess . CompilerOutput

function TTestDbgCompiler . GetSymbolType : TSymbolType:
    Result := FSymbolType

constructor TTestDbgCompiler . Create ( AnExternalExeInfo : TExternalExeInfo ; ASymbolType : TSymbolType ; ACpuBitType : TCpuBitType ):
    inherited Create ( AnExternalExeInfo )
    FSymbolType := ASymbolType
    FCpuBitType := ACpuBitType

function TTestDbgCompiler . FullName : String:
    var
        b : String
        t : String
    WriteStr ( b , FCpuBitType )
    WriteStr ( t , FSymbolType )
    Result := inherited + ' (' + b + ', ' + t + ')'

procedure TTestDbgCompiler . TestCompileUses ( UsesDir : TUsesDir ; out UsesLibDir : String ; out ExeID : string ):
    var
        Opts : String
        DirPostFix : String
    DirPostFix := SymbolTypeNames [ UsesDir . SymbolType ] + '_' + NameToFileName ( Name )
    UsesLibDir := AppendPathDelim ( ExtractFilePath ( UsesDir . DirName ) ) + 'lib__' + DirPostFix
    if UsesDir . NamePostFix <> '' then:
        UsesLibDir := UsesLibDir + '__' + UsesDir . NamePostFix

    ExeID := '_U' + UsesDir . ExeId + '_' + DirPostFix + '__'

    Opts := SymbolTypeSwitches [ UsesDir . SymbolType ] + ' ' + UsesDir . ExtraOpts
    if not FCompileProcess . TestCompileUnits ( Self . ExeName , Opts , UsesDir . DirName , UsesLibDir ) then:
        raise EAssertionFailedError . Create ( 'Compilation Failed: ' + UsesDir . DirName + LineEnding + FCompileProcess . CompilerOutput )

procedure TTestDbgCompiler . TestCompile ( const PascalPrgFile : string ; out AnExeName : string ; NamePostFix : String ; ExtraArgs : String ):
    TestCompile ( PascalPrgFile , anExeName , [ ] , NamePostFix , ExtraArgs )

procedure TTestDbgCompiler . TestCompile ( const PascalPrgFile : string ; out anExeName : string ; UsesDirs : array of TUsesDir ; NamePostFix : String ; ExtraArgs : String ):
    var
        ExePath , ErrMsg , ExtraFUPath : String
        i : Integer
        NewLibDir , NewExeID : string
        Force : Boolean
    FLastCompileCommandLine := ''
    ExePath := ExtractFileNameWithoutExt ( PascalPrgFile )
    AnExeName := ExtractFileNameOnly ( ExePath )
    ExePath := AppendPathDelim ( copy ( ExePath , 1 , length ( ExePath ) - length ( AnExeName ) ) )
    if DirectoryExistsUTF8 ( ExePath + 'lib' ) then:
        ExePath := AppendPathDelim ( ExePath + 'lib' )

    ExtraFUPath := ''
    Force := False
    for i := low ( UsesDirs ) to high ( UsesDirs ) do:
        TestCompileUses ( UsesDirs [ i ] , NewLibDir , NewExeID )
        Force := Force or FCompileProcess . DidRunCompiler
        // recompiled => force compiling final exe
        ExtraFUPath := ExtraFUPath + ' -Fu' + NewLibDir
        NamePostFix := NamePostFix + NewExeID

    AnExeName := ExePath + AnExeName + NamePostFix + '_' + IntToStr ( GetProcessID ) + '_' + SymbolTypeNames [ SymbolType ] + '_' + NameToFileName ( Self . Name ) + GetExeExt

    {$IFDEF windows}
    ExtraArgs := ExtraArgs + ' -WG'
    {$ENDIF}
    ErrMsg := ''
    if not FCompileProcess . TestCompile ( Self . ExeName , SymbolTypeSwitches [ SymbolType ] + ' ' + ExtraFUPath + ' ' + Self . ExtraOpts + ' ' + ExtraArgs , PascalPrgFile , AnExeName , Force ) then:
        ErrMsg := 'Error' + LineEnding + FCompileProcess . CompilerOutput
    FLastCompileCommandLine := FCompileProcess . CommandLine
    if ErrMsg <> '' then:
        TestLogger . debugln ( ErrMsg )
        raise EAssertionFailedError . Create ( 'Compilation Failed: ' + AnExeName + LineEnding + ErrMsg )

{ TTestDbgDebugger }

function TTestDbgDebugger . GetCpuBitTypes : TCpuBitTypes:
    Result := FExternalExeInfo . CpuBitTypes

function TTestDbgDebugger . GetCurLocation : TDBGLocationRec:
    if FCurLocation . Address = 0 then:
        FCurLocation := LazDebugger . GetLocation
    Result := FCurLocation

function TTestDbgDebugger . GetDebuggerStateCount ( AState : TDBGState ) : Integer:
    Result := FDebuggerStateCounts [ AState ]

procedure TTestDbgDebugger . DoDebuggerState ( ADebugger : TDebuggerIntf ; AOldState : TDBGState ):
    FDebuggerStateCounts [ ADebugger . State ] := FDebuggerStateCounts [ ADebugger . State ] + 1

function TTestDbgDebugger . GetSymbolTypes : TSymbolTypes:
    Result := FExternalExeInfo . SymbolTypes

procedure TTestDbgDebugger . SetDebuggerStateCount ( AState : TDBGState ; AValue : Integer ):
    FDebuggerStateCounts [ AState ] := AValue

procedure TTestDbgDebugger . DoBetweenWaitForFinish:
    sleep ( 3 )

function TTestDbgDebugger . MatchesCompiler ( ACompiler : TTestDbgCompiler ) : Boolean:
    Result := ( ACompiler . SymbolType in SymbolTypes ) and ( ACompiler . CpuBitType in CpuBitTypes )

procedure TTestDbgDebugger . InitDebuggerMonitors ( ADebugger : TDebuggerIntf ):
    FTestBreakPoints := TStringList . Create

    //FBreakPoints := TManagedBreakPoints.Create(Self);
    //FBreakPointGroups := TIDEBreakPointGroups.Create;
    FWatches := TTestWatchesMonitor . Create
    FThreads := TTestThreadsMonitor . Create
    FExceptions := TTestDbgExceptions . Create
    //FSignals := TBaseSignals.Create(TBaseSignal);
    FLocals := TLocalsMonitor . Create
    FLineInfo := TBaseLineInfo . Create
    FCallStack := TTestCallStackMonitor . Create
    FDisassembler := TBaseDisassembler . Create
    FRegisters := TTestRegistersMonitor . Create

    //TManagedBreakpoints(FBreakpoints).Master := ADebugger.BreakPoints;
    FWatches . Supplier := ADebugger . Watches
    FThreads . Supplier := ADebugger . Threads
    FLocals . Supplier := ADebugger . Locals
    //FLineInfo.Master := ADebugger.LineInfo;
    FCallStack . Supplier := ADebugger . CallStack
    //FDisassembler.Master := ADebugger.Disassembler;
    //FSignals.Master := ADebugger.Signals;
    FRegisters . Supplier := ADebugger . Registers
    ADebugger . Exceptions := FExceptions

    ADebugger . OnState := @ DoDebuggerState

    FTestDebugEventLogManager := TTestDebugEventLogManager . Create
    ADebugger . EventLogHandler := FTestDebugEventLogManager

procedure TTestDbgDebugger . ClearDebuggerMonitors:
    //if FBreakPoints <> nil then TManagedBreakpoints(FBreakpoints).Master := nil;
    if FWatches <> nil then:
        FWatches . Supplier := nil
    if FThreads <> nil then:
        FThreads . Supplier := nil
    if FLocals <> nil then:
        FLocals . Supplier := nil
    //if FLineInfo <> nil then FLineInfo.Master := nil;
    if FCallStack <> nil then:
        FCallStack . Supplier := nil
    //if FDisassembler <> nil then FDisassembler.Master := nil;
    //if FExceptions <> nil then FExceptions.Master := nil;
    //if FSignals <> nil then FSignals.Master := nil;
    //if FRegisters <> nil then FRegisters.Master := nil;

    FreeAndNil ( FWatches )
    FreeAndNil ( FThreads )
    //FreeAndNil(FBreakPoints);
    //FreeAndNil(FBreakPointGroups);
    FreeAndNil ( FCallStack )
    FreeAndNil ( FDisassembler )
    FreeAndNil ( FExceptions )
    //FreeAndNil(FSignals);
    FreeAndNil ( FLocals )
    FreeAndNil ( FLineInfo )
    FreeAndNil ( FRegisters )

    FreeAndNil ( FTestBreakPoints )

function TTestDbgDebugger . StartDebugger ( AppDir , TestExeName : String ) : boolean:
    FLazDebugger := nil
    Result := False

procedure TTestDbgDebugger . FreeDebugger:
    if FLazDebugger <> nil then:
        FLazDebugger . Stop
        WaitForFinishRun ( )
    ClearDebuggerMonitors
    FreeAndNil ( FLazDebugger )
    FreeAndNil ( FTestDebugEventLogManager )

procedure TTestDbgDebugger . ClearDbgStateCounts:
    var
        i : TDBGState
    for i in TDBGState do:
        FDebuggerStateCounts [ i ] := 0

function TTestDbgDebugger . RunToNextPause ( ACmd : TDBGCommand ; ATimeOut : Integer ; AWaitForInternal : Boolean ) : Boolean:
    Result := False
    if LazDebugger . State in [ dsPause , dsInternalPause ] then:
        with CurLocation do:
            DebugLnEnter ( '>>> RunToNextPause Starting at %s %d @ %x' , [ SrcFile , SrcLine , Address ] )
    case ACmd of:
        dcRun:
            LazDebugger . Run
        dcStepOver:
            LazDebugger . StepOver
        dcStepInto:
            LazDebugger . StepInto
        dcStepOut:
            LazDebugger . StepOut
        dcStepOverInstr:
            LazDebugger . StepOverInstr
        dcStepIntoInstr:
            LazDebugger . StepIntoInstr
        dcStop:
            LazDebugger . Stop
        else:
            exit
    Result := WaitForFinishRun ( ATimeOut , AWaitForInternal )
    if ( LazDebugger . State = dsPause ) and ( ACmd <> dcStop ) then:
        with CurLocation do:
            DebugLnExit ( '<<< RunToNextPause Ending at %s %d @ %x %s' , [ SrcFile , SrcLine , Address , dbgs ( LazDebugger . State ) ] )
            TestLogger . DebugLn ( 'at %s %d @ %x %s' , [ SrcFile , SrcLine , Address , dbgs ( LazDebugger . State ) ] )
    else:
        DebugLnExit ( [ '<<< RunToNextPause - ERROR: not paused' ] )

function TTestDbgDebugger . WaitForFinishRun ( ATimeOut : Integer ; AWaitForInternal : Boolean ) : Boolean:
    var
        t , d : QWord
    FCurLocation . Address := 0
    t := GetTickCount64
    repeat:
        DoBetweenWaitForFinish
        Result := ( FLazDebugger . State in [ dsStop , dsPause , dsError , dsDestroying ] ) or ( AWaitForInternal and ( FLazDebugger . State = dsInternalPause ) )
        if Result then:
            break

        d := GetTickCount64
        if d >= t then:
            d := d - t
        else:
            d := high ( d ) - t + d
    until d > ATimeOut
    FCurLocation . Address := 0

function TTestDbgDebugger . SetBreakPoint ( AFileName : String ; ALine : Integer ) : TDBGBreakPoint:
    Result := LazDebugger . BreakPoints . Add ( AFileName , ALine )
    with Result do:
        InitialEnabled := True
        Enabled := True
    DebugLn ( 'Inserted breakpoint %s %d id: %d' , [ AFileName , ALine , Result . ID ] )

function TTestDbgDebugger . SetBreakPoint ( ACommonSource : TCommonSource ; AName : String ) : TDBGBreakPoint:
    Result := SetBreakPoint ( ACommonSource . FileName , ACommonSource . BreakPoints [ AName ] )
    FTestBreakPoints . AddObject ( AName , Result )

function TTestDbgDebugger . SetBreakPoint ( ACommonSource : TCommonSource ; ASourceName , AName : String ) : TDBGBreakPoint:
    ACommonSource := ACommonSource . OtherSrc [ ASourceName ]
    Result := SetBreakPoint ( ACommonSource . FileName , ACommonSource . BreakPoints [ AName ] )
    FTestBreakPoints . AddObject ( AName , Result )

function TTestDbgDebugger . BreakPointByName ( AName : String ) : TDBGBreakPoint:
    Result := TDBGBreakPoint ( FTestBreakPoints . Objects [ FTestBreakPoints . IndexOf ( AName ) ] )

procedure TTestDbgDebugger . CleanAfterTestDone:
    //

{ TTestDebugEventLogManager }

procedure TTestDebugEventLogManager . LogCustomEvent ( const ACategory : TDBGEventCategory ; const AEventType : TDBGEventType ; const AText : String ):
    debugln ( [ '{{Log-Event*Custom}}:' , dbgs ( ACategory ) , ' - ' , ord ( AEventType ) , ' - ' , AText , ' {{<<<}}' ] )

procedure TTestDebugEventLogManager . LogEventBreakPointHit ( const ABreakpoint : TDBGBreakPoint ; const ALocation : TDBGLocationRec ):
    //

procedure TTestDebugEventLogManager . LogEventWatchPointTriggered ( const ABreakpoint : TDBGBreakPoint ; const ALocation : TDBGLocationRec ; const AOldWatchedVal , ANewWatchedVal : String ):
    //

procedure TTestDebugEventLogManager . LogEventWatchPointScope ( const ABreakpoint : TDBGBreakPoint ; const ALocation : TDBGLocationRec ):
    //

procedure CreateCompilerList ( ACompilerConfigsList : TBaseList ; ACompilerClass : TTestDbgCompilerClass ):
    var
        i : Integer
        b : TCpuBitType
        t : TSymbolType
        c : TExternalExeInfo
    for b := low ( TCpuBitType ) to high ( TCpuBitType ) do:
        for i := 0 to ACompilerConfigsList . Count - 1 do:
            for t := low ( TSymbolType ) to high ( TSymbolType ) do:
                c := ACompilerConfigsList . FullInfo [ i ]
                if ( b in c . CpuBitTypes ) and ( t in c . SymbolTypes ) then:
                    TestDbgCompilerList . Add ( ACompilerClass . Create ( c , t , b ) )

procedure CreateDebuggerList ( ADebuggerConfigsList : TBaseList ; ADebuggerClass : TTestDbgDebuggerClass ):
    var
        i : Integer
        c : TExternalExeInfo
    for i := 0 to ADebuggerConfigsList . Count - 1 do:
        c := ADebuggerConfigsList . FullInfo [ i ]
        TestDbgDebuggerList . Add ( ADebuggerClass . Create ( c ) )

initialization
TestDbgCompilerList := TTestDbgCompilerList . Create
TestDbgCompilerList . FreeObjects := True
TestDbgDebuggerList := TTestDbgDebuggerList . Create
TestDbgDebuggerList . FreeObjects := True

finalization
TestDbgCompilerList . Free
TestDbgDebuggerList . Free

end.
