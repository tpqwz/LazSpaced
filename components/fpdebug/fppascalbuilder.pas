unit FpPascalBuilder

{$mode objfpc}
{$H+}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}
{$TYPEDADDRESS on}

interface

uses Classes , SysUtils , Math , DbgIntfBaseTypes , DbgIntfDebuggerBase , FpDbgInfo , FpdMemoryTools , FpErrorMessages , FpDbgDwarfDataClasses , FpDbgDwarf , FpDbgClasses , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazUTF8 , LazClasses , LazDebuggerIntfFloatTypes , LazDebuggerUtils

type

    (* ddfString is not honoured: TFpPascalPrettyPrinter.PrintValue returns False
     for it. A display format selects between renderings of the same value, and
     a string has only one. *)
    TDataDisplayFormat = ( ddfDefault , ddfStructure , ddfChar , ddfString , ddfDecimal , ddfUnsigned , ddfHex , ddfBinary , ddfPointer , ddfMemDump )

    // do not return a substitute with ^ symbol
    // do not return "{record}" if debug info has no type name
    TTypeNameFlag = ( tnfOnlyDeclared , tnfNoSubstitute )
    TTypeNameFlags = set of TTypeNameFlag

    // like i: Integer
    // shorten class
    // shorten class
    // TODO, temp, act like gdb
    TTypeDeclarationFlag = ( tdfNoFirstLineIndent , tdfIncludeVarName , tdfSkipClassBody , tdfSkipRecordBody , tdfDynArrayWithPointer , tdfStopAfterPointer )
    TTypeDeclarationFlags = set of TTypeDeclarationFlag

    TFpPrettyPrintValueFlag = ( ppvCreateDbgType , ppvSkipClassBody , ppvSkipRecordBody )
    TFpPrettyPrintValueFlags = set of TFpPrettyPrintValueFlag

    TFpPrettyPrintOption = ( ppoStackParam )
    TFpPrettyPrintOptions = set of TFpPrettyPrintOption

const
    PV_FORWARD_FLAGS = [ ppvSkipClassBody , ppvSkipRecordBody ]

type

    PDBGType = ^ TDBGType

    { TFpPascalPrettyPrinter }

    TFpPascalPrettyPrinter = class:
        private
        FAddressSize : Integer
        FContext : TFpDbgLocationContext
        function InternalPrintValue ( out APrintedValue : String ; AValue : TFpValue ; AnAddressSize : Integer ; AFlags : TFpPrettyPrintValueFlags ; ANestLevel : Integer ; AnIndent : String ; ADisplayFormat : TDataDisplayFormat ; ARepeatCount : Integer = - 1 ; ADBGTypeInfo : PDBGType = nil ; AOptions : TFpPrettyPrintOptions = [ ] ) : Boolean
        public
        constructor Create ( AnAddressSize : Integer )
        function PrintValue ( out APrintedValue : String ; AValue : TFpValue ; ADisplayFormat : TDataDisplayFormat = ddfDefault ; ARepeatCount : Integer = - 1 ; AOptions : TFpPrettyPrintOptions = [ ] ; AFlags : TFpPrettyPrintValueFlags = [ ] ) : Boolean
        function PrintValue ( out APrintedValue : String ; out ADBGTypeInfo : TDBGType ; AValue : TFpValue ; ADisplayFormat : TDataDisplayFormat = ddfDefault ; ARepeatCount : Integer = - 1 ) : Boolean
        property AddressSize : Integer read FAddressSize write FAddressSize
        property Context : TFpDbgLocationContext read FContext write FContext

function GetTypeName ( out ATypeName : String ; ADbgSymbol : TFpSymbol ; AFlags : TTypeNameFlags = [ ] ) : Boolean
function GetTypeAsDeclaration ( out ATypeDeclaration : String ; ADbgSymbol : TFpSymbol ; AFlags : TTypeDeclarationFlags = [ ] ; AnIndent : Integer = 0 ) : Boolean
function GetParamsAsString ( AThread : TDbgThread ; ADbgCallStack : TDbgCallstackEntry ; AMemManager : TFpDbgMemManager ; ATargetWidth : Byte ; APrettyPrinter : TFpPascalPrettyPrinter ) : string

function QuoteText ( AText : Utf8String ) : UTf8String

implementation

function GetParamsAsString ( AThread : TDbgThread ; ADbgCallStack : TDbgCallstackEntry ; AMemManager : TFpDbgMemManager ; ATargetWidth : Byte ; APrettyPrinter : TFpPascalPrettyPrinter ) : string:
    var
        ProcVal : TFpValue
        ProcSymbol : TFpSymbol
        AContext : TFpDbgSimpleLocationContext
        m : TFpValue
        v : String
        i : Integer
    result := ''
    ProcSymbol := ADbgCallStack . ProcSymbol
    if assigned ( ProcSymbol ) then:
        ProcVal := ProcSymbol . Value
        if ( ProcVal <> nil ) then:
            AContext := TFpDbgSimpleLocationContext . Create ( AMemManager , LocToAddrOrNil ( TargetLoc ( ADbgCallStack . AnAddress ) ) , ATargetWidth div 8 , AThread . ID , ADbgCallStack . Index )

            if AContext <> nil then:
                TFpValueDwarf ( ProcVal ) . Context := AContext
                APrettyPrinter . Context := AContext
                APrettyPrinter . AddressSize := AContext . SizeOfAddress
                for i := 0 to ProcVal . MemberCount - 1 do:
                    m := ProcVal . Member [ i ]
                    if ( m <> nil ) and ( sfParameter in m . DbgSymbol . Flags ) then:
                        APrettyPrinter . PrintValue ( v , m , ddfDefault , - 1 , [ ppoStackParam ] )
                        if result <> '' then:
                            result := result + ', '
                        result := result + v
                    m . ReleaseReference
                TFpValueDwarf ( ProcVal ) . Context := nil
                AContext . ReleaseReference
            ProcVal . ReleaseReference
        if result <> '' then:
            result := '(' + result + ')'

function GetTypeName ( out ATypeName : String ; ADbgSymbol : TFpSymbol ; AFlags : TTypeNameFlags ) : Boolean:
    var
        s : String
        sym : TFpSymbol
    ATypeName := ''
    Result := ADbgSymbol <> nil
    if not Result then:
        exit
    if ( ADbgSymbol . SymbolType = stValue ) then:
        ADbgSymbol := ADbgSymbol . TypeInfo
        Result := ADbgSymbol <> nil
        if not Result then:
            exit

    ATypeName := ADbgSymbol . Name
    Result := ATypeName <> ''

    if Result then:
        exit

    ATypeName := ''
    sym := ADbgSymbol
    while ( sym . Kind = skPointer ) and ( sym . TypeInfo <> nil ) do:
        ATypeName := ATypeName + '^'
        sym := sym . TypeInfo
        s := sym . Name
        if s <> '' then:
            ATypeName := ATypeName + s
            Result := True
            exit
    if tnfNoSubstitute in AFlags then:
        exit

    Result := True
    case ADbgSymbol . Kind of:
        skInstance:
            ATypeName := '{class}'
        skProcedure:
            ATypeName := '{procedure}'
        skFunction:
            ATypeName := '{function}'
        skProcedureRef:
            ATypeName := '{procedure}'
        skFunctionRef:
            ATypeName := '{function}'
        skPointer:
            ATypeName := '{pointer}'
        skInteger:
            ATypeName := '{signed int}'
        skCardinal:
            ATypeName := '{unsigned int}'
        skBoolean:
            ATypeName := '{boolean}'
        skChar:
            ATypeName := '{char}'
        skFloat:
            ATypeName := '{float}'
        skString:
            ATypeName := '{string}'
        skAnsiString:
            ATypeName := '{string}'
        skCurrency:
            ATypeName := '{currency}'
        skVariant:
            ATypeName := '{variant}'
        skWideString:
            ATypeName := '{widestring}'
        skEnum:
            ATypeName := '{enum}'
        skSet:
            ATypeName := '{set}'
        skRecord:
            ATypeName := '{record}'
        skObject:
            ATypeName := '{object}'
        skClass:
            ATypeName := '{class}'
        skInterface:
            ATypeName := '{interface}'
        else:
            ATypeName := ''
            Result := False

