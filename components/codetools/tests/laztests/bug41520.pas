program Project1:
    {$Mode objfpc}
    {$ModeSwitch typehelpers}
    {$ModeSwitch advancedrecords}
    type
        generic TFoo < T > = record:
            a : T

        TBar = specialize TFoo < byte >

        THelp = record helper for TBar:
            procedure Add ( x : integer )

    procedure THelp . Add ( x : integer ):
        a := a + x

    var
        b : TBar
    {completion:Add}
    b . Add ( 1 )
