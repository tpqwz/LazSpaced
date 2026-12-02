{
  ToDo:
    - menu item  View -> Project Groups
    - update files when project/package/file changes in IDE
    - update dependencies when changed in IDE
    - update when files changed on disk
    - show active build mode, active project
    - upate menu items enabled state
    - "find" as in the Messages window
    - find in files
    - options: show file names with relative paths
    - options: show icons, show text, show icons+text
    - "New" button to create a package/project/file and add to project groups
    - clean function, like the Run / Clean up and build dialog
    - drag and drop within the editor
      - order targets
      - move targets between sub groups
      - move file to another project
    - save session in project group, allowing to quickly switch the active project
    - load sub projects in IDE to use code navigation for files not in the active project
    - find references in files

    - menu item: open project in new IDE instance
    - add menu items for project for all project inspector functions.
    - add menu items for package for all package editor functions.
    - add root node for packages: when opening a package editor add node instead
    - multiple project groups in editor
}
unit ProjectGroup

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// CodeTools
// BuildIntf
// IdeIntf
// ProjectGroups
uses Classes , SysUtils , contnrs , LazFileUtils , FileUtil , LazFileCache , LazConfigStorage , Laz2_XMLCfg , LazTracer , LazUtilities , AvgLvlTree , LazStringUtils , Controls , Forms , Dialogs , FileProcs , CodeToolManager , CodeCache , PackageIntf , PackageDependencyIntf , PackageLinkIntf , ProjectIntf , CompOptsIntf , BaseIDEIntf , IDEExternToolIntf , MacroIntf , MacroDefIntf , MenuIntf , LazIDEIntf , IDEDialogs , IDECommands , IDEMsgIntf , ToolBarIntf , ProjectGroupIntf , ProjectGroupStrConst

const
    PGOptionsFileName = 'projectgroupsoptions.xml'
    PGFileVersion = 2

type
    { TIDECompileTarget }

    TIDECompileTarget = class ( TPGCompileTarget ):
        private
        FBuildModes : TObjectList
        FFiles : TStringList
        FRequiredPackages : TObjectList
        // list of TPGDependency
        function CheckIDEIsReadyForBuild : boolean
        function CompileUsingLazBuild ( const AAction : TPGTargetAction ; aBuildMode : string = '' ) : TPGActionResult
        protected
        function GetBuildModeCount : integer; override;
        function GetBuildModes ( Index : integer ) : TPGBuildMode; override;
        function GetFileCount : integer; override;
        function GetFiles ( Index : integer ) : string; override;
        function GetRequiredPackageCount : integer; override;
        function GetRequiredPackages ( Index : integer ) : TPGDependency; override;
        procedure LoadPackage
        procedure LoadProject
        procedure LoadProject_GroupSettings ( XMLConfig : TXMLConfig ; aPath : string ; FileVersion : Integer )
        procedure SaveProject_GroupSettings ( XMLConfig : TXMLConfig ; aPath : string )
        procedure LoadProjectGroup ( Recursively : boolean )
        function ProjectAction ( AAction : TPGTargetAction ; StartBuildMode : string = '' ) : TPGActionResult
        function PackageAction ( AAction : TPGTargetAction ) : TPGActionResult
        function ProjectGroupAction ( AAction : TPGTargetAction ) : TPGActionResult
        function PascalFileAction ( AAction : TPGTargetAction ) : TPGActionResult
        function ExternalToolAction ( AAction : TPGTargetAction ) : TPGActionResult
        function PerformAction ( AAction : TPGTargetAction ) : TPGActionResult; override;
        function PerformNextTarget ( AAction : TPGTargetAction ) : TPGActionResult
        procedure ActiveChanged ( Sender : TPGCompileTarget ); override;
        procedure SetParent ( NewParent : TPGCompileTarget ); virtual;
        public
        destructor Destroy; override;
        procedure LoadTarget ( Recursively : boolean ); virtual;
        procedure LoadGroupSettings ( XMLConfig : TXMLConfig ; aPath : string ; FileVersion : Integer )
        procedure SaveGroupSettings ( XMLConfig : TXMLConfig ; aPath : string )
        procedure UnLoadTarget; virtual;
        procedure Modified; override;
        function PerformBuildModeAction ( AAction : TPGTargetAction ; aModeIdentifier : string ) : TPGActionResult; override;

    // Since a project group iself is also a target, we need a target to represent
    // the root projectgroup.

    { TRootProjectGroupTarget }

    TRootProjectGroupTarget = class ( TIDECompileTarget ):
        protected
        procedure SetTargetType ( AValue : TPGTargetType ); override;
        public
        constructor Create ( aOwner : TProjectGroup )
        Destructor Destroy; override;

    TTargetEvent = procedure ( Sender : TObject ; Target : TPGCompileTarget ) of object
    TTargetExchangeEvent = procedure ( Sender : TObject ; Target1 , Target2 : TPGCompileTarget ) of object

    { TIDEProjectGroup }

    TIDEProjectGroup = class ( TProjectGroup ):
        private
        FActiveTarget : TPGCompileTarget
        FOnFileNameChange : TNotifyEvent
        FOnTargetActiveChanged : TTargetEvent
        FOnTargetInserted : TTargetEvent
        FOnTargetDeleted : TTargetEvent
        FOnTargetsExchanged : TTargetExchangeEvent
        FTargets : TFPObjectList
        protected
        procedure SetFileName ( AValue : String ); override;
        function GetTarget ( Index : Integer ) : TPGCompileTarget; override;
        function GetTargetCount : Integer; override;
        function GetActiveTarget : TPGCompileTarget; override;
        procedure SetActiveTarget ( AValue : TPGCompileTarget ); override;
        procedure DoTargetDeleted ( Sender : TObject ; Target : TPGCompileTarget )
        procedure DoTargetInserted ( Sender : TObject ; Target : TPGCompileTarget )
        public
        constructor Create ( aCompileTarget : TIDECompileTarget )
        destructor Destroy; override;
        procedure Clear
        procedure CheckInvalidCycle ( const aFilename : string )
        function IndexOfTarget ( const Target : TPGCompileTarget ) : Integer; override;
        function AddTarget ( Const AFileName : String ) : TPGCompileTarget; override;
        function InsertTarget ( const Target : TPGCompileTarget ; Index : Integer ) : Integer; override;
        procedure RemoveTarget ( Index : Integer ); override;
        procedure ExchangeTargets ( OldIndex , NewIndex : Integer ); override;
        procedure ActiveTargetChanged ( T : TPGCompileTarget )
        function UpdateMissing : boolean; override;
        function LoadFromFile ( Options : TProjectGroupLoadOptions ) : Boolean
        function SaveToFile : Boolean
        property OnFileNameChange : TNotifyEvent Read FOnFileNameChange Write FOnFileNameChange
        property OnTargetInserted : TTargetEvent Read FOnTargetInserted Write FOnTargetInserted
        property OnTargetDeleted : TTargetEvent Read FOnTargetDeleted Write FOnTargetDeleted
        property OnTargetActiveChanged : TTargetEvent Read FOnTargetActiveChanged Write FOnTargetActiveChanged
        property OnTargetsExchanged : TTargetExchangeEvent Read FOnTargetsExchanged Write FOnTargetsExchanged

    { TIDEProjectGroupOptions }

    TIDEProjectGroupOptions = class:
        private
        FBuildCommandToCompileTarget : Boolean
        FChangeStamp : integer
        FLastGroupFile : string
        FLastSavedChangeStamp : integer
        FOpenLastGroupOnStart : Boolean
        FRecentProjectGroups : TStringList
        FShowTargetPaths : boolean
        function GetModified : boolean
        procedure SetBuildCommandToCompileTarget ( const AValue : Boolean )
        procedure SetLastGroupFile ( const AValue : string )
        procedure SetModified ( AValue : boolean )
        procedure SetOpenLastGroupOnStart ( const AValue : Boolean )
        procedure SetShowTargetPaths ( AValue : boolean )
        public
        constructor Create
        destructor Destroy; override;
        procedure SaveSafe
        procedure LoadSafe
        procedure SaveToFile ( aFilename : string )
        procedure LoadFromFile ( aFilename : string )
        // changestamp
        procedure IncreaseChangeStamp
        property ChangeStamp : integer read FChangeStamp
        property Modified : boolean read GetModified write SetModified
        // recent project groups
        property RecentProjectGroups : TStringList read FRecentProjectGroups
        procedure AddToRecentProjectGroups ( aFilename : string )
        // misc
        property LastGroupFile : string read FLastGroupFile write SetLastGroupFile
        property OpenLastGroupOnStart : Boolean read FOpenLastGroupOnStart write SetOpenLastGroupOnStart
        property ShowTargetPaths : boolean read FShowTargetPaths write SetShowTargetPaths
        property BuildCommandToCompileTarget : Boolean read FBuildCommandToCompileTarget write SetBuildCommandToCompileTarget

    { TPGUndoItem }

    TPGUndoItem = class:

    { TPGUndoDelete }

    TPGUndoDelete = class ( TPGUndoItem ):
        public
        Group : TIDEProjectGroup
        Target : TIDECompileTarget
        // owned by this undo item
        InFrontFile , BehindFile : string
        destructor Destroy; override;

    { TIDEProjectGroupManager }

    TIDEProjectGroupManager = Class ( TProjectGroupManager ):
        private
        FEditor : TForm
        FIdleConnected : boolean
        FOnEditorOptionsChanged : TNotifyEvent
        FUndoList : TObjectList
        // list of TPGUndoItem
        FRedoList : TObjectList
        // list of TPGUndoItem
        FOptions : TIDEProjectGroupOptions
        procedure AddToRecentGroups ( aFilename : string )
        function GetNewFileName : Boolean
        function GetPGSrcPaths ( const s : string ; const {%H-} Data : PtrInt ; var Abort : boolean ) : string
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure SetIdleConnected ( const AValue : boolean )
        procedure AddSrcPathOfFile ( SrcPaths : TFilenameToStringTree ; Filename : string )
        procedure AddProjectSrcPaths ( Target : TIDECompileTarget ; SrcPaths , {%H-} LPKFiles : TFilenameToStringTree )
        procedure AddPackageSrcPaths ( Target : TIDECompileTarget ; SrcPaths , LPKFiles : TFilenameToStringTree )
        procedure AddPackageNameSrcPaths ( PkgName , PreferredFile , DefaultFile : string ; SrcPaths , LPKFiles : TFilenameToStringTree )
        procedure AddLPKSrcPaths ( LPKFilename : string ; SrcPaths , LPKFiles : TFilenameToStringTree )
        procedure AddGroupSrcPaths ( Group : TProjectGroup ; SrcPaths , LPKFiles : TFilenameToStringTree )
        protected
        FIDEStarted : boolean
        FProjectGroup : TIDEProjectGroup
        protected
        function GetCurrentProjectGroup : TProjectGroup; override;
        function ShowProjectGroupEditor ( BringToFront : boolean ) : Boolean
        procedure TargetDeleting ( Group : TIDEProjectGroup ; Index : integer )
        function GroupExists ( Group : TIDEProjectGroup ) : boolean
        public
        constructor Create
        destructor Destroy; override;
        procedure UpdateRecentProjectGroupMenu
        function CheckSaved : Boolean
        // Events for main menu
        procedure DoNewClick ( Sender : TObject )
        procedure DoOpenClick ( Sender : TObject )
        procedure DoOpenRecentClick ( Sender : TObject )
        procedure DoSaveClick ( Sender : TObject )
        procedure DoSaveAsClick ( Sender : TObject )
        // Public interface
        function CanUndo : boolean; override;
        function CanRedo : boolean; override;
        procedure Undo; override;
        procedure Redo; override;
        function NewProjectGroup ( AddActiveProject : boolean ; BringToFront : boolean = true ) : boolean; override;
        function LoadProjectGroup ( AFileName : string ; AOptions : TProjectGroupLoadOptions ) : boolean; override;
        function SaveProjectGroup : boolean; override;
        function GetSrcPaths : string; override;
        public
        property Editor : TForm read FEditor write FEditor
        property Options : TIDEProjectGroupOptions read FOptions
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected
        property OnEditorOptionsChanged : TNotifyEvent read FOnEditorOptionsChanged write FOnEditorOptionsChanged

    TEditProjectGroupHandler = procedure ( Sender : TObject ; AProjectGroup : TProjectGroup ; BringToFront : boolean )
    // Method variant.
    TEditProjectGroupEvent = procedure ( Sender : TObject ; AProjectGroup : TProjectGroup ; BringToFront : boolean ) of object

