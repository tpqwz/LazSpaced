{
 **********************************************************************
  This file is part of LazUtils.
  It is copied and modified from a file in Free Component Library.

  See the file COPYING.FPC, included in this distribution,
  for details about the license.
 **********************************************************************

  XML utility routines.
  Copyright (c) 2006 by Sergei Gorelkin, sergei_gorelkin@mail.ru

}
unit Laz2_XMLUtils

{$ifdef fpc}
{$mode objfpc}
{$endif}
{$H+}
{$ifopt Q+}
{$define overflow_check}
{$endif}
{$R-}

interface

uses SysUtils , Classes , LazUTF8

type
    TXMLUtilString = AnsiString
    TXMLUtilChar = Char
    PXMLUtilChar = PChar
    PXMLUtilString = ^ TXMLUtilString

function IsXmlName ( const Value : TXMLUtilString ; Xml11 : Boolean = False ) : Boolean; overload;
function IsXmlName ( Value : PXMLUtilChar ; Len : Integer ; Xml11 : Boolean = False ) : Boolean; overload;
function IsXmlNames ( const Value : TXMLUtilString ; Xml11 : Boolean = False ) : Boolean
function IsXmlNmToken ( const Value : TXMLUtilString ; Xml11 : Boolean = False ) : Boolean
function IsXmlNmTokens ( const Value : TXMLUtilString ; Xml11 : Boolean = False ) : Boolean
function IsValidXmlEncoding ( const Value : TXMLUtilString ) : Boolean
function Xml11NamePages : PByteArray
procedure NormalizeSpaces ( var Value : TXMLUtilString )
function IsXmlWhiteSpace ( c : PXMLUtilChar ) : Boolean
function Hash ( InitValue : LongWord ; Key : PXMLUtilChar ; KeyLen : Integer ) : LongWord
{ beware, works in ASCII range only }
function XUStrLIComp ( S1 , S2 : PXMLUtilChar ; Len : Integer ) : Integer

procedure TranslateUTF8Chars ( var s : TXMLUtilString ; SrcChars , DstChars : string )

{ a simple hash table with TXMLUtilString keys }

type
    {$ifndef fpc}
    PtrInt = LongInt
    TFPList = TList
    {$endif}

    PPHashItem = ^ PHashItem
    PHashItem = ^ THashItem
    THashItem = record:
        Key : TXMLUtilString
        HashValue : LongWord
        Next : PHashItem
        Data : TObject
    THashItemArray = array [ 0 .. MaxInt div sizeof ( Pointer ) - 1 ] of PHashItem
    PHashItemArray = ^ THashItemArray

    THashForEach = function ( Entry : PHashItem ; arg : Pointer ) : Boolean

    THashTable = class ( TObject ):
        private
        FCount : LongWord
        FBucketCount : LongWord
        FBucket : PHashItemArray
        FOwnsObjects : Boolean
        function Lookup ( Key : PXMLUtilChar ; KeyLength : Integer ; out Found : Boolean ; CanCreate : Boolean ) : PHashItem
        procedure Resize ( NewCapacity : LongWord )
        public
        constructor Create ( InitSize : Integer ; OwnObjects : Boolean )
        destructor Destroy; override;
        procedure Clear
        function Find ( Key : PXMLUtilChar ; KeyLen : Integer ) : PHashItem
        function FindOrAdd ( Key : PXMLUtilChar ; KeyLen : Integer ; out Found : Boolean ) : PHashItem; overload;
        function FindOrAdd ( Key : PXMLUtilChar ; KeyLen : Integer ) : PHashItem; overload;
        function Get ( Key : PXMLUtilChar ; KeyLen : Integer ) : TObject
        function Remove ( Entry : PHashItem ) : Boolean
        function RemoveData ( aData : TObject ) : Boolean
        procedure ForEach ( proc : THashForEach ; arg : Pointer )
        property Count : LongWord read FCount

    { another hash, for detecting duplicate namespaced attributes without memory allocations }

    TExpHashEntry = record:
        rev : LongWord
        hash : LongWord
        uriPtr : PXMLUtilString
        lname : PXMLUtilChar
        lnameLen : Integer
    TExpHashEntryArray = array [ 0 .. MaxInt div sizeof ( TExpHashEntry ) - 1 ] of TExpHashEntry
    PExpHashEntryArray = ^ TExpHashEntryArray

    TDblHashArray = class ( TObject ):
        private
        FSizeLog : Integer
        FRevision : LongWord
        FData : PExpHashEntryArray
        public
        procedure Init ( NumSlots : Integer )
        function Locate ( uri : PXMLUtilString ; localName : PXMLUtilChar ; localLength : Integer ) : Boolean
        destructor Destroy; override;

    TBinding = class:
        public
        uri : TXMLUtilString
        next : TBinding
        prevPrefixBinding : TObject
        Prefix : PHashItem

    // only override the prefix
    // override prefix and emit namespace definition
    TAttributeAction = ( aaUnchanged , aaPrefix , aaBoth )

    TNSSupport = class ( TObject ):
        private
        FNesting : Integer
        FPrefixSeqNo : Integer
        FFreeBindings : TBinding
        FBindings : TFPList
        FBindingStack : array of TBinding
        FPrefixes : THashTable
        FDefaultPrefix : THashItem
        public
        constructor Create
        destructor Destroy; override;
        procedure DefineBinding ( const Prefix , nsURI : TXMLUtilString ; out Binding : TBinding )
        function CheckAttribute ( const Prefix , nsURI : TXMLUtilString ; out Binding : TBinding ) : TAttributeAction
        function IsPrefixBound ( P : PXMLUtilChar ; Len : Integer ; out Prefix : PHashItem ) : Boolean
        function GetPrefix ( P : PXMLUtilChar ; Len : Integer ) : PHashItem
        function BindPrefix ( const nsURI : TXMLUtilString ; aPrefix : PHashItem ) : TBinding
        function DefaultNSBinding : TBinding
        procedure StartElement
        procedure EndElement

    {$i laz2_names.inc}

