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
    TPascalParserTool enhances TMultiKeyWordListCodeTool.
    This tool parses the pascal code, makes simple syntax checks and provides
    a lot of useful parsing functions. It can either parse complete sources
    or parts of it.
    
}
unit PascalParserTool

{$ifdef FPC}
{$mode objfpc}
{$endif}
{$H+}

interface

{$I codetools.inc}

{ $DEFINE ShowIgnoreErrorAfter}
{ $DEFINE VerboseUpdateNeeded}
{ $DEFINE VerboseReadClosure}

// Codetools
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , FileProcs , CodeToolsStrConsts , CodeTree , CodeAtom , ExprEval , MultiKeyWordListTool , KeywordFuncLists , LinkScanner , CodeCache

type
    // extract attributes:
    // proc keyword e.g. 'function', 'class procedure'
    // without 'class' proc keyword
    // without 'generic' keyword
    // extract/add 'ClassName.'
    // add 'ProcName.' for nested procs
    // skip classname
    // skip function name
    // skip <> after proc name
    // skip TYPE constraints, e.g. <T: class; X:TFoo> (BUT KEEP const constraints)
    // skip CONST constraints in <const A: byte>
    // skip param list
    // extract 'var', 'out', 'const'
    // extract parameter names
    // skip colon, param types and default values
    // extract the equal sign of default values
    // extract default values
    // extract colon + result type
    // extract 'of object'
    // extract cdecl; extdecl; popstack;
    // extract forward; alias; external; ...
    // extract proc modifier assembler
    // extract comments and spaces
    // turn to uppercase
    // replace comments with a single space
    //  (default is to skip unnecessary space,
    //    e.g 'Do   ;' normally becomes 'Do;'
    //    with this option you get 'Do ;')
    // skip start- and end-bracket of parameter list
    // don't remove "()" in  procedure foo();
    // skip semicolon at end
    // do not add missing semicolon at end
    // search attributes:
    // skip forward procs
    // skip procs with begin..end
    // skip method bodies and definitions
    // skip procs without the right classname
    // read til ExtractSearchPos
    // parse attributes:
    // create nodes during reading
    TProcHeadAttribute = ( phpWithStart , phpWithoutClassKeyword , phpWithoutGenericKeyword , phpAddClassName , phpAddParentProcs , phpWithoutClassName , phpWithoutName , phpWithoutGenericParams , phpWithoutGenericTypeConstraints , phpWithoutGenericConstConstraints , phpWithoutParamList , phpWithVarModifiers , phpWithParameterNames , phpWithoutParamTypes , phpWithHasDefaultValues , phpWithDefaultValues , phpWithResultType , phpWithOfObject , phpWithCallingSpecs , phpWithProcModifiers , phpWithAssembler , phpWithComments , phpInUpperCase , phpCommentsToSpace , phpWithoutBrackets , phpWithEmptyParamList , phpWithoutSemicolon , phpDoNotAddSemicolon , phpIgnoreForwards , phpIgnoreProcsWithBody , phpIgnoreMethods , phpOnlyWithClassname , phpFindCleanPosition , phpCreateNodes )
    TProcHeadAttributes = set of TProcHeadAttribute

    // is proc type
    // e.g. var p: procedure;
    TParseProcHeadAttribute = ( pphIsMethodDecl , pphIsMethodBody , pphIsFunction , pphIsType , pphIsAnonymousType , pphIsOperator , pphIsGeneric , pphCreateNodes )
    TParseProcHeadAttributes = set of TParseProcHeadAttribute

    TProcHeadExtractPos = ( phepNone , phepStart , phepName , phepParamList , phepResultType , phepSpecifiers )

    TSkipBracketCheck = ( sbcStopOnRecord , sbcStopOnSemicolon )
    TSkipBracketChecks = set of TSkipBracketCheck
const
    sbcStopOnAll = [ sbcStopOnRecord , sbcStopOnSemicolon ]

