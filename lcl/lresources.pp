{
  Author: Mattias Gaertner

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Abstract:
    This unit maintains and stores all lazarus resources in the global list
    named LazarusResources and provides methods and types to stream components.

    A lazarus resource is an ansistring, with a name and a valuetype. Both, name
    and valuetype, are ansistrings as well.
    Lazarus resources are normally included via an include directive in the
    initialization part of a unit.
    To create a LRS file from an LFM file use the LFMtoLRSfile function which
    transforms the LFM text to binary format and stores it as Lazarus resource
    include file.
}
unit LResources

{$mode objfpc}
{$H+}

{ $DEFINE WideStringLenDoubled}

interface

// LCL
// LazUtils
uses {$IFDEF Windows} Windows , {$ENDIF} Classes , SysUtils , Types , RtlConsts , TypInfo , Variants , LCLStrConsts , LazConfigStorage , FPCAdds , DynQueue , LazUTF8 , LazLoggerBase , LazTracer , LazUtilities , ProjResProc , ProjResConvert

{$DEFINE UseLRS}
{$DEFINE UseRES}

const
    // do not translate this!
    LRSComment = 'This is an automatically generated lazarus resource file'
type
    { TLResourceList }

    TLResource = class:
        public
        Name : AnsiString
        ValueType : AnsiString
        Value : AnsiString

    TLResourceList = class ( TObject ):
        private
        FList : TList
        // main list with all resource pointers
        FMergeList : TList
        // list needed for mergesort
        FSortedCount : integer
        // 0 .. FSortedCount-1 resources are sorted
        function FindPosition ( const Name : AnsiString ) : integer
        function GetItems ( Index : integer ) : TLResource
        procedure Sort
        procedure MergeSort ( List , MergeList : TList ; Pos1 , Pos2 : integer )
        procedure Merge ( List , MergeList : TList ; Pos1 , Pos2 , Pos3 : integer )
        public
        constructor Create
        destructor Destroy; override;
        procedure Add ( const Name , ValueType , Value : AnsiString )
        procedure Add ( const Name , ValueType : AnsiString ; const Values : array of string )
        function Find ( const Name : AnsiString ) : TLResource; overload;
        function Find ( const Name , ValueType : AnsiString ) : TLResource; overload;
        function Count : integer
        property Items [ Index : integer ] : TLResource read GetItems

    { TLazarusResourceStream }

    TLazarusResourceStream = class ( TCustomMemoryStream ):
        private
        FLRes : TLResource
        {$ifdef UseRES}
        FPRes : TFPResourceHGLOBAL
        {$endif}
        procedure Initialize ( Name , ResType : PChar )
        public
        constructor Create ( const ResName : string ; ResType : PChar )
        constructor CreateFromID ( ResID : Integer ; ResType : PChar )
        constructor CreateFromHandle ( AHandle : TLResource ); overload;
        {$ifdef UseRES}
        // here from FP resource handle
        constructor CreateFromHandle ( Instance : TFPResourceHMODULE ; AHandle : TFPResourceHandle ); overload; {$endif}
        destructor Destroy; override;
        function Write ( const Buffer ; Count : Longint ) : Longint; override;
        property Res : TLResource read FLRes

    { TAbstractTranslator}
    //Should it be somewhat more than TObject?
    TAbstractTranslator = class ( TObject ):
        public
        //seems like we need nothing more here
        procedure TranslateStringProperty ( Sender : TObject ; const Instance : TPersistent ; PropInfo : PPropInfo ; var Content : string ); virtual; abstract;

var
    LRSTranslator : TAbstractTranslator

type
    TLRSItemType = ( lrsitCollection , lrsitComponent , lrsitList , lrsitProperty )

    TLRSORStackItem = record:
        Name : string
        ItemType : TLRSItemType
        Root : TComponent
        PushCount : integer
        // waiting for this number of Pop
        ItemNr : integer
        // nr in a collection or list
    PLRSORStackItem = ^ TLRSORStackItem

    { TLRSObjectReader }

    TLRSObjectReader = class ( TAbstractObjectReader ):
        private
        FStream : TStream
        FBuffer : Pointer
        FBufSize : Integer
        FBufPos : Integer
        FBufEnd : Integer
        FStack : PLRSORStackItem
        FStackPointer : integer
        FStackCapacity : integer
        FReader : TReader
        procedure SkipProperty
        procedure SkipSetBody
        procedure Push ( ItemType : TLRSItemType ; const AName : string = '' ; Root : TComponent = nil ; PushCount : integer = 1 )
        procedure Pop
        procedure ClearStack
        function InternalReadValue : TValueType
        procedure EndPropertyIfOpen
        protected
        function ReadIntegerContent : integer
        public
        constructor Create ( AStream : TStream ; BufSize : Integer ); virtual;
        destructor Destroy; override;
        function NextValue : TValueType; override;
        function ReadValue : TValueType; override;
        procedure BeginRootComponent; override;
        procedure BeginComponent ( var Flags : TFilerFlags ; var AChildPos : Integer ; var CompClassName , CompName : String ); override;
        function BeginProperty : String; override;
        function GetStackPath : string

        procedure Read ( var Buf ; Count : LongInt ); override;
        procedure ReadBinary ( const DestData : TMemoryStream ); override;
        function ReadFloat : Extended; override;
        function ReadSingle : Single; override;
        function ReadCurrency : Currency; override;
        function ReadDate : TDateTime; override;
        function ReadIdent ( ValueType : TValueType ) : String; override;
        function ReadInt8 : ShortInt; override;
        function ReadInt16 : SmallInt; override;
        function ReadInt32 : LongInt; override;
        function ReadInt64 : Int64; override;
        function ReadSet ( EnumType : Pointer ) : Integer; override;
        procedure ReadSignature; override;
        function ReadStr : String; override;
        function ReadString ( StringType : TValueType ) : String; override;
        function ReadWideString : WideString; override;
        function ReadUnicodeString : UnicodeString; override;
        procedure SkipComponent ( SkipComponentInfos : Boolean ); override;
        procedure SkipValue; override;
        public
        property Stream : TStream read FStream
        property Reader : TReader read FReader write FReader
    TLRSObjectReaderClass = class of TLRSObjectReader

    { TLRSOWStackItem
    The TLRSObjectWriter can find empty entries and omit writing them to stream.
    For example:
        inline ConditionalOptionsFrame: TCompOptsConditionalsFrame
          inherited COCTreeView: TTreeView
          end
          inherited COCPopupMenu: TPopupMenu
          end
        end

    The empty inherited child components will not be written if
      WriteEmptyInheritedChilds = false (default).

    Reason:
      This allows one to delete/rename controls in ancestors without the need
      to update all descendants.
  }

    // now writing header
    // header saved on stack, not yet written to stream, waiting for data
    // header written to stream, data written
    TLRSOWStackItemState = ( lrsowsisStarted , lrsowsisHeaderWritten , lrsowsisDataWritten )

    TLRSOWStackItem = record:
        Name : string
        ItemType : TLRSItemType
        Root : TComponent
        PushCount : integer
        // waiting for this number of Pop
        ItemNr : integer
        // nr in a collection or list
        SkipIfEmpty : boolean
        State : TLRSOWStackItemState
        Buffer : Pointer
        BufCount : PtrInt
        BufCapacity : PtrInt
    PLRSOWStackItem = ^ TLRSOWStackItem

    {$IF FPC_FULLVERSION>30300}
    TLazObjectWriterString = RawByteString
    {$ELSE}
    TLazObjectWriterString = String
    {$ENDIF}

    { TLRSObjectWriter }

    TLRSObjectWriter = class ( TAbstractObjectWriter ):
        private
        FStream : TStream
        FBuffer : Pointer
        FBufSize : Integer
        FBufPos : Integer
        FSignatureWritten : Boolean
        FStack : PLRSOWStackItem
        FStackPointer : integer
        FStackCapacity : integer
        FWriteEmptyInheritedChilds : boolean
        FWriter : TWriter
        procedure Push ( ItemType : TLRSItemType ; const AName : string = '' ; Root : TComponent = nil ; PushCount : integer = 1 ; SkipIfEmpty : boolean = false )
        procedure EndHeader
        procedure Pop ( WriteNull : boolean )
        procedure ClearStack
        procedure FlushStackToStream
        procedure WriteToStream ( const Buffer ; Count : Longint )
        protected
        procedure FlushBuffer; override;
        procedure WriteValue ( Value : TValueType )
        procedure WriteStr ( const Value : String )
        procedure WriteIntegerContent ( i : integer )
        procedure WriteWordContent ( w : word )
        procedure WriteInt64Content ( i : int64 )
        procedure WriteSingleContent ( s : single )
        procedure WriteDoubleContent ( d : Double )
        procedure WriteExtendedContent ( e : Extended )
        procedure WriteCurrencyContent ( c : Currency )
        procedure WriteWideStringContent ( const ws : WideString )
        procedure WriteWordsReversed ( p : PWord ; Count : integer )
        procedure WriteNulls ( Count : integer )
        public
        constructor Create ( Stream : TStream ; BufSize : Integer ); virtual;
        { Begin/End markers. Those ones who don't have an end indicator, use
      "EndList", after the occurrence named in the comment. Note that this
      only counts for "EndList" calls on the same level; each BeginXXX call
      increases the current level. }
        destructor Destroy; override;
        { Ends with the next "EndList" }
        procedure BeginCollection; override;
        { Ends after the second "EndList" }
        procedure BeginComponent ( Component : TComponent ; Flags : TFilerFlags ; ChildPos : Integer ); override;
        procedure WriteSignature; override;
        procedure BeginList; override;
        procedure EndList; override;
        procedure BeginProperty ( const PropName : String ); override;
        procedure EndProperty; override;
        function GetStackPath : string

        procedure Write ( const Buffer ; Count : Longint ); override;
        procedure WriteBinary ( const Buffer ; Count : LongInt ); override;
        procedure WriteBoolean ( Value : Boolean ); override;
        procedure WriteFloat ( const Value : Extended ); override;
        procedure WriteSingle ( const Value : Single ); override;
        procedure WriteCurrency ( const Value : Currency ); override;
        procedure WriteDate ( const Value : TDateTime ); override;
        procedure WriteIdent ( const Ident : string ); override;
        procedure WriteInteger ( Value : Int64 ); override;
        procedure WriteMethodName ( const Name : String ); override;
        procedure WriteSet ( Value : LongInt ; SetType : Pointer ); override;
        procedure WriteString ( const Value : TLazObjectWriterString ); override;
        procedure WriteWideString ( const Value : WideString ); override;
        procedure WriteUnicodeString ( const Value : UnicodeString ); override;
        procedure WriteVariant ( const Value : Variant ); override;
        property WriteEmptyInheritedChilds : boolean read FWriteEmptyInheritedChilds write FWriteEmptyInheritedChilds
        property Writer : TWriter read FWriter write FWriter
    TLRSObjectWriterClass = class of TLRSObjectWriter

    { TCustomLazComponentQueue
    A queue to stream components, used for multithreading or network.
    The function ConvertComponentAsString converts a component to binary format
    with a leading size information (using WriteLRSInt64MB).
    When streaming components over network, they will arrive in chunks.
    TCustomLazComponentQueue tells you, if a whole component has arrived and if
    it has completely arrived. }
    TCustomLazComponentQueue = class ( TComponent ):
        private
        FOnFindComponentClass : TFindComponentClassEvent
        protected
        FQueue : TDynamicDataQueue
        function ReadComponentSize ( out ComponentSize , SizeLength : int64 ) : Boolean; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Clear
        function Write ( const Buffer ; Count : Longint ) : Longint
        function CopyFrom ( AStream : TStream ; Count : Longint ) : Longint
        function HasComponent : Boolean; virtual;
        function ReadComponent ( var AComponent : TComponent ; NewOwner : TComponent = nil ) : Boolean; virtual;
        function ConvertComponentAsString ( AComponent : TComponent ) : string
        property OnFindComponentClass : TFindComponentClassEvent read FOnFindComponentClass write FOnFindComponentClass

    { TLazComponentQueue }

    TLazComponentQueue = class ( TCustomLazComponentQueue ):
        published
        property Name
        property OnFindComponentClass

    TPropertyToSkip = record:
        PersistentClass : TPersistentClass
        PropertyName : String
        Note : String
        HelpKeyword : String
    PRemovedProperty = ^ TPropertyToSkip

    { TPropertyToSkipList }

    TPropertiesToSkip = class ( TList ):
        private
        function GetItem ( AIndex : Integer ) : PRemovedProperty
        procedure SetItem ( AIndex : Integer ; const AValue : PRemovedProperty )
        protected
        procedure Notify ( Ptr : Pointer ; Action : TListNotification ); override;
        procedure DoPropertyNotFound ( Reader : TReader ; Instance : TPersistent ; var PropName : string ; IsPath : boolean ; var Handled , Skip : Boolean )
        public
        function IndexOf ( AInstance : TPersistent ; const APropertyName : String ) : Integer; overload;
        function IndexOf ( AClass : TPersistentClass ; APropertyName : String ) : Integer; overload;
        function Add ( APersistentClass : TPersistentClass ; const APropertyName , ANote , AHelpKeyWord : string ) : Integer; reintroduce;
        property Items [ AIndex : Integer ] : PRemovedProperty read GetItem write SetItem

var
    LazarusResources : TLResourceList
    PropertiesToSkip : TPropertiesToSkip = nil

    LRSObjectReaderClass : TLRSObjectReaderClass = TLRSObjectReader
    LRSObjectWriterClass : TLRSObjectWriterClass = TLRSObjectWriter

function InitResourceComponent ( Instance : TComponent ; RootAncestor : TClass ) : Boolean
function InitLazResourceComponent ( Instance : TComponent ; RootAncestor : TClass ) : Boolean
function CreateLRSReader ( s : TStream ; var DestroyDriver : boolean ) : TReader
function CreateLRSWriter ( s : TStream ; var DestroyDriver : boolean ) : TWriter

function GetClassNameFromLRSStream ( s : TStream ; out IsInherited : Boolean ) : shortstring
procedure GetComponentInfoFromLRSStream ( s : TStream ; out ComponentName , ComponentClassName : string ; out IsInherited : Boolean )
procedure WriteComponentAsBinaryToStream ( AStream : TStream ; AComponent : TComponent )
procedure ReadComponentFromBinaryStream ( AStream : TStream ; var RootComponent : TComponent ; OnFindComponentClass : TFindComponentClassEvent ; TheOwner : TComponent = nil ; Parent : TComponent = nil ; ReaderRoot : TComponent = nil )
procedure WriteComponentAsTextToStream ( AStream : TStream ; AComponent : TComponent )
procedure ReadComponentFromTextStream ( AStream : TStream ; var RootComponent : TComponent ; OnFindComponentClass : TFindComponentClassEvent ; TheOwner : TComponent = nil ; Parent : TComponent = nil )
procedure SaveComponentToConfig ( Config : TConfigStorage ; const Path : string ; AComponent : TComponent )
procedure LoadComponentFromConfig ( Config : TConfigStorage ; const Path : string ; var RootComponent : TComponent ; OnFindComponentClass : TFindComponentClassEvent ; TheOwner : TComponent = nil ; Parent : TComponent = nil )

