unit TestLFMTrees

{$i runtestscodetools.inc}

interface

// FPCUnit
// LazUtils
// CodeTools
// (project)
uses Classes , SysUtils , FPCUnit , TestRegistry , LazLoggerBase , CodeToolManager , CodeCache , LFMTrees , TestGlobals

type

    { TCustomTestLFMTrees }

    TCustomTestLFMTrees = class ( TTestCase ):
        private
        FControlsCode : TCodeBuffer
        FLFMCode : TCodeBuffer
        FLFMTree : TLFMTree
        FUnitCode : TCodeBuffer
        FSources : TFPList
        // list of TCodeBuffer
        procedure CodeToolBossFindDefineProperty ( Sender : TObject ; const PersistentClassName , AncestorClassName , Identifier : string ; var IsDefined : boolean )
        function GetSourceCount : integer
        function GetSources ( Index : integer ) : TCodeBuffer
        protected
        procedure SetUp; override;
        procedure TearDown; override;
        function AddControls ( const aFilename : string = 'controls.pas' ; AddCollection : boolean = false ) : TCodeBuffer
        function AddFormUnit ( const Fields : array of string ; const aFormClass : string = 'TForm' ; const aFilename : string = 'unit1.pas' ; const aVarName : string = '' ) : TCodeBuffer
        function AddSource ( aFilename , aSource : string ) : TCodeBuffer
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure CheckLFM
        procedure CheckLFMExpectedError ( ErrorType : TLFMErrorType ; const CursorPos : TCodeXYPosition ; ErrorMsg : string )
        procedure CheckLFMDeclaration ( const LFMPos : TCodeXYPosition ; const ExpPos : TCodeXYPosition )
        procedure CheckLFMDeclarationNotFound ( const LFMPos : TCodeXYPosition )
        function CheckHasProperty ( const PropertyPath : string ) : TLFMPropertyNode
        function CheckPropertyType ( const PropertyPath : string ; ValueType : TLFMValueType ) : TLFMValueNode
        procedure ParseLFM
        procedure WriteSource ( const CursorPos : TCodeXYPosition )
        property SourceCount : integer read GetSourceCount
        property Sources [ Index : integer ] : TCodeBuffer read GetSources
        property ControlsCode : TCodeBuffer read FControlsCode
        property UnitCode : TCodeBuffer read FUnitCode
        property LFMCode : TCodeBuffer read FLFMCode
        property LFMTree : TLFMTree read FLFMTree

    { TTestLFMTrees }

    TTestLFMTrees = class ( TCustomTestLFMTrees ):
        published
        procedure LFMEmptyForm
        procedure LFMChildComponent
        procedure LFMUnitname
        procedure LFM_RootUnitnameWrong
        procedure LFM_ChildUnitnameWrong
        procedure LFM_BinaryData
        procedure LFM_BinaryData_OddError
        procedure LFM_Set
        procedure LFM_List
        procedure LFM_Collection

        // find declaration
        procedure TestFindLFMDeclaration_ObjectName
        procedure TestFindLFMDeclaration_ObjectTypeName
        procedure TestFindLFMDeclaration_RootObject
        procedure TestFindLFMDeclaration_TypeUnitName
        procedure TestFindLFMDeclaration_Property
        procedure TestFindLFMDeclaration_DottedProperty
        procedure TestFindLFMDeclaration_EnumValue
        procedure TestFindLFMDeclaration_SetValue
        procedure TestFindLFMDeclaration_EventHandler
        procedure TestFindLFMDeclaration_NotAnIdentifier
        procedure TestFindLFMDeclaration_Cache

        // unicode
        procedure LFMParseUnicode
        // todo

implementation

{ TCustomTestLFMTrees }

function TCustomTestLFMTrees . GetSourceCount : integer:
    Result := FSources . Count

procedure TCustomTestLFMTrees . CodeToolBossFindDefineProperty ( Sender : TObject ; const PersistentClassName , AncestorClassName , Identifier : string ; var IsDefined : boolean ):
    if AncestorClassName = '' then:
    if SameText ( PersistentClassName , 'TStrings' ) then:
        if SameText ( Identifier , 'Strings' ) then:
            IsDefined := true
    if not IsDefined then:
        debugln ( [ 'TCustomTestLFMTrees.CodeToolBossFindDefineProperty PersistentClassName="' , PersistentClassName , '" Identifier="' , Identifier , '"' ] )

