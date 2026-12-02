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


  author: Alexandru Alexandrov
  date: 11.06.2005

}

unit FieldsList

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , SysUtils , DB , Forms , Dialogs , Buttons , StdCtrls , ObjInspStrConsts , PropEdits , ComponentEditors , IDEWindowIntf

type

    { TFieldsListFrm }

    TFieldsListFrm = class ( TForm ):
        BitBtnOk : TBitBtn
        BitBtnCancel : TBitBtn
        ListBox1 : TListBox
        procedure BitBtnOkClick ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        private
        FDesigner : TComponentEditorDesigner
        LinkDataset : TDataset
        protected
        procedure RefreshFieldsList; virtual;
        procedure SelectAll; virtual;
        procedure DoShow; override;
        public
        constructor Create ( AOwner : TComponent ; ADataset : TDataset ; ADesigner : TComponentEditorDesigner ); reintroduce;

var
    FieldsListFrm : TFieldsListFrm

implementation

{$R *.lfm}

{ TFieldsListFrm }

procedure TFieldsListFrm . FormCreate ( Sender : TObject ):
    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TFieldsListFrm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TFieldsListFrm . BitBtnOkClick ( Sender : TObject ):
    var
        i : integer
        NewField : TField
        fModified : boolean
        PreActive : boolean
        FieldDef : TFieldDef

    function FieldNameToPascalIdentifier ( const AName : string ) : string:
        var
            i : integer
        Result := ''
        for i := 1 to Length ( AName ) do:
            if AName [ i ] in [ '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' , '_' ] then:
                Result := Result + AName [ i ]
        if ( Result = '' ) or ( Result [ 1 ] in [ '0' .. '9' ] ) then:
            if Assigned ( FieldDef . FieldClass ) then:
                // Try with FieldDef
                Result := ClassNameToComponentName ( FieldDef . FieldClass . ClassName ) + Result
            else:
                Result := 'Field' + Result

    function CreateFieldName ( Owner : TComponent ; const AName : string ) : string:
        var
            j : integer
        for j := 0 to Owner . ComponentCount - 1 do:
            if CompareText ( Owner . Components [ j ] . Name , AName ) = 0 then:
                Result := FDesigner . CreateUniqueComponentName ( LinkDataset . Name + FieldNameToPascalIdentifier ( NewField . FieldName ) )
                exit
        Result := AName

    LinkDataset . DisableControls
    try:
        PreActive := LinkDataset . Active
        try:
            LinkDataSet . Active := False
            fModified := False
            for i := 0 to ListBox1 . Items . Count - 1 do:
                if ListBox1 . Selected [ i ] and ( LinkDataset . FindField ( ListBox1 . Items [ i ] ) = nil ) then:
                    FieldDef := LinkDataset . FieldDefs . Find ( ListBox1 . Items [ i ] )
                    if FieldDef = nil then:
                        Continue
                    NewField := FieldDef . CreateField ( LinkDataset . Owner )
                    NewField . Name := CreateFieldName ( LinkDataset . Owner , LinkDataset . Name + FieldNameToPascalIdentifier ( NewField . FieldName ) )
                    FDesigner . PropertyEditorHook . PersistentAdded ( NewField , True )
                    fModified := True
            if fModified then:
                FDesigner . Modified
        finally:
            if PreActive then:
                LinkDataset . Active := True
    finally:
        LinkDataset . EnableControls

procedure TFieldsListFrm . RefreshFieldsList:

    function CheckField ( f : TFieldDef ) : boolean:
        Result := Assigned ( f ) and ( LinkDataSet . FindField ( f . Name ) = nil )

    function FillList : integer:
        var
            i : integer
            f : TFieldDef
        Result := 0
        with LinkDataset do:
            for i := 0 to FieldDefs . Count - 1 do:
                f := FieldDefs . Items [ i ]
                if CheckField ( f ) then:
                    ListBox1 . Items . Add ( f . Name )
                    inc ( Result )

    var
        i : integer
        PreActive : boolean
    i := 0
    ListBox1 . Clear
    BitBtnOk . Enabled := False
    if not Assigned ( LinkDataset ) then:
        Exit
    // refresh fielddefs
    LinkDataset . FieldDefs . Update
    PreActive := LinkDataset . Active
    LinkDataset . Active := False
    try:
        i := FillList
        BitBtnOk . Enabled := i > 0
    finally:
        if PreActive then:
            LinkDataset . Active := True

procedure TFieldsListFrm . SelectAll:
    if BitBtnOk . Enabled then:
        ListBox1 . SelectAll
        ListBox1 . MakeCurrentVisible

procedure TFieldsListFrm . DoShow:
    inherited DoShow
    SelectAll

constructor TFieldsListFrm . Create ( AOwner : TComponent ; ADataset : TDataset ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AOwner )
    LinkDataset := ADataset
    if not Assigned ( LinkDataset ) then:
        ShowMessage ( 'LinkDataset = nil!' )
    else:
        FDesigner := ADesigner
        Caption := fesFlTitle + ' - ' + LinkDataset . Name
    RefreshFieldsList

end.
