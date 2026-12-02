program CriticalSectionExample1:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses {$IFDEF UNIX} cmem , cthreads , {$ENDIF} Interfaces , Forms , CriticalSectionUnit1

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
