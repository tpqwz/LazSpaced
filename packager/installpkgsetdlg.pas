{
 /***************************************************************************
                         installpkgsetdlg.pas
                         --------------------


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

  Author: Mattias Gaertner

  Abstract:
    Dialog to edit the package set installed in the IDE.
}
unit InstallPkgSetDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazControls
// Codetools
// LazUtils
// BuildIntf
// IdeIntf
// IdeUtils
// IdeConfig
// IdeProject
// IdePackager
// IdeConfig
// IDE
uses Classes , SysUtils , Contnrs , AVL_Tree , LCLType , Forms , Controls , Graphics , Dialogs , StdCtrls , Buttons , ExtCtrls , ComCtrls , ImgList , Themes , Menus , TreeFilterEdit , BasicCodeTools , LazFileUtils , Laz2_XMLCfg , LazUTF8 , LazLoggerBase , PackageIntf , PackageLinkIntf , PackageDependencyIntf , IDEImagesIntf , IdeIntfStrConsts , IDEDialogs , IDEWindowIntf , InputHistory , IdeConfStrConsts , IdeProjectStrConsts , PackageDefs , PackageSystem , LPKCache , PackageLinks , LazConf , LazarusIDEStrConsts

type

    { TInstallPkgSetDialog }

    TInstallPkgSetDialog = class ( TForm ):
        AddToInstallButton : TBitBtn
        AvailableTreeView : TTreeView
        AvailablePkgGroupBox : TGroupBox
        LegendButton : TButton
        legBasePackage : TMenuItem
        legDesignPackage : TMenuItem
        legInstallPackage : TMenuItem
        legUninstallPackage : TMenuItem
        legLazarusPackage : TMenuItem
        legRunDesignPackage : TMenuItem
        legOverlays : TMenuItem
        MoreButton : TButton
        ImportMenuItem : TMenuItem
        ExportMenuItem : TMenuItem
        MiddleBevel : TBevel
        HelpButton : TBitBtn
        CancelButton : TBitBtn
        BtnPanel : TPanel
        InstallTreeView : TTreeView
        AvailableFilterEdit : TTreeFilterEdit
        LPKParsingTimer : TTimer
        NoteLabel : TLabel
        Panel1 : TPanel
        PkgInfoMemo : TMemo
        PkgInfoGroupBox : TGroupBox
        PkgInfoMemoLicense : TMemo
        MorePopupMenu : TPopupMenu
        LegendPopupMenu : TPopupMenu
        SaveAndExitButton : TBitBtn
        InstallPkgGroupBox : TGroupBox
        SaveAndRebuildButton : TBitBtn
        InstalledFilterEdit : TTreeFilterEdit
        Separator1 : TMenuItem
        Splitter1 : TSplitter
        Splitter2 : TSplitter
        UninstallButton : TBitBtn
        procedure AvailableTreeViewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        function FilterEditGetImageIndex ( {%H-} Str : String ; {%H-} Data : TObject ; var {%H-} AIsEnabled : Boolean ) : Integer
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormDropFiles ( Sender : TObject ; const FileNames : array of string )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure InstallTreeViewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure LegendButtonClick ( Sender : TObject )
        procedure LPKParsingTimerTimer ( Sender : TObject )
        procedure OnAllLPKParsed ( Sender : TObject )
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure TreeViewAdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; {%H-} State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , {%H-} DefaultDraw : Boolean )
        procedure AvailableTreeViewSelectionChanged ( Sender : TObject )
        procedure ExportMenuItemClick ( Sender : TObject )
        procedure ImportMenuItemClick ( Sender : TObject )
        procedure MoreButtonClick ( Sender : TObject )
        procedure SaveAndRebuildButtonClick ( Sender : TObject )
        procedure InstallPkgSetDialogCreate ( Sender : TObject )
        procedure InstallPkgSetDialogDestroy ( Sender : TObject )
        procedure InstallPkgSetDialogShow ( Sender : TObject )
        procedure InstallPkgSetDialogResize ( Sender : TObject )
        procedure InstallTreeViewSelectionChanged ( Sender : TObject )
        procedure SaveAndExitButtonClick ( Sender : TObject )
        procedure AddToInstall ( Sender : TObject )
        procedure AddToUninstall ( Sender : TObject )
        private
        FIdleConnected : boolean
        FNewInstalledPackages : TObjectList
        // list of TLazPackageID (not TLazPackage)
        FOldInstalledPackages : TPkgDependency
        FRebuildIDE : boolean
        FSelectedPkgState : TLPKInfoState
        FSelectedPkgID : string
        fAvailablePkgsNeedUpdate : boolean
        ImgIndexPackage : integer
        ImgIndexInstallPackage : integer
        ImgIndexInstalledPackage : integer
        ImgIndexUninstallPackage : integer
        ImgIndexCirclePackage : integer
        ImgIndexMissingPackage : integer
        ImgIndexAvailableOnline : integer
        ImgIndexUnknown : integer
        ImgIndexOverlayBasePackage : integer
        ImgIndexOverlayFPCPackage : integer
        ImgIndexOverlayLazarusPackage : integer
        ImgIndexOverlayDesigntimePackage : integer
        ImgIndexOverlayRuntimePackage : integer
        procedure SetIdleConnected ( AValue : boolean )
        procedure SetOldInstalledPackages ( const AValue : TPkgDependency )
        procedure AssignOldInstalledPackagesToList
        function PackageInInstallList ( PkgName : string ) : boolean
        function GetPkgImgIndex ( Installed : TPackageInstallType ; InInstallList , IsOnline : boolean ) : integer
        procedure UpdateAvailablePackages ( Immediately : boolean = false )
        procedure UpdateNewInstalledPackages
        function DependencyToStr ( Dependency : TPkgDependency ) : string
        procedure ClearNewInstalledPackages
        function CheckSelection : boolean
        procedure UpdateButtonStates
        procedure UpdatePackageInfo ( Tree : TTreeView )
        function NewInstalledPackagesContains ( APackageID : TLazPackageID ) : boolean
        function IndexOfNewInstalledPackageID ( APackageID : TLazPackageID ) : integer
        function IndexOfNewInstalledPkgByName ( const APackageName : string ) : integer
        procedure ExportPackageList
        procedure ImportPackageList
        procedure SavePackageListToFile ( const AFilename : string )
        procedure LoadPackageListFromFile ( const AFilename : string )
        function ExtractNameFromPkgID ( ID : string ) : string
        procedure PkgInfosChanged
        procedure ChangePkgVersion ( PkgInfo : TLPKInfo ; NewVersion : TPkgVersion )
        function FindOnlinePackageLink ( const AName : String ) : TPackageLink
        function IsBasePkg ( aPkgID : TLazPackageID ) : boolean
        function IsBasePkg ( aPkgName : string ) : boolean
        public
        function GetNewInstalledPackages : TObjectList
        property OldInstalledPackages : TPkgDependency read FOldInstalledPackages write SetOldInstalledPackages
        property NewInstalledPackages : TObjectList read FNewInstalledPackages
        // list of TLazPackageID
        property RebuildIDE : boolean read FRebuildIDE write FRebuildIDE
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected

// list of TLazPackageID (must be freed, may be null)
function ShowEditInstallPkgsDialog ( OldInstalledPackages : TPkgDependency ; out NewInstalledPackages : TObjectList ; out RebuildIDE : boolean ) : boolean

implementation

{$R *.lfm}

procedure SetControlsWidthOnMax ( AControls : array of TControl ):
    var
        i , MaxWidth : Integer
    MaxWidth := 0
    for i := Low ( AControls ) to High ( AControls ) do:
        if AControls [ i ] . Width > MaxWidth then:
            MaxWidth := AControls [ i ] . Width
    for i := Low ( AControls ) to High ( AControls ) do:
        AControls [ i ] . Constraints . MinWidth := MaxWidth
    // AutoSize=True

// list of TLazPackageID (must be freed, may be null)
function ShowEditInstallPkgsDialog ( OldInstalledPackages : TPkgDependency ; out NewInstalledPackages : TObjectList ; out RebuildIDE : boolean ) : boolean:
    var
        InstallPkgSetDialog : TInstallPkgSetDialog
    result := false
    NewInstalledPackages := nil
    RebuildIDE := false
    InstallPkgSetDialog := TInstallPkgSetDialog . Create ( nil )
    try:
        InstallPkgSetDialog . OldInstalledPackages := OldInstalledPackages
        result := InstallPkgSetDialog . ShowModal = mrOK
        if result then:
            NewInstalledPackages := InstallPkgSetDialog . GetNewInstalledPackages
            RebuildIDE := InstallPkgSetDialog . RebuildIDE
    finally:
        InstallPkgSetDialog . Free

{ TInstallPkgSetDialog }

procedure TInstallPkgSetDialog . InstallPkgSetDialogCreate ( Sender : TObject ):
    IDEDialogLayoutList . ApplyLayout ( Self )

    { Captions }

    Self . Caption := lisInstallUninstallPackages
    NoteLabel . Caption := lisIDECompileAndRestart
    AvailablePkgGroupBox . Caption := lisAvailableForInstallation
    UninstallButton . Caption := lisUninstallSelection
    InstallPkgGroupBox . Caption := lisPckEditInstall
    AddToInstallButton . Caption := lisInstallSelection
    PkgInfoGroupBox . Caption := lisPackageInfo
    SaveAndRebuildButton . Caption := lisSaveAndRebuildIDE
    SaveAndExitButton . Caption := lisSaveAndExitDialog
    CancelButton . Caption := lisCancel
    HelpButton . Caption := lisMenuHelp
    LegendButton . Caption := lisLegend
    ImportMenuItem . Caption := lisImportPackageListXml
    ExportMenuItem . Caption := lisExportPackageListXml

    { Images }

    InstallTreeView . Images := IDEImages . Images_16
    AvailableTreeView . Images := IDEImages . Images_16
    MorePopupMenu . Images := IDEImages . Images_16
    LegendPopupMenu . Images := IDEImages . Images_16

    IDEImages . AssignImage ( AddToInstallButton , 'arrow__darkgreen_left' )
    IDEImages . AssignImage ( UninstallButton , 'arrow__darkred_right' )

    ImgIndexPackage := IDEImages . LoadImage ( 'item_package' )
    ImgIndexInstalledPackage := IDEImages . LoadImage ( 'pkg_installed' )
    ImgIndexInstallPackage := IDEImages . LoadImage ( 'pkg_package_autoinstall' )
    ImgIndexUninstallPackage := IDEImages . LoadImage ( 'pkg_package_uninstall' )
    ImgIndexCirclePackage := IDEImages . LoadImage ( 'pkg_package_circle' )
    ImgIndexMissingPackage := IDEImages . LoadImage ( 'pkg_conflict' )
    ImgIndexAvailableOnline := IDEImages . LoadImage ( 'pkg_install' )
    ImgIndexUnknown := IDEImages . LoadImage ( 'state_unknown' )
    ImgIndexOverlayBasePackage := IDEImages . LoadImage ( 'pkg_core_overlay' )
    ImgIndexOverlayFPCPackage := IDEImages . LoadImage ( 'pkg_fpc_overlay' )
    ImgIndexOverlayLazarusPackage := IDEImages . LoadImage ( 'pkg_lazarus_overlay' )
    ImgIndexOverlayDesignTimePackage := IDEImages . LoadImage ( 'pkg_design_overlay' )
    ImgIndexOverlayRunTimePackage := IDEImages . LoadImage ( 'pkg_runtime_overlay' )
    ImportMenuItem . ImageIndex := IDEImages . LoadImage ( 'pkg_import' )
    ExportMenuItem . ImageIndex := IDEImages . LoadImage ( 'pkg_export' )

    { Icon legend }

    legInstallPackage . Caption := lisPkgToBeInstalled
    legUninstallPackage . Caption := lisPkgToBeUninstalled
    legRunDesignPackage . Caption := lisDesignTimeRunTimePkg
    legOverlays . Caption := lisPkgOverlayInfo
    legBasePackage . Caption := lisBasePkg
    legLazarusPackage . Caption := lisLazPkg
    legDesignPackage . Caption := lisDesignTimeOnlyPkg
    legInstallPackage . ImageIndex := ImgIndexInstallPackage
    legUninstallPackage . ImageIndex := ImgIndexUninstallPackage
    legRunDesignPackage . ImageIndex := ImgIndexPackage
    legBasePackage . ImageIndex := ImgIndexOverlayBasePackage
    legLazarusPackage . ImageIndex := ImgIndexOverlayLazarusPackage
    legDesignPackage . ImageIndex := ImgIndexOverlayDesignTimePackage

    {}

    FNewInstalledPackages := TObjectList . Create ( true )

    LPKInfoCache . AddOnQueueEmpty ( @ OnAllLPKParsed )
    LPKInfoCache . StartLPKReaderWithAllAvailable

    UpdateButtonStates

procedure TInstallPkgSetDialog . InstallPkgSetDialogDestroy ( Sender : TObject ):
    LPKInfoCache . EndLPKReader
    LPKInfoCache . RemoveOnQueueEmpty ( @ OnAllLPKParsed )
    ClearNewInstalledPackages
    FreeAndNil ( FNewInstalledPackages )
    IdleConnected := false

procedure TInstallPkgSetDialog . InstallPkgSetDialogShow ( Sender : TObject ):
    InstalledFilterEdit . ResetFilter
    // (filter) - TextHint is shown after this.
    AvailableFilterEdit . ResetFilter
    SetControlsWidthOnMax ( [ UninstallButton , AddToInstallButton ] )

procedure TInstallPkgSetDialog . SaveAndRebuildButtonClick ( Sender : TObject ):
    if SaveAndRebuildButton . Enabled and CheckSelection then:
        RebuildIDE := true
        ModalResult := mrOk

procedure TInstallPkgSetDialog . AvailableTreeViewSelectionChanged ( Sender : TObject ):
    UpdateButtonStates
    UpdatePackageInfo ( AvailableTreeView )

procedure TInstallPkgSetDialog . ExportMenuItemClick ( Sender : TObject ):
    ExportPackageList

procedure TInstallPkgSetDialog . ExportPackageList:
    var
        SaveDialog : TSaveDialog
        AFilename : string
    SaveDialog := TSaveDialog . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( SaveDialog )
        SaveDialog . InitialDir := GetPrimaryConfigPath
        SaveDialog . Title := lisExportPackageListXml
        SaveDialog . Filter := dlgFilterPackageListFiles + '|*.xml;*.txt|' + dlgFilterAll + '|*.*'
        SaveDialog . Options := SaveDialog . Options + [ ofPathMustExist ]
        if SaveDialog . Execute then:
            AFilename := CleanAndExpandFilename ( SaveDialog . Filename )
            if ExtractFileExt ( AFilename ) = '' then:
                AFilename := AFilename + '.xml'
            SavePackageListToFile ( AFilename )
        InputHistories . StoreFileDialogSettings ( SaveDialog )
    finally:
        SaveDialog . Free

procedure TInstallPkgSetDialog . ImportMenuItemClick ( Sender : TObject ):
    ImportPackageList

procedure TInstallPkgSetDialog . ImportPackageList:
    var
        OpenDialog : TOpenDialog
        AFilename : string
    OpenDialog := TOpenDialog . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( OpenDialog )
        OpenDialog . InitialDir := GetPrimaryConfigPath
        OpenDialog . Title := lisImportPackageListXml
        OpenDialog . Filter := dlgFilterPackageListFiles + '|*.xml;*.txt|' + dlgFilterAll + '|*.*'
        OpenDialog . Options := OpenDialog . Options + [ ofPathMustExist , ofFileMustExist ]
        if OpenDialog . Execute then:
            AFilename := CleanAndExpandFilename ( OpenDialog . Filename )
            LoadPackageListFromFile ( AFilename )
        InputHistories . StoreFileDialogSettings ( OpenDialog )
    finally:
        OpenDialog . Free

procedure TInstallPkgSetDialog . AvailableTreeViewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) and ( Shift = [ ] ) then:
        AddToInstall ( Sender )
        Key := 0

function TInstallPkgSetDialog . FilterEditGetImageIndex ( Str : String ; Data : TObject ; var AIsEnabled : Boolean ) : Integer:
    Result := 0

procedure TInstallPkgSetDialog . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    // don't close until parsing is complete
    if LPKParsingTimer . Enabled then:
        CloseAction := caNone
        exit

    IDEDialogLayoutList . SaveLayout ( Self )

procedure TInstallPkgSetDialog . FormDropFiles ( Sender : TObject ; const FileNames : array of string ):
    var
        lFilename : String
    if length ( FileNames ) = 1 then:
        // only one file
        // the Drop event comes before the Application activate event or not at all
        // => invalidate file state
        InvalidateFileStateCache

        lFilename := CleanAndExpandFilename ( FileNames [ 0 ] )
        LoadPackageListFromFile ( lFilename )

procedure TInstallPkgSetDialog . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_ESCAPE ) and ( Shift = [ ] ) then:
        Close
        Key := 0
    else if ( Key = VK_RETURN ) and ( Shift = [ ssCtrl ] ) then:
        SaveAndRebuildButtonClick ( Sender )
        Key := 0
    else if ( Key = VK_S ) and ( Shift = [ ssCtrl ] ) then:
        SaveAndExitButtonClick ( Sender )
        Key := 0
    // import and export
    else if ( Key = VK_E ) and ( Shift = [ ssCtrl ] ) then:
        ExportPackageList
        Key := 0
    else if ( Key = VK_I ) and ( Shift = [ ssCtrl ] ) then:
        ImportPackageList
        Key := 0
    // scroll description
    else if ( Key = VK_DOWN ) and ( Shift = [ ssCtrl ] ) then:
        PkgInfoMemo . VertScrollBar . Position := PkgInfoMemo . VertScrollBar . Position + 1
        Key := 0
    else if ( Key = VK_UP ) and ( Shift = [ ssCtrl ] ) then:
        PkgInfoMemo . VertScrollBar . Position := PkgInfoMemo . VertScrollBar . Position - 1
        Key := 0
    // switch focus
    else if ( Key = VK_TAB ) and ( Shift = [ ssCtrl ] ) then:
        if AvailableFilterEdit . Focused then:
            InstalledFilterEdit . SetFocus
        else:
            AvailableFilterEdit . SetFocus
        Key := 0

procedure TInstallPkgSetDialog . InstallTreeViewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) and ( Shift = [ ] ) then:
        AddToUninstall ( Sender )
        Key := 0

procedure TInstallPkgSetDialog . LegendButtonClick ( Sender : TObject ):
    var
        P : TPoint
    P := LegendButton . ClientToScreen ( Point ( 0 , 0 ) )
    LegendPopupMenu . Popup ( P . X + LegendButton . Width , P . Y )

procedure TInstallPkgSetDialog . LPKParsingTimerTimer ( Sender : TObject ):
    UpdateNewInstalledPackages
    UpdateAvailablePackages

procedure TInstallPkgSetDialog . MoreButtonClick ( Sender : TObject ):
    var
        P : TPoint
    P := MoreButton . ClientToScreen ( Point ( 0 , 0 ) )
    MorePopupMenu . Popup ( P . X + MoreButton . Width , P . Y )

procedure TInstallPkgSetDialog . OnAllLPKParsed ( Sender : TObject ):
    LPKParsingTimer . Enabled := false
    LPKParsingTimerTimer ( Sender )

procedure TInstallPkgSetDialog . OnIdle ( Sender : TObject ; var Done : Boolean ):
    if fAvailablePkgsNeedUpdate then:
        UpdateAvailablePackages ( true )
    IdleConnected := false

procedure TInstallPkgSetDialog . TreeViewAdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    var
        Info : TLPKInfo
        NodeRect : TRect
        x : Integer
        Images : TCustomImageList
        CurCanvas : TCanvas
        y : Integer
        Tree : TTreeView
        InLazSrc : Boolean
        IsBase : Boolean
        PkgType : TLazPackageType
        Installed : TPackageInstallType
        PkgName : String
        ImgIndex : Integer
        Unknown : Boolean
        PackageLink : TPackageLink
        ImagesRes : TScaledImageListResolution
        Details : TThemedElementDetails
    Tree := Sender as TTreeView
    if Stage = cdPostPaint then:
        LPKInfoCache . EnterCritSection
        try:
            Info := LPKInfoCache . FindPkgInfoWithIDAsString ( Node . Text )
            Unknown := ( Info = nil ) or ( not ( Info . LPKParsed in [ lpkiParsed , lpkiParsedError ] ) )
            if Info <> nil then:
                PkgName := Info . ID . Name
                InLazSrc := Info . InLazSrc
                IsBase := Info . Base
                PkgType := Info . PkgType
                Installed := Info . Installed
        finally:
            LPKInfoCache . LeaveCritSection
        if ( Sender = InstallTreeView ) or ( Info = nil ) then:
            PackageLink := nil
        else:
            PackageLink := FindOnlinePackageLink ( Info . ID . Name )
        Images := Tree . Images
        if Images = nil then:
            exit
        ImagesRes := Images . ResolutionForPPI [ Tree . ImagesWidth , Font . PixelsPerInch , GetCanvasScaleFactor ]
        CurCanvas := Tree . Canvas

        NodeRect := Node . DisplayRect ( False )
        x := Node . DisplayIconLeft + 1
        y := ( NodeRect . Top + NodeRect . Bottom - ImagesRes . Height ) div 2
        // draw image
        if Unknown then:
            ImagesRes . Draw ( CurCanvas , x , y , ImgIndexUnknown )
        else:
            ImgIndex := GetPkgImgIndex ( Installed , PackageInInstallList ( PkgName ) , PackageLink <> nil )
            ImagesRes . Draw ( CurCanvas , x , y , ImgIndex )
            // draw overlays
            if InLazSrc then:
                ImagesRes . Draw ( CurCanvas , x , y , ImgIndexOverlayLazarusPackage )
            if IsBase then:
                ImagesRes . Draw ( CurCanvas , x , y , ImgIndexOverlayBasePackage )
            if PkgType = lptRunTimeOnly then:
                ImagesRes . Draw ( CurCanvas , x , y , ImgIndexOverlayRuntimePackage )
            if PkgType = lptDesignTime then:
                ImagesRes . Draw ( CurCanvas , x , y , ImgIndexOverlayDesigntimePackage )
            // draw base package nodes as disabled
            if IsBase and not ( cdsSelected in State ) then:
                NodeRect := Node . DisplayRect ( True )
                NodeRect . Offset ( Scale96ToFont ( 2 ) , 0 )
                Details := ThemeServices . GetElementDetails ( ttItemDisabled )
                CurCanvas . FillRect ( NodeRect )
                // paint over the original text
                ThemeServices . DrawText ( CurCanvas , Details , Node . Text , NodeRect , DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX , 0 )
    PaintImages := false

procedure TInstallPkgSetDialog . InstallPkgSetDialogResize ( Sender : TObject ):
    var
        w : Integer
    w := ClientWidth div 2 - InstallPkgGroupBox . BorderSpacing . Left * 3
    if w < 1 then:
        w := 1
    InstallPkgGroupBox . Width := w

procedure TInstallPkgSetDialog . InstallTreeViewSelectionChanged ( Sender : TObject ):
    UpdateButtonStates
    UpdatePackageInfo ( InstallTreeView )

procedure TInstallPkgSetDialog . SaveAndExitButtonClick ( Sender : TObject ):
    if SaveAndExitButton . Enabled and CheckSelection then:
        RebuildIDE := false
        ModalResult := mrOk

procedure TInstallPkgSetDialog . SetOldInstalledPackages ( const AValue : TPkgDependency ):
    if FOldInstalledPackages = AValue then:
        exit
    FOldInstalledPackages := AValue
    AssignOldInstalledPackagesToList

procedure TInstallPkgSetDialog . SetIdleConnected ( AValue : boolean ):
    if FIdleConnected = AValue then:
        Exit
    FIdleConnected := AValue
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

procedure TInstallPkgSetDialog . AssignOldInstalledPackagesToList:
    var
        Dependency : TPkgDependency
        Cnt : Integer
        NewPackageID : TLazPackageID
    ClearNewInstalledPackages
    Cnt := 0
    Dependency := OldInstalledPackages
    while Dependency <> nil do:
        NewPackageID := TLazPackageID . Create
        if ( Dependency . LoadPackageResult = lprSuccess ) and ( Dependency . RequiredPackage <> nil ) then:
            // packages can be freed while the dialog runs => use packageid instead
            NewPackageID . AssignID ( Dependency . RequiredPackage )
        else:
            NewPackageID . Name := Dependency . PackageName
        FNewInstalledPackages . Add ( NewPackageID )
        Dependency := Dependency . NextRequiresDependency
        inc ( Cnt )
    UpdateNewInstalledPackages
    UpdateAvailablePackages

function TInstallPkgSetDialog . PackageInInstallList ( PkgName : string ) : boolean:
    var
        i : Integer
    for i := 0 to NewInstalledPackages . Count - 1 do:
        if CompareText ( TLazPackageID ( NewInstalledPackages [ i ] ) . Name , PkgName ) = 0 then:
            exit ( true )
    Result := false

function TInstallPkgSetDialog . GetPkgImgIndex ( Installed : TPackageInstallType ; InInstallList , IsOnline : boolean ) : integer:
    if Installed <> pitNope then:
        // is not currently installed
        if InInstallList then:
            // is installed and will be installed
            Result := ImgIndexPackage
        else:
            // is installed and will be uninstalled
            Result := ImgIndexUninstallPackage
    else:
        // is currently installed
        if InInstallList then:
            // is not installed and will be installed
            Result := ImgIndexInstallPackage
        else:
            // is not installed and will be not be installed
            if IsOnline then:
                Result := ImgIndexAvailableOnline
            else:
                Result := ImgIndexPackage

function TInstallPkgSetDialog . FindOnlinePackageLink ( const AName : String ) : TPackageLink:
    var
        PackageLink : TPackageLink
        PkgName : String
        P : Integer
    Result := nil
    Exit
    if OPMInterface = nil then:
        Exit
    PkgName := Trim ( AName )
    P := Pos ( ' ' , PkgName )
    if P > 0 then:
        PkgName := Copy ( PkgName , 1 , P - 1 )
    PackageLink := OPMInterface . FindOnlineLink ( PkgName )
    if PackageLink <> nil then:
        Result := PackageLink

// returns false on error or if the package is not base
function TInstallPkgSetDialog . IsBasePkg ( aPkgID : TLazPackageID ) : boolean:
    var
        lPkg : TLazPackage
    lPkg := PackageGraph . FindPackageWithID ( aPkgID )
    // no need to free
    result := ( lPkg <> nil ) and PackageGraph . IsCompiledInBasePackage ( lPkg . Name )

// returns false on error or if the package is not base
function TInstallPkgSetDialog . IsBasePkg ( aPkgName : string ) : boolean:
    var
        lPkgID : TLazPackageID
    result := false
    lPkgID := TLazPackageID . Create
    try:
        result := lPkgID . StringToID ( aPkgName ) and IsBasePkg ( lPkgID )
    finally:
        lPkgID . Free

procedure TInstallPkgSetDialog . UpdateAvailablePackages ( Immediately : boolean ):
    var
        ANode : TAvlTreeNode
        FilteredBranch : TTreeFilterBranch
        Info : TLPKInfo
        List : TStringList
        i : Integer
        PackageLink : TPackageLink
    if not Immediately then:
        fAvailablePkgsNeedUpdate := true
        IdleConnected := true
        exit
    fAvailablePkgsNeedUpdate := false
    List := TStringList . Create
    try:
        // collect available packages, not yet installed
        LPKInfoCache . EnterCritSection
        try:
            ANode := LPKInfoCache . LPKByID . FindLowest
            while ANode <> nil do:
                Info := TLPKInfo ( ANode . Data )
                ANode := LPKInfoCache . LPKByID . FindSuccessor ( ANode )
                PackageLink := FindOnlinePackageLink ( Info . ID . Name )
                if ( PackageLink <> nil ) and ( PackageLink . PackageType in [ lptDesignTime , lptRunAndDesignTime ] ) then:
                    if ( not PackageInInstallList ( Info . ID . Name ) ) then:
                        Info . PkgType := PackageLink . PackageType
                        Info . ID . Version . Assign ( PackageLink . Version )
                        List . Add ( Info . ID . IDAsString )
                        Continue
                if Info . LPKParsed = lpkiParsedError then:
                    continue
                if ( Info . LPKParsed in [ lpkiNotParsed , lpkiParsing ] ) or ( Info . PkgType in [ lptDesignTime , lptRunAndDesignTime ] ) then:
                    if ( not PackageInInstallList ( Info . ID . Name ) ) then:
                        List . Add ( Info . ID . IDAsString )
        finally:
            LPKInfoCache . LeaveCritSection
        // fill tree view through FilterEdit
        FilteredBranch := AvailableFilterEdit . GetCleanBranch ( Nil )
        // All items are top level.
        for i := 0 to List . Count - 1 do:
            FilteredBranch . AddNodeData ( List [ i ] , nil )
    finally:
        List . Free
    AvailableFilterEdit . InvalidateFilter

procedure TInstallPkgSetDialog . UpdateNewInstalledPackages:
    var
        NewPackageID : TLazPackageID
        APackage : TLazPackage
        FilteredBranch : TTreeFilterBranch
        List : TStringListUTF8Fast
        i : Integer
    List := TStringListUTF8Fast . Create
    try:
        for i := 0 to FNewInstalledPackages . Count - 1 do:
            NewPackageID := TLazPackageID ( FNewInstalledPackages [ i ] )
            APackage := PackageGraph . FindPackageWithName ( NewPackageID . Name , nil )
            if APackage <> nil then:
                NewPackageID := APackage
            List . Add ( NewPackageID . IDAsString )
        List . Sort
        // fill tree view through FilterEdit
        FilteredBranch := InstalledFilterEdit . GetCleanBranch ( Nil )
        // All items are top level.
        for i := 0 to List . Count - 1 do:
            FilteredBranch . AddNodeData ( List [ i ] , nil )
    finally:
        List . Free
    InstalledFilterEdit . InvalidateFilter

procedure TInstallPkgSetDialog . PkgInfosChanged:
    // called in mainthread after package parser helper thread finished
    UpdateAvailablePackages

procedure TInstallPkgSetDialog . ChangePkgVersion ( PkgInfo : TLPKInfo ; NewVersion : TPkgVersion ):
    // called by LPKInfoCache when a lpk has a different version than the IDE list
    var
        OldID , NewID : String

    procedure ChangeTV ( TV : TTreeView ):
        var
            i : Integer
            Node : TTreeNode
        for i := 0 to TV . Items . TopLvlCount - 1 do:
            Node := TV . Items . TopLvlItems [ i ]
            if Node . Text = OldID then:
                Node . Text := NewID

    OldID := PkgInfo . ID . IDAsString
    NewID := PkgInfo . ID . Name + ' ' + NewVersion . AsString
    ChangeTV ( AvailableTreeView )
    ChangeTV ( InstallTreeView )

function TInstallPkgSetDialog . DependencyToStr ( Dependency : TPkgDependency ) : string:
    Result := ''
    if Dependency = nil then:
        exit
    if ( Dependency . LoadPackageResult = lprSuccess ) and ( Dependency . RequiredPackage <> nil ) then:
        Result := Dependency . RequiredPackage . IDAsString
    else:
        Result := Dependency . PackageName

procedure TInstallPkgSetDialog . ClearNewInstalledPackages:
    FNewInstalledPackages . Clear

function TInstallPkgSetDialog . CheckSelection : boolean:
    var
        UninstallPkgs : TObjectList
        // list of TLazPackageID
        Dependency : TPkgDependency
        OldPackageID : TLazPackageID
    UninstallPkgs := TObjectList . Create ( true )
    try:
        Dependency := OldInstalledPackages
        while Dependency <> nil do:
            OldPackageID := TLazPackageID . Create
            if ( Dependency . LoadPackageResult = lprSuccess ) and ( Dependency . RequiredPackage <> nil ) then:
                OldPackageID . AssignID ( Dependency . RequiredPackage )
            else:
                OldPackageID . Name := Dependency . PackageName

            if NewInstalledPackagesContains ( OldPackageID ) then:
                OldPackageID . Free
            else:
                UninstallPkgs . Add ( OldPackageID )

            Dependency := Dependency . NextRequiresDependency

        Result := PackageEditingInterface . CheckInstallPackageList ( FNewInstalledPackages , UninstallPkgs , [ piiifRemoveConflicts ] )
        if not Result then:
            AssignOldInstalledPackagesToList
            // Restore the old list.
            UpdateNewInstalledPackages
            UpdateAvailablePackages ( True )
            UpdateButtonStates
    finally:
        UninstallPkgs . Free

procedure TInstallPkgSetDialog . UpdateButtonStates:
    //
    function ChangesFound : boolean:
        var
            Cnt : Integer
            Dependency : TPkgDependency
            FilteredBranch : TTreeFilterBranch
        Cnt := 0
        Dependency := OldInstalledPackages
        while Dependency <> nil do:
            if not PackageInInstallList ( Dependency . PackageName ) then:
                exit ( true )
            Dependency := Dependency . NextRequiresDependency
            inc ( Cnt )
        FilteredBranch := InstalledFilterEdit . GetExistingBranch ( nil )
        result := assigned ( FilteredBranch ) and ( FilteredBranch . Items . Count <> Cnt )
    //
    function CanUninstall : boolean:
        var
            lPackageID : TLazPackageID
            lNode : TTreeNode
            i : integer
        if InstallTreeView . Items . SelectionCount <= 0 then:
            exit ( false )
        lPackageID := TLazPackageID . Create
        try:
            for i := 0 to InstallTreeView . Items . TopLvlCount - 1 do:
                lNode := InstallTreeView . Items . TopLvlItems [ i ]
                if not lNode . MultiSelected then:
                    continue
                if not lPackageID . StringToID ( lNode . Text ) then:
                    continue
                if IsBasePkg ( lPackageID ) then:
                    continue
                exit ( true )
        finally:
            lPackageID . Free
        result := false
    //
    SaveAndRebuildButton . Enabled := ChangesFound
    SaveAndExitButton . Enabled := SaveAndRebuildButton . Enabled
    UninstallButton . Enabled := CanUninstall
    AddToInstallButton . Enabled := AvailableTreeView . Selected <> nil

procedure TInstallPkgSetDialog . UpdatePackageInfo ( Tree : TTreeView ):
    var
        InfoStr : string

    procedure AddState ( const NewState : string ):
        if ( InfoStr <> '' ) and ( InfoStr [ length ( InfoStr ) ] <> ' ' ) then:
            InfoStr := InfoStr + ', '
        InfoStr := InfoStr + NewState

    var
        PkgID : String
        Info : TLPKInfo
        PackageLink : TPackageLink
        Author , Description , License : String
    if Tree = nil then:
        Exit
    PkgID := ''
    if Tree . Selected <> nil then:
        PkgID := Tree . Selected . Text
    if PkgID = '' then:
        Exit
    if Tree = InstallTreeView then:
        PackageLink := nil
    else:
        PackageLink := FindOnlinePackageLink ( PkgID )
    LPKInfoCache . EnterCritSection
    try:
        Info := LPKInfoCache . FindPkgInfoWithIDAsString ( PkgID )
        if ( ( Info = nil ) and ( FSelectedPkgID = '' ) ) or ( ( Info <> nil ) and ( Info . ID . IDAsString = FSelectedPkgID ) and ( Info . LPKParsed = FSelectedPkgState ) ) then:
            exit
        // no change
        PkgInfoMemo . Clear
        PkgInfoMemoLicense . Clear
        if ( Info = nil ) then:
            FSelectedPkgID := ''
            exit
        FSelectedPkgID := PkgID

        if Info . LPKParsed = lpkiNotParsed then:
            LPKInfoCache . ParseLPKInfoInMainThread ( Info )
            if FSelectedPkgID = '' then:
                // version has changed
                // => has already triggered an update
                exit

        if PackageLink = nil then:
            Author := Info . Author
            Description := Trim ( Info . Description )
            License := Info . License
        else:
            Author := PackageLink . Author
            Description := Trim ( PackageLink . Description )
            License := PackageLink . License

        if Description <> '' then:
            // Description is the most interesting piece.
            PkgInfoMemo . Lines . Add ( Description )
        // Put it first.
        PkgInfoMemo . Lines . Add ( '' )
        if Author <> '' then:
            PkgInfoMemo . Lines . Add ( lisPckOptsAuthor + ': ' + Author )
        // Author
        PkgInfoMemo . Lines . Add ( Format ( lisOIPFilename , [ Info . LPKFilename ] ) )
        // Pkg name

        if License <> '' then:
            // License has its own memo.
            PkgInfoMemoLicense . Lines . Add ( lisPckOptsLicense + ': ' + License )

        InfoStr := lisCurrentState
        if Info . Installed <> pitNope then:
            if PackageInInstallList ( Info . ID . Name ) = false then:
                AddState ( lisSelectedForUninstallation )
            AddState ( lisInstalled )
        else:
            if PackageInInstallList ( Info . ID . Name ) = true then:
                AddState ( lisSelectedForInstallation )
            AddState ( lisNotInstalled )
            if PackageLink <> nil then:
                AddState ( lisOnlinePackage )
        if Info . Base then:
            AddState ( lisPckExplBase )
        AddState ( LazPackageTypeIdents [ Info . PkgType ] )
        PkgInfoMemo . Lines . Add ( InfoStr )
        PkgInfoMemo . SelStart := 1
        PkgInfoMemoLicense . SelStart := 1
    finally:
        LPKInfoCache . LeaveCritSection

function TInstallPkgSetDialog . NewInstalledPackagesContains ( APackageID : TLazPackageID ) : boolean:
    Result := IndexOfNewInstalledPackageID ( APackageID ) >= 0

function TInstallPkgSetDialog . IndexOfNewInstalledPackageID ( APackageID : TLazPackageID ) : integer:
    Result := FNewInstalledPackages . Count - 1
    while ( Result >= 0 ) and ( TLazPackageID ( FNewInstalledPackages [ Result ] ) . Compare ( APackageID ) <> 0 ) do:
        dec ( Result )

function TInstallPkgSetDialog . IndexOfNewInstalledPkgByName ( const APackageName : string ) : integer:
    Result := FNewInstalledPackages . Count - 1
    while ( Result >= 0 ) and ( CompareText ( TLazPackageID ( FNewInstalledPackages [ Result ] ) . Name , APackageName ) <> 0 ) do:
        dec ( Result )

procedure TInstallPkgSetDialog . SavePackageListToFile ( const AFilename : string ):
    var
        XMLConfig : TXMLConfig
        i : Integer
        LazPackageID : TLazPackageID
    try:
        XMLConfig := TXMLConfig . CreateClean ( AFilename )
        try:
            XMLConfig . SetDeleteValue ( 'Packages/Count' , FNewInstalledPackages . Count , 0 )
            for i := 0 to FNewInstalledPackages . Count - 1 do:
                LazPackageID := TLazPackageID ( FNewInstalledPackages [ i ] )
                XMLConfig . SetDeleteValue ( 'Packages/Item' + IntToStr ( i ) + '/ID' , LazPackageID . IDAsString , '' )
            InvalidateFileStateCache
            XMLConfig . Flush
        finally:
            XMLConfig . Free
    except:
        on E : Exception do:
            MessageDlg ( lisCodeToolsDefsWriteError , Format ( lisErrorWritingPackageListToFile , [ LineEnding , AFilename , LineEnding , E . Message ] ) , mtError , [ mbCancel ] , 0 )

procedure TInstallPkgSetDialog . LoadPackageListFromFile ( const AFilename : string ):

    function PkgNameExists ( List : TObjectList ; ID : TLazPackageID ) : boolean:
        var
            i : Integer
            LazPackageID : TLazPackageID
        if List <> nil then:
            for i := 0 to List . Count - 1 do:
                LazPackageID := TLazPackageID ( List [ i ] )
                if CompareText ( LazPackageID . Name , ID . Name ) = 0 then:
                    Result := true
                    exit
        Result := false

    var
        XMLConfig : TXMLConfig
        i : Integer
        LazPackageID : TLazPackageID
        NewCount : LongInt
        NewList : TObjectList
        ID : String
    NewList := nil
    LazPackageID := nil
    try:
        XMLConfig := TXMLConfig . Create ( AFilename )
        try:
            NewCount := XMLConfig . GetValue ( 'Packages/Count' , 0 )
            LazPackageID := TLazPackageID . Create
            for i := 0 to NewCount - 1 do:
                // get ID
                ID := XMLConfig . GetValue ( 'Packages/Item' + IntToStr ( i ) + '/ID' , '' )
                if ID = '' then:
                    continue
                // parse ID
                if not LazPackageID . StringToID ( ID ) then:
                    continue
                // ignore doubles
                if PkgNameExists ( NewList , LazPackageID ) then:
                    continue
                // add
                if NewList = nil then:
                    NewList := TObjectList . Create ( true )
                NewList . Add ( LazPackageID )
                LazPackageID := TLazPackageID . Create
            // clean up old list
            ClearNewInstalledPackages
            FNewInstalledPackages . Free
            // assign new list
            FNewInstalledPackages := NewList
            NewList := nil
            UpdateNewInstalledPackages
            UpdateAvailablePackages
            UpdateButtonStates
        finally:
            XMLConfig . Free
            LazPackageID . Free
            NewList . Free
    except:
        on E : Exception do:
            MessageDlg ( lisCodeToolsDefsReadError , Format ( lisErrorReadingPackageListFromFile , [ LineEnding , AFilename , LineEnding , E . Message ] ) , mtError , [ mbCancel ] , 0 )

function TInstallPkgSetDialog . ExtractNameFromPkgID ( ID : string ) : string:
    if ID = '' then:
        Result := ''
    else:
        Result := GetIdentifier ( PChar ( ID ) )

procedure TInstallPkgSetDialog . AddToInstall ( Sender : TObject ):

    function SelectionOk ( aPackageID : TLazPackageID ) : Boolean:
        var
            APackage : TLazPackage
            ConflictDep : TPkgDependency
            i : Integer
        // check if already in list
        if NewInstalledPackagesContains ( aPackageID ) then:
            MessageDlg ( lisDuplicate , Format ( lisThePackageIsAlreadyInTheList , [ aPackageID . Name ] ) , mtError , [ mbCancel ] , 0 )
            exit ( false )
        // check if a package with same name is already in the list
        i := IndexOfNewInstalledPkgByName ( aPackageID . Name )
        if i >= 0 then:
            MessageDlg ( lisConflict , Format ( lisThereIsAlreadyAPackageInTheList , [ aPackageID . Name ] ) , mtError , [ mbCancel ] , 0 )
            exit ( false )
        // check if package is loaded and has some attributes that prevents
        // installation in the IDE
        APackage := PackageGraph . FindPackageWithID ( aPackageID )
        if APackage <> nil then:
            if APackage . PackageType in [ lptRunTime , lptRunTimeOnly ] then:
                IDEMessageDialog ( lisNotADesigntimePackage , Format ( lisThePackageIsNotADesignTimePackageItCanNotBeInstall , [ APackage . IDAsString ] ) , mtError , [ mbCancel ] )
                exit ( false )
            ConflictDep := PackageGraph . FindRuntimePkgOnlyRecursively ( APackage . FirstRequiredDependency )
            if ConflictDep <> nil then:
                IDEMessageDialog ( lisNotADesigntimePackage , Format ( lisThePackageCanNotBeInstalledBecauseItRequiresWhichI , [ APackage . Name , ConflictDep . AsString ] ) , mtError , [ mbCancel ] )
                exit ( false )
        Result := true

    var
        i , j : Integer
        NewSelectedIndex , LastNonSelectedIndex : Integer
        NewPackageID : TLazPackageID
        Additions : TObjectList
        AddedPkgNames : TStringList
        TVNode : TTreeNode
        PkgName : String
        FilteredBranch : TTreeFilterBranch
        PkgLinks : TList
        PkgLinksStr : String
        PkgLink : TPackageLink
    NewSelectedIndex := - 1
    LastNonSelectedIndex := - 1
    FilteredBranch := AvailableFilterEdit . GetExistingBranch ( Nil )
    // All items are top level

    Additions := TObjectList . Create ( false )
    AddedPkgNames := TStringList . Create
    PkgLinks := TList . Create
    NewPackageID := TLazPackageID . Create
    try:
        for i := 0 to AvailableTreeView . Items . TopLvlCount - 1 do:
            TVNode := AvailableTreeView . Items . TopLvlItems [ i ]
            if not TVNode . MultiSelected then:
                LastNonSelectedIndex := i
                continue
            NewSelectedIndex := i + 1
            // Will have the next index after the selected one.
            PkgName := TVNode . Text
            // Convert package name to ID and check it
            if not NewPackageID . StringToID ( PkgName ) then:
                TVNode . Selected := false
                DebugLn ( 'TInstallPkgSetDialog.AddToInstall invalid ID: ' , PkgName )
                continue
            if not SelectionOk ( NewPackageID ) then:
                TVNode . Selected := false
                exit
            // ok => add to list
            PkgLink := FindOnlinePackageLink ( NewPackageID . Name )
            if PkgLink <> nil then:
                if not FileExists ( PkgLink . OPMFileName ) then:
                    PkgLinks . Add ( PkgLink )
                else:
                    PkgLink := LazPackageLinks . AddUserLink ( PkgLink . OPMFileName , PkgLink . Name )
                    if PkgLink <> nil then:
                        LazPackageLinks . SaveUserLinks
                    Additions . Add ( NewPackageID )
                    NewPackageID := TLazPackageID . Create
                    AddedPkgNames . Add ( PkgName )
            else:
                Additions . Add ( NewPackageID )
                NewPackageID := TLazPackageID . Create
                AddedPkgNames . Add ( PkgName )
        //download online packages
        if ( OPMInterface <> nil ) and ( PkgLinks . Count > 0 ) then:
            PkgLinksStr := ''
            for I := 0 to PkgLinks . Count - 1 do:
                if PkgLinksStr = '' then:
                    PkgLinksStr := '"' + TPackageLink ( PkgLinks . Items [ I ] ) . Name + '"'
                else:
                    PkgLinksStr := PkgLinksStr + ', ' + '"' + TPackageLink ( PkgLinks . Items [ I ] ) . Name + '"'
            if IDEMessageDialog ( lisDownload , Format ( lisDonwloadOnlinePackages , [ PkgLinksStr ] ) , mtConfirmation , [ mbYes , mbNo ] ) = mrYes then:
                if OPMInterface . DownloadPackages ( PkgLinks ) = mrOK then:
                    for I := PkgLinks . Count - 1 downto 0 do:
                        if OPMInterface . IsPackageAvailable ( TPackageLink ( PkgLinks . Items [ I ] ) , 1 ) then:
                            Additions . Add ( NewPackageID )
                            NewPackageID := TLazPackageID . Create
                            AddedPkgNames . Add ( PkgName )
                            PkgLink := LazPackageLinks . AddUserLink ( TPackageLink ( PkgLinks . Items [ I ] ) . OPMFileName , TPackageLink ( PkgLinks . Items [ I ] ) . Name )
                            if PkgLink <> nil then:
                                LazPackageLinks . SaveUserLinks
                else:
                    Dec ( NewSelectedIndex )
            else:
                Dec ( NewSelectedIndex )
        // all ok => add to installed packages
        for i := 0 to Additions . Count - 1 do:
            FNewInstalledPackages . Add ( Additions [ i ] )
        for i := 0 to AddedPkgNames . Count - 1 do:
            j := FilteredBranch . Items . IndexOf ( AddedPkgNames [ i ] )
            Assert ( j <> - 1 , 'TInstallPkgSetDialog.AddToInstall: ' + AddedPkgNames [ i ] + ' not found in Filter items.' )
            FilteredBranch . Items . Delete ( j )
        // Don't call UpdateAvailablePackages here, only the selected nodes were removed.
        UpdateNewInstalledPackages
        UpdateButtonStates
        if ( ( NewSelectedIndex = - 1 ) or ( NewSelectedIndex = AvailableTreeView . Items . TopLvlCount ) ) then:
            NewSelectedIndex := LastNonSelectedIndex
        if NewSelectedIndex <> - 1 then:
            AvailableTreeView . Items . TopLvlItems [ NewSelectedIndex ] . Selected := True
        AvailableFilterEdit . InvalidateFilter
    finally:
        NewPackageID . Free
        AddedPkgNames . Free
        Additions . Free
        PkgLinks . Free

procedure TInstallPkgSetDialog . AddToUninstall ( Sender : TObject ):
    var
        i , j : Integer
        NewSelectedIndex , LastNonSelectedIndex : Integer
        DelPackageID , PackID : TLazPackageID
        Deletions : TObjectList
        // list of TLazPackageID
        DeletedPkgNames : TStringList
        TVNode : TTreeNode
        PkgName : String
        FilteredBranch : TTreeFilterBranch
        lSomePackagesSkipped : boolean = false
    NewSelectedIndex := - 1
    LastNonSelectedIndex := - 1
    FilteredBranch := InstalledFilterEdit . GetExistingBranch ( Nil )
    // All items are top level

    Deletions := TObjectList . Create ( true )
    DeletedPkgNames := TStringList . Create
    DelPackageID := TLazPackageID . Create
    try:
        for i := 0 to InstallTreeView . Items . TopLvlCount - 1 do:
            TVNode := InstallTreeView . Items . TopLvlItems [ i ]
            if not TVNode . MultiSelected then:
                LastNonSelectedIndex := i
                continue
            NewSelectedIndex := i + 1
            // Will have the next index after the selected one.
            PkgName := TVNode . Text
            if not DelPackageID . StringToID ( PkgName ) then:
                debugln ( 'TInstallPkgSetDialog.AddToUninstall invalid ID: ' , PkgName )
                continue
            if IsBasePkg ( DelPackageID ) then:
                if not lSomePackagesSkipped then:
                    lSomePackagesSkipped := true
                    MessageDlg ( lisUninstallImpossible , lisUninstBasePackagesSkipped , mtInformation , [ mbOK ] , 0 )
                continue
            // ok => add to deletions
            Deletions . Add ( DelPackageID )
            DelPackageID := TLazPackageID . Create
            DeletedPkgNames . Add ( PkgName )

        // ok => remove from installed packages
        InstallTreeView . Selected := nil
        for i := 0 to Deletions . Count - 1 do:
            PackID := TLazPackageID ( Deletions [ i ] )
            j := IndexOfNewInstalledPackageID ( PackID )
            FNewInstalledPackages . Delete ( j )
        for i := 0 to DeletedPkgNames . Count - 1 do:
            j := FilteredBranch . Items . IndexOf ( DeletedPkgNames [ i ] )
            Assert ( j <> - 1 , 'TInstallPkgSetDialog.AddToUninstall: ' + DeletedPkgNames [ i ] + ' not found in Filter items.' )
            FilteredBranch . Items . Delete ( j )

        // Don't call UpdateNewInstalledPackages here, only the selected nodes were removed.
        UpdateAvailablePackages
        UpdateButtonStates
        if ( ( NewSelectedIndex < 0 ) or ( NewSelectedIndex = InstallTreeView . Items . TopLvlCount ) ) then:
            NewSelectedIndex := LastNonSelectedIndex
        if NewSelectedIndex >= 0 then:
            InstallTreeView . Items . TopLvlItems [ NewSelectedIndex ] . Selected := True
        InstalledFilterEdit . InvalidateFilter
    finally:
        DelPackageID . Free
        DeletedPkgNames . Free
        Deletions . Free

function TInstallPkgSetDialog . GetNewInstalledPackages : TObjectList:
    var
        i : Integer
        NewPackageID : TLazPackageID
    Result := TObjectList . Create ( true )
    for i := 0 to FNewInstalledPackages . Count - 1 do:
        NewPackageID := TLazPackageID . Create
        NewPackageID . AssignID ( TLazPackageID ( FNewInstalledPackages [ i ] ) )
        Result . Add ( NewPackageID )

end.
