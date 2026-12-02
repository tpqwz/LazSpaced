unit uROPSServerLink

interface
uses SysUtils , Classes , uPSCompiler , uPSUtils , uPSRuntime , uROServer , uROClient , uRODL {$IFDEF WIN32} , Windows {$ELSE} , Types {$ENDIF} , uROTypes , uROClientIntf , uROSerializer , uPSComponent

type

    TPSROModule = class:
        protected
        class procedure ExecImp ( exec : TPSExec ; ri : TPSRuntimeClassImporter ); virtual;
        class procedure CompImp ( comp : TPSPascalCompiler ); virtual;
    TPSROModuleClass = class of TPSROModule
    TPSRemObjectsSdkPlugin = class
    TPSROModuleLoadEvent = procedure ( Sender : TPSRemObjectsSdkPlugin ) of object

    TPSRemObjectsSdkPlugin = class ( TPSPlugin ):
        private
        FRodl : TRODLLibrary
        FModules : TList
        FOnLoadModule : TPSROModuleLoadEvent

        FEnableIndyTCP : Boolean
        FEnableIndyHTTP : Boolean
        FEnableBinary : Boolean
        function GetHaveRodl : Boolean
        function MkStructName ( Struct : TRODLStruct ) : string
        public
        procedure CompileImport1 ( CompExec : TPSScript ); override;
        procedure ExecImport1 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ); override;
        protected
        procedure Loaded; override;
        public

        procedure RODLLoadFromFile ( const FileName : string )

        procedure RODLLoadFromResource

        procedure RODLLoadFromStream ( S : TStream )

        procedure ClearRodl

        property HaveRodl : Boolean read GetHaveRodl

        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure ReloadModules

        procedure RegisterModule ( Module : TPSROModuleClass )
        published
        property OnLoadModule : TPSROModuleLoadEvent read FOnLoadModule write FOnLoadModule

        property EnableIndyTCP : Boolean read FEnableIndyTCP write FEnableIndyTCP default true

        property EnableIndyHTTP : Boolean read FEnableIndyHTTP write FEnableIndyHTTP default true

        property EnableBinary : Boolean read FEnableBinary write FEnableBinary default true

implementation
uses uRODLToXML , uROPSImports

procedure SIRegisterTROTRANSPORTCHANNEL ( CL : TPSPascalCompiler ):
    With cl . AddClassN ( cl . FindClass ( 'TComponent' ) , 'TROTRANSPORTCHANNEL' ) do:

procedure SIRegisterTROMESSAGE ( CL : TPSPascalCompiler ):
    With cl . AddClassN ( cl . FindClass ( 'TComponent' ) , 'TROMESSAGE' ) do:
        RegisterProperty ( 'MESSAGENAME' , 'STRING' , iptrw )
        RegisterProperty ( 'INTERFACENAME' , 'STRING' , iptrw )

procedure TROMESSAGEINTERFACENAME_W ( Self : TROMESSAGE ; const T : STRING ):
    Self . INTERFACENAME := T

procedure TROMESSAGEINTERFACENAME_R ( Self : TROMESSAGE ; var T : STRING ):
    T := Self . INTERFACENAME

procedure TROMESSAGEMESSAGENAME_W ( Self : TROMESSAGE ; const T : STRING ):
    Self . MESSAGENAME := T

procedure TROMESSAGEMESSAGENAME_R ( Self : TROMESSAGE ; var T : STRING ):
    T := Self . MESSAGENAME

procedure RIRegisterTROTRANSPORTCHANNEL ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TROTRANSPORTCHANNEL ) do:
        RegisterVirtualConstructor ( @ TROTRANSPORTCHANNEL . CREATE , 'CREATE' )

procedure RIRegisterTROMESSAGE ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TROMESSAGE ) do:
        RegisterVirtualConstructor ( @ TROMESSAGE . CREATE , 'CREATE' )
        RegisterPropertyHelper ( @ TROMESSAGEMESSAGENAME_R , @ TROMESSAGEMESSAGENAME_W , 'MESSAGENAME' )
        RegisterPropertyHelper ( @ TROMESSAGEINTERFACENAME_R , @ TROMESSAGEINTERFACENAME_W , 'INTERFACENAME' )

(*----------------------------------------------------------------------------*)
procedure SIRegister_TROBinaryMemoryStream ( CL : TPSPascalCompiler ):
    //with RegClassS(CL,'TMemoryStream', 'TROBinaryMemoryStream') do
    with CL . AddClassN ( CL . FindClass ( 'TMemoryStream' ) , 'TROBinaryMemoryStream' ) do:
        RegisterMethod ( 'Constructor Create2( const iString : Ansistring);' )
        RegisterMethod ( 'Constructor Create;' )
        RegisterMethod ( 'Procedure Assign( iSource : TStream)' )
        RegisterMethod ( 'Function Clone : TROBinaryMemoryStream' )
        RegisterMethod ( 'Procedure LoadFromString( const iString : Ansistring)' )
        RegisterMethod ( 'Procedure LoadFromHexString( const iString : Ansistring)' )
        RegisterMethod ( 'Function ToString : AnsiString' )
        RegisterMethod ( 'Function ToHexString : Ansistring' )
        RegisterMethod ( 'Function ToReadableString : Ansistring' )
        RegisterMethod ( 'Function WriteAnsiString( AString : AnsiString) : integer' )
        RegisterProperty ( 'CapacityIncrement' , 'integer' , iptrw )

(*----------------------------------------------------------------------------*)
procedure SIRegister_uROClasses ( CL : TPSPascalCompiler ):
    SIRegister_TROBinaryMemoryStream ( CL )

(* === run-time registration functions === *)
(*----------------------------------------------------------------------------*)
procedure TROBinaryMemoryStreamCapacityIncrement_W ( Self : TROBinaryMemoryStream ; const T : integer ):
    Self . CapacityIncrement := T

(*----------------------------------------------------------------------------*)
procedure TROBinaryMemoryStreamCapacityIncrement_R ( Self : TROBinaryMemoryStream ; var T : integer ):
    T := Self . CapacityIncrement

