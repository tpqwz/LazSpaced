{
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

  Author: Ondrej Pokorny

  Abstract:
    Replacement of source editor tabs/pages with buttons sorted by package and name.
}
unit PackageTabs_impl

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdePackager
// IdeIntf
// PackageTabs
uses Classes , SysUtils , Types , Contnrs , LCLIntf , Forms , Controls , StdCtrls , Buttons , ComCtrls , ExtCtrls , Graphics , Menus , Clipbrd , LazUtilities , LazFileUtils , Laz2_XMLCfg , LazUTF8 , PackageDefs , SrcEditorIntf , PackageIntf , LazIDEIntf , IDEImagesIntf , IDECommands , IDEOptEditorIntf , ProjectIntf , EditorOptionsIntf , PackageTabsStr

type
    TPackageTabButton = class ( TSpeedButton ):
        public
        Editor : TSourceEditorInterface
        IsOtherFile : Boolean
        protected
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        public
        constructor Create ( aOwner : TComponent ); override;

    TGroupTabLabel = class ( TLabel ):
        private
        FLeftClickPopupBlock : QWord
        FOnCloseAllFiles : TNotifyEvent
        protected
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseEnter; override;
        procedure MouseLeave; override;
        public
        constructor Create ( aOwner : TComponent ); override;
        public
        property OnCloseAllFiles : TNotifyEvent read FOnCloseAllFiles write FOnCloseAllFiles
    TGroupTabLabelClass = class of TGroupTabLabel

    TPackageTabLabel = class ( TGroupTabLabel ):
        public
        Package : TIDEPackage

    TProjectTabLabel = class ( TGroupTabLabel )
    TOtherTabLabel = class ( TGroupTabLabel )

    TPackageTabScrollBox = class ( TScrollBox ):
        protected
        procedure DoAlignControls
        public
        constructor Create ( AOwner : TComponent ); override;

    TPackageTabFlowPanel = class ( TFlowPanel ):
        public
        constructor Create ( aOwner : TComponent ); override;

    TFileItem = class:
        public
        Editor : TSourceEditorInterface
        MainFile : Boolean
        // editor is main project or package file

    TGroupType = ( gtProject , gtPackage , gtOther )
    TGroupItem = class:
        public
        &Type : TGroupType
        Title : string
        Package : TIDEPackage
        GroupTabLabel : TGroupTabLabelClass
        Files : TStringListUTF8Fast

        constructor Create ( AType : TGroupType ; const ATitle : string ; APackage : TIDEPackage )
        destructor Destroy; override;

    TGroupList = class ( TObjectList ):
        private
        function GetPackage ( Index : Integer ) : TGroupItem
        public
        function Find ( AType : TGroupType ; APackage : TIDEPackage ; out Index : Integer ) : Boolean
        property Items [ Index : Integer ] : TGroupItem read GetPackage
        function Add ( AItem : TGroupItem ) : Integer

    TMenuItemCommand = class ( TMenuItem ):
        public
        IDECommand : Word
        NeedsActiveEditor : Boolean

    TMenuItemWindow = class ( TMenuItem ):
        public
        WindowIndex : Integer

    TRecreateToolBarStamps = class:
        private
        FCurProjectChangeStamp : Int64
        FPackagesChangeStamp : Int64
        FInternalChangeStamp : Int64
        FLastInternalChangeStamp : Int64
        FLastFiles : TStringList
        public
        constructor Create
        destructor Destroy; override;
        public
        function Changed : Boolean
        function PanelChanged ( AWindow : TSourceEditorWindowInterface ) : Boolean

        procedure IncInternalStamp

    TPackageTabPanel = class ( TComponent ):
        private
        FTabPosition : TTabPosition
        FPanel : TWinControl
        FSplitter : TSplitter
        FWindow : TSourceEditorWindowInterface
        FNoteBook : TPageControl
        FRecreateToolBar : TRecreateToolBarStamps
        FSetActiveEditor : Boolean
        FAppIdleLocked : Boolean
        FTabLabelMenu : TPopupMenu
        FTabLabelMenuCloseAllGroup : TMenuItem
        FTabLabelCopyToClipboard : TMenuItem
        FTabLabelMenuPkgSep : TMenuItem
        FTabLabelMenuOpenPackage : TMenuItem
        FTabLabelMenuViewProjectSource : TMenuItem
        FTabButtonMenu : TPopupMenu
        FTabButtonMenuClose : TMenuItem
        FTabButtonMenuLock : TMenuItemCommand
        FTabButtonCopyToClipboard : TMenuItem
        FTabButtonMenuProjSep : TMenuItem
        FTabButtonMenuAddToProject : TMenuItem
        FTabButtonMenuMoveCloneSep : TMenuItem
        FTabButtonMenuMoveTo : TMenuItem
        FTabButtonMenuCloneTo : TMenuItem
        FTabButtonMenuFindIn : TMenuItem
        FTabButtonMenuMoveToNew : TMenuItemCommand
        FTabButtonMenuCloneToNew : TMenuItemCommand

        procedure RecreatePanel
        procedure DoEditorPageUpdated ( Sender : TObject )
        procedure RecreateToolBar
        procedure SetActiveEditor
        procedure AppOnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        function FindEditorInWindow ( AEditor : TSourceEditorInterface ) : Integer
        procedure CloseAllFiles ( AGroupLabel : TObject )

        procedure EditorActivated
        procedure EditorCreated
        procedure EditorDestroyed

        procedure LoadConfig ( ACfg : TXMLConfig ; APath : string )
        procedure SaveConfig ( ACfg : TXMLConfig ; APath : string )

        procedure TabButtonMenuAddToProjectClick ( Sender : TObject )
        procedure MenuItemCommandClick ( Sender : TObject )
        procedure TabButtonMenuCloneToClick ( Sender : TObject )
        procedure TabButtonMenuCloseClick ( Sender : TObject )
        procedure TabButtonMenuMoveToClick ( Sender : TObject )
        procedure TabButtonMenuFindInClick ( Sender : TObject )
        procedure TabButtonCopyToClipboardClick ( Sender : TObject )
        procedure TabButtonMenuPopup ( Sender : TObject )
        procedure TabButtonMouseDown ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure TabLabelCloseAllGroupClick ( Sender : TObject )
        procedure TabLabelCopyToClipboardClick ( Sender : TObject )
        procedure TabLabelMenuOpenPackageClick ( Sender : TObject )
        procedure TabLabelMenuPopup ( Sender : TObject )
        procedure TabLabelMenuViewProjectSourceClick ( Sender : TObject )
        public
        constructor Create ( AParentWindow : TSourceEditorWindowInterface ); reintroduce;
        destructor Destroy; override;

    TPackageTabPanels = class ( TComponent ):
        private
        FTabPanels : TObjectList
        FConfig : TXMLConfig
        function GetTabPanel ( Index : Integer ) : TPackageTabPanel
        function GetTabPanelCount : Integer
        procedure EditorActivated ( Sender : TObject )
        procedure EditorCreated ( Sender : TObject )
        procedure EditorDestroyed ( Sender : TObject )
        procedure WindowCreated ( Sender : TObject )
        procedure WindowDestroyed ( Sender : TObject )
        public
        property TabPanels [ Index : Integer ] : TPackageTabPanel read GetTabPanel
        property TabPanelCount : Integer read GetTabPanelCount
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;

    TSourceEditorWindowInterfaceHelper = class helper for TSourceEditorWindowInterface:
        public
        function GetNotebook : TPageControl
        function FindSourceEditorWithPageIndex ( APageIndex : integer ; ANoteBook : TPageControl ) : TSourceEditorInterface
        function FindPageWithEditor ( ASourceEditor : TSourceEditorInterface ; ANoteBook : TPageControl ) : integer

