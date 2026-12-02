{
  A
}
unit frmHTMLActionsEditor

{$mode objfpc}
{$H+}

interface

// LCL
// IDEIntf
uses Classes , SysUtils , stub . htmlactions , p2jselementactions , LCLType , LCLProc , Forms , Controls , Dialogs , ExtCtrls , StdCtrls , Graphics , Menus , ComCtrls , ActnList , PropEdits , PropEditUtils , IDEWindowIntf , IDEImagesIntf , ComponentEditors

type

    { TActionMenuItem }

    TActionMenuItem = Class ( TMenuItem ):
        private
        Faction : TRegisteredHTMLAction
        public
        Property Action : TRegisteredHTMLAction Read Faction Write FAction

    { THTMLActionListEditorForm }

    THTMLActionListEditorForm = class ( TForm ):
        ActDelete : TAction
        actAddMissing : TAction
        actAddMissingUsingDB : TAction
        actRemoveMissing : TAction
        ActPanelToolBar : TAction
        ActPanelDescr : TAction
        ActMoveUp : TAction
        ActMoveDown : TAction
        alHTMLActions : TActionList
        ActNew : TAction
        lblName : TLabel
        lstActionName : TListBox
        MenuItem1 : TMenuItem
        mnuPopupShowToolbar : TMenuItem
        mnuTBAddMissingDB : TMenuItem
        mnuAddStdAction : TMenuItem
        mnuPopupShowDescr : TMenuItem
        mnuTBAddMissing : TMenuItem
        mnuTBAddAction : TMenuItem
        mnuPopupNewAction : TMenuItem
        mnuPopupAddStdAction : TMenuItem
        mnuPopupMoveUpAction : TMenuItem
        mnuPopupMoveDownAction : TMenuItem
        MenuItem6 : TMenuItem
        mnuPopupDeleteAction : TMenuItem
        MenuItem8 : TMenuItem
        PanelDescr : TPanel
        PopMenuActions : TPopupMenu
        PopMenuToolBarActions : TPopupMenu
        tbActions : TToolBar
        btnAdd : TToolButton
        btnDelete : TToolButton
        ToolButton4 : TToolButton
        btnUp : TToolButton
        btnDown : TToolButton
        procedure actAddMissingExecute ( Sender : TObject )
        procedure actAddMissingDBExecute ( Sender : TObject )
        procedure ActDeleteExecute ( Sender : TObject )
        procedure ActDeleteUpdate ( Sender : TObject )
        procedure ActMoveUpDownExecute ( Sender : TObject )
        procedure ActMoveDownUpdate ( Sender : TObject )
        procedure ActMoveUpUpdate ( Sender : TObject )
        procedure ActNewExecute ( Sender : TObject )
        procedure ActPanelDescrExecute ( Sender : TObject )
        procedure ActPanelToolBarExecute ( Sender : TObject )
        procedure ActionListEditorClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure ActionListEditorKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure ActionListEditorKeyPress ( Sender : TObject ; var Key : char )
        procedure actRemoveMissingExecute ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormHide ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure lstActionNameKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure lstActionNameMouseDown ( Sender : TOBject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , Y : Integer )
        procedure lstActionNameClick ( Sender : TObject )
        procedure lstActionNameDblClick ( Sender : TObject )
        private
        FActionList : THTMLCustomElementActionList
        FCompDesigner : TComponentEditorDesigner
        FCompEditor : TComponentEditor
        procedure FillActions
        function AddActionComponent ( aClass : THTMLCustomElementActionClass ) : THTMLCustomElementAction
        procedure AddStandardAction ( Sender : TObject )
        procedure AddStandardActionsToMenu
        procedure SetHTMLActionList ( AActionList : THTMLCustomElementActionList )
        protected
        procedure OnComponentRenamed ( AComponent : TComponent )
        procedure OnComponentSelection ( const NewSelection : TPersistentSelectionList )
        procedure OnComponentDelete ( APersistent : TPersistent )
        procedure OnRefreshPropertyValues
        function GetSelectedAction : THTMLCustomElementAction
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        Property HTMLActionList : THTMLCustomElementActionList Read FActionList Write SetHTMLActionList
        Property ComponentEditor : TComponentEditor Read FCompEditor Write FCompEditor
        Property ComponentDesigner : TComponentEditorDesigner Read FCompDesigner Write FCompDesigner

    { TActionListComponentEditor }

