{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Shane Miller, Mattias Gaertner

  Abstract:
    Methods to access the form editing of the IDE.
}
unit FormEditingIntf

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
uses Classes , TypInfo , Types , Math , LCLClasses , Forms , Controls , CompWriterPas , LazLoggerBase , UnitResourceIntf , ComponentEditors , ObjectInspector

const
    ComponentPaletteImageWidth = 24
    ComponentPaletteImageHeight = 24
    ComponentPaletteBtnWidth = ComponentPaletteImageWidth + 3
    ComponentPaletteBtnHeight = ComponentPaletteImageHeight + 3
    DesignerBaseClassId_TForm = 0
    DesignerBaseClassId_TDataModule = 1
    DesignerBaseClassId_TFrame = 2
    NonControlProxyDesignerFormId = 0
    FrameProxyDesignerFormId = 1

type
    TDMCompAtPosFlag = ( dmcapfOnlyVisible , dmcapfOnlySelectable )
    TDMCompAtPosFlags = set of TDMCompAtPosFlag

    TDesignerMediator = class

    INonFormDesigner = interface:
        [ '{244DEC6B-80FB-4B28-85EF-FE613D1E2DD3}' ] procedure Create

        function GetLookupRoot : TComponent
        procedure SetLookupRoot ( const AValue : TComponent )
        property LookupRoot : TComponent read GetLookupRoot write SetLookupRoot

        procedure SetBounds ( ALeft , ATop , AWidth , AHeight : integer )
        procedure Notification ( AComponent : TComponent ; AOperation : TOperation )
        procedure Paint

        procedure DoSaveBounds
        procedure DoLoadBounds

    IFrameDesigner = interface ( INonFormDesigner ):
        [ '{2B9442B0-6359-450A-88A1-BB6744F84918}' ]

    INonControlDesigner = interface ( INonFormDesigner ):
        [ '{5943A33C-F812-4052-BFE8-77AEA73199A9}' ] function GetMediator : TDesignerMediator
        procedure SetMediator ( AValue : TDesignerMediator )
        property Mediator : TDesignerMediator read GetMediator write SetMediator

    { TNonFormProxyDesignerForm }

    TNonFormProxyDesignerForm = class ( TForm , INonFormDesigner ):
        private
        FNonFormDesigner : INonFormDesigner
        FLookupRoot : TComponent
        protected
        procedure Notification ( AComponent : TComponent ; AOperation : TOperation ); override;
        procedure SetLookupRoot ( AValue : TComponent ); virtual;
        function GetPublishedBounds ( AIndex : Integer ) : Integer; virtual;
        procedure SetPublishedBounds ( AIndex : Integer ; AValue : Integer ); virtual;
        public
        constructor Create ( AOwner : TComponent ; ANonFormDesigner : INonFormDesigner ); virtual; reintroduce;
        destructor Destroy; override;
        procedure Paint; override;
        procedure SetBounds ( ALeft , ATop , AWidth , AHeight : integer ); override;
        procedure SetDesignerFormBounds ( ALeft , ATop , AWidth , AHeight : integer )
        procedure SetPublishedBounds ( ALeft , ATop , AWidth , AHeight : integer )
        procedure SetLookupRootBounds ( ALeft , ATop , AWidth , AHeight : integer ); virtual;
        function DockedDesigner : boolean; virtual;
        property NonFormDesigner : INonFormDesigner read FNonFormDesigner implements INonFormDesigner
        property LookupRoot : TComponent read FLookupRoot write SetLookupRoot
        published
        property Left : Integer index 0 read GetPublishedBounds write SetPublishedBounds
        property Top : Integer index 1 read GetPublishedBounds write SetPublishedBounds
        property Width : Integer index 2 read GetPublishedBounds write SetPublishedBounds
        property Height : Integer index 3 read GetPublishedBounds write SetPublishedBounds
        property ClientWidth : Integer index 2 read GetPublishedBounds write SetPublishedBounds
        property ClientHeight : Integer index 3 read GetPublishedBounds write SetPublishedBounds

    { TFrameProxyDesignerForm }

    TFrameProxyDesignerForm = class ( TNonFormProxyDesignerForm , IFrameDesigner ):
        private
        function GetFrameDesigner : IFrameDesigner
        public
        property FrameDesigner : IFrameDesigner read GetFrameDesigner implements IFrameDesigner

    { TNonControlProxyDesignerForm }

    TNonControlProxyDesignerForm = class ( TNonFormProxyDesignerForm , INonControlDesigner ):
        private
        FMediator : TDesignerMediator
        function GetNonControlDesigner : INonControlDesigner
        protected
        procedure SetMediator ( AValue : TDesignerMediator ); virtual;
        public
        property NonControlDesigner : INonControlDesigner read GetNonControlDesigner implements INonControlDesigner
        property Mediator : TDesignerMediator read FMediator write SetMediator

    TNonFormProxyDesignerFormClass = class of TNonFormProxyDesignerForm

    { TDesignerMediator
    To edit designer forms which do not use the LCL, register a TDesignerMediator,
    which will emulate the painting, handle the mouse and editing bounds. }

    TDesignerMediator = class ( TComponent ):
        private
        FDesigner : TComponentEditorDesigner
        FLCLForm : TForm
        FRoot : TComponent
        protected
        FCollectedChildren : TFPList
        procedure SetDesigner ( const AValue : TComponentEditorDesigner ); virtual;
        procedure SetLCLForm ( const AValue : TForm ); virtual;
        procedure SetRoot ( const AValue : TComponent ); virtual;
        procedure CollectChildren ( Child : TComponent ); virtual;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        class function FormClass : TComponentClass; virtual; abstract;
        class function CreateMediator ( TheOwner , aForm : TComponent ) : TDesignerMediator; virtual;
        // called after NewInstance, before constructor
        class procedure InitFormInstance ( {%H-} aForm : TComponent ); virtual;
        class function GetDefaultSize : TPoint; virtual;
        public
        procedure InitComponent ( AComponent , NewParent : TComponent ; NewBounds : TRect ); virtual;
        procedure ChangeParent ( AComponent , NewParent : TComponent ); virtual;
        procedure SetBounds ( AComponent : TComponent ; NewBounds : TRect ); virtual;
        procedure GetBounds ( AComponent : TComponent ; out CurBounds : TRect ); virtual;
        procedure SetFormBounds ( RootComponent : TComponent ; NewBounds , ClientRect : TRect ); virtual;
        procedure GetFormBounds ( RootComponent : TComponent ; out CurBounds , CurClientRect : TRect ); virtual;
        procedure GetClientArea ( AComponent : TComponent ; out CurClientArea : TRect ; out ScrollOffset : TPoint ); virtual;
        function GetComponentOriginOnForm ( AComponent : TComponent ) : TPoint; virtual;
        function ComponentIsIcon ( {%H-} AComponent : TComponent ) : boolean; virtual;
        function ParentAcceptsChild ( {%H-} Parent : TComponent ; {%H-} ChildClass : TComponentClass ) : boolean; virtual;
        function ParentAcceptsChildComponent ( {%H-} Parent , {%H-} Child : TComponent ) : boolean; virtual;
        function ComponentIsVisible ( {%H-} AComponent : TComponent ) : Boolean; virtual;
        function ComponentIsSelectable ( {%H-} AComponent : TComponent ) : Boolean; virtual;
        function ComponentAtPos ( p : TPoint ; MinClass : TComponentClass ; Flags : TDMCompAtPosFlags ) : TComponent; virtual;
        procedure GetChildComponents ( Parent : TComponent ; ChildComponents : TFPList ); virtual;
        // false = use sources
        // events
        function UseRTTIForMethods ( {%H-} aComponent : TComponent ) : boolean; virtual;
        procedure Paint; virtual;
        procedure KeyDown ( Sender : TControl ; var {%H-} Key : word ; {%H-} Shift : TShiftState ); virtual;
        procedure KeyUp ( Sender : TControl ; var {%H-} Key : word ; {%H-} Shift : TShiftState ); virtual;
        procedure MouseDown ( {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} p : TPoint ; var {%H-} Handled : boolean ); virtual;
        procedure MouseMove ( {%H-} Shift : TShiftState ; {%H-} p : TPoint ; var {%H-} Handled : boolean ); virtual;
        procedure MouseUp ( {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} p : TPoint ; var {%H-} Handled : boolean ); virtual;
        procedure GetObjInspNodeImageIndex ( {%H-} APersistent : TPersistent ; var {%H-} AIndex : integer ); virtual;
        property LCLForm : TForm read FLCLForm write SetLCLForm
        property Designer : TComponentEditorDesigner read FDesigner write SetDesigner
        property Root : TComponent read FRoot write SetRoot
    TDesignerMediatorClass = class of TDesignerMediator

    { TAbstractFormEditor }

    TAbstractFormEditor = class:
        private
        FNonFormProxyDesignerFormClass : array [ 0 .. 1 ] of TNonFormProxyDesignerFormClass
        protected
        function GetDesigner ( Index : integer ) : TIDesigner; virtual; abstract;
        function GetDesignerBaseClasses ( Index : integer ) : TComponentClass; virtual; abstract;
        function GetDesignerMediators ( Index : integer ) : TDesignerMediatorClass; virtual; abstract;
        function GetNonFormProxyDesignerForm ( Index : Integer ) : TNonFormProxyDesignerFormClass; virtual;
        function GetAutoCreateFormsOnOpen : Boolean; virtual;
        function GetStandardDesignerBaseClasses ( Index : integer ) : TComponentClass; virtual; abstract;
        procedure SetNonFormProxyDesignerForm ( Index : Integer ; AValue : TNonFormProxyDesignerFormClass ); virtual;
        procedure SetStandardDesignerBaseClasses ( Index : integer ; AValue : TComponentClass ); virtual; abstract;
        public
        constructor Create
        // persistent
        // components
        procedure RegisterDefineProperty ( const APersistentClassName , Identifier : string ); virtual; abstract;
        function FindComponentByName ( const Name : ShortString ) : TComponent; virtual; abstract;
        function CreateUniqueComponentName ( AComponent : TComponent ) : string; virtual; abstract;
        function CreateUniqueComponentName ( const AClassName : string ; OwnerComponent : TComponent ) : string; virtual; abstract;
        function GetDefaultComponentParent ( TypeClass : TComponentClass ) : TComponent; virtual; abstract;
        function GetDefaultComponentPosition ( TypeClass : TComponentClass ; ParentComp : TComponent ; out X , Y : integer ) : boolean; virtual; abstract;
        function CreateComponent ( ParentComp : TComponent ; TypeClass : TComponentClass ; const AUnitName : shortstring ; X , Y , W , H : Integer ; DisableAutoSize : boolean ) : TComponent; virtual; abstract;
        function CreateComponentFromStream ( BinStream : TStream ; UnitResourcefileFormat : TUnitResourcefileFormatClass ; AncestorType : TComponentClass ; const NewUnitName : ShortString ; Interactive : boolean ; Visible : boolean = true ; DisableAutoSize : boolean = false ; ContextObj : TObject = nil ) : TComponent; virtual; abstract;
        procedure CreateChildComponentsFromStream ( BinStream : TStream ; ComponentClass : TComponentClass ; Root : TComponent ; ParentControl : TWinControl ; NewComponents : TFPList ); virtual; abstract;
        function ParentAcceptsChild ( Parent , Child , aLookupRoot : TComponent ) : boolean; virtual; abstract;
        // ancestors
        function ParentAcceptsChildClass ( Parent : TComponent ; ChildClass : TComponentClass ; aLookupRoot : TComponent ) : boolean; virtual; abstract;
        function GetAncestorLookupRoot ( AComponent : TComponent ) : TComponent; virtual; abstract;
        function GetAncestorInstance ( AComponent : TComponent ) : TComponent; virtual; abstract;
        function RegisterDesignerBaseClass ( AClass : TComponentClass ) : integer; virtual; abstract;
        function DesignerBaseClassCount : Integer; virtual; abstract;
        property DesignerBaseClasses [ Index : integer ] : TComponentClass read GetDesignerBaseClasses
        procedure UnregisterDesignerBaseClass ( AClass : TComponentClass ); virtual; abstract;
        // search exact match
        function IndexOfDesignerBaseClass ( AClass : TComponentClass ) : integer; virtual; abstract;
        function DescendFromDesignerBaseClass ( AClass : TComponentClass ) : integer; virtual; abstract;
        function FindDesignerBaseClassByName ( const AClassName : shortstring ; WithDefaults : boolean ) : TComponentClass; virtual; abstract;
        function DesignerClassCanAppCreateForm ( AClass : TComponentClass ; CheckInherited : boolean = true ) : boolean; virtual; abstract;
        procedure SetDesignerBaseClassCanAppCreateForm ( AClass : TComponentClass ; Value : boolean ); virtual; abstract;
        property StandardDesignerBaseClasses [ Index : integer ] : TComponentClass read GetStandardDesignerBaseClasses write SetStandardDesignerBaseClasses
        // designers
        function StandardDesignerBaseClassesCount : Integer; virtual; abstract;
        function DesignerCount : integer; virtual; abstract;
        property Designer [ Index : integer ] : TIDesigner read GetDesigner
        // can be nil!
        function GetCurrentDesigner : TIDesigner; virtual; abstract;
        // IDE option "Open designer on open unit" (EnvironmentGuiOpts.AutoCreateFormsOnOpen).
        // When False, a designer form should only be created on demand (e.g. when the
        // user switches to the designer page), not automatically when a unit is opened.
        function GetDesignerForm ( APersistent : TPersistent ) : TCustomForm; virtual; abstract;
        property AutoCreateFormsOnOpen : Boolean read GetAutoCreateFormsOnOpen
        function GetDesignerByComponent ( AComponent : TComponent ) : TIDesigner; virtual; abstract;
        function NonFormProxyDesignerFormCount : integer; virtual;
        property NonFormProxyDesignerForm [ Index : integer ] : TNonFormProxyDesignerFormClass read GetNonFormProxyDesignerForm write SetNonFormProxyDesignerForm

        // mediators for non LCL forms
        // auto calls RegisterDesignerBaseClass
        procedure RegisterDesignerMediator ( MediatorClass : TDesignerMediatorClass ); virtual; abstract;
        // auto calls UnregisterDesignerBaseClass
        procedure UnregisterDesignerMediator ( MediatorClass : TDesignerMediatorClass ); virtual; abstract;
        function DesignerMediatorCount : integer; virtual; abstract;
        property DesignerMediators [ Index : integer ] : TDesignerMediatorClass read GetDesignerMediators
        // cut, copy, paste
        function GetDesignerMediatorByComponent ( AComponent : TComponent ) : TDesignerMediator; virtual; abstract;
        function SaveSelectionToStream ( s : TStream ) : Boolean; virtual; abstract;
        function InsertFromStream ( s : TStream ; Parent : TWinControl ; Flags : TComponentPasteSelectionFlags ) : Boolean; virtual; abstract;
        function ClearSelection : Boolean; virtual; abstract;
        function DeleteSelection : Boolean; virtual; abstract;
        function CopySelectionToClipboard : Boolean; virtual; abstract;
        function CutSelectionToClipboard : Boolean; virtual; abstract;
        function PasteSelectionFromClipboard ( Flags : TComponentPasteSelectionFlags ) : Boolean; virtual; abstract;
        // designer tool windows
        procedure SaveComponentAsPascal ( aDesigner : TIDesigner ; Writer : TCompWriterPas ); virtual; abstract;
        function GetCurrentObjectInspector : TObjectInspectorDlg; virtual; abstract;

