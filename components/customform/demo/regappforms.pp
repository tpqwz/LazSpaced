unit regappforms

{$mode objfpc}
{$H+}

interface

uses custforms , appform , dbappform

procedure Register

implementation

procedure Register:
    // Do nothing. Custom forms are registered during initialization.
    // For some reason does not work if registered here.

initialization
RegisterCustomForm ( TAppForm , 'AppForms' )
RegisterCustomForm ( TDBAppForm , 'AppForms' )

end.
