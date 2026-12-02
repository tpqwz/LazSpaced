program NestedClasses:

    {$mode objfpc}
    {$H+}

    // nested classes/objects

    type
        TClass1 = class:
            type
                Int = Integer
                TInnerClass = class:
                    public
                    F : Int
                    procedure Test
            const CInt : Int = 5

    procedure TClass1 . TInnerClass . Test:
        WriteLn ( F )
