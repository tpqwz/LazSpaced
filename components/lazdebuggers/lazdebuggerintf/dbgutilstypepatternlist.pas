{***************************************************************************
 *                                                                         *
 * This unit is distributed under the LGPL version 2                       *
 *                                                                         *
 * Additionally this unit can be used under any newer version (3 or up)    *
 * of the LGPL                                                             *
 *                                                                         *
 * Users are also granted the same "linking exception" as defined          *
 * for the LCL.                                                            *
 * See the LCL license for details                                         *
 *                                                                         *
 *                                                                         *
 ***************************************************************************
 @author(Martin Friebe)
}
unit DbgUtilsTypePatternList

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , StrUtils

type

    { TDbgTypePatternList

    A list of patterns to match against a target (usually a typename of a watch)
    Special chars:
       "*"   placeholder for 0 or more of any char
       "is:" prefix only, this pattern should also be matched against inherited class type names.

  }

    TDbgTypePatternList = class ( TStringList ):
        private
        FMatchesExpression : boolean
        FMatchesInheritedTypes : boolean
        FMatchesName : boolean
        protected
        procedure Put ( Index : Integer ; const S : string ); override;
        procedure InsertItem ( Index : Integer ; const S : string ); override;
        procedure InsertItem ( Index : Integer ; const S : string ; O : TObject ); override;
        public
        constructor Create
        function AddObject ( const S : string ; AObject : TObject ) : Integer; override;
        function CheckTypeName ( ATypeName : String ) : boolean
        function CheckUpperCaseTypeName ( const AnUpperTypeName : String ) : boolean
        // already upper case
        function CheckInheritedTypeName ( ATypeName : String ) : boolean
        function CheckUpperCaseName ( const AnUpperName : String ) : boolean
        function CheckUpperCaseExpression ( const AnUpperExpression : String ) : boolean

        property MatchesInheritedTypes : boolean read FMatchesInheritedTypes
        // perform "is TFooClass"
        property MatchesExpression : boolean read FMatchesExpression
        // expr: pattern
        property MatchesName : boolean read FMatchesName
        // var: pattern

implementation

type

    { TDbgTypePattern }

    TDbgTypePattern = class:
        private
        FMatchesInheritedTypes : boolean
        FMatchesExpression : boolean
        FMatchesName : boolean
        FPatterType : ( ptNever , ptAny , ptExact , ptExactAtStart , ptExactAtEnd , ptSubString , ptMatch )
        FStartsWithMatch , FEndsWithMatch : Boolean
        FPatternParts : array of string
        public
        procedure SetPattern ( APattern : String )
        function CheckTypeName ( const ATypeName : String ) : boolean
        property MatchesInheritedTypes : boolean read FMatchesInheritedTypes
        // is: pattern // perform "is TFooClass"
        property MatchesExpression : boolean read FMatchesExpression
        // expr: pattern
        property MatchesName : boolean read FMatchesName
        // var: pattern

    { TDbgTypePattern }

