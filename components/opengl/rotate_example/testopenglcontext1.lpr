program TestOpenGLContext1:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses Interfaces , Forms , MainUnit , LazOpenGLContext

    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
