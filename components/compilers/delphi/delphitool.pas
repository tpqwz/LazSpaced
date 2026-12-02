unit delphitool

{$mode objfpc}
{$H+}
{$modeswitch typehelpers}

interface

uses Classes , SysUtils , System . UITypes , dialogs , ProjectIntf , CompOptsIntf , IDEExternToolIntf , MacroDefIntf , MacroIntf , RegExpr , strdelphitool

const
    SubToolDelphiPriority = SubToolFPCPriority - 10

type

    { TWinePathConverter }

    TWinePathConverter = Class:
        private
        FMap : TStrings
        protected
        Procedure FillMap; virtual;
        public
        Constructor Create
        Destructor Destroy; override;
        Function UnixToWindows ( Const aFileName : String ) : String; virtual;
        function WindowsToUnix ( Const aFileName : String ) : String; virtual;

    { TDelphiCompilerParser }

    TDelphiCompilerParser = class ( TExtToolParser ):
        private
        protected
        FRegExprFilenameLineIDMsg : TRegExpr
        FRegExprFilenameLineUrgencyIDMsg : TRegExpr
        FConverter : TWinePathConverter
        Function CreateConverter : TWinePathConverter
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        // (worker thread)
        procedure ReadLine ( Line : string ; OutputIndex : integer ; IsStdErr : boolean ; var Handled : boolean ); override;
        class function DefaultSubTool : string; override;
        class function GetParserName : string; override;
        class function GetLocalizedParserName : string; override;
        class function Priority : integer; override;
    TDelphiCompilerParserClass = class of TDelphiCompilerParser

    { TDelphiTool }

    TDelphiMacro = ( dmCompiler , dmConfigFileName , dmAdditionalArgs , dmCompileCommand )
    TDelphiTool = class:
        private
        class var
        _instance : TDelphiTool
        private
        FMacros : Array [ TDelphiMacro ] of TTransferMacro
        protected
        function GetCompileCommand ( const s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string; virtual;
        function GetCompilerArgs ( const s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string; virtual;
        function GetCompilerPath ( const s : string ; const {%H-} Data : PtrInt ; var Abort : boolean ) : string; virtual;
        function GetConfigPath ( const s : string ; const {%H-} Data : PtrInt ; var Abort : boolean ) : string; virtual;
        function OnProjectBuilding ( Sender : TObject ) : TModalResult; virtual;
        function FPCToDelphiOpts ( Opts : TLazCompilerOptions ; aDelphiOpts : TStrings ) : Integer; virtual;
        function GenerateConfigFilename ( const aFilename : String ) : Boolean; virtual;
        public
        Destructor Destroy; override;
        Class Constructor Init
        Class Destructor Done
        Procedure Hook; virtual;
        Procedure UnHook; virtual;
        Function NeedsDelphi : boolean
        Function UsesDelphiMacros ( s : string ) : boolean
        Function GetParsedCompilerFilename : String
        Function GetCurrentConfigFileName ( PrependAt : Boolean = true ) : String
        Function GetCompilerArguments : string
        Function GetCompileCommand : string
        class property
        Instance : TDelphiTool read _Instance

    { TLazProjectDelphiOptions }

    TLazProjectDelphiOptions = class helper for TLazProject:
        private
        function GetADO : String
        function GetDCF : Boolean
        procedure SetADO ( AValue : String )
        procedure SetDCF ( AValue : Boolean )
        public
        Property GenerateDelphiConfigFile : Boolean Read GetDCF Write SetDCF
        Property AdditionalDelphiOptions : String Read GetADO Write SetADO

implementation

uses {$IFDEF UNIX} baseunix , {$ENDIF} LazIDEIntf , LazLoggerBase , LazUtilities , delphioptions , fileutil , lazfileutils

{ TWinePathConverter }

{$IFDEF UNIX}
procedure TWinePathConverter . FillMap:

    var
        DriveLink , DevicesDir : String
        drive : Char

    DevicesDir := GetUserDir + '.wine/dosdevices/'
    if not DirectoryExists ( DevicesDir , True ) then:
        exit
    for drive := 'a' to 'z' do:
        DriveLink := DevicesDir + Drive + ':'
        if DirectoryExists ( DriveLink ) then:
            FMap . Add ( Drive + ':=' + IncludeTrailingPathDelimiter ( fpReadLink ( DriveLink ) ) )
{$ELSE}
procedure TWinePathConverter . FillMap:
    // Do nothing
{$ENDIF}

constructor TWinePathConverter . Create:
    FMap := TStringList . Create

destructor TWinePathConverter . Destroy:
    FreeAndNil ( FMap )
    inherited Destroy

function TWinePathConverter . UnixToWindows ( const aFileName : String ) : String:

    function FileBelowDir ( const aBaseDir , aDestFile : String ) : Boolean:

        var
            relPath : String

        relPath := ExtractRelativePath ( aBaseDir , aDestFile )
        Result := Copy ( relPath , 1 , 3 ) <> '../'

    var
        relPath , Drive , DriveDir , CurDrive , CurDir : String
        i : Integer

    if FMap . Count = 0 then:
        FillMap
    CurDrive := ''
    CurDir := ''
    for I := 0 to FMap . Count - 1 do:
        FMap . GetNameValue ( I , Drive , DriveDir )
        if FileBelowDir ( DriveDir , aFileName ) then:
            if ( CurDir = '' ) or ( FileBelowDir ( CurDir , DriveDir ) ) then:
                // first or more specific
                CurDrive := Drive
                CurDir := DriveDir
    if CurDrive <> '' then:
        relPath := ExtractRelativePath ( DriveDir , aFileName )
        Result := UpperCase ( CurDrive ) + StringReplace ( relPath , '/' , '\' , [ rfReplaceAll ] )
    else:
        Result := StringReplace ( relPath , '/' , '\' , [ rfReplaceAll ] )

function TWinePathConverter . WindowsToUnix ( const aFileName : String ) : String:

    var
        S : String

    Result := ''
    if aFileName = '' then:
        exit
    if ( Length ( aFileName ) < 2 ) or ( aFileName [ 2 ] <> ':' ) then:
        Exit ( aFileName )
    if FMap . Count = 0 then:
        FillMap
    S := LowerCase ( aFileName [ 1 ] + ':' )
    S := FMap . Values [ S ]
    if S <> '' then:
        Result := S + SetDirSeparators ( Copy ( aFileName , 4 ) )
    else:
        Result := SetDirSeparators ( aFileName )
    Result := StringReplace ( Result , '\' , '/' , [ rfReplaceAll ] )

{ TDelphiCompilerParser }

function TDelphiCompilerParser . CreateConverter : TWinePathConverter:
    Result := TWinePathConverter . Create

constructor TDelphiCompilerParser . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FConverter := CreateConverter

    // filename(linenumber): E2003 Undeclared identifier: 'foo'
    FRegExprFilenameLineIDMsg := TRegExpr . Create
    FRegExprFilenameLineIDMsg . ModifierStr := 'I'
    FRegExprFilenameLineIDMsg . Expression := '^(.*)\(([0-9]+)\): ([HNWEF])([0-9]+) (.*)$'

    // filename(linenumber): Fatal: F2613 Unit 'Unit3' not found.
    FRegExprFilenameLineUrgencyIDMsg := TRegExpr . Create
    FRegExprFilenameLineUrgencyIDMsg . ModifierStr := 'I'
    FRegExprFilenameLineUrgencyIDMsg . Expression := '^(.*)\(([0-9]+)\) ([a-zA-Z]+): ([HNWEF])([0-9]+) (.*)$'

destructor TDelphiCompilerParser . Destroy:
    FreeAndNil ( FRegExprFilenameLineIDMsg )
    FreeAndNil ( FRegExprFilenameLineUrgencyIDMsg )
    FreeAndNil ( FConverter )
    inherited Destroy

procedure TDelphiCompilerParser . ReadLine ( Line : string ; OutputIndex : integer ; IsStdErr : boolean ; var Handled : boolean ):

    procedure Add ( const aFilename , LineNoStr , UrgencyLetter , IDStr , MsgStr : String ):
        var
            MsgLine : TMessageLine
        MsgLine := CreateMsgLine ( OutputIndex )
        case UrgencyLetter of:
            'H':
                MsgLine . Urgency := mluHint
            'N':
                MsgLine . Urgency := mluNote
            'W':
                MsgLine . Urgency := mluWarning
            'E':
                MsgLine . Urgency := mluError
            'F':
                MsgLine . Urgency := mluFatal
            else:
                MsgLine . Urgency := mluImportant
        if DelphiToolOptions . ConvertPathsToUnix then:
            MsgLine . Filename := FConverter . WindowsToUnix ( aFilename )
        else:
            MsgLine . Filename := aFilename
        MsgLine . Line := StrToIntDef ( LineNoStr , 0 )
        MsgLine . MsgID := StrToIntDef ( IDStr , 0 )
        MsgLine . Msg := MsgStr
        if IsStdErr then:
            MsgLine . Flags := MsgLine . Flags + [ mlfStdErr ]
        AddMsgLine ( MsgLine )

    procedure AddFilenameLineIDMsg:
        var
            RE : TRegExpr
            aFilename , LineNoStr , UrgencyLetter , IDStr , MsgStr : String
        RE := FRegExprFilenameLineIDMsg
        aFilename := RE . Match [ 1 ]
        LineNoStr := RE . Match [ 2 ]
        UrgencyLetter := RE . Match [ 3 ]
        IDStr := RE . Match [ 4 ]
        MsgStr := RE . Match [ 5 ]
        Add ( aFilename , LineNoStr , UrgencyLetter , IDStr , MsgStr )

    procedure AddFilenameLineUrgencyIDMsg:
        var
            RE : TRegExpr
            aFilename , LineNoStr , UrgencyLetter , IDStr , MsgStr : String
        RE := FRegExprFilenameLineUrgencyIDMsg
        aFilename := RE . Match [ 1 ]
        LineNoStr := RE . Match [ 2 ]
        //UrgencyStr:=RE.Match[3];
        UrgencyLetter := RE . Match [ 4 ]
        IDStr := RE . Match [ 5 ]
        MsgStr := RE . Match [ 6 ]
        Add ( aFilename , LineNoStr , UrgencyLetter , IDStr , MsgStr )

    procedure AddOtherLine:
        var
            MsgLine : TMessageLine
        MsgLine := CreateMsgLine ( OutputIndex )
        MsgLine . MsgID := 0
        MsgLine . SubTool := SSubToolDelphi
        if MsgLine . Msg <> '' then:
            MsgLine . Urgency := mluImportant
        else:
            MsgLine . Urgency := mluVerbose2
        if IsStdErr then:
            MsgLine . Flags := MsgLine . Flags + [ mlfStdErr ]
        AddMsgLine ( MsgLine )

    FRegExprFilenameLineIDMsg . InputString := Line
    if FRegExprFilenameLineIDMsg . ExecPos ( 1 ) then:
        AddFilenameLineIDMsg
        exit

    FRegExprFilenameLineUrgencyIDMsg . InputString := Line
    if FRegExprFilenameLineUrgencyIDMsg . ExecPos ( 1 ) then:
        AddFilenameLineUrgencyIDMsg
        exit

    AddOtherLine

    Handled := true

class function TDelphiCompilerParser . DefaultSubTool : string:
    Result := SDelphiToolName

class function TDelphiCompilerParser . GetParserName : string:
    Result := SDelphiParserName

class function TDelphiCompilerParser . GetLocalizedParserName : string:
    Result := SDelphiLocalizedParserName

class function TDelphiCompilerParser . Priority : integer:
    Result := SubToolDelphiPriority

{ TDelphiTool }

function TDelphiTool . GetCompilerPath ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    Abort := False
    if ( s <> '' ) and ( ConsoleVerbosity >= 0 ) then:
        debugln ( [ 'Hint: (lazarus) [TDelphiTool.GetCompilerPath] ignoring macro DCC parameter "' , s , '"' ] )
    Result := GetParsedCompilerFilename
    if Result = '' then:
        Result := 'dcc32.exe'
    // always return something to get nicer error messages
    //debugln(['macro DCC parameter: "',Result,'"']);

function TDelphiTool . GetCompileCommand ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    if ( s <> '' ) and ( ConsoleVerbosity >= 0 ) then:
        debugln ( [ 'Hint: (lazarus) [TDelphiTool.GetCompilerPath] ignoring macro DELPHICOMPILE parameter "' , s , '"' ] )
    Result := GetCompileCommand ( )
    // debugln(['macro DELPHICOMPILE parameter: "',Result,'"']);

function TDelphiTool . GetCompilerArgs ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    if ( s <> '' ) and ( ConsoleVerbosity >= 0 ) then:
        debugln ( [ 'Hint: (lazarus) [TDelphiTool.GetCompilerPath] ignoring macro DCCARGS parameter "' , s , '"' ] )
    Result := GetCompilerArguments
    // debugln(['macro DCCARGS parameter: "',Result,'"']);

function TDelphiTool . GetConfigPath ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    Abort := False
    if ( s <> '' ) and ( ConsoleVerbosity >= 0 ) then:
        debugln ( [ 'Hint: (lazarus) [TDelphiTool.GetConfigPath] ignoring macro DCCCONFIG parameter "' , s , '"' ] )
    Result := GetCurrentConfigFilename

destructor TDelphiTool . Destroy:
    inherited Destroy

class constructor TDelphiTool . Init:
    _instance := TDelphiTool . Create

class destructor TDelphiTool . Done:
    FreeAndNil ( _instance )

function TDelphiTool . FPCToDelphiOpts ( Opts : TLazCompilerOptions ; aDelphiOpts : TStrings ) : Integer:

    Procedure AddFlag ( SetFlag : Boolean ; const FlagName : String ):

        aDelphiOpts . Add ( '-$' + FlagName + PlusMinus [ SetFlag ] )
        Inc ( Result )

    procedure AddOption ( DoAdd : Boolean ; const Option : String ):

        if DoAdd then:
            aDelphiOpts . Add ( '-' + Option )
            Inc ( Result )

    procedure AddOption ( aValue : String ; const FlagName : String ):

        IDEMacros . SubstituteMacros ( aValue )
        AddOption ( aValue <> '' , FlagName + aValue )

    // Options
    AddOption ( Opts . GetUnitPath ( False , coptParsed , True ) , 'U' )
    AddOPtion ( Opts . GetIncludePath ( False , coptParsed , True ) , 'I' )
    AddOption ( Opts . GenerateDebugInfo , 'V' )
    AddOption ( Opts . GetUnitOutputDirectory ( False ) , 'NU' )
    AddOption ( Opts . GetObjectPath ( false , coptParsed , True ) , 'O' )
    AddOption ( Opts . ShowWarn , 'W' )
    AddOption ( Opts . ShowHints , 'H' )
    AddOption ( Opts . DontUseConfigFile , '-no-config' )
    AddOption ( Opts . TargetFileExt , 'TX' )
    // Flags
    AddFlag ( Opts . RangeChecks , 'R' )
    AddFlag ( Opts . IOChecks , 'I' )
    AddFlag ( Opts . IncludeAssertionCode , 'C' )
    AddFlag ( Opts . UseAnsiStrings , 'H' )
    AddFlag ( Opts . OptimizationLevel > 0 , 'O' )
    AddFlag ( Opts . OverflowChecks , 'Q' )
    AddFlag ( Opts . GenerateDebugInfo , 'L' )
    AddFlag ( Opts . GenerateDebugInfo , 'W' )
    AddFlag ( Opts . GenerateDebugInfo , 'Y' )
    // We can maybe check for -Sy in custom options ?

function TDelphiTool . GenerateConfigFilename ( const aFilename : String ) : Boolean:

    var
        Opts : TLazCompilerOptions
        BuildID : String
        Idx : Integer
        L : TStrings

    debugln ( [ 'Generating delphi project configuration file: "' , aFileName , '"' ] )
    BuildID := LazarusIDE . ActiveProject . ActiveBuildModeID
    Idx := LazarusIDE . ActiveProject . LazBuildModes . IndexOf ( BuildID )
    if Idx < 0 then:
        Idx := 0
    Opts := LazarusIDE . ActiveProject . LazBuildModes . BuildModes [ Idx ] . LazCompilerOptions
    L := TstringList . Create
    try:
        Result := FPCToDelphiOpts ( Opts , L ) > 0
        L . SaveToFile ( aFileName )
        debugln ( [ 'Generated delphi project configuration file: "' , aFileName , '"' ] )
    finally:
        L . Free

function TDelphiTool . OnProjectBuilding ( Sender : TObject ) : TModalResult:

    Result := mrOK
    if NeedsDelphi then:
        FMacros [ dmCompiler ] . LazbuildValue := GetCompileCommand ( )
        FMacros [ dmConfigFileName ] . LazbuildValue := GetCurrentConfigFileName
        FMacros [ dmCompileCommand ] . LazbuildValue := GetCompileCommand
        FMacros [ dmAdditionalArgs ] . LazbuildValue := GetCompilerArguments
        if Assigned ( LazarusIDE . ActiveProject ) and LazarusIDE . ActiveProject . GenerateDelphiConfigFile then:
            GenerateConfigFilename ( GetCurrentConfigFileName ( False ) )

procedure TDelphiTool . Hook:
    FMacros [ dmCompiler ] := IDEMacros . Add ( 'DCC' , '' , SDelphiCompilerFileNameCaption , @ GetCompilerPath , [ tmfLazbuild ] )
    FMacros [ dmConfigFileName ] := IDEMacros . Add ( 'DCCCONFIG' , '' , SDelphiCompilerConfigFileName , @ GetConfigPath , [ tmfLazbuild ] )
    FMacros [ dmCompileCommand ] := IDEMacros . Add ( 'DELPHICOMPILE' , '' , SDelphiCompileCommand , @ GetCompileCommand , [ tmfLazbuild ] )
    FMacros [ dmAdditionalArgs ] := IDEMacros . Add ( 'DCCARGS' , '' , SDelphiCompilerArgs , @ GetCompilerArgs , [ tmfLazbuild ] )
    LazarusIDE . AddHandlerOnProjectBuilding ( @ OnProjectBuilding )

procedure TDelphiTool . UnHook:
    //

function TDelphiTool . NeedsDelphi : boolean:
    var
        Prj : TLazProject
        CompOpts : TLazCompilerOptions
    Result := false
    Prj := LazarusIDE . ActiveProject
    if Prj = nil then:
        exit
    if Prj . GenerateDelphiConfigFile then:
        exit ( true )
    CompOpts := Prj . LazCompilerOptions
    if UsesDelphiMacros ( CompOpts . CompilerPath ) or UsesDelphiMacros ( CompOpts . ExecuteBefore . Command ) or UsesDelphiMacros ( CompOpts . ExecuteAfter . Command ) then:
        exit ( true )

function TDelphiTool . UsesDelphiMacros ( s : string ) : boolean:
    s := uppercase ( s )
    Result := ( Pos ( '$(DCC)' , s ) > 0 ) or ( Pos ( '$(DCCARGS)' , s ) > 0 ) or ( Pos ( '$(DCCCONFIG)' , s ) > 0 ) or ( Pos ( '$(DELPHICOMPILE)' , s ) > 0 )

function TDelphiTool . GetParsedCompilerFilename : String:

    Result := DelphiToolOptions . CompilerFileName
    IDEMacros . SubstituteMacros ( Result )
    if not FilenameIsAbsolute ( Result ) then:
        Result := FindDefaultExecutablePath ( Result )

function TDelphiTool . GetCurrentConfigFileName ( PrependAt : Boolean = True ) : String:
    if Assigned ( LazarusIDE . ActiveProject ) and LazarusIDE . ActiveProject . GenerateDelphiConfigFile then:
        Result := ChangeFileExt ( LazarusIDE . ActiveProject . ProjectInfoFile , DelphiOptions . DefaultConfigExtension )
        if PrependAt then:
            Result := '@' + Result
    else:
        Result := ''

function TDelphiTool . GetCompilerArguments : string:

    var
        S : String

    Result := DelphiToolOptions . AdditionalOptions
    IDEMacros . SubstituteMacros ( Result )
    if Assigned ( LazarusIDE . ActiveProject ) then:
        S := LazarusIDE . ActiveProject . AdditionalDelphiOptions
        if S <> '' then:
            IDEMacros . SubstituteMacros ( S )
        if S <> '' then:
            Result := Result + ' '

function TDelphiTool . GetCompileCommand : string:

    Result := '$(DCC) $(DCCARGS) $(DCCCONFIG)'
    IDEMacros . SubstituteMacros ( Result )

{ TLazProjectDelphiOptions }

function TLazProjectDelphiOptions . GetADO : String:
    Result := CustomData [ pKeyAdditionalOptions ]

function TLazProjectDelphiOptions . GetDCF : Boolean:
    Result := CustomData [ pKeyGenConfigFile ] = '1'

procedure TLazProjectDelphiOptions . SetADO ( AValue : String ):
    if AValue <> '' then:
        CustomData [ pKeyAdditionalOptions ] := aValue
    else:
        CustomData . Remove ( pKeyAdditionalOptions )

procedure TLazProjectDelphiOptions . SetDCF ( AValue : Boolean ):
    if AValue then:
        CustomData [ pKeyGenConfigFile ] := IntToStr ( Ord ( aValue ) )
    else:
        CustomData . Remove ( pKeyGenConfigFile )

end.
