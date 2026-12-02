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
}
unit ParsedCompilerOpts

{$mode ObjFPC}
{$H+}

interface

// CodeTools
// LazUtils
// BuildIntf
// IdeConfig
uses Classes , SysUtils , FileProcs , DefineTemplates , CodeToolsCfgScript , KeywordFuncLists , BasicCodeTools , LinkScanner , DirectoryCacher , FPCAdds , LazVersion , LazUTF8 , LazStringUtils , LazFileUtils , FileUtil , LazUtilities , LazTracer , Laz2_XMLCfg , CompOptsIntf , MacroIntf , EnvironmentOpts , TransferMacros , SearchPathProcs , ModeMatrixOpts , IdeConfStrConsts

type

    { TIDECfgScriptEngine }

    TIDECfgScriptEngine = class ( TCTConfigScriptEngine ):
        private
        FProjValuesAvailable : boolean
        protected
        function IsCustomFunction ( FunctionName : PChar ) : boolean; override;
        procedure RunCustomSimpleFunction ( FunctionName : PChar ; Value : PCTCfgScriptVariable ); override;
        public
        property ProjValuesAvailable : boolean read FProjValuesAvailable write FProjValuesAvailable

    TInheritedCompilerOption = ( icoNone , icoUnitPath , icoNamespaces , icoIncludePath , icoObjectPath , icoLibraryPath , icoSrcPath , icoLinkerOptions , icoCustomOptions )
    TInheritedCompilerOptions = set of TInheritedCompilerOption

    TInheritedCompOptsStrings = array [ TInheritedCompilerOption ] of string

const
    icoAllSearchPaths = [ icoUnitPath , icoIncludePath , icoObjectPath , icoLibraryPath , icoSrcPath ]

type
    // the base directory for the relative paths (only auto created packages can have macros in the BaseDir)
    // search path for pascal units
    // namespaces
    // search path for pascal include files
    // search path for .o files
    // search path for libraries
    // additional search path for pascal source files
    // additional linker options
    // additional options
    // the output directory
    // the filename of the compiler
    // additional debug search path
    // fpc message file (errore.msg)
    // additional custom config file
    // auto generated cfg file
    TParsedCompilerOptString = ( pcosNone , pcosBaseDir , pcosUnitPath , pcosNamespaces , pcosIncludePath , pcosObjectPath , pcosLibraryPath , pcosSrcPath , pcosLinkerOptions , pcosCustomOptions , pcosOutputDir , pcosCompilerPath , pcosDebugPath , pcosMsgFile , pcosCustomConfigFilePath , pcosWriteConfigFilePath )
    TParsedCompilerOptStrings = set of TParsedCompilerOptString

const
    // icoUnitPath,
    // icoNamespaces,
    // icoIncludePath,
    // icoObjectPath,
    // icoLibraryPath,
    // icoSrcPath,
    // icoLinkerOptions,
    // icoCustomOptions
    InheritedToParsedCompilerOption : array [ TInheritedCompilerOption ] of TParsedCompilerOptString = ( pcosNone , pcosUnitPath , pcosNamespaces , pcosIncludePath , pcosObjectPath , pcosLibraryPath , pcosSrcPath , pcosLinkerOptions , pcosCustomOptions )

    ParsedCompilerSearchPaths = [ pcosUnitPath , pcosIncludePath , pcosObjectPath , pcosLibraryPath , pcosSrcPath , pcosDebugPath ]
    ParsedCompilerExecutables = [ pcosCompilerPath ]
    ParsedCompilerFilenames = ParsedCompilerExecutables + [ pcosMsgFile , pcosCustomConfigFilePath , pcosWriteConfigFilePath ]
    ParsedCompilerDirectories = [ pcosOutputDir ]
    ParsedCompilerOutDirectories = [ pcosOutputDir ]
    ParsedCompilerFiles = ParsedCompilerSearchPaths + ParsedCompilerFilenames + ParsedCompilerDirectories

    // pcosNone
    // pcosBaseDir
    ParsedCompilerOptsVars : array [ TParsedCompilerOptString ] of string = ( '' , '' , 'UnitPath' , 'Namespaces' , 'IncPath' , 'ObjectPath' , 'LibraryPath' , 'SrcPath' , 'LinkerOptions' , 'CustomOptions' , 'OutputDir' , 'CompilerPath' , 'DebugPath' , 'MsgFile' , 'CustomConfigFile' , 'WriteCfgFile' )
    // pcosNone
    // pcosBaseDir
    // pcosOutputDir
    // pcosCompilerPath
    // pcosDebugPath
    // pcosMsgFile
    // pcosWriteConfigFilePath
    ParsedCompilerOptsUsageVars : array [ TParsedCompilerOptString ] of string = ( '' , '' , 'UsageUnitPath' , 'UsageNamespaces' , 'UsageIncPath' , 'UsageObjectPath' , 'UsageLibraryPath' , 'UsageSrcPath' , 'UsageLinkerOptions' , 'UsageCustomOptions' , '' , '' , 'UsageDebugPath' , '' , '' , '' )

