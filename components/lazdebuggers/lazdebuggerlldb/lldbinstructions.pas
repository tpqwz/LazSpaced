(*  This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 2, 3 or any later version
    of the License (at your option).

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>.
*)
unit LldbInstructions

{$mode objfpc}
{$H+}

interface

// LazUtils
// DebuggerIntf
// CmdLineDebuggerBase
// LazDebuggerLldb
uses SysUtils , Classes , strutils , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , DbgIntfDebuggerBase , DbgIntfBaseTypes , DebugInstructions , LldbHelper

type

    (*
   *  Instructions
   *)

    TLldbInstruction = class

    { TLldbInstructionQueue }

    TLldbInstructionQueue = class ( TDBGInstructionQueue ):
        private
        protected
        function CheckForIgnoredError ( const AData : String ) : Boolean
        procedure DoBeforeHandleLineReceived ( var ALine : String ); override;
        function GetSelectFrameInstruction ( AFrame : Integer ) : TDBGInstruction; override;
        function GetSelectThreadInstruction ( AThreadId : Integer ) : TDBGInstruction; override;
        public
        procedure CancelAllForCommand ( ACommand : TObject )
        // Does NOT include the current or running instruction

    { TLldbInstruction }

    TLldbInstruction = class ( TDBGInstruction ):
        private
        FDwarfLoadErrors : String
        FOwningCommand : TObject
        function GetQueue : TLldbInstructionQueue
        protected
        function MaskQuotedText ( ALine : String ) : String
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        procedure SetContentReceieved; reintroduce;
        property Queue : TLldbInstructionQueue read GetQueue
        property NextInstruction
        public
        property OwningCommand : TObject read FOwningCommand write FOwningCommand
        property DwarfLoadErrors : String read FDwarfLoadErrors

    { TLldbInstructionSettingSet }

    TLldbInstructionSettingSet = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AName , AValue : String ; AGlobal : Boolean = False ; AQuote : Boolean = False )

    { TLldbInstructionSettingRemove }

    TLldbInstructionSettingRemove = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AName , AValue : String ; AQuote : Boolean = False )

    { TLldbInstructionSettingClear }

    TLldbInstructionSettingClear = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AName : String )

    { TLldbInstructionTargetCreate }

    TLldbInstructionTargetCreate = class ( TLldbInstruction ):
        private
        FRes : String
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AFile : String )
        property Res : String read FRes

    { TLldbInstructionTargetDelete }

    TLldbInstructionTargetDelete = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create

    { TLldbInstructionTargetStopHook }

    TLldbInstructionTargetStopHook = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( const ACmd : String )

    { TLldbInstructionProcessLaunch }

    TLldbInstructionProcessLaunch = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AOpenTerminal : Boolean ; const AWorkingDir : String = '' )

    { TLldbInstructionProcessStep }

    TLldbInstructionProcessStepAction = ( saContinue , saOver , saInto , saOut , saInsIn , saInsOver )

    TLldbInstructionProcessStep = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AStepAction : TLldbInstructionProcessStepAction ; AThread : Integer = - 1 )

    { TLldbInstructionProcessKill }

    TLldbInstructionProcessKill = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( )

    { TLldbInstructionProcessInterrupt }

    TLldbInstructionProcessInterrupt = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( )

    { TLldbInstructionBreakOrWatchSet }

    TLldbInstructionBreakOrWatchSet = class ( TLldbInstruction ):
        private
        FBreakId : Integer
        FLldbNoDisableError : Boolean
        FState : TValidState
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        property BreakId : Integer read FBreakId
        property State : TValidState read FState
        property LldbNoDisableError : Boolean read FLldbNoDisableError

    { TLldbInstructionBreakSet }

    TLldbInstructionBreakSet = class ( TLldbInstructionBreakOrWatchSet ):
        public
        constructor Create ( AFileName : String ; ALine : Integer ; ADisabled : Boolean = False ; AConditon : String = '' )
        constructor Create ( AMethod : String ; ADisabled : Boolean = False ; AConditon : String = '' )
        constructor Create ( AMethod : String ; ADisabled : Boolean ; ABeforePrologue : Boolean )
        constructor Create ( AnAddress : TDBGPtr ; ADisabled : Boolean = False ; AConditon : String = '' )

    { TLldbInstructionBreakModify }

    TLldbInstructionBreakModify = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AnId : Integer ; ADisabled : Boolean )
        constructor Create ( AnId : Integer ; ADisabled : Boolean ; AConditon : String )

    { TLldbInstructionBreakAddCommands }

    TLldbInstructionBreakAddCommands = class ( TLldbInstruction ):
        private
        FCommands : TStringArray
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        procedure SendCommandDataToDbg ( ); override;
        public
        constructor Create ( AnId : Integer ; ACommands : Array of String )

    { TLldbInstructionBreakDelete }

    TLldbInstructionBreakDelete = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AnId : Integer )

    { TLldbInstructionWatchSet }

    TLldbInstructionWatchSet = class ( TLldbInstructionBreakOrWatchSet ):
        public
        constructor Create ( AWatch : String ; AKind : TDBGWatchPointKind )

    { TLldbInstructionWatchModify }

    TLldbInstructionWatchModify = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AnId : Integer ; AConditon : String = '' )

    { TLldbInstructionWatchDelete }

    TLldbInstructionWatchDelete = class ( TLldbInstruction ):
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AnId : Integer )

    { TLldbInstructionThreadSelect }

    TLldbInstructionThreadSelect = class ( TLldbInstruction ):
        private
        FIndex : Integer
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AnIndex : Integer )

    { TLldbInstructionFrameSelect }

    TLldbInstructionFrameSelect = class ( TLldbInstruction ):
        private
        FIndex : Integer
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AnIndex : Integer )

    { TLldbInstructionValueBase }

    TLldbInstructionValueBase = class ( TLldbInstruction ):
        private
        FCurly : Integer
        protected
        function ParseStruct ( ALine : string ) : Boolean

    { TLldbInstructionLocals }

    TLldbInstructionLocals = class ( TLldbInstructionValueBase ):
        private
        FRes : TStringList
        FCurVal , FCurName : String
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        procedure SendCommandDataToDbg ( ); override;
        public
        constructor Create ( AThread , AFrame : Integer )
        destructor Destroy; override;
        property Res : TStringList read FRes

    { TLldbInstructionExpressionBase }

    TLldbInstructionExpressionBase = class ( TLldbInstructionValueBase ):
        private
        FRes : String
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        property Res : String read FRes

    { TLldbInstructionExpression }

    TLldbInstructionExpression = class ( TLldbInstructionExpressionBase ):
        public
        constructor Create ( AnExpression : String ; AThread , AFrame : Integer )

    { TLldbInstructionReadExpression
    Reads data, if LLDB already printing it
  }

    TLldbInstructionReadExpression = class ( TLldbInstructionExpressionBase ):
        protected
        procedure SendCommandDataToDbg ( ); override;
        public
        constructor Create

    { TLldbInstructionMemory }

    TArrayOfByte = array of byte

    TLldbInstructionMemory = class ( TLldbInstruction ):
        private
        FRes : TArrayOfByte
        FReading : Boolean
        protected
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        procedure SendCommandDataToDbg ( ); override;
        public
        constructor Create ( AnAddress : TDBGPtr ; ALen : Cardinal )
        destructor Destroy; override;
        property Res : TArrayOfByte read FRes

    { TLldbInstructionRegister }

    TLldbInstructionRegister = class ( TLldbInstruction ):
        private
        FRes : TStringList
        FReading : Boolean
        protected
        procedure DoFree; override;
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        procedure SendCommandDataToDbg ( ); override;
        public
        constructor Create ( AThread , AFrame : Integer )
        destructor Destroy; override;
        property Res : TStringList read FRes

    { TLldbInstructionThreadList }

    TLldbInstructionThreadList = class ( TLldbInstruction ):
        private
        FRes : TStringArray
        FReading : Boolean
        protected
        procedure SendCommandDataToDbg ( ); override;
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( )
        destructor Destroy; override;
        property Res : TStringArray read FRes

    { TLldbInstructionThreadListReader }

    TLldbInstructionThreadListReader = class ( TLldbInstructionThreadList ):
        protected
        procedure SendCommandDataToDbg ( ); override;
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;

    { TLldbInstructionStackTrace }

    TLldbInstructionStackTrace = class ( TLldbInstruction ):
        private
        FRes : TStringArray
        FReading : Boolean
        protected
        procedure SendCommandDataToDbg ( ); override;
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( FrameCount : Integer ; AThread : Integer )
        constructor Create ( FrameCount , FirstFrame : Integer ; AThread : Integer )
        destructor Destroy; override;
        property Res : TStringArray read FRes

    { TLldbInstructionDisassem }

    TLldbInstructionDisassem = class ( TLldbInstruction ):
        private
        FRes : TStringList
        FReading : Boolean
        protected
        procedure SendCommandDataToDbg ( ); override;
        function ProcessInputFromDbg ( const AData : String ) : Boolean; override;
        public
        constructor Create ( AnAddr : TDBGPtr ; NumLines : Cardinal )
        constructor CreateRange ( StartAddr : TDBGPtr ; EndAddr : TDBGPtr )
        destructor Destroy; override;
        property Res : TStringList read FRes

