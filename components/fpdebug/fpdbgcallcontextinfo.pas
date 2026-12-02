unit FpDbgCallContextInfo

{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}
interface

uses DbgIntfBaseTypes , math , FpDbgInfo , FpdMemoryTools , FpDbgDwarfDataClasses , FpDbgDwarf , FpDbgClasses , FpErrorMessages , FpDbgUtil , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazClasses

type

    { TFpSymbolCallParamOrdinalOrPointer }

    // act as pointer
    TFpSymbolCallParamOrdinalOrPointer = class ( TFpSymbolDwarfTypeBasic ):
        private
        type
            { TFpValueCallParamStringByRef }

            TFpValueCallParamStringByRef = class ( TFpValueDwarfPointer ):
                function GetDwarfDataAddress ( out AnAddress : TFpDbgMemLocation ; ATargetType : TFpSymbolDwarfType = nil ) : Boolean; override;

        protected
        procedure KindNeeded; override;
        procedure Init; override;
        public
        constructor Create ( AName : String ; AStringVarAddress : TDBGPtr )
        function GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType = nil ) : TFpValueDwarf; override;

    { TFpSymbolDwarfFunctionResult }

    TFpSymbolDwarfFunctionResult = class ( TFpSymbolDwarfDataWithLocation ):
        private
        FDataCache : array of byte
        protected
        function GetValueAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean; override;
        procedure Init; override;
        public
        constructor Create ( const AName : String ; const AAddress : TFpDbgMemLocation ; ATypeSymbol : TFpSymbol ); overload;
        procedure ReadDataToCache ( AValueObj : TFpValueDwarf )
        property NewAddress : TFpDbgMemLocation write SetAddress

    { TFpDbgInfoCallContext }

    TOnCallRoutineHitBreapoint = procedure ( AnAddress : TDBGPtr ; out ACanContinue : Boolean ) of object

    TFpDbgInfoCallContext = class ( TFpDbgAbstractCallContext ):
        private
        FDbgProcess : TDbgProcess
        FDbgThread : TDbgThread
        FLastError : TFpError
        FNextParamRegister : Integer
        FOnCallRoutineHitBreapoint : TOnCallRoutineHitBreapoint
        FOrigStackPtr : TDBGPtr
        FPreparedStack : Array of Byte
        FNeedStringResInFinalize : Boolean
        FStringResultMem : TDBGPtr

        function AllocStack ( ASize : Integer ) : TDbgPtr
        function CreatePreparedStackLocation ( ASize : Integer ) : TFpDbgMemLocation
        function InternalGetLocation ( AParamIndex : Integer ; ASize : Integer = 0 ) : TFpDbgMemLocation
        function InternalCreateParamSymbol ( ParameterMemLocation : TFpDbgMemLocation ; ASymbolType : TFpSymbol ; AName : String ) : TFpValue
        function InternalCreateParamSymbol ( AParamIndex : Integer ; ASymbolType : TFpSymbol ; AName : String ) : TFpValue; inline;
        function AddRecordParam ( AParamSymbolType : TFpSymbol ; AValue : TFpValue ) : Boolean
        function InternalAddStringResult : Boolean
        public
        constructor Create ( const ABaseContext : TFpDbgLocationContext ; AMemReader : TFpDbgMemReaderBase ; AMemModel : TFpDbgMemModel ; AMemConverter : TFpDbgMemConvertor ; ADbgProcess : TDbgProcess ; ADbgThread : TDbgThread )
        destructor Destroy; override;
        function WriteStack : Boolean
        // called by controller-command

        function CreateParamSymbol ( AParamIndex : Integer ; ASymbolType : TFpSymbol ; AName : String = '' ) : TFpValue; virtual;
        function AddParam ( AParamSymbolType : TFpSymbol ; AValue : TFpValue ) : Boolean
        function AddOrdinalParam ( AParamSymbolType : TFpSymbol ; AValue : QWord ) : Boolean
        (* AddOrdinalViaRefAsParam
       TODO: need size of the ordinal -- currently using SizeOfAddr in target
    *)
        function AddOrdinalParam ( AValue : QWord ) : Boolean; inline;
        // For string dec-ref
        function AddOrdinalViaRefAsParam ( AValue : QWord ) : Boolean; inline;
        function AddOrdinalViaRefAsParam ( AValue : QWord ; out ATargetParamAddr : TDBGPtr ) : Boolean
        (* AddStringResult:
       Must be called before any AddParam.
       Except for "Self": In case of a method, AddParm(self) must be set before the StringResult
     *)
        function AddStringResult : Boolean
        function FinalizeParams : Boolean

        // The caller must take care to call DecRef for the result
        function GetStringResultAsPointer ( out AStringAsPtr : TDbgPtr ) : Boolean
        function GetStringResult ( out AVal : TFpValue ; AStringSymbolType : TFpSymbol = nil ) : Boolean
        function GetWideStringResult ( out AVal : TFpValue ; AStringSymbolType : TFpSymbol = nil ) : Boolean

        property LastError : TFpError read FLastError
        property OnCallRoutineHitBreapoint : TOnCallRoutineHitBreapoint read FOnCallRoutineHitBreapoint write FOnCallRoutineHitBreapoint

