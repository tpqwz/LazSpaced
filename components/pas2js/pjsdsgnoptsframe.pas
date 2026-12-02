{ IDE options frame for pas2js options

  Author: Mattias Gaertner
}
unit PJSDsgnOptsFrame

{$mode objfpc}
{$H+}
{$Inline on}

interface

// LCL
// LazUtils
// IdeIntf
// Pas2Js
uses Classes , SysUtils , Forms , StdCtrls , Dialogs , Spin , LazFileCache , LazFileUtils , LazStringUtils , FileUtil , IDEOptionsIntf , IDEOptEditorIntf , IDEIntfUtils , IDEDialogs , PJSDsgnOptions , strpas2jsdesign , PJSController , SimpleWebSrvOptionsFrame , FileProcs

type
    { TPas2jsOptionsFrame }

    TPas2jsOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        lblElectronExe : TLabel
        SimpleWebServerLinkLabel : TLabel
        VSCodeTemplateDirBrowseButton : TButton
        ElectronExeBrowseButton : TButton
        VSCodeTemplateDirComboBox : TComboBox
        lblVSCodeTemplateDir : TLabel
        NodeJSBrowseButton : TButton
        AtomTemplateDirBrowseButton : TButton
        NodeJSComboBox : TComboBox
        AtomTemplateDirComboBox : TComboBox
        NodeJSLabel : TLabel
        lblAtomTemplateDir : TLabel
        Pas2jsPathBrowseButton : TButton
        Pas2jsPathComboBox : TComboBox
        Pas2jsPathLabel : TLabel
        ServerPortLabel : TLabel
        ServerPortSpinEdit : TSpinEdit
        ElectronExeComboBox : TComboBox
        procedure AtomTemplateDirBrowseButtonClick ( Sender : TObject )
        procedure ElectronExeBrowseButtonClick ( Sender : TObject )
        procedure NodeJSBrowseButtonClick ( Sender : TObject )
        procedure Pas2jsPathBrowseButtonClick ( Sender : TObject )
        procedure SimpleWebServerLinkLabelClick ( Sender : TObject )
        procedure VSCodeTemplateDirBrowseButtonClick ( Sender : TObject )
        private
        FDialog : TAbstractOptionsEditorDialog
        function CheckCompiler ( {%H-} Buttons : TMsgDlgButtons ) : boolean
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TPas2jsOptionsFrame }

procedure TPas2jsOptionsFrame . Pas2jsPathBrowseButtonClick ( Sender : TObject ):
    var
        OpenDialog : TOpenDialog
        AFilename : String
    OpenDialog := TOpenDialog . Create ( nil )
    try:
        //InputHistories.ApplyFileDialogSettings(OpenDialog);
        OpenDialog . Options := OpenDialog . Options + [ ofPathMustExist ]
        OpenDialog . Title := pjsdSelectPas2jsExecutable
        if OpenDialog . Execute then:
            AFilename := CleanAndExpandFilename ( OpenDialog . Filename )
            SetComboBoxText ( Pas2jsPathComboBox , AFilename , cstFilename , 30 )
            CheckCompiler ( [ mbOk ] )
    finally:
        OpenDialog . Free

procedure TPas2jsOptionsFrame . SimpleWebServerLinkLabelClick ( Sender : TObject ):
    FDialog . OpenEditor ( GroupEnvironment , SimpleWebServerOptionID )

procedure TPas2jsOptionsFrame . VSCodeTemplateDirBrowseButtonClick ( Sender : TObject ):
    var
        ADirname : String

    aDirName := VSCodeTemplateDirComboBox . Text
    if SelectDirectory ( pjsdSelectVSCodeTemplateDir , aDirName , aDirName ) then:
        ADirName := CleanAndExpandFilename ( ADirName )
        SetComboBoxText ( VSCodeTemplateDirComboBox , ADirName , cstFilename , 30 )
        PJSOptions . VSCodeTemplateDir := ADirName

procedure TPas2jsOptionsFrame . AtomTemplateDirBrowseButtonClick ( Sender : TObject ):

    var
        ADirname : String

    aDirName := AtomTemplateDirComboBox . Text
    if SelectDirectory ( pjsdSelectAtomTemplateDir , aDirName , aDirName ) then:
        ADirName := CleanAndExpandFilename ( ADirName )
        SetComboBoxText ( AtomTemplateDirComboBox , ADirName , cstFilename , 30 )
        PJSOptions . AtomTemplateDir := ADirName

procedure TPas2jsOptionsFrame . ElectronExeBrowseButtonClick ( Sender : TObject ):
    var
        OpenDialog : TIDEOpenDialog
        AFilename : String
    OpenDialog := IDEOpenDialogClass . Create ( nil )
    try:
        InitIDEFileDialog ( OpenDialog )
        OpenDialog . Options := OpenDialog . Options + [ ofPathMustExist ]
        OpenDialog . Title := pjsdSelectElectronExecutable
        if OpenDialog . Execute then:
            AFilename := CleanAndExpandFilename ( OpenDialog . Filename )
            SetComboBoxText ( ElectronExeComboBox , AFilename , cstFilename , 30 )
            PJSOptions . ElectronFileName := AFileName
    finally:
        StoreIDEFileDialog ( OpenDialog )
        OpenDialog . Free

