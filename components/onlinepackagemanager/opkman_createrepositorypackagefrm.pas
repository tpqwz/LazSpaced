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
}

unit opkman_createrepositorypackagefrm

{$mode objfpc}
{$H+}

interface

// LCL
// IDEIntf
// LazUtils
// OpkMan
uses Classes , SysUtils , md5 , fpjson , laz . VirtualTrees , Forms , Controls , ExtCtrls , StdCtrls , Dialogs , Graphics , Buttons , EditBtn , LCLIntf , PackageIntf , FileUtil , LazFileUtils , Laz2_XMLCfg , opkman_serializablepackages , opkman_zipper , opkman_uploader

type
    TPackageOperation = ( poCreate , poSubmit )

    { TCreateRepositoryPackagesFrm }
    TCreateRepositoryPackagesFrm = class ( TForm ):
        bCancel : TButton
        bCreate : TButton
        Bevel1 : TBevel
        bHelp : TButton
        bOptions : TButton
        bSubmit : TButton
        cbJSONForUpdates : TCheckBox
        cbOrphanedPackage : TCheckBox
        edCategories : TEdit
        edFPCCompatibility : TEdit
        edSupportedWidgetset : TEdit
        edLazCompatibility : TEdit
        edPackageDir : TDirectoryEdit
        edDownloadURL : TEdit
        edDisplayName : TEdit
        edSVNURL : TEdit
        edHomePageURL : TEdit
        lbCategory : TLabel
        lbExternalDependencies : TLabel
        lbDownloadURL : TLabel
        lbDisplayName : TLabel
        lbSVNURL : TLabel
        lbFPCCompatibility : TLabel
        lbHomePageURL : TLabel
        lbLazCompatibility : TLabel
        lbOF1 : TLabel
        lbOF2 : TLabel
        lbOF3 : TLabel
        lbOF4 : TLabel
        lbPackagedir : TLabel
        lbSupportedWidgetSet : TLabel
        lbComDescr : TLabel
        mComDescr : TMemo
        mExternalDependencies : TMemo
        pnB : TPanel
        pnButtons : TPanel
        pnCategories : TPanel
        pnFPCCompatibility : TPanel
        pnSupportedWidgetset : TPanel
        pnLazCompatibility : TPanel
        pnPackageData : TPanel
        pnBrowse : TPanel
        pnCategory : TPanel
        pnMessage : TPanel
        pnPackages : TPanel
        pnData : TPanel
        SDD : TSelectDirectoryDialog
        spCategories : TSpeedButton
        spFPCCompatibility : TSpeedButton
        spSupportedWidgetset : TSpeedButton
        spLazCompatibility : TSpeedButton
        spMain : TSplitter
        procedure bCancelClick ( Sender : TObject )
        procedure bCreateClick ( Sender : TObject )
        procedure bHelpClick ( Sender : TObject )
        procedure bOptionsClick ( Sender : TObject )
        procedure bSubmitClick ( Sender : TObject )
        procedure cbOrphanedPackageClick ( Sender : TObject )
        procedure edDisplayNameKeyPress ( Sender : TObject ; var Key : char )
        procedure edPackageDirAcceptDirectory ( Sender : TObject ; Var Value : String )
        procedure edPackageDirButtonClick ( Sender : TObject )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : Boolean )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure spCategoriesClick ( Sender : TObject )
        private
        FVSTPackages : TLazVirtualStringTree
        FVSTPackageData : TLazVirtualStringTree
        FPackageZipper : TPackageZipper
        FPackageDir : String
        FPackageName : String
        FPackageFile : String
        FJSONFile : String
        FDestDir : String
        FPackageOperation : TPackageOperation
        FTyp : Integer
        FFocusChanging : Boolean
        FPreventClose : Boolean
        procedure VSTPackagesGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; {%H-} TextType : TVSTTextType ; var CellText : String )
        procedure VSTPackagesGetImageIndex ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; {%H-} Kind : TVTImageKind ; Column : TColumnIndex ; var {%H-} Ghosted : Boolean ; var ImageIndex : Integer )
        procedure VSTPackagesFocusChanging ( Sender : TBaseVirtualTree ; OldNode , {%H-} NewNode : PVirtualNode ; {%H-} OldColumn , {%H-} NewColumn : TColumnIndex ; var Allowed : Boolean )
        procedure VSTPackagesFocusChanged ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; {%H-} Column : TColumnIndex )
        procedure VSTPackagesChecked ( Sender : TBaseVirtualTree ; {%H-} Node : PVirtualNode )
        procedure VSTPackagesFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure VSTPackageDataGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; {%H-} TextType : TVSTTextType ; var CellText : String )
        procedure VSTPackageDataGetImageIndex ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; {%H-} Kind : TVTImageKind ; Column : TColumnIndex ; var {%H-} Ghosted : Boolean ; var ImageIndex : Integer )
        procedure VSTCompareNodes ( Sender : TBaseVirtualTree ; Node1 , Node2 : PVirtualNode ; Column : TColumnIndex ; var Result : Integer )
        procedure VSTPackageDataFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure DoOnZippError ( Sender : TObject ; AZipFile : String ; const AErrMsg : String )
        procedure DoOnZipCompleted ( Sender : TObject )
        //    function LoadPackageData(const APath: String; AData: PData): Boolean;
        procedure ShowHideControls ( const AType : Integer )
        procedure EnableDisableControls ( const AEnable : Boolean )
        procedure SaveExtraInfo ( const ANode : PVirtualNode )
        function TranslateCategories ( const AStr : String ) : String
        function CanCreate : Boolean
        function CreateJSON ( var AErrMsg : String ) : Boolean
        function CreateJSONForUpdates ( var AErrMsg : String ) : Boolean
        procedure DoOnUploadProgress ( Sender : TObject ; AFileName : String )
        procedure DoOnUploadError ( Sender : TObject ; AErrMsg : String )
        procedure DoOnUploadCompleted ( Sender : TObject )
        procedure CreatePackage
        procedure ChangeCursor ( ACursor : TCursor )
        public
        procedure SetType ( const ATyp : Integer )
        property DestDir : String read FDestDir write FDestDir
        property PackageFile : string read FPackageFile
        property JSONFile : String read FJSONFile

var
    CreateRepositoryPackagesFrm : TCreateRepositoryPackagesFrm

implementation

uses opkman_const , opkman_common , opkman_options , opkman_categoriesfrm , opkman_mainfrm , opkman_maindm , opkman_updates

{$R *.lfm}

const
    IMAGE_INDEX_MAP : array [ 0 .. 7 ] of Integer = ( IMG_PKG_PLUS , IMG_PKG_FILE , IMG_REPO_FILE , IMG_DESCRIPTION , IMG_AUTHOR , IMG_PKG_TYPE , IMG_DEPENDENCIES , IMG_LICENSE )

    { TCreateRepositoryPackagesFrm }

