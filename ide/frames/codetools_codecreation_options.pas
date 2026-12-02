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
}
unit codetools_codecreation_options

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// CodeTools
// IdeIntf
// IDE
uses SysUtils , FileUtil , StdCtrls , Dialogs , EditBtn , SourceChanger , IDEOptionsIntf , IDEOptEditorIntf , CodeToolsOptions , LazarusIDEStrConsts

type

    { TCodetoolsCodeCreationOptionsFrame }

    TCodetoolsCodeCreationOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        ForwardProcsInsertPolicyComboBox : TComboBox
        OverrideStringTypesWithFirstParamTypeCheckBox : TCheckBox
        TemplateFileEdit : TFileNameEdit
        UsesInsertPolicyComboBox : TComboBox
        ForwardProcsKeepOrderCheckBox : TCheckBox
        ForwardProcsInsertPolicyLabel : TLabel
        UsesInsertPolicyLabel : TLabel
        TemplateFileLabel : TLabel
        UpdateMultiProcSignaturesCheckBox : TCheckBox
        UpdateOtherProcSignaturesCaseCheckBox : TCheckBox
        GroupLocalVariablesCheckBox : TCheckBox
        private
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TCodetoolsCodeCreationOptionsFrame }

function TCodetoolsCodeCreationOptionsFrame . GetTitle : String:
    Result := dlgCodeCreation

procedure TCodetoolsCodeCreationOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    ForwardProcsInsertPolicyLabel . Caption := dlgForwardProcsInsertPolicy
    with ForwardProcsInsertPolicyComboBox do:
        with Items do:
            BeginUpdate
            Add ( dlgLast )
            Add ( dlgInFrontOfMethods )
            Add ( dlgBehindMethods )
            EndUpdate

    ForwardProcsKeepOrderCheckBox . Caption := dlgForwardProcsKeepOrder

    UsesInsertPolicyLabel . Caption := lisNewUnitsAreAddedToUsesSections
    with UsesInsertPolicyComboBox do:
        with Items do:
            BeginUpdate
            Add ( lisFirst )
            Add ( lisInFrontOfRelated )
            Add ( lisBehindRelated )
            Add ( dlgCDTLast )
            Add ( dlgAlphabetically )
            EndUpdate

    UpdateMultiProcSignaturesCheckBox . Caption := lisCTOUpdateMultipleProcedureSignatures
    UpdateOtherProcSignaturesCaseCheckBox . Caption := lisUpdateOtherProcedureSignaturesWhenOnlyLetterCaseHa
    GroupLocalVariablesCheckBox . Caption := lisGroupLocalVariables
    OverrideStringTypesWithFirstParamTypeCheckBox . Caption := lisOverrideStringTypesWithFirstParamType

    TemplateFileLabel . Caption := lisTemplateFile
    {$IFNDEF EnableCodeCompleteTemplates}
    TemplateFileLabel . Enabled := false ; TemplateFileEdit . Enabled := false
    {$ENDIF}

    TemplateFileEdit . DialogTitle := lisChooseAFileWithCodeToolsTemplates
    TemplateFileEdit . Filter := dlgFilterCodetoolsTemplateFile + ' (*.xml)|*.xml|' + dlgFilterAll + '|' + GetAllFilesMask

procedure TCodetoolsCodeCreationOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TCodetoolsOptions do:
        case ForwardProcBodyInsertPolicy of:
            fpipLast:
                ForwardProcsInsertPolicyComboBox . ItemIndex := 0
            fpipInFrontOfMethods:
                ForwardProcsInsertPolicyComboBox . ItemIndex := 1
            else:
                // fpipBehindMethods
                ForwardProcsInsertPolicyComboBox . ItemIndex := 2

        ForwardProcsKeepOrderCheckBox . Checked := KeepForwardProcOrder

        case UsesInsertPolicy of:
            uipFirst:
                UsesInsertPolicyComboBox . ItemIndex := 0
            uipInFrontOfRelated:
                UsesInsertPolicyComboBox . ItemIndex := 1
            uipBehindRelated:
                UsesInsertPolicyComboBox . ItemIndex := 2
            uipLast:
                UsesInsertPolicyComboBox . ItemIndex := 3
            else:
                //uipAlphabetically:
                UsesInsertPolicyComboBox . ItemIndex := 4

        UpdateMultiProcSignaturesCheckBox . Checked := UpdateMultiProcSignatures
        UpdateOtherProcSignaturesCaseCheckBox . Checked := UpdateOtherProcSignaturesCase
        GroupLocalVariablesCheckBox . Checked := GroupLocalVariables
        OverrideStringTypesWithFirstParamTypeCheckBox . Checked := OverrideStringTypesWithFirstParamType

        TemplateFileEdit . Text := CodeCompletionTemplateFileName

procedure TCodetoolsCodeCreationOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TCodetoolsOptions do:
        case ForwardProcsInsertPolicyComboBox . ItemIndex of:
            0:
                ForwardProcBodyInsertPolicy := fpipLast
            1:
                ForwardProcBodyInsertPolicy := fpipInFrontOfMethods
            2:
                ForwardProcBodyInsertPolicy := fpipBehindMethods

        KeepForwardProcOrder := ForwardProcsKeepOrderCheckBox . Checked

        case UsesInsertPolicyComboBox . ItemIndex of:
            0:
                UsesInsertPolicy := uipFirst
            1:
                UsesInsertPolicy := uipInFrontOfRelated
            2:
                UsesInsertPolicy := uipBehindRelated
            3:
                UsesInsertPolicy := uipLast
            else:
                UsesInsertPolicy := uipAlphabetically

        UpdateMultiProcSignatures := UpdateMultiProcSignaturesCheckBox . Checked
        UpdateOtherProcSignaturesCase := UpdateOtherProcSignaturesCaseCheckBox . Checked
        GroupLocalVariables := GroupLocalVariablesCheckBox . Checked
        OverrideStringTypesWithFirstParamType := OverrideStringTypesWithFirstParamTypeCheckBox . Checked

        CodeCompletionTemplateFileName := TemplateFileEdit . Text

class function TCodetoolsCodeCreationOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TCodeToolsOptions

initialization
RegisterIDEOptionsEditor ( GroupCodetools , TCodetoolsCodeCreationOptionsFrame , CdtOptionsCodeCreation )
end.
