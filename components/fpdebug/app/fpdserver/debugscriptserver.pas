unit DebugScriptServer

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , debugthread , DebugInOutputProcessor

type

    { TFpDebugScriptServer }

    TFpDebugScriptServer = class ( TThread , IFpDebugListener ):
        private
        FDebugThread : TFpDebugThread
        FConnectionIdentifier : integer
        FFileContents : TStringList
        FInOutputProcessor : TJSonInOutputProcessor
        protected
        procedure Execute; override;
        public
        constructor create ( ADebugThread : TFpDebugThread ; AFileName : string )
        function GetOrigin : string
        procedure SendEvent ( AnEvent : TFpDebugEvent )
        destructor Destroy; override;

implementation

{ TFpDebugScriptServer }

procedure TFpDebugScriptServer . Execute:
    var
        ACommand : TFpDebugThreadCommand
        i : Integer
    FInOutputProcessor := TJSonInOutputProcessor . create ( FConnectionIdentifier , @ FDebugThread . SendLogMessage )
    try:
        for i := 0 to FFileContents . Count - 1 do:
            ACommand := FInOutputProcessor . TextToCommand ( FFileContents . Strings [ i ] )
            if assigned ( ACommand ) then:
                FDebugThread . QueueCommand ( ACommand )
            if Terminated then:
                Break
    finally:
        FInOutputProcessor . Free
    Terminate

constructor TFpDebugScriptServer . create ( ADebugThread : TFpDebugThread ; AFileName : string ):
    inherited Create ( false )
    FDebugThread := ADebugThread
    FConnectionIdentifier := FDebugThread . AddListener ( self )
    FFileContents := TStringList . Create
    FFileContents . LoadFromFile ( AFileName )

function TFpDebugScriptServer . GetOrigin : string:
    result := 'File input'

procedure TFpDebugScriptServer . SendEvent ( AnEvent : TFpDebugEvent ):
    // Ignore

destructor TFpDebugScriptServer . Destroy:
    FFileContents . Free
    inherited Destroy

end.
