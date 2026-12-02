unit test_internal_func_ref
{$mode objfpc}
interface
{findrefs:10,4;10,9;5,12;3,16;13,16;3,34;3,35}
function test : boolean
function test ( a : integer ) : boolean
function test ( a , b : integer ) : boolean

implementation
function test : boolean:
    procedure aa:
        test := true
    aa
    test := not test

function test ( a : integer ) : boolean:
    test := a > 0
    if test then:
        test := not test

function test ( a , b : integer ) : boolean:
    test := a > b
    if test then:
        test := not test

initialization
test
test ( )
test ( 1 )
{findrefs:10,6;10,26;3,28;6,29;5,30;16,30;3,37}
test ( 1 , 2 )
end.
