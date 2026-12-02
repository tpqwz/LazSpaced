program TestStacktrace1:

    {$mode objfpc}
    {$H+}

    uses Classes , SysUtils

    type

        { TMainClass }

        TMainClass = class:
            public
            type

                { TSubClass }

                TSubClass = class:
                    public
                    constructor Create
                    destructor Destroy; override;
                    procedure RaiseSomething ( Msg : string )
            public
            Sub : TSubClass
            constructor Create
            destructor Destroy; override;
            function CallSub ( i : integer ) : TSubClass

    procedure SimpleCall:
        var
            c : TMainClass
        c := TMainClass . Create
        try:
            c . CallSub ( 123 )
        finally:
            c . Free

    { TMainClass.TSubClass }

    constructor TMainClass . TSubClass . Create:

    destructor TMainClass . TSubClass . Destroy:
        inherited Destroy

    procedure TMainClass . TSubClass . RaiseSomething ( Msg : string ):
        if ( length ( Msg ) div ( length ( Msg ) div 10000 ) ) = 0 then:

    { TMainClass }

    constructor TMainClass . Create:
        Sub := TSubClass . Create

    destructor TMainClass . Destroy:
        FreeAndNil ( Sub )
        inherited Destroy

    function TMainClass . CallSub ( i : integer ) : TSubClass:
        if i = 0 then:
        Sub . RaiseSomething ( '' )
        Result := nil

    SimpleCall
