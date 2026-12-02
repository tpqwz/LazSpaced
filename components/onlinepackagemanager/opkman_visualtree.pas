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

 Author: Balázs Székely
 Abstract:
   Implementation of the visual tree, which displays the package structure
   downloaded from the remote repository.
}
unit opkman_visualtree

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IDEIntf
// OpkMan
uses Classes , SysUtils , contnrs , Math , dateutils , laz . VirtualTrees , Controls , Graphics , Menus , Dialogs , Forms , LCLType , Buttons , LazUTF8 , LCLIntf , PackageIntf , opkman_common , opkman_serializablepackages , opkman_const , opkman_options , opkman_packagedetailsfrm , opkman_showhint

type
    PData = ^ TData
    TData = record:
        DataType : Integer
        PID : Integer
        PFID : Integer
        Repository : String
        PackageState : TPackageState
        PackageName : String
        PackageDisplayName : String
        Category : String
        LazarusPackageName : String
        Version : String
        InstalledVersion : String
        UpdateVersion : String
        Description : String
        Author : String
        LazCompatibility : String
        FPCCompatibility : String
        SupportedWidgetSet : String
        PackageType : TLazPackageType
        Dependencies : String
        License : String
        RepositoryFileName : String
        RepositoryFileSize : Int64
        RepositoryFileHash : String
        RepositoryDate : TDateTime
        HomePageURL : String
        DownloadURL : String
        DownloadZipURL : String
        HasUpdate : Boolean
        DisableInOPM : Boolean
        IsUpdated : Boolean
        SVNURL : String
        CommunityDescription : String
        ExternalDependencies : String
        OrphanedPackage : Integer
        InstallState : Integer
        ButtonID : Integer
        Button : TSpeedButton
        Rating : Integer
        IsDependencyNode : Boolean

    TFilterBy = ( fbPackageName , fbLazarusPackageName , fbPackageCategory , fbPackageState , fbVersion , fbDescription , fbAuthor , fbLazCompatibility , fbFPCCompatibility , fbSupportedWidgetsets , fbPackageType , fbDependecies , fbLicense )

    { TVisualTree }
    TOnChecking = procedure ( Sender : TObject ; const AIsAllChecked : Boolean ) of object
    TVisualTree = class:
        private
        FVST : TLazVirtualStringTree
        FHoverNode : PVirtualNode
        FHoverNodeOld : PVirtualNode
        FHoverP : TPoint
        FHoverColumn : Integer
        FLink : String
        FLinkClicked : Boolean
        FSortCol : Integer
        FSortDir : laz . VirtualTrees . TSortDirection
        FCheckingNodes : Boolean
        FLeaving : Boolean
        FOnChecking : TOnChecking
        FOnChecked : TNotifyEvent
        FMouseEnter : Boolean
        FShowHintFrm : TShowHintFrm
        FOldButtonNode : PVirtualNode
        FStarSize : Integer
        procedure DoOpenPackage ( const APackageName : String )
        procedure VSTBeforeCellPaint ( Sender : TBaseVirtualTree ; TargetCanvas : TCanvas ; Node : PVirtualNode ; {%H-} Column : TColumnIndex ; {%H-} CellPaintMode : TVTCellPaintMode ; CellRect : TRect ; var {%H-} ContentRect : TRect )
        procedure VSTChecking ( Sender : TBaseVirtualTree ; {%H-} Node : PVirtualNode ; var NewState : TCheckState ; var {%H-} Allowed : Boolean )
        procedure VSTChecked ( Sender : TBaseVirtualTree ; {%H-} Node : PVirtualNode )
        procedure VSTCompareNodes ( Sender : TBaseVirtualTree ; Node1 , Node2 : PVirtualNode ; Column : TColumnIndex ; var Result : Integer )
        procedure VSTGetImageIndex ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; {%H-} Kind : TVTImageKind ; Column : TColumnIndex ; var {%H-} Ghosted : Boolean ; var ImageIndex : Integer )
        procedure VSTGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; {%H-} TextType : TVSTTextType ; var CellText : String )
        procedure VSTHeaderClick ( Sender : TVTHeader ; HitInfo : TVTHeaderHitInfo )
        procedure VSTPaintText ( Sender : TBaseVirtualTree ; const TargetCanvas : TCanvas ; Node : PVirtualNode ; {%H-} Column : TColumnIndex ; {%H-} TextType : TVSTTextType )
        procedure VSTFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure VSTMouseMove ( Sender : TObject ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure VSTMouseEnter ( Sender : TObject )
        procedure VSTMouseLeave ( Sender : TObject )
        procedure VSTMouseDown ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure VSTKeyDown ( Sender : TObject ; var {%H-} Key : Word ; {%H-} Shift : TShiftState )
        procedure VSTKeyUp ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure VSTGetHint ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; var LineBreakStyle : TVTTooltipLineBreakStyle ; var HintText : String )
        procedure VSTAfterCellPaint ( Sender : TBaseVirtualTree ; {%H-} TargetCanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; const {%H-} CellRect : TRect )
        procedure VSTDblClick ( Sender : TObject )
        procedure VSTScroll ( Sender : TBaseVirtualTree ; {%H-} DeltaX , {%H-} DeltaY : Integer )
        procedure VSTIncrementalSearch ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; const SearchText : String ; var Result : Integer )
        procedure VSTClick ( Sender : TObject )
        procedure VSTAfterPaint ( Sender : TBaseVirtualTree ; {%H-} TargetCanvas : TCanvas )
        procedure VSTEnter ( Sender : TObject )
        function IsAllChecked ( const AChecking : PVirtualNode ) : Boolean
        procedure ButtonClick ( Sender : TObject )
        procedure DrawStars ( ACanvas : TCanvas ; AStartIndex : Integer ; P : TPoint ; AAvarage : Double )
        function GetColumn ( const AX : Integer ) : Integer
        function TranslateCategories ( const AStr : String ) : String
        procedure SetButtonVisibility ( Node : PVirtualNode ; Column : TColumnIndex )
        procedure CallBack ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; {%H-} Data : Pointer ; var {%H-} Abort : Boolean )
        procedure ShowDetails ( const AButtonID : Integer )
        procedure OpenPackage ( const AButtonID : Integer )
        procedure ResetDependencyNodes
        function GetPackageAbsolutePath ( APackageName : String ) : String
        public
        constructor Create ( const AParent : TWinControl ; const AImgList : TImageList ; APopupMenu : TPopupMenu )
        destructor Destroy; override;
        public
        procedure PopulateTree
        procedure CheckNodes ( const Checked : Boolean )
        procedure FilterTree ( const AFilterBy : TFilterBy ; const AText : String ; const AExtraParam : Integer = - 1 )
        procedure ResetFilter
        procedure ExpandEx
        procedure CollapseEx
        procedure GetPackageList
        procedure UpdatePackageStates
        procedure UpdatePackageUStatus
        function ResolveDependencies : TModalResult
        function GetCheckedRepositoryPackages : Integer
        procedure SetupColors
        procedure AutoAdjustLayout ( AXProportion , AYProportion : Double )
        published
        property OnChecking : TOnChecking read FOnChecking write FOnChecking
        property OnChecked : TNotifyEvent read FOnChecked write FOnChecked
        property VST : TLazVirtualStringTree read FVST
        property ShowHintFrm : TShowHintFrm read FShowHintFrm

var
    VisualTree : TVisualTree = nil

implementation

uses imgList

{ TVisualTree }

constructor TVisualTree . Create ( const AParent : TWinControl ; const AImgList : TImageList ; APopupMenu : TPopupMenu ):
    FVST := TLazVirtualStringTree . Create ( nil )
    with FVST do:
        Parent := AParent
        Align := alClient
        Anchors := [ akLeft , akTop , akRight ]
        Images := AImgList
        PopupMenu := APopupMenu
        DefaultNodeHeight := 25
        Indent := 22
        TabOrder := 1
        DefaultText := ''
        Header . AutoSizeIndex := 4
        Header . Height := 25
        Colors . DisabledColor := clBlack
        with Header . Columns . Add do:
            Position := 0
            Width := 270
            Text := rsMainFrm_VSTHeaderColumn_PackageName
        with Header . Columns . Add do:
            Position := 1
            Alignment := taCenter
            Width := 90
            {$IFDEF LCLCarbon}
            Options := Options - [ coResizable ]
            {$ENDIF}
            Text := rsMainFrm_VSTHeaderColumn_Installed
        with Header . Columns . Add do:
            Position := 2
            Alignment := taCenter
            Width := 110
            {$IFDEF LCLCarbon}
            Options := Options - [ coResizable ]
            {$ENDIF}
            Text := rsMainFrm_VSTHeaderColumn_Repository
            Hint := rsMainFrm_VSTHeaderColumn_Repository_Hint
        with Header . Columns . Add do:
            Position := 3
            Alignment := taCenter
            Width := 110
            {$IFDEF LCLCarbon}
            Options := Options - [ coResizable ]
            {$ENDIF}
            Text := rsMainFrm_VSTHeaderColumn_Update
            Hint := rsMainFrm_VSTHeaderColumn_Update_Hint
        with Header . Columns . Add do:
            Position := 4
            Width := 280
            {$IFDEF LCLCarbon}
            Options := Options - [ coResizable ]
            {$ENDIF}
            Text := rsMainFrm_VSTHeaderColumn_Data
        with Header . Columns . Add do:
            Position := 5
            Alignment := taCenter
            Width := 80
            Options := Options - [ coResizable ]
            Text := rsMainFrm_VSTHeaderColumn_Rating
        with Header . Columns . Add do:
            Position := 6
            Alignment := taCenter
            Width := 20
            Options := Options - [ coResizable ]
        Header . Options := [ hoAutoResize , hoColumnResize , hoRestrictDrag , hoShowSortGlyphs , hoVisible , hoShowHint ]
        {$IFDEF LCLCarbon}
        Header . Options := Header . Options - [ hoShowSortGlyphs ]
        {$ENDIF}
        Header . SortColumn := 0
        HintMode := hmHint
        ShowHint := True
        TabOrder := 2
        IncrementalSearch := isVisibleOnly
        IncrementalSearchDirection := sdForward
        IncrementalSearchStart := ssFocusedNode
        IncrementalSearchTimeout := 3000
        TreeOptions . MiscOptions := [ toCheckSupport , toFullRepaintOnResize , toInitOnSave , toWheelPanning ]
        TreeOptions . PaintOptions := [ toHideFocusRect , toAlwaysHideSelection , toPopupMode , toShowButtons , toShowDropmark , toShowRoot , toThemeAware ]
        TreeOptions . SelectionOptions := [ toFullRowSelect , toRightClickSelect ]
        TreeOptions . StringOptions := [ toShowStaticText ]
        TreeOptions . AutoOptions := [ toAutoTristateTracking ]
        OnBeforeCellPaint := @ VSTBeforeCellPaint
        OnChecking := @ VSTChecking
        OnChecked := @ VSTChecked
        OnCompareNodes := @ VSTCompareNodes
        OnGetText := @ VSTGetText
        OnPaintText := @ VSTPaintText
        OnGetImageIndex := @ VSTGetImageIndex
        OnHeaderClick := @ VSTHeaderClick
        OnMouseMove := @ VSTMouseMove
        OnMouseLeave := @ VSTMouseLeave
        OnMouseEnter := @ VSTMouseEnter
        OnMouseDown := @ VSTMouseDown
        OnKeyDown := @ VSTKeyDown
        OnKeyUp := @ VSTKeyUp
        OnDblClick := @ VSTDblClick
        OnClick := @ VSTClick
        OnGetHint := @ VSTGetHint
        OnAfterCellPaint := @ VSTAfterCellPaint
        OnAfterPaint := @ VSTAfterPaint
        OnEnter := @ VSTEnter
        OnFreeNode := @ VSTFreeNode
        OnScroll := @ VSTScroll
        OnIncrementalSearch := @ VSTIncrementalSearch
    FShowHintFrm := TShowHintFrm . Create ( nil )
    if AImgList <> nil then:
        FStarSize := AImgList . Width
    else:
        FStarSize := 0