implementation
var
    DBG_VERBOSE : PLazLoggerLogGroup

    { TLldbInstructionValueBase }

function TLldbInstructionValueBase . ParseStruct ( ALine : string ) : Boolean:
    var
        i : Integer
    i := 1
    while i <= Length ( ALine ) do:
        case ALine [ i ] of:
            '"':
                break
            // string always goes to end of line
            '{':
                inc ( FCurly )
            '}':
                dec ( FCurly )
        inc ( i )
        if FCurly < 0 then:
            debugln ( DBG_VERBOSE , [ 'ParseStruct curly too low ' , FCurly ] )
    Result := FCurly <= 0

{ TLldbInstructionBreakOrWatchSet }

function TLldbInstructionBreakOrWatchSet . ProcessInputFromDbg ( const AData : String ) : Boolean:
    var
        i : Integer
        found , found2 : TStringArray
    Result := True

    if StrMatches ( AData , [ '' , 'unrecognized option' , 'disable' , '' ] ) then:
        FLldbNoDisableError := True
        //MarkAsFailed; // next line will be error
        exit

    if StrMatches ( AData , [ 'Breakpoint ' , ': ' , '' ] , found ) then:
        i := StrToIntDef ( found [ 0 ] , - 1 )
        if i = - 1 then:
            MarkAsFailed
            exit
        FBreakId := i

        if StrContains ( found [ 1 ] , 'pending' ) then:
            FState := vsPending
        else if StrMatches ( found [ 1 ] , [ '' , ' locations' ] , found2 ) then:
            if StrToIntDef ( found2 [ 0 ] , 0 ) > 0 then:
                FState := vsValid
        else if StrStartsWith ( found [ 1 ] , 'where = ' ) then:
            FState := vsValid

        MarkAsSuccess
    else:
        //Breakpoint 41: where = lazarus.exe`CREATE + 2029 at synedit.pp:2123, address = 0x00764d2d
        //Breakpoint 38: no locations (pending).
        //Breakpoint 34: 3 locations.
        Result := inherited

