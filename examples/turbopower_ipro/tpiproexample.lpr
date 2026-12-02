program TPIProExample:

    {$mode objfpc}
    {$H+}

    //MemCheck,
    uses Interfaces , Forms , printer4lazarus , MainUnit

    {$R *.res}

    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
