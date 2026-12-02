(*  This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 2, 3 or any later version
    of the License (at your option).

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>.
*)
unit LldbHelper

{$mode objfpc}
{$H+}

interface

// DebuggerIntf
uses Classes , SysUtils , strutils , math , DbgIntfBaseTypes

type
    TLldbLineType = ( lltUnknown , lltThread , lltCurThread , lltFrame , lltCurFrame )

function LastPos ( ASearch , AString : string ) : Integer

function StrStartsWith ( AString , AStart : string ; ACheckStartNotEmpty : Boolean = False ) : Boolean
function StrContains ( AString , AFind : string ) : Boolean
function StrMatches ( AString : string ; const AFind : array of string ) : Boolean
function StrMatches ( AString : string ; const AFind : array of string ; out AGapsContent : TStringArray ) : Boolean

function ParseLineType ( const AnInput : String ) : TLldbLineType
function ParseThreadLocation ( AnInput : String ; out AnId : Integer ; out AnIsCurrent : Boolean ; out AName : String ; out AnAddr : TDBGPtr ; out AFuncName : String ; out AnArgs : TStringList ; out AFile : String ; out ALine : Integer ; out AReminder : String ) : Boolean
function ParseFrameLocation ( AnInput : String ; out AnId : Integer ; out AnIsCurrent : Boolean ; out AnAddr : TDBGPtr ; out AFuncName : String ; out AnArgs : TStringList ; out AFile : String ; out ALine : Integer ; out AReminder : String ) : Boolean
function ParseNewFrameLocation ( AnInput : String ; out AnId : Integer ; out AnIsCurrent : Boolean ; out AnAddr , AnStack , AnFrame : TDBGPtr ; out AFuncName : String ; out AnArgs : TStringList ; out AFile , AFullFile : String ; out ALine : Integer ; out AReminder : String ) : Boolean
function ParseNewThreadLocation ( AnInput : String ; out AnId : Integer ; out AnIsCurrent : Boolean ; out AName : String ; out AnAddr , AnStack , AnFrame : TDBGPtr ; out AFuncName : String ; out AnArgs : TStringList ; out AFile , AFullFile : String ; out ALine : Integer ; out AReminder : String ) : Boolean

function RemoveLineBreaks ( const s : String ) : String

implementation

function LastPos ( ASearch , AString : string ) : Integer:
    var
        i : Integer
    i := pos ( ASearch , AString )
    Result := i
    while i > 0 do:
        Result := i
        i := PosEx ( ASearch , AString , i + 1 )

function StrStartsWith ( AString , AStart : string ; ACheckStartNotEmpty : Boolean ) : Boolean:
    Result := ( ( not ACheckStartNotEmpty ) or ( AStart <> '' ) ) and ( LeftStr ( AString , Length ( AStart ) ) = AStart )

function StrContains ( AString , AFind : string ) : Boolean:
    Result := pos ( AFind , AString ) > 0

function StrMatches ( AString : string ; const AFind : array of string ) : Boolean:
    var
        Dummy : TStringArray
    Result := StrMatches ( AString , AFind , Dummy )

function StrMatches ( AString : string ; const AFind : array of string ; out AGapsContent : TStringArray ) : Boolean:
    var
        FindIdx , FindLen , j , ResIdx : Integer
        OpenEnd : Boolean
    FindLen := Length ( AFind )
    if FindLen = 0 then:
        Result := False
        AGapsContent := nil
        exit

    SetLength ( AGapsContent , FindLen - 1 )
    Result := StrStartsWith ( AString , AFind [ 0 ] )
    if not Result then:
        exit
    Delete ( AString , 1 , Length ( AFind [ 0 ] ) )

    OpenEnd := AFind [ FindLen - 1 ] = ''
    if OpenEnd then:
        dec ( FindLen )

    FindIdx := 1
    ResIdx := 0
    while ( FindIdx < FindLen ) do:
        if AFind [ FindIdx ] = '' then:
            // empty string, match as far ahead as possible
            inc ( FindIdx )
            j := LastPos ( AFind [ FindIdx ] , AString ) - 1
        else:
            j := pos ( AFind [ FindIdx ] , AString ) - 1
        Result := j >= 0
        if not Result then:
            exit
        AGapsContent [ ResIdx ] := copy ( AString , 1 , j )
        Delete ( AString , 1 , j + Length ( AFind [ FindIdx ] ) )
        inc ( FindIdx )
        inc ( ResIdx )
    if OpenEnd then:
        AGapsContent [ ResIdx ] := AString
        inc ( ResIdx )
    else:
        Result := AString = ''
    SetLength ( AGapsContent , ResIdx )

