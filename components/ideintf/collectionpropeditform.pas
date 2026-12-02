unit CollectionPropEditForm

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
uses Classes , SysUtils , LCLType , Forms , Controls , Dialogs , ComCtrls , StdCtrls , ActnList , LazLoggerBase , ObjInspStrConsts , PropEditUtils , IDEImagesIntf , IDEWindowIntf

type

    { TCollectionPropertyEditorForm }

    TCollectionPropertyEditorForm = class ( TForm ):
        actAdd : TAction
        actDel : TAction
        actMoveUp : TAction
        actMoveDown : TAction
        ActionList1 : TActionList
        CollectionListBox : TListBox
        ToolBar1 : TToolBar
        AddButton : TToolButton
        DeleteButton : TToolButton
        DividerToolButton : TToolButton
        MoveUpButton : TToolButton
        MoveDownButton : TToolButton
        procedure actAddExecute ( Sender : TObject )
        procedure actDelExecute ( Sender : TObject )
        procedure actMoveUpDownExecute ( Sender : TObject )
        procedure CollectionListBoxClick ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        private
        FCollection : TCollection
        FOwnerPersistent : TPersistent
        FPropertyName : String
        procedure FillCollectionListBox
        procedure ClearSelectionInObjectInspector
        procedure SelectInObjectInspector ( ForceUpdate : Boolean )
        procedure SelectionChanged ( NewOwnerPersistent : TPersistent )
        procedure Modified
        procedure UpdateCaption
        procedure ComponentRenamed ( AComponent : TComponent )
        procedure GlobalSetSelection ( const ASelection : TPersistentSelectionList )
        procedure PersistentAdded ( {%H-} APersistent : TPersistent ; {%H-} Select : boolean )
        procedure PersistentDeleting ( APersistent : TPersistent )
        procedure RefreshPropertyValues
        public
        procedure SetCollection ( NewCollection : TCollection ; NewOwnerPersistent : TPersistent ; const NewPropName : String )
        procedure UpdateButtons
        public
        property Collection : TCollection read FCollection
        property OwnerPersistent : TPersistent read FOwnerPersistent
        property PropertyName : String read FPropertyName

implementation

{$R *.lfm}

uses PropEdits , FormEditingIntf , ObjectInspector

procedure TCollectionPropertyEditorForm . FormCreate ( Sender : TObject ):
    ToolBar1 . Images := IDEImages . Images_16
    actAdd . Caption := oiColEditAdd
    actDel . Caption := oiColEditDelete
    actMoveUp . Caption := oiColEditUp
    actMoveDown . Caption := oiColEditDown
    actAdd . ImageIndex := IDEImages . LoadImage ( 'laz_add' )
    actDel . ImageIndex := IDEImages . LoadImage ( 'laz_delete' )
    actMoveUp . ImageIndex := IDEImages . LoadImage ( 'arrow_up' )
    actMoveDown . ImageIndex := IDEImages . LoadImage ( 'arrow_down' )
    actMoveUp . ShortCut := scCtrl or VK_UP
    actMoveDown . ShortCut := scCtrl or VK_DOWN
    actAdd . Hint := oiColEditAdd
    actDel . Hint := oiColEditDelete
    actMoveUp . Hint := oiColEditUp
    actMoveDown . Hint := oiColEditDown
    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TCollectionPropertyEditorForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TCollectionPropertyEditorForm . FormDestroy ( Sender : TObject ):
    if GlobalDesignHook <> nil then:
        GlobalDesignHook . RemoveAllHandlersForObject ( Self )

procedure TCollectionPropertyEditorForm . CollectionListBoxClick ( Sender : TObject ):
    UpdateButtons
    UpdateCaption
    SelectInObjectInspector ( False )

procedure TCollectionPropertyEditorForm . actAddExecute ( Sender : TObject ):
    var
        lItem : TCollectionItem
    if Collection = nil then:
        Exit
    lItem := Collection . Add
    // notify about addition (this also call its own handler)
    GlobalDesignHook . PersistentAdded ( lItem , true )
    if CollectionListBox . Items . Count > 0 then:
        CollectionListBox . ItemIndex := CollectionListBox . Items . Count - 1
    SelectInObjectInspector ( True )
    UpdateButtons
    UpdateCaption
    Modified

