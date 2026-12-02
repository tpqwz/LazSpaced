program tself_objfpc:
    {$Mode objfpc}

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

        generic TTest2 < T2 > = class:
            FTest2 : integer
            class procedure Foo
            procedure Foo2 ( aArg : T2 )
            function Foo3 ( aArg : T2 ) : T2

        { TTest2a }

        generic TTest2a < T2 > = class ( TBase ):
            FTest2a : integer
            class procedure Foo
            procedure Foo2 ( aArg : T2 )
            function Foo3 ( aArg : T2 ) : T2

        { TTest3 }

        generic TTest3 < T2 : TObject > = class:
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

                generic TTest4 < T2 : TObject > = class:
                    FTest4 : integer
                    class procedure Foo
                    procedure Foo2 ( aArg : T2 )
                    function Foo3 ( aArg : T2 ) : T2

            public
            FOuter : integer
            class procedure NoGen
            generic class procedure Foo < P >
            generic class procedure Foo1 < P > ( a : P )
            generic procedure Foo2 < P > ( aArg : P )

        generic TTest5 < T2 : TObject > = class ( TBase ):
            public
            FBar : integer
            public
            type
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

    class procedure TTest2 . Foo:
        // TODO: !FTest2,!Foo2,!Foo3
        {completion:Foo,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,InstanceSize,Create,Self,Bar}
        {completion:Foo,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,InstanceSize,Create}
        {declaration:TTest2.Foo}
        self . Foo

        {declaration:TTest2.Foo}
        Foo

    procedure TTest2 . Foo2 ( aArg : T2 ):
        {completion:FTest2,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest2,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest2.Foo}
        self . Foo

        {declaration:TTest2.Foo}
        Foo

    function TTest2 . Foo3 ( aArg : T2 ) : T2:
        {completion:FTest2,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest2,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest2.Foo}
        self . Foo

        {declaration:TTest2.Foo}
        Foo

    { TTest2a }

    class procedure TTest2a . Foo:
        // TODO: !FTest2a,!Foo2,!Foo3,!FBase,!ProcBase2,!ProcBase3
        {completion:Foo,Foo2,Foo3,ProcBase1,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo2,Foo3,ProcBase1,InstanceSize,Create}
        {declaration:TTest2a.Foo}
        self . Foo

        {declaration:TTest2a.Foo}
        Foo

    procedure TTest2a . Foo2 ( aArg : T2 ):
        {completion:FTest2a,Foo,Foo2,Foo3,FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest2a,Foo,Foo2,Foo3,FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest2a.Foo}
        self . Foo

        {declaration:TTest2a.Foo}
        Foo

    function TTest2a . Foo3 ( aArg : T2 ) : T2:
        {completion:FTest2a,Foo,Foo2,Foo3,FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest2a,Foo,Foo2,Foo3,FBase,ProcBase1,ProcBase2,ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest2a.Foo}
        self . Foo

        {declaration:TTest2a.Foo}
        Foo

    { TTest3 }

    class procedure TTest3 . Foo:
        // TODO: !FTest3,!Foo2,!Foo33
        {completion:Foo,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,InstanceSize,Create,Self,Bar}
        {completion:Foo,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,InstanceSize,Create}
        {declaration:TTest3.Foo}
        self . Foo

        {declaration:TTest3.Foo}
        Foo

    procedure TTest3 . Foo2 ( aArg : T2 ):
        {completion:FTest3,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest3,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest3.Foo}
        self . Foo

        {declaration:TTest3.Foo}
        Foo

    function TTest3 . Foo3 ( aArg : T2 ) : T2:
        {completion:FTest3,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create,Self,Bar}
        {completion:FTest3,Foo,Foo2,Foo3,!FBase,!ProcBase1,!ProcBase2,!ProcBase3,Free,InstanceSize,Create}
        {declaration:TTest3.Foo}
        self . Foo

        {declaration:TTest3.Foo}
        Foo

    { TWrap1.TTest4 }

    class procedure TWrap1 . TTest4 . Foo:
        // TODO: !Foo2,!Foo3,!FTest4,!FBar,!FOuter
        {completion:Foo,InstanceSize,Create,Self,Bar}
        {completion:Foo,InstanceSize,Create}
        {declaration:TWrap1.TTest4.Foo}
        self . Foo

        {declaration:TWrap1.TTest4.Foo}
        Foo

    procedure TWrap1 . TTest4 . Foo2 ( aArg : T2 ):
        {completion:Foo,Foo2,Foo3,FTest4,Free,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo2,Foo3,FTest4,Free,InstanceSize,Create}
        {declaration:TWrap1.TTest4.Foo}
        self . Foo

        {declaration:TWrap1.TTest4.Foo}
        Foo

    function TWrap1 . TTest4 . Foo3 ( aArg : T2 ) : T2:
        {completion:Foo,Foo2,Foo3,FTest4,Free,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo2,Foo3,FTest4,Free,InstanceSize,Create}
        {declaration:TWrap1.TTest4.Foo}
        self . Foo

        {declaration:TWrap1.TTest4.Foo}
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

    generic class procedure TWrap1 . Foo < P >:
        // TODO: !Foo2,!FBar,!FOuter,!Foo2
        {completion:Foo,Foo1,NoGen,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo1,NoGen,InstanceSize,Create}
        {declaration:TWrap1.NoGen}
        self . NoGen

        {declaration:TWrap1.NoGen}
        NoGen

    generic class procedure TWrap1 . Foo1 < P > ( a : P ):
        // TODO: !Foo2,!FBar,!FOuter,!Foo2
        {completion:Foo,Foo1,NoGen,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo1,NoGen,InstanceSize,Create}
        {declaration:TWrap1.NoGen}
        self . NoGen

        {declaration:TWrap1.NoGen}
        NoGen

    generic procedure TWrap1 . Foo2 < P > ( aArg : P ):
        {completion:Foo,Foo1,Foo2,FBar,FOuter,NoGen,Free,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo1,Foo2,FBar,FOuter,NoGen,Free,InstanceSize,Create}
        {declaration:TWrap1.NoGen}
        self . NoGen

        {declaration:TWrap1.NoGen}
        NoGen

    { TTest5.TInner }

    class procedure TTest5 . TInner . Foo:
        // TODO: !Foo2,!Foo3,!FTest5 , !Fbar
        {completion:Foo,InstanceSize,Create,Self,Bar}
        {completion:Foo,!Fbar,InstanceSize,Create}
        {declaration:TTest5.TInner.Foo}
        self . Foo

        {declaration:TTest5.TInner.Foo}
        Foo

    procedure TTest5 . TInner . Foo2 ( aArg : T2 ):
        // TODO: !Fbar
        {completion:Foo,Foo2,Foo3,FTest5,Free,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo2,Foo3,FTest5,!Fbar,Free,InstanceSize,Create}
        {declaration:TTest5.TInner.Foo}
        self . Foo

        {declaration:TTest5.TInner.Foo}
        Foo

    function TTest5 . TInner . Foo3 ( aArg : T2 ) : T2:
        // TODO: !Fbar
        {completion:Foo,Foo2,Foo3,FTest5,Free,InstanceSize,Create,Self,Bar}
        {completion:Foo,Foo2,Foo3,FTest5,!Fbar,Free,InstanceSize,Create}
        {declaration:TTest5.TInner.Foo}
        self . Foo

        {declaration:TTest5.TInner.Foo}
        Foo