destructor TVisualTree . Destroy:
    FVST . Free
    FShowHintFrm . Free
    inherited Destroy

procedure TVisualTree . PopulateTree:
    var
        I , J : Integer
        RootNode , Node , ChildNode , GrandChildNode : PVirtualNode
        RootData , Data , ChildData , GrandChildData : PData
        LazarusPkg : TLazarusPackage
        UniqueID : Integer
    FHoverNode := nil
    FHoverNodeOld := nil
    FOldButtonNode := nil
    FVST . Clear
    FVST . NodeDataSize := SizeOf ( TData )
    UniqueID := 0
    //add repository(DataType = 0)
    FVST . BeginUpdate
    try:
        RootNode := FVST . AddChild ( nil )
        RootData := FVST . GetNodeData ( RootNode )
        RootData ^ . Repository := Options . RemoteRepository [ Options . ActiveRepositoryIndex ]
        RootData ^ . DataType := 0
        for I := 0 to SerializablePackages . Count - 1 do:
            //add package(DataType = 1)
            Node := FVST . AddChild ( RootNode )
            Node ^ . CheckType := ctTriStateCheckBox
            Data := FVST . GetNodeData ( Node )
            Data ^ . PID := I
            Data ^ . PackageName := SerializablePackages . Items [ I ] . Name
            Data ^ . PackageDisplayName := SerializablePackages . Items [ I ] . DisplayName
            Data ^ . PackageState := SerializablePackages . Items [ I ] . PackageState
            Data ^ . InstallState := SerializablePackages . GetPackageInstallState ( SerializablePackages . Items [ I ] )
            Data ^ . HasUpdate := SerializablePackages . Items [ I ] . HasUpdate
            Data ^ . DisableInOPM := SerializablePackages . Items [ I ] . DisableInOPM
            Data ^ . Rating := SerializablePackages . Items [ I ] . Rating
            Data ^ . RepositoryDate := SerializablePackages . Items [ I ] . RepositoryDate
            FVST . IsDisabled [ Node ] := Data ^ . DisableInOPM
            Data ^ . DataType := 1
            for J := 0 to SerializablePackages . Items [ I ] . LazarusPackages . Count - 1 do:
                //add LazarusPackages(DataType = 2)
                LazarusPkg := TLazarusPackage ( SerializablePackages . Items [ I ] . LazarusPackages . Items [ J ] )
                ChildNode := FVST . AddChild ( Node )
                ChildNode ^ . CheckType := ctTriStateCheckBox
                FVST . IsDisabled [ ChildNode ] := FVST . IsDisabled [ ChildNode ^ . Parent ]
                ChildData := FVST . GetNodeData ( ChildNode )
                ChildData ^ . PID := I
                ChildData ^ . PFID := J
                ChildData ^ . LazarusPackageName := LazarusPkg . Name
                ChildData ^ . InstalledVersion := LazarusPkg . InstalledFileVersion
                ChildData ^ . UpdateVersion := LazarusPkg . UpdateVersion
                ChildData ^ . Version := LazarusPkg . VersionAsString
                ChildData ^ . PackageState := LazarusPkg . PackageState
                ChildData ^ . HasUpdate := LazarusPkg . HasUpdate
                ChildData ^ . DataType := 2
                Inc ( UniqueID )
                ChildData ^ . ButtonID := - UniqueID
                //add description(DataType = 3)
                GrandChildNode := FVST . AddChild ( ChildNode )
                FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
                GrandChildData := FVST . GetNodeData ( GrandChildNode )
                if ChildData ^ . InstalledVersion <> '' then:
                    GrandChildData ^ . Description := LazarusPkg . InstalledFileDescription
                else:
                    GrandChildData ^ . Description := LazarusPkg . Description
                GrandChildData ^ . DataType := 3
                Inc ( UniqueID )
                GrandChildData ^ . ButtonID := UniqueID
                //add author(DataType = 4)
                GrandChildNode := FVST . AddChild ( ChildNode )
                FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
                GrandChildData := FVST . GetNodeData ( GrandChildNode )
                GrandChildData ^ . Author := LazarusPkg . Author
                GrandChildData ^ . DataType := 4
                //add lazcompatibility(DataType = 5)
                GrandChildNode := FVST . AddChild ( ChildNode )
                FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
                GrandChildData := FVST . GetNodeData ( GrandChildNode )
                GrandChildData ^ . LazCompatibility := LazarusPkg . LazCompatibility
                GrandChildData ^ . DataType := 5
                //add fpccompatibility(DataType = 6)
                GrandChildNode := FVST . AddChild ( ChildNode )
                FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
                GrandChildData := FVST . GetNodeData ( GrandChildNode )
                GrandChildData ^ . FPCCompatibility := LazarusPkg . FPCCompatibility
                GrandChildData ^ . DataType := 6
                //add widgetset(DataType = 7)
                GrandChildNode := FVST . AddChild ( ChildNode )
                FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
                GrandChildData := FVST . GetNodeData ( GrandChildNode )
                GrandChildData ^ . SupportedWidgetSet := LazarusPkg . SupportedWidgetSet
                GrandChildData ^ . DataType := 7
                //add packagetype(DataType = 8)
                GrandChildNode := FVST . AddChild ( ChildNode )
                FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
                GrandChildData := FVST . GetNodeData ( GrandChildNode )
                GrandChildData ^ . PackageType := LazarusPkg . PackageType
                GrandChildData ^ . DataType := 8
                //add license(DataType = 9)
                GrandChildNode := FVST . AddChild ( ChildNode )
                FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
                GrandChildData := FVST . GetNodeData ( GrandChildNode )
                if ChildData ^ . InstalledVersion <> '' then:
                    GrandChildData ^ . License := LazarusPkg . InstalledFileLincese
                else:
                    GrandChildData ^ . License := LazarusPkg . License
                GrandChildData ^ . DataType := 9
                Inc ( UniqueID )
                GrandChildData ^ . ButtonID := UniqueID
                //add dependencies(DataType = 10)
                GrandChildNode := FVST . AddChild ( ChildNode )
                FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
                GrandChildData := FVST . GetNodeData ( GrandChildNode )
                GrandChildData ^ . Dependencies := LazarusPkg . DependenciesAsString
                GrandChildData ^ . DataType := 10
            //add miscellaneous(DataType = 11)
            ChildNode := FVST . AddChild ( Node )
            FVST . IsDisabled [ ChildNode ] := FVST . IsDisabled [ ChildNode ^ . Parent ]
            ChildData := FVST . GetNodeData ( ChildNode )
            ChildData ^ . DataType := 11
            //add category(DataType = 12)
            GrandChildNode := FVST . AddChild ( ChildNode )
            FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
            GrandChildData := FVST . GetNodeData ( GrandChildNode )
            GrandChildData ^ . Category := SerializablePackages . Items [ I ] . Category
            GrandChildData ^ . DataType := 12
            //add Repository Filename(DataType = 13)
            GrandChildNode := FVST . AddChild ( ChildNode )
            FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
            GrandChildData := FVST . GetNodeData ( GrandChildNode )
            GrandChildData ^ . RepositoryFileName := SerializablePackages . Items [ I ] . RepositoryFileName
            GrandChildData ^ . DataType := 13
            //add Repository Filesize(DataType = 14)
            GrandChildNode := FVST . AddChild ( ChildNode )
            FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
            GrandChildData := FVST . GetNodeData ( GrandChildNode )
            GrandChildData ^ . RepositoryFileSize := SerializablePackages . Items [ I ] . RepositoryFileSize
            GrandChildData ^ . DataType := 14
            //add Repository Hash(DataType = 15)
            GrandChildNode := FVST . AddChild ( ChildNode )
            FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
            GrandChildData := FVST . GetNodeData ( GrandChildNode )
            GrandChildData ^ . RepositoryFileHash := SerializablePackages . Items [ I ] . RepositoryFileHash
            GrandChildData ^ . DataType := 15
            //add Repository Date(DataType = 16)
            GrandChildNode := FVST . AddChild ( ChildNode )
            FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
            GrandChildData := FVST . GetNodeData ( GrandChildNode )
            GrandChildData ^ . RepositoryDate := SerializablePackages . Items [ I ] . RepositoryDate
            GrandChildData ^ . DataType := 16
            FVST . Expanded [ ChildNode ] := True
            //add HomePageURL(DataType = 17)
            GrandChildNode := FVST . AddChild ( ChildNode )
            FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
            GrandChildData := FVST . GetNodeData ( GrandChildNode )
            GrandChildData ^ . HomePageURL := SerializablePackages . Items [ I ] . HomePageURL
            GrandChildData ^ . DataType := 17
            //add DownloadURL(DataType = 18)
            GrandChildNode := FVST . AddChild ( ChildNode )
            FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
            GrandChildData := FVST . GetNodeData ( GrandChildNode )
            GrandChildData ^ . DownloadURL := SerializablePackages . Items [ I ] . DownloadURL
            GrandChildData ^ . DataType := 18
            //add community description(DataType = 19) - added 2018.08.21
            GrandChildNode := FVST . AddChild ( ChildNode )
            FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
            GrandChildData := FVST . GetNodeData ( GrandChildNode )
            GrandChildData ^ . CommunityDescription := SerializablePackages . Items [ I ] . CommunityDescription
            GrandChildData ^ . DataType := 19
            Inc ( UniqueID )
            GrandChildData ^ . ButtonID := UniqueID
            Data ^ . CommunityDescription := SerializablePackages . Items [ I ] . CommunityDescription
            //add external dependecies(DataType = 20) - added 2020.04.14
            GrandChildNode := FVST . AddChild ( ChildNode )
            FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
            GrandChildData := FVST . GetNodeData ( GrandChildNode )
            GrandChildData ^ . ExternalDependencies := SerializablePackages . Items [ I ] . ExternalDependecies
            GrandChildData ^ . DataType := 20
            Inc ( UniqueID )
            GrandChildData ^ . ButtonID := UniqueID
            Data ^ . ExternalDependencies := SerializablePackages . Items [ I ] . ExternalDependecies
            //add orphaned package(DataType = 21) - added 2020.07.23
            GrandChildNode := FVST . AddChild ( ChildNode )
            FVST . IsDisabled [ GrandChildNode ] := FVST . IsDisabled [ GrandChildNode ^ . Parent ]
            GrandChildData := FVST . GetNodeData ( GrandChildNode )
            GrandChildData ^ . OrphanedPackage := SerializablePackages . Items [ I ] . OrphanedPackage
            GrandChildData ^ . DataType := 21
            Data ^ . OrphanedPackage := SerializablePackages . Items [ I ] . OrphanedPackage
            FVST . IsVisible [ GrandChildNode ] := False
        FVST . SortTree ( 0 , laz . VirtualTrees . sdAscending )
        ExpandEx
        CollapseEx
    finally:
        FVST . EndUpdate
    RootNode := VST . GetFirst
    if RootNode <> nil then:
        FVST . Selected [ RootNode ] := True
        FVST . FocusedNode := RootNode

