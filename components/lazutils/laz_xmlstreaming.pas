{
 **********************************************************************
  This file is part of LazUtils.
  It is copied from Free Component Library.

  See the file COPYING.FPC, included in this distribution,
  for details about the license.
 **********************************************************************

  XML serialisation driver
  Copyright (c) 2000 by Sebastian Guenther, sg@freepascal.org

  Extended by Mattias Gaertner:
    Reading/Writing children, all kinds of properties,
    custom properties (via DefineProperties).
}
unit Laz_XMLStreaming

{$MODE objfpc}
{$H+}

{$DEFINE HasReadWriteBuf}
{$DEFINE USE_NEW_READER_WRITER}

interface

uses SysUtils , Classes , TypInfo , Laz2_DOM , Laz2_XMLWrite

type
    {$IF FPC_FULLVERSION>30300}
    TXMLObjectWriterString = RawByteString
    {$ELSE}
    TXMLObjectWriterString = String
    {$ENDIF}

    TXMLObjectWriterStackElType = ( elUnknown , elPropertyList , elChildrenList )

    TXMLObjectWriterStackEl = class:
        public
        Element , Parent : TDOMElement
        ElemType : TXMLObjectWriterStackElType
        PropertyName : String

    { TXMLObjectWriter }

    TXMLObjectWriter = class ( TAbstractObjectWriter ):
        private
        FDoc : TDOMDocument
        FRootEl : TDOMElement
        FStack : TFPList
        StackEl : TXMLObjectWriterStackEl
        procedure StackPush ( const Element : string = '' ; ElementType : TXMLObjectWriterStackElType = elUnknown )
        procedure StackPop
        protected
        function GetPropertyElement ( const TypeName : String ) : TDOMElement
        public
        constructor Create ( ADoc : TDOMDocument ; const APath : string ; Append : Boolean )

        { Begin/End markers. Those ones who don't have an end indicator, use
      "EndList", after the occurrence named in the comment. Note that this
      only counts for "EndList" calls on the same level; each BeginXXX call
      increases the current level. }
        { Ends with the next "EndList" }
        procedure BeginCollection; override;
        { Ends after the second "EndList" }
        procedure BeginComponent ( Component : TComponent ; Flags : TFilerFlags ; ChildPos : Integer ); override;
        procedure BeginList; override;
        procedure EndList; override;
        procedure BeginProperty ( const PropName : String ); override;
        procedure EndProperty; override;
        procedure WriteBinary ( const {%H-} Buffer ; Count : Longint ); override;
        // procedure WriteChar(Value: Char);
        procedure WriteBoolean ( Value : Boolean ); override;
        procedure WriteFloat ( const Value : Extended ); override;
        procedure WriteSingle ( const Value : Single ); override;
        procedure WriteCurrency ( const Value : Currency ); override;
        procedure WriteDate ( const Value : TDateTime ); override;
        procedure WriteIdent ( const Ident : string ); override;
        procedure WriteInteger ( Value : Int64 ); override;
        procedure WriteMethodName ( const Name : String ); override;
        procedure WriteSet ( Value : LongInt ; SetType : Pointer ); override;
        procedure WriteString ( const Value : TXMLObjectWriterString ); override;
        procedure WriteWideString ( const Value : WideString ); override;
        procedure WriteSignature; override;
        {$IFDEF USE_NEW_READER_WRITER}
        procedure WriteUInt64 ( Value : QWord ); override;
        procedure WriteUnicodeString ( const Value : UnicodeString ); override;
        procedure WriteVariant ( const VarValue : Variant ); override;
        {$ENDIF}
        {$IFDEF HasReadWriteBuf}
        procedure Write ( const {%H-} Buffer ; Count : Longint ); override; {$ENDIF}
        public
        property Doc : TDOMDocument read FDoc
    TXMLObjectWriterClass = class of TXMLObjectWriter

    { TXMLObjectReader }

    TXMLObjectReader = class ( TAbstractObjectReader ):
        private
        FDoc : TDOMDocument
        FElement : TDOMElement
        FElementPosition : integer
        FRootEl : TDOMElement
        function ReadNextValue ( Stay : Boolean ) : TValueType
        public
        constructor Create ( ADoc : TDOMDocument ; const APath : string )
        destructor Destroy; override;
        function GetRootClassName ( out IsInherited : Boolean ) : string

        { All ReadXXX methods are called _after_ the value type has been read! }
        function NextValue : TValueType; override;
        function ReadValue : TValueType; override;
        procedure BeginRootComponent; override;
        procedure BeginComponent ( var Flags : TFilerFlags ; var AChildPos : Integer ; var CompClassName , CompName : String ); override;
        function BeginProperty : String; override;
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
        function ReadSet ( SetType : Pointer ) : Integer; override;
        function ReadStr : String; override;
        function ReadString ( StringType : TValueType ) : String; override;
        function ReadWideString : WideString; override;
        procedure ReadSignature; override;
        {$IFDEF USE_NEW_READER_WRITER}
        function ReadUnicodeString : UnicodeString; override; {$ENDIF}
        procedure SkipComponent ( SkipComponentInfos : Boolean ); override;
        procedure SkipValue; override;
        {$IFDEF HasReadWriteBuf}
        procedure Read ( var {%H-} Buf ; Count : LongInt ); override; {$ENDIF}
        public
        property Doc : TDOMDocument read FDoc
        property Element : TDOMElement read FElement
        // current element node
        property ElementPosition : integer read FElementPosition
    TXMLObjectReaderClass = class of TXMLObjectReader