function CompareGroupItem ( const AGroupItem : TGroupItem ; AType : TGroupType ; APackage : TIDEPackage ) : Integer
function CompareGroupItem ( const AGroupItem1 , AGroupItem2 : TGroupItem ) : Integer

procedure Register

implementation

var
    xPackageTabPanels : TPackageTabPanels = nil

function CompareGroupItem ( const AGroupItem : TGroupItem ; AType : TGroupType ; APackage : TIDEPackage ) : Integer:
    Result := Ord ( AType ) - Ord ( AGroupItem . &Type )
    if Result <> 0 then:
        Exit
    if AType = gtPackage then:
        Result := ComparePointers ( AGroupItem . Package , APackage )

function CompareGroupItem ( const AGroupItem1 , AGroupItem2 : TGroupItem ) : Integer:
    Result := CompareGroupItem ( AGroupItem1 , AGroupItem2 . &Type , AGroupItem2 . Package )

procedure Register:
    xPackageTabPanels := TPackageTabPanels . Create ( nil )

{ TGroupList }

function TGroupList . Add ( AItem : TGroupItem ) : Integer:
    if Find ( AItem . &Type , AItem . Package , Result ) then:
        raise Exception . Create ( 'TGroupList.Add: the same item is already in the list.' )
    Self . Insert ( Result , AItem )

function TGroupList . GetPackage ( Index : Integer ) : TGroupItem:
    Result := TGroupItem ( inherited GetItem ( Index ) )

function TGroupList . Find ( AType : TGroupType ; APackage : TIDEPackage ; out Index : Integer ) : Boolean:
    var
        L , R , I , xCompareRes : Integer
    Result := False
    L := 0
    R := Count - 1
    while L <= R do:
        I := L + ( R - L ) div 2
        xCompareRes := CompareGroupItem ( Items [ I ] , AType , APackage )
        if ( xCompareRes > 0 ) then:
            L := I + 1
        else:
            R := I - 1
            if xCompareRes = 0 then:
                Result := True
                L := I
                // forces end of while loop
    Index := L

{ TSourceEditorWindowInterfaceHelper }

function TSourceEditorWindowInterfaceHelper . FindPageWithEditor ( ASourceEditor : TSourceEditorInterface ; ANoteBook : TPageControl ) : integer:
    var
        LParent : TWinControl
        LTabSheet : TWinControl
    if ( ASourceEditor . EditorControl . Parent is TTabSheet ) then:
        LParent := ASourceEditor . EditorControl . Parent . Parent
        LTabSheet := ASourceEditor . EditorControl . Parent
        while ( LParent <> ANoteBook ) and ( LParent <> nil ) do:
            LTabSheet := LParent
            LParent := LParent . Parent

        if ( LParent <> nil ) and ( LTabSheet is TTabSheet ) then:
            Result := TTabSheet ( LTabSheet ) . PageIndex
        else:
            Result := - 1
    else:
        Result := - 1

function TSourceEditorWindowInterfaceHelper . FindSourceEditorWithPageIndex ( APageIndex : integer ; ANoteBook : TPageControl ) : TSourceEditorInterface:

    var
        I : integer
        xPage : TCustomPage
    Result := nil
    if ( APageIndex < 0 ) or ( APageIndex >= ANoteBook . PageCount ) then:
        exit

    xPage := ANoteBook . Page [ APageIndex ]

    for I := 0 to Count - 1 do:
        Result := Items [ I ]

        if xPage . IsParentOf ( Result . EditorControl ) then:
            Exit

    Result := nil

function TSourceEditorWindowInterfaceHelper . GetNotebook : TPageControl:
    function _Find ( AParent : TWinControl ) : TPageControl:
        var
            I : Integer
        for I := 0 to AParent . ControlCount - 1 do:
            if AParent . Controls [ I ] is TPageControl then:
                Exit ( TPageControl ( Controls [ I ] ) )

        for I := 0 to AParent . ControlCount - 1 do:
            if AParent . Controls [ I ] is TWinControl then:
                Result := _Find ( TWinControl ( Controls [ I ] ) )
                if Result <> nil then:
                    Exit

        Result := nil
    Result := _Find ( Self )

