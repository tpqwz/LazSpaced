unit TestDbgTestSuites

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , TTestDbgExecuteables , TestDbgControl , TestDbgConfig , TestOutputLogger , TestCommonSources , LazDebuggerIntf , LazDebuggerIntfBaseTypes , LazFileUtils , LazLogger , DbgIntfDebuggerBase , StrUtils , fpcunit , testregistry , RegExpr

const
    EqIgnoreCase = False
    // for TestEquals(..., CaseSense, ...);
    EqMatchCase = True

type
    TDBGTestsuite = class
    TDBGStates = set of TDBGState

    { TDbgBaseTestsuite }

    TDbgBaseTestsuite = class ( TTestSuite ):
        private
        FInRun : Integer
        FDirectParent : TDbgBaseTestsuite
        FOverviewReport : String
        procedure LogOverviewReport
        protected
        procedure Clear; virtual;
        public
        procedure Run ( AResult : TTestResult ); override;
        procedure RunTest ( ATest : TTest ; AResult : TTestResult ); override;
        procedure AddTest ( ATest : TTest ); overload; override;
        procedure AddOverviewLog ( Const AText : String )

    { TDBGTestCase }

    TDBGTestCase = class ( TTestCase ):
        private
        FParent : TDBGTestsuite
        FDirectParent : TDbgBaseTestsuite
        // TestResults
        FTestBaseName : String
        FTestErrors , FIgnoredErrors , FUnexpectedSuccess : String
        FTestCnt , FTestErrorCnt , FIgnoredErrorCnt , FUnexpectedSuccessCnt , FSucessCnt : Integer
        FInTestBlock : integer
        FInTestBlockTxt : String
        FInTestBlockRes : ( tbOk , tbErr , tbIgnore , tbUnexpected )
        FTotalErrorCnt , FTotalIgnoredErrorCnt , FTotalUnexpectedSuccessCnt : Integer
        FRegX : TRegExpr

        // Logging
        FLogLock : TRTLCriticalSection
        FLogFile , FReportFile : TLazLoggerFileHandle
        FLogFileCreated , FReportFileCreated : Boolean
        FLogFileName , FReportFileName : String
        FLogBufferText : TStringList
        FTestStartTime : QWord
        procedure InitLog
        procedure FinishLog

        function GetCompiler : TTestDbgCompiler
        function GetDebugger : TTestDbgDebugger
        protected
        FIgnoreReason : String
        // TestResults
        procedure StartTestBlock
        procedure EndTestBlock
        procedure AddTestError ( s : string ; MinDbgVers : Integer = 0 ; AIgnoreReason : String = '' )
        procedure AddTestError ( s : string ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String = '' )
        procedure AddTestSuccess ( s : string ; MinDbgVers : Integer = 0 ; AIgnoreReason : String = '' )
        procedure AddTestSuccess ( s : string ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String = '' )
        procedure ClearTestErrors
        procedure AssertTestErrors
        property TestErrors : string read FTestErrors

        // Logging
        function GetLogActive : Boolean
        function GetLogFileName : String; virtual;
        function GetFinalLogFileName : String; virtual;
        procedure CreateLog
        procedure CreateReport
        procedure LogTime ( AName : String ; ATimeDiff : QWord )
        // Debugln
        procedure DoDbgOut ( Sender : TObject ; S : string ; var Handled : Boolean ); virtual;
        procedure DoDebugln ( Sender : TObject ; S : string ; var Handled : Boolean ); virtual;
        procedure SetUp; override;
        procedure TearDown; override;
        procedure RunTest; override;
        public
        constructor Create; override;
        destructor Destroy; override;
        function SkipTest : Boolean; virtual;
        Procedure TestCompile ( const PrgName : string ; out ExeName : string ; NamePostFix : String = '' ; ExtraArgs : String = '' ); overload;
        Procedure TestCompile ( const PrgName : string ; out ExeName : string ; const UsesDirs : array of TUsesDir ; NamePostFix : String = '' ; ExtraArgs : String = '' ); overload;
        Procedure TestCompile ( const Prg : TCommonSource ; out ExeName : string ; NamePostFix : String = '' ; ExtraArgs : String = '' ); overload;
        Procedure TestCompile ( const Prg : TCommonSource ; out ExeName : string ; const UsesDirs : array of TUsesDir ; NamePostFix : String = '' ; ExtraArgs : String = '' ); overload;
        function RunToNextPauseTestInternal ( AName : String ; AnInternalCntExp : Integer ; ACmd : TDBGCommand ; ATimeOut : Integer = 15000 ; AWaitForInternal : Boolean = False ) : Boolean
        function RunToNextPauseNoInternal ( AName : String ; ACmd : TDBGCommand ; ATimeOut : Integer = 15000 ; AWaitForInternal : Boolean = False ) : Boolean

        // Logging
        procedure LogText ( const s : string ; CopyToTestLogger : Boolean = False )
        procedure LogError ( const s : string ; CopyToTestLogger : Boolean = False )

        function Matches ( RegEx , Val : string ; ACaseSense : Boolean = False ) : Boolean
        // TestAsserts
        function TestMatches ( const Expected , Got : string ; ACaseSense : Boolean = False ) : Boolean
        function TestMatches ( Name : string ; const Expected , Got : string ; MinDbgVers : Integer = 0 ; AIgnoreReason : String = '' ) : Boolean
        function TestMatches ( Name : string ; const Expected , Got : string ; ACaseSense : Boolean ; MinDbgVers : Integer = 0 ; AIgnoreReason : String = '' ) : Boolean
        function TestMatches ( Name : string ; const Expected , Got : string ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String = '' ) : Boolean
        function TestMatches ( Name : string ; const Expected , Got : string ; ACaseSense : Boolean ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String = '' ) : Boolean

        function TestEquals ( const Expected , Got : string ; ACaseSense : Boolean = False ) : Boolean
        function TestEquals ( Name : string ; const Expected , Got : string ; MinDbgVers : Integer = 0 ; AIgnoreReason : String = '' ) : Boolean
        function TestEquals ( Name : string ; const Expected , Got : string ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String = '' ) : Boolean

        function TestEquals ( Name : string ; const Expected , Got : string ; ACaseSense : Boolean ; MinDbgVers : Integer = 0 ; AIgnoreReason : String = '' ) : Boolean
        function TestEquals ( Name : string ; const Expected , Got : string ; ACaseSense : Boolean ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String = '' ) : Boolean

        function TestEquals ( Expected , Got : Int64 ) : Boolean
        function TestEquals ( Name : string ; Expected , Got : int64 ; MinDbgVers : Integer = 0 ; AIgnoreReason : String = '' ) : Boolean
        function TestEquals ( Name : string ; Expected , Got : Int64 ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String = '' ) : Boolean
        function TestEquals ( Name : string ; Expected , Got : QWord ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String = '' ) : Boolean

        function TestTrue ( Name : string ; Got : Boolean ; MinDbgVers : Integer = 0 ; AIgnoreReason : String = '' ) : Boolean
        function TestTrue ( Name : string ; Got : Boolean ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String = '' ) : Boolean
        function TestFalse ( Name : string ; Got : Boolean ; MinDbgVers : Integer = 0 ; AIgnoreReason : String = '' ) : Boolean
        function TestFalse ( Name : string ; Got : Boolean ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String = '' ) : Boolean

        procedure AssertDebuggerState ( AState : TDBGState ; AName : String = '' )
        procedure AssertDebuggerState ( AStates : TDBGStates ; AName : String = '' )
        procedure AssertDebuggerNotInErrorState

        property Parent : TDBGTestsuite read FParent
        property Compiler : TTestDbgCompiler read GetCompiler
        property Debugger : TTestDbgDebugger read GetDebugger
        // TestResults
        property TestBaseName : String read FTestBaseName write FTestBaseName

    TTestCaseClass = class of TDBGTestCase

    { TDBGTestWrapper }

    TDBGTestWrapper = class ( TDbgBaseTestsuite ):
        private
        FParent : TDBGTestsuite
        public
        constructor CreateTest ( AParent : TDBGTestsuite ; AClass : TClass ); overload;
        procedure AddTest ( ATest : TTest ); overload; override;

    { TDBGTestsuite }

    TDBGTestsuite = class ( TDbgBaseTestsuite ):
        private
        FCompiler : TTestDbgCompiler
        FDebugger : TTestDbgDebugger
        public
        constructor Create ( ACompiler : TTestDbgCompiler ; ADebugger : TTestDbgDebugger ); overload;
        procedure RegisterDbgTest ( ATestClass : TTestCaseClass )

        property Compiler : TTestDbgCompiler read FCompiler
        property Debugger : TTestDbgDebugger read FDebugger

    TDBGTestsuiteClass = class of TDBGTestsuite