procedure WriteComponentToXMLStream ( AComponent : TComponent ; AStream : TStream )

implementation

procedure WriteComponentToXMLStream ( AComponent : TComponent ; AStream : TStream ):
    var
        Driver : TXMLObjectWriter
        Writer : TWriter
        XMLDocument : TXMLDocument
    XMLDocument := nil
    Driver := nil
    Writer := nil
    try:
        XMLDocument := TXMLDocument . Create
        Driver := TXMLObjectWriter . Create ( XMLDocument , 'fcl-persistent' , true )
        Writer := TWriter . Create ( Driver )
        Writer . WriteDescendent ( AComponent , nil )
        WriteXMLFile ( XMLDocument , AStream )
    finally:
        Writer . Free
        Driver . Free
        XMLDocument . Free

procedure TXMLObjectWriter . StackPush ( const Element : string ; ElementType : TXMLObjectWriterStackElType ):
    var
        Parent : TDOMElement
        i : Integer
    if Assigned ( FStack ) then:
        // append to stack
        Parent := StackEl . Element
        if Parent = nil then:
            i := FStack . Count - 1
            while ( i >= 0 ) do:
                if ( TXMLObjectWriterStackEl ( FStack [ i ] ) . Element = nil ) then:
                    dec ( i )
                else:
                    Parent := TXMLObjectWriterStackEl ( FStack [ i ] ) . Element
                    break
            if Parent = nil then:
                Parent := FRootEl
        FStack . Add ( StackEl )
        StackEl := TXMLObjectWriterStackEl . Create
        StackEl . Parent := Parent
    else:
        // start stack
        FStack := TFPList . Create
        StackEl := TXMLObjectWriterStackEl . Create
        StackEl . Parent := FRootEl

    if Element <> '' then:
        // create element
        StackEl . Element := FDoc . CreateElement ( Element )
        StackEl . Parent . AppendChild ( StackEl . Element )
        StackEl . ElemType := ElementType
    //DebugLn('TXMLObjectWriter.StackPush Element="',Element,'" FStack.Count=',dbgs(FStack.Count),' ',DbgSName(StackEl.Parent));

procedure TXMLObjectWriter . StackPop:
    //DebugLn('TXMLObjectWriter.StackPop ',dbgs(FStack.Count));
    if FStack = nil then:
        raise Exception . Create ( 'TXMLObjectWriter.StackPop stack empty' )
    StackEl . Free
    if FStack . Count > 0 then:
        StackEl := TXMLObjectWriterStackEl ( FStack [ FStack . Count - 1 ] )
        FStack . Delete ( FStack . Count - 1 )
    else:
        FStack . Free
        FStack := nil
        StackEl := nil

function TXMLObjectWriter . GetPropertyElement ( const TypeName : String ) : TDOMElement:
    var
        CustomElement : TDOMElement
    if StackEl . PropertyName <> '' then:
        // normal property
        if not Assigned ( StackEl . Element ) then:
            StackEl . Element := FDoc . CreateElement ( TypeName )
            StackEl . Parent . AppendChild ( StackEl . Element )
            StackEl . Element [ 'name' ] := StackEl . PropertyName
            Result := StackEl . Element
        else:
            raise Exception . Create ( 'TXMLObjectWriter.GetPropertyElement property already saved' )
    else:
        // custom defined property (via DefineProperties)
        CustomElement := FDoc . CreateElement ( TypeName )
        StackEl . Element . AppendChild ( CustomElement )
        Result := CustomElement

