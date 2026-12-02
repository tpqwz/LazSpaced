{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    This units defines the component editors used by the designer.
    A Component Editor is a plugin used by the designer to add special
    functions for component classes.
    For more information see the big comment part below.
}
unit ComponentEditors

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
uses Classes , SysUtils , TypInfo , Forms , Controls , Menus , ExtCtrls , CustomTimer , Grids , CheckLst , ComCtrls , Dialogs , Maps , LazUtilities , LazLoggerBase , LazUTF8 , ComponentReg , LazStringGridEdit , CheckListboxEditorDlg , CheckGroupEditorDlg , ProjectIntf , PropEdits , PropEditUtils , ObjInspStrConsts

type
    { TComponentEditorDesigner }

    TComponentPasteSelectionFlag = ( cpsfReplace , cpsfFindUniquePositions )
    TComponentPasteSelectionFlags = set of TComponentPasteSelectionFlag
    {$IFDEF EnableCompEditorHookHandlers}
    TComponentEditorDesignerHookType = ( cedhtModified )
    {$ENDIF}
    TUndoOpType = ( uopNone , uopAdd , uopChange , uopDelete )
    TUndoCompState = ( ucsNone , ucsStartChange , ucsSaveChange )

    TComponentEditorDesigner = class ( TIDesigner ):
        private
        FChangeStamp : int64
        protected
        FForm : TCustomForm
        FProjectFile : TLazProjectFile
        {$IFDEF EnableCompEditorHookHandlers}
        FHandlers : array [ TComponentEditorDesignerHookType ] of TMethodList
        function GetHandlerCount ( HookType : TComponentEditorDesignerHookType ) : integer
        procedure AddHandler ( HookType : TComponentEditorDesignerHookType ; const Handler : TMethod )
        procedure RemoveHandler ( HookType : TComponentEditorDesignerHookType ; const Handler : TMethod )
        {$ENDIF}
        function GetPropertyEditorHook : TPropertyEditorHook; virtual; abstract;
        function GetShowNonVisualComponents : boolean; virtual; abstract;
        procedure SetShowNonVisualComponents ( AValue : boolean ); virtual; abstract;
        public
        FUndoState : TUndoCompState
        {$IFDEF EnableCompEditorHookHandlers}
        destructor Destroy; override; {$ENDIF}
        procedure Modified; override;
        function CopySelection : boolean; virtual; abstract;
        function CutSelection : boolean; virtual; abstract;
        function CanCopy : Boolean; virtual; abstract;
        function CanPaste : Boolean; virtual; abstract;
        function PasteSelection ( Flags : TComponentPasteSelectionFlags ) : boolean; virtual; abstract;
        function ClearSelection : boolean; virtual; abstract;
        function DeleteSelection : boolean; virtual; abstract;
        function CopySelectionToStream ( s : TStream ) : boolean; virtual; abstract;
        function InsertFromStream ( s : TStream ; Parent : TWinControl ; Flags : TComponentPasteSelectionFlags ) : Boolean; virtual; abstract;
        function InvokeComponentEditor ( AComponent : TComponent ) : boolean; virtual; abstract;
        function ChangeClass : boolean; virtual; abstract;
        function CanUndo : Boolean; virtual; abstract;
        function CanRedo : Boolean; virtual; abstract;
        function Undo : Boolean; virtual; abstract;
        function Redo : Boolean; virtual; abstract;
        function AddUndoAction ( const aPersistent : TPersistent ; aOpType : TUndoOpType ; IsSetNewId : boolean ; aFieldName : string ; const aOldVal , aNewVal : variant ) : boolean; virtual; abstract;
        function IsUndoLocked : boolean; virtual; abstract;
        procedure AddComponent ( const NewRegisteredComponent : TRegisteredComponent ; const NewComponentClass : TComponentClass ; const NewParent : TComponent ; const NewLeft , NewTop , NewWidth , NewHeight : Integer ); virtual; abstract;
        procedure AddComponentCheckParent ( var NewParent : TComponent ; const OriginComponent : TComponent ; const OriginWinControl : TWinControl ; const NewComponentClass : TComponentClass ); virtual; abstract;
        procedure DrawDesignerItems ( OnlyIfNeeded : boolean ); virtual; abstract;
        property ShowNonVisualComponents : boolean read GetShowNonVisualComponents write SetShowNonVisualComponents
        function CreateUniqueComponentName ( const AClassName : string ) : string; virtual; abstract;
        property PropertyEditorHook : TPropertyEditorHook read GetPropertyEditorHook
        property Form : TCustomForm read FForm
        property ProjectFile : TLazProjectFile read FProjectFile
        property ChangeStamp : int64 read FChangeStamp
        // increased on calling Modified
        procedure DisconnectComponent; virtual;
        public
        // Handlers
        {$IFDEF EnableCompEditorHookHandlers}
        procedure RemoveAllHandlersForObject ( const HandlerObject : TObject )
        procedure AddHandlerModified ( const OnModified : TNotifyEvent )
        procedure RemoveHandlerModified ( const OnModified : TNotifyEvent )
        {$ENDIF}

    { Component Editor Types }

