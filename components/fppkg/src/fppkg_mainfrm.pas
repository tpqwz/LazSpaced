{ Main form for the lazarus package manager

  Copyright (C) 2011 Darius Blaszyk

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}
unit fppkg_mainfrm

{$mode objfpc}
{$H+}

{$ifndef ver3}
{$error This packagemanager only works with fpc 3.1.1 or higher.}
{$endif}

interface

//IDE interface
// Repository handler objects
// Package Handler components
//downloader
uses Classes , SysUtils , lazCollections , Forms , Controls , StdCtrls , ComCtrls , ExtCtrls , Buttons , Menus , CheckLst , Dialogs , fppkg_const , LCLIntf , LMessages , fppkg_optionsfrm , fppkg_details , pkgFppkg , {$IFDEF LazarusIDEPackage} PackageIntf , IDECommands , contnrs , fppkg_lpk , IDEOptionsIntf , {$ENDIF} fprepos , pkgmessages , pkgglobals , pkgoptions , pkgrepos , laz_pkgrepos , pkghandler , pkgcommands , pkgfphttp , FppkgWorkerThread

type

    { TFppkgForm }

    TFppkgForm = class ( TForm ):
        CategoriesLabel : TLabel
        CategoryCheckListBox : TCheckListBox
        FilterPanel : TPanel
        MenuItem5 : TMenuItem
        miCleanMessages : TMenuItem
        OutputMemo : TMemo
        MenuItem3 : TMenuItem
        MenuItem4 : TMenuItem
        miShowDetails : TMenuItem
        miSeparator : TMenuItem
        PackageListView : TListView
        PackageSupportImages : TImageList
        MainMenu : TMainMenu
        MenuItem1 : TMenuItem
        MenuItem2 : TMenuItem
        miExit : TMenuItem
        miSelect : TMenuItem
        miUnselect : TMenuItem
        miFile : TMenuItem
        PackagePopupMenu : TPopupMenu
        Panel : TPanel
        SearchEdit : TEdit
        Splitter1 : TSplitter
        StatusBar1 : TStatusBar
        SupportCheckGroup : TCheckGroup
        ToolbarImages : TImageList
        SearchLabel : TLabel
        SearchPanel : TPanel
        SearchButton : TSpeedButton
        ToolBar : TToolBar
        BuildButton : TToolButton
        CompileButton : TToolButton
        FixBrokenButton : TToolButton
        UpdateButton : TToolButton
        InstallButton : TToolButton
        CleanButton : TToolButton
        ArchiveButton : TToolButton
        DownloadButton : TToolButton
        UninstallButton : TToolButton
        VertSplitter : TSplitter
        procedure ArchiveButtonClick ( Sender : TObject )
        procedure BuildButtonClick ( Sender : TObject )
        procedure CategoryCheckListBoxClickCheck ( Sender : TObject )
        procedure CleanButtonClick ( Sender : TObject )
        procedure CompileButtonClick ( Sender : TObject )
        procedure DownloadButtonClick ( Sender : TObject )
        procedure FixBrokenButtonClick ( Sender : TObject )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure InstallButtonClick ( Sender : TObject )
        procedure MenuItem4Click ( Sender : TObject )
        procedure miClearMemoClick ( Sender : TObject )
        procedure miCleanMessagesClick ( Sender : TObject )
        procedure PackageListViewDblClick ( Sender : TObject )
        procedure MenuItem2Click ( Sender : TObject )
        procedure miExitClick ( Sender : TObject )
        procedure miSelectClick ( Sender : TObject )
        procedure miUnselectClick ( Sender : TObject )
        procedure SearchButtonClick ( Sender : TObject )
        procedure SearchEditKeyUp ( Sender : TObject ; var Key : word ; Shift : TShiftState )
        procedure SupportCheckGroupItemClick ( Sender : TObject ; Index : integer )
        procedure UninstallButtonClick ( Sender : TObject )
        procedure UpdateButtonClick ( Sender : TObject )
        procedure HandleLog ( var Msg : TLMessage ); message WM_LogMessageWaiting;
        procedure HandleWorkerThreadDone ( var Msg : TLMessage ); message WM_WorkerThreadDone;
        private
        SearchPhrases : TStrings

        FBufferLogLines : TStrings
        FLogMonitor : TLazMonitor
        FMainThreadTriggered : Boolean

        FFPpkg : TpkgFPpkg
        FLazPackages : TLazPackages
        FErrors : TStringList
        FCurrentlyRunningTaskDescription : string

        FWorkerThread : TFppkgWorkerThread

        function PkgColumnValue ( AName : string ; pkg : TLazPackage ) : string

        function FindSearchPhrase ( pkg : TLazPackage ) : boolean
        function FindCategory ( pkg : TLazPackage ) : boolean
        function FindSupport ( pkg : TLazPackage ) : boolean
        procedure GetSelectedPackages ( var s : TStrings )

        procedure MaybeCreateLocalDirs
        procedure DoRun ( cfg : TFppkgConfigOptions ; ParaAction : string ; ParaPackages : TStrings ; Description : string )

        procedure UpdatePackageListView
        procedure ListPackages

        procedure LoadFppkgConfiguration
        procedure RescanPackages
        procedure SetupColumns

        procedure ShowError ( const Description , Error : String )
        public
        procedure OnErrorThreadSafe ( const Msg : String )
        procedure OnLogThreadSafe ( const Msg : String )