(*----------------------------------------------------------------------------*)
Function TROBinaryMemoryStreamCreate_P ( Self : TClass ; CreateNewInstance : Boolean ) : TObject:
    Result := TROBinaryMemoryStream . Create

(*----------------------------------------------------------------------------*)
Function TROBinaryMemoryStreamCreate2_P ( Self : TClass ; CreateNewInstance : Boolean ; const iString : Ansistring ) : TObject:
    Result := TROBinaryMemoryStream . Create ( iString )

(*----------------------------------------------------------------------------*)
procedure RIRegister_TROBinaryMemoryStream ( CL : TPSRuntimeClassImporter ):
    with CL . Add ( TROBinaryMemoryStream ) do:
        RegisterConstructor ( @ TROBinaryMemoryStreamCreate2_P , 'Create2' )
        RegisterConstructor ( @ TROBinaryMemoryStreamCreate_P , 'Create' )
        RegisterMethod ( @ TROBinaryMemoryStream . Assign , 'Assign' )
        RegisterMethod ( @ TROBinaryMemoryStream . Clone , 'Clone' )
        RegisterMethod ( @ TROBinaryMemoryStream . LoadFromString , 'LoadFromString' )
        RegisterMethod ( @ TROBinaryMemoryStream . LoadFromHexString , 'LoadFromHexString' )
        RegisterMethod ( @ TROBinaryMemoryStream . ToString , 'ToString' )
        RegisterMethod ( @ TROBinaryMemoryStream . ToHexString , 'ToHexString' )
        RegisterMethod ( @ TROBinaryMemoryStream . ToReadableString , 'ToReadableString' )
        RegisterMethod ( @ TROBinaryMemoryStream . WriteAnsiString , 'WriteAnsiString' )
        RegisterPropertyHelper ( @ TROBinaryMemoryStreamCapacityIncrement_R , @ TROBinaryMemoryStreamCapacityIncrement_W , 'CapacityIncrement' )

(*----------------------------------------------------------------------------*)
procedure RIRegister_uROClasses ( CL : TPSRuntimeClassImporter ):
    RIRegister_TROBinaryMemoryStream ( CL )

(*----------------------------------------------------------------------------*)

type
    TRoObjectInstance = class
    {   }
    IROClass = interface:
        [ '{246B5804-461F-48EC-B2CA-FBB7B69B0D64}' ] function SLF : TRoObjectInstance
    TRoObjectInstance = class ( TInterfacedObject , IROClass ):
        private
        FMessage : IROMessage
        FChannel : IROTransportChannel
        public
        constructor Create
        function SLF : TRoObjectInstance
        property Message : IROMessage read FMessage write FMessage
        property Channel : IROTransportChannel read FChannel write FChannel

