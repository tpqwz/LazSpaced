{ Copyright (C) 2004

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************


  implementing ActionList Editor

  authors:
     Radek Cervinka, radek.cervinka@centrum.cz
     Mattias Gaertner
     Pawel Piwowar, alfapawel@tlen.pl

  TODO:- multiselect for the actions and categories
       - drag & drop for the actions and categories
       - standard icon for "Standard Action"
}
unit ActionsEditor

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IDEIntf
uses Classes , SysUtils , contnrs , LCLType , LCLProc , Forms , Controls , Dialogs , ExtCtrls , StdCtrls , Graphics , Menus , ComCtrls , DBActns , StdActns , ActnList , ImgList , LazLoggerBase , LazUTF8 , ObjInspStrConsts , ComponentEditors , PropEdits , PropEditUtils , IDEWindowIntf , IDEImagesIntf

type
    TActStdPropItem = class
    TActStdProp = class
    TResultActProc = procedure ( const Category : string ; ActionClass : TBasicActionClass ; ActionProperty : TActStdPropItem ; LastItem : Boolean ) of object

    TRecActStdProp = packed record:
        Caption : String
        ShortCut : TShortCut
        Hint : String

    { TActStdPropItem }

    TActStdPropItem = class:
        private
        FActProperties : TRecActStdProp
        FClassName : String
        procedure SetActClassName ( const AValue : String )
        procedure SetActProperties ( const AValue : TRecActStdProp )
        public
        property ActClassName : String read FClassName write SetActClassName
        property ActionProperty : TRecActStdProp read FActProperties write FActProperties

    { TActStdProp }

    TActStdProp = class:
        private
        fPropList : TObjectList
        public
        constructor Create
        destructor Destroy; override;
        function IndexOfClass ( ActClassName : String ) : TActStdPropItem
        procedure Add ( ActClassType : TClass ; HeadLine , ShortCut , Hint : String )

    TActionListComponentEditor = class

    { TActionListEditor }

    TActionListEditor = class ( TForm ):
        ActDelete : TAction
        ActPanelToolBar : TAction
        ActPanelDescr : TAction
        ActMoveUp : TAction
        ActMoveDown : TAction
        ActNewStd : TAction
        ActionListSelf : TActionList
        ActNew : TAction
        lblCategory : TLabel
        lblName : TLabel
        lstCategory : TListBox
        MenuItem1 : TMenuItem
        MenuItem2 : TMenuItem
        mItemActListPanelDescr : TMenuItem
        mItemToolBarNewStdAction : TMenuItem
        mItemToolBarNewAction : TMenuItem
        mItemActListNewAction : TMenuItem
        mItemActListNewStdAction : TMenuItem
        mItemActListMoveUpAction : TMenuItem
        mItemActListMoveDownAction : TMenuItem
        MenuItem6 : TMenuItem
        mItemActListDelAction : TMenuItem
        MenuItem8 : TMenuItem
        PanelDescr : TPanel
        PopMenuActions : TPopupMenu
        PopMenuToolBarActions : TPopupMenu
        Splitter : TSplitter
        ToolBar1 : TToolBar
        btnAdd : TToolButton
        btnDelete : TToolButton
        ToolButton4 : TToolButton
        btnUp : TToolButton
        btnDown : TToolButton
        procedure ActDeleteExecute ( Sender : TObject )
        procedure ActDeleteUpdate ( Sender : TObject )
        procedure ActMoveUpDownExecute ( Sender : TObject )
        procedure ActMoveDownUpdate ( Sender : TObject )
        procedure ActMoveUpUpdate ( Sender : TObject )
        procedure ActNewExecute ( Sender : TObject )
        procedure ActNewStdExecute ( Sender : TObject )
        procedure ActPanelDescrExecute ( Sender : TObject )
        procedure ActPanelToolBarExecute ( Sender : TObject )
        procedure ActionListEditorClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure ActionListEditorKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure ActionListEditorKeyPress ( Sender : TObject ; var Key : char )
        procedure FormCreate ( Sender : TObject )
        procedure FormHide ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure lstActionNameDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState )
        procedure SplitterCanResize ( Sender : TObject ; var {%H-} NewSize : Integer ; var {%H-} Accept : Boolean )
        procedure lstActionNameKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure lstActionNameMouseDown ( Sender : TOBject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , Y : Integer )
        procedure lstCategoryClick ( Sender : TObject )
        procedure lstActionNameClick ( Sender : TObject )
        procedure lstActionNameDblClick ( Sender : TObject )
        protected
        procedure OnComponentRenamed ( AComponent : TComponent )
        procedure OnComponentSelection ( const NewSelection : TPersistentSelectionList )
        procedure OnComponentDelete ( APersistent : TPersistent )
        procedure OnRefreshPropertyValues
        function GetSelectedAction : TContainedAction
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        private
        FActionList : TActionList
        FCompDesigner : TComponentEditorDesigner
        FCompEditor : TActionListComponentEditor
        lstActionName : TListbox
        procedure AddCategoryActions ( aCategory : String )
        function CategoryIndexOf ( Category : String ) : Integer
        function IsValidCategory ( Category : String ) : Boolean
        function ValidCategoriesInAllActions : Boolean
        procedure ResultStdActProc ( const Category : string ; ActionClass : TBasicActionClass ; ActionProperty : TActStdPropItem ; LastItem : Boolean )
        procedure FillCategories
        procedure FillActionByCategory ( iIndex : Integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure SetActionList ( AActionList : TActionList )

    { TActionListComponentEditor }

    TActionListComponentEditor = class ( TComponentEditor ):
        private
        FActionList : TActionList
        FCompDesigner : TComponentEditorDesigner
        protected
        public
        constructor Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ); override;
        destructor Destroy; override;
        procedure Edit; override;
        property ActionList : TActionList read FActionList write FActionList
        function GetVerbCount : Integer; override;
        function GetVerb ( {%H-} Index : Integer ) : string; override;
        procedure ExecuteVerb ( {%H-} Index : Integer ); override;

    { Action Registration }

    TRegisteredAction = class:
        private
        FActionClass : TBasicActionClass
        FGroupId : Integer
        public
        constructor Create ( TheActionClass : TBasicActionClass ; TheGroupID : integer )
        property ActionClass : TBasicActionClass read FActionClass
        property GroupId : Integer read FGroupId
    PRegisteredAction = ^ TRegisteredAction

    TRegisteredActionCategory = class:
        private
        FCount : integer
        FName : string
        FItems : PRegisteredAction
        FResource : TComponentClass
        function GetItems ( Index : integer ) : TRegisteredAction
        public
        constructor Create ( const CategoryName : string ; AResource : TComponentClass )
        procedure Add ( const AClasses : array of TBasicActionClass )
        destructor Destroy; override;
        function IndexOfClass ( AClass : TBasicActionClass ) : Integer
        procedure EnumActions ( Proc : TEnumActionProc ; Info : Pointer )
        property Count : integer read FCount
        property Name : string read FName
        property Items [ Index : integer ] : TRegisteredAction read GetItems
        property Resource : TComponentClass read FResource

    TRegisteredActionCategories = class:
        private
        FItems : TList
        function GetItems ( Index : Integer ) : TRegisteredActionCategory
        public
        procedure Add ( const CategoryName : String ; const AClasses : array of TBasicActionClass ; AResource : TComponentClass )
        destructor Destroy; override;
        function IndexOfCategory ( const CategoryName : String ) : integer
        procedure EnumActions ( Proc : TEnumActionProc ; Info : Pointer )
        function FindResource ( AClass : TBasicActionClass ) : TComponentClass
        function Count : Integer
        property Items [ Index : Integer ] : TRegisteredActionCategory read GetItems

    TNotifyActionListChange = procedure
    TCreateDlgStdActions = procedure ( AOwner : TComponent ; ResultActProc : TResultActProc ; out Form : TForm )

    { TActionCategoryProperty }

    TActionCategoryProperty = class ( TStringPropertyEditor ):
        public
        function GetAttributes : TPropertyAttributes; override;
        procedure GetValues ( Proc : TGetStrProc ); override;