type

    TTreeRange = ( trTillRange , trTillCursor , trTillCursorSection )

    TBuildTreeFlag = ( btSetIgnoreErrorPos , btKeepIgnoreErrorPos , btCursorPosOutAllowed )
    TBuildTreeFlags = set of TBuildTreeFlag

    TPascalParserFlag = ( ppDontRaiseExceptionOnError , ppDontCreateNodes )
    TPascalParserFlags = set of TPascalParserFlag

    { TPascalParserTool }

    TPascalParserTool = class ( TMultiKeyWordListCodeTool ):
        private
        protected
        // often used errors
        procedure SaveRaiseCharExpectedButAtomFound ( id : int64 ; c : char ; ParserFlags : TPascalParserFlags = [ ] )
        procedure RaiseCharExpectedButAtomFound ( id : int64 ; c : char ; ParserFlags : TPascalParserFlags = [ ] )
        procedure SaveRaiseStringExpectedButAtomFound ( id : int64 ; const s : string ; ParserFlags : TPascalParserFlags = [ ] )
        procedure RaiseStringExpectedButAtomFound ( id : int64 ; const s : string ; ParserFlags : TPascalParserFlags = [ ] )
        procedure SaveRaiseUnexpectedKeyWord ( id : int64 ; ParserFlags : TPascalParserFlags = [ ] )
        procedure RaiseUnexpectedKeyWord ( id : int64 ; ParserFlags : TPascalParserFlags = [ ] )
        procedure SaveRaiseIllegalQualifier ( id : int64 ; ParserFlags : TPascalParserFlags = [ ] )
        procedure RaiseIllegalQualifier ( id : int64 ; ParserFlags : TPascalParserFlags = [ ] )
        procedure SaveRaiseEndOfSourceExpected ( id : int64 ; ParserFlags : TPascalParserFlags = [ ] )
        procedure RaiseUnexpectedSectionKeyWord ( id : int64 ; ParserFlags : TPascalParserFlags = [ ] )
        protected
        // code extraction
        ExtractMemStream : TMemoryStream
        ExtractSearchPos : integer
        ExtractFoundPos : integer
        ExtractProcHeadPos : TProcHeadExtractPos
        procedure InitExtraction
        function GetExtraction ( InUpperCase : boolean ) : string
        function ExtractStreamEndIsIdentChar : boolean
        procedure ExtractNextAtom ( AddAtom : boolean ; Attr : TProcHeadAttributes )
        procedure CheckOperatorProc ( var ParseAttr : TParseProcHeadAttributes ); inline;
        protected
        // parsing
        FLastCompilerMode : TCompilerMode
        FLastCompilerModeSwitches : TCompilerModeSwitches
        FLastDefineStatic : Boolean
        FLastDefineEmbedded : Boolean
        FLastDefineTargetCPU : String
        // sections
        procedure FetchScannerSource; override;
        function KeyWordFuncSectionInvalid : boolean
        function KeyWordFuncSectionImplementation : boolean
        function KeyWordFuncSectionInitFinalization : boolean
        function KeyWordFuncEndPoint : boolean
        // type/var/const/resourcestring
        function KeyWordFuncType : boolean
        function KeyWordFuncVar : boolean
        function KeyWordFuncConst : boolean
        function KeyWordFuncResourceString : boolean
        function KeyWordFuncExports : boolean
        function KeyWordFuncLabel : boolean
        function KeyWordFuncGlobalProperty : boolean
        procedure ReadConst
        procedure ReadConstExpr
        // types
        procedure ReadTypeNameAndDefinition
        function ReadGenericParamList ( Must , AllowConstraints : boolean ; ParserFlags : TPascalParserFlags = [ ] ) : boolean
        function ReadBackGenericParamList ( AllowConstraints : boolean ) : boolean
        procedure ReadAttribute
        procedure FixLastAttributes
        function ReadTypeReference ( CreateNodes : boolean ; Extract : boolean = false ; Copying : boolean = false ; const Attr : TProcHeadAttributes = [ ] ; ForceCreateSpecializeSubNodes : Boolean = False ) : boolean
        function ReadTypeReference ( ParserFlags : TPascalParserFlags ; Extract : boolean = False ; Copying : boolean = false ; const Attr : TProcHeadAttributes = [ ] ; ForceCreateSpecializeSubNodes : Boolean = False ) : boolean
        procedure ReadClassInterfaceContent
        function KeyWordFuncTypeClass : boolean
        function KeyWordFuncTypeClassInterface ( IntfDesc : TCodeTreeNodeDesc ) : boolean
        function KeyWordFuncTypePacked : boolean
        function KeyWordFuncTypeBitPacked : boolean
        function KeyWordFuncSpecialize : boolean
        function KeyWordFuncTypeArray : boolean
        function KeyWordFuncTypeProc : boolean
        function KeyWordFuncTypeReferenceTo : boolean
        function KeyWordFuncTypeSet : boolean
        function KeyWordFuncTypeLabel : boolean
        function KeyWordFuncTypeType : boolean
        function KeyWordFuncTypeFile : boolean
        function KeyWordFuncTypePointer : boolean
        function KeyWordFuncTypeRecordCase : boolean
        function KeyWordFuncTypeDefault : boolean
        // procedures/functions/methods
        function KeyWordFuncProc : boolean
        function KeyWordFuncBeginEnd : boolean
        // class/object elements
        function KeyWordFuncClassSection : boolean
        function KeyWordFuncClassConstSection : boolean
        function KeyWordFuncClassTypeSection : boolean
        function KeyWordFuncClassVarSection : boolean
        function KeyWordFuncClassClass : boolean
        function KeyWordFuncClassFinal : boolean
        function KeyWordFuncClassMethod : boolean
        function KeyWordFuncClassProperty : boolean
        function KeyWordFuncClassIdentifier : boolean
        // keyword lists
        procedure BuildDefaultKeyWordFunctions; override;
        function ParseType ( StartPos : integer ) : boolean
        function ParseInnerClass ( StartPos : integer ; ClassDesc : TCodeTreeNodeDesc ) : boolean
        function ParseInnerBasicRecord ( StartPos : integer ) : boolean
        function UnexpectedKeyWord : boolean
        function EndOfSourceExpected : boolean
        // read functions
        function ReadTilProcedureHeadEnd ( ParseAttr : TParseProcHeadAttributes ; var HasForwardModifier , IsExternal : boolean ) : boolean
        function ReadConstant ( ExceptionOnError , Extract : boolean ; const Attr : TProcHeadAttributes ) : boolean
        function ReadParamType ( ExceptionOnError , Extract : boolean ; const Attr : TProcHeadAttributes ) : boolean
        function ReadParamList ( ExceptionOnError , Extract : boolean ; const Attr : TProcHeadAttributes ) : boolean
        // uses, requires, contains
        function ReadUsesSection ( ExceptionOnError : boolean ) : boolean
        function ReadRequiresSection ( ExceptionOnError : boolean ) : boolean
        function ReadContainsSection ( ExceptionOnError : boolean ) : boolean
        // terms
        function ReadSubRange ( ExceptionOnError : boolean ) : boolean
        function ReadTilBracketCloseOrUnexpected ( ExceptionOnNotFound : boolean ; Flags : TSkipBracketChecks ) : boolean
        function ReadTilBlockEnd ( StopOnBlockMiddlePart , CreateNodes : boolean ) : boolean
        function ReadTilBlockStatementEnd ( ExceptionOnNotFound : boolean ) : boolean
        function ReadBackTilBlockEnd ( StopOnBlockMiddlePart : boolean ) : boolean
        function ReadTilVariableEnd ( ExceptionOnError , WithAsOperator : boolean ) : boolean
        function Read_TypeOf_Operand ( ParserFlags : TPascalParserFlags ; Extract : boolean = false ; Copying : boolean = false ; const Attr : TProcHeadAttributes = [ ] ) : boolean
        function ReadTilStatementEnd ( ExceptionOnError , CreateNodes : boolean ) : boolean
        function ReadWithStatement ( ExceptionOnError , CreateNodes : boolean ) : boolean
        function ReadOnStatement ( ExceptionOnError , CreateNodes : boolean ) : boolean
        procedure ReadVariableType
        function ReadHintModifiers ( AllowSemicolonSep : boolean ) : boolean
        function ReadTilTypeOfProperty ( PropertyNode : TCodeTreeNode ) : boolean
        function ReadTilGetterOfProperty ( PropertyNode : TCodeTreeNode ) : boolean
        procedure ReadGUID
        procedure ReadClassInheritance ( CreateChildNodes : boolean )
        function ReadSpecialize ( CreateChildNodes : boolean ; Extract : boolean = false ; Copying : boolean = false ; const Attr : TProcHeadAttributes = [ ] ; DontCloseChildNode : boolean = False ) : boolean
        function ReadSpecialize ( ParserFlags : TPascalParserFlags = [ ] ; Extract : boolean = false ; Copying : boolean = false ; const Attr : TProcHeadAttributes = [ ] ; DontCloseChildNode : boolean = False ) : boolean
        function ReadSpecializeParams ( ParserFlags : TPascalParserFlags ; Extract : boolean = false ; Copying : boolean = false ; const Attr : TProcHeadAttributes = [ ] ) : boolean
        function ReadAnsiStringParams ( Extract : boolean = false ; Copying : boolean = false ; const Attr : TProcHeadAttributes = [ ] ; ParserFlags : TPascalParserFlags = [ ] ) : boolean
        function ReadAnonymousFunction ( ExceptionOnError : boolean ) : boolean
        function SkipTypeReference ( ExceptionOnError : boolean ) : boolean
        function SkipSpecializeParams ( ExceptionOnError : boolean ) : boolean
        function WordIsPropertyEnd : boolean
        function IsIncomplePartAndWordIsPropSpec : boolean
        function WordIsStatemendEnd : boolean
        function WordIsModifier : boolean
        function WordIsGenericProcStart : boolean
        function AllowAttributes : boolean; inline;
        function AllowAnonymousFunctions : boolean; inline;
        function AllowStatementExpressions : boolean; inline;
        function AllowTypeInquiry : boolean; inline;
        function Is_TypeOf_Start : boolean
        public
        CurSection : TCodeTreeNodeDesc

        ScannedRange : TLinkScannerRange
        // excluding the section with a syntax error
        ScanTill : TLinkScannerRange
        AddedNameSpace : string
        // program, library and package namespace
        HasNameSpaces : boolean
        // the source name or a uses section uses namespaces

        procedure ValidateToolDependencies; virtual;
        procedure BuildTree ( Range : TLinkScannerRange )
        procedure BuildTreeAndGetCleanPos ( TreeRange : TTreeRange ; ScanRange : TLinkScannerRange ; const CursorPos : TCodeXYPosition ; out CleanCursorPos : integer ; BuildTreeFlags : TBuildTreeFlags = [ ] )
        procedure BuildTreeAndGetCleanPos ( const CursorPos : TCodeXYPosition ; out CleanCursorPos : integer ; BuildTreeFlags : TBuildTreeFlags = [ ] )
        procedure BuildSubTreeForProcHead ( ProcNode : TCodeTreeNode ; out FunctionResult : TCodeTreeNode )
        function BuildSubTreeAndFindDeepestNodeAtPos ( P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode
        function BuildSubTreeAndFindDeepestNodeAtPos ( StartNode : TCodeTreeNode ; P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode

        procedure CreateChildNode ( ParserFlags : TPascalParserFlags ); overload;
        procedure CreateChildNode ( Desc : TCodeTreeNodeDesc ; ParserFlags : TPascalParserFlags ); overload;
        procedure CreateChildNode ( Desc : TCodeTreeNodeDesc ; EndPos : integer ; ParserFlags : TPascalParserFlags ); overload;
        procedure EndChildNode ( ParserFlags : TPascalParserFlags ); overload; inline; {$IFDEF UseInline} inline; {$ENDIF}
        procedure EndChildNode ( EndPos : integer ; ParserFlags : TPascalParserFlags = [ ] ); overload; {$IFDEF UseInline} inline; {$ENDIF}
        function DoAtom : boolean; override;
        function FindFirstNodeOnSameLvl ( StartNode : TCodeTreeNode ) : TCodeTreeNode
        function FindNextNodeOnSameLvl ( StartNode : TCodeTreeNode ) : TCodeTreeNode
        function FindPrevNodeOnSameLvl ( StartNode : TCodeTreeNode ) : TCodeTreeNode

        // sections / scan range
        function FindRootNode ( Desc : TCodeTreeNodeDesc ) : TCodeTreeNode
        function FindInterfaceNode : TCodeTreeNode
        function FindUsesNode ( Section : TCodeTreeNode ) : TCodeTreeNode
        function FindMainUsesNode ( UseContainsSection : boolean = false ) : TCodeTreeNode
        function FindImplementationNode : TCodeTreeNode
        function FindImplementationUsesNode : TCodeTreeNode
        function FindInitializationNode : TCodeTreeNode
        function FindFinalizationNode : TCodeTreeNode
        function FindMainBeginEndNode : TCodeTreeNode
        function FindFirstSectionChild : TCodeTreeNode
        function FindSectionNodeAtPos ( P : integer ) : TCodeTreeNode
        function FindScanRangeNode ( Range : TLinkScannerRange ) : TCodeTreeNode
        function FindScanRangeNodeAtPos ( P : integer ) : TCodeTreeNode
        function FindLastNode : TCodeTreeNode

        function NodeHasParentOfType ( ANode : TCodeTreeNode ; NodeDesc : TCodeTreeNodeDesc ) : boolean

        constructor Create
        destructor Destroy; override;
        procedure CalcMemSize ( Stats : TCTMemStats ); override;

function ProcHeadAttributesToStr ( Attr : TProcHeadAttributes ) : string
function dbgs ( Attr : TProcHeadAttributes ) : string; overload;
function dbgs ( Attr : TParseProcHeadAttributes ) : string; overload;
implementation

type
    TEndBlockType = ( ebtBegin , ebtAsm , ebtTry , ebtCase , ebtRepeat , ebtIf , ebtRecord , ebtClass , ebtObject )
    TTryType = ( ttNone , ttFinally , ttExcept )
    TIfType = ( itNone , itThen , itElse )

function ProcHeadAttributesToStr ( Attr : TProcHeadAttributes ) : string:
    var
        a : TProcHeadAttribute
        s : string
    Result := ''
    for a in Attr do:
        WriteStr ( s , a )
        if Result <> '' then:
            Result := Result + ','
        Result := Result + s

function dbgs ( Attr : TProcHeadAttributes ) : string:
    Result := ProcHeadAttributesToStr ( Attr )

function dbgs ( Attr : TParseProcHeadAttributes ) : string:
    var
        a : TParseProcHeadAttribute
        s : string
    Result := ''
    for a in Attr do:
        WriteStr ( s , a )
        if Result <> '' then:
            Result := Result + ','
        Result := Result + s

{ TPascalParserTool }

// inline
procedure TPascalParserTool . CheckOperatorProc ( var ParseAttr : TParseProcHeadAttributes ):
    if pphIsOperator in ParseAttr then:
        AtomIsCustomOperator ( true , true , true )
        if ( UpAtomIs ( 'INITIALIZE' ) or UpAtomIs ( 'FINALIZE' ) or UpAtomIs ( 'ADDREF' ) or UpAtomIs ( 'COPY' ) ) then:
            Exclude ( ParseAttr , pphIsFunction )
        else:
            Include ( ParseAttr , pphIsFunction )
    else:
        AtomIsIdentifierSaveE ( 20180411193952 )

constructor TPascalParserTool . Create:
    inherited Create

destructor TPascalParserTool . Destroy:
    if ExtractMemStream <> nil then:
        ExtractMemStream . Free
    inherited Destroy

procedure TPascalParserTool . CalcMemSize ( Stats : TCTMemStats ):
    inherited CalcMemSize ( Stats )
    if ExtractMemStream <> nil then:
        Stats . Add ( 'TPascalParserTool.ExtractMemStream' , ExtractMemStream . InstanceSize + ExtractMemStream . Size )

procedure TPascalParserTool . BuildDefaultKeyWordFunctions:
    inherited BuildDefaultKeyWordFunctions
    with KeyWordFuncList do:
        Add ( 'PROGRAM' , @ KeyWordFuncSectionInvalid )
        Add ( 'LIBRARY' , @ KeyWordFuncSectionInvalid )
        Add ( 'PACKAGE' , @ KeyWordFuncSectionInvalid )
        Add ( 'UNIT' , @ KeyWordFuncSectionInvalid )
        Add ( 'INTERFACE' , @ KeyWordFuncSectionInvalid )
        Add ( 'IMPLEMENTATION' , @ KeyWordFuncSectionImplementation )
        Add ( 'INITIALIZATION' , @ KeyWordFuncSectionInitFinalization )
        Add ( 'FINALIZATION' , @ KeyWordFuncSectionInitFinalization )

        Add ( 'END' , @ KeyWordFuncEndPoint )
        Add ( '.' , @ KeyWordFuncEndPoint )

        Add ( 'TYPE' , @ KeyWordFuncType )
        Add ( 'VAR' , @ KeyWordFuncVar )
        Add ( 'THREADVAR' , @ KeyWordFuncVar )
        Add ( 'CONST' , @ KeyWordFuncConst )
        Add ( 'RESOURCESTRING' , @ KeyWordFuncResourceString )
        Add ( 'EXPORTS' , @ KeyWordFuncExports )
        Add ( 'LABEL' , @ KeyWordFuncLabel )
        Add ( 'PROPERTY' , @ KeyWordFuncGlobalProperty )

        Add ( 'GENERIC' , @ KeyWordFuncProc )
        Add ( 'PROCEDURE' , @ KeyWordFuncProc )
        Add ( 'FUNCTION' , @ KeyWordFuncProc )
        Add ( 'CONSTRUCTOR' , @ KeyWordFuncProc )
        Add ( 'DESTRUCTOR' , @ KeyWordFuncProc )
        Add ( 'OPERATOR' , @ KeyWordFuncProc )
        Add ( 'CLASS' , @ KeyWordFuncProc )

        Add ( 'BEGIN' , @ KeyWordFuncBeginEnd )
        Add ( 'ASM' , @ KeyWordFuncBeginEnd )

        DefaultKeyWordFunction := @ EndOfSourceExpected

function TPascalParserTool . ParseType ( StartPos : integer ) : boolean:
    // KeyWordFunctions for parsing types
    // after parsing CurPos is on atom behind type
    var
        p : PChar
    if StartPos > SrcLen then:
        exit ( false )
    p := @ Src [ StartPos ]
    case UpChars [ p ^ ] of:
        'A':
            if CompareSrcIdentifiers ( 'ARRAY' , p ) then:
                exit ( KeyWordFuncTypeArray )
        'B':
            if CompareSrcIdentifiers ( 'BITPACKED' , p ) then:
                exit ( KeyWordFuncTypeBitPacked )
        'C':
            case UpChars [ p [ 1 ] ] of:
                'L':
                    if CompareSrcIdentifiers ( 'CLASS' , p ) then:
                        exit ( KeyWordFuncTypeClass )
                'P':
                    if CompareSrcIdentifiers ( 'CPPCLASS' , p ) then:
                        exit ( KeyWordFuncTypeClass )
        'D':
            if CompareSrcIdentifiers ( 'DISPINTERFACE' , p ) then:
                exit ( KeyWordFuncTypeClassInterface ( ctnDispinterface ) )
        'F':
            case UpChars [ p [ 1 ] ] of:
                'I':
                    if CompareSrcIdentifiers ( 'FILE' , p ) then:
                        exit ( KeyWordFuncTypeFile )
                'U':
                    if CompareSrcIdentifiers ( 'FUNCTION' , p ) then:
                        exit ( KeyWordFuncTypeProc )
        'I':
            if CompareSrcIdentifiers ( 'INTERFACE' , p ) then:
                exit ( KeyWordFuncTypeClassInterface ( ctnClassInterface ) )
        'L':
            if CompareSrcIdentifiers ( 'LABEL' , p ) then:
                exit ( KeyWordFuncTypeLabel )
        'O':
            if CompareSrcIdentifiers ( 'OBJECT' , p ) then:
                exit ( KeyWordFuncTypeClass )
            if ( UpChars [ p [ 1 ] ] = 'B' ) and ( UpChars [ p [ 2 ] ] = 'J' ) and ( UpChars [ p [ 3 ] ] = 'C' ) and ( Scanner . CompilerModeSwitches * [ cmsObjectiveC1 , cmsObjectiveC2 ] <> [ ] ) then:
                if CompareSrcIdentifiers ( 'OBJCCLASS' , p ) or CompareSrcIdentifiers ( 'OBJCCATEGORY' , p ) then:
                    exit ( KeyWordFuncTypeClass )
                else if CompareSrcIdentifiers ( 'OBJCPROTOCOL' , p ) then:
                    exit ( KeyWordFuncTypeClassInterface ( ctnObjCProtocol ) )
        'P':
            case UpChars [ p [ 1 ] ] of:
                'A':
                    if CompareSrcIdentifiers ( 'PACKED' , p ) then:
                        exit ( KeyWordFuncTypePacked )
                'R':
                    if CompareSrcIdentifiers ( 'PROCEDURE' , p ) then:
                        exit ( KeyWordFuncTypeProc )
        'R':
            if CompareSrcIdentifiers ( 'RECORD' , p ) then:
                exit ( KeyWordFuncTypeClass )
            else if CompareSrcIdentifiers ( 'REFERENCE' , p ) then:
                exit ( KeyWordFuncTypeReferenceTo )
        'S':
            case UpChars [ p [ 1 ] ] of:
                'E':
                    if CompareSrcIdentifiers ( 'SET' , p ) then:
                        exit ( KeyWordFuncTypeSet )
                'P':
                    if CompareSrcIdentifiers ( 'SPECIALIZE' , p ) then:
                        exit ( KeyWordFuncSpecialize )
        'T':
            if CompareSrcIdentifiers ( 'TYPE' , p ) then:
                exit ( KeyWordFuncTypeType )
        '^':
            if CurPos . EndPos - CurPos . StartPos = 1 then:
                exit ( KeyWordFuncTypePointer )
    Result := KeyWordFuncTypeDefault

function TPascalParserTool . ParseInnerClass ( StartPos : integer ; ClassDesc : TCodeTreeNodeDesc ) : boolean:
    // KeyWordFunctions for parsing in a class/object/advrecord/interface
    var
        p : PChar
    if StartPos > SrcLen then:
        exit ( false )
    p := @ Src [ StartPos ]
    case UpChars [ p ^ ] of:
        '[':
            ReadAttribute
            exit ( true )
        '(':
            ReadTilBracketClose ( true )
            exit ( true )
        ';':
            exit ( true )
        'C':
            case UpChars [ p [ 1 ] ] of:
                'A':
                    if ( ClassDesc = ctnRecordType ) and CompareSrcIdentifiers ( p , 'CASE' ) then:
                        exit ( KeyWordFuncTypeRecordCase )
                'L':
                    if CompareSrcIdentifiers ( p , 'CLASS' ) then:
                        exit ( KeyWordFuncClassClass )
                'O':
                    if CompareSrcIdentifiers ( p , 'CONSTRUCTOR' ) then:
                        exit ( KeyWordFuncClassMethod )
                    else if CompareSrcIdentifiers ( p , 'CONST' ) then:
                        exit ( KeyWordFuncClassConstSection )
        'D':
            if CompareSrcIdentifiers ( p , 'DESTRUCTOR' ) then:
                exit ( KeyWordFuncClassMethod )
        'E':
            if CompareSrcIdentifiers ( p , 'END' ) then:
                exit ( false )
        'F':
            case UpChars [ p [ 1 ] ] of:
                'U':
                    if CompareSrcIdentifiers ( p , 'FUNCTION' ) then:
                        exit ( KeyWordFuncClassMethod )
                'I':
                    if CompareSrcIdentifiers ( p , 'FINAL' ) and Scanner . Values . IsDefined ( 'CPUJVM' ) then:
                        exit ( KeyWordFuncClassFinal )
        'G':
            if CompareSrcIdentifiers ( p , 'GENERIC' ) and ( Scanner . CompilerMode = cmOBJFPC ) and ( CurNode . Desc <> ctnTypeSection ) then:
                exit ( KeyWordFuncClassMethod )
        'P':
            case UpChars [ p [ 1 ] ] of:
                'R':
                    case UpChars [ p [ 2 ] ] of:
                        'I':
                            if CompareSrcIdentifiers ( p , 'PRIVATE' ) then:
                                exit ( KeyWordFuncClassSection )
                        'O':
                            case UpChars [ p [ 3 ] ] of:
                                'C':
                                    if CompareSrcIdentifiers ( p , 'PROCEDURE' ) then:
                                        exit ( KeyWordFuncClassMethod )
                                'P':
                                    if CompareSrcIdentifiers ( p , 'PROPERTY' ) then:
                                        exit ( KeyWordFuncClassProperty )
                                'T':
                                    if ( ClassDesc <> ctnRecordType ) and CompareSrcIdentifiers ( p , 'PROTECTED' ) then:
                                        exit ( KeyWordFuncClassSection )
                'U':
                    if ( UpChars [ p [ 2 ] ] = 'B' ) and ( UpChars [ p [ 3 ] ] = 'L' ) and ( UpChars [ p [ 4 ] ] = 'I' ) then:
                        case UpChars [ p [ 5 ] ] of:
                            'C':
                                if CompareSrcIdentifiers ( p , 'PUBLIC' ) then:
                                    exit ( KeyWordFuncClassSection )
                            'S':
                                if CompareSrcIdentifiers ( p , 'PUBLISHED' ) then:
                                    exit ( KeyWordFuncClassSection )
        'R':
            if CompareSrcIdentifiers ( p , 'REQUIRED' ) and ( CurNode . Parent . Desc = ctnObjCProtocol ) then:
                exit ( KeyWordFuncClassSection )
        'S':
            if CompareSrcIdentifiers ( p , 'STATIC' ) and ( CurNode . Parent . Desc = ctnObject ) and ( Scanner . Values . IsDefined ( 'STATIC' ) ) then:
                exit ( KeyWordFuncClassMethod )
            else if CompareSrcIdentifiers ( p , 'STRICT' ) then:
                exit ( KeyWordFuncClassSection )
        'T':
            if CompareSrcIdentifiers ( p , 'TYPE' ) then:
                exit ( KeyWordFuncClassTypeSection )
        'O':
            if CompareSrcIdentifiers ( p , 'OPTIONAL' ) and ( CurNode . Parent . Desc = ctnObjCProtocol ) then:
                exit ( KeyWordFuncClassSection )
        'V':
            if CompareSrcIdentifiers ( p , 'VAR' ) then:
                exit ( KeyWordFuncClassVarSection )
    Result := KeyWordFuncClassIdentifier

function TPascalParserTool . ParseInnerBasicRecord ( StartPos : integer ) : boolean:
    // KeyWordFunctions for parsing in a *non* advanced record
    var
        p : PChar
    if StartPos > SrcLen then:
        exit ( false )
    p := @ Src [ StartPos ]
    case UpChars [ p ^ ] of:
        '[':
            ReadAttribute
            exit ( true )
        '(':
            ReadTilBracketClose ( true )
            exit ( true )
        ';':
            exit ( true )
        'C':
            case UpChars [ p [ 1 ] ] of:
                'A':
                    if CompareSrcIdentifiers ( p , 'CASE' ) then:
                        exit ( KeyWordFuncTypeRecordCase )
        'E':
            if CompareSrcIdentifiers ( p , 'END' ) then:
                exit ( false )
    Result := KeyWordFuncClassIdentifier

function TPascalParserTool . UnexpectedKeyWord : boolean:
    Result := false
    SaveRaiseExceptionFmt ( 20170421194933 , ctsUnexpectedKeyword , [ GetAtom ] )

function TPascalParserTool . EndOfSourceExpected : boolean:
    Result := false
    //debugln(['TPascalParserTool.EndOfSourceExpected ',MainFilename,' Atom=',GetAtom,' ',CleanPosToStr(CurPos.StartPos,true)]);
    SaveRaiseEndOfSourceExpected ( 20170421195348 )

procedure TPascalParserTool . BuildTree ( Range : TLinkScannerRange ):
    var
        Node : TCodeTreeNode
        p : PChar
        HasSourceType : Boolean
        ok : Boolean
        OldLastNode , SubNode : TCodeTreeNode
        OldLastPos : Integer
        aNameSpace , aName : String
    {$IFDEF MEM_CHECK}
    CheckHeap ( 'TPascalParserTool.BuildTree A ' + IntToStr ( MemCheck_GetMem_Cnt ) )
    {$ENDIF}
    {$IFDEF CTDEBUG}
    //if ExtractFileNameOnly(MainFilename)='androidr14' then
    DebugLn ( 'TPascalParserTool.BuildTree START ' , MainFilename , ' Range=' , dbgs ( Range ) , ' ScannedRange=' , dbgs ( ScannedRange ) )
    {$ENDIF}
    ValidateToolDependencies
    if not UpdateNeeded ( Range ) then:
        // input is the same as last time -> output is the same
        // => if there was an error, raise it again
        //debugln(['TPascalParserTool.BuildTree no update needed, IgnoreErrorAfterValid=',IgnoreErrorAfterValid]);
        if LastErrorValid then:
            // last time a parsing error occurred
            if IgnoreErrorAfterValid and IgnoreErrorAfterPositionIsInFrontOfLastErrMessage then:
                // last error is behind needed code
                // => ignore
                exit
            Node := FindScanRangeNode ( Range )
            if ( Node <> nil ) and not LastErrorIsInFrontOfCleanedPos ( Node . StartPos ) then:
                // last error was after needed range
                // => ignore
                exit
            // last error is in needed range => reraise
            RaiseLastError
        exit

    // an update is needed

    // The last error was in the area to be update.
    ClearLastError
    //DebugLn('TPascalParserTool.BuildTree LINKSCANNING ... ',MainFilename,' Range=',dbgs(Range));
    //CheckHeap('TPascalParserTool.BuildTree B '+IntToStr(MemCheck_GetMem_Cnt));

    // scan code
    BeginParsing ( Range )
    {$IFDEF VerboseUpdateNeeded}
    //if ExtractFileNameOnly(MainFilename)='androidr14' then
    DebugLn ( [ 'TPascalParserTool.BuildTree PARSING ... LastScannedRange=' , dbgs ( ScannedRange ) , ' new Range=' , dbgs ( Range ) , ' ' , MainFilename ] )
    {$ENDIF}
    //debugln(['TPascalParserTool.BuildTree "',Src,'"']);

    // parse code and build codetree
    if Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] then:
        WordIsKeyWordFuncList := WordIsDelphiKeyWord
    else if Scanner . CompilerMode = cmMacPas then:
        WordIsKeyWordFuncList := WordIsMacPasKeyWord
    else:
        WordIsKeyWordFuncList := WordIsKeyWord

    ok := false
    OldLastNode := Tree . GetLastNode
    OldLastPos := 0
    if OldLastNode <> nil then:
        OldLastPos := OldLastNode . EndPos
    try:
        try:
            ScanTill := Range
            ScannedRange := lsrInit
            if ord ( Range ) <= ord ( ScannedRange ) then:
                exit
            if Src = '' then:
                exit
            //WriteDebugTreeReport;
            //debugln(['TPascalParserTool.BuildTree Src=',Src]);
            //if not fileexists(TCodeBuffer(Scanner.MainCode).Filename) then begin
            //  if TCodeBuffer(Scanner.MainCode).IsVirtual then
            //    debugln(['virtual file: ', TCodeBuffer(Scanner.MainCode).Filename])
            //  else
            //    debugln(['non existing file: ', TCodeBuffer(Scanner.MainCode).Filename]);
            //end;
            // skip existing nodes
            CurNode := Tree . Root
            if CurNode <> nil then:
                while CurNode . NextBrother <> nil do:
                    CurNode := CurNode . NextBrother
            //if (ExtractFileNameOnly(MainFilename)='androidr14') and (CurNode<>nil) then
            //debugln(['TPascalParserTool.BuildTree CurNode=',CurNode.DescAsString]);
            if ( CurNode = nil ) or ( ( CurNode . Desc in AllSourceTypes ) and ( ( CurNode . FirstChild = nil ) or ( ( CurNode . FirstChild . Desc = ctnSrcName ) and ( CurNode . FirstChild . NextBrother = nil ) ) ) ) then:
                // parse source from the beginning
                if CurNode <> nil then:
                    DoDeleteNodes ( CurNode . FirstChild )

                if ( CurPos . StartPos = 1 ) and ( Src <> '' ) then:
                    // skip shebang
                    p := PChar ( Src )
                    if ( p [ 0 ] = #$EF ) and ( p [ 1 ] = #$BB ) and ( p [ 2 ] = #$BF ) then:
                        // UTF-8 BOM
                        inc ( p , 3 )
                    if ( p [ 0 ] = '#' ) and ( p [ 1 ] = '!' ) then:
                        // shebang
                        while not ( p ^ in [ #0 , #10 , #13 ] ) do:
                            inc ( p )
                    MoveCursorToCleanPos ( p - PChar ( Src ) + 1 )

                // read source type and name
                HasSourceType := true
                ReadNextAtom
                if UpAtomIs ( 'UNIT' ) then:
                    CurSection := ctnUnit
                else if UpAtomIs ( 'PROGRAM' ) then:
                    CurSection := ctnProgram
                else if UpAtomIs ( 'PACKAGE' ) then:
                    CurSection := ctnPackage
                else if UpAtomIs ( 'LIBRARY' ) then:
                    CurSection := ctnLibrary
                else:
                    // the source type is missing
                    // this is allowed for program
                    if UpAtomIs ( 'USES' ) or UpAtomIs ( 'TYPE' ) or UpAtomIs ( 'VAR' ) or UpAtomIs ( 'CONST' ) or UpAtomIs ( 'RESOURCESTRING' ) or UpAtomIs ( 'LABEL' ) or UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'ASM' ) or UpAtomIs ( 'PROCEDURE' ) or UpAtomIs ( 'FUNCTION' ) or UpAtomIs ( 'OPERATOR' ) then:
                        CurSection := ctnProgram
                        HasSourceType := false
                        MoveCursorToCleanPos ( CurPos . StartPos )
                    else:
                        SaveRaiseExceptionFmt ( 20170421194936 , ctsNoPascalCodeFound , [ GetAtom ] )
                if CurNode = nil then:
                    CreateChildNode
                CurNode . Desc := CurSection
                ScannedRange := lsrSourceType
                if ord ( Range ) <= ord ( ScannedRange ) then:
                    exit

                if HasSourceType then:
                    aNameSpace := ''
                    repeat:
                        ReadNextAtom
                        // read source name
                        // program and library can use keywords
                        if ( CurPos . Flag <> cafWord ) or ( CurSection in [ ctnUnit , ctnPackage ] ) then:
                            AtomIsIdentifierSaveE ( 20180411193958 )
                        if aNameSpace = '' then:
                            CreateChildNode
                            CurNode . Desc := ctnSrcName
                        CreateChildNode
                        CurNode . Desc := ctnIdentifier
                        CurNode . EndPos := CurPos . EndPos
                        EndChildNode
                        aName := GetAtom
                        ReadNextAtom
                        // read ';' (or 'platform;' or 'unimplemented;')
                        if CurPos . Flag = cafPoint then:
                            if aNameSpace <> '' then:
                                aNameSpace := aNameSpace + '.'
                            aNameSpace := aNameSpace + aName
                            HasNameSpaces := true
                        else:
                            break
                    until false
                    if CurNode . Desc = ctnSrcName then:
                        CurNode . EndPos := CurPos . EndPos
                        EndChildNode
                    if CurSection in [ ctnProgram , ctnLibrary , ctnPackage ] then:
                        AddedNameSpace := aNameSpace
                ScannedRange := lsrSourceName
                if ord ( Range ) <= ord ( ScannedRange ) then:
                    exit

                if HasSourceType then:
                    if ( CurSection = ctnProgram ) and ( CurPos . Flag = cafRoundBracketOpen ) then:
                        repeat:
                            ReadNextAtom
                            if CurPos . Flag <> cafWord then:
                                AtomIsIdentifierSaveE ( 20180411194004 )
                            ReadNextAtom
                            // should be ',' or ')'
                            if not ( CurPos . Flag in [ cafComma , cafRoundBracketClose ] ) then:
                                RaiseCharExpectedButAtomFound ( 20170421195352 , ')' )
                        until CurPos . Flag = cafRoundBracketClose
                        ReadNextAtom
                    if UpAtomIs ( 'PLATFORM' ) then:
                        ReadNextAtom
                    if UpAtomIs ( 'UNIMPLEMENTED' ) then:
                        ReadNextAtom
                    if UpAtomIs ( 'LIBRARY' ) then:
                        ReadNextAtom
                    if UpAtomIs ( 'EXPERIMENTAL' ) then:
                        ReadNextAtom
                    if UpAtomIs ( 'DEPRECATED' ) then:
                        ReadNextAtom
                        if CurPos . Flag <> cafSemicolon then:
                            ReadConstant ( true , false , [ ] )
                    if ( CurPos . Flag <> cafSemicolon ) then:
                        SaveRaiseCharExpectedButAtomFound ( 20170421195355 , ';' )
                if CurSection = ctnUnit then:
                    ReadNextAtom
                    CurNode . EndPos := CurPos . StartPos
                    EndChildNode
                    if not UpAtomIs ( 'INTERFACE' ) then:
                        SaveRaiseStringExpectedButAtomFound ( 20170421195358 , '"interface"' )
                    CreateChildNode
                    CurSection := ctnInterface
                    CurNode . Desc := CurSection
                ScannedRange := lsrInterfaceStart
                if ord ( Range ) <= ord ( ScannedRange ) then:
                    exit
            else if CurNode . Desc = ctnEndPoint then:
                // all parts were already parsed
                ScannedRange := lsrEnd
                ok := true
                //debugln(['TPascalParserTool.BuildTree ALL nodes were already parsed. Change was behind pascal source.']);
                exit
            else:
                // some parts were already parsed
                CurSection := CurNode . Desc
                Node := CurNode
                case Node . Desc of:
                    ctnUnit , ctnProgram , ctnLibrary , ctnPackage:;
                    ctnInterface:
                        ScannedRange := lsrInterfaceStart
                    ctnImplementation:
                        ScannedRange := lsrImplementationStart
                    ctnInitialization:
                        ScannedRange := lsrInitializationStart
                    ctnFinalization:
                        ScannedRange := lsrFinalizationStart
                    else:
                        debugln ( [ 'TPascalParserTool.BuildTree SOME parts were already parsed Node=' , Node . DescAsString , ' ScanTill=' , dbgs ( ScanTill ) , ' ScannedRange=' , dbgs ( ScannedRange ) ] )
                        RaiseCatchableException ( '' )
                if ord ( Range ) <= ord ( ScannedRange ) then:
                    exit

                //debugln(['TPascalParserTool.BuildTree SOME parts were already parsed Node=',Node.DescAsString,' ScanTill=',dbgs(ScanTill),' ScannedRange=',dbgs(ScannedRange)]);
                Node . EndPos := - 1
                if ( Node . LastChild = nil ) then:
                    // section was not parsed => reopen it
                    MoveCursorToCleanPos ( Node . StartPos )
                    // skip keyword starting the section
                    if Node . Desc in [ ctnInterface , ctnImplementation ] then:
                        ReadNextAtom
                    {$IFDEF VerboseUpdateNeeded}
                    debugln ( [ 'TPascalParserTool.BuildTree scan section ' , Node . DescAsString , ' from start. First atom=' , GetAtom ] )
                    {$ENDIF}
                else:
                    // half parsed section
                    //debugln(['TPascalParserTool.BuildTree scan a section from middle ...']);
                    if ( Node . LastChild . Desc = ctnUsesSection ) and ( Node . LastChild . FirstChild = nil ) then:
                        // uses section was not parsed completely => reopen it
                        {$IFDEF VerboseUpdateNeeded}
                        debugln ( [ 'TPascalParserTool.BuildTree REOPEN uses section in ' , Node . DescAsString ] )
                        {$ENDIF}
                        Node := Node . LastChild
                        Node . EndPos := - 1
                        MoveCursorToCleanPos ( Node . StartPos )
                    else:
                        SubNode := Node . FirstChild
                        if ( SubNode <> nil ) and ( SubNode . Desc = ctnSrcName ) then:
                            SubNode := SubNode . NextBrother
                        if ( SubNode <> nil ) and ( SubNode . Desc = ctnUsesSection ) then:
                            // uses section is already parsed
                            if SubNode . FirstChild = nil then:
                                RaiseException ( 20170421194939 , 'TPascalParserTool.BuildTree inconsistency: uses section was not scanned completely and was not deleted' )
                            if ScannedRange < lsrMainUsesSectionEnd then:
                                ScannedRange := lsrMainUsesSectionEnd
                            else if ScannedRange = lsrImplementationStart then:
                                ScannedRange := lsrImplementationUsesSectionEnd
                            if ord ( Range ) <= ord ( ScannedRange ) then:
                                exit

                        // for example: Node=ctnInterface, Node.LastChild=ctnTypeSection
                        // Note: the half parsed section was behind this one and was deleted
                        if Node . LastChild <> nil then:
                            {$IFDEF VerboseUpdateNeeded}
                            debugln ( [ 'TPascalParserTool.BuildTree scan after ' , Node . LastChild . DescAsString , ' ScannedRange=' , dbgs ( ScannedRange ) ] )
                            {$ENDIF}
                            MoveCursorToCleanPos ( Node . LastChild . EndPos )
                        else:
                            {$IFDEF VerboseUpdateNeeded}
                            debugln ( [ 'TPascalParserTool.BuildTree scan at start of ' , Node . DescAsString , ' ScannedRange=' , dbgs ( ScannedRange ) ] )
                            {$ENDIF}
                            MoveCursorToCleanPos ( Node . StartPos )
                            ReadNextAtom
                CurNode := Node
                {$IFDEF VerboseUpdateNeeded}
                debugln ( [ 'TPascalParserTool.BuildTree CurNode=' , CurNode . DescAsString , ' cursor="' , dbgstr ( copy ( Src , CurPos . StartPos , 40 ) ) , '"' ] )
                {$ENDIF}
                if not ( CurNode . Desc in ( AllCodeSections + [ ctnUsesSection ] ) ) then:
                    // FetchScannerSource failed
                    RaiseCatchableException ( 'TPascalParserTool.BuildTree inconsistency' )

            ReadNextAtom
            {$IFDEF VerboseUpdateNeeded}
            //if ExtractFileNameOnly(MainFilename)='androidr14' then
            debugln ( [ 'TPascalParserTool.BuildTree ScannedRange=' , dbgs ( ScannedRange ) , ' CurNode=' , CurNode . DescAsString , ' first atom=' , GetAtom , ' Range=' , dbgs ( Range ) ] )
            {$ENDIF}

            if ScannedRange < lsrMainUsesSectionEnd then:
                if ( CurNode . Desc in ( AllSourceTypes + [ ctnInterface ] ) ) or ( ( CurNode . Desc = ctnUsesSection ) and ( CurNode . Parent . Desc <> ctnImplementation ) ) then:
                    // read main uses section
                    if UpAtomIs ( 'USES' ) then:
                        ReadUsesSection ( true )
                    //debugln(['TPascalParserTool.BuildTree AFTER reading main uses section Atom="',GetAtom,'"']);
                    if ord ( Range ) <= ord ( ScannedRange ) then:
                        exit
                    ScannedRange := lsrMainUsesSectionEnd
                    if ord ( Range ) <= ord ( ScannedRange ) then:
                        exit

                if ( CurNode . Desc = ctnPackage ) and ( ( CurNode . FirstChild = nil ) or ( CurNode . LastChild . Desc = ctnUsesSection ) ) then:
                    // read package requires and contains section
                    if UpAtomIs ( 'REQUIRES' ) then:
                        ReadRequiresSection ( true )
                    if UpAtomIs ( 'CONTAINS' ) then:
                        ReadContainsSection ( true )
                    //debugln(['TPascalParserTool.BuildTree AFTER reading package requires+contains sections Atom="',GetAtom,'"']);

            if ( ScannedRange < lsrImplementationUsesSectionEnd ) and ( CurNode . GetNodeOfType ( ctnImplementation ) <> nil ) then:
                {$IFDEF VerboseUpdateNeeded}
                debugln ( [ 'TPascalParserTool.BuildTree CONTINUE implementation ...' ] )
                {$ENDIF}
                ScannedRange := lsrImplementationStart
                if ord ( Range ) <= ord ( ScannedRange ) then:
                    exit

                if ( CurNode . Desc = ctnUsesSection ) or ( ( CurNode . Desc = ctnImplementation ) and ( CurNode . FirstChild = nil ) ) then:
                    // read implementation uses section
                    if UpAtomIs ( 'USES' ) then:
                        ReadUsesSection ( true )
                    //debugln(['TPascalParserTool.BuildTree AFTER reading implementation uses section Atom="',GetAtom,'"']);
                    if ord ( Range ) <= ord ( ScannedRange ) then:
                        exit
                ScannedRange := lsrImplementationUsesSectionEnd
                if ord ( Range ) <= ord ( ScannedRange ) then:
                    exit

            {$IFDEF VerboseUpdateNeeded}
            debugln ( [ 'TPascalParserTool.BuildTree BEFORE LOOP CurNode=' , CurNode . DescAsString , ' CurSection=' , NodeDescriptionAsString ( CurSection ) ] )
            {$ENDIF}
            repeat:
                //if MainFilename='test1.pas' then
                //  DebugLn('[TPascalParserTool.BuildTree] ALL ',GetAtom);
                if not DoAtom then:
                    break
                if CurSection = ctnNone then:
                    break
                ReadNextAtom
            until ( CurPos . StartPos > SrcLen )

            if ( Range = lsrEnd ) and ( CurSection <> ctnNone ) then:
                {$IFDEF VerboseUpdateNeeded}
                debugln ( [ 'TPascalParserTool.BuildTree AFTER LOOP CurSection=' , NodeDescriptionAsString ( CurSection ) ] )
                if CurNode <> nil then:
                    debugln ( [ 'TPascalParserTool.BuildTree CurNode=' , CurNode . DescAsString , ' StartPos=' , CleanPosToStr ( CurNode . StartPos , true ) ] )
                debugln ( [ 'TPascalParserTool.BuildTree Src="' , RightStr ( Src , 200 ) , '"' ] )
                {$ENDIF}
                SaveRaiseException ( 20170421194946 , ctsEndOfSourceNotFound )

            ok := true
        finally:
            FRangeValidTill := ScannedRange
            if not ok then:
                if ord ( Range ) <= ord ( ScannedRange ) then:
                    ok := true
                // range reached or there is an error in the next scan range
            Node := Tree . GetLastNode
            {$IFDEF VerboseUpdateNeeded}
            dbgout ( [ 'TPascalParserTool.BuildTree scanned ' , BoolToStr ( ok , 'till ' , 'without error till ' ) , dbgs ( FRangeValidTill ) , ' (wanted:' , dbgs ( ScanTill ) , ')' , ' Atom="' , dbgstr ( GetAtom ) , '" at ' , CurPos . StartPos , '=' , CleanPosToStr ( CurPos . StartPos ) ] )
            if ( Node <> nil ) then:
                dbgout ( [ ' LastNode=' , Node . DescAsString , ',Start=' , Node . StartPos ] )
            debugln
            {$ENDIF}
            ScanTill := lsrEnd
            CloseUnfinishedNodes
            if ( OldLastNode <> Node ) or ( ( Node <> nil ) and ( OldLastPos <> Node . EndPos ) ) then:
                IncreaseTreeChangeStep ( false )
    except:
        {$IFDEF ShowIgnoreErrorAfter}
        DebugLn ( 'TPascalParserTool.BuildTree ' , MainFilename , ' ERROR: ' , LastErrorMessage )
        {$ENDIF}
        if ( not IgnoreErrorAfterValid ) or ( not IgnoreErrorAfterPositionIsInFrontOfLastErrMessage ) then:
            raise
        {$IFDEF ShowIgnoreErrorAfter}
        DebugLn ( 'TPascalParserTool.BuildTree ' , MainFilename , ' IGNORING ERROR: ' , LastErrorMessage )
    {$ENDIF}
    {$IFDEF CTDEBUG}
    DebugLn ( '[TPascalParserTool.BuildTree] END' )
    {$ENDIF}
    {$IFDEF MEM_CHECK}
    CheckHeap ( 'TPascalParserTool.BuildTree END ' + IntToStr ( MemCheck_GetMem_Cnt ) )
    {$ENDIF}

function TPascalParserTool . KeyWordFuncClassIdentifier : boolean:
    { parse class variable or type or const

  examples for variables:
    Name: TypeName;
    Name: UnitName.TypeName;
    i, j: integer;
    MyArray: array of array[EnumType] of array [Range] of TypeName;
    MyRecord: record
              i: packed record
                   j: integer;
                   k: record end;
                   case integer of
                     0: (a: integer);
                     1,2,3: (b: array[char] of char; c: char);
                     3: ( d: record
                               case byte of
                                 10: (i: integer; );
                                 11: (y: byte);
                             end;
                 end;
            end;
    MyPointer: ^integer;
    MyEnum: (MyEnumm1, MyEnumm2 := 2, MyEnummy3);
    MySet: set of (MyEnummy4 := 4 , MyEnummy5);
    MyRange: 3..5;
    Name: integer; external name '$Name';
    Name: integer external name '$Name';
  examples for type:
    TCompareFunc = function(const Item1, Item2: T): Integer;
}
    if CurNode . Desc = ctnTypeSection then:
        // create type definition node
        ReadTypeNameAndDefinition
    else if CurNode . Desc = ctnConstSection then:
        // create const definition node
        CreateChildNode
        CurNode . Desc := ctnConstDefinition
        ReadConst
        CurNode . EndPos := CurPos . EndPos
        EndChildNode
    else:
        // create variable definition node
        CreateChildNode
        CurNode . Desc := ctnVarDefinition
        ReadNextAtom
        while CurPos . Flag = cafComma do:
            // end variable definition
            CurNode . EndPos := CurPos . StartPos
            EndChildNode
            // read next variable name
            ReadNextAtom
            AtomIsIdentifierSaveE ( 20180411194010 )
            // create variable definition node
            CreateChildNode
            CurNode . Desc := ctnVarDefinition
            ReadNextAtom
        if CurPos . Flag <> cafColon then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195408 , ':' )
        // read type
        ReadVariableType
    Result := true

function TPascalParserTool . KeyWordFuncClassSection : boolean:
    // change section in a class (public, private, protected, published, optional, required)
    var
        OldSubSection : TCodeTreeNodeDesc
        NewSection : TCodeTreeNodeDesc
        SectionStart : Integer
        IsStrict : boolean
    IsStrict := false
    SectionStart := CurPos . StartPos
    NewSection := ctnNone
    if UpAtomIs ( 'STRICT' ) then:
        IsStrict := true
        ReadNextAtom
    if UpAtomIs ( 'PUBLIC' ) then:
        NewSection := ctnClassPublic
    else if UpAtomIs ( 'PRIVATE' ) then:
        NewSection := ctnClassPrivate
    else if UpAtomIs ( 'PROTECTED' ) then:
        NewSection := ctnClassProtected
    else if UpAtomIs ( 'PUBLISHED' ) then:
        NewSection := ctnClassPublished
    else if UpAtomIs ( 'REQUIRED' ) then:
        NewSection := ctnClassRequired
    else if UpAtomIs ( 'OPTIONAL' ) then:
        NewSection := ctnClassOptional
    else:
        SaveRaiseStringExpectedButAtomFound ( 20170421195411 , 'public' )
    OldSubSection := ctnNone
    if CurNode . Desc in AllClassSubSections then:
        // end sub section
        OldSubSection := CurNode . Desc
        CurNode . EndPos := SectionStart
        EndChildNode
    // end last section
    CurNode . EndPos := SectionStart
    EndChildNode
    // start new section
    CreateChildNode
    CurNode . Desc := NewSection
    if IsStrict then:
        CurNode . SubDesc := ctnsHasStrictSpecifier
    CurNode . StartPos := SectionStart
    if ( OldSubSection <> ctnNone ) and ( Scanner . CompilerMode = cmOBJFPC ) and ( Scanner . Values . IsDefined ( 'VER2_4' ) ) then:
        // fpc 2.4.x did not reset sub section
        CreateChildNode
        CurNode . Desc := OldSubSection
    Result := true

function TPascalParserTool . KeyWordFuncClassConstSection : boolean:
    if CurNode . Desc in AllClassSubSections then:
        // end last sub section
        CurNode . EndPos := CurPos . StartPos
        EndChildNode
    // start new section
    CreateChildNode
    CurNode . Desc := ctnConstSection
    Result := true

function TPascalParserTool . KeyWordFuncClassTypeSection : boolean:
    if CurNode . Desc in AllClassSubSections then:
        // end last sub section
        CurNode . EndPos := CurPos . StartPos
        EndChildNode
    // start new section
    CreateChildNode
    CurNode . Desc := ctnTypeSection
    Result := true

function TPascalParserTool . KeyWordFuncClassVarSection : boolean:
    {
  var
  class var
  class threadvar
}
    if CurNode . Desc in AllClassSubSections then:
        // end last sub section
        CurNode . EndPos := CurPos . StartPos
        EndChildNode
    // start new section
    CreateChildNode
    if UpAtomIs ( 'CLASS' ) then:
        CurNode . Desc := ctnClassClassVar
        ReadNextAtom
    else:
        CurNode . Desc := ctnVarSection
    Result := true

function TPascalParserTool . KeyWordFuncClassClass : boolean:
    { parse
    class procedure
    class property
    class constructor
    class destructor
    class operator
    class var
    class threadvar
}
    Result := false
    ReadNextAtom
    if UpAtomIs ( 'PROCEDURE' ) or UpAtomIs ( 'FUNCTION' ) or UpAtomIs ( 'CONSTRUCTOR' ) or UpAtomIs ( 'DESTRUCTOR' ) or UpAtomIs ( 'OPERATOR' ) then:
        UndoReadNextAtom
        Result := KeyWordFuncClassMethod
    else if UpAtomIs ( 'PROPERTY' ) then:
        UndoReadNextAtom
        Result := KeyWordFuncClassProperty
    else if UpAtomIs ( 'VAR' ) or UpAtomIs ( 'THREADVAR' ) then:
        UndoReadNextAtom
        Result := KeyWordFuncClassVarSection
    else:
        SaveRaiseStringExpectedButAtomFound ( 20170421195413 , 'procedure' )

function TPascalParserTool . KeyWordFuncClassFinal : boolean:
    { parse
    final var
    final class var
}
    if CurNode . Desc in AllClassSubSections then:
        // end last sub section
        CurNode . EndPos := CurPos . StartPos
        EndChildNode
    // start new section
    CreateChildNode
    CurNode . Desc := ctnVarSection
    ReadNextAtom
    if UpAtomIs ( 'CLASS' ) then:
        CurNode . Desc := ctnClassClassVar
        ReadNextAtom
    if not UpAtomIs ( 'VAR' ) then:
        SaveRaiseStringExpectedButAtomFound ( 20170421195415 , 'var' )
    Result := true

function TPascalParserTool . KeyWordFuncClassMethod : boolean:
    { parse class method

 examples:
   procedure ProcName;  virtual; abstract;
   function FuncName(Parameter1: Type1; Parameter2: Type2): ResultType;
   constructor Create;
   destructor Destroy;  override;
   class function X: integer;
   static function X: uNameSpace.Storage.Folders.PItem;
   function Intf.Method = ImplementingMethodName;
   class operator Inc(Rec: TRec1): TRec1;
   class operator Initialize(var Rec: TRec1);
   class operator Finalize(var Rec: TRec1);
   class operator +(a,b:T):W; inline;

 proc specifiers without parameters:
   stdcall, virtual, abstract, dynamic, overload, override, cdecl, inline,
   rtlproc, noinline, noreturn

 proc specifiers with parameters:
   message <id or number>
   dispid <id>
   enumerator <id>
   compilerproc[:name]
   }
    var
        HasForwardModifier , IsGeneric , IsExternal : boolean
        ParseAttr : TParseProcHeadAttributes
    if ( CurNode . Desc in AllClassSubSections ) and ( CurNode . Parent . Desc in ( AllClassBaseSections + AllClassInterfaces ) ) then:
        CurNode . EndPos := CurPos . StartPos
        EndChildNode
    else if not ( CurNode . Desc in ( AllClassBaseSections + AllClassInterfaces ) ) then:
        //debugln(['TPascalParserTool.KeyWordFuncClassMethod ',CurNode.Parent.DescAsString,' ',CurNode.DescAsString]);
        SaveRaiseIdentExpectedButAtomFound ( 20170421195001 )

    HasForwardModifier := false
    ParseAttr := [ pphIsMethodDecl , pphCreateNodes ]
    // create class method node
    CreateChildNode
    CurNode . Desc := ctnProcedure
    if ( Scanner . CompilerMode = cmOBJFPC ) and UpAtomIs ( 'GENERIC' ) then:
        IsGeneric := true
        ReadNextAtom
    else:
        IsGeneric := false
    // read method keyword
    if UpAtomIs ( 'CLASS' ) or ( UpAtomIs ( 'STATIC' ) ) then:
        ReadNextAtom
        if ( not UpAtomIs ( 'PROCEDURE' ) ) and ( not UpAtomIs ( 'FUNCTION' ) ) and ( not UpAtomIs ( 'CONSTRUCTOR' ) ) and ( not UpAtomIs ( 'DESTRUCTOR' ) ) and ( not UpAtomIs ( 'OPERATOR' ) ) then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195417 , ctsProcedureOrFunctionOrConstructorOrDestructor )
    // read procedure head
    if UpAtomIs ( 'FUNCTION' ) then:
        Include ( ParseAttr , pphIsFunction )
    else if UpAtomIs ( 'OPERATOR' ) then:
        Include ( ParseAttr , pphIsOperator )
    // read name
    ReadNextAtom
    if ( CurPos . Flag <> cafWord ) and not ( pphIsOperator in ParseAttr ) then:
        AtomIsIdentifierE
    // create node for procedure head
    CreateChildNode
    CurNode . Desc := ctnProcedureHead
    CheckOperatorProc ( ParseAttr )
    ReadNextAtom
    if IsGeneric or ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) then:
        ReadGenericParamList ( IsGeneric , true )
    if ( CurPos . Flag <> cafPoint ) or ( pphIsOperator in ParseAttr ) then:
        // read rest
        IsExternal := false
        ReadTilProcedureHeadEnd ( ParseAttr , HasForwardModifier , IsExternal )
    else:
        // Method resolution clause (e.g. function Intf.Method = Method_Name)
        CurNode . Parent . Desc := ctnMethodMap
        // read Method name of interface
        ReadNextAtom
        AtomIsIdentifierSaveE ( 20180411194015 )
        //DebugLn(['TPascalParserTool.KeyWordFuncClassMethod ',GetAtom,' at ',CleanPosToStr(CurPos.StartPos,true)]);
        // read '='
        ReadNextAtomIsChar ( '=' )
        // read implementing method name
        ReadNextAtom
        AtomIsIdentifierSaveE ( 20180411194021 )
        ReadNextAtom
        if CurPos . Flag <> cafSemicolon then:
            UndoReadNextAtom
    // close procedure header
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    // close procedure / method map
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    Result := true

function TPascalParserTool . ReadParamList ( ExceptionOnError , Extract : boolean ; const Attr : TProcHeadAttributes ) : boolean:
    { parse parameter list

 examples:
   procedure P(Parameter1: Type1; Parameter2: Type2);
   procedure MacProcName(c: char; ...); external;
   procedure P(const [ref] Obj: TObject);
}
    var
        CloseBracket : char
        Node : TCodeTreeNode

    procedure ReadPrefixModifier:
        // read parameter prefix modifier
        if UpAtomIs ( 'VAR' ) or UpAtomIs ( 'CONST' ) or UpAtomIs ( 'CONSTREF' ) or ( UpAtomIs ( 'OUT' ) and ( cmsOut in Scanner . CompilerModeSwitches ) ) then:
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( phpWithVarModifiers in Attr , Attr )

    procedure ReadDefaultValue:
        // read =
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( [ phpWithDefaultValues , phpWithHasDefaultValues ] * Attr <> [ ] , Attr )
        ReadConstant ( ExceptionOnError , Extract and ( phpWithDefaultValues in Attr ) , Attr )
        if ( phpCreateNodes in Attr ) then:
            Node := CurNode
            Node . SubDesc := Node . SubDesc + ctnsHasDefaultValue
            Node := Node . PriorBrother
            while ( Node <> nil ) and ( Node . FirstChild = nil ) do:
                Node . SubDesc := Node . SubDesc + ctnsHasDefaultValue
                Node := Node . PriorBrother

    Result := false
    if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
        if CurPos . Flag = cafRoundBracketOpen then:
            CloseBracket := ')'
        else:
            CloseBracket := ']'
        if ( phpCreateNodes in Attr ) then:
            CreateChildNode
            CurNode . Desc := ctnParameterList
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( not ( phpWithoutBrackets in Attr ) , Attr )
            if ( CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose ] ) and ( Src [ CurPos . StartPos ] = CloseBracket ) then:
                // empty brackets: extract also the closing bracket.
                ExtractNextAtom ( not ( phpWithoutBrackets in Attr ) , Attr )
                if ( not ( phpWithoutBrackets in Attr ) ) and ( CloseBracket = ')' ) then:
                    // delete empty '()'
                    if not ( phpWithEmptyParamList in Attr ) then:
                        ExtractMemStream . Position := ExtractMemStream . Position - 2
                exit ( true )
    else:
        CloseBracket := #0
    if not ( CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose ] ) then:
        repeat:
            if AtomIs ( '...' ) then:
                // MacPas '...' VarArgs parameter
                if ( Scanner . CompilerMode <> cmMacPas ) then:
                    if ExceptionOnError then:
                        SaveRaiseIdentExpectedButAtomFound ( 20170421195004 )
                    else:
                        exit
                CreateChildNode
                CurNode . Desc := ctnVarArgs
                CurNode . EndPos := CurPos . EndPos
                EndChildNode
                ReadNextAtom
                // parse end of parameter list
                if ( CurPos . StartPos > SrcLen ) or ( Src [ CurPos . StartPos ] <> CloseBracket ) then:
                    if ExceptionOnError then:
                        SaveRaiseCharExpectedButAtomFound ( 20170421195421 , CloseBracket )
                    else:
                        exit
                break
            else:
                ReadPrefixModifier
                // read parameter name(s)
                repeat:
                    if ( CurPos . Flag = cafEdgedBracketOpen ) and AllowAttributes then:
                        ReadAttribute
                        ReadNextAtom
                        ReadPrefixModifier
                        // [Ref] const Param - attribute before modifier
                    if not AtomIsIdentifier then:
                        if ExceptionOnError then:
                            AtomIsIdentifierSaveE ( 20180411194026 )
                        exit
                    if ( phpCreateNodes in Attr ) then:
                        CreateChildNode
                        CurNode . Desc := ctnVarDefinition
                    if not Extract then:
                        ReadNextAtom
                    else:
                        ExtractNextAtom ( phpWithParameterNames in Attr , Attr )
                    if CurPos . Flag <> cafComma then:
                        break
                    else:
                        if ( phpCreateNodes in Attr ) then:
                            CurNode . EndPos := LastAtoms . GetPriorAtom . EndPos
                            EndChildNode
                        if not Extract then:
                            ReadNextAtom
                        else:
                            ExtractNextAtom ( not ( phpWithoutParamList in Attr ) , Attr )
                until false
                if CurPos . Flag = cafColon then:
                    // read parameter type
                    if not Extract then:
                        ReadNextAtom
                    else:
                        // extract the colon if parameter names and types are requested
                        ExtractNextAtom ( [ phpWithoutParamList , phpWithoutParamTypes , phpWithParameterNames ] * Attr = [ phpWithParameterNames ] , Attr )
                    if not ReadParamType ( ExceptionOnError , Extract , Attr ) then:
                        exit
                    if CurPos . Flag = cafEqual then:
                        // read default value
                        ReadDefaultValue
                else if ( CurPos . Flag in [ cafSemicolon , cafRoundBracketClose , cafEdgedBracketClose ] ) then:
                    // no type -> variant
                    if ( phpCreateNodes in Attr ) then:
                        CreateChildNode
                        CurNode . Desc := ctnVariantType
                        CurNode . EndPos := CurNode . StartPos
                        EndChildNode
                else:
                    RaiseCharExpectedButAtomFound ( 20170421195425 , ':' )
                if ( phpCreateNodes in Attr ) then:
                    CurNode . EndPos := CurPos . StartPos
                    EndChildNode
            // read next parameter
            if ( CurPos . StartPos > SrcLen ) then:
                if ExceptionOnError then:
                    SaveRaiseCharExpectedButAtomFound ( 20170421195427 , CloseBracket )
                else:
                    exit
            if ( CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose ] ) then:
                break
            if ( CurPos . Flag <> cafSemicolon ) then:
                if ExceptionOnError then:
                    SaveRaiseCharExpectedButAtomFound ( 20170421195432 , ';' )
                else:
                    exit
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( not ( phpWithoutParamList in Attr ) , Attr )
        until false
    if ( CloseBracket <> #0 ) then:
        if Src [ CurPos . StartPos ] <> CloseBracket then:
            if ExceptionOnError then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195435 , CloseBracket )
            else:
                exit
        if ( phpCreateNodes in Attr ) then:
            CurNode . EndPos := CurPos . EndPos
            EndChildNode
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( not ( phpWithoutBrackets in Attr ) , Attr )
    Result := true