var
    FppkgForm : TFppkgForm
    FppkgCfg : TFppkgConfigOptions

implementation

{$R *.lfm}

uses Masks , fppkg_aboutfrm , fppkg_initializeoptionsfrm

procedure LazLog ( Level : TLogLevel ; const Msg : string ):
    var
        Prefix : string
    if not ( Level in LogLevels ) then:
        exit
    case Level of:
        llWarning:
            Prefix := SWarning
        llError:
            Prefix := SError
        llInfo:
            Prefix := SInfo
        llCommands:
            Prefix := SCommand
        llDebug:
            Prefix := SDebug
        llProgress:
            Prefix := SProgress
        else:
            Prefix := ''

    if Assigned ( FppkgForm ) then:
        FppkgForm . OnLogThreadSafe ( DateTimeToStr ( Now ) + ' ' + Prefix + ' ' + Msg )

procedure LazError ( const Msg : String ):
    LazLog ( llError , Msg )
    if Assigned ( FppkgForm ) then:
        FppkgForm . OnErrorThreadSafe ( Msg )
    else:
        ShowMessage ( Msg )

{ TFppkgForm }

procedure TFppkgForm . FixBrokenButtonClick ( Sender : TObject ):
    var
        s : TStrings
    s := TStringList . Create
    DoRun ( FppkgCfg , 'fixbroken' , s , SActFixBroken )
    ListPackages
    UpdatePackageListView
    s . Free

procedure TFppkgForm . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    if Assigned ( FWorkerThread ) and not FWorkerThread . Finished then:
        ShowMessage ( SMsgFppkgRunning )
        CanClose := False

procedure TFppkgForm . CleanButtonClick ( Sender : TObject ):
    var
        s : TStrings
    s := TStringList . Create

    GetSelectedPackages ( s )

    if s . Count = 0 then:
        ShowError ( SActCleanPackages , SErrNoPackageSpecified )
    else:
        DoRun ( FppkgCfg , 'clean' , S , SActCleanPackages )

    s . Free

procedure TFppkgForm . CompileButtonClick ( Sender : TObject ):
    var
        s : TStrings
    s := TStringList . Create

    GetSelectedPackages ( s )

    if s . Count = 0 then:
        ShowError ( SActCompilePackages , SErrNoPackageSpecified )
    else:
        DoRun ( FppkgCfg , 'compile' , s , SActCompilePackages )

    s . Free

