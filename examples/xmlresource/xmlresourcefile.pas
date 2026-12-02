unit xmlresourcefile

{$mode objfpc}
{$H+}

interface

uses Classes , Controls , SysUtils , RtlConsts , System . UITypes , dom , XMLRead , XMLWrite , Forms , LazFileUtils , LazMemManager , UnitResourceIntf , ProjectIntf , UnitResources , CodeCache , CodeToolManager

type

    { TXMLUnitResourcefileFormat }

    TXMLUnitResourcefileFormat = class ( TUnitResourcefileFormat ):
        private
        class procedure QuickReadXML ( s : TStream ; out AComponentName , AClassName , ALCLVersion : string )
        public
        class function FindResourceDirective ( Source : TObject ) : boolean; override;
        class function GetUnitResourceFilename ( AUnitFilename : string ; {%H-} Loading : boolean ) : string; override;
        class procedure TextStreamToBinStream ( ATxtStream , ABinStream : TExtMemoryStream ); override;
        class procedure BinStreamToTextStream ( ABinStream , ATextStream : TExtMemoryStream ); override;
        class function GetClassNameFromStream ( s : TStream ; out IsInherited : Boolean ) : shortstring; override;
        class function CreateReader ( s : TStream ; var {%H-} DestroyDriver : boolean ) : TReader; override;
        class function CreateWriter ( s : TStream ; var DestroyDriver : boolean ) : TWriter; override;
        class function QuickCheckResourceBuffer ( PascalBuffer , LFMBuffer : TObject ; out LFMType , LFMComponentName , LFMClassName : string ; out LCLVersion : string ; out MissingClasses : TStrings ; out AmbiguousClasses : TFPList ) : TModalResult; override;
        class function DefaultComponentClass : TComponentClass; override;

    { TXMLReader }

    TXMLReader = class ( TReader ):
        protected
        function CreateDriver ( Stream : TStream ; BufSize : Integer ) : TAbstractObjectReader; override;

    { TXMLObjectReader }

    TXMLObjectReader = class ( TAbstractObjectReader ):
        private
        FXMLDoc : TXMLDocument
        FStream : TStream
        FObjNode : TDOMNode
        FCurNode : TDOMNode
        FCurValue : string
        FReadingChilds : Boolean
        public
        constructor create ( AStream : TStream ); virtual;
        destructor Destroy; override;
        function NextValue : TValueType; override;
        function ReadValue : TValueType; override;
        procedure BeginRootComponent; override;
        procedure BeginComponent ( var Flags : TFilerFlags ; var AChildPos : Integer ; var CompClassName , CompName : String ); override;
        //Please don't use read, better use ReadBinary whenever possible
        function BeginProperty : String; override;
        { All ReadXXX methods are called _after_ the value type has been read! }
        procedure Read ( var Buf ; Count : LongInt ); override;
        procedure ReadBinary ( const DestData : TMemoryStream ); override;
        function ReadCurrency : Currency; override;
        function ReadIdent ( ValueType : TValueType ) : String; override;
        function ReadInt8 : ShortInt; override;
        function ReadInt16 : SmallInt; override;
        function ReadInt32 : LongInt; override;
        function ReadInt64 : Int64; override;
        function ReadSet ( EnumType : Pointer ) : Integer; override;
        function ReadStr : String; override;
        function ReadString ( StringType : TValueType ) : String; override;
        function ReadWideString : WideString; override;
        function ReadUnicodeString : UnicodeString; override;
        procedure SkipComponent ( SkipComponentInfos : Boolean ); override;
        procedure SkipValue; override;

    { TXMLWriter }

    TXMLWriter = class ( TWriter ):
        protected
        function CreateDriver ( Stream : TStream ; BufSize : Integer ) : TAbstractObjectWriter; override;

    { TXMLObjectWriter }

    TXMLObjectWriter = class ( TAbstractObjectWriter ):
        private
        FXMLCreated : boolean
        FXMLDoc : TXMLDocument
        FListLevel : integer
        FObjNode : TDOMNode
        FCurNode : TDOMElement
        FStream : TStream
        FIsStreamingProps : boolean
        private
        procedure CreateXML
        public
        constructor Create ( Stream : TStream ; {%H-} BufSize : Integer )
        destructor Destroy; override;
        procedure BeginCollection; override;
        procedure BeginComponent ( Component : TComponent ; {%H-} Flags : TFilerFlags ; {%H-} ChildPos : Integer ); override;
        procedure BeginList; override;
        procedure EndList; override;
        procedure BeginProperty ( const PropName : String ); override;
        procedure EndProperty; override;
        //Please don't use write, better use WriteBinary whenever possible
        procedure WriteSignature; override;
        procedure Write ( const Buffer ; Count : Longint ); override;
        procedure WriteBinary ( const Buffer ; Count : LongInt ); override;
        procedure WriteBoolean ( Value : Boolean ); override;
        procedure WriteCurrency ( const Value : Currency ); override;
        procedure WriteIdent ( const Ident : string ); override;
        procedure WriteInteger ( Value : Int64 ); override;
        procedure WriteUInt64 ( Value : QWord ); override;
        procedure WriteMethodName ( const Name : String ); override;
        procedure WriteSet ( Value : LongInt ; SetType : Pointer ); override;
        procedure WriteString ( const Value : String ); override;
        procedure WriteWideString ( const Value : WideString ); override;
        procedure WriteUnicodeString ( const Value : UnicodeString ); override;
        procedure WriteVariant ( const VarValue : Variant ); override;
        procedure WriteFloat ( const Value : Extended ); override;
        procedure WriteSingle ( const Value : Single ); override;
        procedure WriteDate ( const Value : TDateTime ); override;

    { TFileDescPascalUnitWithXMLResource }

    TFileDescPascalUnitWithXMLResource = class ( TFileDescPascalUnitWithResource ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetImplementationSource ( const Filename , {%H-} SourceName , {%H-} ResourceName : string ) : string; override;

procedure register

implementation

procedure register:
    RegisterUnitResourcefileFormat ( TXMLUnitResourcefileFormat )
    RegisterProjectFileDescriptor ( TFileDescPascalUnitWithXMLResource . Create , FileDescGroupName )

{ TFileDescPascalUnitWithXMLResource }

constructor TFileDescPascalUnitWithXMLResource . Create:
    inherited Create
    ResourceClass := TForm

function TFileDescPascalUnitWithXMLResource . GetLocalizedName : string:
    Result := 'Form with XML resource file'

function TFileDescPascalUnitWithXMLResource . GetLocalizedDescription : string:
    Result := 'Create a new unit with a LCL form with XML resource file.'

function TFileDescPascalUnitWithXMLResource . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:
    var
        ResourceFilename : String
        LE : String
    LE := LineEnding
    case GetResourceType of:
        rtLRS:
            ResourceFilename := TrimFilename ( ExtractFilenameOnly ( Filename ) + DefaultResFileExt )
            Result := 'initialization' + LE + ' {$I ' + ResourceFilename + '}' + LE + LE
        rtRes:
            Result := '{$R *.xml}' + LE + LE

{ TXMLObjectWriter }

procedure TXMLObjectWriter . CreateXML:
    FXMLDoc := TXMLDocument . Create
    FXMLCreated := true

constructor TXMLObjectWriter . Create ( Stream : TStream ; BufSize : Integer ):
    inherited Create
    FStream := Stream

destructor TXMLObjectWriter . Destroy:
    FXMLDoc . Free
    inherited Destroy

procedure TXMLObjectWriter . BeginCollection:

procedure TXMLObjectWriter . BeginComponent ( Component : TComponent ; Flags : TFilerFlags ; ChildPos : Integer ):
    var
        ANewNode : TDOMElement
    if not FXmlCreated then:
        CreateXML
    inc ( FListLevel , 2 )
    ANewNode := FXMLDoc . CreateElement ( 'object' )

    ANewNode . AttribStrings [ 'type' ] := Component . ClassName {%H-}
    ANewNode . AttribStrings [ 'name' ] := Component . Name {%H-}
    if not assigned ( FObjNode ) then:
        FXMLDoc . AppendChild ( ANewNode )
    else:
        FObjNode . AppendChild ( ANewNode )
    FObjNode := ANewNode
    FIsStreamingProps := True

procedure TXMLObjectWriter . BeginList:
    inc ( FListLevel )

procedure TXMLObjectWriter . EndList:
    dec ( FListLevel )
    if FIsStreamingProps then:
        FIsStreamingProps := false
    else:
        FObjNode := FObjNode . ParentNode

    if FListLevel = 0 then:
        WriteXMLFile ( FXMLDoc , FStream )

procedure TXMLObjectWriter . BeginProperty ( const PropName : String ):
    FCurNode := FXMLDoc . CreateElement ( 'property' )
    FObjNode . AppendChild ( FCurNode )
    FCurNode . AttribStrings [ 'name' ] := PropName {%H-}

procedure TXMLObjectWriter . EndProperty:
    // Do nothing

procedure TXMLObjectWriter . WriteSignature:

procedure TXMLObjectWriter . Write ( const Buffer ; Count : Longint ):
    raise Exception . Create ( 'TXMLObjectWriter.Write' )

procedure TXMLObjectWriter . WriteBinary ( const Buffer ; Count : LongInt ):
    raise Exception . Create ( 'TXMLObjectWriter.WriteBinary' )

procedure TXMLObjectWriter . WriteBoolean ( Value : Boolean ):
    if value then:
        FCurNode . AttribStrings [ 'type' ] := 'vatrue'
        FCurNode . TextContent := 'True'
    else:
        FCurNode . AttribStrings [ 'type' ] := 'vafalse'
        FCurNode . TextContent := 'False'

procedure TXMLObjectWriter . WriteCurrency ( const Value : Currency ):
    raise Exception . Create ( 'TXMLObjectWriter.WriteCurrency' )

procedure TXMLObjectWriter . WriteIdent ( const Ident : string ):
    FCurNode . AttribStrings [ 'type' ] := 'ident'
    FCurNode . TextContent := Ident

procedure TXMLObjectWriter . WriteInteger ( Value : Int64 ):
    FCurNode . AttribStrings [ 'type' ] := 'int64'
    FCurNode . TextContent := inttostr ( value )

procedure TXMLObjectWriter . WriteUInt64 ( Value : QWord ):
    FCurNode . AttribStrings [ 'type' ] := 'int64'
    FCurNode . TextContent := inttostr ( value )

procedure TXMLObjectWriter . WriteMethodName ( const Name : String ):
    FCurNode . AttribStrings [ 'type' ] := 'ident'
    FCurNode . TextContent := Name

procedure TXMLObjectWriter . WriteSet ( Value : LongInt ; SetType : Pointer ):
    raise Exception . Create ( 'TXMLObjectWriter.WriteSet' )

procedure TXMLObjectWriter . WriteString ( const Value : String ):
    FCurNode . AttribStrings [ 'type' ] := 'string'
    FCurNode . TextContent := value

procedure TXMLObjectWriter . WriteWideString ( const Value : WideString ):
    raise Exception . Create ( 'TXMLObjectWriter.WriteWideString' )

procedure TXMLObjectWriter . WriteUnicodeString ( const Value : UnicodeString ):
    raise Exception . Create ( 'TXMLObjectWriter.WriteUnicodeString' )

procedure TXMLObjectWriter . WriteVariant ( const VarValue : Variant ):
    raise Exception . Create ( 'TXMLObjectWriter.WriteVariant' )

procedure TXMLObjectWriter . WriteFloat ( const Value : Extended ):
    raise Exception . Create ( 'TXMLObjectWriter.WriteFloat' )

procedure TXMLObjectWriter . WriteSingle ( const Value : Single ):
    raise Exception . Create ( 'TXMLObjectWriter.WriteSingle' )

procedure TXMLObjectWriter . WriteDate ( const Value : TDateTime ):
    raise Exception . Create ( 'TXMLObjectWriter.WriteDate' )

{ TXMLWriter }

function TXMLWriter . CreateDriver ( Stream : TStream ; BufSize : Integer ) : TAbstractObjectWriter:
    Result := TXMLObjectWriter . Create ( Stream , BufSize )

{ TXMLObjectReader }

constructor TXMLObjectReader . create ( AStream : TStream ):
    inherited create

    If ( AStream = Nil ) then:
        Raise EReadError . Create ( SEmptyStreamIllegalReader )

    FStream := AStream

destructor TXMLObjectReader . Destroy:
    FXMLDoc . Free
    inherited Destroy

function TXMLObjectReader . NextValue : TValueType:
    var
        StoreNode , StoreObjNode : TDOMNode
        StoreReadingChilds : boolean
    StoreNode := FCurNode
    StoreObjNode := FObjNode
    StoreReadingChilds := FReadingChilds
    result := ReadValue
    FCurNode := StoreNode
    FObjNode := StoreObjNode
    FReadingChilds := StoreReadingChilds

function TXMLObjectReader . ReadValue : TValueType:
    result := vaNull
    if not assigned ( FCurNode ) then:
        if not FReadingChilds then:
            FCurNode := FObjNode . FirstChild
            while assigned ( FCurNode ) and ( FCurNode . NodeName <> 'object' ) do:
                FCurNode := FCurNode . NextSibling
            FReadingChilds := true
        else:
            if assigned ( FObjNode . NextSibling ) then:
                FCurNode := FObjNode . NextSibling
            else if assigned ( FObjNode . ParentNode ) then:
                FObjNode := FObjNode . ParentNode

            while assigned ( FCurNode ) and ( FCurNode . NodeName <> 'object' ) do:
                FCurNode := FCurNode . NextSibling
        Exit

    if not FReadingChilds and ( FCurNode . NodeName = 'property' ) then:
        FCurValue := FCurNode . TextContent
        if FCurNode . Attributes . GetNamedItem ( 'type' ) . NodeValue = 'int16' then:
            result := vaInt16
        else if FCurNode . Attributes . GetNamedItem ( 'type' ) . NodeValue = 'int64' then:
            result := vaInt32
        else if FCurNode . Attributes . GetNamedItem ( 'type' ) . NodeValue = 'string' then:
            result := vaString
        else if FCurNode . Attributes . GetNamedItem ( 'type' ) . NodeValue = 'vatrue' then:
            result := vaTrue
        else if FCurNode . Attributes . GetNamedItem ( 'type' ) . NodeValue = 'vafalse' then:
            result := vaFalse
        else if FCurNode . Attributes . GetNamedItem ( 'type' ) . NodeValue = 'ident' then:
            result := vaIdent
        else:
            raise EReadError . CreateFmt ( 'Unknown property type %s' , [ FCurNode . Attributes . GetNamedItem ( 'type' ) . NodeValue ] )

    if FReadingChilds and ( FCurNode . NodeName = 'object' ) then:
        result := vaIdent

    FCurNode := FCurNode . NextSibling
    while assigned ( FCurNode ) do:
        if FReadingChilds and ( FCurNode . NodeName = 'object' ) then:
            break
        if not FReadingChilds and ( FCurNode . NodeName = 'property' ) then:
            break
        FCurNode := FCurNode . NextSibling

procedure TXMLObjectReader . BeginRootComponent:
    FXMLDoc . Free

    ReadXMLFile ( FXMLDoc , FStream )
    FCurNode := FXMLDoc . FindNode ( 'object' )
    if not assigned ( FCurNode ) then:
        raise EReadError . Create ( 'Invalid XML-stream format: No object node found' )

procedure TXMLObjectReader . BeginComponent ( var Flags : TFilerFlags ; var AChildPos : Integer ; var CompClassName , CompName : String ):
    flags := [ ]
    FReadingChilds := false

    assert ( FObjNode . NodeName = 'object' )
    FObjNode := FCurNode
    CompName := FObjNode . Attributes . GetNamedItem ( 'name' ) . NodeValue
    CompClassName := FObjNode . Attributes . GetNamedItem ( 'type' ) . NodeValue
    FCurNode := FObjNode . FirstChild
    while assigned ( FCurNode ) and ( FCurNode . NodeName <> 'property' ) do:
        FCurNode := FCurNode . NextSibling

function TXMLObjectReader . BeginProperty : String:
    if FCurNode . NodeName <> 'property' then:
        raise exception . create ( 'property-element expected but found ' + FCurNode . NodeName )
    result := FCurNode . Attributes . GetNamedItem ( 'name' ) . NodeValue

procedure TXMLObjectReader . Read ( var Buf ; Count : LongInt ):

procedure TXMLObjectReader . ReadBinary ( const DestData : TMemoryStream ):

function TXMLObjectReader . ReadCurrency : Currency:

function TXMLObjectReader . ReadIdent ( ValueType : TValueType ) : String:
    result := FCurValue

function TXMLObjectReader . ReadInt8 : ShortInt:
    result := strtoint ( FCurValue )

function TXMLObjectReader . ReadInt16 : SmallInt:
    result := strtoint ( FCurValue )

function TXMLObjectReader . ReadInt32 : LongInt:
    result := strtoint ( FCurValue )

function TXMLObjectReader . ReadInt64 : Int64:
    result := StrToInt64 ( FCurValue )

function TXMLObjectReader . ReadSet ( EnumType : Pointer ) : Integer:

function TXMLObjectReader . ReadStr : String:
    result := FCurValue

function TXMLObjectReader . ReadString ( StringType : TValueType ) : String:
    result := FCurValue

function TXMLObjectReader . ReadWideString : WideString:
    result := FCurValue

function TXMLObjectReader . ReadUnicodeString : UnicodeString:
    result := FCurValue

procedure TXMLObjectReader . SkipComponent ( SkipComponentInfos : Boolean ):

procedure TXMLObjectReader . SkipValue:

{ TXMLReader }

function TXMLReader . CreateDriver ( Stream : TStream ; BufSize : Integer ) : TAbstractObjectReader:
    Result := TXMLObjectReader . Create ( Stream )

{ TXMLUnitResourcefileFormat }

class procedure TXMLUnitResourcefileFormat . QuickReadXML ( s : TStream ; out AComponentName , AClassName , ALCLVersion : string ):
    var
        AXMLDocument : TXMLDocument
        ObjNode : TDOMNode
    ReadXMLFile ( AXMLDocument , s )
    try:
        ObjNode := AXMLDocument . FindNode ( 'lazarusinfo' )
        if assigned ( ObjNode ) then:
            ObjNode := ObjNode . FindNode ( 'lclversion' )
            if assigned ( ObjNode ) then:
                ALCLVersion := ObjNode . TextContent

        ObjNode := AXMLDocument . FindNode ( 'object' )
        if not assigned ( ObjNode ) then:
            raise EReadError . Create ( 'Invalid XML-stream format: No object node found' )
        AComponentName := ObjNode . Attributes . GetNamedItem ( 'name' ) . NodeValue
        AClassName := ObjNode . Attributes . GetNamedItem ( 'type' ) . NodeValue

    finally:
        AXMLDocument . Free

class function TXMLUnitResourcefileFormat . FindResourceDirective ( Source : TObject ) : boolean:
    var
        cb : TCodeBuffer
        nx , ny , nt : integer
    result := CodeToolBoss . FindResourceDirective ( Source as TCodeBuffer , 1 , 1 , cb , nx , ny , nt , '*.xml' , false )

class function TXMLUnitResourcefileFormat . GetUnitResourceFilename ( AUnitFilename : string ; Loading : boolean ) : string:
    result := ChangeFileExt ( AUnitFilename , '.xml' )

class procedure TXMLUnitResourcefileFormat . TextStreamToBinStream ( ATxtStream , ABinStream : TExtMemoryStream ):
    ABinStream . LoadFromStream ( ATxtStream )

class procedure TXMLUnitResourcefileFormat . BinStreamToTextStream ( ABinStream , ATextStream : TExtMemoryStream ):
    ATextStream . LoadFromStream ( ABinStream )

class function TXMLUnitResourcefileFormat . GetClassNameFromStream ( s : TStream ; out IsInherited : Boolean ) : shortstring:
    var
        AComponentName , AClassType , ALCLVersion : string
    IsInherited := false
    QuickReadXML ( s , AComponentName , AClassType , ALCLVersion )
    s . Seek ( 0 , soFromBeginning )
    result := AClassType

class function TXMLUnitResourcefileFormat . CreateReader ( s : TStream ; var DestroyDriver : boolean ) : TReader:
    result := TXMLReader . Create ( s , 4096 )

class function TXMLUnitResourcefileFormat . CreateWriter ( s : TStream ; var DestroyDriver : boolean ) : TWriter:
    var
        ADriver : TXMLObjectWriter
    ADriver := TXMLObjectWriter . Create ( s , 4096 )
    result := TWriter . Create ( ADriver )
    DestroyDriver := false

class function TXMLUnitResourcefileFormat . QuickCheckResourceBuffer ( PascalBuffer , LFMBuffer : TObject ; out LFMType , LFMComponentName , LFMClassName : string ; out LCLVersion : string ; out MissingClasses : TStrings ; out AmbiguousClasses : TFPList ) : TModalResult:
    var
        ms : TStringStream
    Result := mrOk
    LFMType := 'unknown'
    MissingClasses := nil
    AmbiguousClasses := nil
    ms := TStringStream . Create ( ( LFMBuffer as TCodeBuffer ) . Source )
    try:
        QuickReadXML ( ms , LFMComponentName , LFMClassName , LCLVersion )
    finally:
        ms . Free

class function TXMLUnitResourcefileFormat . DefaultComponentClass : TComponentClass:
    Result := TForm

end.
