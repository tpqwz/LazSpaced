program ExceptPrgStep:
    uses sysutils

    var
        i : integer

    procedure foo:
        raise Exception . create ( 'a' )
        Freemem ( GetMem ( 1 ) )

    try:
        foo
        Freemem ( GetMem ( 1 ) )
        foo
        foo
    except:
        Freemem ( GetMem ( 1 ) )
    // TEST_BREAKPOINT=BREAK_LINE_EXCEPT_1
    Freemem ( GetMem ( 2 ) )

    try:
        try:
            foo
            Freemem ( GetMem ( 1 ) )
            foo
            foo
        except:
            Freemem ( GetMem ( 1 ) )
        // TEST_BREAKPOINT=BREAK_LINE_EXCEPT_2
        Freemem ( GetMem ( 2 ) )
    except:
        Freemem ( GetMem ( 1 ) )
    // TEST_BREAKPOINT=BREAK_LINE_EXCEPT_3

    try:
        try:
            raise Exception . create ( 'a' )
            Freemem ( GetMem ( 1 ) )
            Freemem ( GetMem ( 1 ) )
            Freemem ( GetMem ( 1 ) )
        finally:
            Freemem ( GetMem ( 1 ) )
        raise Exception . create ( 'xxx' )
        Freemem ( GetMem ( 2 ) )
    except:
        Freemem ( GetMem ( 1 ) )
    // TEST_BREAKPOINT=BREAK_LINE_EXCEPT_4

    Freemem ( GetMem ( 2 ) )
    Freemem ( GetMem ( 2 ) )
    // TEST_BREAKPOINT=BREAK_LINE_EXCEPT_END
    Freemem ( GetMem ( 2 ) )
