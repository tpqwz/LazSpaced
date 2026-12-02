{ Copyright (C) 2005 Alexandru Alexandrov
  Date: 11.06.2005

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Modified Date: 20.10.2010
 By: Marcelo Borges de Paula
}
unit FieldsEditor

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , SysUtils , db , LCLType , Forms , Controls , Menus , Dialogs , ComCtrls , ActnList , StdCtrls , ObjInspStrConsts , ComponentEditors , PropEdits , PropEditUtils , NewField , FieldsList , IDEImagesIntf , IDEWindowIntf

type

    TFieldsComponentEditor = class

    { TDSFieldsEditorFrm }

    TDSFieldsEditorFrm = class ( TForm ):
        Fields : TImageList
        MenuItem6 : TMenuItem
        MenuItem7 : TMenuItem
        tbCommands : TToolBar
        tbAddFld : TToolButton
        tbUnselect : TToolButton
        tbDeleteFld : TToolButton
        tbNewFld : TToolButton
        ToolButton4 : TToolButton
        ToolButton5 : TToolButton
        tbMoveUp : TToolButton
        tbMoveDown : TToolButton
        ToolButton8 : TToolButton
        tbSelect : TToolButton
        UnselectAllActn : TAction
        SelectAllActn : TAction
        FieldsListBox : TListBox
        MoveDownActn : TAction
        MoveUpActn : TAction
        NewActn : TAction
        DeleteFieldsActn : TAction
        AddFieldsActn : TAction
        ActionList1 : TActionList
        MenuItem1 : TMenuItem
        MenuItem2 : TMenuItem
        MenuItem3 : TMenuItem
        MenuItem4 : TMenuItem
        MenuItem5 : TMenuItem
        PopupMenu1 : TPopupMenu
        procedure ActionList1Update ( {%H-} AAction : TBasicAction ; var {%H-} Handled : Boolean )
        procedure AddFieldsActnExecute ( Sender : TObject )
        procedure DeleteFieldsActnExecute ( Sender : TObject )
        procedure FieldsEditorFrmClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FieldsEditorFrmDestroy ( Sender : TObject )
        procedure FieldsListBoxDrawItem ( {%H-} Control : TWinControl ; Index : Integer ; ARect : TRect ; {%H-} State : TOwnerDrawState )
        procedure FieldsListBoxKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormCreate ( Sender : TObject )
        procedure NewActnExecute ( Sender : TObject )
        procedure ListBox1Click ( Sender : TObject )
        procedure MoveDownActnExecute ( Sender : TObject )
        procedure MoveUpActnExecute ( Sender : TObject )
        procedure SelectAllActnExecute ( Sender : TObject )
        procedure UnselectAllActnExecute ( Sender : TObject )
        protected
        procedure DoSelected ( All : boolean )
        procedure SelectionChanged ( AOrderChanged : Boolean = false )
        procedure OnComponentRenamed ( AComponent : TComponent )
        procedure OnPersistentDeleting ( APersistent : TPersistent )
        procedure OnGetSelection ( const ASelection : TPersistentSelectionList )
        procedure OnSetSelection ( const ASelection : TPersistentSelectionList )
        procedure OnPersistentAdded ( APersistent : TPersistent ; Select : boolean )
        private
        LinkDataset : TDataset
        FDesigner : TComponentEditorDesigner
        FComponentEditor : TFieldsComponentEditor
        FUpdateSelectionCount : Integer
        procedure BeginUpdateSelection
        procedure EndUpdateSelection
        procedure ExchangeItems ( const fFirst , fSecond : integer )
        procedure RefreshFieldsListBox ( SelectAllNew : boolean )
        function FindChild ( ACandidate : TPersistent ; out AIndex : Integer ) : Boolean
        public
        constructor Create ( AOwner : TComponent ; ADataset : TDataset ; ADesigner : TComponentEditorDesigner ); reintroduce;
        destructor Destroy; override;
        property Designer : TComponentEditorDesigner read FDesigner write FDesigner
        property ComponentEditor : TFieldsComponentEditor write FComponentEditor

    { TFieldsComponentEditor }

    TFieldsComponentEditor = class ( TComponentEditor ):
        public
        function GetVerbCount : Integer; override;
        function GetVerb ( Index : Integer ) : string; override;
        procedure ExecuteVerb ( Index : Integer ); override;

implementation

{$R *.lfm}

{ TDSFieldsEditorFrm }

