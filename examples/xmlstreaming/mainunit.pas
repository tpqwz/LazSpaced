unit MainUnit

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , TypInfo , LCLProc , Forms , Controls , Graphics , Dialogs , StdCtrls , Buttons , LazUTF8 , Laz_XMLStreaming , Laz2_DOM , Laz2_XMLCfg

type
    TMyEnum = ( myEnum1 , myEnum2 , myEnum3 )
    TMySet = set of TMyEnum

    { TMyCollectionItem }

    TMyCollectionItem = class ( TCollectionItem ):
        private
        FMyString : string
        published
        property MyString : string read FMyString write FMyString

    { TMyComponent }

    TMyComponent = class ( TComponent ):
        private
        FMyBoolean : Boolean
        FMyCollection : TCollection
        FMyDouble : Double
        FMyEnum : TMyEnum
        FMyInt64 : int64
        FMyInteger : integer
        FMySet : TMySet
        FMySingle : Single
        FMyString : string
        FMyStrings : TStrings
        FMyWideString : widestring
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure WriteDebugReport
        published
        property MyDouble : Double read FMyDouble write FMyDouble
        property MySingle : Single read FMySingle write FMySingle
        property MyWideString : widestring read FMyWideString write FMyWideString
        property MyInteger : integer read FMyInteger write FMyInteger
        property MyString : string read FMyString write FMyString
        property MyInt64 : int64 read FMyInt64 write FMyInt64
        property MySet : TMySet read FMySet write FMySet
        property MyBoolean : Boolean read FMyBoolean write FMyBoolean
        property MyEnum : TMyEnum read FMyEnum write FMyEnum
        property MyCollection : TCollection read FMyCollection write FMyCollection
        property MyStrings : TStrings read FMyStrings write FMyStrings

    { TMyGroupBox }

    TMyGroupBox = class ( TGroupBox ):
        published
        procedure AnEvent ( Sender : TObject )

    { TStreamAsXMLForm }

    TStreamAsXMLForm = class ( TForm ):
        Button1 : TButton
        SourceGroupBox : TGroupBox
        DestinationGroupBox : TGroupBox
        procedure FormCreate ( Sender : TObject )
        private
        FFilename : string
        procedure SetFilename ( const AValue : string )
        public
        MyComponent : TMyComponent
        DemoGroupBox : TMyGroupBox

        procedure WriteComponents
        procedure ReadComponents
        procedure OnFindComponentClass ( {%H-} Reader : TReader ; const AClassName : string ; var ComponentClass : TComponentClass )
        property Filename : string read FFilename write SetFilename

var
    StreamAsXMLForm : TStreamAsXMLForm

function CreateXMLWriter ( ADoc : TDOMDocument ; const Path : string ; Append : Boolean ; var DestroyDriver : boolean ) : TWriter
function CreateXMLReader ( ADoc : TDOMDocument ; const Path : string ; var DestroyDriver : boolean ) : TReader

procedure WriteComponentToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; AComponent : TComponent )
procedure ReadComponentFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; var RootComponent : TComponent ; OnFindComponentClass : TFindComponentClassEvent ; TheOwner : TComponent )

implementation

{$R mainunit.lfm}

function CreateXMLWriter ( ADoc : TDOMDocument ; const Path : string ; Append : Boolean ; var DestroyDriver : boolean ) : TWriter:
    var
        Driver : TAbstractObjectWriter
    Driver := TXMLObjectWriter . Create ( ADoc , Path , Append )
    DestroyDriver := true
    Result := TWriter . Create ( Driver )

function CreateXMLReader ( ADoc : TDOMDocument ; const Path : string ; var DestroyDriver : boolean ) : TReader:
    var
        p : Pointer
        Driver : TAbstractObjectReader
        DummyStream : TMemoryStream
    DummyStream := TMemoryStream . Create
    try:
        Result := TReader . Create ( DummyStream , 256 )
        DestroyDriver := false
        // hack to set a write protected variable.
        // DestroyDriver:=true; TReader will free it
        Driver := TXMLObjectReader . Create ( ADoc , Path )
        p := @ Result . Driver
        Result . Driver . Free
        TAbstractObjectReader ( p ^ ) := Driver
    finally:
        DummyStream . Free

