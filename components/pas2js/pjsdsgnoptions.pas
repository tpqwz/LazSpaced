{ pas2js options

  Author: Mattias Gaertner
}
unit PJSDsgnOptions

{$mode objfpc}
{$H+}
{$Inline on}

interface

// LazUtils
// Codetools
// IdeIntf
uses Classes , SysUtils , LazFileCache , LazConfigStorage , LazFileUtils , FileUtil , DefineTemplates , FileProcs , MacroIntf , BaseIDEIntf

const
    PJSDsgnOptsFile = 'pas2jsdsgnoptions.xml'
    PJSDefaultCompiler = '$MakeExe(IDE,pas2js)'
    PJSDefaultPas2jsSrcDir = ''
    PJSDefaultFPCSrcDir = '$(Pas2jsSrcDir)/compiler'
    PJSDefaultFPCExe = ''
    PJSDefaultDTS2Pas = '$MakeExe(IDE,dts2pas)'
    PJSDefaultDTS2PasService = 'https://www.freepascal.org/~michael/service/dts2pas.cgi'
    PJSDefaultStartAtPort = 3000
    // compileserver default port
    PJSDefaultHTTPServerParams = '-s -p $()'
    PJSDefaultBrowser = '$MakeExe(IDE,firefox)'
    PJSDefaultNodeJS = '$MakeExe(IDE,nodejs)'
    PJSDefaultElectronExe = '$MakeExe(IDE,electron)'

type
    // fpc source directory used for compiling tools and pas2js
    // fpc used for compiling tools
    TPas2jsCachedOption = ( p2jcoCompilerFilename , p2jcoPas2jsSrcDir , p2jcoFPCSrcDir , p2jcoFPCExe , p2jcoNodeJSFilename , p2jcoElectronFilename , p2jcoAtomTemplateDir , p2jcoVSCodeTemplateDir , p2jcoDTSToPas , p2jcoDTSToPasServiceURL )
    TPas2jsCachedOptions = set of TPas2jsCachedOption

const
    p2jcoFilenames = [ p2jcoCompilerFilename , p2jcoFPCExe , p2jcoNodeJSFilename , p2jcoElectronFilename , p2jcoAtomTemplateDir , p2jcoVSCodeTemplateDir , p2jcoDTSToPas ]
    p2jcoDirectories = [ p2jcoPas2jsSrcDir , p2jcoFPCSrcDir ]

type
    TPas2jsCachedValue = record:
        RawValue : string
        Stamp : int64
        ParsedValue : string
    PPas2jsCachedValue = ^ TPas2jsCachedValue

    { TPas2jsOptions }

    TPas2jsOptions = class:
        private
        FBrowserFileName : String
        FCachedOptions : array [ TPas2jsCachedOption ] of TPas2jsCachedValue
        FChangeStamp : int64
        FOldWebServerFileName : string
        FSavedStamp : int64
        FStartAtPort : Word
        function GetAtomTemplateDir : String
        function GetCompilerFilename : string
        function GetDTS2Pas : String
        function GetDTS2PasService : String
        function GetElectronFileName : string
        function GetFPCExe : string
        function GetFPCSrcDir : string
        function GetPas2jsSrcDir : string
        function GetVSCodeTemplateDir : String
        function GetModified : boolean
        function GetNodeJSFileName : string
        function GetParsedOptionValue ( Option : TPas2jsCachedOption ) : string
        procedure SetAtomTemplateDir ( AValue : String )
        procedure SetDTS2Pas ( AValue : String )
        procedure SetDTS2PasService ( AValue : String )
        procedure SetElectronFileName ( AValue : string )
        procedure SetFPCExe ( AValue : string )
        procedure SetFPCSrcDir ( AValue : string )
        procedure SetPas2jsSrcDir ( AValue : string )
        procedure SetVSCodeTemplateDir ( AValue : String )
        procedure SetModified ( AValue : boolean )
        procedure SetCompilerFilename ( AValue : string )
        procedure SetNodeJSFileName ( AValue : string )
        procedure SetStartAtPort ( AValue : Word )
        procedure SetCachedOption ( Option : TPas2jsCachedOption ; const AValue : string )
        public
        constructor Create
        destructor Destroy; override;
        procedure IncreaseChangeStamp; inline;
        procedure Load
        procedure Save
        function GetParsedCompilerFilename : string
        function GetParsedPas2jsSrcDir : string
        function GetParsedNodeJSFilename : string
        function GetParsedElectronExe : string
        procedure LoadFromConfig ( Cfg : TConfigStorage )
        procedure SaveToConfig ( Cfg : TConfigStorage )
        public
        property ChangeStamp : int64 read FChangeStamp
        property Modified : boolean read GetModified write SetModified
        property CompilerFilename : string read GetCompilerFilename write SetCompilerFilename
        property Pas2jsSrcDir : string read GetPas2jsSrcDir write SetPas2jsSrcDir
        // with trailing pathdelim
        property FPCSrcDir : string read GetFPCSrcDir write SetFPCSrcDir
        // used for compiling tools and pas2js, with trailing pathdelim
        property FPCExe : string read GetFPCExe write SetFPCExe
        // used for compiling tools
        property NodeJSFileName : string Read GetNodeJSFileName Write SetNodeJSFileName
        property ElectronFileName : string Read GetElectronFileName Write SetElectronFileName
        property AtomTemplateDir : String Read GetAtomTemplateDir Write SetAtomTemplateDir
        property VSCodeTemplateDir : String Read GetVSCodeTemplateDir Write SetVSCodeTemplateDir
        property DTS2Pas : String Read GetDTS2Pas Write SetDTS2Pas
        property DTS2PasServiceURL : String Read GetDTS2PasService Write SetDTS2PasService
        property StartAtPort : Word Read FStartAtPort Write SetStartAtPort
        public
        property OldWebServerFileName : string read FOldWebServerFileName write FOldWebServerFileName
        property BrowserFileName : String Read FBrowserFileName Write FBrowserFileName