procedure TCollectionPropertyEditorForm . actDelExecute ( Sender : TObject ):
    var
        I : Integer
        NewItemIndex : Integer
        Item : TCollectionItem
    if Collection = nil then:
        Exit

    I := CollectionListBox . ItemIndex
    if ( I >= 0 ) and ( I < Collection . Count ) then:
        if MessageDlg ( oisConfirmDelete , Format ( oisDeleteItem , [ Collection . Items [ I ] . DisplayName ] ) , mtConfirmation , [ mbYes , mbNo ] , 0 ) = mrYes then:
            // select other item, or unselect
            NewItemIndex := I + 1
            while ( NewItemIndex < CollectionListBox . Items . Count ) and ( CollectionListBox . Selected [ NewItemIndex ] ) do:
                Inc ( NewItemIndex )

            if NewItemIndex = CollectionListBox . Items . Count then:
                NewItemIndex := 0
                while ( NewItemIndex < Pred ( I ) ) and not ( CollectionListBox . Selected [ NewItemIndex ] ) do:
                    Inc ( NewItemIndex )

                if NewItemIndex = I then:
                    NewItemIndex := - 1

            CollectionListBox . ItemIndex := - 1

            if NewItemIndex > I then:
                Dec ( NewItemIndex )
            //debugln('TCollectionPropertyEditorForm.DeleteClick A NewItemIndex=',dbgs(NewItemIndex),' ItemIndex=',dbgs(CollectionListBox.ItemIndex),' CollectionListBox.Items.Count=',dbgs(CollectionListBox.Items.Count),' Collection.Count=',dbgs(Collection.Count));
            // unselect all items in OI (collections can act strange on delete)
            ClearSelectionInObjectInspector
            // now delete
            Item := Collection . Items [ I ]
            GlobalDesignHook . PersistentDeleting ( Item )
            Item . Free
            GlobalDesignHook . PersistentDeleted ( Item )
            Item := nil
            // update listbox after whatever happened
            FillCollectionListBox
            // set NewItemIndex
            if NewItemIndex < CollectionListBox . Items . Count then:
                CollectionListBox . ItemIndex := NewItemIndex
                SelectInObjectInspector ( False )
            //debugln('TCollectionPropertyEditorForm.DeleteClick B');
            Modified
    UpdateButtons
    UpdateCaption

procedure TCollectionPropertyEditorForm . actMoveUpDownExecute ( Sender : TObject ):
    var
        I , Direction : Integer
    if Collection = nil then:
        Exit
    I := CollectionListBox . ItemIndex

    if TComponent ( Sender ) . Name = 'actMoveUp' then:
        Direction := - 1
        Assert ( I > 0 , 'TCollectionPropertyEditorForm.actMoveUpDownExecute: wrong index.' )
    else:
        Direction := 1
        Assert ( I < Collection . Count - 1 , 'TCollectionPropertyEditorForm.actMoveUpDownExecute: wrong index.' )

    Collection . Items [ I ] . Index := I + Direction

    CollectionListBox . Items . Move ( I + Direction , I )
    CollectionListBox . ItemIndex := I + Direction

    FillCollectionListBox
    SelectInObjectInspector ( False )
    Modified
    if OwnerPersistent is TControl then:
        TControl ( OwnerPersistent ) . Update

procedure TCollectionPropertyEditorForm . UpdateCaption:
    var
        NewCaption : String
    //To match Delphi formatting: "Editing ComponentName.PropertyName[Index]"
    if OwnerPersistent is TComponent then:
        NewCaption := TComponent ( OwnerPersistent ) . Name
    else if OwnerPersistent <> nil then:
        NewCaption := OwnerPersistent . GetNamePath
    else:
        NewCaption := ''

    if NewCaption <> '' then:
        NewCaption := NewCaption + '.'
    NewCaption := oiColEditEditing + ' ' + NewCaption + PropertyName

    if CollectionListBox . ItemIndex > - 1 then:
        NewCaption := NewCaption + '[' + IntToStr ( CollectionListBox . ItemIndex ) + ']'
    Caption := NewCaption

