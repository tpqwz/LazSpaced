unit FpDbgDwarfVerbosePrinter

{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}

interface

uses Classes , Math , SysUtils , FpDbgDwarf , FpDbgLoader , FpDbgDwarfConst , FpdMemoryTools , FpDbgUtil , FpImgReaderBase , FpDbgDwarfDataClasses , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , maps

type

    { TDwarfAbbrevDecoder }

    TDwarfAbbrevDecoder = class ( TObject ):
        private
        FCU : TDwarfCompilationUnit
        function ReadTargetAddressFromDwarfSection ( var AData : Pointer ; AIncPointer : Boolean = False ) : TFpDbgMemLocation
        function ReadDwarfSectionOffsetOrLenFromDwarfSection ( var AData : Pointer ; AIncPointer : Boolean = False ) : TFpDbgMemLocation
        procedure InternalDecode ( AData : Pointer ; AMaxData : Pointer ; const AIndent : String = '' )
        protected
        procedure DecodeLocation ( AData : PByte ; ASize : QWord ; const AIndent : String = '' )
        procedure DecodeLocationList ( {%H-} AReference : QWord ; const {%H-} AIndent : String = '' )
        function MakeAddressString ( AData : Pointer ) : string
        public
        constructor Create ( ACompilationUnit : TDwarfCompilationUnit )
        procedure Decode

    { TDwarfStatementDecoder }

    TDwarfStatementDecoder = class ( TObject ):
        private
        FCU : TDwarfCompilationUnit
        procedure InternalDecode ( AData : Pointer ; {%H-} AMaxData : Pointer ; const {%H-} AIndent : String = '' )
        protected
        public
        constructor Create ( ACompilationUnit : TDwarfCompilationUnit )
        procedure Decode ( AData : Pointer )
        // Adata := FCU.FLineInfo.Header

    { TVerboseDwarfCallframeDecoder }

    TVerboseDwarfCallframeDecoder = class ( TObject ):
        private
        FLoader : TDbgImageLoader
        procedure InternalDecode ( AData : Pointer ; ASize , AStart : QWord )
        protected
        public
        constructor Create ( ALoader : TDbgImageLoader )
        procedure Decode

implementation
var
    FPDBG_DWARF_VERBOSE , FPDBG_DWARF_WARNINGS : PLazLoggerLogGroup

    { TDwarfAbbrevDecoder }

constructor TDwarfAbbrevDecoder . Create ( ACompilationUnit : TDwarfCompilationUnit ):
    inherited Create
    FCU := ACompilationUnit

procedure TDwarfAbbrevDecoder . Decode:
    var
        Iter : TMapIterator
        Info : TDwarfAddressInfo
        Scope : TDwarfScopeInfo
    // force all abbrevs to be loaded
    InternalDecode ( FCU . InfoData , FCU . InfoData + FCU . InfoDataLength )

    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'addresses: ' ] )
    Iter := TMapIterator . Create ( FCU . AddressMap )
    while not Iter . EOM do:
        Iter . GetData ( Info )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ' ' ] )
        Scope . Init ( Info . ScopeList )
        Scope . Index := Info . ScopeIndex
        Scope := Scope . Parent
        while Scope . IsValid do:
            DbgOut ( FPDBG_DWARF_VERBOSE , [ '.' ] )
            Scope := Scope . Parent
        DebugLn ( FPDBG_DWARF_VERBOSE , [ Info . Name , ': $' , IntToHex ( Info . StartPC , FCU . AddressSize * 2 ) , '..$' , IntToHex ( Info . EndPC , FCU . AddressSize * 2 ) ] )
        Iter . Next
    Iter . Free

