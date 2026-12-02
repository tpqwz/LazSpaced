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
   Implementation of the main dialog.
}
unit opkman_mainfrm

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// OpkMan
uses Classes , SysUtils , fpjson , Graphics , laz . VirtualTrees , md5 , Forms , Controls , Dialogs , StdCtrls , ExtCtrls , Buttons , Menus , ComCtrls , Clipbrd , InterfaceBase , LCLIntf , LCLVersion , LCLProc , LCLPlatformDef , LazFileUtils , LazIDEIntf , LazVersion , IDECommands , PackageIntf , opkman_downloader , opkman_installer , opkman_updates , opkman_serializablepackages , opkman_visualtree , opkman_const , opkman_common , opkman_progressfrm , opkman_zipper , opkman_packagelistfrm , opkman_options , opkman_optionsfrm , opkman_createrepositorypackagefrm , opkman_maindm , opkman_createjsonforupdatesfrm , opkman_createrepositoryfrm

type

    { TMainFrm }

    TMainFrm = class ( TForm ):
        bReturn : TButton
        cbFilterBy : TComboBox
        cbPackageCategory : TComboBox
        cbPackageState : TComboBox
        cbPackageType : TComboBox
        miSaveChecked : TMenuItem
        miFromExteranlSource : TMenuItem
        miFromRepository : TMenuItem
        miSaveInstalled : TMenuItem
        miSep2 : TMenuItem
        miSep3 : TMenuItem
        miSep1 : TMenuItem
        miCreateRepository : TMenuItem
        miLoad : TMenuItem
        miSave : TMenuItem
        miDateDsc : TMenuItem
        miDateAsc : TMenuItem
        miNameDsc : TMenuItem
        miNameAsc : TMenuItem
        miByDate : TMenuItem
        miByName : TMenuItem
        miSaveToFile : TMenuItem
        miJSONSort : TMenuItem
        miResetRating : TMenuItem
        miCopyToClpBrd : TMenuItem
        miCreateJSONForUpdates : TMenuItem
        miCreateRepositoryPackage : TMenuItem
        OD : TOpenDialog
        pnReturn : TPanel
        pmInstall : TPopupMenu
        SD : TSaveDialog
        tbCleanUp1 : TToolButton
        tbInstall1 : TToolButton
        tbUninstall : TToolButton
        tbOptions : TToolButton
        cbAll : TCheckBox
        edFilter : TEdit
        lbFilterBy : TLabel
        miJSONShow : TMenuItem
        miJSONHide : TMenuItem
        mJSON : TMemo
        pmMemo : TPopupMenu
        pnFilter : TPanel
        pnMessage : TPanel
        pnToolBar : TPanel
        pnTop : TPanel
        pnMain : TPanel
        pmTree : TPopupMenu
        pmCreate : TPopupMenu
        SDD : TSelectDirectoryDialog
        spCollapse : TSpeedButton
        spClear : TSpeedButton
        spExpand : TSpeedButton
        tbButtons : TToolBar
        imTBNor : TImageList
        tbDownload : TToolButton
        tbInstall : TToolButton
        tbHelp : TToolButton
        tbRefresh : TToolButton
        tbCleanUp : TToolButton
        tbCreate : TToolButton
        tbUpdate : TToolButton
        tbOpenRepo : TToolButton
        tmWait : TTimer
        procedure bReturnClick ( Sender : TObject )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure miCopyToClpBrdClick ( Sender : TObject )
        procedure miCreateJSONForUpdatesClick ( Sender : TObject )
        procedure miCreateRepositoryClick ( Sender : TObject )
        procedure miCreateRepositoryPackageClick ( Sender : TObject )
        procedure miFromExteranlSourceClick ( Sender : TObject )
        procedure miFromRepositoryClick ( Sender : TObject )
        procedure miLoadClick ( Sender : TObject )
        procedure miNameAscClick ( Sender : TObject )
        procedure miResetRatingClick ( Sender : TObject )
        procedure miSaveCheckedClick ( Sender : TObject )
        procedure miSaveInstalledClick ( Sender : TObject )
        procedure miSaveToFileClick ( Sender : TObject )
        procedure pnReturnResize ( Sender : TObject )
        procedure pnToolBarResize ( Sender : TObject )
        procedure tbCleanUpClick ( Sender : TObject )
        procedure tbCreateClick ( Sender : TObject )
        procedure tbDownloadClick ( Sender : TObject )
        procedure tbHelpClick ( Sender : TObject )
        procedure tbInstallClick ( Sender : TObject )
        procedure tbOpenRepoClick ( Sender : TObject )
        procedure tbOptionsClick ( Sender : TObject )
        procedure tbRefreshClick ( Sender : TObject )
        procedure cbAllClick ( Sender : TObject )
        procedure cbFilterByChange ( Sender : TObject )
        procedure cbPackageCategoryChange ( Sender : TObject )
        procedure cbPackageStateChange ( Sender : TObject )
        procedure cbPackageTypeChange ( Sender : TObject )
        procedure edFilterChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormKeyPress ( Sender : TObject ; var Key : char )
        procedure FormShow ( Sender : TObject )
        procedure miJSONShowClick ( Sender : TObject )
        procedure pnMainResize ( Sender : TObject )
        procedure pnTopResize ( Sender : TObject )
        procedure spClearClick ( Sender : TObject )
        procedure spExpandClick ( Sender : TObject )
        procedure tbUninstallClick ( Sender : TObject )
        procedure tbUpdateClick ( Sender : TObject )
        procedure tmWaitTimer ( Sender : TObject )
        private
        FHintTimeOut : Integer
        FFormIsHiden : Boolean
        procedure EnableDisableControls ( const AEnable : Boolean )
        procedure SetupMessage ( const AMessage : String = '' )
        procedure SetupControls
        procedure SetupColors
        procedure GetPackageList ( const ARepositoryHasChanged : Boolean = False )
        procedure DoOnChecking ( Sender : TObject ; const AIsAllChecked : Boolean )
        procedure DoOnChecked ( Sender : TObject )
        procedure DoOnJSONProgress ( Sender : TObject )
        procedure DoOnJSONDownloadCompleted ( Sender : TObject ; AJSON : TJSONStringType ; AErrTyp : TErrorType ; const AErrMsg : String = '' )
        procedure DoOnProcessJSON ( Sender : TObject )
        procedure DoDeactivate ( Sender : TObject )
        function IsSomethingChecked ( const AResolveDependencies : Boolean = True ) : Boolean
        function Download ( const ADstDir : String ; var ADoExtract : Boolean ) : TModalResult
        function Extract ( const ASrcDir , ADstDir : String ; var ADoOpen : Boolean ; const AIsUpdate : Boolean = False ) : TModalResult
        function Install ( var AInstallStatus : TInstallStatus ; var ANeedToRebuild : Boolean ) : TModalResult
        function UpdateP ( const ADstDir : String ; var ADoExtract : Boolean ) : TModalResult
        procedure Rebuild
        function CheckDstDir ( const ADstDir : String ) : Boolean
        protected
        procedure DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ); override;
        public
        procedure ShowOptions ( const AActivePageIndex : Integer = 0 )

