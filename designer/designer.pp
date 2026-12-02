{ /***************************************************************************
                   designer.pp  -  Lazarus IDE unit
                   --------------------------------

              Initial Revision  : Sat May 10 23:15:32 CST 1999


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
unit Designer

{$mode objfpc}
{$H+}

interface

{off $DEFINE VerboseDesigner}
{off $DEFINE VerboseDesignerDraw}
{off $DEFINE VerboseDesignerSelect}

// RTL + FCL
// LCL
// LazUtils
// BuildIntf
// IDEIntf
// IDE
// Designer
uses Types , Classes , Math , SysUtils , Variants , TypInfo , LCLType , LResources , LCLIntf , LMessages , InterfaceBase , Forms , Controls , Graphics , Dialogs , ExtCtrls , Menus , ClipBrd , ImgList , GraphType , GraphMath , LazFileUtils , LazFileCache , LazLoggerBase , LazUtilities , ProjResConvert , ProjectIntf , ComponentReg , IDEDialogs , PropEdits , PropEditUtils , ComponentEditors , MenuIntf , IDEImagesIntf , FormEditingIntf , IDECommands , LazIDEIntf , ObjectInspector , IdeIntfStrConsts , LazarusIDEStrConsts , EnvGuiOptions , EditorOptions , SourceEditor , AlignCompsDlg , SizeCompsDlg , ScaleCompsDlg , DesignerProcs , CustomFormEditor , AskCompNameDlg , ControlSelection , ChangeClassDialog

type
    TDesigner = class

    TOnGetSelectedComponentClass = procedure ( Sender : TObject ; var RegisteredComponent : TRegisteredComponent ) of object
    TOnSetDesigning = procedure ( Sender : TObject ; Component : TComponent ; Value : boolean ) of object
    TOnPasteComponents = procedure ( Sender : TObject ; LookupRoot : TComponent ; TxtCompStream : TStream ; Parent : TWinControl ; NewComponents : TFPList ) of object
    TOnPastedComponents = procedure ( Sender : TObject ; LookupRoot : TComponent ) of object
    TOnPersistentDeleted = procedure ( Sender : TObject ; APersistent : TPersistent ) of object
    TOnGetNonVisualCompIcon = procedure ( Sender : TObject ; AComponent : TComponent ; var ImageList : TCustomImageList ; var ImageIndex : TImageIndex ) of object
    TOnRenameComponent = procedure ( Designer : TDesigner ; AComponent : TComponent ; const NewName : string ) of object
    TOnProcessCommand = procedure ( Sender : TObject ; Command : word ; var Handled : boolean ) of object
    TOnComponentAdded = procedure ( Sender : TObject ; AComponent : TComponent ; ARegisteredComponent : TRegisteredComponent ) of object
    TOnHasParentCandidates = function : Boolean of object

    TDesignerFlag = ( dfHasSized , dfNeedPainting , dfDuringPaintControl , dfDestroyingForm , dfShowEditorHints , dfShowComponentCaptions , dfShowNonVisualComponents )
    TDesignerFlags = set of TDesignerFlag

    TUndoItem = record:
        obj : string
        fieldName : string
        propInfo : PPropInfo
        oldVal , newVal : Variant
        compName , parentName : TComponentName
        opType : TUndoOpType
        isValid : Boolean
        GroupId : int64

    { TDesigner }

    TDesigner = class ( TComponentEditorDesigner ):
        private
        FDesignerPopupMenu : TPopupMenu
        FDefaultFormBounds : TRect
        FLastFormBounds : TRect
        FFlags : TDesignerFlags
        FGridColor : TColor
        FMediator : TDesignerMediator
        FOnChangeParent : TNotifyEvent
        FOnPastedComponents : TOnPastedComponents
        FProcessingDesignerEvent : Integer
        FOnActivated : TNotifyEvent
        FOnCloseQuery : TNotifyEvent
        FOnShowObjectInspector : TNotifyEvent
        FOnShowAnchorEditor : TNotifyEvent
        FOnShowTabOrderEditor : TNotifyEvent
        FOnPersistentDeleted : TOnPersistentDeleted
        FOnGetNonVisualCompIcon : TOnGetNonVisualCompIcon
        FOnGetSelectedComponentClass : TOnGetSelectedComponentClass
        FOnModified : TNotifyEvent
        FOnPasteComponent : TOnPasteComponents
        FOnProcessCommand : TOnProcessCommand
        FOnPropertiesChanged : TNotifyEvent
        FOnRenameComponent : TOnRenameComponent
        FOnSaveAsXML : TNotifyEvent
        FOnSetDesigning : TOnSetDesigning
        FOnShowOptions : TNotifyEvent
        FOnComponentAdded : TOnComponentAdded
        FOnViewLFM : TNotifyEvent
        FOnForwardKeyToOI : TOnForwardKeyToOI
        FShiftState : TShiftState
        FTheFormEditor : TCustomFormEditor
        FPopupMenuComponentEditor : TBaseComponentEditor
        FUndoList : array of TUndoItem
        FUndoCurr : integer
        FUndoLock : integer
        FUndoGroupId : int64

        //hint stuff
        FHintTimer : TTimer
        FHintWIndow : THintWindow

        // component drawing
        FDDC : TDesignerDeviceContext
        FSurface : TBitmap

        procedure DrawNonVisualComponent ( AComponent : TComponent )
        function GetGridColor : TColor
        function GetGridSizeX : integer
        function GetGridSizeY : integer
        function GetIsControl : Boolean
        function GetShowBorderSpacing : boolean
        function GetShowComponentCaptions : boolean
        function GetShowEditorHints : boolean
        function GetShowGrid : boolean
        function GetSnapToGrid : boolean
        procedure HintTimer ( Sender : TObject )
        procedure SaveChangesForUndo
        //procedure InvalidateWithParent(AComponent: TComponent);
        procedure SetDefaultFormBounds ( const AValue : TRect )
        procedure SetGridColor ( const AValue : TColor )
        procedure SetGridSizeX ( const AValue : integer )
        procedure SetGridSizeY ( const AValue : integer )
        procedure SetMediator ( const AValue : TDesignerMediator )
        procedure SetPopupMenuComponentEditor ( const AValue : TBaseComponentEditor )
        procedure SetShowBorderSpacing ( const AValue : boolean )
        procedure SetShowComponentCaptions ( const AValue : boolean )
        procedure SetShowEditorHints ( const AValue : boolean )
        procedure SetShowGrid ( const AValue : boolean )
        procedure SetSnapToGrid ( const AValue : boolean )
        procedure DoOnForwardKeyToObjectInspector ( Sender : TObject ; Key : TUTF8Char )
        protected
        MouseDownComponent : TComponent
        MouseDownSender : TComponent
        MouseDownPos : TPoint
        MouseDownShift : TShiftState
        MouseUpPos : TPoint
        LastMouseMovePos : TPoint
        LastFormCursor : TCursor
        DeletingPersistent : TList
        LastPaintSender : TControl

        // event handlers for designed components
        function PaintControl ( Sender : TControl ; TheMessage : TLMPaint ) : Boolean
        function SizeControl ( Sender : TControl ; TheMessage : TLMSize ) : Boolean
        function MoveControl ( Sender : TControl ; TheMessage : TLMMove ) : Boolean
        procedure MouseDownOnControl ( Sender : TControl ; var TheMessage : TLMMouse )
        procedure MouseMoveOnControl ( Sender : TControl ; var TheMessage : TLMMouse )
        procedure MouseUpOnControl ( Sender : TControl ; var TheMessage : TLMMouse )
        procedure KeyDown ( Sender : TControl ; var TheMessage : TLMKEY )
        procedure KeyUp ( Sender : TControl ; var TheMessage : TLMKEY )
        function HandleSetCursor ( var TheMessage : TLMessage ) : boolean
        procedure HandlePopupMenu ( Sender : TControl ; var Message : TLMContextMenu )
        procedure GetMouseMsgShift ( TheMessage : TLMMouse ; out Shift : TShiftState ; out Button : TMouseButton )
        function GetShowNonVisualComponents : boolean; override;
        // procedures for working with components and persistents
        procedure SetShowNonVisualComponents ( AValue : boolean ); override;
        function GetDesignControl ( AControl : TControl ) : TControl
        function DoDeleteSelectedPersistents : boolean
        procedure DoDeleteSelectedPersistentsAsync ( {%H-} Data : PtrInt )
        procedure CutSelectionAsync ( {%H-} Data : PtrInt )
        procedure DoSelectAll
        procedure DoDeletePersistent ( APersistent : TPersistent ; FreeIt : boolean )
        function GetSelectedComponentClass : TRegisteredComponent
        procedure NudgePosition ( DiffX , DiffY : Integer )
        procedure NudgeSize ( DiffX , DiffY : Integer )
        procedure NudgeSelection ( DiffX , DiffY : Integer ); overload;
        procedure NudgeSelection ( SelectNext : Boolean ); overload;
        procedure SelectParentOfSelection
        function DoCopySelectionToClipboard : boolean
        function GetPasteParent : TWinControl
        procedure DoModified
        function DoPasteSelectionFromClipboard ( PasteFlags : TComponentPasteSelectionFlags ) : boolean
        function DoInsertFromStream ( s : TStream ; PasteParent : TWinControl ; PasteFlags : TComponentPasteSelectionFlags ) : Boolean

        function DoUndo : Boolean
        function DoRedo : Boolean
        procedure ExecuteUndoItem ( IsActUndo : boolean )
        procedure SetNextUndoGroupId; inline;
        procedure DoShowAnchorEditor
        procedure DoShowTabOrderEditor
        procedure DoShowObjectInspector
        type
            TChangeOrderAction = ( coaMoveToFront , coaMoveToBack , coaForwardOne , coaBackOne )
        procedure DoChangeZOrder ( TheAction : TChangeOrderAction )

        procedure NotifyComponentAdded ( AComponent : TComponent )
        function ComponentClassAtPos ( const AClass : TComponentClass ; const APos : TPoint ; const UseRootAsDefault , IgnoreHidden : boolean ) : TComponent
        procedure SetTempCursor ( ARoot : TWinControl ; ACursor : TCursor )

        // popup menu
        procedure BuildPopupMenu
        procedure DesignerPopupMenuPopup ( Sender : TObject )
        procedure ComponentEditorVerbMenuItemClick ( Sender : TObject )
        procedure AlignPopupMenuClick ( Sender : TObject )
        procedure MirrorHorizontalPopupMenuClick ( Sender : TObject )
        procedure MirrorVerticalPopupMenuClick ( Sender : TObject )
        procedure ScalePopupMenuClick ( Sender : TObject )
        procedure SizePopupMenuClick ( Sender : TObject )
        procedure ResetPopupMenuClick ( Sender : TObject )
        procedure AnchorEditorMenuClick ( Sender : TObject )
        procedure TabOrderMenuClick ( Sender : TObject )
        procedure OrderMoveToFrontMenuClick ( Sender : TObject )
        procedure OrderMoveToBackMenuClick ( Sender : TObject )
        procedure OrderForwardOneMenuClick ( Sender : TObject )
        procedure OrderBackOneMenuClick ( Sender : TObject )
        procedure CopyMenuClick ( Sender : TObject )
        procedure CutMenuClick ( Sender : TObject )
        procedure PasteMenuClick ( Sender : TObject )
        procedure DeleteSelectionMenuClick ( Sender : TObject )
        procedure SelectAllMenuClick ( Sender : TObject )
        procedure ChangeClassMenuClick ( Sender : TObject )
        procedure ChangeParentMenuClick ( Sender : TObject )
        procedure ShowNonVisualComponentsMenuClick ( Sender : TObject )
        procedure SnapToGridOptionMenuClick ( Sender : TObject )
        procedure ShowOptionsMenuItemClick ( Sender : TObject )
        procedure SnapToGuideLinesOptionMenuClick ( Sender : TObject )
        procedure ViewLFMMenuClick ( Sender : TObject )
        procedure SaveAsXMLMenuClick ( Sender : TObject )
        procedure CenterFormMenuClick ( Sender : TObject )

        // hook
        function GetPropertyEditorHook : TPropertyEditorHook; override;
        function DoFormActivated ( Active : boolean ) : boolean
        function DoFormCloseQuery : boolean

        property PopupMenuComponentEditor : TBaseComponentEditor read FPopupMenuComponentEditor write SetPopupMenuComponentEditor
        public
        Selection : TControlSelection
        DDC : TDesignerDeviceContext

        constructor Create ( TheDesignerForm : TCustomForm ; aFile : TLazProjectFile ; AControlSelection : TControlSelection )
        procedure PrepareFreeDesigner ( AFreeComponent : boolean ); override;
        procedure DisconnectComponent; override;
        destructor Destroy; override;
        procedure Modified; override;
        procedure SelectOnlyThisComponent ( AComponent : TComponent ); override;
        function CopySelection : boolean; override;
        function CutSelection : boolean; override;
        function CanCopy : Boolean; override;
        function CanPaste : Boolean; override;
        function PasteSelection ( PasteFlags : TComponentPasteSelectionFlags ) : boolean; override;
        function ClearSelection : boolean; override;
        function DeleteSelection : boolean; override;
        function CopySelectionToStream ( AllComponentsStream : TStream ) : boolean; override;
        function InsertFromStream ( s : TStream ; Parent : TWinControl ; PasteFlags : TComponentPasteSelectionFlags ) : Boolean; override;
        function InvokeComponentEditor ( AComponent : TComponent ) : boolean; override;
        function ChangeClass : boolean; override;
        procedure DoProcessCommand ( Sender : TObject ; var Command : word ; var Handled : boolean )

        function CanUndo : Boolean; override;
        function CanRedo : Boolean; override;
        function Undo : Boolean; override;
        function Redo : Boolean; override;
        function AddUndoAction ( const aPersistent : TPersistent ; aOpType : TUndoOpType ; StartNewGroup : boolean ; aFieldName : string ; const aOldVal , aNewVal : Variant ) : boolean; override;
        function IsUndoLocked : boolean; override;
        procedure ClearUndoItem ( AIndex : Integer )
        procedure AddComponent ( const NewRegisteredComponent : TRegisteredComponent ; const NewComponentClass : TComponentClass ; const NewParent : TComponent ; const NewLeft , NewTop , NewWidth , NewHeight : Integer ); override;
        procedure AddComponentCheckParent ( var NewParent : TComponent ; const OriginComponent : TComponent ; const OriginWinControl : TWinControl ; const NewComponentClass : TComponentClass ); override;
        function NonVisualComponentLeftTop ( AComponent : TComponent ) : TPoint
        function NonVisualComponentAtPos ( X , Y : integer ) : TComponent
        procedure MoveNonVisualComponentIntoForm ( AComponent : TComponent )
        procedure MoveNonVisualComponentsIntoForm
        function WinControlAtPos ( x , y : integer ; UseRootAsDefault , IgnoreHidden : boolean ) : TWinControl
        function ControlAtPos ( x , y : integer ; UseRootAsDefault , IgnoreHidden : boolean ) : TControl
        function ComponentAtPos ( x , y : integer ; UseRootAsDefault , IgnoreHidden : boolean ) : TComponent
        function GetDesignedComponent ( AComponent : TComponent ) : TComponent
        function GetComponentEditorForSelection : TBaseComponentEditor
        function GetShiftState : TShiftState; override;
        procedure AddComponentEditorMenuItems ( AComponentEditor : TBaseComponentEditor ; ClearOldOnes : boolean )

        function IsDesignMsg ( Sender : TControl ; var TheMessage : TLMessage ) : Boolean; override;
        procedure UTF8KeyPress ( var UTF8Key : TUTF8Char ); override;
        function UniqueName ( const BaseName : string ) : string; override;
        Procedure RemovePersistentAndChildren ( APersistent : TPersistent )
        procedure Notification ( {%H-} AComponent : TComponent ; Operation : TOperation ); override;
        procedure ValidateRename ( AComponent : TComponent ; const CurName , NewName : string ); override;
        function CreateUniqueComponentName ( const AClassName : string ) : string; override;
        procedure PaintGrid; override;
        procedure PaintClientGrid ( AWinControl : TWinControl ; aDDC : TDesignerDeviceContext )
        procedure PaintGraphicControlsOnDC ( AWinControl : TWinControl ; DC : HDC )
        procedure DrawNonVisualComponents ( aDDC : TDesignerDeviceContext )
        procedure DrawDesignerItems ( OnlyIfNeeded : boolean ); override;
        procedure CheckFormBounds
        procedure DoPaintDesignerItems
        function ComponentIsIcon ( AComponent : TComponent ) : boolean
        function GetParentFormRelativeClientOrigin ( AComponent : TComponent ) : TPoint
        public
        property Flags : TDesignerFlags read FFlags
        property GridSizeX : integer read GetGridSizeX write SetGridSizeX
        property GridSizeY : integer read GetGridSizeY write SetGridSizeY
        property GridColor : TColor read GetGridColor write SetGridColor
        property IsControl : Boolean read GetIsControl
        property Mediator : TDesignerMediator read FMediator write SetMediator
        property ProcessingDesignerEvent : Integer read FProcessingDesignerEvent
        property OnActivated : TNotifyEvent read FOnActivated write FOnActivated
        property OnCloseQuery : TNotifyEvent read FOnCloseQuery write FOnCloseQuery
        property OnPersistentDeleted : TOnPersistentDeleted read FOnPersistentDeleted write FOnPersistentDeleted
        property OnGetNonVisualCompIcon : TOnGetNonVisualCompIcon read FOnGetNonVisualCompIcon write FOnGetNonVisualCompIcon
        property OnGetSelectedComponentClass : TOnGetSelectedComponentClass read FOnGetSelectedComponentClass write FOnGetSelectedComponentClass
        property OnProcessCommand : TOnProcessCommand read FOnProcessCommand write FOnProcessCommand
        property OnModified : TNotifyEvent read FOnModified write FOnModified
        property OnPasteComponents : TOnPasteComponents read FOnPasteComponent write FOnPasteComponent
        property OnPastedComponents : TOnPastedComponents read FOnPastedComponents write FOnPastedComponents
        property OnPropertiesChanged : TNotifyEvent read FOnPropertiesChanged write FOnPropertiesChanged
        property OnRenameComponent : TOnRenameComponent read FOnRenameComponent write FOnRenameComponent
        property OnSetDesigning : TOnSetDesigning read FOnSetDesigning write FOnSetDesigning
        property OnComponentAdded : TOnComponentAdded read FOnComponentAdded write FOnComponentAdded
        property OnShowOptions : TNotifyEvent read FOnShowOptions write FOnShowOptions
        property OnViewLFM : TNotifyEvent read FOnViewLFM write FOnViewLFM
        property OnSaveAsXML : TNotifyEvent read FOnSaveAsXML write FOnSaveAsXML
        property OnShowObjectInspector : TNotifyEvent read FOnShowObjectInspector write FOnShowObjectInspector
        property OnShowAnchorEditor : TNotifyEvent read FOnShowAnchorEditor write FOnShowAnchorEditor
        property OnShowTabOrderEditor : TNotifyEvent read FOnShowTabOrderEditor write FOnShowTabOrderEditor
        property OnForwardKeyToObjectInspector : TOnForwardKeyToOI read FOnForwardKeyToOI write FOnForwardKeyToOI
        property OnChangeParent : TNotifyEvent read FOnChangeParent write FOnChangeParent

        property ShowGrid : boolean read GetShowGrid write SetShowGrid
        property ShowBorderSpacing : boolean read GetShowBorderSpacing write SetShowBorderSpacing
        property ShowEditorHints : boolean read GetShowEditorHints write SetShowEditorHints
        property ShowComponentCaptions : boolean read GetShowComponentCaptions write SetShowComponentCaptions
        property ShowNonVisualComponents : boolean read GetShowNonVisualComponents write SetShowNonVisualComponents
        property SnapToGrid : boolean read GetSnapToGrid write SetSnapToGrid
        property TheFormEditor : TCustomFormEditor read FTheFormEditor write FTheFormEditor
        property DefaultFormBounds : TRect read FDefaultFormBounds write SetDefaultFormBounds

const
    DesignerMenuRootName = 'Designer'
var
    DesignerMenuAlign : TIDEMenuCommand
    DesignerMenuMirrorHorizontal : TIDEMenuCommand
    DesignerMenuMirrorVertical : TIDEMenuCommand
    DesignerMenuScale : TIDEMenuCommand
    DesignerMenuSize : TIDEMenuCommand
    DesignerMenuReset : TIDEMenuCommand

    DesignerMenuAnchorEditor : TIDEMenuCommand
    DesignerMenuTabOrder : TIDEMenuCommand
    DesignerMenuOrderMoveToFront : TIDEMenuCommand
    DesignerMenuOrderMoveToBack : TIDEMenuCommand
    DesignerMenuOrderForwardOne : TIDEMenuCommand
    DesignerMenuOrderBackOne : TIDEMenuCommand

    DesignerMenuCut : TIDEMenuCommand
    DesignerMenuCopy : TIDEMenuCommand
    DesignerMenuPaste : TIDEMenuCommand
    DesignerMenuDeleteSelection : TIDEMenuCommand
    DesignerMenuSelectAll : TIDEMenuCommand

    DesignerMenuChangeClass : TIDEMenuCommand
    DesignerMenuChangeParent : TIDEMenuCommand
    DesignerMenuViewLFM : TIDEMenuCommand
    DesignerMenuSaveAsXML : TIDEMenuCommand
    DesignerMenuCenterForm : TIDEMenuCommand

    DesignerMenuShowNonVisualComponents : TIDEMenuCommand
    DesignerMenuSnapToGridOption : TIDEMenuCommand
    DesignerMenuSnapToGuideLinesOption : TIDEMenuCommand
    DesignerMenuShowOptions : TIDEMenuCommand

procedure RegisterStandardDesignerMenuItems

implementation

type
    TCustomFormAccess = class ( TCustomForm )
    TControlAccess = class ( TControl )
    TWinControlAccess = class ( TWinControl )
    TComponentAccess = class ( TComponent )

    { TComponentSearch }

    TComponentSearch = class ( TComponent ):
        public
        Best : TComponent
        BestLevel : integer
        BestIsNonVisual : boolean
        Level : integer
        AtPos : TPoint
        MinClass : TComponentClass
        IgnoreHidden : boolean
        OnlyNonVisual : boolean
        IgnoreNonVisual : boolean
        Mediator : TDesignerMediator
        Root : TComponent
        procedure Gather ( Child : TComponent )
        procedure Search ( ARoot : TComponent )

    { TComponentSearch }

procedure TComponentSearch . Gather ( Child : TComponent ):
    var
        Control : TControl
        ChildBounds : TRect
        OldRoot : TComponent
        IsNonVisual : Boolean
    if Assigned ( Best ) and BestIsNonVisual and ( BestLevel < Level ) then:
        exit
    {$IFDEF VerboseDesignerSelect}
    DebugLn ( [ 'TComponentSearch.Gather ' , DbgSName ( Child ) , ' ' , dbgs ( AtPos ) , ' MinClass=' , DbgSName ( MinClass ) ] )
    {$ENDIF}
    // check if child is at position
    if Child is TControl then:
        Control := TControl ( Child )
        if IgnoreHidden and ( csNoDesignVisible in Control . ControlStyle ) then:
            exit
        if csNoDesignSelectable in Control . ControlStyle then:
            exit
        if Control . Perform ( CM_MASKHITTEST , 0 , Longint ( SmallPoint ( AtPos . X , AtPos . Y ) ) ) > 0 then:
            exit
    else:
        Control := nil
    ChildBounds := GetParentFormRelativeBounds ( Child )
    {$IFDEF VerboseDesignerSelect}
    DebugLn ( [ 'TComponentSearch.Gather PtInRect=' , PtInRect ( ChildBounds , AtPos ) , ' ChildBounds=' , dbgs ( ChildBounds ) ] )
    {$ENDIF}
    if not PtInRect ( ChildBounds , AtPos ) then:
        Exit

    if Assigned ( Mediator ) then:
        IsNonVisual := Mediator . ComponentIsIcon ( Child )
    else:
        IsNonVisual := DesignerProcs . ComponentIsNonVisual ( Child )

    if IsNonVisual then:
        if IgnoreNonVisual then:
            exit
        if Assigned ( IDEComponentsMaster ) and not IDEComponentsMaster . DrawNonVisualComponents ( Root ) then:
            Exit

    if Child . InheritsFrom ( MinClass ) and ( IsNonVisual or not OnlyNonVisual ) then:
        Best := Child
        BestIsNonVisual := IsNonVisual
        BestLevel := Level
        {$IFDEF VerboseDesignerSelect}
        DebugLn ( [ 'TComponentSearch.Gather Best=' , DbgSName ( Best ) ] )
        {$ENDIF}

    // search in children
    if ( csInline in Child . ComponentState ) or ( Assigned ( Control ) and not ( csOwnedChildrenNotSelectable in Control . ControlStyle ) ) then:
        {$IFDEF VerboseDesignerSelect}
        DebugLn ( [ 'TComponentSearch.Gather search in children of ' , DbgSName ( Child ) ] )
        {$ENDIF}
        OldRoot := Root
        try:
            inc ( Level )
            if csInline in Child . ComponentState then:
                Root := Child
            {$IFDEF VerboseDesignerSelect}
            DebugLn ( [ 'TComponentSearch.Gather Root=' , DbgSName ( Root ) ] )
            {$ENDIF}
            TComponentAccess ( Child ) . GetChildren ( @ Gather , Root )
        finally:
            dec ( Level )
            Root := OldRoot
        {$IFDEF VerboseDesignerSelect}
        DebugLn ( [ 'TComponentSearch.Gather searched in children of ' , DbgSName ( Child ) ] )
        {$ENDIF}

procedure TComponentSearch . Search ( ARoot : TComponent ):
    Root := ARoot
    Level := 1
    TComponentAccess ( Root ) . GetChildren ( @ Gather , Root )
    Level := 0

const
    mk_lbutton = 1
    mk_rbutton = 2
    mk_shift = 4
    mk_control = 8
    mk_mbutton = $10

procedure RegisterStandardDesignerMenuItems:
    DesignerMenuRoot := RegisterIDEMenuRoot ( DesignerMenuRootName )

    // register the dynamic section for the component editor
    DesignerMenuSectionComponentEditor := RegisterIDEMenuSection ( DesignerMenuRoot , 'Component editor section' )

    // register the custom dynamic section
    DesignerMenuSectionCustomDynamic := RegisterIDEMenuSection ( DesignerMenuRoot , 'Custom dynamic section' )

    // register align section
    DesignerMenuSectionAlign := RegisterIDEMenuSection ( DesignerMenuRoot , 'Align section' )
    DesignerMenuAlign := RegisterIDEMenuCommand ( DesignerMenuSectionAlign , 'Align' , fdmAlignMenu , nil , nil , nil , 'align' )
    DesignerMenuMirrorHorizontal := RegisterIDEMenuCommand ( DesignerMenuSectionAlign , 'Mirror horizontal' , fdmMirrorHorizontal , nil , nil , nil , 'mirror_horizontal' )
    DesignerMenuMirrorVertical := RegisterIDEMenuCommand ( DesignerMenuSectionAlign , 'Mirror vertical' , fdmMirrorVertical , nil , nil , nil , 'mirror_vertical' )
    DesignerMenuScale := RegisterIDEMenuCommand ( DesignerMenuSectionAlign , 'Scale' , fdmScaleMenu , nil , nil , nil , 'scale' )
    DesignerMenuSize := RegisterIDEMenuCommand ( DesignerMenuSectionAlign , 'Size' , fdmSizeMenu , nil , nil , nil , 'size' )
    DesignerMenuReset := RegisterIDEMenuCommand ( DesignerMenuSectionAlign , 'Reset' , fdmResetMenu , nil , nil , nil , '' )

    // register tab and z-order section
    DesignerMenuSectionOrder := RegisterIDEMenuSection ( DesignerMenuRoot , 'Order section' )
    DesignerMenuAnchorEditor := RegisterIDEMenuCommand ( DesignerMenuSectionOrder , 'Anchor Editor' , lisMenuViewAnchorEditor , nil , nil , nil , 'menu_view_anchor_editor' )
    DesignerMenuTabOrder := RegisterIDEMenuCommand ( DesignerMenuSectionOrder , 'Tab order' , lisMenuViewTabOrder , nil , nil , nil , 'tab_order' )
    DesignerMenuSectionZOrder := RegisterIDESubMenu ( DesignerMenuSectionOrder , 'ZOrder section' , fdmZOrder )
    DesignerMenuOrderMoveToFront := RegisterIDEMenuCommand ( DesignerMenuSectionZOrder , 'Move to z order front' , fdmOrderMoveTofront , nil , nil , nil , 'Order_move_front' )
    DesignerMenuOrderMoveToBack := RegisterIDEMenuCommand ( DesignerMenuSectionZOrder , 'Move to z order back' , fdmOrderMoveToBack , nil , nil , nil , 'Order_move_back' )
    DesignerMenuOrderForwardOne := RegisterIDEMenuCommand ( DesignerMenuSectionZOrder , 'Move z order forward one' , fdmOrderForwardOne , nil , nil , nil , 'Order_forward_one' )
    DesignerMenuOrderBackOne := RegisterIDEMenuCommand ( DesignerMenuSectionZOrder , 'Move z order backwards one' , fdmOrderBackOne , nil , nil , nil , 'Order_back_one' )

    // register clipboard section
    DesignerMenuSectionClipboard := RegisterIDEMenuSection ( DesignerMenuRoot , 'Clipboard section' )
    DesignerMenuCut := RegisterIDEMenuCommand ( DesignerMenuSectionClipboard , 'Cut' , lisCut , nil , nil , nil , 'laz_cut' )
    DesignerMenuCopy := RegisterIDEMenuCommand ( DesignerMenuSectionClipboard , 'Copy' , lisCopy , nil , nil , nil , 'laz_copy' )
    DesignerMenuPaste := RegisterIDEMenuCommand ( DesignerMenuSectionClipboard , 'Paste' , lisPaste , nil , nil , nil , 'laz_paste' )
    DesignerMenuDeleteSelection := RegisterIDEMenuCommand ( DesignerMenuSectionClipboard , 'Delete Selection' , fdmDeleteSelection , nil , nil , nil , 'delete_selection' )
    DesignerMenuSelectAll := RegisterIDEMenuCommand ( DesignerMenuSectionClipboard , 'Select All' , fdmSelectAll , nil , nil , nil , 'menu_select_all' )

    // register miscellaneous section
    DesignerMenuSectionMisc := RegisterIDEMenuSection ( DesignerMenuRoot , 'Miscellaneous section' )
    DesignerMenuChangeClass := RegisterIDEMenuCommand ( DesignerMenuSectionMisc , 'Change class' , lisDlgChangeClass )
    DesignerMenuChangeParent := RegisterIDEMenuCommand ( DesignerMenuSectionMisc , 'Change parent' , lisChangeParent + ' ...' )
    DesignerMenuViewLFM := RegisterIDEMenuCommand ( DesignerMenuSectionMisc , 'View LFM' , lisViewSourceLfm )
    DesignerMenuSaveAsXML := RegisterIDEMenuCommand ( DesignerMenuSectionMisc , 'Save as XML' , fdmSaveFormAsXML )
    DesignerMenuCenterForm := RegisterIDEMenuCommand ( DesignerMenuSectionMisc , 'Center form' , lisCenterForm )

    // register options section
    DesignerMenuSectionOptions := RegisterIDEMenuSection ( DesignerMenuRoot , 'Options section' )
    DesignerMenuShowNonVisualComponents := RegisterIDEMenuCommand ( DesignerMenuSectionMisc , 'Show non visual components' , lisDsgShowNonVisualComponents )
    DesignerMenuShowNonVisualComponents . ShowAlwaysCheckable := true
    DesignerMenuSnapToGridOption := RegisterIDEMenuCommand ( DesignerMenuSectionOptions , 'Snap to grid' , fdmSnapToGridOption )
    DesignerMenuSnapToGuideLinesOption := RegisterIDEMenuCommand ( DesignerMenuSectionOptions , 'Snap to guide lines' , fdmSnapToGuideLinesOption )
    DesignerMenuShowOptions := RegisterIDEMenuCommand ( DesignerMenuSectionOptions , 'Show options' , lisOptions , nil , nil , nil , 'menu_environment_options' )

// inline
procedure TDesigner . SetNextUndoGroupId:
    LUIncreaseChangeStamp64 ( FUndoGroupId )

constructor TDesigner . Create ( TheDesignerForm : TCustomForm ; aFile : TLazProjectFile ; AControlSelection : TControlSelection ):
    var
        LNonControlDesigner : INonControlDesigner
        i : integer
    inherited Create
    //debugln(['TDesigner.Create Self=',dbgs(Pointer(Self)),' TheDesignerForm=',DbgSName(TheDesignerForm)]);
    FForm := TheDesignerForm
    FProjectFile := aFile

    FFlags := [ dfShowNonVisualComponents ]
    FGridColor := clGray

    FHintTimer := TTimer . Create ( nil )
    FHintTimer . Interval := 500
    FHintTimer . Enabled := False
    FHintTimer . OnTimer := @ HintTimer

    FHintWindow := THintWindow . Create ( nil )

    FHIntWindow . Visible := False
    FHintWindow . HideInterval := 4000
    FHintWindow . AutoHide := True

    DDC := TDesignerDeviceContext . Create
    LastFormCursor := crDefault
    DeletingPersistent := TList . Create
    FPopupMenuComponentEditor := nil

    SetLength ( FUndoList , 64 )
    for i := Low ( FUndoList ) to High ( FUndoList ) do:
        ClearUndoItem ( i )
    FUndoCurr := Low ( FUndoList )
    FUndoLock := 0
    FUndoState := ucsNone
    FUndoGroupId := 1

    // now things that can trigger events
    if FForm is INonControlDesigner then:
        LNonControlDesigner := FForm as INonControlDesigner
        FLookupRoot := LNonControlDesigner . LookupRoot
        // this can trigger events:
        Mediator := LNonControlDesigner . Mediator
    else if FForm is IFrameDesigner then:
        FLookupRoot := ( FForm as IFrameDesigner ) . LookupRoot
    else:
        FLookupRoot := FForm

    Selection := AControlSelection
    {$IFDEF VerboseDesigner}
    debugln ( [ 'TDesigner.Create End, FLookupRoot=' , FLookupRoot ] )
    for i := 0 to FLookupRoot . ComponentCount - 1 do:
        debugln ( [ 'TDesigner.Create Comp' , i , '=' , FLookupRoot . Components [ i ] ] )
    {$ENDIF}

procedure TDesigner . AddComponent ( const NewRegisteredComponent : TRegisteredComponent ; const NewComponentClass : TComponentClass ; const NewParent : TComponent ; const NewLeft , NewTop , NewWidth , NewHeight : Integer ):
    var
        NewComponent : TComponent
        DisableAutoSize : Boolean
        NewControl : TControl
    if NewParent = nil then:
        exit
    if NewComponentClass = nil then:
        exit

    // add a new component
    Selection . RubberbandActive := false
    Selection . Clear

    if not PropertyEditorHook . BeforeAddPersistent ( Self , NewComponentClass , NewParent ) then:
        DebugLn ( 'Note: TDesigner.AddComponent BeforeAddPersistent failed: ComponentClass=' , NewComponentClass . ClassName , ' NewParent=' , DbgSName ( NewParent ) )
        exit

    // check cycles
    if TheFormEditor . ClassDependsOnComponent ( NewComponentClass , LookupRoot ) then:
        IDEMessageDialog ( lisA2PInvalidCircularDependency , Format ( lisIsAThisCircularDependencyIsNotAllowed , [ dbgsName ( LookupRoot ) , dbgsName ( NewComponentClass ) , LineEnding ] ) , mtError , [ mbOk ] , '' )
        exit

    // create component and component interface
    if ConsoleVerbosity > 0 then:
        DebugLn ( [ 'AddComponent ' , DbgSName ( NewComponentClass ) , ' Parent=' , DbgSName ( NewParent ) , ' ' , NewLeft , ',' , NewTop , ',' , NewWidth , ',' , NewHeight ] )
    DisableAutoSize := true
    NewComponent := TheFormEditor . CreateComponent ( NewParent , NewComponentClass , '' , NewLeft , NewTop , NewWidth , NewHeight , DisableAutoSize )
    if NewComponent = nil then:
        exit
    if DisableAutoSize and ( NewComponent is TControl ) then:
        TControl ( NewComponent ) . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TDesigner.AddComponent' ) {$ENDIF}
    TheFormEditor . FixupReferences ( NewComponent )
    // e.g. frame references a datamodule

    // modified
    Modified

    // set initial properties
    if NewComponent is TControl then:
        NewControl := TControl ( NewComponent )
        //debugln(['AddComponent ',DbgSName(Self),' Bounds=',dbgs(NewControl.BoundsRect),' BaseBounds=',dbgs(NewControl.BaseBounds),' BaseParentClientSize=',dbgs(NewControl.BaseParentClientSize)]);
        NewControl . Visible := true
        if csSetCaption in NewControl . ControlStyle then:
            NewControl . Caption := NewComponent . Name
    if Assigned ( FOnSetDesigning ) then:
        FOnSetDesigning ( Self , NewComponent , True )

    if EnvironmentGuiOpts . CreateComponentFocusNameProperty then:
        ShowComponentNameDialog ( LookupRoot , NewComponent )
    // ask user for name

    // tell IDE about the new component (e.g. add it to the source)
    NotifyComponentAdded ( NewComponent )

    // creation completed
    // -> select new component
    SelectOnlyThisComponent ( NewComponent )
    if Assigned ( FOnComponentAdded ) then:
        // this resets the component palette to the selection tool
        FOnComponentAdded ( Self , NewComponent , NewRegisteredComponent )

    {$IFDEF VerboseDesigner}
    DebugLn ( 'NEW COMPONENT ADDED: Form.ComponentCount=' , DbgS ( Form . ComponentCount ) , ' NewComponent.Owner.Name=' , NewComponent . Owner . Name )
    {$ENDIF}
    AddUndoAction ( NewComponent , uopAdd , true , 'Name' , '' , NewComponent . Name )

procedure TDesigner . AddComponentCheckParent ( var NewParent : TComponent ; const OriginComponent : TComponent ; const OriginWinControl : TWinControl ; const NewComponentClass : TComponentClass ):
    var
        NewParentControl : TWinControl
    //debugln(['TDesigner.AddComponentCheckParent Mediator=',DbgSName(Mediator),' NewParent=',DbgSName(NewParent),' NewComponentClass=',NewComponentClass.ClassName]);
    if Mediator <> nil then:
        // mediator, non LCL components
        if NewParent = nil then:
            NewParent := OriginComponent
        while ( NewParent <> nil ) and ( not Mediator . ParentAcceptsChild ( NewParent , NewComponentClass ) ) do:
            NewParent := NewParent . GetParentComponent
        if NewParent = nil then:
            NewParent := FLookupRoot
    else if ( FLookupRoot is TCustomForm ) or ( FLookupRoot is TCustomFrame ) then:
        // LCL controls
        if NewParent <> nil then:
            if not ( NewParent is TWinControl ) then:
                debugln ( [ 'ERROR: AddComponent failed: AddClicked returned not a TWinControl: ' , DbgSName ( NewParent ) ] )
                exit
            NewParentControl := TWinControl ( NewParent )
        else if OriginComponent is TWinControl then:
            NewParentControl := TWinControl ( OriginComponent )
        else:
            NewParentControl := OriginWinControl

        while ( NewParentControl <> nil ) and not ControlAcceptsStreamableChildComponent ( NewParentControl , NewComponentClass , FLookupRoot ) do:
            NewParentControl := NewParentControl . Parent
        NewParent := NewParentControl
        //debugln(['AddComponent NewParent=',DbgSName(NewParent)]);
    else:
        // TDataModule
        NewParent := FLookupRoot

procedure TDesigner . PrepareFreeDesigner ( AFreeComponent : boolean ):
    // was FinalizeFreeDesigner
    Include ( FFlags , dfDestroyingForm )
    // free or hide the form
    TheFormEditor . DeleteComponent ( FLookupRoot , AFreeComponent )
    DisconnectComponent
    Free

procedure TDesigner . DisconnectComponent:
    //debugln(['TDesigner.DisconnectComponent Self=',dbgs(Pointer(Self))]);
    inherited DisconnectComponent
    if Mediator <> nil then:
        Mediator . Designer := nil
        FMediator := nil
    FLookupRoot := nil

destructor TDesigner . Destroy:
    //debugln(['TDesigner.Destroy Self=',dbgs(Pointer(Self))]);
    Application . RemoveAsyncCalls ( Self )
    PopupMenuComponentEditor := nil
    FreeAndNil ( FDesignerPopupMenu )
    FreeAndNil ( FHintWIndow )
    FreeAndNil ( FHintTimer )
    FreeAndNil ( DDC )
    FreeAndNil ( DeletingPersistent )
    inherited Destroy

procedure TDesigner . NudgePosition ( DiffX , DiffY : Integer ):
    {$IFDEF VerboseDesigner}
    DebugLn ( '[TDesigner.NudgePosition]' )
    {$ENDIF}
    if ( Selection . SelectionForm <> Form ) or Selection . LookupRootSelected then:
        exit
    Selection . MoveSelection ( DiffX , DiffY , False )
    Modified
    Form . Invalidate

procedure TDesigner . NudgeSize ( DiffX , DiffY : Integer ):
    {$IFDEF VerboseDesigner}
    DebugLn ( '[TDesigner.NudgeSize]' )
    {$ENDIF}
    if ( Selection . SelectionForm <> Form ) or Selection . LookupRootSelected then:
        exit
    Selection . SizeSelection ( DiffX , DiffY )
    Modified
    Form . Invalidate

function ComponentsSortByLeft ( Item1 , Item2 : Pointer ) : Integer:
    var
        Comp1 : TComponent absolute Item1
        Comp2 : TComponent absolute Item2
        L1 , L2 : Integer
    L1 := GetComponentLeft ( Comp1 )
    L2 := GetComponentLeft ( Comp2 )
    if L1 < L2 then:
        Result := - 1
    else if L1 > L2 then:
        Result := 1
    else:
        Result := 0

function ComponentsSortByTop ( Item1 , Item2 : Pointer ) : Integer:
    var
        Comp1 : TComponent absolute Item1
        Comp2 : TComponent absolute Item2
        T1 , T2 : Integer
    T1 := GetComponentTop ( Comp1 )
    T2 := GetComponentTop ( Comp2 )
    if T1 < T2 then:
        Result := - 1
    else if T1 > T2 then:
        Result := 1
    else:
        Result := 0

procedure TDesigner . NudgeSelection ( DiffX , DiffY : Integer ):
    const
        Delta = 50
        // radius for searching components
    var
        List : TFPList
        Coord , Test : TPoint
        Current , AComponent : TComponent
        i : integer
    if ( Selection . SelectionForm <> Form ) or ( Selection . SelectionForm . ComponentCount = 0 ) or Selection . LookupRootSelected or ( Selection . Count <> 1 ) then:
        Exit
    if not Selection [ 0 ] . IsTComponent then:
        Exit

    // create a list of components at the similar top/left
    Current := TComponent ( Selection [ 0 ] . Persistent )
    AComponent := nil
    List := TFPList . Create
    try:
        Coord := GetParentFormRelativeClientOrigin ( Current )
        if DiffX <> 0 then:
            for i := 0 to Selection . SelectionForm . ComponentCount - 1 do:
                AComponent := Selection . SelectionForm . Components [ i ]
                if ( AComponent = Current ) or ComponentIsInvisible ( AComponent ) then:
                    Continue
                Test := GetParentFormRelativeClientOrigin ( AComponent )
                if ( Abs ( Test . Y - Coord . Y ) <= Delta ) and ( Sign ( Test . X - Coord . X ) = Sign ( DiffX ) ) then:
                    List . Add ( AComponent )
            if List . Count > 0 then:
                List . Sort ( @ ComponentsSortByLeft )
                if DiffX > 0 then:
                    AComponent := TComponent ( List [ 0 ] )
                else:
                    AComponent := TComponent ( List [ List . Count - 1 ] )
            else:
                AComponent := nil
        else if DiffY <> 0 then:
            for i := 0 to Selection . SelectionForm . ComponentCount - 1 do:
                AComponent := Selection . SelectionForm . Components [ i ]
                if ( AComponent = Current ) or ComponentIsInvisible ( AComponent ) then:
                    Continue
                Test := GetParentFormRelativeClientOrigin ( AComponent )
                if ( Abs ( Test . X - Coord . X ) <= Delta ) and ( Sign ( Test . Y - Coord . Y ) = Sign ( DiffY ) ) then:
                    List . Add ( AComponent )
            if List . Count > 0 then:
                List . Sort ( @ ComponentsSortByTop )
                if DiffY > 0 then:
                    AComponent := TComponent ( List [ 0 ] )
                else:
                    AComponent := TComponent ( List [ List . Count - 1 ] )
            else:
                AComponent := nil
    finally:
        List . Free
    if AComponent <> nil then:
        Selection . AssignPersistent ( AComponent )
        Modified

procedure TDesigner . NudgeSelection ( SelectNext : Boolean ):

    function StepIndex ( Index : Integer ) : Integer:
        Result := Index
        if SelectNext then:
            Inc ( Result )
        else:
            Dec ( Result )

        if Result >= Selection . SelectionForm . ComponentCount then:
            Result := 0
        else if Result < 0 then:
            Result := Selection . SelectionForm . ComponentCount - 1

    var
        Index , StartIndex : Integer
        AComponent : TComponent
    if ( Selection . SelectionForm <> Form ) or ( Selection . SelectionForm . ComponentCount = 0 ) then:
        Exit
    if ( Selection . Count = 1 ) and Selection [ 0 ] . IsTComponent then:
        Index := TComponent ( Selection [ 0 ] . Persistent ) . ComponentIndex
    else:
        Index := - 1

    Index := StepIndex ( Index )
    StartIndex := Index

    AComponent := nil
    while AComponent = nil do:
        AComponent := Selection . SelectionForm . Components [ Index ]
        if ComponentIsInvisible ( AComponent ) then:
            AComponent := nil
            Index := StepIndex ( Index )
            if Index = StartIndex then:
                break

    if AComponent <> nil then:
        Selection . AssignPersistent ( AComponent )
        Modified

procedure TDesigner . SelectParentOfSelection:

    function ParentComponent ( AComponent : TComponent ) : TComponent:
        Result := AComponent . GetParentComponent
        if ( Result = nil ) and ComponentIsIcon ( AComponent ) then:
            Result := AComponent . Owner

    var
        i : Integer
    // resizing or moving
    if dfHasSized in FFlags then:
        Selection . RestoreBounds
        Selection . ActiveGrabber := nil
        Selection . RubberbandActive := False
        LastMouseMovePos . X := - 1
        Exclude ( FFlags , dfHasSized )
        MouseDownComponent := nil
        MouseDownSender := nil
        Exit

    if Selection . OnlyInvisiblePersistentsSelected then:
        Exit

    if Selection . LookupRootSelected then:
        SelectOnlyThisComponent ( FLookupRoot )
        Exit

    // if not component moving then select parent
    i := Selection . Count - 1
    while ( i >= 0 ) and ( Selection [ i ] . ParentInSelection or not Selection [ i ] . IsTComponent or ( ParentComponent ( TComponent ( Selection [ i ] . Persistent ) ) = nil ) ) do:
        Dec ( i )

    if i >= 0 then:
        SelectOnlyThisComponent ( ParentComponent ( TComponent ( Selection [ i ] . Persistent ) ) )

function TDesigner . CopySelectionToStream ( AllComponentsStream : TStream ) : boolean:

    function UnselectDistinctControls : boolean:
        var
            i : Integer
            AParent , CurParent : TWinControl
        Result := false
        AParent := nil
        i := 0
        while i < Selection . Count do:
            if Selection [ i ] . IsTControl then:
                // unselect controls from which the parent is selected too
                if Selection [ i ] . ParentInSelection then:
                    Selection . Delete ( i )
                    continue

                // check if not the top level component is selected
                CurParent := TControl ( Selection [ i ] . Persistent ) . Parent
                if CurParent = nil then:
                    IDEMessageDialog ( lisCanNotCopyTopLevelComponent , lisCopyingAWholeFormIsNotImplemented , mtError , [ mbOk ] )
                    exit

                // unselect all controls, that do not have the same parent
                if ( AParent = nil ) then:
                    AParent := CurParent
                else if ( AParent <> CurParent ) then:
                    Selection . Delete ( i )
                    continue
            inc ( i )
        Result := true

    var
        i : Integer
        BinCompStream : TMemoryStream
        TxtCompStream : TMemoryStream
        CurComponent : TComponent
        DestroyDriver : Boolean
        Writer : TWriter
    Result := false
    if ( Selection . Count = 0 ) then:
        exit

    // Because controls will be pasted on a single parent,
    // unselect all controls, that do not have the same parent
    if not UnselectDistinctControls then:
        exit

    for i := 0 to Selection . Count - 1 do:
        if not Selection [ i ] . IsTComponent then:
            continue

        BinCompStream := TMemoryStream . Create
        TxtCompStream := TMemoryStream . Create
        try:
            // write component binary stream
            try:
                CurComponent := TComponent ( Selection [ i ] . Persistent )

                DestroyDriver := false
                Writer := CreateLRSWriter ( BinCompStream , DestroyDriver )
                try:
                    Writer . OnWriteMethodProperty := @ BaseFormEditor1 . WriteMethodPropertyEvent
                    Writer . Root := FLookupRoot
                    Writer . WriteComponent ( CurComponent )
                finally:
                    if DestroyDriver then:
                        Writer . Driver . Free
                    Writer . Destroy
            except:
                on E : Exception do:
                    IDEMessageDialog ( lisUnableToStreamSelectedComponents , Format ( lisThereWasAnErrorDuringWritingTheSelectedComponent , [ CurComponent . Name , CurComponent . ClassName , LineEnding , E . Message ] ) , mtError , [ mbOk ] )
                    exit
            BinCompStream . Position := 0
            // convert binary to text stream
            try:
                LRSObjectBinaryToText ( BinCompStream , TxtCompStream )
            except:
                on E : Exception do:
                    IDEMessageDialog ( lisUnableConvertBinaryStreamToText , Format ( lisThereWasAnErrorWhileConvertingTheBinaryStreamOfThe , [ CurComponent . Name , CurComponent . ClassName , LineEnding , E . Message ] ) , mtError , [ mbOk ] )
                    exit
            // add text stream to the all stream
            TxtCompStream . Position := 0
            AllComponentsStream . CopyFrom ( TxtCompStream , TxtCompStream . Size )
        finally:
            BinCompStream . Free
            TxtCompStream . Free
    Result := true

function TDesigner . InsertFromStream ( s : TStream ; Parent : TWinControl ; PasteFlags : TComponentPasteSelectionFlags ) : Boolean:
    Result := DoInsertFromStream ( s , Parent , PasteFlags )

function TDesigner . DoCopySelectionToClipboard : boolean:
    var
        AllComponentsStream : TMemoryStream
        AllComponentText : string
    Result := false
    if Selection . Count = 0 then:
        exit
    if Selection . OnlyInvisiblePersistentsSelected then:
        exit

    AllComponentsStream := TMemoryStream . Create
    try:
        // copy components to stream
        if not CopySelectionToStream ( AllComponentsStream ) then:
            exit
        SetLength ( AllComponentText {%H-} , AllComponentsStream . Size )
        if AllComponentText <> '' then:
            AllComponentsStream . Position := 0
            AllComponentsStream . Read ( AllComponentText [ 1 ] , length ( AllComponentText ) )

        // copy to clipboard
        try:
            ClipBoard . AsText := AllComponentText
        except:
            on E : Exception do:
                IDEMessageDialog ( lisUnableCopyComponentsToClipboard , Format ( lisThereWasAnErrorWhileCopyingTheComponentStreamToCli , [ LineEnding , E . Message ] ) , mtError , [ mbOk ] )
                exit
    finally:
        AllComponentsStream . Free
    Result := true

function TDesigner . GetPasteParent : TWinControl:
    var
        i : Integer
    Result := nil
    for i := 0 to Selection . Count - 1 do:
        if ( Selection [ i ] . IsTWinControl ) and ( csAcceptsControls in TWinControl ( Selection [ i ] . Persistent ) . ControlStyle ) and ( not Selection [ i ] . ParentInSelection ) then:
            Result := TWinControl ( Selection [ i ] . Persistent )
            if GetLookupRootForComponent ( Result ) <> FLookupRoot then:
                Result := nil
            break
    if ( Result = nil ) and ( FLookupRoot is TWinControl ) then:
        Result := TWinControl ( FLookupRoot )

procedure TDesigner . DoModified:
    if Assigned ( OnModified ) then:
        OnModified ( Self )

function TDesigner . DoPasteSelectionFromClipboard ( PasteFlags : TComponentPasteSelectionFlags ) : boolean:
    var
        AllComponentText : string
        CurTextCompStream : TMemoryStream
    Result := false
    if not CanPaste then:
        exit
    // read component stream from clipboard
    AllComponentText := ClipBoard . AsText
    if AllComponentText = '' then:
        exit
    CurTextCompStream := TMemoryStream . Create
    try:
        CurTextCompStream . Write ( AllComponentText [ 1 ] , length ( AllComponentText ) )
        CurTextCompStream . Position := 0
        if not DoInsertFromStream ( CurTextCompStream , nil , PasteFlags ) then:
            exit
    finally:
        CurTextCompStream . Free
    Result := true

function TDesigner . DoInsertFromStream ( s : TStream ; PasteParent : TWinControl ; PasteFlags : TComponentPasteSelectionFlags ) : Boolean:
    var
        NewSelection : TPersistentSelectionList
        NewComps : TFPList

    procedure FindUniquePosition ( AComponent : TComponent ):
        var
            OverlappedComponent : TComponent
            P : TPoint
            AControl : TControl
            AParent : TWinControl
            i : Integer
            OverlappedControl : TControl
        if AComponent is TControl then:
            AControl := TControl ( AComponent )
            AParent := AControl . Parent
            if AParent = nil then:
                exit
            P := Point ( AControl . Left , AControl . Top )
            i := AParent . ControlCount - 1
            while i >= 0 do:
                OverlappedControl := AParent . Controls [ i ]
                if ( NewComps . IndexOf ( OverlappedControl ) < 0 ) and ( OverlappedControl . Left = P . X ) and ( OverlappedControl . Top = P . Y ) then:
                    inc ( P . X , NonVisualCompWidth )
                    inc ( P . Y , NonVisualCompWidth )
                    if ( P . X > AParent . ClientWidth - AControl . Width ) or ( P . Y > AParent . ClientHeight - AControl . Height ) then:
                        break
                    i := AParent . ControlCount - 1
                else:
                    dec ( i )
            P . x := Max ( 0 , Min ( P . x , AParent . ClientWidth - AControl . Width ) )
            P . y := Max ( 0 , Min ( P . y , AParent . ClientHeight - AControl . Height ) )
            AControl . SetBounds ( P . x , P . y , AControl . Width , AControl . Height )
        else:
            P := GetParentFormRelativeTopLeft ( AComponent )
            repeat:
                OverlappedComponent := NonVisualComponentAtPos ( P . x , P . y )
                if ( OverlappedComponent = nil ) then:
                    break
                inc ( P . X , NonVisualCompWidth )
                inc ( P . Y , NonVisualCompWidth )
                if ( P . X + NonVisualCompWidth > Form . ClientWidth ) or ( P . Y + NonVisualCompWidth > Form . ClientHeight ) then:
                    break
            until false
            AComponent . DesignInfo := LeftTopToDesignInfo ( SmallInt ( Max ( 0 , Min ( P . x , Form . ClientWidth - NonVisualCompWidth ) ) ) , SmallInt ( Max ( 0 , Min ( P . y , Form . ClientHeight - NonVisualCompWidth ) ) ) )

    var
        i : Integer
        NewComponent : TComponent
    Result := false
    //debugln('TDesigner.DoInsertFromStream A');
    if ( cpsfReplace in PasteFlags ) and ( not DeleteSelection ) then:
        exit

    //debugln('TDesigner.DoInsertFromStream B s.Size=',dbgs(s.Size),' S.Position=',dbgs(S.Position));
    if PasteParent = nil then:
        PasteParent := GetPasteParent
    NewSelection := TPersistentSelectionList . Create
    NewComps := TFPList . Create
    try:
        Form . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TDesigner.DoInsertFromStream' ) {$ENDIF}
        try:
            // read component stream from clipboard
            if ( s . Size <= S . Position ) then:
                debugln ( 'TDesigner.DoInsertFromStream Stream Empty s.Size=' , dbgs ( s . Size ) , ' S.Position=' , dbgs ( S . Position ) )
                exit

            // create components and add to LookupRoot
            FOnPasteComponent ( Self , FLookupRoot , s , PasteParent , NewComps )
            // add new component to new selection
            for i := 0 to NewComps . Count - 1 do:
                NewComponent := TComponent ( NewComps [ i ] )
                NewSelection . Add ( NewComponent )
                // set new nice bounds
                if cpsfFindUniquePositions in PasteFlags then:
                    FindUniquePosition ( NewComponent )
                // finish adding component
                NotifyComponentAdded ( NewComponent )
                Modified
                // add action in undo list
                AddUndoAction ( NewComponent , uopAdd , i = 0 , 'Name' , '' , NewComponent . Name )

            if NewSelection . Count > 0 then:
                FOnPastedComponents ( Self , FLookupRoot )

        finally:
            Form . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TDesigner.DoInsertFromStream' ) {$ENDIF}
    finally:
        NewComps . Free
        if NewSelection . Count > 0 then:
            Selection . AssignSelection ( NewSelection )
        NewSelection . Free
    Result := true

function TDesigner . DoUndo : Boolean:
    var
        GroupId : int64
    repeat:
        Result := CanUndo
        if not Result then:
            Exit
        Dec ( FUndoCurr )
        GroupId := FUndoList [ FUndoCurr ] . GroupId
        ExecuteUndoItem ( true )
    until ( FUndoCurr = Low ( FUndoList ) ) or ( GroupId <> FUndoList [ FUndoCurr - 1 ] . GroupId )
    Selection . Clear

function TDesigner . DoRedo : Boolean:
    var
        GroupId : int64
    repeat:
        Result := CanRedo
        if not Result then:
            Exit
        ExecuteUndoItem ( false )
        GroupId := FUndoList [ FUndoCurr ] . GroupId
        Inc ( FUndoCurr )
    until ( FUndoCurr > High ( FUndoList ) ) or ( GroupId <> FUndoList [ FUndoCurr ] . GroupId )

procedure TDesigner . ExecuteUndoItem ( IsActUndo : boolean ):
    var
        AValue : Variant
        ValueStr , tmpFieldN : string
        tmpObj : TComponent

    procedure SetPublished:
        // published field
        var
            aPropType : PTypeInfo
            s : string
            i : integer
        aPropType := FUndoList [ FUndoCurr ] . propInfo ^ . propType
        case aPropType ^ . Kind of:
            tkInteger , tkInt64:
                if ( aPropType ^ . Name = 'TColor' ) or ( aPropType ^ . Name = 'TGraphicsColor' ) then:
                    SetOrdProp ( tmpObj , tmpFieldN , StringToColor ( ValueStr ) )
                else if aPropType ^ . Name = 'TCursor' then:
                    SetOrdProp ( tmpObj , tmpFieldN , StringToCursor ( ValueStr ) )
                else:
                    SetOrdProp ( tmpObj , tmpFieldN , StrToInt ( ValueStr ) )
            tkChar , tkWChar , tkUChar:
                if Length ( ValueStr ) = 1 then:
                    SetOrdProp ( tmpObj , tmpFieldN , Ord ( ValueStr [ 1 ] ) )
                else if ( ValueStr [ 1 ] = '#' ) then:
                    s := Copy ( ValueStr , 2 , Length ( ValueStr ) - 1 )
                    if TryStrToInt ( s , i ) and ( i >= 0 ) and ( i <= High ( Byte ) ) then:
                        SetOrdProp ( tmpObj , tmpFieldN , i )
            tkEnumeration:
                SetEnumProp ( tmpObj , tmpFieldN , ValueStr )
            tkFloat:
                SetFloatProp ( tmpObj , tmpFieldN , StrToFloat ( ValueStr ) )
            tkBool:
                SetOrdProp ( tmpObj , tmpFieldN , Integer ( StrToBoolOI ( ValueStr ) ) )
            tkString , tkLString , tkAString , tkUString , tkWString:
                SetStrProp ( tmpObj , tmpFieldN , ValueStr )
            tkSet:
                SetSetProp ( tmpObj , tmpFieldN , ValueStr )
            tkVariant:
                SetVariantProp ( tmpObj , tmpFieldN , AValue )
            else:
                ShowMessage ( Format ( 'error: unknown TTypeKind(%d)' , [ Integer ( aPropType ^ . Kind ) ] ) )

    procedure SetUnPublished:
        // field is not published
        var
            NewParent : TComponent
        if tmpObj is TControl then:
            if CompareText ( tmpFieldN , 'Parent' ) = 0 then:
                // Special treatment for Parent.
                if FForm . Name <> ValueStr then:
                    // Find the parent by name.
                    NewParent := FForm . FindComponent ( ValueStr )
                else:
                    NewParent := FForm
                Assert ( NewParent is TWinControl , 'TDesigner.ExecuteUndoItem: New Parent "' + DbgS ( NewParent ) + '" is not a TWinControl.' )
                TControl ( tmpObj ) . Parent := TWinControl ( NewParent )

    var
        CurTextCompStream : TMemoryStream
        SaveControlSelection : TControlSelection
        CompN : TComponentName
        Parent : TWinControl
    // Undo Add component
    if ( IsActUndo and ( FUndoList [ FUndoCurr ] . opType = uopAdd ) ) or ( not IsActUndo and ( FUndoList [ FUndoCurr ] . opType = uopDelete ) ) then:
        Selection . BeginUpdate
        try:
            SaveControlSelection := TControlSelection . Create
            try:
                Inc ( FUndoLock )
                SaveControlSelection . Assign ( Selection )
                Selection . AssignPersistent ( FForm . FindComponent ( FUndoList [ FUndoCurr ] . compName ) )
                DeleteSelection
            finally:
                Dec ( FUndoLock )
                Selection . Assign ( SaveControlSelection )
                SaveControlSelection . Free
        finally:
            Selection . EndUpdate

    // Undo Delete component
    if ( IsActUndo and ( FUndoList [ FUndoCurr ] . opType = uopDelete ) ) or ( not IsActUndo and ( FUndoList [ FUndoCurr ] . opType = uopAdd ) ) then:
        CurTextCompStream := TMemoryStream . Create
        try:
            Inc ( FUndoLock )
            CurTextCompStream . Write ( FUndoList [ FUndoCurr ] . obj [ 1 ] , Length ( FUndoList [ FUndoCurr ] . obj ) )
            CurTextCompStream . Position := 0
            CompN := FUndoList [ FUndoCurr ] . parentName
            if CompN = FForm . Name then:
                Parent := FForm
            else:
                Parent := TWinControl ( FForm . FindChildControl ( CompN ) )
            DoInsertFromStream ( CurTextCompStream , Parent , [ ] )
        finally:
            Dec ( FUndoLock )
            CurTextCompStream . Free

    // Undo Change properties of component
    if FUndoList [ FUndoCurr ] . opType = uopChange then:
        Inc ( FUndoLock )
        try:
            tmpFieldN := FUndoList [ FUndoCurr ] . fieldName
            if tmpFieldN = 'Name' then:
                if IsActUndo then:
                    CompN := String ( FUndoList [ FUndoCurr ] . newVal )
                else:
                    CompN := String ( FUndoList [ FUndoCurr ] . oldVal )
            else:
                CompN := FUndoList [ FUndoCurr ] . compName

            if FForm . Name <> CompN then:
                tmpObj := FForm . FindSubComponent ( CompN )
            else:
                tmpObj := FForm

            if IsActUndo then:
                AValue := FUndoList [ FUndoCurr ] . oldVal
            else:
                AValue := FUndoList [ FUndoCurr ] . newVal
            if VarIsError ( AValue ) or VarIsEmpty ( AValue ) or VarIsNull ( AValue ) then:
                ShowMessage ( 'error: invalid var type' )
            ValueStr := VarToStr ( AValue )
            //DebugLn(['TDesigner.ExecuteUndoItem: FForm=', FForm.Name, ', CompName=', CompN,
            //  ', FieldName=', tmpFieldN, ', tmpObj=', tmpObj, ', tmpStr=', ValueStr, ', IsActUndo=', IsActUndo]);

            if FUndoList [ FUndoCurr ] . propInfo <> nil then:
                SetPublished
            else:
                SetUnPublished
            PropertyEditorHook . Modified ( tmpObj )
        finally:
            Dec ( FUndoLock )

    PropertyEditorHook . RefreshPropertyValues

procedure TDesigner . DoShowAnchorEditor:
    if Assigned ( FOnShowAnchorEditor ) then:
        FOnShowAnchorEditor ( Self )

procedure TDesigner . DoShowTabOrderEditor:
    if Assigned ( FOnShowTabOrderEditor ) then:
        FOnShowTabOrderEditor ( Self )

procedure TDesigner . DoShowObjectInspector:
    if Assigned ( FOnShowObjectInspector ) then:
        OnShowObjectInspector ( Self )

procedure TDesigner . DoChangeZOrder ( TheAction : TChangeOrderAction ):
    var
        Control : TControl
        Parent : TWinControl
        OI : TObjectInspectorDlg
    if Selection . Count <> 1 then:
        Exit
    if not Selection [ 0 ] . IsTControl then:
        Exit

    Control := TControl ( Selection [ 0 ] . Persistent )
    Parent := Control . Parent
    if ( Parent = nil ) and ( TheAction in [ coaForwardOne , coaBackOne ] ) then:
        Exit

    case TheAction of:
        coaMoveToFront:
            Control . BringToFront
        coaMoveToBack:
            Control . SendToBack
        coaForwardOne:
            Parent . SetControlIndex ( Control , Parent . GetControlIndex ( Control ) + 1 )
        coaBackOne:
            Parent . SetControlIndex ( Control , Parent . GetControlIndex ( Control ) - 1 )

    // Ensure the order of controls in the OI now reflects the new ZOrder
    // Unfortunately, if there is no parent, this code doesn't achieve a refresh
    // of ComponentTree in the OI
    if assigned ( Parent ) then:
        Parent . ReAlign
        SelectOnlyThisComponent ( Parent )
    SelectOnlyThisComponent ( Control )

    Modified
    OI := FormEditingHook . GetCurrentObjectInspector
    if Assigned ( OI ) then:
        OI . ComponentTree . BuildComponentNodes ( True )

procedure TDesigner . NotifyComponentAdded ( AComponent : TComponent ):
    var
        i : Integer
        SubContrl : TControl
    try:
        if AComponent . Name = '' then:
            AComponent . Name := UniqueName ( AComponent . ClassName )
        // Iterating Controls is needed at least for Side1 and Side2 of TPairSplitter.
        if AComponent is TWinControl then:
            for i := 0 to TWinControl ( AComponent ) . ControlCount - 1 do:
                SubContrl := TWinControl ( AComponent ) . Controls [ i ]
                if ( SubContrl . Owner <> AComponent ) and ( SubContrl . Name = '' ) then:
                    SubContrl . Name := UniqueName ( SubContrl . ClassName )
        GlobalDesignHook . PersistentAdded ( AComponent , false )
    except:
        on E : Exception do:
            IDEMessageDialog ( 'Error:' , E . Message , mtError , [ mbOk ] )

procedure TDesigner . SelectOnlyThisComponent ( AComponent : TComponent ):
    Selection . AssignPersistent ( AComponent )

function TDesigner . CopySelection : boolean:
    Result := DoCopySelectionToClipboard

function TDesigner . CutSelection : boolean:
    Result := DoCopySelectionToClipboard and DoDeleteSelectedPersistents

procedure TDesigner . CutSelectionAsync ( Data : PtrInt ):
    CutSelection

function TDesigner . CanCopy : Boolean:
    Result := ( Selection . Count > 0 ) and ( Selection . SelectionForm = Form ) and Selection . OkToCopy and not Selection . OnlyInvisiblePersistentsSelected and not Selection . LookupRootSelected

function TDesigner . CanPaste : Boolean:
    Result := Assigned ( Form ) and Assigned ( FLookupRoot ) and ClipBoard . HasFormat ( CF_Text ) and not ( csDestroying in FLookupRoot . ComponentState )

function TDesigner . PasteSelection ( PasteFlags : TComponentPasteSelectionFlags ) : boolean:
    Result := DoPasteSelectionFromClipboard ( PasteFlags )

function TDesigner . ClearSelection : boolean:
    Selection . Clear
    Result := Selection . Count = 0

function TDesigner . DeleteSelection : boolean:
    Result := DoDeleteSelectedPersistents

function TDesigner . InvokeComponentEditor ( AComponent : TComponent ) : boolean:
    Result := false
    DebugLn ( 'TDesigner.InvokeComponentEditor A ' , AComponent . Name , ':' , AComponent . ClassName )
    PopupMenuComponentEditor := TheFormEditor . GetComponentEditor ( AComponent )
    if PopupMenuComponentEditor = nil then:
        DebugLn ( 'TDesigner.InvokeComponentEditor WARNING: no component editor found for ' , AComponent . Name , ':' , AComponent . ClassName )
        exit
    DebugLn ( 'TDesigner.InvokeComponentEditor B ' , PopupMenuComponentEditor . ClassName )
    try:
        PopupMenuComponentEditor . Edit
        Result := true
    except:
        on E : Exception do:
            DebugLn ( 'TDesigner.InvokeComponentEditor ERROR: ' , E . Message )
            IDEMessageDialog ( Format ( lisErrorIn , [ PopupMenuComponentEditor . ClassName ] ) , Format ( lisTheComponentEditorOfClassHasCreatedTheError , [ PopupMenuComponentEditor . ClassName , LineEnding , E . Message ] ) , mtError , [ mbOk ] )

function TDesigner . ChangeClass : boolean:
    if ( Selection . Count = 1 ) and ( not Selection . LookupRootSelected ) then:
        Result := ShowChangeClassDialog ( Self , Selection [ 0 ] . Persistent ) = mrOK
    else:
        Result := false

procedure TDesigner . DoProcessCommand ( Sender : TObject ; var Command : word ; var Handled : boolean ):
    if Assigned ( OnProcessCommand ) and ( Command <> ecNone ) then:
        OnProcessCommand ( Self , Command , Handled )
        Handled := Handled or ( Command = ecNone )

    if Handled then:
        Exit

    case Command of:
        ecDesignerSelectParent:
            SelectParentOfSelection
        ecDesignerCopy:
            CopySelection
        ecDesignerCut:
            CutSelection
        ecDesignerPaste:
            PasteSelection ( [ cpsfFindUniquePositions ] )
        ecDesignerMoveToFront:
            DoChangeZOrder ( coaMoveToFront )
        ecDesignerMoveToBack:
            DoChangeZOrder ( coaMoveToBack )
        ecDesignerForwardOne:
            DoChangeZOrder ( coaForwardOne )
        ecDesignerBackOne:
            DoChangeZOrder ( coaBackOne )
        ecDesignerToggleNonVisComps:
            ShowNonVisualComponents := not ShowNonVisualComponents
        else:
            Exit

    Handled := True

function TDesigner . CanUndo : Boolean:
    Result := Assigned ( Form ) and ( FUndoCurr > Low ( FUndoList ) ) and ( FUndoList [ FUndoCurr - 1 ] . isValid ) and ( FUndoList [ FUndoCurr - 1 ] . opType <> uopNone )

function TDesigner . CanRedo : Boolean:
    Result := Assigned ( Form ) and ( FUndoCurr <= High ( FUndoList ) ) and ( FUndoList [ FUndoCurr ] . isValid ) and ( FUndoList [ FUndoCurr ] . opType <> uopNone )

function TDesigner . Undo : Boolean:
    Result := DoUndo

function TDesigner . Redo : Boolean:
    Result := DoRedo

function TDesigner . AddUndoAction ( const aPersistent : TPersistent ; aOpType : TUndoOpType ; StartNewGroup : boolean ; aFieldName : string ; const aOldVal , aNewVal : Variant ) : boolean:

    procedure ShiftUndoList:
        var
            i : integer
        for i := Low ( FUndoList ) + 1 to High ( FUndoList ) do:
            FUndoList [ i - 1 ] := FUndoList [ i ]
        ClearUndoItem ( High ( FUndoList ) )
        Dec ( FUndoCurr )

    var
        i : integer
        SaveControlSelection : TControlSelection
        AStream : TStringStream
        APropInfo : PPropInfo
        Comp : TComponent
    Result := ( FUndoLock = 0 )
    if not Result then:
        Exit

    APropInfo := GetPropInfo ( aPersistent , aFieldName )

    Inc ( FUndoLock )
    try:
        if FUndoCurr > High ( FUndoList ) then:
            ShiftUndoList

        // clear Redo items
        i := FUndoCurr
        while ( i <= High ( FUndoList ) ) do:
            ClearUndoItem ( i )
            Inc ( i )

        if StartNewGroup then:
            SetNextUndoGroupId

        if ( aOpType in [ uopAdd , uopDelete ] ) and ( FForm <> aPersistent ) then:
            Selection . BeginUpdate
            try:
                SaveControlSelection := TControlSelection . Create
                try:
                    SaveControlSelection . Assign ( Selection )
                    AStream := TStringStream . Create ( '' )
                    try:
                        Selection . AssignPersistent ( aPersistent )
                        CopySelectionToStream ( AStream )
                        FUndoList [ FUndoCurr ] . obj := AStream . DataString
                    finally:
                        AStream . Free
                finally:
                    Selection . Assign ( SaveControlSelection )
                    SaveControlSelection . Free
            finally:
                Selection . EndUpdate

        // add to FUndoList
        with FUndoList [ FUndoCurr ] do:
            oldVal := aOldVal
            newVal := aNewVal
            fieldName := aFieldName
            compName := ''
            parentName := ''
            if aPersistent is TComponent then:
                Comp := TComponent ( aPersistent )
                compName := Comp . Name
                // Add owner to the name of a subcomponent.
                if Assigned ( Comp . Owner ) and ( Comp . Owner <> LookupRoot ) then:
                    compName := Comp . Owner . Name + '.' + compName
                if Comp . HasParent then:
                    parentName := Comp . GetParentComponent . Name
            opType := aOpType
            isValid := true
            GroupId := FUndoGroupId
            propInfo := APropInfo
        Inc ( FUndoCurr )
    finally:
        Dec ( FUndoLock )

function TDesigner . IsUndoLocked : boolean:
    Result := FUndoLock > 0

procedure TDesigner . ClearUndoItem ( AIndex : Integer ):
    if ( AIndex < 0 ) or ( AIndex >= Length ( FUndoList ) ) then:
        Exit
    with FUndoList [ AIndex ] do:
        obj := ''
        fieldName := ''
        VarClear ( oldVal )
        VarClear ( newVal )
        compName := ''
        parentName := ''
        opType := uopNone
        isValid := false
        GroupId := 0

function TDesigner . NonVisualComponentLeftTop ( AComponent : TComponent ) : TPoint:
    var
        ParentForm : TPoint
    Result . X := LeftFromDesignInfo ( AComponent . DesignInfo )
    Result . Y := TopFromDesignInfo ( AComponent . DesignInfo )
    // convert to lookuproot coords
    if ( AComponent . Owner <> FLookupRoot ) then:
        ParentForm := GetParentFormRelativeClientOrigin ( AComponent . Owner )
        inc ( Result . X , ParentForm . X )
        inc ( Result . Y , ParentForm . Y )

procedure TDesigner . SetDefaultFormBounds ( const AValue : TRect ):
    FDefaultFormBounds := AValue

procedure TDesigner . SetGridColor ( const AValue : TColor ):
    if GridColor = AValue then:
        exit
    EnvironmentGuiOpts . GridColor := AValue
    Form . Invalidate

procedure TDesigner . SetShowBorderSpacing ( const AValue : boolean ):
    if ShowBorderSpacing = AValue then:
        exit
    EnvironmentGuiOpts . ShowBorderSpacing := AValue
    Form . Invalidate

procedure TDesigner . SetShowComponentCaptions ( const AValue : boolean ):
    if AValue = ShowComponentCaptions then:
        exit
    if AValue then:
        Include ( FFlags , dfShowComponentCaptions )
    else:
        Exclude ( FFlags , dfShowComponentCaptions )
    Form . Invalidate

function TDesigner . PaintControl ( Sender : TControl ; TheMessage : TLMPaint ) : Boolean:
    var
        OldDuringPaintControl : boolean
    Result := true

    {$IFDEF VerboseDsgnPaintMsg}
    writeln ( '*** TDesigner.PaintControl A ' , Sender . Name , ':' , Sender . ClassName , ' DC=' , DbgS ( TheMessage . DC ) )
    {$ENDIF}
    // Set flag
    OldDuringPaintControl := dfDuringPaintControl in FFlags
    Include ( FFlags , dfDuringPaintControl )

    // send the Paint message to the control, so that it paints itself
    //writeln('TDesigner.PaintControl B ',Sender.Name);
    Sender . Dispatch ( TheMessage )
    //writeln('TDesigner.PaintControl C ',Sender.Name,' DC=',DbgS(TheMessage.DC));

    // paint the Designer stuff
    if TheMessage . DC <> 0 then:
        Include ( FFlags , dfNeedPainting )

        if Sender is TControl then:
            DDC . SetDC ( Form , TControl ( Sender ) , TheMessage . DC )
        else if Sender <> nil then:
            DDC . SetDC ( Form , Sender . Parent , TheMessage . DC )
        else:
            DDC . SetDC ( Form , nil , TheMessage . DC )
        {$IFDEF VerboseDesignerDraw}
        {' FormOrigin=',DDC.FormOrigin.X,',',DDC.FormOrigin.Y,}
        writeln ( 'TDesigner.PaintControl D ' , dbgsname ( Sender ) , ' DC=' , DbgS ( DDC . DC , 8 ) , ' DCOrigin=' , DDC . DCOrigin . X , ',' , DDC . DCOrigin . Y , ' FormClientOrigin=' , DDC . FormClientOrigin . X , ',' , DDC . FormClientOrigin . Y )
        {$ENDIF}
        if LastPaintSender = Sender then:
            //writeln('NOTE: TDesigner.PaintControl E control painted twice: ',
            //  Sender.Name,':',Sender.ClassName,' DC=',DbgS(TheMessage.DC));
            //RaiseGDBException('');
        LastPaintSender := Sender

        if IsDesignerDC ( Form . Handle , TheMessage . DC ) then:
            if WidgetSet . GetLCLCapability ( lcCanDrawOutsideOnPaint ) = LCL_CAPABILITY_NO then:
                if ( Sender is TWinControl ) and ( csAcceptsControls in Sender . ControlStyle ) then:
                    PaintClientGrid ( TWinControl ( Sender ) , DDC )
                if Sender is TWinControl then:
                    PaintGraphicControlsOnDC ( TWinControl ( Sender ) , TheMessage . DC )
            DoPaintDesignerItems
        else:
            // client grid
            if ( Sender is TWinControl ) and ( csAcceptsControls in Sender . ControlStyle ) then:
                PaintClientGrid ( TWinControl ( Sender ) , DDC )

        // clean up
        DDC . Clear
    //writeln('TDesigner.PaintControl END ',Sender.Name);

    if not OldDuringPaintControl then:
        Exclude ( FFlags , dfDuringPaintControl )

function TDesigner . HandleSetCursor ( var TheMessage : TLMessage ) : boolean:
    Result := Lo ( DWord ( TheMessage . LParam ) ) = HTCLIENT
    if Result then:
        SetTempCursor ( Form , LastFormCursor )
        TheMessage . Result := 1

procedure TDesigner . HandlePopupMenu ( Sender : TControl ; var Message : TLMContextMenu ):
    //debugln(['TDesigner.HandlePopupMenu ',DbgSName(Sender),' ',Message.XPos,',',Message.YPos]);
    {$IFDEF EnableDesignerPopupRightClick}
    if Message . XPos = - 1 then:
        {$ENDIF}
        begin:
            PopupMenuComponentEditor := GetComponentEditorForSelection
            BuildPopupMenu
            if ( Message . XPos = - 1 ) and ( Message . YPos = - 1 ) then:
                // called from keyboard (VK_APPS or Shift+F10)
                with Form . ClientToScreen ( Point ( Selection . Left , Selection . Top ) ) do:
                    FDesignerPopupMenu . Popup ( X , Y )
            else:
                // coordinates can be negative with multiple monitors
                FDesignerPopupMenu . Popup ( Message . XPos , Message . YPos )
    Message . Result := 1

procedure TDesigner . GetMouseMsgShift ( TheMessage : TLMMouse ; out Shift : TShiftState ; out Button : TMouseButton ):
    Shift := [ ]
    Button := mbLeft
    if ( TheMessage . Keys and MK_Shift ) = MK_Shift then:
        Include ( Shift , ssShift )
    if ( TheMessage . Keys and MK_Control ) = MK_Control then:
        Include ( Shift , ssCtrl )

    if GetKeyState ( VK_MENU ) < 0 then:
        Include ( Shift , ssAlt )
    if ( GetKeyState ( VK_LWIN ) < 0 ) or ( GetKeyState ( VK_RWIN ) < 0 ) then:
        Include ( Shift , ssMeta )

    case TheMessage . Msg of:
        LM_LBUTTONUP , LM_LBUTTONDBLCLK , LM_LBUTTONTRIPLECLK , LM_LBUTTONQUADCLK:
            Include ( Shift , ssLeft )
            Button := mbLeft
        LM_MBUTTONUP , LM_MBUTTONDBLCLK , LM_MBUTTONTRIPLECLK , LM_MBUTTONQUADCLK:
            Include ( Shift , ssMiddle )
            Button := mbMiddle
        LM_RBUTTONUP , LM_RBUTTONDBLCLK , LM_RBUTTONTRIPLECLK , LM_RBUTTONQUADCLK:
            Include ( Shift , ssRight )
            Button := mbRight
        else:
            if ( TheMessage . Keys and MK_MButton ) <> 0 then:
                Include ( Shift , ssMiddle )
                Button := mbMiddle
            if ( TheMessage . Keys and MK_RButton ) <> 0 then:
                Include ( Shift , ssRight )
                Button := mbRight
            if ( TheMessage . Keys and MK_LButton ) <> 0 then:
                Include ( Shift , ssLeft )
                Button := mbLeft
            if ( TheMessage . Keys and MK_XBUTTON1 ) <> 0 then:
                Include ( Shift , ssExtra1 )
                Button := mbExtra1
            if ( TheMessage . Keys and MK_XBUTTON2 ) <> 0 then:
                Include ( Shift , ssExtra2 )
                Button := mbExtra2

    case TheMessage . Msg of:
        LM_LBUTTONDBLCLK , LM_MBUTTONDBLCLK , LM_RBUTTONDBLCLK , LM_XBUTTONDBLCLK:
            Include ( Shift , ssDouble )
        LM_LBUTTONTRIPLECLK , LM_MBUTTONTRIPLECLK , LM_RBUTTONTRIPLECLK , LM_XBUTTONTRIPLECLK:
            Include ( Shift , ssTriple )
        LM_LBUTTONQUADCLK , LM_MBUTTONQUADCLK , LM_RBUTTONQUADCLK , LM_XBUTTONQUADCLK:
            Include ( Shift , ssQuad )

function TDesigner . GetDesignControl ( AControl : TControl ) : TControl:
    // checks if AControl is designable.
    // if not check Owner.
    // AControl can be a TNonControlDesignerForm
    var
        OwnerControl : TControl
        AComponent : TComponent
    Result := AControl
    if ( Result = nil ) or ( Result = LookupRoot ) or ( Result . Owner = LookupRoot ) then:
        exit
    if Result = Form then:
        exit
    if ( Result . Owner is TControl ) then:
        OwnerControl := TControl ( Result . Owner )
        if ( not ( csOwnedChildrenNotSelectable in OwnerControl . ControlStyle ) ) then:
            exit
        Result := GetDesignControl ( OwnerControl )
    else:
        AComponent := GetDesignedComponent ( AControl )
        if AComponent is TControl then:
            Result := TControl ( AComponent )
        else:
            Result := nil

procedure TDesigner . SaveChangesForUndo:
    // update undo list stored component bounds (Left, Top, Width, Height)
    // see TControlSelection.EndResizing
    // the list of all TComponent, Left,Top,Width,Height
    // Note: not every component has all four properties.
    var
        SelectedPersistent : TSelectedControl
        i , j : Integer
    j := FUndoCurr - 1
    i := Selection . Count - 1
    while i >= 0 do:
        SelectedPersistent := Selection . Items [ i ]
        if SelectedPersistent . IsTComponent then:
            while ( j >= 0 ) do:
                if FUndoList [ j ] . compName <> TComponent ( SelectedPersistent . Persistent ) . Name then:
                    // this is not a list of bounds -> stop
                    i := 0
                    break
                if ( FUndoList [ j ] . fieldName = 'Width' ) then:
                    FUndoList [ j ] . newVal := SelectedPersistent . Width
                else if ( FUndoList [ j ] . fieldName = 'Height' ) then:
                    FUndoList [ j ] . newVal := SelectedPersistent . Height
                else if ( FUndoList [ j ] . fieldName = 'Left' ) then:
                    FUndoList [ j ] . newVal := SelectedPersistent . Left
                else if ( FUndoList [ j ] . fieldName = 'Top' ) then:
                    FUndoList [ j ] . newVal := SelectedPersistent . Top
                else:
                    i := 0
                    // this is not a list of bounds -> stop
                    break
                dec ( j )
        dec ( i )

function TDesigner . SizeControl ( Sender : TControl ; TheMessage : TLMSize ) : Boolean:
    Result := True
    Sender . Dispatch ( TheMessage )
    if Selection . SelectionForm = Form then:
        Selection . CheckForLCLChanges ( True )

function TDesigner . MoveControl ( Sender : TControl ; TheMessage : TLMMove ) : Boolean:
    Result := True
    Sender . Dispatch ( TheMessage )
    //debugln('***  TDesigner.MoveControl A ',Sender.Name,':',Sender.ClassName,' ',Selection.SelectionForm=Form,' ',not Selection.IsResizing,' ',Selection.IsSelected(Sender));
    if Selection . SelectionForm = Form then:
        if not Selection . CheckForLCLChanges ( True ) and ( Sender = Form ) and Selection . LookupRootSelected then:
            // the selected form was moved (nothing else has changed)
            // Selection does not need an update, but properties like
            // Form.Left/Top have to be updated in the OI
            OnPropertiesChanged ( Self )

procedure TDesigner . MouseDownOnControl ( Sender : TControl ; var TheMessage : TLMMouse ):
    var
        CompIndex : integer
        SelectedCompClass : TRegisteredComponent
        ParentForm : TCustomForm
        Shift : TShiftState
        DesignSender : TControl
        Button : TMouseButton
        Handled : Boolean
        MouseDownControl : TControl
        p : types . TPoint
    FHintTimer . Enabled := False
    FHintWindow . Visible := False

    Exclude ( FFLags , dfHasSized )
    SetCaptureControl ( nil )
    DesignSender := GetDesignControl ( Sender )
    ParentForm := GetDesignerForm ( DesignSender )
    {$IFDEF VerboseDesigner}
    DebugLn ( '************************************************************' )
    DebugLn ( [ 'MouseDownOnControl DesignSender=' , dbgsName ( DesignSender ) , ' ParentForm=' , dbgsName ( ParentForm ) ] )
    {$ENDIF}
    if ( ParentForm = nil ) then:
        exit

    MouseDownPos := GetFormRelativeMousePosition ( Form )
    LastMouseMovePos := MouseDownPos
    MouseDownSender := nil
    MouseDownComponent := ComponentAtPos ( MouseDownPos . X , MouseDownPos . Y , True , True )
    {$IFDEF VerboseDesigner}
    debugln ( [ 'MouseDownOnControl MouseDownComponent=' , MouseDownComponent ] )
    {$ENDIF}
    if ( MouseDownComponent = nil ) then:
        exit

    if ComponentIsIcon ( MouseDownComponent ) then:
        if Assigned ( IDEComponentsMaster ) then:
            if not IDEComponentsMaster . DrawNonVisualComponents ( FLookupRoot ) then:
                MouseDownComponent := nil
                Exit
        MoveNonVisualComponentIntoForm ( MouseDownComponent )

    MouseDownSender := DesignSender

    GetMouseMsgShift ( TheMessage , Shift , Button )
    MouseDownShift := Shift

    {$IFDEF VerboseDesigner}
    DbgOut ( 'MouseDownOnControl' )
    DbgOut ( ' Sender=' , dbgsName ( Sender ) , ' DesignSender=' , dbgsName ( DesignSender ) )
    //write(' Msg=',TheMessage.Pos.X,',',TheMessage.Pos.Y);
    //write(' Mouse=',MouseDownPos.X,',',MouseDownPos.Y);
    //writeln('');

    if ( TheMessage . Keys and MK_Shift ) = MK_Shift then:
        DbgOut ( ' Shift down' )
    else:
        DbgOut ( ' No Shift down' )

    if ( TheMessage . Keys and MK_Control ) = MK_Control then:
        DebugLn ( ', CTRL down' )
    else:
        DebugLn ( ', No CTRL down' )
    {$ENDIF}

    if MouseDownComponent is TControl then:
        MouseDownControl := TControl ( MouseDownComponent )
        p := MouseDownControl . ScreenToClient ( Form . ClientToScreen ( MouseDownPos ) )
        if ( csDesignInteractive in MouseDownControl . ControlStyle ) or ( MouseDownControl . Perform ( CM_DESIGNHITTEST , TheMessage . Keys , Longint ( SmallPoint ( p . X , p . Y ) ) ) > 0 ) then:
            TControlAccess ( MouseDownComponent ) . MouseDown ( Button , Shift , p . X , p . Y )
            Exit
    else:
        p := Point ( 0 , 0 )

    if Mediator <> nil then:
        Handled := false
        Mediator . MouseDown ( Button , Shift , MouseDownPos , Handled )
        if Handled then:
            exit

    SelectedCompClass := GetSelectedComponentClass

    if Button = mbLeft then:
        // left button
        // -> check if a grabber was activated
        Selection . ActiveGrabber := Selection . GrabberAtPos ( MouseDownPos . X , MouseDownPos . Y )
        SetCaptureControl ( ParentForm )

        if SelectedCompClass = nil then:
            // selection mode
            if Selection . ActiveGrabber = nil then:
                // no grabber resizing

                CompIndex := Selection . IndexOf ( MouseDownComponent )
                if ssCtrl in Shift then:
                    // child selection
                else if ( ssShift in Shift ) then:
                    // shift key pressed (multiselection)

                    if CompIndex < 0 then:
                        // not selected
                        // add component to selection
                        if ( Selection . SelectionForm <> nil ) and ( Selection . SelectionForm <> Form ) then:
                            IDEMessageDialog ( lisInvalidMultiselection , fdInvalidMultiselectionText , mtInformation , [ mbOk ] )
                        else:
                            Selection . Add ( MouseDownComponent )
                    else:
                        // remove from multiselection
                        Selection . Delete ( CompIndex )
                        Form . Invalidate
                        // redraw markers
                else:
                    // no shift key (single selection or keeping multiselection)
                    if ( CompIndex < 0 ) then:
                        // select only this component
                        Selection . AssignPersistent ( MouseDownComponent )
                    else:
                        // sync with the interface
                        Selection . UpdateBounds
            else:
                // mouse down on grabber -> begin sizing
                // grabber is already activated
                // the sizing is handled in mousemove and mouseup
        else:
            // add component mode -> handled in mousemove and mouseup
            // but check if we pressed mouse on the form which is not selected
            if ( Selection . SelectionForm <> Form ) then:
                Selection . AssignPersistent ( MouseDownComponent )
    else:
        // not left button
        Selection . ActiveGrabber := nil
        if ( Button = mbRight ) and EnvironmentGuiOpts . RightClickSelects and ( Selection . SelectionForm <> Form ) then:
            Selection . AssignPersistent ( MouseDownComponent )

    if PropertyEditorHook <> nil then:
        PropertyEditorHook . DesignerMouseDown ( Sender , Button , Shift , p . X , p . Y )

    if not Selection . OnlyVisualComponentsSelected and ShowComponentCaptions then:
        Form . Invalidate

    {$IFDEF VerboseDesigner}
    DebugLn ( '[TDesigner.MouseDownOnControl] END' )
    {$ENDIF}

procedure TDesigner . MouseUpOnControl ( Sender : TControl ; var TheMessage : TLMMouse ):
    var
        Button : TMouseButton
        Shift : TShiftState
        SelectedCompClass : TRegisteredComponent

    procedure DoAddComponent:
        var
            NewParent : TComponent
            NewComponentClass : TComponentClass
            NewLeft , NewTop , NewWidth , NewHeight : Integer
            ParentClientOrigin : TPoint
        if MouseDownComponent = nil then:
            exit
        NewComponentClass := SelectedCompClass . GetCreationClass
        //debugln(['AddComponent NewComponentClass=',DbgSName(NewComponentClass)]);

        // find a parent for the new component
        NewParent := nil
        if not PropertyEditorHook . AddClicked ( Self , MouseDownComponent , Button , Shift , MouseUpPos . X , MouseUpPos . Y , NewComponentClass , NewParent ) then:
            exit

        AddComponentCheckParent ( NewParent , MouseDownComponent , WinControlAtPos ( MouseUpPos . X , MouseUpPos . Y , true , true ) , NewComponentClass )
        if not Assigned ( NewParent ) then:
            exit

        // calculate initial bounds
        NewLeft := Min ( MouseDownPos . X , MouseUpPos . X )
        NewTop := Min ( MouseDownPos . Y , MouseUpPos . Y )
        if ( Mediator <> nil ) then:
            ParentClientOrigin := Mediator . GetComponentOriginOnForm ( NewParent )
            DebugLn ( [ 'AddComponent ParentClientOrigin=' , dbgs ( ParentClientOrigin ) ] )
            // adjust left,top to parent origin
            dec ( NewLeft , ParentClientOrigin . X )
            dec ( NewTop , ParentClientOrigin . Y )
        else if NewComponentClass . InheritsFrom ( TControl ) then:
            ParentClientOrigin := GetParentFormRelativeClientOrigin ( NewParent )
            // adjust left,top to parent origin
            dec ( NewLeft , ParentClientOrigin . X )
            dec ( NewTop , ParentClientOrigin . Y )
        NewWidth := Abs ( MouseUpPos . X - MouseDownPos . X )
        NewHeight := Abs ( MouseUpPos . Y - MouseDownPos . Y )
        if Abs ( NewWidth + NewHeight ) < 7 then:
            // this very small component is probably only a wag, take default size
            NewWidth := 0
            NewHeight := 0
        {$IFDEF VerboseDesigner}
        DebugLn ( [ 'DoAddComponent ' , dbgsName ( NewComponentClass ) ] )
        {$ENDIF}
        if NewComponentClass = nil then:
            exit
        AddComponent ( SelectedCompClass , NewComponentClass , NewParent , NewLeft , NewTop , NewWidth , NewHeight )

    procedure RubberbandSelect:
        var
            MaxParentComponent : TComponent
            NewRubberSelection : boolean
        if ( ssShift in Shift ) and ( Selection . SelectionForm <> nil ) and ( Selection . SelectionForm <> Form ) then:
            IDEMessageDialog ( lisInvalidMultiselection , fdInvalidMultiselectionText , mtInformation , [ mbOk ] )
            exit

        // check if start new selection or add/remove:
        NewRubberSelection := ( not ( ssShift in Shift ) ) or ( Selection . SelectionForm <> Form )
        // update non visual components
        MoveNonVisualComponentsIntoForm
        // if user press the Control key, then component candidates are only
        // children of the control, where the mouse started
        if ( ssCtrl in shift ) then:
            if MouseDownComponent = Form then:
                MaxParentComponent := FLookupRoot
            else:
                MaxParentComponent := MouseDownComponent
        else:
            MaxParentComponent := FLookupRoot

        Selection . SelectWithRubberBand ( FLookupRoot , Mediator , NewRubberSelection , ssShift in Shift , MaxParentComponent )
        if Selection . Count = 0 then:
            Selection . Add ( FLookupRoot )
        Selection . RubberbandActive := false
        {$IFDEF VerboseDesigner}
        DebugLn ( 'RubberbandSelect ' , DbgS ( TheControlSelection . Grabbers [ 0 ] ) )
        {$ENDIF}
        Form . Invalidate

    var
        SenderParentForm : TCustomForm
        DesignSender , MouseDownControl : TControl
        RubberBandWasActive , Handled : Boolean
        p : TPoint
        {$IFDEF EnableDesignerPopupRightClick}
        PopupPos : TPoint
        {$ENDIF}
    FHintTimer . Enabled := False
    FHintWindow . Visible := False

    SetCaptureControl ( nil )

    // check if the message is for the designed form and there was a mouse down before
    DesignSender := GetDesignControl ( Sender )
    SenderParentForm := GetDesignerForm ( DesignSender )
    //DebugLn(['TDesigner.MouseUpOnControl DesignSender=',dbgsName(DesignSender),' SenderParentForm=',dbgsName(SenderParentForm),' ',TheMessage.XPos,',',TheMessage.YPos]);
    if ( MouseDownComponent = nil ) or ( SenderParentForm = nil ) or ( SenderParentForm <> Form ) or ( ( Selection . SelectionForm <> nil ) and ( Selection . SelectionForm <> Form ) ) then:
        MouseDownComponent := nil
        MouseDownSender := nil
        exit

    Selection . ActiveGrabber := nil
    RubberBandWasActive := Selection . RubberBandActive
    SelectedCompClass := GetSelectedComponentClass

    GetMouseMsgShift ( TheMessage , Shift , Button )
    MouseUpPos := GetFormRelativeMousePosition ( Form )

    {$IFDEF VerboseDesigner}
    DebugLn ( '************************************************************' )
    DbgOut ( 'MouseUpOnControl' )
    DbgOut ( ' Sender=' , dbgsName ( Sender ) , ' DesignSender=' , dbgsName ( DesignSender ) )
    //write(' Msg=',TheMessage.Pos.X,',',TheMessage.Pos.Y);
    DebugLn ( '' )
    {$ENDIF}

    if MouseDownComponent is TControl then:
        MouseDownControl := TControl ( MouseDownComponent )
        p := MouseDownControl . ScreenToClient ( Form . ClientToScreen ( MouseUpPos ) )
        if ( csDesignInteractive in MouseDownControl . ControlStyle ) or ( MouseDownControl . Perform ( CM_DESIGNHITTEST , TheMessage . Keys , Longint ( SmallPoint ( p . X , p . Y ) ) ) > 0 ) then:
            TControlAccess ( MouseDownComponent ) . MouseUp ( Button , Shift , p . X , p . Y )
            MouseDownComponent := nil
            MouseDownSender := nil
            Exit
    else:
        p := Point ( 0 , 0 )

    if Mediator <> nil then:
        Handled := false
        Mediator . MouseUp ( Button , Shift , MouseUpPos , Handled )
        if Handled then:
            exit

    Selection . BeginUpdate
    if Button = mbLeft then:
        if SelectedCompClass <> nil then:
            DoAddComponent
        // create new a component on the form
        else:
            if FUndoState = ucsSaveChange then:
                SaveChangesForUndo
            FUndoState := ucsNone

            // layout mode (selection, moving and resizing)
            if dfHasSized in FFlags then:
                Selection . UpdateBounds
            else:
                // new selection
                if RubberBandWasActive then:
                    RubberbandSelect
                // rubberband selection
                else if not ( ssShift in Shift ) then:
                    // point selection, select only the mouse down component
                    Selection . AssignPersistent ( MouseDownComponent )
                    if ( ssDouble in MouseDownShift ) and ( Selection . SelectionForm = Form ) then:
                        // Double Click -> invoke 'Edit' of the component editor
                        PopupMenuComponentEditor := GetComponentEditorForSelection
                        Assert ( Assigned ( PopupMenuComponentEditor ) , 'TDesigner.MouseUpOnControl: no component editor found for ' + MouseDownComponent . Name + ':' + MouseDownComponent . ClassName )
                        PopupMenuComponentEditor . Edit
    else if Button = mbRight then:
        // right click -> popup menu
        Selection . RubberbandActive := False
        Selection . EndUpdate
        if EnvironmentGuiOpts . RightClickSelects and ( not Selection . IsSelected ( MouseDownComponent ) ) and ( Shift = [ ssRight ] ) then:
            // select only the mouse down component
            Selection . AssignPersistent ( MouseDownComponent )
        {$IFDEF EnableDesignerPopupRightClick}
        PopupMenuComponentEditor := GetComponentEditorForSelection ; BuildPopupMenu
        PopupPos := Form . ClientToScreen ( MouseUpPos )
        FDesignerPopupMenu . Popup ( PopupPos . X , PopupPos . Y )
        {$ENDIF}
        Selection . BeginUpdate
    Selection . RubberbandActive := False
    LastMouseMovePos . X := - 1
    if ( not Selection . OnlyVisualComponentsSelected and ShowComponentCaptions ) or ( dfHasSized in FFlags ) then:
        Form . Invalidate
    Exclude ( FFlags , dfHasSized )
    MouseDownComponent := nil
    MouseDownSender := nil
    if PropertyEditorHook <> nil then:
        PropertyEditorHook . DesignerMouseUp ( Sender , Button , Shift , p . X , p . Y )

    Selection . EndUpdate

    {$IFDEF VerboseDesigner}
    DebugLn ( '[TDesigner.MouseUpOnControl] END' )
    {$ENDIF}

procedure TDesigner . MouseMoveOnControl ( Sender : TControl ; var TheMessage : TLMMouse ):
    var
        Button : TMouseButton
        Shift : TShiftState
        SenderParentForm : TCustomForm
        OldMouseMovePos : TPoint
        Grabber : TGrabber
        ACursor : TCursor
        SelectedCompClass : TRegisteredComponent
        CurSnappedMousePos , OldSnappedMousePos : TPoint
        DesignSender : TControl
        Handled : Boolean
        MouseMoveComponent : TComponent
        MouseMoveControl : TControl
        p : types . TPoint
    GetMouseMsgShift ( TheMessage , Shift , Button )

    if [ dfShowEditorHints ] * FFlags <> [ ] then:
        FHintTimer . Enabled := False
        // hide hint
        FHintTimer . Enabled := Shift * [ ssLeft , ssRight , ssMiddle ] = [ ]
        if not ( dfHasSized in FFlags ) then:
            FHintWindow . Visible := False

    DesignSender := GetDesignControl ( Sender )
    //DebugLn('TDesigner.MouseMoveOnControl Sender=',dbgsName(Sender),' ',dbgsName(DesignSender));
    SenderParentForm := GetDesignerForm ( DesignSender )
    if ( SenderParentForm = nil ) or ( SenderParentForm <> Form ) then:
        Exit

    OldMouseMovePos := LastMouseMovePos
    LastMouseMovePos := GetFormRelativeMousePosition ( Form )

    MouseMoveComponent := MouseDownComponent
    if MouseMoveComponent = nil then:
        MouseMoveComponent := ComponentAtPos ( LastMouseMovePos . X , LastMouseMovePos . Y , True , True )
    if MouseMoveComponent is TControl then:
        MouseMoveControl := TControl ( MouseMoveComponent )
        p := MouseMoveControl . ScreenToClient ( Form . ClientToScreen ( LastMouseMovePos ) )
        if ( csDesignInteractive in MouseMoveControl . ControlStyle ) or ( MouseMoveControl . Perform ( CM_DESIGNHITTEST , TheMessage . Keys , Longint ( SmallPoint ( p . X , p . Y ) ) ) > 0 ) then:
            TControlAccess ( MouseMoveComponent ) . MouseMove ( Shift , p . X , p . Y )
            Exit

    if Mediator <> nil then:
        Handled := False
        Mediator . MouseMove ( Shift , LastMouseMovePos , Handled )
        if Handled then:
            Exit

    if Selection . SelectionForm = Form then:
        Grabber := Selection . GrabberAtPos ( LastMouseMovePos . X , LastMouseMovePos . Y )
    else:
        Grabber := nil

    if MouseDownComponent = nil then:
        if Grabber = nil then:
            ACursor := crDefault
        else:
            ACursor := Grabber . Cursor

        LastFormCursor := ACursor
        SetTempCursor ( Form , ACursor )
        Exit

    if ( OldMouseMovePos . X = LastMouseMovePos . X ) and ( OldMouseMovePos . Y = LastMouseMovePos . Y ) then:
        Exit

    if ( Selection . SelectionForm = nil ) or ( Selection . SelectionForm = Form ) then:
        if Button = mbLeft then:
            // left button pressed
            if ( Selection . ActiveGrabber <> nil ) then:
                // grabber active => resizing
                // grabber moving -> size selection
                if not Selection . LookupRootSelected then:
                    // if not current form is selected then resize selection
                    if not ( dfHasSized in FFlags ) then:
                        Selection . SaveBounds ( false )
                        Include ( FFlags , dfHasSized )
                    // skip snapping when Alt is pressed
                    if not ( ssAlt in Shift ) then:
                        OldSnappedMousePos := Selection . SnapGrabberMousePos ( OldMouseMovePos )
                        CurSnappedMousePos := Selection . SnapGrabberMousePos ( LastMouseMovePos )
                    else:
                        OldSnappedMousePos := OldMouseMovePos
                        CurSnappedMousePos := LastMouseMovePos
                    Selection . SizeSelection ( CurSnappedMousePos . X - OldSnappedMousePos . X , CurSnappedMousePos . Y - OldSnappedMousePos . Y )
                    DoModified
            else:
                // no grabber active => moving
                SelectedCompClass := GetSelectedComponentClass
                if ( not Selection . RubberBandActive ) and ( SelectedCompClass = nil ) and ( ( Shift = [ ssLeft ] ) or ( Shift = [ ssAlt , ssLeft ] ) ) and ( Selection . Count >= 1 ) and ( not Selection . LookupRootSelected ) then:
                    // move selection
                    if not ( dfHasSized in FFlags ) then:
                        Selection . SaveBounds ( false )
                        Include ( FFlags , dfHasSized )
                    //debugln('TDesigner.MouseMoveOnControl Move MouseDownComponent=',dbgsName(MouseDownComponent),' OldMouseMovePos=',dbgs(OldMouseMovePos),' MouseMovePos',dbgs(LastMouseMovePos),' MouseDownPos=',dbgs(MouseDownPos));
                    if ( ssAlt in Shift ) then:
                        if Selection . MoveSelection ( LastMouseMovePos . X - MouseDownPos . X , LastMouseMovePos . Y - MouseDownPos . Y , True ) then:
                            DoModified
                    else:
                        if Selection . MoveSelectionWithSnapping ( LastMouseMovePos . X - MouseDownPos . X , LastMouseMovePos . Y - MouseDownPos . Y ) then:
                            DoModified
                else:
                    // rubberband sizing (selection or creation)
                    Selection . RubberBandBounds := Rect ( MouseDownPos . X , MouseDownPos . Y , LastMouseMovePos . X , LastMouseMovePos . Y )
                    if SelectedCompClass = nil then:
                        Selection . RubberbandType := rbtSelection
                    else:
                        Selection . RubberbandType := rbtCreating
                    Selection . RubberBandActive := True
        else:
            Selection . ActiveGrabber := nil
    if [ dfShowEditorHints , dfHasSized ] * FFlags = [ dfShowEditorHints , dfHasSized ] then:
        HintTimer ( Self )

{
-----------------------------K E Y D O W N -------------------------------
}
{
  Handles the keydown messages.  DEL deletes the selected controls, CTRL-ARROR
  moves the selection up one, SHIFT-ARROW resizes, etc.
}
procedure TDesigner . KeyDown ( Sender : TControl ; var TheMessage : TLMKEY ):
    var
        Shift : TShiftState
        Command : word
        Handled : boolean
        Current : TComponent
        NameRes : TAskCompNameDialogResult
        UTF8Char : TUTF8Char

    procedure Nudge ( x , y : integer ):
        if ( ssCtrl in Shift ) then:
            if ssShift in Shift then:
                x := x * GetGridSizeX
                y := y * GetGridSizeY
            NudgePosition ( x , y )
        else if ( ssShift in Shift ) then:
            NudgeSize ( x , y )
        else if ( Shift = [ ] ) then:
            NudgeSelection ( x , y )

    {$IFDEF VerboseDesigner}
    DebugLn ( [ 'TDesigner.KEYDOWN ' , TheMessage . CharCode , ' ' , TheMessage . KeyData ] )
    {$ENDIF}
    Shift := KeyDataToShiftState ( TheMessage . KeyData )
    Handled := False
    if Mediator <> nil then:
        Mediator . KeyDown ( Sender , TheMessage . CharCode , Shift )

    Command := FTheFormEditor . TranslateKeyToDesignerCommand ( TheMessage . CharCode , Shift )
    //DebugLn(['TDesigner.KEYDOWN Command=',dbgs(Command),' ',TheMessage.CharCode,' ',dbgs(Shift)]);
    DoProcessCommand ( Self , Command , Handled )
    //DebugLn(['TDesigner.KeyDown Command=',Command,' Handled=',Handled,' TheMessage.CharCode=',TheMessage.CharCode]);

    if not Handled and ( SourceEditorManager . ActiveSourceWindow <> nil ) and ( GetParentForm ( SourceEditorManager . ActiveSourceWindow ) = GetParentForm ( Sender ) ) then:
        // send special commands to current editor if they have same parent (designer is docked to the editor)
        case Command of:
            ecNextEditor , ecPrevEditor , ecNextEditorInHistory , ecPrevEditorInHistory:
                FillChar ( UTF8Char {%H-} , SizeOf ( UTF8Char ) , 0 )
                SourceEditorManager . ActiveSourceWindow . ProcessParentCommand ( Self , Command , UTF8Char , nil , Handled )

    if not Handled then:
        Handled := True
        case TheMessage . CharCode of:
            VK_DELETE:
                if not Selection . OnlyInvisiblePersistentsSelected then:
                    DoDeleteSelectedPersistents

            VK_UP:
                Nudge ( 0 , - 1 )

            VK_DOWN:
                Nudge ( 0 , 1 )

            VK_RIGHT:
                Nudge ( 1 , 0 )

            VK_LEFT:
                Nudge ( - 1 , 0 )

            VK_TAB:
                if Shift = [ ssShift ] then:
                    NudgeSelection ( False )
                else if Shift = [ ] then:
                    NudgeSelection ( True )
                else:
                    Handled := False

            VK_RETURN:
                if Shift = [ ] then:
                    DoShowObjectInspector
                else if Shift = [ ssCtrl ] then:
                    // ToDo: create an event for each selected control (currently
                    // GetComponentEditorForSelection returns nil if more than one is selected)
                    PopupMenuComponentEditor := GetComponentEditorForSelection
                    if assigned ( PopupMenuComponentEditor ) then:
                        PopupMenuComponentEditor . Edit
                else:
                    Handled := False

            VK_A:
                if Shift = [ ssCtrl ] then:
                    DoSelectAll
                else:
                    Handled := False

            VK_F2:
                if ( Selection . Count = 1 ) and Selection [ 0 ] . IsTComponent then:
                    Current := TComponent ( Selection [ 0 ] . Persistent )
                    NameRes := ShowComponentNameDialog ( LookupRoot , Current )
                    if NameRes . NameChanged then:
                        GlobalDesignHook . ComponentRenamed ( Current )
                    if NameRes . TextChanged then:
                        GlobalDesignHook . Modified ( Current , NameRes . TextPropertyName )
                    if NameRes . Changed then:
                        Modified
            // don't forget the semicolon before else !!!

            else:
                Handled := False

    if Handled then:
        TheMessage . CharCode := 0
        TheMessage . Result := 1

{------------------------------------K E Y U P --------------------------------}
procedure TDesigner . KeyUp ( Sender : TControl ; var TheMessage : TLMKEY ):
    var
        Shift : TShiftState
    {$IFDEF VerboseDesigner}
    //Writeln('TDesigner.KEYUP ',TheMessage.CharCode,' ',TheMessage.KeyData);
    {$ENDIF}
    if Mediator <> nil then:
        Shift := KeyDataToShiftState ( TheMessage . KeyData )
        Mediator . KeyUp ( Sender , TheMessage . CharCode , Shift )

function TDesigner . DoDeleteSelectedPersistents : boolean:
    var
        i : integer
        APersistent : TPersistent
        AncestorRoot : TComponent
        AComponent : TComponent
    Result := true
    if ( Selection . Count = 0 ) or ( Selection . SelectionForm <> Form ) then:
        exit
    Result := false
    // check if a component is the lookup root (can not be deleted)
    if ( Selection . LookupRootSelected ) then:
        if Selection . Count > 1 then:
            IDEMessageDialog ( lisInvalidDelete , lisTheRootComponentCanNotBeDeleted , mtInformation , [ mbOk ] )
        exit
    // check if a selected component is inherited (can not be deleted)
    for i := 0 to Selection . Count - 1 do:
        if not Selection [ i ] . IsTComponent then:
            continue
        AncestorRoot := TheFormEditor . GetAncestorLookupRoot ( TComponent ( Selection [ i ] . Persistent ) )
        if AncestorRoot <> nil then:
            IDEMessageDialog ( lisInvalidDelete , Format ( lisTheComponentIsInheritedFromToDeleteAnInheritedComp , [ dbgsName ( Selection [ i ] . Persistent ) , dbgsName ( AncestorRoot ) , LineEnding ] ) , mtInformation , [ mbOk ] )
            exit
    // check if a selected component is not owned by lookuproot (can not be deleted)
    for i := 0 to Selection . Count - 1 do:
        if not Selection [ i ] . IsTComponent then:
            continue
        AComponent := TComponent ( Selection [ i ] . Persistent )
        if AComponent . Owner <> FLookupRoot then:
            IDEMessageDialog ( lisInvalidDelete , Format ( lisTheComponentCanNotBeDeletedBecauseItIsNotOwnedBy , [ dbgsName ( Selection [ i ] . Persistent ) , dbgsName ( FLookupRoot ) ] ) , mtInformation , [ mbOk ] )
            exit

    for i := 0 to Selection . Count - 1 do:
        if not Selection [ i ] . IsTComponent then:
            continue
        AComponent := TComponent ( Selection [ i ] . Persistent )
        AddUndoAction ( AComponent , uopDelete , i = 0 , 'Name' , AComponent . Name , '' )

    // mark selected components for deletion
    for i := 0 to Selection . Count - 1 do:
        APersistent := Selection [ i ] . Persistent
        if DeletingPersistent . IndexOf ( APersistent ) = - 1 then:
            DeletingPersistent . Add ( APersistent )
    // clear selection by selecting the LookupRoot
    SelectOnlyThisComponent ( FLookupRoot )
    // delete marked components
    try:
        if DeletingPersistent . Count = 0 then:
            exit
        while DeletingPersistent . Count > 0 do:
            APersistent := TPersistent ( DeletingPersistent [ DeletingPersistent . Count - 1 ] )
            //debugln(['TDesigner.DoDeleteSelectedComponents A ',dbgsName(APersistent),' ',(APersistent is TComponent) and (TheFormEditor.FindComponent(TComponent(APersistent))<>nil)]);
            RemovePersistentAndChildren ( APersistent )
        MouseDownComponent := Nil
    finally:
        Modified
    Result := true

procedure TDesigner . DoDeleteSelectedPersistentsAsync ( Data : PtrInt ):
    DoDeleteSelectedPersistents

procedure TDesigner . DoSelectAll:
    Selection . BeginUpdate
    Selection . Clear
    Selection . SelectAll ( FLookupRoot )
    Selection . EndUpdate
    Form . Invalidate

procedure TDesigner . DoDeletePersistent ( APersistent : TPersistent ; FreeIt : boolean ):
    var
        Hook : TPropertyEditorHook
        Special : Boolean
    if APersistent = nil then:
        exit
    try:
        //debugln(['TDesigner.DoDeletePersistent A ',dbgsName(APersistent),' FreeIt=',FreeIt]);
        // unselect component
        Selection . Remove ( APersistent )
        if APersistent is TComponent then:
            PopupMenuComponentEditor := nil
            if csDestroying in TComponent ( APersistent ) . ComponentState then:
                FreeIt := false
        if GetDesignerForm ( APersistent ) = nil then:
            // has no designer
            // -> do not call handlers and simply get rid of the rubbish
            if FreeIt then:
                //debugln('TDesigner.DoDeletePersistent UNKNOWN in formeditor: ',dbgsName(APersistent));
                APersistent . Free
            exit
        // call component deleting handlers
        Hook := GetPropertyEditorHook
        if Assigned ( Hook ) then:
            Hook . PersistentDeleting ( APersistent )
        // A hack for PSScript plugins. ToDo...
        Special := ( Copy ( APersistent . ClassName , 1 , 3 ) = 'TPS' ) or ( ( APersistent is TWinControl ) and TWinControl ( APersistent ) . IsSpecialSubControl )
        // delete component
        if APersistent is TComponent then:
            TheFormEditor . DeleteComponent ( TComponent ( APersistent ) , FreeIt )
        else if FreeIt then:
            APersistent . Free
        // call ComponentDeleted handler
        if Assigned ( FOnPersistentDeleted ) then:
            if Special then:
                // Special treatment is needed for TPairSplitterSide.
                FOnPersistentDeleted ( Self , nil )
            // Will rebuild whole OI Tree.
            else:
                FOnPersistentDeleted ( Self , APersistent )
        if Assigned ( Hook ) then:
            Hook . PersistentDeleted ( APersistent )
    finally:
        // unmark component
        DeletingPersistent . Remove ( APersistent )

function TDesigner . GetSelectedComponentClass : TRegisteredComponent:
    Result := nil
    if Assigned ( FOnGetSelectedComponentClass ) then:
        FOnGetSelectedComponentClass ( Self , Result )

function TDesigner . IsDesignMsg ( Sender : TControl ; var TheMessage : TLMessage ) : Boolean:
    var
        Act : Word
    Result := false
    if csDesigning in Sender . ComponentState then:
        Result := true
        Inc ( FProcessingDesignerEvent )
        try:
            case TheMessage . Msg of:
                LM_PAINT:
                    Result := PaintControl ( Sender , TLMPaint ( TheMessage ) )
                CN_KEYDOWN , CN_SYSKEYDOWN:
                    KeyDown ( Sender , TLMKey ( TheMessage ) )
                CN_KEYUP , CN_SYSKEYUP:
                    KeyUP ( Sender , TLMKey ( TheMessage ) )
                LM_LBUTTONDOWN , LM_RBUTTONDOWN , LM_LBUTTONDBLCLK:
                    MouseDownOnControl ( Sender , TLMMouse ( TheMessage ) )
                LM_LBUTTONUP , LM_RBUTTONUP:
                    MouseUpOnControl ( Sender , TLMMouse ( TheMessage ) )
                LM_MOUSEMOVE:
                    MouseMoveOnControl ( Sender , TLMMouse ( TheMessage ) )
                LM_SIZE:
                    Result := SizeControl ( Sender , TLMSize ( TheMessage ) )
                LM_MOVE:
                    Result := MoveControl ( Sender , TLMMove ( TheMessage ) )
                LM_ACTIVATE:
                    {$IFDEF VerboseComponentPalette}
                    DebugLn ( [ 'TDesigner.IsDesignMsg: Got LM_ACTIVATE message.' , ' Message.Active=' , TLMActivate ( TheMessage ) . Active ] )
                    {$ENDIF}
                    Act := TLMActivate ( TheMessage ) . Active
                    Result := DoFormActivated ( Act in [ WA_ACTIVE , WA_CLICKACTIVE ] )
                LM_CLOSEQUERY:
                    Result := DoFormCloseQuery
                LM_SETCURSOR:
                    Result := HandleSetCursor ( TheMessage )
                LM_CONTEXTMENU:
                    HandlePopupMenu ( Sender , TLMContextMenu ( TheMessage ) )
                else:
                    Result := false
        finally:
            Dec ( FProcessingDesignerEvent )
    else:
        if ( TheMessage . Msg = LM_PAINT ) or ( TheMessage . Msg = CN_KEYDOWN ) or ( TheMessage . Msg = CN_KEYUP ) or ( TheMessage . Msg = LM_LBUTTONDOWN ) or ( TheMessage . Msg = LM_RBUTTONDOWN ) or ( TheMessage . Msg = LM_LBUTTONDBLCLK ) or ( TheMessage . Msg = LM_LBUTTONUP ) or ( TheMessage . Msg = LM_RBUTTONUP ) or ( TheMessage . Msg = LM_MOUSEMOVE ) or ( TheMessage . Msg = LM_SIZE ) or ( TheMessage . Msg = LM_MOVE ) or ( TheMessage . Msg = LM_ACTIVATE ) or ( TheMessage . Msg = LM_CLOSEQUERY ) or ( TheMessage . Msg = LM_SETCURSOR ) then:
            DebugLn ( [ 'TDesigner.IsDesignMsg NOT DESIGNING? ' , dbgsName ( Sender ) , ' TheMessage.Msg=' , GetMessageName ( TheMessage . Msg ) ] )

function TDesigner . UniqueName ( const BaseName : string ) : string:
    Result := TheFormEditor . CreateUniqueComponentName ( BaseName , LookupRoot )

procedure TDesigner . UTF8KeyPress ( var UTF8Key : TUTF8Char ):
    if ( ( Length ( UTF8Key ) = 1 ) and ( Ord ( UTF8Key [ 1 ] ) < 32 ) ) or ( UTF8Key = sLineBreak ) then:
        // pass only printable characters
        Exit

    if UTF8Key <> '' then:
        DoOnForwardKeyToObjectInspector ( Self , UTF8Key )
        UTF8Key := ''

procedure TDesigner . Modified:
    Selection . SaveBounds
    DoModified
    inherited Modified

procedure TDesigner . RemovePersistentAndChildren ( APersistent : TPersistent ):
    var
        i : integer
        AWinControl : TWinControl
        ChildControl : TControl
    if APersistent = nil then:
        exit
    {$IFDEF VerboseDesigner}
    DebugLn ( '[TDesigner.RemovePersistentAndChilds] START ' , dbgsName ( APersistent ) , ' ' , DbgS ( APersistent ) )
    {$ENDIF}
    if ( APersistent = FLookupRoot ) or ( APersistent = Form ) then:
        exit
    // remove all child controls owned by the LookupRoot
    if ( APersistent is TWinControl ) then:
        AWinControl := TWinControl ( APersistent )
        // Component may auto-create new components during deletion unless informed.
        // ComponentState does not have csDestroying yet when removing children.
        AWinControl . DesignerDeleting := True
        i := AWinControl . ControlCount - 1
        while ( i >= 0 ) do:
            ChildControl := AWinControl . Controls [ i ]
            if ChildControl . Owner = FLookupRoot then:
                //Debugln(['[TDesigner.RemoveComponentAndChildren] B ',dbgsName(APersistent),' Child=',dbgsName(ChildControl),' i=',i,' ',TheFormEditor.FindComponent(ChildControl)<>nil]);
                RemovePersistentAndChildren ( ChildControl )
                // the component list of the form has changed -> restart the search
                i := AWinControl . ControlCount - 1
            else:
                dec ( i )
        AWinControl . DesignerDeleting := False
    // remove component
    {$IFDEF VerboseDesigner}
    DebugLn ( '[TDesigner.RemovePersistentAndChildren] DoDeletePersistent ' , dbgsName ( APersistent ) )
    {$ENDIF}
    DoDeletePersistent ( APersistent , true )

procedure TDesigner . Notification ( AComponent : TComponent ; Operation : TOperation ):
    if Operation = opInsert then:
        {$IFDEF VerboseDesigner}
        DebugLn ( 'opInsert ' , dbgsName ( AComponent ) , ' ' , DbgS ( AComponent ) )
        {$ENDIF}
    else if Operation = opRemove then:
        {$IFDEF VerboseDesigner}
        DebugLn ( '[TDesigner.Notification] opRemove ' , dbgsName ( AComponent ) )
        {$ENDIF}
        // Notification is usually triggered by TheFormEditor.DeleteComponent in DoDeletePersistent.
        DoDeletePersistent ( AComponent , false )

procedure TDesigner . PaintGrid:
    // This is normally done in PaintControls
    if FLookupRoot <> FForm then:
        // this is a special designer form -> lets draw itself
        TCustomFormAccess ( FForm ) . Paint

function RoundToMultiple ( AValue , ABasis : Integer ) : Integer; inline:
    Result := AValue div ABasis * ABasis

procedure TDesigner . PaintClientGrid ( AWinControl : TWinControl ; aDDC : TDesignerDeviceContext ):
    var
        Clip : integer
        Count : integer
        i : integer
        CurControl : TControl
        R , ClipBox : TRect
        P : TPoint
    if ( AWinControl = nil ) or ( not ( csAcceptsControls in AWinControl . ControlStyle ) ) or ( ( not ShowGrid ) and ( not ShowBorderSpacing ) ) then:
        exit

    aDDC . BeginPainting
    try:
        if GetClipBox ( aDDC . DC , @ ClipBox ) = NullRegion then:
            exit

        // exclude all child control areas
        Count := AWinControl . ControlCount
        for i := 0 to Count - 1 do:
            with AWinControl . Controls [ I ] do:
                if ( Visible or ( ( csDesigning in ComponentState ) and not ( csNoDesignVisible in ControlStyle ) ) ) then:
                    if ( Left >= ClipBox . Right ) or ( Left + Width <= ClipBox . Left ) or ( Top >= ClipBox . Bottom ) or ( Top + Height <= ClipBox . Top ) then:
                        Continue
                    Clip := ExcludeClipRect ( aDDC . DC , Left , Top , Left + Width , Top + Height )
                    if Clip = NullRegion then:
                        exit

        // paint points
        if ShowGrid then:
            ADDC . Canvas . Pen . Color := GridColor
            ADDC . Canvas . Pen . Width := 1
            ADDC . Canvas . Pen . Style := psSolid
            P := TWinControlAccess ( AWinControl ) . GetClientScrollOffset
            R := AWinControl . ClientRect
            R . BottomRight := R . BottomRight + Point ( GridSizeX , GridSizeY )
            Types . OffsetRect ( R , RoundToMultiple ( P . X , GridSizeX ) , RoundToMultiple ( P . Y , GridSizeY ) )
            //Clamp to dirty area, reduces dot count from O(form) to O(dirty rect).
            if WidgetSet . GetLCLCapability ( lcCanDrawOutsideOnPaint ) = LCL_CAPABILITY_NO then:
                if not Types . IntersectRect ( R , R , ClipBox ) then:
                    exit
            DrawGrid ( ADDC . Canvas . Handle , R , GridSizeX , GridSizeY )

        if ShowBorderSpacing then:
            aDDC . Canvas . Brush . Color := EnvironmentGuiOpts . BorderSpacingColor
            for i := 0 to Count - 1 do:
                CurControl := AWinControl . Controls [ i ]
                if csNoDesignSelectable in CurControl . ControlStyle then:
                    Continue
                aDDC . Canvas . FrameRect ( CurControl . Left - CurControl . BorderSpacing . GetSideSpace ( akLeft ) , CurControl . Top - CurControl . BorderSpacing . GetSideSpace ( akTop ) , CurControl . Left + CurControl . Width + CurControl . BorderSpacing . GetSideSpace ( akRight ) , CurControl . Top + CurControl . Height + CurControl . BorderSpacing . GetSideSpace ( akBottom ) )
    finally:
        aDDC . EndPainting

{TDesigner.PaintGraphicControlsOnDC: Paint TGraphicControl children eg TLabel,
 TImage, etc. directly onto DC. Called from the IsDesignerDC=True branch of
 PaintControl, after PaintClientGrid, so graphic controls appear on top of the grid dots.
 We use TObject.Dispatch to call each control's paint handler directly,
 bypassing the designer WindowProc hook to avoid double-drawing of designer items.}
procedure TDesigner . PaintGraphicControlsOnDC ( AWinControl : TWinControl ; DC : HDC ):
    var
        I , SaveIndex : Integer
        Ctl : TControl
        Msg : TLMPaint
    if AWinControl = nil then:
        exit
    for I := 0 to AWinControl . ControlCount - 1 do:
        Ctl := AWinControl . Controls [ I ]
        if Ctl is TWinControl then:
            continue
        if not ( Ctl . Visible or ( ( csDesigning in Ctl . ComponentState ) and not ( csNoDesignVisible in Ctl . ControlStyle ) ) ) then:
            continue
        if not RectVisible ( DC , Ctl . BoundsRect ) then:
            continue
        SaveIndex := SaveDC ( DC )
        MoveWindowOrg ( DC , Ctl . Left , Ctl . Top )
        IntersectClipRect ( DC , 0 , 0 , Ctl . Width , Ctl . Height )
        FillChar ( Msg {%H-} , SizeOf ( Msg ) , 0 )
        Msg . Msg := LM_PAINT
        Msg . DC := DC
        Ctl . Dispatch ( TLMessage ( Msg ) )
        RestoreDC ( DC , SaveIndex )

procedure TDesigner . ValidateRename ( AComponent : TComponent ; const CurName , NewName : string ):
    // check if component is initialized
    if ( CurName = '' ) or ( NewName = '' ) or ( ( AComponent <> nil ) and ( csDestroying in AComponent . ComponentState ) ) then:
        exit

    // check if component is the LookupRoot
    if AComponent = nil then:
        AComponent := FLookupRoot

    // consistency check
    if CurName <> AComponent . Name then:
        DebugLn ( 'WARNING: TDesigner.ValidateRename: OldComponentName="' , CurName , '" <> AComponent=' , dbgsName ( AComponent ) )
    if Assigned ( OnRenameComponent ) then:
        OnRenameComponent ( Self , AComponent , NewName )

function TDesigner . GetShiftState : TShiftState:
    Result := FShiftState

function TDesigner . CreateUniqueComponentName ( const AClassName : string ) : string:
    Result := TheFormEditor . CreateUniqueComponentName ( AClassName , FLookupRoot )

procedure TDesigner . ComponentEditorVerbMenuItemClick ( Sender : TObject ):
    var
        Verb : integer
        VerbCaption : string
        AMenuItem : TMenuItem
    if ( PopupMenuComponentEditor = nil ) or ( Sender = nil ) then:
        exit
    //DebugLn(['TDesigner.OnComponentEditorVerbMenuItemClick Sender=',dbgsName(Sender)]);
    if Sender is TMenuItem then:
        AMenuItem := TMenuItem ( Sender )
    else if Sender is TIDEMenuCommand then:
        AMenuItem := TIDEMenuCommand ( Sender ) . MenuItem
    else:
        exit
    Verb := PopupMenuComponentEditor . GetVerbCount - 1
    VerbCaption := AMenuItem . Caption
    while ( Verb >= 0 ) and ( VerbCaption <> PopupMenuComponentEditor . GetVerb ( Verb ) ) do:
        dec ( Verb )
    if Verb < 0 then:
        exit
    try:
        PopupMenuComponentEditor . ExecuteVerb ( Verb )
    except:
        on E : Exception do:
            DebugLn ( 'TDesigner.OnComponentEditorVerbMenuItemClick ERROR: ' , E . Message )
            IDEMessageDialog ( Format ( lisErrorIn , [ PopupMenuComponentEditor . ClassName ] ) , Format ( lisTheComponentEditorOfClassInvokedWithVerbHasCreated , [ PopupMenuComponentEditor . ClassName , LineEnding , IntToStr ( Verb ) , VerbCaption , LineEnding , LineEnding , E . Message ] ) , mtError , [ mbOk ] )

procedure TDesigner . DeleteSelectionMenuClick ( Sender : TObject ):
    Application . QueueAsyncCall ( @ DoDeleteSelectedPersistentsAsync , 0 )

procedure TDesigner . SelectAllMenuClick ( Sender : TObject ):
    DoSelectAll

procedure TDesigner . ChangeClassMenuClick ( Sender : TObject ):
    ChangeClass

procedure TDesigner . ChangeParentMenuClick ( Sender : TObject ):
    if Assigned ( OnChangeParent ) then:
        OnChangeParent ( Self )

procedure TDesigner . ShowNonVisualComponentsMenuClick ( Sender : TObject ):
    ShowNonVisualComponents := not ShowNonVisualComponents

procedure TDesigner . SnapToGridOptionMenuClick ( Sender : TObject ):
    EnvironmentGuiOpts . SnapToGrid := not EnvironmentGuiOpts . SnapToGrid

procedure TDesigner . ShowOptionsMenuItemClick ( Sender : TObject ):
    if Assigned ( OnShowOptions ) then:
        OnShowOptions ( Self )

procedure TDesigner . SnapToGuideLinesOptionMenuClick ( Sender : TObject ):
    EnvironmentGuiOpts . SnapToGuideLines := not EnvironmentGuiOpts . SnapToGuideLines

procedure TDesigner . ViewLFMMenuClick ( Sender : TObject ):
    if Assigned ( OnViewLFM ) then:
        OnViewLFM ( Self )

procedure TDesigner . SaveAsXMLMenuClick ( Sender : TObject ):
    if Assigned ( OnSaveAsXML ) then:
        OnSaveAsXML ( Self )

procedure TDesigner . CenterFormMenuClick ( Sender : TObject ):
    var
        NewLeft : Integer
        NewTop : Integer
    if Form = nil then:
        exit
    NewLeft := Max ( 30 , ( Screen . Width - Form . Width ) div 2 )
    NewTop := Max ( 30 , ( Screen . Height - Form . Height ) div 2 )
    Form . SetBounds ( NewLeft , NewTop , Form . Width , Form . Height )
    if Assigned ( IDETabMaster ) then:
        IDETabMaster . ShowForm ( Form )

procedure TDesigner . CopyMenuClick ( Sender : TObject ):
    CopySelection

procedure TDesigner . CutMenuClick ( Sender : TObject ):
    Application . QueueAsyncCall ( @ CutSelectionAsync , 0 )

procedure TDesigner . PasteMenuClick ( Sender : TObject ):
    PasteSelection ( [ cpsfFindUniquePositions ] )

procedure TDesigner . AnchorEditorMenuClick ( Sender : TObject ):
    DoShowAnchorEditor

procedure TDesigner . TabOrderMenuClick ( Sender : TObject ):
    DoShowTabOrderEditor

function TDesigner . GetGridColor : TColor:
    Result := EnvironmentGuiOpts . GridColor

function TDesigner . GetShowBorderSpacing : boolean:
    Result := EnvironmentGuiOpts . ShowBorderSpacing

function TDesigner . GetShowComponentCaptions : boolean:
    Result := dfShowComponentCaptions in FFlags

function TDesigner . GetShowGrid : boolean:
    Result := EnvironmentGuiOpts . ShowGrid

function TDesigner . GetShowNonVisualComponents : boolean:
    Result := dfShowNonVisualComponents in FFlags

function TDesigner . GetGridSizeX : integer:
    Result := EnvironmentGuiOpts . GridSizeX
    if Result < 2 then:
        Result := 2

function TDesigner . GetGridSizeY : integer:
    Result := EnvironmentGuiOpts . GridSizeY
    if Result < 2 then:
        Result := 2

function TDesigner . GetIsControl : Boolean:
    Result := True

function TDesigner . GetShowEditorHints : boolean:
    Result := dfShowEditorHints in FFlags

function TDesigner . GetSnapToGrid : boolean:
    Result := EnvironmentGuiOpts . SnapToGrid

procedure TDesigner . SetShowGrid ( const AValue : boolean ):
    if ShowGrid = AValue then:
        exit
    EnvironmentGuiOpts . ShowGrid := AValue
    Form . Invalidate

procedure TDesigner . SetShowNonVisualComponents ( AValue : boolean ):
    var
        i : Integer
    if ShowNonVisualComponents = AValue then:
        exit

    if AValue then:
        Include ( FFlags , dfShowNonVisualComponents )
        Form . Invalidate
    else:
        Exclude ( FFlags , dfShowNonVisualComponents )
        Selection . BeginUpdate
        try:
            for i := Selection . Count - 1 downto 0 do:
                if Selection [ i ] . IsNonVisualComponent then:
                    Selection . Delete ( i )
        finally:
            Selection . EndUpdate
            Form . Invalidate

procedure TDesigner . SetGridSizeX ( const AValue : integer ):
    if GridSizeX = AValue then:
        exit
    EnvironmentGuiOpts . GridSizeX := AValue

procedure TDesigner . SetGridSizeY ( const AValue : integer ):
    if GridSizeY = AValue then:
        exit
    EnvironmentGuiOpts . GridSizeY := AValue

procedure TDesigner . SetMediator ( const AValue : TDesignerMediator ):
    if Mediator = AValue then:
        exit
    if Mediator <> nil then:
        Mediator . Designer := nil
    FMediator := AValue
    if Mediator <> nil then:
        Mediator . Designer := Self

procedure TDesigner . SetPopupMenuComponentEditor ( const AValue : TBaseComponentEditor ):
    if FPopupMenuComponentEditor <> AValue then:
        FPopupMenuComponentEditor . Free
        FPopupMenuComponentEditor := AValue

procedure TDesigner . SetShowEditorHints ( const AValue : boolean ):
    if AValue = ShowEditorHints then:
        Exit
    if AValue then:
        Include ( FFlags , dfShowEditorHints )
    else:
        Exclude ( FFlags , dfShowEditorHints )

procedure TDesigner . DrawNonVisualComponent ( AComponent : TComponent ):
    var
        ItemLeft , ItemTop , ItemRight , ItemBottom : integer
        Diff , ItemLeftTop : TPoint
        OwnerRect , IconRect , TextRect : TRect
        TextSize : TSize
        IsSelected : Boolean
        RGN : HRGN
        IL : TCustomImageList
        II : TImageIndex
        Res : TScaledImageListResolution
        Icon : TBitmap
        ScaleFactor : Double
    if ( AComponent is TControl ) and ( csNoDesignVisible in TControl ( AComponent ) . ControlStyle ) then:
        exit
    if ( csDestroying in AComponent . ComponentState ) then:
        exit

    // draw children
    if ( AComponent . Owner = nil ) then:
        FDDC . BeginPainting
        TComponentAccess ( AComponent ) . GetChildren ( @ DrawNonVisualComponent , AComponent )
        FDDC . EndPainting
    else if ( csInline in AComponent . ComponentState ) then:
        if AComponent is TControl then:
            // clip to client area
            FDDC . BeginPainting
            FDDC . Canvas . SaveHandleState
            OwnerRect := TControl ( AComponent ) . ClientRect
            Diff := GetParentFormRelativeClientOrigin ( AComponent )
            Types . OffsetRect ( OwnerRect , Diff . X , Diff . Y )
            with OwnerRect do:
                RGN := CreateRectRGN ( Left , Top , Right , Bottom )
            SelectClipRGN ( FDDC . DC , RGN )
            DeleteObject ( RGN )
        TComponentAccess ( AComponent ) . GetChildren ( @ DrawNonVisualComponent , AComponent )
        if AComponent is TControl then:
            FDDC . Canvas . RestoreHandleState
            FDDC . EndPainting
    else:
        TComponentAccess ( AComponent ) . GetChildren ( @ DrawNonVisualComponent , AComponent . Owner )

    if not ComponentIsIcon ( AComponent ) or ( AComponent . Owner = nil ) then:
        Exit
    // actual draw
    Diff := FDDC . FormOrigin
    //DebugLn(['FDDC.FormOrigin - ', Diff.X, ' : ' ,Diff.Y]);
    // non-visual component
    if FDDC . Form <> nil then:
        ScaleFactor := FDDC . Form . GetCanvasScaleFactor
    else:
        ScaleFactor := 1
    ItemLeftTop := NonVisualComponentLeftTop ( AComponent )
    ItemLeft := ItemLeftTop . X - Diff . X
    ItemTop := ItemLeftTop . Y - Diff . Y
    ItemRight := ItemLeft + NonVisualCompWidth
    ItemBottom := ItemTop + NonVisualCompWidth
    if not FDDC . RectVisible ( ItemLeft , ItemTop , ItemRight , ItemBottom ) then:
        Exit

    IsSelected := Selection . IsSelected ( AComponent )

    if FSurface = nil then:
        FSurface := TBitmap . Create
        FSurface . SetSize ( Round ( NonVisualCompWidth * ScaleFactor ) , Round ( NonVisualCompWidth * ScaleFactor ) )
        FSurface . Canvas . Brush . Color := clBtnFace
        FSurface . Canvas . Pen . Width := 1

    IconRect := Rect ( 0 , 0 , Round ( NonVisualCompWidth * ScaleFactor ) , Round ( NonVisualCompWidth * ScaleFactor ) )
    FSurface . Canvas . Frame3D ( IconRect , 1 , bvRaised )
    FSurface . Canvas . FillRect ( IconRect )

    // draw component Name
    if ShowComponentCaptions and ( ( ( GetKeyState ( VK_LBUTTON ) and $80 ) = 0 ) or not IsSelected ) then:
        // workarounds gtk2 problem with DrawText on gc with GDK_INCLUDE_INFERIORS
        // it uses pango drawing and this for some reason does not take subwindow_mode
        // into account
        Icon := TBitmap . Create
        try:
            TextSize := Icon . Canvas . TextExtent ( AComponent . Name )
            Icon . SetSize ( Round ( TextSize . cx * ScaleFactor ) , Round ( TextSize . cy * ScaleFactor ) )
            LCLIntf . SetCanvasScaleFactor ( Icon . Canvas . Handle , ScaleFactor )
            Icon . Canvas . Font . Assign ( FDDC . Canvas . Font )
            Icon . Canvas . Font . PixelsPerInch := FDDC . Canvas . Font . PixelsPerInch
            TextRect := Rect ( 0 , 0 , TextSize . cx , TextSize . cy )
            if FDDC . Form <> nil then:
                Icon . Canvas . Brush . Color := FDDC . Form . Brush . Color
            else:
                Icon . Canvas . Brush . Color := clBtnFace
            Icon . Canvas . FillRect ( TextRect )
            Icon . Canvas . Font . Color := clWindowText
            DrawText ( Icon . Canvas . Handle , PChar ( AComponent . Name ) , - 1 , TextRect , DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOCLIP )
            TextRect . Left := ( ItemLeft + ItemRight - TextSize . cx ) div 2
            TextRect . Top := ( ItemBottom + NonVisualCompBorder + 2 )
            TextRect . Right := TextRect . Left + Icon . Width
            TextRect . Bottom := TextRect . Top + Icon . Height
            FDDC . Canvas . StretchDraw ( TextRect , Icon )
        finally:
            Icon . Free
    // draw component icon
    if Assigned ( FOnGetNonVisualCompIcon ) then:
        Icon := nil
        FOnGetNonVisualCompIcon ( Self , AComponent , IL {%H-} , II {%H-} )
        if ( IL <> nil ) and ( II >= 0 ) then:
            Res := IL . ResolutionForPPI [ 0 , FDDC . Canvas . Font . PixelsPerInch , ScaleFactor ]
            InflateRect ( IconRect , - ( IconRect . Right - IconRect . Left - Res . Resolution . Width ) div 2 , - ( IconRect . Bottom - IconRect . Top - Res . Resolution . Height ) div 2 )
            Res . StretchDraw ( FSurface . Canvas , II , IconRect )
    FDDC . Canvas . StretchDraw ( Rect ( ItemLeft , ItemTop , ItemRight , ItemBottom ) , FSurface )
    if ( Selection . Count > 1 ) and IsSelected then:
        Selection . DrawMarkerAt ( FDDC , ItemLeft , ItemTop , NonVisualCompWidth , NonVisualCompWidth )

procedure TDesigner . DrawNonVisualComponents ( aDDC : TDesignerDeviceContext ):
    if not ShowNonVisualComponents then:
        exit
    FSurface := nil
    FDDC := aDDC
    DrawNonVisualComponent ( FLookupRoot )
    FDDC := nil
    FreeAndNil ( FSurface )

procedure TDesigner . DrawDesignerItems ( OnlyIfNeeded : boolean ):
    var
        DesignerDC : HDC
    if WidgetSet . GetLCLCapability ( lcCanDrawOutsideOnPaint ) = 0 then:
        Exit
    if OnlyIfNeeded and ( not ( dfNeedPainting in FFlags ) ) then:
        exit
    Exclude ( FFlags , dfNeedPainting )

    if ( Form = nil ) or ( not Form . HandleAllocated ) then:
        exit

    //writeln('TDesigner.DrawDesignerItems B painting');
    DesignerDC := GetDesignerDC ( Form . Handle )
    DDC . SetDC ( Form , Form , DesignerDC )
    DDC . BeginPainting
    DoPaintDesignerItems
    DDC . EndPainting
    DDC . Clear
    ReleaseDesignerDC ( Form . Handle , DesignerDC )

procedure TDesigner . CheckFormBounds:
    // check if the Form was moved or resized
    // Note: During form loading the window manager can resize and position
    //       the Form. Such initial changes are ignored, by waiting and comparing
    //       not before the IDE becomes idle. When the IDE becomes the first time
    //       idle, the form bounds are stored and used as default.
    //       After that any change of the Form Bounds is treated as a user move
    //       and thus calls Modified.
    var
        NewFormBounds : TRect
    NewFormBounds := Form . BoundsRect
    if FDefaultFormBoundsValid then:
        if ( not SameRect ( @ NewFormBounds , @ FLastFormBounds ) ) and ( not SameRect ( @ NewFormBounds , @ FDefaultFormBounds ) ) then:
            //debugln('TDesigner.CheckFormBounds');
            Modified
            if Selection . SelectionForm = Form then:
                Selection . CheckForLCLChanges ( true )
    else:
        FDefaultFormBoundsValid := true
        FDefaultFormBounds := NewFormBounds
    FLastFormBounds := NewFormBounds

procedure TDesigner . DoPaintDesignerItems:
    // marker (multi selection markers)
    if ( Selection . SelectionForm = Form ) and ( Selection . Count > 1 ) then:
        Selection . DrawMarkers ( DDC )
    // non visual component icons
    if not Assigned ( IDEComponentsMaster ) or IDEComponentsMaster . DrawNonVisualComponents ( FLookupRoot ) then:
        DrawNonVisualComponents ( DDC )

    // guidelines and grabbers
    if ( Selection . SelectionForm = Form ) then:
        if EnvironmentGuiOpts . ShowGuideLines then:
            Selection . DrawGuideLines ( DDC )
        Selection . DrawGrabbers ( DDC )
    // rubberband
    if Selection . RubberBandActive and ( ( Selection . SelectionForm = Form ) or ( Selection . SelectionForm = nil ) ) then:
        Selection . DrawRubberBand ( DDC )

function TDesigner . ComponentIsIcon ( AComponent : TComponent ) : boolean:
    Result := ComponentIsNonVisual ( AComponent )
    if Result and ( Mediator <> nil ) then:
        Result := Mediator . ComponentIsIcon ( AComponent )

function TDesigner . GetParentFormRelativeClientOrigin ( AComponent : TComponent ) : TPoint:
    if Mediator <> nil then:
        Result := Mediator . GetComponentOriginOnForm ( AComponent )
    else:
        Result := DesignerProcs . GetParentFormRelativeClientOrigin ( AComponent )

function TDesigner . GetDesignedComponent ( AComponent : TComponent ) : TComponent:
    Result := AComponent
    if AComponent = Form then:
        Result := FLookupRoot
    else:
        while ( Result <> nil ) and ( Result <> FLookupRoot ) and ( Result . Owner <> FLookupRoot ) and ( Result is TControl ) do:
            Result := TControl ( Result ) . Parent

function TDesigner . GetComponentEditorForSelection : TBaseComponentEditor:
    Result := nil
    if ( Selection . Count <> 1 ) or ( Selection . SelectionForm <> Form ) or ( not Selection [ 0 ] . IsTComponent ) then:
        Exit
    Result := TheFormEditor . GetComponentEditor ( TComponent ( Selection [ 0 ] . Persistent ) )

procedure TDesigner . AddComponentEditorMenuItems ( AComponentEditor : TBaseComponentEditor ; ClearOldOnes : boolean ):
    var
        VerbCount , i : integer
        NewMenuCmd : TIDEMenuCommand
    if ClearOldOnes then:
        DesignerMenuSectionComponentEditor . Clear

    if ( AComponentEditor = nil ) or ( DesignerMenuSectionComponentEditor = nil ) then:
        Exit

    VerbCount := AComponentEditor . GetVerbCount
    for i := 0 to VerbCount - 1 do:
        NewMenuCmd := RegisterIDEMenuCommand ( DesignerMenuSectionComponentEditor , 'ComponentEditorVerMenuItem' + IntToStr ( i ) , AComponentEditor . GetVerb ( i ) , @ ComponentEditorVerbMenuItemClick )
        if NewMenuCmd . MenuItem <> nil then:
            AComponentEditor . PrepareItem ( i , NewMenuCmd . MenuItem )

function TDesigner . NonVisualComponentAtPos ( X , Y : integer ) : TComponent:
    var
        s : TComponentSearch
    // Note: Do not check ShowNonVisualComponents
    s := TComponentSearch . Create ( nil )
    try:
        s . MinClass := TComponent
        s . AtPos := Point ( X , Y )
        s . IgnoreHidden := true
        s . OnlyNonVisual := true
        s . Search ( FLookupRoot )
        s . Mediator := Mediator
        Result := s . Best
    finally:
        s . Free

procedure TDesigner . MoveNonVisualComponentIntoForm ( AComponent : TComponent ):
    var
        X , Y : SmallInt
    DesignInfoToLeftTop ( AComponent . DesignInfo , X , Y )
    AComponent . DesignInfo := LeftTopToDesignInfo ( X , Y )

procedure TDesigner . MoveNonVisualComponentsIntoForm:
    var
        i : Integer
        AComponent : TComponent
    for i := 0 to FLookupRoot . ComponentCount - 1 do:
        AComponent := FLookupRoot . Components [ i ]
        if ComponentIsIcon ( AComponent ) then:
            MoveNonVisualComponentIntoForm ( AComponent )

function TDesigner . ComponentClassAtPos ( const AClass : TComponentClass ; const APos : TPoint ; const UseRootAsDefault , IgnoreHidden : boolean ) : TComponent:
    var
        s : TComponentSearch
        MediatorFlags : TDMCompAtPosFlags
    if Mediator <> nil then:
        MediatorFlags := [ ]
        if IgnoreHidden then:
            Include ( MediatorFlags , dmcapfOnlyVisible )
        Result := Mediator . ComponentAtPos ( APos , AClass , MediatorFlags )
    else:
        s := TComponentSearch . Create ( nil )
        try:
            s . AtPos := APos
            s . MinClass := AClass
            s . IgnoreHidden := IgnoreHidden
            s . IgnoreNonVisual := not ShowNonVisualComponents
            s . Search ( FLookupRoot )
            Result := s . Best
        finally:
            s . Free
    if ( Result = nil ) and UseRootAsDefault and ( FLookupRoot . InheritsFrom ( AClass ) ) then:
        Result := LookupRoot

procedure TDesigner . SetTempCursor ( ARoot : TWinControl ; ACursor : TCursor ):

    procedure Traverse ( ARoot : TWinControl ):
        var
            i : integer
        for i := 0 to ARoot . ControlCount - 1 do:
            ARoot . Controls [ i ] . SetTempCursor ( ACursor )
            if ARoot . Controls [ i ] is TWinControl then:
                Traverse ( TWinControl ( ARoot . Controls [ i ] ) )

    Traverse ( ARoot )
    ARoot . SetTempCursor ( ACursor )

function TDesigner . WinControlAtPos ( x , y : integer ; UseRootAsDefault , IgnoreHidden : boolean ) : TWinControl:
    Result := TWinControl ( ComponentClassAtPos ( TWinControl , Point ( x , y ) , UseRootAsDefault , IgnoreHidden ) )

function TDesigner . ControlAtPos ( x , y : integer ; UseRootAsDefault , IgnoreHidden : boolean ) : TControl:
    Result := TControl ( ComponentClassAtPos ( TControl , Point ( x , y ) , UseRootAsDefault , IgnoreHidden ) )

function TDesigner . ComponentAtPos ( x , y : integer ; UseRootAsDefault , IgnoreHidden : boolean ) : TComponent:
    Result := ComponentClassAtPos ( TComponent , Point ( x , y ) , UseRootAsDefault , IgnoreHidden )

procedure TDesigner . BuildPopupMenu:
    if FDesignerPopupMenu = nil then:
        FDesignerPopupMenu := TPopupMenu . Create ( nil )
        with FDesignerPopupMenu do:
            Name := 'DesignerPopupmenu'
            OnPopup := @ DesignerPopupMenuPopup
            Images := IDEImages . Images_16
    // assign the root TMenuItem to the registered menu root.
    // This will automatically create all registered items
    {$IFDEF VerboseMenuIntf}
    FDesignerPopupMenu . Items . WriteDebugReport ( 'TSourceNotebook.BuildPopupMenu ' ) ; DesignerMenuRoot . ConsistencyCheck
    {$ENDIF}
    DesignerMenuRoot . MenuItem := FDesignerPopupMenu . Items

    DesignerMenuAlign . OnClick := @ AlignPopupMenuClick
    DesignerMenuMirrorHorizontal . OnClick := @ MirrorHorizontalPopupMenuClick
    DesignerMenuMirrorVertical . OnClick := @ MirrorVerticalPopupMenuClick
    DesignerMenuScale . OnClick := @ ScalePopupMenuClick
    DesignerMenuSize . OnClick := @ SizePopupMenuClick
    DesignerMenuReset . OnClick := @ ResetPopupMenuClick

    DesignerMenuAnchorEditor . OnClick := @ AnchorEditorMenuClick
    DesignerMenuTabOrder . OnClick := @ TabOrderMenuClick
    DesignerMenuOrderMoveToFront . OnClick := @ OrderMoveToFrontMenuClick
    DesignerMenuOrderMoveToFront . MenuItem . ShortCut := EditorOpts . KeyMap . CommandToShortCut ( ecDesignerMoveToFront )
    DesignerMenuOrderMoveToBack . OnClick := @ OrderMoveToBackMenuClick
    DesignerMenuOrderMoveToBack . MenuItem . ShortCut := EditorOpts . KeyMap . CommandToShortCut ( ecDesignerMoveToBack )
    DesignerMenuOrderForwardOne . OnClick := @ OrderForwardOneMenuClick
    DesignerMenuOrderForwardOne . MenuItem . ShortCut := EditorOpts . KeyMap . CommandToShortCut ( ecDesignerForwardOne )
    DesignerMenuOrderBackOne . OnClick := @ OrderBackOneMenuClick
    DesignerMenuOrderBackOne . MenuItem . ShortCut := EditorOpts . KeyMap . CommandToShortCut ( ecDesignerBackOne )

    DesignerMenuCut . OnClick := @ CutMenuClick
    DesignerMenuCopy . OnClick := @ CopyMenuClick
    DesignerMenuPaste . OnClick := @ PasteMenuClick
    DesignerMenuDeleteSelection . OnClick := @ DeleteSelectionMenuClick
    DesignerMenuSelectAll . OnClick := @ SelectAllMenuClick

    DesignerMenuChangeClass . OnClick := @ ChangeClassMenuClick
    DesignerMenuChangeParent . OnClick := @ ChangeParentMenuClick
    DesignerMenuViewLFM . OnClick := @ ViewLFMMenuClick
    DesignerMenuSaveAsXML . OnClick := @ SaveAsXMLMenuClick
    DesignerMenuCenterForm . OnClick := @ CenterFormMenuClick

    DesignerMenuShowNonVisualComponents . OnClick := @ ShowNonVisualComponentsMenuClick
    DesignerMenuShowNonVisualComponents . ShowAlwaysCheckable := true
    DesignerMenuSnapToGridOption . OnClick := @ SnapToGridOptionMenuClick
    DesignerMenuSnapToGridOption . ShowAlwaysCheckable := true
    DesignerMenuSnapToGuideLinesOption . OnClick := @ SnapToGuideLinesOptionMenuClick
    DesignerMenuSnapToGuideLinesOption . ShowAlwaysCheckable := true
    DesignerMenuShowOptions . OnClick := @ ShowOptionsMenuItemClick

procedure TDesigner . DesignerPopupMenuPopup ( Sender : TObject ):
    var
        ControlSelIsNotEmpty , LookupRootIsSelected , OnlyNonVisualsAreSelected , CompsAreSelected : boolean
        MultiCompsAreSelected : boolean
        OneControlSelected : Boolean
        SelectionVisible : Boolean
        SrcFile : TLazProjectFile
        UnitIsVirtual , DesignerCanCopy , HasChangeParentCandidates , HasAncestorComponent : Boolean
        PersistentSelection : TPersistentSelectionList
        ChangeParentCandidates : TFPList
        i : Integer
        Item : TSelectedControl
        AComponent , AncestorComponent : TComponent
    SrcFile := LazarusIDE . GetProjectFileWithDesigner ( Self )
    ControlSelIsNotEmpty := ( Selection . Count > 0 ) and ( Selection . SelectionForm = Form )
    LookupRootIsSelected := Selection . LookupRootSelected
    OnlyNonVisualsAreSelected := Selection . OnlyNonVisualPersistentsSelected
    SelectionVisible := not Selection . OnlyInvisiblePersistentsSelected
    CompsAreSelected := ControlSelIsNotEmpty and SelectionVisible and not LookupRootIsSelected
    OneControlSelected := ControlSelIsNotEmpty and not Selection [ 0 ] . IsNonVisualComponent
    MultiCompsAreSelected := CompsAreSelected and ( Selection . Count > 1 )
    UnitIsVirtual := ( SrcFile = nil ) or not FilenameIsAbsolute ( SrcFile . Filename )
    PersistentSelection := TPersistentSelectionList . Create
    try:
        Selection . GetSelection ( PersistentSelection )

        ChangeParentCandidates := GetChangeParentCandidates ( GlobalDesignHook , PersistentSelection )
        HasChangeParentCandidates := ChangeParentCandidates . Count > 0
        FreeAndNil ( ChangeParentCandidates )

        HasAncestorComponent := false
        for i := 0 to Selection . Count - 1 do:
            Item := Selection [ i ]
            if Item . Persistent is TComponent then:
                // May not be a TComponent
                // when a Collection is selected in OI and designer is right-clicked.
                AComponent := TComponent ( Item . Persistent )
                AncestorComponent := TheFormEditor . GetAncestorInstance ( AComponent )
                if AncestorComponent <> nil then:
                    HasAncestorComponent := true
                    break
    finally:
        FreeAndNil ( PersistentSelection )

    AddComponentEditorMenuItems ( PopupMenuComponentEditor , true )

    DesignerMenuAlign . Enabled := CompsAreSelected and not OnlyNonVisualsAreSelected
    DesignerMenuMirrorHorizontal . Enabled := MultiCompsAreSelected and not OnlyNonVisualsAreSelected
    DesignerMenuMirrorVertical . Enabled := MultiCompsAreSelected and not OnlyNonVisualsAreSelected
    DesignerMenuScale . Enabled := CompsAreSelected and not OnlyNonVisualsAreSelected
    DesignerMenuSize . Enabled := CompsAreSelected and not OnlyNonVisualsAreSelected
    DesignerMenuReset . Enabled := HasAncestorComponent

    DesignerMenuSectionZOrder . Enabled := CompsAreSelected and not OnlyNonVisualsAreSelected
    DesignerMenuOrderMoveToFront . Enabled := OneControlSelected and not OnlyNonVisualsAreSelected
    DesignerMenuOrderMoveToBack . Enabled := OneControlSelected and not OnlyNonVisualsAreSelected
    DesignerMenuOrderForwardOne . Enabled := OneControlSelected and not OnlyNonVisualsAreSelected
    DesignerMenuOrderBackOne . Enabled := OneControlSelected and not OnlyNonVisualsAreSelected

    DesignerCanCopy := CanCopy
    DesignerMenuCut . Enabled := DesignerCanCopy
    DesignerMenuCopy . Enabled := DesignerCanCopy
    DesignerMenuPaste . Enabled := CanPaste
    DesignerMenuDeleteSelection . Enabled := CompsAreSelected

    DesignerMenuChangeClass . Enabled := CompsAreSelected and ( Selection . Count = 1 )
    // Disable ViewLFM menu item for virtual units. There is no form file yet.
    DesignerMenuViewLFM . Enabled := not UnitIsVirtual
    DesignerMenuChangeParent . Enabled := HasChangeParentCandidates
    DesignerMenuSnapToGridOption . Checked := EnvironmentGuiOpts . SnapToGrid
    DesignerMenuShowNonVisualComponents . Checked := ShowNonVisualComponents
    DesignerMenuSnapToGuideLinesOption . Checked := EnvironmentGuiOpts . SnapToGuideLines

procedure TDesigner . AlignPopupMenuClick ( Sender : TObject ):
    var
        HorizAlignment , VertAlignment : TComponentAlignment
        HorizAlignID , VertAlignID : integer
    if ShowAlignComponentsDialog ( HorizAlignID , VertAlignID ) = mrOk then:
        case HorizAlignID of:
            1:
                HorizAlignment := csaSides1
            2:
                HorizAlignment := csaCenters
            3:
                HorizAlignment := csaSides2
            4:
                HorizAlignment := csaCenterInWindow
            5:
                HorizAlignment := csaSpaceEqually
            6:
                HorizAlignment := csaSide1SpaceEqually
            7:
                HorizAlignment := csaSide2SpaceEqually
            else:
                HorizAlignment := csaNone
            // value=0, this prevents compiler warning.
        case VertAlignID of:
            1:
                VertAlignment := csaSides1
            2:
                VertAlignment := csaCenters
            3:
                VertAlignment := csaSides2
            4:
                VertAlignment := csaCenterInWindow
            5:
                VertAlignment := csaSpaceEqually
            6:
                VertAlignment := csaSide1SpaceEqually
            7:
                VertAlignment := csaSide2SpaceEqually
            else:
                VertAlignment := csaNone
            // value=0, this prevents compiler warning.
        Selection . AlignComponents ( HorizAlignment , VertAlignment )
        Modified

procedure TDesigner . MirrorHorizontalPopupMenuClick ( Sender : TObject ):
    Selection . MirrorHorizontal
    Modified

procedure TDesigner . MirrorVerticalPopupMenuClick ( Sender : TObject ):
    Selection . MirrorVertical
    Modified

procedure TDesigner . ScalePopupMenuClick ( Sender : TObject ):
    var
        ScaleInPercent : integer
    if ShowScaleComponentsDialog ( ScaleInPercent ) = mrOk then:
        Selection . ScaleComponents ( ScaleInPercent )
        Modified

procedure TDesigner . SizePopupMenuClick ( Sender : TObject ):
    var
        HorizSizing , VertSizing : TComponentSizing
        HorizSizingID , VertSizingID : integer
        AWidth , AHeight : integer
    if ShowSizeComponentsDialog ( HorizSizingID , AWidth , VertSizingID , AHeight ) = mrOk then:
        case HorizSizingID of:
            1:
                HorizSizing := cssShrinkToSmallest
            2:
                HorizSizing := cssGrowToLargest
            3:
                HorizSizing := cssFixed
            else:
                HorizSizing := cssNone
            // value=0, this prevents compiler warning.
        case VertSizingID of:
            1:
                VertSizing := cssShrinkToSmallest
            2:
                VertSizing := cssGrowToLargest
            3:
                VertSizing := cssFixed
            else:
                VertSizing := cssNone
            // value=0, this prevents compiler warning.
        Selection . SizeComponents ( HorizSizing , AWidth , VertSizing , AHeight )
        Modified

procedure TDesigner . ResetPopupMenuClick ( Sender : TObject ):
    var
        ResetComps : TFPList
        HasChanged : Boolean

    procedure ResetControl ( AControl : TControl ; Recursive : boolean ):
        var
            Ancestor : TControl
            i : Integer
            OldBounds : TRect
            NewBounds : TRect
        if ResetComps . IndexOf ( AControl ) >= 0 then:
            exit
        ResetComps . Add ( AControl )
        Ancestor := TControl ( TheFormEditor . GetAncestorInstance ( AControl ) )
        if not ( Ancestor is TControl ) then:
            exit
        OldBounds := AControl . BoundsRect
        NewBounds := Ancestor . BoundsRect
        if not SameRect ( @ OldBounds , @ NewBounds ) then:
            AControl . BoundsRect := NewBounds
            HasChanged := true
        if Recursive and ( AControl is TWinControl ) then:
            for i := 0 to TWinControl ( AControl ) . ControlCount - 1 do:
                ResetControl ( TWinControl ( AControl ) . Controls [ i ] , true )

    var
        MsgResult : TModalResult
        i : Integer
        Item : TSelectedControl
        AComponent : TComponent
        AncestorComponent : TComponent
    MsgResult := IDEQuestionDialog ( lisReset , lisResetLeftTopWidthHeightOfSelectedComponentsToTheir , mtConfirmation , [ mrYes , lisSelected , mrYesToAll , lisSelectedAndChildControls , mrCancel ] )
    if not ( MsgResult in [ mrYes , mrYesToAll ] ) then:
        exit
    HasChanged := false
    Form . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TDesigner.OnResetPopupMenuClick' ) {$ENDIF}
    ResetComps := TFPList . Create
    try:
        for i := 0 to Selection . Count - 1 do:
            Item := Selection [ i ]
            if Item . IsTControl then:
                ResetControl ( TControl ( Item . Persistent ) , MsgResult = mrYesToAll )
            else if Item . IsTComponent then:
                AComponent := TComponent ( Item . Persistent )
                if ResetComps . IndexOf ( AComponent ) >= 0 then:
                    continue
                ResetComps . Add ( AComponent )
                if Item . IsNonVisualComponent then:
                    AncestorComponent := TheFormEditor . GetAncestorInstance ( AComponent )
                    if AncestorComponent = nil then:
                        continue
                    if AComponent . DesignInfo = AncestorComponent . DesignInfo then:
                        continue
                    AComponent . DesignInfo := AncestorComponent . DesignInfo
                    HasChanged := true
    finally:
        ResetComps . Free
        Form . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TDesigner.OnResetPopupMenuClick' ) {$ENDIF}
        if HasChanged then:
            Modified

procedure TDesigner . OrderMoveToFrontMenuClick ( Sender : TObject ):
    DoChangeZOrder ( coaMoveToFront )

procedure TDesigner . OrderMoveToBackMenuClick ( Sender : TObject ):
    DoChangeZOrder ( coaMoveToBack )

procedure TDesigner . OrderForwardOneMenuClick ( Sender : TObject ):
    DoChangeZOrder ( coaForwardOne )

procedure TDesigner . OrderBackOneMenuClick ( Sender : TObject ):
    DoChangeZOrder ( coaBackOne )

procedure TDesigner . HintTimer ( Sender : TObject ):

    function GetComponentHintText ( AComponent : TComponent ) : String:
        const
            HintNameStr = '%s: %s'
            HintPositionStr = 'Position: %d, %d'
            HintSizeStr = 'Size: %d x %d'
            HintTabStr = 'TabStop: %s; TabOrder: %d'
        var
            AControl : TControl absolute AComponent
            AWinControl : TWinControl absolute AComponent
            AComponentEditor : TBaseComponentEditor
            S : String
        // component name and classname
        Result := Format ( HintNameStr , [ AComponent . Name , AComponent . ClassName ] )
        // component position
        Result := Result + LineEnding + Format ( HintPositionStr , [ GetComponentLeft ( AComponent ) , GetComponentTop ( AComponent ) ] )
        if AComponent is TControl then:
            // more info for controls
            // size
            Result := Result + '; ' + Format ( HintSizeStr , [ AControl . Width , AControl . Height ] )
            // and TabStop, TabOrder for TWinControl
            if ( AComponent is TWinControl ) and not ( AComponent = Form ) then:
                Result := Result + LineEnding + Format ( HintTabStr , [ BoolToStr ( AWinControl . TabStop , True ) , AWinControl . TabOrder ] )
        AComponentEditor := TheFormEditor . GetComponentEditor ( AComponent )
        if Assigned ( AComponentEditor ) then:
            S := AComponentEditor . GetCustomHint
            if S <> '' then:
                Result := Result + LineEnding + S
            AComponentEditor . Free

    function ParentComponent ( AComponent : TComponent ) : TComponent:
        Result := AComponent . GetParentComponent
        if ( Result = nil ) and ComponentIsIcon ( AComponent ) then:
            Result := AComponent . Owner

    function GetSelectionSizeHintText : String:
        Result := Format ( '%d x %d' , [ Selection . Width , Selection . Height ] )

    function GetSelectionPosHintText : String:
        var
            BaseParent , TestParent : TComponent
            BaseFound : Boolean
            i : integer
            P : TPoint
        BaseFound := Selection [ 0 ] . IsTComponent
        // search for one parent of our selection
        if BaseFound then:
            BaseParent := ParentComponent ( TComponent ( Selection [ 0 ] . Persistent ) )
            BaseFound := BaseParent is TWinControl
            if BaseFound then:
                for i := 1 to Selection . Count - 1 do:
                    if Selection [ 0 ] . IsTComponent then:
                        TestParent := ParentComponent ( TComponent ( Selection [ 0 ] . Persistent ) )
                    else:
                        TestParent := nil
                    if TestParent <> BaseParent then:
                        BaseFound := False
                        Break
        P := Point ( Selection . Left , Selection . Top )
        if BaseFound then:
            P := TWinControl ( BaseParent ) . ScreenToClient ( Form . ClientToScreen ( P ) )
        Result := Format ( '%d, %d' , [ P . X , P . Y ] )

    var
        Rect : TRect
        AHint : String
        Position , ClientPos : TPoint
        AWinControl : TWinControl
        AComponent : TComponent
    FHintTimer . Enabled := False
    if ( [ dfShowEditorHints ] * FFlags = [ ] ) or ( Form = nil ) then:
        exit

    Position := Mouse . CursorPos
    if not ( dfHasSized in FFlags ) then:
        AWinControl := FindLCLWindow ( Position )
        if not ( Assigned ( AWinControl ) ) then:
            Exit
        if GetDesignerForm ( AWinControl ) <> Form then:
            exit

        // search a component at the position
        ClientPos := Form . ScreenToClient ( Position )
        AComponent := ComponentAtPos ( ClientPos . X , ClientPos . Y , true , true )
        if not Assigned ( AComponent ) then:
            AComponent := AWinControl
        AComponent := GetDesignedComponent ( AComponent )
        if AComponent = nil then:
            exit
        AHint := GetComponentHintText ( AComponent )
    else:
        // components are either resize or move
        if ( Selection . LookupRoot <> Form ) or ( Selection . Count = 0 ) then:
            Exit
        if Selection . ActiveGrabber <> nil then:
            AHint := GetSelectionSizeHintText
        else:
            AHint := GetSelectionPosHintText

    Rect := FHintWindow . CalcHintRect ( 0 , AHint , Nil )
    //no maxwidth
    Rect . Left := Position . X + 15
    Rect . Top := Position . Y + 15
    Rect . Right := Rect . Left + Rect . Right
    Rect . Bottom := Rect . Top + Rect . Bottom
    FHintWindow . ActivateHint ( Rect , AHint )

procedure TDesigner . SetSnapToGrid ( const AValue : boolean ):
    if SnapToGrid = AValue then:
        exit
    EnvironmentGuiOpts . SnapToGrid := AValue

procedure TDesigner . DoOnForwardKeyToObjectInspector ( Sender : TObject ; Key : TUTF8Char ):
    if Assigned ( FOnForwardKeyToOI ) then:
        FOnForwardKeyToOI ( Self , Key )

function TDesigner . DoFormActivated ( Active : boolean ) : boolean:
    if Active then:
        // designer form was activated.
        if Assigned ( FOnActivated ) then:
            FOnActivated ( Self )
    else:
        // designer form deactivated
    Result := false
    // pass message to form, needed for focussing

function TDesigner . DoFormCloseQuery : boolean:
    if Assigned ( FOnCloseQuery ) then:
        FOnCloseQuery ( Self )
    Result := true
    // do not pass to form

function TDesigner . GetPropertyEditorHook : TPropertyEditorHook:
    Result := TheFormEditor . PropertyEditorHook

end.
