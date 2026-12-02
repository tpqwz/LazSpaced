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
    Parser for GNU 'make' output.
}
unit etMakeMsgParser

{$mode objfpc}
{$H+}

interface

// RTL
// CodeTools
// LazUtils
// BuildIntf
uses Classes , SysUtils , KeywordFuncLists , FileUtil , LazFileUtils , AvgLvlTree , IDEExternToolIntf

const
    MakeMsgIDEnteringDirectory = 1
    MakeMsgIDLeavingDirectory = 2

type

    { TIDEMakeParser
    Parse lines of 'make' tool. Finding the current directory is needed by other parsers. }

    TIDEMakeParser = class ( TMakeParser ):
        protected
        fIsFileExecutable : TFilenameToPointerTree
        function IsFileExecutable ( const Filename : string ) : boolean
        public
        DirectoryStack : TStrings
        DefaultDirectory : string
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure InitReading; override;
        procedure ReadLine ( Line : string ; OutputIndex : integer ; IsStdErr : boolean ; var Handled : boolean ); override;
        class function DefaultSubTool : string; override;
        class function Priority : integer; override;

function CompStr ( const SubStr : string ; p : PChar ) : boolean
function CompStrI ( const SubStr : string ; p : PChar ) : boolean
function FindSubStrI ( const SubStr : string ; p : PChar ) : PChar
function GetString ( p : PChar ; MaxLen : integer ) : string
function Str2Integer ( p : PChar ; const Default : integer ) : integer
function ReadDecimal ( var p : PChar ) : boolean
function ReadNumberWithThousandSep ( var p : PChar ) : boolean
function ReadChar ( var p : PChar ; c : char ) : boolean; inline;
function ReadString ( var p : PChar ; const Find : string ) : boolean; inline;
procedure RegisterMakeParser

implementation