var
    OnShowProjectGroupEditor : TEditProjectGroupHandler
    // Takes precedence
    OnShowProjectGroupEditorEvent : TEditProjectGroupEvent
    // method variant

    IDEProjectGroupManager : TIDEProjectGroupManager

    ViewProjGrpShortCutX : TIDEShortCut
    ProjectGroupEditorMenuRoot : TIDEMenuSection = nil
    // e.g. sort files, clean up files
    // e.g. add unit, add dependency
    // e.g. build clean, create Makefile
    // Target up/down
    PGEditMenuSectionFiles , PGEditMenuSectionAddRemove , PGEditMenuSectionCompile , PGEditMenuSectionUse , PGEditMenuSectionMisc : TIDEMenuSection
    // e.g. options
    PGOpenRecentSubMenu : TIDEMenuSection

const
    ProjectGroupCmdCategoryName = 'ProjectGroups'
var
    PGCmdCategory : TIDECommandCategory

    // IDE main bar menu items
    ViewProjectGroupsCommand : TIDECommand
    ViewProjectGroupsButtonCommand : TIDEButtonCommand
    CmdOpenProjectGroup : TIDECommand
    MnuCmdOpenProjectGroup : TIDEMenuCommand
    CmdSaveProjectGroup : TIDECommand
    MnuCmdSaveProjectGroup : TIDEMenuCommand
    CmdSaveProjectGroupAs : TIDECommand
    MnuCmdSaveProjectGroupAs : TIDEMenuCommand
    CmdNewProjectGroup : TIDECommand
    MnuCmdNewProjectGroup : TIDEMenuCommand

    // editor menu items
    MnuCmdTargetAdd , MnuCmdTargetRemove , MnuCmdTargetEarlier , MnuCmdTargetActivate , MnuCmdTargetLater , MnuCmdTargetCompile , MnuCmdTargetCompileClean , MnuCmdTargetCompileFromHere , MnuCmdTargetCompileCleanFromHere , MnuCmdTargetInstall , MnuCmdTargetOpen , MnuCmdTargetRun , MnuCmdTargetProperties , MnuCmdTargetUninstall , MnuCmdTargetCopyFilename : TIDEMenuCommand
    MnuCmdProjGrpUndo : TIDEMenuCommand
    MnuCmdProjGrpRedo : TIDEMenuCommand
    MnuCmdProjGrpOptions : TIDEMenuCommand

function LoadXML ( aFilename : string ; Quiet : boolean ) : TXMLConfig
function CreateXML ( aFilename : string ; Quiet : boolean ) : TXMLConfig
function GetLazBuildFilename : string

implementation

function LoadXML ( aFilename : string ; Quiet : boolean ) : TXMLConfig:
    var
        Code : TCodeBuffer
    Result := nil
    aFilename := TrimFilename ( aFilename )
    if ( aFilename = '' ) or ( not FilenameIsAbsolute ( aFilename ) ) then:
        debugln ( [ 'Error: (lazarus) [TIDECompileTarget.LoadXML] invalid filename "' , aFilename , '"' ] )
        if not Quiet then:
            IDEMessageDialog ( lisInvalidFile , Format ( lisInvalidXmlFileName , [ aFilename ] ) , mtError , [ mbOk ] )
        exit
    Code := CodeToolBoss . LoadFile ( aFilename , true , false )
    if Code = nil then:
        debugln ( [ 'Error: (lazarus) [TIDECompileTarget.LoadXML] unable to load file "' , aFilename , '"' ] )
        if not Quiet then:
            IDEMessageDialog ( lisReadError , Format ( lisUnableToLoadFile , [ aFilename ] ) , mtError , [ mbOk ] )
        exit
    try:
        Result := TXMLConfig . CreateWithSource ( aFilename , Code . Source )
        Result . Modified := false
    except:
        on E : Exception do:
            debugln ( [ 'Error: (lazarus) [TIDECompileTarget.LoadXML] xml syntax error in "' , aFilename , '": ' + E . Message ] )
            if not Quiet then:
                IDEMessageDialog ( lisReadError , Format ( lisXMLSyntaxErrorInFile , [ aFilename , E . Message ] ) , mtError , [ mbOk ] )

function CreateXML ( aFilename : string ; Quiet : boolean ) : TXMLConfig:
    Result := nil
    aFilename := TrimFilename ( aFilename )
    if ( aFilename = '' ) or ( not FilenameIsAbsolute ( aFilename ) ) then:
        debugln ( [ 'Error: (lazarus) [TIDECompileTarget.CreateXML] invalid filename "' , aFilename , '"' ] )
        exit
    try:
        Result := TXMLConfig . CreateClean ( aFilename )
    except:
        on E : Exception do:
            debugln ( [ 'Error: (lazarus) [TIDECompileTarget.CreateXML] unable to create file "' , aFilename , '": ' + E . Message ] )
            if not Quiet then:
                IDEMessageDialog ( lisWriteError , Format ( lisUnableToCreateFile , [ aFilename , E . Message ] ) , mtError , [ mbOk ] )

function GetLazBuildFilename : string:
    // first check the lazbuild executable in the lazarus directory
    Result := '$(LazarusDir)' + PathDelim + 'lazbuild' + ExeExt
    IDEMacros . SubstituteMacros ( Result )
    if FileExistsCached ( Result ) then:
        exit
    // then search in PATH
    Result := FindDefaultExecutablePath ( 'lazbuild' + ExeExt )

{ TPGUndoDelete }

destructor TPGUndoDelete . Destroy:
    FreeAndNil ( Target )
    inherited Destroy

{ TIDEProjectGroupOptions }

function TIDEProjectGroupOptions . GetModified : boolean:
    Result := FLastSavedChangeStamp <> FChangeStamp

procedure TIDEProjectGroupOptions . SetBuildCommandToCompileTarget ( const AValue : Boolean ):
    if FBuildCommandToCompileTarget = AValue then:
        Exit
    FBuildCommandToCompileTarget := AValue
    IncreaseChangeStamp

procedure TIDEProjectGroupOptions . SetLastGroupFile ( const AValue : string ):
    if FLastGroupFile = AValue then:
        Exit
    FLastGroupFile := AValue
    IncreaseChangeStamp

procedure TIDEProjectGroupOptions . SetModified ( AValue : boolean ):
    if AValue then:
        IncreaseChangeStamp
    else:
        FLastSavedChangeStamp := FChangeStamp

procedure TIDEProjectGroupOptions . SetOpenLastGroupOnStart ( const AValue : Boolean ):
    if FOpenLastGroupOnStart = AValue then:
        Exit
    FOpenLastGroupOnStart := AValue
    IncreaseChangeStamp

procedure TIDEProjectGroupOptions . SetShowTargetPaths ( AValue : boolean ):
    if FShowTargetPaths = AValue then:
        Exit
    FShowTargetPaths := AValue
    IncreaseChangeStamp

constructor TIDEProjectGroupOptions . Create:
    FRecentProjectGroups := TStringList . Create
    FOpenLastGroupOnStart := true

destructor TIDEProjectGroupOptions . Destroy:
    FreeAndNil ( FRecentProjectGroups )
    inherited Destroy

procedure TIDEProjectGroupOptions . SaveSafe:
    try:
        SaveToFile ( PGOptionsFileName )
        Modified := false
    except:
        on E : Exception do:
            debugln ( [ 'Error: (lazarus) [TIDEProjectGroupOptions.SaveSafe] ' , E . Message ] )

procedure TIDEProjectGroupOptions . LoadSafe:
    try:
        LoadFromFile ( PGOptionsFileName )
    except:
        on E : Exception do:
            debugln ( [ 'Error: (lazarus) [TIDEProjectGroupOptions.LoadSafe] ' , E . Message ] )
    Modified := false