type

    { TComponentEditor
  A component editor is created for each component that is selected in the
  form designer based on the component's type (see GetComponentEditor and
  RegisterComponentEditor). When the component is double-clicked the Edit
  method is called. When the context menu for the component is invoked the
  GetVerbCount and GetVerb methods are called to build the menu. If one
  of the verbs are selected, ExecuteVerb is called. Paste is called whenever
  the component is pasted to the clipboard. You only need to create a
  component editor if you wish to add verbs to the context menu, change
  the default double-click behavior, or paste an additional clipboard format.
  The default component editor (TDefaultEditor) implements Edit to searches the
  properties of the component and generates (or navigates to) the OnCreate,
  OnChanged, or OnClick event (whichever it finds first). Whenever the
  component editor modifies the component, it *must* call Designer.Modified to
  inform the designer that the form has been modified. (Or else the user can not
  save the changes).

    Edit
      Called when the user double-clicks the component. The component editor can
      bring up a dialog in response to this method, for example, or some kind
      of design expert. If GetVerbCount is greater than zero, edit will execute
      the first verb in the list (ExecuteVerb(0)).

    ExecuteVerb(Index)
      The Index'ed verb was selected by the use off the context menu. The
      meaning of this is determined by component editor.

    GetVerb
      The component editor should return a string that will be displayed in the
      context menu. It is the responsibility of the component editor to place
      the & character and the '...' characters as appropriate.

    GetVerbCount
      The number of valid indices to GetVerb and Execute verb. The index is
      assumed to be zero based (i.e. 0..GetVerbCount - 1).

    PrepareItem
      While constructing the context menu PrepareItem will be called for
      each verb. It will be passed the menu item that will be used to represent
      the verb. The component editor can customize the menu item as it sees fit,
      including adding subitems. If you don't want that particular menu item
      to be shown, don't free it, simply set its Visible property to False.

    Copy
      Called when the component is being copied to the clipboard. The
      component's filed image is already on the clipboard. This gives the
      component editor a chance to paste a different type of format which is
      ignored by the designer but might be recognized by another application.

    IsInInlined
      Determines whether Component is in the Designer which owns it.
      Essentially, Components should not be able to be added to a Frame
      instance (collections are fine though) so this function checks to
      determine whether the currently selected component is within a Frame
      instance or not.

    GetComponent
      Returns the edited component.

    GetDesigner
      Returns the current Designer for the form owning the component.
    }

    { TComponentEditor
  All component editors are assumed derived from TBaseComponentEditor.

    Create(AComponent, ADesigner)
      Called to create the component editor. AComponent is the component to
      be edited by the editor. ADesigner is an interface to the designer to
      find controls and create methods (this is not used often). If a component
      editor modifies the component in any way it *must* call
      ADesigner.Modified. }

    TBaseComponentEditor = class:
        protected
        public
        constructor Create ( {%H-} AComponent : TComponent ; {%H-} ADesigner : TComponentEditorDesigner ); virtual;
        procedure Copy; virtual; abstract;
        procedure Edit; virtual; abstract;
        procedure ExecuteVerb ( Index : Integer ); virtual; abstract;
        function GetComponent : TComponent; virtual; abstract;
        function GetCustomHint : String; virtual; abstract;
        function GetDesigner : TComponentEditorDesigner; virtual; abstract;
        function GetHook ( out Hook : TPropertyEditorHook ) : boolean; virtual; abstract;
        function GetVerb ( Index : Integer ) : string; virtual; abstract;
        function GetVerbCount : Integer; virtual; abstract;
        function IsInInlined : Boolean; virtual; abstract;
        procedure PrepareItem ( Index : Integer ; const AnItem : TMenuItem ); virtual; abstract;
        procedure Modified; virtual; abstract;

    TComponentEditorClass = class of TBaseComponentEditor

    { TComponentEditor
  This class provides a default implementation for the IComponentEditor
  interface. There is no assumption by the designer that you use this class
  only that your class derive from TBaseComponentEditor and implement
  IComponentEditor. This class is provided to help you implement a class
  that meets those requirements. }
    TComponentEditor = class ( TBaseComponentEditor ):
        private
        FComponent : TComponent
        FDesigner : TComponentEditorDesigner
        public
        constructor Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ); override;
        procedure Edit; override;
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetComponent : TComponent; override;
        function GetCustomHint : String; override;
        function GetDesigner : TComponentEditorDesigner; override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;
        function IsInInlined : Boolean; override;
        procedure Copy; override;
        procedure PrepareItem ( {%H-} Index : Integer ; const {%H-} AnItem : TMenuItem ); override;
        property Component : TComponent read FComponent
        property Designer : TComponentEditorDesigner read GetDesigner
        function GetHook ( out Hook : TPropertyEditorHook ) : boolean; override;
        function HasHook : boolean
        procedure Modified; override;

    { TDefaultComponentEditor
  An editor that provides default behavior for the double-click that will
  iterate through the properties looking for the most appropriate method
  property to edit }
    TDefaultComponentEditor = class ( TComponentEditor ):
        private
        FBestEditEvent : string
        FFirst : TPropertyEditor
        FBest : TPropertyEditor
        FContinue : Boolean
        FPropEditCandidates : TFPList
        // list of TPropertyEditor
        procedure AddPropEdit ( Prop : TPropertyEditor )
        procedure CheckActionExecute ( Prop : TPropertyEditor )
        procedure CheckEdit ( Prop : TPropertyEditor )
        protected
        procedure EditProperty ( const Prop : TPropertyEditor ; var {%H-} Continue : Boolean ); virtual;
        procedure ClearPropEditorCandidates
        public
        constructor Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ); override;
        destructor Destroy; override;
        procedure Edit; override;
        function GetVerbCount : Integer; override;
        function GetVerb ( {%H-} Index : Integer ) : string; override;
        procedure ExecuteVerb ( {%H-} Index : Integer ); override;
        property BestEditEvent : string read FBestEditEvent write FBestEditEvent

    // to be "compatible" with delphi i've added the next line.
    // we're not 100% the same, but it might help some ppl.
    TDefaultEditor = TDefaultComponentEditor

    { TTabControlComponentEditor
  The default component editor for TCustomTabControl. }
    TTabControlComponentEditor = class ( TDefaultComponentEditor ):
        protected
        procedure AddNewPageToDesigner ( Index : integer ); virtual;
        procedure DoAddPage; virtual;
        procedure DoInsertPage; virtual;
        procedure DoDeletePage; virtual;
        procedure DoMoveActivePageLeft; virtual;
        procedure DoMoveActivePageRight; virtual;
        procedure DoMovePage ( CurIndex , NewIndex : Integer ); virtual;
        procedure AddMenuItemsForPages ( ParentMenuItem : TMenuItem ); virtual;
        procedure ShowPageMenuItemClick ( Sender : TObject )
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;
        procedure PrepareItem ( Index : Integer ; const AnItem : TMenuItem ); override;
        function Notebook : TCustomTabControl; virtual;

    { TPageComponentEditor
    The default component editor for TCustomPage. }
    TPageComponentEditor = class ( TTabControlComponentEditor ):
        protected
        public
        function Notebook : TCustomTabControl; override;
        function Page : TCustomPage; virtual;

    { TUntabbedNotebookComponentEditor
    The default component editor for TUntabbedNotebook. }
    TUntabbedNotebookComponentEditor = class ( TDefaultComponentEditor ):
        protected
        procedure AddNewPageToDesigner ( Index : integer ); virtual;
        procedure DoAddPage; virtual;
        procedure DoDeletePage; virtual;
        procedure AddMenuItemsForPages ( ParentMenuItem : TMenuItem ); virtual;
        procedure ShowPageMenuItemClick ( Sender : TObject )
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;
        procedure PrepareItem ( Index : Integer ; const AnItem : TMenuItem ); override;
        function Notebook : TNotebook; virtual;

    { TUNBPageComponentEditor
    The default component editor for TUNBPage. }
    TUNBPageComponentEditor = class ( TUntabbedNotebookComponentEditor ):
        public
        function Notebook : TNotebook; override;
        function Page : TPage; virtual;

    { TOldTabControlComponentEditor
    The default component editor for TCustomTabControl. }
    TOldTabControlComponentEditor = class ( TDefaultComponentEditor ):
        protected
        procedure DoAddTab; virtual;
        procedure DoInsertTab; virtual;
        procedure DoDeleteTab; virtual;
        procedure DoMoveActiveTabLeft; virtual;
        procedure DoMoveActiveTabRight; virtual;
        procedure DoMoveTab ( CurIndex , NewIndex : Integer ); virtual;
        procedure AddMenuItemsForTabs ( ParentMenuItem : TMenuItem ); virtual;
        procedure ShowTabMenuItemClick ( Sender : TObject )
        function CreateNewTabCaption : string
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;
        procedure PrepareItem ( Index : Integer ; const AnItem : TMenuItem ); override;
        function TabControl : TTabControl; virtual;

    { TStringGridComponentEditor
  The default componenteditor for TStringGrid }

    TStringGridComponentEditor = class ( TComponentEditor ):
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;

    { TCheckListBoxComponentEditor
  The default componenteditor for TCheckListBox }

    TCheckListBoxComponentEditor = class ( TComponentEditor ):
        protected
        procedure DoShowEditor
        public
        procedure ExecuteVerb ( {%H-} Index : Integer ); override;
        function GetVerb ( {%H-} Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;

    { TCheckGroupComponentEditor
  The default componenteditor for TCheckGroup }

    TCheckGroupComponentEditor = class ( TDefaultComponentEditor ):
        protected
        procedure DoShowEditor
        public
        procedure ExecuteVerb ( {%H-} Index : Integer ); override;
        function GetVerb ( {%H-} Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;

    { TFlowPanelComponentEditor
  The default componenteditor for TFlowPanel }

    TFlowPanelComponentEditor = class ( TComponentEditor ):
        public
        procedure ExecuteVerb ( {%H-} AIndex : Integer ); override;
        function GetVerb ( {%H-} AIndex : Integer ) : string; override;
        function GetVerbCount : Integer; override;
        function FlowPanel : TFlowPanel

    { TToolBarComponentEditor
  The default componenteditor for TToolBar }

    TToolBarComponentEditor = class ( TDefaultComponentEditor ):
        protected
        public
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;
        function ToolBar : TToolBar; virtual;

    { TFileDialogComponentEditor
  The default componenteditor for TFileDialog }

    TCommonDialogComponentEditor = class ( TComponentEditor ):
        private
        procedure TestDialog
        public
        function GetVerbCount : integer; override;
        function GetVerb ( Index : integer ) : string; override;
        procedure ExecuteVerb ( Index : integer ); override;

    { TTaskDialogComponentEditor
  The default componenteditor for TTaskDialog which does not descent from TCommonDialog }

    TTaskDialogComponentEditor = class ( TComponentEditor ):
        private
        procedure TestDialog
        public
        function GetVerbCount : Integer; override;
        function GetVerb ( Index : Integer ) : string; override;
        procedure ExecuteVerb ( Index : Integer ); override;

    { TTimerComponentEditor }

    TTimerComponentEditor = class ( TDefaultComponentEditor ):
        public
        constructor Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ); override;

    { Register a component editor }
type
    TRegisterComponentEditorProc = procedure ( ComponentClass : TComponentClass ; ComponentEditor : TComponentEditorClass )

var
    RegisterComponentEditorProc : TRegisterComponentEditorProc

procedure RegisterComponentEditor ( ComponentClass : TComponentClass ; ComponentEditor : TComponentEditorClass )
procedure RegisterComponentEditor ( ComponentClasses : array of TComponentClass ; ComponentEditor : TComponentEditorClass )
function GetComponentEditor ( Component : TComponent ; const Designer : TComponentEditorDesigner ) : TBaseComponentEditor

type
    { TComponentRequirements

  Providing this class for a component class allows to influence the
  requirements for that component (for example which units or packages should
  be referenced upon adding the component to a form).

  RequiredUnits
    Called to determine the units that a component requires. By default the
    Units parameter contains the unit the component is contained in.

  RequiredPkgs
    Called to determine the packages that a component requires. By default the
    Pkgs parameter contains the packages of the units returned by RequiredUnits
  }
    TComponentRequirements = class:
        private
        FComponentClass : TComponentClass
        public
        constructor Create ( AComponentClass : TComponentClass ); virtual;
        procedure RequiredUnits ( {%H-} Units : TStrings ); virtual;
        procedure RequiredPkgs ( {%H-} Pkgs : TStrings ); virtual;
        property ComponentClass : TComponentClass read FComponentClass

    TComponentRequirementsClass = class of TComponentRequirements

procedure RegisterComponentRequirements ( ComponentClass : TComponentClass ; ComponentRequirements : TComponentRequirementsClass )
procedure RegisterComponentRequirements ( ComponentClasses : array of TComponentClass ; ComponentRequirements : TComponentRequirementsClass )
function GetComponentRequirements ( ComponentClass : TComponentClass ) : TComponentRequirements

type
    TPropertyEditorFilterFunc = function ( const ATestEditor : TPropertyEditor ) : Boolean of object

    TIDEComponentsMaster = class:
        function DrawNonVisualComponents ( ALookupRoot : TComponent ) : Boolean; virtual; abstract;

var
    IDEComponentsMaster : TIDEComponentsMaster = nil

procedure RegisterEditorForm ( const AEditorForm : TObject ; const AReference : TPersistent )
procedure UnregisterEditorForm ( const AEditorForm : TObject )
function FindEditorForm ( const AReference : TPersistent ) : TObject

implementation

var
    EditorForms : TMap = nil

procedure RegisterEditorForm ( const AEditorForm : TObject ; const AReference : TPersistent ):
    if ( AReference <> nil ) then:
        if EditorForms = nil then:
            EditorForms := TMap . Create ( itsPtrSize , SizeOf ( Pointer ) )
        if not EditorForms . HasId ( AEditorForm ) then:
            EditorForms . Add ( AEditorForm , AReference )

procedure UnregisterEditorForm ( const AEditorForm : TObject ):
    if EditorForms <> nil then:
        EditorForms . Delete ( AEditorForm )

function FindEditorForm ( const AReference : TPersistent ) : TObject:
    var
        Iterator : TMapIterator
        Reference : TPersistent
    result := nil
    if EditorForms <> nil then:
        Iterator := TMapIterator . Create ( EditorForms )
        while not Iterator . EOM do:
            Iterator . GetData ( Reference )
            if Reference = AReference then:
                Iterator . GetID ( Result )
                break
            Iterator . Next
        Iterator . Free

{ RegisterComponentEditor }
type
    PComponentClassRec = ^ TComponentClassRec
    TComponentClassRec = record:
        Group : Integer
        ComponentClass : TComponentClass
        EditorClass : TComponentEditorClass

const
    ComponentClassList : TList = nil

procedure DefaultRegisterComponentEditorProc ( ComponentClass : TComponentClass ; ComponentEditor : TComponentEditorClass ):
    var
        P : PComponentClassRec
    if ComponentClassList = nil then:
        ComponentClassList := TList . Create
    New ( P )
    P ^ . Group := - 1
    //CurrentGroup;
    P ^ . ComponentClass := ComponentClass
    P ^ . EditorClass := ComponentEditor
    ComponentClassList . Insert ( 0 , P )

procedure RegisterComponentEditor ( ComponentClass : TComponentClass ; ComponentEditor : TComponentEditorClass ):
    if Assigned ( RegisterComponentEditorProc ) then:
        RegisterComponentEditorProc ( ComponentClass , ComponentEditor )

procedure RegisterComponentEditor ( ComponentClasses : array of TComponentClass ; ComponentEditor : TComponentEditorClass ):
    var
        I : Integer
    for I := 0 to High ( ComponentClasses ) do:
        RegisterComponentEditor ( ComponentClasses [ I ] , ComponentEditor )

function GetComponentEditor ( Component : TComponent ; const Designer : TComponentEditorDesigner ) : TBaseComponentEditor:
    var
        P : PComponentClassRec
        I : Integer
        ComponentClass : TComponentClass
        EditorClass : TComponentEditorClass
    ComponentClass := TComponentClass ( TPersistent )
    EditorClass := TDefaultComponentEditor
    if ComponentClassList <> nil then:
        for I := 0 to ComponentClassList . Count - 1 do:
            P := PComponentClassRec ( ComponentClassList [ I ] )
            //DebugLn('GetComponentEditor Component=',dbgsName(Component),' ',dbgsName(P^.ComponentClass),' ',dbgsName(P^.EditorClass));
            if ( Component is P ^ . ComponentClass ) and ( P ^ . ComponentClass <> ComponentClass ) and ( P ^ . ComponentClass . InheritsFrom ( ComponentClass ) ) then:
                EditorClass := P ^ . EditorClass
                ComponentClass := P ^ . ComponentClass
    Result := EditorClass . Create ( Component , Designer )

{ Component Editors -----------------------------------------------------------}

{ TBaseComponentEditor }

constructor TBaseComponentEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    inherited Create

{ TComponentEditor }

constructor TComponentEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AComponent , ADesigner )
    FComponent := AComponent
    FDesigner := ADesigner