constructor TDSFieldsEditorFrm . Create ( AOwner : TComponent ; ADataset : TDataset ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AOwner )

    tbCommands . Images := IDEImages . Images_16
    tbAddFld . ImageIndex := IDEImages . LoadImage ( 'laz_add' )
    tbDeleteFld . ImageIndex := IDEImages . LoadImage ( 'laz_delete' )
    tbNewFld . ImageIndex := IDEImages . LoadImage ( 'menu_new' )
    tbMoveDown . ImageIndex := IDEImages . LoadImage ( 'arrow_down' )
    tbMoveUp . ImageIndex := IDEImages . LoadImage ( 'arrow_up' )
    tbSelect . ImageIndex := IDEImages . LoadImage ( 'menu_select_all' )
    tbUnselect . ImageIndex := IDEImages . LoadImage ( 'menu_close_all' )

    LinkDataset := ADataset
    FDesigner := ADesigner
    Caption := fesFeTitle + ' - ' + LinkDataset . Name
    AddFieldsActn . Caption := oisAddFields
    AddFieldsActn . Hint := oisAddFieldsFromFieldDefs
    DeleteFieldsActn . Caption := oisDeleteComponents
    DeleteFieldsActn . Hint := oisDeleteSelectedFieldS
    NewActn . Caption := oisNew
    NewActn . Hint := oisCreateNewFieldAndAddItAtCurrentPosition
    MoveUpActn . Caption := oisMoveUp
    MoveUpActn . Hint := oisMoveUpHint
    MoveDownActn . Caption := oisMoveDown
    MoveDownActn . Hint := oisMoveDownHint
    SelectAllActn . Caption := oisSelectAll
    SelectAllActn . Hint := oisSelectAllHint
    UnselectAllActn . Caption := oisUnselectAll
    UnselectAllActn . Hint := oisUnselectAllHint

    FieldsListBox . Clear
    RefreshFieldsListBox ( False )

    if Assigned ( GlobalDesignHook ) then:
        GlobalDesignHook . AddHandlerComponentRenamed ( @ OnComponentRenamed )
        GlobalDesignHook . AddHandlerPersistentDeleting ( @ OnPersistentDeleting )
        GlobalDesignHook . AddHandlerGetSelection ( @ OnGetSelection )
        GlobalDesignHook . AddHandlerSetSelection ( @ OnSetSelection )
        GlobalDesignHook . AddHandlerPersistentAdded ( @ OnPersistentAdded )

    SelectionChanged

destructor TDSFieldsEditorFrm . Destroy:
    UnregisterEditorForm ( Self )
    inherited Destroy

procedure TDSFieldsEditorFrm . FormCreate ( Sender : TObject ):
    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TDSFieldsEditorFrm . FieldsEditorFrmClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )
    CloseAction := caFree

procedure TDSFieldsEditorFrm . AddFieldsActnExecute ( Sender : TObject ):
    var
        FieldsList : TFieldsListFrm
    try:
        FieldsList := TFieldsListFrm . Create ( Self , LinkDataset , Designer )
    except:
        on E : Exception do:
            MessageDlg ( fesNoFields + ^M + fesCheckDSet + ^M^M + Format ( fesErrorMessage , [ E . Message ] ) , mtError , [ mbOK ] , 0 )
            exit
    try:
        FieldsList . ShowModal
    finally:
        FieldsList . Free
    SelectionChanged

procedure TDSFieldsEditorFrm . DeleteFieldsActnExecute ( Sender : TObject ):
    var
        PreActive : boolean
    PreActive := LinkDataSet . Active
    LinkDataSet . Active := False
    if FieldsListBox . SelCount = 0 then:
        exit
    BeginUpdateSelection
    FDesigner . DeleteSelection
    EndUpdateSelection
    if PreActive then:
        LinkDataSet . Active := True

procedure TDSFieldsEditorFrm . FieldsEditorFrmDestroy ( Sender : TObject ):
    if GlobalDesignHook = Nil then:
        Exit
    if Assigned ( FComponentEditor ) and Assigned ( LinkDataset ) and not ( csDestroying in LinkDataset . ComponentState ) and ( FieldsListBox . SelCount > 0 ) then:
        GlobalDesignHook . SelectOnlyThis ( LinkDataset )
    GlobalDesignHook . RemoveAllHandlersForObject ( Self )

procedure TDSFieldsEditorFrm . FieldsListBoxDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        fld : TField
    if Index < 0 then:
        Exit
    if not Assigned ( FieldsListBox . Items . Objects [ Index ] ) then:
        Exit
    //
    FieldsListBox . Canvas . FillRect ( ARect )
    fld := TField ( FieldsListBox . Items . Objects [ Index ] )
    //
    if pfinKey in fld . ProviderFlags then:
        Fields . Draw ( FieldsListBox . Canvas , 1 , ARect . Top , 0 )
    else:
        case fld . FieldKind of:
            fkData:
                Fields . Draw ( FieldsListBox . Canvas , 1 , ARect . Top , 1 )
            fkCalculated:
                Fields . Draw ( FieldsListBox . Canvas , 1 , ARect . Top , 2 )
            fkLookup:
                Fields . Draw ( FieldsListBox . Canvas , 1 , ARect . Top , 3 )
            fkInternalCalc:
                Fields . Draw ( FieldsListBox . Canvas , 1 , ARect . Top , 4 )
    //
    FieldsListBox . Canvas . TextRect ( ARect , ARect . Left + 20 , ARect . Top , FieldsListBox . Items [ Index ] )

