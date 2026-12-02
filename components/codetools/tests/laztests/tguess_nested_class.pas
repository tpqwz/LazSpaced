program tguess_nested_class:
    {$Mode objfpc}
    {$ModeSwitch advancedrecords}
    type
        TOuter = ( aa , bb )

        TNest = class:
            protected
            type
                TNotNestBar = ( e , f )
            public
            procedure func

        TRec = record:
            public
            type
                TRecType = ( a1 , a2 )
        TObj = object:
            protected
            type
                TObjType = ( b1 , b2 )

        TFoo = class:
            protected
            type
                TBar = ( a , b )
                TBarX = ( xa , xb )

                TNest = class:
                    protected
                    type
                        TNestBar = ( c , d )
                        TBarX = ( xc , xd )
                    public
                    procedure func
                    function f1 : TOuter; virtual; abstract;
                    function f2 : TBar; virtual; abstract;
                    function f3 : TNestBar; virtual; abstract;
                    function f4 : TFoo . TBar; virtual; abstract;
                    function f5 : TNest . TNestBar; virtual; abstract;
                    function f6 : TFoo . TNest . TNestBar; virtual; abstract;
                    function f7 : TRec . TRecType; virtual; abstract;
                    function f8 : TObj . TObjType; virtual; abstract;
                    function f9 : TBarX; virtual; abstract;
                    function fa : TFoo . TBarX; virtual; abstract;
                    function fb : TFoo . TNest . TBarX; virtual; abstract;
            public
            procedure func
            function f1 : TOuter; virtual; abstract;
            //function f3: TNestBar; virtual; abstract;
            function f2 : TBar; virtual; abstract;
            function f4 : TFoo . TBar; virtual; abstract;
            function f5 : TNest . TNestBar; virtual; abstract;
            function f6 : TFoo . TNest . TNestBar; virtual; abstract;
            function f7 : TRec . TRecType; virtual; abstract;
            function f8 : TObj . TObjType; virtual; abstract;
            function f9 : TBarX; virtual; abstract;
            function fa : TFoo . TBarX; virtual; abstract;
            function fb : TFoo . TNest . TBarX; virtual; abstract;

    function f1 : TOuter:
    //function f2: TBar; begin end;
    //function f3: TNestBar; begin end;
    function f4 : TFoo . TBar:
    //function f5: TNest.TNestBar; begin end;
    function f6 : TFoo . TNest . TNestBar:
    function f7 : TRec . TRecType:
    function f8 : TObj . TObjType:
    //function f9: TBarX; virtual; abstract;
    function fa : TFoo . TBarX:
    function fb : TFoo . TNest . TBarX:

    procedure TNest . func:
        var
            foo : TFoo
            nest : TFoo . TNest

        {anytype:integer}
        i := 1
        {anytype:TFoo.TBar}
        x := a
        {anytype:TFoo.TNest.TNestBar}
        y := c
        {anytype:TNotNestBar}
        z := e
        {anytype:TFoo.TBarX}
        xx := xa
        {anytype:TFoo.TNest.TBarX}
        xy := xc

        {anytype:TOuter}
        x1 := foo . f1
        {anytype:TFoo.TBar}
        x2 := foo . f2
        //x3 := foo.f3;
        {anytype:TFoo.TBar}
        x4 := foo . f4
        {anytype:TFoo.TNest.TNestBar}
        x5 := foo . f5
        {anytype:TFoo.TNest.TNestBar}
        x6 := foo . f6
        {anytype:TRec.TRecType}
        x7 := foo . f7
        {anytype:TObj.TObjType}
        x8 := foo . f8
        {anytype:TFoo.TBarX}
        x9 := foo . f9
        {anytype:TFoo.TBarX}
        x11 := foo . fa
        {anytype:TFoo.TNest.TBarX}
        x12 := foo . fb

        {anytype:TOuter}
        y1 := nest . f1
        {anytype:TFoo.TBar}
        y2 := nest . f2
        {anytype:TFoo.TNest.TNestBar}
        y3 := nest . f3
        {anytype:TFoo.TBar}
        y4 := nest . f4
        {anytype:TFoo.TNest.TNestBar}
        y5 := nest . f5
        {anytype:TFoo.TNest.TNestBar}
        y6 := nest . f6
        {anytype:TRec.TRecType}
        y7 := nest . f7
        {anytype:TObj.TObjType}
        y8 := nest . f8
        {anytype:TFoo.TNest.TBarX}
        y9 := nest . f9
        {anytype:TFoo.TBarX}
        y11 := nest . fa
        {anytype:TFoo.TNest.TBarX}
        y12 := nest . fb

        {anytype:TOuter}
        z1 := f1
        //z2 := f2;
        //z3 := f3;
        {anytype:TFoo.TBar}
        z4 := f4
        //z5 := f5;
        {anytype:TFoo.TNest.TNestBar}
        z6 := f6
        {anytype:TRec.TRecType}
        z7 := f7
        {anytype:TObj.TObjType}
        z8 := f8

    { TFoo.TNest }

    procedure TFoo . TNest . func:
        var
            foo : TFoo
            nest : TFoo . TNest

        {anytype:integer}
        i := 1
        {anytype:TBar}
        x := a
        {anytype:TNestBar}
        y := c
        {guesstype:TNest.TNotNestBar}
        {vartype:tguess_nested_class.TNest.TNotNestBar}
        z := e
        {TODO: guesstype:TFoo.TBarX}
        {vartype:TFoo.TBarX}
        xx := xa
        {anytype:TBarX}
        xy := xc

        {anytype:TOuter}
        x1 := foo . f1
        {anytype:TFoo.TBar}
        x2 := foo . f2
        //x3 := foo.f3;
        {anytype:TFoo.TBar}
        x4 := foo . f4
        {anytype:TNestBar}
        x5 := foo . f5
        {anytype:TNestBar}
        x6 := foo . f6
        {anytype:TRec.TRecType}
        x7 := foo . f7
        {anytype:TObj.TObjType}
        x8 := foo . f8
        {anytype:TFoo.TBarX}
        x9 := foo . f9
        {anytype:TFoo.TBarX}
        x11 := foo . fa
        {anytype:TBarX}
        x12 := foo . fb

        {anytype:TOuter}
        y1 := nest . f1
        {anytype:TFoo.TBar}
        y2 := nest . f2
        {anytype:TNestBar}
        y3 := nest . f3
        {anytype:TFoo.TBar}
        y4 := nest . f4
        {anytype:TNestBar}
        y5 := nest . f5
        {anytype:TNestBar}
        y6 := nest . f6
        {anytype:TRec.TRecType}
        y7 := nest . f7
        {anytype:TObj.TObjType}
        y8 := nest . f8
        {anytype:TBarX}
        y9 := nest . f9
        {anytype:TFoo.TBarX}
        y11 := nest . fa
        {anytype:TBarX}
        y12 := nest . fb

        {anytype:TOuter}
        z1 := f1
        //z2 := f2;
        //z3 := f3;
        {anytype:TFoo.TBar}
        z4 := f4
        //z5 := f5;
        {anytype:TNestBar}
        z6 := f6
        {anytype:TRec.TRecType}
        z7 := f7
        {anytype:TObj.TObjType}
        z8 := f8

    { TFoo }

    procedure TFoo . func:
        var
            foo : TFoo
            nest : TFoo . TNest
        {anytype:integer}
        i := 1
        {anytype:TBar}
        x := a
        {TODO: anytype:TNest.TNestBar}
        y := c
        {vartype:tguess_nested_class.TNest.TNotNestBar}
        z := e
        //z{ vartype:TNest.TNotNestBar} := e;  // works, but test can't test for project name
        {anytype:TBarX}
        xx := xa
        {TODO: anytype:TNest.TBarX}
        xy := xc

        {anytype:TOuter}
        x1 := foo . f1
        {anytype:TBar}
        x2 := foo . f2
        //x3 := foo.f3;
        {anytype:TBar}
        x4 := foo . f4
        {TODO: anytype:TNest.TNestBar}
        x5 := foo . f5
        {TODO: anytype:TNest.TNestBar}
        x6 := foo . f6
        {anytype:TRec.TRecType}
        x7 := foo . f7
        {anytype:TObj.TObjType}
        x8 := foo . f8
        {anytype:TBarX}
        x9 := foo . f9
        {anytype:TBarX}
        x11 := foo . fa
        {TODO: anytype:TNest.TBarX}
        x12 := foo . fb

        {anytype:TOuter}
        y1 := nest . f1
        {anytype:TBar}
        y2 := nest . f2
        {TODO: anytype:TNest.TNestBar}
        y3 := nest . f3
        {anytype:TBar}
        y4 := nest . f4
        {TODO: anytype:TNest.TNestBar}
        y5 := nest . f5
        {TODO: anytype:TNest.TNestBar}
        y6 := nest . f6
        {anytype:TRec.TRecType}
        y7 := nest . f7
        {anytype:TObj.TObjType}
        y8 := nest . f8
        {TODO: anytype:TNest.TBarX}
        y9 := nest . f9
        {anytype:TBarX}
        y11 := nest . fa
        {TODO: anytype:TNest.TBarX}
        y12 := nest . fb

        {anytype:TOuter}
        z1 := f1
        z2 := f2
        //z3 := f3;
        {anytype:TBar}
        z4 := f4
        z5 := f5
        {TODO: anytype:TNest.TNestBar}
        z6 := f6
        {anytype:TRec.TRecType}
        z7 := f7
        {anytype:TObj.TObjType}
        z8 := f8

    var
        foo : TFoo
        nest : TFoo . TNest

    {anytype:integer}
    i := 1
    {anytype:TFoo.TBar}
    x := a
    {anytype:TFoo.TNest.TNestBar}
    y := c
    {anytype:TNest.TNotNestBar}
    z := e
    {anytype:TFoo.TBarX}
    xx := xa
    {anytype:TFoo.TNest.TBarX}
    xy := xc

    {anytype:TOuter}
    x1 := foo . f1
    {anytype:TFoo.TBar}
    x2 := foo . f2
    //x3 := foo.f3;
    {anytype:TFoo.TBar}
    x4 := foo . f4
    {anytype:TFoo.TNest.TNestBar}
    x5 := foo . f5
    {anytype:TFoo.TNest.TNestBar}
    x6 := foo . f6
    {anytype:TRec.TRecType}
    x7 := foo . f7
    {anytype:TObj.TObjType}
    x8 := foo . f8
    {anytype:TFoo.TBarX}
    x9 := foo . f9
    {anytype:TFoo.TBarX}
    x11 := foo . fa
    {anytype:TFoo.TNest.TBarX}
    x12 := foo . fb

    {anytype:TOuter}
    y1 := nest . f1
    {anytype:TFoo.TBar}
    y2 := nest . f2
    {anytype:TFoo.TNest.TNestBar}
    y3 := nest . f3
    {anytype:TFoo.TBar}
    y4 := nest . f4
    {anytype:TFoo.TNest.TNestBar}
    y5 := nest . f5
    {anytype:TFoo.TNest.TNestBar}
    y6 := nest . f6
    {anytype:TRec.TRecType}
    y7 := nest . f7
    {anytype:TObj.TObjType}
    y8 := nest . f8
    {anytype:TFoo.TNest.TBarX}
    y9 := nest . f9
    {anytype:TFoo.TBarX}
    y11 := nest . fa
    {anytype:TFoo.TNest.TBarX}
    y12 := nest . fb

    {anytype:TOuter}
    z1 := f1
    //z2 := f2;
    //z3 := f3;
    {anytype:TFoo.TBar}
    z4 := f4
    //z5 := f5;
    {anytype:TFoo.TNest.TNestBar}
    z6 := f6
    {anytype:TRec.TRecType}
    z7 := f7
    {anytype:TObj.TObjType}
    z8 := f8

    {anytype:TRec.TRecType}
    r := a1
    {anytype:TObj.TObjType}
    o := b1
