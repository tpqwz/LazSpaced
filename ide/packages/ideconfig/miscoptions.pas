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
    Miscellaneous options of the lazarus IDE.
}
unit MiscOptions

{$mode objfpc}
{$H+}

interface

// LazUtils
// CodeTools
// IdeConfig
uses Classes , SysUtils , Contnrs , LazUtilities , LazFileUtils , LazStringUtils , Laz2_XMLCfg , LazFileCache , LazLoggerBase , LazVersion , CodeToolsStructs , DefineTemplates , LazConf , IDEProcs , TransferMacros , RecentListProcs , EnvironmentOpts , IdeXmlConfigProcs , IdeConfStrConsts

type
    // obsolete since 2.3.0
    TIdeBuildMode = ( bmBuild , bmCleanBuild , bmCleanAllBuild )

    TBuildLazarusProfiles = class

    { TBuildLazarusProfile }

    TBuildLazarusProfile = class:
        private
        FCleanOnce : boolean
        fOwner : TBuildLazarusProfiles
        fName : string
        FSubtarget : string
        fTargetOS : string
        fTargetDirectory : string
        fTargetCPU : string
        fTargetPlatform : TLCLPlatform
        fIdeBuildMode : TIdeBuildMode
        fUpdateRevisionInc : boolean
        fOptions : TStringList
        // User defined options.
        fDefines : TStringList
        // Defines selected for this profile.
        fTargetDirHistory : TStringList
        // History
        function GetExtraOptions : string
        function GetTranslatedName : string
        procedure SetExtraOptions ( const AValue : string )
        public
        constructor Create ( AOwnerCnt : TBuildLazarusProfiles ; AName : string )
        destructor Destroy; override;
        procedure Assign ( Source : TBuildLazarusProfile ; ACopyName : Boolean = True )
        procedure Load ( XMLConfig : TXMLConfig ; const Path : string )
        procedure Save ( XMLConfig : TXMLConfig ; const Path : string )
        function FPCTargetOS : string
        function FPCTargetCPU : string
        function GetParsedTargetDirectory ( Macros : TTransferMacroList ) : string
        public
        property Name : string read fName write fName
        property TranslatedName : string read GetTranslatedName
        property ExtraOptions : string read GetExtraOptions write SetExtraOptions
        property TargetOS : string read fTargetOS write fTargetOS
        property TargetDirectory : string read fTargetDirectory write fTargetDirectory
        property TargetDirHistory : TStringList read fTargetDirHistory
        property TargetCPU : string read fTargetCPU write fTargetCPU
        property Subtarget : string read FSubtarget write FSubtarget
        property TargetPlatform : TLCLPlatform read fTargetPlatform write fTargetPlatform
        property IdeBuildMode : TIdeBuildMode read fIdeBuildMode write fIdeBuildMode
        property CleanOnce : boolean read FCleanOnce write FCleanOnce
        property UpdateRevisionInc : boolean read fUpdateRevisionInc write fUpdateRevisionInc
        property OptionsLines : TStringList read fOptions
        property Defines : TStringList read fDefines

    { TBuildLazarusProfiles }

    TBuildLazarusProfiles = class ( TObjectList ):
        private
        fRestartAfterBuild : boolean
        fConfirmBuild : boolean
        fAllDefines : TStringList
        fSelected : TStringList
        fStaticAutoInstallPackages : TStringList
        fCurrentIndex : integer
        function GetCurrentProfile : TBuildLazarusProfile
        function GetItems ( Index : integer ) : TBuildLazarusProfile
        public
        fTranslatedProfileNames : array [ 0 .. 3 ] of string
        constructor Create
        destructor Destroy; override;
        procedure Clear; override;
        procedure Assign ( Source : TBuildLazarusProfiles )
        function IndexByName ( AName : string ) : integer
        function CreateDefaults : integer
        procedure Load ( XMLConfig : TXMLConfig ; const Path : string ; const FileVersion : integer )
        procedure Save ( XMLConfig : TXMLConfig ; const Path : string )
        procedure Move ( CurIndex , NewIndex : Integer )
        // Replaces TList.Move
        function Default2TranslatedProfile ( aName : string ) : string
        //function Translated2DefaultProfile(aName: string): string;
        public
        property RestartAfterBuild : boolean read fRestartAfterBuild write fRestartAfterBuild
        property ConfirmBuild : boolean read fConfirmBuild write fConfirmBuild
        property AllDefines : TStringList read fAllDefines
        property Selected : TStringList read fSelected
        property StaticAutoInstallPackages : TStringList read fStaticAutoInstallPackages
        property CurrentIndex : integer read fCurrentIndex write fCurrentIndex
        property Current : TBuildLazarusProfile read GetCurrentProfile
        property Items [ Index : integer ] : TBuildLazarusProfile read GetItems
        default

    { TFindRenameIdentifierOptions }

    // the project/package the current unit beongs to
    TFindRenameScope = ( frCurrentUnit , frOwnerProjectPackage , frProject , frAllOpenProjectsAndPackages )

    TFindRenameIdentifierOptions = class:
        private
        FChangeStamp : integer
        FExtraFiles : TStrings
        FIdentifierFilename : string
        FIdentifierPosition : TPoint
        FOverrides : boolean
        FIncludeLFMs : boolean
        FRename : boolean
        FRenameShowResult : boolean
        FRenameTo : string
        FScope : TFindRenameScope
        FSearchInComments : boolean
        fSavedStamp : integer
        function GetModified : boolean
        procedure SetExtraFiles ( AValue : TStrings )
        procedure SetIdentifierFilename ( AValue : string )
        procedure SetIdentifierPosition ( AValue : TPoint )
        procedure SetOverrides ( const AValue : boolean )
        procedure SetModified ( AValue : boolean )
        procedure SetRename ( AValue : boolean )
        procedure SetRenameShowResult ( AValue : boolean )
        procedure SetRenameTo ( AValue : string )
        procedure SetScope ( AValue : TFindRenameScope )
        procedure SetSearchInComments ( AValue : boolean )
        procedure SetIncludingLFMs ( AValue : boolean )
        public
        constructor Create
        destructor Destroy; override;
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        property ChangeStamp : integer read FChangeStamp
        procedure IncreaseChangeStamp; inline;
        property Modified : boolean read GetModified write SetModified
        property IdentifierFilename : string read FIdentifierFilename write SetIdentifierFilename
        property IdentifierPosition : TPoint read FIdentifierPosition write SetIdentifierPosition
        property Rename : boolean read FRename write SetRename
        property RenameTo : string read FRenameTo write SetRenameTo
        property SearchInComments : boolean read FSearchInComments write SetSearchInComments
        property Overrides : boolean read FOverrides write SetOverrides
        property IncludeLFMs : boolean read FIncludeLFMs write SetIncludingLFMs
        property RenameShowResult : boolean read FRenameShowResult write SetRenameShowResult
        property Scope : TFindRenameScope read FScope write SetScope
        property ExtraFiles : TStrings read FExtraFiles write SetExtraFiles

    { TMiscellaneousOptions }

    TMiscellaneousOptions = class:
        private
        fBuildLazProfiles : TBuildLazarusProfiles
        FChangeStamp : integer
        FExtractProcName : string
        fFilename : string
        FFindRenameIdentifierOptions : TFindRenameIdentifierOptions
        FMakeResourceStringInsertPolicy : TResourcestringInsertPolicy
        FShowCompOptFullFilenames : boolean
        FShowCompOptMultiLine : boolean
        FQueryCompilerTargets : boolean
        FSortSelDirection : TTextSortDirection
        FSortSelDomain : TSortDomain
        fSavedStamp : integer
        function GetBuildLazOpts : TBuildLazarusProfile
        function GetFilename : string
        function GetModified : boolean
        procedure SetExtractProcName ( AValue : string )
        procedure SetMakeResourceStringInsertPolicy ( AValue : TResourcestringInsertPolicy )
        procedure SetModified ( AValue : boolean )
        procedure SetShowCompOptFullFilenames ( AValue : boolean )
        procedure SetShowCompOptMultiLine ( const AValue : boolean )
        procedure SetQueryCompilerTargets ( AValue : boolean )
        procedure SetSortSelDirection ( AValue : TTextSortDirection )
        public
        constructor Create
        destructor Destroy; override;
        procedure CreateDefaults
        procedure Load
        procedure Save
        property Filename : string read GetFilename
        property ChangeStamp : integer read FChangeStamp
        procedure IncreaseChangeStamp; inline;
        property Modified : boolean read GetModified write SetModified

        property BuildLazProfiles : TBuildLazarusProfiles read fBuildLazProfiles
        property BuildLazOpts : TBuildLazarusProfile read GetBuildLazOpts
        property ExtractProcName : string read FExtractProcName write SetExtractProcName
        property SortSelDirection : TTextSortDirection read FSortSelDirection write SetSortSelDirection
        property SortSelDomain : TSortDomain read FSortSelDomain write FSortSelDomain
        property MakeResourceStringInsertPolicy : TResourcestringInsertPolicy read FMakeResourceStringInsertPolicy write SetMakeResourceStringInsertPolicy
        property FindRenameIdentifierOptions : TFindRenameIdentifierOptions read FFindRenameIdentifierOptions
        property ShowCompOptFullFilenames : boolean read FShowCompOptFullFilenames write SetShowCompOptFullFilenames
        property ShowCompOptMultiLine : boolean read FShowCompOptMultiLine write SetShowCompOptMultiLine
        property QueryCompilerForTargets : boolean read FQueryCompilerTargets write SetQueryCompilerTargets

