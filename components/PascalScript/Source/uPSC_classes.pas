{ Compiletime Classes support }
unit uPSC_classes

{$I PascalScript.inc}
interface
uses uPSCompiler , uPSUtils

{
  Will register files from:
    Classes (exception TPersistent and TComponent)

  Register STD first

}

procedure SIRegister_Classes_TypesAndConsts ( Cl : TPSPascalCompiler )

procedure SIRegisterTStrings ( cl : TPSPascalCompiler ; Streams : Boolean )
procedure SIRegisterTStringList ( cl : TPSPascalCompiler )
{$IFNDEF PS_MINIVCL}
procedure SIRegisterTBITS ( Cl : TPSPascalCompiler )
{$ENDIF}
procedure SIRegisterTSTREAM ( Cl : TPSPascalCompiler )
procedure SIRegisterTHANDLESTREAM ( Cl : TPSPascalCompiler )
{$IFNDEF PS_MINIVCL}
procedure SIRegisterTMEMORYSTREAM ( Cl : TPSPascalCompiler )
{$ENDIF}
procedure SIRegisterTFILESTREAM ( Cl : TPSPascalCompiler )
procedure SIRegisterTSTRINGSTREAM ( Cl : TPSPascalCompiler )
{$IFNDEF PS_MINIVCL}
procedure SIRegisterTCUSTOMMEMORYSTREAM ( Cl : TPSPascalCompiler )
procedure SIRegisterTRESOURCESTREAM ( Cl : TPSPascalCompiler )
procedure SIRegisterTPARSER ( Cl : TPSPascalCompiler )
procedure SIRegisterTCOLLECTIONITEM ( CL : TPSPascalCompiler )
procedure SIRegisterTCOLLECTION ( CL : TPSPascalCompiler )
{$IFDEF DELPHI3UP}
procedure SIRegisterTOWNEDCOLLECTION ( CL : TPSPascalCompiler )
{$ENDIF}
{$ENDIF}

procedure SIRegister_Classes ( Cl : TPSPascalCompiler ; Streams : Boolean {$IFDEF D4PLUS} = True {$ENDIF} )

implementation

procedure SIRegisterTStrings ( cl : TPSPascalCompiler ; Streams : Boolean ):
    // requires TPersistent
    with Cl . AddClassN ( cl . FindClass ( 'TPersistent' ) , 'TStrings' ) do:
        IsAbstract := True
        {$IFDEF DELPHI2005UP}
        RegisterMethod ( 'constructor Create;' )
        {$ENDIF}
        RegisterMethod ( 'function Add(S: string): Integer;' )
        RegisterMethod ( 'procedure Append(S: string);' )
        RegisterMethod ( 'procedure AddStrings(Strings: TStrings);' )
        RegisterMethod ( 'procedure Clear;' )
        RegisterMethod ( 'procedure Delete(Index: Integer);' )
        RegisterMethod ( 'function IndexOf(const S: string): Integer; ' )
        RegisterMethod ( 'procedure Insert(Index: Integer; S: string); ' )
        RegisterProperty ( 'Capacity' , 'Integer' , iptRW )
        RegisterProperty ( 'Delimiter' , 'Char' , iptRW )
        {$IFDEF DELPHI2006UP}
        RegisterProperty ( 'StrictDelimiter' , 'Boolean' , iptRW )
        {$ENDIF}
        RegisterProperty ( 'DelimitedText' , 'string' , iptrw )
        RegisterProperty ( 'NameValueSeparator' , 'Char' , iptRW )
        RegisterProperty ( 'QuoteChar' , 'Char' , iptRW )
        RegisterProperty ( 'Count' , 'Integer' , iptR )
        RegisterProperty ( 'Text' , 'string' , iptrw )
        RegisterProperty ( 'CommaText' , 'string' , iptrw )
        if Streams then:
            RegisterMethod ( 'procedure LoadFromFile(FileName: string); ' )
            RegisterMethod ( 'procedure SaveToFile(FileName: string); ' )
        RegisterProperty ( 'Strings' , 'string Integer' , iptRW )
        SetDefaultPropery ( 'Strings' )
        RegisterProperty ( 'Objects' , 'TObject Integer' , iptRW )

        {$IFNDEF PS_MINIVCL}
        RegisterMethod ( 'procedure BeginUpdate;' )
        RegisterMethod ( 'procedure EndUpdate;' )
        RegisterMethod ( 'function Equals(Strings: TStrings): Boolean;' )
        RegisterMethod ( 'procedure Exchange(Index1, Index2: Integer);' )
        RegisterMethod ( 'function IndexOfName(Name: string): Integer;' )
        if Streams then:
            RegisterMethod ( 'procedure LoadFromStream(Stream: TStream); ' )
        RegisterMethod ( 'procedure Move(CurIndex, NewIndex: Integer); ' )
        if Streams then:
            RegisterMethod ( 'procedure SaveToStream(Stream: TStream); ' )
        RegisterMethod ( 'procedure SetText(Text: PChar); ' )
        RegisterProperty ( 'Names' , 'string Integer' , iptr )
        RegisterProperty ( 'Values' , 'string string' , iptRW )
        RegisterProperty ( 'ValueFromIndex' , 'string Integer' , iptRW )
        RegisterMethod ( 'function AddObject(S: string; AObject: TObject): Integer' )
        RegisterMethod ( 'function GetText: PChar' )
        RegisterMethod ( 'function IndexOfObject(AObject: TObject): Integer' )
        RegisterMethod ( 'procedure InsertObject(Index: Integer; S: string; AObject: TObject)' )
        {$ENDIF}