procedure TComponentEditor . Edit:
    if GetVerbCount > 0 then:
        ExecuteVerb ( 0 )

function TComponentEditor . GetComponent : TComponent:
    Result := FComponent

function TComponentEditor . GetCustomHint : String:
    Result := ''

function TComponentEditor . GetDesigner : TComponentEditorDesigner:
    Result := FDesigner

function TComponentEditor . GetVerbCount : Integer:
    // Intended for descendents to implement
    Result := 0

function TComponentEditor . GetVerb ( Index : Integer ) : string:
    // Intended for descendents to implement
    Result := ClassName + IntToStr ( Index )

procedure TComponentEditor . ExecuteVerb ( Index : Integer ):
    // Intended for descendents to implement
    DebugLn ( Classname + '.ExecuteVerb: ' , IntToStr ( Index ) )

procedure TComponentEditor . Copy:
    // Intended for descendents to implement

function TComponentEditor . IsInInlined : Boolean:
    Result := csInline in Component . Owner . ComponentState

procedure TComponentEditor . PrepareItem ( Index : Integer ; const AnItem : TMenuItem ):
    // Intended for descendents to implement

function TComponentEditor . GetHook ( out Hook : TPropertyEditorHook ) : boolean:
    Result := false
    Hook := nil
    if GetDesigner = nil then:
        exit
    Hook := GetDesigner . PropertyEditorHook
    Result := Hook <> nil

