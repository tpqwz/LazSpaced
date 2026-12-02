program HtmFileExplorer2:

    {$mode objfpc}
    {$H+}

    //MemCheck,
    uses Interfaces , Forms , HtmFileExp2

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'HtmFileExplorer2'
    Application . Initialize
    Application . CreateForm ( TFHtmFileExp2 , FHtmFileExp2 )
    Application . Run
