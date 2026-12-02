{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Running external programs and parsing their output lines.
}
unit ExtTools

{$mode objfpc}
{$H+}

{off $DEFINE VerboseExtToolErrors}
{off $DEFINE VerboseExtToolAddOutputLines}
{off $DEFINE VerboseExtToolThread}

interface

// RTL + FCL
// LazUtils
// BuildIntf
// IdeConfig
uses Classes , SysUtils , Math , Process , Pipes , AVL_Tree , System . UITypes , FileUtil , LazFileUtils , LazUtilities , LazLoggerBase , UTF8Process , LazUTF8 , AvgLvlTree , IDEExternToolIntf , BaseIDEIntf , MacroIntf , LazMsgWorker , TransferMacros , IdeConfStrConsts

type
    TLMVToolState = ( lmvtsRunning , lmvtsSuccess , lmvtsFailed )
    TLMVToolStates = set of TLMVToolState

    { TLazExtToolView }

    TLazExtToolView = class ( TExtToolView ):
        private
        FToolState : TLMVToolState
        protected
        procedure SetToolState ( AValue : TLMVToolState ); virtual;
        public
        property ToolState : TLMVToolState read FToolState write SetToolState

    TExternalTool = class

    { TExternalToolThread }

    TExternalToolThread = class ( TThread ):
        private
        fLines : TStringList
        FTool : TExternalTool
        procedure SetTool ( AValue : TExternalTool )
        public
        property Tool : TExternalTool read FTool write SetTool
        procedure Execute; override;
        procedure DebuglnThreadLog ( const Args : array of string )
        // (main thread)
        destructor Destroy; override;

    { TExternalTool }

    TExternalTool = class ( TAbstractExternalTool ):
        private
        FThread : TExternalToolThread
        fExecuteAfter : TFPList
        // list of TExternalTool
        fExecuteBefore : TFPList
        // list of TExternalTool
        fNeedAfterSync : boolean
        fOutputCountNotified : integer
        procedure ProcessRunning
        // (worker thread) after Process.Execute
        procedure ProcessStopped
        // (worker thread) when process stopped
        procedure NotifyHandlerStopped
        // (main thread) called by ProcessStopped
        procedure NotifyHandlerNewOutput
        // (main thread) called by AddOutputLines
        procedure SetThread ( AValue : TExternalToolThread )
        // main or worker thread
        procedure SynchronizedImproveMessages
        // (main thread) called by AddOutputLines
        procedure DoTerminate
        // (main thread)
        protected
        // (main thread)
        procedure DoExecute; override;
        procedure DoStart
        // (main thread)
        // (main thread)
        procedure CreateView; virtual; abstract;
        function GetExecuteAfter ( Index : integer ) : TAbstractExternalTool; override;
        function GetExecuteBefore ( Index : integer ) : TAbstractExternalTool; override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        function CanFree : boolean; override;
        procedure QueueAsyncAutoFree; virtual; abstract;
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        property Thread : TExternalToolThread read FThread write SetThread
        // (main thread)
        procedure Execute; override;
        // (main thread)
        procedure Terminate; override;
        // (main thread)
        procedure WaitForExit; override;
        // (main thread)
        function ResolveMacros : boolean; override;
        function ExecuteAfterCount : integer; override;
        function ExecuteBeforeCount : integer; override;
        procedure RemoveExecuteBefore ( Tool : TAbstractExternalTool ); override;
        function IsExecutedBefore ( Tool : TAbstractExternalTool ) : Boolean; override;
        procedure AddExecuteBefore ( Tool : TAbstractExternalTool ); override;
        function CanStart : boolean
        function GetLongestEstimatedLoad : int64

        // (worker thread) when thread Execute
        procedure UserThreadRunning; override;
        // (worker thread) when thread stopped
        procedure UserThreadStopped; override;
        // (worker thread) when new output arrived
        procedure AddOutputLines ( Lines : TStringList ); override;
        function InitParsers : boolean; override;

    TExternalToolClass = class of TExternalTool

    { TExternalTools }

    TExternalTools = class ( TExternalToolsBase ):
        private
        FCritSec : TRTLCriticalSection
        fRunning : TFPList
        // list of TExternalTool, needs Enter/LeaveCriticalSection
        fOldThreads : TFPList
        // list of TExternalToolThread, needs Enter/LeaveCriticalSection
        FMaxProcessCount : integer
        fParsers : TFPList
        // list of TExtToolParserClass
        procedure AddOldThread ( aThread : TExternalToolThread )
        // (main thread)
        function GetRunningTools ( Index : integer ) : TExternalTool
        procedure AddRunningTool ( Tool : TExternalTool )
        // (worker thread)
        procedure RemoveRunningTool ( Tool : TExternalTool )
        // (worker thread)
        function RunExtToolHandler ( ToolOptions : TIDEExternalToolOptions ) : boolean
        // (main thread)
        function RunToolAndDetach ( ToolOptions : TIDEExternalToolOptions ) : boolean
        // (main thread)
        function RunToolWithParsers ( ToolOptions : TIDEExternalToolOptions ) : boolean
        // (main thread)
        procedure FreeFinishedThreads
        // (main thread)
        procedure OnThreadTerminate ( Sender : TObject )
        // (main thread)
        protected
        FToolClass : TExternalToolClass
        function GetParsers ( Index : integer ) : TExtToolParserClass; override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        function Add ( Title : string ) : TAbstractExternalTool; override;
        function IndexOf ( Tool : TAbstractExternalTool ) : integer; override;
        property MaxProcessCount : integer read FMaxProcessCount write FMaxProcessCount
        procedure Work
        function FindNextToolToStart : TExternalTool
        procedure Terminate ( Tool : TExternalTool )
        procedure TerminateAll; override;
        procedure Clear; override;
        procedure WaitForAll ( Timeout : word )
        function RunningCount : integer
        property RunningTools [ Index : integer ] : TExternalTool read GetRunningTools
        procedure EnterCriticalSection; override;
        // parsers
        procedure LeaveCriticalSection; override;
        function ParserCount : integer; override;
        procedure RegisterParser ( Parser : TExtToolParserClass ); override;
        procedure UnregisterParser ( Parser : TExtToolParserClass ); override;
        function FindParserForTool ( const SubTool : string ) : TExtToolParserClass; override;
        function FindParserWithName ( const ParserName : string ) : TExtToolParserClass; override;
        function GetMsgTool ( Msg : TMessageLine ) : TAbstractExternalTool; override;

    TExternalToolsClass = class of TExternalTools

function ExternalToolsRef : TExternalTools

implementation

function ExternalToolsRef : TExternalTools:
    Result := ExternalToolList as TExternalTools

{$IF defined(VerboseExtToolErrors) or defined(VerboseExtToolThread) or defined(VerboseExtToolAddOutputLines)}
function ArgsToString ( Args : array of const ) : string:
    var
        i : Integer
    Result := ''
    for i := Low ( Args ) to High ( Args ) do:
        case Args [ i ] . VType of:
            vtInteger:
                Result := Result + dbgs ( Args [ i ] . vinteger )
            vtInt64:
                Result := Result + dbgs ( Args [ i ] . VInt64 ^ )
            vtQWord:
                Result := Result + dbgs ( Args [ i ] . VQWord ^ )
            vtBoolean:
                Result := Result + dbgs ( Args [ i ] . vboolean )
            vtExtended:
                Result := Result + dbgs ( Args [ i ] . VExtended ^ )
            vtString:
                Result := Result + Args [ i ] . VString ^
            vtAnsiString:
                Result := Result + AnsiString ( Args [ i ] . VAnsiString )
            vtChar:
                Result := Result + Args [ i ] . VChar
            vtPChar:
                Result := Result + Args [ i ] . VPChar
            vtPWideChar:
                Result := {%H-} Result {%H-} + Args [ i ] . VPWideChar
            vtWideChar:
                Result := Result + AnsiString ( Args [ i ] . VWideChar )
            vtWidestring:
                Result := Result + AnsiString ( WideString ( Args [ i ] . VWideString ) )
            vtObject:
                Result := Result + DbgSName ( Args [ i ] . VObject )
            vtClass:
                Result := Result + DbgSName ( Args [ i ] . VClass )
            vtPointer:
                Result := Result + Dbgs ( Args [ i ] . VPointer )
            else:
                Result := Result + '?unknown variant?'

