{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    This unit defines various base classes for loading and saving of configs.
}
unit LazConfigStorage

{$mode objfpc}
{$H+}

interface

// LazUtils
uses Classes , SysUtils , TypInfo , AVL_Tree , LazLoggerBase , AvgLvlTree , LazStringUtils

type
    { TConfigStorage }

    TConfigStorage = class:
        private
        FPathStack : TStrings
        FCurrentBasePath : string
        protected
        function GetFullPathValue ( const APath , ADefault : String ) : String; virtual; abstract;
        function GetFullPathValue ( const APath : String ; ADefault : Integer ) : Integer; virtual; abstract;
        function GetFullPathValue ( const APath : String ; ADefault : Boolean ) : Boolean; virtual; abstract;
        procedure SetFullPathValue ( const APath , AValue : String ); virtual; abstract;
        procedure SetDeleteFullPathValue ( const APath , AValue , DefValue : String ); virtual; abstract;
        procedure SetFullPathValue ( const APath : String ; AValue : Integer ); virtual; abstract;
        procedure SetDeleteFullPathValue ( const APath : String ; AValue , DefValue : Integer ); virtual; abstract;
        procedure SetFullPathValue ( const APath : String ; AValue : Boolean ); virtual; abstract;
        procedure SetDeleteFullPathValue ( const APath : String ; AValue , DefValue : Boolean ); virtual; abstract;
        procedure DeleteFullPath ( const APath : string ); virtual; abstract;
        procedure DeleteFullPathValue ( const APath : string ); virtual; abstract;
        protected
        procedure WriteProperty ( Path : String ; Instance : TPersistent ; PropInfo : Pointer ; DefInstance : TPersistent = nil ; OnlyProperty : String = '' )
        procedure ReadProperty ( Path : String ; Instance : TPersistent ; PropInfo : Pointer ; DefInstance : TPersistent = nil ; OnlyProperty : String = '' )
        public
        constructor Create ( const {%H-} Filename : string ; {%H-} LoadFromDisk : Boolean ); virtual;
        destructor Destroy; override;
        procedure Clear; virtual; abstract;
        function GetValue ( const APath , ADefault : String ) : String
        function GetValue ( const APath : String ; ADefault : Integer ) : Integer
        function GetValue ( const APath : String ; ADefault : Boolean ) : Boolean
        procedure GetValue ( const APath : String ; out ARect : TRect ; const ADefault : TRect )
        procedure GetValue ( const APath : String ; out APoint : TPoint ; const ADefault : TPoint )
        procedure GetValue ( const APath : String ; const List : TStrings )
        procedure SetValue ( const APath , AValue : String )
        procedure SetDeleteValue ( const APath , AValue , DefValue : String )
        procedure SetValue ( const APath : String ; AValue : Integer )
        procedure SetDeleteValue ( const APath : String ; AValue , DefValue : Integer )
        procedure SetValue ( const APath : String ; AValue : Boolean )
        procedure SetDeleteValue ( const APath : String ; AValue , DefValue : Boolean )
        procedure SetValue ( const APath : String ; const AValue : TRect )
        procedure SetDeleteValue ( const APath : String ; const AValue , DefValue : TRect )
        procedure SetValue ( const APath : String ; const AValue : TPoint )
        procedure SetDeleteValue ( const APath : String ; const AValue , DefValue : TPoint )
        procedure SetValue ( const APath : String ; const AValue : TStrings )
        procedure DeletePath ( const APath : string )
        procedure DeleteValue ( const APath : string )
        property CurrentBasePath : string read FCurrentBasePath
        function ExtendPath ( const APath : string ) : string
        procedure AppendBasePath ( const Path : string )
        procedure UndoAppendBasePath
        procedure WriteToDisk; virtual; abstract;
        function GetFilename : string; virtual; abstract;
        procedure WriteObject ( Path : String ; Obj : TPersistent ; DefObject : TPersistent = nil ; OnlyProperty : String = '' )
        procedure ReadObject ( Path : String ; Obj : TPersistent ; DefObject : TPersistent = nil ; OnlyProperty : String = '' )

    TConfigStorageClass = class of TConfigStorage

    { TConfigMemStorageNode }

    TConfigMemStorageNode = class:
        public
        Name : string
        Value : string
        Parent : TConfigMemStorageNode
        Children : TAvlTree
        // tree of TConfigMemStorageNode
        procedure ClearChilds
        constructor Create ( AParent : TConfigMemStorageNode ; const AName : string )
        destructor Destroy; override;

    TConfigMemStorageModification = ( cmsmSet , cmsmGet , cmsmDelete , cmsmDeleteValue )

const
    ConfigMemStorageFormatVersion = 2
    // change this when format changes
