program bug28989:
    {$Mode objfpc}
    type
        T3 = record:
            Var1 : Integer
            Var2 : Integer

        generic T1 < T > = object:
            type
                T2 = record:
                    TestVar2 : T
            var TestVar1 : T

        TTest1 = specialize T1 < T3 >

    var
        testing : TTest1
        testing2 : TTest1 . T2

    {completion:var1,var2}
    testing . TestVar1 .
    //CTRL-Space shows Var1 and Var2
    {completion:var1,var2}
    testing2 . TestVar2 .
    //CTRL-Space shows error: illegal qualifier . found
