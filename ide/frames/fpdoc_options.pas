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
unit fpdoc_options

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IDE
uses SysUtils , Dialogs , StdCtrls , EditBtn , Buttons , LazStringUtils , IDEOptionsIntf , IDEOptEditorIntf , IDEImagesIntf , EnvironmentOpts , LazarusIDEStrConsts

type

    { TFpDocOptionsFrame }

    TFpDocOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        LazDocAddPathButton : TBitBtn
        LazDocDeletePathButton : TBitBtn
        LazDocListBox : TListBox
        LazDocPathEdit : TDirectoryEdit
        LazDocPathsGroupBox : TGroupBox
        procedure LazDocDeletePathButtonClick ( Sender : TObject )
        procedure LazDocAddPathButtonClick ( Sender : TObject )
        procedure LazDocListBoxSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        procedure LazDocPathEditChange ( Sender : TObject )
        private
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TFpDocOptionsFrame }

function TFpDocOptionsFrame . GetTitle : String:
    Result := lisFPDocEditor

procedure TFpDocOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    LazDocPathsGroupBox . Caption := lisCodeHelpGroupBox
    LazDocAddPathButton . Caption := lisCodeHelpAddPathButton
    IDEImages . AssignImage ( LazDocAddPathButton , 'laz_add' )
    LazDocDeletePathButton . Caption := lisCodeHelpDeletePathButton
    IDEImages . AssignImage ( LazDocDeletePathButton , 'laz_delete' )

    LazDocPathEdit . Clear

procedure TFpDocOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TEnvironmentOptions do:
        SplitString ( FPDocPaths , ';' , LazDocListBox . Items )

procedure TFpDocOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TEnvironmentOptions do:
        FPDocPaths := StringListToText ( LazDocListBox . Items , ';' , true )

procedure TFpDocOptionsFrame . LazDocAddPathButtonClick ( Sender : TObject ):
    if LazDocPathEdit . Text <> '' then:
        LazDocListBox . Items . Add ( LazDocPathEdit . Text )
        LazDocPathEdit . Text := ''

procedure TFpDocOptionsFrame . LazDocDeletePathButtonClick ( Sender : TObject ):
    if LazDocListBox . ItemIndex >= 0 then:
        LazDocListBox . Items . Delete ( LazDocListBox . ItemIndex )
        LazDocListBoxSelectionChange ( LazDocListBox , True )

procedure TFpDocOptionsFrame . LazDocListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    LazDocDeletePathButton . Enabled := ( Sender as TListBox ) . ItemIndex <> - 1

procedure TFpDocOptionsFrame . LazDocPathEditChange ( Sender : TObject ):
    LazDocAddPathButton . Enabled := LazDocPathEdit . Text <> ''

class function TFpDocOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEnvironmentOptions

initialization
RegisterIDEOptionsEditor ( GroupEnvironment , TFpDocOptionsFrame , EnvOptionsFpDoc )
end.
