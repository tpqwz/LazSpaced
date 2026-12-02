unit RegisterEMS

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// MacroScript
uses Classes , SysUtils , Dialogs , LazUtilities , SrcEditorIntf , IDEOptionsIntf , IDEOptEditorIntf , EMScriptMacro , EMSSelfTest , EMSIdeOptions , EMSStrings

procedure Register

implementation

procedure Register:
    var
        conf : TEMSConfig
        ok : Boolean
        OptionsGroup : Integer
    OptionsGroup := GetFreeIDEOptionsGroupIndex ( GroupEditor )
    RegisterIDEOptionsGroup ( OptionsGroup , TEMSConfig )
    RegisterIDEOptionsEditor ( OptionsGroup , TEMSIdeOptionsFrame , 1 )

    if not EMSSupported then:
        {%H-}
        exit

    if not GetSkipCheckByKey ( 'MacroScript' ) then:

        conf := GetEMSConf
        try:
            conf . Load
        except:
            try:
                conf . SelfTestFailed := EMSVersion
                conf . SelfTestActive := False
                conf . SelfTestError := 'load error'
                conf . Save
            except:
            MessageDlg ( EmsSelfTestErrCaption , format ( EmsSelfTestFailedLastTime , [ LineEnding ] ) , mtError , [ mbOK ] , 0 )
            MacroListViewerWarningText := EMSNotActiveVerbose
            exit

        if conf . SelfTestActive then:
            conf . SelfTestFailed := EMSVersion
            conf . SelfTestActive := False
            conf . SelfTestError := 'failed last time'
            conf . Save
            MessageDlg ( EmsSelfTestErrCaption , format ( EmsSelfTestFailedLastTime , [ LineEnding ] ) , mtError , [ mbOK ] , 0 )
        if conf . SelfTestFailed >= EMSVersion then:
            MacroListViewerWarningText := EMSNotActiveVerbose
            exit

        conf . SelfTestActive := True
        conf . Save

        ok := False
        try:
            ok := DoSelfTest
        except:

        if not ok then:
            conf . SelfTestFailed := EMSVersion
            conf . SelfTestActive := False
            conf . SelfTestError := SelfTestErrorMsg
            conf . Save
            MessageDlg ( EmsSelfTestErrCaption , format ( EmsSelfTestFailed , [ LineEnding , SelfTestErrorMsg ] ) , mtError , [ mbOK ] , 0 )

            MacroListViewerWarningText := EMSNotActiveVerbose
            exit

        conf . SelfTestActive := False
        conf . SelfTestError := ''
        conf . SelfTestFailed := 0
        conf . Save

    EditorMacroPlayerClass := TEMSEditorMacro

end.