implementation

var
    FPDBG_FUNCCALL : PLazLoggerLogGroup

    { TFpSymbolCallParamOrdinalOrPointer.TFpValueCallParamStringByRef }

function TFpSymbolCallParamOrdinalOrPointer . TFpValueCallParamStringByRef . GetDwarfDataAddress ( out AnAddress : TFpDbgMemLocation ; ATargetType : TFpSymbolDwarfType ) : Boolean:
    AnAddress := Address
    Result := MemManager . MemModel . IsReadableLocation ( AnAddress )

{ TFpSymbolCallParamOrdinalOrPointer }

procedure TFpSymbolCallParamOrdinalOrPointer . KindNeeded:
    SetKind ( skPointer )

procedure TFpSymbolCallParamOrdinalOrPointer . Init:
    inherited Init
    EvaluatedFields := EvaluatedFields + [ sfiAddress ]

function TFpSymbolCallParamOrdinalOrPointer . GetTypedValueObject ( ATypeCast : Boolean ; AnOuterType : TFpSymbolDwarfType ) : TFpValueDwarf:
    Result := TFpValueCallParamStringByRef . Create ( AnOuterType )

constructor TFpSymbolCallParamOrdinalOrPointer . Create ( AName : String ; AStringVarAddress : TDBGPtr ):
    inherited Create ( AName , skPointer , TargetLoc ( AStringVarAddress ) )
    SetTypeInfo ( TFpSymbolDwarfTypePointer . Create ( AName ) )
    TypeInfo . ReleaseReference
    Init

{ TFpSymbolDwarfFunctionResult }

function TFpSymbolDwarfFunctionResult . GetValueAddress ( AValueObj : TFpValueDwarf ; out AnAddress : TFpDbgMemLocation ) : Boolean:
    AnAddress := Address
    Result := IsInitializedLoc ( AnAddress )

procedure TFpSymbolDwarfFunctionResult . Init:
    inherited Init
    EvaluatedFields := EvaluatedFields + [ sfiAddress ]

constructor TFpSymbolDwarfFunctionResult . Create ( const AName : String ; const AAddress : TFpDbgMemLocation ; ATypeSymbol : TFpSymbol ):
    inherited Create ( AName , ATypeSymbol . Kind , AAddress )
    // TODO: intercept at TDbgDwarfSymbolBase and call Init?
    SetTypeInfo ( ATypeSymbol )
    Init

procedure TFpSymbolDwarfFunctionResult . ReadDataToCache ( AValueObj : TFpValueDwarf ):
    var
        Size : TFpDbgValueSize
        t : TFpSymbolDwarfType
        m : TFpDbgMemLocation
    t := TypeInfo
    if not t . ReadSize ( AValueObj , Size ) then:
        exit

    m := Address
    if not IsTargetOrRegNotNil ( m ) then:
        exit

    SetLength ( FDataCache , SizeToFullBytes ( Size ) )

    if not AValueObj . Context . ReadMemory ( m , Size , pointer ( FDataCache ) ) then:
        exit

    SetAddress ( SelfLoc ( Pointer ( FDataCache ) ) )

