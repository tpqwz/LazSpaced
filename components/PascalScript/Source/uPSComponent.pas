unit uPSComponent
{$I PascalScript.inc}
interface

uses SysUtils , Classes , uPSRuntime , uPSDebugger , uPSUtils , uPSCompiler , uPSC_dll , uPSR_dll , uPSPreProcessor

const
    {alias to @link(ifps3.cdRegister)}
    cdRegister = uPSRuntime . cdRegister
    {alias to @link(ifps3.cdPascal)}
    cdPascal = uPSRuntime . cdPascal

    CdCdecl = uPSRuntime . CdCdecl

    CdStdCall = uPSRuntime . CdStdCall

type
    TPSScript = class

    TDelphiCallingConvention = uPSRuntime . TPSCallingConvention
    {Alias to @link(ifps3.TPSRuntimeClassImporter)}
    TPSRuntimeClassImporter = uPSRuntime . TPSRuntimeClassImporter

    TPSPlugin = class ( TComponent ):
        public
        procedure CompOnUses ( CompExec : TPSScript ); virtual;
        procedure ExecOnUses ( CompExec : TPSScript ); virtual;
        procedure CompileImport1 ( CompExec : TPSScript ); virtual;
        procedure CompileImport2 ( CompExec : TPSScript ); virtual;
        procedure ExecImport1 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ); virtual;
        procedure ExecImport2 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ); virtual;

    TIFPS3Plugin = class ( TPSPlugin )

    TPSDllPlugin = class ( TPSPlugin ):
        public
        procedure CompOnUses ( CompExec : TPSScript ); override;
        procedure ExecOnUses ( CompExec : TPSScript ); override;

    TIFPS3DllPlugin = class ( TPSDllPlugin )

    TPSPluginItem = class ( TCollectionItem ):
        private
        FPlugin : TPSPlugin
        procedure SetPlugin ( const Value : TPSPlugin )
        protected
        function GetDisplayName : string; override;
        public
        //Birb
        procedure Assign ( Source : TPersistent ); override;
        published
        property Plugin : TPSPlugin read FPlugin write SetPlugin

    TIFPS3CEPluginItem = class ( TPSPluginItem )

    TPSPlugins = class ( TCollection ):
        private
        FCompExec : TPSScript
        protected

        function GetOwner : TPersistent; override;
        public

        constructor Create ( CE : TPSScript )

    TIFPS3CEPlugins = class ( TPSPlugins )

    TPSOnGetNotVariant = function ( Sender : TPSScript ; const Name : tbtstring ) : Variant of object
    TPSOnSetNotVariant = procedure ( Sender : TPSScript ; const Name : tbtstring ; V : Variant ) of object
    TPSCompOptions = set of ( icAllowNoBegin , icAllowUnit , icAllowNoEnd , icBooleanShortCircuit )

    TPSVerifyProc = procedure ( Sender : TPSScript ; Proc : TPSInternalProcedure ; const Decl : tbtstring ; var Error : Boolean ) of object

    TPSEvent = procedure ( Sender : TPSScript ) of object

    TPSOnCompImportEvent = procedure ( Sender : TObject ; x : TPSPascalCompiler ) of object

    TPSOnExecImportEvent = procedure ( Sender : TObject ; se : TPSExec ; x : TPSRuntimeClassImporter ) of object
    {Script engine event function}
    TPSOnNeedFile = function ( Sender : TObject ; const OrginFileName : tbtstring ; var FileName , Output : tbtstring ) : Boolean of object

    TPSOnProcessDirective = procedure ( Sender : TPSPreProcessor ; Parser : TPSPascalPreProcessorParser ; const AActive : Boolean ; const DirectiveName , DirectiveParam : tbtstring ; Var AContinue : Boolean ) of Object
    // jgv

    TPSScript = class ( TComponent ):
        private
        FOnGetNotificationVariant : TPSOnGetNotVariant
        FOnSetNotificationVariant : TPSOnSetNotVariant
        FCanAdd : Boolean
        FComp : TPSPascalCompiler
        FCompOptions : TPSCompOptions
        FExec : TPSDebugExec
        FSuppressLoadData : Boolean
        FScript : TStrings
        FOnLine : TNotifyEvent
        FUseDebugInfo : Boolean
        FOnAfterExecute , FOnCompile , FOnExecute : TPSEvent
        FOnCompImport : TPSOnCompImportEvent
        FOnExecImport : TPSOnExecImportEvent
        RI : TPSRuntimeClassImporter
        FPlugins : TPSPlugins
        FPP : TPSPreProcessor
        FMainFileName : tbtstring
        FOnNeedFile : TPSOnNeedFile
        FUsePreProcessor : Boolean
        FDefines : TStrings
        FOnVerifyProc : TPSVerifyProc
        FOnProcessDirective : TPSOnProcessDirective
        FOnProcessUnknowDirective : TPSOnProcessDirective
        FOnFindUnknownFile : TPSOnNeedFile
        function GetRunning : Boolean
        procedure SetScript ( const Value : TStrings )
        function GetCompMsg ( i : Integer ) : TPSPascalCompilerMessage
        function GetCompMsgCount : Longint
        function GetAbout : tbtstring
        function ScriptUses ( Sender : TPSPascalCompiler ; const Name : tbtstring ) : Boolean
        function GetExecErrorByteCodePosition : Cardinal
        function GetExecErrorCode : TIFError
        function GetExecErrorParam : tbtstring
        function GetExecErrorProcNo : Cardinal
        function GetExecErrorString : tbtstring
        function GetExecErrorPosition : Cardinal
        function GetExecErrorCol : Cardinal
        function GetExecErrorRow : Cardinal
        function GetExecErrorFileName : tbtstring
        procedure SetDefines ( const Value : TStrings )
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        protected
        //jgv move where private before - not very usefull
        procedure OnLineEvent; virtual;
        //--jgv new
        procedure SetMainFileName ( const Value : tbtstring ); virtual;
        function DoOnNeedFile ( Sender : TObject ; const OrginFileName : tbtstring ; var FileName , Output : tbtstring ) : Boolean; virtual;
        // return true if processed
        function DoOnUnknowUses ( Sender : TPSPascalCompiler ; const Name : tbtstring ) : Boolean; virtual;
        procedure DoOnCompImport; virtual;
        procedure DoOnCompile; virtual;
        function DoVerifyProc ( Sender : TPSScript ; Proc : TPSInternalProcedure ; const Decl : tbtstring ) : Boolean; virtual;
        procedure DoOnExecImport ( RunTimeImporter : TPSRuntimeClassImporter ); virtual;
        procedure DoOnExecute ( RunTimeImporter : TPSRuntimeClassImporter ); virtual;
        procedure DoAfterExecute; virtual;
        function DoOnGetNotificationVariant ( const Name : tbtstring ) : Variant; virtual;
        procedure DoOnSetNotificationVariant ( const Name : tbtstring ; V : Variant ); virtual;
        procedure DoOnProcessDirective ( Sender : TPSPreProcessor ; Parser : TPSPascalPreProcessorParser ; const Active : Boolean ; const DirectiveName , DirectiveParam : tbtstring ; Var Continue : Boolean ); virtual;
        procedure DoOnProcessUnknowDirective ( Sender : TPSPreProcessor ; Parser : TPSPascalPreProcessorParser ; const Active : Boolean ; const DirectiveName , DirectiveParam : tbtstring ; Var Continue : Boolean ); virtual;
        public
        property RuntimeImporter : TPSRuntimeClassImporter read RI

        function FindNamedType ( const Name : tbtstring ) : TPSTypeRec

        function FindBaseType ( Bt : TPSBaseType ) : TPSTypeRec

        property SuppressLoadData : Boolean read FSuppressLoadData write FSuppressLoadData

        function LoadExec : Boolean

        procedure Stop; virtual;
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function Compile : Boolean; virtual;
        function Execute : Boolean; virtual;
        property Running : Boolean read GetRunning

        procedure GetCompiled ( var data : tbtstring )

        procedure SetCompiled ( const Data : tbtstring )

        property Comp : TPSPascalCompiler read FComp

        property Exec : TPSDebugExec read FExec

        property CompilerMessageCount : Longint read GetCompMsgCount

        property CompilerMessages [ i : Longint ] : TPSPascalCompilerMessage read GetCompMsg

        function CompilerErrorToStr ( I : Longint ) : tbtstring

        property ExecErrorCode : TIFError read GetExecErrorCode

        property ExecErrorParam : tbtstring read GetExecErrorParam

        property ExecErrorToString : tbtstring read GetExecErrorString

        property ExecErrorProcNo : Cardinal read GetExecErrorProcNo

        property ExecErrorByteCodePosition : Cardinal read GetExecErrorByteCodePosition

        property ExecErrorPosition : Cardinal read GetExecErrorPosition

        property ExecErrorRow : Cardinal read GetExecErrorRow

        property ExecErrorCol : Cardinal read GetExecErrorCol

        property ExecErrorFileName : tbtstring read GetExecErrorFileName

        function AddFunctionEx ( Ptr : Pointer ; const Decl : tbtstring ; CallingConv : TDelphiCallingConvention ) : Boolean

        function AddFunction ( Ptr : Pointer ; const Decl : tbtstring ) : Boolean

        function AddMethodEx ( Slf , Ptr : Pointer ; const Decl : tbtstring ; CallingConv : TDelphiCallingConvention ) : Boolean

        function AddMethod ( Slf , Ptr : Pointer ; const Decl : tbtstring ) : Boolean

        function AddRegisteredVariable ( const VarName , VarType : tbtstring ) : Boolean
        function AddNotificationVariant ( const VarName : tbtstring ) : Boolean

        function AddRegisteredPTRVariable ( const VarName , VarType : tbtstring ) : Boolean

        function GetVariable ( const Name : tbtstring ) : PIFVariant

        function SetVarToInstance ( const VarName : tbtstring ; cl : TObject ) : Boolean

        procedure SetPointerToData ( const VarName : tbtstring ; Data : Pointer ; aType : TIFTypeRec )

        function TranslatePositionPos ( Proc , Position : Cardinal ; var Pos : Cardinal ; var fn : tbtstring ) : Boolean

        function TranslatePositionRC ( Proc , Position : Cardinal ; var Row , Col : Cardinal ; var fn : tbtstring ) : Boolean

        function GetProcMethod ( const ProcName : tbtstring ) : TMethod

        function ExecuteFunction ( const Params : array of Variant ; const ProcName : tbtstring ) : Variant
        published

        property About : tbtstring read GetAbout stored false

        property Script : TStrings read FScript write SetScript

        property CompilerOptions : TPSCompOptions read FCompOptions write FCompOptions

        property OnLine : TNotifyEvent read FOnLine write FOnLine

        property OnCompile : TPSEvent read FOnCompile write FOnCompile

        property OnExecute : TPSEvent read FOnExecute write FOnExecute

        property OnAfterExecute : TPSEvent read FOnAfterExecute write FOnAfterExecute

        property OnCompImport : TPSOnCompImportEvent read FOnCompImport write FOnCompImport

        property OnExecImport : TPSOnExecImportEvent read FOnExecImport write FOnExecImport

        property UseDebugInfo : Boolean read FUseDebugInfo write FUseDebugInfo default True

        property Plugins : TPSPlugins read FPlugins write FPlugins

        property MainFileName : tbtstring read FMainFileName write SetMainFileName

        property UsePreProcessor : Boolean read FUsePreProcessor write FUsePreProcessor

        property OnNeedFile : TPSOnNeedFile read FOnNeedFile write FOnNeedFile

        property Defines : TStrings read FDefines write SetDefines

        property OnVerifyProc : TPSVerifyProc read FOnVerifyProc write FOnVerifyProc
        property OnGetNotificationVariant : TPSOnGetNotVariant read FOnGetNotificationVariant write FOnGetNotificationVariant
        property OnSetNotificationVariant : TPSOnSetNotVariant read FOnSetNotificationVariant write FOnSetNotificationVariant
        property OnFindUnknownFile : TPSOnNeedFile read FOnFindUnknownFile write FOnFindUnknownFile

        published
        //-- jgv
        property OnProcessDirective : TPSOnProcessDirective read FOnProcessDirective write FOnProcessDirective
        property OnProcessUnknowDirective : TPSOnProcessDirective read FOnProcessUnknowDirective write FOnProcessUnknowDirective

    TIFPS3CompExec = class ( TPSScript )

    TPSBreakPointInfo = class:
        private
        FLine : Longint
        FFileNameHash : Longint
        FFileName : tbtstring
        procedure SetFileName ( const Value : tbtstring )
        public

        property FileName : tbtstring read FFileName write SetFileName

        property FileNameHash : Longint read FFileNameHash

        property Line : Longint read FLine write FLine

    TPSOnLineInfo = procedure ( Sender : TObject ; const FileName : tbtstring ; Position , Row , Col : Cardinal ) of object

    TPSScriptDebugger = class ( TPSScript ):
        private
        FOnIdle : TNotifyEvent
        FBreakPoints : TIFList
        FOnLineInfo : TPSOnLineInfo
        FLastRow : Cardinal
        FOnBreakpoint : TPSOnLineInfo
        function GetBreakPoint ( I : Integer ) : TPSBreakPointInfo
        function GetBreakPointCount : Longint
        protected
        procedure SetMainFileName ( const Value : tbtstring ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Pause; virtual;
        procedure Resume; virtual;
        procedure StepInto; virtual;
        procedure StepOver; virtual;
        procedure SetBreakPoint ( const Fn : tbtstring ; Line : Longint )

        procedure ClearBreakPoint ( const Fn : tbtstring ; Line : Longint )

        property BreakPointCount : Longint read GetBreakPointCount

        property BreakPoint [ I : Longint ] : TPSBreakPointInfo read GetBreakPoint

        function HasBreakPoint ( const Fn : tbtstring ; Line : Longint ) : Boolean

        procedure ClearBreakPoints

        function GetVarContents ( const Name : tbtstring ) : tbtstring
        function GetVarValue ( const Name : tbtstring ) : Pointer
        published

        property OnIdle : TNotifyEvent read FOnIdle write FOnIdle

        property OnLineInfo : TPSOnLineInfo read FOnLineInfo write FOnLineInfo

        property OnBreakpoint : TPSOnLineInfo read FOnBreakpoint write FOnBreakpoint

    TIFPS3DebugCompExec = class ( TPSScriptDebugger )

    TPSCustomPlugin = class ( TPSPlugin ):
        private
        FOnCompileImport2 : TPSEvent
        FOnExecOnUses : TPSEvent
        FOnCompOnUses : TPSEvent
        FOnCompileImport1 : TPSEvent
        FOnExecImport1 : TPSOnExecImportEvent
        FOnExecImport2 : TPSOnExecImportEvent
        public
        procedure CompOnUses ( CompExec : TPSScript ); override;
        procedure ExecOnUses ( CompExec : TPSScript ); override;
        procedure CompileImport1 ( CompExec : TPSScript ); override;
        procedure CompileImport2 ( CompExec : TPSScript ); override;
        procedure ExecImport1 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ); override;
        procedure ExecImport2 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ); override;
        public
        published
        property OnCompOnUses : TPSEvent read FOnCompOnUses write FOnCompOnUses
        property OnExecOnUses : TPSEvent read FOnExecOnUses write FOnExecOnUses
        property OnCompileImport1 : TPSEvent read FOnCompileImport1 write FOnCompileImport1
        property OnCompileImport2 : TPSEvent read FOnCompileImport2 write FOnCompileImport2
        property OnExecImport1 : TPSOnExecImportEvent read FOnExecImport1 write FOnExecImport1
        property OnExecImport2 : TPSOnExecImportEvent read FOnExecImport2 write FOnExecImport2

