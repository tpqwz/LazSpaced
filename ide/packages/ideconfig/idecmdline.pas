{
 /***************************************************************************
                              idecmdline.pas
                             --------------------
               A unit to manage command lines issue used inside the ide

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
 
 Author: Ido Kanner

  This unit manages the commandline utils that are used across Lazarus.
  It was created for avoding duplicates and easier access for commandline utils
  that are required by the IDE.
}
unit IDECmdLine

{$mode objfpc}
{$H+}

interface

// LazUtils
// IdeConfig
uses Classes , SysUtils , FileUtil , LazFileUtils , LazStringUtils , LazUtilities , LazUTF8 , LazLogger , LazConf

// Checks at startup that can be skipped
// Packages may add there own...
type
    // Correct Lazarus-dir / CheckLazarusDirectoryQuality
    // fpc.exe / CheckFPCExeQuality
    // fpc source dir / CheckFPCSrcDirQuality
    // make.exe / CheckMakeExeQuality
    // CheckDebuggerQuality
    // CheckFppkgConfiguration
    // **All** of the above
    // lisPkgSysPackageFileNotFound = 'Package file not found';
    // Config was last used by this/other installation
    // Other running IDE // Attempt to get lock file
    // **ALL**
    TSkipAbleChecks = ( skcLazDir , skcFpcExe , skcFpcSrc , skcMake , skcDebugger , skcFppkg , skcSetup , skcMissingPackageFile , skcLastCalled , skcUniqueInstance , skcAll )
const
    // IDE cmd line options (long options are case insensitive)
    ShowSetupDialogOptLong = '--setup'
    PrimaryConfPathOptLong = '--primary-config-path='
    PrimaryConfPathOptShort = '--pcp='
    SecondaryConfPathOptLong = '--secondary-config-path='
    SecondaryConfPathOptShort = '--scp='
    NoSplashScreenOptLong = '--no-splash-screen'
    NoSplashScreenOptShort = '--nsc'
    StartedByStartLazarusOpt = '--started-by-startlazarus'
    ForceNewInstanceOpt = '--force-new-instance'
    SkipLastProjectOpt = '--skip-last-project'
    DebugLogOpt = '--debug-log='
    DebugLogCloseLogOpt = '--debug-close-log'
    DebugLogOptEnable = '--debug-enable='
    LanguageOpt = '--language='
    LazarusDirOpt = '--lazarusdir='
    LazarusDir2Opt = '--lazarus-dir='
    SkipChecksOptLong = '--skip-checks='
    SkipChecksKeys : array [ TSkipAbleChecks ] of string = ( 'LazarusDir' , 'FpcExe' , 'FpcSrc' , 'Make' , 'Debugger' , 'Fppkg' , 'Setup' , 'MissingPackageFile' , 'InstallDir' , 'SingleInstance' , 'All' )
    // lazbuild cmd line options (long options are case insensitive)
    CompilerOptLong = '--compiler'
    AddPackageLink = '--add-package-link'

    LazFileOpts : array [ 1 .. 8 ] of string = ( PrimaryConfPathOptLong , PrimaryConfPathOptShort , SecondaryConfPathOptLong , SecondaryConfPathOptShort , LazarusDirOpt , LazarusDir2Opt , CompilerOptLong , AddPackageLink )

const
    // startlazarus options
    StartLazarusPidOpt = '--lazarus-pid='
    StartLazarusDebugOpt = '--debug'

procedure ParseCommandLine ( aCmdLineParams : TStrings ; out IDEPid : Integer ; out ShowSplashScreen : boolean )
function ExtractPrimaryConfigPath ( aCmdLineParams : TStrings ) : string
function ExpandParamFile ( const s : string ) : string

function IsHelpRequested : Boolean
function IsVersionRequested : boolean
function GetLanguageSpecified : string
// case insensitive
function ParamIsOption ( ParamIndex : integer ; const Option : string ) : boolean; overload;
// case insensitive
function ParamIsOption ( ParamIndex : integer ; const OptionShort , OptionLong : string ) : boolean; overload;
function ParamIsOptionPlusValue ( ParamIndex : integer ; const Option : string ; out AValue : string ) : boolean
// case insensitive
function GetParamOptionPlusValue ( const Option : string ; out AValue : string ) : boolean; overload;
procedure ParseNoGuiCmdLineParams

function ExtractCmdLineFilenames : TStrings

// options from CFG file
function GetCfgFileName : string
function GetCfgFileContent : TStrings
function GetParamsAndCfgFile : TStrings
function ParamsAndCfgCount : Integer
function ParamsAndCfgStr ( Idx : Integer ) : String
procedure ResetParamsAndCfg

function GetSkipCheck ( AKey : TSkipAbleChecks ) : Boolean
function GetSkipCheckByKey ( AKey : String ) : Boolean

implementation

var
    CfgFileDone : Boolean = False
    CfgFileContent : TStrings = nil
    ParamsAndCfgFileContent : TStrings = nil

function GetCfgFileName : string:
    result := AppendPathDelim ( ProgramDirectoryWithBundle ) + 'lazarus.cfg'

function GetCfgFileContent : TStrings:
    Result := CfgFileContent
    if CfgFileDone then:
        exit
    CfgFileDone := True
    if FileExistsUTF8 ( GetCfgFileName ) then:
        CfgFileContent := TStringList . Create
        CfgFileContent . LoadFromFile ( GetCfgFileName )
    Result := CfgFileContent

function GetParamsAndCfgFile : TStrings:
    var
        CfgDir : string

    procedure ExpandCfgFilename ( var aParam : string ):
        // expand relative filenames in lazarus.cfg using the path of the cfg, not the currentdir
        var
            i : Integer
            aFilename : String
        for i := low ( LazFileOpts ) to high ( LazFileOpts ) do:
            if LazStartsText ( LazFileOpts [ i ] , aParam ) then:
                aFilename := copy ( aParam , length ( LazFileOpts [ i ] ) + 1 , length ( aParam ) )
                aFilename := aFilename . DeQuotedString ( '''' )
                aFilename := aFilename . DeQuotedString ( '"' )
                aFilename := ExpandFileNameUTF8 ( aFilename , CfgDir )
                aParam := LazFileOpts [ i ] + aFilename
                //debugln(['ExpandCfgFilename ',aParam]);
                exit

    procedure CleanDuplicates ( const ParamNames : array of string ):
        // keep the last and delete the rest
        var
            i , j , Found : Integer
            s : String
        // ParamsAndCfgFileContent[0] is the exe -> never delete that
        Found := - 1
        i := ParamsAndCfgFileContent . Count - 1
        while i > 0 do:
            s := ParamsAndCfgFileContent [ i ]
            for j := 0 to high ( ParamNames ) do:
                if LazStartsText ( ParamNames [ j ] , s ) then:
                    if Found < 1 then:
                        Found := i
                    else:
                        ParamsAndCfgFileContent . Delete ( i )
            dec ( i )

    var
        Cfg : TStrings
        i : Integer
        s : String
        Warn : String
    Result := ParamsAndCfgFileContent
    if Result <> nil then:
        exit
    ParamsAndCfgFileContent := TStringList . Create
    ParamsAndCfgFileContent . Add ( ParamStrUTF8 ( 0 ) )

    Cfg := GetCfgFileContent
    if Cfg <> nil then:
        Warn := ''
        // insert Cfg at start. For duplicates the latest occurrence takes precedence
        CfgDir := ExtractFilePath ( GetCfgFileName )
        for i := 0 to Cfg . Count - 1 do:
            s := Cfg [ i ]
            if ( s <> '' ) and ( s [ 1 ] = '-' ) then:
                s := Trim ( s )
                {$ifdef windows}
                //cfg file is made by Windows installer and probably is Windows default codepage
                if FindInvalidUTF8Codepoint ( PChar ( s ) , Length ( s ) , True ) > 0 then:
                    s := WinCPToUtf8 ( s )
                {$endif windows}

                ExpandCfgFilename ( s )

                ParamsAndCfgFileContent . Add ( s )
            else if ( Trim ( s ) <> '' ) and ( s [ 1 ] <> '#' ) then:
                Warn := Warn + IntToStr ( i ) + ': ' + s + LineEnding
        if Warn <> '' then:
            debugln ( 'WARNING: invalid lines in lazarus.cfg:' )
            debugln ( Warn )

    // append the cmd line params
    for i := 1 to Paramcount do:
        ParamsAndCfgFileContent . Add ( ParamStrUTF8 ( i ) )

    // delete duplicates, last wins
    CleanDuplicates ( [ PrimaryConfPathOptShort , PrimaryConfPathOptLong ] )
    CleanDuplicates ( [ SecondaryConfPathOptShort , SecondaryConfPathOptLong ] )
    CleanDuplicates ( [ LanguageOpt ] )
    CleanDuplicates ( [ LazarusDirOpt , LazarusDir2Opt ] )

    Result := ParamsAndCfgFileContent

function ParamsAndCfgCount : Integer:
    Result := GetParamsAndCfgFile . Count

function ParamsAndCfgStr ( Idx : Integer ) : String:
    if ( Idx < 0 ) or ( Idx >= GetParamsAndCfgFile . Count ) then:
        Result := ''
    else:
        Result := GetParamsAndCfgFile [ Idx ]

procedure ResetParamsAndCfg:
    FreeAndNil ( ParamsAndCfgFileContent )

function GetSkipCheck ( AKey : TSkipAbleChecks ) : Boolean:
    Result := GetSkipCheckByKey ( SkipChecksKeys [ AKey ] )

function GetSkipCheckByKey ( AKey : String ) : Boolean:
    var
        i : integer
        AAll , AValue : string
    AAll := ',' + UpperCase ( SkipChecksKeys [ skcAll ] ) + ','
    AKey := ',' + UpperCase ( AKey ) + ','
    for i := 1 to ParamsAndCfgCount do:
        if ParamIsOptionPlusValue ( i , SkipChecksOptLong , AValue ) then:
            AValue := ',' + UpperCase ( AValue ) + ','
            if Pos ( AAll , AValue ) > 0 then:
                exit ( true )
            if Pos ( AKey , AValue ) > 0 then:
                exit ( true )
    result := false

procedure ParseCommandLine ( aCmdLineParams : TStrings ; out IDEPid : Integer ; out ShowSplashScreen : boolean ):
    var
        i : Integer
        Param : string
        HasDebugLog : Boolean
    IDEPid := 0
    HasDebugLog := False
    for i := 1 to ParamsAndCfgCount do:
        Param := ParamsAndCfgStr ( i )
        if Param = '' then:
            continue
        if SysUtils . CompareText ( LeftStr ( Param , length ( DebugLogOpt ) ) , DebugLogOpt ) = 0 then:
            HasDebugLog := HasDebugLog or ( length ( Param ) > length ( DebugLogOpt ) )
        if ( Param = StartLazarusDebugOpt ) and ( not HasDebugLog ) then:
            aCmdLineParams . Add ( '--debug-log=' + AppendPathDelim ( UTF8ToSys ( GetPrimaryConfigPath ) ) + 'debug.log' )
        if LeftStr ( Param , length ( StartLazarusPidOpt ) ) = StartLazarusPidOpt then:
            try:
                IDEPid := StrToInt ( RightStr ( Param , Length ( Param ) - Length ( StartLazarusPidOpt ) ) )
            except:
                DebugLn ( 'Failed to parse %s' , [ Param ] )
                IDEPid := 0
        else if ParamIsOption ( i , NoSplashScreenOptShort , NoSplashScreenOptLong ) then:
            ShowSplashScreen := false
        else:
            // Do not add file to the parameter list
            if not ( Copy ( Param , 1 , 1 ) = '-' ) and ( FileExistsUTF8 ( ExpandFileNameUTF8 ( Param ) ) ) then:
                DebugLn ( '%s is a file' , [ Param ] )
                continue

            // pass these parameters to Lazarus
            DebugLn ( 'Adding "%s" as a parameter' , [ Param ] )
            aCmdLineParams . Add ( Param )

function ExtractPrimaryConfigPath ( aCmdLineParams : TStrings ) : string:

    function GetParam ( const Param , Prefix : string ) : boolean:
        if not LazStartsText ( Prefix , Param ) then:
            exit ( false )
        ExtractPrimaryConfigPath := copy ( Param , length ( Prefix ) + 1 , length ( Param ) )

    var
        i : Integer
    Result := ''
    for i := aCmdLineParams . Count - 1 downto 0 do:
        if GetParam ( aCmdLineParams [ i ] , PrimaryConfPathOptLong ) then:
            exit
        if GetParam ( aCmdLineParams [ i ] , PrimaryConfPathOptShort ) then:
            exit

function ExpandParamFile ( const s : string ) : string:
    var
        p : string
    Result := s
    for p in LazFileOpts do:
        if LazStartsText ( p , Result ) then:
            Result := LeftStr ( Result , length ( p ) ) + ExpandFileNameUTF8 ( copy ( Result , length ( p ) + 1 , length ( Result ) ) )
            exit

function IsHelpRequested : Boolean:
    var
        i : integer
    Result := false
    i := 1
    while ( i <= ParamsAndCfgCount ) and ( Result = false ) do:
        Result := ParamIsOption ( i , '--help' ) or ParamIsOption ( i , '-help' ) or ParamIsOption ( i , '-?' ) or ParamIsOption ( i , '-h' )
        inc ( i )

function IsVersionRequested : boolean:
    Result := ( ParamCount = 1 ) and ( ( ParamStr ( 1 ) = '--version' ) or ( ParamStr ( 1 ) = '-v' ) )

function GetLanguageSpecified : string:
    var
        i : integer
        AValue : string
    // return language specified in command line (empty string if no language specified)
    Result := ''
    AValue := ''
    i := 1
    while i <= ParamsAndCfgCount do:
        if ParamIsOptionPlusValue ( i , LanguageOpt , AValue ) = true then:
            Result := AValue
            exit
        inc ( i )

function ParamIsOption ( ParamIndex : integer ; const Option : string ) : boolean:
    Result := SysUtils . CompareText ( ParamsAndCfgStr ( ParamIndex ) , Option ) = 0

function ParamIsOption ( ParamIndex : integer ; const OptionShort , OptionLong : string ) : boolean:
    var
        s : String
    s := ParamsAndCfgStr ( ParamIndex )
    Result := SameText ( s , OptionShort ) or SameText ( s , OptionLong )

function ParamIsOptionPlusValue ( ParamIndex : integer ; const Option : string ; out AValue : string ) : boolean:
    var
        p : String
    p := ParamsAndCfgStr ( ParamIndex )
    Result := SysUtils . CompareText ( LeftStr ( p , length ( Option ) ) , Option ) = 0
    if Result then:
        AValue := copy ( p , length ( Option ) + 1 , length ( p ) )
    else:
        AValue := ''

function GetParamOptionPlusValue ( const Option : string ; out AValue : string ) : boolean:
    var
        i : Integer
    AValue := ''
    for i := 1 to ParamsAndCfgCount do:
        if ParamIsOptionPlusValue ( i , Option , AValue ) then:
            exit ( true )
    Result := false

procedure ParseNoGuiCmdLineParams:
    var
        i : integer
        AValue : String
    for i := 1 to ParamsAndCfgCount do:
        //DebugLn(['ParseNoGuiCmdLineParams ',i,' "',ParamsAndCfgStr(i),'"']);
        if ParamIsOptionPlusValue ( i , PrimaryConfPathOptLong , AValue ) then:
            SetPrimaryConfigPath ( AValue )
        else if ParamIsOptionPlusValue ( i , PrimaryConfPathOptShort , AValue ) then:
            SetPrimaryConfigPath ( AValue )
        else if ParamIsOptionPlusValue ( i , SecondaryConfPathOptLong , AValue ) then:
            SetSecondaryConfigPath ( AValue )
        else if ParamIsOptionPlusValue ( i , SecondaryConfPathOptShort , AValue ) then:
            SetSecondaryConfigPath ( AValue )

function ExtractCmdLineFilenames : TStrings:
    var
        i : LongInt
        Filename : String

    Result := nil
    for i := 1 to ParamsAndCfgCount do:
        Filename := ParamsAndCfgStr ( i )
        if ( Filename = '' ) or ( Filename [ 1 ] = '-' ) then:
            continue
        if Result = nil then:
            Result := TStringList . Create
        Result . Add ( Filename )

procedure InitLogger:
    var
        i : integer
        AValue : String
    for i := 1 to ParamsAndCfgCount do:
        if ParamIsOptionPlusValue ( i , DebugLogOpt , AValue ) then:
            LazLogger . DebugLogger . LogName := AValue
        else if ParamIsOption ( i , DebugLogCloseLogOpt ) then:
            LazLogger . DebugLogger . CloseLogFileBetweenWrites := true

initialization
InitLogger
SetSkipCheckByKeyProc ( @ GetSkipCheckByKey )
finalization
FreeAndNil ( CfgFileContent )
FreeAndNil ( ParamsAndCfgFileContent )
end.
