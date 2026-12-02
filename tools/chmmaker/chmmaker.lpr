program chmmaker:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} cthreads , {$ENDIF} chmAbout , Interfaces , Forms , LazFileUtils , LCLTranslator , CHMMain , CHMSiteMapEditor , chmStrConsts

    {$R *.res}

    Application . Scaled := True
    Application . Title := ''
    Application . Initialize
    Application . CreateForm ( TCHMForm , CHMForm )
    Application . CreateForm ( TSitemapEditForm , SitemapEditForm )
    Application . Run
