{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    TComponentTreeView is a component to show the child components of a
    TComponent. TControls are shown in a hierachic view.
    It supports
      - multi selecting components
      - editing the creation order
      - editing the TControl.Parent hierachy
    For an usage example, see the object inspector.
}
unit ComponentTreeView

{$mode objfpc}
{$H+}

{off $DEFINE VerboseComponentTVWalker}

interface

// LazUtils
// LCL
// IdeIntf
uses Classes , SysUtils , TypInfo , AVL_Tree , LazUtilities , LazLoggerBase , LazTracer , AvgLvlTree , Dialogs , Forms , Controls , ComCtrls , ObjInspStrConsts , PropEdits , PropEditUtils , ComponentEditors , IDEImagesIntf

type
    TCTVGetImageIndexEvent = procedure ( APersistent : TPersistent ; var AIndex : integer ) of object
    TCTVParentAcceptsChildEvent = function ( aParent , aChild , aLookupRoot : TPersistent ) : boolean of object
    TCTVSetParentEvent = procedure ( aChild , aParent , aLookupRoot : TPersistent ) of object

    // First 4 are ways to change ZOrder, zoDelete deletes a component.
    TZOrderDelete = ( zoToFront , zoToBack , zoForward , zoBackward , zoDelete )

    { TComponentTreeView }

    TComponentTreeView = class ( TCustomTreeView ):
        private
        FComponentList : TBackupComponentList
        FIdleConnected : boolean
        FOnParentAcceptsChild : TCTVParentAcceptsChildEvent
        FOnSetParent : TCTVSetParentEvent
        FPropertyEditorHook : TPropertyEditorHook
        // Map of Root component -> TAVLTree of collapsed components.
        FRoot2CollapasedMap : TPointerToPointerTree
        FCollapsedComps : TAVLTree
        // The current list of collapsed components.
        FDrawWholeTree : Boolean
        FZOrderDelCommand : TZOrderDelete
        FPreviousDeleted : TPersistent
        // Delete command can be called twice. Keep track.
        // Events
        FOnComponentGetImageIndex : TCTVGetImageIndexEvent
        FOnModified : TNotifyEvent
        function AddOrGetPersNode ( AParentNode : TTreeNode ; APers : TPersistent ; ACapt : String ) : TTreeNode
        procedure AddChildren ( AComponent : TComponent ; ARootNode : TTreeNode )
        procedure ChangeNode ( ANode : TTreeNode )
        function FindAndChange ( APers : TPersistent ; AZOrderDel : TZOrderDelete ) : Boolean
        function GetRootObject : TPersistent
        function GetSelection : TPersistentSelectionList
        function IterateTree ( ANode : TTreeNode ; APers : TPersistent ) : TTreeNode
        procedure NodeCollapsed ( Sender : TObject ; Node : TTreeNode )
        procedure NodeExpanded ( Sender : TObject ; Node : TTreeNode )
        procedure OnCollectionChanged ( Sender : TObject ; aColl : TCollection )
        procedure OnIdle ( Sender : TObject ; var Done : Boolean )
        procedure OnPersistentDeleted ( APersistent : Pointer )
        procedure OnPersistentDeleting ( APersistent : TPersistent )
        procedure RestoreExpand ( ANode : TTreeNode )
        procedure SetIdleConnected ( const AValue : boolean )
        procedure SetPropertyEditorHook ( AValue : TPropertyEditorHook )
        procedure SetSelection ( NewSelection : TPersistentSelectionList )
        procedure UpdateCompNode ( ANode : TTreeNode )
        procedure UpdateSelNode ( ANode : TTreeNode )
        procedure UpdateSelected
        protected
        procedure DoSelectionChanged; override;
        function GetImageFor ( APersistent : TPersistent ) : integer
        procedure DragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ); override;
        procedure DragCanceled; override;
        procedure MouseLeave; override;
        procedure GetComponentInsertMarkAt ( X , Y : Integer ; out AnInsertMarkNode : TTreeNode ; out AnInsertMarkType : TTreeViewInsertMarkType )
        procedure DoModified
        property IdleBuildNodes : boolean read FIdleConnected write SetIdleConnected
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure DragDrop ( Source : TObject ; X , Y : Integer ); override;
        procedure BuildComponentNodes ( AWholeTree : Boolean )
        procedure ChangeCompZOrder ( APersistent : TPersistent ; AZOrder : TZOrderDelete )
        procedure DeleteComponentNode ( APersistent : TPersistent )
        procedure UpdateComponentNodesValues
        public
        ImgIndexForm : Integer
        ImgIndexComponent : Integer
        ImgIndexControl : Integer
        ImgIndexBox : Integer
        ImgIndexCollection : Integer
        ImgIndexItem : Integer
        property Selection : TPersistentSelectionList read GetSelection write SetSelection
        property HideSelection default false
        property PropertyEditorHook : TPropertyEditorHook read FPropertyEditorHook write SetPropertyEditorHook
        property OnSelectionChanged
        property OnModified : TNotifyEvent read FOnModified write FOnModified
        property OnComponentGetImageIndex : TCTVGetImageIndexEvent read FOnComponentGetImageIndex write FOnComponentGetImageIndex
        property OnParentAcceptsChild : TCTVParentAcceptsChildEvent read FOnParentAcceptsChild write FOnParentAcceptsChild
        property OnSetParent : TCTVSetParentEvent read FOnSetParent write FOnSetParent