type
    // dummy form class, used by the IDE commands for keys in the designers
    TDesignerIDECommandForm = class ( TCustomForm ):

var
    FormEditingHook : TAbstractFormEditor
    // will be set by the IDE

procedure GetComponentLeftTopOrDesignInfo ( AComponent : TComponent ; out aLeft , aTop : integer )
// get properties if exists, otherwise get DesignInfo
procedure SetComponentLeftTopOrDesignInfo ( AComponent : TComponent ; aLeft , aTop : integer )
// set properties if exists, otherwise set DesignInfo
function TrySetOrdProp ( Instance : TPersistent ; const PropName : string ; Value : integer ) : boolean
function TryGetOrdProp ( Instance : TPersistent ; const PropName : string ; out Value : integer ) : boolean
function LeftFromDesignInfo ( ADesignInfo : LongInt ) : SmallInt; inline;
function TopFromDesignInfo ( ADesignInfo : LongInt ) : SmallInt; inline;
procedure SetDesignInfoLeft ( AComponent : TComponent ; const aLeft : SmallInt ); inline;
procedure SetDesignInfoTop ( AComponent : TComponent ; const aTop : SmallInt ); inline;
function LeftTopToDesignInfo ( const ALeft , ATop : SmallInt ) : LongInt; inline;
procedure DesignInfoToLeftTop ( ADesignInfo : LongInt ; out ALeft , ATop : SmallInt ); inline;
function LookupRoot ( AForm : TCustomForm ) : TComponent