function CreateProc ( Caller : TPSExec ; p : PIFProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        temp , res : TPSVariantIFC
        Chan : TROTransportChannel
        Msg : TROMessage
        NewRes : TRoObjectInstance
    res := NewTPSVariantIFC ( Stack [ Stack . count - 1 ] , True )
    if ( Res . Dta = nil ) or ( res . aType . BaseType <> btInterface ) then:
        Caller . CMD_Err2 ( erCustomError , 'RO Invoker: Invalid Parameters' )
        Result := False
        exit
    IUnknown ( Res . Dta ^ ) := nil

    NewRes := TRoObjectInstance . Create

    temp := NewTPSVariantIFC ( Stack [ Stack . Count - 4 ] , True )

    if ( temp . aType <> nil ) and ( temp . Dta <> nil ) and ( Temp . aType . BaseType = btClass ) and ( TObject ( Temp . Dta ^ ) is TROTransportChannel ) then:
        Chan := TROTransportChannel ( temp . dta ^ )
    else:
        Chan := nil
    temp := NewTPSVariantIFC ( Stack [ Stack . Count - 3 ] , True )
    if ( temp . aType <> nil ) and ( temp . Dta <> nil ) and ( Temp . aType . BaseType = btClass ) and ( TObject ( Temp . Dta ^ ) is TROMessage ) then:
        Msg := TROMessage ( temp . dta ^ )
    else:
        Msg := nil
    if ( msg = nil ) or ( chan = nil ) then:
        Chan . free
        msg . Free

        NewRes . Free
        Result := false
        Caller . CMD_Err2 ( erCustomError , 'Could not create message' )
        exit

    IRoClass ( Res . Dta ^ ) := NewRes

    NewRes . Message := Msg
    NewRes . Channel := Chan
    Result := True

function NilProc ( Caller : TPSExec ; p : PIFProcRec ; Global , Stack : TPSStack ) : Boolean:
    var
        n : TPSVariantIFC
    n := NewTPSVariantIFC ( Stack [ Stack . count - 1 ] , True )
    if ( n . Dta = nil ) or ( n . aType = nil ) or ( n . aType . BaseType <> btInterface ) then:
        Caller . CMD_Err2 ( erCustomError , 'RO Invoker: Cannot free' )
        Result := False
        exit
    IUnknown ( n . Dta ^ ) := nil
    Result := True

type
    TROStructure = class ( TPersistent , IROCustomStreamableType , IROCustomStreamableStruct ):
        private
        FVar : TPSVariantIFC
        FExec : TPSExec
        protected
        function GetTypeName : string
        procedure SetTypeName ( const s : string )
        procedure Write ( Serializer : TROSerializer ; const Name : string )
        procedure Read ( Serializer : TROSerializer ; const Name : string )
        function _AddRef : Integer; stdcall;
        function _Release : Integer; stdcall;
        function QueryInterface ( const IID : TGUID ; out Obj ) : HResult; stdcall;
        function CanImplementType ( const aName : string ) : boolean
        procedure SetNull ( b : Boolean )
        function IsNull : Boolean
        public
        constructor Create ( aVar : TPSVariantIfc ; Exec : TPSExec )
    TROArray = class ( TROStructure , IROCustomStreamableType , IROCustomStreamableStruct , IROCustomStreamableArray ):
        protected
        function GetCount : Longint
        procedure SetCount ( l : Longint )

procedure WriteUserDefined ( Exec : TPSExec ; const Msg : IROMessage ; const Name : string ; const n : TPSVariantIfc ):
    var
        obj : TROStructure
    if n . aType . BaseType = btArray then:
        obj := TROArray . Create ( n , exec )
    else if n . aType . BaseType = btRecord then:
        obj := TROStructure . Create ( n , exec )
    else:
        raise Exception . Create ( 'Unknown custom type' )
    try:
        Msg . Write ( Name , obj . ClassInfo , obj , [ ] )
    finally:
        obj . Free

procedure ReadUserDefined ( Exec : TPSExec ; const Msg : IROMessage ; const Name : string ; const n : TPSVariantIfc ):
    var
        obj : TROStructure
    if n . aType . BaseType = btArray then:
        obj := TROArray . Create ( n , exec )
    else if n . aType . BaseType = btRecord then:
        obj := TROStructure . Create ( n , exec )
    else:
        raise Exception . Create ( 'Unknown custom type' )
    try:
        Msg . Read ( Name , obj . ClassInfo , obj , [ ] )
    finally:
        obj . Free

function RoProc ( Caller : TPSExec ; p : TIFExternalProcRec ; Global , Stack : TIfList ) : Boolean:
    var
        s , s2 : string
        res , n : TPSVariantIFC
        aType : TRODataType
        aMode : TRODLParamFlag
        StartOffset , I : Longint
        __request , __response : TMemoryStream
        Inst : TRoObjectInstance

    s := p . Decl

    if s [ 1 ] = #255 then:
        n := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , True )
        res . Dta := nil
        res . aType := nil
        StartOffset := Stack . Count - 2
    else:
        n := NewTPSVariantIFC ( Stack [ Stack . Count - 2 ] , True )
        res := NewTPSVariantIFC ( Stack [ Stack . Count - 1 ] , True )
        StartOffset := Stack . Count - 3

    if ( n . Dta = nil ) or ( N . aType = nil ) or ( n . aType . BaseType <> btInterface ) or ( Longint ( n . Dta ^ ) = 0 ) then:
        Caller . CMD_Err2 ( erCustomError , 'RO Invoker: Invalid Parameters' )
        Result := False
        exit

    Inst := IROClass ( n . dta ^ ) . Slf
    Delete ( s , 1 , 1 )
    i := StartOffset
    try:
        Inst . SLF . Message . InitializeRequestMessage ( Inst . Channel , '' , Copy ( p . Name , 1 , pos ( '.' , p . Name ) - 1 ) , Copy ( p . Name , pos ( '.' , p . Name ) + 1 , MaxInt ) )
        while Length ( s ) > 0 do:
            s2 := copy ( s , 2 , ord ( s [ 1 ] ) )
            aMode := TRODLParamFlag ( ord ( s [ length ( s2 ) + 2 ] ) )
            aType := TRODataType ( ord ( s [ length ( s2 ) + 3 ] ) )
            Delete ( s , 1 , length ( s2 ) + 3 )
            n := NewTPSVariantIFC ( Stack [ i ] , True )
            Dec ( I )
            if ( ( aMode = fIn ) or ( aMode = fInOut ) ) and ( n . Dta <> nil ) then:
                case aType of:
                    rtInteger:
                        Inst . Message . Write ( s2 , TypeInfo ( Integer ) , Integer ( n . Dta ^ ) , [ ] )
                    rtDateTime:
                        Inst . Message . Write ( s2 , TypeInfo ( DateTime ) , Double ( n . Dta ^ ) , [ ] )
                    rtDouble:
                        Inst . Message . Write ( s2 , TypeInfo ( Double ) , Double ( n . Dta ^ ) , [ ] )
                    rtCurrency:
                        Inst . Message . Write ( s2 , TypeInfo ( Double ) , Double ( n . Dta ^ ) , [ ] )
                    rtWideString:
                        Inst . Message . Write ( s2 , TypeInfo ( WideString ) , WideString ( n . Dta ^ ) , [ ] )
                    rtString:
                        Inst . Message . Write ( s2 , TypeInfo ( String ) , String ( n . Dta ^ ) , [ ] )
                    rtInt64:
                        Inst . Message . Write ( s2 , TypeInfo ( Int64 ) , Int64 ( n . Dta ^ ) , [ ] )
                    rtBoolean:
                        Inst . Message . Write ( s2 , TypeInfo ( Boolean ) , Byte ( n . Dta ^ ) , [ ] )
                    rtUserDefined:
                        WriteUserDefined ( Caller , Inst . Message , s2 , n )
        __request := TMemoryStream . Create
        __response := TMemoryStream . Create
        try:
            Inst . Message . WriteToStream ( __request )
            Inst . Channel . Dispatch ( __request , __response )
            Inst . Message . ReadFromStream ( __response )
        finally:
            __request . Free
            __response . Free
        s := p . Decl
        Delete ( s , 1 , 1 )
        i := StartOffset
        while Length ( s ) > 0 do:
            s2 := copy ( s , 2 , ord ( s [ 1 ] ) )
            aMode := TRODLParamFlag ( ord ( s [ length ( s2 ) + 2 ] ) )
            aType := TRODataType ( ord ( s [ length ( s2 ) + 3 ] ) )
            Delete ( s , 1 , length ( s2 ) + 3 )
            n := NewTPSVariantIFC ( Stack [ i ] , True )
            Dec ( I )
            if ( ( aMode = fOut ) or ( aMode = fInOut ) ) and ( n . Dta <> nil ) then:
                case aType of:
                    rtInteger:
                        Inst . Message . Read ( s2 , TypeInfo ( Integer ) , Longint ( n . Dta ^ ) , [ ] )
                    rtDateTime:
                        Inst . Message . Read ( s2 , TypeInfo ( DateTime ) , double ( n . dta ^ ) , [ ] )
                    rtDouble:
                        Inst . Message . Read ( s2 , TypeInfo ( Double ) , double ( n . dta ^ ) , [ ] )
                    rtCurrency:
                        Inst . Message . Read ( s2 , TypeInfo ( Double ) , double ( n . dta ^ ) , [ ] )
                    rtWideString:
                        Inst . Message . Read ( s2 , TypeInfo ( WideString ) , widestring ( n . Dta ^ ) , [ ] )
                    rtString:
                        Inst . Message . Read ( s2 , TypeInfo ( String ) , string ( n . dta ^ ) , [ ] )
                    rtInt64:
                        Inst . Message . Read ( s2 , TypeInfo ( Int64 ) , Int64 ( n . Dta ^ ) , [ ] )
                    rtBoolean:
                        Inst . Message . Read ( s2 , TypeInfo ( Boolean ) , Boolean ( n . Dta ^ ) , [ ] )
                    rtUserDefined:
                        ReadUserDefined ( Caller , Inst . Message , s2 , n )
        aType := TRODataType ( p . Decl [ 1 ] )
        case aType of:
            rtInteger:
                Inst . Message . Read ( 'Result' , TypeInfo ( Integer ) , Longint ( res . Dta ^ ) , [ ] )
            rtDateTime:
                Inst . Message . Read ( 'Result' , TypeInfo ( DateTime ) , Double ( res . dta ^ ) , [ ] )
            rtDouble:
                Inst . Message . Read ( 'Result' , TypeInfo ( Double ) , Double ( res . Dta ^ ) , [ ] )
            rtCurrency:
                Inst . Message . Read ( 'Result' , TypeInfo ( Double ) , double ( res . Dta ^ ) , [ ] )
            rtWideString:
                Inst . Message . Read ( 'Result' , TypeInfo ( WideString ) , WideString ( res . Dta ^ ) , [ ] )
            rtString:
                Inst . Message . Read ( 'Result' , TypeInfo ( String ) , String ( res . Dta ^ ) , [ ] )
            rtInt64:
                Inst . Message . Read ( 'Result' , TypeInfo ( Int64 ) , Int64 ( res . dta ^ ) , [ ] )
            rtBoolean:
                Inst . Message . Read ( 'Result' , TypeInfo ( Boolean ) , Boolean ( res . dta ^ ) , [ ] )
            rtUserDefined:
                ReadUserDefined ( Caller , Inst . Message , 'Result' , res )
    except:
        on e : Exception do:
            Caller . CMD_Err2 ( erCustomError , e . Message )
            Result := False
            exit
    Result := True

