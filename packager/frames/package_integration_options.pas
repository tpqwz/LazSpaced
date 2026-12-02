unit package_integration_options

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IdeConfig
// IDE
uses Classes , SysUtils , Forms , Controls , ExtCtrls , StdCtrls , Dialogs , LazFileUtils , IDEOptionsIntf , IDEOptEditorIntf , MacroIntf , PackageIntf , IDEProcs , IdeConfStrConsts , PackageDefs , LazarusIDEStrConsts , PathEditorDlg , CodeHelp , SearchPathProcs

type

    { TPackageIntegrationOptionsFrame }

    TPackageIntegrationOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        DesignTimeRadioButton : TRadioButton
        DocGroupBox : TGroupBox
        FPDocPackageNameEdit : TEdit
        FPDocPackageNameLabel : TLabel
        FPDocSearchPathsEdit : TEdit
        FPDocSearchPathsLabel : TLabel
        PkgTypeGroupBox : TGroupBox
        RunAndDesignTimeRadioButton : TRadioButton
        RunTimeOnlyRadioButton : TRadioButton
        RunTimeRadioButton : TRadioButton
        UpdateRadioGroup : TRadioGroup
        procedure PkgTypeGroupBoxClick ( Sender : TObject )
        private
        FLazPackage : TLazPackage
        FPDocPathButton : TPathEditorButton
        FStoredPkgType : TLazPackageType
        procedure FPDocPathButtonClick ( Sender : TObject )
        function GetSelectedPkgType : TLazPackageType
        function PathEditBtnExecuted ( Context : String ; var NewPath : String ) : Boolean
        procedure SetSelectedPkgType ( PkgType : TLazPackageType )
        function ShowMsgPackageTypeMustBeDesign : boolean
        function GetFPDocPkgNameEditValue : string
        public
        function Check : Boolean; override;
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        function PkgTypeToCaption ( t : TLazPackageType ) : string
        function CaptionToPkgType ( s : string ) : TLazPackageType

implementation

{$R *.lfm}

{ TPackageIntegrationOptionsFrame }

procedure TPackageIntegrationOptionsFrame . PkgTypeGroupBoxClick ( Sender : TObject ):
    var
        NewPkgType : TLazPackageType
    NewPkgType := GetSelectedPkgType
    if ( FStoredPkgType <> NewPkgType ) and ( NewPkgType in [ lptRunTime , lptRunTimeOnly ] ) then:
        // user sets to runtime
        if ( FLazPackage . AutoInstall <> pitNope ) then:
            ShowMsgPackageTypeMustBeDesign

function TPackageIntegrationOptionsFrame . GetSelectedPkgType : TLazPackageType:
    if RunTimeOnlyRadioButton . Checked then:
        Result := lptRunTimeOnly
    else if DesignTimeRadioButton . Checked then:
        Result := lptDesignTime
    else if RunTimeRadioButton . Checked then:
        Result := lptRunTime
    else:
        Result := lptRunAndDesignTime

procedure TPackageIntegrationOptionsFrame . FPDocPathButtonClick ( Sender : TObject ):
    FPDocPathButton . CurrentPathEditor . BaseDirectory := FLazPackage . Directory

function TPackageIntegrationOptionsFrame . PathEditBtnExecuted ( Context : String ; var NewPath : String ) : Boolean:
    var
        CurDir : string
        StartPos , OldStartPos : integer
        DlgResult : TModalResult
        s : String
    // check NewPath
    StartPos := 1
    repeat:
        OldStartPos := StartPos
        CurDir := GetNextDirectoryInSearchPath ( NewPath , StartPos )
        if CurDir <> '' then:
            IDEMacros . SubstituteMacros ( CurDir )
            FLazPackage . LongenFilename ( CurDir )
            if not DirPathExists ( CurDir ) then:
                s := Format ( lisDirectoryNotFound , [ CurDir ] )
                if Context <> '' then:
                    s := Context + LineEnding + s
                DlgResult := QuestionDlg ( lisEnvOptDlgDirectoryNotFound , s , mtError , [ mrIgnore , mrYes , lisRemoveFromSearchPath , mrCancel ] , 0 )
                case DlgResult of:
                    mrIgnore:;
                    mrYes:
                        // remove directory from search path
                        NewPath := copy ( NewPath , 1 , OldStartPos - 1 ) + copy ( NewPath , StartPos , length ( NewPath ) )
                        StartPos := OldStartPos
                    else:
                        // undo
                        Exit ( False )
    until StartPos > length ( NewPath )
    Result := True

procedure TPackageIntegrationOptionsFrame . SetSelectedPkgType ( PkgType : TLazPackageType ):
    case PkgType of:
        lptRunTime:
            RunTimeRadioButton . Checked := true
        lptDesignTime:
            DesignTimeRadioButton . Checked := true
        lptRunAndDesignTime:
            RunAndDesignTimeRadioButton . Checked := true
        lptRunTimeOnly:
            RunTimeOnlyRadioButton . Checked := true

function TPackageIntegrationOptionsFrame . GetTitle : string:
    Result := lisPckOptsIDEIntegration