{ TRecreateToolBarStamps }

constructor TRecreateToolBarStamps . Create:
    FLastFiles := TStringList . Create

function TRecreateToolBarStamps . Changed : Boolean:
    var
        LProjectChangeStamp : Integer
    if LazarusIDE . ActiveProject <> nil then:
        LProjectChangeStamp := LazarusIDE . ActiveProject . ChangeStamp
    else:
        LProjectChangeStamp := Low ( LProjectChangeStamp )
    Result := not ( ( FCurProjectChangeStamp = LProjectChangeStamp ) and ( FPackagesChangeStamp = PackageGraphInterface . ChangeStamp ) and ( FInternalChangeStamp = FLastInternalChangeStamp ) )

    if not Result then:
        Exit

    FCurProjectChangeStamp := LProjectChangeStamp
    FPackagesChangeStamp := PackageGraphInterface . ChangeStamp
    FLastInternalChangeStamp := FInternalChangeStamp

destructor TRecreateToolBarStamps . Destroy:
    FLastFiles . Free
    inherited Destroy

procedure TRecreateToolBarStamps . IncInternalStamp:
    {$push}
    {$R-}
    // range check off
    Inc ( FInternalChangeStamp )
    {$pop}

function TRecreateToolBarStamps . PanelChanged ( AWindow : TSourceEditorWindowInterface ) : Boolean:
    var
        I : Integer
    if AWindow . Count <> FLastFiles . Count then:
        Exit ( True )

    for I := 0 to AWindow . Count - 1 do:
        if AWindow [ I ] . FileName <> FLastFiles [ I ] then:
            Exit ( True )

    Result := False

{ TPackageTabFlowPanel }

constructor TPackageTabFlowPanel . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )

    BevelInner := bvNone
    BevelOuter := bvNone

{ TPackageTabScrollBox }

constructor TPackageTabScrollBox . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    BorderStyle := bsNone
    HorzScrollBar . Smooth := False
    VertScrollBar . Smooth := False
    HorzScrollBar . Tracking := True
    VertScrollBar . Tracking := True
    HorzScrollBar . Increment := TPackageTabButton . GetControlClassDefaultSize . cy
    VertScrollBar . Increment := TPackageTabButton . GetControlClassDefaultSize . cy * Mouse . WheelScrollLines
    HorzScrollBar . Visible := False

procedure TPackageTabScrollBox . DoAlignControls:
    var
        I : Integer
        xControl , xPrevControl : TControl
        xClientRect : TRect
        xBS : TControlBorderSpacing
    xClientRect := GetClientRect
    AdjustClientRect ( xClientRect )
    DisableAlign
    try:
        xPrevControl := nil
        for I := 0 to ControlCount - 1 do:
            xControl := Controls [ I ]

            xControl . Anchors := [ akLeft , akRight , akTop ]
            if Assigned ( xPrevControl ) then:
                xControl . AnchorSide [ akTop ] . Control := xPrevControl
                xControl . AnchorSide [ akTop ] . Side := asrBottom
            xBS := xControl . BorderSpacing
            xControl . SetBounds ( xBS . Left + xBS . Around , 0 , xClientRect . Right - xClientRect . Left - xBS . Left - xBS . Right - xBS . Around * 2 , xBS . ControlHeight )
            xPrevControl := xControl
    finally:
        EnableAlign

{ TPackageTabButton }

constructor TPackageTabButton . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )

    if IDEEditorOptions . TabPosition in [ tpLeft , tpRight ] then:
        Alignment := taLeftJustify
        Margin := Scale96ToFont ( 4 )
        // need for left text align
        BorderSpacing . Left := Scale96ToFont ( 8 )
        BorderSpacing . Right := 1

    Transparent := True
    Flat := True
    AutoSize := True
    GroupIndex := 1
    AllowAllUp := False

procedure TPackageTabButton . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

    PreferredHeight := PreferredHeight - 2
    PreferredWidth := PreferredWidth + 6

{ TGroupTabLabel }

constructor TGroupTabLabel . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )

    AutoSize := True
    Font . Style := Font . Style + [ fsBold ]
    Layout := tlCenter
    Alignment := taCenter
    Cursor := crHandPoint

procedure TGroupTabLabel . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

    PreferredHeight := PreferredHeight + 8
    PreferredWidth := PreferredWidth + 6

procedure TGroupTabLabel . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        xPt : Types . TPoint
    inherited MouseDown ( Button , Shift , X , Y )

    if ( GetTickCount64 > FLeftClickPopupBlock ) then:
        case Button of:
            mbLeft:
                xPt := ClientToScreen ( Point ( 0 , Height ) )
                PopupMenu . PopupComponent := Self
                PopupMenu . PopUp ( xPt . X , xPt . Y )
                FLeftClickPopupBlock := GetTickCount64 + 10
            mbMiddle:
                if Assigned ( FOnCloseAllFiles ) then:
                    FOnCloseAllFiles ( Self )
            else:
            // disable warning

procedure TGroupTabLabel . MouseEnter:
    inherited MouseEnter

    Font . Style := Font . Style + [ fsUnderline ]

procedure TGroupTabLabel . MouseLeave:
    inherited MouseLeave

    Font . Style := Font . Style - [ fsUnderline ]

{ TGroupItem }

constructor TGroupItem . Create ( AType : TGroupType ; const ATitle : string ; APackage : TIDEPackage ):
    &Type := AType
    Title := ATitle
    Package := APackage
    Files := TStringListUTF8Fast . Create
    Files . Sorted := True
    Files . Duplicates := dupAccept
    Files . OwnsObjects := True

destructor TGroupItem . Destroy:
    Files . Free
    inherited Destroy

{ TPackageTabPanel }

