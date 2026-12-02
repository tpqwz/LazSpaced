unit FpDebugConvDebugForJson

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , ExtCtrls , StdCtrls , ActnList , FpDebugStringConstants , FpDebugValueConvertors , FpDebugDebuggerBase , LazDebuggerValueConverter , LazDebuggerIntfBaseTypes , LazDebuggerIntf , FpDbgInfo , FpDbgClasses , FpdMemoryTools , FpDbgCallContextInfo , FpErrorMessages , DbgIntfBaseTypes

type

    { TJsonForDebugSettingsFrame }

    TJsonForDebugSettingsFrame = class ( TFrame , ILazDbgValueConverterSettingsFrameIntf ):
        ConverterWithFuncCallSettingsFrame1 : TConverterWithFuncCallSettingsFrame
        edFuncName : TEdit
        edJsonAddress : TEdit
        edJsonTypename : TEdit
        Label1 : TLabel
        lblFuncName : TLabel
        lblJsonAddress : TLabel
        lblJsonTypename : TLabel
        private

        protected
        procedure ReadFrom ( AConvertor : ILazDbgValueConverterIntf )
        function WriteTo ( AConvertor : ILazDbgValueConverterIntf ) : Boolean
        function GetFrame : TObject
        public
        constructor Create ( TheOwner : TComponent ); override;

    { TFpDbgValueConverterJsonForDebug }

    TFpDbgValueConverterJsonForDebug = class ( TFpDbgValueConverterWithFuncCall ):
        private
        FFunctionName : String
        FJsonAddressKey : String
        FJsonTypenameKey : String
        function FunctionNameIsStored : Boolean
        function GetProcAddr ( AnFpDebugger : TFpDebugDebuggerBase ; AnExpressionScope : TFpDbgSymbolScope ) : TDBGPtr
        function JsonAddressKeyIsStored : Boolean
        protected
        function GetSettingsFrame : ILazDbgValueConverterSettingsFrameIntf; override;
        procedure Init; override;
        public
        class function GetName : String; override;
        function GetRegistryEntry : TLazDbgValueConvertRegistryEntryClass; override;
        procedure Assign ( ASource : TFpDbgValueConverter ); override;
        function ConvertValue ( ASourceValue : TFpValue ; AnFpDebugger : TFpDebugDebuggerBase ; AnExpressionScope : TFpDbgSymbolScope ; var AnResData : IDbgWatchDataIntf ) : TFpValue; override;
        published
        property FunctionName : String read FFunctionName write FFunctionName stored FunctionNameIsStored
        property JsonAddressKey : String read FJsonAddressKey write FJsonAddressKey stored JsonAddressKeyIsStored
        property JsonTypenameKey : String read FJsonTypenameKey write FJsonTypenameKey

    { TFpDbgValueConverterJsonForDebugRegistryEntry }

    TFpDbgValueConverterJsonForDebugRegistryEntry = class ( TFpDbgValueConverterRegistryEntry ):
        public
        class function GetConvertorClass : TClass; override;

implementation

{$R *.lfm}

{ TJsonForDebugSettingsFrame }

procedure TJsonForDebugSettingsFrame . ReadFrom ( AConvertor : ILazDbgValueConverterIntf ):
    var
        c : TFpDbgValueConverterJsonForDebug
    ConverterWithFuncCallSettingsFrame1 . ReadFrom ( AConvertor )

    if not ( AConvertor . GetObject is TFpDbgValueConverterJsonForDebug ) then:
        exit

    c := TFpDbgValueConverterJsonForDebug ( AConvertor . GetObject )

    edFuncName . Text := c . FFunctionName
    edJsonAddress . Text := c . FJsonAddressKey
    edJsonTypename . Text := c . FJsonTypenameKey

function TJsonForDebugSettingsFrame . WriteTo ( AConvertor : ILazDbgValueConverterIntf ) : Boolean:
    var
        c : TFpDbgValueConverterJsonForDebug
    Result := ConverterWithFuncCallSettingsFrame1 . WriteTo ( AConvertor )

    if not ( AConvertor . GetObject is TFpDbgValueConverterJsonForDebug ) then:
        exit

    c := TFpDbgValueConverterJsonForDebug ( AConvertor . GetObject )

    Result := Result or ( c . FFunctionName <> trim ( edFuncName . Text ) ) or ( c . FJsonAddressKey <> trim ( edJsonAddress . Text ) ) or ( c . FJsonTypenameKey <> trim ( edJsonTypename . Text ) )

    c . FFunctionName := trim ( edFuncName . Text )
    c . FJsonAddressKey := trim ( edJsonAddress . Text )
    c . FJsonTypenameKey := trim ( edJsonTypename . Text )