procedure TFppkgForm . DownloadButtonClick ( Sender : TObject ):
    var
        s : TStrings
    s := TStringList . Create

    GetSelectedPackages ( s )

    if s . Count = 0 then:
        ShowError ( SActDownloadPackages , SErrNoPackageSpecified )
    else:
        DoRun ( FppkgCfg , 'download' , s , SActDownloadPackages )

    s . Free

procedure TFppkgForm . ArchiveButtonClick ( Sender : TObject ):
    var
        s : TStrings
    s := TStringList . Create

    GetSelectedPackages ( s )

    if s . Count = 0 then:
        ShowError ( SActArchivePackages , SErrNoPackageSpecified )
    else:
        DoRun ( FppkgCfg , 'archive' , s , SActArchivePackages )

    s . Free

procedure TFppkgForm . BuildButtonClick ( Sender : TObject ):
    var
        s : TStrings
    s := TStringList . Create

    GetSelectedPackages ( s )

    if s . Count = 0 then:
        ShowError ( SActBuildPackages , SErrNoPackageSpecified )
    else:
        DoRun ( FppkgCfg , 'build' , s , SActBuildPackages )

    s . Free

procedure TFppkgForm . CategoryCheckListBoxClickCheck ( Sender : TObject ):
    UpdatePackageListView

procedure TFppkgForm . FormCreate ( Sender : TObject ):
    //setup log callback function

    // This is a strange hack. When a message is send to this form while it
    // is being created, the checkboxes in the PackageListView are not visible
    // afterwards.
    FMainThreadTriggered := True

    FLogMonitor := TLazMonitor . Create
    FBufferLogLines := TStringList . Create
    LogLevels := AllLogLevels
    LogHandler := @ LazLog

    //setup error callback function
    ErrorHandler := @ LazError

    if not TInitializeOptionsForm . CheckInitialConfiguration then:
        Application . Terminate
        Exit
    // Setting up the Lazarus directory for fppkg was part of an earlier attempt
    // to compile Lazarus with fppkg. This is done in a different manner now,
    // but it could be that we need this again, so keep the code for now.
    //TInitializeOptionsForm.CheckLazarusConfiguration;

    FFPpkg := TpkgFPpkg . Create ( Self )

    LoadFppkgConfiguration

    Caption := rsFreePascalPackageManagerForLazarus

    SupportCheckGroup . Checked [ 0 ] := True
    SupportCheckGroup . Checked [ 1 ] := True
    SupportCheckGroup . Checked [ 2 ] := True

    SearchPhrases := TStringList . Create
    SearchPhrases . Delimiter := ' '

    FLazPackages := TLazPackages . Create ( Self )
    FLazPackages . PackageManager := FFPpkg

    SetupColumns

    RescanPackages

    FLogMonitor . Enter
    // Hack, see the earlier comment.
    FMainThreadTriggered := false
    FErrors := TStringList . Create
    FLogMonitor . Release

procedure TFppkgForm . FormDestroy ( Sender : TObject ):
    if Assigned ( FWorkerThread ) then:
        FWorkerThread . Terminate
        FWorkerThread . WaitFor
        FWorkerThread . Free

    FLogMonitor . Free
    FreeAndNil ( FErrors )
    FBufferLogLines . Free
    SearchPhrases . Free