type
    PData = ^ TData
    TData = record:
        FPackageRelativePath : String
        FPackageBaseDir : String
        FFullPath : String
        FDataType : Integer
        FName : String
        FDisplayName : String
        FPackageType : TLazPackageType
        FAuthor : String
        FDescription : String
        FLicense : String
        FVersionAsString : String
        FDependenciesAsString : String
        FCategory : String
        FLazCompatibility : String
        FFPCCompatibility : String
        FSupportedWidgetSet : String
        FHomePageURL : String
        FDownloadURL : String
        FSVNURL : String
        FCommunityDescription : String
        FExternalDependencies : String
        FOrphanedPackage : Integer

procedure TCreateRepositoryPackagesFrm . FormCreate ( Sender : TObject ):
    Caption := rsCreateRepositoryPackageFrm_Caption
    lbPackagedir . Caption := rsCreateRepositoryPackageFrm_lbPackageDir_Caption
    pnMessage . Caption := rsCreateRepositoryPackageFrm_pnMessage_Caption
    edCategories . Text := ''
    lbLazCompatibility . Caption := rsCreateRepositoryPackageFrm_lbLazCompatibility_Caption
    lbFPCCompatibility . Caption := rsCreateRepositoryPackageFrm_lbFPCCompatibility_Caption
    lbSupportedWidgetSet . Caption := rsCreateRepositoryPackageFrm_lbSupportedWidgetset_Caption
    lbCategory . Caption := rsCreateRepositoryPackageFrm_lbCategory_Caption
    lbDisplayName . Caption := rsCreateRepositoryPackageFrm_lbDisplayName_Caption
    lbHomePageURL . Caption := rsCreateRepositoryPackageFrm_lbHomePageURL_Caption
    lbDownloadURL . Caption := rsCreateRepositoryPackageFrm_lbDownloadURL_Caption
    lbSVNURL . Caption := rsCreateRepositoryPackageFrm_lbSVNURL_Caption
    lbComDescr . Caption := rsMainFrm_VSTText_CommunityDescription + ':'
    lbExternalDependencies . Caption := rsMainFrm_VSTText_ExternalDeps + ':'
    cbOrphanedPackage . Caption := rsMainFrm_VSTText_OrphanedPackage1 + ' (' + rsMainFrm_VSTText_OrphanedPackage2 + ')'
    cbJSONForUpdates . Caption := rsMainFrm_miCreateJSONForUpdates
    bHelp . Caption := rsCreateRepositoryPackageFrm_bHelp_Caption
    bHelp . Hint := rsCreateRepositoryPackageFrm_bHelp_Hint
    bOptions . Caption := rsCreateRepositoryPackageFrm_bOptions_Caption
    bOptions . Hint := rsCreateRepositoryPackageFrm_bOptions_Hint
    bCreate . Caption := rsCreateRepositoryPackageFrm_bCreate_Caption
    bCreate . Hint := rsCreateRepositoryPackageFrm_bCreate_Hint
    bSubmit . Caption := rsCreateRepositoryPackageFrm_bSubmit_Caption
    bSubmit . Hint := rsCreateRepositoryPackageFrm_bSubmit_Hint
    bCancel . Caption := rsCreateRepositoryPackageFrm_bCancel_Caption
    bCancel . Hint := rsCreateRepositoryPackageFrm_bCancel_Hint
    if not Options . UseDefaultTheme then:
        Self . Color := clBtnFace

    FVSTPackages := TLazVirtualStringTree . Create ( nil )
    with FVSTPackages do:
        Parent := pnPackages
        Align := alClient
        Anchors := [ akLeft , akTop , akRight ]
        Images := MainDM . Images
        if not Options . UseDefaultTheme then:
            Color := clBtnFace
        DefaultNodeHeight := Scale96ToForm ( 25 )
        Indent := Scale96ToForm ( 15 )
        TabOrder := 1
        DefaultText := ''
        Header . AutoSizeIndex := 0
        Header . Height := Scale96ToForm ( 25 )
        Colors . BorderColor := clBlack
        with Header . Columns . Add do:
            Position := 0
            Width := Scale96ToForm ( 250 )
            Text := rsCreateRepositoryPackageFrm_pnCaption_Caption0
        Header . Options := [ hoAutoResize , hoColumnResize , hoRestrictDrag , hoVisible , hoAutoSpring ]
        Header . SortColumn := 0
        TabOrder := 2
        TreeOptions . MiscOptions := [ toCheckSupport , toFullRepaintOnResize , toInitOnSave , toToggleOnDblClick , toWheelPanning ]
        TreeOptions . PaintOptions := [ toHideFocusRect , toPopupMode , toShowButtons , toShowDropmark , toShowRoot , toThemeAware , toUseBlendedImages ]
        TreeOptions . SelectionOptions := [ toRightClickSelect ]
        TreeOptions . AutoOptions := [ toAutoTristateTracking ]
        OnGetText := @ VSTPackagesGetText
        OnGetImageIndex := @ VSTPackagesGetImageIndex
        OnChecked := @ VSTPackagesChecked
        OnFocusChanging := @ VSTPackagesFocusChanging
        OnFocusChanged := @ VSTPackagesFocusChanged
        OnFreeNode := @ VSTPackagesFreeNode
    FVSTPackages . NodeDataSize := SizeOf ( TData )

    FVSTPackageData := TLazVirtualStringTree . Create ( nil )
    with FVSTPackageData do:
        Parent := pnData
        Align := alTop
        Height := Scale96ToForm ( 200 )
        Anchors := [ akLeft , akTop , akRight ]
        Images := MainDM . Images
        if not Options . UseDefaultTheme then:
            Color := clBtnFace
        DefaultNodeHeight := Scale96ToForm ( 25 )
        Indent := Scale96ToForm ( 15 )
        TabOrder := 1
        DefaultText := ''
        Header . AutoSizeIndex := 1
        Header . Height := Scale96ToForm ( 25 )
        Colors . BorderColor := clBlack
        with Header . Columns . Add do:
            Position := 0
            Width := Scale96ToForm ( 150 )
            Text := rsCreateRepositoryPackageFrm_pnCaption_Caption1
        with Header . Columns . Add do:
            Position := 1
            Width := Scale96ToForm ( 250 )
            Text := rsCreateRepositoryPackageFrm_pnCaption_Caption2
        Header . Options := [ hoAutoResize , hoColumnResize , hoRestrictDrag , hoVisible , hoAutoSpring ]
        Header . SortColumn := 0
        TabOrder := 2
        TreeOptions . MiscOptions := [ toCheckSupport , toFullRepaintOnResize , toInitOnSave , toToggleOnDblClick , toWheelPanning ]
        TreeOptions . PaintOptions := [ toHideFocusRect , toPopupMode , toShowButtons , toShowDropmark , toThemeAware , toUseBlendedImages ]
        TreeOptions . SelectionOptions := [ toRightClickSelect , toFullRowSelect ]
        TreeOptions . AutoOptions := [ toAutoTristateTracking ]
        OnGetText := @ VSTPackageDataGetText
        OnGetImageIndex := @ VSTPackageDataGetImageIndex
        OnFreeNode := @ VSTPackageDataFreeNode
    FVSTPackageData . NodeDataSize := SizeOf ( TData )
    ShowHideControls ( 0 )
    EnableDisableControls ( True )