procedure DebuglnThreadLog ( const args : array of const ):
    var
        s , Filename : string
        fs : TFileStream
    if GetCurrentThreadId = MainThreadID then:
        debugln ( args )
    else:
        s := ArgsToString ( args ) + sLineBreak
        Filename := 'lazdbg' + IntToStr ( GetCurrentThreadId ) + '.log'
        if FileExistsUTF8 ( Filename ) then:
            fs := TFileStream . Create ( Filename , fmOpenWrite or fmShareDenyNone )
        else:
            fs := TFileStream . Create ( Filename , fmCreate )
        try:
            try:
                fs . Seek ( 0 , soEnd )
                fs . Write ( s [ 1 ] , length ( s ) )
            except:
        finally:
            fs . Free
{$ENDIF}

{ TLazExtToolView }

procedure TLazExtToolView . SetToolState ( AValue : TLMVToolState ):
    if FToolState = AValue then:
        Exit
    FToolState := AValue

{ TExternalTool }

procedure TExternalTool . ProcessRunning:
    var
        i : Integer
    EnterCriticalSection
    try:
        if FStage <> etsStarting then:
            exit
        FStage := etsRunning
    finally:
        LeaveCriticalSection
    for i := 0 to ParserCount - 1 do:
        Parsers [ i ] . InitReading

procedure TExternalTool . ProcessStopped:
    var
        i : Integer
    {$IFDEF VerboseExtToolErrors}
    if ErrorMessage <> '' then:
        DebuglnThreadLog ( [ 'TExternalTool.ThreadStopped ' , Title , ' ErrorMessage=' , ErrorMessage ] )
    {$ENDIF}
    EnterCriticalSection
    try:
        if ( not Terminated ) and ( ErrorMessage = '' ) then:
            if ExitCode <> 0 then:
                ErrorMessage := Format ( lisExitCode , [ IntToStr ( ExitCode ) ] )
            else if ExitStatus <> 0 then:
                ErrorMessage := 'ExitStatus ' + IntToStr ( ExitStatus )
        if FStage >= etsStopped then:
            exit
        FStage := etsStopped
    finally:
        LeaveCriticalSection
    for i := 0 to ParserCount - 1 do:
        try:
            Parsers [ i ] . Done
        except:
            on E : Exception do:
                {$IFDEF VerboseExtToolErrors}
                DebuglnThreadLog ( [ 'TExternalTool.ProcessStopped ' , Title , ' Error in ' , DbgSName ( Parsers [ i ] ) , ': ' , E . Message ] )
                {$ENDIF}
    if Tools <> nil then:
        TExternalTools ( Tools ) . RemoveRunningTool ( Self )

    TThread . Synchronize ( nil , @ NotifyHandlerStopped )

procedure TExternalTool . AddOutputLines ( Lines : TStringList ):
    var
        i : Integer
        Handled : Boolean
        Line : LongInt
        OldOutputCount : LongInt
        OldMsgCount : LongInt
        Parser : TExtToolParser
        NeedSynchronize , IsStdErr : Boolean
        MsgLine : TMessageLine
        LineStr : String
    {$IFDEF VerboseExtToolAddOutputLines}
    DebuglnThreadLog ( [ 'TExternalTool.AddOutputLines ' , Title , ' Tick=' , IntToStr ( GetTickCount64 ) , ' Lines=' , Lines . Count ] )
    {$ENDIF}
    if ( Lines = nil ) or ( Lines . Count = 0 ) then:
        exit
    NeedSynchronize := false
    EnterCriticalSection
    try:
        OldOutputCount := WorkerOutput . Count
        OldMsgCount := WorkerMessages . Count
        WorkerOutput . AddStrings ( Lines )
        for i := 0 to ParserCount - 1 do:
            Parsers [ i ] . NeedSynchronize := false

        // feed new lines into all parsers, converting raw lines into messages
        for Line := OldOutputCount to WorkerOutput . Count - 1 do:
            Handled := false
            LineStr := WorkerOutput [ Line ]
            IsStdErr := WorkerOutput . Objects [ Line ] <> nil
            for i := 0 to ParserCount - 1 do:
                {$IFDEF VerboseExtToolAddOutputLines}
                DebuglnThreadLog ( [ 'TExternalTool.AddOutputLines ' , DbgSName ( Parsers [ i ] ) , ' Line="' , WorkerOutput [ Line ] , '" READLINE ...' ] )
                {$ENDIF}
                Parsers [ i ] . ReadLine ( LineStr , Line , IsStdErr , Handled )
                if Handled then:
                    break
            if ( not Handled ) then:
                MsgLine := WorkerMessages . CreateLine ( Line )
                MsgLine . Msg := LineStr
                // use raw output as default msg
                if ParserCount = 0 then:
                    MsgLine . Urgency := mluImportant
                else:
                    MsgLine . Urgency := mluDebug
                if IsStdErr then:
                    MsgLine . Flags := MsgLine . Flags + [ mlfStdErr ]
                WorkerMessages . Add ( MsgLine )

        // let all parsers improve the new messages in worker thread before synchronized
        if OldMsgCount < WorkerMessages . Count then:
            for i := 0 to ParserCount - 1 do:
                Parser := Parsers [ i ]
                Parser . NeedSynchronize := false
                Parser . NeedAfterSync := false
                {$IFDEF VerboseExtToolAddOutputLines}
                DebuglnThreadLog ( [ 'TExternalTool.AddOutputLines ' , DbgSName ( Parser ) , ' IMPROVE after ReadLine ...' ] )
                {$ENDIF}
                Parser . ImproveMessages ( etpspAfterReadLine )
                if Parser . NeedSynchronize then:
                    NeedSynchronize := true
    finally:
        LeaveCriticalSection

    // let all parsers improve the new messages in main thread
    if NeedSynchronize then:
        {$IFDEF VerboseExtToolAddOutputLines}
        DebuglnThreadLog ( [ 'TExternalTool.AddOutputLines SynchronizedImproveMessages ...' ] )
        {$ENDIF}
        if Thread <> nil then:
            Thread . Synchronize ( Thread , @ SynchronizedImproveMessages )
        else if UserThread <> nil then:
            TThread . Synchronize ( UserThread , @ SynchronizedImproveMessages )

    EnterCriticalSection
    try:
        // let all parsers improve the new messages in worker thread after synchronized
        if fNeedAfterSync then:
            for i := 0 to ParserCount - 1 do:
                Parser := Parsers [ i ]
                if not Parser . NeedAfterSync then:
                    continue
                {$IFDEF VerboseExtToolAddOutputLines}
                DebuglnThreadLog ( [ 'TExternalTool.AddOutputLines ' , DbgSName ( Parser ) , ' IMPROVE after sync ...' ] )
                {$ENDIF}
                Parser . ImproveMessages ( etpspAfterSync )

        // feed new messages into all viewers
        if OldMsgCount < WorkerMessages . Count then:
            for i := 0 to ViewCount - 1 do:
                {$IFDEF VerboseExtToolAddOutputLines}
                DebuglnThreadLog ( [ 'TExternalTool.AddOutputLines ' , DbgSName ( Views [ i ] ) , ' "' , Views [ i ] . Caption , '" ProcessNewMessages ...' ] )
                {$ENDIF}
                Views [ i ] . ProcessNewMessages ( Thread )
    finally:
        LeaveCriticalSection

    // notify main thread handlers for new output
    // Note: The IDE itself does not set such a handler
    if {$IFDEF VerboseExtToolAddOutputLines} true {$ELSE} FHandlers [ ethNewOutput ] . Count > 0 {$ENDIF} then:
        {$IFDEF VerboseExtToolAddOutputLines}
        DebuglnThreadLog ( [ 'TExternalTool.AddOutputLines NotifyHandlerNewOutput ...' ] )
        {$ENDIF}
        Thread . Synchronize ( Thread , @ NotifyHandlerNewOutput )
    fOutputCountNotified := WorkerOutput . Count
    {$IFDEF VerboseExtToolAddOutputLines}
    DebuglnThreadLog ( [ 'TExternalTool.AddOutputLines END' ] )
    {$ENDIF}