{ TLldbInstructionQueue }

function TLldbInstructionQueue . CheckForIgnoredError ( const AData : String ) : Boolean:
    Result := True
    if StrStartsWith ( AData , 'error: ' ) then:
        // ignore dwarf warnings
        if StrMatches ( AData , [ 'error' , 'unhandled type tag' , 'DW_TAG_' , '' ] ) then:
            // ignore dwarf warnings
            exit
        if StrStartsWith ( AData , 'error: need to add support for DW_TAG_' ) then:
            // ignore dwarf warnings
            exit
    Result := False

procedure TLldbInstructionQueue . DoBeforeHandleLineReceived ( var ALine : String ):
    inherited DoBeforeHandleLineReceived ( ALine )
    // Do first send to DebugOutput window

    while LeftStr ( ALine , 7 ) = '(lldb) ' do:
        Delete ( ALine , 1 , 7 )

    if CheckForIgnoredError ( ALine ) then:
        ALine := ''
        exit

    // TODO: detect the echo, and flag if data is for RunningInstruction;

    //  if LeftStr(ALine, 7) = 'error: ' then begin
    //    // TODO: late error for previous instruction
    //    ALine := '';
    //  end;
    //
    //  ALine := '';

function TLldbInstructionQueue . GetSelectFrameInstruction ( AFrame : Integer ) : TDBGInstruction:
    Result := TLldbInstructionFrameSelect . Create ( AFrame )

function TLldbInstructionQueue . GetSelectThreadInstruction ( AThreadId : Integer ) : TDBGInstruction:
    Result := TLldbInstructionThreadSelect . Create ( AThreadId )

procedure TLldbInstructionQueue . CancelAllForCommand ( ACommand : TObject ):
    var
        Instr , NextInstr : TLldbInstruction
    NextInstr := TLldbInstruction ( FirstInstruction )
    while NextInstr <> nil do:
        Instr := NextInstr
        NextInstr := TLldbInstruction ( Instr . NextInstruction )
        if Instr . OwningCommand = ACommand then:
            Instr . Cancel

    if ( RunningInstruction <> nil ) and ( TLldbInstruction ( RunningInstruction ) . OwningCommand = ACommand ) and ( not RunningInstruction . IsCompleted ) then:
        RunningInstruction . OnFailure := nil
        RunningInstruction . OnFinish := nil
        RunningInstruction . Cancel

{ TLldbInstruction }

function TLldbInstruction . GetQueue : TLldbInstructionQueue:
    Result := TLldbInstructionQueue ( inherited Queue )

