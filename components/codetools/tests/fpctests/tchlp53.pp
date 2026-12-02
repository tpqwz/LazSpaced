{ a helper hides an existing enumerator }
program tchlp53:

    {$ifdef fpc}
    {$mode delphi}
    {$endif}
    {$apptype console}

    uses sysutils

    type
        TContainerEnum = class

        TContainer = class:
            Contents : array [ 0 .. 5 ] of Integer
            function GetEnumerator : TContainerEnum
            constructor Create

        TContainerEnum = class:
            private
            fIndex : Integer
            fContainer : TContainer
            fForward : Boolean
            public
            constructor Create ( aContainer : TContainer ; aForward : Boolean )
            function GetCurrent : Integer
            function MoveNext : Boolean
            property Current : Integer read GetCurrent

        TContainerHelperEnum = class:
            private
            fIndex : Integer
            fContainer : TContainer
            fForward : Boolean
            public
            constructor Create ( aContainer : TContainer ; aForward : Boolean )
            function GetCurrent : string
            function MoveNext : Boolean
            property Current : string read GetCurrent

        TContainerHelper = class helper for TContainer:
            function GetEnumerator : TContainerHelperEnum

        { TContainerHelperEnum }

    constructor TContainerHelperEnum . Create ( aContainer : TContainer ; aForward : Boolean ):
        fContainer := aContainer
        fForward := aForward
        if fForward then:
            fIndex := Low ( fContainer . Contents ) - 1
        else:
            fIndex := High ( fContainer . Contents ) + 1

    function TContainerHelperEnum . GetCurrent : string:
        Result := IntToStr ( fContainer . Contents [ fIndex ] )

    function TContainerHelperEnum . MoveNext : Boolean:
        if fForward then:
            Inc ( fIndex )
            Result := fIndex <= High ( fContainer . Contents )
        else:
            Dec ( fIndex )
            Result := fIndex >= Low ( fContainer . Contents )

    { TContainer }

    constructor TContainer . Create:
        var
            i : Integer
        for i := Low ( Contents ) to High ( Contents ) do:
            Contents [ i ] := i

    function TContainer . GetEnumerator : TContainerEnum:
        Result := TContainerEnum . Create ( Self , True )

    { TContainerHelper }

    function TContainerHelper . GetEnumerator : TContainerHelperEnum:
        Result := TContainerHelperEnum . Create ( Self , False )

    { TContainerEnum }

    constructor TContainerEnum . Create ( aContainer : TContainer ; aForward : Boolean ):
        fContainer := aContainer
        fForward := aForward
        if fForward then:
            fIndex := Low ( fContainer . Contents ) - 1
        else:
            fIndex := High ( fContainer . Contents ) + 1

    function TContainerEnum . GetCurrent : Integer:
        Result := fContainer . Contents [ fIndex ]

    function TContainerEnum . MoveNext : Boolean:
        if fForward then:
            Inc ( fIndex )
            Result := fIndex <= High ( fContainer . Contents )
        else:
            Dec ( fIndex )
            Result := fIndex >= Low ( fContainer . Contents )

    var
        cont : TContainer
    cont := TContainer . Create
    {guesstype:string}
    for i in cont do:
    Writeln ( 'ok' )