function TPascalParserTool . ReadParamType ( ExceptionOnError , Extract : boolean ; const Attr : TProcHeadAttributes ) : boolean:
    // after reading, CurPos is the atom after the type
    // Examples:
    //   integer
    //   array of integer
    //   packed array of integer
    //   array of const
    //   file
    //   file of integer
    //   a<b>.c (only mode delphi)
    //   LongInt location 'd0'  (only m68k, powerpc)
    //   univ longint  (only macpas)
    var
        Copying : boolean
        IsPackedType : Boolean
        IsArrayType : Boolean
        IsFileType : Boolean
        NeedIdentifier : boolean

    procedure Next; inline:
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( Copying , Attr )

    Copying := [ phpWithoutParamList , phpWithoutParamTypes ] * Attr = [ ]
    Result := false
    if ( Scanner . CompilerMode = cmMacPas ) and UpAtomIs ( 'UNIV' ) then:
        ReadNextAtom
    if CurPos . Flag in AllCommonAtomWords then:
        NeedIdentifier := true
        IsPackedType := UpAtomIs ( 'PACKED' )
        if IsPackedType then:
            Next
        IsArrayType := UpAtomIs ( 'ARRAY' )
        if IsArrayType then:
            //DebugLn(['TPascalParserTool.ReadParamType is array ',MainFilename,' ',CleanPosToStr(curPos.StartPos)]);
            if ( phpCreateNodes in Attr ) then:
                CreateChildNode
                CurNode . Desc := ctnOpenArrayType
            Next
            if not UpAtomIs ( 'OF' ) then:
                if ExceptionOnError then:
                    SaveRaiseStringExpectedButAtomFound ( 20170421195440 , '"of"' )
                else:
                    exit
            Next
            if UpAtomIs ( 'CONST' ) then:
                if ( phpCreateNodes in Attr ) then:
                    CreateChildNode
                    CurNode . Desc := ctnOfConstType
                Next
                if ( phpCreateNodes in Attr ) then:
                    CurNode . EndPos := CurPos . EndPos
                    EndChildNode
                    // close ctnOpenArrayType
                    CurNode . EndPos := CurPos . EndPos
                    EndChildNode
                Result := true
                exit
        else if IsPackedType then:
            if ExceptionOnError then:
                SaveRaiseStringExpectedButAtomFound ( 20170421195440 , '"array"' )
            else:
                exit
        IsFileType := UpAtomIs ( 'FILE' )
        if IsFileType then:
            if ( phpCreateNodes in Attr ) then:
                CreateChildNode
                CurNode . Desc := ctnFileType
            Next
            if UpAtomIs ( 'OF' ) then:
                Next
            else:
                NeedIdentifier := false
        if NeedIdentifier and UpAtomIs ( 'SPECIALIZE' ) then:
            ReadTypeReference ( phpCreateNodes in Attr , Extract , Copying , Attr )
            NeedIdentifier := false
        if NeedIdentifier then:
            if not ( AtomIsIdentifier or Is_TypeOf_Start ) then:
                if ExceptionOnError then:
                    AtomIsIdentifierSaveE ( 20180411194035 )
                exit
            ReadTypeReference ( phpCreateNodes in Attr , Extract , Copying , Attr )
        if ( phpCreateNodes in Attr ) then:
            if IsFileType then:
                CurNode . EndPos := CurPos . StartPos
                EndChildNode
            if IsArrayType then:
                CurNode . EndPos := CurPos . StartPos
                EndChildNode
    else:
        if ExceptionOnError then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195442 , ctsIdentifier )
        else:
            exit
    if UpAtomIs ( 'LOCATION' ) and ( Scanner . Values . IsDefined ( 'CPUM68K' ) or Scanner . Values . IsDefined ( 'CPUPOWERPC' ) or Scanner . Values . IsDefined ( 'CPUPOWERPC64' ) ) then:
        // for example Domain: LongInt location 'd0'
        Next
        if not AtomIsStringConstant then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195444 , ctsStringConstant )
        Next
    Result := true

function TPascalParserTool . ReadTilProcedureHeadEnd ( ParseAttr : TParseProcHeadAttributes ; var HasForwardModifier , IsExternal : boolean ) : boolean:
    { parse parameter list, result type, of object, method specifiers

 examples:
   procedure ProcName;  virtual; abstract;
   function FuncName(Parameter1: Type1; Parameter2: Type2): ResultType;
   constructor Create;
   destructor Destroy;  override;
   class function X: integer;
   function QWidget_mouseGrabber(): QWidgetH; cdecl;
   procedure Intf.Method = ImplementingMethodName;
   function CommitUrlCacheEntry; // only Delphi
   procedure MacProcName(c: char; ...); external;
   operator + (dp1: TPoint; dp2: TPoint) dps: TPoint; inline;
   Add('Inc(Rec: TRec1): TRec1;
   generic function RandomFrom<T>(const AValues:array of T):T;

   Delphi mode:
   Function TPOSControler.Logout; // missing function type
   function SomeMethod: IDictionary<string, IDictionary<K, V>>; // generics

 proc specifiers without parameters:
   stdcall, virtual, abstract, dynamic, overload, override, cdecl, inline

 proc specifiers with parameters:
   message <id or number>;
   external;
   external <id>;
   external name <id> delayed;
   external name concat('','');
   external <id or number> name <id>;
   external <id or number> index <id>;
   [alias: <string constant>]
   [external name <string constant>]
   [internconst:in_const_round, external name 'FPC_ROUND'];
   dispid <id>;
   enumerator <id>
   compilerproc[:id]
}

    procedure RaiseKeyWordExampleExpected:
        SaveRaiseExceptionFmt ( 20170421195007 , ctsKeywordExampleExpectedButAtomFound , [ 'alias' , GetAtom ] )

    var
        IsSpecifier : boolean
        Attr : TProcHeadAttributes
        Specifiers : TKeyWordFunctionList
    //DebugLn('[TPascalParserTool.ReadTilProcedureHeadEnd] ',
    //'Method=',IsMethod,', Function=',IsFunction,', Type=',IsType);
    Result := true
    HasForwardModifier := false
    IsExternal := false

    if CurPos . Flag = cafRoundBracketOpen then:
        Attr := [ ]
        if pphCreateNodes in ParseAttr then:
            Include ( Attr , phpCreateNodes )
        ReadParamList ( true , false , Attr )

    if ( pphIsFunction in ParseAttr ) then:
        if ( pphIsOperator in ParseAttr ) and ( CurPos . Flag = cafWord ) then:
            // read operator result identifier
            // example: operator =()IsEqual:boolean;
            AtomIsIdentifierSaveE ( 20180411194044 )
            if ( pphCreateNodes in ParseAttr ) then:
                CreateChildNode
                CurNode . Desc := ctnVarDefinition
                CurNode . EndPos := CurPos . EndPos
                EndChildNode
            ReadNextAtom
        // read function result type
        if CurPos . Flag = cafColon then:
            ReadNextAtom
            ReadTypeReference ( pphCreateNodes in ParseAttr )
        else:
            if not ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195449 , ':' )
            else:
                // Delphi Mode
                if CurPos . Flag = cafEqual then:
                    // read interface alias
                    ReadNextAtom
                    AtomIsIdentifierSaveE ( 20180411194050 )
                    ReadNextAtom
    else if CurPos . Flag = cafColon then:
        SaveRaiseCharExpectedButAtomFound ( 20170421195451 , ';' )
    if UpAtomIs ( 'OF' ) then:
        // read 'of object'
        if not ( pphIsType in ParseAttr ) then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195455 , ';' )
        ReadNextAtom
        if not UpAtomIs ( 'OBJECT' ) then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195457 , '"object"' )
        ReadNextAtom
    else if UpAtomIs ( 'IS' ) then:
        if not ( pphIsType in ParseAttr ) then:
            SaveRaiseCharExpectedButAtomFound ( 20251119192819 , ';' )
        ReadNextAtom
        if not UpAtomIs ( 'NESTED' ) then:
            SaveRaiseStringExpectedButAtomFound ( 20251119192824 , 'nested' )
        ReadNextAtom

    // read procedures/method specifiers
    if CurPos . Flag = cafEND then:
        UndoReadNextAtom
        exit

    if ( CurPos . Flag = cafSemicolon ) then:
        if not ( pphIsAnonymousType in ParseAttr ) then:
            ReadNextAtom
        else:
            exit
    if ( CurPos . StartPos > SrcLen ) then:
        SaveRaiseException ( 20170421195010 , ctsSemicolonNotFound )
    if [ pphIsMethodDecl , pphIsMethodBody ] * ParseAttr <> [ ] then:
        Specifiers := IsKeyWordMethodSpecifier
    else if pphIsType in ParseAttr then:
        Specifiers := IsKeyWordProcedureTypeSpecifier
    else:
        Specifiers := IsKeyWordProcedureSpecifier
    repeat:
        if CurPos . StartPos <= SrcLen then:
            IsSpecifier := Specifiers . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos )
        else:
            IsSpecifier := false
        if not IsSpecifier then:
            // current atom does not belong to procedure/method declaration
            UndoReadNextAtom
            // unread unknown atom
            break
        // read specifier
        if UpAtomIs ( 'MESSAGE' ) or UpAtomIs ( 'DISPID' ) or UpAtomIs ( 'ENUMERATOR' ) or UpAtomIs ( 'DEPRECATED' ) then:
            ReadNextAtom
            if not ( CurPos . Flag in [ cafSemicolon , cafEqual , cafEND ] ) then:
                ReadConstant ( true , false , [ ] )
        else if UpAtomIs ( 'EXTERNAL' ) or UpAtomIs ( 'WEAKEXTERNAL' ) or UpAtomIs ( 'PUBLIC' ) then:
            HasForwardModifier := UpAtomIs ( 'EXTERNAL' ) or UpAtomIs ( 'WEAKEXTERNAL' )
            IsExternal := HasForwardModifier
            ReadNextAtom
            if CurPos . Flag <> cafSemicolon then:
                if not UpAtomIs ( 'NAME' ) then:
                    ReadConstant ( true , false , [ ] )
                if UpAtomIs ( 'NAME' ) or UpAtomIs ( 'INDEX' ) then:
                    ReadNextAtom
                    ReadConstant ( true , false , [ ] )
                if UpAtomIs ( 'DELAYED' ) then:
                    ReadNextAtom
        else if UpAtomIs ( 'ALIAS' ) then:
            if not ReadNextAtomIsChar ( ':' ) then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195502 , ':' )
            ReadNextAtom
            ReadConstant ( true , false , [ ] )
        else if UpAtomIs ( 'INTERNPROC' ) then:
            if not ReadNextAtomIsChar ( ':' ) then:
                SaveRaiseCharExpectedButAtomFound ( 20210616075400 , ':' )
            ReadNextAtom
            ReadConstant ( true , false , [ ] )
        else if UpAtomIs ( 'INTERRUPT' ) then:
            ReadNextAtom
        else if UpAtomIs ( 'SYSCALL' ) then:
            ReadNextAtom
            AtomIsIdentifierSaveE ( 20180411194054 )
            ReadNextAtom
        else if CurPos . Flag = cafEdgedBracketOpen then:
            if [ cmsPrefixedAttributes , cmsIgnoreAttributes ] * Scanner . CompilerModeSwitches <> [ ] then:
                // Delphi attribute
                UndoReadNextAtom
                break
            else:
                // FPC proc modifier []
                // [public,alias: 'alternative name']
                // modifier: internproc,internconst,external]
                repeat:
                    ReadNextAtom
                    if not ( CurPos . Flag in AllCommonAtomWords ) then:
                        SaveRaiseStringExpectedButAtomFound ( 20170421195504 , ctsKeyword )
                    if not IsKeyWordProcedureBracketSpecifier . DoIdentifier ( @ Src [ CurPos . StartPos ] ) then:
                        RaiseKeyWordExampleExpected
                    if UpAtomIs ( 'INTERNPROC' ) then:
                        HasForwardModifier := true

                    if UpAtomIs ( 'INTERNCONST' ) then:
                        ReadNextAtom
                        if AtomIsChar ( ':' ) then:
                            ReadNextAtom
                            AtomIsIdentifierSaveE ( 20180411194100 )
                            ReadNextAtom
                    else if UpAtomIs ( 'EXTERNAL' ) then:
                        HasForwardModifier := true
                        ReadNextAtom
                        if not ( CurPos . Flag in [ cafComma , cafEdgedBracketClose ] ) then:
                            if not UpAtomIs ( 'NAME' ) then:
                                ReadConstant ( true , false , [ ] )
                            if UpAtomIs ( 'NAME' ) or UpAtomIs ( 'INDEX' ) then:
                                ReadNextAtom
                                ReadConstant ( true , false , [ ] )
                    else:
                        ReadNextAtom
                    if CurPos . Flag in [ cafColon , cafEdgedBracketClose ] then:
                        break
                    if CurPos . Flag <> cafComma then:
                        SaveRaiseCharExpectedButAtomFound ( 20170421195506 , ']' )
                until false
                if CurPos . Flag = cafColon then:
                    ReadNextAtom
                    if ( not AtomIsStringConstant ) and ( not AtomIsIdentifier ) then:
                        SaveRaiseStringExpectedButAtomFound ( 20170421195508 , ctsStringConstant )
                    ReadConstant ( true , false , [ ] )
                if CurPos . Flag <> cafEdgedBracketClose then:
                    SaveRaiseCharExpectedButAtomFound ( 20170421195510 , ']' )
                ReadNextAtom
                if CurPos . Flag = cafEND then:
                    UndoReadNextAtom
                    exit
        else if UpAtomIs ( 'COMPILERPROC' ) then:
            ReadNextAtom
            if CurPos . Flag = cafColon then:
                // e.g. compilerproc:fpc_in_delete_x_y_z;
                ReadNextAtom
                AtomIsIdentifierSaveE ( 20180411194104 )
                ReadNextAtom
        else if UpAtomIs ( 'VARARGS' ) then:
            ReadNextAtom
            if UpAtomIs ( 'OF' ) then:
                CreateChildNode
                CurNode . Desc := ctnVarArgs
                ReadNextAtom
                ReadTypeReference ( true )
                EndChildNode
        else:
            // read specifier without parameters
            if UpAtomIs ( 'FORWARD' ) then:
                HasForwardModifier := true
            ReadNextAtom
            if CurPos . Flag = cafEND then:
                UndoReadNextAtom
                exit
        // check semicolon
        if CurPos . Flag = cafSemicolon then:
            if not ( pphIsAnonymousType in ParseAttr ) then:
                ReadNextAtom
            else:
                exit
        else:
            // Delphi/FPC allow procs without ending semicolon
    until false

function TPascalParserTool . ReadConstant ( ExceptionOnError , Extract : boolean ; const Attr : TProcHeadAttributes ) : boolean
(* ReadConstant is used to read type or value
  FPC allows for
    unitname.value_or_type
    class_or_struct.value_or_type
    unit.class_or_struct.value_or_type
    typecast(value)
    Expressions like: -value * value >> n
                      AnArray[n..m]
    ...
  and in some context also
    @TClass(nil).value   // not currently for type, but not sure of all cases

  In "var foo absolute ..."
  when "value" is a variable that can be referred too
    absolute TClass(value).foo
    FOR: var a: array [1..3] of TPoint;
    absolute b: integer absolute a[1].x;

*)

// after reading, the CurPos will be on the atom after the constant

procedure RaiseConstantExpected:
    if ExceptionOnError then:
        SaveRaiseStringExpectedButAtomFound ( 20170421195512 , ctsConstant )

procedure ReadPointAndMember:
    while CurPos . Flag = cafPoint do:
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( true , Attr )
        if AtomIsKeyWord and ( not IsKeyWordInConstAllowed . DoIdentifier ( @ Src [ CurPos . StartPos ] ) ) then:
            if ExceptionOnError then:
                SaveRaiseUnexpectedKeyWord ( 20170421195520 )
            else:
                exit
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( true , Attr )

function ReadIfExprPart : boolean:
    // reads the condition, then-part or else-part of an if-expression,
    // which can contain comparisons, e.g. a>b
    Result := false
    repeat:
        if not ReadConstant ( ExceptionOnError , Extract , Attr ) then:
            exit
        if ( CurPos . StartPos > SrcLen ) or not WordIsBooleanOperator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            break
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( true , Attr )
    until false
    Result := true

var
    BracketType : TCommonAtomFlag
    p : PChar
    first , IsNotOperator : Boolean
    ParserFlags : TPascalParserFlags
begin:
    Result := false
    repeat:
        // read unary operators
        repeat:
            if ( CurPos . StartPos > SrcLen ) then:
                RaiseConstantExpected
                exit
            p := @ Src [ CurPos . StartPos ]
            case p ^ of:
                '-' , '+' , '@':
                    if CurPos . EndPos - CurPos . StartPos <> 1 then:
                        break
                'n' , 'N':
                    if not UpAtomIs ( 'NOT' ) then:
                        break
                'i' , 'I':
                    if not UpAtomIs ( 'INHERITED' ) then:
                        break
                else:
                    break
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( true , Attr )
        until false
        // read operand
        if UpAtomIs ( 'IF' ) and AllowStatementExpressions then:
            // if-expression: if Cond then A else B
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( true , Attr )
            if not ReadIfExprPart then:
                exit
            if not UpAtomIs ( 'THEN' ) then:
                if ExceptionOnError then:
                    SaveRaiseStringExpectedButAtomFound ( 20260910190000 , 'then' )
                else:
                    exit
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( true , Attr )
            if not ReadIfExprPart then:
                exit
            if not UpAtomIs ( 'ELSE' ) then:
                if ExceptionOnError then:
                    SaveRaiseStringExpectedButAtomFound ( 20260910190001 , 'else' )
                else:
                    exit
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( true , Attr )
            if not ReadIfExprPart then:
                exit
            // lowest precedence: the else-part has read all following operators
            break
        else if UpAtomIs ( 'CASE' ) and AllowStatementExpressions then:
            // case-expression: case Expr of Label1, Label2..Label3: Value1; else Value2 end
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( true , Attr )
            if not ReadIfExprPart then:
                exit
            if not UpAtomIs ( 'OF' ) then:
                if ExceptionOnError then:
                    SaveRaiseStringExpectedButAtomFound ( 20260915120000 , 'of' )
                else:
                    exit
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( true , Attr )
            if UpAtomIs ( 'ELSE' ) or UpAtomIs ( 'OTHERWISE' ) or ( CurPos . Flag = cafEND ) then:
                // at least one branch needed
                if ExceptionOnError then:
                    SaveRaiseStringExpectedButAtomFound ( 20260915120001 , ctsConstant )
                else:
                    exit
            repeat:
                // read labels
                repeat:
                    if not ReadIfExprPart then:
                        exit
                    if AtomIs ( '..' ) then:
                        if not Extract then:
                            ReadNextAtom
                        else:
                            ExtractNextAtom ( true , Attr )
                        if not ReadIfExprPart then:
                            exit
                    if CurPos . Flag <> cafComma then:
                        break
                    if not Extract then:
                        ReadNextAtom
                    else:
                        ExtractNextAtom ( true , Attr )
                until false
                if CurPos . Flag <> cafColon then:
                    if ExceptionOnError then:
                        SaveRaiseCharExpectedButAtomFound ( 20260915120002 , ':' )
                    else:
                        exit
                if not Extract then:
                    ReadNextAtom
                else:
                    ExtractNextAtom ( true , Attr )
                // read value
                if not ReadIfExprPart then:
                    exit
                if CurPos . Flag = cafSemicolon then:
                    if not Extract then:
                        ReadNextAtom
                    else:
                        ExtractNextAtom ( true , Attr )
                else if not ( UpAtomIs ( 'ELSE' ) or UpAtomIs ( 'OTHERWISE' ) or ( CurPos . Flag = cafEND ) ) then:
                    if ExceptionOnError then:
                        SaveRaiseCharExpectedButAtomFound ( 20260915120003 , ';' )
                    else:
                        exit
            until UpAtomIs ( 'ELSE' ) or UpAtomIs ( 'OTHERWISE' ) or ( CurPos . Flag = cafEND )
            if UpAtomIs ( 'ELSE' ) or UpAtomIs ( 'OTHERWISE' ) then:
                if not Extract then:
                    ReadNextAtom
                else:
                    ExtractNextAtom ( true , Attr )
                if not ReadIfExprPart then:
                    exit
                if CurPos . Flag = cafSemicolon then:
                    if not Extract then:
                        ReadNextAtom
                    else:
                        ExtractNextAtom ( true , Attr )
            if CurPos . Flag <> cafEND then:
                if ExceptionOnError then:
                    SaveRaiseStringExpectedButAtomFound ( 20260915120004 , 'end' )
                else:
                    exit
            // operators can follow the end
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( true , Attr )
        else if Is_TypeOf_Start then:
            // type of operand, operators can follow
            if ExceptionOnError then:
                ParserFlags := [ ppDontCreateNodes ]
            else:
                ParserFlags := [ ppDontCreateNodes , ppDontRaiseExceptionOnError ]
            if not Read_TypeOf_Operand ( ParserFlags , Extract , true , Attr ) then:
                exit
        else if CurPos . Flag in AllCommonAtomWords then:
            // word (identifier or keyword)
            if AtomIsKeyWord and ( not IsKeyWordInConstAllowed . DoIdentifier ( @ Src [ CurPos . StartPos ] ) ) then:
                if ExceptionOnError then:
                    SaveRaiseUnexpectedKeyWord ( 20170421195516 )
                else:
                    exit
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( true , Attr )
            ReadPointAndMember
            if Result then:
                break
            first := True
            while ( ( CurPos . Flag = cafRoundBracketOpen ) and first ) or ( CurPos . Flag = cafEdgedBracketOpen ) do:
                first := False
                // type cast or constant array or built-in function
                BracketType := CurPos . Flag
                repeat:
                    if not Extract then:
                        ReadNextAtom
                    else:
                        ExtractNextAtom ( true , Attr )
                    if not ReadConstant ( ExceptionOnError , Extract , Attr ) then:
                        exit
                until CurPos . Flag <> cafComma
                if ( BracketType = cafRoundBracketOpen ) and ( CurPos . Flag <> cafRoundBracketClose ) then:
                    if ExceptionOnError then:
                        SaveRaiseCharExpectedButAtomFound ( 20170421195523 , ')' )
                    else:
                        exit
                if ( BracketType = cafEdgedBracketOpen ) and ( CurPos . Flag <> cafEdgedBracketClose ) then:
                    if ExceptionOnError then:
                        SaveRaiseCharExpectedButAtomFound ( 20170421195527 , ']' )
                    else:
                        exit
                if not Extract then:
                    ReadNextAtom
                else:
                    ExtractNextAtom ( true , Attr )
                ReadPointAndMember
                if Result then:
                    break
        else if AtomIsNumber or AtomIsStringConstant then:
            // number or '...' or #...
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( true , Attr )
        else:
            if CurPos . Flag = cafRoundBracketOpen then:
                // open bracket + ? + close bracket
                if not Extract then:
                    ReadNextAtom
                else:
                    ExtractNextAtom ( true , Attr )
                if not ReadConstant ( ExceptionOnError , Extract , Attr ) then:
                    exit
                if ( CurPos . Flag <> cafRoundBracketClose ) then:
                    if ExceptionOnError then:
                        SaveRaiseCharExpectedButAtomFound ( 20170421195529 , ')' )
                    else:
                        exit
                if not Extract then:
                    ReadNextAtom
                else:
                    ExtractNextAtom ( true , Attr )
                ReadPointAndMember
                if Result then:
                    break
            else if CurPos . Flag = cafEdgedBracketOpen then:
                // open bracket + ? + close bracket
                if not Extract then:
                    ReadNextAtom
                else:
                    ExtractNextAtom ( true , Attr )
                repeat:
                    if ( CurPos . Flag = cafEdgedBracketClose ) then:
                        break
                    // read
                    if not ReadConstant ( ExceptionOnError , Extract , Attr ) then:
                        exit
                    if ( CurPos . Flag = cafComma ) or AtomIs ( '..' ) then:
                        // continue
                        if not Extract then:
                            ReadNextAtom
                        else:
                            ExtractNextAtom ( true , Attr )
                    else if ( CurPos . Flag <> cafEdgedBracketClose ) then:
                        if ExceptionOnError then:
                            SaveRaiseCharExpectedButAtomFound ( 20170421195532 , ']' )
                        else:
                            exit
                until false
                if not Extract then:
                    ReadNextAtom
                else:
                    ExtractNextAtom ( true , Attr )
            else:
                // syntax error
                RaiseConstantExpected
                exit
        if CurPos . StartPos > SrcLen then:
            break
        if not WordIsTermOperator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            // not an operator
            break
        // operator => read further
        IsNotOperator := UpAtomIs ( 'NOT' )
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( true , Attr )
        if IsNotOperator and UpAtomIs ( 'IN' ) then:
            // "not in"
            if not Extract then:
                ReadNextAtom
            else:
                ExtractNextAtom ( true , Attr )
    until false
    Result := true

function TPascalParserTool . ReadUsesSection ( ExceptionOnError : boolean ) : boolean:
    { parse uses section

  examples:
    uses name1, name2 in '', name3.dot;
}
    var
        IsUses : Boolean
        LastUnitNode : TCodeTreeNode
    Result := false
    IsUses := CurNode . Desc = ctnUsesSection
    if ( not IsUses ) and ( CurNode . Desc <> ctnContainsSection ) then:
        CreateChildNode
        CurNode . Desc := ctnUsesSection
        IsUses := true
    if IsUses then:
        if ord ( ScannedRange ) < ord ( lsrMainUsesSectionStart ) then:
            ScannedRange := lsrMainUsesSectionStart
        else if ord ( ScannedRange ) < ord ( lsrImplementationUsesSectionStart ) then:
            ScannedRange := lsrImplementationUsesSectionStart
        if ord ( ScanTill ) <= ord ( ScannedRange ) then:
            exit
    repeat:
        ReadNextAtom
        // read name
        if CurPos . Flag = cafSemicolon then:
            break
        AtomIsIdentifierSaveE ( 20180411194109 )
        CreateChildNode
        CurNode . Desc := ctnUseUnit
        repeat:
            CurNode . EndPos := CurPos . EndPos
            CreateChildNode
            LastUnitNode := CurNode
            CurNode . Desc := ctnUseUnitClearName
            CurNode . EndPos := CurPos . EndPos
            EndChildNode
            ReadNextAtom
            if CurPos . Flag <> cafPoint then:
                break
            LastUnitNode . Desc := ctnUseUnitNamespace
            HasNameSpaces := true
            ReadNextAtom
            AtomIsIdentifierSaveE ( 20180411194112 )
        until false
        if UpAtomIs ( 'IN' ) then:
            ReadNextAtom
            if not AtomIsStringConstant then:
                if ExceptionOnError then:
                    SaveRaiseStringExpectedButAtomFound ( 20170421195535 , ctsStringConstant )
                else:
                    exit
            CurNode . EndPos := CurPos . EndPos
            ReadNextAtom
        EndChildNode
        if CurPos . Flag = cafSemicolon then:
            break
        if CurPos . Flag <> cafComma then:
            if ExceptionOnError then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195538 , ';' )
            else:
                exit
    until ( CurPos . StartPos > SrcLen )
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    Result := true

    if IsUses then:
        if ScannedRange = lsrMainUsesSectionStart then:
            ScannedRange := lsrMainUsesSectionEnd
        else if ScannedRange = lsrImplementationUsesSectionStart then:
            ScannedRange := lsrImplementationUsesSectionEnd
        if ord ( ScanTill ) <= ord ( ScannedRange ) then:
            exit

    ReadNextAtom

function TPascalParserTool . ReadRequiresSection ( ExceptionOnError : boolean ) : boolean:
    { parse requires section

  examples:
    requires name1, name2, name3;
}
    Result := false
    CreateChildNode
    CurNode . Desc := ctnRequiresSection
    repeat:
        ReadNextAtom
        // read name
        if CurPos . Flag = cafSemicolon then:
            break
        AtomIsIdentifierSaveE ( 20180411194121 )
        ReadNextAtom
        if CurPos . Flag = cafSemicolon then:
            break
        if CurPos . Flag <> cafComma then:
            if ExceptionOnError then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195540 , ';' )
            else:
                exit
    until ( CurPos . StartPos > SrcLen )
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    ReadNextAtom
    Result := true

function TPascalParserTool . ReadContainsSection ( ExceptionOnError : boolean ) : boolean:
    { parse contains section
  The uses section of a Delphi package

  examples:
    contains name1, name2 in '', name3;
}
    CreateChildNode
    CurNode . Desc := ctnContainsSection
    Result := ReadUsesSection ( ExceptionOnError )

function TPascalParserTool . ReadSubRange ( ExceptionOnError : boolean ) : boolean:
    { parse subrange till ',' ';' ':' ']' or ')'

  examples:
    number..number
    identifier
    Low(identifier)..High(identifier)
    Pred(identifier)..Succ(identifier)
}
    var
        RangeOpFound : boolean
    RangeOpFound := false
    repeat:
        if CurPos . Flag in [ cafSemicolon , cafColon , cafComma , cafRoundBracketClose , cafEdgedBracketClose ] then:
            break
        if CurPos . StartPos > SrcLen then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195543 , ';' )
        if AtomIs ( '..' ) then:
            if RangeOpFound then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195545 , ';' )
            RangeOpFound := true
        else if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
            ReadTilBracketClose ( ExceptionOnError )
        ReadNextAtom
    until false
    Result := true