function TVisualTree . IsAllChecked ( const AChecking : PVirtualNode ) : Boolean:
    var
        Node : PVirtualNode
    Result := True
    Node := FVST . GetFirst
    while Assigned ( Node ) do:
        if ( FVST . CheckState [ Node ] = csUncheckedNormal ) and ( Node <> AChecking ) then:
            Result := False
            Break
        Node := FVST . GetNext ( Node )

procedure TVisualTree . ShowDetails ( const AButtonID : Integer ):
    var
        Node , ParentNode , MetaPackageNode : PVirtualNode
        Data , ParentData , MetaPackageData : PData
        Text : String
        FrmCaption : String
    if Assigned ( PackageDetailsFrm ) then:
        Exit

    Node := VST . GetFirst
    while Assigned ( Node ) do:
        Data := VST . GetNodeData ( Node )
        if Data ^ . ButtonID = AButtonID then:
            ParentNode := Node ^ . Parent
            ParentData := VST . GetNodeData ( ParentNode )
            case Data ^ . DataType of:
                3:
                    Text := Data ^ . Description
                    FrmCaption := rsMainFrm_VSTText_Desc + ' "' + ParentData ^ . LazarusPackageName + '"'
                9:
                    Text := Data ^ . License
                    FrmCaption := rsMainFrm_VSTText_Lic + ' "' + ParentData ^ . LazarusPackageName + '"'
                19:
                    MetaPackageNode := ParentNode ^ . Parent
                    if MetaPackageNode <> nil then:
                        MetaPackageData := VST . GetNodeData ( MetaPackageNode )
                        Text := Data ^ . CommunityDescription
                        FrmCaption := rsMainFrm_VSTText_ComDesc + ' "' + MetaPackageData ^ . PackageDisplayName + '"'
                20:
                    MetaPackageNode := ParentNode ^ . Parent
                    if MetaPackageNode <> nil then:
                        MetaPackageData := VST . GetNodeData ( MetaPackageNode )
                        Text := Data ^ . ExternalDependencies
                        FrmCaption := rsMainFrm_VSTText_ExternalMetaPackageDeps + ' "' + MetaPackageData ^ . PackageDisplayName + '"'
            Break
        Node := VST . GetNext ( Node )

    PackageDetailsFrm := TPackageDetailsFrm . Create ( TForm ( FVST . Parent . Parent ) )
    try:
        PackageDetailsFrm . Caption := FrmCaption
        PackageDetailsFrm . mDetails . Text := Text
        PackageDetailsFrm . ShowModal
    finally:
        FreeAndNil ( PackageDetailsFrm )

procedure TVisualTree . DoOpenPackage ( const APackageName : String ):
    var
        PackageAbsolutePath : String
    PackageAbsolutePath := GetPackageAbsolutePath ( APackageName )
    if PackageEditingInterface . DoOpenPackageFile ( PackageAbsolutePath , [ ] , True ) <> mrOk then:
        MessageDlgEx ( rsMainFrm_VSTText_Open_Error , mtError , [ mbOk ] , TForm ( FVST . Parent . Parent ) )

procedure TVisualTree . OpenPackage ( const AButtonID : Integer ):
    var
        Node : PVirtualNode
        Data : PData
    Node := VST . GetFirst
    while Assigned ( Node ) do:
        Data := VST . GetNodeData ( Node )
        if Data ^ . ButtonID = AButtonID then:
            DoOpenPackage ( Data ^ . LazarusPackageName )
            Break
        Node := VST . GetNext ( Node )

procedure TVisualTree . ButtonClick ( Sender : TObject ):
    var
        Tag : Integer
    Tag := ( Sender as TSpeedButton ) . Tag
    if Tag < 0 then:
        OpenPackage ( Tag )
    else:
        ShowDetails ( Tag )

function TVisualTree . TranslateCategories ( const AStr : String ) : String:
    var
        SL : TStringList
        I , J : Integer
        Str : String
    if Categories [ 0 ] = CategoriesEng [ 0 ] then:
        Result := AStr
        Exit
    Result := ''
    SL := TStringList . Create
    try:
        SL . Delimiter := ','
        SL . StrictDelimiter := True
        SL . DelimitedText := AStr
        for I := 0 to SL . Count - 1 do:
            Str := Trim ( SL . Strings [ I ] )
            for J := 0 to MaxCategories - 1 do:
                if Str = CategoriesEng [ J ] then:
                    if Result = '' then:
                        Result := Categories [ J ]
                    else:
                        Result := Result + ', ' + Categories [ J ]
                    Break
    finally:
        SL . Free
    if Result = '' then:
        Result := AStr

procedure TVisualTree . SetButtonVisibility ( Node : PVirtualNode ; Column : TColumnIndex ):
    var
        Data : PData
        R : TRect
    Data := FVST . GetNodeData ( Node )
    if Assigned ( Data ^ . Button ) then:
        R := FVST . GetDisplayRect ( Node , Column , False )
        Data ^ . Button . Left := R . Right - Data ^ . Button . Width - 1
        Data ^ . Button . Top := R . Top + 1
        Data ^ . Button . Height := R . Bottom - R . Top - 1
        Data ^ . Button . Visible := FVST . IsVisible [ Node ] and IntersectRect ( R , FVST . GetDisplayRect ( Node , Column , False ) , FVST . ClientRect )
        Data ^ . Button . Enabled := not FVST . IsDisabled [ Node ]

procedure TVisualTree . CallBack ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Data : Pointer ; var Abort : Boolean ):
    SetButtonVisibility ( Node , 4 )

procedure TVisualTree . VSTAfterPaint ( Sender : TBaseVirtualTree ; TargetCanvas : TCanvas ):
    Sender . IterateSubtree ( nil , @ CallBack , nil )

procedure TVisualTree . VSTEnter ( Sender : TObject ):
    var
        Node : PVirtualNode
    if FMouseEnter then:
        FMouseEnter := False
        Exit
    if FVST . SelectedCount = 0 then:
        Node := FVST . GetFirst
        if Node <> nil then:
            FVST . Selected [ Node ] := True
            FVST . FocusedNode := Node