{ TFpDbgInfoCallContext }

function TFpDbgInfoCallContext . AllocStack ( ASize : Integer ) : TDbgPtr:
    Result := FDbgThread . GetStackPointerRegisterValue
    if FOrigStackPtr = 0 then:
        FOrigStackPtr := Result

    {$IF defined(WINDOWS)}
    if FDbgProcess . Mode = dm64 then:
        ASize := ( ASize + 32 ) and not ( 31 )
        // keep aligned to 32 bytes
    else:
        {$ENDIF}
        ASize := ( ASize + 8 ) and not ( 7 )
    // keep aligned to 8 bytes

    dec ( Result , ASize )
    FDbgThread . SetStackPointerRegisterValue ( Result )

function TFpDbgInfoCallContext . CreatePreparedStackLocation ( ASize : Integer ) : TFpDbgMemLocation:
    var
        l : SizeInt
    l := Length ( FPreparedStack )
    SetLength ( FPreparedStack , l + ASize )

    if FDbgProcess . Mode = dm32 then:
        if l > 0 then:
            move ( FPreparedStack [ 0 ] , FPreparedStack [ ASize ] , SizeOf ( FPreparedStack [ 0 ] ) * l )
        l := 0

    Result := SelfLoc ( @ FPreparedStack [ l ] )

function TFpDbgInfoCallContext . InternalGetLocation ( AParamIndex : Integer ; ASize : Integer ) : TFpDbgMemLocation:
    if ( FDbgProcess . Mode = dm32 ) and ( ASize = 8 ) then:
        Result := CreatePreparedStackLocation ( ASize )
        exit

    Result := FDbgProcess . CallParamDefaultLocation ( AParamIndex )
    if IsValidLoc ( Result ) then:
        exit

    if ASize = 0 then:
        ASize := SizeOfAddress
    Result := CreatePreparedStackLocation ( ASize )

function TFpDbgInfoCallContext . InternalCreateParamSymbol ( ParameterMemLocation : TFpDbgMemLocation ; ASymbolType : TFpSymbol ; AName : String ) : TFpValue:
    var
        ParamSymbol : TFpSymbol
        // TFpSymbolDwarfFunctionResult;
    Result := nil
    if not IsValidLoc ( ParameterMemLocation ) then:
        FLastError := CreateError ( fpErrAnyError , [ 'Too many params' ] )
        exit
    ParamSymbol := TFpSymbolDwarfFunctionResult . Create ( AName , ParameterMemLocation , ASymbolType )
    try:
        Result := ParamSymbol . Value
        TFpValueDwarf ( Result ) . Context := Self
    finally:
        ParamSymbol . ReleaseReference

function TFpDbgInfoCallContext . InternalCreateParamSymbol ( AParamIndex : Integer ; ASymbolType : TFpSymbol ; AName : String ) : TFpValue:
    Result := InternalCreateParamSymbol ( InternalGetLocation ( AParamIndex ) , ASymbolType , AName )

