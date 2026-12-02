unit DBGridColumnsPropEditForm

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
uses Classes , SysUtils , TypInfo , DB , System . UITypes , LCLType , Dialogs , Forms , ComCtrls , StdCtrls , ActnList , DBGrids , LazLoggerBase , ObjInspStrConsts , IDEImagesIntf , PropEdits , PropEditUtils

type
    { TDBGridColumnsPropertyEditorForm }

    TDBGridColumnsPropertyEditorForm = class ( TForm ):
        actAdd : TAction
        actDel : TAction
        actAddFields : TAction
        actDeleteAll : TAction
        actFetchLabels : TAction
        actMoveUp : TAction
        actMoveDown : TAction
        ActionList1 : TActionList
        CollectionListBox : TListBox
        DividerToolButton1 : TToolButton
        DividerToolButton2 : TToolButton
        DividerToolButton3 : TToolButton
        ToolBar1 : TToolBar
        AddButton : TToolButton
        DeleteButton : TToolButton
        DividerToolButton : TToolButton
        MoveUpButton : TToolButton
        MoveDownButton : TToolButton
        btAddFlds : TToolButton
        ToolButton1 : TToolButton
        ToolButton2 : TToolButton
        procedure actAddExecute ( Sender : TObject )
        procedure actAddFieldsExecute ( Sender : TObject )
        procedure actDeleteAllExecute ( Sender : TObject )
        procedure actDelExecute ( Sender : TObject )
        procedure actFetchLabelsExecute ( Sender : TObject )
        procedure actMoveDownExecute ( Sender : TObject )
        procedure actMoveUpExecute ( Sender : TObject )
        procedure CollectionListBoxClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        private
        FCollection : TCollection
        FOwnerComponent : TPersistent
        FOwnerPersistent : TPersistent
        FPropertyName : String
        procedure FillCollectionListBox
        function GetDataSet : TDataSet
        procedure SelectInObjectInspector ( ForceUpdate : Boolean )
        procedure UnSelectInObjectInspector ( ForceUpdate : Boolean )
        procedure UpdDesignHook ( aSelection : TPersistentSelectionList )
        procedure NotifyCollectionChanged
        protected
        procedure UpdateCaption
        procedure UpdateButtons
        procedure PersistentAdded ( {%H-} APersistent : TPersistent ; {%H-} Select : boolean )
        procedure ComponentRenamed ( AComponent : TComponent )
        procedure PersistentDeleting ( APersistent : TPersistent )
        procedure RefreshPropertyValues
        public
        procedure SetCollection ( NewCollection : TCollection ; NewOwnerPersistent : TPersistent ; const NewPropName : String )
        procedure Modified

implementation

{$R *.lfm}

type
    TPersistentAccess = class ( TPersistent )

procedure TDBGridColumnsPropertyEditorForm . FormCreate ( Sender : TObject ):
    ToolBar1 . Images := IDEImages . Images_16
    actAdd . Caption := oiColEditAdd
    actAddFields . Caption := dceAddFields
    actAddFields . ImageIndex := IDEImages . LoadImage ( 'laz_add' )
    actFetchLabels . Caption := dceFetchLabels
    actFetchLabels . ImageIndex := IDEImages . LoadImage ( 'laz_add' )
    actDel . Caption := oiColEditDelete
    actMoveUp . Caption := oiColEditUp
    actMoveDown . Caption := oiColEditDown
    actAdd . ImageIndex := IDEImages . LoadImage ( 'laz_add' )
    actDel . ImageIndex := IDEImages . LoadImage ( 'laz_delete' )
    actDeleteAll . Caption := dceDeleteAll
    actDeleteAll . ImageIndex := IDEImages . LoadImage ( 'laz_delete' )
    actMoveUp . ImageIndex := IDEImages . LoadImage ( 'arrow_up' )
    actMoveDown . ImageIndex := IDEImages . LoadImage ( 'arrow_down' )
    actMoveUp . ShortCut := scCtrl or VK_UP
    actMoveDown . ShortCut := scCtrl or VK_DOWN

    actAdd . Hint := oiColEditAdd
    actDel . Hint := oiColEditDelete
    actMoveUp . Hint := oiColEditUp
    actMoveDown . Hint := oiColEditDown