constructor TPackageTabPanel . Create ( AParentWindow : TSourceEditorWindowInterface ):
    inherited Create ( nil )

    FWindow := AParentWindow
    FNoteBook := FWindow . GetNotebook

    FTabPosition := IDEEditorOptions . TabPosition
    FRecreateToolBar := TRecreateToolBarStamps . Create

    FWindow . AddUpdateEditorPageCaptionHandler ( @ DoEditorPageUpdated )

    RecreatePanel

    FTabLabelMenu := TPopupMenu . Create ( Self )
    FTabLabelMenu . Images := IDEImages . Images_16
    FTabLabelMenu . OnPopup := @ TabLabelMenuPopup
    FTabLabelMenuCloseAllGroup := TMenuItem . Create ( Self )
    FTabLabelMenuCloseAllGroup . Caption := sCloseAll
    FTabLabelMenuCloseAllGroup . OnClick := @ TabLabelCloseAllGroupClick
    FTabLabelMenuCloseAllGroup . ImageIndex := IDEImages . LoadImage ( 'menu_close_all' )
    FTabLabelMenu . Items . Add ( FTabLabelMenuCloseAllGroup )
    FTabLabelMenuPkgSep := TMenuItem . Create ( Self )
    FTabLabelMenuPkgSep . Caption := '-'
    FTabLabelMenu . Items . Add ( FTabLabelMenuPkgSep )
    FTabLabelMenuOpenPackage := TMenuItem . Create ( Self )
    FTabLabelMenuOpenPackage . Caption := sOpenPackage
    FTabLabelMenuOpenPackage . OnClick := @ TabLabelMenuOpenPackageClick
    FTabLabelMenuOpenPackage . ImageIndex := IDEImages . LoadImage ( 'pkg_open' )
    FTabLabelMenu . Items . Add ( FTabLabelMenuOpenPackage )
    FTabLabelMenuViewProjectSource := TMenuItem . Create ( Self )
    FTabLabelMenuViewProjectSource . Caption := IDECommandList . FindIDECommand ( ecViewProjectSource ) . LocalizedName
    FTabLabelMenuViewProjectSource . OnClick := @ TabLabelMenuViewProjectSourceClick
    FTabLabelMenuViewProjectSource . ImageIndex := IDEImages . LoadImage ( 'item_project_source' )
    FTabLabelMenu . Items . Add ( FTabLabelMenuViewProjectSource )
    FTabLabelCopyToClipboard := TMenuItem . Create ( Self )
    FTabLabelCopyToClipboard . Caption := sCopyFilePathToClipboard
    FTabLabelCopyToClipboard . OnClick := @ TabLabelCopyToClipboardClick
    FTabLabelMenu . Items . Add ( FTabLabelCopyToClipboard )

    FTabButtonMenu := TPopupMenu . Create ( Self )
    FTabButtonMenu . Images := IDEImages . Images_16
    FTabButtonMenu . OnPopup := @ TabButtonMenuPopup
    FTabButtonMenuClose := TMenuItem . Create ( Self )
    FTabButtonMenuClose . Caption := IDECommandList . FindIDECommand ( ecClose ) . LocalizedName
    FTabButtonMenuClose . OnClick := @ TabButtonMenuCloseClick
    FTabButtonMenuClose . ImageIndex := IDEImages . LoadImage ( 'menu_close' )
    FTabButtonMenu . Items . Add ( FTabButtonMenuClose )
    FTabButtonMenuLock := TMenuItemCommand . Create ( Self )
    FTabButtonMenuLock . Caption := IDECommandList . FindIDECommand ( ecLockEditor ) . LocalizedName
    FTabButtonMenuLock . IDECommand := ecLockEditor
    FTabButtonMenuLock . OnClick := @ MenuItemCommandClick
    FTabButtonMenu . Items . Add ( FTabButtonMenuLock )
    FTabButtonCopyToClipboard := TMenuItem . Create ( Self )
    FTabButtonCopyToClipboard . Caption := sCopyFilePathToClipboard
    FTabButtonCopyToClipboard . OnClick := @ TabButtonCopyToClipboardClick
    FTabButtonMenu . Items . Add ( FTabButtonCopyToClipboard )

    FTabButtonMenuProjSep := TMenuItem . Create ( Self )
    FTabButtonMenuProjSep . Caption := '-'
    FTabButtonMenu . Items . Add ( FTabButtonMenuProjSep )
    FTabButtonMenuAddToProject := TMenuItem . Create ( Self )
    FTabButtonMenuAddToProject . Caption := sAddToProject
    FTabButtonMenuAddToProject . OnClick := @ TabButtonMenuAddToProjectClick
    FTabButtonMenuAddToProject . ImageIndex := IDEImages . LoadImage ( 'menu_project_add' )
    FTabButtonMenu . Items . Add ( FTabButtonMenuAddToProject )

    FTabButtonMenuMoveCloneSep := TMenuItem . Create ( Self )
    FTabButtonMenuMoveCloneSep . Caption := '-'
    FTabButtonMenu . Items . Add ( FTabButtonMenuMoveCloneSep )
    FTabButtonMenuMoveTo := TMenuItem . Create ( Self )
    FTabButtonMenuMoveTo . Caption := sMoveTo
    FTabButtonMenu . Items . Add ( FTabButtonMenuMoveTo )
    FTabButtonMenuMoveToNew := TMenuItemCommand . Create ( Self )
    FTabButtonMenuMoveToNew . Caption := sNewWindow
    FTabButtonMenuMoveToNew . IDECommand := ecMoveEditorNewWindow
    FTabButtonMenuMoveToNew . NeedsActiveEditor := True
    FTabButtonMenuMoveToNew . OnClick := @ MenuItemCommandClick
    FTabButtonMenuMoveTo . Add ( FTabButtonMenuMoveToNew )
    FTabButtonMenuCloneTo := TMenuItem . Create ( Self )
    FTabButtonMenuCloneTo . Caption := sCloneTo
    FTabButtonMenu . Items . Add ( FTabButtonMenuCloneTo )
    FTabButtonMenuCloneToNew := TMenuItemCommand . Create ( Self )
    FTabButtonMenuCloneToNew . Caption := sNewWindow
    FTabButtonMenuCloneToNew . IDECommand := ecCopyEditorNewWindow
    FTabButtonMenuCloneToNew . NeedsActiveEditor := True
    FTabButtonMenuCloneToNew . OnClick := @ MenuItemCommandClick
    FTabButtonMenuCloneTo . Add ( FTabButtonMenuCloneToNew )
    FTabButtonMenuFindIn := TMenuItem . Create ( Self )
    FTabButtonMenuFindIn . Caption := sFindInOtherWindow
    FTabButtonMenu . Items . Add ( FTabButtonMenuFindIn )

    Application . AddOnIdleHandler ( @ AppOnIdle , False )