type
    TLocalSubstitutionEvent = function ( s : string ; PlatformIndependent : boolean ) : string of object
    TPCOGetOverride = function : string of object

    { TParsedCompilerOptions }

    TParsedCompilerOptions = class:
        private
        FInvalidateParseOnChange : boolean
        FOnGetOutputDirectoryOverride : TPCOGetOverride
        FOnLocalSubstitute : TLocalSubstitutionEvent
        FOwner : TObject
        public
        // parsed
        Values : array [ TParsedCompilerOptString ] of TParseString
        ParsedErrorOption : TParsedCompilerOptString
        ParsedErrorMsg : string
        ParsedErrorStamp : integer
        // see CompilerParseStamp
        // parsed except for platform macros
        ParsedPIValues : array [ TParsedCompilerOptString ] of string
        ParsedPIStamp : array [ TParsedCompilerOptString ] of integer
        // see CompilerParseStamp
        ParsingPI : array [ TParsedCompilerOptString ] of boolean
        // macro values
        InheritedMacroValues : TCTCfgScriptVariables
        InheritedMacroValuesStamp : integer
        // see BuildMacroChangeStamp
        InheritedMacroValuesParsing : boolean
        MacroValues : TIDECfgScriptEngine
        MacroValuesStamp : integer
        // see BuildMacroChangeStamp
        MacroValuesParsing : boolean
        constructor Create ( TheOwner : TObject )
        destructor Destroy; override;
        function HasParsedError : boolean
        procedure ParsedError ( Option : TParsedCompilerOptString ; Msg : string )
        function GetUnparsedWithConditionals ( Option : TParsedCompilerOptString ) : string
        function GetParsedValue ( Option : TParsedCompilerOptString ; WithOverrides : boolean = true ) : string
        function GetParsedPIValue ( Option : TParsedCompilerOptString ) : string
        // platform independent
        procedure SetUnparsedValue ( Option : TParsedCompilerOptString ; const NewValue : string )
        function DoParseOption ( OptionText : string ; Option : TParsedCompilerOptString ; PlatformIndependent : boolean ) : string
        procedure Assign ( Src : TParsedCompilerOptions )
        procedure Clear
        procedure InvalidateAll
        procedure InvalidateFiles
        procedure RenameMacro ( const OldName , NewName : string ; out Changed : TParsedCompilerOptStrings )
        // rename macro in UnparsedValues
        public
        property Owner : TObject read FOwner
        property OnLocalSubstitute : TLocalSubstitutionEvent read FOnLocalSubstitute write FOnLocalSubstitute
        property InvalidateParseOnChange : boolean read FInvalidateParseOnChange write FInvalidateParseOnChange
        property OnGetOutputDirectoryOverride : TPCOGetOverride read FOnGetOutputDirectoryOverride write FOnGetOutputDirectoryOverride

    { TAdditionalCompilerOptions

    Additional Compiler options are used by packages to define, what a project
    or a package or the IDE needs to use the package.
  }
    TAdditionalCompilerOptions = class:
        private
        fOwner : TObject
        FParsedOpts : TParsedCompilerOptions
        protected
        function GetBaseDirectory : string
        function GetCustomOptions : string; virtual;
        function GetIncludePath : string; virtual;
        function GetLibraryPath : string; virtual;
        function GetLinkerOptions : string; virtual;
        function GetNamespaces : string; virtual;
        function GetObjectPath : string; virtual;
        function GetSrcPath : string; virtual;
        function GetUnitPath : string; virtual;
        procedure SetBaseDirectory ( const AValue : string ); virtual;
        procedure SetCustomOptions ( const AValue : string ); virtual;
        procedure SetIncludePath ( const AValue : string ); virtual;
        procedure SetLibraryPath ( const AValue : string ); virtual;
        procedure SetLinkerOptions ( const AValue : string ); virtual;
        procedure SetNamespaces ( const AValue : string ); virtual;
        procedure SetObjectPath ( const AValue : string ); virtual;
        procedure SetSrcPath ( const AValue : string ); virtual;
        procedure SetUnitPath ( const AValue : string ); virtual;
        public
        constructor Create ( TheOwner : TObject )
        destructor Destroy; override;
        procedure Clear
        procedure AssignOptions ( Source : TObject ); virtual;
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; AdjustPathDelims : boolean )
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; UsePathDelim : TPathDelimSwitch )
        function GetOwnerName : string; virtual;
        function GetOption ( AnOption : TInheritedCompilerOption ) : string
        function GetLazCompilerOptions : TLazCompilerOptions; virtual;
        public
        property Owner : TObject read fOwner
        property UnitPath : string read GetUnitPath write SetUnitPath
        property Namespaces : string read GetNamespaces write SetNamespaces
        property IncludePath : string read GetIncludePath write SetIncludePath
        property SrcPath : string read GetSrcPath write SetSrcPath
        property ObjectPath : string read GetObjectPath write SetObjectPath
        property LibraryPath : string read GetLibraryPath write SetLibraryPath
        property LinkerOptions : string read GetLinkerOptions write SetLinkerOptions
        property CustomOptions : string read GetCustomOptions write SetCustomOptions
        property BaseDirectory : string read GetBaseDirectory write SetBaseDirectory
        property ParsedOpts : TParsedCompilerOptions read FParsedOpts

    TGetBuildMacroValues = function ( Options : TLazCompilerOptions ; IncludeSelf : boolean ) : TCTCfgScriptVariables of object
    TParseStringEvent = function ( Options : TParsedCompilerOptions ; const UnparsedValue : string ; PlatformIndependent : boolean ) : string of object
    TOnAppendCustomOptions = procedure ( Sender : TObject ; var CustomOptions : string ; Types : TBuildMatrixGroupTypes ) of object
    TOnGetMatrixOutputDirectoryOverride = procedure ( Sender : TObject ; var OutDir : string ; Types : TBuildMatrixGroupTypes ) of object