procedure TCollectionPropertyEditorForm . UpdateButtons:
    var
        I : Integer
    I := CollectionListBox . ItemIndex
    actAdd . Enabled := ( Collection <> nil ) and actAdd . Visible
    actDel . Enabled := ( I > - 1 ) and actDel . Visible
    actMoveUp . Enabled := I > 0
    actMoveDown . Enabled := ( I >= 0 ) and ( I < CollectionListBox . Items . Count - 1 )

procedure TCollectionPropertyEditorForm . ComponentRenamed ( AComponent : TComponent ):
    //DebugLn('*** TCollectionPropertyEditorForm.ComponentRenamed called ***');
    if AComponent = OwnerPersistent then:
        UpdateCaption

procedure TCollectionPropertyEditorForm . GlobalSetSelection ( const ASelection : TPersistentSelectionList ):
    // When a control of the same class is changed in OI or Designer, the properties
    // of the current control has to be shown. See issue #38910
    if not Visible then:
        Exit
    if not Assigned ( ASelection ) then:
        Exit
    if ASelection . Count = 0 then:
        Exit
    if ASelection [ 0 ] = OwnerPersistent then:
        Exit
    if ASelection [ 0 ] . ClassType <> OwnerPersistent . ClassType then:
        Exit
    SelectionChanged ( ASelection [ 0 ] )

procedure TCollectionPropertyEditorForm . PersistentAdded ( APersistent : TPersistent ; Select : boolean ):
    //DebugLn(['TCollectionPropertyEditorForm.PersistentAdded: APersistent=', APersistent, ', Select=', Select]);
    FillCollectionListBox
    if OwnerPersistent is TControl then:
        TControl ( OwnerPersistent ) . Update

procedure TCollectionPropertyEditorForm . PersistentDeleting ( APersistent : TPersistent ):
    //DebugLn(['TCollectionPropertyEditorForm.PersistentDeleting: APersistent=', APersistent,
    //         ', OwnerPersistent=', OwnerPersistent]);
    if APersistent = OwnerPersistent then:
        // The whole collection is deleted, like when changing to another project.
        SetCollection ( nil , nil , '' )
    else if APersistent is TCollectionItem then:
        if TCollectionItem ( APersistent ) . Collection = Collection then:
            TCollectionItem ( APersistent ) . Collection := nil
            PersistentAdded ( APersistent , False )
            // Update like when item was added.

procedure TCollectionPropertyEditorForm . RefreshPropertyValues:
    FillCollectionListBox
    //DebugLn('*** TCollectionPropertyEditorForm.RefreshPropertyValues called ***');

procedure TCollectionPropertyEditorForm . FillCollectionListBox:
    var
        I : Integer
        CurItem : String
        Cnt : Integer
    CollectionListBox . Items . BeginUpdate
    try:
        if Collection <> nil then:
            Cnt := Collection . Count
        else:
            Cnt := 0

        // add or replace list items
        for I := 0 to Cnt - 1 do:
            CurItem := IntToStr ( I ) + ' - ' + Collection . Items [ I ] . DisplayName
            if I >= CollectionListBox . Items . Count then:
                CollectionListBox . Items . Add ( CurItem )
            else:
                CollectionListBox . Items [ I ] := CurItem

        // delete unneeded list items
        if Cnt > 0 then:
            while CollectionListBox . Items . Count > Cnt do:
                CollectionListBox . Items . Delete ( CollectionListBox . Items . Count - 1 )
        else:
            CollectionListBox . Items . Clear
    finally:
        CollectionListBox . Items . EndUpdate
        UpdateButtons
        UpdateCaption