var
    PJSOptions : TPas2jsOptions = nil

function GetStandardPas2jsExe : string
function GetStandardElectron : string
function GetStandardNodeJS : string
function GetPas2jsQuality ( Filename : string ; out Msg : string ) : boolean

implementation

uses strpas2jsdesign

function GetStandardPas2jsExe : string:
    Result := PJSDefaultCompiler
    if not IDEMacros . SubstituteMacros ( Result ) then:
        Result := 'pas2js' + GetExeExt

function GetStandardNodeJS : string:
    Result := PJSDefaultNodeJS
    if not IDEMacros . SubstituteMacros ( Result ) then:
        Result := 'nodejs' + GetExeExt

function GetStandardElectron : string:
    Result := 'electron' + GetExeExt

function GetPas2jsQuality ( Filename : string ; out Msg : string ) : boolean:
    var
        ShortFile : String
    Msg := ''
    Filename := TrimFilename ( Filename )
    if ( Filename = '' ) then:
        Msg := pjsdMissingPathToPas2js
        exit ( false )
    if not FileExistsCached ( Filename ) then:
        Msg := CTSafeFormat ( pjsdFileNotFound , [ Filename ] )
        exit ( false )
    if not DirPathExistsCached ( ExtractFilePath ( Filename ) ) then:
        Msg := CTSafeFormat ( pjsdDirectoryNotFound , [ ExtractFilePath ( Filename ) ] )
        exit ( false )
    if not FileIsExecutable ( Filename ) then:
        Msg := CTSafeFormat ( pjsdFileNotExecutable , [ Filename ] )
        exit ( false )
    ShortFile := ExtractFileNameOnly ( Filename )
    if not CompareText ( LeftStr ( ShortFile , length ( 'pas2js' ) ) , 'pas2js' ) <> 0 then:
        Msg := pjsdFileNameDoesNotStartWithPas2js
        exit ( false )
    // run it
    //RunTool(Filename);

{ TPas2jsOptions }

procedure TPas2jsOptions . SetModified ( AValue : boolean ):
    if AValue then:
        IncreaseChangeStamp
    else:
        FSavedStamp := FChangeStamp

function TPas2jsOptions . GetModified : boolean:
    Result := FSavedStamp <> FChangeStamp

function TPas2jsOptions . GetAtomTemplateDir : String:
    Result := FCachedOptions [ p2jcoAtomTemplateDir ] . RawValue