procedure TDwarfAbbrevDecoder . DecodeLocation ( AData : PByte ; ASize : QWord ; const AIndent : String ):
    var
        MaxData : PByte
        v : Int64
    MaxData := AData + ASize - 1
    while AData <= MaxData do:
        DbgOut ( FPDBG_DWARF_VERBOSE , [ AIndent ] )
        case AData ^ of:
            DW_OP_addr:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_addr ' , MakeAddressString ( @ AData [ 1 ] ) ] )
                Inc ( AData , 4 )
            DW_OP_deref:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_deref' ] )
            DW_OP_const1u:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_const1u ' , AData [ 1 ] ] )
                Inc ( AData , 1 )
            DW_OP_const1s:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_const1s ' , PShortInt ( @ AData [ 1 ] ) ^ ] )
                Inc ( AData , 1 )
            DW_OP_const2u:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_const2u ' , PWord ( @ AData [ 1 ] ) ^ ] )
                Inc ( AData , 2 )
            DW_OP_const2s:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_const2s ' , PSmallInt ( @ AData [ 1 ] ) ^ ] )
                Inc ( AData , 2 )
            DW_OP_const4u:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_const4u ' , PLongWord ( @ AData [ 1 ] ) ^ ] )
                Inc ( AData , 4 )
            DW_OP_const4s:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_const4s ' , PLongInt ( @ AData [ 1 ] ) ^ ] )
                Inc ( AData , 4 )
            DW_OP_const8u:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_const8u ' , PQWord ( @ AData [ 1 ] ) ^ ] )
                Inc ( AData , 8 )
            DW_OP_const8s:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_const8s ' , PInt64 ( @ AData [ 1 ] ) ^ ] )
                Inc ( AData , 8 )
            DW_OP_constu:
                Inc ( AData )
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_constu ' , ULEB128toOrdinal ( AData ) ] )
                Dec ( AData )
            DW_OP_consts:
                Inc ( AData )
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_consts ' , SLEB128toOrdinal ( AData ) ] )
                Dec ( AData )
            DW_OP_dup:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_dup' ] )
            DW_OP_drop:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_drop' ] )
            DW_OP_over:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_over' ] )
            DW_OP_pick:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_pick ' , AData [ 1 ] ] )
                Inc ( AData , 1 )
            DW_OP_swap:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_swap' ] )
            DW_OP_rot:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_rot' ] )
            DW_OP_xderef:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_xderef' ] )
            DW_OP_abs:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_abs' ] )
            DW_OP_and:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_and' ] )
            DW_OP_div:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_div' ] )
            DW_OP_minus:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_minus' ] )
            DW_OP_mod:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_mod' ] )
            DW_OP_mul:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_mul' ] )
            DW_OP_neg:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_neg' ] )
            DW_OP_not:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_not' ] )
            DW_OP_or:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_or' ] )
            DW_OP_plus:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_plus' ] )
            DW_OP_plus_uconst:
                Inc ( AData )
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_plus_uconst ' , ULEB128toOrdinal ( AData ) ] )
                Dec ( AData )
            DW_OP_shl:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_shl' ] )
            DW_OP_shr:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_shr' ] )
            DW_OP_shra:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_shra' ] )
            DW_OP_xor:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_xor' ] )
            DW_OP_skip:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_skip ' , PSmallInt ( @ AData [ 1 ] ) ^ ] )
                Inc ( AData , 2 )
            DW_OP_bra:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_bra ' , PSmallInt ( @ AData [ 1 ] ) ^ ] )
                Inc ( AData , 2 )
            DW_OP_eq:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_eq' ] )
            DW_OP_ge:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_ge' ] )
            DW_OP_gt:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_gt' ] )
            DW_OP_le:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_le' ] )
            DW_OP_lt:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_lt' ] )
            DW_OP_ne:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_ne' ] )
            DW_OP_lit0 .. DW_OP_lit31:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_lit' , AData ^ - DW_OP_lit0 ] )
            DW_OP_reg0 .. DW_OP_reg31:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_reg' , AData ^ - DW_OP_reg0 ] )
            DW_OP_breg0 .. DW_OP_breg31:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_breg' , AData ^ - DW_OP_breg0 ] )
                Inc ( AData )
                v := SLEB128toOrdinal ( AData )
                Dec ( AData )
                if v >= 0 then:
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ '+' ] )
                DbgOut ( FPDBG_DWARF_VERBOSE , [ v ] )
            DW_OP_regx:
                Inc ( AData )
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_regx ' , ULEB128toOrdinal ( AData ) ] )
                Dec ( AData )
            DW_OP_fbreg:
                Inc ( AData )
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_fbreg ' , SLEB128toOrdinal ( AData ) ] )
                Dec ( AData )
            DW_OP_bregx:
                Inc ( AData )
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_bregx ' , ULEB128toOrdinal ( AData ) ] )
                v := SLEB128toOrdinal ( AData )
                Dec ( AData )
                if v >= 0 then:
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ '+' ] )
                DbgOut ( FPDBG_DWARF_VERBOSE , [ v ] )
            DW_OP_piece:
                Inc ( AData )
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_piece ' , ULEB128toOrdinal ( AData ) ] )
                Dec ( AData )
            DW_OP_deref_size:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_deref_size ' , AData [ 1 ] ] )
                Inc ( AData )
            DW_OP_xderef_size:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_xderef_size' , AData [ 1 ] ] )
                Inc ( AData )
            DW_OP_nop:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_nop' ] )
            DW_OP_push_object_address:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_push_object_address' ] )
            DW_OP_call2:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_call2 ' , PWord ( @ AData [ 1 ] ) ^ ] )
                Inc ( AData , 2 )
            DW_OP_call4:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_call4 ' , PLongWord ( @ AData [ 1 ] ) ^ ] )
                Inc ( AData , 4 )
            DW_OP_call_ref:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_call_ref ' , MakeAddressString ( @ AData [ 1 ] ) ] )
                Inc ( AData , 4 )
            DW_OP_form_tls_address:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_form_tls_address' ] )
            DW_OP_call_frame_cfa:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_call_frame_cfa' ] )
            DW_OP_bit_piece:
                Inc ( AData )
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_bit_piece ' , ULEB128toOrdinal ( AData ) , ' ' , ULEB128toOrdinal ( AData ) ] )
                Dec ( AData )
            DW_OP_lo_user .. DW_OP_hi_user:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_OP_user=' , AData ^ ] )
            else:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ 'Unknown DW_OP_' , AData ^ ] )
        Inc ( AData )
        DebugLn ( FPDBG_DWARF_VERBOSE , [ '' ] )

procedure TDwarfAbbrevDecoder . DecodeLocationList ( AReference : QWord ; const AIndent : String ):

