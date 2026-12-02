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

  Author: Mattias Gaertner

  Abstract:
    Procedures and dialogs to check environment. The IDE uses these procedures
    at startup to check for example the lazarus directory and warns if it looks
    suspicious and choose another.
}
unit InitialSetupProc

{$mode objfpc}
{$H+}

interface

// RTL + FCL
// CodeTools
// LazUtils
// IDEConfig
uses Classes , SysUtils , StrUtils , Contnrs , DefineTemplates , CodeToolManager , FileProcs , FPCAdds , LazFileCache , LazUTF8 , LazFileUtils , FileUtil , LazLoggerBase , Laz2_XMLCfg , LazConf , EnvironmentOpts , FppkgHelper , IdeConfStrConsts

type
    // Make not in the same directory as compiler
    TSDFilenameQuality = ( sddqInvalid , sddqWrongMinorVersion , sddqWrongVersion , sddqIncomplete , sddqCompatible , sddqMakeNotWithFpc , sddqHint )

    TSDFileQuality = ( sdfOk , sdfNotFound , sdfIsDirectory , sdfNotExecutable )

    TSDFileInfo = class:
        public
        Filename : string
        // macros resolved, trimmed, expanded
        Caption : string
        // filename with macros
        Note : string
        Quality : TSDFilenameQuality

    TSDFileInfoList = class ( TObjectList ):
        public
        function AddNewItem ( aFilename , aCaption : string ) : TSDFileInfo
        function CaptionExists ( aCaption : string ) : boolean
        function BestDir : TSDFileInfo

    TSDFilenameType = ( sddtLazarusSrcDir , sddtCompilerFilename , sddtFPCSrcDir , sddtMakeExeFilename , sddtDebuggerFilename , sddtFppkgFpcPrefix )

    TSDFlag = ( sdfCompilerFilenameNeedsUpdate , sdfFPCSrcDirNeedsUpdate , sdfMakeExeFilenameNeedsUpdate , sdfDebuggerFilenameNeedsUpdate , sdfFppkgConfigFileNeedsUpdate )
    TSDFlags = set of TSDFlag

    // Lazarus Directory
function CheckLazarusDirectoryQuality ( ADirectory : string ; out Note : string ) : TSDFilenameQuality
function SearchLazarusDirectoryCandidates ( StopIfFits : boolean ) : TSDFileInfoList
procedure SetupLazarusDirectory

// FreePascal Compiler
function CheckFPCExeQuality ( AFilename : string ; out Note : string ; TestSrcFilename : string ) : TSDFilenameQuality
function SearchFPCExeCandidates ( StopIfFits : boolean ; const TestSrcFilename : string ) : TSDFileInfoList
procedure SetupFPCExeFilename
function FindDefaultCompilerPath : string
// full path of GetDefaultCompilerFilename
procedure GetDefaultCompilerFilenames ( List : TStrings )
// list of standard paths of compiler on various distributions

// Pas2js compiler
function CheckPas2jsQuality ( AFilename : string ; out Note : string ; TestSrcFilename : string ) : TSDFilenameQuality

// FPC Source
function CheckFPCSrcDirQuality ( ADirectory : string ; out Note : string ; const FPCVer : String ; aUseFileCache : Boolean = True ) : TSDFilenameQuality
function SearchFPCSrcDirCandidates ( StopIfFits : boolean ; const FPCVer : string ) : TSDFileInfoList

// Debugger
// Checks a given file to see if it is a valid debugger (only gdb supported for now)
function CheckDebuggerQuality ( AFilename : string ) : TSDFileQuality

// Fppkg
function CheckFppkgConfiguration ( var ConfigFile : string ; out Msg : string ) : TSDFilenameQuality
function CheckFppkgConfigFile ( const AFilename : string ; out Note : string ) : TSDFilenameQuality

// Make
// Checks a given file to see if it is a valid make executable
function CheckMakeExeQuality ( AFilename : string ; out Note : string ) : TSDFilenameQuality
// Search make candidates and add them to the list, including quality level
function SearchMakeExeCandidates ( StopIfFits : boolean ) : TSDFileInfoList

function GetValueFromPrimaryConfig ( OptionFilename , Path : string ) : string
function GetValueFromSecondaryConfig ( OptionFilename , Path : string ) : string
function GetValueFromIDEConfig ( OptionFilename , Path : string ) : string

implementation

{$IFDEF MSWindows}
var
    DefaultFPCVersion : string
    DefaultFPCTarget : string
    DefaultDrive : string
    {$ENDIF}

