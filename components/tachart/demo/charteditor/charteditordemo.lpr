program ChartEditorDemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , ceMain , ceSeriesDlg , cePointerFrame , ceTitleFootFrame , ceAxisFrame , ceSeriesFrame , ceChartEditor , ceImages , ceSimplePenFrame , ceSimpleBrushFrame , ceMarksForm , ceArrowFrame

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TChartImagesDM , ChartImagesDM )
    Application . CreateForm ( TMainForm , MainForm )
    Application . CreateForm ( TMarksForm , MarksForm )
    Application . Run