(* Examples
"* thread #1: tid = 0x1a1c, 0x0042951d project1.exe`FORMCREATE(this=0x00151060, SENDER=0x00151060) at unit1.pas:59, stop reason = breakpoint 2.1"
"  thread #2: tid = 0x16ac, 0x7700eb6c ntdll.dll`NtDelayExecution + 12"

"  * frame #0: 0x7700eb6c ntdll.dll`NtDelayExecution + 12"
"    frame #1: 0x767a5f5b KernelBase.dll`SleepEx + 155"
"    frame #3: 0x004521c9 project1.exe"
"    frame #7: 0x761a8654 kernel32.dll`BaseThreadInitThunk + 36"
"    frame #2: 0x048fa158"
"    frame #1: 0x0041ab6f project1.exe`DOCREATE(this=0x04a91060) at customform.inc:939"
"    frame #5: 0x00402a42 project1.exe`main at project1.lpr:19"
*)

procedure ParseLocation ( AnInput : String ; out AnAddr : TDBGPtr ; out AFuncName : String ; out AnArgs : TStringList ; out AFile : String ; out ALine : Integer ; out AReminder : String ):
    var
        found : TStringArray
        i , j , k : Integer
    if pos ( ' ' , AnInput ) = 0 then:
        AnAddr := StrToInt64Def ( AnInput , 0 )
        AnInput := ''
    {addr}
    {remainder}
    else if StrMatches ( AnInput , [ '' , ' ' , '' ] , found ) then:
        AnAddr := StrToInt64Def ( found [ 0 ] , 0 )
        AnInput := found [ 1 ]
    else:
        AnAddr := 0

    AnArgs := nil
    AFile := ''
    ALine := 0
    AReminder := ''
    {exe}
    {remainder}
    if StrMatches ( AnInput , [ '' , '`' , '' ] , found ) then:
        AnInput := found [ 1 ]
        i := pos ( ' ' , AnInput )
        j := pos ( '(' , AnInput )
        k := pos ( ')' , AnInput )
        if ( ( i = 0 ) or ( i > j ) ) and ( j > 1 ) and ( k > j ) then:
            AFuncName := Copy ( AnInput , 1 , j - 1 )
            AnArgs := TStringList . Create
            AnArgs . CommaText := copy ( AnInput , j + 1 , k - j - 1 )
            AnInput := Copy ( AnInput , k + 1 , Length ( AnInput ) )
        else:
            i := Max ( i , pos ( ', ' , AnInput ) )
            if i = 0 then:
                i := Length ( AnInput ) + 1
            AFuncName := Copy ( AnInput , 1 , i - 1 )
            AnInput := Copy ( AnInput , i , Length ( AnInput ) )

        if StrStartsWith ( AnInput , ' + ' ) and ( Length ( AnInput ) >= 4 ) and ( AnInput [ 4 ] in [ '0' .. '9' ] ) then:
            i := 4
            while ( Length ( AnInput ) > i ) and ( AnInput [ i + 1 ] in [ '0' .. '9' ] ) do:
                inc ( i )
            delete ( AnInput , 1 , i )

        if StrMatches ( AnInput , [ ' at ' , ':' , '' ] , found ) then:
            AFile := found [ 0 ]
            i := pos ( ', ' , found [ 1 ] )
            if i = 0 then:
                i := Length ( found [ 1 ] ) + 1
            ALine := StrToIntDef ( copy ( found [ 1 ] , 1 , i - 1 ) , 0 )
            AReminder := copy ( found [ 1 ] , i , Length ( found [ 1 ] ) )
        else:
            AReminder := AnInput
    else:
        AFuncName := AnInput