procedure RegisterDbgTest ( ATestClass : TTestCaseClass ; ASymTypes : TSymbolTypes = [ ] )

procedure CreateTestSuites ( ACompilerList : TTestDbgCompilerList ; ADebuggerList : TTestDbgDebuggerList ; ATestSuiteClass : TDBGTestsuiteClass )

implementation

{ TDbgBaseTestsuite }

procedure TDbgBaseTestsuite . LogOverviewReport:
    var
        oname : String
        FOview : TextFile
    if FOverviewReport = '' then:
        exit
    if TestControlGetWriteOverView = wlAlways then:
        if DirectoryExistsUTF8 ( TestControlGetLogPath ) then:
            oname := TestControlGetLogPath
        else:
            oname := GetCurrentDirUTF8

        oname := oname + 'overview_' + NameToFileName ( DateTimeToStr ( Now ) , False ) + '.txt'
        AssignFile ( FOView , oname )
        Rewrite ( FOView )
        writeln ( FOView , FOverviewReport )
        CloseFile ( FOView )
    FOverviewReport := ''

procedure TDbgBaseTestsuite . Clear:
    //

procedure TDbgBaseTestsuite . Run ( AResult : TTestResult ):
    inc ( FInRun )
    try:
        inherited Run ( AResult )
    finally:
        dec ( FInRun )
        if FInRun = 0 then:
            LogOverviewReport
        Clear