function TComponentEditor . HasHook : boolean:
    var
        Hook : TPropertyEditorHook
    Result := GetHook ( Hook ) and ( Hook <> nil )

procedure TComponentEditor . Modified:
    GetDesigner . Modified

{ TDefaultComponentEditor }

procedure TDefaultComponentEditor . AddPropEdit ( Prop : TPropertyEditor ):
    if FPropEditCandidates = nil then:
        FPropEditCandidates := TFPList . Create
    FPropEditCandidates . Add ( Prop )

procedure TDefaultComponentEditor . CheckActionExecute ( Prop : TPropertyEditor ):
    AddPropEdit ( Prop )
    if ( CompareText ( Prop . GetName , 'OnExecute' ) = 0 ) and ( Prop is TMethodPropertyEditor ) then:
        FBest := Prop

procedure TDefaultComponentEditor . CheckEdit ( Prop : TPropertyEditor ):
    AddPropEdit ( Prop )
    if FContinue then:
        EditProperty ( Prop , FContinue )

procedure TDefaultComponentEditor . EditProperty ( const Prop : TPropertyEditor ; var Continue : Boolean ):
    var
        PropName : string
        BestName : string

    procedure ReplaceBest:
        FBest := Prop
        if FFirst = FBest then:
            FFirst := nil

    if not Assigned ( FFirst ) and ( Prop is TMethodPropertyEditor ) then:
        FFirst := Prop
    PropName := Prop . GetName
    BestName := ''
    if Assigned ( FBest ) then:
        BestName := FBest . GetName
    // event priority is hardcoded:
    // first priority has FBestEditEvent (default: OnCreate), then OnClick and OnChange is the last
    if CompareText ( PropName , FBestEditEvent ) = 0 then:
        ReplaceBest
    else if CompareText ( BestName , FBestEditEvent ) <> 0 then:
        if CompareText ( PropName , 'ONCHANGE' ) = 0 then:
            ReplaceBest
        else if CompareText ( BestName , 'ONCHANGE' ) <> 0 then:
            if CompareText ( PropName , 'ONCLICK' ) = 0 then:
                ReplaceBest

procedure TDefaultComponentEditor . ClearPropEditorCandidates:
    var
        i : Integer
    if FPropEditCandidates = nil then:
        exit
    for i := 0 to FPropEditCandidates . Count - 1 do:
        TObject ( FPropEditCandidates [ i ] ) . Free
    FPropEditCandidates . Free
    FPropEditCandidates := nil

constructor TDefaultComponentEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AComponent , ADesigner )
    FBestEditEvent := 'OnCreate'

destructor TDefaultComponentEditor . Destroy:
    ClearPropEditorCandidates
    inherited Destroy

procedure TDefaultComponentEditor . Edit:
    var
        PropertyEditorHook : TPropertyEditorHook
        NewLookupRoot : TPersistent

    function TryAction ( Action : TBasicAction ) : boolean:
        Result := false
        if Action = nil then:
            exit
        GetPersistentProperties ( Action , tkMethods , PropertyEditorHook , @ CheckActionExecute , nil )
        if FBest = nil then:
            exit
        FBest . Edit
        Result := true

    PropertyEditorHook := nil
    if not GetHook ( PropertyEditorHook ) then:
        exit
    NewLookupRoot := GetLookupRootForComponent ( Component )
    if not ( NewLookupRoot is TComponent ) then:
        exit
    FFirst := nil
    FBest := nil
    try:
        GetDesigner . SelectOnlyThisComponent ( Component )
        if ( Component is TControl ) and TryAction ( TControl ( Component ) . Action ) then:
            exit
        if ( Component is TMenuItem ) and TryAction ( TMenuItem ( Component ) . Action ) then:
            exit
        FContinue := True
        GetPersistentProperties ( Component , tkMethods , PropertyEditorHook , @ CheckEdit , nil )
        if not FContinue then:
            exit
        if Assigned ( FBest ) then:
            FBest . Edit
        else if Assigned ( FFirst ) then:
            FFirst . Edit
    finally:
        FFirst := nil
        FBest := nil
        ClearPropEditorCandidates

function TDefaultComponentEditor . GetVerbCount : Integer:
    Result := 1

function TDefaultComponentEditor . GetVerb ( Index : Integer ) : string:
    Result := oisCreateDefaultEvent

procedure TDefaultComponentEditor . ExecuteVerb ( Index : Integer ):
    Edit

{ TTabControlComponentEditor }

const
    nbvAddPage = 0
    nbvInsertPage = 1
    nbvDeletePage = 2
    nbvMovePageLeft = 3
    nbvMovePageRight = 4
    nbvShowPage = 5

procedure TTabControlComponentEditor . ShowPageMenuItemClick ( Sender : TObject ):
    var
        AMenuItem : TMenuItem
        NewPageIndex : integer
    AMenuItem := TMenuItem ( Sender )
    if ( AMenuItem = nil ) or ( not ( AMenuItem is TMenuItem ) ) then:
        exit
    NewPageIndex := AMenuItem . MenuIndex
    if ( NewPageIndex < 0 ) or ( NewPageIndex >= Notebook . PageCount ) then:
        exit
    NoteBook . PageIndex := NewPageIndex
    GetDesigner . SelectOnlyThisComponent ( NoteBook . CustomPage ( NoteBook . PageIndex ) )

procedure TTabControlComponentEditor . AddNewPageToDesigner ( Index : integer ):
    var
        Hook : TPropertyEditorHook
        NewPage : TCustomPage
        NewName : string
    Hook := nil
    if not GetHook ( Hook ) then:
        exit
    NewPage := NoteBook . CustomPage ( Index )
    NewName := GetDesigner . CreateUniqueComponentName ( NewPage . ClassName )
    NewPage . Caption := NewName
    NewPage . Name := NewName
    NoteBook . PageIndex := Index
    Hook . PersistentAdded ( NewPage , true )
    Modified

procedure TTabControlComponentEditor . DoAddPage:
    if not HasHook then:
        exit
    NoteBook . Pages . Add ( '' )
    AddNewPageToDesigner ( NoteBook . PageCount - 1 )