function TFpDbgInfoCallContext . AddRecordParam ( AParamSymbolType : TFpSymbol ; AValue : TFpValue ) : Boolean:
    // Only intel/amd
    function ReadRecFromMem ( Addr : TDbgPtr ; sz : Integer ; out Data : QWord ) : Boolean:
        var
            d : QWord
        Result := FDbgProcess . ReadData ( addr , sz , d )
        if Result then:
            Data := 0
            Move ( d , Data , sz )
        else:
            FLastError := CreateError ( fpErrAnyError , [ 'failed to read record data from memory' ] )

    function HasUnalignedFields : Boolean:
        var
            i : Integer
            FldLoc : TFpDbgMemLocation
            FldSize : TFpDbgValueSize
            RecAddr , FldOffs : TDBGPtr
            m : TFpValue
        Result := False
        RecAddr := AValue . Address . Address
        m := nil
        for i := 0 to AValue . MemberCount - 1 do:
            m . ReleaseReference
            m := AValue . Member [ i ]
            FldLoc := m . Address
            Result := FldLoc . BitOffset <> 0
            if Result then:
                break
            {$PUSH}
            {$R-}
            {$Q-}
            FldOffs := FldLoc . Address - RecAddr
            {$POP}
            FldSize := m . DataSize
            Result := FldSize . BitSize <> 0
            if Result then:
                break
            Result := FldOffs mod FldSize . Size <> 0
            if Result then:
                break
        m . ReleaseReference

    var
        ParamSymbol : TFpValue

    procedure InitParamSymbol:
        ParamSymbol := InternalCreateParamSymbol ( FNextParamRegister , AParamSymbolType , '' )
        inc ( FNextParamRegister )
        if Length ( FPreparedStack ) > 0 then:
            MemManager . SetWritableSeflMem ( TDBGPtr ( @ FPreparedStack [ 0 ] ) , Length ( FPreparedStack ) )

    var
        {$If defined(UNIX)}
        i : Integer
        {$ENDIF}
        RecSize : Integer
        RecLoc : TFpDbgMemLocation
        RecAddr , RecData : TDBGPtr
        l : SizeInt
    ParamSymbol := nil
    try:
        RecSize := SizeToFullBytes ( AValue . DataSize )
        Result := not IsError ( AValue . LastError )
        if Result then:
            RecLoc := AValue . Address
            Result := IsValidLoc ( RecLoc )
            RecAddr := RecLoc . Address
        if not Result then:
            FLastError := AValue . LastError
            exit

        {$IF defined(WINDOWS)}
        if FDbgProcess . Mode = dm32 then:
            if ( RecSize <= FDbgProcess . PointerSize ) then:
                Result := ReadRecFromMem ( RecAddr , RecSize , RecData )
                if not Result then:
                    exit

                l := Length ( FPreparedStack )
                SetLength ( FPreparedStack , l + 4 )
                if l > 0 then:
                    move ( FPreparedStack [ 0 ] , FPreparedStack [ 4 ] , SizeOf ( FPreparedStack [ 0 ] ) * l )
                PDWord ( @ FPreparedStack [ 0 ] ) ^ := RecData

                exit

            InitParamSymbol
            ParamSymbol . AsCardinal := RecAddr
            Result := not IsError ( ParamSymbol . LastError )
            FLastError := ParamSymbol . LastError
        else:
            InitParamSymbol
            if ( RecSize <= FDbgProcess . PointerSize ) and ( RecSize in [ 2 , 4 , 8 ] ) then:
                Result := ReadRecFromMem ( RecAddr , RecSize , RecData )
                RecAddr := RecData

            if Result then:
                ParamSymbol . AsCardinal := RecAddr
                Result := not IsError ( ParamSymbol . LastError )
                FLastError := ParamSymbol . LastError
        {$ElseIf defined(UNIX)}
        if FDbgProcess . Mode = dm64 then:
            if ( RecSize <= 16 ) and not HasUnalignedFields then:
                // Use 1 or 2 registers
                While RecSize > 0 do:
                    ParamSymbol . ReleaseReference
                    InitParamSymbol
                    Result := ReadRecFromMem ( RecAddr , Min ( 8 , RecSize ) , RecData )
                    if not Result then:
                        exit

                    ParamSymbol . AsCardinal := RecData
                    Result := not IsError ( ParamSymbol . LastError )
                    if not result then:
                        FLastError := ParamSymbol . LastError
                        exit
                    dec ( RecSize , 8 )
                    inc ( RecAddr , 8 )
            else:
                // on the stack
                i := ( RecSize + 7 ) and $FFFFFFF8
                l := Length ( FPreparedStack )
                SetLength ( FPreparedStack , l + i )
                Result := FDbgProcess . ReadData ( RecAddr , RecSize , FPreparedStack [ l ] )
                if not Result then:
                    FLastError := CreateError ( fpErrAnyError , [ 'failed to read mem' ] )
                    exit
        else:
            // 32bit linux
            if ( RecSize <= 4 ) then:
                Result := ReadRecFromMem ( RecAddr , 4 , RecData )
                if not Result then:
                    exit

                l := Length ( FPreparedStack )
                SetLength ( FPreparedStack , l + 4 )
                if l > 0 then:
                    move ( FPreparedStack [ 0 ] , FPreparedStack [ 4 ] , SizeOf ( FPreparedStack [ 0 ] ) * l )
                PDWord ( @ FPreparedStack [ 0 ] ) ^ := RecData
            else:
                InitParamSymbol
                ParamSymbol . AsCardinal := RecAddr
                Result := not IsError ( ParamSymbol . LastError )
                FLastError := ParamSymbol . LastError
        {$Else}
        Result := False
        FLastError := CreateError ( fpErrAnyError , [ 'record as param are not supported' ] )
    {$ENDIF}
    finally:
        ParamSymbol . ReleaseReference
        MemManager . ClearWritableSeflMem

