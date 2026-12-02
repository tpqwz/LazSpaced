program tgeneric_stringparam:
    {$mode objfpc}
    type

        TStringHelper = type helper for string:
            procedure Helping

        generic TGen < T > = class:
            function Foo : T
            procedure bar ( param : T )

        TDataItem = class:
            Name , Address : String

        TMyData = specialize TGen < TDataItem >
        TMyString = specialize TGen < string >

    procedure TStringHelper . Helping:

    function TGen . Foo : T:

    procedure TGen . bar ( param : T ):

    var
        MyData : TMyData
        MyString : TMyString

    {completion:Name,Address,!Helping}
    MyData . Foo .
    {completion:Helping,!Name,!Address}
    MyString . Foo .

    {guesstype:TDataItem}
    d1 := MyData . Foo
    {guesstype:string}
    s1 := MyString . Foo

    MyData . bar ( x )
    MyString . bar ( y )