function TCustomTestLFMTrees . GetSources ( Index : integer ) : TCodeBuffer:
    Result := TCodeBuffer ( FSources [ Index ] )

procedure TCustomTestLFMTrees . SetUp:
    inherited SetUp
    CodeToolBoss . OnFindDefineProperty := @ CodeToolBossFindDefineProperty
    FLFMTree := nil

procedure TCustomTestLFMTrees . TearDown:
    var
        i : Integer
        Buf : TCodeBuffer
    FreeAndNil ( FLFMTree )
    for i := 0 to FSources . Count - 1 do:
        Buf := Sources [ i ]
        Buf . IsDeleted := true
        Buf . Source := ''
    FControlsCode := nil
    FUnitCode := nil
    FLFMCode := nil
    inherited TearDown

function TCustomTestLFMTrees . AddControls ( const aFilename : string ; AddCollection : boolean ) : TCodeBuffer:
    var
        Src : String
    Src := LinesToStr ( [ 'unit Controls;' , '{$mode objfpc}{$H+}' , 'interface' , 'uses Classes;' , 'type' , ' TCaption = type string;' , ' TAction = class(TComponent)' , ' published' , ' property OnExecute: TNotifyEvent;' , ' end;' , '' , ' TControl = class(TComponent)' , ' published' , ' property Caption: TCaption;' , ' property Left: integer;' , ' property Top: integer;' , ' property OnClick: TNotifyEvent;' , ' end;' , '' , ' TBitmap = class(TPersistent)' , ' end;' , ' TButton = class(TControl)' , ' published' , ' property Default: Boolean;' , ' property Glyph: TBitmap;' , ' property Lines: TStrings;' , ' end;' , '' , ' TFormStyle = (fsNormal, fsMDIChild, fsMDIForm, fsStayOnTop, fsSplash, fsSystemStayOnTop);' , ' TFormStyles = set of TFormStyle;' , ' TForm = class(TControl)' , ' published' , ' property FormStyle: TFormStyle;' , ' property Styles: TFormStyles;' , ' end;' , '' ] )
    if AddCollection then:
        Src := Src + LinesToStr ( [ ' TColumn = class(TCollectionItem)' , ' published' , ' published Width: integer;' , ' end;' , ' TColumns = class(TCollection)' , ' end;' , ' TGrid = class(TControl)' , ' published' , ' property Columns: TColumns;' , ' end;' , '' ] )
    Src := Src + LinesToStr ( [ 'implementation' , 'end.' ] )
    FControlsCode := AddSource ( aFilename , Src )
    Result := FControlsCode

function TCustomTestLFMTrees . AddFormUnit ( const Fields : array of string ; const aFormClass : string ; const aFilename : string ; const aVarName : string ) : TCodeBuffer:
    var
        Src , VarSrc : String
        i : Integer
    Src := ''
    for i := low ( Fields ) to high ( Fields ) do:
        Src := Src + ' ' + Fields [ i ] + ';' + sLineBreak
    VarSrc := ''
    if aVarName <> '' then:
        VarSrc := 'var' + sLineBreak + ' ' + aVarName + ': ' + aFormClass + '1;' + sLineBreak
    FUnitCode := AddSource ( aFilename , LinesToStr ( [ 'unit Unit1;' , '{$mode objfpc}{$H+}' , 'interface' , 'uses Controls;' , 'type' , ' ' + aFormClass + '1 = class(' + aFormClass + ')' , Src + ' end;' , VarSrc + 'implementation' , 'end.' ] ) )
    Result := FUnitCode

function TCustomTestLFMTrees . AddSource ( aFilename , aSource : string ) : TCodeBuffer:
    Result := CodeToolBoss . CreateFile ( aFilename )
    FSources . Add ( Result )
    Result . Source := aSource

constructor TCustomTestLFMTrees . Create:
    inherited Create
    FSources := TFPList . Create

destructor TCustomTestLFMTrees . Destroy:
    FreeAndNil ( FSources )
    inherited Destroy

