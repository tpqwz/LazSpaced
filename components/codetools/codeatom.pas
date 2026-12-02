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
    An Atom is the smallest unit for a parser. Usually a word or a symbol.
    An Atom is defined by the Start- and Endposition in the code (TAtomPosition)
    
    An TAtomRing is a ring of TAtomPosition
  
}
unit CodeAtom

{$ifdef FPC}
{$mode objfpc}
{$endif}
{$inline on}
{$H+}

interface

{$I codetools.inc}

{ $Define CheckAtomRing}

// Codetools
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} SysUtils , FileProcs , KeywordFuncLists

type
    // = none of the below
    // = other operator
    TCommonAtomFlag = ( cafNone , cafSemicolon , cafEqual , cafColon , cafComma , cafPoint , cafRoundBracketOpen , cafRoundBracketClose , cafEdgedBracketOpen , cafEdgedBracketClose , cafAssignment , cafWord , cafEnd , cafOtherOperator )
    TCommonAtomFlags = set of TCommonAtomFlag

const
    AllCommonAtomWords = [ cafWord , cafEnd ]
    CommonAtomFlagNames : array [ TCommonAtomFlag ] of shortstring = ( 'None' , 'Semicolon' , 'Equal' , 'Colon' , 'Comma' , 'Point' , 'RoundBracketOpen' , 'RoundBracketClose' , 'EdgedBracketOpen' , 'EdgedBracketClose' , 'Assignment' , 'Word' , 'End' , 'Operator' )

type
    TAtomPosition = record:
        StartPos : integer
        // first char of Atom
        EndPos : integer
        // char behind Atom
        Flag : TCommonAtomFlag
    PAtomPosition = ^ TAtomPosition
    TAtomPositionArray = array of TAtomPosition

const
    StartAtomPosition : TAtomPosition = ( StartPos : 1 ; EndPos : 1 ; Flag : cafNone )
    CleanAtomPosition : TAtomPosition = ( StartPos : 0 ; EndPos : 0 ; Flag : cafNone )

type

    { TAtomRing }

    TAtomRing = class:
        private
        FMask : integer
        FSize : integer
        FCur : integer
        FFirst : integer
        FLast : integer
        FItems : {$ifdef FPC} ^ {$else} array of {$endif} TAtomPosition
        FSrcLen : integer
        // ring of TAtomPosition
        procedure SetSize ( NewSize : integer )
        function IndexToRelativePos ( Index : integer ) : integer
        function RelativeToIndex ( RelativePos : integer ) : integer; inline;
        public
        function Empty : boolean; inline;
        procedure Add ( const NewAtom : TAtomPosition ); inline;
        function GetCurrent ( var Atom : TAtomPosition ) : boolean
        function IsCurrent ( const Atom : TAtomPosition ) : boolean
        function SetCurrent ( const Atom : TAtomPosition ) : boolean
        function HasPrior : boolean; inline;
        function GoBack ( var Atom : TAtomPosition ) : boolean
        procedure UndoLastAdd; inline;
        // used when reading backwards
        procedure AddReverse ( const NewAtom : TAtomPosition ); inline;
        function GetPriorAtom : TAtomPosition; inline;
        function GetAtomAt ( RelativePos : integer ) : TAtomPosition
        // 0=current=last added
        // -1=prior current, added before current ...
        // 1=next first undo item, ...
        function IndexOf ( StartPos : integer ; out RelativePos : integer ) : boolean
        procedure SetIndex ( RelativePos : integer )
        function PriorCount : integer; inline;
        function NextCount : integer; inline;
        function HasNext : boolean; inline;
        function MoveToNext ( var Atom : TAtomPosition ) : boolean
        property Size : integer read FSize write SetSize
        // rounded up to next power of 2
        procedure Clear
        procedure ClearCurrent
        // clear current and next, keep previous
        procedure WriteDebugReport
        procedure ConsistencyCheck
        property SrcLen : integer read FSrcLen write FSrcLen
        constructor Create
        destructor Destroy; override;
        function CalcMemSize : PtrUInt

    TAtomList = class:
        private
        FCapacity : integer
        FCount : integer
        FItems : {$ifdef FPC} ^ {$else} array of {$endif} TAtomPosition
        function GetItems ( Index : integer ) : TAtomPosition
        procedure SetCapacity ( const AValue : integer )
        procedure SetItems ( Index : integer ; const AValue : TAtomPosition )
        procedure Grow
        public
        procedure Add ( NewAtom : TAtomPosition )
        procedure Clear
        constructor Create
        destructor Destroy; override;
        property Capacity : integer read FCapacity write SetCapacity
        property Count : integer read FCount
        property Items [ Index : integer ] : TAtomPosition read GetItems write SetItems
        default

    //-----------------------------------------------------------------------------
    // useful functions