procedure TDBGridColumnsPropertyEditorForm . FormDestroy ( Sender : TObject ):
    if GlobalDesignHook <> nil then:
        GlobalDesignHook . RemoveAllHandlersForObject ( Self )

procedure TDBGridColumnsPropertyEditorForm . CollectionListBoxClick ( Sender : TObject ):
    // Do not use OnSelectionChange because it fires on changing ItemIndex by code
    // (OnClick does not)
    UpdateButtons
    UpdateCaption
    SelectInObjectInspector ( False )

procedure TDBGridColumnsPropertyEditorForm . actAddExecute ( Sender : TObject ):
    if FCollection = nil then:
        Exit
    FCollection . Add

    FillCollectionListBox
    if CollectionListBox . Items . Count > 0 then:
        CollectionListBox . ItemIndex := CollectionListBox . Items . Count - 1
    SelectInObjectInspector ( True )
    NotifyCollectionChanged
    UpdateButtons
    UpdateCaption
    Modified

procedure TDBGridColumnsPropertyEditorForm . actAddFieldsExecute ( Sender : TObject ):
    var
        DataSet : TDataSet
        Item : TColumn
        i : Integer
    if FCollection = nil then:
        Exit
    if not ( FCollection is TDBGridColumns ) then:
        Exit
    DataSet := GetDataSet
    if DataSet = nil then:
        Exit

    if FCollection . Count > 0 then:
        if ( MessageDlg ( dceColumnEditor , dceOkToDelete , mtConfirmation , [ mbYes , mbNo ] , 0 ) <> mrYes ) then:
            Exit

    try:
        FCollection . Clear
        for i := 0 to DataSet . Fields . Count - 1 do:
            Item := FCollection . Add as TColumn
            Item . Field := DataSet . Fields [ i ]
            Item . Title . Caption := DataSet . Fields [ i ] . DisplayLabel
    finally:
        NotifyCollectionChanged
        RefreshPropertyValues
        UpdateButtons
        UpdateCaption
        Modified

procedure TDBGridColumnsPropertyEditorForm . actDeleteAllExecute ( Sender : TObject ):
    if FCollection = nil then:
        Exit
    if ( MessageDlg ( dceColumnEditor , dceOkToDelete , mtConfirmation , [ mbYes , mbNo ] , 0 ) = mrYes ) then:
        try:
            UnSelectInObjectInspector ( True )
            FCollection . Clear
        finally:
            NotifyCollectionChanged
            RefreshPropertyValues
            UpdateButtons
            UpdateCaption
            Modified

procedure TDBGridColumnsPropertyEditorForm . actDelExecute ( Sender : TObject ):
    var
        I : Integer
    if FCollection = nil then:
        Exit
    I := CollectionListBox . ItemIndex
    if ( I < 0 ) or ( I >= FCollection . Count ) then:
        Exit
    if MessageDlg ( oisConfirmDelete , Format ( oisDeleteItem , [ FCollection . Items [ I ] . DisplayName ] ) , mtConfirmation , [ mbYes , mbNo ] , 0 ) <> mrYes then:
        Exit

    CollectionListBox . ItemIndex := - 1
    // unselect all items in OI (collections can act strange on delete)
    UnSelectInObjectInspector ( True )
    // now delete
    FCollection . Items [ I ] . Free
    // update listbox after whatever happened
    FillCollectionListBox
    // set new ItemIndex
    if I >= CollectionListBox . Items . Count then:
        I := CollectionListBox . Items . Count - 1
    if I >= 0 then:
        CollectionListBox . ItemIndex := I
        SelectInObjectInspector ( False )
    NotifyCollectionChanged
    Modified
    UpdateButtons
    UpdateCaption

procedure TDBGridColumnsPropertyEditorForm . actFetchLabelsExecute ( Sender : TObject ):
    var
        Column : TColumn
        DataSet : TDataSet
        Field : TField
        i : Integer
    DataSet := GetDataSet
    if DataSet = nil then:
        Exit

    if MessageDlg ( dceColumnEditor , dceWillReplaceContinue , mtConfirmation , [ mbYes , mbNo ] , 0 ) <> mrYes then:
        Exit

    for i := 0 to FCollection . Count - 1 do:
        Column := FCollection . Items [ i ] as TColumn
        Field := DataSet . FindField ( Column . FieldName )
        if Field <> nil then:
            Column . Title . Caption := Field . DisplayLabel

