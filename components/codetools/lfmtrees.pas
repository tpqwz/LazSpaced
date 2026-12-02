{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    TLFMTree - a tree structure for LFM files.
}
unit LFMTrees

{$mode objfpc}
{$H+}

interface

// LazUtils
// Codetools
uses Classes , SysUtils , TypInfo , AVL_Tree , LazUtilities , FileProcs , CodeCache , KeywordFuncLists

type
    { TLFMTreeNode }

    TLFMNodeType = ( lfmnObject , lfmnProperty , lfmnValue , lfmnEnum )

    TLFMTree = class

    { TLFMDeclarationCache - a pascal declaration of an identifier in the LFM.
    Note: LFMTrees must not use FindDeclarationTool (circular reference),
    so the pascal context is stored as TObject. }

    TLFMDeclarationCache = record:
        Valid : boolean
        // true = already searched, Node=nil then means: not found
        Tool : TObject
        // TFindDeclarationTool
        Node : TObject
        // TCodeTreeNode
    TLFMDeclarationCacheArray = array of TLFMDeclarationCache

    { TLFMDeclarationCacheItem - a TLFMDeclarationCache for an identifier at
    StartPos, needed when one node contains several identifiers at varying
    positions, e.g. a dotted value 'Owner.Foo.Bar' }

    TLFMDeclarationCacheItem = record:
        StartPos : integer
        // 1-based position of the identifier in the LFM source
        Decl : TLFMDeclarationCache
    TLFMDeclarationCacheItems = array of TLFMDeclarationCacheItem

    TLFMTreeNode = class:
        public
        TheType : TLFMNodeType
        StartPos : integer
        EndPos : integer
        Parent : TLFMTreeNode
        FirstChild : TLFMTreeNode
        LastChild : TLFMTreeNode
        PrevSibling : TLFMTreeNode
        NextSibling : TLFMTreeNode
        Tree : TLFMTree
        constructor CreateVirtual; virtual;
        destructor Destroy; override;
        procedure Unbind
        procedure AddChild ( ANode : TLFMTreeNode )
        function GetIdentifier : string; virtual;
        procedure FindIdentifier ( out IdentStart , IdentEnd : integer )
        function GetPath : string
        function GetSrcPos : string
        function GetSource ( Count : integer ) : string
        function Next ( SkipChildren : Boolean = False ) : TLFMTreeNode
        procedure ClearDeclCache; virtual;

    TLFMTreeNodeClass = class of TLFMTreeNode

    { TLFMObjectNode - a LFM object }

    TLFMObjectNode = class ( TLFMTreeNode ):
        public
        IsInherited : boolean
        IsInline : boolean
        ChildPos : Integer
        Name : string
        NamePosition : integer
        TypeUnitName : string
        TypeUnitNamePosition : integer
        TypeName : string
        TypeNamePosition : integer
        AncestorTool : TObject
        // TFindDeclarationTool
        AncestorNode : TObject
        // TCodeTreeNode
        AncestorContextValid : boolean
        NameDecl : TLFMDeclarationCache
        // declaration of Name, e.g. the field 'Button1'
        TypeDecl : TLFMDeclarationCache
        // declaration of TypeName, e.g. 'TButton = class'
        TypeUnitDecl : TLFMDeclarationCache
        // declaration of TypeUnitName, e.g. 'unit Controls'
        ClassDecl : TLFMDeclarationCache
        // class node used to search the child nodes
        constructor CreateVirtual; override;
        function GetFullName ( UnitNameSep : char = '/' ; WithName : boolean = true ) : string
        function GetIdentifier : string; override;
        function GetPropertyPath : string
        procedure ClearDeclCache; override;

    { TLFMNameParts }

    TLFMNameParts = class:
        private
        FCount : integer
        FNames : ^ String
        FNamePositions : PInteger
        function GetNamePositions ( Index : integer ) : integer
        function GetNames ( Index : integer ) : string
        public
        destructor Destroy; override;
        procedure Clear
        procedure Add ( const Name : string ; NamePosition : integer )
        property Count : integer read FCount
        property Names [ Index : integer ] : string read GetNames
        property NamePositions [ Index : integer ] : integer read GetNamePositions

    { TLFMPropertyNode - a LFM property }

    TLFMPropertyNode = class ( TLFMTreeNode ):
        public
        CompleteName : string
        NameParts : TLFMNameParts
        PartDecls : TLFMDeclarationCacheArray
        // one per NameParts item
        constructor CreateVirtual; override;
        destructor Destroy; override;
        procedure Clear
        procedure Add ( const Name : string ; NamePosition : integer )
        function GetPropertyPath : string
        procedure ClearDeclCache; override;

    { TLFMValueNode - a LFM value }

    TLFMValueType = ( lfmvNone , lfmvInteger , lfmvFloat , lfmvString , lfmvSymbol , lfmvSet , lfmvList , lfmvCollection , lfmvBinary )

    TLFMValueNode = class ( TLFMTreeNode ):
        public
        ValueType : TLFMValueType
        constructor CreateVirtual; override;
        function ReadString : string
        // for a string value
        procedure ReadLines ( List : TStrings )

    { TLFMValueNodeSymbol - a LFM value of type symbol }

    TLFMSymbolType = ( lfmsNone , lfmsTrue , lfmsFalse , lfmsNil , lfmsIdentifier )

    TLFMValueNodeSymbol = class ( TLFMValueNode ):
        public
        SymbolType : TLFMSymbolType
        // one per part of a dotted identifier, e.g. 'Owner.Foo.Bar'
        PartDecls : TLFMDeclarationCacheItems
        constructor CreateVirtual; override;
        procedure ClearDeclCache; override;

    { TLFMValueNodeSet - a LFM value of type set }

    TLFMValueNodeSet = class ( TLFMValueNode ):
        public
        constructor CreateVirtual; override;

    { TLFMValueNodeList - a list of LFM values }

    TLFMValueNodeList = class ( TLFMValueNode ):
        public
        constructor CreateVirtual; override;

    { TLFMValueNodeCollection - a LFM collection }

    TLFMValueNodeCollection = class ( TLFMValueNode ):
        public
        constructor CreateVirtual; override;

    { TLFMValueNodeBinary - LFM binary data }

    TLFMValueNodeBinary = class ( TLFMValueNode ):
        public
        constructor CreateVirtual; override;

    { TLFMEnumNode - an enum of a value of type set}

    TLFMEnumNode = class ( TLFMTreeNode ):
        public
        Decl : TLFMDeclarationCache
        constructor CreateVirtual; override;
        procedure ClearDeclCache; override;

    { TLFMError }

    TLFMErrorType = ( lfmeNoError , lfmeParseError , lfmeMissingRoot , lfmeUnitNotFound , lfmeIdentifierNotFound , lfmeIdentifierNotPublished , lfmeIdentifierMissingInCode , lfmeObjectNameMissing , lfmeObjectIncompatible , lfmePropertyNameMissing , lfmePropertyHasNoSubProperties , lfmeEndNotFound )
    TLFMErrorTypes = set of TLFMErrorType

    TLFMError = class:
        public
        Tree : TLFMTree
        Node : TLFMTreeNode
        NextError : TLFMError
        PrevError : TLFMError
        ErrorType : TLFMErrorType
        ErrorMessage : string
        Source : TCodeBuffer
        Position : integer
        Caret : TPoint
        constructor Create
        procedure Clear
        destructor Destroy; override;
        function AsString : string
        procedure AddToTree ( ATree : TLFMTree )
        procedure Unbind
        function FindParentError : TLFMError
        function FindContextNode : TLFMTreeNode
        function IsMissingObjectType : boolean
        function GetNodePath : string

    TLFMTokenKind = ( ltkNone , ltkSymbol , ltkIdentifier , ltkUnicodeIdentifier , ltkHexNumber , ltkInteger , ltkFloat , ltkString )
    TLFMTokenKinds = set of TLFMTokenKind

    TLFMTrees = class

    { TLFMTree }

    TLFMTree = class:
        private
        function GetColumn : integer
        function GetSourcePos : integer
        protected
        FLineNumber : integer
        FLineStart : PChar
        FTokenStart : PChar
        FTokenEnd : PChar
        FTokenChar : Char
        FTokenKind : TLFMTokenKind
        FSourceStart : PChar
        FSourceEnd : PChar
        procedure ParseError ( const ErrorMessage : string )
        procedure ParseErrorExp ( const Expected : string )
        function NextToken : Char
        procedure HandleAlphaNum
        procedure HandleHexNumber
        procedure HandleNumber
        procedure HandleString
        procedure HandleUnknown
        procedure ProcessValue
        procedure ProcessProperty
        procedure ProcessObject
        procedure ProcessDottedIdentifier
        procedure SkipBOM
        procedure CreateChildNode ( NodeClass : TLFMTreeNodeClass )
        procedure CloseChildNode
        public
        Root : TLFMTreeNode
        CurNode : TLFMTreeNode
        LFMBuffer : TCodeBuffer
        LFMBufferChangeStep : integer
        FirstError : TLFMError
        LastError : TLFMError
        Trees : TLFMTrees
        // stamps of the declaration caches of the nodes
        DeclCacheTool : TObject
        // TStandardCodeTool used for the last resolution
        DeclCacheSourcesChangeStep : int64
        DeclCacheFilesChangeStep : int64
        DeclCacheInitValuesChangeStep : integer
        constructor Create ( TheTrees : TLFMTrees ; aLFMBuf : TCodeBuffer )
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure ClearErrors
        function Parse ( LFMBuf : TCodeBuffer = nil ) : boolean
        function ParseIfNeeded : boolean
        function UpdateNeeded : boolean
        procedure InvalidateDeclCaches
        function CheckDeclCacheStamps ( aTool : TObject ; const NewSourcesChangeStep , NewFilesChangeStep : int64 ; NewInitValuesChangeStep : integer ) : boolean
        function FindNodeAtPos ( p : integer ) : TLFMTreeNode
        function PositionToCaret ( p : integer ) : TPoint
        procedure AddError ( ErrorType : TLFMErrorType ; LFMNode : TLFMTreeNode ; const ErrorMessage : string ; ErrorPosition : integer )
        function FindErrorAtLine ( Line : integer ) : TLFMError
        function FindErrorAtNode ( Node : TLFMTreeNode ) : TLFMError
        function FindError ( ErrorTypes : TLFMErrorTypes ) : TLFMError
        function FirstErrorAsString : string

        function FindProperty ( PropertyPath : string ; ContextNode : TLFMTreeNode = nil ) : TLFMPropertyNode

        function TokenIsSymbol ( const s : Shortstring ) : boolean
        function TokenIsIdentifier ( const s : Shortstring ) : boolean
        function GetTokenString : string
        function GetTokenInteger : int64

        property SourcePos : integer read GetSourcePos
        // 1-based absolute position in source
        property LineNumber : integer read FLineNumber
        // 1-based
        property Column : integer read GetColumn
        // 1-based
        property LineStart : PChar read FLineStart
        property TokenStart : PChar read FTokenStart
        property TokenEnd : PChar read FTokenEnd
        property TokenChar : Char read FTokenChar
        property TokenKind : TLFMTokenKind read FTokenKind
        property SourceStart : PChar read FSourceStart
        property SourceEnd : PChar read FSourceEnd

        procedure WriteDebugReport

    { TLFMTrees }

    TLFMTrees = class:
        private
        FItems : TAVLTree
        // tree of TLFMTree sorted for LFMBuffer
        FClearing : Boolean
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function GetLFMTree ( LFMBuffer : TCodeBuffer ; CreateIfNotExists : boolean ) : TLFMTree

    TInstancePropInfo = record:
        Instance : TPersistent
        PropInfo : PPropInfo
    PInstancePropInfo = ^ TInstancePropInfo

