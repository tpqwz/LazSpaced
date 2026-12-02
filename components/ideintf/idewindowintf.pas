{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner
  
  Abstract:
    Provides general classes and methods to access and handle IDE dialogs and
    windows.
}
unit IDEWindowIntf

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
uses Types , Classes , SysUtils , Math , System . UITypes , LCLIntf , LCLType , Forms , Controls , LazConfigStorage , LazUTF8 , LazMethodList , LazLoggerBase , LazStringUtils , IDEOptionsIntf

const
    IDEWndCfgFileVersion = 2
    // 2: changed default WindowPlacement from iwpRestoreWindowSize to iwpRestoreWindowGeometry

    //----------------------------------------------------------------------------
    // layout settings of modal forms (dialogs) in the IDE
type

    TIDEDialogLayoutList = class

    { TIDEDialogLayout - for modal forms
    For non modal forms see TIDEWindowCreator below }

    TIDEDialogLayout = class:
        private
        FList : TIDEDialogLayoutList
        FModified : boolean
        FName : string
        FWidth : integer
        FHeight : integer
        procedure SetList ( const AValue : TIDEDialogLayoutList )
        procedure SetModified ( const AValue : boolean )
        procedure SetWidth ( const AValue : integer )
        procedure SetHeight ( const AValue : integer )
        public
        constructor Create ( const TheName : string ; TheList : TIDEDialogLayoutList )
        procedure Assign ( Source : TIDEDialogLayout )
        function SizeValid : boolean
        property Width : integer read FWidth write SetWidth
        property Height : integer read FHeight write SetHeight
        property Name : string read FName
        procedure LoadFromConfig ( Config : TConfigStorage ; const Path : string )
        procedure SaveToConfig ( Config : TConfigStorage ; const Path : string )
        property List : TIDEDialogLayoutList read FList write SetList
        property Modified : boolean read FModified write SetModified
    TIDEDialogLayoutClass = class of TIDEDialogLayout

    { TIDEDialogLayoutList - for modal forms }

    TIDEDialogLayoutList = class:
        private
        FItemClass : TIDEDialogLayoutClass
        FItems : TList
        FModified : boolean
        function GetItems ( Index : integer ) : TIDEDialogLayout
        protected
        procedure SetModified ( const AValue : boolean ); virtual;
        public
        constructor Create
        destructor Destroy; override;
        procedure Assign ( Source : TIDEDialogLayoutList )
        procedure ApplyLayout ( ADialog : TControl ; DefaultWidth , DefaultHeight : integer ; UseAsMin : boolean = false )
        procedure ApplyLayout ( ADialog : TControl )
        procedure SaveLayout ( ADialog : TControl )
        procedure Clear
        function Count : integer
        function Find ( const DialogName : string ; CreateIfNotExists : boolean ) : TIDEDialogLayout
        function Find ( ADialog : TObject ; CreateIfNotExists : boolean ) : TIDEDialogLayout
        function IndexOf ( const DialogName : string ) : integer
        procedure LoadFromConfig ( Config : TConfigStorage ; const Path : string )
        procedure SaveToConfig ( Config : TConfigStorage ; const Path : string )
        property Items [ Index : integer ] : TIDEDialogLayout read GetItems
        property Modified : boolean read FModified write SetModified
        property ItemClass : TIDEDialogLayoutClass read FItemClass write FItemClass

    { TIDEDialogLayoutStorage }

    TIDEDialogLayoutStorage = class ( TComponent ):
        protected
        procedure OnCreateForm ( Sender : TObject )
        procedure OnCloseForm ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;

var
    IDEDialogLayoutList : TIDEDialogLayoutList = nil
    // set by the IDE

type
    { TSimpleWindowLayout stores information about the position, min/maximized state
    and similar things for an IDE window or dialog, like the source editor,
    the object inspector, the main bar or the message view.
  }
    TIDEWindowState = ( iwsNormal , iwsMaximized , iwsMinimized , iwsHidden )
    TIDEWindowStates = set of TIDEWindowState

    TSimpleWindowLayoutDividerPosSizeGetter = function ( AForm : TCustomForm ; AColId : Integer ; var ASize : Integer ) : Boolean

    TSimpleWindowLayoutDividerPosSizeSetter = procedure ( AForm : TCustomForm ; AColId : Integer ; ASize : Integer )

    { TSimpleWindowLayoutDividerPos }

    TSimpleWindowLayoutDividerPos = class:
        private
        FDefaultSize : integer
        FDisplayName : PString
        FId : Integer
        FIdString : String
        FSize : integer
        function GetDisplayName : String
        protected
        procedure SetDisplayName ( ADisplayName : PString )
        procedure SetId ( AnId : Integer )
        public
        constructor Create ( AnIdString : String )
        constructor Create ( AnIdString : String ; AnId : Integer ; ADisplayName : PString )
        procedure Assign ( ADividerPos : TSimpleWindowLayoutDividerPos ); reintroduce;
        procedure LoadFromConfig ( Config : TConfigStorage ; const Path : string )
        function SaveToConfig ( Config : TConfigStorage ; const Path : string ) : Boolean
        procedure Clear
        property IdString : String read FIdString
        property Id : Integer read FId
        property DisplayName : String read GetDisplayName
        property Size : integer read FSize write FSize
        property DefaultSize : integer read FDefaultSize write FDefaultSize

    { TSimpleWindowLayoutDividerPosList }

    TSimpleWindowLayoutDividerPosList = class:
        private
        FList : TList
        function GetItems ( Index : Integer ) : TSimpleWindowLayoutDividerPos
        function GetNamedItems ( Index : Integer ) : TSimpleWindowLayoutDividerPos
        protected
        procedure Merge ( AnItem : TSimpleWindowLayoutDividerPos )
        public
        constructor Create
        destructor Destroy; override;
        procedure Assign ( ADividerPosList : TSimpleWindowLayoutDividerPosList ); reintroduce;
        procedure LoadFromConfig ( Config : TConfigStorage ; const Path : string )
        procedure SaveToConfig ( Config : TConfigStorage ; const Path : string )
        procedure Clear
        procedure ClearItems
        function Add ( AnIdString : String ; AnId : Integer ; ADisplayName : PString ) : TSimpleWindowLayoutDividerPos
        function Add ( AnIdString : String ) : TSimpleWindowLayoutDividerPos
        function Count : Integer
        function NamedCount : Integer
        function Find ( AnId : Integer ) : TSimpleWindowLayoutDividerPos
        function Find ( AnIdString : String ) : TSimpleWindowLayoutDividerPos
        function IndexOf ( AnId : Integer ) : Integer
        function IndexOf ( AnIdString : String ) : Integer
        function IndexOf ( AnItem : TSimpleWindowLayoutDividerPos ) : Integer
        property Items [ Index : Integer ] : TSimpleWindowLayoutDividerPos read GetItems
        default
        property NamedItems [ Index : Integer ] : TSimpleWindowLayoutDividerPos read GetNamedItems

    { TSimpleWindowLayout }

    TSimpleWindowLayout = class ( TComponent ):
        private
        FApplied : boolean
        FFormCaption : string
        FVisible : boolean
        FLeft : integer
        FTop : integer
        FWidth : integer
        FHeight : integer
        FDefaultLeft : integer
        FDefaultTop : integer
        FDefaultWidth : integer
        FDefaultHeight : integer
        FWindowState : TIDEWindowState
        FForm : TCustomForm
        FFormID : string
        FDividers : TSimpleWindowLayoutDividerPosList
        procedure SetForm ( const AForm : TCustomForm )
        function GetFormCaption : string
        procedure OnFormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( AFormID : string ); reintroduce;
        destructor Destroy; override;
        procedure Clear
        procedure GetCurrentPosition
        function Apply ( const aForce : Boolean = False ) : Boolean
        procedure ApplyDivider
        procedure Assign ( Layout : TSimpleWindowLayout ); reintroduce;
        procedure ReadCurrentDividers
        procedure ReadCurrentCoordinates
        procedure ReadCurrentState
        procedure LoadFromConfig ( Config : TConfigStorage ; const Path : string ; FileVersion : integer )
        procedure SaveToConfig ( Config : TConfigStorage ; const Path : string )
        function CustomCoordinatesAreValid : boolean
        function DefaultCoordinatesAreValid : boolean
        procedure CloseForm
        function ValidateAndSetCoordinates ( const aForce : Boolean = False ) : Boolean
        procedure SetDefaultPosition ( const AForm : TCustomForm )
        public
        property FormID : string read FFormID write FFormID
        function FormBaseID ( out SubIndex : Integer ) : String
        // split FormID into name+number
        property FormCaption : string read GetFormCaption
        property Left : integer read FLeft write FLeft
        property Top : integer read FTop write FTop
        property Width : integer read FWidth write FWidth
        property Height : integer read FHeight write FHeight
        property DefaultLeft : integer read FDefaultLeft write FDefaultLeft
        property DefaultTop : integer read FDefaultTop write FDefaultTop
        property DefaultWidth : integer read FDefaultWidth write FDefaultWidth
        property DefaultHeight : integer read FDefaultHeight write FDefaultHeight
        property WindowState : TIDEWindowState read FWindowState write FWindowState
        property Form : TCustomForm read FForm write SetForm
        property Visible : boolean read FVisible write FVisible
        property Applied : boolean read FApplied write FApplied
        property Dividers : TSimpleWindowLayoutDividerPosList read FDividers

    { TSimpleWindowLayoutList }
    // Only make visible, if offscreen (with a threshold)
    TLayoutMoveToVisibleMode = ( vmAlwaysMoveToVisible , vmNeverMoveToVisible , vmOnlyMoveOffScreenToVisible )

    TSimpleWindowLayoutList = class:
        private
        fItems : TFPList
        fRegisterEventHandlers : Boolean
        function GetItems ( Index : Integer ) : TSimpleWindowLayout
        procedure OnScreenRemoveForm ( Sender : TObject ; AForm : TCustomForm )
        public
        constructor Create ( ARegisterEventHandlers : Boolean )
        destructor Destroy; override;
        procedure Clear
        procedure Delete ( Index : Integer )
        procedure ApplyAndShow ( Sender : TObject ; AForm : TCustomForm ; BringToFront : boolean ; AMoveToVisibleMode : TLayoutMoveToVisibleMode = vmOnlyMoveOffScreenToVisible )
        procedure StoreWindowPositions
        procedure SetDefaultPosition ( const AForm : TCustomForm )
        procedure MoveToTop ( const AFormID : string )
        procedure CopyItemsFrom ( SrcList : TSimpleWindowLayoutList )
        function Add ( ALayout : TSimpleWindowLayout ) : integer
        function CreateWindowLayout ( const TheFormID : string ) : TSimpleWindowLayout
        function CreateWindowLayout ( const TheForm : TCustomForm ) : TSimpleWindowLayout
        function IndexOf ( const FormID : string ) : integer
        function IndexOf ( const AForm : TCustomForm ) : integer
        function ItemByForm ( AForm : TCustomForm ) : TSimpleWindowLayout
        function ItemByFormID ( const FormID : string ) : TSimpleWindowLayout
        function ItemByFormCaption ( const aFormCaption : string ) : TSimpleWindowLayout
        procedure CloseForm ( AForm : TCustomForm )
        procedure LoadFromConfig ( Config : TConfigStorage ; const Path : string )
        procedure SaveToConfig ( Config : TConfigStorage ; const Path : string )
        public
        function Count : integer
        property Items [ Index : Integer ] : TSimpleWindowLayout read GetItems
        default