procedure TVisualTree . DrawStars ( ACanvas : TCanvas ; AStartIndex : Integer ; P : TPoint ; AAvarage : Double ):
    var
        imgres : TScaledImageListResolution

    procedure Draw ( const AX , AY : Integer ; ATyp , ACnt , AWidth : Integer ):
        var
            I : Integer
        for I := 0 to ACnt - 1 do:
            imgres . Draw ( ACanvas , AX + I * AWidth , AY , AStartIndex + ATyp )

    var
        F : Double
        I , X , Y : Integer
        Stars , NoStars : Integer
        HalfStar : Boolean
    imgres := FVST . Images . ResolutionForPPI [ FVST . ImagesWidth , FVST . Font . PixelsPerInch , FVST . GetCanvasScaleFactor ]

    HalfStar := False
    F := Frac ( AAvarage )
    I := Trunc ( AAvarage )
    case CompareValue ( F , 0.25 , 0.005 ) of:
        - 1:
            Stars := I
            NoStars := 5 - Stars
        0 , 1:
            if CompareValue ( F , 0.75 , 0.005 ) = - 1 then:
                Stars := I
                NoStars := 5 - Stars - 1
                HalfStar := True
            else:
                Stars := I + 1
                NoStars := 5 - Stars
    X := P . X
    Y := P . Y
    Draw ( X , Y , 0 , Stars , FStarSize )
    Inc ( X , Stars * FStarSize )
    if HalfStar then:
        Draw ( X , Y , 2 , 1 , FStarSize )
        Inc ( X , FStarSize )
    Draw ( X , Y , 1 , NoStars , FStarSize )

procedure TVisualTree . VSTAfterCellPaint ( Sender : TBaseVirtualTree ; TargetCanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; const CellRect : TRect ):
    var
        Data : PData
        R : TRect
        P : TPoint
        Stars : Integer
    if Column = 5 then:
        Data := FVST . GetNodeData ( Node )
        if Data ^ . DataType = 1 then:
            R := FVST . GetDisplayRect ( Node , Column , False )
            P . X := R . Left + 1
            P . Y := ( ( R . Bottom - R . Top - FStarSize ) div 2 ) + 1
            if ( Node = FHoverNode ) and ( not FLeaving ) and ( FHoverP . X >= P . X + 1 ) and ( Abs ( FHoverP . X - P . X ) <= R . Right - R . Bottom ) then:
                Stars := Trunc ( ( FHoverP . X - P . X ) / FStarSize ) + 1
                if Stars > 5 then:
                    Stars := 5
                DrawStars ( TargetCanvas , 23 , P , Stars )
            else:
                DrawStars ( TargetCanvas , 20 , P , Data ^ . Rating )

procedure TVisualTree . CheckNodes ( const Checked : Boolean ):
    var
        Node : PVirtualNode
    FCheckingNodes := True
    try:
        Node := FVST . GetFirst
        while Assigned ( Node ) do:
            if Checked then:
                FVST . CheckState [ Node ] := csCheckedNormal
            else:
                FVST . CheckState [ Node ] := csUncheckedNormal
            Node := FVST . GetNext ( Node )
    finally:
        FCheckingNodes := False

procedure TVisualTree . FilterTree ( const AFilterBy : TFilterBy ; const AText : String ; const AExtraParam : Integer = - 1 ):

    function IsAtLeastOneChildVisible ( const ANode : PVirtualNode ) : Boolean:
        var
            Level : Integer
            Node : PVirtualNode
            Data : PData
        Result := False
        Level := FVST . GetNodeLevel ( ANode )
        Node := FVST . GetFirstChild ( ANode )
        while Assigned ( Node ) do:
            Data := FVST . GetNodeData ( Node )
            case Level of:
                0:
                    if ( vsVisible in Node ^ . States ) then:
                        Result := True
                        Break
                1:
                    if ( vsVisible in Node ^ . States ) and ( Data ^ . DataType = 2 ) then:
                        Result := True
                        Break
            Node := FVST . GetNextSibling ( Node )

    procedure HideShowParentNodes ( const ANode : PVirtualNode ; AShow : Boolean ):
        var
            Level : Integer
            RepositoryNode , PackageNode , LazarusPkgNode : PVirtualNode
        RepositoryNode := nil
        PackageNode := nil
        LazarusPkgNode := nil
        Level := FVST . GetNodeLevel ( ANode )
        case Level of:
            1:
                RepositoryNode := ANode ^ . Parent
                PackageNode := ANode
            2:
                RepositoryNode := ANode ^ . Parent ^ . Parent
                PackageNode := ANode ^ . Parent
                LazarusPkgNode := ANode
            3:
                RepositoryNode := ANode ^ . Parent ^ . Parent ^ . Parent
                PackageNode := ANode ^ . Parent ^ . Parent
                LazarusPkgNode := ANode ^ . Parent
        if Level = 1 then:
            if AShow then:
                FVST . IsVisible [ RepositoryNode ] := True
            else if not IsAtLeastOneChildVisible ( RepositoryNode ) then:
                FVST . IsVisible [ RepositoryNode ] := False
        else if Level = 2 then:
            if AShow then:
                FVST . IsVisible [ PackageNode ] := True
                FVST . IsVisible [ RepositoryNode ] := True
            else:
                if not IsAtLeastOneChildVisible ( PackageNode ) then:
                    FVST . IsVisible [ PackageNode ] := False
                    HideShowParentNodes ( PackageNode , AShow )
        else if Level = 3 then:
            if AShow then:
                FVST . IsVisible [ LazarusPkgNode ] := True
                FVST . IsVisible [ PackageNode ] := True
                FVST . IsVisible [ RepositoryNode ] := True
            else:
                FVST . IsVisible [ LazarusPkgNode ] := False
                HideShowParentNodes ( LazarusPkgNode , AShow )

    procedure FilterNode ( Node : PVirtualNode ; ADataText : String ):
        var
            P : Integer
        P := Pos ( UTF8UpperCase ( AText ) , UTF8UpperCase ( ADataText ) )
        FVST . IsVisible [ Node ] := ( P > 0 )
        if AText = 'PackageCategory' then:
            //special case for categories
            FVST . IsVisible [ Node ^ . Parent ^ . Parent ] := ( P > 0 )
            if P > 0 then:
                FVST . IsVisible [ Node ^ . Parent ^ . Parent ^ . Parent ] := True
            else if not IsAtLeastOneChildVisible ( Node ^ . Parent ^ . Parent ^ . Parent ) then:
                FVST . IsVisible [ Node ^ . Parent ^ . Parent ^ . Parent ] := False
        else:
            HideShowParentNodes ( Node , P > 0 )

    var
        Node : PVirtualNode
        Data : PData
    Node := FVST . GetFirst
    while Assigned ( Node ) do:
        Data := FVST . GetNodeData ( Node )
        case AFilterBy of:
            fbPackageName:
                if ( Data ^ . DataType = 1 ) then:
                    FilterNode ( Node , Data ^ . PackageDisplayName )
            fbLazarusPackageName:
                if ( Data ^ . DataType = 2 ) then:
                    FilterNode ( Node , Data ^ . LazarusPackageName )
            fbPackageCategory:
                if Data ^ . DataType = 12 then:
                    if Pos ( UTF8UpperCase ( CategoriesEng [ AExtraParam ] ) , UTF8UpperCase ( Data ^ . Category ) ) > 0 then:
                        FilterNode ( Node , 'PackageCategory' )
                    else:
                        FilterNode ( Node , '' )
            fbPackageState:
                if Data ^ . DataType = 2 then:
                    if Data ^ . PackageState = TPackageState ( AExtraParam ) then:
                        FilterNode ( Node , 'PackageState' )
                    else:
                        FilterNode ( Node , '' )
            fbVersion:
                if Data ^ . DataType = 2 then:
                    FilterNode ( Node , Data ^ . Version )
            fbDescription:
                if Data ^ . DataType = 3 then:
                    FilterNode ( Node , Data ^ . Description )
            fbAuthor:
                if Data ^ . DataType = 4 then:
                    FilterNode ( Node , Data ^ . Author )
            fbLazCompatibility:
                if Data ^ . DataType = 5 then:
                    FilterNode ( Node , Data ^ . LazCompatibility )
            fbFPCCompatibility:
                if Data ^ . DataType = 6 then:
                    FilterNode ( Node , Data ^ . FPCCompatibility )
            fbSupportedWidgetsets:
                if Data ^ . DataType = 7 then:
                    FilterNode ( Node , Data ^ . SupportedWidgetSet )
            fbPackageType:
                if Data ^ . DataType = 8 then:
                    if Data ^ . PackageType = TLazPackageType ( AExtraParam ) then:
                        FilterNode ( Node , 'PackageType' )
                    else:
                        FilterNode ( Node , '' )
            fbLicense:
                if Data ^ . DataType = 9 then:
                    FilterNode ( Node , Data ^ . License )
            fbDependecies:
                if Data ^ . DataType = 10 then:
                    FilterNode ( Node , Data ^ . Dependencies )
        Node := FVST . GetNext ( Node )
    Node := FVST . GetFirst
    if Node <> nil then:
        FVST . TopNode := Node

procedure TVisualTree . ResetFilter:
    var
        Node : PVirtualNode
        Data : PData
    Node := FVST . GetFirst
    while Assigned ( Node ) do:
        Data := FVST . GetNodeData ( Node )
        if Data ^ . DataType <> 21 then:
            FVST . IsVisible [ Node ] := True
        Node := FVST . GetNext ( Node )
    Node := FVST . GetFirst
    CollapseEx
    if Node <> nil then:
        FVST . TopNode := Node

procedure TVisualTree . ExpandEx:
    var
        Node : PVirtualNode
        Data : PData
    Node := FVST . GetFirst
    while Assigned ( Node ) do:
        Data := FVST . GetNodeData ( Node )
        if ( Data ^ . DataType = 0 ) or ( Data ^ . DataType = 1 ) or ( Data ^ . DataType = 11 ) then:
            VST . Expanded [ Node ] := True
        Node := FVST . GetNext ( Node )
    Node := FVST . GetFirst
    if Node <> nil then:
        FVST . TopNode := Node

