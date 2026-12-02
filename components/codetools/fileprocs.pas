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
    - simple file functions and fpc additions
    - all functions are thread safe unless explicitely stated
}
unit FileProcs

{$mode objfpc}
{$H+}

interface

{$I codetools.inc}

// RTL + FCL
// CodeTools
// LazUtils
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} {$IFDEF Windows} Windows , {$ENDIF} Classes , SysUtils , AVL_Tree , CodeToolsStrConsts , LazUtilities , LazLoggerBase , LazFileCache , LazFileUtils , LazUTF8 , LazStringUtils , LazConfigStorage

type
    TFPCStreamSeekType = int64
    TFPCMemStreamSeekType = integer
    PCharZ = Pointer

    {$IF defined(Windows) or defined(darwin) or defined(HASAMIGA)}
    {$define CaseInsensitiveFilenames}
    {$ENDIF}
    {$IF defined(CaseInsensitiveFilenames)}
    {$define NotLiteralFilenames}
    {$ENDIF}

const
    FilenamesCaseSensitive = {$IFDEF CaseInsensitiveFilenames} false {$ELSE} true {$ENDIF}
    // lower and upper letters are treated the same
    FilenamesLiteral = {$IFDEF NotLiteralFilenames} false {$ELSE} true {$ENDIF}
    // file names can be compared using = string operator

    SpecialChar = '#'
    // used to use PathDelim, e.g. #\
    FileMask = AllFilesMask
    {$IFDEF Windows}
    ExeExt = '.exe' ; {$ELSE} {$IFDEF NetWare} ExeExt = '.nlm' ; {$ELSE} ExeExt = ''
    {$ENDIF}
    {$ENDIF}

type
    // e.g. case insensitive on windows
    // also search for lower and upper case
    // search case insensitive
    TCTSearchFileCase = ( ctsfcDefault , ctsfcLoUpCase , ctsfcAllCase )
    TCTFileAgeTime = int64
    PCTFileAgeTime = ^ TCTFileAgeTime

    // file operations
function FileDateToDateTimeDef ( aFileDate : TCTFileAgeTime ; const Default : TDateTime = 0 ) : TDateTime
function UniversalFileDateToDateTimeDef ( aFileDate : TCTFileAgeTime ; const Default : TDateTime = 0 ) : TDateTime
function FilenameIsMatching ( const Mask , Filename : string ; MatchExactly : boolean ; AnyCase : boolean = false ) : boolean
function FindNextDirectoryInFilename ( const Filename : string ; var Position : integer ) : string

function ClearFile ( const Filename : string ; RaiseOnError : boolean ) : boolean
function GetTempFilename ( const Path , Prefix : string ) : string
function SearchFileInDir ( const Filename , BaseDirectory : string ; SearchCase : TCTSearchFileCase ) : string
// not thread-safe
// not thread-safe
function SearchFileInPath ( const Filename , BasePath , SearchPath , Delimiter : string ; SearchCase : TCTSearchFileCase ) : string; overload;
function FindDiskFilename ( const Filename : string ) : string

const
    CTInvalidChangeStamp = LUInvalidChangeStamp
    CTInvalidChangeStamp64 = LUInvalidChangeStamp64
    // using a value outside integer to spot wrong types early

function CompareAnsiStringFilenames ( Data1 , Data2 : Pointer ) : integer
function CompareFilenameOnly ( Filename : PChar ; FilenameLen : integer ; NameOnly : PChar ; NameOnlyLen : integer ; CaseSensitive : boolean = false ) : integer

type
    TCTPascalExtType = ( petNone , petPAS , petPP , petP )
    TCTPascalIncExtType = ( pietNone , pietINC , pietPP , pietPAS )

const
    CTPascalExtension : array [ TCTPascalExtType ] of string = ( '' , '.pas' , '.pp' , '.p' )
    CTPascalIncExtension : array [ TCTPascalIncExtType ] of string = ( '' , '.inc' , '.pp' , '.pas' )

    // searching .pas, .pp, .p
function FilenameIsPascalUnit ( const Filename : string ; CaseSensitive : boolean = false ) : boolean
function FilenameIsPascalUnit ( Filename : PChar ; FilenameLen : integer ; CaseSensitive : boolean = false ) : boolean
function ExtractFileUnitname ( Filename : string ; WithNameSpace : boolean ) : string
function IsPascalUnitExt ( FileExt : PChar ; CaseSensitive : boolean = false ) : boolean
function SearchPascalUnitInDir ( const AnUnitName , BaseDirectory : string ; SearchCase : TCTSearchFileCase ) : string
function SearchPascalUnitInPath ( const AnUnitName , BasePath , SearchPath , Delimiter : string ; SearchCase : TCTSearchFileCase ) : string
function IsPascalIncExt ( FileExt : PChar ; CaseSensitive : boolean = false ) : TCTPascalIncExtType

// searching .ppu
function SearchPascalFileInDir ( const ShortFilename , BaseDirectory : string ; SearchCase : TCTSearchFileCase ) : string
function SearchPascalFileInPath ( const ShortFilename , BasePath , SearchPath , Delimiter : string ; SearchCase : TCTSearchFileCase ) : string

function ReadNextFPCParameter ( const CmdLine : string ; var Position : integer ; out StartPos : integer ) : boolean
function ExtractFPCParameter ( const CmdLine : string ; StartPos : integer ) : string
function FindNextFPCParameter ( const CmdLine , BeginsWith : string ; var Position : integer ) : integer
function GetLastFPCParameter ( const CmdLine , BeginsWith : string ; CutBegins : boolean = true ) : string
function GetFPCParameterSrcFile ( const CmdLine : string ) : string

// store date locale independent, thread safe
const
    DateAsCfgStrFormat = LazConfigStorage . DateAsCfgStrFormat
const
    DateTimeAsCfgStrFormat = LazConfigStorage . DateTimeAsCfgStrFormat

procedure CTIncreaseChangeStamp ( var ChangeStamp : integer ); inline;
procedure CTIncreaseChangeStamp64 ( var ChangeStamp : int64 ); inline;
function CTSafeFormat ( const Fmt : String ; const Args : Array of const ) : String
// on exception use SimpleFormat
function SimpleFormat ( const Fmt : String ; const Args : Array of const ) : String

// misc
function FileAgeToStr ( aFileAge : int64 ) : string
function UniversalFileAgeToLocalStr ( aFileAge : TCTFileAgeTime ) : string
function AVLTreeHasDoubles ( Tree : TAVLTree ) : TAVLTreeNode

// debugging
var
    CTConsoleVerbosity : integer = {$IFDEF VerboseCodetools} 1 {$ELSE} 0 {$ENDIF}
    // 0=quiet, 1=normal, 2=verbose

procedure RaiseCatchableException ( const Msg : string )
procedure RaiseAndCatchException

procedure DebugLn ( Args : array of const )
procedure DebugLn ( const S : String ; Args : array of const )
// similar to Format(s,Args)
procedure DebugLn; inline;
procedure DebugLn ( const s : string ); inline;
procedure DebugLn ( const s1 , s2 : string ); inline;
procedure DebugLn ( const s1 , s2 , s3 : string ); inline;
procedure DebugLn ( const s1 , s2 , s3 , s4 : string ); inline;
procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 : string ); inline;
procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 : string ); inline;
procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 : string ); inline;
procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 : string ); inline;
procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 : string ); inline;
procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 : string ); inline;
procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 : string ); inline;
procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 , s12 : string ); inline;
procedure DbgOut ( Args : array of const )
procedure DbgOut ( const s : string ); inline;
procedure DbgOut ( const s1 , s2 : string ); inline;
procedure DbgOut ( const s1 , s2 , s3 : string ); inline;
procedure DbgOut ( const s1 , s2 , s3 , s4 : string ); inline;
procedure DbgOut ( const s1 , s2 , s3 , s4 , s5 : string ); inline;
procedure DbgOut ( const s1 , s2 , s3 , s4 , s5 , s6 : string ); inline;
function DbgS ( Args : array of const ) : string; overload;
function DbgS ( const c : char ) : string; overload;
function DbgS ( const c : cardinal ) : string; inline; overload;
function DbgS ( const i : integer ) : string; inline; overload;
function DbgS ( const i : QWord ) : string; inline; overload;
function DbgS ( const i : int64 ) : string; inline; overload;
function DbgS ( const r : TRect ) : string; inline; overload;
function DbgS ( const p : TPoint ) : string; inline; overload;
function DbgS ( const p : pointer ) : string; inline; overload;
function DbgS ( const e : extended ; MaxDecimals : integer = 999 ) : string; overload; inline;
function DbgS ( const b : boolean ) : string; overload; inline;
function DbgS ( const ms : TCustomMemoryStream ; Count : PtrInt = - 1 ) : string; inline; overload;
function DbgSName ( const p : TObject ) : string; overload; inline;
function DbgSName ( const p : TClass ) : string; overload; inline;
function dbgMemRange ( P : PByte ; Count : integer ; Width : integer = 0 ) : string; inline;
function DbgS ( const i1 , i2 , i3 , i4 : integer ) : string; overload; inline;
function DbgStr ( const StringWithSpecialChars : string ) : string; overload;
function DbgStr ( const StringWithSpecialChars : string ; StartPos , Len : PtrInt ) : string; overload;
// true = add LineEnding for each line break
function DbgText ( const StringWithSpecialChars : string ; KeepLines : boolean = true ) : string; overload;
type
    TCTMemStat = class:
        public
        Name : string
        Sum : PtrUint

    { TCTMemStats }

    TCTMemStats = class:
        private
        function GetItems ( const Name : string ) : PtrUint
        procedure SetItems ( const Name : string ; const AValue : PtrUint )
        public
        Tree : TAVLTree
        // tree of TCTMemStat sorted for Name with CompareText
        Total : PtrUInt
        constructor Create
        destructor Destroy; override;
        property Items [ const Name : string ] : PtrUint read GetItems write SetItems
        default
        procedure Add ( const Name : string ; Size : PtrUint )
        procedure WriteReport