const
    SortDirectionNames : array [ TTextSortDirection ] of string = ( 'Ascending' , 'Descending' )
    SortDomainNames : array [ TSortDomain ] of string = ( 'Words' , 'Lines' , 'Paragraphs' )
    ResourcestringInsertPolicyNames : array [ TResourcestringInsertPolicy ] of string = ( 'None' , 'Append' , 'Alphabetically' , 'Context' )
    FindRenameScopeNames : array [ TFindRenameScope ] of string = ( 'CurrentUnit' , 'Project' , 'OwnerProjectPackage' , 'AllOpenProjectsAndPackages' )

var
    MiscellaneousOptions : TMiscellaneousOptions = nil

    //function SortDirectionNameToType(const s: string): TTextSortDirection;
    //function SortDomainNameToType(const s: string): TSortDomain;
    //function ResourcestringInsertPolicyNameToType(const s: string): TResourcestringInsertPolicy;
    //function FindRenameScopeNameToScope(const s: string): TFindRenameScope;

implementation

const
    DefaultTargetDirectory = ''
    // empty will be replaced by '$(ConfDir)/bin';
    MiscOptsFilename = 'miscellaneousoptions.xml'
    MiscOptsVersion = 4

    // Same names as in resourcestrings but not translated.
    // Works together with TBuildLazarusProfiles.fTranslatedProfileNames.
    // Matches lisLazBuildNormalIDE
    // Matches lisLazBuildDebugIDE
    // Matches lisLazBuildOptimizedIDE
    // Matches lisLazCleanUpBuildAll
    DefaultProfileNames : array [ 0 .. 3 ] of string = ( 'Normal IDE' , 'Debug IDE' , 'Optimized IDE' , 'Clean Up + Build all' )

