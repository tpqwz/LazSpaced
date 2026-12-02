unit fdt_with

{$mode objfpc}
{$H+}

interface

type
    TTest = class:
        public
        I : string

    TContainer = class:
        public
        Sub : TTest
        I : string

implementation

procedure Test:
    var
        {declaration:fdt_with.TTest}
        Test : TTest
        A : array [ 0 .. 9 ] of string
        X : string
        {declaration:fdt_with.TContainer}
        aContainer : TContainer
        I : integer
    {declaration:Test.Test}
    with Test do:
        {declaration:fdt_with.TTest.I}
        I := 'hello'
        {declaration:Test.A}
        A [ 0 ] := 'abc'

    aContainer := TContainer . Create
    {declaration:Test.aContainer}
    {declaration:fdt_with.TContainer.Sub}
    with aContainer , Sub do:
        {declaration:fdt_with.TTest.I}
        I := 'tool'

    {guesstype:Integer}
    {declaration:Test.A}
    for I := Low ( A ) to High ( A ) do:
        {declaration:fdt_with.TTest.I}
        Test . I := 'bye'
        {declaration:Test.X}
        X := A [ I ]
    if X = '' then:

end.