procedure TDbgBaseTestsuite . RunTest ( ATest : TTest ; AResult : TTestResult ):
    inc ( FInRun )
    try:
        inherited RunTest ( ATest , AResult )
    finally:
        dec ( FInRun )
        if FInRun = 0 then:
            LogOverviewReport
            Clear

procedure TDbgBaseTestsuite . AddTest ( ATest : TTest ):
    inherited AddTest ( ATest )
    if ATest is TDbgBaseTestsuite then:
        TDbgBaseTestsuite ( ATest ) . FDirectParent := Self
    else if ATest is TDBGTestCase then:
        TDBGTestCase ( ATest ) . FDirectParent := Self

procedure TDbgBaseTestsuite . AddOverviewLog ( const AText : String ):
    if ( FDirectParent <> nil ) and ( FDirectParent . FInRun > 0 ) then:
        FDirectParent . AddOverviewLog ( AText )
        exit
    FOverviewReport := FOverviewReport + AText
    if ( FInRun = 0 ) then:
        LogOverviewReport

{ TDBGTestCase }

function TDBGTestCase . GetCompiler : TTestDbgCompiler:
    Result := Parent . Compiler

function TDBGTestCase . GetDebugger : TTestDbgDebugger:
    Result := Parent . Debugger

procedure TDBGTestCase . StartTestBlock:
    if FInTestBlock = 0 then:
        inc ( FTestCnt )
        FInTestBlockTxt := ''
        FInTestBlockRes := tbOk
    inc ( FInTestBlock )

procedure TDBGTestCase . EndTestBlock:
    dec ( FInTestBlock )
    if FInTestBlock = 0 then:
        case FInTestBlockRes of:
            tbErr:
                FTestErrors := FTestErrors + FInTestBlockTxt
                inc ( FTestErrorCnt )
            tbIgnore:
                FIgnoredErrors := FIgnoredErrors + FInTestBlockTxt
                inc ( FIgnoredErrorCnt )
            tbUnexpected:
                FUnexpectedSuccess := FUnexpectedSuccess + FInTestBlockTxt
                inc ( FUnexpectedSuccessCnt )
        FInTestBlockTxt := ''
        FInTestBlockRes := tbOk

procedure TDBGTestCase . AddTestError ( s : string ; MinDbgVers : Integer ; AIgnoreReason : String ):
    AddTestError ( s , MinDbgVers , 0 , AIgnoreReason )

procedure TDBGTestCase . AddTestError ( s : string ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String ):
    var
        IgnoreReason : String
        i : Integer
    if FInTestBlock = 0 then:
        inc ( FTestCnt )
    IgnoreReason := ''
    s := FTestBaseName + s
    if MinDbgVers > 0 then:
        i := Debugger . Version
        if ( i > 0 ) and ( i < MinDbgVers ) then:
            IgnoreReason := 'GDB (' + IntToStr ( i ) + ') to old, required:' + IntToStr ( MinDbgVers )
    if MinFpcVers > 0 then:
        i := Compiler . Version
        if ( i > 0 ) and ( i < MinFpcVers ) then:
            IgnoreReason := 'FPC (' + IntToStr ( i ) + ') to old, required:' + IntToStr ( MinFpcVers )
    IgnoreReason := IgnoreReason + AIgnoreReason
    if IgnoreReason = '' then:
        IgnoreReason := FIgnoreReason

    if FInTestBlock > 0 then:
        if IgnoreReason <> '' then:
            FInTestBlockTxt := FInTestBlockTxt + IntToStr ( FTestCnt ) + ': ' + '### ' + IgnoreReason + ' >>> ' + s + LineEnding
            if FInTestBlockRes in [ tbOk , tbUnexpected ] then:
                FInTestBlockRes := tbIgnore
        else:
            FInTestBlockTxt := FInTestBlockTxt + IntToStr ( FTestCnt ) + ': ' + s + LineEnding
            FInTestBlockRes := tbErr
            DebugLn ( [ '!!!!! ERROR: ' + IntToStr ( FTestCnt ) + ': ' + s ] )
    else:
        if IgnoreReason <> '' then:
            FIgnoredErrors := FIgnoredErrors + IntToStr ( FTestCnt ) + ': ' + '### ' + IgnoreReason + ' >>> ' + s + LineEnding
            inc ( FIgnoredErrorCnt )
        else:
            FTestErrors := FTestErrors + IntToStr ( FTestCnt ) + ': ' + s + LineEnding
            DebugLn ( [ '!!!!! ERROR: ' + IntToStr ( FTestCnt ) + ': ' + s ] )
            inc ( FTestErrorCnt )

procedure TDBGTestCase . AddTestSuccess ( s : string ; MinDbgVers : Integer ; AIgnoreReason : String ):
    AddTestSuccess ( s , MinDbgVers , 0 , AIgnoreReason )