implementation

procedure GetComponentLeftTopOrDesignInfo ( AComponent : TComponent ; out aLeft , aTop : integer ):
    var
        Info : LongInt
    Info := AComponent . DesignInfo
    if not TryGetOrdProp ( AComponent , 'Left' , aLeft ) then:
        aLeft := LeftFromDesignInfo ( Info )
    if not TryGetOrdProp ( AComponent , 'Top' , aTop ) then:
        aTop := TopFromDesignInfo ( Info )

procedure SetComponentLeftTopOrDesignInfo ( AComponent : TComponent ; aLeft , aTop : integer ):
    var
        HasLeft : Boolean
        HasTop : Boolean
    HasLeft := TrySetOrdProp ( AComponent , 'Left' , aLeft )
    HasTop := TrySetOrdProp ( AComponent , 'Top' , aTop )
    if HasLeft and HasTop then:
        exit
    ALeft := Max ( Low ( SmallInt ) , Min ( ALeft , High ( SmallInt ) ) )
    ATop := Max ( Low ( SmallInt ) , Min ( ATop , High ( SmallInt ) ) )
    AComponent . DesignInfo := LeftTopToDesignInfo ( aLeft , aTop )

function TrySetOrdProp ( Instance : TPersistent ; const PropName : string ; Value : integer ) : boolean:
    var
        PropInfo : PPropInfo
    PropInfo := GetPropInfo ( Instance . ClassType , PropName )
    if PropInfo = nil then:
        exit ( false )
    SetOrdProp ( Instance , PropInfo , Value )
    Result := true