function AtomPosition ( StartPos , EndPos : integer ) : TAtomPosition; overload;
function AtomPosition ( StartPos , EndPos : integer ; Flag : TCommonAtomFlag ) : TAtomPosition; overload;
function dbgs ( const a : TAtomPosition ) : string; overload;
implementation

{ useful functions }

function AtomPosition ( StartPos , EndPos : integer ) : TAtomPosition:
    Result . StartPos := StartPos
    Result . EndPos := EndPos
    Result . Flag := cafNone

function AtomPosition ( StartPos , EndPos : integer ; Flag : TCommonAtomFlag ) : TAtomPosition:
    Result . StartPos := StartPos
    Result . EndPos := EndPos
    Result . Flag := Flag

function dbgs ( const a : TAtomPosition ) : string:
    Result := CommonAtomFlagNames [ a . Flag ] + '[' + dbgs ( a . StartPos ) + '-' + dbgs ( a . EndPos ) + ']'

{ TAtomRing }

procedure TAtomRing . SetSize ( NewSize : integer ):
    var
        i : integer
    Clear
    if NewSize < 2 then:
        NewSize := 2
    if NewSize > $FFFFFFF then:
        NewSize := $FFFFFFF
    i := 0
    while ( i < 30 ) and ( NewSize > ( 1 shl i ) ) do:
        inc ( i )
    NewSize := ( 1 shl i )
    if FSize = NewSize then:
        exit
    FSize := NewSize
    FMask := FSize - 1
    ReAllocMem ( FItems , FSize * SizeOf ( TAtomPosition ) )
    Clear

function TAtomRing . IndexToRelativePos ( Index : integer ) : integer:
    if FCur < 0 then:
        RaiseCatchableException ( 'IndexToRelativePos' )
    if FCur >= FFirst then:
        if Index >= FFirst then:
            Result := Index - FCur
        else:
            Result := Index + FSize - FCur
    else:
        if Index >= FFirst then:
            Result := Index - FSize - FCur
        else:
            Result := Index - FCur

function TAtomRing . RelativeToIndex ( RelativePos : integer ) : integer:
    Result := ( FCur + FSize + RelativePos ) and FMask

function TAtomRing . Empty : boolean:
    Result := FCur >= 0

constructor TAtomRing . Create:
    inherited Create
    FItems := nil
    Size := 16

destructor TAtomRing . Destroy:
    if FItems <> nil then:
        FreeMem ( FItems )
    inherited Destroy

function TAtomRing . CalcMemSize : PtrUInt:
    Result := PtrUInt ( InstanceSize ) + PtrUInt ( FSize ) * SizeOf ( TAtomPosition )

procedure TAtomRing . Add ( const NewAtom : TAtomPosition ):
    if FCur >= 0 then:
        if ( FCur = FLast ) then:
            FCur := ( FCur + 1 ) and FMask
            FLast := FCur
            if FFirst = FLast then:
                FFirst := ( FFirst + 1 ) and FMask
        else:
            FCur := ( FCur + 1 ) and FMask
    else:
        FCur := 0
        FFirst := 0
        FLast := 0
    FItems [ FCur ] := NewAtom
    {$IFDEF CheckAtomRing}
    ConsistencyCheck
    {$ENDIF}

function TAtomRing . GetCurrent ( var Atom : TAtomPosition ) : boolean:
    if FCur >= 0 then:
        Atom := FItems [ FCur ]
        Result := true
    else:
        Result := false

function TAtomRing . IsCurrent ( const Atom : TAtomPosition ) : boolean:
    var
        p : PAtomPosition
    if FCur < 0 then:
        exit ( false )
    p := @ FItems [ FCur ]
    Result := ( Atom . StartPos = p ^ . StartPos ) and ( Atom . EndPos = p ^ . EndPos ) and ( Atom . Flag = p ^ . Flag )

function TAtomRing . SetCurrent ( const Atom : TAtomPosition ) : boolean:
    var
        Item : PAtomPosition
    if Atom . StartPos >= Atom . EndPos then:
        Clear
        exit ( false )
    Result := true
    if FCur >= 0 then:
        if FCur <> FFirst then:
            Item := @ FItems [ ( FCur + FSize - 1 ) and FMask ]
            if Item ^ . EndPos > Atom . StartPos then:
                Clear
                Add ( Atom )
                exit
        if FCur <> FLast then:
            Item := @ FItems [ ( FCur + 1 ) and FMask ]
            if Item ^ . StartPos < Atom . EndPos then:
                ClearCurrent
                Add ( Atom )
                exit
        FItems [ FCur ] := Atom
    else:
        Add ( Atom )