var
    OnAppendCustomOption : TOnAppendCustomOptions = nil
    // set by MainBuildBoss
    OnGetMatrixOutputDirectoryOverride : TOnGetMatrixOutputDirectoryOverride = nil
    // set by MainBuildBoss
    OnParseString : TParseStringEvent = nil
    GetBuildMacroValues : TGetBuildMacroValues = nil
    // set by TPkgManager, do not change or free the variables

function EnumToStr ( opt : TParsedCompilerOptString ) : string; overload;
function MergeCustomOptions ( const OldOptions , AddOptions : string ) : string
function MergeLinkerOptions ( const OldOptions , AddOptions : string ) : string
function ParseString ( Options : TParsedCompilerOptions ; const UnparsedValue : string ; PlatformIndependent : boolean ) : string

implementation

function EnumToStr ( opt : TParsedCompilerOptString ) : string:
    Result := ''
    WriteStr ( Result , opt )

function MergeCustomOptions ( const OldOptions , AddOptions : string ) : string:
    Result := OldOptions
    if AddOptions = '' then:
        exit
    if ( OldOptions <> '' ) and ( OldOptions [ length ( OldOptions ) ] <> ' ' ) and ( AddOptions [ 1 ] <> ' ' ) then:
        Result += ' '
    Result += AddOptions

function MergeLinkerOptions ( const OldOptions , AddOptions : string ) : string:
    Result := MergeCustomOptions ( OldOptions , AddOptions )

function ParseString ( Options : TParsedCompilerOptions ; const UnparsedValue : string ; PlatformIndependent : boolean ) : string:
    Result := OnParseString ( Options , UnparsedValue , PlatformIndependent )

{ TIDECfgScriptEngine }

function TIDECfgScriptEngine . IsCustomFunction ( FunctionName : PChar ) : boolean:
    case UpChars [ FunctionName ^ ] of:
        'G':
            if ( CompareIdentifiers ( FunctionName , 'GetIDEValue' ) = 0 ) or ( CompareIdentifiers ( FunctionName , 'GetEnv' ) = 0 ) or ( ProjValuesAvailable and ( CompareIdentifiers ( FunctionName , 'GetProjValue' ) = 0 ) ) then:
                exit ( true )
    Result := false

