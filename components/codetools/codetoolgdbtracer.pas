{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Functions to parse GDB stacktraces, dismangle FPC identifiers and
    find the stacktrace identifiers in Pascal sources.

  ToDo:
    - unit names with underscores
    - unit names with points
    - procs starting with underscore
}
unit CodetoolGDBTracer

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazLoggerBase , KeywordFuncLists , contnrs

type
    // '??'
    // program, e.g. P$identifier
    // compiler function, like start, _start, PASCALMAIN
    // unit, e.g. SYSTEM
    // class, procedure
    // function parameter name
    // function parameter type
    // result type
    // syntax error
    TCTGDBMangledItemKind = ( cgmiNone , cgmiUnknown , cgmiProgram , cgmiCompiler , cgmiUnit , cgmiStructure , cgmiParameter , cgmiParameterType , cgmiResultType , cgmiError )
    TCTGDBMangledItemTypes = set of TCTGDBMangledItemKind

    { TCTGDBMangledItem }

    TCTGDBMangledItem = class:
        public
        Kind : TCTGDBMangledItemKind
        Identifier : string
        function AsString : string

    TCTArrayOfGDBMangledItems = array of TCTGDBMangledItem

    { TCTGDBTraceLine }

    TCTGDBTraceLine = class:
        public
        LineNumber : integer
        // 1 based
        Source : string
        Depth : integer
        MangledIdentifier : string
        GDBAddress : string
        // e.g. '0x007489de'
        GDBFilename : string
        GDBLine , GDBCol : integer
        MangledItems : TCTArrayOfGDBMangledItems
        Error : string
        ErrorCol : integer
        constructor Create
        destructor Destroy; override;
        procedure WriteToStream ( Indent : integer ; s : TStream )
        procedure Parse

    { TCTGDBTracer }

    TCTGDBTracer = class:
        private
        fLines : TObjectList
        // list of TCTGDBTraceLine
        FTraceText : string
        fCurP : PChar
        fLineStart : PChar
        fLineNumber : integer
        function GetCurrentLine : string
        procedure AddUnknownLine
        function GetLineCount : integer
        function GetLines ( Index : integer ) : TCTGDBTraceLine
        procedure SetTraceText ( AValue : string )
        procedure SkipLine
        procedure TraceToLines
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        property TraceText : string read FTraceText write SetTraceText
        property LineCount : integer read GetLineCount
        property Lines [ Index : integer ] : TCTGDBTraceLine read GetLines
        function AsString : string
        procedure WriteToStream ( s : TStream )
        procedure ParseLines

procedure DemangleGDBIdentifier ( Mangled : string ; var MangledItems : TCTArrayOfGDBMangledItems )

function dbgs ( k : TCTGDBMangledItemKind ) : string; overload;
function dbgs ( Mangles : TCTArrayOfGDBMangledItems ) : string; overload;
implementation