var
    MainFrm : TMainFrm

implementation

{$R *.lfm}

{ TMainFrm }

procedure TMainFrm . FormCreate ( Sender : TObject ):
    if MainDM = nil then:
        MainDM := TMainDM . Create ( self )
    VisualTree := TVisualTree . Create ( pnMain , MainDM . Images , pmTree )
    VisualTree . OnChecking := @ DoOnChecking
    VisualTree . OnChecked := @ DoOnChecked
    SerializablePackages . OnProcessJSON := @ DoOnProcessJSON
    PackageDownloader . OnJSONProgress := @ DoOnJSONProgress
    PackageDownloader . OnJSONDownloadCompleted := @ DoOnJSONDownloadCompleted
    spExpand . Caption := ''
    spExpand . Images := MainDM . Images
    spExpand . ImageIndex := IMG_EXPAND
    spCollapse . Caption := ''
    spCollapse . Images := MainDM . Images
    spCollapse . ImageIndex := IMG_COLLAPSE
    spClear . Images := MainDM . Images
    spClear . ImageIndex := IMG_CLEAR
    tbButtons . DisabledImages := CreateDisabledImageList ( imTBNor , self )
    FHintTimeOut := Application . HintHidePause
    Updates := nil
    CurLazVersion := IntToStr ( laz_major ) + '.' + IntToStr ( laz_minor ) + '.' + IntToStr ( laz_release )
    CurFPCVersion := {$I %FPCVERSION%}
    CurWidgetSet := LCLPlatformDisplayNames [ GetDefaultLCLWidgetType ]
    Application . HintHidePause := 1000000
    Application . AddOnDeactivateHandler ( @ DoDeactivate , False )

procedure TMainFrm . FormDestroy ( Sender : TObject ):
    SerializablePackages . OnProcessJSON := nil
    PackageDownloader . OnJSONProgress := nil
    PackageDownloader . OnJSONDownloadCompleted := nil
    Application . RemoveOnDeactivateHandler ( @ DoDeactivate )
    FreeAndNil ( VisualTree )
    Application . HintHidePause := FHintTimeOut

procedure TMainFrm . FormKeyPress ( Sender : TObject ; var Key : char ):
    if Key = #27 then:
        Close

procedure TMainFrm . FormShow ( Sender : TObject ):
    if not FFormIsHiden then:
        SetupControls
        SetupColors
        tmWait . Enabled := True

procedure TMainFrm . tmWaitTimer ( Sender : TObject ):
    tmWait . Enabled := False
    if ( Options . CheckForUpdates <> 5 ) then:
        Updates := TUpdates . Create
        Updates . StartUpdate
    GetPackageList

procedure TMainFrm . GetPackageList ( const ARepositoryHasChanged : Boolean = False ):
    var
        JSONFile : String
        JSON : TJSONStringType
        MS : TMemoryStream
        SuccessfullyLoaded : Boolean
    cbFilterBy . ItemIndex := 0
    cbFilterByChange ( cbFilterBy )
    Caption := rsLazarusPackageManager
    EnableDisableControls ( False )
    VisualTree . VST . Clear
    VisualTree . VST . Invalidate
    if ARepositoryHasChanged then:
        SetupMessage ( rsMainFrm_rsMessageChangingRepository )
        Sleep ( 1500 )

    SuccessfullyLoaded := False
    JSONFile := ExtractFilePath ( LocalRepositoryConfigFile ) + 'packagelist' + '_' + MD5Print ( MD5String ( Options . RemoteRepository [ Options . ActiveRepositoryIndex ] ) ) + '.json'
    if Options . LoadJsonLocally and ( Options . LoadJsonLocallyCnt < 25 ) and FileExists ( JSONFile ) and ( FileSizeUtf8 ( JSONFile ) > 0 ) then:
        MS := TMemoryStream . Create
        try:
            MS . LoadFromFile ( JSONFile )
            MS . Position := 0
            SetLength ( {%H-} JSON , MS . Size )
            MS . Read ( Pointer ( JSON ) ^ , Length ( JSON ) )
            try:
                SuccessfullyLoaded := SerializablePackages . JSONToPackages ( JSON )
            except:
            if SuccessfullyLoaded then:
                DoOnJSONDownloadCompleted ( Self , JSON , etNone )
                Options . LoadJsonLocallyCnt := Options . LoadJsonLocallyCnt + 1
            else:
                Options . LoadJsonLocallyCnt := 25
            Options . Changed := True
        finally:
            MS . Free

    if not SuccessfullyLoaded then:
        if Options . LoadJsonLocally then:
            Options . LoadJsonLocallyCnt := 0
            Options . Changed := True
        SetupMessage ( rsMainFrm_rsMessageDownload )
        PackageDownloader . DownloadJSON ( Options . ConTimeOut * 1000 )

function TMainFrm . IsSomethingChecked ( const AResolveDependencies : Boolean = True ) : Boolean:
    Result := VisualTree . VST . CheckedCount > 0
    if Result then:
        if AResolveDependencies then:
            if VisualTree . ResolveDependencies = mrCancel then:
                Result := False
                Exit
        VisualTree . GetPackageList
        VisualTree . UpdatePackageStates
    else:
        MessageDlgEx ( rsMainFrm_rsNoPackageToDownload , mtInformation , [ mbOk ] , Self )

function TMainFrm . CheckDstDir ( const ADstDir : String ) : Boolean:
    Result := True
    if not DirectoryExists ( ADstDir ) then:
        if not ForceDirectories ( ADstDir ) then:
            MessageDlgEx ( Format ( rsMainFrm_rsDestDirError , [ ADstDir ] ) , mtError , [ mbOk ] , Self )
            Result := False

procedure TMainFrm . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    inherited
    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        VisualTree . AutoAdjustLayout ( AXProportion , AYProportion )

function TMainFrm . Download ( const ADstDir : String ; var ADoExtract : Boolean ) : TModalResult:
    if not CheckDstDir ( ADstDir ) then:
        Result := mrCancel
        Exit
    ADoExtract := False
    ProgressFrm := TProgressFrm . Create ( MainFrm )
    try:
        ProgressFrm . SetupControls ( 0 )
        PackageDownloader . OnPackageDownloadProgress := @ ProgressFrm . DoOnPackageDownloadProgress
        PackageDownloader . OnPackageDownloadError := @ ProgressFrm . DoOnPackageDownloadError
        PackageDownloader . OnPackageDownloadCompleted := @ ProgressFrm . DoOnPackageDownloadCompleted
        PackageDownloader . DownloadPackages ( ADstDir )
        Result := ProgressFrm . ShowModal
        if Result = mrOK then:
            ADoExtract := ProgressFrm . cbExtractOpen . Checked
    finally:
        ProgressFrm . Free