function TPascalParserTool . ReadTilBracketCloseOrUnexpected ( ExceptionOnNotFound : boolean ; Flags : TSkipBracketChecks ) : boolean:
    { Cursor must be on round/edged bracket open
  After parsing cursor will be on closing bracket or on the unexpected atom
}
    type
        TStackItemType = ( siNone , siRoundBracketOpen , siEdgedBracketOpen , siRecord , siCaseExpr , siTryExpr )
        TStackItem = record:
            Typ : TStackItemType
            StartPos : integer
        PStackItem = ^ TStackItem
    var
        Stack : array [ 0 .. 16 ] of TStackItem
        ExtStack : PStackItem
        ExtStackCapacity : integer
        Ptr : integer
        Top : TStackItemType
        p : PChar

    procedure Push ( Item : TStackItemType ):
        var
            p : Integer
        inc ( Ptr )
        if Ptr <= High ( Stack ) then:
            Stack [ Ptr ] . Typ := Item
            Stack [ Ptr ] . StartPos := CurPos . StartPos
        else:
            // need ExStack
            if ( ExtStack = nil ) then:
                ExtStackCapacity := 10
                GetMem ( ExtStack , SizeOf ( TStackItem ) * ExtStackCapacity )
            else:
                ExtStackCapacity := ExtStackCapacity * 2
                ReAllocMem ( ExtStack , SizeOf ( TStackItem ) * ExtStackCapacity )
            p := Ptr - High ( Stack ) - 1
            ExtStack [ p ] . Typ := Item
            ExtStack [ p ] . StartPos := CurPos . StartPos
        Top := Item

    procedure Pop:
        dec ( Ptr )
        if Ptr < 0 then:
            Top := siNone
        else if Ptr <= High ( Stack ) then:
            Top := Stack [ Ptr ] . Typ
        else:
            Top := ExtStack [ Ptr - High ( Stack ) - 1 ] . Typ

    function GetTopPos : integer:
        if Ptr < 0 then:
            Result := 0
        else if Ptr <= High ( Stack ) then:
            Result := Stack [ Ptr ] . StartPos
        else:
            Result := ExtStack [ Ptr - High ( Stack ) - 1 ] . StartPos

    procedure Unexpected:
        var
            p : LongInt
            Msg : String
            f : String
        ReadTilBracketCloseOrUnexpected := false
        if not ExceptionOnNotFound then:
            exit
        // the unexpected keyword is wrong, but probably the closing bracket is
        // missing and the method has read too far
        p := GetTopPos
        CleanPosToCaret ( p , ErrorNicePosition )
        case Top of:
            siNone:
                Msg := crsClosingBracketNotFound
            siRoundBracketOpen:
                Msg := crsBracketNotFound
            siEdgedBracketOpen:
                Msg := crsBracketNotFound2
            siRecord:
                Msg := crsRecordEndNotFound
            siCaseExpr , siTryExpr:
                Msg := crsClosingBracketNotFound
        if CurPos . StartPos <= SrcLen then:
            if ErrorNicePosition . Code <> nil then:
                f := ErrorNicePosition . Code . Filename
            else:
                f := ''
            Msg := Format ( crsFoundUnexpectedAt , [ Msg , GetAtom , CleanPosToRelativeStr ( CurPos . StartPos , f ) ] )
        SaveRaiseException ( 20170421195014 , Msg , not CleanPosToCaret ( p , ErrorNicePosition ) )

    Result := true
    Ptr := - 1
    ExtStack := nil
    if CurPos . Flag = cafRoundBracketOpen then:
        Push ( siRoundBracketOpen )
    else if CurPos . Flag = cafEdgedBracketOpen then:
        Push ( siEdgedBracketOpen )
    else:
        SaveRaiseBracketOpenExpectedButAtomFound ( 20170421195017 )
    try:
        repeat:
            ReadNextAtom
            //debugln(['TPascalParserTool.ReadTilBracketCloseOrUnexpected ',GetAtom]);
            case CurPos . Flag of:

                cafNone:
                    if CurPos . StartPos > SrcLen then:
                        Unexpected

                cafSemicolon:
                    if ( sbcStopOnSemicolon in Flags ) and not ( Top in [ siCaseExpr , siTryExpr ] ) then:
                        Unexpected

                cafRoundBracketOpen:
                    Push ( siRoundBracketOpen )

                cafRoundBracketClose:
                    // a case without end is a variant record, e.g. (case b: byte of 0: (c: word))
                    while Top = siCaseExpr do:
                        Pop
                    if Top = siRoundBracketOpen then:
                        if Ptr = 0 then:
                            exit ( true )
                        Pop
                    else:
                        Unexpected

                cafEdgedBracketOpen:
                    Push ( siEdgedBracketOpen )

                cafEdgedBracketClose:
                    while Top = siCaseExpr do:
                        Pop
                    if Top = siEdgedBracketOpen then:
                        if Ptr = 0 then:
                            exit ( true )
                        Pop
                    else:
                        Unexpected

                cafWord:
                    p := @ Src [ CurPos . StartPos ]
                    case UpChars [ p ^ ] of:
                        'A':
                            case UpChars [ p [ 1 ] ] of:
                                'S':
                                    if UpAtomIs ( 'ASM' ) then:
                                        Unexpected
                        'B':
                            case UpChars [ p [ 1 ] ] of:
                                'E':
                                    if UpAtomIs ( 'BEGIN' ) then:
                                        Unexpected
                        'C':
                            case UpChars [ p [ 1 ] ] of:
                                'A':
                                    if UpAtomIs ( 'CASE' ) and AllowStatementExpressions and ( Top in [ siRoundBracketOpen , siEdgedBracketOpen , siCaseExpr , siTryExpr ] ) then:
                                        // case-expression, e.g. (case a of 1: b; else c end)
                                        Push ( siCaseExpr )
                                'O':
                                    if UpAtomIs ( 'CONST' ) then:
                                        Unexpected
                        'D':
                            case UpChars [ p [ 1 ] ] of:
                                'O':
                                    // on-branch of a try-except-expression: on E: T do Value
                                    if UpAtomIs ( 'DO' ) and ( Top <> siTryExpr ) then:
                                        Unexpected
                        'E':
                            if UpAtomIs ( 'END' ) then:
                                if Top in [ siRecord , siCaseExpr , siTryExpr ] then:
                                    Pop
                                else:
                                    Unexpected
                        'I':
                            case UpChars [ p [ 1 ] ] of:
                                'N':
                                    case UpChars [ p [ 2 ] ] of:
                                        'I':
                                            if UpAtomIs ( 'INITIALIZATION' ) then:
                                                Unexpected
                                        'T':
                                            if UpAtomIs ( 'INTERFACE' ) then:
                                                Unexpected
                                'M':
                                    if UpAtomIs ( 'IMPLEMENTATION' ) then:
                                        Unexpected
                        'F':
                            case UpChars [ p [ 1 ] ] of:
                                'I':
                                    if UpAtomIs ( 'FINALIZATION' ) or UpAtomIs ( 'FINALLY' ) then:
                                        Unexpected
                                'O':
                                    if UpAtomIs ( 'FOR' ) then:
                                        Unexpected
                        'L':
                            case UpChars [ p [ 1 ] ] of:
                                'A':
                                    if UpAtomIs ( 'LABEL' ) then:
                                        Unexpected
                        'P':
                            case UpChars [ p [ 1 ] ] of:
                                'U':
                                    case UpChars [ p [ 2 ] ] of:
                                        'B':
                                            if UpAtomIs ( 'PUBLIC' ) or UpAtomIs ( 'PUBLISHED' ) then:
                                                Unexpected
                                'R':
                                    case UpChars [ p [ 2 ] ] of:
                                        'I':
                                            if UpAtomIs ( 'PRIVATE' ) then:
                                                Unexpected
                                        'O':
                                            if UpAtomIs ( 'PROTECTED' ) then:
                                                Unexpected
                        'R':
                            case UpChars [ p [ 1 ] ] of:
                                'E':
                                    case UpChars [ p [ 2 ] ] of:
                                        'C':
                                            if UpAtomIs ( 'RECORD' ) then:
                                                if sbcStopOnRecord in Flags then:
                                                    Unexpected
                                                else:
                                                    Push ( siRecord )
                                        'P':
                                            if UpAtomIs ( 'REPEAT' ) then:
                                                Unexpected
                                        'S':
                                            if UpAtomIs ( 'RESOURCESTRING' ) then:
                                                Unexpected
                        'T':
                            case UpChars [ p [ 1 ] ] of:
                                'R':
                                    if UpAtomIs ( 'TRY' ) then:
                                        if AllowStatementExpressions and ( Top in [ siRoundBracketOpen , siEdgedBracketOpen , siCaseExpr , siTryExpr ] ) then:
                                            // try-except-expression, e.g. (try a except on E: T do b; else c end)
                                            Push ( siTryExpr )
                                        else:
                                            Unexpected
                        'V':
                            case UpChars [ p [ 1 ] ] of:
                                'A':
                                    if UpAtomIs ( 'VAR' ) then:
                                        Unexpected
                        'W':
                            case UpChars [ p [ 1 ] ] of:
                                'H':
                                    if UpAtomIs ( 'WHILE' ) then:
                                        Unexpected
        until false
    finally:
        if ExtStack <> nil then:
            FreeMem ( ExtStack )

function TPascalParserTool . KeyWordFuncClassProperty : boolean:
    { parse class/object property

 examples:
   property Visible;
   property Count: integer;
   property Color: TColor read FColor write SetColor;
   property Items[Index1, Index2: integer]: integer read GetItems; default;
   property X: integer index 1 read GetCoords write SetCoords stored IsStored; deprecated;
   property Col8: ICol8 read FCol8 write FCol8 implements ICol8, IColor;
   property Value: Integer read FCurrent; enumerator Current;
   property Visible: WordBool readonly dispid 401; experimental; platform;

   property specifiers before semicolon:
     index <id or number>, read <id>, write <id>, stored <id>, default <constant>,
     implements <id>[,<id>...], nodefault
   for dispinterfaces:
     dispid <number>, readonly, writeonly
   property modifiers after semicolon:
     default, deprecated, enumerator <id>
}

    procedure RaiseSemicolonAfterPropSpecMissing ( const s : string ):
        SaveRaiseExceptionFmt ( 20170421195020 , ctsSemicolonAfterPropSpecMissing , [ s , GetAtom ] )

    var
        p : Integer
    if ( CurNode . Desc in AllClassSubSections ) and ( CurNode . Parent . Desc in AllClassBaseSections ) then:
        CurNode . EndPos := CurPos . StartPos
        EndChildNode
    else if not ( CurNode . Desc in ( AllClassBaseSections + AllClassInterfaces ) ) then:
        SaveRaiseIdentExpectedButAtomFound ( 20170421195024 )
    // create class method node
    CreateChildNode
    CurNode . Desc := ctnProperty
    // read property Name
    if UpAtomIs ( 'CLASS' ) then:
        ReadNextAtom
        if not UpAtomIs ( 'PROPERTY' ) then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195547 , 'property' )
    ReadNextAtom
    AtomIsIdentifierSaveE ( 20180411194128 )
    ReadNextAtom
    if CurPos . Flag = cafEdgedBracketOpen then:
        // read parameter list
        ReadTilBracketClose ( true )
        ReadNextAtom
    if ( CurPos . Flag = cafColon ) then:
        ReadNextAtom
    if ( CurPos . Flag = cafWord ) and not IsIncomplePartAndWordIsPropSpec then:
        ReadTypeReference ( True )
    while ( CurPos . StartPos <= SrcLen ) do:
        case CurPos . Flag of:
            cafSemicolon:
                break
            cafEnd:
                break
            cafWord:
                if WordIsPropertyEnd then:
                    break
        ReadNextAtom
    if CurPos . Flag = cafSemicolon then:
        // read modifiers
        ReadNextAtom
        if UpAtomIs ( 'DEFAULT' ) then:
            ReadNextAtom
            if CurPos . Flag <> cafSemicolon then:
                RaiseSemicolonAfterPropSpecMissing ( 'default' )
        else if UpAtomIs ( 'NODEFAULT' ) then:
            ReadNextAtom
            if CurPos . Flag <> cafSemicolon then:
                RaiseSemicolonAfterPropSpecMissing ( 'nodefault' )
        else if UpAtomIs ( 'ENUMERATOR' ) then:
            ReadNextAtom
            AtomIsIdentifierSaveE ( 20180411194135 )
            ReadNextAtom
            if CurPos . Flag <> cafSemicolon then:
                RaiseSemicolonAfterPropSpecMissing ( 'enumerator' )
        else:
            UndoReadNextAtom

        if CurPos . Flag = cafSemicolon then:
            ReadNextAtom
            p := CurPos . StartPos
            ReadHintModifiers ( true )
            if p = CurPos . StartPos then:
                UndoReadNextAtom

    else:
        UndoReadNextAtom
    // close property
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    Result := true

function TPascalParserTool . DoAtom : boolean:
    var
        c : Char
    //DebugLn('[TPascalParserTool.DoAtom] A "',GetAtom,'" ',CurKeyWordFuncList.Name);
    if ( CurPos . StartPos <= SrcLen ) and ( CurPos . EndPos > CurPos . StartPos ) then:
        c := Src [ CurPos . StartPos ]
        if IsIdentStartChar [ c ] then:
            Result := KeyWordFuncList . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos )
        else if c = '[' then:
            if AllowAttributes then:
                ReadAttribute
                Result := true
            else:
                Result := ReadTilBracketClose ( true )
        else if c = '(' then:
            Result := ReadTilBracketClose ( true )
        else:
            Result := true
    else:
        Result := false

function TPascalParserTool . KeyWordFuncSectionInvalid : boolean:
    RaiseUnexpectedSectionKeyWord ( 20171119224450 )
    Result := false

function TPascalParserTool . KeyWordFuncSectionImplementation : boolean:
    // parse section keywords (interface, implementation, ...)
    Result := false
    if not ( CurSection in [ ctnInterface , ctnUnit , ctnLibrary , ctnPackage ] ) then:
        RaiseUnexpectedSectionKeyWord ( 20171119224454 )
    // close section node
    CurNode . EndPos := CurPos . StartPos
    EndChildNode
    // start implementation section node
    CreateChildNode
    CurNode . Desc := ctnImplementation
    CurSection := ctnImplementation

    ScannedRange := lsrImplementationStart
    if ord ( ScanTill ) <= ord ( ScannedRange ) then:
        exit

    ReadNextAtom

    if UpAtomIs ( 'USES' ) then:
        ReadUsesSection ( true )
        if CurPos . Flag <> cafSemicolon then:
            UndoReadNextAtom
        if ord ( ScanTill ) <= ord ( ScannedRange ) then:
            exit
    else:
        UndoReadNextAtom
    ScannedRange := lsrImplementationUsesSectionEnd
    if ord ( ScanTill ) <= ord ( ScannedRange ) then:
        exit

    Result := true

function TPascalParserTool . KeyWordFuncSectionInitFinalization : boolean:
    Result := false
    //debugln(['TPascalParserTool.KeyWordFuncSectionInitFinalization ',GetAtom]);
    if UpAtomIs ( 'INITIALIZATION' ) then:
        if ( not CurSection in [ ctnInterface , ctnImplementation , ctnUnit , ctnLibrary , ctnPackage ] ) then:
            RaiseUnexpectedSectionKeyWord ( 20171119224459 )
    if UpAtomIs ( 'FINALIZATION' ) then:
        if ( not CurSection in [ ctnInterface , ctnImplementation , ctnInitialization , ctnUnit , ctnLibrary , ctnPackage ] ) then:
            RaiseUnexpectedSectionKeyWord ( 20171119224502 )
    // close section node
    CurNode . EndPos := CurPos . StartPos
    EndChildNode
    // start initialization / finalization section node
    CreateChildNode
    if UpAtomIs ( 'INITIALIZATION' ) then:
        CurNode . Desc := ctnInitialization
        ScannedRange := lsrInitializationStart
    else:
        CurNode . Desc := ctnFinalization
        ScannedRange := lsrFinalizationStart
    CurSection := CurNode . Desc
    //debugln(['TPascalParserTool.KeyWordFuncSectionInitFinalization ScanRange ',ScanTill,' ',ScannedRange,' ',GetAtom]);
    if ord ( ScanTill ) <= ord ( ScannedRange ) then:
        exit

    repeat:
        ReadNextAtom
        if ( CurPos . StartPos > SrcLen ) then:
            break
        if CurPos . Flag = cafEND then:
            Result := KeyWordFuncEndPoint
            break
        else if ( CurSection = ctnInitialization ) and UpAtomIs ( 'FINALIZATION' ) then:
            CurNode . EndPos := CurPos . EndPos
            EndChildNode
            CreateChildNode
            CurNode . Desc := ctnFinalization
            CurSection := CurNode . Desc
            ScannedRange := lsrFinalizationStart
            if ord ( ScanTill ) <= ord ( ScannedRange ) then:
                exit
        else if BlockStatementStartKeyWordFuncList . DoIdentifier ( @ Src [ CurPos . StartPos ] ) then:
            if not ReadTilBlockEnd ( false , true ) then:
                SaveRaiseEndOfSourceExpected ( 20170421195551 )
        else if UpAtomIs ( 'WITH' ) then:
            ReadWithStatement ( true , true )
    until false
    //debugln(['TPascalParserTool.KeyWordFuncSectionInitFinalization END ',GetAtom]);
    Result := true

function TPascalParserTool . KeyWordFuncEndPoint : boolean:
    // keyword 'end' or '.'  (source end.)
    var
        LastNodeEnd : integer
    if CurPos . Flag = cafPoint then:
        if not LastUpAtomIs ( 0 , 'END' ) then:
            SaveRaiseIllegalQualifier ( 20170421195554 )
        UndoReadNextAtom
        if CurNode . Desc in [ ctnInterface ] then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195557 , '"implementation"' )
        if not ( CurNode . Desc in [ ctnImplementation , ctnInitialization , ctnFinalization , ctnProgram , ctnLibrary ] ) then:
            ReadNextAtom
            SaveRaiseException ( 20170421195029 , ctsUnexpectedEndOfSource + ' 1' )
    else if CurPos . Flag = cafEND then:
        if LastAtomIs ( 0 , '@' ) then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195559 , ctsIdentifier )
        if LastAtomIs ( 0 , '@@' ) then:
            // for Delphi compatibility @@end is allowed
            Result := true
            exit
    else:
        SaveRaiseException ( 20170421195032 , '[TPascalParserTool.KeyWordFuncEndPoint] internal error' )
    // the 'end' is not part of the initialization/main-begin block
    CurNode . EndPos := CurPos . StartPos
    LastNodeEnd := CurNode . EndPos
    // end section (ctnBeginBlock, ctnInitialization, ...)
    EndChildNode
    CreateChildNode
    CurNode . Desc := ctnEndPoint
    CurNode . StartPos := LastNodeEnd
    ReadNextAtom
    if CurPos . Flag <> cafPoint then:
        SaveRaiseCharExpectedButAtomFound ( 20170421195601 , '.' )
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    CurSection := ctnNone
    ScannedRange := lsrEnd
    Result := true

function TPascalParserTool . KeyWordFuncProc : boolean:
    // procedure, function, constructor, destructor, operator
    // class function/procedure
    // generic function/procedure
    var
        HasForwardModifier , IsClassProc , IsExternal : boolean
        ProcNode : TCodeTreeNode
        ParseAttr : TParseProcHeadAttributes
        StartPos : Integer
    ParseAttr := [ pphCreateNodes ]
    StartPos := CurPos . StartPos
    if ( Scanner . CompilerMode = cmOBJFPC ) and UpAtomIs ( 'GENERIC' ) then:
        Include ( ParseAttr , pphIsGeneric )
        ReadNextAtom
    if UpAtomIs ( 'CLASS' ) then:
        if not ( CurSection in [ ctnImplementation ] + AllSourceTypes ) then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195603 , ctsIdentifier )
        ReadNextAtom
        if UpAtomIs ( 'PROCEDURE' ) or UpAtomIs ( 'FUNCTION' ) or UpAtomIs ( 'CONSTRUCTOR' ) or UpAtomIs ( 'DESTRUCTOR' ) or UpAtomIs ( 'OPERATOR' ) then:
            IsClassProc := true
        else:
            SaveRaiseStringExpectedButAtomFound ( 20170421195605 , ctsProcedureOrFunctionOrConstructorOrDestructor )
    else:
        IsClassProc := false

    // create node for procedure
    CreateChildNode
    CurNode . StartPos := StartPos
    ProcNode := CurNode
    ProcNode . Desc := ctnProcedure

    if IsClassProc then:
    // todo: store

    if CurSection = ctnInterface then:
        ProcNode . SubDesc := ctnsForwardDeclaration
    if UpAtomIs ( 'FUNCTION' ) then:
        Include ( ParseAttr , pphIsFunction )
    else if UpAtomIs ( 'OPERATOR' ) then:
        Include ( ParseAttr , pphIsOperator )
    ReadNextAtom
    // read first atom of head (= name/operator + parameterlist + resulttype;)
    // create node for procedure head
    CreateChildNode
    CurNode . Desc := ctnProcedureHead
    CheckOperatorProc ( ParseAttr )
    ReadNextAtom
    ReadGenericParamList ( false , true )
    if ( CurSection <> ctnInterface ) then:
        while ( CurPos . Flag = cafPoint ) do:
            // read procedure name of a class method (the name after the . )
            Include ( ParseAttr , pphIsMethodBody )
            ReadNextAtom
            CheckOperatorProc ( ParseAttr )
            ReadNextAtom
            ReadGenericParamList ( false , true )
    // read rest of procedure head
    HasForwardModifier := false
    IsExternal := false
    ReadTilProcedureHeadEnd ( ParseAttr , HasForwardModifier , IsExternal )
    if HasForwardModifier then:
        ProcNode . SubDesc := ctnsForwardDeclaration
    if IsExternal then:
        ProcNode . SubDesc := ProcNode . SubDesc or ctnsIsExternal
    // close head
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    if ( ( ProcNode . SubDesc and ctnsForwardDeclaration ) > 0 ) then:
        // close method
        CurNode . EndPos := CurPos . EndPos
        EndChildNode
    Result := true

function TPascalParserTool . ReadTilBlockEnd ( StopOnBlockMiddlePart , CreateNodes : boolean ) : boolean:
    // after reading cursor will be on the atom ending the block (e.g. 'end', 'until', ';')
    var
        BlockType : TEndBlockType
        TryType : TTryType
        BlockStartPos : integer
        Desc : TCodeTreeNodeDesc
        IfType : TIfType

    procedure SaveRaiseExceptionWithBlockStartHint ( const AMessage : string ):
        var
            CaretXY : TCodeXYPosition
        if ( CleanPosToCaret ( BlockStartPos , CaretXY ) ) and ( CaretXY . Code <> nil ) then:
            if CaretXY . Code = TCodeBuffer ( Scanner . MainCode ) then:
                SaveRaiseException ( 20170421195037 , AMessage + ctsPointStartAt + '(' + IntToStr ( CaretXY . Y ) + ',' + IntToStr ( CaretXY . X ) + ')' )
            else:
                SaveRaiseException ( 20170421195040 , AMessage + ctsPointStartAt + TCodeBuffer ( CaretXY . Code ) . Filename + '(' + IntToStr ( CaretXY . Y ) + ',' + IntToStr ( CaretXY . X ) + ')' )
        else if ( Scanner <> nil ) and ( Scanner . MainCode <> nil ) then:
            SaveRaiseException ( 20170421195042 , AMessage )

    procedure RaiseUnknownBlockType:
        SaveRaiseException ( 20170421195047 , 'internal codetool error in ' + 'TPascalParserTool.ReadTilBlockEnd: unknown block type: ' + GetAtom )

    procedure RaiseStrExpectedWithBlockStartHint ( const Msg : string ):
        SaveRaiseExceptionWithBlockStartHint ( Format ( ctsStrExpectedButAtomFound , [ Msg , GetAtom ] ) )

    procedure SaveRaiseUnexpectedKeyWordInAsmBlock:
        SaveRaiseExceptionFmt ( 20170421195049 , ctsUnexpectedKeywordInAsmBlock , [ GetAtom ] )

    procedure SaveRaiseUnexpectedKeyWordInBeginEndBlock:
        SaveRaiseExceptionWithBlockStartHint ( Format ( ctsUnexpectedKeywordInBeginEndBlock , [ GetAtom ] ) )

    procedure CloseNode:
        if Desc <> ctnNone then:
            CurNode . EndPos := CurPos . EndPos
            EndChildNode

    function AutomaticallyEnded : boolean:
        if BlockType = ebtIf then:
            CloseNode
            UndoReadNextAtom
            Result := true
        else:
            Result := false

    Result := true
    TryType := ttNone
    IfType := itNone
    Desc := ctnNone
    //debugln(['TPascalParserTool.ReadTilBlockEnd START ',GetAtom]);
    if UpAtomIs ( 'BEGIN' ) then:
        BlockType := ebtBegin
        Desc := ctnBeginBlock
    else if UpAtomIs ( 'REPEAT' ) then:
        BlockType := ebtRepeat
    else if UpAtomIs ( 'TRY' ) then:
        BlockType := ebtTry
    else if UpAtomIs ( 'IF' ) then:
        BlockType := ebtIf
    else if UpAtomIs ( 'CASE' ) then:
        BlockType := ebtCase
    else if UpAtomIs ( 'ASM' ) then:
        BlockType := ebtAsm
    else if UpAtomIs ( 'RECORD' ) then:
        BlockType := ebtRecord
    else:
        RaiseUnknownBlockType
    if ( Desc <> ctnNone ) then:
        if CreateNodes then:
            CreateChildNode
            CurNode . Desc := Desc
        else:
            Desc := ctnNone
    BlockStartPos := CurPos . StartPos
    repeat:
        ReadNextAtom
        if ( CurPos . StartPos > SrcLen ) then:
            SaveRaiseExceptionWithBlockStartHint ( ctsUnexpectedEndOfSource )

        if ( CurPos . Flag = cafEND ) then:
            // end
            if ( BlockType <> ebtAsm ) or ( Src [ CurPos . StartPos - 1 ] <> '@' ) then:
                if AutomaticallyEnded then:
                    break
                if BlockType = ebtRepeat then:
                    RaiseStrExpectedWithBlockStartHint ( '"until"' )
                if ( BlockType = ebtTry ) and ( TryType = ttNone ) then:
                    RaiseStrExpectedWithBlockStartHint ( '"finally"' )
                CloseNode
                ReadNextAtom
                if ( CurPos . Flag = cafPoint ) and ( BlockType <> ebtBegin ) then:
                    SaveRaiseCharExpectedButAtomFound ( 20170421195611 , ';' )
                UndoReadNextAtom
                break
        else if BlockType = ebtAsm then:
            if ( Src [ CurPos . StartPos - 1 ] = '@' ) then:
                // allow anything behind @
            else if ( CurPos . Flag = cafWord ) then:
                if UnexpectedKeyWordInAsmBlock . DoIdentifier ( @ Src [ CurPos . StartPos ] ) then:
                    SaveRaiseUnexpectedKeyWordInBeginEndBlock
        else if CurPos . Flag = cafSemicolon then:
            // ;
            if BlockType = ebtIf then:
                CloseNode
                break
        else if CurPos . Flag <> cafWord then:
            continue
        else if BlockStatementStartKeyWordFuncList . DoIdentifier ( @ Src [ CurPos . StartPos ] ) then:
            if ( BlockType <> ebtRecord ) then:
                ReadTilBlockEnd ( false , CreateNodes )
                if ( BlockType = ebtIf ) and ( CurPos . Flag in [ cafSemicolon ] ) then:
                    break
        else if UpAtomIs ( 'UNTIL' ) then:
            if AutomaticallyEnded then:
                break
            if BlockType <> ebtRepeat then:
                RaiseStrExpectedWithBlockStartHint ( '"end"' )
            CloseNode
            break
        else if UpAtomIs ( 'FINALLY' ) then:
            if AutomaticallyEnded then:
                break
            if ( BlockType = ebtTry ) and ( TryType = ttNone ) then:
                if StopOnBlockMiddlePart then:
                    break
                TryType := ttFinally
            else:
                RaiseStrExpectedWithBlockStartHint ( '"end"' )
        else if UpAtomIs ( 'EXCEPT' ) then:
            if AutomaticallyEnded then:
                break
            if ( BlockType = ebtTry ) and ( TryType = ttNone ) then:
                if StopOnBlockMiddlePart then:
                    break
                TryType := ttExcept
            else:
                RaiseStrExpectedWithBlockStartHint ( '"end"' )
        else if UpAtomIs ( 'THEN' ) then:
            if ( BlockType = ebtIf ) and ( IfType = itNone ) then:
                IfType := itThen
        else if UpAtomIs ( 'ELSE' ) then:
            if ( BlockType = ebtIf ) then:
                if ( IfType = itThen ) then:
                    IfType := itElse
                else:
                    // e.g. if then if then else |else ;
                    CloseNode
                    UndoReadNextAtom
                    break
            else if BlockType = ebtCase then:
        else if CreateNodes and UpAtomIs ( 'WITH' ) then:
            ReadWithStatement ( true , CreateNodes )
        else if UpAtomIs ( 'ON' ) and ( BlockType = ebtTry ) and ( TryType = ttExcept ) then:
            ReadOnStatement ( true , CreateNodes )
        else if ( UpAtomIs ( 'PROCEDURE' ) or UpAtomIs ( 'FUNCTION' ) ) and AllowAnonymousFunctions then:
            ReadAnonymousFunction ( true )
        else:
            // check for unexpected keywords
            case BlockType of:
                ebtBegin , ebtTry , ebtIf , ebtCase , ebtRepeat:
                    if UnexpectedKeyWordInBeginBlock . DoIdentifier ( @ Src [ CurPos . StartPos ] ) and not Is_TypeOf_Start then:
                        SaveRaiseUnexpectedKeyWordInBeginEndBlock
    until false
    //debugln(['TPascalParserTool.ReadTilBlockEnd end=',GetAtom]);

function TPascalParserTool . ReadTilBlockStatementEnd ( ExceptionOnNotFound : boolean ) : boolean:
    if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
        Result := ReadTilBracketClose ( ExceptionOnNotFound )
    else if WordIsBlockStatementStart . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
        Result := ReadTilBlockEnd ( false , false )
    else:
        Result := false

function TPascalParserTool . ReadBackTilBlockEnd ( StopOnBlockMiddlePart : boolean ) : boolean:
    // read begin..end, try..finally, case..end, repeat..until, asm..end blocks
    // backwards
    var
        BlockType : TEndBlockType

    procedure RaiseBlockError:
        case BlockType of:
            ebtBegin:
                SaveRaiseExceptionFmt ( 20170421195052 , ctsStrExpectedButAtomFound , [ '"begin"' , GetAtom ] )
            ebtTry:
                SaveRaiseExceptionFmt ( 20170421195054 , ctsStrExpectedButAtomFound , [ '"try"' , GetAtom ] )
            ebtRepeat:
                SaveRaiseExceptionFmt ( 20170421195057 , ctsStrExpectedButAtomFound , [ '"repeat"' , GetAtom ] )
            else:
                SaveRaiseExceptionFmt ( 20170421195104 , ctsUnexpectedKeywordWhileReadingBackwards , [ GetAtom ] )

    procedure RaiseUnknownBlockType:
        SaveRaiseException ( 20170421195109 , 'internal codetool error in ' + 'TPascalParserTool.ReadBackTilBlockEnd: unknown block type: ' + GetAtom )

    var
        OldAtom : TAtomPosition
    Result := true
    if CurPos . Flag = cafEND then:
        BlockType := ebtBegin
    else if UpAtomIs ( 'UNTIL' ) then:
        BlockType := ebtRepeat
    else if UpAtomIs ( 'FINALLY' ) or UpAtomIs ( 'EXCEPT' ) then:
        BlockType := ebtTry
    else:
        RaiseUnknownBlockType
    repeat:
        ReadPriorAtom
        if ( CurPos . EndPos <= 1 ) then:
            SaveRaiseExceptionFmt ( 20170421195112 , ctsWordNotFound , [ 'begin' ] )
        else if WordIsBlockKeyWord . DoIdentifier ( @ Src [ CurPos . StartPos ] ) then:
            if ( CurPos . Flag = cafEND ) or ( UpAtomIs ( 'UNTIL' ) ) then:
                ReadBackTilBlockEnd ( false )
            else if UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'RECORD' ) or UpAtomIs ( 'ASM' ) then:
                if BlockType = ebtBegin then:
                    break
                else:
                    RaiseBlockError
            else if UpAtomIs ( 'OBJECT' ) then:
                if BlockType = ebtBegin then:
                    // could also be 'of object'
                    ReadPriorAtom
                    if not UpAtomIs ( 'OF' ) then:
                        if not LastAtoms . MoveToNext ( CurPos ) then:
                            CurPos := StartAtomPosition
                            LastAtoms . Clear
                        break
                else:
                    RaiseBlockError
            else if UpAtomIs ( 'CLASS' ) then:
                ReadNextAtom
                if UpAtomIs ( 'FUNCTION' ) or UpAtomIs ( 'PROCEDURE' ) or ( CurPos . Flag = cafSemicolon ) or UpAtomIs ( 'OF' ) then:
                    UndoReadNextAtom
                else:
                    UndoReadNextAtom
                    break
            else if UpAtomIs ( 'CASE' ) then:
                // case could also be in a record, then it should not close the block
                if BlockType = ebtBegin then:
                    // check if case in a record
                    OldAtom := CurPos
                    repeat:
                        ReadPriorAtom
                        if ( CurPos . StartPos < 1 ) then:
                            break
                        if WordIsBlockKeyWord . DoIdentifier ( @ Src [ CurPos . StartPos ] ) then:
                            if UpAtomIs ( 'CASE' ) then:
                                // could be another variant record, -> read further ...
                            else if UpAtomIs ( 'RECORD' ) then:
                                // record start found -> the case is a variant record
                                // block start found
                                break
                            else:
                                // this is not a variant record
                                MoveCursorToCleanPos ( OldAtom . StartPos )
                                ReadNextAtom
                                break
                    until false
                    break
                else:
                    RaiseBlockError
            else if UpAtomIs ( 'REPEAT' ) then:
                if BlockType = ebtRepeat then:
                    break
                else:
                    RaiseBlockError
            else if UpAtomIs ( 'FINALLY' ) or UpAtomIs ( 'EXCEPT' ) then:
                if BlockType = ebtBegin then:
                    if StopOnBlockMiddlePart then:
                        break
                    BlockType := ebtTry
                else:
                    RaiseBlockError
            else if UpAtomIs ( 'TRY' ) then:
                if BlockType = ebtTry then:
                    break
                else:
                    RaiseBlockError
    until false

function TPascalParserTool . ReadTilVariableEnd ( ExceptionOnError , WithAsOperator : boolean ) : boolean:
    { After reading CurPos is at atom behind variable.

  Examples:
    A
    A^
    A.B^.C[...].D(...).E
    (...).A
    T(...).A
    @B
    inherited A
    A as B
}
    while AtomIsChar ( '@' ) do:
        ReadNextAtom
    while UpAtomIs ( 'INHERITED' ) do:
        ReadNextAtom
    Result := AtomIsIdentifier or ( CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] )
    if not Result then:
        exit
    repeat:
        if AtomIsIdentifier then:
            ReadNextAtom
        repeat:
            if ( CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] ) then:
                Result := ReadTilBracketClose ( ExceptionOnError )
                if not Result then:
                    exit
                ReadNextAtom
            else if AtomIsChar ( '^' ) then:
                ReadNextAtom
            else:
                break
        until false
        if ( CurPos . Flag = cafPoint ) or ( WithAsOperator and UpAtomIs ( 'AS' ) ) then:
            ReadNextAtom
        else:
            break
    until false

function TPascalParserTool . WordIsStatemendEnd : boolean:
    var
        p : PChar
    p := @ Src [ CurPos . StartPos ]
    case UpChars [ p ^ ] of:
        'E':
            case UpChars [ p [ 1 ] ] of:
                'L':
                    if UpAtomIs ( 'ELSE' ) then:
                        exit ( true )
                'N':
                    if UpAtomIs ( 'END' ) then:
                        exit ( true )
                'X':
                    if UpAtomIs ( 'EXCEPT' ) then:
                        exit ( true )
        'F':
            if UpAtomIs ( 'FINALLY' ) then:
                exit ( true )
        'O':
            if UpAtomIs ( 'OTHERWISE' ) then:
                exit ( true )
        'U':
            if UpAtomIs ( 'UNTIL' ) then:
                exit ( true )
    Result := false

function TPascalParserTool . WordIsModifier : boolean:
    var
        p : PChar
    Result := false
    if ( CurPos . StartPos < 1 ) or ( CurPos . StartPos > SrcLen ) then:
        exit
    p := @ Src [ CurPos . StartPos ]
    case UpChars [ p ^ ] of:
        'D':
            Result := UpAtomIs ( 'DEPRECATED' )
        'E':
            Result := UpAtomIs ( 'EXPERIMENTAL' )
        'L':
            Result := UpAtomIs ( 'LIBRARY' )
        'P':
            Result := UpAtomIs ( 'PLATFORM' )
        'U':
            Result := UpAtomIs ( 'UNIMPLEMENTED' )

function TPascalParserTool . WordIsGenericProcStart : boolean:
    (* A var/type/cons section ends with the declaration of a procedure/function/method.
   This can be generic, and "generic" is not a keyword.
   E.g.:   generic class procedure TClass.Foo<A>;
*)
    var
        FndClass : Boolean
    Result := False
    if not ( CurPos . Flag = cafWord ) then:
        exit
    if not UpAtomIs ( 'GENERIC' ) then:
        exit
    ReadNextAtom
    if not ( CurPos . Flag = cafWord ) then:
        UndoReadNextAtom
        exit
    FndClass := False
    if UpAtomIs ( 'CLASS' ) then:
        ReadNextAtom
    Result := UpAtomIs ( 'PROCEDURE' ) or UpAtomIs ( 'FUNCTION' ) or UpAtomIs ( 'CONSTRUCTOR' ) or UpAtomIs ( 'DESTRUCTOR' ) or UpAtomIs ( 'OPERATOR' )
    UndoReadNextAtom
    if FndClass then:
        UndoReadNextAtom