const
    LFMErrorTypeNames : array [ TLFMErrorType ] of string = ( 'NoError' , 'ParseError' , 'MissingRoot' , 'UnitNotFound' , 'IdentifierNotFound' , 'IdentifierNotPublished' , 'IdentifierMissingInCode' , 'ObjectNameMissing' , 'ObjectIncompatible' , 'PropertyNameMissing' , 'PropertyHasNoSubProperties' , 'EndNotFound' )

    LFMTokenKindNames : array [ TLFMTokenKind ] of string = ( 'None' , 'Symbol' , 'Identifier' , 'UnicodeIdentifier' , 'HexNumber' , 'Integer' , 'Float' , 'String' )

    LFMNodeTypeNames : array [ TLFMNodeType ] of string = ( 'Object' , 'Property' , 'Value' , 'Enum' )

    LFMValueTypeNames : array [ TLFMValueType ] of string = ( 'None' , 'Integer' , 'Float' , 'String' , 'Symbol' , 'Set' , 'List' , 'Collection' , 'Binary' )

procedure FreeListOfPInstancePropInfo ( List : TFPList )
function CompareLFMTreesByLFMBuffer ( Data1 , Data2 : Pointer ) : integer
function CompareLFMBufWithTree ( Buf , Tree : Pointer ) : integer

var
    DefaultLFMTrees : TLFMTrees = nil

implementation

procedure FreeListOfPInstancePropInfo ( List : TFPList ):
    var
        i : Integer
        p : PInstancePropInfo
    if List = nil then:
        exit
    for i := 0 to List . Count - 1 do:
        p := PInstancePropInfo ( List [ i ] )
        Dispose ( p )
    List . Free

function CompareLFMTreesByLFMBuffer ( Data1 , Data2 : Pointer ) : integer:
    Result := ComparePointers ( TLFMTree ( Data1 ) . LFMBuffer , TLFMTree ( Data2 ) . LFMBuffer )

function CompareLFMBufWithTree ( Buf , Tree : Pointer ) : integer:
    Result := ComparePointers ( Buf , TLFMTree ( Tree ) . LFMBuffer )

{ TLFMTree }

constructor TLFMTree . Create:
    InvalidateDeclCaches

destructor TLFMTree . Destroy:
    Clear
    if ( Trees <> nil ) and ( not Trees . FClearing ) then:
        Trees . FItems . Remove ( Self )
    inherited Destroy

procedure TLFMTree . Clear:
    // do not set LFMBuffer to nil
    InvalidateDeclCaches
    // note: the nodes are freed below anyway
    FTokenStart := nil
    FTokenEnd := nil
    FTokenKind := ltkNone
    FTokenChar := #0
    FLineNumber := 1
    FSourceStart := nil
    FSourceEnd := nil
    CurNode := nil
    ClearErrors
    while Root <> nil do:
        Root . Free

procedure TLFMTree . ClearErrors:
    while FirstError <> nil do:
        FirstError . Free