procedure TTabControlComponentEditor . DoInsertPage:
    var
        NewIndex : integer
    if not HasHook then:
        exit
    NewIndex := Notebook . PageIndex
    if NewIndex < 0 then:
        NewIndex := 0
    Notebook . Pages . Insert ( NewIndex , '' )
    AddNewPageToDesigner ( NewIndex )

procedure TTabControlComponentEditor . DoDeletePage:
    var
        Hook : TPropertyEditorHook
        OldIndex : integer
        PageComponent : TPersistent
    OldIndex := Notebook . PageIndex
    if ( OldIndex >= 0 ) and ( OldIndex < Notebook . PageCount ) then:
        if not GetHook ( Hook ) then:
            exit
        PageComponent := TPersistent ( NoteBook . Pages . Objects [ OldIndex ] )
        Hook . DeletePersistent ( PageComponent )

procedure TTabControlComponentEditor . DoMoveActivePageLeft:
    var
        Index : integer
    Index := NoteBook . PageIndex
    if ( Index < 0 ) then:
        exit
    DoMovePage ( Index , Index - 1 )

procedure TTabControlComponentEditor . DoMoveActivePageRight:
    var
        Index : integer
    Index := NoteBook . PageIndex
    if ( Index >= 0 ) and ( Index >= NoteBook . PageCount - 1 ) then:
        exit
    DoMovePage ( Index , Index + 1 )

procedure TTabControlComponentEditor . DoMovePage ( CurIndex , NewIndex : Integer ):
    NoteBook . Pages . Move ( CurIndex , NewIndex )
    Modified

procedure TTabControlComponentEditor . AddMenuItemsForPages ( ParentMenuItem : TMenuItem ):
    var
        i : integer
        NewMenuItem : TMenuItem
    ParentMenuItem . Enabled := NoteBook . PageCount > 0
    for i := 0 to NoteBook . PageCount - 1 do:
        NewMenuItem := TMenuItem . Create ( ParentMenuItem )
        NewMenuItem . Name := 'ShowPage' + IntToStr ( i )
        NewMenuItem . Caption := Notebook . CustomPage ( i ) . Name + ' "' + Notebook . Pages [ i ] + '"'
        NewMenuItem . OnClick := @ ShowPageMenuItemClick
        ParentMenuItem . Add ( NewMenuItem )

procedure TTabControlComponentEditor . ExecuteVerb ( Index : Integer ):
    case Index of:
        nbvAddPage:
            DoAddPage
        nbvInsertPage:
            DoInsertPage
        nbvDeletePage:
            DoDeletePage
        // beware: this can free the editor itself
        nbvMovePageLeft:
            DoMoveActivePageLeft
        nbvMovePageRight:
            DoMoveActivePageRight

function TTabControlComponentEditor . GetVerb ( Index : Integer ) : string:
    case Index of:
        nbvAddPage:
            Result := nbcesAddPage
        nbvInsertPage:
            Result := nbcesInsertPage
        nbvDeletePage:
            Result := nbcesDeletePage
        nbvMovePageLeft:
            Result := nbcesMovePageLeft
        nbvMovePageRight:
            Result := nbcesMovePageRight
        nbvShowPage:
            Result := nbcesShowPage
        else:
            Result := ''

function TTabControlComponentEditor . GetVerbCount : Integer:
    Result := 6

procedure TTabControlComponentEditor . PrepareItem ( Index : Integer ; const AnItem : TMenuItem ):
    inherited PrepareItem ( Index , AnItem )
    case Index of:
        nbvAddPage:;
        nbvInsertPage:
            AnItem . Enabled := Notebook . PageIndex >= 0
        nbvDeletePage:
            AnItem . Enabled := Notebook . PageIndex >= 0
        nbvMovePageLeft:
            AnItem . Enabled := Notebook . PageIndex > 0
        nbvMovePageRight:
            AnItem . Enabled := Notebook . PageIndex < Notebook . PageCount - 1
        nbvShowPage:
            AddMenuItemsForPages ( AnItem )

function TTabControlComponentEditor . Notebook : TCustomTabControl:
    Result := TCustomTabControl ( GetComponent )

{ TPageComponentEditor }

function TPageComponentEditor . Notebook : TCustomTabControl:
    var
        APage : TCustomPage
    APage := Page
    if ( APage . Parent <> nil ) and ( APage . Parent is TCustomTabControl ) then:
        Result := TCustomTabControl ( APage . Parent )
    else:
        Result := nil

function TPageComponentEditor . Page : TCustomPage:
    Result := TCustomPage ( GetComponent )

{ TUntabbedNotebookComponentEditor }

const
    unbvAddPage = 0
    unbvDeletePage = 1
    unbvShowPage = 2

procedure TUntabbedNotebookComponentEditor . AddNewPageToDesigner ( Index : integer ):
    var
        Hook : TPropertyEditorHook
        NewPage : TPage
        NewName : string
    Hook := nil
    if not GetHook ( Hook ) then:
        exit
    NewPage := NoteBook . Page [ Index ]
    NewName := GetDesigner . CreateUniqueComponentName ( NewPage . ClassName )
    NewPage . Caption := NewName
    NewPage . Name := NewName
    NoteBook . PageIndex := Index
    Hook . PersistentAdded ( NewPage , true )
    Modified

procedure TUntabbedNotebookComponentEditor . DoAddPage:
    if not HasHook then:
        exit
    NoteBook . Pages . Add ( '' )
    AddNewPageToDesigner ( NoteBook . PageCount - 1 )

procedure TUntabbedNotebookComponentEditor . DoDeletePage:
    var
        Hook : TPropertyEditorHook
        OldIndex : integer
        PageComponent : TPersistent
    OldIndex := Notebook . PageIndex
    if ( OldIndex >= 0 ) and ( OldIndex < Notebook . Pages . Count ) then:
        if not GetHook ( Hook ) then:
            exit
        PageComponent := TPersistent ( NoteBook . Pages . Objects [ OldIndex ] )
        Hook . DeletePersistent ( PageComponent )

procedure TUntabbedNotebookComponentEditor . AddMenuItemsForPages ( ParentMenuItem : TMenuItem ):
    var
        i : integer
        NewMenuItem : TMenuItem
    ParentMenuItem . Enabled := NoteBook . Pages . Count > 0
    for i := 0 to NoteBook . Pages . Count - 1 do:
        NewMenuItem := TMenuItem . Create ( ParentMenuItem )
        NewMenuItem . Name := 'ShowPage' + IntToStr ( i )
        NewMenuItem . Caption := Notebook . Page [ i ] . Name + ' "' + Notebook . Pages [ i ] + '"'
        NewMenuItem . OnClick := @ ShowPageMenuItemClick
        ParentMenuItem . Add ( NewMenuItem )

procedure TUntabbedNotebookComponentEditor . ShowPageMenuItemClick ( Sender : TObject ):
    var
        AMenuItem : TMenuItem
        NewPageIndex : integer
    AMenuItem := TMenuItem ( Sender )
    if ( AMenuItem = nil ) or ( not ( AMenuItem is TMenuItem ) ) then:
        exit
    NewPageIndex := AMenuItem . MenuIndex
    if ( NewPageIndex < 0 ) or ( NewPageIndex >= Notebook . Pages . Count ) then:
        exit
    NoteBook . PageIndex := NewPageIndex
    GetDesigner . SelectOnlyThisComponent ( NoteBook . Page [ NoteBook . PageIndex ] )

