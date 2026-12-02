program fpvectorialconverter:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses Interfaces , Forms , fpvc_mainform , fpvectorialpkg

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TformVectorialConverter , formVectorialConverter )
    Application . Run