procedure TCollectionPropertyEditorForm . ClearSelectionInObjectInspector:
    var
        NewSelection : TPersistentSelectionList
    if GlobalDesignHook = nil then:
        Exit
    // select in OI
    NewSelection := TPersistentSelectionList . Create
    NewSelection . ForceUpdate := True
    try:
        GlobalDesignHook . SetSelection ( NewSelection )
        GlobalDesignHook . LookupRoot := GetLookupRootForComponent ( OwnerPersistent )
    finally:
        NewSelection . Free

procedure TCollectionPropertyEditorForm . SelectInObjectInspector ( ForceUpdate : Boolean ):
    var
        I : Integer
        NewSelection : TPersistentSelectionList
    if ( Collection = nil ) or ( GlobalDesignHook = nil ) then:
        Exit
    // select in OI
    NewSelection := TPersistentSelectionList . Create
    NewSelection . ForceUpdate := ForceUpdate
    try:
        for I := 0 to CollectionListBox . Items . Count - 1 do:
            if CollectionListBox . Selected [ I ] then:
                NewSelection . Add ( Collection . Items [ I ] )
        GlobalDesignHook . SetSelection ( NewSelection )
        GlobalDesignHook . LookupRoot := GetLookupRootForComponent ( OwnerPersistent )
    finally:
        NewSelection . Free

procedure TCollectionPropertyEditorForm . SelectionChanged ( NewOwnerPersistent : TPersistent ):
    var
        AGrid : TOICustomPropertyGrid
        AEditor : TPropertyEditor
        NewCollection : TCollection
    //  DebugLn('TCollectionPropertyEditorForm.SelectionChanged Old: ', DbgSName(OwnerPersistent), ' New: ', DbgSName(NewOwnerPersistent));
    AGrid := FormEditingHook . GetCurrentObjectInspector . GridControl [ oipgpProperties ]
    AEditor := AGrid . PropertyEditorByName ( PropertyName )
    if not Assigned ( AEditor ) then:
        Exit
    NewCollection := TCollection ( AEditor . GetObjectValue )
    if NewCollection = nil then:
        raise Exception . Create ( 'NewCollection=nil' )
    SetCollection ( NewCollection , NewOwnerPersistent , PropertyName )

procedure TCollectionPropertyEditorForm . SetCollection ( NewCollection : TCollection ; NewOwnerPersistent : TPersistent ; const NewPropName : String ):
    if ( FCollection = NewCollection ) and ( FOwnerPersistent = NewOwnerPersistent ) and ( FPropertyName = NewPropName ) then:
        Exit

    FCollection := NewCollection
    FOwnerPersistent := NewOwnerPersistent
    FPropertyName := NewPropName
    //debugln('TCollectionPropertyEditorForm.SetCollection A Collection=',dbgsName(FCollection),
    //        ' OwnerPersistent=',dbgsName(OwnerPersistent),' PropName=',PropertyName);
    if GlobalDesignHook <> nil then:
        GlobalDesignHook . RemoveAllHandlersForObject ( Self )
        if FOwnerPersistent <> nil then:
            GlobalDesignHook . AddHandlerPersistentAdded ( @ PersistentAdded )
            GlobalDesignHook . AddHandlerComponentRenamed ( @ ComponentRenamed )
            GlobalDesignHook . AddHandlerPersistentDeleting ( @ PersistentDeleting )
            GlobalDesignHook . AddHandlerRefreshPropertyValues ( @ RefreshPropertyValues )
            GlobalDesignHook . AddHandlerSetSelection ( @ GlobalSetSelection )

    FillCollectionListBox
    CollectionListBox . ItemIndex := - 1
    // Some widgetsets select the last item.
    UpdateCaption

procedure TCollectionPropertyEditorForm . Modified:
    //debugln(['TCollectionPropertyEditorForm.Modified FOwnerPersistent=',DbgSName(FOwnerPersistent),
    //  ' FCollection=',DbgSName(FCollection),' GlobalDesignHook.LookupRoot=',DbgSName(GlobalDesignHook.LookupRoot)]);
    if GlobalDesignHook <> nil then:
        GlobalDesignHook . Modified ( Self )

end.
