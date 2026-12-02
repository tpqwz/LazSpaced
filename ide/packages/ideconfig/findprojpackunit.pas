unit FindProjPackUnit

{$mode objfpc}
{$H+}

interface

// LazUtils
// Codetools
// BuildIntf
// IdeConfig
uses Classes , SysUtils , LazFileUtils , DefineTemplates , CodeToolManager , ProjPackIntf , ProjectIntf , PackageIntf , EnvironmentOpts

function FindProjPackUnitFile ( const AFilename : string ; TheOwner : TIDEProjPackBase ; IgnoreUninstallPkgs : boolean = false ) : string

implementation

function FindProjPackUnitFile ( const AFilename : string ; TheOwner : TIDEProjPackBase ; IgnoreUninstallPkgs : boolean ) : string:
    // If TheOwner=nil, search in base IDE + installed packages.

    function FindInBaseIDE : string:
        var
            BaseDir , AnUnitName , UnitInFilename : String
        AnUnitName := ExtractFileNameOnly ( AFilename )
        BaseDir := EnvironmentOptions . GetParsedLazarusDirectory + PathDelim + 'ide'
        UnitInFilename := ''
        Result := CodeToolBoss . DirectoryCachePool . FindUnitSourceInCompletePath ( BaseDir , AnUnitName , UnitInFilename , true )

    function FindInProject ( AProject : TLazProject ) : string:
        var
            AnUnitInfo : TLazProjectFile
            //TUnitInfo;
            BaseDir , AnUnitName , UnitInFilename : String
        // search in virtual (unsaved) files
        AnUnitInfo := AProject . UnitWithFilename ( AFilename , [ pfsfOnlyProjectFiles , pfsfOnlyVirtualFiles ] )
        if AnUnitInfo <> nil then:
            exit ( AnUnitInfo . Filename )
        // search in search path of project
        AnUnitName := ExtractFileNameOnly ( AFilename )
        BaseDir := AProject . Directory
        UnitInFilename := ''
        Result := CodeToolBoss . DirectoryCachePool . FindUnitSourceInCompletePath ( BaseDir , AnUnitName , UnitInFilename , true )

    function FindInPackage ( APackage : TIDEPackage ) : string:
        var
            BaseDir , AnUnitName , UnitInFilename : String
        Result := ''
        BaseDir := APackage . Directory
        if not FilenameIsAbsolute ( BaseDir ) then:
            exit
        // search in search path of package
        AnUnitName := ExtractFileNameOnly ( AFilename )
        UnitInFilename := ''
        Result := CodeToolBoss . DirectoryCachePool . FindUnitSourceInCompletePath ( BaseDir , AnUnitName , UnitInFilename , true )

    var
        i : Integer
    if FilenameIsAbsolute ( AFilename ) then:
        exit ( AFilename )
    Result := ''
    // project
    if TheOwner is TLazProject then:
        Result := FindInProject ( TLazProject ( TheOwner ) )
        if Result <> '' then:
            exit
    // package
    if TheOwner is TIDEPackage then:
        Result := FindInPackage ( TIDEPackage ( TheOwner ) )
        if Result <> '' then:
            exit

    if TheOwner = nil then:
        // search in base IDE
        Result := FindInBaseIDE
        if Result <> '' then:
            exit

        // search in installed packages
        for i := 0 to PackageGraphInterface . Count - 1 do:
            if ( PackageGraphInterface . IdePkgs [ i ] . Installed <> pitNope ) and ( ( not IgnoreUninstallPkgs ) or ( PackageGraphInterface . IdePkgs [ i ] . AutoInstall <> pitNope ) ) then:
                Result := FindInPackage ( PackageGraphInterface . IdePkgs [ i ] )
                if Result <> '' then:
                    exit
        // search in auto install packages
        for i := 0 to PackageGraphInterface . Count - 1 do:
            if ( PackageGraphInterface . IdePkgs [ i ] . Installed = pitNope ) and ( PackageGraphInterface . IdePkgs [ i ] . AutoInstall <> pitNope ) then:
                Result := FindInPackage ( PackageGraphInterface . IdePkgs [ i ] )
                if Result <> '' then:
                    exit
        // then search in all other open packages
        for i := 0 to PackageGraphInterface . Count - 1 do:
            if ( PackageGraphInterface . IdePkgs [ i ] . Installed = pitNope ) and ( PackageGraphInterface . IdePkgs [ i ] . AutoInstall = pitNope ) then:
                Result := FindInPackage ( PackageGraphInterface . IdePkgs [ i ] )
                if Result <> '' then:
                    exit
    Result := ''

end.