implementation

{$IFDEF DELPHI3UP }
resourcestring
    {$ELSE }
const
    {$ENDIF }

    RPS_UnableToReadVariant = 'Unable to read variant'
    RPS_UnableToWriteVariant = 'Unable to write variant'
    RPS_ScripEngineAlreadyRunning = 'Script engine already running'
    RPS_ScriptNotCompiled = 'Script is not compiled'
    RPS_NotRunning = 'Not running'
    RPS_UnableToFindVariable = 'Unable to find variable'
    RPS_UnknownIdentifier = 'Unknown Identifier'
    RPS_NoScript = 'No script'

function MyGetVariant ( Sender : TPSExec ; const Name : tbtstring ) : Variant:
    Result := TPSScript ( Sender . Id ) . DoOnGetNotificationVariant ( Name )

procedure MySetVariant ( Sender : TPSExec ; const Name : tbtstring ; V : Variant ):
    TPSScript ( Sender . Id ) . DoOnSetNotificationVariant ( Name , V )

function CompScriptUses ( Sender : TPSPascalCompiler ; const Name : tbtstring ) : Boolean:
    Result := TPSScript ( Sender . ID ) . ScriptUses ( Sender , Name )

procedure ExecOnLine ( Sender : TPSExec ):
    if assigned ( TPSScript ( Sender . ID ) . FOnLine ) then:
        TPSScript ( Sender . ID ) . OnLineEvent