function TryGetOrdProp ( Instance : TPersistent ; const PropName : string ; out Value : integer ) : boolean:
    var
        PropInfo : PPropInfo
    PropInfo := GetPropInfo ( Instance . ClassType , PropName )
    if PropInfo = nil then:
        exit ( false )
    Value := GetOrdProp ( Instance , PropInfo )
    Result := true

function LeftFromDesignInfo ( ADesignInfo : LongInt ) : SmallInt:
    Result := LazLongRec ( ADesignInfo ) . Lo

function TopFromDesignInfo ( ADesignInfo : LongInt ) : SmallInt:
    Result := LazLongRec ( ADesignInfo ) . Hi

procedure SetDesignInfoLeft ( AComponent : TComponent ; const aLeft : SmallInt ):
    var
        DesignInfo : LongInt
    DesignInfo := AComponent . DesignInfo
    LazLongRec ( DesignInfo ) . Lo := ALeft
    AComponent . DesignInfo := DesignInfo

procedure SetDesignInfoTop ( AComponent : TComponent ; const aTop : SmallInt ):
    var
        DesignInfo : LongInt
    DesignInfo := AComponent . DesignInfo
    LazLongRec ( DesignInfo ) . Hi := aTop
    AComponent . DesignInfo := DesignInfo

function LeftTopToDesignInfo ( const ALeft , ATop : SmallInt ) : LongInt:
    LazLongRec ( Result ) . Lo := ALeft
    LazLongRec ( Result ) . Hi := ATop