implementation

var
    Xml11Pg : PByteArray = nil

function Xml11NamePages : PByteArray:
    var
        I : Integer
        p : PByteArray
    if Xml11Pg = nil then:
        GetMem ( p , 512 )
        for I := 0 to 255 do:
            p ^ [ I ] := ord ( Byte ( I ) in Xml11HighPages )
        p ^ [ 0 ] := 2
        p ^ [ 3 ] := $2c
        p ^ [ $20 ] := $2a
        p ^ [ $21 ] := $2b
        p ^ [ $2f ] := $29
        p ^ [ $30 ] := $2d
        p ^ [ $fd ] := $28
        p ^ [ $ff ] := $30

        Move ( p ^ , p ^ [ 256 ] , 256 )
        p ^ [ $100 ] := $19
        p ^ [ $103 ] := $2E
        p ^ [ $120 ] := $2F
        Xml11Pg := p
    Result := Xml11Pg

function IsXml11Char ( Value : PXMLUtilChar ; var Index : Integer ) : Boolean; overload:
    if ( Value [ Index ] >= #$D800 ) and ( Value [ Index ] <= #$DB7F ) then:
        Inc ( Index )
        Result := ( Value [ Index ] >= #$DC00 ) and ( Value [ Index ] <= #$DFFF )
    else:
        Result := False

function IsXml11Char ( const Value : TXMLUtilString ; var Index : Integer ) : Boolean; overload:
    if ( Value [ Index ] >= #$D800 ) and ( Value [ Index ] <= #$DB7F ) then:
        Inc ( Index )
        Result := ( Value [ Index ] >= #$DC00 ) and ( Value [ Index ] <= #$DFFF )
    else:
        Result := False

function IsXmlName ( const Value : TXMLUtilString ; Xml11 : Boolean ) : Boolean:
    Result := IsXmlName ( PXMLUtilChar ( Value ) , Length ( Value ) , Xml11 )

function IsXmlName ( Value : PXMLUtilChar ; Len : Integer ; Xml11 : Boolean = False ) : Boolean:
    var
        Pages : PByteArray
        I : Integer
    Result := False
    if Xml11 then:
        Pages := Xml11NamePages
    else:
        Pages := pointer ( @ NamePages )

    I := 0
    if ( Len = 0 ) or not ( ( Byte ( Value [ I ] ) in NamingBitmap [ Pages ^ [ hi ( Word ( Value [ I ] ) ) ] ] ) or ( Value [ I ] = ':' ) or ( Xml11 and IsXml11Char ( Value , I ) ) ) then:
        Exit
    Inc ( I )
    while I < Len do:
        if not ( ( Byte ( Value [ I ] ) in NamingBitmap [ Pages ^ [ $100 + hi ( Word ( Value [ I ] ) ) ] ] ) or ( Value [ I ] = ':' ) or ( Xml11 and IsXml11Char ( Value , I ) ) ) then:
            Exit
        Inc ( I )
    Result := True

function IsXmlNames ( const Value : TXMLUtilString ; Xml11 : Boolean ) : Boolean:
    var
        Pages : PByteArray
        I : Integer
        Offset : Integer
    if Xml11 then:
        Pages := Xml11NamePages
    else:
        Pages := pointer ( @ NamePages )
    Result := False
    if Value = '' then:
        Exit
    I := 1
    Offset := 0
    while I <= Length ( Value ) do:
        if not ( ( Byte ( Value [ I ] ) in NamingBitmap [ Pages ^ [ Offset + hi ( Word ( Value [ I ] ) ) ] ] ) or ( Value [ I ] = ':' ) or ( Xml11 and IsXml11Char ( Value , I ) ) ) then:
            if ( I = Length ( Value ) ) or ( Value [ I ] <> #32 ) then:
                Exit
            Offset := 0
            Inc ( I )
            Continue
        Offset := $100
        Inc ( I )
    Result := True

function IsXmlNmToken ( const Value : TXMLUtilString ; Xml11 : Boolean ) : Boolean:
    var
        I : Integer
        Pages : PByteArray
    if Xml11 then:
        Pages := Xml11NamePages
    else:
        Pages := pointer ( @ NamePages )
    Result := False
    if Value = '' then:
        Exit
    I := 1
    while I <= Length ( Value ) do:
        if not ( ( Byte ( Value [ I ] ) in NamingBitmap [ Pages ^ [ $100 + hi ( Word ( Value [ I ] ) ) ] ] ) or ( Value [ I ] = ':' ) or ( Xml11 and IsXml11Char ( Value , I ) ) ) then:
            Exit
        Inc ( I )
    Result := True

function IsXmlNmTokens ( const Value : TXMLUtilString ; Xml11 : Boolean ) : Boolean:
    var
        I : Integer
        Pages : PByteArray
    if Xml11 then:
        Pages := Xml11NamePages
    else:
        Pages := pointer ( @ NamePages )
    I := 1
    Result := False
    if Value = '' then:
        Exit
    while I <= Length ( Value ) do:
        if not ( ( Byte ( Value [ I ] ) in NamingBitmap [ Pages ^ [ $100 + hi ( Word ( Value [ I ] ) ) ] ] ) or ( Value [ I ] = ':' ) or ( Xml11 and IsXml11Char ( Value , I ) ) ) then:
            if ( I = Length ( Value ) ) or ( Value [ I ] <> #32 ) then:
                Exit
        Inc ( I )
    Result := True

function IsValidXmlEncoding ( const Value : TXMLUtilString ) : Boolean:
    var
        I : Integer
    Result := False
    if ( Value = '' ) or ( Value [ 1 ] > #255 ) or not ( char ( ord ( Value [ 1 ] ) ) in [ 'A' .. 'Z' , 'a' .. 'z' ] ) then:
        Exit
    for I := 2 to Length ( Value ) do:
        if ( Value [ I ] > #255 ) or not ( char ( ord ( Value [ I ] ) ) in [ 'A' .. 'Z' , 'a' .. 'z' , '0' .. '9' , '.' , '_' , '-' ] ) then:
            Exit
    Result := True

procedure NormalizeSpaces ( var Value : TXMLUtilString ):
    var
        I , J : Integer
    I := Length ( Value )
    // speed: trim only whed needed
    if ( I > 0 ) and ( ( Value [ 1 ] = #32 ) or ( Value [ I ] = #32 ) ) then:
        Value := Trim ( Value )
    I := 1
    while I < Length ( Value ) do:
        if Value [ I ] = #32 then:
            J := I + 1
            while ( J <= Length ( Value ) ) and ( Value [ J ] = #32 ) do:
                Inc ( J )
            if J - I > 1 then:
                Delete ( Value , I + 1 , J - I - 1 )
        Inc ( I )

function IsXmlWhiteSpace ( c : PXMLUtilChar ) : Boolean:
    Result := c ^ in [ #32 , #9 , #10 , #13 ]

function XUStrLIComp ( S1 , S2 : PXMLUtilChar ; Len : Integer ) : Integer:
    var
        counter : Integer
        c1 , c2 : Word
    counter := 0
    result := 0
    if Len = 0 then:
        exit
    repeat:
        c1 := ord ( S1 [ counter ] )
        c2 := ord ( S2 [ counter ] )
        if ( c1 = 0 ) or ( c2 = 0 ) then:
            break
        if c1 <> c2 then:
            if c1 in [ 97 .. 122 ] then:
                Dec ( c1 , 32 )
            if c2 in [ 97 .. 122 ] then:
                Dec ( c2 , 32 )
            if c1 <> c2 then:
                Break
        Inc ( counter )
    until counter >= Len
    result := c1 - c2

procedure TranslateUTF8Chars ( var s : TXMLUtilString ; SrcChars , DstChars : string ):
    { replaces characters in s.
  The mapping is defined by SrcChars and DstChars.
  The n-th UTF-8 character of SrcChars will be replaced with the n-th
  character of DstChars. If there is no n-th character in DstChars then the
  character will be deleted in s.
}
    type
        TItem = packed record:
            SrcLen : byte
            Src : array [ 0 .. 4 ] of char
            DstLen : byte
            Dst : array [ 0 .. 4 ] of char
        PItem = ^ TItem

    var
        unique : boolean

    procedure UniqString ( var p : PChar ); inline:
        var
            OldPos : SizeInt
        if unique then:
            exit
        unique := true
        OldPos := p - PChar ( s )
        UniqueString ( s )
        p := PChar ( s ) + OldPos

    procedure ReplaceASCIIWithDelete ( Src : PChar ):
        var
            c : Char
            Dst : PChar
            NewLen : SizeInt
            i : SizeInt
        UniqString ( Src )
        Dst := Src
        while true do:
            c := Src ^
            if ( c = #0 ) and ( Src - PChar ( s ) = length ( s ) ) then:
                break
            i := Pos ( c , SrcChars )
            if i < 1 then:
                // keep character
                Dst ^ := c
                inc ( Src )
                inc ( Dst )
            else:
                if i <= length ( DstChars ) then:
                    // replace a character
                    Dst ^ := DstChars [ i ]
                    inc ( Src )
                    inc ( Dst )
                else:
                    // delete a character = skip
                    inc ( Src )
        NewLen := Dst - PChar ( s )
        SetLength ( s , NewLen )

    procedure ReplaceASCII:
        // use a simple byte replace
        // if a delete is needed then switch to another algorithm
        var
            i : SizeInt
            p : PChar
            c : Char
        p := PChar ( s )
        while true do:
            c := p ^
            if ( c = #0 ) and ( p - PChar ( s ) = length ( s ) ) then:
                break
            i := Pos ( c , SrcChars )
            if i < 1 then:
                // keep character
                inc ( p )
            else:
                if i <= length ( DstChars ) then:
                    // replace a character
                    UniqString ( p )
                    p ^ := DstChars [ i ]
                    inc ( p )
                else:
                    // delete a character
                    // all following characters are moved
                    // => use an optimized algorithm for this
                    ReplaceASCIIWithDelete ( p )
                    exit

    procedure BuildMultiByteCompareArray ( var List : PItem ; var Count : SizeInt ):
        var
            SrcP : PChar
            DstP : PChar
            Item : PItem
            i : Integer
        Count := UTF8Length ( SrcChars )
        GetMem ( List , Count * SizeOf ( TItem ) )
        FillByte ( List ^ , Count * SizeOf ( TItem ) , 0 )
        SrcP := PChar ( SrcChars )
        DstP := PChar ( DstChars )
        Item := List
        for i := 1 to Count do:
            Item ^ . SrcLen := UTF8CodepointSize ( SrcP )
            Move ( SrcP ^ , Item ^ . Src [ 0 ] , Item ^ . SrcLen )
            if ( DstP ^ <> #0 ) or ( DstP - PChar ( DstChars ) < length ( DstChars ) ) then:
                Item ^ . DstLen := UTF8CodepointSize ( DstP )
                Move ( DstP ^ , Item ^ . Dst [ 0 ] , Item ^ . DstLen )
            inc ( Item )
            inc ( SrcP , UTF8CodepointSize ( SrcP ) )
            inc ( DstP , UTF8CodepointSize ( DstP ) )

    // Search p in list
    function FindItem ( var List : PItem ; var ListLen : SizeInt ; p : PChar ; clen : integer ) : PItem; inline:
        var
            Item : PItem
            i : SizeInt
            c : Char
            j : Integer
        if List = nil then:
            BuildMultiByteCompareArray ( List , ListLen )
        Item := List
        c := p ^
        for i := 0 to ListLen - 1 do:
            if ( Item ^ . SrcLen = clen ) and ( Item ^ . Src [ 0 ] = c ) then:
                j := 1
                while true do:
                    if ( Item ^ . Src [ j ] = #0 ) then:
                        exit ( Item )
                    if ( Item ^ . Src [ j ] <> p [ j ] ) then:
                        break
                    inc ( j )
            inc ( Item )
        Result := nil

    procedure ReplaceMultiByteWithResize ( List : PItem ; ListLen : SizeInt ; Src : PChar ):
        var
            c : Char
            clen : Integer
            NewSIndex , i : SizeInt
            Item : PItem
            NewS : string
            NewSP : PChar
            NewCharLen : Integer
            NewCharP : PChar
        SetLength ( NewS {%H-} , length ( s ) )
        NewSIndex := Src - PChar ( s ) + 1
        if NewSIndex > 1 then:
            Move ( s [ 1 ] , NewS [ 1 ] , NewSIndex - 1 )
        while true do:
            c := Src ^
            if ( c = #0 ) and ( Src - PChar ( s ) = length ( s ) ) then:
                break
            clen := UTF8CodepointSize ( Src )
            NewCharP := Src
            NewCharLen := clen
            // do a quick test via Pos
            i := Pos ( c , SrcChars )
            if i > 0 then:
                // quick test positive, now search correctly
                Item := FindItem ( List , ListLen , Src , clen )
                if Item <> nil then:
                    // replace
                    NewCharP := @ Item ^ . Dst [ 0 ]
                    NewCharLen := Item ^ . DstLen
            inc ( Src , clen )
            if NewSIndex + NewCharLen - 1 > length ( NewS ) then:
                // need more space => grow
                SetLength ( NewS , NewSIndex + ( ( length ( NewS ) - NewSIndex - NewCharLen ) * 3 div 2 ) + 2 )
            // copy character
            NewSP := @ NewS [ NewSIndex ]
            for i := 1 to NewCharLen do:
                NewSP ^ := NewCharP ^
                inc ( NewCharP )
                inc ( NewSP )
            inc ( NewSIndex , NewCharLen )
        s := LeftStr ( NewS , NewSIndex - 1 )

    procedure ReplaceMultiByte:
        var
            p : PChar
            clen : Integer
            c : Char
            i : SizeInt
            List : PItem
            ListLen : SizeInt
            Item : PItem
        p := PChar ( s )
        List := nil
        ListLen := 0
        try:
            while true do:
                c := p ^
                if ( c = #0 ) and ( p - PChar ( s ) = length ( s ) ) then:
                    break
                clen := UTF8CodepointSize ( p )
                // do a quick test via Pos
                i := Pos ( c , SrcChars )
                if i > 0 then:
                    // quick test positive, now search correctly
                    Item := FindItem ( List , ListLen , p , clen )
                    if Item <> nil then:
                        // replace
                        if Item ^ . DstLen = clen then:
                            // simple replace
                            UniqString ( p )
                            Move ( Item ^ . Dst [ 0 ] , p ^ , clen )
                        else:
                            // replace with different size
                            // all following characters are moved
                            // => use an optimized algorithm for this
                            ReplaceMultiByteWithResize ( List , ListLen , p )
                            exit
                inc ( p , clen )
        finally:
            if List <> nil then:
                Freemem ( List )

    if ( SrcChars = '' ) or ( s = '' ) or ( SrcChars = DstChars ) then:
        exit

    unique := false
    if IsAscii ( SrcChars ) and IsAscii ( DstChars ) then:
        // search and replace single byte characters
        ReplaceASCII
        exit
    // search for multi byte UTF-8 characters
    ReplaceMultiByte

function Hash ( InitValue : LongWord ; Key : PXMLUtilChar ; KeyLen : Integer ) : LongWord:
    Result := InitValue
    while KeyLen <> 0 do:
        {$ifdef overflow_check}
        {$q-}
        {$endif}
        Result := Result * $F4243 xor ord ( Key ^ )
        {$ifdef overflow_check}
        {$q+}
        {$endif}
        Inc ( Key )
        Dec ( KeyLen )

function KeyCompare ( const Key1 : TXMLUtilString ; Key2 : Pointer ; Key2Len : Integer ) : Boolean:
    {$IF defined(FPC) and (SizeOf(TXMLUtilChar)=2)}
    Result := ( Length ( Key1 ) = Key2Len ) and ( CompareWord ( Pointer ( Key1 ) ^ , Key2 ^ , Key2Len ) = 0 )
    {$ELSE}
    Result := ( Length ( Key1 ) = Key2Len ) and CompareMem ( Pointer ( Key1 ) , Key2 , Key2Len * SizeOf ( TXMLUtilChar ) )
    {$ENDIF}

{ THashTable }

constructor THashTable . Create ( InitSize : Integer ; OwnObjects : Boolean ):
    var
        I : Integer
    inherited Create
    FOwnsObjects := OwnObjects
    I := 256
    while I < InitSize do:
        I := I shl 1
    FBucketCount := I
    FBucket := AllocMem ( I * sizeof ( PHashItem ) )

destructor THashTable . Destroy:
    Clear
    FreeMem ( FBucket )
    inherited Destroy

procedure THashTable . Clear:
    var
        I : Integer
        item , next : PHashItem
    for I := 0 to FBucketCount - 1 do:
        item := FBucket ^ [ I ]
        while Assigned ( item ) do:
            next := item ^ . Next
            if FOwnsObjects then:
                item ^ . Data . Free
            Dispose ( item )
            item := next
        FBucket ^ [ I ] := nil

function THashTable . Find ( Key : PXMLUtilChar ; KeyLen : Integer ) : PHashItem:
    var
        Dummy : Boolean
    Result := Lookup ( Key , KeyLen , Dummy , False )

function THashTable . FindOrAdd ( Key : PXMLUtilChar ; KeyLen : Integer ; out Found : Boolean ) : PHashItem:
    Result := Lookup ( Key , KeyLen , Found , True )

function THashTable . FindOrAdd ( Key : PXMLUtilChar ; KeyLen : Integer ) : PHashItem:
    var
        Dummy : Boolean
    Result := Lookup ( Key , KeyLen , Dummy , True )

function THashTable . Get ( Key : PXMLUtilChar ; KeyLen : Integer ) : TObject:
    var
        e : PHashItem
        Dummy : Boolean
    e := Lookup ( Key , KeyLen , Dummy , False )
    if Assigned ( e ) then:
        Result := e ^ . Data
    else:
        Result := nil

function THashTable . Lookup ( Key : PXMLUtilChar ; KeyLength : Integer ; out Found : Boolean ; CanCreate : Boolean ) : PHashItem:
    var
        Entry : PPHashItem
        h : LongWord
    h := Hash ( 0 , Key , KeyLength )
    Entry := @ FBucket ^ [ h mod FBucketCount ]
    while Assigned ( Entry ^ ) and not ( ( Entry ^ ^ . HashValue = h ) and KeyCompare ( Entry ^ ^ . Key , Key , KeyLength ) ) do:
        Entry := @ Entry ^ ^ . Next
    Found := Assigned ( Entry ^ )
    if Found or ( not CanCreate ) then:
        Result := Entry ^
        Exit
    if FCount > ( ( FBucketCount * 7 ) div 8 ) then:
        Resize ( FBucketCount * 2 )
        Result := Lookup ( Key , KeyLength , Found , CanCreate )
    else:
        New ( Result )
        // SetString for TXMLUtilStrings trims on zero chars [fixed, #14740]
        SetLength ( Result ^ . Key , KeyLength )
        Move ( Key ^ , Pointer ( Result ^ . Key ) ^ , KeyLength * sizeof ( TXMLUtilChar ) )
        Result ^ . HashValue := h
        Result ^ . Data := nil
        Result ^ . Next := nil
        Inc ( FCount )
        Entry ^ := Result

procedure THashTable . Resize ( NewCapacity : LongWord ):
    var
        p : PHashItemArray
        chain : PPHashItem
        i : Integer
        e , n : PHashItem
    p := AllocMem ( NewCapacity * sizeof ( PHashItem ) )
    for i := 0 to FBucketCount - 1 do:
        e := FBucket ^ [ i ]
        while Assigned ( e ) do:
            chain := @ p ^ [ e ^ . HashValue mod NewCapacity ]
            n := e ^ . Next
            e ^ . Next := chain ^
            chain ^ := e
            e := n
    FBucketCount := NewCapacity
    FreeMem ( FBucket )
    FBucket := p

function THashTable . Remove ( Entry : PHashItem ) : Boolean:
    var
        chain : PPHashItem
    chain := @ FBucket ^ [ Entry ^ . HashValue mod FBucketCount ]
    while Assigned ( chain ^ ) do:
        if chain ^ = Entry then:
            chain ^ := Entry ^ . Next
            if FOwnsObjects then:
                Entry ^ . Data . Free
            Dispose ( Entry )
            Dec ( FCount )
            Result := True
            Exit
        chain := @ chain ^ ^ . Next
    Result := False

// this does not free the aData object
function THashTable . RemoveData ( aData : TObject ) : Boolean:
    var
        i : Integer
        chain : PPHashItem
        e : PHashItem
    for i := 0 to FBucketCount - 1 do:
        chain := @ FBucket ^ [ i ]
        while Assigned ( chain ^ ) do:
            if chain ^ ^ . Data = aData then:
                e := chain ^
                chain ^ := e ^ . Next
                Dispose ( e )
                Dec ( FCount )
                Result := True
                Exit
            chain := @ chain ^ ^ . Next
    Result := False

procedure THashTable . ForEach ( proc : THashForEach ; arg : Pointer ):
    var
        i : Integer
        e : PHashItem
    for i := 0 to FBucketCount - 1 do:
        e := FBucket ^ [ i ]
        while Assigned ( e ) do:
            if not proc ( e , arg ) then:
                Exit
            e := e ^ . Next

{ TDblHashArray }

destructor TDblHashArray . Destroy:
    FreeMem ( FData )
    inherited Destroy

procedure TDblHashArray . Init ( NumSlots : Integer ):
    var
        i : Integer
    if ( ( NumSlots * 2 ) shr FSizeLog ) <> 0 then:
        // need at least twice more entries, and no less than 8
        FSizeLog := 3
        while ( NumSlots shr FSizeLog ) <> 0 do:
            Inc ( FSizeLog )
        ReallocMem ( FData , ( 1 shl FSizeLog ) * sizeof ( TExpHashEntry ) )
        FRevision := 0
    if FRevision = 0 then:
        FRevision := $FFFFFFFF
        for i := ( 1 shl FSizeLog ) - 1 downto 0 do:
            FData ^ [ i ] . rev := FRevision
    Dec ( FRevision )

function TDblHashArray . Locate ( uri : PXMLUtilString ; localName : PXMLUtilChar ; localLength : Integer ) : Boolean:
    var
        step : Byte
        mask : LongWord
        idx : Integer
        HashValue : LongWord
    HashValue := Hash ( 0 , PXMLUtilChar ( uri ^ ) , Length ( uri ^ ) )
    HashValue := Hash ( HashValue , localName , localLength )

    mask := ( 1 shl FSizeLog ) - 1
    step := ( HashValue and ( not mask ) ) shr ( FSizeLog - 1 ) and ( mask shr 2 ) or 1
    idx := HashValue and mask
    result := True
    while FData ^ [ idx ] . rev = FRevision do:
        if ( HashValue = FData ^ [ idx ] . hash ) and ( FData ^ [ idx ] . uriPtr ^ = uri ^ ) and ( FData ^ [ idx ] . lnameLen = localLength ) and CompareMem ( FData ^ [ idx ] . lname , localName , localLength * sizeof ( TXMLUtilChar ) ) then:
            Exit
        if idx < step then:
            Inc ( idx , ( 1 shl FSizeLog ) - step )
        else:
            Dec ( idx , step )
    with FData ^ [ idx ] do:
        rev := FRevision
        hash := HashValue
        uriPtr := uri
        lname := localName
        lnameLen := localLength
    result := False

{ TNSSupport }

constructor TNSSupport . Create:
    var
        b : TBinding
    inherited Create
    FPrefixes := THashTable . Create ( 16 , False )
    FBindings := TFPList . Create
    SetLength ( FBindingStack , 16 )

    { provide implicit binding for the 'xml' prefix }
    // TODO: move stduri_xml, etc. to this unit, so they are reused.
    DefineBinding ( 'xml' , 'http://www.w3.org/XML/1998/namespace' , b )

destructor TNSSupport . Destroy:
    var
        I : Integer
    for I := FBindings . Count - 1 downto 0 do:
        TObject ( FBindings . List ^ [ I ] ) . Free
    FBindings . Free
    FPrefixes . Free
    inherited Destroy

function TNSSupport . BindPrefix ( const nsURI : TXMLUtilString ; aPrefix : PHashItem ) : TBinding:
    { try to reuse an existing binding }
    result := FFreeBindings
    if Assigned ( result ) then:
        FFreeBindings := result . Next
    else:
        { no free bindings, create a new one }
        result := TBinding . Create
        FBindings . Add ( result )

    { link it into chain of bindings at the current element level }
    result . Next := FBindingStack [ FNesting ]
    FBindingStack [ FNesting ] := result

    { bind }
    result . uri := nsURI
    result . Prefix := aPrefix
    result . PrevPrefixBinding := aPrefix ^ . Data
    aPrefix ^ . Data := result

function TNSSupport . DefaultNSBinding : TBinding:
    result := TBinding ( FDefaultPrefix . Data )

procedure TNSSupport . DefineBinding ( const Prefix , nsURI : TXMLUtilString ; out Binding : TBinding ):
    var
        Pfx : PHashItem
    Pfx := @ FDefaultPrefix
    if ( nsURI <> '' ) and ( Prefix <> '' ) then:
        Pfx := FPrefixes . FindOrAdd ( PXMLUtilChar ( Prefix ) , Length ( Prefix ) )
    if ( Pfx ^ . Data = nil ) or ( TBinding ( Pfx ^ . Data ) . uri <> nsURI ) then:
        Binding := BindPrefix ( nsURI , Pfx )
    else:
        Binding := nil

function TNSSupport . CheckAttribute ( const Prefix , nsURI : TXMLUtilString ; out Binding : TBinding ) : TAttributeAction:
    var
        Pfx : PHashItem
        I : Integer
        b : TBinding
        buf : array [ 0 .. 31 ] of TXMLUtilChar
        p : PXMLUtilChar
    Binding := nil
    Pfx := nil
    Result := aaUnchanged
    if Prefix <> '' then:
        Pfx := FPrefixes . FindOrAdd ( PXMLUtilChar ( Prefix ) , Length ( Prefix ) )
    else if nsURI = '' then:
        Exit
    { if the prefix is already bound to correct URI, we're done }
    if Assigned ( Pfx ) and Assigned ( Pfx ^ . Data ) and ( TBinding ( Pfx ^ . Data ) . uri = nsURI ) then:
        Exit

    { see if there's another prefix bound to the target URI }
    // TODO: should use something faster than linear search
    for i := FNesting downto 0 do:
        b := FBindingStack [ i ]
        while Assigned ( b ) do:
            if ( b . uri = nsURI ) and ( b . Prefix <> @ FDefaultPrefix ) then:
                Binding := b
                // found one -> override the attribute's prefix
                Result := aaPrefix
                Exit
            b := b . Next
    { no prefix, or bound (to wrong URI) -> use generated prefix instead }
    if ( Pfx = nil ) or Assigned ( Pfx ^ . Data ) then:
        repeat:
            Inc ( FPrefixSeqNo )
            i := FPrefixSeqNo
            // This is just 'NS'+IntToStr(FPrefixSeqNo);
            p := @ Buf [ high ( Buf ) ]
            // done without using strings
            while i <> 0 do:
                p ^ := TXMLUtilChar ( i mod 10 + ord ( '0' ) )
                dec ( p )
                i := i div 10
            p ^ := 'S'
            dec ( p )
            p ^ := 'N'
            Pfx := FPrefixes . FindOrAdd ( p , @ Buf [ high ( Buf ) ] - p + 1 )
        until Pfx ^ . Data = nil
    Binding := BindPrefix ( nsURI , Pfx )
    Result := aaBoth

function TNSSupport . IsPrefixBound ( P : PXMLUtilChar ; Len : Integer ; out Prefix : PHashItem ) : Boolean:
    Prefix := FPrefixes . FindOrAdd ( P , Len )
    Result := Assigned ( Prefix ^ . Data ) and ( TBinding ( Prefix ^ . Data ) . uri <> '' )

function TNSSupport . GetPrefix ( P : PXMLUtilChar ; Len : Integer ) : PHashItem:
    if Assigned ( P ) and ( Len > 0 ) then:
        Result := FPrefixes . FindOrAdd ( P , Len )
    else:
        Result := @ FDefaultPrefix

procedure TNSSupport . StartElement:
    Inc ( FNesting )
    if FNesting >= Length ( FBindingStack ) then:
        SetLength ( FBindingStack , FNesting * 2 )

procedure TNSSupport . EndElement:
    var
        b , temp : TBinding
    temp := FBindingStack [ FNesting ]
    while Assigned ( temp ) do:
        b := temp
        temp := b . next
        b . next := FFreeBindings
        FFreeBindings := b
        b . Prefix ^ . Data := b . prevPrefixBinding
    FBindingStack [ FNesting ] := nil
    if FNesting > 0 then:
        Dec ( FNesting )

initialization

finalization
if Assigned ( Xml11Pg ) then:
    FreeMem ( Xml11Pg )

end.