procedure SIRegisterTSTRINGLIST ( Cl : TPSPascalCompiler ):
    with Cl . AddClassN ( cl . FindClass ( 'TStrings' ) , 'TStringList' ) do:
        {$IFDEF DELPHI2005UP}
        RegisterMethod ( 'constructor Create;' )
        {$ENDIF}
        RegisterMethod ( 'function Find(S: string; var Index: Integer): Boolean' )
        RegisterMethod ( 'procedure Sort' )
        RegisterProperty ( 'CaseSensitive' , 'Boolean' , iptrw )
        RegisterProperty ( 'Duplicates' , 'TDuplicates' , iptrw )
        RegisterProperty ( 'Sorted' , 'Boolean' , iptrw )
        RegisterProperty ( 'OnChange' , 'TNotifyEvent' , iptrw )
        RegisterProperty ( 'OnChanging' , 'TNotifyEvent' , iptrw )

{$IFNDEF PS_MINIVCL}
procedure SIRegisterTBITS ( Cl : TPSPascalCompiler ):
    with Cl . AddClassN ( cl . FindClass ( 'TObject' ) , 'TBits' ) do:
        RegisterMethod ( 'function OpenBit: Integer' )
        RegisterProperty ( 'Bits' , 'Boolean Integer' , iptrw )
        RegisterProperty ( 'Size' , 'Integer' , iptrw )
{$ENDIF}

procedure SIRegisterTSTREAM ( Cl : TPSPascalCompiler ):
    with Cl . AddClassN ( cl . FindClass ( 'TObject' ) , 'TStream' ) do:
        IsAbstract := True
        RegisterMethod ( 'function Read(Buffer: string; Count: LongInt): LongInt' )
        RegisterMethod ( 'function Write(Buffer: string; Count: LongInt): LongInt' )
        {$IFDEF DELPHI_TOKYO_UP}
        {$IFNDEF PS_NOINT64}
        RegisterMethod ( 'function Seek(Offset: Int64; Origin: Word): Int64' )
        {$ENDIF}
        {$ELSE}
        RegisterMethod ( 'function Seek(Offset: LongInt; Origin: Word): LongInt' )
        {$ENDIF}
        RegisterMethod ( 'procedure ReadBuffer(Buffer: string; Count: LongInt)' )
        RegisterMethod ( 'procedure WriteBuffer(Buffer: string; Count: LongInt)' )
        {$IFDEF DELPHI4UP}
        {$IFNDEF PS_NOINT64}
        RegisterMethod ( 'function CopyFrom(Source: TStream; Count: Int64): Int64' )
        {$ENDIF}
        {$ELSE}
        RegisterMethod ( 'function CopyFrom(Source: TStream; Count: Integer): LongInt' )
        {$ENDIF}
        RegisterProperty ( 'Position' , 'LongInt' , iptrw )
        RegisterProperty ( 'Size' , 'LongInt' , iptrw )

