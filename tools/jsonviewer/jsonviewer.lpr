program jsonviewer:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    { you can add units after this }
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , frmmain , frmNewBoolean , frmnewinteger , frmnewstring , msgjsonviewer , frmcreatecode , frarest , frmheader , frmauthentication , frmaddtofavourite

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'JSON Data viewer'
    Application . Initialize
    Application . CreateForm ( TMainForm , MainForm )
    Application . CreateForm ( TNewBooleanForm , NewBooleanForm )
    Application . CreateForm ( TNewNumberForm , NewNumberForm )
    Application . CreateForm ( TNewStringForm , NewStringForm )
    Application . CreateForm ( THeaderForm , HeaderForm )
    Application . CreateForm ( TAuthenticationForm , AuthenticationForm )
    Application . CreateForm ( TSaveRequestDataForm , SaveRequestDataForm )
    Application . Run