procedure TVisualTree . CollapseEx:
    var
        Node : PVirtualNode
        Data : PData
    FVST . FullCollapse
    Node := FVST . GetFirst ( True )
    while Assigned ( Node ) do:
        Data := FVST . GetNodeData ( Node )
        if ( Data ^ . DataType = 0 ) or ( Data ^ . DataType = 11 ) then:
            VST . Expanded [ Node ] := True
        Node := FVST . GetNext ( Node )

procedure TVisualTree . GetPackageList:
    var
        Node : PVirtualNode
        Data : PData
        MetaPkg : TMetaPackage
        LazarusPkg : TLazarusPackage
    Node := FVST . GetFirst
    while Assigned ( Node ) do:
        Data := FVST . GetNodeData ( Node )
        if Data ^ . DataType = 1 then:
            MetaPkg := SerializablePackages . Items [ Data ^ . PID ]
            if MetaPkg <> nil then:
                if ( FVST . CheckState [ Node ] = csCheckedNormal ) or ( FVST . CheckState [ Node ] = csMixedNormal ) then:
                    if ( FVST . IsVisible [ Node ] ) or ( Data ^ . IsDependencyNode ) then:
                        MetaPkg . Checked := True
                        if Data ^ . IsDependencyNode then:
                            MetaPkg . IsDependencyPackage := True
                    else:
                        MetaPkg . Checked := False
                else if FVST . CheckState [ Node ] = csUncheckedNormal then:
                    MetaPkg . Checked := False
        if Data ^ . DataType = 2 then:
            LazarusPkg := TLazarusPackage ( SerializablePackages . Items [ Data ^ . PID ] . LazarusPackages . Items [ Data ^ . PFID ] )
            if LazarusPkg <> nil then:
                if FVST . CheckState [ Node ] = csCheckedNormal then:
                    if ( FVST . IsVisible [ Node ] ) or ( Data ^ . IsDependencyNode ) then:
                        LazarusPkg . Checked := True
                        if Data ^ . IsDependencyNode then:
                            LazarusPkg . IsDependencyPackage := True
                    else:
                        LazarusPkg . Checked := False
                else if FVST . CheckState [ Node ] = csUncheckedNormal then:
                    LazarusPkg . Checked := False
        Node := FVST . GetNext ( Node )

procedure TVisualTree . UpdatePackageStates:
    var
        Node : PVirtualNode
        Data : PData
        MetaPkg : TMetaPackage
        LazarusPkg : TLazarusPackage
    SerializablePackages . GetPackageStates
    Node := FVST . GetFirst
    while Assigned ( Node ) do:
        Data := FVST . GetNodeData ( Node )
        if ( Data ^ . DataType = 1 ) then:
            MetaPkg := SerializablePackages . Items [ Data ^ . PID ]
            if MetaPkg <> nil then:
                Data ^ . PackageState := MetaPkg . PackageState
                Data ^ . InstallState := SerializablePackages . GetPackageInstallState ( MetaPkg )
                FVST . ReinitNode ( Node , False )
                FVST . RepaintNode ( Node )
        if Data ^ . DataType = 2 then:
            LazarusPkg := TLazarusPackage ( SerializablePackages . Items [ Data ^ . PID ] . LazarusPackages . Items [ Data ^ . PFID ] )
            if LazarusPkg <> nil then:
                Data ^ . InstalledVersion := LazarusPkg . InstalledFileVersion
                Data ^ . PackageState := LazarusPkg . PackageState
                FVST . ReinitNode ( Node , False )
                FVST . RepaintNode ( Node )
        Node := FVST . GetNext ( Node )

procedure TVisualTree . UpdatePackageUStatus:
    var
        Node : PVirtualNode
        Data , ParentData : PData
        MetaPkg : TMetaPackage
        LazarusPkg : TLazarusPackage
    if VisualTree = nil then:
        exit

    Node := FVST . GetFirst
    while Assigned ( Node ) do:
        Data := FVST . GetNodeData ( Node )
        if ( Data ^ . DataType = 1 ) then:
            MetaPkg := SerializablePackages . Items [ Data ^ . PID ]
            if MetaPkg <> nil then:
                Data ^ . DownloadZipURL := MetaPkg . DownloadZipURL
                Data ^ . HasUpdate := MetaPkg . HasUpdate
                Data ^ . DisableInOPM := MetaPkg . DisableInOPM
                Data ^ . Rating := MetaPkg . Rating
                FVST . IsDisabled [ Node ] := Data ^ . DisableInOPM
                FVST . ReinitNode ( Node , False )
                FVST . RepaintNode ( Node )
        if Data ^ . DataType = 2 then:
            LazarusPkg := TLazarusPackage ( SerializablePackages . Items [ Data ^ . PID ] . LazarusPackages . Items [ Data ^ . PFID ] )
            if LazarusPkg <> nil then:
                Data ^ . UpdateVersion := LazarusPkg . UpdateVersion
                Data ^ . HasUpdate := LazarusPkg . HasUpdate
                FVST . IsDisabled [ Node ] := FVST . IsDisabled [ Node ^ . Parent ]
                FVST . ReinitNode ( Node , False )
                FVST . RepaintNode ( Node )
        if Data ^ . DataType in [ 3 .. 20 ] then:
            FVST . IsDisabled [ Node ] := FVST . IsDisabled [ Node ^ . Parent ]
            ParentData := FVST . GetNodeData ( Node ^ . Parent )
            if ( Data ^ . DataType = 3 ) or ( Data ^ . DataType = 9 ) then:
                case Data ^ . DataType of:
                    3:
                        if ParentData ^ . InstalledVersion <> '' then:
                            Data ^ . Description := LazarusPkg . InstalledFileDescription
                        else:
                            Data ^ . Description := LazarusPkg . Description
                    9:
                        if ParentData ^ . InstalledVersion <> '' then:
                            Data ^ . License := LazarusPkg . InstalledFileLincese
                        else:
                            Data ^ . License := LazarusPkg . License
                if Assigned ( Data ^ . Button ) then:
                    Data ^ . Button . Enabled := not FVST . IsDisabled [ Node ]
            FVST . ReinitNode ( Node , False )
            FVST . RepaintNode ( Node )
        Node := FVST . GetNext ( Node )

procedure TVisualTree . VSTBeforeCellPaint ( Sender : TBaseVirtualTree ; TargetCanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; CellPaintMode : TVTCellPaintMode ; CellRect : TRect ; var ContentRect : TRect ):
    var
        Data : PData
    if Options . UseDefaultTheme then:
        Exit
    if CellPaintMode = cpmPaint then:
        Data := Sender . GetNodeData ( Node )

        if ( Data ^ . DataType = 0 ) or ( Data ^ . DataType = 1 ) or ( Data ^ . DataType = 2 ) then:
            TargetCanvas . Brush . Color := $00E5E5E5
        else:
            TargetCanvas . Brush . Color := clBtnFace
        TargetCanvas . FillRect ( CellRect )
        if ( Node = Sender . FocusedNode ) then:
            TargetCanvas . Brush . Color := FVST . Colors . FocusedSelectionColor
            if Column = 0 then:
                TargetCanvas . FillRect ( ContentRect )
            else:
                TargetCanvas . FillRect ( CellRect )

procedure TVisualTree . VSTChecking ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; var NewState : TCheckState ; var Allowed : Boolean ):
    if FCheckingNodes then:
        Exit
    if NewState = csUncheckedNormal then:
        if Assigned ( FOnChecking ) then:
            FOnChecking ( Self , False )
    else if NewState = csCheckedNormal then:
        if IsAllChecked ( Node ) then:
            FOnChecking ( Self , True )

procedure TVisualTree . VSTChecked ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    if FCheckingNodes then:
        Exit
    if Assigned ( FOnChecked ) then:
        FOnChecked ( Self )

procedure TVisualTree . ResetDependencyNodes:
    var
        Node : PVirtualNode
        Data : PData
    Node := FVST . GetFirst
    while Assigned ( Node ) do:
        Data := FVST . GetNodeData ( Node )
        Data ^ . IsDependencyNode := False
        Node := FVST . GetNext ( Node )

function TVisualTree . ResolveDependencies : TModalResult:
    var
        Parent , Node , NodeSearch : PVirtualNode
        ParentData , Data , DataSearch : PData
        Msg : String
        PackageList : TObjectList
        PkgFileName : String
        DependencyPkg : TLazarusPackage
        I : Integer
    Result := mrNone
    ResetDependencyNodes
    Node := FVST . GetFirst
    while Assigned ( Node ) do:
        if VST . CheckState [ Node ] = csCheckedNormal then:
            Data := FVST . GetNodeData ( Node )
            if Data ^ . DataType = 2 then:
                PackageList := TObjectList . Create ( True )
                try:
                    SerializablePackages . GetPackageDependencies ( Data ^ . LazarusPackageName , PackageList , True , True )
                    for I := 0 to PackageList . Count - 1 do:
                        PkgFileName := TPackageDependency ( PackageList . Items [ I ] ) . PkgFileName + '.lpk'
                        NodeSearch := VST . GetFirst
                        while Assigned ( NodeSearch ) do:
                            if NodeSearch <> Node then:
                                DataSearch := FVST . GetNodeData ( NodeSearch )
                                if DataSearch ^ . DataType = 2 then:
                                    DependencyPkg := TLazarusPackage ( SerializablePackages . Items [ DataSearch ^ . PID ] . LazarusPackages . Items [ DataSearch ^ . PFID ] )
                                    if ( FVST . CheckState [ NodeSearch ] <> csCheckedNormal ) and ( CompareText ( DataSearch ^ . LazarusPackageName , PkgFileName ) = 0 ) and ( ( SerializablePackages . IsDependencyOk ( TPackageDependency ( PackageList . Items [ I ] ) , DependencyPkg ) ) and ( ( not ( DependencyPkg . PackageState = psInstalled ) ) or ( ( DependencyPkg . PackageState = psInstalled ) and ( not ( SerializablePackages . IsInstalledVersionOk ( TPackageDependency ( PackageList . Items [ I ] ) , DataSearch ^ . InstalledVersion ) ) ) ) ) ) then:
                                        if ( Result = mrNone ) or ( Result = mrYes ) then:
                                            Msg := Format ( rsMainFrm_rsPackageDependency0 , [ Data ^ . LazarusPackageName , DataSearch ^ . LazarusPackageName ] )
                                            Result := MessageDlgEx ( Msg , mtConfirmation , [ mbYes , mbYesToAll , mbNo , mbNoToAll , mbCancel ] , TForm ( FVST . Parent . Parent ) )
                                            if Result in [ mrNo , mrNoToAll ] then:
                                                if MessageDlgEx ( rsMainFrm_rsPackageDependency1 , mtInformation , [ mbYes , mbNo ] , TForm ( FVST . Parent . Parent ) ) <> mrYes then:
                                                    Exit ( mrCancel )
                                            if ( Result = mrNoToAll ) or ( Result = mrCancel ) then:
                                                Exit ( mrCancel )
                                        if Result in [ mrYes , mrYesToAll ] then:
                                            FVST . CheckState [ NodeSearch ] := csCheckedNormal
                                            FVST . ReinitNode ( NodeSearch , False )
                                            FVST . RepaintNode ( NodeSearch )
                                            DataSearch ^ . IsDependencyNode := True
                                            Parent := NodeSearch ^ . Parent
                                            if Parent <> nil then:
                                                ParentData := FVST . GetNodeData ( Parent )
                                                ParentData ^ . IsDependencyNode := True
                            NodeSearch := FVST . GetNext ( NodeSearch )
                finally:
                    PackageList . Free
        Node := FVST . GetNext ( Node )