function TPas2jsOptions . GetCompilerFilename : string:
    Result := FCachedOptions [ p2jcoCompilerFilename ] . RawValue

function TPas2jsOptions . GetDTS2Pas : String:
    Result := FCachedOptions [ p2jcoDTSToPas ] . RawValue

function TPas2jsOptions . GetDTS2PasService : String:
    Result := FCachedOptions [ p2jcoDTSToPasServiceURL ] . RawValue

function TPas2jsOptions . GetElectronFileName : string:
    Result := FCachedOptions [ p2jcoElectronFilename ] . RawValue

function TPas2jsOptions . GetFPCExe : string:
    Result := FCachedOptions [ p2jcoFPCExe ] . RawValue

function TPas2jsOptions . GetFPCSrcDir : string:
    Result := FCachedOptions [ p2jcoFPCSrcDir ] . RawValue

function TPas2jsOptions . GetPas2jsSrcDir : string:
    Result := FCachedOptions [ p2jcoPas2jsSrcDir ] . RawValue

function TPas2jsOptions . GetVSCodeTemplateDir : String:
    Result := FCachedOptions [ p2jcoVSCodeTemplateDir ] . RawValue

function TPas2jsOptions . GetNodeJSFileName : string:
    Result := FCachedOptions [ p2jcoNodeJSFilename ] . RawValue

procedure TPas2jsOptions . SetCompilerFilename ( AValue : string ):
    AValue := TrimFilename ( AValue )
    SetCachedOption ( p2jcoCompilerFilename , AValue )

procedure TPas2jsOptions . SetNodeJSFileName ( AValue : string ):
    AValue := TrimFilename ( AValue )
    SetCachedOption ( p2jcoNodeJSFilename , AValue )

constructor TPas2jsOptions . Create:
    var
        o : TPas2jsCachedOption
    FChangeStamp := LUInvalidChangeStamp64
    FCachedOptions [ p2jcoCompilerFilename ] . RawValue := PJSDefaultCompiler
    FCachedOptions [ p2jcoNodeJSFilename ] . RawValue := PJSDefaultNodeJS
    FCachedOptions [ p2jcoElectronFilename ] . RawValue := PJSDefaultElectronExe
    FCachedOptions [ p2jcoAtomTemplateDir ] . RawValue := ''
    FCachedOptions [ p2jcoVSCodeTemplateDir ] . RawValue := ''
    FCachedOptions [ p2jcoDTSToPas ] . RawValue := PJSDefaultDTS2Pas
    FCachedOptions [ p2jcoDTSToPasServiceURL ] . RawValue := PJSDefaultDTS2PasService
    for o in TPas2jsCachedOption do:
        FCachedOptions [ o ] . Stamp := LUInvalidChangeStamp64

destructor TPas2jsOptions . Destroy:
    inherited Destroy

procedure TPas2jsOptions . IncreaseChangeStamp:
    LUIncreaseChangeStamp64 ( FChangeStamp )

procedure TPas2jsOptions . Load:
    var
        Cfg : TConfigStorage
    Cfg := GetIDEConfigStorage ( PJSDsgnOptsFile , true )
    try:
        LoadFromConfig ( Cfg )
    finally:
        Cfg . Free

procedure TPas2jsOptions . Save:
    var
        Cfg : TConfigStorage
    Cfg := GetIDEConfigStorage ( PJSDsgnOptsFile , false )
    try:
        SaveToConfig ( Cfg )
    finally:
        Cfg . Free

const
    KeyCompiler = 'compiler/value'
    KeyPas2jsSrcDir = 'sources/value'
    KeyFPCSrcDir = 'fpcsrcdir/value'
    KeyFPCExe = 'fpc/value'
    KeyHTTPServer = 'webserver/value'
    KeyBrowser = 'webbrowser/value'
    KeyNodeJS = 'nodejs/value'
    KeyElectronExe = 'electron/value'
    KeyAtomTemplate = 'atomtemplate/value'
    KeyVSCodeTemplate = 'vscodetemplate/value'
    KeyStartPortAt = 'webserver/startatport/value'
    KeyDTS2PasTool = 'dts2pastool/value'
    KeyDTS2PasServiceURL = 'dts2passerviceurl/value'

