program MultiThreadingExample1:

    {$mode objfpc}
    {$H+}

    // for multi threading the cthreads unit must be used on unix systems:
    // for example: Linux, MacOSX, FreeBSD, Solaris
    // this includes the LCL widgetset
    uses {$IFDEF UNIX} cmem , cthreads , {$ENDIF} Interfaces , Forms , MainUnit

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
