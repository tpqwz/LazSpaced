program ExceptPrg:
    {$INLINE OFF}
    {$IFDEF TEST_WITH_HPLUS}
    {$H+}
    {$ELSE}
    {$H-}
    {$ENDIF}

    //{$DEFINE  TEST_NO_EXCEPTION_TYPE}{$DEFINE TEST_NO_POINTER_VAR}{$DEFINE TEST_NO_EXCEPTION_TYPE}{$DEFINE TEST_NO_EXCEPTION_VAR}
    uses sysutils

    {$IFnDEF TEST_NO_EXCEPTION_TYPE}
    type
        MyESome = class ( Exception ):
        MyEOther = class ( Exception ):
        {$ENDIF}

    var
        i : integer
        {$IFnDEF TEST_NO_POINTER_VAR}
        // ensure pointer is in symbol info
        p : pointer ; {$ENDIF} {$IFnDEF TEST_NO_STRING_VAR} s : string [ 100 ] ; {$ENDIF} {$IFnDEF TEST_NO_EXCEPTION_VAR} x : Exception
        {$ENDIF}

        {$IFnDEF TEST_NO_EXCEPTION_TYPE}
    procedure foo:
        var
            a : string
        a := 'abc üü {[''[{ \n\t'#13#9'#'
        raise MyESome . create ( a )
    {$ENDIF}

    {$IFDEF TEST_EXCEPTION_AT}
    procedure Bar:
        raise Exception . create ( 'at1' ) at get_caller_addr ( get_caller_frame ( get_frame ) ) , get_caller_frame ( get_caller_frame ( get_frame ) )

    procedure Bar1:
        Bar ( )

    procedure Bar2:
        Bar1 ( )

    procedure BarBar:
        raise Exception . create ( 'at2' ) at get_caller_addr ( get_frame ) , get_caller_frame ( get_frame )

    procedure BarBar1:
        BarBar ( )

    procedure BarBar2:
        BarBar1 ( )
    {$ENDIF}

    {$IFDEF TEST_RUNERR}
    {$R+}
    procedure Run:
        var
            a : array of integer
        SetLength ( a , 2 )
        a [ 0 ] := - 2
        a [ 1 ] := a [ length ( a ) - a [ 0 ] ]

    procedure Run1:
        Run ( )
    {$ENDIF}

    {$IFDEF TEST_ASSERT}
    {$C+}
    procedure check:
        Assert ( false , 'denied' )

    procedure check1:
        check ( )
    {$ENDIF}
    IsConsole := true
    // dont show unhandled exceptions
    ExceptProc := NIL
    {$IFnDEF TEST_NO_POINTER_VAR}
    p := nil
    {$ENDIF}
    //foo;

    {$IFnDEF TEST_SKIP_EXCEPTION_1}
    try:
        {$IFnDEF TEST_NO_EXCEPTION_VAR}
        x := Exception . Create ( 'foo' ) ; raise x ; {$ELSE} raise Exception . Create ( 'foo' )
    {$ENDIF}
    except:
        on e : Exception do:
            {$IFnDEF TEST_NO_STRING_VAR}
            s := IntToStr ( PtrInt ( Pointer ( e ) ) )
            Freemem ( GetMem ( 1 ) )
            //writeln(e.Message + s);
            {$ELSE}
            Freemem ( GetMem ( 1 ) )
            //writeln(e.Message);
            {$ENDIF}
    Freemem ( GetMem ( 1 ) )
    {$ENDIF}

    {$IFDEF TEST_EXCEPTION_AT}
    try:
        Bar2 ( )
    except:
    try:
        BarBar2 ( )
    except:
    {$ENDIF}

    {$IFDEF TEST_RUNERR}
    Run1 ( )
    {$ENDIF}

    {$IFDEF TEST_ASSERT}
    check1 ( )
    {$ENDIF}

    {$IFnDEF TEST_NO_EXCEPTION_TYPE}
    try:
        foo
    except:
    {$ENDIF}

    Freemem ( GetMem ( 1 ) )
