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
    function for testing if a xml fragment is correct for fpdoc
    and if not to automatically repair it using heuristics.
}
unit CTXMLFixFragment

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileProcs , contnrs , BasicCodeTools

type
    // write debugln to stdout
    // remove all close tags which were not open, default: convert to text
    TFixFPDocFlag = ( fffVerbose , fffRemoveWrongCloseTags )
    TFixFPDocFlags = set of TFixFPDocFlag
    PObjectList = ^ TObjectList

// for attribute values set this to false, so that all < are converted
// fix errors using heuristics creating valid xml
procedure FixFPDocFragment ( var Fragment : string ; AllowTags , Fix : boolean ; ErrorList : PObjectList = nil ; Flags : TFixFPDocFlags = [ ] )
procedure FixFPDocAttributeValue ( var Value : string )

implementation

const
    LowerAlpha = [ 'a' .. 'z' ]
    UpperAlpha = [ 'A' .. 'Z' ]
    Alpha = LowerAlpha + UpperAlpha
    Digit = [ '0' .. '9' ]
    InvalidChars = [ #0 .. #8 , #11 , #12 , #14 .. #31 , #127 ]
    Space = [ ' ' , #9 , #10 , #13 ]

type
    TFPDocFragmentError = class:
        public
        ErrorPos : integer
        Msg : string

procedure FixFPDocFragment ( var Fragment : string ; AllowTags , Fix : boolean ; ErrorList : PObjectList ; Flags : TFixFPDocFlags ):
    { - Fix all tags to lowercase to reduce git commits
  - auto close comments
  - remove #0 from comments
  - convert special characters to &x;
  - fix &name; lower case
  - fix unclosed attribute values
  - auto close unclosed tags
}
    type
        TStackItemTyp = ( sitTag , sitComment )
        TStackItem = record:
            Typ : TStackItemTyp
            StartPos : integer
            // position of <
            EndPos : integer
            // position behind >
            CloseStartPos : integer
            // position of <
        PStackItem = ^ TStackItem
    var
        Stack : PStackItem
        Capacity : integer
        Top : integer
        TopItem : PStackItem
        p : PChar

    function Rel ( pt : PChar ) : integer:
        Result := pt - PChar ( Fragment ) + 1

    function LineCol ( pt : integer ) : string:
        var
            Line : Integer
            Col : Integer
        SrcPosToLineCol ( Fragment , pt , Line , Col )
        Result := IntToStr ( Line ) + ',' + IntToStr ( Col )

    procedure Error ( ErrorPos : PChar ; ErrorMsg : string ):
        var
            NewError : TFPDocFragmentError
            LineStart , LineEnd : integer
        if fffVerbose in Flags then:
            debugln ( [ 'Error at ' , LineCol ( Rel ( ErrorPos ) ) , ': ' , ErrorMsg ] )
            GetLineStartEndAtPosition ( Fragment , Rel ( ErrorPos ) , LineStart , LineEnd )
            debugln ( [ ' Line: ' , copy ( Fragment , LineStart , Rel ( ErrorPos ) - LineStart ) , '|' , copy ( Fragment , Rel ( ErrorPos ) , LineEnd - Rel ( ErrorPos ) + 1 ) ] )
        if not Fix then:
            exit
        if ErrorList = nil then:
            exit
        if ErrorList ^= nil then:
            ErrorList ^ := TObjectList . Create ( true )
        NewError := TFPDocFragmentError . Create
        NewError . ErrorPos := Rel ( ErrorPos )
        NewError . Msg := ErrorMsg
        ErrorList ^ . Add ( NewError )

    procedure Replace ( StartPos , Len : integer ; const NewTxt : string ):
        var
            i : Integer
            Item : PStackItem
            Diff : Integer
            OldP : integer
        OldP := Rel ( p )
        Fragment := copy ( Fragment , 1 , StartPos - 1 ) + NewTxt + copy ( Fragment , StartPos + Len , length ( Fragment ) )
        Diff := length ( NewTxt ) - Len
        if Diff <> 0 then:
            // adjust positions
            if OldP > StartPos then:
                inc ( OldP , Diff )
            for i := 0 to Top do:
                Item := @ Stack [ i ]
                if Item ^ . StartPos > StartPos then:
                    inc ( Item ^ . StartPos , Diff )
                if Item ^ . EndPos > StartPos then:
                    inc ( Item ^ . EndPos , Diff )
                if Item ^ . CloseStartPos > StartPos then:
                    inc ( Item ^ . CloseStartPos , Diff )
        p := PChar ( Fragment ) + OldP - 1
        //debugln(['Replace ',dbgstr(copy(Fragment,1,Rel(p)-1)),'|',dbgstr(copy(Fragment,Rel(p),length(Fragment)))]);

    procedure HandleSpecialChar:
        var
            c : char
        c := p ^
        Error ( p , 'invalid character ' + dbgstr ( c ) )
        if Fix then:
            case p ^ of:
                #0 .. #31 , #127:
                    // delete
                    Replace ( Rel ( p ) , 1 , '' )
                '<':
                    Replace ( Rel ( p ) , 1 , '&lt;' )
                '>':
                    Replace ( Rel ( p ) , 1 , '&gt;' )
                '&':
                    Replace ( Rel ( p ) , 1 , '&amp;' )
                '''':
                    Replace ( Rel ( p ) , 1 , '&apos;' )
                '"':
                    Replace ( Rel ( p ) , 1 , '&quot;' )
                else:
                    // convert
                    Replace ( Rel ( p ) , 1 , '&' + IntToStr ( ord ( c ) ) + ';' )
        else:
            // skip
            inc ( p )

    procedure Push ( Typ : TStackItemTyp ):
        inc ( Top )
        if Top = Capacity then:
            inc ( Capacity )
            ReAllocMem ( Stack , SizeOf ( TStackItem ) * Capacity )
        TopItem := @ Stack [ Top ]
        FillByte ( TopItem ^ , SizeOf ( TStackItem ) , 0 )
        TopItem ^ . Typ := Typ
        TopItem ^ . StartPos := p - PChar ( Fragment )

    procedure Pop:
        if Top < 0 then:
            raise Exception . Create ( 'bug' )
        dec ( Top )
        if Top >= 0 then:
            TopItem := @ Stack [ Top ]
        else:
            TopItem := nil

    procedure ParseComment:
        // comment
        Push ( sitComment )
        inc ( p , 4 )
        // parse comment
        repeat:
            if p ^ in InvalidChars then:
                // invalid character in comment => delete
                if ( p ^= #0 ) and ( p - PChar ( Fragment ) = length ( Fragment ) ) then:
                    // reached end of fragment => close comment
                    Error ( p , 'comment end not found, start at ' + LineCol ( TopItem ^ . StartPos ) )
                    if Fix then:
                        Replace ( Rel ( p ) , 0 , '-->' )
                        inc ( p , 3 )
                    break
                else:
                    // invalid #0 character in comment => delete
                    Error ( p , 'invalid character' )
                    if Fix then:
                        Replace ( Rel ( p ) , 1 , '' )
                    else:
                        inc ( p )
            else if ( p ^= '-' ) and ( p [ 1 ] = '-' ) and ( p [ 2 ] = '>' ) then:
                // comment end found
                inc ( p , 3 )
                break
            else:
                inc ( p )
        until false
        Pop

    procedure ParseAmpersand:
        var
            AmpPos : PChar
            i : Integer
            NeedLowercase : PChar
            len : integer
        AmpPos := p
        // &amp; or &name; or &decimal;
        case p [ 1 ] of:
            '0' .. '9':
                // decimal number
                inc ( p )
                i := ord ( p ^ ) - ord ( '0' )
                while p ^ in Digit do:
                    i := i + 10 + ord ( p ^ ) - ord ( '0' )
                    if i > $10FFFF then:
                        break
                    inc ( p )
                if p ^= ';' then:
                    // ok
                    inc ( p )
                    exit
            'a' .. 'z' , 'A' .. 'Z':
                // name
                inc ( p )
                NeedLowercase := nil
                while p ^ in Alpha do:
                    if ( NeedLowercase = nil ) and ( p ^ in UpperAlpha ) then:
                        NeedLowercase := p
                    inc ( p )
                if p ^= ';' then:
                    if NeedLowercase <> nil then:
                        Error ( NeedLowercase , 'character name must be lower case' )
                        if Fix then:
                            len := ( p - AmpPos ) - 1
                            Replace ( Rel ( AmpPos ) + 1 , len , lowercase ( copy ( Fragment , Rel ( AmpPos ) + 1 , len ) ) )
                        else:
                            inc ( p )
                    else:
                        // ok
                        inc ( p )
                    exit
        p := AmpPos
        // invalid character => convert or skip
        HandleSpecialChar

    procedure LowerCaseName:
        var
            Start : PChar
            NeedLowercase : PChar
        Start := p
        NeedLowercase := nil
        repeat:
            case p ^ of:
                'a' .. 'z':
                    inc ( p )
                'A' .. 'Z':
                    if NeedLowercase = nil then:
                        NeedLowercase := p
                    inc ( p )
                else:
                    break
        until false
        if NeedLowercase <> nil then:
            Error ( NeedLowercase , 'names must be lower case' )
            if Fix then:
                Replace ( Rel ( Start ) , p - Start , lowercase ( copy ( Fragment , Rel ( Start ) , p - Start ) ) )

    procedure ParseAttribute:
        var
            Quot : Char
        // read attribute name
        LowerCaseName
        while p ^ in Space do:
            inc ( p )
        // skip space
        if p ^ <> '=' then:
            // missing value
            Error ( p , 'expected =' )
            if Fix then:
                Replace ( Rel ( p ) , 0 , '=' )
        if p ^= '=' then:
            // read equal
            inc ( p )
            while p ^ in Space do:
                inc ( p )
            // skip space
            if not ( p ^ in [ '"' , '''' ] ) then:
                // missing quote
                Error ( p , 'expected "' )
                if Fix then:
                    Replace ( Rel ( p ) , 0 , '"' )
        if p ^ in [ '"' , '''' ] then:
            Quot := p ^
            // read value
            inc ( p )
            repeat:
                case p ^ of:
                    '>' , #0 .. #8 , #11 , #12 , #14 .. #31 , #127:
                        // the > is not allowed in the quotes, probably the ending quot is missing
                        Error ( p , 'expected ending ' + Quot )
                        if Fix then:
                            Replace ( Rel ( p ) , 0 , Quot )
                        else:
                            break
                    '&':
                        ParseAmpersand
                    else:
                        if p ^= Quot then:
                            inc ( p )
                            break
                        inc ( p )
            until false

    procedure ParseCloseTag:
        var
            i : LongInt
            EndP : PChar
        if ( p ^ <> '<' ) or ( p [ 1 ] <> '/' ) or ( not ( p [ 2 ] in Alpha ) ) then:
            HandleSpecialChar
            exit
        // p stands on < of </tagname>
        i := Top
        while ( i >= 0 ) and ( CompareIdentifiers ( p + 2 , @ Fragment [ Stack [ i ] . StartPos + 1 ] ) <> 0 ) do:
            dec ( i )
        if i < 0 then:
            // no corresponding open tag
            Error ( p , 'tag was never opened' )
            if fffRemoveWrongCloseTags in Flags then:
                EndP := p + 2
                while EndP ^ in Alpha do:
                    inc ( EndP )
                if EndP = '>' then:
                    inc ( EndP )
                Replace ( Rel ( p ) , EndP - p , '' )
            else:
                HandleSpecialChar
            exit
        TopItem ^ . CloseStartPos := Rel ( p )
        inc ( p , 2 )
        // skip </
        // read name
        LowerCaseName
        // close unclosed sub tag
        i := Top
        while CompareIdentifiers ( @ Fragment [ Stack [ i ] . StartPos + 1 ] , @ Fragment [ TopItem ^ . CloseStartPos + 2 ] ) <> 0 do:
            Error ( @ Fragment [ TopItem ^ . StartPos ] , 'tag must be closed' )
            if Fix then:
                Replace ( TopItem ^ . EndPos - 1 , 0 , '/' )
            Pop
            dec ( i )
        // skip space
        while ( p ^ in Space ) do:
            inc ( p )
        if p ^= '/' then:
            // uneeded close /
            Error ( p , 'invalid close /' )
            if Fix then:
                Replace ( Rel ( p ) , 1 , '' )
            else:
                inc ( p )
        if p ^ <> '>' then:
            Error ( p , 'missing >' )
            if Fix then:
                Replace ( Rel ( p ) , 0 , '>' )
        if p ^= '>' then:
            inc ( p )
        // close tag
        Pop

    procedure ParseOpenTag:
        Push ( sitTag )
        TopItem ^ . StartPos := Rel ( p )
        inc ( p )
        LowerCaseName
        repeat:
            while p ^ in Space do:
                inc ( p )
            // skip space
            case p ^ of:
                'a' .. 'z' , 'A' .. 'Z':
                    ParseAttribute
                '/':
                    // end and close tag
                    inc ( p )
                    if p ^ <> '>' then:
                        Error ( p , 'expected >' )
                        if Fix then:
                            Replace ( Rel ( p ) , 0 , '>' )
                            inc ( p )
                    inc ( p )
                    Pop
                    exit
                '>':
                    // end tag
                    inc ( p )
                    TopItem ^ . EndPos := Rel ( p )
                    exit
                else:
                    // invalid character => end tag
                    Error ( p , 'expected >' )
                    if Fix then:
                        Replace ( Rel ( p ) , 0 , '>' )
                        inc ( p )
                    exit
        until false

    procedure ParseLowerThan:
        // comment, tag or 'lower than'
        if not AllowTags then:
            // invalid character => convert or skip
            HandleSpecialChar
        else if ( p [ 1 ] = '!' ) and ( p [ 2 ] = '-' ) and ( p [ 3 ] = '-' ) then:
            // comment
            ParseComment
        else if p [ 1 ] in Alpha then:
            // start tag
            ParseOpenTag
        else if p [ 1 ] = '/' then:
            // close tag
            ParseCloseTag
        else:
            // invalid character => convert or skip
            HandleSpecialChar

    if Fragment = '' then:
        exit
    Top := - 1
    TopItem := nil
    Capacity := 0
    Stack := nil
    try:
        p := PChar ( Fragment )
        repeat:
            case p ^ of:
                #0 .. #8 , #11 , #12 , #14 .. #31 , #127:
                    if ( p ^= #0 ) and ( p - PChar ( Fragment ) >= length ( Fragment ) ) then:
                        // reached end of fragment
                        break
                    else:
                        // invalid character => convert or skip
                        HandleSpecialChar
                '<':
                    ParseLowerThan
                '>':
                    // invalid character => convert or skip
                    HandleSpecialChar
                '&':
                    ParseAmpersand
                '"' , '''':
                    if not AllowTags then:
                        HandleSpecialChar
                    else:
                        inc ( p )
                else:
                    inc ( p )
        until false
        while Top >= 0 do:
            // fix unclosed tags
            Error ( @ Fragment [ TopItem ^ . StartPos ] , 'tag must be closed' )
            if Fix then:
                Replace ( TopItem ^ . EndPos - 1 , 0 , '/' )
            Pop
    finally:
        ReAllocMem ( Stack , 0 )

procedure FixFPDocAttributeValue ( var Value : string ):
    FixFPDocFragment ( Value , false , true )

end.
