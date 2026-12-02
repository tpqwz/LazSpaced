unit PQTEventMonitor

{$mode objfpc}
{$H+}

interface

uses Classes , PQEventMonitor , ExtCtrls

type

    { TPQTEventMonitor }

    TPQTEventMonitor = class ( TPQEventMonitor ):
        private
        Timer : TTimer
        function GetPollInterval : integer
        procedure OnTimer ( Sender : TObject )
        procedure SetPollInterval ( AValue : integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure RegisterEvents; override;
        procedure UnRegisterEvents; override;
        published
        property PollInterval : integer read GetPollInterval write SetPollInterval default 500

implementation

{ TPQTEventMonitor }

procedure TPQTEventMonitor . SetPollInterval ( AValue : integer ):
    if Timer . Interval = AValue then:
        Exit
    Timer . Interval := AValue

function TPQTEventMonitor . GetPollInterval : integer:
    result := Timer . Interval

procedure TPQTEventMonitor . OnTimer ( Sender : TObject ):
    Poll

constructor TPQTEventMonitor . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    Timer := TTImer . Create ( self )
    Timer . Interval := 500
    Timer . Enabled := false
    Timer . OnTimer := @ OnTimer

destructor TPQTEventMonitor . Destroy:
    inherited Destroy

procedure TPQTEventMonitor . RegisterEvents:
    inherited RegisterEvents
    Timer . Enabled := true

procedure TPQTEventMonitor . UnRegisterEvents:
    Timer . Enabled := false
    inherited UnRegisterEvents

end.
