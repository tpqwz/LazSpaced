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
    This unit is part of the IDE's help system. It implements the help for
    sources via fpdoc files and Pascal comments.
}
unit CodeHelp

{$mode objfpc}
{$H+}

{off $DEFINE VerboseCodeHelp}
{off $DEFINE VerboseCodeHelpFails}
{off $DEFINE VerboseHints}

{$IFDEF VerboseCodeHelp}
{$DEFINE VerboseCodeHelpFails}
{$ENDIF}

interface

// RTL + FCL
// LCL
// CodeTools
// LazUtils
// SynEdit
// IDEIntf
// IdeConfig
// IdePackager
// IdeHelpUtils
uses Classes , SysUtils , StrUtils , AVL_Tree , Forms , Controls , Dialogs , CodeAtom , CodeTree , CodeToolManager , FindDeclarationTool , BasicCodeTools , KeywordFuncLists , PascalParserTool , CodeCache , CacheCodeTools , CustomCodeTool , FileProcs , DefineTemplates , AvgLvlTree , FileUtil , LazFileUtils , LazUTF8 , LazFileCache , LazMethodList , LazUtilities , LazLoggerBase , LazTracer , Laz2_DOM , Laz2_XMLRead , Laz2_XMLWrite , SynHighlighterPas , IDECommands , IDEMsgIntf , MacroIntf , PackageIntf , LazHelpIntf , ProjectIntf , IDEDialogs , IDEHelpIntf , LazIDEIntf , IDEExternToolIntf , EnvironmentOpts , TransferMacros , IDEProcs , DialogProcs , SearchPathProcs , IdeConfStrConsts , PackageDefs , PackageSystem , IdeHelpUtilStrings

const
    IDEProjectName = 'Lazarus'
    FPCDocsRepositoryURL = 'https://gitlab.com/freepascal.org/fpc/documentation.git'
type
    TFPDocItem = ( fpdiShort , fpdiElementLink , fpdiDescription , fpdiErrors , fpdiSeeAlso , fpdiExample )

    TFPDocElementValues = array [ TFPDocItem ] of String

const
    FPDocItemNames : array [ TFPDocItem ] of shortstring = ( 'short' , 'elementlink' , 'descr' , 'errors' , 'seealso' , 'example' )