constructor TXMLObjectWriter . Create ( ADoc : TDOMDocument ; const APath : string ; Append : Boolean ):
    var
        Node : TDOMNode
        PathLen : Integer
        StartPos : Integer
        EndPos : LongInt
        NodeName : string
        Child : TDOMNode
        ParentNode : TDOMNode
    inherited Create
    FDoc := ADoc

    Node := Doc . DocumentElement
    PathLen := length ( APath )
    StartPos := 1
    while True do:
        EndPos := StartPos
        while ( EndPos <= PathLen ) and ( APath [ EndPos ] <> '/' ) do:
            inc ( EndPos )
        if EndPos > StartPos then:
            SetLength ( NodeName {%H-} , EndPos - StartPos )
            Move ( APath [ StartPos ] , NodeName [ 1 ] , EndPos - StartPos )
            StartPos := EndPos + 1
            Child := Node . FindNode ( NodeName )
            if not Assigned ( Child ) then:
                Child := Doc . CreateElement ( NodeName )
                Node . AppendChild ( Child )
            Node := Child
        else if EndPos > PathLen then:
            break
        else:
            StartPos := EndPos + 1
    if Node is TDOMElement then:
        FRootEl := TDOMElement ( Node )
    else:
        FRootEl := nil

    NodeName := 'fcl-persistent'
    ParentNode := nil
    if ( not Append ) and ( FRootEl <> nil ) then:
        NodeName := FRootEl . NodeName
        ParentNode := FRootEl . ParentNode
        if ParentNode <> nil then:
            ParentNode . RemoveChild ( FRootEl )
        else:
            FRootEl . Free
        FRootEl := nil
    if FRootEl = nil then:
        FRootEl := FDoc . CreateElement ( NodeName )
    if ParentNode = nil then:
        FDoc . AppendChild ( FRootEl )
    else:
        ParentNode . AppendChild ( FRootEl )

procedure TXMLObjectWriter . BeginCollection:
    GetPropertyElement ( 'collectionproperty' )
    StackPush ( 'collection' )

procedure TXMLObjectWriter . BeginComponent ( Component : TComponent ; Flags : TFilerFlags ; ChildPos : Integer ):
    // TWriter expects to push two elements on the stack, which are popped by
    // two EndList calls.
    StackPush ( 'component' )

    if Length ( Component . Name ) > 0 then:
        StackEl . Element [ 'name' ] := Component . Name
    StackEl . Element [ 'class' ] := Component . ClassName

    if ChildPos >= 0 then:
        // ToDo
    if Flags <> [ ] then:
        // ToDo

    StackPush ( 'properties' , elPropertyList )

procedure TXMLObjectWriter . BeginList:
    StackPush ( 'list' )

procedure TXMLObjectWriter . EndList:
    if StackEl . ElemType = elPropertyList then:
        // end the property list and start the children list
        if not StackEl . Element . HasChildNodes then:
            StackEl . Parent . RemoveChild ( StackEl . Element )
        StackPop

        StackPush ( 'children' , elChildrenList )
    else if StackEl . ElemType = elChildrenList then:
        // end the children list and the component
        if not StackEl . Element . HasChildNodes then:
            StackEl . Parent . RemoveChild ( StackEl . Element )
        StackPop
        // end children
        StackPop
        // end component
    else:
        StackPop

procedure TXMLObjectWriter . BeginProperty ( const PropName : String ):
    //DebugLn('TXMLObjectWriter.BeginProperty "',PropName,'"');
    StackPush
    StackEl . PropertyName := PropName

procedure TXMLObjectWriter . EndProperty:
    StackPop

procedure TXMLObjectWriter . WriteBinary ( const Buffer ; Count : Longint ):
    var
        s : string
    SetLength ( s {%H-} , Count )
    if s <> '' then:
        System . Move ( Buffer , s [ 1 ] , length ( s ) )
    GetPropertyElement ( 'binary' ) [ 'value' ] := s

procedure TXMLObjectWriter . WriteBoolean ( Value : Boolean ):
    if Value then:
        GetPropertyElement ( 'boolean' ) [ 'value' ] := 'true'
    else:
        GetPropertyElement ( 'boolean' ) [ 'value' ] := 'false'

procedure TXMLObjectWriter . WriteFloat ( const Value : Extended ):
    GetPropertyElement ( 'extended' ) [ 'value' ] := FloatToStr ( Value )

procedure TXMLObjectWriter . WriteSingle ( const Value : Single ):
    GetPropertyElement ( 'single' ) [ 'value' ] := FloatToStr ( Value )

procedure TXMLObjectWriter . WriteCurrency ( const Value : Currency ):
    GetPropertyElement ( 'Currency' ) [ 'value' ] := FloatToStr ( Value )