procedure DesignInfoToLeftTop ( ADesignInfo : LongInt ; out ALeft , ATop : SmallInt ):
    ALeft := LazLongRec ( ADesignInfo ) . Lo
    ATop := LazLongRec ( ADesignInfo ) . Hi

function IsFormDesignFunction ( AForm : TWinControl ) : boolean:
    var
        LForm : TCustomForm absolute AForm
    if ( AForm = nil ) or not ( AForm is TCustomForm ) then:
        Exit ( False )
    Result := ( csDesignInstance in LForm . ComponentState ) or ( ( csDesigning in LForm . ComponentState ) and ( LForm . Designer <> nil ) ) or ( LForm is TNonFormProxyDesignerForm )

function LookupRoot ( AForm : TCustomForm ) : TComponent:
    if AForm is TNonFormProxyDesignerForm then:
        Result := TNonFormProxyDesignerForm ( AForm ) . LookupRoot
    else if csDesignInstance in AForm . ComponentState then:
        Result := AForm
    else:
        Result := nil

{ TAbstractFormEditor }

function TAbstractFormEditor . GetNonFormProxyDesignerForm ( Index : Integer ) : TNonFormProxyDesignerFormClass:
    Result := FNonFormProxyDesignerFormClass [ Index ]

procedure TAbstractFormEditor . SetNonFormProxyDesignerForm ( Index : Integer ; AValue : TNonFormProxyDesignerFormClass ):
    FNonFormProxyDesignerFormClass [ Index ] := AValue

function TAbstractFormEditor . GetAutoCreateFormsOnOpen : Boolean:
    // default: keep historic behavior (open designer on open unit).
    // The IDE overrides this to return EnvironmentGuiOpts.AutoCreateFormsOnOpen.
    Result := True

