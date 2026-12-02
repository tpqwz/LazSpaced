program checksnapshotsgui:

    {$mode objfpc}
    {$H+}

    uses Interfaces , Forms , GuiTestRunner , SnapshotsUptodate , ftplistertest , TestMonitorCfg

    Application . Initialize
    Application . CreateForm ( TGuiTestRunner , TestRunner )
    Application . Run