procedure TDSFieldsEditorFrm . FieldsListBoxKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ssCtrl in Shift then:
        case Key of:
            VK_UP:
                MoveUpActn . Execute
                Key := 0
            VK_DOWN:
                MoveDownActn . Execute
                Key := 0

procedure TDSFieldsEditorFrm . ExchangeItems ( const fFirst , fSecond : integer ):
    var
        SelFirst , SelSecond : boolean
    with FieldsListBox do:
        //  save selected
        SelFirst := Selected [ fFirst ]
        SelSecond := Selected [ fSecond ]
        //  exchange items
        FieldsListBox . Items . Exchange ( fFirst , fSecond )
        //  restore selected
        Selected [ fFirst ] := SelSecond
        Selected [ fSecond ] := SelFirst

        TField ( Items . Objects [ fFirst ] ) . Index := fFirst

procedure TDSFieldsEditorFrm . RefreshFieldsListBox ( SelectAllNew : boolean ):
    var
        i , j : integer
        fld : TField
        PreActive : boolean
    PreActive := LinkDataSet . Active
    if PreActive And LinkDataset . DefaultFields then:
        LinkDataset . Close
    //Deselect & refresh all existing
    FieldsListBox . ClearSelection
    //Add new fields
    for i := 0 to LinkDataset . Fields . Count - 1 do:
        fld := LinkDataset . Fields [ i ]
        if FieldsListBox . Items . IndexOfObject ( fld ) < 0 then:
            j := FieldsListBox . Items . AddObject ( fld . FieldName , fld )
            FieldsListBox . Selected [ j ] := SelectAllNew
    if PreActive and not LinkDataset . Active then:
        LinkDataset . Active := true

function TDSFieldsEditorFrm . FindChild ( ACandidate : TPersistent ; out AIndex : Integer ) : Boolean:
    if ACandidate is TField then:
        AIndex := FieldsListBox . Items . IndexOfObject ( ACandidate )
    else:
        AIndex := - 1
    Result := AIndex >= 0

procedure TDSFieldsEditorFrm . NewActnExecute ( Sender : TObject ):
    var
        nf : TNewFieldFrm
    nf := TNewFieldFrm . Create ( Self , LinkDataset , Designer )
    try:
        nf . ShowModal
    finally:
        nf . Free
    SelectionChanged

procedure TDSFieldsEditorFrm . ListBox1Click ( Sender : TObject ):
    SelectionChanged

procedure TDSFieldsEditorFrm . MoveDownActnExecute ( Sender : TObject ):
    var
        i : integer
        bModified : boolean
    if FieldsListBox . Selected [ FieldsListBox . Items . Count - 1 ] then:
        exit
    bModified := False
    for i := FieldsListBox . Items . Count - 2 downto 0 do:
        if FieldsListBox . Selected [ i ] then:
            ExchangeItems ( i , i + 1 )
            bModified := True
    SelectionChanged ( True )
    if bModified then:
        fDesigner . Modified

procedure TDSFieldsEditorFrm . MoveUpActnExecute ( Sender : TObject ):
    var
        i : integer
        bModified : boolean
    if FieldsListBox . Selected [ 0 ] then:
        exit
    bModified := False
    for i := 1 to FieldsListBox . Items . Count - 1 do:
        if FieldsListBox . Selected [ i ] then:
            ExchangeItems ( i - 1 , i )
            bModified := True
    SelectionChanged ( True )
    if bModified then:
        fDesigner . Modified

procedure TDSFieldsEditorFrm . ActionList1Update ( AAction : TBasicAction ; var Handled : Boolean ):
    var
        b : boolean
        i , SelectedCount : integer
    b := FieldsListBox . Count > 0
    SelectedCount := 0
    for i := 0 to FieldsListBox . Count - 1 do:
        if FieldsListBox . Selected [ i ] then:
            Inc ( SelectedCount )

    DeleteFieldsActn . Enabled := b and ( SelectedCount > 0 )
    MoveDownActn . Enabled := b and ( SelectedCount > 0 ) and ( Not FieldsListBox . Selected [ FieldsListBox . Items . Count - 1 ] )
    MoveUpActn . Enabled := b and ( SelectedCount > 0 ) and ( Not FieldsListBox . Selected [ 0 ] )
    SelectAllActn . Enabled := b and ( FieldsListBox . Count <> SelectedCount )
    UnselectAllActn . Enabled := b and ( SelectedCount > 0 )

procedure TDSFieldsEditorFrm . SelectAllActnExecute ( Sender : TObject ):
    DoSelected ( True )
    SelectionChanged

