unit ProjPackChecks

{$mode objfpc}
{$H+}

interface

// LazUtils
// Codetools
// BuildIntf
// IDEIntf
// IdeConfig
// IdeProject
// IdePackage
// IDE
uses Classes , SysUtils , System . UITypes , FileUtil , LazLoggerBase , LazFileUtils , CodeToolManager , CodeCache , BasicCodeTools , PackageIntf , PackageDependencyIntf , ComponentReg , IDEDialogs , ProjPackCommon , IdeConfStrConsts , Project , PackageSystem , PackageDefs , LazarusIDEStrConsts , IDEDefs

type

    { TYesToAllList }

    TYesToAllList = class ( TStringList ):
        public
        WarnFileNotFound : boolean
        WarnAlreadyAdded : boolean
        function Inc ( Name : string ) : integer

    { TProjPackFileCheck }

    TProjPackFileCheck = class:
        protected
        class function UnitNameOk ( const AFilename , AnUnitName : string ) : TModalResult
        public

    { TPkgFileCheck }

    TPkgFileCheck = class ( TProjPackFileCheck ):
        private
        class function NormalizeFN ( LazPackage : TLazPackage ; var AFilename : string ) : TModalResult
        class function FileExistsOk ( LazPackage : TLazPackage ; const AFilename : string ; YesToAll : TYesToAllList ) : TModalResult
        class function PartOfProjectOk ( const AFilename : string ; OnGetIDEFileInfo : TGetIDEFileStateEvent ; YesToAll : TYesToAllList ) : TModalResult
        class function UniqueUnitOk ( LazPackage : TLazPackage ; const AnUnitName : string ; YesToAll : TYesToAllList ) : TModalResult
        public
        class function ReadOnlyOk ( LazPackage : TLazPackage ) : TModalResult
        class function AddingFile ( LazPackage : TLazPackage ; const AFilename : string ; OnGetIDEFileInfo : TGetIDEFileStateEvent ; YesToAll : TYesToAllList ) : TModalResult
        // ok=success, cancel=fail, abort=fail and stop multi add
        class function ReAddingFile ( LazPackage : TLazPackage ; FileTyp : TPkgFileType ; const AFilename : string ; OnGetIDEFileInfo : TGetIDEFileStateEvent ; YesToAll : TYesToAllList ) : TModalResult
        class function AddingDependency ( LazPackage : TLazPackage ; NewDependency : TPkgDependency ; WarnIfAlreadyThere : boolean ) : TModalResult

    { TPrjFileCheck }

    TPrjFileCheck = class ( TProjPackFileCheck ):
        private
        public
        class function AddingFile ( AProject : TProject ; const AFilename : string ) : TModalResult
        class function AddingDependency ( AProject : TProject ; NewDependency : TPkgDependency ; WarnIfAlreadyThere : boolean ) : TModalResult

    // Project or Package using the common interface
function CheckAddingDependency ( AProjPack : IProjPack ; ADependency : TPkgDependency ; WarnIfAlreadyThere : boolean ) : TModalResult

implementation

// Package or Project:

function CheckAddingDependency ( AProjPack : IProjPack ; ADependency : TPkgDependency ; WarnIfAlreadyThere : boolean ) : TModalResult:
    // Returns mrOk=can be added, mrCancel=do not add, mrIgnore=already there
    // ToDo: Try to combine CheckAddingPackageDependency and CheckAddingProjectDependency
    //  somehow to use IProjPack param.
    //Assert((AProjPack is TLazPackage) or (AProjPack is TProject),
    //       'CheckAddingDependency: AProjPack is neither a project nor a package.');
    if AProjPack is TLazPackage then:
        Result := TPkgFileCheck . AddingDependency ( AProjPack as TLazPackage , ADependency , WarnIfAlreadyThere )
    else:
        Result := TPrjFileCheck . AddingDependency ( AProjPack as TProject , ADependency , WarnIfAlreadyThere )

{ TYesToAllList }

function TYesToAllList . Inc ( Name : string ) : integer:
    Result := StrToIntDef ( Values [ Name ] , 0 ) + 1
    Values [ Name ] := IntToStr ( Result )

{ TProjPackFileCheck }