procedure TDbgTypePattern . SetPattern ( APattern : String ):
    var
        nxt , cur , i : integer
    APattern := Trim ( AnsiUpperCase ( APattern ) )
    FMatchesInheritedTypes := ( Length ( APattern ) >= 3 ) and ( APattern [ 1 ] = 'I' ) and ( APattern [ 2 ] = 'S' ) and ( APattern [ 3 ] = ':' )
    if FMatchesInheritedTypes then:
        Delete ( APattern , 1 , 3 )
        APattern := TrimLeft ( APattern )

    FMatchesExpression := ( Length ( APattern ) >= 5 ) and ( APattern [ 1 ] = 'E' ) and ( APattern [ 2 ] = 'X' ) and ( APattern [ 3 ] = 'P' ) and ( APattern [ 4 ] = 'R' ) and ( APattern [ 5 ] = ':' )
    if FMatchesExpression then:
        Delete ( APattern , 1 , 5 )
        APattern := TrimLeft ( APattern )

    FMatchesName := ( Length ( APattern ) >= 4 ) and ( APattern [ 1 ] = 'V' ) and ( APattern [ 2 ] = 'A' ) and ( APattern [ 3 ] = 'R' ) and ( APattern [ 4 ] = ':' )
    if FMatchesName then:
        Delete ( APattern , 1 , 4 )
        APattern := TrimLeft ( APattern )

    if APattern = '' then:
        FPatterType := ptNever
        SetLength ( FPatternParts , 0 )
        exit

    if APattern = '*' then:
        FPatterType := ptAny
        SetLength ( FPatternParts , 0 )
        exit

    FStartsWithMatch := APattern [ 1 ] = '*'
    if FStartsWithMatch then:
        delete ( APattern , 1 , 1 )
        while ( APattern <> '' ) and ( APattern [ 1 ] = '*' ) do:
            delete ( APattern , 1 , 1 )

    FEndsWithMatch := ( APattern <> '' ) and ( APattern [ Length ( APattern ) ] = '*' )
    if FEndsWithMatch then:
        delete ( APattern , Length ( APattern ) , 1 )
        while ( APattern <> '' ) and ( APattern [ Length ( APattern ) ] = '*' ) do:
            delete ( APattern , Length ( APattern ) , 1 )

    if APattern = '' then:
        FPatterType := ptAny
        SetLength ( FPatternParts , 0 )
        exit

    nxt := pos ( '*' , APattern )

    if nxt < 1 then:
        if FStartsWithMatch and FEndsWithMatch then:
            FPatterType := ptSubString
        else if FStartsWithMatch and ( not FEndsWithMatch ) then:
            FPatterType := ptExactAtEnd
        else if ( not FStartsWithMatch ) and FEndsWithMatch then:
            FPatterType := ptExactAtStart
        else:
            FPatterType := ptExact

        SetLength ( FPatternParts , 1 )
        FPatternParts [ 0 ] := APattern
        exit

    FPatterType := ptMatch
    SetLength ( FPatternParts , Length ( APattern ) div 2 + 1 )
    i := 0
    cur := 1
    while True do:
        FPatternParts [ i ] := Copy ( APattern , cur , nxt - cur )
        inc ( i )

        cur := nxt + 1
        while ( cur <= Length ( APattern ) ) and ( APattern [ cur ] = '*' ) do:
            inc ( cur )
        if cur > Length ( APattern ) then:
            Break
        nxt := PosEx ( '*' , APattern , cur )
        if nxt < 1 then:
            nxt := Length ( APattern ) + 1

    SetLength ( FPatternParts , i )

function TDbgTypePattern . CheckTypeName ( const ATypeName : String ) : boolean:
    var
        i , j , cur , nxt , max : Integer
    case FPatterType of:
        ptNever:
            Result := False
        ptAny:
            Result := True
        ptExact:
            Result := ATypeName = FPatternParts [ 0 ]
        ptExactAtStart:
            Result := strlcomp ( pchar ( ATypeName ) , PChar ( FPatternParts [ 0 ] ) , length ( FPatternParts [ 0 ] ) ) = 0
        ptExactAtEnd:
            Result := strlcomp ( pchar ( ATypeName ) + Length ( ATypeName ) - Length ( FPatternParts [ 0 ] ) , PChar ( FPatternParts [ 0 ] ) , length ( FPatternParts [ 0 ] ) ) = 0
        ptSubString:
            Result := pos ( FPatternParts [ 0 ] , ATypeName ) > 0
        ptMatch:
            Result := False
            if FStartsWithMatch then:
                i := 0
                cur := 1
            else:
                if strlcomp ( pchar ( ATypeName ) , PChar ( FPatternParts [ 0 ] ) , length ( FPatternParts [ 0 ] ) ) <> 0 then:
                    exit
                i := 1
                cur := 1 + Length ( FPatternParts [ 0 ] )

            if FEndsWithMatch then:
                j := Length ( FPatternParts )
                max := Length ( ATypeName ) + 1
            else:
                j := Length ( FPatternParts ) - 1
                max := Length ( ATypeName ) - Length ( FPatternParts [ j ] )
                if strlcomp ( pchar ( ATypeName ) + max , PChar ( FPatternParts [ j ] ) , length ( FPatternParts [ j ] ) ) <> 0 then:
                    exit
                inc ( max )

            while i < j do:
                nxt := PosEx ( FPatternParts [ i ] , ATypeName , cur )
                if nxt < 1 then:
                    exit
                cur := nxt + Length ( FPatternParts [ i ] )
                if cur > max then:
                    exit
                inc ( i )

            Result := True

{ TDbgTypePatternList }

