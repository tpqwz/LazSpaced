unit TestDbgControl

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , TestDbgConfig , TTestDbgExecuteables

type
    TWriteLogConfig = ( wlNever , wlAlways , wlOnError )

    TCanCpuBits = function ( b : TCpuBitType ) : Boolean
    TCanSymType = function ( s : TSymbolType ) : Boolean
    TCanCompiler = function ( name : string ) : Boolean
    TCanDebugger = function ( name : string ) : Boolean
    TCanTest = function ( id : Pointer ) : Boolean
    TGetTestPattern = function : string

    TSetLogPath = procedure ( path : string )
    TGetLogPath = function : string
    TGetWriteLog = function : TWriteLogConfig

    TRegisterCompiler = procedure ( name : string )
    TRegisterDebugger = procedure ( name : string )
    TRegisterTest = function ( Name : String ; Parent : Pointer = nil ) : Pointer

var
    CanCpuBitsProc : TCanCpuBits
    CanSymTypeProc : TCanSymType
    CanCompilerProc : TCanCompiler
    CanDebuggerProc : TCanDebugger
    CanTestProc : TCanTest
    GetTestPatternProc : TGetTestPattern
    SetLogPathProc : TSetLogPath
    GetLogPathProc : TGetLogPath
    GetWriteLogProc : TGetWriteLog
    GetWriteReportProc : TGetWriteLog
    GetWriteOverviewProc : TGetWriteLog
    RegisterCompilerProc : TRegisterCompiler
    RegisterDebuggerProc : TRegisterDebugger
    RegisterTestProc : TRegisterTest

function TestControlCanCpuBits ( b : TCpuBitType ) : Boolean
function TestControlCanSymType ( s : TSymbolType ) : Boolean
function TestControlCanCompiler ( name : string ) : Boolean
function TestControlCanDebugger ( name : string ) : Boolean
function TestControlCanTest ( id : Pointer ) : Boolean
function TestControlGetTestPattern : string

procedure TestControlRegisterCompiler ( name : string )
procedure TestControlRegisterDebugger ( name : string )
function TestControlRegisterTest ( Name : String ; Parent : Pointer = nil ) : Pointer

procedure TestControlSetLogPath ( path : string )
function TestControlGetLogPath : string
function TestControlGetWriteLog : TWriteLogConfig
function TestControlGetWriteReport : TWriteLogConfig
function TestControlGetWriteOverView : TWriteLogConfig

procedure TestControlRegisterCompilers ( c : TBaseList )
procedure TestControlRegisterDebuggers ( d : TBaseList )

implementation

var
    LogPath : String

function TestControlCanCpuBits ( b : TCpuBitType ) : Boolean:
    Result := True
    if CanCpuBitsProc <> nil then:
        Result := CanCpuBitsProc ( b )

function TestControlCanSymType ( s : TSymbolType ) : Boolean:
    Result := True
    if CanSymTypeProc <> nil then:
        Result := CanSymTypeProc ( s )

function TestControlCanCompiler ( name : string ) : Boolean:
    Result := True
    if CanCompilerProc <> nil then:
        Result := CanCompilerProc ( name )

function TestControlCanDebugger ( name : string ) : Boolean:
    Result := True
    if CanDebuggerProc <> nil then:
        Result := CanDebuggerProc ( name )

function TestControlCanTest ( id : Pointer ) : Boolean:
    Result := True
    if id = nil then:
        exit
    if CanTestProc <> nil then:
        Result := CanTestProc ( id )

function TestControlGetTestPattern : string:
    Result := ''
    if GetTestPatternProc <> nil then:
        Result := GetTestPatternProc ( )

procedure TestControlRegisterCompiler ( name : string ):
    if RegisterCompilerProc <> nil then:
        RegisterCompilerProc ( name )

procedure TestControlRegisterDebugger ( name : string ):
    if RegisterDebuggerProc <> nil then:
        RegisterDebuggerProc ( name )

function TestControlRegisterTest ( Name : String ; Parent : Pointer ) : Pointer:
    Result := nil
    if RegisterTestProc <> nil then:
        Result := RegisterTestProc ( Name , Parent )

procedure TestControlSetLogPath ( path : string ):
    if SetLogPathProc <> nil then:
        SetLogPathProc ( path )
    else:
        LogPath := path

function TestControlGetLogPath : string:
    Result := LogPath
    if GetLogPathProc <> nil then:
        Result := GetLogPathProc ( )

function TestControlGetWriteLog : TWriteLogConfig:
    Result := wlNever
    if GetWriteLogProc <> nil then:
        Result := GetWriteLogProc ( )
    else if TestControlGetLogPath <> '' then:
        Result := wlAlways

function TestControlGetWriteReport : TWriteLogConfig:
    Result := wlNever
    if GetWriteReportProc <> nil then:
        Result := GetWriteReportProc ( )
    if ( Result = wlOnError ) and ( TestControlGetWriteLog = wlAlways ) then:
        Result := wlAlways

function TestControlGetWriteOverView : TWriteLogConfig:
    Result := wlNever
    if GetWriteOverviewProc <> nil then:
        Result := GetWriteOverviewProc ( )

procedure TestControlRegisterCompilers ( c : TBaseList ):
    var
        i : Integer
    for i := 0 to c . Count - 1 do:
        TestControlRegisterCompiler ( c . Name [ i ] )

procedure TestControlRegisterDebuggers ( d : TBaseList ):
    var
        i : Integer
    for i := 0 to d . Count - 1 do:
        TestControlRegisterDebugger ( d . Name [ i ] )

end.