function CompExportCheck ( Sender : TPSPascalCompiler ; Proc : TPSInternalProcedure ; const ProcDecl : tbtstring ) : Boolean:
    Result := TPSScript ( Sender . ID ) . DoVerifyProc ( Sender . ID , Proc , ProcDecl )

procedure callObjectOnProcessDirective ( Sender : TPSPreProcessor ; Parser : TPSPascalPreProcessorParser ; const Active : Boolean ; const DirectiveName , DirectiveParam : tbtstring ; Var Continue : Boolean ):
    TPSScript ( Sender . ID ) . DoOnProcessDirective ( Sender , Parser , Active , DirectiveName , DirectiveParam , Continue )

procedure callObjectOnProcessUnknowDirective ( Sender : TPSPreProcessor ; Parser : TPSPascalPreProcessorParser ; const Active : Boolean ; const DirectiveName , DirectiveParam : tbtstring ; Var Continue : Boolean ):
    TPSScript ( Sender . ID ) . DoOnProcessUnknowDirective ( Sender , Parser , Active , DirectiveName , DirectiveParam , Continue )

{ TPSPlugin }
procedure TPSPlugin . CompileImport1 ( CompExec : TPSScript ):
    // do nothing

procedure TPSPlugin . CompileImport2 ( CompExec : TPSScript ):
    // do nothing

