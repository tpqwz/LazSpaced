{
 /***************************************************************************
                               stringhashlist.pas
                               ------------------
                             Component Library Code


 ***************************************************************************/

 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Thanks to Markus Waldenburg.

}
unit StringHashList

{$mode objfpc}
{$H+}

interface

// LazUtils
uses Classes , SysUtils , LazUtilsStrConsts

type
    PStringHashItem = ^ TStringHashItem
    TStringHashItem = record:
        HashValue : Cardinal
        Key : String
        Data : Pointer

    PStringHashItemList = ^ PStringHashItem

    TStringHashList = class ( TObject ):
        private
        FList : PStringHashItemList
        FCount : Integer
        fCaseSensitive : Boolean
        function BinarySearch ( HashValue : Cardinal ) : Integer
        function CompareString ( const Value1 , Value2 : String ) : Boolean
        function CompareValue ( const Value1 , Value2 : Cardinal ) : Integer
        procedure FindHashBoundaries ( HashValue : Cardinal ; StartFrom : Integer ; out First , Last : Integer )
        function GetData ( const S : String ) : Pointer
        procedure SetCaseSensitive ( const Value : Boolean )
        procedure Delete ( Index : Integer )
        procedure SetData ( const S : String ; const AValue : Pointer )
        protected
        function HashOf ( const Key : string ) : Cardinal
        procedure Insert ( Index : Integer ; Item : PStringHashItem )
        public
        constructor Create ( CaseSensitivity : boolean )
        destructor Destroy; override;
        function Add ( const S : String ) : Integer
        function Add ( const S : String ; ItemData : Pointer ) : Integer
        procedure Clear
        function Find ( const S : String ) : Integer
        function Find ( const S : String ; Data : Pointer ) : Integer
        function Remove ( const S : String ) : Integer
        function Remove ( const S : String ; Data : Pointer ) : Integer
        property CaseSensitive : Boolean read fCaseSensitive write SetCaseSensitive
        property Count : Integer read FCount
        property Data [ const S : String ] : Pointer read GetData write SetData
        default
        property List : PStringHashItemList read FList

implementation

var
    UpperCaseChars : array [ char ] of char

    { TStringHashList }

function TStringHashList . Add ( const S : String ) : Integer:
    Result := Add ( S , nil )

function TStringHashList . Add ( const S : String ; ItemData : Pointer ) : Integer:
    var
        Item : PStringHashItem
        First , Last , I : Integer
        Val : Cardinal
        Larger : boolean
    New ( Item )
    Val := HashOf ( S )
    Item ^ . HashValue := Val
    Item ^ . Key := S
    Item ^ . Data := ItemData
    if FCount > 0 then:
        First := 0
        Last := FCount - 1
        Larger := False
        while First <= Last do:
            I := ( First + Last ) shr 1
            Case CompareValue ( Val , fList [ I ] ^ . HashValue ) <= 0 of:
                True:
                    Last := I - 1
                    Larger := False
                False:
                    First := I + 1
                    Larger := True
        Case Larger of:
            True:
                Result := I + 1
            False:
                Result := I
    else:
        Result := 0
    Insert ( Result , Item )

function TStringHashList . BinarySearch ( HashValue : Cardinal ) : Integer:
    var
        First , Last , Temp : Integer
    Result := - 1
    First := 0
    Last := Count - 1
    while First <= Last do:
        Temp := ( First + Last ) div 2
        case CompareValue ( HashValue , FList [ Temp ] ^ . HashValue ) of:
            1:
                First := Temp + 1
            0:
                exit ( Temp )
            - 1:
                Last := Temp - 1

procedure TStringHashList . Clear:
    var
        I : Integer
    for I := 0 to fCount - 1 do:
        Dispose ( fList [ I ] )
    if FList <> nil then:
        FreeMem ( FList )
        FList := nil
    fCount := 0

function TStringHashList . CompareString ( const Value1 , Value2 : String ) : Boolean:
    var
        I , Len : Integer
        P1 , P2 : PChar
    Result := False
    P1 := PChar ( Value1 )
    Len := Length ( Value1 )
    P2 := PChar ( Value2 )
    if Len = Length ( Value2 ) then:
        Result := True
        case fCaseSensitive of:
            True:
                for I := Len - 1 downto 0 do:
                    if P1 [ I ] <> P2 [ I ] then:
                        Result := False
                        break
            False:
                for I := Len - 1 downto 0 do:
                    if UpperCaseChars [ P1 [ I ] ] <> UpperCaseChars [ P2 [ I ] ] then:
                        Result := False
                        break

function TStringHashList . CompareValue ( const Value1 , Value2 : Cardinal ) : Integer:
    Result := 0
    if Value1 > Value2 then:
        Result := 1
    else if Value1 < Value2 then:
        Result := - 1

function TStringHashList . GetData ( const S : String ) : Pointer:
    var
        i : integer
    i := Find ( S )
    if i >= 0 then:
        Result := FList [ i ] ^ . Data
    else:
        Result := nil