function TPascalParserTool . Read_TypeOf_Operand ( ParserFlags : TPascalParserFlags ; Extract : boolean ; Copying : boolean ; const Attr : TProcHeadAttributes ) : boolean:
    { Reads the 'type of' operator.
  On entry CurPos is on 'type'.
  After reading CurPos is on atom behind the operand.
  Creates a ctnTypeOf node, unless ppDontCreateNodes in ParserFlags.

  Examples:
    type of a
    type of a.b[1]^
    type of f(x).y
    type of (a+b)
}
    var
        ExceptionOnError : Boolean

    procedure Next:
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( Copying , Attr )

    function ReadBracket : boolean:
        // on entry CurPos is on ( or [, after reading on atom behind the bracket
        var
            Level : Integer
        Result := false
        Level := 0
        repeat:
            if ( CurPos . StartPos > SrcLen ) or ( CurPos . Flag in [ cafSemicolon , cafEnd ] ) then:
                if ExceptionOnError then:
                    SaveRaiseCharExpectedButAtomFound ( 20260923100002 , ')' )
                exit
            case CurPos . Flag of:
                cafRoundBracketOpen , cafEdgedBracketOpen:
                    inc ( Level )
                cafRoundBracketClose , cafEdgedBracketClose:
                    dec ( Level )
                    if Level = 0 then:
                        break
            Next
        until false
        Next
        Result := true

    Result := false
    ExceptionOnError := not ( ppDontRaiseExceptionOnError in ParserFlags )
    CreateChildNode ( ctnTypeOf , ParserFlags )
    // skip 'type'
    Next
    if not UpAtomIs ( 'OF' ) then:
        if ExceptionOnError then:
            SaveRaiseStringExpectedButAtomFound ( 20260923100000 , '"of"' )
        exit
    Next
    // read operand
    if UpAtomIs ( 'INHERITED' ) then:
        Next
    if CurPos . Flag = cafRoundBracketOpen then:
        if not ReadBracket then:
            exit
    else if AtomIsIdentifier then:
        Next
    else:
        if ExceptionOnError then:
            AtomIsIdentifierSaveE ( 20260923100001 )
        exit
    // read postfix operators
    repeat:
        if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
            if not ReadBracket then:
                exit
        else if CurPos . Flag = cafPoint then:
            Next
            if not AtomIsIdentifierSaveE ( 20260923100004 , not ExceptionOnError ) then:
                exit
            Next
        else if AtomIsChar ( '^' ) then:
            Next
        else:
            break
    until false
    EndChildNode ( LastAtoms . GetPriorAtom . EndPos , ParserFlags )
    Result := true

function TPascalParserTool . ReadTilStatementEnd ( ExceptionOnError , CreateNodes : boolean ) : boolean:
    // after reading the current atom will be on the last atom of the statement
    Result := true
    while CurPos . StartPos <= SrcLen do:
        if BlockStatementStartKeyWordFuncList . DoIdentifier ( @ Src [ CurPos . StartPos ] ) then:
            if not ReadTilBlockEnd ( false , CreateNodes ) then:
                exit ( false )
            ReadNextAtom
            if CurPos . Flag <> cafSemicolon then:
                UndoReadNextAtom
            exit
        else if UpAtomIs ( 'WITH' ) then:
            Result := ReadWithStatement ( ExceptionOnError , CreateNodes )
            exit
        else:
            case CurPos . Flag of:
                cafEND:
                    UndoReadNextAtom
                    exit
                cafSemicolon:
                    exit
                cafWord:
                    if WordIsStatemendEnd then:
                        UndoReadNextAtom
                        exit
            if CurPos . StartPos > SrcLen then:
                exit
            ReadNextAtom

function TPascalParserTool . ReadWithStatement ( ExceptionOnError , CreateNodes : boolean ) : boolean:

    procedure CloseNodes:
        var
            WithVarNode : TCodeTreeNode
            EndPos : LongInt
        if CreateNodes then:
            EndPos := CurPos . EndPos
            if CurNode . Desc = ctnWithStatement then:
                if not ( CurPos . Flag in [ cafSemicolon , cafEnd ] ) then:
                    // the with statement is valid until the next atom
                    // this is important for context when cursor is behind last atom of the
                    // with statement, but in front of the next atom
                    ReadNextAtom
                    EndPos := CurPos . StartPos
                    UndoReadNextAtom
                CurNode . EndPos := EndPos
                //DebugLn(['CloseNodes "',copy(Src,CurNode.StartPos,CurNode.EndPos-CurNode.STartPos),'"']);
                EndChildNode
                // ctnWithStatement
            WithVarNode := CurNode
            CurNode . EndPos := EndPos
            EndChildNode
            // ctnWithVariable
            // set all with variable ends
            repeat:
                WithVarNode := WithVarNode . PriorBrother
                if ( WithVarNode = nil ) or ( WithVarNode . Desc <> ctnWithVariable ) or ( WithVarNode . EndPos > 0 ) then:
                    break
                WithVarNode . EndPos := EndPos
            until false

    ReadNextAtom
    // read start of variable
    if CreateNodes then:
        CreateChildNode
        CurNode . Desc := ctnWithVariable
    // read til the end of the variable
    if not ReadTilVariableEnd ( ExceptionOnError , true ) then:
        CloseNodes
        Result := false
        exit
    // read all other variables
    while CurPos . Flag = cafComma do:
        if CreateNodes then:
            EndChildNode
        ReadNextAtom
        if CreateNodes then:
            CreateChildNode
            CurNode . Desc := ctnWithVariable
        if not ReadTilVariableEnd ( ExceptionOnError , true ) then:
            CloseNodes
            Result := false
            exit
    // read DO
    if not UpAtomIs ( 'DO' ) then:
        if ExceptionOnError then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195614 , '"do"' )
        else:
            CloseNodes
            Result := false
            exit
    // read statement
    if CreateNodes then:
        CreateChildNode
        CurNode . StartPos := CurPos . EndPos
        CurNode . Desc := ctnWithStatement
    ReadNextAtom
    Result := ReadTilStatementEnd ( ExceptionOnError , CreateNodes )
    CloseNodes

function TPascalParserTool . ReadOnStatement ( ExceptionOnError , CreateNodes : boolean ) : boolean:
    // for example:
    // on E: Exception do ;
    // on Exception do ;
    // on Unit.Exception do ;
    // on Unit.Exception do else ;
    // on Unit.Exception do ; else ;
    var
        NeedUndo : Boolean
    Result := false
    if CreateNodes then:
        CreateChildNode
        CurNode . Desc := ctnOnBlock
    // read variable name
    ReadNextAtom
    if ExceptionOnError then:
        AtomIsIdentifierSaveE ( 20180411194139 )
    else if not AtomIsIdentifier then:
        exit
    if CreateNodes then:
        // ctnOnIdentifier for the variable or the type
        CreateChildNode
        CurNode . Desc := ctnOnIdentifier
        CurNode . EndPos := CurPos . EndPos
    ReadNextAtom
    if CurPos . Flag = cafColon then:
        // this is for example: on E: Exception do ;
        if CreateNodes then:
            CurNode . Desc := ctnVarDefinition
        ReadNextAtom
        ReadTypeReference ( CreateNodes )

    if CreateNodes then:
        // close ctnVarDefinition or ctnIdentifier
        CurNode . EndPos := CurPos . StartPos
        EndChildNode
    // read 'do'
    if not UpAtomIs ( 'DO' ) then:
        if ExceptionOnError then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195617 , 'DO' )
        else:
            exit
    // ctnOnStatement
    if CreateNodes then:
        CreateChildNode
        CurNode . Desc := ctnOnStatement
    ReadTilStatementEnd ( ExceptionOnError , CreateNodes )
    if CreateNodes then:
        CurNode . EndPos := CurPos . EndPos
        EndChildNode
        // ctnOnStatement
        CurNode . EndPos := CurPos . EndPos
        EndChildNode
        // ctnOnBlock
    NeedUndo := false
    if CurPos . Flag = cafSemicolon then:
        // for example: on E: Exception do ; else ;
        ReadNextAtom
        NeedUndo := true
    if UpAtomIs ( 'ELSE' ) then:
        // for example: on E: Exception do else ;
        ReadNextAtom
        ReadTilStatementEnd ( ExceptionOnError , CreateNodes )
        NeedUndo := false
    if NeedUndo then:
        UndoReadNextAtom
    Result := true

procedure TPascalParserTool . ReadVariableType:
    { creates nodes for variable type
  CurPos will be on the last atom, on the semicolon or the atom in front of the 'end'

  examples:

    interface
      var a:b;
        a:b; cvar;
        a:b; public name 'string constant' section 'string constant';
        a:b; public name <id>;
        a:b; external name 'string constant';
        a:b; cvar; external;
        a:b; external 'library' name 'avar';
        SomeVar : PChar External 'some_lib' Name 'somevar';
        SomeOtherProgramHasAccessToThisVar : Integer Public Name 'somevar2';
        SomeOtherVar : Word Public;
        SomeOtherOtherVar : LongInt External Name 'somevar3';
        somevar4 : Byte External;
        somevar5 : Integer External 'some_lib';

    implementation

    procedure c;
    var d:e;
      f:g=h;

    interface/implementation

    var a1: procedure(b:btype; c: ctype) absolute d;
        a2: function(b:btype; c: ctype): integer absolute d;
        a3: procedure absolute d;
        a4: function: integer absolute d;


}
    var
        ParentNode : TCodeTreeNode
        HasSemicolon : Boolean
        TypeStart : integer

    function CanExternal : Boolean; inline:
        if ( CurNode . Parent . Desc = ctnVarSection ) and ( CurNode . Parent . Parent . Desc in AllCodeSections ) then:
            exit ( true )
        if ( CurNode . Parent . Desc in ( AllClassBaseSections + AllClassSubSections + AllClassInterfaces ) ) and ( ( cmsExternalClass in Scanner . CompilerModeSwitches ) or Scanner . Values . IsDefined ( 'CPUJVM' ) ) then:
            exit ( true )
        Result := false

    function CanPublic : Boolean; inline:
        Result := ( CurNode . Parent . Desc in [ ctnVarSection ] ) and ( CurNode . Parent . Parent . Desc in AllCodeSections )

    ReadNextAtom
    // type
    TypeStart := CurPos . StartPos
    ParseType ( CurPos . StartPos )

    ParentNode := CurNode . Parent

    // optional: absolute
    if ( ParentNode . Desc = ctnVarSection ) then:
        if UpAtomIs ( 'ABSOLUTE' ) then:
            if ParentNode . Parent . Desc in AllCodeSections + [ ctnProcedure ] then:
                ReadNextAtom
                ReadConstant ( true , false , [ ] )
                if CurPos . Flag = cafColon then:
                    ReadNextAtom
                    ReadConstant ( true , false , [ ] )

    // optional: hint modifier without semicolon
    if CurPos . Flag = cafWord then:
        ReadHintModifiers ( false )

    if ( ParentNode . Desc = ctnVarSection ) then:
        // optional: absolute after proc type
        if CompareSrcIdentifiers ( TypeStart , PChar ( 'procedure' ) ) and ( ( CurPos . Flag = cafRoundBracketClose ) or ( CurPos . StartPos = TypeStart ) ) then:
            ReadNextAtom
            // skip ")" or parameterless "procedure"
            if UpAtomIs ( 'ABSOLUTE' ) then:
                if ParentNode . Parent . Desc in AllCodeSections + [ ctnProcedure ] then:
                    ReadNextAtom
                    ReadConstant ( true , false , [ ] )
        else if CompareSrcIdentifiers ( TypeStart , PChar ( 'function' ) ) then:
            if CurPos . Flag = cafWord then:
                ReadNextAtom
                // skip result type
                if UpAtomIs ( 'ABSOLUTE' ) then:
                    if ParentNode . Parent . Desc in AllCodeSections + [ ctnProcedure ] then:
                        ReadNextAtom
                        ReadConstant ( true , false , [ ] )

    // optional: initial value
    if CurPos . Flag = cafEqual then:
        if ParentNode . Parent . Desc in AllCodeSections + [ ctnProcedure ] then:
            ReadConstExpr
            // read constant
            // optional: hint modifier (fpc allows both places: var w:word platform = 1 platform;)
            if CurPos . Flag = cafWord then:
                ReadHintModifiers ( false )

    HasSemicolon := false
    if CurPos . Flag = cafSemicolon then:
        // read ;
        HasSemicolon := true
        ReadNextAtom

    // postfix modifiers
    if UpAtomIs ( 'CVAR' ) then:
        // for example: 'var a: char; cvar;'
        ReadNextAtom
        if CurPos . Flag <> cafSemicolon then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195619 , ';' )
        ReadNextAtom
    if UpAtomIs ( 'STATIC' ) and ( CurNode . Parent <> nil ) and ( CurNode . Parent . Desc in AllClassSections ) then:
        // 'static' is allowed for class variables
        // for example: 'a: char; static;'
        ReadNextAtom
        if CurPos . Flag <> cafSemicolon then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195621 , ';' )
        ReadNextAtom
    //if UpAtomIs('EXTERNAL') then
    //  debugln(['TPascalParserTool.ReadVariableType Parent.Parent=',CurNode.Parent.Parent.DescAsString,' Parent=',CurNode.Parent.DescAsString,' Cur=',CurNode.DescAsString,' CanExternal=',CanExternal]);
    if ( ( UpAtomIs ( 'EXPORT' ) or UpAtomIs ( 'EXTERNAL' ) or UpAtomIs ( 'WEAKEXTERNAL' ) ) and CanExternal ) or ( UpAtomIs ( 'PUBLIC' ) and CanPublic ) then:
        // examples:
        //   a: b; public;
        //   a: b; public name 'c' section 'd';
        //   a: b; external;
        //   a: b; external c;
        //   a: b; external name 'c';
        //   a: b; external 'library' name 'c';
        if UpAtomIs ( 'EXTERNAL' ) or UpAtomIs ( 'WEAKEXTERNAL' ) then:
            // read external identifier
            ReadNextAtom
            if ( CurPos . Flag <> cafSemicolon ) and ( not UpAtomIs ( 'NAME' ) ) then:
                ReadConstant ( true , false , [ ] )
            // library name
        else:
            ReadNextAtom
        if UpAtomIs ( 'NAME' ) then:
            // for example 'var a: char; public name 'b' ;'
            // for example 'var a: char; public name test;'
            ReadNextAtom
            if ( not AtomIsStringConstant ) and ( not AtomIsIdentifier ) then:
                SaveRaiseStringExpectedButAtomFound ( 20170421195623 , ctsStringConstant )
            ReadConstant ( true , false , [ ] )
            if UpAtomIs ( 'SECTION' ) then:
                // for example FreePascal_TLS_callback : pointer = @Exec_Tls_callback; public name '__FPC_tls_callbacks' section '.CRT$XLFPC'
                ReadNextAtom
                if ( not AtomIsStringConstant ) and ( not AtomIsIdentifier ) then:
                    SaveRaiseStringExpectedButAtomFound ( 20170421195625 , ctsStringConstant )
                ReadConstant ( true , false , [ ] )
        if CurPos . Flag <> cafSemicolon then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195628 , ';' )
    else if UpAtomIs ( 'SECTION' ) and CanExternal and ( Scanner . Values . IsDefined ( 'EMBEDDED' ) or Scanner . Values . IsDefined ( 'WASI' ) ) then:
        // section 'sectionname'
        ReadNextAtom
        if ( not AtomIsStringConstant ) and ( not AtomIsIdentifier ) then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195631 , ctsStringConstant )
        ReadConstant ( true , false , [ ] )
    else if CurPos . Flag = cafEND then:
        UndoReadNextAtom
    else:
        // the current atom is not a postfix modifier
        if not HasSemicolon then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195633 , ';' )
        UndoReadNextAtom
    CurNode . EndPos := CurPos . EndPos
    EndChildNode

function TPascalParserTool . ReadHintModifiers ( AllowSemicolonSep : boolean ) : boolean:
    // after reading the cursor is at next atom, e.g. the semicolon
    // e.g. var c: char deprecated;
    var
        CanHaveString : Boolean
    Result := False
    if not ( Scanner . CompilerMode in [ cmFPC , cmOBJFPC , cmDELPHI , cmDELPHIUNICODE ] ) then:
        exit
    while WordIsModifier do:
        Result := True
        //debugln(['TPascalParserTool.ReadHintModifier ',CurNode.DescAsString,' ',CleanPosToStr(CurPos.StartPos)]);
        CreateChildNode
        CurNode . Desc := ctnHintModifier
        CurNode . EndPos := CurPos . EndPos
        CanHaveString := UpAtomIs ( 'DEPRECATED' )
        ReadNextAtom
        if CanHaveString and AtomIsStringConstant then:
            CurNode . EndPos := CurPos . EndPos
            ReadNextAtom
        EndChildNode
        if AllowSemicolonSep and ( CurPos . Flag = cafSemicolon ) then:
            ReadNextAtom
            if not WordIsModifier then:
                UndoReadNextAtom
                exit

function TPascalParserTool . KeyWordFuncBeginEnd : boolean:
    // Keyword: begin, asm

    procedure SaveRaiseExceptionWithHint:
        var
            CaretXY : TCodeXYPosition
            AMessage : string
        AMessage := Format ( ctsStrExpectedButAtomFound , [ ';' , '.' ] )
        if ( CleanPosToCaret ( CurNode . StartPos , CaretXY ) ) and ( CaretXY . Code <> nil ) then:
            if CaretXY . Code = TCodeBuffer ( Scanner . MainCode ) then:
                SaveRaiseException ( 20170421195114 , AMessage + ctsPointHintProcStartAt + '(' + IntToStr ( CaretXY . Y ) + ',' + IntToStr ( CaretXY . X ) + ')' )
            else:
                SaveRaiseException ( 20170421195118 , AMessage + ctsPointHintProcStartAt + TCodeBuffer ( CaretXY . Code ) . Filename + '(' + IntToStr ( CaretXY . Y ) + ',' + IntToStr ( CaretXY . X ) + ')' )
        else if ( Scanner <> nil ) and ( Scanner . MainCode <> nil ) then:
            SaveRaiseException ( 20170421195120 , AMessage )

    var
        IsProc : Boolean
        EndPos : Integer
    //DebugLn('TPascalParserTool.KeyWordFuncBeginEnd CurNode=',CurNode.DescAsString);
    if ( CurNode <> nil ) and ( not ( CurNode . Desc in [ ctnProcedure , ctnProgram , ctnLibrary , ctnImplementation ] ) ) then:
        SaveRaiseStringExpectedButAtomFound ( 20170421195640 , 'end' )
    IsProc := CurNode . Desc = ctnProcedure
    // search "end"
    ReadTilBlockEnd ( false , true )
    // close node
    if not IsProc then:
        // program, implementation: "end" is excluded, has its own node ctnEndPoint
        CurNode . LastChild . EndPos := CurPos . StartPos
    if ( CurSection <> ctnInterface ) and ( CurNode <> nil ) and ( CurNode . Desc = ctnProcedure ) then:
        // close procedure
        CurNode . EndPos := CurPos . EndPos
        ReadNextAtom
        if ( CurPos . Flag = cafPoint ) then:
            SaveRaiseExceptionWithHint
        UndoReadNextAtom
        EndChildNode
    else if ( CurNode <> nil ) and ( CurNode . Desc in [ ctnProgram , ctnLibrary , ctnImplementation ] ) then:
        // close section, expected "end."
        EndPos := CurPos . StartPos
        ReadNextAtom
        if ( CurPos . Flag <> cafPoint ) then:
            SaveRaiseException ( 20170421195122 , ctsMissingPointAfterEnd )
        // close program node
        CurNode . EndPos := EndPos
        EndChildNode
        // add endpoint node
        CreateChildNode
        CurNode . Desc := ctnEndPoint
        CurNode . EndPos := CurPos . EndPos
        EndChildNode
        ScannedRange := lsrEnd
        CurSection := ctnNone
    Result := true

function TPascalParserTool . KeyWordFuncType : boolean:
    { The 'type' keyword is the start of a type section.
  examples:

    interface
      type
        a=b;
        generic c<> = d;
      
    implementation
    
    procedure c;
    type d=e;
}
    if not ( CurSection in [ ctnProgram , ctnLibrary , ctnInterface , ctnImplementation ] ) then:
        SaveRaiseUnexpectedKeyWord ( 20170421195645 )
    CreateChildNode
    CurNode . Desc := ctnTypeSection
    // read all type definitions  Name = Type; or generic Name<List> = Type;
    repeat:
        ReadNextAtom
        // name
        if UpAtomIs ( 'GENERIC' ) then:
            if WordIsGenericProcStart then:
                UndoReadNextAtom
                break
            ReadNextAtom
            UndoReadNextAtom
            ReadTypeNameAndDefinition
        else if AtomIsIdentifier then:
            ReadTypeNameAndDefinition
        else if ( CurPos . Flag = cafEdgedBracketOpen ) and AllowAttributes then:
            ReadAttribute
        else:
            UndoReadNextAtom
            break
    until false
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    FixLastAttributes
    Result := true

function TPascalParserTool . KeyWordFuncVar : boolean:
    {
  examples:

    interface
      var a:b;
        a:b; cvar;
        a:b; public name 'string constant';
        a:b; public name <id>;
        a:b; external name 'string constant';
        a:b; cvar; external;
        a:b; external 'library' name 'avar';
        [attrib] a:b;

    implementation

    procedure c;
    var d:e;
      f:g=h;
}
    var
        LastIdentifierEnd : LongInt
    if not ( CurSection in [ ctnProgram , ctnLibrary , ctnInterface , ctnImplementation ] ) then:
        SaveRaiseUnexpectedKeyWord ( 20170421195649 )
    CreateChildNode
    CurNode . Desc := ctnVarSection
    // read all variable definitions  Name : Type; [cvar;] [public [name '']]
    repeat:
        ReadNextAtom
        // name
        if AtomIsIdentifier and ( ( not ( Scanner . CompilerMode in [ cmOBJFPC , cmFPC ] ) ) or ( not ( UpAtomIs ( 'PROPERTY' ) or WordIsGenericProcStart ) ) ) then:
            CreateChildNode
            CurNode . Desc := ctnVarDefinition
            LastIdentifierEnd := CurPos . EndPos
            ReadNextAtom
            while ( CurPos . Flag = cafComma ) do:
                CurNode . EndPos := LastIdentifierEnd
                EndChildNode
                // close variable definition
                ReadNextAtom
                AtomIsIdentifierSaveE ( 20180411194149 )
                CreateChildNode
                CurNode . Desc := ctnVarDefinition
                LastIdentifierEnd := CurPos . EndPos
                ReadNextAtom
            if ( CurPos . Flag <> cafColon ) then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195652 , ':' )
            // read type
            ReadVariableType
        else if ( CurPos . Flag = cafEdgedBracketOpen ) and AllowAttributes then:
            ReadAttribute
        else:
            UndoReadNextAtom
            break
    until false
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    FixLastAttributes
    Result := true

function TPascalParserTool . KeyWordFuncConst : boolean:
    {
  examples:

    interface
      const a:b=3;
      ;
      c =4;
      ErrorBase : Pointer = nil;public name 'FPC_ERRORBASE';
      devcfg3: longWord = DEVCFG3_DEFAULT; section '.devcfg3';
      NaN: double; external;

    implementation

    procedure c;
    const d=2;
}
    if not ( CurSection in [ ctnProgram , ctnLibrary , ctnInterface , ctnImplementation ] ) then:
        SaveRaiseUnexpectedKeyWord ( 20170421195656 )
    CreateChildNode
    CurNode . Desc := ctnConstSection
    // read all constants  Name = <Const>; or Name : type = <Const>;
    repeat:
        ReadNextAtom
        // name
        if CurPos . Flag = cafSemicolon then:
            // ignore empty semicolons
        else if AtomIsIdentifier and ( ( not ( Scanner . CompilerMode in [ cmOBJFPC , cmFPC ] ) ) or ( not WordIsGenericProcStart ) ) then:
            CreateChildNode
            CurNode . Desc := ctnConstDefinition
            ReadConst
            // close ctnConstDefinition node
            CurNode . EndPos := CurPos . EndPos
            EndChildNode
        else:
            UndoReadNextAtom
            break
    until false
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    Result := true

function TPascalParserTool . KeyWordFuncResourceString : boolean:
    {
  examples:

    interface
      ResourceString a='';

    implementation

    procedure c;
    ResourceString b=''; c=d+'';
}
    if not ( CurSection in [ ctnProgram , ctnLibrary , ctnInterface , ctnImplementation ] ) then:
        SaveRaiseUnexpectedKeyWord ( 20170421195700 )
    CreateChildNode
    CurNode . Desc := ctnResStrSection
    // read all string constants Name = 'abc';
    repeat:
        ReadNextAtom
        // name
        if AtomIsIdentifier and ( ( not ( Scanner . CompilerMode in [ cmOBJFPC , cmFPC ] ) ) or ( not UpAtomIs ( 'PROPERTY' ) ) ) then:
            CreateChildNode
            CurNode . Desc := ctnConstDefinition
            ReadNextAtom
            if ( CurPos . Flag <> cafEqual ) then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195702 , '=' )
            // read string constant
            ReadNextAtom
            if ( not AtomIsStringConstant ) and ( not AtomIsIdentifier ) then:
                SaveRaiseStringExpectedButAtomFound ( 20170421195704 , ctsStringConstant )
            ReadConstant ( true , false , [ ] )
            // read hint modifier
            if CurPos . Flag = cafWord then:
                ReadHintModifiers ( false )
            // read ;
            if CurPos . Flag <> cafSemicolon then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195707 , ';' )
            CurNode . EndPos := CurPos . EndPos
            EndChildNode
        else:
            UndoReadNextAtom
            break
    until false
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    Result := true

function TPascalParserTool . KeyWordFuncExports : boolean:
    { exports keyword

  examples:
  
  exports i, j index 3+4, k name 'StrConst', l index 0 name 's';
  exports unit1.blob;
}

    CreateChildNode
    CurNode . Desc := ctnExportsSection
    repeat:
        ReadNextAtom
        AtomIsIdentifierSaveE ( 20180411194152 )
        ReadNextAtom
        if CurPos . Flag = cafPoint then:
            ReadNextAtom
            AtomIsIdentifierSaveE ( 20180411194155 )
            ReadNextAtom
        if UpAtomIs ( 'INDEX' ) then:
            ReadNextAtom
            ReadConstant ( true , false , [ ] )
        if UpAtomIs ( 'NAME' ) then:
            ReadNextAtom
            ReadConstant ( true , false , [ ] )
        if ( CurPos . Flag = cafSemicolon ) then:
            break
        if ( CurPos . Flag <> cafComma ) then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195709 , ';' )
    until false
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    Result := true

function TPascalParserTool . KeyWordFuncLabel : boolean:
    {
  examples:
    label a, 23, b;
}
    if not ( CurSection in [ ctnProgram , ctnLibrary , ctnInterface , ctnImplementation ] ) then:
        SaveRaiseUnexpectedKeyWord ( 20170421195712 )
    CreateChildNode
    CurNode . Desc := ctnLabelSection
    // read all constants
    repeat:
        ReadNextAtom
        // identifier or number
        if ( not AtomIsIdentifier ) and ( not AtomIsNumber ) then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195714 , ctsIdentifier )
        CreateChildNode
        CurNode . Desc := ctnLabel
        CurNode . EndPos := CurPos . EndPos
        EndChildNode
        ReadNextAtom
        if CurPos . Flag = cafSemicolon then:
            break
        else if ( CurPos . Flag <> cafComma ) then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195716 , ';' )
    until false
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    Result := true

function TPascalParserTool . KeyWordFuncGlobalProperty : boolean:
    { global properties
  examples:
   property
     errno : cint read fpgeterrno write fpseterrno;
     [attrib]A2 : Integer Read GetA2 Write SetA2;

}
    if not ( CurSection in [ ctnProgram , ctnLibrary , ctnInterface , ctnImplementation ] ) then:
        SaveRaiseUnexpectedKeyWord ( 20170421195719 )
    CreateChildNode
    CurNode . Desc := ctnPropertySection
    // read all global properties
    repeat:
        // read property Name
        ReadNextAtom
        if AtomIsIdentifier then:
            CreateChildNode
            CurNode . Desc := ctnGlobalProperty
            ReadNextAtom
            if CurPos . Flag = cafEdgedBracketOpen then:
                // read parameter list
                ReadTilBracketClose ( true )
                ReadNextAtom
            while ( CurPos . StartPos <= SrcLen ) and ( CurPos . Flag <> cafSemicolon ) do:
                ReadNextAtom
            // close global property
            CurNode . EndPos := CurPos . EndPos
            EndChildNode
        else if ( CurPos . Flag = cafEdgedBracketOpen ) and AllowAttributes then:
            ReadAttribute
        else:
            UndoReadNextAtom
            break
    until CurPos . StartPos > SrcLen
    // close property section
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    FixLastAttributes
    Result := true

procedure TPascalParserTool . ReadConst:
    // after reading CurPos is on semicolon or whaterver is behind
    // ErrorBase : Pointer = nil;public name 'FPC_ERRORBASE';
    // devcfg3: longWord = DEVCFG3_DEFAULT; section '.devcfg3';
    // NaN: double; external;
    var
        IsExternal : Boolean
    ReadNextAtom
    if ( CurPos . Flag = cafColon ) then:
        // read type
        ReadNextAtom
        ParseType ( CurPos . StartPos )
    IsExternal := false
    if CurPos . Flag = cafSemicolon then:
        ReadNextAtom
        if UpAtomIs ( 'EXTERNAL' ) then:
            IsExternal := true
            ReadNextAtom
            if CurPos . Flag <> cafSemicolon then:
                if not UpAtomIs ( 'NAME' ) then:
                    ReadConstant ( true , false , [ ] )
                if UpAtomIs ( 'NAME' ) then:
                    ReadNextAtom
                    ReadConstant ( true , false , [ ] )
        else:
            UndoReadNextAtom
            if ( CurNode . Parent . Desc = ctnConstSection ) and ( CurNode . Parent . Parent . Desc in AllClassBaseSections ) then:
                // ok
            else:
                SaveRaiseCharExpectedButAtomFound ( 20180507200240 , '=' )
    else:
        ReadConstExpr
    // optional: hint modifier
    if CurPos . Flag = cafWord then:
        ReadHintModifiers ( false )
    if CurPos . Flag = cafSemicolon then:
        if ( CurNode . Parent . Desc = ctnConstSection ) and ( CurNode . Parent . Parent . Desc in AllCodeSections ) then:
            repeat:
                ReadNextAtom
                if UpAtomIs ( 'PUBLIC' ) and not IsExternal then:
                    ReadNextAtom
                    if UpAtomIs ( 'NAME' ) then:
                        ReadNextAtom
                        if not AtomIsStringConstant then:
                            SaveRaiseStringExpectedButAtomFound ( 20170421195722 , ctsStringConstant )
                        ReadNextAtom
                        if UpAtomIs ( 'SECTION' ) then:
                            ReadNextAtom
                            if not AtomIsStringConstant then:
                                SaveRaiseStringExpectedButAtomFound ( 20170421195723 , ctsStringConstant )
                            ReadNextAtom
                    if CurPos . Flag <> cafSemicolon then:
                        SaveRaiseStringExpectedButAtomFound ( 20170421195726 , ';' )
                else if UpAtomIs ( 'CVAR' ) then:
                    ReadNextAtom
                    if CurPos . Flag <> cafSemicolon then:
                        SaveRaiseStringExpectedButAtomFound ( 20170421195728 , ';' )
                else if UpAtomIs ( 'SECTION' ) and not IsExternal then:
                    ReadNextAtom
                    if not AtomIsStringConstant then:
                        SaveRaiseStringExpectedButAtomFound ( 20170421195730 , ctsStringConstant )
                    ReadNextAtomIsChar ( ';' )
                else:
                    UndoReadNextAtom
                    break
            until false

procedure TPascalParserTool . ReadTypeNameAndDefinition:
    { after parsing CurPos is on semicolon

  examples:
    name = type;
    generic name<> = type;  // fpc style
    generic name<name>=type;  // this is the only case where >= are two operators
    name<name,name> = type;  // delphi style
    TTest19<T1: record; T2,T3: class; T4: constructor; T5: name> = type
}
    var
        TypeNode : TCodeTreeNode
        NamePos : TAtomPosition
        IsGeneric : Boolean
    CreateChildNode
    TypeNode := CurNode
    if ( Scanner . CompilerMode in [ cmOBJFPC , cmFPC ] ) and UpAtomIs ( 'GENERIC' ) then:
        IsGeneric := true
        CurNode . Desc := ctnGenericType
        ReadNextAtom
    else:
        IsGeneric := false
        CurNode . Desc := ctnTypeDefinition
    // read name
    AtomIsIdentifierSaveE ( 20180411194158 )
    ReadNextAtom
    if ( TypeNode . Desc = ctnGenericType ) and ( not AtomIsChar ( '<' ) ) then:
        SaveRaiseCharExpectedButAtomFound ( 20170421195732 , '<' )
    if AtomIsChar ( '<' ) and ( IsGeneric or ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) ) then:
        TypeNode . Desc := ctnGenericType
        // name
        CreateChildNode
        NamePos := LastAtoms . GetPriorAtom
        CurNode . StartPos := NamePos . StartPos
        CurNode . Desc := ctnGenericName
        CurNode . EndPos := NamePos . EndPos
        //debugln(['TPascalParserTool.ReadTypeNameAndDefinition Name="',copy(Src,NamePos.StartPos,NamePos.EndPos-NamePos.StartPos),'"']);
        EndChildNode
        // read generic parameter list
        ReadGenericParamList ( IsGeneric , true )
    // read =
    if ( CurPos . Flag <> cafEqual ) then:
        SaveRaiseCharExpectedButAtomFound ( 20170421195734 , '=' )
    // read type
    ReadNextAtom
    ParseType ( CurPos . StartPos )
    // read hint modifier
    if CurPos . Flag = cafWord then:
        ReadHintModifiers ( false )
    // read ;
    if CurPos . Flag <> cafSemicolon then:
        SaveRaiseCharExpectedButAtomFound ( 20170421195736 , ';' )
    // close ctnTypeDefinition, ctnGenericType
    CurNode . EndPos := CurPos . EndPos
    EndChildNode