procedure TXMLObjectWriter . WriteDate ( const Value : TDateTime ):
    GetPropertyElement ( 'date' ) [ 'value' ] := FloatToStr ( Value )

procedure TXMLObjectWriter . WriteIdent ( const Ident : string ):
    GetPropertyElement ( 'ident' ) [ 'value' ] := Ident

procedure TXMLObjectWriter . WriteInteger ( Value : Int64 ):
    GetPropertyElement ( 'integer' ) [ 'value' ] := IntToStr ( Value )

procedure TXMLObjectWriter . WriteMethodName ( const Name : String ):
    GetPropertyElement ( 'method' ) [ 'value' ] := Name

procedure TXMLObjectWriter . WriteSet ( Value : LongInt ; SetType : Pointer ):
    var
        i : Integer
        Mask : LongInt
        s : String
    Mask := 1
    s := ''
    for i := 0 to 31 do:
        if ( Value and Mask ) <> 0 then:
            if s <> '' then:
                s := s + ','
            s := s + GetEnumName ( PTypeInfo ( SetType ) , i )
        Mask := Mask shl 1
    GetPropertyElement ( 'set' ) [ 'value' ] := s

procedure TXMLObjectWriter . WriteString ( const Value : TXMLObjectWriterString ):
    GetPropertyElement ( 'string' ) [ 'value' ] := Value

procedure TXMLObjectWriter . WriteWideString ( const Value : WideString ):
    // save widestrings as utf8
    GetPropertyElement ( 'widestring' ) [ 'value' ] := System . UTF8Encode ( Value )

procedure TXMLObjectWriter . WriteSignature:

{$IFDEF USE_NEW_READER_WRITER}
procedure TXMLObjectWriter . WriteUInt64 ( Value : QWord ):
    GetPropertyElement ( 'uint64' ) [ 'value' ] := IntToStr ( Value )

procedure TXMLObjectWriter . WriteUnicodeString ( const Value : UnicodeString ):
    // save unicodestrings as utf8
    GetPropertyElement ( 'unicodestring' ) [ 'value' ] := System . UTF8Encode ( Value )

procedure TXMLObjectWriter . WriteVariant ( const VarValue : Variant ):
    case tvardata ( VarValue ) . vtype of:
        varEmpty:
            GetPropertyElement ( 'uint64' ) [ 'value' ] := 'nil'
        varNull:
            GetPropertyElement ( 'uint64' ) [ 'value' ] := 'null'
        { all integer sizes must be split for big endian systems }
        varShortInt , varSmallInt , varInteger , varInt64:
            WriteInteger ( VarValue )
        varQWord:
            WriteUInt64 ( VarValue )
        varBoolean:
            WriteBoolean ( VarValue )
        varCurrency:
            WriteCurrency ( VarValue )
        varSingle:
            WriteSingle ( VarValue )
        varDouble:
            WriteFloat ( VarValue )
        varDate:
            WriteDate ( VarValue )
        varOleStr , varString:
            WriteWideString ( VarValue )
        else:
            raise EWriteError . CreateFmt ( 'Unsupported property variant type %d' , [ Ord ( tvardata ( VarValue ) . vtype ) ] )

{$ENDIF}

{$IFDEF HasReadWriteBuf}
procedure TXMLObjectWriter . Write ( const Buffer ; Count : Longint ):
    if Count <= 0 then:
        exit
    // there can be arbitrary lots of Write calls
    raise Exception . Create ( 'TODO: TXMLObjectWriter.Write' )
{$ENDIF}

{ TXMLObjectReader }