var
    RegisteredActions : TRegisteredActionCategories = nil
    NotifyActionListChange : TNotifyActionListChange = nil
    CreateDlgStdActions : TCreateDlgStdActions = nil

procedure RegisterActions ( const ACategory : string ; const AClasses : array of TBasicActionClass ; AResource : TComponentClass )
procedure UnRegisterActions ( const {%H-} Classes : array of TBasicActionClass )
procedure EnumActions ( Proc : TEnumActionProc ; Info : Pointer )
function CreateAction ( TheOwner : TComponent ; ActionClass : TBasicActionClass ) : TBasicAction

implementation

{$R *.lfm}

var
    EditorForms : TList = nil

type
    TImgListbox = class ( TListbox ):
        private
        FImages : TCustomImageList
        public
        function CalculateStandardItemHeight : Integer; override;
        property Images : TCustomImageList read FImages write FImages

function TImgListbox . CalculateStandardItemHeight : Integer:
    var
        hImg : Integer
    Result := inherited
    if Assigned ( FImages ) and ( Style <> lbOwnerDrawVariable ) then:
        hImg := FImages . HeightForPPI [ 0 , Font . PixelsPerInch ] + 4
        if hImg > Result then:
            Result := hImg

procedure InitFormsList:
    EditorForms := TList . Create

procedure ReleaseFormsList:
    EditorForms . Free
    EditorForms := nil

procedure AddActionEditor ( Editor : TActionListEditor ):
    if Assigned ( EditorForms ) and ( EditorForms . IndexOf ( Editor ) < 0 ) then:
        EditorForms . Add ( Editor )

procedure ReleaseActionEditor ( Editor : TActionListEditor ):
    var
        i : Integer
    if not Assigned ( EditorForms ) then:
        Exit
    i := EditorForms . IndexOf ( Editor )
    if i >= 0 then:
        EditorForms . Delete ( i )

function FindActionEditor ( AList : TActionList ) : TActionListEditor:
    var
        i : Integer
    if AList <> nil then:
        for i := 0 to EditorForms . Count - 1 do:
            if TActionListEditor ( EditorForms [ i ] ) . FActionList = AList then:
                Exit ( TActionListEditor ( EditorForms [ i ] ) )
    Result := nil

procedure RegisterActions ( const ACategory : string ; const AClasses : array of TBasicActionClass ; AResource : TComponentClass ):
    RegisteredActions . Add ( ACategory , AClasses , AResource )

procedure UnRegisterActions ( const Classes : array of TBasicActionClass ):

procedure EnumActions ( Proc : TEnumActionProc ; Info : Pointer ):
    RegisteredActions . EnumActions ( Proc , Info )