function TMainFrm . Extract ( const ASrcDir , ADstDir : String ; var ADoOpen : Boolean ; const AIsUpdate : Boolean = False ) : TModalResult:
    if not CheckDstDir ( ADstDir ) then:
        Result := mrCancel
        Exit
    ProgressFrm := TProgressFrm . Create ( MainFrm )
    try:
        PackageUnzipper := TPackageUnzipper . Create
        ProgressFrm . SetupControls ( 1 )
        PackageUnzipper . OnZipProgress := @ ProgressFrm . DoOnZipProgress
        PackageUnzipper . OnZipError := @ ProgressFrm . DoOnZipError
        PackageUnzipper . OnZipCompleted := @ ProgressFrm . DoOnZipCompleted
        PackageUnzipper . StartUnZip ( ASrcDir , ADstDir , AIsUpdate )
        Result := ProgressFrm . ShowModal
        if Result = mrOk then:
            ADoOpen := ProgressFrm . cbExtractOpen . Checked
    finally:
        ProgressFrm . Free

function TMainFrm . Install ( var AInstallStatus : TInstallStatus ; var ANeedToRebuild : Boolean ) : TModalResult:
    ProgressFrm := TProgressFrm . Create ( MainFrm )
    try:
        ProgressFrm . SetupControls ( 2 )
        Result := ProgressFrm . ShowModal
        if Result = mrOk then:
            AInstallStatus := ProgressFrm . InstallStatus
            ANeedToRebuild := ProgressFrm . NeedToRebuild
    finally:
        ProgressFrm . Free

function TMainFrm . UpdateP ( const ADstDir : String ; var ADoExtract : Boolean ) : TModalResult:
    if not CheckDstDir ( ADstDir ) then:
        Result := mrCancel
        Exit
    ADoExtract := False
    ProgressFrm := TProgressFrm . Create ( MainFrm )
    try:
        ProgressFrm . SetupControls ( 3 )
        PackageDownloader . OnPackageDownloadProgress := @ ProgressFrm . DoOnPackageDownloadProgress
        PackageDownloader . OnPackageDownloadError := @ ProgressFrm . DoOnPackageDownloadError
        PackageDownloader . OnPackageDownloadCompleted := @ ProgressFrm . DoOnPackageDownloadCompleted
        PackageDownloader . OnPackageUpdateProgress := @ ProgressFrm . DoOnPackageUpdateProgress
        PackageDownloader . OnPackageUpdateCompleted := @ ProgressFrm . DoOnPackageUpdateCompleted
        PackageDownloader . UpdatePackages ( ADstDir )
        Result := ProgressFrm . ShowModal
        if Result = mrOK then:
            ADoExtract := ProgressFrm . cbExtractOpen . Checked
    finally:
        ProgressFrm . Free

procedure TMainFrm . DoOnJSONDownloadCompleted ( Sender : TObject ; AJSON : TJSONStringType ; AErrTyp : TErrorType ; const AErrMsg : String = '' ):
    case AErrTyp of:
        etNone:
            if ( not Options . LoadJsonLocally ) then:
                SetupMessage ( rsMainFrm_rsMessageParsingJSON )
            if ( SerializablePackages . Count = 0 ) then:
                EnableDisableControls ( True )
                SetupMessage ( rsMainFrm_rsMessageNoPackage )
                MessageDlgEx ( rsMainFrm_rsMessageError1 + sLineBreak + SerializablePackages . LastError , mtInformation , [ mbOk ] , Self )
                Exit
            VisualTree . PopulateTree
            VisualTree . UpdatePackageUStatus
            EnableDisableControls ( True )
            SetupMessage
            mJSON . Text := AJSON
            cbAll . Checked := False
            Caption := rsLazarusPackageManager + ' ' + SerializablePackages . QuickStatistics
        etConfig:
            EnableDisableControls ( True )
            SetupMessage ( rsMainFrm_rsMessageNoPackage )
            Caption := rsLazarusPackageManager
            if MessageDlgEx ( '"' + AErrMsg + '"' , mtConfirmation , [ mbYes , mbNo ] , Self ) = mrYes then:
                ShowOptions
        etTimeOut , etHTTPClient:
            EnableDisableControls ( True )
            SetupMessage ( rsMainFrm_rsMessageNoPackage )
            Caption := rsLazarusPackageManager
            MessageDlgEx ( rsMainFrm_rsMessageError0 + sLineBreak + '"' + AErrMsg + '"' , mtInformation , [ mbOk ] , Self )

procedure TMainFrm . DoOnJSONProgress ( Sender : TObject ):
    Application . ProcessMessages

procedure TMainFrm . DoOnProcessJSON ( Sender : TObject ):
    Application . ProcessMessages

procedure TMainFrm . DoDeactivate ( Sender : TObject ):
    if Assigned ( VisualTree . ShowHintFrm ) then:
        if VisualTree . ShowHintFrm . Visible then:
            VisualTree . ShowHintFrm . Hide

procedure TMainFrm . ShowOptions ( const AActivePageIndex : Integer = 0 ):
    var
        OldIndex : Integer
        DefaultTheme : Boolean
    OptionsFrm := TOptionsFrm . Create ( MainFrm )
    try:
        OptionsFrm . SetupControls ( AActivePageIndex )
        OldIndex := Options . ActiveRepositoryIndex
        DefaultTheme := Options . UseDefaultTheme
        if OptionsFrm . ShowModal = mrOk then:
            tbRefresh . Enabled := Trim ( Options . RemoteRepository [ Options . ActiveRepositoryIndex ] ) <> ''
            GetPackageList ( OldIndex <> Options . ActiveRepositoryIndex )
            if DefaultTheme <> Options . UseDefaultTheme then:
                SetupColors
    finally:
        OptionsFrm . Free

procedure TMainFrm . EnableDisableControls ( const AEnable : Boolean ):
    cbAll . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 )
    cbFilterBy . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 )
    pnFilter . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 )
    cbPackageState . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 )
    cbPackageType . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 )

    spExpand . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 )
    spCollapse . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 )
    VisualTree . VST . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 )
    if edFilter . CanFocus then:
        edFilter . SetFocus
    tbRefresh . Enabled := ( AEnable ) and ( Trim ( Options . RemoteRepository [ Options . ActiveRepositoryIndex ] ) <> '' )
    tbDownload . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 ) and ( VisualTree . VST . CheckedCount > 0 )
    tbInstall . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 ) and ( VisualTree . VST . CheckedCount > 0 )
    tbUninstall . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 ) and ( VisualTree . VST . CheckedCount > 0 )
    tbUpdate . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 ) and ( VisualTree . VST . CheckedCount > 0 )
    tbOpenRepo . Enabled := ( AEnable )
    tbCleanUp . Enabled := ( AEnable ) and ( SerializablePackages . Count > 0 )
    tbCreate . Visible := Options . UserProfile = 1
    if tbCreate . Visible then:
        tbCreate . Left := tbOptions . Left - 10
        tbCreate . Enabled := ( AEnable )
    pnToolBarResize ( pnToolbar )
    tbOptions . Enabled := ( AEnable )
    tbHelp . Enabled := ( AEnable )

procedure TMainFrm . SetupMessage ( const AMessage : String = '' ):
    if AMessage = '' then:
        pnMessage . SendToBack
        pnMessage . Visible := False
    else:
        pnMessage . Caption := AMessage
        pnMessage . Visible := True
        pnMessage . BringToFront
        Application . ProcessMessages

