program tclass_search_order . pas:
    {$Mode objfpc}

    (*
  - Find own class name, before identifier in base class

*)

    type

        TBar = class:
            public
            type
                TFoo = word

        TFoo = class ( TBar ):
            public
            type
                {declaration:TFoo}
                TMe = TFoo
                {declaration:TBar.TFoo}
                TOrd = TBar . TFoo
            public
            FMe : TMe
            FVal : TOrd
            procedure n

        { TFoo }

    procedure TFoo . n:
        FMe := nil
        FVal := 1