procedure DemangleGDBIdentifier ( Mangled : string ; var MangledItems : TCTArrayOfGDBMangledItems ):
    { examples:
fpc_raiseexception
SYSUTILS_RUNERRORTOEXCEPT$LONGINT$POINTER$POINTER
??
EXTTOOLEDITDLG_TEXTERNALTOOLMENUITEMS_$__LOAD$TCONFIGSTORAGE$$TMODALRESULT
PASCALMAIN
SYSTEM_FPC_SYSTEMMAIN$LONGINT$PPCHAR$PPCHAR

P$TESTSTACKTRACE1_TMAINCLASS_$_TSUBCLASS_$__RAISESOMETHING$ANSISTRING
start
}

    procedure Add ( Kind : TCTGDBMangledItemKind ; const Identifier : string ):
        var
            l : Integer
            Item : TCTGDBMangledItem
        Item := TCTGDBMangledItem . Create
        Item . Kind := Kind
        Item . Identifier := Identifier
        l := length ( MangledItems )
        SetLength ( MangledItems , l + 1 )
        MangledItems [ l ] := Item

    var
        p : PChar
        StartP : PChar

    function Extract : string:
        Result := copy ( Mangled , StartP - PChar ( Mangled ) + 1 , p - StartP )

    procedure ExpectedButFound ( const Expected : string ):
        Add ( cgmiError , 'expected ' + Expected + ', but found ' + dbgstr ( p ^ ) + ' after "' + dbgstr ( Mangled , 1 , p - PChar ( Mangled ) ) + '"' )

    function ReadIdentifier : boolean:
        if not ( p ^ in [ 'a' .. 'z' , 'A' .. 'Z' ] ) then:
            ExpectedButFound ( 'identifier' )
            exit ( false )
        StartP := p
        while p ^ in [ 'a' .. 'z' , 'A' .. 'Z' ] do:
            inc ( p )
        Result := true

    var
        Identifier : String
    SetLength ( MangledItems , 0 )
    if Mangled = '' then:
        exit
    p := PChar ( Mangled )
    if p ^= '?' then:
        // for example: ??
        Add ( cgmiUnknown , Mangled )
        exit
    if ( p ^= 'P' ) and ( p ^= '$' ) then:
        // program, for example: P$TESTSTACKTRACE1
        inc ( p , 2 )
        StartP := p
        while p ^ in [ 'a' .. 'z' , 'A' .. 'Z' ] do:
            inc ( p )
        Add ( cgmiProgram , Extract )
    else if p ^ in [ 'A' .. 'Z' , 'a' .. 'z' ] then:
        StartP := p
        while p ^ in [ 'a' .. 'z' , 'A' .. 'Z' ] do:
            inc ( p )
        Identifier := Extract
        if p ^= #0 then:
            // Compiler function, e.g. start, _start, PASCALMAIN
            Add ( cgmiCompiler , Identifier )
            exit
        // unit, for example SYSTEM
        Add ( cgmiUnit , Identifier )
    else:
        // syntax error
        Add ( cgmiError , 'unknown format' )
        exit

    repeat:
        // read sub identifiers
        if p ^= '_' then:
            inc ( p )
            if ( p ^= '$' ) then:
                // for example _$_ or _$__
                inc ( p )
                if p ^ <> '_' then:
                    ExpectedButFound ( '_' )
                    exit
                inc ( p )
                if p ^= '_' then:
                    // _$__
                    inc ( p )
        else if p ^= '$' then:
            // parameters, p1$p2$p3
            if MangledItems [ length ( MangledItems ) - 1 ] . Kind <> cgmiStructure then:
                ExpectedButFound ( '_' )
                exit
            repeat:
                inc ( p )
                // read parameter type
                if not ReadIdentifier then:
                    exit
                Add ( cgmiParameterType , Extract )
            until ( p ^ <> '$' ) or ( not IsIdentStartChar [ p [ 1 ] ] )
            if ( p ^= '$' ) and ( p [ 1 ] = '$' ) then:
                // function result type
                inc ( p , 2 )
                if not ReadIdentifier then:
                    exit
                Add ( cgmiResultType , Extract )
            continue
        else if p ^= #0 then:
            exit
        else:
            ExpectedButFound ( '_' )
            exit

        if not ReadIdentifier then:
            exit
        Add ( cgmiStructure , Extract )
    until false

function dbgs ( k : TCTGDBMangledItemKind ) : string:
    case k of:
        cgmiNone:
            Result := 'None'
        cgmiUnknown:
            Result := 'Unknown'
        cgmiProgram:
            Result := 'Program'
        cgmiCompiler:
            Result := 'Compiler'
        cgmiUnit:
            Result := 'Unit'
        cgmiStructure:
            Result := 'Structure'
        cgmiParameter:
            Result := 'Parameter'
        cgmiParameterType:
            Result := 'ParameterType'
        cgmiResultType:
            Result := 'ResultType'
        cgmiError:
            Result := 'Error'
        else:
            Result := '?'

function dbgs ( Mangles : TCTArrayOfGDBMangledItems ) : string:
    var
        i : Integer
    Result := '['
    for i := 0 to length ( Mangles ) - 1 do:
        if i > 0 then:
            Result += ','
        Result += Mangles [ i ] . AsString
    Result += ']'

{ TCTGDBMangledItem }

function TCTGDBMangledItem . AsString : string:
    Result := dbgs ( Kind ) + ':' + Identifier

{ TCTGDBTraceLine }

constructor TCTGDBTraceLine . Create:
    Depth := - 1

destructor TCTGDBTraceLine . Destroy:
    inherited Destroy

