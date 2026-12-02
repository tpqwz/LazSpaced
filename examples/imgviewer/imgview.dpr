program imgview:

    {MainForm}
    uses Forms , frmmain in 'frmmain.pas'

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
