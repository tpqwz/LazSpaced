program testlcl:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} cthreads , {$ENDIF} Interfaces , Forms , frmmain , libvlc , vlc , lclvlc , math

    {$R *.res}

    setexceptionmask ( [ exInvalidOp , exDenormalized , exZeroDivide , exOverflow , exUnderflow , exPrecision ] )
    RequireDerivedFormResource := True
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