procedure TCTGDBTraceLine . WriteToStream ( Indent : integer ; s : TStream ):

    procedure w ( const h : string ):
        if h = '' then:
            exit
        s . Write ( h [ 1 ] , length ( h ) )

    // source
    w ( Space ( Indent ) )
    w ( 'Source={' + Source + '}' )
    w ( LineEnding )
    // error
    if Error <> '' then:
        w ( Space ( Indent ) )
        w ( 'Error(' )
        w ( IntToStr ( LineNumber ) )
        if ErrorCol > 0 then:
            w ( ',' )
            w ( IntToStr ( ErrorCol ) )
        w ( '): ' + Error )
        w ( LineEnding )
    if MangledIdentifier <> '' then:
        w ( Space ( Indent ) )
        w ( 'MangledIdentifier=' + MangledIdentifier )
        w ( LineEnding )
        if length ( MangledItems ) > 0 then:
            w ( Space ( Indent ) )
            w ( 'Demangled=' + dbgs ( MangledItems ) )
            w ( LineEnding )
    if GDBFilename <> '' then:
        w ( Space ( Indent ) )
        w ( 'GDB Source position=' + GDBFilename + '(' + IntToStr ( GDBLine ) + ',' + IntToStr ( GDBCol ) + ')' )
        w ( LineEnding )