procedure TDBGridColumnsPropertyEditorForm . actMoveDownExecute ( Sender : TObject ):
    var
        I : Integer
    if FCollection = nil then:
        Exit

    I := CollectionListBox . ItemIndex
    if I >= FCollection . Count - 1 then:
        Exit

    FCollection . Items [ I ] . Index := I + 1
    CollectionListBox . ItemIndex := I + 1

    FillCollectionListBox
    SelectInObjectInspector ( True )
    NotifyCollectionChanged
    Modified

procedure TDBGridColumnsPropertyEditorForm . actMoveUpExecute ( Sender : TObject ):
    var
        I : Integer
    if FCollection = nil then:
        Exit

    I := CollectionListBox . ItemIndex
    if I < 0 then:
        Exit

    FCollection . Items [ I ] . Index := I - 1
    CollectionListBox . ItemIndex := I - 1

    FillCollectionListBox
    SelectInObjectInspector ( True )
    NotifyCollectionChanged
    Modified

procedure TDBGridColumnsPropertyEditorForm . UpdateCaption:
    var
        NewCaption : String
    //I think to match Delphi this should be formatted like
    //"Editing ComponentName.PropertyName[Index]"
    if FOwnerPersistent is TComponent then:
        NewCaption := TComponent ( FOwnerPersistent ) . Name
    else if FOwnerPersistent <> nil then:
        NewCaption := FOwnerPersistent . GetNamePath
    else:
        NewCaption := ''

    if NewCaption <> '' then:
        NewCaption := NewCaption + '.'
    NewCaption := oiColEditEditing + ' ' + NewCaption + FPropertyName

    if CollectionListBox . ItemIndex > - 1 then:
        NewCaption := NewCaption + '[' + IntToStr ( CollectionListBox . ItemIndex ) + ']'
    Caption := NewCaption

procedure TDBGridColumnsPropertyEditorForm . UpdateButtons:
    var
        I : Integer
    I := CollectionListBox . ItemIndex
    actAdd . Enabled := FCollection <> nil
    actFetchLabels . Enabled := actAdd . Enabled and ( CollectionListBox . Items . Count > 0 )
    actDel . Enabled := I > - 1
    actMoveUp . Enabled := I > 0
    actMoveDown . Enabled := ( I >= 0 ) and ( I < CollectionListBox . Items . Count - 1 )
    DividerToolButton1 . Visible := ( FCollection is TDBGridColumns )
    btAddFlds . Visible := DividerToolButton1 . Visible
    actAddFields . Enabled := DividerToolButton1 . Visible

procedure TDBGridColumnsPropertyEditorForm . PersistentAdded ( APersistent : TPersistent ; Select : boolean ):
    //DebugLn('*** TDBGridColumnsPropertyEditorForm.PersistentAdded called ***');
    FillCollectionListBox

procedure TDBGridColumnsPropertyEditorForm . ComponentRenamed ( AComponent : TComponent ):
    //DebugLn('*** TDBGridColumnsPropertyEditorForm.ComponentRenamed called ***');
    if AComponent = FOwnerPersistent then:
        UpdateCaption

procedure TDBGridColumnsPropertyEditorForm . PersistentDeleting ( APersistent : TPersistent ):
    // For some reason this is called only when the whole collection is deleted,
    // for example when changing to another project. Thus clear the whole collection.
    DebugLn ( [ 'TDBGridColumnsPropertyEditorForm.PersistentDeleting: APersistent=' , APersistent , ', FOwnerPersistent=' , FOwnerPersistent , ', FOwnerComponent=' , FOwnerComponent ] )
    SetCollection ( nil , nil , '' )
    Hide
    UpdateButtons
    UpdateCaption

procedure TDBGridColumnsPropertyEditorForm . RefreshPropertyValues:
    FillCollectionListBox
    //DebugLn('*** TDBGridColumnsPropertyEditorForm.RefreshPropertyValues called ***');

