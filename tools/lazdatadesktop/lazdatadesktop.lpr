program lazdatadesktop:

    {$mode objfpc}
    {$H+}

    // this includes the LCL widgetset
    uses {$IFDEF UNIX} {$IFDEF UseCThreads} cthreads , {$ENDIF} {$ENDIF} Interfaces , Forms , frmmain , dicteditor , DBFLaz , dmImages , frmimportdd , frmgeneratesql , RunTimeTypeInfoControls , frmSQLConnect , ddfiles , frmselectconnectiontype , lazdatadeskstr , fraquery , fradata , fraconnection , reglddfeatures , lazddsqlutils , fraparams , fpddwrappers

    {$R *.res}

    Application . Scaled := True
    Application . Title := 'Lazarus Data Desktop'
    Application . Initialize
    Application . CreateForm ( TImgDatamodule , ImgDataModule )
    Application . CreateForm ( TMainForm , MainForm )
    Application . Run
