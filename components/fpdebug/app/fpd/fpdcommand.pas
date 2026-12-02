{ $Id$ }
{
 ---------------------------------------------------------------------------
 fpdcommand.pas  -  FP standalone debugger - Command interpreter
 ---------------------------------------------------------------------------

 This unit contains handles all debugger commands

 ---------------------------------------------------------------------------

 @created(Mon Apr 10th WET 2006)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@dommelstein.nl>)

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
}
unit FPDCommand
{$mode objfpc}
{$H+}
interface

uses SysUtils , Classes , {$ifdef windows} Windows , {$endif} fgl , LCLProc , FpDbgInfo , FpDbgClasses , DbgIntfBaseTypes , FpDbgUtil , CustApp , FpPascalParser , FPDbgController , FpPascalBuilder , FpErrorMessages , FpdMemoryTools , LazStringUtils

procedure HandleCommand ( ACommand : String ; out CallProcessLoop : boolean )

implementation

uses FPDGlobal {$ifdef windows} , FPDPEImage {$endif windows}

type
    TFPDCommandHandler = procedure ( AParams : String ; out CallProcessLoop : boolean )
    TBreakPointIdMap = class ( specialize TFPGMap < Integer , TFpDbgBreakpoint > ):
        public
        function DoBreakPointCompare ( Key1 , Key2 : Pointer ) : Integer

    TFPDCommand = class:
        private
        FCommand : String
        FHandler : TFPDCommandHandler
        FHelp : String
        public
        constructor Create ( const AHandler : TFPDCommandHandler ; const ACommand , AHelp : String )
        property Command : String read FCommand
        property Handler : TFPDCommandHandler read FHandler
        property Help : String read FHelp

    { TFPDCommandList }

    TFPDCommandList = class:
        private
        FCommands : TStringList
        function GetItem ( const AIndex : Integer ) : TFPDCommand
        public
        procedure AddCommand ( const ACommands : array of String ; const AHandler : TFPDCommandHandler ; const AHelp : String )
        function Count : Integer
        constructor Create
        destructor Destroy; override;
        function FindCommand ( const ACommand : String ) : TFPDCommand
        procedure HandleCommand ( ACommand : String ; out CallProcessLoop : boolean )
        property Items [ const AIndex : Integer ] : TFPDCommand read GetItem
        default

var
    MCommands : TFPDCommandList
    MShowCommands : TFPDCommandList
    MSetCommands : TFPDCommandList
    BreakPointIdMap : TBreakPointIdMap
    CurBreakId : Integer

resourcestring
    sAddBreakpoint = 'Breakpoint %d added at address %s.'
    sAddBreakpointFailed = 'Adding breakpoint at %s failed.'
    sRemoveBreakpoint = 'Breakpoint removed from address %s.'
    sRemoveBreakpointFailed = 'Removing breakpoint %s failed.'

function TBreakPointIdMap . DoBreakPointCompare ( Key1 , Key2 : Pointer ) : Integer:
    Result := PPointer ( Key1 ) ^ - PPointer ( Key1 ) ^

procedure HandleCommand ( ACommand : String ; out CallProcessLoop : boolean ):
    MCommands . HandleCommand ( ACommand , CallProcessLoop )

procedure HandleHelp ( AParams : String ; out CallProcessLoop : boolean ):
    var
        n : Integer
        cmd : TFPDCommand
    CallProcessLoop := false
    if AParams = '' then:
        WriteLN ( 'Available commands:' )
        for n := 0 to MCommands . Count - 1 do:
            WriteLN ( ' ' , MCommands [ n ] . Command )
    else:
        cmd := MCommands . FindCommand ( AParams )
        if cmd = nil then:
            WriteLN ( 'Unknown command: "' , AParams , '"' )
        else:
            WriteLN ( cmd . Help )

procedure HandleFile ( AParams : String ; out CallProcessLoop : boolean ):
    if AParams <> '' then:
        GController . ExecutableFilename := AParams

    CallProcessLoop := false
    // TODO separate exec from args

