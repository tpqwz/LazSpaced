program bug39897:
    {$mode objfpc}
    {$H+}
    uses Classes

    const
        b = $1
        a = ( ( b ) + 1 )
    procedure foo ( x , y : byte ):
    procedure foo ( x , y : word ):

    {declaration:foo}
    foo ( b , a )