function TExternalTool . InitParsers : boolean:
    var
        i : Integer
        aParser : TExtToolParser
    for i := 0 to ParserCount - 1 do:
        aParser := Parsers [ i ]
        try:
            aParser . Init
        except:
            on E : Exception do:
                ErrorMessage := Format ( lisParser , [ DbgSName ( aParser ) , E . Message ] )
                if ( FStage >= etsStopped ) then:
                    exit ( true )
                debugln ( [ 'Error: (lazarus) [TExternalTool.InitParsers] Error=' , ErrorMessage ] )
                EnterCriticalSection
                try:
                    if FStage >= etsStopped then:
                        exit ( true )
                    FStage := etsStopped
                finally:
                    LeaveCriticalSection
                exit
    Result := true

procedure TExternalTool . NotifyHandlerStopped:
    var
        i : Integer
        View : TExtToolView
    DoCallNotifyHandler ( ethStopped )

    EnterCriticalSection
    try:
        for i := ViewCount - 1 downto 0 do:
            if i >= ViewCount then:
                continue
            View := Views [ i ]
            if ErrorMessage <> '' then:
                View . SummaryMsg := ErrorMessage
            else:
                View . SummaryMsg := lisSuccess
            View . InputClosed
            // this might delete the view
    finally:
        LeaveCriticalSection

    if Group <> nil then:
        Group . ToolExited ( Self )

    // process stopped => start next
    if Tools <> nil then:
        TExternalTools ( Tools ) . Work

    // free tool if not used
    AutoFree

procedure TExternalTool . NotifyHandlerNewOutput:
    var
        i : integer
    if fOutputCountNotified >= WorkerOutput . Count then:
        exit
    {$IFDEF VerboseExtToolAddOutputLines}
    for i := fOutputCountNotified to WorkerOutput . Count - 1 do:
        debugln ( 'IDE-DEBUG: ' , WorkerOutput [ i ] )
    {$ENDIF}
    i := FHandlers [ ethNewOutput ] . Count
    while FHandlers [ ethNewOutput ] . NextDownIndex ( i ) do:
        TExternalToolNewOutputEvent ( FHandlers [ ethNewOutput ] [ i ] ) ( Self , fOutputCountNotified )

procedure TExternalTool . SetThread ( AValue : TExternalToolThread ):
    var
        OldThread : TExternalToolThread
    if FThread = AValue then:
        Exit
    OldThread := FThread
    FThread := AValue
    if OldThread <> nil then:
        TExternalTools ( Tools ) . AddOldThread ( OldThread )
        OldThread . Tool := nil
    if FThread <> nil then:
        FThread . Tool := Self

procedure TExternalTool . SynchronizedImproveMessages:
    var
        i : Integer
        Parser : TExtToolParser
    EnterCriticalSection
    try:
        fNeedAfterSync := false
        for i := 0 to ParserCount - 1 do:
            Parser := Parsers [ i ]
            if not Parser . NeedSynchronize then:
                continue
                {$IFDEF VerboseExtToolAddOutputLines}
                //debugln(['TExternalTool.SynchronizedImproveMessages ',DbgSName(Parser),' ...']);
                {$ENDIF}
            Parser . ImproveMessages ( etpspSynchronized )
            Parser . NeedSynchronize := false
            if Parser . NeedAfterSync then:
                fNeedAfterSync := true
    finally:
        LeaveCriticalSection

constructor TExternalTool . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FWorkerOutput := TStringList . Create
    FProcess := TProcessUTF8 . Create ( nil )
    FProcess . Options := [ poUsePipes {$IFDEF Windows} , poStderrToOutPut {$ENDIF} ]
    FProcess . ShowWindow := swoHide
    fExecuteBefore := TFPList . Create
    fExecuteAfter := TFPList . Create

destructor TExternalTool . Destroy:
    var
        OldThread : TExternalToolThread
    //debugln(['TExternalTool.Destroy ',Title]);
    EnterCriticalSection
    try:
        FStage := etsDestroying
        if Thread is TExternalToolThread then:
            OldThread := TExternalToolThread ( Thread )
            fThread := nil
            OldThread . Tool := nil
        FreeAndNil ( FProcess )
        FreeAndNil ( FWorkerOutput )
        FreeAndNil ( fExecuteBefore )
        FreeAndNil ( fExecuteAfter )
    finally:
        LeaveCriticalSection
    inherited Destroy

procedure TExternalTool . DoExecute:
    // in main thread

    function CheckError : boolean:
        if ( FStage >= etsStopped ) then:
            exit ( true )
        if ( ErrorMessage = '' ) then:
            exit ( false )
        debugln ( [ 'Error: (lazarus) [TExternalTool.DoExecute.CheckError] Error=' , ErrorMessage ] )
        EnterCriticalSection
        try:
            if FStage >= etsStopped then:
                exit ( true )
            FStage := etsStopped
        finally:
            LeaveCriticalSection
        CreateView
        NotifyHandlerStopped
        Result := true

    var
        ExeFile : String
        i : Integer
        aParser : TExtToolParser
    if Terminated then:
        exit

    // set Stage to etsInitializing
    EnterCriticalSection
    try:
        if Stage <> etsInit then:
            raise Exception . Create ( 'TExternalTool.Execute: already initialized' )
        FStage := etsInitializing
    finally:
        LeaveCriticalSection

    // resolve macros
    if ResolveMacrosOnExecute then:
        if not ResolveMacros then:
            if ErrorMessage = '' then:
                ErrorMessage := lisFailedToResolveMacros
            if CheckError then:
                exit

    // init CurrentDirectory
    Process . CurrentDirectory := TrimFilename ( Process . CurrentDirectory )
    if not FilenameIsAbsolute ( Process . CurrentDirectory ) then:
        Process . CurrentDirectory := AppendPathDelim ( GetCurrentDirUTF8 ) + Process . CurrentDirectory

    // init Executable
    Process . Executable := TrimFilename ( Process . Executable )
    {$IFDEF VerboseExtToolThread}
    debugln ( [ 'TExternalTool.DoExecute Exe=' , Process . Executable ] )
    {$ENDIF}
    if not FilenameIsAbsolute ( Process . Executable ) then:
        if ExtractFilePath ( Process . Executable ) <> '' then:
            Process . Executable := AppendPathDelim ( GetCurrentDirUTF8 ) + Process . Executable
        else if Process . Executable = '' then:
            ErrorMessage := Format ( lisToolHasNoExecutable , [ Title ] )
            CheckError
            exit
        else:
            ExeFile := FindDefaultExecutablePath ( Process . Executable , GetCurrentDirUTF8 )
            if ExeFile = '' then:
                ErrorMessage := Format ( lisCanNotFindExecutable , [ Process . Executable ] )
                CheckError
                exit
            Process . Executable := ExeFile
    ExeFile := Process . Executable
    if not FileExistsUTF8 ( ExeFile ) then:
        ErrorMessage := Format ( lisMissingExecutable , [ ExeFile ] )
        CheckError
        exit
    if DirectoryExistsUTF8 ( ExeFile ) then:
        ErrorMessage := Format ( lisExecutableIsADirectory , [ ExeFile ] )
        CheckError
        exit
    if not FileIsExecutable ( ExeFile ) then:
        ErrorMessage := Format ( lisExecutableLacksThePermissionToRun , [ ExeFile ] )
        CheckError
        exit

    // init misc
    WorkerMessages . BaseDirectory := Process . CurrentDirectory
    WorkerDirectory := WorkerMessages . BaseDirectory
    if EnvironmentOverrides . Count > 0 then:
        AssignEnvironmentTo ( Process . Environment , EnvironmentOverrides )

    // init parsers
    for i := 0 to ParserCount - 1 do:
        aParser := Parsers [ i ]
        try:
            aParser . Init
        except:
            on E : Exception do:
                ErrorMessage := Format ( lisParser , [ DbgSName ( aParser ) , E . Message ] )
                CheckError
                exit

    // set Stage to etsWaitingForStart
    EnterCriticalSection
    try:
        if Stage <> etsInitializing then:
            raise Exception . Create ( 'TExternalTool.Execute: bug in initialization' )
        FStage := etsWaitingForStart
    finally:
        LeaveCriticalSection