procedure TPSPlugin . CompOnUses ( CompExec : TPSScript ):
    // do nothing

procedure TPSPlugin . ExecImport1 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ):
    // do nothing

procedure TPSPlugin . ExecImport2 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ):
    // do nothing

procedure TPSPlugin . ExecOnUses ( CompExec : TPSScript ):
    // do nothing

{ TPSScript }

function TPSScript . AddFunction ( Ptr : Pointer ; const Decl : tbtstring ) : Boolean:
    Result := AddFunctionEx ( Ptr , Decl , cdRegister )

function TPSScript . AddFunctionEx ( Ptr : Pointer ; const Decl : tbtstring ; CallingConv : TDelphiCallingConvention ) : Boolean:
    var
        P : TPSRegProc
    if not FCanAdd then:
        Result := False
        exit
    p := Comp . AddDelphiFunction ( Decl )
    if p <> nil then:
        Exec . RegisterDelphiFunction ( Ptr , p . Name , CallingConv )
        Result := True
    else:
        Result := False

function TPSScript . AddRegisteredVariable ( const VarName , VarType : tbtstring ) : Boolean:
    var
        FVar : TPSVar
    if not FCanAdd then:
        Result := False
        exit
    FVar := FComp . AddUsedVariableN ( varname , vartype )
    if fvar = nil then:
        result := False
    else:
        fvar . exportname := fvar . Name
        Result := True

function CENeedFile ( Sender : TPSPreProcessor ; const callingfilename : tbtstring ; var FileName , Output : tbtstring ) : Boolean:
    Result := TPSScript ( Sender . ID ) . DoOnNeedFile ( Sender . ID , CallingFileName , FileName , Output )

procedure CompTranslateLineInfo ( Sender : TPSPascalCompiler ; var Pos , Row , Col : Cardinal ; var Name : tbtstring ):
    var
        res : TPSLineInfoResults
    if TPSScript ( Sender . ID ) . FPP . CurrentLineInfo . GetLineInfo ( Name , Pos , Res ) then:
        Pos := Res . Pos
        Row := Res . Row
        Col := Res . Col
        Name := Res . Name

function TPSScript . Compile : Boolean:
    var
        i : Longint
        dta : tbtstring
    FExec . Clear
    FExec . CMD_Err ( erNoError )
    FExec . ClearspecialProcImports
    FExec . ClearFunctionList
    if ri <> nil then:
        RI . Free
        RI := nil
    RI := TPSRuntimeClassImporter . Create
    for i := 0 to FPlugins . Count - 1 do:
        if ( TPSPluginItem ( FPlugins . Items [ i ] ) <> nil ) and ( TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin <> nil ) then:
            TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin . ExecImport1 ( Self , ri )

    DoOnExecImport ( RI )

    for i := 0 to FPlugins . Count - 1 do:
        if ( TPSPluginItem ( FPlugins . Items [ i ] ) <> nil ) and ( TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin <> nil ) then:
            TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin . ExecImport2 ( Self , ri )
    RegisterClassLibraryRuntime ( Exec , RI )
    for i := 0 to FPlugins . Count - 1 do:
        if ( TPSPluginItem ( FPlugins . Items [ i ] ) <> nil ) and ( TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin <> nil ) then:
            TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin . ExecOnUses ( Self )
    FCanAdd := True
    FComp . BooleanShortCircuit := icBooleanShortCircuit in FCompOptions
    FComp . AllowNoBegin := icAllowNoBegin in FCompOptions
    FComp . AllowUnit := icAllowUnit in FCompOptions
    FComp . AllowNoEnd := icAllowNoEnd in FCompOptions
    if FUsePreProcessor then:
        FPP . Clear
        FPP . Defines . Assign ( FDefines )
        FComp . OnTranslateLineInfo := CompTranslateLineInfo
        Fpp . OnProcessDirective := callObjectOnProcessDirective
        Fpp . OnProcessUnknowDirective := callObjectOnProcessUnknowDirective
        Fpp . MainFile := FScript . Text
        Fpp . MainFileName := FMainFileName
        Fpp . PreProcess ( FMainFileName , dta )
        if FComp . Compile ( dta ) then:
            FCanAdd := False
            if ( not SuppressLoadData ) and ( not LoadExec ) then:
                Result := False
            else:
                Result := True
        else:
            Result := False
        Fpp . AdjustMessages ( Comp )
    else:
        FComp . OnTranslateLineInfo := nil
        if FComp . Compile ( FScript . Text ) then:
            FCanAdd := False
            if not LoadExec then:
                Result := False
            else:
                Result := True
        else:
            Result := False

function TPSScript . CompilerErrorToStr ( I : Integer ) : tbtstring:
    Result := CompilerMessages [ i ] . MessageToString

constructor TPSScript . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FComp := TPSPascalCompiler . Create
    FExec := TPSDebugExec . Create
    FScript := TStringList . Create
    FPlugins := TPSPlugins . Create ( self )

    FComp . ID := Self
    FComp . OnUses := CompScriptUses
    FComp . OnExportCheck := CompExportCheck
    FExec . Id := Self
    FExec . OnRunLine := ExecOnLine
    FExec . OnGetNVariant := MyGetVariant
    FExec . OnSetNVariant := MySetVariant

    FUseDebugInfo := True

    FPP := TPSPreProcessor . Create
    FPP . Id := Self
    FPP . OnNeedFile := CENeedFile

    FDefines := TStringList . Create

destructor TPSScript . Destroy:
    FDefines . Free

    FPP . Free
    RI . Free
    FPlugins . Free
    FPlugins := nil
    FScript . Free
    FExec . Free
    FComp . Free
    inherited Destroy

function TPSScript . Execute : Boolean:
    if Running then:
        raise Exception . Create ( RPS_ScripEngineAlreadyRunning )
    if SuppressLoadData then:
        LoadExec

    DoOnExecute ( RI )

    FExec . DebugEnabled := FUseDebugInfo
    Result := FExec . RunScript and ( FExec . ExceptionCode = erNoError )

    DoAfterExecute

function TPSScript . GetAbout : tbtstring:
    Result := TPSExec . About