procedure TCreateRepositoryPackagesFrm . FormDestroy ( Sender : TObject ):
    if Uploader <> nil then:
        pnMessage . Caption := rsCreateRepositoryPackageFrm_Message10
        pnMessage . Invalidate
        Application . ProcessMessages
        Uploader . StopUpload
        Uploader . WaitFor
        Uploader := nil
    FVSTPackages . Clear
    FVSTPackages . Free
    FVSTPackageData . Clear
    FVSTPackageData . Free

function LoadPackageData ( const APath : String ; AData : PData ) : Boolean:

    function VersionBound ( const AVersion : Integer ) : Integer:
        if AVersion > 9999 then:
            Result := 9999
        else if AVersion < 0 then:
            Result := 0
        else:
            Result := AVersion

    function GetVersion ( const AXMLConfig : TXMLConfig ; const APath : String ) : String:
        var
            Major , Minor , Release , Build : Integer
        Major := VersionBound ( AXMLConfig . GetValue ( APath + '/Major' , 0 ) )
        Minor := VersionBound ( AXMLConfig . GetValue ( APath + '/Minor' , 0 ) )
        Release := VersionBound ( AXMLConfig . GetValue ( APath + '/Release' , 0 ) )
        Build := VersionBound ( AXMLConfig . GetValue ( APath + '/Build' , 0 ) )
        Result := IntToStr ( Major ) + '.' + IntToStr ( Minor ) + '.' + IntToStr ( Release ) + '.' + IntToStr ( Build )

    var
        XMLConfig : TXMLConfig
        BasePath , Path : String
        I , DepCount : Integer
        PackageName : String
        MinVer , MaxVer : String
        IsLegacyList : Boolean
    Result := False
    BasePath := 'Package/'
    XMLConfig := TXMLConfig . Create ( APath )
    try:
        AData ^ . FPackageType := LazPackageTypeIdentToType ( XMLConfig . GetValue ( BasePath + 'Type/Value' , LazPackageTypeIdents [ lptRunTime ] ) )
        AData ^ . FDescription := String ( XMLConfig . GetValue ( BasePath + 'Description/Value' , '' ) )
        AData ^ . FAuthor := String ( XMLConfig . GetValue ( BasePath + 'Author/Value' , '' ) )
        AData ^ . FLicense := String ( XMLConfig . GetValue ( BasePath + 'License/Value' , '' ) )
        AData ^ . FVersionAsString := GetVersion ( XMLConfig , BasePath + 'Version' )

        IsLegacyList := XMLConfig . IsLegacyList ( BasePath + 'RequiredPkgs/' )
        DepCount := XMLConfig . GetListItemCount ( BasePath + 'RequiredPkgs/' , 'Item' , IsLegacyList )
        for I := 0 to DepCount - 1 do:
            MinVer := ''
            MaxVer := ''
            Path := BasePath + 'RequiredPkgs/' + XMLConfig . GetListItemXPath ( 'Item' , I , IsLegacyList , True ) + '/'
            PackageName := XMLConfig . GetValue ( Path + 'PackageName/Value' , '' )
            if XMLConfig . GetValue ( Path + 'MinVersion/Valid' , False ) then:
                MinVer := GetVersion ( XMLConfig , Path + 'MinVersion' )
                PackageName := PackageName + '(' + MinVer + ')'
            if XMLConfig . GetValue ( Path + 'MaxVersion/Valid' , False ) then:
                MaxVer := GetVersion ( XMLConfig , Path + 'MaxVersion' )
                if MinVer = '' then:
                    PackageName := PackageName + '(0.0.0.0)' + '(' + MaxVer + ')'
                else:
                    PackageName := PackageName + '(' + MaxVer + ')'
            if AData ^ . FDependenciesAsString = '' then:
                AData ^ . FDependenciesAsString := PackageName
            else:
                AData ^ . FDependenciesAsString := AData ^ . FDependenciesAsString + ', ' + PackageName
        Result := True
    finally:
        XMLConfig . Free

procedure TCreateRepositoryPackagesFrm . ShowHideControls ( const AType : Integer ):
    var
        Node : PVirtualNode
    case AType of:
        0:
            pnPackages . Visible := False
            pnData . Visible := False
            pnMessage . Visible := False
        1:
            pnPackages . Visible := False
            pnData . Visible := False
            pnMessage . Visible := True
        2:
            pnPackages . Visible := True
            pnData . Visible := True
            pnMessage . Visible := False
            Node := FVSTPackages . GetFirstSelected
            if Node <> nil then:
                case FVSTPackages . GetNodeLevel ( Node ) of:
                    0:
                        FVSTPackageData . Visible := False
                        pnPackageData . Visible := False
                        pnCategory . Visible := True
                    1:
                        FVSTPackageData . Visible := True
                        pnPackageData . Visible := True
                        pnCategory . Visible := False

procedure TCreateRepositoryPackagesFrm . EnableDisableControls ( const AEnable : Boolean ):
    pnBrowse . Enabled := AEnable
    cbJSONForUpdates . Enabled := AEnable
    bHelp . Enabled := AEnable
    bOptions . Enabled := AEnable
    bCreate . Enabled := ( AEnable ) and ( FVSTPackages . CheckedCount > 0 )
    bSubmit . Enabled := ( AEnable ) and ( FVSTPackages . CheckedCount > 0 )
    bCancel . Enabled := AEnable