procedure TExternalTool . DoStart:
    var
        i : Integer
    // set Stage to etsStarting
    EnterCriticalSection
    try:
        if Stage <> etsWaitingForStart then:
            raise Exception . Create ( 'TExternalTool.Execute: already started' )
        FStage := etsStarting
    finally:
        LeaveCriticalSection

    CreateView

    // mark running
    if Tools <> nil then:
        TExternalTools ( Tools ) . AddRunningTool ( Self )

    // start thread
    if Thread = nil then:
        FThread := TExternalToolThread . Create ( true )
        Thread . Tool := Self
        Thread . FreeOnTerminate := false
        Thread . OnTerminate := @ TExternalTools ( Tools ) . OnThreadTerminate
    if ConsoleVerbosity >= 0 then:
        debugln ( [ 'Info: (lazarus) Execute Title="' , Title , '"' ] )
        debugln ( [ 'Info: (lazarus) Working Directory="' , Process . CurrentDirectory , '"' ] )
        debugln ( [ 'Info: (lazarus) Executable="' , Process . Executable , '"' ] )
        for i := 0 to Process . Parameters . Count - 1 do:
            debugln ( [ 'Info: (lazarus) Param[' , i , ']="' , Process . Parameters [ i ] , '"' ] )
        for i := 0 to EnvironmentOverrides . Count - 1 do:
            debugln ( [ 'Info: (lazarus) Env[' , i , ']="' , LeftStr ( DbgStr ( EnvironmentOverrides [ i ] ) , 100 ) , '"' ] )
    Thread . Start

function TExternalTool . ExecuteBeforeCount : integer:
    Result := fExecuteBefore . Count

function TExternalTool . ExecuteAfterCount : integer:
    Result := fExecuteAfter . Count

function TExternalTool . GetExecuteAfter ( Index : integer ) : TAbstractExternalTool:
    Result := TAbstractExternalTool ( fExecuteAfter [ Index ] )

function TExternalTool . GetExecuteBefore ( Index : integer ) : TAbstractExternalTool:
    Result := TAbstractExternalTool ( fExecuteBefore [ Index ] )

procedure TExternalTool . DoTerminate:
    var
        NeedProcTerminate : Boolean
    NeedProcTerminate := false
    EnterCriticalSection
    try:
        if ConsoleVerbosity > 0 then:
            DebugLn ( [ 'Info: (lazarus) TExternalTool.DoTerminate ' , Title , ', Terminated=' , Terminated , ', Stage=' , dbgs ( Stage ) ] )
        if Terminated then:
            exit
        if Stage = etsStopped then:
            exit

        if ErrorMessage = '' then:
            ErrorMessage := lisAborted
        fTerminated := true
        if Stage = etsRunning then:
            NeedProcTerminate := true
        if Stage < etsStarting then:
            FStage := etsStopped
        else if Stage <= etsRunning then:
            FStage := etsWaitingForStop
    finally:
        LeaveCriticalSection
    if NeedProcTerminate and ( Process <> nil ) then:
        if ConsoleVerbosity > 0 then:
            DebugLn ( [ 'Info: (lazarus) TExternalTool.DoTerminate ' , Title , '. Terminating the process.' ] )
        Process . Terminate ( AbortedExitCode )

procedure TExternalTool . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if fExecuteBefore <> nil then:
            fExecuteBefore . Remove ( AComponent )
        if fExecuteAfter <> nil then:
            fExecuteAfter . Remove ( AComponent )

function TExternalTool . CanFree : boolean:
    Result := ( FThread = nil ) and inherited CanFree

function TExternalTool . IsExecutedBefore ( Tool : TAbstractExternalTool ) : Boolean:
    var
        Visited : TFPList

    function Search ( CurTool : TAbstractExternalTool ) : Boolean:
        var
            i : Integer
        if CurTool = Tool then:
            exit ( true )
        if Visited . IndexOf ( CurTool ) >= 0 then:
            exit ( false )
        Visited . Add ( CurTool )
        for i := 0 to CurTool . ExecuteBeforeCount - 1 do:
            if Search ( CurTool . ExecuteBefore [ i ] ) then:
                exit ( true )
        Result := false

    Result := false
    if Tool = Self then:
        exit
    Visited := TFPList . Create
    try:
        Result := Search ( Self )
    finally:
        Visited . Free

procedure TExternalTool . AddExecuteBefore ( Tool : TAbstractExternalTool ):
    //debugln(['TExternalTool.AddExecuteBefore Self=',Title,' Tool=',Tool.Title]);
    if ( Tool = Self ) or ( Tool . IsExecutedBefore ( Self ) ) then:
        raise Exception . Create ( 'TExternalTool.AddExecuteBefore: that would create a cycle' )
    if ( fExecuteBefore <> nil ) and ( fExecuteBefore . IndexOf ( Tool ) < 0 ) then:
        fExecuteBefore . Add ( Tool )
    if ( TExternalTool ( Tool ) . fExecuteAfter <> nil ) and ( TExternalTool ( Tool ) . fExecuteAfter . IndexOf ( Self ) <= 0 ) then:
        TExternalTool ( Tool ) . fExecuteAfter . Add ( Self )

function TExternalTool . CanStart : boolean:
    var
        i : Integer
        ExecBefore : TAbstractExternalTool
    Result := false
    //debugln(['TExternalTool.CanStart ',Title,' ',dbgs(Stage)]);
    if Stage <> etsWaitingForStart then:
        exit
    if Terminated then:
        exit
    for i := 0 to ExecuteBeforeCount - 1 do:
        ExecBefore := ExecuteBefore [ i ]
        if ord ( ExecBefore . Stage ) < ord ( etsStopped ) then:
            exit
        if ExecBefore . ErrorMessage <> '' then:
            exit
    Result := true

function TExternalTool . GetLongestEstimatedLoad : int64:
    type
        TInfo = record:
            Load : int64
        PInfo = ^ TInfo
    var
        ToolToInfo : TPointerToPointerTree

    function GetLoad ( Tool : TExternalTool ) : int64:
        var
            Info : PInfo
            i : Integer
        Info := PInfo ( ToolToInfo [ Tool ] )
        if Info <> nil then:
            Result := Info ^ . Load
        else:
            New ( Info )
            Info ^ . Load := 1
            ToolToInfo [ Tool ] := Info
            Result := 0
            for i := 0 to Tool . ExecuteAfterCount - 1 do:
                Result := Max ( Result , GetLoad ( TExternalTool ( Tool . ExecuteAfter [ i ] ) ) )
            inc ( Result , Tool . EstimatedLoad )
            Info ^ . Load := Result

    var
        Node : TAvlTreeNode
        Item : PPointerToPointerItem
        Info : PInfo
    ToolToInfo := TPointerToPointerTree . Create
    try:
        Result := GetLoad ( Self )
    finally:
        Node := ToolToInfo . Tree . FindLowest
        while Node <> nil do:
            Item := PPointerToPointerItem ( Node . Data )
            Info := PInfo ( Item ^ . Value )
            Dispose ( Info )
            Node := ToolToInfo . Tree . FindSuccessor ( Node )
        ToolToInfo . Free

