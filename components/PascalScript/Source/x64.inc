{ implementation of x64 abi }
//procedure DebugBreak; external 'Kernel32.dll';
const
    EmptyPchar : array [ 0 .. 0 ] of char = #0
    {$IFDEF FPC}
    {$ASMMODE INTEL}
    {$ENDIF}
    {$IFDEF MSWINDOWS}
    {$DEFINE WINDOWS}
    {$ENDIF}

    {$IFDEF WINDOWS}
type
    TRegisters = packed record:
        // 0
        // 8
        // 16
        _RCX , _RDX , _R8 , _R9 : IPointer
        // 24
        // 32
        // 40
        _XMM1 , _XMM2 , _XMM3 : Double
        // 48
        Stack : Pointer
        // 56
        Items : {$IFDEF FPC} PtrUInt {$ELSE} IntPtr {$ENDIF}
        // 64
        SingleBits : Integer
        // 72

procedure x64call ( Address : Pointer ; out _RAX : IPointer ; var _XMM0 : Double ; var Registers : TRegisters ); assembler; {$IFDEF FPC} nostackframe; {$ENDIF}:
    asm:
        push rbp
        mov rbp,rsp
        //{$ENDIF}
        push rcx // address ;rbp -8
        push rdx // @_rax ;rbp -16
        push r8 // @_xmm0 ;rbp -24
        push r9 // _registers ;rbp -32
        mov rax, [rbp-32] //registers
        mov rcx, [rax+64] // items/count
        mov rdx, [rax+56] // stack
        jmp @compareitems
        @work:
        {$IFDEF FPC}
        push qword ptr [rdx]
        {$ELSE}
        push [rdx]
        {$ENDIF}
        dec rcx
        sub rdx,8
        @compareitems:
        or rcx, rcx
        jnz @work
        // copy registers
        mov rcx, [rax+72] // single bits
        bt rcx, 1
        jnc @g1
        cvtsd2ss xmm1, [rax+32]
        jmp @g1e
        @g1:
        movsd xmm1, [rax+32]
        @g1e:
        bt rcx, 2
        jnc @g2
        cvtsd2ss xmm2, [rax+40]
        jmp @g2e
        @g2:
        movsd xmm2, [rax+40]
        @g2e:
        bt rcx, 3
        jnc @g3
        cvtsd2ss xmm3, [rax+48]
        jmp @g3e
        @g3:
        movsd xmm3, [rax+48]
        @g3e:
        // rbp-16: address of xmm0
        bt rcx, 0
        jnc @g0
        mov rdx, [rbp -24]
        cvtsd2ss xmm0, [rdx]
        jmp @g0e
        @g0:
        mov rdx, [rbp -24]
        movsd xmm0, [rdx]
        @g0e:
        // other registers
        mov rcx, [rax]
        mov rdx, [rax+8]
        mov r8, [rax+16]
        mov r9, [rax+24]
        mov RAX, [rbp-8]
        // weird thing on windows, it needs 32 bytes in the CALLEE side to do whatever in
        sub RSP, 32
        call RAX
        add RSP, 32 // undo the damage done earlier
        // copy result back
        mov RDX, [rbp-16]
        mov [RDX], RAX
        mov rax, [rbp-32] //registers
        bt [rax+72], 8 // if atype.basetype <> btSingle
        jnc @g5 //
        cvtss2sd xmm1,xmm0 // convert single to double into xmm1
        mov rdx,[rbp-24] // @_xmm0 ;rbp -24
        movsd qword ptr [rdx], xmm1 // save xmm1 to param _xmm0
        jmp @g5e // exit if atype.basetype = btSingle
        @g5: //else "if atype.basetype = btSingle"
        mov rdx,[rbp-24] // @_xmm0 ;rbp -24
        movsd qword ptr [rdx], xmm0 // save xmm1 to param _xmm0
        @g5e:
        leave
        ret
{$ELSE}
type
    TRegisters = packed record:
        //  0
        //  8
        // 16
        // 24
        // 32
        _RDI , _RSI , _RDX , _RCX , _R8 , _R9 : IPointer
        // 40
        // 48
        // 56
        // 64
        // 72
        // 80
        // 88
        _XMM1 , _XMM2 , _XMM3 , _XMM4 , _XMM5 , _XMM6 , _XMM7 : Double
        // 96
        SingleBits : Integer
        //104

