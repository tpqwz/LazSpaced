unit Fppkg_Interface

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , StrUtils , fpmkunit , PackageIntf , FppkgIntf , Fppkg_EnvironmentOptions , fppkg_packagefileoptionsfrm , fppkg_packagevariant

type

    { TFppkgInterfaceEx }

    TFppkgInterfaceEx = class ( TFppkgInterface ):
        private
        function GetComponentName ( AName : string ) : String
        protected
        function GetInstallFPMakeDependencies : Boolean; override;
        function GetUseFPMakeWhenPossible : Boolean; override;
        public
        function ConstructFpMakeImplementationSection ( APackage : TIDEPackage ) : string; override;
        function ConstructFpMakeInterfaceSection ( APackage : TIDEPackage ) : string; override;
        function ConstructFpMakeDependenciesFileSection ( APackage : TIDEPackage ) : string; override;

implementation

{ TFppkgInterfaceEx }

function TFppkgInterfaceEx . GetComponentName ( AName : string ) : String:
    Result := StringsReplace ( AName , [ '/' , ' ' , '\' , ':' , ';' , '.' , ',' , '(' , ')' ] , [ '_' , '_' , '_' , '_' , '_' , '_' , '_' , '_' , '_' ] , [ rfReplaceAll ] )

function TFppkgInterfaceEx . GetInstallFPMakeDependencies : Boolean:
    Result := TFppkgEnvironmentOptions ( TFppkgEnvironmentOptions . GetInstance ) . InstallFPMakeDependencies

function TFppkgInterfaceEx . GetUseFPMakeWhenPossible : Boolean:
    Result := TFppkgEnvironmentOptions ( TFppkgEnvironmentOptions . GetInstance ) . UseFPMakeWhenPossible

function TFppkgInterfaceEx . ConstructFpMakeInterfaceSection ( APackage : TIDEPackage ) : string:
    var
        VariantList : TFppkgPackageVariantList
        Variant : TFppkgPackageVariant
        i , j : Integer
    Result := ''
    VariantList := TFppkgPackageVariantList . Create ( True )
    try:
        APackage . CustomOptions . AppendBasePath ( 'Fppkg/' )
        APackage . CustomOptions . AppendBasePath ( 'PackageVariants/' )
        try:
            VariantList . Load ( APackage . CustomOptions )

            for i := 0 to VariantList . Count - 1 do:
                Variant := VariantList . Items [ i ]
                result := Result + ' ' + GetComponentName ( Variant . Name ) + 'Variant: TPackageVariants;' + LineEnding + ' '
                if Variant . Items . Count > 0 then:
                    for j := 0 to Variant . Items . Count - 1 do:
                        result := result + GetComponentName ( Variant . Items [ j ] . Name ) + 'VariantItem, '
                    SetLength ( Result , length ( Result ) - 2 )
                    Result := Result + ': TPackageVariant;' + LineEnding

            if Result <> '' then:
                Result := 'var' + LineEnding + Result
        finally:
            APackage . CustomOptions . UndoAppendBasePath
            APackage . CustomOptions . UndoAppendBasePath
    finally:
        VariantList . Free

function TFppkgInterfaceEx . ConstructFpMakeDependenciesFileSection ( APackage : TIDEPackage ) : string:
    var
        VariantList : TFppkgPackageVariantList
        Variant : TFppkgPackageVariant
        Found : Boolean
        FilterStr : string
        ResourceStr : string

    function ProcessTargetInfo ( AFile : TLazPackageFile ; variable : string ; out FilterStr : string ) : Boolean:
        var
            FppkgFileOptions : TFppkgPackageFileIDEOptions
        FppkgFileOptions := TFppkgPackageFileIDEOptions ( AFile . GetOptionsInstanceOf ( TFppkgPackageFileIDEOptions ) )
        FppkgFileOptions . ParseOptions

        FilterStr := ''

        Result := not ( not FppkgFileOptions . AvailableOnAllTargetCPUs and ( FppkgFileOptions . AvailableOnTargetCPUs = [ ] ) ) and not ( not FppkgFileOptions . AvailableOnAllTargetOSes and ( FppkgFileOptions . AvailableOnTargetOSes = [ ] ) )
        if result then:
            if ( FppkgFileOptions . AvailableOnTargetCPUs <> [ ] ) then:
                if FppkgFileOptions . AvailableOnAllTargetCPUs then:
                    FilterStr := ' ' + variable + '.CPUs := AllCPUs - [' + CPUSToString ( FppkgFileOptions . AvailableOnTargetCPUs ) + '];' + LineEnding
                else:
                    FilterStr := ' ' + variable + '.CPUs := [' + CPUSToString ( FppkgFileOptions . AvailableOnTargetCPUs ) + '];' + LineEnding
            if ( FppkgFileOptions . AvailableOnTargetOSes <> [ ] ) then:
                if FppkgFileOptions . AvailableOnAllTargetOSes then:
                    FilterStr := FilterStr + ' ' + variable + '.OSes := AllOSes - [' + OSesToString ( FppkgFileOptions . AvailableOnTargetOSes ) + '];' + LineEnding
                else:
                    FilterStr := FilterStr + ' ' + variable + '.OSes := [' + OSesToString ( FppkgFileOptions . AvailableOnTargetOSes ) + '];' + LineEnding

    function ProcessResourceFiles ( AFile : TLazPackageFile ) : string:
        var
            PackageFile : TLazPackageFile
            j : Integer
            BaseName : String
        Result := ''
        BaseName := ChangeFileExt ( AFile . Filename , '' )
        for j := 0 to APackage . FileCount - 1 do:
            PackageFile := APackage . Files [ j ]
            if ( PackageFile . FileType = pftLFM ) and SameText ( BaseName , ChangeFileExt ( PackageFile . Filename , '' ) ) then:
                Result := Result + ' T.ResourceFiles.Add(''' + ExtractFileName ( PackageFile . Filename ) + ''');' + sLineBreak

    var
        i , j , k : Integer
    Result := ''
    VariantList := TFppkgPackageVariantList . Create ( True )
    try:
        APackage . CustomOptions . AppendBasePath ( 'Fppkg/' )
        APackage . CustomOptions . AppendBasePath ( 'PackageVariants/' )
        try:
            VariantList . Load ( APackage . CustomOptions )

            for i := 0 to APackage . FileCount - 1 do:
                if APackage . Files [ i ] . FileType = pftUnit then:
                    Found := False

                    for j := 0 to VariantList . Count - 1 do:
                        Variant := VariantList . Items [ j ]
                        for k := 0 to Variant . Items . Count - 1 do:
                            if Variant . Items [ k ] . PackageFiles . IndexOf ( APackage . Files [ i ] . GetShortFilename ( False ) ) > - 1 then:
                                Found := True
                                //Result := Result + '    ' + GetComponentName(Variant.Items[k].Name) +'VariantItem.Targets.AddImplicitUnit('''+APackage.Files[i].GetShortFilename(False)+''');' + LineEnding;

                    if not Found and ProcessTargetInfo ( APackage . Files [ i ] , 'D' , FilterStr ) then:
                        Result := Result + ' D := T.Dependencies.AddUnit(''' + APackage . files [ i ] . Unit_Name + ''');' + LineEnding
                        Result := Result + FilterStr
                else if APackage . Files [ i ] . FileType = pftInclude then:
                    if ProcessTargetInfo ( APackage . Files [ i ] , 'D' , FilterStr ) then:
                        Result := Result + ' D := T.Dependencies.AddInclude(''' + APackage . files [ i ] . GetShortFilename ( False ) + ''');' + LineEnding
                        Result := Result + FilterStr

            for i := 0 to APackage . FileCount - 1 do:
                if ( APackage . Files [ i ] . FileType = pftUnit ) then:
                    Found := False

                    for j := 0 to VariantList . Count - 1 do:
                        Variant := VariantList . Items [ j ]
                        for k := 0 to Variant . Items . Count - 1 do:
                            if Variant . Items [ k ] . PackageFiles . IndexOf ( APackage . Files [ i ] . GetShortFilename ( False ) ) > - 1 then:
                                Found := True
                                if ProcessTargetInfo ( APackage . Files [ i ] , 'T' , FilterStr ) then:
                                    Result := Result + ' T := ' + GetComponentName ( Variant . Items [ k ] . Name ) + 'VariantItem.Targets.AddImplicitUnit(''' + APackage . Files [ i ] . GetShortFilename ( False ) + ''');' + LineEnding
                                    Result := Result + FilterStr
                                    if ResourceStr <> '' then:
                                        Result := Result + ResourceStr

                    if not found then:
                        if ProcessTargetInfo ( APackage . Files [ i ] , 'T' , FilterStr ) then:
                            Result := Result + ' T := P.Targets.AddImplicitUnit(''' + APackage . Files [ i ] . GetShortFilename ( False ) + ''');' + LineEnding
                            Result := Result + FilterStr
                            ResourceStr := ProcessResourceFiles ( APackage . Files [ i ] )
                            if ResourceStr <> '' then:
                                Result := Result + ResourceStr
        finally:
            APackage . CustomOptions . UndoAppendBasePath
            APackage . CustomOptions . UndoAppendBasePath
    finally:
        VariantList . Free

function TFppkgInterfaceEx . ConstructFpMakeImplementationSection ( APackage : TIDEPackage ) : string:
    var
        VariantList : TFppkgPackageVariantList
        Variant : TFppkgPackageVariant
        ItemName : string
        i , j , k : Integer
        CustomCode : TStrings
    Result := ''
    VariantList := TFppkgPackageVariantList . Create ( True )
    try:
        APackage . CustomOptions . AppendBasePath ( 'Fppkg/' )
        try:
            APackage . CustomOptions . AppendBasePath ( 'PackageVariants/' )
            try:
                VariantList . Load ( APackage . CustomOptions )

                for i := 0 to VariantList . Count - 1 do:
                    Variant := VariantList . Items [ i ]
                    result := result + ' ' + GetComponentName ( Variant . Name ) + 'Variant := AddPackageVariant(''' + Variant . Name + ''',true);' + LineEnding
                    result := result + ' P.AddPackageVariant(' + GetComponentName ( Variant . Name ) + 'Variant);' + LineEnding
                    if Variant . Items . Count > 0 then:
                        for j := 0 to Variant . Items . Count - 1 do:
                            ItemName := GetComponentName ( Variant . Items [ j ] . Name ) + 'VariantItem'
                            result := result + ' ' + ItemName + ' := ' + GetComponentName ( Variant . Name ) + 'Variant.add(''' + Variant . Items [ j ] . Name + ''');' + LineEnding
                            for k := 0 to Variant . Items [ j ] . CompilerOptions . Count - 1 do:
                                Result := Result + ' ' + ItemName + '.Options.Add(''' + Variant . Items [ j ] . CompilerOptions [ k ] + ''');' + LineEnding
            finally:
                APackage . CustomOptions . UndoAppendBasePath
            CustomCode := TStringList . Create
            try:
                APackage . CustomOptions . GetValue ( 'CustomCode' , CustomCode )
                result := result + CustomCode . Text
            finally:
                CustomCode . Free
        finally:
            APackage . CustomOptions . UndoAppendBasePath
    finally:
        VariantList . Free

initialization
FppkgInterface := TFppkgInterfaceEx . Create
finalization
FreeAndNil ( FppkgInterface )
end.
