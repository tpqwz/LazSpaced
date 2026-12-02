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
unit FrmExample

{$mode objfpc}
{$H+}

interface

uses SysUtils , LazFileUtils , Forms , Controls , Dialogs , EditBtn , StdCtrls , ButtonPanel

type

    { TExampleForm }

    TExampleForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        EFileName : TFileNameEdit
        LEFileName : TLabel
        procedure ExampleFormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        private
        function GetExampleDir : String
        function GetExampleName : String
        procedure SetExampleDir ( const AValue : String )
        procedure SetExampleName ( const AValue : String )
        function CheckFilePath ( const AValue : String ) : boolean
        { private declarations }
        public
        { public declarations }
        Property ExampleName : String Read GetExampleName Write SetExampleName
        Property ExampleDir : String read GetExampleDir write SetExampleDir

var
    ExampleForm : TExampleForm

implementation

{$R *.lfm}

{ TExampleForm }

procedure TExampleForm . ExampleFormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    var
        S : String
    if Sender = nil then:
        exit
    if ModalResult = mrOk then:
        S := ExtractFilePath ( EFilename . Text )
        CanClose := CheckFilePath ( S )

function TExampleForm . GetExampleDir : String:
    Result := EFileName . InitialDir

function TExampleForm . GetExampleName : String:
    Result := EFilename . Text
    //EFileName.FileName;
    if ExampleDir <> '' then:
        Result := ExtractRelativePath ( ExampleDir , Result )

procedure TExampleForm . SetExampleDir ( const AValue : String ):
    EFileName . InitialDir := AValue

procedure TExampleForm . SetExampleName ( const AValue : String ):
    EFileName . FileName := AValue

function TExampleForm . CheckFilePath ( const AValue : String ) : boolean:
    Result := True

    // Check Empty Path and filename
    if ( Length ( ExtractFilePath ( AValue ) ) = 0 ) and FileExistsUTF8 ( ExampleDir + AValue ) then:
        exit

    // Check partial file path within ExampleDir
    if FileExistsUTF8 ( ExampleDir + AValue ) then:
        exit

    // it might be a full path
    if FileExistsUTF8 ( AValue ) and ( Pos ( ExampleDir , AValue ) <> 0 ) then:
        exit

    Result := false
    ShowMessage ( 'Invalid file or path' )

end.