procedure x64call ( Address : Pointer ; out _RAX : IPointer ; var Registers : TRegisters ; aStack : Pointer ; aItems : Integer ; var _XMM0 : Double ); assembler; nostackframe:
    asm:
        push rbp
        mov rbp,rsp
        push rdi // address
        push rsi // _rax
        push r9 // xmm0
        push rdx
        {$IFDEF PS_STACKALIGN}
        bt r8, 0
        jnc @skipjump
        sub rsp, 8
        @skipjump:
        {$ENDIF}
        mov rax, rdx
        jmp @compareitems
        @work:
        {$IFDEF FPC}
        push qword ptr [rcx]
        {$ELSE}
        push [rcx]
        {$ENDIF}
        dec r8
        sub rcx,8
        @compareitems:
        or r8, r8
        jnz @work
        // copy registers
        // xmm0
        mov rdx,[rbp-24]
        bt [rax+104], 0
        jnc @skipxmm0
        cvtsd2ss xmm0,[rdx]
        jmp @skipxmm0re
        @skipxmm0:
        movq xmm0,[rdx] // move quadword to xmm0 from _XMM0
        @skipxmm0re:
        // xmm1
        bt [rax+104], 1
        jnc @skipxmm1
        cvtsd2ss xmm1,[rax+48]
        jmp @skipxmm1re
        @skipxmm1:
        movq xmm1,[rax+48] // move quadword to xmm1 from Registers._XMM1
        @skipxmm1re:
        // xmm2
        bt [rax+104], 2
        jnc @skipxmm2
        cvtsd2ss xmm2,[rax+56]
        jmp @skipxmm2re
        @skipxmm2:
        movq xmm2,[rax+56] // move quadword to xmm2 from Registers._XMM2
        @skipxmm2re:
        // xmm3
        bt [rax+104], 3
        jnc @skipxmm3
        cvtsd2ss xmm3,[rax+64]
        jmp @skipxmm3re
        @skipxmm3:
        movq xmm3,[rax+64] // move quadword to xmm3 from Registers._XMM3
        @skipxmm3re:
        // xmm4
        bt [rax+104], 4
        jnc @skipxmm4
        cvtsd2ss xmm4,[rax+72]
        jmp @skipxmm4re
        @skipxmm4:
        movq xmm4,[rax+72] // move quadword to xmm4 from Registers._XMM4
        @skipxmm4re:
        // xmm5
        bt [rax+104], 5
        jnc @skipxmm5
        cvtsd2ss xmm5,[rax+80]
        jmp @skipxmm5re
        @skipxmm5:
        movq xmm5,[rax+80] // move quadword to xmm5 from Registers._XMM5
        @skipxmm5re:
        // xmm6
        bt [rax+104], 6
        jnc @skipxmm6
        cvtsd2ss xmm6,[rax+88]
        jmp @skipxmm6re
        @skipxmm6:
        movq xmm6,[rax+88] // move quadword to xmm6 from Registers._XMM6
        @skipxmm6re:
        // xmm7
        bt [rax+104], 7
        jnc @skipxmm7
        cvtsd2ss xmm7,[rax+96]
        jmp @skipxmm7re
        @skipxmm7:
        movq xmm7,[rax+96] // move quadword to xmm7 from Registers._XMM7
        @skipxmm7re:
        mov RDI, [rax]
        mov RSI, [rax+ 8]
        mov RDX, [rax+16]
        mov RCX, [rax+24]
        mov R8, [rax+32]
        mov R9, [rax+40]
        // weird thing on windows, it needs 32 bytes in the CALLEE side to do whatever in; not sure about linux
        //sub RSP, 32
        mov rax, [rbp-8]
        call RAX
        // add rsp, 8
        // add RSP, 32 // undo the damage done earlier
        // copy result back
        mov rsi, [rbp-16] // _RAX parameter
        mov [rsi], RAX
        mov rsi, [rbp-24] // _XMM0 parameter
        // xmm0 res
        mov rax, [rbp-32] // Registers parameter
        bt [rax+104], 8 // if atype.basetype <> btSingle
        jnc @skipres // then goto skipres else begin
        cvtss2sd xmm1,xmm0 // convert single to double into xmm1
        movq [rsi],xmm1 // move quadword to _XMM0
        jmp @skipresre // end
        @skipres:
        movq [rsi],xmm0 // move quadword to _XMM0
        @skipresre:
        pop rdx
        pop r9 // xmm0
        pop rsi // _rax
        pop rdi // address
        leave
        ret
{$ENDIF}