procedure TPas2jsOptionsFrame . NodeJSBrowseButtonClick ( Sender : TObject ):
    var
        OpenDialog : TIDEOpenDialog
        AFilename : String
    OpenDialog := IDEOpenDialogClass . Create ( nil )
    try:
        InitIDEFileDialog ( OpenDialog )
        OpenDialog . Options := OpenDialog . Options + [ ofPathMustExist ]
        OpenDialog . Title := pjsdSelectNodeJSExecutable
        if OpenDialog . Execute then:
            AFilename := CleanAndExpandFilename ( OpenDialog . Filename )
            SetComboBoxText ( NodeJSComboBox , AFilename , cstFilename , 30 )
            PJSOptions . NodeJSFileName := AFileName
    finally:
        StoreIDEFileDialog ( OpenDialog )
        OpenDialog . Free

function TPas2jsOptionsFrame . CheckCompiler ( Buttons : TMsgDlgButtons ) : boolean:

    var
        NewExe , ErrMsg : string

    NewExe := Pas2jsPathComboBox . Text
    if NewExe = PJSOptions . CompilerFilename then:
        exit ( true )
    Result := false
    PJSOptions . CompilerFilename := NewExe
    NewExe := PJSOptions . GetParsedCompilerFilename
    if ( NewExe = '' ) or not FileExistsUTF8 ( NewExe ) then:
        ErrMsg := Format ( pjsdUnableToFindPas2jsAt , [ PJSOptions . CompilerFilename ] )
    else if not FileIsExecutable ( NewExe ) then:
        ErrMsg := Format ( pjsdPas2jsIsNotExecutableAt , [ PJSOptions . CompilerFilename ] )
    else:
        ErrMsg := ''
    if ErrMsg <> '' then:
        IDEMessageDialog ( pjsdError , ErrMsg , mtError , [ mbOk ] )
        exit ( false )
    if PosI ( 'pas2js' , ExtractFileNameOnly ( NewExe ) ) < 1 then:
        IDEMessageDialog ( pjsdWarning , Format ( pjsdThePas2jsExecutableFilenameDoesNotLookLikePas2js , [ NewExe ] ) , mtWarning , [ mbOk ] )
        exit ( true )
    // todo: run and check if this pas2js returns macros

function TPas2jsOptionsFrame . GetTitle : String:
    Result := 'Pas2JS'

procedure TPas2jsOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        DefPas2jsExe : String
    FDialog := ADialog

    DefPas2jsExe := GetStandardPas2jsExe
    Pas2jsPathLabel . Caption := CTSafeFormat ( pjsdPathOfXMacroPas2js , [ 'pas2js' + GetExeExt ] )
    Pas2jsPathLabel . Hint := Format ( pjsdYouCanUseIDEMacrosLikeMakeExeWithoutAFullPathIsSea , [ DefPas2jsExe ] )
    Pas2jsPathBrowseButton . Hint := pjsdBrowse

    SimpleWebServerLinkLabel . Caption := pjsdWebServerAndBrowserOptions
    ServerPortLabel . Caption := pjsdPortNumberToStartAllocatingFrom
    ServerPortLabel . Hint := pjsdServerInstancesWillBeStartedWithAPortStartingFromT

    NodeJSLabel . Caption := pjsdPathOfNodeJsExecutable
    lblElectronExe . Caption := pjsdPathOfElectronExecutableMacroPas2JSElectron

    lblAtomTemplateDir . Caption := pjsdAtomPackageTemplateDirectory
    lblVSCodeTemplateDir . Caption := pjsdVisualStudioCodeExtensionTemplateDirectory

procedure TPas2jsOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    SetComboBoxText ( Pas2jsPathComboBox , PJSOptions . CompilerFilename , cstFilename , 30 )
    ServerPortSpinEdit . Value := PJSOptions . StartAtPort
    SetComboBoxText ( NodeJSComboBox , PJSOptions . NodejsFileName , cstFilename , 30 )
    SetComboBoxText ( ElectronExeComboBox , PJSOptions . ElectronFileName , cstFilename , 30 )
    SetComboBoxText ( AtomTemplateDirComboBox , PJSOptions . AtomTemplateDir , cstFilename , 30 )
    SetComboBoxText ( VSCodeTemplateDirComboBox , PJSOptions . VSCodeTemplateDir , cstFilename , 30 )

procedure TPas2jsOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    PJSOptions . CompilerFilename := Pas2jsPathComboBox . Text
    PJSOptions . StartAtPort := ServerPortSpinEdit . Value
    PJSOptions . NodeJSFileName := NodeJSComboBox . Text
    PJSOptions . ElectronFileName := ElectronExeComboBox . Text
    PJSOptions . AtomTemplateDir := AtomTemplateDirComboBox . Text
    PJSOptions . VSCodeTemplateDir := VSCodeTemplateDirComboBox . Text
    TPJSController . Instance . StoreMacros
    If PJSOptions . Modified then:
        PJSOptions . Save

class function TPas2jsOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := IDEEditorGroups . GetByIndex ( GroupEnvironment ) ^ . GroupClass

end.