Function CreateMissingActions ( aEditor : TComponentEditor ; aList : THTMLCustomElementActionList ; PreferDB : Boolean = False ) : Integer
Function RemoveActionsWithoutID ( aEditor : TComponentEditor ; aList : THTMLCustomElementActionList ) : Integer
Function FindActionEditor ( AList : THTMLCustomElementActionList ) : THTMLActionListEditorForm
Function GetActionsWithoutID ( aList : THTMLCustomElementActionList ; aMissing : TFPList ) : Integer

implementation

uses db , strpas2jscomponents , typinfo , Types , idehtml2class , idehtmltools , frmselecthtmlactions

{$R *.lfm}

var
    EditorForms : TFPList = nil

Function GetDatasourceList ( aComp : TComponent ) : TDatasourceArray:

    var
        I , aCount : Integer

    aComp := aComp . Owner
    aCount := 0
    SetLength ( Result {%H-} , aComp . ComponentCount )
    For I := 0 to aComp . ComponentCount - 1 do:
        if aComp . Components [ i ] is TDatasource then:
            Result [ aCount ] := aComp . Components [ i ] as TDatasource
            Inc ( aCount )
    SetLength ( Result , aCount )

procedure InitFormsList:
    EditorForms := TFPList . Create

procedure ReleaseFormsList:
    EditorForms . Free
    EditorForms := nil

procedure AddActionEditor ( Editor : THTMLActionListEditorForm ):
    if Assigned ( EditorForms ) and ( EditorForms . IndexOf ( Editor ) < 0 ) then:
        EditorForms . Add ( Editor )

procedure ReleaseActionEditor ( Editor : THTMLActionListEditorForm ):
    var
        i : Integer
    if not Assigned ( EditorForms ) then:
        Exit
    i := EditorForms . IndexOf ( Editor )
    if i >= 0 then:
        EditorForms . Delete ( i )

Function GetActionsWithoutID ( aList : THTMLCustomElementActionList ; aMissing : TFPList ) : Integer:

    var
        FN : String
        I : Integer
        Tags : TElementInfoList
        aAction : THTMLCustomElementAction

    Result := 0
    FN := HTMLTools . GetHTMLFileForComponent ( aList )
    Tags := TElementInfoList . Create
    try:
        HTMLTools . GetTagIDs ( FN , Tags , [ eoExtraInfo ] )
        For I := aList . ActionCount - 1 downto 0 do:
            aAction := aList . Actions [ i ]
            if ( aAction . ElementID <> '' ) and ( Tags . FindByID ( aAction . ElementID ) = Nil ) then:
                aMissing . Add ( aAction )
    finally:
        Tags . Free

Procedure DeleteActionsWithoutID ( aEditor : TComponentEditor ; aMissing : TFPList ):

    var
        I : Integer
        aAction : THTMLCustomElementAction

    For I := 0 to aMissing . Count - 1 do:
        aAction := THTMLCustomElementAction ( aMissing [ i ] )
        aEditor . Designer . PropertyEditorHook . DeletePersistent ( TPersistent ( aAction ) )

Function RemoveActionsWithoutID ( aEditor : TComponentEditor ; aList : THTMLCustomElementActionList ) : Integer:

    var
        FN : String
        aMissing : TFPList

    Result := 0
    FN := HTMLTools . GetHTMLFileForComponent ( aList )
    if ( FN = '' ) then:
        ShowMessage ( Format ( rsErrNoHTMLFileNameForComponent , [ aList . Name ] ) )
        exit
    aMissing := TFPList . Create
    try:
        GetActionsWithoutID ( aList , aMissing )
        Result := aMissing . Count
        DeleteActionsWithoutID ( aEditor , aMissing )
    finally:
        aMissing . Free