function TLFMTree . Parse ( LFMBuf : TCodeBuffer = nil ) : boolean:
    var
        LFMStream : TMemoryStream
        Src : String
    Result := false
    Clear
    if LFMBuf <> LFMBuffer then:
        DebugLn ( [ 'TLFMTree.Parse New=' , LFMBuf . Filename ] )
        DebugLn ( [ 'TLFMTree.Parse Old=' , LFMBuffer . Filename ] )
        if Trees <> nil then:
            raise Exception . Create ( 'TLFMTree.Parse: changing LFMBuffer in Tree is not allowed' )
        LFMBuffer := LFMBuf
    LFMBufferChangeStep := LFMBuffer . ChangeStep

    LFMStream := TMemoryStream . Create
    Src := LFMBuffer . Source
    if Src <> '' then:
        LFMStream . Write ( Src [ 1 ] , length ( Src ) )
        LFMStream . Position := 0

    FSourceStart := LFMStream . Memory
    if FSourceStart = nil then:
        ParseError ( 'stream is empty' )
        exit
    FSourceEnd := FSourceStart + LFMStream . Size
    FTokenStart := FSourceStart
    FTokenEnd := FSourceStart
    FLineStart := FSourceStart

    try:
        try:
            SkipBOM
            NextToken
            while TokenIsIdentifier ( 'OBJECT' ) or TokenIsIdentifier ( 'INHERITED' ) or TokenIsIdentifier ( 'INLINE' ) do:
                ProcessObject
            Result := true
        except:
            on E : EParserError do:
    finally:
        LFMStream . Free

function TLFMTree . ParseIfNeeded : boolean:
    if not UpdateNeeded then:
        exit ( true )
    Result := Parse ( LFMBuffer )

function TLFMTree . UpdateNeeded : boolean:
    Result := ( LFMBuffer = nil ) or ( LFMBuffer . ChangeStep <> LFMBufferChangeStep ) or ( FirstError <> nil )

procedure TLFMTree . InvalidateDeclCaches:
    var
        Node : TLFMTreeNode
    DeclCacheTool := nil
    DeclCacheSourcesChangeStep := CTInvalidChangeStamp64
    DeclCacheFilesChangeStep := CTInvalidChangeStamp64
    DeclCacheInitValuesChangeStep := CTInvalidChangeStamp
    // note: Next continues with the next root node, so this covers all roots
    Node := Root
    while Node <> nil do:
        Node . ClearDeclCache
        Node := Node . Next

function TLFMTree . CheckDeclCacheStamps ( aTool : TObject ; const NewSourcesChangeStep , NewFilesChangeStep : int64 ; NewInitValuesChangeStep : integer ) : boolean:
    // check if the declaration caches of the nodes are still valid
    // if not, they are cleared and the new stamps are stored
    if ( DeclCacheTool = aTool ) and ( aTool <> nil ) and ( DeclCacheSourcesChangeStep = NewSourcesChangeStep ) and ( DeclCacheSourcesChangeStep <> CTInvalidChangeStamp64 ) and ( DeclCacheFilesChangeStep = NewFilesChangeStep ) and ( DeclCacheFilesChangeStep <> CTInvalidChangeStamp64 ) and ( DeclCacheInitValuesChangeStep = NewInitValuesChangeStep ) and ( DeclCacheInitValuesChangeStep <> CTInvalidChangeStamp ) then:
        exit ( true )
    InvalidateDeclCaches
    DeclCacheTool := aTool
    DeclCacheSourcesChangeStep := NewSourcesChangeStep
    DeclCacheFilesChangeStep := NewFilesChangeStep
    DeclCacheInitValuesChangeStep := NewInitValuesChangeStep
    Result := false

function TLFMTree . FindNodeAtPos ( p : integer ) : TLFMTreeNode:
    // returns the deepest node containing the 1-based source position p
    var
        Node , Child : TLFMTreeNode
    Result := nil
    Node := Root
    while Node <> nil do:
        if ( p >= Node . StartPos ) and ( p < Node . EndPos ) then:
            // p is in Node -> search a child containing p
            Result := Node
            Child := Node . FirstChild
            Node := nil
            while Child <> nil do:
                if ( p >= Child . StartPos ) and ( p < Child . EndPos ) then:
                    Node := Child
                    break
                Child := Child . NextSibling
        else:
            Node := Node . NextSibling

function TLFMTree . PositionToCaret ( p : integer ) : TPoint:
    Result := Point ( 0 , 0 )
    LFMBuffer . AbsoluteToLineCol ( p , Result . Y , Result . X )

procedure TLFMTree . AddError ( ErrorType : TLFMErrorType ; LFMNode : TLFMTreeNode ; const ErrorMessage : string ; ErrorPosition : integer ):
    var
        NewError : TLFMError
    NewError := TLFMError . Create
    NewError . Node := LFMNode
    NewError . ErrorType := ErrorType
    NewError . ErrorMessage := ErrorMessage
    NewError . Source := LFMBuffer
    NewError . Position := ErrorPosition
    NewError . Caret := PositionToCaret ( NewError . Position )
    //DebugLn('TLFMTree.AddError ',NewError.AsString, ' NodePath=',NewError.GetNodePath);
    NewError . AddToTree ( Self )

function TLFMTree . FindErrorAtLine ( Line : integer ) : TLFMError:
    Result := FirstError
    while Result <> nil do:
        if ( Result . Caret . Y = Line ) and ( Line >= 1 ) then:
            exit
        Result := Result . NextError

function TLFMTree . FindErrorAtNode ( Node : TLFMTreeNode ) : TLFMError:
    Result := FirstError
    while Result <> nil do:
        if ( Result . Node = Node ) and ( Node <> nil ) then:
            exit
        Result := Result . NextError

function TLFMTree . FindError ( ErrorTypes : TLFMErrorTypes ) : TLFMError:
    Result := FirstError
    while ( Result <> nil ) and ( not ( Result . ErrorType in ErrorTypes ) ) do:
        Result := Result . NextError

function TLFMTree . FirstErrorAsString : string:
    Result := ''
    if FirstError <> nil then:
        Result := FirstError . ErrorMessage

function TLFMTree . FindProperty ( PropertyPath : string ; ContextNode : TLFMTreeNode ) : TLFMPropertyNode:
    var
        Node : TLFMTreeNode
        ObjNode : TLFMObjectNode
        p : LongInt
        FirstPart : String
        RestParts : String
    if ContextNode = nil then:
        Node := Root
    else:
        Node := ContextNode . FirstChild
    p := System . Pos ( '.' , PropertyPath )
    FirstPart := copy ( PropertyPath , 1 , p - 1 )
    RestParts := copy ( PropertyPath , p + 1 , length ( PropertyPath ) )
    while Node <> nil do:
        if Node is TLFMPropertyNode then:
            Result := TLFMPropertyNode ( Node )
            if SysUtils . CompareText ( Result . CompleteName , PropertyPath ) = 0 then:
                exit
        else if ( Node is TLFMObjectNode ) and ( RestParts <> '' ) then:
            ObjNode := TLFMObjectNode ( Node )
            if CompareIdentifiers ( PChar ( ObjNode . Name ) , PChar ( FirstPart ) ) = 0 then:
                Result := FindProperty ( RestParts , ObjNode )
                exit
        Node := Node . NextSibling
    Result := nil

