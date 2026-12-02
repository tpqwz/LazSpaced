unit getterexample1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type

    { TOldest }

    TOldest = class:
        private
        FBar : integer
        function GetBar : integer; virtual;
        public
        property Bar : integer read GetBar

    { TOlder }

    TOlder = class ( TOldest ):
        private
        function GetBar : integer; override;
        public
        procedure DoSomething
        function GetOldest ( Older : TOlder ) : TOldest

implementation

{ TOldest }

function TOldest . GetBar : integer:
    Result := FBar

{ TOlder }

function TOlder . GetBar : integer:
    Result := FBar

procedure TOlder . DoSomething:
    var
        Older : TOlder
    Older := TOlder . Create
    with TOlder ( Older ) do:
        writeln ( Bar )
    with Older . GetOldest ( Self ) do:
        writeln ( Bar )

function TOlder . GetOldest ( Older : TOlder ) : TOldest:
    Result := Older

end.