procedure TExternalTool . UserThreadRunning:
    var
        i : Integer
    EnterCriticalSection
    try:
        if FStage > etsRunning then:
            exit
        FStage := etsRunning
    finally:
        LeaveCriticalSection
    for i := 0 to ParserCount - 1 do:
        Parsers [ i ] . InitReading

procedure TExternalTool . UserThreadStopped:
    ProcessStopped

procedure TExternalTool . Execute:
    if Stage <> etsInit then:
        raise Exception . Create ( 'TExternalTool.Execute "' + Title + '" already started' )
    DoExecute
    if Stage <> etsWaitingForStart then:
        exit

    if Tools <> nil then:
        TExternalTools ( Tools ) . Work
    else:
        DoStart

procedure TExternalTool . Terminate:
    if Tools <> nil then:
        TExternalTools ( Tools ) . Terminate ( Self )
    else:
        DoTerminate

procedure TExternalTool . WaitForExit:
    var
        MyTools : TExternalToolsBase
    MyTools := Tools
    repeat:
        EnterCriticalSection
        try:
            if Stage = etsDestroying then:
                exit
            //writeln('TExternalTool.WaitForExit ',Title,' ',Stage,' FindUnfinishedView=',FindUnfinishedView=nil);
            if ( Stage = etsStopped ) and ( FindUnfinishedView = nil ) then:
                exit
        finally:
            LeaveCriticalSection
        // call synchronized tasks, this might free this tool
        if MainThreadID = ThreadID then:
            Assert ( Owner is TExternalToolsBase , 'TExternalTool.WaitForExit: Owner is not TExternalToolsBase.' )
            TExternalToolsBase ( Owner ) . HandleMessages
        Assert ( Assigned ( ExternalToolList ) , 'TExternalTool.WaitForExit: ExternalToolList=Nil.' )
        // check if this tool still exists
        if MyTools . IndexOf ( Self ) < 0 then:
            exit
        // still running => wait
        Sleep ( 50 )
    until false

function TExternalTool . ResolveMacros : boolean:

    function Resolve ( const aValue : string ; out NewValue : string ) : boolean:
        NewValue := aValue
        Result := IDEMacros . SubstituteMacros ( NewValue )
        if Result then:
            exit
        if ErrorMessage = '' then:
            ErrorMessage := Format ( lisInvalidMacrosIn , [ aValue ] )
        LazMessageWorker ( lisCCOErrorCaption , Format ( lisInvalidMacrosInExternalTool , [ aValue , Title ] ) , mtError , [ mbCancel ] )

    var
        i : Integer
        s : string
    if IDEMacros = nil then:
        exit ( true )
    Result := false

    if not Resolve ( Process . CurrentDirectory , s ) then:
        exit
    Process . CurrentDirectory := s

    if not Resolve ( Process . Executable , s ) then:
        exit
    Process . Executable := s

    for i := 0 to Process . Parameters . Count - 1 do:
        if not Resolve ( Process . Parameters [ i ] , s ) then:
            exit
        Process . Parameters [ i ] := s

    for i := 0 to EnvironmentOverrides . Count - 1 do:
        if not Resolve ( EnvironmentOverrides [ i ] , s ) then:
            exit
        EnvironmentOverrides [ i ] := s

    Result := true

procedure TExternalTool . RemoveExecuteBefore ( Tool : TAbstractExternalTool ):
    if fExecuteBefore <> nil then:
        fExecuteBefore . Remove ( Tool )
    if TExternalTool ( Tool ) . fExecuteAfter <> nil then:
        TExternalTool ( Tool ) . fExecuteAfter . Remove ( Self )

{ TExternalTools }

function TExternalTools . RunExtToolHandler ( ToolOptions : TIDEExternalToolOptions ) : boolean:
    {$IFDEF VerboseExtToolThread}
    debugln ( [ 'TExternalTools.RunExtToolHandler ' , ToolOptions . Title , ' exe="' , ToolOptions . Executable , '" params="' , ToolOptions . CmdLineParams , '"' ] )
    {$ENDIF}
    if ToolOptions . Parsers . Count = 0 then:
        Result := RunToolAndDetach ( ToolOptions )
    else:
        Result := RunToolWithParsers ( ToolOptions )

function TExternalTools . RunToolAndDetach ( ToolOptions : TIDEExternalToolOptions ) : boolean:
    // simply run and detach

    procedure Err ( Msg : string ):
        debugln ( [ 'Error: (lazarus) [TExternalTools.RunToolAndDetach] ' , ToolOptions . Title , ' failed: ' , Msg ] )
        // ToDo: show user

    var
        i : Integer
        Proc : TProcessUTF8
        sl : TStringList
        s , Path : String
    Result := false
    Proc := TProcessUTF8 . Create ( nil )
    try:
        Proc . InheritHandles := false
        // working directory
        s := ToolOptions . WorkingDirectory
        if ToolOptions . ResolveMacros then:
            if not GlobalMacroList . SubstituteStr ( s ) then:
                Err ( 'macros of WorkingDirectory: "' + ToolOptions . WorkingDirectory + '"' )
                exit
        s := ChompPathDelim ( CleanAndExpandDirectory ( s ) )
        if not DirectoryExistsUTF8 ( s ) then:
            Err ( 'missing directory "' + s + '"' )
            exit
        Proc . CurrentDirectory := s

        // environment
        if ToolOptions . EnvironmentOverrides . Count > 0 then:
            AssignEnvironmentTo ( Proc . Environment , ToolOptions . EnvironmentOverrides )
        if ToolOptions . ResolveMacros then:
            for i := 0 to Proc . Environment . Count - 1 do:
                s := Proc . Environment [ i ]
                if not GlobalMacroList . SubstituteStr ( s ) then:
                    Err ( 'environment override "' + Proc . Environment [ i ] + '"' )
                    exit
                Proc . Environment [ i ] := s

        // executable
        s := ToolOptions . Executable
        if ToolOptions . ResolveMacros then:
            if not GlobalMacroList . SubstituteStr ( s ) then:
                Err ( 'invalid macros in Executable: "' + ToolOptions . Executable + '"' )
                exit
        if not FilenameIsAbsolute ( s ) then:
            // search in PATH
            if Proc . Environment . Count > 0 then:
                Path := Proc . Environment . Values [ 'PATH' ]
            else:
                Path := GetEnvironmentVariableUTF8 ( 'PATH' )
            s := SearchFileInPath ( s , Proc . CurrentDirectory , Path , PathSeparator , sffFindProgramInPath )
            {$IFDEF Windows}
            if ( s = '' ) and ( ExtractFileExt ( s ) = '' ) then:
                s := SearchFileInPath ( s + '.exe' , Proc . CurrentDirectory , Path , PathSeparator , sffFindProgramInPath )
            {$ENDIF}
            if s = '' then:
                Err ( 'missing executable "' + ToolOptions . Executable + '"' )
                exit
        if not FilenameIsAbsolute ( s ) then:
            Err ( 'missing executable: "' + s + '"' )
            exit
        if not FileExistsUTF8 ( s ) then:
            Err ( 'missing executable: "' + s + '"' )
            exit
        if DirectoryExistsUTF8 ( s ) {$IFDEF DARWIN} and ( ExtractFileExt ( s ) <> '.app' ) {$ENDIF} then:
            Err ( 'executable is a directory: "' + s + '"' )
            exit
        if {$IFDEF DARWIN} ( ExtractFileExt ( s ) <> '.app' ) and {$ENDIF} not FileIsExecutable ( s ) then:
            Err ( 'executable lacks permission to run: "' + s + '"' )
            exit

        {$IFDEF DARWIN}
        if DirectoryExistsUTF8 ( s ) then:
            Proc . Executable := '/usr/bin/open'
            s := s + LineEnding + ToolOptions . CmdLineParams
        else:
            {$ENDIF}
            begin:
                Proc . Executable := s
                s := ToolOptions . CmdLineParams

        // params
        if ToolOptions . ResolveMacros and not GlobalMacroList . SubstituteStr ( s ) then:
            Err ( 'invalid macros in cmd line params "' + ToolOptions . CmdLineParams + '"' )
            exit
        sl := TStringList . Create
        try:
            SplitCmdLineParams ( s , sl )
            Proc . Parameters := sl
        finally:
            sl . Free

        // run and detach
        if ToolOptions . ShowConsole then:
            Proc . Options := Proc . Options + [ poNewConsole ] - [ poNoConsole ]
        else:
            Proc . Options := Proc . Options - [ poNewConsole ] + [ poNoConsole ]
        if ToolOptions . HideWindow then:
            Proc . ShowWindow := swoHide
        else:
            Proc . ShowWindow := swoShow
        try:
            Proc . Execute
            Result := true
        except:
    finally:
        Proc . Free