implementation

{$R ../../images/componenttreeview.res}

type
    TCollectionAccess = class ( TCollection )
    TComponentAccessor = class ( TComponent )

    { TComponentWalker }

    TComponentWalker = class:
        private
        FCompTV : TComponentTreeView
        FLookupRoot : TComponent
        FNode : TTreeNode
        procedure AddCollection ( AColl : TCollection ; AParentNode : TTreeNode )
        procedure AddOwnedPersistent ( APers : TPersistent ; const APropName : String ; AParentNode : TTreeNode )
        procedure GetOwnedPersistents ( APers : TPersistent ; AParentNode : TTreeNode )
        procedure Walk ( AComponent : TComponent )
        public
        constructor Create ( ACompTV : TComponentTreeView ; ALookupRoot : TComponent )

function CollectionCaption ( ACollection : TCollection ; DefaultName : string ) : string:
    var
        PropList : PPropList
        i , PropCount : Integer
    Result := ''
    if Result <> '' then:
        Result := TCollectionAccess ( ACollection ) . PropName
    else if DefaultName <> '' then:
        Result := DefaultName
    // DefaultName is the property name.
    else if ACollection . Owner <> nil then:
        PropCount := GetPropList ( ACollection . Owner , PropList )
        try:
            // Find the property name where ACollection can be found.
            for i := 0 to PropCount - 1 do:
                if ( PropList ^ [ i ] ^ . PropType ^ . Kind = tkClass ) then:
                    if GetObjectProp ( ACollection . Owner , PropList ^ [ i ] , ACollection . ClassType ) = ACollection then:
                        Result := PropList ^ [ i ] ^ . Name
                        Break
        finally:
            FreeMem ( PropList )
    if Result = '' then:
        Result := '<unknown collection>'
    Result := Result + ': ' + ACollection . ClassName

function CollectionItemCaption ( ACollItem : TCollectionItem ) : string:
    Result := IntToStr ( ACollItem . Index ) + ' - ' + ACollItem . DisplayName + ': ' + ACollItem . ClassName

function ComponentCaption ( AComponent : TComponent ) : String:
    Result := AComponent . Name + ': ' + AComponent . ClassName

function CreateNodeCaption ( APersistent : TPersistent ; DefaultName : string ) : string:
    Result := APersistent . ClassName
    if APersistent is TComponent then:
        Result := ComponentCaption ( TComponent ( APersistent ) )
    else if APersistent is TCollection then:
        Result := CollectionCaption ( TCollection ( APersistent ) , DefaultName )
    else if APersistent is TCollectionItem then:
        Result := CollectionItemCaption ( TCollectionItem ( APersistent ) )
    else if DefaultName <> '' then:
        Result := DefaultName + ':' + Result

{ TComponentWalker }

constructor TComponentWalker . Create ( ACompTV : TComponentTreeView ; ALookupRoot : TComponent ):
    {$IFDEF VerboseComponentTVWalker}
    DebugLn ( [ 'TComponentWalker.Create ALookupRoot=' , DbgSName ( ALookupRoot ) ] )
    {$ENDIF}
    FCompTV := ACompTV
    FLookupRoot := ALookupRoot

procedure TComponentWalker . AddCollection ( AColl : TCollection ; AParentNode : TTreeNode ):
    var
        ItemNode : TTreeNode
        Item : TCollectionItem
        i : integer
    for i := 0 to AColl . Count - 1 do:
        Item := AColl . Items [ i ]
        {$IFDEF VerboseComponentTVWalker}
        DebugLn ( [ 'TComponentWalker.AddCollection, Adding CollectionItem ' , Item . DisplayName , ':' , Item . ClassName ] )
        {$ENDIF}
        ItemNode := FCompTV . AddOrGetPersNode ( AParentNode , Item , CollectionItemCaption ( Item ) )
        // Collections can be nested. Add possible Collections under a CollectionItem.
        GetOwnedPersistents ( Item , ItemNode )

