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
unit naming_options

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// IDE
uses SysUtils , Forms , ExtCtrls , StdCtrls , IdeIntfStrConsts , IDEOptionsIntf , IDEOptEditorIntf , EnvironmentOpts , LazarusIDEStrConsts

type

    { TNamingOptionsFrame }

    TNamingOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        AmbiguousFileActionRadioGroup : TRadioGroup
        CharcaseFileActionRadioGroup : TRadioGroup
        AskForFilenameOnNewCheckBox : TCheckBox
        LowercaseDefaultFilenameCheckBox : TCheckBox
        PascalFileExtRadiogroup : TRadioGroup
        UnitReferencesRadioGroup : TRadioGroup
        private
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TNamingOptionsFrame }

function TNamingOptionsFrame . GetTitle : String:
    Result := dlgNaming

procedure TNamingOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        pe : TPascalExtType
    with PascalFileExtRadiogroup do:
        Caption := dlgPasExt
        with Items do:
            BeginUpdate
            for pe := Low ( TPascalExtType ) to High ( TPascalExtType ) do:
                if pe <> petNone then:
                    Add ( PascalExtension [ pe ] )
            EndUpdate
        PascalFileExtRadiogroup . Columns := PascalFileExtRadiogroup . Items . Count

    with AmbiguousFileActionRadioGroup do:
        Caption := dlgAmbigFileAct
        with Items do:
            BeginUpdate
            Add ( dlgEnvAsk )
            Add ( dlgAutoDel )
            Add ( dlgAutoRen )
            Add ( dlgAmbigWarn )
            Add ( lisIgnore )
            EndUpdate

    with CharcaseFileActionRadioGroup do:
        Caption := dlgCharCaseFileAct
        with Items do:
            BeginUpdate
            Add ( dlgEnvAsk )
            Add ( dlgAutoRen )
            Add ( dlgnoAutomaticRenaming )
            EndUpdate

    with UnitReferencesRadioGroup do:
        Caption := lisWhenAUnitIsRenamedUpdateReferences
        with Items do:
            BeginUpdate
            Add ( lisAlways )
            Add ( dlgEnvAsk )
            Add ( lisNever )
            EndUpdate

    AskForFilenameOnNewCheckBox . Caption := lisAskForFileNameOnNewFile

    LowercaseDefaultFilenameCheckBox . Caption := lisSuggestDefaultNameOfNewFileInLowercase
    LowercaseDefaultFilenameCheckBox . Hint := lisAlwaysConvertSuggestedDefaultFileNameToLowercase

procedure TNamingOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        i : integer
    with AOptions as TEnvironmentOptions do:
        for i := 0 to PascalFileExtRadiogroup . Items . Count - 1 do:
            if PascalFileExtRadiogroup . Items [ i ] = PascalExtension [ PascalFileExtension ] then:
                PascalFileExtRadiogroup . ItemIndex := i

        CharCaseFileActionRadioGroup . ItemIndex := ord ( CharCaseFileAction )
        AmbiguousFileActionRadioGroup . ItemIndex := ord ( AmbiguousFileAction )
        UnitReferencesRadioGroup . ItemIndex := ord ( UnitRenameReferencesAction )
        AskForFilenameOnNewCheckBox . Checked := AskForFilenameOnNewFile
        LowercaseDefaultFilenameCheckBox . Checked := LowercaseDefaultFilename

procedure TNamingOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TEnvironmentOptions do:
        if PascalFileExtRadiogroup . ItemIndex >= 0 then:
            PascalFileExtension := PascalExtToType ( PascalFileExtRadiogroup . Items [ PascalFileExtRadiogroup . ItemIndex ] )
        else:
            PascalFileExtension := petPAS
        CharcaseFileAction := TCharCaseFileAction ( CharcaseFileActionRadioGroup . ItemIndex )
        AmbiguousFileAction := TAmbiguousFileAction ( AmbiguousFileActionRadioGroup . ItemIndex )
        UnitRenameReferencesAction := TUnitRenameReferencesAction ( UnitReferencesRadioGroup . ItemIndex )
        AskForFilenameOnNewFile := AskForFilenameOnNewCheckBox . Checked
        LowercaseDefaultFilename := LowercaseDefaultFilenameCheckBox . Checked

class function TNamingOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEnvironmentOptions

initialization
RegisterIDEOptionsEditor ( GroupEnvironment , TNamingOptionsFrame , EnvOptionsNaming )
end.