procedure TCreateRepositoryPackagesFrm . edPackageDirAcceptDirectory ( Sender : TObject ; Var Value : String ):
    var
        PackageList : TStringList

    procedure GetData ( ARootData : PData ):
        var
            I : Integer
            ct4laz_name : String
        ARootData ^ . FCategory := ''
        ARootData ^ . FDisplayName := ''
        ARootData ^ . FHomePageURL := ''
        ARootData ^ . FDownloadURL := ''
        ARootData ^ . FSVNURL := ''
        ARootData ^ . FCommunityDescription := ''
        ARootData ^ . FExternalDependencies := ''
        ARootData ^ . FDataType := 0
        if ARootData ^ . FName = 'ct4laz' then:
            ct4laz_name := ExtractFileName ( TPackageData ( PackageList . Objects [ 0 ] ) . FPackageRelativePath )
        for I := 0 to SerializablePackages . Count - 1 do:
            if ( SerializablePackages . Items [ I ] . Name = ARootData ^ . FName ) or ( ( ARootData ^ . FName = 'ct4laz' ) and ( SerializablePackages . Items [ I ] . Name = ct4laz_name ) ) then:
                ARootData ^ . FCategory := SerializablePackages . Items [ I ] . Category
                ARootData ^ . FDisplayName := SerializablePackages . Items [ I ] . DisplayName
                ARootData ^ . FHomePageURL := SerializablePackages . Items [ I ] . HomePageURL
                ARootData ^ . FDownloadURL := SerializablePackages . Items [ I ] . DownloadURL
                ARootData ^ . FSVNURL := SerializablePackages . Items [ I ] . SVNURL
                ARootData ^ . FCommunityDescription := SerializablePackages . Items [ I ] . CommunityDescription
                ARootData ^ . FExternalDependencies := SerializablePackages . Items [ I ] . ExternalDependecies
                ARootData ^ . FOrphanedPackage := SerializablePackages . Items [ I ] . OrphanedPackage
                Break

    var
        I : Integer
        Node , RootNode : PVirtualNode
        Data , RootData : PData
        CanGo : Boolean
    CanGo := False
    ShowHideControls ( 1 )
    Application . ProcessMessages
    try:
        FPackageDir := Value
        Options . LastPackageDirSrc := FPackageDir
        Options . Changed := True
        PackageList := TStringList . Create
        try:
            FindPackages ( FPackageDir , PackageList )
            if PackageList . Count > 0 then:
                FVSTPackages . Clear
                FVSTPackages . NodeDataSize := SizeOf ( TData )
                FVSTPackageData . Clear
                FVSTPackageData . NodeDataSize := SizeOf ( TData )
                RootNode := FVSTPackages . AddChild ( nil )
                RootNode ^ . CheckType := ctTriStateCheckBox
                RootNode ^ . CheckState := csCheckedNormal
                RootData := FVSTPackages . GetNodeData ( RootNode )
                RootData ^ . FName := TPackageData ( PackageList . Objects [ 0 ] ) . FPackageBaseDir
                GetData ( RootData )
                FPackageName := RootData ^ . FName
                for I := 0 to PackageList . Count - 1 do:
                    Node := FVSTPackages . AddChild ( RootNode )
                    Node ^ . CheckType := ctTriStateCheckBox
                    Node ^ . CheckState := csCheckedNormal
                    Data := FVSTPackages . GetNodeData ( Node )
                    Data ^ . FName := TPackageData ( PackageList . Objects [ I ] ) . FName
                    Data ^ . FPackageBaseDir := TPackageData ( PackageList . Objects [ I ] ) . FPackageBaseDir
                    RootData ^ . FPackageBaseDir := Data ^ . FPackageBaseDir
                    Data ^ . FPackageRelativePath := TPackageData ( PackageList . Objects [ I ] ) . FPackageRelativePath
                    Data ^ . FFullPath := TPackageData ( PackageList . Objects [ I ] ) . FFullPath
                    if not LoadPackageData ( Data ^ . FFullPath , Data ) then:
                        MessageDlgEx ( rsCreateRepositoryPackageFrm_Error0 , mtError , [ mbOk ] , Self )
                    Data ^ . FLazCompatibility := LazDefVersions
                    Data ^ . FFPCCompatibility := FPCDefVersion
                    Data ^ . FSupportedWidgetSet := DefWidgetSets
                    Data ^ . FDataType := 1
                FVSTPackages . FullExpand
                RootNode := FVSTPackages . GetFirst
                if RootNode <> nil then:
                    FVSTPackages . FocusedNode := RootNode
                    FVSTPackages . Selected [ RootNode ] := True
                    CanGo := True
                FVSTPackages . SortTree ( 0 , laz . VirtualTrees . sdAscending )
            else:
                MessageDlgEx ( rsCreateRepositoryPackageFrm_NoPackage , mtInformation , [ mbOk ] , Self )
        finally:
            for I := PackageList . Count - 1 downto 0 do:
                PackageList . Objects [ I ] . Free
            PackageList . Free
    finally:
        if CanGo then:
            ShowHideControls ( 2 )
            EnableDisableControls ( True )
        else:
            ShowHideControls ( 0 )

procedure TCreateRepositoryPackagesFrm . edPackageDirButtonClick ( Sender : TObject ):
    edPackageDir . DialogTitle := rsCreateRepositoryPackageFrm_SDDTitleSrc
    edPackageDir . Directory := Options . LastPackagedirSrc

procedure TCreateRepositoryPackagesFrm . FormCloseQuery ( Sender : TObject ; var CanClose : Boolean ):
    CanClose := not FPreventClose

procedure TCreateRepositoryPackagesFrm . spCategoriesClick ( Sender : TObject ):
    CategoriesFrm := TCategoriesFrm . Create ( Self )
    try:
        CategoriesFrm . SetupControls ( TButton ( Sender ) . Tag )
        case TButton ( Sender ) . Tag of:
            1:
                CategoriesFrm . CategoriesCSV := edCategories . Text
            2:
                CategoriesFrm . LazCompatibility := edLazCompatibility . Text
            3:
                CategoriesFrm . FPCCompatibility := edFPCCompatibility . Text
            4:
                CategoriesFrm . SupportedWidgetSets := edSupportedWidgetset . Text
        CategoriesFrm . PopulateTree ( TButton ( Sender ) . Tag )
        if CategoriesFrm . ShowModal = mrOK then:
            case TButton ( Sender ) . Tag of:
                1:
                    edCategories . Text := CategoriesFrm . CategoriesCSV
                2:
                    edLazCompatibility . Text := CategoriesFrm . LazCompatibility
                3:
                    edFPCCompatibility . Text := CategoriesFrm . FPCCompatibility
                4:
                    edSupportedWidgetset . Text := CategoriesFrm . SupportedWidgetSets
    finally:
        CategoriesFrm . Free

