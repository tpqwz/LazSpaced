{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit OIFavoriteProperties

{$MODE OBJFPC}
{$H+}

interface

// FCL
// LCL
// LazUtils
// IdeIntf
uses Classes , SysUtils , LCLPlatformDef , LazUtilities , LazConfigStorage , LazLoggerBase , PropEdits

type
    TWidgetSetRestrictionsArray = array [ TLCLPlatform ] of Integer

    { TOIFavoriteProperty
    BaseClassName }
    TOIFavoriteProperty = class:
        protected
        BaseClass : TPersistentClass
        BaseClassname : string
        PropertyName : string
        Include : boolean
        // include or exclude
        public
        constructor Create ( ABaseClass : TPersistentClass ; const APropertyName : string ; TheInclude : boolean )
        function Constrains ( AnItem : TOIFavoriteProperty ) : boolean
        function IsFavorite ( AClass : TPersistentClass ; const APropertyName : string ) : boolean
        function Compare ( AFavorite : TOIFavoriteProperty ) : integer
        procedure SaveToConfig ( ConfigStore : TConfigStorage ; const Path : string )
        procedure Assign ( Src : TOIFavoriteProperty ); virtual;
        function CreateCopy : TOIFavoriteProperty
        function DebugReportAsString : string

    { TOIRestrictedProperty}
    TOIRestrictedProperty = class ( TOIFavoriteProperty ):
        protected
        FWidgetSets : TLCLPlatforms
        public
        function IsRestricted ( AClass : TPersistentClass ; const APropertyName : string ) : TLCLPlatforms
        procedure CheckRestrictions ( AClass : TClass ; var ARestrictions : TWidgetSetRestrictionsArray )
        // check restrictions for non properties

        property WidgetSets : TLCLPlatforms read FWidgetSets write FWidgetSets

    { TOIFavoriteProperties }

    TOIFavoriteProperties = class:
        private
        FItems : TFPList
        // list of TOIFavoriteProperty
        FModified : Boolean
        FSorted : Boolean
        FDoublesDeleted : Boolean
        protected
        function GetCount : integer; virtual;
        function GetItems ( Index : integer ) : TOIFavoriteProperty; virtual;
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear; virtual;
        procedure Assign ( Src : TOIFavoriteProperties ); virtual;
        function CreateCopy : TOIFavoriteProperties
        function Contains ( AnItem : TOIFavoriteProperty ) : Boolean; virtual;
        procedure Add ( NewItem : TOIFavoriteProperty ); virtual;
        procedure AddNew ( NewItem : TOIFavoriteProperty )
        procedure Remove ( AnItem : TOIFavoriteProperty ); virtual;
        procedure DeleteConstraints ( AnItem : TOIFavoriteProperty ); virtual;
        function IsFavorite ( AClass : TPersistentClass ; const PropertyName : string ) : boolean
        function AreFavorites ( Selection : TPersistentSelectionList ; const PropertyName : string ) : boolean
        procedure LoadFromConfig ( ConfigStore : TConfigStorage ; const Path : string )
        procedure SaveToConfig ( ConfigStore : TConfigStorage ; const Path : string )
        procedure MergeConfig ( ConfigStore : TConfigStorage ; const Path : string )
        procedure SaveNewItemsToConfig ( ConfigStore : TConfigStorage ; const Path : string ; BaseFavorites : TOIFavoriteProperties )
        procedure Sort; virtual;
        procedure DeleteDoubles; virtual;
        function IsEqual ( TheFavorites : TOIFavoriteProperties ) : boolean
        function GetSubtractList ( FavoritesToSubtract : TOIFavoriteProperties ) : TList
        procedure WriteDebugReport
        public
        property Items [ Index : integer ] : TOIFavoriteProperty read GetItems
        default
        property Count : integer read GetCount
        property Modified : Boolean read FModified write FModified
        property Sorted : Boolean read FSorted
        property DoublesDeleted : boolean read FDoublesDeleted
    TOIFavoritePropertiesClass = class of TOIFavoriteProperties

    { TOIRestrictedProperties }

    TOIRestrictedProperties = class ( TOIFavoriteProperties ):
        public
        WidgetSetRestrictions : TWidgetSetRestrictionsArray
        constructor Create

        function IsRestricted ( AClass : TPersistentClass ; const PropertyName : string ) : TLCLPlatforms
        function AreRestricted ( Selection : TPersistentSelectionList ; const PropertyName : string ) : TLCLPlatforms

implementation

function CompareOIFavoriteProperties ( Data1 , Data2 : Pointer ) : integer:
    var
        Favorite1 : TOIFavoriteProperty
        Favorite2 : TOIFavoriteProperty
    Favorite1 := TOIFavoriteProperty ( Data1 )
    Favorite2 := TOIFavoriteProperty ( Data2 )
    Result := Favorite1 . Compare ( Favorite2 )

{ TOIFavoriteProperties }

function TOIFavoriteProperties . GetCount : integer:
    Result := FItems . Count

function TOIFavoriteProperties . GetItems ( Index : integer ) : TOIFavoriteProperty:
    Result := TOIFavoriteProperty ( FItems [ Index ] )

constructor TOIFavoriteProperties . Create:
    FItems := TFPList . Create

destructor TOIFavoriteProperties . Destroy:
    Clear
    FreeAndNil ( FItems )
    inherited Destroy

procedure TOIFavoriteProperties . Clear:
    var
        i : Integer
    for i := 0 to FItems . Count - 1 do:
        TObject ( FItems [ i ] ) . Free
    FItems . Clear
    FSorted := true

procedure TOIFavoriteProperties . Assign ( Src : TOIFavoriteProperties ):
    var
        i : Integer
    Clear
    for i := 0 to Src . Count - 1 do:
        FItems . Add ( Src [ i ] . CreateCopy )
    FModified := Src . Modified
    FDoublesDeleted := Src . DoublesDeleted
    FSorted := Src . Sorted

function TOIFavoriteProperties . CreateCopy : TOIFavoriteProperties:
    Result := TOIFavoriteProperties . Create
    Result . Assign ( Self )

function TOIFavoriteProperties . Contains ( AnItem : TOIFavoriteProperty ) : Boolean:
    var
        i : Integer
    for i := Count - 1 downto 0 do:
        if Items [ i ] . Compare ( AnItem ) = 0 then:
            Result := true
            exit
    Result := false

procedure TOIFavoriteProperties . Add ( NewItem : TOIFavoriteProperty ):
    FItems . Add ( NewItem )
    FSorted := ( Count <= 1 ) or ( FSorted and ( Items [ Count - 1 ] . Compare ( Items [ Count - 2 ] ) < 0 ) )
    FDoublesDeleted := FSorted and ( ( Count <= 1 ) or ( Items [ Count - 1 ] . Compare ( Items [ Count - 2 ] ) <> 0 ) )
    Modified := true

procedure TOIFavoriteProperties . AddNew ( NewItem : TOIFavoriteProperty ):
    if Contains ( NewItem ) then:
        NewItem . Free
    else:
        Add ( NewItem )

procedure TOIFavoriteProperties . Remove ( AnItem : TOIFavoriteProperty ):
    Modified := FItems . Remove ( AnItem ) >= 0

procedure TOIFavoriteProperties . DeleteConstraints ( AnItem : TOIFavoriteProperty ):
    // delete all items, that would constrain AnItem
    var
        i : Integer
        CurItem : TOIFavoriteProperty
    for i := Count - 1 downto 0 do:
        CurItem := Items [ i ]
        if CurItem . Constrains ( AnItem ) then:
            FItems . Delete ( i )
            Modified := true
            CurItem . Free

function TOIFavoriteProperties . IsFavorite ( AClass : TPersistentClass ; const PropertyName : string ) : boolean:
    var
        i : Integer
        CurItem : TOIFavoriteProperty
        BestItem : TOIFavoriteProperty
    if ( AClass = nil ) or ( PropertyName = '' ) then:
        Result := false
        exit
    BestItem := nil
    for i := 0 to Count - 1 do:
        CurItem := Items [ i ]
        if not CurItem . IsFavorite ( AClass , PropertyName ) then:
            continue
        if ( BestItem = nil ) or ( AClass . InheritsFrom ( BestItem . BaseClass ) ) then:
            //debugln('TOIFavoriteProperties.IsFavorite ',AClass.ClassName,' ',PropertyName);
            BestItem := CurItem
    Result := ( BestItem <> nil ) and BestItem . Include

function TOIFavoriteProperties . AreFavorites ( Selection : TPersistentSelectionList ; const PropertyName : string ) : boolean:
    var
        i : Integer
    Result := ( Selection <> nil ) and ( Selection . Count > 0 )
    if not Result then:
        exit
    for i := 0 to Selection . Count - 1 do:
        if not IsFavorite ( TPersistentClass ( Selection [ i ] . ClassType ) , PropertyName ) then:
            Result := false
            exit

procedure TOIFavoriteProperties . LoadFromConfig ( ConfigStore : TConfigStorage ; const Path : string ):
    var
        NewCount : LongInt
        i : Integer
        NewItem : TOIFavoriteProperty
        p : String
        NewPropertyName : String
        NewInclude : Boolean
        NewBaseClassname : String
        NewBaseClass : TPersistentClass
    Clear
    NewCount := ConfigStore . GetValue ( Path + 'Count' , 0 )
    for i := 0 to NewCount - 1 do:
        p := Path + 'Item' + IntToStr ( i ) + '/'
        NewPropertyName := ConfigStore . GetValue ( p + 'PropertyName' , '' )
        if not IsValidIdent ( NewPropertyName ) then:
            continue
        NewInclude := ConfigStore . GetValue ( p + 'Include' , true )
        NewBaseClassname := ConfigStore . GetValue ( p + 'BaseClass' , '' )
        if not IsValidIdent ( NewBaseClassname ) then:
            continue
        NewBaseClass := GetClass ( NewBaseClassname )
        NewItem := TOIFavoriteProperty . Create ( NewBaseClass , NewPropertyName , NewInclude )
        NewItem . BaseClassName := NewBaseClassname
        Add ( NewItem )
    {$IFDEF DebugFavoriteroperties}
    debugln ( 'TOIFavoriteProperties.LoadFromConfig END' ) ; WriteDebugReport
    {$ENDIF}

procedure TOIFavoriteProperties . SaveToConfig ( ConfigStore : TConfigStorage ; const Path : string ):
    var
        i : Integer
    ConfigStore . SetDeleteValue ( Path + 'Count' , Count , 0 )
    for i := 0 to Count - 1 do:
        Items [ i ] . SaveToConfig ( ConfigStore , Path + 'Item' + IntToStr ( i ) + '/' )

procedure TOIFavoriteProperties . MergeConfig ( ConfigStore : TConfigStorage ; const Path : string ):
    var
        NewFavorites : TOIFavoriteProperties
        OldItem : TOIFavoriteProperty
        NewItem : TOIFavoriteProperty
        cmp : LongInt
        NewIndex : Integer
        OldIndex : Integer
    NewFavorites := TOIFavoritePropertiesClass ( ClassType ) . Create
    {$IFDEF DebugFavoriteroperties}
    debugln ( 'TOIFavoriteProperties.MergeConfig ' , dbgsName ( NewFavorites ) , ' ' , dbgsName ( NewFavorites . FItems ) )
    {$ENDIF}
    try:
        // load config
        NewFavorites . LoadFromConfig ( ConfigStore , Path )
        // sort both to see the differences
        NewFavorites . DeleteDoubles
        // descending
        DeleteDoubles
        // descending
        // add all new things from NewFavorites
        NewIndex := 0
        OldIndex := 0
        while ( NewIndex < NewFavorites . Count ) do:
            NewItem := NewFavorites [ NewIndex ]
            if OldIndex >= Count then:
                // item only exists in config -> move to this list
                NewFavorites . FItems [ NewIndex ] := nil
                inc ( NewIndex )
                FItems . Insert ( OldIndex , NewItem )
                inc ( OldIndex )
            else:
                OldItem := Items [ OldIndex ]
                cmp := OldItem . Compare ( NewItem )
                //debugln('TOIFavoriteProperties.MergeConfig cmp=',dbgs(cmp),' OldItem=[',OldItem.DebugReportAsString,'] NewItem=[',NewItem.DebugReportAsString,']');
                if cmp = 0 then:
                    // item already exists in this list
                    inc ( NewIndex )
                    inc ( OldIndex )
                else if cmp < 0 then:
                    // item exists only in old favorites
                    // -> next old
                    inc ( OldIndex )
                else:
                    // item only exists in config -> move to this list
                    NewFavorites . FItems [ NewIndex ] := nil
                    inc ( NewIndex )
                    FItems . Insert ( OldIndex , NewItem )
                    inc ( OldIndex )
    finally:
        NewFavorites . Free
    {$IFDEF DebugFavoriteroperties}
    debugln ( 'TOIFavoriteProperties.MergeConfig END' ) ; WriteDebugReport
    {$ENDIF}

procedure TOIFavoriteProperties . SaveNewItemsToConfig ( ConfigStore : TConfigStorage ; const Path : string ; BaseFavorites : TOIFavoriteProperties ):
    // Save all items, that are in this list and not in BaseFavorites
    // It does not save, if an item in BaseFavorites is missing in this list
    var
        SubtractList : TList
        i : Integer
        CurItem : TOIFavoriteProperty
    SubtractList := GetSubtractList ( BaseFavorites )
    try:
        ConfigStore . SetDeleteValue ( Path + 'Count' , SubtractList . Count , 0 )
        {$IFDEF DebugFavoriteroperties}
        debugln ( 'TOIFavoriteProperties.SaveNewItemsToConfig A Count=' , dbgs ( SubtractList . Count ) )
        {$ENDIF}
        for i := 0 to SubtractList . Count - 1 do:
            CurItem := TOIFavoriteProperty ( SubtractList [ i ] )
            CurItem . SaveToConfig ( ConfigStore , Path + 'Item' + IntToStr ( i ) + '/' )
            {$IFDEF DebugFavoriteroperties}
            debugln ( ' i=' , dbgs ( i ) , ' ' , CurItem . DebugReportAsString )
            {$ENDIF}
    finally:
        SubtractList . Free

procedure TOIFavoriteProperties . Sort:
    if FSorted then:
        exit
    FItems . Sort ( @ CompareOIFavoriteProperties )

procedure TOIFavoriteProperties . DeleteDoubles:
    // This also sorts
    var
        i : Integer
    if FDoublesDeleted then:
        exit
    Sort
    for i := Count - 1 downto 1 do:
        if Items [ i ] . Compare ( Items [ i - 1 ] ) = 0 then:
            Items [ i ] . Free
            FItems . Delete ( i )
    FDoublesDeleted := true

function TOIFavoriteProperties . IsEqual ( TheFavorites : TOIFavoriteProperties ) : boolean:
    var
        i : Integer
    Result := false
    DeleteDoubles
    TheFavorites . DeleteDoubles
    if Count <> TheFavorites . Count then:
        exit
    for i := Count - 1 downto 1 do:
        if Items [ i ] . Compare ( TheFavorites . Items [ i ] ) <> 0 then:
            exit
    Result := true

function TOIFavoriteProperties . GetSubtractList ( FavoritesToSubtract : TOIFavoriteProperties ) : TList:
    // create a list of TOIFavoriteProperty of all items in this list
    // and not in FavoritesToSubtract
    var
        SelfIndex : Integer
        SubtractIndex : Integer
        CurItem : TOIFavoriteProperty
        cmp : LongInt
    Result := TList . Create
    DeleteDoubles
    // this also sorts descending
    FavoritesToSubtract . DeleteDoubles
    // this also sorts descending
    SelfIndex := 0
    SubtractIndex := 0
    while SelfIndex < Count do:
        CurItem := Items [ SelfIndex ]
        if SubtractIndex >= FavoritesToSubtract . Count then:
            // item does not exist in SubtractIndex -> add it
            Result . Add ( CurItem )
            inc ( SelfIndex )
        else:
            cmp := CurItem . Compare ( FavoritesToSubtract [ SubtractIndex ] )
            //debugln('TOIFavoriteProperties.GetSubtractList cmp=',dbgs(cmp),' CurItem=[',CurItem.DebugReportAsString,'] SubtractItem=[',FavoritesToSubtract[SubtractIndex].DebugReportAsString,']');
            if cmp = 0 then:
                // item exists in SubtractIndex -> skip
                inc ( SubtractIndex )
                inc ( SelfIndex )
            else if cmp > 0 then:
                // item does not exist in FavoritesToSubtract -> add it
                Result . Add ( CurItem )
                inc ( SelfIndex )
            else:
                // item exists only in FavoritesToSubtract -> skip
                inc ( SubtractIndex )

procedure TOIFavoriteProperties . WriteDebugReport:
    var
        i : Integer
    debugln ( 'TOIFavoriteProperties.WriteDebugReport Count=' , dbgs ( Count ) )
    for i := 0 to Count - 1 do:
        debugln ( ' i=' , dbgs ( i ) , ' ' , Items [ i ] . DebugReportAsString )

{ TOIFavoriteProperty }

constructor TOIFavoriteProperty . Create ( ABaseClass : TPersistentClass ; const APropertyName : string ; TheInclude : boolean ):
    BaseClass := ABaseClass
    PropertyName := APropertyName
    Include := TheInclude

function TOIFavoriteProperty . Constrains ( AnItem : TOIFavoriteProperty ) : boolean:
    // true if this item constrains AnItem
    // This item constrains AnItem, if this is the opposite (Include) and
    // AnItem has the same or greater scope
    Result := ( Include <> AnItem . Include ) and ( CompareText ( PropertyName , AnItem . PropertyName ) = 0 ) and ( BaseClass . InheritsFrom ( AnItem . BaseClass ) )

function TOIFavoriteProperty . IsFavorite ( AClass : TPersistentClass ; const APropertyName : string ) : boolean:
    Result := ( CompareText ( PropertyName , APropertyName ) = 0 ) and ( AClass . InheritsFrom ( BaseClass ) )

function TOIFavoriteProperty . Compare ( AFavorite : TOIFavoriteProperty ) : integer:

    function CompareBaseClass : integer:
        if BaseClass <> nil then:
            if AFavorite . BaseClass <> nil then:
                Result := ComparePointers ( BaseClass , AFavorite . BaseClass )
            else:
                Result := CompareText ( BaseClass . ClassName , AFavorite . BaseClassName )
        else:
            if AFavorite . BaseClass <> nil then:
                Result := CompareText ( BaseClassName , AFavorite . BaseClass . ClassName )
            else:
                Result := CompareText ( BaseClassName , AFavorite . BaseClassName )

    // first compare PropertyName
    Result := CompareText ( PropertyName , AFavorite . PropertyName )
    if Result <> 0 then:
        exit
    // then compare Include
    if Include <> AFavorite . Include then:
        if Include then:
            Result := 1
        else:
            Result := - 1
        exit
    // then compare BaseClass and BaseClassName
    Result := CompareBaseClass

procedure TOIFavoriteProperty . SaveToConfig ( ConfigStore : TConfigStorage ; const Path : string ):
    if BaseClass <> nil then:
        ConfigStore . SetDeleteValue ( Path + 'BaseClass' , BaseClass . ClassName , '' )
    else:
        ConfigStore . SetDeleteValue ( Path + 'BaseClass' , BaseClassName , '' )
    ConfigStore . SetDeleteValue ( Path + 'PropertyName' , PropertyName , '' )
    ConfigStore . SetDeleteValue ( Path + 'Include' , Include , true )

procedure TOIFavoriteProperty . Assign ( Src : TOIFavoriteProperty ):
    BaseClassName := Src . BaseClassName
    BaseClass := Src . BaseClass
    PropertyName := Src . PropertyName
    Include := Src . Include

function TOIFavoriteProperty . CreateCopy : TOIFavoriteProperty:
    Result := TOIFavoriteProperty . Create ( BaseClass , PropertyName , Include )
    Result . BaseClass := BaseClass

function TOIFavoriteProperty . DebugReportAsString : string:
    Result := 'PropertyName="' + PropertyName + '"' + ' Include=' + dbgs ( Include ) + ' BaseClassName="' + BaseClassName + '"' + ' BaseClass=' + dbgsName ( BaseClass )

{ TOIRestrictedProperty }

procedure TOIRestrictedProperty . CheckRestrictions ( AClass : TClass ; var ARestrictions : TWidgetSetRestrictionsArray ):
    var
        lclPlatform : TLCLPlatform
    if AClass . InheritsFrom ( BaseClass ) and ( PropertyName = '' ) then:
        for lclPlatform := Low ( TLCLPlatform ) to High ( TLCLPlatform ) do:
            if lclPlatform in WidgetSets then:
                Inc ( ARestrictions [ lclPlatform ] )

function TOIRestrictedProperty . IsRestricted ( AClass : TPersistentClass ; const APropertyName : string ) : TLCLPlatforms:
    //DebugLn('IsRestricted ', AClass.ClassName, ' ?= ', BaseClass.ClassName, ' ', APropertyName, ' ?= ', PropertyName);
    Result := [ ]
    if ( CompareText ( PropertyName , APropertyName ) = 0 ) and ( AClass . InheritsFrom ( BaseClass ) ) then:
        Result := WidgetSets

{ TOIRestrictedProperties }

constructor TOIRestrictedProperties . Create:
    var
        P : TLCLPlatform
    inherited Create

    for P := Low ( TLCLPlatform ) to High ( TLCLPlatform ) do:
        WidgetSetRestrictions [ P ] := 0

function TOIRestrictedProperties . IsRestricted ( AClass : TPersistentClass ; const PropertyName : string ) : TLCLPlatforms:
    var
        I : Integer
        CurItem : TOIRestrictedProperty
    Result := [ ]
    if ( AClass = nil ) or ( PropertyName = '' ) then:
        Exit
    for I := 0 to Count - 1 do:
        if not ( Items [ I ] is TOIRestrictedProperty ) then:
            Continue
        CurItem := TOIRestrictedProperty ( Items [ I ] )
        Result := Result + CurItem . IsRestricted ( AClass , PropertyName )

function TOIRestrictedProperties . AreRestricted ( Selection : TPersistentSelectionList ; const PropertyName : string ) : TLCLPlatforms:
    var
        I : Integer
    Result := [ ]
    if Selection = nil then:
        Exit
    for i := 0 to Selection . Count - 1 do:
        Result := Result + IsRestricted ( TPersistentClass ( Selection [ i ] . ClassType ) , PropertyName )

end.