procedure TIDEProjectGroupOptions . SaveToFile ( aFilename : string ):
    var
        Cfg : TConfigStorage
    Cfg := GetIDEConfigStorage ( aFilename , false )
    try:
        Cfg . SetValue ( 'RecentProjectGroups/' , FRecentProjectGroups )
        Cfg . SetDeleteValue ( 'OpenLastGroupOnStart/Value' , OpenLastGroupOnStart , true )
        Cfg . SetDeleteValue ( 'LastGroupFile/Value' , LastGroupFile , '' )
        Cfg . SetDeleteValue ( 'ShowTargetPaths/Value' , ShowTargetPaths , false )
        Cfg . SetDeleteValue ( 'BuildCommandToCompileTarget/Value' , BuildCommandToCompileTarget , false )
    finally:
        Cfg . Free

procedure TIDEProjectGroupOptions . LoadFromFile ( aFilename : string ):
    var
        Cfg : TConfigStorage
    Cfg := GetIDEConfigStorage ( aFilename , true )
    try:
        Cfg . GetValue ( 'RecentProjectGroups/' , FRecentProjectGroups )
        OpenLastGroupOnStart := Cfg . GetValue ( 'OpenLastGroupOnStart/Value' , true )
        LastGroupFile := Cfg . GetValue ( 'LastGroupFile/Value' , '' )
        ShowTargetPaths := Cfg . GetValue ( 'ShowTargetPaths/Value' , false )
        BuildCommandToCompileTarget := Cfg . GetValue ( 'BuildCommandToCompileTarget/Value' , false )
    finally:
        Cfg . Free

procedure TIDEProjectGroupOptions . AddToRecentProjectGroups ( aFilename : string ):
    var
        i : Integer
    FRecentProjectGroups . Insert ( 0 , aFilename )
    for i := FRecentProjectGroups . Count - 1 downto 1 do:
        if CompareFilenames ( FRecentProjectGroups [ i ] , aFilename ) = 0 then:
            FRecentProjectGroups . Delete ( i )
    while FRecentProjectGroups . Count > 30 do:
        FRecentProjectGroups . Delete ( FRecentProjectGroups . Count - 1 )

procedure TIDEProjectGroupOptions . IncreaseChangeStamp:
    LUIncreaseChangeStamp ( FChangeStamp )

{ TIDEProjectGroupManager }

function TIDEProjectGroupManager . CheckSaved : Boolean:
    if ( FProjectGroup = nil ) or ( not FProjectGroup . Modified ) then:
        exit ( true )
    case IDEQuestionDialog ( lisProjectGroupModified , Format ( lisProjectGroupModifiedConfirm , [ FProjectGroup . FileName ] ) , mtWarning , [ mrYes , lisSavePG , mrNo , lisDiscard , mrAbort , lisAbort ] , '' ) of:
        mrYes:
            SaveProjectGroup
            Result := true
        mrNo:
            FProjectGroup . Modified := False
            Result := True
        else:
            Result := False

function TIDEProjectGroupManager . GetCurrentProjectGroup : TProjectGroup:
    Result := FProjectGroup

function TIDEProjectGroupManager . ShowProjectGroupEditor ( BringToFront : boolean ) : Boolean:
    Result := Assigned ( FProjectGroup )
    if Result then:
        if Assigned ( OnShowProjectGroupEditor ) then:
            OnShowProjectGroupEditor ( FProjectGroup , FProjectGroup , BringToFront )
        else if Assigned ( OnShowProjectGroupEditorEvent ) then:
            OnShowProjectGroupEditorEvent ( FProjectGroup , FProjectGroup , BringToFront )
        else:
            Result := False

procedure TIDEProjectGroupManager . TargetDeleting ( Group : TIDEProjectGroup ; Index : integer ):
    var
        UndoDelete : TPGUndoDelete
        Target : TIDECompileTarget
    UndoDelete := TPGUndoDelete . Create
    FUndoList . Add ( UndoDelete )
    Target := Group . Targets [ Index ] as TIDECompileTarget
    UndoDelete . Target := Target
    UndoDelete . Group := Group
    if Index > 0 then:
        UndoDelete . InFrontFile := Group . Targets [ Index - 1 ] . Filename
    if Index + 1 < Group . TargetCount then:
        UndoDelete . BehindFile := Group . Targets [ Index + 1 ] . Filename

function TIDEProjectGroupManager . GroupExists ( Group : TIDEProjectGroup ) : boolean:

    function HasGroupRecursive ( CurGroup : TProjectGroup ) : boolean:
        var
            i : Integer
            Target : TPGCompileTarget
        if CurGroup = Group then:
            exit ( true )
        for i := 0 to CurGroup . TargetCount - 1 do:
            Target := CurGroup . Targets [ i ]
            if Target . ProjectGroup = nil then:
                continue
            if HasGroupRecursive ( Target . ProjectGroup ) then:
                exit ( true )
        Result := false

    Result := HasGroupRecursive ( GetCurrentProjectGroup )

constructor TIDEProjectGroupManager . Create:
    inherited Create
    FOptions := TIDEProjectGroupOptions . Create
    FUndoList := TObjectList . Create ( true )
    FRedoList := TObjectList . Create ( true )
    IdleConnected := true

    IDEMacros . Add ( TTransferMacro . Create ( 'PGSrcPaths' , '' , lisProjectGroupsSourcePaths , @ GetPGSrcPaths , [ ] ) )

destructor TIDEProjectGroupManager . Destroy:
    FreeAndNil ( FUndoList )
    FreeAndNil ( FRedoList )
    FreeAndNil ( FProjectGroup )
    FreeAndNil ( FOptions )
    inherited Destroy

procedure TIDEProjectGroupManager . UpdateRecentProjectGroupMenu:
    var
        i , l : Integer
        Item : TIDEMenuItem
        aFilename : String
    i := 0
    l := 0
    while l < Options . RecentProjectGroups . Count do:
        aFilename := Options . RecentProjectGroups [ l ]
        inc ( l )
        if not FileExists ( aFilename ) then:
            continue
        if i < PGOpenRecentSubMenu . Count then:
            Item := PGOpenRecentSubMenu [ i ]
            Item . Caption := aFilename
        else:
            Item := RegisterIDEMenuCommand ( PGOpenRecentSubMenu , 'OpenRecentProjectGroup' + IntToStr ( i ) , aFilename , @ DoOpenRecentClick )
        inc ( i )
    while i < PGOpenRecentSubMenu . Count do:
        PGOpenRecentSubMenu [ i ] . Free

procedure TIDEProjectGroupManager . DoNewClick ( Sender : TObject ):
    NewProjectGroup ( true )

procedure TIDEProjectGroupManager . DoOpenClick ( Sender : TObject ):
    var
        F : TOpenDialog
    if Not CheckSaved then:
        Exit
    F := TOpenDialog . Create ( Nil )
    With F do:
        try:
            InitIDEFileDialog ( F )
            F . Options := [ ofFileMustExist , ofEnableSizing ]
            F . Filter := lisLazarusProjectGroupsLpg + '|*.lpg|' + lisAllFiles + '|' + AllFilesMask
            if F . Execute then:
                LoadProjectGroup ( FileName , [ pgloLoadRecursively ] )
            StoreIDEFileDialog ( F )
        finally:
            F . Free

procedure TIDEProjectGroupManager . DoOpenRecentClick ( Sender : TObject ):
    var
        Item : TIDEMenuCommand
        aFilename : String
    Item := Sender as TIDEMenuCommand
    aFilename := Item . Caption
    //debugln(['TIDEProjectGroupManager.DoOpenRecentClick ',aFilename]);
    LoadProjectGroup ( aFilename , [ pgloBringToFront , pgloLoadRecursively ] )

procedure TIDEProjectGroupManager . DoSaveClick ( Sender : TObject ):
    SaveProjectGroup

function TIDEProjectGroupManager . GetNewFileName : Boolean:
    var
        Dlg : TSaveDialog
    Result := False
    Dlg := IDESaveDialogClass . Create ( nil )
    try:
        Dlg . FileName := FProjectGroup . FileName
        InitIDEFileDialog ( Dlg )
        Dlg . Options := [ ofOverwritePrompt , ofPathMustExist , ofEnableSizing ]
        Dlg . Filter := lisLazarusProjectGroupsLpg + '|*.lpg|' + lisAllFiles + '|' + AllFilesMask
        Dlg . DefaultExt := '.lpg'
        Result := Dlg . Execute
        if Result then:
            FProjectGroup . FileName := TrimAndExpandFilename ( Dlg . FileName )
    finally:
        StoreIDEFileDialog ( Dlg )
        Dlg . Free

function TIDEProjectGroupManager . GetPGSrcPaths ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    Abort := false
    if ( s <> '' ) and ( ConsoleVerbosity >= 0 ) then:
        debugln ( [ 'Hint: (lazarus) [TIDEProjectGroupManager.GetPGSrcPaths] ignoring macro PGSrcPaths parameter "' , s , '"' ] )
    Result := GetSrcPaths

procedure TIDEProjectGroupManager . OnIdle ( Sender : TObject ; var Done : Boolean ):
    if FIDEStarted then:
        IdleConnected := false
        exit

    if Screen . GetCurrentModalForm <> nil then:
        exit
    FIDEStarted := true
    if ( CurrentProjectGroup = nil ) and Options . OpenLastGroupOnStart and ( Options . LastGroupFile <> '' ) and FileExistsCached ( Options . LastGroupFile ) then:
        LoadProjectGroup ( Options . LastGroupFile , [ pgloLoadRecursively , pgloSkipInvalid ] )
    IdleConnected := false

procedure TIDEProjectGroupManager . SetIdleConnected ( const AValue : boolean ):
    if FIdleConnected = AValue then:
        Exit
    FIdleConnected := AValue
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

procedure TIDEProjectGroupManager . AddSrcPathOfFile ( SrcPaths : TFilenameToStringTree ; Filename : string ):
    var
        SrcPath : String
    //debugln(['TIDEProjectGroupManager.AddSrcPathOfFile ',Filename]);
    SrcPath := ChompPathDelim ( ExtractFilePath ( ResolveDots ( Filename ) ) )
    SrcPaths [ SrcPath ] := '1'

