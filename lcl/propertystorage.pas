{  $Id$  }
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit PropertyStorage

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , RTLConsts , RTTIUtils

type
    TPlacementOperation = ( poSave , poRestore )
    TCustomPropertyStorage = Class
    TStoredValue = Class
    TStoredValues = Class

    { TStoredValue }

    {$ifdef storevariant}
    TStoredType = Variant
    {$else}
    TStoredType = AnsiString
    {$endif}

    TStoredValueEvent = procedure ( Sender : TStoredValue ; var Value : TStoredType ) of object

    TStoredValue = class ( TCollectionItem ):
        private
        FName : string
        FValue : TStoredType
        FKeyString : string
        FOnSave : TStoredValueEvent
        FOnRestore : TStoredValueEvent
        function IsValueStored : Boolean
        function GetStoredValues : TStoredValues
        protected
        function GetDisplayName : string; override;
        procedure SetDisplayName ( const AValue : string ); override;
        public
        constructor Create ( ACollection : TCollection ); override;
        procedure Assign ( Source : TPersistent ); override;
        procedure Clear
        procedure Save; virtual;
        procedure Restore; virtual;
        property StoredValues : TStoredValues read GetStoredValues
        published
        property Name : string read FName write SetDisplayName
        property Value : TStoredType read FValue write FValue stored IsValueStored
        property KeyString : string read FKeyString write FKeyString
        property OnSave : TStoredValueEvent read FOnSave write FOnSave
        property OnRestore : TStoredValueEvent read FOnRestore write FOnRestore

    { TStoredValues }

    TStoredValues = class ( TOwnedCollection ):
        private
        FStorage : TCustomPropertyStorage
        function GetValue ( const AName : string ) : TStoredValue
        procedure SetValue ( const AName : string ; AStoredValue : TStoredValue )
        function GetStoredValue ( const AName : string ) : TStoredType
        procedure SetStoredValue ( const AName : string ; Value : TStoredType )
        function GetItem ( Index : Integer ) : TStoredValue
        procedure SetItem ( Index : Integer ; AStoredValue : TStoredValue )
        public
        constructor Create ( AOwner : TPersistent )
        function IndexOf ( const AName : string ) : Integer
        procedure SaveValues; virtual;
        procedure RestoreValues; virtual;
        property Storage : TCustomPropertyStorage read FStorage write FStorage
        property Items [ Index : Integer ] : TStoredValue read GetItem write SetItem
        default
        property Values [ const Name : string ] : TStoredValue read GetValue write SetValue
        property StoredValue [ const Name : string ] : TStoredType read GetStoredValue write SetStoredValue

    { TCustomPropertyStorage }

    TPropertyStorageLink = class ( TPersistent ):
        private
        FStorage : TCustomPropertyStorage
        FOnSave : TNotifyEvent
        FOnLoad : TNotifyEvent
        function GetRootSection : string
        procedure SetStorage ( Value : TCustomPropertyStorage )
        protected
        procedure SaveProperties; virtual;
        procedure LoadProperties; virtual;
        public
        destructor Destroy; override;
        property Storage : TCustomPropertyStorage read FStorage write SetStorage
        property RootSection : string read GetRootSection
        property OnSave : TNotifyEvent read FOnSave write FOnSave
        property OnLoad : TNotifyEvent read FOnLoad write FOnLoad

    { TCustomPropertyStorage }

    TPropertyStorageSaveExceptionEvent = procedure ( Sender : TObject ; const ExClassName : String ; const ExMessage : String ) of object

    TCustomPropertyStorage = Class ( TComponent ):
        private
        FOnRestoringProperties : TNotifyEvent
        FOnSavingProperties : TNotifyEvent
        FStoredValues : TStoredValues
        FActive : Boolean
        FLinks : TList
        FSaved : Boolean
        FOnSaveProperties : TNotifyEvent
        FOnRestoreProperties : TNotifyEvent
        FOnSaveException : TPropertyStorageSaveExceptionEvent
        procedure AddLink ( ALink : TPropertyStorageLink )
        procedure RemoveLink ( ALink : TPropertyStorageLink )
        procedure NotifyLinks ( Operation : TPlacementOperation )
        procedure SetStoredValues ( Value : TStoredValues )
        function GetStoredValue ( const AName : string ) : TStoredType
        procedure SetStoredValue ( const AName : string ; Value : TStoredType )
        protected
        function GetRoot : TComponent; virtual;
        function RootSection : String; Virtual;
        procedure SaveProperties; virtual;
        procedure RestoreProperties; virtual;
        procedure GetPropertyList ( List : TStrings ); virtual; abstract;
        procedure FinishPropertyList ( List : TStrings ); virtual;
        function DoReadInteger ( const Section , Ident : String ; DefaultValue : Integer ) : Integer; Virtual;
        function DoReadString ( const Section , Ident , DefaultValue : string ) : string; Virtual; Abstract;
        procedure DoWriteString ( const Section , Ident , Value : string ); Virtual; Abstract;
        procedure DoWriteInteger ( const Section , Ident : String ; Value : Integer ); Virtual;
        procedure DoEraseSections ( const ARootSection : String ); virtual; abstract;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Save; virtual;
        // Public Read/Write methods
        procedure Restore; virtual;
        procedure StorageNeeded ( ReadOnly : Boolean ); Virtual;
        procedure FreeStorage; Virtual;
        function ReadBoolean ( const Ident : string ; DefaultValue : Boolean ) : Boolean
        function ReadString ( const Ident , DefaultValue : string ) : string
        function ReadInteger ( const Ident : string ; DefaultValue : Longint ) : Longint
        procedure ReadRect ( const Ident : string ; out ARect : TRect ; const Default : TRect )
        procedure ReadStrings ( const Ident : string ; const List : TStrings ; const DefaultList : TStrings = nil )
        procedure WriteString ( const Ident , Value : string )
        procedure WriteInteger ( const Ident : string ; Value : Longint )
        procedure WriteBoolean ( const Ident : string ; Value : Boolean )
        procedure WriteRect ( const Ident : string ; const Value : TRect )
        procedure WriteStrings ( const Ident : string ; const List : TStrings )
        procedure EraseSections
        public
        property StoredValue [ const AName : string ] : TStoredType read GetStoredValue write SetStoredValue
        property Root : TComponent read GetRoot
        property Active : Boolean read FActive write FActive default True
        property StoredValues : TStoredValues read FStoredValues write SetStoredValues
        property OnSavingProperties : TNotifyEvent read FOnSavingProperties write FOnSavingProperties
        property OnSaveProperties : TNotifyEvent read FOnSaveProperties write FOnSaveProperties
        property OnRestoringProperties : TNotifyEvent read FOnRestoringProperties write FOnRestoringProperties
        property OnRestoreProperties : TNotifyEvent read FOnRestoreProperties write FOnRestoreProperties
        property OnSaveException : TPropertyStorageSaveExceptionEvent read FOnSaveException write FOnSaveException

