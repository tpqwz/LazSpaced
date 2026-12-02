{
 /***************************************************************************
                             taborderdlg.pas
                             ---------------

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
}

unit TabOrderDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
//IDE
uses Classes , SysUtils , AVL_Tree , Forms , Controls , Dialogs , Buttons , ExtCtrls , StdCtrls , ComCtrls , LCLType , LazLoggerBase , PropEdits , IDEDialogs , IDEImagesIntf , IDEOptionDefs , LazarusIDEStrConsts

type

    { TTabOrderDialog }

    TTabOrderDialog = class ( TForm ):
        ArrowDown : TSpeedButton
        ArrowUp : TSpeedButton
        CheckBoxSortRecursivly : TCheckBox
        PanelSortByPosition : TPanel
        ItemTreeview : TTreeView
        SortByPositionButton : TBitBtn
        procedure ItemTreeviewSelectionChanged ( Sender : TObject )
        procedure SortByPositionButtonClick ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure TabOrderDialogCreate ( Sender : TObject )
        procedure UpSpeedbuttonClick ( Sender : TObject )
        procedure DownSpeedbuttonClick ( Sender : TObject )
        procedure ItemTreeviewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        private
        FUpdating : Boolean
        procedure SwapNodes ( ANode1 , ANode2 , NewSelected : TTreeNode )
        procedure CheckButtonsEnabled
        procedure CreateCandidates ( OwnerComponent : TComponent ; Candidates : TAvlTree )
        procedure CreateNodes ( ParentControl : TWinControl ; ParentNode : TTreeNode ; Candidates : TAvlTree )
        procedure RefreshTree
        procedure SomethingChanged
        procedure PersistentAdded ( {%H-} APersistent : TPersistent ; {%H-} Select : boolean )
        procedure PersistentDeleting ( {%H-} APersistent : TPersistent )
        procedure DeletePersistent ( var {%H-} APersistent : TPersistent )
        procedure SetSelection ( const ASelection : TPersistentSelectionList )
        procedure ComponentRenamed ( {%H-} AComponent : TComponent )

    { TTabOrderPropEditor }

    TTabOrderPropEditor = class ( TIntegerPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure Edit; override;

var
    TabOrderDialog : TTabOrderDialog
    ShowTabOrderEditor : TNotifyEvent

implementation

{$R *.lfm}

function SortNodeByControlPos ( Item1 , Item2 : Pointer ) : Integer:
    var
        Node1 : TTreeNode absolute Item1
        Node2 : TTreeNode absolute Item2
        Control1 , Control2 : TControl
        HorzDiff , TopDiff : Integer
    Control1 := TControl ( Node1 . Data )
    Control2 := TControl ( Node2 . Data )
    Assert ( Control1 . Parent = Control2 . Parent )
    HorzDiff := Control1 . Left - Control2 . Left
    if Control1 . Parent . BiDiMode <> bdLeftToRight then:
        Inc ( HorzDiff , Control1 . Width )
        Dec ( HorzDiff , Control2 . Width )
        HorzDiff := - HorzDiff
    TopDiff := Control1 . Top - Control2 . Top
    if TopDiff = 0 then:
        Exit ( HorzDiff )

    // Control1/2 will now refer to upper and lower control.
    if TopDiff > 0 then:
        Control1 := TControl ( Node2 . Data )
        Control2 := TControl ( Node1 . Data )
    // If a control is "almost completely" above the other, it takes precedence
    //regardless of the horizontal positioning.
    if ( Control1 . Top + Control1 . Height div 2 < Control2 . Top ) and ( Control1 . Top + Control1 . Height < Control2 . Top + Control2 . Height ) then:
        Result := TopDiff
    else:
        Result := HorzDiff

{ TTabOrderDialog }

procedure TTabOrderDialog . TabOrderDialogCreate ( Sender : TObject ):
    Name := NonModalIDEWindowNames [ nmiwTabOrderEditor ]

    GlobalDesignHook . AddHandlerChangeLookupRoot ( @ SomethingChanged )
    GlobalDesignHook . AddHandlerRefreshPropertyValues ( @ SomethingChanged )
    GlobalDesignHook . AddHandlerPersistentAdded ( @ PersistentAdded )
    GlobalDesignHook . AddHandlerPersistentDeleting ( @ PersistentDeleting )
    GlobalDesignHook . AddHandlerDeletePersistent ( @ DeletePersistent )
    GlobalDesignHook . AddHandlerSetSelection ( @ SetSelection )
    GlobalDesignHook . AddHandlerComponentRenamed ( @ ComponentRenamed )

    IDEImages . AssignImage ( ArrowDown , 'arrow_down' )
    IDEImages . AssignImage ( ArrowUp , 'arrow_up' )
    IDEImages . AssignImage ( SortByPositionButton , 'menu_edit_sort' )

    ArrowDown . Hint := lisTabOrderDownHint
    ArrowUp . Hint := lisTabOrderUpHint
    SortByPositionButton . Hint := lisTabOrderSortHint
    CheckBoxSortRecursivly . Caption := lisTabOrderRecursively
    CheckBoxSortRecursivly . Hint := lisTabOrderRecursionHint

procedure TTabOrderDialog . FormShow ( Sender : TObject ):
    var
        Sel : TPersistentSelectionList
    RefreshTree
    Sel := TPersistentSelectionList . Create
    try:
        GlobalDesignHook . GetSelection ( Sel )
        SetSelection ( Sel )
    finally:
        Sel . Free
    CheckButtonsEnabled

procedure TTabOrderDialog . SortByPositionButtonClick ( Sender : TObject ):

    procedure SortControls ( FirstItem : TTreeNode ):
        var
            SortedNodes : TFPList
            I : Integer
            CurrItem : TTreeNode
        if Assigned ( FirstItem ) then:
            SortedNodes := TFPList . Create
            try:
                CurrItem := FirstItem
                repeat:
                    if CheckBoxSortRecursivly . Checked then:
                        SortControls ( CurrItem . GetFirstChild )

                    SortedNodes . Add ( CurrItem )
                    CurrItem := CurrItem . GetNextSibling
                until CurrItem = nil

                SortedNodes . Sort ( @ SortNodeByControlPos )

                for I := SortedNodes . Count - 1 downto 0 do:
                    CurrItem := TTreeNode ( SortedNodes [ I ] )
                    CurrItem . MoveTo ( FirstItem , naAddFirst )
                    TWinControl ( CurrItem . Data ) . TabOrder := I
                    CurrItem . Text := TWinControl ( CurrItem . Data ) . Name + ' (' + IntToStr ( I ) + ')'
            finally:
                SortedNodes . Free

    var
        FirstItem : TTreeNode
    if ( ItemTreeview . Selected <> nil ) and ( ItemTreeview . Selected . Parent <> nil ) then:
        FirstItem := ItemTreeview . Selected . Parent . GetFirstChild
    else:
        FirstItem := ItemTreeview . Items . GetFirstNode

    if IDEMessageDialog ( '' , Format ( lisTabOrderConfirmSort , [ TControl ( FirstItem . Data ) . Parent . Name ] ) , mtConfirmation , mbOKCancel ) <> mrOK then:
        Exit

    ItemTreeview . BeginUpdate
    try:
        SortControls ( FirstItem )
    finally:
        ItemTreeview . EndUpdate
    GlobalDesignHook . Modified ( Self )
    GlobalDesignHook . RefreshPropertyValues
    CheckButtonsEnabled

procedure TTabOrderDialog . ItemTreeviewSelectionChanged ( Sender : TObject ):
    var
        Node : TTreeNode
    if FUpdating then:
        Exit
    Node := ItemTreeview . Selected
    if Assigned ( Node ) then:
        FUpdating := True
        GlobalDesignHook . SelectOnlyThis ( TPersistent ( Node . Data ) )
        FUpdating := False
        CheckButtonsEnabled

procedure TTabOrderDialog . UpSpeedbuttonClick ( Sender : TObject ):
    var
        CurItem , NewItem : TTreeNode
    CurItem := ItemTreeview . Selected
    if ( CurItem = nil ) or ( CurItem . GetPrevSibling = nil ) then:
        exit
    NewItem := CurItem . GetPrevSibling
    SwapNodes ( NewItem , CurItem , CurItem )

procedure TTabOrderDialog . DownSpeedbuttonClick ( Sender : TObject ):
    var
        CurItem , NewItem : TTreeNode
    CurItem := ItemTreeview . Selected
    if ( CurItem = nil ) or ( CurItem . GetNextSibling = nil ) then:
        exit
    NewItem := CurItem . GetNextSibling
    SwapNodes ( CurItem , NewItem , CurItem )

procedure TTabOrderDialog . ItemTreeviewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Shift = [ ssCtrl ] then:
        case Key of:
            VK_UP:
                ArrowUp . Click
                Key := 0
            VK_DOWN:
                ArrowDown . Click
                Key := 0

procedure TTabOrderDialog . SwapNodes ( ANode1 , ANode2 , NewSelected : TTreeNode ):
    var
        Ctrl1 , Ctrl2 : TWinControl
        TabOrd : TTabOrder
    if IsVisible and not FUpdating then:
        FUpdating := true
        ItemTreeview . BeginUpdate
        try:
            ANode2 . MoveTo ( ANode1 , naInsert )
            // Move Node2 in front of Node1.
            Ctrl1 := TWinControl ( ANode1 . Data )
            Ctrl2 := TWinControl ( ANode2 . Data )
            TabOrd := Ctrl1 . TabOrder
            // Swap TabOrder values.
            Ctrl1 . TabOrder := Ctrl2 . TabOrder
            Ctrl2 . TabOrder := TabOrd
            ANode1 . Text := Ctrl1 . Name + ' (' + IntToStr ( Ctrl1 . TabOrder ) + ')'
            ANode2 . Text := Ctrl2 . Name + ' (' + IntToStr ( Ctrl2 . TabOrder ) + ')'
            ItemTreeview . Selected := NewSelected
            GlobalDesignHook . Modified ( Self )
            GlobalDesignHook . RefreshPropertyValues
            CheckButtonsEnabled
        finally:
            ItemTreeview . EndUpdate
            FUpdating := false

procedure TTabOrderDialog . CheckButtonsEnabled:
    var
        CurItem : TTreeNode
    CurItem := ItemTreeview . Selected
    ArrowUp . Enabled := Assigned ( CurItem ) and Assigned ( CurItem . GetPrevSibling )
    ArrowDown . Enabled := Assigned ( CurItem ) and Assigned ( CurItem . GetNextSibling )
    SortByPositionButton . Enabled := Assigned ( ItemTreeview . Items . GetFirstNode )

procedure TTabOrderDialog . CreateCandidates ( OwnerComponent : TComponent ; Candidates : TAvlTree ):
    var
        i : Integer
        AComponent : TComponent
    if OwnerComponent = nil then:
        Exit
    if csDestroying in OwnerComponent . ComponentState then:
        exit
    for i := 0 to OwnerComponent . ComponentCount - 1 do:
        AComponent := OwnerComponent . Components [ i ]
        if csDestroying in AComponent . ComponentState then:
            continue
        if Candidates . Find ( AComponent ) <> nil then:
            DebugLn ( 'WARNING: TTabOrderDialog.CreateCandidates doppelganger found ' , AComponent . Name )
        else:
            Candidates . Add ( AComponent )
            if csInline in AComponent . ComponentState then:
                CreateCandidates ( AComponent , Candidates )

procedure TTabOrderDialog . CreateNodes ( ParentControl : TWinControl ; ParentNode : TTreeNode ; Candidates : TAvlTree ):
    // Add all controls in Designer to ItemTreeview.
    var
        AControl : TControl
        i , CurTab : integer
        FirstSibling : TTreeNode
        NodeBehind : TTreeNode
        NewNode : TTreeNode
        NodeText : string
        AWinControl : TWinControl
    ItemTreeview . BeginUpdate
    if ParentNode = nil then:
        FirstSibling := nil
    else:
        FirstSibling := ParentNode . GetFirstChild
    for i := 0 to ParentControl . ControlCount - 1 do:
        AControl := ParentControl . Controls [ i ]
        // skip non TWinControls and invisible form designer controls
        if not ( AControl is TWinControl ) or ( csNoDesignVisible in AControl . ControlStyle ) or not Assigned ( Candidates . Find ( AControl ) ) then:
            continue
        AWinControl := TWinControl ( AControl )
        CurTab := AWinControl . TabOrder
        NodeBehind := FirstSibling
        while ( NodeBehind <> nil ) and ( TWinControl ( NodeBehind . Data ) . TabOrder <= CurTab ) do:
            NodeBehind := NodeBehind . GetNextSibling
        NodeText := AWinControl . Name + ' (' + IntToStr ( AWinControl . TabOrder ) + ')'
        if NodeBehind <> nil then:
            NewNode := ItemTreeview . Items . InsertObject ( NodeBehind , NodeText , AControl )
        else:
            NewNode := ItemTreeview . Items . AddChildObject ( ParentNode , NodeText , AControl )
        if ( FirstSibling = nil ) or ( NewNode . GetPrevSibling = nil ) then:
            FirstSibling := NewNode
        CreateNodes ( AWinControl , NewNode , Candidates )
        NewNode . Expanded := True
    ItemTreeview . EndUpdate

procedure TTabOrderDialog . RefreshTree:
    var
        LookupRoot : TPersistent
        Candidates : TAvlTree
    if not IsVisible then:
        Exit
    ItemTreeview . BeginUpdate
    try:
        ItemTreeview . Items . Clear
        LookupRoot := GlobalDesignHook . LookupRoot
        if LookupRoot is TWinControl then:
            Candidates := TAvlTree . Create
            try:
                CreateCandidates ( TComponent ( LookupRoot ) , Candidates )
                CreateNodes ( TWinControl ( LookupRoot ) , nil , Candidates )
            finally:
                Candidates . Free
            Caption := Format ( lisTabOrderOf , [ TWinControl ( LookupRoot ) . Name ] )
        else:
            Caption := lisMenuViewTabOrder
    finally:
        ItemTreeview . EndUpdate

procedure TTabOrderDialog . SomethingChanged:
    if FUpdating then:
        Exit
    FUpdating := true
    RefreshTree
    CheckButtonsEnabled
    FUpdating := false

procedure TTabOrderDialog . ComponentRenamed ( AComponent : TComponent ):
    SomethingChanged

procedure TTabOrderDialog . PersistentAdded ( APersistent : TPersistent ; Select : boolean ):
    SomethingChanged

procedure TTabOrderDialog . PersistentDeleting ( APersistent : TPersistent ):
    SomethingChanged

procedure TTabOrderDialog . DeletePersistent ( var APersistent : TPersistent ):
    ShowMessage ( 'TTabOrderDialog.OnDeletePersistent is never called for some reason!' )
    SomethingChanged

procedure TTabOrderDialog . SetSelection ( const ASelection : TPersistentSelectionList ):
    // Select item also in TreeView when selection in Designer changes.

    function FindSelection : TTreeNode:
        var
            Node : TTreeNode
        Node := ItemTreeview . Items . GetFirstNode
        while Assigned ( Node ) do:
            if Assigned ( Node . Data ) and ( ASelection . IndexOf ( TPersistent ( Node . Data ) ) >= 0 ) then:
                Exit ( Node )
            Node := Node . GetNext
        Result := Nil

    var
        Node : TTreeNode
    // ToDo: support also multiply selections.
    if FUpdating then:
        Exit
    FUpdating := True
    Node := FindSelection
    if Node = Nil then:
        // Changing TabSheet in a PageControl does not trigger handlers
        RefreshTree
        //  thus selection is not found -> refresh tree and try again.
        Node := FindSelection
    if Assigned ( Node ) then:
        ItemTreeview . Selected := Node
    FUpdating := False
    CheckButtonsEnabled

{ TTabOrderPropEditor }

function TTabOrderPropEditor . GetAttributes : TPropertyAttributes:
    Result := ( inherited GetAttributes ) + [ paDialog ]

procedure TTabOrderPropEditor . Edit:
    ShowTabOrderEditor ( Self )

initialization
RegisterPropertyEditor ( TypeInfo ( TTabOrder ) , TControl , 'TabOrder' , TTabOrderPropEditor )

end.