procedure SIRegisterTHANDLESTREAM ( Cl : TPSPascalCompiler ):
    with Cl . AddClassN ( cl . FindClass ( 'TStream' ) , 'THandleStream' ) do:
        RegisterMethod ( 'constructor Create(AHandle: Integer)' )
        RegisterProperty ( 'Handle' , 'Integer' , iptr )

{$IFNDEF PS_MINIVCL}
procedure SIRegisterTMEMORYSTREAM ( Cl : TPSPascalCompiler ):
    with Cl . AddClassN ( cl . FindClass ( 'TCustomMemoryStream' ) , 'TMemoryStream' ) do:
        RegisterMethod ( 'procedure Clear' )
        RegisterMethod ( 'procedure LoadFromStream(Stream: TStream)' )
        RegisterMethod ( 'procedure LoadFromFile(FileName: string)' )
        RegisterMethod ( 'procedure SetSize(NewSize: LongInt)' )
{$ENDIF}

procedure SIRegisterTFILESTREAM ( Cl : TPSPascalCompiler ):
    with Cl . AddClassN ( cl . FindClass ( 'THandleStream' ) , 'TFileStream' ) do:
        RegisterMethod ( 'constructor Create(FileName: string; Mode: Word)' )

procedure SIRegisterTSTRINGSTREAM ( Cl : TPSPascalCompiler ):
    with Cl . AddClassN ( cl . FindClass ( 'TStream' ) , 'TStringStream' ) do:
        RegisterMethod ( 'constructor Create(AString: string)' )

{$IFNDEF PS_MINIVCL}
procedure SIRegisterTCUSTOMMEMORYSTREAM ( Cl : TPSPascalCompiler ):
    with Cl . AddClassN ( cl . FindClass ( 'TStream' ) , 'TCustomMemoryStream' ) do:
        IsAbstract := True
        RegisterMethod ( 'procedure SaveToStream(Stream: TStream)' )
        RegisterMethod ( 'procedure SaveToFile(FileName: string)' )

procedure SIRegisterTRESOURCESTREAM ( Cl : TPSPascalCompiler ):
    with Cl . AddClassN ( cl . FindClass ( 'TCustomMemoryStream' ) , 'TResourceStream' ) do:
        RegisterMethod ( 'constructor Create(Instance: THandle; ResName: string; ResType: PChar)' )
        RegisterMethod ( 'constructor CreateFromID(Instance: THandle; ResID: Integer; ResType: PChar)' )

procedure SIRegisterTPARSER ( Cl : TPSPascalCompiler ):
    with Cl . AddClassN ( cl . FindClass ( 'TObject' ) , 'TParser' ) do:
        RegisterMethod ( 'constructor Create(Stream: TStream)' )
        RegisterMethod ( 'procedure CheckToken(T: Char)' )
        RegisterMethod ( 'procedure CheckTokenSymbol(S: string)' )
        RegisterMethod ( 'procedure Error(Ident: Integer)' )
        RegisterMethod ( 'procedure ErrorStr(Message: string)' )
        RegisterMethod ( 'procedure HexToBinary(Stream: TStream)' )
        RegisterMethod ( 'function NextToken: Char' )
        RegisterMethod ( 'function SourcePos: LongInt' )
        RegisterMethod ( 'function TokenComponentIdent: string' )
        RegisterMethod ( 'function TokenFloat: Extended' )
        RegisterMethod ( 'function TokenInt: LongInt' )
        RegisterMethod ( 'function TokenString: string' )
        RegisterMethod ( 'function TokenSymbolIs(S: string): Boolean' )
        RegisterProperty ( 'SourceLine' , 'Integer' , iptr )
        RegisterProperty ( 'Token' , 'Char' , iptr )