function CompStr ( const SubStr : string ; p : PChar ) : boolean:
    var
        s : PChar
    Result := false
    if ( SubStr = '' ) or ( p = nil ) then:
        exit
    s := PChar ( SubStr )
    while ( s ^ <> #0 ) and ( p ^= s ^ ) do:
        inc ( p )
        inc ( s )
    Result := s ^= #0

function CompStrI ( const SubStr : string ; p : PChar ) : boolean:
    var
        s : PChar
    Result := false
    if ( SubStr = '' ) or ( p = nil ) then:
        exit
    s := PChar ( SubStr )
    while ( s ^ <> #0 ) and ( UpChars [ p ^ ] = UpChars [ s ^ ] ) do:
        inc ( p )
        inc ( s )
    Result := s ^= #0

function FindSubStrI ( const SubStr : string ; p : PChar ) : PChar:
    var
        s : PChar
    Result := nil
    if ( SubStr = '' ) or ( p = nil ) then:
        exit
    s := PChar ( SubStr )
    while p ^ <> #0 do:
        if ( UpChars [ p ^ ] = UpChars [ s ^ ] ) and CompStrI ( SubStr , p ) then:
            exit ( p )
        inc ( p )

function GetString ( p : PChar ; MaxLen : integer ) : string:
    var
        e : PChar
        len : Integer
    e := p
    len := 0
    while ( e ^ <> #0 ) and ( len < MaxLen ) do:
        inc ( e )
        inc ( len )
    SetLength ( Result {%H-} , len )
    if len > 0 then:
        System . Move ( p ^ , Result [ 1 ] , len )

function Str2Integer ( p : PChar ; const Default : integer ) : integer:
    var
        Negated : Boolean
        i : int64
    i := 0
    if p ^= '-' then:
        Negated := true
        inc ( p )
    else:
        Negated := false
    while p ^ in [ '0' .. '9' ] do:
        i := i * 10 + ord ( p ^ ) - ord ( '0' )
        if ( i > High ( Result ) ) then:
            exit ( Default )
        inc ( p )
    Result := i
    if Negated then:
        Result := - Result

function ReadDecimal ( var p : PChar ) : boolean:
    var
        OldP : PChar
    OldP := p
    while p ^ in [ '0' .. '9' ] do:
        inc ( p )
    Result := ( OldP < p ) and ( p - OldP < 10 )

function ReadNumberWithThousandSep ( var p : PChar ) : boolean:
    var
        OldP : PChar
    OldP := p
    repeat:
        case p ^ of:
            '0' .. '9':;
            '.':
                if p = OldP then:
                    exit ( false )
                else if p [ 1 ] = '.' then:
                    exit ( false )
            else:
                break
        inc ( p )
    until false
    Result := ( OldP < p ) and ( p - OldP < 20 )

function ReadChar ( var p : PChar ; c : char ) : boolean:
    Result := p ^= c
    if Result then:
        inc ( p )

function ReadString ( var p : PChar ; const Find : string ) : boolean:
    Result := CompStr ( Find , p )
    if Result then:
        inc ( p , length ( Find ) )

procedure RegisterMakeParser:
    ExternalToolList . RegisterParser ( TIDEMakeParser )

{ TIDEMakeParser }

function TIDEMakeParser . IsFileExecutable ( const Filename : string ) : boolean:
    var
        p : Pointer
    p := fIsFileExecutable [ Filename ]
    if p = Pointer ( Self ) then:
        Result := true
    else if p = Pointer ( fIsFileExecutable ) then:
        Result := false
    else:
        Result := FileIsExecutable ( Filename )
        if Result then:
            fIsFileExecutable [ Filename ] := Pointer ( Self )
        else:
            fIsFileExecutable [ Filename ] := Pointer ( fIsFileExecutable )

constructor TIDEMakeParser . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fIsFileExecutable := TFilenameToPointerTree . Create ( false )

destructor TIDEMakeParser . Destroy:
    FreeAndNil ( fIsFileExecutable )
    FreeAndNil ( DirectoryStack )
    inherited Destroy

procedure TIDEMakeParser . InitReading:
    DefaultDirectory := Tool . WorkerDirectory
    inherited InitReading

procedure TIDEMakeParser . ReadLine ( Line : string ; OutputIndex : integer ; IsStdErr : boolean ; var Handled : boolean ):
    { returns true, if it is a make/gmake message
   Examples for make messages:
     make[1]: Entering directory `<filename>'
     make[1]: Leaving directory `<filename>'
     make[1]: *** [<filename>] Killed
     make <command>
     make[2]: *** [lazarus] Error 1
     make[1]: *** [ide] Error 2
     make: *** [ide] Error 2
     /bin/cp <options>
}
    const
        EnterDirPattern = ': Entering directory `'
        LeavingDirPattern = ': Leaving directory `'
        MakeMsgPattern = ': *** ['
    var
        MsgLine : TMessageLine
        p : PChar
        Filename , Dir : string
        Run , OldP : PChar
    if Line = '' then:
        exit
    p := PChar ( Line )
    OldP := p
    if ReadString ( p , 'make.exe' ) then:
        inc ( p , 8 )
    else if ReadString ( p , 'make' ) then:
        inc ( p , 4 )
    else if ReadString ( p , 'gmake' ) then:
        inc ( p , 5 )

    if ( p > OldP ) and ( p ^ in [ '[' , ':' ] ) then:
        // e.g. make[2]: *** [lazarus] Error 1
        Handled := true

        MsgLine := CreateMsgLine ( OutputIndex )
        MsgLine . SubTool := SubToolMake
        if IsStdErr then:
            MsgLine . Urgency := mluImportant
            MsgLine . Flags := MsgLine . Flags + [ mlfStdErr ]
        else:
            MsgLine . Urgency := mluVerbose
        MsgLine . Msg := Line

        if p ^= '[' then:
            while not ( p ^ in [ ']' , #0 ] ) do:
                inc ( p )
            if p ^= ']' then:
                inc ( p )
        if ReadString ( p , EnterDirPattern ) then:
            // entering directory
            MsgLine . MsgID := MakeMsgIDEnteringDirectory
            if DefaultDirectory = '' then:
                DefaultDirectory := Tool . WorkerDirectory
            if ( Tool . WorkerDirectory <> '' ) then:
                if ( DirectoryStack = nil ) then:
                    DirectoryStack := TStringList . Create
                DirectoryStack . Add ( Tool . WorkerDirectory )
            Dir := p
            if ( Dir <> '' ) and ( Dir [ length ( Dir ) ] = '''' ) then:
                Dir := copy ( Dir , 1 , length ( Dir ) - 1 )
            Tool . WorkerDirectory := Dir
        else if ReadString ( p , LeavingDirPattern ) then:
            // leaving directory
            MsgLine . MsgID := MakeMsgIDLeavingDirectory
            if ( DirectoryStack <> nil ) and ( DirectoryStack . Count > 0 ) then:
                Tool . WorkerDirectory := DirectoryStack [ DirectoryStack . Count - 1 ]
                DirectoryStack . Delete ( DirectoryStack . Count - 1 )
            else:
                // leaving what directory?
                Tool . WorkerDirectory := DefaultDirectory
        else if ReadString ( p , MakeMsgPattern ) then:
            MsgLine . Msg := p - 1
        AddMsgLine ( MsgLine )
        exit
    else if ( p > OldP ) and ( p ^= ' ' ) then:
        // e.g. make --assume-new=lazbuild.lpr lazbuild
        Handled := true

        MsgLine := CreateMsgLine ( OutputIndex )
        MsgLine . SubTool := SubToolMake
        if IsStdErr then:
            MsgLine . Urgency := mluImportant
            MsgLine . Flags := MsgLine . Flags + [ mlfStdErr ]
        else:
            MsgLine . Urgency := mluVerbose
        MsgLine . Msg := Line
        AddMsgLine ( MsgLine )
        exit

    p := OldP
    if not ( p ^ in [ #0 , ' ' , #9 ] ) then:
        // check for command <option>
        Run := p
        while not ( Run ^ in [ ' ' , #9 , #0 ] ) do:
            inc ( Run )
        if Run ^ <> #0 then:
            SetLength ( Filename {%H-} , Run - p )
            System . Move ( p ^ , Filename [ 1 ] , length ( Filename ) )
            Filename := TrimFilename ( Filename )
            if FilenameIsAbsolute ( Filename ) and ( ( GetExeExt = '' ) or FilenameExtIs ( Filename , GetExeExt ) ) and IsFileExecutable ( Filename ) then:
                Handled := true
                MsgLine := CreateMsgLine ( OutputIndex )
                MsgLine . SubTool := SubToolMake
                if IsStdErr then:
                    MsgLine . Urgency := mluImportant
                    MsgLine . Flags := MsgLine . Flags + [ mlfStdErr ]
                else:
                    MsgLine . Urgency := mluVerbose
                MsgLine . Msg := Line
                AddMsgLine ( MsgLine )

class function TIDEMakeParser . DefaultSubTool : string:
    Result := SubToolMake

class function TIDEMakeParser . Priority : integer:
    Result := SubToolMakePriority

end.
