unit DebugConsoleServer

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , debugthread , DebugInOutputProcessor , lazCollections , syncobjs , pipes

type

    TFpDebugEventQueue = specialize TLazThreadedQueue < TFpDebugEvent >

    { TFpDebugConsoleServer }

    TFpDebugConsoleServer = class ( TThread , IFpDebugListener ):
        private
        FDebugThread : TFpDebugThread
        FConnectionIdentifier : integer
        FInOutputProcessor : TJSonInOutputProcessor
        FEventQueue : TFpDebugEventQueue
        protected
        procedure Execute; override;
        public
        constructor create ( ADebugThread : TFpDebugThread )
        function GetOrigin : string
        procedure SendEvent ( AnEvent : TFpDebugEvent )
        destructor Destroy; override;

implementation

{ TFpDebugConsoleServer }

procedure TFpDebugConsoleServer . Execute:
    var
        InputStream : TInputPipeStream
        DebugEvent : TFpDebugEvent
        CommandStr : string
        ACommand : TFpDebugThreadCommand
        b : char
    InputStream := TInputPipeStream . Create ( StdInputHandle )
    FInOutputProcessor := TJSonInOutputProcessor . create ( FConnectionIdentifier , @ FDebugThread . SendLogMessage )
    FConnectionIdentifier := FDebugThread . AddListener ( self )
    try:
        while not terminated do:
            if FEventQueue . PopItem ( DebugEvent ) = wrSignaled then:
                writeln ( FInOutputProcessor . EventToText ( DebugEvent ) )
            while InputStream . NumBytesAvailable > 0 do:
                InputStream . Read ( b , sizeof ( b ) )
                if b <> #10 then:
                    CommandStr := CommandStr + b
                else:
                    ACommand := FInOutputProcessor . TextToCommand ( CommandStr )
                    if assigned ( ACommand ) then:
                        FDebugThread . QueueCommand ( ACommand )
                    CommandStr := ''
    finally:
        FDebugThread . RemoveListener ( self )
        FInOutputProcessor . Free
        InputStream . Free

constructor TFpDebugConsoleServer . create ( ADebugThread : TFpDebugThread ):
    FEventQueue := TFpDebugEventQueue . Create ( 100 , INFINITE , 100 )
    FDebugThread := ADebugThread
    inherited Create ( false )

function TFpDebugConsoleServer . GetOrigin : string:
    result := 'console'

procedure TFpDebugConsoleServer . SendEvent ( AnEvent : TFpDebugEvent ):
    FEventQueue . PushItem ( AnEvent )

destructor TFpDebugConsoleServer . Destroy:
    FEventQueue . Free
    inherited Destroy

end.