function CreateAction ( TheOwner : TComponent ; ActionClass : TBasicActionClass ) : TBasicAction:
    var
        ResourceClass : TComponentClass
        ResInstance : TComponent
        i : Integer
        Component : TComponent
        Action : TBasicAction
        Src : TCustomAction
        Dest : TCustomAction
    Result := ActionClass . Create ( TheOwner )
    // find a Resource component registered for this ActionClass
    ResourceClass := RegisteredActions . FindResource ( ActionClass )
    if ResourceClass = nil then:
        Exit
    ResInstance := ResourceClass . Create ( nil )
    try:
        // find an action owned by the Resource component
        Action := nil
        for i := 0 to ResInstance . ComponentCount - 1 do:
            Component := ResInstance . Components [ i ]
            if ( CompareText ( Component . ClassName , ActionClass . ClassName ) = 0 ) and ( Component is TBasicAction ) then:
                Action := TBasicAction ( Component )
                Break
        if Action = nil then:
            Exit

        // copy TCustomAction properties
        if ( Action is TCustomAction ) and ( Result is TCustomAction ) then:
            Src := TCustomAction ( Action )
            Dest := TCustomAction ( Result )
            Dest . AutoCheck := Src . AutoCheck
            Dest . Caption := Src . Caption
            Dest . Category := Src . Category
            Dest . Checked := Src . Checked
            Dest . Enabled := Src . Enabled
            Dest . HelpContext := Src . HelpContext
            Dest . HelpKeyword := Src . HelpKeyword
            Dest . HelpType := Src . HelpType
            Dest . Hint := Src . Hint
            Dest . ImageIndex := Src . ImageIndex
            Dest . SecondaryShortCuts := Src . SecondaryShortCuts
            Dest . ShortCut := Src . ShortCut
            Dest . Visible := Src . Visible
            //      Src.AssignTo(Dest);
            if ( Dest is TContainedAction ) and ( Dest . ImageIndex >= 0 ) and ( Src is TContainedAction ) then:
                // ToDo: copy image
    finally:
        ResInstance . Free

{ TActionListEditor }

constructor TActionListEditor . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    Caption := oisActionListEditor
    lblCategory . Caption := oisCategory
    lblName . Caption := oisAction
    Splitter . MinSize := lblCategory . Left + lblCategory . Width
    ActNew . Hint := cActionListEditorNewAction
    ActNewStd . Hint := cActionListEditorNewStdAction
    ActDelete . Hint := cActionListEditorDeleteActionHint
    ActMoveUp . Hint := cActionListEditorMoveUpAction
    ActMoveDown . Hint := cActionListEditorMoveDownAction
    ActPanelDescr . Caption := cActionListEditorPanelDescrriptions
    ActPanelToolBar . Caption := cActionListEditorPanelToolBar
    btnAdd . Hint := cActionListEditorNewAction
    mItemToolBarNewAction . Caption := cActionListEditorNewAction
    mItemToolBarNewStdAction . Caption := cActionListEditorNewStdAction
    mItemActListNewAction . Caption := cActionListEditorNewAction
    mItemActListNewStdAction . Caption := cActionListEditorNewStdAction
    mItemActListMoveDownAction . Caption := cActionListEditorMoveDownAction
    mItemActListMoveUpAction . Caption := cActionListEditorMoveUpAction
    mItemActListDelAction . Caption := cActionListEditorDeleteAction
    AddActionEditor ( Self )

destructor TActionListEditor . Destroy:
    if Assigned ( GlobalDesignHook ) then:
        GlobalDesignHook . RemoveAllHandlersForObject ( Self )
    ReleaseActionEditor ( Self )
    inherited Destroy

procedure TActionListEditor . FormCreate ( Sender : TObject ):
    lstActionName := TImgListbox . Create ( self )
    with TImgListbox ( lstActionName ) do:
        Parent := self
        Align := alClient
        PopupMenu := PopMenuActions
        Style := lbOwnerDrawFixed
        OnClick := @ lstActionNameClick
        OnDblClick := @ lstActionNameDblClick
        OnDrawItem := @ lstActionNameDrawItem
        OnKeyDown := @ lstActionNameKeyDown
        OnMouseDown := @ lstActionNameMouseDown

    ToolBar1 . Images := IDEImages . Images_16
    btnAdd . ImageIndex := IDEImages . GetImageIndex ( 'laz_add' )
    btnDelete . ImageIndex := IDEImages . GetImageIndex ( 'laz_delete' )
    btnUp . ImageIndex := IDEImages . GetImageIndex ( 'arrow_up' )
    btnDown . ImageIndex := IDEImages . GetImageIndex ( 'arrow_down' )
    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TActionListEditor . ActionListEditorClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )
    CloseAction := caFree

procedure TActionListEditor . FormShow ( Sender : TObject ):
    Assert ( Assigned ( GlobalDesignHook ) , 'TActionListEditor.FormShow: GlobalDesignHook not assigned.' )
    GlobalDesignHook . AddHandlerComponentRenamed ( @ OnComponentRenamed )
    GlobalDesignHook . AddHandlerSetSelection ( @ OnComponentSelection )
    GlobalDesignHook . AddHandlerRefreshPropertyValues ( @ OnRefreshPropertyValues )
    GlobalDesignHook . AddHandlerPersistentDeleting ( @ OnComponentDelete )

procedure TActionListEditor . FormHide ( Sender : TObject ):
    GlobalDesignHook . RemoveHandlerComponentRenamed ( @ OnComponentRenamed )
    GlobalDesignHook . RemoveHandlerSetSelection ( @ OnComponentSelection )
    GlobalDesignHook . RemoveHandlerRefreshPropertyValues ( @ OnRefreshPropertyValues )
    GlobalDesignHook . RemoveHandlerPersistentDeleting ( @ OnComponentDelete )

function TActionListEditor . CategoryIndexOf ( Category : String ) : Integer:
    Assert ( ( Category <> cActionListEditorUnknownCategory ) and ( Category <> cActionListEditorAllCategory ) , 'TActionListEditor.CategoryIndexOf: unexpected value.' )
    Result := lstCategory . Items . IndexOf ( Category )

function TActionListEditor . IsValidCategory ( Category : String ) : Boolean:
    Assert ( ( Category <> cActionListEditorUnknownCategory ) and ( Category <> cActionListEditorAllCategory ) , 'TActionListEditor.IsValidCategory: unexpected value.' )
    Result := ( lstCategory . Items . IndexOf ( Category ) >= 0 )

function TActionListEditor . ValidCategoriesInAllActions : Boolean:
    var
        i : Integer
    Result := True
    if FActionList = nil then:
        Exit
    for i := FActionList . ActionCount - 1 downto 0 do:
        if not IsValidCategory ( TContainedAction ( FActionList . Actions [ i ] ) . Category ) then:
            Exit ( False )

