{ Copyright (C) 2005

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Lagunov Aleksey

  Abstract:
    Property Editor for TTreeView.
}

unit TreeViewPropEdit

{$mode objfpc}
{$H+}

interface

// LCL
//LazUtils,
// IdeIntf
uses Classes , SysUtils , LCLType , Forms , Dialogs , Buttons , Controls , StdCtrls , ComCtrls , ImgList , Spin , ButtonPanel , ExtCtrls , TreeStorage , LCLStrConsts , FileUtil , LazFileUtils , PropEdits , ComponentEditors , ObjInspStrConsts , IDEImagesIntf , IDEWindowIntf

type

    { TTreeViewItemsEditorForm }

    TTreeViewItemsEditorForm = class ( TForm ):
        btnApply : TBitBtn
        ButtonPanel : TButtonPanel
        lblImageIndex : TLabel
        lblSelectedIndex : TLabel
        lblStateIndex : TLabel
        dlgOpen : TOpenDialog
        dlgSave : TSaveDialog
        pnlStateIndex : TPanel
        pnlSelectedIndex : TPanel
        pnlImageIndex : TPanel
        pnlImageIndexes : TPanel
        spnImageIndex : TSpinEdit
        spnSelectedIndex : TSpinEdit
        spnStateIndex : TSpinEdit
        ToolBar : TToolBar
        tbNewItem : TToolButton
        tbNewSubItem : TToolButton
        tb1 : TToolButton
        tbDelete : TToolButton
        tb2 : TToolButton
        tbRename : TToolButton
        tb3 : TToolButton
        tbMoveDown : TToolButton
        tbMoveUp : TToolButton
        tb4 : TToolButton
        tbSave : TToolButton
        tbOpen : TToolButton
        treEditor : TTreeView
        procedure btnApplyClick ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure spnIndexChange ( Sender : TObject )
        procedure tbDeleteClick ( Sender : TObject )
        procedure tbMoveClick ( Sender : TObject )
        procedure tbNewItemClick ( Sender : TObject )
        procedure tbOpenClick ( Sender : TObject )
        procedure tbRenameClick ( Sender : TObject )
        procedure tbSaveClick ( Sender : TObject )
        procedure treEditorSelectionChanged ( Sender : TObject )
        private
        fModified : Boolean
        fTreeView : TCustomTreeView
        procedure FinishNodeEditing
        procedure LoadFromTree ( aTreeView : TCustomTreeView )
        procedure SaveToSourceTree
        procedure UpdateEnabledStates
        procedure UpdateImageHints
        public
        property Modified : Boolean read fModified write fModified

    { TTreeViewItemsProperty }

    TTreeViewItemsProperty = class ( TClassPropertyEditor ):
        public
        procedure Edit; override;
        function GetAttributes : TPropertyAttributes; override;

    { TTreeViewComponentEditor }

    TTreeViewComponentEditor = class ( TComponentEditor ):
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;

implementation

{$R *.lfm}

// The function returns true if the tree has been changed
function EditTreeView ( ATreeView : TCustomTreeView ) : boolean:
    with TTreeViewItemsEditorForm . Create ( Application ) do:
        try:
            LoadFromTree ( ATreeView )
            if ShowModal = mrOK then:
                SaveToSourceTree
            Result := Modified
        finally:
            Free

{ TTreeViewItemsEditorForm }

procedure TTreeViewItemsEditorForm . FormActivate ( Sender : TObject ):
    Constraints . MinWidth := pnlStateIndex . Left + pnlStateIndex . Width + pnlImageIndex . Left