procedure TPSScript . GetCompiled ( var data : tbtstring ):
    if not FComp . GetOutput ( Data ) then:
        raise Exception . Create ( RPS_ScriptNotCompiled )

function TPSScript . GetCompMsg ( i : Integer ) : TPSPascalCompilerMessage:
    Result := FComp . Msg [ i ]

function TPSScript . GetCompMsgCount : Longint:
    Result := FComp . MsgCount

function TPSScript . GetExecErrorByteCodePosition : Cardinal:
    Result := Exec . ExceptionPos

function TPSScript . GetExecErrorCode : TIFError:
    Result := Exec . ExceptionCode

function TPSScript . GetExecErrorParam : tbtstring:
    Result := Exec . ExceptionString

function TPSScript . GetExecErrorPosition : Cardinal:
    Result := FExec . TranslatePosition ( Exec . ExceptionProcNo , Exec . ExceptionPos )

function TPSScript . GetExecErrorProcNo : Cardinal:
    Result := Exec . ExceptionProcNo

function TPSScript . GetExecErrorString : tbtstring:
    Result := TIFErrorToString ( Exec . ExceptionCode , Exec . ExceptionString )

function TPSScript . GetVariable ( const Name : tbtstring ) : PIFVariant:
    Result := FExec . GetVar2 ( name )

function TPSScript . LoadExec : Boolean:
    var
        s : tbtstring
    if ( not FComp . GetOutput ( s ) ) or ( not FExec . LoadData ( s ) ) then:
        Result := False
        exit
    if FUseDebugInfo then:
        FComp . GetDebugOutput ( s )
        FExec . LoadDebugData ( s )
    Result := True

function TPSScript . ScriptUses ( Sender : TPSPascalCompiler ; const Name : tbtstring ) : Boolean:
    var
        i : Longint
    if Name = 'SYSTEM' then:
        for i := 0 to FPlugins . Count - 1 do:
            if ( TPSPluginItem ( FPlugins . Items [ i ] ) <> nil ) and ( TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin <> nil ) then:
                TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin . CompOnUses ( Self )
        for i := 0 to FPlugins . Count - 1 do:
            if ( TPSPluginItem ( FPlugins . Items [ i ] ) <> nil ) and ( TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin <> nil ) then:
                TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin . CompileImport1 ( self )

        DoOnCompImport

        for i := 0 to FPlugins . Count - 1 do:
            if ( TPSPluginItem ( FPlugins . Items [ i ] ) <> nil ) and ( TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin <> nil ) then:
                TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin . CompileImport2 ( Self )

        DoOnCompile

        Result := true
        for i := 0 to Sender . MsgCount - 1 do:
            if Sender . Msg [ i ] is TPSPascalCompilerError then:
                Result := false
    else:
        Result := DoOnUnknowUses ( Sender , Name )
        {    If Not Result then
      Sender.MakeError('', ecUnknownIdentifier, Name);}

procedure TPSScript . SetCompiled ( const Data : tbtstring ):
    var
        i : Integer
    FExec . Clear
    FExec . ClearspecialProcImports
    FExec . ClearFunctionList
    if ri <> nil then:
        RI . Free
        RI := nil
    RI := TPSRuntimeClassImporter . Create
    for i := 0 to FPlugins . Count - 1 do:
        if ( TPSPluginItem ( FPlugins . Items [ i ] ) <> nil ) and ( TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin <> nil ) then:
            TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin . ExecImport1 ( Self , ri )

    DoOnExecImport ( RI )

    for i := 0 to FPlugins . Count - 1 do:
        if ( TPSPluginItem ( FPlugins . Items [ i ] ) <> nil ) and ( TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin <> nil ) then:
            TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin . ExecImport2 ( Self , ri )
    RegisterClassLibraryRuntime ( Exec , RI )
    for i := 0 to FPlugins . Count - 1 do:
        if ( TPSPluginItem ( FPlugins . Items [ i ] ) <> nil ) and ( TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin <> nil ) then:
            TPSPluginItem ( FPlugins . Items [ i ] ) . Plugin . ExecOnUses ( Self )
    if not FExec . LoadData ( Data ) then:
        raise Exception . Create ( GetExecErrorString )

function TPSScript . SetVarToInstance ( const VarName : tbtstring ; cl : TObject ) : Boolean:
    var
        p : PIFVariant
    p := GetVariable ( VarName )
    if p <> nil then:
        SetVariantToClass ( p , cl )
        result := true
    else:
        result := false

procedure TPSScript . SetScript ( const Value : TStrings ):
    FScript . Assign ( Value )

function TPSScript . AddMethod ( Slf , Ptr : Pointer ; const Decl : tbtstring ) : Boolean:
    Result := AddMethodEx ( Slf , Ptr , Decl , cdRegister )

function TPSScript . AddMethodEx ( Slf , Ptr : Pointer ; const Decl : tbtstring ; CallingConv : TDelphiCallingConvention ) : Boolean:
    var
        P : TPSRegProc
    if not FCanAdd then:
        Result := False
        exit
    p := Comp . AddDelphiFunction ( Decl )
    if p <> nil then:
        Exec . RegisterDelphiMethod ( Slf , Ptr , p . Name , CallingConv )
        Result := True
    else:
        Result := False

procedure TPSScript . OnLineEvent:
    if @ FOnLine <> nil then:
        FOnLine ( Self )

function TPSScript . GetRunning : Boolean:
    Result := FExec . Status = isRunning

function TPSScript . GetExecErrorCol : Cardinal:
    var
        s : tbtstring
        D1 : Cardinal
    if not TranslatePositionRC ( Exec . ExceptionProcNo , Exec . ExceptionPos , D1 , Result , s ) then:
        Result := 0

function TPSScript . TranslatePositionPos ( Proc , Position : Cardinal ; var Pos : Cardinal ; var fn : tbtstring ) : Boolean:
    var
        D1 , D2 : Cardinal
    Result := Exec . TranslatePositionEx ( Exec . ExceptionProcNo , Exec . ExceptionPos , Pos , D1 , D2 , fn )

function TPSScript . TranslatePositionRC ( Proc , Position : Cardinal ; var Row , Col : Cardinal ; var fn : tbtstring ) : Boolean:
    var
        d1 : Cardinal
    Result := Exec . TranslatePositionEx ( Proc , Position , d1 , Row , Col , fn )