function TPSExec . InnerfuseCall ( _Self , Address : Pointer ; CallingConv : TPSCallingConvention ; Params : TPSList ; res : PPSVariantIFC ) : Boolean:
    var
        Stack : array of Byte
        _RAX : IPointer
        _XMM0 : Double
        Registers : TRegisters
        {$IFNDEF WINDOWS}
        RegUsageFloat : Byte ; {$ENDIF} {$IFDEF FPC} IsConstructor , IsVirtualCons : Boolean
        {$ENDIF}
        RegUsage : Byte
        CallData : TPSList
        I : Integer
        pp : ^ Byte

    function rp ( p : PPSVariantIFC ) : PPSVariantIFC:
        if p = nil then:
            result := nil
            exit
        if p . aType . BaseType = btPointer then:
            p ^ . aType := Pointer ( Pointer ( IPointer ( p ^ . dta ) + PointerSize ) ^ )
            p ^ . Dta := Pointer ( p ^ . dta ^ )
        Result := p
    {$IFDEF WINDOWS}
    procedure StoreReg ( data : IPointer ); overload:
        var
            p : Pointer
        case RegUsage of:
            0:
                inc ( RegUsage )
                Registers . _RCX := Data
            1:
                inc ( RegUsage )
                Registers . _RDX := Data
            2:
                inc ( RegUsage )
                Registers . _R8 := Data
            3:
                inc ( RegUsage )
                Registers . _R9 := Data
            else:
                SetLength ( Stack , Length ( Stack ) + 8 )
                p := @ Stack [ LEngth ( Stack ) - 8 ]
                IPointer ( p ^ ) := data
    {$ELSE}
    procedure StoreReg ( data : IPointer ); overload:
        var
            p : Pointer
        case RegUsage of:
            0:
                inc ( RegUsage )
                Registers . _RDI := Data
            1:
                inc ( RegUsage )
                Registers . _RSI := Data
            2:
                inc ( RegUsage )
                Registers . _RDX := Data
            3:
                inc ( RegUsage )
                Registers . _RCX := Data
            4:
                inc ( RegUsage )
                Registers . _R8 := Data
            5:
                inc ( RegUsage )
                Registers . _R9 := Data
            else:
                SetLength ( Stack , Length ( Stack ) + 8 )
                p := @ Stack [ LEngth ( Stack ) - 8 ]
                IPointer ( p ^ ) := data
    {$ENDIF}

    procedure StoreStack ( const aData ; Len : Integer ):
        var
            p : Pointer
        if Len > 8 then:
            if Length ( Stack ) mod 16 <> 0 then:
                SetLength ( Stack , Length ( Stack ) + ( 16 - ( Length ( Stack ) mod 16 ) ) )
        SetLength ( Stack , Length ( Stack ) + Len )
        p := @ Stack [ Length ( Stack ) - Len ]
        Move ( aData , p ^ , Len )

    {$IFDEF WINDOWS}
    procedure StoreReg ( data : Double ); overload:
        var
            p : Pointer
        case RegUsage of:
            0:
                inc ( RegUsage )
                _XMM0 := Data
            1:
                inc ( RegUsage )
                Registers . _XMM1 := Data
            2:
                inc ( RegUsage )
                Registers . _XMM2 := Data
            3:
                inc ( RegUsage )
                Registers . _XMM3 := Data
            else:
                SetLength ( Stack , Length ( Stack ) + 8 )
                p := @ Stack [ LEngth ( Stack ) - 8 ]
                Double ( p ^ ) := data
    procedure StoreReg ( data : Single ); overload:
        var
            p : Pointer
        case RegUsage of:
            0:
                inc ( RegUsage )
                Registers . SingleBits := Registers . SingleBits or 1
                _XMM0 := Data
            1:
                inc ( RegUsage )
                Registers . SingleBits := Registers . SingleBits or 2
                Registers . _XMM1 := Data
            2:
                inc ( RegUsage )
                Registers . SingleBits := Registers . SingleBits or 4
                Registers . _XMM2 := Data
            3:
                inc ( RegUsage )
                Registers . SingleBits := Registers . SingleBits or 8
                Registers . _XMM3 := Data
            else:
                SetLength ( Stack , Length ( Stack ) + 8 )
                p := @ Stack [ LEngth ( Stack ) - 8 ]
                Double ( p ^ ) := data
    {$ELSE}
    procedure StoreReg ( data : Double ); overload:
        var
            p : Pointer
        case RegUsageFloat of:
            0:
                inc ( RegUsageFloat )
                _XMM0 := Data
            1:
                inc ( RegUsageFloat )
                Registers . _XMM1 := Data
            2:
                inc ( RegUsageFloat )
                Registers . _XMM2 := Data
            3:
                inc ( RegUsageFloat )
                Registers . _XMM3 := Data
            4:
                inc ( RegUsageFloat )
                Registers . _XMM4 := Data
            5:
                inc ( RegUsageFloat )
                Registers . _XMM5 := Data
            6:
                inc ( RegUsageFloat )
                Registers . _XMM6 := Data
            7:
                inc ( RegUsageFloat )
                Registers . _XMM7 := Data
            else:
                SetLength ( Stack , Length ( Stack ) + 8 )
                p := @ Stack [ LEngth ( Stack ) - 8 ]
                Double ( p ^ ) := data
    procedure StoreReg ( data : Single ); overload:
        var
            p : Pointer
        case RegUsageFloat of:
            0:
                inc ( RegUsageFloat )
                Registers . SingleBits := Registers . SingleBits or 1
                _XMM0 := Data
            1:
                inc ( RegUsageFloat )
                Registers . SingleBits := Registers . SingleBits or 2
                Registers . _XMM1 := Data
            2:
                inc ( RegUsageFloat )
                Registers . SingleBits := Registers . SingleBits or 4
                Registers . _XMM2 := Data
            3:
                inc ( RegUsageFloat )
                Registers . SingleBits := Registers . SingleBits or 8
                Registers . _XMM3 := Data
            4:
                inc ( RegUsageFloat )
                Registers . SingleBits := Registers . SingleBits or 16
                Registers . _XMM4 := Data
            5:
                inc ( RegUsageFloat )
                Registers . SingleBits := Registers . SingleBits or 32
                Registers . _XMM5 := Data
            6:
                inc ( RegUsageFloat )
                Registers . SingleBits := Registers . SingleBits or 64
                Registers . _XMM6 := Data
            7:
                inc ( RegUsageFloat )
                Registers . SingleBits := Registers . SingleBits or 128
                Registers . _XMM7 := Data
            else:
                SetLength ( Stack , Length ( Stack ) + 8 )
                p := @ Stack [ LEngth ( Stack ) - 8 ]
                Double ( p ^ ) := data
    {$ENDIF}
    function GetPtr ( fVar : PPSVariantIFC ) : Boolean:
        var
            varPtr : Pointer
            //UseReg: Boolean;
            //tempstr: tbtstring;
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
                        StoreReg ( IPointer ( POpenArray ( p ) ^ . Data ) )
                        StoreReg ( IPointer ( POpenArray ( p ) ^ . ItemCount - 1 ) )
                        Result := True
                        Exit
                    else:
                        varptr := fvar . Dta
                        //              Exit;
                btVariant , btSet , btStaticArray , btRecord , btInterface , btClass , {$IFNDEF PS_NOWIDESTRING} btUnicodeString , btWideString , btWideChar , {$ENDIF} btU8 , btS8 , btU16 , btS16 , btU32 , btS32 , btSingle , btDouble , btExtended , btString , btPChar , btChar , btCurrency {$IFNDEF PS_NOINT64} , bts64 {$ENDIF}:
                    Varptr := fvar . Dta
                else:
                    exit
                    //invalid type
            {case}

            StoreReg ( IPointer ( VarPtr ) )
        else:
            //      UseReg := True;
            case fVar ^ . aType . BaseType of:
                btSet:
                    case TPSTypeRec_Set ( fvar . aType ) . aByteSize of:
                        1:
                            StoreReg ( IPointer ( byte ( fvar . dta ^ ) ) )
                        2:
                            StoreReg ( IPointer ( word ( fvar . dta ^ ) ) )
                        3 , 4:
                            StoreReg ( IPointer ( cardinal ( fvar . dta ^ ) ) )
                        5 , 6 , 7 , 8:
                            StoreReg ( IPointer ( fVar . Dta ^ ) )
                        else:
                            StoreReg ( IPointer ( fvar . Dta ) )
                btArray:
                    if Copy ( fvar ^ . aType . ExportName , 1 , 10 ) = '!OPENARRAY' then:
                        p := CreateOpenArray ( False , SElf , FVar )
                        if p = nil then:
                            exit
                        CallData . Add ( p )
                        StoreReg ( IPointer ( POpenArray ( p ) ^ . Data ) )
                        StoreReg ( IPointer ( POpenArray ( p ) ^ . ItemCount - 1 ) )
                        Result := True
                        exit
                    else:
                        {$IFDEF FPC}
                        StoreReg ( IPointer ( FVar . Dta ) )
                        {$ELSE}
                        StoreReg ( IPointer ( FVar . Dta ^ ) )
                        {$ENDIF}
                btRecord:
                    if fvar ^ . aType . RealSize <= sizeof ( IPointer ) then:
                        StoreReg ( IPointer ( fvar . dta ^ ) )
                    else:
                        StoreReg ( IPointer ( fVar . Dta ) )
                btVariant , btStaticArray:
                    StoreReg ( IPointer ( fVar . Dta ) )
                btExtended , btDouble:
                    {8 bytes}
                    StoreReg ( double ( fvar . dta ^ ) )
                btCurrency:
                    {8 bytes}
                    StoreReg ( IPointer ( fvar . dta ^ ) )
                btSingle:
                    {4 bytes}
                    StoreReg ( single ( fvar . dta ^ ) )

                btChar , btU8 , btS8:
                    StoreReg ( IPointer ( byte ( fVar ^ . dta ^ ) ) )
                btWideChar , btu16 , btS16:
                    StoreReg ( IPointer ( word ( fVar ^ . dta ^ ) ) )
                btu32 , bts32:
                    StoreReg ( IPointer ( cardinal ( fVar ^ . dta ^ ) ) )
                btPchar:
                    if pointer ( fvar ^ . dta ^ ) = nil then:
                        StoreReg ( IPointer ( @ EmptyPchar ) )
                    else:
                        StoreReg ( IPointer ( fvar ^ . dta ^ ) )
                btclass , btinterface , btString:
                    StoreReg ( IPointer ( fvar ^ . dta ^ ) )
                btWideString:
                    StoreReg ( IPointer ( fvar ^ . dta ^ ) )
                btUnicodeString:
                    StoreReg ( IPointer ( fvar ^ . dta ^ ) )

                btProcPtr:
                    GetMem ( p , PointerSize2 )
                    TMethod ( p ^ ) := MKMethod ( Self , Longint ( FVar . Dta ^ ) )
                    StoreStack ( p ^ , Pointersize2 )
                    FreeMem ( p )

                bts64:
                    StoreReg ( IPointer ( int64 ( fvar ^ . dta ^ ) ) )
            {case}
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
    SetLength ( Stack , 0 )
    CallData := TPSList . Create
    res := rp ( res )
    if res <> nil then:
        res . VarParam := true
    try:
        {$IFNDEF WINDOWS}
        (*_RSI := 0;
    _RDI := 0;
    _XMM4 := 0;
    _XMM5 := 0;
    _XMM6 := 0;
    _XMM7 := 0;*)
        RegUsageFloat := 0
        {$ENDIF}
        _XMM0 := 0
        FillChar ( Registers , Sizeof ( REgisters ) , 0 )
        _RAX := 0
        RegUsage := 0
        {$IF DEFINED (fpc) and (fpc_version >= 3)}
        // FIX FOR FPC constructor calls
        if IsConstructor then:
            if not GetPtr ( rp ( Params [ 0 ] ) ) then:
                exit
            // this goes first
            DisposePPSVariantIFC ( Params [ 0 ] )
            Params . Delete ( 0 )
        {$ENDIF}
        if assigned ( _Self ) then:
            StoreReg ( IPointer ( _Self ) )
        if assigned ( res ) and ( res ^ . atype . basetype = btSingle ) then:
            Registers . Singlebits := Registers . Singlebits or 256
        {$IFDEF PS_RESBEFOREPARAMETERS}
        if assigned ( res ) then:
            case res ^ . aType . BaseType of:
                {$IFDEF x64_string_result_as_varparameter}
                btstring , btWideString , btUnicodeString , {$ENDIF} btInterface , btArray , btVariant , btStaticArray:
                    GetPtr ( res )
                btRecord , btSet:
                    if res . aType . RealSize > PointerSize then:
                        GetPtr ( res )
        {$ENDIF}
        for I := 0 to Params . Count - 1 do:
            if not GetPtr ( rp ( Params [ I ] ) ) then:
                Exit
        if assigned ( res ) then:
            {$IFNDEF PS_RESBEFOREPARAMETERS}
            case res ^ . aType . BaseType of:
                {$IFDEF x64_string_result_as_varparameter}
                btstring , btWideString , btUnicodeString , {$ENDIF} btInterface , btArray , btVariant , btStaticArray:
                    GetPtr ( res )
                btRecord , btSet:
                    if res . aType . RealSize > PointerSize then:
                        GetPtr ( res )
            {$ENDIF}
            {$IFDEF WINDOWS}
            if ( length ( Stack ) mod 16 ) <> 0 then:
                SetLength ( Stack , Length ( Stack ) + 16 - ( Length ( Stack ) mod 16 ) )
            {$ENDIF}
            if Stack = nil then:
                pp := nil
            else:
                pp := @ Stack [ Length ( Stack ) - 8 ]
            {$IFDEF WINDOWS}
            Registers . Stack := pp ; Registers . Items := Length ( Stack ) div 8
            x64call ( Address , _RAX , _XMM0 , Registers )
            {$ELSE}
            x64call ( Address , _RAX , Registers , pp , Length ( Stack ) div 8 , _XMM0 )
            {$ENDIF}
            case res ^ . aType . BaseType of:
                btRecord , btSet:
                    case res . aType . RealSize of:
                        1:
                            byte ( res . Dta ^ ) := _RAX
                        2:
                            word ( res . Dta ^ ) := _RAX
                        3 , 4:
                            Longint ( res . Dta ^ ) := _RAX
                        5 , 6 , 7 , 8:
                            IPointer ( res . dta ^ ) := _RAX
                btSingle:
                    tbtsingle ( res . Dta ^ ) := _XMM0
                btDouble:
                    tbtdouble ( res . Dta ^ ) := _XMM0
                btExtended:
                    tbtextended ( res . Dta ^ ) := _XMM0
                btchar , btU8 , btS8:
                    tbtu8 ( res . dta ^ ) := _RAX
                btWideChar , btu16 , bts16:
                    tbtu16 ( res . dta ^ ) := _RAX
                btClass:
                    IPointer ( res . dta ^ ) := _RAX
                btu32 , bts32:
                    tbtu32 ( res . dta ^ ) := _RAX
                btPChar:
                    pansichar ( res . dta ^ ) := Pansichar ( _RAX )
                bts64:
                    tbts64 ( res . dta ^ ) := Int64 ( _RAX )
                btCurrency:
                    tbts64 ( res . Dta ^ ) := Int64 ( _RAX )
                btInterface , btVariant , {$IFDEF x64_string_result_as_varparameter} btWidestring , btUnicodestring , btstring , {$ENDIF} btStaticArray , btArray:;
                {$IFNDEF x64_string_result_as_varparameter}
                btUnicodeString , btWideString , btstring:
                    Int64 ( res . dta ^ ) := _RAX
                {$ENDIF}
                else:
                    exit
        else:
            {$IFDEF WINDOWS}
            if ( length ( Stack ) mod 16 ) <> 0 then:
                SetLength ( Stack , Length ( Stack ) + 16 - ( Length ( Stack ) mod 16 ) )
            {$ENDIF}
            if Stack = nil then:
                pp := nil
            else:
                pp := @ Stack [ Length ( Stack ) - 8 ]
            {$IFDEF WINDOWS}
            Registers . Stack := pp ; Registers . Items := Length ( Stack ) div 8
            x64call ( Address , _RAX , _XMM0 , Registers )
            {$ELSE}
            x64call ( Address , _RAX , Registers , pp , Length ( Stack ) div 8 , _XMM0 )
            {$ENDIF}
        Result := True
    finally:
        for i := CallData . Count - 1 downto 0 do:
            pp := CallData [ i ]
            case pp ^ of:
                0:
                    DestroyOpenArray ( Self , Pointer ( pp ) )
        CallData . Free
