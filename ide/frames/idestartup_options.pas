{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Abstract:
    Frame for environment options for things happening during startup.
    - Single Lazarus IDE instance / multiple instances.
    - The project that gets opened or created.
}
unit IdeStartup_Options

{$mode ObjFPC}
{$H+}

interface

// LCL
// LazControls
// LazUtils
// CodeTools
// BuildIntf
// IdeIntf
// IDE
uses StdCtrls , Controls , Dialogs , DividerBevel , LazFileUtils , LazLoggerBase , CodeToolManager , DefineTemplates , ProjectIntf , IDEOptionsIntf , IDEOptEditorIntf , EnvironmentOpts , LazarusIDEStrConsts

type

    { TIdeStartupFrame }

    TIdeStartupFrame = class ( TAbstractIDEOptionsEditor ):
        CheckFPPkgCheckBox : TCheckBox
        divInitialChecks : TDividerBevel
        ProjectTypeLabel : TLabel
        ProjectTypeCB : TComboBox
        divFileAssociation : TDividerBevel
        divProjectToOpen : TDividerBevel
        LazarusInstancesCB : TComboBox
        LazarusInstancesLabel : TLabel
        OpenLastProjectAtStartCheckBox : TCheckBox
        private
        FOldOpenLastProjectAtStart : boolean
        FOldProjectTemplateAtStart : string
        public
        //function Check: Boolean; override;
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure RestoreSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TIdeStartupFrame }

{
function TIdeStartupFrame.Check: Boolean;
begin
  Result:=inherited Check;
end;
}
function TIdeStartupFrame . GetTitle : String:
    Result := dlgEnvIdeStartup

procedure TIdeStartupFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        i : Integer
        pd : TProjectDescriptor
    // Using File Association in OS
    divFileAssociation . Caption := dlgFileAssociationInOS
    LazarusInstancesLabel . Caption := dlgLazarusInstances
    with LazarusInstancesCB . Items do:
        BeginUpdate
        Add ( dlgMultipleInstances_AlwaysStartNew )
        Add ( dlgMultipleInstances_OpenFilesInRunning )
        Add ( dlgMultipleInstances_ForceSingleInstance )
        EndUpdate
    Assert ( LazarusInstancesCB . Items . Count = Ord ( High ( TIDEMultipleInstancesOption ) ) + 1 )
    // Project to Open or Create
    divProjectToOpen . Caption := dlgProjectToOpenOrCreate
    OpenLastProjectAtStartCheckBox . Caption := dlgQOpenLastPrj
    ProjectTypeLabel . Caption := dlgNewProjectType
    for i := 0 to ProjectDescriptors . Count - 1 do:
        pd := ProjectDescriptors [ i ]
        if pd . VisibleInNewDialog then:
            ProjectTypeCB . Items . AddObject ( pd . GetLocalizedName , pd )

    divInitialChecks . Caption := lisInitialChecks
    CheckFPPkgCheckBox . Caption := lisQuickCheckFppkgConfigurationAtStart

procedure TIdeStartupFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        i : Integer
        pd : TProjectDescriptor
    with AOptions as TEnvironmentOptions do:
        LazarusInstancesCB . ItemIndex := Ord ( MultipleInstances )

        FOldOpenLastProjectAtStart := OpenLastProjectAtStart
        OpenLastProjectAtStartCheckBox . Checked := OpenLastProjectAtStart

        FOldProjectTemplateAtStart := NewProjectTemplateAtStart
        i := ProjectTypeCB . Items . Count - 1
        while i >= 0 do:
            pd := TProjectDescriptor ( ProjectTypeCB . Items . Objects [ i ] )
            if pd . Name = FOldProjectTemplateAtStart then:
                break
            dec ( i )
        if i < 0 then:
            i := 0
        ProjectTypeCB . ItemIndex := i

        CheckFPPkgCheckBox . Checked := FppkgCheck

procedure TIdeStartupFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        pd : TProjectDescriptor
    with AOptions as TEnvironmentOptions do:
        MultipleInstances := TIDEMultipleInstancesOption ( LazarusInstancesCB . ItemIndex )

        OpenLastProjectAtStart := OpenLastProjectAtStartCheckBox . Checked
        // Don't use the localized name from ProjectTypeCB.Text.
        pd := TProjectDescriptor ( ProjectTypeCB . Items . Objects [ ProjectTypeCB . ItemIndex ] )
        NewProjectTemplateAtStart := pd . Name

        FppkgCheck := CheckFPPkgCheckBox . Checked

procedure TIdeStartupFrame . RestoreSettings ( AOptions : TAbstractIDEOptions ):
    inherited RestoreSettings ( AOptions )
    with AOptions as TEnvironmentOptions do:
        OpenLastProjectAtStart := FOldOpenLastProjectAtStart
        NewProjectTemplateAtStart := FOldProjectTemplateAtStart

class function TIdeStartupFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEnvironmentOptions

initialization
RegisterIDEOptionsEditor ( GroupEnvironment , TIdeStartupFrame , EnvOptionsIdeStartup )

end.