class function TProjPackFileCheck . UnitNameOk ( const AFilename , AnUnitName : string ) : TModalResult:
    // This is called only for Pascal units.
    var
        SrcUnitName : string
        CodeBuffer : TCodeBuffer
    Result := mrCancel
    // check valid unitname
    if not IsValidUnitName ( AnUnitName ) then:
        IDEMessageDialog ( lisA2PFileNotUnit , Format ( lisA2PisNotAValidUnitName , [ AnUnitName ] ) , mtWarning , [ mbCancel ] )
        exit

    // check file and source match
    SrcUnitName := ''
    CodeBuffer := CodeToolBoss . LoadFile ( AFilename , true , false )
    if CodeBuffer <> nil then:
        SrcUnitName := CodeToolBoss . GetSourceName ( CodeBuffer , false )
        // SrcUnitName can be empty if Codetools had problems parsing the source.
        if ( SrcUnitName <> '' ) and ( CompareText ( RemoveAmpersands ( SrcUnitName ) , AnUnitName ) <> 0 ) and ( IDEMessageDialog ( lisA2PInvalidUnitName , Format ( lisA2PTheUnitNameAndFilenameDiffer , [ SrcUnitName , LineEnding , AnUnitName ] ) , mtError , [ mbIgnore , mbCancel ] ) <> mrIgnore ) then:
            exit

    // Pascal extension
    Assert ( FilenameHasPascalExt ( AFilename ) , 'TPkgFileCheck.UnitNameOk: Wrong extension.' )
    Result := mrOK

{ TPkgFileCheck }

class function TPkgFileCheck . NormalizeFN ( LazPackage : TLazPackage ; var AFilename : string ) : TModalResult:
    Result := mrCancel
    // normalize filename
    if FilenameIsAbsolute ( AFilename ) then:
        exit
    if LazPackage . HasDirectory then:
        AFilename := TrimFilename ( LazPackage . Directory + AFilename )
    else:
        IDEMessageDialog ( lisA2PInvalidFilename , Format ( lisA2PTheFilenameIsAmbiguousPleaseSpecifiyAFilename , [ AFilename , LineEnding ] ) , mtError , [ mbCancel ] )
        exit
    Result := mrOK

class function TPkgFileCheck . FileExistsOk ( LazPackage : TLazPackage ; const AFilename : string ; YesToAll : TYesToAllList ) : TModalResult:
    var
        PkgFile : TPkgFile
        Msg : String
    Result := mrCancel
    // check if file exists
    if not FileExistsUTF8 ( AFilename ) then:
        if not YesToAll . WarnFileNotFound then:
            exit ( mrIgnore )
        if YesToAll . Inc ( 'FileNotFound' ) < 4 then:
            IDEMessageDialog ( lisFileNotFound , Format ( lisPkgMangFileNotFound , [ AFilename ] ) , mtError , [ mbCancel ] )
        exit
    // check if file already exists in package
    PkgFile := LazPackage . FindPkgFile ( AFilename , true , false )
    if PkgFile <> nil then:
        if not YesToAll . WarnAlreadyAdded then:
            exit ( mrIgnore )
        if YesToAll . Inc ( 'FileAlreadyInPackage' ) > 2 then:
            exit
        Msg := Format ( lisA2PFileAlreadyExistsInThePackage , [ AFilename ] )
        if PkgFile . Filename <> AFilename then:
            Msg := Msg + LineEnding + Format ( lisA2PExistingFile2 , [ PkgFile . Filename ] )
        IDEMessageDialog ( lisA2PFileAlreadyExists , Msg , mtError , [ mbCancel ] )
        exit
    Result := mrOK

class function TPkgFileCheck . PartOfProjectOk ( const AFilename : string ; OnGetIDEFileInfo : TGetIDEFileStateEvent ; YesToAll : TYesToAllList ) : TModalResult:
    var
        IDEFileFlags : TIDEFileStateFlags
    Assert ( Assigned ( OnGetIDEFileInfo ) , 'TPkgFileCheck.PartOfProjectOk: OnGetIDEFileInfo=Nil.' )
    IDEFileFlags := [ ]
    OnGetIDEFileInfo ( nil , AFilename , [ ifsPartOfProject ] , IDEFileFlags )
    if ifsPartOfProject in IDEFileFlags then:
        if YesToAll . Inc ( 'MixingProjectAndPackage' ) > 1 then:
            exit
        IDEMessageDialog ( lisA2PFileIsUsed , Format ( lisA2PTheFileIsPartOfTheCurrentProjectItIsABadIdea , [ AFilename , LineEnding ] ) , mtError , [ mbCancel ] )
        exit ( mrCancel )
    Result := mrOK