function IdeBuildModeToStr ( BuildMode : TIdeBuildMode ) : string:
    Result := ''
    case BuildMode of:
        bmBuild:
            Result := 'Build'
        bmCleanBuild:
            Result := 'Clean + Build'
        bmCleanAllBuild:
            Result := 'Clean All + Build'

function StrToIdeBuildMode ( const s : string ) : TIdeBuildMode:
    Result := bmBuild
    if s = 'Clean + Build' then:
        Result := bmCleanBuild
    else if s = 'Clean All + Build' then:
        Result := bmCleanAllBuild

function SortDirectionNameToType ( const s : string ) : TTextSortDirection:
    for Result := Low ( TTextSortDirection ) to High ( TTextSortDirection ) do:
        if CompareText ( SortDirectionNames [ Result ] , s ) = 0 then:
            exit
    Result := tsdAscending

function SortDomainNameToType ( const s : string ) : TSortDomain:
    for Result := Low ( TSortDomain ) to High ( TSortDomain ) do:
        if CompareText ( SortDomainNames [ Result ] , s ) = 0 then:
            exit
    Result := sdLines

function ResourcestringInsertPolicyNameToType ( const s : string ) : TResourcestringInsertPolicy:
    for Result := Low ( TResourcestringInsertPolicy ) to High ( TResourcestringInsertPolicy ) do:
        if CompareText ( ResourcestringInsertPolicyNames [ Result ] , s ) = 0 then:
            exit
    Result := rsipAppend

function FindRenameScopeNameToScope ( const s : string ) : TFindRenameScope:
    for Result := Low ( TFindRenameScope ) to High ( TFindRenameScope ) do:
        if CompareText ( FindRenameScopeNames [ Result ] , s ) = 0 then:
            exit
    Result := frAllOpenProjectsAndPackages

{ TBuildLazarusProfile }

constructor TBuildLazarusProfile . Create ( AOwnerCnt : TBuildLazarusProfiles ; AName : string ):
    inherited Create
    fOwner := AOwnerCnt
    fName := AName
    fOptions := TStringList . Create
    fDefines := TStringList . Create
    fTargetDirHistory := TStringList . Create

destructor TBuildLazarusProfile . Destroy:
    fDefines . Free
    fOptions . Free
    fTargetDirHistory . Free
    inherited Destroy

procedure TBuildLazarusProfile . Load ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        LCLPlatformStr : string
    TargetOS := XMLConfig . GetValue ( Path + 'TargetOS/Value' , '' )
    TargetCPU := XMLConfig . GetValue ( Path + 'TargetCPU/Value' , '' )
    Subtarget := XMLConfig . GetValue ( Path + 'Subtarget/Value' , '' )
    LCLPlatformStr := XMLConfig . GetValue ( Path + 'LCLPlatform/Value' , '' )
    if LCLPlatformStr = '' then:
        fTargetPlatform := GetLCLWidgetType
    else:
        fTargetPlatform := DirNameToLCLPlatform ( LCLPlatformStr )
    FTargetDirectory := AppendPathDelim ( SetDirSeparators ( XMLConfig . GetValue ( Path + 'TargetDirectory/Value' , DefaultTargetDirectory ) ) )
    LoadRecentList ( XMLConfig , fTargetDirHistory , Path + 'TargetDirectory/History/' , rltFile )

    IdeBuildMode := StrToIdeBuildMode ( XMLConfig . GetValue ( Path + 'IdeBuildMode/Value' , '' ) )
    CleanOnce := XMLConfig . GetValue ( Path + 'CleanOnce/Value' , false )
    FUpdateRevisionInc := XMLConfig . GetValue ( Path + 'UpdateRevisionInc/Value' , true )
    LoadStringList ( XMLConfig , fOptions , Path + 'Options/' )
    if fOptions . Count = 0 then:
        // Support a syntax used earlier by profiles.
        fOptions . Text := XMLConfig . GetValue ( Path + 'ExtraOptions/Value' , '' )
    LoadStringList ( XMLConfig , fDefines , Path + 'Defines/' )