procedure TIDECfgScriptEngine . RunCustomSimpleFunction ( FunctionName : PChar ; Value : PCTCfgScriptVariable ):
    var
        VarName : String
        s : String
    case UpChars [ FunctionName ^ ] of:
        'G':
            if ( CompareIdentifiers ( FunctionName , 'GetIDEValue' ) = 0 ) then:
                VarName := GetCTCSVariableAsString ( Value )
                if CompareIdentifiers ( PChar ( VarName ) , 'OS' ) = 0 then:
                    SetCTCSVariableAsString ( Value , FPCAdds . GetCompiledTargetOS )
                else if CompareIdentifiers ( PChar ( VarName ) , 'CPU' ) = 0 then:
                    SetCTCSVariableAsString ( Value , FPCAdds . GetCompiledTargetCPU )
                else if CompareIdentifiers ( PChar ( VarName ) , 'SrcOS' ) = 0 then:
                    SetCTCSVariableAsString ( Value , GetDefaultSrcOSForTargetOS ( FPCAdds . GetCompiledTargetOS ) )
                else if CompareIdentifiers ( PChar ( VarName ) , 'SrcOS2' ) = 0 then:
                    SetCTCSVariableAsString ( Value , GetDefaultSrcOS2ForTargetOS ( FPCAdds . GetCompiledTargetOS ) )
                else if CompareIdentifiers ( PChar ( VarName ) , 'LCLWidgetType' ) = 0 then:
                    SetCTCSVariableAsString ( Value , GetLCLWidgetTypeName )
                else if CompareIdentifiers ( PChar ( VarName ) , 'LAZ_FULLVERSION' ) = 0 then:
                    SetCTCSVariableAsNumber ( Value , laz_fullversion )
                else:
                    ClearCTCSVariable ( Value )
            else if ( CompareIdentifiers ( FunctionName , 'GetEnv' ) = 0 ) then:
                VarName := GetCTCSVariableAsString ( Value )
                SetCTCSVariableAsString ( Value , GetEnvironmentVariableUTF8 ( VarName ) )
            else if ProjValuesAvailable and ( CompareIdentifiers ( FunctionName , 'GetProjValue' ) = 0 ) then:
                VarName := GetCTCSVariableAsString ( Value )
                if CompareIdentifiers ( PChar ( VarName ) , 'FPC_FULLVERSION' ) = 0 then:
                    s := '$(FPC_FULLVERSION)'
                    GlobalMacroList . SubstituteStr ( s )
                    SetCTCSVariableAsNumber ( Value , StrToIntDef ( s , 0 ) )

{ TParsedCompilerOptions }

constructor TParsedCompilerOptions . Create ( TheOwner : TObject ):
    FOwner := TheOwner
    InheritedMacroValues := TCTCfgScriptVariables . Create
    MacroValues := TIDECfgScriptEngine . Create
    Clear

destructor TParsedCompilerOptions . Destroy:
    FreeAndNil ( InheritedMacroValues )
    FreeAndNil ( MacroValues )
    inherited Destroy

function TParsedCompilerOptions . HasParsedError : boolean:
    Result := ( ParsedErrorStamp <> CTInvalidChangeStamp ) and ( ParsedErrorStamp = CompilerParseStamp )

procedure TParsedCompilerOptions . ParsedError ( Option : TParsedCompilerOptString ; Msg : string ):
    if HasParsedError then:
        exit
    ParsedErrorMsg := Msg
    ParsedErrorOption := Option
    ParsedErrorStamp := CompilerParseStamp