procedure TTreeViewItemsEditorForm . FormCreate ( Sender : TObject ):
    fModified := false

    { Captions }

    // form
    self . Caption := sccsTrEdtCaption
    btnApply . Caption := sccsTrEdtApply

    // toolbar
    ToolBar . ShowHint := true
    tbNewItem . Hint := sccsTrEdtNewItem + ' [Ctrl+N]'
    tbNewSubItem . Hint := sccsTrEdtNewSubItem + ' [Ctrl+Shift+N]'
    tbDelete . Hint := sccsTrEdtDelete + ' [Del]'
    tbRename . Hint := sccsTrEdtRename + ' [F2]'
    tbMoveDown . Hint := rscdMoveDown + ' [Ctrl+Shift+Down]'
    tbMoveUp . Hint := rscdMoveUp + ' [Ctrl+Shift+Up]'
    tbSave . Hint := sccsTrEdtSave + ' [Ctrl+S]'
    tbOpen . Hint := sccsTrEdtOpen + ' [Ctrl+O]'

    // image indexes
    lblImageIndex . Caption := Format ( sccsTrEdtLabelImageIndex , [ '' ] )
    lblSelectedIndex . Caption := Format ( sccsTrEdtLabelSelIndex , [ '' ] )
    lblStateIndex . Caption := Format ( sccsTrEdtLabelStateIndex , [ '' ] )

    // dialogs
    dlgOpen . Title := sccsTrEdtOpenDialog
    dlgSave . Title := sccsTrEdtSaveDialog
    dlgSave . Filter := sccsTrEdtOpenSaveDlgFilterXMLFiles + '|*.xml|' + sccsTrEdtOpenSaveDlgFilterTextFiles + '|*.txt|' + oisAllFiles + '|' + GetAllFilesMask + '|'
    dlgOpen . Filter := dlgSave . Filter
    dlgSave . FilterIndex := 1
    // default XML files
    dlgOpen . FilterIndex := 3
    // default all files

    // button panel
    ButtonPanel . ShowHint := true
    btnApply . TabOrder := 1

    { Images }

    // form
    btnApply . LoadGlyphFromResource ( idButtonRetry )

    // toolbar
    ToolBar . Images := IDEImages . Images_16
    tbNewItem . ImageIndex := IDEImages . LoadImage ( 'new_item' )
    tbNewSubItem . ImageIndex := IDEImages . LoadImage ( 'new_subitem' )
    tbDelete . ImageIndex := IDEImages . LoadImage ( 'item_delete' )
    tbRename . ImageIndex := IDEImages . LoadImage ( 'item_rename' )
    tbMoveDown . ImageIndex := IDEImages . LoadImage ( 'item_down' )
    tbMoveUp . ImageIndex := IDEImages . LoadImage ( 'item_up' )
    tbSave . ImageIndex := IDEImages . LoadImage ( 'items_save' )
    tbOpen . ImageIndex := IDEImages . LoadImage ( 'items_load' )

    { Layout }

    IDEDialogLayoutList . ApplyLayout ( self )

procedure TTreeViewItemsEditorForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( self )

procedure TTreeViewItemsEditorForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    // form actions
    if ( Key = VK_RETURN ) and ( Shift = [ ssCtrl ] ) then:
        ModalResult := mrOK
        Key := 0
    else if ( Key = VK_RETURN ) and ( Shift = [ ssShift ] ) then:
        btnApplyClick ( Sender )
        Key := 0
    else if ( Key = VK_ESCAPE ) and ( Shift = [ ] ) then:
        // pressing [Esc] in an open in-place editor cancel text editing
        if not treEditor . IsEditing then:
            ModalResult := mrCancel
            Key := 0

    // create item
    else if ( Key = VK_N ) and ( Shift = [ ssCtrl ] ) then:
        tbNewItemClick ( tbNewItem )
        // "Sender" is the pressed button
        Key := 0
    else if ( Key = VK_N ) and ( Shift = [ ssCtrl , ssShift ] ) then:
        tbNewItemClick ( tbNewSubItem )
        // "Sender" is the pressed button
        Key := 0

    // delete item
    else if ( Key = VK_DELETE ) and ( Shift = [ ] ) then:
        // check to prevent it from working in TEdit or TSpinEdit
        // or when renaming node
        if treEditor . Focused and not treEditor . IsEditing then:
            tbDeleteClick ( Sender )
            Key := 0

    // rename item
    // the location in the FormKeyDown makes it independent of the current focus
    else if ( Key = VK_F2 ) and ( Shift = [ ] ) then:
        if not treEditor . IsEditing then:
            if Assigned ( treEditor . Selected ) then:
                treEditor . Selected . EditText
        Key := 0

    // move item
    else if ( Key = VK_DOWN ) and ( Shift = [ ssCtrl , ssShift ] ) then:
        tbMoveClick ( tbMoveDown )
        // "Sender" is the pressed button
        Key := 0
    else if ( Key = VK_UP ) and ( Shift = [ ssCtrl , ssShift ] ) then:
        tbMoveClick ( tbMoveUp )
        // "Sender" is the pressed button
        Key := 0

    // move selection
    else if ( Key in [ VK_DOWN , VK_UP ] ) and ( Shift = [ ] ) then:
        if treEditor . IsEditing then:
            // close text editor
            // select next
            if Key = VK_DOWN then:
                treEditor . MoveToNextNode ( true )
            else:
                treEditor . MoveToPrevNode ( true )
            // open text editor
            if Assigned ( treEditor . Selected ) then:
                treEditor . Selected . EditText

            Key := 0

    // save and load in/from file
    else if ( Key = VK_S ) and ( Shift = [ ssCtrl ] ) then:
        tbSaveClick ( Sender )
        Key := 0
    else if ( Key in [ VK_O ] ) and ( Shift = [ ssCtrl ] ) then:
        tbOpenClick ( Sender )
        Key := 0