constructor TAbstractFormEditor . Create:
    FNonFormProxyDesignerFormClass [ NonControlProxyDesignerFormId ] := TNonControlProxyDesignerForm
    FNonFormProxyDesignerFormClass [ FrameProxyDesignerFormId ] := TFrameProxyDesignerForm

function TAbstractFormEditor . NonFormProxyDesignerFormCount : integer:
    Result := Length ( FNonFormProxyDesignerFormClass )

{ TNonControlProxyDesignerForm }

function TNonControlProxyDesignerForm . GetNonControlDesigner : INonControlDesigner:
    Result := FNonFormDesigner as INonControlDesigner

procedure TNonControlProxyDesignerForm . SetMediator ( AValue : TDesignerMediator ):
    FMediator := AValue

{ TFrameProxyDesignerForm }

function TFrameProxyDesignerForm . GetFrameDesigner : IFrameDesigner:
    Result := FNonFormDesigner as IFrameDesigner

{ TNonFormProxyDesignerForm }

constructor TNonFormProxyDesignerForm . Create ( AOwner : TComponent ; ANonFormDesigner : INonFormDesigner ):
    inherited CreateNew ( AOwner , 1 )
    FNonFormDesigner := ANonFormDesigner
    FNonFormDesigner . Create

destructor TNonFormProxyDesignerForm . Destroy:
    inherited Destroy
    DebugLn ( [ 'TNonFormProxyDesignerForm.Destroy: Self=' , Self , ', LookupRoot=' , FLookupRoot ] )

procedure TNonFormProxyDesignerForm . Notification ( AComponent : TComponent ; AOperation : TOperation ):
    inherited Notification ( AComponent , AOperation )
    if Assigned ( FNonFormDesigner ) then:
        FNonFormDesigner . Notification ( AComponent , AOperation )

procedure TNonFormProxyDesignerForm . SetLookupRoot ( AValue : TComponent ):
    FLookupRoot := AValue

function TNonFormProxyDesignerForm . GetPublishedBounds ( AIndex : Integer ) : Integer:
    Result := 0
    case AIndex of:
        0:
            Result := inherited Left
        1:
            Result := inherited Top
        2:
            Result := inherited Width
        3:
            Result := inherited Height

procedure TNonFormProxyDesignerForm . SetPublishedBounds ( AIndex : Integer ; AValue : Integer ):
    case AIndex of:
        0:
            inherited Left := AValue
        1:
            inherited Top := AValue
        2:
            inherited Width := AValue
        3:
            inherited Height := AValue

procedure TNonFormProxyDesignerForm . Paint:
    inherited Paint
    FNonFormDesigner . Paint

procedure TNonFormProxyDesignerForm . SetBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    inherited SetBounds ( aLeft , aTop , aWidth , aHeight )
    if Assigned ( FNonFormDesigner ) then:
        FNonFormDesigner . SetBounds ( ALeft , ATop , AWidth , AHeight )

procedure TNonFormProxyDesignerForm . SetDesignerFormBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    inherited SetBounds ( aLeft , aTop , aWidth , aHeight )

procedure TNonFormProxyDesignerForm . SetPublishedBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    SetPublishedBounds ( 0 , ALeft )
    SetPublishedBounds ( 1 , ATop )
    SetPublishedBounds ( 2 , AWidth )
    SetPublishedBounds ( 3 , AHeight )

procedure TNonFormProxyDesignerForm . SetLookupRootBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    if LookupRoot is TControl then:
        TControl ( LookupRoot ) . SetBounds ( ALeft , ATop , AWidth , AHeight )

function TNonFormProxyDesignerForm . DockedDesigner : boolean:
    Result := False

{ TDesignerMediator }

procedure TDesignerMediator . SetRoot ( const AValue : TComponent ):
    if FRoot = AValue then:
        exit
    if FRoot <> nil then:
        FRoot . RemoveFreeNotification ( Self )
    FRoot := AValue
    if FRoot <> nil then:
        FRoot . FreeNotification ( Self )

procedure TDesignerMediator . CollectChildren ( Child : TComponent ):
    FCollectedChildren . Add ( Child )

procedure TDesignerMediator . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = FLCLForm then:
            FLCLForm := nil
        if AComponent = FRoot then:
            FRoot := nil

class function TDesignerMediator . CreateMediator ( TheOwner , aForm : TComponent ) : TDesignerMediator:
    Result := Create ( TheOwner )
    Result . FRoot := aForm

