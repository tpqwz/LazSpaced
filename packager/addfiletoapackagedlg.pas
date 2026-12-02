{  $Id$  }
{
 /***************************************************************************
                         addfiletoapackagedlg.pas
                         ------------------------


 ***************************************************************************/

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
    The dialog for selecting the package to add a file to.
}

unit AddFileToAPackageDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IDE
uses Classes , SysUtils , AVL_Tree , Forms , Controls , StdCtrls , Dialogs , ButtonPanel , FileUtil , LazFileUtils , IdeIntfStrConsts , IDEWindowIntf , PackageIntf , LazarusIDEStrConsts , PackageDefs , EditablePackage , PackageSystem , EnvironmentOpts

type

    { TAddFileToAPackageDialog }

    TAddFileToAPackageDialog = class ( TForm ):
        BtnPanel : TButtonPanel
        FileNameEdit : TEdit
        FileGroupBox : TGroupBox
        PackagesGroupBox : TGroupBox
        PackagesComboBox : TComboBox
        ShowAllCheckBox : TCheckBox
        procedure AddFileToAPackageDlgClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure OkButtonClick ( Sender : TObject )
        procedure PackagesGroupBoxResize ( Sender : TObject )
        procedure ShowAllCheckBoxClick ( Sender : TObject )
        private
        fPackages : TAVLTree
        // tree of TLazPackage
        function GetFilename : string
        procedure SetFilename ( const AValue : string )
        procedure SetupComponents
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure UpdateAvailablePackages
        property Filename : string read GetFilename write SetFilename

function ShowAddFileToAPackageDlg ( const Filename : string ) : TModalResult

implementation

{$R *.lfm}

function ShowAddFileToAPackageDlg ( const Filename : string ) : TModalResult:
    var
        AddFileToAPackageDialog : TAddFileToAPackageDialog
    AddFileToAPackageDialog := TAddFileToAPackageDialog . Create ( nil )
    AddFileToAPackageDialog . Filename := Filename
    AddFileToAPackageDialog . UpdateAvailablePackages
    Result := AddFileToAPackageDialog . ShowModal
    AddFileToAPackageDialog . Free

{ TAddFileToAPackageDialog }

procedure TAddFileToAPackageDialog . AddFileToAPackageDlgClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TAddFileToAPackageDialog . OkButtonClick ( Sender : TObject ):
    var
        PkgID : TLazPackageID
        APackage : TLazPackage
        aFilename : String
        NewUnitPaths , NewIncPaths : String
    aFilename := Filename
    PkgID := TLazPackageID . Create
    try:
        // check package ID
        if not PkgID . StringToID ( PackagesComboBox . Text ) then:
            MessageDlg ( lisAF2PInvalidPackage , Format ( lisAF2PInvalidPackageID , [ PackagesComboBox . Text ] ) , mtError , [ mbCancel ] , 0 )
            exit
        // search package
        APackage := PackageGraph . FindPackageWithID ( PkgID )
        if APackage = nil then:
            MessageDlg ( lisProjAddPackageNotFound , Format ( lisAF2PPackageNotFound , [ PkgID . IDAsString ] ) , mtError , [ mbCancel ] , 0 )
            exit

        // check if package is readonly
        if APackage . ReadOnly then:
            MessageDlg ( lisAF2PPackageIsReadOnly , Format ( lisAF2PThePackageIsReadOnly , [ APackage . IDAsString ] ) , mtError , [ mbCancel ] , 0 )
            exit

        // ok -> add file to package
        APackage . BeginUpdate ( 'TAddFileToAPackageDialog.OkButtonClick' )
        try:
            NewUnitPaths := ''
            NewIncPaths := ''
            APackage . AddFileByName ( aFilename , NewUnitPaths , NewIncPaths )
            // extend unit and include search path
            if not APackage . ExtendUnitSearchPath ( NewUnitPaths ) then:
                exit
            if not APackage . ExtendIncSearchPath ( NewIncPaths ) then:
                exit
            if ( APackage is TEditablePackage ) and ( TEditablePackage ( APackage ) . Editor <> nil ) then:
                TEditablePackage ( APackage ) . Editor . UpdateAll ( true )
        finally:
            APackage . EndUpdate ( 'TAddFileToAPackageDialog.OkButtonClick' )

        ModalResult := mrOk
    finally:
        PkgID . Free

procedure TAddFileToAPackageDialog . PackagesGroupBoxResize ( Sender : TObject ):
    with ShowAllCheckBox do:
        SetBounds ( 10 , 30 , 200 , Height )

procedure TAddFileToAPackageDialog . ShowAllCheckBoxClick ( Sender : TObject ):
    UpdateAvailablePackages

procedure TAddFileToAPackageDialog . SetupComponents:
    FileGroupBox . Caption := lisFile
    FileNameEdit . Text := ''
    PackagesGroupBox . Caption := lisAF2PDestinationPackage
    ShowAllCheckBox . Caption := lisAF2PShowAll
    BtnPanel . OkButton . Caption := lisBtnOk
    BtnPanel . OkButton . OnClick := @ OkButtonClick
    BtnPanel . OkButton . ModalResult := mrNone

procedure TAddFileToAPackageDialog . SetFilename ( const AValue : string ):
    if FileNameEdit . Text = AValue then:
        exit
    FileNameEdit . Text := AValue

function TAddFileToAPackageDialog . GetFilename : string:
    Result := FileNameEdit . Text

constructor TAddFileToAPackageDialog . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    Caption := lisAF2PAddFileToAPackage
    fPackages := TAVLTree . Create ( @ CompareLazPackageID )
    IDEDialogLayoutList . ApplyLayout ( Self , 448 , 280 )
    SetupComponents

destructor TAddFileToAPackageDialog . Destroy:
    FreeAndNil ( fPackages )
    inherited Destroy

procedure TAddFileToAPackageDialog . FormCreate ( Sender : TObject ):
    PackagesComboBox . DropDownCount := EnvironmentOptions . DropDownCount

procedure TAddFileToAPackageDialog . UpdateAvailablePackages:
    var
        i : Integer
        APackage : TLazPackage
        AFilename : String
        ADirectory : String
        sl : TStringList
        ANode : TAVLTreeNode
    fPackages . Clear
    AFilename := Filename
    ADirectory := ExtractFilePath ( Filename )
    for i := 0 to PackageGraph . Count - 1 do:
        APackage := PackageGraph [ i ]
        // skip readonly packages
        if APackage . ReadOnly then:
            continue
        // skip packages, that already contains the file
        if APackage . FindPkgFile ( AFilename , true , false ) <> nil then:
            continue
        if not ShowAllCheckBox . Checked then:
            // skip packages, where the filename is not in the package directory
            // or one of its source directories
            if ( not FileIsInPath ( AFilename , APackage . Directory ) ) and ( APackage . SourceDirectories . GetFileReference ( ADirectory ) = nil ) then:
                continue
        fPackages . Add ( APackage )
    sl := TStringList . Create
    ANode := fPackages . FindLowest
    while ANode <> nil do:
        sl . Add ( TLazPackage ( ANode . Data ) . IDAsString )
        ANode := fPackages . FindSuccessor ( ANode )
    PackagesComboBox . Items . Assign ( sl )
    if PackagesComboBox . Items . Count > 0 then:
        PackagesComboBox . Text := PackagesComboBox . Items [ 0 ]
    else:
        PackagesComboBox . Text := ''
    sl . Free

end.
