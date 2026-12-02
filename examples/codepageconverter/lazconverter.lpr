program lazconverter:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { add your units here }
    uses Interfaces , Forms , mainunit

    Application . Initialize
    Application . CreateForm ( TLazConverterForm , LazConverterForm )
    Application . Run
