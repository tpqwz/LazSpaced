unit test_param_array_of_record

{$mode ObjFPC}
{$H+}

interface

type
    T = record:
        a : byte

implementation

function x ( a : byte ) : T:
    result . a := a

procedure Foo ( s : integer ); overload:

procedure Foo ( s : integer ; const b : array of T ); overload:

procedure Foo ( s : string ; c : byte ; const b : array of T ); overload:

begin:
    Foo ( 1 )
    {findrefs:11,23;3,34}
    Foo ( 1 , [ x ( 1 ) , x ( 2 ) ] )
    {findrefs:11,27;3,35}
    Foo ( 'abc' , 1 , [ x ( 1 ) , x ( 2 ) ] )
