program SimpleMTP1:

    {$mode objfpc}
    {$H+}

    uses {$IFDEF UNIX} cthreads , cmem , {$ENDIF} MTProcs

    // a simple parallel procedure
    procedure DoSomethingParallel ( Index : PtrInt ; Data : Pointer ; Item : TMultiThreadProcItem ):
        var
            i : Integer
        writeln ( Index )
        for i := 1 to Index * 1000000 do:
        // do some work

    ProcThreadPool . DoParallel ( @ DoSomethingParallel , 1 , 5 , nil )
    // address, startindex, endindex, optional data