function TPascalParserTool . ReadGenericParamList ( Must , AllowConstraints : boolean ; ParserFlags : TPascalParserFlags ) : boolean:
    { At start cursor is on <
  At end cursor is on atom after >

 Examples:
  <> = type;  // fpc style
  <name>=type;  // this is the only case where >= are two operators
  <name,name> = type;  // delphi style
  <T1: record; T2,T3: class; T4: constructor; T5: name> = type
  Fly<S: class, constructor>()
}
    Result := False
    if not AtomIsChar ( '<' ) then:
        if Must then:
            SaveRaiseCharExpectedButAtomFound ( 20171106143341 , '<' )
        exit
    else if not ( Scanner . CompilerMode in cmAllModesWithGeneric ) then:
        exit
    CreateChildNode ( ctnGenericParams , ParserFlags )
    ReadNextAtom
    //debugln(['TPascalParserTool.ReadGenericParamList START ctnGenericParams ',GetAtom]);
    if UpAtomIs ( 'CONST' ) then:
        // read const after <
        ReadNextAtom
    if AtomIsIdentifier then:
        CreateChildNode ( ctnGenericParameter , CurPos . EndPos , ParserFlags )
        ReadNextAtom
        repeat:
            // read name
            //debugln(['TPascalParserTool.ReadGenericParamList AFTER NAMESTART ctnGenericParams ',GetAtom]);
            if AtomIs ( '>=' ) then:
                // this is the rare case where >= are two separate atoms
                dec ( CurPos . EndPos )
            if CurPos . Flag in [ cafComma , cafSemicolon ] then:
                // read next name
                EndChildNode ( ParserFlags )
                ReadNextAtom
                if UpAtomIs ( 'CONST' ) then:
                    // read const after , or ;
                    ReadNextAtom
                if not AtomIsIdentifierSaveE ( 20180411194201 , ppDontRaiseExceptionOnError in ParserFlags ) then:
                    exit
                CreateChildNode ( ctnGenericParameter , CurPos . EndPos , ParserFlags )
                ReadNextAtom
            else if AtomIsChar ( '>' ) then:
                break
            else if AllowConstraints and ( CurPos . Flag = cafColon ) then:
                // read constraints: keyword(s) or types
                repeat:
                    ReadNextAtom
                    if CurPos . Flag <> cafNone then:
                        CreateChildNode ( ctnGenericConstraint , ParserFlags )

                    if UpAtomIs ( 'RECORD' ) or UpAtomIs ( 'CLASS' ) or UpAtomIs ( 'CONSTRUCTOR' ) then:
                        // keyword
                    else:
                        ReadTypeReference ( ParserFlags , False , False , [ ] , True )
                        UndoReadNextAtom
                    EndChildNode ( CurPos . EndPos , ParserFlags )
                    if not ( ppDontCreateNodes in ParserFlags ) then:
                        CurNode . EndPos := CurPos . EndPos

                    ReadNextAtom
                until CurPos . Flag <> cafComma

                if AtomIs ( '>=' ) then:
                    // this is the rare case where >= are two separate atoms
                    dec ( CurPos . EndPos )
                    break
                    // reached >
                else if AtomIsChar ( '>' ) then:
                    break

                if CurPos . Flag <> cafSemicolon then:
                    SaveRaiseCharExpectedButAtomFound ( 20170421195740 , '>' , ParserFlags )
                    exit
                // cursor is now on ;
            else:
                SaveRaiseCharExpectedButAtomFound ( 20170421195742 , '>' , ParserFlags )
                exit
        until false
        // close ctnGenericParameter
        EndChildNode ( ParserFlags )
    else:
        if AtomIs ( '>=' ) then:
            // this is the rare case where >= are two separate atoms
            dec ( CurPos . EndPos )
            LastAtoms . SetCurrent ( CurPos )
        if not AtomIsChar ( '>' ) then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195745 , '>' , ParserFlags )
            exit
    // close ctnGenericParams
    EndChildNode ( CurPos . EndPos , ParserFlags )
    ReadNextAtom
    Result := True

function TPascalParserTool . ReadBackGenericParamList ( AllowConstraints : boolean ) : boolean:
    var
        Start : TAtomPosition
    Result := False
    Start := CurPos
    if CurPos . StartPos <= 1 then:
        exit
    while ( CurPos . StartPos > 1 ) do:
        ReadPriorAtom
        // go before the ">"
        Result := AtomIsChar ( '<' )
        if Result then:
            exit

        if ( not AllowConstraints ) and ( CurPos . Flag in [ cafColon , cafSemicolon ] ) then:
            break

        if ( CurPos . Flag = cafRoundBracketClose ) or ( CurPos . Flag = cafEdgedBracketClose ) then:
            if not ReadBackTilBracketOpen ( False ) then:
                break

        if AtomIsChar ( '>' ) then:
            if not ReadBackGenericParamList ( False ) then:
                // must be a specialize
                break
            ReadPriorAtom

    CurPos := Start

procedure TPascalParserTool . ReadAttribute:
    { After reading CurPos is on atom ]

  Examples:
    [name]
    [name,name.name(),name(expr,expr),name(name=expr)]
}
    CreateChildNode
    CurNode . Desc := ctnAttribute
    ReadNextAtom
    repeat:
        if CurPos . Flag = cafEdgedBracketClose then:
            CurNode . EndPos := CurPos . EndPos
            EndChildNode
            exit
        else if CurPos . Flag = cafWord then:
            CreateChildNode
            CurNode . Desc := ctnAttribParam
            ReadTypeReference ( true )
            if CurPos . Flag = cafRoundBracketOpen then:
                CreateChildNode
                CurNode . Desc := ctnParamsRound
                ReadTilBracketClose ( true )
                CurNode . EndPos := CurPos . EndPos
                EndChildNode
                ReadNextAtom
            CurNode . EndPos := CurPos . EndPos
            EndChildNode
        else if CurPos . Flag = cafComma then:
            ReadNextAtom
        else:
            SaveRaiseCharExpectedButAtomFound ( 20171113155128 , ']' )
    until false

procedure TPascalParserTool . FixLastAttributes:
    { If CurNode.LastChild.LastChild is ctnAttribute move it to the parent.

For example:
type
  T = char;
[Safe]
[Weak]
procedure DoIt;
}
    var
        LastSection , Attr , Next : TCodeTreeNode
    LastSection := CurNode . LastChild
    if LastSection = nil then:
        exit
    if LastSection . LastChild = nil then:
        exit
    Attr := LastSection . LastChild
    if Attr . Desc <> ctnAttribute then:
        exit
    while ( Attr . PriorBrother <> nil ) and ( Attr . PriorBrother . Desc = ctnAttribute ) do:
        Attr := Attr . PriorBrother
    repeat:
        Next := Attr . NextBrother
        Tree . RemoveNode ( Attr )
        Tree . AddNodeAsLastChild ( CurNode , Attr )
        Attr := Next
    until Attr = nil

function TPascalParserTool . ReadTypeReference ( CreateNodes : boolean ; Extract : boolean ; Copying : boolean ; const Attr : TProcHeadAttributes ; ForceCreateSpecializeSubNodes : Boolean ) : boolean:
    if CreateNodes then:
        Result := ReadTypeReference ( [ ] , Extract , Copying , Attr , ForceCreateSpecializeSubNodes )
    else:
        Result := ReadTypeReference ( [ ppDontCreateNodes ] , Extract , Copying , Attr , ForceCreateSpecializeSubNodes )

function TPascalParserTool . ReadTypeReference ( ParserFlags : TPascalParserFlags ; Extract : boolean ; Copying : boolean ; const Attr : TProcHeadAttributes ; ForceCreateSpecializeSubNodes : Boolean ) : boolean:
    { After reading CurPos is on atom behind the identifier

  Examples:
    TButton
    controls.TButton
    TGenericClass<TypeRef,TypeRef>
    TGenericClass<TypeRef,TypeRef>.TNestedClass<TypeRef>
    specialize TGenericClass<TypeRef,TypeRef>
    atype<char>.subtype
    TFoo.specialize atype<char>.subtype
}

    var
        LastEnd : Integer

    procedure Next; inline:
        LastEnd := CurPos . EndPos
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( Copying , Attr )

    var
        Cnt , p : Integer
        ParserFlagsSpecialize : TPascalParserFlags
    if Is_TypeOf_Start then:
        // type of operand
        Result := Read_TypeOf_Operand ( ParserFlags , Extract , Copying , Attr )
        exit
    Result := False
    ParserFlagsSpecialize := ParserFlags
    if ForceCreateSpecializeSubNodes then:
        Exclude ( ParserFlagsSpecialize , ppDontCreateNodes )
    if ( Scanner . CompilerMode = cmOBJFPC ) and UpAtomIs ( 'SPECIALIZE' ) then:
        (* If ForceCreateSpecializeSubNodes then the specialize can be closed.
       The surrounding node of the caller can handle multiple specialize children
    *)
        ReadSpecialize ( ParserFlagsSpecialize , Extract , Copying , Attr , not ( ppDontCreateNodes in ParserFlags ) )
        if not ( ppDontCreateNodes in ParserFlags ) then:
            LastEnd := CurNode . EndPos
        // if CreateNodes then: CurNode is not yet closed;
    else:
        CreateChildNode ( ctnIdentifier , CurPos . EndPos , ParserFlags )
        Next
        p := CurPos . StartPos
    Cnt := 1
    while CurPos . Flag = cafPoint do:
        Next
        if ( Scanner . CompilerMode = cmOBJFPC ) and UpAtomIs ( 'SPECIALIZE' ) then:
            ReadSpecialize ( ParserFlagsSpecialize , Extract , Copying , Attr )
            if not ( ppDontCreateNodes in ParserFlags ) then:
                LastEnd := CurNode . LastChild . EndPos
            inc ( Cnt , 1 )
        else:
            if not AtomIsIdentifierSaveE ( 20180411194207 , not ( ppDontRaiseExceptionOnError in ParserFlags ) ) then:
                exit
            Next
            inc ( Cnt , 2 )
    if AtomIsChar ( '<' ) then:
        if ( ( Cnt = 1 ) and LastUpAtomIs ( 1 , 'STRING' ) ) or ( ( Cnt = 3 ) and LastUpAtomIs ( 3 , 'SYSTEM' ) and LastUpAtomIs ( 1 , 'STRING' ) ) then:
            // e.g. string<codepage>
            ReadAnsiStringParams ( Extract , Copying , Attr , ParserFlags )
            Next
        else if ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) then:
            repeat:
                // e.g. atype<params>
                if CurPos . StartPos = p then:
                    // convert current node
                    if not ( ppDontCreateNodes in ParserFlagsSpecialize ) then:
                        CurNode . Desc := ctnSpecialize
                        CreateChildNode ( ctnSpecializeType )
                        CurNode . StartPos := CurNode . Parent . StartPos
                        EndChildNode ( CurPos . StartPos )
                    ReadSpecializeParams ( ParserFlagsSpecialize , Extract , Copying , Attr )
                    Next
                else:
                    // create sub-node
                    ReadSpecialize ( ParserFlagsSpecialize , Extract , Copying , Attr )
                    if not ( ppDontCreateNodes in ParserFlags ) then:
                        LastEnd := CurNode . LastChild . EndPos
                while CurPos . Flag = cafPoint do:
                    // e.g. atype<params>.subtype
                    Next
                    if not AtomIsIdentifierSaveE ( 20180411194209 , not ( ppDontRaiseExceptionOnError in ParserFlags ) ) then:
                        exit
                    Next
                // e.g. atype<params>.subtype.nested_gen<params>
                if not AtomIsChar ( '<' ) then:
                    break
            until false
    EndChildNode ( LastEnd , ParserFlags )
    Result := True

procedure TPascalParserTool . ReadClassInterfaceContent:
    var
        IntfDesc : TCodeTreeNodeDesc
        IsJVM : Boolean
    IntfDesc := CurNode . Desc
    // read content
    ReadNextAtom
    if ( CurPos . Flag <> cafSemicolon ) then:
        // definition, not forward
        if CurPos . Flag = cafWord then:
            if UpAtomIs ( 'EXTERNAL' ) then:
                IsJVM := Scanner . Values . IsDefined ( 'CPUJVM' )
                if IsJVM or ( IntfDesc = ctnObjCProtocol ) then:
                    // objcprotocol external [name '']
                    // cpujvm: class external '' [name '']
                    CreateChildNode
                    CurNode . Desc := ctnClassExternal
                    ReadNextAtom
                    if IsJVM then:
                        ReadConstant ( true , false , [ ] )
                    if UpAtomIs ( 'NAME' ) then:
                        ReadNextAtom
                        ReadConstant ( true , false , [ ] )
                    CurNode . EndPos := CurPos . StartPos
                    EndChildNode
        if ( CurPos . Flag = cafRoundBracketOpen ) then:
            // read inheritage brackets
            ReadClassInheritance ( true )
            ReadNextAtom
        if IntfDesc = ctnObjCProtocol then:
            // start the first class section (the one without a keyword)
            CreateChildNode
            CurNode . Desc := ctnClassRequired
        else if IntfDesc in [ ctnClassInterface , ctnDispinterface ] then:
            if CurPos . Flag = cafEdgedBracketOpen then:
                ReadGUID
        if CurPos . Flag <> cafSemicolon then:
            // parse till "end" of interface/dispinterface/objcprotocol
            repeat:
                if not ParseInnerClass ( CurPos . StartPos , IntfDesc ) then:
                    if CurPos . Flag <> cafEnd then:
                        SaveRaiseStringExpectedButAtomFound ( 20170421195747 , 'end' )
                    break
                ReadNextAtom
            until false
        // end last sub section
        if CurNode . Desc in AllClassSubSections then:
            CurNode . EndPos := CurPos . StartPos
            EndChildNode
        // end last class section (public, private, ...)
        if CurNode . Desc in AllClassSections then:
            CurNode . EndPos := CurPos . StartPos
            EndChildNode
    else:
        // forward definition
        CurNode . SubDesc := CurNode . SubDesc + ctnsForwardDeclaration
    if CurPos . Flag = cafEND then:
        ReadNextAtom
        if CurPos . Flag = cafSemicolon then:
            ReadNextAtom
        // read post modifiers
        if UpAtomIs ( 'EXTERNAL' ) then:
            ReadNextAtom
            if UpAtomIs ( 'NAME' ) then:
                ReadNextAtom
                ReadConstant ( true , false , [ ] )
        // read hint modifier
        if CurPos . Flag = cafWord then:
            ReadHintModifiers ( false )
        if CurPos . Flag <> cafSemicolon then:
            UndoReadNextAtom
    // close class interface
    CurNode . EndPos := CurPos . EndPos
    EndChildNode

function TPascalParserTool . KeyWordFuncTypePacked : boolean:
    ReadNextAtom
    if ( CurPos . StartPos > SrcLen ) or ( not PackedTypesKeyWordFuncList . DoIdentifier ( @ Src [ CurPos . StartPos ] ) ) then:
        SaveRaiseStringExpectedButAtomFound ( 20170421195750 , '"record"' )
    Result := ParseType ( CurPos . StartPos )

function TPascalParserTool . KeyWordFuncTypeBitPacked : boolean:
    ReadNextAtom
    if ( CurPos . StartPos > SrcLen ) or ( not BitPackedTypesKeyWordFuncList . DoIdentifier ( @ Src [ CurPos . StartPos ] ) ) then:
        SaveRaiseStringExpectedButAtomFound ( 20170421195752 , '"array"' )
    Result := ParseType ( CurPos . StartPos )

function TPascalParserTool . KeyWordFuncSpecialize : boolean:
    ReadTypeReference ( True )
    Result := true

function TPascalParserTool . KeyWordFuncTypeClass : boolean:
    // class, object, record
    var
        ClassAtomPos : TAtomPosition
        ContextDesc : Word
        IsForward : Boolean
        ClassDesc : TCodeTreeNodeDesc
        ClassNode : TCodeTreeNode
        IsHelper , IsBasicRecord : Boolean
        HelperForNode : TCodeTreeNode
    //debugln(['TPascalParserTool.KeyWordFuncTypeClass START ',GetAtom,' ',CleanPosToStr(CurPos.StartPos),' ',CurNode.DescAsString]);
    // class or 'class of' start found
    IsBasicRecord := false
    if UpAtomIs ( 'CLASS' ) then:
        ClassDesc := ctnClass
    else if UpAtomIs ( 'OBJECT' ) then:
        ClassDesc := ctnObject
    else if UpAtomIs ( 'RECORD' ) then:
        ClassDesc := ctnRecordType
        IsBasicRecord := not ( cmsAdvancedRecords in Scanner . CompilerModeSwitches )
    else if UpAtomIs ( 'OBJCCLASS' ) then:
        ClassDesc := ctnObjCClass
    else if UpAtomIs ( 'OBJCCATEGORY' ) then:
        ClassDesc := ctnObjCCategory
    else if UpAtomIs ( 'CPPCLASS' ) then:
        ClassDesc := ctnCPPClass
    else if UpAtomIs ( 'TYPE' ) then:
        ClassDesc := ctnTypeType
    else:
        SaveRaiseStringExpectedButAtomFound ( 20170421195754 , 'class' )
    ContextDesc := CurNode . Desc
    //debugln(['TPascalParserTool.KeyWordFuncTypeClass ContextDesc=',NodeDescToStr(ContextDesc),' ClassDesc=',NodeDescToStr(ClassDesc),' CurNode=',CurNode.DescAsString,' CurNode.Parent=',CurNode.Parent.DescAsString]);
    // packed class, bitpacked object
    if LastUpAtomIs ( 0 , 'PACKED' ) or LastUpAtomIs ( 0 , 'BITPACKED' ) then:
        ClassAtomPos := LastAtoms . GetPriorAtom
    else:
        ClassAtomPos := CurPos
    ReadNextAtom
    if ( not ( ClassDesc in [ ctnRecordType , ctnTypeType ] ) ) and ( not ( ( ClassDesc = ctnClass ) and UpAtomIs ( 'OF' ) ) ) then:
        if not ( ContextDesc in [ ctnTypeDefinition , ctnGenericType ] ) then:
            UndoReadNextAtom
            SaveRaiseExceptionFmt ( 20170421195127 , ctsAnonymDefinitionsAreNotAllowed , [ GetAtom ] )
        if CurNode . Parent . Desc <> ctnTypeSection then:
            UndoReadNextAtom
            SaveRaiseExceptionFmt ( 20170421195129 , ctsNestedDefinitionsAreNotAllowed , [ GetAtom ] )
    CreateChildNode
    ClassNode := CurNode
    CurNode . Desc := ClassDesc
    CurNode . StartPos := ClassAtomPos . StartPos
    IsForward := true
    IsHelper := false
    if ( ClassDesc = ctnClass ) and UpAtomIs ( 'OF' ) then:
        // class of
        IsForward := false
        ClassDesc := ctnClassOfType
        CurNode . Desc := ctnClassOfType
        ReadNextAtom
        AtomIsIdentifierSaveE ( 20180411194212 )
        CreateChildNode
        CurNode . Desc := ctnIdentifier
        CurNode . EndPos := CurPos . EndPos
        ReadNextAtom
        while CurPos . Flag = cafPoint do:
            // TMyClassClass = class of unit1.TMyClass
            ReadNextAtom
            AtomIsIdentifierSaveE ( 20250403202500 )
            CurNode . EndPos := CurPos . EndPos
            ReadNextAtom
        EndChildNode
        ReadHintModifiers ( False )
        if ( CurPos . Flag <> cafSemicolon ) and not ( ( ClassNode . Parent . Desc in [ ctnVarDefinition , ctnConstDefinition ] ) and ( CurPos . Flag = cafEqual ) ) then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195756 , ';' )
    else:
        if CurPos . Flag = cafWord then:
            if ( ClassDesc in [ ctnClass , ctnObject ] ) and UpAtomIs ( 'SEALED' ) then:
                CreateChildNode
                CurNode . Desc := ctnClassSealed
                CurNode . EndPos := CurPos . EndPos
                EndChildNode
                ReadNextAtom
            else if ( ClassDesc in [ ctnClass , ctnObject ] ) and UpAtomIs ( 'ABSTRACT' ) then:
                CreateChildNode
                CurNode . Desc := ctnClassAbstract
                CurNode . EndPos := CurPos . EndPos
                EndChildNode
                ReadNextAtom
            if UpAtomIs ( 'EXTERNAL' ) then:
                if ( ClassDesc in [ ctnObjCClass , ctnObjCCategory ] ) or ( cmsExternalClass in Scanner . CompilerModeSwitches ) or Scanner . Values . IsDefined ( 'CPUJVM' ) then:
                    // objcclass external [name '']
                    // cpujvm: class external '' [name '']
                    // externalclass: class external [''] name ''
                    CreateChildNode
                    CurNode . Desc := ctnClassExternal
                    ReadNextAtom
                    if Scanner . Values . IsDefined ( 'CPUJVM' ) then:
                        ReadConstant ( true , false , [ ] )
                    if UpAtomIs ( 'NAME' ) then:
                        ReadNextAtom
                        ReadConstant ( true , false , [ ] )
                    CurNode . EndPos := CurPos . StartPos
                    EndChildNode
                    IsForward := false
            else if UpAtomIs ( 'HELPER' ) and ( ClassDesc in [ ctnClass , ctnRecordType , ctnTypeType ] ) then:
                IsHelper := true
                case ClassDesc of:
                    ctnClass:
                        CurNode . Desc := ctnClassHelper
                    ctnRecordType:
                        CurNode . Desc := ctnRecordHelper
                    ctnTypeType:
                        CurNode . Desc := ctnTypeHelper
                    else:
                        SaveRaiseExceptionFmt ( 20170421195131 , ctsHelperIsNotAllowed , [ GetAtom ] )
                ClassDesc := CurNode . Desc
                ReadNextAtom
        if ( CurPos . Flag = cafRoundBracketOpen ) then:
            // read inheritage brackets
            IsForward := false
            ReadClassInheritance ( true )
            ReadNextAtom
        if IsHelper then:
            if not UpAtomIs ( 'FOR' ) then:
                SaveRaiseStringExpectedButAtomFound ( 20170421195800 , 'for' )
            CreateChildNode
            CurNode . Desc := ctnHelperFor
            HelperForNode := CurNode
            CreateChildNode
            CurNode . Desc := ctnIdentifier
            repeat:
                ReadNextAtom
                if CurNode . StartPos = HelperForNode . StartPos then:
                    CurNode . StartPos := CurPos . StartPos
                AtomIsIdentifierSaveE ( 20180411194215 )
                CurNode . EndPos := CurPos . EndPos
                HelperForNode . EndPos := CurPos . EndPos
                ReadNextAtom
            until CurPos . Flag <> cafPoint
            EndChildNode
            EndChildNode
    if CurPos . Flag = cafSemicolon then:
        if ( ClassDesc in AllClassObjects ) then:
            if IsForward then:
                // forward class definition found
                ClassNode . SubDesc := ClassNode . SubDesc or ctnsForwardDeclaration
            else:
                // very short class found e.g. = class(TAncestor);
                CreateChildNode
                if ClassDesc in [ ctnClass , ctnObjCClass ] then:
                    CurNode . Desc := ctnClassPublished
                else:
                    CurNode . Desc := ctnClassPublic
                EndChildNode ( CurPos . StartPos )
    else if ClassDesc <> ctnClassOfType then:
        // start the first class section (the one without a keyword)
        CreateChildNode
        if ClassDesc in [ ctnClass , ctnObjCClass ] then:
            CurNode . Desc := ctnClassPublished
        else:
            CurNode . Desc := ctnClassPublic
        CurNode . StartPos := LastAtoms . GetPriorAtom . EndPos
        // parse till "end" of class/object
        if IsBasicRecord then:
            repeat:
                //DebugLn(['TPascalParserTool.KeyWordFuncTypeClass Atom=',GetAtom,' ',CurPos.StartPos>=ClassNode.EndPos]);
                if not ParseInnerBasicRecord ( CurPos . StartPos ) then:
                    if CurPos . Flag <> cafEnd then:
                        SaveRaiseStringExpectedButAtomFound ( 20190626160145 , 'end' )
                    break
                ReadNextAtom
            until false
        else:
            repeat:
                //DebugLn(['TPascalParserTool.KeyWordFuncTypeClass Atom=',GetAtom,' ',CurPos.StartPos>=ClassNode.EndPos]);
                if not ParseInnerClass ( CurPos . StartPos , ClassDesc ) then:
                    if CurPos . Flag <> cafEnd then:
                        SaveRaiseStringExpectedButAtomFound ( 20170421195803 , 'end' )
                    break
                ReadNextAtom
            until false
        // end last sub section
        if CurNode . Desc in AllClassSubSections then:
            CurNode . EndPos := CurPos . StartPos
            EndChildNode
        // end last class section (public, private, ...)
        CurNode . EndPos := CurPos . StartPos
        EndChildNode
    if CurPos . Flag = cafEND then:
        // read extra flags
        ReadNextAtom
    // read hint modifier
    if CurPos . Flag = cafWord then:
        ReadHintModifiers ( false )
    if CurPos . Flag = cafSemicolon then:
        ReadNextAtom
    // read post modifiers
    if IsForward and UpAtomIs ( 'EXTERNAL' ) then:
        ReadNextAtom
        if UpAtomIs ( 'NAME' ) then:
            ReadNextAtom
            ReadConstant ( true , false , [ ] )
    // read record align.
    if ( ClassDesc = ctnRecordType ) and IsForward and UpAtomIs ( 'ALIGN' ) then:
        ReadNextAtom
        ReadConstant ( true , false , [ ] )
    if CurPos . Flag <> cafSemicolon then:
        UndoReadNextAtom
    // close class
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    // place cursor on atom behind
    if CurPos . Flag <> cafSemicolon then:
        ReadNextAtom
    //debugln(['TPascalParserTool.KeyWordFuncTypeClass END ',GetAtom,' ',CleanPosToStr(CurPos.StartPos),' CurNode=',CurNode.DescAsString]);
    Result := true

function TPascalParserTool . KeyWordFuncTypeClassInterface ( IntfDesc : TCodeTreeNodeDesc ) : boolean:
    // class interface, dispinterface
    if not ( CurNode . Desc in [ ctnTypeDefinition , ctnGenericType ] ) then:
        SaveRaiseExceptionFmt ( 20170421195133 , ctsAnonymDefinitionsAreNotAllowed , [ 'interface' ] )
    if CurNode . Parent . Desc <> ctnTypeSection then:
        SaveRaiseExceptionFmt ( 20170421195135 , ctsNestedDefinitionsAreNotAllowed , [ 'interface' ] )
    // class interface start found
    CreateChildNode
    CurNode . Desc := IntfDesc
    ReadClassInterfaceContent
    Result := true

function TPascalParserTool . KeyWordFuncTypeArray : boolean:
    {
  examples:
    array of ...
    array[SubRange] of ...
    array[SubRange,SubRange,...] of ...
    array[Subrange];  // without "of" means array of byte
}

    function ReadElemType : boolean:
        var
            EndOfType : integer
        if CurPos . Flag in [ cafSemicolon , cafRoundBracketClose , cafEdgedBracketClose ] then:
            // array[] without "of" means array[] of byte
            CurNode . EndPos := CurPos . StartPos
            EndChildNode
            // close array
            Result := true
        else:
            if not UpAtomIs ( 'OF' ) then:
                SaveRaiseStringExpectedButAtomFound ( 20170425090708 , '"of"' )
            ReadNextAtom
            EndOfType := CurPos . EndPos
            Result := ParseType ( CurPos . StartPos )
            if CurNode . Desc = ctnRangedArrayType then:
                CurNode . EndPos := EndOfType
                // note: ParseType has different ending than ReadTillTypeEnd
                if ( CurNode . LastChild <> nil ) and ( CurNode . LastChild . Desc = ctnTypeOf ) then:
                    CurNode . EndPos := CurNode . LastChild . EndPos
                // e.g. array[1..2] of type of w
            else:
                CurNode . EndPos := CurPos . StartPos
            EndChildNode
            // close array

    function ReadIndexType : boolean:
        ReadNextAtom
        CreateChildNode
        CurNode . Desc := ctnRangeType
        ReadSubRange ( true )
        CurNode . EndPos := LastAtoms . GetPriorAtom . EndPos
        EndChildNode
        // close ctnRangeType
        if CurPos . Flag = cafComma then:
            // "array [T1,T2]" is equal to "array [T1] of array [T2]"
            // so they should be parsed to the same CodeTree
            CreateChildNode
            CurNode . Desc := ctnRangedArrayType
            Result := ReadIndexType ( )
            CurNode . EndPos := LastAtoms . GetPriorAtom . EndPos
            EndChildNode
            // close ctnRangedArrayType
        else:
            if CurPos . Flag <> cafEdgedBracketClose then:
                SaveRaiseCharExpectedButAtomFound ( 20170425090712 , ']' )
            ReadNextAtom
            CurNode . EndPos := LastAtoms . GetPriorAtom . EndPos
            Result := ReadElemType

    CreateChildNode
    // first set the type to open array (an array type without brackets)
    CurNode . Desc := ctnOpenArrayType
    ReadNextAtom
    if ( CurPos . Flag = cafEdgedBracketOpen ) then:
        CurNode . Desc := ctnRangedArrayType
        Result := ReadIndexType
        exit
    Result := ReadElemType

function TPascalParserTool . KeyWordFuncTypeProc : boolean:
    {
  Read a procedure type
  examples:
    procedure;
    procedure of object;
    procedure(ParmList) of object;
    function(ParmList):SimpleType of object;
    procedure; cdecl; popstack; register; pascal; stdcall;
    type p = procedure(Bla) of object; deprecated 'Use another';
    var p: procedure(Bla) of object = nil;

  NodEnd:
  Include the finishing semicolon, but don't include finishing = or )
}
    var
        IsFunction , EqualFound , IsReferenceTo , IsVarOrConst , CanHaveHints : boolean
        n : TCodeTreeNode
        NodeEnd : Integer
    Result := false
    IsReferenceTo := CurNode . Desc = ctnReferenceTo
    n := CurNode
    if IsReferenceTo then:
        n := n . Parent
    IsVarOrConst := ( n <> nil ) and ( ( n . Desc = ctnVarDefinition ) or ( n . Desc = ctnConstDefinition ) )
    IsFunction := UpAtomIs ( 'FUNCTION' )
    CreateChildNode
    CurNode . Desc := ctnProcedureType
    NodeEnd := CurPos . EndPos
    ReadNextAtom
    CreateChildNode
    CurNode . Desc := ctnProcedureHead
    if ( CurPos . Flag = cafRoundBracketOpen ) then:
        // read parameter list
        if ReadParamList ( true , false , [ phpCreateNodes ] ) then:
            NodeEnd := CurNode . LastChild . EndPos
    if IsFunction then:
        if ( CurPos . Flag = cafColon ) then:
            ReadNextAtom
            NodeEnd := CurPos . EndPos
            if ReadTypeReference ( true ) then:
                NodeEnd := CurNode . LastChild . EndPos
        else:
            SaveRaiseCharExpectedButAtomFound ( 20170421195810 , ':' )
    if ( not IsReferenceTo ) and UpAtomIs ( 'OF' ) then:
        if not ReadNextUpAtomIs ( 'OBJECT' ) then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195812 , '"object"' )
        NodeEnd := CurPos . EndPos
        ReadNextAtom

    if ( CurPos . Flag = cafEqual ) and IsVarOrConst then:
        // for example  'const f: procedure = nil;'
    else:
        CanHaveHints := True
        if CurPos . Flag = cafSemicolon then:
            NodeEnd := CurPos . EndPos
            ReadNextAtom
            EqualFound := ( CurPos . Flag = cafEqual ) and IsVarOrConst
            if IsVarOrConst then:
                CanHaveHints := False
        else if ( CurPos . Flag = cafEqual ) then:
            EqualFound := true
        else:
            EqualFound := false
        if not EqualFound then:
            // read modifiers
            repeat:
                if CanHaveHints then:
                    if ReadHintModifiers ( not IsVarOrConst ) then:
                        NodeEnd := CurNode . LastChild . EndPos
                        if CurPos . Flag = cafSemicolon then:
                            NodeEnd := CurPos . EndPos
                            if IsVarOrConst then:
                                CanHaveHints := False
                            ReadNextAtom
                        if ( CurPos . Flag = cafEqual ) and IsVarOrConst then:
                            break
                // already checked, and may not be allowed in var/const section if semicolon was encountered
                if ( CurPos . StartPos > SrcLen ) or WordIsModifier or ( not IsKeyWordProcedureTypeSpecifier . DoIdentifier ( @ Src [ CurPos . StartPos ] ) ) then:
                    UndoReadNextAtom
                    break
                if not IsReferenceTo then:
                    if UpAtomIs ( 'IS' ) then:
                        ReadNextAtom
                        NodeEnd := CurPos . EndPos
                        if not UpAtomIs ( 'NESTED' ) then:
                            SaveRaiseStringExpectedButAtomFound ( 20170421195814 , 'nested' )
                    else if UpAtomIs ( 'OF' ) then:
                        ReadNextAtom
                        NodeEnd := CurPos . EndPos
                        if not UpAtomIs ( 'OBJECT' ) then:
                            SaveRaiseStringExpectedButAtomFound ( 20170421195816 , 'object' )
                ReadNextAtom
                if CurPos . Flag <> cafSemicolon then:
                    if ( CurPos . Flag = cafEqual ) then:
                        break
                    // delphi/fpc allow proc modifiers without semicolons
                    if ( CurPos . StartPos > SrcLen ) or ( not IsKeyWordProcedureTypeSpecifier . DoIdentifier ( @ Src [ CurPos . StartPos ] ) ) then:
                        SaveRaiseCharExpectedButAtomFound ( 20170421195819 , ';' )
                    UndoReadNextAtom
                else:
                    NodeEnd := CurPos . EndPos
                ReadNextAtom
                if ( CurPos . Flag = cafEqual ) and IsVarOrConst then:
                    break
            until false
    if CurNode . StartPos > NodeEnd then:
        CurNode . StartPos := NodeEnd
    // empty proc head
    EndChildNode ( NodeEnd )
    EndChildNode ( NodeEnd )
    Result := true

