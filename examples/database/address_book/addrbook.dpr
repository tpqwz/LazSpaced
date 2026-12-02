program addrbook:

    {MainForm}
    uses Forms , frmmain in 'frmmain.pas'

    {$R *.res}

    Application . Initialize
    Application . Title := 'Address Book'
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