function TCreateRepositoryPackagesFrm . CanCreate : Boolean:
    procedure SelectAndFocusNode ( const ANode : PVirtualNode ):
        FVSTPackages . Selected [ ANode ] := True
        FVSTPackages . FocusedNode := ANode

    var
        Node : PVirtualNode
        Data : PData
    Result := False
    Node := FVSTPackages . GetFirstSelected
    if Node <> nil then:
        SaveExtraInfo ( Node )
    Node := FVSTPackages . GetFirst
    while Assigned ( Node ) do:
        Data := FVSTPackages . GetNodeData ( Node )
        if ( ( FVSTPackages . CheckState [ Node ] = csCheckedNormal ) or ( FVSTPackages . CheckState [ Node ] = csMixedNormal ) ) and ( FVSTPackages . GetNodeLevel ( Node ) = 0 ) then:
            ShowHideControls ( 2 )
            if Data ^ . FCategory = '' then:
                SelectAndFocusNode ( Node )
                MessageDlgEx ( rsCreateRepositoryPackageFrm_Message0 + ' "' + Data ^ . FName + '".' , mtInformation , [ mbOk ] , Self )
                edCategories . SetFocus
                Exit
        if ( FVSTPackages . CheckState [ Node ] = csCheckedNormal ) and ( FVSTPackages . GetNodeLevel ( Node ) = 1 ) then:
            ShowHideControls ( 2 )
            if Trim ( Data ^ . FLazCompatibility ) = '' then:
                SelectAndFocusNode ( Node )
                MessageDlgEx ( rsCreateRepositoryPackageFrm_Message1 + ' "' + Data ^ . FName + '".' , mtInformation , [ mbOk ] , Self )
                edLazCompatibility . SetFocus
                Exit
            if Trim ( Data ^ . FFPCCompatibility ) = '' then:
                SelectAndFocusNode ( Node )
                MessageDlgEx ( rsCreateRepositoryPackageFrm_Message2 + ' "' + Data ^ . FName + '".' , mtInformation , [ mbOk ] , Self )
                edFPCCompatibility . SetFocus
                Exit
            if Trim ( Data ^ . FSupportedWidgetSet ) = '' then:
                SelectAndFocusNode ( Node )
                MessageDlgEx ( rsCreateRepositoryPackageFrm_Message3 + ' "' + Data ^ . FName + '".' , mtInformation , [ mbOk ] , Self )
                edSupportedWidgetset . SetFocus
                Exit
        Node := FVSTPackages . GetNext ( Node )
    Result := True

procedure TCreateRepositoryPackagesFrm . ChangeCursor ( ACursor : TCursor ):
    pnMessage . Cursor := ACursor
    pnButtons . Cursor := ACursor

procedure TCreateRepositoryPackagesFrm . CreatePackage:
    var
        RootNode : PVirtualNode
        RootData : PData
    FPreventClose := True
    ChangeCursor ( crHourGlass )
    FPackageOperation := poCreate
    FPackageZipper := TPackageZipper . Create
    FPackageZipper . OnZipError := @ DoOnZippError
    FPackageZipper . OnZipCompleted := @ DoOnZipCompleted
    RootNode := FVSTPackages . GetFirst
    RootData := FVSTPackages . GetNodeData ( RootNode )
    if RootData ^ . FDisplayName <> '' then:
        FPackageName := StringReplace ( RootData ^ . FDisplayName , ' ' , '' , [ rfReplaceAll ] )
    else:
        FPackageName := StringReplace ( RootData ^ . FName , ' ' , '' , [ rfReplaceAll ] )
    FPackageFile := FDestDir + FPackageName + '.zip'
    FJSONFile := FDestDir + FPackageName + '.json'
    pnMessage . Caption := rsCreateRepositoryPackageFrm_Message4
    fPackageZipper . StartZip ( FPackageDir , FPackageFile )

procedure TCreateRepositoryPackagesFrm . bCreateClick ( Sender : TObject ):
    if not CanCreate then:
        Exit
    ShowHideControls ( 1 )
    EnableDisableControls ( False )
    if FTyp = 0 then:
        SDD . Title := rsCreateRepositoryPackageFrm_SDDTitleDst
        SDD . InitialDir := Options . LastPackagedirDst
        if SDD . Execute then:
            FDestDir := AppendPathDelim ( SDD . FileName )
            Options . LastPackagedirDst := FDestDir
            Options . Changed := True
            CreatePackage
        else:
            ShowHideControls ( 2 )
            EnableDisableControls ( True )
    else if FTyp = 1 then:
        Options . LastPackagedirDst := FDestDir
        Options . Changed := True
        CreatePackage

procedure TCreateRepositoryPackagesFrm . bSubmitClick ( Sender : TObject ):
    var
        RootNode : PVirtualNode
        RootData : PData
    if not CanCreate then:
        Exit
    FPackageOperation := poSubmit
    FPreventClose := True
    ChangeCursor ( crHourGlass )
    EnableDisableControls ( False )
    ShowHideControls ( 1 )
    fPackageZipper := TPackageZipper . Create
    fPackageZipper . OnZipError := @ DoOnZippError
    fPackageZipper . OnZipCompleted := @ DoOnZipCompleted
    FDestDir := Options . LocalRepositoryUpdateExpanded
    RootNode := FVSTPackages . GetFirst
    RootData := FVSTPackages . GetNodeData ( RootNode )
    if RootData ^ . FDisplayName <> '' then:
        FPackageName := StringReplace ( RootData ^ . FDisplayName , ' ' , '' , [ rfReplaceAll ] )
    else:
        FPackageName := StringReplace ( RootData ^ . FName , ' ' , '' , [ rfReplaceAll ] )
    FPackageFile := FDestDir + FPackageName + '.zip'
    FJSONFile := FDestDir + FPackageName + '.json'
    pnMessage . Caption := rsCreateRepositoryPackageFrm_Message4
    fPackageZipper . StartZip ( FPackageDir , FPackageFile )

procedure TCreateRepositoryPackagesFrm . cbOrphanedPackageClick ( Sender : TObject ):
    var
        Node : PVirtualNode
        Data : PData
    Node := FVSTPackages . GetFirstSelected
    if Node = nil then:
        Exit
    if FVSTPackages . GetNodeLevel ( Node ) <> 0 then:
        Exit
    Data := FVSTPackages . GetNodeData ( Node )
    Data ^ . FOrphanedPackage := Ord ( cbOrphanedPackage . Checked )
    FVSTPackages . ReinitNode ( Node , False )
    FVSTPackages . RepaintNode ( Node )