function TJsonForDebugSettingsFrame . GetFrame : TObject:
    Result := Self

constructor TJsonForDebugSettingsFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    lblFuncName . Caption := drsFunctionName
    lblJsonAddress . Caption := drsKeyForAddress
    lblJsonTypename . Caption := drsKeyForTypename

{ TFpDbgValueConverterJsonForDebug }

function TFpDbgValueConverterJsonForDebug . GetProcAddr ( AnFpDebugger : TFpDebugDebuggerBase ; AnExpressionScope : TFpDbgSymbolScope ) : TDBGPtr:
    var
        CurProc : TDbgProcess
        ProcSymVal : TFpValue
        ProcSym : TFpSymbol
    Result := AnFpDebugger . GetCachedData ( pointer ( Self ) )
    if Result <> 0 then:
        exit

    CurProc := AnFpDebugger . DbgController . CurrentProcess
    if CurProc = nil then:
        exit

    ProcSymVal := AnExpressionScope . FindSymbol ( FFunctionName , '' , [ fsfIgnoreEnumVals ] )
    if ProcSymVal <> nil then:
        //and
        //   (ProcSymVal.NestedSymbolCount = 3)
        if ( ProcSymVal . Kind = skProcedure ) and IsTargetAddr ( ProcSymVal . DataAddress ) then:
            Result := ProcSymVal . DataAddress . Address
            AnFpDebugger . SetCachedData ( pointer ( TFpDbgValueConverterJsonForDebug ) , Result )
            ProcSymVal . ReleaseReference
            exit
        Result := 0
        Result := ProcSymVal . DataAddress . Address

    (* All namespaces, deliberately, and the only caller in the tree that gets
     them. FFunctionName is user supplied, so it is usually a source level
     name; the scope search above is location relative and can miss one that
     the debug info does hold. The other callers here pass linker names and
     ask for [psfLinkTableSym]. *)
    ProcSym := CurProc . FindNamedProcSymbol ( FFunctionName )
    if ( ProcSym <> nil ) and ( ProcSym . Kind = skProcedure ) and ( IsTargetAddr ( ProcSym . Address ) ) then:
        Result := ProcSym . Address . Address
        AnFpDebugger . SetCachedData ( pointer ( TFpDbgValueConverterJsonForDebug ) , Result )
    ProcSym . ReleaseReference

function TFpDbgValueConverterJsonForDebug . JsonAddressKeyIsStored : Boolean:
    Result := FJsonAddressKey <> 'Address'

function TFpDbgValueConverterJsonForDebug . FunctionNameIsStored : Boolean:
    Result := FFunctionName <> 'JsonForDebug'

function TFpDbgValueConverterJsonForDebug . GetSettingsFrame : ILazDbgValueConverterSettingsFrameIntf:
    Result := TJsonForDebugSettingsFrame . Create ( nil )

procedure TFpDbgValueConverterJsonForDebug . Init:
    inherited Init
    FFunctionName := 'JsonForDebug'
    FJsonAddressKey := 'Address'

class function TFpDbgValueConverterJsonForDebug . GetName : String:
    Result := drsCallJsonForDebug

function TFpDbgValueConverterJsonForDebug . GetRegistryEntry : TLazDbgValueConvertRegistryEntryClass:
    Result := TFpDbgValueConverterJsonForDebugRegistryEntry

procedure TFpDbgValueConverterJsonForDebug . Assign ( ASource : TFpDbgValueConverter ):
    inherited Assign ( ASource )
    if ASource is TFpDbgValueConverterJsonForDebug then:
        FFunctionName := TFpDbgValueConverterJsonForDebug ( ASource ) . FFunctionName
        FJsonAddressKey := TFpDbgValueConverterJsonForDebug ( ASource ) . FJsonAddressKey
        FJsonTypenameKey := TFpDbgValueConverterJsonForDebug ( ASource ) . FJsonTypenameKey