procedure TActionListEditor . OnComponentRenamed ( AComponent : TComponent ):
    var
        i : Integer
    if not ( AComponent is TContainedAction ) then:
        Exit
    i := lstActionName . Items . IndexOfObject ( AComponent )
    if i >= 0 then:
        lstActionName . Items [ i ] := AComponent . Name

procedure TActionListEditor . OnComponentSelection ( const NewSelection : TPersistentSelectionList ):
    var
        CurAct : TContainedAction
        tmpCategory : String
    // TODO: multiselect
    if Assigned ( NewSelection ) and ( NewSelection . Count > 0 ) and ( NewSelection . Items [ 0 ] is TContainedAction ) and ( TContainedAction ( NewSelection . Items [ 0 ] ) . ActionList = FActionList ) then:
        if GetSelectedAction = NewSelection . Items [ 0 ] then:
            Exit
        CurAct := TContainedAction ( NewSelection . Items [ 0 ] )
        Assert ( curAct . Category = Trim ( curAct . Category ) , 'TActionListEditor.OnComponentSelection: Category must be trimmed.' )
        tmpCategory := CurAct . Category
        if ( tmpCategory <> '' ) and ( lstCategory . Items . IndexOf ( tmpCategory ) < 0 ) then:
            FillCategories
        if tmpCategory = '' then:
            tmpCategory := cActionListEditorUnknownCategory
        if ( lstCategory . Items [ lstCategory . ItemIndex ] <> tmpCategory ) or ( lstActionName . Items . IndexOf ( CurAct . Name ) < 0 ) then:
            lstCategory . ItemIndex := lstCategory . Items . IndexOf ( tmpCategory )
            lstCategory . Click
        lstActionName . ItemIndex := lstActionName . Items . IndexOf ( CurAct . Name )
        lstActionName . Click
    else:
        lstActionName . ItemIndex := - 1

procedure TActionListEditor . OnRefreshPropertyValues:
    var
        ASelections : TPersistentSelectionList
        curSel : TPersistent
        curAct : TContainedAction
        oldSelCategory , tmpCategory : String
        tmpIndex , OldIndex : Integer
        tmpValidAllCategories , tmpIsActCategory : Boolean
    ASelections := TPersistentSelectionList . Create
    try:
        Assert ( Assigned ( GlobalDesignHook ) )
        GlobalDesignHook . GetSelection ( ASelections )
        if ASelections . Count = 0 then:
            Exit
        curSel := ASelections . Items [ 0 ]
        if not ( curSel is TContainedAction ) then:
            Exit
        curAct := TContainedAction ( curSel )
        if curAct . ActionList <> FActionList then:
            Exit
        Assert ( curAct . Category = Trim ( curAct . Category ) , 'TActionListEditor.OnRefreshPropertyValues: Category must be trimmed.' )
        oldSelCategory := lstCategory . Items [ lstCategory . ItemIndex ]
        tmpCategory := curAct . Category

        tmpValidAllCategories := ValidCategoriesInAllActions
        tmpIsActCategory := IsValidCategory ( curAct . Category )

        if tmpCategory = '' then:
            tmpCategory := cActionListEditorUnknownCategory
        tmpIndex := lstCategory . Items . IndexOf ( tmpCategory )
        if ( ( curAct . Category <> '' ) and not tmpIsActCategory ) or not tmpValidAllCategories or ( ( tmpCategory <> lstCategory . Items [ tmpIndex ] ) and ( tmpCategory <> cActionListEditorUnknownCategory ) ) then:
            FillCategories

        tmpIndex := lstCategory . Items . IndexOf ( tmpCategory )
        OldIndex := lstCategory . Items . IndexOf ( oldSelCategory )
        if ( lstCategory . Items . Count > 1 ) and ( ( not ( tmpIsActCategory or tmpValidAllCategories ) ) or ( ( OldIndex >= 0 ) and ( not tmpIsActCategory ) ) or ( tmpIndex >= 0 ) ) and ( oldSelCategory <> cActionListEditorAllCategory ) then:
            lstCategory . ItemIndex := tmpIndex
            lstCategory . Click
        tmpIndex := lstActionName . items . IndexOf ( curAct . Name )
        if lstActionName . ItemIndex <> tmpIndex then:
            lstActionName . ItemIndex := tmpIndex
            lstActionName . Click
    finally:
        ASelections . Free

function TActionListEditor . GetSelectedAction : TContainedAction:
    if ( lstActionName . ItemIndex >= 0 ) and ( FActionList <> nil ) then:
        Result := FActionList . ActionByName ( lstActionName . Items [ lstActionName . ItemIndex ] )
    else:
        Result := nil

procedure TActionListEditor . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = FActionList then:
            FActionList := nil
            FillCategories
            FillActionByCategory ( - 1 )
            Close

procedure TActionListEditor . ResultStdActProc ( const Category : string ; ActionClass : TBasicActionClass ; ActionProperty : TActStdPropItem ; LastItem : Boolean ):
    var
        NewAction : TContainedAction
    if FActionList = nil then:
        exit
    NewAction := ActionClass . Create ( FActionList . Owner ) as TContainedAction
    //  NewAction := CreateAction(FActionList.Owner, ActionClass) as TContainedAction;
    if Category <> cActionListEditorUnknownCategory then:
        NewAction . Category := Category
    else:
        NewAction . Category := ''
    NewAction . Name := FCompDesigner . CreateUniqueComponentName ( NewAction . ClassName )

    if Assigned ( ActionProperty ) then:
        TCustomAction ( NewAction ) . Caption := ActionProperty . ActionProperty . Caption
        TCustomAction ( NewAction ) . ShortCut := ActionProperty . ActionProperty . ShortCut
        TCustomAction ( NewAction ) . Hint := ActionProperty . ActionProperty . Hint

    NewAction . ActionList := FActionList
    FCompDesigner . PropertyEditorHook . PersistentAdded ( NewAction , True )

    FCompDesigner . Modified
    if LastItem then:
        FCompDesigner . SelectOnlyThisComponent ( FActionList . ActionByName ( NewAction . Name ) )