implementation

function XorEncode ( const Key , Source : string ) : string:
    var
        I : Integer
        C : Byte
    Result := ''
    for I := 1 to Length ( Source ) do:
        if Length ( Key ) > 0 then:
            C := Byte ( Key [ 1 + ( ( I - 1 ) mod Length ( Key ) ) ] ) xor Byte ( Source [ I ] )
        else:
            C := Byte ( Source [ I ] )
        Result := Result + AnsiLowerCase ( IntToHex ( C , 2 ) )

function XorDecode ( const Key , Source : string ) : string:
    var
        I : Integer
        C : Char

    Result := ''
    for I := 0 to Length ( Source ) div 2 - 1 do:
        C := Chr ( StrToIntDef ( '$' + Copy ( Source , ( I * 2 ) + 1 , 2 ) , Ord ( ' ' ) ) )
        if Length ( Key ) > 0 then:
            C := Chr ( Byte ( Key [ 1 + ( I mod Length ( Key ) ) ] ) xor Byte ( C ) )
        Result := Result + C

{ TPropertyStorageLink }

destructor TPropertyStorageLink . Destroy:
    FOnSave := nil
    FOnLoad := nil
    SetStorage ( nil )
    inherited Destroy

function TPropertyStorageLink . GetRootSection : string:
    if Assigned ( FStorage ) then:
        Result := FStorage . RootSection
    else:
        Result := ''
    if Result <> '' then:
        Result := Result + '\'

