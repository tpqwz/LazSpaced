program ChildSizingLayout:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses Interfaces , Forms , MainUnit , RunTimeTypeInfoControls

    Application . Initialize
    Application . CreateForm ( TChildsizingLayoutDemoForm , ChildsizingLayoutDemoForm )
    Application . Run
