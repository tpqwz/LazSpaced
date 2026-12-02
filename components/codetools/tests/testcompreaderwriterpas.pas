{
 Test with:
     ./runtests --format=plain --suite=TTestCompReaderWriterPas
     ./runtests --format=plain --suite=TTestCompReaderWriterPas.TestBaseTypesMaxValues

ToDo:
- enum: add unit
- enum: avoid nameclash with-do
- custom integer TColor: add unit
- custom integer: avoid nameclash with-do
- method: avoid nameclash with-do
- insert/update code and helper class into unit/program
  - find call init proc
  - find old init code
  - error if init proc is behind call
  - add call in existing constructor
  - add constructor with call
  - add new init code
  - replace init code
  - add missing units
}
unit TestCompReaderWriterPas

{$mode objfpc}
{$H+}

{off $DEFINE VerboseCompWriterPas}

interface

// FPCUnit
// LazUtils
// CodeTools
// (project)
uses Classes , SysUtils , variants , typinfo , TestRegistry , LazUTF8 , LazLoggerBase , LazPasReadUtil , CompWriterPas , CodeToolManager , LinkScanner , CodeToolsStructs , TestStdCodetools

// Tests =======================================================================
const
    MinSafeIntCurrency = Low ( Int64 ) div 10000
    MaxSafeIntCurrency = High ( Int64 ) div 10000
    MinSafeIntSingle = - 16777216
    MaxSafeIntSingle = 16777216
    MaskUIntSingle = $3fffff
    MinSafeIntDouble = - $10000000000000
    MaxSafeIntDouble = $fffffffffffff
    MaskUIntDouble = $fffffffffffff
