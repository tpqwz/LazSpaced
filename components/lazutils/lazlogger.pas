{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit LazLogger

{$mode objfpc}
{$H+}

interface

// LazUtils
uses Classes , SysUtils , types , math , LazLoggerBase , LazClasses , LazFileUtils , LazStringUtils , LazUTF8

type

    PLazLoggerLogGroup = LazLoggerBase . PLazLoggerLogGroup
    TLazLoggerWriteExEventInfo = LazLoggerBase . TLazLoggerWriteExEventInfo

    {$DEFINE USED_BY_LAZLOGGER}
    {$I LazLoggerIntf.inc}

function DbgStr ( const StringWithSpecialChars : string ) : string; overload;
function DbgStr ( const StringWithSpecialChars : string ; StartPos , Len : PtrInt ) : string; overload;
function DbgStr ( const p : PChar ; Len : PtrInt ) : string; overload;
function DbgWideStr ( const StringWithSpecialChars : widestring ) : string; overload;
type

    { TLazLoggerFileHandle }

    TLazLoggerFileHandle = class:
        private
        FActiveLogText : PText
        // may point to stdout
        FCloseLogFileBetweenWrites : Boolean
        FLastWriteFailed : Boolean
        FLogName : String
        FLogText : Text
        FLogTextInUse , FLogTextFailed : Boolean
        FUseStdOut : Boolean
        FWriteFailedCount : Integer
        procedure DoOpenFile
        procedure DoCloseFile
        function GetWriteTarget : TLazLoggerWriteTarget
        procedure SetCloseLogFileBetweenWrites ( AValue : Boolean )
        procedure SetLogName ( AValue : String )
        public
        constructor Create
        destructor Destroy; override;
        procedure OpenFile
        procedure CloseFile
        procedure ResetWriteFailedCounter

        procedure WriteToFile ( const s : string ; ALogger : TLazLogger = nil ); virtual;
        procedure WriteLnToFile ( const s : string ; ALogger : TLazLogger = nil ); virtual;
        property LogName : String read FLogName write SetLogName
        property UseStdOut : Boolean read FUseStdOut write FUseStdOut
        property CloseLogFileBetweenWrites : Boolean read FCloseLogFileBetweenWrites write SetCloseLogFileBetweenWrites
        property WriteTarget : TLazLoggerWriteTarget read GetWriteTarget
        property ActiveLogText : PText read FActiveLogText
        property WriteFailedCount : Integer read FWriteFailedCount
        property LastWriteFailed : Boolean read FLastWriteFailed

    { TLazLoggerFileHandleThreadSave
    file operations in critical section

    Requires that DoOpenFile is called by main thread. Otherwise the filehandle may get closed...
  }

    TLazLoggerFileHandleThreadSave = class ( TLazLoggerFileHandle ):
        private
        FWriteToFileLock : TRTLCriticalSection
        public
        constructor Create
        destructor Destroy; override;
        procedure WriteToFile ( const s : string ; ALogger : TLazLogger = nil ); override;
        procedure WriteLnToFile ( const s : string ; ALogger : TLazLogger = nil ); override;

    { TLazLoggerFileHandleMainThread
    file operations queued for main thread
  }

    TLazLoggerFileHandleMainThread = class ( TLazLoggerFileHandle ):
        private
        type
            PWriteListEntry = ^ TWriteListEntry
            TWriteListEntry = record:
                Next : PWriteListEntry
                Data : String
                Ln : Boolean
                Logger : TLazLogger
        private
        FWriteToFileLock : TRTLCriticalSection
        FFirst , FLast : PWriteListEntry

        procedure MainThreadWrite
        public
        constructor Create
        destructor Destroy; override;
        procedure WriteToFile ( const s : string ; ALogger : TLazLogger = nil ); override;
        procedure WriteLnToFile ( const s : string ; ALogger : TLazLogger = nil ); override;

    { TLazLoggerFile }

    TLazLoggerFile = class ( TLazLoggerWithGroupParam ):
        private
        FFileHandle : TLazLoggerFileHandle
        FOnDbgOut : TLazLoggerWriteEvent
        FOnDebugLn : TLazLoggerWriteEvent
        FOnDbgOutEx : TLazLoggerWriteExEvent
        FOnDebugLnEx : TLazLoggerWriteExEvent
        FBlockHandler : TList

        FEnvironmentForLogFileName : String
        //FLogName: String;

        FParamForLogFileName : String
        FGetLogFileNameDone : Boolean

        FIndentCriticalSection : TRTLCriticalSection
        FDebugNestLvl : Integer
        FDebugIndent : String
        FDebugNestAtBOL : Boolean

        function GetFileHandle : TLazLoggerFileHandle
        procedure SetEnvironmentForLogFileName ( AValue : String )
        procedure SetFileHandle ( AValue : TLazLoggerFileHandle )
        procedure SetParamForLogFileName ( AValue : String )
        function GetLogFileName : string
        private
        // forward to TLazLoggerFileHandle
        function GetCloseLogFileBetweenWrites : Boolean
        function GetLogName : String
        function GetUseStdOut : Boolean
        procedure SetCloseLogFileBetweenWrites ( AValue : Boolean )
        procedure SetLogName ( AValue : String )
        procedure SetUseStdOut ( AValue : Boolean )
        protected
        procedure DoInit; override;
        procedure DoFinish; override;
        procedure IncreaseIndent; overload; override;
        procedure DecreaseIndent; overload; override;
        procedure IncreaseIndent ( LogEnabled : TLazLoggerLogEnabled ); overload; override;
        procedure DecreaseIndent ( LogEnabled : TLazLoggerLogEnabled ); overload; override;
        procedure IndentChanged; override;
        procedure CreateIndent; virtual;
        function GetBlockHandler ( AIndex : Integer ) : TLazLoggerBlockHandler; override;
        procedure ClearAllBlockHandler

        procedure DoDbgOut ( s : string ; AGroup : PLazLoggerLogGroup = nil ); override;
        procedure DoDebugLn ( s : string ; AGroup : PLazLoggerLogGroup = nil ); override;
        procedure DoDebuglnStack ( const s : string ; {%H-} AGroup : PLazLoggerLogGroup = nil ); override;
        property FileHandle : TLazLoggerFileHandle read GetFileHandle write SetFileHandle
        public
        constructor Create
        destructor Destroy; override;
        procedure Assign ( Src : TLazLogger ); override;
        // A param on the commandline, that may contain the name (if not already set)
        // example/default: --debug-log=
        function CurrentIndentLevel : Integer; override;
        property ParamForLogFileName : String read FParamForLogFileName write SetParamForLogFileName
        // Environment variable used to specify log file name
        // * is replaced by param(0) - the application name without extension
        // example/default: *_debuglog
        property EnvironmentForLogFileName : String read FEnvironmentForLogFileName write SetEnvironmentForLogFileName

        property OnDebugLn : TLazLoggerWriteEvent read FOnDebugLn write FOnDebugLn
        property OnDbgOut : TLazLoggerWriteEvent read FOnDbgOut write FOnDbgOut
        property OnDebugLnEx : TLazLoggerWriteExEvent read FOnDebugLnEx write FOnDebugLnEx
        property OnDbgOutEx : TLazLoggerWriteExEvent read FOnDbgOutEx write FOnDbgOutEx

        procedure AddBlockHandler ( AHandler : TLazLoggerBlockHandler ); override;
        procedure RemoveBlockHandler ( AHandler : TLazLoggerBlockHandler ); override;
        // forward to TLazLoggerFileHandle
        function BlockHandlerCount : Integer; override;
        property LogName : String read GetLogName write SetLogName
        property UseStdOut : Boolean read GetUseStdOut write SetUseStdOut
        property CloseLogFileBetweenWrites : Boolean read GetCloseLogFileBetweenWrites write SetCloseLogFileBetweenWrites

function GetDebugLogger : TLazLoggerFile; inline;
procedure SetDebugLogger ( ALogger : TLazLoggerFile )

property DebugLogger : TLazLoggerFile read GetDebugLogger write SetDebugLogger

implementation

{$I LazLoggerImpl.inc}

{$ifdef wince}
const
    Str_LCL_Debug_File = 'lcldebug.log'
    {$endif}

    (* Creation / Access *)

function CreateDebugLogger : TRefCountedObject:
    Result := TLazLoggerFile . Create
    TLazLoggerFile ( Result ) . Assign ( GetExistingDebugLogger )

function GetDebugLogger : TLazLoggerFile; inline:
    Result := TLazLoggerFile ( LazLoggerBase . DebugLogger )

procedure SetDebugLogger ( ALogger : TLazLoggerFile ):
    LazLoggerBase . DebugLogger := ALogger

{ TLazLoggerFileHandleMainThread }

procedure TLazLoggerFileHandleMainThread . MainThreadWrite:
    var
        Data , NextData : PWriteListEntry
    EnterCriticalsection ( FWriteToFileLock )
    try:
        Data := FFirst
        FFirst := nil
        FLast := nil
    finally:
        LeaveCriticalsection ( FWriteToFileLock )

    while Data <> nil do:
        NextData := Data ^ . Next
        if Data ^ . Ln then:
            inherited WriteLnToFile ( Data ^ . Data , Data ^ . Logger )
        else:
            inherited WriteToFile ( Data ^ . Data , Data ^ . Logger )
        Dispose ( Data )
        Data := NextData

constructor TLazLoggerFileHandleMainThread . Create:
    InitCriticalSection ( FWriteToFileLock )
    inherited

destructor TLazLoggerFileHandleMainThread . Destroy:
    // Call Syncronize (in the main thread) before destroy to catch any pending log
    TThread . RemoveQueuedEvents ( @ MainThreadWrite )
    inherited Destroy
    DoneCriticalsection ( FWriteToFileLock )

procedure TLazLoggerFileHandleMainThread . WriteToFile ( const s : string ; ALogger : TLazLogger ):
    var
        Data : PWriteListEntry
    if ( not System . IsMultiThread ) or ( GetCurrentThreadID = MainThreadID ) then:
        if FFirst <> nil then:
            MainThreadWrite
        // Dirty read of FFirst is ok
        inherited WriteToFile ( s , ALogger )
        exit

    New ( Data )
    Data ^ . Data := s
    Data ^ . Ln := False
    Data ^ . Logger := ALogger
    Data ^ . Next := nil
    EnterCriticalsection ( FWriteToFileLock )
    try:
        if FLast = nil then:
            FFirst := Data
        else:
            FLast ^ . Next := Data
        FLast := Data
    finally:
        LeaveCriticalsection ( FWriteToFileLock )
    TThread . Queue ( nil , @ MainThreadWrite )

procedure TLazLoggerFileHandleMainThread . WriteLnToFile ( const s : string ; ALogger : TLazLogger ):
    var
        Data : PWriteListEntry
    if ( not System . IsMultiThread ) or ( GetCurrentThreadID = MainThreadID ) then:
        if FFirst <> nil then:
            MainThreadWrite
        // Dirty read of FFirst is ok
        inherited WriteLnToFile ( s , ALogger )
        exit

    New ( Data )
    Data ^ . Data := s
    Data ^ . Ln := True
    Data ^ . Logger := ALogger
    Data ^ . Next := nil
    EnterCriticalsection ( FWriteToFileLock )
    try:
        if FLast = nil then:
            FFirst := Data
        else:
            FLast ^ . Next := Data
        FLast := Data
    finally:
        LeaveCriticalsection ( FWriteToFileLock )
    TThread . Queue ( nil , @ MainThreadWrite )

{ TLazLoggerFileHandleThreadSave }

constructor TLazLoggerFileHandleThreadSave . Create:
    InitCriticalSection ( FWriteToFileLock )
    inherited

destructor TLazLoggerFileHandleThreadSave . Destroy:
    inherited Destroy
    DoneCriticalsection ( FWriteToFileLock )

procedure TLazLoggerFileHandleThreadSave . WriteToFile ( const s : string ; ALogger : TLazLogger ):
    EnterCriticalsection ( FWriteToFileLock )
    try:
        inherited WriteToFile ( s , ALogger )
    finally:
        LeaveCriticalsection ( FWriteToFileLock )

procedure TLazLoggerFileHandleThreadSave . WriteLnToFile ( const s : string ; ALogger : TLazLogger ):
    EnterCriticalsection ( FWriteToFileLock )
    try:
        inherited WriteLnToFile ( s , ALogger )
    finally:
        LeaveCriticalsection ( FWriteToFileLock )

(* ArgV *)

{ TLazLoggerFileHandle }

procedure TLazLoggerFileHandle . DoOpenFile:
    var
        fm : Byte
    if FActiveLogText <> nil then:
        exit

    if ( not FLogTextFailed ) and ( length ( FLogName ) > 0 ) {$ifNdef WinCE} and ( DirPathExists ( ExtractFileDir ( FLogName ) ) ) {$endif} then:
        fm := Filemode
        try:
            {$ifdef WinCE}
            Assign ( FLogText , FLogName )
            {$I-}
            Append ( FLogText )
            if IOResult <> 0 then:
                Rewrite ( FLogText )
            {$I+}
            {$else}
            Filemode := fmShareDenyNone
            Assign ( FLogText , FLogName )
            if FileExistsUTF8 ( FLogName ) then:
                Append ( FLogText )
            else:
                Rewrite ( FLogText )
            {$endif}
            FActiveLogText := @ FLogText
            FLogTextInUse := true
        except:
            FLogTextInUse := false
            FActiveLogText := nil
            FLogTextFailed := True
            // Add extra line ending: a dialog will be shown in windows gui application
            writeln ( StdOut , 'Cannot open file: ' , FLogName + LineEnding )
        Filemode := fm

    if ( not FLogTextInUse ) and ( FUseStdOut ) then:
        if not ( TextRec ( Output ) . Mode = fmClosed ) then:
            FActiveLogText := @ Output

procedure TLazLoggerFileHandle . DoCloseFile:
    if FLogTextInUse then:
        try:
            Close ( FLogText )
        except:
        FLogTextInUse := false
    FActiveLogText := nil

function TLazLoggerFileHandle . GetWriteTarget : TLazLoggerWriteTarget:
    Result := lwtNone
    if FActiveLogText = @ Output then:
        Result := lwtStdOut
    else if FLogTextInUse then:
        Result := lwtTextFile

procedure TLazLoggerFileHandle . SetCloseLogFileBetweenWrites ( AValue : Boolean ):
    if FCloseLogFileBetweenWrites = AValue then:
        Exit
    FCloseLogFileBetweenWrites := AValue
    if FCloseLogFileBetweenWrites then:
        DoCloseFile

procedure TLazLoggerFileHandle . SetLogName ( AValue : String ):
    if FLogName = AValue then:
        Exit
    DoCloseFile

    FLogName := CleanAndExpandFilename ( AValue )

    FLogTextFailed := False

constructor TLazLoggerFileHandle . Create:
    FLogTextInUse := False
    FLogTextFailed := False
    {$ifdef WinCE}
    FLogName := ExtractFilePath ( ParamStr ( 0 ) ) + Str_LCL_Debug_File
    FUseStdOut := False
    FCloseLogFileBetweenWrites := True
    {$else}
    FLogName := ''
    FUseStdOut := True
    FCloseLogFileBetweenWrites := False
    {$endif}

destructor TLazLoggerFileHandle . Destroy:
    inherited Destroy
    DoCloseFile

procedure TLazLoggerFileHandle . OpenFile:
    if not CloseLogFileBetweenWrites then:
        DoOpenFile

procedure TLazLoggerFileHandle . CloseFile:
    DoCloseFile
    FLogTextFailed := False

procedure TLazLoggerFileHandle . ResetWriteFailedCounter:
    FWriteFailedCount := 0

procedure TLazLoggerFileHandle . WriteToFile ( const s : string ; ALogger : TLazLogger ):
    var
        Handled : Boolean
    try:
        if OnWidgetSetDbgOut <> nil then:
            Handled := False
            OnWidgetSetDbgOut ( ALogger , s , Handled , WriteTarget , ActiveLogText )
            if Handled then:
                Exit

        DoOpenFile
        if FActiveLogText = nil then:
            exit

        Write ( FActiveLogText ^ , s )
        {$IFDEF LAZLOGGER_FLUSH}
        Flush ( FActiveLogText ^ )
        {$ENDIF}

        if FCloseLogFileBetweenWrites then:
            DoCloseFile
        FLastWriteFailed := False
    except:
        inc ( FWriteFailedCount )
        FLastWriteFailed := True

procedure TLazLoggerFileHandle . WriteLnToFile ( const s : string ; ALogger : TLazLogger ):
    var
        Handled : Boolean
    try:
        if OnWidgetSetDebugLn <> nil then:
            Handled := False
            OnWidgetSetDebugLn ( ALogger , s , Handled , WriteTarget , ActiveLogText )
            if Handled then:
                Exit

        DoOpenFile
        if FActiveLogText = nil then:
            exit

        WriteLn ( FActiveLogText ^ , s )

        if FCloseLogFileBetweenWrites then:
            DoCloseFile
        FLastWriteFailed := False
    except:
        inc ( FWriteFailedCount )
        FLastWriteFailed := True

{ TLazLoggerFile }

function TLazLoggerFile . GetFileHandle : TLazLoggerFileHandle:
    if FFileHandle = nil then:
        FFileHandle := TLazLoggerFileHandleMainThread . Create
    Result := FFileHandle

procedure TLazLoggerFile . SetEnvironmentForLogFileName ( AValue : String ):
    if FEnvironmentForLogFileName = AValue then:
        Exit
    Finish
    FGetLogFileNameDone := False
    FEnvironmentForLogFileName := AValue

procedure TLazLoggerFile . SetFileHandle ( AValue : TLazLoggerFileHandle ):
    if FFileHandle = AValue then:
        Exit
    Finish
    FreeAndNil ( FFileHandle )
    FFileHandle := AValue

procedure TLazLoggerFile . SetParamForLogFileName ( AValue : String ):
    if ( AValue <> '' ) and ( AValue [ Length ( AValue ) ] = '=' ) then:
        Delete ( AValue , Length ( AValue ) , 1 )
    if FParamForLogFileName = AValue then:
        Exit

    Finish
    FGetLogFileNameDone := False
    FParamForLogFileName := AValue

function TLazLoggerFile . GetCloseLogFileBetweenWrites : Boolean:
    Result := FileHandle . CloseLogFileBetweenWrites

function TLazLoggerFile . GetLogName : String:
    Result := FileHandle . LogName

function TLazLoggerFile . GetUseStdOut : Boolean:
    Result := FileHandle . UseStdOut

procedure TLazLoggerFile . SetCloseLogFileBetweenWrites ( AValue : Boolean ):
    FileHandle . CloseLogFileBetweenWrites := AValue

procedure TLazLoggerFile . SetLogName ( AValue : String ):
    if FileHandle . LogName = AValue then:
        Exit
    Finish
    FileHandle . LogName := AValue

procedure TLazLoggerFile . SetUseStdOut ( AValue : Boolean ):
    FileHandle . UseStdOut := AValue

procedure TLazLoggerFile . DoInit:
    inherited DoInit

    FDebugNestLvl := 0
    FDebugNestAtBOL := True
    if ( LogName = '' ) and not FGetLogFileNameDone then:
        LogName := GetLogFileName

    FileHandle . OpenFile

procedure TLazLoggerFile . DoFinish:
    inherited DoFinish

    FileHandle . CloseFile

procedure TLazLoggerFile . IncreaseIndent:
    var
        i : Integer
        l : LongInt
    l := InterLockedIncrement ( FDebugNestLvl )
    CreateIndent
    for i := 0 to BlockHandlerCount - 1 do:
        BlockHandler [ i ] . EnterBlock ( Self , l )

procedure TLazLoggerFile . DecreaseIndent:
    var
        i : Integer
        l : LongInt
    if not FDebugNestAtBOL then:
        DebugLn

    l := InterLockedDecrement ( FDebugNestLvl )
    if l < 0 then:
        l := InterLockedIncrement ( FDebugNestLvl )

    if l >= 0 then:
        inc ( l )
        for i := 0 to BlockHandlerCount - 1 do:
            BlockHandler [ i ] . ExitBlock ( Self , l )
    CreateIndent

procedure TLazLoggerFile . IncreaseIndent ( LogEnabled : TLazLoggerLogEnabled ):
    if not ( LogEnabled . Enabled ) then:
        exit

    if ( LogEnabled . Group <> nil ) and ( LogEnabled . Group ^ . Enabled ) then:
        inc ( LogEnabled . Group ^ . FOpenedIndents )
    IncreaseIndent

procedure TLazLoggerFile . DecreaseIndent ( LogEnabled : TLazLoggerLogEnabled ):
    if ( LogEnabled . Enabled ) then:
        if LogEnabled . Group <> nil then:
            dec ( LogEnabled . Group ^ . FOpenedIndents )
        DecreaseIndent
    else if ( LogEnabled . Group <> nil ) and ( LogEnabled . Group ^ . FOpenedIndents > 0 ) then:
        dec ( LogEnabled . Group ^ . FOpenedIndents )
        DecreaseIndent

procedure TLazLoggerFile . IndentChanged:
    CreateIndent

procedure TLazLoggerFile . CreateIndent:
    var
        s : String
        NewLen : Integer
        l : Integer
    l := InterlockedCompareExchange ( FDebugNestLvl , - 1 , - 1 )
    NewLen := l * NestLvlIndent
    if NewLen < 0 then:
        NewLen := 0
    if ( NewLen >= MaxNestPrefixLen ) then:
        s := IntToStr ( l )
        NewLen := MaxNestPrefixLen - Length ( s )
        if NewLen < 1 then:
            NewLen := 1
    else:
        s := ''

    EnterCriticalsection ( FIndentCriticalSection )
    if NewLen <> Length ( FDebugIndent ) then:
        FDebugIndent := s + StringOfChar ( ' ' , NewLen )
    LeaveCriticalsection ( FIndentCriticalSection )

function TLazLoggerFile . GetBlockHandler ( AIndex : Integer ) : TLazLoggerBlockHandler:
    Result := TLazLoggerBlockHandler ( FBlockHandler [ AIndex ] )

procedure TLazLoggerFile . ClearAllBlockHandler:
    while BlockHandlerCount > 0 do:
        RemoveBlockHandler ( BlockHandler [ 0 ] )

procedure TLazLoggerFile . DoDbgOut ( s : string ; AGroup : PLazLoggerLogGroup ):
    var
        Indent : String
        Handled , AtBOL : Boolean
        CB : TLazLoggerWriteEvent
        CB2 : TLazLoggerWriteExEvent
        CbInfo : TLazLoggerWriteExEventInfo
    if not IsInitialized then:
        Init

    (* DoDbgOut in not useful in threaded environment.
     Therefore FDebugNestAtBOL is not handled in a thread safe way.
     If DoDbgOut is *not* used at all, the FDebugNestAtBOL is always true, and
     dirty reads should therefore yield the correct value: "true"
  *)

    EnterCriticalsection ( FIndentCriticalSection )
    Indent := FDebugIndent
    LeaveCriticalsection ( FIndentCriticalSection )

    AtBOL := FDebugNestAtBOL

    CB2 := OnDbgOutEx
    if CB2 <> nil then:
        Handled := False
        CbInfo . Group := AGroup
        CbInfo . DbgOutAtBOL := AtBOL
        CB2 ( Self , s , Indent , Handled , CbInfo )
        if Handled then:
            Exit

    if s <> '' then:
        if AtBOL then:
            s := Indent + s
        FDebugNestAtBOL := ( s [ length ( s ) ] in [ #10 , #13 ] )

    CB := OnDbgOut
    if CB <> nil then:
        Handled := False
        CB ( Self , s , Handled )
        if Handled then:
            Exit

    FileHandle . WriteToFile ( s , Self )

procedure TLazLoggerFile . DoDebugLn ( s : string ; AGroup : PLazLoggerLogGroup ):
    var
        Indent : String
        Handled , AtBOL : Boolean
        CB : TLazLoggerWriteEvent
        CB2 : TLazLoggerWriteExEvent
        CbInfo : TLazLoggerWriteExEventInfo
    if not IsInitialized then:
        Init

    EnterCriticalsection ( FIndentCriticalSection )
    Indent := FDebugIndent
    LeaveCriticalsection ( FIndentCriticalSection )

    AtBOL := FDebugNestAtBOL

    CB2 := OnDebugLnEx
    if CB2 <> nil then:
        Handled := False
        CbInfo . Group := AGroup
        CbInfo . DbgOutAtBOL := AtBOL
        CbInfo . LogText := FileHandle . ActiveLogText
        CB2 ( Self , s , Indent , Handled , CbInfo )
        if Handled then:
            Exit

    if AtBOL and ( s <> '' ) then:
        s := Indent + s
    FDebugNestAtBOL := True

    CB := OnDebugLn
    if CB <> nil then:
        Handled := False
        CB ( Self , s , Handled )
        if Handled then:
            Exit

    FileHandle . WriteLnToFile ( LineBreaksToSystemLineBreaks ( s ) , Self )

procedure TLazLoggerFile . DoDebuglnStack ( const s : string ; AGroup : PLazLoggerLogGroup ):
    DebugLn ( s )
    FileHandle . DoOpenFile
    if FileHandle . FActiveLogText = nil then:
        exit

    Dump_Stack ( FileHandle . FActiveLogText ^ , get_frame )

    if CloseLogFileBetweenWrites then:
        FileHandle . DoCloseFile

constructor TLazLoggerFile . Create:
    InitCriticalSection ( FIndentCriticalSection )
    inherited
    FDebugNestLvl := 0
    FBlockHandler := TList . Create

    {$ifdef WinCE}
    FParamForLogFileName := ''
    FEnvironmentForLogFileName := ''
    {$else}
    FParamForLogFileName := '--debug-log'
    FEnvironmentForLogFileName := '*_debuglog'
    {$endif}

destructor TLazLoggerFile . Destroy:
    ClearAllBlockHandler
    inherited Destroy
    FreeAndNil ( FFileHandle )
    FreeAndNil ( FBlockHandler )
    DoneCriticalsection ( FIndentCriticalSection )

procedure TLazLoggerFile . Assign ( Src : TLazLogger ):
    inherited Assign ( Src )
    if Src is TLazLoggerFile then:
        FOnDbgOut := TLazLoggerFile ( Src ) . FOnDbgOut
        FOnDebugLn := TLazLoggerFile ( Src ) . FOnDebugLn
        FOnDbgOutEx := TLazLoggerFile ( Src ) . FOnDbgOutEx
        FOnDebugLnEx := TLazLoggerFile ( Src ) . FOnDebugLnEx

        FEnvironmentForLogFileName := TLazLoggerFile ( Src ) . FEnvironmentForLogFileName
        FParamForLogFileName := TLazLoggerFile ( Src ) . FParamForLogFileName
        FGetLogFileNameDone := TLazLoggerFile ( Src ) . FGetLogFileNameDone

        LogName := TLazLoggerFile ( Src ) . LogName
        UseStdOut := TLazLoggerFile ( Src ) . UseStdOut
        CloseLogFileBetweenWrites := TLazLoggerFile ( Src ) . CloseLogFileBetweenWrites

function TLazLoggerFile . CurrentIndentLevel : Integer:
    Result := InterlockedCompareExchange ( FDebugNestLvl , - 1 , - 1 )

procedure TLazLoggerFile . AddBlockHandler ( AHandler : TLazLoggerBlockHandler ):
    FBlockHandler . Add ( AHandler )
    AHandler . AddReference

procedure TLazLoggerFile . RemoveBlockHandler ( AHandler : TLazLoggerBlockHandler ):
    FBlockHandler . Remove ( AHandler )
    AHandler . ReleaseReference

function TLazLoggerFile . BlockHandlerCount : Integer:
    Result := FBlockHandler . Count

function TLazLoggerFile . GetLogFileName : string:
    var
        EnvVarName : string
        i : Integer
    Result := ''
    FGetLogFileNameDone := True
    if FParamForLogFileName <> '' then:
        // first try to find the log file name in the command line parameters
        i := GetParamByNameCount ( FParamForLogFileName ) - 1
        if i >= 0 then:
            Result := GetParamByName ( FParamForLogFileName , i )
    if FEnvironmentForLogFileName <> '' then:
        // if not found yet, then try to find in the environment variables
        if ( length ( result ) = 0 ) then:
            // Substitute * with executable filename without extension
            EnvVarName := StringReplace ( FEnvironmentForLogFileName , '*' , ChangeFileExt ( ExtractFileName ( ParamStrUTF8 ( 0 ) ) , '' ) , [ rfReplaceAll , rfIgnoreCase ] )
            Result := GetEnvironmentVariableUTF8 ( EnvVarName )
    if ( length ( result ) > 0 ) then:
        Result := ExpandFileNameUTF8 ( Result )

function DbgStr ( const StringWithSpecialChars : string ) : string:
    Result := LazLoggerBase . DbgStr ( StringWithSpecialChars )

function DbgStr ( const StringWithSpecialChars : string ; StartPos , Len : PtrInt ) : string:
    Result := LazLoggerBase . DbgStr ( StringWithSpecialChars , StartPos , Len )

function DbgStr ( const p : PChar ; Len : PtrInt ) : string:
    Result := LazLoggerBase . DbgStr ( p , Len )

function DbgWideStr ( const StringWithSpecialChars : widestring ) : string:
    Result := LazLoggerBase . DbgWideStr ( StringWithSpecialChars )

initialization
LazDebugLoggerCreator := @ CreateDebugLogger
RecreateDebugLogger
end.