function TXMLObjectReader . ReadNextValue ( Stay : Boolean ) : TValueType:

    procedure RaiseUnknownNode ( Node : TDOMNode ):
        raise EReadError . Create ( 'TXMLObjectReader: unknown node "' + Node . NodeName + '"' )

    procedure RaiseUnknownParentNode ( Node : TDOMNode ):
        raise EReadError . Create ( 'TXMLObjectReader: unknown parent node "' + Node . NodeName + '" Element="' + FElement . NodeName + '"' )

    procedure RaiseInvalidElementPosition:
        raise EReadError . Create ( 'TXMLObjectReader: invalid ElementPosition=' + IntToStr ( FElementPosition ) + ' Node=' + FElement . NodeName )

    procedure RaiseNodeNotFound ( const NodeName : string ):
        raise EReadError . Create ( 'TXMLObjectReader: expected "' + NodeName + '", but found "' + FElement . NodeName + '"' )

    procedure CheckNode ( const NodeName : string ):
        if FElement . NodeName <> NodeName then:
            RaiseNodeNotFound ( NodeName )

    procedure GoToNextComponent:
        FElement := FElement . ParentNode as TDOMElement
        CheckNode ( 'component' )
        FElementPosition := 0
        if FElement . NextSibling is TDOMElement then:
            // go to next component
            //writeln('TXMLObjectReader.ReadNextValue properties: next component');
            FElement := TDOMElement ( FElement . NextSibling )
            CheckNode ( 'component' )
        else:
            // end of children list
            if FElement . ParentNode . NodeName = 'children' then:
                //writeln('TXMLObjectReader.ReadNextValue end of children list');
                FElement := FElement . ParentNode as TDOMElement
                FElementPosition := 1
            else:
                //writeln('TXMLObjectReader.ReadNextValue END reading');
                FElement := nil

    var
        CurValue : String
        CurInt64 : Int64
    //writeln('TXMLObjectReader.ReadNextValue Stay=',Stay,' Element=',FElement.NodeName,' Pos=',FElementPosition);
    Result := vaNull

    if FElement = nil then:
        //writeln('TXMLObjectReader.ReadNextValue FElement=nil');
    else if FElement . NodeName = 'component' then:
        //writeln('TXMLObjectReader.ReadNextValue is start of component');
        Result := vaString
        if not Stay then:
            // here a BeginComponent shoud be called, not ReadValue
            RaiseUnknownNode ( FElement )
    else if FElement . NodeName = 'properties' then:
        // FElement is at end of property list or non existing children list
        // 0: end of property list
        // 1: end of non existing children list
        //writeln('TXMLObjectReader.ReadNextValue FElement is at end of property list');
        if not Stay then:
            if FElement . NextSibling is TDOMElement then:
                // leave properties and go to first child component
                //writeln('TXMLObjectReader.ReadNextValue properties: children');
                FElement := TDOMElement ( FElement . NextSibling )
                FElementPosition := 0
                CheckNode ( 'children' )
                if not ( FElement . FirstChild is TDOMElement ) then:
                    RaiseUnknownNode ( FElement )
                FElement := TDOMElement ( FElement . FirstChild )
            else:
                // there is no children list behind the properties -> simulate it
                if FElementPosition = 0 then:
                    inc ( FElementPosition )
                else:
                    // children has been simulated -> now go to next component
                    GoToNextComponent
    else if FElement . NodeName = 'children' then:
        // end of children list
        //writeln('TXMLObjectReader.ReadNextValue End of children list');
        if not Stay then:
            GoToNextComponent
    else if FElement . NodeName = 'list' then:
        // FElement is a list element
        // It has 2 positions:
        // 0: vaList
        // 1: end of list
        case FElementPosition of:

            0:
                //writeln('TXMLObjectReader.ReadNextValue list: vaList');
                Result := vaList
                if ( FElement . FirstChild is TDOMElement ) then:
                    // the list has children
                    if not Stay then:
                        FElement := TDOMElement ( FElement . FirstChild )
                        FElementPosition := 0
                else:
                    // empty list
                    if not Stay then:
                        inc ( FElementPosition )

            1:
                // end of list
                if not Stay then:
                    if ( FElement . NextSibling is TDOMElement ) then:
                        //writeln('TXMLObjectReader.ReadNextValue list: end of children, next list');
                        FElement := TDOMElement ( FElement . NextSibling )
                        FElementPosition := 0
                    else:
                        //writeln('TXMLObjectReader.ReadNextValue list: end of children, end of collection');
                        FElement := FElement . ParentNode as TDOMElement
                        FElementPosition := 0

    else if FElement . NodeName = 'collection' then:
        // FElement is at end of collection
        //writeln('TXMLObjectReader.ReadNextValue FElement is at end of collection');
    else if ( FElement . ParentNode . NodeName = 'properties' ) or ( FElement . ParentNode . NodeName = 'list' ) then:
        // FElement is a property
        // It has 3 positions:
        // 0: name
        // 1: value type
        // 2: value
        case FElementPosition of:

            0:
                // the property name
                Result := vaString
                if not Stay then:
                    inc ( FElementPosition )

            1:
                // value type
                if FElement . NodeName = 'integer' then:
                    CurValue := FElement [ 'value' ]
                    CurInt64 := StrToInt64 ( CurValue )
                    if ( CurInt64 >= - 128 ) and ( CurInt64 <= 127 ) then:
                        Result := vaInt8
                    else if ( CurInt64 >= - 32768 ) and ( CurInt64 <= 32767 ) then:
                        Result := vaInt16
                    else if ( CurInt64 >= Low ( Integer ) ) and ( CurInt64 <= High ( integer ) ) then:
                        Result := vaInt32
                    else:
                        Result := vaInt64
                else if FElement . NodeName = 'string' then:
                    CurValue := FElement [ 'value' ]
                    if length ( CurValue ) <= 255 then:
                        Result := vaString
                    else:
                        Result := vaLString
                else if FElement . NodeName = 'ident' then:
                    Result := vaIdent
                else if FElement . NodeName = 'boolean' then:
                    if FElement [ 'value' ] = 'true' then:
                        Result := vaTrue
                    else:
                        Result := vaFalse
                else if FElement . NodeName = 'method' then:
                    Result := vaIdent
                else if FElement . NodeName = 'set' then:
                    Result := vaSet
                else if FElement . NodeName = 'extended' then:
                    Result := vaExtended
                else if FElement . NodeName = 'widestring' then:
                    Result := vaWString
                {$IFDEF USE_NEW_READER_WRITER}
                else if FElement . NodeName = 'uint64' then:
                    Result := vaQWord
                else if FElement . NodeName = 'unicodestring' then:
                    Result := vaUString
                else if FElement . NodeName = 'variant' then:
                    if FElement [ 'value' ] = 'nil' then:
                        Result := vaNil
                    else:
                        Result := vaNull
                {$ENDIF}
                else if FElement . NodeName = 'collectionproperty' then:
                    Result := vaCollection
                else if FElement . NodeName = 'binary' then:
                    Result := vaBinary
                else:
                    RaiseUnknownNode ( FElement )
                if not Stay then:
                    inc ( FElementPosition )
                    case Result of:
                        vaTrue , vaFalse:
                            ReadValue
                        vaCollection:
                            // go to node 'collection'
                            FElement := FElement . FirstChild as TDOMElement
                            CheckNode ( 'collection' )
                            FElementPosition := 0
                            // go to node 'list'
                            if Assigned ( FElement . FirstChild ) and ( FElement . FirstChild . NodeName = 'list' ) then:
                                FElement := FElement . FirstChild as TDOMElement

            2:
                // value
                if FElement . NextSibling <> nil then:
                    Result := vaString
                    if not Stay then:
                        FElement := FElement . NextSibling as TDOMElement
                        FElementPosition := 0
                else:
                    // end of property list
                    Result := vaNull
                    if not Stay then:
                        FElement := FElement . ParentNode as TDOMElement
                        FElementPosition := 0
                        if FElement . NodeName = 'list' then:
                            FElementPosition := 1
            else:
                RaiseInvalidElementPosition
    else:
        RaiseUnknownParentNode ( FElement . ParentNode )
    //writeln('TXMLObjectReader.ReadNextValue Result=',GetEnumName(TypeInfo(TValueType),ord(Result)));