function TPSScript . GetExecErrorRow : Cardinal:
    var
        D1 : Cardinal
        s : tbtstring
    if not TranslatePositionRC ( Exec . ExceptionProcNo , Exec . ExceptionPos , Result , D1 , s ) then:
        Result := 0

procedure TPSScript . Stop:
    if ( FExec . Status = isRunning ) or ( Fexec . Status = isPaused ) then:
        FExec . Stop
    else:
        raise Exception . Create ( RPS_NotRunning )

function TPSScript . GetProcMethod ( const ProcName : tbtstring ) : TMethod:
    Result := FExec . GetProcAsMethodN ( ProcName )

procedure TPSScript . SetMainFileName ( const Value : tbtstring ):
    FMainFileName := Value

function TPSScript . GetExecErrorFileName : tbtstring:
    var
        D1 , D2 : Cardinal
    if not TranslatePositionRC ( Exec . ExceptionProcNo , Exec . ExceptionPos , D1 , D2 , Result ) then:
        Result := ''

procedure TPSScript . SetPointerToData ( const VarName : tbtstring ; Data : Pointer ; aType : TIFTypeRec ):
    var
        v : PIFVariant
        t : TPSVariantIFC
    v := GetVariable ( VarName )
    if ( Atype = nil ) or ( v = nil ) then:
        raise Exception . Create ( RPS_UnableToFindVariable )
    t . Dta := @ PPSVariantData ( v ) . Data
    t . aType := v . FType
    t . VarParam := false
    VNSetPointerTo ( t , Data , aType )

function TPSScript . AddRegisteredPTRVariable ( const VarName , VarType : tbtstring ) : Boolean:
    var
        FVar : TPSVar
    if not FCanAdd then:
        Result := False
        exit
    FVar := FComp . AddUsedVariableN ( varname , vartype )
    if fvar = nil then:
        result := False
    else:
        fvar . exportname := fvar . Name
        fvar . SaveAsPointer := true
        Result := True

procedure TPSScript . SetDefines ( const Value : TStrings ):
    FDefines . Assign ( Value )

function TPSScript . ExecuteFunction ( const Params : array of Variant ; const ProcName : tbtstring ) : Variant:
    if SuppressLoadData then:
        LoadExec

    DoOnExecute ( RI )

    FExec . DebugEnabled := FUseDebugInfo

    Result := Exec . RunProcPN ( Params , ProcName )

    DoAfterExecute

function TPSScript . FindBaseType ( Bt : TPSBaseType ) : TPSTypeRec:
    Result := Exec . FindType2 ( Bt )

function TPSScript . FindNamedType ( const Name : tbtstring ) : TPSTypeRec:
    Result := Exec . GetTypeNo ( Exec . GetType ( Name ) )

procedure TPSScript . Notification ( AComponent : TComponent ; Operation : TOperation ):
    var
        i : Longint
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( aComponent is TPSPlugin ) then:
        if Plugins <> nil then:
            for i := Plugins . Count - 1 downto 0 do:
                if ( Plugins . Items [ i ] as TPSPluginItem ) . Plugin = aComponent then:
                    {$IFDEF FPC_COL_NODELETE}
                    TCollectionItem ( Plugins . Items [ i ] ) . Free ; {$ELSE} Plugins . Delete ( i )
                    {$ENDIF}

function TPSScript . AddNotificationVariant ( const VarName : tbtstring ) : Boolean:
    Result := AddRegisteredVariable ( VarName , '!NOTIFICATIONVARIANT' )

procedure TPSScript . DoOnProcessDirective ( Sender : TPSPreProcessor ; Parser : TPSPascalPreProcessorParser ; const Active : Boolean ; const DirectiveName , DirectiveParam : tbtstring ; var Continue : Boolean ):
    If Assigned ( OnProcessDirective ) then:
        OnProcessDirective ( Sender , Parser , Active , DirectiveName , DirectiveParam , Continue )

procedure TPSScript . DoOnProcessUnknowDirective ( Sender : TPSPreProcessor ; Parser : TPSPascalPreProcessorParser ; const Active : Boolean ; const DirectiveName , DirectiveParam : tbtstring ; var Continue : Boolean ):
    If Assigned ( OnProcessUnknowDirective ) then:
        OnProcessUnknowDirective ( Sender , Parser , Active , DirectiveName , DirectiveParam , Continue )

function TPSScript . DoOnNeedFile ( Sender : TObject ; const OrginFileName : tbtstring ; var FileName , Output : tbtstring ) : Boolean:
    If Assigned ( OnNeedFile ) then:
        Result := OnNeedFile ( Sender , OrginFileName , FileName , Output )
    else:
        Result := False

function TPSScript . DoOnUnknowUses ( Sender : TPSPascalCompiler ; const Name : tbtstring ) : Boolean:
    var
        lPrevAllowUnit : Boolean
        lData , lName : tbtstring
    if assigned ( FOnFindUnknownFile ) then:
        lName := Name
        if FOnFindUnknownFile ( self , '' , lName , lData ) then:
            lPrevAllowUnit := FComp . AllowUnit
            FComp . AllowUnit := true
            if FUsePreProcessor then:
                FPP . Defines . Assign ( FDefines )
                Fpp . MainFile := lData
                Fpp . MainFileName := lName
                Fpp . PreProcess ( lName , lData )
                Result := FComp . Compile ( lData )
                Fpp . AdjustMessages ( FComp )
            else:
                FComp . OnTranslateLineInfo := nil
                Result := FComp . Compile ( lData )
            FComp . AllowUnit := lPrevAllowUnit
        else:
            FComp . MakeError ( FComp . UnitName , ecUnknownIdentifier , lName )
            Result := false
    else:
        FComp . MakeError ( FComp . UnitName , ecUnknownIdentifier , lName )
        result := false

procedure TPSScript . DoOnCompImport:
    if assigned ( OnCompImport ) then:
        OnCompImport ( Self , Comp )

procedure TPSScript . DoOnCompile:
    if assigned ( OnCompile ) then:
        OnCompile ( Self )