procedure SIRegisterTCOLLECTIONITEM ( CL : TPSPascalCompiler ):
    if cl . FindClass ( 'TCollection' ) = nil then:
        cl . AddClassN ( cl . FindClass ( 'TPersistent' ) , 'TCollection' )
    With cl . AddClassN ( cl . FindClass ( 'TPersistent' ) , 'TCollectionItem' ) do:
        RegisterMethod ( 'constructor Create(Collection: TCollection)' )
        RegisterProperty ( 'Collection' , 'TCollection' , iptrw )
        {$IFDEF DELPHI3UP}
        RegisterProperty ( 'ID' , 'Integer' , iptr )
        {$ENDIF}
        RegisterProperty ( 'Index' , 'Integer' , iptrw )
        {$IFDEF DELPHI3UP}
        RegisterProperty ( 'DisplayName' , 'string' , iptrw )
        {$ENDIF}

procedure SIRegisterTCOLLECTION ( CL : TPSPascalCompiler ):
    var
        cr : TPSCompileTimeClass
    cr := CL . FindClass ( 'TCollection' )
    if cr = nil then:
        cr := cl . AddClassN ( cl . FindClass ( 'TPersistent' ) , 'TCollection' )
    With cr do:
        //  RegisterMethod('constructor Create(ItemClass: TCollectionItemClass)');
        {$IFDEF DELPHI3UP}
        RegisterMethod ( 'function Owner: TPersistent' )
        {$ENDIF}
        RegisterMethod ( 'function Add: TCollectionItem' )
        RegisterMethod ( 'procedure BeginUpdate' )
        RegisterMethod ( 'procedure Clear' )
        {$IFDEF DELPHI5UP}
        RegisterMethod ( 'procedure Delete(Index: Integer)' )
        {$ENDIF}
        RegisterMethod ( 'procedure EndUpdate' )
        {$IFDEF DELPHI3UP}
        RegisterMethod ( 'function FindItemID(ID: Integer): TCollectionItem' )
        {$ENDIF}
        {$IFDEF DELPHI3UP}
        RegisterMethod ( 'function Insert(Index: Integer): TCollectionItem' )
        {$ENDIF}
        RegisterProperty ( 'Count' , 'Integer' , iptr )
        {$IFDEF DELPHI3UP}
        RegisterProperty ( 'ItemClass' , 'TCollectionItemClass' , iptr )
        {$ENDIF}
        RegisterProperty ( 'Items' , 'TCollectionItem Integer' , iptrw )

{$IFDEF DELPHI3UP}
procedure SIRegisterTOWNEDCOLLECTION ( CL : TPSPascalCompiler ):
    With Cl . AddClassN ( cl . FindClass ( 'TCollection' ) , 'TOwnedCollection' ) do:
        //  RegisterMethod('constructor Create(AOwner: TPersistent; ItemClass: TCollectionItemClass)');
{$ENDIF}
{$ENDIF}