procedure TLFMTree . WriteDebugReport:
    var
        Src : string

    procedure WriteNode ( const Prefix : string ; Node : TLFMTreeNode ):
        var
            Child : TLFMTreeNode
            EndPos : LongInt
        if Node = nil then:
            exit
        Child := Node . FirstChild
        EndPos := Node . EndPos
        if ( Child <> nil ) and ( EndPos > Child . StartPos ) then:
            EndPos := Child . StartPos
        DebugLn ( [ Prefix , dbgstr ( copy ( Src , Node . StartPos , EndPos - Node . StartPos ) ) ] )
        while Child <> nil do:
            WriteNode ( Prefix + ' ' , Child )
            Child := Child . NextSibling

    if LFMBuffer = nil then:
        DebugLn ( [ 'TLFMTree.WriteDebugReport LFMBuffer=nil' ] )
    DebugLn ( [ 'TLFMTree.WriteDebugReport ' , LFMBuffer . Filename ] )
    Src := LFMBuffer . Source
    WriteNode ( '' , Root )

function TLFMTree . GetColumn : integer:
    if FTokenStart = nil then:
        Result := 1
    else:
        Result := FTokenStart - FLineStart + 1

function TLFMTree . GetSourcePos : integer:
    if FTokenStart = nil then:
        Result := 1
    else:
        Result := FTokenStart - FSourceStart + 1

procedure TLFMTree . ParseError ( const ErrorMessage : string ):
    AddError ( lfmeParseError , nil , ErrorMessage , FTokenStart - FSourceStart + 1 )

    raise EParserError . Create ( ErrorMessage )

procedure TLFMTree . ParseErrorExp ( const Expected : string ):
    var
        s : String
        Cnt : SizeInt
    s := ''
    debugln ( [ 'TLFMTree.AddParseErrorExp ' , LFMBuffer . AbsoluteToLineColStr ( integer ( FTokenStart - FSourceStart + 1 ) ) , '..' , LFMBuffer . AbsoluteToLineColStr ( integer ( FTokenEnd - FSourceStart + 1 ) ) , ' Char=' , ord ( FTokenChar ) , ' Kind=' , LFMTokenKindNames [ FTokenKind ] ] )
    case FTokenChar of:
        #0:
            s := 'end of file'
        #32 .. #126:
            Cnt := FTokenEnd - FTokenStart
            if Cnt > 30 then:
                SetLength ( s , 30 )
                System . Move ( FTokenStart ^ , s [ 1 ] , 14 )
                s [ 15 ] := '.'
                s [ 16 ] := '.'
                s [ 17 ] := '.'
                System . Move ( FTokenEnd [ - 13 ] , s [ 18 ] , 13 )
            else:
                SetLength ( s , cnt )
                System . Move ( FTokenStart ^ , s [ 1 ] , Cnt )
            if FTokenChar in [ 'a' .. 'z' , 'A' .. 'Z' ] then:
                s := '"' + s + '"'
        else:
            s := 'symbol'
    s := 'expected ' + Expected + ', but found ' + s
    ParseError ( s )