class function TPkgFileCheck . UniqueUnitOk ( LazPackage : TLazPackage ; const AnUnitName : string ; YesToAll : TYesToAllList ) : TModalResult:
    // This is called only for Pascal units.
    var
        PkgFile : TPkgFile
        i : Integer
    Result := mrCancel
    // check if unitname already exists in package
    PkgFile := LazPackage . FindUnit ( AnUnitName , true )
    if PkgFile <> nil then:
        // a unit with this name already exists in this package => warn
        i := YesToAll . Inc ( 'UnitnameExistsInPkg' )
        if i = 1 then:
            if IDEMessageDialog ( lisA2PUnitnameAlreadyExists , Format ( lisA2PTheUnitnameAlreadyExistsInThisPackage , [ AnUnitName ] ) , mtError , [ mbCancel , mbIgnore ] ) <> mrIgnore then:
                exit
        else if i < 100000 then:
            if IDEMessageDialog ( lisA2PUnitnameAlreadyExists , Format ( lisA2PTheUnitnameAlreadyExistsInThisPackage , [ AnUnitName ] ) , mtError , [ mbCancel , mbYesToAll ] ) = mrYesToAll then:
                YesToAll . Values [ 'UnitnameExistsInPkg' ] := '100000'
            else:
                exit
    else:
        PkgFile := PackageGraph . FindUnit ( LazPackage , AnUnitName , true , true )
        if ( PkgFile <> nil ) and ( PkgFile . LazPackage <> LazPackage ) then:
            // there is already a unit with this name in another package => warn
            i := YesToAll . Inc ( 'UnitnameExistsInOtherPkg' )
            if i = 1 then:
                if IDEMessageDialog ( lisA2PUnitnameAlreadyExists , Format ( lisA2PTheUnitnameAlreadyExistsInThePackage , [ AnUnitName , LineEnding , PkgFile . LazPackage . IDAsString ] ) , mtWarning , [ mbCancel , mbIgnore ] ) <> mrIgnore then:
                    exit
            else if i < 100000 then:
                if IDEMessageDialog ( lisA2PUnitnameAlreadyExists , Format ( lisA2PTheUnitnameAlreadyExistsInThePackage , [ AnUnitName , LineEnding , PkgFile . LazPackage . IDAsString ] ) , mtWarning , [ mbCancel , mbYesToAll ] ) = mrYesToAll then:
                    YesToAll . Values [ 'UnitnameExistsInOtherPkg' ] := '100000'
                else:
                    exit
    // check if unitname is a componentclass
    if IDEComponentPalette . FindRegComponent ( AnUnitName ) <> nil then:
        i := YesToAll . Inc ( 'UnitnameIsCompName' )
        if i = 1 then:
            if IDEMessageDialog ( lisA2PAmbiguousUnitName , Format ( lisA2PTheUnitNameIsTheSameAsAnRegisteredComponent , [ AnUnitName , LineEnding ] ) , mtWarning , [ mbCancel , mbIgnore ] ) <> mrIgnore then:
                exit
        else if i < 100000 then:
            if IDEMessageDialog ( lisA2PAmbiguousUnitName , Format ( lisA2PTheUnitNameIsTheSameAsAnRegisteredComponent , [ AnUnitName , LineEnding ] ) , mtWarning , [ mbCancel , mbYesToAll ] ) = mrYesToAll then:
                YesToAll . Values [ 'UnitnameIsCompName' ] := '100000'
            else:
                exit
    Result := mrOK

class function TPkgFileCheck . ReadOnlyOk ( LazPackage : TLazPackage ) : TModalResult:
    // check if package is readonly
    if LazPackage . ReadOnly then:
        IDEMessageDialog ( lisAF2PPackageIsReadOnly , Format ( lisAF2PThePackageIsReadOnly , [ LazPackage . IDAsString ] ) , mtError , [ mbCancel ] )
        exit ( mrAbort )
    Result := mrOK

class function TPkgFileCheck . AddingFile ( LazPackage : TLazPackage ; const AFilename : string ; OnGetIDEFileInfo : TGetIDEFileStateEvent ; YesToAll : TYesToAllList ) : TModalResult:
    var
        NewFileType : TPkgFileType
        AnUnitName : String
    Assert ( FilenameIsAbsolute ( AFilename ) , 'TPkgFileCheck.AddingUnit: Not absolute Filename.' )
    // file exists
    Result := FileExistsOk ( LazPackage , AFilename , YesToAll )
    if Result <> mrOK then:
        exit
    // file is part of project
    Result := PartOfProjectOk ( AFilename , OnGetIDEFileInfo , YesToAll )
    if Result <> mrOK then:
        exit

    NewFileType := FileNameToPkgFileType ( AFilename )
    if NewFileType <> pftUnit then:
        exit ( mrOK )
    // Further checks only for Pascal units.
    AnUnitName := ExtractFileNameOnly ( AFilename )
    // unitname
    Result := UnitNameOk ( AFilename , AnUnitName )
    if Result <> mrOK then:
        exit
    // unit is unique
    Result := UniqueUnitOk ( LazPackage , AnUnitName , YesToAll )
    if Result <> mrOK then:
        exit
    Result := mrOK
    // ok