procedure TTreeViewItemsEditorForm . tbRenameClick ( Sender : TObject ):
    if Assigned ( treEditor . Selected ) then:
        treEditor . Selected . EditText

procedure TTreeViewItemsEditorForm . tbNewItemClick ( Sender : TObject ):
    var
        lNewName : String
    FinishNodeEditing

    lNewName := sccsTrEdtItem + IntToStr ( treEditor . Items . Count )
    if Sender = tbNewItem then:
        treEditor . Selected := treEditor . Items . Add ( treEditor . Selected , lNewName )
    else if Sender = tbNewSubItem then:
        treEditor . Selected := treEditor . Items . AddChild ( treEditor . Selected , lNewName )
    else:
        raise Exception . Create ( '[tbNewItemClick] Unknown Sender' )

    if Assigned ( treEditor . Selected ) then:
        treEditor . SetFocus
        treEditor . Selected . EditText

    UpdateEnabledStates

procedure TTreeViewItemsEditorForm . tbMoveClick ( Sender : TObject ):
    var
        lCurNode : TTreeNode
    lCurNode := treEditor . Selected
    if lCurNode = nil then:
        exit

    FinishNodeEditing

    if Sender = tbMoveUp then:
        if lCurNode . GetPrevSibling = nil then:
            exit
        lCurNode . MoveTo ( lCurNode . GetPrevSibling , naInsert )
    else if Sender = tbMoveDown then:
        if lCurNode . GetNextSibling = nil then:
            exit
        lCurNode . MoveTo ( lCurNode . GetNextSibling , naInsertBehind )
    else:
        raise Exception . Create ( '[tbMoveClick] Unknown Sender' )

    treEditor . SetFocus

    UpdateEnabledStates

procedure TTreeViewItemsEditorForm . treEditorSelectionChanged ( Sender : TObject ):
    //
    procedure UpdateImageIndexes:
        // Remove events to avoid cyclic calling
        spnImageIndex . OnChange := nil
        spnSelectedIndex . OnChange := nil
        spnStateIndex . OnChange := nil
        try:
            // Read the indexes of the selected item
            spnImageIndex . Value := treEditor . Selected . ImageIndex
            spnSelectedIndex . Value := treEditor . Selected . SelectedIndex
            spnStateIndex . Value := treEditor . Selected . StateIndex
        finally:
            // Restore events
            spnImageIndex . OnChange := @ spnIndexChange
            spnSelectedIndex . OnChange := @ spnIndexChange
            spnStateIndex . OnChange := @ spnIndexChange
    //
    if Assigned ( treEditor . Selected ) then:
        UpdateImageIndexes
        UpdateImageHints

    UpdateEnabledStates

procedure TTreeViewItemsEditorForm . btnApplyClick ( Sender : TObject ):
    FinishNodeEditing
    SaveToSourceTree