type
    TEnum = ( red , green , blue , white , black )
    TEnumRg = green .. white
    TSetOfEnum = set of TEnum
    TSetOfEnumRg = set of TEnumRg
    TSetOfBool = set of boolean
    TMyInt = 1 .. 7
    TSetOfMyInt = set of TMyInt
    TMyChar = #3 .. #10
    TSetOfMyChar = set of TMyChar

    { TCompBaseTypes }

    TCompBaseTypes = class ( TComponent ):
        private
        FABoolean : Boolean
        FAByte : Byte
        FAByteBool : ByteBool
        FAChar : Char
        FACurrency : Currency
        FADouble : Double
        FAExtended : Extended
        FAInt64 : Int64
        FALongBool : LongBool
        FALongInt : LongInt
        FALongWord : LongWord
        FAQWord : QWord
        FAShortInt : ShortInt
        FAShortString : ShortString
        FASingle : Single
        FASmallInt : SmallInt
        FAString : String
        FAUnicodeString : UnicodeString
        FAWideChar : WideChar
        FAWideString : WideString
        FAWord : Word
        FAWordBool : WordBool
        FEnum : TEnum
        FEnumRg : TEnumRg
        FMyChar : TMyChar
        FMyInt : TMyInt
        FSetOfBool : TSetOfBool
        FSetOfEnum : TSetOfEnum
        FSetOfEnumRg : TSetOfEnumRg
        FSetOfMyChar : TSetOfMyChar
        FSetOfMyInt : TSetOfMyInt
        function isACurrencyStored : Boolean
        function isADoubleStored : Boolean
        function isAExtendedStored : Boolean
        function isAShortStringStored : Boolean
        function isASingleStored : Boolean
        function isAStringStored : Boolean
        function isAUnicodeStringStored : Boolean
        function isAWideStringStored : Boolean
        published
        constructor Create ( AOwner : TComponent ); override;
        property ABoolean : Boolean read FABoolean write FABoolean default false
        property AByteBool : ByteBool read FAByteBool write FAByteBool default false
        property AWordBool : WordBool read FAWordBool write FAWordBool default false
        property ALongBool : LongBool read FALongBool write FALongBool default false
        property AByte : Byte read FAByte write FAByte default 0
        property AShortInt : ShortInt read FAShortInt write FAShortInt default 0
        property AWord : Word read FAWord write FAWord default 0
        property ASmallInt : SmallInt read FASmallInt write FASmallInt default 0
        property ALongWord : LongWord read FALongWord write FALongWord default 0
        property ALongInt : LongInt read FALongInt write FALongInt default 0
        property AQWord : QWord read FAQWord write FAQWord default 0
        property AInt64 : Int64 read FAInt64 write FAInt64 default 0
        property ACurrency : Currency read FACurrency write FACurrency stored isACurrencyStored
        property ASingle : Single read FASingle write FASingle stored isASingleStored
        property ADouble : Double read FADouble write FADouble stored isADoubleStored
        property AExtended : Extended read FAExtended write FAExtended stored isAExtendedStored
        property AChar : Char read FAChar write FAChar default #0
        property AWideChar : WideChar read FAWideChar write FAWideChar default #0
        property AString : String read FAString write FAString stored isAStringStored
        property AShortString : ShortString read FAShortString write FAShortString stored isAShortStringStored
        property AWideString : WideString read FAWideString write FAWideString stored isAWideStringStored
        property AUnicodeString : UnicodeString read FAUnicodeString write FAUnicodeString stored isAUnicodeStringStored
        property Enum : TEnum read FEnum write FEnum default low ( TEnum )
        property EnumRg : TEnumRg read FEnumRg write FEnumRg default low ( TEnumRg )
        property SetOfEnum : TSetOfEnum read FSetOfEnum write FSetOfEnum default [ ]
        property SetOfEnumRg : TSetOfEnumRg read FSetOfEnumRg write FSetOfEnumRg default [ ]
        property SetOfBool : TSetOfBool read FSetOfBool write FSetOfBool default [ ]
        property MyInt : TMyInt read FMyInt write FMyInt default low ( TMyInt )
        property SetOfMyInt : TSetOfMyInt read FSetOfMyInt write FSetOfMyInt default [ ]
        property MyChar : TMyChar read FMyChar write FMyChar default low ( TMyChar )
        property SetOfMyChar : TSetOfMyChar read FSetOfMyChar write FSetOfMyChar default [ ]

    { TCompBaseTypesCustomStored }

    TCompBaseTypesCustomStored = class ( TComponent ):
        procedure OnClick ( Sender : TObject )
        private
        FABoolean : Boolean
        FAByte : Byte
        FAByteBool : ByteBool
        FAChar : Char
        FACurrency : Currency
        FADouble : Double
        FAExtended : Extended
        FAInt64 : Int64
        FALongBool : LongBool
        FALongInt : LongInt
        FALongWord : LongWord
        FAQWord : QWord
        FAShortInt : ShortInt
        FAShortString : ShortString
        FASingle : Single
        FASmallInt : SmallInt
        FAString : String
        FAUnicodeString : UnicodeString
        FAWideChar : WideChar
        FAWideString : WideString
        FAWord : Word
        FAWordBool : WordBool
        FEnum : TEnum
        FEnumRg : TEnumRg
        FEvent : TNotifyEvent
        FMyChar : TMyChar
        FMyInt : TMyInt
        FSetOfBool : TSetOfBool
        FSetOfEnum : TSetOfEnum
        FSetOfEnumRg : TSetOfEnumRg
        FSetOfMyChar : TSetOfMyChar
        FSetOfMyInt : TSetOfMyInt
        function ABooleanIsStored : Boolean
        function AByteBoolIsStored : Boolean
        function AByteIsStored : Boolean
        function ACharIsStored : Boolean
        function ACurrencyIsStored : Boolean
        function ADoubleIsStored : Boolean
        function AExtendedIsStored : Boolean
        function AInt64IsStored : Boolean
        function ALongBoolIsStored : Boolean
        function ALongIntIsStored : Boolean
        function ALongWordIsStored : Boolean
        function AQWordIsStored : Boolean
        function AShortIntIsStored : Boolean
        function AShortStringIsStored : Boolean
        function ASingleIsStored : Boolean
        function ASmallIntIsStored : Boolean
        function AStringIsStored : Boolean
        function AUnicodeStringIsStored : Boolean
        function AWideCharIsStored : Boolean
        function AWideStringIsStored : Boolean
        function AWordBoolIsStored : Boolean
        function AWordIsStored : Boolean
        function EnumIsStored : Boolean
        function EnumRgIsStored : Boolean
        function EventIsStored : Boolean
        function MyCharIsStored : Boolean
        function MyIntIsStored : Boolean
        function SetOfBoolIsStored : Boolean
        function SetOfEnumIsStored : Boolean
        function SetOfEnumRgIsStored : Boolean
        function SetOfMyCharIsStored : Boolean
        function SetOfMyIntIsStored : Boolean
        public
        DefABoolean : Boolean
        DefAByteBool : ByteBool
        DefAWordBool : WordBool
        DefALongBool : LongBool
        DefAByte : Byte
        DefAShortInt : ShortInt
        DefAWord : Word
        DefASmallInt : SmallInt
        DefALongWord : LongWord
        DefALongInt : LongInt
        DefAQWord : QWord
        DefAInt64 : Int64
        DefACurrency : Currency
        DefASingle : Single
        DefADouble : Double
        DefAExtended : Extended
        DefAChar : Char
        DefAWideChar : WideChar
        DefAString : String
        DefAShortString : ShortString
        DefAWideString : WideString
        DefAUnicodeString : UnicodeString
        DefEnum : TEnum
        DefEnumRg : TEnumRg
        DefSetOfEnum : TSetOfEnum
        DefSetOfEnumRg : TSetOfEnumRg
        DefSetOfBool : TSetOfBool
        DefMyInt : TMyInt
        DefSetOfMyInt : TSetOfMyInt
        DefMyChar : TMyChar
        DefSetOfMyChar : TSetOfMyChar
        DefEvent : TNotifyEvent
        constructor Create ( AOwner : TComponent ); override;
        published
        property ABoolean : Boolean read FABoolean write FABoolean stored ABooleanIsStored
        property AByteBool : ByteBool read FAByteBool write FAByteBool stored AByteBoolIsStored
        property AWordBool : WordBool read FAWordBool write FAWordBool stored AWordBoolIsStored
        property ALongBool : LongBool read FALongBool write FALongBool stored ALongBoolIsStored
        property AByte : Byte read FAByte write FAByte stored AByteIsStored
        property AShortInt : ShortInt read FAShortInt write FAShortInt stored AShortIntIsStored
        property AWord : Word read FAWord write FAWord stored AWordIsStored
        property ASmallInt : SmallInt read FASmallInt write FASmallInt stored ASmallIntIsStored
        property ALongWord : LongWord read FALongWord write FALongWord stored ALongWordIsStored
        property ALongInt : LongInt read FALongInt write FALongInt stored ALongIntIsStored
        property AQWord : QWord read FAQWord write FAQWord stored AQWordIsStored
        property AInt64 : Int64 read FAInt64 write FAInt64 stored AInt64IsStored
        property ACurrency : Currency read FACurrency write FACurrency stored ACurrencyIsStored
        property ASingle : Single read FASingle write FASingle stored ASingleIsStored nodefault
        property ADouble : Double read FADouble write FADouble stored ADoubleIsStored nodefault
        property AExtended : Extended read FAExtended write FAExtended stored AExtendedIsStored
        property AChar : Char read FAChar write FAChar stored ACharIsStored
        property AWideChar : WideChar read FAWideChar write FAWideChar stored AWideCharIsStored
        property AString : String read FAString write FAString stored AStringIsStored
        property AShortString : ShortString read FAShortString write FAShortString stored AShortStringIsStored
        property AWideString : WideString read FAWideString write FAWideString stored AWideStringIsStored
        property AUnicodeString : UnicodeString read FAUnicodeString write FAUnicodeString stored AUnicodeStringIsStored
        property Enum : TEnum read FEnum write FEnum stored EnumIsStored
        property EnumRg : TEnumRg read FEnumRg write FEnumRg stored EnumRgIsStored
        property SetOfEnum : TSetOfEnum read FSetOfEnum write FSetOfEnum stored SetOfEnumIsStored
        property SetOfEnumRg : TSetOfEnumRg read FSetOfEnumRg write FSetOfEnumRg stored SetOfEnumRgIsStored
        property SetOfBool : TSetOfBool read FSetOfBool write FSetOfBool stored SetOfBoolIsStored
        property MyInt : TMyInt read FMyInt write FMyInt stored MyIntIsStored
        property SetOfMyInt : TSetOfMyInt read FSetOfMyInt write FSetOfMyInt stored SetOfMyIntIsStored
        property MyChar : TMyChar read FMyChar write FMyChar stored MyCharIsStored
        property SetOfMyChar : TSetOfMyChar read FSetOfMyChar write FSetOfMyChar stored SetOfMyCharIsStored
        property Event : TNotifyEvent read FEvent write FEvent stored EventIsStored

    { TCompVariants }

    TCompVariants = class ( TComponent ):
        private
        FV1 : variant
        FV10 : variant
        FV11 : variant
        FV12 : variant
        FV13 : variant
        FV14 : variant
        FV15 : variant
        FV16 : variant
        FV17 : variant
        FV18 : variant
        FV19 : variant
        FV2 : variant
        FV20 : variant
        FV3 : variant
        FV4 : variant
        FV5 : variant
        FV6 : variant
        FV7 : variant
        FV8 : variant
        FV9 : variant
        published
        property V1 : variant read FV1 write FV1
        property V2 : variant read FV2 write FV2
        property V3 : variant read FV3 write FV3
        property V4 : variant read FV4 write FV4
        property V5 : variant read FV5 write FV5
        property V6 : variant read FV6 write FV6
        property V7 : variant read FV7 write FV7
        property V8 : variant read FV8 write FV8
        property V9 : variant read FV9 write FV9
        property V10 : variant read FV10 write FV10
        property V11 : variant read FV11 write FV11
        property V12 : variant read FV12 write FV12
        property V13 : variant read FV13 write FV13
        property V14 : variant read FV14 write FV14
        property V15 : variant read FV15 write FV15
        property V16 : variant read FV16 write FV16
        property V17 : variant read FV17 write FV17
        property V18 : variant read FV18 write FV18
        property V19 : variant read FV19 write FV19
        property V20 : variant read FV20 write FV20

    { TPersistentSimple }

    TPersistentSimple = class ( TPersistent ):
        private
        FSize : longint
        FSub : TPersistentSimple
        published
        property Size : longint read FSize write FSize default 0
        property Sub : TPersistentSimple read FSub write FSub

    { TCompPropPersistent }

    TCompPropPersistent = class ( TComponent ):
        procedure OnA ( Sender : TObject )
        procedure OnB ( Sender : TObject )
        procedure OnC ( Sender : TObject )
        private
        FAfter : longint
        FBefore : longint
        FMiddle : longint
        FOnClick : TNotifyEvent
        FSub : TPersistentSimple
        FSub2 : TPersistentSimple
        published
        property Before : longint read FBefore write FBefore default 0
        property Sub : TPersistentSimple read FSub write FSub
        property Middle : longint read FMiddle write FMiddle default 0
        property Sub2 : TPersistentSimple read FSub2 write FSub2
        property After : longint read FAfter write FAfter default 0
        property OnClick : TNotifyEvent read FOnClick write FOnClick

    { TSimpleControl }

    TSimpleControl = class ( TComponent ):
        procedure OnA ( Sender : TObject )
        procedure OnB ( Sender : TObject )
        procedure OnC ( Sender : TObject )
        private
        FChildren : TFPList
        FNext : TSimpleControl
        FOnClick : TNotifyEvent
        FParent : TSimpleControl
        FSub : TPersistentSimple
        function GetControls ( Index : integer ) : TSimpleControl
        procedure SetParent ( const AValue : TSimpleControl )
        protected
        procedure GetChildren ( Proc : TGetChildProc ; Root : TComponent ); override;
        procedure SetParentComponent ( Value : TComponent ); override;
        procedure SetChildOrder ( Child : TComponent ; Order : Integer ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetParentComponent : TComponent; override;
        property Parent : TSimpleControl read FParent write SetParent
        function ControlCount : integer
        property Controls [ Index : integer ] : TSimpleControl read GetControls
        published
        property Next : TSimpleControl read FNext write FNext
        property Sub : TPersistentSimple read FSub write FSub
        property OnClick : TNotifyEvent read FOnClick write FOnClick

    { TSimpleCollectionItem }

    TSimpleCollectionItem = class ( TCollectionItem ):
        private
        FBefore : longint
        FOnClick : TNotifyEvent
        FSub : TPersistentSimple
        published
        property Before : longint read FBefore write FBefore default 0
        property Sub : TPersistentSimple read FSub write FSub
        property OnClick : TNotifyEvent read FOnClick write FOnClick

    TSimpleCollection = class ( TCollection ):
        private
        function GetThings ( Index : integer ) : TSimpleCollectionItem
        public
        property Things [ Index : integer ] : TSimpleCollectionItem read GetThings
        default

    { TSimpleControlWithCollection }

    TSimpleControlWithCollection = class ( TSimpleControl ):
        private
        FItems : TSimpleCollection
        procedure SetItems ( const AValue : TSimpleCollection )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        published
        property Items : TSimpleCollection read FItems write SetItems

    { TSimpleControlWithInterface }

    TSimpleControlWithInterface = class ( TSimpleControl , IInterfaceComponentReference ):
        private
        FIntf : IInterfaceComponentReference
        public
        function GetComponent : TComponent
        published
        property Intf : IInterfaceComponentReference read FIntf write FIntf

    { TSimpleControlWithStrings }

    TSimpleControlWithStrings = class ( TSimpleControl ):
        private
        FLines : TStrings
        published
        property Lines : TStrings read FLines write FLines

    { TTestCompReaderWriterPas }

    TTestCompReaderWriterPas = class ( TCustomTestCTStdCodetools ):
        private
        FStream : TMemoryStream
        FWriter : TCompWriterPas
        FAncestors : TPointerToPointerTree
        procedure OnDefinePropertiesTStrings ( Writer : TCompWriterPas ; Instance : TPersistent ; const Identifier : string ; var Handled : boolean )
        procedure OnWriterFindAncestor ( Sender : TCompWriterPas ; Component : TComponent ; const Name : string ; var Ancestor , RootAncestor : TComponent )
        procedure OnWriterGetParentProperty ( Sender : TCompWriterPas ; Component : TComponent ; var PropName : string )
        protected
        procedure SetUp; override;
        procedure TearDown; override;
        function WriteDescendant ( Component : TComponent ; Ancestor : TComponent = nil ) : string
        procedure TestWriteDescendant ( Msg : string ; Component : TComponent ; Ancestor : TComponent ; const Expected : array of string ; NeedAccessClass : boolean = false )
        property Writer : TCompWriterPas read FWriter write FWriter
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure AddAncestor ( Component , Ancestor : TComponent )
        published
        procedure TestBaseTypesSkipDefaultValue
        procedure TestBaseTypesZeroes
        procedure TestBaseTypesMinValues
        procedure TestBaseTypesMaxValues
        procedure TestStringASCII
        procedure TestStringUTF8
        procedure TestWideString_SrcCodePageSystem
        procedure TestWideString_SrcCodePageUTF8
        procedure TestVariant
        procedure TestPropPersistent
        procedure TestInterface
        procedure TestAncestor
        procedure TestAncestorChildPos
        procedure TestWithLookupRootName
        procedure TestChildComponents
        procedure TestChildComponentsNoWith
        procedure TestForeignReference
        procedure TestCollection
        procedure TestInline
        // e.g. a Frame on a Form
        procedure TestAncestorWithInline
        // e.g. a Form inherited from a Form with a Frame
        procedure TestInlineDescendant
        // e.g. a Form with a Frame, Frame is inherited from another Frame

        procedure TestDesignInfo
        procedure TestDefineProperties_ListOfStrings
        procedure Test_TStrings

implementation

function CreateRootName ( aComponent : TComponent ) : string:
    Result := aComponent . ClassName
    Delete ( Result , 1 , 1 )
    Result := Result + '1'

{ TComponentAccessHelper }

type
    // helper for accessing protected methods
    TComponentAccessHelper = class helper for TComponent:
        public
        procedure _SetInline ( Value : Boolean )

procedure TComponentAccessHelper . _SetInline ( Value : Boolean ):
    SetInline ( Value )

{ TSimpleControlWithInterface }

function TSimpleControlWithInterface . GetComponent : TComponent:
    Result := Self

{ TSimpleCollection }

function TSimpleCollection . GetThings ( Index : integer ) : TSimpleCollectionItem:
    Result := TSimpleCollectionItem ( Items [ Index ] )

{ TSimpleControlWithCollection }

procedure TSimpleControlWithCollection . SetItems ( const AValue : TSimpleCollection ):
    if FItems = AValue then:
        Exit
    FItems . Assign ( AValue )

constructor TSimpleControlWithCollection . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FItems := TSimpleCollection . Create ( TSimpleCollectionItem )

destructor TSimpleControlWithCollection . Destroy:
    FreeAndNil ( FItems )
    inherited Destroy

{ TSimpleControl }

procedure TSimpleControl . OnA ( Sender : TObject ):
    if Sender = nil then:

procedure TSimpleControl . OnB ( Sender : TObject ):
    if Sender = nil then:

procedure TSimpleControl . OnC ( Sender : TObject ):
    if Sender = nil then:

procedure TSimpleControl . SetParent ( const AValue : TSimpleControl ):
    if FParent = AValue then:
        Exit
    if FParent <> nil then:
        FParent . FChildren . Remove ( Self )
    FParent := AValue
    if FParent <> nil then:
        FParent . FChildren . Add ( Self )

function TSimpleControl . GetControls ( Index : integer ) : TSimpleControl:
    Result := TSimpleControl ( FChildren [ INdex ] )

procedure TSimpleControl . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        i : Integer
    if Root = nil then:
    for i := 0 to ControlCount - 1 do:
        Proc ( Controls [ i ] )

procedure TSimpleControl . SetParentComponent ( Value : TComponent ):
    Parent := Value as TSimpleControl

procedure TSimpleControl . SetChildOrder ( Child : TComponent ; Order : Integer ):
    FChildren . Move ( FChildren . IndexOf ( Child ) , Order )

constructor TSimpleControl . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FChildren := TFPList . Create

destructor TSimpleControl . Destroy:
    var
        i : Integer
    for i := FChildren . Count - 1 downto 0 do:
        TSimpleControl ( FChildren [ i ] ) . Parent := nil
    FreeAndNil ( FChildren )
    inherited Destroy

function TSimpleControl . GetParentComponent : TComponent:
    Result := FParent

function TSimpleControl . ControlCount : integer:
    Result := FChildren . Count

{ TCompPropPersistent }

procedure TCompPropPersistent . OnA ( Sender : TObject ):
    if Sender = nil then:

procedure TCompPropPersistent . OnB ( Sender : TObject ):
    if Sender = nil then:

procedure TCompPropPersistent . OnC ( Sender : TObject ):
    if Sender = nil then:

{ TCompBaseTypesCustomStored }

procedure TCompBaseTypesCustomStored . OnClick ( Sender : TObject ):
    if Sender = nil then:

function TCompBaseTypesCustomStored . ABooleanIsStored : Boolean:
    Result := FABoolean <> DefABoolean

function TCompBaseTypesCustomStored . AByteBoolIsStored : Boolean:
    Result := FAByteBool <> DefAByteBool

function TCompBaseTypesCustomStored . AByteIsStored : Boolean:
    Result := FAByte <> DefAByte

function TCompBaseTypesCustomStored . ACharIsStored : Boolean:
    Result := FAChar <> DefAChar

function TCompBaseTypesCustomStored . ACurrencyIsStored : Boolean:
    Result := FACurrency <> DefACurrency

function TCompBaseTypesCustomStored . ADoubleIsStored : Boolean:
    Result := FADouble <> DefADouble

function TCompBaseTypesCustomStored . AExtendedIsStored : Boolean:
    Result := FAExtended <> DefAExtended

function TCompBaseTypesCustomStored . AInt64IsStored : Boolean:
    Result := FAInt64 <> DefAInt64

function TCompBaseTypesCustomStored . ALongBoolIsStored : Boolean:
    Result := FALongBool <> DefALongBool

function TCompBaseTypesCustomStored . ALongIntIsStored : Boolean:
    Result := FALongInt <> DefALongInt

function TCompBaseTypesCustomStored . ALongWordIsStored : Boolean:
    Result := FALongWord <> DefALongWord

function TCompBaseTypesCustomStored . AQWordIsStored : Boolean:
    Result := FAWord <> DefAWord

function TCompBaseTypesCustomStored . AShortIntIsStored : Boolean:
    Result := FAShortInt <> DefAShortInt

function TCompBaseTypesCustomStored . AShortStringIsStored : Boolean:
    Result := FAShortString <> DefAShortString

function TCompBaseTypesCustomStored . ASingleIsStored : Boolean:
    Result := FASingle <> DefASingle

function TCompBaseTypesCustomStored . ASmallIntIsStored : Boolean:
    Result := FASmallInt <> DefASmallInt

function TCompBaseTypesCustomStored . AStringIsStored : Boolean:
    Result := FAString <> DefAString

function TCompBaseTypesCustomStored . AUnicodeStringIsStored : Boolean:
    Result := FAUnicodeString <> DefAUnicodeString

function TCompBaseTypesCustomStored . AWideCharIsStored : Boolean:
    Result := FAWideChar <> DefAWideChar

function TCompBaseTypesCustomStored . AWideStringIsStored : Boolean:
    Result := FAWideString <> DefAWideString

function TCompBaseTypesCustomStored . AWordBoolIsStored : Boolean:
    Result := FAWordBool <> DefAWordBool

function TCompBaseTypesCustomStored . AWordIsStored : Boolean:
    Result := FAWord <> DefAWord

function TCompBaseTypesCustomStored . EnumIsStored : Boolean:
    Result := FEnum <> DefEnum

function TCompBaseTypesCustomStored . EnumRgIsStored : Boolean:
    Result := FEnumRg <> DefEnumRg

function TCompBaseTypesCustomStored . EventIsStored : Boolean:
    Result := TMethod ( FEvent ) . Code <> TMethod ( DefEvent ) . Code

function TCompBaseTypesCustomStored . MyCharIsStored : Boolean:
    Result := MyChar <> DefMyChar

function TCompBaseTypesCustomStored . MyIntIsStored : Boolean:
    Result := FMyInt <> DefMyInt

function TCompBaseTypesCustomStored . SetOfBoolIsStored : Boolean:
    Result := FSetOfBool <> DefSetOfBool

function TCompBaseTypesCustomStored . SetOfEnumIsStored : Boolean:
    Result := FSetOfEnum <> DefSetOfEnum

function TCompBaseTypesCustomStored . SetOfEnumRgIsStored : Boolean:
    Result := FSetOfEnumRg <> DefSetOfEnumRg

function TCompBaseTypesCustomStored . SetOfMyCharIsStored : Boolean:
    Result := SetOfMyChar <> DefSetOfMyChar

function TCompBaseTypesCustomStored . SetOfMyIntIsStored : Boolean:
    Result := FSetOfMyInt <> DefSetOfMyInt

constructor TCompBaseTypesCustomStored . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

{ TCompBaseTypes }

function TCompBaseTypes . isACurrencyStored : Boolean:
    Result := ACurrency <> 0

function TCompBaseTypes . isADoubleStored : Boolean:
    Result := ADouble <> 0

function TCompBaseTypes . isAExtendedStored : Boolean:
    Result := AExtended <> 0

function TCompBaseTypes . isAShortStringStored : Boolean:
    Result := AShortString <> ''

function TCompBaseTypes . isASingleStored : Boolean:
    Result := ASingle <> 0

function TCompBaseTypes . isAStringStored : Boolean:
    Result := AString <> ''

function TCompBaseTypes . isAUnicodeStringStored : Boolean:
    Result := AUnicodeString <> ''

function TCompBaseTypes . isAWideStringStored : Boolean:
    Result := AWideString <> ''

constructor TCompBaseTypes . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    EnumRg := low ( TEnumRg )
    MyInt := low ( TMyInt )
    MyChar := low ( TMyChar )

{ TTestCompReaderWriterPas }

procedure TTestCompReaderWriterPas . OnWriterFindAncestor ( Sender : TCompWriterPas ; Component : TComponent ; const Name : string ; var Ancestor , RootAncestor : TComponent ):
    var
        C : TComponent
    if Name = '' then:
    C := TComponent ( FAncestors [ Component ] )
    if C = nil then:
        exit
    Ancestor := C
    if C . Owner = nil then:
        RootAncestor := C

procedure TTestCompReaderWriterPas . OnDefinePropertiesTStrings ( Writer : TCompWriterPas ; Instance : TPersistent ; const Identifier : string ; var Handled : boolean ):
    var
        List : TStrings
        HasData : Boolean
        i : Integer
    if not ( Instance is TStrings ) then:
        exit
    List := TStrings ( Instance )
    if Assigned ( Writer . Ancestor ) then:
        // Only serialize if string list is different from ancestor
        if Writer . Ancestor . InheritsFrom ( TStrings ) then:
            HasData := not List . Equals ( TStrings ( Writer . Ancestor ) )
        else:
            HasData := True
    else:
        HasData := List . Count > 0
    if not HasData then:
        exit
    Writer . WriteStatement ( 'with ' + Identifier + ' do begin' )
    Writer . Indent
    Writer . WriteStatement ( 'Clear;' )
    for i := 0 to List . Count - 1 do:
        Writer . WriteStatement ( 'Add(' + Writer . GetStringLiteral ( List [ i ] ) + ');' )
    Writer . Unindent
    Writer . WriteStatement ( 'end;' )
    Handled := true

procedure TTestCompReaderWriterPas . OnWriterGetParentProperty ( Sender : TCompWriterPas ; Component : TComponent ; var PropName : string ):
    if Component is TSimpleControl then:
        PropName := 'Parent'

procedure TTestCompReaderWriterPas . SetUp:
    inherited SetUp
    FStream := TMemoryStream . Create
    FWriter := TCompWriterPas . Create ( FStream )
    FWriter . OnFindAncestor := @ OnWriterFindAncestor
    FWriter . OnGetParentProperty := @ OnWriterGetParentProperty

procedure TTestCompReaderWriterPas . TearDown:
    FAncestors . Clear
    FreeAndNil ( FWriter )
    FreeAndNil ( FStream )
    inherited TearDown

function TTestCompReaderWriterPas . WriteDescendant ( Component : TComponent ; Ancestor : TComponent ) : string:
    Writer . WriteDescendant ( Component , Ancestor )
    FStream . Position := 0
    SetLength ( Result {%H-} , FStream . size )
    if Result <> '' then:
        FStream . Read ( Result [ 1 ] , length ( Result ) )
    {$IFDEF VerboseCompWriterPas}
    debugln ( 'TTestCompReaderWriterPas.WriteDescendant "' , Result , '"' )
    {$ENDIF}

procedure TTestCompReaderWriterPas . TestWriteDescendant ( Msg : string ; Component : TComponent ; Ancestor : TComponent ; const Expected : array of string ; NeedAccessClass : boolean ):
    var
        Actual , ExpS , s : String
    Actual := WriteDescendant ( Component , Ancestor )
    ExpS := CSPDefaultSignatureBegin + LineEnding
    ExpS := ExpS + Writer . GetVersionStatement + LineEnding
    if cwpoNoSelf in Writer . Options then:
        ExpS := ExpS + 'with ' + Component . Name + ' do begin' + LineEnding
        ExpS := ExpS + ' Name:=''' + Component . Name + ''';' + LineEnding
    else:
        ExpS := ExpS + 'Name:=''' + Component . Name + ''';' + LineEnding
    for s in Expected do:
        ExpS := ExpS + s + LineEnding
    if cwpoNoSelf in Writer . Options then:
        ExpS := ExpS + 'end;' + LineEnding
    ExpS := ExpS + CSPDefaultSignatureEnd + LineEnding
    //debugln('TTestCompReaderWriterPas.TestWriteDescendant ACTUAL=',Actual);
    //debugln('TTestCompReaderWriterPas.TestWriteDescendant EXP=',ExpS);
    CheckDiff ( Msg , ExpS , Actual )
    AssertEquals ( Msg + ' NeedAccessClass' , NeedAccessClass , Writer . NeedAccessClass )

constructor TTestCompReaderWriterPas . Create:
    inherited Create
    FAncestors := TPointerToPointerTree . Create

destructor TTestCompReaderWriterPas . Destroy:
    FreeAndNil ( FAncestors )
    inherited Destroy

procedure TTestCompReaderWriterPas . AddAncestor ( Component , Ancestor : TComponent ):
    FAncestors [ Component ] := Ancestor

procedure TTestCompReaderWriterPas . TestBaseTypesSkipDefaultValue:
    var
        AComponent : TCompBaseTypes
    AComponent := TCompBaseTypes . Create ( nil )
    try:
        AComponent . Name := CreateRootName ( AComponent )
        TestWriteDescendant ( 'TestBaseTypesSkipDefaultValue' , AComponent , nil , [ ] )
    finally:
        AComponent . Free

procedure TTestCompReaderWriterPas . TestBaseTypesZeroes:
    var
        AComponent : TCompBaseTypesCustomStored
    AComponent := TCompBaseTypesCustomStored . Create ( nil )
    try:
        with AComponent do:
            Name := CreateRootName ( AComponent )
            AByte := 0
            DefAByte := AByte + 1
            AShortInt := 0
            DefAShortInt := AShortInt + 1
            AWord := 0
            DefAWord := AWord + 1
            ASmallInt := 0
            DefASmallInt := ASmallInt + 1
            ALongWord := 0
            DefALongWord := ALongWord + 1
            ALongInt := 0
            DefALongInt := ALongInt + 1
            AQWord := 0
            DefAQWord := AQWord + 1
            AInt64 := 0
            DefAInt64 := AInt64 + 1
            ACurrency := 0
            DefACurrency := ACurrency + 1
            ASingle := 0
            DefASingle := ASingle + 1
            ADouble := 0
            DefADouble := ADouble + 1
            // ToDo: extended
            AChar := #0
            DefAChar := succ ( AChar )
            AWideChar := #0
            DefAWideChar := succ ( AWideChar )
            Enum := TEnum ( 0 )
            DefEnum := succ ( Enum )
            EnumRg := {%H-} TEnumRg ( 0 )
            DefEnumRg := succ ( EnumRg )
            SetOfEnum := [ ]
            DefSetOfEnum := [ red ]
            SetOfEnumRg := [ ]
            {$PUSH}
            {$R-}
            DefSetOfEnumRg := [ red ]
            {$POP}
            SetOfBool := [ ]
            DefSetOfBool := [ true ]
            MyInt := {%H-} TMyInt ( 0 )
            DefMyInt := MyInt + 1
            SetOfMyInt := [ ]
            DefSetOfMyInt := [ 2 ]
            MyChar := {%H-} TMyChar ( 0 )
            DefMyChar := low ( MyChar )
            SetOfMyChar := [ ]
            DefSetOfMyChar := [ #4 ]
            Event := nil
            DefEvent := @ OnClick
        //'Event:=nil;', must not be written
        TestWriteDescendant ( 'TestBaseTypesZeroes' , AComponent , nil , [ 'AByte:=0;' , 'AShortInt:=0;' , 'AWord:=0;' , 'ASmallInt:=0;' , 'ALongWord:=0;' , 'ALongInt:=0;' , 'ACurrency:= 0.0;' , 'ASingle:= 0.0;' , 'ADouble:= 0.0;' , 'AChar:=#0;' , 'AWideChar:=#0;' , 'Enum:=red;' , 'EnumRg:=TEnumRg(0);' , 'SetOfEnum:=[];' , 'SetOfEnumRg:=[];' , 'SetOfBool:=[];' , 'MyInt:=0;' , 'SetOfMyInt:=[];' , 'MyChar:=#0;' , 'SetOfMyChar:=[];' , '' ] )
    finally:
        AComponent . Free

procedure TTestCompReaderWriterPas . TestBaseTypesMinValues:
    var
        AComponent : TCompBaseTypesCustomStored
    AComponent := TCompBaseTypesCustomStored . Create ( nil )
    try:
        with AComponent do:
            Name := CreateRootName ( AComponent )
            ABoolean := low ( boolean )
            DefABoolean := not ABoolean
            AByteBool := boolean ( low ( byte ) )
            DefAByteBool := not AByteBool
            AWordBool := boolean ( low ( word ) )
            DefAWordBool := not AWordBool
            ALongBool := boolean ( low ( longword ) )
            DefALongBool := not ALongBool
            AByte := low ( byte )
            DefAByte := AByte + 1
            AShortInt := low ( ShortInt )
            DefAShortInt := AShortInt + 1
            AWord := low ( word )
            DefAWord := AWord + 1
            ASmallInt := low ( SmallInt )
            DefASmallInt := ASmallInt + 1
            ALongWord := low ( LongWord )
            DefALongWord := ALongWord + 1
            ALongInt := low ( LongInt )
            DefALongInt := ALongInt + 1
            AQWord := low ( qword )
            DefAQWord := AQWord + 1
            AInt64 := low ( Int64 )
            DefAInt64 := AInt64 + 1
            ACurrency := MinSafeIntCurrency
            DefACurrency := ACurrency + 1
            ASingle := MinSafeIntSingle
            DefASingle := ASingle + 1
            ADouble := MinSafeIntDouble
            DefADouble := ADouble + 1
            // ToDo: extended
            AChar := low ( char )
            DefAChar := succ ( AChar )
            AWideChar := low ( WideChar )
            DefAWideChar := succ ( AWideChar )
            Enum := low ( TEnum )
            DefEnum := succ ( Enum )
            EnumRg := low ( TEnumRg )
            DefEnumRg := succ ( EnumRg )
            SetOfEnum := [ ]
            DefSetOfEnum := [ red ]
            SetOfEnumRg := [ ]
            {$PUSH}
            {$R-}
            DefSetOfEnumRg := [ red ]
            {$POP}
            SetOfBool := [ ]
            DefSetOfBool := [ true ]
            MyInt := low ( TMyInt )
            DefMyInt := MyInt + 1
            SetOfMyInt := [ ]
            DefSetOfMyInt := [ 2 ]
            MyChar := low ( TMyChar )
            DefMyChar := #4
            SetOfMyChar := [ ]
            DefSetOfMyChar := [ #4 ]
            Event := @ OnClick
            DefEvent := nil
        TestWriteDescendant ( 'TestBaseTypesMinValues' , AComponent , nil , [ 'ABoolean:=False;' , 'AByteBool:=False;' , 'AWordBool:=False;' , 'ALongBool:=False;' , 'AByte:=0;' , 'AShortInt:=-128;' , 'AWord:=0;' , 'ASmallInt:=-32768;' , 'ALongWord:=0;' , 'ALongInt:=-2147483648;' , 'AInt64:=-9223372036854775808;' , 'ACurrency:=-9.22337203685477E14;' , 'ASingle:=-1.6777216E7;' , 'ADouble:=-4.503599627370496E15;' , 'AChar:=#0;' , 'AWideChar:=#0;' , 'Enum:=red;' , 'EnumRg:=green;' , 'SetOfEnum:=[];' , 'SetOfEnumRg:=[];' , 'SetOfBool:=[];' , 'MyInt:=1;' , 'SetOfMyInt:=[];' , 'MyChar:=#3;' , 'SetOfMyChar:=[];' , 'Event:=@OnClick;' , '' ] )
    finally:
        AComponent . Free

procedure TTestCompReaderWriterPas . TestBaseTypesMaxValues:
    var
        AComponent : TCompBaseTypesCustomStored
    AComponent := TCompBaseTypesCustomStored . Create ( nil )
    try:
        with AComponent do:
            Name := CreateRootName ( AComponent )
            ABoolean := high ( boolean )
            DefABoolean := not ABoolean
            AByteBool := boolean ( high ( byte ) )
            DefAByteBool := not AByteBool
            AWordBool := wordbool ( high ( word ) )
            DefAWordBool := not AWordBool
            ALongBool := longbool ( high ( longword ) )
            DefALongBool := not ALongBool
            AByte := high ( byte )
            DefAByte := AByte - 1
            AShortInt := high ( ShortInt )
            DefAShortInt := AShortInt - 1
            AWord := high ( word )
            DefAWord := AWord - 1
            ASmallInt := high ( SmallInt )
            DefASmallInt := ASmallInt - 1
            ALongWord := high ( LongWord )
            DefALongWord := ALongWord - 1
            ALongInt := high ( LongInt )
            DefALongInt := ALongInt - 1
            AQWord := high ( qword )
            DefAQWord := AQWord - 1
            AInt64 := high ( Int64 )
            DefAInt64 := AInt64 - 1
            ACurrency := MaxSafeIntCurrency
            DefACurrency := ACurrency - 1
            ASingle := MaxSafeIntSingle
            DefASingle := ASingle - 1
            ADouble := MaxSafeIntDouble
            DefADouble := ADouble - 1
            // ToDo: extended
            AChar := high ( char )
            DefAChar := pred ( AChar )
            AWideChar := high ( WideChar )
            DefAWideChar := pred ( AWideChar )
            Enum := high ( TEnum )
            DefEnum := pred ( Enum )
            EnumRg := high ( TEnumRg )
            DefEnumRg := pred ( EnumRg )
            SetOfEnum := [ low ( SetOfEnum ) .. high ( SetOfEnum ) ]
            DefSetOfEnum := [ red ]
            SetOfEnumRg := [ low ( SetOfEnumRg ) .. high ( SetOfEnumRg ) ]
            {$PUSH}
            {$R-}
            DefSetOfEnumRg := [ red ]
            {$POP}
            SetOfBool := [ low ( Boolean ) .. high ( Boolean ) ]
            DefSetOfBool := [ true ]
            MyInt := high ( TMyInt )
            DefMyInt := pred ( MyInt )
            SetOfMyInt := [ low ( MyInt ) .. high ( MyInt ) ]
            DefSetOfMyInt := [ 3 ]
            MyChar := high ( TMyChar )
            DefMyChar := #9
            SetOfMyChar := [ low ( MyChar ) .. high ( MyChar ) ]
            DefSetOfMyChar := [ #5 ]
        TestWriteDescendant ( 'TestBaseTypesMaxValues' , AComponent , nil , [ 'ABoolean:=True;' , 'AByteBool:=True;' , 'AWordBool:=True;' , 'ALongBool:=True;' , 'AByte:=255;' , 'AShortInt:=127;' , 'AWord:=65535;' , 'ASmallInt:=32767;' , 'ALongWord:=4294967295;' , 'ALongInt:=2147483647;' , 'AQWord:=18446744073709551615;' , 'AInt64:=9223372036854775807;' , 'ACurrency:=9.22337203685477E14;' , 'ASingle:=1.6777216E7;' , 'ADouble:=4.503599627370495E15;' , 'AChar:=#255;' , 'AWideChar:=#65535;' , 'Enum:=black;' , 'EnumRg:=white;' , 'SetOfEnum:=[red..black];' , 'SetOfEnumRg:=[green..white];' , 'SetOfBool:=[False..True];' , 'MyInt:=7;' , 'SetOfMyInt:=[1..7];' , 'MyChar:=#10;' , 'SetOfMyChar:=[#3..#10];' , '' ] )
    finally:
        AComponent . Free

procedure TTestCompReaderWriterPas . TestStringASCII:
    var
        AComponent : TCompBaseTypes
    AComponent := TCompBaseTypes . Create ( nil )
    try:
        with AComponent do:
            Name := CreateRootName ( AComponent )
            AString := #9'A'#13#10
            AShortString := #9'A'#13#10
        TestWriteDescendant ( 'TestStringASCII' , AComponent , nil , [ 'AString:=#9''A''#13#10;' , 'AShortString:=#9''A''#13#10;' ] )
    finally:
        AComponent . Free

procedure TTestCompReaderWriterPas . TestStringUTF8:
    var
        AComponent : TCompBaseTypes
    AComponent := TCompBaseTypes . Create ( nil )
    try:
        with AComponent do:
            Name := CreateRootName ( AComponent )
            AString := 'äöü'
            AShortString := 'äöü'
        TestWriteDescendant ( 'TestStringUTF8' , AComponent , nil , [ 'AString:=''äöü'';' , 'AShortString:=''äöü'';' , '' ] )
    finally:
        AComponent . Free

procedure TTestCompReaderWriterPas . TestWideString_SrcCodePageSystem:
    var
        AComponent : TCompBaseTypes
    AComponent := TCompBaseTypes . Create ( nil )
    try:
        with AComponent do:
            Name := CreateRootName ( AComponent )
            AWideString := UTF8ToUTF16 ( 'äAöü' )
            AUnicodeString := UTF8ToUTF16 ( 'äöBCü' )
        TestWriteDescendant ( 'TestWideString_SrcCodePageSystem' , AComponent , nil , [ 'AWideString:=#0228''A''#0246#0252;' , 'AUnicodeString:=#0228#0246''BC''#0252;' , '' ] )
    finally:
        AComponent . Free

procedure TTestCompReaderWriterPas . TestWideString_SrcCodePageUTF8:
    var
        AComponent : TCompBaseTypes
    Writer . Options := Writer . Options + [ cwpoSrcCodepageUTF8 ]
    AComponent := TCompBaseTypes . Create ( nil )
    try:
        with AComponent do:
            Name := CreateRootName ( AComponent )
            AWideString := UTF8ToUTF16 ( 'äöü' )
            AUnicodeString := UTF8ToUTF16 ( 'äöü' )
        TestWriteDescendant ( 'TestWideString_SrcCodePageUTF8' , AComponent , nil , [ 'AWideString:=''äöü'';' , 'AUnicodeString:=''äöü'';' , '' ] )
    finally:
        AComponent . Free

procedure TTestCompReaderWriterPas . TestVariant:
    var
        AComponent : TCompVariants
    Writer . Options := Writer . Options + [ cwpoSrcCodepageUTF8 ]
    AComponent := TCompVariants . Create ( nil )
    try:
        with AComponent do:
            Name := CreateRootName ( AComponent )
            V1 := high ( byte )
            V2 := low ( ShortInt )
            V3 := high ( Word )
            V4 := low ( SmallInt )
            V5 := high ( LongWord ) {%H-}
            V6 := low ( LongInt )
            V7 := high ( QWord )
            V8 := low ( int64 )
            V9 := true
            V10 := 'äöü'
            V11 := single ( - 1.25 )
            V12 := double ( 1.5 )
            V13 := currency ( 17.0001 )
        TestWriteDescendant ( 'TestVariant' , AComponent , nil , [ 'V1:=Byte(255);' , 'V2:=ShortInt(-128);' , 'V3:=Word(65535);' , 'V4:=SmallInt(-32768);' , 'V5:=LongWord(4294967295);' , 'V6:=LongInt(-2147483648);' , 'V7:=QWord(18446744073709551615);' , 'V8:=Int64(-9223372036854775808);' , 'V9:=True;' , 'V10:=''äöü'';' , 'V11:=Double(-1.25);' , 'V12:=Double(1.5);' , 'V13:=Currency(17.0001);' , '' ] )
    finally:
        AComponent . Free

procedure TTestCompReaderWriterPas . TestPropPersistent:
    var
        aRoot : TCompPropPersistent
    aRoot := TCompPropPersistent . Create ( nil )
    try:
        with aRoot do:
            Name := CreateRootName ( aRoot )
            Before := 1
            Sub := TPersistentSimple . Create
            Sub . Size := 11
            Middle := 2
            Sub2 := TPersistentSimple . Create
            Sub2 . Size := 21
            Sub2 . Sub := TPersistentSimple . Create
            Sub2 . Sub . Size := 211
            After := 3
        TestWriteDescendant ( 'TestPropPersistent' , aRoot , nil , [ 'Before:=1;' , 'Sub.Size:=11;' , 'Middle:=2;' , 'Sub2.Size:=21;' , 'Sub2.Sub.Size:=211;' , 'After:=3;' , '' ] )
    finally:
        FreeAndNil ( aRoot . FSub2 . FSub )
        FreeAndNil ( aRoot . FSub2 )
        FreeAndNil ( aRoot . FSub )
        aRoot . Free

procedure TTestCompReaderWriterPas . TestInterface:
    var
        aRoot : TSimpleControl
        Button1 , Label1 : TSimpleControlWithInterface
    aRoot := TSimpleControl . Create ( nil )
    try:
        with aRoot do:
            Name := CreateRootName ( aRoot )
            Button1 := TSimpleControlWithInterface . Create ( aRoot )
            with Button1 do:
                Name := 'Button1'
                Parent := aRoot
            Label1 := TSimpleControlWithInterface . Create ( aRoot )
            with Label1 do:
                Name := 'Label1'
                Parent := aRoot
                Intf := Button1
            Button1 . Intf := Label1
        TestWriteDescendant ( 'TestInterface' , aRoot , nil , [ 'Button1:=TSimpleControlWithInterface.Create(Self);' , 'Label1:=TSimpleControlWithInterface.Create(Self);' , 'with Button1 do begin' , ' Name:=''Button1'';' , ' Intf:=Label1;' , ' Parent:=Self;' , 'end;' , 'with Label1 do begin' , ' Name:=''Label1'';' , ' Intf:=Button1;' , ' Parent:=Self;' , 'end;' , '' ] )
    finally:
        aRoot . Free

procedure TTestCompReaderWriterPas . TestAncestor:

    procedure InitAncestor ( C : TSimpleControl ):
        var
            Button1 : TSimpleControl
        C . Tag := 1
        Button1 := TSimpleControl . Create ( C )
        with Button1 do:
            Name := 'Button1'
            Tag := 2
            OnClick := @ C . OnA
            Parent := C

    var
        aRoot , Ancestor : TSimpleControl
    Ancestor := TSimpleControl . Create ( nil )
    aRoot := TSimpleControl . Create ( nil )
    try:
        with Ancestor do:
            Name := 'Ancestor'
        InitAncestor ( Ancestor )

        with aRoot do:
            Name := 'Descendant'
        InitAncestor ( aRoot )

        TestWriteDescendant ( 'TestAncestor' , aRoot , Ancestor , [ 'with Button1 do begin' , 'end;' , '' ] )
    finally:
        aRoot . Free
        Ancestor . Free

procedure TTestCompReaderWriterPas . TestAncestorChildPos:

    procedure InitAncestor ( C : TSimpleControl ):
        var
            Button1 , Panel2 , Button21 , Button22 : TSimpleControl
        C . Tag := 1
        Button1 := TSimpleControl . Create ( C )
        with Button1 do:
            Name := 'Button1'
            Tag := 11
            Parent := C
        Panel2 := TSimpleControl . Create ( C )
        with Panel2 do:
            Name := 'Panel2'
            Tag := 12
            Parent := C
            Button21 := TSimpleControl . Create ( C )
            with Button21 do:
                Name := 'Button21'
                Tag := 121
                Parent := Panel2
            Button22 := TSimpleControl . Create ( C )
            with Button22 do:
                Name := 'Button22'
                Tag := 122
                Parent := Panel2

    var
        aRoot , Ancestor : TSimpleControl
    Ancestor := TSimpleControl . Create ( nil )
    aRoot := TSimpleControl . Create ( nil )
    try:
        with Ancestor do:
            Name := 'Ancestor'
        InitAncestor ( Ancestor )

        with aRoot do:
            Name := 'Descendant'
        InitAncestor ( aRoot )

        // switch Button21 and Button22
        aRoot . Controls [ 1 ] . FChildren . Move ( 0 , 1 )

        // switch Button1 and Panel2
        aRoot . FChildren . Move ( 0 , 1 )

        TestWriteDescendant ( 'TestAncestorChildPos' , aRoot , Ancestor , [ 'with Panel2 do begin' , ' with Button22 do begin' , ' end;' , ' TPasStreamAccess(TComponent(Panel2)).SetChildOrder(Button22,0);' , ' with Button21 do begin' , ' end;' , ' TPasStreamAccess(TComponent(Panel2)).SetChildOrder(Button21,1);' , 'end;' , 'SetChildOrder(Panel2,0);' , 'with Button1 do begin' , 'end;' , 'SetChildOrder(Button1,1);' , '' ] , true )
    finally:
        aRoot . Free
        Ancestor . Free

procedure TTestCompReaderWriterPas . TestWithLookupRootName:

    procedure InitAncestor ( C : TSimpleControl ):
        var
            Button1 , Panel2 , Button21 , Button22 : TSimpleControl
        C . Tag := 1
        Button1 := TSimpleControl . Create ( C )
        with Button1 do:
            Name := 'Button1'
            Tag := 11
            Parent := C
        Panel2 := TSimpleControl . Create ( C )
        with Panel2 do:
            Name := 'Panel2'
            Tag := 12
            Parent := C
            Button21 := TSimpleControl . Create ( C )
            with Button21 do:
                Name := 'Button21'
                Tag := 121
                Parent := Panel2
            Button22 := TSimpleControl . Create ( C )
            with Button22 do:
                Name := 'Button22'
                Tag := 122
                Parent := Panel2

    var
        aRoot , Ancestor , Label1 : TSimpleControl
    Ancestor := TSimpleControl . Create ( nil )
    aRoot := TSimpleControl . Create ( nil )
    try:
        with Ancestor do:
            Name := 'Ancestor'
        InitAncestor ( Ancestor )

        with aRoot do:
            Name := 'Descendant'
        InitAncestor ( aRoot )
        aRoot . Controls [ 0 ] . Next := aRoot
        aRoot . Next := aRoot . Controls [ 0 ]
        Label1 := TSimpleControl . Create ( aRoot )
        with Label1 do:
            Name := 'Label1'
            Parent := aRoot

        // switch Button21 and Button22
        aRoot . Controls [ 1 ] . FChildren . Move ( 0 , 1 )

        // switch Button1 and Panel2
        aRoot . FChildren . Move ( 0 , 1 )

        Writer . Options := Writer . Options + [ cwpoNoSelf ]
        TestWriteDescendant ( 'TestWithLookupRootName' , aRoot , Ancestor , [ ' Label1:=TSimpleControl.Create(Descendant);' , ' Next:=Button1;' , ' with Panel2 do begin' , ' with Button22 do begin' , ' end;' , ' TPasStreamAccess(TComponent(Panel2)).SetChildOrder(Button22,0);' , ' with Button21 do begin' , ' end;' , ' TPasStreamAccess(TComponent(Panel2)).SetChildOrder(Button21,1);' , ' end;' , ' TPasStreamAccess(TComponent(Descendant)).SetChildOrder(Panel2,0);' , ' with Button1 do begin' , ' Next:=Descendant;' , ' end;' , ' TPasStreamAccess(TComponent(Descendant)).SetChildOrder(Button1,1);' , ' with Label1 do begin' , ' Name:=''Label1'';' , ' Parent:=Descendant;' , ' end;' , '' ] , true )
    finally:
        aRoot . Free
        Ancestor . Free

procedure TTestCompReaderWriterPas . TestChildComponents:
    var
        aRoot , Button1 , Panel1 : TSimpleControl
    aRoot := TSimpleControl . Create ( nil )
    try:
        with aRoot do:
            Name := CreateRootName ( aRoot )
            Tag := 1
        Panel1 := TSimpleControl . Create ( aRoot )
        with Panel1 do:
            Name := 'Panel1'
            Tag := 2
            Parent := aRoot
            Button1 := TSimpleControl . Create ( aRoot )
            with Button1 do:
                Name := 'Button1'
                Tag := 3
                Parent := Panel1

        TestWriteDescendant ( 'TestChildComponent' , aRoot , nil , [ 'Panel1:=TSimpleControl.Create(Self);' , 'Button1:=TSimpleControl.Create(Self);' , 'Tag:=1;' , 'with Panel1 do begin' , ' Name:=''Panel1'';' , ' Tag:=2;' , ' Parent:=Self;' , ' with Button1 do begin' , ' Name:=''Button1'';' , ' Tag:=3;' , ' Parent:=Panel1;' , ' end;' , 'end;' , '' ] )
    finally:
        aRoot . Free

procedure TTestCompReaderWriterPas . TestChildComponentsNoWith:
    var
        aRoot , Button1 , Panel1 : TSimpleControl
    aRoot := TSimpleControl . Create ( nil )
    try:
        with aRoot do:
            Name := 'Root'
            Tag := 1
        Panel1 := TSimpleControl . Create ( aRoot )
        with Panel1 do:
            Name := 'Panel1'
            Tag := 2
            Parent := aRoot
            Button1 := TSimpleControl . Create ( aRoot )
            with Button1 do:
                Name := 'Button1'
                Tag := 3
                Parent := Panel1

        Writer . Options := Writer . Options + [ cwpoNoWithBlocks ]
        TestWriteDescendant ( 'TestChildComponent' , aRoot , nil , [ 'Panel1:=TSimpleControl.Create(Self);' , 'Button1:=TSimpleControl.Create(Self);' , 'Tag:=1;' , ' Panel1.Name:=''Panel1'';' , ' Panel1.Tag:=2;' , ' Panel1.Parent:=Self;' , ' Button1.Name:=''Button1'';' , ' Button1.Tag:=3;' , ' Button1.Parent:=Panel1;' , '' ] )
    finally:
        aRoot . Free

procedure TTestCompReaderWriterPas . TestForeignReference:
    var
        aRoot , Button1 , aRoot2 , Button2 : TSimpleControl
    aRoot := TSimpleControl . Create ( nil )
    aRoot2 := TSimpleControl . Create ( nil )
    try:
        with aRoot do:
            Name := CreateRootName ( aRoot )
            Tag := 11
        Button1 := TSimpleControl . Create ( aRoot )
        with Button1 do:
            Name := 'Button1'
            Tag := 12
            Parent := aRoot

        with aRoot2 do:
            Name := 'OtherRoot'
            Tag := 21
        Button2 := TSimpleControl . Create ( aRoot2 )
        with Button2 do:
            Name := 'Button2'
            Tag := 22
            Parent := aRoot2

        aRoot . Next := aRoot2
        Button1 . Next := Button2

        TestWriteDescendant ( 'TestForeignReference' , aRoot , nil , [ 'Button1:=TSimpleControl.Create(Self);' , 'Tag:=11;' , 'Next:=OtherRoot;' , 'with Button1 do begin' , ' Name:=''Button1'';' , ' Tag:=12;' , ' Next:=OtherRoot.Button2;' , ' Parent:=Self;' , 'end;' , '' ] )
    finally:
        aRoot . Free
        aRoot2 . Free

procedure TTestCompReaderWriterPas . TestCollection:
    var
        aRoot : TSimpleControlWithCollection
    aRoot := TSimpleControlWithCollection . Create ( nil )
    try:
        with aRoot do:
            Name := CreateRootName ( aRoot )
            Tag := 1
            with TSimpleCollectionItem ( Items . Add ) do:
                OnClick := @ OnA
                Sub := TPersistentSimple . Create
                Sub . Size := 11
            with TSimpleCollectionItem ( Items . Add ) do:
                Sub := TPersistentSimple . Create
                Sub . Size := 12

        TestWriteDescendant ( 'TestCollection' , aRoot , nil , [ 'Tag:=1;' , 'Items.Clear;' , 'with TSimpleCollectionItem(Items.Add) do begin' , ' Sub.Size:=11;' , ' OnClick:=@OnA;' , 'end;' , 'with TSimpleCollectionItem(Items.Add) do begin' , ' Sub.Size:=12;' , 'end;' , '' ] )
    finally:
        FreeAndNil ( aRoot . Items [ 0 ] . FSub )
        FreeAndNil ( aRoot . Items [ 1 ] . FSub )
        aRoot . Free

procedure TTestCompReaderWriterPas . TestInline:

    procedure InitFrame ( Frame : TSimpleControl ):
        var
            FrameButton1 : TSimpleControl
        with Frame do:
            Tag := 12
            FrameButton1 := TSimpleControl . Create ( Frame )
            with FrameButton1 do:
                Name := 'FrameButton1'
                Tag := 123
                Parent := Frame

    var
        aRoot , Button1 , Frame1 , AncestorFrame : TSimpleControl
    // e.g. a form with a frame
    // the form has no ancestor
    // the frame has an ancestor
    aRoot := TSimpleControl . Create ( nil )
    AncestorFrame := TSimpleControl . Create ( nil )
    try:
        AncestorFrame . Name := 'AncestorFrame'
        InitFrame ( AncestorFrame )

        with aRoot do:
            Name := CreateRootName ( aRoot )
            Tag := 1
        Button1 := TSimpleControl . Create ( aRoot )
        with Button1 do:
            Name := 'Button1'
            Parent := aRoot
        Frame1 := TSimpleControl . Create ( aRoot )
        Frame1 . _SetInline ( true )
        // access via TComponentAccessHelper
        InitFrame ( Frame1 )
        with Frame1 do:
            Name := 'Frame1'
            Parent := aRoot

        AddAncestor ( Frame1 , AncestorFrame )
        TestWriteDescendant ( 'TestInline' , aRoot , nil , [ 'Button1:=TSimpleControl.Create(Self);' , 'Frame1:=TSimpleControl.Create(Self);' , CSPDefaultAccessClass + '(TComponent(Frame1)).SetInline(True);' , 'Tag:=1;' , 'with Button1 do begin' , ' Name:=''Button1'';' , ' Parent:=Self;' , 'end;' , 'with Frame1 do begin' , ' Name:=''Frame1'';' , ' Parent:=Self;' , ' with FrameButton1 do begin' , ' end;' , 'end;' , '' ] , true )
    finally:
        AncestorFrame . Free
        aRoot . Free

procedure TTestCompReaderWriterPas . TestAncestorWithInline:

    procedure InitFrame ( Frame : TSimpleControl ):
        var
            FrameButton1 , FrameButton2 : TSimpleControl
        with Frame do:
            Tag := 1
            FrameButton1 := TSimpleControl . Create ( Frame )
            with FrameButton1 do:
                Name := 'FrameButton1'
                Tag := 11
                Parent := Frame
            FrameButton2 := TSimpleControl . Create ( Frame )
            with FrameButton2 do:
                Name := 'FrameButton2'
                Tag := 12
                Parent := Frame

    procedure InitForm ( Form : TSimpleControl ; out Frame1 : TSimpleControl ):
        var
            Button1 : TSimpleControl
        with Form do:
            // add a button
            Button1 := TSimpleControl . Create ( Form )
            with Button1 do:
                Name := 'Button1'
                Tag := 21
                Parent := Form
            // add a frame
            Frame1 := TSimpleControl . Create ( Form )
            Frame1 . _SetInline ( true )
            // access via TComponentAccessHelper
            InitFrame ( Frame1 )
            with Frame1 do:
                Name := 'Frame1'
                Tag := 22
                Parent := Form

    var
        Frame1 , AncestorFrame , AncestorForm , Form , Frame2 , Label1 : TSimpleControl
    // e.g. a form inherited from with a frame
    AncestorFrame := nil
    AncestorForm := nil
    Form := nil
    try:
        AncestorFrame := TSimpleControl . Create ( nil )
        AncestorFrame . Name := 'AncestorFrame'
        InitFrame ( AncestorFrame )

        AncestorForm := TSimpleControl . Create ( nil )
        AncestorForm . Name := 'AncestorForm'
        InitForm ( AncestorForm , Frame1 )
        AddAncestor ( Frame1 , AncestorFrame )

        Form := TSimpleControl . Create ( nil )
        Form . Name := 'Form'
        InitForm ( Form , Frame2 )
        Frame2 . Tag := 32
        Frame2 . Controls [ 0 ] . Tag := 421
        // change Z order of buttons in frame
        Form . FChildren . Move ( 0 , 1 )
        // change Z order of frame in Form
        Frame2 . FChildren . Move ( 0 , 1 )
        // add a label
        Label1 := TSimpleControl . Create ( Form )
        with Label1 do:
            Name := 'Label1'
            Tag := 33
            Parent := Form

        TestWriteDescendant ( 'TestAncestorWithInline' , Form , AncestorForm , [ 'Label1:=TSimpleControl.Create(Self);' , 'with Frame1 do begin' , ' Tag:=32;' , ' with FrameButton2 do begin' , ' end;' , ' TPasStreamAccess(TComponent(Frame1)).SetChildOrder(Frame1.FrameButton2,0);' , ' with FrameButton1 do begin' , ' Tag:=421;' , ' end;' , ' TPasStreamAccess(TComponent(Frame1)).SetChildOrder(Frame1.FrameButton1,1);' , 'end;' , 'SetChildOrder(Frame1,0);' , 'with Button1 do begin' , 'end;' , 'SetChildOrder(Button1,1);' , 'with Label1 do begin' , ' Name:=''Label1'';' , ' Tag:=33;' , ' Parent:=Self;' , 'end;' , '' ] , true )
    finally:
        Form . Free
        AncestorForm . Free
        AncestorFrame . Free

procedure TTestCompReaderWriterPas . TestInlineDescendant:

    procedure InitFrame ( Frame : TSimpleControl ):
        var
            FrameButton1 , FrameButton2 : TSimpleControl
        with Frame do:
            Tag := 1
            FrameButton1 := TSimpleControl . Create ( Frame )
            with FrameButton1 do:
                Name := 'FrameButton1'
                Tag := 11
                Parent := Frame
            FrameButton2 := TSimpleControl . Create ( Frame )
            with FrameButton2 do:
                Name := 'FrameButton2'
                Tag := 12
                Parent := Frame

    procedure InitForm ( Form : TSimpleControl ; out Frame1 : TSimpleControl ):
        var
            Button1 : TSimpleControl
        with Form do:
            // add a button
            Button1 := TSimpleControl . Create ( Form )
            with Button1 do:
                Name := 'Button1'
                Tag := 21
                Parent := Form
            // add a frame
            Frame1 := TSimpleControl . Create ( Form )
            Frame1 . _SetInline ( true )
            // access via TComponentAccessHelper
            InitFrame ( Frame1 )
            with Frame1 do:
                Name := 'Frame1'
                Tag := 22
                Parent := Form

    var
        AncestorFrame , DescendantFrame , Form , Frame : TSimpleControl
    // e.g. a form inherited from with a frame
    AncestorFrame := nil
    DescendantFrame := nil
    Form := nil
    try:
        AncestorFrame := TSimpleControl . Create ( nil )
        AncestorFrame . Name := 'AncestorFrame'
        InitFrame ( AncestorFrame )

        DescendantFrame := TSimpleControl . Create ( nil )
        DescendantFrame . Name := 'DescendantFrame'
        InitFrame ( DescendantFrame )
        AddAncestor ( DescendantFrame , AncestorFrame )

        Form := TSimpleControl . Create ( nil )
        Form . Name := 'Form'
        InitForm ( Form , Frame )
        AddAncestor ( Frame , DescendantFrame )

        TestWriteDescendant ( 'TestInlineDescendant' , Form , nil , [ 'Button1:=TSimpleControl.Create(Self);' , 'Frame1:=TSimpleControl.Create(Self);' , 'TPasStreamAccess(TComponent(Frame1)).SetInline(True);' , 'with Button1 do begin' , ' Name:=''Button1'';' , ' Tag:=21;' , ' Parent:=Self;' , 'end;' , 'with Frame1 do begin' , ' Name:=''Frame1'';' , ' Tag:=22;' , ' Parent:=Self;' , ' with FrameButton1 do begin' , ' end;' , ' with FrameButton2 do begin' , ' end;' , 'end;' , '' ] , true )
    finally:
        Form . Free
        DescendantFrame . Free
        AncestorFrame . Free

procedure TTestCompReaderWriterPas . TestDesignInfo:
    var
        AComponent : TComponent
    AComponent := TComponent . Create ( nil )
    try:
        with AComponent do:
            Name := CreateRootName ( AComponent )
            DesignInfo := 12345678
        TestWriteDescendant ( 'TestDesignInfo' , AComponent , nil , [ 'DesignInfo:=12345678;' , '' ] )
    finally:
        aComponent . Free

procedure TTestCompReaderWriterPas . TestDefineProperties_ListOfStrings:
    var
        ARoot : TSimpleControlWithStrings
        Expected : String
        Lines2 : TStringList
    ARoot := TSimpleControlWithStrings . Create ( nil )
    Lines2 := nil
    try:
        with ARoot do:
            Name := CreateRootName ( ARoot )
            Lines := TStringList . Create
            Lines . Text := 'First' + LineEnding + 'Second'
        Expected := #7'Strings'#1#6#5'First'#6#6'Second'#0#0
        TestWriteDescendant ( 'TestDefineProperites_ListOfStrings' , ARoot , nil , [ CSPDefaultExecCustomProc + '(Lines,[#7''Strings''#1#6#5''First''#6#6''Second''#0#0]);' , '' ] )

        Lines2 := TStringList . Create
        ExecCustomCSP ( Lines2 , [ Expected ] )
        AssertEquals ( 'read TStrings.Text' , ARoot . Lines . Text , Lines2 . Text )

        AssertEquals ( 'NeededUnits.Count' , 1 , Writer . NeededUnits . Count )
        AssertEquals ( 'NeededUnits[0]' , Writer . ExecCustomProcUnit , Writer . NeededUnits [ 0 ] )

    finally:
        Lines2 . Free
        FreeAndNil ( ARoot . FLines )
        ARoot . Free

procedure TTestCompReaderWriterPas . Test_TStrings:
    var
        ARoot : TSimpleControlWithStrings
    ARoot := TSimpleControlWithStrings . Create ( nil )
    try:
        with ARoot do:
            Name := CreateRootName ( ARoot )
            Lines := TStringList . Create
            Lines . Text := 'First' + LineEnding + 'Second'
        Writer . OnDefineProperties := @ OnDefinePropertiesTStrings

        TestWriteDescendant ( 'Test_TStrings' , ARoot , nil , [ 'with Lines do begin' , ' Clear;' , ' Add(''First'');' , ' Add(''Second'');' , 'end;' , '' ] )
    finally:
        FreeAndNil ( ARoot . FLines )
        ARoot . Free

initialization
RegisterTest ( TTestCompReaderWriterPas )
end.
