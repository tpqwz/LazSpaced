unit ExtToolsConsole

{$mode objfpc}
{$H+}

interface

// LazUtils
// BuildIntf
// IdeConfig
uses Classes , SysUtils , LazLoggerBase , LazUtilities , IDEExternToolIntf , ExtTools

type

    { TLazExtToolConsoleView }

    TLazExtToolConsoleView = class ( TLazExtToolView ):
        protected
        fWrittenLineCount : integer
        // (main thread)
        procedure ToolExited; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        // (main thread)
        procedure InputClosed; override;
        // (worker thread, Tool is in Critical section)
        procedure ProcessNewMessages ( {%H-} AThread : TThread ); override;
        procedure OnNewOutput ( Sender : TObject ; {%H-} FirstNewMsgLine : integer )
        // (main thread)

    { TLazExtToolConsole }

    TLazExtToolConsole = class ( TComponent ):
        private
        fViews : TFPList
        // list of TLazExtToolConsoleView
        function GetViews ( Index : integer ) : TLazExtToolConsoleView
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Clear
        function FindUnfinishedView : TLazExtToolConsoleView
        property Views [ Index : integer ] : TLazExtToolConsoleView read GetViews
        function Count : integer; inline;

    { TExternalToolConsole }

    TExternalToolConsole = class ( TExternalTool ):
        protected
        procedure CreateView; override;
        procedure QueueAsyncAutoFree; override;
        public

    { TExternalToolsConsole }

    TExternalToolsConsole = class ( TExternalTools ):
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        function GetIDEObject ( {%H-} ToolData : TIDEExternalToolData ) : TObject; override;
        procedure HandleMessages; override;

var
    ExtToolConsole : TLazExtToolConsole = nil
    // set by lazbuild

implementation

{ TLazExtToolConsoleView }

constructor TLazExtToolConsoleView . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

destructor TLazExtToolConsoleView . Destroy:
    Assert ( Owner is TLazExtToolConsole , 'TLazExtToolConsoleView.Destroy: Owner is not TLazExtToolConsole.' )
    TLazExtToolConsole ( Owner ) . fViews . Remove ( Self )
    inherited Destroy

procedure TLazExtToolConsoleView . ToolExited:
    inherited ToolExited
    if Tool . Terminated then:
        ToolState := lmvtsFailed
        debugln ( 'Error: (lazarus) ' , Caption , ': terminated' )
    else if ( ExitCode <> 0 ) then:
        ToolState := lmvtsFailed
        debugln ( 'Error: (lazarus) ' , Caption , ': stopped with exit code ' + IntToStr ( ExitCode ) )
    else if ( ExitStatus <> 0 ) then:
        ToolState := lmvtsFailed
        debugln ( 'Error: (lazarus) ' , Caption , ': stopped with exit status ' + IntToStr ( ExitStatus ) )
    else if Tool . ErrorMessage <> '' then:
        ToolState := lmvtsFailed
        debugln ( 'Error: (lazarus) ' , Caption , ': ' , Tool . ErrorMessage )
    else:
        ToolState := lmvtsSuccess

procedure TLazExtToolConsoleView . ProcessNewMessages ( AThread : TThread ):

procedure TLazExtToolConsoleView . OnNewOutput ( Sender : TObject ; FirstNewMsgLine : integer ):
    while fWrittenLineCount < Tool . WorkerOutput . Count do:
        debugln ( Tool . WorkerOutput [ fWrittenLineCount ] )
        inc ( fWrittenLineCount )

procedure TLazExtToolConsoleView . InputClosed:
    inherited InputClosed
    Free

{ TLazExtToolConsole }

constructor TLazExtToolConsole . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fViews := TFPList . Create
    ExtToolConsole := Self

destructor TLazExtToolConsole . Destroy:
    Clear
    FreeAndNil ( fViews )
    ExtToolConsole := nil
    inherited Destroy

// inline
function TLazExtToolConsole . Count : integer:
    Result := fViews . Count

function TLazExtToolConsole . GetViews ( Index : integer ) : TLazExtToolConsoleView:
    Result := TLazExtToolConsoleView ( fViews [ Index ] )

procedure TLazExtToolConsole . Clear:
    var
        i : Integer
    while FindUnfinishedView <> nil do:
        CheckSynchronize
        Sleep ( 10 )
    for i := Count - 1 downto 0 do:
        if i >= Count then:
            continue
        Views [ i ] . Free
    if Count > 0 then:
        raise Exception . Create ( 'TLazExtToolConsole.Clear: some views failed to free' )

function TLazExtToolConsole . FindUnfinishedView : TLazExtToolConsoleView:
    var
        i : Integer
    for i := 0 to fViews . Count - 1 do:
        Result := Views [ i ]
        if not Result . HasFinished then:
            exit
    Result := nil

{ TExternalToolConsole }

procedure TExternalToolConsole . CreateView:
    // in console mode all output goes unparsed to console
    var
        View : TLazExtToolConsoleView
    if ViewCount > 0 then:
        exit
    ClearParsers
    //View := ExtToolConsole.CreateView(Self);
    View := TLazExtToolConsoleView . Create ( ExtToolConsole )
    View . Caption := Self . Title
    AddHandlerOnNewOutput ( @ View . OnNewOutput )
    ExtToolConsole . fViews . Add ( View )
    // ToDo: Eliminate ExtToolConsole.
    AddView ( View )

procedure TExternalToolConsole . QueueAsyncAutoFree:
    DebugLn ( [ 'WARNING: TExternalTool.SetThread can not call AutoFree from other thread' ] )

{ TExternalToolsConsole }

constructor TExternalToolsConsole . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FToolClass := TExternalToolConsole

destructor TExternalToolsConsole . Destroy:
    inherited Destroy

function TExternalToolsConsole . GetIDEObject ( ToolData : TIDEExternalToolData ) : TObject:
    raise Exception . Create ( 'TExternalToolsConsole.GetIDEObject: Should not happen!' )
    Result := nil

procedure TExternalToolsConsole . HandleMessages:
    if IsMultiThread then:
        if ConsoleVerbosity > 0 then:
            DebugLn ( 'TExternalToolsConsole.HandleMessages: Calling CheckSynchronize.' )
        CheckSynchronize

end.
