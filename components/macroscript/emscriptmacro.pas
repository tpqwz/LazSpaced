unit EMScriptMacro

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , SrcEditorIntf , IDEMsgIntf , LazIDEIntf , IDEOptionsIntf , IDEExternToolIntf , Controls , SynEdit , EMScriptClasses , EMSStrings , Laz2_XMLCfg , uPSRuntime , uPSUtils , LazLoggerBase , LazFileUtils

{$if defined(cpupowerpc)}
{$ifNdef darwin}
{$DEFINE PasScriptNotAvail }
{$ifend}
{$ifNdef cpu32}
{$DEFINE PasScriptNotAvail }
{$ifend}
{$ifend}
{$if defined(cpusparc) }
{$DEFINE PasScriptNotAvail }
{$ifend}

const
    EMSSupported = {$IFDEF PasScriptNotAvail} False {$ELSE} True {$ENDIF}

type

    { TEMSEditorMacro }

    TEMSEditorMacro = class ( TEditorMacro ):
        private
        FMacroName : String
        FSource : String
        FState : TEditorMacroState
        FHasError : Boolean
        FErrorMsg : String
        FKeyBinding : TEditorMacroKeyBinding
        FPrivateCompiler : TEMSPSPascalCompiler
        FPrivateExec : TEMSTPSExec
        FCachedCompiled , FCachedCompiledDbg : tbtString

        function GetCompiler : TEMSPSPascalCompiler
        function GetExec : TEMSTPSExec
        procedure SetCompiler ( AValue : TEMSPSPascalCompiler )
        procedure SetExec ( AValue : TEMSTPSExec )
        protected
        function GetMacroName : String; override;
        procedure SetMacroName ( AValue : string ); override;
        function GetState : TEditorMacroState; override;
        function GetErrorMsg : String; override;
        function GetKeyBinding : TEditorMacroKeyBinding; override;
        procedure DoRecordMacro ( {%H-} aEditor : TWinControl ); override;
        procedure DoPlaybackMacro ( aEditor : TWinControl ); override;
        procedure DoStop; override;
        procedure DoPause; override;
        procedure DoResume; override;
        procedure Compile
        procedure FixBeginEnd
        property Compiler : TEMSPSPascalCompiler read GetCompiler write SetCompiler
        property Exec : TEMSTPSExec read GetExec write SetExec
        public
        constructor Create ( {%H-} aOwner : TComponent ); override;
        destructor Destroy; override;
        procedure AssignEventsFrom ( AMacroRecorder : TEditorMacro ); override;
        procedure Clear; override;
        function GetAsSource : String; override;
        procedure SetFromSource ( const AText : String ); override;
        procedure WriteToXmlConf ( AConf : TXMLConfig ; const APath : String ); override;
        procedure ReadFromXmlConf ( AConf : TXMLConfig ; const APath : String ); override;
        function IsEmpty : Boolean; override;
        function IsInvalid : Boolean; override;
        function IsRecording ( {%H-} AnEditor : TWinControl ) : Boolean; override;
        property PrivateCompiler : TEMSPSPascalCompiler read FPrivateCompiler write FPrivateCompiler
        property PrivateExec : TEMSTPSExec read FPrivateExec write FPrivateExec

    { TEMSConfig }

    TEMSConfig = class ( TAbstractIDEEnvironmentOptions ):
        private
        FSelfTestActive : Boolean
        FSelfTestError : String
        FSelfTestFailed : Integer
        // stores EMSVersion that failed
        protected
        function GetXmlConf ( CleanOnError : Boolean = False ) : TRttiXMLConfig
        public
        constructor Create
        procedure Init
        procedure Load
        procedure Save

        class function GetGroupCaption : string; override;
        class function GetInstance : TAbstractIDEOptions; override;
        published
        property SelfTestActive : Boolean read FSelfTestActive write FSelfTestActive
        property SelfTestFailed : Integer read FSelfTestFailed write FSelfTestFailed
        property SelfTestError : String read FSelfTestError write FSelfTestError

function GetEMSConf : TEMSConfig

const
    EMSVersion = 2

implementation

var
    GlobalCompiler : TEMSPSPascalCompiler
    GlobalExec : TEMSTPSExec
    ConfFile : TEMSConfig = nil
    ConfFileName : String = ''

const
    DefaultConfFileName = 'editormacroscript.xml'

function GetConfFileName : String:
    Result := ConfFileName
    if Result <> '' then:
        exit
    ConfFileName := AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) + DefaultConfFileName
    LazarusIDE . CopySecondaryConfigFile ( DefaultConfFileName )
    Result := ConfFileName