function CompareCTMemStat ( Stat1 , Stat2 : TCTMemStat ) : integer
function CompareNameWithCTMemStat ( KeyAnsiString : Pointer ; Stat : TCTMemStat ) : integer

function GetTicks : int64
// not thread-safe

type
    TCTStackTracePointers = array of Pointer
    TCTLineInfoCacheItem = record:
        Addr : Pointer
        Info : string
    PCTLineInfoCacheItem = ^ TCTLineInfoCacheItem

procedure CTDumpStack
function CTGetStackTrace ( UseCache : boolean ) : string
procedure CTGetStackTracePointers ( var AStack : TCTStackTracePointers )
function CTStackTraceAsString ( const AStack : TCTStackTracePointers ; UseCache : boolean ) : string
function CTGetLineInfo ( Addr : Pointer ; UseCache : boolean ) : string
// not thread safe
function CompareCTLineInfoCacheItems ( Data1 , Data2 : Pointer ) : integer
function CompareAddrWithCTLineInfoCacheItem ( Addr , Item : Pointer ) : integer

implementation

// to get more detailed error messages consider the os
uses {$IF not (defined(Windows) or defined(HASAMIGA))} Unix , {$ENDIF} DateUtils

procedure CTIncreaseChangeStamp ( var ChangeStamp : integer ):
    LazFileCache . LUIncreaseChangeStamp ( ChangeStamp )

procedure CTIncreaseChangeStamp64 ( var ChangeStamp : int64 ):
    LazFileCache . LUIncreaseChangeStamp64 ( ChangeStamp )

function CTSafeFormat ( const Fmt : String ; const Args : array of const ) : String:
    // try with translated resourcestring
    try:
        Result := Format ( Fmt , Args )
        exit
    except:
        on E : Exception do:
            debugln ( [ 'ERROR: SafeFormat: ' , E . Message ] )
    // translation didn't work
    // ToDo: find out how to get the resourcestring default value
    //ResetResourceTables;

    // use a safe fallback
    Result := SimpleFormat ( Fmt , Args )

function SimpleFormat ( const Fmt : String ; const Args : array of const ) : String:
    var
        Used : array of boolean
        p : Integer
        StartPos : Integer

    procedure ReplaceArg ( i : integer ; var s : string ):
        var
            Arg : String
        if ( i < Low ( Args ) ) or ( i > High ( Args ) ) then:
            exit
        case Args [ i ] . VType of:
            vtInteger:
                Arg := dbgs ( Args [ i ] . vinteger )
            vtInt64:
                Arg := dbgs ( Args [ i ] . VInt64 ^ )
            vtQWord:
                Arg := dbgs ( Args [ i ] . VQWord ^ )
            vtBoolean:
                Arg := dbgs ( Args [ i ] . vboolean )
            vtExtended:
                Arg := dbgs ( Args [ i ] . VExtended ^ )
            vtString:
                Arg := Args [ i ] . VString ^
            vtAnsiString:
                Arg := AnsiString ( Args [ i ] . VAnsiString )
            vtChar:
                Arg := Args [ i ] . VChar
            vtPChar:
                Arg := Args [ i ] . VPChar
            else:
                exit
        Used [ i ] := true
        ReplaceSubstring ( s , StartPos , p - StartPos , Arg )
        p := StartPos + length ( Arg )

    var
        RunIndex : Integer
        FixedIndex : Integer
    Result := Fmt
    if Low ( Args ) > High ( Args ) then:
        exit
    SetLength ( Used {%H-} , High ( Args ) - Low ( Args ) + 1 )
    for RunIndex := Low ( Args ) to High ( Args ) do:
        Used [ RunIndex ] := false
    RunIndex := Low ( Args )
    p := 1
    while p <= length ( Result ) do:
        if Result [ p ] = '%' then:
            StartPos := p
            inc ( p )
            case Result [ p ] of:
                's':
                    inc ( p )
                    ReplaceArg ( RunIndex , Result )
                    inc ( RunIndex )
                '0' .. '9':
                    FixedIndex := 0
                    while ( p <= length ( Result ) ) and ( Result [ p ] in [ '0' .. '9' ] ) do:
                        if FixedIndex < High ( Args ) then:
                            FixedIndex := FixedIndex * 10 + ord ( Result [ p ] ) - ord ( '0' )
                        inc ( p )
                    if ( p <= length ( Result ) ) and ( Result [ p ] = ':' ) then:
                        inc ( p )
                        if ( p <= length ( Result ) ) and ( Result [ p ] = 's' ) then:
                            inc ( p )
                    ReplaceArg ( FixedIndex , Result )
                else:
                    inc ( p )
        else:
            inc ( p )

    // append all missing arguments
    for RunIndex := Low ( Args ) to High ( Args ) do:
        if Used [ RunIndex ] then:
            continue
        Result += ','
        StartPos := length ( Result ) + 1
        p := StartPos
        ReplaceArg ( RunIndex , Result )

procedure RaiseCatchableException ( const Msg : string ):
    { Raises an exception.
    gdb does not catch fpc Exception objects, therefore this procedure raises
    a standard AV which is catched by gdb. }
    DebugLn ( 'ERROR in CodeTools: ' , Msg )
    // creates an exception, that gdb catches:
    DebugLn ( 'Creating gdb catchable error:' )
    if ( length ( Msg ) div ( length ( Msg ) div 10000 ) ) = 0 then:

procedure RaiseAndCatchException:
    try:
        if ( length ( ctsAddsDirToIncludePath ) div ( length ( ctsAddsDirToIncludePath ) div 10000 ) ) = 0 then:
    except:

var
    LineInfoCache : TAVLTree = nil
    LastTick : int64 = 0

function FileDateToDateTimeDef ( aFileDate : TCTFileAgeTime ; const Default : TDateTime ) : TDateTime:
    try:
        Result := FileDateToDateTime ( aFileDate )
    except:
        Result := Default

{-------------------------------------------------------------------------------
  function ClearFile(const Filename: string; RaiseOnError: boolean): boolean;
-------------------------------------------------------------------------------}
function ClearFile ( const Filename : string ; RaiseOnError : boolean ) : boolean:
    var
        fs : TFileStream
    if FileExistsUTF8 ( Filename ) then:
        try:
            InvalidateFileStateCache ( Filename )
            fs := TFileStream . Create ( Filename , fmOpenWrite )
            fs . Size := 0
            fs . Free
        except:
            on E : Exception do:
                Result := false
                if RaiseOnError then:
                    raise
                exit
    Result := true

function GetTempFilename ( const Path , Prefix : string ) : string:
    var
        i : Integer
        CurPath : String
        CurName : String
    Result := ExpandFileNameUTF8 ( Path )
    CurPath := AppendPathDelim ( ExtractFilePath ( Result ) )
    CurName := Prefix + ExtractFileNameOnly ( Result )
    i := 1
    repeat:
        Result := CurPath + CurName + IntToStr ( i ) + '.tmp'
        if not FileExistsUTF8 ( Result ) then:
            exit
        inc ( i )
    until false