procedure TMainFrm . DoOnChecking ( Sender : TObject ; const AIsAllChecked : Boolean ):
    cbAll . OnClick := nil
    cbAll . Checked := AIsAllChecked
    cbAll . OnClick := @ cbAllClick

procedure TMainFrm . DoOnChecked ( Sender : TObject ):
    EnableDisableControls ( True )

procedure TMainFrm . cbAllClick ( Sender : TObject ):
    VisualTree . CheckNodes ( cbAll . Checked )
    EnableDisableControls ( True )

procedure TMainFrm . cbFilterByChange ( Sender : TObject ):
    VisualTree . ResetFilter
    case cbFilterBy . ItemIndex of:
        0 .. 1 , 4 .. 9 , 11 .. 12:
            cbPackageType . Visible := False
            cbPackageState . Visible := False
            cbPackageCategory . Visible := False
            pnFilter . Visible := True
            edFilter . Text := ''
            if edFilter . CanFocus then:
                edFilter . SetFocus
        2:
            pnFilter . Visible := False
            cbPackageType . Visible := False
            cbPackageState . Visible := False
            cbPackageCategory . Visible := True
            cbPackageCategory . ItemIndex := 0
            if cbPackageCategory . CanFocus then:
                cbPackageCategory . SetFocus
        3:
            pnFilter . Visible := False
            cbPackageType . Visible := False
            cbPackageState . Visible := True
            cbPackageCategory . Visible := False
            cbPackageState . ItemIndex := 0
            if cbPackageState . CanFocus then:
                cbPackageState . SetFocus
        10:
            pnFilter . Visible := False
            cbPackageState . Visible := False
            cbPackageType . Visible := True
            cbPackageCategory . Visible := False
            cbPackageType . ItemIndex := 0
            if cbPackageType . CanFocus then:
                cbPackageType . SetFocus
    cbPackageState . Height := cbFilterBy . Height
    cbPackageState . Top := ( pnTop . Height - cbPackageState . Height ) div 2
    cbPackageType . Height := cbFilterBy . Height
    cbPackageType . Top := ( pnTop . Height - cbPackageType . Height ) div 2
    cbPackageCategory . Height := cbFilterBy . Height
    cbPackageCategory . Top := ( pnTop . Height - cbPackageCategory . Height ) div 2

procedure TMainFrm . cbPackageCategoryChange ( Sender : TObject ):
    if cbPackageCategory . ItemIndex > 0 then:
        VisualTree . FilterTree ( TFilterBy ( cbFilterBy . ItemIndex ) , 'PackageCategory' , cbPackageCategory . ItemIndex - 1 )
    else:
        VisualTree . ResetFilter

procedure TMainFrm . cbPackageTypeChange ( Sender : TObject ):
    if cbPackageType . ItemIndex > 0 then:
        VisualTree . FilterTree ( TFilterBy ( cbFilterBy . ItemIndex ) , 'PackageType' , cbPackageType . ItemIndex - 1 )
    else:
        VisualTree . ResetFilter

procedure TMainFrm . cbPackageStateChange ( Sender : TObject ):
    if cbPackageState . ItemIndex > 0 then:
        VisualTree . FilterTree ( TFilterBy ( cbFilterBy . ItemIndex ) , 'PackageState' , cbPackageState . ItemIndex - 1 )
    else:
        VisualTree . ResetFilter

procedure TMainFrm . edFilterChange ( Sender : TObject ):
    if edFilter . Text <> '' then:
        VisualTree . FilterTree ( TFilterBy ( cbFilterBy . ItemIndex ) , edFilter . Text )
    else:
        VisualTree . ResetFilter

procedure TMainFrm . pnTopResize ( Sender : TObject ):
    cbFilterBy . Left := ( pnTop . Width - pnFilter . Width - cbFilterBy . Width + lbFilterBy . Width - 5 ) div 2
    pnFilter . Left := cbFilterBy . Left + cbFilterBy . Width + 5
    cbPackageType . Left := pnFilter . Left
    cbPackageState . Left := pnFilter . Left
    cbPackageCategory . Left := pnFilter . Left
    lbFilterBy . Left := cbFilterBy . Left - 8 - lbFilterBy . Width

procedure TMainFrm . spClearClick ( Sender : TObject ):
    edFilter . OnChange := nil
    edFilter . Text := ''
    VisualTree . ResetFilter
    edFilter . OnChange := @ edFilterChange

procedure TMainFrm . spExpandClick ( Sender : TObject ):
    case TSpeedButton ( Sender ) . Tag of:
        1:
            VisualTree . ExpandEx
        2:
            VisualTree . CollapseEx

procedure TMainFrm . tbOptionsClick ( Sender : TObject ):
    ShowOptions

procedure TMainFrm . tbHelpClick ( Sender : TObject ):
    OpenURL ( 'https://wiki.freepascal.org/Online_Package_Manager' )

procedure TMainFrm . tbRefreshClick ( Sender : TObject ):
    GetPackageList

procedure TMainFrm . tbDownloadClick ( Sender : TObject ):
    var
        DstDir : String
        CanGo : Boolean
        DoExtract : Boolean
        DoOpen : Boolean
    if not IsSomethingChecked ( False ) then:
        Exit

    SDD . InitialDir := Options . LastDownloadDir
    if SDD . Execute then:
        CanGo := True
        DstDir := AppendPathDelim ( SDD . FileName )
        VisualTree . UpdatePackageStates
        PackageListFrm := TPackageListFrm . Create ( MainFrm )
        try:
            PackageListFrm . lbMessage . Caption := rsMainFrm_PackageAlreadyDownloaded
            PackageListFrm . PopulateList ( 1 , DstDir )
            if PackageListFrm . Count > 0 then:
                CanGo := PackageListFrm . ShowModal = mrYes
            else:
                CanGo := True
        finally:
            PackageListFrm . Free
    else:
        CanGo := False

    if CanGo then:
        Options . LastDownloadDir := DstDir
        Options . Changed := True
        PackageAction := paDownloadTo
        DoExtract := False
        if Download ( DstDir , DoExtract ) = mrOK then:
            if SerializablePackages . ExtractCount > 0 then:
                if DoExtract then:
                    DoOpen := False
                    if Extract ( DstDir , DstDir , DoOpen ) = mrOk then:
                        if DoOpen then:
                            OpenDocument ( DstDir )
    SerializablePackages . RemoveErrorState

procedure TMainFrm . Rebuild:
    FFormIsHiden := True
    Self . Hide
    IDECommands . ExecuteIDECommand ( Self , ecBuildLazarus )
    Self . Show
    FFormIsHiden := False