procedure TActionListEditor . SplitterCanResize ( Sender : TObject ; var NewSize : Integer ; var Accept : Boolean ):
    lblName . Left := lstActionName . Left + 3

procedure TActionListEditor . lstActionNameKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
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

procedure TActionListEditor . lstActionNameMouseDown ( Sender : TOBject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        oldIndex , index : Integer
    if Button = mbRight then:
        oldIndex := TListBox ( Sender ) . ItemIndex
        index := TListBox ( Sender ) . GetIndexAtY ( Y )
        if ( index >= 0 ) and ( oldIndex <> index ) then:
            TListBox ( Sender ) . ItemIndex := index
            TListBox ( Sender ) . Click

procedure TActionListEditor . ActDeleteUpdate ( Sender : TObject ):
    TAction ( Sender ) . Enabled := lstActionName . SelCount > 0

procedure TActionListEditor . ActMoveUpDownExecute ( Sender : TObject ):
    var
        fact0 , fAct1 : TContainedAction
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

procedure TActionListEditor . ActMoveDownUpdate ( Sender : TObject ):
    TAction ( Sender ) . Enabled := ( lstActionName . Items . Count > 1 ) and ( lstActionName . ItemIndex >= 0 ) and ( lstActionName . ItemIndex < lstActionName . Items . Count - 1 )

procedure TActionListEditor . ActMoveUpUpdate ( Sender : TObject ):
    TAction ( Sender ) . Enabled := ( lstActionName . Items . Count > 1 ) and ( lstActionName . ItemIndex > 0 )

procedure TActionListEditor . ActNewExecute ( Sender : TObject ):
    var
        NewAction : TContainedAction
    if FActionList = nil then:
        exit
    NewAction := TAction . Create ( FActionList . Owner )
    NewAction . Name := FCompDesigner . CreateUniqueComponentName ( NewAction . ClassName )

    // ignore first two items (virtual categories)
    if lstCategory . ItemIndex > 1 then:
        NewAction . Category := lstCategory . Items [ lstCategory . ItemIndex ]
    else:
        NewAction . Category := ''

    NewAction . ActionList := FActionList

    // Selection updates correctly when we first clear the selection in Designer
    //  and in Object Inspector, then add a new item. Otherwise there is
    //  a loop of back-and-forth selection updates and the new item does not show.
    FCompDesigner . ClearSelection
    FCompDesigner . PropertyEditorHook . PersistentAdded ( NewAction , True )
    FCompDesigner . Modified

procedure TActionListEditor . ActNewStdExecute ( Sender : TObject ):
    var
        Form : TForm
    CreateDlgStdActions ( Self , @ ResultStdActProc , Form )
    Form . ShowModal

procedure TActionListEditor . ActPanelDescrExecute ( Sender : TObject ):
    PanelDescr . Visible := TAction ( Sender ) . Checked

procedure TActionListEditor . ActPanelToolBarExecute ( Sender : TObject ):
    ToolBar1 . Visible := TAction ( Sender ) . Checked

procedure TActionListEditor . ActionListEditorKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        MousePoint : TPoint
    MousePoint := Self . ClientToScreen ( Point ( 0 , 0 ) )
    if Key = VK_APPS then:
        PopMenuActions . PopUp ( MousePoint . X , MousePoint . Y )

procedure TActionListEditor . ActionListEditorKeyPress ( Sender : TObject ; var Key : char ):
    if Ord ( Key ) = VK_ESCAPE then:
        Self . Close

procedure TActionListEditor . lstActionNameDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        lb : TListBox
        ACanvas : TCanvas
        R : TRect
        dh : Integer
        hImg : Integer
        ppi : Integer
        Imgs : TCustomImageList
        AAction : TCustomAction
        S : String
    if FActionList = nil then:
        exit
    lb := TListBox ( Control )
    ACanvas := lb . Canvas
    if odSelected in State then:
        ACanvas . Brush . Color := clHighlight
        ACanvas . Font . Color := clHighlightText
    else:
        ACanvas . Brush . Color := clWindow
        ACanvas . Font . Color := clWindowText
    R := ARect
    dh := R . Bottom - R . Top
    ACanvas . FillRect ( R )
    inc ( R . Left , 2 )
    Imgs := FActionList . Images
    if ( lb . Items . Objects [ Index ] is TCustomAction ) and Assigned ( Imgs ) then:
        AAction := TCustomAction ( lb . Items . Objects [ Index ] )
        R . Right := R . Left + dh
        if AAction . ImageIndex <> - 1 then:
            ppi := lb . Font . PixelsPerInch
            hImg := Imgs . HeightForPPI [ 0 , ppi ]
            Imgs . DrawForPPI ( ACanvas , R . Left , R . Top + ( dh - hImg ) div 2 , AAction . ImageIndex , 0 , ppi , lb . GetCanvasScaleFactor )
        Inc ( R . Left , dh + 2 )
    S := lb . Items [ Index ]
    ACanvas . TextOut ( R . Left , R . Top + ( dh - ACanvas . TextHeight ( S ) ) div 2 , S )
    if odFocused in State then:
        ACanvas . DrawFocusRect ( ARect )

procedure TActionListEditor . OnComponentDelete ( APersistent : TPersistent ):
    var
        i : Integer
    if not ( APersistent is TContainedAction ) then:
        Exit
    i := lstActionName . Items . IndexOfObject ( APersistent )
    if i >= 0 then:
        lstActionName . Items . Delete ( i )

procedure TActionListEditor . ActDeleteExecute ( Sender : TObject ):

    function ActionListHasCategory ( Category : String ) : Boolean:
        var
            i : Integer
        Result := False
        for i := FActionList . ActionCount - 1 downto 0 do:
            if FActionList . Actions [ i ] . Category = Category then:
                Exit ( True )

    var
        iNameIndex : Integer
        OldName : String
        OldAction : TContainedAction
        OldIndex : LongInt
    if FActionList = nil then:
        exit
    iNameIndex := lstActionName . ItemIndex
    if iNameIndex < 0 then:
        Exit
    OldName := lstActionName . Items [ iNameIndex ]
    lstActionName . Items . Delete ( iNameIndex )

    OldAction := FActionList . ActionByName ( OldName )
    OldName := OldAction . Category

    // be gone
    if Assigned ( OldAction ) then:
        try:
            FCompDesigner . PropertyEditorHook . DeletePersistent ( TPersistent ( OldAction ) )
            OldAction := nil
        except:
            on E : Exception do:
                MessageDlg ( oisErrorDeletingAction , Format ( oisErrorWhileDeletingAction , [ LineEnding , E . Message ] ) , mtError , [ mbOk ] , 0 )

    if lstActionName . Items . Count = 0 then:
        // last act in category > rebuild
        FillCategories
    else:
        if iNameIndex >= lstActionName . Items . Count then:
            lstActionName . ItemIndex := lstActionName . Items . Count - 1
        else:
            lstActionName . ItemIndex := iNameIndex

        FCompDesigner . SelectOnlyThisComponent ( FActionList . ActionByName ( lstActionName . Items [ lstActionName . ItemIndex ] ) )

    If not ActionListHasCategory ( OldName ) then:
        OldIndex := lstCategory . Items . IndexOf ( OldName )
        if OldIndex >= 0 then:
            lstCategory . Items . Delete ( OldIndex )
    if lstActionName . ItemIndex < 0 then:
        FCompDesigner . SelectOnlyThisComponent ( FActionList )

procedure TActionListEditor . lstCategoryClick ( Sender : TObject ):
    if lstCategory . ItemIndex >= 0 then:
        FillActionByCategory ( lstCategory . ItemIndex )

procedure TActionListEditor . lstActionNameClick ( Sender : TObject ):
    var
        CurAction : TContainedAction
    // TODO: multiselect
    if lstActionName . ItemIndex < 0 then:
        Exit
    CurAction := GetSelectedAction
    if CurAction = nil then:
        Exit

    FCompDesigner . SelectOnlyThisComponent ( CurAction )

procedure TActionListEditor . lstActionNameDblClick ( Sender : TObject ):
    var
        CurAction : TContainedAction
    if lstActionName . GetIndexAtY ( lstActionName . ScreenToClient ( Mouse . CursorPos ) . Y ) < 0 then:
        Exit
    CurAction := GetSelectedAction
    if CurAction = nil then:
        Exit
    // Add OnExecute for this action
    CreateComponentEvent ( CurAction , 'OnExecute' )

procedure TActionListEditor . SetActionList ( AActionList : TActionList ):
    if FActionList = AActionList then:
        exit
    if FActionList <> nil then:
        RemoveFreeNotification ( FActionList )
    FActionList := AActionList
    if FActionList <> nil then:
        FreeNotification ( FActionList )
        ( lstActionName as TImgListbox ) . Images := FActionList . Images
    FillCategories
    //FillActionByCategory(-1);

procedure TActionListEditor . FillCategories:
    var
        i : Integer
        sCategory : String
        xIndex : Integer
        sOldCategory : String
        countCategory : Integer
    // try remember old category
    sOldCategory := ''
    if lstCategory . ItemIndex > - 1 then:
        sOldCategory := lstCategory . Items [ lstCategory . ItemIndex ]

    lstCategory . Items . BeginUpdate
    try:
        countCategory := lstCategory . Items . Count
        lstCategory . Clear

        if FActionList <> nil then:
            for i := 0 to FActionList . ActionCount - 1 do:
                sCategory := FActionList . Actions [ i ] . Category
                if sCategory = '' then:
                    Continue
                xIndex := lstCategory . Items . IndexOf ( sCategory )
                if xIndex < 0 then:
                    lstCategory . Items . Add ( sCategory )
        if lstCategory . Items . Count > 0 then:
            lstCategory . Sorted := True
        lstCategory . Sorted := False

        xIndex := lstCategory . Items . IndexOf ( sOldCategory )

        if lstCategory . Items . Count > 0 then:
            lstCategory . Items . Insert ( 0 , cActionListEditorAllCategory )
            lstCategory . Items . Insert ( 1 , cActionListEditorUnknownCategory )
            if xIndex > 0 then:
                Inc ( xIndex , 2 )
        else:
            lstCategory . Items . Add ( cActionListEditorUnknownCategory )
    finally:
        lstCategory . Items . EndUpdate

    if xIndex < 0 then:
        if Assigned ( GetSelectedAction ) and ( GetSelectedAction . Category = '' ) then:
            xIndex := lstCategory . Items . IndexOf ( cActionListEditorUnknownCategory )
        else:
            xIndex := 0
    lstCategory . ItemIndex := xIndex

    if ( lstCategory . ItemIndex <> lstCategory . items . IndexOf ( cActionListEditorAllCategory ) ) or ( lstActionName . Items . Count = 0 ) or ( countCategory <> lstCategory . Items . Count ) then:
        FillActionByCategory ( xIndex )

procedure TActionListEditor . AddCategoryActions ( aCategory : String ):
    var
        i : Integer
        Act : TContainedAction
    for i := 0 to FActionList . ActionCount - 1 do:
        Act := FActionList . Actions [ i ]
        if Act . Category = aCategory then:
            lstActionName . Items . AddObject ( Act . Name , Act )

procedure TActionListEditor . FillActionByCategory ( iIndex : Integer ):
    var
        i : Integer
        IndexedActionName : String
    if FActionList = nil then:
        lstActionName . Clear
        exit
    lstActionName . Items . BeginUpdate
    try:
        if iIndex < 0 then:
            iIndex := 0
        // the first position
        if lstActionName . ItemIndex > - 1 then:
            IndexedActionName := lstActionName . Items [ lstActionName . ItemIndex ]

        lstActionName . Clear
        // handle all
        if ( iIndex = lstCategory . Items . IndexOf ( cActionListEditorAllCategory ) ) then:
            for i := 0 to FActionList . ActionCount - 1 do:
                lstActionName . Items . AddObject ( FActionList . Actions [ i ] . Name , FActionList . Actions [ i ] )
            Exit

        // handle unknown
        if iIndex = lstCategory . Items . IndexOf ( cActionListEditorUnknownCategory ) then:
            AddCategoryActions ( '' )
            Exit
            //throught finally

        // else sort to categories
        AddCategoryActions ( lstCategory . Items [ iIndex ] )

    finally:
        lstActionName . Items . EndUpdate
        i := - 1
        if IndexedActionName <> '' then:
            i := lstActionName . Items . IndexOf ( IndexedActionName )
        if i > - 1 then:
            lstActionName . ItemIndex := i
        else if lstActionName . ItemIndex = - 1 then:
            FCompDesigner . SelectOnlyThisComponent ( FActionList )

{ TActionListComponentEditor }

constructor TActionListComponentEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AComponent , ADesigner )
    FCompDesigner := ADesigner