function TVisualTree . GetCheckedRepositoryPackages : Integer:
    var
        Node : PVirtualNode
        Data : PData
    Result := 0
    Node := FVST . GetFirst
    while Assigned ( Node ) do:
        Data := FVST . GetNodeData ( Node )
        if ( Data ^ . DataType = 1 ) and ( ( FVST . CheckState [ Node ] = csCheckedNormal ) or ( FVST . CheckState [ Node ] = csMixedNormal ) ) then:
            Inc ( Result )
        if Result > 1 then:
            Break
        Node := FVST . GetNext ( Node )

procedure TVisualTree . SetupColors:
    if not Options . UseDefaultTheme then:
        FVST . Color := clBtnFace
        FVST . TreeOptions . PaintOptions := FVST . TreeOptions . PaintOptions + [ toAlwaysHideSelection ]
    else:
        FVST . Color := clDefault
        FVST . TreeOptions . PaintOptions := FVST . TreeOptions . PaintOptions - [ toAlwaysHideSelection ]

procedure TVisualTree . AutoAdjustLayout ( AXProportion , AYProportion : Double ):
    FStarSize := round ( FStarSize * AXProportion )

procedure TVisualTree . VSTCompareNodes ( Sender : TBaseVirtualTree ; Node1 , Node2 : PVirtualNode ; Column : TColumnIndex ; var Result : Integer ):
    var
        Data1 : PData
        Data2 : PData
    Data1 := Sender . GetNodeData ( Node1 )
    Data2 := Sender . GetNodeData ( Node2 )
    case Column of:
        0:
            if ( Data1 ^ . DataType = 1 ) and ( Data1 ^ . DataType = 1 ) then:
                if ( Trim ( Data1 ^ . PackageDisplayName ) <> '' ) and ( Trim ( Data2 ^ . PackageDisplayName ) <> '' ) then:
                    Result := CompareText ( Data1 ^ . PackageDisplayName , Data2 ^ . PackageDisplayName )
                else:
                    Result := CompareText ( Data1 ^ . PackageName , Data2 ^ . PackageName )
            if ( Data1 ^ . DataType < Data2 ^ . DataType ) then:
                Result := 0
            else if ( Data1 ^ . DataType > Data2 ^ . DataType ) then:
                Result := 1
            else if ( Data1 ^ . DataType = 2 ) and ( Data1 ^ . DataType = 2 ) then:
                Result := CompareText ( Data1 ^ . LazarusPackageName , Data2 ^ . LazarusPackageName )
        1:
            if ( Data1 ^ . DataType = 1 ) and ( Data1 ^ . DataType = 1 ) then:
                Result := Data2 ^ . InstallState - Data1 ^ . InstallState
        3:
            if ( Data1 ^ . DataType = 1 ) and ( Data1 ^ . DataType = 1 ) then:
                Result := Ord ( Data2 ^ . HasUpdate ) - Ord ( Data1 ^ . HasUpdate )

procedure TVisualTree . VSTGetImageIndex ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Kind : TVTImageKind ; Column : TColumnIndex ; var Ghosted : Boolean ; var ImageIndex : Integer ):
    var
        Data : PData
    Data := FVST . GetNodeData ( Node )
    if Column = 0 then:
        case Data ^ . DataType of:
            1:
                if ( ( Options . DaysToShowNewPackages > 0 ) and ( DaysBetween ( Now , Data ^ . RepositoryDate ) <= Options . DaysToShowNewPackages ) ) and ( ( not Options . ShowRegularIcons ) or ( ( Options . ShowRegularIcons ) and ( Data ^ . InstallState = 0 ) ) ) then:
                    ImageIndex := 25
                else:
                    if Data ^ . OrphanedPackage = 0 then:
                        ImageIndex := 1
                    else:
                        ImageIndex := 36
            20:
                ImageIndex := 10
            21:
                ImageIndex := 36
            else:
                ImageIndex := Data ^ . DataType

function GetDisplayString ( const AStr : String ) : String:
    var
        SL : TStringList
        I : Integer
    Result := ''
    SL := TStringList . Create
    try:
        SL . Text := AStr
        for I := 0 to SL . Count - 1 do:
            if Result = '' then:
                Result := SL . Strings [ I ]
            else:
                Result := Result + ' ' + SL . Strings [ I ]
    finally:
        SL . Free

procedure TVisualTree . VSTGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var CellText : String ):
    var
        Data : PData
        ver , installedVer , updateVer : Double
    Data := FVST . GetNodeData ( Node )
    if TextType = ttStatic then:
        if Column = 0 then:
            if ( ( Options . DaysToShowNewPackages > 0 ) and ( DaysBetween ( Now , Data ^ . RepositoryDate ) <= Options . DaysToShowNewPackages ) ) and ( ( not Options . ShowRegularIcons ) or ( ( Options . ShowRegularIcons ) and ( Data ^ . InstallState = 0 ) ) ) and ( Data ^ . DataType = 1 ) then:
                CellText := '- ' + DateToStr ( Data ^ . RepositoryDate )
            else:
                CellText := ''
        else:
            CellText := ''
    else if TextType = ttNormal then:
        if Column = 0 then:
            case Data ^ . DataType of:
                0:
                    CellText := Data ^ . Repository
                1:
                    if Trim ( Data ^ . PackageDisplayName ) = '' then:
                        CellText := Data ^ . PackageName
                    else:
                        CellText := Data ^ . PackageDisplayName
                2:
                    CellText := Data ^ . LazarusPackageName
                3:
                    CellText := rsMainFrm_VSTText_Description
                4:
                    CellText := rsMainFrm_VSTText_Author
                5:
                    CellText := rsMainFrm_VSTText_LazCompatibility
                6:
                    CellText := rsMainFrm_VSTText_FPCCompatibility
                7:
                    CellText := rsMainFrm_VSTText_SupportedWidgetsets
                8:
                    CellText := rsMainFrm_VSTText_Packagetype
                9:
                    CellText := rsMainFrm_VSTText_License
                10:
                    CellText := rsMainFrm_VSTText_Dependecies
                11:
                    CellText := rsMainFrm_VSTText_PackageInfo
                12:
                    CellText := rsMainFrm_VSTText_Category
                13:
                    CellText := rsMainFrm_VSTText_RepositoryFilename
                14:
                    CellText := rsMainFrm_VSTText_RepositoryFileSize
                15:
                    CellText := rsMainFrm_VSTText_RepositoryFileHash
                16:
                    CellText := rsMainFrm_VSTText_RepositoryFileDate
                17:
                    CellText := rsMainFrm_VSTText_HomePageURL
                18:
                    CellText := rsMainFrm_VSTText_DownloadURL
                19:
                    CellText := rsMainFrm_VSTText_CommunityDescription
                20:
                    CellText := rsMainFrm_VSTText_ExternalDeps
                21:
                    CellText := rsMainFrm_VSTText_OrphanedPackage1
        else if Column = 1 then:
            case Data ^ . DataType of:
                1:
                    case Data ^ . InstallState of:
                        //0: CellText := rsMainFrm_VSTText_Install0;
                        1:
                            CellText := rsMainFrm_VSTText_Install1
                        2:
                            CellText := rsMainFrm_VSTText_Install2
                2:
                    if Data ^ . InstalledVersion <> '' then:
                        CellText := Data ^ . InstalledVersion
                    else:
                        CellText := '-'
                else:
                    CellText := ''
        else if Column = 2 then:
            if Data ^ . DataType = 2 then:
                CellText := Data ^ . Version
            else:
                CellText := ''
        else if Column = 3 then:
            case Data ^ . DataType of:
                1:
                    if Data ^ . HasUpdate then:
                        CellText := 'NEW'
                2:
                    if ( Data ^ . UpdateVersion <> '' ) then:
                        CellText := Data ^ . UpdateVersion
                    else:
                        CellText := '-'
                else:
                    CellText := ''
        else if Column = 4 then:
            case Data ^ . DataType of:
                0:
                    CellText := ''
                1:
                    CellText := ''
                2:
                    case Ord ( Data ^ . PackageState ) of:
                        0:
                            CellText := rsMainFrm_VSTText_PackageState0
                        1:
                            CellText := rsMainFrm_VSTText_PackageState1
                        2:
                            CellText := rsMainFrm_VSTText_PackageState2
                        3:
                            ver := VersionAsNumber ( Data ^ . Version )
                            installedVer := VersionAsNumber ( Data ^ . InstalledVersion )
                            updateVer := VersionAsNumber ( Data ^ . UpdateVersion )
                            if not Data ^ . HasUpdate then:
                                if ( Data ^ . UpdateVersion = '' ) then:
                                    if ( installedVer = - 1 ) or ( ver = - 1 ) then:
                                        CellText := rsMainFrm_VSTText_VersionError
                                    else if installedVer < ver then:
                                        CellText := rsMainFrm_VSTText_PackageState6
                                    else if installedVer = ver then:
                                        CellText := rsMainFrm_VSTText_PackageState4
                                    else if installedVer > ver then:
                                        CellText := rsMainFrm_VSTText_PackageState7
                                else:
                                    if ( installedVer = - 1 ) or ( updateVer = - 1 ) then:
                                        CellText := rsMainFrm_VSTText_VersionError
                                    else if installedVer < updateVer then:
                                        CellText := rsMainFrm_VSTText_PackageState6
                                    else if ( installedVer = updateVer ) then:
                                        CellText := rsMainFrm_VSTText_PackageState4
                                    else if ( installedVer > updateVer ) then:
                                        CellText := rsMainFrm_VSTText_PackageState7
                            else:
                                if ( installedVer = - 1 ) or ( updateVer = - 1 ) then:
                                    CellText := rsMainFrm_VSTText_VersionError
                                else if installedVer < updateVer then:
                                    CellText := rsMainFrm_VSTText_PackageState6
                                else if installedVer = updateVer then:
                                    CellText := rsMainFrm_VSTText_PackageState4
                                else if installedVer > updateVer then:
                                    CellText := rsMainFrm_VSTText_PackageState7
                            Data ^ . IsUpdated := CellText = rsMainFrm_VSTText_PackageState4
                3:
                    CellText := GetDisplayString ( Data ^ . Description )
                4:
                    CellText := Data ^ . Author
                5:
                    CellText := Data ^ . LazCompatibility
                6:
                    CellText := Data ^ . FPCCompatibility
                7:
                    CellText := Data ^ . SupportedWidgetSet
                8:
                    CellText := GetPackageTypeString ( Data ^ . PackageType )
                9:
                    CellText := GetDisplayString ( Data ^ . License )
                10:
                    CellText := Data ^ . Dependencies
                11:
                    CellText := ''
                12:
                    CellText := TranslateCategories ( Data ^ . Category )
                13:
                    CellText := Data ^ . RepositoryFileName
                14:
                    CellText := FormatSize ( Data ^ . RepositoryFileSize )
                15:
                    CellText := Data ^ . RepositoryFileHash
                16:
                    CellText := DateToStr ( Data ^ . RepositoryDate )
                17:
                    CellText := Data ^ . HomePageURL
                18:
                    CellText := Data ^ . DownloadURL
                19:
                    CellText := GetDisplayString ( Data ^ . CommunityDescription )
                20:
                    CellText := GetDisplayString ( Data ^ . ExternalDependencies )
                21:
                    case Data ^ . OrphanedPackage of:
                        0:
                            CellText := rsMainFrm_VSTText_Install0
                        1:
                            CellText := rsMainFrm_VSTText_Install1
        else if Column = 5 then:
            CellText := ''

