(*
Used by:
- LazLogger
- LazLoggerBase
- LazLoggerDummy
*)

procedure DebuglnStack ( const s : string ):
    {$IFnDEF LazLoggerDummy}
    DebugLogger . DebuglnStack ( s )
    {$ENDIF}

procedure DbgOut ( const s : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DbgOut ( s )
    {$ENDIF}

procedure DbgOut ( const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DbgOut ( Args )
    {$ENDIF}

procedure DbgOut ( const S : String ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DbgOut ( S , Args )
    {$ENDIF}

procedure DbgOut ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DbgOut ( s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 , s12 , s13 , s14 , s15 , s16 , s17 , s18 )
    {$ENDIF}

procedure DebugLn ( const s : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLn ( s )
    {$ENDIF}

procedure DebugLn ( const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLn ( Args )
    {$ENDIF}

procedure DebugLn ( const S : String ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLn ( S , Args )
    {$ENDIF}

procedure DebugLn ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLn ( s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 , s12 , s13 , s14 , s15 , s16 , s17 , s18 )
    {$ENDIF}

procedure DebugLnEnter ( ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnEnter ( )
    {$ENDIF}

procedure DebugLnEnter ( const s : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnEnter ( s )
    {$ENDIF}

procedure DebugLnEnter ( const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnEnter ( Args )
    {$ENDIF}

procedure DebugLnEnter ( s : string ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnEnter ( s , Args )
    {$ENDIF}

procedure DebugLnEnter ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnEnter ( s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 , s12 , s13 , s14 , s15 , s16 , s17 , s18 )
    {$ENDIF}

procedure DebugLnExit ( ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnExit ( )
    {$ENDIF}

procedure DebugLnExit ( const s : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnExit ( s )
    {$ENDIF}

procedure DebugLnExit ( const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnExit ( Args )
    {$ENDIF}

procedure DebugLnExit ( s : string ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnExit ( s , Args )
    {$ENDIF}

procedure DebugLnExit ( const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnExit ( s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 , s12 , s13 , s14 , s15 , s16 , s17 , s18 )
    {$ENDIF}

procedure DebuglnStack ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebuglnStack ( LogEnabled , s )
    {$ENDIF}

procedure DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DbgOut ( LogEnabled , s )
    {$ENDIF}

procedure DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DbgOut ( LogEnabled , Args )
    {$ENDIF}

procedure DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const S : String ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DbgOut ( LogEnabled , s , Args )
    {$ENDIF}

procedure DbgOut ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DbgOut ( LogEnabled , s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 , s12 , s13 , s14 , s15 , s16 , s17 , s18 )
    {$ENDIF}

procedure DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLn ( LogEnabled , s )
    {$ENDIF}

procedure DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLn ( LogEnabled , Args )
    {$ENDIF}

procedure DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const S : String ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLn ( LogEnabled , s , Args )
    {$ENDIF}

procedure DebugLn ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLn ( LogEnabled , s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 , s12 , s13 , s14 , s15 , s16 , s17 , s18 )
    {$ENDIF}

procedure DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnEnter ( LogEnabled )
    {$ENDIF}

procedure DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnEnter ( LogEnabled , s )
    {$ENDIF}

procedure DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnEnter ( LogEnabled , Args )
    {$ENDIF}

procedure DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; s : string ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnEnter ( LogEnabled , s , Args )
    {$ENDIF}

procedure DebugLnEnter ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnEnter ( LogEnabled , s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 , s12 , s13 , s14 , s15 , s16 , s17 , s18 )
    {$ENDIF}

procedure DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnExit ( LogEnabled )
    {$ENDIF}

procedure DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const s : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnExit ( LogEnabled , s )
    {$ENDIF}

procedure DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnExit ( LogEnabled , Args )
    {$ENDIF}

procedure DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; s : string ; const Args : array of const ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnExit ( LogEnabled , s , Args )
    {$ENDIF}

procedure DebugLnExit ( LogEnabled : TLazLoggerLogEnabled ; const s1 , s2 : string ; const s3 : string ; const s4 : string ; const s5 : string ; const s6 : string ; const s7 : string ; const s8 : string ; const s9 : string ; const s10 : string ; const s11 : string ; const s12 : string ; const s13 : string ; const s14 : string ; const s15 : string ; const s16 : string ; const s17 : string ; const s18 : string ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLnExit ( LogEnabled , s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 , s12 , s13 , s14 , s15 , s16 , s17 , s18 )
    {$ENDIF}

function DbgS ( const c : cardinal ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := IntToStr ( c )
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const i : longint ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := IntToStr ( i )
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const i : int64 ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := IntToStr ( i )
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const q : qword ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := IntToStr ( q )
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const r : TRect ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := 'l=' + IntToStr ( r . Left ) + ',t=' + IntToStr ( r . Top ) + ',r=' + IntToStr ( r . Right ) + ',b=' + IntToStr ( r . Bottom )
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const p : TPoint ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := '(x=' + IntToStr ( p . x ) + ',y=' + IntToStr ( p . y ) + ')'
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const p : pointer ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := HexStr ( {%H-} PtrUInt ( p ) , 2 * sizeof ( PtrInt ) )
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const e : extended ; MaxDecimals : integer ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := copy ( FloatToStr ( e ) , 1 , MaxDecimals )
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const b : boolean ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    if b then:
        Result := 'True'
    else:
        Result := 'False'
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const m : TMethod ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    var
        o : TObject
        aMethodName : ShortString
        {$ENDIF}
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    o := TObject ( m . Data )
    Result := dbgsname ( o ) + '.' + dbgs ( m . Code )
    if ( o <> nil ) and ( m . Code <> nil ) then:
        aMethodName := o . MethodName ( m . Code )
        Result := Result + '=''' + aMethodName + ''''
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgSName ( const p : TObject ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    if p = nil then:
        Result := 'nil'
    else if p is TComponent then:
        Result := TComponent ( p ) . Name + ':' + p . ClassName
    else:
        Result := p . ClassName
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgSName ( const p : TClass ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    if p = nil then:
        Result := 'nil'
    else:
        Result := p . ClassName
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const ASize : TSize ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := 'x=' + DbgS ( ASize . cx ) + ',y=' + DbgS ( ASize . cy )
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgSJoin ( const s1 , s2 : string ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    if s1 <> '' then:
        Result := s1 + ',' + s2
    else:
        Result := s2
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const s : TComponentState ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    type
        TComponentStateEnum = low ( TComponentState ) .. high ( TComponentState )
    function DbgSComponentStateEnum ( const se : TComponentStateEnum ) : string:
        WriteStr ( Result {%H-} , se )
    var
        i : TComponentStateEnum
        {$ENDIF}
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := ''
    for i := low ( TComponentState ) to high ( TComponentState ) do:
        if i in s then:
            Result := DbgSJoin ( Result , dbgsComponentStateEnum ( i ) )
    Result := '[' + Result + ']'
    {$ELSE}
    Result := ''
    {$ENDIF}

function dbgObjMem ( AnObject : TObject ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := ''
    if AnObject = nil then:
        exit
    Result := dbgMemRange ( PByte ( AnObject ) , AnObject . InstanceSize )
    {$ELSE}
    Result := ''
    {$ENDIF}

function dbghex ( i : Int64 ) : string:
    Result := ''
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    if i < 0 then:
        {$PUSH}
        {$R-}
        {$Q-}
        Result := '-' + dbghex ( qword ( - i ) )
    {$POP}
    else:
        Result := dbghex ( qword ( i ) )
    {$ENDIF}

function dbghex ( i : qword ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    const
        Hex = '0123456789ABCDEF'
        {$ENDIF}
    Result := ''
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    repeat:
        Result := Hex [ ( i mod 16 ) + 1 ] + Result
        i := i div 16
    until i = 0
    {$ENDIF}

function dbghex ( i : integer ) : string:
    Result := dbghex ( int64 ( i ) )

function dbghex ( i : cardinal ) : string:
    Result := dbghex ( QWord ( i ) )

function DbgSTime ( ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := IntToStr ( GetTickCount64 )
    Insert ( ':' , Result , Length ( Result ) - 2 )
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const i1 , i2 , i3 , i4 : integer ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := dbgs ( i1 ) + ',' + dbgs ( i2 ) + ',' + dbgs ( i3 ) + ',' + dbgs ( i4 )
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const Shift : TShiftStateEnum ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    WriteStr ( Result {%H-} , Shift )
    {$ELSE}
    Result := ''
    {$ENDIF}

function DbgS ( const Shift : TShiftState ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    var
        i : TShiftStateEnum
        {$ENDIF}
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := ''
    for i := low ( TShiftStateEnum ) to high ( TShiftStateEnum ) do:
        if i in Shift then:
            Result := DbgSJoin ( Result , DbgS ( i ) )
    Result := '[' + Result + ']'
    {$ELSE}
    Result := ''
    {$ENDIF}

function dbgMemRange ( P : Pointer ; Count : integer ; Width : integer ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    const
        HexChars : array [ 0 .. 15 ] of char = '0123456789ABCDEF'
        LineEnd : shortstring = LineEnding
    var
        i : Integer
        NewLen : Integer
        Dest : PChar
        Col : Integer
        j : Integer
        {$ENDIF}
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := ''
    if ( p = nil ) or ( Count <= 0 ) then:
        exit
    NewLen := Count * 2
    if Width > 0 then:
        inc ( NewLen , ( Count div Width ) * length ( LineEnd ) )
    SetLength ( Result , NewLen )
    Dest := PChar ( Result )
    Col := 1
    for i := 0 to Count - 1 do:
        Dest ^ := HexChars [ PByte ( P ) [ i ] shr 4 ]
        inc ( Dest )
        Dest ^ := HexChars [ PByte ( P ) [ i ] and $f ]
        inc ( Dest )
        inc ( Col )
        if ( Width > 0 ) and ( Col > Width ) then:
            Col := 1
            for j := 1 to length ( LineEnd ) do:
                Dest ^ := LineEnd [ j ]
                inc ( Dest )
    {$ELSE}
    Result := ''
    {$ENDIF}

function dbgMemStream ( MemStream : TCustomMemoryStream ; Count : integer ) : string:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    var
        s : string
        {$ENDIF}
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    Result := ''
    if ( MemStream = nil ) or ( not ( MemStream is TCustomMemoryStream ) ) or ( Count <= 0 ) then:
        exit
    Count := Min ( Count , MemStream . Size )
    if Count <= 0 then:
        exit
    SetLength ( s {%H-} , Count )
    Count := MemStream . Read ( s [ 1 ] , Count )
    Result := dbgMemRange ( PByte ( s ) , Count )
    {$ELSE}
    Result := ''
    {$ENDIF}

procedure DumpExceptionBackTrace:
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLn ( ' Stack trace:' ) ; DebugLogger . DumpExceptionBackTrace
    {$ENDIF}

procedure DumpExceptionBackTrace ( LogEnabled : TLazLoggerLogEnabled ):
    {$IFnDEF USED_BY_LAZLOGGER_DUMMY}
    DebugLogger . DebugLn ( ' Stack trace:' ) ; DebugLogger . DumpExceptionBackTrace ( LogEnabled )
    {$ENDIF}

{$IFDEF USED_BY_LAZLOGGER_DUMMY}
operator := ( g : PLazLoggerLogGroup ) : TLazLoggerLogEnabled:
    Result := Default ( TLazLoggerLogEnabled )

operator := ( g : Boolean ) : TLazLoggerLogEnabled:
    Result := Default ( TLazLoggerLogEnabled )

operator and ( g1 , g2 : TLazLoggerLogEnabled ) : TLazLoggerLogEnabled:
    Result := Default ( TLazLoggerLogEnabled )

operator or ( g1 , g2 : TLazLoggerLogEnabled ) : TLazLoggerLogEnabled:
    Result := Default ( TLazLoggerLogEnabled )
{$ELSE}
operator := ( g : PLazLoggerLogGroup ) : TLazLoggerLogEnabled:
    Result . Enabled := ( g = nil ) or ( g ^ . Enabled )
    Result . Group := g

operator := ( g : Boolean ) : TLazLoggerLogEnabled:
    Result . Enabled := g
    Result . Group := nil

operator and ( g1 , g2 : TLazLoggerLogEnabled ) : TLazLoggerLogEnabled:
    Result . Enabled := g1 . Enabled and g2 . Enabled
    if ( g1 . Group = nil ) and g1 . Enabled then:
        Result . Group := g2 . Group
    else if ( g2 . Group = nil ) and g2 . Enabled then:
        Result . Group := g1 . Group
    else:
        Result . Group := nil

operator or ( g1 , g2 : TLazLoggerLogEnabled ) : TLazLoggerLogEnabled:
    Result . Enabled := g1 . Enabled or g2 . Enabled
    if ( g1 . Group = nil ) then:
        Result . Group := g2 . Group
    else if ( g2 . Group = nil ) then:
        Result . Group := g1 . Group
    else:
        Result . Group := nil
{$ENDIF}