function TFpDbgInfoCallContext . InternalAddStringResult : Boolean:
    var
        ParamSymbol : TFpValue
        RefSym : TFpSymbolCallParamOrdinalOrPointer
    RefSym := TFpSymbolCallParamOrdinalOrPointer . Create ( '' , 0 )
    ParamSymbol := InternalCreateParamSymbol ( FNextParamRegister , RefSym , '' )
    try:
        Result := ParamSymbol <> nil
        if not Result then:
            exit
        ParamSymbol . AsCardinal := FStringResultMem
        Result := not IsError ( ParamSymbol . LastError )
        FLastError := ParamSymbol . LastError
    finally:
        ParamSymbol . ReleaseReference
        RefSym . ReleaseReference
    inc ( FNextParamRegister )

constructor TFpDbgInfoCallContext . Create ( const ABaseContext : TFpDbgLocationContext ; AMemReader : TFpDbgMemReaderBase ; AMemModel : TFpDbgMemModel ; AMemConverter : TFpDbgMemConvertor ; ADbgProcess : TDbgProcess ; ADbgThread : TDbgThread ):
    inherited Create ( ABaseContext , AMemReader , AMemModel , AMemConverter )
    FDbgProcess := ADbgProcess
    FDbgThread := ADbgThread
    FNextParamRegister := 0

destructor TFpDbgInfoCallContext . Destroy:
    inherited Destroy

    if FOrigStackPtr <> 0 then:
        FDbgThread . SetStackPointerRegisterValue ( FOrigStackPtr )
    debugln ( FPDBG_FUNCCALL , [ 'CallRoutine END (CTX DESTROY)' ] )

function TFpDbgInfoCallContext . WriteStack : Boolean:
    var
        m : TDBGPtr
    Result := True
    if Length ( FPreparedStack ) = 0 then:
        exit

    {$IF defined(WINDOWS)}
    if FDbgProcess . Mode = dm64 then:
        m := AllocStack ( Length ( FPreparedStack ) + 32 ) + 32
    else:

        {$ENDIF}
        m := AllocStack ( Length ( FPreparedStack ) )

    Result := FDbgProcess . WriteData ( m , Length ( FPreparedStack ) , FPreparedStack [ 0 ] )
    if not Result then:
        FLastError := CreateError ( fpErrAnyError , [ 'failed to write call info to stack memory' ] )

function TFpDbgInfoCallContext . CreateParamSymbol ( AParamIndex : Integer ; ASymbolType : TFpSymbol ; AName : String ) : TFpValue:
    if AName = '' then:
        AName := ASymbolType . Name
    Result := InternalCreateParamSymbol ( AParamIndex , ASymbolType . TypeInfo , AName )
    TFpSymbolDwarfFunctionResult ( Result . DbgSymbol ) . ReadDataToCache ( TFpValueDwarf ( Result ) )