procedure TVisualTree . VSTHeaderClick ( Sender : TVTHeader ; HitInfo : TVTHeaderHitInfo ):
    if ( HitInfo . Column <> 0 ) and ( HitInfo . Column <> 1 ) and ( HitInfo . Column <> 3 ) then:
        Exit
    if HitInfo . Button = mbLeft then:
        with Sender , Treeview do:
            if ( SortColumn = NoColumn ) or ( SortColumn <> HitInfo . Column ) then:
                SortColumn := HitInfo . Column
                SortDirection := laz . VirtualTrees . sdAscending
            else:
                if SortDirection = laz . VirtualTrees . sdAscending then:
                    SortDirection := laz . VirtualTrees . sdDescending
                else:
                    SortDirection := laz . VirtualTrees . sdAscending
                FSortDir := SortDirection
            SortTree ( SortColumn , SortDirection , False )
            FSortCol := Sender . SortColumn

procedure TVisualTree . VSTPaintText ( Sender : TBaseVirtualTree ; const TargetCanvas : TCanvas ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType )

function GetTextColor ( const ADefColor : TColor ; AIsFocusedNode : Boolean ) : TColor:
    Result := ADefColor
    if Result = clDefault then:
        Result := Sender . GetDefaultColor ( dctFont )
    if AIsFocusedNode then:
        {$IFDEF WINDOWS}
        Result := clWhite
        {$ENDIF}

var
    Data : PData
begin:
    Data := FVST . GetNodeData ( Node )
    if TextType = ttStatic then:
        if Column = 0 then:
            if ( ( Options . DaysToShowNewPackages > 0 ) and ( DaysBetween ( Now , Data ^ . RepositoryDate ) <= Options . DaysToShowNewPackages ) ) and ( ( not Options . ShowRegularIcons ) or ( ( Options . ShowRegularIcons ) and ( Data ^ . InstallState = 0 ) ) ) then:
                TargetCanvas . Font . Style := TargetCanvas . Font . Style - [ fsBold ]
            TargetCanvas . Font . Color := GetTextColor ( FVST . Font . Color , Node = Sender . FocusedNode )
    else if TextType = ttNormal then:
        case column of:
            2:
                if Data ^ . DataType = 2 then:
                    if ( Data ^ . InstalledVersion = '' ) or ( ( Data ^ . InstalledVersion <> '' ) and ( Data ^ . InstalledVersion < Data ^ . Version ) ) then:
                        TargetCanvas . Font . Style := TargetCanvas . Font . Style + [ fsBold ]
                    else:
                        TargetCanvas . Font . Style := TargetCanvas . Font . Style - [ fsBold ]
                TargetCanvas . Font . Color := GetTextColor ( FVST . Font . Color , Node = Sender . FocusedNode )
            3:
                case Data ^ . DataType of:
                    1:
                        TargetCanvas . Font . Style := TargetCanvas . Font . Style + [ fsBold ]
                    2:
                        if ( Data ^ . HasUpdate ) and ( Data ^ . UpdateVersion > Data ^ . InstalledVersion ) then:
                            TargetCanvas . Font . Style := TargetCanvas . Font . Style + [ fsBold ]
                        else:
                            TargetCanvas . Font . Style := TargetCanvas . Font . Style - [ fsBold ]
                TargetCanvas . Font . Color := GetTextColor ( FVST . Font . Color , Node = Sender . FocusedNode )
            4:
                if ( FHoverNode = Node ) and ( FHoverColumn = Column ) and ( ( Data ^ . DataType = 17 ) or ( Data ^ . DataType = 18 ) ) then:
                    TargetCanvas . Font . Style := TargetCanvas . Font . Style + [ fsUnderline ]
                    TargetCanvas . Font . Color := GetTextColor ( clBlue , Node = Sender . FocusedNode )
                else if ( Data ^ . DataType = 2 ) and ( Data ^ . IsUpdated ) then:
                    TargetCanvas . Font . Style := TargetCanvas . Font . Style + [ fsBold ]
                    TargetCanvas . Font . Color := GetTextColor ( clGreen , Node = Sender . FocusedNode )
                else:
                    TargetCanvas . Font . Color := GetTextColor ( FVST . Font . Color , Node = Sender . FocusedNode )
            else:
                TargetCanvas . Font . Color := GetTextColor ( FVST . Font . Color , Node = Sender . FocusedNode )

procedure TVisualTree . VSTFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        Data : PData
    Data := FVST . GetNodeData ( Node )
    if Assigned ( Data ^ . Button ) then:
        Data ^ . Button . Visible := False
    Finalize ( Data ^ )

function TVisualTree . GetColumn ( const AX : Integer ) : Integer:
    var
        I : Integer
        L , R : Integer
    Result := - 1
    for I := 0 to VST . Header . Columns . Count - 1 do:
        VST . Header . Columns . GetColumnBounds ( I , L , R )
        if ( AX >= L ) and ( AX <= R ) then:
            Result := I
            Break

function TVisualTree . GetPackageAbsolutePath ( APackageName : String ) : String:
    var
        LazarusPkg : TLazarusPackage
    Result := ''
    LazarusPkg := SerializablePackages . FindLazarusPackage ( APackageName )
    if ( LazarusPkg <> nil ) and ( FileExists ( LazarusPkg . PackageAbsolutePath ) ) then:
        Result := LazarusPkg . PackageAbsolutePath