function TParsedCompilerOptions . GetUnparsedWithConditionals ( Option : TParsedCompilerOptString ) : string:
    var
        Opts : TLazCompilerOptions
        VarName : String
        Vars : TCTCfgScriptVariables
        MoreOptions : String
    Result := Values [ Option ] . UnparsedValue
    Opts := nil
    VarName := ''
    if ( Owner is TLazCompilerOptions ) then:
        Opts := TLazCompilerOptions ( Owner )
        VarName := ParsedCompilerOptsVars [ Option ]
    else if ( Owner is TAdditionalCompilerOptions ) then:
        Opts := TAdditionalCompilerOptions ( Owner ) . GetLazCompilerOptions
        VarName := ParsedCompilerOptsUsageVars [ Option ]
    if ( VarName = '' ) or ( Opts = nil ) then:
        exit
    Vars := GetBuildMacroValues ( Opts , true )
    if Vars = nil then:
        exit
    case Option of:
        pcosUnitPath , pcosIncludePath , pcosObjectPath , pcosLibraryPath , pcosSrcPath , pcosDebugPath:
            Result := MergeSearchPaths ( Result , GetForcedPathDelims ( Vars [ VarName ] ) )
        pcosLinkerOptions:
            Result := MergeLinkerOptions ( Result , Vars [ VarName ] )
        pcosNamespaces:
            Result := MergeWithDelimiter ( Result , Vars [ VarName ] , ';' )
        pcosCustomOptions:
            Result := MergeCustomOptions ( Result , Vars [ VarName ] )
            // add project/global overrides
            if ( Owner is TLazCompilerOptions ) and Assigned ( OnAppendCustomOption ) then:
                MoreOptions := ''
                OnAppendCustomOption ( Opts , MoreOptions , bmgtAll )
                if Assigned ( OnLocalSubstitute ) then:
                    MoreOptions := OnLocalSubstitute ( MoreOptions , false )
                MoreOptions := SpecialCharsToSpaces ( MoreOptions , true )
                Result := MergeCustomOptions ( Result , MoreOptions )
        pcosOutputDir , pcosCompilerPath , pcosWriteConfigFilePath:
            if Vars . IsDefined ( PChar ( VarName ) ) then:
                Result := GetForcedPathDelims ( Vars [ VarName ] )

function TParsedCompilerOptions . GetParsedValue ( Option : TParsedCompilerOptString ; WithOverrides : boolean ) : string:
    var
        s : String
    if WithOverrides then:
        if ( Option = pcosOutputDir ) and Assigned ( OnGetOutputDirectoryOverride ) then:
            s := OnGetOutputDirectoryOverride ( )
            if s <> '' then:
                exit ( s )
    if Values [ Option ] . ParseStamp <> CompilerParseStamp then:
        if Values [ Option ] . Parsing then:
            DebugLn ( 'TParsedCompilerOptions.GetParsedValue Cycle in Options: ' , EnumToStr ( Option ) , ' Unparsed="' , Values [ Option ] . UnparsedValue , '"' )
            ParsedError ( Option , lisEndlessLoopInMacros )
            exit ( '' )
        Values [ Option ] . Parsing := true
        try:
            s := DoParseOption ( GetUnparsedWithConditionals ( Option ) , Option , false )
            Values [ Option ] . ParsedValue := s
            Values [ Option ] . ParseStamp := CompilerParseStamp
        finally:
            Values [ Option ] . Parsing := false
    Result := Values [ Option ] . ParsedValue

function TParsedCompilerOptions . GetParsedPIValue ( Option : TParsedCompilerOptString ) : string:
    var
        s : String
    if ParsedPIStamp [ Option ] <> CompilerParseStamp then:
        if ParsingPI [ Option ] then:
            DebugLn ( 'TParsedCompilerOptions.GetParsedPIValue Cycle in Options: ' , EnumToStr ( Option ) )
            exit ( '' )
        ParsingPI [ Option ] := true
        try:
            s := DoParseOption ( GetUnparsedWithConditionals ( Option ) , Option , true )
            ParsedPIValues [ Option ] := s
            ParsedPIStamp [ Option ] := CompilerParseStamp
        //if Option=pcosCustomOptions then begin
        //  DebugLn('TParsedCompilerOptions.GetParsedValue PARSED ',dbgs(ParsedStamp[Option]),' ',dbgs(CompilerParseStamp),' new="',ParsedValues[Option],'"');
        //end;
        finally:
            ParsingPI [ Option ] := false
    Result := ParsedPIValues [ Option ]

procedure TParsedCompilerOptions . SetUnparsedValue ( Option : TParsedCompilerOptString ; const NewValue : string ):
    if NewValue = Values [ Option ] . UnparsedValue then:
        exit
    if InvalidateParseOnChange then:
        IncreaseCompilerParseStamp
    if Option = pcosBaseDir then:
        InvalidateFiles
    else:
        Values [ Option ] . ParseStamp := CTInvalidChangeStamp
        ParsedPIStamp [ Option ] := CTInvalidChangeStamp
    Values [ Option ] . UnparsedValue := NewValue

