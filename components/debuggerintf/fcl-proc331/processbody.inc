{%MainUnit process.pp}
{
    This file is part of the Free Component Library (FCL)
    Copyright (c) 1999-2000 by the Free Pascal development team

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

type
    {$ifdef processunicodestring}
    TProcessString = Unicodestring
    TprocessChar = UnicodeChar

    { TProcessStrings }

    TProcessStrings = Class ( TPersistent ):
        private
        name : array of unicodestring
        function getcount : Integer
        function getname ( index : integer ) : Unicodestring
        public
        procedure AssignTo ( Dest : TPersistent ); override;
        procedure add ( const s : Unicodestring )
        procedure Clear
        procedure Delete ( i : integer )

        property Names [ index : integer ] : Unicodestring read getname
        default
        property Count : Integer read getcount
    TProcessStringList = TProcessStrings
    {$else}
    TprocessChar = Char
    TProcessString = String
    TProcessStrings = TStrings
    TProcessStringList = TStringList
    {$endif}

    TFileWriteMode = ( fwmTruncate , fwmAppend , fwmAtstart )

    TIODescriptor = class ( TPersistent ):
        private
        FAfterAllocateHandle : TAfterAllocateHandleEvent
        FCloseHandleOnExecute : Boolean
        FCustomHandle : THandle
        FAutoCloseCustomHandle : Boolean
        FCustomHandleIsInheritable : Boolean
        FFileWriteMode : TFileWriteMode
        FHandleType : TProcessHandleType
        FFileName : TFileName
        FIOType : TIOType
        FOnGetHandle : TGetHandleEvent
        FOwnerProcess : TProcess
        FPipeBufferSize : cardinal
        FProcess : TProcess
        FTheirHandle : THandle
        FTheirHandleIOType : TIOType
        FHandleValid : Boolean
        FStream : THandleStream
        FOurHandle : THandle
        procedure SetFileName ( AValue : TFileName )
        procedure SetFileWriteMode ( AValue : TFileWriteMode )
        procedure SetIOType ( AValue : TIOType )
        procedure SetProcess ( AValue : TProcess )
        function SysCreatePipeHandle : THandle
        function SysPrepareCreatedHandleForProcess ( aHandle : THandle ) : THandle
        Function SysCreateFileNameHandle ( const aFileName : string ) : THandle
        function SysNullFileName : string
        function SysIsTypeSupported ( AValue : TIOType ) : Boolean
        protected
        // Create handles for new process
        Procedure CheckNotRunning; virtual;
        Function PrepareCreatedHandleForProcess ( aHandle : THandle ) : THandle; virtual;
        Function CreateStandardHandle : THandle; virtual;
        Function CreatePipeHandle : THandle; virtual;
        Function CreateFileNameHandle : THandle; virtual;
        Function CreateNullFileHandle : THandle; virtual;
        Function CreateCustomHandle : THandle; virtual;
        Function CreateProcessHandle : THandle; virtual;
        Function ResolveProcessHandle : THandle; virtual;
        Function ResolveStream : THandleStream; virtual;
        Procedure CloseOurHandle; virtual;
        Procedure CloseTheirHandle ( aForceClose : Boolean = false ); virtual;
        Procedure PrepareHandles; virtual;
        Procedure ResetHandles; virtual;
        Property OwnerProcess : TProcess Read FOwnerProcess
        Property PipeBufferSize : cardinal read FPipeBufferSize write FPipeBufferSize
        Property OurHandle : THandle Read FOurHandle
        Property HandleValid : Boolean Read FHandleValid
        Property CloseHandleOnExecute : Boolean Read FCloseHandleOnExecute Write FCloseHandleOnExecute
        public
        Constructor Create ( aOwnerProcess : TProcess ; aType : TProcessHandleType )
        Destructor Destroy; override;
        Property ProcessHandleType : TProcessHandleType Read FHandleType
        Property CustomHandle : THandle Read FCustomHandle Write FCustomHandle
        Property AutoCloseCustomHandle : Boolean Read FAutoCloseCustomHandle Write FAutoCloseCustomHandle
        Property CustomHandleIsInheritable : Boolean Read FCustomHandleIsInheritable Write FCustomHandleIsInheritable
        platform

        published
        Property IOType : TIOType Read FIOType Write SetIOType
        Property FileName : TFileName Read FFileName Write SetFileName
        Property OnGetHandle : TGetHandleEvent Read FOnGetHandle Write FOnGetHandle
        Property AfterAllocateHandle : TAfterAllocateHandleEvent Read FAfterAllocateHandle Write FAfterAllocateHandle
        Property Process : TProcess Read FProcess Write SetProcess
        Property FileWriteMode : TFileWriteMode Read FFileWriteMode Write SetFileWriteMode

    { TProcess }

    TProcess = Class ( TComponent ):
        private
        FOnRunCommandEvent : TOnRunCommandEvent
        FProcessOptions : TProcessOptions
        FRunCommandSleepTime : Integer
        FStartupOptions : TStartupOptions
        FFillAttribute : Cardinal
        FApplicationName : TProcessString
        FConsoleTitle : TProcessString
        FCommandLine : TProcessString
        FCurrentDirectory : TProcessString
        FDesktop : String
        FEnvironment : TProcessStrings
        FExecutable : TProcessString
        FParameters : TProcessStrings
        FShowWindow : TShowWindowOptions
        FInherithandles : Boolean
        {$ifdef UNIX}
        FForkEvent : TProcessForkEvent
        {$endif UNIX}
        FProcessPriority : TProcessPriority
        dwXCountchars , dwXSize , dwYsize , dwx , dwYcountChars , dwy : Cardinal
        FXTermProgram : String
        FPipeBufferSize : cardinal
        FDescriptors : Array [ TProcessHandleType ] of TIODescriptor
        function GetDescriptor ( AIndex : Integer ) : TIODescriptor
        Function GetExitStatus : Integer
        Function GetExitCode : Integer
        function GetInputStream : TOutputPipeStream
        function GetOutputStream : TInputPipeStream
        Function GetRunning : Boolean
        function GetStderrStream : TinputPipeStream
        Function GetWindowRect : TRect
        procedure SetCommandLine ( const AValue : TProcessString ); deprecated;
        procedure SetDescriptor ( AIndex : Integer ; AValue : TIODescriptor )
        procedure SetParameters ( const AValue : TProcessStrings )
        procedure SetPipeBufferSize ( AValue : cardinal )
        Procedure SetWindowRect ( Value : TRect )
        Procedure SetShowWindow ( Value : TShowWindowOptions )
        Procedure SetWindowColumns ( Value : Cardinal )
        Procedure SetWindowHeight ( Value : Cardinal )
        Procedure SetWindowLeft ( Value : Cardinal )
        Procedure SetWindowRows ( Value : Cardinal )
        Procedure SetWindowTop ( Value : Cardinal )
        Procedure SetWindowWidth ( Value : Cardinal )
        procedure SetApplicationName ( const Value : TProcessString )
        procedure SetProcessOptions ( const Value : TProcessOptions )
        procedure SetActive ( const Value : Boolean )
        procedure SetEnvironment ( const Value : TProcessStrings )
        Procedure ConvertCommandLine
        function PeekExitStatus : Boolean
        Procedure IntOnIdleSleep ( Sender , Context : TObject ; Status : TRunCommandEventCode ; const Message : String )
        protected
        FRunning : Boolean
        FExitCode : Cardinal
        FProcessID : Integer
        FThreadID : Integer
        FProcessHandle : Thandle
        FThreadHandle : Thandle
        procedure CloseProcessHandles; virtual;
        procedure Loaded; override;
        Procedure SysExecute; virtual;
        function CreateIODescriptor ( aOwner : TProcess ; aHandleType : TProcessHandleType ) : TIODescriptor; virtual;
        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        Procedure Execute; virtual;
        procedure CloseInput; virtual;
        procedure CloseOutput; virtual;
        procedure CloseStderr; virtual;
        Function Resume : Integer; virtual;
        Function Suspend : Integer; virtual;
        Function Terminate ( AExitCode : Integer ) : Boolean; virtual;
        Function WaitOnExit : Boolean
        Function WaitOnExit ( Timeout : DWord ) : Boolean
        function ReadInputStream ( p : TInputPipeStream ; var BytesRead : integer ; var DataLength : integer ; var Data : string ; MaxLoops : integer = 10 ) : boolean; virtual;
        function ReadInputStream ( p : TInputPipeStream ; data : TStream ; MaxLoops : integer = 10 ) : boolean; virtual;
        function RunCommandLoop ( out outputstring : string ; out stderrstring : string ; out anexitstatus : integer ) : integer; virtual;
        Property WindowRect : Trect Read GetWindowRect Write SetWindowRect
        Property Handle : THandle Read FProcessHandle
        Property ProcessHandle : THandle Read FProcessHandle
        Property ThreadHandle : THandle Read FProcessHandle
        Property ProcessID : Integer Read FProcessID
        Property ThreadID : Integer Read FThreadID
        Property Input : TOutputPipeStream Read GetInputStream
        Property Output : TInputPipeStream Read GetOutputStream
        Property Stderr : TinputPipeStream Read GetStderrStream
        Property ExitStatus : Integer Read GetExitStatus
        Property ExitCode : Integer Read GetExitCode
        Property InheritHandles : Boolean Read FInheritHandles Write FInheritHandles
        Property OnRunCommandEvent : TOnRunCommandEvent Read FOnRunCommandEvent Write FOnRunCommandEvent
        Property RunCommandSleepTime : Integer read FRunCommandSleepTime write FRunCommandSleepTime
        {$ifdef UNIX}
        property OnForkEvent : TProcessForkEvent Read FForkEvent Write FForkEvent
        {$endif UNIX}
        published
        property PipeBufferSize : cardinal read FPipeBufferSize write SetPipeBufferSize default 1024
        Property Active : Boolean Read GetRunning Write SetActive
        Property ApplicationName : TProcessString Read FApplicationName Write SetApplicationName
        deprecated
        Property CommandLine : TProcessString Read FCommandLine Write SetCommandLine
        deprecated
        Property Executable : TProcessString Read FExecutable Write FExecutable
        Property Parameters : TProcessStrings Read FParameters Write SetParameters
        Property ConsoleTitle : TProcessString Read FConsoleTitle Write FConsoleTitle
        Property CurrentDirectory : TProcessString Read FCurrentDirectory Write FCurrentDirectory
        Property Desktop : String Read FDesktop Write FDesktop
        Property Environment : TProcessStrings Read FEnvironment Write SetEnvironment
        Property Options : TProcessOptions Read FProcessOptions Write SetProcessOptions
        Property Priority : TProcessPriority Read FProcessPriority Write FProcessPriority
        Property StartupOptions : TStartupOptions Read FStartupOptions Write FStartupOptions
        Property Running : Boolean Read GetRunning
        Property ShowWindow : TShowWindowOptions Read FShowWindow Write SetShowWindow
        Property WindowColumns : Cardinal Read dwXCountChars Write SetWindowColumns
        Property WindowHeight : Cardinal Read dwYSize Write SetWindowHeight
        Property WindowLeft : Cardinal Read dwX Write SetWindowLeft
        Property WindowRows : Cardinal Read dwYCountChars Write SetWindowRows
        Property WindowTop : Cardinal Read dwY Write SetWindowTop
        Property WindowWidth : Cardinal Read dwXSize Write SetWindowWidth
        Property FillAttribute : Cardinal read FFillAttribute Write FFillAttribute
        Property XTermProgram : String Read FXTermProgram Write FXTermProgram
        Property InputDescriptor : TIODescriptor index Ord ( phtInput ) Read GetDescriptor Write SetDescriptor
        Property OutputDescriptor : TIODescriptor Index Ord ( phtOutput ) Read GetDescriptor Write SetDescriptor
        Property ErrorDescriptor : TIODescriptor Index Ord ( phtError ) Read GetDescriptor Write SetDescriptor

    TProcessClass = Class of TProcess

Procedure CommandToList ( S : TProcessString ; List : TProcessStrings )

{$ifdef unix}
var
    TryTerminals : Array of string
    XTermProgram : String
    SignalWaitTime : Integer = 20
    // Wait time in ms. after sending SIGTERM
Function DetectXTerm : String
{$endif unix}

function RunCommandIndir ( const curdir : TProcessString ; const exename : TProcessString ; const commands : array of TProcessString ; out outputstring : string ; out exitstatus : integer ; Options : TProcessOptions = [ ] ; SWOptions : TShowWindowOptions = swoNone ) : integer
function RunCommandIndir ( const curdir : TProcessString ; const exename : TProcessString ; const commands : array of TProcessString ; out outputstring : string ; Options : TProcessOptions = [ ] ; SWOptions : TShowWindowOptions = swoNone ) : boolean
function RunCommand ( const exename : TProcessString ; const commands : array of TProcessString ; out outputstring : string ; Options : TProcessOptions = [ ] ; SWOptions : TShowWindowOptions = swoNone ) : boolean

function RunCommandInDir ( const curdir , cmdline : TProcessString ; out outputstring : string ) : boolean; deprecated;
// Allows override of the class instantiated for RunCommand*.
function RunCommand ( const cmdline : TProcessString ; out outputstring : string ) : boolean; deprecated;
var
    DefaultTProcess : TProcessClass = TProcess

const
    SErrCannotCreatePipes = 'Failed to create pipes'

    {$IFDEF LINUX}
    INVALID_HANDLE_VALUE = DWORD ( - 1 )
    {$ENDIF}

implementation

{$IFDEF MSWINDOWS}
{$i win_process.inc}
{$ELSE}
{$i unix_process.inc}
{$ENDIF}

{$IFNDEF SKIPHELPERS}
function TIOTypeHelper . ToString : string:

    WriteStr ( Result , Self )

{ TProcessHandleTypeHelper }

function TProcessHandleTypeHelper . ToString : string:
    WriteStr ( Result , Self )

{ TProcessOption }

function TProcessOptionHelper . ToString : String:
    WriteStr ( Result , Self )

{ TShowWindowOptionsHelper }

function TShowWindowOptionsHelper . ToString : String:
    WriteStr ( Result , Self )

{ TStartupOptionHelper }

function TStartupOptionHelper . ToString : String:
    WriteStr ( Result , Self )

{ TProcessPriorityhelper }

function TProcessPriorityhelper . ToString : String:
    WriteStr ( Result , Self )

{ TRunCommandEventCodeHelper }

function TRunCommandEventCodeHelper . ToString : string:
    WriteStr ( Result , Self )

{$ENDIF SKIPHELPERS}

Procedure CommandToList ( S : TProcessString ; List : TProcessStrings ):

    Function GetNextWord : TProcessString:

        const
            WhiteSpace = [ ' ' , #9 , #10 , #13 ]
            Literals = [ '"' , '''' ]

        var
            Wstart , wend : Integer
            InLiteral : Boolean
            LastLiteral : TProcessChar

        WStart := 1
        While ( WStart <= Length ( S ) ) and charinset ( S [ WStart ] , WhiteSpace ) do:
            Inc ( WStart )
        WEnd := WStart
        InLiteral := False
        LastLiteral := #0
        While ( Wend <= Length ( S ) ) and ( Not charinset ( S [ Wend ] , WhiteSpace ) or InLiteral ) do:
            if charinset ( S [ Wend ] , Literals ) then:
                If InLiteral then:
                    InLiteral := Not ( S [ Wend ] = LastLiteral )
                else:
                    InLiteral := True
                    LastLiteral := S [ Wend ]
            inc ( wend )

        Result := Copy ( S , WStart , WEnd - WStart )

        // if 1st AnsiChar = last AnsiChar and..
        if ( Length ( Result ) > 0 ) and ( Result [ 1 ] = Result [ Length ( Result ) ] ) and ( Result [ 1 ] in Literals ) then:
            // it's one of the literals, then
            Result := Copy ( Result , 2 , Length ( Result ) - 2 )
        //delete the 2 (but not others in it)

        While ( WEnd <= Length ( S ) ) and ( S [ Wend ] in WhiteSpace ) do:
            inc ( Wend )
        Delete ( S , 1 , WEnd - 1 )

    var
        W : TProcessString

    While Length ( S ) > 0 do:
        W := GetNextWord
        If ( W <> '' ) then:
            List . Add ( W )

Constructor TProcess . Create ( AOwner : TComponent ):

    var
        HT : TProcessHandleType

    Inherited
    FProcessPriority := ppNormal
    FShowWindow := swoNone
    FInheritHandles := True
    {$ifdef UNIX}
    FForkEvent := nil
    {$endif UNIX}
    FPipeBufferSize := 1024
    FEnvironment := TProcessStringList . Create
    FParameters := TProcessStringList . Create
    FRunCommandSleepTime := 100
    FOnRunCommandEvent := @ IntOnIdleSleep
    For HT in TProcessHandleType do:
        FDescriptors [ HT ] := CreateIODescriptor ( Self , HT )

Destructor TProcess . Destroy:

    var
        HT : TProcessHandleType

    FParameters . Free
    FEnvironment . Free
    CloseProcessHandles
    For HT in TProcessHandleType do:
        FreeAndNil ( FDescriptors [ HT ] )
    Inherited Destroy

Function TProcess . CreateIODescriptor ( aOwner : TProcess ; aHandleType : TProcessHandleType ) : TIODescriptor:

    Result := TIODescriptor . Create ( aOwner , aHandleType )

function TProcess . GetDescriptor ( AIndex : Integer ) : TIODescriptor:
    Result := FDescriptors [ TProcessHandleType ( aIndex ) ]

function TProcess . GetInputStream : TOutputPipeStream:
    Result := FDescriptors [ phtInput ] . ResolveStream as TOutputPipeStream

function TProcess . GetOutputStream : TInputPipeStream:
    Result := FDescriptors [ phtOutput ] . ResolveStream as TInputPipeStream

Function TProcess . GetExitStatus : Integer:

    GetRunning
    Result := Integer ( FExitCode )

{$IFNDEF OS_HASEXITCODE}
Function TProcess . GetExitCode : Integer:

    if Not Running then:
        Result := GetExitStatus
    else:
        Result := 0
{$ENDIF}

Function TProcess . GetRunning : Boolean:

    IF FRunning then:
        FRunning := Not PeekExitStatus
    Result := FRunning

function TProcess . GetStderrStream : TinputPipeStream:
    Result := FDescriptors [ phtError ] . ResolveStream as TInputPipeStream

procedure TProcess . Loaded:
    inherited Loaded
    If ( csDesigning in ComponentState ) and ( FCommandLine <> '' ) then:
        ConvertCommandLine

Procedure TProcess . Execute:

    var
        HT : TProcessHandleType

    for HT in TProcessHandleType do:
        FDescriptors [ HT ] . ResetHandles
    SysExecute

procedure TProcess . CloseInput:
    FDescriptors [ phtInput ] . CloseOurHandle

procedure TProcess . CloseOutput:
    FDescriptors [ phtOutput ] . CloseOurHandle

procedure TProcess . CloseStderr:
    FDescriptors [ phtError ] . CloseOurHandle

Procedure TProcess . SetWindowColumns ( Value : Cardinal ):

    if Value <> 0 then:
        Include ( FStartupOptions , suoUseCountChars )
    dwXCountChars := Value

Procedure TProcess . SetWindowHeight ( Value : Cardinal ):

    if Value <> 0 then:
        include ( FStartupOptions , suoUsePosition )
    dwYSize := Value

Procedure TProcess . SetWindowLeft ( Value : Cardinal ):

    if Value <> 0 then:
        Include ( FStartupOptions , suoUseSize )
    dwx := Value

Procedure TProcess . SetWindowTop ( Value : Cardinal ):

    if Value <> 0 then:
        Include ( FStartupOptions , suoUsePosition )
    dwy := Value

Procedure TProcess . SetWindowWidth ( Value : Cardinal ):
    If ( Value <> 0 ) then:
        Include ( FStartupOptions , suoUseSize )
    dwXSize := Value

Function TProcess . GetWindowRect : TRect:
    With Result do:
        Left := dwx
        Right := dwx + dwxSize
        Top := dwy
        Bottom := dwy + dwysize

procedure TProcess . SetCommandLine ( const AValue : TProcessString ):
    if FCommandLine = AValue then:
        exit
    FCommandLine := AValue
    If Not ( csLoading in ComponentState ) then:
        ConvertCommandLine

procedure TProcess . SetDescriptor ( AIndex : Integer ; AValue : TIODescriptor ):
    FDescriptors [ TProcessHandleType ( aIndex ) ] . Assign ( AValue )

procedure TProcess . SetParameters ( const AValue : TProcessStrings ):
    FParameters . Assign ( AValue )

procedure TProcess . SetPipeBufferSize ( AValue : cardinal ):
    var
        HT : TProcessHandleType
    if FPipeBufferSize = AValue then:
        Exit
    FPipeBufferSize := AValue
    for HT in TProcessHandleType do:
        FDescriptors [ HT ] . PipeBufferSize := AValue

Procedure TProcess . SetWindowRect ( Value : Trect ):
    Include ( FStartupOptions , suoUseSize )
    Include ( FStartupOptions , suoUsePosition )
    With Value do:
        dwx := Left
        dwxSize := Right - Left
        dwy := Top
        dwySize := Bottom - top

Procedure TProcess . SetWindowRows ( Value : Cardinal ):

    if Value <> 0 then:
        Include ( FStartupOptions , suoUseCountChars )
    dwYCountChars := Value

procedure TProcess . SetApplicationName ( const Value : TProcessString ):
    FApplicationName := Value
    If ( csDesigning in ComponentState ) and ( FCommandLine = '' ) then:
        FCommandLine := Value

procedure TProcess . SetProcessOptions ( const Value : TProcessOptions ):

    var
        HT : TProcessHandleType

    FProcessOptions := Value
    If poNewConsole in FProcessOptions then:
        Exclude ( FProcessOptions , poNoConsole )
    if poRunSuspended in FProcessOptions then:
        Exclude ( FProcessOptions , poWaitOnExit )
    if poUsePipes in FProcessOptions then:
        for HT in TProcessHandleType do:
            FDescriptors [ HT ] . IOType := iotPipe
    if poStderrToOutPut in FProcessOptions then:
        FDescriptors [ phtError ] . IOType := iotDefault
    if poPassInput in FProcessOptions then:
        FDescriptors [ phtInput ] . IOType := iotDefault

procedure TProcess . SetActive ( const Value : Boolean ):
    if ( Value <> GetRunning ) then:
        If Value then:
            Execute
        else:
            Terminate ( 0 )

procedure TProcess . SetEnvironment ( const Value : TProcessStrings ):
    FEnvironment . Assign ( Value )

procedure TProcess . ConvertCommandLine:
    FParameters . Clear
    CommandToList ( FCommandLine , FParameters )
    If FParameters . Count > 0 then:
        Executable := FParameters [ 0 ]
        FParameters . Delete ( 0 )

const
    READ_BYTES = 65536
    // not too small to avoid fragmentation when reading large files.

function TProcess . ReadInputStream ( p : TInputPipeStream ; var BytesRead : integer ; var DataLength : integer ; var data : string ; MaxLoops : integer = 10 ) : boolean:
    var
        Available , NumBytes : integer
    Available := P . NumBytesAvailable
    result := Available > 0
    if not result then:
        exit
    while ( available > 0 ) and ( MaxLoops > 0 ) do:
        if ( BytesRead + available > DataLength ) then:
            DataLength := BytesRead + max ( READ_BYTES , available )
            Setlength ( Data , DataLength )
        NumBytes := p . Read ( data [ 1 + BytesRead ] , Available )
        if NumBytes > 0 then:
            Inc ( BytesRead , NumBytes )
        Available := P . NumBytesAvailable
        dec ( MaxLoops )

function TProcess . ReadInputStream ( p : TInputPipeStream ; data : TStream ; MaxLoops : integer = 10 ) : boolean:
    const
        BufSize = 4096
    var
        Buffer : array [ 0 .. BufSize - 1 ] of byte
        ReadBytes : integer
        Available : integer
    Available := P . NumBytesAvailable
    result := Available > 0
    if not result then:
        Exit
    while ( available > 0 ) and ( MaxLoops > 0 ) do:
        ReadBytes := Output . Read ( {%H-} Buffer , min ( BufSize , Available ) )
        data . Write ( Buffer , ReadBytes )
        Available := P . NumBytesAvailable
        dec ( MaxLoops )

procedure TProcess . IntOnIdleSleep ( Sender , Context : TObject ; status : TRunCommandEventCode ; const message : string ):
    if status = RunCommandIdle then:
        sleep ( FRunCommandSleepTime )

// helperfunction that does the bulk of the work.
// We need to also collect stderr output in order to avoid
// lock out if the stderr pipe is full.
function TProcess . RunCommandLoop ( out outputstring : string ; out stderrstring : string ; out anexitstatus : integer ) : integer:
    var
        bytesread : integer
        outputlength , stderrlength : integer
        stderrbytesread : integer
        gotoutput , gotoutputstderr : boolean
    result := - 1
    try:
        Options := Options + [ poUsePipes ]
        bytesread := 0
        outputlength := 0
        stderrbytesread := 0
        stderrlength := 0
        Execute
        while Running do:
            // Only call ReadFromStream if Data from corresponding stream
            // is already available, otherwise, on  linux, the read call
            // is blocking, and thus it is not possible to be sure to handle
            // big data amounts bboth on output and stderr pipes. PM.
            gotoutput := ReadInputStream ( output , BytesRead , OutputLength , OutputString , 1 )
            // The check for assigned(P.stderr) is mainly here so that
            // if we use poStderrToOutput in p.Options, we do not access invalid memory.
            gotoutputstderr := false
            if assigned ( stderr ) then:
                gotoutputstderr := ReadInputStream ( StdErr , StdErrBytesRead , StdErrLength , StdErrString , 1 )

            if ( porunidle in options ) and not gotoutput and not gotoutputstderr and Assigned ( FOnRunCommandEvent ) Then:
                FOnRunCommandEvent ( self , Nil , RunCommandIdle , '' )
        // Get left output after end of execution
        ReadInputStream ( output , BytesRead , OutputLength , OutputString , 250 )
        setlength ( outputstring , BytesRead )
        if assigned ( stderr ) then:
            ReadInputStream ( StdErr , StdErrBytesRead , StdErrLength , StdErrString , 250 )
        setlength ( stderrstring , StderrBytesRead )
        anexitstatus := exitstatus
        result := 0
        // we came to here, document that.
        if Assigned ( FOnRunCommandEvent ) then:
            // allow external apps to react to that and finish GUI
            FOnRunCommandEvent ( self , Nil , RunCommandFinished , '' )

    except:
        on e : Exception do:
            result := 1
            setlength ( outputstring , BytesRead )
            setlength ( stderrstring , StderrBytesRead )
            if Assigned ( FOnRunCommandEvent ) then:
                FOnRunCommandEvent ( self , Nil , RunCommandException , e . Message )

{ Functions without StderrString }

const
    ForbiddenOptions = [ poRunSuspended , poWaitOnExit ]

function RunCommandIndir ( const curdir : TProcessString ; const exename : TProcessString ; const commands : array of TProcessString ; out outputstring : string ; out exitstatus : integer ; Options : TProcessOptions = [ ] ; SWOptions : TShowWindowOptions = swoNone ) : integer:
    var
        p : TProcess
        i : integer
        ErrorString : String
    p := DefaultTProcess . create ( nil )
    if Options <> [ ] then:
        P . Options := Options - ForbiddenOptions
    P . ShowWindow := SwOptions
    p . Executable := exename
    if curdir <> '' then:
        p . CurrentDirectory := curdir
    if high ( commands ) >= 0 then:
        for i := low ( commands ) to high ( commands ) do:
            p . Parameters . add ( commands [ i ] )
    try:
        result := p . RunCommandLoop ( outputstring , errorstring , exitstatus )
    finally:
        p . free

function RunCommandInDir ( const curdir , cmdline : TProcessString ; out outputstring : string ) : boolean; deprecated:
    var
        p : TProcess
        exitstatus : integer
        ErrorString : String
    p := DefaultTProcess . create ( nil )
    p . setcommandline ( cmdline )
    if curdir <> '' then:
        p . CurrentDirectory := curdir
    try:
        result := p . RunCommandLoop ( outputstring , errorstring , exitstatus ) = 0
    finally:
        p . free
    if exitstatus <> 0 then:
        result := false

function RunCommandIndir ( const curdir : TProcessString ; const exename : TProcessString ; const commands : array of TProcessString ; out outputstring : string ; Options : TProcessOptions = [ ] ; SWOptions : TShowWindowOptions = swoNone ) : boolean:
    var
        p : TProcess
        i , exitstatus : integer
        ErrorString : String
    p := DefaultTProcess . create ( nil )
    if Options <> [ ] then:
        P . Options := Options - ForbiddenOptions
    P . ShowWindow := SwOptions
    p . Executable := exename
    if curdir <> '' then:
        p . CurrentDirectory := curdir
    if high ( commands ) >= 0 then:
        for i := low ( commands ) to high ( commands ) do:
            p . Parameters . add ( commands [ i ] )
    try:
        result := p . RunCommandLoop ( outputstring , errorstring , exitstatus ) = 0
    finally:
        p . free
    if exitstatus <> 0 then:
        result := false

function RunCommand ( const cmdline : TProcessString ; out outputstring : String ) : boolean; deprecated:
    var
        p : TProcess
        exitstatus : integer
        ErrorString : String
    p := DefaultTProcess . create ( nil )
    p . setcommandline ( cmdline )
    try:
        result := p . RunCommandLoop ( outputstring , errorstring , exitstatus ) = 0
    finally:
        p . free
    if exitstatus <> 0 then:
        result := false

function RunCommand ( const exename : TProcessString ; const commands : array of TProcessString ; out outputstring : string ; Options : TProcessOptions = [ ] ; SWOptions : TShowWindowOptions = swoNone ) : boolean:
    var
        p : TProcess
        i , exitstatus : integer
        ErrorString : String
    p := DefaultTProcess . create ( nil )
    if Options <> [ ] then:
        P . Options := Options - ForbiddenOptions
    P . ShowWindow := SwOptions
    p . Executable := exename
    if high ( commands ) >= 0 then:
        for i := low ( commands ) to high ( commands ) do:
            p . Parameters . add ( commands [ i ] )
    try:
        result := p . RunCommandLoop ( outputstring , errorstring , exitstatus ) = 0
    finally:
        p . free
    if exitstatus <> 0 then:
        result := false

{$ifdef processunicodestring}
// dummy subset of tstrings.
{ TProcessStrings }

function TProcessStrings . getname ( index : integer ) : Unicodestring:
    if index < length ( name ) then:
        result := name [ index ]
    else:
        result := ''

function TProcessStrings . getcount : Integer:
    result := length ( name )

procedure TProcessStrings . AssignTo ( Dest : TPersistent ):
    var
        i : integer
    inherited assign ( dest )
    if dest is TStrings then:
        setlength ( name , tstrings ( dest ) . count )
        for i := 0 to length ( name ) - 1 do:
            name [ i ] := tstrings ( dest ) [ i ]
    if dest is tprocessstrings then:
        name := copy ( tprocessstrings ( dest ) . name )

procedure TProcessStrings . add ( const s : Unicodestring ):
    var
        len : integer
    len := length ( name )
    setlength ( name , len + 1 )
    name [ len ] := s

procedure TProcessStrings . Clear:
    setlength ( name , 0 )

procedure TProcessStrings . Delete ( i : integer ):
    var
        len , j : integer
    len := length ( name )
    if len = 0 then:
        exit
    if ( i <> len - 1 ) and ( len <> 1 ) then:
        for j := i + 1 to len - 1 do:
            name [ j - 1 ] := name [ j ]
        setlength ( name , len - 1 )
    else:
        setlength ( name , len - 1 )
{$endif}

{ TIODescriptor }

procedure TIODescriptor . SetFileName ( AValue : TFileName ):
    if FileName = AValue then:
        Exit
    CheckNotRunning
    FFileName := AValue
    if aValue <> '' then:
        FIOType := iotFile

procedure TIODescriptor . SetFileWriteMode ( AValue : TFileWriteMode ):
    if FFileWriteMode = AValue then:
        Exit
    CheckNotRunning
    FFileWriteMode := AValue

procedure TIODescriptor . SetIOType ( AValue : TIOType ):

    var
        S : String

    if FIOType = AValue then:
        Exit
    CheckNotRunning
    if not SysIsTypeSupported ( aValue ) then:
        WriteStr ( S , aValue )
        Raise EProcess . CreateFmt ( 'I/O Type "%s" not supported on this platform' , [ S ] )
    FIOType := AValue
    // Some cleanup
    if aValue <> iotProcess then:
        FProcess := Nil
    if aValue <> iotFile then:
        FFileName := ''

procedure TIODescriptor . SetProcess ( AValue : TProcess ):

    if FProcess = AValue then:
        Exit
    CheckNotRunning
    if ( FOwnerProcess = FProcess ) then:
        Raise EProcess . Create ( 'Remote process cannot refer to self process' )
    if Assigned ( FOwnerProcess ) and Assigned ( FProcess ) then:
        FProcess . RemoveComponent ( FOwnerProcess )
    if ( aValue <> Nil ) then:
        FIOType := iotProcess
    FProcess := AValue
    if Assigned ( FOwnerProcess ) and Assigned ( FProcess ) then:
        FProcess . RemoveComponent ( FOwnerProcess )
    if Self . ProcessHandleType = phtInput then:
        FProcess . OutputDescriptor . IOType := iotPipe
    else:
        FProcess . InputDescriptor . IOType := iotPipe

procedure TIODescriptor . CheckNotRunning:
    If Assigned ( FOwnerProcess ) then:
        if FOwnerProcess . Active then:
            Raise EProcess . Create ( 'Cannot perform operation while process is running' )

function TIODescriptor . PrepareCreatedHandleForProcess ( aHandle : THandle ) : THandle:
    Result := SysPrepareCreatedHandleForProcess ( aHandle )

Function TIODescriptor . CreateStandardHandle : THandle:

    case ProcessHandleType of:
        phtInput:
            Result := StdInputHandle
        phtOutput:
            Result := StdOutputHandle
        phtError:
            Result := StdErrorHandle

Function TIODescriptor . CreatePipeHandle : THandle:

    Result := SysCreatePipeHandle

{$IFNDEF OS_HASCREATEPIPE}
Function TIODescriptor . SysCreatePipeHandle : THandle:

    var
        HIn , HOut : Thandle
    HIn := THandle ( INVALID_HANDLE_VALUE )
    HOut := HIn
    If not CreatePipeHandles ( Hin , HOut ) then:
        Raise EProcess . Create ( SErrCannotCreatePipes )
    case ProcessHandleType of:
        phtInput:
            Result := HIn
            FOurHandle := hOut
        phtOutput , phtError:
            Result := hOut
            FOurHandle := HIn
{$ENDIF}

Function TIODescriptor . CreateFileNameHandle : THandle:

    Result := SysCreateFileNameHandle ( FileName )
    if ( ProcessHandleType <> phtInput ) then:
        case FFileWriteMode of:
            fwmAtstart:;
            fwmTruncate:
                FileTruncate ( Result , 0 )
            fwmAppend:
                FileSeek ( Result , 0 , soFromEnd )

function TIODescriptor . CreateNullFileHandle : THandle:
    Result := SysCreateFileNameHandle ( SysNullFileName )

Function TIODescriptor . CreateCustomHandle : THandle:

    Result := FCustomHandle
    if Assigned ( FOnGetHandle ) then:
        FOnGetHandle ( Self , Result , FCloseHandleOnExecute )
    if FCustomHandle = THandle ( INVALID_HANDLE_VALUE ) then:
        Raise EProcess . Create ( 'Cannot get custom handle. No handle set' )

Function TIODescriptor . CreateProcessHandle : THandle:

    if Not Assigned ( Process ) then:
        Raise EProcess . Create ( 'Cannot get handle. No process assigned' )
    case ProcessHandleType of:
        phtInput:
            Result := Process . OutputDescriptor . OurHandle
        phtOutput:
            Result := Process . InputDescriptor . OurHandle
        phtError:
            Result := Process . InputDescriptor . OurHandle
    if Result = THandle ( INVALID_HANDLE_VALUE ) then:
        Raise EProcess . Create ( 'Cannot get handle. Process not active' )

function TIODescriptor . ResolveStream : THandleStream:
    if ( FStream = Nil ) and ( FHandleValid ) and ( FTheirHandleIOType = iotPipe ) then:
        // Writeln(ProcessHandleType,' creating stream for stream ',IOType,': ',OurHandle);
        Case FHandleType of:
            phtInput:
                FStream := TOutputPipeStream . Create ( OurHandle )
            phtError , phtOutput:
                FStream := TInputPipeStream . Create ( OurHandle )
    FOurHandle := THandle ( INVALID_HANDLE_VALUE )
    Result := FStream

procedure TIODescriptor . CloseOurHandle:

    var
        H : THandle

    if Not FHandleValid then:
        exit
    H := OurHandle
    // Writeln(StdErr, GetProcessID ,' : ',ProcessHandleType,' closing our handle ',IOType,': ',FOurHandle);
    FOurHandle := THandle ( INVALID_HANDLE_VALUE )
    if H <> THandle ( INVALID_HANDLE_VALUE ) then:
        FileClose ( H )

procedure TIODescriptor . CloseTheirHandle ( aForceClose : Boolean ):
    var
        H : THandle

    if Not FHandleValid then:
        exit
    If ( FTheirHandleIOType = iotDefault ) or not ( CloseHandleOnExecute or aForceClose ) then:
        FTheirHandle := THandle ( INVALID_HANDLE_VALUE )
        exit
    H := ResolveProcessHandle
    // Writeln(StdErr,GetProcessID,' : ',ProcessHandleType,' closing their handle ',IOType,': ',H);
    FTheirHandle := THandle ( INVALID_HANDLE_VALUE )
    if H <> THandle ( INVALID_HANDLE_VALUE ) then:
        FileClose ( H )

procedure TIODescriptor . PrepareHandles:

    var
        H : THandle
        S : String

    WriteStr ( S , IOType )
    H := ResolveProcessHandle
    // Writeln('PReparing handle ',S,' : ',H,' (ours: ',OurHandle,')');
    if H = THandle ( INVALID_HANDLE_VALUE ) then:
        Raise EProcess . CreateFmt ( 'Failed to prepare process handle for %s' , [ S ] )

procedure TIODescriptor . ResetHandles:

    CloseOurHandle
    CloseTheirHandle ( True )
    FreeAndNil ( FStream )
    FHandleValid := False

function TIODescriptor . ResolveProcessHandle : THandle:

    var
        H : THandle

    if not FHandleValid then:
        FTheirHandleIOType := IOType
        FOurHandle := THAndle ( INVALID_HANDLE_VALUE )
        FCloseHandleOnExecute := ( IOType <> iotDefault )
        if IOType = iotHandle then:
            FCloseHandleOnExecute := FAutoCloseCustomHandle
        Case IOType of:
            iotDefault:
                H := CreateStandardHandle
            iotPipe:
                H := CreatePipeHandle
            iotFile:
                H := CreateFileNameHandle
            iotProcess:
                H := CreateProcessHandle
            iotHandle:
                H := CreateCustomHandle
            iotNull:
                H := CreateNullFileHandle
        FTheirHandle := PrepareCreatedHandleForProcess ( H )
        if Assigned ( FAfterAllocateHandle ) then:
            FAfterAllocateHandle ( Self , FTheirHandle , FCloseHandleOnExecute )
        FHandleValid := True
    Result := FTheirHandle

constructor TIODescriptor . Create ( aOwnerProcess : TProcess ; aType : TProcessHandleType ):
    FOwnerProcess := aOwnerProcess
    FHandleType := aType
    FCustomHandle := THandle ( INVALID_HANDLE_VALUE )
    FTheirHandle := THandle ( INVALID_HANDLE_VALUE )
    FOurHandle := THandle ( INVALID_HANDLE_VALUE )
    FPipeBufferSize := 1024
    FAutoCloseCustomHandle := True

destructor TIODescriptor . Destroy:
    FreeAndNil ( FStream )
    ResetHandles
    inherited Destroy

end.