function SProcImport ( Sender : TPSExec ; p : TIFExternalProcRec ; Tag : Pointer ) : Boolean:
    var
        s : string
    s := p . Decl
    Delete ( s , 1 , pos ( ':' , s ) )
    if s [ 1 ] = '-' then:
        p . ProcPtr := @ NilProc
    else if s [ 1 ] = '!' then:
        P . ProcPtr := @ CreateProc
        p . Decl := Copy ( s , 2 , MaxInt )
    else:
        Delete ( s , 1 , 1 )
        p . Name := Copy ( S , 1 , pos ( '!' , s ) - 1 )
        Delete ( s , 1 , pos ( '!' , s ) )
        p . Decl := s
        p . ProcPtr := @ RoProc
    Result := True

type
    TMYComp = class ( TPSPascalCompiler )
    TRoClass = class ( TPSExternalClass ):
        private
        FService : TRODLService
        FNilProcNo : Cardinal
        FCompProcno : Cardinal
        function CreateParameterString ( l : TRODLOperation ) : string
        function GetDT ( DataType : string ) : TRODataType
        procedure MakeDeclFor ( Dest : TPSParametersDecl ; l : TRODLOperation )
        public
        constructor Create ( Se : TPSPascalCompiler ; Service : TRODLService ; Const Typeno : TPSType )

        function SelfType : TPSType; override;
        function Func_Find ( const Name : tbtstring ; var Index : Cardinal ) : Boolean; override;
        function Func_Call ( Index : Cardinal ; var ProcNo : Cardinal ) : Boolean; override;
        function SetNil ( var ProcNo : Cardinal ) : Boolean; override;
        function ClassFunc_Find ( const Name : tbtstring ; var Index : Cardinal ) : Boolean; override;
        function ClassFunc_Call ( Index : Cardinal ; var ProcNo : Cardinal ) : Boolean; override;
        function IsCompatibleWith ( Cl : TPSExternalClass ) : Boolean; override;

    { TROPSLink }
procedure TPSRemObjectsSdkPlugin . RODLLoadFromFile ( const FileName : string ):
    var
        f : TFileStream
    f := TFileStream . Create ( FileName , fmOpenRead or fmShareDenyNone )
    try:
        RODLLoadFromStream ( f )
    finally:
        f . Free

procedure TPSRemObjectsSdkPlugin . RODLLoadFromResource:
    var
        rs : TResourceStream
    rs := TResourceStream . Create ( HInstance , 'RODLFILE' , RT_RCDATA )
    try:
        RODLLoadFromStream ( rs )
    finally:
        rs . Free

procedure TPSRemObjectsSdkPlugin . RODLLoadFromStream ( S : TStream ):
    FreeAndNil ( FRodl )
    with TXMLToRODL . Create do:
        try:
            FRodl := Read ( S )
        finally:
            Free

destructor TPSRemObjectsSdkPlugin . Destroy:
    FreeAndNil ( FRodl )
    FModules . Free
    inherited Destroy

{ TRoClass }

constructor TRoClass . Create ( Se : TPSPascalCompiler ; Service : TRODLService ; Const Typeno : TPSType ):
    inherited Create ( SE , TypeNo )
    FService := Service
    FNilProcNo := Cardinal ( - 1 )
    FCompProcNo := Cardinal ( - 1 )

function TRoClass . GetDT ( DataType : string ) : TRODataType:
    DataType := LowerCase ( DataType )
    if DataType = 'integer' then:
        Result := rtInteger
    else if DataType = 'datetime' then:
        Result := rtDateTime
    else if DataType = 'double' then:
        Result := rtDouble
    else if DataType = 'currency' then:
        Result := rtCurrency
    else if DataType = 'widestring' then:
        Result := rtWidestring
    else if DataType = 'string' then:
        Result := rtString
    else if DataType = 'int64' then:
        Result := rtInt64
    else if DataType = 'boolean' then:
        Result := rtBoolean
    else if DataType = 'variant' then:
        Result := rtVariant
    else if DataType = 'binary' then:
        Result := rtBinary
    else:
        Result := rtUserDefined

