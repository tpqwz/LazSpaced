{ IDE options frame for pas2js options

  Author: Mattias Gaertner
}
unit fraTestInsightOpts

{$mode objfpc}
{$H+}
{$Inline on}

interface

// LCL
// LazUtils
// IdeIntf
// FPCUnit
uses Classes , SysUtils , Forms , StdCtrls , Dialogs , Spin , LazFileCache , LazFileUtils , FileUtil , LazStringUtils , IDEOptionsIntf , IDEOptEditorIntf , IDEIntfUtils , TestInsightController , StrTestCaseOpts

type
    { TTestInsightOptionsFrame }

    TTestInsightOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        cbServerBasePath : TComboBox
        cbAutoFetch : TCheckBox
        lblBaseURL : TLabel
        lblServerPort : TLabel
        seServerPort : TSpinEdit
        private
        FDialog : TAbstractOptionsEditorDialog
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TTestInsightOptionsFrame }

function TTestInsightOptionsFrame . GetTitle : String:
    Result := rsTestInsightTitle

procedure TTestInsightOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):

    FDialog := aDialog
    seServerPort . Value := DefaultPort
    cbServerBasePath . Items . Add ( DefaultBasePath )
    cbServerBasePath . ItemIndex := 0

    lblServerPort . Caption := rsServerPort
    lblBaseURL . Caption := rsServerPath
    cbAutoFetch . Caption := rsAutomaticallyFetchTestListOnOpen

procedure TTestInsightOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):

    var
        O : TTestInsightOptions

    O := gTestInsightController . Options
    SetComboBoxText ( cbServerBasePath , O . BasePath , cstCaseInsensitive )
    seServerPort . Value := O . Port
    cbAutoFetch . Checked := O . AutoFetchTests

procedure TTestInsightOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):

    var
        O : TTestInsightOptions
        T : String

    O := gTestInsightController . Options
    T := cbServerBasePath . Text
    If ( T = '' ) then:
        T := DefaultBasePath
    else if T [ 1 ] <> '/' then:
        T := '/' + T
    O . BasePath := T
    O . Port := seServerPort . Value
    O . AutoFetchTests := cbAutoFetch . Checked
    gTestInsightController . Options . SaveToFile ( TestInsightConfig )

class function TTestInsightOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := IDEEditorGroups . GetByIndex ( GroupEnvironment ) ^ . GroupClass

end.