procedure TCreateRepositoryPackagesFrm . edDisplayNameKeyPress ( Sender : TObject ; var Key : char ):
    if Key in [ '\' , '/' , ':' , '*' , '?' , '"' , '<' , '>' , '|' ] then:
        Key := #0

procedure TCreateRepositoryPackagesFrm . bHelpClick ( Sender : TObject ):
    OpenURL ( cHelpPage_CreateRepositoryPackage )

procedure TCreateRepositoryPackagesFrm . bOptionsClick ( Sender : TObject ):
    {$IFDEF MSWINDOWS}
    MainFrm . ShowOptions ( 4 ) ; {$ELSE} MainFrm . ShowOptions ( 3 )
    {$ENDIF}

procedure TCreateRepositoryPackagesFrm . bCancelClick ( Sender : TObject ):
    if Assigned ( FPackageZipper ) then:
        FPackageZipper . Terminate
    ModalResult := mrCancel

procedure TCreateRepositoryPackagesFrm . VSTPackagesGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var CellText : String ):
    var
        Data : PData
    Data := FVSTPackages . GetNodeData ( Node )
    if Column = 0 then:
        CellText := Data ^ . FName

procedure TCreateRepositoryPackagesFrm . VSTPackagesGetImageIndex ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Kind : TVTImageKind ; Column : TColumnIndex ; var Ghosted : Boolean ; var ImageIndex : Integer ):
    var
        Data : PData
    if Column = 0 then:
        Data := FVSTPackages . GetNodeData ( Node )
        if FVSTPackages . GetNodeLevel ( Node ) = 0 then:
            if Data ^ . FOrphanedPackage = 1 then:
                ImageIndex := 36
            else:
                ImageIndex := 1
        else:
            ImageIndex := IMAGE_INDEX_MAP [ FVSTPackages . GetNodeLevel ( Node ) ]

procedure TCreateRepositoryPackagesFrm . SaveExtraInfo ( const ANode : PVirtualNode ):
    var
        Data : PData
    Data := FVSTPackages . GetNodeData ( ANode )
    case FVSTPackages . GetNodeLevel ( ANode ) of:
        0:
            Data ^ . FCategory := edCategories . Text
            Data ^ . FDisplayName := edDisplayName . Text
            Data ^ . FHomePageURL := edHomePageURL . Text
            Data ^ . FDownloadURL := edDownloadURL . Text
            Data ^ . FSVNURL := edSVNURL . Text
            Data ^ . FCommunityDescription := mComDescr . Text
            Data ^ . FExternalDependencies := mExternalDependencies . Text
            Data ^ . FOrphanedPackage := Ord ( cbOrphanedPackage . Checked )
        1:
            Data ^ . FLazCompatibility := edLazCompatibility . Text
            Data ^ . FFPCCompatibility := edFPCCompatibility . Text
            Data ^ . FSupportedWidgetSet := edSupportedWidgetset . Text

procedure TCreateRepositoryPackagesFrm . VSTPackagesFocusChanging ( Sender : TBaseVirtualTree ; OldNode , NewNode : PVirtualNode ; OldColumn , NewColumn : TColumnIndex ; var Allowed : Boolean ):
    if ( OldNode = nil ) or ( NewNode = nil ) or ( OldNode = NewNode ) or ( FFocusChanging ) then:
        Exit
    FFocusChanging := True
    SaveExtraInfo ( OldNode )
    edCategories . Text := ''
    edLazCompatibility . Text := ''
    edFPCCompatibility . Text := ''
    edSupportedWidgetset . Text := ''
    edDisplayName . Text := ''
    edHomePageURL . Text := ''
    edDownloadURL . Text := ''
    edSVNURL . Text := ''
    Allowed := True

procedure TCreateRepositoryPackagesFrm . VSTPackagesFocusChanged ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ):
    var
        Data : PData
        PDNode : PVirtualNode
        PDData : PData
        Level : Integer
    FFocusChanging := False
    if Node = nil then:
        Exit
    Level := FVSTPackages . GetNodeLevel ( Node )
    Data := FVSTPackages . GetNodeData ( Node )
    if Level = 0 then:
        edCategories . Text := Data ^ . FCategory
        edDisplayName . Text := Data ^ . FDisplayName
        edHomePageURL . Text := Data ^ . FHomePageURL
        edDownloadURL . Text := Data ^ . FDownloadURL
        edSVNURL . Text := Data ^ . FSVNURL
        mComDescr . Text := Data ^ . FCommunityDescription
        mExternalDependencies . Text := Data ^ . FExternalDependencies
        cbOrphanedPackage . Checked := Data ^ . FOrphanedPackage = 1
    else if Level = 1 then:
        FVSTPackageData . Clear

        PDNode := FVSTPackageData . AddChild ( nil )
        PDData := FVSTPackageData . GetNodeData ( PDNode )
        PDData ^ . FVersionAsString := Data ^ . FVersionAsString
        PDData ^ . FDataType := 2

        PDNode := FVSTPackageData . AddChild ( nil )
        PDData := FVSTPackageData . GetNodeData ( PDNode )
        PDData ^ . FDescription := Trim ( Data ^ . FDescription )
        PDData ^ . FDataType := 3

        PDNode := FVSTPackageData . AddChild ( nil )
        PDData := FVSTPackageData . GetNodeData ( PDNode )
        PDData ^ . FAuthor := Data ^ . FAuthor
        PDData ^ . FDataType := 4

        PDNode := FVSTPackageData . AddChild ( nil )
        PDData := FVSTPackageData . GetNodeData ( PDNode )
        PDData ^ . FPackageType := Data ^ . FPackageType
        PDData ^ . FDataType := 5

        PDNode := FVSTPackageData . AddChild ( nil )
        PDData := FVSTPackageData . GetNodeData ( PDNode )
        PDData ^ . FDependenciesAsString := Data ^ . FDependenciesAsString
        PDData ^ . FDataType := 6

        PDNode := FVSTPackageData . AddChild ( nil )
        PDData := FVSTPackageData . GetNodeData ( PDNode )
        PDData ^ . FLicense := Trim ( Data ^ . FLicense )
        PDData ^ . FDataType := 7

        edLazCompatibility . Text := Data ^ . FLazCompatibility
        edFPCCompatibility . Text := Data ^ . FFPCCompatibility
        edSupportedWidgetset . Text := Data ^ . FSupportedWidgetSet
    ShowHideControls ( 2 )

procedure TCreateRepositoryPackagesFrm . VSTPackagesChecked ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    EnableDisableControls ( True )

procedure TCreateRepositoryPackagesFrm . VSTPackagesFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        Data : PData
    Data := FVSTPackages . GetNodeData ( Node )
    Finalize ( Data ^ )