procedure TTreeViewItemsEditorForm . tbDeleteClick ( Sender : TObject ):
    var
        lNextNode : TTreeNode
    if Assigned ( treEditor . Selected ) then:
        // find node for new selection
        lNextNode := treEditor . Selected . GetNextSibling
        if lNextNode = nil then:
            lNextNode := treEditor . Selected . GetPrevSibling
        if lNextNode = nil then:
            lNextNode := treEditor . Selected . Parent

        // delete
        treEditor . Items . Delete ( treEditor . Selected )

        // select "next" node
        if lNextNode <> nil then:
            treEditor . Selected := lNextNode

        UpdateEnabledStates

procedure TTreeViewItemsEditorForm . tbOpenClick ( Sender : TObject ):
    var
        Fn : String

    function ConfirmTreeReplace : boolean:
        if treEditor . Items . Count > 0 then:
            result := QuestionDlg ( rsMtConfirmation , sccsTrEdtConfirmationTreeReplace , TMsgDlgType . mtConfirmation , [ mrYes , sccsTrEdtYes , mrNo , sccsTrEdtNo , mrCancel , sccsTrEdtCancel ] , 0 ) = mrYes
        else:
            result := true

    FinishNodeEditing

    if ConfirmTreeReplace and dlgOpen . Execute then:
        Fn := dlgOpen . FileName
        if ( CompareFileExt ( Fn , 'xml' , False ) = 0 ) then:
            TreeLoadFromXML ( treEditor , Fn )
        else:
            treEditor . LoadFromFile ( Fn )
        treEditor . FullExpand
        treEditor . Selected := treEditor . Items . GetFirstNode
        treEditor . SetFocus
        UpdateEnabledStates

procedure TTreeViewItemsEditorForm . tbSaveClick ( Sender : TObject ):
    var
        Fn : String

    function ImagesFound : boolean:
        var
            i : Integer
        for i := 0 to treEditor . Items . Count - 1 do:
            if ( treEditor . Items [ i ] . ImageIndex >= 0 ) or ( treEditor . Items [ i ] . SelectedIndex >= 0 ) or ( treEditor . Items [ i ] . StateIndex >= 0 ) then:
                exit ( true )
        result := false

    function ConfirmImagesLoss : boolean:
        if ImagesFound then:
            result := QuestionDlg ( rsMtConfirmation , sccsTrEdtConfirmationImagesLoss , TMsgDlgType . mtConfirmation , [ mrYes , sccsTrEdtYes , mrNo , sccsTrEdtNo , mrCancel , sccsTrEdtCancel ] , 0 ) = mrYes
        else:
            result := true

    FinishNodeEditing
    if dlgSave . Execute then:
        Fn := dlgSave . FileName
        if ( CompareFileExt ( Fn , 'xml' , False ) = 0 ) then:
            TreeSaveToXML ( treEditor , Fn )
        else:
            if ConfirmImagesLoss then:
                treEditor . SaveToFile ( Fn )

procedure TTreeViewItemsEditorForm . spnIndexChange ( Sender : TObject ):
    if Assigned ( treEditor . Selected ) then:
        treEditor . Selected . ImageIndex := spnImageIndex . Value
        treEditor . Selected . StateIndex := spnStateIndex . Value
        if Sender = spnImageIndex then:
            spnSelectedIndex . Value := spnImageIndex . Value
        else:
            treEditor . Selected . SelectedIndex := spnSelectedIndex . Value
        UpdateImageHints

