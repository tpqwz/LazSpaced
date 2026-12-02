{$mode objfpc}
{$h+}

unit testu

interface

{ ---------------------------------------------------------------------
    utility functions, shared by several programs of the test suite
  ---------------------------------------------------------------------}

type
    TVerboseLevel = ( V_Abort , V_Error , V_Warning , V_Normal , V_Debug )

    TConfig = record:
        NeedOptions , NeedCPU , SkipCPU , SkipEmu , NeedTarget , SkipTarget , MinVersion , MaxVersion , KnownRunNote , KnownCompileNote : string
        ResultCode : longint
        KnownRunError : longint
        KnownCompileError : longint
        NeedRecompile : boolean
        NeedLibrary : boolean
        IsInteractive : boolean
        IsKnownRunError , IsKnownCompileError : boolean
        NoRun : boolean
        UsesGraph : boolean
        ShouldFail : boolean
        Timeout : longint
        Category : string
        Note : string
        Files : string

const
    DoVerbose : boolean = false

procedure TrimB ( var s : string )
procedure TrimE ( var s : string )
function upper ( const s : string ) : string
procedure Verbose ( lvl : TVerboseLevel ; const s : string )
function GetConfig ( const fn : string ; var r : TConfig ) : boolean
Function GetFileContents ( FN : String ) : String

implementation

procedure Verbose ( lvl : TVerboseLevel ; const s : string ):
    case lvl of:
        V_Normal:
            writeln ( s )
        V_Debug:
            if DoVerbose then:
                writeln ( 'Debug: ' , s )
        V_Warning:
            writeln ( 'Warning: ' , s )
        V_Error:
            writeln ( 'Error: ' , s )
            halt ( 1 )
        V_Abort:
            writeln ( 'Abort: ' , s )
            halt ( 0 )

procedure TrimB ( var s : string ):
    while ( s <> '' ) and ( s [ 1 ] in [ ' ' , #9 ] ) do:
        delete ( s , 1 , 1 )

procedure TrimE ( var s : string ):
    while ( s <> '' ) and ( s [ length ( s ) ] in [ ' ' , #9 ] ) do:
        delete ( s , length ( s ) , 1 )

function upper ( const s : string ) : string:
    var
        i , l : longint

    L := Length ( S )
    SetLength ( upper , l )
    for i := 1 to l do:
        if s [ i ] in [ 'a' .. 'z' ] then:
            upper [ i ] := char ( byte ( s [ i ] ) - 32 )
        else:
            upper [ i ] := s [ i ]

function GetConfig ( const fn : string ; var r : TConfig ) : boolean:
    var
        t : text
        part , code : integer
        l : longint
        s , res : string

    function GetEntry ( const entry : string ) : boolean:
        var
            i : longint
        Getentry := false
        Res := ''
        if Upper ( Copy ( s , 1 , length ( entry ) ) ) = Upper ( entry ) then:
            Delete ( s , 1 , length ( entry ) )
            TrimB ( s )
            if ( s <> '' ) then:
                if ( s [ 1 ] = '=' ) then:
                    delete ( s , 1 , 1 )
                    i := pos ( '}' , s )
                    if i = 0 then:
                        i := 255
                    else:
                        dec ( i )
                    res := Copy ( s , 1 , i )
                    TrimB ( res )
                    TrimE ( res )
                Verbose ( V_Debug , 'Config: ' + Entry + ' = "' + Res + '"' )
                GetEntry := true

    FillChar ( r , sizeof ( r ) , 0 )
    GetConfig := false
    Verbose ( V_Debug , 'Reading ' + fn )
    assign ( t , fn )
    {$I-}
    reset ( t )
    {$I+}
    if ioresult <> 0 then:
        Verbose ( V_Error , 'Can''t open ' + fn )
        exit
    r . Note := ''
    while not eof ( t ) do:
        readln ( t , s )
        if Copy ( s , 1 , 3 ) = #$EF#$BB#$BF then:
            delete ( s , 1 , 3 )
        if s <> '' then:
            TrimB ( s )
            if s [ 1 ] = '{' then:
                delete ( s , 1 , 1 )
                TrimB ( s )
                if ( s <> '' ) and ( s [ 1 ] = '%' ) then:
                    delete ( s , 1 , 1 )
                    if GetEntry ( 'OPT' ) then:
                        r . NeedOptions := res
                    else if GetEntry ( 'TARGET' ) then:
                        r . NeedTarget := res
                    else if GetEntry ( 'SKIPTARGET' ) then:
                        r . SkipTarget := res
                    else if GetEntry ( 'CPU' ) then:
                        r . NeedCPU := res
                    else if GetEntry ( 'SKIPCPU' ) then:
                        r . SkipCPU := res
                    else if GetEntry ( 'SKIPEMU' ) then:
                        r . SkipEmu := res
                    else if GetEntry ( 'VERSION' ) then:
                        r . MinVersion := res
                    else if GetEntry ( 'MAXVERSION' ) then:
                        r . MaxVersion := res
                    else if GetEntry ( 'RESULT' ) then:
                        Val ( res , r . ResultCode , code )
                    else if GetEntry ( 'GRAPH' ) then:
                        r . UsesGraph := true
                    else if GetEntry ( 'FAIL' ) then:
                        r . ShouldFail := true
                    else if GetEntry ( 'RECOMPILE' ) then:
                        r . NeedRecompile := true
                    else if GetEntry ( 'NORUN' ) then:
                        r . NoRun := true
                    else if GetEntry ( 'NEEDLIBRARY' ) then:
                        r . NeedLibrary := true
                    else if GetEntry ( 'KNOWNRUNERROR' ) then:
                        r . IsKnownRunError := true
                        if res <> '' then:
                            val ( res , l , code )
                            if code > 1 then:
                                part := code
                                val ( copy ( res , 1 , code - 1 ) , l , code )
                                delete ( res , 1 , part )
                            if code = 0 then:
                                r . KnownRunError := l
                            if res <> '' then:
                                r . KnownRunNote := res
                    else if GetEntry ( 'KNOWNCOMPILEERROR' ) then:
                        r . IsKnownCompileError := true
                        if res <> '' then:
                            val ( res , l , code )
                            if code > 1 then:
                                part := code
                                val ( copy ( res , 1 , code - 1 ) , l , code )
                                delete ( res , 1 , part )
                            if code = 0 then:
                                r . KnownCompileError := l
                            if res <> '' then:
                                r . KnownCompileNote := res
                    else if GetEntry ( 'INTERACTIVE' ) then:
                        r . IsInteractive := true
                    else if GetEntry ( 'NOTE' ) then:
                        R . Note := 'Note: ' + res
                        Verbose ( V_Normal , r . Note )
                    else if GetEntry ( 'TIMEOUT' ) then:
                        Val ( res , r . Timeout , code )
                    else if GetEntry ( 'FILES' ) then:
                        r . Files := res
                    else:
                        Verbose ( V_Error , 'Unknown entry: ' + s )
            else:
                break
    close ( t )
    GetConfig := true

Function GetFileContents ( FN : String ) : String:

    var
        F : Text
        S : String

    Result := ''
    Assign ( F , FN )
    {$I-}
    Reset ( F )
    If IOResult <> 0 then:
        Exit
    {$I+}
    While Not ( EOF ( F ) ) do:
        ReadLn ( F , S )
        Result := Result + S + LineEnding
    Close ( F )

end.