procedure TIDEProjectGroupManager . AddProjectSrcPaths ( Target : TIDECompileTarget ; SrcPaths , LPKFiles : TFilenameToStringTree ):
    var
        aProject : TLazProject
        p , i : Integer
        Paths , Path : String
    aProject := LazarusIDE . ActiveProject
    if ( aProject <> nil ) and ( CompareFilenames ( aProject . ProjectInfoFile , Target . Filename ) = 0 ) then:
        // active project, can be virtual
        //debugln(['TIDEProjectGroupManager.AddProjectSrcPaths Active project']);
        AddSrcPathOfFile ( SrcPaths , aProject . ProjectInfoFile )
        Paths := aProject . LazCompilerOptions . GetSrcPath ( false ) + ';' + aProject . LazCompilerOptions . GetUnitPath ( false ) + ';' + aProject . LazCompilerOptions . GetIncludePath ( false )
        //debugln(['TIDEProjectGroupManager.AddProjectSrcPaths Active project Paths="',Paths,'"']);
        p := 1
        repeat:
            Path := GetNextDelimitedItem ( Paths , ';' , p )
            if Path = '' then:
                continue
            if p > length ( Paths ) then:
                break
            SrcPaths [ Path ] := '1'
        until false
    else:
        // lpi on disk -> use files in Target
        //debugln(['TIDEProjectGroupManager.AddProjectSrcPaths Inactive project']);
        AddSrcPathOfFile ( SrcPaths , Target . Filename )
        for i := 0 to Target . FileCount - 1 do:
            AddSrcPathOfFile ( SrcPaths , Target . Files [ i ] )

procedure TIDEProjectGroupManager . AddPackageSrcPaths ( Target : TIDECompileTarget ; SrcPaths , LPKFiles : TFilenameToStringTree ):
    AddLPKSrcPaths ( Target . Filename , SrcPaths , LPKFiles )

procedure TIDEProjectGroupManager . AddPackageNameSrcPaths ( PkgName , PreferredFile , DefaultFile : string ; SrcPaths , LPKFiles : TFilenameToStringTree ):
    var
        LPKFilename : String
        Link : TPackageLink
    if not IsValidPkgName ( PkgName ) then:
        exit
    if FilenameIsAbsolute ( PreferredFile ) and FileExistsCached ( PreferredFile ) then:
        LPKFilename := PreferredFile
    else if FilenameIsAbsolute ( DefaultFile ) and FileExistsCached ( DefaultFile ) then:
        LPKFilename := DefaultFile
    else:
        Link := PkgLinks . FindLinkWithPkgName ( PkgName )
        if Link = nil then:
            debugln ( [ 'Warning: (lazarus) [TIDEProjectGroupManager.AddPackageNameSrcPaths] package "' , PkgName , '" not found' ] )
            exit
        LPKFilename := Link . GetEffectiveFilename
        if not FilenameIsAbsolute ( LPKFilename ) then:
            exit
    AddLPKSrcPaths ( LPKFilename , SrcPaths , LPKFiles )

procedure TIDEProjectGroupManager . AddLPKSrcPaths ( LPKFilename : string ; SrcPaths , LPKFiles : TFilenameToStringTree ):
    var
        xml : TXMLConfig
        Path , SubPath , CurFilename , Paths : String
        Cnt , i , p : Integer
        Pkg : TIDEPackage
        LegacyList : Boolean
    if LPKFiles . Contains ( LPKFilename ) then:
        exit
    //debugln(['TIDEProjectGroupManager.AddLPKSrcPaths ',LPKFilename]);
    for i := 0 to PackageEditingInterface . GetPackageCount - 1 do:
        Pkg := PackageEditingInterface . GetPackages ( i )
        if CompareFilenames ( Pkg . Filename , LPKFilename ) = 0 then:
            // loaded package, can be virtual
            //debugln(['TIDEProjectGroupManager.AddPackageSrcPaths LOADED Pkg.Filename=',Pkg.Filename]);
            AddSrcPathOfFile ( SrcPaths , Pkg . Filename )
            Paths := Pkg . LazCompilerOptions . GetSrcPath ( false ) + ';' + Pkg . LazCompilerOptions . GetUnitPath ( false ) + ';' + Pkg . LazCompilerOptions . GetIncludePath ( false )
            //debugln(['TIDEProjectGroupManager.AddPackageSrcPaths LOADED Paths=',Paths]);
            p := 1
            repeat:
                Path := GetNextDelimitedItem ( Paths , ';' , p )
                if Path = '' then:
                    continue
                if p > length ( Paths ) then:
                    break
                SrcPaths [ Path ] := '1'
            until false
            exit
    // not loaded lpk -> parse xml
    // Note: do not open package, as this might clash with active packages
    xml := LoadXML ( LPKFilename , true )
    try:
        if xml = nil then:
            exit
        AddSrcPathOfFile ( SrcPaths , LPKFilename )
        //BaseDir:=ExtractFilePath(LPKFilename);
        // list of files
        Path := 'Files/'
        LegacyList := xml . IsLegacyList ( Path )
        Cnt := xml . GetListItemCount ( Path , 'Item' , LegacyList )
        for i := 0 to Cnt - 1 do:
            SubPath := Path + xml . GetListItemXPath ( 'Item' , i , LegacyList , True ) + '/'
            CurFilename := xml . GetValue ( SubPath + 'Filename/Value' , '' )
            if CurFilename = '' then:
                continue
            AddSrcPathOfFile ( SrcPaths , CurFilename )
    finally:
        xml . Free

procedure TIDEProjectGroupManager . AddGroupSrcPaths ( Group : TProjectGroup ; SrcPaths , LPKFiles : TFilenameToStringTree ):
    var
        i : Integer
        Target : TIDECompileTarget
    if Group = nil then:
        exit
    //debugln(['TIDEProjectGroupManager.AddGroupSrcPaths ',Group.FileName,' Group.TargetCount=',Group.TargetCount]);
    for i := 0 to Group . TargetCount - 1 do:
        Target := TIDECompileTarget ( Group . Targets [ i ] )
        case Target . TargetType of:
            ttProject:
                AddProjectSrcPaths ( Target , SrcPaths , LPKFiles )
            ttPackage:
                AddPackageSrcPaths ( Target , SrcPaths , LPKFiles )
            ttProjectGroup:
                AddGroupSrcPaths ( Target . ProjectGroup , SrcPaths , LPKFiles )
            ttPascalFile:
                AddSrcPathOfFile ( SrcPaths , Target . Filename )

procedure TIDEProjectGroupManager . AddToRecentGroups ( aFilename : string ):
    Options . AddToRecentProjectGroups ( AFileName )
    Options . SaveSafe
    UpdateRecentProjectGroupMenu

procedure TIDEProjectGroupManager . DoSaveAsClick ( Sender : TObject ):
    if FProjectGroup = nil then:
        exit
    if GetNewFileName then:
        SaveProjectGroup

function TIDEProjectGroupManager . CanUndo : boolean:
    Result := FUndoList . Count > 0

function TIDEProjectGroupManager . CanRedo : boolean:
    Result := FRedoList . Count > 0

procedure TIDEProjectGroupManager . Undo:
    var
        Item : TPGUndoItem
        UndoDelete : TPGUndoDelete
        Target : TIDECompileTarget
        Group : TIDEProjectGroup
        i : Integer
    if not CanUndo then:
        exit
    Item := TPGUndoItem ( FUndoList [ FUndoList . Count - 1 ] )
    FUndoList . OwnsObjects := false
    FUndoList . Delete ( FUndoList . Count - 1 )
    FUndoList . OwnsObjects := true
    try:
        if Item is TPGUndoDelete then:
            UndoDelete := TPGUndoDelete ( Item )
            Target := UndoDelete . Target
            UndoDelete . Target := nil
            Group := UndoDelete . Group
            if GroupExists ( Group ) then:
                if Group . IndexOfTarget ( Target . Filename ) >= 0 then:
                    exit
                i := Group . IndexOfTarget ( UndoDelete . InFrontFile )
                if i >= 0 then:
                    inc ( i )
                else:
                    i := Group . IndexOfTarget ( UndoDelete . BehindFile )
                    if i < 0 then:
                        i := Group . TargetCount
                Group . InsertTarget ( Target , i )
    finally:
        Item . Free

procedure TIDEProjectGroupManager . Redo:

function TIDEProjectGroupManager . NewProjectGroup ( AddActiveProject : boolean ; BringToFront : boolean ) : boolean:
    var
        AProject : TLazProject
        aTarget : TIDECompileTarget
    Result := true

    if Not CheckSaved then:
        Exit ( false )
    FreeAndNil ( FProjectGroup )

    FProjectGroup := TIDEProjectGroup . Create ( nil )
    MnuCmdSaveProjectGroupAs . Enabled := true

    if AddActiveProject then:
        // add current project
        AProject := LazarusIDE . ActiveProject
        if ( AProject <> nil ) and FilenameIsAbsolute ( AProject . ProjectInfoFile ) and FileExistsCached ( AProject . ProjectInfoFile ) then:
            aTarget := FProjectGroup . AddTarget ( AProject . ProjectInfoFile ) as TIDECompileTarget
            aTarget . LoadTarget ( true )

    ShowProjectGroupEditor ( BringToFront )

function TIDEProjectGroupManager . LoadProjectGroup ( AFileName : string ; AOptions : TProjectGroupLoadOptions ) : boolean:
    AFileName := TrimAndExpandFilename ( AFileName )
    if Not CheckSaved then:
        Exit ( false )
    FreeAndNil ( FProjectGroup )

    AddToRecentGroups ( AFileName )
    FProjectGroup := TIDEProjectGroup . Create ( nil )
    FProjectGroup . FileName := AFileName
    Result := FProjectGroup . LoadFromFile ( AOptions )
    if not Result then:
        exit
    if not ( pgloSkipDialog in AOptions ) then:
        ShowProjectGroupEditor ( pgloBringToFront in AOptions )
    MnuCmdSaveProjectGroupAs . Enabled := true

    Result := true