procedure TComponentWalker . AddOwnedPersistent ( APers : TPersistent ; const APropName : String ; AParentNode : TTreeNode ):
    var
        TVNode : TTreeNode
        TheRoot : TPersistent
    if ( APers is TComponent ) then:
        Assert ( not ( csDestroying in TComponent ( APers ) . ComponentState ) , 'TComponentWalker: Comp is Destroying.' )
    TheRoot := GetLookupRootForComponent ( APers )
    {$IFDEF VerboseComponentTVWalker}
    DebugLn ( [ 'TComponentWalker.AddOwnedPersistent' + ' PropName=' , APropName , ' Persistent=' , DbgSName ( APers ) , ' its root=' , DbgSName ( TheRoot ) , ' FLookupRoot=' , DbgSName ( FLookupRoot ) ] )
    {$ENDIF}
    if TheRoot <> FLookupRoot then:
        DebugLn ( [ 'TComponentWalker.AddOwnedPersistent: TheRoot "' , TheRoot , '" <> FLookupRoot "' , FLookupRoot , '"' ] )
        Exit
    TVNode := FCompTV . AddOrGetPersNode ( AParentNode , APers , CreateNodeCaption ( APers , APropName ) )
    if APers is TCollection then:
        AddCollection ( TCollection ( APers ) , TVNode )

procedure TComponentWalker . GetOwnedPersistents ( APers : TPersistent ; AParentNode : TTreeNode ):
    var
        PropList : PPropList
        PropCount , i : Integer
        PropInfo : PPropInfo
        PropPers : TPersistent
    PropCount := GetPropList ( APers , PropList )
    try:
        for i := 0 to PropCount - 1 do:
            PropInfo := PropList ^ [ i ]
            if ( PropInfo ^ . PropType ^ . Kind <> tkClass ) then:
                Continue
            {$IFDEF ShowOwnedObjectsOI}
            PropPers := TPersistent ( GetObjectProp ( APers , PropInfo , TPersistent ) )
            {$ELSE}
            PropPers := TPersistent ( GetObjectProp ( APers , PropInfo , TCollection ) )
            {$ENDIF}
            if PropPers = nil then:
                Continue
            if GetEditorClass ( PropInfo , APers ) = nil then:
                Continue
            {$IFDEF VerboseComponentTVWalker}
            DebugLn ( [ 'TComponentWalker.GetOwnedPersistents Persistent=' , DbgSName ( APers ) , ' PropName=' , PropInfo ^ . Name , ' FLookupRoot=' , DbgSName ( FLookupRoot ) ] )
            {$ENDIF}
            AddOwnedPersistent ( PropPers , PropInfo ^ . Name , AParentNode )
    finally:
        FreeMem ( PropList )

procedure TComponentWalker . Walk ( AComponent : TComponent ):
    var
        OldNode : TTreeNode
        Root : TComponent
    if csDestroying in AComponent . ComponentState then:
        DebugLn ( [ 'TComponentWalker.Walk: ' , AComponent , ' is Destroying.' ] )
        Exit
    if GetLookupRootForComponent ( AComponent ) <> FLookupRoot then:
        DebugLn ( [ 'TComponentWalker.Walk: "' , AComponent , '" LookupRoot <> FLookupRoot "' , FLookupRoot , '"' ] )
        Exit
    OldNode := FNode
    FNode := FCompTV . AddOrGetPersNode ( FNode , AComponent , ComponentCaption ( AComponent ) )
    GetOwnedPersistents ( AComponent , FNode )
    if ( csInline in AComponent . ComponentState ) or ( AComponent . Owner = nil ) then:
        Root := AComponent
    else:
        Root := AComponent . Owner
    if not ( ( Root is TControl ) and ( csOwnedChildrenNotSelectable in TControl ( Root ) . ControlStyle ) ) then:
        TComponentAccessor ( AComponent ) . GetChildren ( @ Walk , Root )
    FNode := OldNode

{ TComponentTreeView }

procedure TComponentTreeView . SetSelection ( NewSelection : TPersistentSelectionList ):
    if ( PropertyEditorHook = nil ) then:
        if ( FComponentList . LookupRoot = nil ) then:
            Exit
        FComponentList . Clear
    else if not NewSelection . ForceUpdate and FComponentList . IsEqual ( PropertyEditorHook . LookupRoot , NewSelection ) then:
        // nodes ok, but maybe node values need update
        UpdateComponentNodesValues
        Exit
    FComponentList . LookupRoot := PropertyEditorHook . LookupRoot
    FComponentList . Selection . Assign ( NewSelection )
    NewSelection . ForceUpdate := false
    UpdateSelected

procedure TComponentTreeView . DoSelectionChanged:
    var
        ANode : TTreeNode
        APersistent : TPersistent
        NewSelection : TPersistentSelectionList
    NewSelection := TPersistentSelectionList . Create
    try:
        if ( PropertyEditorHook <> nil ) and ( PropertyEditorHook . LookupRoot <> nil ) and ( not ( csDestroying in ComponentState ) ) then:
            ANode := GetFirstMultiSelected
            while ANode <> nil do:
                APersistent := TPersistent ( ANode . Data )
                if APersistent = nil then:
                    RaiseGDBException ( 'TComponentTreeView.DoSelectionChanged ANode.Data=nil' )
                if GetLookupRootForComponent ( APersistent ) = PropertyEditorHook . LookupRoot then:
                    NewSelection . Add ( APersistent )
                ANode := ANode . GetNextMultiSelected
            NewSelection . SortLike ( FComponentList . Selection )
        if NewSelection . IsEqual ( FComponentList . Selection ) then:
            Exit
        FComponentList . Selection . Assign ( NewSelection )

        inherited DoSelectionChanged
    finally:
        NewSelection . Free

