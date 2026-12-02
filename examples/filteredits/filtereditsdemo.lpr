program FilterEditsDemo:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} cthreads , {$ENDIF} {$IFDEF HASAMIGA} athreads , {$ENDIF} Interfaces , Forms , LazControls , MainUnit , ListViewFilterUnit , ListFilterUnit , TreeFilterUnit

    {$R *.res}

    RequireDerivedFormResource := True
    Application . Scaled := True
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . CreateForm ( TListFilterForm , ListFilterForm )
    Application . CreateForm ( TListViewFilterForm , ListViewFilterForm )
    Application . CreateForm ( TTreeFilterForm , TreeFilterForm )
    Application . Run