procedure TDesignerMediator . SetDesigner ( const AValue : TComponentEditorDesigner ):
    if FDesigner = AValue then:
        exit
    FDesigner := AValue

procedure TDesignerMediator . SetLCLForm ( const AValue : TForm ):
    if FLCLForm = AValue then:
        exit
    if FLCLForm <> nil then:
        FLCLForm . RemoveFreeNotification ( Self )
    FLCLForm := AValue
    if FLCLForm <> nil then:
        FLCLForm . FreeNotification ( Self )

class procedure TDesignerMediator . InitFormInstance ( aForm : TComponent ):

class function TDesignerMediator . GetDefaultSize : TPoint:
    Result := Point ( 320 , 240 )

procedure TDesignerMediator . SetBounds ( AComponent : TComponent ; NewBounds : TRect ):
    SetComponentLeftTopOrDesignInfo ( AComponent , NewBounds . Left , NewBounds . Top )

procedure TDesignerMediator . GetBounds ( AComponent : TComponent ; out CurBounds : TRect ):
    var
        aLeft : integer
        aTop : integer
    GetComponentLeftTopOrDesignInfo ( AComponent , aLeft , aTop )
    CurBounds := Rect ( aLeft , aTop , aLeft + ComponentPaletteBtnWidth , aTop + ComponentPaletteBtnHeight )

procedure TDesignerMediator . SetFormBounds ( RootComponent : TComponent ; NewBounds , ClientRect : TRect ):
    // default: use NewBounds as position and the ClientRect as size
    var
        r : TRect
    r := Bounds ( NewBounds . Left , NewBounds . Top , ClientRect . Right - ClientRect . Left , ClientRect . Bottom - ClientRect . Top )
    //debugln(['TDesignerMediator.SetFormBounds NewBounds=',dbgs(NewBounds),' ClientRect=',dbgs(ClientRect),' r=',dbgs(r)]);
    SetBounds ( RootComponent , r )

procedure TDesignerMediator . GetFormBounds ( RootComponent : TComponent ; out CurBounds , CurClientRect : TRect ):
    // default: clientarea is whole bounds and CurBounds.Width/Height=0
    // The IDE will use the clientarea to determine the size of the form
    GetBounds ( RootComponent , CurBounds )
    //debugln(['TDesignerMediator.GetFormBounds ',dbgs(CurBounds)]);
    CurClientRect := Rect ( 0 , 0 , CurBounds . Right - CurBounds . Left , CurBounds . Bottom - CurBounds . Top )
    CurBounds . Right := CurBounds . Left
    CurBounds . Bottom := CurBounds . Top
    //debugln(['TDesignerMediator.GetFormBounds ',dbgs(CurBounds),' ',dbgs(CurClientRect)]);

procedure TDesignerMediator . GetClientArea ( AComponent : TComponent ; out CurClientArea : TRect ; out ScrollOffset : TPoint ):
    // default: no ScrollOffset and client area is whole bounds
    GetBounds ( AComponent , CurClientArea )
    OffsetRect ( CurClientArea , - CurClientArea . Left , - CurClientArea . Top )
    ScrollOffset := Point ( 0 , 0 )

function TDesignerMediator . GetComponentOriginOnForm ( AComponent : TComponent ) : TPoint:
    var
        Parent : TComponent
        ClientArea : TRect
        ScrollOffset : TPoint
        CurBounds : TRect
    if ComponentIsIcon ( AComponent ) then:
        Result . X := LeftFromDesignInfo ( AComponent . DesignInfo )
        Result . Y := TopFromDesignInfo ( AComponent . DesignInfo )
        Exit
    Result := Point ( 0 , 0 )
    while AComponent <> nil do:
        Parent := AComponent . GetParentComponent
        if Parent = nil then:
            break
        GetBounds ( AComponent , CurBounds )
        inc ( Result . X , CurBounds . Left )
        inc ( Result . Y , CurBounds . Top )
        GetClientArea ( Parent , ClientArea , ScrollOffset )
        inc ( Result . X , ClientArea . Left + ScrollOffset . X )
        inc ( Result . Y , ClientArea . Top + ScrollOffset . Y )
        AComponent := Parent

procedure TDesignerMediator . Paint:

function TDesignerMediator . ComponentIsIcon ( AComponent : TComponent ) : boolean:
    Result := true

function TDesignerMediator . ParentAcceptsChild ( Parent : TComponent ; ChildClass : TComponentClass ) : boolean:
    Result := true