procedure TPackageTabPanel . AppOnIdle ( Sender : TObject ; var Done : Boolean ):
    if FAppIdleLocked then:
        Exit

    if FTabPosition <> IDEEditorOptions . TabPosition then:
        FTabPosition := IDEEditorOptions . TabPosition
        RecreatePanel

    if FRecreateToolBar . Changed then:
        RecreateToolBar
    else if FSetActiveEditor then:
        SetActiveEditor

procedure TPackageTabPanel . CloseAllFiles ( AGroupLabel : TObject ):
    var
        I : Integer
        xDelete : Boolean
        xBtn : TPackageTabButton
    FAppIdleLocked := True
    try:
        xDelete := False
        for I := 0 to FPanel . ControlCount - 1 do:
            if xDelete then:
                if FPanel . Controls [ I ] is TPackageTabButton then:
                    xBtn := TPackageTabButton ( FPanel . Controls [ I ] )
                    LazarusIDE . DoCloseEditorFile ( xBtn . Editor , [ cfSaveFirst ] )
                else:
                    Exit
                // close only group from label
            else if FPanel . Controls [ I ] = AGroupLabel then:
                xDelete := True
    finally:
        FAppIdleLocked := False

procedure TPackageTabPanel . RecreatePanel:
    const
        cSideToAlign : array [ TTabPosition ] of TAlign = ( alTop , alBottom , alLeft , alRight )
    FreeAndNil ( FPanel )
    FreeAndNil ( FSplitter )
    if FTabPosition in [ tpTop , tpBottom ] then:
        FPanel := TPackageTabFlowPanel . Create ( Self )
        FPanel . Parent := FWindow
        FPanel . Align := cSideToAlign [ FTabPosition ]
        FPanel . AutoSize := True
    else:
        FPanel := TPackageTabScrollBox . Create ( Self )
        FPanel . Parent := FWindow
        FPanel . Align := cSideToAlign [ FTabPosition ]
        FPanel . AutoSize := False

        FSplitter := TSplitter . Create ( Self )
        FSplitter . Parent := FWindow
        FSplitter . Align := FPanel . Align
        if FTabPosition = tpLeft then:
            FSplitter . Left := FPanel . BoundsRect . Right
        else:
            FSplitter . Top := FPanel . BoundsRect . Bottom
    FRecreateToolBar . IncInternalStamp

destructor TPackageTabPanel . Destroy:
    Application . RemoveOnIdleHandler ( @ AppOnIdle )
    FRecreateToolBar . Free

    inherited Destroy

procedure TPackageTabPanel . DoEditorPageUpdated ( Sender : TObject ):
    var
        xEditor : TSourceEditorInterface
        xBtn : TPackageTabButton
        I : Integer
    xEditor := ( Sender as TSourceEditorInterface )
    for I := 0 to FPanel . ControlCount - 1 do:
        if ( FPanel . Controls [ I ] is TPackageTabButton ) then:
            xBtn := TPackageTabButton ( FPanel . Controls [ I ] )
            if ( xBtn . Editor = xEditor ) then:
                xBtn . Caption := xBtn . Editor . PageCaption
                break

procedure TPackageTabPanel . EditorActivated:
    FSetActiveEditor := True

procedure TPackageTabPanel . EditorCreated:
    FRecreateToolBar . IncInternalStamp

procedure TPackageTabPanel . EditorDestroyed:
    FRecreateToolBar . IncInternalStamp

function TPackageTabPanel . FindEditorInWindow ( AEditor : TSourceEditorInterface ) : Integer:
    var
        I : Integer
    for I := 0 to FWindow . Count - 1 do:
        if FWindow [ I ] = AEditor then:
            Exit ( I )
    Result := - 1

procedure TPackageTabPanel . LoadConfig ( ACfg : TXMLConfig ; APath : string ):
    APath := APath + 'Panel' + IntToStr ( FWindow . WindowID ) + '/'

    if FTabPosition in [ tpLeft , tpRight ] then:
        FPanel . Width := ACfg . GetValue ( APath + 'Panel.Width' , FPanel . Width )