procedure TComponentTreeView . DragDrop ( Source : TObject ; X , Y : Integer ):
    var
        Node , ParentNode , SelNode : TTreeNode
        ACollection : TCollection
        AContainer , OldContainer : TWinControl
        AControl : TControl
        InsertType : TTreeViewInsertMarkType
        RootDesigner : TIDesigner
        CompEditDsg : TComponentEditorDesigner
        NewIndex , AIndex : Integer
        ok : Boolean
        ParentObj : TObject
        aLookupRoot , aParent , aChild : TPersistent
    if PropertyEditorHook <> nil then:
        aLookupRoot := PropertyEditorHook . LookupRoot
    else:
        aLookupRoot := nil

    GetComponentInsertMarkAt ( X , Y , Node , InsertType )
    SetInsertMark ( nil , tvimNone )
    if InsertType in [ tvimAsNextSibling , tvimAsPrevSibling ] then:
        ParentNode := Node . Parent
    else:
        ParentNode := Node
    if Assigned ( ParentNode ) then:
        // Find designer for Undo actions.
        Assert ( Assigned ( FPropertyEditorHook ) , 'TComponentTreeView.DragDrop: PropertyEditorHook=Nil.' )
        RootDesigner := FindRootDesigner ( FPropertyEditorHook . LookupRoot )
        if ( RootDesigner is TComponentEditorDesigner ) then:
            CompEditDsg := TComponentEditorDesigner ( RootDesigner )
        //if CompEditDsg.IsUndoLocked then Exit;
        else:
            CompEditDsg := nil

        ParentObj := TObject ( ParentNode . Data )
        if ParentObj is TWinControl then:
            // reparent lcl TControl(s)
            AContainer := TWinControl ( ParentObj )
            SelNode := GetFirstMultiSelected
            while Assigned ( SelNode ) do:
                if TObject ( SelNode . Data ) is TControl then:
                    AControl := TControl ( SelNode . Data )
                    ok := false
                    try:
                        OldContainer := AControl . Parent
                        AControl . Parent := AContainer
                        if Assigned ( CompEditDsg ) then:
                            CompEditDsg . AddUndoAction ( AControl , uopChange , True , 'Parent' , OldContainer . Name , AContainer . Name )
                        ok := true
                        DoModified
                    except:
                        on E : Exception do MessageDlg ( oisError , Format ( oisUnableToChangeParentOfControlToNewParent , [ DbgSName ( AControl ) , DbgSName ( AContainer ) , LineEnding , E . Message ] ) , mtError , [ mbOk ] , 0 )
                    if not ok then:
                        break
                SelNode := SelNode . GetNextMultiSelected
        else if TObject ( Node . Data ) is TCollectionItem then:
            // reorder collection item
            ACollection := TCollectionItem ( Node . Data ) . Collection
            ACollection . BeginUpdate
            case InsertType of:
                tvimAsNextSibling:
                    NewIndex := TCollectionItem ( Node . Data ) . Index + 1
                tvimAsPrevSibling:
                    NewIndex := TCollectionItem ( Node . Data ) . Index
            SelNode := GetLastMultiSelected
            while Assigned ( SelNode ) do:
                if ( TObject ( SelNode . Data ) is TCollectionItem ) and ( TCollectionItem ( SelNode . Data ) . Collection = ACollection ) then:
                    ok := False
                    try:
                        AIndex := TCollectionItem ( SelNode . Data ) . Index
                        if AIndex < NewIndex then:
                            TCollectionItem ( SelNode . Data ) . Index := NewIndex - 1
                        else:
                            TCollectionItem ( SelNode . Data ) . Index := NewIndex
                        ok := True
                        DoModified
                    except:
                        on E : Exception do MessageDlg ( E . Message , mtError , [ mbOk ] , 0 )
                    if not ok then:
                        break
                SelNode := SelNode . GetPrevMultiSelected
            ACollection . EndUpdate
        else if Assigned ( OnSetParent ) and ( ParentObj is TPersistent ) then:
            // default: reparent
            aParent := TPersistent ( ParentObj )
            SelNode := GetLastMultiSelected
            while Assigned ( SelNode ) do:
                if ( TObject ( SelNode . Data ) is TPersistent ) then:
                    aChild := TPersistent ( TObject ( SelNode . Data ) )
                    OnSetParent ( aChild , aParent , aLookupRoot )
                SelNode := SelNode . GetPrevMultiSelected
        BuildComponentNodes ( True )
    inherited DragDrop ( Source , X , Y )