function TPascalParserTool . KeyWordFuncTypeReferenceTo : boolean:
    if ( Scanner . CompilerModeSwitches * [ cmsFunctionReferences , cmsCBlocks ] <> [ ] ) or ( Scanner . PascalCompiler = pcPas2js ) then:
        CreateChildNode
        CurNode . Desc := ctnReferenceTo
        if not ReadNextUpAtomIs ( 'TO' ) then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195821 , '"to"' )
        ReadNextAtom
        if ( not UpAtomIs ( 'PROCEDURE' ) ) and ( not UpAtomIs ( 'FUNCTION' ) ) then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195824 , '"procedure"' )
        Result := KeyWordFuncTypeProc
        EndChildNode ( CurNode . LastChild . EndPos )
    else:
        Result := KeyWordFuncTypeDefault

function TPascalParserTool . KeyWordFuncTypeSet : boolean:
    {
  examples:
    set of Identifier;
    set of SubRange;
}
    CreateChildNode
    CurNode . Desc := ctnSetType
    if not ReadNextUpAtomIs ( 'OF' ) then:
        SaveRaiseStringExpectedButAtomFound ( 20170421195827 , '"of"' )
    ReadNextAtom
    if Is_TypeOf_Start then:
        Result := Read_TypeOf_Operand ( [ ] )
    else:
        Result := KeyWordFuncTypeDefault
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    Result := true

function TPascalParserTool . KeyWordFuncTypeLabel : boolean:
    // 'label;'
    CreateChildNode
    CurNode . Desc := ctnLabel
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    ReadNextAtom
    Result := true

function TPascalParserTool . KeyWordFuncTypeType : boolean:
    // 'type identifier' or 'type of operand'
    var
        StartPos : Integer
    StartPos := CurPos . StartPos
    ReadNextAtom
    if UpAtomIs ( 'HELPER' ) then:
        UndoReadNextAtom
        Result := KeyWordFuncTypeClass
    else if UpAtomIs ( 'OF' ) and AllowTypeInquiry then:
        // type of operand
        UndoReadNextAtom
        Result := Read_TypeOf_Operand ( [ ] )
    else:
        CreateChildNode
        CurNode . StartPos := StartPos
        CurNode . Desc := ctnTypeType
        Result := ParseType ( CurPos . StartPos )
        CurNode . EndPos := CurPos . EndPos
        EndChildNode
        Result := true

function TPascalParserTool . KeyWordFuncTypeFile : boolean:
    // 'file' or 'file of <type>'
    CreateChildNode
    CurNode . Desc := ctnFileType
    if ReadNextUpAtomIs ( 'OF' ) then:
        ReadNextAtom
        Result := ParseType ( CurPos . StartPos )
        if not Result then:
            exit
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    Result := true

function TPascalParserTool . KeyWordFuncTypePointer : boolean:
    // '^Identifier'
    CreateChildNode
    CurNode . Desc := ctnPointerType
    ReadNextAtom
    Result := ParseType ( CurPos . StartPos )
    CurNode . EndPos := CurPos . EndPos
    EndChildNode

function TPascalParserTool . KeyWordFuncTypeDefault : boolean:
    { check for enumeration, subrange and identifier types

  examples:
    integer
    1..3
    (a,b:=3,c=4)
    (a)..4
    Low(integer)..High(integer)
    'a'..'z'
}
    var
        SubRangeOperatorFound : boolean

    procedure ReadTillTypeEnd:
        // read till ';', ':', ')', '=', 'end'
        while ( CurPos . StartPos <= SrcLen ) do:
            if ( CurPos . Flag in [ cafSemicolon , cafColon , cafRoundBracketClose , cafEqual , cafEdgedBracketClose ] ) or ( AtomIsKeyWord and ( not IsKeyWordInConstAllowed . DoIdentifier ( @ Src [ CurPos . StartPos ] ) ) ) then:
                break
            if ( CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] ) then:
                ReadTilBracketClose ( true )
            else if AtomIs ( '..' ) then:
                if SubRangeOperatorFound then:
                    SaveRaiseException ( 20170421195139 , ctsUnexpectedSubRangeOperatorFound )
                SubRangeOperatorFound := true
            ReadNextAtom

    // TPascalParserTool.KeyWordFuncTypeDefault: boolean
    var
        SavePos : TAtomPosition
    SavePos := CurPos
    SubRangeOperatorFound := false
    ReadTillTypeEnd
    if SubRangeOperatorFound then:
        // a subrange
        CreateChildNode
        CurNode . StartPos := SavePos . StartPos
        CurNode . Desc := ctnRangeType
        CurNode . EndPos := CurPos . StartPos
        EndChildNode
    else:
        MoveCursorToAtomPos ( SavePos )
        if CurPos . Flag in AllCommonAtomWords then:
            AtomIsIdentifierSaveE ( 20180411194224 )
            ReadTypeReference ( true )
            if ( CurNode . LastChild <> nil ) and ( CurNode . LastChild . Desc = ctnIdentifier ) then:
                while ( CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] ) do:
                    // e.g. string[expr]
                    ReadTilBracketClose ( true )
                    ReadNextAtom
                    CurNode . EndPos := CurPos . StartPos
        else:
            // an enum or syntax error
            if ( CurPos . Flag = cafRoundBracketOpen ) then:
                // an enumeration -> read all enums
                CreateChildNode
                CurNode . Desc := ctnEnumerationType
                repeat:
                    ReadNextAtom
                    // read enum name
                    if ( CurPos . Flag = cafRoundBracketClose ) then:
                        break
                    AtomIsIdentifierSaveE ( 20180411194228 )
                    CreateChildNode
                    CurNode . Desc := ctnEnumIdentifier
                    CurNode . EndPos := CurPos . EndPos
                    EndChildNode
                    // close enum node
                    ReadNextAtom
                    if AtomIs ( ':=' ) or ( CurPos . Flag = cafEqual ) then:
                        // read ordinal value
                        ReadNextAtom
                        ReadConstant ( true , false , [ ] )
                    if ( CurPos . Flag = cafRoundBracketClose ) then:
                        break
                    if ( CurPos . Flag <> cafComma ) then:
                        SaveRaiseCharExpectedButAtomFound ( 20170421195839 , ')' )
                until false
                CurNode . EndPos := CurPos . EndPos
                EndChildNode
                ReadNextAtom
            else:
                SaveRaiseException ( 20170421195144 , ctsInvalidType )
    Result := true

function TPascalParserTool . KeyWordFuncTypeRecordCase : boolean:
    var
        IsProcedure : boolean
        { after parsing CurPos is on the 'end' or the ')'

  record
    i: packed record
         j: integer;
         k: record end;
         case y: integer of
           0: (a: integer deprecated);
           1,2,3: (b: array[char] of char; c: char);
           3: ( d: record
                     case byte of
                       10: (i: integer; );
                       11: (y: byte);
                   end; );
           4: (e: integer;
               case enum:(one, two, three) of
                  one:(F: Integer);
                  two:(D: Byte);
                  three:(Z:PChar);
               );
       end;
  end;
  record
    field1:string;
    field2:integer;
    case integer of
      1:(pp1:procedure());
      2:(fp1:function(a:integer;b:boolean):boolean);
      3:(pp2:procedure(aa:integer;bb:boolean);cdecl;deprecated;);
      4:(pp3:procedure deprecated; bb1:boolean);
      5:(fp2:function(a:integer;b:boolean):boolean; bbb:integer);
      6:(fp3:function(a:integer;b:boolean):boolean of object);
      7:(pp4:procedure (a:integer);cdecl deprecated;);
      8:(pp5:procedure;cdecl;);
  end;
}
        {off $DEFINE VerboseRecordCase}
    procedure RaiseCaseOnlyAllowedInRecords:
        //debugln(['RaiseCaseOnlyAllowedInRecords ',CurNode.DescAsString]);
        SaveRaiseException ( 20170421195148 , 'Case only allowed in records' )

    if not UpAtomIs ( 'CASE' ) then:
        SaveRaiseException ( 20170421195151 , '[TPascalParserTool.KeyWordFuncTypeRecordCase] ' + 'internal error' )
    if ( CurNode . Desc in [ ctnRecordVariant , ctnVarSection , ctnClassClassVar ] ) or ( ( CurNode . Desc in AllClassSections ) and ( CurNode . Parent . Desc = ctnRecordType ) ) then:
        // ok
    else:
        RaiseCaseOnlyAllowedInRecords
    CreateChildNode
    CurNode . Desc := ctnRecordCase
    {$IFDEF VerboseRecordCase}
    debugln ( [ 'TPascalParserTool.KeyWordFuncTypeRecordCase START case="' , GetAtom , '"' ] )
    {$ENDIF}
    ReadNextAtom
    // read ordinal type
    { case a of
    case a:b of
    case a:b.c of
    case a:(b,c) of
  }
    AtomIsIdentifierSaveE ( 20180411194230 )
    CreateChildNode
    CurNode . Desc := ctnIdentifier
    {$IFDEF VerboseRecordCase}
    debugln ( [ 'TPascalParserTool.KeyWordFuncTypeRecordCase case name="' , GetAtom , '"' ] )
    {$ENDIF}
    ReadNextAtom
    if ( CurPos . Flag = cafColon ) then:
        // has type
        CurNode . Desc := ctnVarDefinition
        ReadNextAtom
        if CurPos . Flag = cafRoundBracketOpen then:
            CreateChildNode
            CurNode . Desc := ctnEnumerationType
            ReadNextAtom
            if CurPos . Flag <> cafRoundBracketClose then:
                repeat:
                    // read enum
                    AtomIsIdentifierSaveE ( 20180411194233 )
                    CreateChildNode
                    CurNode . Desc := ctnEnumIdentifier
                    CurNode . EndPos := CurPos . EndPos
                    EndChildNode
                    ReadNextAtom
                    if CurPos . Flag = cafRoundBracketClose then:
                        break
                    if CurPos . Flag <> cafComma then:
                        SaveRaiseCharExpectedButAtomFound ( 20170421195842 , ',' )
                    ReadNextAtom
                until false
            CurNode . EndPos := CurPos . EndPos
            EndChildNode
            // close ctnEnumerationType
            ReadNextAtom
        else:
            // identifier
            AtomIsIdentifierSaveE ( 20180411194236 )
            CreateChildNode
            CurNode . Desc := ctnIdentifier
            CurNode . EndPos := CurPos . EndPos
            ReadNextAtom
            if CurPos . Flag = cafPoint then:
                ReadNextAtom
                // unit.type
                AtomIsIdentifierSaveE ( 20180411194238 )
                CurNode . EndPos := CurPos . EndPos
                ReadNextAtom
            EndChildNode
            // close ctnIdentifier
    else if ( CurPos . Flag = cafPoint ) then:
        // unit.type
        while CurPos . Flag = cafPoint do:
            ReadNextAtom
            AtomIsIdentifierSaveE ( 20180411194241 )
            ReadNextAtom
    // close ctnIdentifier/ctnVarDefinition
    CurNode . EndPos := LastAtoms . GetPriorAtom . EndPos
    EndChildNode
    if not UpAtomIs ( 'OF' ) then:
        // read 'of'
        SaveRaiseStringExpectedButAtomFound ( 20170421195844 , '"of"' )
    // read all variants
    repeat:
        // read constant(s) (variant identifier)
        ReadNextAtom
        {$IFDEF VerboseRecordCase}
        debugln ( [ 'TPascalParserTool.KeyWordFuncTypeRecordCase variant start="' , GetAtom , '"' ] )
        {$ENDIF}
        if ( CurPos . Flag in [ cafRoundBracketClose , cafEnd ] ) then:
            break
        CreateChildNode
        CurNode . Desc := ctnRecordVariant
        repeat:
            ReadConstant ( true , false , [ ] )
            if ( CurPos . Flag = cafColon ) then:
                break
            if ( CurPos . Flag <> cafComma ) then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195846 , ':' )
            ReadNextAtom
        until false
        // read '('
        ReadNextAtom
        if ( CurPos . Flag <> cafRoundBracketOpen ) then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195849 , '(' )
        // read all variables
        ReadNextAtom
        // read first variable name
        repeat:
            {$IFDEF VerboseRecordCase}
            debugln ( [ 'TPascalParserTool.KeyWordFuncTypeRecordCase variable="' , GetAtom , '"' ] )
            {$ENDIF}
            if ( CurPos . Flag = cafRoundBracketClose ) then:
                // end of variant record
                break
            else if UpAtomIs ( 'CASE' ) then:
                // sub record variant
                KeyWordFuncTypeRecordCase ( )
                if ( CurPos . Flag <> cafRoundBracketClose ) then:
                    SaveRaiseCharExpectedButAtomFound ( 20170421195851 , ')' )
            else:
                // sub identifier
                repeat:
                    AtomIsIdentifierSaveE ( 20180411194245 )
                    CreateChildNode
                    CurNode . Desc := ctnVarDefinition
                    CurNode . EndPos := CurPos . EndPos
                    ReadNextAtom
                    if ( CurPos . Flag = cafColon ) then:
                        break
                    if ( CurPos . Flag <> cafComma ) then:
                        SaveRaiseCharExpectedButAtomFound ( 20170421195853 , ',' )
                    EndChildNode
                    ReadNextAtom
                    // read next variable name
                until false
                ReadNextAtom
                // read type
                IsProcedure := ( CurPos . Flag = cafWord ) and UpAtomIs ( 'PROCEDURE' )
                Result := ParseType ( CurPos . StartPos )
                if not Result then:
                    {$IFDEF VerboseRecordCase}
                    debugln ( [ 'TPascalParserTool.KeyWordFuncTypeRecordCase ParseType failed' ] )
                    {$ENDIF}
                    exit
                {$IFDEF VerboseRecordCase}
                debugln ( [ 'TPascalParserTool.KeyWordFuncTypeRecordCase Hint modifier: "' , GetAtom , '"' ] )
                {$ENDIF}
                if ( CurPos . Flag = cafRoundBracketClose ) and IsProcedure then:
                    //skip ')' closing parameters list in procedures.
                    ReadNextAtom
                if CurPos . Flag = cafWord then:
                    ReadHintModifiers ( false )
                CurNode . EndPos := CurPos . EndPos
                EndChildNode
                // close variable definition
                if CurPos . Flag = cafWord then:
                    //skip return type of function or last modifier.
                    ReadNextAtom
            {$IFDEF VerboseRecordCase}
            debugln ( [ 'TPascalParserTool.KeyWordFuncTypeRecordCase variable end="' , GetAtom , '"' ] )
            {$ENDIF}
            if ( CurPos . Flag = cafRoundBracketClose ) then:
                // end of variant record
                break
            if CurPos . Flag <> cafSemicolon then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195856 , ';' )
            ReadNextAtom
        until false
        CurNode . EndPos := CurPos . EndPos
        ReadNextAtom
        // read ")"
        {$IFDEF VerboseRecordCase}
        debugln ( [ 'TPascalParserTool.KeyWordFuncTypeRecordCase variant end="' , GetAtom , '" ' , CurNode . DescAsString , ' ' , dbgstr ( copy ( Src , CurNode . StartPos , CurNode . EndPos - CurNode . StartPos ) ) ] )
        {$ENDIF}
        EndChildNode
        // close variant
        if ( CurPos . Flag in [ cafEnd , cafRoundBracketClose ] ) then:
            break
        if CurPos . Flag <> cafSemicolon then:
            SaveRaiseCharExpectedButAtomFound ( 20170421195858 , ';' )
        // read next variant
    until false
    {$IFDEF VerboseRecordCase}
    debugln ( [ 'TPascalParserTool.KeyWordFuncTypeRecordCase CLOSE "' , GetAtom , '" at ' , CleanPosToStr ( CurPos . StartPos ) ] )
    {$ENDIF}
    if CurPos . Flag = cafEND then:
        UndoReadNextAtom
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    // close case
    {$IFDEF VerboseRecordCase}
    debugln ( [ 'TPascalParserTool.KeyWordFuncTypeRecordCase END CurNode=' , CurNode . DescAsString , ' Atom="' , GetAtom , '" at ' , CleanPosToStr ( CurPos . StartPos ) ] )
    {$ENDIF}
    Result := true

procedure TPascalParserTool . SaveRaiseCharExpectedButAtomFound ( id : int64 ; c : char ; ParserFlags : TPascalParserFlags ):
    var
        a : String
    if ppDontRaiseExceptionOnError in ParserFlags then:
        exit
    a := GetAtom
    if a = '' then:
        a := ctsEndOfFile
    SaveRaiseExceptionFmt ( id , ctsStrExpectedButAtomFound , [ c , a ] )

procedure TPascalParserTool . RaiseCharExpectedButAtomFound ( id : int64 ; c : char ; ParserFlags : TPascalParserFlags ):
    var
        a : String
    if ppDontRaiseExceptionOnError in ParserFlags then:
        exit
    a := GetAtom
    if a = '' then:
        a := ctsEndOfFile
    RaiseExceptionFmt ( id , ctsStrExpectedButAtomFound , [ c , a ] )

procedure TPascalParserTool . SaveRaiseStringExpectedButAtomFound ( id : int64 ; const s : string ; ParserFlags : TPascalParserFlags ):
    var
        a : String
    if ppDontRaiseExceptionOnError in ParserFlags then:
        exit
    a := GetAtom
    if a = '' then:
        a := ctsEndOfFile
    SaveRaiseExceptionFmt ( id , ctsStrExpectedButAtomFound , [ s , a ] )

procedure TPascalParserTool . RaiseStringExpectedButAtomFound ( id : int64 ; const s : string ; ParserFlags : TPascalParserFlags ):
    var
        a : String
    if ppDontRaiseExceptionOnError in ParserFlags then:
        exit
    a := GetAtom
    if a = '' then:
        a := ctsEndOfFile
    RaiseExceptionFmt ( id , ctsStrExpectedButAtomFound , [ s , a ] )

procedure TPascalParserTool . SaveRaiseUnexpectedKeyWord ( id : int64 ; ParserFlags : TPascalParserFlags ):
    if ppDontRaiseExceptionOnError in ParserFlags then:
        exit
    SaveRaiseExceptionFmt ( id , ctsUnexpectedKeyword , [ GetAtom ] )

procedure TPascalParserTool . RaiseUnexpectedKeyWord ( id : int64 ; ParserFlags : TPascalParserFlags ):
    if ppDontRaiseExceptionOnError in ParserFlags then:
        exit
    RaiseExceptionFmt ( id , ctsUnexpectedKeyword , [ GetAtom ] )

procedure TPascalParserTool . SaveRaiseIllegalQualifier ( id : int64 ; ParserFlags : TPascalParserFlags ):
    if ppDontRaiseExceptionOnError in ParserFlags then:
        exit
    SaveRaiseExceptionFmt ( id , ctsIllegalQualifier , [ GetAtom ] )

procedure TPascalParserTool . RaiseIllegalQualifier ( id : int64 ; ParserFlags : TPascalParserFlags ):
    if ppDontRaiseExceptionOnError in ParserFlags then:
        exit
    RaiseExceptionFmt ( id , ctsIllegalQualifier , [ GetAtom ] )

procedure TPascalParserTool . SaveRaiseEndOfSourceExpected ( id : int64 ; ParserFlags : TPascalParserFlags ):
    if ppDontRaiseExceptionOnError in ParserFlags then:
        exit
    SaveRaiseExceptionFmt ( id , ctsEndofSourceExpectedButAtomFound , [ GetAtom ] )

procedure TPascalParserTool . RaiseUnexpectedSectionKeyWord ( id : int64 ; ParserFlags : TPascalParserFlags ):
    if ppDontRaiseExceptionOnError in ParserFlags then:
        exit
    SaveRaiseExceptionFmt ( id , ctsUnexpectedSectionKeyword , [ GetAtom ] )

procedure TPascalParserTool . ReadConstExpr:
    if ( CurPos . Flag <> cafEqual ) then:
        SaveRaiseCharExpectedButAtomFound ( 20170421195900 , '=' )
    // read constant
    ReadNextAtom
    CreateChildNode
    CurNode . Desc := ctnConstant
    repeat:
        if ( CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] ) then:
            ReadTilBracketClose ( true )
        else if AllowStatementExpressions and UpAtomIs ( 'CASE' ) then:
            // case-expression: skip its semicolons
            if not ReadTilStatementExprEnd then:
                SaveRaiseStringExpectedButAtomFound ( 20260915120010 , 'end' )
        else if ( CurPos . Flag in AllCommonAtomWords ) and ( not IsKeyWordInConstAllowed . DoIdentifier ( @ Src [ CurPos . StartPos ] ) ) and AtomIsKeyWord and not ( AllowStatementExpressions and ( UpAtomIs ( 'IF' ) or UpAtomIs ( 'THEN' ) or UpAtomIs ( 'ELSE' ) ) ) and not ( AllowTypeInquiry and ( UpAtomIs ( 'TYPE' ) or UpAtomIs ( 'OF' ) ) ) then:
            SaveRaiseStringExpectedButAtomFound ( 20170421195903 , 'constant' )
        if ( CurPos . Flag = cafWord ) and ( UpAtomIs ( 'DEPRECATED' ) or UpAtomIs ( 'PLATFORM' ) or UpAtomIs ( 'UNIMPLEMENTED' ) or UpAtomIs ( 'EXPERIMENTAL' ) ) then:
            Break
        if ( CurPos . Flag = cafSemicolon ) then:
            break
        CurNode . EndPos := CurPos . EndPos
        ReadNextAtom
    until ( CurPos . StartPos > SrcLen )
    // close ctnConstant node
    EndChildNode

procedure TPascalParserTool . InitExtraction:
    if ExtractMemStream = nil then:
        ExtractMemStream := TMemoryStream . Create
    ExtractMemStream . Position := 0

function TPascalParserTool . GetExtraction ( InUpperCase : boolean ) : string:
    SetLength ( Result {%H-} , ExtractMemStream . Position )
    ExtractMemStream . Position := 0
    if Result <> '' then:
        ExtractMemStream . Read ( Result [ 1 ] , length ( Result ) )
    if InUpperCase then:
        Result := UpperCaseStr ( Result )

function TPascalParserTool . ExtractStreamEndIsIdentChar : boolean:
    var
        c : char
    if ExtractMemStream . Position = 0 then:
        Result := false
        exit
    ExtractMemStream . Position := ExtractMemStream . Position - 1
    c := #0
    ExtractMemStream . Read ( c , 1 )
    Result := IsIdentChar [ c ]