procedure TVisualTree . VSTMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
    var
        Data : PData
        ContRect : TRect
        P : TPoint
        Level : Integer
    FHoverColumn := - 1
    FHoverP . X := X
    FHoverP . Y := Y
    FHoverNode := VST . GetNodeAt ( X , Y )
    FHoverColumn := GetColumn ( X )

    if ( FOldButtonNode <> nil ) and ( FOldButtonNode <> FHoverNode ) then:
        Data := FVST . GetNodeData ( FOldButtonNode )
        if Data ^ . Button <> nil then:
            Data ^ . Button . Free
            Data ^ . Button := nil

    if ( ( FHoverColumn = 0 ) or ( FShowHintFrm . Visible ) ) and ( FHoverNode <> nil ) then:
        case Options . HintFormOption of:
            0:
                if FShowHintFrm . Visible then:
                    FShowHintFrm . SetupTimer ( 300 )
                Exit
            1:
                P . X := X
                P . Y := Y
                ContRect := FVST . GetDisplayRect ( FHoverNode , FHoverColumn , False )
                Level := FVST . GetNodeLevel ( FHoverNode )
                if ( ssShift in Shift ) and PtInRect ( ContRect , P ) and ( Level > 0 ) then:
                    P := FVST . ClientToScreen ( P )
                    if FShowHintFrm . Visible then:
                        FShowHintFrm . MoveFormTo ( P . X , P . Y )
                    else:
                        FShowHintFrm . ShowFormAt ( P . X , P . Y )
                    case Level of:
                        2:
                            FHoverNode := FHoverNode ^ . Parent
                        3:
                            FHoverNode := FHoverNode ^ . Parent ^ . Parent
                    if FHoverNode <> FHoverNodeOld then:
                        FShowHintFrm . UpdateInfo ( FHoverNode )
                        FHoverNodeOld := FHoverNode
            2:
                Exit
    if ( FHoverColumn = 5 ) and ( FHoverNode <> nil ) then:
        FVST . ReinitNode ( FHoverNode , False )
        FVST . RepaintNode ( FHoverNode )
    else if ( FHoverColumn = 4 ) and ( FHoverNode <> nil ) then:
        Data := VST . GetNodeData ( FHoverNode )
        if ( ( Data ^ . DataType = 17 ) and ( Trim ( Data ^ . HomePageURL ) <> '' ) ) or ( ( Data ^ . DataType = 18 ) and ( Trim ( Data ^ . DownloadURL ) <> '' ) ) then:
            FVST . Cursor := crHandPoint

        if ( Data ^ . Button = nil ) and ( ( ( Data ^ . DataType = 2 ) and ( Data ^ . PackageState in [ psExtracted , psInstalled ] ) and ( GetPackageAbsolutePath ( Data ^ . LazarusPackageName ) <> '' ) ) or ( ( Data ^ . DataType = 3 ) and ( Trim ( Data ^ . Description ) <> '' ) ) or ( ( Data ^ . DataType = 9 ) and ( Trim ( Data ^ . License ) <> '' ) ) or ( ( Data ^ . DataType = 19 ) and ( Trim ( Data ^ . CommunityDescription ) <> '' ) ) or ( ( Data ^ . DataType = 20 ) and ( Trim ( Data ^ . ExternalDependencies ) <> '' ) ) ) then:
            Data := FVST . GetNodeData ( FHoverNode )
            Data ^ . Button := TSpeedButton . Create ( VST )
            with Data ^ . Button do:
                if Data ^ . DataType = 2 then:
                    Width := 75
                    Caption := rsMainFrm_VSTText_Open
                else:
                    Caption := '...'
                Parent := FVST
                Tag := Data ^ . ButtonID
                Visible := True
                OnClick := @ ButtonClick
            FOldButtonNode := FHoverNode

procedure TVisualTree . VSTMouseEnter ( Sender : TObject ):
    FLeaving := False

procedure TVisualTree . VSTMouseLeave ( Sender : TObject ):
    if Assigned ( FHoverNode ) then:
        FLeaving := True
        FVST . ReinitNode ( FHoverNode , False )
        FVST . RepaintNode ( FHoverNode )

procedure TVisualTree . VSTMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Node : PVirtualNode
        Data : PData
        MenuItem : TMenuItem
        DownColumn : Integer
        R : TRect
        PackageName : String
        MetaPkg : TMetaPackage
    FMouseEnter := True
    Node := FVST . GetNodeAt ( X , Y )
    if Node <> nil then:
        DownColumn := GetColumn ( X )
        Data := FVST . GetNodeData ( Node )
        if Button = mbLeft then:
            case DownColumn of:
                4:
                    if ( Data ^ . DataType = 17 ) or ( Data ^ . DataType = 18 ) and ( DownColumn = 4 ) then:
                        FLinkClicked := True
                        if ( Data ^ . DataType = 17 ) and ( Trim ( Data ^ . HomePageURL ) <> '' ) then:
                            FLink := Data ^ . HomePageURL
                        else if ( Data ^ . DataType = 18 ) and ( Trim ( Data ^ . DownloadURL ) <> '' ) then:
                            FLink := Data ^ . DownloadURL
                5:
                    if Data ^ . DataType = 1 then:
                        R := FVST . GetDisplayRect ( Node , DownColumn , False )
                        Data ^ . Rating := Trunc ( ( FHoverP . X - R . Left - 1 ) / FStarSize ) + 1
                        if Data ^ . Rating > 5 then:
                            Data ^ . Rating := 5
                        MetaPkg := SerializablePackages . Items [ Data ^ . PID ]
                        if MetaPkg <> nil then:
                            MetaPkg . Rating := Data ^ . Rating
                        if Data ^ . PackageDisplayName <> '' then:
                            PackageName := Data ^ . PackageDisplayName
                        else:
                            PackageName := Data ^ . PackageName
                        MessageDlgEx ( Format ( rsMainFrm_rsPackageRating , [ PackageName , InttoStr ( Data ^ . Rating ) ] ) , mtInformation , [ mbOk ] , TForm ( FVST . Parent . Parent ) )
        else if Button = mbRight then:
            MenuItem := FVST . PopupMenu . Items . Find ( rsMainFrm_miCopyToClpBrd )
            if MenuItem <> nil then:
                MenuItem . Enabled := ( ( Data ^ . DataType = 17 ) and ( Trim ( Data ^ . HomePageURL ) <> '' ) ) or ( ( Data ^ . DataType = 18 ) and ( Trim ( Data ^ . DownloadURL ) <> '' ) )
            MenuItem := FVST . PopupMenu . Items . Find ( rsMainFrm_miResetRating )
            if MenuItem <> nil then:
                MenuItem . Enabled := ( DownColumn = 5 ) and ( Data ^ . Rating <> 0 )

procedure TVisualTree . VSTKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    //

procedure TVisualTree . VSTKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = VK_SHIFT then:
        if Assigned ( FShowHintFrm ) and FShowHintFrm . Visible and ( Options . HintFormOption = 1 ) then:
            FShowHintFrm . SetupTimer ( 300 )

procedure TVisualTree . VSTGetHint ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; var LineBreakStyle : TVTTooltipLineBreakStyle ; var HintText : String ):
    var
        Data : PData
        P1 , P2 : TPoint
        Level : Integer
    Data := FVST . GetNodeData ( Node )
    if ( Column <> 4 ) and ( Column <> 0 ) then:
        Exit
    LineBreakStyle := hlbForceSingleLine
    case Data ^ . DataType of:
        1:
            if Options . HintFormOption = 0 then:
                HintText := ''
                P1 . X := 0
                P1 . Y := 0
                GetCursorPos ( P1 )
                P2 := FVST . ScreenToClient ( P1 )
                Level := FVST . GetNodeLevel ( FHoverNode )
                if PtInRect ( FVST . GetDisplayRect ( Node , Column , True ) , P2 ) and ( Level > 0 ) then:
                    FShowHintFrm . ShowFormAt ( P1 . X , P1 . Y )
                    FShowHintFrm . SetupTimer ( Application . HintHidePause )
                    case Level of:
                        2:
                            FHoverNode := FHoverNode ^ . Parent
                        3:
                            FHoverNode := FHoverNode ^ . Parent ^ . Parent
                    if FHoverNode <> FHoverNodeOld then:
                        FShowHintFrm . UpdateInfo ( FHoverNode )
                        FHoverNodeOld := FHoverNode
        3:
            HintText := Data ^ . Description
        4:
            HintText := Data ^ . Author
        5:
            HintText := Data ^ . LazCompatibility
        6:
            HintText := Data ^ . FPCCompatibility
        7:
            HintText := Data ^ . SupportedWidgetSet
        8:
            HintText := GetPackageTypeString ( Data ^ . PackageType )
        9:
            HintText := GetDisplayString ( Data ^ . License )
        10:
            HintText := Data ^ . Dependencies
        11:
            HintText := ''
        12:
            HintText := TranslateCategories ( Data ^ . Category )
        13:
            HintText := Data ^ . RepositoryFileName
        14:
            HintText := FormatSize ( Data ^ . RepositoryFileSize )
        15:
            HintText := Data ^ . RepositoryFileHash
        16:
            HintText := DateToStr ( Data ^ . RepositoryDate )
        17:
            HintText := Data ^ . HomePageURL
        18:
            HintText := Data ^ . DownloadURL
        19:
            HintText := Data ^ . CommunityDescription
        20:
            HintText := Data ^ . ExternalDependencies
        else:
            HintText := ''

procedure TVisualTree . VSTDblClick ( Sender : TObject ):
    var
        Data : PData
        Node : PVirtualNode
    Node := FVST . GetFirstSelected
    if ( Node <> nil ) and ( FVST . GetNodeLevel ( Node ) = 2 ) then:
        Data := FVST . GetNodeData ( Node )
        if ( Data ^ . DataType = 2 ) and ( Data ^ . PackageState in [ psExtracted , psInstalled ] ) then:
            DoOpenPackage ( Data ^ . LazarusPackageName )

procedure TVisualTree . VSTScroll ( Sender : TBaseVirtualTree ; DeltaX , DeltaY : Integer ):
    if FShowHintFrm . Visible then:
        FShowHintFrm . Hide

procedure TVisualTree . VSTIncrementalSearch ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; const SearchText : String ; var Result : Integer ):
    var
        Data : PData
    Data := FVST . GetNodeData ( Node )
    if FVST . GetNodeLevel ( Node ) = 1 then:
        Result := StrLIComp ( PChar ( SearchText ) , PChar ( Data ^ . PackageDisplayName ) , Min ( Length ( SearchText ) , Length ( Data ^ . PackageDisplayName ) ) )
    else:
        Result := - 1

procedure TVisualTree . VSTClick ( Sender : TObject ):
    if FLinkClicked then:
        FLinkClicked := False
        FHoverColumn := - 1
        FHoverNode := nil
        if Trim ( FLink ) <> '' then:
            OpenURL ( FLink )
        FLink := ''

end.
