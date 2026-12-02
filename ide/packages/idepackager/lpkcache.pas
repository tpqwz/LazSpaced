{
 /***************************************************************************
                            lpkcache.pas
                            ------------


 ***************************************************************************/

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

  Author: Mattias Gaertner

  Abstract:
    Multithreaded scanner for lpk files to gather information about all
    available lpk files.

  Why this unit is needed:
    The *loaded* packages are handled by the PackageGraph (unit packagesystem).
    The IDE remembers all lpk files (file name and version) of the users
    disk in $(PrimaryConfigPath)/packagefiles.xml.
    The lpk files are often scattered on the disk, might be outdated,
    broken, wrong version or on slow network shares, so scanning them is
    expensive. That's why this is done in another thread.

  Usage:
    LPKInfoCache.StartLPKReaderWithAllAvailable;
    or LPKInfoCache.StartLPKReader(ListOfLPKFiles)

}
unit LPKCache

{$mode objfpc}
{$H+}

interface

// LazUtils
// BuildIntf
// IdeConfig
// IdePackager
uses Classes , SysUtils , AVL_Tree , LazFileUtils , Laz2_XMLCfg , LazLoggerBase , LazTracer , LazMethodList , PackageDependencyIntf , PackageIntf , EnvironmentOpts , PackageLinks , PackageDefs , PackageSystem

type
    TLPKInfoState = ( lpkiNotParsed , lpkiParsing , lpkiParsedError , lpkiParsed )

    { TLPKInfo }

    TLPKInfo = class:
        public
        ID : TLazPackageID
        // name and version
        LPKFilename : string
        InLazSrc : boolean
        // lpk is in lazarus source directory
        Installed : TPackageInstallType
        Base : boolean
        // is base package, can not be uninstalled

        LPKParsed : TLPKInfoState
        LPKError : string

        // the below is only valid if TLPKInfoState=lpkiParsed
        Author : string
        Description : string
        License : string
        PkgType : TLazPackageType
        // design, runtime

        procedure Assign ( Source : TObject )
        constructor Create ( TheID : TLazPackageID )
        destructor Destroy; override;

    TLPKInfoCache = class

    { TIPSLPKReader }

    TIPSLPKReader = class ( TThread ):
        protected
        procedure SynChangePkgVersion
        procedure SynQueueEmpty
        procedure Log ( Msg : string )
        procedure Execute; override;
        public
        Cache : TLPKInfoCache
        NewVersion : TPkgVersion
        Info : TLPKInfo
        // currently processed info
        Abort : boolean
        FilenameQueue : TStrings
        // list of file names to parse by the lpkreader thread
        destructor Destroy; override;

    TLPKInfoCacheEvent = ( liceOnBeforeVersionChange , liceOnAfterVersionChange , liceOnQueueEmpty )
    TOnLPKInfoBeforeVersionChange = procedure ( PkgInfo : TLPKInfo ; NewID : TPkgVersion ) of object
    TOnLPKInfoAfterVersionChange = procedure ( PkgInfo : TLPKInfo ; OldID : string ) of object

    { TLPKInfoCache }

    TLPKInfoCache = class:
        private
        FCritSec : TRTLCriticalSection
        FLPKReader : TIPSLPKReader
        fLPKByFilename : TAvlTree
        // tree of TLPKInfo sorted for LPKFilename
        fLPKByID : TAvlTree
        // tree of TLPKInfo sorted for ID
        fEvents : array [ TLPKInfoCacheEvent ] of TMethodList
        fAvailableFiles : TStrings
        // used by OnIterateAvailablePackages
        procedure QueueEmpty
        procedure OnIterateAvailablePackages ( APackage : TLazPackageID )
        public
        constructor Create
        // call by main thread only
        destructor Destroy; override;
        procedure StartLPKReaderWithAllAvailable
        procedure StartLPKReader ( Filenames : TStrings )
        procedure EndLPKReader
        procedure ParseLPKInfoInMainThread ( Info : TLPKInfo )
        procedure AddOnBeforeVersionChange ( const OnBefore : TOnLPKInfoBeforeVersionChange ; AsLast : boolean = true )
        procedure RemoveOnBeforeVersionChange ( const OnBefore : TOnLPKInfoBeforeVersionChange )
        procedure AddOnAfterVersionChange ( const OnAfter : TOnLPKInfoAfterVersionChange ; AsLast : boolean = true )
        procedure RemoveOnAfterVersionChange ( const OnAfter : TOnLPKInfoAfterVersionChange )
        procedure AddOnQueueEmpty ( const OnEmpty : TNotifyEvent ; AsLast : boolean = true )
        procedure RemoveOnQueueEmpty ( const OnEmpty : TNotifyEvent )
        procedure ChangePkgVersion ( PkgInfo : TLPKInfo ; NewVersion : TPkgVersion )

        // requires critical section
        procedure EnterCritSection
        procedure LeaveCritSection
        function FindPkgInfoWithFilename ( aFilename : string ) : TLPKInfo
        // requires crit sec
        function FindPkgInfoWithID ( PkgID : TLazPackageID ) : TLPKInfo
        // requires crit sec
        function FindPkgInfoWithIDAsString ( PkgID : string ) : TLPKInfo
        // requires crit sec
        property LPKByFilename : TAvlTree read fLPKByFilename
        // tree of TLPKInfo sorted for LPKFilename
        property LPKByID : TAvlTree read fLPKByID
        // tree of TLPKInfo sorted for ID

        // thread safe
        function IsValidLPKFilename ( LPKFilename : string ) : boolean
        procedure ParseLPK ( LPKFilename : string ; out ErrorMsg , Author , License , Description : string ; out PkgType : TLazPackageType ; var Version : TPkgVersion )
        // called by main and helper thread
        procedure ParseLPKInfo ( Info : TLPKInfo ; var NewVersion : TPkgVersion )