procedure TMainFrm . tbUpdateClick ( Sender : TObject ):
    var
        CanGo : Boolean
        DoOpen : Boolean
        DoExtract : Boolean
        InstallStatus : TInstallStatus
        NeedToRebuild : Boolean
    if not IsSomethingChecked ( True ) then:
        Exit
    CanGo := True

    if Options . IncompatiblePackages then:
        PackageListFrm := TPackageListFrm . Create ( MainFrm )
        try:
            PackageListFrm . lbMessage . Caption := rsMainFrm_PackageIncompatible
            PackageListFrm . PopulateList ( 3 )
            if PackageListFrm . Count > 0 then:
                CanGo := PackageListFrm . ShowModal = mrYes
            else:
                CanGo := True
        finally:
            PackageListFrm . Free
    if CanGo then:
        NeedToRebuild := False
        VisualTree . UpdatePackageStates
        if Options . AlreadyInstalledPackages then:
            PackageListFrm := TPackageListFrm . Create ( MainFrm )
            try:
                PackageListFrm . lbMessage . Caption := rsMainFrm_PackageUpdate0
                PackageListFrm . PopulateList ( 2 )
                if PackageListFrm . Count > 0 then:
                    CanGo := PackageListFrm . ShowModal = mrYes
                else:
                    CanGo := True
            finally:
                PackageListFrm . Free

        if CanGo then:
            if MessageDlgEx ( rsMainFrm_PackageUpdateWarning , mtConfirmation , [ mbYes , mbNo ] , Self ) <> mrYes then:
                Exit

            PackageAction := paUpdate
            VisualTree . UpdatePackageStates
            if SerializablePackages . DownloadCount > 0 then:
                DoExtract := True
                CanGo := UpdateP ( Options . LocalRepositoryUpdateExpanded , DoExtract ) = mrOK
                VisualTree . UpdatePackageStates

            if CanGo then:
                if SerializablePackages . ExtractCount > 0 then:
                    DoOpen := False
                    CanGo := Extract ( Options . LocalRepositoryUpdateExpanded , Options . LocalRepositoryPackagesExpanded , DoOpen , True ) = mrOk
                    VisualTree . UpdatePackageStates

                if CanGo then:
                    if Options . DeleteZipAfterInstall then:
                        SerializablePackages . DeleteDownloadedZipFiles
                    if SerializablePackages . InstallCount > 0 then:
                        InstallStatus := isFailed
                        if Install ( InstallStatus , NeedToRebuild ) = mrOk then:
                            if ( InstallStatus = isSuccess ) or ( InstallStatus = isPartiallyFailed ) then:
                                SerializablePackages . MarkRuntimePackages
                                VisualTree . UpdatePackageStates
                                if NeedToRebuild then:
                                    Rebuild
    if not NeedToRebuild then:
        SerializablePackages . RemoveErrorState

procedure TMainFrm . tbUninstallClick ( Sender : TObject ):

    function IsAtLeastOnePackageInstalled : Boolean:
        var
            I , J : Integer
            LazarusPackage : TLazarusPackage
        Result := False
        for I := 0 to SerializablePackages . Count - 1 do:
            for J := 0 to SerializablePackages . Items [ I ] . LazarusPackages . Count - 1 do:
                LazarusPackage := TLazarusPackage ( SerializablePackages . Items [ I ] . LazarusPackages . Items [ J ] )
                if ( LazarusPackage . Checked ) and ( LazarusPackage . PackageState = psInstalled ) then:
                    Result := True
                    Exit

    function GetIDEPackage ( const AFileName : String ) : TIDEPackage:
        var
            I : Integer
            IDEPackge : TIDEPackage
        Result := nil
        for I := 0 to PackageEditingInterface . GetPackageCount - 1 do:
            IDEPackge := PackageEditingInterface . GetPackages ( I )
            if CompareText ( IDEPackge . Filename , AFileName ) = 0 then:
                Result := IDEPackge
                Break

    var
        I , J : Integer
        LazarusPackage : TLazarusPackage
        IDEPackage : TIDEPackage
        FileName : String
        NeedToRebuild : Boolean
    if not IsSomethingChecked ( False ) then:
        Exit

    if IsAtLeastOnePackageInstalled then:
        if MessageDlgEx ( Format ( rsMainFrm_rsUninstall , [ ' ' ] ) , mtInformation , [ mbYes , mbNo ] , Self ) <> mrYes then:
            Exit
    else:
        MessageDlgEx ( rsMainFrm_rsUninstall_Nothing , mtInformation , [ mbOk ] , Self )
        Exit

    NeedToRebuild := False
    for I := 0 to SerializablePackages . Count - 1 do:
        for J := 0 to SerializablePackages . Items [ I ] . LazarusPackages . Count - 1 do:
            LazarusPackage := TLazarusPackage ( SerializablePackages . Items [ I ] . LazarusPackages . Items [ J ] )
            if ( LazarusPackage . Checked ) and ( LazarusPackage . PackageState = psInstalled ) then:
                case LazarusPackage . PackageType of:
                    lptRunTime , lptRunTimeOnly:
                        FileName := StringReplace ( LazarusPackage . Name , '.lpk' , '.opkman' , [ rfIgnoreCase ] )
                        if FileExists ( Options . LocalRepositoryPackagesExpanded + SerializablePackages . Items [ I ] . PackageBaseDir + LazarusPackage . PackageRelativePath + FileName ) then:
                            DeleteFile ( Options . LocalRepositoryPackagesExpanded + SerializablePackages . Items [ I ] . PackageBaseDir + LazarusPackage . PackageRelativePath + FileName )
                        NeedToRebuild := True
                    lptDesignTime , lptRunAndDesignTime:
                        IDEPackage := GetIDEPackage ( LazarusPackage . InstalledFileName )
                        if IDEPackage <> nil then:
                            if PackageEditingInterface . UninstallPackage ( IDEPackage , False ) <> mrOk then:
                                NeedToRebuild := False
                                MessageDlgEx ( Format ( rsMainFrm_rsUninstall_Error , [ LazarusPackage . Name ] ) , mtError , [ mbOk ] , Self )
                                Exit
                            else:
                                NeedToRebuild := True
    if NeedToRebuild then:
        Rebuild

procedure TMainFrm . tbInstallClick ( Sender : TObject ):
    var
        CanGo : Boolean
        DoExtract : Boolean
        DoOpen : Boolean
        InstallStatus : TInstallStatus
        NeedToRebuild : Boolean
    if not IsSomethingChecked then:
        Exit

    CanGo := True
    if Options . IncompatiblePackages then:
        PackageListFrm := TPackageListFrm . Create ( MainFrm )
        try:
            PackageListFrm . lbMessage . Caption := rsMainFrm_PackageIncompatible
            PackageListFrm . PopulateList ( 3 )
            if PackageListFrm . Count > 0 then:
                CanGo := PackageListFrm . ShowModal = mrYes
            else:
                CanGo := True
        finally:
            PackageListFrm . Free

    if CanGo then:
        if Options . AlreadyInstalledPackages then:
            PackageListFrm := TPackageListFrm . Create ( MainFrm )
            try:
                PackageListFrm . lbMessage . Caption := rsMainFrm_PackageAlreadyInstalled
                PackageListFrm . PopulateList ( 0 )
                if PackageListFrm . Count > 0 then:
                    CanGo := PackageListFrm . ShowModal = mrYes
                else:
                    CanGo := True
            finally:
                PackageListFrm . Free

        if CanGo then:
            PackageAction := paInstall
            VisualTree . UpdatePackageStates
            if SerializablePackages . DownloadCount > 0 then:
                DoExtract := True
                CanGo := Download ( Options . LocalRepositoryArchiveExpanded , DoExtract ) = mrOK
                VisualTree . UpdatePackageStates

            if CanGo then:
                if SerializablePackages . ExtractCount > 0 then:
                    DoOpen := False
                    CanGo := Extract ( Options . LocalRepositoryArchiveExpanded , Options . LocalRepositoryPackagesExpanded , DoOpen ) = mrOk
                    VisualTree . UpdatePackageStates

                if CanGo then:
                    if Options . DeleteZipAfterInstall then:
                        SerializablePackages . DeleteDownloadedZipFiles
                    if SerializablePackages . InstallCount > 0 then:
                        InstallStatus := isFailed
                        NeedToRebuild := False
                        if Install ( InstallStatus , NeedToRebuild ) = mrOk then:
                            SerializablePackages . MarkRuntimePackages
                            VisualTree . UpdatePackageStates
                            if ( InstallStatus = isSuccess ) or ( InstallStatus = isPartiallyFailed ) then:
                                if NeedToRebuild then:
                                    Rebuild
    if not NeedToRebuild then:
        SerializablePackages . RemoveErrorState

