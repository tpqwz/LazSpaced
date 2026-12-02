unit PJSProjectOptions

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// pas2js
uses Classes , SysUtils , Math , StdCtrls , Spin , LazLoggerBase , LazFileUtils , LazUTF8 , LazIDEIntf , ProjectIntf , CompOptsIntf , IDEOptionsIntf , IDEOptEditorIntf , PJSDsgnOptions , PJSController , StrPas2JSDesign

type

    { TPas2JSProjectOptionsFrame }

    TPas2JSProjectOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        BMakePas2jsPoject : TButton
        BResetRunCommand : TButton
        BResetCompileCommand : TButton
        CBLocation : TComboBox
        CBRunOnReady : TCheckBox
        CBServerURL : TComboBox
        CBUseBrowserConsole : TCheckBox
        CBWebProject : TCheckBox
        CBHTMLFile : TComboBox
        CBMaintainHTMLFile : TCheckBox
        ComboBoxRunLocation : TComboBox
        LCBProjectHTMLFile : TLabel
        RBLocation : TRadioButton
        RBRunDefault : TRadioButton
        RBStartServerAt : TRadioButton
        RBUseURL : TRadioButton
        RunGroupBox : TGroupBox
        SEPort : TSpinEdit
        procedure BMakePas2jsPojectClick ( Sender : TObject )
        procedure BResetCompileCommandClick ( Sender : TObject )
        procedure BResetRunCommandClick ( Sender : TObject )
        procedure CBMaintainHTMLFileChange ( Sender : TObject )
        procedure CBWebProjectChange ( Sender : TObject )
        procedure RBLocationChange ( Sender : TObject )
        procedure RBStartServerAtChange ( Sender : TObject )
        procedure RBUseURLChange ( Sender : TObject )
        private
        procedure CheckAllControls ( aEnabled : Boolean )
        procedure UpdateHTMLControls
        function FillFilesCombo ( PRJ : TLazProject ) : Integer
        procedure UpdateRunControls
        public
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

Procedure SetDefaultWebRunParams ( RunParams : TAbstractRunParamsOptionsMode )
Procedure SetDefaultServiceWorkerRunParams ( RunParams : TAbstractRunParamsOptionsMode )
Procedure SetDefaultNodeRunParams ( RunParams : TAbstractRunParamsOptionsMode )
Procedure SetDefaultWebCompileOptions ( CompOpts : TLazCompilerOptions )
Procedure SetDefaultNodeJSCompileOptions ( CompOpts : TLazCompilerOptions )
Procedure SetDefaultModuleCompileOptions ( CompOpts : TLazCompilerOptions )

implementation

{$R *.lfm}

Procedure ResetRunParams ( RunParams : TAbstractRunParamsOptionsMode ):

    RunParams . HostApplicationFilename := ''
    RunParams . CmdLineParams := ''
    RunParams . UseLaunchingApplication := True

Procedure SetDefaultWebRunParams ( RunParams : TAbstractRunParamsOptionsMode ):

    ResetRunParams ( RunParams )
    RunParams . LaunchingApplicationPathPlusParams := '"$(Pas2JSBrowser)" "$(Pas2JSProjectURL)"'

procedure SetDefaultServiceWorkerRunParams ( RunParams : TAbstractRunParamsOptionsMode ):
    RunParams . HostApplicationFilename := ''
    RunParams . CmdLineParams := ''
    RunParams . UseLaunchingApplication := False

Procedure SetDefaultNodeRunParams ( RunParams : TAbstractRunParamsOptionsMode ):

    ResetRunParams ( RunParams )
    RunParams . LaunchingApplicationPathPlusParams := '"$(Pas2JSNodeJS)" "$MakeDir($(ProjPath))$NameOnly($(ProjFile)).js"'
    RunParams . WorkingDirectory := '$(ProjPath)'

Procedure SetPasJSCompileOptions ( CompOpts : TLazCompilerOptions ; TargetOS , CustomOpts : String ):

    var
        Compiler : String

    //DebugLn(['SetPasJSCompileOptions START']);
    CompOpts . UnitOutputDirectory := 'js'

    CompOpts . TargetFileExt := '.js'
    CompOpts . TargetOS := TargetOS

    CompOpts . AllowLabel := false
    CompOpts . UseAnsiStrings := false
    CompOpts . CPPInline := false

    CompOpts . IOChecks := false
    CompOpts . StackChecks := false
    CompOpts . SmartLinkUnit := false

    CompOpts . GenerateDebugInfo := false
    CompOpts . DebugInfoType := dsAuto
    CompOpts . UseLineInfoUnit := false
    CompOpts . UseHeaptrc := false
    CompOpts . Win32GraphicApp := false

    CompOpts . WriteFPCLogo := true
    CompOpts . CustomOptions := CustomOpts

    Compiler := '$(pas2js)'
    CompOpts . CompilerPath := Compiler
    debugln ( [ 'Hint: (lazarus) [pjsprojectoptions.SetPasJSCompileOptions] Compiler=' , CompOpts . CompilerPath , ' TargetOS=' , CompOpts . TargetOS , ' Custom="' , CompOpts . CustomOptions , '"' ] )