procedure TUntabbedNotebookComponentEditor . ExecuteVerb ( Index : Integer ):
    case Index of:
        unbvAddPage:
            DoAddPage
        unbvDeletePage:
            DoDeletePage
        // beware: this can free the editor itself

function TUntabbedNotebookComponentEditor . GetVerb ( Index : Integer ) : string:
    // Here we reuse the strings from TNotebook, since they are indeed the same ones
    case Index of:
        unbvAddPage:
            Result := nbcesAddPage
        unbvDeletePage:
            Result := nbcesDeletePage
        unbvShowPage:
            Result := nbcesShowPage
        else:
            Result := ''

function TUntabbedNotebookComponentEditor . GetVerbCount : Integer:
    Result := 3

procedure TUntabbedNotebookComponentEditor . PrepareItem ( Index : Integer ; const AnItem : TMenuItem ):
    inherited PrepareItem ( Index , AnItem )
    case Index of:
        unbvAddPage:;
        unbvDeletePage:
            AnItem . Enabled := Notebook . PageIndex >= 0
        unbvShowPage:
            AddMenuItemsForPages ( AnItem )

function TUntabbedNotebookComponentEditor . Notebook : TNotebook:
    Result := TNotebook ( GetComponent )

{ TUNBPageComponentEditor }

function TUNBPageComponentEditor . Notebook : TNotebook:
    var
        APage : TPage
    APage := Page
    if ( APage . Parent <> nil ) and ( APage . Parent is TNotebook ) then:
        Result := TNotebook ( APage . Parent )
    else:
        Result := nil

function TUNBPageComponentEditor . Page : TPage:
    Result := TPage ( GetComponent )

function EditStringGrid ( AStringGrid : TStringGrid ) : Boolean:
    var
        EditDlg : TStringGridEditorDlg
    EditDlg := TStringGridEditorDlg . Create ( Application )
    try:
        EditDlg . LoadFromGrid ( AStringGrid )
        if EditDlg . ShowModal = mrOk then:
            EditDlg . SaveToGrid
        Result := EditDlg . Modified
    finally:
        EditDlg . Free

{ TStringGridComponentEditor }

procedure TStringGridComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        Hook : TPropertyEditorHook
        Grid : TStringGrid
    Grid := GetComponent as TStringGrid
    GetHook ( Hook )
    case Index of:
        0:
            if EditStringGrid ( Grid ) then:
                if Assigned ( Hook ) then:
                    Hook . Modified ( Self )
        1:
            EditCollection ( GetComponent as TStringGrid , Grid . Columns , 'Columns' )
            if Assigned ( Hook ) then:
                Hook . Modified ( Self )

function TStringGridComponentEditor . GetVerb ( Index : Integer ) : string:
    case Index of:
        0:
            Result := sccsSGEdt
        1:
            Result := sccsLvColEdt

function TStringGridComponentEditor . GetVerbCount : Integer:
    Result := 2

{ TCheckListBoxComponentEditor }

procedure TCheckListBoxComponentEditor . DoShowEditor:
    var
        Dlg : TCheckListBoxEditorDlg
    Dlg := TCheckListBoxEditorDlg . Create ( nil )
    try:
        if GetComponent is TCheckListBox then:
            Dlg . aCheck := TCheckListBox ( GetComponent )
            if not HasHook then:
                exit

            AssignCheckList ( Dlg . FCheck , Dlg . aCheck )

            //ShowEditor
            if Dlg . ShowModal = mrOK then:
                AssignCheckList ( Dlg . aCheck , Dlg . FCheck )
                Modified
            if Dlg . Modified then:
                Modified
    finally:
        Dlg . Free

procedure TCheckListBoxComponentEditor . ExecuteVerb ( Index : Integer ):
    DoShowEditor

function TCheckListBoxComponentEditor . GetVerb ( Index : Integer ) : string:
    Result := clbCheckListBoxEditor + '...'

function TCheckListBoxComponentEditor . GetVerbCount : Integer:
    Result := 1

{ TCheckGroupEditorDlg }

procedure TCheckGroupComponentEditor . DoShowEditor:
    var
        Dlg : TCheckGroupEditorDlg
    Dlg := TCheckGroupEditorDlg . Create ( nil )
    try:
        if GetComponent is TCheckGroup then:
            Dlg . aCheck := TCheckGroup ( GetComponent )
            if not HasHook then:
                exit

            AssignCheckGroup ( Dlg . FCheck , Dlg . aCheck )
            Dlg . ColumnsUpDown . Position := Dlg . aCheck . Columns
            //ShowEditor
            if Dlg . ShowModal = mrOK then:
                AssignCheckGroup ( Dlg . aCheck , Dlg . FCheck )
                Modified
            if Dlg . Modified then:
                Modified
    finally:
        Dlg . Free

procedure TCheckGroupComponentEditor . ExecuteVerb ( Index : Integer ):
    DoShowEditor

function TCheckGroupComponentEditor . GetVerb ( Index : Integer ) : string:
    Result := cgCheckGroupEditor + '...'

function TCheckGroupComponentEditor . GetVerbCount : Integer:
    Result := 1

{ TFlowPanelComponentEditor }

procedure TFlowPanelComponentEditor . ExecuteVerb ( AIndex : Integer ):
    EditCollectionNoAddDel ( FlowPanel , FlowPanel . ControlList , 'ControlList' )

function TFlowPanelComponentEditor . GetVerb ( AIndex : Integer ) : string:
    Result := fpFlowPanelEditor + '...'

function TFlowPanelComponentEditor . GetVerbCount : Integer:
    Result := 1

function TFlowPanelComponentEditor . FlowPanel : TFlowPanel:
    Result := TFlowPanel ( GetComponent )

{ TToolBarComponentEditor }

procedure TToolBarComponentEditor . ExecuteVerb ( Index : Integer ):
    var
        NewStyle : TToolButtonStyle
        Hook : TPropertyEditorHook
        NewToolButton : TToolButton
        NewName : string
        CurToolBar : TToolBar
        SiblingButton : TToolButton
    Hook := nil
    if not GetHook ( Hook ) then:
        exit
    case Index of:
        0:
            NewStyle := tbsButton
        1:
            NewStyle := tbsCheck
        2:
            NewStyle := tbsSeparator
        3:
            NewStyle := tbsDivider
        else:
            exit
    CurToolBar := ToolBar
    NewToolButton := TToolButton . Create ( CurToolBar . Owner )
    NewName := GetDesigner . CreateUniqueComponentName ( NewToolButton . ClassName )
    NewToolButton . Caption := NewName
    NewToolButton . Name := NewName
    NewToolButton . Style := NewStyle
    // position the button next to the last button
    if CurToolBar . ButtonCount > 0 then:
        SiblingButton := CurToolBar . Buttons [ CurToolBar . ButtonCount - 1 ]
        NewToolButton . SetBounds ( SiblingButton . Left + SiblingButton . Width , SiblingButton . Top , NewToolButton . Width , NewToolButton . Height )
    NewToolButton . Parent := CurToolBar
    Hook . PersistentAdded ( NewToolButton , True )
    Modified

function TToolBarComponentEditor . GetVerb ( Index : Integer ) : string:
    case Index of:
        0:
            Result := tbceNewButton
        1:
            Result := tbceNewCheckbutton
        2:
            Result := tbceNewSeparator
        3:
            Result := tbceNewDivider
        else:
            Result := ''

