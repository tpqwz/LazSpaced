unit uPSDisassembly
{$I PascalScript.inc}

interface
uses uPSRuntime , uPSUtils , sysutils

function IFPS3DataToText ( const Input : tbtstring ; var Output : string ) : Boolean
implementation

type
    TMyPSExec = class ( TPSExec ):
        function ImportProc ( const Name : ShortString ; proc : TIFExternalProcRec ) : Boolean; override;

function Debug2Str ( const s : string ) : string:
    var
        i : Integer
    result := ''
    for i := 1 to length ( s ) do:
        if ( s [ i ] < #32 ) or ( s [ i ] > #128 ) then:
            result := result + '\' + inttohex ( ord ( s [ i ] ) , 2 )
        else if s [ i ] = '\' then:
            result := result + '\\'
        else:
            result := result + s [ i ]

function SpecImportProc ( Sender : TObject ; p : TIFExternalProcRec ) : Boolean; forward;
function FloatToStr ( Value : Extended ) : string:
    try:
        Result := SysUtils . FloatToStr ( Value )
    except:
        Result := 'NaNa'

function IFPS3DataToText ( const Input : tbtstring ; var Output : string ) : Boolean:
    var
        I : TMyPSExec

    procedure Writeln ( const s : string ):
        Output := Output + s + #13#10
    function BT2S ( P : PIFTypeRec ) : string:
        var
            i : Longint
        case p . BaseType of:
            btU8:
                Result := 'U8'
            btS8:
                Result := 'S8'
            btU16:
                Result := 'U16'
            btS16:
                Result := 'S16'
            btU32:
                Result := 'U32'
            btS32:
                Result := 'S32'
            {$IFNDEF PS_NOINT64}
            bts64:
                Result := 'S64'
            {$ENDIF}
            btChar:
                Result := {$IFDEF PS_PANSICHAR} 'AnsiChar' {$ELSE} 'Char' {$ENDIF}
            {$IFNDEF PS_NOWIDESTRING}
            btWideChar:
                Result := 'WideChar'
            btWideString:
                Result := 'WideString'
            {$ENDIF}
            btSet:
                Result := 'Set'
            btSingle:
                Result := 'Single'
            btDouble:
                Result := 'Double'
            btExtended:
                Result := 'Extended'
            btString:
                Result := 'String'
            btRecord:
                Result := 'Record('
                for i := 0 to TPSTypeRec_Record ( p ) . FieldTypes . Count - 1 do:
                    if i <> 0 then:
                        Result := Result + ','
                    Result := Result + BT2S ( PIFTypeRec ( TPSTypeRec_Record ( p ) . FieldTypes [ i ] ) )
                Result := Result + ')'
            btArray:
                Result := 'Array of ' + BT2S ( TPSTypeRec_Array ( p ) . ArrayType )
            btResourcePointer:
                Result := 'ResourcePointer'
            btPointer:
                Result := 'Pointer'
            btVariant:
                Result := 'Variant'
            btClass:
                Result := 'Class'
            btProcPtr:
                Result := 'ProcPtr'
            btStaticArray:
                Result := 'StaticArray[' + inttostR ( TPSTypeRec_StaticArray ( p ) . Size ) + '] of ' + BT2S ( TPSTypeRec_Array ( p ) . ArrayType )
            btPChar:
                Result := 'PChar'
            btCurrency:
                Result := 'Currency'
            btUnicodeString:
                Result := 'UnicodeString'
            btInterface:
                Result := 'Interface'
            btType:
                Result := 'Type'
            btEnum:
                Result := 'Enum'
            btExtClass:
                Result := 'ExtClass'
            else:
                Result := 'Unknown ' + inttostr ( p . BaseType )
    procedure WriteTypes:
        var
            T : Longint
        Writeln ( '[TYPES]' )
        for T := 0 to i . FTypes . Count - 1 do:
            if PIFTypeRec ( i . FTypes [ t ] ) . ExportName <> '' then:
                Writeln ( 'Type [' + inttostr ( t ) + ']: ' + bt2s ( PIFTypeRec ( i . FTypes [ t ] ) ) + ' Export: ' + PIFTypeRec ( i . FTypes [ t ] ) . ExportName )
            else:
                Writeln ( 'Type [' + inttostr ( t ) + ']: ' + bt2s ( PIFTypeRec ( i . FTypes [ t ] ) ) )
    procedure WriteVars:
        var
            T : Longint
        function FindType ( p : Pointer ) : Cardinal:
            var
                T : Longint
            Result := Cardinal ( - 1 )
            for T := 0 to i . FTypes . Count - 1 do:
                if p = i . FTypes [ t ] then:
                    result := t
                    exit
        Writeln ( '[VARS]' )
        for t := 0 to i . FGlobalVars . count - 1 do:
            Writeln ( 'Var [' + inttostr ( t ) + ']: ' + IntToStr ( FindType ( PIFVariant ( i . FGlobalVars [ t ] ) ^ . FType ) ) + ' ' + bt2s ( PIFVariant ( i . FGlobalVars [ t ] ) ^ . Ftype ) + ' ' + PIFVariant ( i . FGlobalVars [ t ] ) ^ . Ftype . ExportName )

    procedure WriteProcs:
        var
            t : Longint
        procedure WriteProc ( proc : TPSProcRec ):
            var
                sc , CP : Cardinal
            function ReadData ( var Data ; Len : Cardinal ) : Boolean:
                if CP + Len <= TPSInternalProcRec ( PROC ) . Length then:
                    Move ( TPSInternalProcRec ( Proc ) . Data [ CP ] , Data , Len )
                    CP := CP + Len
                    Result := True
                else:
                    Result := False
            function ReadByte ( var B : Byte ) : Boolean:
                if CP < TPSInternalProcRec ( Proc ) . Length then:
                    b := TPSInternalProcRec ( Proc ) . Data ^ [ cp ]
                    Inc ( CP )
                    Result := True
                else:
                    Result := False

            function ReadLong ( var B : Cardinal ) : Boolean:
                if CP + 3 < TPSInternalProcRec ( Proc ) . Length then:
                    b := Cardinal ( ( @ TPSInternalProcRec ( Proc ) . Data [ CP ] ) ^ )
                    Inc ( CP , 4 )
                    Result := True
                else:
                    Result := False
            function ReadWriteVariable : string:
                var
                    VarType : byte
                    L1 , L2 : Cardinal
                function ReadVar ( FType : Cardinal ) : string:
                    var
                        F : PIFTypeRec
                        b : byte
                        w : word
                        l : Cardinal
                        {$IFNDEF PS_NOINT64}
                        ff : Int64
                        {$ENDIF}
                        e : extended
                        ss : single
                        d : double
                        s : ansistring
                        c : char
                        {$IFNDEF PS_NOWIDESTRING}
                        wc : WideChar ; ws : WideString
                        {$ENDIF}

                    result := ''
                    F := i . FTypes [ Ftype ]
                    if f = nil then:
                        exit
                    case f . BaseType of:
                        btProcPtr:
                            if not ReadData ( l , 4 ) then:
                                exit
                            Result := 'PROC: ' + inttostr ( l )
                        btU8:
                            if not ReadData ( b , 1 ) then:
                                exit
                            Result := IntToStr ( tbtu8 ( B ) )
                        btS8:
                            if not ReadData ( b , 1 ) then:
                                exit
                            Result := IntToStr ( tbts8 ( B ) )
                        btU16:
                            if not ReadData ( w , 2 ) then:
                                exit
                            Result := IntToStr ( tbtu16 ( w ) )
                        btS16:
                            if not ReadData ( w , 2 ) then:
                                exit
                            Result := IntToStr ( tbts16 ( w ) )
                        btU32:
                            if not ReadData ( l , 4 ) then:
                                exit
                            Result := IntToStr ( tbtu32 ( l ) )
                        btS32:
                            if not ReadData ( l , 4 ) then:
                                exit
                            Result := IntToStr ( tbts32 ( l ) )
                        {$IFNDEF PS_NOINT64}
                        bts64:
                            if not ReadData ( ff , 8 ) then:
                                exit
                            Result := IntToStr ( ff )
                        {$ENDIF}
                        btSingle:
                            if not ReadData ( ss , Sizeof ( tbtsingle ) ) then:
                                exit
                            Result := FloatToStr ( ss )
                        btDouble:
                            if not ReadData ( d , Sizeof ( tbtdouble ) ) then:
                                exit
                            Result := FloatToStr ( d )
                        btExtended:
                            if not ReadData ( e , Sizeof ( tbtextended ) ) then:
                                exit
                            Result := FloatToStr ( e )
                        btPChar , btString:
                            if not ReadData ( l , 4 ) then:
                                exit
                            SetLength ( s , l )
                            if not readData ( s [ 1 ] , l ) then:
                                exit
                            Result := MakeString ( s )
                        btSet:
                            SetLength ( s , TPSTypeRec_Set ( f ) . aByteSize )
                            if not ReadData ( s [ 1 ] , length ( s ) ) then:
                                exit
                            result := MakeString ( s )

                        btChar:
                            if not ReadData ( c , 1 ) then:
                                exit
                            Result := '#' + IntToStr ( ord ( c ) )
                        {$IFNDEF PS_NOWIDESTRING}
                        btWideChar:
                            if not ReadData ( wc , 2 ) then:
                                exit
                            Result := '#' + IntToStr ( ord ( wc ) )
                        btWideString:
                            if not ReadData ( l , 4 ) then:
                                exit
                            SetLength ( ws , l )
                            if not readData ( ws [ 1 ] , l * 2 ) then:
                                exit
                            Result := MakeWString ( ws )
                        {$ENDIF}
                function AddressToStr ( a : Cardinal ) : String:
                    if a < PSAddrNegativeStackStart then:
                        Result := 'GlobalVar[' + inttostr ( a ) + ']'
                    else:
                        Result := 'Base[' + inttostr ( Longint ( A - PSAddrStackStart ) ) + ']'

                Result := ''
                if not ReadByte ( VarType ) then:
                    Exit
                case VarType of:
                    0:

                        if not ReadLong ( L1 ) then:
                            Exit
                        Result := AddressToStr ( L1 )
                    1:
                        if not ReadLong ( L1 ) then:
                            Exit
                        Result := '[' + ReadVar ( l1 ) + ']'
                    2:
                        if not ReadLong ( L1 ) then:
                            Exit
                        if not ReadLong ( L2 ) then:
                            Exit
                        Result := AddressToStr ( L1 ) + '.[' + inttostr ( l2 ) + ']'
                    3:
                        if not ReadLong ( l1 ) then:
                            Exit
                        if not ReadLong ( l2 ) then:
                            Exit
                        Result := AddressToStr ( L1 ) + '.' + AddressToStr ( l2 )

            var
                b : Byte
                s : string
                DP , D1 , D2 , d3 , d4 : Cardinal

            CP := 0
            sc := 0
            while true do:
                DP := cp
                if not ReadByte ( b ) then:
                    Exit
                case b of:
                    CM_A:
                        {$IFDEF FPC}
                        Output := Output + ' [' + inttostr ( dp ) + '] ASSIGN ' + ReadWriteVariable
                        Output := Output + ', ' + ReadWriteVariable + #13#10
                        {$ELSE}
                        Writeln ( ' [' + inttostr ( dp ) + '] ASSIGN ' + ReadWriteVariable + ', ' + ReadWriteVariable )
                        {$ENDIF}
                    CM_CA:
                        if not ReadByte ( b ) then:
                            exit
                        case b of:
                            0:
                                s := '+'
                            1:
                                s := '-'
                            2:
                                s := '*'
                            3:
                                s := '/'
                            4:
                                s := 'MOD'
                            5:
                                s := 'SHL'
                            6:
                                s := 'SHR'
                            7:
                                s := 'AND'
                            8:
                                s := 'OR'
                            9:
                                s := 'XOR'
                            else:
                                exit
                        Writeln ( ' [' + inttostr ( dp ) + '] CALC ' + ReadWriteVariable + ' ' + s + ' ' + ReadWriteVariable )
                    CM_P:
                        Inc ( sc )
                        Writeln ( ' [' + inttostr ( dp ) + '] PUSH ' + ReadWriteVariable + ' // ' + inttostr ( sc ) )
                    CM_PV:
                        Inc ( sc )
                        Writeln ( ' [' + inttostr ( dp ) + '] PUSHVAR ' + ReadWriteVariable + ' // ' + inttostr ( sc ) )
                    CM_PO:
                        Dec ( Sc )
                        Writeln ( ' [' + inttostr ( dp ) + '] POP // ' + inttostr ( sc ) )
                    Cm_C:
                        if not ReadLong ( D1 ) then:
                            exit
                        Writeln ( ' [' + inttostr ( dp ) + '] CALL ' + inttostr ( d1 ) )
                    Cm_PG:
                        if not ReadLong ( D1 ) then:
                            exit
                        Writeln ( ' [' + inttostr ( dp ) + '] POP/GOTO currpos + ' + IntToStr ( d1 ) + ' [' + IntToStr ( CP + d1 ) + ']' )
                    Cm_P2G:
                        if not ReadLong ( D1 ) then:
                            exit
                        Writeln ( ' [' + inttostr ( dp ) + '] POP2/GOTO currpos + ' + IntToStr ( d1 ) + ' [' + IntToStr ( CP + d1 ) + ']' )
                    Cm_G:
                        if not ReadLong ( D1 ) then:
                            exit
                        Writeln ( ' [' + inttostr ( dp ) + '] GOTO currpos + ' + IntToStr ( d1 ) + ' [' + IntToStr ( CP + d1 ) + ']' )
                    Cm_CG:
                        if not ReadLong ( D1 ) then:
                            exit
                        Writeln ( ' [' + inttostr ( dp ) + '] COND_GOTO currpos + ' + IntToStr ( d1 ) + ' ' + ReadWriteVariable + ' [' + IntToStr ( CP + d1 ) + ']' )
                    Cm_CNG:
                        if not ReadLong ( D1 ) then:
                            exit
                        Writeln ( ' [' + inttostr ( dp ) + '] COND_NOT_GOTO currpos + ' + IntToStr ( d1 ) + ' ' + ReadWriteVariable + ' [' + IntToStr ( CP + d1 ) + ']' )
                    Cm_R:
                        Writeln ( ' [' + inttostr ( dp ) + '] RET' )
                    Cm_ST:
                        if not ReadLong ( d1 ) or not readLong ( d2 ) then:
                            exit
                        Writeln ( ' [' + inttostr ( dp ) + '] SETSTACKTYPE Base[' + inttostr ( d1 ) + '] ' + inttostr ( d2 ) )
                    Cm_Pt:
                        Inc ( sc )
                        if not ReadLong ( D1 ) then:
                            exit
                        Writeln ( ' [' + inttostr ( dp ) + '] PUSHTYPE ' + inttostr ( d1 ) + '(' + BT2S ( TPSTypeRec ( I . FTypes [ d1 ] ) ) + ') // ' + inttostr ( sc ) )
                    CM_CO:
                        if not readByte ( b ) then:
                            exit
                        case b of:
                            0:
                                s := '>='
                            1:
                                s := '<='
                            2:
                                s := '>'
                            3:
                                s := '<'
                            4:
                                s := '<>'
                            5:
                                s := '='
                            else:
                                exit
                        Writeln ( ' [' + inttostr ( dp ) + '] COMPARE into ' + ReadWriteVariable + ': ' + ReadWriteVariable + ' ' + s + ' ' + ReadWriteVariable )
                    Cm_cv:
                        Writeln ( ' [' + inttostr ( dp ) + '] CALLVAR ' + ReadWriteVariable )
                    Cm_inc:
                        Writeln ( ' [' + inttostr ( dp ) + '] INC ' + ReadWriteVariable )
                    Cm_dec:
                        Writeln ( ' [' + inttostr ( dp ) + '] DEC ' + ReadWriteVariable )
                    cm_sp:
                        Writeln ( ' [' + inttostr ( dp ) + '] SETPOINTER ' + ReadWriteVariable + ': ' + ReadWriteVariable )
                    cm_spc:
                        Writeln ( ' [' + inttostr ( dp ) + '] SETCOPYPOINTER ' + ReadWriteVariable + ': ' + ReadWriteVariable )
                    cm_in:
                        Writeln ( ' [' + inttostr ( dp ) + '] INOT ' + ReadWriteVariable )
                    cm_bn:
                        Writeln ( ' [' + inttostr ( dp ) + '] BNOT ' + ReadWriteVariable )
                    cm_vm:
                        Writeln ( ' [' + inttostr ( dp ) + '] MINUS ' + ReadWriteVariable )
                    cm_sf:
                        s := ReadWriteVariable
                        if not ReadByte ( b ) then:
                            exit
                        if b = 0 then:
                            Writeln ( ' [' + inttostr ( dp ) + '] SETFLAG ' + s )
                        else:
                            Writeln ( ' [' + inttostr ( dp ) + '] SETFLAG NOT ' + s )
                    cm_fg:
                        if not ReadLong ( D1 ) then:
                            exit
                        Writeln ( ' [' + inttostr ( dp ) + '] FLAGGOTO currpos + ' + IntToStr ( d1 ) + ' [' + IntToStr ( CP + d1 ) + ']' )
                    cm_puexh:
                        if not ReadLong ( D1 ) then:
                            exit
                        if not ReadLong ( D2 ) then:
                            exit
                        if not ReadLong ( D3 ) then:
                            exit
                        if not ReadLong ( D4 ) then:
                            exit
                        Writeln ( ' [' + inttostr ( dp ) + '] PUSHEXCEPTION ' + inttostr ( d1 ) + ' ' + inttostr ( d2 ) + ' ' + inttostr ( d3 ) + ' ' + inttostr ( d4 ) )
                    cm_poexh:
                        if not ReadByte ( b ) then:
                            exit
                        Writeln ( ' [' + inttostr ( dp ) + '] POPEXCEPTION ' + inttostr ( b ) )
                    else:
                        Writeln ( ' Disasm Error' )
                        Break

        Writeln ( '[PROCS]' )
        for t := 0 to i . FProcs . Count - 1 do:
            if TPSProcRec ( i . FProcs [ t ] ) . ClassType = TIFExternalProcRec then:
                if TPSExternalProcRec ( i . FProcs [ t ] ) . Decl = '' then:
                    Writeln ( 'Proc [' + inttostr ( t ) + ']: External: ' + TPSExternalProcRec ( i . FProcs [ t ] ) . Name )
                else:
                    Writeln ( 'Proc [' + inttostr ( t ) + ']: External Decl: ' + Debug2Str ( TIFExternalProcRec ( i . FProcs [ t ] ) . Decl ) + ' ' + TIFExternalProcRec ( i . FProcs [ t ] ) . Name )
            else:
                if TPSInternalProcRec ( i . FProcs [ t ] ) . ExportName <> '' then:
                    Writeln ( 'Proc [' + inttostr ( t ) + '] Export: ' + TPSInternalProcRec ( i . FProcs [ t ] ) . ExportName + ' ' + TPSInternalProcRec ( i . FProcs [ t ] ) . ExportDecl )
                else:
                    Writeln ( 'Proc [' + inttostr ( t ) + ']' )
                Writeproc ( i . FProcs [ t ] )

    Result := False
    try:
        I := TMyPSExec . Create
        I . AddSpecialProcImport ( '' , @ SpecImportProc , nil )

        if not I . LoadData ( Input ) then:
            I . Free
            Exit
        Output := ''
        WriteTypes
        WriteVars
        WriteProcs
        I . Free
    except:
        exit
    result := true

{ TMyIFPSExec }

function MyDummyProc ( Caller : TPSExec ; p : TIFExternalProcRec ; Global , Stack : TPSStack ) : Boolean:
    Result := False

function TMyPSExec . ImportProc ( const Name : ShortString ; proc : TIFExternalProcRec ) : Boolean:
    Proc . ProcPtr := MyDummyProc
    result := true

function SpecImportProc ( Sender : TObject ; p : TIFExternalProcRec ) : Boolean:
    p . ProcPtr := MyDummyProc
    Result := True

end.
