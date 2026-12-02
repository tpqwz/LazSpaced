unit RemoveWith1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    TParent1 = class ( TComponent ):
        public
        Mother : TParent1

    TSon1 = class ( TParent1 ):
        public

    TSon2 = class ( TParent1 ):
        public

procedure DoSomething

implementation

procedure DoSomething:
    var
        Parent1 : TParent1
        Son1 : TSon1
        Son2 : TSon2
    Parent1 := TParent1 . Create ( nil )
    Son1 := TSon1 . Create ( nil )
    Son2 := TSon2 . Create ( nil )
    with Parent1 , Son1 do:
        Name := 'name of TSon1'
        with Son2 do:
            Name := 'name of TSon2'
            //

end.