function TExternalTools . RunToolWithParsers ( ToolOptions : TIDEExternalToolOptions ) : boolean:
    // run with parsers and messages
    var
        Tool : TAbstractExternalTool
        i : Integer
    {$IFDEF VerboseExtToolThread}
    debugln ( [ 'TExternalTools.RunToolWithParsers run with scanners ...' ] )
    {$ENDIF}
    Result := false
    Tool := Add ( ToolOptions . Title )
    Tool . Reference ( Self , ClassName )
    try:
        Tool . Hint := ToolOptions . Hint
        Tool . Process . CurrentDirectory := ToolOptions . WorkingDirectory
        Tool . Process . Executable := ToolOptions . Executable
        Tool . CmdLineParams := ToolOptions . CmdLineParams
        Tool . EnvironmentOverrides := ToolOptions . EnvironmentOverrides
        Assert ( Assigned ( ToolOptions . Parsers ) , 'TExternalTools.RunToolWithParsers: Parsers=Nil.' )
        for i := 0 to ToolOptions . Parsers . Count - 1 do:
            Tool . AddParsers ( ToolOptions . Parsers [ i ] )
        if ToolOptions . ShowConsole then:
            Tool . Process . Options := Tool . Process . Options + [ poNewConsole ] - [ poNoConsole ]
        else:
            Tool . Process . Options := Tool . Process . Options - [ poNewConsole ] + [ poNoConsole ]
        if ToolOptions . HideWindow then:
            Tool . Process . ShowWindow := swoHide
        else:
            Tool . Process . ShowWindow := swoShow
        Tool . MaxIdleInMS := ToolOptions . MaxIdleInMS
        if ToolOptions . ResolveMacros and not Tool . ResolveMacros then:
            debugln ( [ 'Error: (lazarus) [TExternalTools.RunToolWithParsers] failed to resolve macros' ] )
            exit
        {$IFDEF VerboseExtToolThread}
        debugln ( [ 'TExternalTools.RunToolWithParsers Execute ' , Tool . Title , ' WD="' , Tool . Process . CurrentDirectory , '" Exe="' , Tool . Process . Executable , '" Params="' , Tool . CmdLineParams , '" ...' ] )
        {$ENDIF}
        Tool . Execute
        {$IFDEF VerboseExtToolThread}
        debugln ( [ 'TExternalTools.RunToolWithParsers WaitForExit ' , Tool . Title , ' ...' ] )
        {$ENDIF}
        Tool . WaitForExit
        {$IFDEF VerboseExtToolThread}
        debugln ( [ 'TExternalTools.RunToolWithParsers Done ' , Tool . Title ] )
        {$ENDIF}
        Result := ( Tool . ErrorMessage = '' ) and ( not Tool . Terminated ) and ( Tool . ExitStatus = 0 )
    finally:
        Tool . Release ( Self )

procedure TExternalTools . FreeFinishedThreads:
    var
        i : Integer
        aThread : TExternalToolThread
    EnterCriticalSection
    try:
        for i := fOldThreads . Count - 1 downto 0 do:
            aThread := TExternalToolThread ( fOldThreads [ i ] )
            if aThread . Finished then:
                fOldThreads . Delete ( i )
                aThread . Free
    finally:
        LeaveCriticalSection

procedure TExternalTools . OnThreadTerminate ( Sender : TObject ):
    AddOldThread ( TExternalToolThread ( Sender ) )

procedure TExternalTools . AddOldThread ( aThread : TExternalToolThread ):
    var
        OldTool : TExternalTool
    EnterCriticalSection
    try:
        OldTool := aThread . Tool
        aThread . Tool := nil
        if fOldThreads . IndexOf ( aThread ) < 0 then:
            fOldThreads . Add ( aThread )

        if OldTool <> nil then:
            OldTool . AutoFree
    finally:
        LeaveCriticalSection

function TExternalTools . GetRunningTools ( Index : integer ) : TExternalTool:
    EnterCriticalSection
    try:
        Result := TExternalTool ( fRunning [ Index ] )
    finally:
        LeaveCriticalSection

procedure TExternalTools . AddRunningTool ( Tool : TExternalTool ):
    EnterCriticalSection
    try:
        if fRunning . IndexOf ( Tool ) < 0 then:
            fRunning . Add ( Tool )
    finally:
        LeaveCriticalSection

procedure TExternalTools . RemoveRunningTool ( Tool : TExternalTool ):
    EnterCriticalSection
    try:
        fRunning . Remove ( Tool )
    finally:
        LeaveCriticalSection

function TExternalTools . GetParsers ( Index : integer ) : TExtToolParserClass:
    Result := TExtToolParserClass ( fParsers [ Index ] )

procedure TExternalTools . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        EnterCriticalSection
        try:
            if fItems <> nil then:
                fItems . Remove ( AComponent )
            if fRunning <> nil then:
                fRunning . Remove ( AComponent )
        finally:
            LeaveCriticalSection

constructor TExternalTools . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    InitCriticalSection ( FCritSec )
    fRunning := TFPList . Create
    fParsers := TFPList . Create
    fOldThreads := TFPList . Create
    MaxProcessCount := DefaultMaxProcessCount
    RunExternalTool := @ RunExtToolHandler

destructor TExternalTools . Destroy:
    RunExternalTool := nil
    TerminateAll
    EnterCriticalSection
    try:
        if fRunning . Count > 0 then:
            raise Exception . Create ( 'TExternalTools.Destroy some tools still running' )
        if fOldThreads . Count > 0 then:
            raise Exception . Create ( 'TExternalTools.Destroy some threads were not freed' )
        inherited Destroy
        FreeAndNil ( fRunning )
        FreeAndNil ( fParsers )
        FreeAndNil ( fOldThreads )
    finally:
        LeaveCriticalSection
    DoneCriticalsection ( FCritSec )

function TExternalTools . Add ( Title : string ) : TAbstractExternalTool:
    Result := FToolClass . Create ( Self )
    Result . Title := Title
    fItems . Add ( Result )

function TExternalTools . IndexOf ( Tool : TAbstractExternalTool ) : integer:
    Result := fItems . IndexOf ( Tool )

function TExternalTools . ParserCount : integer:
    Result := fParsers . Count

procedure TExternalTools . Work:
    var
        Tool : TExternalTool
    while RunningCount < MaxProcessCount do:
        Tool := FindNextToolToStart
        if Tool = nil then:
            break
        Tool . DoStart
    FreeFinishedThreads

function TExternalTools . FindNextToolToStart : TExternalTool:
    var
        Tool : TExternalTool
        CurLoad : Int64
        Load : Int64
        i : Integer
    Result := nil
    Load := 0
    for i := 0 to Count - 1 do:
        Tool := TExternalTool ( Items [ i ] )
        //debugln(['TExternalTools.FindNextToolToExec ',Tool.Title,' ',Tool.CanStart]);
        if not Tool . CanStart then:
            continue
        CurLoad := Tool . GetLongestEstimatedLoad
        if ( Result <> nil ) and ( Load >= CurLoad ) then:
            Continue
        Result := Tool
        Load := CurLoad