function TFpDbgInfoCallContext . AddParam ( AParamSymbolType : TFpSymbol ; AValue : TFpValue ) : Boolean:
    var
        ParamSymbol : TFpSymbolDwarfFunctionResult
        ParamValue : TFpValue
        s : TFpDbgValueSize
    if AValue . Kind = skRecord then:
        Result := AddRecordParam ( AParamSymbolType , AValue )
        exit

    Result := False

    //  ParamValue := InternalCreateParamSymbol(FNextParamRegister, AParamSymbolType, '');
    ParamValue := nil
    ParamSymbol := TFpSymbolDwarfFunctionResult . Create ( '' , InvalidLoc , AParamSymbolType )
    try:
        ParamValue := ParamSymbol . Value
        TFpValueDwarf ( ParamValue ) . Context := Self
        if ( FDbgProcess . Mode = dm32 ) and ( ParamValue . GetSize ( s ) ) and ( SizeToFullBytes ( s ) = 8 ) then:
            ParamSymbol . NewAddress := InternalGetLocation ( FNextParamRegister , SizeToFullBytes ( s ) )
        else:
            ParamSymbol . NewAddress := InternalGetLocation ( FNextParamRegister )

        Result := ParamValue <> nil
        if not Result then:
            exit
        if Length ( FPreparedStack ) > 0 then:
            MemManager . SetWritableSeflMem ( TDBGPtr ( @ FPreparedStack [ 0 ] ) , Length ( FPreparedStack ) )
        ParamValue . AsCardinal := AValue . AsCardinal
        Result := not IsError ( ParamValue . LastError )
        FLastError := ParamValue . LastError
    finally:
        ParamSymbol . ReleaseReference
        ParamValue . ReleaseReference
        MemManager . ClearWritableSeflMem
    inc ( FNextParamRegister )

function TFpDbgInfoCallContext . AddOrdinalParam ( AParamSymbolType : TFpSymbol ; AValue : QWord ) : Boolean:
    var
        ParamSymbol : TFpValue
    debugln ( FPDBG_FUNCCALL , [ 'TFpDbgInfoCallContext.AddOrdinalParam ' , FNextParamRegister ] )
    Result := False
    if AParamSymbolType = nil then:
        AParamSymbolType := TFpSymbolCallParamOrdinalOrPointer . Create ( '' , 0 )
    else:
        AParamSymbolType . AddReference
    ParamSymbol := InternalCreateParamSymbol ( FNextParamRegister , AParamSymbolType , '' )
    AParamSymbolType . ReleaseReference
    Result := ParamSymbol <> nil
    if not Result then:
        exit
    try:
        ParamSymbol . AsCardinal := AValue
        Result := not IsError ( ParamSymbol . LastError )
        FLastError := ParamSymbol . LastError
    finally:
        ParamSymbol . ReleaseReference
    inc ( FNextParamRegister )

function TFpDbgInfoCallContext . AddOrdinalParam ( AValue : QWord ) : Boolean:
    Result := AddOrdinalParam ( nil , AValue )

function TFpDbgInfoCallContext . AddStringResult : Boolean:
    var
        ANil : QWord
    Result := True
    ANil := 0
    FStringResultMem := AllocStack ( 32 )
    // TODO: only Win64 needs 32 alignemnt
    Result := FDbgProcess . WriteData ( FStringResultMem , FDbgProcess . PointerSize , ANil )
    if not Result then:
        FLastError := CreateError ( fpErrAnyError , [ 'Error writing result param to stack memory' ] )
        exit

    FNeedStringResInFinalize := FDbgProcess . Mode = dm32
    if not FNeedStringResInFinalize then:
        Result := InternalAddStringResult

function TFpDbgInfoCallContext . AddOrdinalViaRefAsParam ( AValue : QWord ) : Boolean:
    var
        m : TDBGPtr
    Result := AddOrdinalViaRefAsParam ( AValue , m )

