{ implementation of x86         abi }

// stack length are in 4 bytes. (so 1 = 4 bytes)
// make sure all things are on stack
function RealFloatCall_Register ( p : Pointer ; _EAX , _EDX , _ECX : Cardinal ; StackData : Pointer ; StackDataLen : Longint ) : Extended; Stdcall:
    var
        E : Extended
    asm:
        mov ecx, stackdatalen
        jecxz @@2
        mov eax, stackdata
        @@1:
        mov edx, [eax]
        push edx
        sub eax, 4
        dec ecx
        or ecx, ecx
        jnz @@1
        @@2:
        mov eax,_EAX
        mov edx,_EDX
        mov ecx,_ECX
        call p
        fstp tbyte ptr [e]
    Result := E

// stack length are in 4 bytes. (so 1 = 4 bytes)
// make sure all things are on stack
function RealFloatCall_Other ( p : Pointer ; StackData : Pointer ; StackDataLen : Longint ) : Extended; Stdcall:
    var
        E : Extended
    asm:
        mov ecx, stackdatalen
        jecxz @@2
        mov eax, stackdata
        @@1:
        mov edx, [eax]
        push edx
        sub eax, 4
        dec ecx
        or ecx, ecx
        jnz @@1
        @@2:
        call p
        fstp tbyte ptr [e]
    Result := E

// stack length are in 4 bytes. (so 1 = 4 bytes)
// make sure all things are on stack
function RealFloatCall_CDecl ( p : Pointer ; StackData : Pointer ; StackDataLen : Longint ) : Extended; Stdcall:
    var
        E : Extended
    asm:
        mov ecx, stackdatalen
        jecxz @@2
        mov eax, stackdata
        @@1:
        mov edx, [eax]
        push edx
        sub eax, 4
        dec ecx
        or ecx, ecx
        jnz @@1
        @@2:
        call p
        fstp tbyte ptr [e]
        @@5:
        mov ecx, stackdatalen
        jecxz @@2
        @@6:
        pop edx
        dec ecx
        or ecx, ecx
        jnz @@6
    Result := E

// stack length are in 4 bytes. (so 1 = 4 bytes)
// make sure all things are on stack
function RealCall_Register ( p : Pointer ; _EAX , _EDX , _ECX : Cardinal ; StackData : Pointer ; StackDataLen : Longint ; ResultLength : Longint ; ResEDX : Pointer ) : Longint; Stdcall:
    var
        r : Longint
    asm:
        mov ecx, stackdatalen
        jecxz @@2
        mov eax, stackdata
        @@1:
        mov edx, [eax]
        push edx
        sub eax, 4
        dec ecx
        or ecx, ecx
        jnz @@1
        @@2:
        mov eax,_EAX
        mov edx,_EDX
        mov ecx,_ECX
        call p
        mov ecx, resultlength
        cmp ecx, 0
        je @@5
        cmp ecx, 1
        je @@3
        cmp ecx, 2
        je @@4
        mov r, eax
        jmp @@5
        @@3:
        xor ecx, ecx
        mov cl, al
        mov r, ecx
        jmp @@5
        @@4:
        xor ecx, ecx
        mov cx, ax
        mov r, ecx
        @@5:
        mov ecx, resedx
        jecxz @@6
        mov [ecx], edx
        @@6:
    Result := r

// stack length are in 4 bytes. (so 1 = 4 bytes)
// make sure all things are on stack
function RealCall_Other ( p : Pointer ; StackData : Pointer ; StackDataLen : Longint ; ResultLength : Longint ; ResEDX : Pointer ) : Longint; Stdcall:
    var
        r : Longint
    asm:
        mov ecx, stackdatalen
        jecxz @@2
        mov eax, stackdata
        @@1:
        mov edx, [eax]
        push edx
        sub eax, 4
        dec ecx
        or ecx, ecx
        jnz @@1
        @@2:
        call p
        mov ecx, resultlength
        cmp ecx, 0
        je @@5
        cmp ecx, 1
        je @@3
        cmp ecx, 2
        je @@4
        mov r, eax
        jmp @@5
        @@3:
        xor ecx, ecx
        mov cl, al
        mov r, ecx
        jmp @@5
        @@4:
        xor ecx, ecx
        mov cx, ax
        mov r, ecx
        @@5:
        mov ecx, resedx
        jecxz @@6
        mov [ecx], edx
        @@6:
    Result := r

