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

  Author: Michael Van Canneyt
}
unit FrmMakeSkel

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , Buttons , StdCtrls , EditBtn , ButtonPanel , ExtCtrls

type

    { TMakeSkelForm }

    TMakeSkelForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        CBDisableArguments : TCheckBox
        CBDisableErrors : TCheckBox
        CBDisablePrivate : TCheckBox
        CBDisableProtected : TCheckBox
        CBDisableResults : TCheckBox
        CBDisableSeeAlso : TCheckBox
        EAdditionalOptions : TEdit
        EPackage : TEdit
        FEinputFile : TFileNameEdit
        FEoutputFIle : TFileNameEdit
        Label1 : TLabel
        Label2 : TLabel
        Label3 : TLabel
        LEPackage : TLabel
        Panel1 : TGroupBox
        Panel2 : TGroupBox
        procedure CheckEnabled ( Sender : TObject )
        private
        procedure CheckOKEnabled
        function InputFileOK : Boolean
        function OutputFileOK : Boolean
        function PackageOK : Boolean
        { private declarations }
        public
        { public declarations }

var
    MakeSkelForm : TMakeSkelForm

implementation

{$R *.lfm}

{ TMakeSkelForm }

procedure TMakeSkelForm . CheckEnabled ( Sender : TObject ):
    CheckOKEnabled

procedure TMakeSkelForm . CheckOKEnabled:
    ButtonPanel1 . OkButton . Enabled := PackageOK and InputFileOK and OutputFileOK

Function TMakeSkelForm . PackageOK : Boolean:

    Result := IsValidIdent ( EPackage . Text )

Function TMakeSkelForm . InputFileOK : Boolean:

    Result := ( FEInputFile . Text <> '' ) and ( FEInputFile . Text <> FEOutputFile . Text )

Function TMakeSkelForm . OutputFileOK : Boolean:

    Result := ( FEOutputFile . Text <> '' ) and ( FEInputFile . Text <> FEOutputFile . Text )

end.