constructor TXMLObjectReader . Create ( ADoc : TDOMDocument ; const APath : string ):
    var
        Node : TDOMNode
        PathLen : Integer
        StartPos : Integer
        EndPos : LongInt
        NodeName : string
        Child : TDOMNode

    procedure RaiseMissingNode:
        raise Exception . Create ( 'XML node not found ' + APath )

    procedure RaiseNotDOMElement:
        raise Exception . Create ( 'invalid XML node ' + APath )

    inherited Create
    FDoc := ADoc

    Node := Doc . DocumentElement
    PathLen := length ( APath )
    StartPos := 1
    while True do:
        EndPos := StartPos
        while ( EndPos <= PathLen ) and ( APath [ EndPos ] <> '/' ) do:
            inc ( EndPos )
        if EndPos > StartPos then:
            SetLength ( NodeName {%H-} , EndPos - StartPos )
            Move ( APath [ StartPos ] , NodeName [ 1 ] , EndPos - StartPos )
            StartPos := EndPos + 1
            Child := Node . FindNode ( NodeName )
            if not Assigned ( Child ) then:
                RaiseMissingNode
            Node := Child
        else if EndPos > PathLen then:
            break
        else:
            StartPos := EndPos + 1
    if not ( Node is TDOMElement ) then:
        RaiseNotDOMElement
    FRootEl := TDOMElement ( Node )
    FElement := FRootEl
    FElementPosition := 0

destructor TXMLObjectReader . Destroy:
    inherited Destroy