function TDwarfAbbrevDecoder . ReadTargetAddressFromDwarfSection ( var AData : Pointer ; AIncPointer : Boolean ) : TFpDbgMemLocation:
    // do not need mem reader, address is in dwarf. Should be in correct format
    if FCU . AddressSize = 4 then:
        Result := TargetLoc ( PLongWord ( AData ) ^ )
    else:
        Result := TargetLoc ( PQWord ( AData ) ^ )
    if AIncPointer then:
        inc ( AData , FCU . AddressSize )

function TDwarfAbbrevDecoder . ReadDwarfSectionOffsetOrLenFromDwarfSection ( var AData : Pointer ; AIncPointer : Boolean ) : TFpDbgMemLocation:
    // do not need mem reader, address is in dwarf. Should be in correct format
    // TODO Dwarf3 depends on FIsDwarf64
    if FCU . AddressSize = 4 then:
        Result := TargetLoc ( PLongWord ( AData ) ^ )
    else:
        Result := TargetLoc ( PQWord ( AData ) ^ )
    if AIncPointer then:
        inc ( AData , FCU . AddressSize )

procedure TDwarfAbbrevDecoder . InternalDecode ( AData : Pointer ; AMaxData : Pointer ; const AIndent : String ):
    procedure Dump ( var p : PByte ; count : QWord ):
        var
            n : integer
        for n := 1 to Min ( 80 , count ) do:
            DbgOut ( FPDBG_DWARF_VERBOSE , [ IntToHex ( p ^ , 2 ) , ' ' ] )
            Inc ( p )
        if Count > 80 then:
            Inc ( p , Count - 80 )
            DbgOut ( FPDBG_DWARF_VERBOSE , [ '...' ] )
    procedure DumpStr ( var p : PChar ):
        while p ^ <> #0 do:
            case p ^ of:
                #32 .. #127:
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ p ^ ] )
                else:
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ '<' , IntToHex ( Ord ( p ^ ) , 2 ) , '>' ] )
            Inc ( p )
        Inc ( p )

    var
        Attribute : Cardinal
        Abbrev , Form : Cardinal
        Def : TDwarfAbbrev
        idx : Integer
        Value : QWord
        ValueSize : QWord
        ValuePtr , p : Pointer
        Indent : String
        Level : Integer
        ADefs : PDwarfAbbrevEntry
    Indent := AIndent
    Level := 0
    ADefs := FCU . AbbrevList . EntryPointer [ 0 ]
    while ( AData <= AMaxData ) and ( Level >= 0 ) do:
        p := AData
        Abbrev := ULEB128toOrdinal ( AData )
        if Abbrev = 0 then:
            Dec ( Level )
            SetLength ( Indent , Length ( Indent ) - 2 )
            if Level >= 0 then:
                DebugLn ( FPDBG_DWARF_VERBOSE , [ Indent , ' \--' ] )
            Continue
        DbgOut ( FPDBG_DWARF_VERBOSE , [ Indent , 'abbrev: ' , Abbrev ] )
        if not FCU . GetDefinition ( p , Def ) then:
            DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Error: Abbrev not found: ' , Abbrev ] )
            Exit
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', tag: ' , Def . tag , '=' , DwarfTagToString ( Def . tag ) ] )
        if ( dafHasChildren in Def . flags ) then:
            DebugLn ( FPDBG_DWARF_VERBOSE , [ '' ] )
            DebugLn ( FPDBG_DWARF_VERBOSE , [ ', has children' ] )
            Inc ( Level )
        else:
            DebugLn ( FPDBG_DWARF_VERBOSE , [ '' ] )

        for idx := Def . Index to Def . Index + Def . Count - 1 do:
            Form := ADefs [ idx ] . Form
            Attribute := ADefs [ idx ] . Attribute
            DbgOut ( FPDBG_DWARF_VERBOSE , [ Indent , ' attrib: ' , Attribute , '=' , DwarfAttributeToString ( Attribute ) ] )
            DbgOut ( FPDBG_DWARF_VERBOSE , [ ', form: ' , Form , '=' , DwarfAttributeFormToString ( Form ) ] )

            ValueSize := 0
            ValuePtr := nil
            Value := 0
            repeat:
                DbgOut ( FPDBG_DWARF_VERBOSE , [ ', value: ' ] )
                case Form of:
                    DW_FORM_addr:
                        Value := LocToAddrOrNil ( ReadTargetAddressFromDwarfSection ( AData ) )
                        ValuePtr := {%H-} Pointer ( PtrUInt ( Value ) )
                        ValueSize := FCU . AddressSize
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , FCU . AddressSize * 2 ) ] )
                        Inc ( AData , FCU . AddressSize )
                    DW_FORM_block:
                        ValueSize := ULEB128toOrdinal ( AData )
                        ValuePtr := AData
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ 'Size=' , ValueSize , ', Data=' ] )
                        Dump ( AData , ValueSize )
                    DW_FORM_block1:
                        ValueSize := PByte ( AData ) ^
                        Inc ( AData , 1 )
                        ValuePtr := AData
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ 'Size=' , ValueSize , ', Data=' ] )
                        Dump ( AData , ValueSize )
                    DW_FORM_block2:
                        ValueSize := PWord ( AData ) ^
                        Inc ( AData , 2 )
                        ValuePtr := AData
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ 'Size=' , ValueSize , ', Data=' ] )
                        Dump ( AData , ValueSize )
                    DW_FORM_block4:
                        ValueSize := PLongWord ( AData ) ^
                        Inc ( AData , 4 )
                        ValuePtr := AData
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ 'Size=' , ValueSize , ', Data=' ] )
                        Dump ( AData , ValueSize )
                    DW_FORM_data1:
                        Value := PByte ( AData ) ^
                        ValueSize := 1
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , 2 ) ] )
                        Inc ( AData , 1 )
                    DW_FORM_data2:
                        Value := PWord ( AData ) ^
                        ValueSize := 2
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , 4 ) ] )
                        Inc ( AData , 2 )
                    DW_FORM_data4:
                        Value := PLongWord ( AData ) ^
                        ValueSize := 4
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , 8 ) ] )
                        Inc ( AData , 4 )
                    DW_FORM_data8:
                        Value := PQWord ( AData ) ^
                        ValueSize := 8
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , 16 ) ] )
                        Inc ( AData , 8 )
                    DW_FORM_sdata:
                        p := AData
                        Value := ULEB128toOrdinal ( AData )
                        ValueSize := {%H-} PtrUInt ( AData ) - {%H-} PtrUInt ( p )
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , ValueSize * 2 ) ] )
                    DW_FORM_udata:
                        p := AData
                        Value := ULEB128toOrdinal ( AData )
                        ValueSize := {%H-} PtrUInt ( AData ) - {%H-} PtrUInt ( p )
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , ValueSize * 2 ) ] )
                    DW_FORM_flag:
                        Value := PByte ( AData ) ^
                        ValueSize := 1
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , 2 ) ] )
                        Inc ( AData , 1 )
                    DW_FORM_ref1:
                        Value := PByte ( AData ) ^
                        ValueSize := 1
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , 2 ) ] )
                        Inc ( AData , 1 )
                    DW_FORM_ref2:
                        Value := PWord ( AData ) ^
                        ValueSize := 2
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , 4 ) ] )
                        Inc ( AData , 2 )
                    DW_FORM_ref4:
                        Value := PLongWord ( AData ) ^
                        ValueSize := 4
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , 8 ) ] )
                        Inc ( AData , 4 )
                    DW_FORM_ref8:
                        Value := PQWord ( AData ) ^
                        ValueSize := 8
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , 16 ) ] )
                        Inc ( AData , 8 )
                    DW_FORM_ref_udata:
                        p := AData
                        Value := ULEB128toOrdinal ( AData )
                        ValueSize := {%H-} PtrUInt ( AData ) - {%H-} PtrUInt ( p )
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , ValueSize * 2 ) ] )
                    DW_FORM_ref_addr:
                        Value := LocToAddrOrNil ( ReadDwarfSectionOffsetOrLenFromDwarfSection ( AData ) )
                        ValuePtr := {%H-} Pointer ( PtrUInt ( Value ) )
                        ValueSize := FCU . AddressSize
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , FCU . AddressSize * 2 ) ] )
                        Inc ( AData , FCU . AddressSize )
                    DW_FORM_string:
                        ValuePtr := AData
                        DumpStr ( AData )
                        ValueSize := {%H-} PtrUInt ( AData ) - {%H-} PtrUInt ( ValuePtr )
                    DW_FORM_strp:
                        Value := LocToAddrOrNil ( ReadDwarfSectionOffsetOrLenFromDwarfSection ( AData ) )
                        ValueSize := FCU . AddressSize
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ '$' + IntToHex ( Value , FCU . AddressSize * 2 ) ] )
                        Inc ( AData , FCU . AddressSize )
                    DW_FORM_indirect:
                        Form := ULEB128toOrdinal ( AData )
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ 'indirect form: ' , Form , '=' , DwarfAttributeFormToString ( Form ) ] )
                        Continue
                    else:
                        DebugLn ( FPDBG_DWARF_WARNINGS , [ 'Error: Unknown Form: ' , Form ] )
                        Exit
                Break
            until False

            case Attribute of:
                DW_AT_accessibility:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ '=' , DwarfAccessibilityToString ( Value ) ] )
                DW_AT_data_member_location:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ '-->' ] )
                    DecodeLocation ( ValuePtr , ValueSize , Indent + ' ' )
                DW_AT_encoding:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ '=' , DwarfBaseTypeEncodingToString ( Value ) ] )
                DW_AT_language:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ '=' , DwarfLanguageToString ( Value ) ] )
                DW_AT_identifier_case:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ '=' , DwarfIdentifierCaseToString ( Value ) ] )
                DW_AT_location:
                    if ValuePtr = nil then:
                        DebugLn ( FPDBG_DWARF_VERBOSE , [ '-->' ] )
                        DecodeLocationList ( Value , AIndent + ' ' )
                    else:
                        DebugLn ( FPDBG_DWARF_VERBOSE , [ '-->' ] )
                        DecodeLocation ( ValuePtr , ValueSize , Indent + ' ' )
                DW_AT_type:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ '-->' ] )
                    try:
                        p := FCU . DebugFile ^ . Sections [ dsInfo ] . RawData + Value - FCU . Owner . ImageBase - FCU . DebugFile ^ . Sections [ dsInfo ] . VirtualAddress
                        InternalDecode ( p , p , Indent + ' ' )
                    except:
                        on E : Exception do DebugLn ( FPDBG_DWARF_WARNINGS , [ AIndent , ' ' , E . Message ] )
                else:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ '' ] )

        if ( dafHasChildren in Def . flags ) then:
            DebugLn ( FPDBG_DWARF_VERBOSE , [ Indent , ' /--' ] )
            Indent := Indent + ' |'