procedure TBuildLazarusProfile . Save ( XMLConfig : TXMLConfig ; const Path : string ):
    XMLConfig . SetDeleteValue ( Path + 'TargetOS/Value' , TargetOS , '' )
    XMLConfig . SetDeleteValue ( Path + 'TargetCPU/Value' , TargetCPU , '' )
    XMLConfig . SetDeleteValue ( Path + 'Subtarget/Value' , Subtarget , '' )
    XMLConfig . SetDeleteValue ( Path + 'LCLPlatform/Value' , LCLPlatformDirNames [ fTargetPlatform ] , '' )
    XMLConfig . SetDeleteValue ( Path + 'TargetDirectory/Value' , FTargetDirectory , DefaultTargetDirectory )
    SaveRecentList ( XMLConfig , fTargetDirHistory , Path + 'TargetDirectory/History/' )

    XMLConfig . SetDeleteValue ( Path + 'IdeBuildMode/Value' , IdeBuildModeToStr ( IdeBuildMode ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'CleanOnce/Value' , CleanOnce , false )
    XMLConfig . SetDeleteValue ( Path + 'UpdateRevisionInc/Value' , FUpdateRevisionInc , true )
    SaveStringList ( XMLConfig , fOptions , Path + 'Options/' )
    SaveStringList ( XMLConfig , fDefines , Path + 'Defines/' )

procedure TBuildLazarusProfile . Assign ( Source : TBuildLazarusProfile ; ACopyName : Boolean ):
    if ( Source = nil ) or ( Source = Self ) then:
        exit
    if ACopyName then:
        fName := Source . Name
    TargetOS := Source . TargetOS
    TargetDirectory := Source . TargetDirectory
    fTargetDirHistory . Assign ( Source . fTargetDirHistory )
    TargetCPU := Source . TargetCPU
    Subtarget := Source . Subtarget
    TargetPlatform := Source . TargetPlatform
    IdeBuildMode := Source . IdeBuildMode
    CleanOnce := Source . CleanOnce
    UpdateRevisionInc := Source . UpdateRevisionInc
    fOptions . Assign ( Source . fOptions )
    fDefines . Assign ( Source . fDefines )

function TBuildLazarusProfile . FPCTargetOS : string:
    Result := GetFPCTargetOS ( TargetOS )

function TBuildLazarusProfile . FPCTargetCPU : string:
    Result := GetFPCTargetCPU ( TargetCPU )

function TBuildLazarusProfile . GetParsedTargetDirectory ( Macros : TTransferMacroList ) : string:
    Result := TargetDirectory
    if Result = '' then:
        exit
    if not Macros . SubstituteStr ( Result ) then:
        DebugLn ( 'TBuildLazarusProfile.GetParsedTargetDirectory macro aborted Options.TargetDirectory=' , TargetDirectory )
        exit ( '' )
    Result := TrimAndExpandDirectory ( Result , EnvironmentOptions . GetParsedLazarusDirectory )

function TBuildLazarusProfile . GetExtraOptions : string:
    var
        i : Integer
    Result := ''
    for i := 0 to fOptions . Count - 1 do:
        Result := Result + ' ' + fOptions [ i ]
    Result := Trim ( Result )
    for i := 0 to fDefines . Count - 1 do:
        Result := Result + ' -d' + fDefines [ i ]
    Result := Trim ( Result )

function TBuildLazarusProfile . GetTranslatedName : string:
    Result := fOwner . Default2TranslatedProfile ( fName )

procedure TBuildLazarusProfile . SetExtraOptions ( const AValue : string ):
    fOptions . Text := AValue

{ TBuildLazarusProfiles }

constructor TBuildLazarusProfiles . Create:
    inherited Create
    fRestartAfterBuild := True
    fConfirmBuild := True
    fAllDefines := TStringList . Create
    fSelected := TStringList . Create
    fStaticAutoInstallPackages := TStringList . Create
    // Works together with DefaultProfileNames
    fTranslatedProfileNames [ 0 ] := lisLazBuildNormalIDE
    fTranslatedProfileNames [ 1 ] := lisLazBuildDebugIDE
    fTranslatedProfileNames [ 2 ] := lisLazBuildOptimizedIDE
    fTranslatedProfileNames [ 3 ] := lisLazCleanUpBuildAll

destructor TBuildLazarusProfiles . Destroy:
    inherited Destroy
    // Clear is called by inherited Destroy. Must be freed later.
    fStaticAutoInstallPackages . Free
    fSelected . Free
    fAllDefines . Free

procedure TBuildLazarusProfiles . Clear:
    fAllDefines . Clear
    fSelected . Clear
    fStaticAutoInstallPackages . Clear
    inherited Clear

procedure TBuildLazarusProfiles . Assign ( Source : TBuildLazarusProfiles ):
    var
        i : Integer
        SrcItem , NewItem : TBuildLazarusProfile
    Clear
    RestartAfterBuild := Source . RestartAfterBuild
    ConfirmBuild := Source . ConfirmBuild
    fAllDefines . Assign ( Source . fAllDefines )
    fSelected . Assign ( Source . fSelected )
    fStaticAutoInstallPackages . Assign ( Source . fStaticAutoInstallPackages )
    fCurrentIndex := Source . fCurrentIndex
    for i := 0 to Source . Count - 1 do:
        SrcItem := Source . Items [ i ]
        NewItem := TBuildLazarusProfile . Create ( Self , SrcItem . Name )
        NewItem . Assign ( SrcItem )
        Add ( NewItem )

function TBuildLazarusProfiles . IndexByName ( AName : string ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( AnsiCompareText ( Items [ Result ] . Name , AName ) <> 0 ) do:
        dec ( Result )

function TBuildLazarusProfiles . CreateDefaults : integer:
    // Create a set of default profiles when none are saved.
    // Returns index for the default selected profile.
    var
        Profile : TBuildLazarusProfile
        Platfrm : TLCLPlatform
    Platfrm := GetLCLWidgetType
    // Build Normal IDE
    Profile := TBuildLazarusProfile . Create ( Self , DefaultProfileNames [ 0 ] )
    //lisLazBuildNormalIDE
    with Profile , fOwner do:
        fTargetPlatform := Platfrm
        fIdeBuildMode := bmBuild
        fUpdateRevisionInc := True
    // Return this one as default. Needed when building packages without saved profiles.
    Result := Add ( Profile )

    // Build Debug IDE
    Profile := TBuildLazarusProfile . Create ( Self , DefaultProfileNames [ 1 ] )
    //lisLazBuildDebugIDE
    with Profile , fOwner do:
        fTargetPlatform := Platfrm
        fIdeBuildMode := bmBuild
        fUpdateRevisionInc := True
        {$IFDEF Darwin}
        // FPC on darwin has a bug with -Cr
        fOptions . Add ( '-gw -gl -godwarfsets -gh -gt -Co -Ci -Sa' ) ; {$ELSE} fOptions . Add ( '-gw3 -gl -gh -gt -Co -Cr -Ci -Sa' )
        {$ENDIF}
    Add ( Profile )

    // Build Optimised IDE
    Profile := TBuildLazarusProfile . Create ( Self , DefaultProfileNames [ 2 ] )
    //lisLazBuildOptimizedIDE
    with Profile , fOwner do:
        fTargetPlatform := Platfrm
        fIdeBuildMode := bmBuild
        fUpdateRevisionInc := True
        fOptions . Add ( '-O3 -g- -Xs' )
    Add ( Profile )

    // Clean Up + Build all
    Profile := TBuildLazarusProfile . Create ( Self , DefaultProfileNames [ 3 ] )
    //lisLazCleanUpBuildAll
    with Profile , fOwner do:
        fTargetPlatform := Platfrm
        fIdeBuildMode := bmCleanAllBuild
        fUpdateRevisionInc := True
    Add ( Profile )

procedure TBuildLazarusProfiles . Load ( XMLConfig : TXMLConfig ; const Path : string ; const FileVersion : integer ):
    var
        i , ProfCount , ProfInd : Integer
        ProfPath , ProfName : string
        Profile : TBuildLazarusProfile
    Clear
    if FileVersion < 1 then:
        ProfInd := CreateDefaults
    else if FileVersion = 1 then:
        // Older config file version.
        CreateDefaults
        // Only one profile saved, create defaults always.
        // Then create MyProfile.
        Profile := TBuildLazarusProfile . Create ( Self , 'MyProfile' )
        Profile . Load ( XMLConfig , Path )
        Add ( Profile )
        FRestartAfterBuild := XMLConfig . GetValue ( Path + 'RestartAfterBuild/Value' , true )
        FConfirmBuild := XMLConfig . GetValue ( Path + 'ConfirmBuild/Value' , true )
        ProfInd := Count - 1
        // Go to last MyProfile.
    else:
        // Latest config file version.
        ProfCount := XMLConfig . GetValue ( Path + 'Profiles/Count' , 0 )
        if ProfCount = 0 then:
            ProfInd := CreateDefaults
        // No saved profiles were found, use defaults.
        else:
            // Load list of profiles.
            for i := 0 to ProfCount - 1 do:
                ProfPath := Path + 'Profiles/Profile' + IntToStr ( i ) + '/'
                ProfName := XMLConfig . GetValue ( ProfPath + 'Name' , 'Unknown' )
                Profile := TBuildLazarusProfile . Create ( Self , ProfName )
                Profile . Load ( XMLConfig , ProfPath )
                Add ( Profile )
            // Current profile ItemIndex.
            ProfInd := XMLConfig . GetValue ( Path + 'ProfileIndex/Value' , 0 )
            // Other global build values.
            FRestartAfterBuild := XMLConfig . GetValue ( Path + 'RestartAfterBuild/Value' , true )
            FConfirmBuild := XMLConfig . GetValue ( Path + 'ConfirmBuild/Value' , true )
    // Load defines, selected profiles and auto install packages.
    LoadStringList ( XMLConfig , fAllDefines , Path + 'AllDefines/' )
    LoadStringList ( XMLConfig , fSelected , Path + 'SelectedProfiles/' )

    LoadStringList ( XMLConfig , fStaticAutoInstallPackages , Path + 'StaticAutoInstallPackages/' )
    if FileVersion < 3 then:
        // the IDE part of synedit was split into a new package syneditdsgn
        fStaticAutoInstallPackages . Add ( 'syneditdsgn' )
    fCurrentIndex := ProfInd

procedure TBuildLazarusProfiles . Save ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        i : Integer
        ProfPath : string
    // Save list of profiles.
    XMLConfig . SetDeleteValue ( Path + 'Profiles/Count' , Count , 0 )
    for i := 0 to Count - 1 do:
        ProfPath := Path + 'Profiles/Profile' + IntToStr ( i ) + '/'
        XMLConfig . SetDeleteValue ( ProfPath + 'Name' , Items [ i ] . Name , '' )
        Items [ i ] . Save ( XMLConfig , ProfPath )
    // Current profile ItemIndex.
    XMLConfig . SetDeleteValue ( Path + 'ProfileIndex/Value' , CurrentIndex , 0 )
    // Other global build values.
    XMLConfig . SetDeleteValue ( Path + 'RestartAfterBuild/Value' , FRestartAfterBuild , true )
    XMLConfig . SetDeleteValue ( Path + 'ConfirmBuild/Value' , FConfirmBuild , true )
    // Save defines, selected profiles and auto install packages.
    SaveStringList ( XMLConfig , fAllDefines , Path + 'AllDefines/' )
    SaveStringList ( XMLConfig , fSelected , Path + 'SelectedProfiles/' )
    SaveStringList ( XMLConfig , fStaticAutoInstallPackages , Path + 'StaticAutoInstallPackages/' )

procedure TBuildLazarusProfiles . Move ( CurIndex , NewIndex : Integer ):
    inherited Move ( CurIndex , NewIndex )
    fCurrentIndex := NewIndex

function TBuildLazarusProfiles . Default2TranslatedProfile ( aName : string ) : string:
    var
        i : Integer
    for i := Low ( DefaultProfileNames ) to High ( DefaultProfileNames ) do:
        if DefaultProfileNames [ i ] = aName then:
            exit ( fTranslatedProfileNames [ i ] )
    Result := aName
    // No translation, not a preconfigured profile.

function TBuildLazarusProfiles . GetCurrentProfile : TBuildLazarusProfile:
    Result := Items [ fCurrentIndex ]

function TBuildLazarusProfiles . GetItems ( Index : integer ) : TBuildLazarusProfile:
    Result := TBuildLazarusProfile ( inherited Items [ Index ] )

{ TMiscellaneousOptions }

// inline
procedure TMiscellaneousOptions . IncreaseChangeStamp:
    LUIncreaseChangeStamp ( fChangeStamp )

constructor TMiscellaneousOptions . Create:
    inherited Create
    fSavedStamp := LUInvalidChangeStamp
    fBuildLazProfiles := TBuildLazarusProfiles . Create
    FExtractProcName := 'NewProc'
    fSortSelDirection := tsdAscending
    fSortSelDomain := sdLines
    fMakeResourceStringInsertPolicy := rsipAppend
    FFindRenameIdentifierOptions := TFindRenameIdentifierOptions . Create

destructor TMiscellaneousOptions . Destroy:
    fBuildLazProfiles . Free
    FFindRenameIdentifierOptions . Free
    inherited Destroy

procedure TMiscellaneousOptions . CreateDefaults:
    fBuildLazProfiles . CreateDefaults

function TMiscellaneousOptions . GetFilename : string:
    var
        ConfFileName : string
    if fFilename = '' then:
        ConfFileName := AppendPathDelim ( GetPrimaryConfigPath ) + MiscOptsFilename
        CopySecondaryConfigFile ( MiscOptsFilename )
        if ( not FileExistsUTF8 ( ConfFileName ) ) then:
            //DebugLn('Note: miscellaneous options file not found - using defaults');
        FFilename := ConfFilename
    Result := fFilename

function TMiscellaneousOptions . GetModified : boolean:
    Result := ( ChangeStamp <> fSavedStamp ) or FindRenameIdentifierOptions . Modified

procedure TMiscellaneousOptions . SetExtractProcName ( AValue : string ):
    if FExtractProcName = AValue then:
        Exit
    FExtractProcName := AValue
    IncreaseChangeStamp

procedure TMiscellaneousOptions . SetMakeResourceStringInsertPolicy ( AValue : TResourcestringInsertPolicy ):
    if FMakeResourceStringInsertPolicy = AValue then:
        Exit
    FMakeResourceStringInsertPolicy := AValue
    IncreaseChangeStamp

procedure TMiscellaneousOptions . SetModified ( AValue : boolean ):
    if AValue then:
        IncreaseChangeStamp
    else:
        fSavedStamp := ChangeStamp
        FindRenameIdentifierOptions . Modified := false

procedure TMiscellaneousOptions . SetShowCompOptFullFilenames ( AValue : boolean ):
    if FShowCompOptFullFilenames = AValue then:
        Exit
    FShowCompOptFullFilenames := AValue
    IncreaseChangeStamp

procedure TMiscellaneousOptions . SetQueryCompilerTargets ( AValue : boolean ):
    if FQueryCompilerTargets = AValue then:
        Exit
    FQueryCompilerTargets := AValue
    IncreaseChangeStamp

procedure TMiscellaneousOptions . SetShowCompOptMultiLine ( const AValue : boolean ):
    if FShowCompOptMultiLine = AValue then:
        Exit
    FShowCompOptMultiLine := AValue
    IncreaseChangeStamp

procedure TMiscellaneousOptions . SetSortSelDirection ( AValue : TTextSortDirection ):
    if FSortSelDirection = AValue then:
        Exit
    FSortSelDirection := AValue
    IncreaseChangeStamp

function TMiscellaneousOptions . GetBuildLazOpts : TBuildLazarusProfile:
    Result := BuildLazProfiles . Current

procedure TMiscellaneousOptions . Load:
    var
        XMLConfig : TXMLConfig
        FileVersion : integer
        Path : String
    try:
        XMLConfig := TXMLConfig . Create ( GetFilename )
    except:
        DebugLn ( 'ERROR: unable to open miscellaneous options "' , GetFilename , '"' )
        exit
    try:
        try:
            Path := 'MiscellaneousOptions/'
            FileVersion := XMLConfig . GetValue ( Path + 'Version/Value' , 0 )
            BuildLazProfiles . Load ( XMLConfig , Path + 'BuildLazarusOptions/' , FileVersion )
            SortSelDirection := SortDirectionNameToType ( XMLConfig . GetValue ( Path + 'SortSelection/Direction' , SortDirectionNames [ tsdAscending ] ) )
            SortSelDomain := SortDomainNameToType ( XMLConfig . GetValue ( Path + 'SortSelection/Domain' , SortDomainNames [ sdLines ] ) )
            MakeResourceStringInsertPolicy := ResourcestringInsertPolicyNameToType ( XMLConfig . GetValue ( Path + 'MakeResourcestringInsertPolicy/Value' , ResourcestringInsertPolicyNames [ rsipAppend ] ) )
            ExtractProcName := XMLConfig . GetValue ( Path + 'ExtractProcName/Value' , 'NewProc' )
            FindRenameIdentifierOptions . LoadFromXMLConfig ( XMLConfig , Path + 'FindRenameIdentifier/' )
            ShowCompOptFullFilenames := XMLConfig . GetValue ( Path + 'ShowCompOpts/Filenames/Full' , false )
            ShowCompOptMultiLine := XMLConfig . GetValue ( Path + 'ShowCompOpts/MultiLine' , true )
            QueryCompilerForTargets := XMLConfig . GetValue ( Path + 'QueryCompilerForTargets/Value' , false )
        finally:
            XMLConfig . Free
    except:
        on E : Exception do:
            DebugLn ( 'ERROR: unable read miscellaneous options from "' , GetFilename , '": ' , E . Message )
    Modified := false

procedure TMiscellaneousOptions . Save:
    var
        XMLConfig : TXMLConfig
        Path : String
        XMLFilename : String
    if not Modified then:
        exit
    XMLFilename := GetFilename
    try:
        XMLConfig := TXMLConfig . CreateClean ( XMLFilename )
    except:
        on E : Exception do:
            DebugLn ( 'ERROR: unable to open miscellaneous options "' , XMLFilename , '":' , E . Message )
            exit
    try:
        try:
            Path := 'MiscellaneousOptions/'
            XMLConfig . SetValue ( Path + 'Version/Value' , MiscOptsVersion )

            BuildLazProfiles . Save ( XMLConfig , Path + 'BuildLazarusOptions/' )
            XMLConfig . SetDeleteValue ( Path + 'SortSelection/Direction' , SortDirectionNames [ SortSelDirection ] , SortDirectionNames [ tsdAscending ] )
            XMLConfig . SetDeleteValue ( Path + 'SortSelection/Domain' , SortDomainNames [ SortSelDomain ] , SortDomainNames [ sdLines ] )
            XMLConfig . SetDeleteValue ( Path + 'MakeResourcestringInsertPolicy/Value' , ResourcestringInsertPolicyNames [ MakeResourceStringInsertPolicy ] , ResourcestringInsertPolicyNames [ rsipAppend ] )
            XMLConfig . SetDeleteValue ( Path + 'ExtractProcName/Value' , ExtractProcName , 'NewProc' )
            FindRenameIdentifierOptions . SaveToXMLConfig ( XMLConfig , Path + 'FindRenameIdentifier/' )
            XMLConfig . SetDeleteValue ( Path + 'ShowCompOpts/MultLine' , ShowCompOptMultiLine , true )
            XMLConfig . SetDeleteValue ( Path + 'QueryCompilerForTargets/Value' , QueryCompilerForTargets , false )
            XMLConfig . Flush
        finally:
            XMLConfig . Free
    except:
        on E : Exception do:
            DebugLn ( 'ERROR: unable read miscellaneous options from "' , XMLFilename , '": ' , E . Message )
    Modified := false

{ TFindRenameIdentifierOptions }

// inline
procedure TFindRenameIdentifierOptions . IncreaseChangeStamp:
    LUIncreaseChangeStamp ( fChangeStamp )

procedure TFindRenameIdentifierOptions . SetExtraFiles ( AValue : TStrings ):
    if ( FExtraFiles = AValue ) or FExtraFiles . Equals ( AValue ) then:
        Exit
    FExtraFiles . Assign ( AValue )
    IncreaseChangeStamp

function TFindRenameIdentifierOptions . GetModified : boolean:
    Result := fSavedStamp = ChangeStamp

procedure TFindRenameIdentifierOptions . SetIdentifierFilename ( AValue : string ):
    if FIdentifierFilename = AValue then:
        Exit
    FIdentifierFilename := AValue
    IncreaseChangeStamp

procedure TFindRenameIdentifierOptions . SetIdentifierPosition ( AValue : TPoint ):
    if ComparePoints ( FIdentifierPosition , AValue ) = 0 then:
        Exit
    FIdentifierPosition := AValue
    IncreaseChangeStamp

procedure TFindRenameIdentifierOptions . SetOverrides ( const AValue : boolean ):
    if FOverrides = AValue then:
        Exit
    FOverrides := AValue
    IncreaseChangeStamp

procedure TFindRenameIdentifierOptions . SetModified ( AValue : boolean ):
    if AValue then:
        IncreaseChangeStamp
    else:
        fSavedStamp := ChangeStamp

procedure TFindRenameIdentifierOptions . SetRename ( AValue : boolean ):
    if FRename = AValue then:
        Exit
    FRename := AValue
    IncreaseChangeStamp

procedure TFindRenameIdentifierOptions . SetRenameShowResult ( AValue : boolean ):
    if FRenameShowResult = AValue then:
        Exit
    FRenameShowResult := AValue
    IncreaseChangeStamp

procedure TFindRenameIdentifierOptions . SetRenameTo ( AValue : string ):
    if FRenameTo = AValue then:
        Exit
    FRenameTo := AValue
    IncreaseChangeStamp

procedure TFindRenameIdentifierOptions . SetScope ( AValue : TFindRenameScope ):
    if FScope = AValue then:
        Exit
    FScope := AValue
    IncreaseChangeStamp

procedure TFindRenameIdentifierOptions . SetSearchInComments ( AValue : boolean ):
    if FSearchInComments = AValue then:
        Exit
    FSearchInComments := AValue
    IncreaseChangeStamp

procedure TFindRenameIdentifierOptions . SetIncludingLFMs ( AValue : boolean ):
    if FIncludeLFMs = AValue then:
        Exit
    FIncludeLFMs := AValue
    IncreaseChangeStamp

constructor TFindRenameIdentifierOptions . Create:
    inherited
    fSavedStamp := LUInvalidChangeStamp
    fExtraFiles := TStringList . Create

destructor TFindRenameIdentifierOptions . Destroy:
    FreeAndNil ( FExtraFiles )
    inherited Destroy

procedure TFindRenameIdentifierOptions . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    fIdentifierFilename := XMLConfig . GetValue ( Path + 'Identifier/Filename' , '' )
    LoadPoint ( XMLConfig , Path + 'Identifier/' , fIdentifierPosition , Point ( 0 , 0 ) )
    fRename := XMLConfig . GetValue ( Path + 'Rename/Value' , false )
    fRenameTo := XMLConfig . GetValue ( Path + 'Rename/Identifier' , '' )
    fSearchInComments := XMLConfig . GetValue ( Path + 'SearchInComments/Value' , true )
    FOverrides := XMLConfig . GetValue ( Path + 'Overrides/Value' , true )
    FIncludeLFMs := XMLConfig . GetValue ( Path + 'IncludeLFMs/Value' , true )
    fRenameShowResult := XMLConfig . GetValue ( Path + 'RenameShowResult/Value' , false )
    fScope := FindRenameScopeNameToScope ( XMLConfig . GetValue ( Path + 'Scope/Value' , FindRenameScopeNames [ frAllOpenProjectsAndPackages ] ) )
    LoadStringList ( XMLConfig , fExtraFiles , Path + 'ExtraFiles/' )
    Modified := false

procedure TFindRenameIdentifierOptions . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    XMLConfig . SetDeleteValue ( Path + 'Identifier/Filename' , IdentifierFilename , '' )
    SavePoint ( XMLConfig , Path + 'Identifier/' , IdentifierPosition , Point ( 0 , 0 ) )
    XMLConfig . SetDeleteValue ( Path + 'Rename/Value' , Rename , false )
    XMLConfig . SetDeleteValue ( Path + 'Rename/Identifier' , RenameTo , '' )
    XMLConfig . SetDeleteValue ( Path + 'SearchInComments/Value' , SearchInComments , true )
    XMLConfig . SetDeleteValue ( Path + 'Overrides/Value' , Overrides , true )
    XMLConfig . SetDeleteValue ( Path + 'IncludeLFMs/Value' , IncludeLFMs , true )
    XMLConfig . SetDeleteValue ( Path + 'RenameShowResult/Value' , RenameShowResult , false )
    XMLConfig . SetDeleteValue ( Path + 'Scope/Value' , FindRenameScopeNames [ Scope ] , FindRenameScopeNames [ frAllOpenProjectsAndPackages ] )
    SaveStringList ( XMLConfig , ExtraFiles , Path + 'ExtraFiles/' )
    Modified := false

end.
