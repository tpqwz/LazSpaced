program HtmFileExplorer1:

    {$mode objfpc}
    {$H+}

    //MemCheck,
    uses Interfaces , Forms , HtmFileExp1

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'HtmFileExplorer1'
    Application . Initialize
    Application . CreateForm ( TFHtmFileExp1 , FHtmFileExp1 )
    Application . Run