// stack length are in 4 bytes. (so 1 = 4 bytes)
// make sure all things are on stack
function RealCall_CDecl ( p : Pointer ; StackData : Pointer ; StackDataLen : Longint ; ResultLength : Longint ; ResEDX : Pointer ) : Longint; Stdcall:
    var
        r : Longint
    asm:
        mov ecx, stackdatalen
        jecxz @@2
        mov eax, stackdata
        @@1:
        mov edx, [eax]
        push edx
        sub eax, 4
        dec ecx
        or ecx, ecx
        jnz @@1
        @@2:
        call p
        mov ecx, resultlength
        cmp ecx, 0
        je @@5
        cmp ecx, 1
        je @@3
        cmp ecx, 2
        je @@4
        mov r, eax
        jmp @@5
        @@3:
        xor ecx, ecx
        mov cl, al
        mov r, ecx
        jmp @@5
        @@4:
        xor ecx, ecx
        mov cx, ax
        mov r, ecx
        @@5:
        mov ecx, stackdatalen
        jecxz @@7
        @@6:
        pop eax
        dec ecx
        or ecx, ecx
        jnz @@6
        mov ecx, resedx
        jecxz @@7
        mov [ecx], edx
        @@7:
    Result := r

const
    EmptyPchar : array [ 0 .. 0 ] of char = #0