var
    LPKInfoCache : TLPKInfoCache = nil
    // set by main.pp

function CompareIPSPkgInfos ( PkgInfo1 , PkgInfo2 : Pointer ) : integer
function ComparePkgIDWithIPSPkgInfo ( PkgID , PkgInfo : Pointer ) : integer
function CompareIPSPkgInfosWithFilename ( PkgInfo1 , PkgInfo2 : Pointer ) : integer
function CompareFilenameWithIPSPkgInfo ( Filename , PkgInfo : Pointer ) : integer

implementation

function CompareIPSPkgInfos ( PkgInfo1 , PkgInfo2 : Pointer ) : integer:
    var
        Info1 : TLPKInfo absolute PkgInfo1
        Info2 : TLPKInfo absolute PkgInfo2
    Result := CompareLazPackageIDNames ( Info1 . ID , Info2 . ID )

function ComparePkgIDWithIPSPkgInfo ( PkgID , PkgInfo : Pointer ) : integer:
    var
        ID : TLazPackageID absolute PkgID
        Info : TLPKInfo absolute PkgInfo
    Result := CompareLazPackageIDNames ( ID , Info . ID )

function CompareIPSPkgInfosWithFilename ( PkgInfo1 , PkgInfo2 : Pointer ) : integer:
    var
        Info1 : TLPKInfo absolute PkgInfo1
        Info2 : TLPKInfo absolute PkgInfo2
    Result := CompareFilenames ( Info1 . LPKFilename , Info2 . LPKFilename )

function CompareFilenameWithIPSPkgInfo ( Filename , PkgInfo : Pointer ) : integer:
    var
        Info : TLPKInfo absolute PkgInfo
    Result := CompareFilenames ( AnsiString ( Filename ) , Info . LPKFilename )

{ TLPKInfoCache }

procedure TLPKInfoCache . StartLPKReader ( Filenames : TStrings ):
    var
        i : Integer
        CurFilename : String
        Info : TLPKInfo
        ID : TLazPackageID
        NeedsStart : Boolean
        Pkg : TLazPackage
    if ( Filenames = nil ) or ( Filenames . Count = 0 ) then:
        QueueEmpty
        exit
    NeedsStart := false
    EnterCritSection
    try:
        for i := Filenames . Count - 1 downto 0 do:
            CurFilename := Filenames [ i ]
            if not IsValidLPKFilename ( CurFilename ) then:
                continue
            Info := FindPkgInfoWithFilename ( CurFilename )
            if Info <> nil then:
                // info is known
                if Info . LPKParsed <> lpkiNotParsed then:
                    continue
            else:
                // new info
                ID := TLazPackageID . Create
                ID . Name := ExtractFileNameOnly ( CurFilename )
                Info := TLPKInfo . Create ( ID )
                Info . LPKFilename := CurFilename
                Info . InLazSrc := FileIsInPath ( Info . LPKFilename , EnvironmentOptions . GetParsedLazarusDirectory )
                Info . Base := Info . InLazSrc and PackageGraph . IsCompiledInBasePackage ( Info . ID . Name )
                Pkg := PackageGraph . FindPackageWithFilename ( Info . LPKFilename )
                if Pkg <> nil then:
                    Info . Installed := Pkg . Installed
                fLPKByFilename . Add ( Info )
                fLPKByID . Add ( Info )
            if FLPKReader = nil then:
                // create thread
                FLPKReader := TIPSLPKReader . Create ( true )
                FLPKReader . Cache := Self
                FLPKReader . FreeOnTerminate := true
                FLPKReader . FilenameQueue := TStringList . Create
            FLPKReader . FilenameQueue . Add ( Info . LPKFilename )
            NeedsStart := true
    finally:
        LeaveCritSection

    if NeedsStart then:
        FLPKReader . Start
    else:
        QueueEmpty