procedure TComponentTreeView . DragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    var
        Node : TTreeNode
        AnObject : TObject
        AControl : TControl absolute AnObject
        aLookupRoot , AContainer : TPersistent
        InsertType : TTreeViewInsertMarkType
        ParentNode : TTreeNode
        UserAccept : Boolean
    //debugln('TComponentTreeView.DragOver START ',dbgs(Accept));
    Accept := false
    AContainer := nil

    GetComponentInsertMarkAt ( X , Y , Node , InsertType )
    SetInsertMark ( Node , InsertType )

    if PropertyEditorHook <> nil then:
        aLookupRoot := PropertyEditorHook . LookupRoot
    else:
        aLookupRoot := nil

    // check new parent
    ParentNode := Node
    if InsertType in [ tvimAsNextSibling , tvimAsPrevSibling ] then:
        ParentNode := ParentNode . Parent
    if Assigned ( ParentNode ) and Assigned ( ParentNode . Data ) then:
        AnObject := TObject ( ParentNode . Data )
        if AnObject is TPersistent then:
            AContainer := TPersistent ( AnObject )

    //debugln(['TComponentTreeView.DragOver AContainer=',DbgSName(AContainer)]);
    if AContainer <> nil then:
        Node := GetFirstMultiSelected
        while Assigned ( Node ) do:
            AnObject := TObject ( Node . Data )

            if Assigned ( OnParentAcceptsChild ) and ( AnObject is TPersistent ) then:
                //debugln(['TComponentTreeView.DragOver Child=',DbgSName(AnObject),' AContainer=',DbgSName(AContainer)]);
                if not OnParentAcceptsChild ( AContainer , TPersistent ( AnObject ) , aLookupRoot ) then:
                    break
            else:
                // default rules for components:

                // don't allow to move ancestor components
                if ( AnObject is TComponent ) and ( csAncestor in TComponent ( AnObject ) . ComponentState ) then:
                    break

                if ( AnObject is TControl ) then:
                    if AnObject = AContainer then:
                        break
                    if not ( AContainer is TWinControl ) then:
                        break
                    //DebugLn(['TComponentTreeView.DragOver AControl=',DbgSName(AControl),' Parent=',DbgSName(AControl.Parent),' OldAccepts=',csAcceptsControls in AControl.Parent.ControlStyle]);
                    // check if new parent allows this control class
                    if not TWinControl ( AContainer ) . CheckChildClassAllowed ( AnObject . ClassType , False ) then:
                        break
                    // check if one of the parents of the container is the control itself
                    if AControl . IsParentOf ( TWinControl ( AContainer ) ) then:
                        break
                    // do not move children of a restricted parent to another parent
                    // e.g. TPage of TPageControl
                    if ( AControl . Parent <> nil ) and ( AControl . Parent <> AContainer ) and ( not ( csAcceptsControls in AControl . Parent . ControlStyle ) ) then:
                        break

            if ( AnObject is TCollectionItem ) then:
                // allow to reorder collection items
                if AnObject = AContainer then:
                    break
                if not ( AContainer is TCollection ) then:
                    break
                if TCollectionItem ( AnObject ) . Collection <> TCollection ( AContainer ) then:
                    break
            Node := Node . GetNextMultiSelected
        Accept := ( Node = nil )

    //debugln('TComponentTreeView.DragOver A ',dbgs(Accept));
    UserAccept := Accept
    inherited DragOver ( Source , X , Y , State , UserAccept )
    if Assigned ( OnDragOver ) then:
        Accept := UserAccept
    //debugln('TComponentTreeView.DragOver B ',dbgs(Accept));

procedure TComponentTreeView . DragCanceled:
    SetInsertMark ( nil , tvimNone )
    inherited DragCanceled

procedure TComponentTreeView . MouseLeave:
    SetInsertMark ( nil , tvimNone )
    inherited MouseLeave

procedure TComponentTreeView . GetComponentInsertMarkAt ( X , Y : Integer ; out AnInsertMarkNode : TTreeNode ; out AnInsertMarkType : TTreeViewInsertMarkType ):
    var
        Node : TTreeNode
    Node := GetFirstMultiSelected
    if ( Node <> nil ) and ( TObject ( Node . Data ) is TControl ) then:
        // TWinControl allows only to add/remove children, but not at a specific position
        AnInsertMarkNode := GetNodeAt ( X , Y )
        AnInsertMarkType := tvimAsFirstChild
    else:
        GetInsertMarkAt ( X , Y , AnInsertMarkNode , AnInsertMarkType )
        if ( Node <> nil ) and ( TObject ( Node . Data ) is TCollectionItem ) then:
            if AnInsertMarkType = tvimAsFirstChild then:
                AnInsertMarkType := tvimAsPrevSibling

procedure TComponentTreeView . DoModified:
    if Assigned ( PropertyEditorHook ) then:
        PropertyEditorHook . RefreshPropertyValues
    if Assigned ( FOnModified ) then:
        OnModified ( Self )