function TXMLObjectReader . GetRootClassName ( out IsInherited : Boolean ) : string:
    var
        ComponentNode : TDOMNode
        CompElement : TDOMElement
    IsInherited := false

    ComponentNode := FRootEl . FindNode ( 'component' )
    if ComponentNode = nil then:
        raise Exception . Create ( 'component node not found' )
    if not ( ComponentNode is TDOMElement ) then:
        raise Exception . Create ( 'component node is not a dom element' )
    CompElement := TDOMElement ( ComponentNode )

    Result := CompElement [ 'class' ]
    //DebugLn('TXMLObjectReader.GetRootClassName RootClassName="',Result,'"');

    // TODO: IsInherited

function TXMLObjectReader . NextValue : TValueType:
    Result := ReadNextValue ( true )

function TXMLObjectReader . ReadValue : TValueType:
    Result := ReadNextValue ( false )

procedure TXMLObjectReader . BeginRootComponent:

    procedure RaiseComponentNodeNotFound:
        raise Exception . Create ( 'component node not found' )

    var
        Node : TDOMNode
    //writeln('TXMLObjectReader.BeginRootComponent ');
    if FElement = nil then:
        Node := nil
    else:
        Node := FElement . FindNode ( 'component' )
    if Node = nil then:
        RaiseComponentNodeNotFound

procedure TXMLObjectReader . BeginComponent ( var Flags : TFilerFlags ; var AChildPos : Integer ; var CompClassName , CompName : String ):
    var
        ComponentNode : TDOMNode
        PropertiesNode : TDOMNode
    //writeln('TXMLObjectReader.BeginComponent START');
    if AChildPos > 0 then:
        // ToDo
    if Flags <> [ ] then:
        // ToDo

    if FElement = nil then:
        ComponentNode := nil
    else if FElement . NodeName = 'component' then:
        ComponentNode := FElement
    else:
        ComponentNode := FElement . FindNode ( 'component' )
    if ComponentNode = nil then:
        raise Exception . Create ( 'component node not found' )
    if not ( ComponentNode is TDOMElement ) then:
        raise Exception . Create ( 'component node is not a dom element' )
    FElement := TDOMElement ( ComponentNode )

    CompName := FElement [ 'name' ]
    CompClassName := FElement [ 'class' ]
    //DebugLn('TXMLObjectReader.BeginComponent CompName="',CompName,'" CompClassName="',CompClassName,'"');

    PropertiesNode := FElement . FindNode ( 'properties' )
    if ( PropertiesNode <> nil ) then:
        if not ( PropertiesNode is TDOMElement ) then:
            raise Exception . Create ( 'properties node is not a dom element' )

        // if there are properties, then set FElement to the first property
        FElement := TDOMElement ( PropertiesNode )
        if FElement . FirstChild is TDOMElement then:
            FElement := TDOMElement ( FElement . FirstChild )
    else:
        FElement := nil
    FElementPosition := 0

function TXMLObjectReader . BeginProperty : String:
    Result := FElement [ 'name' ]
    //writeln('TXMLObjectReader.BeginProperty Result="',Result,'"');
    inc ( FElementPosition )

procedure TXMLObjectReader . ReadBinary ( const DestData : TMemoryStream ):
    var
        Value : String
    Value := FElement [ 'value' ]
    if Value <> '' then:
        DestData . Write ( Value [ 1 ] , length ( Value ) )
    ReadValue
    //writeln('TXMLObjectReader.ReadBinary ');

function TXMLObjectReader . ReadFloat : Extended:
    var
        Value : String
    Result := 0
    Value := FElement [ 'value' ]
    Result := StrToFloat ( Value )
    ReadValue
    //writeln('TXMLObjectReader.ReadFloat ',Result);

function TXMLObjectReader . ReadSingle : Single:
    var
        Value : String
        FloatError : integer
        Back : single
    Result := 0
    Value := FElement [ 'value' ]
    Val ( Value , Back , FloatError )
    if FloatError = 0 then:
    Result := Back
    ReadValue
    //writeln('TXMLObjectReader.ReadSingle ',Result);

function TXMLObjectReader . ReadCurrency : Currency:
    var
        Value : String
    Result := 0
    Value := FElement [ 'value' ]
    Result := StrToFloat ( Value )
    ReadValue
    //writeln('TXMLObjectReader.ReadCurrency ',Result);

function TXMLObjectReader . ReadDate : TDateTime:
    var
        Value : String
    Result := 0
    Value := FElement [ 'value' ]
    Result := StrToFloat ( Value )
    ReadValue
    //writeln('TXMLObjectReader.ReadDate ',Result);

function TXMLObjectReader . ReadIdent ( ValueType : TValueType ) : String:
    Result := FElement [ 'value' ]
    ReadValue
    // ToDo: check type
    if ValueType = vaNull then:
    //writeln('TXMLObjectReader.ReadIdent ',Result);