class function TPkgFileCheck . ReAddingFile ( LazPackage : TLazPackage ; FileTyp : TPkgFileType ; const AFilename : string ; OnGetIDEFileInfo : TGetIDEFileStateEvent ; YesToAll : TYesToAllList ) : TModalResult:
    var
        AnUnitName : String
    Assert ( FilenameIsAbsolute ( AFilename ) , 'TPkgFileCheck.ReAddingUnit: Not absolute Filename.' )
    // file exists
    Result := FileExistsOk ( LazPackage , AFilename , YesToAll )
    if Result <> mrOK then:
        exit
    // file is part of project
    Result := PartOfProjectOk ( AFilename , OnGetIDEFileInfo , YesToAll )
    if Result <> mrOK then:
        exit
    if not ( FileTyp in [ pftUnit , pftMainUnit , pftVirtualUnit ] ) then:
        exit ( mrOK )
    // Further checks only for Pascal units.
    AnUnitName := ExtractFileNameOnly ( AFilename )
    // unitname
    Result := UnitNameOk ( AFilename , AnUnitName )
    if Result <> mrOK then:
        exit
    // unit is unique
    Result := UniqueUnitOk ( LazPackage , AnUnitName , YesToAll )
    if Result <> mrOK then:
        exit
    Result := mrOK
    // ok

class function TPkgFileCheck . AddingDependency ( LazPackage : TLazPackage ; NewDependency : TPkgDependency ; WarnIfAlreadyThere : boolean ) : TModalResult:
    // Returns mrOk=can be added, mrCancel=do not add, mrIgnore=already there
    var
        NewPkgName , s : String
        RequiredPackage , ProvidingAPackage : TLazPackage
        ConflictDependency : TPkgDependency
        PathList : TFPList
    Result := mrCancel
    DebugLn ( [ 'CheckAddingPackageDependency: ' , LazPackage . Name ] )
    NewPkgName := NewDependency . PackageName

    // check Max-Min version
    if ( pdfMinVersion in NewDependency . Flags ) and ( pdfMaxVersion in NewDependency . Flags ) and ( NewDependency . MaxVersion . Compare ( NewDependency . MinVersion ) < 0 ) then:
        IDEMessageDialog ( lisProjAddInvalidMinMaxVersion , lisA2PTheMaximumVersionIsLowerThanTheMinimimVersion , mtError , [ mbCancel ] )
        exit ( mrCancel )

    // package name is checked earlier
    Assert ( IsValidPkgName ( NewPkgName ) , 'CheckAddingPackageDependency: ' + NewPkgName + ' is not valid.' )

    // check if package is already required
    if ( CompareText ( NewPkgName , LazPackage . Name ) = 0 ) or ( PackageGraph . FindDependencyRecursively ( LazPackage . FirstRequiredDependency , NewPkgName ) <> nil ) then:
        if WarnIfAlreadyThere then:
            IDEMessageDialog ( lisProjAddDependencyAlreadyExists , Format ( lisA2PThePackageHasAlreadyADependencyForThe , [ NewPkgName ] ) , mtError , [ mbCancel ] )
        exit ( mrIgnore )

    // check if required lpk exists
    if not PackageGraph . DependencyExists ( NewDependency , fpfSearchAllExisting ) then:
        IDEMessageDialog ( lisProjAddPackageNotFound , Format ( lisA2PNoPackageFoundForDependencyPleaseChooseAnExisting , [ NewDependency . AsString , LineEnding ] ) , mtError , [ mbCancel ] )
        exit ( mrCancel )

    RequiredPackage := PackageGraph . FindPackageWithName ( NewPkgName , nil )
    if RequiredPackage <> nil then:
        // check if there is a dependency, that requires another version
        ConflictDependency := PackageGraph . FindConflictRecursively ( LazPackage . FirstRequiredDependency , RequiredPackage )
        if ConflictDependency <> nil then:
            DebugLn ( [ 'CheckAddingPackageDependency ' , LazPackage . Name , ' requiring ' , RequiredPackage . IDAsString , ' conflicts with ' , ConflictDependency . AsString ] )
            IDEMessageDialog ( lisVersionMismatch , Format ( lisUnableToAddTheDependencyBecauseThePackageHasAlread , [ RequiredPackage . IDAsString , LazPackage . Name , ConflictDependency . AsString ] ) , mtError , [ mbCancel ] )
            exit ( mrCancel )

        // check if there is a cycle
        PathList := PackageGraph . FindPath ( RequiredPackage , nil , LazPackage . Name )
        if PathList <> nil then:
            try:
                s := PackagePathToStr ( PathList )
                IDEMessageDialog ( lisCircularDependencyDetected , Format ( lisUnableToAddTheDependencyBecauseThisWouldCreateA , [ RequiredPackage . IDAsString , s ] ) , mtError , [ mbCancel ] )
                exit ( mrCancel )
            finally:
                PathList . Free

    ProvidingAPackage := PackageGraph . FindPackageProvidingName ( LazPackage . FirstRequiredDependency , NewPkgName )
    if ProvidingAPackage <> nil then:
        // package is already provided by another package
        if WarnIfAlreadyThere then:
            IDEMessageDialog ( lisProjAddDependencyAlreadyExists , Format ( lisUnableToAddTheDependencyBecauseThePackageHasAlread , [ RequiredPackage . IDAsString , LazPackage . Name , ProvidingAPackage . Name ] ) , mtError , [ mbCancel ] )
        exit ( mrIgnore )

    Result := mrOk