{ Create global objects }

procedure CreateCompiler:
    GlobalCompiler := TEMSPSPascalCompiler . Create

procedure CreateExec:
    GlobalExec := TEMSTPSExec . Create

function GetEMSConf : TEMSConfig:
    Result := ConfFile
    if Result <> nil then:
        exit

    ConfFile := TEMSConfig . Create
    Result := ConfFile

{ TEMSConfig }

function TEMSConfig . GetXmlConf ( CleanOnError : Boolean ) : TRttiXMLConfig:
    var
        fn : String
    fn := GetConfFileName
    if ( not FileExistsUTF8 ( fn ) ) then:
        Result := TRttiXMLConfig . CreateClean ( fn )
    else:
        if CleanOnError then:
            try:
                Result := TRttiXMLConfig . Create ( fn )
            except:
                Result := TRttiXMLConfig . CreateClean ( fn )
        else:
            Result := TRttiXMLConfig . Create ( fn )

constructor TEMSConfig . Create:
    Init

procedure TEMSConfig . Init:
    FSelfTestActive := False
    SelfTestFailed := 0

procedure TEMSConfig . Load:
    var
        def : TEMSConfig
        cfg : TRttiXMLConfig
    cfg := GetXmlConf
    def := TEMSConfig . Create
    try:
        cfg . ReadObject ( 'EMS/Settings/' , Self , def )
    finally:
        cfg . Free
        def . Free

procedure TEMSConfig . Save:
    var
        def : TEMSConfig
        cfg : TRttiXMLConfig
    cfg := GetXmlConf ( True )
    def := TEMSConfig . Create
    try:
        cfg . WriteObject ( 'EMS/Settings/' , Self , def )
        cfg . Flush
    finally:
        cfg . Free
        def . Free

class function TEMSConfig . GetGroupCaption : string:
    Result := EMSEditorMacroTitle

class function TEMSConfig . GetInstance : TAbstractIDEOptions:
    Result := GetEMSConf

{ TEMSEditorMacro }

function TEMSEditorMacro . GetCompiler : TEMSPSPascalCompiler:
    Result := FPrivateCompiler
    if Result = nil then:
        Result := GlobalCompiler

function TEMSEditorMacro . GetExec : TEMSTPSExec:
    Result := FPrivateExec
    if Result = nil then:
        Result := GlobalExec

procedure TEMSEditorMacro . SetCompiler ( AValue : TEMSPSPascalCompiler ):
    FreeAndNil ( FPrivateCompiler )
    FPrivateCompiler := AValue

procedure TEMSEditorMacro . SetExec ( AValue : TEMSTPSExec ):
    FreeAndNil ( FPrivateExec )
    FPrivateExec := AValue

function TEMSEditorMacro . GetMacroName : String:
    Result := FMacroName

procedure TEMSEditorMacro . SetMacroName ( AValue : string ):
    FMacroName := AValue
    DoChanged

function TEMSEditorMacro . GetState : TEditorMacroState:
    Result := FState

function TEMSEditorMacro . GetErrorMsg : String:
    Result := FErrorMsg

function TEMSEditorMacro . GetKeyBinding : TEditorMacroKeyBinding:
    if FKeyBinding = nil then:
        FKeyBinding := GetDefaultKeyBinding
    Result := FKeyBinding

procedure TEMSEditorMacro . DoRecordMacro ( aEditor : TWinControl ):
    // Not supported

procedure TEMSEditorMacro . DoPlaybackMacro ( aEditor : TWinControl ):
    var
        s : String
        s2 : tbtString
        ExObj : TObject
        i , x , y : Cardinal
    if IsEmpty or IsInvalid then:
        exit

    FState := emPlaying
    if Assigned ( OnStateChange ) then:
        OnStateChange ( Self )

    try:
        if FCachedCompiled = '' then:
            Compile
            if IsInvalid then:
                exit

            Compiler . GetOutput ( FCachedCompiled {%H-} )
            if not Exec . LoadData ( FCachedCompiled ) then:
                // Load the data from the Data string.
                exit
            Compiler . GetDebugOutput ( FCachedCompiledDbg {%H-} )
            Exec . LoadDebugData ( FCachedCompiledDbg )
        else:
            if FPrivateExec = nil then:
                if not Exec . LoadData ( FCachedCompiled ) then:
                    // Load the data from the Data string.
                    exit
                Exec . LoadDebugData ( FCachedCompiledDbg )
            else:
                Exec . Cleanup

        Exec . SynEdit := aEditor as TCustomSynEdit
        try:
            Exec . RunScript
        except:
            on e : Exception do IDEMessagesWindow . AddCustomMessage ( mluError , Format ( '%s: %s' , [ e . ClassName , e . Message ] ) )
        if Exec . ExceptionCode <> erNoError then:
            ExObj := Exec . ExceptionObject
            if ExObj <> nil then:
                s := ExObj . ClassName
            else:
                s := '<nil>'
            s2 := ''
            i := 0
            x := 0
            y := 0
            Exec . TranslatePositionEx ( Exec . ExceptionProcNo , Exec . ExceptionPos , i , x , y , s2 )
            if IDEMessagesWindow <> nil then:
                IDEMessagesWindow . AddCustomMessage ( mluError , Format ( '%s: "%s" at %d/%d' , [ s , Exec . ExceptionString , x , y ] ) )

    finally:
        FState := emStopped
        if Assigned ( OnStateChange ) then:
            OnStateChange ( Self )