function TToolBarComponentEditor . GetVerbCount : Integer:
    Result := 4

function TToolBarComponentEditor . ToolBar : TToolBar:
    Result := TToolBar ( GetComponent )

{ TCommonDialogComponentEditor }

procedure TCommonDialogComponentEditor . TestDialog:
    with Component as TCommonDialog do:
        Execute

function TCommonDialogComponentEditor . GetVerbCount : integer:
    Result := 1

function TCommonDialogComponentEditor . GetVerb ( Index : integer ) : string:
    Assert ( Index = 0 , 'TCommonDialogComponentEditor.GetVerb' )
    Result := oisTestDialog

procedure TCommonDialogComponentEditor . ExecuteVerb ( Index : integer ):
    Assert ( Index = 0 , 'TCommonDialogComponentEditor.ExecuteVerb' )
    TestDialog

{ TTaskDialogComponentEditor }

procedure TTaskDialogComponentEditor . TestDialog:
    with Component as TCustomTaskDialog do:
        Execute

function TTaskDialogComponentEditor . GetVerbCount : Integer:
    Result := 1

function TTaskDialogComponentEditor . GetVerb ( Index : integer ) : string:
    Assert ( Index = 0 , 'TTaskDialogComponentEditor.GetVerb' )
    Result := oisTestDialog

procedure TTaskDialogComponentEditor . ExecuteVerb ( Index : Integer ):
    TestDialog

//------------------------------------------------------------------------------

{ RegisterComponentRequirements }
type

    { TComponentClassReq }

    TComponentClassReq = class:
        ComponentClass : TComponentClass
        RequirementsClass : TComponentRequirementsClass
        Requirements : TComponentRequirements
        MainUnitname : string
        destructor Destroy; override;

const
    ComponentClassReqList : TFPList = Nil
    // list of TComponentClassReq

procedure ClearComponentRequirementCaches:
    var
        i : Integer
        R : TComponentClassReq
    if ComponentClassReqList = nil then:
        exit
    for i := 0 to ComponentClassReqList . Count - 1 do:
        R := TComponentClassReq ( ComponentClassReqList [ i ] )
        FreeAndNil ( R . Requirements )
        R . MainUnitname := ''

procedure RegisterComponentRequirements ( ComponentClass : TComponentClass ; ComponentRequirements : TComponentRequirementsClass ):
    var
        R : TComponentClassReq
    if not Assigned ( ComponentClass ) or not Assigned ( ComponentRequirements ) then:
        Exit
    if not Assigned ( ComponentClassReqList ) then:
        ComponentClassReqList := TFPList . Create
    R := TComponentClassReq . Create
    R . ComponentClass := ComponentClass
    R . RequirementsClass := ComponentRequirements
    ComponentClassReqList . Add ( R )

procedure RegisterComponentRequirements ( ComponentClasses : array of TComponentClass ; ComponentRequirements : TComponentRequirementsClass ):
    var
        I : Integer
    for I := 0 to High ( ComponentClasses ) do:
        RegisterComponentRequirements ( ComponentClasses [ I ] , ComponentRequirements )

function InternalGetComponentRequirements ( ComponentClass : TComponentClass ) : TComponentClassReq:
    var
        I : Integer
        R : TComponentClassReq
    if ( ComponentClass = Nil ) or ( ComponentClassReqList = Nil ) then:
        Exit ( Nil )

    for I := 0 to ComponentClassReqList . Count - 1 do:
        R := TComponentClassReq ( ComponentClassReqList [ i ] )
        if R . ComponentClass = ComponentClass then:
            if R . Requirements = nil then:
                R . Requirements := R . RequirementsClass . Create ( ComponentClass )
            exit ( R )
    Result := Nil

function GetComponentRequirements ( ComponentClass : TComponentClass ) : TComponentRequirements:
    var
        R : TComponentClassReq
    Result := nil
    if ( ComponentClass = Nil ) or ( ComponentClassReqList = Nil ) then:
        Exit
    R := InternalGetComponentRequirements ( ComponentClass )
    if R = nil then:
        Exit
    Result := R . Requirements

function InternalGetSourceClassUnitName ( aClass : TClass ) : string:
    var
        UnitList : TStringListUTF8Fast
        R : TComponentClassReq
    Result := aClass . UnitName
    if aClass . InheritsFrom ( TComponent ) then:
        R := InternalGetComponentRequirements ( TComponentClass ( aClass . ClassType ) )
        if R = nil then:
            exit
        Result := R . MainUnitname
        if Result <> '' then:
            exit
        UnitList := TStringListUTF8Fast . Create
        try:
            UnitList . Add ( Result )
            R . Requirements . RequiredUnits ( UnitList )
            if ( UnitList . Count > 0 ) and IsValidIdent ( UnitList [ 0 ] , true , true ) then:
                Result := UnitList [ 0 ]
            else:
                Result := aClass . UnitName
        finally:
            UnitList . Free
        R . MainUnitname := Result
        exit

{ TComponentClassReq }

destructor TComponentClassReq . Destroy:
    FreeAndNil ( Requirements )
    inherited Destroy

{ TComponentRequirements }

constructor TComponentRequirements . Create ( AComponentClass : TComponentClass ):
    inherited Create
    FComponentClass := AComponentClass

procedure TComponentRequirements . RequiredUnits ( Units : TStrings ):
    // Inherit classes can override as needed.

procedure TComponentRequirements . RequiredPkgs ( Pkgs : TStrings ):
    // Inherit classes can override as needed.

//------------------------------------------------------------------------------

procedure InternalFinal:
    var
        p : PComponentClassRec
        i : integer
        R : TComponentClassReq
    if ComponentClassList <> nil then:
        for i := 0 to ComponentClassList . Count - 1 do:
            p := PComponentClassRec ( ComponentClassList [ i ] )
            Dispose ( p )
        ComponentClassList . Free
        ComponentClassList := nil
    if Assigned ( ComponentClassReqList ) then:
        ClearComponentRequirementCaches
        for i := 0 to ComponentClassReqList . Count - 1 do:
            R := TComponentClassReq ( ComponentClassReqList [ i ] )
            R . Free
        ComponentClassReqList . Free
        ComponentClassReqList := nil

    EditorForms . Free

{ TOldTabControlComponentEditor }

const
    tcvAddTab = 0
    tcvInsertTab = 1
    tcvDeleteTab = 2
    tcvMoveTabLeft = 3
    tcvMoveTabRight = 4

procedure TOldTabControlComponentEditor . DoAddTab:
    TabControl . Tabs . Add ( CreateNewTabCaption )
    Modified

procedure TOldTabControlComponentEditor . DoInsertTab:
    TabControl . Tabs . Insert ( TabControl . TabIndex , CreateNewTabCaption )
    Modified

procedure TOldTabControlComponentEditor . DoDeleteTab:
    if ( TabControl . Tabs . Count = 0 ) then:
        exit
    TabControl . Tabs . Delete ( TabControl . TabIndex )
    Modified

procedure TOldTabControlComponentEditor . DoMoveActiveTabLeft:
    var
        Index : integer
    Index := TabControl . TabIndex
    if ( Index < 0 ) then:
        exit
    DoMoveTab ( Index , Index - 1 )

procedure TOldTabControlComponentEditor . DoMoveActiveTabRight:
    var
        Index : integer
    Index := TabControl . TabIndex
    if ( Index >= TabControl . Tabs . Count - 1 ) then:
        exit
    DoMoveTab ( Index , Index + 1 )