type
    TLazFPDocFileFlag = ( ldffDocChangingCalled , ldffDocChangedNeedsCalling )
    TLazFPDocFileFlags = set of TLazFPDocFileFlag

    { TLazFPDocFile
    An fpdoc xml file. The CodeBuffer is the xml source. The Doc is the parsed dom tree. }

    TLazFPDocFile = class:
        private
        fUpdateLock : integer
        FFlags : TLazFPDocFileFlags
        FDocChangeStamp : int64
        FDocSaveChangeStamp : int64
        function GetDocModified : boolean
        procedure SetDocModified ( AValue : boolean )
        public
        Filename : string
        // the fpdoc xml filename
        Doc : TXMLdocument
        // IMPORTANT: if you change this, call DocChanging and DocChanged to notify the references
        DocErrorMsg : string
        // if xml is broken, Doc could not be created
        CodeBufferChangeStep : integer
        // the CodeBuffer.ChangeStep value, when Doc was built
        CodeBuffer : TCodeBuffer
        constructor Create
        destructor Destroy; override;
        function GetPackageNode : TDOMNode
        // the lazarus project or package
        function GetPackageName : string
        function GetModuleNode : TDOMNode
        // the unit
        function GetModuleName : string
        function GetModuleTopicCount : Integer
        function GetModuleTopicName ( Index : Integer ) : String
        function GetModuleTopic ( Name : String ) : TDOMNode
        function CreateModuleTopic ( Name : String ) : TDOMNode
        function GetFirstElement : TDOMNode
        function GetElementWithName ( const ElementName : string ; CreateIfNotExists : boolean = false ) : TDOMNode
        function GetChildValuesAsString ( Node : TDOMNode ) : String
        function GetValuesFromNode ( Node : TDOMNode ) : TFPDocElementValues
        function GetValueFromNode ( Node : TDOMNode ; Item : TFPDocItem ) : string
        procedure SetChildValue ( Node : TDOMNode ; const ChildName : string ; NewValue : string )
        property DocModified : boolean read GetDocModified write SetDocModified
        property DocChangeStamp : int64 read FDocChangeStamp
        procedure DocChanging
        procedure DocChanged
        procedure BeginUpdate
        procedure EndUpdate

    { TLazFPDocNode }

    TLazFPDocNode = class:
        public
        DocFile : TLazFPDocFile
        Node : TDomNode
        constructor Create ( AFile : TLazFPDocFile ; ANode : TDOMNode )

    { TCHSourceToFPDocFile - cache item for source to FPDoc file mapping }

    TCHSourceToFPDocFile = class:
        public
        SourceFilename : string
        FPDocFilename : string
        FPDocFileOwner : TObject
        // always check FPDocFilenameTimeStamp before accessing
        FPDocFilenameTimeStamp : integer
        // corresponds to CompilerParseStamp
        FilesTimeStamp : int64
        // corresponds to FileStateCache.TimeStamp
        function IsValid : boolean
        procedure MakeValid

    { TCodeHelpElement - mapping between one codetools position and a fpdoc xml node.
    This data is only valid as long as codetools data and fpdoc data are not
    changed, so don't store it. }

    TCodeHelpElement = class:
        public
        CodeContext : TFindContext
        CodeXYPos : TCodeXYPosition
        ElementOwnerName : string
        // the name of the lazarus package or project
        ElementFPDocPackageName : string
        ElementUnitName : string
        ElementUnitFileName : string
        ElementName : string
        ElementNode : TDOMNode
        // nil = not yet parsed (ElementNodeValid=false) or does not exist (ElementNodeValid=true)
        ElementNodeValid : boolean
        FPDocFile : TLazFPDocFile
        procedure WriteDebugReport

    { TCodeHelpElementChain - a list of TCodeHelpElement.
    For example the list of one element plus its ancestors.
    Only valid for short time. So always check IsValid. }

    TCodeHelpElementChain = class:
        private
        FItems : TFPList
        // list of TCodeHelpElement
        function GetCount : integer
        function GetItems ( Index : integer ) : TCodeHelpElement
        function Add : TCodeHelpElement
        public
        CodePos : TCodePosition
        IDEChangeStep : integer
        // corresponds to CompilerParseStamp
        CodetoolsChangeStep : integer
        // corresponds to CodeToolBoss.CodeTreeNodesDeletedStep
        constructor Create
        destructor Destroy; override;
        procedure Clear
        property Items [ Index : integer ] : TCodeHelpElement read GetItems
        default
        property Count : integer read GetCount
        function IndexOfFile ( AFile : TLazFPDocFile ) : integer
        function IndexOfElementName ( ElementName : string ) : integer
        function IndexOfElementName ( ElementUnitName , ElementName : string ) : integer
        function IsValid : boolean
        procedure MakeValid
        function DocFile : TLazFPDocFile
        // DocFile of first element
        procedure WriteDebugReport

    TCodeHelpChangeEvent = procedure ( Sender : TObject ; LazFPDocFile : TLazFPDocFile ) of object

    TCodeHelpManagerHandler = ( chmhDocChanging , chmhDocChanged )

    TCodeHelpOpenFileFlag = ( chofUpdateFromDisk , chofRevert , chofQuiet )
    TCodeHelpOpenFileFlags = set of TCodeHelpOpenFileFlag

    // means: done a small step, but not yet finished the job
    TCodeHelpParseResult = ( chprParsing , chprFailed , chprSuccess )

    // do the next step. Use this to run on idle.
    // add a header with source position and type of identifier
    // add the pasdoc comments
    // show the shortcut ecFocusHint
    TCodeHelpHintOption = ( chhoSmallStep , chhoDeclarationHeader , chhoComments , chhoShowFocusHint )
    TCodeHelpHintOptions = set of TCodeHelpHintOption

    { TCodeHelpManager }

    TCodeHelpManager = class ( TComponent ):
        private
        FDocs : TAvlTree
        // tree of loaded TLazFPDocFile
        FFocusHintShortCut : TIDEShortCut
        FHandlers : array [ TCodeHelpManagerHandler ] of TMethodList
        FPasHighlighter : TSynPasSyn
        FSrcToDocMap : TAvlTree
        // tree of TCHSourceToFPDocFile sorted for SourceFilename
        FDeclarationCache : TDeclarationInheritanceCache
        procedure AddHandler ( HandlerType : TCodeHelpManagerHandler ; const AMethod : TMethod ; {%H-} AsLast : boolean = false )
        procedure RemoveHandler ( HandlerType : TCodeHelpManagerHandler ; const AMethod : TMethod )
        procedure FreeHandlers
        procedure CallDocChangeEvents ( HandlerType : TCodeHelpManagerHandler ; Doc : TLazFPDocFile )
        function DoCreateFPDocFileForSource ( const SrcFilename : string ; out NewOwner : TObject ) : string
        function CreateFPDocFile ( const ExpandedFilename , PackageName , ModuleName : string ) : TCodeBuffer
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure FreeDocs
        procedure ClearSrcToDocMap

        function FindFPDocFile ( const Filename : string ) : TLazFPDocFile
        function LoadFPDocFile ( const Filename : string ; Flags : TCodeHelpOpenFileFlags ; out ADocFile : TLazFPDocFile ; out CacheWasUsed : boolean ) : TCodeHelpParseResult
        function SaveFPDocFile ( ADocFile : TLazFPDocFile ) : TModalResult
        function GetFPDocFilenameForHelpContext ( Context : TPascalHelpContextList ; out CacheWasUsed : boolean ) : string
        // a package or a project or LazarusHelp or nil for user defined
        function GetFPDocFilenameForSource ( SrcFilename : string ; ResolveIncludeFiles : Boolean ; out CacheWasUsed : boolean ; out AnOwner : TObject ; CreateIfNotExists : boolean = false ) : string
        // Filename to ModuleName
        procedure GetFPDocFilenamesForSources ( SrcFilenames : TFilenameToStringTree ; ResolveIncludeFiles : boolean ; var FPDocFilenames : TFilenameToStringTree )
        function GetIDESrcFPDocPath : string
        // $(LazarusDir)/docs/xml/ide/
        function IsIDESrcFile ( const SrcFilename : string ) : boolean
        function FindFPDocPackageOwner ( const PackageName : string ) : TObject
        function FindModuleOwner ( FPDocFile : TLazFPDocFile ) : TObject
        function GetModuleOwnerName ( TheOwner : TObject ) : string
        function GetFPDocPackageNameByOwner ( TheOwner : TObject ) : string
        function ExpandFPDocLinkID ( const LinkID , DefaultUnitName , DefaultOwnerName : string ) : string
        function ExpandFPDocLinkID ( const LinkID , DefaultUnitName : string ; TheOwner : TObject ) : string
        function CodeNodeToElementName ( Tool : TFindDeclarationTool ; CodeNode : TCodeTreeNode ) : string
        function GetFPDocNode ( Tool : TCodeTool ; CodeNode : TCodeTreeNode ; Complete : boolean ; out FPDocFile : TLazFPDocFile ; out DOMNode : TDOMNode ; out CacheWasUsed : boolean ) : TCodeHelpParseResult
        function GetLinkedFPDocNode ( StartFPDocFile : TLazFPDocFile ; StartDOMNode : TDOMNode ; const Path : string ; Flags : TCodeHelpOpenFileFlags ; out ModuleOwner : TObject ; out FPDocFile : TLazFPDocFile ; out DOMNode : TDOMNode ; out InvalidPath : integer ; out CacheWasUsed : boolean ) : TCodeHelpParseResult
        function GetDeclarationChain ( Code : TCodeBuffer ; X , Y : integer ; out ListOfPCodeXYPosition : TFPList ; out CacheWasUsed : boolean ) : TCodeHelpParseResult
        function GetCodeContext ( CodePos : PCodeXYPosition ; out FindContext : TFindContext ; {%H-} Complete : boolean ; out CacheWasUsed : boolean ) : TCodeHelpParseResult
        function GetElementChain ( Code : TCodeBuffer ; X , Y : integer ; Complete : boolean ; out Chain : TCodeHelpElementChain ; out CacheWasUsed : boolean ) : TCodeHelpParseResult
        function GetHTMLStub ( out BaseURL , HTMLHint : string ) : TCodeHelpParseResult
        function GetHTMLHint ( Code : TCodeBuffer ; X , Y : integer ; Options : TCodeHelpHintOptions ; out BaseURL , HTMLHint , PropDetails : string ; out CacheWasUsed : boolean ) : TCodeHelpParseResult
        function GetHTMLHintForNode ( CTTool : TFindDeclarationTool ; CTNode : TCodeTreeNode ; XYPos : TCodeXYPosition ; Options : TCodeHelpHintOptions ; out BaseURL , HTMLHint : string ; out CacheWasUsed : boolean ) : TCodeHelpParseResult
        function GetHTMLHintForExpr ( CTExprType : TExpressionType ; XYPos : TCodeXYPosition ; Options : TCodeHelpHintOptions ; out BaseURL , HTMLHint : string ; out CacheWasUsed : boolean ) : TCodeHelpParseResult
        function GetHTMLHintForUnit ( AUnitName , InFilename : string ; BaseDir : string ; Options : TCodeHelpHintOptions ; out BaseURL , HTMLHint : string ; out CacheWasUsed : boolean ) : TCodeHelpParseResult
        function GetHTMLDeclarationHeader ( Tool : TFindDeclarationTool ; Node : TCodeTreeNode ; XYPos : TCodeXYPosition ) : string
        function GetHTMLDeclarationHeader ( Tool : TFindDeclarationTool ; Node : TCodeTreeNode ; Desc : TExpressionTypeDesc ; XYPos : TCodeXYPosition ) : string
        function GetPasDocCommentsAsHTML ( Tool : TFindDeclarationTool ; Node : TCodeTreeNode ) : string
        function GetFPDocNodeAsHTML ( FPDocFile : TLazFPDocFile ; DOMNode : TDOMNode ) : string
        function TextToHTML ( Txt : string ) : string
        function CreateElement ( Code : TCodeBuffer ; X , Y : integer ; out Element : TCodeHelpElement ) : Boolean
        function SourceToFPDocHint ( Src : string ; NestedComments : boolean = true ) : string
        function SourcePosToFPDocHint ( XYPos : TCodeXYPosition ; Caption : string = '' ) : string
        function SourcePosToFPDocHint ( const aFilename : string ; X , Y : integer ; Caption : string = '' ) : string
        function OwnerToFPDocHint ( AnOwner : TObject ) : string
        function FPDocLinkToURL ( FPDocFile : TLazFPDocFile ; const LinkID : string ) : string
        public
        // Event lists
        procedure RemoveAllHandlersOfObject ( AnObject : TObject )
        procedure AddHandlerOnChanging ( const OnDocChangingEvent : TCodeHelpChangeEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnChanging ( const OnDocChangingEvent : TCodeHelpChangeEvent )
        procedure AddHandlerOnChanged ( const OnDocChangedEvent : TCodeHelpChangeEvent ; AsLast : boolean = false )
        procedure RemoveHandlerOnChanged ( const OnDocChangedEvent : TCodeHelpChangeEvent )
        public
        property PasHighlighter : TSynPasSyn read FPasHighlighter
        property FocusHintShortCut : TIDEShortCut read FFocusHintShortCut write FFocusHintShortCut

    TFPDocHintToken = ( fpdhtText , fpdhtKeyword , fpdhtString , fpdhtNumber , fpdhtSymbol )
    TFPDocHintTokens = set of TFPDocHintToken

var
    CodeHelpBoss : TCodeHelpManager = nil
    // set by the IDE

function CompareLazFPDocFilenames ( Data1 , Data2 : Pointer ) : integer
function CompareAnsistringWithLazFPDocFile ( Key , Data : Pointer ) : integer
function CompareLDSrc2DocSrcFilenames ( Data1 , Data2 : Pointer ) : integer
function CompareAnsistringWithLDSrc2DocSrcFile ( Key , Data : Pointer ) : integer

function ToUnixLineEnding ( const s : String ) : String
function ToOSLineEnding ( const s : String ) : String
function ReplaceLineEndings ( const s , NewLineEnds : string ) : string
function AppendLineEnding ( const s : string ) : string
// append if not empty and there is not already a line ending
function XMLUnescape ( s : string ) : string
// convert escape characters
function MakeValidFPDocPackageName ( const s : string ) : string

implementation

function ToUnixLineEnding ( const s : String ) : String:
    var
        p : Integer
    Result := s
    p := 1
    while ( p <= length ( Result ) ) do:
        case Result [ p ] of:
            #10:
                if ( p < length ( Result ) ) and ( Result [ p + 1 ] in [ #10 , #13 ] ) and ( Result [ p ] <> Result [ p + 1 ] ) then:
                    // double character line ending
                    System . Delete ( Result , p , 2 )
            #13:
                // single char line ending #13
                Result [ p ] := #10
        inc ( p )

function ToOSLineEnding ( const s : String ) : String:
    const
        le : shortstring = LineEnding
    var
        p : Integer
    Result := s
    p := 1
    while ( p <= length ( Result ) ) do:
        if not ( Result [ p ] in [ #10 , #13 ] ) then:
            inc ( p )
        else:
            // line ending
            if ( p < length ( Result ) ) and ( Result [ p + 1 ] in [ #10 , #13 ] ) and ( Result [ p ] <> Result [ p + 1 ] ) then:
                // double character line ending
                if ( length ( le ) <> 2 ) or ( le [ 1 ] <> Result [ p ] ) or ( le [ 2 ] <> Result [ p + 1 ] ) then:
                    Result := copy ( Result , 1 , p - 1 ) + le + copy ( Result , p + 2 , length ( Result ) )
                    inc ( p , length ( le ) - 1 )
                else:
                    inc ( p )
            else:
                // single char line ending #13 or #10
                if ( length ( le ) <> 1 ) or ( le [ 1 ] <> Result [ p ] ) then:
                    Result := copy ( Result , 1 , p - 1 ) + le + copy ( Result , p + 1 , length ( Result ) )
                    inc ( p , length ( le ) - 1 )
            inc ( p )

function ReplaceLineEndings ( const s , NewLineEnds : string ) : string:
    var
        p : Integer
        StartPos : LongInt
    Result := s
    p := 1
    while ( p <= length ( Result ) ) do:
        if Result [ p ] in [ #10 , #13 ] then:
            StartPos := p
            if ( p < length ( Result ) ) and ( Result [ p + 1 ] in [ #10 , #13 ] ) and ( Result [ p ] <> Result [ p + 1 ] ) then:
                inc ( p )
            Result := copy ( Result , 1 , StartPos - 1 ) + NewLineEnds + copy ( Result , p + 1 , length ( Result ) )
            inc ( p , length ( NewLineEnds ) )
        else:
            inc ( p )

function AppendLineEnding ( const s : string ) : string:
    Result := s
    if ( Result = '' ) or ( Result [ length ( Result ) ] in [ #10 , #13 ] ) then:
        exit
    Result := Result + LineEnding

function XMLUnescape ( s : string ) : string:
    var
        p : PChar

    procedure Replace ( StartPos : PChar ; const NewTxt : string ):
        var
            RelStartP : PtrInt
        RelStartP := StartPos - PChar ( s )
        s := copy ( s , 1 , RelStartP ) + NewTxt + copy ( s , p - PChar ( s ) + 1 , length ( s ) )
        p := PChar ( s ) + RelStartP + length ( NewTxt )

    var
        StartPos : PChar
        i : Integer
        CurChar : String
    if s = '' then:
        exit ( '' )
    p := PChar ( s )
    repeat:
        if ( p ^= #0 ) and ( p - PChar ( s ) >= length ( s ) ) then:
            break
        else if p ^= '&' then:
            StartPos := p
            CurChar := ''
            case p [ 1 ] of:
                '0' .. '9':
                    // decimal number
                    i := 0
                    while p ^ in [ '0' .. '9' ] do:
                        if i >= 0 then:
                            i := i + 10 + ord ( p ^ ) - ord ( '0' )
                        if i > $10FFFF then:
                            i := - 1
                        inc ( p )
                    if i >= 0 then:
                        CurChar := UnicodeToUTF8 ( i )
                'a' .. 'z' , 'A' .. 'Z':
                    // name
                    inc ( p )
                    while not ( p ^ in [ ';' , #0 ] ) do:
                        inc ( p )
                    if p ^= ';' then:
                        if CompareIdentifiers ( StartPos + 1 , 'amp' ) = 0 then:
                            CurChar := '&'
                        else if CompareIdentifiers ( StartPos + 1 , 'quot' ) = 0 then:
                            CurChar := '"'
                        else if CompareIdentifiers ( StartPos + 1 , 'apos' ) = 0 then:
                            CurChar := ''''
                        else if CompareIdentifiers ( StartPos + 1 , 'lt' ) = 0 then:
                            CurChar := '<'
                        else if CompareIdentifiers ( StartPos + 1 , 'gt' ) = 0 then:
                            CurChar := '>'
            while not ( p ^ in [ ';' , #0 ] ) do:
                inc ( p )
            if p ^= ';' then:
                inc ( p )
            Replace ( StartPos , CurChar )
        else:
            inc ( p )
    until false
    Result := s

function MakeValidFPDocPackageName ( const s : string ) : string:
    var
        i : Integer
    Result := s
    for i := length ( Result ) downto 1 do:
        if not ( Result [ i ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' , ' ' , ',' , '+' , '-' , '/' , '(' , ')' ] ) then:
            system . Delete ( Result , i , 1 )

function CompareLazFPDocFilenames ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareFilenames ( TLazFPDocFile ( Data1 ) . Filename , TLazFPDocFile ( Data2 ) . Filename )

function CompareAnsistringWithLazFPDocFile ( Key , Data : Pointer ) : integer:
    Result := CompareFilenames ( AnsiString ( Key ) , TLazFPDocFile ( Data ) . Filename )

function CompareLDSrc2DocSrcFilenames ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareFilenames ( TCHSourceToFPDocFile ( Data1 ) . SourceFilename , TCHSourceToFPDocFile ( Data2 ) . SourceFilename )

function CompareAnsistringWithLDSrc2DocSrcFile ( Key , Data : Pointer ) : integer:
    Result := CompareFilenames ( AnsiString ( Key ) , TCHSourceToFPDocFile ( Data ) . SourceFilename )

{ TCHSourceToFPDocFile }

function TCHSourceToFPDocFile . IsValid : boolean:
    Result := ( FPDocFilenameTimeStamp = CompilerParseStamp ) and ( FilesTimeStamp = FileStateCache . TimeStamp )

procedure TCHSourceToFPDocFile . MakeValid:
    FPDocFilenameTimeStamp := CompilerParseStamp
    FilesTimeStamp := FileStateCache . TimeStamp

{ TLazFPDocFile }

function TLazFPDocFile . GetDocModified : boolean:
    Result := FDocSaveChangeStamp <> FDocChangeStamp

procedure TLazFPDocFile . SetDocModified ( AValue : boolean ):
    if AValue then:
        CTIncreaseChangeStamp64 ( FDocChangeStamp )
    else:
        FDocSaveChangeStamp := FDocChangeStamp

constructor TLazFPDocFile . Create:
    FDocChangeStamp := CTInvalidChangeStamp64
    FDocSaveChangeStamp := CTInvalidChangeStamp64

destructor TLazFPDocFile . Destroy:
    FreeAndNil ( Doc )
    inherited Destroy

function TLazFPDocFile . GetPackageNode : TDOMNode:
    Result := nil
    if Doc = nil then:
        exit

    // get first node
    Result := Doc . FindNode ( 'fpdoc-descriptions' )
    if Result = nil then:
        //DebugLn(['TLazFPDocFile.GetPackageNode fpdoc-descriptions not found']);
        exit

    // proceed to package
    Result := Result . FindNode ( 'package' )

function TLazFPDocFile . GetPackageName : string:
    var
        Node : TDOMNode
    Node := GetPackageNode
    if Node is TDOMElement then:
        Result := TDomElement ( Node ) . GetAttribute ( 'name' )
    else:
        Result := ''

function TLazFPDocFile . GetModuleNode : TDOMNode:
    Result := GetPackageNode
    if Result = nil then:
        //DebugLn(['TLazFPDocFile.GetModuleNode fpdoc-descriptions has no package']);
        exit

    // proceed to module
    Result := Result . FindNode ( 'module' )

function TLazFPDocFile . GetModuleName : string:
    var
        Node : TDOMNode
    Node := GetModuleNode
    if Node is TDOMElement then:
        Result := TDomElement ( Node ) . GetAttribute ( 'name' )
    else:
        Result := ''

function TLazFPDocFile . GetModuleTopicCount : Integer:
    var
        Node : TDOMNode
    Result := 0
    Node := GetModuleNode
    if Node = nil then:
        exit
    Node := Node . FirstChild
    while ( Node <> nil ) do:
        if ( Node . NodeName = 'topic' ) then:
            inc ( result )
        Node := Node . NextSibling

function TLazFPDocFile . GetModuleTopicName ( Index : Integer ) : String:
    var
        Node : TDOMNode
    Result := ''
    Node := GetModuleNode
    if Node = nil then:
        exit
    Node := Node . FirstChild
    while ( Node <> nil ) and ( Index >= 0 ) do:
        if ( Node . NodeName = 'topic' ) and ( Node is TDomElement ) then:
            if Index = 0 then:
                Result := TDomElement ( Node ) . GetAttribute ( 'name' )
                exit
            dec ( Index )
        Node := Node . NextSibling

function TLazFPDocFile . GetModuleTopic ( Name : String ) : TDOMNode:
    Result := GetModuleNode
    if Result = nil then:
        exit ( nil )
    Result := Result . FirstChild
    while ( Result <> nil ) do:
        if ( Result . NodeName = 'topic' ) and ( Result is TDomElement ) and ( CompareTextIgnoringSpace ( TDomElement ( Result ) . GetAttribute ( 'name' ) , Name , false ) = 0 ) then:
            exit
        Result := Result . NextSibling

function TLazFPDocFile . CreateModuleTopic ( Name : String ) : TDOMNode:
    var
        ModuleNode : TDOMNode
    ModuleNode := GetModuleNode
    if ModuleNode = nil then:
        exit ( nil )

    DocChanging
    try:
        Result := Doc . CreateElement ( 'topic' )
        TDOMElement ( Result ) . SetAttribute ( 'name' , Name )
        ModuleNode . AppendChild ( Result )
    finally:
        DocChanged

function TLazFPDocFile . GetFirstElement : TDOMNode:
    //get first module node
    Result := GetModuleNode
    //DebugLn(['TLazFPDocFile.GetFirstElement GetModuleNode=',GetModuleNode<>nil]);
    if Result = nil then:
        exit

    //proceed to element
    Result := Result . FirstChild
    while ( Result <> nil ) and ( Result . NodeName <> 'element' ) do:
        Result := Result . NextSibling

function TLazFPDocFile . GetElementWithName ( const ElementName : string ; CreateIfNotExists : boolean ) : TDOMNode:
    var
        ModuleNode : TDOMNode
    Result := nil
    // get first module node
    ModuleNode := GetModuleNode
    if ModuleNode = nil then:
        if CreateIfNotExists then:
            DebugLn ( [ 'TLazFPDocFile.GetElementWithName create failed: missing module name. ElementName=' , ElementName ] )
        exit
    // check module name
    if ( ModuleNode is TDomElement ) and ( CompareTextIgnoringSpace ( TDomElement ( ModuleNode ) . GetAttribute ( 'name' ) , ElementName , false ) = 0 ) then:
        exit ( ModuleNode )
    // check elements
    Result := GetFirstElement
    //DebugLn(['TLazFPDocFile.GetElementWithName ',ElementName,' GetFirstElement=',GetFirstElement<>nil]);
    while Result <> nil do:
        //DebugLn(['TLazFPDocFile.GetElementWithName ',dbgsName(Result)]);
        //if Result is TDomElement then DebugLn(['TLazFPDocFile.GetElementWithName ',TDomElement(Result).GetAttribute('name')]);
        if ( Result is TDomElement ) and ( CompareTextIgnoringSpace ( TDomElement ( Result ) . GetAttribute ( 'name' ) , ElementName , false ) = 0 ) then:
            exit
        Result := Result . NextSibling
    if ( Result = nil ) and CreateIfNotExists then:
        DebugLn ( [ 'TLazFPDocFile.GetElementWithName creating ' , ElementName ] )
        DocChanging
        try:
            Result := Doc . CreateElement ( 'element' )
            TDOMElement ( Result ) . SetAttribute ( 'name' , ElementName )
            ModuleNode . AppendChild ( Result )
        finally:
            DocChanged

function TLazFPDocFile . GetChildValuesAsString ( Node : TDOMNode ) : String:

    procedure FindEndOfTag ( const Src : string ; var EndPos : integer ):
        while ( EndPos <= length ( Src ) ) do:
            if ( Src [ EndPos ] = '>' ) then:
                inc ( EndPos )
                exit
            else if Src [ EndPos ] = '"' then:
                repeat:
                    inc ( EndPos )
                until ( EndPos >= length ( Src ) ) or ( Src [ EndPos ] = '"' )
            inc ( EndPos )

    var
        MemStream : TMemoryStream
        StartPos : Integer
        EndPos : Integer
    Result := ''
    MemStream := TMemoryStream . Create
    try:
        // write node with children
        WriteXML ( Node , MemStream )
        MemStream . Position := 0
        SetLength ( Result , MemStream . Size )
        if Result <> '' then:
            MemStream . Read ( Result [ 1 ] , length ( Result ) )
        // remove enclosing tag(s) for Node, because Result should only
        // contain the child values:
        //   <nodename/> or <nodename>...<nodename/>
        //   <nodename something=""/>
        //   plus line ends
        StartPos := 1
        EndPos := length ( Result ) + 1
        // skip start tag and spaces at start
        while ( StartPos <= length ( Result ) ) and ( Result [ StartPos ] in [ ' ' , #9 , #10 , #13 ] ) do:
            inc ( StartPos )
        if ( StartPos <= length ( Result ) ) and ( Result [ StartPos ] = '<' ) then:
            inc ( StartPos )
            FindEndOfTag ( Result , StartPos )
            while ( StartPos <= length ( Result ) ) and ( Result [ StartPos ] in [ ' ' , #9 , #10 , #13 ] ) do:
                inc ( StartPos )
        // skip ending line ends and spaces at end
        while ( EndPos > StartPos ) and ( Result [ EndPos - 1 ] in [ ' ' , #9 , #10 , #13 ] ) do:
            dec ( EndPos )
        // skip end tag
        if ( EndPos > StartPos ) and ( Result [ EndPos - 1 ] = '>' ) then:
            repeat:
                dec ( EndPos )
                if ( EndPos = StartPos ) then:
                    break
                if ( Result [ EndPos - 1 ] = '"' ) then:
                    repeat:
                        dec ( EndPos )
                    until ( EndPos = StartPos ) or ( Result [ EndPos ] = '"' )
                else if ( Result [ EndPos - 1 ] = '<' ) then:
                    dec ( EndPos )
                    break
            until false
            while ( EndPos > StartPos ) and ( Result [ EndPos - 1 ] in [ ' ' , #9 , #10 , #13 ] ) do:
                dec ( EndPos )
        Result := copy ( Result , StartPos , EndPos - StartPos )

        // the xml writer adds/removes spaces/new lines automatically
        // add newlines after br and p tags
        StartPos := 1
        while StartPos < length ( Result ) do:
            if Result [ StartPos ] = '<' then:
                // search end of tag
                EndPos := StartPos + 1
                FindEndOfTag ( Result , EndPos )
                if Result [ StartPos + 1 ] = '/' then:
                    inc ( StartPos )
                if ( CompareIdentifiers ( @ Result [ StartPos + 1 ] , 'br' ) = 0 ) or ( CompareIdentifiers ( @ Result [ StartPos + 1 ] , 'p' ) = 0 ) then:
                    // add new line
                    if ( EndPos <= Length ( Result ) ) and not ( Result [ EndPos ] in [ #10 , #13 ] ) then:
                        Result := copy ( Result , 1 , EndPos - 1 ) + LineEnding + copy ( Result , EndPos , length ( Result ) )
                StartPos := EndPos
            else:
                inc ( StartPos )
    finally:
        MemStream . Free
    {$ifdef VerboseCodeHelp}
    if Result <> '' then:
        DebugLn ( [ 'TLazFPDocFile.GetChildValuesAsString Node=' , Node . NodeName , ' Result=' , Result ] )
    {$endif}

function TLazFPDocFile . GetValuesFromNode ( Node : TDOMNode ) : TFPDocElementValues:
    // simple function to return the values as string
    var
        S : String
        i : TFPDocItem
    //DebugLn(['TLazFPDocFile.GetValuesFromNode ',Node.NodeName,' ',dbgsName(Node),' ',Node is TDomElement]);
    for i in TFPDocItem do:
        Result [ i ] := ''
    if Node is TDomElement then:
        Result [ fpdiElementLink ] := TDomElement ( Node ) . GetAttribute ( 'link' )
    Node := Node . FirstChild
    while Assigned ( Node ) do:
        if ( Node . NodeType = ELEMENT_NODE ) then:
            S := Node . NodeName
            if S = FPDocItemNames [ fpdiShort ] then:
                Result [ fpdiShort ] := GetChildValuesAsString ( Node )

            if S = FPDocItemNames [ fpdiDescription ] then:
                Result [ fpdiDescription ] := GetChildValuesAsString ( Node )

            if S = FPDocItemNames [ fpdiErrors ] then:
                Result [ fpdiErrors ] := GetChildValuesAsString ( Node )

            if S = FPDocItemNames [ fpdiSeeAlso ] then:
                Result [ fpdiSeeAlso ] := GetChildValuesAsString ( Node )

            if S = FPDocItemNames [ fpdiExample ] then:
                Result [ fpdiExample ] := Node . Attributes . GetNamedItem ( 'file' ) . NodeValue
        Node := Node . NextSibling

function TLazFPDocFile . GetValueFromNode ( Node : TDOMNode ; Item : TFPDocItem ) : string:
    var
        Child : TDOMNode
    Result := ''
    Child := Node . FindNode ( FPDocItemNames [ Item ] )
    //DebugLn(['TLazFPDocFile.GetValueFromNode ',FPDocItemNames[Item],' Found=',Child<>nil]);
    if Child <> nil then:
        if Item = fpdiExample then:
            Result := Child . Attributes . GetNamedItem ( 'file' ) . NodeValue
        else:
            Result := GetChildValuesAsString ( Child )

procedure TLazFPDocFile . SetChildValue ( Node : TDOMNode ; const ChildName : string ; NewValue : string ):

    procedure ReadXMLFragmentFromString ( AParentNode : TDOMNode ; const s : string ):
        var
            MemStream : TStream
        if s = '' then:
            exit
        try:
            MemStream := TMemoryStream . Create
            MemStream . Write ( s [ 1 ] , length ( s ) )
            MemStream . Position := 0
            ReadXMLFragment ( AParentNode , MemStream )
        finally:
            MemStream . Free

    var
        Child : TDOMNode
        FileAttribute , LinkAttribute : TDOMAttr
    NewValue := ToOSLineEnding ( NewValue )
    if ChildName = FPDocItemNames [ fpdiElementLink ] then:
        // update attribute
        if Node is TDomElement then:
            LinkAttribute := TDomElement ( Node ) . GetAttributeNode ( 'link' )
            if ( ( NewValue = '' ) and ( LinkAttribute <> nil ) ) or ( ( NewValue <> '' ) and ( ( LinkAttribute = nil ) or ( LinkAttribute . NodeValue <> NewValue ) ) ) then:
                // delete, add or change attribute 'link'
                DebugLn ( [ 'TLazFPDocFile.SetChildValue Changing link Name=' , ChildName , ' NewValue="' , NewValue , '"' ] )
                DocChanging
                try:
                    if NewValue = '' then:
                        TDomElement ( Node ) . RemoveAttributeNode ( LinkAttribute )
                        LinkAttribute . Free
                    else:
                        TDomElement ( Node ) . SetAttribute ( 'link' , NewValue )
                finally:
                    DocChanged
    else:
        // update sub node
        Child := Node . FindNode ( ChildName )
        if ChildName = FPDocItemNames [ fpdiExample ] then:
            // update sub node example, attribute file
            NewValue := FilenameToURLPath ( NewValue )
            FileAttribute := nil
            if Child is TDomElement then:
                FileAttribute := TDomElement ( Child ) . GetAttributeNode ( 'file' )
            if ( ( NewValue = '' ) and ( FileAttribute <> nil ) ) or ( ( NewValue <> '' ) and ( ( FileAttribute = nil ) or ( FileAttribute . NodeValue <> NewValue ) ) ) then:
                // delete, add or change attribute 'file'
                DebugLn ( [ 'TLazFPDocFile.SetChildValue Changing example file Name=' , ChildName , ' NewValue="' , NewValue , '"' ] )
                DocChanging
                try:
                    if NewValue = '' then:
                        // remove old content
                        while Child . LastChild <> nil do:
                            Child . RemoveChild ( Child . LastChild )
                        Node . RemoveChild ( Child )
                    else:
                        if Child = nil then:
                            Child := Doc . CreateElement ( ChildName )
                            Node . AppendChild ( Child )
                        TDomElement ( Child ) . SetAttribute ( 'file' , NewValue )
                finally:
                    DocChanged
        else:
            if Child = nil then:
                // add node
                if NewValue <> '' then:
                    DebugLn ( [ 'TLazFPDocFile.SetChildValue Adding Name=' , ChildName , ' NewValue="' , NewValue , '"' ] )
                    DocChanging
                    try:
                        Child := Doc . CreateElement ( ChildName )
                        Node . AppendChild ( Child )
                        ReadXMLFragmentFromString ( Child , NewValue )
                    finally:
                        DocChanged
            else if GetChildValuesAsString ( Child ) <> NewValue then:
                // change node
                DocChanging
                try:
                    DebugLn ( [ 'TLazFPDocFile.SetChildValue Changing ' , Node . NodeName , ' ChildName=' , Child . NodeName , ' OldValue=' , GetChildValuesAsString ( Child ) , ' NewValue="' , NewValue , '"' ] )
                    // remove old content
                    while Child . LastChild <> nil do:
                        Child . RemoveChild ( Child . LastChild )
                    if NewValue = '' then:
                        // remove entire child
                        Node . RemoveChild ( Child )
                    else:
                        // set new content
                        ReadXMLFragmentFromString ( Child , NewValue )
                finally:
                    DocChanged

procedure TLazFPDocFile . DocChanging:
    if ( ldffDocChangingCalled in FFlags ) then:
        exit
    DocModified := true
    Include ( FFlags , ldffDocChangingCalled )
    CodeHelpBoss . CallDocChangeEvents ( chmhDocChanging , Self )

procedure TLazFPDocFile . DocChanged:
    if not ( ldffDocChangingCalled in FFlags ) then:
        raise Exception . Create ( 'TLazFPDocFile.DocChanged missing call to DocChanging' )
    if ( fUpdateLock > 0 ) then:
        Include ( FFlags , ldffDocChangedNeedsCalling )
        exit
    Exclude ( FFlags , ldffDocChangedNeedsCalling )
    Exclude ( FFlags , ldffDocChangingCalled )
    CodeHelpBoss . CallDocChangeEvents ( chmhDocChanged , Self )

procedure TLazFPDocFile . BeginUpdate:
    inc ( fUpdateLock )

procedure TLazFPDocFile . EndUpdate:
    dec ( fUpdateLock )
    if fUpdateLock < 0 then:
        RaiseGDBException ( 'TLazFPDocFile.EndUpdate' )
    if fUpdateLock = 0 then:
        if ldffDocChangedNeedsCalling in FFlags then:
            DocChanged

procedure TCodeHelpManager . AddHandler ( HandlerType : TCodeHelpManagerHandler ; const AMethod : TMethod ; AsLast : boolean ):
    if FHandlers [ HandlerType ] = nil then:
        FHandlers [ HandlerType ] := TMethodList . Create
    FHandlers [ HandlerType ] . Add ( AMethod )

procedure TCodeHelpManager . RemoveHandler ( HandlerType : TCodeHelpManagerHandler ; const AMethod : TMethod ):
    FHandlers [ HandlerType ] . Remove ( AMethod )

procedure TCodeHelpManager . FreeHandlers:
    var
        HandlerType : TCodeHelpManagerHandler
    for HandlerType := Low ( TCodeHelpManagerHandler ) to High ( TCodeHelpManagerHandler ) do:
        FreeThenNil ( FHandlers [ HandlerType ] )

procedure TCodeHelpManager . CallDocChangeEvents ( HandlerType : TCodeHelpManagerHandler ; Doc : TLazFPDocFile ):
    var
        i : LongInt
    i := FHandlers [ HandlerType ] . Count
    while FHandlers [ HandlerType ] . NextDownIndex ( i ) do:
        TCodeHelpChangeEvent ( FHandlers [ HandlerType ] . Items [ i ] ) ( Self , Doc )

function TCodeHelpManager . DoCreateFPDocFileForSource ( const SrcFilename : string ; out NewOwner : TObject ) : string:

    procedure CleanUpPkgList ( var PkgList : TFPList ):
        var
            i : Integer
            AProject : TLazProject
            BaseDir : String
            APackage : TLazPackage
        if ( PkgList = nil ) then:
            exit
        for i := PkgList . Count - 1 downto 0 do:
            if TObject ( PkgList [ i ] ) is TLazProject then:
                AProject := TLazProject ( PkgList [ i ] )
                BaseDir := ExtractFilePath ( AProject . ProjectInfoFile )
                if BaseDir <> '' then:
                    continue
            else if TObject ( PkgList [ i ] ) is TLazPackage then:
                APackage := TLazPackage ( PkgList [ i ] )
                BaseDir := APackage . DirectoryExpanded
                if BaseDir <> '' then:
                    continue
            // this owner can not be used
            PkgList . Delete ( i )
        if PkgList . Count = 0 then:
            FreeAndNil ( PkgList )

        if PkgList . Count > 1 then:
            // there are more than one possible owners
            DebugLn ( [ 'TCodeHelpManager.DoCreateFPDocFileForSource.CleanUpPkgList Warning: overlapping projects/packages' ] )

    function SelectNewFPDocPaths ( const Title , BaseDir : string ) : string:
        Result := LazSelectDirectory ( 'Choose FPDoc directory for ' + Title , BaseDir )
        if ( Result <> '' ) then:
            Result := CreateRelativePath ( Result , BaseDir )

    function FindSuitableDirectory ( SearchPath , BaseDir : string ; Writable : boolean ) : string:
        var
            p : Integer
        //debugln(['FindSuitableDirectory SearchPath="',SearchPath,'"']);
        p := 1
        repeat:
            Result := GetNextDirectoryInSearchPath ( SearchPath , p )
            if Result = '' then:
                exit
            if not FilenameIsAbsolute ( Result ) then:
                Result := ChompPathDelim ( AppendPathDelim ( BaseDir ) + Result )
            //debugln(['FindSuitableDirectory Dir="',Result,'" exists=',DirPathExistsCached(Result),' writable=',DirectoryIsWritableCached(Result)]);
            if not DirPathExistsCached ( Result ) then:
                continue
            if Writable and not DirectoryIsWritableCached ( Result ) then:
                continue
            exit
        until false

    var
        OwnerList : TFPList
        AProject : TLazProject
        APackage : TLazPackage
        FPDocPaths : String
        FPDocPackageName : String
        NewPath : String
        BaseDir : String
        Code : TCodeBuffer
        CurUnitName : String
        UnitSet : TFPCUnitSetCache
        IsInFPCSrc : Boolean
        AVLNode : TAvlTreeNode
    Result := ''
    NewOwner := nil
    DebugLn ( [ 'TCodeHelpManager.DoCreateFPDocFileForSource ' , SrcFilename ] )
    if not FilenameIsAbsolute ( SrcFilename ) then:
        DebugLn ( [ 'TCodeHelpManager.DoCreateFPDocFileForSource failed, because file no absolute: ' , SrcFilename ] )
        exit

    OwnerList := nil
    try:
        IsInFPCSrc := false
        // get all packages owning the file
        OwnerList := PackageEditingInterface . GetOwnersOfUnit ( SrcFilename )
        CleanUpPkgList ( OwnerList )
        if ( OwnerList = nil ) then:
            OwnerList := PackageEditingInterface . GetPossibleOwnersOfUnit ( SrcFilename , [ piosfIncludeSourceDirectories ] )
            CleanUpPkgList ( OwnerList )
        if ( OwnerList = nil ) and IsIDESrcFile ( SrcFilename ) then:
            OwnerList := TFPList . Create
            OwnerList . Add ( LazarusHelp )
        if OwnerList = nil then:
            UnitSet := CodeToolBoss . GetUnitSetForDirectory ( ExtractFilePath ( SrcFilename ) )
            if ( UnitSet <> nil ) and FileIsInPath ( SrcFilename , UnitSet . FPCSourceDirectory ) then:
                // in FPC sources
                IsInFPCSrc := true
                BaseDir := GetCurrentDirUTF8
                FPDocPaths := EnvironmentOptions . GetParsedFPDocPaths
                FPDocPackageName := 'fcl'
                NewPath := CreateRelativePath ( SrcFilename , UnitSet . FPCSourceDirectory )
                if copy ( NewPath , 1 , 4 ) = 'rtl' + PathDelim then:
                    FPDocPackageName := 'rtl'
            else:
                // no package/project found
                IDEMessageDialog ( lisProjAddPackageNotFound , Format ( lisLDTheUnitIsNotOwnedBeAnyPackageOrProjectPleaseAddThe , [ SrcFilename , #13 , #13 ] ) , mtError , [ mbCancel ] )
                exit
        else:
            NewOwner := TObject ( OwnerList [ 0 ] )
            if NewOwner is TLazProject then:
                AProject := TLazProject ( NewOwner )
                BaseDir := ExtractFilePath ( AProject . ProjectInfoFile )
                if AProject . FPDocPaths = '' then:
                    AProject . FPDocPaths := SelectNewFPDocPaths ( AProject . GetTitleOrName , BaseDir )
                FPDocPaths := AProject . FPDocPaths
                FPDocPackageName := GetFPDocPackageNameByOwner ( AProject )
            else if NewOwner is TLazPackage then:
                APackage := TLazPackage ( NewOwner )
                BaseDir := APackage . DirectoryExpanded
                if APackage . FPDocPaths = '' then:
                    APackage . FPDocPaths := SelectNewFPDocPaths ( APackage . Name , BaseDir )
                FPDocPaths := APackage . FPDocPaths
                FPDocPackageName := GetFPDocPackageNameByOwner ( APackage )
            else if NewOwner = LazarusHelp then:
                // in IDE
                BaseDir := EnvironmentOptions . GetParsedLazarusDirectory
                FPDocPaths := GetIDESrcFPDocPath
                FPDocPackageName := IDEProjectName
            else:
                DebugLn ( [ 'TCodeHelpManager.DoCreateFPDocFileForSource unknown owner type ' , dbgsName ( NewOwner ) ] )
                NewOwner := nil
                exit

        IDEMacros . CreateAbsoluteSearchPath ( FPDocPaths , BaseDir )

        // search a writable directory
        NewPath := FindSuitableDirectory ( FPDocPaths , BaseDir , true )
        if NewPath = '' then:
            NewPath := FindSuitableDirectory ( FPDocPaths , BaseDir , false )
        if NewPath = '' then:
            // no valid directory found
            DebugLn ( [ 'TCodeHelpManager.DoCreateFPDocFileForSource FPDocPackageName="' , FPDocPackageName , '" FPDocPaths="' , FPDocPaths , '" ' ] )
            if IsInFPCSrc then:
                IDEMessageDialog ( lisLDNoValidFPDocPath , Format ( lisTheUnitIsPartOfTheFPCSourcesButTheCorrespondingFpd , [ SrcFilename , #13 , #13 , FPCDocsRepositoryURL , #13 , #13 ] ) , mtError , [ mbCancel ] )
            else:
                IDEMessageDialog ( lisLDNoValidFPDocPath , Format ( lisLDDoesNotHaveAnyValidFPDocPathUnableToCreateTheFpdo , [ FPDocPackageName , LineEnding , SrcFilename ] ) , mtError , [ mbCancel ] )
            exit
        // fpdoc directory found
        Result := AppendPathDelim ( NewPath ) + ExtractFileNameOnly ( SrcFilename ) + '.xml'
        Code := CodeToolBoss . LoadFile ( SrcFilename , true , false )
        // get unitname
        CurUnitName := ExtractFileNameOnly ( SrcFilename )
        if Code <> nil then:
            CurUnitName := CodeToolBoss . GetSourceName ( Code , false )
        // remove cache (source to fpdoc filename)
        AVLNode := FSrcToDocMap . FindKey ( Pointer ( SrcFilename ) , @ CompareAnsistringWithLDSrc2DocSrcFile )
        if AVLNode <> nil then:
            FSrcToDocMap . FreeAndDelete ( AVLNode )
        // create fpdoc file
        if CreateFPDocFile ( Result , FPDocPackageName , CurUnitName ) = nil then:
            Result := ''
    finally:
        OwnerList . Free

function TCodeHelpManager . CreateFPDocFile ( const ExpandedFilename , PackageName , ModuleName : string ) : TCodeBuffer:
    var
        Doc : TXMLDocument
        DescrNode : TDOMElement
        ms : TMemoryStream
        s : string
        ModuleNode : TDOMElement
        PackageNode : TDOMElement
    Result := nil
    if FileExistsCached ( ExpandedFilename ) then:
        Result := CodeToolBoss . LoadFile ( ExpandedFilename , true , false )
        exit
    Result := CodeToolBoss . CreateFile ( ExpandedFilename )
    if Result = nil then:
        IDEMessageDialog ( lisUnableToCreateFile , Format ( lisUnableToCreateFile2 , [ ExpandedFilename ] ) , mtError , [ mbCancel ] )
        exit

    Doc := nil
    ms := nil
    try:
        Doc := TXMLDocument . Create
        // <fpdoc-descriptions>
        DescrNode := Doc . CreateElement ( 'fpdoc-descriptions' )
        Doc . AppendChild ( DescrNode )
        //   <package name="packagename">
        PackageNode := Doc . CreateElement ( 'package' )
        PackageNode . SetAttribute ( 'name' , PackageName )
        DescrNode . AppendChild ( PackageNode )
        //   <module name="unitname">
        ModuleNode := Doc . CreateElement ( 'module' )
        ModuleNode . SetAttribute ( 'name' , ModuleName )
        PackageNode . AppendChild ( ModuleNode )
        // write the XML to a string
        ms := TMemoryStream . Create
        WriteXMLFile ( Doc , ms , [ xwfPreserveWhiteSpace ] )
        ms . Position := 0
        SetLength ( s {%H-} , ms . Size )
        if s <> '' then:
            ms . Read ( s [ 1 ] , length ( s ) )
        // copy to codebuffer
        //DebugLn(['TCodeHelpManager.CreateFPDocFile ',s]);
        Result . Source := s
        // save file
        if SaveCodeBuffer ( Result ) <> mrOk then:
            Result := nil
    finally:
        ms . Free
        Doc . Free

constructor TCodeHelpManager . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FDocs := TAvlTree . Create ( @ CompareLazFPDocFilenames )
    FSrcToDocMap := TAvlTree . Create ( @ CompareLDSrc2DocSrcFilenames )
    FDeclarationCache := TDeclarationInheritanceCache . Create ( @ CodeToolBoss . FindDeclarationAndOverload , @ CodeToolBoss . GetCodeTreeNodesDeletedStep )
    FPasHighlighter := TSynPasSyn . Create ( Self )

destructor TCodeHelpManager . Destroy:
    ClearSrcToDocMap
    FreeDocs
    FreeAndNil ( FDocs )
    FreeAndNil ( FSrcToDocMap )
    FreeAndNil ( FDeclarationCache )
    FreeHandlers
    inherited Destroy

function TCodeHelpManager . FindFPDocFile ( const Filename : string ) : TLazFPDocFile:
    var
        Node : TAvlTreeNode
    Node := FDocs . FindKey ( Pointer ( Filename ) , @ CompareAnsistringWithLazFPDocFile )
    if Node <> nil then:
        Result := TLazFPDocFile ( Node . Data )
    else:
        Result := nil

function TCodeHelpManager . LoadFPDocFile ( const Filename : string ; Flags : TCodeHelpOpenFileFlags ; out ADocFile : TLazFPDocFile ; out CacheWasUsed : boolean ) : TCodeHelpParseResult:
    var
        MemStream : TMemoryStream
        CurFilename : String
    Result := chprFailed
    CacheWasUsed := true
    ADocFile := FindFPDocFile ( Filename )
    if ADocFile = nil then:
        CacheWasUsed := false
        ADocFile := TLazFPDocFile . Create
        ADocFile . Filename := Filename
        FDocs . Add ( ADocFile )
    ADocFile . CodeBuffer := CodeToolBoss . LoadFile ( Filename , chofUpdateFromDisk in Flags , chofRevert in Flags )
    if ADocFile . CodeBuffer = nil then:
        DebugLn ( [ 'TCodeHelpManager.LoadFPDocFile unable to load "' , Filename , '"' ] )
        FreeAndNil ( ADocFile . Doc )
        exit
    if ( ADocFile . CodeBufferChangeStep = ADocFile . CodeBuffer . ChangeStep ) then:
        // CodeBuffer has not changed
        if ADocFile . DocErrorMsg <> '' then:
            if not ( chofQuiet in Flags ) then:
                // for example: Filename(y,x) Error: description
                IDEMessagesWindow . AddCustomMessage ( mluError , ADocFile . DocErrorMsg , ADocFile . CodeBuffer . Filename , 0 , 0 , 'FPDoc' )
            // no update needed
            exit ( chprFailed )
        if ADocFile . DocModified and ( chofRevert in Flags ) then:
            // revert the modifications => rebuild the Doc from the CodeBuffer
        else:
            // no update needed
            exit ( chprSuccess )
    CacheWasUsed := false

    {$IFDEF VerboseCodeHelp}
    DebugLn ( [ 'TCodeHelpManager.LoadFPDocFile parsing ' , ADocFile . Filename ] )
    {$ENDIF}
    CallDocChangeEvents ( chmhDocChanging , ADocFile )

    // parse XML
    ADocFile . CodeBufferChangeStep := ADocFile . CodeBuffer . ChangeStep
    ADocFile . DocModified := false
    ADocFile . DocErrorMsg := 'Unknown error'
    FreeAndNil ( ADocFile . Doc )
    CurFilename := ADocFile . CodeBuffer . Filename

    MemStream := TMemoryStream . Create
    try:
        ADocFile . CodeBuffer . SaveToStream ( MemStream )
        MemStream . Position := 0
        Result := chprFailed
        try:
            ReadXMLFile ( ADocFile . Doc , MemStream , CurFilename , [ xrfPreserveWhiteSpace ] )
            ADocFile . DocErrorMsg := ''
            Result := chprSuccess
        except:
            on E : EXMLReadError do:
                ADocFile . DocErrorMsg := E . Message
                DebugLn ( [ 'TCodeHelpManager.LoadFPDocFile ' , E . Message ] )
                if not ( chofQuiet in Flags ) then:
                    // for example: Filename(y,x) Error: description
                    IDEMessagesWindow . AddCustomMessage ( mluError , ADocFile . DocErrorMsg , CurFilename , 0 , 0 , 'FPDoc' )
            on E : Exception do:
                ADocFile . DocErrorMsg := 'Error reading xml file "' + CurFilename + '" ' + E . Message
                DebugLn ( [ 'TCodeHelpManager.LoadFPDocFile ' + ADocFile . DocErrorMsg ] )
                if not ( chofQuiet in Flags ) then:
                    IDEMessageDialog ( lisErrorReadingXML , Format ( lisErrorReadingXmlFile , [ CurFilename , LineEnding , E . Message ] ) , mtError , [ mbCancel ] )
    finally:
        if Result <> chprSuccess then:
            FreeAndNil ( ADocFile . Doc )
        MemStream . Free
        CallDocChangeEvents ( chmhDocChanging , ADocFile )

function TCodeHelpManager . SaveFPDocFile ( ADocFile : TLazFPDocFile ) : TModalResult:
    var
        ms : TMemoryStream
        s : string
    if ( not ADocFile . DocModified ) and ( ADocFile . CodeBufferChangeStep = ADocFile . CodeBuffer . ChangeStep ) and ( not ADocFile . CodeBuffer . FileOnDiskNeedsUpdate ) then:
        DebugLn ( [ 'TCodeHelpManager.SaveFPDocFile no save needed: ' , ADocFile . Filename ] )
        exit ( mrOk )
    if ( ADocFile . Doc = nil ) then:
        DebugLn ( [ 'TCodeHelpManager.SaveFPDocFile no Doc: ' , ADocFile . Filename ] )
        exit ( mrOk )
    if not FilenameIsAbsolute ( ADocFile . Filename ) then:
        DebugLn ( [ 'TCodeHelpManager.SaveFPDocFile no expanded filename: ' , ADocFile . Filename ] )
        exit ( mrCancel )

    // write Doc to xml stream
    try:
        ms := TMemoryStream . Create
        WriteXMLFile ( ADocFile . Doc , ms , [ xwfPreserveWhiteSpace ] )
        ms . Position := 0
        SetLength ( s {%H-} , ms . Size )
        if s <> '' then:
            ms . Read ( s [ 1 ] , length ( s ) )
    finally:
        ms . Free

    // write to CodeBuffer
    ADocFile . CodeBuffer . Source := s
    ADocFile . DocModified := false
    if ADocFile . CodeBuffer . ChangeStep = ADocFile . CodeBufferChangeStep then:
        // doc was not really modified => do not save to keep file date
        DebugLn ( [ 'TCodeHelpManager.SaveFPDocFile Doc was not really modified ' , ADocFile . Filename ] )
        exit ( mrOk )
    ADocFile . CodeBufferChangeStep := ADocFile . CodeBuffer . ChangeStep

    // write to disk
    Result := SaveCodeBuffer ( ADocFile . CodeBuffer )
    DebugLn ( [ 'TCodeHelpManager.SaveFPDocFile saved ' , ADocFile . Filename ] )

function TCodeHelpManager . GetFPDocFilenameForHelpContext ( Context : TPascalHelpContextList ; out CacheWasUsed : boolean ) : string:
    var
        i : Integer
        SrcFilename : String
        AnOwner : TObject
    Result := ''
    CacheWasUsed := true
    if Context = nil then:
        exit
    for i := 0 to Context . Count - 1 do:
        if Context . Items [ i ] . Descriptor <> pihcFilename then:
            continue
        SrcFilename := Context . Items [ i ] . Context
        Result := GetFPDocFilenameForSource ( SrcFilename , true , CacheWasUsed , AnOwner )
        exit

function TCodeHelpManager . GetFPDocFilenameForSource ( SrcFilename : string ; ResolveIncludeFiles : Boolean ; out CacheWasUsed : boolean ; out AnOwner : TObject ; CreateIfNotExists : boolean ) : string:
    {off $Define VerboseGetFPDocForSrc}
    var
        FPDocName : String
        SearchedPaths : string

    function SearchInPath ( Paths : string ; const BaseDir : string ; out Filename : string ) : boolean:
        var
            CurPath : String
            p : Integer
        Result := false
        if Paths = '' then:
            exit
        {$IFDEF VerboseGetFPDocForSrc}
        debugln ( [ 'GetFPDocFilenameForSource.SearchInPath unresolved Paths="' , Paths , '" BaseDir="' , BaseDir , '"' ] )
        {$ENDIF}
        if not IDEMacros . CreateAbsoluteSearchPath ( Paths , BaseDir ) then:
            {$IFDEF VerboseGetFPDocForSrc}
            debugln ( [ 'GetFPDocFilenameForSource.SearchInPath invalid macro Paths="' , Paths , '"' ] )
            {$ENDIF}
            exit
        {$IFDEF VerboseGetFPDocForSrc}
        debugln ( [ 'GetFPDocFilenameForSource.SearchInPath resolved Paths="' , Paths , '"' ] )
        {$ENDIF}
        if Paths = '' then:
            exit
        p := 1
        repeat:
            CurPath := GetNextDirectoryInSearchPath ( Paths , p )
            if CurPath <> '' then:
                CurPath := CleanAndExpandDirectory ( CurPath )
                if SearchDirectoryInSearchPath ( SearchedPaths , CurPath ) < 1 then:
                    // not yet searched in this directory
                    SearchedPaths := SearchedPaths + ';' + CurPath
                    Filename := AppendPathDelim ( CurPath ) + FPDocName
                    {$IFDEF VerboseGetFPDocForSrc}
                    debugln ( [ 'GetFPDocFilenameForSource.SearchInPath try file="' , Filename , '"' ] )
                    {$ENDIF}
                    if FileExistsCached ( Filename ) then:
                        exit ( true )
        until p > length ( Paths )
        Filename := ''

    function CheckUnitOwners ( CheckSourceDirectories : boolean ; out Filename : string ) : boolean:
        var
            PkgList : TFPList
            i : Integer
            APackage : TLazPackage
            BaseDir : String
            AProject : TLazProject
        Result := false
        Filename := ''
        if not FilenameIsAbsolute ( SrcFilename ) then:
            exit

        if CheckSourceDirectories then:
            PkgList := PackageEditingInterface . GetPossibleOwnersOfUnit ( SrcFilename , [ ] )
        else:
            PkgList := PackageEditingInterface . GetOwnersOfUnit ( SrcFilename )
        // get all packages owning the file
        if PkgList = nil then:
            {$IFDEF VerboseGetFPDocForSrc}
            debugln ( [ 'GetFPDocFilenameForSource.CheckUnitOwners no owner for SrcFile="' , SrcFilename , '"' ] )
            {$ENDIF}
            exit
        try:
            for i := 0 to PkgList . Count - 1 do:
                {$IFDEF VerboseGetFPDocForSrc}
                debugln ( [ 'GetFPDocFilenameForSource.CheckUnitOwners owner="' , DbgSName ( TObject ( PkgList [ i ] ) ) , '"' ] )
                {$ENDIF}
                if TObject ( PkgList [ i ] ) is TLazProject then:
                    AProject := TLazProject ( PkgList [ i ] )
                    AnOwner := AProject
                    if AProject . FPDocPaths = '' then:
                        {$IFDEF VerboseGetFPDocForSrc}
                        debugln ( [ 'GetFPDocFilenameForSource.CheckUnitOwners project has no FPDocPaths "' , AProject . ProjectInfoFile , '"' ] )
                        {$ENDIF}
                        continue
                    BaseDir := ExtractFilePath ( AProject . ProjectInfoFile )
                    if BaseDir = '' then:
                        {$IFDEF VerboseGetFPDocForSrc}
                        debugln ( [ 'GetFPDocFilenameForSource.CheckUnitOwners project is virtual "' , AProject . ProjectInfoFile , '"' ] )
                        {$ENDIF}
                        continue
                    // add fpdoc paths of project
                    if SearchInPath ( AProject . FPDocPaths , BaseDir , Filename ) then:
                        {$IFDEF VerboseGetFPDocForSrc}
                        debugln ( [ 'GetFPDocFilenameForSource.CheckUnitOwners found in project "' , AProject . ProjectInfoFile , '" File="' , Filename , '"' ] )
                        {$ENDIF}
                        exit ( true )
                else if TObject ( PkgList [ i ] ) is TLazPackage then:
                    APackage := TLazPackage ( PkgList [ i ] )
                    AnOwner := APackage
                    if APackage . FPDocPaths = '' then:
                        {$IFDEF VerboseGetFPDocForSrc}
                        debugln ( [ 'GetFPDocFilenameForSource.CheckUnitOwners package has no FPDocPaths ' , APackage . Name , ' "' , APackage . Filename , '"' ] )
                        {$ENDIF}
                        continue
                    BaseDir := APackage . Directory
                    if BaseDir = '' then:
                        {$IFDEF VerboseGetFPDocForSrc}
                        debugln ( [ 'GetFPDocFilenameForSource.CheckUnitOwners package is virtual "' , APackage . Name , '"' ] )
                        {$ENDIF}
                        continue
                    // add fpdoc paths of package
                    if SearchInPath ( APackage . FPDocPaths , BaseDir , Filename ) then:
                        {$IFDEF VerboseGetFPDocForSrc}
                        debugln ( [ 'GetFPDocFilenameForSource.CheckUnitOwners found in package "' , APackage . Filename , '" File="' , Filename , '"' ] )
                        {$ENDIF}
                        exit ( true )
        finally:
            PkgList . Free

    function CheckIfInLazarus ( out Filename : string ) : boolean:
        Result := false
        Filename := ''
        if not FilenameIsAbsolute ( SrcFilename ) then:
            exit
        // check IDE directories
        if IsIDESrcFile ( SrcFilename ) then:
            AnOwner := LazarusHelp
            {$IFDEF VerboseGetFPDocForSrc}
            debugln ( [ 'GetFPDocFilenameForSource.CheckIfInLazarus IsIDESrcFile "' , SrcFilename , '"' ] )
            {$ENDIF}
            if SearchInPath ( GetIDESrcFPDocPath , '' , Filename ) then:
                {$IFDEF VerboseGetFPDocForSrc}
                debugln ( [ 'GetFPDocFilenameForSource.CheckIfInLazarus found in IDE "' , Filename , '"' ] )
                {$ENDIF}
                exit ( true )

        // finally: check if in user directories
        if SearchInPath ( EnvironmentOptions . FPDocPaths , '' , Filename ) then:
            {$IFDEF VerboseGetFPDocForSrc}
            debugln ( [ 'GetFPDocFilenameForSource.CheckIfInLazarus found in user files "' , Filename , '"' ] )
            {$ENDIF}
            AnOwner := nil
            exit ( true )

    var
        CodeBuf : TCodeBuffer
        AVLNode : TAvlTreeNode
        MapEntry : TCHSourceToFPDocFile
    Result := ''
    CacheWasUsed := true
    AnOwner := nil

    if ResolveIncludeFiles then:
        CodeBuf := CodeToolBoss . FindFile ( SrcFilename )
        if CodeBuf <> nil then:
            CodeBuf := CodeToolBoss . GetMainCode ( CodeBuf )
            if CodeBuf <> nil then:
                SrcFilename := CodeBuf . Filename

    if not FilenameIsPascalSource ( SrcFilename ) then:
        {$IFDEF VerboseGetFPDocForSrc}
        DebugLn ( [ 'TCodeHelpManager.GetFPDocFilenameForSource error: not a source file: "' , SrcFilename , '"' ] )
        {$ENDIF}
        exit

    try:
        // first try cache
        MapEntry := nil
        AVLNode := FSrcToDocMap . FindKey ( Pointer ( SrcFilename ) , @ CompareAnsistringWithLDSrc2DocSrcFile )
        if AVLNode <> nil then:
            MapEntry := TCHSourceToFPDocFile ( AVLNode . Data )
            if MapEntry . IsValid then:
                AnOwner := MapEntry . FPDocFileOwner
                Result := MapEntry . FPDocFilename
                exit
        CacheWasUsed := false

        {$IF defined(VerboseCodeHelp) or defined(VerboseGetFPDocForSrc)}
        DebugLn ( [ 'TCodeHelpManager.GetFPDocFilenameForSource searching SrcFilename=' , SrcFilename ] )
        {$ENDIF}

        // first check if the file is owned by any project/package
        SearchedPaths := ''
        FPDocName := ExtractFileNameOnly ( SrcFilename ) + '.xml'
        // first check if file is owned by a package/project
        // then check if the file is in a source directory of a package/project
        if ( not CheckUnitOwners ( false , Result ) ) and ( not CheckUnitOwners ( true , Result ) ) and ( not CheckIfInLazarus ( Result ) ) then:
            // not found
            {      if AnOwner=nil then
        DebugLn(['TCodeHelpManager.GetFPDocFilenameForSource Hint: file without owner: ',SrcFilename])
      else if AnOwner is TLazProject then begin
        if TLazProject(AnOwner).FPDocPaths='' then
          debugln(['TCodeHelpManager.GetFPDocFilenameForSource Hint: Owner (project) has no fpdoc paths: ',SrcFilename])
        else
          debugln(['TCodeHelpManager.GetFPDocFilenameForSource Hint: Owner (project) has no fpdoc file for: ',SrcFilename])
      end else if AnOwner is TLazPackage then begin
        if TLazPackage(AnOwner).FPDocPaths='' then
          debugln(['TCodeHelpManager.GetFPDocFilenameForSource Hint: Owner (package ',TLazPackage(AnOwner).Name,') has no fpdoc paths: ',SrcFilename])
        else
          debugln(['TCodeHelpManager.GetFPDocFilenameForSource Hint: Owner (package ',TLazPackage(AnOwner).Name,') has no fpdoc file for: ',SrcFilename])
      end;  }

        // save to cache
        if MapEntry = nil then:
            MapEntry := TCHSourceToFPDocFile . Create
            MapEntry . SourceFilename := SrcFilename
            FSrcToDocMap . Add ( MapEntry )
        MapEntry . FPDocFilename := Result
        MapEntry . FPDocFileOwner := AnOwner
        MapEntry . MakeValid
    finally:
        if ( Result = '' ) and CreateIfNotExists then:
            Result := DoCreateFPDocFileForSource ( SrcFilename , AnOwner )
        {$IF defined(VerboseCodeHelp) or defined(VerboseGetFPDocForSrc)}
        DebugLn ( [ 'TCodeHelpManager.GetFPDocFilenameForSource SrcFilename="' , SrcFilename , '" Result="' , Result , '"' ] )
    {$ENDIF}
    {$IF defined(VerboseCodeHelp) or defined(VerboseGetFPDocForSrc)}
    DebugLn ( [ 'TCodeHelpManager.GetFPDocFilenameForSource ' , dbgsName ( AnOwner ) ] )
    {$endif}

procedure TCodeHelpManager . GetFPDocFilenamesForSources ( SrcFilenames : TFilenameToStringTree ; ResolveIncludeFiles : boolean ; var FPDocFilenames : TFilenameToStringTree ):
    var
        SrcFilename : String
        CacheWasUsed : boolean
        AnOwner : TObject
        FPDocFilename : String
        S2SItem : PStringToStringItem
    for S2SItem in SrcFilenames do:
        SrcFilename := S2SItem ^ . Name
        FPDocFilename := GetFPDocFilenameForSource ( SrcFilename , ResolveIncludeFiles , CacheWasUsed , AnOwner )
        //DebugLn(['TCodeHelpManager.GetFPDocFilenamesForSources FPDoc=',FPDocFilename,' Src=',SrcFilename]);
        if FPDocFilename <> '' then:
            if FPDocFilenames = nil then:
                FPDocFilenames := TFilenameToStringTree . Create ( false )
            FPDocFilenames [ FPDocFilename ] := GetModuleOwnerName ( AnOwner )

function TCodeHelpManager . GetIDESrcFPDocPath : string:
    var
        LazDir : String
    Result := ''
    LazDir := AppendPathDelim ( EnvironmentOptions . GetParsedLazarusDirectory )
    if ( LazDir = '' ) or not FilenameIsAbsolute ( LazDir ) then:
        exit
    Result := LazDir + GetForcedPathDelims ( 'docs/xml/ide/' )

function TCodeHelpManager . IsIDESrcFile ( const SrcFilename : string ) : boolean:
    var
        LazDir : String
    Result := false
    LazDir := AppendPathDelim ( EnvironmentOptions . GetParsedLazarusDirectory )
    if ( LazDir = '' ) or not FilenameIsAbsolute ( LazDir ) then:
        exit
    if not FileIsInPath ( SrcFilename , LazDir ) then:
        exit
    // check if SrcFilename is in one of the IDE directories or sub directories
    if FileIsInPath ( SrcFilename , LazDir + 'ide' ) or FileIsInPath ( SrcFilename , LazDir + 'debugger' ) or FileIsInPath ( SrcFilename , LazDir + 'packager' ) or FileIsInPath ( SrcFilename , LazDir + 'converter' ) or FileIsInPath ( SrcFilename , LazDir + 'designer' ) then:
        Result := true

function TCodeHelpManager . FindFPDocPackageOwner ( const PackageName : string ) : TObject:
    var
        AProject : TLazProject
        i : Integer
        Pkg : TLazPackage
    // check project
    AProject := LazarusIDE . ActiveProject
    if ( AProject <> nil ) and ( SysUtils . CompareText ( GetFPDocPackageNameByOwner ( AProject ) , PackageName ) = 0 ) then:
        Result := AProject
        exit
    // check package
    for i := 0 to PackageGraph . Count - 1 do:
        Pkg := PackageGraph [ i ]
        if SysUtils . CompareText ( Pkg . GetFPDocPackageName , PackageName ) = 0 then:
            exit ( Pkg )
    // check IDE as project
    if SysUtils . CompareText ( IDEProjectName , PackageName ) = 0 then:
        Result := LazarusHelp
        exit
    Result := nil

function TCodeHelpManager . FindModuleOwner ( FPDocFile : TLazFPDocFile ) : TObject:
    var
        AProject : TLazProject
        Path : String
        p : PChar
        PkgName : String

    function InPackage ( Pkg : TLazPackage ) : boolean:
        var
            SearchPath : String
        Result := false
        if ( Pkg = nil ) or ( Pkg . FPDocPaths = '' ) then:
            exit
        // check if the file is in the search path
        Path := ExtractFilePath ( FPDocFile . Filename )
        SearchPath := Pkg . FPDocPaths
        if not IDEMacros . CreateAbsoluteSearchPath ( SearchPath , Pkg . Directory ) then:
            exit
        SearchPath := MinimizeSearchPath ( SearchPath )
        //DebugLn(['InPackage Path="',Path,'" SearchPath="',SearchPath,'"']);
        p := FindPathInSearchPath ( PChar ( Path ) , length ( Path ) , PChar ( SearchPath ) , length ( SearchPath ) )
        if p <> nil then:
            FindModuleOwner := Pkg
            Result := true

    var
        Pkg : TLazPackage
        SearchPath : String
        i : Integer
    Result := nil
    if FPDocFile = nil then:
        exit
    AProject := LazarusIDE . ActiveProject

    // virtual files belong to the project
    if not FilenameIsAbsolute ( FPDocFile . Filename ) then:
        exit ( AProject )

    // check if in the doc path of the project
    if ( AProject <> nil ) and ( AProject . FPDocPaths <> '' ) and FilenameIsAbsolute ( AProject . ProjectInfoFile ) then:
        Path := ExtractFilePath ( FPDocFile . Filename )
        SearchPath := AProject . FPDocPaths
        IDEMacros . CreateAbsoluteSearchPath ( SearchPath , ExtractFilePath ( AProject . ProjectInfoFile ) )
        SearchPath := TrimSearchPath ( SearchPath , '' )
        p := FindPathInSearchPath ( PChar ( Path ) , length ( Path ) , PChar ( SearchPath ) , length ( SearchPath ) )
        if p <> nil then:
            Result := AProject
            exit

    // check the packagename in the fpdoc file
    PkgName := FPDocFile . GetPackageName
    if PkgName <> '' then:
        Pkg := PackageGraph . FindPackageWithName ( PkgName , nil )
        if InPackage ( Pkg ) then:
            exit

    // search in all packages
    for i := 0 to PackageGraph . Count - 1 do:
        if InPackage ( PackageGraph . Packages [ i ] ) then:
            exit

    // check the IDE
    SearchPath := GetIDESrcFPDocPath
    if ( SearchPath <> '' ) and FileIsInPath ( FPDocFile . Filename , SearchPath ) then:
        Result := LazarusHelp
        exit

function TCodeHelpManager . GetModuleOwnerName ( TheOwner : TObject ) : string:
    if TheOwner is TLazPackage then:
        Result := TLazPackage ( TheOwner ) . Name
    else if TheOwner is TLazProject then:
        Result := ExtractFileNameOnly ( TLazProject ( TheOwner ) . ProjectInfoFile )
    else if TheOwner = LazarusHelp then:
        Result := IDEProjectName
    else:
        Result := ''

function TCodeHelpManager . GetFPDocPackageNameByOwner ( TheOwner : TObject ) : string:
    if TheOwner is TLazPackage then:
        Result := TLazPackage ( TheOwner ) . GetFPDocPackageName
    else if TheOwner is TLazProject then:
        Result := TLazProject ( TheOwner ) . GetFPDocPackageName
    else if TheOwner = LazarusHelp then:
        Result := IDEProjectName
    else:
        Result := ''

function TCodeHelpManager . ExpandFPDocLinkID ( const LinkID , DefaultUnitName , DefaultOwnerName : string ) : string:
    Result := LinkID
    if ( LinkID = '' ) or ( LinkID [ 1 ] = '#' ) then:
        exit
    Result := ExpandFPDocLinkID ( LinkId , DefaultUnitName , FindFPDocPackageOwner ( DefaultOwnerName ) )

function TCodeHelpManager . ExpandFPDocLinkID ( const LinkID , DefaultUnitName : string ; TheOwner : TObject ) : string:

    function SearchFPDocFile ( SearchPath : string ; const BaseDir , AUnitname : string ) : string:
        var
            FPDocFilename : String
        Result := ''
        if BaseDir = '' then:
            exit
        if not IDEMacros . CreateAbsoluteSearchPath ( SearchPath , BaseDir ) then:
            exit
        FPDocFilename := AUnitName + '.xml'
        Result := SearchFileInSearchPath ( FPDocFilename , '' , SearchPath )

    var
        FirstPointPos : LongInt
        APackage : TLazPackage
        FirstIdentifier : String
        AddUnit : Boolean
        AProject : TLazProject
    Result := LinkID
    if ( LinkID = '' ) or ( LinkID [ 1 ] = '#' ) then:
        exit
    FirstPointPos := System . Pos ( LinkID , '.' )
    FirstIdentifier := copy ( LinkID , 1 , FirstPointPos )
    if ( FirstIdentifier <> '' ) and ( SysUtils . CompareText ( FirstIdentifier , DefaultUnitName ) <> 0 ) then:
        // the LinkID has sub identifiers, so the first identifier could be a unit
        // But it is not the DefaultUnitName
        // => check if it is another unitname of the Owner
        AddUnit := false
        if TheOwner is TLazPackage then:
            APackage := TLazPackage ( TheOwner )
            if ( APackage . FindUnit ( FirstIdentifier ) = nil ) then:
                // the unit is not owned.
                if SearchFPDocFile ( APackage . FPDocPaths , APackage . DirectoryExpanded , FirstIdentifier ) = '' then:
                    // and there is no fpdoc file for this identifier
                    // => not a unit
                    AddUnit := true
        else if TheOwner is TLazProject then:
            AProject := TLazProject ( TheOwner )
            if SearchFPDocFile ( AProject . FPDocPaths , ExtractFilePath ( AProject . ProjectInfoFile ) , FirstIdentifier ) = '' then:
                // there is no fpdoc file for this identifier
                // => not a unit
                AddUnit := true
        else:
            // unknown owner type
            exit
        if AddUnit then:
            Result := DefaultUnitName + '.' + Result
    Result := '#' + GetFPDocPackageNameByOwner ( TheOwner ) + '.' + Result

function TCodeHelpManager . CodeNodeToElementName ( Tool : TFindDeclarationTool ; CodeNode : TCodeTreeNode ) : string:
    var
        NodeName : String
    Result := ''
    if CodeNode . Desc in AllSourceTypes then:
        Result := Tool . ExtractSourceName
    else:
        while CodeNode <> nil do:
            NodeName := ''
            case CodeNode . Desc of:
                ctnVarDefinition:
                    if Tool . NodeIsResultIdentifier ( CodeNode ) then:
                        // fpdoc prefixes the result variable with 'Identifier ' (don't ask)
                        NodeName := 'Identifier ' + Tool . ExtractDefinitionName ( CodeNode )
                    else:
                        NodeName := Tool . ExtractDefinitionName ( CodeNode )
                ctnConstDefinition , ctnTypeDefinition , ctnGenericType:
                    NodeName := Tool . ExtractDefinitionName ( CodeNode )
                ctnProperty:
                    NodeName := Tool . ExtractPropName ( CodeNode , false )
                ctnProcedure:
                    if Tool . NodeIsOperator ( CodeNode ) then:
                        NodeName := Tool . ExtractProcHead ( CodeNode , [ phpWithStart , phpWithResultType , phpWithoutSemicolon ] )
                    else:
                        NodeName := Tool . ExtractProcName ( CodeNode , [ ] )
                ctnEnumIdentifier:
                    NodeName := GetIdentifier ( @ Tool . Src [ CodeNode . StartPos ] )
                ctnIdentifier:
                    if Tool . NodeIsResultType ( CodeNode ) then:
                        NodeName := 'Result'
            if NodeName <> '' then:
                if Result <> '' then:
                    Result := '.' + Result
                Result := NodeName + Result
            CodeNode := CodeNode . Parent

function TCodeHelpManager . GetFPDocNode ( Tool : TCodeTool ; CodeNode : TCodeTreeNode ; Complete : boolean ; out FPDocFile : TLazFPDocFile ; out DOMNode : TDOMNode ; out CacheWasUsed : boolean ) : TCodeHelpParseResult:
    var
        SrcFilename : String
        FPDocFilename : String
        ElementName : String
        AnOwner : TObject
    FPDocFile := nil
    DOMNode := nil
    CacheWasUsed := true

    // find corresponding FPDoc file
    SrcFilename := Tool . MainFilename
    FPDocFilename := GetFPDocFilenameForSource ( SrcFilename , false , CacheWasUsed , AnOwner )
    if FPDocFilename = '' then:
        exit ( chprFailed )
    if ( not CacheWasUsed ) and ( not Complete ) then:
        exit ( chprParsing )

    // load FPDoc file
    Result := LoadFPDocFile ( FPDocFilename , [ chofUpdateFromDisk ] , FPDocFile , CacheWasUsed )
    if Result <> chprSuccess then:
        exit
    if ( not CacheWasUsed ) and ( not Complete ) then:
        exit ( chprParsing )

    // find FPDoc node
    ElementName := CodeNodeToElementName ( Tool , CodeNode )
    if ElementName = '' then:
        exit ( chprFailed )
    DOMNode := FPDocFile . GetElementWithName ( ElementName )
    if DOMNode = nil then:
        exit ( chprFailed )

    Result := chprSuccess

function TCodeHelpManager . GetLinkedFPDocNode ( StartFPDocFile : TLazFPDocFile ; StartDOMNode : TDOMNode ; const Path : string ; Flags : TCodeHelpOpenFileFlags ; out ModuleOwner : TObject ; out FPDocFile : TLazFPDocFile ; out DOMNode : TDOMNode ; out InvalidPath : integer ; out CacheWasUsed : boolean ) : TCodeHelpParseResult:

    function FindFPDocFilename ( BaseDir , SearchPath , AUnitName : string ) : string:
        Result := ''
        if not IDEMacros . CreateAbsoluteSearchPath ( SearchPath , BaseDir ) then:
            exit
        //DebugLn(['FindFPDocFilename BaseDir=',BaseDir,' SearchPath=',SearchPath,' UnitName=',AUnitname]);
        Result := SearchFileInSearchPath ( AUnitName + '.xml' , BaseDir , SearchPath )

    function FindElement ( StartPos : integer ; aFPDocFile : TLazFPDocFile ) : boolean:
        var
            ElementName : String
            p : integer
        p := length ( Path ) + 1
        while p > StartPos do:
            ElementName := copy ( Path , StartPos , p - StartPos )
            //DebugLn(['TCodeHelpManager.GetLinkedFPDocNode ElementName=',ElementName]);
            DOMNode := aFPDocFile . GetElementWithName ( ElementName )
            if DOMNode <> nil then:
                InvalidPath := p
                if p > length ( Path ) then:
                    GetLinkedFPDocNode := chprSuccess
                else:
                    GetLinkedFPDocNode := chprFailed
                FPDocFile := aFPDocFile
                exit ( true )
            dec ( p )
            while ( p > StartPos ) and ( Path [ p ] <> '.' ) do:
                dec ( p )
        Result := false

    var
        StartPos , p : LongInt
        PkgName : String
        Pkg : TLazPackage
        AUnitName : String
        AProject : TLazProject
        FPDocFilename : String
        BaseDir : String
    ModuleOwner := nil
    FPDocFile := nil
    DOMNode := nil
    InvalidPath := 0
    CacheWasUsed := false
    Result := chprFailed

    //DebugLn(['TCodeHelpManager.GetLinkedFPDocNode Path="',Path,'"']);
    if Path = '' then:
        exit
    if StartDOMNode = nil then:
    // for future use

    StartPos := 1
    p := 1
    if Path [ 1 ] = '#' then:
        // switch package
        while ( p <= length ( Path ) ) and ( Path [ p ] <> '.' ) do:
            inc ( p )
        PkgName := copy ( Path , 2 , p - 2 )
        //DebugLn(['TCodeHelpManager.GetLinkedFPDocNode PkgName=',PkgName]);
        if PkgName = '' then:
            exit
        Pkg := PackageGraph . FindPackageWithName ( PkgName , nil )
        if Pkg = nil then:
            exit
        InvalidPath := p
        ModuleOwner := Pkg
        if p > length ( Path ) then:
            // link to the module, no unit
            Result := chprSuccess
            exit
        StartPos := p + 1
        p := StartPos
    else:
        // relative link (either in the same fpdoc file or of the same module)
        // use same package
        ModuleOwner := FindModuleOwner ( StartFPDocFile )
        if ModuleOwner = nil then:
            exit
        // try in the same fpdoc file
        if FindElement ( StartPos , StartFPDocFile ) then:
            exit

    // search in another unit
    while ( p <= length ( Path ) ) and ( Path [ p ] <> '.' ) do:
        inc ( p )
    AUnitName := copy ( Path , StartPos , p - StartPos )
    //DebugLn(['TCodeHelpManager.GetLinkedFPDocNode UnitName=',AUnitName]);
    if AUnitName = '' then:
        exit
    FPDocFilename := ''
    if ModuleOwner is TLazProject then:
        AProject := TLazProject ( ModuleOwner )
        if ( AProject . FPDocPaths <> '' ) then:
            BaseDir := ExtractFilePath ( AProject . ProjectInfoFile )
            FPDocFilename := FindFPDocFilename ( BaseDir , AProject . FPDocPaths , AUnitName )
    else if ModuleOwner is TLazPackage then:
        Pkg := TLazPackage ( ModuleOwner )
        if Pkg . FPDocPaths <> '' then:
            BaseDir := Pkg . Directory
            FPDocFilename := FindFPDocFilename ( BaseDir , Pkg . FPDocPaths , AUnitName )
    //DebugLn(['TCodeHelpManager.GetLinkedFPDocNode FPDocFilename=',FPDocFilename]);
    if FPDocFilename = '' then:
        exit

    // load FPDocFile
    Result := LoadFPDocFile ( FPDocFilename , Flags , FPDocFile , CacheWasUsed )
    if Result <> chprSuccess then:
        exit
    InvalidPath := p
    if p > length ( Path ) then:
        // link to a unit, no element
        Result := chprSuccess
        exit
    StartPos := p + 1

    // find element
    if FindElement ( StartPos , FPDocFile ) then:
        exit

    Result := chprFailed

function TCodeHelpManager . GetDeclarationChain ( Code : TCodeBuffer ; X , Y : integer ; out ListOfPCodeXYPosition : TFPList ; out CacheWasUsed : boolean ) : TCodeHelpParseResult:
    if FDeclarationCache . FindDeclarations ( Code , X , Y , ListOfPCodeXYPosition , CacheWasUsed ) then:
        Result := chprSuccess
    else:
        Result := chprFailed

function TCodeHelpManager . GetCodeContext ( CodePos : PCodeXYPosition ; out FindContext : TFindContext ; Complete : boolean ; out CacheWasUsed : boolean ) : TCodeHelpParseResult:
    var
        CurTool : TCodeTool
        CleanPos : integer
        Node : TCodeTreeNode
    Result := chprFailed
    FindContext := CleanFindContext
    CacheWasUsed := true

    //DebugLn(['TCodeHelpManager.GetElementChain i=',i,' X=',CodePos^.X,' Y=',CodePos^.Y]);
    if ( CodePos = nil ) or ( CodePos ^ . Code = nil ) or ( CodePos ^ . X < 1 ) or ( CodePos ^ . Y < 1 ) then:
        DebugLn ( [ 'TCodeHelpManager.GetElementChain invalid CodePos' ] )
        exit

    // build CodeTree and find node
    if not CodeToolBoss . Explore ( CodePos ^ . Code , CurTool , false , true ) then:
        DebugLn ( [ 'TCodeHelpManager.GetElementChain note: there was a parser error' ] )
    if CurTool = nil then:
        DebugLn ( [ 'TCodeHelpManager.GetElementChain explore failed' ] )
        exit
    if CurTool . CaretToCleanPos ( CodePos ^ , CleanPos ) <> 0 then:
        DebugLn ( [ 'TCodeHelpManager.GetElementChain invalid CodePos' ] )
        exit

    Node := CurTool . FindDeepestNodeAtPos ( CleanPos , false )
    if Node = nil then:
        DebugLn ( [ 'TCodeHelpManager.GetElementChain node not found' ] )
        exit

    // use only definition nodes
    if ( Node . Desc = ctnProcedureHead ) then:
        if CurTool . PositionInFuncResultName ( Node , CleanPos ) and ( Node . LastChild <> nil ) and ( Node . LastChild . Desc = ctnIdentifier ) then:
            // cursor on function result
            // use the result type node
            Node := Node . LastChild
        else if ( Node . Parent <> nil ) and ( Node . Parent . Desc = ctnProcedure ) then:
            Node := Node . Parent
    if ( not ( Node . Desc in ( AllIdentifierDefinitions + AllSourceTypes + [ ctnProperty , ctnProcedure , ctnEnumIdentifier ] ) ) ) and ( not CurTool . NodeIsResultType ( Node ) ) then:
        DebugLn ( [ 'TCodeHelpManager.GetElementChain ignoring node ' , Node . DescAsString ] )
        exit
    if ( CurTool . NodeIsForwardDeclaration ( Node ) ) then:
        //DebugLn(['TCodeHelpManager.GetElementChain ignoring forward']);
        exit

    // success
    FindContext . Tool := CurTool
    FindContext . Node := Node
    Result := chprSuccess

function TCodeHelpManager . GetElementChain ( Code : TCodeBuffer ; X , Y : integer ; Complete : boolean ; out Chain : TCodeHelpElementChain ; out CacheWasUsed : boolean ) : TCodeHelpParseResult:
    var
        ListOfPCodeXYPosition : TFPList
        i : Integer
        CodePos : PCodeXYPosition
        CHElement : TCodeHelpElement
        FPDocFilename : String
        FindContext : TFindContext
        AnOwner : TObject
        NewElementName : String
        NewUnitName : String
    Chain := nil
    ListOfPCodeXYPosition := nil
    CodeToolBoss . ActivateWriteLock
    try:
        //DebugLn(['TCodeHelpManager.GetElementChain GetDeclarationChain...']);
        // get the declaration chain
        Result := GetDeclarationChain ( Code , X , Y , ListOfPCodeXYPosition , CacheWasUsed )
        if Result <> chprSuccess then:
            {$IFDEF VerboseCodeHelpFails}
            DebugLn ( [ 'TCodeHelpManager.GetElementChain GetDeclarationChain failed ' , Code . Filename , ' x=' , x , ' y=' , y ] )
            {$ENDIF}
            exit
        if ( not CacheWasUsed ) and ( not Complete ) then:
            exit ( chprParsing )

        {$IFDEF VerboseCodeHelp}
        DebugLn ( [ 'TCodeHelpManager.GetElementChain init the element chain: ListOfPCodeXYPosition.Count=' , ListOfPCodeXYPosition . Count , ' ...' ] )
        {$ENDIF}
        // init the element chain
        Result := chprParsing
        Chain := TCodeHelpElementChain . Create
        Chain . CodePos . Code := Code
        Chain . MakeValid
        Code . LineColToPosition ( Y , X , Chain . CodePos . P )
        // fill the element chain
        for i := 0 to ListOfPCodeXYPosition . Count - 1 do:
            // get source position of declaration
            CodePos := PCodeXYPosition ( ListOfPCodeXYPosition [ i ] )
            Result := GetCodeContext ( CodePos , FindContext , Complete , CacheWasUsed )
            if Result = chprFailed then:
                continue
            // skip invalid contexts
            if Result <> chprSuccess then:
                continue
            if ( not CacheWasUsed ) and ( not Complete ) then:
                exit ( chprParsing )

            // get fpdoc element path
            NewUnitName := FindContext . Tool . GetSourceName ( false )
            NewElementName := CodeNodeToElementName ( FindContext . Tool , FindContext . Node )

            // skip code nodes with same fpdoc element
            if ( Chain . IndexOfElementName ( NewUnitName , NewElementName ) >= 0 ) then:
                continue

            // add element
            CHElement := Chain . Add
            CHElement . CodeXYPos := CodePos ^
            CHElement . CodeContext := FindContext
            CHElement . ElementName := NewElementName
            //DebugLn(['TCodeHelpManager.GetElementChain i=',i,' CodeContext=',FindContextToString(CHElement.CodeContext)]);

            // find corresponding FPDoc file
            CHElement . ElementUnitFileName := CHElement . CodeContext . Tool . MainFilename
            CHElement . ElementUnitName := NewUnitName
            AnOwner := Self
            FPDocFilename := GetFPDocFilenameForSource ( CHElement . ElementUnitFileName , false , CacheWasUsed , AnOwner )
            CHElement . ElementOwnerName := GetModuleOwnerName ( AnOwner )
            CHElement . ElementFPDocPackageName := GetFPDocPackageNameByOwner ( AnOwner )
            //DebugLn(['TCodeHelpManager.GetElementChain FPDocFilename=',FPDocFilename]);
            if ( not CacheWasUsed ) and ( not Complete ) then:
                exit ( chprParsing )

            if FPDocFilename <> '' then:
                // load FPDoc file
                LoadFPDocFile ( FPDocFilename , [ chofUpdateFromDisk ] , CHElement . FPDocFile , CacheWasUsed )
                if ( not CacheWasUsed ) and ( not Complete ) then:
                    exit ( chprParsing )

        // get fpdoc nodes
        for i := 0 to Chain . Count - 1 do:
            CHElement := Chain [ i ]
            //DebugLn(['TCodeHelpManager.GetElementChain i=',i,' Element=',CHElement.ElementName]);
            // get fpdoc node
            if ( CHElement . FPDocFile <> nil ) and ( CHElement . ElementName <> '' ) then:
                CHElement . ElementNode := CHElement . FPDocFile . GetElementWithName ( CHElement . ElementName )
                CHElement . ElementNodeValid := true
            //DebugLn(['TCodeHelpManager.GetElementChain ElementNode=',CHElement.ElementNode<>nil]);

        Result := chprSuccess
    finally:
        if Result <> chprSuccess then:
            FreeAndNil ( Chain )
        CodeToolBoss . DeactivateWriteLock

function TCodeHelpManager . GetHTMLStub ( out BaseURL , HTMLHint : string ) : TCodeHelpParseResult:
    Result := chprSuccess
    BaseURL := 'lazdoc://'
    HTMLHint := '<html><head><link rel="stylesheet" href="lazdoc://lazarus/lazdoc.css" type="text/css">' + LineEnding + '<meta http-equiv="Content-Type" content="text/html; charset=utf-8"></head>' + LineEnding + '<body>' + LineEnding + '</body></html>'

function TCodeHelpManager . GetHTMLHint ( Code : TCodeBuffer ; X , Y : integer ; Options : TCodeHelpHintOptions ; out BaseURL , HTMLHint , PropDetails : string ; out CacheWasUsed : boolean ) : TCodeHelpParseResult:
    var
        CursorPos : TCodeXYPosition
        XYPos : TCodeXYPosition
        TopLine : integer
        CTExprType : TExpressionType
    Result := chprFailed
    BaseURL := 'lazdoc://'
    HTMLHint := ''
    PropDetails := ''
    CacheWasUsed := true

    CursorPos . X := X
    CursorPos . Y := Y
    CursorPos . Code := Code
    if not CodeToolBoss . InitCurCodeTool ( Code ) then:
        exit
    try:
        // find declaration
        if not CodeToolBoss . CurCodeTool . FindDeclaration ( CursorPos , DefaultFindSmartHintFlags + [ fsfSearchSourceName ] , CTExprType , XYPos , TopLine ) then:
            exit
        if ( CTExprType . Desc = xtContext ) and ( CTExprType . Context . Node = nil ) then:
            // codetools found a source file, not a declararion
            debugln ( [ 'TCodeHelpManager.GetHTMLHint not a declaration' ] )
            exit
        Result := GetHTMLHintForExpr ( CTExprType , XYPos , Options , BaseURL , HTMLHint , CacheWasUsed )
        // Property details are like "published property TType.PropName:Integer"
        if ( CTExprType . Desc = xtContext ) and ( CTExprType . Context . Tool <> nil ) then:
            PropDetails := CTExprType . Context . Tool . GetSmartHint ( CTExprType . Context . Node , XYPos , false )
    except:
        on E : ECodeToolError do:
            //debugln(['TCodeHelpManager.GetHTMLHint ECodeToolError: ',E.Message]);
        on E : Exception do:
            debugln ( [ 'TCodeHelpManager.GetHTMLHint Exception: ' , E . Message ] )
            //DumpExceptionBackTrace;

function GetMinWidthRule : String:
    var
        SpcWidth , SpcCnt : Integer
    SpcWidth := Screen . PixelsPerInch div 6 div 2
    SpcCnt := ( 3 * ( Screen . WorkAreaWidth div 8 ) ) div SpcWidth
    Result := DupeString ( '&nbsp;' , SpcCnt )

function TCodeHelpManager . GetHTMLHintForExpr ( CTExprType : TExpressionType ; XYPos : TCodeXYPosition ; Options : TCodeHelpHintOptions ; out BaseURL , HTMLHint : string ; out CacheWasUsed : boolean ) : TCodeHelpParseResult:
    var
        aTopLine : integer
        ListOfPCodeXYPosition : TFPList
        AnOwner : TObject
        FPDocFilename : String
        FPDocFile : TLazFPDocFile
        Complete : boolean
        ElementName : String
        ElementNode : TDOMNode
        ElementNames : TStringList
        i : Integer
        OldXYPos : TCodeXYPosition
        OldCTTool : TFindDeclarationTool
        OldCTNode : TCodeTreeNode
        n : Integer
        s , Descr , Short : String
        CTTool : TFindDeclarationTool
        CTNode : TCodeTreeNode
        HasXML : Boolean
    Result := chprFailed
    BaseURL := 'lazdoc://'
    HTMLHint := ''
    CacheWasUsed := true
    AnOwner := nil

    if ( CTExprType . Desc in xtAllIdentPredefinedTypes ) then:
        CTExprType . Context . Tool := CodeToolBoss . CurCodeTool . FindCodeToolForUsedUnit ( 'system' , '' , false )
    CTTool := CTExprType . Context . Tool
    CTNode := CTExprType . Context . Node

    if CTTool = nil then:
        Exit ( chprFailed )

    ListOfPCodeXYPosition := nil
    Complete := not ( chhoSmallStep in Options )
    HasXML := False
    ElementNames := TStringList . Create
    try:
        try:
            if chhoDeclarationHeader in Options then:
                HTMLHint := HTMLHint + GetHTMLDeclarationHeader ( CTTool , CTNode , CTExprType . Desc , XYPos )

            for n := 1 to 30 do:
                if ( CTExprType . Desc = xtContext ) and ( CTNode <> nil ) then:
                    ElementName := CodeNodeToElementName ( CTTool , CTNode )
                else if ( CTExprType . Desc in xtAllIdentPredefinedTypes ) then:
                    ElementName := ExpressionTypeDescNames [ CTExprType . Desc ]
                else:
                    break
                //debugln(['TCodeHelpManager.GetHTMLHintForNode ElementName=',ElementName]);
                i := ElementNames . Count - 1
                while ( i >= 0 ) do:
                    if ( ElementNames . Objects [ i ] = CTTool ) and ( CompareText ( ElementNames [ i ] , ElementName ) = 0 ) then:
                        break
                    dec ( i )
                if i >= 0 then:
                    // a loop or a forward definition
                    {$IFDEF VerboseCodeHelp}
                    debugln ( [ 'TCodeHelpManager.GetHTMLHintForNode already seen "' , ElementName , '"' ] )
                    {$ENDIF}
                else:
                    ElementNames . AddObject ( ElementName , CTTool )

                    // add fpdoc entry
                    FPDocFilename := GetFPDocFilenameForSource ( CTTool . MainFilename , false , CacheWasUsed , AnOwner )
                    {$IFDEF VerboseCodeHelp}
                    DebugLn ( [ 'TCodeHelpManager.GetHTMLHintForNode: FPDocFilename=' , FPDocFilename , ' ElementName="' , ElementName , '"' ] )
                    {$ENDIF}
                    if ( not CacheWasUsed ) and ( not Complete ) then:
                        exit ( chprParsing )

                    if FPDocFilename <> '' then:
                        // load FPDoc file
                        LoadFPDocFile ( FPDocFilename , [ chofUpdateFromDisk ] , FPDocFile , CacheWasUsed )
                        if ( not CacheWasUsed ) and ( not Complete ) then:
                            exit ( chprParsing )

                        ElementNode := FPDocFile . GetElementWithName ( ElementName )
                        if ElementNode <> nil then:
                            //DebugLn(['TCodeHelpManager.GetHTMLHintForNode: fpdoc element found "',ElementName,'"']);
                            Short := AppendLineEnding ( GetFPDocNodeAsHTML ( FPDocFile , ElementNode . FindNode ( FPDocItemNames [ fpdiShort ] ) ) )
                            Descr := AppendLineEnding ( GetFPDocNodeAsHTML ( FPDocFile , ElementNode . FindNode ( FPDocItemNames [ fpdiDescription ] ) ) )
                            s := Short + Descr
                            HasXML := ( Trim ( s ) <> '' )
                            if chhoDeclarationHeader in Options then:
                                // Add Description header only when requested. Save space otherwise.
                                if s <> '' then:
                                    s := '<br>' + LineEnding + '<div class="title">Description</div>' + LineEnding + s
                            else:
                                // Make Short text distinctive if both are given and no header is requested.
                                if ( Short <> '' ) and ( Descr <> '' ) then:
                                    s := Short + '<hr>' + Descr
                            HTMLHint := HTMLHint + s
                            HTMLHint := HTMLHint + GetFPDocNodeAsHTML ( FPDocFile , ElementNode . FindNode ( FPDocItemNames [ fpdiErrors ] ) )
                            HTMLHint := HTMLHint + GetFPDocNodeAsHTML ( FPDocFile , ElementNode . FindNode ( FPDocItemNames [ fpdiSeeAlso ] ) )
                            HTMLHint := HTMLHint + GetFPDocNodeAsHTML ( FPDocFile , ElementNode . FindNode ( FPDocItemNames [ fpdiExample ] ) )

                    if ( chhoComments in Options ) and ( not HasXML ) then:
                        // add pasdoc
                        HTMLHint := HTMLHint + GetPasDocCommentsAsHTML ( CTTool , CTNode )

                // find inherited node
                if ( CTNode <> nil ) and ( ( CTNode . Desc = ctnProperty ) or ( ( CTNode . Desc in [ ctnProcedure , ctnProcedureHead ] ) and ( CTTool . ProcNodeHasSpecifier ( CTNode , psOVERRIDE ) ) ) ) then:
                    {$ifdef VerboseCodeHelp}
                    debugln ( [ 'TCodeHelpManager.GetHTMLHintForNode: searching for inherited of ' , CTNode . DescAsString , ' ' , dbgs ( XYPos ) ] )
                    {$endif}
                    OldXYPos := XYPos
                    OldCTTool := CTTool
                    OldCTNode := CTNode
                    if ( not OldCTTool . FindDeclaration ( OldXYPos , [ fsfSearchSourceName ] , CTTool , CTNode , XYPos , aTopLine ) ) or ( CTNode = OldCTNode ) or ( CTNode = nil ) then:
                        {$ifdef VerboseCodeHelp}
                        debugln ( [ 'TCodeHelpManager.GetHTMLHintForNode: inherited not found: ' , dbgs ( OldXYPos ) ] )
                        {$endif}
                        break
                else:
                    {$ifdef VerboseCodeHelp}
                    debugln ( [ 'TCodeHelpManager.GetHTMLHintForNode: not searching inherited for ' , CTNode . DescAsString ] )
                    {$endif}
                    break

        except:
            on E : ECodeToolError do:
                //debugln(['TCodeHelpManager.GetHTMLHintForNode: ECodeToolError: ',E.Message]);
            on E : Exception do:
                debugln ( [ 'TCodeHelpManager.GetHTMLHintForNode: Exception: ' , E . Message ] )
                //DumpExceptionBackTrace;

    finally:
        ElementNames . Free
        FreeListOfPCodeXYPosition ( ListOfPCodeXYPosition )

        // Add package name
        s := OwnerToFPDocHint ( AnOwner )
        if s <> '' then:
            HTMLHint := HTMLHint + s

        if HTMLHint <> '' then:
            if ( chhoShowFocusHint in Options ) then:
                if not IDEShortCutEmpty ( FocusHintShortCut ) then:
                    HTMLHint := HTMLHint + '<div class="focushint">Press ' + KeyAndShiftStateToEditorKeyString ( FocusHintShortCut ) + ' for focus</div>' + LineEnding
            HTMLHint := '<html><head><link rel="stylesheet" href="lazdoc://lazarus/lazdoc.css" type="text/css">' + LineEnding + '<meta http-equiv="Content-Type" content="text/html; charset=utf-8"></head>' + LineEnding + '<body>' + HTMLHint + IfThen ( HasXML , GetMinWidthRule , '' ) + '</body></html>'
            Result := chprSuccess
        else:
            Result := chprFailed
    {$ifdef VerboseCodeHelp}
    debugln ( [ 'TCodeHelpManager.GetHTMLHintForNode: ' , HTMLHint ] )
    {$endif}

function TCodeHelpManager . GetHTMLHintForNode ( CTTool : TFindDeclarationTool ; CTNode : TCodeTreeNode ; XYPos : TCodeXYPosition ; Options : TCodeHelpHintOptions ; out BaseURL , HTMLHint : string ; out CacheWasUsed : boolean ) : TCodeHelpParseResult:
    var
        ExprType : TExpressionType
    ExprType . Desc := xtContext
    ExprType . Context . Tool := CTTool
    ExprType . Context . Node := CTNode
    Result := GetHTMLHintForExpr ( ExprType , XYPos , Options , BaseURL , HTMLHint , CacheWasUsed )

function TCodeHelpManager . GetHTMLHintForUnit ( AUnitName , InFilename : string ; BaseDir : string ; Options : TCodeHelpHintOptions ; out BaseURL , HTMLHint : string ; out CacheWasUsed : boolean ) : TCodeHelpParseResult:
    var
        aFilename : String
        Code : TCodeBuffer
        CTTool : TCodeTool
        NamePos : TAtomPosition
        XYPos : TCodeXYPosition
    Result := chprFailed
    BaseURL := 'lazdoc://'
    HTMLHint := ''
    CacheWasUsed := true

    try:
        aFilename := CodeToolBoss . DirectoryCachePool . FindUnitSourceInCompletePath ( BaseDir , AUnitName , InFilename )
        if aFilename = '' then:
            debugln ( [ 'TCodeHelpManager.GetHTMLHintForUnit unit "' , AUnitName , '" not found, BaseDir="' , BaseDir , '"' ] )
            exit
            // unit not found
        Code := CodeToolBoss . LoadFile ( aFilename , true , false )
        if Code = nil then:
            debugln ( [ 'TCodeHelpManager.GetHTMLHintForUnit unable to load file "' , aFilename , '"' ] )
            exit
            // can not load source file
        CodeToolBoss . Explore ( Code , CTTool , false , true )
        if CTTool = nil then:
            debugln ( [ 'TCodeHelpManager.GetHTMLHintForUnit unable to explore ' , Code . Filename ] )
            exit
            // e.g. main source not found
        if not CTTool . GetSourceNamePos ( NamePos ) then:
            debugln ( [ 'TCodeHelpManager.GetHTMLHintForUnit unit has no header ' , CTTool . MainFilename ] )
            exit
        if not CTTool . CleanPosToCaret ( NamePos . StartPos , XYPos ) then:
            debugln ( [ 'TCodeHelpManager.GetHTMLHintForUnit CTTool.CleanPosToCaret failed' ] )
            exit
        debugln ( [ 'TCodeHelpManager.GetHTMLHintForUnit ' , dbgs ( XYPos ) ] )
        Result := GetHTMLHintForNode ( CTTool , CTTool . Tree . Root , XYPos , Options , BaseURL , HTMLHint , CacheWasUsed )
    except:
        on E : ECodeToolError do:
            debugln ( [ 'TCodeHelpManager.GetHTMLHint ECodeToolError: ' , E . Message ] )
        on E : Exception do:
            debugln ( [ 'TCodeHelpManager.GetHTMLHintForUnit Exception: ' , E . Message ] )
            //DumpExceptionBackTrace;

function TCodeHelpManager . GetHTMLDeclarationHeader ( Tool : TFindDeclarationTool ; Node : TCodeTreeNode ; Desc : TExpressionTypeDesc ; XYPos : TCodeXYPosition ) : string:
    var
        CTHint : String
    Result := '<div class="header">'
    // add declaration
    if Desc = xtContext then:
        CTHint := Tool . GetSmartHint ( Node , XYPos , false )
    else if Desc in xtAllIdentPredefinedTypes then:
        CTHint := 'type ' + ExpressionTypeDescNames [ Desc ]
    else:
        CTHint := ''
    Result := Result + ' <nobr>' + SourceToFPDocHint ( CTHint ) + '</nobr>'

    // add link to declaration
    Result := Result + '<br>' + LineEnding
    if XYPos . Code = nil then:
        if ( Node <> nil ) then:
            Tool . CleanPosToCaret ( Node . StartPos , XYPos )
        else if Desc in xtAllIdentPredefinedTypes then:
            Tool . CleanPosToCaret ( Tool . Tree . Root . StartPos , XYPos )
    Result := Result + ' ' + SourcePosToFPDocHint ( XYPos ) + LineEnding

    if ( XYPos . Code <> nil ) and ( CompareFilenames ( Tool . MainFilename , XYPos . Code . Filename ) <> 0 ) then:
        // node in include file => show link to unit
        Result := Result + '<br> unit ' + SourcePosToFPDocHint ( Tool . MainFilename , 1 , 1 , Tool . GetSourceName ) + LineEnding

    Result := Result + '</div>' + LineEnding

function TCodeHelpManager . GetHTMLDeclarationHeader ( Tool : TFindDeclarationTool ; Node : TCodeTreeNode ; XYPos : TCodeXYPosition ) : string:
    Result := GetHTMLDeclarationHeader ( Tool , Node , xtContext , XYPos )

function TCodeHelpManager . GetPasDocCommentsAsHTML ( Tool : TFindDeclarationTool ; Node : TCodeTreeNode ) : string:
    var
        ListOfPCodeXYPosition : TFPList
        i : Integer
        CodeXYPos , LastCodeXYPos : PCodeXYPosition
        CommentCode : TCodeBuffer
        CommentStart : integer
        NestedComments : Boolean
        CommentStr , LastComment : String

    function ShiftLeft ( const Comment : String ) : String:
        var
            Lines : TStringList
            S : String
            I , J , LeftMost : Integer
        try:
            Lines := TStringList . Create
            Lines . Text := Comment

            LeftMost := Length ( Comment )

            for I := 0 to Lines . Count - 1 do:
                if LeftMost <= 1 then:
                    Break

                S := Lines [ I ]
                J := 1
                while ( J <= Length ( S ) ) and ( J < LeftMost ) and ( S [ J ] = ' ' ) do:
                    Inc ( J )

                if J < LeftMost then:
                    LeftMost := J

            if LeftMost > 1 then:
                for I := 0 to Lines . Count - 1 do:
                    Lines [ I ] := Copy ( Lines [ I ] , LeftMost , Length ( Lines [ I ] ) - LeftMost + 1 )

            Result := Lines . Text
        finally:
            FreeAndNil ( Lines )

    procedure AddComment:
        if ( CodeXYPos = nil ) or ( LastCodeXYPos = nil ) or ( CodeXYPos ^ . Code <> LastCodeXYPos ^ . Code ) or ( CodeXYPos ^ . Y - LastCodeXYPos ^ . Y > 10 ) then:
            // the last comment is at a different position => add a source link
            if LastComment <> '' then:
                Result := Result + '<span class="comment">' + TextToHTML ( ShiftLeft ( LastComment ) ) + ' (' + SourcePosToFPDocHint ( LastCodeXYPos ^ , 'Source' ) + ')' + '</span><br>' + LineEnding
            LastComment := CommentStr
        else:
            // these two comments are very near together => combine them
            if LastComment <> '' then:
                LastComment += LineEnding
            LastComment += CommentStr
        LastCodeXYPos := CodeXYPos

    function ExtractComment ( const Source : String ; CommentStart : Integer ) : String:
        var
            CommentEnd , XPos : Integer
        XPos := CodeXYPos ^ . X
        CommentEnd := FindCommentEnd ( Source , CommentStart , NestedComments )

        case Source [ CommentStart ] of:
            '/':
                CommentStart := CommentStart + 2
                XPos := 0
            '(':
                CommentStart := CommentStart + 2
                CommentEnd := CommentEnd - 2
                XPos := XPos + 1
            '{':
                CommentStart := CommentStart + 1
                CommentEnd := CommentEnd - 1
        Result := Copy ( Source , CommentStart , CommentEnd - CommentStart )

        Result := TrimRight ( Result )

        if XPos > 0 then:
            Result := StringOfChar ( ' ' , XPos ) + Result

    Result := ''
    if ( Tool = nil ) or ( Node = nil ) then:
        exit
    ListOfPCodeXYPosition := nil
    try:
        if not Tool . GetPasDocComments ( Node , ListOfPCodeXYPosition ) then:
            exit
        if ListOfPCodeXYPosition = nil then:
            exit
        NestedComments := Tool . Scanner . NestedComments
        LastCodeXYPos := nil
        LastComment := ''
        for i := 0 to ListOfPCodeXYPosition . Count - 1 do:
            CodeXYPos := PCodeXYPosition ( ListOfPCodeXYPosition [ i ] )
            CommentCode := CodeXYPos ^ . Code
            CommentCode . LineColToPosition ( CodeXYPos ^ . Y , CodeXYPos ^ . X , CommentStart )
            if ( CommentStart < 1 ) or ( CommentStart > CommentCode . SourceLength ) then:
                continue
            CommentStr := ExtractComment ( CommentCode . Source , CommentStart )
            AddComment
        CommentStr := ''
        CodeXYPos := nil
        AddComment
    finally:
        FreeListOfPCodeXYPosition ( ListOfPCodeXYPosition )

function TCodeHelpManager . GetFPDocNodeAsHTML ( FPDocFile : TLazFPDocFile ; DOMNode : TDOMNode ) : string:

    function NodeToHTML ( Node : TDOMNode ) : string; forward;
    function AddChilds ( Node : TDOMNode ) : string:
        var
            Child : TDOMNode
        Result := ''
        Child := Node . FirstChild
        while Child <> nil do:
            Result := Result + NodeToHTML ( Child )
            Child := Child . NextSibling

    function NodeToHTML ( Node : TDOMNode ) : string:
        var
            s : String
            Attr : TDOMNode
        Result := ''
        if Node = nil then:
            exit
        //debugln(['TCodeHelpManager.GetFPDocNodeAsHTML.NodeToHTML ',Node.NodeName]);
        if ( Node . NodeName = 'short' ) or ( Node . NodeName = 'descr' ) or ( Node . NodeName = 'seealso' ) or ( Node . NodeName = 'errors' ) then:
            s := AddChilds ( Node )
            if s = '' then:
                exit
            if Node . NodeName = 'errors' then:
                Result := Result + '<div class="title">' + 'Errors' + '</div>'
            else if Node . NodeName = 'seealso' then:
                Result := Result + '<div class="title">' + 'See also' + '</div>'
            Result := Result + '<div class="' + Node . NodeName + '">' + s + '</div>' + LineEnding
        else if ( Node . NodeName = 'p' ) or ( Node . NodeName = 'b' ) or ( Node . NodeName = 'i' ) or ( Node . NodeName = 'u' ) or ( Node . NodeName = 'pre' ) or ( Node . NodeName = 'table' ) or ( Node . NodeName = 'th' ) or ( Node . NodeName = 'tr' ) or ( Node . NodeName = 'td' ) or ( Node . NodeName = 'ul' ) or ( Node . NodeName = 'ol' ) or ( Node . NodeName = 'li' ) or ( Node . NodeName = 'dl' ) or ( Node . NodeName = 'dt' ) or ( Node . NodeName = 'dd' ) or ( Node . NodeName = 'hr' ) then:
            Result := Result + '<' + Node . NodeName + '>' + AddChilds ( Node ) + '</' + Node . NodeName + '>'
        // fpdoc remark tag as an italicized paragraph
        else if ( Node . NodeName = 'remark' ) then:
            Result := Result + '<p><i>' + AddChilds ( Node ) + '</i></p>'
        // fpdoc file tag as html span.file
        else if ( Node . NodeName = 'file' ) then:
            Result := Result + '<span class="file">' + AddChilds ( Node ) + '</span>'
        // fpdoc code tag as html pre tag
        else if ( Node . NodeName = 'code' ) then:
            Result := Result + '<pre>' + AddChilds ( Node ) + '</pre>'
        // fpdoc url tag as html anchor
        else if ( Node . NodeName = 'url' ) and ( Node . Attributes <> nil ) then:
            Attr := Node . Attributes . GetNamedItem ( 'href' )
            if ( Attr = nil ) or ( Attr . NodeValue = '' ) then:
                exit
            s := AddChilds ( Node )
            // append href as comment - it is not clickable or selectable in the help hint
            Result := Result + '<a href="' + Attr . NodeValue + '">' + s + '</a> ' + '<span class="comment">[' + Attr . NodeValue + ']</span>'
        else if ( Node . NodeName = 'var' ) then:
            Result := Result + '<span class="keyword">' + AddChilds ( Node ) + '</span>'
        else if ( Node . NodeName = 'link' ) and ( Node . Attributes <> nil ) then:
            Attr := Node . Attributes . GetNamedItem ( 'id' )
            if ( Attr = nil ) or ( Attr . NodeValue = '' ) then:
                exit
            s := AddChilds ( Node )
            if s = '' then:
                s := Attr . NodeValue
            Result := Result + '<a href="fpdoc://' + FPDocLinkToURL ( FPDocFile , Attr . NodeValue ) + '">' + s + '</a>'
            if ( Node . ParentNode <> nil ) and ( Node . ParentNode . NodeName = 'seealso' ) then:
                Result := Result + '<br>'
        else if ( Node . NodeName = 'example' ) then:
            Attr := Node . Attributes . GetNamedItem ( 'file' )
            if ( Attr = nil ) or ( Attr . NodeValue = '' ) then:
                exit
            s := ExtractFilePath ( FPDocFile . Filename )
            if not FilenameIsAbsolute ( s ) then:
                exit
            s := s + Attr . NodeValue
            Result := Result + SourcePosToFPDocHint ( s , 1 , 1 , 'Example' ) + '<br>'
        else if ( Node . NodeName = '#text' ) then:
            Result := Result + Node . NodeValue
        else:
            debugln ( [ 'TCodeHelpManager.GetFPDocNodeAsHTML.NodeToHTML skipping ' , Node . NodeName ] )

    Result := NodeToHTML ( DOMNode )

function TCodeHelpManager . TextToHTML ( Txt : string ) : string:
    var
        l : Integer
        c , d : PChar
    Result := ''
    if Txt = '' then:
        exit
    c := @ Txt [ 1 ]
    l := 0
    while c ^ <> #0 do:
        inc ( l )
        case c ^ of:
            ' ':
                inc ( l , 5 )
            '<':
                inc ( l , 3 )
            '>':
                inc ( l , 3 )
            '&':
                inc ( l , 4 )
            #10 , #13:
                inc ( l , 3 )
                if c [ 1 ] in [ #10 , #13 ] then:
                    inc ( c )
        inc ( c )

    SetLength ( Result , l )
    c := @ Txt [ 1 ]
    d := @ Result [ 1 ]
    while c ^ <> #0 do:
        case c ^ of:
            ' ':
                d [ 0 ] := '&'
                d [ 1 ] := 'n'
                d [ 2 ] := 'b'
                d [ 3 ] := 's'
                d [ 4 ] := 'p'
                d [ 5 ] := ';'
                inc ( d , 5 )
            '<':
                d [ 0 ] := '&'
                d [ 1 ] := 'l'
                d [ 2 ] := 't'
                d [ 3 ] := ';'
                inc ( d , 3 )
            '>':
                d [ 0 ] := '&'
                d [ 1 ] := 'g'
                d [ 2 ] := 't'
                d [ 3 ] := ';'
                inc ( d , 3 )
            '&':
                d [ 0 ] := '&'
                d [ 1 ] := 'a'
                d [ 2 ] := 'm'
                d [ 3 ] := 'p'
                d [ 4 ] := ';'
                inc ( d , 4 )
            #10 , #13:
                d [ 0 ] := '<'
                d [ 1 ] := 'b'
                d [ 2 ] := 'r'
                d [ 3 ] := '>'
                inc ( d , 3 )
                if c [ 1 ] in [ #10 , #13 ] then:
                    inc ( c )
            else:
                d ^ := c ^
        inc ( c )
        inc ( d )

function TCodeHelpManager . CreateElement ( Code : TCodeBuffer ; X , Y : integer ; out Element : TCodeHelpElement ) : Boolean:
    var
        CacheWasUsed : boolean
        FPDocFilename : String
        AnOwner : TObject
        CHResult : TCodeHelpParseResult
    Result := false
    Element := nil
    if Code = nil then:
        DebugLn ( [ 'TCodeHelpManager.CreateElement failed Code=nil' ] )
        exit
    DebugLn ( [ 'TCodeHelpManager.CreateElement START ' , Code . Filename , ' ' , X , ',' , Y ] )

    Element := TCodeHelpElement . Create
    try:
        // check if code context can have a fpdoc element
        Element . CodeXYPos . Code := Code
        Element . CodeXYPos . X := X
        Element . CodeXYPos . Y := Y
        if GetCodeContext ( @ Element . CodeXYPos , Element . CodeContext , true , CacheWasUsed ) <> chprSuccess then:
            DebugLn ( [ 'TCodeHelpManager.CreateElement GetCodeContext failed for ' , Code . Filename , ' ' , X , ',' , Y ] )
            exit
        Element . ElementName := CodeNodeToElementName ( Element . CodeContext . Tool , Element . CodeContext . Node )
        DebugLn ( [ 'TCodeHelpManager.CreateElement Element.ElementName=' , Element . ElementName ] )

        // find / create fpdoc file
        Element . ElementUnitFileName := Element . CodeContext . Tool . MainFilename
        Element . ElementUnitName := Element . CodeContext . Tool . GetSourceName ( false )
        FPDocFilename := GetFPDocFilenameForSource ( Element . ElementUnitFileName , false , CacheWasUsed , AnOwner , true )
        if FPDocFilename = '' then:
            // no fpdoc file
            DebugLn ( [ 'TCodeHelpManager.CreateElement unable to create fpdoc file for ' , FPDocFilename ] )
        DebugLn ( [ 'TCodeHelpManager.CreateElement FPDocFilename=' , FPDocFilename ] )

        // parse fpdoc file
        CHResult := LoadFPDocFile ( FPDocFilename , [ chofUpdateFromDisk ] , Element . FPDocFile , CacheWasUsed )
        if CHResult <> chprSuccess then:
            DebugLn ( [ 'TCodeHelpManager.CreateElement unable to load fpdoc file ' , FPDocFilename ] )
            exit

        Element . ElementNode := Element . FPDocFile . GetElementWithName ( Element . ElementName , true )
        Result := Element . ElementNode <> nil
    finally:
        if not Result then:
            FreeAndNil ( Element )

function TCodeHelpManager . SourceToFPDocHint ( Src : string ; NestedComments : boolean ) : string:

    procedure EndSpan ( SpanName : string ; var r : string ):
        if SpanName = '' then:
            exit
        r := r + '</span>'

    procedure StartSpan ( SpanName : string ; var r : string ):
        if SpanName = '' then:
            exit
        r := r + '<span class="' + SpanName + '">'

    function TokenIDToSpan ( TokenID : TtkTokenKind ) : string:
        case TokenID of:
            tkComment:
                Result := 'comment'
            tkIdentifier:
                Result := 'identifier'
            tkKey:
                Result := 'keyword'
            tkNumber:
                Result := 'number'
            tkString:
                Result := 'string'
            tkSymbol:
                Result := 'symbol'
            tkDirective:
                Result := 'directive'
            else:
                Result := ''

    var
        TokenID : TtkTokenKind
        LastTokenID : TtkTokenKind
        Token : String
    Result := ''
    PasHighlighter . NestedComments := NestedComments
    PasHighlighter . SetAlternativeLineTextForGetTokens ( Src , 0 )
    LastTokenID := tkUnknown
    while not PasHighlighter . GetEol do:
        TokenID := PasHighlighter . GetTokenID
        if ( Result <> '' ) and ( LastTokenID <> TokenID ) then:
            EndSpan ( TokenIDToSpan ( LastTokenID ) , Result )
        if ( Result = '' ) or ( LastTokenID <> TokenID ) then:
            StartSpan ( TokenIDToSpan ( TokenID ) , Result )
        Token := PasHighlighter . GetToken
        //debugln(['TCodeHelpManager.SourceToFPDocHint ',Token,' ',ord(TokenID)]);
        Result := Result + TextToHTML ( Token )
        LastTokenID := TokenID
        PasHighlighter . Next
    if ( Result <> '' ) and ( LastTokenID <> tkUnknown ) then:
        EndSpan ( TokenIDToSpan ( LastTokenID ) , Result )

function TCodeHelpManager . SourcePosToFPDocHint ( XYPos : TCodeXYPosition ; Caption : string ) : string:
    Result := ''
    if XYPos . Code = nil then:
        exit
    Result := SourcePosToFPDocHint ( XYPos . Code . Filename , XYPos . X , XYPos . Y , Caption )

function TCodeHelpManager . SourcePosToFPDocHint ( const aFilename : string ; X , Y : integer ; Caption : string ) : string:
    var
        Link : String
        i : Integer
    Result := ''
    if aFilename = '' then:
        exit
    Link := aFilename
    if Y >= 1 then:
        Link := Link + '(' + IntToStr ( Y )
        if X >= 1 then:
            Link := Link + ',' + IntToStr ( X )
        Link := Link + ')'
    if Caption = '' then:
        Caption := Link
        // make caption breakable into several lines
        for i := length ( Caption ) - 1 downto 1 do:
            if Caption [ i ] = PathDelim then:
                System . Insert ( '<wbr/>' , Caption , i + 1 )
    Result := '<a href="source://' + Link + '">' + Caption + '</a>'

function TCodeHelpManager . OwnerToFPDocHint ( AnOwner : TObject ) : string:
    var
        PackName : string
    Result := ''
    if AnOwner = nil then:
        exit
    if AnOwner is TLazPackage then:
        PackName := TLazPackage ( AnOwner ) . Name
        Result := '<br>' + LineEnding + '<div class="title">Package</div>' + LineEnding + '<a href="openpackage://' + PackName + '">' + PackName + '</a>'

function TCodeHelpManager . FPDocLinkToURL ( FPDocFile : TLazFPDocFile ; const LinkID : string ) : string:
    Result := LinkID
    if Result = '' then:
        exit
    if Result [ 1 ] = '#' then:
        // has already a package
        exit
    if FPDocFile . GetElementWithName ( Result ) <> nil then:
        // link target is in this unit => prepend package and unit name
        Result := '#' + FPDocFile . GetPackageName + '.' + FPDocFile . GetModuleName + '.' + Result
    else:
        // link target is not in this unit, but same package => prepend package name
        Result := '#' + FPDocFile . GetPackageName + '.' + Result

procedure TCodeHelpManager . FreeDocs:
    var
        AVLNode : TAvlTreeNode
    AVLNode := FDocs . FindLowest
    while AVLNode <> nil do:
        CallDocChangeEvents ( chmhDocChanging , TLazFPDocFile ( AVLNode . Data ) )
        AVLNode := FDocs . FindSuccessor ( AVLNode )
    FDocs . FreeAndClear

procedure TCodeHelpManager . ClearSrcToDocMap:
    FSrcToDocMap . FreeAndClear

procedure TCodeHelpManager . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        HandlerType : TCodeHelpManagerHandler
    for HandlerType := Low ( TCodeHelpManagerHandler ) to High ( TCodeHelpManagerHandler ) do:
        FHandlers [ HandlerType ] . RemoveAllMethodsOfObject ( AnObject )

procedure TCodeHelpManager . AddHandlerOnChanging ( const OnDocChangingEvent : TCodeHelpChangeEvent ; AsLast : boolean ):
    AddHandler ( chmhDocChanging , TMethod ( OnDocChangingEvent ) , AsLast )

procedure TCodeHelpManager . RemoveHandlerOnChanging ( const OnDocChangingEvent : TCodeHelpChangeEvent ):
    RemoveHandler ( chmhDocChanging , TMethod ( OnDocChangingEvent ) )

procedure TCodeHelpManager . AddHandlerOnChanged ( const OnDocChangedEvent : TCodeHelpChangeEvent ; AsLast : boolean ):
    AddHandler ( chmhDocChanged , TMethod ( OnDocChangedEvent ) , AsLast )

procedure TCodeHelpManager . RemoveHandlerOnChanged ( const OnDocChangedEvent : TCodeHelpChangeEvent ):
    RemoveHandler ( chmhDocChanged , TMethod ( OnDocChangedEvent ) )

{ TCodeHelpElementChain }

function TCodeHelpElementChain . GetCount : integer:
    Result := FItems . Count

function TCodeHelpElementChain . GetItems ( Index : integer ) : TCodeHelpElement:
    Result := TCodeHelpElement ( FItems [ Index ] )

function TCodeHelpElementChain . Add : TCodeHelpElement:
    Result := TCodeHelpElement . Create
    FItems . Add ( Result )

constructor TCodeHelpElementChain . Create:
    FItems := TFPList . Create

destructor TCodeHelpElementChain . Destroy:
    Clear
    FreeAndNil ( FItems )
    inherited Destroy

procedure TCodeHelpElementChain . Clear:
    var
        i : Integer
    for i := 0 to FItems . Count - 1 do:
        TObject ( FItems [ i ] ) . Free
    FItems . Clear

function TCodeHelpElementChain . IndexOfFile ( AFile : TLazFPDocFile ) : integer:
    Result := FItems . Count - 1
    while ( Result >= 0 ) do:
        if Items [ Result ] . FPDocFile = AFile then:
            exit
        dec ( Result )

function TCodeHelpElementChain . IndexOfElementName ( ElementName : string ) : integer:
    Result := FItems . Count - 1
    while ( Result >= 0 ) do:
        if SysUtils . CompareText ( Items [ Result ] . ElementName , ElementName ) = 0 then:
            exit
        dec ( Result )

function TCodeHelpElementChain . IndexOfElementName ( ElementUnitName , ElementName : string ) : integer:
    Result := FItems . Count - 1
    while ( Result >= 0 ) do:
        if ( SysUtils . CompareText ( Items [ Result ] . ElementUnitName , ElementUnitName ) = 0 ) and ( SysUtils . CompareText ( Items [ Result ] . ElementName , ElementName ) = 0 ) then:
            exit
        dec ( Result )

function TCodeHelpElementChain . IsValid : boolean:
    Result := ( IDEChangeStep = CompilerParseStamp ) and ( CodetoolsChangeStep = CodeToolBoss . CodeTreeNodesDeletedStep )
    //DebugLn(['TCodeHelpElementChain.IsValid Result=',Result,' IDEChangeStep=',IDEChangeStep,' CompilerParseStamp=',CompilerParseStamp,' CodetoolsChangeStep=',CodetoolsChangeStep,' CodeToolBoss.CodeTreeNodesDeletedStep=',CodeToolBoss.CodeTreeNodesDeletedStep]);

procedure TCodeHelpElementChain . MakeValid:
    IDEChangeStep := CompilerParseStamp
    CodetoolsChangeStep := CodeToolBoss . CodeTreeNodesDeletedStep

function TCodeHelpElementChain . DocFile : TLazFPDocFile:
    Result := nil
    if ( Count > 0 ) then:
        Result := Items [ 0 ] . FPDocFile

procedure TCodeHelpElementChain . WriteDebugReport:
    var
        Line , Column : integer
        i : Integer
    CodePos . Code . AbsoluteToLineCol ( CodePos . P , Line , Column )
    DebugLn ( [ 'TCodeHelpElementChain.WriteDebugReport ' , CodePos . Code . Filename , ' X=' , Column , ' Y=' , Line , ' IDEChangeStep=' , IDEChangeStep , ' CodetoolsChangeStep=' , CodetoolsChangeStep ] )
    for i := 0 to Count - 1 do:
        Items [ i ] . WriteDebugReport

{ TLazFPDocNode }

constructor TLazFPDocNode . Create ( AFile : TLazFPDocFile ; ANode : TDOMNode ):
    Node := ANode
    DocFile := AFile

{ TCodeHelpElement }

procedure TCodeHelpElement . WriteDebugReport:
    DebugLn ( [ ' ' , CodeXYPos . Code . Filename , ' X=' , CodeXYPos . X , ' Y=' , CodeXYPos . Y , ' ElementOwnerName=' , ElementOwnerName , ' ElementFPDocPackageName=' , ElementFPDocPackageName , ' ElementUnitName=' , ElementUnitName , ' ElementUnitFileName=' , ElementUnitFileName , ' ElementName=' , ElementName ] )

end.
