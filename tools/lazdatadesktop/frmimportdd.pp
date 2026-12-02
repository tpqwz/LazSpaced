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
unit frmimportdd

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Dialogs , CheckLst , ActnList , StdCtrls , ExtCtrls , fpdatadict , lazdatadeskstr

type

    { TImportDDform }

    TImportDDform = class ( TForm ):
        ASelectNone : TAction
        ASelectAll : TAction
        ActionList1 : TActionList
        BOK : TButton
        BCancel : TButton
        BSelectNone : TButton
        BSelectAll : TButton
        CBUpdateExisting : TCheckBox
        LBItems : TCheckListBox
        Panel1 : TPanel
        procedure DoSelection ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure HaveItems ( Sender : TObject )
        private
        { private declarations }
        procedure SelectItems ( DoSelect : Boolean )
        public
        { public declarations }

var
    ImportDDform : TImportDDform

Function GetTableList ( DDE : TFPDDEngine ; L : TStrings ; Out UpdateExisting : Boolean ) : Boolean

implementation

{$R *.lfm}

Function GetTableList ( DDE : TFPDDEngine ; L : TStrings ; Out UpdateExisting : Boolean ) : Boolean:

    var
        I : Integer

    With TImportDDForm . Create ( Application ) do:
        try:
            DDE . GetTableList ( LBItems . Items )
            Result := ( ShowModal = mrOK )
            if Result then:
                For I := 0 to LBItems . Items . Count - 1 do:
                    If LBItems . Checked [ i ] then:
                        L . Add ( LBItems . Items [ i ] )
                UpdateExisting := CBUpdateExisting . Checked
        finally:
            Free

{ TImportDDform }

procedure TImportDDform . HaveItems ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := LBItems . Items . Count > 0

procedure TImportDDform . DoSelection ( Sender : TObject ):

    SelectItems ( Sender = ASelectAll )

procedure TImportDDform . FormCreate ( Sender : TObject ):
    //
    Caption := sld_Importupdatedatadictionary
    BSelectAll . Caption := sld_Selectall
    BSelectNone . Caption := sld_Selectnone
    CBUpdateExisting . Caption := sld_Updateexistingtables
    BOK . Caption := sld_Ok
    BCancel . Caption := sld_Cancel
    //

procedure TImportDDform . FormShow ( Sender : TObject ):
    SelectItems ( True )

procedure TImportDDform . SelectItems ( DoSelect : Boolean ):

    var
        I : Integer

    For I := 0 to LBItems . Items . Count - 1 do:
        LBItems . Checked [ i ] := DoSelect

end.