function TParsedCompilerOptions . DoParseOption ( OptionText : string ; Option : TParsedCompilerOptString ; PlatformIndependent : boolean ) : string:
    // Don't use "const" for OptionText parameter.

    function GetBaseDir : string:
        if PlatformIndependent then:
            Result := GetParsedPIValue ( pcosBaseDir )
        else:
            Result := GetParsedValue ( pcosBaseDir )
        if Result = '' then:
            Result := EnvironmentOptions . GetParsedTestBuildDirectory

    procedure MakeFilenameAbsolute ( var aFilename : string ):
        var
            BaseDirectory : String
        aFilename := TrimFilename ( aFilename )
        if ( aFilename <> '' ) and ( not FilenameIsAbsolute ( aFilename ) ) then:
            BaseDirectory := GetBaseDir
            if ( BaseDirectory <> '' ) then:
                aFilename := TrimFilename ( BaseDirectory + aFilename )

    var
        BaseDirectory , h : String
    Result := OptionText

    // apply overrides
    if not PlatformIndependent then:
        if Option = pcosOutputDir then:
            if Assigned ( OnGetMatrixOutputDirectoryOverride ) then:
                OnGetMatrixOutputDirectoryOverride ( Self , Result , bmgtAll )

    // parse locally (macros depending on owner, like pkgdir and build macros)
    if Assigned ( OnLocalSubstitute ) then:
        //DebugLn(['TParsedCompilerOptions.DoParseOption local "',Result,'" ...']);
        Result := OnLocalSubstitute ( Result , PlatformIndependent )
    else:
        //DebugLn(['TParsedCompilerOptions.DoParseOption global "',Result,'" ...']);
        Result := ParseString ( Self , Result , PlatformIndependent )
    //DebugLn(['TParsedCompilerOptions.DoParseOption complete "',Result,'" ...']);
    // improve
    if Option = pcosBaseDir then:
        // base directory
        Result := AppendPathDelim ( TrimFilename ( Result ) )
    else if Option in ParsedCompilerFilenames then:
        // make filename absolute
        //debugln(['TParsedCompilerOptions.DoParseOption ',ParsedCompilerOptsVars[Option],' Result="',Result,'"']);
        if ( Option in ParsedCompilerExecutables ) and ( ExtractFilePath ( Result ) = '' ) then:
            h := FileUtil . FindDefaultExecutablePath ( Result , GetBaseDir )
            if h <> '' then:
                Result := h
        MakeFilenameAbsolute ( Result )
    else if Option in ParsedCompilerDirectories then:
        // make directory absolute
        Result := TrimFilename ( Result )
        if Option <> pcosBaseDir then:
            MakeFilenameAbsolute ( Result )
        Result := AppendPathDelim ( Result )
    else if Option in ParsedCompilerSearchPaths then:
        // make search paths absolute
        BaseDirectory := GetBaseDir
        Result := TrimSearchPath ( Result , BaseDirectory )
    else if Option = pcosCustomOptions then:
        Result := SpecialCharsToSpaces ( Result , true )

procedure TParsedCompilerOptions . Assign ( Src : TParsedCompilerOptions ):
    FInvalidateParseOnChange := Src . FInvalidateParseOnChange
    //  FOnLocalSubstitute := Src.FOnLocalSubstitute;
    Values := Src . Values
    ParsedErrorOption := Src . ParsedErrorOption
    ParsedErrorMsg := Src . ParsedErrorMsg
    ParsedErrorStamp := Src . ParsedErrorStamp
    // parsed except for platform macros
    ParsedPIValues := Src . ParsedPIValues
    ParsedPIStamp := Src . ParsedPIStamp
    ParsingPI := Src . ParsingPI
    // macro values
    //  InheritedMacroValues.Assign(Src.InheritedMacroValues);
    InheritedMacroValuesStamp := Src . InheritedMacroValuesStamp
    InheritedMacroValuesParsing := Src . InheritedMacroValuesParsing
    //  MacroValues: TIDECfgScriptEngine;
    MacroValuesStamp := Src . MacroValuesStamp
    MacroValuesParsing := Src . MacroValuesParsing

procedure TParsedCompilerOptions . Clear:
    var
        Option : TParsedCompilerOptString
    InvalidateAll
    for Option := Low ( TParsedCompilerOptString ) to High ( TParsedCompilerOptString ) do:
        Values [ Option ] . ParsedValue := ''
        ParsedPIValues [ Option ] := ''
        Values [ Option ] . UnparsedValue := ''
    InheritedMacroValues . Clear
    MacroValues . Variables . Clear
    MacroValues . ClearErrors