type
    { TConfigMemStorage }

    TConfigMemStorage = class ( TConfigStorage ):
        private
        procedure CreateRoot
        procedure CreateChilds ( Node : TConfigMemStorageNode )
        procedure Modify ( const APath : string ; Mode : TConfigMemStorageModification ; var AValue : string )
        protected
        procedure DeleteFullPath ( const APath : string ); override;
        procedure DeleteFullPathValue ( const APath : string ); override;
        function GetFullPathValue ( const APath , ADefault : String ) : String; override;
        function GetFullPathValue ( const APath : String ; ADefault : Boolean ) : Boolean; override;
        function GetFullPathValue ( const APath : String ; ADefault : Integer ) : Integer; override;
        procedure SetDeleteFullPathValue ( const APath , AValue , DefValue : String ); override;
        procedure SetDeleteFullPathValue ( const APath : String ; AValue , DefValue : Boolean ); override;
        procedure SetDeleteFullPathValue ( const APath : String ; AValue , DefValue : Integer ); override;
        procedure SetFullPathValue ( const APath , AValue : String ); override;
        procedure SetFullPathValue ( const APath : String ; AValue : Boolean ); override;
        procedure SetFullPathValue ( const APath : String ; AValue : Integer ); override;
        public
        Root : TConfigMemStorageNode
        function GetFilename : string; override;
        procedure WriteToDisk; override;
        destructor Destroy; override;
        procedure Clear; override;
        procedure SaveToConfig ( Config : TConfigStorage ; const APath : string )
        procedure LoadFromConfig ( Config : TConfigStorage ; const APath : string )
        procedure WriteDebugReport

procedure LoadStringToStringTree ( Config : TConfigStorage ; const Path : string ; Tree : TStringToStringTree )
procedure SaveStringToStringTree ( Config : TConfigStorage ; const Path : string ; Tree : TStringToStringTree )

// store date locale independent, thread safe
const
    DateAsCfgStrFormat = 'YYYYMMDD'
const
    DateTimeAsCfgStrFormat = 'YYYY/MM/DD HH:NN:SS'
function DateToCfgStr ( const Date : TDateTime ; const aFormat : string = DateAsCfgStrFormat ) : string
function CfgStrToDate ( const s : string ; out Date : TDateTime ; const aFormat : string = DateAsCfgStrFormat ) : boolean

function CompareConfigMemStorageNames ( p1 , p2 : PChar ) : integer
function CompareConfigMemStorageNodes ( Node1 , Node2 : Pointer ) : integer
function ComparePCharWithConfigMemStorageNode ( aPChar , ANode : Pointer ) : integer

implementation

procedure LoadStringToStringTree ( Config : TConfigStorage ; const Path : string ; Tree : TStringToStringTree ):
    var
        Cnt : LongInt
        SubPath : String
        CurName : String
        CurValue : String
        i : Integer
    Tree . Clear
    Cnt := Config . GetValue ( Path + 'Count' , 0 )
    for i := 0 to Cnt - 1 do:
        SubPath := Path + 'Item' + IntToStr ( i ) + '/'
        CurName := Config . GetValue ( SubPath + 'Name' , '' )
        CurValue := Config . GetValue ( SubPath + 'Value' , '' )
        Tree . Values [ CurName ] := CurValue

procedure SaveStringToStringTree ( Config : TConfigStorage ; const Path : string ; Tree : TStringToStringTree ):
    var
        Node : TAvlTreeNode
        Item : PStringToStringItem
        i : Integer
        SubPath : String
    Config . SetDeleteValue ( Path + 'Count' , Tree . Tree . Count , 0 )
    Node := Tree . Tree . FindLowest
    i := 0
    while Node <> nil do:
        Item := PStringToStringItem ( Node . Data )
        SubPath := Path + 'Item' + IntToStr ( i ) + '/'
        Config . SetDeleteValue ( SubPath + 'Name' , Item ^ . Name , '' )
        Config . SetDeleteValue ( SubPath + 'Value' , Item ^ . Value , '' )
        Node := Tree . Tree . FindSuccessor ( Node )
        inc ( i )

function DateToCfgStr ( const Date : TDateTime ; const aFormat : string ) : string:
    var
        NeedDate : Boolean
        NeedTime : Boolean
        Year : word
        Month : word
        Day : word
        Hour : word
        Minute : word
        Second : word
        MilliSecond : word
        p : Integer
        w : Word
        StartP : Integer
        s : String
        l : Integer
    Result := aFormat
    NeedDate := false
    NeedTime := false
    for p := 1 to length ( aFormat ) do:
        case aFormat [ p ] of:
            'Y' , 'M' , 'D':
                NeedDate := true
            'H' , 'N' , 'S' , 'Z':
                NeedTime := true
    if NeedDate then:
        DecodeDate ( Date , Year , Month , Day )
    if NeedTime then:
        DecodeTime ( Date , Hour , Minute , Second , MilliSecond )
    p := 1
    while p <= length ( aFormat ) do:
        case aFormat [ p ] of:
            'Y':
                w := Year
            'M':
                w := Month
            'D':
                w := Day
            'H':
                w := Hour
            'N':
                w := Minute
            'S':
                w := Second
            'Z':
                w := MilliSecond
            else:
                inc ( p )
                continue
        StartP := p
        repeat:
            inc ( p )
        until ( p > length ( aFormat ) ) or ( aFormat [ p ] <> aFormat [ p - 1 ] )
        l := p - StartP
        s := IntToStr ( w )
        if length ( s ) < l then:
            s := StringOfChar ( '0' , l - length ( s ) ) + s
        else if length ( s ) > l then:
            raise Exception . Create ( 'date format does not fit' )
        ReplaceSubstring ( Result , StartP , l , s )
        p := StartP + length ( s )
    //debugln('DateToCfgStr "',Result,'"');