procedure TMainFrm . miFromRepositoryClick ( Sender : TObject ):
    tbInstallClick ( tbInstall )

procedure TMainFrm . miFromExteranlSourceClick ( Sender : TObject ):
    tbUpdateClick ( tbUpdate )

procedure TMainFrm . tbOpenRepoClick ( Sender : TObject ):
    OpenDocument ( Options . LocalRepositoryPackagesExpanded )

procedure TMainFrm . tbCleanUpClick ( Sender : TObject ):
    var
        Cnt : Integer
    if MessageDlgEx ( rsMainFrm_rsRepositoryCleanup0 , mtInformation , [ mbYes , mbNo ] , Self ) = mrYes then:
        Screen . BeginWaitCursor
        try:
            Cnt := SerializablePackages . Cleanup
        finally:
            Screen . EndWaitCursor
        MessageDlgEx ( Format ( rsMainFrm_rsRepositoryCleanup1 , [ IntToStr ( Cnt ) ] ) , mtInformation , [ mbOk ] , Self )

procedure TMainFrm . tbCreateClick ( Sender : TObject ):
    CreateRepositoryPackagesFrm := TCreateRepositoryPackagesFrm . Create ( MainFrm )
    try:
        CreateRepositoryPackagesFrm . SetType ( 0 )
        CreateRepositoryPackagesFrm . ShowModal
    finally:
        CreateRepositoryPackagesFrm . Free

procedure TMainFrm . pnToolBarResize ( Sender : TObject ):
    var
        I : Integer
        W : Integer
    W := 0
    for I := 0 to tbButtons . ButtonCount - 1 do:
        if tbButtons . Buttons [ I ] . Visible then:
            W := W + tbButtons . Buttons [ I ] . Width
    tbButtons . Width := W + 2
    if tbButtons . Width < 450 then:
        tbButtons . Width := 450
    tbButtons . Left := ( pnToolBar . Width - tbButtons . Width ) div 2
    tbButtons . Height := tbButtons . Buttons [ 0 ] . Height
    tbButtons . Top := ( pnToolBar . Height - tbButtons . Height ) div 2

procedure TMainFrm . miCreateRepositoryPackageClick ( Sender : TObject ):
    tbCreateClick ( tbCreate )

procedure TMainFrm . miCreateJSONForUpdatesClick ( Sender : TObject ):
    var
        Msg : String
    case VisualTree . GetCheckedRepositoryPackages of:
        0:
            Msg := rsCreateJSONForUpdatesFrm_Message0
        1:
            Msg := ''
        2:
            Msg := rsCreateJSONForUpdatesFrm_Message1
    if Msg <> '' then:
        MessageDlgEx ( Msg , mtInformation , [ mbOk ] , MainFrm )
        Exit
    VisualTree . GetPackageList
    CreateJSONForUpdatesFrm := TCreateJSONForUpdatesFrm . Create ( MainFrm )
    try:
        CreateJSONForUpdatesFrm . PopluateTree
        CreateJSONForUpdatesFrm . ShowModal
    finally:
        CreateJSONForUpdatesFrm . Free

procedure TMainFrm . miCreateRepositoryClick ( Sender : TObject ):
    var
        CreateRepositoryFrm : TCreateRepositoryFrm
    CreateRepositoryFrm := TCreateRepositoryFrm . Create ( MainFrm )
    try:
        CreateRepositoryFrm . ShowModal
    finally:
        CreateRepositoryFrm . Free

procedure TMainFrm . miCopyToClpBrdClick ( Sender : TObject ):
    var
        Data : PData
        Node : PVirtualNode
    Node := VisualTree . VST . GetFirstSelected
    if Node <> nil then:
        Data := VisualTree . VST . GetNodeData ( Node )
        case Data ^ . DataType of:
            17:
                Clipboard . AsText := Data ^ . HomePageURL
            18:
                Clipboard . AsText := Data ^ . DownloadURL

procedure TMainFrm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ssCtrl in Shift then:
        if ( Key = 82 ) and ( tbRefresh . Enabled ) then:
            tbRefreshClick ( tbRefresh )
        else if ( Key = 68 ) and ( tbDownload . Enabled ) then:
            tbDownloadClick ( tbDownload )
        else if ( Key = 73 ) and ( tbInstall . Enabled ) then:
            tbInstallClick ( tbInstall )
        else if ( Key = 69 ) and ( tbUpdate . Enabled ) then:
            tbUpdateClick ( tbUpdate )
        else if ( Key = 85 ) and ( tbUninstall . Enabled ) then:
            tbUninstallClick ( tbUninstall )
        else if ( Key = 76 ) and ( tbOpenRepo . Enabled ) then:
            tbOpenRepoClick ( tbOpenRepo )
        else if ( Key = 67 ) and ( tbCleanUp . Enabled ) then:
            tbCleanUpClick ( tbCleanUp )
        else if ( Key = 80 ) and ( tbInstall . Enabled ) then:
            miCreateRepositoryPackageClick ( miCreateRepositoryPackage )
        else if ( Key = 79 ) and ( tbOptions . Enabled ) then:
            tbOptionsClick ( tbOptions )
        else if ( Key = 72 ) and ( tbHelp . Enabled ) then:
            tbHelpClick ( tbHelp )

procedure TMainFrm . miResetRatingClick ( Sender : TObject ):
    var
        Data : PData
        Node : PVirtualNode
        MetaPkg : TMetaPackage
    if MessageDlgEx ( rsMainFrm_miResetRating + '?' , mtConfirmation , [ mbYes , mbNo ] , Self ) <> mrYes then:
        Exit
    Node := VisualTree . VST . GetFirstSelected
    if Node <> nil then:
        Data := VisualTree . VST . GetNodeData ( Node )
        if Data ^ . DataType = 1 then:
            Data ^ . Rating := 0
            MetaPkg := SerializablePackages . FindMetaPackage ( Data ^ . PackageName , fpbPackageName )
            if MetaPkg <> nil then:
                MetaPkg . Rating := 0
            VisualTree . VST . ReinitNode ( Node , False )
            VisualTree . VST . RepaintNode ( Node )