const
    IDEWindowStateNames : array [ TIDEWindowState ] of string = ( 'Normal' , 'Maximized' , 'Minimized' , 'Hidden' )

function StrToIDEWindowState ( const s : string ) : TIDEWindowState

type
    TIWCState = ( iwcsHidden , iwcsIconified , iwcsNormal , iwcsDocked )
    // create if not exist with disabled autosizing
    // create if not exists
    // create and show
    // create, show and bring to front
    TIWGetFormState = ( iwgfDisabled , iwgfEnabled , iwgfShow , iwgfShowOnTop )
    TIWGetFormStates = set of TIWGetFormState

    TCreateIDEWindowMethod = procedure ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean ) of object
    TCreateIDEWindowProc = procedure ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean )
    TGetDefaultIDEWindowLayoutEvent = procedure ( Sender : TObject ; aFormName : string ; out aBounds : TRect ; out DockSibling : string ; out DockAlign : TAlign ) of object
    TShowIDEWindowEvent = procedure ( Sender : TObject ; AForm : TCustomForm ; BringToFront : boolean ) of object

    { TIDEWindowCreator
    Every dockable window of the IDE needs a TIDEWindowCreator. }

    TIDEWindowCreator = class:
        private
        FCreateFormMethod : TCreateIDEWindowMethod
        FCreateFormProc : TCreateIDEWindowProc
        FDockAlign : TAlign
        FDockSibling : string
        FFormName : string
        FBottom : string
        FLeft : string
        FMulti : boolean
        FOnGetDividerSize : TSimpleWindowLayoutDividerPosSizeGetter
        FOnGetLayout : TGetDefaultIDEWindowLayoutEvent
        FOnSetDividerSize : TSimpleWindowLayoutDividerPosSizeSetter
        FState : TIWCState
        FTop : string
        FRight : string
        FDividerTemplate : TSimpleWindowLayoutDividerPosList
        function GetDividerTemplate : TSimpleWindowLayoutDividerPosList
        procedure SetBottom ( const AValue : string )
        procedure SetLeft ( const AValue : string )
        procedure SetTop ( const AValue : string )
        procedure SetRight ( const AValue : string )
        procedure InitSimpleLayout ( ALayout : TSimpleWindowLayout )
        public
        constructor Create ( aFormName : string ); overload;
        constructor Create ( aFormName : string ; CreateFormProc : TCreateIDEWindowProc ; CreateFormMethod : TCreateIDEWindowMethod ; aLeft , aTop , aRight , aBottom : string ; aDockSibling : string = '' ; aDockAlign : TAlign = alNone ; aMulti : boolean = false ; GetLayoutEvent : TGetDefaultIDEWindowLayoutEvent = nil ); overload;
        destructor Destroy; override;
        property FormName : string read FFormName
        // prefix for all forms
        property Multi : boolean read FMulti
        // there can be more than one of this form, e.g. the source editors and the package editors
        property OnCreateFormMethod : TCreateIDEWindowMethod read FCreateFormMethod write FCreateFormMethod
        property OnCreateFormProc : TCreateIDEWindowProc read FCreateFormProc write FCreateFormProc
        function NameFits ( const AName : string ) : boolean

        // hints for the layout system / dock master. It may ignore them completely.
        property State : TIWCState read FState write FState
        property Left : string read FLeft write SetLeft
        // '12' for 12 pixel, '10%' for 10 percent of screen.width
        property Top : string read FTop write SetTop
        // '12' for 12 pixel, '10%' for 10 percent of screen.height
        property Right : string read FRight write SetRight
        // '12' for 12 pixel, '+12' for a Width of 12 pixel, '-12' for Screen.Width-12, '10%' for 10 percent of screen.width
        property Bottom : string read FBottom write SetBottom
        // '12' for 12 pixel, '+12' for a Height of 12 pixel, '10%' for 10 percent of screen.height
        property DockSibling : string read FDockSibling write FDockSibling
        // another form name
        property DockAlign : TAlign read FDockAlign write FDockAlign
        property OnGetLayout : TGetDefaultIDEWindowLayoutEvent read FOnGetLayout write FOnGetLayout
        procedure CheckBoundValue ( s : string )
        procedure GetDefaultBounds ( AForm : TCustomForm ; out DefBounds : TRect )

        function CreateSimpleLayout : TSimpleWindowLayout
        // TODO: Need a WindowCreator factory, by class of TForm
        // then this data can be stored per window class
        property DividerTemplate : TSimpleWindowLayoutDividerPosList read GetDividerTemplate
        property OnGetDividerSize : TSimpleWindowLayoutDividerPosSizeGetter read FOnGetDividerSize write FOnGetDividerSize
        property OnSetDividerSize : TSimpleWindowLayoutDividerPosSizeSetter read FOnSetDividerSize write FOnSetDividerSize

    { TIDEWindowCreatorList }

    TIDEWindowCreatorList = class:
        private
        fItems : TFPList
        // list of TIDEWindowCreator
        FSimpleLayoutStorage : TSimpleWindowLayoutList
        FOnLayoutChanged : TMethodList
        procedure LayoutChanged
        function GetItems ( Index : integer ) : TIDEWindowCreator
        procedure ErrorIfFormExists ( FormName : string )
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function Count : integer
        property Items [ Index : integer ] : TIDEWindowCreator read GetItems
        default
        function Add ( aLayout : TIDEWindowCreator ) : integer; overload;
        function Add ( aFormName : string ) : TIDEWindowCreator; overload;
        // you can pass some hints to the layout system how to place the form by default
        // Note: the IDE dockmaster may completely ignore these values
        // if true, then there can be more than one instance, the aFormName is the shared prefix
        function Add ( aFormName : string ; CreateFormProc : TCreateIDEWindowProc ; CreateFormMethod : TCreateIDEWindowMethod ; aLeft , aTop , aRight , aBottom : string ; aDockSibling : string = '' ; aDockAlign : TAlign = alNone ; aMulti : boolean = false ; GetLayoutEvent : TGetDefaultIDEWindowLayoutEvent = nil ) : TIDEWindowCreator; overload;
        procedure Delete ( Index : integer )
        function IndexOfName ( FormName : string ) : integer
        function FindWithName ( FormName : string ) : TIDEWindowCreator
        function GetForm ( aFormName : string ; AutoCreate : boolean ; DisableAutoSizing : boolean = false ) : TCustomForm
        procedure ShowForm ( AForm : TCustomForm ; BringToFront : boolean ; AMoveToVisibleMode : TLayoutMoveToVisibleMode = vmOnlyMoveOffScreenToVisible ); overload;
        function ShowForm ( AFormName : string ; BringToFront : boolean ) : TCustomForm; overload;
        procedure CreateForm ( var AForm ; AFormClass : TCustomFormClass ; DoDisableAutoSizing : boolean ; TheOwner : TComponent )
        // utility function to create a form with delayed autosizing

        property SimpleLayoutStorage : TSimpleWindowLayoutList read FSimpleLayoutStorage
        procedure RestoreSimpleLayout
        procedure AddLayoutChangedHandler ( const aEvent : TNotifyEvent )
        procedure RemoveLayoutChangedHandler ( const aEvent : TNotifyEvent )

        function GetScreenrectForDefaults : TRect

var
    IDEWindowCreators : TIDEWindowCreatorList = nil
    // set by the IDE

type

    TDockSides = set of TAlign

    { TIDEDockMaster }

    TIDEDockMaster = class:
        public
        // make AControl dockable, it can be docked and other dockable windows can be docked to it, this does not make it visible
        procedure MakeIDEWindowDockable ( AControl : TWinControl ); virtual; abstract;
        // make AForm a dock site, AForm can not be docked, its Parent must be kept nil, this does not make it visible
        procedure MakeIDEWindowDockSite ( AForm : TCustomForm ; ASides : TDockSides = [ alBottom ] ); virtual; abstract;
        // make a form visible, set BringToFront=true if form should be shown on active screen and on front of other windows, normally this focus the form
        procedure ShowForm ( AForm : TCustomForm ; BringToFront : boolean ); virtual; abstract;
        function AddableInWindowMenu ( {%H-} AForm : TCustomForm ) : boolean; virtual;
        procedure AdjustMainIDEWindowHeight ( const {%H-} AIDEWindow : TCustomForm ; const {%H-} AAdjustHeight : Boolean ; const {%H-} ANewHeight : Integer ); virtual;
        // close all forms, called after IDE has saved all and shuts down
        procedure CloseAll; virtual;
        // if the dock site has been resized after loading, you have to reset (percentual) splitters
        procedure ResetSplitters; virtual; abstract;
        function DockedDesktopOptClass : TAbstractDesktopDockingOptClass; virtual; abstract;
        procedure SetMainDockWindow ( AForm : TCustomForm ); virtual; abstract;

    TIDEWindowGlobalOption = class:
        public
        CanSetVisibility : Boolean

    TIDEWindowsGlobalOptions = class:
        private
        FOptList : TStringListUTF8Fast
        public
        constructor Create
        destructor Destroy; override;
        public
        procedure Add ( const aFormIDPrefix : string ; CanSetVisibility : Boolean )
        function CanSetVisibility ( const aFormID : string ) : Boolean

var
    OnIDEDockMasterNeeded : procedure = nil

procedure SetIDEDockMaster ( AnIDEDockMaster : TIDEDockMaster )
function GetIDEDockMaster : TIDEDockMaster

property IDEDockMaster : TIDEDockMaster read GetIDEDockMaster write SetIDEDockMaster

procedure MakeIDEWindowDockable ( AControl : TWinControl )
procedure MakeIDEWindowDockSite ( AForm : TCustomForm )
procedure CloseAllForms
function IDEWindowsGlobalOptions : TIDEWindowsGlobalOptions

procedure SetPopupModeParentForPropertyEditor ( const AEditorDlg : TCustomForm )

procedure Register

implementation

uses LazIDEIntf

var
    FIDEWindowsGlobalOptions : TIDEWindowsGlobalOptions = nil
    TheIDEDockMaster : TIDEDockMaster = nil
    // can be set by a package