procedure TFppkgForm . InstallButtonClick ( Sender : TObject ):
    var
        s : TStrings
        {$IFDEF LazarusIDEPackage}
        (*
    P: TLazFPPackage;
    RebuildLazarus: boolean;
    PkgFlags: TPkgInstallInIDEFlags;
    APackage: TIDEPackage;
    InstPackages: TObjectList;
    i, j, k: integer;
    LPKFile: string;
*)
        {$ENDIF}
    s := TStringList . Create

    GetSelectedPackages ( s )

    if s . Count = 0 then:
        ShowError ( SActInstallPackages , SErrNoPackageSpecified )
    else:
        DoRun ( FppkgCfg , 'install' , s , SActInstallPackages )
        ListPackages
        UpdatePackageListView

        {$IFDEF LazarusIDEPackage}
        (*
    RebuildLazarus := False;
    InstPackages:=TObjectList.create;
    try
      PkgFlags := [piiifQuiet];
      for i:=0 to s.Count-1 do
      begin
        P := Repository.FindPackage(s.Strings[i]) as TLazFPPackage;
        if P.HasLazarusPackageFiles then
          for j := 0 to p.LazarusPackageFiles.Count-1 do
          begin
            LPKFile := P.LazarusPackageFiles.Strings[j];

            //make sure to determine if the IDE needs to be rebuilt
            if LPKStatus(LPKFile) in [lpDesigntime, lpBoth] then
            begin
              RebuildLazarus := True;
              PkgFlags := PkgFlags + [piiifRebuildIDE];
            end;

            //add LPK file to IDE
            {$note what's the modal result doing here?}

            PackageEditingInterface.DoOpenPackageFile(LPKFile,[pofRevert,pofDoNotOpenEditor],true);
            APackage := nil;
            for k := 0 to PackageEditingInterface.GetPackageCount-1 do
              if PackageEditingInterface.GetPackages(k).Filename = LPKFile then
                begin
                  APackage := PackageEditingInterface.GetPackages(k);
                  break;
                end;
            if not assigned(APackage) then
              raise exception.create('Failed to find just installed package. Something went wrong.');
            InstPackages.Add(APackage);
          end;
      end;

      if InstPackages.Count>0 then
        PackageEditingInterface.InstallPackages(InstPackages,PkgFlags);
    finally
      InstPackages.Free;
    end;
    if RebuildLazarus then
      ExecuteIDECommand(Self, ecBuildLazarus);
*)
        {$ENDIF}
    s . Free

procedure TFppkgForm . MenuItem4Click ( Sender : TObject ):
    if not Assigned ( FppkgAboutForm ) then:
        FppkgAboutForm := TFppkgAboutForm . Create ( Self )

    FppkgAboutForm . ShowModal
    FreeAndNil ( FppkgAboutForm )

procedure TFppkgForm . miClearMemoClick ( Sender : TObject ):
    OutputMemo . Clear

procedure TFppkgForm . miCleanMessagesClick ( Sender : TObject ):
    OutputMemo . Clear

procedure TFppkgForm . PackageListViewDblClick ( Sender : TObject ):
    //only for selected items show details
    if not Assigned ( PackageListView . Selected ) then:
        exit

    if not Assigned ( PkgDetailsForm ) then:
        PkgDetailsForm := TPkgDetailsForm . Create ( Self )

    PkgDetailsForm . PackageName := PackageListView . Selected . Caption
    PkgDetailsForm . LazPackages := FLazPackages
    PkgDetailsForm . ShowModal

    FreeAndNil ( PkgDetailsForm )

procedure TFppkgForm . MenuItem2Click ( Sender : TObject ):
    if not Assigned ( OptionsForm ) then:
        OptionsForm := TOptionsForm . Create ( Self )

    OptionsForm . ShowModal

    //to be sure setup the view again
    SetupColumns
    UpdatePackageListView

procedure TFppkgForm . miExitClick ( Sender : TObject ):
    Close

procedure TFppkgForm . miSelectClick ( Sender : TObject ):
    var
        i : integer
    for i := 0 to PackageListView . Items . Count - 1 do:
        if PackageListView . Items [ i ] . Selected then:
            PackageListView . Items [ i ] . Checked := True

procedure TFppkgForm . miUnselectClick ( Sender : TObject ):
    var
        i : integer
    for i := 0 to PackageListView . Items . Count - 1 do:
        if PackageListView . Items [ i ] . Selected then:
            PackageListView . Items [ i ] . Checked := False

procedure TFppkgForm . SearchButtonClick ( Sender : TObject ):
    SearchPhrases . DelimitedText := SearchEdit . Text
    UpdatePackageListView

procedure TFppkgForm . SearchEditKeyUp ( Sender : TObject ; var Key : word ; Shift : TShiftState ):
    if Key = 13 then:
        SearchPhrases . DelimitedText := SearchEdit . Text
        UpdatePackageListView

procedure TFppkgForm . SupportCheckGroupItemClick ( Sender : TObject ; Index : integer ):
    UpdatePackageListView

procedure TFppkgForm . UninstallButtonClick ( Sender : TObject ):
    var
        s : TStrings
    s := TStringList . Create

    GetSelectedPackages ( s )

    if s . Count = 0 then:
        ShowError ( SActUnInstPackages , SErrNoPackageSpecified )
    else:
        DoRun ( FppkgCfg , 'uninstall' , s , SActUnInstPackages )
        ListPackages
        UpdatePackageListView
    s . Free

procedure TFppkgForm . UpdateButtonClick ( Sender : TObject ):
    var
        s : TStrings
    s := TStringList . Create
    DoRun ( FppkgCfg , 'update' , s , SActUpdate )
    UpdatePackageListView
    s . Free

procedure TFppkgForm . HandleLog ( var Msg : TLMessage ):
    var
        SB : TMemoScrollbar
    FLogMonitor . Enter
    try:
        OutputMemo . Lines . AddStrings ( FBufferLogLines )
        FBufferLogLines . Clear
        FMainThreadTriggered := false
        SB := OutputMemo . VertScrollBar
        SB . Position := SB . Range - SB . Page
    finally:
        FLogMonitor . Leave

procedure TFppkgForm . HandleWorkerThreadDone ( var Msg : TLMessage ):
    var
        s : String
    FLogMonitor . Enter
    try:
        if FErrors . Count > 0 then:
            ShowError ( FCurrentlyRunningTaskDescription , FErrors [ 0 ] )
        else:
            s := Format ( SMsgActionSucceeded , [ FCurrentlyRunningTaskDescription ] )
            s [ 1 ] := upCase ( s [ 1 ] )
            ShowMessage ( s )
    finally:
        FLogMonitor . Leave
    FreeAndNil ( FWorkerThread )
    RescanPackages

procedure TFppkgForm . MaybeCreateLocalDirs:
    ForceDirectories ( FFPpkg . Options . GlobalSection . BuildDir )
    ForceDirectories ( FFPpkg . Options . GlobalSection . ArchivesDir )
    ForceDirectories ( FFPpkg . Options . GlobalSection . CompilerConfigDir )

function TFppkgForm . FindSearchPhrase ( pkg : TLazPackage ) : boolean:
    var
        i : integer
        searchmask : string
    Result := False

    if SearchPhrases . Count = 0 then:
        Result := True

    for i := 0 to SearchPhrases . Count - 1 do:
        searchmask := LowerCase ( '*' + SearchPhrases [ i ] + '*' )

        if MatchesMask ( LowerCase ( pkg . Description ) , searchmask ) or MatchesMask ( LowerCase ( pkg . Category ) , searchmask ) or MatchesMask ( LowerCase ( pkg . Keywords ) , searchmask ) or MatchesMask ( LowerCase ( pkg . Name ) , searchmask ) then:
            Result := True
            exit

function TFppkgForm . FindCategory ( pkg : TLazPackage ) : boolean:
    var
        i : integer
        searchmask : string
    Result := False

    for i := 0 to CategoryCheckListBox . Count - 1 do:
        if CategoryCheckListBox . Checked [ i ] then:
            //determine the searchmask
            if CategoryCheckListBox . Items [ i ] = 'All' then:
                searchmask := '*'
            else if CategoryCheckListBox . Items [ i ] = 'Unknown' then:
                searchmask := ''
            else:
                searchmask := CategoryCheckListBox . Items [ i ]

            if MatchesMask ( pkg . Category , searchmask ) then:
                Result := True
                exit

function TFppkgForm . FindSupport ( pkg : TLazPackage ) : boolean:
    Result := False

    //FPC
    Result := Result or ( SupportCheckGroup . Checked [ 0 ] and ( pkg . Support = 'FPC' ) )

    //Lazarus
    Result := Result or ( SupportCheckGroup . Checked [ 1 ] and ( pkg . Support = 'Lazarus' ) )

    //Rest
    Result := Result or ( SupportCheckGroup . Checked [ 2 ] and ( ( pkg . Support <> 'FPC' ) and ( pkg . Support <> 'Lazarus' ) ) )

procedure TFppkgForm . GetSelectedPackages ( var s : TStrings ):
    var
        i : integer
    for i := 0 to PackageListView . Items . Count - 1 do:
        if PackageListView . Items [ i ] . Checked then:
            s . Add ( PackageListView . Items [ i ] . Caption )

procedure TFppkgForm . DoRun ( cfg : TFppkgConfigOptions ; ParaAction : string ; ParaPackages : TStrings ; Description : string ):
    if Assigned ( FWorkerThread ) then:
        if not FWorkerThread . Finished then:
            ShowMessage ( SMsgFppkgRunning )
            Exit
        FWorkerThread . WaitFor
        FWorkerThread . Free
    FErrors . Clear
    FCurrentlyRunningTaskDescription := Description
    FWorkerThread := TFppkgWorkerThread . Create ( ParaAction , ParaPackages , Description , Handle )

function TFppkgForm . PkgColumnValue ( AName : string ; pkg : TLazPackage ) : string:
    case AName of:
        'Name':
            Result := pkg . Name
        'State':
            Result := SLazPackageInstallStateString [ pkg . State ]
        'Version':
            Result := pkg . Version
        'Info':
            Result := pkg . GetInfo ( FFPpkg )
        'Description':
            Result := pkg . Description
        'Keywords':
            Result := pkg . Keywords
        'Category':
            Result := pkg . Category

procedure TFppkgForm . UpdatePackageListView:
    var
        i , c : integer
        li : TListItem
        pkg : TLazPackage
        f : boolean
    //setup the package listview
    PackageListView . BeginUpdate

    PackageListView . Clear

    for i := 0 to FLazPackages . Count - 1 do:
        pkg := FLazPackages . PkgData [ i ]

        if FindSearchPhrase ( pkg ) and FindCategory ( pkg ) and FindSupport ( pkg ) then:
            li := PackageListView . Items . Add

            f := False
            for c := 0 to LazPkgOptions . PkgColumnCount - 1 do:
                if LazPkgOptions . PkgColumns [ c ] . Visible then:
                    if not f then:
                        li . Caption := PkgColumnValue ( LazPkgOptions . PkgColumns [ c ] . Name , pkg )
                        f := True
                    else:
                        li . SubItems . Add ( PkgColumnValue ( LazPkgOptions . PkgColumns [ c ] . Name , pkg ) )

            //add images to supported packages
            if CompareText ( pkg . Support , 'fpc' ) = 0 then:
                li . ImageIndex := FPC_SUPPORTED
            else if CompareText ( pkg . Support , 'lazarus' ) = 0 then:
                li . ImageIndex := LAZARUS_SUPPORTED
            else:
                li . ImageIndex := COMMUNITY_SUPPORTED

    PackageListView . EndUpdate

procedure TFppkgForm . ListPackages:
    var
        i , RepoIndex : integer
        cat : string
        Repository : TFPRepository
        Package : TFPPackage
        pkg : TLazPackage
    //update the package list
    FLazPackages . Clear

    for RepoIndex := 0 to FFPpkg . RepositoryList . Count - 1 do:
        Repository := FFPpkg . RepositoryList . Items [ RepoIndex ] as TFPRepository
        for i := 0 to Repository . PackageCount - 1 do:
            Package := Repository . Packages [ i ]
            FLazPackages . AddFPPackage ( Package )

    //setup the categories listview
    CategoryCheckListBox . Clear
    CategoryCheckListBox . Items . Add ( 'All' )
    for i := 0 to FLazPackages . Count - 1 do:
        pkg := FLazPackages . PkgData [ i ]

        if pkg . Category = '' then:
            cat := 'Unknown'
        else:
            cat := pkg . Category

        if CategoryCheckListBox . Items . IndexOf ( cat ) = - 1 then:
            CategoryCheckListBox . Items . Add ( cat )

    //check all the items
    for i := 0 to CategoryCheckListBox . Count - 1 do:
        CategoryCheckListBox . Checked [ i ] := True

procedure TFppkgForm . LoadFppkgConfiguration:
    var
        i : Integer
    FFPpkg . InitializeGlobalOptions ( IDEEnvironmentOptions . GetParsedFppkgConfig )

    FFPpkg . Options . GlobalSection . Downloader := 'FPC'

    SetLength ( FPMKUnitDeps , FPMKUnitDepDefaultCount )
    for i := 0 to FPMKUnitDepDefaultCount - 1 do:
        FPMKUnitDeps [ i ] := FPMKUnitDepsDefaults [ i ]

    FFPpkg . InitializeCompilerOptions

    FFPpkg . CompilerOptions . CheckCompilerValues
    FFPpkg . FpmakeCompilerOptions . CheckCompilerValues

    FFPpkg . ScanPackages

    if not Assigned ( FFPpkg . FindPackage ( 'rtl' , pkgpkInstalled ) ) then:
        ShowMessage ( 'Fppkg seems to be configured, but the RTL could not be found. Please fix the Fppkg-configuration with the wizard or manualy.' )
        if TInitializeOptionsForm . RecreateFppkgConfiguration then:
            LoadFppkgConfiguration
    else:
        // Setting up the Lazarus directory for fppkg was part of an earlier attempt
        // to compile Lazarus with fppkg. This is done in a different manner now,
        // but it could be that we need this again, so keep the code for now.
        {  else if not Assigned(FFPpkg.FindPackage('lcl', pkgpkInstalled)) then
    begin
      ShowMessage('Fppkg seems to be configured for using Lazarus-packages, but the LCL could not be found. Please fix the Fppkg-configuration for Lazarus with the wizard or manualy.');
      if TInitializeOptionsForm.RecreateLazarusConfiguration then
        begin
          LoadFppkgConfiguration;
        end;
    end}
        FFPpkg . LoadLocalAvailableMirrors

procedure TFppkgForm . RescanPackages:
    FFPpkg . ScanAvailablePackages
    FFPpkg . ScanPackages
    ListPackages
    UpdatePackageListView

procedure TFppkgForm . SetupColumns:
    var
        c : Integer
        col : TListColumn
    PackageListView . BeginUpdate
    //setup columns
    PackageListView . Columns . Clear
    for c := 0 to LazPkgOptions . PkgColumnCount - 1 do:
        if LazPkgOptions . PkgColumns [ c ] . Visible then:
            col := PackageListView . Columns . Add
            col . Caption := LazPkgOptions . PkgColumns [ c ] . Name
            col . AutoSize := True
    PackageListView . EndUpdate

procedure TFppkgForm . ShowError ( const Description , Error : String ):
    ShowMessage ( Format ( SErrActionFailed , [ Description , Error ] ) )

procedure TFppkgForm . OnErrorThreadSafe ( const Msg : String ):
    // Cache all errors and show the them after a command has been finished
    // completely. This because most problems lead to multiple errors, which is
    // annoying in a GUI-environment
    FLogMonitor . Enter
    try:
        if Assigned ( FErrors ) then:
            FErrors . Add ( Msg )
            Exit
    finally:
        FLogMonitor . Leave
    ShowError ( SActInitializeFppkg , Msg )

procedure TFppkgForm . OnLogThreadSafe ( const Msg : String ):
    FLogMonitor . Enter
    try:
        FBufferLogLines . Add ( Msg )
        if not FMainThreadTriggered then:
            FMainThreadTriggered := true
            PostMessage ( Handle , WM_LogMessageWaiting , 0 , 0 )
        else:
            FMainThreadTriggered := True
    finally:
        FLogMonitor . Leave

end.
