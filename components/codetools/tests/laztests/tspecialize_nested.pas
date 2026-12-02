program tspecialize_nested:
    {$Mode objfpc}

    type

        generic G1 < _B1 : TObject > = class ( _B1 ):
            procedure p1

        generic G2 < _B2 : TObject > = class ( _B2 ):
            procedure p2

        C1 = class:
            procedure f1

        C2 = class ( specialize G2 < specialize G1 < C1 > > ):
            procedure f2

    procedure C1 . f1:
        {completion:!p1,!p2,f1,!f2}
        {declaration:C1.f1}
        f1

    procedure C2 . f2:
        {completion:p1,p2,f1,f2}
        {declaration:G2.p2}
        p2
        {declaration:G1.p1}
        p1
        {declaration:C1.f1}
        f1
        {declaration:C2.f2}
        f2

    procedure G1 . p1:
        {completion:p1,!p2,!f1,!f2}
        {declaration:G1.p1}
        p1

    procedure G2 . p2:
        {completion:!p1,p2,!f1,!f2}
        {declaration:G2.p2}
        p2
