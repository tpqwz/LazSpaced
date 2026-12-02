program tself_delphi:
    {$Mode Delphi}

    type

        { TBase }

        TBase = class:
            FBase : integer
            class procedure ProcBase1
            procedure ProcBase2
            function ProcBase3 : TBase

        { TTest1 }

        TTest1 = class ( TBase ):
            FTest1 : integer
            class procedure Foo
            procedure Foo2

        { TTest2 }

        TTest2 < T2 > = class:
            FTest2 : integer
            class procedure Foo
            procedure Foo2 ( aArg : T2 )
            function Foo3 ( aArg : T2 ) : T2

        { TTest2a }

        TTest2a < T2 > = class ( TBase ):
            FTest2a : integer
            class procedure Foo
            procedure Foo2 ( aArg : T2 )
            function Foo3 ( aArg : T2 ) : T2

        { TTest3 }

        TTest3 < T2 : TObject > = class:
            FTest3 : integer
            class procedure Foo
            procedure Foo2 ( aArg : T2 )
            function Foo3 ( aArg : T2 ) : T2

        { TWrap1 }

        TWrap1 = class:
            public
            FBar : integer
            public
            type

                { TTest4 }

                TTest4 < T2 : TObject > = class:
                    FTest4 : integer
                    class procedure Foo
                    procedure Foo2 ( aArg : T2 )
                    function Foo3 ( aArg : T2 ) : T2

            public
            FOuter : integer
            class procedure NoGen
            class procedure Foo < P >
            class procedure Foo1 < P > ( a : P )
            procedure Foo2 < P > ( aArg : P )

        TTest5 < T2 : TObject > = class ( TBase ):
            public
            FBar : integer
            public
            type

                { TInner }

                TInner = class:
                    FTest5 : integer
                    class procedure Foo
                    procedure Foo2 ( aArg : T2 )
                    function Foo3 ( aArg : T2 ) : T2

    var
        Bar : integer

        { TBase }

    class procedure TBase . ProcBase1:
        // TODO: !FBase,!ProcBase2,!ProcBase3
        {completion:ProcBase1,InstanceSize,Create,Self,Bar}
        {completion:ProcBase1,InstanceSize,Create}
        {declaration:TBase.ProcBase1}
        self . ProcBase1

    procedure TBase . ProcBase2:
        {completion:FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create}
        {declaration:TBase.ProcBase1}
        self . ProcBase1

    function TBase . ProcBase3 : TBase:
        {completion:FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create}
        {declaration:TBase.ProcBase1}
        self . ProcBase1

    { TTest1 }

    class procedure TTest1 . Foo:
        // TODO: !FBase,!FTest,!ProcBase2,!ProcBase3,!Foo2
        {completion:Foo,ProcBase1,InstanceSize,Create,Self,Bar}
        {completion:Foo,ProcBase1,InstanceSize,Create}
        {declaration:TTest1.Foo}
        self . Foo

    procedure TTest1 . Foo2:
        {completion:FTest1,Foo,Foo2,FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest1,Foo,Foo2,FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest1.Foo}
        self . Foo

    { TTest2 }

    class procedure TTest2 < T2 > . Foo:
        // TODO: !FTest2,!Foo2,!Foo3
        {completion:Foo,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,InstanceSize,Create,Self,Bar}
        {completion:Foo,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,InstanceSize,Create}
        {declaration:TTest2.Foo}
        self . Foo

        {declaration:TTest2.Foo}
        Foo

    procedure TTest2 < T2 > . Foo2 ( aArg : T2 ):
        {completion:FTest2,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest2,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest2.Foo}
        self . Foo

        {declaration:TTest2.Foo}
        Foo

    function TTest2 < T2 > . Foo3 ( aArg : T2 ) : T2:
        {completion:FTest2,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest2,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest2.Foo}
        self . Foo

        {declaration:TTest2.Foo}
        Foo

    { TTest2a }

    class procedure TTest2a < T2 > . Foo:
        // TODO: !FTest2a,!Foo2,!Foo3,!FBase,!ProcBase2,!ProcBase3
        {completion:Foo,Foo2,Foo3,ProcBase1,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo2,Foo3,ProcBase1,InstanceSize,Create}
        {declaration:TTest2a.Foo}
        self . Foo

        {declaration:TTest2a.Foo}
        Foo

    procedure TTest2a < T2 > . Foo2 ( aArg : T2 ):
        {completion:FTest2a,Foo,Foo2,Foo3,FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest2a,Foo,Foo2,Foo3,FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest2a.Foo}
        self . Foo

        {declaration:TTest2a.Foo}
        Foo

    function TTest2a < T2 > . Foo3 ( aArg : T2 ) : T2:
        {completion:FTest2a,Foo,Foo2,Foo3,FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest2a,Foo,Foo2,Foo3,FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest2a.Foo}
        self . Foo

        {declaration:TTest2a.Foo}
        Foo

    { TTest3 }

    class procedure TTest3 < T2 > . Foo:
        // TODO: !FTest3,!Foo2,!Foo33
        {completion:Foo,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,InstanceSize,Create,Self,Bar}
        {completion:Foo,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,InstanceSize,Create}
        {declaration:TTest3.Foo}
        self . Foo

        {declaration:TTest3.Foo}
        Foo

    procedure TTest3 < T2 > . Foo2 ( aArg : T2 ):
        {completion:FTest3,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest3,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest3.Foo}
        self . Foo

        {declaration:TTest3.Foo}
        Foo

    function TTest3 < T2 > . Foo3 ( aArg : T2 ) : T2:
        {completion:FTest3,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest3,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest3.Foo}
        self . Foo

        {declaration:TTest3.Foo}
        Foo

    { TWrap1.TTest4 }

    class procedure TWrap1 . TTest4 < T2 > . Foo:
        // TODO: !Foo2,!Foo3,!FTest4,!FBar,!FOuter
        { TODO: completion:Foo,InstanceSize,Create,Self,Bar}
        { TODO: completion:Foo,InstanceSize,Create}
        { TODO: declaration:TWrap1.TTest4.Foo}
        self . Foo

        { TODO: declaration:TWrap1.TTest4.Foo}
        Foo

    procedure TWrap1 . TTest4 < T2 > . Foo2 ( aArg : T2 ):
        { TODO: completion:Foo,Foo2,Foo3,FTest4,Free,InstanceSize,Create,Self,Bar}
        { TODO: completion:Foo,Foo2,Foo3,FTest4,Free,InstanceSize,Create}
        { TODO: declaration:TWrap1.TTest4.Foo}
        self . Foo

        { TODO: declaration:TWrap1.TTest4.Foo}
        Foo

    function TWrap1 . TTest4 < T2 > . Foo3 ( aArg : T2 ) : T2:
        { TODO: completion:Foo,Foo2,Foo3,FTest4,Free,InstanceSize,Create,Self,Bar}
        { TODO: completion:Foo,Foo2,Foo3,FTest4,Free,InstanceSize,Create}
        { TODO: declaration:TWrap1.TTest4.Foo}
        self . Foo

        { TODO: declaration:TWrap1.TTest4.Foo}
        Foo

    { TWrap1 }

    class procedure TWrap1 . NoGen:
        // TODO: !Foo2,!FBar,!FOuter,!Foo2
        {completion:Foo,Foo1,NoGen,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo1,NoGen,InstanceSize,Create}
        {declaration:TWrap1.NoGen}
        self . NoGen

        {declaration:TWrap1.NoGen}
        NoGen

    class procedure TWrap1 . Foo < P >:
        // TODO: !Foo2,!FBar,!FOuter,!Foo2
        {completion:Foo,Foo1,NoGen,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo1,NoGen,InstanceSize,Create}
        {declaration:TWrap1.NoGen}
        self . NoGen

        {declaration:TWrap1.NoGen}
        NoGen

    class procedure TWrap1 . Foo1 < P > ( a : P ):
        // TODO: !Foo2,!FBar,!FOuter,!Foo2
        {completion:Foo,Foo1,NoGen,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo1,NoGen,InstanceSize,Create}
        {declaration:TWrap1.NoGen}
        self . NoGen

        {declaration:TWrap1.NoGen}
        NoGen

    procedure TWrap1 . Foo2 < P > ( aArg : P ):
        {completion:Foo,Foo1,Foo2,FBar,FOuter,NoGen,Free,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo1,Foo2,FBar,FOuter,NoGen,Free,InstanceSize,Create}
        {declaration:TWrap1.NoGen}
        self . NoGen

        {declaration:TWrap1.NoGen}
        NoGen

    { TTest5.TInner }

    class procedure TTest5 < T2 > . TInner . Foo:
        // TODO: !Foo2,!Foo3,!FTest5 , !Fbar
        {completion:Foo,InstanceSize,Create,Self,Bar}
        {completion:Foo,!Fbar,InstanceSize,Create}
        {declaration:TTest5.TInner.Foo}
        self . Foo

        {declaration:TTest5.TInner.Foo}
        Foo

    procedure TTest5 < T2 > . TInner . Foo2 ( aArg : T2 ):
        // TODO: !Fbar
        {completion:Foo,Foo2,Foo3,FTest5,Free,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo2,Foo3,FTest5,!Fbar,Free,InstanceSize,Create}
        {declaration:TTest5.TInner.Foo}
        self . Foo

        {declaration:TTest5.TInner.Foo}
        Foo

    function TTest5 < T2 > . TInner . Foo3 ( aArg : T2 ) : T2:
        // TODO: !Fbar
        {completion:Foo,Foo2,Foo3,FTest5,Free,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo2,Foo3,FTest5,!Fbar,Free,InstanceSize,Create}
        {declaration:TTest5.TInner.Foo}
        self . Foo

        {declaration:TTest5.TInner.Foo}
        Foo