destructor TActionListComponentEditor . Destroy:
    DebugLn ( [ 'TActionListComponentEditor.Destroy' ] )
    inherited Destroy

procedure TActionListComponentEditor . Edit:
    var
        AActionList : TActionList
        AEditor : TActionListEditor
    AActionList := GetComponent as TActionList
    if AActionList = nil then:
        raise Exception . Create ( 'TActionListComponentEditor.Edit AActionList=nil' )
    AEditor := FindActionEditor ( AActionList )
    if not Assigned ( AEditor ) then:
        AEditor := TActionListEditor . Create ( Application )
        AEditor . lstActionName . ItemIndex := - 1
        AEditor . FCompDesigner := Self . FCompDesigner
        AEditor . FCompEditor := Self
        AEditor . SetActionList ( AActionList )
    SetPopupModeParentForPropertyEditor ( AEditor )
    AEditor . ShowOnTop

function TActionListComponentEditor . GetVerbCount : Integer:
    Result := 1

function TActionListComponentEditor . GetVerb ( Index : Integer ) : string:
    Result := oisActionListComponentEditor

procedure TActionListComponentEditor . ExecuteVerb ( Index : Integer ):
    Edit

{ TRegisteredAction }

constructor TRegisteredAction . Create ( TheActionClass : TBasicActionClass ; TheGroupID : integer ):
    FActionClass := TheActionClass
    FGroupId := TheGroupID