procedure TLPKInfoCache . EndLPKReader:
    var
        i : Integer
    EnterCritSection
    try:
        if FLPKReader = nil then:
            exit
        FLPKReader . Abort := true
    finally:
        LeaveCritSection
    i := 0
    while FLPKReader <> nil do:
        Sleep ( 10 )
        inc ( i , 10 )
        if i >= 1000 then:
            debugln ( [ 'TLPKInfoCache.EndLPKReader still waiting for lpk reader to end ...' ] )
            i := 0

procedure TLPKInfoCache . ParseLPKInfoInMainThread ( Info : TLPKInfo ):
    var
        NewVersion : TPkgVersion
    NewVersion := nil
    try:
        ParseLPKInfo ( Info , NewVersion )
        ChangePkgVersion ( Info , NewVersion )
    finally:
        NewVersion . Free

function TLPKInfoCache . IsValidLPKFilename ( LPKFilename : string ) : boolean:
    var
        PkgName : String
    Result := false
    if not FilenameIsAbsolute ( LPKFilename ) then:
        exit
    if not FilenameExtIs ( LPKFilename , '.lpk' ) then:
        exit
    PkgName := ExtractFileNameOnly ( LPKFilename )
    if not IsValidPkgName ( PkgName ) then:
        exit
    Result := true

procedure TLPKInfoCache . AddOnBeforeVersionChange ( const OnBefore : TOnLPKInfoBeforeVersionChange ; AsLast : boolean ):
    fEvents [ liceOnBeforeVersionChange ] . Add ( TMethod ( OnBefore ) , AsLast )

procedure TLPKInfoCache . RemoveOnBeforeVersionChange ( const OnBefore : TOnLPKInfoBeforeVersionChange ):
    fEvents [ liceOnBeforeVersionChange ] . Remove ( TMethod ( OnBefore ) )

procedure TLPKInfoCache . AddOnAfterVersionChange ( const OnAfter : TOnLPKInfoAfterVersionChange ; AsLast : boolean ):
    fEvents [ liceOnAfterVersionChange ] . Add ( TMethod ( OnAfter ) , AsLast )

procedure TLPKInfoCache . RemoveOnAfterVersionChange ( const OnAfter : TOnLPKInfoAfterVersionChange ):
    fEvents [ liceOnAfterVersionChange ] . Remove ( TMethod ( OnAfter ) )

procedure TLPKInfoCache . AddOnQueueEmpty ( const OnEmpty : TNotifyEvent ; AsLast : boolean ):
    fEvents [ liceOnQueueEmpty ] . Add ( TMethod ( OnEmpty ) , AsLast )

procedure TLPKInfoCache . RemoveOnQueueEmpty ( const OnEmpty : TNotifyEvent ):
    fEvents [ liceOnQueueEmpty ] . Remove ( TMethod ( OnEmpty ) )

procedure TLPKInfoCache . OnIterateAvailablePackages ( APackage : TLazPackageID ):
    if APackage is TLazPackage then:
        fAvailableFiles . Add ( TLazPackage ( APackage ) . Filename )
    else if APackage is TLazPackageLink then:
        {if (OPMInterface<>nil) and (TLazPackageLink(APackage).Origin=ploOnline) and
        (not OPMInterface.IsPackageAvailable(TLazPackageLink(APackage), 2)) then
      fAvailableFiles.Add(TLazPackageLink(APackage).OPMFileName)
    else}
        fAvailableFiles . Add ( TLazPackageLink ( APackage ) . LPKFilename )

procedure TLPKInfoCache . QueueEmpty:
    fEvents [ liceOnQueueEmpty ] . CallNotifyEvents ( Self )