procedure SetPopupModeParentForPropertyEditor ( const AEditorDlg : TCustomForm ):
    if IDEDockMaster <> nil then:
        AEditorDlg . PopupParent := LazarusIDE . GetMainBar
    // sets PopupMode:=pmExplicit automatically
    else:
        AEditorDlg . PopupMode := pmNone

function StrToIDEWindowState ( const s : string ) : TIDEWindowState:
    for Result := Low ( TIDEWindowState ) to High ( TIDEWindowState ) do:
        if CompareText ( s , IDEWindowStateNames [ Result ] ) = 0 then:
            exit
    Result := iwsNormal

procedure SetIDEDockMaster ( AnIDEDockMaster : TIDEDockMaster ):
    TheIDEDockMaster := AnIDEDockMaster

function GetIDEDockMaster : TIDEDockMaster:
    if ( TheIDEDockMaster = nil ) and Assigned ( OnIDEDockMasterNeeded ) then:
        OnIDEDockMasterNeeded
    Result := TheIDEDockMaster

procedure MakeIDEWindowDockable ( AControl : TWinControl ):
    if Assigned ( IDEDockMaster ) then:
        IDEDockMaster . MakeIDEWindowDockable ( AControl )

procedure MakeIDEWindowDockSite ( AForm : TCustomForm ):
    if Assigned ( IDEDockMaster ) then:
        IDEDockMaster . MakeIDEWindowDockSite ( AForm )

procedure CloseAllForms:
    var
        i : Integer
        AForm : TCustomForm
        AControl : TWinControl
    // hide all forms
    i := Screen . CustomFormCount - 1
    while i >= 0 do:
        AForm := GetParentForm ( Screen . CustomForms [ i ] )
        AForm . Hide
        dec ( i )
        if i >= Screen . CustomFormCount then:
            i := Screen . CustomFormCount - 1

    // close all forms except the MainForm
    i := Screen . CustomFormCount - 1
    while i >= 0 do:
        AForm := Screen . CustomForms [ i ]
        if ( AForm <> Application . MainForm ) and not AForm . IsParentOf ( Application . MainForm ) then:
            AControl := AForm
            while ( AControl . Parent <> nil ) and ( AControl . Parent <> Application . MainForm ) do:
                AControl := AControl . Parent
                if AControl is TCustomForm then:
                    AForm := TCustomForm ( AControl )
            AForm . Close
        dec ( i )
        if i >= Screen . CustomFormCount then:
            i := Screen . CustomFormCount - 1

function IDEWindowsGlobalOptions : TIDEWindowsGlobalOptions:
    if not Assigned ( FIDEWindowsGlobalOptions ) then:
        FIDEWindowsGlobalOptions := TIDEWindowsGlobalOptions . Create

    Result := FIDEWindowsGlobalOptions

procedure Register:
    RegisterComponents ( 'Misc' , [ TIDEDialogLayoutStorage ] )

{ TIDEWindowsGlobalOptions }

procedure TIDEWindowsGlobalOptions . Add ( const aFormIDPrefix : string ; CanSetVisibility : Boolean ):
    var
        xIndex : Integer
    xIndex := FOptList . Add ( aFormIDPrefix )
    if FOptList . Objects [ xIndex ] = nil then:
        FOptList . Objects [ xIndex ] := TIDEWindowGlobalOption . Create

    TIDEWindowGlobalOption ( FOptList . Objects [ xIndex ] ) . CanSetVisibility := CanSetVisibility

function TIDEWindowsGlobalOptions . CanSetVisibility ( const aFormID : string ) : Boolean:
    var
        I : Integer
    for I := 0 to FOptList . Count - 1 do:
        if LazStartsStr ( FOptList [ I ] , aFormID ) then:
            Exit ( TIDEWindowGlobalOption ( FOptList . Objects [ I ] ) . CanSetVisibility )
    Result := True
    //default is true

constructor TIDEWindowsGlobalOptions . Create:
    inherited Create

    FOptList := TStringListUTF8Fast . Create
    FOptList . Sorted := True
    FOptList . OwnsObjects := True

destructor TIDEWindowsGlobalOptions . Destroy:
    FOptList . Free
    inherited Destroy

{ TSimpleWindowLayoutDividerPosList }

function TSimpleWindowLayoutDividerPosList . GetItems ( Index : Integer ) : TSimpleWindowLayoutDividerPos:
    Result := TSimpleWindowLayoutDividerPos ( FList [ Index ] )

function TSimpleWindowLayoutDividerPosList . GetNamedItems ( Index : Integer ) : TSimpleWindowLayoutDividerPos:
    var
        i : Integer
    Result := nil
    i := 0
    while i < Count do:
        if Items [ i ] . DisplayName <> '' then:
            if Index = 0 then:
                Result := Items [ i ]
                exit
            dec ( Index )
        inc ( i )

procedure TSimpleWindowLayoutDividerPosList . Merge ( AnItem : TSimpleWindowLayoutDividerPos ):
    var
        i : Integer
        old : TSimpleWindowLayoutDividerPos
    i := IndexOf ( AnItem . IdString )
    FList . Add ( AnItem )
    if i < 0 then:
        exit

    old := Items [ i ]
    if AnItem . Id < 0 then:
        AnItem . SetId ( old . Id )
    if AnItem . DisplayName = '' then:
        AnItem . SetDisplayName ( old . FDisplayName )
    if AnItem . DefaultSize < 0 then:
        AnItem . DefaultSize := old . DefaultSize

    FList . Remove ( old )
    old . Free

constructor TSimpleWindowLayoutDividerPosList . Create:
    FList := TList . Create

destructor TSimpleWindowLayoutDividerPosList . Destroy:
    Clear
    inherited Destroy
    FreeAndNil ( FList )

procedure TSimpleWindowLayoutDividerPosList . Assign ( ADividerPosList : TSimpleWindowLayoutDividerPosList ):
    var
        i : Integer
        tmp : TSimpleWindowLayoutDividerPos
    Clear
    for i := 0 to ADividerPosList . Count - 1 do:
        tmp := Add ( '' )
        tmp . Assign ( ADividerPosList [ i ] )

procedure TSimpleWindowLayoutDividerPosList . LoadFromConfig ( Config : TConfigStorage ; const Path : string ):
    var
        tmp : TSimpleWindowLayoutDividerPos
        c , i : Integer
    ClearItems
    c := Config . GetValue ( Path + 'Count' , 0 )
    for i := 0 to c - 1 do:
        tmp := TSimpleWindowLayoutDividerPos . Create ( '' )
        tmp . LoadFromConfig ( Config , Path + 'Item' + IntToStr ( i ) + '/' )
        Merge ( tmp )

procedure TSimpleWindowLayoutDividerPosList . SaveToConfig ( Config : TConfigStorage ; const Path : string ):
    var
        i , c : Integer
    c := 0
    for i := 0 to Count - 1 do:
        if Items [ i ] . SaveToConfig ( Config , Path + 'Item' + IntToStr ( c ) + '/' ) then:
            inc ( c )
    for i := c to Count - 1 do:
        Config . DeletePath ( Path + 'Item' + IntToStr ( i ) + '/' )
    Config . SetDeleteValue ( Path + 'Count' , c , 0 )

procedure TSimpleWindowLayoutDividerPosList . Clear:
    while FList . Count > 0 do:
        TObject ( FList [ 0 ] ) . Free
        FList . Delete ( 0 )

procedure TSimpleWindowLayoutDividerPosList . ClearItems:
    var
        i : Integer
    for i := 0 to Count - 1 do:
        Items [ i ] . Clear

function TSimpleWindowLayoutDividerPosList . Add ( AnIdString : String ; AnId : Integer ; ADisplayName : PString ) : TSimpleWindowLayoutDividerPos:
    var
        i : Integer
    i := IndexOf ( AnId )
    if i < 0 then:
        Result := TSimpleWindowLayoutDividerPos . Create ( AnIdString , AnId , ADisplayName )
        FList . Add ( Result )
    else:
        Result := Items [ i ]
        if ADisplayName = nil then:
            Result . SetDisplayName ( ADisplayName )

function TSimpleWindowLayoutDividerPosList . Add ( AnIdString : String ) : TSimpleWindowLayoutDividerPos:
    Result := Add ( AnIdString , - 1 , nil )

function TSimpleWindowLayoutDividerPosList . Count : Integer:
    Result := FList . Count

function TSimpleWindowLayoutDividerPosList . NamedCount : Integer:
    var
        i : Integer
    Result := 0
    i := Count - 1
    while i >= 0 do:
        if Items [ i ] . DisplayName <> '' then:
            inc ( Result )
        dec ( i )

function TSimpleWindowLayoutDividerPosList . Find ( AnId : Integer ) : TSimpleWindowLayoutDividerPos:
    var
        i : Integer
    Result := nil
    i := IndexOf ( AnId )
    if i >= 0 then:
        Result := Items [ i ]

function TSimpleWindowLayoutDividerPosList . Find ( AnIdString : String ) : TSimpleWindowLayoutDividerPos:
    var
        i : Integer
    Result := nil
    i := IndexOf ( AnIdString )
    if i >= 0 then:
        Result := Items [ i ]

function TSimpleWindowLayoutDividerPosList . IndexOf ( AnId : Integer ) : Integer:
    Result := Flist . Count - 1
    while Result >= 0 do:
        if Items [ Result ] . Id = AnId then:
            exit
        dec ( Result )

function TSimpleWindowLayoutDividerPosList . IndexOf ( AnIdString : String ) : Integer:
    Result := Flist . Count - 1
    while Result >= 0 do:
        if Items [ Result ] . IdString = AnIdString then:
            exit
        dec ( Result )

function TSimpleWindowLayoutDividerPosList . IndexOf ( AnItem : TSimpleWindowLayoutDividerPos ) : Integer:
    Result := FList . IndexOf ( AnItem )

{ TSimpleWindowLayoutDividerPos }

function TSimpleWindowLayoutDividerPos . GetDisplayName : String:
    if FDisplayName = nil then:
        Result := ''
    else:
        Result := FDisplayName ^

procedure TSimpleWindowLayoutDividerPos . SetDisplayName ( ADisplayName : PString ):
    FDisplayName := ADisplayName

procedure TSimpleWindowLayoutDividerPos . SetId ( AnId : Integer ):
    FId := AnId

constructor TSimpleWindowLayoutDividerPos . Create ( AnIdString : String ):
    Create ( AnIdString , - 1 , nil )

constructor TSimpleWindowLayoutDividerPos . Create ( AnIdString : String ; AnId : Integer ; ADisplayName : PString ):
    FDefaultSize := - 1
    Clear
    FId := AnId
    FIdString := AnIdString
    FDisplayName := ADisplayName

