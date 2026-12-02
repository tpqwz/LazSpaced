program fontenumeration:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses Interfaces , Forms , mainunit

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'project1'
    Application . Initialize
    Application . CreateForm ( TfrmMain , frmMain )
    Application . Run