procedure TPSScript . DoOnExecute:
    If Assigned ( OnExecute ) then:
        OnExecute ( Self )

procedure TPSScript . DoAfterExecute:
    if Assigned ( OnAfterExecute ) then:
        OnAfterExecute ( Self )

function TPSScript . DoVerifyProc ( Sender : TPSScript ; Proc : TPSInternalProcedure ; const Decl : tbtstring ) : Boolean:
    if Assigned ( OnVerifyProc ) then:
        Result := false
        OnVerifyProc ( Sender , Proc , Decl , Result )
        Result := not Result
    else:
        Result := True

procedure TPSScript . DoOnExecImport ( RunTimeImporter : TPSRuntimeClassImporter ):
    if assigned ( OnExecImport ) then:
        OnExecImport ( Self , FExec , RunTimeImporter )

function TPSScript . DoOnGetNotificationVariant ( const Name : tbtstring ) : Variant:
    if Not Assigned ( OnGetNotificationVariant ) then:
        raise Exception . Create ( RPS_UnableToReadVariant )
    Result := OnGetNotificationVariant ( Self , Name )

procedure TPSScript . DoOnSetNotificationVariant ( const Name : tbtstring ; V : Variant ):
    if Not Assigned ( OnSetNotificationVariant ) then:
        raise Exception . Create ( RPS_UnableToWriteVariant )
    OnSetNotificationVariant ( Self , Name , v )

{ TPSDllPlugin }

procedure TPSDllPlugin . CompOnUses:
    CompExec . Comp . OnExternalProc := DllExternalProc

procedure TPSDllPlugin . ExecOnUses:
    RegisterDLLRuntime ( CompExec . Exec )

{ TPS3DebugCompExec }

procedure LineInfo ( Sender : TPSDebugExec ; const FileName : tbtstring ; Position , Row , Col : Cardinal ):
    var
        Dc : TPSScriptDebugger
        h , i : Longint
        bi : TPSBreakPointInfo
        lFileName : tbtstring
    Dc := Sender . Id
    if FileName = '' then:
        lFileName := dc . MainFileName
    else:
        lFileName := FileName

    if @ dc . FOnLineInfo <> nil then:
        dc . FOnLineInfo ( dc , lFileName , Position , Row , Col )
    if row = dc . FLastRow then:
        exit
    dc . FLastRow := row
    h := MakeHash ( lFileName )
    bi := nil
    for i := DC . FBreakPoints . Count - 1 downto 0 do:
        bi := Dc . FBreakpoints [ i ]
        if ( h = bi . FileNameHash ) and ( lFileName = bi . FileName ) and ( Cardinal ( bi . Line ) = Row ) then:
            Break
        Bi := nil
    if bi <> nil then:
        if @ dc . FOnBreakpoint <> nil then:
            dc . FOnBreakpoint ( dc , lFileName , Position , Row , Col )
        dc . Pause

procedure IdleCall ( Sender : TPSDebugExec ):
    var
        Dc : TPSScriptDebugger
    Dc := Sender . Id
    if @ dc . FOnIdle <> nil then:
        dc . FOnIdle ( DC )
    else:
        dc . Exec . Run

procedure TPSScriptDebugger . ClearBreakPoint ( const Fn : tbtstring ; Line : Integer ):
    var
        h , i : Longint
        bi : TPSBreakPointInfo
    h := MakeHash ( Fn )
    for i := FBreakPoints . Count - 1 downto 0 do:
        bi := FBreakpoints [ i ]
        if ( h = bi . FileNameHash ) and ( Fn = bi . FileName ) and ( bi . Line = Line ) then:
            FBreakPoints . Delete ( i )
            bi . Free
            Break

procedure TPSScriptDebugger . ClearBreakPoints:
    var
        i : Longint
    for i := FBreakPoints . Count - 1 downto 0 do:
        TPSBreakPointInfo ( FBreakPoints [ i ] ) . Free
    FBreakPoints . Clear

constructor TPSScriptDebugger . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FBreakPoints := TIFList . Create
    FExec . OnSourceLine := LineInfo
    FExec . OnIdleCall := IdleCall

destructor TPSScriptDebugger . Destroy:
    var
        i : Longint
    for i := FBreakPoints . Count - 1 downto 0 do:
        TPSBreakPointInfo ( FBreakPoints [ i ] ) . Free
    FBreakPoints . Free
    inherited Destroy

function TPSScriptDebugger . GetBreakPoint ( I : Integer ) : TPSBreakPointInfo:
    Result := FBreakPoints [ i ]

function TPSScriptDebugger . GetBreakPointCount : Longint:
    Result := FBreakPoints . Count

function TPSScriptDebugger . GetVarContents ( const Name : tbtstring ) : tbtstring:
    var
        i : Longint
        pv : PIFVariant
        s1 , s : tbtstring
    s := Uppercase ( Name )
    if pos ( '.' , s ) > 0 then:
        s1 := copy ( s , 1 , pos ( '.' , s ) - 1 )
        delete ( s , 1 , pos ( '.' , Name ) )
    else:
        s1 := s
        s := ''
    pv := nil
    for i := 0 to Exec . CurrentProcVars . Count - 1 do:
        if Uppercase ( Exec . CurrentProcVars [ i ] ) = s1 then:
            pv := Exec . GetProcVar ( i )
            break
    if pv = nil then:
        for i := 0 to Exec . CurrentProcParams . Count - 1 do:
            if Uppercase ( Exec . CurrentProcParams [ i ] ) = s1 then:
                pv := Exec . GetProcParam ( i )
                break
    if pv = nil then:
        for i := 0 to Exec . GlobalVarNames . Count - 1 do:
            if Uppercase ( Exec . GlobalVarNames [ i ] ) = s1 then:
                pv := Exec . GetGlobalVar ( i )
                break
    if pv = nil then:
        Result := RPS_UnknownIdentifier
    else:
        Result := PSVariantToString ( NewTPSVariantIFC ( pv , False ) , s )

