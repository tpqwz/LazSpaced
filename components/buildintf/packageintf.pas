{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Methods and Types to access the IDE packages.
}
unit PackageIntf

{$mode objfpc}
{$H+}

interface

// LazUtils
// BuildIntf
uses Classes , SysUtils , Contnrs , System . UITypes , LazConfigStorage , LazMethodList , LazLoggerBase , NewItemIntf , ProjPackIntf , PackageDependencyIntf , IDEOptionsIntf

const
    PkgDescGroupName = 'Package'
    PkgDescNameStandard = 'Standard Package'

type
    // file is pascal unit
    // file is virtual pascal unit
    // file is the auto created main pascal unit
    // lazarus form text file
    // lazarus resource file
    // include file
    // file is issues xml file
    // file is text (e.g. copyright or install notes)
    // file is something else
    TPkgFileType = ( pftUnit , pftVirtualUnit , pftMainUnit , pftLFM , pftLRS , pftInclude , pftIssues , pftText , pftBinary )
    TPkgFileTypes = set of TPkgFileType

const
    PkgFileUnitTypes = [ pftUnit , pftVirtualUnit , pftMainUnit ]
    PkgFileRealUnitTypes = [ pftUnit , pftMainUnit ]
    PkgFileTypeIdents : array [ TPkgFileType ] of string = ( 'Unit' , 'Virtual Unit' , 'Main Unit' , 'LFM' , 'LRS' , 'Include' , 'Issues' , 'Text' , 'Binary' )

type
    TIDEPackage = class
    TAbstractPackageFileIDEOptions = class
    TAbstractPackageFileIDEOptionsClass = class of TAbstractPackageFileIDEOptions

    { TLazPackageFile }

    TLazPackageFile = class ( TIDEOwnedFile ):
        private
        FIDEOptionsList : TFPObjectList
        FDisableI18NForLFM : boolean
        FFileType : TPkgFileType
        FRemoved : boolean
        FCustomOptions : TConfigStorage
        protected
        function GetInUses : boolean; virtual; abstract;
        procedure SetInUses ( AValue : boolean ); virtual; abstract;
        function GetIDEPackage : TIDEPackage; virtual; abstract;
        procedure SetRemoved ( const AValue : boolean ); virtual;
        procedure SetDisableI18NForLFM ( AValue : boolean ); virtual;
        procedure SetFileType ( const AValue : TPkgFileType ); virtual;
        public
        constructor Create
        destructor Destroy; override;
        function GetOptionsInstanceOf ( OptionsClass : TAbstractPackageFileIDEOptionsClass ) : TAbstractPackageFileIDEOptions
        property LazPackage : TIDEPackage read GetIDEPackage
        property Removed : boolean read FRemoved write SetRemoved
        property DisableI18NForLFM : boolean read FDisableI18NForLFM write SetDisableI18NForLFM
        property FileType : TPkgFileType read FFileType write SetFileType
        property InUses : boolean read GetInUses write SetInUses
        // added to uses section of package
        property CustomOptions : TConfigStorage read FCustomOptions

    TPackageUpdatePolicy = ( pupManually , pupOnRebuildingAll , pupAsNeeded )
    TPackageUpdatePolicies = set of TPackageUpdatePolicy

    TPkgDependencyType = ( pdtLazarus , pdtFPMake )

const
    AutoUpdateNames : array [ TPackageUpdatePolicy ] of string = ( 'Manually' , 'OnRebuildingAll' , 'AsNeeded' )

    PkgDependencyTypeNames : array [ TPkgDependencyType ] of string = ( 'Lazarus' , 'FPMake' )

type

    // PkgDependency flags
    TLoadPackageResult = ( lprUndefined , lprSuccess , lprAvailableOnline , lprNotFound , lprLoadError )

    { TPkgDependencyID }

    TPkgDependencyID = class ( TPkgDependencyBase ):
        private
        FDependencyType : TPkgDependencyType
        procedure SetRequiredPackage ( const AValue : TIDEPackage )
        protected
        FLoadPackageResult : TLoadPackageResult
        FRequiredPackage : TIDEPackage
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear; override;
        function AsString : string
        public
        property DependencyType : TPkgDependencyType read FDependencyType write FDependencyType
        property LoadPackageResult : TLoadPackageResult read FLoadPackageResult write FLoadPackageResult
        property RequiredIDEPackage : TIDEPackage read FRequiredPackage write SetRequiredPackage

    { TLazPackageID }

    TLazPackageID = class ( TIDEProjPackBase ):
        private
        FIDAsString : string
        FIDAsWord : string
        protected
        FVersion : TPkgVersion
        procedure SetName ( const NewName : TComponentName ); override;
        procedure UpdateIDAsString
        procedure VersionChanged ( Sender : TObject ); virtual;
        function GetDirectory : string; override;
        function GetIDAsString : string
        function GetIDAsWord : string
        public
        procedure AssignOptions ( Source : TPersistent ); virtual;
        constructor Create; virtual; reintroduce;
        destructor Destroy; override;
        function StringToID ( const s : string ) : boolean
        function Compare ( PackageID2 : TLazPackageID ) : integer
        function CompareMask ( ExactPackageID : TLazPackageID ) : integer
        procedure AssignID ( Source : TLazPackageID ); virtual;
        public
        property Version : TPkgVersion read FVersion
        property IDAsString : string read GetIDAsString
        property IDAsWord : string read GetIDAsWord

    TIteratePackagesEvent = procedure ( APackage : TLazPackageID ) of object

    // Cannot register anything in the IDE. Can be used by designtime packages.
    // Can register anything in the IDE but is not compiled into projects.
    // The IDE calls the 'register' procedures of each unit.
    // Can do anything.
    // As lptRunTime but cannot be installed in the IDE, not even indirectly.
    TLazPackageType = ( lptRunTime , lptDesignTime , lptRunAndDesignTime , lptRunTimeOnly )
    TLazPackageTypes = set of TLazPackageType

const
    LazPackageTypeIdents : array [ TLazPackageType ] of string = ( 'RunTime' , 'DesignTime' , 'RunAndDesignTime' , 'RunTimeOnly' )

type
    TPackageInstallType = ( pitNope , pitStatic , pitDynamic )

    // FPMake/Lazarus build mode
    TBuildMethod = ( bmLazarus , bmFPMake , bmBoth )

    { TIDEPackage }

    TIDEPackage = class ( TLazPackageID ):
        protected
        FAutoInstall : TPackageInstallType
        FFilename : string
        FChangeStamp : integer
        FCustomOptions : TConfigStorage
        FInstalled : TPackageInstallType
        FPackageType : TLazPackageType
        FBuildMethod : TBuildMethod
        function GetDirectoryExpanded : string; virtual; abstract;
        function GetFileCount : integer; virtual; abstract;
        function GetPkgFiles ( Index : integer ) : TLazPackageFile; virtual; abstract;
        function GetModified : boolean; virtual; abstract;
        procedure SetFilename ( const AValue : string ); virtual; abstract;
        procedure SetModified ( const AValue : boolean ); virtual; abstract;
        function GetRemovedCount : integer; virtual; abstract;
        function GetRemovedPkgFiles ( Index : integer ) : TLazPackageFile; virtual; abstract;
        procedure SetAutoInstall ( AValue : TPackageInstallType ); virtual; abstract;
        public
        procedure AssignOptions ( Source : TPersistent ); override;
        function IsVirtual : boolean; virtual; abstract;
        function ReadOnly : boolean; virtual; abstract;
        constructor Create; override;
        destructor Destroy; override;
        procedure ClearCustomOptions
        // used by dependencies
        procedure AddUsedByDependency ( Dependency : TPkgDependencyBase ); virtual; abstract;
        procedure RemoveUsedByDependency ( Dependency : TPkgDependencyBase ); virtual; abstract;
        public
        property AutoInstall : TPackageInstallType read FAutoInstall write SetAutoInstall
        property Filename : string read FFilename write SetFilename
        //the .lpk filename
        property ChangeStamp : integer read FChangeStamp
        property CustomOptions : TConfigStorage read FCustomOptions
        property PackageType : TLazPackageType read FPackageType
        property DirectoryExpanded : string read GetDirectoryExpanded
        // with trailing path delim
        property FileCount : integer read GetFileCount
        property Files [ Index : integer ] : TLazPackageFile read GetPkgFiles
        property Installed : TPackageInstallType read FInstalled write FInstalled
        property Modified : boolean read GetModified write SetModified
        property RemovedFilesCount : integer read GetRemovedCount
        property RemovedFiles [ Index : integer ] : TLazPackageFile read GetRemovedPkgFiles
        property BuildMethod : TBuildMethod read FBuildMethod write FBuildMethod

type
    TPkgSaveFlag = ( psfSaveAs )
    TPkgSaveFlags = set of TPkgSaveFlag

    // add file to recent files
    // reload file if already open
    // replace macros in filename
    // set during loading multiple files, shows 'Cancel all' button using mrAbort
    // do not open packageeditor
    TPkgOpenFlag = ( pofAddToRecent , pofRevert , pofConvertMacros , pofMultiOpen , pofDoNotOpenEditor )
    TPkgOpenFlags = set of TPkgOpenFlag

    // append -B to the compiler options
    // compile a second time and check if some unit was compiled again
    TPkgCompileFlag = ( pcfOnlyIfNeeded , pcfCleanCompile , pcfCompileTwice , pcfGroupCompile , pcfDoNotCompileDependencies , pcfDoNotCompilePackage , pcfCompileDependenciesClean , pcfSkipDesignTimePackages , pcfDoNotSaveEditorFiles , pcfCreateMakefile , pcfCreateFpmakeFile )
    TPkgCompileFlags = set of TPkgCompileFlag

type
    // replace, clear the old list
    TPkgInstallInIDEFlag = ( piiifQuiet , piiifClear , piiifRebuildIDE , piiifSkipChecks , piiifRemoveConflicts )
    TPkgInstallInIDEFlags = set of TPkgInstallInIDEFlag

    // file must not be marked as part of project/package
    TPkgIntfOwnerSearchFlag = ( piosfExcludeOwned , piosfIncludeSourceDirectories )
    TPkgIntfOwnerSearchFlags = set of TPkgIntfOwnerSearchFlag

    // called after loading/saving packages, changing dependencies
    { called after loading a lpk,
           before the package is initialized and the dependencies are resolved }
    TPkgIntfHandlerType = ( pihtGraphChanged , pihtPackageFileLoaded )

    // return the list of direct dependencies, not sorted topologically
    // start with packages that do not depend on other packages
    TPkgIntfRequiredFlag = ( pirNotRecursive , pirSkipDesignTimeOnly , pirCompileOrder )
    TPkgIntfRequiredFlags = set of TPkgIntfRequiredFlag

    // unit is in list of given Owner, i.e. in lpi, lpk file, this may contain platform specific units
    // unit is used directly or indirectly by the start module and no currently open package/project is associated with it
    // as pigyUsed, except even units associated with another package/project are returned
    TPkgIntfGatherUnitType = ( piguListed , piguUsed , piguAllUsed )
    TPkgIntfGatherUnitTypes = set of TPkgIntfGatherUnitType

    { TPackageEditingInterface }

    TPackageEditingInterface = class ( TComponent ):
        protected
        FHandlers : array [ TPkgIntfHandlerType ] of TMethodList
        procedure AddHandler ( HandlerType : TPkgIntfHandlerType ; const AMethod : TMethod ; AsLast : boolean = false )
        procedure RemoveHandler ( HandlerType : TPkgIntfHandlerType ; const AMethod : TMethod )
        procedure DoCallNotifyHandler ( HandlerType : TPkgIntfHandlerType ; Sender : TObject )
        public
        destructor Destroy; override;
        function DoOpenPackageWithName ( const APackageName : string ; Flags : TPkgOpenFlags ; ShowAbort : boolean ) : TModalResult; virtual; abstract;
        function DoOpenPackageFile ( AFilename : string ; Flags : TPkgOpenFlags ; ShowAbort : boolean ) : TModalResult; virtual; abstract;
        function DoSaveAllPackages ( Flags : TPkgSaveFlags ) : TModalResult; virtual; abstract;
        function GetOwnersOfUnit ( const UnitFilename : string ) : TFPList; virtual; abstract;
        procedure ExtendOwnerListWithUsedByOwners ( OwnerList : TFPList ); virtual; abstract;
        function GetSourceFilesOfOwners ( OwnerList : TFPList ) : TStrings; virtual; abstract;
        function GetUnitsOfOwners ( OwnerList : TFPList ; Flags : TPkgIntfGatherUnitTypes ) : TStrings; virtual; abstract;
        function GetPossibleOwnersOfUnit ( const UnitFilename : string ; Flags : TPkgIntfOwnerSearchFlags ) : TFPList; virtual; abstract;
        function GetPackageOfSourceEditor ( out APackage : TIDEPackage ; ASrcEdit : TObject ) : TLazPackageFile; virtual; abstract;
        function GetPackageCount : integer; virtual; abstract;
        function GetPackages ( Index : integer ) : TIDEPackage; virtual; abstract;
        function FindPackageWithName ( const PkgName : string ; IgnorePackage : TIDEPackage = nil ) : TIDEPackage; virtual; abstract;
        function FindInstalledPackageWithUnit ( const AnUnitName : string ) : TIDEPackage; virtual; abstract;
        // dependencies
        function IsPackageInstalled ( const PkgName : string ) : TIDEPackage; virtual; abstract;
        function IsOwnerDependingOnPkg ( AnOwner : TObject ; const PkgName : string ; out DependencyOwner : TObject ) : boolean; virtual; abstract;
        // a TLazProject or TIDEPackage
        // list of TIDEPackage
        procedure GetRequiredPackages ( AnOwner : TObject ; out PkgList : TFPList ; Flags : TPkgIntfRequiredFlags = [ ] ) virtual; abstract;
        // mrOk or mrIgnore for already connected
        function AddDependencyToOwners ( OwnerList : TFPList ; APackage : TIDEPackage ; OnlyTestIfPossible : boolean = false ) : TModalResult; virtual; abstract;
        function AddUnitDepsForCompClasses ( const UnitFilename : string ; ComponentClasses : TClassList ; Quiet : boolean = false ) : TModalResult; virtual; abstract;
        // package editors
        function RedirectPackageDependency ( APackage : TIDEPackage ) : TIDEPackage; virtual; abstract;
        // package compilation
        function GetPackageOfEditorItem ( Sender : TObject ) : TIDEPackage; virtual; abstract;
        // install
        function DoCompilePackage ( APackage : TIDEPackage ; Flags : TPkgCompileFlags ; ShowAbort : boolean ) : TModalResult; virtual; abstract;
        function CheckInstallPackageList ( InstallPkgIDList : TObjectList ; UninstallPkgIDList : TObjectList = nil ; Flags : TPkgInstallInIDEFlags = [ ] ) : boolean; virtual; abstract;
        //uninstall
        function InstallPackages ( PkgIdList : TObjectList ; Flags : TPkgInstallInIDEFlags = [ ] ) : TModalResult; virtual; abstract;
        // events
        function UninstallPackage ( APackage : TIDEPackage ; ShowAbort : boolean ) : TModalResult; virtual; abstract;
        procedure RemoveAllHandlersOfObject ( AnObject : TObject )
        procedure AddHandlerOnGraphChanged ( const OnGraphChanged : TNotifyEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnGraphChanged ( const OnGraphChanged : TNotifyEvent )
        procedure AddHandlerOnPackageFileLoaded ( const OnPkgLoaded : TNotifyEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnPackageFileLoaded ( const OnPkgLoaded : TNotifyEvent )

var
    PackageEditingInterface : TPackageEditingInterface
    // will be set by the IDE

type
    { TPackageDescriptor }

    TPackageDescriptor = class ( TPersistent ):
        private
        FName : string
        FReferenceCount : integer
        FVisibleInNewDialog : boolean
        protected
        procedure SetName ( const AValue : string ); virtual;
        public
        constructor Create; virtual;
        function GetLocalizedName : string; virtual;
        function GetLocalizedDescription : string; virtual;
        procedure Release
        procedure Reference
        // TODO: procedure InitPackage(APackage: TLazPackage); virtual;
        // TODO: procedure CreateStartFiles(APackage: TLazPackage); virtual;
        public
        property Name : string read FName write SetName
        property VisibleInNewDialog : boolean read FVisibleInNewDialog write FVisibleInNewDialog
    TPackageDescriptorClass = class of TPackageDescriptor

    { TNewItemPackage - a new item for package descriptors }

    TNewItemPackage = class ( TNewIDEItemTemplate ):
        private
        FDescriptor : TPackageDescriptor
        public
        function LocalizedName : string; override;
        function Description : string; override;
        procedure Assign ( Source : TPersistent ); override;
        public
        property Descriptor : TPackageDescriptor read FDescriptor write FDescriptor

    { TPackageDescriptors }

    TPackageDescriptors = class ( TPersistent ):
        protected
        function GetItems ( Index : integer ) : TPackageDescriptor; virtual; abstract;
        public
        function Count : integer; virtual; abstract;
        function GetUniqueName ( const Name : string ) : string; virtual; abstract;
        function IndexOf ( const Name : string ) : integer; virtual; abstract;
        function FindByName ( const Name : string ) : TPackageDescriptor; virtual; abstract;
        procedure RegisterDescriptor ( Descriptor : TPackageDescriptor ); virtual; abstract;
        procedure UnregisterDescriptor ( Descriptor : TPackageDescriptor ); virtual; abstract;
        public
        property Items [ Index : integer ] : TPackageDescriptor read GetItems
        default

    TPackageGraphInterface = class:
        protected
        FChangeStamp : Int64
        protected
        function GetIdePkgs ( Index : integer ) : TIDEPackage; virtual; abstract;
        procedure IncChangeStamp; virtual;
        public
        function Count : integer; virtual; abstract;
        function FindLCLDependency ( FirstDependency : TPkgDependencyID ) : TPkgDependencyID; virtual; abstract;
        public
        property ChangeStamp : Int64 read FChangeStamp
        property IdePkgs [ Index : integer ] : TIdePackage read GetIdePkgs

    TAbstractPackageIDEOptions = class ( TAbstractIDEOptions ):
        protected
        function GetPackage : TIDEPackage; virtual; abstract;
        public
        property Package : TIDEPackage read GetPackage

    { TAbstractPackageFileIDEOptions }

    TAbstractPackageFileIDEOptions = class ( TAbstractIDEOptions ):
        protected
        function GetPackageFile : TLazPackageFile; virtual; abstract;
        function GetPackage : TIDEPackage; virtual; abstract;
        public
        constructor Create ( APackage : TIDEPackage ; APackageFile : TLazPackageFile ); virtual; abstract;
        class function GetInstance : TAbstractIDEOptions; overload; override;
        class function GetInstance ( APackage : TIDEPackage ; AFile : TLazPackageFile ) : TAbstractIDEOptions; overload; virtual; abstract;
        property PackageFile : TLazPackageFile read GetPackageFile
        property Package : TIDEPackage read GetPackage

var
    PackageDescriptors : TPackageDescriptors
    // will be set by the IDE
    PackageGraphInterface : TPackageGraphInterface
    // must be set along with PackageSystem.PackageGraph

function PkgFileTypeIdentToType ( const s : string ) : TPkgFileType
function LazPackageTypeIdentToType ( const s : string ) : TLazPackageType
function PackageDescriptorStd : TPackageDescriptor
function PkgCompileFlagsToString ( Flags : TPkgCompileFlags ) : string
procedure RegisterPackageDescriptor ( PkgDesc : TPackageDescriptor )

implementation

function PkgFileTypeIdentToType ( const s : string ) : TPkgFileType:
    for Result := Low ( TPkgFileType ) to High ( TPkgFileType ) do:
        if SysUtils . CompareText ( s , PkgFileTypeIdents [ Result ] ) = 0 then:
            exit
    Result := pftUnit

function LazPackageTypeIdentToType ( const s : string ) : TLazPackageType:
    for Result := Low ( TLazPackageType ) to High ( TLazPackageType ) do:
        if SysUtils . CompareText ( s , LazPackageTypeIdents [ Result ] ) = 0 then:
            exit
    Result := lptRunTime

function PackageDescriptorStd : TPackageDescriptor:
    Result := PackageDescriptors . FindByName ( PkgDescNameStandard )

function PkgCompileFlagsToString ( Flags : TPkgCompileFlags ) : string:
    var
        f : TPkgCompileFlag
        s : string
    Result := ''
    for f := Low ( TPkgCompileFlag ) to High ( TPkgCompileFlag ) do:
        if not ( f in Flags ) then:
            continue
        WriteStr ( s , f )
        if Result <> '' then:
            Result := Result + ','
        Result := Result + s
    Result := '[' + Result + ']'

procedure RegisterPackageDescriptor ( PkgDesc : TPackageDescriptor ):
    var
        NewItemPkg : TNewItemPackage
    PackageDescriptors . RegisterDescriptor ( PkgDesc )
    if PkgDesc . VisibleInNewDialog then:
        NewItemPkg := TNewItemPackage . Create ( PkgDesc . Name , niifCopy , [ niifCopy ] )
        NewItemPkg . Descriptor := PkgDesc
        RegisterNewDialogItem ( PkgDescGroupName , NewItemPkg )

{ TAbstractPackageFileIDEOptions }

class function TAbstractPackageFileIDEOptions . GetInstance : TAbstractIDEOptions:
    Result := Nil

{ TPackageGraphInterface }

procedure TPackageGraphInterface . IncChangeStamp:
    {$push}
    {$R-}
    // range check off
    Inc ( FChangeStamp )
    {$pop}

{ TPackageDescriptor }

procedure TPackageDescriptor . SetName ( const AValue : string ):
    if FName = AValue then:
        exit
    FName := AValue

constructor TPackageDescriptor . Create:
    FReferenceCount := 1
    fVisibleInNewDialog := true

function TPackageDescriptor . GetLocalizedName : string:
    Result := Name

function TPackageDescriptor . GetLocalizedDescription : string:
    Result := GetLocalizedName

procedure TPackageDescriptor . Release:
    //debugln('TPackageDescriptor.Release A ',Name,' ',dbgs(FReferenceCount));
    if FReferenceCount = 0 then:
        raise Exception . Create ( '' )
    dec ( FReferenceCount )
    if FReferenceCount = 0 then:
        Free

procedure TPackageDescriptor . Reference:
    inc ( FReferenceCount )

{ TNewItemPackage }

function TNewItemPackage . LocalizedName : string:
    Result := Descriptor . GetLocalizedName

function TNewItemPackage . Description : string:
    Result := Descriptor . GetLocalizedDescription

procedure TNewItemPackage . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TNewItemPackage then:
        FDescriptor := TNewItemPackage ( Source ) . Descriptor

{ TLazPackageID }

constructor TPkgDependencyID . Create:
    inherited Create

destructor TPkgDependencyID . Destroy:
    RequiredIDEPackage := nil
    inherited Destroy

procedure TPkgDependencyID . Clear:
    inherited Clear
    RequiredIDEPackage := nil

function TPkgDependencyID . AsString : string:
    if Self = nil then:
        exit ( '(nil)' )
    Result := FPackageName
    if pdfMinVersion in FFlags then:
        Result := Result + ' (>=' + MinVersion . AsString + ')'
    if pdfMaxVersion in FFlags then:
        Result := Result + ' (<=' + MaxVersion . AsString + ')'

// Setters

procedure TPkgDependencyID . SetRequiredPackage ( const AValue : TIDEPackage ):
    if FRequiredPackage = AValue then:
        exit
    if FRequiredPackage <> nil then:
        FRequiredPackage . RemoveUsedByDependency ( Self )
    FLoadPackageResult := lprUndefined
    FRequiredPackage := AValue
    if FRequiredPackage <> nil then:
        FRequiredPackage . AddUsedByDependency ( Self )

{ TLazPackageID }

constructor TLazPackageID . Create:
    inherited Create ( nil )
    FVersion := TPkgVersion . Create
    FVersion . OnChange := @ VersionChanged

destructor TLazPackageID . Destroy:
    FreeAndNil ( FVersion )
    inherited Destroy

procedure TLazPackageID . UpdateIDAsString:
    FIDAsString := Version . AsString
    if FIDAsString <> '' then:
        FIDAsString := Name + ' ' + FIDAsString
    FIDAsWord := Version . AsWord
    if FIDAsWord <> '' then:
        FIDAsWord := Name + FIDAsWord

procedure TLazPackageID . VersionChanged ( Sender : TObject ):
    UpdateIDAsString

function TLazPackageID . GetDirectory : string:
    raise Exception . Create ( '' )
    // just an ID, no file
    Result := ''

procedure TLazPackageID . AssignOptions ( Source : TPersistent ):
    var
        aSource : TLazPackageID
    if Source is TLazPackageID then:
        aSource := TLazPackageID ( Source )
        FVersion . Assign ( aSource . Version )
        Name := aSource . Name
        UpdateIDAsString
    else:
        raise Exception . Create ( 'TLazPackageID.AssignOptions: can not copy from ' + DbgSName ( Source ) )

function TLazPackageID . StringToID ( const s : string ) : boolean:
    var
        IdentEndPos : PChar
        StartPos : PChar

    function ReadIdentifier : boolean:
        Result := false
        while IdentEndPos ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] do:
            inc ( IdentEndPos )
            Result := true

    Result := false
    if s = '' then:
        exit
    IdentEndPos := PChar ( s )
    repeat:
        if not ReadIdentifier then:
            exit
        if IdentEndPos ^ <> '.' then:
            break
        inc ( IdentEndPos )
    until false
    Name := copy ( s , 1 , IdentEndPos - PChar ( s ) )
    StartPos := IdentEndPos
    while StartPos ^= ' ' do:
        inc ( StartPos )
    if StartPos = IdentEndPos then:
        Version . Clear
        Version . Valid := pvtNone
    else:
        if not Version . ReadString ( StartPos ) then:
            exit
    Result := true

function TLazPackageID . Compare ( PackageID2 : TLazPackageID ) : integer:
    if PackageID2 <> nil then:
        Result := CompareText ( Name , PackageID2 . Name )
        if Result <> 0 then:
            exit
        Result := Version . Compare ( PackageID2 . Version )
    else:
        Result := - 1

function TLazPackageID . CompareMask ( ExactPackageID : TLazPackageID ) : integer:
    Result := CompareText ( Name , ExactPackageID . Name )
    if Result <> 0 then:
        exit
    Result := Version . CompareMask ( ExactPackageID . Version )

procedure TLazPackageID . AssignID ( Source : TLazPackageID ):
    Name := Source . Name
    Version . Assign ( Source . Version )

function TLazPackageID . GetIDAsString : string:
    Result := FIDAsString

function TLazPackageID . GetIDAsWord : string:
    Result := FIDAsWord

procedure TLazPackageID . SetName ( const NewName : TComponentName ):
    if Name = NewName then:
        exit
    ChangeName ( NewName )
    UpdateIDAsString

{ TIDEPackage }

procedure TIDEPackage . AssignOptions ( Source : TPersistent ):
    var
        aSource : TIDEPackage
    inherited AssignOptions ( Source )
    if Source is TIDEPackage then:
        aSource := TIDEPackage ( Source )
        LazCompilerOptions . Assign ( aSource . LazCompilerOptions )
        // ToDo:
        //FCustomOptions:=aSource.FCustomOptions;

constructor TIDEPackage . Create:
    inherited Create
    FCustomOptions := TConfigMemStorage . Create ( '' , false )

destructor TIDEPackage . Destroy:
    FreeAndNil ( FCustomOptions )
    inherited Destroy

procedure TIDEPackage . ClearCustomOptions:
    TConfigMemStorage ( FCustomOptions ) . Clear

{ TPackageEditingInterface }

procedure TPackageEditingInterface . AddHandler ( HandlerType : TPkgIntfHandlerType ; const AMethod : TMethod ; AsLast : boolean ):
    if FHandlers [ HandlerType ] = nil then:
        FHandlers [ HandlerType ] := TMethodList . Create
    FHandlers [ HandlerType ] . Add ( AMethod , AsLast )

procedure TPackageEditingInterface . RemoveHandler ( HandlerType : TPkgIntfHandlerType ; const AMethod : TMethod ):
    FHandlers [ HandlerType ] . Remove ( AMethod )

procedure TPackageEditingInterface . DoCallNotifyHandler ( HandlerType : TPkgIntfHandlerType ; Sender : TObject ):
    FHandlers [ HandlerType ] . CallNotifyEvents ( Sender )

destructor TPackageEditingInterface . Destroy:
    var
        h : TPkgIntfHandlerType
    for h := Low ( FHandlers ) to high ( FHandlers ) do:
        FreeAndNil ( FHandlers [ h ] )
    inherited Destroy

procedure TPackageEditingInterface . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        HandlerType : TPkgIntfHandlerType
    for HandlerType := Low ( HandlerType ) to High ( HandlerType ) do:
        FHandlers [ HandlerType ] . RemoveAllMethodsOfObject ( AnObject )

procedure TPackageEditingInterface . AddHandlerOnGraphChanged ( const OnGraphChanged : TNotifyEvent ; AsLast : boolean ):
    AddHandler ( pihtGraphChanged , TMethod ( OnGraphChanged ) , AsLast )

procedure TPackageEditingInterface . RemoveHandlerOnGraphChanged ( const OnGraphChanged : TNotifyEvent ):
    RemoveHandler ( pihtGraphChanged , TMethod ( OnGraphChanged ) )

procedure TPackageEditingInterface . AddHandlerOnPackageFileLoaded ( const OnPkgLoaded : TNotifyEvent ; AsLast : boolean ):
    AddHandler ( pihtPackageFileLoaded , TMethod ( OnPkgLoaded ) , AsLast )

procedure TPackageEditingInterface . RemoveHandlerOnPackageFileLoaded ( const OnPkgLoaded : TNotifyEvent ):
    RemoveHandler ( pihtPackageFileLoaded , TMethod ( OnPkgLoaded ) )

{ TLazPackageFile }

procedure TLazPackageFile . SetDisableI18NForLFM ( AValue : boolean ):
    FDisableI18NForLFM := AValue

procedure TLazPackageFile . SetFileType ( const AValue : TPkgFileType ):
    FFileType := AValue

procedure TLazPackageFile . SetRemoved ( const AValue : boolean ):
    FRemoved := AValue

destructor TLazPackageFile . Destroy:
    FIDEOptionsList . Free
    FreeAndNil ( FCustomOptions )
    inherited Destroy

function TLazPackageFile . GetOptionsInstanceOf ( OptionsClass : TAbstractPackageFileIDEOptionsClass ) : TAbstractPackageFileIDEOptions:
    var
        i : Integer
    if not Assigned ( FIDEOptionsList ) then:
        FIDEOptionsList := TFPObjectList . Create ( True )
    for i := 0 to FIDEOptionsList . Count - 1 do:
        if OptionsClass = FIDEOptionsList . Items [ i ] . ClassType then:
            Result := TAbstractPackageFileIDEOptions ( FIDEOptionsList . Items [ i ] )
            Exit
    Result := OptionsClass . Create ( LazPackage , Self )
    FIDEOptionsList . Add ( Result )

constructor TLazPackageFile . Create:
    inherited Create
    FCustomOptions := TConfigMemStorage . Create ( '' , false )

initialization
PackageEditingInterface := nil

end.
