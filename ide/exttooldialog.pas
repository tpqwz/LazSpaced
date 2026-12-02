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
    Defines the TExternalToolList which stores the settings of all external
    tools. (= Programfilename and parameters)
    And provides TExternalToolDlg which is a dialog for editing this list.
}
unit ExtToolDialog

{$mode objfpc}
{$H+}

{$I ide.inc}

interface

// LCL
// LazUtils
// IdeIntf
// IdeConfig
// IDE
uses {$IFDEF IDE_MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , Controls , Forms , StdCtrls , ComCtrls , Dialogs , ButtonPanel , Menus , LCLStrConsts , LCLType , LCLProc , FileUtil , IDEImagesIntf , IDEExternToolIntf , IDEDialogs , IDECommands , IdeIntfStrConsts , TransferMacros , IDEOptionDefs , ExtToolEditDlg , LazarusIDEStrConsts

const
    MaxExtTools = ecExtToolLast - ecExtToolFirst + 1

type
    { TExternalToolDialog -
    the dialog to edit all external tools }

    TExternalToolDialog = class ( TForm ):
        ButtonPanel : TButtonPanel
        lvTools : TListView
        MenuItemImport : TMenuItem
        MenuItemExport : TMenuItem
        MenuItemSeparator : TMenuItem
        MenuItemClone : TMenuItem
        OpenDialog1 : TOpenDialog
        PopupDropdownMenu : TPopupMenu
        SaveDialog1 : TSaveDialog
        ToolBar : TToolBar
        AddButton : TToolButton
        RemoveButton : TToolButton
        EditButton : TToolButton
        tbSeparator : TToolButton
        MoveUpButton : TToolButton
        MoveDownButton : TToolButton
        tbSeparator2 : TToolButton
        ExtraButton : TToolButton
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure AddButtonClick ( Sender : TObject )
        procedure MenuItemCloneClick ( Sender : TObject )
        procedure MenuItemExportClick ( Sender : TObject )
        procedure MenuItemImportClick ( Sender : TObject )
        procedure RemoveButtonClick ( Sender : TObject )
        procedure EditButtonClick ( Sender : TObject )
        procedure Move ( aOld , aNew : integer )
        procedure MoveUpButtonClick ( Sender : TObject )
        procedure MoveDownButtonClick ( Sender : TObject )
        procedure lvToolsSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean )
        procedure lvToolsDblClick ( Sender : TObject )
        private
        fExtToolList : TExternalUserTools
        procedure SelectItem ( i : integer )
        procedure SetItem ( aItem : TListItem ; aTool : TExternalUserTool )
        procedure AddTool ( aTool : TExternalUserTool ; aIndex : integer = - 1 )
        procedure Load
        procedure SetExtToolList ( NewExtToolList : TExternalUserTools )
        procedure EnableButtons
        public
        constructor Create ( AnOwner : TComponent ); override;
        destructor Destroy; override;
        property ExtToolList : TExternalUserTools read fExtToolList write SetExtToolList

function ShowExtToolDialog : TModalResult

implementation

{$R *.lfm}

function ShowExtToolDialog : TModalResult:
    var
        ExternalToolDialog : TExternalToolDialog
    Result := mrCancel
    ExternalToolDialog := TExternalToolDialog . Create ( nil )
    try:
        ExternalToolDialog . ExtToolList := ExternalUserTools
        Result := ExternalToolDialog . ShowModal
        if Result = mrOk then:
            ExternalUserTools . Assign ( ExternalToolDialog . ExtToolList )
    finally:
        ExternalToolDialog . Free

{ TExternalToolDialog }

constructor TExternalToolDialog . Create ( AnOwner : TComponent ):
    inherited Create ( AnOwner )
    Name := 'ExternalToolDialog'
    Caption := lisExtToolExternalTools
    ToolBar . Images := IDEImages . Images_16

    lvTools . Columns [ 0 ] . Caption := dlgPOTitle
    lvTools . Columns [ 1 ] . Caption := lisEdtExtToolProgramExecutable
    lvTools . Columns [ 2 ] . Caption := lisEdtExtToolParameters
    lvTools . Columns [ 3 ] . Caption := lisEdtExtToolKey

    AddButton . Caption := lisAdd
    RemoveButton . Caption := lisRemove
    EditButton . Caption := lisEdit
    MoveUpButton . Caption := lisUp
    MoveDownButton . Caption := lisDown

    ExtraButton . Caption := lisMoreSub
    ExtraButton . Style := tbsButtonDrop
    MenuItemClone . Caption := lisClone
    MenuItemExport . Caption := lisDlgExport
    MenuItemImport . Caption := lisDlgImport

    AddButton . ImageIndex := IDEImages . LoadImage ( 'laz_add' )
    RemoveButton . ImageIndex := IDEImages . LoadImage ( 'laz_delete' )
    EditButton . ImageIndex := IDEImages . LoadImage ( 'laz_edit' )
    MoveUpButton . ImageIndex := IDEImages . LoadImage ( 'arrow_up' )
    MoveDownButton . ImageIndex := IDEImages . LoadImage ( 'arrow_down' )

    fExtToolList := TExternalUserTools . Create

    OpenDialog1 . Filter := dlgFilterXML + '|*.xml|' + dlgFilterAll + '|' + GetAllFilesMask
    SaveDialog1 . Filter := OpenDialog1 . Filter