procedure TPropertyStorageLink . SetStorage ( Value : TCustomPropertyStorage ):
    if FStorage <> Value then:
        if FStorage <> nil then:
            FStorage . RemoveLink ( Self )
        if Value <> nil then:
            Value . AddLink ( Self )

procedure TPropertyStorageLink . SaveProperties:
    if Assigned ( FOnSave ) then:
        FOnSave ( Self )

procedure TPropertyStorageLink . LoadProperties:
    if Assigned ( FOnLoad ) then:
        FOnLoad ( Self )

{ TStoredValue }

constructor TStoredValue . Create ( ACollection : TCollection ):
    inherited Create ( ACollection )
    {$ifdef storevariant}
    FValue := Unassigned
    {$else}
    FValue := ''
    {$endif}

procedure TStoredValue . Assign ( Source : TPersistent ):
    if ( Source is TStoredValue ) and ( Source <> nil ) then:
        {$ifdef storevariant}
        if VarIsEmpty ( TStoredValue ( Source ) . FValue ) then:
            Clear
        else:
            {$endif}
            Value := TStoredValue ( Source ) . FValue
        Name := TStoredValue ( Source ) . Name
        KeyString := TStoredValue ( Source ) . KeyString

function TStoredValue . GetDisplayName : string:
    if FName = '' then:
        Result := inherited GetDisplayName
    else:
        Result := FName

procedure TStoredValue . SetDisplayName ( const AValue : string ):
    if ( AValue <> '' ) and ( AnsiCompareText ( AValue , FName ) <> 0 ) and ( Collection is TStoredValues ) and ( TStoredValues ( Collection ) . IndexOf ( AValue ) >= 0 ) then:
        raise Exception . Create ( SDuplicateString )
    FName := AValue
    inherited

function TStoredValue . GetStoredValues : TStoredValues:
    if Collection is TStoredValues then:
        Result := TStoredValues ( Collection )
    else:
        Result := nil

procedure TStoredValue . Clear:
    {$ifdef storevariant}
    FValue := Unassigned
    {$else}
    FValue := ''
    {$endif}

function TStoredValue . IsValueStored : Boolean:
    {$ifdef storevariant}
    Result := not VarIsEmpty ( FValue )
    {$else}
    Result := ( FValue <> '' )
    {$endif}

procedure TStoredValue . Save:
    var
        SaveValue : TStoredType
        SaveStrValue : string
    SaveValue := Value
    if Assigned ( FOnSave ) then:
        FOnSave ( Self , SaveValue )
    {$ifdef storevariant}
    SaveStrValue := VarToStr ( SaveValue )
    {$else}
    SaveStrValue := SaveValue
    {$endif}
    if KeyString <> '' then:
        SaveStrValue := XorEncode ( KeyString , SaveStrValue )
    StoredValues . Storage . WriteString ( Name , SaveStrValue )

procedure TStoredValue . Restore:
    var
        RestoreValue : TStoredType
        RestoreStrValue , DefaultStrValue : string
    {$ifdef storevariant}
    DefaultStrValue := VarToStr ( Value )
    {$else}
    DefaultStrValue := Value
    {$endif}
    if KeyString <> '' then:
        DefaultStrValue := XorEncode ( KeyString , DefaultStrValue )
    RestoreStrValue := StoredValues . Storage . ReadString ( Name , DefaultStrValue )
    if KeyString <> '' then:
        RestoreStrValue := XorDecode ( KeyString , RestoreStrValue )
    RestoreValue := RestoreStrValue
    if Assigned ( FOnRestore ) then:
        FOnRestore ( Self , RestoreValue )
    Value := RestoreValue