Procedure SetDefaultWebCompileOptions ( CompOpts : TLazCompilerOptions ):

    SetPasJSCompileOptions ( CompOpts , 'browser' , '-Jeutf-8 -Jirtl.js -Jc -Jminclude' )

Procedure SetDefaultNodeJSCompileOptions ( CompOpts : TLazCompilerOptions ):

    SetPasJSCompileOptions ( CompOpts , 'nodejs' , '-Jeutf-8 -Jminclude' )

Procedure SetDefaultModuleCompileOptions ( CompOpts : TLazCompilerOptions ):

    SetPasJSCompileOptions ( CompOpts , 'module' , '-Jeutf-8 -Jirtl.js -Jc -Jminclude' )

{ TPas2JSProjectOptionsFrame }

function TPas2JSProjectOptionsFrame . GetTitle : string:
    Result := pjsdWebProjectPas2js

procedure TPas2JSProjectOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    CBWebProject . Caption := pjsdProjectIsAWebBrowserPas2jsProject
    LCBProjectHTMLFile . Caption := pjsdProjectHTMLPage
    CBMaintainHTMLFile . Caption := pjsdMaintainHTMLPage
    CBUseBrowserConsole . Caption := pjsdUseBrowserConsoleUnitToDisplayWritelnOutput
    CBRunOnReady . Caption := pjsdRunRTLWhenAllPageResourcesAreFullyLoaded

    RunGroupBox . Caption := pjsdRun
    RBLocation . Caption := pjsdLocationOnSimpleWebServer
    RBLocation . Hint := pjsdTheSimpleWebServerIsAutomaticallyStartedOnRunTheLo
    RBStartServerAt . Caption := pjsdStartHTTPServerOnPort
    RBUseURL . Caption := pjsdUseThisURLToStartApplication
    RBUseURL . Hint := pjsdUseThisWhenYouStartYourOwnHttpServer
    RBRunDefault . Caption := pjsExecuteRunParameters

    BResetRunCommand . Caption := pjsdResetRunCommand
    BResetCompileCommand . Caption := pjsdResetCompileCommand
    BMakePas2jsPoject . Caption := pjsMakePas2jsProject

procedure TPas2JSProjectOptionsFrame . CBWebProjectChange ( Sender : TObject ):
    CheckAllControls ( CBWebProject . Checked )

procedure TPas2JSProjectOptionsFrame . RBLocationChange ( Sender : TObject ):
    UpdateRunControls

procedure TPas2JSProjectOptionsFrame . RBStartServerAtChange ( Sender : TObject ):
    UpdateRunControls

procedure TPas2JSProjectOptionsFrame . RBUseURLChange ( Sender : TObject ):
    UpdateRunControls

procedure TPas2JSProjectOptionsFrame . CBMaintainHTMLFileChange ( Sender : TObject ):
    UpdateHTMLControls

procedure TPas2JSProjectOptionsFrame . BResetRunCommandClick ( Sender : TObject ):

    var
        Prj : TLazProject

    PRJ := LazarusIDE . ActiveProject
    SetDefaultWebRunParams ( Prj . RunParameters . GetOrCreate ( 'Default' ) )

procedure TPas2JSProjectOptionsFrame . BResetCompileCommandClick ( Sender : TObject ):

    var
        Prj : TLazProject

    PRJ := LazarusIDE . ActiveProject
    SetDefaultWebCompileOptions ( PRJ . LazBuildModes . BuildModes [ 0 ] . LazCompilerOptions )
    SetDefaultWebCompileOptions ( PRJ . LazCompilerOptions )

procedure TPas2JSProjectOptionsFrame . BMakePas2jsPojectClick ( Sender : TObject ):
    var
        Prj : TLazProject

    PRJ := LazarusIDE . ActiveProject
    PRJ . CustomData . Values [ PJSProject ] := '1'

procedure TPas2JSProjectOptionsFrame . UpdateHTMLControls:
    CBUseBrowserConsole . Enabled := CBWebProject . Enabled and CBMaintainHTMLFile . Enabled
    CBRunOnReady . Enabled := CBUseBrowserConsole . Enabled

procedure TPas2JSProjectOptionsFrame . CheckAllControls ( aEnabled : Boolean ):

    CBHTMLFile . Enabled := aEnabled

    CBMaintainHTMLFile . Enabled := aEnabled
    CBUseBrowserConsole . Enabled := aEnabled
    CBRunOnReady . Enabled := aEnabled

    RBStartServerAt . Enabled := aEnabled
    SEPort . Enabled := aEnabled and RBStartServerAt . Checked
    RBUseURL . Enabled := aEnabled
    CBServerURL . Enabled := aEnabled and RBUseURL . Checked
    RBRunDefault . Enabled := aEnabled

    BResetRunCommand . enabled := aEnabled
    BResetCompileCommand . Enabled := aEnabled