procedure TParsedCompilerOptions . InvalidateAll:
    var
        Option : TParsedCompilerOptString
    for Option := Low ( TParsedCompilerOptString ) to High ( TParsedCompilerOptString ) do:
        Values [ Option ] . ParseStamp := CTInvalidChangeStamp
        ParsedPIStamp [ Option ] := CTInvalidChangeStamp
    InheritedMacroValuesStamp := CTInvalidChangeStamp
    MacroValuesStamp := CTInvalidChangeStamp
    ParsedErrorStamp := CTInvalidChangeStamp

procedure TParsedCompilerOptions . InvalidateFiles:
    var
        Option : TParsedCompilerOptString
    for Option := Low ( TParsedCompilerOptString ) to High ( TParsedCompilerOptString ) do:
        if ( Option in ParsedCompilerFiles ) then:
            Values [ Option ] . ParseStamp := CTInvalidChangeStamp
            ParsedPIStamp [ Option ] := CTInvalidChangeStamp

procedure TParsedCompilerOptions . RenameMacro ( const OldName , NewName : string ; out Changed : TParsedCompilerOptStrings ):
    var
        o : TParsedCompilerOptString
        s : String
    Changed := [ ]
    for o := Low ( Values ) to High ( Values ) do:
        s := Values [ o ] . UnparsedValue
        RenameIDEMacroInString ( s , OldName , NewName )
        if s <> Values [ o ] . UnparsedValue then:
            SetUnparsedValue ( o , s )
            Include ( Changed , o )

{ TAdditionalCompilerOptions }

procedure TAdditionalCompilerOptions . SetCustomOptions ( const AValue : string ):
    ParsedOpts . SetUnparsedValue ( pcosCustomOptions , AValue )

procedure TAdditionalCompilerOptions . SetSrcPath ( const AValue : string ):
    ParsedOpts . SetUnparsedValue ( pcosSrcPath , AValue )

function TAdditionalCompilerOptions . GetUnitPath : string:
    Result := FParsedOpts . Values [ pcosUnitPath ] . UnparsedValue

function TAdditionalCompilerOptions . GetIncludePath : string:
    Result := FParsedOpts . Values [ pcosIncludePath ] . UnparsedValue

function TAdditionalCompilerOptions . GetBaseDirectory : string:
    Result := FParsedOpts . Values [ pcosBaseDir ] . UnparsedValue

function TAdditionalCompilerOptions . GetCustomOptions : string:
    Result := FParsedOpts . Values [ pcosCustomOptions ] . UnparsedValue

function TAdditionalCompilerOptions . GetLibraryPath : string:
    Result := FParsedOpts . Values [ pcosLibraryPath ] . UnparsedValue

function TAdditionalCompilerOptions . GetLinkerOptions : string:
    Result := FParsedOpts . Values [ pcosLinkerOptions ] . UnparsedValue

function TAdditionalCompilerOptions . GetNamespaces : string:
    Result := FParsedOpts . Values [ pcosNamespaces ] . UnparsedValue

function TAdditionalCompilerOptions . GetObjectPath : string:
    Result := FParsedOpts . Values [ pcosObjectPath ] . UnparsedValue

function TAdditionalCompilerOptions . GetSrcPath : string:
    Result := FParsedOpts . Values [ pcosSrcPath ] . UnparsedValue

procedure TAdditionalCompilerOptions . SetBaseDirectory ( const AValue : string ):
    ParsedOpts . SetUnparsedValue ( pcosBaseDir , AValue )

procedure TAdditionalCompilerOptions . SetIncludePath ( const AValue : string ):
    ParsedOpts . SetUnparsedValue ( pcosIncludePath , AValue )

procedure TAdditionalCompilerOptions . SetLibraryPath ( const AValue : string ):
    ParsedOpts . SetUnparsedValue ( pcosLibraryPath , AValue )

procedure TAdditionalCompilerOptions . SetLinkerOptions ( const AValue : string ):
    ParsedOpts . SetUnparsedValue ( pcosLinkerOptions , AValue )

procedure TAdditionalCompilerOptions . SetNamespaces ( const AValue : string ):
    ParsedOpts . SetUnparsedValue ( pcosNamespaces , AValue )

procedure TAdditionalCompilerOptions . SetObjectPath ( const AValue : string ):
    ParsedOpts . SetUnparsedValue ( pcosObjectPath , AValue )

procedure TAdditionalCompilerOptions . SetUnitPath ( const AValue : string ):
    ParsedOpts . SetUnparsedValue ( pcosUnitPath , AValue )

