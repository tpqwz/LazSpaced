program lazde:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses Interfaces , Forms , FrmMain , frmOptions , frmNewNode , frmmakeskel , frmLink , frmTable , frmabout , freditor , fpdeutil , frmexample , frmbuild , frmsource , lazdemsg , lazdeopts , frpeditor , frmlists

    {$R lazde.res}

    Application . Title := 'Lazarus documentation editor'
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