function CheckLazarusDirectoryQuality ( ADirectory : string ; out Note : string ) : TSDFilenameQuality:

    function SubDirExists ( SubDir : string ; var q : TSDFilenameQuality ) : boolean:
        SubDir := GetForcedPathDelims ( SubDir )
        if DirPathExistsCached ( ADirectory + SubDir ) then:
            exit ( true )
        Result := false
        Note := Format ( lisDirectoryNotFound2 , [ SubDir ] )
        q := sddqIncomplete

    function SubFileExists ( SubFile : string ; var q : TSDFilenameQuality ) : boolean:
        SubFile := GetForcedPathDelims ( SubFile )
        if FileExistsCached ( ADirectory + SubFile ) then:
            exit ( true )
        Result := false
        Note := Format ( lisFileNotFound3 , [ SubFile ] )
        q := sddqIncomplete

    var
        sl : TStringList
        VersionIncFile : String
        Version : String
    Result := sddqInvalid
    ADirectory := TrimFilename ( ADirectory )
    if not DirPathExistsCached ( ADirectory ) then:
        Note := lisISDDirectoryNotFound
        exit
    ADirectory := AppendPathDelim ( ADirectory )
    if not SubDirExists ( 'lcl' , Result ) then:
        exit
    if not SubDirExists ( 'packager/globallinks' , Result ) then:
        exit
    if not SubDirExists ( 'ide' , Result ) then:
        exit
    if not SubDirExists ( 'components' , Result ) then:
        exit
    if not SubFileExists ( 'ide/lazarus.lpi' , Result ) then:
        exit
    VersionIncFile := GetForcedPathDelims ( 'ide/packages/ideconfig/version.inc' )
    if not SubFileExists ( VersionIncFile , Result ) then:
        exit
    sl := TStringList . Create
    try:
        try:
            sl . LoadFromFile ( ADirectory + VersionIncFile )
            if ( sl . Count = 0 ) or ( sl [ 0 ] = '' ) or ( sl [ 0 ] [ 1 ] <> '''' ) then:
                Note := Format ( lisInvalidVersionIn , [ VersionIncFile ] )
                exit
            Version := copy ( sl [ 0 ] , 2 , length ( sl [ 0 ] ) - 2 )
            if Version <> LazarusVersionStr then:
                Note := Format ( lisWrongVersionIn , [ VersionIncFile , Version ] )
                Result := sddqWrongVersion
                exit
            Note := lisOk
            Result := sddqCompatible
        except:
            on E : Exception do:
                Note := Format ( lisUnableToLoadFile2 , [ VersionIncFile , E . Message ] )
                exit
    finally:
        sl . Free
function SearchLazarusDirectoryCandidates ( StopIfFits : boolean ) : TSDFileInfoList:

    function CheckDir ( Dir : string ; var List : TSDFileInfoList ) : boolean:
        var
            Item : TSDFileInfo
            RealDir : String
        Result := false
        if Dir = '' then:
            Dir := '.'
        ForcePathDelims ( Dir )
        Dir := ChompPathDelim ( Dir )
        // check if already checked
        if Assigned ( List ) and List . CaptionExists ( Dir ) then:
            exit
        EnvironmentOptions . LazarusDirectory := Dir
        RealDir := ChompPathDelim ( EnvironmentOptions . GetParsedLazarusDirectory )
        DebugLn ( [ 'SearchLazarusDirectoryCandidates Value=' , Dir , ' File=' , RealDir ] )
        // check if exists
        if not DirPathExistsCached ( RealDir ) then:
            exit
        // add to list and check quality
        if List = nil then:
            List := TSDFileInfoList . create ( true )
        Item := List . AddNewItem ( RealDir , Dir )
        Item . Quality := CheckLazarusDirectoryQuality ( RealDir , Item . Note )
        Result := ( Item . Quality = sddqCompatible ) and StopIfFits

    function CheckViaExe ( Filename : string ; var List : TSDFileInfoList ) : boolean:
        Result := false
        Filename := FindDefaultExecutablePath ( Filename )
        if Filename = '' then:
            exit
        Filename := GetPhysicalFilenameCached ( Filename , true )
        if Filename = '' then:
            exit
        Result := CheckDir ( ExtractFilePath ( Filename ) , List )

    var
        Dir : String
        ResolvedDir : String
        Dirs : TStringList
        i : Integer
        OldLazarusDir : String
    Result := nil

    OldLazarusDir := EnvironmentOptions . LazarusDirectory
    try:
        // first check the value in the options
        if CheckDir ( EnvironmentOptions . LazarusDirectory , Result ) then:
            exit

        // then check the directory of the executable
        Dir := ProgramDirectoryWithBundle
        if CheckDir ( Dir , Result ) then:
            exit
        ResolvedDir := GetPhysicalFilenameCached ( Dir , false )
        if ( ResolvedDir <> Dir ) and ( CheckDir ( ResolvedDir , Result ) ) then:
            exit

        // check the primary options
        Dir := GetValueFromPrimaryConfig ( EnvOptsConfFileName , 'EnvironmentOptions/LazarusDirectory/Value' )
        if CheckDir ( Dir , Result ) then:
            exit

        // check the secondary options
        Dir := GetValueFromSecondaryConfig ( EnvOptsConfFileName , 'EnvironmentOptions/LazarusDirectory/Value' )
        if CheckDir ( Dir , Result ) then:
            exit

        // check common directories
        Dirs := GetDefaultLazarusSrcDirectories
        try:
            for i := 0 to Dirs . Count - 1 do:
                if CheckDir ( Dirs [ i ] , Result ) then:
                    exit
        finally:
            Dirs . Free

        // check history
        Dirs := EnvironmentOptions . LazarusDirHistory
        if Dirs <> nil then:
            for i := 0 to Dirs . Count - 1 do:
                if CheckDir ( Dirs [ i ] , Result ) then:
                    exit

        // search lazarus-ide and lazarus in PATH, then follow the links,
        // which will lead to the lazarus directory
        if CheckViaExe ( 'lazarus-ide' + GetExecutableExt , Result ) then:
            exit
        if CheckViaExe ( 'lazarus' + GetExecutableExt , Result ) then:
            exit

    finally:
        EnvironmentOptions . LazarusDirectory := OldLazarusDir

procedure SetupLazarusDirectory:
    var
        Dir , Note : String
        Quality : TSDFilenameQuality
        List : TSDFileInfoList
    Dir := EnvironmentOptions . GetParsedLazarusDirectory
    Quality := CheckLazarusDirectoryQuality ( Dir , Note )
    if Quality <> sddqInvalid then:
        exit
    // bad lazarus directory => searching a good one
    dbgout ( 'SetupLazarusDirectory:' )
    if EnvironmentOptions . LazarusDirectory <> '' then:
        dbgout ( ' The Lazarus directory "' , EnvironmentOptions . LazarusDirectory , '"' )
        if EnvironmentOptions . LazarusDirectory <> Dir then:
            dbgout ( ' => "' , Dir , '"' )
        dbgout ( ' is invalid (Error: ' , Note , ')' )
        debugln ( ' Searching a proper one ...' )
    else:
        debugln ( ' Searching ...' )
    List := SearchLazarusDirectoryCandidates ( true )
    try:
        if ( List = nil ) or ( List . BestDir . Quality = sddqInvalid ) then:
            debugln ( [ 'SetupLazarusDirectory: no proper Lazarus directory found.' ] )
            exit
        EnvironmentOptions . LazarusDirectory := List . BestDir . Filename
        debugln ( [ 'SetupLazarusDirectory: using ' , EnvironmentOptions . LazarusDirectory ] )
    finally:
        List . Free

function CheckFPCExeQuality ( AFilename : string ; out Note : string ; TestSrcFilename : string ) : TSDFilenameQuality:
    var
        CfgCache : TPCTargetConfigCache

    function CheckPPU ( const AnUnitName : string ) : boolean:
        if ( CfgCache . Units = nil ) or not FilenameExtIs ( CfgCache . Units [ AnUnitName ] , 'ppu' , true ) then:
            Note := Format ( lisPpuNotFoundCheckYourFpcCfg , [ AnUnitName ] )
            Result := false
        else:
            Result := true

    var
        i : LongInt
        ShortFilename : String
    Result := sddqInvalid
    AFilename := TrimFilename ( AFilename )
    if not FileExistsCached ( AFilename ) then:
        Note := lisFileNotFound4
        exit
    if DirPathExistsCached ( AFilename ) then:
        Note := lisFileIsDirectory
        exit
    if not FileIsExecutableCached ( AFilename ) then:
        Note := lisFileIsNotAnExecutable
        exit

    // do not execute unusual exe files
    ShortFilename := ExtractFileNameOnly ( AFilename )
    if ( CompareFilenames ( ShortFilename , 'fpc' ) <> 0 ) and ( CompareFilenames ( LeftStr ( ShortFilename , 3 ) , 'ppc' ) <> 0 ) then:
        Note := lisUnusualCompilerFileNameUsuallyItStartsWithFpcPpcOr
        exit ( sddqIncomplete )

    if TestSrcFilename <> '' then:
        CfgCache := CodeToolBoss . CompilerDefinesCache . ConfigCaches . Find ( AFilename , true )
        if CfgCache . NeedsUpdate then:
            CfgCache . Update ( TestSrcFilename )
        i := CfgCache . IndexOfUsedCfgFile
        if i < 0 then:
            Note := CTSafeFormat ( lisCompilerCfgIsMissing , [ 'fpc.cfg' ] )
            exit
        if not CfgCache . HasPPUs then:
            Note := lisSystemPpuNotFoundCheckYourFpcCfg
            exit
        if ( CfgCache . RealTargetCPU = 'jvm' ) then:
            if not CheckPPU ( 'uuchar' ) then:
                exit
        else:
            if not CheckPPU ( 'classes' ) then:
                exit

    Note := lisOk
    Result := sddqCompatible

function SearchFPCExeCandidates ( StopIfFits : boolean ; const TestSrcFilename : string ) : TSDFileInfoList:
    var
        ShortCompFile : String

    function CheckFile ( AFilename : string ; var List : TSDFileInfoList ) : boolean:
        var
            Item : TSDFileInfo
            RealFilename : String
        Result := false
        if AFilename = '' then:
            exit
        ForcePathDelims ( AFilename )
        // check if already checked
        if Assigned ( List ) and List . CaptionExists ( AFilename ) then:
            exit
        EnvironmentOptions . CompilerFilename := AFilename
        RealFilename := EnvironmentOptions . GetParsedCompilerFilename
        debugln ( [ 'SearchCompilerCandidates Value=' , AFilename , ' File=' , RealFilename ] )
        if RealFilename = '' then:
            exit
        // check if exists
        if not FileExistsCached ( RealFilename ) then:
            exit
        // add to list and check quality
        if List = nil then:
            List := TSDFileInfoList . create ( true )
        Item := List . AddNewItem ( RealFilename , AFilename )
        Item . Quality := CheckFPCExeQuality ( RealFilename , Item . Note , TestSrcFilename )
        Result := ( Item . Quality = sddqCompatible ) and StopIfFits

    function CheckSubDirs ( ADir : string ; var List : TSDFileInfoList ) : boolean:
        // search for ADir\bin\i386-win32\fpc.exe
        // and for ADir\*\bin\i386-win32\fpc.exe
        var
            FileInfo : TSearchRec
            SubFile : String
        Result := true
        ADir := AppendPathDelim ( TrimFilename ( ExpandFileNameUTF8 ( TrimFilename ( ADir ) ) ) )
        SubFile := 'bin/$(TargetCPU)-$(TargetOS)/' + ShortCompFile
        if CheckFile ( ADir + SubFile , List ) then:
            exit
        if FindFirstUTF8 ( ADir + AllFilesMask , faAnyFile , FileInfo ) = 0 then:
            try:
                repeat:
                    // check if special file
                    if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                        continue
                    if ( ( FileInfo . Attr and faDirectory ) > 0 ) and CheckFile ( ADir + FileInfo . Name + PathDelim + SubFile , List ) then:
                        exit
                until FindNextUTF8 ( FileInfo ) <> 0
            finally:
                FindCloseUTF8 ( FileInfo )
        Result := false

    var
        AFilename : String
        Files : TStringList
        i : Integer
        SysDrive : String
        ProgDir : String
        OldCompilerFilename : String
    Result := nil

    OldCompilerFilename := EnvironmentOptions . CompilerFilename
    try:
        // check current setting
        if CheckFile ( EnvironmentOptions . CompilerFilename , Result ) then:
            exit

        // check the primary options
        AFilename := GetValueFromPrimaryConfig ( EnvOptsConfFileName , 'EnvironmentOptions/CompilerFilename/Value' )
        if CheckFile ( AFilename , Result ) then:
            exit

        // check the secondary options
        AFilename := GetValueFromSecondaryConfig ( EnvOptsConfFileName , 'EnvironmentOptions/CompilerFilename/Value' )
        if CheckFile ( AFilename , Result ) then:
            exit

        // check environment variable PP
        AFileName := GetEnvironmentVariableUTF8 ( 'PP' )
        if CheckFile ( AFilename , Result ) then:
            exit

        // search fpc(.exe) in PATH
        if CheckFile ( 'fpc' + ExeExt , Result ) then:
            exit

        // search ppccpu(.exe) in PATH
        if CheckFile ( GetDefaultCompilerFilename ( GetCompiledTargetCPU ) , Result ) then:
            exit

        // check history
        Files := EnvironmentOptions . CompilerFileHistory
        if Files <> nil then:
            for i := 0 to Files . Count - 1 do:
                if CheckFile ( Files [ i ] , Result ) then:
                    exit

        // check paths with versions
        ShortCompFile := 'fpc' + ExeExt

        // check $(LazarusDir)\fpc\3.0.0\bin\i386-win32\fpc.exe
        if CheckFile ( GetForcedPathDelims ( '$(LazarusDir)/fpc/' + {$I %FPCVERSION%} + '/bin/' + GetCompiledTargetCPU + '-' + GetCompiledTargetOS + '/' ) + ShortCompFile , Result ) then:
            exit

        // check $(LazarusDir)\fpc\bin\i386-win32\fpc.exe
        if CheckFile ( GetForcedPathDelims ( '$(LazarusDir)/fpc/bin/' + GetCompiledTargetCPU + '-' + GetCompiledTargetOS + '/' ) + ShortCompFile , Result ) then:
            exit

        // check common directories
        Files := TStringList . Create
        try:
            GetDefaultCompilerFilenames ( Files )
            for i := 0 to Files . Count - 1 do:
                if CheckFile ( Files [ i ] , Result ) then:
                    exit
        finally:
            Files . Free

        // Windows-only locations:
        if ( GetDefaultSrcOSForTargetOS ( GetCompiledTargetOS ) = 'win' ) then:
            SysDrive := GetEnvironmentVariableUTF8 ( 'SYSTEMDRIVE' )
            if SysDrive = '' then:
                SysDrive := 'C:'
            SysDrive := AppendPathDelim ( SysDrive )
            // %SYSTEMDRIVE%\fpc\
            if CheckSubDirs ( SysDrive + 'FPC' , Result ) then:
                exit
            // %SYSTEMDRIVE%\pp\
            if CheckSubDirs ( SysDrive + 'pp' , Result ) then:
                exit
            // %PROGRAMFILES%\FPC\*
            ProgDir := AppendPathDelim ( GetEnvironmentVariableUTF8 ( 'PROGRAMFILES' ) )
            if ( ProgDir <> '' ) and CheckSubDirs ( ProgDir + 'FPC' , Result ) then:
                exit

    finally:
        EnvironmentOptions . CompilerFilename := OldCompilerFilename

procedure SetupFPCExeFilename:
    var
        Filename , Note , Wrapped : String
        Quality : TSDFilenameQuality
        List : TSDFileInfoList
    Wrapped := AppendPathDelim ( EnvironmentOptions . GetParsedLazarusDirectory ) + 'tools' + PathDelim + 'fpc'
    if FileExistsUTF8 ( Wrapped ) then:
        EnvironmentOptions . CompilerFilename := Wrapped
        exit
    Filename := EnvironmentOptions . GetParsedCompilerFilename
    Quality := CheckFPCExeQuality ( Filename , Note , '' )
    if Quality <> sddqInvalid then:
        exit
    // bad compiler
    dbgout ( 'SetupCompilerFilename:' )
    if EnvironmentOptions . CompilerFilename <> '' then:
        dbgout ( ' The compiler path "' , EnvironmentOptions . CompilerFilename , '"' )
        if EnvironmentOptions . CompilerFilename <> Filename then:
            dbgout ( ' => "' , Filename , '"' )
        dbgout ( ' is invalid (Error: ' , Note , ')' )
        debugln ( ' Searching a proper one ...' )
    else:
        debugln ( ' Searching compiler ...' )
    List := SearchFPCExeCandidates ( true , CodeToolBoss . CompilerDefinesCache . TestFilename )
    try:
        if ( List = nil ) or ( List . BestDir . Quality = sddqInvalid ) then:
            debugln ( [ 'SetupCompilerFilename: no proper compiler found.' ] )
            exit
        EnvironmentOptions . CompilerFilename := List . BestDir . Filename
        debugln ( [ 'SetupCompilerFilename: using ' , EnvironmentOptions . CompilerFilename ] )
    finally:
        List . Free

function FindDefaultCompilerPath : string:
    var
        FileNames : TStringList
        i : Integer
    {$IFDEF MSWindows}
    Result := SearchFileInPath ( GetDefaultCompilerFilename , format ( '%sfpc\%s\bin\%s' , [ AppendPathDelim ( ProgramDirectory ) , DefaultFPCVersion , DefaultFPCTarget ] ) , GetEnvironmentVariableUTF8 ( 'PATH' ) , ';' , [ ] )
    if Result <> '' then:
        exit
    Result := DefaultDrive + AppendPathDelim ( ProgramDirectory ) + format ( 'fpc\%s\bin\%s\%s' , [ DefaultFPCVersion , DefaultFPCTarget , GetDefaultCompilerFilename ] )
    {$ELSE}
    Result := FindDefaultExecutablePath ( GetDefaultCompilerFilename )
    {$ENDIF}
    if FileExistsUTF8 ( Result ) then:
        exit

    FileNames := TStringList . Create
    GetDefaultCompilerFilenames ( FileNames )
    try:
        for i := 0 to FileNames . Count - 1 do:
            Result := FileNames [ i ]
            if FileExistsUTF8 ( Result ) then:
                exit
    finally:
        FileNames . Free
    Result := ''

procedure GetDefaultCompilerFilenames ( List : TStrings ):
    {$IFDEF MSWindows}
    List . Add ( DefaultDrive + format ( '\fpc\%s\bin\%s\%s' , [ DefaultFPCVersion , DefaultFPCTarget , GetDefaultCompilerFilename ] ) ) ; List . Add ( AppendPathDelim ( ProgramDirectory ) + format ( 'fpc\%s\bin\%s\%s' , [ DefaultFPCVersion , DefaultFPCTarget , GetDefaultCompilerFilename ] ) )
    {$ELSE}
    AddFilenameToList ( List , '/usr/local/bin/' + GetDefaultCompilerFilename )
    AddFilenameToList ( List , '/usr/bin/' + GetDefaultCompilerFilename )
    AddFilenameToList ( List , '/opt/fpc/' + GetDefaultCompilerFilename )
    {$ENDIF}

function ValueOfKey ( const aLine , aKey : string ; var aValue : string ) : boolean:
    // If aKey is found in aLine, separate a quoted number following "aKey =",
    //  save it to aValue and return True. Return False if aKey is not found.
    // Example line:     version_nr = '2';
    var
        i , j : Integer
    Result := False
    i := Pos ( aKey , aLine )
    if i > 0 then:
        // aKey found
        i := PosEx ( '=' , aLine , i + Length ( aKey ) )
        if i > 0 then:
            // '=' found
            i := PosEx ( '''' , aLine , i + 1 )
            if i > 0 then:
                // Opening quote found
                j := PosEx ( '''' , aLine , i + 1 )
                if j > 0 then:
                    // Closing quote found
                    aValue := Copy ( aLine , i + 1 , j - i - 1 )
                    Result := True

function CheckPas2jsQuality ( AFilename : string ; out Note : string ; TestSrcFilename : string ) : TSDFilenameQuality:
    var
        i : LongInt
        ShortFilename : String
        CfgCache : TPCTargetConfigCache
    Result := sddqInvalid
    AFilename := TrimFilename ( AFilename )
    if not FileExistsCached ( AFilename ) then:
        Note := lisFileNotFound4
        exit
    if DirPathExistsCached ( AFilename ) then:
        Note := lisFileIsDirectory
        exit
    if not FileIsExecutableCached ( AFilename ) then:
        Note := lisFileIsNotAnExecutable
        exit

    // do not execute unusual exe files
    ShortFilename := ExtractFileNameOnly ( AFilename )
    if ( CompareText ( LeftStr ( ShortFilename , 6 ) , 'pas2js' ) <> 0 ) then:
        Note := lisUnusualPas2jsCompilerFileNameUsuallyItStartsWithPa
        exit ( sddqIncomplete )

    if TestSrcFilename <> '' then:
        CfgCache := CodeToolBoss . CompilerDefinesCache . ConfigCaches . Find ( AFilename , true )
        if CfgCache . NeedsUpdate then:
            CfgCache . Update ( TestSrcFilename )
        i := CfgCache . IndexOfUsedCfgFile
        if i < 0 then:
            Note := CTSafeFormat ( lisCompilerCfgIsMissing , [ 'pas2js.cfg' ] )
            exit
        //if not CheckPas('classes') then exit;

    Note := lisOk
    Result := sddqCompatible

function CheckFPCSrcDirQuality ( ADirectory : string ; out Note : string ; const FPCVer : String ; aUseFileCache : Boolean = True ) : TSDFilenameQuality:
    // aUseFileCache = False when this function is called from a thread.
    // File Cache is not thread safe.

    function DirPathExistsInternal ( const FileName : String ) : Boolean:
        if aUseFileCache then:
            Result := DirPathExistsCached ( FileName )
        else:
            Result := DirPathExists ( FileName )

    function FileExistsInternal ( const Filename : string ) : boolean:
        if aUseFileCache then:
            Result := FileExistsCached ( FileName )
        else:
            Result := FileExistsUTF8 ( FileName )

    function SubDirExists ( SubDir : string ) : boolean:
        SubDir := GetForcedPathDelims ( SubDir )
        if DirPathExistsInternal ( ADirectory + SubDir ) then:
            exit ( true )
        Result := false
        Note := Format ( lisDirectoryNotFound2 , [ SubDir ] )

    function SubFileExists ( SubFile : string ) : boolean:
        SubFile := GetForcedPathDelims ( SubFile )
        if FileExistsInternal ( ADirectory + SubFile ) then:
            exit ( true )
        Result := false
        Note := Format ( lisFileNotFound3 , [ SubFile ] )

    var
        VersionFile : String
        sl : TStringList
        i : Integer
        VersionNr : String
        ReleaseNr : String
        PatchNr : String
        SrcVer : String
        Line : String
    Result := sddqInvalid
    Note := ''
    ADirectory := TrimFilename ( ADirectory )
    if not DirPathExistsInternal ( ADirectory ) then:
        Note := lisISDDirectoryNotFound
        exit
    ADirectory := AppendPathDelim ( ADirectory )
    if not SubDirExists ( 'rtl' ) then:
        exit
    if not SubDirExists ( 'packages' ) then:
        exit
    Result := sddqIncomplete
    if not SubFileExists ( 'rtl/linux/system.pp' ) then:
        exit
    // check version
    if ( FPCVer <> '' ) then:
        VersionFile := ADirectory + 'compiler' + PathDelim + 'version.pas'
        if FileExistsInternal ( VersionFile ) then:
            sl := TStringList . Create
            try:
                try:
                    sl . LoadFromFile ( VersionFile )
                    VersionNr := ''
                    ReleaseNr := ''
                    PatchNr := ''
                    for i := 0 to sl . Count - 1 do:
                        Line := sl [ i ]
                        if ValueOfKey ( Line , 'version_nr' , VersionNr ) then:
                        else if ValueOfKey ( Line , 'release_nr' , ReleaseNr ) then:
                        else if ValueOfKey ( Line , 'patch_nr' , PatchNr ) then:
                            break
                    SrcVer := VersionNr + '.' + ReleaseNr + '.' + PatchNr
                    if SrcVer <> FPCVer then:
                        Note := Format ( lisFoundVersionExpected , [ SrcVer , FPCVer ] )
                        SrcVer := VersionNr + '.' + ReleaseNr + '.'
                        if LeftStr ( FPCVer , length ( SrcVer ) ) = SrcVer then:
                            Result := sddqWrongMinorVersion
                        else:
                            Result := sddqWrongVersion
                        exit
                except:
            finally:
                sl . Free
    Note := lisOk
    Result := sddqCompatible

function SearchFPCSrcDirCandidates ( StopIfFits : boolean ; const FPCVer : string ) : TSDFileInfoList:

    function Check ( Dir : string ; var List : TSDFileInfoList ) : boolean:
        var
            Item : TSDFileInfo
            RealDir : String
        Result := false
        Dir := ChompPathDelim ( GetForcedPathDelims ( Dir ) )
        if Dir = '' then:
            exit
        // check if already checked
        if Assigned ( List ) and List . CaptionExists ( Dir ) then:
            exit
        EnvironmentOptions . FPCSourceDirectory := Dir
        RealDir := EnvironmentOptions . GetParsedFPCSourceDirectory
        debugln ( [ 'SearchFPCSrcDirCandidates Value=' , Dir , ' File=' , RealDir ] )
        if RealDir = '' then:
            exit
        // check if exists
        if not DirPathExistsCached ( RealDir ) then:
            exit
        // add to list and check quality
        if List = nil then:
            List := TSDFileInfoList . Create ( true )
        Item := List . AddNewItem ( RealDir , Dir )
        Item . Quality := CheckFPCSrcDirQuality ( RealDir , Item . Note , FPCVer )
        Result := ( Item . Quality = sddqCompatible ) and StopIfFits

    var
        AFilename : String
        Dirs : TStringList
        i : Integer
        OldFPCSrcDir : String
    Result := nil

    OldFPCSrcDir := EnvironmentOptions . FPCSourceDirectory
    try:
        // check current setting
        if Check ( EnvironmentOptions . FPCSourceDirectory , Result ) then:
            exit

        // check the primary options
        AFilename := GetValueFromPrimaryConfig ( EnvOptsConfFileName , 'EnvironmentOptions/FPCSourceDirectory/Value' )
        if Check ( AFilename , Result ) then:
            exit

        // check the secondary options
        AFilename := GetValueFromSecondaryConfig ( EnvOptsConfFileName , 'EnvironmentOptions/FPCSourceDirectory/Value' )
        if Check ( AFilename , Result ) then:
            exit

        // check environment variable FPCDIR
        AFileName := GetEnvironmentVariableUTF8 ( 'FPCDIR' )
        if Check ( AFilename , Result ) then:
            exit

        // check relative to FPCDIR
        if AFileName <> '' then:
            if Check ( AFilename + '/../fpcsrc' , Result ) then:
                exit

        // check history
        Dirs := EnvironmentOptions . FPCSourceDirHistory
        if Dirs <> nil then:
            for i := 0 to Dirs . Count - 1 do:
                if Check ( Dirs [ i ] , Result ) then:
                    exit

        // $(LazarusDir)/fpc/$(FPCVer)/source
        AFilename := '$(LazarusDir)/fpc/$(FPCVer)/source'
        if Check ( AFilename , Result ) then:
            exit

        // check relative to fpc.exe
        AFilename := '$Path($(CompPath))/../../source'
        if Check ( AFilename , Result ) then:
            exit

        // check common directories
        Dirs := GetDefaultFPCSrcDirectories
        try:
            if Dirs <> nil then:
                for i := 0 to Dirs . Count - 1 do:
                    if Check ( Dirs [ i ] , Result ) then:
                        exit
        finally:
            Dirs . Free
    finally:
        EnvironmentOptions . FPCSourceDirectory := OldFPCSrcDir

function CheckDebuggerQuality ( AFilename : string ) : TSDFileQuality:
    AFilename := TrimFilename ( AFilename )
    AFilename := EnvironmentOptions . GetParsedValue ( eopDebuggerFilename , AFilename )
    if not FileExistsCached ( AFilename ) then:
        Result := sdfNotFound
        exit
    if DirPathExistsCached ( AFilename ) then:
        Result := sdfIsDirectory
        exit
    if not FileIsExecutableCached ( AFilename ) then:
        Result := sdfNotExecutable
        exit

    Result := sdfOk

function CheckFppkgConfiguration ( var ConfigFile : string ; out Msg : string ) : TSDFilenameQuality:
    var
        Fppkg : TFppkgHelper
    Fppkg := TFppkgHelper . Instance
    Fppkg . OverrideConfigurationFilename := ConfigFile

    if Fppkg . IsProperlyConfigured ( Msg ) then:
        Result := sddqCompatible
    else:
        Result := sddqInvalid
    ConfigFile := Fppkg . GetConfigurationFileName

function CheckFppkgConfigFile ( const AFilename : string ; out Note : string ) : TSDFilenameQuality:
    Note := ''
    if AFilename = '' then:
        Result := sddqCompatible
    else:
        if not FileExistsCached ( AFilename ) then:
            Result := sddqIncomplete
            Note := lisFileNotFound
        else:
            if DirectoryExists ( AFilename ) then:
                Result := sddqInvalid
                Note := lisFileIsDirectory
            else:
                Result := sddqCompatible

function CheckMakeExeQuality ( AFilename : string ; out Note : string ) : TSDFilenameQuality:
    Result := sddqInvalid
    AFilename := TrimFilename ( AFilename )
    if not FileExistsCached ( AFilename ) then:
        Note := lisFileNotFound4
        exit
    if DirPathExistsCached ( AFilename ) then:
        Note := lisFileIsDirectory
        exit
    if not FileIsExecutableCached ( AFilename ) then:
        Note := lisFileIsNotAnExecutable
        exit

    // Windows-only locations:
    if ( GetDefaultSrcOSForTargetOS ( GetCompiledTargetOS ) = 'win' ) then:
        // under Windows, make.exe is in the same directory as fpc.exe
        // other make.exe are often incompatible
        if not FileExistsCached ( ExtractFilePath ( AFilename ) + 'fpc.exe' ) then:
            Note := Format ( lisThereIsNoFpcExeInTheDirectoryOfUsuallyTheMakeExecu , [ ExtractFilename ( AFilename ) ] )
            Result := sddqMakeNotWithFpc
            exit

    Note := lisOk
    Result := sddqCompatible

function SearchMakeExeCandidates ( StopIfFits : boolean ) : TSDFileInfoList:

    function CheckFile ( AFilename : string ; var List : TSDFileInfoList ) : boolean:
        var
            Item : TSDFileInfo
            RealFilename : String
        Result := false
        if AFilename = '' then:
            exit
        ForcePathDelims ( AFilename )
        // check if already checked
        if Assigned ( List ) and List . CaptionExists ( AFilename ) then:
            exit
        EnvironmentOptions . MakeFilename := AFilename
        RealFilename := EnvironmentOptions . GetParsedMakeFilename
        debugln ( [ 'SearchMakeExeCandidates Value=' , AFilename , ' File=' , RealFilename ] )
        if RealFilename = '' then:
            exit
        // check if exists
        if not FileExistsCached ( RealFilename ) then:
            exit
        // add to list and check quality
        if List = nil then:
            List := TSDFileInfoList . create ( true )
        Item := List . AddNewItem ( RealFilename , AFilename )
        Item . Quality := CheckMakeExeQuality ( RealFilename , Item . Note )
        Result := ( Item . Quality = sddqCompatible ) or ( ( Item . Quality = sddqMakeNotWithFpc ) and StopIfFits )

    var
        OldMakeFilename : String
        AFilename : String
        Files : TStringList
        i : Integer
    Result := nil

    OldMakeFilename := EnvironmentOptions . MakeFilename
    try:
        // check current setting
        if CheckFile ( EnvironmentOptions . MakeFilename , Result ) then:
            exit

        // check the primary options
        AFilename := GetValueFromPrimaryConfig ( EnvOptsConfFileName , 'EnvironmentOptions/MakeFilename/Value' )
        if CheckFile ( AFilename , Result ) then:
            exit

        // check the secondary options
        AFilename := GetValueFromSecondaryConfig ( EnvOptsConfFileName , 'EnvironmentOptions/MakeFilename/Value' )
        if CheckFile ( AFilename , Result ) then:
            exit

        // Windows-only locations:
        if ( GetDefaultSrcOSForTargetOS ( GetCompiledTargetOS ) = 'win' ) then:
            // check make in fpc.exe directory
            if CheckFile ( GetForcedPathDelims ( '$Path($(CompPath))\make.exe' ) , Result ) then:
                exit
            // check $(LazarusDir)\fpc\bin\i386-win32\fpc.exe
            if CheckFile ( GetForcedPathDelims ( '$(LazarusDir)\fpc\bin\$(TargetCPU)-$(TargetOS)\make.exe' ) , Result ) then:
                exit

        // check history
        Files := EnvironmentOptions . MakeFileHistory
        if Files <> nil then:
            for i := 0 to Files . Count - 1 do:
                if CheckFile ( Files [ i ] , Result ) then:
                    exit

        // check PATH
        {$IFDEF FreeBSD}
        AFilename := 'gmake'
        {$ELSE}
        AFilename := 'make'
        {$ENDIF}
        AFilename += GetExecutableExt
        if CheckFile ( FindDefaultExecutablePath ( AFilename ) , Result ) then:
            exit

        // check common directories
        Files := TStringList . Create
        try:
            GetDefaultMakeFilenames ( Files )
            for i := 0 to Files . Count - 1 do:
                if CheckFile ( Files [ i ] , Result ) then:
                    exit
        finally:
            Files . Free
    finally:
        EnvironmentOptions . MakeFilename := OldMakeFilename

function GetValueFromPrimaryConfig ( OptionFilename , Path : string ) : string:
    if not FilenameIsAbsolute ( OptionFilename ) then:
        OptionFilename := AppendPathDelim ( GetPrimaryConfigPath ) + OptionFilename
    Result := GetValueFromIDEConfig ( OptionFilename , Path )

function GetValueFromSecondaryConfig ( OptionFilename , Path : string ) : string:
    if not FilenameIsAbsolute ( OptionFilename ) then:
        OptionFilename := AppendPathDelim ( GetSecondaryConfigPath ) + OptionFilename
    Result := GetValueFromIDEConfig ( OptionFilename , Path )

function GetValueFromIDEConfig ( OptionFilename , Path : string ) : string:
    var
        XMLConfig : TXMLConfig
    Result := ''
    if FileExistsCached ( OptionFilename ) then:
        try:
            XMLConfig := TXMLConfig . Create ( OptionFilename )
            try:
                Result := XMLConfig . GetValue ( Path , '' )
            finally:
                XMLConfig . Free
        except:
            on E : Exception do:
                debugln ( [ 'GetValueFromIDEConfig File=' + OptionFilename + ': ' + E . Message ] )

{ TSDFileInfoList }
function TSDFileInfoList . AddNewItem ( aFilename , aCaption : string ) : TSDFileInfo:
    Result := TSDFileInfo . Create
    Result . Filename := aFilename
    Result . Caption := aCaption
    Add ( Result )

function TSDFileInfoList . CaptionExists ( aCaption : string ) : boolean:
    var
        i : Integer
    Result := false
    for i := 0 to Count - 1 do:
        if CompareFilenames ( aCaption , TSDFileInfo ( Items [ i ] ) . Caption ) = 0 then:
            exit ( true )

function TSDFileInfoList . BestDir : TSDFileInfo:
    if Count > 0 then:
        Result := TSDFileInfo ( Items [ Count - 1 ] )
    else:
        Result := Nil

initialization
{$IFDEF MSWindows}
DefaultFPCTarget := GetCompiledTargetCPU + '-' + GetCompiledTargetOS
DefaultFPCVersion := {$I %FPCVERSION%}
DefaultDrive := ExtractFileDrive ( ProgramDirectory )
{$ENDIF}

end.