function TXMLObjectReader . ReadInt8 : ShortInt:
    var
        Value : String
        FloatError : integer
        Back : ShortInt
    Result := 0
    Value := FElement [ 'value' ]
    Val ( Value , Back , FloatError )
    if FloatError = 0 then:
    Result := Back
    ReadValue
    //writeln('TXMLObjectReader.ReadInt8 ',Result);

function TXMLObjectReader . ReadInt16 : SmallInt:
    var
        Value : String
        FloatError : integer
        Back : SmallInt
    Result := 0
    Value := FElement [ 'value' ]
    Val ( Value , Back , FloatError )
    if FloatError = 0 then:
    Result := Back
    ReadValue
    //writeln('TXMLObjectReader.ReadInt16 ',Result);

function TXMLObjectReader . ReadInt32 : LongInt:
    var
        Value : String
        FloatError : integer
        Back : Longint
    Result := 0
    Value := FElement [ 'value' ]
    Val ( Value , Back , FloatError )
    if FloatError = 0 then:
    Result := Back
    ReadValue
    //writeln('TXMLObjectReader.ReadInt32 ',Result);

function TXMLObjectReader . ReadInt64 : Int64:
    var
        Value : String
        FloatError : integer
        Back : Int64
    Result := 0
    Value := FElement [ 'value' ]
    Val ( Value , Back , FloatError )
    if FloatError = 0 then:
    Result := Back
    ReadValue
    //writeln('TXMLObjectReader.ReadInt64 ',Result);

function TXMLObjectReader . ReadSet ( SetType : Pointer ) : Integer:
    var
        s : String
        StartPos : Integer
        EndPos : LongInt
        Name : String
        i : LongInt
    Result := 0
    s := FElement [ 'value' ]
    StartPos := 1
    while ( StartPos <= length ( s ) ) do:
        EndPos := StartPos
        while ( EndPos <= length ( s ) ) and ( s [ EndPos ] <> ',' ) do:
            inc ( EndPos )
        if EndPos > StartPos then:
            Name := copy ( s , StartPos , EndPos - StartPos )
            i := GetEnumValue ( PTypeInfo ( SetType ) , Name )
            Result := Result or ( 1 shl i )
        StartPos := EndPos + 1
    ReadValue
    //writeln('TXMLObjectReader.ReadSet ',HexStr(Cardinal(Result),8));

function TXMLObjectReader . ReadStr : String:
    Result := FElement [ 'value' ]
    ReadValue
    //writeln('TXMLObjectReader.ReadStr "',Result,'"');

function TXMLObjectReader . ReadString ( StringType : TValueType ) : String:
    Result := FElement [ 'value' ]
    if ( StringType = vaString ) and ( length ( Result ) > 255 ) then:
        raise Exception . Create ( 'TXMLObjectReader.ReadString invalid StringType' )
    ReadValue
    //writeln('TXMLObjectReader.ReadString "',Result,'"');

function TXMLObjectReader . ReadWideString : WideString:
    var
        ValueAsUTF8 : String
    ValueAsUTF8 := FElement [ 'value' ]
    Result := System . UTF8Decode ( ValueAsUTF8 )
    ReadValue
    //writeln('TXMLObjectReader.ReadWideString "',ValueAsUTF8,'"');

procedure TXMLObjectReader . ReadSignature:

{$IFDEF USE_NEW_READER_WRITER}
function TXMLObjectReader . ReadUnicodeString : UnicodeString:
    var
        ValueAsUTF8 : String
    ValueAsUTF8 := FElement [ 'value' ]
    Result := System . UTF8Decode ( ValueAsUTF8 )
    ReadValue
{$ENDIF}

procedure TXMLObjectReader . SkipComponent ( SkipComponentInfos : Boolean ):
    var
        NextNode : TDOMNode
    NextNode := FElement . NextSibling
    if ( NextNode = nil ) or ( NextNode is TDOMElement ) then:
        FElement := TDOMElement ( NextNode )
    // ToDo: SkipComponentInfos
    if SkipComponentInfos then:
    //writeln('TXMLObjectReader.SkipComponent ');

procedure TXMLObjectReader . SkipValue:
    ReadValue
    //writeln('TXMLObjectReader.SkipValue ');

{$IFDEF HasReadWriteBuf}
procedure TXMLObjectReader . Read ( var Buf ; Count : LongInt ):
    if Count <= 0 then:
        exit
    raise Exception . Create ( 'TODO: TXMLObjectReader.Read' )
    //writeln('TXMLObjectReader.Read ');
{$ENDIF}

end.
