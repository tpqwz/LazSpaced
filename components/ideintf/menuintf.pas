{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Interface to the IDE menus.
}
unit MenuIntf

{$mode objfpc}
{$H+}

{off $DEFINE VerboseMenuIntf}

interface

// LCL
// LazUtils
// IdeIntf
uses Classes , SysUtils , LCLType , Menus , ImgList , Graphics , LazLoggerBase , LazTracer , LazUtilities , LazMethodList , IDECommands

type
    TIDEMenuItem = class
    TIDEMenuCommand = class
    TIDEMenuSection = class

    TAddMenuItemProc = function ( const NewCaption : string ; const NewEnabled : boolean ; const NewOnClick : TNotifyEvent ) : TIDEMenuItem of object

    { TIDEMenuItem
    A menu item in one of the IDE's menus.
    This is only the base class for TIDEMenuSection and TIDEMenuCommand }

    TIDEMenuItem = class ( TIDESpecialCommand ):
        private
        FBitmap : TBitmap
        FMenuItem : TMenuItem
        FMenuItemClass : TMenuItemClass
        FSection : TIDEMenuSection
        // parent section
        FSectionIndex : Integer
        // index in parent section
        FTag : Integer
        FUserTag : PtrUInt
        FVisible : Boolean
        FVisibleCommandCount : integer
        procedure MenuItemDestroy ( Sender : TObject )
        procedure BitmapChange ( Sender : TObject )
        protected
        procedure RealizeVisible
        procedure SetCommand ( const AValue : TIDECommand ); override;
        procedure MenuItemClick ( Sender : TObject ); virtual;
        function GetBitmap : TBitmap; virtual;
        procedure SetBitmap ( const AValue : TBitmap ); virtual;
        procedure SetCaption ( AValue : string ); override;
        procedure SetEnabled ( const AValue : Boolean ); override;
        procedure SetChecked ( const AValue : Boolean ); override;
        procedure SetHint ( const AValue : String ); override;
        procedure SetImageIndex ( const AValue : Integer ); override;
        procedure SetMenuItem ( const AValue : TMenuItem ); virtual;
        procedure SetSection ( const AValue : TIDEMenuSection ); virtual;
        procedure SetVisible ( const AValue : Boolean ); virtual;
        procedure ClearMenuItems; virtual;
        procedure ShortCutsUpdated ( const aShortCut , aShortCutKey2 : TShortCut ); override;
        public
        constructor Create ( const TheName : string ); override;
        destructor Destroy; override;
        function GetImageList : TCustomImageList; virtual;
        function HasBitmap : Boolean
        // only create and set properties, does not add to Section.MenuItem
        procedure CreateMenuItem; virtual;
        procedure CreateNewMenuItem
        function GetPath : string
        function GetRoot : TIDEMenuItem
        function VisibleActive : boolean; virtual;
        function RealVisible : boolean
        // this one and all parent sections are visible
        function GetContainerSection : TIDEMenuSection
        // returns nearest sub menu section
        function GetContainerMenuItem : TMenuItem
        // returns nearest sub menu
        function GetNextSameContainer : TIDEMenuItem
        function GetPrevSameContainer : TIDEMenuItem
        function HasAsParent ( Item : TIDEMenuItem ) : boolean
        procedure WriteDebugReport ( const Prefix : string ; MenuItemDebugReport : boolean ); virtual;
        procedure ConsistencyCheck; virtual;
        public
        property Bitmap : TBitmap read GetBitmap write SetBitmap
        property Section : TIDEMenuSection read FSection write SetSection
        // Note: root section MenuItem=TMenu.Items, setting a non root does not add to Section.MenuItem
        property MenuItem : TMenuItem read FMenuItem write SetMenuItem
        property MenuItemClass : TMenuItemClass read FMenuItemClass write FMenuItemClass
        property SectionIndex : Integer read FSectionIndex
        property Tag : Integer read FTag write FTag
        property UserTag : PtrUInt read FUserTag write FUserTag
        property Visible : Boolean read FVisible write SetVisible
        property VisibleCommandCount : integer read FVisibleCommandCount
        // with grandchildren
    TIDEMenuItemClass = class of TIDEMenuItem

    { TIDEMenuSection
    A TIDEMenuItem with children, either in a sub menu or separated with
    separators.
    If no children are visible, the section will not be visible.
    }

    TIDEMenuSectionState = ( imssClearing )
    TIDEMenuSectionStates = set of TIDEMenuSectionState

    // called before showing. Use this to enable/disable context sensitive items.
    TIDEMenuSectionHandlerType = ( imshtOnShow )

    TIDEMenuSection = class ( TIDEMenuItem ):
        private
        FBottomSeparator : TMenuItem
        FChildrenAsSubMenu : boolean
        FItems : TFPList
        FSectionHandlers : array [ TIDEMenuSectionHandlerType ] of TMethodList
        FStates : TIDEMenuSectionStates
        FSubMenuImages : TCustomImageList
        FTopSeparator : TMenuItem
        procedure OnSeparatorDestroy ( Sender : TObject )
        function GetItems ( Index : Integer ) : TIDEMenuItem
        procedure AddHandler ( HandlerType : TIDEMenuSectionHandlerType ; const AMethod : TMethod ; AsLast : boolean = false )
        procedure RemoveHandler ( HandlerType : TIDEMenuSectionHandlerType ; const AMethod : TMethod )
        protected
        procedure MenuItemClick ( Sender : TObject ); override;
        procedure SetChildrenAsSubMenu ( const AValue : boolean ); virtual;
        procedure SetVisible ( const AValue : Boolean ); override;
        procedure SetSubMenuImages ( const AValue : TCustomImageList ); virtual;
        procedure SetMenuItem ( const AValue : TMenuItem ); override;
        procedure ClearMenuItems; override;
        procedure FreeTopSeparator
        procedure FreeBottomSeparator
        procedure UpdateAllChildrenIndex ( StartIndex : Integer )
        procedure UpdateTopSeparator ( ParentMenuItem : TMenuItem ; var aMenuIndex : integer )
        procedure UpdateBottomSeparator ( ParentMenuItem : TMenuItem ; var aMenuIndex : integer )
        procedure UpdateContainer
        procedure UpdateSubMenus
        procedure UpdateVisibleCommandCount ( Add : integer )
        public
        constructor Create ( const TheName : string ); override;
        destructor Destroy; override;
        procedure Clear
        function Count : Integer
        procedure AddFirst ( AnItem : TIDEMenuItem )
        procedure AddLast ( AnItem : TIDEMenuItem )
        procedure Insert ( Index : Integer ; AnItem : TIDEMenuItem )
        procedure Remove ( AnItem : TIDEMenuItem )
        procedure CreateMenuItem; override;
        function IndexOf ( AnItem : TIDEMenuItem ) : Integer
        function IndexByName ( const AName : string ) : Integer
        function FindByName ( const AName : string ) : TIDEMenuItem
        function CreateUniqueName ( const AName : string ) : string
        function VisibleActive : boolean; override;
        function NeedTopSeparator : boolean
        function NeedBottomSeparator : boolean
        function GetFirstChildSameContainer : TIDEMenuItem
        function GetLastChildSameContainer : TIDEMenuItem
        procedure NotifySubSectionOnShow ( Sender : TObject ; WithChildren : Boolean = true ); virtual;
        procedure RemoveAllHandlersOfObject ( AnObject : TObject )
        procedure AddHandlerOnShow ( const OnShowEvent : TNotifyEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnShow ( const OnShowEvent : TNotifyEvent )
        procedure WriteDebugReport ( const Prefix : string ; MenuItemDebugReport : boolean ); override;
        procedure ConsistencyCheck; override;
        public
        property ChildrenAsSubMenu : boolean read FChildrenAsSubMenu write SetChildrenAsSubMenu default true
        property SubMenuImages : TCustomImageList read FSubMenuImages write SetSubMenuImages
        property Items [ Index : Integer ] : TIDEMenuItem read GetItems
        default
        property TopSeparator : TMenuItem read FTopSeparator
        property BottomSeparator : TMenuItem read FBottomSeparator
        property States : TIDEMenuSectionStates read FStates
    TIDEMenuSectionClass = class of TIDEMenuSection

    { TIDEMenuCommand
    A leaf menu item. No children.
    Hint: The shortcut is defined via the Command property.
  }
    TIDEMenuCommand = class ( TIDEMenuItem ):
        private
        FAutoCheck : boolean
        FDefault : Boolean
        FGroupIndex : Byte
        FRadioItem : Boolean
        FRightJustify : boolean
        FShowAlwaysCheckable : boolean
        protected
        procedure MenuItemClick ( Sender : TObject ); override;
        procedure SetAutoCheck ( const AValue : boolean ); virtual;
        procedure SetDefault ( const AValue : Boolean ); virtual;
        procedure SetGroupIndex ( const AValue : Byte ); virtual;
        procedure SetRadioItem ( const AValue : Boolean ); virtual;
        procedure SetRightJustify ( const AValue : boolean ); virtual;
        procedure SetShowAlwaysCheckable ( const AValue : boolean ); virtual;
        procedure SetMenuItem ( const AValue : TMenuItem ); override;
        public
        constructor Create ( const TheName : string ); override;
        procedure ConsistencyCheck; override;
        property AutoCheck : boolean read FAutoCheck write SetAutoCheck default False
        property Default : Boolean read FDefault write SetDefault default False
        property GroupIndex : Byte read FGroupIndex write SetGroupIndex default 0
        property RadioItem : Boolean read FRadioItem write SetRadioItem
        property RightJustify : boolean read FRightJustify write SetRightJustify
        property ShowAlwaysCheckable : boolean read FShowAlwaysCheckable write SetShowAlwaysCheckable
    TIDEMenuCommandClass = class of TIDEMenuCommand

    { TIDEMenuRoots
    These are the top level menu items of the IDE. }

    TIDEMenuRoots = class ( TPersistent ):
        private
        FItems : TFPList
        // list of TIDEMenuSection
        function GetItems ( Index : integer ) : TIDEMenuSection
        public
        constructor Create
        destructor Destroy; override;
        procedure RegisterMenuRoot ( Section : TIDEMenuSection )
        procedure UnregisterMenuRoot ( Section : TIDEMenuSection )
        function Count : Integer
        procedure Clear
        procedure Delete ( Index : Integer )
        function IndexByName ( const Name : string ) : Integer
        function FindByName ( const Name : string ) : TIDEMenuSection
        function CreateUniqueName ( const Name : string ) : string
        function FindByPath ( const Path : string ; ErrorOnNotFound : boolean ) : TIDEMenuItem
        public
        property Items [ Index : integer ] : TIDEMenuSection read GetItems
        default

var
    IDEMenuRoots : TIDEMenuRoots = nil
    // created by the IDE

    // IDE MainMenu
    mnuMain : TIDEMenuSection = nil

    // file menu
    mnuFile : TIDEMenuSection
    itmFileNew : TIDEMenuSection
    itmFileOpenSave : TIDEMenuSection
    itmFileRecentOpen : TIDEMenuSection
    itmFileDirectories : TIDEMenuSection
    itmFileIDEStart : TIDEMenuSection

    // edit menu
    mnuEdit : TIDEMenuSection
    itmEditReUndo : TIDEMenuSection
    itmEditClipboard : TIDEMenuSection
    itmEditSelect : TIDEMenuSection
    itmEditBlockActions : TIDEMenuSection
    itmEditInsertions : TIDEMenuSection

    // search menu
    mnuSearch : TIDEMenuSection
    itmSearchFindReplace : TIDEMenuSection
    itmJumpings : TIDEMenuSection
    itmJumpToSection : TIDEMenuSection
    itmBookmarks : TIDEMenuSection
    itmCodeToolSearches : TIDEMenuSection

    // view menu
    mnuView : TIDEMenuSection
    itmViewMainWindows : TIDEMenuSection
    itmViewDesignerWindows : TIDEMenuSection
    itmViewSecondaryWindows : TIDEMenuSection
    itmViewDebugWindowsMenu : TIDEMenuSection
    itmViewDebugWindows : TIDEMenuSection
    itmViewDebugConsoleWindows : TIDEMenuSection
    itmViewIDEInternalsWindows : TIDEMenuSection

    // source menu
    mnuSource : TIDEMenuSection
    itmSourceBlockActions : TIDEMenuSection
    itmSourceCodeToolChecks : TIDEMenuSection
    itmSourceRefactor : TIDEMenuSection
    itmRefactorCodeTools : TIDEMenuSection
    itmRefactorAdvanced : TIDEMenuSection
    itmRefactorTools : TIDEMenuSection
    itmSourceInsertions : TIDEMenuSection
    itmSourceInsertCVSKeyWord : TIDEMenuSection
    itmSourceInsertGeneral : TIDEMenuSection
    itmSourceTools : TIDEMenuSection

    // project menu
    mnuProject : TIDEMenuSection
    itmProjectNewSection : TIDEMenuSection
    itmProjectOpenSection : TIDEMenuSection
    itmProjectRecentOpen : TIDEMenuSection
    itmProjectSaveSection : TIDEMenuSection
    itmProjectWindowSection : TIDEMenuSection
    itmProjectAddRemoveSection : TIDEMenuSection

    // run menu
    mnuRun : TIDEMenuSection
    itmRunBuilding : TIDEMenuSection
    itmRunnning : TIDEMenuSection
    itmRunBuildingFile : TIDEMenuSection
    itmRunDebugging : TIDEMenuSection
    itmRunMenuAddBreakpoint : TIDEMenuSection

    // package menu
    mnuPackage : TIDEMenuSection
    itmPkgOpening : TIDEMenuSection
    itmPkgOpenRecent : TIDEMenuSection
    itmPkgUnits : TIDEMenuSection
    itmPkgGraphSection : TIDEMenuSection

    // tools menu
    mnuTools : TIDEMenuSection
    itmOptionsDialogs : TIDEMenuSection
    itmCustomTools : TIDEMenuSection
    itmSecondaryTools : TIDEMenuSection
    itmConversion : TIDEMenuSection
    itmDelphiConversion : TIDEMenuSection
    itmBuildingLazarus : TIDEMenuSection

    // windows menu
    mnuWindow : TIDEMenuSection
    itmWindowManagers : TIDEMenuSection
    itmWindowLists : TIDEMenuSection
    itmCenterWindowLists : TIDEMenuSection
    itmTabLists : TIDEMenuSection
    itmTabListProject : TIDEMenuSection
    itmTabListOther : TIDEMenuSection
    itmTabListPackage : TIDEMenuSection

    // help menu
    mnuHelp : TIDEMenuSection
    itmOnlineHelps : TIDEMenuSection
    itmInfoHelps : TIDEMenuSection
    itmHelpTools : TIDEMenuSection

    // Source Editor's tab: Popupmenu
    SourceTabMenuRoot : TIDEMenuSection = nil
    SrcEditMenuSectionPages : TIDEMenuSection
    SrcEditSubMenuMovePage : TIDEMenuSection
    SrcEditMenuSectionEditors : TIDEMenuSection

    // Source Editor(s): Popupmenu
    SourceEditorMenuRoot : TIDEMenuSection = nil
    // Source Editor: First dynamic section for often used context sensitive stuff
    //                The items are cleared automatically after each popup.
    SrcEditMenuSectionFirstDynamic : TIDEMenuSection
    SrcEditMenuSectionClipboard : TIDEMenuSection
    SrcEditMenuSectionFirstStatic : TIDEMenuSection
    SrcEditSubMenuFind : TIDEMenuSection
    SrcEditMenuSectionFiles : TIDEMenuSection
    SrcEditSubMenuOpenFile : TIDEMenuSection
    // Source Editor: File Specific dynamic section
    //                The items are cleared automatically after each popup.
    SrcEditMenuSectionFileDynamic : TIDEMenuSection
    SrcEditMenuSectionMarks : TIDEMenuSection
    SrcEditSubMenuGotoBookmarks : TIDEMenuSection
    SrcEditSubMenuToggleBookmarks : TIDEMenuSection
    SrcEditMenuSectionDebug : TIDEMenuSection
    SrcEditSubMenuDebug : TIDEMenuSection
    SrcEditSubMenuSource : TIDEMenuSection
    SrcEditSubMenuRefactor : TIDEMenuSection
    SrcEditSubMenuFlags : TIDEMenuSection
    SrcEditSubMenuHighlighter : TIDEMenuSection
    SrcEditSubMenuLineEnding : TIDEMenuSection
    SrcEditSubMenuEncoding : TIDEMenuSection

    // Messages window popupmenu
    MessagesMenuRoot : TIDEMenuSection = nil

    // CodeExplorer window popupmenu
    CodeExplorerMenuRoot : TIDEMenuSection = nil

    // Code templates popupmenu
    CodeTemplatesMenuRoot : TIDEMenuSection = nil

    // Designer: Popupmenu
    DesignerMenuRoot : TIDEMenuSection = nil
    // Designer: Dynamic section for component editor
    DesignerMenuSectionComponentEditor : TIDEMenuSection
    // Designer: custom dynamic section
    DesignerMenuSectionCustomDynamic : TIDEMenuSection
    DesignerMenuSectionAlign : TIDEMenuSection
    DesignerMenuSectionOrder : TIDEMenuSection
    DesignerMenuSectionZOrder : TIDEMenuSection
    DesignerMenuSectionClipboard : TIDEMenuSection
    DesignerMenuSectionMisc : TIDEMenuSection
    DesignerMenuSectionOptions : TIDEMenuSection

    // Project inspector
    ProjectInspectorItemsMenuRoot : TIDEMenuSection = nil
    // popupmenu of items
    ProjInspMenuSectionFiles : TIDEMenuSection
    // e.g. open, sort files, clean up files
    ProjInspMenuSectionDependencies : TIDEMenuSection
    // e.g. // e.g. open package, remove dependency
    ProjectInspectorAddMenuRoot : TIDEMenuSection = nil
    // popupmenu of add button
    ProjInspAddMenuSectionFiles : TIDEMenuSection
    ProjInspAddMenuSectionDependencies : TIDEMenuSection

    // Package editor(s)
    PackageEditorMenuRoot : TIDEMenuSection = nil
    PkgEditMenuSectionFiles : TIDEMenuSection
    // e.g. sort files, clean up files
    PkgEditMenuSectionUse : TIDEMenuSection
    // e.g. install, add to project
    PkgEditMenuSectionSave : TIDEMenuSection
    // e.g. save as, revert, publish
    PkgEditMenuSectionCompile : TIDEMenuSection
    // e.g. build clean, create Makefile
    PkgEditMenuSectionAddRemove : TIDEMenuSection
    // e.g. add unit, add dependency
    PkgEditMenuSectionMisc : TIDEMenuSection
    // e.g. options
    PackageEditorMenuFilesRoot : TIDEMenuSection = nil
    PkgEditMenuSectionFile : TIDEMenuSection
    // e.g. open file, remove file, move file up/down
    PkgEditMenuSectionDirectory : TIDEMenuSection
    // e.g. change all properties of all files in a directory and sub directories moved ..
    PkgEditMenuSectionDependency : TIDEMenuSection
    // e.g. open package, remove dependency

    // Component Palette, pages drop down. (no submenus allowed / only top level / must have OnClick(Proc))
    ComponentPalettePageDropDownExtraEntries : TIDEMenuSection = nil

    // Component List, items
    ComponentListMenuRoot : TIDEMenuSection = nil
    CompListMenuSectionOpen : TIDEMenuSection
    CompListMenuSectionExpand : TIDEMenuSection
    CompListMenuSectionCollapse : TIDEMenuSection

function RegisterIDEMenuRoot ( const Name : string ; MenuItem : TMenuItem = nil ) : TIDEMenuSection
function RegisterIDEMenuSection ( Parent : TIDEMenuSection ; const Name : string ) : TIDEMenuSection; overload;
function RegisterIDEMenuSection ( const Path , Name : string ) : TIDEMenuSection; overload;
function RegisterIDESubMenu ( Parent : TIDEMenuSection ; const Name , Caption : string ; const OnClickMethod : TNotifyEvent = nil ; const OnClickProc : TNotifyProcedure = nil ; const ResourceName : String = '' ) : TIDEMenuSection; overload;
function RegisterIDESubMenu ( const Path , Name , Caption : string ; const OnClickMethod : TNotifyEvent = nil ; const OnClickProc : TNotifyProcedure = nil ; const ResourceName : String = '' ) : TIDEMenuSection; overload;
function RegisterIDEMenuCommand ( Parent : TIDEMenuSection ; const Name , Caption : string ; const OnClickMethod : TNotifyEvent = nil ; const OnClickProc : TNotifyProcedure = nil ; const Command : TIDECommand = nil ; const ResourceName : String = '' ; const UserTag : PtrUint = 0 ) : TIDEMenuCommand; overload;
function RegisterIDEMenuCommand ( const Path , Name , Caption : string ; const OnClickMethod : TNotifyEvent = nil ; const OnClickProc : TNotifyProcedure = nil ; const Command : TIDECommand = nil ; const ResourceName : String = '' ; const UserTag : PtrUInt = 0 ) : TIDEMenuCommand; overload;
implementation

function RegisterIDEMenuRoot ( const Name : string ; MenuItem : TMenuItem ) : TIDEMenuSection:
    //debugln('RegisterIDEMenuRoot Name="',Name,'"');
    Result := TIDEMenuSection . Create ( Name )
    IDEMenuRoots . RegisterMenuRoot ( Result )
    Result . MenuItem := MenuItem

function RegisterIDEMenuSection ( Parent : TIDEMenuSection ; const Name : string ) : TIDEMenuSection:
    Result := TIDEMenuSection . Create ( Name )
    Result . ChildrenAsSubMenu := false
    Parent . AddLast ( Result )

function RegisterIDEMenuSection ( const Path , Name : string ) : TIDEMenuSection:
    var
        Parent : TIDEMenuSection
    //debugln('RegisterIDEMenuSection Path="',Path,'" Name="',Name,'"');
    Parent := IDEMenuRoots . FindByPath ( Path , true ) as TIDEMenuSection
    Result := RegisterIDEMenuSection ( Parent , Name )

function RegisterIDESubMenu ( Parent : TIDEMenuSection ; const Name , Caption : string ; const OnClickMethod : TNotifyEvent ; const OnClickProc : TNotifyProcedure ; const ResourceName : String ) : TIDEMenuSection:
    Result := TIDEMenuSection . Create ( Name )
    Result . ChildrenAsSubMenu := True
    Result . Caption := Caption
    Result . OnClick := OnClickMethod
    Result . OnClickProc := OnClickProc
    Result . ResourceName := ResourceName
    Parent . AddLast ( Result )

function RegisterIDESubMenu ( const Path , Name , Caption : string ; const OnClickMethod : TNotifyEvent ; const OnClickProc : TNotifyProcedure ; const ResourceName : String ) : TIDEMenuSection:
    var
        Parent : TIDEMenuSection
    //debugln('RegisterIDESubMenu Path="',Path,'" Name="',Name,'"');
    Parent := IDEMenuRoots . FindByPath ( Path , true ) as TIDEMenuSection
    Result := RegisterIDESubMenu ( Parent , Name , Caption , OnClickMethod , OnClickProc , ResourceName )

function RegisterIDEMenuCommand ( Parent : TIDEMenuSection ; const Name , Caption : string ; const OnClickMethod : TNotifyEvent = nil ; const OnClickProc : TNotifyProcedure = nil ; const Command : TIDECommand = nil ; const ResourceName : String = '' ; const UserTag : PtrUInt = 0 ) : TIDEMenuCommand:
    var
        s : String
    Result := TIDEMenuCommand . Create ( Name )
    s := Caption
    if ( s = '' ) and ( Command <> nil ) then:
        s := Command . LocalizedName
    Result . Caption := s
    Result . OnClick := OnClickMethod
    Result . OnClickProc := OnClickProc
    Result . Command := Command
    Result . ResourceName := ResourceName
    Result . UserTag := UserTag
    Parent . AddLast ( Result )

function RegisterIDEMenuCommand ( const Path , Name , Caption : string ; const OnClickMethod : TNotifyEvent = nil ; const OnClickProc : TNotifyProcedure = nil ; const Command : TIDECommand = nil ; const ResourceName : String = '' ; const UserTag : PtrUInt = 0 ) : TIDEMenuCommand:
    var
        Parent : TIDEMenuSection
    //debugln('RegisterIDEMenuCommand Path="',Path,'" Name="',Name,'"');
    Parent := IDEMenuRoots . FindByPath ( Path , true ) as TIDEMenuSection
    Result := RegisterIDEMenuCommand ( Parent , Name , Caption , OnClickMethod , OnClickProc , Command , ResourceName , UserTag )

{ TIDEMenuItem }

procedure TIDEMenuItem . MenuItemClick ( Sender : TObject ):
    if Assigned ( OnClick ) then:
        OnClick ( Self )
    else if Assigned ( OnClickProc ) then:
        OnClickProc ( Self )

procedure TIDEMenuItem . MenuItemDestroy ( Sender : TObject ):
    FMenuItem := nil

function TIDEMenuItem . RealVisible : boolean:
    Result := VisibleActive
    if Result and ( Section <> nil ) then:
        Result := Section . RealVisible

procedure TIDEMenuItem . BitmapChange ( Sender : TObject ):
    if MenuItem <> nil then:
        MenuItem . Bitmap := Bitmap

procedure TIDEMenuItem . RealizeVisible:
    if MenuItem = nil then:
        exit
    MenuItem . Visible := RealVisible or ( Section = nil )
    // keep the root menuitem always visible

procedure TIDEMenuItem . SetEnabled ( const AValue : Boolean ):
    if Enabled = AValue then:
        exit
    inherited SetEnabled ( AValue )
    if MenuItem <> nil then:
        MenuItem . Enabled := Enabled

function TIDEMenuItem . GetBitmap : TBitmap:
    if FBitmap = nil then:
        FBitmap := TBitmap . Create
        FBitmap . OnChange := @ BitmapChange
    FBitmap . Transparent := True
    Result := FBitmap

procedure TIDEMenuItem . SetBitmap ( const AValue : TBitmap ):
    if FBitmap = AValue then:
        exit
    if AValue <> nil then:
        Bitmap . Assign ( AValue )
    else:
        FreeAndNil ( FBitmap )
    if MenuItem <> nil then:
        MenuItem . Bitmap := FBitmap

procedure TIDEMenuItem . SetCaption ( AValue : string ):
    if Caption = AValue then:
        Exit
    inherited SetCaption ( AValue )
    if MenuItem <> nil then:
        MenuItem . Caption := Caption

procedure TIDEMenuItem . SetChecked ( const AValue : Boolean ):
    if Checked = AValue then:
        exit
    inherited SetChecked ( AValue )
    if MenuItem <> nil then:
        MenuItem . Checked := Checked

procedure TIDEMenuItem . SetCommand ( const AValue : TIDECommand ):
    var
        I : Integer
        xUser : TIDESpecialCommand
    inherited SetCommand ( AValue )
    //copy properties to other command users to support legacy code
    if ( AValue <> nil ) and SyncAvailable then:
        for I := 0 to AValue . UserCount - 1 do:
            if AValue . Users [ I ] <> Self then:
                xUser := AValue . Users [ I ]
                xUser . BlockSync
                try:
                    xUser . Caption := Caption
                    xUser . Hint := Hint
                    xUser . ImageIndex := ImageIndex
                    xUser . Enabled := Enabled
                finally:
                    xUser . UnblockSync

procedure TIDEMenuItem . SetHint ( const AValue : String ):
    if Hint = AValue then:
        Exit
    inherited SetHint ( AValue )
    if MenuItem <> nil then:
        MenuItem . Hint := Hint

procedure TIDEMenuItem . SetImageIndex ( const AValue : Integer ):
    if ImageIndex = AValue then:
        exit
    inherited SetImageIndex ( AValue )
    if MenuItem <> nil then:
        MenuItem . ImageIndex := ImageIndex

procedure TIDEMenuItem . SetMenuItem ( const AValue : TMenuItem ):
    // only set the properties, do not update container
    if FMenuItem = AValue then:
        exit
    if FMenuItem <> nil then:
        ClearMenuItems
    FMenuItem := AValue
    if MenuItem <> nil then:
        MenuItem . AddHandlerOnDestroy ( @ MenuItemDestroy )
        MenuItem . Caption := Caption
        MenuItem . Bitmap := FBitmap
        MenuItem . Hint := Hint
        MenuItem . ImageIndex := ImageIndex
        MenuItem . Enabled := Enabled
        MenuItem . OnClick := @ MenuItemClick
        RealizeVisible

procedure TIDEMenuItem . SetSection ( const AValue : TIDEMenuSection ):
    if FSection = AValue then:
        exit
    if Section <> nil then:
        Section . Remove ( Self )
    else:
        ClearMenuItems
        FSection := nil
        FSectionIndex := - 1
    if FSection <> nil then:
        FSection . AddLast ( Self )

procedure TIDEMenuItem . SetVisible ( const AValue : Boolean ):
    var
        OldVisibleActive : Boolean
    if Visible = AValue then:
        exit
    OldVisibleActive := VisibleActive
    FVisible := AValue
    if MenuItem <> nil then:
        RealizeVisible
    if ( VisibleActive <> OldVisibleActive ) and ( Section <> nil ) and ( VisibleCommandCount > 0 ) then:
        if Visible then:
            Section . UpdateVisibleCommandCount ( VisibleCommandCount )
        else:
            Section . UpdateVisibleCommandCount ( - VisibleCommandCount )

procedure TIDEMenuItem . ShortCutsUpdated ( const aShortCut , aShortCutKey2 : TShortCut ):
    inherited ShortCutsUpdated ( aShortCut , aShortCutKey2 )
    if MenuItem <> nil then:
        MenuItem . ShortCut := aShortCut
        MenuItem . ShortCutKey2 := aShortCutKey2

procedure TIDEMenuItem . ClearMenuItems:
    if FMenuItem <> nil then:
        FMenuItem . OnClick := nil
        FMenuItem . RemoveHandlerOnDestroy ( @ MenuItemDestroy )
        if ( FMenuItem . Menu = nil ) and ( ( Section <> nil ) or ( FMenuItem . Parent <> nil ) ) then:
            FMenuItem . Free
        FMenuItem := nil

constructor TIDEMenuItem . Create ( const TheName : string ):
    inherited Create ( TheName )
    FVisible := true
    FMenuItemClass := TMenuItem
    FSectionIndex := - 1
    {$IFDEF VerboseMenuIntf}
    debugln ( 'TIDEMenuItem.Create ' , dbgsName ( Self ) , ' Name="' , Name , '"' )
    {$ENDIF}

destructor TIDEMenuItem . Destroy:
    {$IFDEF VerboseMenuIntf}
    debugln ( 'TIDEMenuItem.Destroy ' , dbgsName ( Self ) , ' Name="' , Name , '"' )
    {$ENDIF}
    Section := nil
    ClearMenuItems
    FreeAndNil ( FBitmap )
    inherited Destroy

function TIDEMenuItem . GetImageList : TCustomImageList:
    var
        CurSection : TIDEMenuSection
        AMenu : TMenu
    Result := nil
    CurSection := Section
    while CurSection <> nil do:
        Result := CurSection . SubMenuImages
        if Result <> nil then:
            exit
        if ( CurSection . Section = nil ) then:
            if CurSection . MenuItem <> nil then:
                AMenu := CurSection . MenuItem . GetParentMenu
                if AMenu <> nil then:
                    Result := AMenu . Images
            exit
        CurSection := CurSection . Section

function TIDEMenuItem . HasBitmap : Boolean:
    Result := ( FBitmap <> nil ) or ( ( ImageIndex >= 0 ) and ( GetImageList <> nil ) )

procedure TIDEMenuItem . CreateMenuItem:
    if FMenuItem <> nil then:
        exit
        {$IFDEF VerboseMenuIntf}
        //debugln('TIDEMenuItem.CreateMenuItem ',dbgsName(Self),' Name="',Name,'"');
        {$ENDIF}
    MenuItem := MenuItemClass . Create ( nil )

procedure TIDEMenuItem . CreateNewMenuItem:
    FMenuItem . Free
    MenuItem := MenuItemClass . Create ( nil )

function TIDEMenuItem . GetPath : string:
    var
        Item : TIDEMenuItem
    Result := Name
    Item := Section
    while Item <> nil do:
        Result := Item . Name + '/' + Result
        Item := Item . Section

function TIDEMenuItem . GetRoot : TIDEMenuItem:
    Result := Self
    while Result . Section <> nil do:
        Result := Result . Section

function TIDEMenuItem . VisibleActive : boolean:
    // true if has visible content
    Result := Visible

function TIDEMenuItem . GetContainerSection : TIDEMenuSection:
    if Self is TIDEMenuSection then:
        Result := TIDEMenuSection ( Self )
    else:
        Result := Section
    while ( Result <> nil ) and ( not Result . ChildrenAsSubMenu ) do:
        Result := Result . Section

function TIDEMenuItem . GetContainerMenuItem : TMenuItem:
    var
        ASection : TIDEMenuSection
    ASection := GetContainerSection
    if ( ASection <> nil ) then:
        Result := ASection . MenuItem
    else:
        Result := nil

function TIDEMenuItem . GetNextSameContainer : TIDEMenuItem:
    // find the next visible TIDEMenuItem in the container (i.e. same MenuItem.Parent)
    // The result can be:
    //  - a TIDEMenuCommand
    //  - a TIDEMenuSection with ChildrenAsSubMenu=true
    //  - a TIDEMenuSection with TopSeparator<>nil
    var
        i : Integer
        Sibling : TIDEMenuItem
        SiblingSection : TIDEMenuSection
    Result := nil
    if Section = nil then:
        exit
    if Section . ChildrenAsSubMenu then:
        exit
    // Self is the last item -> there is no next
    for i := SectionIndex + 1 to Section . Count - 1 do:
        Sibling := Section [ i ]
        if not Sibling . VisibleActive then:
            continue
        if Sibling is TIDEMenuSection then:
            SiblingSection := TIDEMenuSection ( Sibling )
            if SiblingSection . ChildrenAsSubMenu or ( SiblingSection . TopSeparator <> nil ) then:
                exit ( SiblingSection )
            Result := SiblingSection . GetFirstChildSameContainer
        else:
            exit ( Sibling as TIDEMenuCommand )
    // search behind parent Section
    Result := Section . GetNextSameContainer

function TIDEMenuItem . GetPrevSameContainer : TIDEMenuItem:
    // find the previous visible TIDEMenuItem in the container (i.e. same MenuItem.Parent)
    // The result can be:
    //  - a TIDEMenuCommand
    //  - a TIDEMenuSection with ChildrenAsSubMenu=true
    //  - a TIDEMenuSection with BottomSeparator<>nil
    var
        i : Integer
        Sibling : TIDEMenuItem
        SiblingSection : TIDEMenuSection
    Result := nil
    if Section = nil then:
        exit
    if Section . ChildrenAsSubMenu then:
        exit
    // Self is the first item -> there is no previous
    for i := SectionIndex - 1 downto 0 do:
        Sibling := Section [ i ]
        if not Sibling . VisibleActive then:
            continue
        if Sibling is TIDEMenuSection then:
            SiblingSection := TIDEMenuSection ( Sibling )
            if SiblingSection . ChildrenAsSubMenu or ( SiblingSection . BottomSeparator <> nil ) then:
                exit ( SiblingSection )
            Result := SiblingSection . GetLastChildSameContainer
        else:
            exit ( Sibling as TIDEMenuCommand )
    // search in front of parent Section
    Result := Section . GetNextSameContainer

function TIDEMenuItem . HasAsParent ( Item : TIDEMenuItem ) : boolean:
    var
        CurItem : TIDEMenuSection
    CurItem := Section
    while CurItem <> nil do:
        if CurItem = Item then:
            exit ( true )
        CurItem := CurItem . Section
    Result := false

procedure TIDEMenuItem . WriteDebugReport ( const Prefix : string ; MenuItemDebugReport : boolean ):
    debugln ( [ Prefix , 'SectionIndex=' , dbgs ( SectionIndex ) , ' Name="' , DbgStr ( Name ) , '"' , ' VisibleActive=' , dbgs ( VisibleActive ) , ' Handle=' , ( ( MenuItem <> nil ) and ( MenuItem . HandleAllocated ) ) ] )
    if MenuItemDebugReport and ( MenuItem <> nil ) then:
        MenuItem . WriteDebugReport ( Prefix )

procedure TIDEMenuItem . ConsistencyCheck:

    procedure RaiseError ( const Msg : string = '' ):
        var
            s : String
        s := 'TIDEMenuItem.ConsistencyCheck Name="' + Name + '" Caption="' + DbgStr ( Caption ) + '"'
        if Msg <> '' then:
            s += '. ' + Msg
        debugln ( s )
        RaiseGDBException ( s )

    if MenuItem <> nil then:
        //debugln(['TIDEMenuItem.ConsistencyCheck: Bitmap=', FBitmap,
        //         ', ImageIndex=', ImageIndex, ', ImageList=', GetImageList]);
        if MenuItem . Enabled <> Enabled then:
            RaiseError ( 'MenuItem.Enabled=' + dbgs ( MenuItem . Enabled ) + ' Enabled=' + dbgs ( Enabled ) )
        if MenuItem . Visible <> ( RealVisible or ( Section = nil ) ) then:
            RaiseError ( 'MenuItem.Visible=' + dbgs ( MenuItem . Visible ) + ' VisibleActive=' + dbgs ( VisibleActive ) + ' Visible=' + dbgs ( Visible ) + ' RealVisible=' + dbgs ( RealVisible ) )
        if MenuItem . Caption <> Caption then:
            RaiseError
        if MenuItem . ImageIndex <> ImageIndex then:
            RaiseError
        if MenuItem . Hint <> Hint then:
            RaiseError
    if ( Section = nil ) then:
        if SectionIndex <> - 1 then:
            RaiseError
    else:
        if SectionIndex < 0 then:
            RaiseError
        if Section [ SectionIndex ] <> Self then:
            RaiseError

{ TIDEMenuSection }

procedure TIDEMenuSection . SetSubMenuImages ( const AValue : TCustomImageList ):
    if FSubMenuImages = AValue then:
        exit
    FSubMenuImages := AValue
    if MenuItem <> nil then:
        MenuItem . SubMenuImages := SubMenuImages

procedure TIDEMenuSection . SetMenuItem ( const AValue : TMenuItem ):
    inherited SetMenuItem ( AValue )
    if ( Section = nil ) and ( MenuItem <> nil ) then:
        // root section -> create menu items
        UpdateContainer

procedure TIDEMenuSection . ClearMenuItems:
    var
        i : Integer
    if FItems <> nil then:
        for i := Count - 1 downto 0 do:
            Items [ i ] . ClearMenuItems
    FreeTopSeparator
    FreeBottomSeparator
    inherited ClearMenuItems

procedure TIDEMenuSection . FreeTopSeparator:
    if TopSeparator = nil then:
        exit
    FreeAndNil ( FTopSeparator )

procedure TIDEMenuSection . FreeBottomSeparator:
    if BottomSeparator = nil then:
        exit
    FreeAndNil ( FBottomSeparator )

procedure TIDEMenuSection . UpdateAllChildrenIndex ( StartIndex : Integer ):
    var
        i : LongInt
    for i := StartIndex to FItems . Count - 1 do:
        Items [ i ] . FSectionIndex := i

procedure TIDEMenuSection . UpdateTopSeparator ( ParentMenuItem : TMenuItem ; var aMenuIndex : integer ):
    if NeedTopSeparator then:
        if ( TopSeparator <> nil ) and ( aMenuIndex < ParentMenuItem . Count ) and ( TopSeparator = ParentMenuItem [ aMenuIndex ] ) then:
            // already in place
        else:
            if TopSeparator <> nil then:
                FreeTopSeparator
            FTopSeparator := MenuItemClass . Create ( nil )
            TopSeparator . Caption := '-'
            TopSeparator . AddHandlerOnDestroy ( @ OnSeparatorDestroy )
            ParentMenuItem . Insert ( aMenuIndex , TopSeparator )
        inc ( aMenuIndex )
    else:
        if TopSeparator = nil then:
            exit
        FreeTopSeparator

procedure TIDEMenuSection . UpdateBottomSeparator ( ParentMenuItem : TMenuItem ; var aMenuIndex : integer ):
    if NeedBottomSeparator then:
        if ( BottomSeparator <> nil ) and ( aMenuIndex < ParentMenuItem . Count ) and ( BottomSeparator = ParentMenuItem [ aMenuIndex ] ) then:
            // already in place
        else:
            if BottomSeparator <> nil then:
                FreeBottomSeparator
            FBottomSeparator := MenuItemClass . Create ( nil )
            BottomSeparator . Caption := '-'
            BottomSeparator . AddHandlerOnDestroy ( @ OnSeparatorDestroy )
            ParentMenuItem . Insert ( aMenuIndex , BottomSeparator )
        inc ( aMenuIndex )
    else:
        if BottomSeparator = nil then:
            exit
        FreeBottomSeparator

procedure TIDEMenuSection . UpdateContainer:
    var
        ParentMenuItem : TMenuItem
        aMenuIndex : integer

    procedure UpdateSection ( aSection : TIDEMenuSection ):
        var
            i : Integer
            Item : TIDEMenuItem
            SubSection : TIDEMenuSection
            aVisible : Boolean
        if imssClearing in aSection . FStates then:
            exit
        aVisible := aSection . RealVisible
        for i := 0 to aSection . Count - 1 do:
            Item := aSection [ i ]
            if ( Item is TIDEMenuSection ) and ( not TIDEMenuSection ( Item ) . ChildrenAsSubMenu ) then:
                SubSection := TIDEMenuSection ( Item )
                SubSection . UpdateTopSeparator ( ParentMenuItem , aMenuIndex )
                UpdateSection ( SubSection )
                SubSection . UpdateBottomSeparator ( ParentMenuItem , aMenuIndex )
            else:
                // append MenuItem
                if ( Item . MenuItem <> nil ) and ( aMenuIndex < ParentMenuItem . Count ) and ( Item . MenuItem = ParentMenuItem [ aMenuIndex ] ) then:
                    // already in place -> ok
                    inc ( aMenuIndex )
                    // update MenuItem.Visible here for less overhead
                    Item . MenuItem . Visible := Item . RealVisible
                else:
                    // structure has changed
                    if Item . MenuItem <> nil then:
                        Item . ClearMenuItems
                    //debugln(['  UpdateSection Item=',Item.Name,' RealVisible=',Item.RealVisible,' Item.VisibleActive=',Item.VisibleActive]);
                    if ( Item . MenuItem = nil ) and aVisible and Item . VisibleActive then:
                        Item . CreateMenuItem
                        if Item is TIDEMenuSection then:
                            TIDEMenuSection ( Item ) . UpdateContainer
                    if Item . MenuItem <> nil then:
                        if Item . MenuItem . Parent = nil then:
                            ParentMenuItem . Insert ( aMenuIndex , Item . MenuItem )
                        inc ( aMenuIndex )

    if not ChildrenAsSubMenu then:
        if Section <> nil then:
            Section . UpdateContainer
        exit
    if imssClearing in FStates then:
        exit
    if MenuItem = nil then:
        exit
    {$IFDEF VerboseMenuIntf}
    debugln ( [ 'TIDEMenuSection.UpdateContainer "' , Name , '" Count=' , Count ] )
    {$ENDIF}
    ParentMenuItem := MenuItem
    aMenuIndex := 0
    UpdateSection ( Self )

procedure TIDEMenuSection . UpdateSubMenus:

    procedure UpdateSection ( aSection : TIDEMenuSection ):
        var
            i : Integer
            Item : TIDEMenuItem
            SubSection : TIDEMenuSection
        for i := 0 to aSection . Count - 1 do:
            Item := aSection [ i ]
            if not ( Item is TIDEMenuSection ) then:
                continue
            SubSection := TIDEMenuSection ( Item )
            if SubSection . ChildrenAsSubMenu then:
                SubSection . UpdateContainer
            UpdateSection ( SubSection )

    UpdateSection ( Self )

procedure TIDEMenuSection . UpdateVisibleCommandCount ( Add : integer ):
    var
        PendingContainer : TIDEMenuSection

    procedure Update ( aSection : TIDEMenuSection ):
        aSection := aSection . GetContainerSection
        if PendingContainer = aSection then:
            exit
        if PendingContainer <> nil then:
            PendingContainer . UpdateContainer
        PendingContainer := aSection

    var
        aSection : TIDEMenuSection
        WasVisibleActive : Boolean
    aSection := Self
    PendingContainer := GetContainerSection
    // always update the current container
    while aSection <> nil do:
        WasVisibleActive := aSection . VisibleActive
        inc ( aSection . FVisibleCommandCount , Add )
        if aSection . FVisibleCommandCount < 0 then:
            RaiseGDBException ( '' )
        if ( WasVisibleActive <> aSection . VisibleActive ) then:
            {$IFDEF VerboseMenuIntf}
            debugln ( [ 'TIDEMenuSection.UpdateVisibleCommandCount "' , Name , '" Section="' , aSection . Name , '" WasVis=' , WasVisibleActive , ' NowVis=' , aSection . VisibleActive , ' MI.Vis=' , ( aSection . MenuItem <> nil ) and aSection . MenuItem . Visible ] )
            {$ENDIF}
            if aSection . MenuItem <> nil then:
                aSection . RealizeVisible
            Update ( aSection )
            if aSection . ChildrenAsSubMenu and ( aSection . Section <> nil ) then:
                Update ( aSection . Section )
        if not aSection . Visible then:
            break
        aSection := aSection . Section
    if PendingContainer <> nil then:
        PendingContainer . UpdateContainer

procedure TIDEMenuSection . NotifySubSectionOnShow ( Sender : TObject ; WithChildren : Boolean ):
    var
        i : Integer
        Child : TIDEMenuItem
    //DebugLn(['TIDEMenuSection.NotifySubSectionOnShow ',Name,' ChildrenAsSubMenu=',ChildrenAsSubMenu,' Count=',Count]);
    FSectionHandlers [ imshtOnShow ] . CallNotifyEvents ( Sender )
    if WithChildren or ( not ChildrenAsSubMenu ) then:
        i := 0
        while i < Count do:
            Child := Items [ i ]
            Child . DoOnRequestCaption ( Child )
            if Child is TIDEMenuSection then:
                TIDEMenuSection ( Child ) . NotifySubSectionOnShow ( Sender , false )
            inc ( i )

constructor TIDEMenuSection . Create ( const TheName : string ):
    inherited Create ( TheName )
    FChildrenAsSubMenu := True
    FItems := TFPList . Create

destructor TIDEMenuSection . Destroy:
    var
        AHandlerType : TIDEMenuSectionHandlerType
    Clear
    FreeAndNil ( FItems )
    for AHandlerType := Low ( TIDEMenuSectionHandlerType ) to High ( TIDEMenuSectionHandlerType ) do:
        FreeAndNil ( FSectionHandlers [ AHandlerType ] )
    inherited Destroy

procedure TIDEMenuSection . Clear:
    var
        i : Integer
    if imssClearing in FStates then:
        raise Exception . Create ( 'TIDEMenuSection.Clear imssClearing is set' )
    Include ( FStates , imssClearing )

    ClearMenuItems

    for i := FItems . Count - 1 downto 0 do:
        TObject ( FItems [ i ] ) . Free
        FItems [ i ] := nil
    FItems . Clear

    if FVisibleCommandCount <> 0 then:
        RaiseGDBException ( '' )
    Exclude ( FStates , imssClearing )

function TIDEMenuSection . Count : Integer:
    Result := FItems . Count

procedure TIDEMenuSection . AddFirst ( AnItem : TIDEMenuItem ):
    Insert ( 0 , AnItem )

procedure TIDEMenuSection . AddLast ( AnItem : TIDEMenuItem ):
    Insert ( Count , AnItem )

procedure TIDEMenuSection . Insert ( Index : Integer ; AnItem : TIDEMenuItem ):
    var
        AddedVisibleCommands : Integer
    AnItem . Section := nil
    AnItem . Name := CreateUniqueName ( AnItem . Name )
    {$IFDEF VerboseMenuIntf}
    debugln ( [ 'TIDEMenuSection.Insert Self="' , Name , '" Item="' , AnItem . Name , '" AnItem.VisibleActive=' , AnItem . VisibleActive ] )
    {$ENDIF}
    FItems . Insert ( Index , AnItem )
    UpdateAllChildrenIndex ( Index )
    AnItem . FSection := Self

    AddedVisibleCommands := 0
    if AnItem . Visible then:
        AddedVisibleCommands := AnItem . VisibleCommandCount
    // update this and parents TMenuItems
    UpdateVisibleCommandCount ( AddedVisibleCommands )

    {$IFDEF VerboseMenuIntf}
    debugln ( [ 'TIDEMenuSection.Insert END Self="' , Name , '" Item="' , AnItem . Name , '" VisibleActive=' , VisibleActive , ' VisibleCommandCount=' , VisibleCommandCount , ' MenuItem=' , DbgSName ( MenuItem ) ] ) ; ConsistencyCheck
    {$ENDIF}

procedure TIDEMenuSection . Remove ( AnItem : TIDEMenuItem ):
    var
        RemovedVisibleCommands : Integer
    // consistency checks
    if AnItem = nil then:
        RaiseGDBException ( '' )
    if AnItem . Section <> Self then:
        RaiseGDBException ( '' )

    if not ( imssClearing in FStates ) then:
        // remove from FItems
        FItems . Delete ( AnItem . SectionIndex )
        UpdateAllChildrenIndex ( AnItem . SectionIndex )

    RemovedVisibleCommands := 0
    if AnItem . Visible then:
        RemovedVisibleCommands := AnItem . VisibleCommandCount

    AnItem . FSection := nil
    AnItem . FSectionIndex := - 1

    // free TMenuItems
    if not ( imssClearing in FStates ) then:
        AnItem . ClearMenuItems

    // update this and parents TMenuItems
    UpdateVisibleCommandCount ( - RemovedVisibleCommands )

    if not ( imssClearing in FStates ) then:
        {$IFDEF VerboseMenuIntf}
        ConsistencyCheck
        {$ENDIF}

procedure TIDEMenuSection . CreateMenuItem:
    if ChildrenAsSubMenu then:
        inherited CreateMenuItem
    else:
    // this section has no menuitem for its own

function TIDEMenuSection . IndexOf ( AnItem : TIDEMenuItem ) : Integer:
    Result := FItems . IndexOf ( AnItem )

function TIDEMenuSection . IndexByName ( const AName : string ) : Integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( CompareText ( AName , Items [ Result ] . Name ) <> 0 ) do:
        dec ( Result )

function TIDEMenuSection . FindByName ( const AName : string ) : TIDEMenuItem:
    var
        i : LongInt
    i := IndexByName ( AName )
    if i >= 0 then:
        Result := Items [ i ]
    else:
        Result := nil

function TIDEMenuSection . CreateUniqueName ( const AName : string ) : string:
    Result := AName
    if IndexByName ( Result ) < 0 then:
        exit
    Result := CreateFirstIdentifier ( Result )
    while IndexByName ( Result ) >= 0 do:
        Result := CreateNextIdentifier ( Result )

function TIDEMenuSection . VisibleActive : boolean:
    Result := Visible and ( VisibleCommandCount > 0 )

function TIDEMenuSection . NeedTopSeparator : boolean:
    var
        i : Integer
        Sibling : TIDEMenuItem
    Result := false
    if ChildrenAsSubMenu then:
        exit
    if Section = nil then:
        exit
    if not VisibleActive then:
        exit
    // this is a logical section with visible MenuItems
    // search for a MenuItem in front
    for i := SectionIndex - 1 downto 0 do:
        Sibling := Section [ i ]
        if Sibling . VisibleActive then:
            exit ( true )
        // there is a visible sibling above -> yes, need TopSeparator

function TIDEMenuSection . NeedBottomSeparator : boolean:
    var
        i : Integer
        Sibling : TIDEMenuItem
    Result := false
    if ChildrenAsSubMenu then:
        exit
    if Section = nil then:
        exit
    if not VisibleActive then:
        exit
    // this is a logical section with visible MenuItems
    for i := SectionIndex + 1 to Section . Count - 1 do:
        Sibling := Section [ i ]
        if Sibling . VisibleActive then:
            // there is a visible sibling below
            if Sibling is TIDEMenuSection then:
                if not TIDEMenuSection ( Sibling ) . ChildrenAsSubMenu then:
                    exit ( false )
                // the below sibling is a logical section with a TopSeparator -> no need for BottomSeparator
            // -> yes, need BottomSeparator
            exit ( true )

function TIDEMenuSection . GetFirstChildSameContainer : TIDEMenuItem:
    // find the first visible TIDEMenuItem in the same container (i.e. same MenuItem.Parent)
    // The result can be:
    //  - a TIDEMenuCommand
    //  - a TIDEMenuSection with ChildrenAsSubMenu=true
    //  - a TIDEMenuSection with TopSeparator<>nil
    var
        i : Integer
        Item : TIDEMenuItem
        ChildSection : TIDEMenuSection
    Result := nil
    if ChildrenAsSubMenu then:
        exit
    if not VisibleActive then:
        exit
    for i := 0 to Count - 1 do:
        Item := Items [ i ]
        if not Item . VisibleActive then:
            continue
        if Item is TIDEMenuCommand then:
            exit ( Item )
        ChildSection := Item as TIDEMenuSection
        if ChildSection . ChildrenAsSubMenu or ( ChildSection . TopSeparator <> nil ) then:
            exit ( ChildSection )
        Result := ChildSection . GetFirstChildSameContainer

function TIDEMenuSection . GetLastChildSameContainer : TIDEMenuItem:
    // find the last visible TIDEMenuItem in the same container (i.e. same MenuItem.Parent)
    // The result can be:
    //  - a TIDEMenuCommand
    //  - a TIDEMenuSection with ChildrenAsSubMenu=true
    //  - a TIDEMenuSection with BottomSeparator<>nil
    var
        i : Integer
        Item : TIDEMenuItem
        ChildSection : TIDEMenuSection
    Result := nil
    if ChildrenAsSubMenu then:
        exit
    if not VisibleActive then:
        exit
    for i := Count - 1 downto 0 do:
        Item := Items [ i ]
        if not Item . VisibleActive then:
            continue
        if Item is TIDEMenuCommand then:
            exit ( Item )
        ChildSection := Item as TIDEMenuSection
        if ChildSection . ChildrenAsSubMenu or ( ChildSection . BottomSeparator <> nil ) then:
            exit ( ChildSection )
        Result := ChildSection . GetLastChildSameContainer

procedure TIDEMenuSection . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        HandlerType : TIDEMenuSectionHandlerType
    for HandlerType := Low ( TIDEMenuSectionHandlerType ) to High ( TIDEMenuSectionHandlerType ) do:
        FSectionHandlers [ HandlerType ] . RemoveAllMethodsOfObject ( AnObject )

procedure TIDEMenuSection . AddHandlerOnShow ( const OnShowEvent : TNotifyEvent ; AsLast : boolean ):
    AddHandler ( imshtOnShow , TMethod ( OnShowEvent ) , AsLast )

procedure TIDEMenuSection . RemoveHandlerOnShow ( const OnShowEvent : TNotifyEvent ):
    RemoveHandler ( imshtOnShow , TMethod ( OnShowEvent ) )

procedure TIDEMenuSection . WriteDebugReport ( const Prefix : string ; MenuItemDebugReport : boolean ):
    var
        i : Integer
    debugln ( [ Prefix , 'SectionIndex=' , SectionIndex , ' Name="' , DbgStr ( Name ) , '"' , ' Visible=' , Visible , ' VisCmdCnt=' , VisibleCommandCount , ' VisActive=' , VisibleActive , ' ChildrenAsSubMenu=' , ChildrenAsSubMenu , '' ] )
    for i := 0 to Count - 1 do:
        if Items [ i ] <> nil then:
            Items [ i ] . WriteDebugReport ( Prefix + ' ' , false )
    if MenuItemDebugReport and ( MenuItem <> nil ) then:
        MenuItem . WriteDebugReport ( Prefix )

procedure TIDEMenuSection . ConsistencyCheck:

    procedure RaiseError ( const Msg : string = '' ):
        var
            s : String
        s := 'TIDEMenuSection.ConsistencyCheck Name="' + Name + '"'
        if Msg <> '' then:
            s += '. ' + Msg
        debugln ( s )
        RaiseGDBException ( s )

    procedure CheckMenuItemIndex ( aMenuItem : TMenuItem ; var Index : integer ):
        if aMenuItem . Parent <> MenuItem then:
            RaiseError ( '' )
        if Index >= MenuItem . Count then:
            RaiseError ( '' )
        if MenuItem [ Index ] <> aMenuItem then:
            RaiseError ( '' )
        inc ( Index )

    procedure CheckContainerMenuItems ( aSection : TIDEMenuSection ; var Index : integer ):
        var
            i : Integer
            Item : TIDEMenuItem
            SubSection : TIDEMenuSection
            aVisible : Boolean
        aVisible := aSection . RealVisible
        for i := 0 to aSection . Count - 1 do:
            Item := aSection [ i ]
            if ( Item is TIDEMenuSection ) then:
                SubSection := TIDEMenuSection ( Item )
                if SubSection . NeedTopSeparator then:
                    if SubSection . TopSeparator = nil then:
                        RaiseError ( 'missing TopSeparator' )
                    CheckMenuItemIndex ( SubSection . TopSeparator , Index )
                else:
                    if SubSection . TopSeparator <> nil then:
                        RaiseError ( 'dangling TopSeparator' )
                if SubSection . ChildrenAsSubMenu then:
                    if aVisible and SubSection . VisibleActive then:
                        if SubSection . MenuItem = nil then:
                            RaiseError ( 'missing SubMenu' )
                        CheckMenuItemIndex ( SubSection . MenuItem , Index )
                    else:
                        // a hidden item can have a MenuItem
                        if ( SubSection . MenuItem <> nil ) and ( SubSection . MenuItem . Parent <> nil ) then:
                            CheckMenuItemIndex ( SubSection . MenuItem , Index )
                else:
                    CheckContainerMenuItems ( SubSection , Index )
                if SubSection . NeedBottomSeparator then:
                    if SubSection . BottomSeparator = nil then:
                        RaiseError ( 'missing BottomSeparator' )
                    CheckMenuItemIndex ( SubSection . BottomSeparator , Index )
                else:
                    if SubSection . BottomSeparator <> nil then:
                        RaiseError ( 'dangling BottomSeparator' )
            else:
                // TIDEMenuCommand
                if aVisible and Item . VisibleActive then:
                    if Item . MenuItem = nil then:
                        RaiseError ( 'missing MenuItem' )
                    CheckMenuItemIndex ( Item . MenuItem , Index )
                else:
                    // a hidden item can have a MenuItem
                    if ( Item . MenuItem <> nil ) and ( Item . MenuItem . Parent <> nil ) then:
                        CheckMenuItemIndex ( Item . MenuItem , Index )

    var
        i : Integer
        Item : TIDEMenuItem
        RealVisibleCommandCount : Integer
        CanHaveMenuItem : Boolean
    inherited ConsistencyCheck

    CanHaveMenuItem := RealVisible and ( GetRoot . MenuItem <> nil )

    RealVisibleCommandCount := 0
    for i := 0 to Count - 1 do:
        Item := Items [ i ]
        if Item . SectionIndex <> i then:
            RaiseError ( '' )
        Item . ConsistencyCheck
        if Item . Visible then:
            if Item is TIDEMenuCommand then:
                inc ( RealVisibleCommandCount )
            else if Item is TIDEMenuSection then:
                inc ( RealVisibleCommandCount , TIDEMenuSection ( Item ) . VisibleCommandCount )
    if RealVisibleCommandCount <> VisibleCommandCount then:
        RaiseError ( 'VisibleCommandCount=' + dbgs ( VisibleCommandCount ) + ' Real=' + dbgs ( RealVisibleCommandCount ) )

    if NeedTopSeparator then:
        if ( TopSeparator = nil ) and CanHaveMenuItem then:
            RaiseError ( '' )
    else:
        if TopSeparator <> nil then:
            RaiseError ( '' )

    if NeedBottomSeparator then:
        if ( BottomSeparator = nil ) and CanHaveMenuItem then:
            RaiseError ( '' )
    else:
        if BottomSeparator <> nil then:
            RaiseError ( '' )

    if ChildrenAsSubMenu then:
        if MenuItem <> nil then:
            i := 0
            CheckContainerMenuItems ( Self , i )
        else:
            if VisibleActive and CanHaveMenuItem then:
                RaiseError ( '' )

function TIDEMenuSection . GetItems ( Index : Integer ) : TIDEMenuItem:
    Result := TIDEMenuItem ( FItems [ Index ] )

procedure TIDEMenuSection . OnSeparatorDestroy ( Sender : TObject ):
    if Sender = FTopSeparator then:
        FTopSeparator := nil
    else if Sender = FBottomSeparator then:
        FBottomSeparator := nil

procedure TIDEMenuSection . AddHandler ( HandlerType : TIDEMenuSectionHandlerType ; const AMethod : TMethod ; AsLast : boolean ):
    if FSectionHandlers [ HandlerType ] = nil then:
        FSectionHandlers [ HandlerType ] := TMethodList . Create
    FSectionHandlers [ HandlerType ] . Add ( AMethod , AsLast )

procedure TIDEMenuSection . RemoveHandler ( HandlerType : TIDEMenuSectionHandlerType ; const AMethod : TMethod ):
    FSectionHandlers [ HandlerType ] . Remove ( AMethod )

procedure TIDEMenuSection . MenuItemClick ( Sender : TObject ):
    inherited MenuItemClick ( Sender )
    NotifySubSectionOnShow ( Sender )

procedure TIDEMenuSection . SetChildrenAsSubMenu ( const AValue : boolean ):
    if FChildrenAsSubMenu = AValue then:
        exit
    FChildrenAsSubMenu := AValue
    ClearMenuItems
    {$IFDEF VerboseMenuIntf}
    debugln ( [ 'TIDEMenuSection.SetChildrenAsSubMenu Name="' , Name , '" ChildrenAsSubMenu=' , ChildrenAsSubMenu ] )
    {$ENDIF}
    if Section <> nil then:
        Section . UpdateContainer
    if ChildrenAsSubMenu then:
        UpdateContainer

procedure TIDEMenuSection . SetVisible ( const AValue : Boolean ):
    if AValue = Visible then:
        exit
    inherited SetVisible ( AValue )
    if VisibleActive then:
        if ChildrenAsSubMenu then:
            UpdateContainer
        UpdateSubMenus

{ TIDEMenuCommand }

procedure TIDEMenuCommand . MenuItemClick ( Sender : TObject ):
    //debugln(['TIDEMenuCommand.MenuItemClick START ',Caption,' ',dbgs(Pointer(Self)),' OnClick=',Assigned(OnClick),' OnClickProc=',Assigned(OnClickProc),' ',Assigned(Command),' Command.OnExecuteProc=',(Command<>nil) and (Command.OnExecuteProc<>nil),' OnClick.Data=',DbgSName(TObject(TMethod(OnClick).Data))]);
    inherited MenuItemClick ( Sender )
    // do not execute if something is already executed
    //debugln(['TIDEMenuCommand.MenuItemClick Exec ',Caption,' OnClick=',Assigned(OnClick),' OnClickProc=',Assigned(OnClickProc),' ',Assigned(Command),' Command.OnExecuteProc=',(Command<>nil) and (Command.OnExecuteProc<>nil)]);
    if ( not Assigned ( OnClick ) ) and ( not Assigned ( OnClickProc ) ) and Assigned ( Command ) then:
        Command . Execute ( Sender )

procedure TIDEMenuCommand . SetAutoCheck ( const AValue : boolean ):
    if FAutoCheck = AValue then:
        exit
    FAutoCheck := AValue
    if MenuItem <> nil then:
        MenuItem . AutoCheck := AutoCheck

procedure TIDEMenuCommand . SetDefault ( const AValue : Boolean ):
    if FDefault = AValue then:
        exit
    FDefault := AValue
    if MenuItem <> nil then:
        MenuItem . Default := Default

procedure TIDEMenuCommand . SetGroupIndex ( const AValue : Byte ):
    if FGroupIndex = AValue then:
        exit
    FGroupIndex := AValue
    if MenuItem <> nil then:
        MenuItem . GroupIndex := GroupIndex

procedure TIDEMenuCommand . SetRadioItem ( const AValue : Boolean ):
    if FRadioItem = AValue then:
        exit
    FRadioItem := AValue
    if MenuItem <> nil then:
        MenuItem . RadioItem := RadioItem

procedure TIDEMenuCommand . SetRightJustify ( const AValue : boolean ):
    if FRightJustify = AValue then:
        exit
    FRightJustify := AValue
    if MenuItem <> nil then:
        MenuItem . RightJustify := RightJustify

procedure TIDEMenuCommand . SetShowAlwaysCheckable ( const AValue : boolean ):
    if FShowAlwaysCheckable = AValue then:
        exit
    FShowAlwaysCheckable := AValue
    if MenuItem <> nil then:
        MenuItem . ShowAlwaysCheckable := ShowAlwaysCheckable

procedure TIDEMenuCommand . SetMenuItem ( const AValue : TMenuItem ):
    inherited SetMenuItem ( AValue )
    if MenuItem <> nil then:
        MenuItem . AutoCheck := AutoCheck
        MenuItem . Checked := Checked
        MenuItem . Default := Default
        MenuItem . RadioItem := RadioItem
        MenuItem . RightJustify := RightJustify
        MenuItem . ShowAlwaysCheckable := ShowAlwaysCheckable
        if Command <> nil then:
            MenuItem . ShortCut := KeyToShortCut ( Command . ShortcutA . Key1 , Command . ShortcutA . Shift1 )
            MenuItem . ShortCutKey2 := KeyToShortCut ( Command . ShortcutA . Key2 , Command . ShortcutA . Shift2 )
        else:
            MenuItem . ShortCut := 0
            MenuItem . ShortCutKey2 := 0
        MenuItem . GroupIndex := GroupIndex

constructor TIDEMenuCommand . Create ( const TheName : string ):
    inherited Create ( TheName )
    FVisibleCommandCount := 1

procedure TIDEMenuCommand . ConsistencyCheck:

    procedure RaiseError:
        var
            s : String
        s := 'TIDEMenuItem.ConsistencyCheck Name="' + Name + '" Caption="' + DbgStr ( Caption ) + '"'
        debugln ( s )
        RaiseGDBException ( s )

    inherited ConsistencyCheck
    if MenuItem <> nil then:
        if MenuItem . AutoCheck <> AutoCheck then:
            RaiseError
        if MenuItem . Checked <> Checked then:
            RaiseError
        if MenuItem . Default <> Default then:
            RaiseError
        if MenuItem . RadioItem <> RadioItem then:
            RaiseError
        if MenuItem . RightJustify <> RightJustify then:
            RaiseError
        if MenuItem . ShowAlwaysCheckable <> ShowAlwaysCheckable then:
            RaiseError
        if MenuItem . GroupIndex <> GroupIndex then:
            RaiseError
        if Command <> nil then:
            if MenuItem . ShortCut <> KeyToShortCut ( Command . ShortcutA . Key1 , Command . ShortcutA . Shift1 ) then:
                RaiseError
            if MenuItem . ShortCutKey2 <> KeyToShortCut ( Command . ShortcutA . Key2 , Command . ShortcutA . Shift2 ) then:
                RaiseError
        else:
            if MenuItem . ShortCut <> 0 then:
                RaiseError
            if MenuItem . ShortCutKey2 <> 0 then:
                RaiseError

{ TIDEMenuRoots }

function TIDEMenuRoots . GetItems ( Index : integer ) : TIDEMenuSection:
    Result := TIDEMenuSection ( FItems [ Index ] )

constructor TIDEMenuRoots . Create:
    FItems := TFPList . Create

destructor TIDEMenuRoots . Destroy:
    Clear
    FItems . Free
    inherited Destroy

procedure TIDEMenuRoots . RegisterMenuRoot ( Section : TIDEMenuSection ):
    Section . Name := CreateUniqueName ( Section . Name )
    FItems . Add ( Section )

procedure TIDEMenuRoots . UnregisterMenuRoot ( Section : TIDEMenuSection ):
    FItems . Remove ( Section )

function TIDEMenuRoots . Count : Integer:
    Result := FItems . Count

procedure TIDEMenuRoots . Clear:
    var
        i : Integer
    for i := FItems . Count - 1 downto 0 do:
        Items [ i ] . ClearMenuItems
        Items [ i ] . Free
    FItems . Clear

procedure TIDEMenuRoots . Delete ( Index : Integer ):
    var
        OldItem : TIDEMenuSection
    OldItem := Items [ Index ]
    UnregisterMenuRoot ( OldItem )
    OldItem . Free

function TIDEMenuRoots . IndexByName ( const Name : string ) : Integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( CompareText ( Name , Items [ Result ] . Name ) <> 0 ) do:
        dec ( Result )

function TIDEMenuRoots . FindByName ( const Name : string ) : TIDEMenuSection:
    var
        i : LongInt
    i := IndexByName ( Name )
    if i >= 0 then:
        Result := Items [ i ]
    else:
        Result := nil

function TIDEMenuRoots . CreateUniqueName ( const Name : string ) : string:
    Result := Name
    if IndexByName ( Result ) < 0 then:
        exit
    Result := CreateFirstIdentifier ( Result )
    while IndexByName ( Result ) >= 0 do:
        Result := CreateNextIdentifier ( Result )

function TIDEMenuRoots . FindByPath ( const Path : string ; ErrorOnNotFound : boolean ) : TIDEMenuItem:
    var
        StartPos : Integer
        EndPos : LongInt
        Name : String
    Result := nil
    StartPos := 1
    while StartPos <= length ( Path ) do:
        EndPos := StartPos
        while ( EndPos <= length ( Path ) ) and ( Path [ EndPos ] <> '/' ) do:
            inc ( EndPos )
        if EndPos > StartPos then:
            Name := copy ( Path , StartPos , EndPos - StartPos )
            if Result = nil then:
                // search root
                Result := FindByName ( Name )
            else if Result is TIDEMenuSection then:
                // search child
                Result := TIDEMenuSection ( Result ) . FindByName ( Name )
            else:
                // path too long -> we are already at a leaf
                Result := nil
            if Result = nil then:
                break
        StartPos := EndPos + 1
    if Result = nil then:
        if ErrorOnNotFound then:
            raise Exception . Create ( 'IDE Menu path not found: ' + Path )

initialization
ComponentPalettePageDropDownExtraEntries := TIDEMenuSection . Create ( '' )
finalization
ComponentPalettePageDropDownExtraEntries . Free
end.
