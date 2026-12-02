program canvastest:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , canvastestunit , LResources , pentest , brushtest , fonttest , rectanglestest , shapedwindowtest , ellipseunit , screenshotunit , drawtest , imagetest , systemcolorstest

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TfrmCanvasTest , frmCanvasTest )
    Application . CreateForm ( TfrmPen , frmPen )
    Application . CreateForm ( TfrmBrush , frmBrush )
    Application . CreateForm ( TfrmFont , frmFont )
    Application . CreateForm ( TfrmRectangles , frmRectangles )
    Application . CreateForm ( TfrmShapedWindow , frmShapedWindow )
    Application . CreateForm ( TfrmScreenshot , frmScreenshot )
    Application . CreateForm ( TfrmEllipse , frmEllipse )
    Application . CreateForm ( TfrmDraw , frmDraw )
    Application . CreateForm ( TfrmImage , frmImage )
    Application . CreateForm ( TfrmSystemColors , frmSystemColors )
    Application . Run