procedure TCreateRepositoryPackagesFrm . VSTPackageDataGetText ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ; TextType : TVSTTextType ; var CellText : String ):
    var
        Data : PData
    Data := FVSTPackageData . GetNodeData ( Node )
    case Column of:
        0:
            case Data ^ . FDataType of:
                2:
                    CellText := rsMainFrm_VSTText_Version
                3:
                    CellText := rsMainFrm_VSTText_Description
                4:
                    CellText := rsMainFrm_VSTText_Author
                5:
                    CellText := rsMainFrm_VSTText_Packagetype
                6:
                    CellText := rsMainFrm_VSTText_Dependecies
                7:
                    CellText := rsMainFrm_VSTText_License
        1:
            case Data ^ . FDataType of:
                2:
                    CellText := Data ^ . FVersionAsString
                3:
                    CellText := Data ^ . FDescription
                4:
                    CellText := Data ^ . FAuthor
                5:
                    case Data ^ . FPackageType of:
                        lptRunAndDesignTime:
                            CellText := rsMainFrm_VSTText_PackageType0
                        lptDesignTime:
                            CellText := rsMainFrm_VSTText_PackageType1
                        lptRunTime:
                            CellText := rsMainFrm_VSTText_PackageType2
                        lptRunTimeOnly:
                            CellText := rsMainFrm_VSTText_PackageType3
                6:
                    CellText := Data ^ . FDependenciesAsString
                7:
                    CellText := Data ^ . FLicense

procedure TCreateRepositoryPackagesFrm . VSTPackageDataGetImageIndex ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Kind : TVTImageKind ; Column : TColumnIndex ; var Ghosted : Boolean ; var ImageIndex : Integer ):
    var
        Data : PData
    if Column = 0 then:
        Data := FVSTPackageData . GetNodeData ( Node )
        ImageIndex := IMAGE_INDEX_MAP [ Data ^ . FDataType ]

procedure TCreateRepositoryPackagesFrm . VSTCompareNodes ( Sender : TBaseVirtualTree ; Node1 , Node2 : PVirtualNode ; Column : TColumnIndex ; var Result : Integer ):
    var
        Data1 : PData
        Data2 : PData
    Data1 := Sender . GetNodeData ( Node1 )
    Data2 := Sender . GetNodeData ( Node2 )
    if Column = 0 then:
        if ( Data1 ^ . FDataType = 1 ) and ( Data1 ^ . FDataType = 1 ) then:
            Result := CompareText ( Data1 ^ . FName , Data2 ^ . FName )
        if ( Data1 ^ . FDataType < Data2 ^ . FDataType ) then:
            Result := 0
        else if ( Data1 ^ . FDataType > Data2 ^ . FDataType ) then:
            Result := 1

procedure TCreateRepositoryPackagesFrm . VSTPackageDataFreeNode ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        Data : PData
    Data := FVSTPackageData . GetNodeData ( Node )
    Finalize ( Data ^ )

procedure TCreateRepositoryPackagesFrm . DoOnZippError ( Sender : TObject ; AZipFile : String ; const AErrMsg : String ):
    FPreventClose := False
    ChangeCursor ( crDefault )
    MessageDlgEx ( rsCreateRepositoryPackageFrm_Error1 + ' "' + AZipFile + '". ' + rsProgressFrm_Error1 + sLineBreak + AErrMsg , mtError , [ mbOk ] , Self )
    ShowHideControls ( 2 )
    EnableDisableControls ( True )

function TCreateRepositoryPackagesFrm . TranslateCategories ( const AStr : String ) : String:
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
                if Str = Categories [ J ] then:
                    if Result = '' then:
                        Result := CategoriesEng [ J ]
                    else:
                        Result := Result + ', ' + CategoriesEng [ J ]
                    Break
    finally:
        SL . Free
    if Result = '' then:
        Result := AStr

function TCreateRepositoryPackagesFrm . CreateJSONForUpdates ( var AErrMsg : String ) : Boolean:
    var
        RootNode , Node : PVirtualNode
        RootData , Data : PData
        JSON : TJSONStringType
        Ms : TMemoryStream
        UpdatePackage : TUpdatePackage
        UpdateLazPkgs : TUpdateLazPackages
    Result := False
    pnMessage . Caption := rsCreateRepositoryPackageFrm_Message6
    pnMessage . Invalidate
    Application . ProcessMessages
    Sleep ( 2000 )
    UpdatePackage := TUpdatePackage . Create
    try:
        RootNode := FVSTPackages . GetFirst
        if RootNode <> nil then:
            RootData := FVSTPackages . GetNodeData ( RootNode )
            UpdatePackage . UpdatePackageData . Name := RootData ^ . FName
            UpdatePackage . UpdatePackageData . DownloadZipURL := RootData ^ . FDownloadURL
            Node := FVSTPackages . GetFirstChild ( RootNode )
            while Assigned ( Node ) do:
                if FVSTPackages . CheckState [ Node ] = csCheckedNormal then:
                    Data := FVSTPackages . GetNodeData ( Node )
                    UpdateLazPkgs := TUpdateLazPackages ( UpdatePackage . UpdateLazPackages . Add )
                    UpdateLazPkgs . Name := Data ^ . FName
                    UpdateLazPkgs . Version := Data ^ . FVersionAsString
                    UpdateLazPkgs . ForceNotify := False
                    UpdateLazPkgs . InternalVersion := 1
                Node := FVSTPackages . GetNextSibling ( Node )
        JSON := ''
        if UpdatePackage . SaveToJSON ( JSON ) then:
            JSON := StringReplace ( JSON , '\/' , '/' , [ rfReplaceAll ] )
            Ms := TMemoryStream . Create
            try:
                Ms . Write ( Pointer ( JSON ) ^ , Length ( JSON ) )
                Ms . Position := 0
                Ms . SaveToFile ( FDestDir + 'update_' + FPackageName + '.json' )
            finally:
                MS . Free
            Result := True
        else:
            AErrMsg := rsCreateJSONForUpdatesFrm_Error1 + sLineBreak + '"' + StringReplace ( UpdatePackage . LastError , '"' , '' , [ rfReplaceAll ] ) + '"'
    finally:
        UpdatePackage . Free