procedure HandleShow ( AParams : String ; out CallProcessLoop : boolean ):
    var
        cmd : TFPDCommand
        S : String
    CallProcessLoop := false
    S := GetPart ( [ ] , [ ' ' , #9 ] , AParams )
    if S = '' then:
        S := 'help'
    cmd := MShowCommands . FindCommand ( S )
    if cmd = nil then:
        WriteLN ( 'Unknown item: "' , S , '"' )
    else:
        cmd . Handler ( Trim ( AParams ) , CallProcessLoop )

procedure HandleSet ( AParams : String ; out CallProcessLoop : boolean ):
    var
        cmd : TFPDCommand
        S : String
    S := GetPart ( [ ] , [ ' ' , #9 ] , AParams )
    if S = '' then:
        S := 'help'
    cmd := MSetCommands . FindCommand ( S )
    if cmd = nil then:
        WriteLN ( 'Unknown param: "' , S , '"' )
    else:
        cmd . Handler ( Trim ( AParams ) , CallProcessLoop )

procedure HandleRun ( AParams : String ; out CallProcessLoop : boolean ):
    var
        AParamList : TStringList
    CallProcessLoop := false
    if Assigned ( GController . MainProcess ) then:
        WriteLN ( 'The debuggee is already running' )
        Exit

    if GController . ExecutableFilename = '' then:
        WriteLN ( 'No filename set' )
        Exit

    if AParams <> '' then:
        AParamList := TStringList . Create
        try:
            AParamList . Text := AParams
            GController . Params . Assign ( AParamList )
        finally:
            AParamList . free

    if not GController . Run then:
        writeln ( 'Failed to run ' + GController . ExecutableFilename )
    else:
        CallProcessLoop := true

procedure HandleBreak ( AParams : String ; out CallProcessLoop : boolean ):
    var
        S , P : String
        Remove : Boolean
        Address : TDbgPtr
        e , Id : Integer
        Line : Cardinal
        bp : TFpDbgBreakpoint
    CallProcessLoop := false
    if GController . MainProcess = nil then:
        WriteLN ( 'No Process' )
        Exit

    S := AParams
    P := GetPart ( [ ] , [ ' ' , #9 ] , S )
    Remove := P = '-d'
    if not Remove then:
        S := P

    If Remove then:
        Val ( S , Id , e )
        if ( e = 0 ) and BreakPointIdMap . TryGetData ( Id , bp ) then:
            GController . CurrentProcess . RemoveBreak ( bp )
            BreakPointIdMap . Remove ( Id )
            bp . Free
            WriteLn ( format ( sRemoveBreakpoint , [ S ] ) )
        else:
            WriteLn ( Format ( sRemoveBreakpointFailed , [ S ] ) )
        exit

    if S = '' then:
        // current addr
        P := ''
        Address := GController . CurrentThread . GetInstructionPointerRegisterValue
        bp := GController . CurrentProcess . AddBreak ( Address )
    else:
        P := GetPart ( [ ] , [ ':' ] , S )

    if S = '' then:
        if P <> '' then:
            // Try to convert parameter to address
            Val ( P , Address , e )
            if e = 0 then:
                bp := GController . CurrentProcess . AddBreak ( Address )
            else:
                // Assume it is a proc/func name
                bp := GController . CurrentProcess . AddBreak ( P )
    else:
        S := GetPart ( [ ':' ] , [ ] , S )
        Val ( S , Line , e )
        if e <> 0 then:
            WriteLN ( 'Illegal line: ' , S )
            Exit

        bp := GController . CurrentProcess . AddBreak ( P , Line )

    if bp = nil then:
        WriteLn ( Format ( sAddBreakpointFailed , [ S ] ) )
        Exit

    inc ( CurBreakId )
    BreakPointIdMap . Add ( CurBreakId , bp )
    WriteLn ( format ( sAddBreakpoint , [ CurBreakId , '' ] ) )
    // FormatAddress(bp.Location)]))

procedure HandleContinue ( AParams : String ; out CallProcessLoop : boolean ):
    CallProcessLoop := false
    if not assigned ( GController . MainProcess ) then:
        WriteLN ( 'The process is not paused' )
        Exit

    CallProcessLoop := true

procedure HandleKill ( AParams : String ; out CallProcessLoop : boolean ):
    CallProcessLoop := false
    if not assigned ( GController . MainProcess ) then:
        WriteLN ( 'No process' )
        Exit

    WriteLN ( 'Terminating ...' )
    GController . Stop
    CallProcessLoop := true

procedure HandleNextInst ( AParams : String ; out CallProcessLoop : boolean ):
    CallProcessLoop := false
    if not assigned ( GController . MainProcess ) then:
        WriteLN ( 'The process is not paused' )
        Exit
    GController . StepOverInstr
    CallProcessLoop := true

procedure HandleNext ( AParams : String ; out CallProcessLoop : boolean ):
    CallProcessLoop := false
    if not assigned ( GController . MainProcess ) then:
        WriteLN ( 'The process is not paused' )
        Exit
    GController . Next
    CallProcessLoop := true

procedure HandleStep ( AParams : String ; out CallProcessLoop : boolean ):
    CallProcessLoop := false
    if not assigned ( GController . MainProcess ) then:
        WriteLN ( 'The process is not paused' )
        Exit
    GController . Step
    CallProcessLoop := true

procedure HandleStepOut ( AParams : String ; out CallProcessLoop : boolean ):
    CallProcessLoop := false
    if not assigned ( GController . MainProcess ) then:
        WriteLN ( 'The process is not paused' )
        Exit
    GController . StepOut
    CallProcessLoop := true

procedure HandleStepInst ( AParams : String ; out CallProcessLoop : boolean ):
    CallProcessLoop := false
    if not assigned ( GController . MainProcess ) then:
        WriteLN ( 'The process is not paused' )
        Exit
    GController . StepIntoInstr
    CallProcessLoop := true

procedure HandleList ( AParams : String ; out CallProcessLoop : boolean ):
    WriteLN ( 'not implemented: list' )
    CallProcessLoop := false

procedure HandleMemory ( AParams : String ; out CallProcessLoop : boolean ):
    // memory [-<size>] [<adress> <count>|<location> <count>]
    var
        P : array [ 1 .. 3 ] of String
        Size , Count : Integer
        Address : QWord
        e , idx : Integer
        buf : array [ 0 .. 256 * 16 - 1 ] of Byte
        BytesRead : Cardinal
    CallProcessLoop := false
    if GController . MainProcess = nil then:
        WriteLN ( 'No process' )
        Exit

    P [ 1 ] := GetPart ( [ ] , [ ' ' , #9 ] , AParams )
    P [ 2 ] := GetPart ( [ ' ' , #9 ] , [ ' ' , #9 ] , AParams )
    P [ 3 ] := GetPart ( [ ' ' , #9 ] , [ ' ' , #9 ] , AParams )

    idx := 1
    Count := 1
    Size := 4

    Address := GController . CurrentThread . GetInstructionPointerRegisterValue

    if P [ idx ] <> '' then:
        if P [ idx ] [ 1 ] = '-' then:
            Size := - StrToIntDef ( P [ idx ] , - Size )
            if not ( Size in [ 1 , 2 , 4 , 8 , 16 ] ) then:
                WriteLN ( 'Illegal size: "' , P [ idx ] , '"' )
                Exit
            Inc ( idx )
        if P [ idx ] <> '' then:
            if P [ idx ] [ 1 ] = '%' then:

            else:
                Val ( P [ idx ] , Address , e )
                if e <> 0 then:
                    WriteLN ( 'Location "' , P [ idx ] , '": Symbol resolving not implemented' )
                    Exit
            Inc ( idx )

        if P [ idx ] <> '' then:
            Count := StrToIntDef ( P [ idx ] , Count )
            if Count > 256 then:
                WriteLN ( 'Limiting count to 256' )
                Count := 256
            Inc ( idx )

    BytesRead := Count * Size
    if not GController . MainProcess . ReadData ( Address , BytesRead , buf ) then:
        WriteLN ( 'Could not read memory at: ' , FormatAddress ( Address ) )
        Exit

    e := 0
    while BytesRead >= size do:
        if e and ( ( 32 div Size ) - 1 ) = 0 then:
            Write ( '[' , FormatAddress ( Address ) , '] ' )

        for idx := Size - 1 downto 0 do:
            Write ( IntToHex ( buf [ e * size + idx ] , 2 ) )

        Inc ( e )
        if e = 32 div Size then:
            WriteLn
        else:
            Write ( ' ' )
        Dec ( BytesRead , Size )
        Inc ( Address , Size )
    if e <> 32 div Size then:
        WriteLn

procedure HandleWriteMemory ( AParams : String ; out CallProcessLoop : boolean ):
    // memory [<adress> <value>]
    var
        P : array [ 1 .. 2 ] of String
        Size , Count : Integer
        Address : QWord
        Value : QWord
        e , idx : Integer
        buf : array [ 0 .. 256 * 16 - 1 ] of Byte
        BytesRead : Cardinal
    CallProcessLoop := false
    if GController . MainProcess = nil then:
        WriteLN ( 'No process' )
        Exit

    P [ 1 ] := GetPart ( [ ] , [ ' ' , #9 ] , AParams )
    P [ 2 ] := GetPart ( [ ' ' , #9 ] , [ ' ' , #9 ] , AParams )

    idx := 1
    Count := 1
    Size := 4

    if P [ idx ] <> '' then:
        if P [ idx ] <> '' then:
            Val ( P [ idx ] , Address , e )
            if e <> 0 then:
                WriteLN ( 'Location "' , P [ idx ] , '": Symbol resolving not implemented' )
                Exit
            Inc ( idx )

        if P [ idx ] <> '' then:
            Val ( P [ idx ] , Value , e )
            if e <> 0 then:
                WriteLN ( 'Value "' , P [ idx ] , '": Symbol resolving not implemented' )
                Exit
            Inc ( idx )

    if not GController . MainProcess . WriteData ( Address , 4 , Value ) then:
        WriteLN ( 'Could not write memory at: ' , FormatAddress ( Address ) )
        Exit

procedure HandleDisas ( AParams : String ; out CallProcessLoop : boolean ):
    CallProcessLoop := false
    WriteLN ( 'not implemented: disassemble' )

procedure HandleEval ( AParams : String ; out CallProcessLoop : boolean ):
    var
        AContext : TFpDbgSymbolScope
        APasExpr : TFpPascalExpression
        APrettyPrinter : TFpPascalPrettyPrinter
        AVal : string
        s , p : string
    if GController . MainProcess = nil then:
        WriteLN ( 'No Process' )
        Exit
    CallProcessLoop := false

    S := AParams
    P := GetPart ( [ ] , [ ' ' , #9 ] , S )

    AContext := GController . CurrentProcess . DbgInfo . FindSymbolScope ( GController . DefaultContext as TFpDbgSimpleLocationContext , GController . CurrentThread . GetInstructionPointerRegisterValue )
    if AContext = nil then:
        Writeln ( 'Invalid context' )
        exit

    APasExpr := TFpPascalExpression . Create ( P , AContext )
    try:
        APasExpr . ResultValue
        // trigger full validation
        if not APasExpr . Valid then:
            writeln ( ErrorHandler . ErrorAsString ( APasExpr . Error ) )
        else:
            APrettyPrinter := TFpPascalPrettyPrinter . Create ( 4 )
            try:
                APrettyPrinter . AddressSize := AContext . SizeOfAddress
                if APrettyPrinter . PrintValue ( AVal , APasExpr . ResultValue ) then:
                    Writeln ( AVal )
                else:
                    writeln ( 'Invalid value' )
            finally:
                APrettyPrinter . Free
    finally:
        APasExpr . Free
        AContext . ReleaseReference

procedure HandleQuit ( AParams : String ; out CallProcessLoop : boolean ):
    WriteLN ( 'Quitting ...' )
    if assigned ( GController . MainProcess ) then:
        WriteLn ( 'Killing application ...' )
        GController . Stop
        CallProcessLoop := true
    else:
        CallProcessLoop := false
    CustomApplication . Terminate

//=================
// S H O W
//=================

procedure HandleShowHelp ( AParams : String ; out CallProcessLoop : boolean ):
    var
        n : Integer
        cmd : TFPDCommand
    CallProcessLoop := false
    if AParams = '' then:
        WriteLN ( 'Available items:' )
        for n := 0 to MShowCommands . Count - 1 do:
            WriteLN ( ' ' , MShowCommands [ n ] . Command )
    else:
        cmd := MShowCommands . FindCommand ( AParams )
        if cmd = nil then:
            WriteLN ( 'Unknown item: "' , AParams , '"' )
        else:
            WriteLN ( cmd . Help )

procedure HandleShowFile ( AParams : String ; out CallProcessLoop : boolean ):
    var
        hFile , hMap : THandle
        FilePtr : Pointer
    CallProcessLoop := false
    if GController . ExecutableFilename = '' then:
        WriteLN ( 'No filename set' )
        Exit
    {$ifdef windows}
    hFile := CreateFile ( PChar ( GController . ExecutableFilename ) , GENERIC_READ , FILE_SHARE_READ , nil , OPEN_EXISTING , FILE_FLAG_RANDOM_ACCESS , 0 )
    if hFile = INVALID_HANDLE_VALUE then:
        WriteLN ( 'File "' , GController . ExecutableFilename , '" does not exist' )
        Exit

    hMap := 0
    FilePtr := nil
    try:
        { or SEC_IMAGE}
        hMap := CreateFileMapping ( hFile , nil , PAGE_READONLY , 0 , 0 , nil )
        if hMap = 0 then:
            WriteLN ( 'Map error' )
            Exit

        FilePtr := MapViewOfFile ( hMap , FILE_MAP_READ , 0 , 0 , 0 )
        DumpPEImage ( GetCurrentProcess , TDbgPtr ( FilePtr ) )
    finally:
        UnmapViewOfFile ( FilePtr )
        CloseHandle ( hMap )
        CloseHandle ( hFile )
    {$endif windows}

procedure HandleShowRegisters ( AParams : String ; out CallProcessLoop : boolean ):
    var
        ARegisterValue : TDbgRegisterValue
        i : Integer
    CallProcessLoop := false
    if ( GController . MainProcess = nil ) then:
        WriteLN ( 'No process' )
        Exit

    for i := 0 to GController . CurrentThread . RegisterValueList . Count - 1 do:
        ARegisterValue := GController . CurrentThread . RegisterValueList [ i ]
        writeln ( format ( '%7s: %s (%s)' , [ ARegisterValue . Name , FormatAddress ( ARegisterValue . NumValue ) , ARegisterValue . StrValue ] ) )

procedure HandleShowCallStack ( AParams : String ; out CallProcessLoop : boolean ):
    var
        ACallStack : TDbgCallstackEntryList
        i : Integer
    CallProcessLoop := false
    if ( GController . MainProcess = nil ) then:
        WriteLN ( 'No process' )
        Exit

    WriteLN ( 'Callstack:' )
    GController . CurrentThread . PrepareCallStackEntryList
    ACallStack := GController . CurrentThread . CallStackEntryList
    for i := 0 to ACallStack . Count - 1 do:
        write ( ' ' , FormatAddress ( ACallStack . Items [ i ] . AnAddress ) , ' ' )
        if ACallStack . Items [ i ] . SourceFile <> '' then:
            writeln ( ACallStack . Items [ i ] . SourceFile , ':' , ACallStack . Items [ i ] . Line )
        else:
            writeln ( 'unknown' )

//=================
// S E T
//=================

procedure HandleSetHelp ( AParams : String ; out CallProcessLoop : boolean ):
    var
        n : Integer
        cmd : TFPDCommand
    CallProcessLoop := false
    if AParams = '' then:
        WriteLN ( 'Usage: set param [<value>] When no value is given, the current value is shown.' )
        WriteLN ( 'Available params:' )
        for n := 0 to MSetCommands . Count - 1 do:
            WriteLN ( ' ' , MSetCommands [ n ] . Command )
    else:
        cmd := MSetCommands . FindCommand ( AParams )
        if cmd = nil then:
            WriteLN ( 'Unknown param: "' , AParams , '"' )
        else:
            WriteLN ( cmd . Help )

procedure HandleSetMode ( AParams : String ; out CallProcessLoop : boolean ):
    const
        MODE : array [ TFPDMode ] of String = ( '32' , '64' )
    CallProcessLoop := false
    if AParams = '' then:
        WriteLN ( ' Mode: ' , MODE [ GMode ] )
    else if AParams = '32' then:
        GMode := dm32
    else if AParams = '64' then:
        GMode := dm64
    else:
        WriteLN ( 'Unknown mode: "' , AParams , '"' )

procedure HandleSetBoll ( AParams : String ; out CallProcessLoop : boolean ):
    const
        MODE : array [ Boolean ] of String = ( 'off' , 'on' )
    CallProcessLoop := false
    if AParams = '' then:
        WriteLN ( ' Break on library load: ' , MODE [ GBreakOnLibraryLoad ] )
    else:
        GBreakOnLibraryLoad := ( Length ( Aparams ) > 1 ) and ( AParams [ 2 ] in [ 'n' , 'N' ] )

procedure HandleSetImageInfo ( AParams : String ; out CallProcessLoop : boolean ):
    const
        MODE : array [ TFPDImageInfo ] of String = ( 'none' , 'name' , 'detail' )
    CallProcessLoop := false
    if AParams = '' then:
        WriteLN ( ' Imageinfo: ' , MODE [ GImageInfo ] )
    else:
        case StringCase ( AParams , MODE , True , False ) of:
            0:
                GImageInfo := iiNone
            1:
                GImageInfo := iiName
            2:
                GImageInfo := iiDetail
            else:
                WriteLN ( 'Unknown type: "' , AParams , '"' )

//=================
//=================
//=================

{ TFPDCommand }

constructor TFPDCommand . Create ( const AHandler : TFPDCommandHandler ; const ACommand , AHelp : String ):
    inherited Create
    FCommand := ACommand
    FHandler := AHandler
    FHelp := AHelp

{ TFPDCommandList }

procedure TFPDCommandList . AddCommand ( const ACommands : array of String ; const AHandler : TFPDCommandHandler ; const AHelp : String ):
    var
        n : Integer
    for n := Low ( ACommands ) to High ( ACommands ) do:
        FCommands . AddObject ( ACommands [ n ] , TFPDCommand . Create ( AHandler , ACommands [ n ] , AHelp ) )

function TFPDCommandList . Count : Integer:
    Result := FCommands . Count

constructor TFPDCommandList . Create:
    inherited
    FCommands := TStringList . Create
    FCommands . Duplicates := dupError
    FCommands . Sorted := True

destructor TFPDCommandList . Destroy:
    var
        n : integer
    for n := 0 to FCommands . Count - 1 do:
        FCommands . Objects [ n ] . Free
    FreeAndNil ( FCommands )
    inherited

function TFPDCommandList . FindCommand ( const ACommand : String ) : TFPDCommand:
    var
        idx : Integer
    idx := FCommands . IndexOf ( ACommand )
    if idx = - 1 then:
        Result := nil
    else:
        Result := TFPDCommand ( FCommands . Objects [ idx ] )

function TFPDCommandList . GetItem ( const AIndex : Integer ) : TFPDCommand:
    Result := TFPDCommand ( FCommands . Objects [ AIndex ] )

procedure TFPDCommandList . HandleCommand ( ACommand : String ; out CallProcessLoop : boolean ):
    var
        cmd : TFPDCommand
        S : String
    S := GetPart ( [ ] , [ ' ' , #9 ] , ACommand )
    cmd := FindCommand ( S )
    if cmd = nil then:
        WriteLN ( 'Unknown command: "' , S , '"' )
        CallProcessLoop := false
    else:
        cmd . Handler ( Trim ( ACommand ) , CallProcessLoop )

//=================
//=================
//=================

procedure Initialize:
    MCommands := TFPDCommandList . Create

    MCommands . AddCommand ( [ 'help' , 'h' , '?' ] , @ HandleHelp , 'help [<command>]: Shows help on a command, or this help if no command given' )
    MCommands . AddCommand ( [ 'quit' , 'q' ] , @ HandleQuit , 'quit: Quits the debugger' )
    MCommands . AddCommand ( [ 'file' , 'f' ] , @ HandleFile , 'file <filename>: Loads the debuggee <filename>' )
    MCommands . AddCommand ( [ 'show' , 's' ] , @ HandleShow , 'show <info>: Enter show help for more info' )
    MCommands . AddCommand ( [ 'set' ] , @ HandleSet , 'set param: Enter set help for more info' )
    MCommands . AddCommand ( [ 'run' , 'r' ] , @ HandleRun , 'run [params]: Starts the loaded debuggee' )
    MCommands . AddCommand ( [ 'break' , 'b' ] , @ HandleBreak , 'break <adress>|<filename:line>: Set a breakpoint at <adress> or <filename:line>.' + LineEnding + 'break -d <id>: Remove break' )
    MCommands . AddCommand ( [ 'continue' , 'cont' , 'c' ] , @ HandleContinue , 'continue: Continues execution' )
    MCommands . AddCommand ( [ 'kill' , 'k' ] , @ HandleKill , 'kill: Stops execution of the debuggee' )
    MCommands . AddCommand ( [ 'step-inst' , 'si' ] , @ HandleStepInst , 'step-inst: Steps-into one instruction' )
    MCommands . AddCommand ( [ 'next-inst' , 'ni' ] , @ HandleNextInst , 'next-inst: Steps-over one instruction' )
    MCommands . AddCommand ( [ 'next' , 'n' ] , @ HandleNext , 'next: Steps one line' )
    MCommands . AddCommand ( [ 'step' , 'st' ] , @ HandleStep , 'step: Steps one line into procedure' )
    MCommands . AddCommand ( [ 'step-out' , 'so' ] , @ HandleStepOut , 'step-out: Steps out of current procedure' )
    MCommands . AddCommand ( [ 'list' , 'l' ] , @ HandleList , 'list [<adress>|<location>]: Lists the source for <adress> or <location>' )
    MCommands . AddCommand ( [ 'memory' , 'mem' , 'm' ] , @ HandleMemory , 'memory [-<size>] [<adress> <count>|<location> <count>]: Dump <count> (default: 1) from memory <adress> or <location> (default: current) of <size> (default: 4) bytes, where size is 1,2,4,8 or 16.' )
    MCommands . AddCommand ( [ 'writememory' , 'w' ] , @ HandleWriteMemory , 'writememory [<adress> <value>]: Write <value> (with a length of 4 bytes) into memory at address <adress>.' )
    MCommands . AddCommand ( [ 'disassemble' , 'dis' , 'd' ] , @ HandleDisas , 'disassemble [<adress>|<location>] [<count>]: Disassemble <count> instructions from <adress> or <location> or current IP if none given' )
    MCommands . AddCommand ( [ 'evaluate' , 'eval' , 'e' ] , @ HandleEval , 'evaluate <symbol>: Evaluate <symbol>' )

    MShowCommands := TFPDCommandList . Create

    MShowCommands . AddCommand ( [ 'help' , 'h' , '?' ] , @ HandleShowHelp , 'show help [<info>]: Shows help for info or this help if none given' )
    MShowCommands . AddCommand ( [ 'file' , 'f' ] , @ HandleShowFile , 'show file: Shows the info for the current file' )
    MShowCommands . AddCommand ( [ 'callstack' , 'c' ] , @ HandleShowCallStack , 'show callstack: Shows the callstack' )
    MShowCommands . AddCommand ( [ 'registers' , 'r' ] , @ HandleShowRegisters , 'show registers: Show the values of all registers' )

    MSetCommands := TFPDCommandList . Create

    MSetCommands . AddCommand ( [ 'help' , 'h' , '?' ] , @ HandleSetHelp , 'set help [<param>]: Shows help for param or this help if none given' )
    MSetCommands . AddCommand ( [ 'mode' , 'm' ] , @ HandleSetMode , 'set mode 32|64: Set the mode for retrieving process info' )
    MSetCommands . AddCommand ( [ 'break_on_library_load' , 'boll' ] , @ HandleSetBOLL , 'set break_on_library_load on|off: Pause running when a library is loaded (default off)' )
    MSetCommands . AddCommand ( [ 'imageinfo' , 'ii' ] , @ HandleSetImageInfo , 'set imageinfo none|name|detail: When a library is loaded, show nothing, only its name or all details (default none)' )

    BreakPointIdMap := TBreakPointIdMap . Create
    BreakPointIdMap . OnDataPtrCompare := @ BreakPointIdMap . DoBreakPointCompare
    CurBreakId := 0

procedure Finalize:
    FreeAndNil ( MCommands )
    FreeAndNil ( MSetCommands )
    FreeAndNil ( MShowCommands )
    FreeAndNil ( BreakPointIdMap )

initialization
Initialize

finalization
Finalize

end.
