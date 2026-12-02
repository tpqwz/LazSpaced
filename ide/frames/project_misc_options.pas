unit project_misc_options

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
// IDE
uses SysUtils , Forms , Dialogs , ExtCtrls , StdCtrls , FileUtil , LazFileUtils , ProjectIntf , ProjectResourcesIntf , IDEOptionsIntf , IDEOptEditorIntf , Project , LazarusIDEStrConsts , EditableProject , SynHighlighterSQL

type

    { TProjectMiscOptionsFrame }

    TProjectMiscOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        AlwaysBuildCheckBox : TCheckBox
        Bevel1 : TBevel
        Bevel2 : TBevel
        Bevel3 : TBevel
        LRSInOutputDirCheckBox : TCheckBox
        MainUnitHasCreateFormStatementsCheckBox : TCheckBox
        CompatibilityModeCheckBox : TCheckBox
        MainUnitHasTitleStatementCheckBox : TCheckBox
        MainUnitHasScaledStatementCheckBox : TCheckBox
        MainUnitHasUsesSectionForAllUnitsCheckBox : TCheckBox
        MainUnitIsPascalSourceCheckBox : TCheckBox
        PathDelimComboBox : TComboBox
        PathDelimLabel : TLabel
        ResourceGroupBox : TGroupBox
        SQLDialectComboBox : TComboBox
        OverrideGlobalSQLDialectCheckBox : TCheckBox
        RunnableCheckBox : TCheckBox
        UseDesignTimePkgsCheckBox : TCheckBox
        UseFPCResourcesRadioButton : TRadioButton
        UseLRSFilesRadioButton : TRadioButton
        procedure OverrideGlobalSQLDialectCheckBoxChange ( Sender : TObject )
        private
        public
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TProjectMiscOptionsFrame }

procedure TProjectMiscOptionsFrame . OverrideGlobalSQLDialectCheckBoxChange ( Sender : TObject ):
    SQLDialectComboBox . Enabled := OverrideGlobalSQLDialectCheckBox . Checked

function TProjectMiscOptionsFrame . GetTitle : string:
    Result := dlgPOMisc

procedure TProjectMiscOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        sd : TSQLDialect
    MainUnitIsPascalSourceCheckBox . Caption := lisMainUnitIsPascalSource
    MainUnitIsPascalSourceCheckBox . Hint := lisMainUnitIsPascalSourceHint
    MainUnitHasUsesSectionForAllUnitsCheckBox . Caption := lisMainUnitHasUsesSectionContainingAllUnitsOfProject
    MainUnitHasUsesSectionForAllUnitsCheckBox . Hint := lisNewUnitsAreAddedToUsesSections
    MainUnitHasCreateFormStatementsCheckBox . Caption := lisUpdateApplicationCreateForm
    MainUnitHasCreateFormStatementsCheckBox . Hint := lisUsedForAutoCreatedForms
    MainUnitHasTitleStatementCheckBox . Caption := lisUpdateApplicationTitleStatement
    MainUnitHasTitleStatementCheckBox . Hint := lisIdeMaintainsTheTitleInMainUnit
    MainUnitHasScaledStatementCheckBox . Caption := lisUpdateApplicationScaledStatement

    MainUnitHasScaledStatementCheckBox . Hint := lisIdeMaintainsScaledInMainUnit
    CompatibilityModeCheckBox . Caption := lisLPICompatibilityModeCheckBox
    CompatibilityModeCheckBox . Hint := lisLPICompatibilityModeCheckBoxHint
    RunnableCheckBox . Caption := lisProjectIsRunnable
    RunnableCheckBox . Hint := lisProjectIsRunnableHint
    UseDesignTimePkgsCheckBox . Caption := lisUseDesignTimePackages
    UseDesignTimePkgsCheckBox . Hint := lisThisIsTestProjectForDesignTimePackage
    AlwaysBuildCheckBox . Caption := lisProjOptsAlwaysBuildEvenIfNothingChanged
    AlwaysBuildCheckBox . Hint := lisProjOptsAlwaysBuildHint
    LRSInOutputDirCheckBox . Caption := lisPutLrsFilesInOutputDirectory
    LRSInOutputDirCheckBox . Hint := lisPutLrsFilesInOutputDirectoryHint
    ResourceGroupBox . Caption := lisResourceTypeOfNewFiles
    UseLRSFilesRadioButton . Caption := lisLrsIncludeFiles
    UseLRSFilesRadioButton . Hint := lisAutomaticallyConvertLfmToLrs
    UseFPCResourcesRadioButton . Caption := lisFPCResources
    UseFPCResourcesRadioButton . Hint := lisDelphiCompatibleResources
    PathDelimLabel . Caption := lisStorePathDelimitersAndAs
    PathDelimComboBox . Items . Text := lisDoNotChange + LineEnding + lisChangeToUnix + LineEnding + lisChangeToWindows
    OverrideGlobalSQLDialectCheckBox . Checked := False
    OverrideGlobalSQLDialectCheckBox . Caption := lisSQLHighlighterDialect
    SQLDialectComboBox . Enabled := False
    SQLDialectComboBox . Items . Clear
    SQLDialectComboBox . Sorted := True
    for sd := Low ( TSQLDialect ) to High ( TSQLDialect ) do:
        SQLDialectComboBox . Items . AddObject ( SQLDialectToName ( sd ) , TObject ( PtrInt ( Ord ( sd ) ) ) )
    SQLDialectComboBox . ItemIndex := 0