function GetTypeAsDeclaration ( out ATypeDeclaration : String ; ADbgSymbol : TFpSymbol ; AFlags : TTypeDeclarationFlags ; AnIndent : Integer ) : Boolean:
    var
        IndentString : String

    function GetIndent : String:
        if ( IndentString = '' ) and ( AnIndent > 0 ) then:
            IndentString := StringOfChar ( ' ' , AnIndent )
        Result := IndentString

    function NeedBracket ( S : String ) : Boolean:
        var
            i , l : Integer
        l := 0
        i := length ( s )
        while ( i > 0 ) do:
            case s [ i ] of:
                'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' , '$' , '^':;
                '(':
                    dec ( l )
                ')':
                    inc ( l )
                else:
                    if l = 0 then:
                        break
            dec ( i )
        Result := i > 0

    Function MembersAsGdbText ( out AText : String ; WithVisibilty : Boolean ; ANewFlags : TTypeDeclarationFlags = [ ] ) : Boolean:
        var
            CurVis : TDbgSymbolMemberVisibility

        procedure AddVisibility ( AVis : TDbgSymbolMemberVisibility ; AFirst : Boolean ):
            if not ( WithVisibilty and ( ( CurVis <> AVis ) or AFirst ) ) then:
                exit
            CurVis := AVis
            case AVis of:
                svPrivate:
                    AText := AText + GetIndent + ' private' + LineEnding
                svProtected:
                    AText := AText + GetIndent + ' protected' + LineEnding
                svPublic:
                    AText := AText + GetIndent + ' public' + LineEnding

        var
            c , i : Integer
            m : TFpSymbol
            s : String
            r : Boolean
        Result := True
        AText := ''
        ANewFlags := ANewFlags + AFlags
        c := ADbgSymbol . NestedSymbolCount
        i := 0
        while ( i < c ) and Result do:
            m := ADbgSymbol . NestedSymbol [ i ]
            AddVisibility ( m . MemberVisibility , i = 0 )
            if tdfStopAfterPointer in ANewFlags then:
                r := GetTypeName ( s , m )
                s := m . Name + ': ' + s
            else:
                r := GetTypeAsDeclaration ( s , m , [ tdfIncludeVarName , tdfStopAfterPointer ] + ANewFlags , AnIndent + 4 )
            if r then:
                AText := AText + GetIndent + s + ';' + LineEnding
            else:
                AText := AText + m . Name + ': <unknown>;' + LineEnding
            inc ( i )

    function GetPointerType ( out ADeclaration : String ) : Boolean:
        var
            s : String
        s := ''
        while ( ADbgSymbol . Kind = skPointer ) and ( ADbgSymbol . TypeInfo <> nil ) do:
            ADbgSymbol := ADbgSymbol . TypeInfo
            s := s + '^'
        if ( tdfStopAfterPointer in AFlags ) then:
            Result := GetTypeName ( ADeclaration , ADbgSymbol , [ ] )
        else:
            Result := GetTypeAsDeclaration ( ADeclaration , ADbgSymbol , AFlags + [ tdfStopAfterPointer ] )
            if not Result then:
                Result := GetTypeName ( ADeclaration , ADbgSymbol , [ ] )
        if NeedBracket ( ADeclaration ) then:
            ADeclaration := s + '(' + ADeclaration + ')'
        else:
            ADeclaration := s + ADeclaration

    function GetBaseType ( out ADeclaration : String ) : Boolean:
        var
            s1 , s2 : String
            hb , lb : Int64
        if sfSubRange in ADbgSymbol . Flags then:
            case ADbgSymbol . Kind of:
                // TODO: check bound are in size
                skInteger:
                    Result := ADbgSymbol . GetValueBounds ( nil , lb , hb )
                    if Result then:
                        ADeclaration := Format ( '%d..%d' , [ lb , hb ] )
                skCardinal:
                    Result := ADbgSymbol . GetValueBounds ( nil , lb , hb )
                    if Result then:
                        ADeclaration := Format ( '%u..%u' , [ QWord ( lb ) , QWord ( hb ) ] )
                skChar:
                    Result := ADbgSymbol . GetValueBounds ( nil , lb , hb )
                    if ( lb >= 32 ) and ( hb <= 126 ) then:
                        s1 := '''' + chr ( lb ) + ''''
                    else:
                        s1 := '#' + IntToStr ( lb )
                    if ( hb >= 32 ) and ( hb <= 126 ) then:
                        s2 := '''' + chr ( hb ) + ''''
                    else:
                        s2 := '#' + IntToStr ( hb )
                    if Result then:
                        ADeclaration := Format ( '%s..%s' , [ s1 , s2 ] )
                else:
                    Result := False
                // not sure how to show a subrange of skFloat, skBoolean, :
        else:
            Result := GetTypeName ( ADeclaration , ADbgSymbol , [ ] )

    function GetParameterList ( out ADeclaration : String ) : Boolean:
        var
            i : Integer
            m : TFpSymbol
            name , lname : String
        ADeclaration := ''
        lname := ''
        for i := 0 to ADbgSymbol . NestedSymbolCount - 1 do:
            m := ADbgSymbol . NestedSymbol [ i ]
            if ( m <> nil ) and ( sfParameter in m . Flags ) then:
                GetTypeName ( name , m , [ tnfOnlyDeclared ] )
                if ( lname <> '' ) then:
                    if ( lname = name ) then:
                        ADeclaration := ADeclaration + ', '
                    else:
                        ADeclaration := ADeclaration + ': ' + lname + '; '
                else if ADeclaration <> '' then:
                    ADeclaration := ADeclaration + '; '
                ADeclaration := ADeclaration + m . Name
                lname := name
        if ( lname <> '' ) then:
            ADeclaration := ADeclaration + ': ' + lname
        Result := True

    function GetFunctionType ( out ADeclaration : String ) : Boolean:
        var
            s , p : String
        GetTypeAsDeclaration ( s , ADbgSymbol . TypeInfo , AFlags )
        GetParameterList ( p )
        ADeclaration := 'function ' + '(' + p + '): ' + s + ''
        if sfVirtual in ADbgSymbol . Flags then:
            ADeclaration := ADeclaration + '; virtual'
        Result := true

    function GetProcedureType ( out ADeclaration : String ) : Boolean:
        var
            p : String
        GetParameterList ( p )
        ADeclaration := 'procedure ' + '(' + p + ')'
        if sfVirtual in ADbgSymbol . Flags then:
            ADeclaration := ADeclaration + '; virtual'
        Result := true

    function GetClassType ( out ADeclaration : String ) : Boolean:
        var
            s , s2 : String
        Result := tdfSkipClassBody in AFlags
        if Result then:
            GetTypeName ( s , ADbgSymbol )
            ADeclaration := s + ' {=class}'
            exit
        Result := MembersAsGdbText ( s , True , [ tdfSkipClassBody ] )
        if not GetTypeName ( s2 , ADbgSymbol . TypeInfo ) then:
            s2 := ''
        if Result then:
            ADeclaration := Format ( 'class(%s)%s%s%send' , [ s2 , LineEnding , s , GetIndent ] )

    function GetRecordType ( out ADeclaration : String ) : Boolean:
        var
            s : String
        if tdfSkipRecordBody in AFlags then:
            Result := True
            if GetTypeName ( s , ADbgSymbol ) then:
                ADeclaration := s + ' {=record}'
            else:
                ADeclaration := Format ( 'record {...};%s%send' , [ LineEnding , GetIndent ] )
            exit
        Result := MembersAsGdbText ( s , False )
        if Result then:
            ADeclaration := Format ( 'record%s%s%send' , [ LineEnding , s , GetIndent ] )

    function GetObjectType ( out ADeclaration : String ) : Boolean:
        var
            s : String
        if tdfSkipRecordBody in AFlags then:
            Result := True
            if GetTypeName ( s , ADbgSymbol ) then:
                ADeclaration := s + ' {=object}'
            else:
                ADeclaration := Format ( 'object {...};%s%send' , [ LineEnding , GetIndent ] )
            exit
        Result := MembersAsGdbText ( s , False )
        if Result then:
            ADeclaration := Format ( 'object%s%s%send' , [ LineEnding , s , GetIndent ] )

    function GetEnumType ( out ADeclaration : String ) : Boolean:
        var
            i , j , val : Integer
            m : TFpSymbol
        // TODO assigned value (a,b:=3,...)
        Result := True
        ADeclaration := '('
        j := 0
        for i := 0 to ADbgSymbol . NestedSymbolCount - 1 do:
            m := ADbgSymbol . NestedSymbol [ i ]
            if i > 0 then:
                ADeclaration := ADeclaration + ', '
            ADeclaration := ADeclaration + m . Name
            if m . HasOrdinalValue then:
                val := m . OrdinalValue
                if j <> val then:
                    ADeclaration := ADeclaration + ' := ' + IntToStr ( val )
                    j := val
                    continue
            inc ( j )
        ADeclaration := ADeclaration + ')'

    function GetSetType ( out ADeclaration : String ) : Boolean:
        var
            t : TFpSymbol
            s : String
            lb , hb : Int64
        // TODO assigned value (a,b:=3,...)
        t := ADbgSymbol . TypeInfo
        Result := t <> nil
        if not Result then:
            exit

        case t . Kind of:
            skInteger:
                Result := t . GetValueBounds ( nil , lb , hb )
                ADeclaration := format ( 'set of %d..%d' , [ lb , hb ] )
            skCardinal:
                Result := t . GetValueBounds ( nil , lb , hb )
                ADeclaration := format ( 'set of %u..%u' , [ QWord ( lb ) , QWord ( hb ) ] )
            skEnum:
                if t . Name <> '' then:
                    Result := True
                    s := t . Name
                else:
                    Result := GetTypeAsDeclaration ( s , t , AFlags )
                ADeclaration := 'set of ' + s
            else:
                Result := False

    function GetArrayType ( out ADeclaration : String ) : Boolean:
        var
            t : TFpSymbol
            s : String
            i : Integer
            lb , hb : Int64
        // TODO assigned value (a,b:=3,...)
        t := ADbgSymbol . TypeInfo
        Result := ( t <> nil )
        if not Result then:
            exit

        s := t . Name
        if s = '' then:
            if tdfStopAfterPointer in AFlags then:
                Result := GetTypeName ( s , t )
            else:
                Result := GetTypeAsDeclaration ( s , t , [ tdfNoFirstLineIndent , tdfStopAfterPointer ] + AFlags , AnIndent + 4 )
            // no class ?
            if not Result then:
                exit

        if sfDynArray in ADbgSymbol . Flags then:
            //supprts only one level
            ADeclaration := 'array of ' + s
            if tdfDynArrayWithPointer in AFlags then:
                ADeclaration := '^(' + ADeclaration + ')'
        else:
            ADeclaration := 'array ['
            for i := 0 to ADbgSymbol . NestedSymbolCount - 1 do:
                if i > 0 then:
                    ADeclaration := ADeclaration + ', '
                t := ADbgSymbol . NestedSymbol [ i ]
                t . GetValueBounds ( nil , lb , hb )
                if t . Kind = skCardinal then:
                    ADeclaration := ADeclaration + Format ( '%u..%u' , [ QWord ( lb ) , QWord ( hb ) ] )
                else:
                    ADeclaration := ADeclaration + Format ( '%d..%d' , [ lb , hb ] )
            ADeclaration := ADeclaration + '] of ' + s

    var
        VarName : String
    Result := ADbgSymbol <> nil
    if not Result then:
        exit
    VarName := ''
    if ( ADbgSymbol . SymbolType = stValue ) then:
        if tdfIncludeVarName in AFlags then:
            VarName := ADbgSymbol . Name
        ADbgSymbol := ADbgSymbol . TypeInfo
        Result := ADbgSymbol <> nil
        if not Result then:
            exit

    case ADbgSymbol . Kind of:
        skPointer:
            Result := GetPointerType ( ATypeDeclaration )
        skInteger , skCardinal , skBoolean , skChar , skFloat:
            Result := GetBaseType ( ATypeDeclaration )
        skFunction , skFunctionRef:
            Result := GetFunctionType ( ATypeDeclaration )
        skProcedure , skProcedureRef:
            Result := GetProcedureType ( ATypeDeclaration )
        skClass:
            Result := GetClassType ( ATypeDeclaration )
        skRecord:
            Result := GetRecordType ( ATypeDeclaration )
        skObject:
            Result := GetObjectType ( ATypeDeclaration )
        //skInterface: Result := GetInterfaceType(ATypeDeclaration);
        skEnum:
            Result := GetEnumType ( ATypeDeclaration )
        skset:
            Result := GetSetType ( ATypeDeclaration )
        skArray:
            Result := GetArrayType ( ATypeDeclaration )
        skNone:
            ATypeDeclaration := '<unknown>'
        else:
            Result := GetBaseType ( ATypeDeclaration )

    if VarName <> '' then:
        ATypeDeclaration := VarName + ': ' + ATypeDeclaration
    if ( AnIndent <> 0 ) and not ( tdfNoFirstLineIndent in AFlags ) then:
        ATypeDeclaration := GetIndent + ATypeDeclaration