function TPSExec . InnerfuseCall ( _Self , Address : Pointer ; CallingConv : TPSCallingConvention ; Params : TPSList ; res : PPSVariantIFC ) : Boolean:
    var
        Stack : ansistring
        I : Longint
        RegUsage : Byte
        CallData : TPSList
        pp : ^ Byte
        {$IFDEF FPC}
        IsConstructor , IsVirtualCons : Boolean ; MethodData : TMethod
        {$ENDIF}

        EAX , EDX , ECX : Longint

    function rp ( p : PPSVariantIFC ) : PPSVariantIFC:
        if p = nil then:
            result := nil
            exit
        if p . aType . BaseType = btPointer then:
            p ^ . aType := Pointer ( Pointer ( IPointer ( p ^ . dta ) + 4 ) ^ )
            p ^ . Dta := Pointer ( p ^ . dta ^ )
        Result := p

    function GetPtr ( fVar : PPSVariantIFC ) : Boolean:
        var
            varPtr : Pointer
            UseReg : Boolean
            tempstr : tbtstring
            p : Pointer
        Result := False
        if FVar = nil then:
            exit
        if fVar . VarParam then:
            case fvar . aType . BaseType of:
                btArray:
                    if Copy ( fvar . aType . ExportName , 1 , 10 ) = '!OPENARRAY' then:
                        p := CreateOpenArray ( True , Self , FVar )
                        if p = nil then:
                            exit
                        CallData . Add ( p )
                        case RegUsage of:
                            0:
                                EAX := Longint ( POpenArray ( p ) ^ . Data )
                                Inc ( RegUsage )
                            1:
                                EDX := Longint ( POpenArray ( p ) ^ . Data )
                                Inc ( RegUsage )
                            2:
                                ECX := Longint ( POpenArray ( p ) ^ . Data )
                                Inc ( RegUsage )
                            else:
                                Stack := StringOfChar ( AnsiChar ( #0 ) , 4 ) + Stack
                                Pointer ( ( @ Stack [ 1 ] ) ^ ) := POpenArray ( p ) ^ . Data
                        case RegUsage of:
                            0:
                                EAX := Longint ( POpenArray ( p ) ^ . ItemCount - 1 )
                                Inc ( RegUsage )
                            1:
                                EDX := Longint ( POpenArray ( p ) ^ . ItemCount - 1 )
                                Inc ( RegUsage )
                            2:
                                ECX := Longint ( POpenArray ( p ) ^ . ItemCount - 1 )
                                Inc ( RegUsage )
                            else:
                                Stack := StringOfChar ( AnsiChar ( #0 ) , 4 ) + Stack
                                Longint ( ( @ Stack [ 1 ] ) ^ ) := POpenArray ( p ) ^ . ItemCount - 1
                        Result := True
                        Exit
                    else:
                        {$IFDEF PS_DYNARRAY}
                        varptr := fvar . Dta ; {$ELSE} Exit
                        {$ENDIF}
                btVariant , btSet , btStaticArray , btRecord , btInterface , btClass , {$IFNDEF PS_NOWIDESTRING} btUnicodeString , btWideString , btWideChar , {$ENDIF} btU8 , btS8 , btU16 , btS16 , btU32 , btS32 , btSingle , btDouble , btExtended , btString , btPChar , btChar , btCurrency {$IFNDEF PS_NOINT64} , bts64 {$ENDIF}:
                    Varptr := fvar . Dta
                else:
                    exit
                    //invalid type
            {case}
            case RegUsage of:
                0:
                    EAX := Longint ( VarPtr )
                    Inc ( RegUsage )
                1:
                    EDX := Longint ( VarPtr )
                    Inc ( RegUsage )
                2:
                    ECX := Longint ( VarPtr )
                    Inc ( RegUsage )
                else:
                    Stack := StringOfChar ( AnsiChar ( #0 ) , 4 ) + Stack
                    Pointer ( ( @ Stack [ 1 ] ) ^ ) := VarPtr
        else:
            UseReg := True
            case fVar ^ . aType . BaseType of:
                btSet:
                    tempstr := StringOfChar ( AnsiChar ( #0 ) , 4 )
                    case TPSTypeRec_Set ( fvar . aType ) . aByteSize of:
                        1:
                            Byte ( ( @ tempstr [ 1 ] ) ^ ) := byte ( fvar . dta ^ )
                        2:
                            word ( ( @ tempstr [ 1 ] ) ^ ) := word ( fvar . dta ^ )
                        3 , 4:
                            cardinal ( ( @ tempstr [ 1 ] ) ^ ) := cardinal ( fvar . dta ^ )
                        else:
                            pointer ( ( @ tempstr [ 1 ] ) ^ ) := fvar . dta
                btArray:
                    if Copy ( fvar ^ . aType . ExportName , 1 , 10 ) = '!OPENARRAY' then:
                        p := CreateOpenArray ( False , SElf , FVar )
                        if p = nil then:
                            exit
                        CallData . Add ( p )
                        case RegUsage of:
                            0:
                                EAX := Longint ( POpenArray ( p ) ^ . Data )
                                Inc ( RegUsage )
                            1:
                                EDX := Longint ( POpenArray ( p ) ^ . Data )
                                Inc ( RegUsage )
                            2:
                                ECX := Longint ( POpenArray ( p ) ^ . Data )
                                Inc ( RegUsage )
                            else:
                                Stack := StringOfChar ( AnsiChar ( #0 ) , 4 ) + Stack
                                Pointer ( ( @ Stack [ 1 ] ) ^ ) := POpenArray ( p ) ^ . Data
                        case RegUsage of:
                            0:
                                EAX := Longint ( POpenArray ( p ) ^ . ItemCount - 1 )
                                Inc ( RegUsage )
                            1:
                                EDX := Longint ( POpenArray ( p ) ^ . ItemCount - 1 )
                                Inc ( RegUsage )
                            2:
                                ECX := Longint ( POpenArray ( p ) ^ . ItemCount - 1 )
                                Inc ( RegUsage )
                            else:
                                Stack := StringOfChar ( AnsiChar ( #0 ) , 4 ) + Stack
                                Longint ( ( @ Stack [ 1 ] ) ^ ) := POpenArray ( p ) ^ . ItemCount - 1
                        Result := True
                        exit
                    else:
                        {$IFDEF PS_DYNARRAY}
                        TempStr := StringOfChar ( AnsiChar ( #0 ) , 4 )
                        Pointer ( ( @ TempStr [ 1 ] ) ^ ) := Pointer ( fvar . Dta ^ )
                        {$IFDEF FPC}
                        // pass dyn. arrays in registers when i386 register calling conventions are used
                        // more details -> FPC r30870
                        UseReg := CallingConv = cdRegister
                        {$ENDIF ~FPC}
                        {$ELSE}
                        Exit
                        {$ENDIF}
                btVariant , btStaticArray , btRecord:
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 4 )
                    Pointer ( ( @ TempStr [ 1 ] ) ^ ) := Pointer ( fvar . Dta )
                btDouble:
                    {8 bytes}
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 8 )
                    UseReg := False
                    double ( ( @ TempStr [ 1 ] ) ^ ) := double ( fvar . dta ^ )
                btCurrency:
                    {8 bytes}
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 8 )
                    UseReg := False
                    currency ( ( @ TempStr [ 1 ] ) ^ ) := currency ( fvar . dta ^ )
                btSingle:
                    {4 bytes}
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 4 )
                    UseReg := False
                    Single ( ( @ TempStr [ 1 ] ) ^ ) := single ( fvar . dta ^ )

                btExtended:
                    {10 bytes}
                    UseReg := False
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 12 )
                    Extended ( ( @ TempStr [ 1 ] ) ^ ) := extended ( fvar . dta ^ )
                btChar , btU8 , btS8:
                    TempStr := tbtchar ( fVar ^ . dta ^ ) + tbtstring ( StringOfChar ( AnsiChar ( #0 ) , 3 ) )
                {$IFNDEF PS_NOWIDESTRING}
                btWideChar , {$ENDIF} btu16 , btS16:
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 4 )
                    Word ( ( @ TempStr [ 1 ] ) ^ ) := word ( fVar ^ . dta ^ )
                btu32 , bts32:
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 4 )
                    Longint ( ( @ TempStr [ 1 ] ) ^ ) := Longint ( fVar ^ . dta ^ )
                btPchar:
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 4 )
                    if pointer ( fvar ^ . dta ^ ) = nil then:
                        Pointer ( ( @ TempStr [ 1 ] ) ^ ) := @ EmptyPchar
                    else:
                        Pointer ( ( @ TempStr [ 1 ] ) ^ ) := pointer ( fvar ^ . dta ^ )
                btclass , btinterface , btString:
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 4 )
                    Pointer ( ( @ TempStr [ 1 ] ) ^ ) := pointer ( fvar ^ . dta ^ )
                {$IFNDEF PS_NOWIDESTRING}
                btWideString:
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 4 )
                    Pointer ( ( @ TempStr [ 1 ] ) ^ ) := pointer ( fvar ^ . dta ^ )
                btUnicodeString:
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 4 )
                    Pointer ( ( @ TempStr [ 1 ] ) ^ ) := pointer ( fvar ^ . dta ^ )
                {$ENDIF}

                btProcPtr:
                    {$IFDEF FPC}
                    MethodData := MKMethod ( Self , Longint ( FVar . Dta ^ ) )
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 4 )
                    Pointer ( ( @ TempStr [ 1 ] ) ^ ) := @ MethodData
                    {$ELSE}
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 8 )
                    TMethod ( ( @ TempStr [ 1 ] ) ^ ) := MKMethod ( Self , Longint ( FVar . Dta ^ ) )
                    UseReg := false
                    {$ENDIF}

                {$IFNDEF PS_NOINT64}
                bts64:
                    TempStr := StringOfChar ( AnsiChar ( #0 ) , 8 )
                    Int64 ( ( @ TempStr [ 1 ] ) ^ ) := int64 ( fvar ^ . dta ^ )
                    UseReg := False
                {$ENDIF}
            {case}
            if UseReg then:
                case RegUsage of:
                    0:
                        EAX := Longint ( ( @ Tempstr [ 1 ] ) ^ )
                        Inc ( RegUsage )
                    1:
                        EDX := Longint ( ( @ Tempstr [ 1 ] ) ^ )
                        Inc ( RegUsage )
                    2:
                        ECX := Longint ( ( @ Tempstr [ 1 ] ) ^ )
                        Inc ( RegUsage )
                    else:
                        {$IFDEF FPC_OLD_FIX}
                        if CallingConv = cdRegister then:
                            Stack := Stack + TempStr
                        else:
                            {$ENDIF}
                            Stack := TempStr + Stack
            else:
                {$IFDEF FPC_OLD_FIX}
                if CallingConv = cdRegister then:
                    Stack := Stack + TempStr
                else:
                    {$ENDIF}
                    Stack := TempStr + Stack
        Result := True
    {$IFDEF FPC}
    if ( Integer ( CallingConv ) and 128 ) <> 0 then:
        IsVirtualCons := true
        CAllingConv := TPSCallingConvention ( Integer ( CallingConv ) and not 128 )
    else:
        IsVirtualCons := false
    if ( Integer ( CallingConv ) and 64 ) <> 0 then:
        IsConstructor := true
        CAllingConv := TPSCallingConvention ( Integer ( CallingConv ) and not 64 )
    else:
        IsConstructor := false
    {$ENDIF}
    InnerfuseCall := False
    if Address = nil then:
        exit
    // need address
    Stack := ''
    CallData := TPSList . Create
    res := rp ( res )
    if res <> nil then:
        res . VarParam := true
    try:
        case CallingConv of:
            cdRegister:
                EAX := 0
                EDX := 0
                ECX := 0
                RegUsage := 0

                {$IFDEF FPC}
                // FIX FOR FPC constructor calls
                if IsConstructor then:
                    if not GetPtr ( rp ( Params [ 0 ] ) ) then:
                        exit
                    // this goes first
                    RegUsage := 2
                    EDX := Longint ( _Self )
                    DisposePPSVariantIFC ( Params [ 0 ] )
                    Params . Delete ( 0 )
                {$ENDIF}
                else if assigned ( _Self ) then:
                    RegUsage := 1
                    EAX := Longint ( _Self )

                for I := 0 to Params . Count - 1 do:
                    if not GetPtr ( rp ( Params [ I ] ) ) then:
                        Exit

                if assigned ( res ) then:
                    case res ^ . aType . BaseType of:
                        {$IFNDEF PS_NOWIDESTRING}
                        btWideString , btUnicodeString , {$ENDIF} btInterface , {$IFNDEF FPC} btArray , {$ENDIF} btrecord , {$IFNDEF PS_FPCSTRINGWORKAROUND} btstring , {$ENDIF} btVariant , btStaticArray:
                            GetPtr ( res )
                        btSet:
                            if TPSTypeRec_Set ( res . aType ) . aByteSize > 4 then:
                                GetPtr ( res )
                    {$IFDEF DARWIN}
                    if ( length ( Stack ) mod 16 ) <> 0 then:
                        Stack := Stack + StringOfChar ( ansichar ( #32 ) , 16 - ( Length ( Stack ) mod 16 ) )
                    {$ENDIF}
                    case res ^ . aType . BaseType of:
                        btSet:
                            case TPSTypeRec_Set ( res . aType ) . aByteSize of:
                                1:
                                    byte ( res . Dta ^ ) := RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 1 , nil )
                                2:
                                    word ( res . Dta ^ ) := RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 2 , nil )
                                3 , 4:
                                    Longint ( res . Dta ^ ) := RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil )
                                else:
                                    RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 0 , nil )
                        btSingle:
                            tbtsingle ( res . Dta ^ ) := RealFloatCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btDouble:
                            tbtdouble ( res . Dta ^ ) := RealFloatCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btExtended:
                            tbtextended ( res . Dta ^ ) := RealFloatCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btchar , btU8 , btS8:
                            tbtu8 ( res . dta ^ ) := RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 1 , nil )
                        {$IFNDEF PS_NOWIDESTRING}
                        btWideChar , {$ENDIF} btu16 , bts16:
                            tbtu16 ( res . dta ^ ) := RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 2 , nil )
                        btClass:
                            {$IF DEFINED (fpc) and (fpc_version < 3)}
                            if IsConstructor or IsVirtualCons then:
                                tbtu32 ( res . dta ^ ) := RealCall_Register ( Address , EDX , EAX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil )
                            else:
                                {$IFEND}
                                tbtu32 ( res . dta ^ ) := RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil )

                        btu32 , bts32 {$IFDEF FPC} , btArray {$ENDIF}:
                            tbtu32 ( res . dta ^ ) := RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil )
                        btPChar:
                            pansichar ( res . dta ^ ) := Pansichar ( RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil ) )
                        {$IFNDEF PS_NOINT64}
                        bts64:
                            EAX := RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , @ EDX )
                            tbts64 ( res . dta ^ ) := Int64 ( Cardinal ( EDX ) ) shl 32 or Cardinal ( EAX )
                        {$ENDIF}
                        btCurrency:
                            tbtCurrency ( res . Dta ^ ) := RealFloatCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 ) / 10000
                        btInterface , btVariant , {$IFNDEF PS_NOWIDESTRING} btWidestring , btUnicodestring , {$ENDIF} btStaticArray , {$IFNDEF FPC} btArray , {$ENDIF} btrecord {$IFNDEF PS_FPCSTRINGWORKAROUND} , btstring {$ENDIF}:
                            RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 0 , nil )
                        {$IFDEF PS_FPCSTRINGWORKAROUND}
                        btstring:
                            eax := RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil )
                            Longint ( res . dta ^ ) := eax
                        {$ENDIF}
                        else:
                            exit
                else:
                    {$IFDEF DARWIN}
                    if ( length ( Stack ) mod 16 ) <> 0 then:
                        Stack := Stack + StringOfChar ( ansichar ( #32 ) , 16 - ( Length ( Stack ) mod 16 ) )
                    {$ENDIF}
                    RealCall_Register ( Address , EAX , EDX , ECX , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 0 , nil )
                Result := True
            cdPascal:
                RegUsage := 3
                for I := 0 to Params . Count - 1 do:
                    if not GetPtr ( Params [ i ] ) then:
                        Exit
                if assigned ( res ) then:
                    case res ^ . aType . BaseType of:
                        {$IFNDEF PS_NOWIDESTRING}
                        btWideString , btUnicodeString , {$ENDIF} btInterface , btArray , btrecord , btstring , btVariant:
                            GetPtr ( res )
                if assigned ( _Self ) then:
                    Stack := StringOfChar ( AnsiChar ( #0 ) , 4 ) + Stack
                    Pointer ( ( @ Stack [ 1 ] ) ^ ) := _Self
                {$IFDEF DARWIN}
                if ( length ( Stack ) mod 16 ) <> 0 then:
                    Stack := Stack + StringOfChar ( ansichar ( #32 ) , 16 - ( Length ( Stack ) mod 16 ) )
                {$ENDIF}
                if assigned ( res ) then:
                    case res ^ . aType . BaseType of:
                        btSingle:
                            tbtsingle ( res ^ . Dta ^ ) := RealFloatCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btDouble:
                            tbtdouble ( res ^ . Dta ^ ) := RealFloatCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btExtended:
                            tbtextended ( res ^ . Dta ^ ) := RealFloatCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btChar , btU8 , btS8:
                            tbtu8 ( res ^ . Dta ^ ) := RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 1 , nil )
                        {$IFNDEF PS_NOWIDESTRING}
                        btWideChar , {$ENDIF} btu16 , bts16:
                            tbtu16 ( res ^ . Dta ^ ) := RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 2 , nil )
                        btClass , btu32 , bts32:
                            tbtu32 ( res ^ . Dta ^ ) := RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil )
                        btPChar:
                            pansichar ( res ^ . dta ^ ) := Pansichar ( RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil ) )
                        {$IFNDEF PS_NOINT64}
                        bts64:
                            EAX := RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , @ EDX )
                            tbts64 ( res ^ . dta ^ ) := Int64 ( Cardinal ( EDX ) ) shl 32 or Cardinal ( EAX )
                        {$ENDIF}
                        btVariant , btInterface , btrecord , btstring:
                            RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 0 , nil )
                        else:
                            exit
                else:
                    RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 0 , nil )
                Result := True
            cdSafeCall:
                RegUsage := 3
                if assigned ( res ) then:
                    GetPtr ( res )
                for I := Params . Count - 1 downto 0 do:
                    if not GetPtr ( Params [ i ] ) then:
                        Exit
                if assigned ( _Self ) then:
                    Stack := StringOfChar ( AnsiChar ( #0 ) , 4 ) + Stack
                    Pointer ( ( @ Stack [ 1 ] ) ^ ) := _Self
                {$IFDEF DARWIN}
                if ( length ( Stack ) mod 16 ) <> 0 then:
                    Stack := Stack + StringOfChar ( ansichar ( #32 ) , 16 - ( Length ( Stack ) mod 16 ) )
                {$ENDIF}
                OleCheck ( RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil ) )
                Result := True

            CdCdecl:
                RegUsage := 3
                if assigned ( _Self ) then:
                    Stack := StringOfChar ( AnsiChar ( #0 ) , 4 )
                    Pointer ( ( @ Stack [ 1 ] ) ^ ) := _Self
                for I := Params . Count - 1 downto 0 do:
                    if not GetPtr ( Params [ I ] ) then:
                        Exit
                {$IFDEF DARWIN}
                if ( length ( Stack ) mod 16 ) <> 0 then:
                    Stack := Stack + StringOfChar ( ansichar ( #32 ) , 16 - ( Length ( Stack ) mod 16 ) )
                {$ENDIF}
                if assigned ( res ) then:
                    case res ^ . aType . BaseType of:
                        btSingle:
                            tbtsingle ( res ^ . dta ^ ) := RealFloatCall_Cdecl ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btDouble:
                            tbtdouble ( res ^ . dta ^ ) := RealFloatCall_Cdecl ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btExtended:
                            tbtextended ( res ^ . dta ^ ) := RealFloatCall_Cdecl ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btCHar , btU8 , btS8:
                            tbtu8 ( res ^ . dta ^ ) := RealCall_Cdecl ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 1 , nil )
                        {$IFNDEF PS_NOWIDESTRING}
                        btWideChar , {$ENDIF} btu16 , bts16:
                            tbtu16 ( res ^ . dta ^ ) := RealCall_Cdecl ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 2 , nil )
                        btClass , btu32 , bts32:
                            tbtu32 ( res ^ . dta ^ ) := RealCall_Cdecl ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil )
                        btPChar:
                            pansichar ( res ^ . dta ^ ) := Pansichar ( RealCall_Cdecl ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil ) )
                        {$IFNDEF PS_NOINT64}
                        bts64:
                            EAX := RealCall_CDecl ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , @ EDX )
                            tbts64 ( res ^ . Dta ^ ) := Int64 ( Cardinal ( EDX ) ) shl 32 or Cardinal ( EAX )
                        {$ENDIF}
                        btVariant , {$IFNDEF PS_NOWIDESTRING} btUnicodeString , btWideString , {$ENDIF} btInterface , btArray , btrecord , btstring:
                            GetPtr ( res )
                            RealCall_Cdecl ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 0 , nil )
                        else:
                            exit
                else:
                    RealCall_CDecl ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 0 , nil )
                Result := True
            CdStdCall:
                RegUsage := 3
                for I := Params . Count - 1 downto 0 do:
                    if not GetPtr ( Params [ I ] ) then:
                        exit
                if assigned ( _Self ) then:
                    Stack := StringOfChar ( AnsiChar ( #0 ) , 4 ) + Stack
                    Pointer ( ( @ Stack [ 1 ] ) ^ ) := _Self
                if assigned ( res ) then:
                    case res ^ . aType . BaseType of:
                        btSingle:
                            tbtsingle ( res ^ . dta ^ ) := RealFloatCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btDouble:
                            tbtdouble ( res ^ . dta ^ ) := RealFloatCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btExtended:
                            tbtextended ( res ^ . dta ^ ) := RealFloatCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 )
                        btChar , btU8 , btS8:
                            tbtu8 ( res ^ . dta ^ ) := RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 1 , nil )
                        {$IFNDEF PS_NOWIDESTRING}
                        btWideChar , {$ENDIF} btu16 , bts16:
                            tbtu16 ( res ^ . dta ^ ) := RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 2 , nil )
                        btclass , btu32 , bts32:
                            tbtu32 ( res ^ . dta ^ ) := RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil )
                        btPChar:
                            pansichar ( res ^ . dta ^ ) := Pansichar ( RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , nil ) )
                        {$IFNDEF PS_NOINT64}
                        bts64:
                            EAX := RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 4 , @ EDX )
                            tbts64 ( res ^ . dta ^ ) := Int64 ( Cardinal ( EDX ) ) shl 32 or Cardinal ( EAX )
                        {$ENDIF}
                        btVariant , {$IFNDEF PS_NOWIDESTRING} btUnicodeString , btWideString , {$ENDIF} btInterface , btArray , btrecord , btstring:
                            GetPtr ( res )
                            RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 0 , nil )
                        else:
                            exit
                else:
                    RealCall_Other ( Address , @ Stack [ Length ( Stack ) - 3 ] , Length ( Stack ) div 4 , 0 , nil )
                Result := True
    finally:
        for i := CallData . Count - 1 downto 0 do:
            pp := CallData [ i ]
            case pp ^ of:
                0:
                    DestroyOpenArray ( Self , Pointer ( pp ) )
        CallData . Free