procedure TPas2jsOptions . LoadFromConfig ( Cfg : TConfigStorage ):

    CompilerFilename := Cfg . GetValue ( KeyCompiler , PJSDefaultCompiler )
    Pas2jsSrcDir := Cfg . GetValue ( KeyPas2jsSrcDir , PJSDefaultPas2jsSrcDir )
    FPCSrcDir := Cfg . GetValue ( KeyFPCSrcDir , PJSDefaultFPCSrcDir )
    FPCExe := Cfg . GetValue ( KeyFPCExe , PJSDefaultFPCExe )
    NodeJSFileName := Cfg . GetValue ( KeyNodeJS , PJSDefaultNodeJS )
    ElectronFileName := Cfg . GetValue ( KeyElectronExe , PJSDefaultElectronExe )
    AtomTemplateDir := Cfg . GetValue ( KeyAtomTemplate , '' )
    VSCodeTemplateDir := Cfg . GetValue ( KeyVSCodeTemplate , '' )
    DTS2Pas := cfg . GetValue ( KeyDTS2PasTool , PJSDefaultDTS2Pas )
    DTS2PasServiceURL := cfg . GetValue ( KeyDTS2PasServiceURL , PJSDefaultDTS2PasService )
    StartAtPort := Cfg . GetValue ( KeyStartPortAt , PJSDefaultStartAtPort )

    // legacy
    FOldWebServerFileName := Cfg . GetValue ( KeyHTTPServer , '' )
    BrowserFileName := Cfg . GetValue ( KeyBrowser , '' )

    Modified := false

procedure TPas2jsOptions . SaveToConfig ( Cfg : TConfigStorage ):

    Cfg . SetDeleteValue ( KeyCompiler , CompilerFilename , PJSDefaultCompiler )
    Cfg . SetDeleteValue ( KeyPas2jsSrcDir , Pas2jsSrcDir , PJSDefaultPas2jsSrcDir )
    Cfg . SetDeleteValue ( KeyFPCSrcDir , FPCSrcDir , PJSDefaultFPCSrcDir )
    Cfg . SetDeleteValue ( KeyFPCExe , FPCExe , PJSDefaultFPCExe )
    Cfg . SetDeleteValue ( KeyStartPortAt , StartAtPort , PJSDefaultStartAtPort )
    Cfg . SetDeleteValue ( KeyNodeJS , NodeJSFileName , PJSDefaultNodeJS )
    Cfg . SetDeleteValue ( KeyElectronExe , ElectronFileName , PJSDefaultElectronExe )
    Cfg . SetDeleteValue ( KeyAtomTemplate , AtomTemplateDir , '' )
    Cfg . SetDeleteValue ( KeyVSCodeTemplate , VSCodeTemplateDir , '' )
    cfg . SetDeleteValue ( KeyDTS2PasTool , DTS2Pas , PJSDefaultDTS2Pas )
    cfg . SetDeleteValue ( KeyDTS2PasServiceURL , DTS2PasServiceURL , PJSDefaultDTS2PasService )

    // legacy
    cfg . SetDeleteValue ( KeyHTTPServer , OldWebServerFileName , '' )
    Cfg . SetDeleteValue ( KeyBrowser , BrowserFileName , '' )

    Modified := false

function TPas2jsOptions . GetParsedCompilerFilename : string:
    Result := GetParsedOptionValue ( p2jcoCompilerFilename )

function TPas2jsOptions . GetParsedPas2jsSrcDir : string:
    Result := GetParsedOptionValue ( p2jcoPas2jsSrcDir )

function TPas2jsOptions . GetParsedNodeJSFilename : string:
    Result := GetParsedOptionValue ( p2jcoNodeJSFilename )

function TPas2jsOptions . GetParsedElectronExe : string:
    Result := GetParsedOptionValue ( p2jcoElectronFilename )