function TRoClass . CreateParameterString ( l : TRODLOperation ) : string:
    var
        i : Longint
    if L . Result = nil then:
        Result := #$FF
    else:
        Result := Chr ( Ord ( GetDT ( l . Result . DataType ) ) )
    for i := 0 to l . Count - 1 do:
        if l . Items [ i ] . Flag = fResult then:
            Continue
        Result := Result + Chr ( Length ( l . Items [ i ] . Info . Name ) ) + l . Items [ i ] . Info . Name + Chr ( Ord ( l . Items [ i ] . Flag ) ) + Chr ( Ord ( GetDT ( l . Items [ i ] . DataType ) ) )

procedure TRoClass . MakeDeclFor ( Dest : TPSParametersDecl ; l : TRODLOperation ):
    var
        i : Longint
        dd : TPSParameterDecl
    if l . Result <> nil then:
        Dest . Result := TMyComp ( SE ) . at2ut ( SE . FindType ( l . Result . DataType ) )
    for i := 0 to l . Count - 1 do:
        if l . Items [ i ] . Flag = fResult then:
            Continue
        dd := Dest . AddParam
        if l . Items [ i ] . Flag = fIn then:
            dd . mode := pmIn
        else:
            dd . Mode := pmInOut
        dd . OrgName := l . Items [ i ] . Info . Name
        dd . aType := TMyComp ( SE ) . at2ut ( SE . FindType ( l . Items [ i ] . DataType ) )

function TRoClass . Func_Call ( Index : Cardinal ; var ProcNo : Cardinal ) : Boolean:
    var
        h , i : Longint
        s , e : string
        P : TPSProcedure
        p2 : TPSExternalProcedure
    s := 'roclass:_' + FService . Info . Name + '.' + FService . Default . Items [ Index ] . Info . Name
    h := MakeHash ( s )
    for i := 0 to TMyComp ( SE ) . FProcs . Count - 1 do:
        P := TMyComp ( SE ) . FProcs [ i ]
        if ( p is TPSExternalProcedure ) then:
            p2 := TPSExternalProcedure ( p )
            if ( p2 . RegProc . NameHash = h ) and ( Copy ( p2 . RegProc . ImportDecl , 1 , pos ( tbtchar ( '!' ) , p2 . RegProc . ImportDecl ) ) = s ) then:
                Procno := I
                Result := True
                Exit
    e := CreateParameterString ( FService . Default . Items [ Index ] )
    s := s + '!' + e
    ProcNo := TMyComp ( SE ) . AddUsedFunction2 ( P2 )
    p2 . RegProc := TPSRegProc . Create
    TMYComp ( SE ) . FRegProcs . Add ( p2 . RegProc )
    p2 . RegProc . Name := ''
    p2 . RegProc . ExportName := True
    MakeDeclFor ( p2 . RegProc . Decl , FService . Default . Items [ Index ] )
    p2 . RegProc . ImportDecl := s
    Result := True

function TRoClass . Func_Find ( const Name : tbtstring ; var Index : Cardinal ) : Boolean:
    var
        i : Longint
    for i := 0 to FService . Default . Count - 1 do:
        if CompareText ( FService . Default . Items [ i ] . Info . Name , Name ) = 0 then:
            Index := i
            Result := True
            Exit
    Result := False

const
    PSClassType = '!ROClass'
    MyGuid : TGuid = '{CADCCF37-7FA0-452E-971D-65DA691F7648}'

function TRoClass . SelfType : TPSType:
    Result := SE . FindType ( PSClassType )
    if Result = nil then:
        Result := se . AddInterface ( se . FindInterface ( 'IUnknown' ) , MyGuid , PSClassType ) . aType

function TRoClass . SetNil ( var ProcNo : Cardinal ) : Boolean:
    var
        P : TPSExternalProcedure
    if FNilProcNo <> Cardinal ( - 1 ) then:
        ProcNo := FNilProcNo
    else:
        ProcNo := TMyComp ( SE ) . AddUsedFunction2 ( P )
        p . RegProc := TPSRegProc . Create
        TMyComp ( SE ) . FRegProcs . Add ( p . RegProc )
        p . RegProc . Name := ''
        p . RegProc . ExportName := True
        with p . RegProc . Decl . AddParam do:
            OrgName := 'VarNo'
            aType := TMYComp ( Se ) . at2ut ( SelfType )
        p . RegProc . ImportDecl := 'roclass:-'
        FNilProcNo := Procno
    Result := True

function TRoClass . ClassFunc_Call ( Index : Cardinal ; var ProcNo : Cardinal ) : Boolean:
    var
        P : TPSExternalProcedure
    if FCompProcNo <> Cardinal ( - 1 ) then:
        Procno := FCompProcNo
        Result := True
        Exit
    ProcNo := TMyComp ( SE ) . AddUsedFunction2 ( P )
    p . RegProc := TPSRegProc . Create
    TMyComp ( SE ) . FRegProcs . Add ( p . RegProc )
    p . RegProc . ExportName := True
    p . RegProc . Decl . Result := TMyComp ( SE ) . at2ut ( SelfType )
    with p . RegProc . Decl . AddParam do:
        Orgname := 'Message'
        aType := TMyComp ( SE ) . at2ut ( SE . FindType ( 'TROMESSAGE' ) )
    with p . RegProc . Decl . AddParam do:
        Orgname := 'Channel'
        aType := TMyComp ( SE ) . at2ut ( SE . FindType ( 'TROTRANSPORTCHANNEL' ) )
    p . RegProc . ImportDecl := 'roclass:!'
    FCompProcNo := Procno
    Result := True

function TRoClass . ClassFunc_Find ( const Name : tbtstring ; var Index : Cardinal ) : Boolean:
    if Name = 'CREATE' then:
        Result := True
        Index := 0
    else:
        result := False

function TRoClass . IsCompatibleWith ( Cl : TPSExternalClass ) : Boolean:
    Result := Cl is TRoClass

{ TRoObjectInstance }

function TRoObjectInstance . SLF : TRoObjectInstance:
    Result := Self

constructor TRoObjectInstance . Create:
    FRefCount := 1

function TPSRemObjectsSdkPlugin . MkStructName ( Struct : TRODLStruct ) : string:
    var
        i : Longint
    Result := '!ROStruct!' + Struct . Info . Name + ','
    for i := 0 to Struct . Count - 1 do:
        Result := Result + Struct . Items [ i ] . Info . Name + ','

