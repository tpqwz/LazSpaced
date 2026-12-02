unit InitVars1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

implementation

procedure TestInteger ( i : integer ):
    writeln ( i )

procedure DoSomething:
    var
        i : integer
    TestInteger ( i )

procedure TestLots ( {%H-} s : string ; {%H-} c : char ; {%H-} p : pointer ; {%H-} SignalState : TSignalState ; {%H-} ShiftState : TShiftState ; {%H-} HelpCtx : THelpContext ; {%H-} Event : TNotifyEvent ; {%H-} E : EStreamError ; {%H-} pc : PChar ):

procedure DoLots:
    var
        s : string
        c : char
        p : Pointer
        SignalState : TSignalState
        ShiftState : TShiftState
        HelpCtx : THelpContext
        Event : TNotifyEvent
        E : EStreamError
        pc : PChar
    TestLots ( s , c , p , SignalState , ShiftState , HelpCtx , Event , E , pc )

function Func1 : integer:
    TestInteger ( Func1 )
    TestInteger ( Result )

end.