procedure TMainFrm . miSaveCheckedClick ( Sender : TObject ):
    var
        Node : PVirtualNode
        Data : PData
        SL : TStringList
    SD . DefaultExt := '.*.opm'
    SD . Filter := '*.opm|*.opm'

    SL := TStringList . Create
    try:
        Node := VisualTree . VST . GetFirst
        while Node <> nil do:
            if VisualTree . VST . CheckState [ Node ] = csCheckedNormal then:
                Data := VisualTree . VST . GetNodeData ( Node )
                if ( Data ^ . DataType = 2 ) then:
                    SL . Add ( Data ^ . LazarusPackageName )
            Node := VisualTree . VST . GetNext ( Node )
        if Trim ( SL . Text ) = '' then:
            MessageDlgEx ( rsMainFrm_rsMessageNothingChacked , mtInformation , [ mbOk ] , Self )
        else if SD . Execute then:
            SL . SaveToFile ( SD . FileName )
            MessageDlgEx ( Format ( rsMainFrm_resMessageChecksSaved , [ IntToStr ( SL . Count ) ] ) , mtInformation , [ mbOk ] , Self )
    finally:
        SL . Free

procedure TMainFrm . miSaveInstalledClick ( Sender : TObject ):
    var
        Node : PVirtualNode
        Data : PData
        SL : TStringList
    SD . DefaultExt := '.*.opm'
    SD . Filter := '*.opm|*.opm'

    SL := TStringList . Create
    try:
        Node := VisualTree . VST . GetFirst
        while Node <> nil do:
            Data := VisualTree . VST . GetNodeData ( Node )
            if ( Data ^ . DataType = 2 ) and ( Data ^ . InstalledVersion <> '' ) then:
                SL . Add ( Data ^ . LazarusPackageName )
            Node := VisualTree . VST . GetNext ( Node )
        if Trim ( SL . Text ) = '' then:
            MessageDlgEx ( rsMainFrm_rsMessageNothingInstalled , mtInformation , [ mbOk ] , Self )
        else if SD . Execute then:
            SL . SaveToFile ( SD . FileName )
            MessageDlgEx ( Format ( rsMainFrm_resMessageChecksSaved , [ IntToStr ( SL . Count ) ] ) , mtInformation , [ mbOk ] , Self )
    finally:
        SL . Free

procedure TMainFrm . miLoadClick ( Sender : TObject ):
    var
        SL : TStringList
        TrimmedS : String
        I , CheckCount : Integer
        Node : PVirtualNode
        Data : PData
    if OD . Execute then:
        CheckCount := 0
        SL := TStringList . Create
        try:
            SL . LoadFromFile ( OD . FileName )
            for I := 0 to SL . Count - 1 do:
                TrimmedS := Trim ( SL . Strings [ I ] )
                Node := VisualTree . VST . GetFirst
                while Node <> nil do:
                    Data := VisualTree . VST . GetNodeData ( Node )
                    if CompareText ( Trim ( Data ^ . LazarusPackageName ) , TrimmedS ) = 0 then:
                        VisualTree . VST . CheckState [ Node ] := csCheckedNormal
                        Inc ( CheckCount )
                        Break
                    Node := VisualTree . VST . GetNext ( Node )
        finally:
            SL . Free
        if CheckCount > 0 then:
            MessageDlgEx ( Format ( rsMainFrm_resMessageChecksLoaded , [ IntToStr ( CheckCount ) ] ) , mtInformation , [ mbOk ] , Self )

procedure TMainFrm . pnMainResize ( Sender : TObject ):
    pnMessage . Left := ( pnMain . Width - pnMessage . Width ) div 2
    pnMessage . Top := ( pnMain . Height - pnMessage . Height ) div 2

procedure TMainFrm . miJSONShowClick ( Sender : TObject ):
    if not mJSON . Visible then:
        VisualTree . VST . Visible := False
        pnTop . Visible := False
        pnToolBar . Visible := False
        pnReturn . Height := 50
        pnReturn . Visible := True
        mJSON . Visible := True
        mJSON . BringToFront
    else:
        mJSON . SendToBack
        mJSON . Visible := False
        pnReturn . Visible := False
        pnTop . Visible := True
        pnToolBar . Visible := True
        VisualTree . VST . Visible := True

procedure TMainFrm . bReturnClick ( Sender : TObject ):
    miJSONShowClick ( miJSONShow )

procedure TMainFrm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    if Assigned ( Updates ) then:
        Updates . StopUpdate
        Updates . Terminate
        while Assigned ( Updates ) do:
            CheckSynchronize ( 100 )
        // wait for update thread to terminate
        // Remains the slightest chance of a mem leak, since the update thread needs still enough cpu time to finish running the destructor

procedure TMainFrm . miNameAscClick ( Sender : TObject ):
    var
        JSON : TJSONStringType
    JSON := ''
    case ( Sender as TMenuItem ) . Tag of:
        0:
            SerializablePackages . Sort ( stName , soAscendent )
        1:
            SerializablePackages . Sort ( stName , soDescendent )
        2:
            SerializablePackages . Sort ( stDate , soAscendent )
        3:
            SerializablePackages . Sort ( stDate , soDescendent )
    SerializablePackages . PackagesToJSON ( JSON )
    mJSON . Lines . BeginUpdate
    try:
        mJSON . Clear
        mJSON . Text := JSON
    finally:
        mJSON . Lines . EndUpdate

procedure TMainFrm . miSaveToFileClick ( Sender : TObject ):
    var
        JSON : TJSONStringType
        Ms : TMemoryStream
    SD . DefaultExt := '.*.json'
    SD . Filter := '*.json|*.json'
    if SD . Execute then:
        JSON := ''
        SerializablePackages . PackagesToJSON ( JSON )
        Ms := TMemoryStream . Create
        try:
            Ms . Write ( Pointer ( JSON ) ^ , Length ( JSON ) )
            Ms . Position := 0
            Ms . SaveToFile ( SD . FileName )
        finally:
            Ms . Free

procedure TMainFrm . pnReturnResize ( Sender : TObject ):
    bReturn . Left := ( pnReturn . Width - bReturn . Width ) div 2
    bReturn . Top := ( pnReturn . Height - bReturn . Height ) div 2