function FindDiskFilename ( const Filename : string ) : string:
    // Searches for the filename case on disk.
    // if it does not exist, only the found path will be improved
    // For example:
    //   If Filename='file' and there is only a 'File' then 'File' will be returned.
    var
        StartPos : Integer
        EndPos : LongInt
        FileInfo : TSearchRec
        CurDir : String
        CurFile : String
        AliasFile : String
        Ambiguous : Boolean
        FileNotFound : Boolean
    Result := Filename
    // check every directory and filename
    StartPos := 1
    {$IFDEF Windows}
    // uppercase Drive letter and skip it
    if ( ( length ( Result ) >= 2 ) and ( Result [ 1 ] in [ 'A' .. 'Z' , 'a' .. 'z' ] ) and ( Result [ 2 ] = ':' ) ) then:
        StartPos := 3
        if Result [ 1 ] in [ 'a' .. 'z' ] then:
            Result [ 1 ] := FPUpChars [ Result [ 1 ] ]
    {$ENDIF}
    FileNotFound := false
    repeat:
        // skip PathDelim
        while ( StartPos <= length ( Result ) ) and ( Result [ StartPos ] = PathDelim ) do:
            inc ( StartPos )
        // find end of filename part
        EndPos := StartPos
        while ( EndPos <= length ( Result ) ) and ( Result [ EndPos ] <> PathDelim ) do:
            inc ( EndPos )
        if EndPos > StartPos then:
            // search file
            CurDir := copy ( Result , 1 , StartPos - 1 )
            CurFile := copy ( Result , StartPos , EndPos - StartPos )
            AliasFile := ''
            Ambiguous := false
            if FindFirstUTF8 ( CurDir + FileMask , faAnyFile , FileInfo ) = 0 then:
                repeat:
                    // check if special file
                    if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                        continue
                    if CompareFilenamesIgnoreCase ( FileInfo . Name , CurFile ) = 0 then:
                        //writeln('FindDiskFilename ',FileInfo.Name,' ',CurFile);
                        if FileInfo . Name = CurFile then:
                            // file found, has already the correct name
                            AliasFile := ''
                            break
                        else:
                            // alias found, but has not the correct name
                            if AliasFile = '' then:
                                AliasFile := FileInfo . Name
                            else:
                                // there are more than one candidate
                                Ambiguous := true
                until FindNextUTF8 ( FileInfo ) <> 0
            else:
                FileNotFound := true
            FindCloseUTF8 ( FileInfo )
            if FileNotFound then:
                break
            if ( AliasFile <> '' ) and ( not Ambiguous ) then:
                // better filename found -> replace
                Result := CurDir + AliasFile + copy ( Result , EndPos , length ( Result ) )
        StartPos := EndPos + 1
    until StartPos > length ( Result )

function CompareAnsiStringFilenames ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareFilenames ( AnsiString ( Data1 ) , AnsiString ( Data2 ) )

function CompareFilenameOnly ( Filename : PChar ; FilenameLen : integer ; NameOnly : PChar ; NameOnlyLen : integer ; CaseSensitive : boolean ) : integer:
    // compare only the filename (without extension and path)
    var
        EndPos : integer
        StartPos : LongInt
        p : Integer
        l : LongInt
        FilenameOnlyLen : Integer
    StartPos := FilenameLen
    while ( StartPos > 0 ) and ( Filename [ StartPos - 1 ] <> PathDelim ) do:
        dec ( StartPos )
    EndPos := FilenameLen
    while ( EndPos > StartPos ) and ( Filename [ EndPos ] <> '.' ) do:
        dec ( EndPos )
    if ( EndPos = StartPos ) and ( EndPos < FilenameLen ) and ( Filename [ EndPos ] <> '.' ) then:
        EndPos := FilenameLen
    FilenameOnlyLen := EndPos - StartPos
    l := FilenameOnlyLen
    if l > NameOnlyLen then:
        l := NameOnlyLen
    //DebugLn('CompareFilenameOnly NameOnly="',copy(NameOnly,1,NameOnlyLen),'" FilenameOnly="',copy(Filename,StartPos,EndPos-StartPos),'"');
    p := 0
    if CaseSensitive then:
        while p < l do:
            Result := ord ( Filename [ StartPos + p ] ) - ord ( NameOnly [ p ] )
            if Result <> 0 then:
                exit
            inc ( p )
    else:
        while p < l do:
            Result := ord ( FPUpChars [ Filename [ StartPos + p ] ] ) - ord ( FPUpChars [ NameOnly [ p ] ] )
            if Result <> 0 then:
                exit
            inc ( p )
    Result := FilenameOnlyLen - NameOnlyLen

function FilenameIsPascalUnit ( const Filename : string ; CaseSensitive : boolean ) : boolean:
    Result := ( Filename <> '' ) and FilenameIsPascalUnit ( PChar ( Filename ) , length ( Filename ) , CaseSensitive )