procedure TCustomTestLFMTrees . CheckLFM:
    var
        LFMErr : TLFMError
    if CodeToolBoss . CheckLFM ( UnitCode , LFMCode , FLFMTree , true , true , true ) then:
        exit
    WriteSource ( CodeXYPosition ( CodeToolBoss . ErrorColumn , CodeToolBoss . ErrorLine , CodeToolBoss . ErrorCode ) )
    if LFMTree <> nil then:
        LFMErr := LFMTree . FirstError
        while LFMErr <> nil do:
            debugln ( [ 'LFM Error: (' , LFMErr . Caret . Y , ',' , LFMErr . Caret . X , ') ' , LFMErr . ErrorMessage ] )
            LFMErr := LFMErr . NextError
    Fail ( 'CheckLFM error "' + CodeToolBoss . ErrorMessage + '"' )

procedure TCustomTestLFMTrees . CheckLFMExpectedError ( ErrorType : TLFMErrorType ; const CursorPos : TCodeXYPosition ; ErrorMsg : string ):
    var
        LFMErr : TLFMError
    if CodeToolBoss . CheckLFM ( UnitCode , LFMCode , FLFMTree , true , true , true ) then:
        WriteSource ( CursorPos )
        Fail ( 'TCustomTestLFMTrees.CheckLFMParseError Missing ' + LFMErrorTypeNames [ ErrorType ] + ': ' + CursorPos . Code . Filename + '(' + IntToStr ( CursorPos . Y ) + ',' + IntToStr ( CursorPos . X ) + '): ' + ErrorMsg )
    if LFMTree = nil then:
        WriteSource ( CursorPos )
        Fail ( 'missing LFMTree' )
    LFMErr := LFMTree . FirstError
    while LFMErr <> nil do:
        //debugln('LFM Error: (',LFMErr.Caret.Y,',',LFMErr.Caret.X,') ',LFMErr.ErrorMessage);
        if ( CursorPos . Code = LFMErr . Source ) and ( CursorPos . X = LFMErr . Caret . X ) and ( CursorPos . Y = LFMErr . Caret . Y ) and ( ErrorType = LFMErr . ErrorType ) and ( LFMErr . ErrorMessage = ErrorMsg ) then:
            // error found
            exit
        LFMErr := LFMErr . NextError

    debugln ( 'LFM Error Candidates:' )
    LFMErr := LFMTree . FirstError
    while LFMErr <> nil do:
        debugln ( [ 'LFM-Error: ' , LFMErr . ErrorType , ': (' , LFMErr . Caret . Y , ',' , LFMErr . Caret . X , ') ' , LFMErr . ErrorMessage ] )
        LFMErr := LFMErr . NextError
    Fail ( 'TCustomTestLFMTrees.CheckLFMParseError Missing ' + LFMErrorTypeNames [ ErrorType ] + ': ' + CursorPos . Code . Filename + '(' + IntToStr ( CursorPos . Y ) + ',' + IntToStr ( CursorPos . X ) + '): ' + ErrorMsg )

procedure TCustomTestLFMTrees . CheckLFMDeclaration ( const LFMPos : TCodeXYPosition ; const ExpPos : TCodeXYPosition ):
    var
        NewCode : TCodeBuffer
        NewX , NewY : integer
    if not CodeToolBoss . FindLFMDeclaration ( UnitCode , LFMPos . Code , LFMPos . X , LFMPos . Y , NewCode , NewX , NewY ) then:
        WriteSource ( LFMPos )
        Fail ( 'FindLFMDeclaration failed at ' + LFMPos . Code . Filename + '(' + IntToStr ( LFMPos . Y ) + ',' + IntToStr ( LFMPos . X ) + '): ' + CodeToolBoss . ErrorMessage )
    if ( NewCode <> ExpPos . Code ) or ( NewX <> ExpPos . X ) or ( NewY <> ExpPos . Y ) then:
        WriteSource ( LFMPos )
        Fail ( 'FindLFMDeclaration at ' + LFMPos . Code . Filename + '(' + IntToStr ( LFMPos . Y ) + ',' + IntToStr ( LFMPos . X ) + '): expected ' + ExpPos . Code . Filename + '(' + IntToStr ( ExpPos . Y ) + ',' + IntToStr ( ExpPos . X ) + ')' + ', but found ' + NewCode . Filename + '(' + IntToStr ( NewY ) + ',' + IntToStr ( NewX ) + ')' )

