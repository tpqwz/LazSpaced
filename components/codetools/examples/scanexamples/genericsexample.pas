program GenericExamples:

    {$mode objfpc}
    {$H+}

    // generics
    type
        generic TArr < T > = array [ 0 .. 2 ] of T
        generic TProc < T > = procedure ( Arg : T )
        generic TRecG < T > = record:
            F : T
        TGenericArray < T > = array of T
        IGenericInterface < T > = interface:
            function DoSomething ( Arg : T ) : T
        TGenericClass < T1 , T2 > = class ( TInterfacedObject , IGenericInterface < T1 > ):
            F : T2
            type
                Intf = IGenericInterface < Integer >
            function DoSomething ( Arg : T1 ) : T2
            function Test ( Arg : Intf ) : Intf

        generic TGen < _T > = class:
            public
            type
                T_TArray = array of _T
            private
            var w : T_TArray
            public
            constructor Create ( Value : _T )

    const
        RecLongInt : TRecG < longint > = ( F : 0 )

    var
        ArraySpecialize : TGenericArray < Integer >
        ClassSpecialize : TGenericClass < Integer , String >

    function TGenericClass . DoSomething ( Arg : T1 ) : T2:

    FooInt := TGenericClass < Integer , String > . Create