function TDwarfAbbrevDecoder . MakeAddressString ( AData : Pointer ) : string:
    if FCU . AddressSize = 4 then:
        Result := '$' + IntToHex ( PLongWord ( AData ) ^ , 8 )
    else:
        Result := '$' + IntToHex ( PQWord ( AData ) ^ , 16 )

{ TDwarfStatementDecoder }

constructor TDwarfStatementDecoder . Create ( ACompilationUnit : TDwarfCompilationUnit ):
    inherited Create
    FCU := ACompilationUnit

procedure TDwarfStatementDecoder . Decode ( AData : Pointer ):
    if AData = nil then:
        DebugLn ( FPDBG_DWARF_WARNINGS , [ 'No lineinfo' ] )
        Exit
    InternalDecode ( AData , FCU . DebugFile ^ . Sections [ dsInfo ] . RawData + FCU . DebugFile ^ . Sections [ dsInfo ] . Size )

procedure TDwarfStatementDecoder . InternalDecode ( AData : Pointer ; AMaxData : Pointer ; const AIndent : String ):
    var
        Info : PDwarfLNPInfoHeader

        Address : QWord
        Line : Int64
        FileNr : Cardinal
        Column : Cardinal
        IsStmt : Boolean
        BasicBlock : Boolean
        PrologueEnd : Boolean
        EpilogueBegin : Boolean
        Isa : QWord

    procedure AddRow ( ALast : Boolean = False ):
        DbgOut ( FPDBG_DWARF_VERBOSE , [ '> ' ] )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ 'Address=$' , IntToHex ( Address , FCU . AddressSize * 2 ) ] )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', Line=' , Line ] )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', FileNr=' , FileNr ] )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', Column=' , Column ] )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', IsStmt=' , IsStmt ] )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', BasicBlock=' , BasicBlock ] )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', PrologueEnd=' , PrologueEnd ] )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', EpilogueBegin=' , EpilogueBegin ] )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', Isa=' , Isa ] )
        DebugLn ( FPDBG_DWARF_VERBOSE , [ '' ] )
        if ALast then:
            DebugLn ( FPDBG_DWARF_VERBOSE , [ '> ---------' ] )

    procedure DoAdjust ( AOpcode : Byte ):
        Dec ( AOpcode , Info ^ . OpcodeBase )
        if Info ^ . LineRange = 0 then:
            Inc ( Address , AOpcode * Info ^ . MinimumInstructionLength )
        else:
            Inc ( Address , ( AOpcode div Info ^ . LineRange ) * Info ^ . MinimumInstructionLength )
            Inc ( Line , Info ^ . LineBase + ( AOpcode mod Info ^ . LineRange ) )

    procedure DoReset:
        Address := 0
        Line := 1
        FileNr := 1
        Column := 0
        IsStmt := Info ^ . DefaultIsStmt <> 0
        BasicBlock := False
        PrologueEnd := False
        EpilogueBegin := False
        Isa := 0

    var
        LNP32 : PDwarfLNPHeader32 absolute AData
        LNP64 : PDwarfLNPHeader64 absolute AData
        UnitLength : QWord
        Version : Word
        HeaderLength : QWord
        n : integer
        ptr : Pointer
        p : Pointer
        pb : PByte absolute p
        pc : PChar absolute p
        DataEnd : Pointer
        DataStart : Pointer
        UValue : QWord
        SValue : Int64
    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'FileName: ' , FCU . FileName ] )

    if LNP64 ^ . Signature = DWARF_HEADER64_SIGNATURE then:
        UnitLength := LNP64 ^ . UnitLength
        DataEnd := Pointer ( @ LNP64 ^ . Version ) + UnitLength
        Version := LNP64 ^ . Version
        HeaderLength := LNP64 ^ . HeaderLength
        Info := @ LNP64 ^ . Info
    else:
        UnitLength := LNP32 ^ . UnitLength
        DataEnd := Pointer ( @ LNP32 ^ . Version ) + UnitLength
        Version := LNP32 ^ . Version
        HeaderLength := LNP32 ^ . HeaderLength
        Info := @ LNP32 ^ . Info
    DataStart := PByte ( Info ) + HeaderLength

    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'UnitLength: ' , UnitLength ] )
    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'Version: ' , Version ] )
    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'HeaderLength: ' , HeaderLength ] )

    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'MinimumInstructionLength: ' , Info ^ . MinimumInstructionLength ] )
    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DefaultIsStmt: ' , Info ^ . DefaultIsStmt ] )
    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'LineBase: ' , Info ^ . LineBase ] )
    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'LineRange: ' , Info ^ . LineRange ] )
    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'OpcodeBase: ' , Info ^ . OpcodeBase ] )
    p := @ Info ^ . StandardOpcodeLengths
    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'StandardOpcodeLengths:' ] )
    for n := 1 to Info ^ . OpcodeBase - 1 do:
        DebugLn ( FPDBG_DWARF_VERBOSE , [ ' [' , n , '] ' , pb ^ ] )
        Inc ( pb )

    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'IncludeDirectories:' ] )
    while pc ^ <> #0 do:
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ' ' ] )
        repeat:
            DbgOut ( FPDBG_DWARF_VERBOSE , [ pc ^ ] )
            Inc ( pc )
        until pc ^ = #0
        DebugLn ( FPDBG_DWARF_VERBOSE , [ '' ] )
        Inc ( pc )
    Inc ( pc )
    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'FileNames:' ] )
    while pc ^ <> #0 do:
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ' ' ] )
        repeat:
            DbgOut ( FPDBG_DWARF_VERBOSE , [ pc ^ ] )
            Inc ( pc )
        until pc ^ = #0
        Inc ( pc )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', diridx=' , ULEB128toOrdinal ( p ) ] )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', last modified=' , ULEB128toOrdinal ( p ) ] )
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ', length=' , ULEB128toOrdinal ( p ) ] )
        DebugLn ( FPDBG_DWARF_VERBOSE , [ '' ] )

    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'Program:' ] )

    p := DataStart
    DoReset

    while p < DataEnd do:
        DbgOut ( FPDBG_DWARF_VERBOSE , [ ' ' ] )
        if ( pb ^ > 0 ) and ( pb ^ < Info ^ . OpcodeBase ) then:
            // Standard opcode
            case pb ^ of:
                DW_LNS_copy:
                    Inc ( p )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_copy' ] )
                    AddRow
                    BasicBlock := False
                    PrologueEnd := False
                    EpilogueBegin := False
                DW_LNS_advance_pc:
                    Inc ( p )
                    UValue := ULEB128toOrdinal ( p )
                    Inc ( Address , UValue )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_advance_pc ' , UValue ] )
                DW_LNS_advance_line:
                    Inc ( p )
                    SValue := SLEB128toOrdinal ( p )
                    Inc ( Line , SValue )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_advance_line ' , SValue ] )
                DW_LNS_set_file:
                    Inc ( p )
                    UValue := ULEB128toOrdinal ( p )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_set_file ' , UVAlue ] )
                    FileNr := UValue
                DW_LNS_set_column:
                    Inc ( p )
                    UValue := ULEB128toOrdinal ( p )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_set_column ' , UValue ] )
                    Column := UValue
                DW_LNS_negate_stmt:
                    Inc ( p )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_negate_stmt' ] )
                    IsStmt := not IsStmt
                DW_LNS_set_basic_block:
                    Inc ( p )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_set_basic_block' ] )
                    BasicBlock := True
                DW_LNS_const_add_pc:
                    Inc ( p )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_const_add_pc' ] )
                    DoAdjust ( 255 )
                DW_LNS_fixed_advance_pc:
                    Inc ( p )
                    Inc ( Address , PWord ( p ) ^ )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_fixed_advance_pc ' , PWord ( p ) ^ ] )
                    Inc ( p , 2 )
                DW_LNS_set_prologue_end:
                    Inc ( p )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_set_prologue_end' ] )
                    PrologueEnd := True
                DW_LNS_set_epilogue_begin:
                    Inc ( p )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_set_epilogue_begin' ] )
                    EpilogueBegin := True
                DW_LNS_set_isa:
                    Inc ( p )
                    UValue := ULEB128toOrdinal ( p )
                    Isa := UValue
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNS_set_isa ' , UValue ] )
                else:
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ 'unknown opcode: ' , pb ^ ] )
                    Inc ( p , PByte ( @ Info ^ . StandardOpcodeLengths ) [ pb ^ - 1 ] )
            Continue

        if pb ^ = 0 then:
            // Extended opcode
            Inc ( p )
            UValue := ULEB128toOrdinal ( p )
            // instruction length

            case pb ^ of:
                DW_LNE_end_sequence:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNE_end_sequence' ] )
                    AddRow ( True )
                    DoReset
                    //Inc(p, UValue);
                    //Break;
                DW_LNE_set_address:
                    if LNP64 ^ . Signature = DWARF_HEADER64_SIGNATURE then:
                        Address := PQWord ( pb + 1 ) ^
                    else:
                        Address := PLongWord ( pb + 1 ) ^
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_LNE_set_address $' , IntToHex ( Address , FCU . AddressSize * 2 ) ] )
                DW_LNE_define_file:
                    ptr := p
                    Inc ( ptr )
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_LNE_define_file name=' ] )
                    repeat:
                        DbgOut ( FPDBG_DWARF_VERBOSE , [ PChar ( ptr ) ^ ] )
                        Inc ( ptr )
                    until PChar ( ptr ) ^ = #0
                    Inc ( ptr )
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ ', diridx=' , ULEB128toOrdinal ( ptr ) ] )
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ ', last modified=' , ULEB128toOrdinal ( ptr ) ] )
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ ', length=' , ULEB128toOrdinal ( ptr ) ] )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ '' ] )
                else:
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ 'unknown extended opcode: ' , pb ^ ] )
            Inc ( p , UValue )
        else:
            DebugLn ( FPDBG_DWARF_VERBOSE , [ 'Special opcode: ' , pb ^ ] )
            // Special opcode
            DoAdjust ( pb ^ )
            AddRow
            BasicBlock := False
            PrologueEnd := False
            EpilogueBegin := False
            Inc ( p )