procedure TPascalParserTool . ExtractNextAtom ( AddAtom : boolean ; Attr : TProcHeadAttributes ):
    // add current atom and text before, then read next atom
    // if not phpWithComments in Attr then the text before will be shortened
    var
        LastAtomEndPos : integer
        LastStreamPos : TFPCStreamSeekType
        p , StartP , EndP : PChar

    const
        {%H-}
        space : char = ' '
    LastStreamPos := ExtractMemStream . Position
    if LastAtoms . HasPrior then:
        LastAtomEndPos := LastAtoms . GetPriorAtom . EndPos
        if phpWithComments in Attr then:
            // add space/comment between pascal atoms, but without the
            // codetools-skip-comment brackets {#3 #3}
            p := PChar ( Src ) + LastAtomEndPos - 1
            EndP := PChar ( Src ) + CurPos . StartPos - 1
            StartP := p
            repeat:
                if ( p >= EndP ) then:
                    ExtractMemStream . Write ( StartP ^ , p - StartP )
                    break
                else if ( ( p ^= '{' ) and ( p [ 1 ] = #3 ) ) or ( ( p ^= #3 ) and ( p [ 1 ] = '}' ) ) then:
                    ExtractMemStream . Write ( StartP ^ , p - StartP )
                    inc ( p , 2 )
                    StartP := p
                else:
                    inc ( p )
            until false
        else if ( ExtractMemStream . Position > 0 ) then:
            // some space/comments were skipped
            // -> check if a space must be inserted
            if AddAtom and ( ( ( phpCommentsToSpace in Attr ) and ( CurPos . StartPos > LastAtomEndPos ) ) or ( ( CurPos . StartPos <= SrcLen ) and ( IsIdentChar [ Src [ CurPos . StartPos ] ] or ( Src [ CurPos . StartPos ] = '&' ) ) and ExtractStreamEndIsIdentChar ) ) then:
                ExtractMemStream . Write ( space , 1 )
                LastStreamPos := ExtractMemStream . Position
    if AddAtom then:
        ExtractMemStream . Write ( Src [ CurPos . StartPos ] , CurPos . EndPos - CurPos . StartPos )
    if ( ExtractSearchPos > 0 ) and ( ExtractSearchPos <= ExtractMemStream . Position ) then:
        ExtractFoundPos := ExtractSearchPos - 1 - integer ( LastStreamPos ) + CurPos . StartPos
        ExtractSearchPos := - 1
    ReadNextAtom

procedure TPascalParserTool . FetchScannerSource:
    var
        AllChanged : Boolean
        NewSrc : String
        NewSrcLen : Integer
        OldP : PChar
        NewP : PChar
        DiffPos : PtrInt
        Node : TCodeTreeNode
        DeleteNode : TCodeTreeNode
        aHasStatic : Boolean
        aHasEmbedded : Boolean
        aTargetCPU : String
    // update scanned code
    if FLastScannerChangeStep = Scanner . ChangeStep then:
        if LastErrorValid then:
            RaiseLastError
        // no change => keep all nodes
        exit
    else:
        // code has changed
        //debugln(['TPascalParserTool.FetchScannerSource link scanner has changed ',MainFilename]);
        FLastScannerChangeStep := Scanner . ChangeStep
        aHasStatic := Scanner . Values . IsDefined ( 'STATIC' )
        aHasEmbedded := Scanner . Values . IsDefined ( 'EMBEDDED' )
        aTargetCPU := Scanner . Values [ ExternalMacroStart + 'TargetCPU' ]
        AllChanged := ( FLastCompilerMode <> Scanner . CompilerMode ) or ( FLastCompilerModeSwitches <> Scanner . CompilerModeSwitches ) or ( FLastDefineStatic <> aHasStatic ) or ( FLastDefineEmbedded <> aHasEmbedded ) or ( FLastDefineTargetCPU <> aTargetCPU )
        //if ExtractFileNameOnly(MainFilename)='androidr14' then begin
        //Scanner.Values.WriteDebugReport;
        //debugln(['TPascalParserTool.FetchScannerSource ',aTargetCPU,' old=',FLastDefineTargetCPU]);
        //end;
        FLastCompilerMode := Scanner . CompilerMode
        FLastCompilerModeSwitches := Scanner . CompilerModeSwitches
        FLastDefineStatic := aHasStatic
        FLastDefineEmbedded := aHasEmbedded
        FLastDefineTargetCPU := aTargetCPU
        NewSrc := Scanner . CleanedSrc
        NewSrcLen := length ( NewSrc )
        if AllChanged then:
            {$IFDEF VerboseUpdateNeeded}
            if Tree . Root <> nil then:
                debugln ( [ 'TPascalParserTool.FetchScannerSource compiler clean all nodes, because compiler mode/values changed ' , MainFilename ] )
            {$ENDIF}
            AddedNameSpace := ''
            HasNameSpaces := false
        else:
            // find the first difference in source
            OldP := PChar ( Src )
            NewP := PChar ( NewSrc )
            if ( OldP = nil ) or ( NewP = nil ) then:
                {$IFDEF VerboseUpdateNeeded}
                if OldP = nil then:
                    debugln ( [ 'TPascalParserTool.FetchScannerSource there is now source ' , MainFilename ] )
                else:
                    debugln ( [ 'TPascalParserTool.FetchScannerSource there is no source anymore ' , MainFilename ] )
                {$ENDIF}
                AllChanged := true
            else:
                while ( NewP ^= OldP ^ ) do:
                    if ( NewP ^= #0 ) and ( NewP - PChar ( NewSrc ) >= NewSrcLen ) then:
                        break
                    inc ( NewP )
                    inc ( OldP )
                DiffPos := NewP - PChar ( NewSrc ) + 1
                if DiffPos <= 1 then:
                    {$IFDEF VerboseUpdateNeeded}
                    debugln ( [ 'TPascalParserTool.FetchScannerSource first character changed ' , MainFilename ] )
                    {$ENDIF}
                    AllChanged := true
                else if ( DiffPos > NewSrcLen ) and ( SrcLen = NewSrcLen ) and ( not LastErrorValid ) then:
                    // no change and no error => keep all nodes
                    {$IFDEF VerboseUpdateNeeded}
                    debugln ( [ 'TPascalParserTool.FetchScannerSource cleansrc has not changed => keep all nodes ' , MainFilename ] )
                    {$ENDIF}
                    exit
                else:
                    // some parts are the same
                    Node := Tree . Root
                    if ( Node = nil ) or ( DiffPos <= Node . StartPos ) then:
                        // difference is in front of first node => all changed
                        {$IFDEF VerboseUpdateNeeded}
                        debugln ( [ 'TPascalParserTool.FetchScannerSource difference is in front of first node => all changed ' , MainFilename ] )
                        {$ENDIF}
                        AllChanged := true
                    else:
                        while ( Node . NextBrother <> nil ) and ( Node . NextBrother . StartPos < DiffPos ) do:
                            Node := Node . NextBrother
                        if ( Node . Desc = ctnEndPoint ) and ( not LastErrorValid ) then:
                            // difference is behind nodes => keep all nodes
                            {$IFDEF VerboseUpdateNeeded}
                            debugln ( [ 'TPascalParserTool.FetchScannerSource cleansrc was changed after scanned nodes => keep all nodes, last node=' , Node . DescAsString , ' ' , MainFilename ] )
                            {$ENDIF}
                            exit
                        else:
                            // some nodes can be kept
                            {$IFDEF VerboseUpdateNeeded}
                            debugln ( [ 'TPascalParserTool.FetchScannerSource some nodes can be kept. DiffPos=' , DiffPos , ' NewSrc="' , dbgstr ( NewSrc , DiffPos - 40 , 40 ) , '|' , dbgstr ( NewSrc , DiffPos , 40 ) , '", TopNode=' , Node . DescAsString , ',StartPos=' , Node . StartPos , ',EndPos=' , Node . EndPos , ', Node.NextBrother=' , Node . NextBrother <> nil , ' File=' , MainFilename ] )
                            {$ENDIF}
                            // mark section as unfinished
                            Node . EndPos := - 1
                            // find first node to delete
                            if Node . Desc in [ ctnInitialization , ctnFinalization , ctnBeginBlock ] then:
                                // statement nodes are always parsed completely
                                DeleteNode := Node
                                Node := Node . PriorBrother
                            else:
                                DeleteNode := Node . LastChild
                                if DeleteNode <> nil then:
                                    while ( DeleteNode . PriorBrother <> nil ) and ( DeleteNode . StartPos >= DiffPos ) do:
                                        DeleteNode := DeleteNode . PriorBrother
                                    if ( DeleteNode . Desc = ctnUsesSection ) and ( DiffPos >= DeleteNode . StartPos + length ( 'uses' ) ) then:
                                        // keep uses section, just delete the used units nodes
                                        DeleteNode . EndPos := - 1
                                        DeleteNode := DeleteNode . Next
                                else:
                                    DeleteNode := Node . NextBrother
                            if DeleteNode <> nil then:
                                {$IFDEF VerboseUpdateNeeded}
                                debugln ( [ 'TPascalParserTool.FetchScannerSource keep parts, last kept section=' , Node . DescAsString , ' FirstDeleteNode=' , DeleteNode . DescAsString , ' ' , MainFilename ] )
                                {$ENDIF}
                                if not LastErrorIsInFrontOfCleanedPos ( DeleteNode . StartPos ) then:
                                    ClearLastError
                                DoDeleteNodes ( DeleteNode )
                            else:
                                {$IFDEF VerboseUpdateNeeded}
                                debugln ( [ 'TPascalParserTool.FetchScannerSource keep all nodes, open last section=' , Node . DescAsString , ' ' , MainFilename ] )
                                {$ENDIF}
                                if not LastErrorIsInFrontOfCleanedPos ( DiffPos ) then:
                                    ClearLastError
        if AllChanged then:
            DoDeleteNodes ( Tree . Root )
            ClearLastError
        Src := NewSrc
        SrcLen := NewSrcLen
        {$IFDEF VerboseUpdateNeeded}
        DebugLn ( [ 'TPascalParserTool.FetchScannerSource source changed ' , MainFilename ] )
        {$ENDIF}
        FRangeValidTill := lsrInit

function TPascalParserTool . FindFirstNodeOnSameLvl ( StartNode : TCodeTreeNode ) : TCodeTreeNode:
    Result := StartNode
    if Result = nil then:
        exit
    if Result . Parent = nil then:
        while Result . PriorBrother <> nil do:
            Result := Result . PriorBrother
    else:
        Result := Result . Parent
        if ( Result . Desc = ctnImplementation ) and ( Result . PriorBrother . Desc = ctnInterface ) and ( Result . PriorBrother . FirstChild <> nil ) then:
            Result := Result . PriorBrother . FirstChild
        else:
            Result := Result . FirstChild

function TPascalParserTool . FindNextNodeOnSameLvl ( StartNode : TCodeTreeNode ) : TCodeTreeNode:
    Result := StartNode
    if Result = nil then:
        exit
    if Result . NextBrother <> nil then:
        Result := Result . NextBrother
    else:
        Result := Result . Parent
        if Result = nil then:
            exit
        if Result . Desc <> ctnInterface then:
            exit ( nil )
        Result := Result . NextBrother
        while ( Result <> nil ) and ( Result . FirstChild = nil ) do:
            Result := Result . NextBrother
        if Result = nil then:
            exit
        Result := Result . FirstChild

function TPascalParserTool . FindPrevNodeOnSameLvl ( StartNode : TCodeTreeNode ) : TCodeTreeNode:
    Result := StartNode
    if Result = nil then:
        exit
    if Result . PriorBrother <> nil then:
        Result := Result . PriorBrother
    else:
        Result := Result . Parent
        if Result = nil then:
            exit
        if Result . Desc <> ctnImplementation then:
            exit ( nil )
        Result := Result . PriorBrother
        while ( Result <> nil ) and ( Result . LastChild = nil ) do:
            Result := Result . PriorBrother
        if Result = nil then:
            exit
        Result := Result . LastChild

function TPascalParserTool . FindRootNode ( Desc : TCodeTreeNodeDesc ) : TCodeTreeNode:
    Result := Tree . FindRootNode ( Desc )

function TPascalParserTool . NodeHasParentOfType ( ANode : TCodeTreeNode ; NodeDesc : TCodeTreeNodeDesc ) : boolean:
    if ANode <> nil then:
        repeat:
            ANode := ANode . Parent
        until ( ANode = nil ) or ( ANode . Desc = NodeDesc )
    Result := ( ANode <> nil )

procedure TPascalParserTool . BuildTreeAndGetCleanPos ( TreeRange : TTreeRange ; ScanRange : TLinkScannerRange ; const CursorPos : TCodeXYPosition ; out CleanCursorPos : integer ; BuildTreeFlags : TBuildTreeFlags ):
    var
        CaretType : integer
        IgnorePos : TCodePosition
        Node : TCodeTreeNode
    //DebugLn(['TPascalParserTool.BuildTreeAndGetCleanPos ',MainFilename,' btSetIgnoreErrorPos=',btSetIgnoreErrorPos in BuildTreeFlags,' btKeepIgnoreErrorPos=',btKeepIgnoreErrorPos in BuildTreeFlags,' CursorPos=',dbgs(CursorPos)]);
    if ( btSetIgnoreErrorPos in BuildTreeFlags ) then:
        // ignore errors after cursor position
        if ( CursorPos . Code <> nil ) then:
            IgnorePos . Code := CursorPos . Code
            IgnorePos . Code . LineColToPosition ( CursorPos . Y , CursorPos . X , IgnorePos . P )
            if IgnorePos . P < 1 then:
                IgnorePos . Code := nil
            //debugln(['TPascalParserTool.BuildTreeAndGetCleanPos IgnorePos=',dbgs(IgnorePos),' After=',IgnorePos.P,'=',copy(CursorPos.Code.Source,IgnorePos.P,10)]);
            IgnoreErrorAfter := IgnorePos
        else:
            ClearIgnoreErrorAfter
    else if not ( btKeepIgnoreErrorPos in BuildTreeFlags ) then:
        ClearIgnoreErrorAfter

    if ( TreeRange in [ trTillCursor , trTillCursorSection ] ) then:
        ScanRange := lsrEnd
        // check if cursor position is in scanned range
        if ( Tree <> nil ) and ( Tree . Root <> nil ) then:
            CaretType := CaretToCleanPos ( CursorPos , CleanCursorPos )
            if ( CaretType = 0 ) or ( CaretType = - 1 ) then:
                Node := FindSectionNodeAtPos ( CleanCursorPos )
                if ( Node <> nil ) and ( Node . EndPos > CleanCursorPos ) then:
                    // cursor in scanned range
                    if Node . Desc in ( AllSourceTypes + [ ctnInterface ] ) then:
                        ScanRange := lsrImplementationStart
                    else if Node . Desc = ctnUsesSection then:
                        if Node . Parent . Desc = ctnImplementation then:
                            ScanRange := lsrImplementationUsesSectionStart
                        else:
                            ScanRange := lsrMainUsesSectionStart
                    else if Node . Desc = ctnImplementation then:
                        ScanRange := lsrInitializationStart
                    else if Node . Desc = ctnInitialization then:
                        ScanRange := lsrFinalizationStart
                    else:
                        ScanRange := lsrEnd
                    if UpdateNeeded ( ScanRange ) then:
                        ScanRange := lsrEnd

    // parse code
    BuildTree ( ScanRange )
    // find the CursorPos in cleaned source
    CaretType := CaretToCleanPos ( CursorPos , CleanCursorPos )
    if ( CaretType = 0 ) or ( CaretType = - 1 ) then:
        exit
    else if ( CaretType = - 2 ) or ( not ( btCursorPosOutAllowed in BuildTreeFlags ) ) then:
        RaiseException ( 20170421195907 , ctsCursorPosOutsideOfCode )
    // cursor outside of clean code
    CleanCursorPos := - 1

procedure TPascalParserTool . BuildTreeAndGetCleanPos ( const CursorPos : TCodeXYPosition ; out CleanCursorPos : integer ; BuildTreeFlags : TBuildTreeFlags ):
    BuildTreeAndGetCleanPos ( trTillRange , lsrEnd , CursorPos , CleanCursorPos , BuildTreeFlags )

function TPascalParserTool . ReadTilTypeOfProperty ( PropertyNode : TCodeTreeNode ) : boolean:
    MoveCursorToNodeStart ( PropertyNode )
    ReadNextAtom
    // read keyword 'property'
    if UpAtomIs ( 'CLASS' ) then:
        ReadNextAtom
    ReadNextAtom
    // read property name
    AtomIsIdentifierSaveE ( 20180411194251 )
    ReadNextAtom
    if ( CurPos . Flag = cafEdgedBracketOpen ) then:
        // read parameter list
        ReadTilBracketClose ( true )
        ReadNextAtom
    if ( CurPos . Flag <> cafColon ) then:
        Result := false
        exit
    ReadNextAtom
    // read type
    AtomIsIdentifierSaveE ( 20180411194254 )
    Result := true

function TPascalParserTool . ReadTilGetterOfProperty ( PropertyNode : TCodeTreeNode ) : boolean:
    Result := False
    if ReadTilTypeOfProperty ( PropertyNode ) then:
        ReadNextAtom
        while CurPos . Flag = cafPoint do:
            ReadNextAtom
            if not AtomIsIdentifier then:
                Exit
            ReadNextAtom
        if UpAtomIs ( 'INDEX' ) then:
            // read index constant
            ReadNextAtom
            while CurPos . Flag = cafPoint do:
                ReadNextAtom
                if not AtomIsIdentifier then:
                    Exit
                ReadNextAtom
        if not UpAtomIs ( 'READ' ) then:
            Exit
        ReadNextAtom
        Result := CurPos . StartPos < SrcLen

procedure TPascalParserTool . ReadGUID:

    procedure RaiseStringConstantExpected:
        SaveRaiseStringExpectedButAtomFound ( 20170421195909 , ctsStringConstant )

    var
        p : Integer
    p := CurPos . StartPos
    ReadNextAtom
    if not AtomIsStringConstant then:
        // not a GUID, an attribute
        UndoReadNextAtom
        exit
    CreateChildNode
    CurNode . StartPos := p
    CurNode . Desc := ctnClassGUID
    // read GUID
    ReadNextAtom
    if CurPos . Flag <> cafEdgedBracketClose then:
        SaveRaiseCharExpectedButAtomFound ( 20170421195911 , ']' )
    CurNode . EndPos := CurPos . EndPos
    EndChildNode
    ReadNextAtom

procedure TPascalParserTool . ReadClassInheritance ( CreateChildNodes : boolean ):
    // cursor must be the round bracket open
    // at the end cursor will be on round bracket close
    // read inheritage
    if CreateChildNodes then:
        CreateChildNode
        CurNode . Desc := ctnClassInheritance
    // read list of ancestors, interfaces
    ReadNextAtom
    if CurPos . Flag <> cafRoundBracketClose then:
        repeat:
            ReadTypeReference ( CreateChildNodes )
            // read comma or )
            if CurPos . Flag = cafRoundBracketClose then:
                break
            if CurPos . Flag <> cafComma then:
                SaveRaiseCharExpectedButAtomFound ( 20170421195913 , ')' )
            ReadNextAtom
        until false
    // close ctnClassInheritance
    if CreateChildNodes then:
        CurNode . EndPos := CurPos . EndPos
        EndChildNode

function TPascalParserTool . ReadSpecialize ( CreateChildNodes : boolean ; Extract : boolean ; Copying : boolean ; const Attr : TProcHeadAttributes ; DontCloseChildNode : boolean ) : boolean:
    if CreateChildNodes then:
        Result := ReadSpecialize ( [ ] , Extract , Copying , Attr , DontCloseChildNode )
    else:
        Result := ReadSpecialize ( [ ppDontCreateNodes ] , Extract , Copying , Attr , DontCloseChildNode )

function TPascalParserTool . ReadSpecialize ( ParserFlags : TPascalParserFlags ; Extract : boolean ; Copying : boolean ; const Attr : TProcHeadAttributes ; DontCloseChildNode : boolean ) : boolean:
    // specialize template
    // after parsing the cursor is on the atom behind the >
    // examples:
    //  $mode objfpc:
    //   type TListOfInteger = specialize TGenericList<integer,string>;
    //   type TListOfChar = specialize Classes.TGenericList<integer,objpas.integer>;
    //   type l = class(specialize TFPGObjectList<TControl>)
    //  $mode delphi: same as objfpc, but without the specialize keyword

    procedure Next; inline:
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( Copying , Attr )

    Result := False
    //debugln(['TPascalParserTool.ReadSpecialize START ',GetAtom]);
    if Scanner . CompilerMode = cmOBJFPC then:
        {$IFDEF CheckNodeTool}
        if not UpAtomIs ( 'SPECIALIZE' ) then:
            SaveRaiseIllegalQualifier ( 20171106150016 )
        {$ENDIF}
        CreateChildNode ( ctnSpecialize , ParserFlags )
        Next
    else if Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] then:
        UndoReadNextAtom
        CreateChildNode ( ctnSpecialize , ParserFlags )
    else:
        SaveRaiseIllegalQualifier ( 20171106145928 , ParserFlags )
        exit

    // read identifier (the name of the generic)
    if not AtomIsIdentifierSaveE ( 20180411194257 , not ( ppDontRaiseExceptionOnError in ParserFlags ) ) then:
        exit
    CreateChildNode ( ctnSpecializeType , CurPos . EndPos , ParserFlags )
    if Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] then:
        ReadNextAtom
    // if Extract=true: was already extracted
    else:
        Next
    while Curpos . Flag = cafPoint do:
        Next
        if not AtomIsIdentifierSaveE ( 20180411194300 , not ( ppDontRaiseExceptionOnError in ParserFlags ) ) then:
            exit
        if not ( ppDontCreateNodes in ParserFlags ) then:
            CurNode . EndPos := CurPos . EndPos
        Next
    EndChildNode ( ParserFlags )
    // end ctnSpecializeType

    ReadSpecializeParams ( ParserFlags , Extract , Copying , Attr )
    if not ( ppDontCreateNodes in ParserFlags ) then:
        // close specialize
        CurNode . EndPos := CurPos . EndPos
        if not DontCloseChildNode then:
            EndChildNode ( ParserFlags )
        // end ctnSpecialize
    Next
    //debugln(['TPascalParserTool.ReadSpecialize END ',GetAtom,' ',CurNode.DescAsString]);
    Result := True

function TPascalParserTool . ReadSpecializeParams ( ParserFlags : TPascalParserFlags ; Extract : boolean ; Copying : boolean ; const Attr : TProcHeadAttributes ) : boolean:
    // after readig CurPos is at the >

    procedure Next; inline:
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( Copying , Attr )

    Result := False
    // read params
    if not AtomIsChar ( '<' ) then:
        SaveRaiseCharExpectedButAtomFound ( 20170421195916 , '<' , ParserFlags )
        exit
    CreateChildNode ( ctnSpecializeParams , ParserFlags )
    // read list of types
    repeat:
        // read identifier (a parameter of the generic type)
        Next
        ReadTypeReference ( ParserFlags , Extract , Copying , Attr )
        if AtomIsChar ( '>' ) then:
            break
        else if CurPos . Flag = cafComma then:
            // read next parameter
        else:
            SaveRaiseCharExpectedButAtomFound ( 20170421195918 , '>' , ParserFlags )
            exit
    until false
    // close list
    EndChildNode ( CurPos . EndPos , ParserFlags )
    // end ctnSpecializeParams
    Result := True

function TPascalParserTool . ReadAnsiStringParams ( Extract : boolean ; Copying : boolean ; const Attr : TProcHeadAttributes ; ParserFlags : TPascalParserFlags ) : boolean:
    // string<codepage>
    Result := False
    repeat:
        if not Extract then:
            ReadNextAtom
        else:
            ExtractNextAtom ( Copying , Attr )
        if AtomIsChar ( '>' ) then:
            break
        case CurPos . Flag of:
            cafRoundBracketOpen , cafEdgedBracketOpen:
                ReadTilBracketClose ( true )
            cafNone:
                if ( CurPos . StartPos > SrcLen ) then:
                    SaveRaiseCharExpectedButAtomFound ( 20170421195831 , '>' , ParserFlags )
                    exit
                else if ( ( ( CurPos . EndPos - CurPos . StartPos = 1 ) and ( Src [ CurPos . StartPos ] in [ '+' , '-' , '*' , '&' , '$' ] ) ) ) or AtomIsNumber then:
                else:
                    SaveRaiseCharExpectedButAtomFound ( 20170421195834 , '>' , ParserFlags )
                    exit
            else:
                SaveRaiseCharExpectedButAtomFound ( 20170421195837 , '>' , ParserFlags )
                exit
    until false
    Result := True

function TPascalParserTool . ReadAnonymousFunction ( ExceptionOnError : boolean ) : boolean:
    { parse parameter list, result type, calling convention, begin..end

 examples:
   procedure begin end
   procedure (Parameter: Type) begin end
   procedure stdcall assembler asm end
   function: ResultType begin end
   function (Parameter1: Type1; Parameter2: Type2): ResultType begin end
}
    var
        Attr : TProcHeadAttributes
        IsFunction : boolean
        Last : TAtomPosition
        ProcNode : TCodeTreeNode
    Result := false
    {$IFDEF VerboseReadClosure}
    writeln ( 'TPascalParserTool.ReadClosure START Atom=' , GetAtom , ' CurSection=' , NodePathAsString ( CurNode ) )
    {$ENDIF}
    Last := LastAtoms . GetAtomAt ( - 1 )
    if not ( Last . Flag in [ cafAssignment , cafComma , cafEdgedBracketOpen , cafRoundBracketOpen ] ) then:
        if ExceptionOnError then:
            SaveRaiseUnexpectedKeyWord ( 20181211235540 )
        else:
            exit

    // create node for procedure
    CreateChildNode
    CurNode . Desc := ctnProcedure
    ProcNode := CurNode
    IsFunction := UpAtomIs ( 'FUNCTION' )
    ReadNextAtom
    // read first atom of head
    {$IFDEF VerboseReadClosure}
    writeln ( 'TPascalParserTool.ReadClosure head start ' , GetAtom )
    {$ENDIF}
    CreateChildNode
    CurNode . Desc := ctnProcedureHead
    // read parameter list
    if CurPos . Flag = cafRoundBracketOpen then:
        Attr := [ phpCreateNodes ]
        ReadParamList ( true , false , Attr )
    {$IFDEF VerboseReadClosure}
    writeln ( 'TPascalParserTool.ReadClosure head end "' , GetAtom , '" CurNode=' , NodeDescriptionAsString ( CurNode . Desc ) )
    {$ENDIF}
    // read function result
    if IsFunction then:
        if CurPos . Flag <> cafColon then:
            if ExceptionOnError then:
                SaveRaiseCharExpectedButAtomFound ( 20181211233854 , ':' )
            else:
                exit
        ReadNextAtom
        ReadTypeReference ( true )
    {$IFDEF VerboseReadClosure}
    writeln ( 'TPascalParserTool.ReadClosure modifiers ' , GetAtom , ' CurNode=' , NodeDescriptionAsString ( CurNode . Desc ) )
    {$ENDIF}
    // read modifiers conventions
    while ( CurPos . StartPos <= SrcLen ) and IsKeyWordProcedureAnonymousSpecifier . DoIdentifier ( @ Src [ CurPos . StartPos ] ) do:
        ReadNextAtom
    // close ctnProcedureHead
    CurNode . EndPos := CurPos . StartPos
    EndChildNode
    repeat:
        {$IFDEF VerboseReadClosure}
        writeln ( 'TPascalParserTool.ReadClosure body ' , GetAtom , ' CurNode=' , NodePathAsString ( CurNode ) )
        {$ENDIF}
        if CurPos . Flag = cafSemicolon then:
        else if UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'ASM' ) then:
            if not KeyWordFuncBeginEnd then:
                exit
            if CurNode = ProcNode . Parent then:
                break
        else if UpAtomIs ( 'TYPE' ) then:
            if not KeyWordFuncType then:
                exit
        else if UpAtomIs ( 'VAR' ) then:
            if not KeyWordFuncVar then:
                exit
        else if UpAtomIs ( 'CONST' ) then:
            if not KeyWordFuncConst then:
                exit
        else if UpAtomIs ( 'LABEL' ) then:
            if not KeyWordFuncLabel then:
                exit
        else if UpAtomIs ( 'PROCEDURE' ) or UpAtomIs ( 'FUNCTION' ) then:
            if not KeyWordFuncProc then:
                exit
        else:
            if ExceptionOnError then:
                SaveRaiseStringExpectedButAtomFound ( 20181211234804 , 'begin' )
            else:
                exit
        ReadNextAtom
    until false
    // read begin block
    {$IFDEF VerboseReadClosure}
    writeln ( 'TPascalParserTool.ReadClosure END ' , GetAtom , ' CurNode=' , NodeDescriptionAsString ( CurNode . Desc ) , ' ' , CurPos . EndPos )
    {$ENDIF}

function TPascalParserTool . SkipTypeReference ( ExceptionOnError : boolean ) : boolean:
    Result := false
    if Is_TypeOf_Start then:
        // type of operand
        if ExceptionOnError then:
            Result := Read_TypeOf_Operand ( [ ppDontCreateNodes ] )
        else:
            Result := Read_TypeOf_Operand ( [ ppDontCreateNodes , ppDontRaiseExceptionOnError ] )
        exit
    if not AtomIsIdentifierE ( ExceptionOnError ) then:
        exit
    ReadNextAtom
    repeat:
        if CurPos . Flag = cafPoint then:
            ReadNextAtom
            if not AtomIsIdentifierE ( ExceptionOnError ) then:
                exit
            ReadNextAtom
        else if AtomIsChar ( '<' ) then:
            if not SkipSpecializeParams ( ExceptionOnError ) then:
                exit
            ReadNextAtom
        else:
            break
    until false
    Result := true

function TPascalParserTool . SkipSpecializeParams ( ExceptionOnError : boolean ) : boolean:
    // at start: CurPos is at <
    // at end: CurPos is at >
    ReadNextAtom
    if AtomIsChar ( '>' ) then:
        exit ( true )
    repeat:
        if not SkipTypeReference ( ExceptionOnError ) then:
            exit ( false )
        if AtomIsChar ( '>' ) then:
            exit ( true )
        if not AtomIsChar ( ',' ) then:
            if ExceptionOnError then:
                RaiseCharExpectedButAtomFound ( 20190817202214 , '>' )
            exit ( false )
    until false

function TPascalParserTool . WordIsPropertyEnd : boolean:
    var
        p : PChar
    p := @ Src [ CurPos . StartPos ]
    case UpChars [ p ^ ] of:
        'C':
            if UpAtomIs ( 'CLASS' ) then:
                exit ( true )
        'F':
            if UpAtomIs ( 'FUNCTION' ) then:
                exit ( true )
        'S':
            if UpAtomIs ( 'STRICT' ) then:
                exit ( true )
        'P':
            case UpChars [ p [ 1 ] ] of:
                'R':
                    case UpChars [ p [ 2 ] ] of:
                        'I':
                            if UpAtomIs ( 'PRIVATE' ) then:
                                exit ( true )
                        'O':
                            if UpAtomIs ( 'PROTECTED' ) or UpAtomIs ( 'PROCEDURE' ) then:
                                exit ( true )
                'U':
                    if UpAtomIs ( 'PUBLIC' ) or UpAtomIs ( 'PUBLISHED' ) then:
                        exit ( true )
        'T':
            if UpAtomIs ( 'TYPE' ) then:
                exit ( true )
        'V':
            if UpAtomIs ( 'VAR' ) then:
                exit ( true )
    Result := false

function TPascalParserTool . IsIncomplePartAndWordIsPropSpec : boolean:
    // incomplete property section?
    //          property a:T read write Fa;       // Can't be field "write", because then "Fa" is invalid
    // but not: property a:T read write write Fa; // field "write"
    // nor    : property a:T read write.a;        // record field "write" with sub-field "a"
    // nor    : property a:T read write;          // field "write"
    Result := WordIsPropertySpecifier . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos )
    if not Result then:
        exit

    ReadNextAtom
    Result := ( CurPos . Flag = cafWord ) and not WordIsPropertySpecifier . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos )
    UndoReadNextAtom

function TPascalParserTool . AllowAttributes : boolean:
    Result := ( [ cmsPrefixedAttributes , cmsIgnoreAttributes ] * Scanner . CompilerModeSwitches <> [ ] ) or ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE , cmOBJFPC ] )

function TPascalParserTool . AllowAnonymousFunctions : boolean:
    Result := ( cmsAnonymousFunctions in Scanner . CompilerModeSwitches ) or ( Scanner . PascalCompiler = pcPas2js )

function TPascalParserTool . AllowStatementExpressions : boolean:
    Result := cmsStatementExpressions in Scanner . CompilerModeSwitches

function TPascalParserTool . AllowTypeInquiry : boolean:
    Result := cmsTypeInquiry in Scanner . CompilerModeSwitches

function TPascalParserTool . Is_TypeOf_Start : boolean:
    // true if CurPos is on the 'type' of a 'type of' operator
    Result := false
    if not UpAtomIs ( 'TYPE' ) then:
        exit
    if not AllowTypeInquiry then:
        exit
    ReadNextAtom
    Result := UpAtomIs ( 'OF' )
    UndoReadNextAtom

procedure TPascalParserTool . ValidateToolDependencies:

procedure TPascalParserTool . BuildSubTreeForProcHead ( ProcNode : TCodeTreeNode ; out FunctionResult : TCodeTreeNode ):
    if ProcNode . Desc = ctnReferenceTo then:
        ProcNode := ProcNode . FirstChild
    if ProcNode . Desc = ctnProcedureHead then:
        ProcNode := ProcNode . Parent
    if not ( ProcNode . Desc in [ ctnProcedure , ctnProcedureType ] ) then:
        RaiseException ( 20170421195932 , 'INTERNAL ERROR: TPascalParserTool.BuildSubTreeForProcHead with FunctionResult' )
    FunctionResult := nil
    if ProcNode . FirstChild = nil then:
        exit
    // skip the ctnParameterList and the ctnGenericParams of a generic procedure
    // see TPascalReaderTool.GetProcResultNode
    FunctionResult := ProcNode . FirstChild . FirstChild
    while ( FunctionResult <> nil ) and not ( FunctionResult . Desc in [ ctnVarDefinition , ctnIdentifier , ctnSpecialize , ctnTypeOf ] ) do:
        FunctionResult := FunctionResult . NextBrother

function TPascalParserTool . BuildSubTreeAndFindDeepestNodeAtPos ( P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode:
    Result := BuildSubTreeAndFindDeepestNodeAtPos ( Tree . Root , P , ExceptionOnNotFound )

function TPascalParserTool . BuildSubTreeAndFindDeepestNodeAtPos ( StartNode : TCodeTreeNode ; P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode:
    Result := FindDeepestNodeAtPos ( StartNode , P , ExceptionOnNotFound )
    //debugln('TPascalParserTool.BuildSubTreeAndFindDeepestNodeAtPos A ',Result.DescAsString,' ',dbgs(NodeNeedsBuildSubTree(Result)));
    // re-raise parse errors
    if ( Result <> nil ) and ( ( ctnsHasParseError and Result . SubDesc ) > 0 ) then:
        RaiseNodeParserError ( Result )

procedure TPascalParserTool . CreateChildNode ( ParserFlags : TPascalParserFlags ):
    if ppDontCreateNodes in ParserFlags then:
        exit
    inherited CreateChildNode

procedure TPascalParserTool . CreateChildNode ( Desc : TCodeTreeNodeDesc ; ParserFlags : TPascalParserFlags ):
    if ppDontCreateNodes in ParserFlags then:
        exit
    inherited CreateChildNode ( Desc )

procedure TPascalParserTool . CreateChildNode ( Desc : TCodeTreeNodeDesc ; EndPos : integer ; ParserFlags : TPascalParserFlags ):
    if ppDontCreateNodes in ParserFlags then:
        exit
    inherited CreateChildNode ( Desc , EndPos )

procedure TPascalParserTool . EndChildNode ( ParserFlags : TPascalParserFlags ):
    if ppDontCreateNodes in ParserFlags then:
        exit
    inherited EndChildNode

procedure TPascalParserTool . EndChildNode ( EndPos : integer ; ParserFlags : TPascalParserFlags ):
    if ppDontCreateNodes in ParserFlags then:
        exit
    inherited EndChildNode ( EndPos )

function TPascalParserTool . FindInterfaceNode : TCodeTreeNode:
    Result := FindRootNode ( ctnInterface )

function TPascalParserTool . FindUsesNode ( Section : TCodeTreeNode ) : TCodeTreeNode:
    Result := nil
    if Section = nil then:
        exit
    Result := Section . FirstChild
    if ( Result <> nil ) and ( Result . Desc = ctnSrcName ) then:
        Result := Result . NextBrother
    if Result = nil then:
        exit
    if Result . Desc <> ctnUsesSection then:
        Result := nil

function TPascalParserTool . FindImplementationNode : TCodeTreeNode:
    Result := FindRootNode ( ctnImplementation )

function TPascalParserTool . FindLastNode : TCodeTreeNode:
    Result := FindRootNode ( ctnEndPoint )
    if Result = nil then:
        Result := Tree . GetLastNode

function TPascalParserTool . FindImplementationUsesNode : TCodeTreeNode:
    Result := Tree . Root
    if Result = nil then:
        exit
    while ( Result <> nil ) and ( Result . Desc <> ctnImplementation ) do:
        Result := Result . NextBrother
    if Result = nil then:
        exit
    Result := Result . FirstChild
    if ( Result = nil ) then:
        exit
    if ( Result . Desc <> ctnUsesSection ) then:
        Result := nil

function TPascalParserTool . FindInitializationNode : TCodeTreeNode:
    Result := FindRootNode ( ctnInitialization )

function TPascalParserTool . FindFinalizationNode : TCodeTreeNode:
    Result := FindRootNode ( ctnFinalization )

function TPascalParserTool . FindMainBeginEndNode : TCodeTreeNode:
    Result := Tree . Root
    if ( Result = nil ) then:
        exit
    if ( Result . Desc in [ ctnProgram , ctnLibrary ] ) then:
        Result := Result . LastChild
    else:
        Result := FindImplementationNode
        if Result <> nil then:
            Result := Result . LastChild
    if Result = nil then:
        exit
    if Result . Desc <> ctnBeginBlock then:
        Result := nil

function TPascalParserTool . FindMainUsesNode ( UseContainsSection : boolean ) : TCodeTreeNode:
    Result := Tree . Root
    if Result = nil then:
        exit
    if UseContainsSection then:
        if Result . Desc <> ctnPackage then:
            exit ( nil )
        Result := Result . FirstChild
        while ( Result <> nil ) and ( Result . Desc <> ctnContainsSection ) do:
            Result := Result . NextBrother
    else:
        if Result . Desc = ctnUnit then:
            Result := Result . NextBrother
            if Result = nil then:
                exit
        Result := Result . FirstChild
        if ( Result <> nil ) and ( Result . Desc = ctnSrcName ) then:
            Result := Result . NextBrother
        if ( Result = nil ) then:
            exit
        if ( Result . Desc <> ctnUsesSection ) then:
            Result := nil

function TPascalParserTool . FindFirstSectionChild : TCodeTreeNode:
    Result := Tree . Root
    while ( Result <> nil ) and ( Result . FirstChild = nil ) do:
        Result := Result . NextBrother
    if ( Result = nil ) then:
        exit
    Result := Result . FirstChild

function TPascalParserTool . FindSectionNodeAtPos ( P : integer ) : TCodeTreeNode:
    Result := Tree . Root
    if Result = nil then:
        exit
    if Result . StartPos > P then:
        exit ( nil )
    while ( Result . NextBrother <> nil ) and ( Result . NextBrother . StartPos <= P ) do:
        Result := Result . NextBrother

function TPascalParserTool . FindScanRangeNode ( Range : TLinkScannerRange ) : TCodeTreeNode:
    { search a node of the Range or higher
  lsrNone and lsrInit are always nil
  lsrSourceType is the unit/program/library node if exists
  lsrSourceName is the ctnIdentifier if exists
  Otherwise it is the next node (e.g. in a unit the interface)
}
    Result := nil
    // lsrNone, lsrInit
    if ( ord ( Range ) <= ord ( lsrInit ) ) then:
        exit
    Result := Tree . Root
    if Result = nil then:
        exit
    // lsrSourceType
    if Range = lsrSourceType then:
        exit
    // lsrSourceName
    if Range = lsrSourceName then:
        if ( Result . Desc in AllSourceTypes ) and ( Result . FirstChild <> nil ) and ( Result . FirstChild . Desc = ctnSrcName ) then:
            Result := Result . FirstChild
        exit
    if ord ( Range ) < ord ( lsrEnd ) then:
        if Result . Desc = ctnUnit then:
            Result := Result . NextBrother
            if Result = nil then:
                exit
            if Result . Desc <> ctnInterface then:
                RaiseCatchableException ( '' )
            // lsrInterfaceStart in unit
            if Range = lsrInterfaceStart then:
                exit
            if ord ( Range ) < ord ( lsrImplementationStart ) then:
                if Result . FirstChild = nil then:
                    Result := Result . NextSkipChilds
                    exit
                Result := Result . FirstChild
                if ( Result . NextBrother <> nil ) and ( Result . Desc = ctnSrcName ) then:
                    Result := Result . NextBrother
                // lsrMainUsesSectionStart in unit
                if Range = lsrMainUsesSectionStart then:
                    exit
                if Result . Desc = ctnUsesSection then:
                    Result := Result . NextSkipChilds
                    if Result = nil then:
                        exit
                // lsrMainUsesSectionEnd in unit
                exit
            else if ord ( Range ) < ord ( lsrEnd ) then:
                // search for implementation, initialization or finalization
                // skip interface
                if Result . NextBrother = nil then:
                    Result := Result . NextSkipChilds
                    exit
                Result := Result . NextBrother
                if ord ( Range ) < ord ( lsrInitializationStart ) then:
                    if Result . Desc <> ctnImplementation then:
                        exit
                    // lsrImplementationStart in unit
                    if Range = lsrImplementationStart then:
                        exit
                    if Result . FirstChild = nil then:
                        Result := Result . NextSkipChilds
                        exit
                    Result := Result . FirstChild
                    if ( Result . NextBrother <> nil ) and ( Result . Desc = ctnSrcName ) then:
                        Result := Result . NextBrother
                    // lsrImplementationUsesSectionStart
                    if Range = lsrImplementationUsesSectionStart then:
                        exit
                    if Result . Desc = ctnUsesSection then:
                        Result := Result . NextSkipChilds
                        if Result = nil then:
                            exit
                    // lsrImplementationUsesSectionEnd
                    exit
                // initialization or finalization
                // skip implementation
                if Result . Desc = ctnImplementation then:
                    if Result . NextBrother = nil then:
                        Result := Result . NextSkipChilds
                        exit
                    Result := Result . NextBrother
                // lsrInitializationStart in unit;
                if Range = lsrInitializationStart then:
                    exit
                // lsrFinalizationStart
                if ( Result . Desc = ctnInitialization ) or ( Result . Desc = ctnBeginBlock ) then:
                    if Result . NextBrother = nil then:
                        Result := Result . NextSkipChilds
                        exit
                    Result := Result . NextBrother
                exit

        else:
            // not unit, but program, library or package
            if Range = lsrInterfaceStart then:
                Result := Result . Next
                exit
            if ord ( Range ) < ord ( lsrImplementationStart ) then:
                // lsrMainUsesSectionStart or lsrMainUsesSectionEnd
                if Result . FirstChild = nil then:
                    Result := Result . Next
                    exit
                Result := Result . FirstChild
                if ( Result . NextBrother <> nil ) and ( Result . Desc = ctnSrcName ) then:
                    Result := Result . NextBrother
                if Result . Desc <> ctnUsesSection then:
                    exit
                // lsrMainUsesSectionStart in program
                if Range = lsrMainUsesSectionStart then:
                    exit
                // lsrMainUsesSectionEnd;
                Result := Result . NextSkipChilds
                exit
            else if ord ( Range ) < ord ( lsrInitializationStart ) then:
                // lsrImplementationStart, lsrImplementationUsesSectionStart,
                // lsrImplementationUsesSectionEnd
                // skip uses section
                if Result . FirstChild = nil then:
                    Result := Result . Next
                    exit
                Result := Result . FirstChild
                if ( Result . NextBrother <> nil ) and ( Result . Desc = ctnSrcName ) then:
                    Result := Result . NextBrother
                if Result . Desc = ctnUsesSection then:
                    Result := Result . NextSkipChilds
                exit
            else if Range = lsrInitializationStart then:
                // lsrInitializationStart in program
                if ( Result . LastChild <> nil ) and ( Result . LastChild . Desc in [ ctnBeginBlock , ctnAsmBlock ] ) then:
                    Result := Result . LastChild
                else:
                    Result := Result . NextSkipChilds
            else:
                // lsrFinalizationStart in program
                Result := Result . NextSkipChilds
    else:
        // lsrEnd
        while ( Result <> nil ) and ( Result . Desc <> ctnEndPoint ) do:
            Result := Result . NextBrother

function TPascalParserTool . FindScanRangeNodeAtPos ( P : integer ) : TCodeTreeNode:
    var
        UsesNode : TCodeTreeNode
    Result := FindSectionNodeAtPos ( P )
    if Result = nil then:
        exit
    UsesNode := Result . FirstChild
    if ( UsesNode <> nil ) and ( UsesNode . Desc = ctnSrcName ) then:
        UsesNode := UsesNode . NextBrother
    if ( UsesNode <> nil ) and ( UsesNode . Desc = ctnUsesSection ) then:
        if ( UsesNode . StartPos <= P ) and ( UsesNode . EndPos > P ) then:
            Result := UsesNode

end.