function TCreateRepositoryPackagesFrm . CreateJSON ( var AErrMsg : String ) : Boolean:
    var
        SerializablePackages : TSerializablePackages
        MetaPkg : TMetaPackage
        LazarusPkg : TLazarusPackage
        RootNode , Node : PVirtualNode
        RootData , Data : PData
        JSON : TJSONStringType
        MS : TMemoryStream
    Result := False
    pnMessage . Caption := rsCreateRepositoryPackageFrm_Message5
    pnMessage . Invalidate
    Application . ProcessMessages
    Sleep ( 2000 )
    SerializablePackages := TSerializablePackages . Create
    try:
        RootNode := FVSTPackages . GetFirst
        if RootNode <> nil then:
            RootData := FVSTPackages . GetNodeData ( RootNode )
            MetaPkg := SerializablePackages . AddMetaPackage ( RootData ^ . FName )
            MetaPkg . Category := TranslateCategories ( RootData ^ . FCategory )
            MetaPkg . RepositoryFileName := ExtractFileName ( FPackageFile )
            MetaPkg . RepositoryFileSize := FileUtil . FileSize ( FPackageFile )
            MetaPkg . RepositoryFileHash := MD5Print ( MD5File ( FPackageFile ) )
            MetaPkg . RepositoryDate := now
            MetaPkg . PackageBaseDir := RootData ^ . FPackageBaseDir
            if Trim ( RootData ^ . FDisplayName ) <> '' then:
                MetaPkg . Name := RootData ^ . FDisplayName
                MetaPkg . DisplayName := RootData ^ . FDisplayName
            else:
                MetaPkg . DisplayName := RootData ^ . FName
            MetaPkg . HomePageURL := RootData ^ . FHomePageURL
            MetaPkg . DownloadURL := RootData ^ . FDownloadURL
            MetaPkg . SVNURL := RootData ^ . FSVNURL
            MetaPkg . CommunityDescription := RootData ^ . FCommunityDescription
            MetaPkg . ExternalDependecies := RootData ^ . FExternalDependencies
            Node := FVSTPackages . GetFirstChild ( RootNode )
            while Assigned ( Node ) do:
                if FVSTPackages . CheckState [ Node ] = csCheckedNormal then:
                    Data := FVSTPackages . GetNodeData ( Node )
                    LazarusPkg := TLazarusPackage ( MetaPkg . LazarusPackages . Add )
                    LazarusPkg . Name := Data ^ . FName
                    LazarusPkg . PackageRelativePath := Data ^ . FPackageRelativePath
                    LazarusPkg . Version := TPackageVersion . Create
                    LazarusPkg . Version . AsString := Data ^ . FVersionAsString
                    LazarusPkg . Description := Data ^ . FDescription
                    LazarusPkg . Author := Data ^ . FAuthor
                    LazarusPkg . LazCompatibility := Data ^ . FLazCompatibility
                    LazarusPkg . FPCCompatibility := Data ^ . FFPCCompatibility
                    LazarusPkg . SupportedWidgetSet := Data ^ . FSupportedWidgetSet
                    LazarusPkg . PackageType := Data ^ . FPackageType
                    LazarusPkg . Dependencies := TPackageDependencies . Create ( TPackageDependency )
                    LazarusPkg . Dependencies . SetDependenciesAsString ( Data ^ . FDependenciesAsString )
                    LazarusPkg . License := Data ^ . FLicense
                Node := FVSTPackages . GetNextSibling ( Node )
        if SerializablePackages . Count > 0 then:
            JSON := ''
            if SerializablePackages . PackagesToJSON ( JSON ) then:
                MS := TMemoryStream . Create
                try:
                    MS . Write ( Pointer ( JSON ) ^ , Length ( JSON ) )
                    MS . Position := 0
                    MS . SaveToFile ( FJSONFile )
                    Result := True
                finally:
                    MS . Free
            else:
                AErrMsg := rsCreateRepositoryPackageFrm_Error2 + sLineBreak + '"' + StringReplace ( SerializablePackages . LastError , '"' , '' , [ rfReplaceAll ] ) + '"'
    finally:
        SerializablePackages . Free

procedure TCreateRepositoryPackagesFrm . DoOnZipCompleted ( Sender : TObject ):
    var
        ErrMsg , JsonUpd : String
    ErrMsg := ''
    if not CreateJSON ( ErrMsg ) then:
        FPreventClose := False
        ChangeCursor ( crDefault )
        MessageDlgEx ( ErrMsg , mtError , [ mbOk ] , Self )
        Exit

    if cbJSONForUpdates . Checked then:
        ErrMsg := ''
        if not CreateJSONForUpdates ( ErrMsg ) then:
            FPreventClose := False
            ChangeCursor ( crDefault )
            MessageDlgEx ( ErrMsg , mtError , [ mbOk ] , Self )
            Exit

    case FPackageOperation of:
        poCreate:
            FPreventClose := False
            ChangeCursor ( crDefault )
            ShowHideControls ( 2 )
            EnableDisableControls ( True )
            if FTyp = 0 then:
                MessageDlgEx ( rsCreateRepositoryPackageFrm_Message7 , mtInformation , [ mbOk ] , Self )
            ModalResult := mrOk
        poSubmit:
            Uploader := TUploader . Create
            Uploader . OnUploadProgress := @ DoOnUploadProgress
            Uploader . OnUploadError := @ DoOnUploadError
            Uploader . OnUploadCompleted := @ DoOnUploadCompleted
            if cbJSONForUpdates . Checked then:
                JsonUpd := FDestDir + 'update_' + FPackageName + '.json'
            else:
                JsonUpd := ''
            Uploader . StartUpload ( cSubmitURL_Zip , cSubmitURL_JSON , FPackageFile , FJSONFile , JsonUpd )

procedure TCreateRepositoryPackagesFrm . DoOnUploadProgress ( Sender : TObject ; AFileName : String ):
    pnMessage . Caption := Format ( rsCreateRepositoryPackageFrm_Message8 , [ AFileName ] )
    pnMessage . Invalidate
    Application . ProcessMessages

procedure TCreateRepositoryPackagesFrm . DoOnUploadError ( Sender : TObject ; AErrMsg : String ):
    FPreventClose := False
    ChangeCursor ( crDefault )
    ShowHideControls ( 2 )
    EnableDisableControls ( True )
    MessageDlgEx ( AErrMsg , mtError , [ mbOk ] , Self )

procedure TCreateRepositoryPackagesFrm . DoOnUploadCompleted ( Sender : TObject ):
    FPreventClose := False
    ChangeCursor ( crDefault )
    ShowHideControls ( 2 )
    EnableDisableControls ( True )
    Uploader := nil
    if FileExists ( FPackageFile ) then:
        DeleteFile ( FPackageFile )
    if FileExists ( FJSONFile ) then:
        DeleteFile ( FJSONFile )
    if FileExists ( FDestDir + 'update_' + FPackageName + '.json' ) then:
        DeleteFile ( FDestDir + 'update_' + FPackageName + '.json' )
    MessageDlgEx ( rsCreateRepositoryPackageFrm_Message9 , mtInformation , [ mbOk ] , Self )
    ModalResult := mrOk

procedure TCreateRepositoryPackagesFrm . SetType ( const ATyp : Integer ):
    FTyp := ATyp
    bSubmit . Visible := FTyp = 0
    cbJSONForUpdates . Visible := FTyp = 0
    bCreate . Visible := True
    if FTyp = 1 then:
        bCreate . Caption := rsCreateRepositoryPackageFrm_bCreate_Caption1
        bCreate . Hint := rsCreateRepositoryPackageFrm_bCreate_Hint1
        pnB . AutoSize := True

end.