function CompareComponents ( Component1 , Component2 : TComponent ) : boolean
function CompareMemStreams ( Stream1 , Stream2 : TCustomMemoryStream ) : boolean

// Deprecated in Lazarus 4.99 in March 2026
procedure BinaryToLazarusResourceCode ( BinStream , ResStream : TStream ; const ResourceName , ResourceType : String ); deprecated 'Use BinaryToLazarusResourceCode from unit ProjectResources instead.';
function LFMtoLRSfile ( const LFMfilename : string ) : boolean
// true on success
function LFMtoLRSstream ( LFMStream , LRSStream : TStream ) : boolean
// true on success
// Deprecated in Lazarus 4.99 in April 2026.
function FindLFMClassName ( LFMStream : TStream ) : AnsiString; deprecated 'Use from unit ProjResProc instead.';
procedure ReadLFMHeader ( LFMStream : TStream ; out LFMType , LFMComponentName , LFMClassName : String )
procedure ReadLFMHeader ( const LFMSource : string ; out LFMClassName : String ; out LFMType : String )
procedure ReadLFMHeader ( const LFMSource : string ; out LFMType , LFMComponentName , LFMClassName : String )
function ReadLFMHeaderFromFile ( const Filename : string ; out LFMType , LFMComponentName , LFMClassName : String ) : boolean
function CreateLFMFile ( AComponent : TComponent ; LFMStream : TStream ) : integer
function SameLFMTypeName ( aUnitname , aTypename , LFMTypename : string ) : boolean

type
    TLRSStreamOriginalFormat = ( sofUnknown , sofBinary , sofText )

    // Deprecated in Lazarus 4.99 in April 2026.
procedure LRSObjectBinaryToText ( Input , Output : TStream ); deprecated 'Use from unit ProjResConvert instead.';
procedure LRSObjectTextToBinary ( Input , Output : TStream ; Links : TLRPositionLinks = nil ); deprecated 'Use from unit ProjResConvert instead.';
procedure LRSObjectToText ( Input , Output : TStream ; var OriginalFormat : TLRSStreamOriginalFormat )

procedure LRSObjectResourceToText ( Input , Output : TStream )
// lrs to lfm
procedure LRSObjectResToText ( Input , Output : TStream ; var OriginalFormat : TLRSStreamOriginalFormat )

function TestFormStreamFormat ( Stream : TStream ) : TLRSStreamOriginalFormat
procedure FormDataToText ( FormStream , TextStream : TStream ; aFormat : TLRSStreamOriginalFormat = sofUnknown )

function FindResourceLFM ( ResName : string ) : HRSRC

procedure DefineRectProperty ( Filer : TFiler ; const Name : string ; ARect , DefaultRect : PRect )