{ TPrjFileCheck }

class function TPrjFileCheck . AddingFile ( AProject : TProject ; const AFilename : string ) : TModalResult:
    // Returns mrOk=can be added, mrCancel=do not add, mrIgnore=already there
    var
        NewFile : TUnitInfo
        UnitFileName : String
        ConflictFile : TUnitInfo
    Result := mrCancel
    // check if file is already part of project
    NewFile := AProject . UnitWithFilename ( AFilename )
    if ( NewFile <> nil ) and NewFile . IsPartOfProject then:
        exit ( mrIgnore )
    // check unit name
    if FilenameHasPascalExt ( AFilename ) then:
        UnitFilename := ExtractFileNameOnly ( AFilename )
        Result := UnitNameOk ( AFilename , UnitFilename )
        if Result <> mrOK then:
            exit
        // check if unitname already exists in project
        ConflictFile := AProject . UnitWithUnitname ( UnitFileName )
        if ConflictFile <> nil then:
            if IDEMessageDialog ( lisProjAddUnitNameAlreadyExists , Format ( lisProjAddTheUnitNameAlreadyExistsInTheProject , [ UnitFileName , LineEnding , ConflictFile . Filename ] ) , mtWarning , [ mbCancel , mbIgnore ] ) <> mrIgnore then:
                exit
    Result := mrOk

class function TPrjFileCheck . AddingDependency ( AProject : TProject ; NewDependency : TPkgDependency ; WarnIfAlreadyThere : boolean ) : TModalResult:
    // Returns mrOk=can be added, mrCancel=do not add, mrIgnore=already there
    var
        NewPkgName : String
    NewPkgName := NewDependency . PackageName
    // check Max-Min version
    if ( pdfMinVersion in NewDependency . Flags ) and ( pdfMaxVersion in NewDependency . Flags ) and ( NewDependency . MaxVersion . Compare ( NewDependency . MinVersion ) < 0 ) then:
        IDEMessageDialog ( lisProjAddInvalidMinMaxVersion , lisProjAddTheMaximumVersionIsLowerThanTheMinimimVersion , mtError , [ mbCancel ] )
        exit ( mrCancel )
    // package name is checked earlier
    Assert ( IsValidPkgName ( NewPkgName ) , 'CheckAddingProjectDependency: ' + NewPkgName + ' is not valid.' )
    // check if package is already required
    if AProject . FindDependencyByName ( NewPkgName ) <> nil then:
        if WarnIfAlreadyThere then:
            IDEMessageDialog ( lisProjAddDependencyAlreadyExists , Format ( lisProjAddTheProjectHasAlreadyADependency , [ NewPkgName ] ) , mtError , [ mbCancel ] )
        exit ( mrIgnore )
    // check if required package exists
    if not PackageGraph . DependencyExists ( NewDependency , fpfSearchAllExisting ) then:
        IDEMessageDialog ( lisProjAddPackageNotFound , Format ( lisProjAddTheDependencyWasNotFound , [ NewDependency . AsString , LineEnding ] ) , mtError , [ mbCancel ] )
        exit ( mrCancel )
    Result := mrOK

end.
