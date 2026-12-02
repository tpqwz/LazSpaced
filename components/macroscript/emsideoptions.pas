unit EMSIdeOptions

{$mode objfpc}
{$H+}
{$WARN 5024 off : Parameter "$1" not used}
{$WARN 6018 off : unreachable code}
interface

// LCL
// IdeIntf
// MacroScript
uses SysUtils , StdCtrls , IDEOptionsIntf , IDEOptEditorIntf , SrcEditorIntf , EMScriptMacro , EMSStrings

type

    { TEMSIdeOptionsFrame }

    TEMSIdeOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        btnActivate : TButton
        lblStatus : TLabel
        procedure btnActivateClick ( Sender : TObject )
        private
        { private declarations }
        public
        { public declarations }
        function GetTitle : String; override;
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ EMSIdeOptionsFrame }

procedure TEMSIdeOptionsFrame . btnActivateClick ( Sender : TObject ):
    var
        cfg : TEMSConfig
    cfg := GetEMSConf
    cfg . SelfTestFailed := 0
    cfg . SelfTestActive := False
    cfg . Save
    ReadSettings ( nil )

function TEMSIdeOptionsFrame . GetTitle : String:
    Result := EMSStatusTitle

procedure TEMSIdeOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    btnActivate . Caption := EMSBtnTestAgain

procedure TEMSIdeOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        cfg : TEMSConfig
    if not EMSSupported then:
        lblStatus . Caption := EMSNotSupported
        btnActivate . Enabled := True
        exit

    cfg := GetEMSConf

    if cfg . SelfTestFailed >= EMSVersion then:
        lblStatus . Caption := EMSNotActive
        btnActivate . Enabled := True

    else if EditorMacroPlayerClass = TEMSEditorMacro then:
        lblStatus . Caption := EMSActive
        btnActivate . Enabled := False
    else:

        lblStatus . Caption := EMSPending
        btnActivate . Enabled := False

procedure TEMSIdeOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    //

class function TEMSIdeOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEMSConfig

end.