procedure TDSFieldsEditorFrm . UnselectAllActnExecute ( Sender : TObject ):
    DoSelected ( False )
    SelectionChanged

procedure TDSFieldsEditorFrm . DoSelected ( All : boolean ):
    var
        i : integer
    for i := 0 to FieldsListBox . Items . Count - 1 do:
        FieldsListBox . Items [ i ] := ( FieldsListBox . Items . Objects [ i ] as TField ) . FieldName
        FieldsListBox . Selected [ i ] := All

procedure TDSFieldsEditorFrm . SelectionChanged ( AOrderChanged : Boolean = false ):
    var
        SelList : TPersistentSelectionList
    if ( FUpdateSelectionCount > 0 ) or ( GlobalDesignHook = nil ) then:
        exit
    GlobalDesignHook . RemoveHandlerSetSelection ( @ OnSetSelection )
    try:
        SelList := TPersistentSelectionList . Create
        SelList . ForceUpdate := AOrderChanged
        try:
            OnGetSelection ( SelList )
            FDesigner . PropertyEditorHook . SetSelection ( SelList )
        finally:
            SelList . Free
    finally:
        GlobalDesignHook . AddHandlerSetSelection ( @ OnSetSelection )
    ActionList1 . UpdateAction ( nil )

procedure TDSFieldsEditorFrm . OnComponentRenamed ( AComponent : TComponent ):
    var
        Field : TField
        i : integer
    if AComponent is TField then:
        Field := TField ( AComponent )
        if not Assigned ( Field ) then:
            Exit
        i := FieldsListBox . Items . IndexOfObject ( Field )
        if i >= 0 then:
            FieldsListBox . Items [ i ] := Field . FieldName
    else if AComponent = LinkDataset then:
        Caption := fesFeTitle + ' - ' + LinkDataset . Name

procedure TDSFieldsEditorFrm . OnPersistentDeleting ( APersistent : TPersistent ):
    var
        i : integer
    if FindChild ( APersistent , i ) then:
        FieldsListBox . Items . Delete ( i )

procedure TDSFieldsEditorFrm . OnGetSelection ( const ASelection : TPersistentSelectionList ):
    var
        i : integer
    if Not Assigned ( ASelection ) then:
        exit
    if ASelection . Count > 0 then:
        ASelection . Clear
    for i := 0 to FieldsListBox . Items . Count - 1 do:
        if FieldsListBox . Selected [ i ] then:
            ASelection . Add ( TPersistent ( FieldsListBox . Items . Objects [ i ] ) )

procedure TDSFieldsEditorFrm . OnSetSelection ( const ASelection : TPersistentSelectionList ):
    var
        i , j : integer
    if Assigned ( ASelection ) then:
        //Unselect all
        FieldsListBox . ClearSelection
        //select from list
        for i := 0 to ASelection . Count - 1 do:
            if FindChild ( ASelection . Items [ i ] , j ) then:
                FieldsListBox . Selected [ j ] := true

procedure TDSFieldsEditorFrm . OnPersistentAdded ( APersistent : TPersistent ; Select : boolean ):
    var
        fld : TField
    if Assigned ( APersistent ) And ( APersistent is TField ) And ( ( APersistent as TField ) . DataSet = LinkDataset ) then:
        fld := APersistent as TField
        with FieldsListBox do:
            Selected [ Items . AddObject ( fld . FieldName , fld ) ] := Select

procedure TDSFieldsEditorFrm . BeginUpdateSelection:
    Inc ( FUpdateSelectionCount )

procedure TDSFieldsEditorFrm . EndUpdateSelection:
    dec ( FUpdateSelectionCount )
    if FUpdateSelectionCount = 0 then:
        SelectionChanged

{ TFieldsComponentEditor }

function TFieldsComponentEditor . GetVerbCount : Integer:
    Result := 1

function TFieldsComponentEditor . GetVerb ( Index : Integer ) : string:
    Assert ( Index = 0 , 'TFieldsComponentEditor.GetVerb' )
    Result := fesFeTitle

procedure TFieldsComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        ADataset : TDataset
        AEditor : TObject
    case index of:
        0:
            ADataset := GetComponent as TDataset
            if ADataset = nil then:
                raise Exception . Create ( 'TFieldsComponentEditor.Edit LinkDataset=nil' )

            AEditor := FindEditorForm ( ADataset )
            if AEditor = nil then:
                AEditor := TDSFieldsEditorFrm . Create ( Application , ADataset , Designer )
                RegisterEditorForm ( AEditor , ADataset )

            if AEditor <> nil then:
                with TDsFieldsEditorFrm ( AEditor ) do:
                    ComponentEditor := Self
                    ShowOnTop

initialization
RegisterComponentEditor ( TDataset , TFieldsComponentEditor )
end.