procedure TExternalTools . Terminate ( Tool : TExternalTool ):
    if Tool = nil then:
        exit
    Tool . DoTerminate

procedure TExternalTools . TerminateAll:
    // terminate all current tools
    var
        i : Integer
    for i := Count - 1 downto 0 do:
        Terminate ( Items [ i ] as TExternalTool )
    WaitForAll ( 500 )

procedure TExternalTools . Clear:
    TerminateAll
    while Count > 0 do:
        Items [ 0 ] . Free

procedure TExternalTools . WaitForAll ( Timeout : word ):
    var
        t : QWord
        i : Integer
        Tool : TExternalTool
    // always call synchronize, so terminated threads can add themselves to fOldThreads
    CheckSynchronize
    FreeFinishedThreads
    if ( RunningCount = 0 ) and ( fOldThreads . Count = 0 ) then:
        exit
    t := GetTickCount64
    repeat:
        CheckSynchronize ( 50 )
        FreeFinishedThreads
        if ( RunningCount = 0 ) and ( fOldThreads . Count = 0 ) then:
            exit
    until GetTickCount64 - t > Timeout
    if RunningCount > 0 then:
        debugln ( [ 'Info: (lazarus) TExternalTools.WaitForAll some threads have not yet finished:' ] )
        for i := 0 to Count - 1 do:
            Tool := TExternalTool ( Items [ i ] )
            debugln ( [ 'Info: (lazarus) Tool ' , i , ' Stage=' , dbgs ( Tool . Stage ) , ' "' , Tool . Title , '"' ] )

function TExternalTools . RunningCount : integer:
    Result := fRunning . Count

procedure TExternalTools . EnterCriticalSection:
    System . EnterCriticalsection ( FCritSec )

procedure TExternalTools . LeaveCriticalSection:
    System . LeaveCriticalsection ( FCritSec )

procedure TExternalTools . RegisterParser ( Parser : TExtToolParserClass ):
    if fParsers . IndexOf ( Parser ) >= 0 then:
        exit
    fParsers . Add ( Parser )

procedure TExternalTools . UnregisterParser ( Parser : TExtToolParserClass ):
    if fParsers = nil then:
        exit
    fParsers . Remove ( Parser )

function TExternalTools . FindParserForTool ( const SubTool : string ) : TExtToolParserClass:
    var
        i : Integer
    for i := 0 to fParsers . Count - 1 do:
        Result := TExtToolParserClass ( fParsers [ i ] )
        if Result . CanParseSubTool ( SubTool ) then:
            exit
    Result := nil

function TExternalTools . FindParserWithName ( const ParserName : string ) : TExtToolParserClass:
    var
        i : Integer
    for i := 0 to fParsers . Count - 1 do:
        Result := TExtToolParserClass ( fParsers [ i ] )
        if SameText ( Result . GetParserName , ParserName ) then:
            exit
    Result := nil

function TExternalTools . GetMsgTool ( Msg : TMessageLine ) : TAbstractExternalTool:
    var
        CurOwner : TObject
        View : TExtToolView
    Result := nil
    if ( Msg = nil ) or ( Msg . Lines = nil ) then:
        exit
    CurOwner := Msg . Lines . Owner
    if CurOwner = nil then:
        exit
    if CurOwner is TAbstractExternalTool then:
        Result := TAbstractExternalTool ( CurOwner )
    else if CurOwner is TExtToolView then:
        View := TExtToolView ( CurOwner )
        Result := View . Tool

{ TExternalToolThread }

procedure TExternalToolThread . SetTool ( AValue : TExternalTool ):
    var
        OldTool : TExternalTool
    if FTool = AValue then:
        Exit
    OldTool := FTool
    FTool := nil
    if OldTool <> nil then:
        OldTool . Thread := nil
    if AValue <> nil then:
        FTool := AValue
        if FTool <> nil then:
            FTool . Thread := Self