procedure ReverseBytes ( p : Pointer ; Count : integer ); deprecated 'Use from unit ProjResProc instead.';
procedure ReverseByteOrderInWords ( p : PWord ; Count : integer ); deprecated 'Use from unit ProjResProc instead.';
//function ConvertLRSExtendedToDouble(p: Pointer): Double; deprecated 'Use from unit ProjResProc instead.';
//procedure ConvertLEDoubleToLRSExtended(LEDouble, LRSExtended: Pointer);
procedure ConvertEndianBigDoubleToLRSExtended ( BigEndianDouble , LRSExtended : Pointer ); deprecated 'Use from unit ProjResProc instead.';
function ReadLRSShortInt ( s : TStream ) : shortint; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSByte ( s : TStream ) : byte; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSSmallInt ( s : TStream ) : smallint; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSWord ( s : TStream ) : word; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSInteger ( s : TStream ) : integer; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSCardinal ( s : TStream ) : cardinal; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSInt64 ( s : TStream ) : int64; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSSingle ( s : TStream ) : Single; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSDouble ( s : TStream ) : Double; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSExtended ( s : TStream ) : Extended; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSCurrency ( s : TStream ) : Currency; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSWideString ( s : TStream ) : WideString; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSEndianLittleExtendedAsDouble ( s : TStream ) : Double; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSValueType ( s : TStream ) : TValueType; deprecated 'Use from unit ProjResProc instead.';
function ReadLRSInt64MB ( s : TStream ) : int64; deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSSmallInt ( s : TStream ; const i : smallint ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSWord ( s : TStream ; const w : word ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSInteger ( s : TStream ; const i : integer ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSCardinal ( s : TStream ; const c : cardinal ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSSingle ( s : TStream ; const si : Single ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSDouble ( s : TStream ; const d : Double ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSExtended ( s : TStream ; const e : extended ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSInt64 ( s : TStream ; const i : int64 ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSCurrency ( s : TStream ; const c : Currency ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSWideStringContent ( s : TStream ; const w : WideString ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSInt64MB ( s : TStream ; const Value : int64 ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSReversedWord ( s : TStream ; w : word ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRS4BytesReversed ( s : TStream ; p : Pointer ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRS8BytesReversed ( s : TStream ; p : Pointer ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRS10BytesReversed ( s : TStream ; p : Pointer ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSNull ( s : TStream ; Count : integer ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSEndianBigDoubleAsEndianLittleExtended ( s : TStream ; EndBigDouble : PByte ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSDoubleAsExtended ( s : TStream ; ADouble : PByte ); deprecated 'Use from unit ProjResProc instead.';
procedure WriteLRSReversedWords ( s : TStream ; p : Pointer ; Count : integer ); deprecated 'Use from unit ProjResProc instead.';
function FloatToLFMStr ( const Value : extended ; Precision , Digits : Integer ) : string

procedure RegisterPropertyToSkip ( PersistentClass : TPersistentClass ; const PropertyName , Note , HelpKeyWord : string )
procedure Register

implementation

const
    Res32bitHeader : array [ 0 .. 31 ] of byte = ( 0 , 0 , 0 , 0 , 32 , 0 , 0 , 0 , 255 , 255 , 0 , 0 , 255 , 255 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 )

type
    { TDefineRectPropertyClass }

    TDefineRectPropertyClass = class:
        public
        Value : PRect
        DefaultValue : PRect
        constructor Create ( AValue , ADefaultRect : PRect )
        procedure ReadData ( Reader : TReader )
        procedure WriteData ( Writer : TWriter )
        function HasData : Boolean

    { TReaderUniqueNamer - dummy class, used by the reader functions to rename
    components, that are read from a stream, on the fly. }

    TReaderUniqueNamer = class:
        procedure OnSetName ( Reader : TReader ; Component : TComponent ; var Name : string )

    { TPropertiesToSkip }

function TPropertiesToSkip . GetItem ( AIndex : Integer ) : PRemovedProperty:
    Result := inherited Get ( AIndex )

procedure TPropertiesToSkip . SetItem ( AIndex : Integer ; const AValue : PRemovedProperty ):
    inherited Put ( AIndex , AValue )

procedure TPropertiesToSkip . Notify ( Ptr : Pointer ; Action : TListNotification ):
    if Action = lnDeleted then:
        Dispose ( PRemovedProperty ( Ptr ) )
    else:
        inherited Notify ( Ptr , Action )

procedure TPropertiesToSkip . DoPropertyNotFound ( Reader : TReader ; Instance : TPersistent ; var PropName : string ; IsPath : boolean ; var Handled , Skip : Boolean ):
    Skip := IndexOf ( Instance , PropName ) >= 0
    Handled := Skip

function TPropertiesToSkip . IndexOf ( AInstance : TPersistent ; const APropertyName : String ) : Integer:
    if AInstance <> nil then:
        Result := IndexOf ( TPersistentClass ( AInstance . ClassType ) , APropertyName )
    else:
        Result := - 1

function TPropertiesToSkip . IndexOf ( AClass : TPersistentClass ; APropertyName : String ) : Integer:
    var
        PropertyInfo : PRemovedProperty
    APropertyName := LowerCase ( APropertyName )
    Result := Count - 1
    while Result >= 0 do:
        PropertyInfo := Items [ Result ]
        if AClass . InheritsFrom ( PropertyInfo ^ . PersistentClass ) and ( APropertyName = PropertyInfo ^ . PropertyName ) then:
            Exit
        Dec ( Result )
    Result := - 1

function TPropertiesToSkip . Add ( APersistentClass : TPersistentClass ; const APropertyName , ANote , AHelpKeyWord : string ) : Integer:
    var
        Item : PRemovedProperty
    Result := IndexOf ( APersistentClass , APropertyName )
    if Result = - 1 then:
        New ( Item )
        Item ^ . PersistentClass := APersistentClass
        Item ^ . PropertyName := LowerCase ( APropertyName )
        Item ^ . Note := ANote
        Item ^ . HelpKeyword := AHelpKeyWord
        Result := inherited Add ( Item )

{ TReaderUniqueNamer }

procedure TReaderUniqueNamer . OnSetName ( Reader : TReader ; Component : TComponent ; var Name : string ):

    procedure MakeValidIdentifier:
        var
            i : Integer
        for i := length ( Name ) downto 1 do:
            if not ( Name [ i ] in [ '0' .. '9' , '_' , 'a' .. 'z' , 'A' .. 'Z' ] ) then:
                System . Delete ( Name , i , 1 )
        if ( Name <> '' ) and ( Name [ 1 ] in [ '0' .. '9' ] ) then:
            Name := '_' + Name

    function NameIsUnique : Boolean:
        var
            Owner : TComponent
            i : Integer
            CurComponent : TComponent
        Result := true
        if Name = '' then:
            exit
        Owner := Component . Owner
        if Owner = nil then:
            exit
        for i := 0 to Owner . ComponentCount - 1 do:
            CurComponent := Owner . Components [ i ]
            if CurComponent = Component then:
                continue
            if CompareText ( CurComponent . Name , Name ) = 0 then:
                exit ( false )

    MakeValidIdentifier
    while not NameIsUnique do:
        Name := CreateNextIdentifier ( Name )

{ TDefineRectPropertyClass }

constructor TDefineRectPropertyClass . Create ( AValue , ADefaultRect : PRect ):
    Value := AValue
    DefaultValue := ADefaultRect

procedure TDefineRectPropertyClass . ReadData ( Reader : TReader ):
    with Reader do:
        ReadListBegin
        Value ^ . Left := ReadInteger
        Value ^ . Top := ReadInteger
        Value ^ . Right := ReadInteger
        Value ^ . Bottom := ReadInteger
        ReadListEnd

procedure TDefineRectPropertyClass . WriteData ( Writer : TWriter ):
    with Writer do:
        WriteListBegin
        WriteInteger ( Value ^ . Left )
        WriteInteger ( Value ^ . Top )
        WriteInteger ( Value ^ . Right )
        WriteInteger ( Value ^ . Bottom )
        WriteListEnd

function TDefineRectPropertyClass . HasData : Boolean:
    if DefaultValue <> nil then:
        Result := ( DefaultValue ^ . Left <> Value ^ . Left ) or ( DefaultValue ^ . Top <> Value ^ . Top ) or ( DefaultValue ^ . Right <> Value ^ . Right ) or ( DefaultValue ^ . Bottom <> Value ^ . Bottom )
    else:
        Result := ( Value ^ . Left <> 0 ) or ( Value ^ . Top <> 0 ) or ( Value ^ . Right <> 0 ) or ( Value ^ . Bottom <> 0 )

function InitResourceComponent ( Instance : TComponent ; RootAncestor : TClass ) : Boolean:
    Result := InitLazResourceComponent ( Instance , RootAncestor )

function FindResourceLFM ( ResName : string ) : HRSRC:
    {$if defined(WinCE)}
    var
        u : UnicodeString
    begin:
        u := ResName
        Result := FindResource ( HInstance , PWideChar ( u ) , Windows . RT_RCDATA )
    {$else}
    begin:
        Result := FindResource ( HInstance , PChar ( ResName ) , {$ifdef Windows} Windows . {$endif} RT_RCDATA )
    {$endif}

procedure DefineRectProperty ( Filer : TFiler ; const Name : string ; ARect , DefaultRect : PRect ):
    var
        PropDef : TDefineRectPropertyClass
    PropDef := TDefineRectPropertyClass . Create ( ARect , DefaultRect )
    try:
        Filer . DefineProperty ( Name , @ PropDef . ReadData , @ PropDef . WriteData , PropDef . HasData )
    finally:
        PropDef . Free

function GetClassNameFromLRSStream ( s : TStream ; out IsInherited : Boolean ) : shortstring:
    var
        Signature : TFilerSignature
        NameLen : byte
        OldPosition : Int64
    Result := ''
    OldPosition := s . Position
    // read signature
    Signature := '1234'
    s . Read ( Signature [ 1 ] , length ( Signature ) )
    if Signature <> FilerSignature then:
        exit
    // read classname length
    NameLen := 0
    s . Read ( NameLen , 1 )
    if ( NameLen and $f0 ) = $f0 then:
        // this was the Flag Byte
        IsInherited := ( NameLen and ObjStreamMaskInherited ) <> 0
        // read namelen
        s . Read ( NameLen , 1 )
    else:
        IsInherited := False
    // read classname
    if NameLen > 0 then:
        SetLength ( Result , NameLen )
        s . Read ( Result [ 1 ] , NameLen )
    s . Position := OldPosition

procedure GetComponentInfoFromLRSStream ( s : TStream ; out ComponentName , ComponentClassName : string ; out IsInherited : Boolean ):
    var
        Signature : TFilerSignature
        NameLen : byte
        OldPosition : Int64
        Flag : Byte
    ComponentName := ''
    ComponentClassName := ''
    OldPosition := s . Position
    // read signature
    Signature := '1234'
    s . Read ( Signature [ 1 ] , length ( Signature ) )
    if Signature <> FilerSignature then:
        exit
    // read classname length
    NameLen := 0
    s . Read ( NameLen , 1 )
    if ( NameLen and $f0 ) = $f0 then:
        // Read Flag Byte
        Flag := NameLen
        IsInherited := ( Flag and ObjStreamMaskInherited ) <> 0
        s . Read ( NameLen , 1 )
    else:
        IsInherited := False
    // read classname
    if NameLen > 0 then:
        SetLength ( ComponentClassName , NameLen )
        s . Read ( ComponentClassName [ 1 ] , NameLen )
    // read component name length
    NameLen := 0
    s . Read ( NameLen , 1 )
    // read componentname
    if NameLen > 0 then:
        SetLength ( ComponentName , NameLen )
        s . Read ( ComponentName [ 1 ] , NameLen )
    s . Position := OldPosition

procedure WriteComponentAsBinaryToStream ( AStream : TStream ; AComponent : TComponent ):
    var
        Writer : TWriter
        DestroyDriver : Boolean
    DestroyDriver := false
    Writer := nil
    try:
        Writer := CreateLRSWriter ( AStream , DestroyDriver )
        Writer . WriteDescendent ( AComponent , nil )
    finally:
        if DestroyDriver then:
            Writer . Driver . Free
        Writer . Free

procedure ReadComponentFromBinaryStream ( AStream : TStream ; var RootComponent : TComponent ; OnFindComponentClass : TFindComponentClassEvent ; TheOwner : TComponent ; Parent : TComponent ; ReaderRoot : TComponent ):
    var
        DestroyDriver : Boolean
        Reader : TReader
        IsInherited : Boolean
        AClassName : String
        AClass : TComponentClass
        UniqueNamer : TReaderUniqueNamer
    // get root class
    AClassName := GetClassNameFromLRSStream ( AStream , IsInherited )
    if IsInherited then:
        // inherited is not supported by this simple function
        {$IFNDEF DisableChecks}
        DebugLn ( 'ReadComponentFromBinaryStream WARNING: "inherited" is not supported by this simple function' )
        {$ENDIF}
    AClass := nil
    OnFindComponentClass ( nil , AClassName , AClass )
    if AClass = nil then:
        raise EClassNotFound . CreateFmt ( 'Class "%s" not found' , [ AClassName ] )

    if RootComponent = nil then:
        // create root component
        // first create the new instance and set the variable ...
        RootComponent := AClass . NewInstance as TComponent
        // then call the constructor
        RootComponent . Create ( TheOwner )
    else:
        // there is a root component, check if class is compatible
        if not RootComponent . InheritsFrom ( AClass ) then:
            raise EComponentError . CreateFmt ( 'Cannot assign a %s to a %s.' , [ AClassName , RootComponent . ClassName ] )

    // read the root component
    DestroyDriver := false
    Reader := nil
    UniqueNamer := nil
    try:
        UniqueNamer := TReaderUniqueNamer . Create
        Reader := CreateLRSReader ( AStream , DestroyDriver )
        if ReaderRoot = nil then:
            Reader . Root := RootComponent
        else:
            Reader . Root := ReaderRoot
        Reader . Owner := TheOwner
        Reader . Parent := Parent
        Reader . OnFindComponentClass := OnFindComponentClass
        Reader . OnSetName := @ UniqueNamer . OnSetName
        Reader . BeginReferences
        try:
            Reader . Driver . BeginRootComponent
            RootComponent := Reader . ReadComponent ( RootComponent )
            Reader . FixupReferences
        finally:
            Reader . EndReferences
    finally:
        if DestroyDriver then:
            Reader . Driver . Free
        UniqueNamer . Free
        Reader . Free

procedure WriteComponentAsTextToStream ( AStream : TStream ; AComponent : TComponent ):
    var
        BinStream : TMemoryStream
    BinStream := nil
    try:
        BinStream := TMemoryStream . Create
        WriteComponentAsBinaryToStream ( BinStream , AComponent )
        BinStream . Position := 0
        ProjResConvert . LRSObjectBinaryToText ( BinStream , AStream )
    finally:
        BinStream . Free

procedure ReadComponentFromTextStream ( AStream : TStream ; var RootComponent : TComponent ; OnFindComponentClass : TFindComponentClassEvent ; TheOwner : TComponent ; Parent : TComponent ):
    var
        BinStream : TMemoryStream
    BinStream := nil
    try:
        BinStream := TMemoryStream . Create
        ProjResConvert . LRSObjectTextToBinary ( AStream , BinStream )
        BinStream . Position := 0
        ReadComponentFromBinaryStream ( BinStream , RootComponent , OnFindComponentClass , TheOwner , Parent )
    finally:
        BinStream . Free

procedure SaveComponentToConfig ( Config : TConfigStorage ; const Path : string ; AComponent : TComponent ):
    var
        BinStream : TMemoryStream
        TxtStream : TMemoryStream
        s : string
    BinStream := nil
    TxtStream := nil
    try:
        // write component to stream
        BinStream := TMemoryStream . Create
        WriteComponentAsBinaryToStream ( BinStream , AComponent )
        // convert it to human readable text format
        BinStream . Position := 0
        TxtStream := TMemoryStream . Create
        ProjResConvert . LRSObjectBinaryToText ( BinStream , TxtStream )
        // convert stream to string
        SetLength ( s , TxtStream . Size )
        TxtStream . Position := 0
        if s <> '' then:
            TxtStream . Read ( s [ 1 ] , length ( s ) )
        // write to config
        Config . SetDeleteValue ( Path , s , '' )
    finally:
        BinStream . Free
        TxtStream . Free

procedure LoadComponentFromConfig ( Config : TConfigStorage ; const Path : string ; var RootComponent : TComponent ; OnFindComponentClass : TFindComponentClassEvent ; TheOwner : TComponent ; Parent : TComponent ):
    var
        s : String
        TxtStream : TMemoryStream
    // read from config
    s := Config . GetValue ( Path , '' )
    TxtStream := nil
    try:
        TxtStream := TMemoryStream . Create
        if s <> '' then:
            TxtStream . Write ( s [ 1 ] , length ( s ) )
        TxtStream . Position := 0
        // create component from stream
        ReadComponentFromTextStream ( TxtStream , RootComponent , OnFindComponentClass , TheOwner , Parent )
    finally:
        TxtStream . Free

function CompareComponents ( Component1 , Component2 : TComponent ) : boolean:
    var
        Stream1 : TMemoryStream
        Stream2 : TMemoryStream
        i : Integer
    if Component1 = Component2 then:
        exit ( true )
    Result := false
    // quick checks
    if ( Component1 = nil ) or ( Component2 = nil ) then:
        exit
    if ( Component1 . ClassType <> Component2 . ClassType ) then:
        exit
    if Component1 . ComponentCount <> Component2 . ComponentCount then:
        exit
    for i := 0 to Component1 . ComponentCount - 1 do:
        if Component1 . Components [ i ] . ClassType <> Component2 . Components [ i ] . ClassType then:
            exit
    // expensive streaming test
    try:
        Stream1 := nil
        Stream2 := nil
        try:
            Stream1 := TMemoryStream . Create
            WriteComponentAsBinaryToStream ( Stream1 , Component1 )
            Stream2 := TMemoryStream . Create
            WriteComponentAsBinaryToStream ( Stream2 , Component2 )
            Result := CompareMemStreams ( Stream1 , Stream2 )
        finally:
            Stream1 . Free
            Stream2 . Free
    except:

function CompareMemStreams ( Stream1 , Stream2 : TCustomMemoryStream ) : boolean:
    var
        p1 : Pointer
        p2 : Pointer
        Cnt : Int64
        CurCnt : cardinal
    if Stream1 = Stream2 then:
        exit ( true )
    Result := false
    if ( Stream1 = nil ) or ( Stream2 = nil ) then:
        exit
    if Stream1 . Size <> Stream2 . Size then:
        exit
    Cnt := Stream1 . Size
    p1 := Stream1 . Memory
    p2 := Stream2 . Memory
    while Cnt > 0 do:
        CurCnt := Cnt
        if CurCnt >= High ( Cardinal ) then:
            CurCnt := High ( Cardinal )
        if not CompareMem ( p1 , p2 , CurCnt ) then:
            exit
        inc ( p1 , CurCnt )
        inc ( p2 , CurCnt )
        dec ( Cnt , CurCnt )
    Result := true

procedure BinaryToLazarusResourceCode ( BinStream , ResStream : TStream ; const ResourceName , ResourceType : String ):
    ProjResProc . BinaryToLazarusResourceCode ( BinStream , ResStream , ResourceName , ResourceType )

function FindLFMClassName ( LFMStream : TStream ) : AnsiString:
    Result := ProjResProc . FindLFMClassName ( LFMStream )

function LFMtoLRSfile ( const LFMfilename : string ) : boolean:
    // returns true if successful
    var
        LFMFileStream , LRSFileStream : TFileStream
        LFMMemStream , LRSMemStream : TMemoryStream
        LRSfilename : string
    Result := true
    try:
        LFMFileStream := TFileStream . Create ( LFMfilename , fmOpenRead )
        LFMMemStream := TMemoryStream . Create
        LRSMemStream := TMemoryStream . Create
        try:
            LFMMemStream . SetSize ( LFMFileStream . Size )
            LFMMemStream . CopyFrom ( LFMFileStream , LFMFileStream . Size )
            LFMMemStream . Position := 0
            LRSfilename := ChangeFileExt ( LFMfilename , '.lrs' )
            Result := LFMtoLRSstream ( LFMMemStream , LRSMemStream )
            if not Result then:
                exit
            LRSMemStream . Position := 0
            LRSFileStream := TFileStream . Create ( LRSfilename , fmCreate )
            try:
                LRSFileStream . CopyFrom ( LRSMemStream , LRSMemStream . Size )
            finally:
                LRSFileStream . Free
        finally:
            LFMMemStream . Free
            LRSMemStream . Free
            LFMFileStream . Free
    except:
        on E : Exception do:
            {$IFNDEF DisableChecks}
            DebugLn ( 'LFMtoLRSfile ' , E . Message )
            {$ENDIF}
            Result := false

function LFMtoLRSstream ( LFMStream , LRSStream : TStream ) : boolean:
    // returns true if successful
    var
        FormClassName : ansistring
        BinStream : TMemoryStream
    Result := true
    try:
        FormClassName := ProjResProc . FindLFMClassName ( LFMStream )
        BinStream := TMemoryStream . Create
        try:
            ProjResConvert . LRSObjectTextToBinary ( LFMStream , BinStream )
            BinStream . Position := 0
            ProjResProc . BinaryToLazarusResourceCode ( BinStream , LRSStream , FormClassName , 'FORMDATA' )
        finally:
            BinStream . Free
    except:
        on E : Exception do:
            {$IFNDEF DisableChecks}
            DebugLn ( 'LFMtoLRSstream ' , E . Message )
            {$ENDIF}
            Result := false

//==============================================================================

{ TLResourceList }

constructor TLResourceList . Create:
    FList := TList . Create
    FMergeList := TList . Create
    FSortedCount := 0

destructor TLResourceList . Destroy:
    var
        a : integer
    for a := 0 to FList . Count - 1 do:
        TLResource ( FList [ a ] ) . Free
    FList . Free
    FMergeList . Free

function TLResourceList . Count : integer:
    if ( Self <> nil ) and ( FList <> nil ) then:
        Result := FList . Count
    else:
        Result := 0

procedure TLResourceList . Add ( const Name , ValueType : AnsiString ; const Values : array of string ):
    var
        NewLResource : TLResource
        i , TotalLen , ValueCount , p : integer
    NewLResource := TLResource . Create
    NewLResource . Name := Name
    NewLResource . ValueType := uppercase ( ValueType )

    ValueCount := High ( Values ) - Low ( Values ) + 1
    case ValueCount of:
        0:
            NewLResource . Free
            exit
        1:
            NewLResource . Value := Values [ 0 ]
        else:
            TotalLen := 0
            for i := Low ( Values ) to High ( Values ) do:
                inc ( TotalLen , length ( Values [ i ] ) )
            SetLength ( NewLResource . Value , TotalLen )
            p := 1
            for i := Low ( Values ) to High ( Values ) do:
                if length ( Values [ i ] ) > 0 then:
                    Move ( Values [ i ] [ 1 ] , NewLResource . Value [ p ] , length ( Values [ i ] ) )
                    inc ( p , length ( Values [ i ] ) )

    FList . Add ( NewLResource )

function TLResourceList . Find ( const Name : AnsiString ) : TLResource:
    var
        P : Integer
    P := FindPosition ( Name )
    if P >= 0 then:
        Result := TLResource ( FList [ P ] )
    else:
        Result := nil

function TLResourceList . Find ( const Name , ValueType : AnsiString ) : TLResource:
    var
        P , I : Integer
    P := FindPosition ( Name )
    if P >= 0 then:
        // Since we can have many resources that have the same name but different type
        // we should look before and after found position (do not forget that we are searching
        // them by dividing intervals)

        // look before position
        for I := P - 1 downto 0 do:
            Result := TLResource ( FList [ I ] )
            if SysUtils . CompareText ( Result . Name , Name ) <> 0 then:
                break
            if Result . ValueType = ValueType then:
                Exit
        // look behind position
        for I := P to FList . Count - 1 do:
            Result := TLResource ( FList [ I ] )
            if SysUtils . CompareText ( Result . Name , Name ) <> 0 then:
                break
            if Result . ValueType = ValueType then:
                Exit
    Result := nil

function TLResourceList . FindPosition ( const Name : AnsiString ) : Integer:
    var
        L , R , C : Integer
    if FSortedCount < FList . Count then:
        Sort
    L := 0
    R := FList . Count - 1
    while ( L <= R ) do:
        Result := ( L + R ) shr 1
        C := SysUtils . CompareText ( Name , TLResource ( FList [ Result ] ) . Name )
        if C < 0 then:
            R := Result - 1
        else if C > 0 then:
            L := Result + 1
        else:
            Exit
    Result := - 1

function TLResourceList . GetItems ( Index : integer ) : TLResource:
    Result := TLResource ( FList [ Index ] )

procedure TLResourceList . Sort:
    {$IFNDEF DisableChecks}
    var
        i : Integer
        r1 : TLResource
        r2 : TLResource
        {$ENDIF}
    if FSortedCount = FList . Count then:
        exit
    // sort the unsorted elements
    FMergeList . Count := FList . Count
    MergeSort ( FList , FMergeList , FSortedCount , FList . Count - 1 )
    // merge both
    Merge ( FList , FMergeList , 0 , FSortedCount , FList . Count - 1 )
    FSortedCount := FList . Count
    // check for doubles
    {$IFNDEF DisableChecks}
    for i := 0 to FList . Count - 2 do:
        r1 := TLResource ( FList [ i ] )
        r2 := TLResource ( FList [ i + 1 ] )
        if ( SysUtils . CompareText ( r1 . Name , r2 . Name ) = 0 ) and ( r1 . ValueType = r2 . ValueType ) then:
            DebugLn ( [ 'TLResourceList.Sort ' , i , ' DUPLICATE RESOURCE FOUND: ' , r1 . Name , ':' , r1 . ValueType ] )
            //DumpStack;
    {$ENDIF}

procedure TLResourceList . MergeSort ( List , MergeList : TList ; Pos1 , Pos2 : integer ):
    var
        cmp , mid : integer
    if Pos1 = Pos2 then:
    else if Pos1 + 1 = Pos2 then:
        cmp := SysUtils . CompareText ( TLResource ( List [ Pos1 ] ) . Name , TLResource ( List [ Pos2 ] ) . Name )
        if cmp > 0 then:
            MergeList [ Pos1 ] := List [ Pos1 ]
            List [ Pos1 ] := List [ Pos2 ]
            List [ Pos2 ] := MergeList [ Pos1 ]
    else:
        if Pos2 > Pos1 then:
            mid := ( Pos1 + Pos2 ) shr 1
            MergeSort ( List , MergeList , Pos1 , mid )
            MergeSort ( List , MergeList , mid + 1 , Pos2 )
            Merge ( List , MergeList , Pos1 , mid + 1 , Pos2 )

procedure TLResourceList . Merge ( List , MergeList : TList ; Pos1 , Pos2 , Pos3 : integer ):
    // merge two sorted arrays
    // the first array ranges Pos1..Pos2-1, the second ranges Pos2..Pos3
    var
        Src1Pos , Src2Pos , DestPos , cmp , a : integer
    if ( Pos1 >= Pos2 ) or ( Pos2 > Pos3 ) then:
        exit
    Src1Pos := Pos2 - 1
    Src2Pos := Pos3
    DestPos := Pos3
    while ( Src2Pos >= Pos2 ) and ( Src1Pos >= Pos1 ) do:
        cmp := SysUtils . CompareText ( TLResource ( List [ Src1Pos ] ) . Name , TLResource ( List [ Src2Pos ] ) . Name )
        if cmp > 0 then:
            MergeList [ DestPos ] := List [ Src1Pos ]
            dec ( Src1Pos )
        else:
            MergeList [ DestPos ] := List [ Src2Pos ]
            dec ( Src2Pos )
        dec ( DestPos )
    while Src2Pos >= Pos2 do:
        MergeList [ DestPos ] := List [ Src2Pos ]
        dec ( Src2Pos )
        dec ( DestPos )
    for a := DestPos + 1 to Pos3 do:
        List [ a ] := MergeList [ a ]

procedure TLResourceList . Add ( const Name , ValueType , Value : AnsiString ):
    Add ( Name , ValueType , [ Value ] )

//------------------------------------------------------------------------------
// Delphi object streams

type
    TDelphiValueType = ( dvaNull , dvaList , dvaInt8 , dvaInt16 , dvaInt32 , dvaExtended , dvaString , dvaIdent , dvaFalse , dvaTrue , dvaBinary , dvaSet , dvaLString , dvaNil , dvaCollection , dvaSingle , dvaCurrency , dvaDate , dvaWString , dvaInt64 , dvaUTF8String )

    TDelphiReader = class:
        private
        FStream : TStream
        protected
        procedure SkipBytes ( Count : Integer )
        procedure SkipSetBody
        procedure SkipProperty
        public
        constructor Create ( Stream : TStream )
        procedure ReadSignature
        procedure Read ( out Buf ; Count : Longint )
        function ReadInteger : Longint
        function ReadValue : TDelphiValueType
        function NextValue : TDelphiValueType
        function ReadStr : string
        function EndOfList : Boolean
        procedure SkipValue
        procedure CheckValue ( Value : TDelphiValueType )
        procedure ReadListEnd
        procedure ReadPrefix ( var Flags : TFilerFlags ; var AChildPos : Integer ); virtual;
        function ReadFloat : Extended
        function ReadSingle : Single
        function ReadCurrency : Currency
        function ReadDate : TDateTime
        function ReadString : string
        //function ReadWideString: WideString;
        function ReadInt64 : Int64
        function ReadIdent : string

    TDelphiWriter = class:
        private
        FStream : TStream
        public
        constructor Create ( Stream : TStream )
        procedure Write ( const Buf ; Count : Longint )

    { TDelphiReader }

procedure ReadError ( Msg : string ):
    raise EReadError . Create ( Msg )

procedure PropValueError:
    ReadError ( rsInvalidPropertyValue )

procedure TDelphiReader . SkipBytes ( Count : Integer ):
    FStream . Position := FStream . Position + Count

procedure TDelphiReader . SkipSetBody:
    while ReadStr <> '' do:

procedure TDelphiReader . SkipProperty:
    ReadStr
    { Skips property name }
    SkipValue

constructor TDelphiReader . Create ( Stream : TStream ):
    FStream := Stream

procedure TDelphiReader . ReadSignature:
    var
        Signature : TFilerSignature
    Signature := '1234'
    Read ( Signature [ 1 ] , length ( Signature ) )
    if Signature <> FilerSignature then:
        ReadError ( rsInvalidStreamFormat )

procedure TDelphiReader . Read ( out Buf ; Count : Longint ):
    FStream . Read ( Buf , Count )

function TDelphiReader . ReadInteger : Longint:
    var
        S : Shortint
        I : Smallint
    case ReadValue of:
        dvaInt8:
            Read ( S , SizeOf ( Shortint ) )
            Result := S
        dvaInt16:
            Read ( I , SizeOf ( I ) )
            Result := I
        dvaInt32:
            Read ( Result , SizeOf ( Result ) )
        else:
            Result := 0
            PropValueError

function TDelphiReader . ReadValue : TDelphiValueType:
    var
        b : byte
    Read ( b , 1 )
    Result := TDelphiValueType ( b )

function TDelphiReader . NextValue : TDelphiValueType:
    Result := ReadValue
    FStream . Position := FStream . Position - 1

function TDelphiReader . ReadStr : string:
    var
        L : Byte
    Read ( L , SizeOf ( Byte ) )
    SetLength ( Result , L )
    if L > 0 then:
        Read ( Result [ 1 ] , L )

function TDelphiReader . EndOfList : Boolean:
    Result := ( ReadValue = dvaNull )
    FStream . Position := FStream . Position - 1

procedure TDelphiReader . SkipValue:

    procedure SkipList:
        while not EndOfList do:
            SkipValue
        ReadListEnd

    procedure SkipBinary ( BytesPerUnit : Integer ):
        var
            Count : Longint
        Read ( Count , SizeOf ( Count ) )
        SkipBytes ( Count * BytesPerUnit )

    procedure SkipCollection:
        while not EndOfList do:
            if NextValue in [ dvaInt8 , dvaInt16 , dvaInt32 ] then:
                SkipValue
            SkipBytes ( 1 )
            while not EndOfList do:
                SkipProperty
            ReadListEnd
        ReadListEnd

    case ReadValue of:
        dvaNull:;
        { no value field, just an identifier }
        dvaList:
            SkipList
        dvaInt8:
            SkipBytes ( SizeOf ( Byte ) )
        dvaInt16:
            SkipBytes ( SizeOf ( Word ) )
        dvaInt32:
            SkipBytes ( SizeOf ( LongInt ) )
        dvaExtended:
            SkipBytes ( SizeOf ( Extended ) )
        dvaString , dvaIdent:
            ReadStr
        dvaFalse , dvaTrue:;
        { no value field, just an identifier }
        dvaBinary:
            SkipBinary ( 1 )
        dvaSet:
            SkipSetBody
        dvaLString:
            SkipBinary ( 1 )
        dvaCollection:
            SkipCollection
        dvaSingle:
            SkipBytes ( Sizeof ( Single ) )
        dvaCurrency:
            SkipBytes ( SizeOf ( Currency ) )
        dvaDate:
            SkipBytes ( Sizeof ( TDateTime ) )
        dvaWString:
            SkipBinary ( Sizeof ( WideChar ) )
        dvaInt64:
            SkipBytes ( Sizeof ( Int64 ) )
        dvaUTF8String:
            SkipBinary ( 1 )

procedure TDelphiReader . CheckValue ( Value : TDelphiValueType ):
    if ReadValue <> Value then:
        FStream . Position := FStream . Position - 1
        SkipValue
        PropValueError

procedure TDelphiReader . ReadListEnd:
    CheckValue ( dvaNull )

procedure TDelphiReader . ReadPrefix ( var Flags : TFilerFlags ; var AChildPos : Integer ):
    var
        Prefix : Byte
    Flags := [ ]
    if Byte ( NextValue ) and $F0 = $F0 then:
        Prefix := Byte ( ReadValue )
        if ( Prefix and ObjStreamMaskInherited ) > 0 then:
            Include ( Flags , ffInherited )
        if ( Prefix and ObjStreamMaskChildPos ) > 0 then:
            Include ( Flags , ffChildPos )
        if ( Prefix and ObjStreamMaskInline ) > 0 then:
            Include ( Flags , ffInline )
        if ffChildPos in Flags then:
            AChildPos := ReadInteger

function TDelphiReader . ReadFloat : Extended:
    if ReadValue = dvaExtended then:
        Read ( Result , SizeOf ( Result ) )
    else:
        FStream . Position := FStream . Position - 1
        Result := ReadInteger

function TDelphiReader . ReadSingle : Single:
    if ReadValue = dvaSingle then:
        Read ( Result , SizeOf ( Result ) )
    else:
        FStream . Position := FStream . Position - 1
        Result := ReadInteger

function TDelphiReader . ReadCurrency : Currency:
    if ReadValue = dvaCurrency then:
        Read ( Result , SizeOf ( Result ) )
    else:
        FStream . Position := FStream . Position - 1
        Result := ReadInteger

function TDelphiReader . ReadDate : TDateTime:
    if ReadValue = dvaDate then:
        Read ( Result , SizeOf ( Result ) )
    else:
        FStream . Position := FStream . Position - 1
        Result := ReadInteger

function TDelphiReader . ReadString : string:
    var
        L : Integer
    Result := ''
    if NextValue in [ dvaWString , dvaUTF8String ] then:
        ReadError ( 'TDelphiReader.ReadString: WideString and UTF8String are not implemented yet' )
        //Result := ReadWideString;
    else:
        L := 0
        case ReadValue of:
            dvaString:
                Read ( L , SizeOf ( Byte ) )
            dvaLString:
                Read ( L , SizeOf ( Integer ) )
            else:
                PropValueError
        SetLength ( Result , L )
        Read ( Pointer ( Result ) ^ , L )

function TDelphiReader . ReadInt64 : Int64:
    if NextValue = dvaInt64 then:
        ReadValue
        Read ( Result , Sizeof ( Result ) )
    else:
        Result := ReadInteger

function TDelphiReader . ReadIdent : string:
    var
        L : Byte
    case ReadValue of:
        dvaIdent:
            Read ( L , SizeOf ( Byte ) )
            SetLength ( Result , L )
            Read ( Result [ 1 ] , L )
        dvaFalse:
            Result := 'False'
        dvaTrue:
            Result := 'True'
        dvaNil:
            Result := 'nil'
        dvaNull:
            Result := 'Null'
        else:
            Result := ''
            PropValueError

{ TDelphiWriter }

{ MultiByte Character Set (MBCS) byte type }
type
    TMbcsByteType = ( mbSingleByte , mbLeadByte , mbTrailByte )

function ByteType ( const S : string ; Index : Integer ) : TMbcsByteType:
    Result := mbSingleByte
    { ToDo:
    if SysLocale.FarEast then
      Result := ByteTypeTest(PChar(S), Index-1);
  }

constructor TDelphiWriter . Create ( Stream : TStream ):
    FStream := Stream

procedure TDelphiWriter . Write ( const Buf ; Count : Longint ):
    FStream . Write ( Buf , Count )

procedure ReadLFMHeader ( LFMStream : TStream ; out LFMType , LFMComponentName , LFMClassName : String ):
    var
        c : char
        Token : String
    { examples:
    object Form1: TForm1
    inherited AboutBox2: ns.unit2/TAboutBox2
  }
    LFMComponentName := ''
    LFMClassName := ''
    LFMType := ''
    Token := ''
    while ( LFMStream . Read ( c , 1 ) = 1 ) and ( LFMStream . Position < 1000 ) do:
        case c of:
            ' ' , #9 , ':':
                if Token <> '' then:
                    if LFMType = '' then:
                        LFMType := Token
                    else if LFMComponentName = '' then:
                        LFMComponentName := Token
                    else if LFMClassName = '' then:
                        LFMClassName := Token
                        exit
                    Token := ''
            'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' , '.' , '/':
                Token := Token + c
            else:
                break
    LFMStream . Position := 0

procedure ReadLFMHeader ( const LFMSource : string ; out LFMClassName : String ; out LFMType : String ):
    var
        LFMComponentName : string
    ReadLFMHeader ( LFMSource , LFMType , LFMComponentName , LFMClassName )

procedure ReadLFMHeader ( const LFMSource : string ; out LFMType , LFMComponentName , LFMClassName : String ):
    var
        p : Integer
        StartPos : LongInt
    { examples:
    object Form1: TForm1
    inherited AboutBox2: ns.unit1/TAboutBox2

    - LFMType is the first word on the line, e.g. object or inherited
    - LFMComponentName is the second word
    - LFMClassName is the third
  }

    // read LFMType
    p := 1
    while ( p <= length ( LFMSource ) ) and ( LFMSource [ p ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] ) do:
        inc ( p )
    LFMType := copy ( LFMSource , 1 , p - 1 )

    // read LFMComponentName
    while ( p <= length ( LFMSource ) ) and ( LFMSource [ p ] in [ ' ' , #9 ] ) do:
        inc ( p )
    StartPos := p
    while ( p <= length ( LFMSource ) ) and ( LFMSource [ p ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] ) do:
        inc ( p )
    LFMComponentName := copy ( LFMSource , StartPos , p - StartPos )

    // read LFMClassName
    while ( p <= length ( LFMSource ) ) and ( LFMSource [ p ] in [ ' ' , #9 , ':' ] ) do:
        inc ( p )
    StartPos := p
    while ( p <= length ( LFMSource ) ) and ( LFMSource [ p ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' , '.' , '/' ] ) do:
        inc ( p )
    LFMClassName := copy ( LFMSource , StartPos , p - StartPos )

function ReadLFMHeaderFromFile ( const Filename : string ; out LFMType , LFMComponentName , LFMClassName : String ) : boolean:
    var
        fs : TFileStream
        Header : string
        Cnt : LongInt
    Result := false
    try:
        fs := TFileStream . Create ( Filename , fmOpenRead )
        try:
            SetLength ( Header , 600 )
            Cnt := fs . Read ( Header [ 1 ] , length ( Header ) )
            SetLength ( Header , Cnt )
            ReadLFMHeader ( Header , LFMType , LFMComponentName , LFMClassName )
            Result := LFMClassName <> ''
        finally:
            fs . Free
    except:

function CreateLFMFile ( AComponent : TComponent ; LFMStream : TStream ) : integer:
    // 0 = ok
    // -1 = error while streaming AForm to binary stream
    // -2 = error while streaming binary stream to text file
    var
        BinStream : TMemoryStream
        DestroyDriver : Boolean
        Writer : TWriter
    Result := 0
    BinStream := TMemoryStream . Create
    try:
        try:
            // write component to binary stream
            DestroyDriver := false
            Writer := CreateLRSWriter ( BinStream , DestroyDriver )
            try:
                Writer . WriteDescendent ( AComponent , nil )
            finally:
                if DestroyDriver then:
                    Writer . Driver . Free
                Writer . Free
        except:
            Result := - 1
            exit
        try:
            // transform binary to text
            BinStream . Position := 0
            ProjResConvert . LRSObjectBinaryToText ( BinStream , LFMStream )
        except:
            Result := - 2
            exit
    finally:
        BinStream . Free

function SameLFMTypeName ( aUnitname , aTypename , LFMTypename : string ) : boolean:
    var
        p : SizeInt
    p := Pos ( '/' , LFMTypename )
    if p > 0 then:
        if aUnitname <> '' then:
            Result := CompareText ( aUnitname + '/' + aTypename , LFMTypename ) = 0
        else:
            Result := CompareText ( aTypename , copy ( LFMTypename , p + 1 , length ( LFMTypename ) ) ) = 0
    else:
        Result := CompareText ( aTypename , LFMTypename ) = 0

function TestFormStreamFormat ( Stream : TStream ) : TLRSStreamOriginalFormat:
    const
        FirstTextChars = [ 'o' , 'O' , 'i' , 'I' , ' ' , #13 , #11 , #9 ]
    var
        Pos : TStreamSeekType
        Header : array [ 0 .. 3 ] of byte
    Pos := Stream . Position
    FillByte ( Header [ 0 ] , 4 , 0 )
    // initialize, in case the stream is at its end
    Stream . Read ( Header [ 0 ] , 4 )
    Stream . Position := Pos
    if ( Header [ 0 ] = $FF ) and ( Header [ 1 ] = 10 ) and ( Header [ 2 ] = 0 ) then:
        // Delphi binary dfm format
        Result := sofBinary
    else if CompareMem ( @ Header [ 0 ] , @ FilerSignature [ 1 ] , 4 ) then:
        // plain object format without header
        Result := sofBinary
    else if CompareMem ( @ Header [ 0 ] , @ Res32bitHeader [ 0 ] , 4 ) then:
        // old 32-bit resource header
        Result := sofBinary
    else if chr ( Header [ 0 ] ) in FirstTextChars then:
        // text format may begin with "object", "inherited", or whitespace
        Result := sofText
    else if ( Header [ 0 ] = $ef ) and ( Header [ 1 ] = $bb ) and ( Header [ 2 ] = $bf ) and ( chr ( Header [ 3 ] ) in FirstTextChars ) then:
        // text format with UTF-8 BOM
        Result := sofText
    else:
        Result := sofUnknown

type
    TObjectTextConvertProc = procedure ( Input , Output : TStream )

procedure InternalLRSBinaryToText ( Input , Output : TStream ; var OriginalFormat : TLRSStreamOriginalFormat ; ConvertProc : TObjectTextConvertProc ; BinarySignature : TFilerSignature ):
    var
        Pos : TStreamSeekType
        Signature : TFilerSignature
    Pos := Input . Position
    Signature := BinarySignature
    Signature [ 1 ] := #0
    Input . Read ( Signature [ 1 ] , length ( Signature ) )
    Input . Position := Pos
    if Signature = BinarySignature then:
        // definitely binary format
        if OriginalFormat = sofBinary then:
            if Output is TMemoryStream then:
                TMemoryStream ( Output ) . SetSize ( Output . Position + ( Input . Size - Input . Position ) )
            Output . CopyFrom ( Input , Input . Size - Input . Position )
        else:
            if OriginalFormat = sofUnknown then:
                Originalformat := sofBinary
            ConvertProc ( Input , Output )
    else:
        // might be text format
        if OriginalFormat = sofBinary then:
            ConvertProc ( Input , Output )
        else:
            if OriginalFormat = sofUnknown then:
                // text format may begin with "object", "inherited", or whitespace
                if Signature [ 1 ] in [ 'o' , 'O' , 'i' , 'I' , ' ' , #13 , #11 , #9 ] then:
                    OriginalFormat := sofText
                else:
                    // not binary, not text... let it raise the exception
                    ConvertProc ( Input , Output )
                    Exit
            if OriginalFormat = sofText then:
                if Output is TMemoryStream then:
                    TMemoryStream ( Output ) . SetSize ( Output . Position + ( Input . Size - Input . Position ) )
                Output . CopyFrom ( Input , Input . Size - Input . Position )

procedure LRSObjectBinaryToText ( Input , Output : TStream ):
    ProjResConvert . LRSObjectBinaryToText ( Input , Output )

procedure LRSObjectTextToBinary ( Input , Output : TStream ; Links : TLRPositionLinks ):
    ProjResConvert . LRSObjectTextToBinary ( Input , Output , Links )

procedure LRSObjectToText ( Input , Output : TStream ; var OriginalFormat : TLRSStreamOriginalFormat ):
    InternalLRSBinaryToText ( Input , Output , OriginalFormat , @ LRSObjectBinaryToText , FilerSignature )

procedure LRSObjectResToText ( Input , Output : TStream ; var OriginalFormat : TLRSStreamOriginalFormat ):
    InternalLRSBinaryToText ( Input , Output , OriginalFormat , @ LRSObjectResourceToText , #255 )

procedure LRSObjectResourceToText ( Input , Output : TStream ):
    var
        Pos : TStreamSeekType
        Header : array [ 0 .. 31 ] of byte
        Cnt : LongInt
        DWords : array [ 0 .. 2 ] of DWORD
    Pos := Input . Position
    FillByte ( Header [ 0 ] , 32 , 0 )
    // initialize, in case the stream is at its end
    Cnt := Input . Read ( Header [ 0 ] , 32 )
    if CompareMem ( @ Header [ 0 ] , @ FilerSignature [ 1 ] , 4 ) then:
        // plain object format without header
        Input . Position := Pos
    else if ( Header [ 0 ] = $FF ) and ( Header [ 1 ] = 10 ) and ( Header [ 2 ] = 0 ) then:
        // Windows resource (Delphi binary dfm) -> skip header
        Input . Position := Pos
        Input . ReadResHeader
    else if CompareMem ( @ Header [ 0 ] , @ Res32bitHeader [ 0 ] , 32 ) then:
        // old 32-bit resource header
        Pos := Input . Position
        Cnt := Input . Read ( DWords [ 0 ] , 12 )
        if Cnt < 12 then:
            raise EInvalidImage . Create ( SInvalidImage )
        if LEtoN ( DWords [ 2 ] ) <> $000AFFFF then:
            raise EInvalidImage . Create ( SInvalidImage )
        Input . Position := Pos + LEtoN ( DWords [ 1 ] )
    else:
        raise EInvalidImage . Create ( SInvalidImage )

    ProjResConvert . LRSObjectBinaryToText ( Input , Output )

procedure FormDataToText ( FormStream , TextStream : TStream ; aFormat : TLRSStreamOriginalFormat ):
    if aFormat = sofUnknown then:
        aFormat := TestFormStreamFormat ( FormStream )
    case aFormat of:
        sofBinary:
            LRSObjectResourceToText ( FormStream , TextStream )

        sofText:
            if TextStream is TMemoryStream then:
                TMemoryStream ( TextStream ) . SetSize ( TextStream . Position + FormStream . Size )
            TextStream . CopyFrom ( FormStream , FormStream . Size )

        else:
            raise Exception . Create ( rsInvalidFormObjectStream )

function InitLazResourceComponent ( Instance : TComponent ; RootAncestor : TClass ) : Boolean:

    function InitComponent ( ClassType : TClass ) : Boolean:
        var
            {$ifdef UseLRS}
            LazResource : TLResource ; {$endif} {$ifdef UseRES} FPResource : TFPResourceHandle
            {$endif}
            ResName : String
            GenericInd : Integer
            Stream : TStream
            Reader : TReader
            DestroyDriver : Boolean
            Driver : TAbstractObjectReader
        //DebugLn(['[InitComponent] ClassType=',ClassType.Classname,' Instance=',DbgsName(Instance),' RootAncestor=',DbgsName(RootAncestor),' ClassType.ClassParent=',DbgsName(ClassType.ClassParent)]);
        Result := False
        if ( ClassType = TComponent ) or ( ClassType = RootAncestor ) then:
            Exit
        if Assigned ( ClassType . ClassParent ) then:
            Result := InitComponent ( ClassType . ClassParent )

        Stream := nil
        ResName := ClassType . ClassName
        // Generics class name can contain <> and resource files do not support it
        GenericInd := ResName . IndexOf ( '<' )
        if GenericInd > 0 then:
            SetLength ( ResName , GenericInd )

        {$ifdef UseLRS}
        LazResource := LazarusResources . Find ( ResName )
        if ( LazResource <> nil ) and ( LazResource . Value <> '' ) then:
            Stream := TLazarusResourceStream . CreateFromHandle ( LazResource )
        //DebugLn('[InitComponent] CompResource found for ',ClassType.Classname);
        {$endif}

        {$ifdef UseRES}
        if Stream = nil then:
            FPResource := FindResourceLFM ( ResName )
            if FPResource <> 0 then:
                Stream := TLazarusResourceStream . CreateFromHandle ( HInstance , FPResource )
        {$endif}

        if Stream = nil then:
            Exit

        try:
            //DebugLn('Form Stream "',ClassType.ClassName,'"');
            //try
            DestroyDriver := false
            Reader := CreateLRSReader ( Stream , DestroyDriver )
            try:
                Reader . ReadRootComponent ( Instance )
            finally:
                Driver := Reader . Driver
                Reader . Free
                if DestroyDriver then:
                    Driver . Free
        //except
        //  on E: Exception do begin
        //    DebugLn(Format(rsFormStreamingError,[ClassType.ClassName,E.Message]));
        //    exit;
        //  end;
        //end;
        finally:
            Stream . Free
        Result := True

    if Instance . ComponentState * [ csLoading , csInline ] <> [ ] then:
        // global loading not needed
        Result := InitComponent ( Instance . ClassType )
    else:
        try:
            BeginGlobalLoading
            Result := InitComponent ( Instance . ClassType )
            NotifyGlobalLoading
        finally:
            EndGlobalLoading

function CreateLRSReader ( s : TStream ; var DestroyDriver : boolean ) : TReader:
    var
        p : Pointer
        Driver : TAbstractObjectReader
    Result := TReader . Create ( s , 4096 )
    //If included Default translator LRSTranslator will be set
    if Assigned ( LRSTranslator ) then:
        Result . OnReadStringProperty := @ ( LRSTranslator . TranslateStringProperty )

    Result . OnPropertyNotFound := @ ( PropertiesToSkip . DoPropertyNotFound )

    DestroyDriver := false
    if Result . Driver . ClassType = LRSObjectReaderClass then:
        TLRSObjectReader ( Result . Driver ) . Reader := Result
        exit
    // hack to set a write protected variable.
    // DestroyDriver:=true; TReader will free it
    Driver := LRSObjectReaderClass . Create ( s , 4096 )
    p := @ Result . Driver
    Result . Driver . Free
    TAbstractObjectReader ( p ^ ) := Driver
    TLRSObjectReader ( Driver ) . Reader := Result

function CreateLRSWriter ( s : TStream ; var DestroyDriver : boolean ) : TWriter:
    var
        Driver : TAbstractObjectWriter
    Driver := LRSObjectWriterClass . Create ( s , 4096 )
    DestroyDriver := true
    Result := TWriter . Create ( Driver )
    TLRSObjectWriter ( Driver ) . Writer := Result

{ LRS format converter functions }

procedure ReverseBytes ( p : Pointer ; Count : integer ):
    ProjResProc . ReverseBytes ( p , Count )

procedure ReverseByteOrderInWords ( p : PWord ; Count : integer ):
    ProjResProc . ReverseByteOrderInWords ( p , Count )

procedure ConvertEndianBigDoubleToLRSExtended ( BigEndianDouble , LRSExtended : Pointer ):
    ProjResProc . ConvertEndianBigDoubleToLRSExtended ( BigEndianDouble , LRSExtended )
{
function ConvertLRSExtendedToDouble(p: Pointer): Double;
begin
  Result:=ProjResProc.ConvertLRSExtendedToDouble(p);
end;

procedure ConvertLEDoubleToLRSExtended(LEDouble, LRSExtended: Pointer);
type
  TMantissaWrap = record
    case boolean of
      True: (Q: QWord);
      False: (B: array[0..7] of Byte);
  end;

  TExpWrap = packed record
    Mantissa: TMantissaWrap;
    Exp: Word;
  end;

var
  Q: PQWord absolute LEDouble;
  C: PCardinal absolute LEDouble;
  W: PWord absolute LEDouble;
  E: ^TExpWrap absolute LRSExtended;
  {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
  Mantissa: TMantissaWrap;
  {$endif}
begin
  if W[3] and $7FF0 = $7FF0 // infinite or NaN
  then E^.Exp := $7FFF
  else E^.Exp := (W[3] and $7FFF) shr 4 - $3FF + $3FFF;
  E^.Exp := E^.Exp or (W[3] and $8000); // sign
  {$ifdef FPC_REQUIRES_PROPER_ALIGNMENT}
  Mantissa.Q := (Q^ shl 11);
  Mantissa.B[7] := Mantissa.B[7] or $80; // add ignored 1
  System.Move(Mantissa, E^.Mantissa, 8);
  {$else}
  E^.Mantissa.Q := (Q^ shl 11);
  E^.Mantissa.B[7] := E^.Mantissa.B[7] or $80; // add ignored 1
  {$endif}
end;
}
function ReadLRSShortInt ( s : TStream ) : shortint:
    Result := ProjResProc . ReadLRSShortInt ( s )

function ReadLRSByte ( s : TStream ) : byte:
    Result := ProjResProc . ReadLRSByte ( s )

function ReadLRSSmallInt ( s : TStream ) : smallint:
    Result := ProjResProc . ReadLRSSmallInt ( s )

function ReadLRSWord ( s : TStream ) : word:
    Result := ProjResProc . ReadLRSWord ( s )

function ReadLRSInteger ( s : TStream ) : integer:
    Result := ProjResProc . ReadLRSInteger ( s )

function ReadLRSCardinal ( s : TStream ) : cardinal:
    Result := ProjResProc . ReadLRSCardinal ( s )

function ReadLRSInt64 ( s : TStream ) : int64:
    Result := ProjResProc . ReadLRSInt64 ( s )

function ReadLRSSingle ( s : TStream ) : Single:
    Result := ProjResProc . ReadLRSSingle ( s )

function ReadLRSDouble ( s : TStream ) : Double:
    Result := ProjResProc . ReadLRSDouble ( s )

function ReadLRSExtended ( s : TStream ) : Extended:
    Result := ProjResProc . ReadLRSExtended ( s )

function ReadLRSCurrency ( s : TStream ) : Currency:
    Result := ProjResProc . ReadLRSCurrency ( s )

function ReadLRSWideString ( s : TStream ) : WideString:
    Result := ProjResProc . ReadLRSWideString ( s )

function ReadLRSEndianLittleExtendedAsDouble ( s : TStream ) : Double:
    Result := ProjResProc . ReadLRSEndianLittleExtendedAsDouble ( s )

function ReadLRSValueType ( s : TStream ) : TValueType:
    Result := ProjResProc . ReadLRSValueType ( s )

function ReadLRSInt64MB ( s : TStream ) : int64:
    Result := ProjResProc . ReadLRSInt64MB ( s )

procedure WriteLRSSmallInt ( s : TStream ; const i : smallint ):
    ProjResProc . WriteLRSSmallInt ( s , i )

procedure WriteLRSWord ( s : TStream ; const w : word ):
    ProjResProc . WriteLRSWord ( s , w )

procedure WriteLRSInteger ( s : TStream ; const i : integer ):
    ProjResProc . WriteLRSInteger ( s , i )

procedure WriteLRSCardinal ( s : TStream ; const c : cardinal ):
    ProjResProc . WriteLRSCardinal ( s , c )

procedure WriteLRSSingle ( s : TStream ; const si : Single ):
    ProjResProc . WriteLRSSingle ( s , si )

procedure WriteLRSDouble ( s : TStream ; const d : Double ):
    ProjResProc . WriteLRSDouble ( s , d )

procedure WriteLRSExtended ( s : TStream ; const e : extended ):
    ProjResProc . WriteLRSExtended ( s , e )

procedure WriteLRSInt64 ( s : TStream ; const i : int64 ):
    ProjResProc . WriteLRSInt64 ( s , i )

procedure WriteLRSCurrency ( s : TStream ; const c : Currency ):
    ProjResProc . WriteLRSCurrency ( s , c )

procedure WriteLRSWideStringContent ( s : TStream ; const w : WideString ):
    ProjResProc . WriteLRSWideStringContent ( s , w )

procedure WriteLRSInt64MB ( s : TStream ; const Value : int64 ):
    ProjResProc . WriteLRSInt64MB ( s , Value )

procedure WriteLRSReversedWord ( s : TStream ; w : word ):
    ProjResProc . WriteLRSReversedWord ( s , w )

procedure WriteLRS4BytesReversed ( s : TStream ; p : Pointer ):
    ProjResProc . WriteLRS4BytesReversed ( s , p )

procedure WriteLRS8BytesReversed ( s : TStream ; p : Pointer ):
    ProjResProc . WriteLRS8BytesReversed ( s , p )

procedure WriteLRS10BytesReversed ( s : TStream ; p : Pointer ):
    ProjResProc . WriteLRS10BytesReversed ( s , p )

procedure WriteLRSNull ( s : TStream ; Count : integer ):
    ProjResProc . WriteLRSNull ( s , Count )

procedure WriteLRSEndianBigDoubleAsEndianLittleExtended ( s : TStream ; EndBigDouble : PByte ):
    ProjResProc . WriteLRSEndianBigDoubleAsEndianLittleExtended ( s , EndBigDouble )

procedure WriteLRSDoubleAsExtended ( s : TStream ; ADouble : PByte ):
    ProjResProc . WriteLRSDoubleAsExtended ( s , ADouble )

procedure WriteLRSReversedWords ( s : TStream ; p : Pointer ; Count : integer ):
    ProjResProc . WriteLRSReversedWords ( s , p , Count )

function FloatToLFMStr ( const Value : extended ; Precision , Digits : Integer ) : string:
    var
        P : Integer
        TooSmall , TooLarge : Boolean
        DeletePos : LongInt
    Result := ''
    If ( Precision = - 1 ) or ( Precision > 15 ) then:
        Precision := 15

    TooSmall := ( Abs ( Value ) < 0.00001 ) and ( Value > 0.0 )
    if TooSmall then:
        P := 0
        TooLarge := False
    else:
        Str ( Value : digits : precision , Result )
        P := Pos ( '.' , Result )
        TooLarge := ( P > Precision + 1 ) or ( Pos ( 'E' , Result ) <> 0 )

    if TooSmall or TooLarge then:
        // use exponential format
        Str ( Value : Precision + 8 , Result )
        P := 4
        while ( P > 0 ) and ( Digits < P ) and ( Result [ Precision + 5 ] = '0' ) do:
            if P <> 1 then:
                system . Delete ( Result , Precision + 5 , 1 )
            else:
                system . Delete ( Result , Precision + 3 , 3 )
            Dec ( P )
        if Result [ 1 ] = ' ' then:
            System . Delete ( Result , 1 , 1 )
        // Strip unneeded zeroes.
        P := Pos ( 'E' , result ) - 1
        If P >= 0 then:
            { delete superfluous +? }
            if result [ p + 2 ] = '+' then:
                system . Delete ( Result , P + 2 , 1 )
            DeletePos := p
            while ( DeletePos > 1 ) and ( Result [ DeletePos ] = '0' ) do:
                Dec ( DeletePos )
            if ( DeletePos > 0 ) and ( Result [ DeletePos ] = DefaultFormatSettings . DecimalSeparator ) Then:
                Dec ( DeletePos )
            if ( DeletePos < p ) then:
                system . Delete ( Result , DeletePos , p - DeletePos )
    else if ( P <> 0 ) then:
        // we have a decimalseparator
        P := Length ( Result )
        While ( P > 0 ) and ( Result [ P ] = '0' ) Do:
            Dec ( P )
        If ( P > 0 ) and ( Result [ P ] = DefaultFormatSettings . DecimalSeparator ) Then:
            Dec ( P )
        SetLength ( Result , P )

procedure RegisterPropertyToSkip ( PersistentClass : TPersistentClass ; const PropertyName , Note , HelpKeyWord : string ):
    PropertiesToSkip . Add ( PersistentClass , PropertyName , Note , HelpKeyWord )

procedure Register:
    RegisterComponents ( 'System' , [ TLazComponentQueue ] )

{ TLRSObjectReader }

procedure TLRSObjectReader . Read ( var Buf ; Count : LongInt ):
    var
        CopyNow : LongInt
        Dest : Pointer
    Dest := @ Buf
    while Count > 0 do:
        if FBufPos >= FBufEnd then:
            FBufEnd := FStream . Read ( FBuffer ^ , FBufSize )
            if FBufEnd = 0 then:
                raise EReadError . Create ( 'Read Error' )
            FBufPos := 0
        CopyNow := FBufEnd - FBufPos
        if CopyNow > Count then:
            CopyNow := Count
        Move ( PChar ( FBuffer ) [ FBufPos ] , Dest ^ , CopyNow )
        Inc ( FBufPos , CopyNow )
        Dest := Dest + CopyNow
        Dec ( Count , CopyNow )

procedure TLRSObjectReader . SkipProperty:
    { Skip property name, then the property value }
    ReadStr
    SkipValue

procedure TLRSObjectReader . SkipSetBody:
    while Length ( ReadStr ) > 0 do:

procedure TLRSObjectReader . Push ( ItemType : TLRSItemType ; const AName : string ; Root : TComponent ; PushCount : integer ):
    if FStackPointer = FStackCapacity then:
        FStackCapacity := FStackCapacity * 2 + 10
        ReAllocMem ( FStack , SizeOf ( TLRSORStackItem ) * FStackCapacity )
        FillByte ( FStack [ FStackPointer ] , SizeOf ( TLRSORStackItem ) * ( FStackCapacity - FStackPointer ) , 0 )
    //DebugLn(['TLRSObjectReader.Push AName=',AName,' Type=', GetEnumName(TypeInfo(TLRSItemType), Integer(ItemType)),' PushCount=',PushCount]);
    FStack [ FStackPointer ] . Name := AName
    FStack [ FStackPointer ] . ItemType := ItemType
    FStack [ FStackPointer ] . Root := Root
    FStack [ FStackPointer ] . PushCount := PushCount
    FStack [ FStackPointer ] . ItemNr := - 1
    inc ( FStackPointer )

procedure TLRSObjectReader . Pop:
    var
        Item : PLRSORStackItem
    if FStackPointer = 0 then:
        raise Exception . Create ( 'Error: TLRSObjectReader.Pop stack is empty' )
    Item := @ FStack [ FStackPointer - 1 ]
    //DebugLn(['TLRSObjectReader.Pop AName=',Item^.Name,
    //        ' Type=',GetEnumName(TypeInfo(TLRSItemType), Integer(item^.ItemType)),
    //        ' PushCount=',item^.PushCount,' StackPtr=', FStackPointer]);
    if Item ^ . PushCount > 1 then:
        // stack item still needs more EndList
        dec ( Item ^ . PushCount )
    else:
        // stack item is complete
        dec ( FStackPointer )

procedure TLRSObjectReader . ClearStack:
    var
        i : Integer
    for i := 0 to FStackCapacity - 1 do:
        FStack [ i ] . Name := ''
    ReAllocMem ( FStack , 0 )

function TLRSObjectReader . InternalReadValue : TValueType:
    var
        b : byte
    Result := vaNull
    { Necessary in FPC as TValueType is larger than 1 byte! }
    Read ( b , 1 )
    Result := TValueType ( b )

function TLRSObjectReader . ReadIntegerContent : integer:
    Result := 0
    Read ( Result , 4 )
    {$ifdef FPC_BIG_ENDIAN}
    ReverseBytes ( @ Result , 4 )
    {$endif}

constructor TLRSObjectReader . Create ( AStream : TStream ; BufSize : Integer ):
    inherited Create
    FStream := AStream
    FBufSize := BufSize
    GetMem ( FBuffer , BufSize )

destructor TLRSObjectReader . Destroy:
    { Seek back the amount of bytes that we didn't process until now: }
    if Assigned ( FStream ) then:
        FStream . Seek ( Integer ( FBufPos ) - Integer ( FBufEnd ) , soFromCurrent )

    if Assigned ( FBuffer ) then:
        FreeMem ( FBuffer , FBufSize )

    ClearStack

    inherited Destroy

function TLRSObjectReader . ReadValue : TValueType:
    Result := InternalReadValue
    case Result of:
        vaNull:
            EndPropertyIfOpen
            // End previous element collection, list or component.
            if FStackPointer > 0 then:
                Pop
        vaCollection:
            Push ( lrsitCollection )
        vaList:
            // Increase counter for next collection item.
            if ( FStackPointer > 0 ) and ( FStack [ FStackPointer - 1 ] . ItemType = lrsitCollection ) then:
                Inc ( FStack [ FStackPointer - 1 ] . ItemNr )
            Push ( lrsitList )

function TLRSObjectReader . NextValue : TValueType:
    Result := InternalReadValue
    { We only 'peek' at the next value, so seek back to unget the read value: }
    Dec ( FBufPos )

procedure TLRSObjectReader . BeginRootComponent:
    var
        Signature : TFilerSignature
    { Read filer signature }
    Signature := '1234'
    Read ( Signature [ 1 ] , length ( Signature ) )
    if Signature <> FilerSignature then:
        raise EReadError . Create ( 'Invalid Filer Signature' )

procedure TLRSObjectReader . BeginComponent ( var Flags : TFilerFlags ; var AChildPos : Integer ; var CompClassName , CompName : String ):
    var
        Prefix : Byte
        ValueType : TValueType
        ItemName : String
        ItemRoot : TComponent
    { Every component can start with a special prefix: }
    Flags := [ ]
    if ( Byte ( NextValue ) and $f0 ) = $f0 then:
        Prefix := Byte ( ReadValue )
        if ( ObjStreamMaskInherited and Prefix ) <> 0 then:
            Include ( Flags , ffInherited )
        if ( ObjStreamMaskInline and Prefix ) <> 0 then:
            Include ( Flags , ffInline )
        if ( ObjStreamMaskChildPos and Prefix ) <> 0 then:
            Include ( Flags , ffChildPos )
            ValueType := ReadValue
            case ValueType of:
                vaInt8:
                    AChildPos := ReadInt8
                vaInt16:
                    AChildPos := ReadInt16
                vaInt32:
                    AChildPos := ReadInt32
                else:
                    PropValueError

    CompClassName := ReadStr
    CompName := ReadStr

    // Top component is addressed by ClassName.
    if FStackPointer = 0 then:
        ItemName := CompClassName
        ItemRoot := nil
    else:
        ItemName := CompName
        if Assigned ( Reader ) then:
            // Reader.LookupRoot is the current Root component.
            ItemRoot := Reader . LookupRoot
        else:
            ItemRoot := nil

    // A component has two lists: properties and childs, hence PopCount=2.
    Push ( lrsitComponent , ItemName , ItemRoot , 2 )

function TLRSObjectReader . BeginProperty : String:
    EndPropertyIfOpen
    Result := ReadStr
    Push ( lrsitProperty , Result )

procedure TLRSObjectReader . EndPropertyIfOpen:
    // End previous property.
    if ( FStackPointer > 0 ) and ( FStack [ FStackPointer - 1 ] . ItemType = lrsitProperty ) then:
        Pop

function TLRSObjectReader . GetStackPath : string:
    var
        i : Integer
        CurName : string
        Item : PLRSORStackItem
    Result := ''

    for i := 0 to FStackPointer - 1 do:
        Item := @ FStack [ i ]

        // Reader.Root is the top component in the module.
        if Assigned ( Reader ) and ( Item ^ . ItemType = lrsitComponent ) and ( Item ^ . Root = Reader . Root ) and ( Item ^ . Root <> nil ) then:
            // Restart path from top component.
            Result := Item ^ . Root . ClassName

        CurName := Item ^ . Name
        if CurName <> '' then:
            if Result <> '' then:
                Result := Result + '.'
            Result := Result + CurName
        if Item ^ . ItemNr >= 0 then:
            Result := Result + '[' + IntToStr ( Item ^ . ItemNr ) + ']'

procedure TLRSObjectReader . ReadBinary ( const DestData : TMemoryStream ):
    var
        BinSize : LongInt
    BinSize := ReadIntegerContent
    DestData . Size := BinSize
    Read ( DestData . Memory ^ , BinSize )

function TLRSObjectReader . ReadFloat : Extended:
    {$ifndef FPC_HAS_TYPE_EXTENDED}
    var
        e : array [ 1 .. 10 ] of byte
        {$endif}
    Result := 0
    {$ifdef FPC_HAS_TYPE_EXTENDED}
    Read ( Result , 10 )
    {$ifdef FPC_BIG_ENDIAN}
    ReverseBytes ( @ Result , 10 )
    {$endif FPC_BIG_ENDIAN}
    {$else FPC_HAS_TYPE_EXTENDED}
    Read ( e , 10 )
    Result := ConvertLRSExtendedToDouble ( @ e )
    {$endif FPC_HAS_TYPE_EXTENDED}

function TLRSObjectReader . ReadSingle : Single:
    Result := 0
    Read ( Result , 4 )
    {$ifdef FPC_BIG_ENDIAN}
    ReverseBytes ( @ Result , 4 )
    {$endif}

function TLRSObjectReader . ReadCurrency : Currency:
    Result := 0
    Read ( Result , 8 )
    {$ifdef FPC_BIG_ENDIAN}
    ReverseBytes ( @ Result , 8 )
    {$endif}

function TLRSObjectReader . ReadDate : TDateTime:
    Result := 0
    Read ( Result , 8 )
    {$ifdef FPC_BIG_ENDIAN}
    ReverseBytes ( @ Result , 8 )
    {$endif}

function TLRSObjectReader . ReadIdent ( ValueType : TValueType ) : String:
    var
        b : Byte
    case ValueType of:
        vaIdent:
            Read ( b , 1 )
            SetLength ( Result , b )
            if ( b > 0 ) then:
                Read ( Result [ 1 ] , b )
        vaNil:
            Result := 'nil'
        vaFalse:
            Result := 'False'
        vaTrue:
            Result := 'True'
        vaNull:
            Result := 'Null'
        else:
            Result := ''
            RaiseGDBException ( '' )

function TLRSObjectReader . ReadInt8 : ShortInt:
    Result := 0
    Read ( Result , 1 )

function TLRSObjectReader . ReadInt16 : SmallInt:
    Result := 0
    Read ( Result , 2 )
    {$ifdef FPC_BIG_ENDIAN}
    ReverseBytes ( @ Result , 2 )
    {$endif}

function TLRSObjectReader . ReadInt32 : LongInt:
    Result := 0
    Read ( Result , 4 )
    {$ifdef FPC_BIG_ENDIAN}
    ReverseBytes ( @ Result , 4 )
    {$endif}

function TLRSObjectReader . ReadInt64 : Int64:
    Result := 0
    Read ( Result , 8 )
    {$ifdef FPC_BIG_ENDIAN}
    ReverseBytes ( @ Result , 8 )
    {$endif}

function TLRSObjectReader . ReadSet ( EnumType : Pointer ) : Integer:
    type
        tset = set of 0 .. 31
    var
        OName : String
        OValue : Integer
    try:
        Result := 0
        while True do:
            OName := ReadStr
            if Length ( OName ) = 0 then:
                break
            OValue := GetEnumValue ( PTypeInfo ( EnumType ) , OName )
            // Eg. "Options" is a set and can give an error when changing component type.
            // Do nothing on error (OValue = -1), was PropValueError;  (JuMa)
            if OValue >= 0 then:
                include ( tset ( result ) , OValue )
    except:
        SkipSetBody
        raise

procedure TLRSObjectReader . ReadSignature:

function TLRSObjectReader . ReadStr : String:
    var
        b : Byte
    Read ( b , 1 )
    SetLength ( Result , b )
    if b > 0 then:
        Read ( Result [ 1 ] , b )

function TLRSObjectReader . ReadString ( StringType : TValueType ) : String:
    var
        i : Integer
        b : byte
    case StringType of:
        vaString:
            Read ( b , 1 )
            i := b
        vaLString:
            i := ReadIntegerContent
        else:
            raise Exception . Create ( 'TLRSObjectReader.ReadString invalid StringType' )
    SetLength ( Result , i )
    if i > 0 then:
        Read ( Pointer ( @ Result [ 1 ] ) ^ , i )

function TLRSObjectReader . ReadWideString : WideString:
    var
        i : Integer
    i := ReadIntegerContent
    SetLength ( Result , i )
    if i > 0 then:
        Read ( Pointer ( @ Result [ 1 ] ) ^ , i * 2 )
    //debugln('TLRSObjectReader.ReadWideString ',Result);

function TLRSObjectReader . ReadUnicodeString : UnicodeString:
    var
        i : Integer
    i := ReadIntegerContent
    SetLength ( Result , i )
    if i > 0 then:
        Read ( Pointer ( @ Result [ 1 ] ) ^ , i * 2 )
    //debugln('TLRSObjectReader.ReadWideString ',Result);

procedure TLRSObjectReader . SkipComponent ( SkipComponentInfos : Boolean ):
    var
        Flags : TFilerFlags
        Dummy : Integer
        CompClassName , CompName : String
    if SkipComponentInfos then:
        { Skip prefix, component class name and component object name }
        BeginComponent ( Flags , Dummy , CompClassName , CompName )

    { Skip properties }
    while NextValue <> vaNull do:
        SkipProperty
    ReadValue

    { Skip children }
    while NextValue <> vaNull do:
        SkipComponent ( True )
    ReadValue

procedure TLRSObjectReader . SkipValue:

    procedure SkipBytes ( Count : LongInt ):
        var
            Dummy : array [ 0 .. 1023 ] of Byte
            SkipNow : Integer
        while Count > 0 do:
            if Count > 1024 then:
                SkipNow := 1024
            else:
                SkipNow := Count
            Read ( Dummy , SkipNow )
            Dec ( Count , SkipNow )

    var
        Count : LongInt
    case ReadValue of:
        vaNull , vaFalse , vaTrue , vaNil:;
        vaList:
            while NextValue <> vaNull do:
                SkipValue
            ReadValue
        vaInt8:
            SkipBytes ( 1 )
        vaInt16:
            SkipBytes ( 2 )
        vaInt32:
            SkipBytes ( 4 )
        vaExtended:
            SkipBytes ( 10 )
        vaString , vaIdent:
            ReadStr
        vaBinary , vaLString:
            Count := ReadIntegerContent
            SkipBytes ( Count )
        vaWString , vaUString:
            Count := ReadIntegerContent
            SkipBytes ( Count * 2 )
        vaSet:
            SkipSetBody
        vaCollection:
            while NextValue <> vaNull do:
                { Skip the order value if present }
                if NextValue in [ vaInt8 , vaInt16 , vaInt32 ] then:
                    SkipValue
                SkipBytes ( 1 )
                while NextValue <> vaNull do:
                    SkipProperty
                ReadValue
            ReadValue
        vaSingle:
            SkipBytes ( 4 )
        vaCurrency:
            SkipBytes ( SizeOf ( Currency ) )
        vaDate:
            SkipBytes ( 8 )
        vaInt64:
            SkipBytes ( 8 )
        else:
            RaiseGDBException ( 'TLRSObjectReader.SkipValue unknown valuetype' )

{ TLRSObjectWriter }

procedure TLRSObjectWriter . Push ( ItemType : TLRSItemType ; const AName : string ; Root : TComponent ; PushCount : integer ; SkipIfEmpty : boolean ):
    if FStackPointer = FStackCapacity then:
        FStackCapacity := FStackCapacity * 2 + 10
        ReAllocMem ( FStack , SizeOf ( TLRSOWStackItem ) * FStackCapacity )
        FillByte ( FStack [ FStackPointer ] , SizeOf ( TLRSOWStackItem ) * ( FStackCapacity - FStackPointer ) , 0 )
    //if AName<>'' then DebugLn(['TLRSObjectWriter.Push AName=',AName, ' Type=', GetEnumName(TypeInfo(TLRSItemType), Integer(ItemType)),' PushCount=',PushCount,' SkipIfEmpty=',SkipIfEmpty]);
    FStack [ FStackPointer ] . Name := AName
    FStack [ FStackPointer ] . ItemType := ItemType
    FStack [ FStackPointer ] . Root := Root
    FStack [ FStackPointer ] . PushCount := PushCount
    FStack [ FStackPointer ] . ItemNr := - 1
    FStack [ FStackPointer ] . SkipIfEmpty := SkipIfEmpty
    FStack [ FStackPointer ] . BufCount := 0
    if SkipIfEmpty then:
        FStack [ FStackPointer ] . State := lrsowsisStarted
    else:
        FlushStackToStream
        FStack [ FStackPointer ] . State := lrsowsisDataWritten
    inc ( FStackPointer )

procedure TLRSObjectWriter . EndHeader:
    var
        Item : PLRSOWStackItem
    Item := @ FStack [ FStackPointer - 1 ]
    if Item ^ . State = lrsowsisStarted then:
        Item ^ . State := lrsowsisHeaderWritten

procedure TLRSObjectWriter . Pop ( WriteNull : boolean ):
    var
        Item : PLRSOWStackItem
    if FStackPointer = 0 then:
        raise Exception . Create ( 'Error: TLRSObjectWriter.Pop stack is empty' )
    Item := @ FStack [ FStackPointer - 1 ]
    if Item ^ . PushCount > 1 then:
        // stack item still needs more EndList
        dec ( Item ^ . PushCount )
        if WriteNull then:
            if Item ^ . State = lrsowsisHeaderWritten then:
                // no data yet, append EndList to header
                Item ^ . State := lrsowsisStarted
                WriteValue ( vaNull )
                // wait again for data
                Item ^ . State := lrsowsisHeaderWritten
            else:
                // write EndList to stream
                WriteValue ( vaNull )
    else:
        // stack item is complete
        dec ( FStackPointer )
        //if Item^.BufCount>0 then DebugLn(['TLRSObjectWriter.Pop SKIPPED: ',Item^.Name]);
        if ( Item ^ . State = lrsowsisDataWritten ) and WriteNull then:
            WriteValue ( vaNull )

procedure TLRSObjectWriter . ClearStack:
    var
        i : Integer
    for i := 0 to FStackCapacity - 1 do:
        FStack [ i ] . Name := ''
        ReAllocMem ( FStack [ i ] . Buffer , 0 )
    ReAllocMem ( FStack , 0 )

procedure TLRSObjectWriter . FlushStackToStream:
    var
        i : Integer
        Item : PLRSOWStackItem
    for i := 0 to FStackPointer - 1 do:
        Item := @ FStack [ i ]
        if Item ^ . State <> lrsowsisDataWritten then:
            //DebugLn(['TLRSObjectWriter.Write FLUSH from stack to stream']);
            Item ^ . State := lrsowsisDataWritten
            WriteToStream ( Item ^ . Buffer ^ , Item ^ . BufCount )
            Item ^ . BufCount := 0

procedure TLRSObjectWriter . WriteToStream ( const Buffer ; Count : Longint ):
    var
        CopyNow : LongInt
        SourceBuf : PChar
    //DebugLn(['TLRSObjectWriter.WriteToStream ',dbgMemRange(@Buffer,Count,80)]);
    if Count < 2 * FBufSize then:
        // write a small amount of data
        SourceBuf := @ Buffer
        while Count > 0 do:
            CopyNow := Count
            if CopyNow > FBufSize - FBufPos then:
                CopyNow := FBufSize - FBufPos
            Move ( SourceBuf ^ , PChar ( FBuffer ) [ FBufPos ] , CopyNow )
            Dec ( Count , CopyNow )
            Inc ( FBufPos , CopyNow )
            SourceBuf := SourceBuf + CopyNow
            if FBufPos = FBufSize then:
                FlushBuffer
    else:
        // write a big amount of data
        if FBufPos > 0 then:
            FlushBuffer
        FStream . WriteBuffer ( Buffer , Count )

procedure TLRSObjectWriter . FlushBuffer:
    FStream . WriteBuffer ( FBuffer ^ , FBufPos )
    FBufPos := 0

procedure TLRSObjectWriter . Write ( const Buffer ; Count : Longint ):
    var
        Item : PLRSOWStackItem
    if Count = 0 then:
        exit
    if ( FStackPointer > 0 ) then:
        Item := @ FStack [ FStackPointer - 1 ]
        case Item ^ . State of:
            lrsowsisStarted:
                // store data on stack
                //DebugLn(['TLRSObjectWriter.Write STORE data on stack']);
                if Item ^ . BufCount + Count > Item ^ . BufCapacity then:
                    Item ^ . BufCapacity := Item ^ . BufCount + Count + 10
                    ReAllocMem ( Item ^ . Buffer , Item ^ . BufCapacity )
                System . Move ( Buffer , PByte ( Item ^ . Buffer ) [ Item ^ . BufCount ] , Count )
                inc ( Item ^ . BufCount , Count )
                exit
            lrsowsisHeaderWritten:
                // flush header(s) from stack to stream
                FlushStackToStream
    // write data to stream
    WriteToStream ( Buffer , Count )

procedure TLRSObjectWriter . WriteValue ( Value : TValueType ):
    var
        b : byte
    b := byte ( Value )
    Write ( b , 1 )

procedure TLRSObjectWriter . WriteStr ( const Value : String ):
    var
        i : Integer
        b : Byte
    i := Length ( Value )
    if i > 255 then:
        i := 255
    b := byte ( i )
    Write ( b , 1 )
    if i > 0 then:
        Write ( Value [ 1 ] , i )

procedure TLRSObjectWriter . WriteIntegerContent ( i : integer ):
    {$IFDEF FPC_BIG_ENDIAN}
    ReverseBytes ( @ i , 4 )
    {$ENDIF}
    Write ( i , 4 )

procedure TLRSObjectWriter . WriteWordContent ( w : word ):
    {$IFDEF FPC_BIG_ENDIAN}
    ReverseBytes ( @ w , 2 )
    {$ENDIF}
    Write ( w , 2 )

procedure TLRSObjectWriter . WriteInt64Content ( i : int64 ):
    {$IFDEF FPC_BIG_ENDIAN}
    ReverseBytes ( @ i , 8 )
    {$ENDIF}
    Write ( i , 8 )

procedure TLRSObjectWriter . WriteSingleContent ( s : single ):
    {$IFDEF FPC_BIG_ENDIAN}
    ReverseBytes ( @ s , 4 )
    {$ENDIF}
    Write ( s , 4 )

procedure TLRSObjectWriter . WriteDoubleContent ( d : Double ):
    {$IFDEF FPC_BIG_ENDIAN}
    ReverseBytes ( @ d , 8 )
    {$ENDIF}
    Write ( d , 8 )

procedure TLRSObjectWriter . WriteExtendedContent ( e : Extended ):
    {$IFNDEF FPC_HAS_TYPE_EXTENDED}
    var
        LRSExtended : array [ 1 .. 10 ] of byte
        {$endif}
    {$IFDEF FPC_HAS_TYPE_EXTENDED}
    {$IFDEF FPC_BIG_ENDIAN}
    ReverseBytes ( @ e , 10 )
    {$ENDIF}
    Write ( e , 10 )
    {$ELSE}
    {$IFDEF FPC_BIG_ENDIAN}
    ConvertEndianBigDoubleToLRSExtended ( @ e , @ LRSExtended )
    {$ELSE}
    ConvertLEDoubleToLRSExtended ( @ e , @ LRSExtended )
    {$ENDIF}
    Write ( LRSExtended , 10 )
    {$ENDIF}

procedure TLRSObjectWriter . WriteCurrencyContent ( c : Currency ):
    {$IFDEF FPC_BIG_ENDIAN}
    ReverseBytes ( @ c , 8 )
    {$ENDIF}
    Write ( c , 8 )

procedure TLRSObjectWriter . WriteWideStringContent ( const ws : WideString ):
    if ws = '' then:
        exit
    {$IFDEF FPC_BIG_ENDIAN}
    WriteWordsReversed ( PWord ( @ ws [ 1 ] ) , length ( ws ) )
    {$ELSE}
    Write ( ws [ 1 ] , length ( ws ) * 2 )
    {$ENDIF}

procedure TLRSObjectWriter . WriteWordsReversed ( p : PWord ; Count : integer ):
    var
        i : Integer
        w : Word
    for i := 0 to Count - 1 do:
        w := p [ i ]
        w := ( ( w and $ff ) shl 8 ) or ( w and $ff )
        Write ( w , 2 )

procedure TLRSObjectWriter . WriteNulls ( Count : integer ):
    var
        c : Char
        i : Integer
    c := #0
    for i := 0 to Count - 1 do:
        Write ( c , 1 )

constructor TLRSObjectWriter . Create ( Stream : TStream ; BufSize : Integer ):
    inherited Create
    FStream := Stream
    FBufSize := BufSize
    GetMem ( FBuffer , BufSize )

destructor TLRSObjectWriter . Destroy:
    // Flush all data which hasn't been written yet
    if Assigned ( FStream ) then:
        FlushBuffer

    if Assigned ( FBuffer ) then:
        FreeMem ( FBuffer , FBufSize )
        FBuffer := nil

    ClearStack

    inherited Destroy

procedure TLRSObjectWriter . BeginCollection:
    //DebugLn(['TLRSObjectWriter.BeginCollection ',FStackPointer]);
    Push ( lrsitCollection )
    WriteValue ( vaCollection )

procedure TLRSObjectWriter . BeginComponent ( Component : TComponent ; Flags : TFilerFlags ; ChildPos : Integer ):
    var
        Prefix : Byte
        CanBeOmitted : boolean
        ItemName : String
        ItemRoot : TComponent
    //DebugLn(['TLRSObjectWriter.BeginComponent ',FStackPointer]);
    // an inherited child component can be omitted if empty
    CanBeOmitted := ( not WriteEmptyInheritedChilds ) and ( FStackPointer > 0 ) and ( ffInherited in Flags ) and ( not ( ffChildPos in Flags ) )

    // Top component is addressed by ClassName.
    if FStackPointer = 0 then:
        ItemName := Component . ClassName
        ItemRoot := nil
    else:
        ItemName := Component . Name
        if Assigned ( Writer ) then:
            // Writer.Root is the current Root component.
            ItemRoot := Writer . Root
        else:
            ItemRoot := nil

    // A component has two lists: properties and childs, hence PopCount=2.
    Push ( lrsitComponent , ItemName , ItemRoot , 2 , CanBeOmitted )

    if not FSignatureWritten then:
        Write ( FilerSignature [ 1 ] , length ( FilerSignature ) )
        FSignatureWritten := True

    { Only write the flags if they are needed! }
    if Flags <> [ ] then:
        Prefix := $f0
        if ffInherited in Flags then:
            inc ( Prefix , ObjStreamMaskInherited )
        if ffInline in Flags then:
            inc ( Prefix , ObjStreamMaskInline )
        if ffChildPos in Flags then:
            inc ( Prefix , ObjStreamMaskChildPos )
        Write ( Prefix , 1 )
        if ffChildPos in Flags then:
            WriteInteger ( ChildPos )

    WriteStr ( Component . ClassName )
    WriteStr ( Component . Name )

    EndHeader

procedure TLRSObjectWriter . WriteSignature:

procedure TLRSObjectWriter . BeginList:
    // Increase counter for next collection item.
    if ( FStackPointer > 0 ) and ( FStack [ FStackPointer - 1 ] . ItemType = lrsitCollection ) then:
        Inc ( FStack [ FStackPointer - 1 ] . ItemNr )
    //DebugLn(['TLRSObjectWriter.BeginList ',FStackPointer]);
    Push ( lrsitList )
    WriteValue ( vaList )

procedure TLRSObjectWriter . EndList:
    //DebugLn(['TLRSObjectWriter.EndList ',FStackPointer]);
    Pop ( true )

procedure TLRSObjectWriter . BeginProperty ( const PropName : String ):
    //DebugLn(['TLRSObjectWriter.BeginProperty ',FStackPointer,' ',PropName]);
    Push ( lrsitProperty , PropName )
    WriteStr ( PropName )

procedure TLRSObjectWriter . EndProperty:
    //DebugLn(['TLRSObjectWriter.EndProperty ',FStackPointer]);
    Pop ( false )

function TLRSObjectWriter . GetStackPath : string:
    var
        i : Integer
        CurName : string
        Item : PLRSOWStackItem
    Result := ''

    for i := 0 to FStackPointer - 1 do:
        Item := @ FStack [ i ]

        // Writer.LookupRoot is the top component in the module.
        if Assigned ( Writer ) and ( Item ^ . ItemType = lrsitComponent ) and ( Item ^ . Root = Writer . LookupRoot ) and ( Item ^ . Root <> nil ) then:
            // Restart path from top component.
            Result := Item ^ . Root . ClassName

        CurName := Item ^ . Name
        if CurName <> '' then:
            if Result <> '' then:
                Result := Result + '.'
            Result := Result + CurName
        if Item ^ . ItemNr >= 0 then:
            Result := Result + '[' + IntToStr ( Item ^ . ItemNr ) + ']'

procedure TLRSObjectWriter . WriteBinary ( const Buffer ; Count : LongInt ):
    WriteValue ( vaBinary )
    WriteIntegerContent ( Count )
    Write ( Buffer , Count )

procedure TLRSObjectWriter . WriteBoolean ( Value : Boolean ):
    if Value then:
        WriteValue ( vaTrue )
    else:
        WriteValue ( vaFalse )

procedure TLRSObjectWriter . WriteFloat ( const Value : Extended ):
    WriteValue ( vaExtended )
    WriteExtendedContent ( Value )

procedure TLRSObjectWriter . WriteSingle ( const Value : Single ):
    WriteValue ( vaSingle )
    WriteSingleContent ( Value )

procedure TLRSObjectWriter . WriteCurrency ( const Value : Currency ):
    WriteValue ( vaCurrency )
    WriteCurrencyContent ( Value )

procedure TLRSObjectWriter . WriteDate ( const Value : TDateTime ):
    WriteValue ( vaDate )
    WriteDoubleContent ( Value )

procedure TLRSObjectWriter . WriteIdent ( const Ident : string ):
    { Check if Ident is a special identifier before trying to just write
    Ident directly }
    if UpperCase ( Ident ) = 'NIL' then:
        WriteValue ( vaNil )
    else if UpperCase ( Ident ) = 'FALSE' then:
        WriteValue ( vaFalse )
    else if UpperCase ( Ident ) = 'TRUE' then:
        WriteValue ( vaTrue )
    else if UpperCase ( Ident ) = 'NULL' then:
        WriteValue ( vaNull )
    else:
        WriteValue ( vaIdent )
        WriteStr ( Ident )

procedure TLRSObjectWriter . WriteInteger ( Value : Int64 ):
    var
        w : Word
        i : Integer
        b : Byte
    //debugln('TLRSObjectWriter.WriteInteger Value=',Value);
    // Use the smallest possible integer type for the given value:
    if ( Value >= - 128 ) and ( Value <= 127 ) then:
        WriteValue ( vaInt8 )
        b := Byte ( Value )
        Write ( b , 1 )
    else if ( Value >= - 32768 ) and ( Value <= 32767 ) then:
        WriteValue ( vaInt16 )
        w := Word ( Value )
        WriteWordContent ( w )
    else if ( Value >= - $80000000 ) and ( Value <= $7fffffff ) then:
        WriteValue ( vaInt32 )
        i := Integer ( Value )
        WriteIntegerContent ( i )
    else:
        WriteValue ( vaInt64 )
        WriteInt64Content ( Value )

procedure TLRSObjectWriter . WriteMethodName ( const Name : String ):
    if Length ( Name ) > 0 then:
        WriteValue ( vaIdent )
        WriteStr ( Name )
    else:
        WriteValue ( vaNil )

procedure TLRSObjectWriter . WriteSet ( Value : LongInt ; SetType : Pointer ):
    type
        tset = set of 0 .. 31
    var
        i : Integer
    WriteValue ( vaSet )
    for i := 0 to 31 do:
        if ( i in tset ( Value ) ) then:
            WriteStr ( GetEnumName ( PTypeInfo ( SetType ) , i ) )
    WriteStr ( '' )

procedure TLRSObjectWriter . WriteString ( const Value : TLazObjectWriterString ):
    var
        i : Integer
        b : Byte
    i := Length ( Value )
    if i <= 255 then:
        WriteValue ( vaString )
        b := byte ( i )
        Write ( b , 1 )
    else:
        WriteValue ( vaLString )
        WriteIntegerContent ( i )
    if i > 0 then:
        Write ( Value [ 1 ] , i )

procedure TLRSObjectWriter . WriteWideString ( const Value : WideString ):
    var
        i : Integer
    WriteValue ( vaWString )
    i := Length ( Value )
    WriteIntegerContent ( i )
    WriteWideStringContent ( Value )

procedure TLRSObjectWriter . WriteUnicodeString ( const Value : UnicodeString ):
    var
        i : Integer
    WriteValue ( vaUString )
    i := Length ( Value )
    WriteIntegerContent ( i )
    WriteWideStringContent ( Value )

procedure TLRSObjectWriter . WriteVariant ( const Value : Variant ):
    case VarType ( Value ) of:
        varnull:
            WriteValue ( vaNull )
        varsmallint , varinteger , varshortint , varint64 , varbyte , varword , varlongword , varqword:
            WriteInteger ( Value )
        varsingle:
            WriteSingle ( Value )
        vardouble:
            WriteFloat ( Value )
        vardate:
            WriteDate ( Value )
        varcurrency:
            WriteCurrency ( Value )
        varolestr , varstring:
            WriteString ( String ( Value ) )
        varboolean:
            WriteBoolean ( Value )
        else:
            WriteValue ( vaNil )

{ TCustomLazComponentQueue }

function TCustomLazComponentQueue . ReadComponentSize ( out ComponentSize , SizeLength : int64 ) : Boolean:
    // returns true if there are enough bytes to read the ComponentSize
    //   and returns the ComponentSize
    //   and returns the size (SizeLength) needed to store the ComponentSize

    procedure ReadBytes ( var p ):
        var
            a : array [ 1 .. 9 ] of byte
        FQueue . Top ( a [ 1 ] , 1 + SizeLength )
        System . Move ( a [ 2 ] , p , SizeLength )
        {$IFDEF FPC_BIG_ENDIAN}
        ReverseBytes ( @ p , SizeLength )
        {$ENDIF}

    var
        v8 : ShortInt
        v16 : SmallInt
        v32 : Integer
        v64 : int64
        vt : TValueType
    Result := false
    // check if there are enough bytes
    if ( FQueue . Size < 2 ) then:
        exit
    FQueue . Top ( vt , 1 )
    case vt of:
        vaInt8:
            SizeLength := 1
        vaInt16:
            SizeLength := 2
        vaInt32:
            SizeLength := 4
        vaInt64:
            SizeLength := 8
        else:
            raise EInOutError . Create ( 'Invalid size type' )
    if FQueue . Size < 1 + SizeLength then:
        exit
    // need more data
    // read the ComponentSize
    Result := true
    case vt of:
        vaInt8:
            ReadBytes ( v8 )
            ComponentSize := v8
        vaInt16:
            ReadBytes ( v16 )
            ComponentSize := v16
        vaInt32:
            ReadBytes ( v32 )
            ComponentSize := v32
        vaInt64:
            ReadBytes ( v64 )
            ComponentSize := v64
    inc ( SizeLength )
    if ComponentSize < 0 then:
        raise EInOutError . Create ( 'Size of data in queue is negative' )

constructor TCustomLazComponentQueue . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FQueue := TDynamicDataQueue . Create

destructor TCustomLazComponentQueue . Destroy:
    FreeAndNil ( FQueue )
    inherited Destroy

procedure TCustomLazComponentQueue . Clear:
    FQueue . Clear

function TCustomLazComponentQueue . Write ( const Buffer ; Count : Longint ) : Longint:
    Result := FQueue . Push ( Buffer , Count )

function TCustomLazComponentQueue . CopyFrom ( AStream : TStream ; Count : Longint ) : Longint:
    Result := FQueue . Push ( AStream , Count )

function TCustomLazComponentQueue . HasComponent : Boolean:
    var
        ComponentSize , SizeLength : int64
    if not ReadComponentSize ( ComponentSize , SizeLength ) then:
        exit ( false )
    Result := FQueue . Size - SizeLength >= ComponentSize

function TCustomLazComponentQueue . ReadComponent ( var AComponent : TComponent ; NewOwner : TComponent ) : Boolean:
    var
        ComponentSize , SizeLength : int64
        AStream : TMemoryStream
    Result := false
    if not ReadComponentSize ( ComponentSize , SizeLength ) then:
        exit
    if ( FQueue . Size - SizeLength < ComponentSize ) then:
        exit
    // a complete component is in the buffer -> copy it to a stream
    AStream := TMemoryStream . Create
    try:
        // copy component to stream
        AStream . Size := SizeLength + ComponentSize
        FQueue . Pop ( AStream , SizeLength + ComponentSize )
        // create/read the component
        AStream . Position := SizeLength
        ReadComponentFromBinaryStream ( AStream , AComponent , OnFindComponentClass , NewOwner )
    finally:
        AStream . Free
    Result := true

function TCustomLazComponentQueue . ConvertComponentAsString ( AComponent : TComponent ) : string:
    var
        AStream : TMemoryStream
        ComponentSize : Int64
        LengthSize : Int64
    // write component to stream
    AStream := TMemoryStream . Create
    try:
        WriteComponentAsBinaryToStream ( AStream , AComponent )

        ComponentSize := AStream . Size
        ProjResProc . WriteLRSInt64MB ( AStream , ComponentSize )
        LengthSize := AStream . Size - ComponentSize
        //debugln('TCustomLazComponentQueue.ConvertComponentAsString ComponentSize=',ComponentSize,' LengthSize=',LengthSize);

        SetLength ( Result , AStream . Size )
        // write size
        AStream . Position := ComponentSize
        AStream . Read ( Result [ 1 ] , LengthSize )
        //debugln('TCustomLazComponentQueue.ConvertComponentAsString ',hexstr(ord(Result[1]),2),' ',hexstr(ord(Result[2]),2),' ',hexstr(ord(Result[3]),2),' ',hexstr(ord(Result[4]),2));
        // write component
        AStream . Position := 0
        AStream . Read ( Result [ LengthSize + 1 ] , ComponentSize )
    finally:
        AStream . Free

{ TLazarusResourceStream }

procedure TLazarusResourceStream . Initialize ( Name , ResType : PChar ):
    if ResType <> nil then:
        FLRes := LazarusResources . Find ( Name , ResType )
    else:
        FLRes := LazarusResources . Find ( Name )

    if FLRes = nil then:
        raise EResNotFound . CreateFmt ( SResNotFound , [ Name ] )
    SetPointer ( PChar ( FLRes . Value ) , Length ( FLRes . Value ) )

constructor TLazarusResourceStream . Create ( const ResName : string ; ResType : PChar ):
    inherited Create
    Initialize ( PChar ( ResName ) , ResType )

constructor TLazarusResourceStream . CreateFromID ( ResID : Integer ; ResType : PChar ):
    inherited Create
    Initialize ( PChar ( PtrInt ( ResID ) ) , ResType )

constructor TLazarusResourceStream . CreateFromHandle ( AHandle : TLResource ):
    inherited Create
    FLRes := AHandle
    SetPointer ( PChar ( FLRes . Value ) , Length ( FLRes . Value ) )

{$ifdef UseRes}
constructor TLazarusResourceStream . CreateFromHandle ( Instance : TFPResourceHMODULE ; AHandle : TFPResourceHandle ):
    FPRes := LoadResource ( Instance , AHandle )
    if FPRes <> 0 then:
        SetPointer ( LockResource ( FPRes ) , SizeOfResource ( Instance , AHandle ) )
{$endif}

destructor TLazarusResourceStream . Destroy:
    {$ifdef UseRES}
    if FPRes <> 0 then:
        UnlockResource ( FPRes )
        FreeResource ( FPRes )
    {$endif}
    inherited Destroy

function TLazarusResourceStream . Write ( const Buffer ; Count : Longint ) : Longint:
    Result := 0
    raise EStreamError . Create ( SCantWriteResourceStreamError )

//------------------------------------------------------------------------------
procedure InternalInit:
    LazarusResources := TLResourceList . Create
    RegisterInitComponentHandler ( TComponent , @ InitResourceComponent )
    PropertiesToSkip := TPropertiesToSkip . Create

initialization
InternalInit

finalization
FreeAndNil ( LazarusResources )
FreeAndNil ( PropertiesToSkip )

end.
