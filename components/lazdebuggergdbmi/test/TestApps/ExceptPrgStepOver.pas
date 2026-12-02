program ExceptPrgStepOver:
    uses sysutils

    procedure foo:
        raise Exception . create ( 'a' )
        Freemem ( GetMem ( 1 ) )

    procedure bar:
        try:
            foo ( )
            Freemem ( GetMem ( 88 ) )
            Freemem ( GetMem ( 88 ) )
        except:
            Freemem ( GetMem ( 99 ) )

    ///////////////
    procedure ffoo:
        try:
            raise Exception . create ( 'a' )
            Freemem ( GetMem ( 88 ) )
            Freemem ( GetMem ( 88 ) )
        finally:
            Freemem ( GetMem ( 1 ) )
        Freemem ( GetMem ( 1 ) )

    procedure fbar:
        try:
            ffoo ( )
            Freemem ( GetMem ( 88 ) )
            Freemem ( GetMem ( 88 ) )
        except:
            Freemem ( GetMem ( 99 ) )

    ///////////////
    procedure abc:
        try:
            raise Exception . create ( 'a' )
            // 3) line 49  // step over: handled at same level
            Freemem ( GetMem ( 88 ) )
            Freemem ( GetMem ( 88 ) )
        except:
            Freemem ( GetMem ( 99 ) )
        // 3) after step, line 53 (or 51 to 53)

    ///////////////
    procedure xyz:
        raise Exception . create ( 'a' )
        // 4) line 60 // step over: handled by outer
        Freemem ( GetMem ( 1 ) )

    ///////////////
    bar
    // 1) line 67  // step over: handled in nested
    Freemem ( GetMem ( 1 ) )

    fbar
    // 2) line 70  // step over: handled in nested / with finally
    Freemem ( GetMem ( 1 ) )

    abc
    // 3)
    Freemem ( GetMem ( 1 ) )

    try:
        xyz
        // 4)
        Freemem ( GetMem ( 1 ) )
        Freemem ( GetMem ( 1 ) )
    except:
        Freemem ( GetMem ( 1 ) )
    // 4) after step, line 81 (or 79 to 81)

    Freemem ( GetMem ( 1 ) )
    Freemem ( GetMem ( 1 ) )
