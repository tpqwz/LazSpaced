program calleditorwithpkg:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses Interfaces , Forms , maincalleditor , lazreport , lr_add_function

    {$R calleditorwithpkg.res}

    Application . Title := 'LazReport Tester'
    Application . Initialize
    Application . CreateForm ( TfrmMain , frmMain )
    Application . Run