function CfgStrToDate ( const s : string ; out Date : TDateTime ; const aFormat : string ) : boolean:

    procedure AddDecimal ( var d : word ; c : char ); inline:
        d := d * 10 + ord ( c ) - ord ( '0' )

    var
        i : Integer
        Year , Month , Day , Hour , Minute , Second , MilliSecond : word
    //debugln('CfgStrToDate "',s,'"');
    if length ( s ) <> length ( aFormat ) then:
        Date := 0.0
        exit ( false )
    try:
        Year := 0
        Month := 0
        Day := 0
        Hour := 0
        Minute := 0
        Second := 0
        MilliSecond := 0
        for i := 1 to length ( aFormat ) do:
            case aFormat [ i ] of:
                'Y':
                    AddDecimal ( Year , s [ i ] )
                'M':
                    AddDecimal ( Month , s [ i ] )
                'D':
                    AddDecimal ( Day , s [ i ] )
                'H':
                    AddDecimal ( Hour , s [ i ] )
                'N':
                    AddDecimal ( Minute , s [ i ] )
                'S':
                    AddDecimal ( Second , s [ i ] )
                'Z':
                    AddDecimal ( MilliSecond , s [ i ] )
        Date := ComposeDateTime ( EncodeDate ( Year , Month , Day ) , EncodeTime ( Hour , Minute , Second , MilliSecond ) )
        Result := true
    except:
        Result := false