procedure TCustomTestLFMTrees . CheckLFMDeclarationNotFound ( const LFMPos : TCodeXYPosition ):
    var
        NewCode : TCodeBuffer
        NewX , NewY : integer
    if not CodeToolBoss . FindLFMDeclaration ( UnitCode , LFMPos . Code , LFMPos . X , LFMPos . Y , NewCode , NewX , NewY ) then:
        exit
    WriteSource ( LFMPos )
    Fail ( 'FindLFMDeclaration at ' + LFMPos . Code . Filename + '(' + IntToStr ( LFMPos . Y ) + ',' + IntToStr ( LFMPos . X ) + '): expected no declaration' + ', but found ' + NewCode . Filename + '(' + IntToStr ( NewY ) + ',' + IntToStr ( NewX ) + ')' )

function TCustomTestLFMTrees . CheckHasProperty ( const PropertyPath : string ) : TLFMPropertyNode:
    var
        Node : TLFMTreeNode
    if LFMTree = nil then:
        Fail ( 'CheckHasNode Tree=nil PropertyPath="' + PropertyPath + '"' )
    Result := LFMTree . FindProperty ( PropertyPath )
    if Result = nil then:
        debugln ( [ 'TCustomTestLFMTrees.CheckHasNode property candidates:' ] )
        Node := LFMTree . Root
        while Node <> nil do:
            if Node is TLFMPropertyNode then:
                debugln ( ' ' , TLFMPropertyNode ( Node ) . GetPropertyPath )
            Node := Node . Next
        Fail ( 'CheckHasNode missing PropertyPath="' + PropertyPath + '"' )

function TCustomTestLFMTrees . CheckPropertyType ( const PropertyPath : string ; ValueType : TLFMValueType ) : TLFMValueNode:
    var
        PropNode : TLFMPropertyNode
    Result := nil
    PropNode := CheckHasProperty ( PropertyPath )
    if PropNode . FirstChild = nil then:
        Fail ( 'Missing value node: "' + PropertyPath + '"' )
    if not ( PropNode . FirstChild is TLFMValueNode ) then:
        Fail ( 'Expected value node "' + PropertyPath + '", but got ' + PropNode . FirstChild . ClassName )
    Result := TLFMValueNode ( PropNode . FirstChild )
    if Result . ValueType <> ValueType then:
        Fail ( 'Expected "' + PropertyPath + '" expected value type=' + LFMValueTypeNames [ ValueType ] + ', but found ' + LFMValueTypeNames [ Result . ValueType ] )

procedure TCustomTestLFMTrees . ParseLFM:
    var
        LFMErr : TLFMError
    if CodeToolBoss . ParseLFM ( LFMCode , FLFMTree ) then:
        exit
    WriteSource ( CodeXYPosition ( CodeToolBoss . ErrorColumn , CodeToolBoss . ErrorLine , CodeToolBoss . ErrorCode ) )
    if LFMTree <> nil then:
        LFMErr := LFMTree . FirstError
        while LFMErr <> nil do:
            debugln ( [ 'LFM Error: (' , LFMErr . Caret . Y , ',' , LFMErr . Caret . X , ') ' , LFMErr . ErrorMessage ] )
            LFMErr := LFMErr . NextError
    Fail ( 'CheckLFM error "' + CodeToolBoss . ErrorMessage + '"' )

procedure TCustomTestLFMTrees . WriteSource ( const CursorPos : TCodeXYPosition ):

    procedure MyWriteSources ( AtCursorPos : boolean ):
        var
            i , LineNo : Integer
            Line : String
            CurCode : TCodeBuffer
        for i := 0 to SourceCount - 1 do:
            CurCode := Sources [ i ]
            if AtCursorPos then:
                if ( CurCode <> CursorPos . Code ) then:
                    continue
            else:
                if ( CurCode = CursorPos . Code ) then:
                    continue
            debugln ( [ 'WriteSources ' , i , '/' , SourceCount , ' ' , CurCode . Filename ] )
            for LineNo := 1 to CurCode . LineCount do:
                Line := CurCode . GetLine ( LineNo - 1 , false )
                if ( CurCode = CursorPos . Code ) and ( LineNo = CursorPos . Y ) then:
                    dbgout ( '*' )
                    Line := LeftStr ( Line , CursorPos . X - 1 ) + '|' + copy ( Line , CursorPos . X , length ( Line ) )
                debugln ( Format ( '%:4d: ' , [ LineNo ] ) , Line )

    debugln ( 'TCustomTestLFMTrees.WriteSource CursorPos=' , dbgs ( CursorPos ) )
    // write good sources
    MyWriteSources ( false )
    // write error source
    MyWriteSources ( true )

{ TTestLFMTrees }

procedure TTestLFMTrees . LFMEmptyForm:
    AddControls
    AddFormUnit ( [ ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , 'end' ] ) )
    CheckLFM

procedure TTestLFMTrees . LFMChildComponent:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' Left = 300' , ' object Button1: TButton' , ' Caption = ''ClickMe''' , ' Default = True' , ' end' , 'end' ] ) )
    CheckLFM

procedure TTestLFMTrees . LFMUnitname:
    AddControls
    AddFormUnit ( [ 'Button1: Controls.TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: unit1/TForm1' , ' object Button1: Controls/TButton' , ' end' , 'end' ] ) )
    CheckLFM

procedure TTestLFMTrees . LFM_RootUnitnameWrong:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: Fool/TForm1' , ' object Button1: Controls/TButton' , ' end' , 'end' ] ) )
    CheckLFMExpectedError ( lfmeMissingRoot , CodeXYPosition ( 15 , 1 , FLFMCode ) , 'unitname Fool mismatch' )

procedure TTestLFMTrees . LFM_ChildUnitnameWrong:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: unit1/TForm1' , ' object Button1: Fool/TButton' , ' end' , 'end' ] ) )
    CheckLFMExpectedError ( lfmeObjectIncompatible , CodeXYPosition ( 19 , 2 , FLFMCode ) , 'Controls expected, but Fool found. See unit1.pas(7,5)' )

procedure TTestLFMTrees . LFM_BinaryData:
    // Note: binary is streamed via DefineProperties, so codetools can't know Data
    // test that at least the binary is parsed, even though it cannot be resolved
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' object Button1: TButton' , ' Glyph.Data = {' , ' 36040000424D3604000000000000360000002800000010000000100000000100' , ' 49EE000000000004000064000000640000000000000000000000000000000000' , ' }' , ' Caption = ''ClickMe''' , ' Default = True' , ' end' , 'end' ] ) )
    CheckLFMExpectedError ( lfmeIdentifierNotFound , CodeXYPosition ( 11 , 3 , FLFMCode ) , 'identifier Data not found in class "TBitmap"' )

procedure TTestLFMTrees . LFM_BinaryData_OddError:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    // the hexnumber has an odd number of digits
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' object Button1: TButton' , ' Glyph.Data = {' , ' 36E040000424D3604000000000000360000002800000010000000100000000100' , ' 49EE000000000004000064000000640000000000000000000000000000000000' , ' }' , ' Caption = ''ClickMe''' , ' Default = True' , ' end' , 'end' ] ) )
    CheckLFMExpectedError ( lfmeParseError , CodeXYPosition ( 72 , 4 , FLFMCode ) , 'binary must have even number of digits' )

procedure TTestLFMTrees . LFM_Set:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' FormStyle = fsNormal' , ' Styles = []' , ' Styles = [fsNormal]' , ' Styles = [fsNormal,fsStayOnTop]' , 'end' ] ) )
    CheckLFM

procedure TTestLFMTrees . LFM_List:
    var
        Node , StrNode : TLFMValueNode
    // Note: the TStrings.Lines is unknown to codetools
    // test that at least the list is parsed, even though it cannot be resolved
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' object Button1: TButton' , ' Lines.Strings = (' , ' ''Mem''''o1''' , ' ''Foo''+' , ' ''Bar''#10''ABC''' , ' )' , ' end' , 'end' ] ) )
    CheckLFM
    Node := CheckPropertyType ( 'Form1.Button1.Lines.Strings' , lfmvList )
    StrNode := Node . FirstChild as TLFMValueNode
    AssertEquals ( 'First Line' , 'Mem''o1' , StrNode . ReadString )
    StrNode := StrNode . NextSibling as TLFMValueNode
    AssertEquals ( 'Second Line' , 'FooBar'#10'ABC' , StrNode . ReadString )

procedure TTestLFMTrees . LFM_Collection:
    // Note: the TCollectionItem is unknown to codetools
    // test that at least the collection is parsed, even though it cannot be resolved
    AddControls ( 'controls.pas' , true )
    AddFormUnit ( [ 'Grid1: TGrid' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' object Grid1: TGrid' , ' Columns = <' , ' item' , ' Title.Caption = ''Title''' , ' Width = 10' , ' end' , ' item' , ' Width = 10' , ' end>' , ' end' , 'end' ] ) )
    CheckLFM

procedure TTestLFMTrees . TestFindLFMDeclaration_ObjectName:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' object Button1: TButton' , ' end' , 'end' ] ) )
    CheckLFM
    // 'Button1' -> the field 'Button1: TButton' of TForm1
    CheckLFMDeclaration ( CodeXYPosition ( 10 , 2 , LFMCode ) , CodeXYPosition ( 5 , 7 , UnitCode ) )

procedure TTestLFMTrees . TestFindLFMDeclaration_ObjectTypeName:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' object Button1: TButton' , ' end' , 'end' ] ) )
    CheckLFM
    // 'TButton' -> 'TButton = class(TControl)' in controls.pas
    CheckLFMDeclaration ( CodeXYPosition ( 19 , 2 , LFMCode ) , CodeXYPosition ( 3 , 22 , ControlsCode ) )

procedure TTestLFMTrees . TestFindLFMDeclaration_RootObject:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] , 'TForm' , 'unit1.pas' , 'Form1' )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , 'end' ] ) )
    CheckLFM
    // 'Form1' -> the global variable 'Form1: TForm1'
    CheckLFMDeclaration ( CodeXYPosition ( 8 , 1 , LFMCode ) , CodeXYPosition ( 3 , 10 , UnitCode ) )
    // 'TForm1' -> 'TForm1 = class(TForm)'
    CheckLFMDeclaration ( CodeXYPosition ( 15 , 1 , LFMCode ) , CodeXYPosition ( 3 , 6 , UnitCode ) )

procedure TTestLFMTrees . TestFindLFMDeclaration_TypeUnitName:
    AddControls
    AddFormUnit ( [ 'Button1: Controls.TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: unit1/TForm1' , ' object Button1: Controls/TButton' , ' end' , 'end' ] ) )
    CheckLFM
    // 'unit1' -> 'unit Unit1;'
    CheckLFMDeclaration ( CodeXYPosition ( 15 , 1 , LFMCode ) , CodeXYPosition ( 6 , 1 , UnitCode ) )
    // 'Controls' -> 'unit Controls;'
    CheckLFMDeclaration ( CodeXYPosition ( 19 , 2 , LFMCode ) , CodeXYPosition ( 6 , 1 , ControlsCode ) )
    // 'TButton' -> 'TButton = class(TControl)'
    CheckLFMDeclaration ( CodeXYPosition ( 28 , 2 , LFMCode ) , CodeXYPosition ( 3 , 22 , ControlsCode ) )

procedure TTestLFMTrees . TestFindLFMDeclaration_Property:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' object Button1: TButton' , ' Caption = ''ClickMe''' , ' end' , 'end' ] ) )
    CheckLFM
    // 'Caption' -> 'property Caption: TCaption;' of TControl
    CheckLFMDeclaration ( CodeXYPosition ( 5 , 3 , LFMCode ) , CodeXYPosition ( 14 , 14 , ControlsCode ) )

procedure TTestLFMTrees . TestFindLFMDeclaration_DottedProperty:
    // Note: TBitmap.Data is streamed via DefineProperties, it has no declaration
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' object Button1: TButton' , ' Glyph.Data = {' , ' 36040000424D3604000000000000360000002800000010000000100000000100' , ' }' , ' end' , 'end' ] ) )
    ParseLFM
    // 'Glyph' -> 'property Glyph: TBitmap;' of TButton
    CheckLFMDeclaration ( CodeXYPosition ( 5 , 3 , LFMCode ) , CodeXYPosition ( 14 , 25 , ControlsCode ) )
    // 'Data' -> no pascal declaration
    CheckLFMDeclarationNotFound ( CodeXYPosition ( 11 , 3 , LFMCode ) )