constructor TAdditionalCompilerOptions . Create ( TheOwner : TObject ):
    fOwner := TheOwner
    FParsedOpts := TParsedCompilerOptions . Create ( Self )
    Clear

destructor TAdditionalCompilerOptions . Destroy:
    FreeThenNil ( FParsedOpts )
    inherited Destroy

procedure TAdditionalCompilerOptions . Clear:
    UnitPath := ''
    Namespaces := ''
    SrcPath := ''
    IncludePath := ''
    CustomOptions := ''
    LibraryPath := ''
    LinkerOptions := ''
    ObjectPath := ''

procedure TAdditionalCompilerOptions . AssignOptions ( Source : TObject ):
    var
        Src : TAdditionalCompilerOptions
    if not ( Source is TAdditionalCompilerOptions ) then:
        raise Exception . Create ( 'TAdditionalCompilerOptions.AssignOptions: Can not copy from ' + DbgSName ( Source ) )
    Src := TAdditionalCompilerOptions ( Source )
    UnitPath := Src . UnitPath
    Namespaces := Src . Namespaces
    IncludePath := Src . IncludePath
    SrcPath := Src . SrcPath
    ObjectPath := Src . ObjectPath
    LibraryPath := Src . LibraryPath
    LinkerOptions := Src . LinkerOptions
    CustomOptions := Src . CustomOptions
    BaseDirectory := Src . BaseDirectory

procedure TAdditionalCompilerOptions . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; AdjustPathDelims : boolean ):

    function f ( const Filename : string ) : string:
        Result := SwitchPathDelims ( Filename , AdjustPathDelims )

    Clear
    CustomOptions := f ( XMLConfig . GetValue ( Path + 'CustomOptions/Value' , '' ) )
    IncludePath := f ( XMLConfig . GetValue ( Path + 'IncludePath/Value' , '' ) )
    LibraryPath := f ( XMLConfig . GetValue ( Path + 'LibraryPath/Value' , '' ) )
    LinkerOptions := f ( XMLConfig . GetValue ( Path + 'LinkerOptions/Value' , '' ) )
    Namespaces := f ( XMLConfig . GetValue ( Path + 'Namespaces/Value' , '' ) )
    ObjectPath := f ( XMLConfig . GetValue ( Path + 'ObjectPath/Value' , '' ) )
    UnitPath := f ( XMLConfig . GetValue ( Path + 'UnitPath/Value' , '' ) )
    SrcPath := f ( XMLConfig . GetValue ( Path + 'SrcPath/Value' , '' ) )

procedure TAdditionalCompilerOptions . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; UsePathDelim : TPathDelimSwitch ):

    function f ( const AFilename : string ) : string:
        Result := SwitchPathDelims ( AFilename , UsePathDelim )

    XMLConfig . SetDeleteValue ( Path + 'CustomOptions/Value' , f ( CustomOptions ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'IncludePath/Value' , f ( IncludePath ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'LibraryPath/Value' , f ( LibraryPath ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'LinkerOptions/Value' , f ( LinkerOptions ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'Namespaces/Value' , Namespaces , '' )
    XMLConfig . SetDeleteValue ( Path + 'ObjectPath/Value' , f ( ObjectPath ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'UnitPath/Value' , f ( UnitPath ) , '' )
    XMLConfig . SetDeleteValue ( Path + 'SrcPath/Value' , f ( SrcPath ) , '' )

function TAdditionalCompilerOptions . GetOwnerName : string:
    if fOwner <> nil then:
        Result := fOwner . Classname
    else:
        Result := 'Has no owner'

function TAdditionalCompilerOptions . GetOption ( AnOption : TInheritedCompilerOption ) : string:
    Result := ''
    case AnOption of:
        icoNone:
            Result := ''
        icoUnitPath:
            Result := UnitPath
        icoNamespaces:
            Result := Namespaces
        icoIncludePath:
            Result := IncludePath
        icoObjectPath:
            Result := ObjectPath
        icoLibraryPath:
            Result := LibraryPath
        icoSrcPath:
            Result := SrcPath
        icoLinkerOptions:
            Result := LinkerOptions
        icoCustomOptions:
            Result := CustomOptions
        else:
            RaiseGDBException ( '' ) {%H-}
        // inconsistency detected

function TAdditionalCompilerOptions . GetLazCompilerOptions : TLazCompilerOptions:
    Result := nil

end.