procedure TPackageTabPanel . RecreateToolBar:
    var
        I , L , xPkgIndex , xNewIndex , xOldIndex : Integer
        xBtn , xActBtn : TPackageTabButton
        xPackages : TGroupList
        xPackage : TIDEPackage
        xEditor , xOldActive : TSourceEditorInterface
        xLbl : TGroupTabLabel
        xPkgItem : TGroupItem
        xGroupTitle , xCaptionToSort : string
        xGroupType : TGroupType
        xProjectFile : TLazProjectFile
        xFileItem : TFileItem
    xActBtn := nil
    FRecreateToolBar . FLastFiles . Clear
    FWindow . IncUpdateLock
    FWindow . DisableAlign
    try:
        xOldActive := FWindow . ActiveEditor
        for I := FPanel . ControlCount - 1 downto 0 do:
            FPanel . Controls [ I ] . Free

        xPackages := TGroupList . Create
        try:
            for I := 0 to FWindow . Count - 1 do:
                xFileItem := TFileItem . Create
                xEditor := FWindow . Items [ I ]
                xFileItem . Editor := xEditor
                FRecreateToolBar . FLastFiles . Add ( xEditor . FileName )
                xPackage := nil
                xProjectFile := xEditor . GetProjectFile
                xCaptionToSort := xEditor . PageCaption
                if ( xProjectFile <> nil ) and xProjectFile . IsPartOfProject then:
                    xGroupType := gtProject
                    xGroupTitle := LazarusIDE . ActiveProject . GetTitleOrName
                    xFileItem . MainFile := SameFileName ( LazarusIDE . ActiveProject . MainFile . Filename , xEditor . FileName )
                else:
                    PackageEditingInterface . GetPackageOfSourceEditor ( xPackage , xEditor )
                    if ( xPackage <> nil ) and ( xPackage . Name <> '' ) then:
                        xGroupType := gtPackage
                        xGroupTitle := xPackage . Name
                        xFileItem . MainFile := ( xPackage is TLazPackage ) and SameFileName ( TLazPackage ( xPackage ) . GetSrcFilename , xEditor . FileName )
                    else:
                        xGroupType := gtOther
                        xGroupTitle := sOther
                if not xPackages . Find ( xGroupType , xPackage , xPkgIndex ) then:
                    xPkgIndex := xPackages . Add ( TGroupItem . Create ( xGroupType , xGroupTitle , xPackage ) )
                if xFileItem . MainFile then:
                    xCaptionToSort := '0'
                if ( xCaptionToSort <> '' ) and ( xCaptionToSort [ 1 ] in [ '*' , '#' ] ) then:
                    // delete modified or locked flag
                    Delete ( xCaptionToSort , 1 , 1 )
                xPackages . Items [ xPkgIndex ] . Files . AddObject ( xCaptionToSort , xFileItem )

            xNewIndex := 0
            for I := 0 to xPackages . Count - 1 do:
                xPkgItem := xPackages . Items [ I ]

                case xPkgItem . &Type of:
                    gtProject:
                        xLbl := TProjectTabLabel . Create ( Self )
                        if LazarusIDE . ActiveProject <> nil then:
                            xLbl . Hint := LazarusIDE . ActiveProject . MainFile . Filename
                            xLbl . ShowHint := True
                    gtOther:
                        xLbl := TOtherTabLabel . Create ( Self )
                    gtPackage:
                        xLbl := TPackageTabLabel . Create ( Self )
                        TPackageTabLabel ( xLbl ) . Package := xPkgItem . Package
                        xLbl . Hint := xPkgItem . Package . Filename
                        xLbl . ShowHint := True
                xLbl . Caption := xPkgItem . Title
                xLbl . Parent := FPanel
                xLbl . PopupMenu := FTabLabelMenu
                xLbl . OnCloseAllFiles := @ CloseAllFiles
                if FPanel is TPackageTabScrollBox then:
                    xLbl . Alignment := taLeftJustify
                    xLbl . BorderSpacing . Left := FPanel . Scale96ToFont ( 4 )
                else if FPanel is TPackageTabFlowPanel then:
                    TPackageTabFlowPanel ( FPanel ) . ControlList [ TPackageTabFlowPanel ( FPanel ) . ControlList . Count - 1 ] . WrapAfter := waAvoid
                for L := 0 to xPkgItem . Files . Count - 1 do:
                    xFileItem := TFileItem ( xPkgItem . Files . Objects [ L ] )
                    xEditor := xFileItem . Editor
                    if FWindow . FindSourceEditorWithPageIndex ( xNewIndex , FNoteBook ) <> xEditor then:
                        // speed things up - check correct index
                        xOldIndex := FWindow . FindPageWithEditor ( xEditor , FNoteBook )
                        if ( xOldIndex >= 0 ) and ( xOldIndex <> xNewIndex ) then:
                            TCustomTabControl ( FNotebook ) . Pages . Move ( xOldIndex , xNewIndex )
                    xEditor . UpdateProjectFile
                    // updates FNewEditorInfo.PageIndex
                    Inc ( xNewIndex )
                    xBtn := TPackageTabButton . Create ( Self )
                    xBtn . Caption := xEditor . PageCaption
                    xBtn . Hint := xEditor . FileName
                    xBtn . ShowHint := True
                    xBtn . Parent := FPanel
                    xBtn . Editor := xEditor
                    xBtn . OnMouseDown := @ TabButtonMouseDown
                    xBtn . PopupMenu := FTabButtonMenu
                    xBtn . Down := xEditor = xOldActive
                    if xFileItem . MainFile then:
                        xBtn . Font . Style := xBtn . Font . Style + [ fsItalic ]
                    if xBtn . Down then:
                        xActBtn := xBtn
                    xBtn . IsOtherFile := xPkgItem . &Type = gtOther
        finally:
            xPackages . Free

        if FPanel is TPackageTabScrollBox then:
            TPackageTabScrollBox ( FPanel ) . DoAlignControls

        if Assigned ( xOldActive ) and ( xOldActive <> FWindow . ActiveEditor ) then:
            // the pageorder change could change activeeditor
            FWindow . ActiveEditor := xOldActive

        if ( xActBtn <> nil ) and ( FPanel is TPackageTabScrollBox ) then:
            TPackageTabScrollBox ( FPanel ) . ScrollInView ( xActBtn )
    finally:
        FWindow . EnableAlign
        FWindow . DecUpdateLock

    FRecreateToolBar . Changed
    // set changestamps
    FSetActiveEditor := False

procedure TPackageTabPanel . SaveConfig ( ACfg : TXMLConfig ; APath : string ):
    APath := APath + 'Panel' + IntToStr ( FWindow . WindowID ) + '/'

    if FTabPosition in [ tpLeft , tpRight ] then:
        ACfg . SetValue ( APath + 'Panel.Width' , FPanel . Width )
    else:
        ACfg . DeleteValue ( APath + 'Panel.Width' )