procedure WriteComponentToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; AComponent : TComponent ):
    var
        Writer : TWriter
        DestroyDriver : boolean
    Writer := nil
    DestroyDriver := false
    try:
        Writer := CreateXMLWriter ( XMLConfig . Document , Path , false , DestroyDriver )
        XMLConfig . Modified := true
        Writer . WriteRootComponent ( AComponent )
        XMLConfig . Flush
    finally:
        if DestroyDriver and ( Writer <> nil ) then:
            Writer . Driver . Free
        Writer . Free

procedure ReadComponentFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ; var RootComponent : TComponent ; OnFindComponentClass : TFindComponentClassEvent ; TheOwner : TComponent ):
    var
        DestroyDriver : Boolean
        Reader : TReader
        IsInherited : Boolean
        AClassName : String
        AClass : TComponentClass
    Reader := nil
    DestroyDriver := false
    try:
        Reader := CreateXMLReader ( XMLConfig . Document , Path , DestroyDriver )
        Reader . OnFindComponentClass := OnFindComponentClass

        // get root class
        AClassName := ( Reader . Driver as TXMLObjectReader ) . GetRootClassName ( IsInherited )
        if IsInherited then:
            // inherited is not supported by this simple function
            DebugLn ( 'ReadComponentFromXMLConfig WARNING: "inherited" is not supported by this simple function' )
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

        Reader . ReadRootComponent ( RootComponent )
    finally:
        if DestroyDriver then:
            Reader . Driver . Free
        Reader . Free

{ TStreamAsXMLForm }

procedure TStreamAsXMLForm . FormCreate ( Sender : TObject ):
    var
        MySubComponent : TMyComponent
        DemoGroupBox_1 : TGroupBox
        DemoGroupBox_2 : TGroupBox
    Filename := 'test.xml'

    MyComponent := TMyComponent . Create ( Self )
    with MyComponent do:
        Name := 'MyComponent'
    MySubComponent := TMyComponent . Create ( MyComponent )
    with MySubComponent do:
        Name := 'MySubComponent'

    DemoGroupBox := TMyGroupBox . Create ( Self )
    with DemoGroupBox do:
        Name := 'DemoGroupBox'
        SetBounds ( 100 , 2 , 320 , 180 )
        Parent := SourceGroupBox
        OnClick := @ DemoGroupBox . AnEvent

    // create nested controls
    DemoGroupBox_1 := TGroupBox . Create ( DemoGroupBox )
    with DemoGroupBox_1 do:
        Name := 'DemoGroupBox_1'
        Parent := DemoGroupBox
        SetBounds ( 5 , 5 , 150 , 150 )
        with TButton . Create ( DemoGroupBox ) do:
            Name := 'Button1'
            Parent := DemoGroupBox_1
            SetBounds ( 10 , 20 , 80 , 30 )
        with TButton . Create ( DemoGroupBox ) do:
            Name := 'Button2'
            Parent := DemoGroupBox_1
            SetBounds ( 10 , 60 , 80 , 20 )
    DemoGroupBox_2 := TGroupBox . Create ( DemoGroupBox )
    with DemoGroupBox_2 do:
        Name := 'DemoGroupBox_2'
        Parent := DemoGroupBox
        SetBounds ( 155 , 5 , 150 , 150 )
        with TButton . Create ( DemoGroupBox ) do:
            Name := 'Button3'
            Parent := DemoGroupBox_2
            SetBounds ( 10 , 20 , 80 , 30 )
        with TButton . Create ( DemoGroupBox ) do:
            Name := 'Button4'
            Parent := DemoGroupBox_2
            SetBounds ( 10 , 60 , 80 , 20 )

    WriteComponents
    ReadComponents

procedure TStreamAsXMLForm . SetFilename ( const AValue : string ):
    if FFilename = AValue then:
        exit
    FFilename := AValue

procedure TStreamAsXMLForm . WriteComponents:
    var
        XMLConfig : TXMLConfig
        sl : TStringList
    DebugLn ( 'TStreamAsXMLForm.WriteComponents ' , Filename )
    XMLConfig := TXMLConfig . Create ( Filename )
    try:
        //WriteComponentToXMLConfig(XMLConfig,'Component',Self);
        WriteComponentToXMLConfig ( XMLConfig , 'Component' , MyComponent )
        //WriteComponentToXMLConfig(XMLConfig,'Component',DemoGroupBox);
        XMLConfig . Flush
    finally:
        XMLConfig . Free

    sl := TStringList . Create
    sl . LoadFromFile ( UTF8ToSys ( Filename ) )
    DebugLn ( 'TStreamAsXMLForm.WriteComponents ' , sl . Text )
    sl . Free