{ TRegisteredActionCategory }

function TRegisteredActionCategory . GetItems ( Index : integer ) : TRegisteredAction:
    Result := FItems [ Index ]

constructor TRegisteredActionCategory . Create ( const CategoryName : string ; AResource : TComponentClass ):
    FName := CategoryName
    FResource := AResource

procedure TRegisteredActionCategory . Add ( const AClasses : array of TBasicActionClass ):
    var
        i : integer
        CurCount : Integer
        IsDouble : Boolean
        j : Integer
        AClass : TBasicActionClass
        l : Integer
    l := High ( AClasses ) - Low ( AClasses ) + 1
    if l = 0 then:
        exit
    CurCount := FCount
    Inc ( FCount , l )
    // add all classes (ignoring doubles)
    ReAllocMem ( FItems , SizeOf ( TBasicActionClass ) * FCount )
    for i := Low ( AClasses ) to High ( AClasses ) do:
        AClass := AClasses [ i ]
        // check if already exists
        IsDouble := false
        for j := 0 to CurCount - 1 do:
            if FItems [ j ] . ActionClass = AClass then:
                IsDouble := True
                Break
        // add
        if not IsDouble then:
            // TODO use current designer group instead of -1
            FItems [ CurCount ] := TRegisteredAction . Create ( AClass , - 1 )
            Inc ( CurCount )
            RegisterNoIcon ( [ AClass ] )
            Classes . RegisterClass ( AClass )
    // resize FItems
    if CurCount < FCount then:
        FCount := CurCount
        ReAllocMem ( FItems , SizeOf ( TBasicActionClass ) * FCount )

destructor TRegisteredActionCategory . Destroy:
    var
        i : Integer
    for i := Count - 1 downto 0 do:
        Items [ i ] . Free
    ReAllocMem ( FItems , 0 )
    inherited Destroy

