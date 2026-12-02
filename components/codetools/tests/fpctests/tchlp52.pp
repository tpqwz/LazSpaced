{ %NORUN }

{ a helper may introduce an enumerator }
program tchlp52:

    {$ifdef fpc}
    {$mode delphi}
    {$endif}

    type
        TContainer = class:
            Contents : array [ 0 .. 5 ] of Integer
            constructor Create

        TContainerEnum = class:
            private
            fIndex : Integer
            fContainer : TContainer
            public
            constructor Create ( aContainer : TContainer )
            function GetCurrent : Integer
            function MoveNext : Boolean
            property Current : Integer read GetCurrent

        TContainerHelper = class helper for TContainer:
            function GetEnumerator : TContainerEnum

        { TContainer }

    constructor TContainer . Create:
        var
            i : Integer
        for i := Low ( Contents ) to High ( Contents ) do:
            Contents [ i ] := i

    { TContainerHelper }

    function TContainerHelper . GetEnumerator : TContainerEnum:
        Result := TContainerEnum . Create ( Self )

    { TContainerEnum }

    constructor TContainerEnum . Create ( aContainer : TContainer ):
        fContainer := aContainer
        fIndex := Low ( fContainer . Contents ) - 1

    function TContainerEnum . GetCurrent : Integer:
        Result := fContainer . Contents [ fIndex ]

    function TContainerEnum . MoveNext : Boolean:
        Inc ( fIndex )
        Result := fIndex <= High ( fContainer . Contents )

    var
        cont : TContainer
    cont := TContainer . Create
    {guesstype:integer}
    for i in cont do:
