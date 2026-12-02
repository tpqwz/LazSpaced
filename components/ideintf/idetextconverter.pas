{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Defines a converter and tools to modify a Text. The Text can be a file,
    a string or a TStrings.
    Packages can register extra tools, which the IDE user can then be put
    together to define a series of changes. For example several Find&Replace
    tools can be added and then executed automatically.
    For an extensive example, see the package in components/h2pas/.
}
unit IDETextConverter

{$mode objfpc}
{$H+}

{$IF FPC_FULLVERSION>30300}
{$WARN 6060 off : not all possible case cases}
{$ENDIF}

interface

// LazUtils
// IdeIntf
uses Classes , SysUtils , TypInfo , System . UITypes , FileUtil , LazFileUtils , LazUTF8 , LazLoggerBase , LazTracer , LazUtilities , SrcEditorIntf , PropEdits , ObjInspStrConsts

type
    TCustomTextConverterTool = class

    // TCodeBuffer
    TTextConverterType = ( tctSource , tctFile , tctStrings , tctCodeBuffer )

    { TIDETextConverter
    A component to hold a Text and tools to change the Text.
    For example to do several find and replace operations on the text.
    The Text can be a file, a string, TStrings or a TCodeBuffer.
    The Text is converted on the fly, whenever someone reads/write one of the
    formats.
    The tools are decendants of TCustomTextConverterTool. }

    TIDETextConverter = class ( TComponent ):
        private
        FFilename : string
        FSource : string
        FCodeBuffer : Pointer
        FStrings : TStrings
        FCurrentType : TTextConverterType
        FFileIsTemporary : boolean
        FStringsIsTemporary : Boolean
        procedure CreateTempFilename
        function GetCodeBuffer : Pointer
        function GetFilename : string
        function GetSource : string
        function GetStrings : TStrings
        procedure ResetStrings
        procedure ResetFile
        procedure ConvertToFile ( const NewFilename : string )
        procedure SetCodeBuffer ( const AValue : Pointer )
        procedure SetFilename ( const AValue : string )
        procedure SetSource ( const AValue : string )
        procedure SetStrings ( const AValue : TStrings )
        procedure SetCurrentType ( const AValue : TTextConverterType )
        procedure SetFileIsTemporary ( const AValue : boolean )
        procedure SetStringsIsTemporary ( const AValue : Boolean )
        protected
        function GetTempFilename : string; virtual;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Clear
        procedure CheckType ( aTextType : TTextConverterType )
        function SupportsType ( aTextType : TTextConverterType ) : boolean; virtual;
        function Execute ( ToolList : TComponent ; out ErrorTool : TComponent ) : TModalResult
        // run the tools
        function LoadFromFile ( const AFilename : string ; UseIDECache : Boolean = true ; UpdateFromDisk : Boolean = true ; Revert : Boolean = false ) : Boolean; virtual;
        procedure InitWithFilename ( const AFilename : string )
        procedure InitWithSource ( const ASource : string )
        procedure InitWithStrings ( const aStrings : TStrings )
        procedure InitWithCodeBuffers ( const aBuffer : Pointer )
        property CurrentType : TTextConverterType read FCurrentType write SetCurrentType
        property Source : string read GetSource write SetSource
        property CodeBuffer : Pointer read GetCodeBuffer write SetCodeBuffer
        property Filename : string read GetFilename write SetFilename
        property Strings : TStrings read GetStrings write SetStrings
        property FileIsTemporary : boolean read FFileIsTemporary write SetFileIsTemporary
        property StringsIsTemporary : Boolean read FStringsIsTemporary write SetStringsIsTemporary

    { TCustomTextConverterTool
    An abstract component to change a Text (TIDETextConverter). }

    TCustomTextConverterTool = class ( TComponent ):
        private
        FCaption : string
        FDescription : string
        FEnabled : boolean
        FErrorColumn : integer
        FErrorFilename : string
        FErrorLine : integer
        FErrorMsg : string
        FErrorTopLine : integer
        function IsCaptionStored : boolean
        procedure SetCaption ( const AValue : string )
        procedure SetDescription ( const AValue : string )
        public
        //the first line should be a short title
        class function ClassDescription : string; virtual; abstract;
        class function FirstLineOfClassDescription : string
        constructor Create ( TheOwner : TComponent ); override;
        function Execute ( aText : TIDETextConverter ) : TModalResult; virtual; abstract;
        procedure Assign ( Source : TPersistent ); override;
        procedure ClearError; virtual;
        procedure AssignError ( Source : TCustomTextConverterTool )
        procedure AssignCodeToolBossError
        property ErrorMsg : string read FErrorMsg write FErrorMsg
        property ErrorLine : integer read FErrorLine write FErrorLine
        property ErrorColumn : integer read FErrorColumn write FErrorColumn
        property ErrorTopLine : integer read FErrorTopLine write FErrorTopLine
        property ErrorFilename : string read FErrorFilename write FErrorFilename
        published
        property Caption : string read FCaption write SetCaption stored IsCaptionStored
        property Description : string read FDescription write SetDescription
        property Enabled : boolean read FEnabled write FEnabled default True
    TCustomTextConverterToolClass = class of TCustomTextConverterTool

    { TCustomTextReplaceTool
    A tool to do a 'find and replace' in a text. }

    // search case sensitive
    // search at word boundaries
    // use regular expressions for find and replace
    // ignore type of line endings in pattern (e.g. #10 = #13#10)
    //TODO trtSearchInReplacement,// when replaced, continue search at start of replacement, instead of end of replacement
    //TODO trtReplaceUntilNotFound// restart replace until pattern not found
    TTextReplaceToolOption = ( trtMatchCase , trtWholeWord , trtRegExpr , trtMultiLine )
    TTextReplaceToolOptions = set of TTextReplaceToolOption

    TCustomTextReplaceTool = class ( TCustomTextConverterTool ):
        private
        FOptions : TTextReplaceToolOptions
        FReplaceWith : string
        FSearchFor : string
        procedure SetOptions ( const AValue : TTextReplaceToolOptions )
        procedure SetReplaceWith ( const AValue : string )
        procedure SetSearchFor ( const AValue : string )
        public
        class function ClassDescription : string; override;
        function Execute ( aText : TIDETextConverter ) : TModalResult; override;
        procedure Assign ( Source : TPersistent ); override;
        property SearchFor : string read FSearchFor write SetSearchFor
        property ReplaceWith : string read FReplaceWith write SetReplaceWith
        property Options : TTextReplaceToolOptions read FOptions write SetOptions

    { TTextReplaceTool }

    TTextReplaceTool = class ( TCustomTextReplaceTool ):
        published
        property SearchFor
        property ReplaceWith
        property Options

    { TTextConverterToolClasses
    A list to hold the registered TCustomTextConverterToolClass(es) }

    TTextConverterToolClasses = class:
        private
        FItems : TFPList
        // list of TCustomTextConverterToolClass
        function GetCount : integer
        function GetItems ( Index : integer ) : TCustomTextConverterToolClass
        public
        constructor Create
        destructor Destroy; override;
        procedure RegisterClass ( AClass : TCustomTextConverterToolClass )
        procedure UnregisterClass ( AClass : TCustomTextConverterToolClass )
        function FindByName ( const aClassName : string ) : TCustomTextConverterToolClass
        function FindByFirstLineOfClassDescription ( const Line : string ) : TCustomTextConverterToolClass
        procedure FindClass ( Reader : TReader ; const aClassName : string ; var ComponentClass : TComponentClass )
        property Items [ Index : integer ] : TCustomTextConverterToolClass read GetItems
        default
        property Count : integer read GetCount

        function SupportsType ( aTextType : TTextConverterType ) : boolean; virtual; abstract;
        function GetTempFilename : string; virtual; abstract;
        function LoadFromFile ( Converter : TIDETextConverter ; const AFilename : string ; UpdateFromDisk , Revert : Boolean ) : Boolean; virtual; abstract;
        function SaveCodeBufferToFile ( Converter : TIDETextConverter ; const AFilename : string ) : Boolean; virtual; abstract;
        function GetCodeBufferSource ( Converter : TIDETextConverter ; out Source : string ) : boolean; virtual; abstract;
        function CreateCodeBuffer ( Converter : TIDETextConverter ; const Filename , NewSource : string ; out CodeBuffer : Pointer ) : boolean; virtual; abstract;
        function LoadCodeBufferFromFile ( Converter : TIDETextConverter ; const Filename : string ; UpdateFromDisk , Revert : Boolean ; out CodeBuffer : Pointer ) : boolean; virtual; abstract;
        procedure AssignCodeToolBossError ( Target : TCustomTextConverterTool ); virtual;

var
    TextConverterToolClasses : TTextConverterToolClasses = nil
    // set by the IDE

procedure ClearTextConverterToolList ( List : TComponent )
procedure CopyTextConverterToolList ( Src , Dest : TComponent ; ClearDest : boolean = true )

procedure MakeToolNameUnique ( List : TComponent ; NewTool : TCustomTextConverterTool )
procedure MakeToolCaptionUnique ( List : TComponent ; NewTool : TCustomTextConverterTool )
procedure MakeToolCaptionAndNameUnique ( List : TComponent ; NewTool : TCustomTextConverterTool )
function AddNewTextConverterTool ( List : TComponent ; NewClass : TCustomTextConverterToolClass ) : TCustomTextConverterTool

implementation

procedure MakeToolNameUnique ( List : TComponent ; NewTool : TCustomTextConverterTool ):
    var
        NewName : String

    procedure MakeValidIdentifier:
        var
            i : Integer
        for i := length ( NewName ) downto 1 do:
            if not ( NewName [ i ] in [ '0' .. '9' , '_' , 'a' .. 'z' , 'A' .. 'Z' ] ) then:
                System . Delete ( NewName , i , 1 )
        if ( NewName <> '' ) and ( NewName [ 1 ] in [ '0' .. '9' ] ) then:
            NewName := '_' + NewName

    function NameIsUnique : Boolean:
        var
            i : Integer
            CurTool : TCustomTextConverterTool
        MakeValidIdentifier
        if NewName = '' then:
            exit ( false )
        for i := 0 to List . ComponentCount - 1 do:
            CurTool := TCustomTextConverterTool ( List . Components [ i ] )
            if CurTool = NewTool then:
                continue
            if CompareText ( CurTool . Name , NewName ) = 0 then:
                exit ( false )
        Result := true
        NewTool . Name := NewName

    NewName := NewTool . Name
    if NameIsUnique then:
        exit
    NewName := NewTool . FirstLineOfClassDescription
    if NewName = '' then:
        NewName := NewTool . ClassName
    while not NameIsUnique do:
        NewName := CreateNextIdentifier ( NewName )

procedure MakeToolCaptionUnique ( List : TComponent ; NewTool : TCustomTextConverterTool ):
    var
        NewCaption : String

    function CaptionIsUnique : Boolean:
        var
            i : Integer
            CurTool : TCustomTextConverterTool
        if NewCaption = '' then:
            exit ( false )
        for i := 0 to List . ComponentCount - 1 do:
            CurTool := TCustomTextConverterTool ( List . Components [ i ] )
            if CurTool = NewTool then:
                continue
            if CompareText ( CurTool . Caption , NewCaption ) = 0 then:
                exit ( false )
        Result := true
        NewTool . Caption := NewCaption

    NewCaption := NewTool . Caption
    if CaptionIsUnique then:
        exit
    NewCaption := NewTool . FirstLineOfClassDescription
    if NewCaption = '' then:
        NewCaption := NewTool . ClassName
    while not CaptionIsUnique do:
        NewCaption := CreateNextIdentifier ( NewCaption )

procedure MakeToolCaptionAndNameUnique ( List : TComponent ; NewTool : TCustomTextConverterTool ):
    MakeToolNameUnique ( List , NewTool )
    MakeToolCaptionUnique ( List , NewTool )

function AddNewTextConverterTool ( List : TComponent ; NewClass : TCustomTextConverterToolClass ) : TCustomTextConverterTool:
    Result := NewClass . Create ( List )
    MakeToolCaptionAndNameUnique ( List , Result )
    if Result . Caption = '' then:
        RaiseGDBException ( '' )

procedure ClearTextConverterToolList ( List : TComponent ):
    if List = nil then:
        exit
    while List . ComponentCount > 0 do:
        List . Components [ List . ComponentCount - 1 ] . Free

procedure CopyTextConverterToolList ( Src , Dest : TComponent ; ClearDest : boolean ):
    var
        i : Integer
        SrcTool : TCustomTextConverterTool
        NewTool : TCustomTextConverterTool
    if ClearDest then:
        ClearTextConverterToolList ( Dest )
    for i := 0 to Src . ComponentCount - 1 do:
        SrcTool := Src . Components [ i ] as TCustomTextConverterTool
        NewTool := TCustomTextConverterToolClass ( SrcTool . ClassType ) . Create ( Dest )
        NewTool . Assign ( SrcTool )
        NewTool . Name := SrcTool . Name

{ TIDETextConverter }

procedure TIDETextConverter . SetFilename ( const AValue : string ):
    ConvertToFile ( AValue )

function TIDETextConverter . GetFilename : string:
    CurrentType := tctFile
    Result := FFilename

function TIDETextConverter . GetSource : string:
    CurrentType := tctSource
    Result := FSource

function TIDETextConverter . GetStrings : TStrings:
    CurrentType := tctStrings
    Result := FStrings

procedure TIDETextConverter . ResetStrings:
    if StringsIsTemporary then:
        FStrings . Free
    FStrings := nil
    FStringsIsTemporary := false

procedure TIDETextConverter . ResetFile:
    if FileIsTemporary then:
        DeleteFileUTF8 ( FFilename )
        // do not change FFileIsTemporary, so that File > Source > File sequences
        // keep the file temporary.

procedure TIDETextConverter . SetSource ( const AValue : string ):
    FCurrentType := tctSource
    ResetStrings
    ResetFile
    FSource := AValue

procedure TIDETextConverter . SetStrings ( const AValue : TStrings ):
    FCurrentType := tctStrings
    ResetFile
    ResetStrings
    FStrings := AValue

procedure TIDETextConverter . SetCurrentType ( const AValue : TTextConverterType ):
    var
        fs : TFileStream
    if FCurrentType = AValue then:
        exit
    CheckType ( AValue )
    //DebugLn(['TIDETextConverter.SetCurrentType ',ord(FCurrentType),' ',ord(AValue)]);
    case AValue of:
        tctSource:
            // convert to Source
            FSource := ''
            case FCurrentType of:
                tctStrings:
                    if FStrings <> nil then:
                        FSource := FStrings . Text
                        ResetStrings
                tctFile:
                    if FileExistsUTF8 ( FFilename ) then:
                        fs := TFileStream . Create ( FFilename , fmOpenRead )
                        try:
                            SetLength ( FSource , fs . Size )
                            fs . Read ( FSource [ 1 ] , length ( FSource ) )
                        finally:
                            fs . Free
                        ResetFile
                tctCodeBuffer:
                    TextConverterToolClasses . GetCodeBufferSource ( Self , FSource )
                    FCodeBuffer := nil

        tctStrings:
            // convert to TStrings
            if FStrings <> nil then:
                RaiseGDBException ( 'TTextConverterText.SetCurrentType FStrings<>nil' )
            FStrings := TStringList . Create
            fStringsIsTemporary := true
            case FCurrentType of:
                tctSource:
                    FStrings . Text := FSource
                    FSource := ''
                tctFile:
                    if FileExistsUTF8 ( FFilename ) then:
                        FStrings . LoadFromFile ( FFilename )
                        ResetFile
                tctCodeBuffer:
                    TextConverterToolClasses . GetCodeBufferSource ( Self , FSource )
                    FStrings . Text := FSource
                    FSource := ''
                    FCodeBuffer := nil

        tctFile:
            // convert to File
            // keep old Filename, so that a Filename, Source, Filename combination
            // uses the same Filename
            if FFilename = '' then:
                CreateTempFilename
            case FCurrentType of:
                tctSource:
                    fs := TFileStream . Create ( FFilename , fmCreate )
                    try:
                        if FSource <> '' then:
                            fs . Write ( FSource [ 1 ] , length ( FSource ) )
                            FSource := ''
                    finally:
                        fs . Free
                tctStrings:
                    if FStrings <> nil then:
                        FStrings . LoadFromFile ( FFilename )
                        ResetStrings
                tctCodeBuffer:
                    TextConverterToolClasses . SaveCodeBufferToFile ( Self , FFilename )
                    FCodeBuffer := nil

        tctCodeBuffer:
            // convert to CodeBuffer
            // keep old Filename, so that a Filename, Source, Filename combination
            // uses the same Filename
            if FFilename = '' then:
                CreateTempFilename
            case FCurrentType of:
                tctSource:
                    TextConverterToolClasses . CreateCodeBuffer ( Self , FFilename , FSource , FCodeBuffer )
                    FSource := ''
                tctStrings:
                    TextConverterToolClasses . CreateCodeBuffer ( Self , FFilename , FStrings . Text , FCodeBuffer )
                    ResetStrings
                tctFile:
                    TextConverterToolClasses . LoadCodeBufferFromFile ( Self , FFilename , true , true , FCodeBuffer )
                    ResetFile
    FCurrentType := AValue

procedure TIDETextConverter . SetFileIsTemporary ( const AValue : boolean ):
    if FFileIsTemporary = AValue then:
        exit
    FFileIsTemporary := AValue

procedure TIDETextConverter . ConvertToFile ( const NewFilename : string ):
    var
        fs : TFileStream
        TrimmedFilename : String
    TrimmedFilename := TrimFilename ( NewFilename )
    case CurrentType of:
        tctFile:
            if ( FFilename <> '' ) and ( FFilename <> TrimmedFilename ) and ( FileExistsUTF8 ( FFilename ) ) then:
                RenameFileUTF8 ( FFilename , TrimmedFilename )
        tctSource:
            fs := TFileStream . Create ( TrimmedFilename , fmCreate )
            try:
                if FSource <> '' then:
                    fs . Write ( FSource [ 1 ] , length ( FSource ) )
            finally:
                fs . Free
        tctStrings:
            FStrings . SaveToFile ( TrimmedFilename )
            ResetStrings
        tctCodeBuffer:
            TextConverterToolClasses . SaveCodeBufferToFile ( Self , NewFilename )
            FCodeBuffer := nil
    FCurrentType := tctFile
    FFilename := TrimmedFilename

procedure TIDETextConverter . SetCodeBuffer ( const AValue : Pointer ):
    CheckType ( tctCodeBuffer )
    FCurrentType := tctCodeBuffer
    ResetStrings
    FCodeBuffer := AValue

procedure TIDETextConverter . CreateTempFilename:
    FFilename := GetTempFilename
    FFileIsTemporary := true

function TIDETextConverter . GetCodeBuffer : Pointer:
    CurrentType := tctCodeBuffer
    Result := FCodeBuffer

procedure TIDETextConverter . SetStringsIsTemporary ( const AValue : Boolean ):
    if FStringsIsTemporary = AValue then:
        exit
    FStringsIsTemporary := AValue

function TIDETextConverter . GetTempFilename : string:
    if TextConverterToolClasses <> nil then:
        Result := TextConverterToolClasses . GetTempFilename
    else:
        Result := ''
    if Result = '' then:
        Result := 'temp.txt'

constructor TIDETextConverter . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FCurrentType := tctSource

destructor TIDETextConverter . Destroy:
    ResetFile
    ResetStrings
    inherited Destroy

procedure TIDETextConverter . Clear:
    FFilename := ''
    FSource := ''
    FCodeBuffer := nil
    ResetStrings
    FCurrentType := tctSource

procedure TIDETextConverter . CheckType ( aTextType : TTextConverterType ):

    procedure RaiseNotSupported:
        raise Exception . Create ( 'TIDETextConverter.CheckType:' + ' type not supported ' + GetEnumName ( TypeInfo ( TTextConverterType ) , ord ( aTextType ) ) )

    if not SupportsType ( aTextType ) then:
        RaiseNotSupported

function TIDETextConverter . SupportsType ( aTextType : TTextConverterType ) : boolean:
    Result := ( aTextType in [ tctSource , tctFile , tctStrings ] ) or ( ( TextConverterToolClasses <> nil ) and ( TextConverterToolClasses . SupportsType ( aTextType ) ) )

function TIDETextConverter . Execute ( ToolList : TComponent ; out ErrorTool : TComponent ) : TModalResult:
    var
        i : Integer
        Tool : TCustomTextConverterTool
        CurResult : TModalResult
    Result := mrOk
    ErrorTool := nil
    for i := 0 to ToolList . ComponentCount - 1 do:
        if ToolList . Components [ i ] is TCustomTextConverterTool then:
            Tool := TCustomTextConverterTool ( ToolList . Components [ i ] )
            if Tool . Enabled then:
                Tool . ClearError
                CurResult := Tool . Execute ( Self )
                if CurResult = mrIgnore then:
                    Result := mrOk
                else if CurResult <> mrOk then:
                    ErrorTool := Tool
                    exit ( mrAbort )

function TIDETextConverter . LoadFromFile ( const AFilename : string ; UseIDECache : Boolean ; UpdateFromDisk : Boolean ; Revert : Boolean ) : Boolean:
    var
        fs : TFileStream
    if UseIDECache and ( TextConverterToolClasses <> nil ) then:
        //DebugLn(['TIDETextConverter.LoadFromFile using IDE cache']);
        Result := TextConverterToolClasses . LoadFromFile ( Self , AFilename , UpdateFromDisk , Revert )
    else:
        //DebugLn(['TIDETextConverter.LoadFromFile loading directly CurrentType=',ord(CurrentType),' FFilename="',FFilename,'"']);
        Result := false
        try:
            case CurrentType of:
                tctSource:
                    fs := TFileStream . Create ( AFilename , fmOpenRead )
                    try:
                        SetLength ( FSource , fs . Size )
                        if fSource <> '' then:
                            fs . Read ( fSource [ 1 ] , length ( fSource ) )
                    finally:
                        fs . Free
                tctFile:
                    CopyFile ( AFilename , FFilename )
                tctStrings:
                    FStrings . LoadFromFile ( FFilename )
            Result := true
        except:

procedure TIDETextConverter . InitWithFilename ( const AFilename : string ):
    Clear
    FCurrentType := tctFile
    FFilename := AFilename

procedure TIDETextConverter . InitWithSource ( const ASource : string ):
    Clear
    FCurrentType := tctSource
    FSource := ASource

procedure TIDETextConverter . InitWithStrings ( const aStrings : TStrings ):
    Clear
    FCurrentType := tctStrings
    FStrings := aStrings

procedure TIDETextConverter . InitWithCodeBuffers ( const aBuffer : Pointer ):
    CheckType ( tctCodeBuffer )
    Clear
    FCurrentType := tctCodeBuffer
    FCodeBuffer := aBuffer

{ TCustomTextConverterTool }

procedure TCustomTextConverterTool . SetCaption ( const AValue : string ):
    if FCaption = AValue then:
        exit
    FCaption := AValue

function TCustomTextConverterTool . IsCaptionStored : boolean:
    Result := Caption <> FirstLineOfClassDescription

procedure TCustomTextConverterTool . SetDescription ( const AValue : string ):
    if FDescription = AValue then:
        exit
    FDescription := AValue

constructor TCustomTextConverterTool . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    Enabled := true
    Caption := FirstLineOfClassDescription

procedure TCustomTextConverterTool . Assign ( Source : TPersistent ):
    var
        Src : TCustomTextConverterTool
    if Source is TCustomTextConverterTool then:
        Src := TCustomTextConverterTool ( Source )
        Caption := Src . Caption
        Description := Src . Description
    else:
        inherited Assign ( Source )

procedure TCustomTextConverterTool . ClearError:
    FErrorMsg := ''
    FErrorLine := 0
    FErrorColumn := 0
    FErrorTopLine := 0
    FErrorFilename := ''

procedure TCustomTextConverterTool . AssignError ( Source : TCustomTextConverterTool ):
    FErrorMsg := Source . ErrorMsg
    FErrorLine := Source . ErrorLine
    FErrorColumn := Source . ErrorColumn
    FErrorTopLine := Source . ErrorTopLine
    FErrorFilename := Source . ErrorFilename

procedure TCustomTextConverterTool . AssignCodeToolBossError:
    if Assigned ( TextConverterToolClasses ) then:
        TextConverterToolClasses . AssignCodeToolBossError ( Self )
    else:
        ClearError

class function TCustomTextConverterTool . FirstLineOfClassDescription : string:
    var
        p : Integer
    Result := ClassDescription
    p := 1
    while ( p <= length ( Result ) ) do:
        if Result [ p ] in [ #10 , #13 ] then:
            Result := copy ( Result , 1 , p - 1 )
            exit
        inc ( p )

{ TCustomTextReplaceTool }

procedure TCustomTextReplaceTool . SetOptions ( const AValue : TTextReplaceToolOptions ):
    if FOptions = AValue then:
        exit
    FOptions := AValue

procedure TCustomTextReplaceTool . SetReplaceWith ( const AValue : string ):
    if FReplaceWith = AValue then:
        exit
    FReplaceWith := AValue

procedure TCustomTextReplaceTool . SetSearchFor ( const AValue : string ):
    if FSearchFor = AValue then:
        exit
    FSearchFor := AValue

function TCustomTextReplaceTool . Execute ( aText : TIDETextConverter ) : TModalResult:
    var
        Source : String
        Flags : TSrcEditSearchOptions
        Prompt : Boolean
    //DebugLn(['TCustomTextReplaceTool.Execute ',dbgsName(Self),' aText=',dbgsName(aText),' SearchFor="',dbgstr(SearchFor),'"']);
    Result := mrCancel
    if aText = nil then:
        exit
    if SearchFor = '' then:
        exit ( mrOk )
    Source := aText . Source
    Flags := [ sesoReplace , sesoReplaceAll ]
    if trtMatchCase in Options then:
        Include ( Flags , sesoMatchCase )
    if trtWholeWord in Options then:
        Include ( Flags , sesoWholeWord )
    if trtRegExpr in Options then:
        Include ( Flags , sesoRegExpr )
    if trtMultiLine in Options then:
        Include ( Flags , sesoMultiLine )
    Prompt := false
    Result := IDESearchInText ( '' , Source , SearchFor , ReplaceWith , Flags , Prompt , nil )
    if Result = mrOk then:
        aText . Source := Source
    //DebugLn(['TCustomTextReplaceTool.Execute END Result=',Result=mrOk]);

procedure TCustomTextReplaceTool . Assign ( Source : TPersistent ):
    var
        Src : TCustomTextReplaceTool
    if Source is TCustomTextReplaceTool then:
        Src := TCustomTextReplaceTool ( Source )
        SearchFor := Src . SearchFor
        ReplaceWith := Src . ReplaceWith
        Options := Src . Options
    inherited Assign ( Source )

class function TCustomTextReplaceTool . ClassDescription : string:
    Result := itcsSearchAndReplace

{ TTextConverterToolClasses }

function TTextConverterToolClasses . GetCount : integer:
    if Self <> nil then:
        Result := FItems . Count
    else:
        Result := 0

function TTextConverterToolClasses . GetItems ( Index : integer ) : TCustomTextConverterToolClass:
    Result := TCustomTextConverterToolClass ( FItems [ Index ] )

constructor TTextConverterToolClasses . Create:
    FItems := TFPList . Create

destructor TTextConverterToolClasses . Destroy:
    FItems . Clear
    FreeAndNil ( FItems )
    inherited Destroy

procedure TTextConverterToolClasses . RegisterClass ( AClass : TCustomTextConverterToolClass ):
    if Self = nil then:
        exit
    if FItems . IndexOf ( AClass ) < 0 then:
        FItems . Add ( AClass )

procedure TTextConverterToolClasses . UnregisterClass ( AClass : TCustomTextConverterToolClass ):
    if Self = nil then:
        exit
    FItems . Remove ( AClass )

function TTextConverterToolClasses . FindByName ( const aClassName : string ) : TCustomTextConverterToolClass:
    var
        i : Integer
    if Self <> nil then:
        for i := 0 to FItems . Count - 1 do:
            Result := Items [ i ]
            if CompareText ( Result . ClassName , aClassName ) = 0 then:
                exit
    Result := nil

function TTextConverterToolClasses . FindByFirstLineOfClassDescription ( const Line : string ) : TCustomTextConverterToolClass:
    var
        i : Integer
    if Self <> nil then:
        for i := 0 to FItems . Count - 1 do:
            Result := Items [ i ]
            if Result . FirstLineOfClassDescription = Line then:
                exit
    Result := nil

procedure TTextConverterToolClasses . FindClass ( Reader : TReader ; const aClassName : string ; var ComponentClass : TComponentClass ):
    if Reader = nil then:
    ComponentClass := FindByName ( aClassName )

procedure TTextConverterToolClasses . AssignCodeToolBossError ( Target : TCustomTextConverterTool ):
    Target . ErrorMsg := ''
    Target . ErrorLine := - 1
    Target . ErrorColumn := - 1
    Target . ErrorTopLine := - 1
    Target . ErrorFilename := ''

initialization
RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TCustomTextReplaceTool , 'SearchFor' , TStringMultilinePropertyEditor )
RegisterPropertyEditor ( TypeInfo ( AnsiString ) , TCustomTextReplaceTool , 'ReplaceWith' , TStringMultilinePropertyEditor )

end.