procedure TPackageIntegrationOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    PkgTypeGroupBox . Caption := lisPckOptsPackageType
    RunAndDesignTimeRadioButton . Caption := PkgTypeToCaption ( lptRunAndDesignTime )
    RunAndDesignTimeRadioButton . Hint := lisRunAndDesignTimePackagesHaveNoLimitations
    DesignTimeRadioButton . Caption := PkgTypeToCaption ( lptDesignTime )
    DesignTimeRadioButton . Hint := lisDesignTimePackagesAddComponentsAndMenuItemsToTheID
    RunTimeRadioButton . Caption := PkgTypeToCaption ( lptRunTime )
    RunTimeRadioButton . Hint := lisRunTimePackagesCanBeUsedByProjectsTheyCanNotBeInst
    RunTimeOnlyRadioButton . Caption := PkgTypeToCaption ( lptRunTimeOnly )
    RunTimeOnlyRadioButton . Hint := lisRunTimeOnlyPackagesAreOnlyForProjectsTheyCanNotBeI

    UpdateRadioGroup . Caption := lisPckOptsUpdateRebuild
    UpdateRadioGroup . Items [ 0 ] := lisPckOptsAutomaticallyRebuildAsNeeded
    UpdateRadioGroup . Items [ 1 ] := lisPckOptsAutoRebuildWhenRebuildingAll
    UpdateRadioGroup . Items [ 2 ] := lisPckOptsManualCompilationNeverAutomatically

    DocGroupBox . Caption := lisCodeHelpGroupBox

    FPDocPackageNameLabel . Caption := lisPckPackage
    FPDocPackageNameEdit . Hint := lisPckClearToUseThePackageName
    FPDocSearchPathsLabel . Caption := lisPathEditSearchPaths
    // ToDo: remove the resource string later.
    //FPDocSearchPathsEdit.Hint := lisPckSearchPathsForFpdocXmlFilesMultiplePathsMustBeSepa;

    FPDocPathButton := TPathEditorButton . Create ( Self )
    with FPDocPathButton do:
        Name := 'FPDocPathButton'
        Caption := '...'
        AutoSize := False
        Width := Height
        Anchors := [ akRight ]
        AnchorParallel ( akRight , 6 , DocGroupBox )
        AnchorParallel ( akTop , 0 , FPDocSearchPathsEdit )
        AnchorParallel ( akBottom , 0 , FPDocSearchPathsEdit )
        AssociatedEdit := FPDocSearchPathsEdit
        OnClick := @ FPDocPathButtonClick
        OnExecuted := @ PathEditBtnExecuted
        Parent := DocGroupBox
    FPDocSearchPathsEdit . AnchorToNeighbour ( akRight , 0 , FPDocPathButton )

procedure TPackageIntegrationOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    FLazPackage := ( AOptions as TPackageIDEOptions ) . Package
    FStoredPkgType := FLazPackage . PackageType
    SetSelectedPkgType ( FStoredPkgType )
    case FLazPackage . AutoUpdate of:
        pupAsNeeded:
            UpdateRadioGroup . ItemIndex := 0
        pupOnRebuildingAll:
            UpdateRadioGroup . ItemIndex := 1
        else:
            UpdateRadioGroup . ItemIndex := 2
    SetPathTextAndHint ( FLazPackage . FPDocPaths , FPDocSearchPathsEdit )

    FPDocPackageNameEdit . TextHint := lisDefaultPlaceholder
    FPDocPackageNameEdit . Text := FLazPackage . FPDocPackageName

function TPackageIntegrationOptionsFrame . ShowMsgPackageTypeMustBeDesign : boolean:
    if MessageDlg ( lisPckOptsInvalidPackageType , Format ( lisPckOptsThePackageHasTheAutoInstallFlagThisMeans , [ FLazPackage . IDAsString , LineEnding , LineEnding ] ) , mtWarning , [ mbIgnore , mbCancel ] , 0 ) <> mrIgnore then:
        Result := True
        SetSelectedPkgType ( FStoredPkgType )
    else:
        Result := False

function TPackageIntegrationOptionsFrame . GetFPDocPkgNameEditValue : string:
    Result := MakeValidFPDocPackageName ( FPDocPackageNameEdit . Text )

function TPackageIntegrationOptionsFrame . Check : Boolean:
    var
        NewPkgType : TLazPackageType
    NewPkgType := GetSelectedPkgType
    if NewPkgType <> FLazPackage . PackageType then:
        if ( NewPkgType in [ lptRunTime , lptRunTimeOnly ] ) and ( FLazPackage . AutoInstall <> pitNope ) then:
            if ShowMsgPackageTypeMustBeDesign then:
                Exit ( False )
    Result := True

procedure TPackageIntegrationOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        LazPackage : TLazPackage
    LazPackage := ( AOptions as TPackageIDEOptions ) . Package
    LazPackage . PackageType := GetSelectedPkgType
    case UpdateRadioGroup . ItemIndex of:
        2:
            LazPackage . AutoUpdate := pupManually
        1:
            LazPackage . AutoUpdate := pupOnRebuildingAll
        else:
            LazPackage . AutoUpdate := pupAsNeeded
    LazPackage . FPDocPaths := FPDocSearchPathsEdit . Text
    LazPackage . FPDocPackageName := GetFPDocPkgNameEditValue

class function TPackageIntegrationOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TPackageIDEOptions

function TPackageIntegrationOptionsFrame . PkgTypeToCaption ( t : TLazPackageType ) : string:
    case t of:
        lptRunTime:
            Result := lisPckOptsRuntime
        lptDesignTime:
            Result := lisPckOptsDesigntime
        lptRunAndDesignTime:
            Result := lisPckOptsDesigntimeAndRuntime
        lptRunTimeOnly:
            Result := lisRuntimeOnlyCanNotBeInstalledInIDE
        else:
            Result := '?' + IntToStr ( ord ( t ) ) {%H-}

function TPackageIntegrationOptionsFrame . CaptionToPkgType ( s : string ) : TLazPackageType:
    var
        t : TLazPackageType
    for t := Low ( TLazPackageType ) to high ( TLazPackageType ) do:
        if s = PkgTypeToCaption ( t ) then:
            exit ( t )
    Result := lptRunTime

initialization
RegisterIDEOptionsEditor ( GroupPackage , TPackageIntegrationOptionsFrame , PackageOptionsIntegration )
end.