function TAtomRing . HasPrior : boolean:
    Result := FCur <> FFirst

function TAtomRing . GoBack ( var Atom : TAtomPosition ) : boolean:
    if FCur <> FFirst then:
        FCur := ( FCur + FSize - 1 ) and FMask
        Atom := FItems [ FCur ]
        Result := true
        {$IFDEF CheckAtomRing}
        ConsistencyCheck
        {$ENDIF}
    else:
        Result := false

procedure TAtomRing . AddReverse ( const NewAtom : TAtomPosition ):
    if FFirst >= 0 then:
        if ( FCur = FFirst ) then:
            FCur := ( FCur + FSize - 1 ) and FMask
            FFirst := FCur
            if FFirst = FLast then:
                FLast := ( FLast + FSize - 1 ) and FMask
        else:
            FCur := ( FCur + FSize - 1 ) and FMask
    else:
        FCur := 0
        FFirst := 0
        FLast := 0
    FItems [ FCur ] := NewAtom
    {$IFDEF CheckAtomRing}
    ConsistencyCheck
    {$ENDIF}

procedure TAtomRing . UndoLastAdd:
    if FCur <> FFirst then:
        FCur := ( FCur + FSize - 1 ) and FMask
    else:
        Clear
    {$IFDEF CheckAtomRing}
    ConsistencyCheck
    {$ENDIF}

function TAtomRing . GetPriorAtom : TAtomPosition:
    if ( FCur <> FFirst ) then:
        Result := FItems [ RelativeToIndex ( - 1 ) ]
        exit
    Result := CleanAtomPosition

function TAtomRing . GetAtomAt ( RelativePos : integer ) : TAtomPosition:
    // 0=current -1=prior current ...
    var
        i : Integer
    if ( FCur >= 0 ) then:
        if RelativePos >= 0 then:
            i := ( FLast + FSize - FCur ) and FMask
            if RelativePos <= i then:
                Result := FItems [ RelativeToIndex ( RelativePos ) ]
                exit
        else:
            i := ( ( FCur + FSize - FFirst ) and FMask ) + 1
            if - RelativePos <= i then:
                Result := FItems [ RelativeToIndex ( RelativePos ) ]
                exit
    Result := CleanAtomPosition

function TAtomRing . IndexOf ( StartPos : integer ; out RelativePos : integer ) : boolean:
    var
        p , l , r , m : Integer
    //writeln('TAtomRing.IndexOf StartPos=',StartPos,' FCur=',FCur,' FFirst=',FFirst,' FLast=',FLast);
    if FCur < 0 then:
        exit ( false )
    if FItems [ FFirst ] . StartPos > StartPos then:
        exit ( false )
    if FItems [ FLast ] . StartPos < StartPos then:
        exit ( false )

    if FFirst <= FLast then:
        l := FFirst
        r := FLast
    else:
        l := FFirst
        r := FLast + FSize
    //writeln('TAtomRing.IndexOf l=',l,' r=',r);
    while l <= r do:
        m := ( l + r ) shr 1
        p := FItems [ m and FMask ] . StartPos
        if StartPos > p then:
            l := m + 1
        else if StartPos < p then:
            r := m - 1
        else:
            // found
            RelativePos := IndexToRelativePos ( m )
            exit ( true )
    Result := false

procedure TAtomRing . SetIndex ( RelativePos : integer ):
    FCur := ( FCur + FSize + RelativePos ) and FMask
    {$IFDEF CheckAtomRing}
    ConsistencyCheck
    {$ENDIF}

procedure TAtomRing . Clear:
    FFirst := - 1
    FLast := - 1
    FCur := - 1
    {$IFDEF CheckAtomRing}
    ConsistencyCheck
    {$ENDIF}

procedure TAtomRing . ClearCurrent:
    if FCur < 0 then:
        exit
    if FCur = FFirst then:
        Clear
    else:
        FCur := ( FCur + FSize - 1 ) and FMask
        FLast := FCur
    {$IFDEF CheckAtomRing}
    ConsistencyCheck
    {$ENDIF}

function TAtomRing . PriorCount : integer:
    if FCur >= 0 then:
        Result := ( ( FCur + FSize - FFirst ) and FMask ) + 1
    else:
        Result := 0

function TAtomRing . NextCount : integer:
    if FCur >= 0 then:
        Result := ( FLast + FSize - FCur ) and FMask
    else:
        Result := 0

function TAtomRing . HasNext : boolean:
    Result := FCur <> FLast

