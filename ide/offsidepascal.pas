{
  Shell out to offside. The editor keeps spaced Pascal. CodeTools keeps the
  host Pascal that emit writes back. If the offside binary is missing, every
  call fails and the IDE stays on the text it already has.
}
unit OffsidePascal

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , OffsideMap

function IsSpacedPascal ( const Src : string ) : boolean
function IsPascalSourceName ( const Filename : string ) : boolean
function EmitSpaced ( const Src : string ; out Host : string ; out HostToSpaced : TOffsideLineMap ) : boolean
function SpaceHost ( const Src : string ; out Spaced : string ) : boolean
function OffsideEditorText ( Code : TObject ; const BufferSource : string ; out Text : string ) : boolean
function AsSpaced ( const Src : string ) : string
function AsSpacedAt ( const Src : string ; var CaretY : integer ) : string

implementation

uses Process , LazFileUtils , LazUTF8

function StripPascal ( const Src : string ) : string:
    var
        i , n : integer
        ch : char
    Result := ''
    n := Length ( Src )
    i := 1
    while i <= n do:
        ch := Src [ i ]
        if ch = '''' then:
            Result := Result + ' '
            Inc ( i )
            while i <= n do:
                if Src [ i ] = '''' then:
                    if ( i < n ) and ( Src [ i + 1 ] = '''' ) then:
                        Result := Result + ' '
                        Inc ( i , 2 )
                        Continue
                    Result := Result + ' '
                    Inc ( i )
                    Break
                if Src [ i ] = #10 then:
                    Result := Result + #10
                else:
                    Result := Result + ' '
                Inc ( i )
        else if ch = '{' then:
            Result := Result + ' '
            Inc ( i )
            while ( i <= n ) and ( Src [ i ] <> '}' ) do:
                if Src [ i ] = #10 then:
                    Result := Result + #10
                else:
                    Result := Result + ' '
                Inc ( i )
            if i <= n then:
                Result := Result + ' '
                Inc ( i )
        else if ( ch = '(' ) and ( i < n ) and ( Src [ i + 1 ] = '*' ) then:
            Result := Result + ' '
            Inc ( i , 2 )
            while ( i < n ) and not ( ( Src [ i ] = '*' ) and ( Src [ i + 1 ] = ')' ) ) do:
                if Src [ i ] = #10 then:
                    Result := Result + #10
                else:
                    Result := Result + ' '
                Inc ( i )
            if i < n then:
                Result := Result + ' '
                Inc ( i , 2 )
        else if ( ch = '/' ) and ( i < n ) and ( Src [ i + 1 ] = '/' ) then:
            Result := Result + ' '
            Inc ( i , 2 )
            while ( i <= n ) and ( Src [ i ] <> #10 ) do:
                Result := Result + ' '
                Inc ( i )
        else:
            Result := Result + ch
            Inc ( i )

function HasKeyword ( const Src , Word : string ) : boolean:
    var
        i , n , w : integer

    function IdentChar ( ch : char ) : boolean:
        Result := ch in [ 'A' .. 'Z' , 'a' .. 'z' , '0' .. '9' , '_' ]

    Result := False
    n := Length ( Src )
    w := Length ( Word )
    if w = 0 then:
        exit
    i := 1
    while i <= n - w + 1 do:
        if ( ( i = 1 ) or not IdentChar ( Src [ i - 1 ] ) ) and ( ( i + w > n ) or not IdentChar ( Src [ i + w ] ) ) and ( CompareText ( Copy ( Src , i , w ) , Word ) = 0 ) then:
            exit ( True )
        Inc ( i )

function EndsWithKeywordColon ( const Trimmed , Word : string ) : boolean:
    var
        Head : string
        At : integer
    Result := False
    if ( Trimmed = '' ) or ( Trimmed [ Length ( Trimmed ) ] <> ':' ) then:
        exit
    Head := Trim ( Copy ( Trimmed , 1 , Length ( Trimmed ) - 1 ) )
    At := Length ( Head ) - Length ( Word ) + 1
    if At < 1 then:
        exit
    if CompareText ( Copy ( Head , At , Length ( Word ) ) , Word ) <> 0 then:
        exit
    if ( At > 1 ) and ( Head [ At - 1 ] in [ 'A' .. 'Z' , 'a' .. 'z' , '0' .. '9' , '_' ] ) then:
        exit
    Result := True

function LineOpensBlock ( const Line : string ) : boolean:
    const
        Heads : array [ 0 .. 13 ] of string = ( 'program' , 'library' , 'procedure' , 'function' , 'constructor' , 'destructor' , 'operator' , 'try' , 'repeat' , 'case' , 'record' , 'class' , 'object' , 'interface' )
        Tails : array [ 0 .. 6 ] of string = ( 'then' , 'do' , 'else' , 'of' , 'finally' , 'except' , 'begin' )
    var
        Trimmed : string
        i : integer
    Result := False
    Trimmed := Trim ( Line )
    if ( Trimmed = '' ) or ( Trimmed [ Length ( Trimmed ) ] <> ':' ) then:
        exit
    for i := 0 to High ( Tails ) do:
        if EndsWithKeywordColon ( Trimmed , Tails [ i ] ) then:
            exit ( True )
    for i := 0 to High ( Heads ) do:
        if HasKeyword ( Trimmed , Heads [ i ] ) then:
            exit ( True )

function HasBlockColon ( const Stripped : string ) : boolean:
    var
        Lines : TStringList
        i : integer
    Result := False
    Lines := TStringList . Create
    try:
        Lines . Text := Stripped
        for i := 0 to Lines . Count - 1 do:
            if LineOpensBlock ( Lines [ i ] ) then:
                exit ( True )
    finally:
        Lines . Free

function HasUnitHeader ( const Stripped : string ) : boolean:
    var
        Lines : TStringList
        i : integer
        Trimmed : string
    Result := False
    Lines := TStringList . Create
    try:
        Lines . Text := Stripped
        for i := 0 to Lines . Count - 1 do:
            Trimmed := Trim ( Lines [ i ] )
            if Trimmed = '' then:
                Continue
            if HasKeyword ( Copy ( Trimmed , 1 , 20 ) , 'unit' ) or HasKeyword ( Copy ( Trimmed , 1 , 20 ) , 'program' ) or HasKeyword ( Copy ( Trimmed , 1 , 20 ) , 'library' ) or HasKeyword ( Copy ( Trimmed , 1 , 20 ) , 'package' ) then:
                if ( CompareText ( Copy ( Trimmed , 1 , 4 ) , 'unit' ) = 0 ) or ( CompareText ( Copy ( Trimmed , 1 , 7 ) , 'program' ) = 0 ) or ( CompareText ( Copy ( Trimmed , 1 , 7 ) , 'library' ) = 0 ) or ( CompareText ( Copy ( Trimmed , 1 , 7 ) , 'package' ) = 0 ) then:
                    exit ( True )
    finally:
        Lines . Free

function HasHostBegin ( const Stripped : string ) : boolean:
    var
        i , j , n : integer
    Result := False
    n := Length ( Stripped )
    i := 1
    while i <= n - 4 do:
        if ( ( i = 1 ) or not ( Stripped [ i - 1 ] in [ 'A' .. 'Z' , 'a' .. 'z' , '0' .. '9' , '_' ] ) ) and ( ( i + 5 > n ) or not ( Stripped [ i + 5 ] in [ 'A' .. 'Z' , 'a' .. 'z' , '0' .. '9' , '_' ] ) ) and ( CompareText ( Copy ( Stripped , i , 5 ) , 'begin' ) = 0 ) then:
            j := i + 5
            while ( j <= n ) and ( Stripped [ j ] in [ ' ' , #9 ] ) do:
                Inc ( j )
            if ( j > n ) or ( Stripped [ j ] <> ':' ) then:
                exit ( True )
        Inc ( i )

function HeaderIsSpaced ( const Stripped : string ) : boolean:
    var
        Lines : TStringList
        i : integer
        Trimmed : string
    Result := False
    Lines := TStringList . Create
    try:
        Lines . Text := Stripped
        for i := 0 to Lines . Count - 1 do:
            Trimmed := Trim ( Lines [ i ] )
            if ( Trimmed = '' ) or ( Copy ( Trimmed , 1 , 2 ) = '{$' ) or ( Copy ( Trimmed , 1 , 1 ) = '{' ) then:
                Continue
            if ( CompareText ( Copy ( Trimmed , 1 , 5 ) , 'unit ' ) = 0 ) or ( CompareText ( Copy ( Trimmed , 1 , 4 ) , 'unit' ) = 0 ) or ( CompareText ( Copy ( Trimmed , 1 , 8 ) , 'program ' ) = 0 ) or ( CompareText ( Copy ( Trimmed , 1 , 8 ) , 'library ' ) = 0 ) or ( CompareText ( Copy ( Trimmed , 1 , 8 ) , 'package ' ) = 0 ) then:
                if ( CompareText ( Copy ( Trimmed , 1 , 4 ) , 'unit' ) = 0 ) or ( CompareText ( Copy ( Trimmed , 1 , 7 ) , 'program' ) = 0 ) or ( CompareText ( Copy ( Trimmed , 1 , 7 ) , 'library' ) = 0 ) or ( CompareText ( Copy ( Trimmed , 1 , 7 ) , 'package' ) = 0 ) then:
                    exit ( Trimmed [ Length ( Trimmed ) ] <> ';' )
            exit
    finally:
        Lines . Free

function IsSpacedPascal ( const Src : string ) : boolean:
    var
        Stripped : string
    Stripped := StripPascal ( Src )
    Result := HasBlockColon ( Stripped ) or HeaderIsSpaced ( Stripped )

function IsPascalSourceName ( const Filename : string ) : boolean:
    var
        Ext : string
    Ext := LowerCase ( ExtractFileExt ( Filename ) )
    Result := ( Ext = '.pas' ) or ( Ext = '.pp' ) or ( Ext = '.p' ) or ( Ext = '.lpr' ) or ( Ext = '.dpr' ) or ( Ext = '.dpk' ) or ( Ext = '.inc' )

function OffsideEditorText ( Code : TObject ; const BufferSource : string ; out Text : string ) : boolean:
    var
        Disk : string
    Text := ''
    Disk := OffsideDiskSource ( Code )
    if ( Disk <> '' ) and ( BufferSource = OffsideLoadedHost ( Code ) ) then:
        Text := Disk
        exit ( True )
    Result := SpaceHost ( BufferSource , Text )

function ShouldSpace ( const Src : string ) : boolean:
    var
        Stripped : string
    if IsSpacedPascal ( Src ) then:
        exit ( False )
    Stripped := StripPascal ( Src )
    if HasHostBegin ( Stripped ) then:
        exit ( True )
    Result := HasUnitHeader ( Stripped )

function OffsideExecutable : string:
    var
        Env , Dir , Candidate : string
    Result := ''
    Env := GetEnvironmentVariableUTF8 ( 'OFFSIDE' )
    if ( Env <> '' ) and FileExistsUTF8 ( Env ) then:
        exit ( Env )
    Dir := ExtractFilePath ( ParamStr ( 0 ) )
    Candidate := Dir + 'tools' + PathDelim + 'offside'
    if FileExistsUTF8 ( Candidate ) then:
        exit ( Candidate )
    Candidate := ExpandFileNameUTF8 ( Dir + '..' + PathDelim + 'tools' + PathDelim + 'offside' )
    if FileExistsUTF8 ( Candidate ) then:
        exit ( Candidate )
    Candidate := ExpandFileNameUTF8 ( Dir + '..' + PathDelim + 'offside' + PathDelim + 'c' + PathDelim + 'build' + PathDelim + 'offside' )
    if FileExistsUTF8 ( Candidate ) then:
        exit ( Candidate )

function RunOffside ( const Bin : string ; const Args : array of string ; out StdOut , StdErr : string ) : integer:
    var
        Proc : TProcess
        OutBuf , ErrBuf : TBytes
        N , Got , i : integer
        Buf : array [ 0 .. 8191 ] of byte

    procedure AppendBytes ( var Dest : TBytes ; const FromBuf : array of byte ; Count : integer ):
        var
            Old : integer
        Old := Length ( Dest )
        SetLength ( Dest , Old + Count )
        if Count > 0 then:
            Move ( FromBuf [ 0 ] , Dest [ Old ] , Count )

    Result := 1
    StdOut := ''
    StdErr := ''
    Proc := TProcess . Create ( nil )
    try:
        Proc . Executable := Bin
        for i := 0 to High ( Args ) do:
            Proc . Parameters . Add ( Args [ i ] )
        Proc . Options := [ poUsePipes ]
        Proc . ShowWindow := swoHide
        Proc . Execute
        SetLength ( OutBuf , 0 )
        SetLength ( ErrBuf , 0 )
        repeat:
            Got := 0
            if Proc . Output . NumBytesAvailable > 0 then:
                N := Proc . Output . Read ( Buf , SizeOf ( Buf ) )
                if N > 0 then:
                    Got := N
                    AppendBytes ( OutBuf , Buf , N )
            if Proc . Stderr . NumBytesAvailable > 0 then:
                N := Proc . Stderr . Read ( Buf , SizeOf ( Buf ) )
                if N > 0 then:
                    Got := Got + N
                    AppendBytes ( ErrBuf , Buf , N )
            if ( Got = 0 ) and Proc . Running then:
                Sleep ( 5 )
        until ( not Proc . Running ) and ( Proc . Output . NumBytesAvailable = 0 ) and ( Proc . Stderr . NumBytesAvailable = 0 )
        Result := Proc . ExitStatus
        SetLength ( StdOut , Length ( OutBuf ) )
        if Length ( OutBuf ) > 0 then:
            Move ( OutBuf [ 0 ] , StdOut [ 1 ] , Length ( OutBuf ) )
        SetLength ( StdErr , Length ( ErrBuf ) )
        if Length ( ErrBuf ) > 0 then:
            Move ( ErrBuf [ 0 ] , StdErr [ 1 ] , Length ( ErrBuf ) )
    finally:
        Proc . Free

function WriteTemp ( const Contents : string ) : string:
    var
        Stream : TFileStream
        Raw : RawByteString
    Result := GetTempFileName ( GetTempDir ( False ) , 'ofs' )
    Raw := Contents
    Stream := TFileStream . Create ( Result , fmCreate )
    try:
        if Raw <> '' then:
            Stream . WriteBuffer ( Raw [ 1 ] , Length ( Raw ) )
    finally:
        Stream . Free

function ParseMap ( const Text : string ) : TOffsideLineMap:
    var
        Lines : TStringList
        i , HostLine , SpacedLine , SpaceAt , MaxHost : integer
        Line : string
    Result := nil
    Lines := TStringList . Create
    try:
        Lines . Text := Text
        MaxHost := 0
        for i := 0 to Lines . Count - 1 do:
            Line := Trim ( Lines [ i ] )
            SpaceAt := Pos ( ' ' , Line )
            if SpaceAt < 2 then:
                Continue
            if not TryStrToInt ( Copy ( Line , 1 , SpaceAt - 1 ) , HostLine ) then:
                Continue
            if HostLine > MaxHost then:
                MaxHost := HostLine
        SetLength ( Result , MaxHost + 1 )
        for i := 0 to Lines . Count - 1 do:
            Line := Trim ( Lines [ i ] )
            SpaceAt := Pos ( ' ' , Line )
            if SpaceAt < 2 then:
                Continue
            if not TryStrToInt ( Copy ( Line , 1 , SpaceAt - 1 ) , HostLine ) then:
                Continue
            if not TryStrToInt ( Trim ( Copy ( Line , SpaceAt + 1 , MaxInt ) ) , SpacedLine ) then:
                Continue
            if ( HostLine >= 1 ) and ( HostLine <= High ( Result ) ) then:
                Result [ HostLine ] := SpacedLine
    finally:
        Lines . Free

function EmitSpaced ( const Src : string ; out Host : string ; out HostToSpaced : TOffsideLineMap ) : boolean:
    var
        Bin , TempSrc , TempMap , StdErr : string
        Code : integer
    Result := False
    Host := ''
    HostToSpaced := nil
    if not IsSpacedPascal ( Src ) then:
        exit
    Bin := OffsideExecutable
    if Bin = '' then:
        exit
    TempSrc := WriteTemp ( Src )
    TempMap := TempSrc + '.map'
    try:
        Code := RunOffside ( Bin , [ 'emit' , '--spaced' , '--plain' , '--lang' , 'pascal' , '--map' , TempMap , TempSrc ] , Host , StdErr )
        Result := ( Code = 0 ) and ( Host <> '' )
        if Result and FileExistsUTF8 ( TempMap ) then:
            with TStringList . Create do:
                try:
                    LoadFromFile ( TempMap )
                    HostToSpaced := ParseMap ( Text )
                finally:
                    Free
    finally:
        if FileExistsUTF8 ( TempSrc ) then:
            DeleteFileUTF8 ( TempSrc )
        if FileExistsUTF8 ( TempMap ) then:
            DeleteFileUTF8 ( TempMap )

function SpaceHost ( const Src : string ; out Spaced : string ) : boolean:
    var
        Bin , TempSrc , StdErr : string
        Code : integer
    Result := False
    Spaced := ''
    if not ShouldSpace ( Src ) then:
        exit
    Bin := OffsideExecutable
    if Bin = '' then:
        exit
    TempSrc := WriteTemp ( Src )
    try:
        Code := RunOffside ( Bin , [ 'space' , '--lang' , 'pascal' , TempSrc ] , Spaced , StdErr )
        Result := ( Code = 0 ) and ( Spaced <> '' )
        if not Result then:
            Spaced := ''
    finally:
        if FileExistsUTF8 ( TempSrc ) then:
            DeleteFileUTF8 ( TempSrc )

function AsSpaced ( const Src : string ) : string:
    var
        Ignored : integer
    Ignored := 0
    Result := AsSpacedAt ( Src , Ignored )

function AsSpacedAt ( const Src : string ; var CaretY : integer ) : string:
    const
        Marker = '{@offside-caret@}'
    var
        Lines : TStringList
        Marked , Spaced : string
        i : integer
    if CaretY < 1 then:
        if SpaceHost ( Src , Spaced ) then:
            Result := Spaced
        else:
            Result := Src
        exit
    Lines := TStringList . Create
    try:
        Lines . Text := Src
        if CaretY <= Lines . Count then:
            Lines [ CaretY - 1 ] := Lines [ CaretY - 1 ] + Marker
        Marked := Lines . Text
    finally:
        Lines . Free
    if not SpaceHost ( Marked , Spaced ) then:
        Result := Src
        exit
    Lines := TStringList . Create
    try:
        Lines . Text := Spaced
        for i := 0 to Lines . Count - 1 do:
            if Pos ( Marker , Lines [ i ] ) > 0 then:
                Lines [ i ] := StringReplace ( Lines [ i ] , Marker , '' , [ ] )
                CaretY := i + 1
                Break
        Result := Lines . Text
    finally:
        Lines . Free

end.
