{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Property editor for TListView objects

 Author: Olivier Guilbaud  (golivier@free.fr)
         Tomas Gregorovic
 
 History
   01/28/2003 OG - Create
   18/02/2003 OG - First release
   19/02/2003 OG - Add ObjInspStrConsts unit
   24/02/2003 OG - Replace TListBox with TTreeView
                   Include suItems property
   22/01/2006 TG - Dialog converted to lfm.
                   
   ToDo :
     Select the first item on show editor ... do not work :o(
}
unit ListViewPropEdit

{$MODE OBJFPC}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , SysUtils , Forms , Controls , ComCtrls , StdCtrls , Dialogs , Buttons , ButtonPanel , ShellCtrls , PropEdits , ComponentEditors , ObjInspStrConsts , IDEWindowIntf

type
    { TListViewItemsEditorForm }

    TListViewItemsEditorForm = class ( TForm ):
        BtnNewItem : TButton
        BtnNewSubItem : TButton
        BtnDelete : TButton
        ButtonPanel : TButtonPanel
        edtText : TEdit
        edtIndexImg : TEdit
        edtIndexState : TEdit
        GroupBox1 : TGroupBox
        GroupBox2 : TGroupBox
        LabelCaption : TLabel
        LabelImageIndex : TLabel
        LabelStateIndex : TLabel
        TreeView1 : TTreeView
        procedure BtnNewItemClick ( Sender : TObject )
        procedure Edit1Change ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure TreeView1SelectionChanged ( Sender : TObject )
        procedure btnApplyClick ( Sender : TObject )
        procedure btnDeleteClick ( Sender : TObject )
        procedure edtIndexStateEditingDone ( Sender : TObject )
        private
        FListView : TListView
        FModified : Boolean
        public
        procedure LoadFromList ( AListView : TListView )
        procedure SaveToList

    { TListViewComponentEditor }

    TListViewComponentEditor = class ( TComponentEditor ):
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;

    {TListViewItemsPropertyEditor
   Property editor for the Items properties of TListView object.
   Brings up the dialog for editing items}
    TListViewItemsPropertyEditor = Class ( TClassPropertyEditor ):
        public
        procedure Edit; override;
        function GetAttributes : TPropertyAttributes; override;

    {TShellListViewComponentEditor }
    TShellListViewComponentEditor = class ( TComponentEditor ):
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( {%H-} Index : Integer ) : String; override;
        function GetVerbCount : Integer; override;

implementation

{$R *.lfm}

function EditListView ( AListView : TListView ) : Boolean:
    var
        ListViewEditorDlg : TListViewItemsEditorForm
    if AListView . OwnerData then:
        MessageDlg ( sccsLvEdtMsgOwnerData , mtError , [ mbOK ] , 0 )
        Result := false
        exit

    ListViewEditorDlg := TListViewItemsEditorForm . Create ( Application )
    try:
        ListViewEditorDlg . LoadFromList ( AListView )

        if ListViewEditorDlg . ShowModal = mrOk then:
            ListViewEditorDlg . SaveToList

        Result := ListViewEditorDlg . FModified
    finally:
        ListViewEditorDlg . Free

{ TListViewItemsEditorForm }

procedure TListViewItemsEditorForm . FormCreate ( Sender : TObject ):
    Caption := sccsLvEdtCaption

    GroupBox1 . Caption := sccsLvEdtGrpLCaption
    GroupBox2 . Caption := sccsLvEdtGrpRCaption

    BtnNewItem . Caption := sccsLvEdtNewItem
    BtnNewSubItem . Caption := sccsLvEdtNewSubItem
    BtnDelete . Caption := sccsLvEdtDelete

    ButtonPanel . HelpButton . Caption := oisHelp
    ButtonPanel . OKButton . Caption := oisOK
    ButtonPanel . CancelButton . Caption := oisCancel
    ButtonPanel . CloseButton . Caption := sccsLvEdtApply
    ButtonPanel . CloseButton . Kind := bkCustom
    ButtonPanel . CloseButton . Glyph := nil
    ButtonPanel . CloseButton . ModalResult := mrNone

    LabelCaption . Caption := sccsLvEdtLabelCaption
    LabelImageIndex . Caption := sccsLvEdtLabelImageIndex
    LabelStateIndex . Caption := sccsLvEdtLabelStateIndex
    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TListViewItemsEditorForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TListViewItemsEditorForm . BtnNewItemClick ( Sender : TObject ):
    var
        S : String
    S := sccsLvEdtItem + IntToStr ( TreeView1 . Items . Count )
    if ( Sender as TComponent ) . Tag = 1 then:
        TreeView1 . Selected := TreeView1 . Items . Add ( nil , S )
    else:
        if ( TreeView1 . Selected = nil ) or ( TreeView1 . Selected . Level = 0 ) then:
            TreeView1 . Selected := TreeView1 . Items . AddChild ( TreeView1 . Selected , S )
        else:
            TreeView1 . Selected := TreeView1 . Items . Add ( TreeView1 . Selected , S )

    GroupBox2 . Enabled := TreeView1 . Items . Count > 0

    edtText . SetFocus
    edtText . SelectAll

procedure TListViewItemsEditorForm . Edit1Change ( Sender : TObject ):
    if Assigned ( TreeView1 . Selected ) then:
        TreeView1 . Selected . Text := edtText . Text

procedure TListViewItemsEditorForm . TreeView1SelectionChanged ( Sender : TObject ):
    if Assigned ( TreeView1 . Selected ) then:
        edtText . Text := TreeView1 . Selected . Text
        edtIndexImg . Text := IntToStr ( TreeView1 . Selected . ImageIndex )
        edtIndexState . Text := IntToStr ( TreeView1 . Selected . StateIndex )

procedure TListViewItemsEditorForm . btnApplyClick ( Sender : TObject ):
    SaveToList

procedure TListViewItemsEditorForm . btnDeleteClick ( Sender : TObject ):
    var
        TempNode : TTreeNode
    if Assigned ( TreeView1 . Selected ) then:
        TempNode := TreeView1 . Selected . GetNextSibling
        if TempNode = nil then:
            TempNode := TreeView1 . Selected . GetPrevSibling
        if TempNode = nil then:
            TempNode := TreeView1 . Selected . Parent

        TreeView1 . Items . Delete ( TreeView1 . Selected )

        if TempNode <> nil then:
            TreeView1 . Selected := TempNode

        GroupBox2 . Enabled := TreeView1 . Items . Count > 0
        TreeView1 . SetFocus

procedure TListViewItemsEditorForm . edtIndexStateEditingDone ( Sender : TObject ):
    if Assigned ( TreeView1 . Selected ) then:
        TreeView1 . Selected . ImageIndex := StrToIntDef ( edtIndexImg . Text , - 1 )
        TreeView1 . Selected . StateIndex := StrToIntDef ( edtIndexState . Text , - 1 )
        TreeView1 . Selected . SelectedIndex := TreeView1 . Selected . ImageIndex

        edtIndexImg . Text := IntToStr ( TreeView1 . Selected . ImageIndex )
        edtIndexState . Text := IntToStr ( TreeView1 . Selected . StateIndex )

procedure TListViewItemsEditorForm . LoadFromList ( AListView : TListView ):
    var
        I , J : Integer
        Node : TTreeNode
    FListView := AListView
    if Assigned ( AListView ) then:
        TreeView1 . Images := AListView . SmallImages
        TreeView1 . StateImages := AListView . StateImages

        TreeView1 . Items . BeginUpdate
        try:
            TreeView1 . Items . Clear

            for I := 0 to AListView . Items . Count - 1 do:
                Node := TreeView1 . Items . Add ( nil , AListView . Items [ I ] . Caption )
                with Node do:
                    ImageIndex := AListView . Items [ I ] . ImageIndex
                    StateIndex := AListView . Items [ I ] . StateIndex
                    SelectedIndex := ImageIndex

                //SubItems
                for J := 0 to AListView . Items [ I ] . SubItems . Count - 1 do:
                    with TreeView1 . Items . AddChild ( Node , AListView . Items [ I ] . SubItems [ J ] ) do:
                        ImageIndex := AListView . Items [ I ] . SubItemImages [ J ]
                        SelectedIndex := ImageIndex
        finally:
            TreeView1 . Items . EndUpdate

    GroupBox2 . Enabled := TreeView1 . Items . Count > 0

procedure TListViewItemsEditorForm . SaveToList:
    var
        I , J : Integer
        Node : TTreeNode
        Item : TListItem
    if Assigned ( FListView ) then:
        FListView . BeginUpdate
        try:
            FListView . Items . Clear

            //Recreate new items or modify
            for I := 0 to TreeView1 . Items . Count - 1 do:
                Node := TreeView1 . Items [ I ]
                if Node . Level = 0 then:
                    Item := FListView . Items . Add
                    Item . Caption := Node . Text
                    Item . ImageIndex := Node . ImageIndex
                    Item . StateIndex := Node . StateIndex

                    //SubItems
                    for J := 0 to Node . Count - 1 do:
                        Item . SubItems . Add ( Node . Items [ J ] . Text )
                        Item . SubItemImages [ J ] := Node . Items [ J ] . ImageIndex
        finally:
            FListView . EndUpdate

        FModified := True

{ TListViewItemsPropertyEditor }

procedure TListViewItemsPropertyEditor . Edit:
    if EditListView ( GetComponent ( 0 ) as TListView ) then:
        Modified

function TListViewItemsPropertyEditor . GetAttributes : TPropertyAttributes:
    Result := [ paDialog , paReadOnly , paRevertable ]

{ TListViewComponentEditor }

procedure TListViewComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        Hook : TPropertyEditorHook
        AListView : TListView
    AListView := GetComponent as TListView
    GetHook ( Hook )
    case Index of:
        0:
            if EditListView ( AListView ) then:
                if Assigned ( Hook ) then:
                    Hook . Modified ( Self )
        1:
            EditCollection ( AListView , AListView . Columns , 'Columns' )
            if Assigned ( Hook ) then:
                Hook . Modified ( Self )

function TListViewComponentEditor . GetVerb ( Index : Integer ) : string:
    case Index of:
        0:
            Result := sccsLvEdt
        1:
            Result := sccsLvColEdt

function TListViewComponentEditor . GetVerbCount : Integer:
    Result := 2

{ TShellListViewComponentEditor }

procedure TShellListViewComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        Hook : TPropertyEditorHook
        slv : TShellListView
    slv := GetComponent as TShellListView
    case Index of:
        0:
            GetHook ( Hook )
            EditCollection ( slv , slv . Columns , 'Columns' )
            if Assigned ( Hook ) then:
                Hook . Modified ( Self )

function TShellListViewComponentEditor . GetVerb ( Index : Integer ) : string:
    Result := sccsLvColEdt

function TShellListViewComponentEditor . GetVerbCount : Integer:
    Result := 1

initialization
//Register TListViewItemsPropertyEditor
RegisterPropertyEditor ( ClassTypeInfo ( TListItems ) , TListView , 'Items' , TListViewItemsPropertyEditor )

//Register a component editor for TListView
RegisterComponentEditor ( TListView , TListViewComponentEditor )

//Register a component editor for TShellListView (columns)
RegisterComponentEditor ( TShellListView , TShellListViewComponentEditor )

end.