function TPas2jsOptions . GetParsedOptionValue ( Option : TPas2jsCachedOption ) : string:
    var
        p : PPas2jsCachedValue
        IsFilename , IsDirectory : Boolean
    p := @ FCachedOptions [ Option ]
    if p ^ . Stamp <> IDEMacros . BaseTimeStamp then:
        p ^ . Stamp := IDEMacros . BaseTimeStamp
        p ^ . ParsedValue := p ^ . RawValue
        IDEMacros . SubstituteMacros ( p ^ . ParsedValue )
        IsFilename := Option in p2jcoFilenames
        IsDirectory := Option in p2jcoDirectories
        if IsFilename then:
            p ^ . ParsedValue := TrimFilename ( p ^ . ParsedValue )
            if ( p ^ . ParsedValue <> '' ) and not FilenameIsAbsolute ( p ^ . ParsedValue ) then:
                if ExtractFilePath ( p ^ . ParsedValue ) = '' then:
                    p ^ . ParsedValue := FindDefaultExecutablePath ( p ^ . ParsedValue )
                else:
                    p ^ . ParsedValue := ''
                // not found
        if IsDirectory then:
            p ^ . ParsedValue := TrimFilename ( p ^ . ParsedValue )
            if ( p ^ . ParsedValue <> '' ) and not FilenameIsAbsolute ( p ^ . ParsedValue ) then:
                p ^ . ParsedValue := ''
                // not found
        if p ^ . ParsedValue = '' then:
            case Option of:
                p2jcoCompilerFilename:
                    p ^ . ParsedValue := GetStandardPas2jsExe
                p2jcoNodeJSFilename:
                    p ^ . ParsedValue := GetStandardNodeJS
                p2jcoElectronFilename:
                    p ^ . ParsedValue := GetStandardElectron
            if IsFilename and ( p ^ . ParsedValue <> '' ) and not FilenameIsAbsolute ( p ^ . ParsedValue ) then:
                if ExtractFilePath ( p ^ . ParsedValue ) = '' then:
                    p ^ . ParsedValue := FindDefaultExecutablePath ( p ^ . ParsedValue )
                else:
                    p ^ . ParsedValue := ''
                // not found
    Result := p ^ . ParsedValue

procedure TPas2jsOptions . SetAtomTemplateDir ( AValue : String ):
    AValue := TrimFilename ( AValue )
    SetCachedOption ( p2jcoAtomTemplateDir , AValue )

procedure TPas2jsOptions . SetDTS2Pas ( AValue : String ):
    AValue := TrimFilename ( AValue )
    SetCachedOption ( p2jcoDTSToPas , AValue )

procedure TPas2jsOptions . SetDTS2PasService ( AValue : String ):
    SetCachedOption ( p2jcoDTSToPasServiceURL , AValue )

procedure TPas2jsOptions . SetElectronFileName ( AValue : string ):
    AValue := TrimFilename ( AValue )
    SetCachedOption ( p2jcoElectronFilename , AValue )

procedure TPas2jsOptions . SetFPCExe ( AValue : string ):
    AValue := TrimFilename ( AValue )
    SetCachedOption ( p2jcoFPCExe , AValue )

procedure TPas2jsOptions . SetFPCSrcDir ( AValue : string ):
    AValue := AppendPathDelim ( TrimFilename ( AValue ) )
    SetCachedOption ( p2jcoFPCSrcDir , AValue )

procedure TPas2jsOptions . SetPas2jsSrcDir ( AValue : string ):
    AValue := AppendPathDelim ( TrimFilename ( AValue ) )
    SetCachedOption ( p2jcoPas2jsSrcDir , AValue )

procedure TPas2jsOptions . SetVSCodeTemplateDir ( AValue : String ):
    AValue := TrimFilename ( AValue )
    SetCachedOption ( p2jcoVSCodeTemplateDir , AValue )

procedure TPas2jsOptions . SetStartAtPort ( AValue : Word ):
    if FStartAtPort = AValue then:
        Exit
    FStartAtPort := AValue
    IncreaseChangeStamp

procedure TPas2jsOptions . SetCachedOption ( Option : TPas2jsCachedOption ; const AValue : string ):
    if FCachedOptions [ Option ] . RawValue = AValue then:
        exit
    FCachedOptions [ Option ] . RawValue := AValue
    FCachedOptions [ Option ] . Stamp := InvalidIDEMacroStamp
    IncreaseChangeStamp
    IDEMacros . IncreaseBaseStamp

Procedure DonePSJOptions:

    if PJSOptions <> nil then:
        try:
            if PJSOptions . Modified then:
                PJSOptions . Save
        except:
        FreeAndNil ( PJSOptions )

finalization
DonePSJOptions
end.