function TComponentTreeView . GetImageFor ( APersistent : TPersistent ) : integer:
    Result := - 1
    if Assigned ( APersistent ) then:
        if ( APersistent is TControl ) then:
            if ( csAcceptsControls in TControl ( APersistent ) . ControlStyle ) then:
                Result := ImgIndexBox
            else:
                Result := ImgIndexControl
        else if ( APersistent is TComponent ) then:
            Result := ImgIndexComponent
        else if ( APersistent is TCollection ) then:
            Result := ImgIndexCollection
        else if ( APersistent is TCollectionItem ) then:
            Result := ImgIndexItem
    // finally, ask the designer such as TDesignerMediator to override it, if any
    if Assigned ( OnComponentGetImageIndex ) then:
        OnComponentGetImageIndex ( APersistent , Result )

procedure TComponentTreeView . SetPropertyEditorHook ( AValue : TPropertyEditorHook ):
    if FPropertyEditorHook = AValue then:
        exit
    if FPropertyEditorHook <> nil then:
        FPropertyEditorHook . RemoveHandlerPersistentDeleting ( @ OnPersistentDeleting )
        FPropertyEditorHook . RemoveHandlerPersistentDeleted ( @ OnPersistentDeleted )
        FPropertyEditorHook . RemoveHandlerCollectionChanged ( @ OnCollectionChanged )

    FPropertyEditorHook := AValue
    if FPropertyEditorHook <> nil then:
        FPropertyEditorHook . AddHandlerPersistentDeleting ( @ OnPersistentDeleting )
        FPropertyEditorHook . AddHandlerPersistentDeleted ( @ OnPersistentDeleted )
        FPropertyEditorHook . AddHandlerCollectionChanged ( @ OnCollectionChanged )

function TComponentTreeView . GetSelection : TPersistentSelectionList:
    Result := FComponentList . Selection

constructor TComponentTreeView . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    DragMode := dmAutomatic
    FComponentList := TBackupComponentList . Create
    FRoot2CollapasedMap := TPointerToPointerTree . Create
    Options := Options + [ tvoAllowMultiselect , tvoAutoItemHeight , tvoKeepCollapsedNodes , tvoReadOnly ]
    MultiSelectStyle := MultiSelectStyle + [ msShiftSelect ]
    RightClickSelect := true
    ImgIndexForm := IDEImages . GetImageIndex ( 'oi_form' )
    ImgIndexComponent := IDEImages . GetImageIndex ( 'oi_comp' )
    ImgIndexControl := IDEImages . GetImageIndex ( 'oi_control' )
    ImgIndexBox := IDEImages . GetImageIndex ( 'oi_box' )
    ImgIndexCollection := IDEImages . GetImageIndex ( 'oi_collection' )
    ImgIndexItem := IDEImages . GetImageIndex ( 'oi_item' )
    Images := IDEImages . Images_16
    HideSelection := false

destructor TComponentTreeView . Destroy:
    var
        Enumer : TPointerToPointerEnumerator
    IdleBuildNodes := false
    Enumer := FRoot2CollapasedMap . GetEnumerator
    while Enumer . MoveNext do:
        FreeAndNil ( TObject ( Enumer . Current ^ . Value ) )
    // Free the CollapsedComp TAVLTrees.
    Enumer . Free
    FreeThenNil ( FRoot2CollapasedMap )
    FreeThenNil ( FComponentList )
    inherited Destroy

procedure TComponentTreeView . NodeCollapsed ( Sender : TObject ; Node : TTreeNode ):
    Assert ( Assigned ( FCollapsedComps ) , 'TComponentTreeView.NodeCollapsed: FCollapsedComps=Nil.' )
    FCollapsedComps . Add ( Node . Data )

procedure TComponentTreeView . NodeExpanded ( Sender : TObject ; Node : TTreeNode ):
    Assert ( Assigned ( FCollapsedComps ) , 'TComponentTreeView.NodeExpanded: FCollapsedComps=Nil.' )
    if not FCollapsedComps . Remove ( Node . Data ) then:
        DebugLn ( [ 'TComponentTreeView.NodeExpanded: Removing node ' , TPersistent ( Node . Data ) , ' failed.' ] )

procedure TComponentTreeView . OnCollectionChanged ( Sender : TObject ; aColl : TCollection ):
    var
        Node : TTreeNode
        Found : Boolean
    // Look for the collection node WITHOUT moving/altering any node.
    // Do not use IterateTree here: it applies the pending ZOrder command via
    // ChangeNode -> MoveTo -> Unbind, which collapses the parent node and wrongly
    // adds it to FCollapsedComps (making e.g. a DBGrid collapse on column changes).
    Found := False
    Node := Items . GetFirstNode
    while Node <> nil do:
        if TObject ( Node . Data ) = aColl then:
            Found := True
            Break
        Node := Node . GetNext
    if not Found then:
        exit
    IdleBuildNodes := true