procedure TTestLFMTrees . TestFindLFMDeclaration_EnumValue:
    AddControls
    AddFormUnit ( [ ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' FormStyle = fsNormal' , 'end' ] ) )
    CheckLFM
    // 'FormStyle' -> 'property FormStyle: TFormStyle;' of TForm
    CheckLFMDeclaration ( CodeXYPosition ( 3 , 2 , LFMCode ) , CodeXYPosition ( 14 , 33 , ControlsCode ) )
    // 'fsNormal' -> the enum of TFormStyle
    CheckLFMDeclaration ( CodeXYPosition ( 15 , 2 , LFMCode ) , CodeXYPosition ( 17 , 29 , ControlsCode ) )

procedure TTestLFMTrees . TestFindLFMDeclaration_SetValue:
    AddControls
    AddFormUnit ( [ ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' Styles = [fsNormal,fsStayOnTop]' , 'end' ] ) )
    CheckLFM
    // 'fsNormal' and 'fsStayOnTop' -> the enums of TFormStyle
    CheckLFMDeclaration ( CodeXYPosition ( 13 , 2 , LFMCode ) , CodeXYPosition ( 17 , 29 , ControlsCode ) )
    CheckLFMDeclaration ( CodeXYPosition ( 22 , 2 , LFMCode ) , CodeXYPosition ( 50 , 29 , ControlsCode ) )

procedure TTestLFMTrees . TestFindLFMDeclaration_EventHandler:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' , 'procedure Button1Click(Sender: TObject)' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' object Button1: TButton' , ' OnClick = Button1Click' , ' end' , 'end' ] ) )
    CheckLFM
    // 'OnClick' -> 'property OnClick: TNotifyEvent;' of TControl
    CheckLFMDeclaration ( CodeXYPosition ( 5 , 3 , LFMCode ) , CodeXYPosition ( 14 , 17 , ControlsCode ) )
    // 'Button1Click' -> the method of TForm1
    CheckLFMDeclaration ( CodeXYPosition ( 15 , 3 , LFMCode ) , CodeXYPosition ( 15 , 8 , UnitCode ) )

procedure TTestLFMTrees . TestFindLFMDeclaration_NotAnIdentifier:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' object Button1: TButton' , ' Caption = ''ClickMe''' , ' end' , 'end' ] ) )
    CheckLFM
    // the 'object' keyword
    CheckLFMDeclarationNotFound ( CodeXYPosition ( 1 , 1 , LFMCode ) )
    // inside the string constant
    CheckLFMDeclarationNotFound ( CodeXYPosition ( 16 , 3 , LFMCode ) )
    // the 'end' keyword
    CheckLFMDeclarationNotFound ( CodeXYPosition ( 1 , 5 , LFMCode ) )

procedure TTestLFMTrees . TestFindLFMDeclaration_Cache:
    AddControls
    AddFormUnit ( [ 'Button1: TButton' ] )
    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Form1: TForm1' , ' object Button1: TButton' , ' end' , 'end' ] ) )
    CheckLFM
    // resolve twice, the second call must use the cache
    CheckLFMDeclaration ( CodeXYPosition ( 10 , 2 , LFMCode ) , CodeXYPosition ( 5 , 7 , UnitCode ) )
    CheckLFMDeclaration ( CodeXYPosition ( 10 , 2 , LFMCode ) , CodeXYPosition ( 5 , 7 , UnitCode ) )
    // change the pascal source -> the stamps must invalidate the cache
    UnitCode . Source := StringReplace ( UnitCode . Source , 'type' , 'type' + LineEnding + ' // moved down' , [ ] )
    CheckLFMDeclaration ( CodeXYPosition ( 10 , 2 , LFMCode ) , CodeXYPosition ( 5 , 8 , UnitCode ) )

procedure TTestLFMTrees . LFMParseUnicode:
    exit

    FLFMCode := AddSource ( 'unit1.lfm' , LinesToStr ( [ 'object Förmchen1: TFörmchen1' , ' object Knöpfchen1: TKnöpfchen' , ' end' , 'end' ] ) )
    ParseLFM

initialization
RegisterTest ( TTestLFMTrees )

end.