procedure TProjectMiscOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with ( AOptions as TProjectIDEOptions ) . Project as TEditableProject do:
        MainUnitIsPascalSourceCheckBox . Checked := ( pfMainUnitIsPascalSource in Flags )
        MainUnitHasUsesSectionForAllUnitsCheckBox . Checked := ( pfMainUnitHasUsesSectionForAllUnits in Flags )
        if TProjectIDEOptions ( AOptions ) . LclApp then:
            MainUnitHasCreateFormStatementsCheckBox . Checked := ( pfMainUnitHasCreateFormStatements in Flags )
            MainUnitHasTitleStatementCheckBox . Checked := ( pfMainUnitHasTitleStatement in Flags )
            MainUnitHasScaledStatementCheckBox . Checked := ( pfMainUnitHasScaledStatement in Flags )
        else:
            // Disable these for a console program.
            MainUnitHasCreateFormStatementsCheckBox . Enabled := False
            MainUnitHasTitleStatementCheckBox . Enabled := False
            MainUnitHasScaledStatementCheckBox . Enabled := False
        CompatibilityModeCheckBox . Checked := ( pfCompatibilityMode in Flags )
        RunnableCheckBox . Checked := ( pfRunnable in Flags )
        UseDesignTimePkgsCheckBox . Checked := ( pfUseDesignTimePackages in Flags )
        AlwaysBuildCheckBox . Checked := ( pfAlwaysBuild in Flags )
        LRSInOutputDirCheckBox . Checked := ( pfLRSFilesInOutputDirectory in Flags )
        case ProjResources . ResourceType of:
            rtLRS:
                UseLRSFilesRadioButton . Checked := True
            rtRes:
                UseFPCResourcesRadioButton . Checked := True
        case StorePathDelim of:
            pdsNone:
                PathDelimComboBox . ItemIndex := 0
            pdsSystem:
                if PathDelim = '/' then:
                    {%H-}
                    PathDelimComboBox . ItemIndex := 1
                else:
                    {%H-}
                    PathDelimComboBox . ItemIndex := 2
            pdsUnix:
                PathDelimComboBox . ItemIndex := 1
            pdsWindows:
                PathDelimComboBox . ItemIndex := 2
        if OverrideGlobalSqlDialect then:
            SQLDialectComboBox . ItemIndex := SQLDialectComboBox . Items . IndexOfObject ( TObject ( PtrInt ( Ord ( SQLDialect ) ) ) )
        else:
            SQLDialectComboBox . ItemIndex := SQLDialectComboBox . Items . IndexOfObject ( TObject ( PtrInt ( Ord ( sqlStandard ) ) ) )
        OverrideGlobalSQLDialectCheckBox . Checked := OverrideGlobalSqlDialect

procedure TProjectMiscOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        Project : TEditableProject
        NewFlags : TProjectFlags

    procedure SetProjectFlag ( AFlag : TProjectFlag ; AValue : Boolean ):
        if AValue then:
            Include ( NewFlags , AFlag )
        else:
            Exclude ( NewFlags , AFlag )

    Project := ( AOptions as TProjectIDEOptions ) . Project as TEditableProject
    NewFlags := Project . Flags
    SetProjectFlag ( pfMainUnitIsPascalSource , MainUnitIsPascalSourceCheckBox . Checked )
    SetProjectFlag ( pfMainUnitHasUsesSectionForAllUnits , MainUnitHasUsesSectionForAllUnitsCheckBox . Checked )
    SetProjectFlag ( pfMainUnitHasCreateFormStatements , MainUnitHasCreateFormStatementsCheckBox . Checked )
    SetProjectFlag ( pfMainUnitHasTitleStatement , MainUnitHasTitleStatementCheckBox . Checked )
    SetProjectFlag ( pfMainUnitHasScaledStatement , MainUnitHasScaledStatementCheckBox . Checked )
    SetProjectFlag ( pfCompatibilityMode , CompatibilityModeCheckBox . Checked )
    SetProjectFlag ( pfRunnable , RunnableCheckBox . Checked )
    SetProjectFlag ( pfUseDesignTimePackages , UseDesignTimePkgsCheckBox . Checked )
    SetProjectFlag ( pfAlwaysBuild , AlwaysBuildCheckBox . Checked )
    SetProjectFlag ( pfLRSFilesInOutputDirectory , LRSInOutputDirCheckBox . Checked )
    Project . Flags := NewFlags
    if UseLRSFilesRadioButton . Checked then:
        Project . ProjResources . ResourceType := rtLRS
    else:
        Project . ProjResources . ResourceType := rtRes
    case PathDelimComboBox . ItemIndex of:
        0:
            Project . StorePathDelim := pdsNone
        1:
            Project . StorePathDelim := pdsUnix
        2:
            Project . StorePathDelim := pdsWindows
    Project . OverrideGlobalSqlDialect := OverrideGlobalSQLDialectCheckBox . Checked
    if OverrideGlobalSQLDialectCheckBox . Checked then:
        Project . SQLDialect := TSQLDialect ( PtrInt ( SQLDialectComboBox . Items . Objects [ SQLDialectComboBox . ItemIndex ] ) )
    else:
        Project . SQLDialect := sqlStandard

class function TProjectMiscOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TProjectIDEOptions

initialization
RegisterIDEOptionsEditor ( GroupProject , TProjectMiscOptionsFrame , ProjectOptionsMisc )

end.