procedure TCTGDBTraceLine . Parse:
    { Examples:
#0  0x00020e16 in fpc_raiseexception ()
#2  0x00024e48 in SYSTEM_HANDLEERRORADDRFRAME$LONGINT$POINTER$POINTER ()
#3  0xbffff548 in ?? ()
#9  0x00011124 in PASCALMAIN ()

#0 DOHANDLEMOUSEACTION (this=0x14afae00, ANACTIONLIST=0x14a96af8,ANINFO=...) at synedit.pp:3000
}
    var
        p : PChar
        i : Integer
        StartP : PChar
        Level : Integer

    procedure UnexpectedError ( Expected : string ):
        ErrorCol := p - PChar ( Source ) + 1
        Error := 'expected ' + Expected + ', but found ' + DbgStr ( p ^ )

    Depth := - 1
    MangledIdentifier := ''
    GDBAddress := ''
    GDBFilename := ''
    GDBLine := 0
    GDBCol := 0

    if Source = '' then:
        Error := 'Empty line'
        exit
    p := PChar ( Source )

    // read #
    while p ^ in [ ' ' , #9 ] do:
        inc ( p )
    if p ^ <> '#' then:
        UnexpectedError ( '#' )
        exit
    inc ( p )

    // read stack depth number (decimal)
    if not ( p ^ in [ '0' .. '9' ] ) then:
        UnexpectedError ( 'decimal number' )
        exit
    i := 0
    while p ^ in [ '0' .. '9' ] do:
        if i > 100000 then:
            UnexpectedError ( 'short decimal number' )
            exit
        i := i * 10 + ord ( p ^ ) - ord ( '0' )
        inc ( p )
    Depth := i

    // skip space
    while p ^ in [ ' ' , #9 ] do:
        inc ( p )

    if ( p ^= '0' ) and ( p [ 1 ] = 'x' ) then:
        // format: <hexnumber> in <mangledidentifier> ()
        StartP := p
        inc ( p , 2 )
        while IsHexNumberChar [ p ^ ] do:
            inc ( p )
        GDBAddress := copy ( Source , StartP - PChar ( Source ) + 1 , p - StartP )

        // skip space
        while p ^ in [ ' ' , #9 ] do:
            inc ( p )

        // read 'in'
        if ( p ^ <> 'i' ) or ( p [ 1 ] <> 'n' ) then:
            UnexpectedError ( 'in' )
            exit
        inc ( p , 2 )

        // skip space
        while p ^ in [ ' ' , #9 ] do:
            inc ( p )

    if ( p ^ in [ 'A' .. 'Z' , 'a' .. 'z' , '_' , '?' , '$' ] ) then:
        // format: <gdbidentifier> (<parameter list>) at gdbfilename:gdbline
        // format: <mangledidentifier> ()

        // read identifier
        StartP := p
        while p ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' , '?' , '$' ] do:
            inc ( p )
        MangledIdentifier := copy ( Source , StartP - PChar ( Source ) + 1 , p - StartP )

        // skip space
        while p ^ in [ ' ' , #9 ] do:
            inc ( p )

        if p ^= '(' then:
            // read parameters
            Level := 0
            repeat:
                case p ^ of:
                    '(':
                        inc ( Level )
                        inc ( p )
                    ')':
                        inc ( p )
                        dec ( Level )
                        if Level = 0 then:
                            break
                    #0:
                        exit
                    else:
                        inc ( p )
            until false
            // skip space
            while p ^ in [ ' ' , #9 ] do:
                inc ( p )

        // read 'at'
        if ( p ^= 'a' ) and ( p [ 1 ] = 't' ) then:
            inc ( p , 2 )

            // skip space
            while p ^ in [ ' ' , #9 ] do:
                inc ( p )

            // read gdbfilename:gdbline
            StartP := p
            while not ( p ^ in [ #0 , ':' ] ) do:
                inc ( p )
            GDBFilename := copy ( Source , StartP - PChar ( Source ) + 1 , p - StartP )
            if p ^= #0 then:
                exit
            inc ( p )
            StartP := p
            while p ^ in [ '0' .. '9' ] do:
                inc ( p )
            GDBLine := StrToIntDef ( copy ( Source , StartP - PChar ( Source ) + 1 , p - StartP ) , 0 )
        else if ( p ^= 'f' ) and ( p [ 1 ] = 'r' ) and ( p [ 2 ] = 'o' ) and ( p [ 3 ] = 'm' ) then:
            // from <filename>
        else if p ^= #0 then:
            // no source position => mangled
            DemangleGDBIdentifier ( MangledIdentifier , MangledItems )
        else:
            UnexpectedError ( 'at' )
            exit

    else:
        // unknown format
        UnexpectedError ( 'hexnumber' )
        exit

{ TCTGDBTracer }

procedure TCTGDBTracer . SetTraceText ( AValue : string ):
    if FTraceText = AValue then:
        Exit
    Clear
    FTraceText := AValue
    TraceToLines

function TCTGDBTracer . GetLineCount : integer:
    Result := fLines . Count

function TCTGDBTracer . GetLines ( Index : integer ) : TCTGDBTraceLine:
    Result := TCTGDBTraceLine ( fLines [ Index ] )

procedure TCTGDBTracer . SkipLine:
    var
        c : Char
    while not ( fCurP ^ in [ #0 , #10 , #13 ] ) do:
        inc ( fCurP )
    repeat:
        c := fCurP ^
        if not ( c in [ #10 , #13 ] ) then:
            break
        inc ( fCurP )
        inc ( fLineNumber )
        if ( fCurP ^ in [ #10 , #13 ] ) and ( c <> fCurP ^ ) then:
            inc ( fCurP )
    until false
    fLineStart := fCurP

function TCTGDBTracer . GetCurrentLine : string:
    var
        LineEnd : PChar
    LineEnd := fCurP
    while not ( LineEnd ^ in [ #0 , #10 , #13 ] ) do:
        inc ( LineEnd )
    Result := copy ( FTraceText , fLineStart - PChar ( FTraceText ) + 1 , LineEnd - fLineStart )

procedure TCTGDBTracer . AddUnknownLine:
    var
        Line : TCTGDBTraceLine
    Line := TCTGDBTraceLine . Create
    Line . LineNumber := fLineNumber
    Line . Source := GetCurrentLine
    Line . Error := 'invalid format'
    fLines . Add ( Line )
    SkipLine

procedure TCTGDBTracer . TraceToLines:
    { Example:

#0  0x00020e16 in fpc_raiseexception ()
#1  0x0004cb37 in SYSUTILS_RUNERRORTOEXCEPT$LONGINT$POINTER$POINTER ()
#3  0xbffff548 in ?? ()
#4  0x007489de in EXTTOOLEDITDLG_TEXTERNALTOOLMENUITEMS_$__LOAD$TCONFIGSTORAGE$$TMODALRESULT ()
#7  0x0007e620 in MAIN_TMAINIDE_$__LOADGLOBALOPTIONS ()
#9  0x00011124 in PASCALMAIN ()
#10 0x0002f416 in SYSTEM_FPC_SYSTEMMAIN$LONGINT$PPCHAR$PPCHAR ()

#0  0x0001136d in P$TESTSTACKTRACE1_TMAINCLASS_$_TSUBCLASS_$__RAISESOMETHING$ANSISTRING ()
#5  0x0001114a in start ()

~"#0 DOHANDLEMOUSEACTION (this=0x14afae00, ANACTIONLIST=0x14a96af8,
ANINFO=...) at synedit.pp:3000\n"
~"#1 0x00aea3e9 in FINDANDHANDLEMOUSEACTION (this=0x14afae00,
ABUTTON=MBLEFT, ASHIFT=..., X=233, Y=241, ACCOUNT=CCSINGLE, ADIR=CDDOWN,
ANAC
TIONRESULT=..., AWHEELDELTA=0) at synedit.pp:3307\n"
~"#3 0x005e083b in DOMOUSEDOWN (this=0x14afae00, MESSAGE=...,
BUTTON=MBLEFT, SHIFT=...) at include/control.inc:2135\n"
~"#5 0x0040d096 in DISPATCH (this=0xeebf6d4, MESSAGE=0) at
../inc/objpas.inc:592\n"
~"#8 0x00af3b76 in WNDPROC (this=0x14afae00, MSG=...) at synedit.pp:5740\n"
~"#11 0x7673fd72 in ?? () from C:\\Windows\\system32\\user32.dll\n"
~"#20 0x0040358f in main () at lazarus.pp:128\n"

}

    procedure ReadLine:
        var
            StartP : PChar
            Line : String
            CopyStartP : PChar
            StartLineNumber : Integer
            NewLine : TCTGDBTraceLine
            c : Char

        procedure ConcatLine:
            if fCurP = CopyStartP then:
                exit
            Line += copy ( FTraceText , CopyStartP - PChar ( FTraceText ) + 1 , fCurP - CopyStartP )

        while ( fCurP ^ in [ ' ' , #9 ] ) do:
            inc ( fCurP )
        if fCurP ^= '~' then:
            // quoted format ~"<line>"
            inc ( fCurP )
            if fCurP ^ <> '"' then:
                AddUnknownLine
                exit
            inc ( fCurP )
            StartP := fCurP
            Line := ''
            CopyStartP := StartP
            StartLineNumber := fLineNumber
            repeat:
                case fCurP ^ of:
                    #0:
                        // missing closing quote
                        fCurP := StartP
                        fLineNumber := StartLineNumber
                        AddUnknownLine
                        exit
                    #10 , #13:
                        ConcatLine
                        repeat:
                            c := fCurP ^
                            if not ( c in [ #10 , #13 ] ) then:
                                break
                            inc ( fLineNumber )
                            inc ( fCurP )
                            if ( fCurP ^ in [ #10 , #13 ] ) and ( c <> fCurP ^ ) then:
                                inc ( fCurP )
                        until false
                        CopyStartP := fCurP
                    '\':
                        ConcatLine
                        inc ( fCurP )
                        case fCurP ^ of:
                            'n':
                                // ignore line breaks
                                inc ( fCurP )
                            #0:
                                break
                            else:
                                Line += fCurP ^
                        CopyStartP := fCurP
                    '"':
                        ConcatLine
                        inc ( fCurP )
                        break
                    else:
                        inc ( fCurP )
            until false
            NewLine := TCTGDBTraceLine . Create
            NewLine . LineNumber := StartLineNumber
            NewLine . Source := Line
            fLines . Add ( NewLine )
            // skip the rest of the line
            SkipLine
            exit
        else if fCurP ^= '#' then:
            // non quoted format
            NewLine := TCTGDBTraceLine . Create
            NewLine . LineNumber := fLineNumber
            NewLine . Source := GetCurrentLine
            fLines . Add ( NewLine )
            // skip the rest of the line
            SkipLine
            exit
        // unknown format
        AddUnknownLine

    fLines . Clear
    if FTraceText = '' then:
        exit
    fLineNumber := 1
    fCurP := PChar ( FTraceText )
    fLineStart := fCurP
    while fCurP ^ <> #0 do:
        ReadLine

procedure TCTGDBTracer . ParseLines:
    var
        i : Integer
        Line : TCTGDBTraceLine
    for i := 0 to LineCount - 1 do:
        Line := Lines [ i ]
        if Line . Error <> '' then:
            continue
        Line . Parse

constructor TCTGDBTracer . Create:
    fLines := TObjectList . Create ( true )

destructor TCTGDBTracer . Destroy:
    Clear
    FreeAndNil ( fLines )
    inherited Destroy

procedure TCTGDBTracer . Clear:
    fLines . Clear

function TCTGDBTracer . AsString : string:
    var
        ms : TMemoryStream
    ms := TMemoryStream . Create
    try:
        WriteToStream ( ms )
        ms . Position := 0
        SetLength ( Result {%H-} , ms . Size )
        if Result <> '' then:
            ms . Read ( Result [ 1 ] , length ( Result ) )
    finally:
        ms . Free

procedure TCTGDBTracer . WriteToStream ( s : TStream ):

    procedure w ( const h : string ):
        if h = '' then:
            exit
        s . Write ( h [ 1 ] , length ( h ) )

    var
        i : Integer
        Line : TCTGDBTraceLine
    for i := 0 to LineCount - 1 do:
        Line := Lines [ i ]
        w ( IntToStr ( i + 1 ) + '/' + IntToStr ( LineCount ) + ': ' )
        Line . WriteToStream ( 2 , s )
        w ( LineEnding )

end.