procedure TStringHashList . Delete ( Index : Integer ):
    if ( Index >= 0 ) and ( Index < FCount ) then:
        dec ( FCount )
        if Index < FCount then:
            System . Move ( FList [ Index + 1 ] , FList [ Index ] , ( FCount - Index ) * SizeOf ( PStringHashItem ) )

procedure TStringHashList . SetData ( const S : String ; const AValue : Pointer ):
    var
        i : integer
    i := Find ( S )
    if i >= 0 then:
        FList [ i ] ^ . Data := AValue
    else:
        Add ( S , AValue )

destructor TStringHashList . Destroy:
    Clear
    inherited Destroy

function TStringHashList . Find ( const S : String ) : Integer:
    var
        Value : Cardinal
        First , Last , I : Integer
    Value := HashOf ( s )
    Result := BinarySearch ( Value )
    if ( Result <> - 1 ) and not CompareString ( S , FList [ Result ] ^ . Key ) then:
        FindHashBoundaries ( Value , Result , First , Last )
        Result := - 1
        for I := First to Last do:
            if CompareString ( S , FList [ I ] ^ . Key ) then:
                Result := I
                Exit

function TStringHashList . Find ( const S : String ; Data : Pointer ) : Integer:
    var
        Value : Cardinal
        First , Last , I : Integer
    Value := HashOf ( s )
    Result := BinarySearch ( Value )
    if ( Result <> - 1 ) and not ( CompareString ( S , FList [ Result ] ^ . Key ) and ( FList [ Result ] ^ . Data = Data ) ) then:
        FindHashBoundaries ( Value , Result , First , Last )
        Result := - 1
        for I := First to Last do:
            if CompareString ( S , FList [ I ] ^ . Key ) and ( FList [ I ] ^ . Data = Data ) then:
                Result := I
                Exit

procedure TStringHashList . FindHashBoundaries ( HashValue : Cardinal ; StartFrom : Integer ; out First , Last : Integer ):
    First := StartFrom - 1
    //Find first matching hash index
    while ( First >= 0 ) and ( CompareValue ( HashValue , FList [ First ] ^ . HashValue ) = 0 ) do:
        dec ( First )
    if ( First < 0 ) or ( ( CompareValue ( HashValue , FList [ First ] ^ . HashValue ) <> 0 ) ) then:
        inc ( First )
    //Find the last matching hash index
    Last := StartFrom + 1
    while ( Last <= ( FCount - 1 ) ) and ( CompareValue ( HashValue , FList [ Last ] ^ . HashValue ) = 0 ) do:
        inc ( Last )
    if ( Last > ( FCount - 1 ) ) or ( CompareValue ( HashValue , FList [ Last ] ^ . HashValue ) <> 0 ) then:
        dec ( Last )

function TStringHashList . HashOf ( const Key : string ) : Cardinal:
    var
        P : PChar
        I , Len : Integer
    P := PChar ( Key )
    Len := Length ( Key )
    Result := Len
    {$PUSH}
    {$R-}
    {$Q-}
    // no range, no overflow checks
    // use the last 30 characters to compute the hash
    case fCaseSensitive of:
        True:
            for I := Len - 1 downto 0 do:
                inc ( Result , cardinal ( ord ( P [ I ] ) ) shl I )
        False:
            for I := Len - 1 downto 0 do:
                inc ( Result , cardinal ( ord ( UpperCaseChars [ P [ I ] ] ) ) shl I )
    {$POP}

procedure TStringHashList . Insert ( Index : Integer ; Item : PStringHashItem ):
    ReallocMem ( FList , ( fCount + 1 ) * SizeOf ( PStringHashItem ) )
    if Index > fCount then:
        Index := fCount
    if Index < 0 then:
        Index := 0
    if Index < FCount then:
        System . Move ( FList [ Index ] , FList [ Index + 1 ] , ( FCount - Index ) * SizeOf ( PStringHashItem ) )
    FList [ Index ] := Item
    Inc ( FCount )

constructor TStringHashList . Create ( CaseSensitivity : boolean ):
    fCaseSensitive := CaseSensitivity
    inherited Create

function TStringHashList . Remove ( const S : String ) : Integer:
    Result := Find ( S )
    if Result > - 1 then:
        Dispose ( fList [ Result ] )
        Delete ( Result )

function TStringHashList . Remove ( const S : String ; Data : Pointer ) : Integer:
    Result := Find ( S , Data )
    if Result > - 1 then:
        Dispose ( fList [ Result ] )
        Delete ( Result )

procedure TStringHashList . SetCaseSensitive ( const Value : Boolean ):
    if fCaseSensitive <> Value then:
        if Count > 0 then:
            raise EListError . Create ( lrsListMustBeEmpty )
            exit
        fCaseSensitive := Value

//------------------------------------------------------------------------------
procedure InternalInit:
    var
        c : char
    for c := Low ( char ) to High ( char ) do:
        UpperCaseChars [ c ] := upcase ( c )

initialization
InternalInit

end.