function TFpDbgValueConverterJsonForDebug . ConvertValue ( ASourceValue : TFpValue ; AnFpDebugger : TFpDebugDebuggerBase ; AnExpressionScope : TFpDbgSymbolScope ; var AnResData : IDbgWatchDataIntf ) : TFpValue:
    var
        CurProccess : TDbgProcess
        TpName , JsonText : String
        ProcAddr , SetLenProc , DecRefProc , TpNameAddr , TpNewNameAddr , TpNameRefAddr , TextAddr , TextRefAddr : TDbgPtr
        CallContext : TFpDbgInfoCallContext
        r : Boolean
    Result := nil

    if ( not ( svfAddress in ASourceValue . FieldFlags ) ) or ( not IsTargetAddr ( ASourceValue . Address ) ) then:
        SetError ( CreateError ( fpErrAnyError , [ 'Value not in memory' ] ) )
        exit

    TpName := ''
    if ASourceValue . TypeInfo <> nil then:
        TpName := ASourceValue . TypeInfo . Name

    if TpName = '' then:
        SetError ( CreateError ( fpErrAnyError , [ 'no typename' ] ) )
        exit

    ProcAddr := GetProcAddr ( AnFpDebugger , AnExpressionScope )
    if ProcAddr = 0 then:
        SetError ( CreateError ( fpErrAnyError , [ 'JsonForDebug not found' ] ) )
        exit

    CurProccess := AnFpDebugger . DbgController . CurrentProcess
    SetLenProc := AnFpDebugger . GetCached_FPC_ANSISTR_SETLENGTH
    DecRefProc := AnFpDebugger . GetCached_FPC_ANSISTR_DECR_REF
    if ( SetLenProc = 0 ) or ( DecRefProc = 0 ) or ( CurProccess = nil ) then:
        SetError ( CreateError ( fpErrAnyError , [ 'internal error' ] ) )
        exit

    TpNameAddr := 0
    TpNewNameAddr := 0
    TpNameRefAddr := 0
    TextAddr := 0
    TextRefAddr := 0
    try:
        if ( not AnFpDebugger . CreateAnsiStringInTarget ( SetLenProc , TpNameAddr , TpName , AnExpressionScope . LocationContext ) ) or ( TpNameAddr = 0 ) then:
            TpNameAddr := 0
            SetError ( CreateError ( fpErrAnyError , [ 'failed to set param' ] ) )
            exit

        CallContext := AnFpDebugger . DbgController . Call ( TargetLoc ( ProcAddr ) , AnExpressionScope . LocationContext , AnFpDebugger . MemReader , AnFpDebugger . MemConverter )
        if CallContext = nil then:
            SetError ( CreateError ( fpErrAnyError , [ 'function call not possible' ] ) )
            exit

        if ( not CallContext . AddOrdinalParam ( ASourceValue . Address . Address ) ) or ( not CallContext . AddOrdinalViaRefAsParam ( TpNameAddr , TpNameRefAddr ) ) or ( not CallContext . AddOrdinalViaRefAsParam ( 0 , TextRefAddr ) ) then:
            SetError ( CreateError ( fpErrAnyError , [ 'failed to set param' ] ) )
            exit

        CallContext . FinalizeParams
        // force the string as first param (32bit) // TODO

        AnFpDebugger . BeforeWatchEval ( CallContext )
        AnFpDebugger . RunProcessLoop ( not FuncCallRunAllThreads )

        if not CallContext . IsValid then:
            if ( IsError ( CallContext . LastError ) ) then:
                SetError ( CallContext . LastError )
            else if ( CallContext . Message <> '' ) then:
                SetError ( CreateError ( fpErrAnyError , [ CallContext . Message ] ) )
            exit

        r := True
        if not CurProccess . ReadAddress ( TpNameRefAddr , TpNewNameAddr ) then:
            r := False
            TpNewNameAddr := 0
        if not CurProccess . ReadAddress ( TextRefAddr , TextAddr ) then:
            r := False
            TextAddr := 0

        if not AnFpDebugger . ReadAnsiStringFromTarget ( TpNewNameAddr , TpName ) then:
            r := False
        if not AnFpDebugger . ReadAnsiStringFromTarget ( TextAddr , JsonText ) then:
            r := False

        if not r then:
            SetError ( CreateError ( fpErrAnyError , [ 'failed to get result' ] ) )
            exit

        AnFpDebugger . DbgController . AbortCurrentCommand ( True )
        CallContext . ReleaseReference

        Result := TFpValueConstString . Create ( JsonText )
        TFpValueConstString ( Result ) . SetTypeName ( TpName )

    finally:
        if TpNewNameAddr <> 0 then:
            TpNameAddr := TpNewNameAddr
        if TpNameAddr <> 0 then:
            AnFpDebugger . CallTargetFuncStringDecRef ( DecRefProc , TpNameAddr , AnExpressionScope . LocationContext )
        if TextAddr <> 0 then:
            AnFpDebugger . CallTargetFuncStringDecRef ( DecRefProc , TextAddr , AnExpressionScope . LocationContext )

{ TFpDbgValueConverterJsonForDebugRegistryEntry }

class function TFpDbgValueConverterJsonForDebugRegistryEntry . GetConvertorClass : TClass:
    Result := TFpDbgValueConverterJsonForDebug

initialization
ValueConverterRegistry . Add ( TFpDbgValueConverterJsonForDebugRegistryEntry )

end.
