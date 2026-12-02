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
unit codetools_wordpolicy_options

{$mode objfpc}
{$H+}

interface

// LCL
// CodeTools
// IdeIntf
// IDE
uses SysUtils , ExtCtrls , StdCtrls , SourceChanger , IDEOptionsIntf , IDEOptEditorIntf , CodeToolsOptions , LazarusIDEStrConsts

type

    { TCodetoolsWordPolicyOptionsFrame }

    TCodetoolsWordPolicyOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        WordExceptionsMemo : TMemo
        WordExceptionsGroupBox : TGroupBox
        IdentifierPolicyRadioGroup : TRadioGroup
        KeyWordPolicyRadioGroup : TRadioGroup
        private
        { private declarations }
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TCodetoolsWordPolicyOptionsFrame }

function TCodetoolsWordPolicyOptionsFrame . GetTitle : String:
    Result := dlgWordsPolicies

procedure TCodetoolsWordPolicyOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    with KeyWordPolicyRadioGroup do:
        Caption := dlgKeywordPolicy
        with Items do:
            BeginUpdate
            Add ( dlgEnvNone )
            Add ( dlgCDTLower )
            Add ( dlgCDTUPPERCASE )
            Add ( dlg1UP2low )
            EndUpdate

    with IdentifierPolicyRadioGroup do:
        Caption := dlgIdentifierPolicy
        with Items do:
            BeginUpdate
            Add ( dlgEnvNone )
            Add ( dlgCDTLower )
            Add ( dlgCDTUPPERCASE )
            Add ( dlg1UP2low )
            EndUpdate

    WordExceptionsGroupBox . Caption := dlgWordExceptions

procedure TCodetoolsWordPolicyOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TCodetoolsOptions do:
        case KeyWordPolicy of:
            wpLowerCase:
                KeyWordPolicyRadioGroup . ItemIndex := 1
            wpUpperCase:
                KeyWordPolicyRadioGroup . ItemIndex := 2
            wpLowerCaseFirstLetterUp:
                KeyWordPolicyRadioGroup . ItemIndex := 3
            else:
                // wpNone
                KeyWordPolicyRadioGroup . ItemIndex := 0
        case IdentifierPolicy of:
            wpLowerCase:
                IdentifierPolicyRadioGroup . ItemIndex := 1
            wpUpperCase:
                IdentifierPolicyRadioGroup . ItemIndex := 2
            wpLowerCaseFirstLetterUp:
                IdentifierPolicyRadioGroup . ItemIndex := 3
            else:
                // wpNone
                IdentifierPolicyRadioGroup . ItemIndex := 0
        WordExceptionsMemo . Lines . Assign ( WordPolicyExceptions )

procedure TCodetoolsWordPolicyOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TCodetoolsOptions do:
        case KeyWordPolicyRadioGroup . ItemIndex of:
            0:
                KeyWordPolicy := wpNone
            1:
                KeyWordPolicy := wpLowerCase
            2:
                KeyWordPolicy := wpUpperCase
            3:
                KeyWordPolicy := wpLowerCaseFirstLetterUp
        case IdentifierPolicyRadioGroup . ItemIndex of:
            0:
                IdentifierPolicy := wpNone
            1:
                IdentifierPolicy := wpLowerCase
            2:
                IdentifierPolicy := wpUpperCase
            3:
                IdentifierPolicy := wpLowerCaseFirstLetterUp
        WordPolicyExceptions . Assign ( WordExceptionsMemo . Lines )

class function TCodetoolsWordPolicyOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TCodetoolsOptions

initialization
RegisterIDEOptionsEditor ( GroupCodetools , TCodetoolsWordPolicyOptionsFrame , CdtOptionsWords )
end.