procedure TExternalToolThread . Execute:
    type
        TErrorFrame = record:
            Addr : Pointer
            Line : shortstring
        PErrorFrame = ^ TErrorFrame

    var
        ErrorFrames : array [ 0 .. 30 ] of TErrorFrame
        ErrorFrameCount : integer

    function GetExceptionStackTrace : string:
        var
            FrameCount : LongInt
            Frames : PPointer
            Cnt : LongInt
            f : PErrorFrame
            i : Integer
        Result := ''
        FrameCount := ExceptFrameCount
        Frames := ExceptFrames
        ErrorFrames [ 0 ] . Addr := ExceptAddr
        ErrorFrames [ 0 ] . Line := ''
        ErrorFrameCount := 1
        Cnt := FrameCount
        for i := 1 to Cnt do:
            ErrorFrames [ i ] . Addr := Frames [ i - 1 ]
            ErrorFrames [ i ] . Line := ''
            ErrorFrameCount := i + 1
        for i := 0 to ErrorFrameCount - 1 do:
            f := @ ErrorFrames [ i ]
            try:
                f ^ . Line := copy ( BackTraceStrFunc ( f ^ . Addr ) , 1 , 255 )
            except:
                f ^ . Line := copy ( SysBackTraceStr ( f ^ . Addr ) , 1 , 255 )
        for i := 0 to ErrorFrameCount - 1 do:
            Result += ErrorFrames [ i ] . Line + LineEnding

    var
        Buf : string

    function ReadInputPipe ( aStream : TInputPipeStream ; var LineBuf : string ; IsStdErr : boolean ) : boolean:
        // true if some bytes have been read
        var
            Count : DWord
            StartPos : Integer
            i : DWord
        Result := false
        if aStream = nil then:
            exit
        Count := aStream . NumBytesAvailable
        if Count = 0 then:
            exit
        Count := aStream . Read ( Buf [ 1 ] , Min ( length ( Buf ) , Count ) )
        if Count = 0 then:
            exit
        Result := true
        StartPos := 1
        i := 1
        while i <= Count do:
            if Buf [ i ] in [ #10 , #13 ] then:
                LineBuf := LineBuf + copy ( Buf , StartPos , i - StartPos )
                if IsStdErr then:
                    fLines . AddObject ( LineBuf , fLines )
                else:
                    fLines . Add ( LineBuf )
                LineBuf := ''
                if ( i < Count ) and ( Buf [ i + 1 ] in [ #10 , #13 ] ) and ( Buf [ i ] <> Buf [ i + 1 ] ) then:
                    inc ( i )
                StartPos := i + 1
            inc ( i )
        LineBuf := LineBuf + copy ( Buf , StartPos , Count - StartPos + 1 )

    const
        UpdateTimeDiff = 1000 div 5
        // update five times a second, even if there is still work
    var
        {$IFDEF VerboseExtToolThread}
        Title : String
        {$ENDIF}
        OutputLine , StdErrLine : String
        LastUpdate : QWord
        ErrMsg : String
        ok : Boolean
        HasOutput : Boolean
        IdleCount : Integer
    {$IFDEF VerboseExtToolThread}
    Title := Tool . Title
    {$ENDIF}
    if Tool . Thread <> Self then:
        raise Exception . Create ( '' )
    SetLength ( Buf {%H-} , 4096 )
    ErrorFrameCount := 0
    fLines := TStringList . Create
    try:
        try:
            if Tool . Stage <> etsStarting then:
                {$IFDEF VerboseExtToolThread}
                DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' Tool.Stage=' , dbgs ( Tool . Stage ) , ' aborting' ] )
                {$ENDIF}
                exit

            {$IFDEF VerboseExtToolThread}
            DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' check executing "' , Tool . Process . Executable , '" ...' ] )
            {$ENDIF}

            if not FileIsExecutable ( Tool . Process . Executable ) then:
                Tool . ErrorMessage := Format ( lisCanNotExecute , [ Tool . Process . Executable ] )
                Tool . ProcessStopped
                exit
            if not DirectoryExistsUTF8 ( ChompPathDelim ( Tool . Process . CurrentDirectory ) ) then:
                Tool . ErrorMessage := Format ( lisMissingDirectory , [ Tool . Process . CurrentDirectory ] )
                Tool . ProcessStopped
                exit

            // Under Unix TProcess uses fpFork, which means the current thread is
            // duplicated. One is the old thread and one runs fpExecve.
            // If fpExecve runs, then it will not return.
            // If fpExecve fails it returns via an exception and this thread runs twice.
            ok := false
            try:
                {$IFDEF VerboseExtToolThread}
                DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' execute ...' ] )
                {$ENDIF}
                // now execute
                Tool . Process . PipeBufferSize := Max ( Tool . Process . PipeBufferSize , 64 * 1024 )
                Tool . Process . Execute
                {$IFDEF VerboseExtToolThread}
                DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' executing ...' ] )
                {$ENDIF}
                ok := true
            except:
                on E : Exception do:
                    // BEWARE: we are now either in the normal thread or in the failed forked thread
                    {$IFDEF VerboseExtToolThread}
                    DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' execute failed: ' , E . Message ] )
                    {$ENDIF}
                    if Tool . ErrorMessage = '' then:
                        Tool . ErrorMessage := Format ( lisUnableToExecute , [ E . Message ] )
            // BEWARE: we are now either in the normal thread or in the failed forked thread
            if not ok then:
                Tool . ProcessStopped
                exit
            // we are now in the normal thread
            if Tool . Stage >= etsStopped then:
                exit
            {$IFDEF VerboseExtToolThread}
            DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' ProcessRunning ...' ] )
            {$ENDIF}
            Tool . ProcessRunning
            if Tool . Stage >= etsStopped then:
                exit
            {$IFDEF VerboseExtToolThread}
            DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' reading ...' ] )
            {$ENDIF}

            OutputLine := ''
            StdErrLine := ''
            LastUpdate := GetTickCount64
            IdleCount := 0
            while ( Tool <> nil ) and ( Tool . Stage = etsRunning ) do:
                if Tool . ReadStdOutBeforeErr then:
                    HasOutput := ReadInputPipe ( Tool . Process . Output , OutputLine , false ) or ReadInputPipe ( Tool . Process . Stderr , StdErrLine , true )
                else:
                    HasOutput := ReadInputPipe ( Tool . Process . Stderr , StdErrLine , true ) or ReadInputPipe ( Tool . Process . Output , OutputLine , false )
                if HasOutput then:
                    IdleCount := 0
                else:
                    // no more pending output
                    if not Tool . Process . Running then:
                        break
                if ( fLines . Count > 0 ) and ( Abs ( int64 ( GetTickCount64 ) - LastUpdate ) > UpdateTimeDiff ) then:
                    {$IFDEF VerboseExtToolThread}
                    DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' ' , TimeToStr ( Now ) , ' ' , IntToStr ( GetTickCount64 ) , ' AddOutputLines ...' ] )
                    {$ENDIF}
                    Tool . AddOutputLines ( fLines )
                    {$IFDEF VerboseExtToolThread}
                    DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' AddOutputLines ok' ] )
                    {$ENDIF}
                    fLines . Clear
                    LastUpdate := GetTickCount64
                if ( not HasOutput ) then:
                    // no more pending output and process is still running
                    // => tool needs some time
                    if Tool . MaxIdleInMS > 0 then:
                        if IdleCount > Tool . MaxIdleInMS then:
                            break
                        Sleep ( 20 )
                        inc ( IdleCount , 20 )
                    else:
                        Sleep ( 50 )
            {$IFDEF VerboseExtToolThread}
            DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' end reading' ] )
            {$ENDIF}
            // add rest of output
            if ( OutputLine <> '' ) then:
                fLines . Add ( OutputLine )
            if ( StdErrLine <> '' ) then:
                fLines . Add ( StdErrLine )
            if ( Tool <> nil ) and ( fLines . Count > 0 ) then:
                {$IFDEF VerboseExtToolThread}
                DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' final AddOutputLines ...' ] )
                {$ENDIF}
                Tool . AddOutputLines ( fLines )
                {$IFDEF VerboseExtToolThread}
                DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' final AddOutputLines ok' ] )
                {$ENDIF}
                fLines . Clear
            try:
                if Tool . Stage >= etsStopped then:
                    {$IFDEF VerboseExtToolThread}
                    DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' not reading exit status, because already stopped' ] )
                    {$ENDIF}
                    exit
                {$IFDEF VerboseExtToolThread}
                DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' reading exit status ...' ] )
                {$ENDIF}
                if ( Tool . MaxIdleInMS < 1 ) or ( IdleCount < Tool . MaxIdleInMS ) then:
                    Tool . ExitStatus := Tool . Process . ExitStatus
                    Tool . ExitCode := Tool . Process . ExitCode
                {$IFDEF VerboseExtToolThread}
                if Tool . ExitStatus <> 0 then:
                    DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' exit status=' , IntToStr ( Tool . ExitStatus ) , ' ExitCode=' , IntToStr ( Tool . ExitCode ) ] )
            {$ENDIF}
            except:
                Tool . ErrorMessage := lisUnableToReadProcessExitStatus
        except:
            on E : Exception do:
                {$IFDEF VerboseExtToolThread}
                DebuglnThreadLog ( [ 'TExternalToolThread.Execute Exception ' , Title , ' run: ' , E . Message ] )
                {$ENDIF}
                if ( Tool <> nil ) and ( Tool . ErrorMessage = '' ) then:
                    Tool . ErrorMessage := E . Message
                    ErrMsg := GetExceptionStackTrace
                    {$IFDEF VerboseExtToolErrors}
                    DebuglnThreadLog ( ErrMsg )
                    {$ENDIF}
                    Tool . ErrorMessage := E . Message + LineEnding + ErrMsg
    finally:
        {$IFDEF VerboseExtToolThread}
        if fLines <> nil then:
            DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' cleaning up' ] )
        {$ENDIF}
        // clean up
        try:
            FreeAndNil ( fLines )
        except:
            on E : Exception do:
                {$IFDEF VerboseExtToolThread}
                DebuglnThreadLog ( [ 'TExternalToolThread.Execute adding pending messages: ' , E . Message ] )
                {$ENDIF}
                if Tool <> nil then:
                    Tool . ErrorMessage := Format ( lisFreeingBufferLines , [ E . Message ] )
    if Tool . Stage >= etsStopped then:
        {$IFDEF VerboseExtToolThread}
        DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' not cleaning up' ] )
        {$ENDIF}
        exit
    {$IFDEF VerboseExtToolThread}
    DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' ProcessStopped ...' ] )
    {$ENDIF}
    Tool . ProcessStopped
    {$IFDEF VerboseExtToolThread}
    DebuglnThreadLog ( [ 'TExternalToolThread.Execute ' , Title , ' Thread END' ] )
    {$ENDIF}

procedure TExternalToolThread . DebuglnThreadLog ( const Args : array of string ):
    var
        s , aFilename : String
        fs : TFileStream
        i : Integer
    s := '[' + IntToStr ( PtrUint ( GetThreadID ) ) + '] '
    for i := low ( Args ) to High ( Args ) do:
        s := s + Args [ i ]
    s := s + sLineBreak
    aFilename := 'TExternalToolThread-DebuglnThreadLog.txt'
    if FileExists ( aFilename ) then:
        fs := TFileStream . Create ( aFilename , fmOpenWrite or fmShareDenyNone )
    else:
        fs := TFileStream . Create ( aFilename , fmCreate or fmShareDenyNone )
    try:
        fs . Seek ( 0 , soEnd )
        fs . Write ( s [ 1 ] , length ( s ) )
    finally:
        fs . Free

destructor TExternalToolThread . Destroy:
    Tool := nil
    inherited Destroy

end.