function CreateActionFromTag ( aEditor : TComponentEditor ; aList : THTMLCustomElementActionList ; aEl : TelementInfo ) : THTMLCustomElementAction:

    var
        aAction : THTMLCustomElementAction
        aName : string
        DS : TDataset

    Result := Nil
    if aEl . ActionClass = Nil then:
        exit
    aAction := aList . NewAction ( aList . Owner , aEl . ActionClass )
    aName := 'act' + HTMLTools . TagToIdentifier ( aEl . ElementID )
    if aList . Owner . FindComponent ( aName ) <> Nil then:
        aName := aEditor . Designer . CreateUniqueComponentName ( aName )
    aAction . Name := aName
    aAction . ElementID := aEl . ElementID
    if aEl . DataSource <> Nil then:
        if IsPublishedProp ( aAction , 'Datasource' ) then:
            SetObjectProp ( aAction , 'Datasource' , aEl . DataSource )
            if ( aEl . InputName <> '' ) and IsPublishedProp ( aAction , 'FieldName' ) then:
                DS := aEl . Datasource . DataSet
                If DS . FindField ( aEl . InputName ) <> Nil then:
                    SetStrProp ( aAction , 'FieldName' , aEl . InputName )
    Result := aAction

function CreateMissingActions ( aEditor : TComponentEditor ; aList : THTMLCustomElementActionList ; PreferDB : Boolean = False ) : Integer:

    var
        FN : String
        I : Integer
        Tags : TElementInfoList
        aAction : THTMLCustomElementAction
        aMissing : TFPList
        aHook : TPropertyEditorHook
        DS : TDatasourceArray

    Result := - 1
    FN := HTMLTools . GetHTMLFileForComponent ( aList )
    if ( FN = '' ) then:
        ShowMessage ( Format ( rsErrNoHTMLFileNameForComponent , [ aList . Name ] ) )
        exit
    aMissing := Nil
    Tags := TElementInfoList . Create
    try:
        aMissing := TFPList . Create
        HTMLTools . GetTagIDs ( FN , Tags , [ eoExtraInfo ] )
        GetActionsWithoutID ( aList , aMissing )
        // Remove existing
        for I := Tags . Count - 1 downto 0 do:
            if aList . FindActionByElementID ( Tags [ i ] . ElementID ) <> Nil then:
                Tags . Delete ( I )
        if ( Tags . Count = 0 ) and ( aMissing . Count = 0 ) then:
            ShowMessage ( rsAllTagsHaveAction )
            exit
        // Now select
        DS := GetDatasourceList ( aList )
        if SelectHTMLActionClasses ( Tags , DS , PreferDB , aMissing ) then:
            DeleteActionsWithoutID ( aEditor , aMissing )
            Result := 0
            aEditor . Designer . ClearSelection
            For I := 0 to Tags . Count - 1 do:
                aAction := CreateActionFromTag ( aEditor , aList , Tags [ i ] )
                if aAction = Nil then:
                    continue
                aHook := aEditor . Designer . PropertyEditorHook
                if assigned ( aHook ) then:
                    aHook . PersistentAdded ( aAction , True )
                Inc ( Result )
    finally:
        Tags . Free
        aMissing . Free
    //  if assigned(aEditor.Designer) then
    //     aEditor.Designer.Modified;

function FindActionEditor ( AList : THTMLCustomElementActionList ) : THTMLActionListEditorForm:
    var
        i : Integer
    if AList <> nil then:
        for i := 0 to EditorForms . Count - 1 do:
            if THTMLActionListEditorForm ( EditorForms [ i ] ) . HTMLActionList = AList then:
                Exit ( THTMLActionListEditorForm ( EditorForms [ i ] ) )
    Result := nil

{ THTMLActionListEditorForm }