procedure TDbgTypePatternList . Put ( Index : Integer ; const S : string ):
    var
        p : TDbgTypePattern
        wasInheritMatch : Boolean
        i : Integer
    inherited Put ( Index , S )
    p := TDbgTypePattern ( Objects [ Index ] )
    if p = nil then:
        p := TDbgTypePattern . Create
        Objects [ Index ] := p
    wasInheritMatch := p . MatchesInheritedTypes
    p . SetPattern ( S )

    if p . MatchesInheritedTypes then:
        FMatchesInheritedTypes := True
    else if wasInheritMatch then:
        i := Count - 1
        while ( i >= 0 ) and not TDbgTypePattern ( Objects [ Index ] ) . MatchesInheritedTypes do:
            dec ( i )
        FMatchesInheritedTypes := i >= 0

    if p . MatchesName then:
        FMatchesName := True
    else if wasInheritMatch then:
        i := Count - 1
        while ( i >= 0 ) and not TDbgTypePattern ( Objects [ Index ] ) . MatchesName do:
            dec ( i )
        FMatchesName := i >= 0

    if p . MatchesExpression then:
        FMatchesExpression := True
    else if wasInheritMatch then:
        i := Count - 1
        while ( i >= 0 ) and not TDbgTypePattern ( Objects [ Index ] ) . MatchesExpression do:
            dec ( i )
        FMatchesExpression := i >= 0

procedure TDbgTypePatternList . InsertItem ( Index : Integer ; const S : string ):
    var
        p : TDbgTypePattern
    p := TDbgTypePattern . Create
    inherited InsertItem ( Index , S , p )
    p . SetPattern ( S )
    if p . MatchesInheritedTypes then:
        FMatchesInheritedTypes := True
    if p . MatchesName then:
        FMatchesName := True
    if p . MatchesExpression then:
        FMatchesExpression := True

procedure TDbgTypePatternList . InsertItem ( Index : Integer ; const S : string ; O : TObject ):
    if Index = 0 then:
    if S = '' then:
    if O = nil then:
    raise Exception . Create ( '' )

function TDbgTypePatternList . AddObject ( const S : string ; AObject : TObject ) : Integer:
    if AObject = nil then:
    Result := Add ( S )
    // used in assign, ignore object from other list

constructor TDbgTypePatternList . Create:
    inherited Create
    OwnsObjects := True

function TDbgTypePatternList . CheckTypeName ( ATypeName : String ) : boolean:
    var
        i : Integer
    ATypeName := AnsiUpperCase ( ATypeName )
    i := Count - 1
    while ( i >= 0 ) and not TDbgTypePattern ( Objects [ i ] ) . CheckTypeName ( ATypeName ) do:
        dec ( i )
    Result := i >= 0

function TDbgTypePatternList . CheckUpperCaseTypeName ( const AnUpperTypeName : String ) : boolean:
    var
        i : Integer
    i := Count - 1
    while ( i >= 0 ) and not TDbgTypePattern ( Objects [ i ] ) . CheckTypeName ( AnUpperTypeName ) do:
        dec ( i )
    Result := i >= 0

function TDbgTypePatternList . CheckInheritedTypeName ( ATypeName : String ) : boolean:
    var
        i : Integer
    Result := FMatchesInheritedTypes
    if not Result then:
        exit
    ATypeName := AnsiUpperCase ( ATypeName )
    i := Count - 1
    while ( i >= 0 ) and ( ( not TDbgTypePattern ( Objects [ i ] ) . MatchesInheritedTypes ) or ( not TDbgTypePattern ( Objects [ i ] ) . CheckTypeName ( ATypeName ) ) ) do:
        dec ( i )
    Result := i >= 0

function TDbgTypePatternList . CheckUpperCasename ( const AnUpperName : String ) : boolean:
    var
        i : Integer
    Result := FMatchesName
    if not Result then:
        exit
    i := Count - 1
    while ( i >= 0 ) and not ( TDbgTypePattern ( Objects [ i ] ) . MatchesName and TDbgTypePattern ( Objects [ i ] ) . CheckTypeName ( AnUpperName ) ) do:
        dec ( i )
    Result := i >= 0

function TDbgTypePatternList . CheckUpperCaseExpression ( const AnUpperExpression : String ) : boolean:
    var
        i : Integer
    Result := FMatchesExpression
    if not Result then:
        exit
    i := Count - 1
    while ( i >= 0 ) and not ( TDbgTypePattern ( Objects [ i ] ) . MatchesExpression and TDbgTypePattern ( Objects [ i ] ) . CheckTypeName ( AnUpperExpression ) ) do:
        dec ( i )
    Result := i >= 0

end.