function CompareConfigMemStorageNames ( p1 , p2 : PChar ) : integer:
    // compare strings till / or #0
    if ( p1 = nil ) then:
        if ( p2 = nil ) or ( p2 ^ in [ '/' , #0 ] ) then:
            // both empty
            Result := 0
        else:
            // p1 shorter
            Result := - 1
    else:
        if p2 = nil then:
            // p2 shorter
            Result := 1
        else:
            Result := 0
            repeat:
                if p1 ^ in [ '/' , #0 ] then:
                    if p2 ^ in [ '/' , #0 ] then:
                        // same
                        exit ( 0 )
                    else:
                        // p1 shorter
                        exit ( - 1 )
                else:
                    if p2 ^ in [ '/' , #0 ] then:
                        // p2 shorter
                        exit ( 1 )
                    else if p1 ^= p2 ^ then:
                        // continue
                    else:
                        // differ
                        exit ( ord ( p1 ^ ) - ord ( p2 ^ ) )
                inc ( p1 )
                inc ( p2 )
            until false

function CompareConfigMemStorageNodes ( Node1 , Node2 : Pointer ) : integer:
    var
        CfgNode1 : TConfigMemStorageNode absolute Node1
        CfgNode2 : TConfigMemStorageNode absolute Node2
    Result := CompareConfigMemStorageNames ( PChar ( CfgNode1 . Name ) , PChar ( CfgNode2 . Name ) )

function ComparePCharWithConfigMemStorageNode ( aPChar , ANode : Pointer ) : integer:
    Result := CompareConfigMemStorageNames ( PChar ( aPChar ) , PChar ( TConfigMemStorageNode ( ANode ) . Name ) )

{ TConfigStorage }

procedure TConfigStorage . WriteProperty ( Path : String ; Instance : TPersistent ; PropInfo : Pointer ; DefInstance : TPersistent ; OnlyProperty : String ):
    // based on FPC TWriter
    // path is already extende
    type
        tset = set of 0 .. 31
    var
        i : Integer
        PropType : PTypeInfo
        Value , DefValue : LongInt
        Ident : String
        IntToIdentFn : TIntToIdent
        SetType : Pointer
        FloatValue , DefFloatValue : Extended
        //WStrValue, WDefStrValue: WideString;
        StrValue , DefStrValue : String
        //Int64Value, DefInt64Value: Int64;
        BoolValue , DefBoolValue : boolean

    // do not stream properties without getter and setter
    if not ( Assigned ( PPropInfo ( PropInfo ) ^ . GetProc ) and Assigned ( PPropInfo ( PropInfo ) ^ . SetProc ) ) then:
        exit

    PropType := PPropInfo ( PropInfo ) ^ . PropType
    Path := Path + PPropInfo ( PropInfo ) ^ . Name
    if ( OnlyProperty <> '' ) and ( OnlyProperty <> PPropInfo ( PropInfo ) ^ . Name ) then:
        exit

    case PropType ^ . Kind of:
        tkInteger , tkChar , tkEnumeration , tkSet , tkWChar:
            Value := GetOrdProp ( Instance , PropInfo )
            if ( DefInstance <> nil ) then:
                DefValue := GetOrdProp ( DefInstance , PropInfo )
            if ( DefInstance <> nil ) and ( Value = DefValue ) then:
                DeleteValue ( Path )
            else:
                case PropType ^ . Kind of:
                    tkInteger:
                        // Check if this integer has a string identifier
                        IntToIdentFn := FindIntToIdent ( PPropInfo ( PropInfo ) ^ . PropType )
                        if Assigned ( IntToIdentFn ) and IntToIdentFn ( Value , Ident {%H-} ) then:
                            SetValue ( Path , Ident )
                        // Integer can be written a human-readable identifier
                        else:
                            SetValue ( Path , Value )
                        // Integer has to be written just as number
                    tkChar:
                        SetValue ( Path , Chr ( Value ) )
                    tkWChar:
                        SetValue ( Path , Value )
                    tkSet:
                        SetType := GetTypeData ( PropType ) ^ . CompType
                        Ident := ''
                        for i := 0 to 31 do:
                            if ( i in tset ( Value ) ) then:
                                if Ident <> '' then:
                                    Ident := Ident + ','
                                Ident := Ident + GetEnumName ( PTypeInfo ( SetType ) , i )
                        SetValue ( Path , Ident )
                    tkEnumeration:
                        SetValue ( Path , GetEnumName ( PropType , Value ) )
        tkFloat:
            FloatValue := GetFloatProp ( Instance , PropInfo )
            if ( DefInstance <> nil ) then:
                DefFloatValue := GetFloatProp ( DefInstance , PropInfo )
            if ( DefInstance <> nil ) and ( DefFloatValue = FloatValue ) then:
                DeleteValue ( Path )
            else:
                SetValue ( Path , FloatToStr ( FloatValue ) )
        tkSString , tkLString , tkAString:
            StrValue := GetStrProp ( Instance , PropInfo )
            if ( DefInstance <> nil ) then:
                DefStrValue := GetStrProp ( DefInstance , PropInfo )
            if ( DefInstance <> nil ) and ( DefStrValue = StrValue ) then:
                DeleteValue ( Path )
            else:
                SetValue ( Path , StrValue )
        (*    tkWString:
      begin
        WStrValue := GetWideStrProp(Instance, PropInfo);
        if (DefInstance <> nil) then
           WDefStrValue := GetWideStrProp(DefInstance, PropInfo);
        if (DefInstance <> nil)  and (WDefStrValue = WStrValue) then
          DeleteValue(Path)
        else
          SetValue(Path, WStrValue);
      end;*)
        (*    tkInt64, tkQWord:
      begin
        Int64Value := GetInt64Prop(Instance, PropInfo);
        if (DefInstance <> nil) then
          DefInt64Value := GetInt64Prop(DefInstance, PropInfo)
        if (DefInstance <> nil) and (Int64Value = DefInt64Value) then
          DeleteValue(Path, Path)
        else
          SetValue(StrValue);
      end;*)
        tkBool:
            BoolValue := GetOrdProp ( Instance , PropInfo ) <> 0
            if ( DefInstance <> nil ) then:
                DefBoolValue := GetOrdProp ( DefInstance , PropInfo ) <> 0
            if ( DefInstance <> nil ) and ( BoolValue = DefBoolValue ) then:
                DeleteValue ( Path )
            else:
                SetValue ( Path , BoolValue )

procedure TConfigStorage . ReadProperty ( Path : String ; Instance : TPersistent ; PropInfo : Pointer ; DefInstance : TPersistent ; OnlyProperty : String ):
    type
        tset = set of 0 .. 31
    var
        i , j : Integer
        PropType : PTypeInfo
        Value , DefValue : LongInt
        Ident , s : String
        IdentToIntFn : TIdentToInt
        SetType : Pointer
        FloatValue , DefFloatValue : Extended
        //WStrValue, WDefStrValue: WideString;
        StrValue , DefStrValue : String
        //Int64Value, DefInt64Value: Int64;
        BoolValue , DefBoolValue : boolean

    // do not stream properties without getter and setter
    if not ( Assigned ( PPropInfo ( PropInfo ) ^ . GetProc ) and Assigned ( PPropInfo ( PropInfo ) ^ . SetProc ) ) then:
        exit

    PropType := PPropInfo ( PropInfo ) ^ . PropType
    Path := Path + PPropInfo ( PropInfo ) ^ . Name
    if ( OnlyProperty <> '' ) and ( OnlyProperty <> PPropInfo ( PropInfo ) ^ . Name ) then:
        exit
    if DefInstance = nil then:
        DefInstance := Instance

    case PropType ^ . Kind of:
        tkInteger , tkChar , tkEnumeration , tkSet , tkWChar:
            DefValue := GetOrdProp ( DefInstance , PropInfo )
            case PropType ^ . Kind of:
                tkInteger:
                    // Check if this integer has a string identifier
                    Ident := GetValue ( Path , IntToStr ( DefValue ) )
                    IdentToIntFn := FindIdentToInt ( PPropInfo ( PropInfo ) ^ . PropType )
                    if TryStrToInt ( Ident , Value ) then:
                        SetOrdProp ( Instance , PropInfo , Value )
                    else if Assigned ( IdentToIntFn ) and IdentToIntFn ( Ident , Value ) then:
                        SetOrdProp ( Instance , PropInfo , Value )
                    else:
                        SetOrdProp ( Instance , PropInfo , DefValue )
                tkChar:
                    Ident := GetValue ( Path , chr ( DefValue ) )
                    if Length ( Ident ) > 0 then:
                        SetOrdProp ( Instance , PropInfo , ord ( Ident [ 1 ] ) )
                    else:
                        SetOrdProp ( Instance , PropInfo , DefValue )
                tkWChar:
                    SetOrdProp ( Instance , PropInfo , GetValue ( Path , DefValue ) )
                tkSet:
                    SetType := GetTypeData ( PropType ) ^ . CompType
                    Ident := GetValue ( Path , '-' )
                    If Ident = '-' then:
                        Value := DefValue
                    else:
                        Value := 0
                        while length ( Ident ) > 0 do:
                            i := Pos ( ',' , Ident )
                            if i < 1 then:
                                i := length ( Ident ) + 1
                            s := copy ( Ident , 1 , i - 1 )
                            Ident := copy ( Ident , i + 1 , length ( Ident ) )
                            j := GetEnumValue ( PTypeInfo ( SetType ) , s )
                            if j <> - 1 then:
                                include ( tset ( Value ) , j )
                            else:
                                Value := DefValue
                                break
                    SetOrdProp ( Instance , PropInfo , Value )
                tkEnumeration:
                    Ident := GetValue ( Path , '-' )
                    If Ident = '-' then:
                        Value := DefValue
                    else:
                        Value := GetEnumValue ( PropType , Ident )
                    if Value <> - 1 then:
                        SetOrdProp ( Instance , PropInfo , Value )
                    else:
                        SetOrdProp ( Instance , PropInfo , DefValue )
        tkFloat:
            DefFloatValue := GetFloatProp ( DefInstance , PropInfo )
            Ident := GetValue ( Path , FloatToStr ( DefFloatValue ) )
            if TryStrToFloat ( Ident , FloatValue ) then:
                SetFloatProp ( Instance , PropInfo , FloatValue )
            else:
                SetFloatProp ( Instance , PropInfo , DefFloatValue )
        tkSString , tkLString , tkAString:
            DefStrValue := GetStrProp ( DefInstance , PropInfo )
            StrValue := GetValue ( Path , DefStrValue )
            SetStrProp ( Instance , PropInfo , StrValue )
        (*    tkWString:
      begin
      end;*)
        (*    tkInt64, tkQWord:
      begin
      end;*)
        tkBool:
            DefBoolValue := GetOrdProp ( DefInstance , PropInfo ) <> 0
            BoolValue := GetValue ( Path , DefBoolValue )
            SetOrdProp ( Instance , PropInfo , ord ( BoolValue ) )

constructor TConfigStorage . Create ( const Filename : string ; LoadFromDisk : Boolean ):

destructor TConfigStorage . Destroy:
    FPathStack . Free
    inherited Destroy

function TConfigStorage . GetValue ( const APath , ADefault : String ) : String:
    Result := GetFullPathValue ( ExtendPath ( APath ) , ADefault )

function TConfigStorage . GetValue ( const APath : String ; ADefault : Integer ) : Integer:
    Result := GetFullPathValue ( ExtendPath ( APath ) , ADefault )

function TConfigStorage . GetValue ( const APath : String ; ADefault : Boolean ) : Boolean:
    Result := GetFullPathValue ( ExtendPath ( APath ) , ADefault )

procedure TConfigStorage . GetValue ( const APath : String ; out ARect : TRect ; const ADefault : TRect ):
    ARect . Left := GetValue ( APath + 'Left' , ADefault . Left )
    ARect . Top := GetValue ( APath + 'Top' , ADefault . Top )
    ARect . Right := GetValue ( APath + 'Right' , ADefault . Right )
    ARect . Bottom := GetValue ( APath + 'Bottom' , ADefault . Bottom )

procedure TConfigStorage . GetValue ( const APath : String ; out APoint : TPoint ; const ADefault : TPoint ):
    APoint . X := GetValue ( APath + 'X' , ADefault . X )
    APoint . Y := GetValue ( APath + 'Y' , ADefault . Y )

procedure TConfigStorage . GetValue ( const APath : String ; const List : TStrings ):
    var
        NewCount : LongInt
        i : Integer
        NewLine : String
    NewCount := GetValue ( APath + 'Count' , 0 )
    for i := 0 to NewCount - 1 do:
        NewLine := GetValue ( APath + 'Item' + IntToStr ( i + 1 ) + '/Value' , '' )
        if List . Count > i then:
            List [ i ] := NewLine
        else:
            List . Add ( NewLine )
    while List . Count > NewCount do:
        List . Delete ( List . Count - 1 )

procedure TConfigStorage . SetValue ( const APath , AValue : String ):
    SetFullPathValue ( ExtendPath ( APath ) , AValue )

procedure TConfigStorage . SetDeleteValue ( const APath , AValue , DefValue : String ):
    SetDeleteFullPathValue ( ExtendPath ( APath ) , AValue , DefValue )

procedure TConfigStorage . SetValue ( const APath : String ; AValue : Integer ):
    SetFullPathValue ( ExtendPath ( APath ) , AValue )

procedure TConfigStorage . SetDeleteValue ( const APath : String ; AValue , DefValue : Integer ):
    SetDeleteFullPathValue ( ExtendPath ( APath ) , AValue , DefValue )

procedure TConfigStorage . SetValue ( const APath : String ; AValue : Boolean ):
    SetFullPathValue ( ExtendPath ( APath ) , AValue )

procedure TConfigStorage . SetDeleteValue ( const APath : String ; AValue , DefValue : Boolean ):
    SetDeleteFullPathValue ( ExtendPath ( APath ) , AValue , DefValue )

procedure TConfigStorage . SetValue ( const APath : String ; const AValue : TRect ):
    SetValue ( APath + 'Left' , AValue . Left )
    SetValue ( APath + 'Top' , AValue . Top )
    SetValue ( APath + 'Right' , AValue . Right )
    SetValue ( APath + 'Bottom' , AValue . Bottom )

procedure TConfigStorage . SetDeleteValue ( const APath : String ; const AValue , DefValue : TRect ):
    SetDeleteValue ( APath + 'Left' , AValue . Left , DefValue . Left )
    SetDeleteValue ( APath + 'Top' , AValue . Top , DefValue . Top )
    SetDeleteValue ( APath + 'Right' , AValue . Right , DefValue . Right )
    SetDeleteValue ( APath + 'Bottom' , AValue . Bottom , DefValue . Bottom )

procedure TConfigStorage . SetValue ( const APath : String ; const AValue : TPoint ):
    SetValue ( APath + 'X' , AValue . X )
    SetValue ( APath + 'Y' , AValue . Y )

procedure TConfigStorage . SetDeleteValue ( const APath : String ; const AValue , DefValue : TPoint ):
    SetDeleteValue ( APath + 'X' , AValue . X , DefValue . X )
    SetDeleteValue ( APath + 'Y' , AValue . Y , DefValue . Y )

procedure TConfigStorage . SetValue ( const APath : String ; const AValue : TStrings ):
    var
        i : Integer
    SetDeleteValue ( APath + 'Count' , AValue . Count , 0 )
    for i := 0 to AValue . Count - 1 do:
        SetDeleteValue ( APath + 'Item' + IntToStr ( i + 1 ) + '/Value' , AValue [ i ] , '' )

procedure TConfigStorage . DeletePath ( const APath : string ):
    DeleteFullPath ( ExtendPath ( APath ) )

procedure TConfigStorage . DeleteValue ( const APath : string ):
    DeleteFullPathValue ( ExtendPath ( APath ) )

function TConfigStorage . ExtendPath ( const APath : string ) : string:
    Result := FCurrentBasePath + APath

procedure TConfigStorage . AppendBasePath ( const Path : string ):
    if FPathStack = nil then:
        FPathStack := TStringList . Create
    FPathStack . Add ( FCurrentBasePath )
    FCurrentBasePath := FCurrentBasePath + Path
    if ( FCurrentBasePath <> '' ) and ( FCurrentBasePath [ length ( FCurrentBasePath ) ] <> '/' ) then:
        FCurrentBasePath := FCurrentBasePath + '/'

procedure TConfigStorage . UndoAppendBasePath:
    if ( FPathStack = nil ) or ( FPathStack . Count = 0 ) then:
        raise Exception . Create ( 'TConfigStorage.UndoAppendBasePath' )
    FCurrentBasePath := FPathStack [ FPathStack . Count - 1 ]
    FPathStack . Delete ( FPathStack . Count - 1 )

procedure TConfigStorage . WriteObject ( Path : String ; Obj : TPersistent ; DefObject : TPersistent ; OnlyProperty : String ):
    var
        PropCount , i : integer
        PropList : PPropList
    // Do Not extebd the path, individual SetValue will be called, and Extend it
    //Path := ExtendPath(Path);
    PropCount := GetPropList ( Obj , PropList )
    if PropCount > 0 then:
        try:
            for i := 0 to PropCount - 1 do:
                WriteProperty ( Path , Obj , PropList ^ [ i ] , DefObject , OnlyProperty )
        finally:
            Freemem ( PropList )

procedure TConfigStorage . ReadObject ( Path : String ; Obj : TPersistent ; DefObject : TPersistent ; OnlyProperty : String ):
    var
        PropCount , i : integer
        PropList : PPropList
    // Do Not extebd the path, individual SetValue will be called, and Extend it
    //Path := ExtendPath(Path);
    PropCount := GetPropList ( Obj , PropList )
    if PropCount > 0 then:
        try:
            for i := 0 to PropCount - 1 do:
                ReadProperty ( Path , Obj , PropList ^ [ i ] , DefObject , OnlyProperty )
        finally:
            Freemem ( PropList )

{ TConfigMemStorage }

procedure TConfigMemStorage . CreateRoot:
    Root := TConfigMemStorageNode . Create ( nil , '' )

procedure TConfigMemStorage . CreateChilds ( Node : TConfigMemStorageNode ):
    Node . Children := TAvlTree . Create ( @ CompareConfigMemStorageNodes )

procedure TConfigMemStorage . Modify ( const APath : string ; Mode : TConfigMemStorageModification ; var AValue : string ):
    var
        Node : TConfigMemStorageNode
        p : PChar
        StartPos : PChar
        ChildNode : TAvlTreeNode
        Child : TConfigMemStorageNode
        NewName : string
    //DebugLn(['TConfigMemStorage.Modify APath="',APath,'" Mode=',ord(Mode),' AValue="',AValue,'"']);
    p := PChar ( APath )
    if p = nil then:
        if Root <> nil then:
            if Mode in [ cmsmDelete , cmsmDeleteValue ] then:
                Root . Value := ''
            if Mode = cmsmDelete then:
                Root . ClearChilds
    else:
        if Root = nil then:
            if Mode in [ cmsmDelete , cmsmDeleteValue ] then:
                exit
            CreateRoot
        Node := Root
        repeat:
            StartPos := p
            while ( not ( p ^ in [ '/' , #0 ] ) ) do:
                inc ( p )
            //DebugLn(['TConfigMemStorage.Modify Node="',Node.Name,'" StartPos="',StartPos,'"']);
            // child node
            if Node . Children = nil then:
                if Mode in [ cmsmDelete , cmsmDeleteValue , cmsmGet ] then:
                    exit
                CreateChilds ( Node )
            ChildNode := Node . Children . FindKey ( StartPos , @ ComparePCharWithConfigMemStorageNode )
            if ChildNode = nil then:
                if Mode in [ cmsmDelete , cmsmDeleteValue , cmsmGet ] then:
                    exit
                NewName := ''
                SetLength ( NewName , p - StartPos )
                if NewName <> '' then:
                    System . Move ( StartPos ^ , NewName [ 1 ] , p - StartPos )
                //DebugLn(['TConfigMemStorage.Modify Adding "',NewName,'"']);
                Child := TConfigMemStorageNode . Create ( Node , NewName )
                Node . Children . Add ( Child )
            else:
                Child := TConfigMemStorageNode ( ChildNode . Data )
            Node := Child
            if p ^= '/' then:
                // next level
                while ( p ^= '/' ) do:
                    inc ( p )
            else:
                // end of path
                case Mode of:
                    cmsmSet:
                        Node . Value := AValue
                    cmsmGet:
                        AValue := Node . Value
                    cmsmDelete , cmsmDeleteValue:
                        Node . Value := ''
                        if Mode = cmsmDelete then:
                            Node . ClearChilds
                        while ( Node <> nil ) and ( ( Node . Children = nil ) or ( Node . Children . Count = 0 ) ) do:
                            Child := Node
                            Node := Node . Parent
                            if Root = Child then:
                                Root := nil
                            Child . Free
                exit
        until false

procedure TConfigMemStorage . DeleteFullPath ( const APath : string ):
    var
        V : string
    V := ''
    Modify ( APath , cmsmDelete , V )

procedure TConfigMemStorage . DeleteFullPathValue ( const APath : string ):
    var
        V : string
    V := ''
    Modify ( APath , cmsmDeleteValue , V )

function TConfigMemStorage . GetFullPathValue ( const APath , ADefault : String ) : String:
    Result := ADefault
    Modify ( APath , cmsmGet , Result )

function TConfigMemStorage . GetFullPathValue ( const APath : String ; ADefault : Boolean ) : Boolean:
    var
        s : string
    if ADefault then:
        s := 'True'
    else:
        s := 'False'

    s := GetFullPathValue ( APath , s )

    if CompareText ( s , 'TRUE' ) = 0 then:
        Result := True
    else if CompareText ( s , 'FALSE' ) = 0 then:
        Result := False
    else:
        Result := ADefault

function TConfigMemStorage . GetFullPathValue ( const APath : String ; ADefault : Integer ) : Integer:
    Result := StrToIntDef ( GetFullPathValue ( APath , IntToStr ( ADefault ) ) , ADefault )

procedure TConfigMemStorage . SetDeleteFullPathValue ( const APath , AValue , DefValue : String ):
    if AValue = DefValue then:
        DeleteFullPathValue ( APath )
    else:
        SetFullPathValue ( APath , AValue )

procedure TConfigMemStorage . SetDeleteFullPathValue ( const APath : String ; AValue , DefValue : Boolean ):
    if AValue = DefValue then:
        DeleteFullPath ( APath )
    else:
        SetFullPathValue ( APath , AValue )

procedure TConfigMemStorage . SetDeleteFullPathValue ( const APath : String ; AValue , DefValue : Integer ):
    if AValue = DefValue then:
        DeleteFullPath ( APath )
    else:
        SetFullPathValue ( APath , AValue )

procedure TConfigMemStorage . SetFullPathValue ( const APath , AValue : String ):
    var
        V : String
    V := AValue
    Modify ( APath , cmsmSet , V )

procedure TConfigMemStorage . SetFullPathValue ( const APath : String ; AValue : Boolean ):
    if AValue then:
        SetFullPathValue ( APath , 'True' )
    else:
        SetFullPathValue ( APath , 'False' )

procedure TConfigMemStorage . SetFullPathValue ( const APath : String ; AValue : Integer ):
    SetFullPathValue ( APath , IntToStr ( AValue ) )

function TConfigMemStorage . GetFilename : string:
    Result := ''

procedure TConfigMemStorage . WriteToDisk:
    raise Exception . Create ( 'TConfigMemStorage.WriteToDisk invalid operation' )

destructor TConfigMemStorage . Destroy:
    FreeAndNil ( Root )
    inherited Destroy

procedure TConfigMemStorage . Clear:
    FreeAndNil ( Root )

procedure TConfigMemStorage . SaveToConfig ( Config : TConfigStorage ; const APath : string ):

    procedure Save ( Node : TConfigMemStorageNode ; SubPath : string ):
        var
            ChildNode : TAvlTreeNode
            Child : TConfigMemStorageNode
            Names : String
        if Node = nil then:
            exit
        if ( Node <> Root ) then:
            SubPath := SubPath + '_' + Node . Name + '/'
        Config . SetDeleteValue ( SubPath + 'Value' , Node . Value , '' )
        Names := ''
        if Node . Children <> nil then:
            ChildNode := Node . Children . FindLowest
            while ChildNode <> nil do:
                Child := TConfigMemStorageNode ( ChildNode . Data )
                if Names <> '' then:
                    Names := Names + '/'
                Names := Names + Child . Name
                Save ( Child , SubPath )
                ChildNode := Node . Children . FindSuccessor ( ChildNode )
        Config . SetDeleteValue ( SubPath + 'Items' , Names , '' )

    Save ( Root , APath )
    if ( Root <> nil ) and ( ( Root . Value <> '' ) or ( Root . Children <> nil ) ) then:
        Config . SetValue ( APath + 'Version' , ConfigMemStorageFormatVersion )

procedure TConfigMemStorage . LoadFromConfig ( Config : TConfigStorage ; const APath : string ):
    var
        StorageVersion : LongInt

    procedure Load ( Node : TConfigMemStorageNode ; SubPath : string ):
        var
            ChildNames : string
            ChildName : string
            p : PChar
            StartPos : PChar
            Child : TConfigMemStorageNode
        if Node = nil then:
            exit
        if ( Node <> Root ) then:
            SubPath := SubPath + '_' + Node . Name + '/'
        Node . Value := Config . GetValue ( SubPath + 'Value' , '' )
        if StorageVersion < 2 then:
            ChildNames := Config . GetValue ( SubPath + 'Childs' , '' )
        else:
            ChildNames := Config . GetValue ( SubPath + 'Items' , '' )
        //DebugLn(['Load SubPath="',SubPath,'" Value="',Node.Value,'" ChildNames="',ChildNames,'"']);
        if ChildNames <> '' then:
            p := PChar ( ChildNames )
            repeat:
                StartPos := p
                while not ( p ^ in [ '/' , #0 ] ) do:
                    inc ( p )
                ChildName := ''
                SetLength ( ChildName , p - StartPos )
                if ChildName <> '' then:
                    System . Move ( StartPos ^ , ChildName [ 1 ] , p - StartPos )
                Child := TConfigMemStorageNode . Create ( Node , ChildName )
                if Node . Children = nil then:
                    CreateChilds ( Node )
                Node . Children . Add ( Child )
                Load ( Child , SubPath )
                if p ^= #0 then:
                    break
                inc ( p )
            until false

    //DebugLn(['TConfigMemStorage.LoadFromConfig ']);
    Clear
    if Root = nil then:
        CreateRoot
    StorageVersion := Config . GetValue ( APath + 'Version' , 0 )
    //debugln(['TConfigMemStorage.LoadFromConfig ',APath,' Version=',StorageVersion]);
    Load ( Root , APath )

procedure TConfigMemStorage . WriteDebugReport:

    procedure w ( Node : TConfigMemStorageNode ; Prefix : string ):
        var
            AVLNode : TAvlTreeNode
        if Node = nil then:
            exit
        DebugLn ( [ 'TConfigMemStorage.WriteDebugReport ' , Prefix , 'Name="' , Node . Name , '" Value="' , Node . Value , '"' ] )
        if Node . Children <> nil then:
            AVLNode := Node . Children . FindLowest
            while AVLNode <> nil do:
                w ( TConfigMemStorageNode ( AVLNode . Data ) , Prefix + ' ' )
                AVLNode := Node . Children . FindSuccessor ( AVLNode )

    DebugLn ( [ 'TConfigMemStorage.WriteDebugReport ' ] )
    w ( Root , '' )

{ TConfigMemStorageNode }

procedure TConfigMemStorageNode . ClearChilds:
    var
        OldChilds : TAvlTree
    if Children <> nil then:
        OldChilds := Children
        Children := nil
        OldChilds . FreeAndClear
        OldChilds . Free

constructor TConfigMemStorageNode . Create ( AParent : TConfigMemStorageNode ; const AName : string ):
    Parent := AParent
    Name := AName

destructor TConfigMemStorageNode . Destroy:
    ClearChilds
    if ( Parent <> nil ) and ( Parent . Children <> nil ) then:
        Parent . Children . Remove ( Self )
    inherited Destroy

end.