constructor THTMLActionListEditorForm . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    Caption := rsActionListEditor
    lblName . Caption := rsElementAction
    ActNew . Hint := rsActionListEditorNewAction
    ActDelete . Hint := rsActionListEditorDeleteActionHint
    ActMoveUp . Hint := rsActionListEditorMoveUpAction
    ActMoveDown . Hint := rsActionListEditorMoveDownAction
    ActPanelDescr . Caption := rsActionListEditorPanelDescrriptions
    ActPanelToolBar . Caption := rsActionListEditorPanelToolBar
    btnAdd . Hint := rsActionListEditorNewAction
    mnuTBAddAction . Caption := rsActionListEditorNewAction
    mnuPopupNewAction . Caption := rsActionListEditorNewAction
    mnuPopupMoveDownAction . Caption := rsActionListEditorMoveDownAction
    mnuPopupMoveUpAction . Caption := rsActionListEditorMoveUpAction
    mnuPopupDeleteAction . Caption := rsActionListEditorDeleteAction
    AddActionEditor ( Self )

destructor THTMLActionListEditorForm . Destroy:
    if Assigned ( GlobalDesignHook ) then:
        GlobalDesignHook . RemoveAllHandlersForObject ( Self )
    ReleaseActionEditor ( Self )
    inherited Destroy

procedure THTMLActionListEditorForm . FormCreate ( Sender : TObject ):

    tbActions . Images := IDEImages . Images_16
    btnAdd . ImageIndex := IDEImages . GetImageIndex ( 'laz_add' )
    btnDelete . ImageIndex := IDEImages . GetImageIndex ( 'laz_delete' )
    btnUp . ImageIndex := IDEImages . GetImageIndex ( 'arrow_up' )
    btnDown . ImageIndex := IDEImages . GetImageIndex ( 'arrow_down' )
    IDEDialogLayoutList . ApplyLayout ( Self )
    AddStandardActionsToMenu

procedure THTMLActionListEditorForm . AddStandardActionsToMenu:

    Procedure AddMenuItem ( aParent : TMenuItem ; aAction : TRegisteredHTMLAction ):

        var
            Mnu : TActionMenuItem

        Mnu := TActionMenuItem . Create ( Self )
        Mnu . Action := aAction
        Mnu . OnClick := @ AddStandardAction
        Mnu . Caption := aAction . ActionClass . ClassName + ' (' + aAction . Description + ')'
        aParent . Add ( Mnu )

    var
        I : Integer

    For I := 0 to Pas2JSActionRegistry . ActionCount - 1 do:
        AddMenuItem ( mnuAddStdAction , Pas2JSActionRegistry . Actions [ I ] )
        AddMenuItem ( mnuPopupAddStdAction , Pas2JSActionRegistry . Actions [ I ] )

procedure THTMLActionListEditorForm . ActionListEditorClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )
    CloseAction := caFree

procedure THTMLActionListEditorForm . FormShow ( Sender : TObject ):
    Assert ( Assigned ( GlobalDesignHook ) , 'TActionListEditor.FormShow: GlobalDesignHook not assigned.' )
    GlobalDesignHook . AddHandlerComponentRenamed ( @ OnComponentRenamed )
    GlobalDesignHook . AddHandlerSetSelection ( @ OnComponentSelection )
    GlobalDesignHook . AddHandlerRefreshPropertyValues ( @ OnRefreshPropertyValues )
    GlobalDesignHook . AddHandlerPersistentDeleting ( @ OnComponentDelete )

procedure THTMLActionListEditorForm . FormHide ( Sender : TObject ):
    GlobalDesignHook . RemoveHandlerComponentRenamed ( @ OnComponentRenamed )
    GlobalDesignHook . RemoveHandlerSetSelection ( @ OnComponentSelection )
    GlobalDesignHook . RemoveHandlerRefreshPropertyValues ( @ OnRefreshPropertyValues )
    GlobalDesignHook . RemoveHandlerPersistentDeleting ( @ OnComponentDelete )

procedure THTMLActionListEditorForm . OnComponentRenamed ( AComponent : TComponent ):
    var
        i : Integer
    if not ( AComponent is THTMLCustomElementAction ) then:
        Exit
    i := lstActionName . Items . IndexOfObject ( AComponent )
    if i >= 0 then:
        lstActionName . Items [ i ] := AComponent . Name