function CompareStructItem ( const S1 , S2 : TRODLTypedEntity ) : Integer:
    Result := CompareText ( S1 . Info . Name , S2 . Info . Name )

procedure SortStruct ( struct : TRODLStruct ; First , Last : Longint ):
    var
        l , r , Pivot : Integer
    while First < Last do:
        Pivot := ( First + Last ) div 2
        l := First - 1
        r := Last + 1
        repeat:
            repeat:
                inc ( l )
            until CompareStructItem ( Struct . Items [ l ] , Struct . Items [ Pivot ] ) >= 0
            repeat:
                dec ( r )
            until CompareStructItem ( Struct . Items [ r ] , Struct . Items [ Pivot ] ) <= 0
            if l >= r then:
                break
            Struct . Exchange ( l , r )
        until false
        if First < r then:
            SortStruct ( Struct , First , r )
        First := r + 1

procedure TPSRemObjectsSdkPlugin . CompileImport1 ( CompExec : TPSScript ):
    var
        i , i1 : Longint
        Enum : TRODLEnum
        TempType : TPSType
        Struct : TRODLStruct
        Arr : TRODLArray
        RecType : TPSRecordFieldTypeDef
        Service : TRODLService
    if FRODL = nil then:
        exit
    if CompExec . Comp . FindType ( 'TDateTime' ) = nil then:
        raise Exception . Create ( 'Please register the DateUtils library first' )
    if CompExec . Comp . FindType ( 'TStream' ) = nil then:
        raise Exception . Create ( 'Please register the sysutils/classes library first' )
    SIRegisterTROTRANSPORTCHANNEL ( CompExec . Comp )
    SIRegisterTROMESSAGE ( CompExec . Comp )
    SIRegister_uROClasses ( CompExec . Comp )
    CompExec . Comp . AddTypeCopyN ( 'Binary' , 'TROBinaryMemoryStream' )
    if CompExec . Comp . FindType ( 'DateTime' ) = nil then:
        CompExec . Comp . AddTypeCopyN ( 'DateTime' , 'TDateTime' )
    if CompExec . Comp . FindType ( 'Currency' ) = nil then:
        CompExec . Comp . AddTypeCopyN ( 'Currency' , 'Double' )
    // for now
    for i := 0 to FRodl . EnumCount - 1 do:
        Enum := FRodl . Enums [ i ]
        TempType := CompExec . Comp . AddType ( Enum . Info . Name , btEnum )
        for i1 := 0 to Enum . Count - 1 do:
            CompExec . Comp . AddConstant ( Enum . Items [ i1 ] . Info . Name , TempType ) . SetUInt ( i1 )
    for i := 0 to FRodl . StructCount - 1 do:
        Struct := FRodl . Structs [ i ]
        SortStruct ( Struct , 0 , Struct . Count - 1 )
        TempType := CompExec . Comp . AddType ( '' , btRecord )
        TempType . ExportName := True
        TempType . Name := MkStructName ( Struct )
        for i1 := 0 to Struct . Count - 1 do:
            RecType := TPSRecordType ( TempType ) . AddRecVal
            RecType . FieldOrgName := Struct . Items [ i1 ] . Info . Name
            RecType . aType := CompExec . Comp . FindType ( Struct . Items [ i1 ] . DataType )
            if RecType . aType = nil then:
                Arr := fRodl . FindArray ( Struct . Items [ i1 ] . DataType )
                if Arr <> nil then:
                    RecType . aType := CompExec . Comp . AddType ( Arr . Info . Name , btArray )
                    TPSArrayType ( RecType . aType ) . ArrayTypeNo := CompExec . Comp . FindType ( Arr . ElementType )
        CompExec . Comp . AddTypeCopy ( Struct . Info . Name , TempType )
    for i := 0 to FRodl . ArrayCount - 1 do:
        Arr := FRodl . Arrays [ i ]
        TempType := CompExec . Comp . FindType ( Arr . Info . Name )
        if TempType <> nil then:
            if not ( TempType is TPSArrayType ) then:
                CompExec . Comp . MakeError ( 'ROPS' , ecDuplicateIdentifier , Arr . Info . Name )
        else:
            TempType := CompExec . Comp . AddType ( Arr . Info . Name , btArray )
        TPSArrayType ( TempType ) . ArrayTypeNo := CompExec . Comp . FindType ( Arr . ElementType )
    for i := 0 to FRodl . ServiceCount - 1 do:
        Service := FRodl . Services [ i ]
        TempType := CompExec . Comp . AddType ( Service . Info . Name , btExtClass )
        TPSUndefinedClassType ( TempType ) . ExtClass := TRoClass . Create ( CompExec . Comp , Service , TempType )
    for i := 0 to FModules . Count - 1 do:
        TPSROModuleClass ( FModules [ i ] ) . CompImp ( CompExec . Comp )

function TPSRemObjectsSdkPlugin . GetHaveRodl : Boolean:
    Result := FRodl <> nil

procedure TPSRemObjectsSdkPlugin . ClearRodl:
    FRodl . Free
    FRodl := nil

procedure TPSRemObjectsSdkPlugin . ExecImport1 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ):
    var
        i : Longint
    if FRODL = nil then:
        exit
    CompExec . Exec . AddSpecialProcImport ( 'roclass' , SProcImport , nil )
    RIRegisterTROTRANSPORTCHANNEL ( ri )
    RIRegisterTROMESSAGE ( ri )
    RIRegister_TROBinaryMemoryStream ( ri )
    for i := 0 to FModules . Count - 1 do:
        TPSROModuleClass ( FModules [ i ] ) . ExecImp ( CompExec . Exec , ri )

constructor TPSRemObjectsSdkPlugin . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FModules := TList . Create
    //FEnableSOAP := True;
    FEnableBinary := True
    FEnableIndyTCP := True
    FEnableIndyHTTP := True

procedure TPSRemObjectsSdkPlugin . Loaded:
    inherited Loaded
    ReloadModules

procedure TPSRemObjectsSdkPlugin . RegisterModule ( Module : TPSROModuleClass ):
    FModules . Add ( Module )