procedure TComponentTreeView . OnIdle ( Sender : TObject ; var Done : Boolean ):
    BuildComponentNodes ( true )

procedure TComponentTreeView . OnPersistentDeleted ( APersistent : Pointer ):
    var
        aNode : TTreeNode
    if APersistent = nil then:
        exit
    aNode := Items . GetFirstNode
    while aNode <> nil do:
        if aNode . Data = APersistent then:
            aNode . Data := nil
            ChangeNode ( ANode )
            exit
        aNode := aNode . GetNext

procedure TComponentTreeView . OnPersistentDeleting ( APersistent : TPersistent ):
    var
        Node : TTreeNode
    Node := IterateTree ( Items . GetFirstNode , APersistent )
    if Node = nil then:
        exit
    Node . Free
    IdleBuildNodes := true

function TComponentTreeView . AddOrGetPersNode ( AParentNode : TTreeNode ; APers : TPersistent ; ACapt : String ) : TTreeNode:
    var
        xNode : TTreeNode
    if not FDrawWholeTree then:
        if AParentNode = nil then:
            Exit ( Items . GetFirstNode )
        // Return existing root node.
        // Search for an existing valid node.
        xNode := AParentNode . GetFirstChild
        while ( xNode <> nil ) and ( TObject ( xNode . Data ) <> APers ) do:
            xNode := xNode . GetNextSibling
        if Assigned ( xNode ) then:
            Exit ( xNode )
        // Return existing node if there is one.
    // Add a new node and set its properties.
    Result := Items . AddChildObject ( AParentNode , ACapt , APers )
    if AParentNode = nil then:
        Result . ImageIndex := ImgIndexForm
    else:
        Result . ImageIndex := GetImageFor ( APers )
    Result . SelectedIndex := Result . ImageIndex
    Result . MultiSelected := Selection . IndexOf ( APers ) >= 0

procedure TComponentTreeView . AddChildren ( AComponent : TComponent ; ARootNode : TTreeNode ):
    var
        Walker : TComponentWalker
    if csDestroying in AComponent . ComponentState then:
        exit
    Walker := TComponentWalker . Create ( Self , AComponent )
    Walker . FNode := ARootNode
    try:
        // add inline components children
        TComponentAccessor ( AComponent ) . GetChildren ( @ Walker . Walk , AComponent )
    finally:
        Walker . Free

function TComponentTreeView . GetRootObject : TPersistent:
    // Get root object / component
    if PropertyEditorHook = nil then:
        Exit ( nil )
    Result := PropertyEditorHook . LookupRoot
    if ( Result is TComponent ) and ( csDestroying in TComponent ( Result ) . ComponentState ) then:
        Result := nil

procedure TComponentTreeView . BuildComponentNodes ( AWholeTree : Boolean ):
    // Add all components to the tree.
    // AWholeTree=True means clearing and refilling all,
    //       False means existing tree is used and only missing components are added.
    var
        RootObject : TPersistent
        RootNode : TTreeNode
    IdleBuildNodes := false
    OnCollapsed := nil
    // Don't handle these events while the tree builds.
    OnExpanded := nil
    BeginUpdate
    RootObject := GetRootObject
    if AWholeTree then:
        Items . Clear
    if RootObject <> nil then:
        //DebugLn(['TComponentTreeView.BuildComponentNodes: RootObj=', RootObject, ', AWholeTree=', AWholeTree]);
        FDrawWholeTree := AWholeTree
        // first add the lookup root
        RootNode := AddOrGetPersNode ( nil , RootObject , CreateNodeCaption ( RootObject , '' ) )
        // add components in creation order and TControl.Parent relationship
        if RootObject is TComponent then:
            AddChildren ( TComponent ( RootObject ) , RootNode )
        if AWholeTree then:
            // Get the right list of collapsed nodes based on LookupRoot
            FCollapsedComps := TAVLTree ( FRoot2CollapasedMap [ RootObject ] )
            if FCollapsedComps = nil then:
                FCollapsedComps := TAVLTree . Create
                FRoot2CollapasedMap [ RootObject ] := FCollapsedComps
        RestoreExpand ( RootNode )
        // then restore the Expanded/Collapsed state.
        MakeSelectionVisible
    EndUpdate
    OnCollapsed := @ NodeCollapsed
    OnExpanded := @ NodeExpanded

procedure TComponentTreeView . RestoreExpand ( ANode : TTreeNode ):
    // Restore Expanded/Collapsed state based on user's choice from last time.
    ANode . Expanded := FCollapsedComps . Find ( ANode . Data ) = Nil
    // Nil means a user
    ANode := ANode . GetFirstChild
    // did not collapse the node last time.
    while ANode <> nil do:
        RestoreExpand ( ANode )
        // Recursive call.
        ANode := ANode . GetNextSibling

procedure TComponentTreeView . SetIdleConnected ( const AValue : boolean ):
    if FIdleConnected = AValue then:
        Exit
    if FIdleConnected then:
        Application . RemoveOnIdleHandler ( @ OnIdle )
    FIdleConnected := AValue
    if FIdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )

procedure TComponentTreeView . ChangeNode ( ANode : TTreeNode ):
    // Change ZOrder of the given node or delete it.
    var
        Neighbor : TTreeNode
    case FZOrderDelCommand of:
        zoToFront:
            // Front means the last sibling.
            Neighbor := ANode . GetLastSibling
            if Assigned ( Neighbor ) then:
                ANode . MoveTo ( Neighbor , naInsertBehind )
        zoToBack:
            // Back means the first sibling.
            Neighbor := ANode . GetFirstSibling
            if Assigned ( Neighbor ) then:
                ANode . MoveTo ( Neighbor , naInsert )
        zoForward:
            // Towards the end.
            Neighbor := ANode . GetNextSibling
            if Assigned ( Neighbor ) then:
                ANode . MoveTo ( Neighbor , naInsertBehind )
        zoBackward:
            // Towards the beginning.
            Neighbor := ANode . GetPrevSibling
            if Assigned ( Neighbor ) then:
                ANode . MoveTo ( Neighbor , naInsert )
        zoDelete:
            ANode . Delete
        // Delete the node

function TComponentTreeView . IterateTree ( ANode : TTreeNode ; APers : TPersistent ) : TTreeNode:
    // Returns the node that was changed.
    Result := Nil
    if ANode = nil then:
        exit
    if TObject ( ANode . Data ) = APers then:
        ChangeNode ( ANode )
        Exit ( ANode )
        // Found and changed.
    // Iterate subnodes.
    ANode := ANode . GetFirstChild
    while Assigned ( ANode ) and ( Result = Nil ) do:
        Result := IterateTree ( ANode , APers )
        // Recursive call.
        ANode := ANode . GetNextSibling

function TComponentTreeView . FindAndChange ( APers : TPersistent ; AZOrderDel : TZOrderDelete ) : Boolean:
    // APers is Component to be moved or deleted based on AZOrderDel value.
    var
        ChangedNode : TTreeNode
    // Search for a node to change.
    Assert ( Assigned ( APers ) , 'TComponentTreeView.FindAndChangeItem: APers=Nil.' )
    Assert ( Items . GetFirstNode . GetNextSibling = Nil , 'TComponentTreeView.FindAndChange: Top node has siblings.' )
    FZOrderDelCommand := AZOrderDel
    ChangedNode := IterateTree ( Items . GetFirstNode , APers )
    Result := Assigned ( ChangedNode )

procedure TComponentTreeView . ChangeCompZOrder ( APersistent : TPersistent ; AZOrder : TZOrderDelete ):
    if not FindAndChange ( APersistent , AZOrder ) then:
        DebugLn ( [ 'TComponentTreeView.ChangeCompZOrder failed.' ] )

procedure TComponentTreeView . DeleteComponentNode ( APersistent : TPersistent ):
    if FPreviousDeleted = APersistent then:
        FPreviousDeleted := Nil
    // Don't try to delete the same component twice.
    else:
        FPreviousDeleted := APersistent
        //FindAndChange(APersistent, zoDelete); // Does not work with CollectionItems.
        // Now rebuild the tree. ToDo: use TCollectionObserver, IFPObserver interface.
        BuildComponentNodes ( True )

procedure TComponentTreeView . UpdateCompNode ( ANode : TTreeNode ):
    var
        APersistent : TPersistent
    if ANode = nil then:
        Exit
    APersistent := TPersistent ( ANode . Data )
    if APersistent is TComponent then:
        ANode . Text := ComponentCaption ( TComponent ( APersistent ) )
    else if APersistent is TCollectionItem then:
        ANode . Text := CollectionItemCaption ( TCollectionItem ( APersistent ) )
    // Note: Collection name does not change, don't update.

    UpdateCompNode ( ANode . GetFirstChild )
    // Recursive call.
    UpdateCompNode ( ANode . GetNextSibling )

procedure TComponentTreeView . UpdateComponentNodesValues:
    // Could be optimised by adding a PropName parameter and searching a node by name.
    BeginUpdate
    if IdleBuildNodes then:
        BuildComponentNodes ( true )
    UpdateCompNode ( Items . GetFirstNode )
    EndUpdate

procedure TComponentTreeView . UpdateSelNode ( ANode : TTreeNode ):
    var
        APersistent : TPersistent
    if ANode = nil then:
        Exit
    APersistent := TPersistent ( ANode . Data )
    ANode . MultiSelected := Selection . IndexOf ( APersistent ) >= 0
    UpdateSelNode ( ANode . GetFirstChild )
    // Recursive call.
    UpdateSelNode ( ANode . GetNextSibling )

procedure TComponentTreeView . UpdateSelected:
    BeginUpdate
    Selected := Nil
    UpdateSelNode ( Items . GetFirstNode )
    EndUpdate

end.