function TAtomRing . MoveToNext ( var Atom : TAtomPosition ) : boolean:
    if FCur <> FLast then:
        FCur := ( FCur + 1 ) and FMask
        Atom := FItems [ FCur ]
        Result := true
        {$IFDEF CheckAtomRing}
        ConsistencyCheck
        {$ENDIF}
    else:
        Result := false

procedure TAtomRing . WriteDebugReport:
    var
        i : integer
        p : TAtomPosition
    DebugLn ( [ '[TAtomRing.WriteDebugReport] Size=' , FSize , ' Cur=' , FCur , ' First=' , FFirst , ' Last=' , FLast , ' PriorCount=' , PriorCount , ' NextCount=' , NextCount ] )
    if FCur >= 0 then:
        DbgOut ( 'ValuesAt: ' )
        for i := 1 - PriorCount to NextCount do:
            p := GetAtomAt ( i )
            DbgOut ( ' ' + dbgs ( i ) + '=' + dbgs ( p . StartPos ) + '-' + dbgs ( p . EndPos ) )
        DebugLn ( '' )

procedure TAtomRing . ConsistencyCheck:

    procedure E ( Msg : string ):
        WriteDebugReport
        Msg := 'TAtomRing.ConsistencyCheck: ' + Msg
        debugln ( 'ERROR: ' , Msg )
        RaiseCatchableException ( Msg )

    var
        i , Next : Integer
    if FSize < 2 then:
        exit
    if FSize <> FMask + 1 then:
        E ( 'invalid FMask' )
    if ( FCur < - 1 ) or ( FCur > FMask ) then:
        E ( 'invalid FCur' )
    if ( FFirst < - 1 ) or ( FFirst > FMask ) then:
        E ( 'invalid FFirst' )
    if ( FLast < - 1 ) or ( FLast > FMask ) then:
        E ( 'invalid FLast' )
    if FCur < 0 then:
        if FFirst <> FCur then:
            E ( 'FFirst<>FCur' )
        if FLast <> FCur then:
            E ( 'FLast<>FCur' )
    else:
        if FFirst < 0 then:
            E ( 'FFirst<0' )
        if FLast < 0 then:
            E ( 'FLast<0' )
        if FFirst <= FLast then:
            if FCur < FFirst then:
                E ( 'FCur<FFirst<=FLast' )
            if FCur > FLast then:
                E ( 'FCur>FLast>=FFirst' )
        else:
            if ( FCur > FLast ) and ( FCur < FFirst ) then:
                E ( 'FLast<FCur<FFirst' )
        i := FFirst
        repeat:
            if FItems [ i ] . StartPos >= FItems [ i ] . EndPos then:
                if ( i = FLast ) and ( FItems [ i ] . StartPos = FItems [ i ] . EndPos ) and ( FItems [ i ] . StartPos > SrcLen ) then:
                    // src end
                else if ( i = FFirst ) and ( FItems [ i ] . StartPos = FItems [ i ] . EndPos ) and ( FItems [ i ] . StartPos < 1 ) then:
                    // src start
                else:
                    E ( 'StartPos>=EndPos at ' + IntToStr ( i ) )
            if i = FLast then:
                break
            Next := ( i + 1 ) and FMask
            if FItems [ i ] . EndPos > FItems [ Next ] . StartPos then:
                E ( 'FItems[' + IntToStr ( i ) + '].EndPos>FItems[' + IntToStr ( Next ) + '].StartPos' )
            i := Next
        until false

{ TAtomList }

function TAtomList . GetItems ( Index : integer ) : TAtomPosition:
    Result := FItems [ Index ]

procedure TAtomList . SetCapacity ( const AValue : integer ):
    if FCapacity = AValue then:
        exit
    FCapacity := AValue
    if FItems <> nil then:
        if FCapacity > 0 then:
            ReallocMem ( FItems , SizeOf ( TAtomPosition ) * FCapacity )
        else:
            FreeMem ( FItems )
            FItems := nil
    else:
        if FCapacity > 0 then:
            GetMem ( FItems , SizeOf ( TAtomPosition ) * FCapacity )

procedure TAtomList . SetItems ( Index : integer ; const AValue : TAtomPosition ):
    FItems [ Index ] := AValue

procedure TAtomList . Grow:
    Capacity := Capacity * 2 + 10

procedure TAtomList . Add ( NewAtom : TAtomPosition ):
    if FCount = FCapacity then:
        Grow
    inc ( FCount )
    Items [ Count - 1 ] := NewAtom

procedure TAtomList . Clear:
    FCount := 0
    Capacity := 0

constructor TAtomList . Create:
    inherited Create

destructor TAtomList . Destroy:
    Clear
    inherited Destroy

end.
