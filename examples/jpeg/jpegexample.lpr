program JPEGExample:

    {$mode objfpc}
    {$H+}

    uses Interfaces , Forms , MainForm

    Application . Initialize
    Application . CreateForm ( TJPEGExampleForm , JPEGExampleForm )
    Application . Run