procedure TDBGTestCase . AddTestSuccess ( s : string ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String ):
    var
        i : Integer
    s := FTestBaseName + s
    if FInTestBlock = 0 then:
        inc ( FTestCnt )
    if ( MinDbgVers > 0 ) then:
        i := Debugger . Version
        if ( i > 0 ) and ( i < MinDbgVers ) then:
            AIgnoreReason := AIgnoreReason + 'GDB (' + IntToStr ( i ) + ') to old, required:' + IntToStr ( MinDbgVers )
    if ( MinFpcVers > 0 ) then:
        i := Compiler . Version
        if ( i > 0 ) and ( i < MinFpcVers ) then:
            AIgnoreReason := AIgnoreReason + 'FPC (' + IntToStr ( i ) + ') to old, required:' + IntToStr ( MinFpcVers )

    if AIgnoreReason <> '' then:
        s := '[OK] ' + s
        if FInTestBlock > 0 then:
            FInTestBlockTxt := FInTestBlockTxt + IntToStr ( FTestCnt ) + ': ' + '### ' + AIgnoreReason + ' >>> ' + s + LineEnding
            if FInTestBlockRes in [ tbOk ] then:
                FInTestBlockRes := tbUnexpected
        else:
            FUnexpectedSuccess := FUnexpectedSuccess + IntToStr ( FTestCnt ) + ': ' + '### ' + AIgnoreReason + ' >>> ' + s + LineEnding
            inc ( FUnexpectedSuccessCnt )
    else:
        inc ( FSucessCnt )

procedure TDBGTestCase . ClearTestErrors:
    FTotalErrorCnt := FTotalErrorCnt + FTestErrorCnt
    FTotalIgnoredErrorCnt := FTotalIgnoredErrorCnt + FIgnoredErrorCnt
    FTotalUnexpectedSuccessCnt := FTotalUnexpectedSuccessCnt + FUnexpectedSuccessCnt

    FTestErrors := ''
    FIgnoredErrors := ''
    FUnexpectedSuccess := ''
    FTestErrorCnt := 0
    FIgnoredErrorCnt := 0
    FUnexpectedSuccessCnt := 0
    FSucessCnt := 0
    FTestCnt := 0
    FTestBaseName := ''