procedure THTMLActionListEditorForm . OnComponentSelection ( const NewSelection : TPersistentSelectionList ):
    var
        CurAct : THTMLCustomElementAction
        idx : Integer
    // TODO: multiselect
    if Not ( Assigned ( NewSelection ) and ( NewSelection . Count > 0 ) ) then:
        exit
    if ( NewSelection . Items [ 0 ] is THTMLCustomElementAction ) then:
        CurAct := THTMLCustomElementAction ( NewSelection . Items [ 0 ] )
        if ( CurAct . ActionList = FActionList ) then:
            if GetSelectedAction = NewSelection . Items [ 0 ] then:
                Exit
            idx := lstActionName . Items . IndexOf ( CurAct . Name )
            if Idx = - 1 then:
                FillActions
                idx := lstActionName . Items . IndexOf ( CurAct . Name )
            lstActionName . ItemIndex := Idx

            lstActionName . Click
    else:
        lstActionName . ItemIndex := - 1

procedure THTMLActionListEditorForm . OnRefreshPropertyValues:
    var
        ASelections : TPersistentSelectionList
        curSel : TPersistent
        curAct : THTMLCustomElementAction
        tmpIndex : Integer

    ASelections := TPersistentSelectionList . Create
    try:
        Assert ( Assigned ( GlobalDesignHook ) )
        GlobalDesignHook . GetSelection ( ASelections )
        if ASelections . Count = 0 then:
            Exit
        curSel := ASelections . Items [ 0 ]
        if not ( curSel is THTMLCustomElementAction ) then:
            Exit
        curAct := THTMLCustomElementAction ( curSel )
        if curAct . ActionList <> FActionList then:
            Exit

        tmpIndex := lstActionName . items . IndexOf ( curAct . Name )
        if lstActionName . ItemIndex <> tmpIndex then:
            lstActionName . ItemIndex := tmpIndex
            lstActionName . Click
    finally:
        ASelections . Free

function THTMLActionListEditorForm . GetSelectedAction : THTMLCustomElementAction:
    if ( lstActionName . ItemIndex >= 0 ) and ( FActionList <> nil ) then:
        Result := FActionList . ActionByName ( lstActionName . Items [ lstActionName . ItemIndex ] )
    else:
        Result := nil

procedure THTMLActionListEditorForm . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = FActionList then:
            FActionList := nil
            FillActions
            Close

procedure THTMLActionListEditorForm . lstActionNameKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( ssCtrl in Shift ) then:
        case key of:
            VK_UP:
                if ActMoveUp . Enabled then:
                    ActMoveUp . OnExecute ( ActMoveUp )
                    Key := 0

            VK_DOWN:
                if ActMoveDown . Enabled then:
                    ActMoveDown . OnExecute ( ActMoveDown )
                    Key := 0

