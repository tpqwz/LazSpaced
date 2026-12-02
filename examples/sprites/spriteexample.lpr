program SpriteExample:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses Interfaces , Forms , PlayGround

    {$R *.res}

    Application . Initialize
    Application . CreateForm ( TPlayGroundForm , PlayGroundForm )
    Application . Run
