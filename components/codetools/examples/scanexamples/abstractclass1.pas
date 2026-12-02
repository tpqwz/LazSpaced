unit AbstractClass1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    TAbstractClass = class ( TStrings ):
        public
        procedure Increase; virtual; abstract;
        procedure Decrease; virtual; abstract;

    TMyClass = class ( TAbstractClass ):

implementation

end.