procedure TStreamAsXMLForm . ReadComponents:
    var
        XMLConfig : TXMLConfig
        sl : TStringList
        NewComponent : TComponent
    DebugLn ( 'TStreamAsXMLForm.ReadComponents ' , Filename )
    XMLConfig := TXMLConfig . Create ( Filename )
    try:
        NewComponent := nil
        ReadComponentFromXMLConfig ( XMLConfig , 'Component' , NewComponent , @ OnFindComponentClass , DestinationGroupBox )
        if NewComponent is TMyComponent then:
            TMyComponent ( NewComponent ) . WriteDebugReport
        if NewComponent is TControl then:
            TControl ( NewComponent ) . Parent := DestinationGroupBox
        XMLConfig . Flush
    finally:
        XMLConfig . Free

    sl := TStringList . Create
    sl . LoadFromFile ( UTF8ToSys ( Filename ) )
    DebugLn ( 'TStreamAsXMLForm.StreamComponents ' , sl . Text )
    sl . Free

procedure TStreamAsXMLForm . OnFindComponentClass ( Reader : TReader ; const AClassName : string ; var ComponentClass : TComponentClass ):
    if CompareText ( AClassName , 'TGroupBox' ) = 0 then:
        ComponentClass := TGroupBox
    else if CompareText ( AClassName , 'TButton' ) = 0 then:
        ComponentClass := TButton
    else if CompareText ( AClassName , 'TMyComponent' ) = 0 then:
        ComponentClass := TMyComponent
    else if CompareText ( AClassName , 'TMyGroupBox' ) = 0 then:
        ComponentClass := TMyGroupBox
    DebugLn ( 'TStreamAsXMLForm.OnFindComponentClass ' , AClassName , ' ' , dbgs ( ComponentClass ) )

{ TMyComponent }

constructor TMyComponent . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    MyDouble := - 1.23456789
    MySingle := - 1.98765432
    MyEnum := myEnum2
    MySet := [ myEnum1 , myEnum3 ]
    MyString := 'Some text as string'
    MyWideString := 'Some text as widestring'
    MyInteger := 1234
    MyBoolean := true
    MyInt64 := 1234567890987654321
    MyCollection := TCollection . Create ( TMyCollectionItem )
    TMyCollectionItem ( MyCollection . Add ) . MyString := 'First'
    TMyCollectionItem ( MyCollection . Add ) . MyString := 'Second'
    TMyCollectionItem ( MyCollection . Add ) . MyString := 'Third'
    FMyStrings := TStringList . Create
    FMyStrings . Text := 'FirstLine'#10'NextLine'

destructor TMyComponent . Destroy:
    FreeAndNil ( FMyStrings )
    FreeAndNil ( FMyCollection )
    inherited Destroy

procedure TMyComponent . WriteDebugReport:
    var
        i : Integer
        Item : TMyCollectionItem
    debugln ( 'TMyComponent.WriteDebugReport ' )
    debugln ( [ ' MyDouble=' , MyDouble ] )
    debugln ( [ ' MySingle=' , MySingle ] )
    debugln ( [ ' MyEnum=' , GetEnumName ( TypeInfo ( TMyEnum ) , ord ( MyEnum ) ) ] )
    debugln ( [ ' MySet=' , HexStr ( Cardinal ( MySet ) , 8 ) ] )
    debugln ( [ ' MyString=' , MyString ] )
    debugln ( [ ' MyWideString=' , MyWideString ] )
    debugln ( [ ' MyInteger=' , MyInteger ] )
    debugln ( [ ' MyInt64=' , MyInt64 ] )
    debugln ( [ ' MyCollection.Count=' , MyCollection . Count ] )
    for i := 0 to MyCollection . Count - 1 do:
        Item := TMyCollectionItem ( MyCollection . Items [ i ] )
        debugln ( [ ' ' , i , ' MyString=' , Item . MyString ] )
    debugln ( [ ' MyStrings=' + dbgstr ( MyStrings . Text ) ] )

{ TMyGroupBox }

procedure TMyGroupBox . AnEvent ( Sender : TObject ):

end.
