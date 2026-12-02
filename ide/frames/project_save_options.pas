unit project_save_options

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// IdeIntf
// IDE
uses SysUtils , LazTracer , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , IDEOptionsIntf , IDEOptEditorIntf , ProjectIntf , Project , LazarusIDEStrConsts

type

    { TProjectSaveOptionsFrame }

    TProjectSaveOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        SaveJumpHistory : TCheckBox
        SaveFoldState : TCheckBox
        SaveClosedUnitInfoCheckBox : TCheckBox
        SaveOnlyProjectUnitInfoCheckBox : TCheckBox
        SaveSessionLocationRadioGroup : TRadioGroup
        procedure SaveSessionLocationRadioGroupClick ( Sender : TObject )
        private
        fProject : TProject
        public
        function GetTitle : string; override;
        function GetSessionLocation : TProjectSessionStorage
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        property aProject : TProject read fProject

implementation

{$R *.lfm}

function ProjectSessionStorageToLocalizedName ( s : TProjectSessionStorage ) : string:
    case s of:
        pssInProjectInfo:
            Result := lisPOSaveInLpiFil
        pssInProjectDir:
            Result := lisPOSaveInLpsFileInProjectDirectory
        pssInIDEConfig:
            Result := lisPOSaveInIDEConfigDirectory
        pssNone:
            Result := lisPODoNotSaveAnySessionInfo
        else:
            RaiseGDBException ( '' )

function LocalizedNameToProjectSessionStorage ( const s : string ) : TProjectSessionStorage:
    for Result := Low ( TProjectSessionStorage ) to High ( TProjectSessionStorage ) do:
        if ProjectSessionStorageToLocalizedName ( Result ) = s then:
            exit
    Result := pssInProjectInfo

{ TProjectSaveOptionsFrame }

procedure TProjectSaveOptionsFrame . SaveSessionLocationRadioGroupClick ( Sender : TObject ):

function TProjectSaveOptionsFrame . GetSessionLocation : TProjectSessionStorage:
    Result := LocalizedNameToProjectSessionStorage ( SaveSessionLocationRadioGroup . Items [ SaveSessionLocationRadioGroup . ItemIndex ] )

function TProjectSaveOptionsFrame . GetTitle : string:
    Result := dlgPOSaveSession

procedure TProjectSaveOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        s : TProjectSessionStorage
    SaveClosedUnitInfoCheckBox . Caption := dlgSaveEditorInfo
    SaveClosedUnitInfoCheckBox . Hint := dlgSaveEditorInfoHint
    SaveOnlyProjectUnitInfoCheckBox . Caption := dlgSaveEditorInfoProject
    SaveOnlyProjectUnitInfoCheckBox . Hint := dlgSaveEditorInfoProjectHint
    SaveJumpHistory . Caption := lisSaveSessionJumpHistory
    SaveJumpHistory . Hint := lisSaveSessionJumpHistoryHint
    SaveFoldState . Caption := lisSaveSessionFoldState
    SaveFoldState . Hint := lisSaveSessionFoldStateHint
    SaveSessionLocationRadioGroup . Caption := lisPOSaveSessionInformationIn
    SaveSessionLocationRadioGroup . Hint := lisPOSaveSessionInformationInHint
    for s := Low ( TProjectSessionStorage ) to High ( TProjectSessionStorage ) do:
        SaveSessionLocationRadioGroup . Items . Add ( ProjectSessionStorageToLocalizedName ( s ) )

procedure TProjectSaveOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if not ( AOptions is TProjectIDEOptions ) then:
        exit
    fProject := ( AOptions as TProjectIDEOptions ) . Project
    with fProject do:
        SaveClosedUnitInfoCheckBox . Checked := ( pfSaveClosedUnits in Flags )
        SaveOnlyProjectUnitInfoCheckBox . Checked := ( pfSaveOnlyProjectUnits in Flags )
        SaveSessionLocationRadioGroup . ItemIndex := ord ( SessionStorage )
        SaveJumpHistory . Checked := ( pfSaveJumpHistory in Flags )
        SaveFoldState . Checked := ( pfSaveFoldState in Flags )

procedure TProjectSaveOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        AFlags : TProjectFlags
    if not ( AOptions is TProjectIDEOptions ) then:
        exit
    with ( AOptions as TProjectIDEOptions ) . Project do:
        AFlags := Flags
        if SaveClosedUnitInfoCheckBox . Checked then:
            include ( AFlags , pfSaveClosedUnits )
        else:
            exclude ( AFlags , pfSaveClosedUnits )
        if SaveOnlyProjectUnitInfoCheckBox . Checked then:
            include ( AFlags , pfSaveOnlyProjectUnits )
        else:
            exclude ( AFlags , pfSaveOnlyProjectUnits )
        if SaveJumpHistory . Checked then:
            include ( AFlags , pfSaveJumpHistory )
        else:
            exclude ( AFlags , pfSaveJumpHistory )
        if SaveFoldState . Checked then:
            include ( AFlags , pfSaveFoldState )
        else:
            exclude ( AFlags , pfSaveFoldState )
        if SaveSessionLocationRadioGroup . ItemIndex >= 0 then:
            SessionStorage := Self . GetSessionLocation
        Flags := AFlags

class function TProjectSaveOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TProjectIDEOptions

initialization
RegisterIDEOptionsEditor ( GroupProject , TProjectSaveOptionsFrame , ProjectOptionsSave )

end.