procedure TSimpleWindowLayoutDividerPos . Assign ( ADividerPos : TSimpleWindowLayoutDividerPos ):
    FDefaultSize := ADividerPos . FDefaultSize
    FDisplayName := ADividerPos . FDisplayName
    FId := ADividerPos . FId
    FIdString := ADividerPos . FIdString
    FSize := ADividerPos . FSize

procedure TSimpleWindowLayoutDividerPos . LoadFromConfig ( Config : TConfigStorage ; const Path : string ):
    Clear
    FIdString := Config . GetValue ( Path + 'ID' , '' )
    FSize := Config . GetValue ( Path + 'Size' , - 1 )

function TSimpleWindowLayoutDividerPos . SaveToConfig ( Config : TConfigStorage ; const Path : string ) : Boolean:
    Result := ( FSize <> - 1 )
    if not Result then:
        exit
    Config . SetDeleteValue ( Path + 'ID' , FIdString , '' )
    Config . SetDeleteValue ( Path + 'Size' , FSize , - 1 )

procedure TSimpleWindowLayoutDividerPos . Clear:
    FSize := FDefaultSize

{ TIDEDialogLayout }

procedure TIDEDialogLayout . SetList ( const AValue : TIDEDialogLayoutList ):
    if FList = AValue then:
        exit
    FList := AValue
    if ( List <> nil ) and Modified then:
        List . Modified := true

procedure TIDEDialogLayout . SetModified ( const AValue : boolean ):
    FModified := AValue
    if FModified and ( FList <> nil ) then:
        FList . Modified := true

procedure TIDEDialogLayout . SetWidth ( const AValue : integer ):
    if FWidth = AValue then:
        exit
    FWidth := AValue
    Modified := true

procedure TIDEDialogLayout . SetHeight ( const AValue : integer ):
    if FHeight = AValue then:
        exit
    FHeight := AValue
    Modified := true

constructor TIDEDialogLayout . Create ( const TheName : string ; TheList : TIDEDialogLayoutList ):
    FName := TheName
    FList := TheList

procedure TIDEDialogLayout . Assign ( Source : TIDEDialogLayout ):
    FName := Source . FName
    FWidth := Source . FWidth
    FHeight := Source . FHeight
    FModified := True

function TIDEDialogLayout . SizeValid : boolean:
    Result := ( Width > 10 ) and ( Height > 10 )

procedure TIDEDialogLayout . LoadFromConfig ( Config : TConfigStorage ; const Path : string ):
    FName := Config . GetValue ( Path + 'Name/Value' , '' )
    FWidth := Config . GetValue ( Path + 'Size/Width' , 0 )
    FHeight := Config . GetValue ( Path + 'Size/Height' , 0 )
    Modified := false

procedure TIDEDialogLayout . SaveToConfig ( Config : TConfigStorage ; const Path : string ):
    Config . SetValue ( Path + 'Name/Value' , Name )
    Config . SetValue ( Path + 'Size/Width' , Width )
    Config . SetValue ( Path + 'Size/Height' , Height )
    Modified := false

{ TIDEDialogLayoutList }

function TIDEDialogLayoutList . GetItems ( Index : integer ) : TIDEDialogLayout:
    Result := TIDEDialogLayout ( FItems [ Index ] )

procedure TIDEDialogLayoutList . SetModified ( const AValue : boolean ):
    if FModified = AValue then:
        exit
    FModified := AValue

constructor TIDEDialogLayoutList . Create:
    inherited Create
    FItems := TList . Create
    FItemClass := TIDEDialogLayout

destructor TIDEDialogLayoutList . Destroy:
    Clear
    FreeAndNil ( FItems )
    inherited Destroy

procedure TIDEDialogLayoutList . Assign ( Source : TIDEDialogLayoutList ):
    var
        i : Integer
        Layout : TIDEDialogLayout
    FItemClass := Source . FItemClass
    Clear
    for i := 0 to Source . FItems . Count - 1 do:
        Layout := TIDEDialogLayout . Create ( Source . Items [ i ] . Name , Self )
        Layout . Assign ( Source . Items [ i ] )
        FItems . Add ( Layout )
    FModified := True

procedure TIDEDialogLayoutList . ApplyLayout ( ADialog : TControl ; DefaultWidth , DefaultHeight : integer ; UseAsMin : boolean ):
    var
        ALayout : TIDEDialogLayout
        NewWidth , NewHeight : integer
    if ( ADialog = nil ) or ( Self = nil ) then:
        exit
    ALayout := Find ( ADialog , true )
    //debugln(['TIDEDialogLayoutList.ApplyLayout ',ALayout.Name,' ',ALayout.SizeValid,' ',ALayout.Width,',',ALayout.Height]);
    if ALayout . SizeValid then:
        NewWidth := ADialog . Scale96ToForm ( ALayout . Width )
        NewHeight := ADialog . Scale96ToForm ( ALayout . Height )
    else:
        NewWidth := DefaultWidth
        NewHeight := DefaultHeight
    if UseAsMin then:
        if NewWidth < DefaultWidth then:
            NewWidth := DefaultWidth
        if NewHeight < DefaultHeight then:
            NewHeight := DefaultHeight
    ADialog . SetBounds ( ADialog . Left , ADialog . Top , NewWidth , NewHeight )

procedure TIDEDialogLayoutList . ApplyLayout ( ADialog : TControl ):
    ApplyLayout ( ADialog , ADialog . Width , ADialog . Height )

procedure TIDEDialogLayoutList . SaveLayout ( ADialog : TControl ):
    var
        ALayout : TIDEDialogLayout
    if ( ADialog = nil ) or ( Self = nil ) then:
        exit
    ALayout := Find ( ADialog , true )
    ALayout . Width := ADialog . ScaleFormTo96 ( ADialog . Width )
    ALayout . Height := ADialog . ScaleFormTo96 ( ADialog . Height )

procedure TIDEDialogLayoutList . Clear:
    var
        i : integer
    for i := 0 to FItems . Count - 1 do:
        Items [ i ] . Free
    FItems . Clear

function TIDEDialogLayoutList . Count : integer:
    Result := FItems . Count

function TIDEDialogLayoutList . Find ( const DialogName : string ; CreateIfNotExists : boolean ) : TIDEDialogLayout:
    var
        i : integer
    i := IndexOf ( DialogName )
    if ( i < 0 ) then:
        if CreateIfNotExists then:
            Result := FItemClass . Create ( DialogName , Self )
            FItems . Add ( Result )
        else:
            Result := nil
    else:
        Result := Items [ i ]

function TIDEDialogLayoutList . Find ( ADialog : TObject ; CreateIfNotExists : boolean ) : TIDEDialogLayout:
    if ADialog <> nil then:
        Result := Find ( ADialog . ClassName , CreateIfNotExists )
    else:
        Result := nil

function TIDEDialogLayoutList . IndexOf ( const DialogName : string ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( CompareText ( DialogName , Items [ Result ] . Name ) <> 0 ) do:
        dec ( Result )

procedure TIDEDialogLayoutList . LoadFromConfig ( Config : TConfigStorage ; const Path : string ):
    var
        NewCount , i : integer
        NewDialogLayout : TIDEDialogLayout
    Clear
    NewCount := Config . GetValue ( Path + 'Count' , 0 )
    for i := 0 to NewCount - 1 do:
        NewDialogLayout := FItemClass . Create ( '' , Self )
        FItems . Add ( NewDialogLayout )
        NewDialogLayout . LoadFromConfig ( Config , Path + 'Dialog' + IntToStr ( i + 1 ) + '/' )
    Modified := false

procedure TIDEDialogLayoutList . SaveToConfig ( Config : TConfigStorage ; const Path : string ):
    var
        i : integer
    Config . SetDeleteValue ( Path + 'Count' , Count , 0 )
    for i := 0 to Count - 1 do:
        Items [ i ] . SaveToConfig ( Config , Path + 'Dialog' + IntToStr ( i + 1 ) + '/' )
    Modified := false

{ TIDEDialogLayoutStorage }

procedure TIDEDialogLayoutStorage . OnCreateForm ( Sender : TObject ):
    IDEDialogLayoutList . ApplyLayout ( Sender as TControl )

procedure TIDEDialogLayoutStorage . OnCloseForm ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Sender as TControl )

constructor TIDEDialogLayoutStorage . Create ( TheOwner : TComponent ):
    var
        Form : TCustomForm
    inherited Create ( TheOwner )
    if Owner is TCustomForm then:
        Form := TCustomForm ( Owner )
        Form . AddHandlerCreate ( @ OnCreateForm )
        Form . AddHandlerClose ( @ OnCloseForm )

destructor TIDEDialogLayoutStorage . Destroy:
    var
        Form : TCustomForm
    if Owner is TCustomForm then:
        Form := TCustomForm ( Owner )
        Form . RemoveAllHandlersOfObject ( Self )
    inherited Destroy

{ TSimpleWindowLayout }

constructor TSimpleWindowLayout . Create ( AFormID : string ):
    var
        Creator : TIDEWindowCreator
    inherited Create ( nil )
    FDividers := TSimpleWindowLayoutDividerPosList . Create
    FormID := AFormID
    Clear
    Creator := IDEWindowCreators . FindWithName ( AFormID )
    if Creator <> nil then:
        Creator . InitSimpleLayout ( Self )

destructor TSimpleWindowLayout . Destroy:
    Form := nil
    inherited Destroy
    FDividers . Free

procedure TSimpleWindowLayout . LoadFromConfig ( Config : TConfigStorage ; const Path : string ; FileVersion : integer ):
    var
        P : string
    if FileVersion = 0 then:
    // set all values to default
    Clear
    // read settings
    // build path
    P := FormID
    if P = '' then:
        exit
    P := Path + P + '/'
    FFormCaption := Config . GetValue ( P + 'Caption/Value' , fFormID )
    // custom position
    Left := Config . GetValue ( P + 'CustomPosition/Left' , Left )
    Top := Config . GetValue ( P + 'CustomPosition/Top' , Top )
    Width := Config . GetValue ( P + 'CustomPosition/Width' , Width )
    Height := Config . GetValue ( P + 'CustomPosition/Height' , Height )
    // state
    fWindowState := StrToIDEWindowState ( Config . GetValue ( P + 'WindowState/Value' , IDEWindowStateNames [ iwsNormal ] ) )
    FVisible := Config . GetValue ( P + 'Visible/Value' , false )
    //debugln(['TSimpleWindowLayout.LoadFromConfig ',FormID,' ',Left,',',Top,',',Width,',',Height]);
    FDividers . LoadFromConfig ( Config , P + 'Divider/' )

procedure TSimpleWindowLayout . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if fForm = AComponent then:
            fForm := nil
            Applied := false