procedure TMainFrm . SetupControls:
    var
        I : Integer
    Caption := rsLazarusPackageManager

    cbFilterBy . Clear
    cbFilterBy . Items . Add ( rsMainFrm_VSTHeaderColumn_PackageName )
    cbFilterBy . Items . Add ( rsMainFrm_VSTHeaderColumn_LazarusPackage )
    cbFilterBy . Items . Add ( rsMainFrm_VSTText_PackageCategory )
    cbFilterBy . Items . Add ( rsMainFrm_VSTText_PackageStatus )
    cbFilterBy . Items . Add ( rsMainFrm_VSTText_Version )
    cbFilterBy . Items . Add ( rsMainFrm_VSTText_Description )
    cbFilterBy . Items . Add ( rsMainFrm_VSTText_Author )
    cbFilterBy . Items . Add ( rsMainFrm_VSTText_LazCompatibility )
    cbFilterBy . Items . Add ( rsMainFrm_VSTText_FPCCompatibility )
    cbFilterBy . Items . Add ( rsMainFrm_VSTText_SupportedWidgetsets )
    cbFilterBy . Items . Add ( rsMainFrm_VSTText_Packagetype )
    cbFilterBy . Items . Add ( rsMainFrm_VSTText_Dependecies )
    cbFilterBy . Items . Add ( rsMainFrm_VSTText_License )
    cbFilterBy . ItemIndex := 0

    cbPackageType . Clear
    cbPackageType . Items . Add ( '' )
    cbPackageType . Items . Add ( rsMainFrm_VSTText_PackageType2 )
    cbPackageType . Items . Add ( rsMainFrm_VSTText_PackageType1 )
    cbPackageType . Items . Add ( rsMainFrm_VSTText_PackageType0 )
    cbPackageType . Items . Add ( rsMainFrm_VSTText_PackageType3 )

    cbPackageState . Clear
    cbPackageState . Items . Add ( '' )
    cbPackageState . Items . Add ( rsMainFrm_VSTText_PackageState0 )
    cbPackageState . Items . Add ( rsMainFrm_VSTText_PackageState1 )
    cbPackageState . Items . Add ( rsMainFrm_VSTText_PackageState2 )
    cbPackageState . Items . Add ( rsMainFrm_VSTText_PackageState3 )

    cbPackageCategory . Clear
    cbPackageCategory . Items . Add ( '' )
    for I := 0 to MaxCategories - 1 do:
        cbPackageCategory . Items . Add ( Categories [ I ] )

    tbRefresh . Caption := rsMainFrm_TBRefresh_Caption
    tbRefresh . Hint := rsMainFrm_TBRefresh_Hint
    tbDownload . Caption := rsMainFrm_TBDownload_Caption
    tbDownload . Hint := rsMainFrm_TBDownload_Hint
    tbInstall . Caption := rsMainFrm_TBInstall_Caption
    tbInstall . Hint := rsMainFrm_TBInstall_Hint
    tbUpdate . Caption := rsMainFrm_TBUpdate_Caption
    tbUpdate . Hint := rsMainFrm_TBUpdate_Hint
    tbUninstall . Caption := rsMainFrm_TBUninstall_Caption
    tbUninstall . Hint := rsMainFrm_TBUninstall_Hint
    tbOpenRepo . Caption := rsMainFrm_TBOpenRepo_Caption
    tbOpenRepo . Hint := rsMainFrm_TBOpenRepo_Hint
    tbCleanUp . Caption := rsMainFrm_TBCleanUp_Caption
    tbCleanUp . Hint := rsMainFrm_TBCleanUp_Hint
    tbCreate . Caption := rsMainFrm_TBRepository_Caption
    tbCreate . Hint := rsMainFrm_TBRepository_Hint
    tbOptions . Caption := rsMainFrm_TBOptions_Caption
    tbOptions . Hint := rsMainFrm_TBOptions_Hint
    tbHelp . Caption := rsMainFrm_TBHelp_Caption
    tbHelp . Hint := Format ( rsMainFrm_TBHelp_Hint , [ cHelpPage ] )

    miFromRepository . Caption := rsMainFrm_VSTHeaderColumn_Repository
    miFromRepository . Hint := rsMainFrm_VSTHeaderColumn_Repository_Hint
    miFromExteranlSource . Caption := rsMainFrm_VSTHeaderColumn_Update
    miFromExteranlSource . Hint := rsMainFrm_VSTHeaderColumn_Update_Hint
    miCreateRepositoryPackage . Caption := rsMainFrm_miCreateRepositoryPackage
    miCreateJSONForUpdates . Caption := rsMainFrm_miCreateJSONForUpdates
    miCreateRepository . Caption := rsMainFrm_miCreateRepository
    miJSONShow . Caption := rsMainFrm_miJSONShow
    miJSONHide . Caption := rsMainFrm_miJSONHide
    miJSONSort . Caption := rsMainFrm_miJSONSort
    miByName . Caption := rsMainFrm_miByName
    miNameAsc . Caption := rsMainFrm_miAscendent
    miNameDsc . Caption := rsMainFrm_miDescendent
    miByDate . Caption := rsMainFrm_miByDate
    miDateAsc . Caption := rsMainFrm_miAscendent
    miDateDsc . Caption := rsMainFrm_miDescendent
    miSaveToFile . Caption := rsMainFrm_miSaveToFile
    miCopyToClpBrd . Caption := rsMainFrm_miCopyToClpBrd
    miResetRating . Caption := rsMainFrm_miResetRating
    miSave . Caption := rsMainFrm_miSave
    miSaveChecked . Caption := rsMainFrm_miSaveChecked
    miSaveInstalled . Caption := rsMainFrm_miLoadInstalled
    miLoad . Caption := rsMainFrm_miLoad
    edFilter . Hint := rsMainFrm_edFilter_Hint
    spClear . Hint := rsMainFrm_spClear_Hint
    cbFilterBy . Top := ( pnTop . Height - cbFilterBy . Height ) div 2
    pnFilter . Height := cbFilterBy . Height
    pnFilter . Top := ( pnTop . Height - pnFilter . Height ) div 2
    cbPackageState . Top := ( pnTop . Height - cbPackageState . Height ) div 2
    cbPackageType . Top := ( pnTop . Height - cbPackageType . Height ) div 2
    cbPackageCategory . Top := ( pnTop . Height - cbPackageCategory . Height ) div 2
    cbAll . Top := ( pnTop . Height - cbAll . Height ) div 2
    cbAll . Hint := rsMainFrm_cbAll_Hint
    spExpand . Top := ( pnTop . Height - spExpand . Height + 1 ) div 2
    spExpand . Hint := rsMainFrm_spExpand_Hint
    spCollapse . Top := ( pnTop . Height - spCollapse . Height + 1 ) div 2
    spCollapse . Hint := rsMainFrm_spCollapse_Hint
    cbAll . Caption := rsMainFrm_cbAll_Caption
    lbFilterBy . Top := cbFilterBy . Top + ( cbFilterBy . Height - lbFilterBy . Height ) div 2
    lbFilterBy . Caption := rsMainFrm_lbFilter_Caption
    cbFilterBy . Hint := rsMainFrm_cbFilterBy_Hint
    bReturn . Caption := rsMainFrm_bReturn_Caption
    cbPackageCategory . Visible := False
    cbPackageType . Visible := False
    cbPackageState . Visible := False

procedure TMainFrm . SetupColors:
    VisualTree . SetupColors
    if not Options . UseDefaultTheme then:
        Self . Color := clBtnFace
        pnMain . Color := clBtnFace
        pnMessage . Color := clBtnFace
        pnTop . Color := clBtnFace
        mJSON . Color := clBtnFace
    else:
        pnMain . Color := VisualTree . VST . GetDefaultColor ( dctBrush )
        pnMessage . Color := VisualTree . VST . GetDefaultColor ( dctBrush )

end.