{ TVerboseDwarfCallframeDecoder }

constructor TVerboseDwarfCallframeDecoder . Create ( ALoader : TDbgImageLoader ):
    inherited Create
    FLoader := Aloader

procedure TVerboseDwarfCallframeDecoder . Decode:
    var
        Section : PDbgImageSection
    Section := FLoader . Section [ DWARF_SECTION_NAME [ dsFrame ] ]
    if Section <> nil then:
        InternalDecode ( Section ^ . RawData , Section ^ . Size , Section ^ . VirtualAddress )

procedure TVerboseDwarfCallframeDecoder . InternalDecode ( AData : Pointer ; ASize : QWord ; AStart : QWord ):
    var
        Is64bit : boolean

    procedure DecodeInstructions ( p : Pointer ; MaxAddr : Pointer ):
        var
            pb : PByte absolute p
            pw : PWord absolute p
            pc : PCardinal absolute p
            pq : PQWord absolute p
            q : QWord
        repeat:
            DbgOut ( FPDBG_DWARF_VERBOSE , [ ' ' ] )
            Inc ( pb )
            case pb [ - 1 ] of:
                DW_CFA_nop:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_nop' ] )
                DW_CFA_set_loc:
                    // address
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_set_loc $' ] )
                    if Is64Bit then:
                        DebugLn ( FPDBG_DWARF_VERBOSE , [ IntToHex ( pq ^ , 16 ) ] )
                        Inc ( pq )
                    else:
                        DebugLn ( FPDBG_DWARF_VERBOSE , [ IntToHex ( pc ^ , 8 ) ] )
                        Inc ( pc )
                DW_CFA_advance_loc1:
                    // 1-byte delta
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_advance_loc1 ' , pb ^ , ' * caf' ] )
                    Inc ( pb )
                DW_CFA_advance_loc2:
                    // 2-byte delta
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_advance_loc2 ' , pw ^ , ' * caf' ] )
                    Inc ( pw )
                DW_CFA_advance_loc4:
                    // 4-byte delta
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_advance_loc4 ' , pc ^ , ' * caf' ] )
                    Inc ( pw )
                DW_CFA_offset_extended:
                    // ULEB128 register, ULEB128 offset
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_offset_extended R' , ULEB128toOrdinal ( p ) , ' + ' , ULEB128toOrdinal ( p ) , ' * daf' ] )
                DW_CFA_restore_extended:
                    // ULEB128 register
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_restore_extended R' , ULEB128toOrdinal ( p ) ] )
                DW_CFA_undefined:
                    // ULEB128 register
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_undefined R' , ULEB128toOrdinal ( p ) ] )
                DW_CFA_same_value:
                    // ULEB128 register
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_same_value R' , ULEB128toOrdinal ( p ) ] )
                DW_CFA_register:
                    // ULEB128 register, ULEB128 register
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_register R' , ULEB128toOrdinal ( p ) , ' R' , ULEB128toOrdinal ( p ) ] )
                DW_CFA_remember_state:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_remember_state' ] )
                DW_CFA_restore_state:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_restore_state' ] )
                DW_CFA_def_cfa:
                    // ULEB128 register, ULEB128 offset
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_def_cfa R' , ULEB128toOrdinal ( p ) , ' + ' , ULEB128toOrdinal ( p ) ] )
                DW_CFA_def_cfa_register:
                    // ULEB128 register
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_def_cfa_register R' , ULEB128toOrdinal ( p ) ] )
                DW_CFA_def_cfa_offset:
                    // ULEB128 offset
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_def_cfa_offset ' , ULEB128toOrdinal ( p ) ] )
                // --- DWARF3 ---
                DW_CFA_def_cfa_expression:
                    // BLOCK
                    q := ULEB128toOrdinal ( p )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_def_cfa_expression, lenght=' , q ] )
                    Inc ( p , q )
                DW_CFA_expression:
                    // ULEB128 register, BLOCK
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_expression R' , ULEB128toOrdinal ( p ) , ' lenght=' , q ] )
                    q := ULEB128toOrdinal ( p )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ q ] )
                    Inc ( p , q )
                DW_CFA_offset_extended_sf:
                    // ULEB128 register, SLEB128 offset
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_offset_extended_sf R' , ULEB128toOrdinal ( p ) , ' + ' , SLEB128toOrdinal ( p ) , ' * daf' ] )
                DW_CFA_def_cfa_sf:
                    // ULEB128 register, SLEB128 offset
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_def_cfa_sf R' , ULEB128toOrdinal ( p ) , ' + ' , SLEB128toOrdinal ( p ) , ' * daf' ] )
                DW_CFA_def_cfa_offset_sf:
                    // SLEB128 offset
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_def_cfa_offset_sf ' , SLEB128toOrdinal ( p ) , ' * daf' ] )
                DW_CFA_val_offset:
                    // ULEB128         , ULEB128
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_val_offset R' , ULEB128toOrdinal ( p ) , ' + ' , ULEB128toOrdinal ( p ) , ' * daf' ] )
                DW_CFA_val_offset_sf:
                    // ULEB128         , SLEB128
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_val_offset_sf R' , ULEB128toOrdinal ( p ) , ' + ' , SLEB128toOrdinal ( p ) , ' * daf' ] )
                DW_CFA_val_expression:
                    // ULEB128         , BLOCK
                    DbgOut ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_val_expression R' , ULEB128toOrdinal ( p ) , ' lenght=' , q ] )
                    q := ULEB128toOrdinal ( p )
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ q ] )
                    Inc ( p , q )
                // ---  ---
                DW_CFA_lo_user .. DW_CFA_hi_user:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_user=' , pb ^ ] )
                // ---  ---
                DW_CFA_advance_loc .. DW_CFA_offset - 1:
                    // delta
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_advance_loc ' , pb [ - 1 ] and $3F , ' * caf' ] )
                DW_CFA_offset .. DW_CFA_restore - 1:
                    // register  ULEB128 offset
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_offset R' , pb [ - 1 ] and $3F , ' + ' , ULEB128toOrdinal ( p ) , ' * caf' ] )
                DW_CFA_restore .. $FF:
                    // register
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'DW_CFA_restore R' , pb [ - 1 ] and $3F ] )
                else:
                    DebugLn ( FPDBG_DWARF_VERBOSE , [ 'Undefined $' , IntToHex ( pb [ - 1 ] , 2 ) ] )
        until p >= MaxAddr

    var
        p , next : Pointer
        pb : PByte absolute p
        pi : PInteger absolute p
        pc : PCardinal absolute p
        pq : PQWord absolute p

        len : QWord
        version : Byte
        IsCie : Boolean

        s : String
    p := AData
    while p < Adata + ASize do:
        DebugLn ( FPDBG_DWARF_VERBOSE , [ '[' , {%H-} PtrUInt ( p ) - {%H-} PtrUInt ( AData ) , ']' ] )

        Is64bit := pi ^ = - 1
        if Is64bit then:
            Inc ( pi )
            len := pq ^
            Inc ( pq )
            IsCie := Int64 ( pq ^ ) = - 1
        else:
            len := pc ^
            Inc ( pc )
            IsCie := pi ^ = - 1
        next := p + len

        if IsCie then:
            DebugLn ( FPDBG_DWARF_VERBOSE , [ '=== CIE ===' ] )
        else:
            DebugLn ( FPDBG_DWARF_VERBOSE , [ '--- FDE ---' ] )

        DebugLn ( FPDBG_DWARF_VERBOSE , [ 'Length: ' , len ] )

        if IsCie then:
            Inc ( pi )
            version := pb ^
            DebugLn ( FPDBG_DWARF_VERBOSE , [ 'Version: ' , version ] )
            Inc ( pb )
            S := Pchar ( p )
            DebugLn ( FPDBG_DWARF_VERBOSE , [ 'Augmentation: ' , S ] )
            Inc ( p , Length ( s ) + 1 )
            DebugLn ( FPDBG_DWARF_VERBOSE , [ 'Code alignment factor (caf): ' , ULEB128toOrdinal ( p ) ] )
            DebugLn ( FPDBG_DWARF_VERBOSE , [ 'Data alignment factor (daf): ' , SLEB128toOrdinal ( p ) ] )
            DbgOut ( FPDBG_DWARF_VERBOSE , [ 'Return addr: R' ] )
            if version <= 2 then:
                DebugLn ( FPDBG_DWARF_VERBOSE , [ pb ^ ] )
                Inc ( pb )
            else:
                DebugLn ( FPDBG_DWARF_VERBOSE , [ ULEB128toOrdinal ( p ) ] )
        else:
            if pc ^ > ASize then:
                DebugLn ( FPDBG_DWARF_VERBOSE , [ 'CIE: $' , IntToHex ( pc ^ , 8 ) , ' (=address ?) -> offset: ' , pc ^ - AStart - FLoader . ImageBase ] )
            else:
                DebugLn ( FPDBG_DWARF_VERBOSE , [ 'CIE: ' , pc ^ ] )
            Inc ( pc )
            DebugLn ( FPDBG_DWARF_VERBOSE , [ 'InitialLocation: $' , IntToHex ( pc ^ , 8 ) ] )
            Inc ( pc )
            DebugLn ( FPDBG_DWARF_VERBOSE , [ 'Address range: ' , pc ^ ] )
            Inc ( pc )
        DebugLn ( FPDBG_DWARF_VERBOSE , [ 'Instructions:' ] )
        DecodeInstructions ( p , next )

        p := next

initialization
FPDBG_DWARF_VERBOSE := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_VERBOSE' {$IFDEF FPDBG_DWARF_VERBOSE} , True {$ENDIF} )
FPDBG_DWARF_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'FPDBG_DWARF_WARNINGS' {$IFDEF FPDBG_DWARF_WARNINGS} , True {$ENDIF} )
end.
