program tspecialize_inline:
    {$mode ObjFPC}
    {$H+}
    {$Interfaces CORBA}

    (*
  Access fields/members in specialized generics, with NO named type for
  the specialization.

  specialize TGen<T>.Something
  specialize TGen<T1, T2>.Something
  Prefix.specialize TGen<T1, T2>.Something

  * Context
    The specialize can be
    * for class/interface/object
      - a base class (class/interface/object)
      - an interface in the ancestor list
      - a type for a field, property, var, other type (alias)
      - method param-type / result
    * generic procedure
      - generic procedure/function param-type / result
    * other
      - normal source (begin ... end)

  * Something can be
    - simple field (fixed type)
    - generic field: FSomeThing: T;
      a sub-field in the type T
    - sub-field in ancestor on type from Gen-Param (passed to ancestor)


  * Nested SomeThing
    when something comes from T
    then T itself may be specialized (inline / without type name)



  TODO: partial code
    specialize TFoo|  // missing <...> // or stopping/error anywhere inside <>

*)

    uses u_specialize_inline

    type
        generic TGenClassCommon < T > = class:
            F : T

        generic TGenMain1 < A > = class:
            public
            type
                TX = A
        // not used

        TClassMain1 = class:
            FM1 : integer
            //procedure Foo(a:byte); virtual; abstract;
            class procedure CallM1; virtual; abstract;
            public
            const C1 = 99
            public
            type
                TM1 = byte
            private
            type
                generic TGenMain1 < A > = class:
                    F : A
                    public
                    type
                        TX = A

        // just a 2nd declaration, to make sure params aren't mixed up along the way
        TClassMain1Dummy = class:
            FM1 : integer
            class procedure CallM2; virtual; abstract;
            public
            type
                TM1 = byte
                generic TGenMain1 < A > = class:
                    F : A

        { TTest_ClassA }

        {completion:TClassMain1;TClassMain1Dummy;u_specialize_inline;TGenClassA;!FDataA}
        {declaration:u_specialize_inline.TGenClassA}
        {declaration:TClassMain1}
        {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        {declaration:u_specialize_inline.TGenClassA.TTypeA}
        TTest_ClassA = class ( specialize TGenClassA < TClassMain1 > . TTypeA ):
            public
            {completion:TClassMain1;TClassMain1Dummy;u_specialize_inline;TTest_ClassA;!FDataA}
            {declaration:u_specialize_inline.TGenClassA}
            {completion:TClassMain1;TClassMain1Dummy;u_specialize_inline;TTest_ClassA;!FDataA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            FBaseData : specialize TGenClassA < TClassMain1 > . TTypeA
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {completion:TM1;TGenMain1;!TSelf;!TNestClassA;!FDataA}
            {declaration:TClassMain1.TM1}
            FBaseData2 : specialize TGenClassA < TClassMain1 > . TTypeA . TM1
            {declaration:u_specialize_inline.TGenClassA}
            {completion:TClassMain1;TClassMain1Dummy;u_specialize_inline;TTest_ClassA;!FDataA}
            {declaration:tspecialize_inline}
            {completion:TClassMain1;TClassMain1Dummy}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {completion:TM1;TGenMain1;!TSelf;!TNestClassA;!FDataA}
            {declaration:TClassMain1.TM1}
            FBaseData2a : specialize TGenClassA < tspecialize_inline . TClassMain1 > . TTypeA . TM1
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TSelf}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            FBaseData3 : specialize TGenClassA < TClassMain1 > . TSelf . TTypeA
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TSelf}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {completion:TM1;TGenMain1;!TSelf;!TNestClassA;!FDataA}
            {declaration:TClassMain1.TM1}
            FBaseData4 : specialize TGenClassA < TClassMain1 > . TSelf . TTypeA . TM1
            {completion:FM1;FBaseData;FBaseData4;!FDataA;!FNestDataA}
            {declaration:TClassMain1.FM1}
            property M1 : integer read FM1
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {completion:FBaseData;FBaseData4;!FDataA;!FNestDataA}
            {declaration:TTest_ClassA.FBaseData}
            property M2 : specialize TGenClassA < TClassMain1 > . TTypeA read FBaseData
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            function PM ( a : specialize TGenClassA < TClassMain1 > . TTypeA ) : specialize TGenClassA < TClassMain1 > . TTypeA

    {declaration:u_specialize_inline.TGenClassA}
    {declaration:TClassMain1}
    {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
    {declaration:u_specialize_inline.TGenClassA.TTypeA}
    function TTest_ClassA . PM ( a : specialize TGenClassA < TClassMain1 > . TTypeA ) : specialize TGenClassA < TClassMain1 > . TTypeA:
        type
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            LType1 = specialize TGenClassA < TClassMain1 > . TTypeA
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TSelf}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            LType2 = type specialize TGenClassA < TClassMain1 > . TSelf . TTypeA
        const
            n = nil
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {declaration:TTest_ClassA.PM.n}
            LConst1 : specialize TGenClassA < TClassMain1 > . TTypeA = n
        var
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {declaration:TTest_ClassA.PM.n}
            Local1 : specialize TGenClassA < TClassMain1 > . TTypeA = n
            c : word
        {declaration:TTest_ClassA.PM.a}
        {declaration:TTest_ClassA.PM.n}
        a := n

        {completion:FM1;!FDataA}
        {declaration:TClassMain1.FM1}
        a . FM1 := 1

        {declaration:TTest_ClassA.PM.n}
        result := n

        {completion:FM1;!FDataA}
        { TODO: declaration:TClassMain1.FM1}
        result . FM1 := 1

        {completion:FM1;!FDataA}
        {declaration:TClassMain1.FM1}
        FBaseData . FM1 := 1

        {completion:FBaseData;FBaseData2;FBaseData4;M1;M2;PM;!FDataA}
        {completion:FM1;!FDataA}
        {declaration:TClassMain1.FM1}
        {declaration:TClassMain1.TM1}
        self . FBaseData . FM1 := TM1 ( 1 )

        {completion:FM1;!FDataA}
        {declaration:TClassMain1.FM1}
        FBaseData3 . FM1 := 1

        {completion:FM1;!FDataA}
        {declaration:TClassMain1.FM1}
        {declaration:TTest_ClassA.M2}
        {completion:FM1;!FDataA}
        {declaration:TClassMain1.FM1}
        Local1 . FM1 := M2 . FM1

        { TODO: guesstype:}
        {completion:FBaseData;FBaseData2;FBaseData4;M1;M2;PM;!FDataA}
        {declaration:TTest_ClassA.PM}
        Local1 := PM ( LConst1 )

        {declaration:u_specialize_inline.TGenClassA}
        {declaration:TClassMain1}
        {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        {declaration:u_specialize_inline.TGenClassA.TTypeA}
        {declaration:TTest_ClassA.PM.n}
        Local1 := specialize TGenClassA < TClassMain1 > . TTypeA ( n )

        {completion:FM1;!FDataA}
        {declaration:TClassMain1.FM1}
        c := PM ( nil ) . FM1

        {declaration:u_specialize_inline.TGenClassA}
        {declaration:TClassMain1}
        {completion:P1;TTypeA;TSelf;TNestClassA;!TNestTypeA}
        {declaration:u_specialize_inline.TGenClassA.P1}
        {declaration:TTest_ClassA.PM.n}
        specialize TGenClassA < TClassMain1 > . P1 ( n )

        {declaration:u_specialize_inline.TGenClassA}
        {declaration:TClassMain1}
        {completion:P1;TTypeA;TSelf;TNestClassA;!TNestTypeA}
        {declaration:u_specialize_inline.TGenClassA.TTypeA}
        { TODO: completion:CallM1;Create;!FDataA}
        { TODO: declaration:TClassMain1.CallM1}
        specialize TGenClassA < TClassMain1 > . TTypeA . CallM1

    type

        {completion:TGenClassA;TGenClassB;!TNestTypeA}
        {declaration:u_specialize_inline.TGenClassA}
        {declaration:tspecialize_inline}
        {completion:TClassMain1;TClassMain1Dummy;TTest_ClassA;!FDataA}
        // TODO: !TGenClassA;!TGenClassB;
        {declaration:TClassMain1}
        {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        {declaration:u_specialize_inline.TGenClassA.TTypeA}
        TTest_ClassA1 = class ( u_specialize_inline . specialize TGenClassA < tspecialize_inline . TClassMain1 > . TTypeA ):
            public
            type
                {declaration:u_specialize_inline.TGenClassA}
                {declaration:TClassMain1}
                {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
                {declaration:u_specialize_inline.TGenClassA.TTypeA}
                {declaration:TClassMain1.TM1}
                TList = array of specialize TGenClassA < TClassMain1 > . TTypeA . TM1

                {declaration:u_specialize_inline.TGenClassA}
                {declaration:TClassMain1}
                {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
                {declaration:u_specialize_inline.TGenClassA.TTypeA}
                {declaration:TClassMain1.TM1}
                TSet = set of specialize TGenClassA < TClassMain1 > . TTypeA . TM1

                (*
      TRange =
        specialize
        TGenClassA   { declaration:u_specialize_inline.TGenClassA}
        <TClassMain1 { declaration:TClassMain1}
        >
        .            { completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        TTypeA       { declaration:u_specialize_inline.TGenClassA.TTypeA}
        .
        C1           { declaration:TClassMain1.C1}
        ..
        high(specialize
        TGenClassA   { declaration:u_specialize_inline.TGenClassA}
        <TClassMain1 { declaration:TClassMain1}
        >
        .            { completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        TTypeA       { declaration:u_specialize_inline.TGenClassA.TTypeA}
        .
        TM1          { declaration:TClassMain1.TM1}
        )
        ;
//*)
            public
            {completion:TClassMain1;TClassMain1Dummy;u_specialize_inline;TTest_ClassA;!FDataA}
            {declaration:u_specialize_inline.TGenClassA}
            {completion:TClassMain1;TClassMain1Dummy;u_specialize_inline;TTest_ClassA;!FDataA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            FBaseData : specialize TGenClassA < TClassMain1 > . TTypeA
            property M1 : integer read FM1
            {declaration:tspecialize_inline.u_specialize_inline}
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:tspecialize_inline}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TSelf}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            function PM ( a : u_specialize_inline . specialize TGenClassA < tspecialize_inline . TClassMain1 > . TTypeA ; const b , c : specialize TGenClassA < specialize TGenClassA < TClassMain1 > > . TSelf . TTypeA ) : specialize TGenClassA < TClassMain1 > . TTypeA

    {declaration:TTest_ClassA1.PM}
    {declaration:tspecialize_inline.u_specialize_inline}
    {declaration:u_specialize_inline.TGenClassA}
    {declaration:tspecialize_inline}
    {declaration:TClassMain1}
    {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
    {declaration:u_specialize_inline.TGenClassA.TTypeA}
    {declaration:u_specialize_inline.TGenClassA}
    {declaration:u_specialize_inline.TGenClassA}
    {declaration:TClassMain1}
    {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
    {declaration:u_specialize_inline.TGenClassA.TSelf}
    {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
    {declaration:u_specialize_inline.TGenClassA.TTypeA}
    {declaration:u_specialize_inline.TGenClassA}
    {declaration:TClassMain1}
    {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
    {declaration:u_specialize_inline.TGenClassA.TTypeA}
    function TTest_ClassA1 . PM ( a : u_specialize_inline . specialize TGenClassA < tspecialize_inline . TClassMain1 > . TTypeA ; const b , c : specialize TGenClassA < specialize TGenClassA < TClassMain1 > > . TSelf . TTypeA ) : specialize TGenClassA < TClassMain1 > . TTypeA:
        type
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {declaration:TClassMain1.TM1}
            TLocalList = array of specialize TGenClassA < TClassMain1 > . TTypeA . TM1

            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {declaration:TClassMain1.TM1}
            TLocalSet = set of specialize TGenClassA < TClassMain1 > . TTypeA . TM1

            (*
      TLocalRange =
        specialize
        TGenClassA   {declaration:u_specialize_inline.TGenClassA}
        <TClassMain1 {declaration:TClassMain1}
        >
        .            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        TTypeA       {declaration:u_specialize_inline.TGenClassA.TTypeA}
        .
        C1           {declaration:TClassMain1.C1}
        ..
        high(specialize
        TGenClassA   {declaration:u_specialize_inline.TGenClassA}
        <TClassMain1 {declaration:TClassMain1}
        >
        .            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        TTypeA       {declaration:u_specialize_inline.TGenClassA.TTypeA}
        .
        TM1          {declaration:TClassMain1.TM1}
        )
        ;
//*)
        const
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {declaration:TClassMain1.TM1}
            TConstList : array of specialize TGenClassA < TClassMain1 > . TTypeA . TM1 = ( )

            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {declaration:TClassMain1.TM1}
            TConstSet : set of specialize TGenClassA < TClassMain1 > . TTypeA . TM1 = [ ]

            (*
      TConstRange :
        specialize
        TGenClassA   {declaration:u_specialize_inline.TGenClassA}
        <TClassMain1 {declaration:TClassMain1}
        >
        .            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        TTypeA       {declaration:u_specialize_inline.TGenClassA.TTypeA}
        .
        C1           {declaration:TClassMain1.C1}
        ..
        high(specialize
        TGenClassA   {declaration:u_specialize_inline.TGenClassA}
        <TClassMain1 {declaration:TClassMain1}
        >
        .            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        TTypeA       {declaration:u_specialize_inline.TGenClassA.TTypeA}
        .
        TM1          {declaration:TClassMain1.TM1}
        )
        =1
        ;
//*)
        var
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {declaration:TClassMain1.TM1}
            TVarList : array of specialize TGenClassA < TClassMain1 > . TTypeA . TM1 = ( )

            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            {declaration:TClassMain1.TM1}
            TVarSet : set of specialize TGenClassA < TClassMain1 > . TTypeA . TM1 = [ ]

            (*
      TVarRange :
        specialize
        TGenClassA   {declaration:u_specialize_inline.TGenClassA}
        <TClassMain1 {declaration:TClassMain1}
        >
        .            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        TTypeA       {declaration:u_specialize_inline.TGenClassA.TTypeA}
        .
        C1           {declaration:TClassMain1.C1}
        ..
        high(specialize
        TGenClassA   {declaration:u_specialize_inline.TGenClassA}
        <TClassMain1 {declaration:TClassMain1}
        >
        .            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        TTypeA       {declaration:u_specialize_inline.TGenClassA.TTypeA}
        .
        TM1          {declaration:TClassMain1.TM1}
        )
        =1
        ;
//*)

    type
        {declaration:u_specialize_inline.TGenClassA}
        {declaration:u_specialize_inline.TGenClassB}
        {declaration:TClassMain1}
        {declaration:TClassMain1Dummy}
        {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        {declaration:u_specialize_inline.TGenClassA.TTypeA}
        // TTypeA = base = TGenClassB(TClassMain1)
        //TODO: completion after specialize keyword
        {declaration!:TClassMain1.TGenMain1}
        TTest_B = specialize TGenClassA < specialize TGenClassB < TClassMain1 , TClassMain1Dummy > > . TTypeA . specialize TGenMain1 < byte >

        {declaration:u_specialize_inline.TGenClassA}
        {declaration:u_specialize_inline.TGenClassB}
        {declaration:TClassMain1}
        {declaration:TClassMain1Dummy}
        {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        {declaration:u_specialize_inline.TGenClassA.TTypeA}
        // TTypeA = base = TGenClassB(TClassMain1)
        TTest_ClassB = class ( specialize TGenClassA < specialize TGenClassB < TClassMain1 , TClassMain1Dummy > > . TTypeA ):
            public
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:u_specialize_inline.TGenClassB}
            {declaration:TClassMain1}
            {declaration:TClassMain1Dummy}
            {completion:TTypeB1;TTypeB2;P1;TSelf;TNestClassB;TM1;!TNestClassA;!TTypeA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassB.TSelf}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            FMe : specialize TGenClassA < specialize TGenClassB < TClassMain1 , TClassMain1Dummy > . TSelf > . TTypeA
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:u_specialize_inline.TGenClassB}
            {declaration:TClassMain1}
            {declaration:TClassMain1Dummy}
            {completion:TTypeB1;TTypeB2;P1;TSelf;TNestClassB;TM1;!TNestClassA;!TTypeA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassB.TSelf}
            {completion:TTypeB1;TTypeB2;P1;TSelf;TNestClassB;TM1;!TNestClassA;!TTypeA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassB.TSelf}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TSelf}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            FMe2 : specialize TGenClassA < specialize TGenClassB < TClassMain1 , TClassMain1Dummy > . TSelf . TSelf > . TSelf . TTypeA

            {declaration:TClassMain1.FM1}
            property M1 : integer read FM1
            {declaration:u_specialize_inline.TGenClassB.FDataA}
            property M2 : TTypeB2 read FDataA
            // Make the name specialize
            // TTypeA = base = TGenClassB(TClassMain1)
            {declaration:TTest_ClassB.FMe}
            property specialize : specialize TGenClassA < specialize TGenClassB < TClassMain1 , TClassMain1Dummy > > . TTypeA read FMe
            {declaration:u_specialize_inline.TGenClassE}
            {declaration:u_specialize_inline.TGenParamWrapperClassC}
            {declaration:u_specialize_inline.TGenClassD}
            {declaration:u_specialize_inline.TGenParamWrapperClassC}
            {declaration:TClassMain1}
            {completion:TTypeD}
            {declaration:u_specialize_inline.TGenClassD.TTypeD}
            {completion:u_specialize_inline.TGenClassE.TTypeD,!u_specialize_inline.TGenClassD.TTypeD}
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:u_specialize_inline.TGenClassB}
            {declaration:TClassMain1}
            {declaration:TClassMain1Dummy}
            // TTypeA = base = TGenClassB(TClassMain1)
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            function PM ( a : specialize TGenClassE < TGenParamWrapperClassC , specialize TGenClassD < TGenParamWrapperClassC , TClassMain1 > . TTypeD > . TSelf ) : specialize TGenClassA < specialize TGenClassB < TClassMain1 , TClassMain1Dummy > > . TTypeA

    {completion:PM;P1;CallM1}
    {declaration:u_specialize_inline.TGenClassE}
    {declaration:u_specialize_inline.TGenParamWrapperClassC}
    {declaration:u_specialize_inline.TGenClassD}
    {declaration:u_specialize_inline.TGenParamWrapperClassC}
    {declaration:TClassMain1}
    {completion:TTypeD}
    {declaration:u_specialize_inline.TGenClassD.TTypeD}
    {completion:u_specialize_inline.TGenClassE.TTypeD,!u_specialize_inline.TGenClassD.TTypeD}
    {declaration:u_specialize_inline.TGenClassA}
    {declaration:u_specialize_inline.TGenClassB}
    {declaration:TClassMain1}
    {declaration:TClassMain1Dummy}
    // TTypeA = base = TGenClassB(TClassMain1)
    {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
    {declaration:u_specialize_inline.TGenClassA.TTypeA}
    function TTest_ClassB . PM ( a : specialize TGenClassE < TGenParamWrapperClassC , specialize TGenClassD < TGenParamWrapperClassC , TClassMain1 > . TTypeD > . TSelf ) : specialize TGenClassA < specialize TGenClassB < TClassMain1 , TClassMain1Dummy > > . TTypeA:

    type

        {declaration:u_specialize_inline.TGenClassB}
        {declaration:u_specialize_inline.TGenClassA}
        {declaration:TClassMain1}
        {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        {declaration:u_specialize_inline.TGenClassA.TTypeA}
        // base = TClassMain1
        {declaration:TClassMain1Dummy}
        {completion:TTypeB1;TTypeB2;P1;TSelf;TNestClassB;TM1;!TNestClassA;!TTypeA;!TNestTypeA}
        {declaration:u_specialize_inline.TGenClassB.TNestClassB}
        // base is TClassMain1
        TTest_ClassB2 = class ( specialize TGenClassB < specialize TGenClassA < TClassMain1 > . TTypeA , TClassMain1Dummy > . TNestClassB ):
            public
            {declaration:TClassMain1.TGenMain1}
            {declaration:u_specialize_inline.TGenClassB.TNestClassB.TSelf}
            {completion:TX}
            {declaration:TClassMain1.TGenMain1.TX}
            {completion:TSelf;TM1}
            {declaration:TClassMain1.TM1}
            FFoo : specialize TGenMain1 < TSelf > . TX . TM1
            {declaration:u_specialize_inline.TGenClassB}
            {declaration:u_specialize_inline.TGenClassA}
            {declaration:TClassMain1}
            {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            // base = TClassMain1
            {completion:TTypeB1;TTypeB2;P1;TSelf;TNestClassB;TM1;!TNestClassA;!TTypeA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassB.TNestClassB}
            FMe : specialize TGenClassB < specialize TGenClassA < TClassMain1 > . TTypeA , TClassMain1Dummy > . TNestClassB
            property M1 : integer read FM1
            // base = TClassMain1
            property Me : specialize TGenClassB < specialize TGenClassA < TClassMain1 > . TTypeA , TClassMain1Dummy > . TNestClassB read FMe
            // Make the name specialize
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            // base = TClassMain1
            {declaration:u_specialize_inline.TGenClassB.TNestClassB}
            {declaration:u_specialize_inline.TGenClassA.TTypeA}
            // base = TClassMain1
            {completion:TTypeB1;TTypeB2;P1;TSelf;TNestClassB;TM1;!TNestClassA;!TTypeA;!TNestTypeA}
            {declaration:u_specialize_inline.TGenClassB.TNestClassB}
            function PM ( specialize : specialize TGenClassB < specialize TGenClassA < TClassMain1 > . TTypeA , TClassMain1Dummy > . TNestClassB ) : specialize TGenClassB < specialize TGenClassA < TClassMain1 > . TTypeA , TClassMain1Dummy > . TNestClassB

    {declaration:u_specialize_inline.TGenClassA.TTypeA}
    // base = TClassMain1
    {declaration:u_specialize_inline.TGenClassB.TNestClassB}
    {declaration:u_specialize_inline.TGenClassA.TTypeA}
    // base = TClassMain1
    {completion:TTypeB1;TTypeB2;P1;TSelf;TNestClassB;TM1;!TNestClassA;!TTypeA;!TNestTypeA}
    {declaration:u_specialize_inline.TGenClassB.TNestClassB}
    function TTest_ClassB2 . PM ( specialize : specialize TGenClassB < specialize TGenClassA < TClassMain1 > . TTypeA , TClassMain1Dummy > . TNestClassB ) : specialize TGenClassB < specialize TGenClassA < TClassMain1 > . TTypeA , TClassMain1Dummy > . TNestClassB:
        {completion:FNestDataB;FM1}
        {declaration:u_specialize_inline.TGenClassB.TNestClassB.FNestDataB}
        FNestDataB := nil

    type

        TNew_GenParamWrapperClassC = class ( TGenParamWrapperClassC ):
            public
            type
                generic TGenClassC < T : class > = class:
                    public
                    type
                        TTypeC = class ( T ):
                            FExtra : Byte
                        TSelf = TGenClassC
                    public
                    FNewDataC : T
                    FNewDataC2 : TTypeC

        TNew2_GenParamWrapperClassC = class ( TGenParamWrapperClassC ):
            public
            type
                generic TGenClassC < T : class > = class:
                    public
                    type
                        TTypeC = class ( T ):
                            FExtra2 : Byte
                        TSelf = TGenClassC
                    public
                    FNewDataC : T
                    FNewDataC2 : TTypeC

        { TTest_ClassE }

        {declaration:u_specialize_inline.TGenClassE}
        // TypeD = "1st param" . TypeC
        //       TNew_GenParamWrapperClassC.TGenClassC < "2nd param" > . TTypeC
        {declaration:TNew_GenParamWrapperClassC}
        // BaseClass = "2nd param"
        //  TNew2_GenParamWrapperClassC.TGenClassC.TTypeC( TClassMain1 )
        {declaration:u_specialize_inline.TGenClassD}
        {declaration:TNew2_GenParamWrapperClassC}
        {declaration:TClassMain1}
        {completion:TTypeD,!TM1,!TTypeC}
        //   TTypeD = TNew2_GenParamWrapperClassC.TGenClassC < TClassMain1 > . TTypeC
        {declaration:u_specialize_inline.TGenClassD.TTypeD}
        {completion:TTypeD,TSelf}
        // TODO: TM1, !TTypeC
        {declaration:u_specialize_inline.TGenClassE.TSelf}
        TTest_ClassE = class ( specialize TGenClassE < TNew_GenParamWrapperClassC , specialize TGenClassD < TNew2_GenParamWrapperClassC , TClassMain1 > . TTypeD > . TSelf ):
            public
            procedure Foo

    procedure TTest_ClassE . Foo:
        var
            a : TTypeD
        // TODO: !TTypeC   // that is the name of the base class
        // TODO: !FNewDataC , TypeD
        { TODO completion:Foo,FDataA,FDataA2,P1,P2,TSelf,TM1,FM1,!PXD}
        { TODO: declaration:TClassMain1.FM1}
        FM1 := 1
        {declaration:TNew2_GenParamWrapperClassC.TGenClassC.TTypeC.FExtra2}
        FExtra2 := 1

        { TODO: completion:FExtra}
        { TODO: declaration:TClassMain1.FM1}
        a . FExtra := 1
        { TODO: completion:FExtra}
        { TODO: declaration:TClassMain1.FM1}
        a . FM1 := 1

    type

        {declaration:u_specialize_inline.TGenClassA}
        {declaration:TClassMain1}
        {completion:TTypeA;TSelf;TNestClassA;!TNestTypeA}
        {declaration:u_specialize_inline.TGenClassA.TTypeA}
        generic TTestG1 < A : TClassMain1 ; B : tspecialize_inline . TClassMain1 ; C : specialize TGenClassA < TClassMain1 > . TTypeA > = class ( C ):
            public
            FA : A
            FB : B
            property M1 : integer read FM1

    type

        { TTestI1 }

        TTestI1 = class ( specialize TGenClassA < TClassMain1 > . TTypeA , specialize TGenIfaceA < TClassMain1Dummy > , specialize TGenIClassC < QWord > . TIFaceC ):
            public
            {declaration:u_specialize_inline.TGenIFaceA.Foo}
            function Foo ( a : TClassMain1Dummy ) : TClassMain1Dummy; overload;
            {declaration:u_specialize_inline.TGenIClassC.TIFaceC.Bar}
            function Bar ( a : QWord ) : QWord; virtual; abstract;

    function TTestI1 . Foo ( a : TClassMain1Dummy ) : TClassMain1Dummy:

    type

        {declaration:TClassMain1.TGenMain1}
        TDoubleSpec1 = u_specialize_inline . specialize TGenClassA < TClassMain1 > . TTypeA . specialize TGenMain1 < word >

        TDoubleSpec2 = specialize TGenClassA < TClassMain1 > . TTypeA . specialize TGenMain1 < word >

        // use type via field
        TDoubleSpec3 = specialize TGenClassA < TClassMain1 > . FDataA . specialize TGenMain1 < word >

        TDoubleSpec4 = specialize TGenClassA < specialize TGenClassB < TClassMain1 , TClassMain1Dummy > > . TTypeA . specialize TGenMain1 < specialize TGenClassB < TClassMain1 , TClassMain1Dummy > >
        TDoubleSpec5 = specialize TGenClassA < specialize TGenClassB < TClassMain1 , specialize TGenIFaceA < byte > > > . TTypeA . specialize TGenMain1 < specialize TGenClassB < TClassMain1 , specialize TGenIFaceA < byte > > >
        TDoubleSpec6 = u_specialize_inline . specialize TGenClassA < u_specialize_inline . specialize TGenClassB < TClassMain1 , specialize TGenIFaceA < byte > > > . TTypeA . specialize TGenMain1 < specialize TGenClassB < TClassMain1 , u_specialize_inline . specialize TGenIFaceA < byte > > >

        {declaration:TGenClassCommon}
        TCommon1 = specialize TGenClassCommon < byte >
        {declaration:TGenClassCommon}
        TCommon2 = tspecialize_inline . specialize TGenClassCommon < byte >
        {declaration:u_specialize_inline.TGenClassCommon}
        TCommon3 = u_specialize_inline . specialize TGenClassCommon < byte >

    procedure test ( param : specialize TGenClassA < Integer > . TTypeA ):
        var
            d1 : TDoubleSpec1
            d2 : TDoubleSpec2
            d3 : TDoubleSpec3
            d4 : TDoubleSpec4
            d5 : TDoubleSpec5
            d6 : TDoubleSpec6
        {completion:F,TX}
        {declaration:TClassMain1.TGenMain1.F}
        d1 . F := 1

        {completion:F,TX}
        {declaration:TClassMain1.TGenMain1.F}
        d2 . F := 1

        {completion:F,TX}
        {declaration:TClassMain1.TGenMain1.F}
        d3 . F := 1

        {completion:F,TX}
        {declaration:TClassMain1.TGenMain1.F}
        d4 . F := nil
        {completion:P1;CallM1}
        {declaration:u_specialize_inline.TGenClassB.P1}
        d4 . F . P1 ( nil )
        {completion:P1;CallM1}
        {declaration:TClassMain1.CallM1}
        d4 . F . CallM1
        {completion:CallM1}
        {declaration:TClassMain1.CallM1}
        d4 . F . TTypeB1 . CallM1
        {completion:CallM2}
        {declaration:TClassMain1Dummy.CallM2}
        d4 . F . TTypeB2 . CallM2
        {completion:CallM2}
        {declaration:TClassMain1Dummy.CallM2}
        d4 . F . FDataA . CallM2

        {completion:F,TX}
        {declaration:TClassMain1.TGenMain1.F}
        d5 . F := nil
        {completion:!Foo,CallM1}
        {declaration:TClassMain1.CallM1}
        d5 . F . CallM1
        {completion:Foo}
        {declaration:u_specialize_inline.TGenIFaceA.Foo}
        d5 . F . TTypeB2 ( nil ) . Foo ( 0 )

        {completion:F,TX}
        {declaration:TClassMain1.TGenMain1.F}
        d6 . F := nil
        {completion:!Foo,CallM1}
        {declaration:TClassMain1.CallM1}
        d6 . F . CallM1
        {completion:Foo}
        {declaration:u_specialize_inline.TGenIFaceA.Foo}
        d6 . F . TTypeB2 ( nil ) . Foo ( 0 )