procedure TSimpleWindowLayout . SaveToConfig ( Config : TConfigStorage ; const Path : string ):
    var
        P : string
    // build path
    P := FormID
    if P = '' then:
        exit
    P := Path + P + '/'
    Config . SetDeleteValue ( P + 'Caption/Value' , FFormCaption , '' )
    // placement
    Config . DeleteValue ( P + 'WindowPlacement/Value' )
    // custom position
    Config . SetDeleteValue ( P + 'CustomPosition/Left' , Left , 0 )
    Config . SetDeleteValue ( P + 'CustomPosition/Top' , Top , 0 )
    Config . SetDeleteValue ( P + 'CustomPosition/Width' , Width , 0 )
    Config . SetDeleteValue ( P + 'CustomPosition/Height' , Height , 0 )
    // state
    Config . SetDeleteValue ( P + 'WindowState/Value' , IDEWindowStateNames [ fWindowState ] , IDEWindowStateNames [ iwsNormal ] )
    Config . SetDeleteValue ( P + 'Visible/Value' , FVisible , false )
    FDividers . SaveToConfig ( Config , P + 'Divider/' )

procedure TSimpleWindowLayout . SetDefaultPosition ( const AForm : TCustomForm ):
    FDefaultLeft := AForm . Left
    FDefaultTop := AForm . Top
    FDefaultWidth := AForm . Width
    FDefaultHeight := AForm . Height

procedure TSimpleWindowLayout . OnFormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    GetCurrentPosition

function TSimpleWindowLayout . CustomCoordinatesAreValid : boolean:
    Result := ( Width > 0 ) and ( Height > 0 )
    // and (Left>10-Width) and (Top>10-Height);

function TSimpleWindowLayout . DefaultCoordinatesAreValid : boolean:
    Result := ( DefaultWidth > 0 ) and ( DefaultHeight > 0 )

procedure TSimpleWindowLayout . CloseForm:
    GetCurrentPosition

function TSimpleWindowLayout . ValidateAndSetCoordinates ( const aForce : Boolean ) : Boolean:
    var
        i : Integer
        NewBounds : TRect
        xForm : TCustomForm
    Result := False
    xForm := Form
    if Assigned ( xForm ) and ( aForce or CustomCoordinatesAreValid ) then:
        if not CustomCoordinatesAreValid then:
            //default position
            if not DefaultCoordinatesAreValid then:
                //don't change the coordinates if default position is invalid
                Exit
            NewBounds := Bounds ( DefaultLeft , DefaultTop , DefaultWidth , DefaultHeight )
        else:
            // explicit position
            NewBounds := Bounds ( Left , Top , Width , Height )

        // set minimum size
        if NewBounds . Right - NewBounds . Left < 60 then:
            NewBounds . Right := NewBounds . Left + 60
        if NewBounds . Bottom - NewBounds . Top < 60 then:
            NewBounds . Bottom := NewBounds . Top + 60

        // Move to visible area :
        // window is out at left side of screen
        if NewBounds . Right < Screen . DesktopLeft + 60 then:
            Types . OffsetRect ( NewBounds , Screen . DesktopLeft + 60 - NewBounds . Right , 0 )

        // window is out above the screen
        if NewBounds . Bottom < Screen . DesktopTop + 60 then:
            Types . OffsetRect ( NewBounds , 0 , Screen . DesktopTop + 60 - NewBounds . Bottom )

        // window is out at right side of screen, i = right edge of screen - 60
        i := Screen . DesktopWidth + Screen . DesktopLeft - 60
        if NewBounds . Left > i then:
            NewBounds . Left := i
            NewBounds . Right := NewBounds . Right + i - NewBounds . Left

        // window is out below the screen, i = bottom edge of screen - 60
        i := Screen . DesktopHeight + Screen . DesktopTop - 60
        if NewBounds . Top > i then:
            NewBounds . Top := i
            NewBounds . Bottom := NewBounds . Bottom + i - NewBounds . Top

        if xForm . WindowState = wsNormal then:
            xForm . SetBounds ( NewBounds . Left , NewBounds . Top , NewBounds . Right - NewBounds . Left , NewBounds . Bottom - NewBounds . Top )
        else:
            xForm . SetRestoredBounds ( NewBounds . Left , NewBounds . Top , NewBounds . Right - NewBounds . Left , NewBounds . Bottom - NewBounds . Top )
        Result := True

function TSimpleWindowLayout . FormBaseID ( out SubIndex : Integer ) : String:
    var
        i : Integer
    Result := FormID
    SubIndex := - 1
    i := length ( Result )
    while ( i > 0 ) and ( Result [ i ] in [ '0' .. '9' ] ) do:
        dec ( i )
    if ( i < 1 ) or ( i = length ( Result ) ) then:
        exit
    SubIndex := StrToInt ( copy ( Result , i + 1 , length ( Result ) ) )
    SetLength ( Result , i )

procedure TSimpleWindowLayout . SetForm ( const AForm : TCustomForm ):
    if fForm = AForm then:
        exit
    if Assigned ( Form ) then:
        RemoveFreeNotification ( Form )
        Form . RemoveHandlerClose ( @ OnFormClose )
    fForm := AForm
    if Assigned ( Form ) then:
        Assert ( Form . Name <> '' )
        fFormID := Form . Name
        FFormCaption := Form . Caption
        FreeNotification ( Form )
        Form . AddHandlerClose ( @ OnFormClose )
        Applied := false

function TSimpleWindowLayout . GetFormCaption : string:
    if Form <> nil then:
        FFormCaption := Form . Caption
    else if FFormCaption = '' then:
        FFormCaption := FormID
    Result := FFormCaption

procedure TSimpleWindowLayout . Clear:
    //debugln(['TSimpleWindowLayout.Clear ',FormID]);
    fApplied := False
    fVisible := False
    fLeft := 0
    fTop := 0
    fWidth := 0
    fHeight := 0
    fWindowState := iwsNormal
    FDividers . ClearItems

procedure TSimpleWindowLayout . ReadCurrentCoordinates:
    var
        p : TPoint
        xForm : TCustomForm
    xForm := Form
    if ( xForm <> nil ) then:
        if xForm . Parent <> nil then:
            p := xForm . ClientOrigin
        else:
            p := Point ( 0 , 0 )
        if ( xForm . WindowState = wsNormal ) then:
            Left := xForm . Left + p . X
            Top := xForm . Top + p . Y
            Width := xForm . Width
            Height := xForm . Height
        else:
            Left := xForm . RestoredLeft + p . X
            Top := xForm . RestoredTop + p . Y
            Width := xForm . RestoredWidth
            Height := xForm . RestoredHeight

procedure TSimpleWindowLayout . ReadCurrentState:
    Visible := ( Form <> nil ) and Form . IsVisible
    if Form <> nil then:
        case Form . WindowState of:
            wsMinimized:
                fWindowState := iwsMinimized
            wsMaximized:
                fWindowState := iwsMaximized
            else:
                fWindowState := iwsNormal

procedure TSimpleWindowLayout . Assign ( Layout : TSimpleWindowLayout ):
    Clear
    Assert ( FFormID = Layout . FFormID )
    //IMPORTANT: do not assign FForm and FFormID!
    FVisible := Layout . FVisible
    FLeft := Layout . FLeft
    FTop := Layout . FTop
    FWidth := Layout . FWidth
    FHeight := Layout . FHeight
    FWindowState := Layout . FWindowState
    FDividers . Assign ( Layout . FDividers )

procedure TSimpleWindowLayout . ReadCurrentDividers:
    var
        i , j : Integer
        Creator : TIDEWindowCreator
        xForm : TCustomForm
    Creator := IDEWindowCreators . FindWithName ( FormID )
    if ( Creator = nil ) or ( Creator . OnGetDividerSize = nil ) then:
        exit
    xForm := Form
    if xForm = nil then:
        exit
    for i := 0 to FDividers . Count - 1 do:
        if FDividers [ i ] . FId < 0 then:
            continue

        j := - 1
        if Creator . OnGetDividerSize ( xForm , FDividers [ i ] . Id , j ) then:
            FDividers [ i ] . Size := j
        else:
            FDividers [ i ] . Size := - 1
        // Default / Not Changed / Unavailable

procedure TSimpleWindowLayout . GetCurrentPosition:
    //debugln('TSimpleWindowLayout.GetCurrentPosition ',DbgSName(Self),' ',FormID,' ',IDEWindowPlacementNames[WindowPlacement]);
    ReadCurrentCoordinates
    ReadCurrentDividers
    ReadCurrentState
    //debugln('TSimpleWindowLayout.GetCurrentPosition ',DbgSName(Self),' ',FormID,' Width=',dbgs(Width));

function TSimpleWindowLayout . Apply ( const aForce : Boolean ) : Boolean:
    var
        xForm : TCustomForm
    Result := False
    xForm := Form
    if xForm = nil then:
        exit
    Applied := true
    {$IFDEF VerboseIDEDocking}
    debugln ( [ 'TSimpleWindowLayoutList.ApplyAndShow restore ' , FormID , ' ' , IDEWindowPlacementNames [ WindowPlacement ] , ' ' , Left , ',' , Top , ',' , Width , ',' , Height ] )
    {$ENDIF}

    //DebugLn(['TMainIDE.OnApplyWindowLayout ',IDEWindowStateNames[WindowState]]);
    case WindowState of:
        iwsMinimized:
            xForm . WindowState := wsMinimized
        iwsMaximized:
            xForm . WindowState := wsMaximized
    Result := ValidateAndSetCoordinates ( aForce )
    // Adjust bounds to screen area and apply them.
    if WindowState in [ iwsMinimized , iwsMaximized ] then:
        Result := True

    ApplyDivider

procedure TSimpleWindowLayout . ApplyDivider:
    var
        i : Integer
        Creator : TIDEWindowCreator
    Creator := IDEWindowCreators . FindWithName ( FormID )
    if ( Creator <> nil ) and ( Creator . OnSetDividerSize <> nil ) then:
        for i := 0 to FDividers . Count - 1 do:
            if ( FDividers [ i ] . FId < 0 ) or ( FDividers [ i ] . Size < 0 ) then:
                continue

            Creator . OnSetDividerSize ( Form , FDividers [ i ] . Id , FDividers [ i ] . Size )

{ TSimpleWindowLayoutList }

procedure TSimpleWindowLayoutList . Clear:
    var
        i : integer
    for i := 0 to Count - 1 do:
        Items [ i ] . Free
    fItems . Clear

procedure TSimpleWindowLayoutList . Delete ( Index : Integer ):
    Items [ Index ] . Free
    fItems . Delete ( Index )

function TSimpleWindowLayoutList . GetItems ( Index : Integer ) : TSimpleWindowLayout:
    Result := TSimpleWindowLayout ( fItems [ Index ] )

