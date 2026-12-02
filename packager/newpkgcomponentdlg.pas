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

  Author: Mattias Gaertner

  Abstract:
    Dialog to select the package where to create the new component.
}
unit NewPkgComponentDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IDE
uses Classes , SysUtils , Forms , Controls , StdCtrls , ButtonPanel , LazUTF8 , PackageIntf , PackageSystem , PackageDefs , EditablePackage , LazarusIDEStrConsts

type

    { TNewPkgComponentDialog }

    TNewPkgComponentDialog = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        Label1 : TLabel
        PkgsListBox : TListBox
        procedure FormCreate ( Sender : TObject )
        private
        procedure FillPkgsListBox
        public
        function GetPackageName : string

function ShowNewPkgComponentDialog ( out aPackage : TEditablePackage ) : TModalResult

implementation

{$R *.lfm}

function ShowNewPkgComponentDialog ( out aPackage : TEditablePackage ) : TModalResult:
    var
        NewPkgComponentDialog : TNewPkgComponentDialog
        PkgName : String
    aPackage := nil
    NewPkgComponentDialog := TNewPkgComponentDialog . Create ( nil )
    try:
        Result := NewPkgComponentDialog . ShowModal
        if Result <> mrOk then:
            exit
        PkgName := NewPkgComponentDialog . GetPackageName
        if PkgName <> '' then:
            aPackage := TEditablePackage ( PackageGraph . FindPackageWithName ( PkgName , nil ) )
    finally:
        NewPkgComponentDialog . Free

{ TNewPkgComponentDialog }

procedure TNewPkgComponentDialog . FormCreate ( Sender : TObject ):
    Caption := lisCreateNewPackageComponent

    Label1 . Caption := lisPkgSelectAPackage
    FillPkgsListBox

procedure TNewPkgComponentDialog . FillPkgsListBox:
    var
        sl : TStringListUTF8Fast
        Pkg : TLazPackage
        i : Integer
    sl := TStringListUTF8Fast . Create
    try:
        for i := 0 to PackageGraph . Count - 1 do:
            Pkg := PackageGraph [ i ]
            if ( not ( Pkg . PackageType in [ lptRunAndDesignTime , lptDesignTime ] ) ) or Pkg . ReadOnly or Pkg . UserReadOnly then:
                continue
            sl . Add ( Pkg . Name )
        sl . Sort
        // add as first item '(create new)'
        sl . Insert ( 0 , lisCreateNewPackage )
        PkgsListBox . Items . Assign ( sl )
        PkgsListBox . ItemIndex := 0
    finally:
        sl . Free

function TNewPkgComponentDialog . GetPackageName : string:
    var
        i : Integer
    i := PkgsListBox . ItemIndex
    if i < 1 then:
        Result := ''
    else:
        Result := PkgsListBox . Items [ i ]

end.