procedure TDBGridColumnsPropertyEditorForm . FillCollectionListBox:
    var
        ItemIndex : Integer
        i : Integer
    CollectionListBox . Items . BeginUpdate
    try:
        ItemIndex := CollectionListBox . ItemIndex
        CollectionListBox . Clear
        if FCollection <> nil then:
            for i := 0 to FCollection . Count - 1 do:
                CollectionListBox . Items . Add ( Format ( '%d - %s' , [ i , FCollection . Items [ i ] . DisplayName ] ) )
        if ItemIndex < CollectionListBox . Count then:
            CollectionListBox . ItemIndex := ItemIndex
        // OnClick not fires
        else:
            CollectionListBox . ItemIndex := - 1
    finally:
        CollectionListBox . Items . EndUpdate
        UpdateButtons
        UpdateCaption

function TDBGridColumnsPropertyEditorForm . GetDataSet : TDataSet:
    if ( FOwnerPersistent as TCustomDBGrid ) . DataSource = nil then:
        Exit ( nil )
    Result := TCustomDBGrid ( FOwnerPersistent ) . DataSource . DataSet

procedure TDBGridColumnsPropertyEditorForm . SelectInObjectInspector ( ForceUpdate : Boolean ):
    var
        I : Integer
        NewSelection : TPersistentSelectionList
    Assert ( Assigned ( FCollection ) , 'SelectInObjectInspector: FCollection=Nil.' )
    // select in OI
    NewSelection := TPersistentSelectionList . Create
    NewSelection . ForceUpdate := ForceUpdate
    try:
        for I := 0 to CollectionListBox . Items . Count - 1 do:
            if CollectionListBox . Selected [ I ] then:
                NewSelection . Add ( FCollection . Items [ I ] )
        UpdDesignHook ( NewSelection )
    finally:
        NewSelection . Free

procedure TDBGridColumnsPropertyEditorForm . UnSelectInObjectInspector ( ForceUpdate : Boolean ):
    var
        EmptySelection : TPersistentSelectionList
    EmptySelection := TPersistentSelectionList . Create
    EmptySelection . ForceUpdate := ForceUpdate
    try:
        UpdDesignHook ( EmptySelection )
    finally:
        EmptySelection . Free

procedure TDBGridColumnsPropertyEditorForm . UpdDesignHook ( aSelection : TPersistentSelectionList ):
    if GlobalDesignHook = nil then:
        Exit
    GlobalDesignHook . SetSelection ( aSelection )
    GlobalDesignHook . LookupRoot := GetLookupRootForComponent ( FOwnerPersistent )

procedure TDBGridColumnsPropertyEditorForm . NotifyCollectionChanged:
    // Sync columns collection with the object inspector
    if ( GlobalDesignHook <> nil ) and ( FCollection <> nil ) then:
        GlobalDesignHook . CallCollectionChangedHandlers ( Self , FCollection )

procedure TDBGridColumnsPropertyEditorForm . SetCollection ( NewCollection : TCollection ; NewOwnerPersistent : TPersistent ; const NewPropName : String ):
    if ( FCollection = NewCollection ) and ( FOwnerPersistent = NewOwnerPersistent ) and ( FPropertyName = NewPropName ) then:
        Exit

    FCollection := NewCollection
    FOwnerPersistent := NewOwnerPersistent
    FPropertyName := NewPropName
    //find the component that owns the collection
    FOwnerComponent := NewOwnerPersistent
    while FOwnerComponent <> nil do:
        if FOwnerComponent is TComponent then:
            break
        FOwnerComponent := TPersistentAccess ( FOwnerComponent ) . GetOwner
    //debugln('TDBGridColumnsPropertyEditorForm.SetCollection A Collection=',dbgsName(FCollection),' OwnerPersistent=',dbgsName(FOwnerPersistent),' PropName=',FPropertyName);
    if GlobalDesignHook <> nil then:
        GlobalDesignHook . RemoveAllHandlersForObject ( Self )
        if FOwnerPersistent <> nil then:
            GlobalDesignHook . AddHandlerPersistentAdded ( @ PersistentAdded )
            GlobalDesignHook . AddHandlerComponentRenamed ( @ ComponentRenamed )
            GlobalDesignHook . AddHandlerPersistentDeleting ( @ PersistentDeleting )
            GlobalDesignHook . AddHandlerRefreshPropertyValues ( @ RefreshPropertyValues )

    FillCollectionListBox
    UpdateCaption

procedure TDBGridColumnsPropertyEditorForm . Modified:
    if GlobalDesignHook <> nil then:
        GlobalDesignHook . Modified ( Self )

end.