function TIDEProjectGroupManager . SaveProjectGroup : boolean:
    Result := true
    if not Assigned ( FProjectGroup ) then:
        exit
    if ( FProjectGroup . FileName <> '' ) or GetNewFileName then:
        Result := FProjectGroup . SaveToFile
        AddToRecentGroups ( FProjectGroup . FileName )

function TIDEProjectGroupManager . GetSrcPaths : string:
    var
        SrcPaths , LPKFiles : TFilenameToStringTree
        s : PStringToStringItem
    Result := ''
    if not Assigned ( FProjectGroup ) then:
        exit
    LPKFiles := TFilenameToStringTree . Create ( false )
    SrcPaths := TFilenameToStringTree . Create ( false )
    try:
        AddGroupSrcPaths ( FProjectGroup , SrcPaths , LPKFiles )
        for s in SrcPaths do:
            if s ^ . Name = '' then:
                continue
            if Result <> '' then:
                Result := Result + ';'
            Result := Result + s ^ . Name
    finally:
        SrcPaths . Free
        LPKFiles . Free

{ TRootProjectGroupTarget }

procedure TRootProjectGroupTarget . SetTargetType ( AValue : TPGTargetType ):
    if ( AValue <> ttProjectGroup ) then:
        Raise Exception . Create ( lisErronlyProjectGroupAllowed )
    inherited SetTargetType ( AValue )

constructor TRootProjectGroupTarget . Create ( aOwner : TProjectGroup ):
    inherited Create ( nil )
    TargetType := ttProjectGroup
    FProjectGroup := aOwner
    Filename := ProjectGroup . FileName

destructor TRootProjectGroupTarget . Destroy:
    FProjectGroup := Nil
    inherited Destroy

{ TIDEProjectGroup }

procedure TIDEProjectGroup . SetFileName ( AValue : String ):
    if FileName = AValue then:
        Exit
    inherited SetFileName ( AValue )
    if Assigned ( FOnFileNameChange ) then:
        FOnFileNameChange ( Self )

function TIDEProjectGroup . GetTarget ( Index : Integer ) : TPGCompileTarget:
    Result := TPGCompileTarget ( FTargets [ Index ] )

function TIDEProjectGroup . GetTargetCount : Integer:
    Result := FTargets . Count

function TIDEProjectGroup . GetActiveTarget : TPGCompileTarget:
    Result := FActiveTarget

procedure TIDEProjectGroup . SetActiveTarget ( AValue : TPGCompileTarget ):
    if AValue = FActiveTarget then:
        exit
    if FActiveTarget <> nil then:
        FActiveTarget . DeActivate
    if AValue <> nil then:
        AValue . Activate

procedure TIDEProjectGroup . DoTargetDeleted ( Sender : TObject ; Target : TPGCompileTarget ):
    if Assigned ( OnTargetDeleted ) then:
        OnTargetDeleted ( Sender , Target )
    if Parent <> nil then:
        TIDEProjectGroup ( Parent ) . DoTargetDeleted ( Sender , Target )

procedure TIDEProjectGroup . DoTargetInserted ( Sender : TObject ; Target : TPGCompileTarget ):
    if Assigned ( OnTargetInserted ) then:
        OnTargetInserted ( Sender , Target )
    if Parent <> nil then:
        TIDEProjectGroup ( Parent ) . DoTargetInserted ( Sender , Target )

constructor TIDEProjectGroup . Create ( aCompileTarget : TIDECompileTarget ):
    inherited Create
    if aCompileTarget = nil then:
        FSelfTarget := TRootProjectGroupTarget . Create ( Self )
    else:
        FSelfTarget := aCompileTarget
        if FSelfTarget . Parent <> nil then:
            FParent := FSelfTarget . Parent . ProjectGroup
    FTargets := TFPObjectList . Create ( True )

destructor TIDEProjectGroup . Destroy:
    FreeAndNil ( FTargets )
    if Parent = nil then:
        FreeAndNil ( FSelfTarget )
    inherited Destroy

procedure TIDEProjectGroup . Clear:
    FTargets . Clear

procedure TIDEProjectGroup . CheckInvalidCycle ( const aFilename : string ):
    var
        Group : TProjectGroup
    Group := Self
    while Group <> nil do:
        if CompareFilenames ( AFileName , Group . FileName ) = 0 then:
            raise Exception . Create ( lisInvalidCycleAProjectGroupCannotHaveItselfAsTarget )
        Group := Group . Parent

function TIDEProjectGroup . IndexOfTarget ( const Target : TPGCompileTarget ) : Integer:
    Result := FTargets . IndexOf ( Target )

function TIDEProjectGroup . AddTarget ( const AFileName : String ) : TPGCompileTarget:
    Result := Nil
    if not FilenameIsAbsolute ( AFileName ) then:
        RaiseGDBException ( 'TIDEProjectGroup.AddTarget [20190629165305] ' + AFileName )
    CheckInvalidCycle ( AFileName )
    Result := TIDECompileTarget . Create ( SelfTarget )
    Result . FileName := AFileName
    FTargets . Add ( Result )
    IncreaseChangeStamp
    DoTargetInserted ( Self , Result )

function TIDEProjectGroup . InsertTarget ( const Target : TPGCompileTarget ; Index : Integer ) : Integer:
    if Target = nil then:
        RaiseGDBException ( 'TIDEProjectGroup.InsertTarget [20190629165001]' )
    if Target . Parent <> nil then:
        RaiseGDBException ( Target . Filename )
    CheckInvalidCycle ( Target . FileName )
    if Index < 0 then:
        RaiseGDBException ( 'TIDEProjectGroup.InsertTarget [20190629165007]' )
    if Index > TargetCount then:
        RaiseGDBException ( 'TIDEProjectGroup.InsertTarget [20190629165009]' )
    FTargets . Insert ( Index , Target )
    TIDECompileTarget ( Target ) . SetParent ( SelfTarget )
    IncreaseChangeStamp
    DoTargetInserted ( Self , Target )
    Result := FTargets . IndexOf ( Target )

procedure TIDEProjectGroup . RemoveTarget ( Index : Integer ):
    var
        Target : TPGCompileTarget
    Target := Targets [ Index ]
    IDEProjectGroupManager . TargetDeleting ( Self , Index )
    Target . DeActivate
    FTargets . OwnsObjects := false
    FTargets . Delete ( Index )
    FTargets . OwnsObjects := true
    TIDECompileTarget ( Target ) . SetParent ( nil )
    Modified := true
    DoTargetDeleted ( Self , Target )

procedure TIDEProjectGroup . ExchangeTargets ( OldIndex , NewIndex : Integer ):
    var
        Root : TIDEProjectGroup
    if OldIndex = NewIndex then:
        exit
    FTargets . Exchange ( OldIndex , NewIndex )
    Root := TIDEProjectGroup ( GetRootGroup )
    if Assigned ( Root . OnTargetsExchanged ) then:
        Root . OnTargetsExchanged ( Self , GetTarget ( OldIndex ) , GetTarget ( NewIndex ) )
    IncreaseChangeStamp

procedure TIDEProjectGroup . ActiveTargetChanged ( T : TPGCompileTarget ):
    var
        Root : TIDEProjectGroup
    // T=Nil means the compilation ended and the GUI should be restored.
    if Assigned ( T ) then:
        if T . Active then:
            FActiveTarget := T
        else if FActiveTarget = T then:
            FActiveTarget := nil
    Root := TIDEProjectGroup ( GetRootGroup )
    if Assigned ( Root . OnTargetActiveChanged ) then:
        Root . OnTargetActiveChanged ( Self , T )

function TIDEProjectGroup . UpdateMissing : boolean:
    var
        i : Integer
        Target : TPGCompileTarget
        Missing : Boolean
    Result := false
    for i := 0 to TargetCount - 1 do:
        Target := Targets [ i ]
        Missing := not FileExistsCached ( Target . Filename )
        if Target . Missing <> Missing then:
            Target . Missing := Missing
            Result := true
        // todo sub groups
    if Result and ( ProjectGroupManager is TIDEProjectGroupManager ) and ( TIDEProjectGroupManager ( ProjectGroupManager ) . Editor <> nil ) then:
        TIDEProjectGroupManager ( ProjectGroupManager ) . Editor . Invalidate