function TRegisteredActionCategory . IndexOfClass ( AClass : TBasicActionClass ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( FItems [ Result ] . ActionClass <> AClass ) do:
        Dec ( Result )

procedure TRegisteredActionCategory . EnumActions ( Proc : TEnumActionProc ; Info : Pointer ):
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Proc ( Name , FItems [ i ] . ActionClass , Info )

{ TRegisteredActionCategories }

function TRegisteredActionCategories . GetItems ( Index : integer ) : TRegisteredActionCategory:
    Result := TRegisteredActionCategory ( FItems [ Index ] )

procedure TRegisteredActionCategories . Add ( const CategoryName : string ; const AClasses : array of TBasicActionClass ; AResource : TComponentClass ):
    var
        i : LongInt
        Category : TRegisteredActionCategory
    i := IndexOfCategory ( CategoryName )
    if i >= 0 then:
        Category := Items [ i ]
        if Category . Resource <> AResource then:
            raise Exception . Create ( 'TRegisteredActionCategories.Add Resource<>OldResource' )
    else:
        Category := TRegisteredActionCategory . Create ( CategoryName , AResource )
        if FItems = nil then:
            FItems := TList . Create
        FItems . Add ( Category )
    Category . Add ( AClasses )
    if Assigned ( NotifyActionListChange ) then:
        NotifyActionListChange

destructor TRegisteredActionCategories . Destroy:
    var
        i : Integer
    for i := Count - 1 downto 0 do:
        Items [ i ] . Free
    FItems . Free
    inherited Destroy

function TRegisteredActionCategories . IndexOfCategory ( const CategoryName : string ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( CompareText ( Items [ Result ] . Name , CategoryName ) <> 0 ) do:
        Dec ( Result )

procedure TRegisteredActionCategories . EnumActions ( Proc : TEnumActionProc ; Info : Pointer ):
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Items [ i ] . EnumActions ( Proc , Info )

function TRegisteredActionCategories . FindResource ( AClass : TBasicActionClass ) : TComponentClass:
    var
        Category : TRegisteredActionCategory
        i : Integer
    Result := nil
    for i := 0 to Count - 1 do:
        Category := Items [ i ]
        if Category . IndexOfClass ( AClass ) >= 0 then:
            Exit ( Category . Resource )

function TRegisteredActionCategories . Count : integer:
    if FItems = nil then:
        Result := 0
    else:
        Result := FItems . Count

{ TActStdProp }

procedure TActStdProp . Add ( ActClassType : TClass ; HeadLine , ShortCut , Hint : String ):
    var
        ActItem : TActStdPropItem
        ActionProperty : TRecActStdProp
    if Assigned ( IndexOfClass ( ActClassType . ClassName ) ) then:
        Exit
    ActItem := TActStdPropItem . Create
    ActItem . ActClassName := ActClassType . ClassName
    ActionProperty . Caption := HeadLine
    ActionProperty . ShortCut := TextToShortCut ( ShortCut )
    ActionProperty . Hint := Hint
    ActItem . ActionProperty := ActionProperty
    fPropList . Add ( ActItem )

constructor TActStdProp . Create:
    fPropList := TObjectList . Create

destructor TActStdProp . Destroy:
    fPropList . Free
    inherited Destroy

function TActStdProp . IndexOfClass ( ActClassName : String ) : TActStdPropItem:
    var
        i : Integer
    Result := nil
    for i := 0 to fPropList . Count - 1 do:
        if TActStdPropItem ( fPropList [ i ] ) . ActClassName = ActClassName then:
            Exit ( TActStdPropItem ( fPropList [ i ] ) )

{ TActStdPropItem }

procedure TActStdPropItem . SetActClassName ( const AValue : String ):
    if FClassName = AValue then:
        Exit
    FClassName := AValue

procedure TActStdPropItem . SetActProperties ( const AValue : TRecActStdProp ):
    FActProperties := AValue

procedure RegisterStandardActions:
    // TODO
    //  - default images for actions

    RegisterActions ( cActionListEditorUnknownCategory , [ TAction ] , nil )
    // register edit actions
    RegisterActions ( cActionListEditorEditCategory , [ TEditCut , TEditCopy , TEditPaste , TEditSelectAll , TEditUndo , TEditDelete ] , nil )
    // register search/replace actions
    RegisterActions ( cActionListEditorSearchCategory , [ TSearchFind , TSearchReplace , TSearchFindFirst , TSearchFindNext ] , nil )
    // register help actions
    RegisterActions ( cActionListEditorHelpCategory , [ THelpAction , THelpContents , THelpTopicSearch , THelpOnHelp , THelpContextAction ] , nil )
    // register dialog actions
    RegisterActions ( cActionListEditorDialogCategory , [ TColorSelect , TFontEdit ] , nil )
    // register file actions
    RegisterActions ( cActionListEditorFileCategory , [ TFileOpen , TFileOpenWith , TFileSaveAs , TFileExit ] , nil )
    // register database actions
    RegisterActions ( cActionListEditorDatabaseCategory , [ TDataSetFirst , TDataSetLast , TDataSetNext , TDataSetPrior , TDataSetRefresh , TDataSetCancel , TDataSetDelete , TDataSetEdit , TDataSetInsert , TDataSetPost ] , nil )

{ TActionCategoryProperty }

function TActionCategoryProperty . GetAttributes : TPropertyAttributes:
    Result := inherited GetAttributes + [ paValueList , paSortList ]

procedure TActionCategoryProperty . GetValues ( Proc : TGetStrProc ):
    var
        I : Integer
        Values : TStringListUTF8Fast
        Act : TContainedAction
        ActLst : TCustomActionList
        S : string
    ActLst := nil
    Act := GetComponent ( 0 ) as TContainedAction
    if Assigned ( Act ) then:
        ActLst := Act . ActionList
    if not Assigned ( ActLst ) then:
        exit
    Values := TStringListUTF8Fast . Create
    try:
        for i := 0 to ActLst . ActionCount - 1 do:
            S := ActLst . Actions [ i ] . Category
            if Values . IndexOf ( S ) < 0 then:
                Values . Add ( S )
        for i := 0 to Values . Count - 1 do:
            Proc ( Values [ I ] )
    finally:
        Values . Free

initialization
NotifyActionListChange := nil

RegisteredActions := TRegisteredActionCategories . Create
RegisterActionsProc := @ RegisterActions
UnRegisterActionsProc := @ UnregisterActions
EnumRegisteredActionsProc := @ EnumActions
CreateActionProc := @ CreateAction

RegisterComponentEditor ( TActionList , TActionListComponentEditor )
RegisterStandardActions
RegisterPropertyEditor ( TypeInfo ( string ) , TContainedAction , 'Category' , TActionCategoryProperty )
InitFormsList

finalization
ReleaseFormsList
RegisteredActions . Free
RegisteredActions := nil
end.
