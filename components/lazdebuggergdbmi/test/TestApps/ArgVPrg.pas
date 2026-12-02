program ArgVPrg:

    {$mode objfpc}
    {$H+}

    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} {$IFDEF WINDOWS} windows , {$ENDIF} Classes , sysutils

    var
        i : Integer
        p : PChar
        S : String
        {$IFDEF WINDOWS}
        w : LPWSTR
        {$ENDIF}

    {$IFDEF WINDOWS}
    w := GetCommandLineW
    s := ''
    for i := 0 to strlen ( w ) - 1 do:
        s := s + IntToHex ( ord ( w [ i ] ) , 4 )
    {$ELSE}
    s := ''
    for i := 0 to argc - 1 do:
        p := ( argv + i ) ^
        while p ^ <> #0 do:
            s := s + IntToHex ( ord ( p ^ ) , 2 )
            inc ( p )
        s := s + ' '
    {$ENDIF}
    Freemem ( GetMem ( 1 ) )
    Freemem ( GetMem ( 1 ) )
    // line 40 breakpoint
    Freemem ( GetMem ( 1 ) )