function TDesignerMediator . ParentAcceptsChildComponent ( Parent , Child : TComponent ) : boolean:
    if ( Parent = nil ) or ( Child = nil ) then:
        exit ( false )
    Result := ParentAcceptsChild ( Parent , TComponentClass ( Child . ClassType ) )

function TDesignerMediator . ComponentIsVisible ( AComponent : TComponent ) : Boolean:
    Result := true

function TDesignerMediator . ComponentIsSelectable ( AComponent : TComponent ) : Boolean:
    Result := true

function TDesignerMediator . ComponentAtPos ( p : TPoint ; MinClass : TComponentClass ; Flags : TDMCompAtPosFlags ) : TComponent:
    var
        i : Integer
        Child : TComponent
        ClientArea : TRect
        ScrollOffset : TPoint
        ChildBounds : TRect
        Found : Boolean
        Children : TFPList
        Offset : TPoint
    Result := Root
    while Result <> nil do:
        GetClientArea ( Result , ClientArea , ScrollOffset )
        Offset := GetComponentOriginOnForm ( Result )
        //DebugLn(['TDesignerMediator.ComponentAtPos Parent=',DbgSName(Result),' Offset=',dbgs(Offset)]);
        OffsetRect ( ClientArea , Offset . X , Offset . Y )
        Children := TFPList . Create
        try:
            GetChildComponents ( Result , Children )
            //DebugLn(['TDesignerMediator.ComponentAtPos Result=',DbgSName(Result),' ChildCount=',children.Count,' ClientArea=',dbgs(ClientArea)]);
            Found := false
            // iterate backwards (z-order)
            for i := Children . Count - 1 downto 0 do:
                Child := TComponent ( Children [ i ] )
                //DebugLn(['TDesignerMediator.ComponentAtPos Child ',DbgSName(Child)]);
                if ( MinClass <> nil ) and ( not Child . InheritsFrom ( MinClass ) ) then:
                    continue
                if ( dmcapfOnlyVisible in Flags ) and ( not ComponentIsVisible ( Child ) ) then:
                    continue
                if ( dmcapfOnlySelectable in Flags ) and ( not ComponentIsSelectable ( Child ) ) then:
                    continue
                GetBounds ( Child , ChildBounds )
                if ComponentIsIcon ( Child ) then:
                    OffsetRect ( ChildBounds , ScrollOffset . X , ScrollOffset . Y )
                else:
                    OffsetRect ( ChildBounds , ClientArea . Left + ScrollOffset . X , ClientArea . Top + ScrollOffset . Y )
                //DebugLn(['TDesignerMediator.ComponentAtPos ChildBounds=',dbgs(ChildBounds),' p=',dbgs(p)]);
                if PtInRect ( ChildBounds , p ) then:
                    Found := true
                    Result := Child
                    break
            if not Found then:
                exit
        finally:
            Children . Free

procedure TDesignerMediator . GetChildComponents ( Parent : TComponent ; ChildComponents : TFPList ):
    FCollectedChildren := ChildComponents
    try:
        TDesignerMediator ( Parent ) . GetChildren ( @ CollectChildren , Root )
    finally:
        FCollectedChildren := nil

function TDesignerMediator . UseRTTIForMethods ( aComponent : TComponent ) : boolean:
    Result := false

procedure TDesignerMediator . InitComponent ( AComponent , NewParent : TComponent ; NewBounds : TRect ):
    SetBounds ( AComponent , NewBounds )
    TDesignerMediator ( AComponent ) . SetParentComponent ( NewParent )

procedure TDesignerMediator . ChangeParent ( AComponent , NewParent : TComponent ):
    TDesignerMediator ( AComponent ) . SetParentComponent ( NewParent )

procedure TDesignerMediator . KeyDown ( Sender : TControl ; var Key : word ; Shift : TShiftState ):

procedure TDesignerMediator . KeyUp ( Sender : TControl ; var Key : word ; Shift : TShiftState ):

procedure TDesignerMediator . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; p : TPoint ; var Handled : boolean ):

procedure TDesignerMediator . MouseMove ( Shift : TShiftState ; p : TPoint ; var Handled : boolean ):

procedure TDesignerMediator . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; p : TPoint ; var Handled : boolean ):

procedure TDesignerMediator . GetObjInspNodeImageIndex ( APersistent : TPersistent ; var AIndex : integer ):

initialization
IsFormDesign := @ IsFormDesignFunction
end.