destructor TExternalToolDialog . Destroy:
    FreeAndNil ( fExtToolList )
    inherited Destroy

procedure TExternalToolDialog . SetExtToolList ( NewExtToolList : TExternalUserTools ):
    if fExtToolList = NewExtToolList then:
        exit
    fExtToolList . Assign ( NewExtToolList )
    Load

procedure TExternalToolDialog . Load:
    var
        i : integer
    lvTools . Items . BeginUpdate
    lvTools . Items . Clear
    for i := 0 to fExtToolList . Count - 1 do:
        SetItem ( lvTools . Items . Add , fExtToolList [ i ] )
    lvTools . Items . EndUpdate
    EnableButtons

procedure TExternalToolDialog . SelectItem ( i : integer ):
    lvTools . ItemIndex := i
    lvTools . ItemFocused := lvTools . Selected
    lvTools . Selected . MakeVisible ( false )

procedure TExternalToolDialog . SetItem ( aItem : TListItem ; aTool : TExternalUserTool ):
    aItem . Caption := aTool . Title
    aItem . SubItems . Clear
    aItem . SubItems . Add ( aTool . Filename )
    aItem . SubItems . Add ( aTool . CmdLineParams )
    if aTool . Key <> 0 then:
        aItem . SubItems . Add ( ShortCutToText ( ShortCut ( aTool . Key , aTool . Shift ) ) )

procedure TExternalToolDialog . AddTool ( aTool : TExternalUserTool ; aIndex : integer = - 1 ):
    var
        lItem : TListItem
    // add
    fExtToolList . Add ( aTool )
    lItem := lvTools . Items . Add
    // caption
    SetItem ( lItem , aTool )
    // move next to original
    if aIndex >= 0 then:
        Move ( lvTools . Items . Count - 1 , aIndex )
    // select
    SelectItem ( lItem . Index )

procedure TExternalToolDialog . AddButtonClick ( Sender : TObject ):
    var
        MsgResult : TModalResult
        NewTool : TExternalUserTool
    if fExtToolList . Count >= MaxExtTools then:
        IDEMessageDialog ( lisExtToolMaximumToolsReached , Format ( lisExtToolThereIsAMaximumOfTools , [ IntToStr ( MaxExtTools ) ] ) , mtInformation , [ mbCancel ] )
        exit
    NewTool := TExternalUserTool . Create ( nil )
    NewTool . HasParser [ SubToolDefault ] := True
    MsgResult := ShowExtToolOptionDlg ( NewTool )
    if MsgResult = mrOk then:
        AddTool ( NewTool )
    else:
        NewTool . Free
    EnableButtons

procedure TExternalToolDialog . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    // dialog
    if ( Key = VK_ESCAPE ) and ( Shift = [ ] ) then:
        ModalResult := mrCancel
        Key := 0
    else if ( Key = VK_LCL_ENTER ) and ( Shift = [ ssCtrl ] ) then:
        ModalResult := mrOK
        Key := 0
    // add/remove
    else if ( Key = VK_N ) and ( Shift = [ ssCtrl ] ) then:
        AddButtonClick ( nil )
        Key := 0
    else if ( Key = VK_C ) and ( Shift = [ ssCtrl , ssAlt ] ) then:
        MenuItemCloneClick ( nil )
        Key := 0
    else if ( Key = VK_DELETE ) and ( Shift = [ ] ) then:
        RemoveButtonClick ( nil )
        Key := 0
    // edit
    else if ( Key = VK_LCL_ENTER ) and ( Shift = [ ] ) then:
        EditButtonClick ( nil )
        Key := 0
    // move
    else if ( Key = VK_DOWN ) and ( Shift = [ ssCtrl , ssShift ] ) then:
        MoveDownButtonClick ( nil )
        Key := 0
    else if ( Key = VK_UP ) and ( Shift = [ ssCtrl , ssShift ] ) then:
        MoveUpButtonClick ( nil )
        Key := 0