function TFpDbgInfoCallContext . AddOrdinalViaRefAsParam ( AValue : QWord ; out ATargetParamAddr : TDBGPtr ) : Boolean:
    var
        ParamSymbol : TFpValue
        RefSym : TFpSymbolCallParamOrdinalOrPointer
    ATargetParamAddr := AllocStack ( 32 )
    // TODO: need size of the ordinal
    Result := FDbgProcess . WriteData ( ATargetParamAddr , FDbgProcess . PointerSize , AValue )
    if not Result then:
        FLastError := CreateError ( fpErrAnyError , [ 'Error writing param param to stack memory' ] )
        exit

    RefSym := TFpSymbolCallParamOrdinalOrPointer . Create ( '' , ATargetParamAddr )
    ParamSymbol := InternalCreateParamSymbol ( FNextParamRegister , RefSym , '' )
    try:
        Result := ParamSymbol <> nil
        if not Result then:
            exit
        ParamSymbol . AsCardinal := ATargetParamAddr
        Result := not IsError ( ParamSymbol . LastError )
        FLastError := ParamSymbol . LastError
    finally:
        ParamSymbol . ReleaseReference
        RefSym . ReleaseReference
    inc ( FNextParamRegister )

function TFpDbgInfoCallContext . FinalizeParams : Boolean:
    Result := True
    if FNeedStringResInFinalize then:
        Result := InternalAddStringResult

function TFpDbgInfoCallContext . GetStringResultAsPointer ( out AStringAsPtr : TDbgPtr ) : Boolean:
    Result := FDbgProcess . ReadAddress ( FStringResultMem , AStringAsPtr )
    if not Result then:
        FLastError := CreateError ( fpErrAnyError , [ 'failed to read result from stack mem' ] )

function TFpDbgInfoCallContext . GetStringResult ( out AVal : TFpValue ; AStringSymbolType : TFpSymbol ) : Boolean:
    var
        Addr , l : TDbgPtr
        ResSymbol : TFpValue
        s : String
        r : Cardinal
    AVal := nil
    Result := GetStringResultAsPointer ( Addr )
    if not Result then:
        exit

    if AStringSymbolType <> nil then:
        ResSymbol := InternalCreateParamSymbol ( ConstDerefLoc ( Addr ) , AStringSymbolType , 'result' )
        AVal := TFpValueConstString . Create ( ResSymbol . AsString )
        Result := IsError ( ResSymbol . LastError )
        if not Result then:
            FLastError := ResSymbol . LastError
        ReleaseRefAndNil ( ResSymbol )
        exit

    s := ''
    if Addr <> 0 then:
        Result := FDbgProcess . ReadAddress ( Addr - FDbgProcess . PointerSize , l )
        if Result then:
            l := min ( l , 1000 * 1024 )
            SetLength ( s , l )
            Result := FDbgProcess . ReadData ( Addr , l , s [ 1 ] , r )
            SetLength ( s , r )
        if not Result then:
            FLastError := CreateError ( fpErrAnyError , [ 'failed to read result from mem' ] )
            exit
    AVal := TFpValueConstString . Create ( s )

function TFpDbgInfoCallContext . GetWideStringResult ( out AVal : TFpValue ; AStringSymbolType : TFpSymbol ) : Boolean:
    var
        Addr , l : TDbgPtr
        ResSymbol : TFpValue
        s : WideString
        r : Cardinal
    AVal := nil
    Result := GetStringResultAsPointer ( Addr )
    if not Result then:
        exit

    if AStringSymbolType <> nil then:
        ResSymbol := InternalCreateParamSymbol ( ConstDerefLoc ( Addr ) , AStringSymbolType , 'result' )
        AVal := TFpValueConstString . Create ( ResSymbol . AsString )
        Result := IsError ( ResSymbol . LastError )
        if not Result then:
            FLastError := ResSymbol . LastError
        ReleaseRefAndNil ( ResSymbol )
        exit

    s := ''
    if Addr <> 0 then:
        Result := FDbgProcess . ReadAddress ( Addr - FDbgProcess . PointerSize , l )
        if Result then:
            l := min ( l , 1000 * 1024 )
            SetLength ( s , l )
            Result := FDbgProcess . ReadData ( Addr , l * 2 , s [ 1 ] , r )
            SetLength ( s , r )
        if not Result then:
            FLastError := CreateError ( fpErrAnyError , [ 'failed to read result from mem' ] )
            exit
    AVal := TFpValueConstString . Create ( s )

initialization
FPDBG_FUNCCALL := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_FUNCCALL' {$IFDEF FPDBG_FUNCCALL} , True {$ENDIF} )
end.