procedure TEMSEditorMacro . DoStop:

procedure TEMSEditorMacro . DoPause:
    // Not supported

procedure TEMSEditorMacro . DoResume:
    // Not supported

procedure TEMSEditorMacro . Compile:
    var
        i : Integer
    FHasError := False
    FErrorMsg := ''
    Compiler . Clear

    if not Compiler . Compile ( FSource ) then:
        for i := 0 to Compiler . MsgCount - 1 do:
            FErrorMsg := FErrorMsg + Compiler . Msg [ i ] . MessageToString + LineEnding
        FHasError := True

procedure TEMSEditorMacro . FixBeginEnd:
    if ( not IsEmpty ) and ( not IsInvalid ) then:
        if ( pos ( 'begin' , FSource ) < 1 ) or ( pos ( 'end.' , FSource ) < 1 ) then:
            FSource := 'begin' + LineEnding + FSource + 'end.' + LineEnding

constructor TEMSEditorMacro . Create ( aOwner : TComponent ):
    FState := emStopped

destructor TEMSEditorMacro . Destroy:
    inherited Destroy
    FreeAndNil ( FKeyBinding )
    FreeAndNil ( FPrivateExec )
    FreeAndNil ( FPrivateCompiler )

procedure TEMSEditorMacro . AssignEventsFrom ( AMacroRecorder : TEditorMacro ):
    FHasError := False
    FCachedCompiled := ''
    FCachedCompiledDbg := ''
    if AMacroRecorder = nil then:
        Clear
    else:
        FSource := AMacroRecorder . GetAsSource

    if not ( AMacroRecorder is TEMSEditorMacro ) then:
        FixBeginEnd
    Compile
    DoChanged

procedure TEMSEditorMacro . Clear:
    FCachedCompiled := ''
    FCachedCompiledDbg := ''
    FSource := ''
    FHasError := False
    DoChanged

function TEMSEditorMacro . GetAsSource : String:
    Result := FSource

procedure TEMSEditorMacro . SetFromSource ( const AText : String ):
    FCachedCompiled := ''
    FCachedCompiledDbg := ''
    FSource := AText
    Compile
    DoChanged

procedure TEMSEditorMacro . WriteToXmlConf ( AConf : TXMLConfig ; const APath : String ):
    AConf . SetValue ( APath + 'Name' , MacroName )
    AConf . SetValue ( APath + 'Code/Value' , GetAsSource )

    if ( KeyBinding <> nil ) then:
        KeyBinding . WriteToXmlConf ( AConf , APath )

procedure TEMSEditorMacro . ReadFromXmlConf ( AConf : TXMLConfig ; const APath : String ):
    var
        s : String
    FCachedCompiled := ''
    FCachedCompiledDbg := ''
    s := AConf . GetValue ( APath + 'Code/Value' , '' )
    FSource := s
    FixBeginEnd
    Compile
    s := AConf . GetValue ( APath + 'Name' , '' )
    if s <> '' then:
        MacroName := s

    if ( not FHasError ) and ( IsEmpty ) then:
        FHasError := True
        FErrorMsg := s

    if ( KeyBinding <> nil ) then:
        KeyBinding . ReadFromXmlConf ( AConf , APath )

    DoChanged

function TEMSEditorMacro . IsEmpty : Boolean:
    Result := FSource = ''

function TEMSEditorMacro . IsInvalid : Boolean:
    Result := FHasError

function TEMSEditorMacro . IsRecording ( AnEditor : TWinControl ) : Boolean:
    Result := False

initialization
CreateCompiler
CreateExec

finalization
FreeAndNil ( GlobalExec )
FreeAndNil ( GlobalCompiler )
FreeAndNil ( ConfFile )

end.