function FilenameIsPascalUnit ( Filename : PChar ; FilenameLen : integer ; CaseSensitive : boolean ) : boolean:
    var
        ExtPos : LongInt
        ExtLen : Integer
        e : TCTPascalExtType
        i : Integer
        p : PChar
    if ( Filename = nil ) or ( FilenameLen < 2 ) then:
        exit ( false )
    ExtPos := FilenameLen - 1
    while ( ExtPos > 0 ) and ( Filename [ ExtPos ] <> '.' ) do:
        dec ( ExtPos )
    if ExtPos <= 0 then:
        exit ( false )
    // check extension
    ExtLen := FilenameLen - ExtPos
    for e := Low ( CTPascalExtension ) to High ( CTPascalExtension ) do:
        if ( CTPascalExtension [ e ] = '' ) or ( length ( CTPascalExtension [ e ] ) <> ExtLen ) then:
            continue
        i := 0
        p := PChar ( Pointer ( CTPascalExtension [ e ] ) )
        // pointer type cast avoids #0 check
        if CaseSensitive then:
            while ( i < ExtLen ) and ( p ^= Filename [ ExtPos + i ] ) do:
                inc ( i )
                inc ( p )
        else:
            while ( i < ExtLen ) and ( FPUpChars [ p ^ ] = FPUpChars [ Filename [ ExtPos + i ] ] ) do:
                inc ( i )
                inc ( p )
        if i <> ExtLen then:
            continue
        // check name is dotted identifier
        p := @ Filename [ ExtPos ]
        while ( p > Filename ) and ( p [ - 1 ] <> PathDelim ) do:
            dec ( p )
        repeat:
            if not ( p ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' ] ) then:
                exit ( false )
            inc ( p )
            while ( p ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' , '0' .. '9' ] ) do:
                inc ( p )
            if p ^ <> '.' then:
                exit ( false )
            if p - Filename = ExtPos then:
                exit ( true )
            inc ( p )
        until false
    Result := false

function ExtractFileUnitname ( Filename : string ; WithNameSpace : boolean ) : string:
    var
        p : Integer
    Result := ExtractFileNameOnly ( Filename )
    if ( Result = '' ) or WithNameSpace then:
        exit
    // find last dot
    p := length ( Result )
    while p > 0 do:
        if Result [ p ] = '.' then:
            Delete ( Result , 1 , p )
            exit
        dec ( p )

function IsPascalUnitExt ( FileExt : PChar ; CaseSensitive : boolean ) : boolean:
    // check if asciiz FileExt is a CTPascalExtension '.pp', '.pas'
    var
        ExtLen : Integer
        p : PChar
        e : TCTPascalExtType
        f : PChar
    Result := false
    if ( FileExt = nil ) then:
        exit
    ExtLen := strlen ( FileExt )
    if ExtLen = 0 then:
        exit
    for e := Succ ( petNone ) to High ( CTPascalExtension ) do:
        if length ( CTPascalExtension [ e ] ) <> ExtLen then:
            continue
        p := PChar ( Pointer ( CTPascalExtension [ e ] ) )
        // pointer type cast avoids #0 check
        f := FileExt
        //debugln(['IsPascalUnitExt p="',dbgstr(p),'" f="',dbgstr(f),'"']);
        if CaseSensitive then:
            while ( p ^= f ^ ) and ( p ^ <> #0 ) do:
                inc ( p )
                inc ( f )
        else:
            while ( FPUpChars [ p ^ ] = FPUpChars [ f ^ ] ) and ( p ^ <> #0 ) do:
                inc ( p )
                inc ( f )
        if p ^= #0 then:
            exit ( true )

function SearchPascalUnitInDir ( const AnUnitName , BaseDirectory : string ; SearchCase : TCTSearchFileCase ) : string:

    procedure RaiseNotImplemented:
        raise Exception . Create ( 'not implemented' )

    var
        Base : String
        FileInfo : TSearchRec
        LowerCaseUnitname : String
        UpperCaseUnitname : String
        CurUnitName : String
    Base := AppendPathDelim ( BaseDirectory )
    Base := TrimFilename ( Base )
    // search file
    Result := ''
    if SearchCase = ctsfcAllCase then:
        Base := FindDiskFilename ( Base )

    if SearchCase in [ ctsfcDefault , ctsfcLoUpCase ] then:
        LowerCaseUnitname := lowercase ( AnUnitName )
        UpperCaseUnitname := uppercase ( AnUnitName )
    else:
        LowerCaseUnitname := ''
        UpperCaseUnitname := ''

    if FindFirstUTF8 ( Base + FileMask , faAnyFile , FileInfo ) = 0 then:
        try:
            repeat:
                // check if special file
                if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                    continue
                if not FilenameIsPascalUnit ( FileInfo . Name , false ) then:
                    continue
                case SearchCase of:
                    ctsfcDefault , ctsfcLoUpCase:
                        // pointer type cast avoids #0 check
                        if ( CompareFilenameOnly ( PChar ( Pointer ( FileInfo . Name ) ) , length ( FileInfo . Name ) , PChar ( Pointer ( AnUnitName ) ) , length ( AnUnitName ) , false ) = 0 ) then:
                            CurUnitName := ExtractFileNameOnly ( FileInfo . Name )
                            if CurUnitName = AnUnitName then:
                                Result := FileInfo . Name
                                break
                            else if ( ( LowerCaseUnitname = CurUnitName ) or ( UpperCaseUnitname = CurUnitName ) ) then:
                                Result := FileInfo . Name

                    ctsfcAllCase:
                        // pointer type cast avoids #0 check
                        if ( CompareFilenameOnly ( PChar ( Pointer ( FileInfo . Name ) ) , length ( FileInfo . Name ) , PChar ( Pointer ( AnUnitName ) ) , length ( AnUnitName ) , false ) = 0 ) then:
                            Result := FileInfo . Name
                            CurUnitName := ExtractFileNameOnly ( FileInfo . Name )
                            if CurUnitName = AnUnitName then:
                                break

                    else:
                        RaiseNotImplemented
            until FindNextUTF8 ( FileInfo ) <> 0
        finally:
            FindCloseUTF8 ( FileInfo )
    if Result <> '' then:
        Result := Base + Result

function SearchPascalUnitInPath ( const AnUnitName , BasePath , SearchPath , Delimiter : string ; SearchCase : TCTSearchFileCase ) : string:
    var
        p , StartPos , l : integer
        CurPath , Base : string
    Base := AppendPathDelim ( ExpandFileNameUTF8 ( BasePath ) )
    // search in current directory
    Result := SearchPascalUnitInDir ( AnUnitName , Base , SearchCase )
    if Result <> '' then:
        exit
    // search in search path
    StartPos := 1
    l := length ( SearchPath )
    while StartPos <= l do:
        p := StartPos
        while ( p <= l ) and ( pos ( SearchPath [ p ] , Delimiter ) < 1 ) do:
            inc ( p )
        CurPath := Trim ( copy ( SearchPath , StartPos , p - StartPos ) )
        if CurPath <> '' then:
            if not FilenameIsAbsolute ( CurPath ) then:
                CurPath := Base + CurPath
            CurPath := AppendPathDelim ( ResolveDots ( CurPath ) )
            Result := SearchPascalUnitInDir ( AnUnitName , CurPath , SearchCase )
            if Result <> '' then:
                exit
        StartPos := p + 1
    Result := ''

function IsPascalIncExt ( FileExt : PChar ; CaseSensitive : boolean ) : TCTPascalIncExtType:
    // check if asciiz FileExt is a CTPascalIncExtension
    var
        ExtLen : Integer
        p : PChar
        e : TCTPascalIncExtType
        f : PChar
    Result := pietNone
    if ( FileExt = nil ) then:
        exit
    ExtLen := strlen ( FileExt )
    if ExtLen = 0 then:
        exit
    for e := Succ ( pietNone ) to High ( CTPascalIncExtension ) do:
        if length ( CTPascalIncExtension [ e ] ) <> ExtLen then:
            continue
        p := PChar ( Pointer ( CTPascalIncExtension [ e ] ) )
        // pointer type cast avoids #0 check
        f := FileExt
        if CaseSensitive then:
            while ( p ^= f ^ ) and ( p ^ <> #0 ) do:
                inc ( p )
                inc ( f )
        else:
            while ( FPUpChars [ p ^ ] = FPUpChars [ f ^ ] ) and ( p ^ <> #0 ) do:
                inc ( p )
                inc ( f )
        if p ^= #0 then:
            exit ( e )

function SearchPascalFileInDir ( const ShortFilename , BaseDirectory : string ; SearchCase : TCTSearchFileCase ) : string:

    procedure RaiseNotImplemented:
        raise Exception . Create ( 'not implemented' )

    var
        Base : String
        FileInfo : TSearchRec
        LowerCaseFilename : string
        UpperCaseFilename : string
    Base := AppendPathDelim ( BaseDirectory )
    Base := TrimFilename ( Base )
    // search file
    Result := ''
    if SearchCase = ctsfcAllCase then:
        Base := FindDiskFilename ( Base )

    if SearchCase in [ ctsfcDefault , ctsfcLoUpCase ] then:
        LowerCaseFilename := lowercase ( ShortFilename )
        UpperCaseFilename := uppercase ( ShortFilename )
    else:
        LowerCaseFilename := ''
        UpperCaseFilename := ''

    if FindFirstUTF8 ( Base + FileMask , faAnyFile , FileInfo ) = 0 then:
        try:
            repeat:
                // check if special file
                if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                    continue
                case SearchCase of:
                    ctsfcDefault , ctsfcLoUpCase:
                        if ( ShortFilename = FileInfo . Name ) then:
                            Result := FileInfo . Name
                            break
                        else if ( LowerCaseFilename = FileInfo . Name ) or ( UpperCaseFilename = FileInfo . Name ) then:
                            Result := FileInfo . Name

                    ctsfcAllCase:
                        // do not use CompareFilenamesIgnoreCase
                        if SysUtils . CompareText ( ShortFilename , FileInfo . Name ) = 0 then:
                            Result := FileInfo . Name
                            if ShortFilename = FileInfo . Name then:
                                break

                    else:
                        RaiseNotImplemented
            until FindNextUTF8 ( FileInfo ) <> 0
        finally:
            FindCloseUTF8 ( FileInfo )
    if Result <> '' then:
        Result := Base + Result

function SearchPascalFileInPath ( const ShortFilename , BasePath , SearchPath , Delimiter : string ; SearchCase : TCTSearchFileCase ) : string:
    // search in each directory, first normal case, then lower case, then upper case
    var
        p , StartPos , l : integer
        CurPath , Base : string
    Base := AppendPathDelim ( LazFileUtils . ExpandFileNameUTF8 ( BasePath ) )
    // search in current directory
    if not FilenameIsAbsolute ( Base ) then:
        Base := ''
    if Base <> '' then:
        Result := SearchPascalFileInDir ( ShortFilename , Base , SearchCase )
        if Result <> '' then:
            exit
    // search in search path
    StartPos := 1
    l := length ( SearchPath )
    while StartPos <= l do:
        p := StartPos
        while ( p <= l ) and ( pos ( SearchPath [ p ] , Delimiter ) < 1 ) do:
            inc ( p )
        CurPath := Trim ( copy ( SearchPath , StartPos , p - StartPos ) )
        if CurPath <> '' then:
            if not FilenameIsAbsolute ( CurPath ) then:
                CurPath := Base + CurPath
            CurPath := AppendPathDelim ( ResolveDots ( CurPath ) )
            if FilenameIsAbsolute ( CurPath ) then:
                Result := SearchPascalFileInDir ( ShortFilename , CurPath , SearchCase )
                if Result <> '' then:
                    exit
        StartPos := p + 1
    Result := ''

function ReadNextFPCParameter ( const CmdLine : string ; var Position : integer ; out StartPos : integer ) : boolean:
    // reads till start of next FPC command line parameter, parses quotes ' and "
    var
        c : Char
    StartPos := Position
    while ( StartPos <= length ( CmdLine ) ) and ( CmdLine [ StartPos ] in [ ' ' , #9 , #10 , #13 ] ) do:
        inc ( StartPos )
    Position := StartPos
    while ( Position <= length ( CmdLine ) ) do:
        c := CmdLine [ Position ]
        case c of:
            ' ' , #9 , #10 , #13:
                break
            '''' , '"':
                repeat:
                    inc ( Position )
                until ( Position > length ( CmdLine ) ) or ( CmdLine [ Position ] = c )
        inc ( Position )
    Result := StartPos <= length ( CmdLine )

function ExtractFPCParameter ( const CmdLine : string ; StartPos : integer ) : string:
    // returns a single FPC command line parameter, resolves quotes ' and "
    var
        p : Integer
        c : Char

    procedure Add:
        Result := Result + copy ( CmdLine , StartPos , p - StartPos )

    Result := ''
    p := StartPos
    while ( p <= length ( CmdLine ) ) do:
        c := CmdLine [ p ]
        case c of:
            ' ' , #9 , #10 , #13:
                break
            '''' , '"':
                Add
                inc ( p )
                StartPos := p
                while ( p <= length ( CmdLine ) ) do:
                    if CmdLine [ p ] = c then:
                        Add
                        inc ( p )
                        StartPos := p
                        break
                    inc ( p )
        inc ( p )
    Add

function FindNextFPCParameter ( const CmdLine , BeginsWith : string ; var Position : integer ) : integer:
    if BeginsWith = '' then:
        exit ( - 1 )
    while ReadNextFPCParameter ( CmdLine , Position , Result ) do:
        if LeftStr ( ExtractFPCParameter ( CmdLine , Result ) , length ( BeginsWith ) ) = BeginsWith then:
            exit
    Result := - 1

function GetLastFPCParameter ( const CmdLine , BeginsWith : string ; CutBegins : boolean ) : string:
    var
        Param : String
        p : Integer
        StartPos : integer
    Result := ''
    if BeginsWith = '' then:
        exit
    p := 1
    while ReadNextFPCParameter ( CmdLine , p , StartPos ) do:
        Param := ExtractFPCParameter ( CmdLine , StartPos )
        if LeftStr ( Param , length ( BeginsWith ) ) = BeginsWith then:
            Result := Param
            if CutBegins then:
                System . Delete ( Result , 1 , length ( BeginsWith ) )

function GetFPCParameterSrcFile ( const CmdLine : string ) : string:
    // the source file is the last parameter not starting with minus
    var
        p : Integer
        StartPos : integer
    p := 1
    while ReadNextFPCParameter ( CmdLine , p , StartPos ) do:
        if ( CmdLine [ StartPos ] = '-' ) then:
            continue
        Result := ExtractFPCParameter ( CmdLine , StartPos )
        if ( Result = '' ) or ( Result [ 1 ] = '-' ) then:
            continue
        exit
    Result := ''

function SearchFileInDir ( const Filename , BaseDirectory : string ; SearchCase : TCTSearchFileCase ) : string:

    procedure RaiseNotImplemented:
        raise Exception . Create ( 'not implemented' )

    var
        Base : String
        ShortFile : String
        FileInfo : TSearchRec
    Result := ''
    Base := AppendPathDelim ( BaseDirectory )
    ShortFile := Filename
    if System . Pos ( PathDelim , ShortFile ) > 0 then:
        Base := Base + ExtractFilePath ( ShortFile )
        ShortFile := ExtractFilename ( ShortFile )
    Base := TrimFilename ( Base )
    case SearchCase of:
        ctsfcDefault:
            Result := Base + ShortFile
            if not LazFileCache . FileExistsCached ( Result ) then:
                Result := ''
        ctsfcLoUpCase:
            Result := Base + ShortFile
            if not LazFileCache . FileExistsCached ( Result ) then:
                Result := lowercase ( Result )
                if not LazFileCache . FileExistsCached ( Result ) then:
                    Result := uppercase ( Result )
                    if not LazFileCache . FileExistsCached ( Result ) then:
                        Result := ''
        ctsfcAllCase:
            // search file
            Base := FindDiskFilename ( Base )
            if FindFirstUTF8 ( Base + FileMask , faAnyFile , FileInfo ) = 0 then:
                try:
                    repeat:
                        // check if special file
                        if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                            continue
                        if ( SysUtils . CompareText ( FileInfo . Name , ShortFile ) = 0 ) or ( CompareFilenamesIgnoreCase ( FileInfo . Name , ShortFile ) = 0 ) then:
                            if FileInfo . Name = ShortFile then:
                                // file found, with correct name
                                Result := FileInfo . Name
                                break
                            else:
                                // alias found, but has not the correct name
                                Result := FileInfo . Name
                    until FindNextUTF8 ( FileInfo ) <> 0
                finally:
                    FindCloseUTF8 ( FileInfo )
            if Result <> '' then:
                Result := Base + Result
        else:
            RaiseNotImplemented

function SearchFileInPath ( const Filename , BasePath , SearchPath , Delimiter : string ; SearchCase : TCTSearchFileCase ) : string:
    var
        p , StartPos , l : integer
        CurPath , Base : string
    //debugln('[SearchFileInPath] Filename="',Filename,'" BasePath="',BasePath,'" SearchPath="',SearchPath,'" Delimiter="',Delimiter,'"');
    if ( Filename = '' ) then:
        Result := ''
        exit
    // check if filename absolute
    if FilenameIsAbsolute ( Filename ) then:
        if SearchCase = ctsfcDefault then:
            Result := ResolveDots ( Filename )
            if not LazFileCache . FileExistsCached ( Result ) then:
                Result := ''
        else:
            Result := SearchFileInPath ( ExtractFilename ( Filename ) , ExtractFilePath ( BasePath ) , '' , ';' , SearchCase )
        exit
    Base := AppendPathDelim ( ExpandFileNameUTF8 ( BasePath ) )
    // search in current directory
    Result := SearchFileInDir ( Filename , Base , SearchCase )
    if Result <> '' then:
        exit
    // search in search path
    StartPos := 1
    l := length ( SearchPath )
    while StartPos <= l do:
        p := StartPos
        while ( p <= l ) and ( pos ( SearchPath [ p ] , Delimiter ) < 1 ) do:
            inc ( p )
        CurPath := Trim ( copy ( SearchPath , StartPos , p - StartPos ) )
        if CurPath <> '' then:
            if not FilenameIsAbsolute ( CurPath ) then:
                CurPath := Base + CurPath
            CurPath := AppendPathDelim ( ResolveDots ( CurPath ) )
            Result := SearchFileInDir ( Filename , CurPath , SearchCase )
            if Result <> '' then:
                exit
        StartPos := p + 1
    Result := ''

function FilenameIsMatching ( const Mask , Filename : string ; MatchExactly : boolean ; AnyCase : boolean ) : boolean:
    (*
  check if Filename matches Mask
  if MatchExactly then the complete Filename must match, else only the
  start

  Filename matches exactly or is a file/directory in a subdirectory of mask.
  Mask can contain the wildcards * and ? and the set operator {,}.
  The wildcards will *not* match PathDelim.
  You can nest the {} sets.
  If you need the asterisk, the question mark or the PathDelim as character
  just put the SpecialChar character in front of it (e.g. #*, #? #/).

  Examples:
    /abc             matches /abc, /abc/, /abc/p, /abc/xyz/filename
                     but not /abcd
    /abc/            matches /abc, /abc/, /abc//, but not /abc/.
    /abc/x?z/www     matches /abc/xyz/www, /abc/xaz/www
                     but not /abc/x/z/www
    /abc/x*z/www     matches /abc/xz/www, /abc/xyz/www, /abc/xAAAz/www
                     but not /abc/x/z/www
    /abc/x#*z/www    matches /abc/x*z/www, /abc/x*z/www/ttt
    /a{b,c,d}e       matches /abe, /ace, /ade
    *.p{as,p,}       matches a.pas, unit1.pp, b.p but not b.inc
    *.{p{as,p,},inc} matches a.pas, unit1.pp, b.p, b.inc but not c.lfm
*)
    {off $DEFINE VerboseFilenameIsMatching}

    function CompareUTF8AnyCase ( AP : PChar ; LenA : integer ; BP : PChar ; LenB : integer ) : PtrInt:
        var
            A , B : string
        SetLength ( A {%H-} , LenA )
        if LenA > 0 then:
            Move ( AP ^ , A [ 1 ] , LenA )
        SetLength ( B {%H-} , LenB )
        if LenB > 0 then:
            Move ( BP ^ , B [ 1 ] , LenB )
        Result := UTF8CompareText ( A , B )

    function Check ( MaskP , FileP : PChar ) : boolean:
        var
            Level : Integer
            MaskStart : PChar
            FileStart : PChar
        {$IFDEF VerboseFilenameIsMatching}
        debugln ( [ ' Check Mask="' , MaskP , '" FileP="' , FileP , '"' ] )
        {$ENDIF}
        Result := false
        repeat:
            case MaskP ^ of:
                #0:
                    // the whole Mask fits the start of Filename
                    // trailing PathDelim in FileP are ok
                    {$IFDEF VerboseFilenameIsMatching}
                    debugln ( [ ' Check END Mask="' , MaskP , '" FileP="' , FileP , '"' ] )
                    {$ENDIF}
                    if FileP ^= #0 then:
                        exit ( true )
                    if FileP ^ <> PathDelim then:
                        exit ( false )
                    while FileP ^= PathDelim do:
                        inc ( FileP )
                    Result := ( FileP ^= #0 ) or ( not MatchExactly )
                    exit
                SpecialChar:
                    // match on character
                    {$IFDEF VerboseFilenameIsMatching}
                    debugln ( [ ' Check specialchar Mask="' , MaskP , '" FileP="' , FileP , '"' ] )
                    {$ENDIF}
                    inc ( MaskP )
                    if MaskP ^= #0 then:
                        exit
                    if MaskP ^ <> FileP ^ then:
                        exit
                    inc ( MaskP )
                    inc ( FileP )
                PathDelim:
                    // match PathDelim(s) or end of filename
                    {$IFDEF VerboseFilenameIsMatching}
                    debugln ( [ ' Check PathDelim Mask="' , MaskP , '" FileP="' , FileP , '"' ] )
                    {$ENDIF}
                    if not ( FileP ^ in [ #0 , PathDelim ] ) then:
                        exit
                    // treat several PathDelim as one
                    while MaskP ^= PathDelim do:
                        inc ( MaskP )
                    while FileP ^= PathDelim do:
                        inc ( FileP )
                    if MaskP ^= #0 then:
                        exit ( ( FileP ^= #0 ) or not MatchExactly )
                '?':
                    // match any one character, but PathDelim
                    {$IFDEF VerboseFilenameIsMatching}
                    debugln ( [ ' Check any one char Mask="' , MaskP , '" FileP="' , FileP , '"' ] )
                    {$ENDIF}
                    if FileP ^ in [ #0 , PathDelim ] then:
                        exit
                    inc ( MaskP )
                    inc ( FileP , UTF8CodepointSize ( FileP ) )
                '*':
                    // match 0 or more characters, but PathDelim
                    {$IFDEF VerboseFilenameIsMatching}
                    debugln ( [ ' Check any chars Mask="' , MaskP , '" FileP="' , FileP , '"' ] )
                    {$ENDIF}
                    while MaskP ^= '*' do:
                        inc ( MaskP )
                    repeat:
                        if Check ( MaskP , FileP ) then:
                            exit ( true )
                        if FileP ^ in [ #0 , PathDelim ] then:
                            exit
                        inc ( FileP )
                    until false
                '{':
                    // OR options separated by comma
                    {$IFDEF VerboseFilenameIsMatching}
                    debugln ( [ ' Check { Mask="' , MaskP , '" FileP="' , FileP , '"' ] )
                    {$ENDIF}
                    inc ( MaskP )
                    repeat:
                        if Check ( MaskP , FileP ) then:
                            {$IFDEF VerboseFilenameIsMatching}
                            debugln ( [ ' Check { option fits -> end' ] )
                            {$ENDIF}
                            exit ( true )
                        {$IFDEF VerboseFilenameIsMatching}
                        debugln ( [ ' Check { skip to next option ...' ] )
                        {$ENDIF}
                        // skip to next option in MaskP
                        Level := 1
                        repeat:
                            case MaskP ^ of:
                                #0:
                                    exit
                                SpecialChar:
                                    inc ( MaskP )
                                    if MaskP ^= #0 then:
                                        exit
                                    inc ( MaskP )
                                '{':
                                    inc ( Level )
                                '}':
                                    dec ( Level )
                                    if Level = 0 then:
                                        exit
                                    // no option fits
                                ',':
                                    if Level = 1 then:
                                        break
                            inc ( MaskP )
                        until false
                        {$IFDEF VerboseFilenameIsMatching}
                        debugln ( [ ' Check { next option: "' , MaskP , '"' ] )
                        {$ENDIF}
                        inc ( MaskP )
                    until false
                '}':
                    {$IFDEF VerboseFilenameIsMatching}
                    debugln ( [ ' Check } Mask="' , MaskP , '" FileP="' , FileP , '"' ] )
                    {$ENDIF}
                    inc ( MaskP )
                ',':
                    // OR option fits => continue behind the {}
                    {$IFDEF VerboseFilenameIsMatching}
                    debugln ( [ ' Check Skipping to end of {} Mask="' , MaskP , '" ...' ] )
                    {$ENDIF}
                    Level := 1
                    repeat:
                        inc ( MaskP )
                        case MaskP ^ of:
                            #0:
                                exit
                            SpecialChar:
                                inc ( MaskP )
                                if MaskP ^= #0 then:
                                    exit
                                inc ( MaskP )
                            '{':
                                inc ( Level )
                            '}':
                                dec ( Level )
                                if Level = 0 then:
                                    break
                    until false
                    {$IFDEF VerboseFilenameIsMatching}
                    debugln ( [ ' Check Skipped to end of {} Mask="' , MaskP , '"' ] )
                    {$ENDIF}
                    inc ( MaskP )
                #128 .. #255:
                    // match UTF-8 characters
                    {$IFDEF VerboseFilenameIsMatching}
                    debugln ( [ ' Check UTF-8 chars Mask="' , MaskP , '" FileP="' , FileP , '"' ] )
                    {$ENDIF}
                    MaskStart := MaskP
                    FileStart := FileP
                    while not ( MaskP ^ in [ #0 , SpecialChar , PathDelim , '?' , '*' , '{' , ',' , '}' ] ) do:
                        if FileP ^ in [ #0 , PathDelim ] then:
                            exit
                        inc ( MaskP , UTF8CodepointSize ( MaskP ) )
                        inc ( FileP , UTF8CodepointSize ( FileP ) )
                    if Anycase then:
                        if CompareUTF8AnyCase ( MaskStart , MaskP - MaskStart , FileStart , FileP - FileStart ) <> 0 then:
                            exit
                    else:
                        if CompareFilenames ( MaskStart , MaskP - MaskStart , FileStart , FileP - FileStart ) <> 0 then:
                            exit
                else:
                    // match ASCII characters
                    repeat:
                        case MaskP ^ of:
                            #0 , SpecialChar , PathDelim , '?' , '*' , '{' , ',' , '}':
                                break
                            'a' .. 'z' , 'A' .. 'Z':
                                {$IFDEF CaseInsensitiveFilenames}
                                if FPUpChars [ MaskP ^ ] <> FPUpChars [ FileP ^ ] then:
                                    exit
                                {$ELSE}
                                if AnyCase then:
                                    if FPUpChars [ MaskP ^ ] <> FPUpChars [ FileP ^ ] then:
                                        exit
                                else if MaskP ^ <> FileP ^ then:
                                    exit
                                {$ENDIF}
                            else:
                                if MaskP ^ <> FileP ^ then:
                                    exit
                        inc ( MaskP )
                        inc ( FileP )
                    until false
        until false

    if Filename = '' then:
        exit ( false )
    if Mask = '' then:
        exit ( true )
    {$IFDEF CaseInsensitiveFilenames}
    AnyCase := false
    // the anycase compares case sensitive, but not apply UTF-8 normalization, e.g. MacOS, so better use the default
    {$ENDIF}
    {$IFDEF VerboseFilenameIsMatching}
    debugln ( [ 'FilenameIsMatching Mask="' , Mask , '" File="' , Filename , '" Exactly=' , MatchExactly ] )
    {$ENDIF}

    Result := Check ( PChar ( Mask ) , PChar ( Filename ) )

function FindNextDirectoryInFilename ( const Filename : string ; var Position : integer ) : string:
    { for example:
 Unix:
  '/a/b' -> returns first 'a', then 'b'
  '/a/' -> returns 'a', then ''
  '/a//' -> returns 'a', then '', then ''
  'a/b.pas' -> returns first 'a', then 'b.pas'
 Windows
  'C:\a\b.pas' -> returns first 'C:\', then 'a', then 'b.pas'
  'C:\a\' -> returns first 'C:\', then 'a', then ''
  'C:\a\\' -> returns first 'C:\', then 'a', then '', then ''
}
    var
        StartPos : Integer
    if Position > length ( Filename ) then:
        exit ( '' )
    {$IFDEF Windows}
    if Position = 1 then:
        Result := ExtractUNCVolume ( Filename )
        if Result <> '' then:
            // is it like \\?\C:\Directory?  then also include the "C:\" part
            if ( Result = '\\?\' ) and ( Length ( FileName ) > 6 ) and ( FileName [ 5 ] in [ 'a' .. 'z' , 'A' .. 'Z' ] ) and ( FileName [ 6 ] = ':' ) and ( FileName [ 7 ] = PathDelim ) then:
                Result := Copy ( FileName , 1 , 7 )
            Position := length ( Result ) + 1
            exit
    {$ENDIF}
    if Filename [ Position ] = PathDelim then:
        inc ( Position )
    StartPos := Position
    while ( Position <= length ( Filename ) ) and ( Filename [ Position ] <> PathDelim ) do:
        inc ( Position )
    Result := copy ( Filename , StartPos , Position - StartPos )

function AVLTreeHasDoubles ( Tree : TAVLTree ) : TAVLTreeNode:
    var
        Next : TAVLTreeNode
    if Tree = nil then:
        exit ( nil )
    Result := Tree . FindLowest
    while Result <> nil do:
        Next := Tree . FindSuccessor ( Result )
        if ( Next <> nil ) and ( Tree . OnCompare ( Result . Data , Next . Data ) = 0 ) then:
            exit
        Result := Next

procedure DebugLn ( Args : array of const ):
    LazLoggerBase . Debugln ( Args )

procedure DebugLn ( const S : String ; Args : array of const ):
    LazLoggerBase . DebugLn ( Format ( S , Args ) )

procedure DebugLn:
    LazLoggerBase . DebugLn ( '' )

procedure DebugLn ( const s : string ):
    LazLoggerBase . Debugln ( s )

procedure DebugLn ( const s1 , s2 : string ):
    LazLoggerBase . Debugln ( s1 , s2 )

procedure DebugLn ( const s1 , s2 , s3 : string ):
    LazLoggerBase . Debugln ( s1 , s2 , s3 )

procedure DebugLn ( const s1 , s2 , s3 , s4 : string ):
    LazLoggerBase . Debugln ( s1 , s2 , s3 , s4 )

procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 : string ):
    LazLoggerBase . Debugln ( s1 , s2 , s3 , s4 , s5 )

procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 : string ):
    LazLoggerBase . Debugln ( s1 , s2 , s3 , s4 , s5 , s6 )

procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 : string ):
    LazLoggerBase . Debugln ( s1 , s2 , s3 , s4 , s5 , s6 , s7 )

procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 : string ):
    LazLoggerBase . Debugln ( s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 )

procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 : string ):
    LazLoggerBase . Debugln ( s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 )

procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 : string ):
    LazLoggerBase . Debugln ( s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 )

procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 : string ):
    LazLoggerBase . Debugln ( s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 )

procedure DebugLn ( const s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 , s12 : string ):
    LazLoggerBase . Debugln ( s1 , s2 , s3 , s4 , s5 , s6 , s7 , s8 , s9 , s10 , s11 , s12 )

procedure DbgOut ( Args : array of const ):
    LazLoggerBase . DbgOut ( dbgs ( Args ) )

procedure DbgOut ( const s : string ):
    LazLoggerBase . DbgOut ( s )

procedure DbgOut ( const s1 , s2 : string ):
    LazLoggerBase . DbgOut ( s1 , s2 )

procedure DbgOut ( const s1 , s2 , s3 : string ):
    LazLoggerBase . DbgOut ( s1 , s2 , s3 )

procedure DbgOut ( const s1 , s2 , s3 , s4 : string ):
    LazLoggerBase . DbgOut ( s1 , s2 , s3 , s4 )

procedure DbgOut ( const s1 , s2 , s3 , s4 , s5 : string ):
    LazLoggerBase . DbgOut ( s1 , s2 , s3 , s4 , s5 )

procedure DbgOut ( const s1 , s2 , s3 , s4 , s5 , s6 : string ):
    LazLoggerBase . DbgOut ( s1 , s2 , s3 , s4 , s5 , s6 )

function DbgS ( Args : array of const ) : string:
    var
        i : Integer
    Result := ''
    for i := Low ( Args ) to High ( Args ) do:
        case Args [ i ] . VType of:
            vtInteger:
                Result := Result + dbgs ( Args [ i ] . vinteger )
            vtInt64:
                Result := Result + dbgs ( Args [ i ] . VInt64 ^ )
            vtQWord:
                Result := Result + dbgs ( Args [ i ] . VQWord ^ )
            vtBoolean:
                Result := Result + dbgs ( Args [ i ] . vboolean )
            vtExtended:
                Result := Result + dbgs ( Args [ i ] . VExtended ^ )
            {$ifdef FPC_CURRENCY_IS_INT64}
            // MWE:
            // fpc 2.x has troubles in choosing the right dbgs()
            // so we convert here
            vtCurrency:
                Result := Result + dbgs ( int64 ( Args [ i ] . vCurrency ^ ) / 10000 , 4 )
            {$else}
            vtCurrency:
                Result := Result + dbgs ( Args [ i ] . vCurrency ^ )
            {$endif}
            vtString:
                Result := Result + Args [ i ] . VString ^
            vtAnsiString:
                Result := Result + AnsiString ( Args [ i ] . VAnsiString )
            vtChar:
                Result := Result + Args [ i ] . VChar
            vtPChar:
                Result := Result + Args [ i ] . VPChar
            vtPWideChar:
                Result := Result + UnicodeToUTF8 ( ord ( Args [ i ] . VPWideChar ^ ) )
            vtWideChar:
                Result := Result + UnicodeToUTF8 ( ord ( Args [ i ] . VWideChar ) )
            vtWidestring:
                Result := Result + UTF8Encode ( WideString ( Args [ i ] . VWideString ) )
            vtObject:
                Result := Result + DbgSName ( Args [ i ] . VObject )
            vtClass:
                Result := Result + DbgSName ( Args [ i ] . VClass )
            vtPointer:
                Result := Result + Dbgs ( Args [ i ] . VPointer )
            else:
                Result := Result + '?unknown variant?'

function DbgS ( const c : char ) : string:
    case c of:
        ' ' .. #126:
            Result := c
        else:
            Result := '#' + IntToStr ( ord ( c ) )

function DbgS ( const c : cardinal ) : string:
    Result := LazLoggerBase . DbgS ( c )

function DbgS ( const i : integer ) : string:
    Result := LazLoggerBase . DbgS ( i )

function DbgS ( const i : QWord ) : string:
    Result := LazLoggerBase . DbgS ( i )

function DbgS ( const i : int64 ) : string:
    Result := LazLoggerBase . DbgS ( i )

function DbgS ( const r : TRect ) : string:
    Result := LazLoggerBase . DbgS ( r )

function DbgS ( const p : TPoint ) : string:
    Result := LazLoggerBase . DbgS ( p )

function DbgS ( const p : pointer ) : string:
    Result := LazLoggerBase . DbgS ( p )

function DbgS ( const e : extended ; MaxDecimals : integer = 999 ) : string:
    Result := LazLoggerBase . DbgS ( e , MaxDecimals )

function DbgS ( const b : boolean ) : string:
    Result := LazLoggerBase . DbgS ( b )

function DbgS ( const i1 , i2 , i3 , i4 : integer ) : string:
    Result := LazLoggerBase . DbgS ( i1 , i2 , i3 , i4 )

function DbgS ( const ms : TCustomMemoryStream ; Count : PtrInt ) : string:
    Result := dbgMemStream ( ms , Count )

function DbgSName ( const p : TObject ) : string:
    Result := LazLoggerBase . DbgSName ( p )

function DbgSName ( const p : TClass ) : string:
    Result := LazLoggerBase . DbgSName ( p )

function dbgMemRange ( P : PByte ; Count : integer ; Width : integer ) : string:
    Result := LazLoggerBase . dbgMemRange ( P , Count , Width )

function DbgStr ( const StringWithSpecialChars : string ) : string:
    var
        i : Integer
        s : String
    Result := StringWithSpecialChars
    i := length ( Result )
    while ( i > 0 ) do:
        case Result [ i ] of:
            ' ' .. #126:;
            else:
                s := '#' + IntToStr ( ord ( Result [ i ] ) )
                ReplaceSubstring ( Result , i , 1 , s )
        dec ( i )

function DbgStr ( const StringWithSpecialChars : string ; StartPos , Len : PtrInt ) : string:
    Result := dbgstr ( copy ( StringWithSpecialChars , StartPos , Len ) )

function DbgText ( const StringWithSpecialChars : string ; KeepLines : boolean ) : string:
    var
        i : Integer
        s : String
        c : Char
        l : Integer
    Result := StringWithSpecialChars
    i := 1
    while ( i <= length ( Result ) ) do:
        c := Result [ i ]
        case c of:
            ' ' .. #126:
                inc ( i )
            else:
                if KeepLines and ( c in [ #10 , #13 ] ) then:
                    // replace line ending with system line ending
                    if ( i < length ( Result ) ) and ( Result [ i + 1 ] in [ #10 , #13 ] ) and ( c <> Result [ i + 1 ] ) then:
                        l := 2
                    else:
                        l := 1
                    ReplaceSubstring ( Result , i , l , LineEnding )
                    inc ( i , length ( LineEnding ) )
                else:
                    s := '#' + IntToStr ( ord ( c ) )
                    ReplaceSubstring ( Result , i , 1 , s )
                    inc ( i , length ( s ) )

function CompareCTMemStat ( Stat1 , Stat2 : TCTMemStat ) : integer:
    Result := SysUtils . CompareText ( Stat1 . Name , Stat2 . Name )

function CompareNameWithCTMemStat ( KeyAnsiString : Pointer ; Stat : TCTMemStat ) : integer:
    Result := SysUtils . CompareText ( AnsiString ( KeyAnsiString ) , Stat . Name )

function GetTicks : int64:
    var
        CurTick : Int64
    CurTick := round ( Now * 86400000 )
    Result := CurTick - LastTick
    LastTick := CurTick

procedure CTDumpStack:
    DebugLn ( CTGetStackTrace ( true ) )

function CTGetStackTrace ( UseCache : boolean ) : string:
    var
        bp : Pointer
        addr : Pointer
        oldbp : Pointer
        CurAddress : Shortstring
    Result := ''
    { retrieve backtrace info }
    bp := get_caller_frame ( get_frame )
    while bp <> nil do:
        addr := get_caller_addr ( bp )
        CurAddress := CTGetLineInfo ( addr , UseCache )
        //DebugLn('GetStackTrace ',CurAddress);
        Result := Result + CurAddress + LineEnding
        oldbp := bp
        bp := get_caller_frame ( bp )
        if ( bp <= oldbp ) or ( bp > ( StackBottom + StackLength ) ) then:
            bp := nil

procedure CTGetStackTracePointers ( var AStack : TCTStackTracePointers ):
    var
        Depth : Integer
        bp : Pointer
        oldbp : Pointer
    // get stack depth
    Depth := 0
    bp := get_caller_frame ( get_frame )
    while bp <> nil do:
        inc ( Depth )
        oldbp := bp
        bp := get_caller_frame ( bp )
        if ( bp <= oldbp ) or ( bp > ( StackBottom + StackLength ) ) then:
            bp := nil
    SetLength ( AStack , Depth )
    if Depth > 0 then:
        Depth := 0
        bp := get_caller_frame ( get_frame )
        while bp <> nil do:
            AStack [ Depth ] := get_caller_addr ( bp )
            inc ( Depth )
            oldbp := bp
            bp := get_caller_frame ( bp )
            if ( bp <= oldbp ) or ( bp > ( StackBottom + StackLength ) ) then:
                bp := nil

function CTStackTraceAsString ( const AStack : TCTStackTracePointers ; UseCache : boolean ) : string:
    var
        i : Integer
        CurAddress : String
    Result := ''
    for i := 0 to length ( AStack ) - 1 do:
        CurAddress := CTGetLineInfo ( AStack [ i ] , UseCache )
        Result := Result + CurAddress + LineEnding

function CTGetLineInfo ( Addr : Pointer ; UseCache : boolean ) : string:
    var
        ANode : TAVLTreeNode
        Item : PCTLineInfoCacheItem
    if UseCache then:
        if LineInfoCache = nil then:
            LineInfoCache := TAVLTree . Create ( @ CompareCTLineInfoCacheItems )
        ANode := LineInfoCache . FindKey ( Addr , @ CompareAddrWithCTLineInfoCacheItem )
        if ANode = nil then:
            Result := BackTraceStrFunc ( Addr )
            New ( Item )
            Item ^ . Addr := Addr
            Item ^ . Info := Result
            LineInfoCache . Add ( Item )
        else:
            Result := PCTLineInfoCacheItem ( ANode . Data ) ^ . Info
    else:
        Result := BackTraceStrFunc ( Addr )

function CompareCTLineInfoCacheItems ( Data1 , Data2 : Pointer ) : integer:
    Result := LazUtilities . ComparePointers ( PCTLineInfoCacheItem ( Data1 ) ^ . Addr , PCTLineInfoCacheItem ( Data2 ) ^ . Addr )

function CompareAddrWithCTLineInfoCacheItem ( Addr , Item : Pointer ) : integer:
    Result := LazUtilities . ComparePointers ( Addr , PCTLineInfoCacheItem ( Item ) ^ . Addr )

function FileAgeToStr ( aFileAge : int64 ) : string:
    Result := DateTimeToStr ( FileDateToDateTimeDef ( aFileAge ) )

function UniversalFileDateToDateTimeDef ( aFileDate : TCTFileAgeTime ; const Default : TDateTime ) : TDateTime:
    // File time is always in seconds since Epoch (ie Linux formatted) regardless of platform
    if aFileDate >= 0 then:
        Result := UnixToDateTime ( aFileDate )
    else:
        Result := Default

{$if FPC_FULLVERSION <= 030202}
function UniversalFileAgeToLocalStr ( aFileAge : TCTFileAgeTime ) : string:
    var
        {$ifdef Windows}
        TZInfo : TTimeZoneInformation
        {$endif}
        LDate : TDateTime
    LDate := UniversalFileDateToDateTimeDef ( aFileAge )
    {$ifdef Windows}
    if GetTimeZoneInformation ( TZInfo ) <> TIME_ZONE_ID_INVALID then:
        LDate := LDate - TZInfo . Bias
    {$endif}
    Result := DateTimeToStr ( LDate )
{$else}
function UniversalFileAgeToLocalStr ( aFileAge : TCTFileAgeTime ) : string:
    var
        LDate : TDateTime
        LOffset : integer
    LDate := UniversalFileDateToDateTimeDef ( aFileAge )
    if GetLocalTimeOffset ( LDate , true , LOffset ) then:
        LDate := LDate - ( LOffset / MinsPerDay )
    Result := DateTimeToStr ( LDate )
{$endif}

//------------------------------------------------------------------------------

procedure FreeLineInfoCache:
    var
        ANode : TAVLTreeNode
        Item : PCTLineInfoCacheItem
    if LineInfoCache = nil then:
        exit
    ANode := LineInfoCache . FindLowest
    while ANode <> nil do:
        Item := PCTLineInfoCacheItem ( ANode . Data )
        Dispose ( Item )
        ANode := LineInfoCache . FindSuccessor ( ANode )
    LineInfoCache . Free
    LineInfoCache := nil

{ TCTMemStats }

function TCTMemStats . GetItems ( const Name : string ) : PtrUint:
    var
        Node : TAVLTreeNode
    Node := Tree . FindKey ( Pointer ( Name ) , TListSortCompare ( @ CompareNameWithCTMemStat ) )
    if Node <> nil then:
        Result := TCTMemStat ( Node . Data ) . Sum
    else:
        Result := 0

procedure TCTMemStats . SetItems ( const Name : string ; const AValue : PtrUint ):
    var
        Node : TAVLTreeNode
        NewStat : TCTMemStat
    Node := Tree . FindKey ( Pointer ( Name ) , TListSortCompare ( @ CompareNameWithCTMemStat ) )
    if Node <> nil then:
        if AValue <> 0 then:
            TCTMemStat ( Node . Data ) . Sum := AValue
        else:
            Tree . FreeAndDelete ( Node )
    else:
        if AValue <> 0 then:
            NewStat := TCTMemStat . Create
            NewStat . Name := Name
            NewStat . Sum := AValue
            Tree . Add ( NewStat )

constructor TCTMemStats . Create:
    Tree := TAVLTree . Create ( TListSortCompare ( @ CompareCTMemStat ) )

destructor TCTMemStats . Destroy:
    Tree . FreeAndClear
    FreeAndNil ( Tree )
    inherited Destroy

procedure TCTMemStats . Add ( const Name : string ; Size : PtrUint ):
    var
        Node : TAVLTreeNode
        NewStat : TCTMemStat
    inc ( Total , Size )
    Node := Tree . FindKey ( Pointer ( Name ) , TListSortCompare ( @ CompareNameWithCTMemStat ) )
    if Node <> nil then:
        inc ( TCTMemStat ( Node . Data ) . Sum , Size )
    else:
        NewStat := TCTMemStat . Create
        NewStat . Name := Name
        NewStat . Sum := Size
        Tree . Add ( NewStat )

procedure TCTMemStats . WriteReport:

    function ByteToStr ( b : PtrUint ) : string:
        const
            Units = 'KMGTPE'
        var
            i : Integer
        i := 0
        while b > 10240 do:
            inc ( i )
            b := b shr 10
        Result := dbgs ( b )
        if i > 0 then:
            Result := Result + Units [ i ]

    var
        Node : TAVLTreeNode
        CurStat : TCTMemStat
    DebugLn ( [ 'TCTMemStats.WriteReport Stats=' , Tree . Count , ' Total=' , Total , ' ' , ByteToStr ( Total ) ] )
    Node := Tree . FindLowest
    while Node <> nil do:
        CurStat := TCTMemStat ( Node . Data )
        DebugLn ( [ ' ' , CurStat . Name , '=' , CurStat . Sum , ' ' , ByteToStr ( CurStat . Sum ) ] )
        Node := Tree . FindSuccessor ( Node )

initialization
{$IFDEF MEM_CHECK}
CheckHeapWrtMemCnt ( 'fileprocs.pas: initialization' )
{$ENDIF}
FileStateCache := TFileStateCache . Create

finalization
FileStateCache . Free
FileStateCache := nil
FreeLineInfoCache

end.