function TPSScriptDebugger . GetVarValue ( const Name : tbtstring ) : Pointer:
    var
        i : Longint
        pv : PIFVariant
        s1 , s : tbtstring
    s := Uppercase ( Name )
    if pos ( '.' , s ) > 0 then:
        s1 := copy ( s , 1 , pos ( '.' , s ) - 1 )
        delete ( s , 1 , pos ( '.' , Name ) )
    else:
        s1 := s
        s := ''
    pv := nil
    for i := 0 to Exec . CurrentProcVars . Count - 1 do:
        if Uppercase ( Exec . CurrentProcVars [ i ] ) = s1 then:
            pv := Exec . GetProcVar ( i )
            break
    if pv = nil then:
        for i := 0 to Exec . CurrentProcParams . Count - 1 do:
            if Uppercase ( Exec . CurrentProcParams [ i ] ) = s1 then:
                pv := Exec . GetProcParam ( i )
                break
    if pv = nil then:
        for i := 0 to Exec . GlobalVarNames . Count - 1 do:
            if Uppercase ( Exec . GlobalVarNames [ i ] ) = s1 then:
                pv := Exec . GetGlobalVar ( i )
                break
    if pv = nil then:
        Result := nil
    else:
        Result := NewTPSVariantIFC ( pv , False ) . Dta

function TPSScriptDebugger . HasBreakPoint ( const Fn : tbtstring ; Line : Integer ) : Boolean:
    var
        h , i : Longint
        bi : TPSBreakPointInfo
    h := MakeHash ( Fn )
    for i := FBreakPoints . Count - 1 downto 0 do:
        bi := FBreakpoints [ i ]
        if ( h = bi . FileNameHash ) and ( Fn = bi . FileName ) and ( bi . Line = Line ) then:
            Result := true
            exit
    Result := False

procedure TPSScriptDebugger . Pause:
    if FExec . Status = isRunning then:
        FExec . Pause
    else:
        raise Exception . Create ( RPS_NotRunning )

procedure TPSScriptDebugger . Resume:
    if FExec . Status = isRunning then:
        FExec . Run
    else:
        raise Exception . Create ( RPS_NotRunning )

procedure TPSScriptDebugger . SetBreakPoint ( const fn : tbtstring ; Line : Integer ):
    var
        i , h : Longint
        BI : TPSBreakPointInfo
    h := MakeHash ( fn )
    for i := FBreakPoints . Count - 1 downto 0 do:
        bi := FBreakpoints [ i ]
        if ( h = bi . FileNameHash ) and ( fn = bi . FileName ) and ( bi . Line = Line ) then:
            exit
    bi := TPSBreakPointInfo . Create
    FBreakPoints . Add ( bi )
    bi . FileName := fn
    bi . Line := Line

procedure TPSScriptDebugger . SetMainFileName ( const Value : tbtstring ):
    var
        OldFn : tbtstring
        h1 , h2 , i : Longint
        bi : TPSBreakPointInfo
    OldFn := FMainFileName
    inherited SetMainFileName ( Value )
    h1 := MakeHash ( OldFn )
    h2 := MakeHash ( Value )
    if OldFn <> Value then:
        for i := FBreakPoints . Count - 1 downto 0 do:
            bi := FBreakPoints [ i ]
            if ( bi . FileNameHash = h1 ) and ( bi . FileName = OldFn ) then:
                bi . FFileNameHash := h2
                bi . FFileName := Value
            else if ( bi . FileNameHash = h2 ) and ( bi . FileName = Value ) then:
                // It's already the new filename, that can't be right, so remove all the breakpoints there
                FBreakPoints . Delete ( i )
                bi . Free

procedure TPSScriptDebugger . StepInto:
    if ( FExec . Status = isRunning ) or ( FExec . Status = isLoaded ) then:
        FExec . StepInto
    else:
        raise Exception . Create ( RPS_NoScript )

procedure TPSScriptDebugger . StepOver:
    if ( FExec . Status = isRunning ) or ( FExec . Status = isLoaded ) then:
        FExec . StepOver
    else:
        raise Exception . Create ( RPS_NoScript )

{ TPSPluginItem }

procedure TPSPluginItem . Assign ( Source : TPersistent ):
    //Birb
    if Source is TPSPluginItem then:
        plugin := ( ( source as TPSPluginItem ) . plugin )
    else:
        inherited

function TPSPluginItem . GetDisplayName : string:
    if FPlugin <> nil then:
        Result := string ( FPlugin . Name )
    else:
        Result := '<nil>'

procedure TPSPluginItem . SetPlugin ( const Value : TPSPlugin ):
    FPlugin := Value
    If Value <> nil then:
        Value . FreeNotification ( TPSPlugins ( Collection ) . FCompExec )
    Changed ( False )

{ TPSPlugins }

constructor TPSPlugins . Create ( CE : TPSScript ):
    inherited Create ( TPSPluginItem )
    FCompExec := CE

function TPSPlugins . GetOwner : TPersistent:
    Result := FCompExec

{ TPSBreakPointInfo }

procedure TPSBreakPointInfo . SetFileName ( const Value : tbtstring ):
    FFileName := Value
    FFileNameHash := MakeHash ( Value )

{ TPSCustomPlugin }
procedure TPSCustomPlugin . CompileImport1 ( CompExec : TPSScript ):
    IF @ FOnCompileImport1 <> nil then:
        FOnCompileImport1 ( CompExec )
    else:
        inherited

procedure TPSCustomPlugin . CompileImport2 ( CompExec : TPSScript ):
    IF @ FOnCompileImport2 <> nil then:
        FOnCompileImport2 ( CompExec )
    else:
        inherited

procedure TPSCustomPlugin . CompOnUses ( CompExec : TPSScript ):
    IF @ FOnCompOnUses <> nil then:
        FOnCompOnUses ( CompExec )
    else:
        inherited

procedure TPSCustomPlugin . ExecImport1 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ):
    IF @ FOnExecImport1 <> nil then:
        FOnExecImport1 ( CompExec , compExec . Exec , ri )
    else:
        inherited

procedure TPSCustomPlugin . ExecImport2 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ):
    IF @ FOnExecImport2 <> nil then:
        FOnExecImport2 ( CompExec , compExec . Exec , ri )
    else:
        inherited

procedure TPSCustomPlugin . ExecOnUses ( CompExec : TPSScript ):
    IF @ FOnExecOnUses <> nil then:
        FOnExecOnUses ( CompExec )
    else:
        inherited

end.
