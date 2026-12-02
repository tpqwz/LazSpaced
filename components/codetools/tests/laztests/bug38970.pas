program bug38970:

    {$mode objfpc}
    {$H+}
    {$modeswitch nestedprocvars}

    { you can add units after this }
    uses {$IFDEF UNIX} cthreads , {$ENDIF} Classes

    type
        generic TOption < T > = record:

        {declaration:TOption}
        generic TIterNestedFunc < T > = function ( ) : specialize TOption < T > is nested

    procedure Test:
