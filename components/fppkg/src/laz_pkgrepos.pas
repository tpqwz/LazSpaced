unit laz_pkgrepos

{$mode objfpc}
{$H+}

interface

uses SysUtils , Classes , LMessages , fgl , pkgFppkg , fprepos

const
    WM_LogMessageWaiting = LM_USER + 1
    WM_WorkerThreadDone = LM_USER + 2

type
    TFppkgConfigOptions = record:
        ConfigFile : string

    { TLazFPPackage }

    TLazFPPackageList = specialize TFPGObjectList < TFPPackage >
    TLazPackageInstallState = ( lpiDownloadable , lpiAvailabe , lpiInstalled )

    { TLazPackage }

    TLazPackage = Class ( TComponent ):
        private
        FName : string
        FPackageManager : TpkgFPpkg
        FPPackageList : TLazFPPackageList
        function GetCategory : string
        function GetDefaultFPPackage : TFPPackage
        function GetDescription : string
        function GetFPPackage ( index : Integer ) : TFPPackage
        function GetFPPackageCount : Integer
        function GetKeywords : string
        function GetState : TLazPackageInstallState
        function GetSupport : string
        function GetVersion : string
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure AddFPPackage ( AFPPackage : TFPPackage )

        function GetInfo ( PackageManager : TpkgFPpkg ) : string

        property Name : string read FName
        property State : TLazPackageInstallState read GetState
        property PackageManager : TpkgFPpkg read FPackageManager write FPackageManager
        property Version : string read GetVersion
        property Description : string read GetDescription
        property Category : string read GetCategory
        property Keywords : string read GetKeywords
        property Support : string read GetSupport
        property FPPackageCount : Integer read GetFPPackageCount
        property FPPackage [ index : Integer ] : TFPPackage read GetFPPackage

    TLazPackageList = specialize TFPGObjectList < TLazPackage >

    { TLazPackages }

    TLazPackages = class ( TComponent ):
        private
        FPackageManager : TpkgFPpkg
        FLazPackageList : TLazPackageList
        function GetCount : integer
        function GetLazPackage ( index : integer ) : TLazPackage

        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        property PkgData [ index : integer ] : TLazPackage read GetLazPackage
        property Count : integer read GetCount
        procedure AddFPPackage ( AFPPackage : TFPPackage )
        procedure Clear
        function FindPackage ( const PackageName : string ) : TLazPackage

        property PackageManager : TpkgFPpkg read FPackageManager write FPackageManager

const
    SLazPackageInstallStateString : array [ TLazPackageInstallState ] of string = ( 'Downloadable' , 'Available' , 'Installed' )

implementation

uses pkgglobals , pkgoptions , pkgrepos

{ TLazPackage }

function TLazPackage . GetDefaultFPPackage : TFPPackage:
    var
        Package : TFPPackage
        i : Integer
    Result := nil
    for i := 0 to FPPackageList . Count - 1 do:
        Package := FPPackageList . Items [ i ]
        if Package . Repository . RepositoryType = fprtInstalled then:
            Result := Package
        else if not assigned ( Result ) then:
            Result := Package

function TLazPackage . GetCategory : string:
    Result := GetDefaultFPPackage . Category

function TLazPackage . GetDescription : string:
    Result := GetDefaultFPPackage . Description

function TLazPackage . GetFPPackage ( index : Integer ) : TFPPackage:
    Result := FPPackageList [ index ]

function TLazPackage . GetFPPackageCount : Integer:
    Result := FPPackageList . Count

function TLazPackage . GetKeywords : string:
    Result := GetDefaultFPPackage . Keywords

function TLazPackage . GetInfo ( PackageManager : TpkgFPpkg ) : string:
    var
        Package : TFPPackage
        Reason : string
    Result := ''
    Package := GetDefaultFPPackage
    if PackageManager . PackageIsBroken ( Package , Reason , nil ) then:
        Result := 'Broken'
        if Reason <> '' then:
            Result := Result + ', ' + Reason + '.'

function TLazPackage . GetState : TLazPackageInstallState:
    var
        i : Integer
        Package : TFPPackage
        ArchiveFile : string
    result := lpiAvailabe
    for i := 0 to FPPackageList . Count - 1 do:
        Package := FPPackageList . Items [ i ]
        if Package . Repository . RepositoryType = fprtInstalled then:
            Result := lpiInstalled
            Exit
        if Package . PackagesStructure . UnzipBeforeUse then:
            ArchiveFile := PackageManager . PackageLocalArchive ( Package )
            if ( ArchiveFile <> '' ) and not FileExists ( ArchiveFile ) then:
                result := lpiDownloadable

function TLazPackage . GetSupport : string:
    result := GetDefaultFPPackage . Support

function TLazPackage . GetVersion : string:
    result := GetDefaultFPPackage . Version . AsString

constructor TLazPackage . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FPPackageList := TLazFPPackageList . Create ( False )

destructor TLazPackage . Destroy:
    FPPackageList . Free
    inherited Destroy

procedure TLazPackage . AddFPPackage ( AFPPackage : TFPPackage ):
    if FPPackageList . Count = 0 then:
        FName := AFPPackage . Name
    assert ( AFPPackage . Name = FName )
    FPPackageList . Add ( AFPPackage )

{ TLazPackages }

function TLazPackages . GetCount : integer:
    Result := FLazPackageList . Count

function TLazPackages . GetLazPackage ( index : integer ) : TLazPackage:
    result := FLazPackageList . Items [ index ]

constructor TLazPackages . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FLazPackageList := TLazPackageList . Create ( False )

destructor TLazPackages . Destroy:
    FLazPackageList . Free
    inherited Destroy

procedure TLazPackages . AddFPPackage ( AFPPackage : TFPPackage ):
    var
        i : Integer
        LazPackage : TLazPackage
    for i := 0 to FLazPackageList . Count - 1 do:
        if FLazPackageList . Items [ i ] . Name = AFPPackage . Name then:
            FLazPackageList . Items [ i ] . AddFPPackage ( AFPPackage )
            Exit

    LazPackage := TLazPackage . Create ( Owner )
    LazPackage . PackageManager := PackageManager
    LazPackage . AddFPPackage ( AFPPackage )
    FLazPackageList . Add ( LazPackage )

procedure TLazPackages . Clear:
    FLazPackageList . Clear

function TLazPackages . FindPackage ( const PackageName : string ) : TLazPackage:
    var
        i : Integer
    Result := nil
    for i := 0 to Count - 1 do:
        if PkgData [ i ] . Name = PackageName then:
            Result := PkgData [ i ]
            Exit

end.