procedure THTMLActionListEditorForm . lstActionNameMouseDown ( Sender : TOBject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        oldIndex , index : Integer
    if Button = mbRight then:
        oldIndex := TListBox ( Sender ) . ItemIndex
        index := TListBox ( Sender ) . GetIndexAtY ( Y )
        if ( index >= 0 ) and ( oldIndex <> index ) then:
            TListBox ( Sender ) . ItemIndex := index
            TListBox ( Sender ) . Click

procedure THTMLActionListEditorForm . ActDeleteUpdate ( Sender : TObject ):
    TAction ( Sender ) . Enabled := lstActionName . SelCount > 0

procedure THTMLActionListEditorForm . ActMoveUpDownExecute ( Sender : TObject ):

    var
        fact0 , fAct1 : THTMLCustomElementAction
        lboxIndex : Integer
        direction : Integer

    if FActionList = nil then:
        exit
    if TComponent ( Sender ) . Name = 'ActMoveUp' then:
        direction := - 1
    else:
        direction := 1

    lboxIndex := lstActionName . ItemIndex

    fact0 := FActionList . ActionByName ( lstActionName . Items [ lboxIndex ] )
    fact1 := FActionList . ActionByName ( lstActionName . Items [ lboxIndex + direction ] )
    fact1 . Index := fact0 . Index

    lstActionName . Items . Move ( lboxIndex , lboxIndex + direction )
    lstActionName . ItemIndex := lboxIndex + direction
    FCompDesigner . PropertyEditorHook . Modified ( FCompEditor )

procedure THTMLActionListEditorForm . ActMoveDownUpdate ( Sender : TObject ):
    TAction ( Sender ) . Enabled := ( lstActionName . Items . Count > 1 ) and ( lstActionName . ItemIndex >= 0 ) and ( lstActionName . ItemIndex < lstActionName . Items . Count - 1 )

procedure THTMLActionListEditorForm . ActMoveUpUpdate ( Sender : TObject ):
    TAction ( Sender ) . Enabled := ( lstActionName . Items . Count > 1 ) and ( lstActionName . ItemIndex > 0 )

procedure THTMLActionListEditorForm . ActNewExecute ( Sender : TObject ):

    if FActionList = nil then:
        exit
    AddActionComponent ( THTMLElementAction )

procedure THTMLActionListEditorForm . ActPanelDescrExecute ( Sender : TObject ):
    PanelDescr . Visible := TAction ( Sender ) . Checked

procedure THTMLActionListEditorForm . ActPanelToolBarExecute ( Sender : TObject ):
    tbActions . Visible := TAction ( Sender ) . Checked

procedure THTMLActionListEditorForm . ActionListEditorKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        MousePoint : TPoint
    MousePoint := Self . ClientToScreen ( Point ( 0 , 0 ) )
    if ( Key = VK_APPS ) then:
        PopMenuActions . PopUp ( MousePoint . X , MousePoint . Y )

procedure THTMLActionListEditorForm . ActionListEditorKeyPress ( Sender : TObject ; var Key : char ):
    if Ord ( Key ) = VK_ESCAPE then:
        Close

procedure THTMLActionListEditorForm . actRemoveMissingExecute ( Sender : TObject ):
    if QuestionDlg ( rsCaution , rsMayDeleteActionsInCode , mtWarning , [ mrOK , rsRiskOK , mrCancel , rsCancel , 'iscancel' , 'isdefault' ] , 0 ) = mrOK then:
        RemoveActionsWithoutID ( FCompEditor , HTMLActionList )

procedure THTMLActionListEditorForm . OnComponentDelete ( APersistent : TPersistent ):
    var
        i : Integer
    if not ( APersistent is THTMLCustomElementAction ) then:
        Exit
    i := lstActionName . Items . IndexOfObject ( APersistent )
    if i >= 0 then:
        lstActionName . Items . Delete ( i )

procedure THTMLActionListEditorForm . ActDeleteExecute ( Sender : TObject ):

    var
        iNameIndex : Integer
        OldName : String
        OldAction : THTMLCustomElementAction

    if FActionList = nil then:
        exit
    iNameIndex := lstActionName . ItemIndex
    if iNameIndex < 0 then:
        Exit
    OldName := lstActionName . Items [ iNameIndex ]
    lstActionName . Items . Delete ( iNameIndex )

    OldAction := FActionList . ActionByName ( OldName )
    if Assigned ( OldAction ) then:
        try:
            FCompDesigner . PropertyEditorHook . DeletePersistent ( TPersistent ( OldAction ) )
            OldAction := nil
        except:
            on E : Exception do:
                MessageDlg ( rsErrorDeletingAction , Format ( rsErrorWhileDeletingAction , [ LineEnding , E . Message ] ) , mtError , [ mbOk ] , 0 )

    if iNameIndex >= lstActionName . Items . Count then:
        lstActionName . ItemIndex := lstActionName . Items . Count - 1
    else:
        lstActionName . ItemIndex := iNameIndex

    FCompDesigner . SelectOnlyThisComponent ( FActionList . ActionByName ( lstActionName . Items [ lstActionName . ItemIndex ] ) )

    if lstActionName . ItemIndex < 0 then:
        FCompDesigner . SelectOnlyThisComponent ( FActionList )

procedure THTMLActionListEditorForm . actAddMissingDBExecute ( Sender : TObject ):

    var
        aCount : Integer
        CurAction : THTMLCustomElementAction

    aCount := CreateMissingActions ( Self . ComponentEditor , FActionList , True )
    ShowMessage ( Format ( rsHTMLActionsCreated , [ aCount ] ) )
    FillActions
    if FActionList . ActionCount > 0 then:
        CurAction := FActionList . Actions [ FActionList . ActionCount - 1 ]
        FCompDesigner . SelectOnlyThisComponent ( CurAction )

procedure THTMLActionListEditorForm . actAddMissingExecute ( Sender : TObject ):

    var
        aCount : Integer
        CurAction : THTMLCustomElementAction

    aCount := CreateMissingActions ( Self . ComponentEditor , FActionList , False )
    ShowMessage ( Format ( rsHTMLActionsCreated , [ aCount ] ) )
    FillActions
    if FActionList . ActionCount > 0 then:
        CurAction := FActionList . Actions [ FActionList . ActionCount - 1 ]
        FCompDesigner . SelectOnlyThisComponent ( CurAction )

procedure THTMLActionListEditorForm . lstActionNameClick ( Sender : TObject ):
    var
        CurAction : THTMLCustomElementAction
    // TODO: multiselect
    if lstActionName . ItemIndex < 0 then:
        Exit
    CurAction := GetSelectedAction
    if CurAction = nil then:
        Exit

    FCompDesigner . SelectOnlyThisComponent ( CurAction )

procedure THTMLActionListEditorForm . lstActionNameDblClick ( Sender : TObject ):
    var
        CurAction : THTMLCustomElementAction
    if lstActionName . GetIndexAtY ( lstActionName . ScreenToClient ( Mouse . CursorPos ) . Y ) < 0 then:
        Exit
    CurAction := GetSelectedAction
    if CurAction = nil then:
        Exit
    // Add OnExecute for this action
    CreateComponentEvent ( CurAction , 'OnExecute' )

procedure THTMLActionListEditorForm . SetHTMLActionList ( AActionList : THTMLCustomElementActionList ):
    if FActionList = AActionList then:
        exit
    if FActionList <> nil then:
        RemoveFreeNotification ( FActionList )
    FActionList := AActionList
    if FActionList <> nil then:
        FreeNotification ( FActionList )
    FillActions

procedure THTMLActionListEditorForm . FillActions:
    var
        i : Integer
        IndexedActionName : String
    if FActionList = nil then:
        lstActionName . Clear
        exit
    lstActionName . Items . BeginUpdate
    try:
        if lstActionName . ItemIndex > - 1 then:
            IndexedActionName := lstActionName . Items [ lstActionName . ItemIndex ]
        lstActionName . Clear
        // handle all

        for i := 0 to FActionList . ActionCount - 1 do:
            lstActionName . Items . AddObject ( FActionList . Actions [ i ] . Name , FActionList . Actions [ i ] )
    finally:
        lstActionName . Items . EndUpdate
        i := - 1
        if IndexedActionName <> '' then:
            i := lstActionName . Items . IndexOf ( IndexedActionName )
        if i > - 1 then:
            lstActionName . ItemIndex := i
        else if lstActionName . ItemIndex = - 1 then:
            FCompDesigner . SelectOnlyThisComponent ( FActionList )

Function THTMLActionListEditorForm . AddActionComponent ( aClass : THTMLCustomElementActionClass ) : THTMLCustomElementAction:

    Result := FActionList . NewAction ( FActionList . Owner , aClass )
    Result . Name := FCompDesigner . CreateUniqueComponentName ( Result . ClassName )

    // Selection updates correctly when we first clear the selection in Designer
    //  and in Object Inspector, then add a new item. Otherwise there is
    //  a loop of back-and-forth selection updates and the new item does not show.
    FCompDesigner . ClearSelection
    FCompDesigner . PropertyEditorHook . PersistentAdded ( Result , True )
    FCompDesigner . Modified

procedure THTMLActionListEditorForm . AddStandardAction ( Sender : TObject ):

    var
        aClass : THTMLCustomElementActionClass

    aClass := ( Sender as TActionMenuItem ) . Action . ActionClass
    AddActionComponent ( aClass )

initialization
InitFormsList

finalization
ReleaseFormsList
end.