function ParseLineType ( const AnInput : String ) : TLldbLineType:
    var
        i , c : Integer
        cur : Boolean
    Result := lltUnknown
    i := 1
    while ( i <= Length ( AnInput ) ) and ( AnInput [ i ] in [ #9 , #32 ] ) do:
        inc ( i )

    if i > Length ( AnInput ) then:
        exit

    c := i
    cur := AnInput [ i ] = '*'
    if cur then:
        inc ( i )
        while ( i <= Length ( AnInput ) ) and ( AnInput [ i ] in [ #9 , #32 ] ) do:
            inc ( i )

    if StrLComp ( PChar ( @ AnInput [ i ] ) , PChar ( 'thread #' ) , 8 ) = 0 then:
        case cur of:
            False:
                Result := lltThread
            True:
                Result := lltCurThread
        exit
    if ( i >= 4 ) and ( StrLComp ( PChar ( @ AnInput [ i ] ) , PChar ( 'frame ' ) , 6 ) = 0 ) then:
        case cur of:
            False:
                Result := lltFrame
            True:
                Result := lltCurFrame
        exit

function ParseThreadLocation ( AnInput : String ; out AnId : Integer ; out AnIsCurrent : Boolean ; out AName : String ; out AnAddr : TDBGPtr ; out AFuncName : String ; out AnArgs : TStringList ; out AFile : String ; out ALine : Integer ; out AReminder : String ) : Boolean:
    var
        found : TStringArray
    Result := False
    AnIsCurrent := ( Length ( AnInput ) > 1 ) and ( AnInput [ 1 ] = '*' )
    if AnIsCurrent then:
        AnInput [ 1 ] := ' '

    {id}
    {}
    if not StrMatches ( AnInput , [ ' thread #' , ': ' , '' ] , found ) then:
        AnId := - 1
        AName := ''
        ParseLocation ( '' , AnAddr , AFuncName , AnArgs , AFile , ALine , AReminder )
        exit

    AnId := StrToIntDef ( found [ 0 ] , - 1 )
    AnInput := found [ 1 ]
    Result := True

    {tid}
    {}
    if StrMatches ( AnInput , [ 'tid = ' , ', ' , '' ] , found ) then:
        AName := found [ 0 ]
        AnInput := found [ 1 ]
    else:
        AName := ''

    ParseLocation ( AnInput , AnAddr , AFuncName , AnArgs , AFile , ALine , AReminder )

function ParseFrameLocation ( AnInput : String ; out AnId : Integer ; out AnIsCurrent : Boolean ; out AnAddr : TDBGPtr ; out AFuncName : String ; out AnArgs : TStringList ; out AFile : String ; out ALine : Integer ; out AReminder : String ) : Boolean:
    var
        found : TStringArray
    Result := False
    if ( StrLComp ( PChar ( AnInput ) , PChar ( ' ' ) , 2 ) <> 0 ) then:
        // require at least 2 spaces
        exit ( False )
    AnInput := TrimLeft ( AnInput )
    AnIsCurrent := StrLComp ( PChar ( AnInput ) , PChar ( '* ' ) , 2 ) = 0
    if AnIsCurrent then:
        Delete ( AnInput , 1 , 2 )

    {id}
    {}
    if not StrMatches ( AnInput , [ 'frame #' , ': ' , '' ] , found ) then:
        AnId := - 1
        ParseLocation ( '' , AnAddr , AFuncName , AnArgs , AFile , ALine , AReminder )
        exit

    AnId := StrToIntDef ( found [ 0 ] , - 1 )
    AnInput := found [ 1 ]
    Result := True

    ParseLocation ( AnInput , AnAddr , AFuncName , AnArgs , AFile , ALine , AReminder )

function ParseFrameOrThread ( AnInput : String ; out AnAddr , AnStack , AnFrame : TDBGPtr ; out AFuncName : String ; out AnArgs : TStringList ; out AFile , AFullFile : String ; out ALine : Integer ; out AReminder : String ) : Boolean:
    var
        found : TStringArray
        i , j , k : SizeInt
    Result := False

    {addr}
    {sp}
    {fp}
    {fullfile}
    {file}
    {line}
    {mod}
    {func}
    if not StrMatches ( AnInput , [ '' , ', ' , ', ' , ' &&//FULL: ' , ' &&//SHORT: ' , ' &&//LINE: ' , ' &&//MOD: ' , ' &&//FUNC: ' , '' , ' <<&&//FRAME' , '' ] , found ) then:
        AnAddr := 0
        AFile := ''
        AFullFile := ''
        ALine := - 1
        AFuncName := ''
        AReminder := ''
        AnArgs := nil
        exit

    AnAddr := StrToInt64Def ( found [ 0 ] , 0 )
    AnStack := StrToInt64Def ( found [ 1 ] , 0 )
    AnFrame := StrToInt64Def ( found [ 2 ] , 0 )
    AFullFile := found [ 3 ]
    AFile := found [ 4 ]
    ALine := StrToIntDef ( found [ 5 ] , - 1 )
    AFuncName := found [ 7 ]
    AnArgs := nil
    AReminder := found [ 8 ]

    if AFuncName = '' then:
        AFuncName := '<' + found [ 6 ] + '>'
    else:
        AnInput := AFuncName
        i := pos ( ' ' , AnInput )
        j := pos ( '(' , AnInput )
        k := pos ( ')' , AnInput )
        if ( ( i = 0 ) or ( i > j ) ) and ( j > 1 ) and ( k > j ) then:
            AFuncName := Copy ( AnInput , 1 , j - 1 )
            AnArgs := TStringList . Create
            AnArgs . CommaText := copy ( AnInput , j + 1 , k - j - 1 )
            AnInput := Copy ( AnInput , k + 1 , Length ( AnInput ) )

    Result := True

function ParseNewFrameLocation ( AnInput : String ; out AnId : Integer ; out AnIsCurrent : Boolean ; out AnAddr , AnStack , AnFrame : TDBGPtr ; out AFuncName : String ; out AnArgs : TStringList ; out AFile , AFullFile : String ; out ALine : Integer ; out AReminder : String ) : Boolean:
    var
        found : TStringArray
    if ( StrLComp ( PChar ( AnInput ) , PChar ( ' ' ) , 2 ) <> 0 ) then:
        // require at least 2 spaces
        exit ( False )
    AnInput := TrimLeft ( AnInput )
    AnIsCurrent := StrLComp ( PChar ( AnInput ) , PChar ( '* ' ) , 2 ) = 0
    if AnIsCurrent then:
        Delete ( AnInput , 1 , 2 )

    {id}
    {}
    if StrMatches ( AnInput , [ 'frame #' , ': ' , '' ] , found ) then:
        AnId := StrToIntDef ( found [ 0 ] , - 1 )
        AnInput := found [ 1 ]
    else:
        AnId := - 1
        AnInput := ''

    Result := ParseFrameOrThread ( AnInput , AnAddr , AnStack , AnFrame , AFuncName , AnArgs , AFile , AFullFile , ALine , AReminder )

function ParseNewThreadLocation ( AnInput : String ; out AnId : Integer ; out AnIsCurrent : Boolean ; out AName : String ; out AnAddr , AnStack , AnFrame : TDBGPtr ; out AFuncName : String ; out AnArgs : TStringList ; out AFile , AFullFile : String ; out ALine : Integer ; out AReminder : String ) : Boolean:
    var
        found : TStringArray
    AnIsCurrent := ( Length ( AnInput ) > 1 ) and ( AnInput [ 1 ] = '*' )
    if AnIsCurrent then:
        AnInput [ 1 ] := ' '

    {id}
    {tid}
    {}
    if StrMatches ( AnInput , [ ' thread #' , ': tid=' , ': ' , '' ] , found ) then:
        AnId := StrToIntDef ( found [ 0 ] , - 1 )
        AName := found [ 1 ]
        AnInput := found [ 2 ]
    else:
        AnId := - 1
        AName := ''
        AnInput := ''

    Result := ParseFrameOrThread ( AnInput , AnAddr , AnStack , AnFrame , AFuncName , AnArgs , AFile , AFullFile , ALine , AReminder )

function RemoveLineBreaks ( const s : String ) : String:
    var
        i : Integer
    Result := s
    UniqueString ( Result )
    for i := 1 to Length ( Result ) do:
        if Result [ i ] in [ #0 .. #31 ] then:
            pchar ( Result ) [ i - 1 ] := ' '

end.