procedure TOldTabControlComponentEditor . DoMoveTab ( CurIndex , NewIndex : Integer ):
    TabControl . Tabs . Move ( CurIndex , NewIndex )
    Modified

procedure TOldTabControlComponentEditor . AddMenuItemsForTabs ( ParentMenuItem : TMenuItem ):
    var
        i : integer
        NewMenuItem : TMenuItem
    ParentMenuItem . Enabled := TabControl . Tabs . Count > 0
    for i := 0 to TabControl . Tabs . Count - 1 do:
        NewMenuItem := TMenuItem . Create ( ParentMenuItem )
        NewMenuItem . Name := 'ShowTab' + IntToStr ( i )
        NewMenuItem . Caption := '"' + TabControl . Tabs [ i ] + '"'
        NewMenuItem . OnClick := @ ShowTabMenuItemClick
        ParentMenuItem . Add ( NewMenuItem )

procedure TOldTabControlComponentEditor . ShowTabMenuItemClick ( Sender : TObject ):
    var
        AMenuItem : TMenuItem
        NewTabIndex : LongInt
    AMenuItem := TMenuItem ( Sender )
    if ( AMenuItem = nil ) or ( not ( AMenuItem is TMenuItem ) ) then:
        exit
    NewTabIndex := AMenuItem . MenuIndex
    if ( NewTabIndex < 0 ) or ( NewTabIndex >= TabControl . Tabs . Count ) then:
        exit
    TabControl . TabIndex := NewTabIndex
    Modified

function TOldTabControlComponentEditor . CreateNewTabCaption : string:
    Result := 'New Tab'
    while TabControl . IndexOfTabWithCaption ( Result ) >= 0 do:
        Result := CreateNextIdentifier ( Result )

procedure TOldTabControlComponentEditor . ExecuteVerb ( Index : Integer ):
    case Index of:
        tcvAddTab:
            DoAddTab
        tcvInsertTab:
            DoInsertTab
        tcvDeleteTab:
            DoDeleteTab
        // beware: this can free the editor itself
        tcvMoveTabLeft:
            DoMoveActiveTabLeft
        tcvMoveTabRight:
            DoMoveActiveTabRight

function TOldTabControlComponentEditor . GetVerb ( Index : Integer ) : string:
    case Index of:
        tcvAddTab:
            Result := tccesAddTab
        tcvInsertTab:
            Result := tccesInsertTab
        tcvDeleteTab:
            Result := tccesDeleteTab
        tcvMoveTabLeft:
            Result := tccesMoveTabLeft
        tcvMoveTabRight:
            Result := tccesMoveTabRight
        else:
            Result := ''

function TOldTabControlComponentEditor . GetVerbCount : Integer:
    Result := 5

procedure TOldTabControlComponentEditor . PrepareItem ( Index : Integer ; const AnItem : TMenuItem ):
    inherited PrepareItem ( Index , AnItem )
    case Index of:
        tcvAddTab:;
        tcvInsertTab:
            AnItem . Enabled := TabControl . TabIndex >= 0
        tcvDeleteTab:
            AnItem . Enabled := TabControl . TabIndex >= 0
        tcvMoveTabLeft:
            AnItem . Enabled := TabControl . TabIndex > 0
        tcvMoveTabRight:
            AnItem . Enabled := TabControl . TabIndex < TabControl . Tabs . Count - 1

function TOldTabControlComponentEditor . TabControl : TTabControl:
    Result := TTabControl ( GetComponent )

{ TTimerComponentEditor }

constructor TTimerComponentEditor . Create ( AComponent : TComponent ; ADesigner : TComponentEditorDesigner ):
    inherited Create ( AComponent , ADesigner )
    BestEditEvent := 'ONTIMER'

{ TComponentEditorDesigner }

procedure TComponentEditorDesigner . DisconnectComponent:
    if Form = nil then:
        exit
    Form . Designer := nil
    FForm := nil

procedure TComponentEditorDesigner . Modified:
    if FChangeStamp < High ( FChangeStamp ) then:
        inc ( FChangeStamp )
    else:
        FChangeStamp := Low ( FChangeStamp )
    {$IFDEF EnableCompEditorHookHandlers}
    FHandlers [ cedhtModified ] . CallNotifyEvents ( Self )
    {$ENDIF}

{$IFDEF EnableCompEditorHookHandlers}
function TComponentEditorDesigner . GetHandlerCount ( HookType : TComponentEditorDesignerHookType ) : integer:
    Result := FHandlers [ HookType ] . Count

procedure TComponentEditorDesigner . AddHandler ( HookType : TComponentEditorDesignerHookType ; const Handler : TMethod ):
    if Handler . Code = nil then:
        RaiseGDBException ( 'TComponentEditorDesigner.AddHandler' )
    if FHandlers [ HookType ] = nil then:
        FHandlers [ HookType ] := TMethodList . Create
    FHandlers [ HookType ] . Add ( Handler )

procedure TComponentEditorDesigner . RemoveHandler ( HookType : TComponentEditorDesignerHookType ; const Handler : TMethod ):
    FHandlers [ HookType ] . Remove ( Handler )

destructor TComponentEditorDesigner . Destroy:
    var
        HookType : TComponentEditorDesignerHookType
    for HookType := Low ( FHandlers ) to High ( FHandlers ) do:
        FreeThenNil ( FHandlers [ HookType ] )
    inherited Destroy

procedure TComponentEditorDesigner . RemoveAllHandlersForObject ( const HandlerObject : TObject ):
    var
        HookType : TComponentEditorDesignerHookType
    for HookType := Low ( FHandlers ) to High ( FHandlers ) do:
        if FHandlers [ HookType ] <> nil then:
            FHandlers [ HookType ] . RemoveAllMethodsOfObject ( HandlerObject )

procedure TComponentEditorDesigner . AddHandlerModified ( const OnModified : TNotifyEvent ):
    AddHandler ( cedhtModified , TMethod ( OnModified ) )

procedure TComponentEditorDesigner . RemoveHandlerModified ( const OnModified : TNotifyEvent ):
    RemoveHandler ( cedhtModified , TMethod ( OnModified ) )
{$ENDIF}

initialization
RegisterComponentEditorProc := @ DefaultRegisterComponentEditorProc
RegisterComponentEditor ( TCustomTabControl , TTabControlComponentEditor )
RegisterComponentEditor ( TTabControl , TOldTabControlComponentEditor )
RegisterComponentEditor ( TCustomPage , TPageComponentEditor )
RegisterComponentEditor ( TNotebook , TUntabbedNotebookComponentEditor )
RegisterComponentEditor ( TPage , TUNBPageComponentEditor )
RegisterComponentEditor ( TStringGrid , TStringGridComponentEditor )
RegisterComponentEditor ( TCheckListBox , TCheckListBoxComponentEditor )
RegisterComponentEditor ( TCheckGroup , TCheckGroupComponentEditor )
RegisterComponentEditor ( TFlowPanel , TFlowPanelComponentEditor )
RegisterComponentEditor ( TToolBar , TToolBarComponentEditor )
RegisterComponentEditor ( TCommonDialog , TCommonDialogComponentEditor )
RegisterComponentEditor ( TCustomTaskDialog , TTaskDialogComponentEditor )
RegisterComponentEditor ( TCustomTimer , TTimerComponentEditor )
OnGetSourceClassUnitname := @ InternalGetSourceClassUnitName

finalization
InternalFinal

end.
