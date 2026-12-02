program tgeneric_declaration_nest:
    {$mode objfpc}
    {$H+}
    type

        TBase = class:
            procedure DoBase

        generic TGen < B > = class:
            FData : B

        TTestClass = class ( TBase ):
            protected
            type
                generic TInnerGen < T : TBase > = class:
                    f : T
                    procedure Bar
            protected
            type
                TBar = specialize TInnerGen < TTestClass >
            public
            procedure Foo

        TOuterBar = TTestClass . specialize TInnerGen < TTestClass >

    var
        tc : TTestClass
        tg : TOuterBar

        { TTestClass.TInnerGen }

    {declaration:TTestClass.TInnerGen}
    {declaration:TTestClass.TInnerGen.Bar}
    procedure TTestClass . TInnerGen . Bar:
        var
            {declaration:TTestClass.TInnerGen.T}
            a : t
        {declaration:TTestClass.TInnerGen.Bar}
        Bar
        {guesstype:TBase}
        {declaration:system.TObject.Create}
        c := f . Create
        {completion:DoBase,Create,AfterConstruction}
        {declaration:TBase.DoBase}
        f . DoBase

    { TTestClass }

    procedure TTestClass . Foo:

    {declaration:TTestClass.Foo}
    tc . Foo
    {declaration:TTestClass.TInnerGen.Bar}
    tg . Bar
    { TODO guesstype:TTestClass.TBar}
    x := TTestClass . TBar . Create