procedure TPSRemObjectsSdkPlugin . ReloadModules:
    FModules . Clear
    if FEnableIndyTCP then:
        RegisterModule ( TPSROIndyTCPModule )
    if FEnableIndyHTTP then:
        RegisterModule ( TPSROIndyHTTPModule )
    //if FEnableSOAP then RegisterModule(TPSROSoapModule);
    if FEnableBinary then:
        RegisterModule ( TPSROBinModule )
    if assigned ( FOnLoadModule ) then:
        FOnLoadModule ( Self )

{ TPSROModule }

class procedure TPSROModule . CompImp ( comp : TPSPascalCompiler ):
    // do nothing

class procedure TPSROModule . ExecImp ( exec : TPSExec ; ri : TPSRuntimeClassImporter ):
    // do nothing

procedure IntRead ( Exec : TPSExec ; Serializer : TROSerializer ; const Name : string ; aVar : TPSVariantIFC ; arridx : Longint ):
    var
        i : Longint
        s , s2 : string
        r : TROStructure
    case aVar . aType . BaseType of:
        btS64:
            Serializer . Read ( Name , TypeInfo ( int64 ) , Int64 ( avar . Dta ^ ) , arridx )
        btu32:
            Serializer . Read ( Name , TypeInfo ( cardinal ) , Cardinal ( avar . Dta ^ ) , arridx )
        bts32:
            Serializer . Read ( Name , TypeInfo ( longint ) , Longint ( avar . Dta ^ ) , arridx )
        btu16:
            Serializer . Read ( Name , TypeInfo ( word ) , Word ( aVar . Dta ^ ) , arridx )
        btS16:
            Serializer . Read ( Name , TypeInfo ( smallint ) , Smallint ( aVar . Dta ^ ) , arridx )
        btu8:
            Serializer . Read ( Name , TypeInfo ( byte ) , Byte ( aVar . Dta ^ ) , arridx )
        btS8:
            Serializer . Read ( Name , TypeInfo ( shortint ) , Shortint ( aVar . Dta ^ ) , arridx )
        btDouble:
            if aVar . aType . ExportName = 'TDATETIME' then:
                Serializer . Read ( Name , TypeInfo ( datetime ) , Double ( avar . Dta ^ ) , arridx )
            else:
                Serializer . Read ( Name , TypeInfo ( double ) , Double ( aVar . Dta ^ ) , arridx )
        btSingle:
            Serializer . Read ( Name , TypeInfo ( single ) , Single ( avar . Dta ^ ) , arridx )
        btExtended:
            Serializer . Read ( Name , TypeInfo ( extended ) , Extended ( avar . dta ^ ) , arridx )
        btWideString:
            Serializer . Read ( Name , TypeInfo ( widestring ) , widestring ( avar . dta ^ ) , arridx )
        btString:
            Serializer . Read ( Name , TypeInfo ( string ) , string ( avar . dta ^ ) , arridx )
        btArray:
            if ( TPSTypeRec_Array ( avar . aType ) . ArrayType . BaseType = btRecord ) then:
                for i := 0 to PSDynArrayGetLength ( Pointer ( aVar . Dta ^ ) , aVar . aType ) - 1 do:
                    r := TROStructure . Create ( PSGetArrayField ( avar , i ) , Exec )
                    try:
                        Serializer . Read ( Name , typeinfo ( TROArray ) , r , i )
                    finally:
                        r . Free
            else if ( TPSTypeRec_Array ( avar . aType ) . ArrayType . BaseType = btArray ) then:
                for i := 0 to PSDynArrayGetLength ( Pointer ( aVar . Dta ^ ) , aVar . aType ) - 1 do:
                    r := TROArray . Create ( PSGetArrayField ( avar , i ) , Exec )
                    try:
                        Serializer . Read ( Name , typeinfo ( TROArray ) , r , i )
                    finally:
                        r . Free
            else:
                for i := 0 to PSDynArrayGetLength ( Pointer ( aVar . Dta ^ ) , aVar . aType ) - 1 do:
                    IntRead ( Exec , Serializer , Name , PSGetArrayField ( avar , i ) , i )
        btRecord:
            s := avar . aType . ExportName
            if copy ( s , 1 , 10 ) <> '!ROStruct!' then:
                raise Exception . Create ( 'Invalid structure: ' + s )
            Delete ( s , 1 , pos ( ',' , s ) )
            for i := 0 to TPSTypeRec_Record ( aVar . aType ) . FieldTypes . Count - 1 do:
                s2 := copy ( s , 1 , pos ( ',' , s ) - 1 )
                delete ( s , 1 , pos ( ',' , s ) )
                if ( TPSTypeRec ( TPSTypeRec_Record ( aVar . aType ) . FieldTypes [ i ] ) . BaseType = btRecord ) then:

                    r := TROStructure . Create ( PSGetRecField ( aVar , i ) , Exec )
                    try:
                        Serializer . Read ( s2 , typeinfo ( TROStructure ) , r , - 1 )
                    finally:
                        r . Free
                else if ( TPSTypeRec ( TPSTypeRec_Record ( aVar . aType ) . FieldTypes [ i ] ) . BaseType = btArray ) then:
                    r := TROArray . Create ( PSGetRecField ( aVar , i ) , Exec )
                    try:
                        Serializer . Read ( s2 , typeinfo ( TROArray ) , r , - 1 )
                    finally:
                        r . Free
                else:
                    IntRead ( Exec , Serializer , s2 , PSGetRecField ( aVar , i ) , - 1 )
        else:
            raise Exception . Create ( 'Unable to read type' )