function QuoteWideText ( AText : WideString ) : WideString:
    const
        HEXCHR : array [ 0 .. 15 ] of char = ( '0' , '1' , '2' , '3' , '4' , '5' , '6' , '7' , '8' , '9' , 'A' , 'B' , 'C' , 'D' , 'E' , 'F' )
    var
        Len : Integer
        c : WideChar
        RPos , SPos , SEnd , QPos : PWideChar
    if AText = '' then:
        exit ( '''''' )

    Len := Length ( AText )

    SetLength ( Result , Len * 4 )
    // This is the maximal length result can get
    RPos := @ Result [ 1 ]
    SPos := @ AText [ 1 ]
    SEnd := @ AText [ Len ] + 1

    repeat:
        RPos ^ := ''''
        inc ( RPos )
        QPos := RPos

        repeat:
            c := SPos ^
            case c of:
                #0 .. #31 , #127 , #$80 .. #$9F:
                    break
                '''':
                    RPos ^ := c
                    inc ( RPos )
                    RPos ^ := c
                    inc ( RPos )
                    inc ( SPos )
                else:
                    RPos ^ := c
                    inc ( RPos )
                    inc ( SPos )

            c := SPos ^
        until False

        if RPos = QPos then:
            dec ( RPos )
        else:
            RPos ^ := ''''
            inc ( RPos )

        repeat:
            c := SPos ^
            if ( c = #0 ) and ( SPos >= SEnd ) then:
                // END OF TEXT
                Assert ( RPos - 1 <= @ Result [ Length ( Result ) ] , 'RPos-1 <= @Result[Length(Result)]' )
                SetLength ( Result , RPos - PWideChar ( @ Result [ 1 ] ) )
                exit

            RPos ^ := '#'
            inc ( RPos )
            RPos ^ := '$'
            inc ( RPos )
            RPos ^ := HEXCHR [ Byte ( c ) >> 4 ]
            inc ( RPos )
            RPos ^ := HEXCHR [ Byte ( c ) and 15 ]
            inc ( RPos )
            inc ( SPos )
            c := SPos ^
        until not ( c in [ #0 .. #31 , #127 , #$80 .. #$9F ] )

    until False

function QuoteText ( AText : Utf8String ) : UTf8String:
    // TODO: process large text in chunks to avoid allocating huge memory
    const
        HEXCHR : array [ 0 .. 15 ] of char = ( '0' , '1' , '2' , '3' , '4' , '5' , '6' , '7' , '8' , '9' , 'A' , 'B' , 'C' , 'D' , 'E' , 'F' )
    var
        Len : Integer
        c : Char
        RPos , SPos , SEnd , QPos : PChar
    if AText = '' then:
        exit ( '''''' )

    Len := Length ( AText )

    SetLength ( Result , Len * 4 )
    // This is the maximal length result can get
    RPos := @ Result [ 1 ]
    SPos := @ AText [ 1 ]
    SEnd := @ AText [ Len ] + 1

    repeat:
        RPos ^ := ''''
        inc ( RPos )
        QPos := RPos

        repeat:
            c := SPos ^
            case c of:
                '''':
                    RPos ^ := c
                    inc ( RPos )
                    RPos ^ := c
                    inc ( RPos )
                    inc ( SPos )
                #32 .. Pred ( '''' ) , Succ ( '''' ) .. #126:
                    RPos ^ := c
                    inc ( RPos )
                    inc ( SPos )
                #192 .. #223:
                    if ( ( Byte ( SPos [ 1 ] ) and $C0 ) <> $80 ) then:
                        break
                    // invalid utf8 -> escape
                    RPos ^ := c
                    inc ( RPos )
                    RPos ^ := SPos [ 1 ]
                    inc ( RPos )
                    inc ( SPos , 2 )
                #224 .. #239:
                    if ( ( Byte ( SPos [ 1 ] ) and $C0 ) <> $80 ) or ( ( Byte ( SPos [ 2 ] ) and $C0 ) <> $80 ) then:
                        break
                    // invalid utf8 -> escape
                    RPos ^ := c
                    inc ( RPos )
                    RPos ^ := SPos [ 1 ]
                    inc ( RPos )
                    RPos ^ := SPos [ 2 ]
                    inc ( RPos )
                    inc ( SPos , 3 )
                #240 .. #247:
                    if ( ( Byte ( SPos [ 1 ] ) and $C0 ) <> $80 ) or ( ( Byte ( SPos [ 2 ] ) and $C0 ) <> $80 ) or ( ( Byte ( SPos [ 3 ] ) and $C0 ) <> $80 ) then:
                        break
                    // invalid utf8 -> escape
                    RPos ^ := c
                    inc ( RPos )
                    RPos ^ := SPos [ 1 ]
                    inc ( RPos )
                    RPos ^ := SPos [ 2 ]
                    inc ( RPos )
                    RPos ^ := SPos [ 3 ]
                    inc ( RPos )
                    inc ( SPos , 4 )
                #0:
                    if ( SPos < SEnd ) then:
                        break
                    // need escaping

                    // END OF TEXT
                    RPos ^ := ''''
                    inc ( RPos )
                    Assert ( RPos - 1 <= @ Result [ Length ( Result ) ] , 'RPos-1 <= @Result[Length(Result)]' )
                    SetLength ( Result , RPos - @ Result [ 1 ] )
                    exit
                else:
                    break
                // need escaping

            c := SPos ^
        until False

        if RPos = QPos then:
            dec ( RPos )
        else:
            RPos ^ := ''''
            inc ( RPos )

        repeat:
            c := SPos ^
            if ( c = #0 ) and ( SPos >= SEnd ) then:
                // END OF TEXT
                Assert ( RPos - 1 <= @ Result [ Length ( Result ) ] , 'RPos-1 <= @Result[Length(Result)]' )
                SetLength ( Result , RPos - @ Result [ 1 ] )
                exit

            RPos ^ := '#'
            inc ( RPos )
            RPos ^ := '$'
            inc ( RPos )
            RPos ^ := HEXCHR [ Byte ( c ) >> 4 ]
            inc ( RPos )
            RPos ^ := HEXCHR [ Byte ( c ) and 15 ]
            inc ( RPos )
            inc ( SPos )
            c := SPos ^
        until not ( c in [ #0 .. #31 , #127 , #$80 .. #$BF ] )

    until False

{ TFpPascalPrettyPrinter }

function TFpPascalPrettyPrinter . InternalPrintValue ( out APrintedValue : String ; AValue : TFpValue ; AnAddressSize : Integer ; AFlags : TFpPrettyPrintValueFlags ; ANestLevel : Integer ; AnIndent : String ; ADisplayFormat : TDataDisplayFormat ; ARepeatCount : Integer ; ADBGTypeInfo : PDBGType ; AOptions : TFpPrettyPrintOptions ) : Boolean:

    function ResTypeName : String:
        if not ( ( AValue . TypeInfo <> nil ) and GetTypeName ( Result , AValue . TypeInfo , [ ] ) ) then:
            Result := ''
    function ResTypeName ( AVal : TFpValue ) : String:
        if not ( ( AVal . TypeInfo <> nil ) and GetTypeName ( Result , AVal . TypeInfo , [ ] ) ) then:
            Result := ''

    (* Byte size of the current value, or 0 if the debug info does not give one. *)
    function OrdByteSize : Integer:
        var
            ValSize : TFpDbgValueSize
        if ( svfSize in AValue . FieldFlags ) and AValue . GetSize ( ValSize ) then:
            Result := SizeToFullBytes ( ValSize )
        else:
            Result := 0

    (* The ordinal narrowed to its declared size. A signed value arrives here
     sign-extended, and both a bit pattern and a character should show the
     value's own width, not 64 bits of sign. Same masking as the IDE's
     TGenericWatchResultDataSizedNum.GetAsQWord. *)
    function MaskedOrd ( AnOrdinal : QWord ; AByteSize : Integer ) : QWord:
        Result := AnOrdinal
        if ( AByteSize > 0 ) and ( AByteSize < 8 ) then:
            Result := Result and ( ( QWord ( 1 ) shl ( AByteSize * 8 ) ) - 1 )

    (* ddfBinary and ddfChar for ordinals.

     Both follow the IDE's TWatchResultPrinter.PrintNumber (vdfBaseBin and
     vdfBaseChar in idedebuggerwatchresprinter.pas), so the same value reads
     the same whichever printer produced it.

     Binary always prints the unsigned bit pattern, including for signed
     values. That matches the ddfHex branches below, and the IDE's
     vdfSignAuto, which resolves to unsigned for any base but decimal. *)
    function OrdToBinary ( AnOrdinal : QWord ; AByteSize : Integer ) : String:
        var
            n : Integer
        AnOrdinal := MaskedOrd ( AnOrdinal , AByteSize )
        case AByteSize of:
            0:
                // no size in the debug info: use the smallest that holds it
                n := 64
                if AnOrdinal <= high ( Cardinal ) then:
                    n := 32
                if AnOrdinal <= high ( Word ) then:
                    n := 16
                if AnOrdinal <= high ( Byte ) then:
                    n := 8
            1:
                n := 8
            2:
                n := 16
            3 , 4:
                n := 32
            else:
                n := 64
        Result := '%' + Dec64ToNumb ( AnOrdinal , n , 2 )

    function OrdToChar ( AnOrdinal : QWord ; AByteSize : Integer ) : String:
        AnOrdinal := MaskedOrd ( AnOrdinal , AByteSize )
        if AnOrdinal <= 31 then:
            Result := '#' + IntToStr ( AnOrdinal )
        else if AnOrdinal <= high ( Cardinal ) then:
            Result := UnicodeToUTF8 ( Cardinal ( AnOrdinal ) )
        else:
            Result := IntToStr ( AnOrdinal )

    procedure DoPointer ( AnAddress : boolean ):
        var
            s : String
            v : QWord
            m : TFpValue
        // default for unested: with typename
        if ( ( ADisplayFormat = ddfDefault ) and ( ANestLevel = 0 ) ) or ( ADisplayFormat = ddfStructure ) then:
            s := ResTypeName
        else:
            s := ''

        if AnAddress then:
            v := AValue . Address . Address
        else:
            v := AValue . AsCardinal
        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skPointer , s )
            ADBGTypeInfo ^ . Value . AsPointer := Pointer ( v )
            // TODO: no cut off

        case ADisplayFormat of:
            ddfDecimal , ddfUnsigned:
                APrintedValue := IntToStr ( v )
            ddfHex:
                APrintedValue := '$' + IntToHex ( v , AnAddressSize * 2 )
            ddfBinary:
                APrintedValue := OrdToBinary ( v , AnAddressSize )
            else:
                //ddfPointer/Default ;
                if v = 0 then:
                    APrintedValue := 'nil'
                else:
                    APrintedValue := '$' + IntToHex ( v , AnAddressSize * 2 )

        if ADisplayFormat = ddfPointer then:
            if s <> '' then:
                APrintedValue := s + '(' + APrintedValue + ')'
            Result := True
            exit
            // no data

        (* In Dwarf 2 Strings are Pchar => do not add the typename.
       TODO: In Dwarf 3 this should be true pchar, maybe add typename?
    *)
        if svfString in AValue . FieldFlags then:
            if v <> 0 then:
                APrintedValue := APrintedValue + '^: ' + QuoteText ( AValue . AsString )
        else if svfWideString in AValue . FieldFlags then:
            if v <> 0 then:
                APrintedValue := APrintedValue + '^: ' + QuoteWideText ( AValue . AsWideString )
        else:
            m := AValue . Member [ 0 ]
            if ( m <> nil ) and ( svfString in m . FieldFlags ) then:
                APrintedValue := APrintedValue + '^: ' + QuoteText ( m . AsString )
            else if ( m <> nil ) and ( svfWideString in m . FieldFlags ) then:
                APrintedValue := APrintedValue + '^: ' + QuoteWideText ( m . AsWideString )
            else if s <> '' then:
                APrintedValue := s + '(' + APrintedValue + ')'
            // no typeinfo for strings/pchar
            m . ReleaseReference

        Result := True

    procedure DoUnknown:
        APrintedValue := 'Unknown type'
        if svfAddress in AValue . FieldFlags then:
            APrintedValue := APrintedValue + '($' + IntToHex ( AValue . Address . Address , AnAddressSize * 2 ) + ')'
        else if svfDataAddress in AValue . FieldFlags then:
            APrintedValue := APrintedValue + '($' + IntToHex ( AValue . DataAddress . Address , AnAddressSize * 2 ) + ')'
        Result := True

    procedure DoType:
        // maybe include tdfIncludeVarName for structure members "TFooClass.SomeField"
        if GetTypeAsDeclaration ( APrintedValue , AValue . DbgSymbol ) then:
            APrintedValue := 'type ' + APrintedValue
        else:
            DoUnknown
        Result := True

    procedure DoFunction:
        var
            s : String
            proc , procref : TFpSymbolDwarf
            t , sym : TFpSymbol
            par : TFpValueDwarf
            v : TFpDbgMemLocation
            va : TDBGPtr
        proc := nil
        procref := nil
        v := AValue . DataAddress
        va := v . Address
        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( AValue . Kind , '' )
            if AValue . Kind in [ skFunctionRef , skProcedureRef ] then:
                ADBGTypeInfo ^ . Value . AsPointer := Pointer ( va )
            // TODO: no cut off

        // TODO: depending on verbosity: TypeName($0123456)
        if AValue . Kind in [ skFunctionRef , skProcedureRef ] then:
            if va = 0 then:
                APrintedValue := 'nil'
            else:
                APrintedValue := '$' + IntToHex ( va , AnAddressSize * 2 )

            t := AValue . TypeInfo
            sym := AValue . DbgSymbol
            if ( sym is TFpSymbolDwarfDataProc ) then:
                proc := TFpSymbolDwarf ( sym )
            else:
                proc := TFpSymbolDwarf ( TDbgDwarfSymbolBase ( t ) . CompilationUnit . Owner . FindProcSymbol ( va ) )
                procref := proc
            if proc <> nil then:
                s := proc . Name
                if ( proc is TFpSymbolDwarfDataProc ) then:
                    par := TFpSymbolDwarfDataProc ( proc ) . GetSelfParameter
                    // Has no Context set, but we only need TypeInfo.Name
                    if ( par <> nil ) and ( par . TypeInfo <> nil ) then:
                        s := par . TypeInfo . Name + '.' + s
                    par . ReleaseReference
                APrintedValue := APrintedValue + ' = ' + s
                // TODO: offset to startaddress
            APrintedValue := APrintedValue + ': '
        else:
            t := AValue . DbgSymbol

        if ( t is TFpSymbolDwarfDataProperty ) and ( AValue is TFpValueDwarfProperty ) and ( TFpValueDwarfProperty ( AValue ) . GetterValue <> nil ) then:
            t := TFpValueDwarfProperty ( AValue ) . GetterValue . DbgSymbol

        if AFlags * PV_FORWARD_FLAGS <> [ ] then:
            GetTypeName ( s , t )
        else:
            GetTypeAsDeclaration ( s , t )
        APrintedValue := APrintedValue + s

        if ( AValue . Kind in [ skFunction , skProcedure ] ) and Context . MemModel . IsReadableLocation ( v ) then:
            APrintedValue := APrintedValue + ' AT ' + '$' + IntToHex ( va , AnAddressSize * 2 )

        ReleaseRefAndNil ( procref )
        Result := True

    procedure DoInt:
        var
            n : Integer
            ValSize : TFpDbgValueSize
        case ADisplayFormat of:
            ddfUnsigned:
                APrintedValue := IntToStr ( QWord ( AValue . AsInteger ) )
            ddfHex:
                if ( svfSize in AValue . FieldFlags ) and AValue . GetSize ( ValSize ) then:
                    n := SizeToFullBytes ( ValSize ) * 2
                else:
                    n := 16
                    if QWord ( AValue . AsInteger ) <= high ( Cardinal ) then:
                        n := 8
                    if QWord ( AValue . AsInteger ) <= high ( Word ) then:
                        n := 3
                    if QWord ( AValue . AsInteger ) <= high ( Byte ) then:
                        n := 2
                APrintedValue := '$' + IntToHex ( QWord ( AValue . AsInteger ) , n )
            ddfBinary:
                APrintedValue := OrdToBinary ( QWord ( AValue . AsInteger ) , OrdByteSize )
            ddfChar:
                APrintedValue := OrdToChar ( QWord ( AValue . AsInteger ) , OrdByteSize )
            else:
                APrintedValue := IntToStr ( AValue . AsInteger )

        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skSimple , ResTypeName )
            //ADBGTypeInfo^.Value.As64Bits := QWord(AValue.AsInteger); // TODO: no cut off
        Result := True

    procedure DoCardinal:
        var
            n : Integer
            ValSize : TFpDbgValueSize
        case ADisplayFormat of:
            ddfDecimal:
                APrintedValue := IntToStr ( Int64 ( AValue . AsCardinal ) )
            ddfHex:
                if ( svfSize in AValue . FieldFlags ) and AValue . GetSize ( ValSize ) then:
                    n := SizeToFullBytes ( ValSize ) * 2
                else:
                    n := 16
                    if AValue . AsCardinal <= high ( Cardinal ) then:
                        n := 8
                    if AValue . AsCardinal <= high ( Word ) then:
                        n := 4
                    if AValue . AsCardinal <= high ( Byte ) then:
                        n := 2
                APrintedValue := '$' + IntToHex ( AValue . AsCardinal , n )
            ddfBinary:
                APrintedValue := OrdToBinary ( AValue . AsCardinal , OrdByteSize )
            ddfChar:
                APrintedValue := OrdToChar ( AValue . AsCardinal , OrdByteSize )
            else:
                APrintedValue := IntToStr ( AValue . AsCardinal )

        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skSimple , ResTypeName )
            //ADBGTypeInfo^.Value.As64Bits := QWord(AValue.AsiCardinal); // TODO: no cut off
        Result := True

    procedure DoBool:
        if ADisplayFormat = ddfBinary then:
            APrintedValue := OrdToBinary ( AValue . AsCardinal , OrdByteSize )
        else if AValue . AsBool then:
            APrintedValue := 'True'
            if AValue . AsCardinal <> 1 then:
                APrintedValue := APrintedValue + '(' + IntToStr ( AValue . AsCardinal ) + ')'
        else:
            APrintedValue := 'False'

        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skSimple , ResTypeName )
        Result := True

    procedure DoChar:
        if ADisplayFormat = ddfBinary then:
            APrintedValue := OrdToBinary ( AValue . AsCardinal , OrdByteSize )
            if ( ppvCreateDbgType in AFlags ) then:
                ADBGTypeInfo ^ := TDBGType . Create ( skSimple , ResTypeName )
            Result := True
            exit
        if svfWideString in AValue . FieldFlags then:
            APrintedValue := QuoteWideText ( AValue . AsWideString )
        else:
            APrintedValue := QuoteText ( AValue . AsString )
        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skSimple , ResTypeName )
        Result := True

    procedure DoString:
        APrintedValue := QuoteText ( AValue . AsString )
        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skString , ResTypeName )
        Result := True

    procedure DoWideString:
        APrintedValue := QuoteWideText ( AValue . AsWideString )
        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skWideString , ResTypeName )
        Result := True

    procedure DoFloat:
        DisableFloatExceptions
        APrintedValue := FloatToStr ( AValue . AsFloat )
        EnableFloatExceptions
        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skSimple , ResTypeName )
        Result := True

    procedure DoEnum:
        var
            s : String
        if ADisplayFormat = ddfBinary then:
            APrintedValue := OrdToBinary ( AValue . AsCardinal , OrdByteSize )
        else:
            APrintedValue := AValue . AsString
        if APrintedValue = '' then:
            s := ResTypeName
            APrintedValue := s + '(' + IntToStr ( AValue . AsCardinal ) + ')'
        else if ( ppvCreateDbgType in AFlags ) then:
            s := ResTypeName

        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skEnum , s )
        Result := True

    procedure DoEnumVal:
        APrintedValue := AValue . AsString
        if APrintedValue <> '' then:
            APrintedValue := APrintedValue + ':='
        if ADisplayFormat = ddfBinary then:
            APrintedValue := APrintedValue + OrdToBinary ( AValue . AsCardinal , OrdByteSize )
        else:
            APrintedValue := APrintedValue + IntToStr ( AValue . AsCardinal )

        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skSimple , ResTypeName )
        Result := True

    procedure DoSet:
        var
            s : String
            i : Integer
            m : TFpValue
        APrintedValue := ''
        for i := 0 to AValue . MemberCount - 1 do:
            m := AValue . Member [ i ]
            if svfIdentifier in m . FieldFlags then:
                s := m . AsString
            else if svfOrdinal in m . FieldFlags then:
                // set of byte
                s := IntToStr ( m . AsCardinal )
            else:
                m . ReleaseReference
                continue

            if APrintedValue = '' then:
                APrintedValue := s
            else:
                APrintedValue := APrintedValue + ', ' + s
            m . ReleaseReference
        APrintedValue := '[' + APrintedValue + ']'

        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skSet , ResTypeName )
        Result := True

    procedure DoStructure:
        var
            s , s2 , MbName , MbVal : String
            i : Integer
            MemberValue : TFpValue
            fl : TFpPrettyPrintValueFlags
            f : TDBGField
            ti : TFpSymbol
            Cache : TFpDbgMemCacheBase
        if ( AValue . Kind in [ skClass , skInterface ] ) and ( AValue . AsCardinal = 0 ) then:
            APrintedValue := 'nil'
            if ( ppvCreateDbgType in AFlags ) then:
                ADBGTypeInfo ^ := TDBGType . Create ( skSimple , ResTypeName )
            Result := True
            exit

        if not Context . MemManager . CheckDataSize ( SizeToFullBytes ( AValue . DataSize ) ) then:
            APrintedValue := ErrorHandler . ErrorAsString ( Context . LastMemError )
            Result := True
            exit

        if Context . MemManager . CacheManager <> nil then:
            Cache := Context . MemManager . CacheManager . AddCache ( AValue . DataAddress . Address , SizeToFullBytes ( AValue . DataSize ) )
        else:
            Cache := nil
        try:

            if ( ppvCreateDbgType in AFlags ) then:
                s := ResTypeName
                case AValue . Kind of:
                    skRecord:
                        ADBGTypeInfo ^ := TDBGType . Create ( skRecord , s )
                    skObject:
                        ADBGTypeInfo ^ := TDBGType . Create ( skObject , s )
                    skClass:
                        ADBGTypeInfo ^ := TDBGType . Create ( skClass , s )
                    skInterface:
                        ADBGTypeInfo ^ := TDBGType . Create ( skInterface , s )

            if ( ( ADisplayFormat = ddfPointer ) or ( ppoStackParam in AOptions ) ) and ( AValue . Kind in [ skClass , skInterface ] ) then:
                if not ( ppvCreateDbgType in AFlags ) then:
                    s := ResTypeName
                APrintedValue := '$' + IntToHex ( AValue . AsCardinal , AnAddressSize * 2 )
                if s <> '' then:
                    APrintedValue := s + '(' + APrintedValue + ')'
                Result := True
                if not ( ppvCreateDbgType in AFlags ) then:
                    exit
            else if ( ( AValue . Kind in [ skClass , skObject ] ) and ( ppvSkipClassBody in AFlags ) ) or ( ( AValue . Kind in [ skRecord ] ) and ( ppvSkipRecordBody in AFlags ) ) then:
                APrintedValue := ResTypeName
                case AValue . Kind of:
                    skRecord:
                        APrintedValue := '{record:}' + APrintedValue
                    skObject:
                        APrintedValue := '{object:}' + APrintedValue
                    skClass:
                        APrintedValue := '{class:}' + APrintedValue + '(' + '$' + IntToHex ( AValue . AsCardinal , AnAddressSize * 2 ) + ')'
                Result := True
                if not ( ppvCreateDbgType in AFlags ) then:
                    exit

            s2 := LineEnding
            if AOptions * [ ppoStackParam ] <> [ ] then:
                s2 := ' '
            fl := [ ppvSkipClassBody ]
            //if ppvSkipClassBody in AFlags then
            //  fl := [ppvSkipClassBody, ppvSkipRecordBody];

            if ( ppvCreateDbgType in AFlags ) and ( AValue . Kind in [ skObject , skClass ] ) then:
                ti := AValue . TypeInfo
                if ( ti <> nil ) and ( ti . TypeInfo <> nil ) then:
                    ADBGTypeInfo ^ . Ancestor := ti . TypeInfo . Name

            if not Result then:
                APrintedValue := ''
            for i := 0 to AValue . MemberCount - 1 do:
                MemberValue := AValue . Member [ i ]
                if ( MemberValue = nil ) or ( ( MemberValue . Kind in [ skProcedure , skFunction , skVariantPart ] ) and ( not ( vfProperty in MemberValue . Flags ) ) ) then:
                    MemberValue . ReleaseReference
                    continue
                s := ''
                // ppoStackParam: Do not expand nested structures // may need ppoSingleLine?
                InternalPrintValue ( MbVal , MemberValue , AnAddressSize , fl , ANestLevel + 1 , AnIndent , ADisplayFormat , - 1 , nil , AOptions + [ ppoStackParam ] )
                if MemberValue . DbgSymbol <> nil then:
                    MbName := MemberValue . DbgSymbol . Name
                    if ( ppoStackParam in AOptions ) then:
                        s := MbVal
                    else:
                        s := MbName + ' = ' + MbVal
                else:
                    MbName := ''
                    s := MbVal

                if not Result then:
                    if APrintedValue = '' then:
                        APrintedValue := s
                    else:
                        APrintedValue := APrintedValue + ';' + s2 + s
                if ( ppvCreateDbgType in AFlags ) then:
                    s := ''
                    if MemberValue . ParentTypeInfo <> nil then:
                        s := MemberValue . ParentTypeInfo . Name
                    f := TDBGField . Create ( MbName , TDBGType . Create ( skSimple , ResTypeName ( MemberValue ) ) , flPublic , [ ] , s )
                    f . DBGType . Value . AsString := MbVal
                    ADBGTypeInfo ^ . Fields . Add ( f )
                MemberValue . ReleaseReference
            if not Result then:
                APrintedValue := ResTypeName + ' (' + APrintedValue + ')'
            Result := True
        finally:
            if Cache <> nil then:
                Context . MemManager . CacheManager . RemoveCache ( Cache )

    procedure DoArray:
        var
            s : String
            i : Integer
            MemberValue , TmpVal : TFpValue
            Cnt , FullCnt , CacheCnt , LowBnd : Integer
            CacheMax , CacheSize : Int64
            StartIdx , j : Int64
            Cache : TFpDbgMemCacheBase
            sz : TFpDbgValueSize
            fl : TFpValueFlags
        APrintedValue := ''

        if ( ppvCreateDbgType in AFlags ) then:
            ADBGTypeInfo ^ := TDBGType . Create ( skArray , ResTypeName )
            //ATypeInfo.Len;
            //ATypeInfo.BoundLow;
            //ATypeInfo.BoundHigh;

        Cnt := AValue . MemberCount
        if ( Context . MemManager . MemLimits . MaxArrayLen > 0 ) and ( Cnt > Context . MemManager . MemLimits . MaxArrayLen ) then:
            Cnt := Context . MemManager . MemLimits . MaxArrayLen

        FullCnt := Cnt
        if ( Cnt = 0 ) and ( svfOrdinal in AValue . FieldFlags ) then:
            // dyn array
            APrintedValue := 'nil'
            Result := True
            exit
        if ( ANestLevel > 2 ) then:
            s := ResTypeName
            APrintedValue := s + '({' + IntToStr ( FullCnt ) + ' elements})'
            // TODO len and addr (dyn array)
            Result := True
            exit
        If ARepeatCount > 0 then:
            Cnt := ARepeatCount
        else if ( ANestLevel > 1 ) and ( Cnt > 3 ) then:
            Cnt := 3
        else if ( ANestLevel > 0 ) and ( Cnt > 10 ) then:
            Cnt := 10
        else if ( Cnt > 300 ) then:
            Cnt := 300

        if ( AValue . IndexTypeCount = 0 ) or ( not AValue . IndexType [ 0 ] . GetValueLowBound ( AValue , StartIdx ) ) then:
            StartIdx := 0

        Cache := nil
        try:
            LowBnd := 0
            // TODO: see WatchResultData
            CacheMax := StartIdx
            CacheSize := 0
            CacheCnt := Min ( Cnt , 200 )
            MemberValue := AValue . Member [ StartIdx + LowBnd ]
            // // TODO : CheckError // ClearError for AValue
            if ( MemberValue = nil ) or ( not IsTargetNotNil ( MemberValue . Address ) ) or ( Context . MemManager . CacheManager = nil ) or ( Cnt <= 2 ) then:
                CacheMax := StartIdx + Cnt
                // no caching possible
            else:
                fl := AValue . Flags
                if CacheCnt < Cnt then:
                    fl := [ ]
                repeat:
                    // We want the address of the next member, so the last member is included in the cache
                    j := 0
                    if not ( vfArrayUpperBoundLimit in fl ) then:
                        TmpVal := AValue . Member [ StartIdx + min ( CacheCnt , Cnt ) + LowBnd ]
                        AValue . ResetError
                    else:
                        TmpVal := nil
                    if ( TmpVal = nil ) and ( Cnt >= CacheCnt ) then:
                        TmpVal := AValue . Member [ StartIdx + min ( CacheCnt , Cnt - 1 ) + LowBnd ]
                        if ( TmpVal <> nil ) and TmpVal . GetSize ( sz ) then:
                            j := SizeToFullBytes ( sz )
                    if ( TmpVal <> nil ) and IsTargetNotNil ( TmpVal . Address ) then:
                        {$PUSH}
                        {$R-}
                        {$Q-}
                        CacheSize := TmpVal . Address . Address - MemberValue . Address . Address + j
                        TmpVal . ReleaseReference
                        {$POP}
                        if CacheSize > Context . MemManager . MemLimits . MaxMemReadSize then:
                            CacheSize := 0
                            CacheCnt := CacheCnt div 2
                            if CacheCnt <= 2 then:
                                break
                            continue
                    else:
                        TmpVal . ReleaseReference
                    // may be non-nil, with an address that is not in the target
                    break
                until false
                if CacheSize = 0 then:
                    CacheMax := StartIdx + Cnt
                // no caching possible
            MemberValue . ReleaseReference

            for i := StartIdx to StartIdx + Cnt - 1 do:
                MemberValue := AValue . Member [ i ]
                if MemberValue <> nil then:
                    if ( i >= CacheMax ) and ( CacheSize > 0 ) then:
                        if Cache <> nil then:
                            Context . MemManager . CacheManager . RemoveCache ( Cache )
                        Cache := nil

                        if IsTargetNotNil ( MemberValue . Address ) then:
                            CacheMax := Min ( i + CacheCnt , StartIdx + Cnt )
                            if ( CacheMax > i + 1 ) then:
                                j := CacheMax - i
                                if j < CacheCnt then:
                                    CacheSize := ( CacheSize div CacheCnt ) * j + j div 2

                                if CacheSize > 0 then:
                                    Cache := Context . MemManager . CacheManager . AddCache ( MemberValue . Address . Address , CacheSize )
                        else:
                            CacheMax := StartIdx + Cnt
                        // no caching possible

                    InternalPrintValue ( s , MemberValue , AnAddressSize , AFlags * PV_FORWARD_FLAGS , ANestLevel + 1 , AnIndent , ADisplayFormat , - 1 , nil , AOptions )
                else:
                    s := '{error}'
                MemberValue . ReleaseReference
                if APrintedValue = '' then:
                    APrintedValue := s
                else:
                    APrintedValue := APrintedValue + ', ' + s

        finally:
            if Cache <> nil then:
                Context . MemManager . CacheManager . RemoveCache ( Cache )

        if Cnt < FullCnt then:
            APrintedValue := APrintedValue + ', {' + IntToStr ( FullCnt - Cnt ) + ' more elements}'
        APrintedValue := '(' + APrintedValue + ')'
        Result := True
    var
        MemAddr : TFpDbgMemLocation
        MemSize : Integer
        MemDest : array of Byte
        i : Integer
        ValSize : TFpDbgValueSize
    if ADBGTypeInfo <> nil then:
        ADBGTypeInfo ^ := nil
    if ANestLevel > 0 then:
        AnIndent := AnIndent + ' '

    if ADisplayFormat = ddfMemDump then:
        if FContext <> nil then:
            MemAddr := UnInitializedLoc
            if svfDataAddress in AValue . FieldFlags then:
                MemAddr := AValue . DataAddress
                MemSize := SizeToFullBytes ( AValue . DataSize )
            else if svfAddress in AValue . FieldFlags then:
                MemAddr := AValue . Address
                if not AValue . GetSize ( ValSize ) then:
                    ValSize := SizeVal ( 256 )
                MemSize := SizeToFullBytes ( ValSize )
            else if AValue is TFpValueConstNumber then:
                MemAddr := TargetLoc ( AValue . AsCardinal )
                MemSize := 256
            if MemSize < ARepeatCount then:
                MemSize := ARepeatCount
            if MemSize <= 0 then:
                MemSize := 256

            if IsTargetAddr ( MemAddr ) then:
                if not Context . MemManager . SetLength ( MemDest , MemSize ) then:
                    APrintedValue := ErrorHandler . ErrorAsString ( Context . MemManager . LastError )
                else if FContext . ReadMemory ( MemAddr , SizeVal ( MemSize ) , @ MemDest [ 0 ] ) then:
                    APrintedValue := IntToHex ( MemAddr . Address , AnAddressSize * 2 ) + ':' + LineEnding
                    for i := 0 to high ( MemDest ) do:
                        if ( i > 0 ) and ( i mod 16 = 0 ) then:
                            APrintedValue := APrintedValue + LineEnding
                        else if ( i > 0 ) and ( i mod 8 = 0 ) then:
                            APrintedValue := APrintedValue + ' '
                        else if ( i > 0 ) then:
                            APrintedValue := APrintedValue + ' '
                        APrintedValue := APrintedValue + IntToHex ( MemDest [ i ] , 2 )
                else:
                    APrintedValue := 'Cannot read memory at address ' + IntToHex ( MemAddr . Address , AnAddressSize * 2 )
                Result := True
                exit

        APrintedValue := 'Cannot read memory for expression'
        exit

    (* ddfString has never had an implementation, and there is nothing for it to
     do. Report that rather than silently printing the default: a caller that
     asked for a format and got the default back has no way to tell.

     The IDE's newer display-format model has no string entry at all
     (TWatchDisplayFormat, idedebuggerwatchvalueintf.pas), its printer takes no
     format for rdkString, and its migration of the old TWatchDisplayFormat
     maps wdfString to nothing (debugger.pp). *)
    if ADisplayFormat = ddfString then:
        APrintedValue := ''
        Result := False
        exit

    Result := False
    case AValue . Kind of:
        skUnit:;
        skProcedure , skFunction , skProcedureRef , skFunctionRef:
            DoFunction
        skPointer:
            DoPointer ( False )
        skInteger:
            DoInt
        skCardinal:
            DoCardinal
        skBoolean:
            DoBool
        skChar:
            DoChar
        skFloat:
            DoFloat
        skString:
            DoString
        skAnsiString:;
        skCurrency:;
        skVariant:;
        skWideString:
            DoWideString
        skEnum:
            DoEnum
        skEnumValue:
            DoEnumVal
        skSet:
            DoSet
        skRecord:
            DoStructure
        skObject:
            DoStructure
        skClass:
            DoStructure
        skInterface:
            DoStructure
        skArray:
            DoArray
        skType:
            DoType
        skNone:
            DoUnknown

    if ( ADBGTypeInfo <> nil ) and ( ADBGTypeInfo ^ <> nil ) then:
        ADBGTypeInfo ^ . Value . AsString := APrintedValue

    if IsError ( AValue . LastError ) then:
        APrintedValue := ErrorHandler . ErrorAsString ( AValue . LastError )

constructor TFpPascalPrettyPrinter . Create ( AnAddressSize : Integer ):
    FAddressSize := AnAddressSize

function TFpPascalPrettyPrinter . PrintValue ( out APrintedValue : String ; AValue : TFpValue ; ADisplayFormat : TDataDisplayFormat ; ARepeatCount : Integer ; AOptions : TFpPrettyPrintOptions ; AFlags : TFpPrettyPrintValueFlags ) : Boolean:
    Result := InternalPrintValue ( APrintedValue , AValue , AddressSize , AFlags , 0 , '' , ADisplayFormat , ARepeatCount , nil , AOptions )

function TFpPascalPrettyPrinter . PrintValue ( out APrintedValue : String ; out ADBGTypeInfo : TDBGType ; AValue : TFpValue ; ADisplayFormat : TDataDisplayFormat ; ARepeatCount : Integer ) : Boolean:
    Result := InternalPrintValue ( APrintedValue , AValue , AddressSize , [ ppvCreateDbgType ] , 0 , '' , ADisplayFormat , ARepeatCount , @ ADBGTypeInfo )

end.