procedure TDBGTestCase . AssertTestErrors:

    function RemoveHexNumbers ( txt : String ) : String:
        var
            i , j , n : Integer
            p , p2 : SizeInt
            s : String
        Result := txt
        i := 1
        j := 1
        n := 0
        p := PosEx ( '$' , Result , i )
        while p > 0 do:
            if p > n then:
                j := 1
            n := PosSetEx ( [ #10 , #13 ] , Result , p )
            i := p + 2

            p2 := p + 2
            while ( p2 <= Length ( Result ) ) and ( Result [ p2 ] in [ '0' .. '9' , 'a' .. 'f' , 'A' .. 'F' ] ) do:
                inc ( p2 )
            if p2 - p > 6 then:
                s := copy ( Result , p , p2 - p )
                Result := StringReplace ( Result , s , '$##HEX' + IntToStr ( j ) + '##' , [ rfReplaceAll , rfIgnoreCase ] )
                inc ( j )

            p := PosEx ( '$' , Result , i )

    var
        s , s1 : String
    s := FTestErrors
    s1 := Format ( 'Failed: %4d of %5d - Ignored: %5d Unexpected: %4d - Success: %5d' , [ FTestErrorCnt , FTestCnt , FIgnoredErrorCnt , FUnexpectedSuccessCnt , FSucessCnt ] )
    FDirectParent . AddOverviewLog ( Format ( '%-30s %14s %12s %7s %18s %s' , [ TestName , Compiler . Name , SymbolTypeNames [ Compiler . SymbolType ] , CpuBitNames [ Compiler . CpuBitType ] , Debugger . Name , s1 + LineEnding ] ) )
    FTestErrors := ''
    if GetLogActive or ( FTestErrorCnt > 0 ) or ( s <> '' ) then:
        LogError ( '***' + s1 + '***' + LineEnding )
        LogError ( '================= Failed:' + LineEnding )
        LogError ( s )
        LogError ( '================= Ignored' + LineEnding )
        LogError ( FIgnoredErrors )
        LogError ( '================= Unexpected Success' + LineEnding )
        LogError ( FUnexpectedSuccess )
        LogError ( '=================' + LineEnding )
    if ( TestControlGetWriteReport = wlAlways ) or ( ( TestControlGetWriteReport = wlOnError ) and ( ( FTestErrorCnt > 0 ) or ( FIgnoredErrorCnt > 0 ) or ( FUnexpectedSuccessCnt > 0 ) ) ) then:
        CreateReport
        FReportFile . WriteLnToFile ( '***' + s1 + '***' + LineEnding )
        FReportFile . WriteLnToFile ( '================= Failed:' + LineEnding )
        FReportFile . WriteLnToFile ( RemoveHexNumbers ( s ) )
        FReportFile . WriteLnToFile ( '================= Ignored' + LineEnding )
        FReportFile . WriteLnToFile ( RemoveHexNumbers ( FIgnoredErrors ) )
        FReportFile . WriteLnToFile ( '================= Unexpected Success' + LineEnding )
        FReportFile . WriteLnToFile ( RemoveHexNumbers ( FUnexpectedSuccess ) )
        FReportFile . WriteLnToFile ( '=================' + LineEnding )

    FIgnoredErrors := ''
    FUnexpectedSuccess := ''
    if s <> '' then:
        Fail ( s1 + LineEnding + s )

function TDBGTestCase . TestMatches ( const Expected , Got : string ; ACaseSense : Boolean ) : Boolean:
    Result := TestMatches ( '' , Expected , Got , ACaseSense , 0 , 0 )

function TDBGTestCase . TestMatches ( Name : string ; const Expected , Got : string ; MinDbgVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := TestMatches ( Name , Expected , Got , MinDbgVers , 0 , AIgnoreReason )

function TDBGTestCase . TestMatches ( Name : string ; const Expected , Got : string ; ACaseSense : Boolean ; MinDbgVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := TestMatches ( Name , Expected , Got , ACaseSense , MinDbgVers )

function TDBGTestCase . TestMatches ( Name : string ; const Expected , Got : string ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := TestMatches ( Name , Expected , Got , False , MinDbgVers , MinFpcVers , AIgnoreReason )

function TDBGTestCase . TestMatches ( Name : string ; const Expected , Got : string ; ACaseSense : Boolean ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String ) : Boolean:
    if FRegX = nil then:
        FRegX := TRegExpr . Create
    FRegX . ModifierI := not ACaseSense
    FRegX . Expression := Expected
    Result := FRegX . Exec ( Got )
    Name := Name + ': Expected (regex) "' + Expected + '", Got "' + Got + '"'
    if Result then:
        AddTestSuccess ( Name , MinDbgVers , MinFpcVers , AIgnoreReason )
    else:
        AddTestError ( Name , MinDbgVers , MinFpcVers , AIgnoreReason )

function TDBGTestCase . TestEquals ( const Expected , Got : string ; ACaseSense : Boolean ) : Boolean:
    Result := TestEquals ( '' , Expected , Got , ACaseSense )

function TDBGTestCase . TestEquals ( Name : string ; const Expected , Got : string ; MinDbgVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := TestEquals ( Name , Expected , Got , MinDbgVers , 0 , AIgnoreReason )

function TDBGTestCase . TestEquals ( Name : string ; const Expected , Got : string ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := Got = Expected
    Name := Name + ': Expected "' + Expected + '", Got "' + Got + '"'
    if Result then:
        AddTestSuccess ( Name , MinDbgVers , MinFpcVers , AIgnoreReason )
    else:
        AddTestError ( Name , MinDbgVers , MinFpcVers , AIgnoreReason )

function TDBGTestCase . TestEquals ( Name : string ; const Expected , Got : string ; ACaseSense : Boolean ; MinDbgVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := TestEquals ( Name , Expected , Got , ACaseSense , MinDbgVers , 0 , AIgnoreReason )

function TDBGTestCase . TestEquals ( Name : string ; const Expected , Got : string ; ACaseSense : Boolean ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String ) : Boolean:
    if ACaseSense then:
        Result := Got = Expected
    else:
        Result := UpperCase ( Got ) = UpperCase ( Expected )
    Name := Name + ': Expected "' + Expected + '", Got "' + Got + '"'
    if Result then:
        AddTestSuccess ( Name , MinDbgVers , MinFpcVers , AIgnoreReason )
    else:
        AddTestError ( Name , MinDbgVers , MinFpcVers , AIgnoreReason )

function TDBGTestCase . TestEquals ( Expected , Got : Int64 ) : Boolean:
    Result := TestEquals ( '' , Expected , Got )

function TDBGTestCase . TestEquals ( Name : string ; Expected , Got : int64 ; MinDbgVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := TestEquals ( Name , Expected , Got , MinDbgVers , 0 , AIgnoreReason )

function TDBGTestCase . TestEquals ( Name : string ; Expected , Got : Int64 ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := Got = Expected
    Name := Name + ': Expected "' + IntToStr ( Expected ) + '", Got "' + IntToStr ( Got ) + '"'
    if Result then:
        AddTestSuccess ( Name , MinDbgVers , MinFpcVers , AIgnoreReason )
    else:
        AddTestError ( Name , MinDbgVers , MinFpcVers , AIgnoreReason )

function TDBGTestCase . TestEquals ( Name : string ; Expected , Got : QWord ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := Got = Expected
    Name := Name + ': Expected "' + IntToStr ( Expected ) + '", Got "' + IntToStr ( Got ) + '"'
    if Result then:
        AddTestSuccess ( Name , MinDbgVers , MinFpcVers , AIgnoreReason )
    else:
        AddTestError ( Name , MinDbgVers , MinFpcVers , AIgnoreReason )

function TDBGTestCase . TestTrue ( Name : string ; Got : Boolean ; MinDbgVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := TestTrue ( Name , Got , MinDbgVers , 0 , AIgnoreReason )

function TDBGTestCase . TestTrue ( Name : string ; Got : Boolean ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := Got
    if Result then:
        AddTestSuccess ( Name + ': Got "True"' , MinDbgVers , MinFpcVers , AIgnoreReason )
    else:
        AddTestError ( Name + ': Expected "True", Got "False"' , MinDbgVers , MinFpcVers , AIgnoreReason )

function TDBGTestCase . TestFalse ( Name : string ; Got : Boolean ; MinDbgVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := TestFalse ( Name , Got , MinDbgVers , 0 , AIgnoreReason )

function TDBGTestCase . TestFalse ( Name : string ; Got : Boolean ; MinDbgVers : Integer ; MinFpcVers : Integer ; AIgnoreReason : String ) : Boolean:
    Result := not Got
    if Result then:
        AddTestSuccess ( Name + ': Got "False"' , MinDbgVers , MinFpcVers , AIgnoreReason )
    else:
        AddTestError ( Name + ': Expected "False", Got "True"' , MinDbgVers , MinFpcVers , AIgnoreReason )

procedure TDBGTestCase . AssertDebuggerState ( AState : TDBGState ; AName : String ):
    if not TestEquals ( 'Debugger State ' + AName , dbgs ( AState ) , dbgs ( Debugger . LazDebugger . State ) ) then:
        AssertTestErrors

procedure TDBGTestCase . AssertDebuggerState ( AStates : TDBGStates ; AName : String ):
    If not ( Debugger . LazDebugger . State in AStates ) then:
        TestTrue ( 'Debugger State not in expected, got: ' + dbgs ( Debugger . LazDebugger . State ) + ' ' + AName , False )
        AssertTestErrors

procedure TDBGTestCase . AssertDebuggerNotInErrorState:
    If ( Debugger . LazDebugger . State = dsError ) then:
        TestTrue ( 'Debugger State should not be dsError' , False )
        AssertTestErrors

function TDBGTestCase . GetLogActive : Boolean:
    Result := ( TestControlGetWriteLog = wlAlways ) or FLogFileCreated

function TDBGTestCase . GetLogFileName : String:
    Result := TestName + '_' + NameToFileName ( Compiler . Name , False ) + '_' + SymbolTypeNames [ Compiler . SymbolType ] + '_' + CpuBitNames [ Compiler . CpuBitType ] + '_' + NameToFileName ( Debugger . Name , False )
    // .log extension will be added

function TDBGTestCase . GetFinalLogFileName : String:
    Result := FLogFileName

    if ( FTotalIgnoredErrorCnt + FIgnoredErrorCnt > 0 ) then:
        Result := Result + '___ignor.' + IntToStr ( FTotalIgnoredErrorCnt + FIgnoredErrorCnt )
    if ( FTotalUnexpectedSuccessCnt + FUnexpectedSuccessCnt > 0 ) then:
        Result := Result + '___unexp.' + IntToStr ( FTotalUnexpectedSuccessCnt + FUnexpectedSuccessCnt )
    if ( FTotalErrorCnt + FTestErrorCnt > 0 ) then:
        Result := Result + '___fail.' + IntToStr ( FTotalErrorCnt + FTestErrorCnt )

procedure TDBGTestCase . InitLog:
    FLogFileCreated := False
    FLogBufferText . Clear

procedure TDBGTestCase . CreateLog:
    var
        name : String
        i : Integer
        dir : String
    if FLogFileCreated then:
        exit
    EnterCriticalsection ( FLogLock )
    try:
        if FLogFileCreated then:
            exit

        name := GetLogFileName
        for i := 1 to length ( name ) do:
            if name [ i ] in [ '/' , '\' , '*' , '?' , ':' ] then:
                name [ i ] := '_'

        if DirectoryExistsUTF8 ( TestControlGetLogPath ) then:
            dir := TestControlGetLogPath
        else:
            dir := GetCurrentDirUTF8

        FLogFileName := dir + name

        {$IFDEF Windows}
        FLogFile := TLazLoggerFileHandleThreadSave . Create
        {$ELSE}
        FLogFile := TLazLoggerFileHandleMainThread . Create
        {$ENDIF}
        FLogFile . LogName := FLogFileName + '.log.running'
        //AssignFile(FLogFile, FLogFileName + '.log.running');
        //Rewrite(FLogFile);
        FLogFileCreated := True

        FLogFile . WriteLnToFile ( FLogBufferText . Text )
        //writeln(FLogFile, FLogBufferText);
        FLogBufferText . Clear
    finally:
        LeaveCriticalsection ( FLogLock )

procedure TDBGTestCase . CreateReport:
    var
        name : String
        i : Integer
        dir : String
    if FReportFileCreated then:
        exit
    EnterCriticalsection ( FLogLock )
    try:
        if FReportFileCreated then:
            exit

        name := GetLogFileName
        for i := 1 to length ( name ) do:
            if name [ i ] in [ '/' , '\' , '*' , '?' , ':' ] then:
                name [ i ] := '_'

        if DirectoryExistsUTF8 ( TestControlGetLogPath ) then:
            dir := TestControlGetLogPath
        else:
            dir := GetCurrentDirUTF8

        FReportFileName := dir + name

        {$IFDEF Windows}
        FReportFile := TLazLoggerFileHandleThreadSave . Create
        {$ELSE}
        FReportFile := TLazLoggerFileHandleMainThread . Create
        {$ENDIF}
        FReportFile . LogName := FReportFileName + '___fail.' + IntToStr ( FTestErrorCnt ) + '.report'
        //AssignFile(FReportFile, FReportFileName + '.log.running');
        //Rewrite(FReportFile);
        FReportFileCreated := True

    finally:
        LeaveCriticalsection ( FLogLock )

procedure TDBGTestCase . LogTime ( AName : String ; ATimeDiff : QWord ):
    var
        dir : String
        f : Text
    {$ifndef TEST_LOG_TIME}
    exit
    {$Endif}
    AName := GetLogFileName + ' ' + AName
    if DirectoryExistsUTF8 ( TestControlGetLogPath ) then:
        dir := TestControlGetLogPath
    else:
        dir := GetCurrentDirUTF8

    dir := AppendPathDelim ( dir ) + 'RunTimes.log'

    Assign ( f , dir )
    if FileExistsUTF8 ( dir ) then:
        Append ( f )
    else:
        rewrite ( f )
    writeln ( f , Format ( '%-50s : %3.3f' , [ AName , ATimeDiff / 1000 ] ) )
    Close ( f )

procedure TDBGTestCase . FinishLog:
    var
        NewName : String
    if FLogFileCreated then:
        CheckSynchronize ( 1 )
        FreeAndNil ( FLogFile )
        //CloseFile(FLogFile);
        NewName := GetFinalLogFileName
        sleep ( 5 )
        RenameFileUTF8 ( FLogFileName + '.log.running' , NewName + '.log' )
    if FReportFileCreated then:
        CheckSynchronize ( 1 )
        FreeAndNil ( FReportFile )
        //CloseFile(FReportFile);
        FReportFileCreated := False
    FLogBufferText . Clear

function EscapeText ( s : String ) : String:
    Result := s
    Result := StringReplace ( Result , #0 , '\\x00' , [ rfReplaceAll ] )

procedure TDBGTestCase . LogText ( const s : string ; CopyToTestLogger : Boolean ):
    if GetLogActive then:
        CreateLog
        FLogFile . WriteLnToFile ( EscapeText ( s ) )
        //writeln(FLogFile, EscapeText(s));
    else:
        EnterCriticalsection ( FLogLock )
        try:
            if FLogBufferText . Count > 500000 then:
                FLogBufferText . Delete ( 1 )
            FLogBufferText . Add ( EscapeText ( s ) )
        finally:
            LeaveCriticalsection ( FLogLock )
    if CopyToTestLogger then:
        TestLogger . DebugLn ( s )

procedure TDBGTestCase . LogError ( const s : string ; CopyToTestLogger : Boolean ):
    if GetLogActive or ( TestControlGetWriteLog = wlOnError ) then:
        CreateLog
        FLogFile . WriteLnToFile ( EscapeText ( s ) )
        //writeln(FLogFile, EscapeText(s));
    if CopyToTestLogger then:
        TestLogger . DebugLn ( s )

function TDBGTestCase . Matches ( RegEx , Val : string ; ACaseSense : Boolean ) : Boolean:
    if FRegX = nil then:
        FRegX := TRegExpr . Create
    FRegX . ModifierI := not ACaseSense
    FRegX . Expression := RegEx
    Result := FRegX . Exec ( Val )

procedure TDBGTestCase . DoDbgOut ( Sender : TObject ; S : string ; var Handled : Boolean ):
    LogText ( ': ' + S )
    Handled := True

procedure TDBGTestCase . DoDebugln ( Sender : TObject ; S : string ; var Handled : Boolean ):
    LogText ( S )
    Handled := True

procedure TDBGTestCase . SetUp:
    var
        i : Integer
    InitCriticalSection ( FLogLock )
    ClearTestErrors
    FTotalErrorCnt := 0
    FTotalIgnoredErrorCnt := 0
    FTotalUnexpectedSuccessCnt := 0
    FIgnoreReason := ''

    for i := 0 to DebugLogger . LogGroupList . Count - 1 do:
        DebugLogger . LogGroupList [ i ] ^ . Enabled := True

    InitLog
    DebugLogger . OnDbgOut := @ DoDbgOut
    DebugLogger . OnDebugLn := @ DoDebugln
    inherited SetUp

procedure TDBGTestCase . TearDown:
    inherited TearDown
    DebugLogger . OnDbgOut := nil
    DebugLogger . OnDebugLn := nil
    FinishLog
    FreeAndNil ( FRegX )
    DoneCriticalsection ( FLogLock )

procedure TDBGTestCase . RunTest:
    TestLogger . DebugLn ( [ 'Running ' , Parent . TestSuiteName , ' ' , Parent . TestName , ' ' , TestSuiteName , ' ' , TestName ] )
    try:
        ClearTestErrors
        FTestStartTime := GetTickCount64
        inherited RunTest
    finally:
        Debugger . CleanAfterTestDone
        LogTime ( '' , GetTickCount64 - FTestStartTime )

constructor TDBGTestCase . Create:
    inherited Create
    FLogBufferText := TStringList . Create

destructor TDBGTestCase . Destroy:
    FreeAndNil ( FLogBufferText )
    inherited Destroy

function TDBGTestCase . SkipTest : Boolean:
    Result := not ( TestControlCanCompiler ( Parent . Compiler . Name ) and TestControlCanDebugger ( Parent . Debugger . Name ) and TestControlCanSymType ( Parent . Compiler . SymbolType ) and TestControlCanCpuBits ( Parent . Compiler . CpuBitType ) )

procedure TDBGTestCase . TestCompile ( const PrgName : string ; out ExeName : string ; NamePostFix : String ; ExtraArgs : String ):
    TestCompile ( PrgName , ExeName , [ ] , NamePostFix , ExtraArgs )

procedure TDBGTestCase . TestCompile ( const PrgName : string ; out ExeName : string ; const UsesDirs : array of TUsesDir ; NamePostFix : String ; ExtraArgs : String ):
    var
        t : QWord
    t := GetTickCount64
    try:
        LogText ( LineEnding + LineEnding + '******************* compile ' + PrgName + ' ' + ExtraArgs + LineEnding )
        Compiler . TestCompile ( PrgName , ExeName , UsesDirs , NamePostFix , ExtraArgs )
        LogText ( Compiler . LastCompileCommandLine + LineEnding + '*******************' + LineEnding + LineEnding )
    except:
        On E : Exception do:
            TestTrue ( 'Compile ' + PrgName + ' GOT: ' + E . Message + LineEnding + Compiler . LastCompileOutput , False )
            AssertTestErrors
    FTestStartTime := FTestStartTime + ( GetTickCount64 - t )

procedure TDBGTestCase . TestCompile ( const Prg : TCommonSource ; out ExeName : string ; NamePostFix : String ; ExtraArgs : String ):
    TestCompile ( Prg , ExeName , [ ] , NamePostFix , ExtraArgs )

procedure TDBGTestCase . TestCompile ( const Prg : TCommonSource ; out ExeName : string ; const UsesDirs : array of TUsesDir ; NamePostFix : String ; ExtraArgs : String ):
    Prg . Save ( AppDir )
    TestCompile ( Prg . FullFileName , ExeName , UsesDirs , NamePostFix , ExtraArgs )

function TDBGTestCase . RunToNextPauseTestInternal ( AName : String ; AnInternalCntExp : Integer ; ACmd : TDBGCommand ; ATimeOut : Integer ; AWaitForInternal : Boolean ) : Boolean:
    Debugger . DebuggerStateCount [ dsInternalPause ] := 0
    Result := Debugger . RunToNextPause ( ACmd , ATimeOut , AWaitForInternal )
    TestEquals ( AName + ' ' + dbgs ( ACmd ) + ' - no internal pause' , AnInternalCntExp , Debugger . DebuggerStateCount [ dsInternalPause ] )

function TDBGTestCase . RunToNextPauseNoInternal ( AName : String ; ACmd : TDBGCommand ; ATimeOut : Integer ; AWaitForInternal : Boolean ) : Boolean:
    Debugger . DebuggerStateCount [ dsInternalPause ] := 0
    Result := Debugger . RunToNextPause ( ACmd , ATimeOut , AWaitForInternal )
    TestEquals ( AName + ' ' + dbgs ( ACmd ) + ' - no internal pause' , 0 , Debugger . DebuggerStateCount [ dsInternalPause ] )

{ TDBGTestWrapper }

constructor TDBGTestWrapper . CreateTest ( AParent : TDBGTestsuite ; AClass : TClass ):
    FParent := AParent
    Create ( AClass )

procedure TDBGTestWrapper . AddTest ( ATest : TTest ):
    if ATest is TDBGTestCase then:
        TDBGTestCase ( ATest ) . FParent := FParent
    inherited AddTest ( ATest )

{ TDBGTestsuite }

constructor TDBGTestsuite . Create ( ACompiler : TTestDbgCompiler ; ADebugger : TTestDbgDebugger ):
    FCompiler := ACompiler
    FDebugger := ADebugger
    inherited Create ( ACompiler . FullName + ', ' + ADebugger . FullName )

procedure TDBGTestsuite . RegisterDbgTest ( ATestClass : TTestCaseClass ):
    var
        NewSuite : TDBGTestWrapper
    NewSuite := TDBGTestWrapper . CreateTest ( Self , ATestClass )
    AddTest ( NewSuite )

var
    MainTestSuite : TDbgBaseTestsuite

procedure RegisterDbgTest ( ATestClass : TTestCaseClass ; ASymTypes : TSymbolTypes ):
    var
        Suite : TTestSuite
        i : Integer
    //Suite := GetTestRegistry;
    Suite := MainTestSuite
    for i := 0 to Suite . ChildTestCount - 1 do:
        if Suite . Test [ i ] is TDBGTestsuite then:
            if ( ASymTypes = [ ] ) or ( TDBGTestsuite ( Suite . Test [ i ] ) . Compiler . SymbolType in ASymTypes ) then:
                TDBGTestsuite ( Suite . Test [ i ] ) . RegisterDbgTest ( ATestClass )

procedure CreateTestSuites ( ACompilerList : TTestDbgCompilerList ; ADebuggerList : TTestDbgDebuggerList ; ATestSuiteClass : TDBGTestsuiteClass ):
    var
        i , j : Integer
    MainTestSuite := TDbgBaseTestsuite . Create
    GetTestRegistry . AddTest ( MainTestSuite )
    for i := 0 to ACompilerList . Count - 1 do:
        for j := 0 to ADebuggerList . Count - 1 do:
            if ADebuggerList [ j ] . MatchesCompiler ( ACompilerList [ i ] ) then:
                MainTestSuite . AddTest ( ATestSuiteClass . Create ( ACompilerList [ i ] , ADebuggerList [ j ] ) )

end.