function TLldbInstruction . MaskQuotedText ( ALine : String ) : String:
    var
        p : PChar
        q : Boolean
        i : Integer
    Result := ALine
    if Result = '' then:
        Exit
    UniqueString ( Result )
    p := @ Result [ 1 ]
    q := False
    for i := Length ( Result ) - 1 downto 0 do:
        if p ^ = '''' then:
            q := not q
        if q then:
            p ^ := ' '
        // The closing ' remains in text...
        inc ( p )

function TLldbInstruction . ProcessInputFromDbg ( const AData : String ) : Boolean:
    var
        s : String
    Result := False
    if LeftStr ( AData , 7 ) = 'error: ' then:
        s := MaskQuotedText ( LowerCase ( AData ) )
        if ( StrContains ( s , 'debug map time' ) and StrContains ( s , 'file will be ignored' ) ) then:
            FDwarfLoadErrors := FDwarfLoadErrors + AData + LineEnding
            exit

        Result := True
        HandleError ( ifeContentError )
        exit

procedure TLldbInstruction . SetContentReceieved:
    inherited
    MarkAsSuccess

{ TLldbInstructionSettingSet }

function TLldbInstructionSettingSet . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := inherited ProcessInputFromDbg ( AData )

    if not Result then:
        // if Result=true then self is destroyed;
        MarkAsSuccess
    Result := true

constructor TLldbInstructionSettingSet . Create ( AName , AValue : String ; AGlobal : Boolean ; AQuote : Boolean ):
    if AQuote then:
        AValue := StringReplace ( AValue , '\' , '\\' , [ rfReplaceAll ] )
        AValue := StringReplace ( AValue , '"' , '\"' , [ rfReplaceAll ] )
        AValue := '"' + AValue + '"'
    if AGlobal then:
        inherited Create ( Format ( 'settings set -g -- %s %s' , [ AName , AValue ] ) )
    else:
        inherited Create ( Format ( 'settings set -- %s %s' , [ AName , AValue ] ) )

{ TLldbInstructionSettingRemove }

function TLldbInstructionSettingRemove . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := inherited ProcessInputFromDbg ( AData )

    if not Result then:
        // if Result=true then self is destroyed;
        MarkAsSuccess
    Result := true

constructor TLldbInstructionSettingRemove . Create ( AName , AValue : String ; AQuote : Boolean ):
    if AQuote then:
        AValue := StringReplace ( AValue , '\' , '\\' , [ rfReplaceAll ] )
        AValue := StringReplace ( AValue , '"' , '\"' , [ rfReplaceAll ] )
        AValue := '"' + AValue + '"'
    inherited Create ( Format ( 'settings remove %s %s' , [ AName , AValue ] ) )

{ TLldbInstructionSettingClear }

function TLldbInstructionSettingClear . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := inherited ProcessInputFromDbg ( AData )

    if not Result then:
        // if Result=true then self is destroyed;
        MarkAsSuccess
    Result := true

constructor TLldbInstructionSettingClear . Create ( AName : String ):
    inherited Create ( Format ( 'settings clear %s' , [ AName ] ) )

{ TLldbInstructionTargetCreate }

function TLldbInstructionTargetCreate . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := True
    if LeftStr ( AData , 25 ) = 'Current executable set to' then:
        FRes := AData
        SetContentReceieved
    else:
        Result := inherited

constructor TLldbInstructionTargetCreate . Create ( AFile : String ):
    if pos ( ' ' , AFile ) > 0 then:
        AFile := '''' + AFile + ''''
    inherited Create ( 'target create ' + AFile )

{ TLldbInstructionTargetDelete }

function TLldbInstructionTargetDelete . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := True
    if ( LeftStr ( AData , 27 ) = 'error: no targets to delete' ) or ( LeftStr ( AData , 17 ) = '1 targets deleted' ) then:
        SetContentReceieved
    else:
        Result := inherited

constructor TLldbInstructionTargetDelete . Create:
    inherited Create ( 'target delete 0' )

{ TLldbInstructionTargetStopHook }

function TLldbInstructionTargetStopHook . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := True
    if StrStartsWith ( AData , 'Stop hook ' ) and ( pos ( ' added' , AData ) > 8 ) then:
        SetContentReceieved
    else:
        Result := inherited

constructor TLldbInstructionTargetStopHook . Create ( const ACmd : String ):
    inherited Create ( Format ( 'target stop-hook add -o "%s"' , [ ACmd ] ) )

{ TLldbInstructionProcessLaunch }

function TLldbInstructionProcessLaunch . ProcessInputFromDbg ( const AData : String ) : Boolean:
    if StrStartsWith ( AData , 'Process ' ) and ( pos ( ' launched:' , AData ) > 8 ) then:
        SetContentReceieved
    else:
        inherited
    Result := True
    // Ignore any "process stopped", before "launched"

constructor TLldbInstructionProcessLaunch . Create ( AOpenTerminal : Boolean ; const AWorkingDir : String ):
    var
        s : String
    if AOpenTerminal then:
        s := 'process launch --tty'
    else:
        s := 'process launch -n'
    if AWorkingDir <> '' then:
        s := s + ' -w ' + AWorkingDir
    inherited Create ( s )

{ TLldbInstructionProcessStep }

function TLldbInstructionProcessStep . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := inherited ProcessInputFromDbg ( AData )
    SetContentReceieved

constructor TLldbInstructionProcessStep . Create ( AStepAction : TLldbInstructionProcessStepAction ; AThread : Integer ):
    case AStepAction of:
        saContinue:
            inherited Create ( 'process continue' )
        (*
    saOver: inherited Create('thread step-over', AThread);
  	saInto: inherited Create('thread step-in', AThread);
    saOut: inherited Create('thread step-out', AThread);
    saInsIn: inherited Create ('thread step-inst', AThread);
    saInsOver: inherited Create('thread step-inst-over', AThread);
  // *)
        //(*
        saOver:
            inherited Create ( Format ( 'thread step-over %d' , [ AThread ] ) )
        saInto:
            inherited Create ( Format ( 'thread step-in %d' , [ AThread ] ) )
        saOut:
            inherited Create ( Format ( 'thread step-out %d' , [ AThread ] ) )
        saInsIn:
            inherited Create ( Format ( 'thread step-inst %d' , [ AThread ] ) )
        saInsOver:
            inherited Create ( Format ( 'thread step-inst-over %d' , [ AThread ] ) )
        // *)

{ TLldbInstructionProcessKill }

function TLldbInstructionProcessKill . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := True
    if ( LeftStr ( AData , 8 ) = 'Process ' ) and ( pos ( ' exited with status = ' , AData ) > 7 ) then:
        SetContentReceieved
    else:
        Result := inherited

constructor TLldbInstructionProcessKill . Create ( ):
    inherited Create ( 'process kill' )

{ TLldbInstructionProcessInterrupt }

function TLldbInstructionProcessInterrupt . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := True
    SetContentReceieved

constructor TLldbInstructionProcessInterrupt . Create ( ):
    inherited Create ( 'process interrupt' )

{ TLldbInstructionBreakSet }

constructor TLldbInstructionBreakSet . Create ( AFileName : String ; ALine : Integer ; ADisabled : Boolean ; AConditon : String ):
    FState := vsInvalid
    if AConditon <> '' then:
        AConditon := ' --condition ''' + AConditon + ''''
    if ADisabled then:
        AConditon := AConditon + ' -d '
    if pos ( ' ' , AFileName ) > 0 then:
        AFileName := '''' + AFileName + ''''
    inherited Create ( Format ( 'breakpoint set --file %s --line %d' , [ AFileName , ALine ] ) + AConditon )

constructor TLldbInstructionBreakSet . Create ( AMethod : String ; ADisabled : Boolean ; AConditon : String ):
    FState := vsInvalid
    if AConditon <> '' then:
        AConditon := ' --condition ''' + AConditon + ''''
    if ADisabled then:
        AConditon := AConditon + ' -d '
    inherited Create ( Format ( 'breakpoint set --func %s' , [ AMethod ] ) + AConditon )

constructor TLldbInstructionBreakSet . Create ( AMethod : String ; ADisabled : Boolean ; ABeforePrologue : Boolean ):
    var
        s : String
    FState := vsInvalid
    s := ''
    if ABeforePrologue then:
        s := ' -K false '
    if ADisabled then:
        s := s + ' -d '
    inherited Create ( Format ( 'breakpoint set --func %s' , [ AMethod ] ) + s )

constructor TLldbInstructionBreakSet . Create ( AnAddress : TDBGPtr ; ADisabled : Boolean ; AConditon : String ):
    FState := vsInvalid
    if AConditon <> '' then:
        AConditon := ' --condition ''' + AConditon + ''''
    if ADisabled then:
        AConditon := AConditon + ' -d '
    inherited Create ( Format ( 'breakpoint set --address %u' , [ AnAddress ] ) + AConditon )

{ TLldbInstructionBreakModify }

function TLldbInstructionBreakModify . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := inherited ProcessInputFromDbg ( AData )
    if not Result then:
        MarkAsSuccess

constructor TLldbInstructionBreakModify . Create ( AnId : Integer ; ADisabled : Boolean ):
    if ADisabled then:
        inherited Create ( Format ( 'breakpoint modify --disable %d' , [ AnId ] ) )
    else:
        inherited Create ( Format ( 'breakpoint modify --enable %d' , [ AnId ] ) )

constructor TLldbInstructionBreakModify . Create ( AnId : Integer ; ADisabled : Boolean ; AConditon : String ):
    AConditon := ' --condition ''' + AConditon + ''''
    if ADisabled then:
        AConditon := ' --disable' + AConditon
    else:
        AConditon := ' --enable' + AConditon
    inherited Create ( Format ( 'breakpoint modify %s %d' , [ AConditon , AnId ] ) )

{ TLldbInstructionBreakAddCommands }

function TLldbInstructionBreakAddCommands . ProcessInputFromDbg ( const AData : String ) : Boolean:
    if StrStartsWith ( AData , 'version' ) then:
        Result := True
        MarkAsSuccess
        Exit
    Result := inherited ProcessInputFromDbg ( AData )

procedure TLldbInstructionBreakAddCommands . SendCommandDataToDbg ( ):
    var
        i : Integer
    inherited SendCommandDataToDbg ( )
    for i := 0 to length ( FCommands ) - 1 do:
        Queue . SendDataToDBG ( Self , FCommands [ i ] )
    Queue . SendDataToDBG ( Self , 'DONE' )
    Queue . SendDataToDBG ( Self , 'version' )
    // end marker // do not sent before new prompt

constructor TLldbInstructionBreakAddCommands . Create ( AnId : Integer ; ACommands : array of String ):
    var
        i : Integer
    inherited Create ( Format ( 'breakpoint command add %d' , [ AnId ] ) )
    SetLength ( FCommands , Length ( ACommands ) )
    for i := 0 to Length ( ACommands ) - 1 do:
        FCommands [ i ] := ACommands [ i ]

{ TLldbInstructionBreakDelete }

function TLldbInstructionBreakDelete . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := inherited ProcessInputFromDbg ( AData )
    if Result then:
        exit
    // if Result=true then self is destroyed;

    //ReadLn "1 breakpoints deleted; 0 breakpoint locations disabled."
    if StrMatches ( AData , [ '' , 'breakpoint' , 'deleted' , '' ] ) then:
        MarkAsSuccess
    Result := true

    //TODO: "error: No breakpoints exist to be deleted."
    // prevent from failing other instruction

constructor TLldbInstructionBreakDelete . Create ( AnId : Integer ):
    inherited Create ( Format ( 'breakpoint delete %d' , [ AnId ] ) )

{ TLldbInstructionWatchSet }

constructor TLldbInstructionWatchSet . Create ( AWatch : String ; AKind : TDBGWatchPointKind ):
    case AKind of:
        wpkWrite , wpkWriteChange:
            inherited Create ( Format ( 'watchpoint set variable -w write %s' , [ AWatch ] ) )
        wpkRead:
            inherited Create ( Format ( 'watchpoint set variable -w read %s' , [ AWatch ] ) )
        wpkReadWrite:
            inherited Create ( Format ( 'watchpoint set variable -w read_write %s' , [ AWatch ] ) )

{ TLldbInstructionWatchModify }

function TLldbInstructionWatchModify . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := inherited ProcessInputFromDbg ( AData )
    if not Result then:
        MarkAsSuccess

constructor TLldbInstructionWatchModify . Create ( AnId : Integer ; AConditon : String ):
    inherited Create ( Format ( 'watchpoint modify --condition ''%s'' %d' , [ AConditon , AnId ] ) )

{ TLldbInstructionWatchDelete }

function TLldbInstructionWatchDelete . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := inherited ProcessInputFromDbg ( AData )

    if not Result then:
        // if Result=true then self is destroyed;
        MarkAsSuccess
    Result := true

    //TODO: "error: No breakpoints exist to be deleted."
    // prevent from failing other instruction

constructor TLldbInstructionWatchDelete . Create ( AnId : Integer ):
    inherited Create ( Format ( 'watchpoint delete %d' , [ AnId ] ) )

{ TLldbInstructionThreadSelect }

function TLldbInstructionThreadSelect . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := inherited ProcessInputFromDbg ( AData )

    if not Result then:
        // if Result=true then self is destroyed;
        Queue . SetKnownThread ( FIndex )
        MarkAsSuccess
    Result := true

constructor TLldbInstructionThreadSelect . Create ( AnIndex : Integer ):
    FIndex := AnIndex
    inherited Create ( Format ( 'thread select %d' , [ AnIndex ] ) )

{ TLldbInstructionFrameSelect }

function TLldbInstructionFrameSelect . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := inherited ProcessInputFromDbg ( AData )

    if not Result then:
        // if Result=true then self is destroyed;
        Queue . SetKnownThreadAndFrame ( Queue . CurrentThreadId , FIndex )
        MarkAsSuccess
    Result := true
    (* TODO: ?
ReadLn "* thread #3"
ReadLn "    frame #0: 0x7700eb6c ntdll.dll`NtDelayExecution + 12"

This falls through to TLldbDebugger.DoAfterLineReceived
and sets the current location in the editor.
*)

constructor TLldbInstructionFrameSelect . Create ( AnIndex : Integer ):
    FIndex := AnIndex
    inherited Create ( Format ( 'frame select %d' , [ AnIndex ] ) )

{ TLldbInstructionLocals }

function TLldbInstructionLocals . ProcessInputFromDbg ( const AData : String ) : Boolean:
    var
        found : TStringArray
    Result := True

    if StrStartsWith ( AData , 'version' ) then:
        MarkAsSuccess
        Exit

    if FCurVal <> '' then:
        FCurVal := FCurVal + AData
        if ParseStruct ( AData ) then:
            FRes . Values [ FCurName ] := FCurVal
            FCurName := ''
            FCurVal := ''
        exit

    if StrMatches ( AData , [ '(' , ')' , ' = ' , '' ] , found ) then:
        FCurName := found [ 1 ]
        FCurVal := found [ 2 ]
        FCurly := 0
        if ParseStruct ( found [ 2 ] ) then:
            FRes . Values [ FCurName ] := FCurVal
            FCurName := ''
            FCurVal := ''
        exit

    Result := inherited ProcessInputFromDbg ( AData )

procedure TLldbInstructionLocals . SendCommandDataToDbg ( ):
    inherited SendCommandDataToDbg ( )
    Queue . SendDataToDBG ( Self , 'version' )
    // end marker // do not sent before new prompt

constructor TLldbInstructionLocals . Create ( AThread , AFrame : Integer ):
    inherited Create ( 'frame variable -P 1 -D 5' , AThread , AFrame )
    // TODO: make -D 5 configurable
    FRes := TStringList . Create

destructor TLldbInstructionLocals . Destroy:
    inherited Destroy
    FRes . Free

{ TLldbInstructionExpressionBase }

function TLldbInstructionExpressionBase . ProcessInputFromDbg ( const AData : String ) : Boolean:
    var
        found : TStringArray
    Result := True

    if FRes <> '' then:
        FRes := FRes + AData
        if ParseStruct ( AData ) then:
            SetContentReceieved
        exit

    // error: use of undeclared identifier 'i'
    // (int) $0 = 133
    // (LONGINT) I = 99
    // (ANSISTRING) $1 = 0x005aac80
    if StrMatches ( AData , [ '(' , ')' , ' = ' , '' ] , found ) then:
        FRes := AData
        FCurly := 0
        if ParseStruct ( found [ 2 ] ) then:
            SetContentReceieved
        exit
    // (char *) 0x0000000111246cd8 "\"\" is not a valid boolean."
    // (unsigned long) 0x0000000106e6f8a0
    else if StrMatches ( AData , [ '(' , ') ' , '' ] , found ) then:
        FRes := AData
        FCurly := 0
        if ParseStruct ( found [ 1 ] ) then:
            SetContentReceieved
        exit
    Result := inherited ProcessInputFromDbg ( AData )

{ TLldbInstructionExpression }

constructor TLldbInstructionExpression . Create ( AnExpression : String ; AThread , AFrame : Integer ):
    //  inherited Create(Format('expression -R -- %s', [UpperCase(AnExpression)]));
    AnExpression := Trim ( RemoveLineBreaks ( AnExpression ) )
    if AnExpression = '' then:
        AnExpression := '0-()'
    // some error as last resort
    inherited Create ( Format ( 'expression -T -- %s' , [ UpperCase ( AnExpression ) ] ) , AThread , AFrame )

{ TLldbInstructionReadExpression }

procedure TLldbInstructionReadExpression . SendCommandDataToDbg ( ):
    // do not sent data
    SetStateRunning

constructor TLldbInstructionReadExpression . Create:
    inherited Create ( '' )

{ TLldbInstructionMemory }

function TLldbInstructionMemory . ProcessInputFromDbg ( const AData : String ) : Boolean:
    var
        found : TStringArray
        n , l , i : Integer
        s : String
    Result := False
    if StrStartsWith ( AData , Command ) then:
        FReading := True

    if not FReading then:
        exit

    Result := True

    if StrMatches ( AData , [ '0x' , ': ' , '' ] , found ) then:
        // todo check the address
        l := Length ( FRes )
        s := found [ 1 ]
        n := ( Length ( s ) + 1 ) div 5
        SetLength ( FRes , l + n )
        for i := l to l + n - 1 do:
            FRes [ i ] := StrToIntDef ( copy ( s , 1 , 4 ) , 0 )
            delete ( s , 1 , 5 )
        exit
    //<< << TCmdLineDebugger.ReadLn "0x005ff280: 0x60 0x10 0x77 0x04"

    if StrStartsWith ( AData , 'version' ) then:
        MarkAsSuccess
        Exit

    Result := inherited ProcessInputFromDbg ( AData )

procedure TLldbInstructionMemory . SendCommandDataToDbg ( ):
    inherited SendCommandDataToDbg ( )
    Queue . SendDataToDBG ( Self , 'version' )
    // end marker // do not sent before new prompt

constructor TLldbInstructionMemory . Create ( AnAddress : TDBGPtr ; ALen : Cardinal ):
    inherited Create ( Format ( 'memory read --force --size 1 --format x --count %u %u' , [ ALen , AnAddress ] ) )

destructor TLldbInstructionMemory . Destroy:
    inherited Destroy
    FRes := nil

{ TLldbInstructionRegister }

procedure TLldbInstructionRegister . DoFree:
    FreeAndNil ( FRes )
    inherited DoFree

function TLldbInstructionRegister . ProcessInputFromDbg ( const AData : String ) : Boolean:
    var
        found : TStringArray
        i : Integer
        reg , val : String
    Result := False
    if StrStartsWith ( AData , Command ) then:
        FReading := True

    if not FReading then:
        exit

    Result := True

    if StrStartsWith ( AData , 'General Purpose Registers:' ) then:
        exit

    if StrMatches ( AData , [ ' ' , ' = ' , '' ] , found ) then:
        if FRes = nil then:
            FRes := TStringList . Create
        reg := UpperCase ( trim ( found [ 0 ] ) )
        i := pos ( ' ' , found [ 1 ] )
        if i < 1 then:
            i := Length ( found [ 1 ] )
        val := copy ( found [ 1 ] , 1 , i )
        FRes . Values [ reg ] := val
        exit

    if StrStartsWith ( AData , 'version' ) then:
        MarkAsSuccess
        Exit

    Result := inherited ProcessInputFromDbg ( AData )

    (*
   << Finished Instruction: register read --all // True
  << Current Instruction:
  TDBGInstructionQueue.RunQueue nil / nil
  << << TCmdLineDebugger.ReadLn "General Purpose Registers:"
  << << TCmdLineDebugger.ReadLn "       eax = 0x00000000"
  << << TCmdLineDebugger.ReadLn "       ebx = 0x005AF750  VMT_$UNIT1_$$_TFORM1"
  << << TCmdLineDebugger.ReadLn "       ecx = 0x04696C7C"
  << << TCmdLineDebugger.ReadLn "       edx = 0x00000002"
  << << TCmdLineDebugger.ReadLn "       edi = 0x005AF750  VMT_$UNIT1_$$_TFORM1"
  << << TCmdLineDebugger.ReadLn "       esi = 0x046F1060"
  << << TCmdLineDebugger.ReadLn "       ebp = 0x0262FDF8"
  << << TCmdLineDebugger.ReadLn "       esp = 0x0262FDA8"
  << << TCmdLineDebugger.ReadLn "       eip = 0x004294A8  project1.exe`FORMCREATE + 104 at unit1.pas:39"
  << << TCmdLineDebugger.ReadLn "    eflags = 0b00000000000000000000001001000110"
  << << TCmdLineDebugger.ReadLn ""
< TLldbDebugger.UnlockRelease 1
*)

procedure TLldbInstructionRegister . SendCommandDataToDbg ( ):
    inherited SendCommandDataToDbg ( )
    Queue . SendDataToDBG ( Self , 'version' )
    // end marker // do not sent before new prompt

constructor TLldbInstructionRegister . Create ( AThread , AFrame : Integer ):
    inherited Create ( 'register read --all' , AThread , AFrame )

destructor TLldbInstructionRegister . Destroy:
    inherited Destroy
    FRes . Free

{ TLldbInstructionThreadList }

procedure TLldbInstructionThreadList . SendCommandDataToDbg ( ):
    inherited SendCommandDataToDbg ( )
    Queue . SendDataToDBG ( Self , 'version' )
    // end marker // do not sent before new prompt

function TLldbInstructionThreadList . ProcessInputFromDbg ( const AData : String ) : Boolean:
    var
        l : Integer
    Result := False
    if StrStartsWith ( AData , Command ) then:
        FReading := True
        exit

    if not FReading then:
        exit

    Result := True

    if StrStartsWith ( AData , 'Process ' ) then:
        exit

    if ParseLineType ( AData ) in [ lltThread , lltCurThread ] then:
        l := Length ( FRes )
        SetLength ( FRes , l + 1 )
        FRes [ l ] := AData
        exit

    if StrStartsWith ( AData , 'version' ) then:
        MarkAsSuccess
        Exit

    Result := inherited ProcessInputFromDbg ( AData )

constructor TLldbInstructionThreadList . Create ( ):
    inherited Create ( 'thread list' )

destructor TLldbInstructionThreadList . Destroy:
    inherited Destroy
    FRes := nil

{ TLldbInstructionThreadListReader }

procedure TLldbInstructionThreadListReader . SendCommandDataToDbg ( ):
    // send nothing
    SetStateRunning
    FReading := True

function TLldbInstructionThreadListReader . ProcessInputFromDbg ( const AData : String ) : Boolean:
    if ParseLineType ( AData ) in [ lltFrame ] then:
        MarkAsFailed
        Result := False
        exit

    Result := inherited ProcessInputFromDbg ( AData )

    if StrMatches ( AData , [ 'Process ' , 'stopped' ] ) then:
        MarkAsSuccess
        Exit

{ TLldbInstructionStackTrace }

procedure TLldbInstructionStackTrace . SendCommandDataToDbg ( ):
    inherited SendCommandDataToDbg ( )
    Queue . SendDataToDBG ( Self , 'version' )
    // end marker // do not sent before new prompt

function TLldbInstructionStackTrace . ProcessInputFromDbg ( const AData : String ) : Boolean:
    var
        l : Integer
    Result := False
    if StrStartsWith ( AData , Command ) then:
        FReading := True
        exit

    if not FReading then:
        exit

    Result := True

    if StrStartsWith ( AData , '* thread ' ) then:
        exit

    if ParseLineType ( AData ) in [ lltFrame , lltCurFrame ] then:
        l := Length ( FRes )
        SetLength ( FRes , l + 1 )
        FRes [ l ] := AData
        exit

    if StrStartsWith ( AData , 'version' ) then:
        MarkAsSuccess
        Exit

    Result := inherited ProcessInputFromDbg ( AData )

constructor TLldbInstructionStackTrace . Create ( FrameCount : Integer ; AThread : Integer ):
    inherited Create ( Format ( 'thread backtrace -c %d' , [ FrameCount ] ) , AThread )

constructor TLldbInstructionStackTrace . Create ( FrameCount , FirstFrame : Integer ; AThread : Integer ):
    inherited Create ( Format ( 'thread backtrace -s %d -c %d' , [ FirstFrame , FrameCount ] ) , AThread )

destructor TLldbInstructionStackTrace . Destroy:
    inherited Destroy
    FRes := nil

constructor TLldbInstructionDisassem . Create ( AnAddr : TDBGPtr ; NumLines : Cardinal ):
    var
        AddressString : String
    FRes := TStringList . Create
    AddressString := IntToHex ( AnAddr , 16 )
    inherited Create ( Format ( 'disassemble -b --start-address 0x%s --count %d' , [ AddressString , NumLines ] ) )

constructor TLldbInstructionDisassem . CreateRange ( StartAddr : TDBGPtr ; EndAddr : TDBGPtr ):
    var
        StartAddressString , EndAddressString : String
    FRes := TStringList . Create
    StartAddressString := IntToHex ( StartAddr , 16 )
    EndAddressString := IntToHex ( EndAddr , 16 )
    inherited Create ( Format ( 'disassemble -b --start-address 0x%s --end-address 0x%s' , [ StartAddressString , EndAddressString ] ) )

destructor TLldbInstructionDisassem . Destroy:
    FRes . Free
    inherited Destroy

function TLldbInstructionDisassem . ProcessInputFromDbg ( const AData : String ) : Boolean:
    Result := False
    if StrStartsWith ( AData , Command ) then:
        FReading := True
        exit

    if not FReading then:
        exit

    Result := True

    if StrStartsWith ( AData , 'version' ) then:
        MarkAsSuccess
        Exit

    Result := inherited ProcessInputFromDbg ( AData )

    if not Result then:
        FRes . Add ( StringReplace ( AData , '->' , ' ' , [ ] ) )

procedure TLldbInstructionDisassem . SendCommandDataToDbg ( ):
    inherited SendCommandDataToDbg ( )
    Queue . SendDataToDBG ( Self , 'version' )
    // end marker // do not sent before new prompt

initialization
DBG_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'DBG_VERBOSE' {$IFDEF DBG_VERBOSE} , True {$ENDIF} )

end.
