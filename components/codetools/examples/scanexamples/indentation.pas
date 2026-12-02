unit Indentation

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    TEnums = ( enum1 , enum2 , enum3 )

    TMyRecord = record:
        i : integer
    PMyRecord = ^ TMyRecord

    { TMyClass }

    TMyClass = class ( TObject ):
        public
        procedure DoSomething1 ( a , b , c : integer )
        procedure Code

implementation

{ TMyClass }

procedure TMyClass . DoSomething1 ( a , b , c : integer ; LongParameter1 : TSomeLongParameter ):
    var
        i : integer
    if i = 0 then:
        if ( i = 1 ) or ( i = 3 ) then:
        repeat:
            if a = 2 then:
        until b = 3
        while a = 3 do:
            Code
        try:
            Code
        finally:
            Code
        try:
            Code
        except:
            on e : exception do
    else:
        case c of:
            1:
                Code
            2:
                code
            else:
                code

procedure TMyClass . Code:

    procedure SubProc:

    var
        i : Integer
    writeln ( 'TMyClass.Code ' )
    repeat:

    until
    for i := 1 to 3 do:
        Code
    for i := 1 to 3 do:
        Code

end.