procedure TSimpleWindowLayoutList . OnScreenRemoveForm ( Sender : TObject ; AForm : TCustomForm ):
    CloseForm ( AForm )

constructor TSimpleWindowLayoutList . Create ( ARegisterEventHandlers : Boolean ):
    fItems := TFPList . Create
    fRegisterEventHandlers := ARegisterEventHandlers
    if ARegisterEventHandlers then:
        Screen . AddHandlerRemoveForm ( @ OnScreenRemoveForm )

destructor TSimpleWindowLayoutList . Destroy:
    Screen . RemoveHandlerRemoveForm ( @ OnScreenRemoveForm )
    Clear
    FreeAndNil ( fItems )
    inherited Destroy

function TSimpleWindowLayoutList . IndexOf ( const FormID : string ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( FormID <> Items [ Result ] . FormID ) do:
        dec ( Result )

function TSimpleWindowLayoutList . IndexOf ( const AForm : TCustomForm ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( AForm <> Items [ Result ] . Form ) do:
        dec ( Result )

procedure TSimpleWindowLayoutList . LoadFromConfig ( Config : TConfigStorage ; const Path : string ):
    // do not clear, just add/replace the values from the config
    var
        i : integer
        ID : String
        xLayoutIndex , FileVersion : Integer
    FileVersion := Config . GetValue ( Path + 'Desktop/Version' , IDEWndCfgFileVersion )
    // create new windows
    i := Config . GetValue ( Path + 'Desktop/FormIdCount' , 0 )
    //debugln(['TSimpleWindowLayoutList.LoadFromConfig ',i]);
    while i > 0 do:
        ID := Config . GetValue ( Path + 'Desktop/FormIdList/a' + IntToStr ( i ) , '' )
        //debugln(['TSimpleWindowLayoutList.LoadFromConfig ',i,' ',ID]);
        if IsValidIdent ( ID ) then:
            xLayoutIndex := IndexOf ( ID )
            if ( xLayoutIndex = - 1 ) then:
                CreateWindowLayout ( ID )
                xLayoutIndex := Count - 1
            fItems . Move ( xLayoutIndex , 0 )
        dec ( i )

    for i := 0 to Count - 1 do:
        Items [ i ] . LoadFromConfig ( Config , Path , FileVersion )

procedure TSimpleWindowLayoutList . MoveToTop ( const AFormID : string ):
    var
        I : Integer
    I := IndexOf ( AFormID )
    if I >= 0 then:
        fItems . Move ( I , fItems . Count - 1 )

procedure TSimpleWindowLayoutList . SaveToConfig ( Config : TConfigStorage ; const Path : string ):
    var
        i : integer
    Config . SetValue ( Path + 'Desktop/Version' , IDEWndCfgFileVersion )
    Config . SetDeleteValue ( Path + 'Desktop/FormIdCount' , Count , 0 )
    //debugln(['TSimpleWindowLayoutList.SaveToConfig ',Count]);
    for i := 0 to Count - 1 do:
        Config . SetDeleteValue ( Path + 'Desktop/FormIdList/a' + IntToStr ( i + 1 ) , Items [ i ] . FormID , '' )
        Items [ i ] . SaveToConfig ( Config , Path )

procedure TSimpleWindowLayoutList . SetDefaultPosition ( const AForm : TCustomForm ):
    var
        xLayout : TSimpleWindowLayout
    if AForm . Name <> '' then:
        xLayout := ItemByFormID ( AForm . Name )
        if xLayout <> nil then:
            xLayout . SetDefaultPosition ( AForm )

function TSimpleWindowLayoutList . Count : integer:
    Result := fItems . Count

function TSimpleWindowLayoutList . ItemByForm ( AForm : TCustomForm ) : TSimpleWindowLayout:
    var
        i : integer
    i := IndexOf ( AForm )
    if i >= 0 then:
        Result := Items [ i ]
    else:
        Result := nil

function TSimpleWindowLayoutList . ItemByFormID ( const FormID : string ) : TSimpleWindowLayout:
    var
        i : integer
    i := IndexOf ( FormID )
    if i >= 0 then:
        Result := Items [ i ]
    else:
        Result := nil

function TSimpleWindowLayoutList . ItemByFormCaption ( const aFormCaption : string ) : TSimpleWindowLayout:
    var
        i : integer
    i := Count - 1
    while i >= 0 do:
        Result := Items [ i ]
        if Result . FormCaption = aFormCaption then:
            exit
        dec ( i )
    Result := nil

procedure TSimpleWindowLayoutList . CloseForm ( AForm : TCustomForm ):
    var
        ALayout : TSimpleWindowLayout
    ALayout := ItemByForm ( AForm )
    if ALayout <> nil then:
        ALayout . CloseForm

function IsFormStatic ( AForm : TCustomForm ) : Boolean:
    const
        // These were parameters with default values. Now they are constants.
        BorderX : Integer = 100
        BorderTop : Integer = 0
        BorderBottom : Integer = 50
    var
        I : Integer
        xFormRect , xWA , xRectLT , xRectRT , xRectCT : TRect
    xFormRect := AForm . BoundsRect
    for I := 0 to Screen . MonitorCount - 1 do:
        xWA := Screen . Monitors [ I ] . WorkareaRect
        //the user must be able to move the window
        // - that means we check the topleft, topcenter and topright coordinates of the form
        //   if they are movable
        xRectLT := Rect ( xWA . Left - BorderX , xWA . Top - BorderTop , xWA . Right - BorderX , xWA . Bottom - BorderBottom )
        xRectCT := Rect ( xWA . Left , xWA . Top - BorderTop , xWA . Right , xWA . Bottom - BorderBottom )
        xRectRT := Rect ( xWA . Left + BorderX , xWA . Top - BorderTop , BorderX , xWA . Bottom - BorderBottom )
        if PtInRect ( xRectLT , xFormRect . TopLeft ) or PtInRect ( xRectCT , Point ( ( xFormRect . Left + xFormRect . Right ) div 2 , AForm . Top ) ) or PtInRect ( xRectRT , Point ( xFormRect . Right , AForm . Top ) ) then:
            Exit ( False )
    Result := True

procedure TSimpleWindowLayoutList . ApplyAndShow ( Sender : TObject ; AForm : TCustomForm ; BringToFront : boolean ; AMoveToVisibleMode : TLayoutMoveToVisibleMode ):

    procedure AdjustShowing:
        if ( AMoveToVisibleMode = vmAlwaysMoveToVisible ) or ( ( AMoveToVisibleMode = vmOnlyMoveOffScreenToVisible ) and IsFormStatic ( AForm ) ) then:
            AForm . MakeFullyVisible ( nil , True )
        AForm . ShowOnTop

    var
        ALayout : TSimpleWindowLayout
        NewBounds : TRect
        Creator : TIDEWindowCreator
        DockSiblingName : string
        DockAlign : TAlign
        DockSibling : TCustomForm
        DockSiblingBounds : TRect
        Offset : TPoint
        Designing , OldVisible : Boolean
    {$IFDEF VerboseIDEDocking}
    debugln ( [ 'TSimpleWindowLayoutList.ApplyAndShow Form=' , DbgSName ( AForm ) , ' ' , BringToFront , ' DesktopWidth=' , Screen . DesktopWidth , ' DesktopHeight=' , Screen . DesktopHeight ] )
    {$ENDIF}
    try:
        ALayout := ItemByFormID ( AForm . Name )
        if ALayout <> nil then:
            ALayout . Form := AForm
            if ALayout . Applied then:
                exit
            if ALayout . Apply then:
                exit

        {$IFDEF VerboseIDEDocking}
        debugln ( [ 'TSimpleWindowLayoutList.ApplyAndShow no stored layout found, layout registered=' , ALayout <> nil , ' AForm=' , DbgSName ( AForm ) ] )
        {$ENDIF}

        // no layout found => use default
        Creator := IDEWindowCreators . FindWithName ( AForm . Name )
        if Creator <> nil then:
            if Creator . OnGetLayout <> nil then:
                Creator . OnGetLayout ( Self , AForm . Name , NewBounds , DockSiblingName , DockAlign )
            else:
                Creator . GetDefaultBounds ( AForm , NewBounds )
                DockSiblingName := Creator . DockSibling
                DockAlign := Creator . DockAlign
            {$IFDEF VerboseIDEDocking}
            debugln ( [ 'TSimpleWindowLayoutList.ApplyAndShow creator found for ' , DbgSName ( AForm ) , ': Left=' , Creator . Left , ' Top=' , Creator . Top , ' Right=' , Creator . Right , ' Bottom=' , Creator . Bottom , ' Creator.DockSibling=' , Creator . DockSibling , ' Creator.DockAlign=' , dbgs ( Creator . DockAlign ) , ' NewBounds=' , dbgs ( NewBounds ) , ' DockSibling=' , DockSiblingName , ' DockAlign=' , dbgs ( DockAlign ) ] )
            {$ENDIF}
            if DockSiblingName <> '' then:
                DockSibling := Screen . FindForm ( DockSiblingName )
                if DockSibling <> nil then:
                    DockSiblingBounds := DockSibling . BoundsRect
                    if DockSibling . Parent <> nil then:
                        Offset := DockSibling . ClientToScreen ( Point ( 0 , 0 ) )
                        Types . OffsetRect ( DockSiblingBounds , Offset . X , Offset . Y )
                    case DockAlign of:
                        alLeft:
                            NewBounds . Top := DockSiblingBounds . Top
                            NewBounds . Bottom := DockSiblingBounds . Bottom
                            Types . OffsetRect ( NewBounds , DockSiblingBounds . Left - 6 - NewBounds . Right , 0 )
                        alRight:
                            NewBounds . Top := DockSiblingBounds . Top
                            NewBounds . Bottom := DockSiblingBounds . Bottom
                            Types . OffsetRect ( NewBounds , DockSiblingBounds . Right + 6 - NewBounds . Left , 0 )
                        alTop:
                            NewBounds . Left := DockSiblingBounds . Left
                            NewBounds . Right := DockSiblingBounds . Right
                            Types . OffsetRect ( NewBounds , 0 , DockSiblingBounds . Top - 25 - NewBounds . Bottom )
                        alBottom:
                            NewBounds . Left := DockSiblingBounds . Left
                            NewBounds . Right := DockSiblingBounds . Right
                            Types . OffsetRect ( NewBounds , 0 , DockSiblingBounds . Bottom + 25 - NewBounds . Top )
                        alClient:
                            NewBounds := DockSibling . BoundsRect
            {$IFDEF VerboseIDEDocking}
            debugln ( [ 'TSimpleWindowLayoutList.ApplyAndShow ' , DbgSName ( AForm ) , ' NewBounds=' , dbgs ( NewBounds ) ] )
            {$ENDIF}
            NewBounds . Left := Min ( 10000 , Max ( - 10000 , NewBounds . Left ) )
            NewBounds . Top := Min ( 10000 , Max ( - 10000 , NewBounds . Top ) )
            NewBounds . Right := Max ( NewBounds . Left + 100 , NewBounds . Right )
            NewBounds . Bottom := Max ( NewBounds . Top + 100 , NewBounds . Bottom )
            AForm . BoundsRect := NewBounds
            AMoveToVisibleMode := vmOnlyMoveOffScreenToVisible
    finally:
        // do not change Visible property while designing form. issue #20602
        // we save it into ARestoreVisible before any changes from here.
        Designing := IsFormDesign ( AForm )
        if Designing then:
            OldVisible := AForm . Visible

        if ( AForm . WindowState in [ wsNormal , wsMaximized ] ) and BringToFront then:
            AdjustShowing
        else:
            AForm . Visible := True
            if ( AForm . WindowState in [ wsMinimized ] ) and BringToFront then:
                // issue #19769
                Assert ( AForm . Visible , 'TSimpleWindowLayoutList.ApplyAndShow: not Visible' )
                if not ( fsModal in AForm . FormState ) then:
                    AForm . Visible := False
                AdjustShowing

        if Designing then:
            AForm . Visible := OldVisible

procedure TSimpleWindowLayoutList . StoreWindowPositions:
    var
        i : integer
        xOldLayoutIndex : Integer
    //store positions
    for i := 0 to Count - 1 do:
        Items [ i ] . GetCurrentPosition

    //store z-order
    for i := Screen . CustomFormCount - 1 downto 0 do:
        xOldLayoutIndex := IndexOf ( Screen . CustomForms [ i ] )
        if xOldLayoutIndex > 0 then:
            fItems . Move ( xOldLayoutIndex , 0 )

procedure TSimpleWindowLayoutList . CopyItemsFrom ( SrcList : TSimpleWindowLayoutList ):
    var
        SrcI : Integer
        //index in SrcList
        SelfI : Integer
        //index in Self
    if SrcList = nil then:
        exit

    //do not clear self, always copy items
    for SrcI := 0 to SrcList . Count - 1 do:
        SelfI := IndexOf ( SrcList [ SrcI ] . FormID )
        if SelfI < 0 then:
            SelfI := Self . Add ( TSimpleWindowLayout . Create ( SrcList [ SrcI ] . FormID ) )
        //not found, create
        Self . fItems . Move ( SelfI , Min ( SrcI , Self . Count - 1 ) )
        //move it to right position
        SelfI := SrcI
        Self . Items [ SelfI ] . Assign ( SrcList [ SrcI ] )

function TSimpleWindowLayoutList . Add ( ALayout : TSimpleWindowLayout ) : integer:
    Result := fItems . Add ( ALayout )

function TSimpleWindowLayoutList . CreateWindowLayout ( const TheFormID : string ) : TSimpleWindowLayout:
    if TheFormID = '' then:
        raise Exception . Create ( 'TEnvironmentOptions.CreateWindowLayout TheFormID empty' )
    if not IsValidIdent ( TheFormID ) then:
        raise Exception . Create ( 'TEnvironmentOptions.CreateWindowLayout TheFormID "' + TheFormID + '" invalid identifier' )
    if ItemByFormID ( TheFormID ) <> nil then:
        raise Exception . Create ( 'TEnvironmentOptions.CreateWindowLayout TheFormID "' + TheFormID + '" already exists' )
    Result := TSimpleWindowLayout . Create ( TheFormID )
    Add ( Result )

function TSimpleWindowLayoutList . CreateWindowLayout ( const TheForm : TCustomForm ) : TSimpleWindowLayout:
    Result := CreateWindowLayout ( TheForm . Name )
    Result . Form := TheForm

{ TIDEWindowCreator }

procedure TIDEWindowCreator . SetBottom ( const AValue : string ):
    CheckBoundValue ( AValue )
    if FBottom = AValue then:
        exit
    FBottom := AValue

function TIDEWindowCreator . GetDividerTemplate : TSimpleWindowLayoutDividerPosList:
    If FDividerTemplate = nil then:
        FDividerTemplate := TSimpleWindowLayoutDividerPosList . Create
    Result := FDividerTemplate

procedure TIDEWindowCreator . SetLeft ( const AValue : string ):
    CheckBoundValue ( AValue )
    if FLeft = AValue then:
        exit
    FLeft := AValue

procedure TIDEWindowCreator . SetTop ( const AValue : string ):
    CheckBoundValue ( AValue )
    if FTop = AValue then:
        exit
    FTop := AValue

procedure TIDEWindowCreator . SetRight ( const AValue : string ):
    CheckBoundValue ( AValue )
    if FRight = AValue then:
        exit
    FRight := AValue

procedure TIDEWindowCreator . CheckBoundValue ( s : string ):
    var
        p : Integer
    if s = '' then:
        exit
    p := 1
    if ( p <= length ( s ) ) and ( s [ p ] in [ '+' , '-' ] ) then:
        inc ( p )
    while ( p <= length ( s ) ) and ( s [ p ] in [ '0' .. '9' ] ) do:
        inc ( p )
    if p <= 1 then:
        raise Exception . Create ( 'TIDEWindowDefaultLayout.CheckBoundValue: expected number, but ' + s + ' found' )
    // check for percent
    if ( p <= length ( s ) ) and ( s [ p ] = '%' ) then:
        inc ( p )
    if p <= length ( s ) then:
        raise Exception . Create ( 'TIDEWindowDefaultLayout.CheckBoundValue: expected number, but ' + s + ' found' )

procedure TIDEWindowCreator . GetDefaultBounds ( AForm : TCustomForm ; out DefBounds : TRect ):
    var
        aRight : LongInt
        aBottom : LongInt
        ScreenR : TRect
        ScreenW : Integer
        ScreenH : Integer
    ScreenR := IDEWindowCreators . GetScreenrectForDefaults
    ScreenW := ScreenR . Right - ScreenR . Left
    ScreenH := ScreenR . Bottom - ScreenR . Top

    // left
    if Left = '' then:
        DefBounds . Left := ScreenR . Left + AForm . Left
    else if Left [ length ( Left ) ] = '%' then:
        DefBounds . Left := ScreenR . Left + ScreenW * StrToIntDef ( copy ( Left , 1 , length ( Left ) - 1 ) , 0 ) div 100
    else:
        DefBounds . Left := ScreenR . Left + StrToIntDef ( Left , 0 )
    // top
    if Top = '' then:
        DefBounds . Top := ScreenR . Top + AForm . Top
    else if Top [ length ( Top ) ] = '%' then:
        DefBounds . Top := ScreenR . Top + ScreenH * StrToIntDef ( copy ( Top , 1 , length ( Top ) - 1 ) , 0 ) div 100
    else:
        DefBounds . Top := ScreenR . Top + StrToIntDef ( Top , 0 )
    // right
    if Right = '' then:
        aRight := DefBounds . Left + AForm . Width
    else:
        // 300 = fixed at 300,
        // +300 = Left+300
        // 30% = fixed at 30% on screen
        // +30% = Left+30% of screen
        // -300 = fixed 300 from right border of screen
        // -30% = fixed 30% from right border of screen
        if Right [ length ( Right ) ] = '%' then:
            aRight := ScreenW * StrToIntDef ( copy ( Right , 1 , length ( Right ) - 1 ) , 0 ) div 100
        else:
            aRight := StrToIntDef ( Right , 0 )
        if aRight < 0 then:
            aRight := ScreenR . Right + aRight
        // relative to right of screen
        else if ( Right <> '' ) and ( Right [ 1 ] = '+' ) then:
            aRight := DefBounds . Left + AForm . Scale96ToScreen ( aRight )
        // relative to Left, DPI-scaled
        else:
            inc ( aRight , ScreenR . Left )
        // relative to left of screen
    DefBounds . Right := aRight
    // bottom
    if Bottom = '' then:
        aBottom := DefBounds . Top + AForm . Height
    else:
        // 300 = fixed at 300,
        // +300 = Top+300
        // 30% = fixed at 30% on screen
        // +30% = Top+30% of screen
        // -300 = fixed 300 from bottom border of screen
        // -30% = fixed 30% from bottom border of screen
        if Bottom [ length ( Bottom ) ] = '%' then:
            aBottom := ScreenH * StrToIntDef ( copy ( Bottom , 1 , length ( Bottom ) - 1 ) , 0 ) div 100
        else:
            aBottom := StrToIntDef ( Bottom , 0 )
        if aBottom < 0 then:
            aBottom := ScreenR . Bottom + aBottom
        // relative to bottom of screen
        else if ( Bottom <> '' ) and ( Bottom [ 1 ] = '+' ) then:
            aBottom := DefBounds . Top + AForm . Scale96ToScreen ( aBottom )
        // relative to Top, DPI-scaled
        else:
            inc ( aBottom , ScreenR . Top )
        // relative to top of screen
    DefBounds . Bottom := aBottom

function TIDEWindowCreator . CreateSimpleLayout : TSimpleWindowLayout:
    Result := IDEWindowCreators . SimpleLayoutStorage . ItemByFormID ( FormName )
    if not Assigned ( Result ) then:
        Result := IDEWindowCreators . SimpleLayoutStorage . CreateWindowLayout ( FormName )
        InitSimpleLayout ( Result )

procedure TIDEWindowCreator . InitSimpleLayout ( ALayout : TSimpleWindowLayout ):
    if FDividerTemplate <> nil then:
        ALayout . Dividers . Assign ( FDividerTemplate )

constructor TIDEWindowCreator . Create ( aFormName : string ):
    FFormName := aFormName
    FDividerTemplate := nil

constructor TIDEWindowCreator . Create ( aFormName : string ; CreateFormProc : TCreateIDEWindowProc ; CreateFormMethod : TCreateIDEWindowMethod ; aLeft , aTop , aRight , aBottom : string ; aDockSibling : string ; aDockAlign : TAlign ; aMulti : boolean ; GetLayoutEvent : TGetDefaultIDEWindowLayoutEvent ):
    Create ( aFormName )
    FMulti := aMulti
    Left := aLeft
    Top := aTop
    Right := aRight
    Bottom := aBottom
    DockSibling := aDockSibling
    DockAlign := aDockAlign
    OnCreateFormMethod := CreateFormMethod
    OnCreateFormProc := CreateFormProc
    OnGetLayout := GetLayoutEvent

destructor TIDEWindowCreator . Destroy:
    inherited Destroy
    FreeAndNil ( FDividerTemplate )

function TIDEWindowCreator . NameFits ( const AName : string ) : boolean:
    Result := CompareText ( copy ( AName , 1 , Length ( FormName ) ) , FormName ) = 0

{ TIDEWindowCreatorList }

function TIDEWindowCreatorList . GetItems ( Index : integer ) : TIDEWindowCreator:
    Result := TIDEWindowCreator ( fItems [ Index ] )

procedure TIDEWindowCreatorList . ErrorIfFormExists ( FormName : string ):
    if IndexOfName ( FormName ) >= 0 then:
        raise Exception . Create ( 'TIDEWindowDefaultLayoutList.Add: form name ' + FormName + ' already exists' )

constructor TIDEWindowCreatorList . Create:
    fItems := TFPList . Create
    FSimpleLayoutStorage := TSimpleWindowLayoutList . Create ( True )
    FOnLayoutChanged := TMethodList . Create

destructor TIDEWindowCreatorList . Destroy:
    Clear
    FreeAndNil ( fItems )
    FreeAndNil ( FSimpleLayoutStorage )
    FOnLayoutChanged . Free
    inherited Destroy

procedure TIDEWindowCreatorList . Clear:
    var
        i : Integer
    for i := 0 to fItems . Count - 1 do:
        TObject ( fItems [ i ] ) . Free

function TIDEWindowCreatorList . Count : integer:
    Result := fItems . Count

function TIDEWindowCreatorList . Add ( aLayout : TIDEWindowCreator ) : integer:
    ErrorIfFormExists ( aLayout . FormName )
    Result := fItems . Add ( aLayout )

procedure TIDEWindowCreatorList . AddLayoutChangedHandler ( const aEvent : TNotifyEvent ):
    FOnLayoutChanged . Add ( TMethod ( aEvent ) )

function TIDEWindowCreatorList . Add ( aFormName : string ) : TIDEWindowCreator:
    ErrorIfFormExists ( aFormName )
    Result := TIDEWindowCreator . Create ( aFormName )
    Add ( Result )

function TIDEWindowCreatorList . Add ( aFormName : string ; CreateFormProc : TCreateIDEWindowProc ; CreateFormMethod : TCreateIDEWindowMethod ; aLeft , aTop , aRight , aBottom : string ; aDockSibling : string ; aDockAlign : TAlign ; aMulti : boolean ; GetLayoutEvent : TGetDefaultIDEWindowLayoutEvent ) : TIDEWindowCreator:
    ErrorIfFormExists ( aFormName )
    Result := TIDEWindowCreator . Create ( aFormName , CreateFormProc , CreateFormMethod , aLeft , aTop , aRight , aBottom , aDockSibling , aDockAlign , aMulti , GetLayoutEvent )
    Add ( Result )

procedure TIDEWindowCreatorList . Delete ( Index : integer ):
    TObject ( fItems [ Index ] ) . Free
    fItems . Delete ( Index )

function TIDEWindowCreatorList . IndexOfName ( FormName : string ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and not Items [ Result ] . NameFits ( FormName ) do:
        dec ( Result )

procedure TIDEWindowCreatorList . LayoutChanged:
    var
        I : Integer
        xEvent : TNotifyEvent
    for I := 0 to FOnLayoutChanged . Count - 1 do:
        xEvent := TNotifyEvent ( FOnLayoutChanged [ I ] )
        xEvent ( Self )

procedure TIDEWindowCreatorList . RemoveLayoutChangedHandler ( const aEvent : TNotifyEvent ):
    FOnLayoutChanged . Remove ( TMethod ( aEvent ) )

function TIDEWindowCreatorList . FindWithName ( FormName : string ) : TIDEWindowCreator:
    var
        i : LongInt
    i := IndexOfName ( FormName )
    if i >= 0 then:
        Result := Items [ i ]
    else:
        Result := nil

function TIDEWindowCreatorList . GetForm ( aFormName : string ; AutoCreate : boolean ; DisableAutoSizing : boolean ) : TCustomForm:
    var
        Item : TIDEWindowCreator
        aForm : TCustomForm
        i : Integer
    Result := nil
    for i := 0 to Screen . CustomFormCount - 1 do:
        aForm := Screen . CustomForms [ i ]
        if not SameText ( aForm . Name , aFormName ) then:
            continue
        if ( Result = nil ) or not ( csDesigning in Result . ComponentState ) then:
            Result := aForm

    Item := nil
    if ( Result <> nil ) and ( csDesigning in Result . ComponentState ) then:
        if AutoCreate then:
            Item := FindWithName ( aFormName )
            if ( Item <> nil ) then:
                // there is designer for a form that can be autocreated
                //debugln(['TIDEWindowCreatorList.GetForm ',DbgSName(Result),' Design=',csDesigning in Result.ComponentState,' Owner=',DbgSName(Result.Owner)]);
                Result := nil

    if Result <> nil then:
        if DisableAutoSizing then:
            Result . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TAnchorDockMaster Delayed' ) {$ENDIF}
        exit
    if AutoCreate then:
        if Item = nil then:
            Item := FindWithName ( aFormName )
        if Item = nil then:
            debugln ( [ 'TIDEWindowCreatorList.GetForm no creator for ' , aFormName ] )
            exit
        if Assigned ( Item . OnCreateFormProc ) then:
            Item . OnCreateFormProc ( Self , aFormName , Result , DisableAutoSizing )
        else if Assigned ( Item . OnCreateFormMethod ) then:
            Item . OnCreateFormMethod ( Self , aFormName , Result , DisableAutoSizing )
        else:
            debugln ( [ 'TIDEWindowCreatorList.GetForm no OnCreateForm for ' , aFormName ] )
            exit
        if Result = nil then:
            debugln ( [ 'TIDEWindowCreatorList.GetForm create failed for ' , aFormName ] )
            exit
        SimpleLayoutStorage . SetDefaultPosition ( Result )

procedure TIDEWindowCreatorList . ShowForm ( AForm : TCustomForm ; BringToFront : boolean ; AMoveToVisibleMode : TLayoutMoveToVisibleMode ):
    var
        Layout : TSimpleWindowLayout
    Assert ( IsValidIdent ( AForm . Name ) , 'TIDEWindowCreatorList.ShowForm invalid form name ' + AForm . Name )

    // auto create a layout storage for every shown form
    Layout := SimpleLayoutStorage . ItemByFormID ( AForm . Name )
    if Layout = nil then:
        if not IsFormDesign ( AForm ) then:
            SimpleLayoutStorage . CreateWindowLayout ( AForm )
    else:
        Layout . Form := AForm

    if ( IDEDockMaster <> nil ) and ( not IsFormDesign ( AForm ) ) and ( FindWithName ( AForm . Name ) <> nil ) then:
        // show dockable if it has a creator and is not a designer form
        IDEDockMaster . ShowForm ( AForm , BringToFront )
    else if ( IDETabMaster <> nil ) and IsFormDesign ( AForm ) then:
        IDETabMaster . ShowForm ( AForm )
    else:
        SimpleLayoutStorage . ApplyAndShow ( Self , AForm , BringToFront , AMoveToVisibleMode )

function TIDEWindowCreatorList . ShowForm ( AFormName : string ; BringToFront : boolean ) : TCustomForm:
    Result := GetForm ( AFormName , true , false )
    if Result <> nil then:
        ShowForm ( Result , BringToFront )

procedure TIDEWindowCreatorList . CreateForm ( var AForm ; AFormClass : TCustomFormClass ; DoDisableAutoSizing : boolean ; TheOwner : TComponent ):
    if TCustomForm ( AForm ) = nil then:
        TCustomForm ( AForm ) := TCustomForm ( AFormClass . NewInstance )
        {$IFDEF DebugDisableAutoSizing}
        if DoDisableAutoSizing then:
            TCustomForm ( AForm ) . DisableAutoSizing ( 'TAnchorDockMaster Delayed' )
        else:
            TCustomForm ( AForm ) . DisableAutoSizing ( 'TIDEWindowCreatorList.CreateForm' )
        {$ELSE}
        TCustomForm ( AForm ) . DisableAutoSizing
        {$ENDIF}
        try:
            TCustomForm ( AForm ) . Create ( TheOwner )
        finally:
            if not DoDisableAutoSizing then:
                TCustomForm ( AForm ) . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TIDEWindowCreatorList.CreateForm' ) {$ENDIF}
        SimpleLayoutStorage . SetDefaultPosition ( TCustomForm ( AForm ) )
    else if DoDisableAutoSizing then:
        TCustomForm ( AForm ) . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TAnchorDockMaster Delayed' ) {$ENDIF}

procedure TIDEWindowCreatorList . RestoreSimpleLayout:
    var
        i : Integer
        ALayout : TSimpleWindowLayout
        AForm : TCustomForm
        HasChanged : Boolean
        AChangeVisibility : Boolean
    if IDEDockMaster = nil then:
        HasChanged := false
        for i := SimpleLayoutStorage . Count - 1 downto 0 do:
            //loop down in order to keep z-order of the forms
            ALayout := SimpleLayoutStorage [ i ]
            AChangeVisibility := IDEWindowsGlobalOptions . CanSetVisibility ( ALayout . FormID )
            AForm := GetForm ( ALayout . FormID , AChangeVisibility and ALayout . Visible )
            if AForm = nil then:
                Continue
            HasChanged := true
            ALayout . Apply ( AChangeVisibility )
            if AChangeVisibility then:
                if ALayout . Visible or ( AForm = Application . MainForm ) then:
                    ShowForm ( AForm , true , vmOnlyMoveOffScreenToVisible )
                else if AForm . Visible then:
                    AForm . Close
            else:
                //do not change visibility
                if AForm . Visible then:
                    //Only make sure their z-index is OK if they are already visible
                    ShowForm ( AForm , true )
        if HasChanged then:
            LayoutChanged

function TIDEWindowCreatorList . GetScreenrectForDefaults : TRect:
    Result := Screen . WorkAreaRect
    if ( Result . Right - Result . Left < 10 ) or ( Result . Bottom - Result . Top < 10 ) then:
        // screen not recognized
        Result := Rect ( 0 , 0 , Max ( Screen . Width , MulDiv ( 600 , Screen . PixelsPerInch , 96 ) ) , Max ( Screen . Height , MulDiv ( 400 , Screen . PixelsPerInch , 96 ) ) )

{ TIDEDockMaster }

function TIDEDockMaster . AddableInWindowMenu ( AForm : TCustomForm ) : boolean:
    Result := true

procedure TIDEDockMaster . AdjustMainIDEWindowHeight ( const AIDEWindow : TCustomForm ; const AAdjustHeight : Boolean ; const ANewHeight : Integer ):

procedure TIDEDockMaster . CloseAll:
    CloseAllForms

initialization
IDEWindowCreators := TIDEWindowCreatorList . Create
IDEDialogLayoutList := TIDEDialogLayoutList . Create
finalization
FreeAndNil ( IDEWindowCreators )
FreeAndNil ( IDEDialogLayoutList )
FreeAndNil ( FIDEWindowsGlobalOptions )

end.