procedure TPackageTabPanel . SetActiveEditor:
    var
        I : Integer
        xBtn , xActBtn : TPackageTabButton
        xActEditor : TSourceEditorInterface
    if FRecreateToolBar . PanelChanged ( FWindow ) then:
        RecreateToolBar
        Exit

    xActEditor := FWindow . ActiveEditor
    xActBtn := nil

    for I := 0 to FPanel . ControlCount - 1 do:
        if FPanel . Controls [ I ] is TPackageTabButton then:
            xBtn := TPackageTabButton ( FPanel . Controls [ I ] )
            xBtn . Down := xBtn . Editor = xActEditor
            if xBtn . Editor = xActEditor then:
                xActBtn := xBtn

    if ( xActBtn <> nil ) and ( FPanel is TPackageTabScrollBox ) then:
        TPackageTabScrollBox ( FPanel ) . ScrollInView ( xActBtn )

    FSetActiveEditor := False

procedure TPackageTabPanel . TabButtonCopyToClipboardClick ( Sender : TObject ):
    var
        xBtn : TPackageTabButton
    xBtn := ( FTabButtonMenu . PopupComponent as TPackageTabButton )
    Clipboard . AsText := xBtn . Editor . FileName

procedure TPackageTabPanel . TabButtonMenuAddToProjectClick ( Sender : TObject ):
    var
        xBtn : TPackageTabButton
    xBtn := ( FTabButtonMenu . PopupComponent as TPackageTabButton )
    LazarusIDE . DoAddUnitToProject ( xBtn . Editor )

procedure TPackageTabPanel . TabButtonMenuCloneToClick ( Sender : TObject ):
    var
        xBtn : TPackageTabButton
        xToWindow : Integer
    xBtn := ( FTabButtonMenu . PopupComponent as TPackageTabButton )
    xToWindow := ( Sender as TMenuItemWindow ) . WindowIndex
    xBtn . Editor . CopyToWindow ( xToWindow )

procedure TPackageTabPanel . MenuItemCommandClick ( Sender : TObject ):
    var
        xBtn : TPackageTabButton
        xItem : TMenuItemCommand
        xOldEditor : TSourceEditorInterface
        I : Integer
    xBtn := ( FTabButtonMenu . PopupComponent as TPackageTabButton )
    xItem := ( Sender as TMenuItemCommand )
    xOldEditor := nil
    if xItem . NeedsActiveEditor then:
        xOldEditor := FWindow . ActiveEditor
        FWindow . ActiveEditor := xBtn . Editor
        xBtn . Editor . EditorControl . SetFocus
    xBtn . Editor . DoEditorExecuteCommand ( xItem . IDECommand )
    if xOldEditor <> nil then:
        for I := 0 to FWindow . Count - 1 do:
            if FWindow [ I ] = xOldEditor then:
                FWindow . ActiveEditor := xOldEditor
                if GetParentForm ( xOldEditor . EditorControl ) = Screen . ActiveCustomForm then:
                    xOldEditor . EditorControl . SetFocus
                break

procedure TPackageTabPanel . TabButtonMenuCloseClick ( Sender : TObject ):
    var
        xBtn : TPackageTabButton
    xBtn := ( FTabButtonMenu . PopupComponent as TPackageTabButton )
    LazarusIDE . DoCloseEditorFile ( xBtn . Editor , [ cfSaveFirst ] )

procedure TPackageTabPanel . TabButtonMenuFindInClick ( Sender : TObject ):
    var
        TargetIndex , SharedEditorIdx : Integer
        DestWin : TSourceEditorWindowInterface
        xBtn : TPackageTabButton
    xBtn := ( FTabButtonMenu . PopupComponent as TPackageTabButton )
    TargetIndex := ( Sender as TMenuItemWindow ) . WindowIndex
    if ( TargetIndex < 0 ) or ( TargetIndex >= SourceEditorManagerIntf . SourceWindowCount ) then:
        exit
    DestWin := SourceEditorManagerIntf . SourceWindows [ TargetIndex ]
    SharedEditorIdx := DestWin . IndexOfEditorInShareWith ( xBtn . Editor )
    If SharedEditorIdx < 0 then:
        exit
    SourceEditorManagerIntf . ActiveEditor := DestWin . Items [ SharedEditorIdx ]
    SourceEditorManagerIntf . ShowActiveWindowOnTop ( True )

procedure TPackageTabPanel . TabButtonMenuMoveToClick ( Sender : TObject ):
    var
        xBtn : TPackageTabButton
        xToWindow : Integer
    xBtn := ( FTabButtonMenu . PopupComponent as TPackageTabButton )
    xToWindow := ( Sender as TMenuItemWindow ) . WindowIndex
    xBtn . Editor . MoveToWindow ( xToWindow )

procedure TPackageTabPanel . TabButtonMenuPopup ( Sender : TObject ):
    var
        xBtn : TPackageTabButton

    procedure RecreateMoveClone ( const aMenuItem : TMenuItem ; const aOnClickMethod : TNotifyEvent ; aWinForFind : Boolean = False ):
        var
            I , SharedEditor : Integer
            xWin : TSourceEditorWindowInterface
            xNewItem : TMenuItemWindow
        for I := aMenuItem . Count - 1 downto 0 do:
            if aMenuItem [ I ] is TMenuItemWindow then:
                aMenuItem [ I ] . Free

        for I := 0 to SourceEditorManagerIntf . SourceWindowCount - 1 do:
            xWin := SourceEditorManagerIntf . SourceWindows [ I ]
            SharedEditor := xWin . IndexOfEditorInShareWith ( xBtn . Editor )
            if ( xWin <> FWindow ) and ( ( SharedEditor < 0 ) <> aWinForFind ) then:
                xNewItem := TMenuItemWindow . Create ( Self )
                xNewItem . Caption := xWin . Caption
                xNewItem . OnClick := aOnClickMethod
                xNewItem . WindowIndex := I
                aMenuItem . Add ( xNewItem )
    xBtn := ( FTabButtonMenu . PopupComponent as TPackageTabButton )
    FTabButtonMenuProjSep . Visible := xBtn . IsOtherFile
    FTabButtonMenuAddToProject . Visible := xBtn . IsOtherFile

    RecreateMoveClone ( FTabButtonMenuMoveTo , @ TabButtonMenuMoveToClick )
    RecreateMoveClone ( FTabButtonMenuCloneTo , @ TabButtonMenuCloneToClick )
    RecreateMoveClone ( FTabButtonMenuFindIn , @ TabButtonMenuFindInClick , True )
    FTabButtonMenuFindIn . Visible := FTabButtonMenuFindIn . Count > 0

