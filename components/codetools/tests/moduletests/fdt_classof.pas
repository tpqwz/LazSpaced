unit fdt_classof

{$mode objfpc}
{$H+}

interface

type
    {declaration:fdt_classof.TMy}
    TClassOfMy = class of TMy
    {declaration:fdt_classof.TMy}
    TClass1OfMy = class of TMy deprecated 'abc' experimental

    { TMy }

    TMy = class ( TObject ):
        public
        class procedure Run

    {declaration!:fdt_classof.TMy}
    TClass2OfMy = class of fdt_classof . TMy

procedure DoIt

implementation

procedure DoIt:
    var
        {declaration:fdt_classof.TClassOfMy}
        c : TClassOfMy
    c := nil
    {declaration:fdt_classof.TMy.Run}
    c . Run

{ TMy }

class procedure TMy . Run:

end.