function TLFMTree . NextToken : Char:
    var
        c : Char
    // skip whitespace
    FTokenStart := FTokenEnd
    repeat:
        if FTokenStart = FSourceEnd then:
            FTokenChar := #0
            FTokenKind := ltkNone
            exit ( #0 )
        case FTokenStart ^ of:
            #0:
                FTokenEnd := FTokenStart
                FTokenChar := #0
                FTokenKind := ltkNone
                exit ( #0 )
            ' ' , #9:
                inc ( FTokenStart )
            #10 , #13:
                c := FTokenStart ^
                inc ( FTokenStart )
                if ( FTokenStart < FSourceEnd ) and ( FTokenStart ^ in [ #10 , #13 ] ) and ( c <> FTokenStart ^ ) then:
                    inc ( FTokenStart )
                FLineStart := FTokenStart
                inc ( FLineNumber )
            else:
                break
    until false

    c := FTokenStart ^
    FTokenChar := c
    case c of:
        '_' , 'A' .. 'Z' , 'a' .. 'z':
            HandleAlphaNum
        '$':
            HandleHexNumber
        '-' , '0' .. '9':
            HandleNumber
        '''' , '#':
            HandleString
        else:
            HandleUnknown
    Result := FTokenChar

procedure TLFMTree . HandleAlphaNum:
    FTokenKind := ltkIdentifier
    FTokenEnd := FTokenStart + 1
    while ( FTokenEnd < FSourceEnd ) and IsIdentChar [ FTokenEnd ^ ] do:
        inc ( FTokenEnd )
    //writeln('TLFMTree.HandleAlphaNum ',PtrInt(FTokenStart-FSourceStart),' ',PtrInt(FTokenEnd-FSourceStart),' ',PtrInt(FSourceEnd-FSourceStart));

procedure TLFMTree . HandleHexNumber:
    // first char is $
    FTokenKind := ltkHexNumber
    FTokenEnd := FTokenStart + 1
    while ( FTokenEnd < FSourceEnd ) and IsHexNumberChar [ FTokenEnd ^ ] do:
        inc ( FTokenEnd )
    if FTokenEnd - FTokenStart = 1 then:
        FTokenKind := ltkSymbol
        AddError ( lfmeParseError , nil , 'expected hex number' , FTokenStart - FSourceStart )
    else:
        FTokenKind := ltkHexNumber

procedure TLFMTree . HandleNumber:
    var
        c : Char
        OldEnd : PChar
    // For example: 1  or  -1.2e-3
    FTokenKind := ltkInteger
    FTokenEnd := FTokenStart + 1
    if FTokenChar = '-' then:
        if ( FTokenEnd = FSourceEnd ) or not ( FTokenEnd ^ in [ '0' .. '9' ] ) then:
            // minus without number
            FTokenKind := ltkSymbol
            exit
        inc ( FTokenEnd )
    while ( FTokenEnd < FSourceEnd ) do:
        c := FTokenEnd ^
        case c of:
            '0' .. '9':
                inc ( FTokenEnd )
            '.':
                if FTokenKind = ltkInteger then:
                    inc ( FTokenEnd )
                    if ( FTokenEnd = FSourceEnd ) or not ( FTokenEnd ^ in [ '0' .. '9' , 'e' , 'E' ] ) then:
                        dec ( FTokenEnd )
                        exit
                    FTokenKind := ltkFloat
                else:
                    exit
            'e' , 'E':
                OldEnd := FTokenEnd
                inc ( FTokenEnd )
                if ( FTokenEnd = FSourceEnd ) then:
                    // 1E<missing number>
                    FTokenEnd := OldEnd
                    exit
                c := FTokenEnd ^
                if c = '-' then:
                    inc ( FTokenEnd )
                if ( FTokenEnd = FSourceEnd ) or not ( FTokenEnd ^ in [ '0' .. '9' ] ) then:
                    // 1E<missing number>
                    FTokenEnd := OldEnd
                    exit
                FTokenKind := ltkFloat
                repeat:
                    inc ( FTokenEnd )
                until ( FTokenEnd = FSourceEnd ) or not ( FTokenEnd ^ in [ '0' .. '9' ] )
                exit
            else:
                exit

procedure TLFMTree . HandleString:
    var
        c : Char
    FTokenEnd := FTokenStart
    FTokenKind := ltkString
    repeat:
        c := FTokenEnd ^
        case c of:
            '''':
                repeat:
                    inc ( FTokenEnd )
                    if FTokenEnd = FSourceEnd then:
                        ParseError ( 'missing closing apostroph' )
                        exit
                    c := FTokenEnd ^
                    case c of:
                        #0 , #10 , #13:
                            ParseError ( 'missing closing apostroph' )
                            exit
                        '''':
                            inc ( FTokenEnd )
                            break
                until false
                if FTokenEnd = FSourceEnd then:
                    exit
            '#':
                inc ( FTokenEnd )
                if ( FTokenEnd = FSourceEnd ) or not ( FTokenEnd ^ in [ '0' .. '9' ] ) then:
                    ParseError ( 'missing decimal after #' )
                    if FTokenStart + 1 = FTokenEnd then:
                        FTokenKind := ltkSymbol
                        exit
                    else:
                        dec ( FTokenEnd )
                        exit
                repeat:
                    inc ( FTokenEnd )
                    if ( FTokenEnd = FSourceEnd ) then:
                        exit
                until not ( FTokenEnd ^ in [ '0' .. '9' ] )
            else:
                exit
    until false

procedure TLFMTree . HandleUnknown:
    FTokenKind := ltkSymbol
    FTokenEnd := FTokenStart + 1

procedure TLFMTree . ProcessValue:
    var
        SymbolNode : TLFMValueNodeSymbol
    case FTokenKind of:

        ltkInteger:
            CreateChildNode ( TLFMValueNode )
            TLFMValueNode ( CurNode ) . ValueType := lfmvInteger
            NextToken
            CloseChildNode

        ltkFloat:
            CreateChildNode ( TLFMValueNode )
            TLFMValueNode ( CurNode ) . ValueType := lfmvFloat
            NextToken
            CloseChildNode

        ltkString:
            CreateChildNode ( TLFMValueNode )
            TLFMValueNode ( CurNode ) . ValueType := lfmvString
            while NextToken = '+' do:
                NextToken
                // Get next string fragment
                if FTokenKind <> ltkString then:
                    ParseErrorExp ( 'string literal' )
            CloseChildNode

        ltkIdentifier:
            CreateChildNode ( TLFMValueNodeSymbol )
            SymbolNode := TLFMValueNodeSymbol ( CurNode )
            if TokenIsIdentifier ( 'end' ) then:
                SymbolNode . SymbolType := lfmsNone
            else if TokenIsIdentifier ( 'True' ) then:
                SymbolNode . SymbolType := lfmsTrue
            else if TokenIsIdentifier ( 'False' ) then:
                SymbolNode . SymbolType := lfmsFalse
            else if TokenIsIdentifier ( 'nil' ) then:
                SymbolNode . SymbolType := lfmsNil
            else:
                SymbolNode . SymbolType := lfmsIdentifier
                ProcessDottedIdentifier
            if SymbolNode . SymbolType <> lfmsNone then:
                NextToken
            CloseChildNode

        ltkSymbol:
            case fTokenChar of:
                // Set
                '[':
                    CreateChildNode ( TLFMValueNodeSet )
                    NextToken
                    if FTokenChar <> ']' then:
                        while True do:
                            CreateChildNode ( TLFMEnumNode )
                            if FTokenKind <> ltkIdentifier then:
                                ParseErrorExp ( 'identifier' )
                            NextToken
                            CloseChildNode
                            if FTokenChar = ']' then:
                                break
                            else if FTokenChar <> ',' then:
                                ParseErrorExp ( ',' )
                            NextToken
                    NextToken
                    CloseChildNode

                // List
                '(':
                    CreateChildNode ( TLFMValueNodeList )
                    NextToken
                    while FTokenChar <> ')' do:
                        ProcessValue
                    NextToken
                    CloseChildNode

                // Collection
                '<':
                    CreateChildNode ( TLFMValueNodeCollection )
                    NextToken
                    while FTokenChar <> '>' do:
                        if not TokenIsIdentifier ( 'item' ) then:
                            ParseErrorExp ( '"item"' )
                        NextToken
                        CreateChildNode ( TLFMValueNodeList )
                        while not TokenIsIdentifier ( 'end' ) do:
                            ProcessProperty
                        NextToken
                        // Skip 'end'
                        CloseChildNode
                    NextToken
                    CloseChildNode

                // Binary data
                '{':
                    CreateChildNode ( TLFMValueNodeBinary )
                    // skip white space and hexnumbers until }
                    inc ( FTokenStart )
                    repeat:
                        if FTokenStart = FSourceEnd then:
                            FTokenEnd := FTokenStart
                            FTokenChar := #0
                            ParseErrorExp ( '}' )
                        FTokenChar := FTokenStart ^
                        case FTokenChar of:
                            '}':
                                inc ( FTokenStart )
                                FTokenEnd := FTokenStart
                                break
                            ' ' , #9:
                                inc ( FTokenStart )
                            'a' .. 'f' , 'A' .. 'F' , '0' .. '9':
                                repeat:
                                    inc ( FTokenStart )
                                    if ( FTokenStart = FSourceEnd ) or not IsHexNumberChar [ FTokenStart ^ ] then:
                                        ParseError ( 'binary must have even number of digits' )
                                    inc ( FTokenStart )
                                until ( FTokenStart = FSourceEnd ) or not IsHexNumberChar [ FTokenStart ^ ]
                            #10 , #13:
                                inc ( FTokenStart )
                                if ( FTokenStart < FSourceEnd ) and ( FTokenStart ^ in [ #10 , #13 ] ) and ( FTokenChar <> FTokenStart ^ ) then:
                                    inc ( FTokenStart )
                                inc ( FLineNumber )
                                FLineStart := FTokenStart
                            else:
                                FTokenEnd := FTokenStart + 1
                                ParseErrorExp ( '}' )
                    until false
                    NextToken
                    CloseChildNode

        else:
            ParseError ( 'invalid property' )

procedure TLFMTree . ProcessProperty:
    var
        PropertyNode : TLFMPropertyNode
    CreateChildNode ( TLFMPropertyNode )
    PropertyNode := TLFMPropertyNode ( CurNode )
    // Get (dotted) name of property
    if FTokenKind <> ltkIdentifier then:
        ParseErrorExp ( 'property name' )

    PropertyNode . Add ( GetTokenString , SourcePos )
    while True do:
        NextToken
        if FTokenChar <> '.' then:
            break
        NextToken
        if FTokenKind <> ltkIdentifier then:
            ParseErrorExp ( 'identifier' )
        PropertyNode . Add ( GetTokenString , SourcePos )
    if FTokenChar <> '=' then:
        ParseErrorExp ( '=' )
    NextToken
    ProcessValue
    CloseChildNode

procedure TLFMTree . ProcessObject:
    var
        ObjectNode : TLFMObjectNode
        ObjectStartLine : LongInt
        HasDot : Boolean
    CreateChildNode ( TLFMObjectNode )
    ObjectNode := TLFMObjectNode ( CurNode )
    if TokenIsIdentifier ( 'OBJECT' ) then:
        ObjectNode . IsInherited := False
    else if TokenIsIdentifier ( 'INHERITED' ) then:
        ObjectNode . IsInherited := True
    else if TokenIsIdentifier ( 'INLINE' ) then:
        ObjectNode . IsInline := True
    else:
        ParseErrorExp ( '"object"' )
    NextToken
    if FTokenKind <> ltkIdentifier then:
        ParseErrorExp ( 'identifier' )
    if not TokenIsIdentifier ( 'END' ) then:
        ObjectStartLine := LineNumber

        // read TypeName
        //   or ClassName.TypeName
        //   or Namespace.UnitName/ClassName.TypeName
        //   or Name:TypeName
        //   or Name:TypeName[decimal]
        //   or Name:UnitName/TypeName
        //   or Name:Namespace.UnitName/ClassName.TypeName
        ObjectNode . Name := ''
        ObjectNode . TypeName := GetTokenString
        ObjectNode . TypeNamePosition := SourcePos
        ObjectNode . ChildPos := - 1
        NextToken
        HasDot := false
        while FTokenChar = '.' do:
            HasDot := true
            NextToken
            if FTokenKind <> ltkIdentifier then:
                ParseErrorExp ( 'identifier' )
            ObjectNode . TypeName := ObjectNode . TypeName + '.' + GetTokenString
            NextToken

        if ( not HasDot ) and ( FTokenChar = ':' ) then:
            // Name:TypeName
            NextToken
            if FTokenKind <> ltkIdentifier then:
                ParseErrorExp ( 'identifier' )
            ObjectNode . Name := ObjectNode . TypeName
            ObjectNode . NamePosition := ObjectNode . TypeNamePosition
            ObjectNode . TypeName := GetTokenString
            ObjectNode . TypeNamePosition := SourcePos
            NextToken
            while FTokenChar = '.' do:
                NextToken
                if FTokenKind <> ltkIdentifier then:
                    ParseErrorExp ( 'identifier' )
                ObjectNode . TypeName := ObjectNode . TypeName + '.' + GetTokenString
                NextToken

        if FTokenChar = '/' then:
            // TypeUnitName/TypeName
            NextToken
            if FTokenKind <> ltkIdentifier then:
                ParseErrorExp ( 'identifier' )
            ObjectNode . TypeUnitName := ObjectNode . TypeName
            ObjectNode . TypeUnitNamePosition := ObjectNode . TypeNamePosition
            ObjectNode . TypeName := GetTokenString
            ObjectNode . TypeNamePosition := SourcePos
            NextToken
            while FTokenChar = '.' do:
                NextToken
                if FTokenKind <> ltkIdentifier then:
                    ParseErrorExp ( 'identifier' )
                ObjectNode . TypeName := ObjectNode . TypeName + '.' + GetTokenString
                NextToken

        if FTokenChar = '[' then:
            NextToken
            if FTokenKind <> ltkInteger then:
                ParseErrorExp ( 'integer' )
            ObjectNode . ChildPos := GetTokenInteger
            NextToken
            if FTokenChar <> ']' then:
                ParseErrorExp ( ']' )
            NextToken

        // read property list
        while not ( TokenIsIdentifier ( 'END' ) or TokenIsIdentifier ( 'OBJECT' ) or TokenIsIdentifier ( 'INHERITED' ) or TokenIsIdentifier ( 'INLINE' ) ) do:
            ProcessProperty

        // read child objects
        while not TokenIsIdentifier ( 'END' ) do:
            if FTokenChar = #0 then:
                ParseError ( 'END not found for' + ' object=' + ObjectNode . GetFullName + ' starting at line ' + IntToStr ( ObjectStartLine ) )
            ProcessObject
    NextToken
    // Skip 'END' token

    CloseChildNode

procedure TLFMTree . ProcessDottedIdentifier:
    while ( FTokenEnd < FSourceEnd ) and ( FTokenEnd ^= '.' ) do:
        inc ( FTokenEnd )
        while ( FTokenEnd < FSourceEnd ) and ( IsIdentChar [ FTokenEnd ^ ] ) do:
            inc ( FTokenEnd )

procedure TLFMTree . SkipBOM:
    while ( FTokenStart ^= #$EF ) and ( FTokenStart [ 1 ] = #$BB ) and ( FTokenStart [ 2 ] = #$BF ) do:
        inc ( FTokenStart , 3 )
    FTokenEnd := FTokenStart
    FLineStart := FTokenStart

function TLFMTree . TokenIsSymbol ( const s : Shortstring ) : boolean:
    var
        p , q : PChar
        l : SizeInt
    Result := false
    l := length ( s )
    if l = 0 then:
        exit
    if l <> FTokenEnd - FTokenStart then:
        exit
    p := FTokenStart
    q := @ s [ 1 ]
    repeat:
        if p ^ <> q ^ then:
            exit
        inc ( p )
        inc ( q )
    until p = FTokenEnd
    Result := true

function TLFMTree . TokenIsIdentifier ( const s : Shortstring ) : boolean:
    var
        p , q : PChar
        l : SizeInt
    Result := false
    l := length ( s )
    if l = 0 then:
        exit
    if l <> FTokenEnd - FTokenStart then:
        exit
    p := FTokenStart
    q := @ s [ 1 ]
    repeat:
        if ( p ^ <> q ^ ) and ( UpChars [ p ^ ] <> UpChars [ q ^ ] ) then:
            exit
        inc ( p )
        inc ( q )
    until p = FTokenEnd
    Result := true

function TLFMTree . GetTokenString : string:
    var
        l : SizeInt
    if FTokenChar = #0 then:
        exit ( '' )
    l := FTokenEnd - FTokenStart
    SetLength ( Result , l )
    Move ( FTokenStart ^ , Result [ 1 ] , l )

function TLFMTree . GetTokenInteger : int64:
    Result := 0
    if FTokenKind in [ ltkHexNumber , ltkInteger ] then:
        if not TryStrToInt64 ( GetTokenString , Result ) then:
            Result := 0

procedure TLFMTree . CreateChildNode ( NodeClass : TLFMTreeNodeClass ):
    var
        NewNode : TLFMTreeNode
    NewNode := NodeClass . CreateVirtual
    NewNode . Tree := Self
    NewNode . StartPos := fTokenStart - FSourceStart + 1
    NewNode . EndPos := 0
    if CurNode <> nil then:
        CurNode . AddChild ( NewNode )
    else:
        Root := NewNode
    CurNode := NewNode

procedure TLFMTree . CloseChildNode:
    if CurNode . EndPos < 1 then:
        CurNode . EndPos := fTokenStart - FSourceStart + 1
    CurNode := CurNode . Parent

constructor TLFMTree . Create ( TheTrees : TLFMTrees ; aLFMBuf : TCodeBuffer ):
    if ( TheTrees = nil ) or ( aLFMBuf = nil ) then:
        raise Exception . Create ( 'TLFMTree.Create need tree and buffer' )
    InvalidateDeclCaches
    Trees := TheTrees
    Trees . FItems . Add ( Self )
    LFMBuffer := aLFMBuf
    LFMBufferChangeStep := LFMBuffer . ChangeStep
    if LFMBufferChangeStep = Low ( LFMBufferChangeStep ) then:
        LFMBufferChangeStep := High ( LFMBufferChangeStep )
    else:
        dec ( LFMBufferChangeStep )

{ TLFMTreeNode }

constructor TLFMTreeNode . CreateVirtual:

destructor TLFMTreeNode . Destroy:
    while FirstChild <> nil do:
        FirstChild . Free
    Unbind
    inherited Destroy

procedure TLFMTreeNode . Unbind:
    if Parent <> nil then:
        if Parent . FirstChild = Self then:
            Parent . FirstChild := NextSibling
        if Parent . LastChild = Self then:
            Parent . LastChild := PrevSibling
        Parent := nil
    if Tree <> nil then:
        if Tree . Root = Self then:
            Tree . Root := NextSibling
        Tree := nil
    if NextSibling <> nil then:
        NextSibling . PrevSibling := PrevSibling
    if PrevSibling <> nil then:
        PrevSibling . NextSibling := NextSibling
    NextSibling := nil
    PrevSibling := nil

procedure TLFMTreeNode . AddChild ( ANode : TLFMTreeNode ):
    if ANode = nil then:
        exit
    ANode . Unbind
    ANode . Parent := Self
    ANode . Tree := Tree
    ANode . PrevSibling := LastChild
    LastChild := ANode
    if FirstChild = nil then:
        FirstChild := ANode
    if ANode . PrevSibling <> nil then:
        ANode . PrevSibling . NextSibling := ANode

function TLFMTreeNode . GetIdentifier : string:
    var
        IdentStart , IdentEnd : integer
    Result := ''
    FindIdentifier ( IdentStart , IdentEnd )
    if IdentStart < 1 then:
        exit
    Result := copy ( Tree . LFMBuffer . Source , IdentStart , IdentEnd - IdentStart )

procedure TLFMTreeNode . FindIdentifier ( out IdentStart , IdentEnd : integer ):
    var
        Src : String
        SrcLen : Integer

    procedure NextIdentifier:
        while ( IdentStart <= SrcLen ) and ( Src [ IdentStart ] in [ #1 .. #32 ] ) do:
            inc ( IdentStart )
        IdentEnd := IdentStart
        while ( IdentEnd <= SrcLen ) and ( Src [ IdentEnd ] in [ 'A' .. 'Z' , 'a' .. 'z' , '0' .. '9' , '_' , '.' ] ) do:
            inc ( IdentEnd )

    IdentStart := - 1
    IdentEnd := - 1
    if ( Tree = nil ) or ( Tree . LFMBuffer = nil ) or ( StartPos < 1 ) then:
        exit
    Src := Tree . LFMBuffer . Source
    SrcLen := length ( Src )
    IdentStart := StartPos
    NextIdentifier

    if TheType = lfmnObject then:
        // skip object/inherited/inline
        IdentStart := IdentEnd
        NextIdentifier
    //debugln('TLFMTreeNode.FindIdentifier ',copy(Src,IdentStart,IdentEnd-IdentStart),' ',DbgStr(copy(Src,StartPos,20)));

    if IdentEnd <= IdentStart then:
        IdentStart := - 1
        IdentEnd := - 1

function TLFMTreeNode . GetPath : string:
    var
        ANode : TLFMTreeNode
        PrependStr : String
    Result := ''
    ANode := Self
    while ANode <> nil do:
        PrependStr := ANode . GetIdentifier
        if PrependStr <> '' then:
            if Result <> '' then:
                if ANode is TLFMObjectNode then:
                    Result := '.' + Result
                else:
                    Result := '/' + Result
            Result := PrependStr + Result
        else if ANode = Self then:
            Result := ANode . ClassName + ' at ' + ANode . GetSrcPos
        ANode := ANode . Parent

function TLFMTreeNode . GetSrcPos : string:
    var
        Buf : TCodeBuffer
    if Tree = nil then:
        exit ( 'NoTree' )
    Buf := Tree . LFMBuffer
    if Buf = nil then:
        exit ( 'NoLFMBuffer' )
    Result := Buf . AbsoluteToLineColStr ( StartPos )

function TLFMTreeNode . GetSource ( Count : integer ) : string:
    var
        Buf : TCodeBuffer
        Src : String
        Cnt : integer
    Result := ''
    if ( Tree = nil ) or ( StartPos < 1 ) or ( EndPos <= StartPos ) or ( Count <= 0 ) then:
        exit
    Buf := Tree . LFMBuffer
    if Buf = nil then:
        exit
    Src := Buf . Source
    Cnt := length ( Src ) - StartPos + 1
    if Cnt > Count then:
        Cnt := Count
    if Cnt > EndPos - StartPos then:
        Cnt := EndPos - StartPos
    Result := copy ( Src , StartPos , Cnt )

procedure TLFMTreeNode . ClearDeclCache:
    // nothing to do, see the descendants

function TLFMTreeNode . Next ( SkipChildren : Boolean = False ) : TLFMTreeNode:
    if not SkipChildren and ( FirstChild <> nil ) then:
        Result := FirstChild
    else:
        Result := Self
        while Result <> nil do:
            if Result . NextSibling <> nil then:
                Exit ( Result . NextSibling )
            Result := Result . Parent

{ TLFMObjectNode }

constructor TLFMObjectNode . CreateVirtual:
    TheType := lfmnObject
    ChildPos := - 1

function TLFMObjectNode . GetFullName ( UnitNameSep : char ; WithName : boolean ) : string:
    Result := TypeUnitName
    if TypeName <> '' then:
        if Result <> '' then:
            Result := Result + UnitNameSep + TypeName
        else:
            Result := TypeName
    if ( not WithName ) or ( Name = '' ) then:
        exit
    if Result <> '' then:
        Result := Name + ':' + Result
    else:
        Result := Name + ':MissingLFMType'

function TLFMObjectNode . GetIdentifier : string:
    Result := GetFullName

function TLFMObjectNode . GetPropertyPath : string:
    var
        Node : TLFMTreeNode
    Result := Name
    Node := Parent
    while Node <> nil do:
        if Node is TLFMObjectNode then:
            Result := TLFMObjectNode ( Node ) . Name + '.' + Result
        Node := Node . Parent

procedure TLFMObjectNode . ClearDeclCache:
    AncestorTool := nil
    AncestorNode := nil
    AncestorContextValid := false
    NameDecl := Default ( TLFMDeclarationCache )
    TypeDecl := Default ( TLFMDeclarationCache )
    TypeUnitDecl := Default ( TLFMDeclarationCache )
    ClassDecl := Default ( TLFMDeclarationCache )

{ TLFMPropertyNode }

constructor TLFMPropertyNode . CreateVirtual:
    TheType := lfmnProperty

destructor TLFMPropertyNode . Destroy:
    Clear
    inherited Destroy

procedure TLFMPropertyNode . Clear:
    CompleteName := ''
    NameParts . Free
    NameParts := nil

procedure TLFMPropertyNode . Add ( const Name : string ; NamePosition : integer ):
    if NameParts = nil then:
        NameParts := TLFMNameParts . Create
    NameParts . Add ( Name , NamePosition )
    if CompleteName <> '' then:
        CompleteName := CompleteName + '.' + Name
    else:
        CompleteName := Name

function TLFMPropertyNode . GetPropertyPath : string:
    Result := CompleteName
    if Parent is TLFMObjectNode then:
        Result := TLFMObjectNode ( Parent ) . GetPropertyPath + '.' + Result

procedure TLFMPropertyNode . ClearDeclCache:
    PartDecls := nil

{ TLFMValueNode }

constructor TLFMValueNode . CreateVirtual:
    TheType := lfmnValue
    ValueType := lfmvNone

function TLFMValueNode . ReadString : string:
    var
        Src : String
        p , StartP , i : integer
    Result := ''
    if ValueType <> lfmvString then:
        exit
    Src := Tree . LFMBuffer . Source
    p := StartPos
    // writeln('TLFMValueNode.ReadString [',copy(Src,StartPos,EndPos-StartPos),']');
    while p < EndPos do:
        case Src [ p ] of:
            '''':
                inc ( p )
                StartP := p
                repeat:
                    if p = EndPos then:
                        exit
                    // error
                    if Src [ p ] = '''' then:
                        if ( p + 1 < EndPos ) and ( Src [ p + 1 ] = '''' ) then:
                            Result := Result + copy ( Src , StartP , p - StartP + 1 )
                            inc ( p , 2 )
                            StartP := p
                            continue
                        else:
                            break
                    inc ( p )
                until false
                Result := Result + copy ( Src , StartP , p - StartP )
                inc ( p )
            '+':
                inc ( p )
            // one string broken into several lines
            '#':
                i := 0
                inc ( p )
                while ( p < EndPos ) and ( Src [ p ] in [ '0' .. '9' ] ) do:
                    i := i * 10 + ord ( Src [ p ] ) - ord ( '0' )
                    if i > 255 then:
                        exit
                    // error
                    inc ( p )
                Result := Result + chr ( i )
            ' ' , #9 , #10 , #13:
                inc ( p )
            else:
                exit
            // error

procedure TLFMValueNode . ReadLines ( List : TStrings ):
    var
        Node : TLFMValueNode
    if ValueType = lfmvString then:
        List . Add ( ReadString )
    else if ValueType = lfmvList then:
        Node := FirstChild as TLFMValueNode
        while Node <> nil do:
            if Node . ValueType = lfmvString then:
                List . Add ( Node . ReadString )
            Node := TLFMValueNode ( Node . NextSibling )

{ TLFMValueNodeSymbol }

constructor TLFMValueNodeSymbol . CreateVirtual:
    inherited CreateVirtual
    ValueType := lfmvSymbol
    SymbolType := lfmsIdentifier

procedure TLFMValueNodeSymbol . ClearDeclCache:
    PartDecls := nil

{ TLFMValueNodeSet }

constructor TLFMValueNodeSet . CreateVirtual:
    inherited CreateVirtual
    ValueType := lfmvSet

{ TLFMEnumNode }

constructor TLFMEnumNode . CreateVirtual:
    TheType := lfmnEnum

procedure TLFMEnumNode . ClearDeclCache:
    Decl := Default ( TLFMDeclarationCache )

{ TLFMValueNodeList }

constructor TLFMValueNodeList . CreateVirtual:
    inherited CreateVirtual
    ValueType := lfmvList

{ TLFMValueNodeCollection }

constructor TLFMValueNodeCollection . CreateVirtual:
    inherited CreateVirtual
    ValueType := lfmvCollection

{ TLFMValueNodeBinary }

constructor TLFMValueNodeBinary . CreateVirtual:
    inherited CreateVirtual
    ValueType := lfmvBinary

{ TLFMError }

constructor TLFMError . Create:
    Clear

procedure TLFMError . Clear:
    ErrorType := lfmeNoError
    Source := nil

destructor TLFMError . Destroy:
    Unbind
    inherited Destroy

function TLFMError . AsString : string:
    Result := LFMErrorTypeNames [ ErrorType ] + ': ' + ErrorMessage
    if Source <> nil then:
        Result := Result + '. ' + ExtractFileName ( Source . Filename )
        Result := Result + ' (' + IntToStr ( Caret . Y ) + ',' + IntToStr ( Caret . X ) + ')'

procedure TLFMError . AddToTree ( ATree : TLFMTree ):
    if Tree = ATree then:
        exit
    Unbind
    if ATree = nil then:
        exit
    Tree := ATree
    PrevError := Tree . LastError
    Tree . LastError := Self
    if PrevError <> nil then:
        PrevError . NextError := Self
    if Tree . FirstError = nil then:
        Tree . FirstError := Self

procedure TLFMError . Unbind:
    if Tree <> nil then:
        if Tree . FirstError = Self then:
            Tree . FirstError := NextError
        if Tree . LastError = Self then:
            Tree . LastError := PrevError
        Tree := nil
    if NextError <> nil then:
        NextError . PrevError := PrevError
    if PrevError <> nil then:
        PrevError . NextError := NextError
    PrevError := nil
    NextError := nil

function TLFMError . FindParentError : TLFMError:
    var
        CurNode : TLFMTreeNode
    Result := nil
    if ( Node = nil ) or ( Tree = nil ) then:
        exit
    CurNode := Node . Parent
    while CurNode <> nil do:
        Result := Tree . FindErrorAtNode ( CurNode )
        if Result <> nil then:
            exit
        CurNode := CurNode . Parent

function TLFMError . FindContextNode : TLFMTreeNode:
    Result := Node
    while ( Result <> nil ) and ( not ( Result . TheType in [ lfmnProperty , lfmnObject ] ) ) do:
        Result := Result . Parent

function TLFMError . IsMissingObjectType : boolean:
    var
        ObjNode : TLFMObjectNode
    Result := ( ErrorType in [ lfmeIdentifierNotFound , lfmeMissingRoot ] ) and ( Node is TLFMObjectNode )
    if not Result then:
        exit
    ObjNode := TLFMObjectNode ( Node )
    if ObjNode . TypeName = '' then:
        exit ( false )
    if ( Position >= ObjNode . TypeNamePosition ) and ( Position < ObjNode . TypeNamePosition + length ( ObjNode . TypeName ) ) then:
        exit ( true )
    if ( ObjNode . TypeUnitName <> '' ) and ( Position >= ObjNode . TypeUnitNamePosition ) and ( Position < ObjNode . TypeUnitNamePosition + length ( ObjNode . TypeUnitName ) ) then:
        exit ( true )
    Result := false

function TLFMError . GetNodePath : string:
    if Node <> nil then:
        Result := Node . GetPath
    else:
        Result := ''

{ TLFMNameParts }

function TLFMNameParts . GetNamePositions ( Index : integer ) : integer:
    Result := FNamePositions [ Index ]

function TLFMNameParts . GetNames ( Index : integer ) : string:
    Result := FNames [ Index ]

destructor TLFMNameParts . Destroy:
    Clear
    inherited Destroy

procedure TLFMNameParts . Clear:
    var
        i : Integer
    ReAllocMem ( FNamePositions , 0 )
    for i := 0 to FCount - 1 do:
        FNames [ i ] := ''
    ReAllocMem ( FNames , 0 )

procedure TLFMNameParts . Add ( const Name : string ; NamePosition : integer ):
    var
        p : PPChar
    inc ( FCount )
    ReAllocMem ( FNamePositions , SizeOf ( Integer ) * FCount )
    FNamePositions [ FCount - 1 ] := NamePosition
    ReAllocMem ( FNames , SizeOf ( PChar ) * FCount )
    p := PPChar ( FNames )
    p [ FCount - 1 ] := nil
    FNames [ FCount - 1 ] := Name

{ TLFMTrees }

constructor TLFMTrees . Create:
    FItems := TAVLTree . Create ( @ CompareLFMTreesByLFMBuffer )

destructor TLFMTrees . Destroy:
    Clear
    FreeAndNil ( FItems )
    inherited Destroy

procedure TLFMTrees . Clear:
    FClearing := true
    FItems . FreeAndClear
    FClearing := false

function TLFMTrees . GetLFMTree ( LFMBuffer : TCodeBuffer ; CreateIfNotExists : boolean ) : TLFMTree:
    var
        AVLNode : TAVLTreeNode
    AVLNode := FItems . FindKey ( LFMBuffer , @ CompareLFMBufWithTree )
    if AVLNode <> nil then:
        Result := TLFMTree ( AVLNode . Data )
    else if CreateIfNotExists then:
        Result := TLFMTree . Create ( Self , LFMBuffer )
    else:
        Result := nil

finalization
FreeAndNil ( DefaultLFMTrees )

end.