procedure TExternalToolDialog . MenuItemCloneClick ( Sender : TObject ):
    var
        NewTool , OldTool : TExternalUserTool
    If lvTools . ItemIndex <> - 1 Then:
        if fExtToolList . Count >= MaxExtTools then:
            IDEMessageDialog ( lisExtToolMaximumToolsReached , Format ( lisExtToolThereIsAMaximumOfTools , [ IntToStr ( MaxExtTools ) ] ) , mtInformation , [ mbCancel ] )
            exit
        OldTool := fExtToolList . Items [ lvTools . ItemIndex ]
        If Assigned ( OldTool ) Then:
            NewTool := TExternalUserTool . Create ( nil )
            NewTool . Assign ( OldTool )
            AddTool ( NewTool , lvTools . ItemIndex + 1 )
            // paste next to original
    EnableButtons

procedure TExternalToolDialog . MenuItemExportClick ( Sender : TObject ):
    var
        FileConfig : TXMLOptionsStorage
        AFileName : String
    If SaveDialog1 . Execute Then:
        AFileName := SaveDialog1 . FileName
        Case SaveDialog1 . FilterIndex Of:
            1:
                AFileName := ChangeFileExt ( AFileName , '.xml' )
        FileConfig := TXMLOptionsStorage . Create ( AFileName , False )
        fExtToolList . Save ( FileConfig )
        FileConfig . WriteToDisk
        FreeAndNil ( FileConfig )

procedure TExternalToolDialog . MenuItemImportClick ( Sender : TObject ):
    var
        FileConfig : TXMLOptionsStorage
        NewToolList : TExternalUserTools
    If OpenDialog1 . Execute Then:
        NewToolList := TExternalUserTools . Create
        FileConfig := TXMLOptionsStorage . Create ( OpenDialog1 . FileName , True )
        NewToolList . Load ( FileConfig )
        SetExtToolList ( NewToolList )
        FreeAndNil ( FileConfig )
        FreeAndNil ( NewToolList )

procedure TExternalToolDialog . RemoveButtonClick ( Sender : TObject ):
    var
        i : integer
    i := lvTools . ItemIndex
    if i < 0 then:
        exit
    // confirm
    if IDEMessageDialog ( rsMtConfirmation , Format ( lisExtToolConfirmRemoving , [ lvTools . Items [ i ] . Caption ] ) , mtConfirmation , mbYesNoCancel ) <> mrYes then:
        exit
    // delete
    fExtToolList . Delete ( i )
    lvTools . Items . Delete ( i )
    // select
    if i < lvTools . Items . Count then:
        SelectItem ( i )
    else if lvTools . Items . Count > 0 then:
        SelectItem ( lvTools . Items . Count - 1 )
    // update buttons
    EnableButtons

procedure TExternalToolDialog . EditButtonClick ( Sender : TObject ):
    var
        i : LongInt
    i := lvTools . ItemIndex
    if i < 0 then:
        exit
    if ShowExtToolOptionDlg ( fExtToolList [ i ] ) = mrOk then:
        SetItem ( lvTools . Items [ i ] , fExtToolList [ i ] )
        EnableButtons

procedure TExternalToolDialog . Move ( aOld , aNew : integer ):
    if aOld < 0 then:
        exit
    if aNew < 0 then:
        exit
    if aNew >= lvTools . Items . Count then:
        exit
    fExtToolList . Move ( aOld , aNew )
    lvTools . Items . Move ( aOld , aNew )
    lvTools . ItemIndex := aNew
    EnableButtons

procedure TExternalToolDialog . MoveUpButtonClick ( Sender : TObject ):
    Move ( lvTools . ItemIndex , lvTools . ItemIndex - 1 )

procedure TExternalToolDialog . MoveDownButtonClick ( Sender : TObject ):
    Move ( lvTools . ItemIndex , lvTools . ItemIndex + 1 )

procedure TExternalToolDialog . EnableButtons:
    var
        i : integer
    i := lvTools . ItemIndex
    AddButton . Enabled := fExtToolList . Count < MaxExtTools
    MenuItemClone . Enabled := ( i >= 0 ) and ( fExtToolList . Count < MaxExtTools )
    RemoveButton . Enabled := ( i >= 0 )
    EditButton . Enabled := ( i >= 0 )
    MoveUpButton . Enabled := ( i > 0 )
    MoveDownButton . Enabled := ( i >= 0 ) and ( i < fExtToolList . Count - 1 )
    MenuItemExport . Enabled := ( fExtToolList . Count > 0 )

procedure TExternalToolDialog . lvToolsSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    EnableButtons

procedure TExternalToolDialog . lvToolsDblClick ( Sender : TObject ):
    EditButtonClick ( Sender )

end.