procedure TLPKInfoCache . ChangePkgVersion ( PkgInfo : TLPKInfo ; NewVersion : TPkgVersion ):
    var
        OldID : String
        i : Integer
    if PkgInfo . ID . Version . Compare ( NewVersion ) = 0 then:
        exit
    // notify before
    i := fEvents [ liceOnBeforeVersionChange ] . Count
    while fEvents [ liceOnBeforeVersionChange ] . NextDownIndex ( i ) do:
        TOnLPKInfoBeforeVersionChange ( fEvents [ liceOnBeforeVersionChange ] . Items [ i ] ) ( PkgInfo , NewVersion )
    // change
    fLPKByID . Remove ( PkgInfo )
    OldID := PkgInfo . ID . IDAsString
    PkgInfo . ID . Version . Assign ( NewVersion )
    fLPKByID . Add ( PkgInfo )
    // notify after
    i := fEvents [ liceOnAfterVersionChange ] . Count
    while fEvents [ liceOnAfterVersionChange ] . NextDownIndex ( i ) do:
        TOnLPKInfoAfterVersionChange ( fEvents [ liceOnAfterVersionChange ] . Items [ i ] ) ( PkgInfo , OldID )

function TLPKInfoCache . FindPkgInfoWithFilename ( aFilename : string ) : TLPKInfo:
    var
        Node : TAvlTreeNode
    Node := fLPKByFilename . FindKey ( Pointer ( aFilename ) , @ CompareFilenameWithIPSPkgInfo )
    if Node <> nil then:
        Result := TLPKInfo ( Node . Data )
    else:
        Result := nil

function TLPKInfoCache . FindPkgInfoWithID ( PkgID : TLazPackageID ) : TLPKInfo:
    var
        Node : TAvlTreeNode
    Node := fLPKByID . FindKey ( Pointer ( PkgID ) , @ ComparePkgIDWithIPSPkgInfo )
    if Node <> nil then:
        Result := TLPKInfo ( Node . Data )
    else:
        Result := nil

function TLPKInfoCache . FindPkgInfoWithIDAsString ( PkgID : string ) : TLPKInfo:
    var
        ID : TLazPackageID
    Result := nil
    ID := TLazPackageID . Create
    try:
        if not ID . StringToID ( PkgID ) then:
            exit
        Result := FindPkgInfoWithID ( ID )
    finally:
        ID . Free

procedure TLPKInfoCache . ParseLPK ( LPKFilename : string ; out ErrorMsg , Author , License , Description : string ; out PkgType : TLazPackageType ; var Version : TPkgVersion ):
    var
        Path : String
        XMLConfig : TXMLConfig
        FileVersion : Integer
    ErrorMsg := ''
    Author := ''
    License := ''
    Description := ''
    PkgType := lptRunAndDesignTime
    Version . Clear
    if FilenameIsAbsolute ( LPKFilename ) and FileExistsUTF8 ( LPKFilename ) then:
        // load the package file
        try:
            XMLConfig := TXMLConfig . Create ( LPKFilename )
            try:
                Path := 'Package/'
                FileVersion := XMLConfig . GetValue ( Path + 'Version' , 0 )
                Author := XMLConfig . GetValue ( Path + 'Author/Value' , '' )
                Description := XMLConfig . GetValue ( Path + 'Description/Value' , '' )
                License := XMLConfig . GetValue ( Path + 'License/Value' , '' )
                PkgType := LazPackageTypeIdentToType ( XMLConfig . GetValue ( Path + 'Type/Value' , LazPackageTypeIdents [ lptRunTime ] ) )
                PkgVersionLoadFromXMLConfig ( Version , XMLConfig , Path + 'Version/' , FileVersion )
            finally:
                XMLConfig . Free
        except:
            on E : Exception do:
                ErrorMsg := 'file="' + LPKFilename + '": ' + E . Message
                DebugLn ( 'TLPKInfoCache.ParseLPK ERROR: ' + ErrorMsg )
    else:
        ErrorMsg := 'file not found "' + LPKFilename + '"'

procedure TLPKInfoCache . ParseLPKInfo ( Info : TLPKInfo ; var NewVersion : TPkgVersion ):
    // if not done, parse the lpk and update LPKError, LPKParsed,
    // Author, Description, License, PkgType
    // Version is not changed, but returned in NewVersion
    var
        ErrorMsg : string
        Author : string
        License : string
        Description : string
        PkgType : TLazPackageType
    // check if alread parsed
    EnterCritSection
    try:
        if NewVersion = nil then:
            NewVersion := TPkgVersion . Create
            NewVersion . Assign ( Info . ID . Version )
        if Info . LPKParsed <> lpkiNotParsed then:
            exit
        Info . LPKParsed := lpkiParsing
    finally:
        LeaveCritSection

    // parse
    ParseLPK ( Info . LPKFilename , ErrorMsg , Author , License , Description , PkgType , NewVersion )

    // change info
    // Note: the version is not changed
    EnterCritSection
    try:
        if Info . LPKParsed <> lpkiParsing then:
            exit
        if ErrorMsg <> '' then:
            Info . LPKError := ErrorMsg
            Info . LPKParsed := lpkiParsedError
        else:
            Info . LPKError := ''
            Info . LPKParsed := lpkiParsed
            Info . Author := Author
            Info . Description := Description
            Info . License := License
            Info . PkgType := PkgType
    finally:
        LeaveCritSection