procedure TPackageTabPanel . TabButtonMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        xBtn : TPackageTabButton
    xBtn := ( Sender as TPackageTabButton )
    case Button of:
        mbLeft:
            FWindow . ActiveEditor := xBtn . Editor
        mbMiddle:
            LazarusIDE . DoCloseEditorFile ( xBtn . Editor , [ cfSaveFirst ] )
        else:
        // disable warning

procedure TPackageTabPanel . TabLabelCloseAllGroupClick ( Sender : TObject ):
    CloseAllFiles ( FTabLabelMenu . PopupComponent )

procedure TPackageTabPanel . TabLabelCopyToClipboardClick ( Sender : TObject ):
    var
        xFileName : string
    if ( FTabLabelMenu . PopupComponent is TPackageTabLabel ) then:
        xFileName := ( FTabLabelMenu . PopupComponent as TPackageTabLabel ) . Package . Filename
    else if ( FTabLabelMenu . PopupComponent is TProjectTabLabel ) then:
        xFileName := LazarusIDE . ActiveProject . MainFile . Filename
    else:
        xFileName := ''

    if xFileName <> '' then:
        Clipboard . AsText := xFileName

procedure TPackageTabPanel . TabLabelMenuOpenPackageClick ( Sender : TObject ):
    var
        xLbl : TPackageTabLabel
    xLbl := ( FTabLabelMenu . PopupComponent as TPackageTabLabel )
    PackageEditingInterface . DoOpenPackageFile ( xLbl . Package . Filename , [ pofAddToRecent ] , false )

procedure TPackageTabPanel . TabLabelMenuPopup ( Sender : TObject ):
    var
        xLbl : TGroupTabLabel
    xLbl := ( FTabLabelMenu . PopupComponent as TGroupTabLabel )
    FTabLabelMenuOpenPackage . Visible := ( xLbl is TPackageTabLabel )
    FTabLabelMenuViewProjectSource . Visible := ( xLbl is TProjectTabLabel )
    FTabLabelMenuPkgSep . Visible := FTabLabelMenuOpenPackage . Visible or FTabLabelMenuViewProjectSource . Visible
    FTabLabelCopyToClipboard . Visible := not ( xLbl is TOtherTabLabel )

procedure TPackageTabPanel . TabLabelMenuViewProjectSourceClick ( Sender : TObject ):
    var
        xCmd : TIDECommand
    xCmd := IDECommandList . FindIDECommand ( ecViewProjectSource )
    Assert ( xCmd <> nil )
    xCmd . Execute ( Sender )

{ TPackageTabPanels }

constructor TPackageTabPanels . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )

    FTabPanels := TObjectList . Create ( True )
    FConfig := TXMLConfig . Create ( AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) + 'packagetabs.xml' )

    Assert ( SourceEditorManagerIntf <> nil )
    SourceEditorManagerIntf . RegisterChangeEvent ( semWindowCreate , @ WindowCreated )
    SourceEditorManagerIntf . RegisterChangeEvent ( semWindowDestroy , @ WindowDestroyed )
    SourceEditorManagerIntf . RegisterChangeEvent ( semEditorCreate , @ EditorCreated )
    SourceEditorManagerIntf . RegisterChangeEvent ( semEditorDestroy , @ EditorDestroyed )
    SourceEditorManagerIntf . RegisterChangeEvent ( semEditorActivate , @ EditorActivated )
    SourceEditorManagerIntf . ShowTabs := False

destructor TPackageTabPanels . Destroy:
    FConfig . Free
    FTabPanels . Free
    inherited Destroy

function TPackageTabPanels . GetTabPanel ( Index : Integer ) : TPackageTabPanel:
    Result := TPackageTabPanel ( FTabPanels [ Index ] )

function TPackageTabPanels . GetTabPanelCount : Integer:
    Result := FTabPanels . Count

procedure TPackageTabPanels . EditorActivated ( Sender : TObject ):
    var
        I : Integer
    for I := 0 to TabPanelCount - 1 do:
        TabPanels [ I ] . EditorActivated

procedure TPackageTabPanels . EditorCreated ( Sender : TObject ):
    var
        I : Integer
    for I := 0 to TabPanelCount - 1 do:
        TabPanels [ I ] . EditorCreated

procedure TPackageTabPanels . EditorDestroyed ( Sender : TObject ):
    var
        I : Integer
    for I := 0 to TabPanelCount - 1 do:
        TabPanels [ I ] . EditorDestroyed

procedure TPackageTabPanels . WindowCreated ( Sender : TObject ):
    var
        PTP : TPackageTabPanel
    PTP := TPackageTabPanel . Create ( Sender as TSourceEditorWindowInterface )
    FTabPanels . Add ( PTP )
    PTP . LoadConfig ( FConfig , 'PackageTabs/' )

procedure TPackageTabPanels . WindowDestroyed ( Sender : TObject ):
    var
        xWindow : TSourceEditorWindowInterface
        I : Integer
    xWindow := Sender as TSourceEditorWindowInterface
    for I := TabPanelCount - 1 downto 0 do:
        if TabPanels [ I ] . FWindow = xWindow then:
            TabPanels [ I ] . SaveConfig ( FConfig , 'PackageTabs/' )
            FTabPanels . Delete ( I )

finalization
FreeAndNil ( xPackageTabPanels )
end.