procedure IntWrite ( Exec : TPSExec ; Serializer : TROSerializer ; const Name : string ; aVar : TPSVariantIFC ; arridx : Longint ):
    var
        i : Longint
        s , s2 : string
        r : TROStructure
    case aVar . aType . BaseType of:
        btS64:
            Serializer . Write ( Name , TypeInfo ( int64 ) , Int64 ( avar . Dta ^ ) , arridx )
        btu32:
            Serializer . Write ( Name , TypeInfo ( cardinal ) , Cardinal ( avar . Dta ^ ) , arridx )
        bts32:
            Serializer . Write ( Name , TypeInfo ( longint ) , Longint ( avar . Dta ^ ) , arridx )
        btu16:
            Serializer . Write ( Name , TypeInfo ( word ) , Word ( avar . Dta ^ ) , arridx )
        btS16:
            Serializer . Write ( Name , TypeInfo ( smallint ) , Smallint ( aVar . Dta ^ ) , arridx )
        btu8:
            Serializer . Write ( Name , TypeInfo ( byte ) , Byte ( aVar . Dta ^ ) , arridx )
        btS8:
            Serializer . Write ( Name , TypeInfo ( shortint ) , ShortInt ( aVar . Dta ^ ) , arridx )
        btDouble:
            if aVar . aType . ExportName = 'TDATETIME' then:
                Serializer . Write ( Name , TypeInfo ( datetime ) , Double ( aVar . Dta ^ ) , arridx )
            else:
                Serializer . Write ( Name , TypeInfo ( double ) , Double ( aVar . Dta ^ ) , arridx )
        btSingle:
            Serializer . Write ( Name , TypeInfo ( single ) , Single ( aVar . Dta ^ ) , arridx )
        btExtended:
            Serializer . Write ( Name , TypeInfo ( extended ) , Extended ( aVar . Dta ^ ) , arridx )
        btWideString:
            Serializer . Write ( Name , TypeInfo ( widestring ) , WideString ( aVar . Dta ^ ) , arridx )
        btString:
            Serializer . Write ( Name , TypeInfo ( string ) , String ( aVar . Dta ^ ) , arridx )
        btArray:
            if ( TPSTypeRec_Array ( avar . aType ) . ArrayType . BaseType = btRecord ) then:
                for i := 0 to PSDynArrayGetLength ( Pointer ( aVar . Dta ^ ) , aVar . aType ) - 1 do:
                    r := TROStructure . Create ( PSGetArrayField ( aVar , i ) , Exec )
                    try:
                        Serializer . Write ( Name , typeinfo ( TROArray ) , r , i )
                    finally:
                        r . Free
            else if ( TPSTypeRec_Array ( avar . aType ) . ArrayType . BaseType = btArray ) then:
                for i := 0 to PSDynArrayGetLength ( Pointer ( aVar . Dta ^ ) , aVar . aType ) - 1 do:
                    r := TROArray . Create ( PSGetArrayField ( aVar , i ) , Exec )
                    try:
                        Serializer . Write ( Name , typeinfo ( TROArray ) , r , i )
                    finally:
                        r . Free
            else:
                for i := 0 to PSDynArrayGetLength ( Pointer ( aVar . Dta ^ ) , aVar . aType ) - 1 do:
                    IntWrite ( Exec , Serializer , Name , PSGetArrayField ( aVar , i ) , i )
        btRecord:
            s := avar . aType . ExportName
            if copy ( s , 1 , 10 ) <> '!ROStruct!' then:
                raise Exception . Create ( 'Invalid structure: ' + s )
            Delete ( s , 1 , pos ( ',' , s ) )
            for i := 0 to TPSTypeRec_Record ( aVar . aType ) . FieldTypes . Count - 1 do:
                s2 := copy ( s , 1 , pos ( ',' , s ) - 1 )
                delete ( s , 1 , pos ( ',' , s ) )
                if ( TPSTypeRec ( TPSTypeRec_Record ( aVar . aType ) . FieldTypes [ i ] ) . BaseType = btRecord ) then:
                    r := TROStructure . Create ( PSGetRecField ( aVar , i ) , Exec )
                    try:
                        Serializer . Write ( s2 , typeinfo ( TROStructure ) , r , - 1 )
                    finally:
                        r . Free
                else if ( TPSTypeRec ( TPSTypeRec_Record ( aVar . aType ) . FieldTypes [ i ] ) . BaseType = btArray ) then:
                    r := TROArray . Create ( PSGetRecField ( aVar , i ) , Exec )
                    try:
                        Serializer . Write ( s2 , typeinfo ( TROArray ) , r , - 1 )
                    finally:
                        r . Free
                else:
                    IntWrite ( Exec , Serializer , s2 , PSGetRecField ( aVar , i ) , - 1 )
        else:
            raise Exception . Create ( 'Unable to read type' )

{ TROStructure }

constructor TROStructure . Create ( aVar : TPSVariantIfc ; Exec : TPSExec ):
    inherited Create
    FVar := aVar
    FExec := Exec

function TROStructure . IsNull : Boolean:
    Result := False

function TROStructure . QueryInterface ( const IID : TGUID ; out Obj ) : HResult:
    if GetInterface ( IID , Obj ) then:
        Result := 0
    else:
        Result := E_NOINTERFACE

procedure TROStructure . Read ( Serializer : TROSerializer ; const Name : string ):
    IntRead ( FExec , Serializer , Name , FVar , - 1 )

procedure TROStructure . SetNull ( b : Boolean ):
    // null not supported

function TROStructure . GetTypeName : string:
    var
        s : string
    s := fvar . atype . ExportName
    delete ( s , 1 , 1 )
    delete ( s , 1 , pos ( '!' , s ) )
    result := copy ( s , 1 , pos ( ',' , s ) - 1 )

procedure TROStructure . Write ( Serializer : TROSerializer ; const Name : string ):
    IntWrite ( FExec , Serializer , Name , FVar , - 1 )

function TROStructure . _AddRef : Integer:
    // do nothing
    Result := 1

function TROStructure . _Release : Integer:
    // do nothing
    Result := 1

function TROStructure . CanImplementType ( const aName : string ) : boolean:
    if SameText ( aName , Self . GetTypeName ) then:
        Result := True
    else:
        Result := False

procedure TROStructure . SetTypeName ( const s : string ):
    // Do nothing

{ TROArray }

function TROArray . GetCount : Longint:

    // we should have an array in pVar now so assume that's true
    Result := PSDynArrayGetLength ( Pointer ( fVar . Dta ^ ) , fvar . aType )

procedure TROArray . SetCount ( l : Integer ):
    PSDynArraySetLength ( Pointer ( fVAr . Dta ^ ) , fVar . aType , l )

end.
