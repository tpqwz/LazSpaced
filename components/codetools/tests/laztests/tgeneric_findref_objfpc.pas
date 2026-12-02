program tgeneric_findref_objfpc:
    {$Mode objfpc}

    type

        { TBase }

        {#TBase}
        TBase = class:
            FBase : integer
            {#TBase_ProcBase1}
            class procedure ProcBase1
            {#TBase_ProcBase2}
            procedure ProcBase2
            {#TBase_ProcBase3}
            function ProcBase3 : TBase

        { TTest1 }

        {#TTest1}
        TTest1 = class ( TBase ):
            FTest1 : integer
            {#TTest1_Foo}
            class procedure Foo
            {#TTest1_Foo2}
            procedure Foo2

        { TTest2 }

        {TODO: #TTest2}
        {#TTest2_T2}
        generic TTest2 < T2 > = class:
            FTest2 : integer
            {#TTest2_Foo}
            class procedure Foo
            {#TTest2_Foo2}
            procedure Foo2 ( aArg : T2 )
            {#TTest2_Foo3}
            function Foo3 ( aArg : T2 ) : T2

        { TTest2a }

        {TODO: #TTest2a}
        {#TTest2a_T2}
        generic TTest2a < T2 > = class ( TBase ):
            FTest2a : integer
            {#TTest2a_Foo}
            class procedure Foo
            {#TTest2a_Foo2}
            procedure Foo2 ( aArg : T2 )
            {#TTest2a_Foo3}
            function Foo3 ( aArg : T2 ) : T2

        { TTest3 }

        {TODO: #TTest3}
        {TODO: #TTest3_T2}
        generic TTest3 < T2 : TObject > = class:
            FTest3 : integer
            {#TTest3_Foo}
            class procedure Foo
            {#TTest3_Foo2}
            procedure Foo2 ( aArg : T2 )
            {#TTest3_Foo3}
            function Foo3 ( aArg : T2 ) : T2

        { TWrap1 }

        {#TWrap1}
        TWrap1 = class:
            public
            FBar : integer
            public
            type

                { TTest4 }

                {TODO: #TTest4}
                {TODO: #TTest4_T2}
                generic TTest4 < T2 : TObject > = class:
                    FTest4 : integer
                    {#TTest4_Foo}
                    class procedure Foo
                    {#TTest4_Foo2}
                    procedure Foo2 ( aArg : T2 )
                    {#TTest4_Foo3}
                    function Foo3 ( aArg : T2 ) : T2

            public
            FOuter : integer
            {#TWrap1_NoGen}
            class procedure NoGen
            {#TWrap1_Foo}
            generic class procedure Foo < P >
            {#TWrap1_Foo1}
            generic class procedure Foo1 < P > ( a : P )
            {#TWrap1_Foo2}
            generic procedure Foo2 < P > ( aArg : P )

        {TODO: #TTest5}
        {TODO: #TTest5_T2}
        generic TTest5 < T2 : TObject > = class ( TBase ):
            public
            FBar : integer
            public
            type
                {#TInner}
                TInner = class:
                    FTest5 : integer
                    {#TInner_Foo}
                    class procedure Foo
                    {#TInner_Foo2}
                    procedure Foo2 ( aArg : T2 )
                    {#TInner_Foo3}
                    function Foo3 ( aArg : T2 ) : T2

    var
        Bar : integer

        {@TBase}
        gBase : TBase
        {@TTest1}
        gTest1 : TTest1
        {@TTest2}
        gTest2 : specialize TTest2 < TObject >
        {@TTest2a}
        gTest2a : specialize TTest2a < TObject >
        {@TTest3}
        gTest3 : specialize TTest3 < TObject >
        {@TWrap1}
        gWrap1 : TWrap1
        {@TWrap1}
        {@TTest4}
        gTest4 : TWrap1 . specialize TTest4 < TObject >
        {@TTest5}
        gTest5 : specialize TTest5 < TObject >
        {@TTest5}
        gInner : specialize TTest5 < TObject > . TInner

    type
        {@TBase}
        gTBase = TBase
        {@TTest1}
        gTTest1 = TTest1
        {@TTest2}
        gTTest2 = specialize TTest2 < TObject >
        {@TTest2a}
        gTTest2a = specialize TTest2a < TObject >
        {@TTest3}
        gTTest3 = specialize TTest3 < TObject >
        {@TWrap1}
        gTWrap1 = TWrap1
        {@TWrap1}
        {@TTest4}
        gTTest4 = TWrap1 . specialize TTest4 < TObject >
        {@TTest5}
        gTTest5 = specialize TTest5 < TObject >
        {@TTest5}
        gTInner = specialize TTest5 < TObject > . TInner

        { TBase }

    {@TBase}
    {@TBase_ProcBase1}
    class procedure TBase . ProcBase1:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest3_Foo}
        lTest3 . Foo
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TInner_Foo}
        lInner . Foo

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TInner_Foo}
        lTInner ( nil ) . Foo

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TBase}
    {@TBase_ProcBase2}
    procedure TBase . ProcBase2:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TBase_ProcBase2}
        lBase . ProcBase2
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest1_Foo2}
        lTest1 . Foo2
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2_Foo2}
        lTest2 . Foo2 ( nil )
        {@TTest2_Foo3}
        lTest2 . Foo3 ( nil )
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest2a_Foo2}
        lTest2a . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTest2a . Foo3 ( nil )
        {@TTest3_Foo}
        lTest3 . Foo
        {@TTest3_Foo2}
        lTest3 . Foo2 ( nil )
        {@TTest3_Foo3}
        lTest3 . Foo3 ( nil )
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lWrap1 . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lWrap1 . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TTest4_Foo2}
        lTest4 . Foo2 ( nil )
        {@TTest4_Foo3}
        lTest4 . Foo3 ( nil )
        {@TInner_Foo}
        lInner . Foo
        {@TInner_Foo2}
        lInner . Foo2 ( nil )
        {@TInner_Foo3}
        lInner . Foo3 ( nil )

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TBase_ProcBase2}
        lTBase ( nil ) . ProcBase2
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest1_Foo2}
        lTTest1 ( nil ) . Foo2
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2_Foo2}
        lTTest2 ( nil ) . Foo2 ( nil )
        {@TTest2_Foo3}
        lTTest2 ( nil ) . Foo3 ( nil )
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest2a_Foo2}
        lTTest2a ( nil ) . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTTest2a ( nil ) . Foo3 ( nil )
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TTest3_Foo2}
        lTTest3 ( nil ) . Foo2 ( nil )
        {@TTest3_Foo3}
        lTTest3 ( nil ) . Foo3 ( nil )
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lTWrap1 ( nil ) . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lTWrap1 ( nil ) . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TTest4_Foo2}
        lTTest4 ( nil ) . Foo2 ( nil )
        {@TTest4_Foo3}
        lTTest4 ( nil ) . Foo3 ( nil )
        {@TInner_Foo}
        lTInner ( nil ) . Foo
        {@TInner_Foo2}
        lTInner ( nil ) . Foo2 ( nil )
        {@TInner_Foo3}
        lTInner ( nil ) . Foo3 ( nil )

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TBase}
    {@TBase_ProcBase3}
    function TBase . ProcBase3 : TBase:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner

    { TTest1 }

    {@TTest1}
    {@TTest1_Foo}
    class procedure TTest1 . Foo:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest3_Foo}
        lTest3 . Foo
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TInner_Foo}
        lInner . Foo

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TInner_Foo}
        lTInner ( nil ) . Foo

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TTest1}
    {@TTest1_Foo2}
    procedure TTest1 . Foo2:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TBase_ProcBase2}
        lBase . ProcBase2
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest1_Foo2}
        lTest1 . Foo2
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2_Foo2}
        lTest2 . Foo2 ( nil )
        {@TTest2_Foo3}
        lTest2 . Foo3 ( nil )
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest2a_Foo2}
        lTest2a . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTest2a . Foo3 ( nil )
        {@TTest3_Foo}
        lTest3 . Foo
        {@TTest3_Foo2}
        lTest3 . Foo2 ( nil )
        {@TTest3_Foo3}
        lTest3 . Foo3 ( nil )
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lWrap1 . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lWrap1 . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TTest4_Foo2}
        lTest4 . Foo2 ( nil )
        {@TTest4_Foo3}
        lTest4 . Foo3 ( nil )
        {@TInner_Foo}
        lInner . Foo
        {@TInner_Foo2}
        lInner . Foo2 ( nil )
        {@TInner_Foo3}
        lInner . Foo3 ( nil )

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TBase_ProcBase2}
        lTBase ( nil ) . ProcBase2
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest1_Foo2}
        lTTest1 ( nil ) . Foo2
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2_Foo2}
        lTTest2 ( nil ) . Foo2 ( nil )
        {@TTest2_Foo3}
        lTTest2 ( nil ) . Foo3 ( nil )
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest2a_Foo2}
        lTTest2a ( nil ) . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTTest2a ( nil ) . Foo3 ( nil )
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TTest3_Foo2}
        lTTest3 ( nil ) . Foo2 ( nil )
        {@TTest3_Foo3}
        lTTest3 ( nil ) . Foo3 ( nil )
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lTWrap1 ( nil ) . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lTWrap1 ( nil ) . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TTest4_Foo2}
        lTTest4 ( nil ) . Foo2 ( nil )
        {@TTest4_Foo3}
        lTTest4 ( nil ) . Foo3 ( nil )
        {@TInner_Foo}
        lTInner ( nil ) . Foo
        {@TInner_Foo2}
        lTInner ( nil ) . Foo2 ( nil )
        {@TInner_Foo3}
        lTInner ( nil ) . Foo3 ( nil )

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    { TTest2 }

    {@TTest2}
    {@TTest2_Foo}
    class procedure TTest2 . Foo:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
            {@TTest2_T2}
            n : T2
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest3_Foo}
        lTest3 . Foo
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TInner_Foo}
        lInner . Foo

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TInner_Foo}
        lTInner ( nil ) . Foo

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TTest2}
    {@TTest2_Foo2}
    procedure TTest2 . Foo2 ( aArg : T2 ):
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
            {@TTest2_T2}
            n : T2
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TBase_ProcBase2}
        lBase . ProcBase2
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest1_Foo2}
        lTest1 . Foo2
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2_Foo2}
        lTest2 . Foo2 ( nil )
        {@TTest2_Foo3}
        lTest2 . Foo3 ( nil )
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest2a_Foo2}
        lTest2a . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTest2a . Foo3 ( nil )
        {@TTest3_Foo}
        lTest3 . Foo
        {@TTest3_Foo2}
        lTest3 . Foo2 ( nil )
        {@TTest3_Foo3}
        lTest3 . Foo3 ( nil )
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lWrap1 . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lWrap1 . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TTest4_Foo2}
        lTest4 . Foo2 ( nil )
        {@TTest4_Foo3}
        lTest4 . Foo3 ( nil )
        {@TInner_Foo}
        lInner . Foo
        {@TInner_Foo2}
        lInner . Foo2 ( nil )
        {@TInner_Foo3}
        lInner . Foo3 ( nil )

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TBase_ProcBase2}
        lTBase ( nil ) . ProcBase2
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest1_Foo2}
        lTTest1 ( nil ) . Foo2
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2_Foo2}
        lTTest2 ( nil ) . Foo2 ( nil )
        {@TTest2_Foo3}
        lTTest2 ( nil ) . Foo3 ( nil )
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest2a_Foo2}
        lTTest2a ( nil ) . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTTest2a ( nil ) . Foo3 ( nil )
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TTest3_Foo2}
        lTTest3 ( nil ) . Foo2 ( nil )
        {@TTest3_Foo3}
        lTTest3 ( nil ) . Foo3 ( nil )
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lTWrap1 ( nil ) . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lTWrap1 ( nil ) . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TTest4_Foo2}
        lTTest4 ( nil ) . Foo2 ( nil )
        {@TTest4_Foo3}
        lTTest4 ( nil ) . Foo3 ( nil )
        {@TInner_Foo}
        lTInner ( nil ) . Foo
        {@TInner_Foo2}
        lTInner ( nil ) . Foo2 ( nil )
        {@TInner_Foo3}
        lTInner ( nil ) . Foo3 ( nil )

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TTest2}
    {@TTest2_Foo3}
    function TTest2 . Foo3 ( aArg : T2 ) : T2:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner

    { TTest2a }

    {@TTest2a}
    {@TTest2a_Foo}
    class procedure TTest2a . Foo:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
            {@TTest2a_T2}
            n : T2
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest3_Foo}
        lTest3 . Foo
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TInner_Foo}
        lInner . Foo

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TInner_Foo}
        lTInner ( nil ) . Foo

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TTest2a}
    {@TTest2a_Foo2}
    procedure TTest2a . Foo2 ( aArg : T2 ):
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
            {@TTest2a_T2}
            n : T2
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TBase_ProcBase2}
        lBase . ProcBase2
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest1_Foo2}
        lTest1 . Foo2
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2_Foo2}
        lTest2 . Foo2 ( nil )
        {@TTest2_Foo3}
        lTest2 . Foo3 ( nil )
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest2a_Foo2}
        lTest2a . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTest2a . Foo3 ( nil )
        {@TTest3_Foo}
        lTest3 . Foo
        {@TTest3_Foo2}
        lTest3 . Foo2 ( nil )
        {@TTest3_Foo3}
        lTest3 . Foo3 ( nil )
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lWrap1 . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lWrap1 . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TTest4_Foo2}
        lTest4 . Foo2 ( nil )
        {@TTest4_Foo3}
        lTest4 . Foo3 ( nil )
        {@TInner_Foo}
        lInner . Foo
        {@TInner_Foo2}
        lInner . Foo2 ( nil )
        {@TInner_Foo3}
        lInner . Foo3 ( nil )

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TBase_ProcBase2}
        lTBase ( nil ) . ProcBase2
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest1_Foo2}
        lTTest1 ( nil ) . Foo2
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2_Foo2}
        lTTest2 ( nil ) . Foo2 ( nil )
        {@TTest2_Foo3}
        lTTest2 ( nil ) . Foo3 ( nil )
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest2a_Foo2}
        lTTest2a ( nil ) . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTTest2a ( nil ) . Foo3 ( nil )
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TTest3_Foo2}
        lTTest3 ( nil ) . Foo2 ( nil )
        {@TTest3_Foo3}
        lTTest3 ( nil ) . Foo3 ( nil )
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lTWrap1 ( nil ) . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lTWrap1 ( nil ) . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TTest4_Foo2}
        lTTest4 ( nil ) . Foo2 ( nil )
        {@TTest4_Foo3}
        lTTest4 ( nil ) . Foo3 ( nil )
        {@TInner_Foo}
        lTInner ( nil ) . Foo
        {@TInner_Foo2}
        lTInner ( nil ) . Foo2 ( nil )
        {@TInner_Foo3}
        lTInner ( nil ) . Foo3 ( nil )

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TTest2a}
    {@TTest2a_Foo3}
    function TTest2a . Foo3 ( aArg : T2 ) : T2:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner

    { TTest3 }

    {@TTest3}
    {@TTest3_Foo}
    class procedure TTest3 . Foo:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
            {@TTest3_T2}
            n : T2
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest3_Foo}
        lTest3 . Foo
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TInner_Foo}
        lInner . Foo

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TInner_Foo}
        lTInner ( nil ) . Foo

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TTest3}
    {@TTest3_Foo2}
    procedure TTest3 . Foo2 ( aArg : T2 ):
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
            {@TTest3_T2}
            n : T2
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TBase_ProcBase2}
        lBase . ProcBase2
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest1_Foo2}
        lTest1 . Foo2
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2_Foo2}
        lTest2 . Foo2 ( nil )
        {@TTest2_Foo3}
        lTest2 . Foo3 ( nil )
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest2a_Foo2}
        lTest2a . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTest2a . Foo3 ( nil )
        {@TTest3_Foo}
        lTest3 . Foo
        {@TTest3_Foo2}
        lTest3 . Foo2 ( nil )
        {@TTest3_Foo3}
        lTest3 . Foo3 ( nil )
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lWrap1 . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lWrap1 . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TTest4_Foo2}
        lTest4 . Foo2 ( nil )
        {@TTest4_Foo3}
        lTest4 . Foo3 ( nil )
        {@TInner_Foo}
        lInner . Foo
        {@TInner_Foo2}
        lInner . Foo2 ( nil )
        {@TInner_Foo3}
        lInner . Foo3 ( nil )

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TBase_ProcBase2}
        lTBase ( nil ) . ProcBase2
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest1_Foo2}
        lTTest1 ( nil ) . Foo2
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2_Foo2}
        lTTest2 ( nil ) . Foo2 ( nil )
        {@TTest2_Foo3}
        lTTest2 ( nil ) . Foo3 ( nil )
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest2a_Foo2}
        lTTest2a ( nil ) . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTTest2a ( nil ) . Foo3 ( nil )
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TTest3_Foo2}
        lTTest3 ( nil ) . Foo2 ( nil )
        {@TTest3_Foo3}
        lTTest3 ( nil ) . Foo3 ( nil )
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lTWrap1 ( nil ) . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lTWrap1 ( nil ) . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TTest4_Foo2}
        lTTest4 ( nil ) . Foo2 ( nil )
        {@TTest4_Foo3}
        lTTest4 ( nil ) . Foo3 ( nil )
        {@TInner_Foo}
        lTInner ( nil ) . Foo
        {@TInner_Foo2}
        lTInner ( nil ) . Foo2 ( nil )
        {@TInner_Foo3}
        lTInner ( nil ) . Foo3 ( nil )

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TTest3}
    {@TTest3_Foo3}
    function TTest3 . Foo3 ( aArg : T2 ) : T2:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner

    { TWrap1.TTest4 }

    {@TWrap1}
    {@TTest4}
    {@TTest4_Foo}
    class procedure TWrap1 . TTest4 . Foo:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            //lTTest4  = TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            //lTest4:  TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
            {@TTest4_T2}
            n : T2
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest3_Foo}
        lTest3 . Foo
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        //lTest4 .Foo  {@TTest4_Foo}           ;
        {@TInner_Foo}
        lInner . Foo

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        //lTTest4(nil) .Foo  {@TTest4_Foo}           ;
        {@TInner_Foo}
        lTInner ( nil ) . Foo

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TWrap1}
    {@TTest4}
    {@TTest4_Foo2}
    procedure TWrap1 . TTest4 . Foo2 ( aArg : T2 ):
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            //lTTest4  = TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            //lTest4:  TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
            {@TTest4_T2}
            n : T2
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TBase_ProcBase2}
        lBase . ProcBase2
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest1_Foo2}
        lTest1 . Foo2
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2_Foo2}
        lTest2 . Foo2 ( nil )
        {@TTest2_Foo3}
        lTest2 . Foo3 ( nil )
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest2a_Foo2}
        lTest2a . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTest2a . Foo3 ( nil )
        {@TTest3_Foo}
        lTest3 . Foo
        {@TTest3_Foo2}
        lTest3 . Foo2 ( nil )
        {@TTest3_Foo3}
        lTest3 . Foo3 ( nil )
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lWrap1 . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lWrap1 . specialize Foo2 < byte > ( 0 )
        //lTest4 .Foo  {@TTest4_Foo}           ;
        //lTest4 .Foo2 {@TTest4_Foo2} (nil)    ;
        //lTest4 .Foo3 {@TTest4_Foo3} (nil)    ;
        {@TInner_Foo}
        lInner . Foo
        {@TInner_Foo2}
        lInner . Foo2 ( nil )
        {@TInner_Foo3}
        lInner . Foo3 ( nil )

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TBase_ProcBase2}
        lTBase ( nil ) . ProcBase2
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest1_Foo2}
        lTTest1 ( nil ) . Foo2
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2_Foo2}
        lTTest2 ( nil ) . Foo2 ( nil )
        {@TTest2_Foo3}
        lTTest2 ( nil ) . Foo3 ( nil )
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest2a_Foo2}
        lTTest2a ( nil ) . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTTest2a ( nil ) . Foo3 ( nil )
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TTest3_Foo2}
        lTTest3 ( nil ) . Foo2 ( nil )
        {@TTest3_Foo3}
        lTTest3 ( nil ) . Foo3 ( nil )
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lTWrap1 ( nil ) . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lTWrap1 ( nil ) . specialize Foo2 < byte > ( 0 )
        //  lTTest4(nil) .Foo  {@TTest4_Foo}           ;
        //  lTTest4(nil) .Foo2 {@TTest4_Foo2} (nil)    ;
        //  lTTest4(nil) .Foo3 {@TTest4_Foo3} (nil)    ;
        {@TInner_Foo}
        lTInner ( nil ) . Foo
        {@TInner_Foo2}
        lTInner ( nil ) . Foo2 ( nil )
        {@TInner_Foo3}
        lTInner ( nil ) . Foo3 ( nil )

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TWrap1}
    {@TTest4}
    {@TTest4_Foo3}
    function TWrap1 . TTest4 . Foo3 ( aArg : T2 ) : T2:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            //lTTest4  = TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            //lTest4:  TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner

    { TWrap1 }

    {@TWrap1}
    {@TWrap1_NoGen}
    class procedure TWrap1 . NoGen:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            //lTTest4  = TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            //lTest4:  TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest3_Foo}
        lTest3 . Foo
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        //lTest4 .Foo  {@TTest4_Foo}           ;
        {@TInner_Foo}
        lInner . Foo

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        //lTTest4(nil) .Foo  {@TTest4_Foo}           ;
        {@TInner_Foo}
        lTInner ( nil ) . Foo

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TWrap1}
    {@TWrap1_Foo}
    generic class procedure TWrap1 . Foo < P >:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            //lTTest4  = TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            //lTest4:  TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest3_Foo}
        lTest3 . Foo
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        //lTest4 .Foo  {@TTest4_Foo}           ;
        {@TInner_Foo}
        lInner . Foo

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        //lTTest4(nil) .Foo  {@TTest4_Foo}           ;
        {@TInner_Foo}
        lTInner ( nil ) . Foo

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TWrap1}
    {@TWrap1_Foo1}
    generic class procedure TWrap1 . Foo1 < P > ( a : P ):
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            //lTTest4  = TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            //lTest4:  TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest3_Foo}
        lTest3 . Foo
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        //lTest4 .Foo  {@TTest4_Foo}           ;
        {@TInner_Foo}
        lInner . Foo

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        //lTTest4(nil) .Foo  {@TTest4_Foo}           ;
        {@TInner_Foo}
        lTInner ( nil ) . Foo

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TWrap1}
    {@TWrap1_Foo2}
    generic procedure TWrap1 . Foo2 < P > ( aArg : P ):
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            //lTTest4  = TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            //lTest4:  TWrap1{@TWrap1}.specialize TTest4{@TTest4}<TObject>;
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TBase_ProcBase2}
        lBase . ProcBase2
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest1_Foo2}
        lTest1 . Foo2
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2_Foo2}
        lTest2 . Foo2 ( nil )
        {@TTest2_Foo3}
        lTest2 . Foo3 ( nil )
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest2a_Foo2}
        lTest2a . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTest2a . Foo3 ( nil )
        {@TTest3_Foo}
        lTest3 . Foo
        {@TTest3_Foo2}
        lTest3 . Foo2 ( nil )
        {@TTest3_Foo3}
        lTest3 . Foo3 ( nil )
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lWrap1 . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lWrap1 . specialize Foo2 < byte > ( 0 )
        //lTest4 .Foo  {@TTest4_Foo}           ;
        //lTest4 .Foo2 {@TTest4_Foo2} (nil)    ;
        //lTest4 .Foo3 {@TTest4_Foo3} (nil)    ;
        {@TInner_Foo}
        lInner . Foo
        {@TInner_Foo2}
        lInner . Foo2 ( nil )
        {@TInner_Foo3}
        lInner . Foo3 ( nil )

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TBase_ProcBase2}
        lTBase ( nil ) . ProcBase2
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest1_Foo2}
        lTTest1 ( nil ) . Foo2
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2_Foo2}
        lTTest2 ( nil ) . Foo2 ( nil )
        {@TTest2_Foo3}
        lTTest2 ( nil ) . Foo3 ( nil )
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest2a_Foo2}
        lTTest2a ( nil ) . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTTest2a ( nil ) . Foo3 ( nil )
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TTest3_Foo2}
        lTTest3 ( nil ) . Foo2 ( nil )
        {@TTest3_Foo3}
        lTTest3 ( nil ) . Foo3 ( nil )
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lTWrap1 ( nil ) . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lTWrap1 ( nil ) . specialize Foo2 < byte > ( 0 )
        //lTTest4(nil) .Foo  {@TTest4_Foo}           ;
        //lTTest4(nil) .Foo2 {@TTest4_Foo2} (nil)    ;
        //lTTest4(nil) .Foo3 {@TTest4_Foo3} (nil)    ;
        {@TInner_Foo}
        lTInner ( nil ) . Foo
        {@TInner_Foo2}
        lTInner ( nil ) . Foo2 ( nil )
        {@TInner_Foo3}
        lTInner ( nil ) . Foo3 ( nil )

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    { TTest5.TInner }

    {@TTest5}
    {@TInner}
    {@TInner_Foo}
    class procedure TTest5 . TInner . Foo:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
            {@TTest5_T2}
            n : T2
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest3_Foo}
        lTest3 . Foo
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TInner_Foo}
        lInner . Foo

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TInner_Foo}
        lTInner ( nil ) . Foo

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TTest5}
    {@TInner}
    {@TInner_Foo2}
    procedure TTest5 . TInner . Foo2 ( aArg : T2 ):
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
            {@TTest5_T2}
            n : T2
        {@TBase_ProcBase1}
        lBase . ProcBase1
        {@TBase_ProcBase2}
        lBase . ProcBase2
        {@TTest1_Foo}
        lTest1 . Foo
        {@TTest1_Foo2}
        lTest1 . Foo2
        {@TTest2_Foo}
        lTest2 . Foo
        {@TTest2_Foo2}
        lTest2 . Foo2 ( nil )
        {@TTest2_Foo3}
        lTest2 . Foo3 ( nil )
        {@TTest2a_Foo}
        lTest2a . Foo
        {@TTest2a_Foo2}
        lTest2a . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTest2a . Foo3 ( nil )
        {@TTest3_Foo}
        lTest3 . Foo
        {@TTest3_Foo2}
        lTest3 . Foo2 ( nil )
        {@TTest3_Foo3}
        lTest3 . Foo3 ( nil )
        {@TWrap1_NoGen}
        lWrap1 . NoGen
        {@TWrap1_Foo}
        lWrap1 . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lWrap1 . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lWrap1 . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTest4 . Foo
        {@TTest4_Foo2}
        lTest4 . Foo2 ( nil )
        {@TTest4_Foo3}
        lTest4 . Foo3 ( nil )
        {@TInner_Foo}
        lInner . Foo
        {@TInner_Foo2}
        lInner . Foo2 ( nil )
        {@TInner_Foo3}
        lInner . Foo3 ( nil )

        {@TBase_ProcBase1}
        lTBase ( nil ) . ProcBase1
        {@TBase_ProcBase2}
        lTBase ( nil ) . ProcBase2
        {@TTest1_Foo}
        lTTest1 ( nil ) . Foo
        {@TTest1_Foo2}
        lTTest1 ( nil ) . Foo2
        {@TTest2_Foo}
        lTTest2 ( nil ) . Foo
        {@TTest2_Foo2}
        lTTest2 ( nil ) . Foo2 ( nil )
        {@TTest2_Foo3}
        lTTest2 ( nil ) . Foo3 ( nil )
        {@TTest2a_Foo}
        lTTest2a ( nil ) . Foo
        {@TTest2a_Foo2}
        lTTest2a ( nil ) . Foo2 ( nil )
        {@TTest2a_Foo3}
        lTTest2a ( nil ) . Foo3 ( nil )
        {@TTest3_Foo}
        lTTest3 ( nil ) . Foo
        {@TTest3_Foo2}
        lTTest3 ( nil ) . Foo2 ( nil )
        {@TTest3_Foo3}
        lTTest3 ( nil ) . Foo3 ( nil )
        {@TWrap1_NoGen}
        lTWrap1 ( nil ) . NoGen
        {@TWrap1_Foo}
        lTWrap1 ( nil ) . specialize Foo < byte > ( )
        {@TWrap1_Foo1}
        lTWrap1 ( nil ) . specialize Foo1 < byte > ( 0 )
        {@TWrap1_Foo2}
        lTWrap1 ( nil ) . specialize Foo2 < byte > ( 0 )
        {@TTest4_Foo}
        lTTest4 ( nil ) . Foo
        {@TTest4_Foo2}
        lTTest4 ( nil ) . Foo2 ( nil )
        {@TTest4_Foo3}
        lTTest4 ( nil ) . Foo3 ( nil )
        {@TInner_Foo}
        lTInner ( nil ) . Foo
        {@TInner_Foo2}
        lTInner ( nil ) . Foo2 ( nil )
        {@TInner_Foo3}
        lTInner ( nil ) . Foo3 ( nil )

        {@TTest2}
        {@TTest2_Foo}
        specialize TTest2 < TObject > . Foo
        {@TTest2a}
        {@TTest2a_Foo}
        specialize TTest2a < TObject > . Foo
        {@TTest3}
        {@TTest3_Foo}
        specialize TTest3 < TObject > . Foo
        {@TWrap1}
        {@TWrap1_Foo}
        TWrap1 . specialize Foo < byte >
        {@TWrap1}
        {@TTest4}
        {@TTest4_Foo}
        TWrap1 . specialize TTest4 < TObject > . Foo
        {@TTest5}
        {@TInner_Foo}
        specialize TTest5 < TObject > . TInner . Foo

    {@TTest5}
    {@TInner}
    {@TInner_Foo3}
    function TTest5 . TInner . Foo3 ( aArg : T2 ) : T2:
        type
            {@TBase}
            lTBase = TBase
            {@TTest1}
            lTTest1 = TTest1
            {@TTest2}
            lTTest2 = specialize TTest2 < TObject >
            {@TTest2a}
            lTTest2a = specialize TTest2a < TObject >
            {@TTest3}
            lTTest3 = specialize TTest3 < TObject >
            {@TWrap1}
            lTWrap1 = TWrap1
            {@TWrap1}
            {@TTest4}
            lTTest4 = TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTTest5 = specialize TTest5 < TObject >
            {@TTest5}
            lTInner = specialize TTest5 < TObject > . TInner
        var
            {@TBase}
            lBase : TBase
            {@TTest1}
            lTest1 : TTest1
            {@TTest2}
            lTest2 : specialize TTest2 < TObject >
            {@TTest2a}
            lTest2a : specialize TTest2a < TObject >
            {@TTest3}
            lTest3 : specialize TTest3 < TObject >
            {@TWrap1}
            lWrap1 : TWrap1
            {@TWrap1}
            {@TTest4}
            lTest4 : TWrap1 . specialize TTest4 < TObject >
            {@TTest5}
            lTest5 : specialize TTest5 < TObject >
            {@TTest5}
            lInner : specialize TTest5 < TObject > . TInner