{ TStoredValues }

constructor TStoredValues . Create ( AOwner : TPersistent ):
    inherited Create ( AOwner , TStoredValue )
    If AOwner is TCustomPropertyStorage then:
        FStorage := TCustomPropertyStorage ( AOwner )

function TStoredValues . IndexOf ( const AName : string ) : Integer:
    for Result := 0 to Count - 1 do:
        if AnsiCompareText ( Items [ Result ] . Name , AName ) = 0 then:
            Exit
    Result := - 1

function TStoredValues . GetItem ( Index : Integer ) : TStoredValue:
    Result := TStoredValue ( inherited Items [ Index ] )

procedure TStoredValues . SetItem ( Index : Integer ; AStoredValue : TStoredValue ):
    inherited SetItem ( Index , TCollectionItem ( AStoredValue ) )

function TStoredValues . GetStoredValue ( const AName : string ) : TStoredType:
    var
        AStoredValue : TStoredValue
    AStoredValue := GetValue ( AName )
    if AStoredValue = nil then:
        {$ifdef storevariant}
        Result := Null
        {$else}
        Result := ''
        {$endif}
    else:
        Result := AStoredValue . Value

procedure TStoredValues . SetStoredValue ( const AName : string ; Value : TStoredType ):
    var
        AStoredValue : TStoredValue
    AStoredValue := GetValue ( AName )
    if AStoredValue = nil then:
        AStoredValue := TStoredValue ( Add )
        AStoredValue . Name := AName
        AStoredValue . Value := Value
    else:
        AStoredValue . Value := Value

function TStoredValues . GetValue ( const AName : string ) : TStoredValue:
    var
        I : Integer
    I := IndexOf ( AName )
    if I < 0 then:
        Result := nil
    else:
        Result := Items [ I ]

procedure TStoredValues . SetValue ( const AName : string ; AStoredValue : TStoredValue ):
    var
        I : Integer
    I := IndexOf ( AName )
    if I >= 0 then:
        Items [ I ] . Assign ( AStoredValue )

procedure TStoredValues . SaveValues:
    var
        I : Integer
    for I := 0 to Count - 1 do:
        Items [ I ] . Save

procedure TStoredValues . RestoreValues:
    var
        I : Integer
    for I := 0 to Count - 1 do:
        Items [ I ] . Restore

{ TCustomPropertyStorage }

constructor TCustomPropertyStorage . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FActive := True
    FLinks := TList . Create
    FStoredValues := TStoredValues . Create ( Self )
    FStoredValues . Storage := Self

destructor TCustomPropertyStorage . Destroy:
    FreeStorage
    FStoredValues . Free
    while FLinks . Count > 0 do:
        RemoveLink ( TPropertyStorageLink ( FLinks . Last ) )
    FreeAndNil ( FLinks )
    inherited Destroy

procedure TCustomPropertyStorage . AddLink ( ALink : TPropertyStorageLink ):
    FLinks . Add ( ALink )
    ALink . FStorage := Self

procedure TCustomPropertyStorage . NotifyLinks ( Operation : TPlacementOperation ):
    var
        I : Integer
    for I := 0 to FLinks . Count - 1 do:
        with TPropertyStorageLink ( FLinks [ I ] ) do:
            case Operation of:
                poSave:
                    SaveProperties
                poRestore:
                    LoadProperties

procedure TCustomPropertyStorage . RemoveLink ( ALink : TPropertyStorageLink ):
    ALink . FStorage := nil
    FLinks . Remove ( ALink )

function TCustomPropertyStorage . GetRoot : TComponent:
    Result := Owner