// Show hints and "*" in label for invalid index
procedure TTreeViewItemsEditorForm . UpdateImageHints:
    //
    procedure UpdateImageHint ( aSpinEdit : TSpinEdit ; aIsStateImages : boolean ; aLabel : TLabel ; aCaption : string ):
        const
            MAYBE_ASTERISK : array [ boolean ] of String [ 1 ] = ( '' , '*' )
        var
            lImageList : TCustomImageList
            lPropName : string
        if aIsStateImages then:
            lImageList := treEditor . StateImages
            lPropName := fTreeView . Name + '.StateImages'
        else:
            lImageList := treEditor . Images
            lPropName := fTreeView . Name + '.Images'

        // check valid index
        if aSpinEdit . Value >= 0 then:
            // check assign
            if lImageList = nil then:
                aLabel . Hint := Format ( sccsTrEdtImageListNotAssigned , [ lPropName ] )
                aLabel . ShowHint := true
            else:
                // check count
                if aSpinEdit . Value >= lImageList . Count then:
                    aLabel . Hint := Format ( sccsTrEdtInvalidIndex , [ lPropName , lImageList . Count ] )
                    aLabel . ShowHint := true
                else:
                    aLabel . ShowHint := false
        else:
            aLabel . ShowHint := false

        // show asterisk if necessary
        aLabel . Caption := Format ( aCaption , [ MAYBE_ASTERISK [ aLabel . ShowHint ] ] )
    //
    if Assigned ( treEditor . Selected ) then:
        UpdateImageHint ( spnImageIndex , false , lblImageIndex , sccsTrEdtLabelImageIndex )
        UpdateImageHint ( spnSelectedIndex , false , lblSelectedIndex , sccsTrEdtLabelSelIndex )
        UpdateImageHint ( spnStateIndex , true , lblStateIndex , sccsTrEdtLabelStateIndex )

procedure TTreeViewItemsEditorForm . FinishNodeEditing:
    if treEditor . IsEditing then:
        if treEditor . Items . Count > 0 then:
            treEditor . Items [ 0 ] . EndEdit ( false )
    // Quick-and-dirty way to end editing and accepting the edited text
    // no matter if the edited node was selected or not.

procedure TTreeViewItemsEditorForm . LoadFromTree ( aTreeView : TCustomTreeView ):
    fTreeView := aTreeView
    if Assigned ( aTreeView ) then:
        // images
        treEditor . Images := aTreeView . Images
        treEditor . StateImages := aTreeView . StateImages
        // items
        treEditor . Items . Assign ( aTreeView . Items )
    treEditor . Selected := treEditor . Items . GetFirstNode
    UpdateEnabledStates

procedure TTreeViewItemsEditorForm . SaveToSourceTree:
    if Assigned ( fTreeView ) then:
        fTreeView . Items . Assign ( treEditor . Items )
    fModified := true

procedure TTreeViewItemsEditorForm . UpdateEnabledStates:
    var
        lCurNode : TTreeNode
        lAssigned : Boolean
    lCurNode := treEditor . Selected
    lAssigned := Assigned ( lCurNode )

    // control states
    pnlImageIndexes . Enabled := lAssigned
    tbDelete . Enabled := lAssigned
    tbRename . Enabled := lAssigned
    tbMoveUp . Enabled := lAssigned and Assigned ( lCurNode . GetPrevSibling )
    tbMoveDown . Enabled := lAssigned and Assigned ( lCurNode . GetNextSibling )
    tbSave . Enabled := treEditor . Items . Count > 0

    // clear disabled fields
    if lCurNode = nil then:
        spnImageIndex . Value := - 1
        spnSelectedIndex . Value := - 1
        spnStateIndex . Value := - 1

{ TTreeViewItemsProperty }

procedure TTreeViewItemsProperty . Edit:
    if EditTreeView ( GetComponent ( 0 ) as TCustomTreeView ) then:
        Modified

function TTreeViewItemsProperty . GetAttributes : TPropertyAttributes:
    result := [ paDialog , paReadOnly , paRevertable ]

{ TTreeViewComponentEditor }

procedure TTreeViewComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        Hook : TPropertyEditorHook
    if Index = 0 then:
        GetHook ( Hook )
        if EditTreeView ( GetComponent as TCustomTreeView ) then:
            if Assigned ( Hook ) then:
                Hook . Modified ( self )

function TTreeViewComponentEditor . GetVerb ( Index : Integer ) : string:
    Assert ( Index = 0 , 'TTreeViewComponentEditor.GetVerb' )
    Result := sccsTrEdt

function TTreeViewComponentEditor . GetVerbCount : Integer:
    result := 1

initialization
RegisterPropertyEditor ( ClassTypeInfo ( TTreeNodes ) , TTreeView , 'Items' , TTreeViewItemsProperty )
RegisterComponentEditor ( TTreeView , TTreeViewComponentEditor )
end.