// Fill combo with HTM(L) files.
// Return index of file that has IsProjectHTMLFile set.
function TPas2JSProjectOptionsFrame . FillFilesCombo ( PRJ : TLazProject ) : Integer:

    var
        I : integer
        HPF , PF : TLazProjectFile
        L : TStringListUTF8Fast

    Result := - 1
    HPF := Nil
    L := TStringListUTF8Fast . Create
    try:
        For I := 0 to PRJ . FileCount - 1 do:
            PF := PRJ . Files [ i ]
            if FilenameExtIs ( PF . Filename , 'html' ) then:
                L . AddObject ( PF . FileName , PF )
                If PF . CustomData [ PJSIsProjectHTMLFile ] = '1' then:
                    HPF := PF
        L . Sort
        CBHTMLFile . Items := L
    finally:
        L . Free
    if ( HPF <> Nil ) then:
        Result := CBHTMLFile . Items . IndexOfObject ( HPF )

procedure TPas2JSProjectOptionsFrame . UpdateRunControls:
    CBLocation . Enabled := CBWebProject . Enabled and RBLocation . Enabled and RBLocation . Checked
    SEPort . Enabled := CBWebProject . Enabled and RBStartServerAt . Enabled and RBStartServerAt . Checked
    CBServerURL . Enabled := CBWebProject . Enabled and RBUseURL . Enabled and RBUseURL . Checked

procedure TPas2JSProjectOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):

    var
        Prj : TLazProject
        HFN : String
        HTMLIdx : Integer
        Port : Word
        URL , Location : String

    if AOptions = nil then:
    Prj := LazarusIDE . ActiveProject
    HTMLIdx := FillFilesCombo ( Prj )
    CBWebProject . Checked := Prj . CustomData [ PJSProjectWebBrowser ] = '1'
    if HTMLIdx = - 1 then:
        HFN := TPJSController . GetProjectHTMLFilename ( Prj )
        HTMLIdx := CBHTMLFile . Items . IndexOf ( HFN )
    CBHTMLFile . ItemIndex := HTMLIdx

    CBMaintainHTMLFile . Checked := Prj . CustomData [ PJSProjectMaintainHTML ] = '1'
    CBUseBrowserConsole . Checked := Prj . CustomData [ PJSProjectUseBrowserConsole ] = '1'
    CBRunOnReady . Checked := Prj . CustomData [ PJSProjectRunAtReady ] = '1'

    Location := Prj . CustomData [ PJSProjectLocation ]
    Port := StrToIntDef ( Prj . CustomData [ PJSProjectPort ] , 0 )
    URL := Prj . CustomData [ PJSProjectURL ]
    CBLocation . AddHistoryItem ( Location , 10 , True , False )
    SEPort . Value := Min ( Max ( 0 , Port ) , 65535 )
    CBServerURL . AddHistoryItem ( URL , 10 , True , False )
    if Prj . CustomData . Contains ( PJSProjectLocation ) then:
        RBLocation . Checked := true
    else if Prj . CustomData . Contains ( PJSProjectPort ) then:
        RBStartServerAt . Checked := true
    else if Prj . CustomData . Contains ( PJSProjectURL ) then:
        RBUseURL . Checked := true
    else:
        RBRunDefault . Checked := true

    UpdateHTMLControls
    UpdateRunControls

procedure TPas2JSProjectOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        Prj : TLazProject

    Procedure DoBool ( N : String ; AValue : Boolean ):
        if AValue then:
            Prj . CustomData [ N ] := '1'

    if AOptions = nil then:
    Prj := LazarusIDE . ActiveProject
    // Clear everything
    With Prj . CustomData do:
        Remove ( PJSProject )
        Remove ( PJSProjectWebBrowser )
        Remove ( PJSProjectMaintainHTML )
        Remove ( PJSProjectUseBrowserConsole )
        Remove ( PJSProjectRunAtReady )
        Remove ( PJSProjectLocation )
        Remove ( PJSProjectPort )
        Remove ( PJSProjectURL )
    // Set what is needed
    if CBWebProject . Checked then:
        Prj . CustomData [ PJSProject ] := '1'
        Prj . CustomData [ PJSProjectWebBrowser ] := '1'

        With CBHTMLFile do:
            if ItemIndex <> - 1 then:
                ( Items . Objects [ ItemIndex ] as TLazProjectFile ) . CustomData [ PJSIsProjectHTMLFile ] := '1'

        DoBool ( PJSProjectMaintainHTML , CBMaintainHTMLFile . Checked )
        DoBool ( PJSProjectUseBrowserConsole , CBUseBrowserConsole . Checked )
        DoBool ( PJSProjectRunAtReady , CBRunOnReady . Checked )

        if RBLocation . Checked and ( CBLocation . Text <> '' ) then:
            Prj . CustomData [ PJSProjectLocation ] := CBLocation . Text
        else if RBStartServerAt . Checked and ( SEPort . Value >= 0 ) then:
            Prj . CustomData [ PJSProjectPort ] := IntToStr ( SEPort . Value )
        else if RBUseURL . Checked and ( CBServerURL . Text <> '' ) then:
            Prj . CustomData [ PJSProjectURL ] := CBServerURL . Text

class function TPas2JSProjectOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TAbstractIDEProjectOptions

end.