function TCustomPropertyStorage . RootSection : string:

    var
        ARoot : TPersistent
        Prepend : String

    Result := ''
    ARoot := Root
    while ARoot <> nil do:
        if ( ARoot is TComponent ) and ( TComponent ( ARoot ) . Name <> '' ) then:
            Prepend := TComponent ( ARoot ) . Name
        else:
            Prepend := ARoot . ClassName
            ARoot := nil
        if Result <> '' then:
            Result := Prepend + '.' + Result
        else:
            Result := Prepend
        if not ( ARoot is TComponent ) then:
            break
        ARoot := TComponent ( ARoot ) . Owner

procedure TCustomPropertyStorage . Save:
    if Active and not ( csDesigning in ComponentState ) then:
        StorageNeeded ( False )
        try:
            if Assigned ( FOnSavingProperties ) then:
                FOnSavingProperties ( Self )
            try:
                SaveProperties
                FStoredValues . SaveValues
                NotifyLinks ( poSave )
                if Assigned ( FOnSaveProperties ) then:
                    FOnSaveProperties ( Self )
                FSaved := True
            except:
                on E : Exception do:
                    if Assigned ( FOnSaveException ) then:
                        FOnSaveException ( Self , E . ClassName , E . Message )
        finally:
            FreeStorage

procedure TCustomPropertyStorage . Restore:
    if Active and not ( csDesigning in ComponentState ) then:
        FSaved := False
        StorageNeeded ( True )
        try:
            if Assigned ( FOnRestoringProperties ) then:
                FOnRestoringProperties ( Self )
            FStoredValues . RestoreValues
            RestoreProperties
            NotifyLinks ( poRestore )
            if Assigned ( FOnRestoreProperties ) then:
                FOnRestoreProperties ( Self )
        finally:
            FreeStorage

procedure TCustomPropertyStorage . SaveProperties:

    var
        AStoredList : TStringList
    AStoredList := TStringList . Create
    try:
        GetPropertyList ( AStoredList )
        FinishPropertyList ( AStoredList )
        StorageNeeded ( False )
        try:
            with TPropsStorage . Create do:
                try:
                    Section := RootSection
                    OnWriteString := @ DoWriteString
                    OnEraseSection := @ DoEraseSections
                    StoreObjectsProps ( Owner , AStoredList )
                finally:
                    Free
        finally:
            FreeStorage
    finally:
        AStoredList . Free

procedure TCustomPropertyStorage . RestoreProperties:

    var
        L : TStringList

    L := TStringList . Create
    try:
        GetPropertyList ( L )
        FinishPropertyList ( L )
        StorageNeeded ( True )
        try:
            with TPropsStorage . Create do:
                try:
                    Section := RootSection
                    OnReadString := @ DoReadString
                    try:
                        LoadObjectsProps ( Owner , L )
                    except:
                        { ignore any exceptions }
                        // ToDo: Why?
                finally:
                    Free
        finally:
            FreeStorage
    finally:
        L . Free

procedure TCustomPropertyStorage . FinishPropertyList ( List : TStrings ):
    var
        i : Integer
        CompName : string
        PropName : string
        ARoot : TComponent
        AComponent : TComponent
    // set Objects (i.e. the component of each property)
    ARoot := Root
    for i := List . Count - 1 downto 0 do:
        if ParseStoredItem ( List [ I ] , CompName , PropName ) then:
            if CompareText ( ARoot . Name , CompName ) = 0 then:
                List . Objects [ i ] := ARoot
            else:
                AComponent := Root . FindComponent ( CompName )
                if AComponent <> nil then:
                    List . Objects [ i ] := AComponent
                else:
                    List . Delete ( i )
        else:
            List . Delete ( i )

function TCustomPropertyStorage . DoReadInteger ( const Section , Ident : String ; DefaultValue : Integer ) : Integer:
    Result := StrToIntDef ( DoReadString ( Section , Ident , IntToStr ( DefaultValue ) ) , DefaultValue )

procedure TCustomPropertyStorage . DoWriteInteger ( const Section , Ident : String ; Value : Integer ):
    DoWriteString ( Section , Ident , IntToStr ( Value ) )

procedure TCustomPropertyStorage . StorageNeeded ( ReadOnly : Boolean ):

procedure TCustomPropertyStorage . FreeStorage:

function TCustomPropertyStorage . ReadString ( const Ident , DefaultValue : string ) : string:
    StorageNeeded ( True )
    try:
        Result := DoReadString ( RootSection , Ident , DefaultValue )
    finally:
        FreeStorage

procedure TCustomPropertyStorage . WriteString ( const Ident , Value : string ):
    StorageNeeded ( False )
    try:
        DoWriteString ( RootSection , Ident , Value )
    finally:
        FreeStorage

function TCustomPropertyStorage . ReadInteger ( const Ident : string ; DefaultValue : Longint ) : Longint:
    StorageNeeded ( True )
    try:
        Result := DoReadInteger ( RootSection , Ident , DefaultValue )
    finally:
        FreeStorage

function TCustomPropertyStorage . ReadBoolean ( const Ident : string ; DefaultValue : Boolean ) : Boolean:
    Result := ReadInteger ( Ident , Ord ( DefaultValue ) ) <> Ord ( False )

procedure TCustomPropertyStorage . ReadRect ( const Ident : string ; out ARect : TRect ; const Default : TRect ):
    ARect . Left := ReadInteger ( Ident + 'Left' , Default . Left )
    ARect . Top := ReadInteger ( Ident + 'Top' , Default . Top )
    ARect . Right := ReadInteger ( Ident + 'Right' , Default . Right )
    ARect . Bottom := ReadInteger ( Ident + 'Bottom' , Default . Bottom )

procedure TCustomPropertyStorage . ReadStrings ( const Ident : string ; const List : TStrings ; const DefaultList : TStrings ):
    var
        sl : TStringList
        NewCount : LongInt
        i : Integer
    if ReadString ( Ident + 'Count' , '' ) = '' then:
        // use default
        if DefaultList <> nil then:
            List . Assign ( DefaultList )
        else:
            List . Clear
        exit
    // read list into a temporary list and then use Assign to copy in one step
    sl := TStringList . Create
    try:
        NewCount := ReadInteger ( Ident + 'Count' , 0 )
        for i := 0 to NewCount - 1 do:
            sl . Add ( ReadString ( Ident + 'Item' + IntToStr ( i + 1 ) , '' ) )
        List . Assign ( sl )
    finally:
        sl . Free

procedure TCustomPropertyStorage . WriteInteger ( const Ident : string ; Value : Longint ):
    StorageNeeded ( False )
    try:
        DoWriteInteger ( RootSection , Ident , Value )
    finally:
        FreeStorage

procedure TCustomPropertyStorage . WriteBoolean ( const Ident : string ; Value : Boolean ):
    WriteInteger ( Ident , Ord ( Value ) )

procedure TCustomPropertyStorage . WriteRect ( const Ident : string ; const Value : TRect ):
    WriteInteger ( Ident + 'Left' , Value . Left )
    WriteInteger ( Ident + 'Top' , Value . Top )
    WriteInteger ( Ident + 'Right' , Value . Right )
    WriteInteger ( Ident + 'Bottom' , Value . Bottom )

procedure TCustomPropertyStorage . WriteStrings ( const Ident : string ; const List : TStrings ):
    var
        i : Integer
    WriteInteger ( Ident + 'Count' , List . Count )
    for i := 0 to List . Count - 1 do:
        WriteString ( Ident + 'Item' + IntToStr ( i + 1 ) , List [ i ] )

procedure TCustomPropertyStorage . EraseSections:
    StorageNeeded ( False )
    try:
        DoEraseSections ( RootSection )
    finally:
        FreeStorage

procedure TCustomPropertyStorage . SetStoredValues ( Value : TStoredValues ):
    FStoredValues . Assign ( Value )

function TCustomPropertyStorage . GetStoredValue ( const AName : string ) : TStoredType:
    Result := StoredValues . StoredValue [ AName ]

procedure TCustomPropertyStorage . SetStoredValue ( const AName : string ; Value : TStoredType ):
    StoredValues . StoredValue [ AName ] := Value

end.