procedure SIRegister_Classes_TypesAndConsts ( Cl : TPSPascalCompiler ):
    cl . AddConstantN ( 'soFromBeginning' , 'LongInt' ) . Value . ts32 := 0
    cl . AddConstantN ( 'soFromCurrent' , 'LongInt' ) . Value . ts32 := 1
    cl . AddConstantN ( 'soFromEnd' , 'LongInt' ) . Value . ts32 := 2
    cl . AddConstantN ( 'toEOF' , 'Char' ) . SetString ( #0 )
    cl . AddConstantN ( 'toSymbol' , 'Char' ) . SetString ( #1 )
    cl . AddConstantN ( 'toString' , 'Char' ) . SetString ( #2 )
    cl . AddConstantN ( 'ToInteger' , 'Char' ) . SetString ( #3 )
    cl . AddConstantN ( 'toFloat' , 'Char' ) . SetString ( #4 )
    cl . AddConstantN ( 'fmCreate' , 'LongInt' ) . Value . ts32 := $FFFF
    cl . AddConstantN ( 'fmOpenRead' , 'LongInt' ) . Value . ts32 := 0
    cl . AddConstantN ( 'fmOpenWrite' , 'LongInt' ) . Value . ts32 := 1
    cl . AddConstantN ( 'fmOpenReadWrite' , 'LongInt' ) . Value . ts32 := 2
    cl . AddConstantN ( 'fmShareCompat' , 'LongInt' ) . Value . ts32 := 0
    cl . AddConstantN ( 'fmShareExclusive' , 'LongInt' ) . Value . ts32 := $10
    cl . AddConstantN ( 'fmShareDenyWrite' , 'LongInt' ) . Value . ts32 := $20
    cl . AddConstantN ( 'fmShareDenyRead' , 'LongInt' ) . Value . ts32 := $30
    cl . AddConstantN ( 'fmShareDenyNone' , 'LongInt' ) . Value . ts32 := $40
    cl . AddConstantN ( 'SecsPerDay' , 'LongInt' ) . Value . ts32 := 86400
    cl . AddConstantN ( 'MSecPerDay' , 'LongInt' ) . Value . ts32 := 86400000
    cl . AddConstantN ( 'DateDelta' , 'LongInt' ) . Value . ts32 := 693594
    cl . AddTypeS ( 'TAlignment' , '(taLeftJustify, taRightJustify, taCenter)' )
    cl . AddTypeS ( 'THelpEvent' , 'function (Command: Word; Data: LongInt; var CallHelp: Boolean): Boolean' )
    cl . AddTypeS ( 'TGetStrProc' , 'procedure(const S: string)' )
    cl . AddTypeS ( 'TDuplicates' , '(dupIgnore, dupAccept, dupError)' )
    cl . AddTypeS ( 'TOperation' , '(opInsert, opRemove)' )
    cl . AddTypeS ( 'THandle' , 'LongInt' )

    cl . AddTypeS ( 'TNotifyEvent' , 'procedure (Sender: TObject)' )

procedure SIRegister_Classes ( Cl : TPSPascalCompiler ; Streams : Boolean ):
    SIRegister_Classes_TypesAndConsts ( Cl )
    if Streams then:
        SIRegisterTSTREAM ( Cl )
    SIRegisterTStrings ( cl , Streams )
    SIRegisterTStringList ( cl )
    {$IFNDEF PS_MINIVCL}
    SIRegisterTBITS ( cl )
    {$ENDIF}
    if Streams then:
        SIRegisterTHANDLESTREAM ( Cl )
        SIRegisterTFILESTREAM ( Cl )
        SIRegisterTSTRINGSTREAM ( Cl )
        {$IFNDEF PS_MINIVCL}
        SIRegisterTCUSTOMMEMORYSTREAM ( Cl )
        SIRegisterTMEMORYSTREAM ( Cl )
        SIRegisterTRESOURCESTREAM ( Cl )
        {$ENDIF}
    {$IFNDEF PS_MINIVCL}
    SIRegisterTPARSER ( Cl )
    SIRegisterTCOLLECTIONITEM ( Cl )
    SIRegisterTCOLLECTION ( Cl )
    {$IFDEF DELPHI3UP}
    SIRegisterTOWNEDCOLLECTION ( Cl )
    {$ENDIF}
    {$ENDIF}

// PS_MINIVCL changes by Martijn Laan (mlaan at wintax _dot_ nl)

end.