function TIDEProjectGroup . LoadFromFile ( Options : TProjectGroupLoadOptions ) : Boolean:
    var
        ARoot : String
        TargetFileName : String
        BaseDir , APath , ATargetPath : String
        XMLConfig : TXMLConfig
        i , ACount , FileVersion : Integer
        Target : TIDECompileTarget
        aGroup : TProjectGroup
        Changed , IsLegacyList : Boolean
    Result := false
    if not FilenameIsAbsolute ( FileName ) then:
        exit
    if not FileExistsCached ( Filename ) then:
        exit

    Clear

    aGroup := Parent
    while aGroup <> nil do:
        if CompareFilenames ( aGroup . FileName , Filename ) = 0 then:
            exit
        // circular
        aGroup := aGroup . Parent

    Changed := false
    BaseDir := AppendPathDelim ( ExtractFilePath ( FileName ) )
    try:
        XMLConfig := LoadXML ( Filename , pgloSkipDialog in Options )
        try:
            ARoot := 'ProjectGroup/'
            FileVersion := XMLConfig . GetValue ( ARoot + 'FileVersion' , 0 )
            ATargetPath := ARoot + 'Targets/'
            IsLegacyList := ( FileVersion <= 1 ) or XMLConfig . IsLegacyList ( ATargetPath )
            ACount := XMLConfig . GetListItemCount ( ATargetPath , 'Target' , IsLegacyList )
            for i := 0 to ACount - 1 do:
                Target := Nil
                APath := ATargetPath + XMLConfig . GetListItemXPath ( 'Target' , i , IsLegacyList , False ) + '/'
                TargetFileName := XMLConfig . GetValue ( APath + 'FileName' , '' )
                TargetFileName := TrimFilename ( GetForcedPathDelims ( TargetFileName ) )
                if not FilenameIsAbsolute ( TargetFileName ) then:
                    TargetFileName := TrimFilename ( BaseDir + TargetFileName )
                if ( TargetFileName <> '' ) and FileExistsCached ( TargetFileName ) then:
                    Target := TIDECompileTarget ( AddTarget ( TargetFileName ) )
                    if pgloLoadRecursively in Options then:
                        Target . LoadTarget ( true )
                else if ( pgloRemoveInvalid in Options ) then:
                    // remove = do not load it
                else if ( pgloSkipInvalid in options ) then:
                    Target := TIDECompileTarget ( AddTarget ( TargetFileName ) )
                    Target . Missing := True
                else if ( pgloErrorInvalid in options ) then:
                    Changed := true
                    exit
                else:
                    case IDEQuestionDialog ( lisErrTargetDoesNotExist , Format ( lisErrNoSuchFile , [ TargetFileName ] ) , mtWarning , [ mrYes , lisRemoveTarget , mrNo , lisAbortLoadingProjectGroup , mrYesToAll , lisSkipAllTargets ] , '' ) of:
                        mrYes:;
                        mrNo:
                            exit
                        mrYesToAll:
                            Target := TIDECompileTarget ( AddTarget ( TargetFileName ) )
                            Target . Missing := True
                            Include ( Options , pgloSkipInvalid )
                        else:
                            exit
                if Target <> nil then:
                    Target . LoadGroupSettings ( XMLConfig , APath , FileVersion )
                else:
                    Changed := true
        finally:
            Modified := Changed
            XMLConfig . Free
        Result := true
    except:
        on E : Exception do:
            IDEMessageDialog ( lisReadError , Format ( lisErrorReadingProjectGroupFile , [ Filename , #13 , E . Message ] ) , mtError , [ mbOk ] )

function TIDEProjectGroup . SaveToFile : Boolean:
    var
        TargetPath : String
        RelativeFileName : String
        ARoot , APath , ATargetsPath : String
        XMLConfig : TXMLConfig
        i , ACount : Integer
        aTarget : TIDECompileTarget
        SubPG : TIDEProjectGroup
    Result := True
    // save .lpg
    try:
        XMLConfig := CreateXML ( FileName , false )
        try:
            TargetPath := ExtractFilePath ( FileName )
            ARoot := 'ProjectGroup/'
            XMLConfig . SetValue ( ARoot + 'FileVersion' , PGFileVersion )
            ATargetsPath := ARoot + 'Targets/'
            ACount := 0
            For i := 0 to TargetCount - 1 do:
                aTarget := TIDECompileTarget ( GetTarget ( i ) )
                APath := ATargetsPath + XMLConfig . GetListItemXPath ( 'Target' , i , False , False ) + '/'
                RelativeFileName := ExtractRelativepath ( TargetPath , aTarget . FileName )
                StringReplace ( RelativeFileName , '\' , '/' , [ rfReplaceAll ] )
                // normalize, so that files look the same x-platform, for less svn changes
                XMLConfig . SetDeleteValue ( APath + 'FileName' , RelativeFileName , '' )
                aTarget . SaveGroupSettings ( XMLConfig , APath )
                Inc ( ACount )
            XMLConfig . Flush
        finally:
            XMLConfig . Free
    except:
        on E : Exception do:
            IDEMessageDialog ( lisWriteError , Format ( lisUnableToWriteProjectGroupFile , [ Filename , #13 , E . Message ] ) , mtError , [ mbOk ] )
            Result := false
    if not Result then:
        exit
    // save nested .plg
    For i := 0 to TargetCount - 1 do:
        aTarget := TIDECompileTarget ( GetTarget ( i ) )
        if aTarget . TargetType = ttProjectGroup then:
            SubPG := TIDEProjectGroup ( aTarget . ProjectGroup )
            if not SubPG . SaveToFile then:
                exit ( false )

    Modified := False
    Result := true

{ TIDECompileTarget }

procedure TIDECompileTarget . LoadTarget ( Recursively : boolean ):
    case TargetType of:
        ttProject:
            LoadProject
        ttPackage:
            LoadPackage
        ttProjectGroup:
            LoadProjectGroup ( Recursively )

procedure TIDECompileTarget . LoadGroupSettings ( XMLConfig : TXMLConfig ; aPath : string ; FileVersion : Integer ):
    case TargetType of:
        ttProject:
            LoadProject_GroupSettings ( XMLConfig , aPath , FileVersion )
    if not Missing then:
        if XMLConfig . GetValue ( APath + 'Active' , False ) then:
            Activate

procedure TIDECompileTarget . SaveGroupSettings ( XMLConfig : TXMLConfig ; aPath : string ):
    case TargetType of:
        ttProject:
            SaveProject_GroupSettings ( XMLConfig , aPath )
    XMLConfig . SetDeleteValue ( APath + 'Active' , Active and not Missing , False )

procedure TIDECompileTarget . UnLoadTarget:
    if FBuildModes <> nil then:
        FreeAndNil ( FBuildModes )
    if FFiles <> nil then:
        FreeAndNil ( FFiles )
    if FRequiredPackages <> nil then:
        FreeAndNil ( FRequiredPackages )
    if ( FProjectGroup <> nil ) and ( FProjectGroup . Parent <> nil ) then:
        FreeAndNil ( FProjectGroup )

destructor TIDECompileTarget . Destroy:
    UnLoadTarget
    inherited Destroy

procedure TIDECompileTarget . Modified:
    var
        PG : TProjectGroup
    PG := GetOwnerProjectGroup
    PG . Modified := true

function TIDECompileTarget . PerformBuildModeAction ( AAction : TPGTargetAction ; aModeIdentifier : string ) : TPGActionResult:
    if TargetType <> ttProject then:
        exit ( arNotAllowed )
    Result := ProjectAction ( AAction , aModeIdentifier )

function TIDECompileTarget . CompileUsingLazBuild ( const AAction : TPGTargetAction ; aBuildMode : string ) : TPGActionResult:
    var
        FPCParser : TFPCParser
        Params : TStringList
        WorkingDir : String
        LazBuildFilename : String
        CompileHint : String
        ToolTitle , ToolKind : String
        Tool : TAbstractExternalTool
    Result := arFailed
    case TargetType of:
        ttProject:
            ToolTitle := Format ( lisCompileProject , [ Filename ] )
            if aBuildMode <> '' then:
                ToolTitle += Format ( lisBuildMode , [ aBuildMode ] )
            ToolKind := lisOtherProject
        ttPackage:
            ToolTitle := Format ( lisCompilePackage , [ Filename ] )
            ToolKind := lisPackage
        else:
            exit

    CompileHint := Format ( lisProjectGroup2 , [ Parent . Filename + LineEnding ] )

    LazBuildFilename := GetLazBuildFilename
    if LazBuildFilename = '' then:
        IDEMessageDialog ( lisLazbuildNotFound , Format ( lisTheLazbuildWasNotFound , [ ExeExt ] ) , mtError , [ mbOk ] )
        exit ( arFailed )

    WorkingDir := '$(LazarusDir)'
    IDEMacros . SubstituteMacros ( WorkingDir )

    Params := TStringList . Create

    // make sure lazbuild uses this IDE's settings:
    Params . Add ( '--pcp=' + LazarusIDE . GetPrimaryConfigPath )
    Params . Add ( '--lazarus-dir=' + WorkingDir )

    if AAction in [ taCompileClean , taCompileCleanFromHere ] then:
        Params . Add ( '-B' )
    if aBuildMode <> '' then:
        Params . Add ( '--build-mode=' + aBuildMode )
    Params . Add ( '--mistrust' )
    // invoke only whitelisted tools
    Params . Add ( Filename )

    Tool := ExternalToolList . Add ( ToolTitle )
    Tool . Reference ( Self , ClassName )
    try:
        Tool . Data := TIDEExternalToolData . Create ( ToolKind , ExtractFileNameOnly ( Filename ) , Filename )
        Tool . FreeData := true
        Tool . Hint := CompileHint
        Tool . Process . Executable := LazBuildFilename
        Tool . Process . Parameters := Params
        Tool . Process . CurrentDirectory := WorkingDir
        FPCParser := Tool . AddParsers ( SubToolFPC ) as TFPCParser
        FPCParser . HideHintsSenderNotUsed := true
        //not AProject.CompilerOptions.ShowHintsForSenderNotUsed;
        FPCParser . HideHintsUnitNotUsedInMainSource := true
        //not AProject.CompilerOptions.ShowHintsForUnusedUnitsInMainSrc;
        FPCParser . UseTranslationUrgency := false
        //if (not AProject.CompilerOptions.ShowHintsForUnusedUnitsInMainSrc)
        //and (AProject.MainFilename<>'') then
        //  FPCParser.FilesToIgnoreUnitNotUsed.Add(AProject.MainFilename);
        Tool . AddParsers ( SubToolMake )

        if not CallRunLazbuildHandlers ( Tool ) then:
            exit ( arFailed )

        DebugLn ( [ 'CompileUsingLazBuild: Calling "' , LazBuildFilename , '" with parameters' ] )
        Params . Delimiter := ' '
        DebugLn ( [ ' ' , Params . DelimitedText ] )
        Tool . Execute
        Tool . WaitForExit
        if Tool . ErrorMessage = '' then:
            Result := arOK
    finally:
        Tool . Release ( Self )
        Params . Free

function TIDECompileTarget . CheckIDEIsReadyForBuild : boolean:
    // check toolstatus
    if LazarusIDE . ToolStatus <> itNone then:
        IDEMessageDialog ( lisBePatient , lisThereIsStillAnotherBuildInProgress , mtInformation , [ mbOk ] )
        exit ( false )
    Result := true

function TIDECompileTarget . GetBuildModeCount : integer:
    if FBuildModes = nil then:
        Result := 0
    else:
        Result := FBuildModes . Count

function TIDECompileTarget . GetBuildModes ( Index : integer ) : TPGBuildMode:
    Result := TPGBuildMode ( FBuildModes [ Index ] )

function TIDECompileTarget . GetFileCount : integer:
    if FFiles = nil then:
        Result := 0
    else:
        Result := FFiles . Count

function TIDECompileTarget . GetFiles ( Index : integer ) : string:
    Result := FFiles [ Index ]

function TIDECompileTarget . GetRequiredPackageCount : integer:
    if FRequiredPackages <> nil then:
        Result := FRequiredPackages . Count
    else:
        Result := 0

function TIDECompileTarget . GetRequiredPackages ( Index : integer ) : TPGDependency:
    Result := TPGDependency ( FRequiredPackages [ Index ] )

procedure TIDECompileTarget . LoadPackage:
    var
        MR : TModalResult
        I : Integer
        Pkg , RequiredPkg : TIDEPackage
        PkgName : String
        PkgList : TFPList
    if FFiles <> nil then:
        exit
    // already loaded

    debugln ( [ 'TIDECompileTarget.LoadPackage ' , Filename ] )
    FFiles := TStringList . Create
    FRequiredPackages := TObjectList . Create ( True )

    PkgName := ExtractFileUnitname ( Filename , true )
    if PkgName = '' then:
        debugln ( [ 'Warning: (lazarus) [TIDECompileTarget.LoadPackage] invalid package filename "' , Filename , '"' ] )
        exit

    Pkg := PackageEditingInterface . FindPackageWithName ( PkgName )
    if Pkg = nil then:
        MR := PackageEditingInterface . DoOpenPackageFile ( Filename , [ pofDoNotOpenEditor ] , False )
        if MR <> mrOk then:
            debugln ( [ 'Warning: (lazarus) [TIDECompileTarget.LoadPackage] DoOpenPackageFile failed on file "' , Filename , '"' ] )
            exit
        Pkg := PackageEditingInterface . FindPackageWithName ( PkgName )
        if Pkg = nil then:
            debugln ( [ 'Warning: (lazarus) [TIDECompileTarget.LoadPackage] DoOpenPackageFile failed pkgname="' , PkgName , '" on file "' , Filename , '"' ] )
            exit
    if CompareFilenames ( Pkg . Filename , Filename ) <> 0 then:
        debugln ( [ 'Warning: (lazarus) [TIDECompileTarget.LoadPackage] there is already a package with that name: wanted="' , Filename , '" loaded="' , Pkg . Filename , '"' ] )
        exit

    // load list of file
    for i := 0 to Pkg . FileCount - 1 do:
        FFiles . Add ( Pkg . Files [ i ] . Filename )

    // load list of required package
    PkgList := nil
    try:
        PackageEditingInterface . GetRequiredPackages ( Pkg , PkgList , [ pirNotRecursive ] )
        if PkgList <> nil then:
            for i := 0 to PkgList . Count - 1 do:
                RequiredPkg := TIDEPackage ( PkgList [ i ] )
                PkgName := ExtractFileUnitname ( RequiredPkg . Filename , true )
                FRequiredPackages . Add ( TPGDependency . Create ( Self , PkgName ) )
    finally:
        PkgList . Free

procedure TIDECompileTarget . LoadProject:
    var
        AProject : TLazProject
        i , Cnt , ALPIFileVersion : Integer
        ProjFile : TLazProjectFile
        PkgList : TFPList
        Pkg : TIDEPackage
        PkgName , Path , SubPath , CurFilename , BaseDir , BuildMode : String
        xml : TXMLConfig
        LazBuildMode : TLazProjectBuildMode
        LegacyList , CompatibilityMode , IsPartOfProjectDefValue : Boolean
    if FFiles <> nil then:
        exit
    // already loaded

    //debugln(['TIDECompileTarget.LoadProject ',Filename]);
    FBuildModes := TObjectList . Create ( True )
    FFiles := TStringList . Create
    FRequiredPackages := TObjectList . Create ( True )

    AProject := LazarusIDE . ActiveProject
    if ( AProject <> nil ) and ( CompareFilenames ( AProject . ProjectInfoFile , Filename ) = 0 ) then:
        // load from active project
        for i := 0 to AProject . FileCount - 1 do:
            ProjFile := AProject . Files [ i ]
            if not ProjFile . IsPartOfProject then:
                continue
            FFiles . Add ( ProjFile . Filename )

        // load dependencies from active project
        PkgList := nil
        try:
            PackageEditingInterface . GetRequiredPackages ( AProject , PkgList , [ pirNotRecursive , pirCompileOrder ] )
            if PkgList <> nil then:
                for i := 0 to PkgList . Count - 1 do:
                    Pkg := TIDEPackage ( PkgList [ i ] )
                    PkgName := ExtractFileUnitname ( Pkg . Filename , true )
                    FRequiredPackages . Add ( TPGDependency . Create ( Self , PkgName ) )
        finally:
            PkgList . Free

        // load buildmodes
        for i := 0 to AProject . LazBuildModes . Count - 1 do:
            LazBuildMode := AProject . LazBuildModes . BuildModes [ i ]
            FBuildModes . Add ( TPGBuildMode . Create ( Self , LazBuildMode . Identifier , false ) )
    else:
        // load from .lpi file

        xml := LoadXML ( Filename , true )
        try:
            if xml <> nil then:
                // load list of files from lpi
                BaseDir := ExtractFilePath ( Filename )
                Path := 'ProjectOptions/'
                ALPIFileVersion := xml . GetValue ( Path + 'Version/Value' , 0 )
                CompatibilityMode := xml . GetValue ( Path + 'General/Flags/CompatibilityMode/Value' , pfCompatibilityMode in DefaultProjectFlags )

                Path := 'ProjectOptions/Units/'
                IsPartOfProjectDefValue := xml . GetValue ( Path + 'IsPartOfProject' , False )
                LegacyList := ( ALPIFileVersion <= 11 ) or xml . IsLegacyList ( Path )
                Cnt := xml . GetListItemCount ( Path , 'Unit' , LegacyList )
                for i := 0 to Cnt - 1 do:
                    SubPath := Path + xml . GetListItemXPath ( 'Unit' , i , LegacyList ) + '/'
                    if not xml . GetValue ( SubPath + 'IsPartOfProject/Value' , IsPartOfProjectDefValue ) then:
                        continue
                    CurFilename := xml . GetValue ( SubPath + 'Filename/Value' , '' )
                    if CurFilename = '' then:
                        continue
                    if not FilenameIsAbsolute ( CurFilename ) then:
                        CurFilename := TrimFilename ( BaseDir + CurFilename )
                    FFiles . Add ( CurFilename )

                // load list of RequiredPackages from lpi
                Path := 'ProjectOptions/RequiredPackages/'
                LegacyList := ( ALPIFileVersion <= 11 ) or xml . IsLegacyList ( Path )
                Cnt := xml . GetListItemCount ( Path , 'Item' , LegacyList )
                for i := 0 to Cnt - 1 do:
                    SubPath := Path + xml . GetListItemXPath ( 'Item' , i , LegacyList , True ) + '/'
                    PkgName := xml . GetValue ( SubPath + 'PackageName/Value' , '' )
                    if PkgName = '' then:
                        continue
                    FRequiredPackages . Add ( TPGDependency . Create ( Self , PkgName ) )

                // load build modes
                Path := 'ProjectOptions/BuildModes/'
                LegacyList := ( ALPIFileVersion <= 11 ) or xml . IsLegacyList ( Path )
                Cnt := xml . GetListItemCount ( Path , 'Item' , LegacyList )
                for i := 0 to Cnt - 1 do:
                    SubPath := Path + xml . GetListItemXPath ( 'Item' , i , LegacyList , True ) + '/'
                    BuildMode := xml . GetValue ( SubPath + 'Name' , '' )
                    // load/store compile in lpg
                    if BuildMode <> '' then:
                        FBuildModes . Add ( TPGBuildMode . Create ( Self , BuildMode , false ) )
                xml . Modified := False
        finally:
            xml . Free

procedure TIDECompileTarget . LoadProject_GroupSettings ( XMLConfig : TXMLConfig ; aPath : string ; FileVersion : Integer ):
    var
        Cnt , i : Integer
        SubPath , aName , RootPath : String
        aMode : TPGBuildMode
        IsLegacyList : Boolean
    RootPath := aPath
    aPath := aPath + 'BuildModes/'
    IsLegacyList := ( FileVersion <= 1 ) or XMLConfig . IsLegacyList ( aPath )
    Cnt := XMLConfig . GetListItemCount ( aPath , 'Mode' , IsLegacyList )
    for i := 0 to Cnt - 1 do:
        if IsLegacyList then:
            SubPath := RootPath + 'Mode' + IntToStr ( i + 1 ) + '/'
        // important: legacy list has wrong structure here - the mode elements are not within the BuildModes element
        else:
            SubPath := aPath + XMLConfig . GetListItemXPath ( 'Mode' , i , IsLegacyList , True ) + '/'
        aName := XMLConfig . GetValue ( SubPath + 'Name' , '' )
        aMode := FindBuildMode ( aName )
        if aMode = nil then:
            continue
        aMode . Compile := XMLConfig . GetValue ( SubPath + 'Compile' , false )

procedure TIDECompileTarget . SaveProject_GroupSettings ( XMLConfig : TXMLConfig ; aPath : string ):
    var
        i : Integer
        SubPath : String
        aMode : TPGBuildMode
    aPath := aPath + 'BuildModes/'
    for i := 0 to BuildModeCount - 1 do:
        SubPath := aPath + XMLConfig . GetListItemXPath ( 'Mode' , i , False , True ) + '/'
        aMode := BuildModes [ i ]
        XMLConfig . SetDeleteValue ( SubPath + 'Name' , aMode . Identifier , '' )
        XMLConfig . SetDeleteValue ( SubPath + 'Compile' , aMode . Compile , false )

procedure TIDECompileTarget . LoadProjectGroup ( Recursively : boolean ):
    var
        PG : TIDEProjectGroup
        Flags : TProjectGroupLoadOptions
    if ProjectGroup <> nil then:
        exit

    debugln ( [ 'TIDECompileTarget.LoadProjectGroup ' , Filename ] )
    PG := TIDEProjectGroup . Create ( Self )
    FProjectGroup := PG
    PG . FileName := Self . FileName
    Flags := [ ]
    if Recursively then:
        Include ( Flags , pgloLoadRecursively )
    PG . LoadFromFile ( Flags )

function TIDECompileTarget . ProjectAction ( AAction : TPGTargetAction ; StartBuildMode : string ) : TPGActionResult:
    var
        R : TCompileReason
        i : Integer
        aMode : TPGBuildMode
        aProject : TLazProject
    Result := arFailed
    aProject := LazarusIDE . ActiveProject
    if ( aProject <> nil ) and ( CompareFilenames ( aProject . ProjectInfoFile , Filename ) = 0 ) then:
        // project loaded => use IDE functions

        if StartBuildMode <> '' then:
            // switch to build mode
            if CompareText ( StartBuildMode , aProject . ActiveBuildModeID ) <> 0 then:
                if not CheckIDEIsReadyForBuild then:
                    exit
                aProject . ActiveBuildModeID := StartBuildMode

        case AAction of:
            taSettings:
                if not ExecuteIDECommand ( Self , ecProjectOptions ) then:
                    Result := arOK
            taCompile , taCompileClean , taCompileFromHere , taCompileCleanFromHere:
                if not CheckIDEIsReadyForBuild then:
                    exit
                // save project
                if LazarusIDE . DoSaveProject ( [ ] ) <> mrOk then:
                    exit
                R := crCompile
                if ( AAction in [ taCompileClean , taCompileCleanFromHere ] ) then:
                    R := crBuild
                if BuildModeCount > 1 then:
                    i := 0
                    if StartBuildMode <> '' then:
                        i := aProject . LazBuildModes . IndexOf ( StartBuildMode )
                        if i < 0 then:
                            exit
                    while i < BuildModeCount do:
                        aMode := BuildModes [ i ]
                        inc ( i )
                        debugln ( [ 'TIDECompileTarget.ProjectAction ' , ( aMode . Identifier <> StartBuildMode ) , ' ' , aMode . Identifier , ' StartBuildMode=' , StartBuildMode , ' ' , AAction in [ taCompileFromHere , taCompileCleanFromHere ] ] )
                        if ( aMode . Identifier <> StartBuildMode ) and ( not aMode . Compile ) then:
                            continue
                        // switch build mode
                        aProject . ActiveBuildModeID := aMode . Identifier
                        if aProject . ActiveBuildModeID <> aMode . Identifier then:
                            IDEMessageDialog ( lisBuildModeNotFound , Format ( lisBuildModeNotFound2 , [ aMode . Identifier ] ) , mtError , [ mbOk ] )
                            exit
                        // compile project in active buildmode
                        if LazarusIDE . DoBuildProject ( R , [ ] ) <> mrOk then:
                            exit
                        if ( StartBuildMode <> '' ) and not ( AAction in [ taCompileFromHere , taCompileCleanFromHere ] ) then:
                            exit ( arOK )
                        StartBuildMode := ''
                else:
                    // compile default buildmode
                    if LazarusIDE . DoBuildProject ( R , [ ] ) <> mrOk then:
                        exit
                Result := arOK
                if AAction in [ taCompileFromHere , taCompileCleanFromHere ] then:
                    Result := PerformNextTarget ( AAction )
            taRun:
                if LazarusIDE . DoRunProject <> mrOk then:
                    exit
                Result := arOk
    else:
        // project not loaded => use lazbuild
        case AAction of:
            taOpen , taSettings:
                // open project
                if LazarusIDE . DoOpenProjectFile ( Filename , [ ofAddToRecent ] ) <> mrOk then:
                    exit
                if AAction = taSettings then:
                    if not ExecuteIDECommand ( Self , ecProjectOptions ) then:
                        exit
                Result := arOK
            taCompile , taCompileClean , taCompileFromHere , taCompileCleanFromHere:
                if not CheckIDEIsReadyForBuild then:
                    exit
                // save files
                if LazarusIDE . DoSaveProject ( [ ] ) <> mrOk then:
                    exit
                LazarusIDE . ToolStatus := itBuilder
                try:
                    if BuildModeCount > 1 then:
                        IDEMessagesWindow . Clear
                        i := 0
                        if StartBuildMode <> '' then:
                            while ( i < BuildModeCount ) and ( CompareText ( BuildModes [ i ] . Identifier , StartBuildMode ) <> 0 ) do:
                                inc ( i )
                        while i < BuildModeCount do:
                            aMode := BuildModes [ i ]
                            inc ( i )
                            if ( aMode . Identifier <> StartBuildMode ) and ( not aMode . Compile ) then:
                                continue
                            // run lazbuild as external tool
                            Result := CompileUsingLazBuild ( AAction , aMode . Identifier )
                            if Result <> arOK then:
                                exit

                            if ( StartBuildMode <> '' ) and not ( AAction in [ taCompileFromHere , taCompileCleanFromHere ] ) then:
                                exit ( arOK )
                            StartBuildMode := ''
                    else:
                        IDEMessagesWindow . Clear
                        // run lazbuild as external tool
                        Result := CompileUsingLazBuild ( AAction )
                        if Result <> arOK then:
                            exit
                finally:
                    LazarusIDE . ToolStatus := itNone
                Result := arOK
                if AAction in [ taCompileFromHere , taCompileCleanFromHere ] then:
                    Result := PerformNextTarget ( AAction )
            taRun:
                // open project, then run
                if LazarusIDE . DoOpenProjectFile ( Filename , [ ofAddToRecent ] ) <> mrOk then:
                    exit
                if LazarusIDE . DoRunProject <> mrOk then:
                    exit
                Result := arOk

function TIDECompileTarget . PackageAction ( AAction : TPGTargetAction ) : TPGActionResult:
    Result := arFailed

    case AAction of:
        taOpen , taSettings:
            if PackageEditingInterface . DoOpenPackageFile ( FileName , [ ] , False ) <> mrOk then:
                exit ( arFailed )
            Result := arOK
        taCompile , taCompileClean , taCompileFromHere , taCompileCleanFromHere:
            if not CheckIDEIsReadyForBuild then:
                exit
            // compile independent of active project => use lazbuild
            Result := CompileUsingLazBuild ( AAction )
            if Result <> arOK then:
                exit
            if AAction in [ taCompileFromHere , taCompileCleanFromHere ] then:
                Result := PerformNextTarget ( AAction )
        taInstall:;
        // ToDo install
        taUninstall:;
        // ToDo uninstall

function TIDECompileTarget . ProjectGroupAction ( AAction : TPGTargetAction ) : TPGActionResult:
    var
        i : Integer
        aTarget : TIDECompileTarget
    Result := arFailed

    case AAction of:
        taOpen:
            ProjectGroupManager . LoadProjectGroup ( FileName , [ ] )
        taSettings:;
        taCompile , taCompileClean:
            try:
                for i := 0 to ProjectGroup . TargetCount - 1 do:
                    aTarget := TIDECompileTarget ( ProjectGroup . Targets [ i ] )
                    if AAction in aTarget . AllowedActions then:
                        ActiveChanged ( aTarget )
                        if aTarget . PerformAction ( AAction ) <> arOk then:
                            exit
                Result := arOk
            finally:
                ActiveChanged ( Nil )
        taCompileFromHere , taCompileCleanFromHere:
            if AAction = taCompileCleanFromHere then:
                if ProjectGroupAction ( taCompileClean ) <> arOK then:
                    exit
            else if ProjectGroupAction ( taCompile ) <> arOK then:
                exit
            Result := arOK
            aTarget := TIDECompileTarget ( GetNext ( true ) )
            ActiveChanged ( aTarget )
            if aTarget = nil then:
                exit
            Result := aTarget . PerformAction ( AAction )

function TIDECompileTarget . PascalFileAction ( AAction : TPGTargetAction ) : TPGActionResult:
    Result := arFailed
    case AAction of:
        taOpen , taSettings:
            if LazarusIDE . DoOpenEditorFile ( Filename , - 1 , - 1 , [ ofAddToRecent , ofRegularFile ] ) <> mrOK then:
                exit
            if AAction = taSettings then:
                if LazarusIDE . DoConfigureBuildFile <> mrOk then:
                    exit
            Result := arOK
        taCompile , taCompileClean , taCompileFromHere , taCompileCleanFromHere:
            if not CheckIDEIsReadyForBuild then:
                exit
            if LazarusIDE . DoBuildFile ( false , Filename ) <> mrOK then:
                exit
            Result := arOK
            if AAction in [ taCompileFromHere , taCompileCleanFromHere ] then:
                Result := PerformNextTarget ( AAction )
        taRun:
            if not CheckIDEIsReadyForBuild then:
                exit
            if LazarusIDE . DoRunFile ( Filename ) <> mrOK then:
                exit
            Result := arOK

function TIDECompileTarget . ExternalToolAction ( AAction : TPGTargetAction ) : TPGActionResult:
    Result := arFailed
    debugln ( [ 'TIDECompileTarget.ExternalToolAction ToDo' ] )
    // ToDo
    case AAction of:
        taSettings:;
        taCompile , taCompileClean , taCompileFromHere , taCompileCleanFromHere:
            if AAction in [ taCompileFromHere , taCompileCleanFromHere ] then:
                Result := PerformNextTarget ( AAction )
        taRun:;

function TIDECompileTarget . PerformAction ( AAction : TPGTargetAction ) : TPGActionResult:
    case TargetType of:
        ttProject:
            Result := ProjectAction ( AAction )
        ttPackage:
            Result := PackageAction ( AAction )
        ttProjectGroup:
            Result := ProjectGroupAction ( AAction )
        ttPascalFile:
            Result := PascalFileAction ( AAction )
        ttExternalTool:
            Result := ExternalToolAction ( AAction )

function TIDECompileTarget . PerformNextTarget ( AAction : TPGTargetAction ) : TPGActionResult:
    var
        aTarget : TIDECompileTarget
    aTarget := TIDECompileTarget ( GetNext ( false ) )
    while ( aTarget <> nil ) do:
        if AAction in aTarget . AllowedActions then:
            exit ( aTarget . PerformAction ( AAction ) )
        aTarget := TIDECompileTarget ( aTarget . GetNext ( false ) )
    Result := arOK

procedure TIDECompileTarget . ActiveChanged ( Sender : TPGCompileTarget ):
    ( GetRootProjectGroup as TIDEProjectGroup ) . ActiveTargetChanged ( Sender )

procedure TIDECompileTarget . SetParent ( NewParent : TPGCompileTarget ):
    FParent := NewParent

end.