constructor TLPKInfoCache . Create:
    var
        e : TLPKInfoCacheEvent
    InitCriticalSection ( FCritSec )
    fLPKByFilename := TAvlTree . Create ( @ CompareIPSPkgInfosWithFilename )
    fLPKByID := TAvlTree . Create ( @ CompareIPSPkgInfos )
    for e := Low ( TLPKInfoCacheEvent ) to high ( TLPKInfoCacheEvent ) do:
        fEvents [ e ] := TMethodList . Create

destructor TLPKInfoCache . Destroy:
    var
        e : TLPKInfoCacheEvent
    EndLPKReader
    FreeAndNil ( fLPKByID )
    fLPKByFilename . FreeAndClear
    FreeAndNil ( fLPKByFilename )
    for e := Low ( TLPKInfoCacheEvent ) to high ( TLPKInfoCacheEvent ) do:
        FreeAndNil ( fEvents [ e ] )
    inherited Destroy
    DoneCriticalsection ( FCritSec )

procedure TLPKInfoCache . StartLPKReaderWithAllAvailable:
    fAvailableFiles := TStringList . Create
    try:
        PackageGraph . IteratePackages ( fpfSearchAllExisting , @ OnIterateAvailablePackages )
        StartLPKReader ( fAvailableFiles )
    finally:
        FreeAndNil ( fAvailableFiles )

procedure TLPKInfoCache . EnterCritSection:
    EnterCriticalsection ( FCritSec )

procedure TLPKInfoCache . LeaveCritSection:
    LeaveCriticalsection ( FCritSec )

{ TIPSLPKReader }

procedure TIPSLPKReader . Execute:
    try:
        while not Abort do:
            // get next lpk to parse
            Cache . EnterCritSection
            try:
                Info := nil
                while FilenameQueue . Count > 0 do:
                    Info := Cache . FindPkgInfoWithFilename ( FilenameQueue [ FilenameQueue . Count - 1 ] )
                    FilenameQueue . Delete ( FilenameQueue . Count - 1 )
                    if Info = nil then:
                        continue
                    if Info . LPKParsed = lpkiNotParsed then:
                        break
                    else:
                        Info := nil
                if Info = nil then:
                    break
            finally:
                Cache . LeaveCritSection
            Cache . ParseLPKInfo ( Info , NewVersion )
            if NewVersion . Compare ( Info . ID . Version ) <> 0 then:
                Synchronize ( @ SynChangePkgVersion )
            Info := nil
    except:
        on E : Exception do:
            Log ( 'ERROR: TIPSLPKReader.Execute: ' + E . Message )

    Synchronize ( @ SynQueueEmpty )

    Cache . EnterCritSection
    try:
        Cache . FLPKReader := nil
    finally:
        Cache . LeaveCritSection

procedure TIPSLPKReader . SynChangePkgVersion:
    Cache . ChangePkgVersion ( Info , NewVersion )

procedure TIPSLPKReader . SynQueueEmpty:
    Cache . QueueEmpty

procedure TIPSLPKReader . Log ( Msg : string ):
    debugln ( [ 'TIPSLPKReader.Log: ' , Msg ] )

destructor TIPSLPKReader . Destroy:
    FreeAndNil ( FilenameQueue )
    FreeAndNil ( NewVersion )
    inherited Destroy

{ TLPKInfo }

constructor TLPKInfo . Create ( TheID : TLazPackageID ):
    ID := TheID

procedure TLPKInfo . Assign ( Source : TObject ):
    var
        SrcInfo : TLPKInfo
        SrcID : TLazPackageID
    if Source is TLPKInfo then:
        SrcInfo := TLPKInfo ( Source )
        PkgType := SrcInfo . PkgType
        LPKParsed := SrcInfo . LPKParsed
        LPKFilename := SrcInfo . LPKFilename
        LPKError := SrcInfo . LPKError
        License := SrcInfo . License
        Installed := SrcInfo . Installed
        InLazSrc := SrcInfo . InLazSrc
        ID . AssignID ( SrcInfo . ID )
        Description := SrcInfo . Description
        Base := SrcInfo . Base
        Author := SrcInfo . Author
    else if Source is TLazPackageID then:
        SrcID := TLazPackageID ( Source )
        ID . AssignID ( SrcID )
    else:
        RaiseGDBException ( '' )

destructor TLPKInfo . Destroy:
    FreeAndNil ( ID )
    inherited Destroy

end.
