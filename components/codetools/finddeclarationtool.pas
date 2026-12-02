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
    TFindDeclarationTool enhances the TPascalReaderTool with the ability
    to find the source position or code tree node of a declaration.


  ToDo:
    - high type expression evaluation
      (i.e. at the moment: integer+integer=longint
                   wanted: integer+integer=integer)
    - make @Proc context sensitive (started, but not complete)
    - operator overloading
    - ppu, dcu files
    - many things, search for 'ToDo'
}
unit FindDeclarationTool

{$ifdef FPC}
{$mode objfpc}
{$endif}
{$H+}

interface

{$I codetools.inc}

// activate for debugging:

// mem check
{ $DEFINE MEM_CHECK}

// verbosity
{ $DEFINE CTDEBUG}
{ $DEFINE ShowTriedFiles}
{ $DEFINE ShowTriedContexts}
{ $DEFINE ShowTriedBaseContexts}
{ $DEFINE ShowTriedParentContexts}
{ $DEFINE ShowTriedIdentifiers}
{ $DEFINE ShowTriedUnits}
{ $DEFINE ShowExprEval}
{ $DEFINE ShowForInEval}
{ $DEFINE ShowFoundIdentifier}
{ $DEFINE ShowNodeCache}
{ $DEFINE ShowBaseTypeCache}
{ $DEFINE ShowCacheDependencies}
{ $DEFINE ShowCollect}
{ $DEFINE ShowProcSearch}
{ $DEFINE VerboseFindDeclarationFail}
{ $DEFINE DebugAddToolDependency}
{ $DEFINE VerboseCPS}
{ $DEFINE VerboseFindDeclarationAndOverload}
{ $DEFINE VerboseFindFileAtCursor}
{ $DEFINE VerboseFindRefMethodOverrides}
{ $DEFINE VerboseFindSourceNameReferences}
{ $DEFINE VerboseFindReferences}

{$IFDEF CTDEBUG}
{$DEFINE DebugPrefix}
{$ENDIF}
{$IFDEF ShowTriedIdentifiers}
{$DEFINE DebugPrefix}
{$ENDIF}
{$IFDEF ShowTriedContexts}
{$DEFINE DebugPrefix}
{$ENDIF}
{$IFDEF ShowExprEval}
{$DEFINE ShowForInEval}
{$ENDIF}

// LazUtils
// Codetools
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , Types , AVL_Tree , LazFileUtils , LazStringUtils , LazUtilities , CodeToolsStrConsts , CodeTree , CodeAtom , CustomCodeTool , SourceLog , KeywordFuncLists , BasicCodeTools , LinkScanner , CodeCache , DirectoryCacher , PascalParserTool , PascalReaderTool , FileProcs , DefineTemplates , FindDeclarationCache

type
    TFindDeclarationTool = class

    //----------------------------------------------------------------------------
    // variable atoms

    // undefined
    // empty or space
    // an identifier
    // an identifier with special meaning to the compiler
    // specialize keyword
    // .
    // AS keyword
    // INHERITED keyword
    // ^
    // (
    // )
    // [
    // ]
    // @
    // other keywords
    // decimal, & octal, % binary, $ hex
    // '' or #
    TVariableAtomType = ( vatNone , vatSpace , vatIdentifier , vatPreDefIdentifier , vatSpecialize , vatPoint , vatAS , vatINHERITED , vatUp , vatRoundBracketOpen , vatRoundBracketClose , vatEdgedBracketOpen , vatEdgedBracketClose , vatAddrOp , vatKeyword , vatNumber , vatStringConstant )

const
    // for nicer debugging output
    VariableAtomTypeNames : array [ TVariableAtomType ] of string = ( '<None>' , 'Space' , 'Ident' , 'PreDefIdent' , 'Specialize' , 'Point' , 'AS' , 'INHERITED' , 'Up^ ' , 'Bracket(' , 'Bracket)' , 'Bracket[' , 'Bracket]' , 'AddrOperator@ ' , 'Keyword' , 'Number' , 'StringConstant' )

type
    //----------------------------------------------------------------------------
    // searchpath delimiter is semicolon
    TOnGetSearchPath = function ( Sender : TObject ) : string of object
    TOnGetSrcPathForCompiledUnit = function ( Sender : TObject ; const Filename : string ) : string of object

    //----------------------------------------------------------------------------
    TOnGetMethodName = function ( const AMethod : TMethod ; CheckOwner : TObject ) : string of object
    TOnGetClassUnitName = function ( aClass : TClass ) : string of object

    //----------------------------------------------------------------------------
    // flags/states for searching
    // if context is a class, search also in
    //    ancestors/interfaces
    // if identifier not found in current context,
    //    proceed in prior nodes on same lvl and parents
    // skip context and proceed in prior/parent context
    // stay in current source
    // instead of searching in prior nodes, search in
    //    next nodes (successors)
    // raise exception if identifier not found
    //    predefined identifiers will not raise
    // raise an exception even if the identifier
    // is a predefined identifier
    //find inaccessible private+protected fields
    // found proc fits, even if parameters are missing
    // incompatible procs are ignored
    // ignore param lists and take the first proc found
    // do not search for the base type of a variable,
    //   instead return the variable declaration
    // if function is found, return result type
    // really only if function is found, return result type
    // check also if identifier Result is function or operator result
    // do not resolve enum to its enum type
    // search the class of a 'class of', the interface of a unit
    // when a class forward was found search the class
    // return every reachable identifier
    // set, when searching for an identifier of the
    //   top lvl variable. Calling DoOnIdentifierFound.
    // result will not be cached
    // operand will be extracted
    // used with fdfExtractOperand to resolve properties to getters
    // search in class/record/type helpers too
    // search in helpers after current class (used with inherited call in helper)
    // do not resolve TMyString = type string;
    // return expression type even if an operator error was found
    // if you search for an expression result type of a "function A(B: string): string", override the result type with type of B expression
    TFindDeclarationFlag = ( fdfSearchInAncestors , fdfSearchInParentNodes , fdfIgnoreCurContextNode , fdfIgnoreUsedUnits , fdfSearchForward , fdfExceptionOnNotFound , fdfExceptionOnPredefinedIdent , fdfIgnoreClassVisibility , fdfIgnoreMissingParams , fdfOnlyCompatibleProc , fdfIgnoreOverloadedProcs , fdfFindVariable , fdfFunctionResult , fdfStrictFunctionResult , fdfPredefinedResult , fdfEnumIdentifier , fdfFindChildren , fdfSkipClassForward , fdfCollect , fdfTopLvlResolving , fdfDoNotCache , fdfExtractOperand , fdfPropertyResolving , fdfSearchInHelpers , fdfSearchInHelpersInTheEnd , fdfTypeType , fdfIgnoreOperatorError , fdfOverrideStringTypesWithFirstParamType )
    TFindDeclarationFlags = set of TFindDeclarationFlag

const
    // masks to pass flags to sub searches
    fdfGlobals = [ fdfExceptionOnNotFound , fdfTopLvlResolving , fdfExtractOperand , fdfPropertyResolving , fdfOverrideStringTypesWithFirstParamType ]
    fdfGlobalsAndAncestor = fdfGlobals + [ fdfSearchInAncestors ]
    fdfGlobalsSameIdent = fdfGlobals + [ fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreUsedUnits , fdfDoNotCache , fdfOnlyCompatibleProc , fdfSearchInAncestors , fdfCollect , fdfSearchInHelpers ]
    // initial flags for searches
    fdfDefaultForExpressions = [ fdfSearchInParentNodes , fdfSearchInAncestors , fdfSearchInHelpers , fdfExceptionOnNotFound , fdfIgnoreCurContextNode ]

type
    // flags/states for result
    TFoundDeclarationFlag = ( fodDoNotCache )
    TFoundDeclarationFlags = set of TFoundDeclarationFlag

    //----------------------------------------------------------------------------
type
    TFindDeclarationParams = class

    TFindContext = record:
        Node : TCodeTreeNode
        Tool : TFindDeclarationTool
    PFindContext = ^ TFindContext
    TFindContextArray = array of TFindContext

const
    CleanFindContext : TFindContext = ( Node : nil ; Tool : nil )

type
    //----------------------------------------------------------------------------
    { TExpressionTypeDesc describes predefined types
    The Freepascal compiler can automatically convert them
  }
    // undefined
    // a node
    // char
    // ansichar
    // widechar
    // real
    // single
    // double
    // extended
    // cextended
    // currency
    // comp
    // int64
    // cardinal
    // qword
    // boolean
    // bytebool
    // wordbool
    // longbool
    // qwordbool
    // boolean8
    // boolean16
    // boolean32
    // boolean64
    // string
    // ansistring
    // shortstring
    // widestring
    // unicodestring
    // pchar
    // pointer
    // file
    // text
    // enum, number, integer
    // string, string constant, char constant
    // real number
    // [] set
    // true, false
    // longint
    // longword
    // word
    // smallint
    // shortint
    // byte
    // depends on compiler and platform
    // depends on compiler and platform
    // SUCC, PREC, LOW, HIGH, ORD, LENGTH, COPY (1.1), ...
    // variant
    // OleVariant
    // jsvalue only in Pas2JS, similar to variant
    // nil  = pointer, class, procedure, method, ...
    // SizeInt for Length intrinsic
    TExpressionTypeDesc = ( xtNone , xtContext , xtChar , xtAnsiChar , xtWideChar , xtReal , xtSingle , xtDouble , xtExtended , xtCExtended , xtCurrency , xtComp , xtInt64 , xtCardinal , xtQWord , xtBoolean , xtByteBool , xtWordBool , xtLongBool , xtQWordBool , xtBoolean8 , xtBoolean16 , xtBoolean32 , xtBoolean64 , xtString , xtAnsiString , xtShortString , xtWideString , xtUnicodeString , xtPChar , xtPointer , xtFile , xtText , xtConstOrdInteger , xtConstString , xtConstReal , xtConstSet , xtConstBoolean , xtLongint , xtLongWord , xtWord , xtSmallInt , xtShortInt , xtByte , xtNativeInt , xtNativeUInt , xtCompilerFunc , xtVariant , xtOleVariant , xtJSValue , xtNil , xtSizeInt )
    // Do not define: TExpressionTypeDescs = set of TExpressionTypeDesc;
    // There are too many enums, so the set would be big and slow

var
    ExpressionTypeDescNames : array [ TExpressionTypeDesc ] of string = ( 'None' , 'Context' , 'Char' , 'AnsiChar' , 'WideChar' , 'Real' , 'Single' , 'Double' , 'Extended' , 'CExtended' , 'Currency' , 'Comp' , 'Int64' , 'Cardinal' , 'QWord' , 'Boolean' , 'ByteBool' , 'WordBool' , 'LongBool' , 'QWordBool' , 'Boolean8' , 'Boolean16' , 'Boolean32' , 'Boolean64' , 'String' , 'AnsiString' , 'ShortString' , 'WideString' , 'UnicodeString' , 'PChar' , 'Pointer' , 'File' , 'TextFile' , 'ConstOrdInt' , 'ConstString' , 'ConstReal' , 'ConstSet' , 'ConstBoolean' , 'LongInt' , 'LongWord' , 'Word' , 'SmallInt' , 'ShortInt' , 'Byte' , 'NativeInt' , 'NativeUInt' , 'CompilerFunc' , 'Variant' , 'OleVariant' , 'JSValue' , 'Nil' , 'SizeInt' )

const
    xtAllTypes = [ Low ( TExpressionTypeDesc ) .. High ( TExpressionTypeDesc ) ] - [ xtNone ]
    xtAllPredefinedTypes = xtAllTypes - [ xtContext ]
    xtAllConstTypes = [ xtConstOrdInteger , xtConstBoolean , xtConstReal , xtConstString , xtConstSet , xtCompilerFunc , xtNil ]
    xtAllIdentTypes = xtAllTypes - xtAllConstTypes
    xtAllIdentPredefinedTypes = xtAllIdentTypes - [ xtContext ]
    xtAllIntegerTypes = [ xtInt64 , xtQWord , xtConstOrdInteger , xtLongint , xtLongWord , xtWord , xtCardinal , xtSmallInt , xtShortInt , xtByte , xtNativeInt , xtNativeUInt , xtSizeInt ]
    xtAllBooleanTypes = [ xtBoolean , xtByteBool , xtWordBool , xtLongBool , xtQWordBool , xtBoolean8 , xtBoolean16 , xtBoolean32 , xtBoolean64 ]
    xtAllRealTypes = [ xtReal , xtConstReal , xtSingle , xtDouble , xtExtended , xtCExtended , xtCurrency , xtComp ]
    xtAllStringTypes = [ xtConstString , xtShortString , xtString , xtAnsiString ]
    xtAllWideStringTypes = [ xtConstString , xtWideString , xtUnicodeString ]
    xtAllPointerTypes = [ xtPointer , xtNil ]
    xtAllTypeHelperTypes = xtAllPredefinedTypes - [ xtCompilerFunc , xtVariant , xtOleVariant , xtJSValue , xtNil ]
    xtAllStringCompatibleTypes = xtAllStringTypes + [ xtChar , xtAnsiChar , xtJSValue ]
    xtAllWideStringCompatibleTypes = xtAllWideStringTypes + [ xtWideChar , xtChar ]

    xtAllIntegerConvertibles = xtAllIntegerTypes
    xtAllRealConvertibles = xtAllRealTypes + xtAllIntegerTypes
    xtAllStringConvertibles = xtAllStringCompatibleTypes + [ xtPChar ]
    xtAllWideStringConvertibles = xtAllWideStringCompatibleTypes + [ xtPChar ]
    xtAllBooleanConvertibles = xtAllBooleanTypes + [ xtConstBoolean ]
    xtAllPointerConvertibles = xtAllPointerTypes + [ xtPChar ]
    xtAllPas2JSExtraTypes = [ xtJSValue , xtNativeInt , xtNativeUInt ]

type
    { TExpressionType is used for compatibility check
    A compatibility check is done by comparing two TExpressionType

    if Desc = xtConstSet, SubDesc contains the element type of the set
    if Context.Node<>nil, it contains the corresponding codetree node
    if Desc = xtPointer then SubDesc contains the type e.g. xtChar
  }
    TExpressionType = record:
        Desc : TExpressionTypeDesc
        SubDesc : TExpressionTypeDesc
        Context : TFindContext
    PExpressionType = ^ TExpressionType

const
    CleanExpressionType : TExpressionType = ( Desc : xtNone ; SubDesc : xtNone ; Context : ( Node : nil ; Tool : nil ) )

type
    //----------------------------------------------------------------------------
    // TTypeCompatibility is the result of a compatibility check
    // exactly same type, can be used for var parameters
    // type can be auto converted, can not be used for var parameters
    // type is incompatible
    TTypeCompatibility = ( tcExact , tcCompatible , tcIncompatible )
    TTypeCompatibilityList = ^ TTypeCompatibility

const
    // convertable, but not allowed for var params
    TypeCompatibilityNames : array [ TTypeCompatibility ] of string = ( 'Exact' , 'Compatible' , 'Incompatible' )

type
    //----------------------------------------------------------------------------
    // TExprTypeList is used for compatibility checks of whole parameter lists
    TExprTypeList = class:
        private
        FCapacity : integer
        procedure SetCapacity ( const AValue : integer )
        protected
        procedure Grow
        public
        Count : integer
        Items : PExpressionType
        AliasTypes : PFindContext
        procedure Add ( const ExprType : TExpressionType )
        procedure Add ( const ExprType : TExpressionType ; const AliasType : TFindContext )
        procedure AddFirst ( const ExprType : TExpressionType )
        property Capacity : integer read FCapacity write SetCapacity
        destructor Destroy; override;
        function AsString : string
        function CalcMemSize : PtrUInt

type

    { TOperand }

    TOperand = record:
        Expr : TExpressionType
        AliasType : TFindContext

    //----------------------------------------------------------------------------
    // TTypeAliasOrderList is used for comparing type aliases in binary operators

    { TTypeAliasItem }

    TTypeAliasItem = class:
        public
        AliasName : string
        Position : Integer

    TTypeAliasOrderList = class:
        private
        FTree : TAVLTree
        public
        constructor Create ( const AliasNames : array of string )
        destructor Destroy; override;
        procedure Add ( const AliasName : string )
        procedure Add ( const AliasNames : array of string )
        procedure Insert ( const AliasName : string ; const Pos : Integer )
        procedure InsertBefore ( const AliasName , BeforeAlias : string )
        procedure InsertAfter ( const AliasName , AfterAlias : string )
        procedure Delete ( const Pos : Integer )
        procedure Delete ( const AliasName : string )
        function IndexOf ( const AliasName : string ) : Integer
        function Compare ( const AliasName1 , AliasName2 : string ) : Integer
        function Compare ( const Operand1 , Operand2 : TOperand ; Tool : TFindDeclarationTool ; CleanPos : Integer ) : TOperand

function CompareTypeAliasItems ( Item1 , Item2 : Pointer ) : Integer
function CompareTypeAliasItemString ( AliasName , Item : Pointer ) : Integer

type
    //----------------------------------------------------------------------------
    // TFoundProc is used for comparing overloaded procs
    PFoundProc = ^ TFoundProc
    // the expression input list, which should fit into the searched proc
    TFoundProc = record:
        ExprInputList : TExprTypeList
        // the best proc found till now
        Context : TFindContext
        // if the proc was already compared (CacheValid=true), then some of the
        // compatibility check results are cached.
        CacheValid : boolean
        ProcCompatibility : TTypeCompatibility
        ParamCompatibilityList : TTypeCompatibilityList
        // each TFindDeclarationParams has a list of PFoundProc
        Owner : TObject
        Next , Prior : PFoundProc

    //---------------------------------------------------------------------------
type
    TIdentifierFoundResult = ( ifrProceedSearch , ifrAbortSearch , ifrSuccess )

const
    IdentifierFoundResultNames : array [ TIdentifierFoundResult ] of string = ( 'ProceedSearch' , 'AbortSearch' , 'Success' )

type
    TOnIdentifierFound = function ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult of object
    TOnFindUsedUnit = function ( SrcTool : TFindDeclarationTool ; const TheUnitName , TheUnitInFilename : string ) : TCodeBuffer of object
    TOnGetCodeToolForBuffer = function ( Sender : TObject ; Code : TCodeBuffer ; GoToMainCode : boolean ) : TFindDeclarationTool of object
    TOnGetDirectoryCache = function ( const ADirectory : string ) : TCTDirectoryCache of object

    TFDHelpersListKind = ( fdhlkDelphiHelper , fdhlkObjCCategory )

    { TFDHelpersListItem }

    TFDHelpersListItem = class ( TObject ):
        ForExprType : TExpressionType
        HelperContext : TFindContext
        // Node.Desc (ctnClassHelper, ctnRecordHelper, ctnTypeHelper) or (ctnObjCCategory)
        function CalcMemSize : PtrUInt

    { TFDHelpersListRec }

    TFDHelpersListRec = record:
        ForExprType : TExpressionType
        HelperContext : TFindContext

    { TFDHelpersList }

    TFDHelpersList = class:
        private
        FKind : TFDHelpersListKind
        FTree : TAVLTree
        { tree of TFDHelpersListItem sorted for CompareHelpersList.
       Nodes with same key (ForExprType) are chronologically ordered from left to right. }
        procedure AddChronologically ( Item : TFDHelpersListItem )
        public
        function AddFromHelperNode ( HelperNode : TCodeTreeNode ; Tool : TFindDeclarationTool ; Replace : Boolean ) : TFDHelpersListItem
        procedure AddFromList ( const Tool : TFindDeclarationTool ; const ExtList : TFDHelpersList )
        function IterateFromClassNode ( ClassNode : TCodeTreeNode ; Tool : TFindDeclarationTool ; out HelperContext : TFindContext ; out Iterator : TAVLTreeNode ) : boolean
        // returns newest (rightmost)
        function GetNext ( out HelperContext : TFindContext ; var Iterator : TAVLTreeNode ) : boolean
        function FindFromExprType ( const ExprType : TExpressionType ) : TFindContext
        // returns newest (rightmost)
        procedure DeleteHelperNode ( HelperNode : TCodeTreeNode ; Tool : TFindDeclarationTool )
        constructor Create ( aKind : TFDHelpersListKind )
        destructor Destroy; override;
        procedure Clear
        function Count : Integer
        function CalcMemSize : PtrUInt
        procedure WriteDebugReport
        property Kind : TFDHelpersListKind read FKind
        property Tree : TAVLTree read FTree

    { TGenericParams }

    // values given in "specialize" statement
    TGenericParams = record:
        ParamValuesTool : TFindDeclarationTool
        SpecializeParamsNode : TCodeTreeNode
        // "generic" definition to which those values can be applied
        GenericTool : TFindDeclarationTool
        GenericNode : TCodeTreeNode
        // *chain* of earlier params, in case of nested generic
        // there will always be 0 or 1 entry. This acts like a pointer, only with automatic FreeMem
        OuterGenParam : array of TGenericParams

    TFindDeclarationInput = record:
        Flags : TFindDeclarationFlags
        Identifier : PChar
        IdentifierNode : TCodeTreeNode
        IdentifierGenParamCount : integer
        ContextNode : TCodeTreeNode
        OnIdentifierFound : TOnIdentifierFound
        IdentifierTool : TFindDeclarationTool
        FoundProc : PFoundProc

    { TFindDeclarationParams
    This contains the parameters for find declaration, the result, the hooks
    and the memory management for dynamic search data.
    It can be re-used. That means, the search parameters can be saved, changed
    and restored (load).
    The static parameters are stored on the stack, while the dynamic data
    (e.g. FoundProc) is stored in a private list (FirstFoundProc).
    For speed reasons the find declaration does not use try..finally and that's
    why some saved data is not explicitely freed. Therefore the Load method
    frees all dynamic data, that was later saved too.
    That's why the following code is forbidden:
      Save(Data1);
      Save(Data2);
      Load(Data1); // this will free Data2
      Load(Data2);
    
    When searching a procedure, the parameter list must be compared.
    The parameter list of the currently best fitting procedure is stored in
    FoundProc.
      }

    TFindDeclarationParams = class ( TObject ):
        private
        FFoundProcStackFirst : PFoundProc
        //list of all saved PFoundProc
        FFoundProcStackLast : PFoundProc
        FExtractedOperand : string
        FHelpers : array [ TFDHelpersListKind ] of TFDHelpersList
        FFreeHelpers : array [ TFDHelpersListKind ] of Boolean
        FNeedHelpers : Boolean
        FKnownIdentifierLength : integer
        FKnownIdentifierSpecializeParamCnt : integer
        FKnownIdentSpecializeParamCntValid : boolean
        FIdentifierGenParamCount : integer
        // -1 = derive from IdentifierNode
        FSpecializedType : string
        FSpecializedClass : string
        procedure ClearFoundProc
        procedure FreeFoundProc ( aFoundProc : PFoundProc ; FreeNext : boolean )
        procedure RemoveFoundProcFromList ( aFoundProc : PFoundProc )
        private
        procedure SetFoundProc ( const ProcContext : TFindContext )
        procedure ChangeFoundProc ( const ProcContext : TFindContext ; ProcCompatibility : TTypeCompatibility ; ParamCompatibilityList : TTypeCompatibilityList )
        private
        procedure SetGenericParamValues ( SpecializeParamsTool : TFindDeclarationTool ; SpecializeNode : TCodeTreeNode ; GenericTool : TFindDeclarationTool ; GenericNode : TCodeTreeNode )
        procedure AppendGenericParamValues ( AGenParams : TGenericParams )
        function FindGenericParamType : Boolean
        procedure AddOperandPart ( aPart : string )
        property ExtractedOperand : string read FExtractedOperand
        function IsFoundProcFinal : boolean
        procedure PrettifyResult
        procedure ConvertResultCleanPosToCaretPos
        procedure ClearResult ( CopyCacheFlags : boolean )
        procedure ClearInput
        public
        // input parameters:
        Flags : TFindDeclarationFlags
        Identifier : PChar
        IdentifierNode : TCodeTreeNode
        // used for specialize to have count of gen-params
        StartTool : TFindDeclarationTool
        StartNode : TCodeTreeNode
        Parent : TFindDeclarationParams
        ContextNode : TCodeTreeNode
        OnIdentifierFound : TOnIdentifierFound
        IdentifierTool : TFindDeclarationTool
        FoundProc : PFoundProc
        Data : Pointer
        // global params
        OnTopLvlIdentifierFound : TOnIdentifierFound
        GenParams : TGenericParams
        // results:
        NewNode : TCodeTreeNode
        NewCleanPos : integer
        NewCodeTool : TFindDeclarationTool
        NewPos : TCodeXYPosition
        NewTopLine : integer
        NewFlags : TFoundDeclarationFlags
        constructor Create ( ParentParams : TFindDeclarationParams = nil )
        constructor Create ( Tool : TFindDeclarationTool ; AContextNode : TCodeTreeNode )
        destructor Destroy; override;
        procedure Clear
        procedure Save ( out Input : TFindDeclarationInput )
        procedure Load ( Input : TFindDeclarationInput ; FreeInput : boolean )
        procedure SetResult ( const AFindContext : TFindContext )
        procedure SetResult ( ANewCodeTool : TFindDeclarationTool ; ANewNode : TCodeTreeNode )
        procedure SetResult ( ANewCodeTool : TFindDeclarationTool ; ANewNode : TCodeTreeNode ; ANewCleanPos : integer )
        procedure SetResult ( NodeCacheEntry : PCodeTreeNodeCacheEntry )
        // NewGenParamCount: -1 = derive from NewIdentifierNode,
        // 0 = must not be a generic, >0 = number of generic parameters
        procedure SetIdentifier ( NewIdentifierTool : TFindDeclarationTool ; NewIdentifier : PChar ; NewOnIdentifierFound : TOnIdentifierFound ; const IdentifierLength : Integer = 0 ; NewIdentifierNode : TCodeTreeNode = nil ; NewGenParamCount : integer = - 1 )
        procedure WriteDebugReport
        function GetHelpers ( HelperKind : TFDHelpersListKind ; CreateIfNotExists : boolean = false ) : TFDHelpersList
        function IdentSpecializeNodeParamCount : integer
        property KnownIdentifierLength : integer read FKnownIdentifierLength
        property SpecializedTypeName : string read FSpecializedType
        property SpecializedClassName : string read FSpecializedClass

    //----------------------------------------------------------------------------
    // TFindDeclarationTool is source based and can therefore search for more
    // than declarations:
type
    // search for include file
    // stop if already on a declaration, otherwise search previous declaration with same identifier
    // for parameter: search the corresponding of the forward declaration (e.g. in the interface or class)
    // for procedure: search the corresponding of the forward declaration
    // if searching for a unit name, return the source name node
    // when a forward class was found, jump further to the class
    TFindSmartFlag = ( fsfIncludeDirective , fsfFindMainDeclaration , fsfSearchSourceName , fsfSkipClassForward , fsfSkipPropertyWithoutType )
    TFindSmartFlags = set of TFindSmartFlag
const
    DefaultFindSmartFlags = [ fsfIncludeDirective ]
    DefaultFindSmartHintFlags = DefaultFindSmartFlags + [ fsfFindMainDeclaration ]

type
    TFindSrcStartType = ( fsstIdentifier )

    // omit properties without type and attributes
    // omit foward classes and procedures
    // omit overloads when start is a definition
    // ignore other overloads of an identifier within the same unit
    TFindDeclarationListFlag = ( fdlfWithoutEmptyProperties , fdlfWithoutForwards , fdlfIfStartIsDefinitionStop , fdlfOneOverloadPerUnit )
    TFindDeclarationListFlags = set of TFindDeclarationListFlag

    // proc node of operator
    // classnode of result type of operator
    // function or property with modifier 'enumerator Current'
    // expression type of 'enumerator Current'
    TFindOperatorEnumerator = ( foeProcNode , foeResultClassNode , foeEnumeratorCurrentNode , foeEnumeratorCurrentExprType )

    // flags for FindReferences
    // continue search on method overrides
    // find references in LFM files
    // call the designer for renaming components
    // find references for true Result or Self
    TFindRefsFlag = ( frfMethodOverrides , frfIncludingLFM , frfRename , frfPredefinedIdentifiers )
    TFindRefsFlags = set of TFindRefsFlag

    // unit by name
    TFindFileAtCursorFlag = ( ffatNone , ffatUsedUnit , ffatIncludeFile , ffatDisabledIncludeFile , ffatResource , ffatDisabledResource , ffatLiteral , ffatComment , ffatUnit )
    TFindFileAtCursorFlags = set of TFindFileAtCursorFlag
const
    DefaultFindFileAtCursorAllowed = [ Low ( TFindFileAtCursorFlag ) .. high ( TFindFileAtCursorFlag ) ]

type
    //----------------------------------------------------------------------------
    ECodeToolUnitNotFound = class ( ECodeToolFileNotFound ):

    //----------------------------------------------------------------------------

    TFindIdentifierInUsesSection_FindMissingFPCUnit = class:
        private
        FUnitName : string
        FFound : Boolean
        FResults : TStringList
        procedure Iterate ( const AFilename : string )
        public
        constructor Create
        destructor Destroy; override;
        function Find ( const AUnitName : string ; const ADirectoryCache : TCTDirectoryCache ) : Boolean
        function IsInResults ( const AUnitName : string ) : Boolean

    //----------------------------------------------------------------------------

    { TFindDeclarationTool }

    TFindDeclarationTool = class ( TPascalReaderTool ):
        private
        FAdjustTopLineDueToComment : boolean
        FDirectoryCache : TCTDirectoryCache
        FFindMissingFPCUnits : TFindIdentifierInUsesSection_FindMissingFPCUnit
        FInterfaceIdentifierCache : TInterfaceIdentifierCache
        FInterfaceHelperCache : array [ TFDHelpersListKind ] of TFDHelpersList
        FOnFindUsedUnit : TOnFindUsedUnit
        FOnGetClassUnitName : TOnGetClassUnitName
        FOnGetCodeToolForBuffer : TOnGetCodeToolForBuffer
        FOnGetDirectoryCache : TOnGetDirectoryCache
        FOnGetMethodName : TOnGetMethodname
        FOnGetSrcPathForCompiledUnit : TOnGetSrcPathForCompiledUnit
        FOnGetUnitSourceSearchPath : TOnGetSearchPath
        FFirstNodeCache : TCodeTreeNodeCache
        FOnRescanFPCDirectoryCache : TNotifyEvent
        FRootNodeCache : TCodeTreeNodeCache
        FFirstBaseTypeCache : TBaseTypeCache
        FDependentCodeTools : TAVLTree
        // the codetools, that depend on this codetool
        FDependsOnCodeTools : TAVLTree
        // the codetools, that this codetool depends on
        FTypeOfNodesInProgress : TFPList
        // list of ctnTypeOf nodes, to detect cycles
        FClearingDependentNodeCaches : boolean
        FCheckingNodeCacheDependencies : boolean
        FSourcesChangeStep , FFilesChangeStep : int64
        FInitValuesChangeStep : integer
        FTruePredefinedResult : boolean
        // sharing evaluated status of "Result" identifier
        FTrueSelf : boolean
        // sharing evaluated status of "Self" identifier

        {$IFDEF DebugPrefix}
        DebugPrefix : string
        procedure IncPrefix
        procedure DecPrefix
        {$ENDIF}
        function FindDeclarationInUsesSection ( UsesNode : TCodeTreeNode ; CleanPos : integer ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        function FindEnumInContext ( Params : TFindDeclarationParams ) : boolean
        // sub methods for FindIdentifierInContext
        function DoOnIdentifierFound ( Params : TFindDeclarationParams ; FoundNode : TCodeTreeNode ) : TIdentifierFoundResult
        function FindIdentifierInProcContext ( ProcContextNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : TIdentifierFoundResult
        function FindIdentifierInClassOfMethod ( ProcContextNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean
        function FindIdentifierInWithVarContext ( WithVarNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean
        function FindIdentifierInAncestors ( ClassNode : TCodeTreeNode ; Params : TFindDeclarationParams ; var IdentFoundResult : TIdentifierFoundResult ) : boolean
        function FindIdentifierInAncestors ( ClassNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean
        function FindIdentifierInUsesSection ( UsesNode : TCodeTreeNode ; Params : TFindDeclarationParams ; FindMissingFPCUnits : Boolean ) : boolean
        function FindIdentifierInHiddenUsedUnits ( Params : TFindDeclarationParams ) : boolean
        function FindIdentifierInUsedUnit ( const AnUnitName : string ; Params : TFindDeclarationParams ; ErrorPos : integer ) : boolean
        function FindIdentifierInTypeOfConstant ( VarConstNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean
        // utils for result & self processing
        function PreviousSourceAtomIsPoint ( SrcPos : PChar ) : boolean
        Function MaybePredefinedResult ( CursorNode : TCodeTreeNode ; CleanCursorPos : integer ; DefaultResultNode , ResultTypeNode : PTCodeTreeNode ) : boolean
        Function MaybeSelf ( CursorNode : TCodeTreeNode ; CleanCursorPos : integer ; DefaultResultNode , ClassTypeNode : PTCodeTreeNode ; FirstAttempt : boolean = true ) : boolean

        protected
        WordIsPredefinedIdentifier : TKeyWordFunctionList
        procedure RaiseUsesExpected ( id : int64 )
        procedure RaiseStrConstExpected ( id : int64 )
        protected
        // node caches
        procedure DoDeleteNodes ( StartNode : TCodeTreeNode ); override;
        function CheckDependsOnNodeCaches ( CheckedTools : TAVLTree = nil ) : boolean
        procedure ClearNodeCaches
        procedure ClearDependentNodeCaches
        procedure ClearDependsOnToolRelationships
        procedure AddToolDependency ( DependOnTool : TFindDeclarationTool )
        function CreateNewNodeCache ( Node : TCodeTreeNode ) : TCodeTreeNodeCache
        function CreateNewBaseTypeCache ( Tool : TFindDeclarationTool ; Node : TCodeTreeNode ) : TBaseTypeCache
        procedure CreateBaseTypeCaches ( NodeStack : PCodeTreeNodeStack ; const Result : TFindContext )
        function GetNodeCache ( Node : TCodeTreeNode ; CreateIfNotExists : boolean ) : TCodeTreeNodeCache
        procedure AddResultToNodeCaches ( StartNode , EndNode : TCodeTreeNode ; SearchedForward : boolean ; Params : TFindDeclarationParams ; SearchRangeFlags : TNodeCacheEntryFlags )
        protected
        // expressions, operands, variables
        function IsNodeSingleAtom ( Node : TCodeTreeNode ) : boolean
        function GetCurrentAtomType : TVariableAtomType
        function FindEndOfTerm ( StartPos : integer ; ExceptionIfNoVariableStart , WithAsOperator : boolean ) : integer
        // read one operand
        function FindStartOfTerm ( EndPos : integer ; InType : boolean ) : integer
        function NodeTermInType ( Node : TCodeTreeNode ) : boolean
        function FindExpressionTypeOfTerm ( StartPos , EndPos : integer ; Params : TFindDeclarationParams ; WithAsOperator : boolean ; AliasType : PFindContext = nil ; DefaultResultNode : TCodeTreeNode = nil ) : TExpressionType
        function FindEndOfExpression ( StartPos : integer ) : integer
        // read all operands and operators
        function ReadOperandTypeAtCursor ( Params : TFindDeclarationParams ; MaxEndPos : integer = - 1 ; AliasType : PFindContext = nil ) : TExpressionType
        function FindExpressionTypeOf_TypeOf ( TypeOfNode : TCodeTreeNode ; Params : TFindDeclarationParams ; AliasType : PFindContext = nil ) : TExpressionType
        function FindExpressionTypeOfPredefinedIdentifier ( StartPos : integer ; Params : TFindDeclarationParams ; AliasType : PFindContext = nil ) : TExpressionType
        function FindExpressionTypeOfConstSet ( Node : TCodeTreeNode ) : TExpressionType
        function GetDefaultStringType : TExpressionTypeDesc
        function CalculateBinaryOperator ( LeftOperand , RightOperand : TOperand ; BinaryOperator : TAtomPosition ; Params : TFindDeclarationParams ) : TOperand
        function CombineStatementExprOperands ( ThenOperand , ElseOperand : TOperand ; Params : TFindDeclarationParams ; CleanPos : integer ) : TOperand
        function FindCommonAncestorClass ( const Context1 , Context2 : TFindContext ; Params : TFindDeclarationParams ) : TFindContext
        function GetParameterNode ( Node : TCodeTreeNode ) : TCodeTreeNode
        function GetExpressionTypeOfTypeIdentifier ( Params : TFindDeclarationParams ) : TExpressionType
        function FindTermTypeAsString ( TermPos : TAtomPosition ; Params : TFindDeclarationParams ; out ExprType : TExpressionType ) : string
        function FindForInTypeAsString ( TermPos : TAtomPosition ; CursorNode : TCodeTreeNode ; Params : TFindDeclarationParams ; out ExprType : TExpressionType ) : string
        function FindEnumeratorOfClass ( ClassNode : TCodeTreeNode ; ExceptionOnNotFound : boolean ; out ExprType : TExpressionType ; AliasType : PFindContext = nil ; ParentParams : TFindDeclarationParams = nil ) : boolean
        function FindOperatorEnumerator ( Node : TCodeTreeNode ; ExprType : TExpressionType ; Need : TFindOperatorEnumerator ; out ResultExprType : TExpressionType ) : boolean
        function FindElementTypeOfArrayType ( ArrayNode : TCodeTreeNode ; out ExprType : TExpressionType ; AliasType : PFindContext ; ParentParams : TFindDeclarationParams = nil ) : boolean
        function CheckOperatorEnumerator ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult
        function CheckModifierEnumeratorCurrent ( {%H-} Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult
        function IsTermEdgedBracket ( TermPos : TAtomPosition ; out EdgedBracketsStartPos : integer ) : boolean
        function IsTermNamedPointer ( TermPos : TAtomPosition ; out ExprType : TExpressionType ) : boolean
        function FindSetOfEnumerationType ( EnumNode : TCodeTreeNode ) : TCodeTreeNode
        function FindPointerOfIdentifier ( TypeNode : TCodeTreeNode ) : TCodeTreeNode
        function FindExprTypeAsString ( const ExprType : TExpressionType ; TermCleanPos : integer ; AliasType : PFindContext = nil ) : string
        protected
        function CheckSrcIdentifier ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult
        function CheckPathGenParamCount ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult
        function FindDeclarationOfIdentAtParam ( Params : TFindDeclarationParams ; out ExprType : TExpressionType ; DefaultResultNode : TCodeTreeNode = nil ) : boolean
        function FindDeclarationOfIdentAtParam ( Params : TFindDeclarationParams ; DefaultResultNode : TCodeTreeNode = nil ) : boolean
        function IdentifierIsDefined ( const IdentAtom : TAtomPosition ; ContextNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean
        function FindContextNodeAtCursor ( Params : TFindDeclarationParams ) : TFindContext
        function FindClassOfMethod ( ProcNode : TCodeTreeNode ; FindClassContext , ExceptionOnNotFound : boolean ) : TCodeTreeNode
        function FindClassMember ( aClassNode : TCodeTreeNode ; Identifier : PChar ) : TCodeTreeNode
        function FindForwardIdentifier ( Params : TFindDeclarationParams ; out IsForward : boolean ) : boolean
        function FindNonForwardClass ( ForwardNode : TCodeTreeNode ) : TCodeTreeNode
        function FindNonForwardClass ( Params : TFindDeclarationParams ) : boolean
        function FindIdentifierInInterface ( AskingTool : TFindDeclarationTool ; Params : TFindDeclarationParams ) : boolean
        function CompareNodeIdentifier ( Node : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean
        function GetInterfaceNode : TCodeTreeNode
        function CompatibilityList1IsBetter ( List1 , List2 : TTypeCompatibilityList ; ListCount : integer ) : boolean
        function IsParamExprListCompatibleToNodeList ( FirstTargetParameterNode : TCodeTreeNode ; SourceExprParamList : TExprTypeList ; IgnoreMissingParameters : boolean ; Params : TFindDeclarationParams ; CompatibilityList : TTypeCompatibilityList ) : TTypeCompatibility
        function IsParamNodeListCompatibleToParamNodeList ( FirstTargetParameterNode , FirstSourceParameterNode : TCodeTreeNode ; Params : TFindDeclarationParams ; CompatibilityList : TTypeCompatibilityList ) : TTypeCompatibility
        function CreateParamExprListFromStatement ( StartPos : integer ; Params : TFindDeclarationParams ; GetAlias : boolean = false ) : TExprTypeList
        function ContextIsDescendOf ( const DescendContext , AncestorContext : TFindContext ; Params : TFindDeclarationParams ) : boolean
        function IsCompatible ( TargetNode : TCodeTreeNode ; const ExpressionType : TExpressionType ; Params : TFindDeclarationParams ) : TTypeCompatibility
        function IsCompatible ( TargetType , ExpressionType : TExpressionType ; Params : TFindDeclarationParams ) : TTypeCompatibility
        function IsBaseCompatible ( const TargetType , ExpressionType : TExpressionType ; Params : TFindDeclarationParams ) : TTypeCompatibility
        function CheckParameterSyntax ( StartPos , CleanCursorPos : integer ; out ParameterAtom , ProcNameAtom : TAtomPosition ; out ParameterIndex : integer ) : boolean
        procedure OnFindUsedUnitIdentifier ( Sender : TPascalParserTool ; IdentifierCleanPos : integer ; Range : TEPRIRange ; Node : TCodeTreeNode ; Data : Pointer ; var {%H-} Abort : boolean ; RefsStart : integer )
        public
        constructor Create
        destructor Destroy; override;
        procedure ConsistencyCheck; override;
        procedure CalcMemSize ( Stats : TCTMemStats ); override;
        function GetClassUnitName ( aClass : TClass ) : string

        procedure BeginParsing ( Range : TLinkScannerRange ); override;
        procedure ValidateToolDependencies; override;
        function BuildInterfaceIdentifierCache ( ExceptionOnNotUnit : boolean ) : boolean
        function FindDeclaration ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        function FindMainDeclaration ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        function FindDeclarationOfIdentifier ( const CursorPos : TCodeXYPosition ; Identifier : PChar ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        function FindDeclaration ( const CursorPos : TCodeXYPosition ; SearchSmartFlags : TFindSmartFlags ; out NewTool : TFindDeclarationTool ; out NewNode : TCodeTreeNode ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        function FindDeclaration ( const CursorPos : TCodeXYPosition ; SearchSmartFlags : TFindSmartFlags ; out NewTool : TFindDeclarationTool ; out NewNode : TCodeTreeNode ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ) : boolean
        function FindDeclaration ( const CursorPos : TCodeXYPosition ; SearchSmartFlags : TFindSmartFlags ; out NewExprType : TExpressionType ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        function FindDeclaration ( const CursorPos : TCodeXYPosition ; SearchSmartFlags : TFindSmartFlags ; out NewExprType : TExpressionType ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ) : boolean
        function FindDeclarationInInterface ( const Identifier : string ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ) : boolean
        function FindDeclarationWithMainUsesSection ( const Identifier : string ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        function FindMainDeclarationNode ( DeclNode : TCodeTreeNode ; SkipPropertyWithoutType : boolean ) : TFindContext

        function FindClassMember ( aClassNode : TCodeTreeNode ; const Identifier : String ; SearchInAncestors : boolean ) : TFindContext
        function FindDeclarationOfPropertyPath ( const PropertyPath : string ; out NewContext : TFindContext ; IgnoreTypeLess : boolean = false ) : boolean
        function FindDeclarationOfPropertyPath ( const PropertyPath : string ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; IgnoreTypeLess : boolean = false ) : boolean
        function FindDeclarationPathAt ( StartNode : TCodeTreeNode ; aPath : string ; Flags : TFindSmartFlags ) : TFindContext
        function GetNodeGenericParamCount ( Node : TCodeTreeNode ) : integer
        function FindPropertyWithType ( aPropertyNode : TCodeTreeNode ; out aPropertyCtx : TFindContext ) : boolean

        function FindDeclarationNodeInInterface ( const Identifier : string ; BuildTheTree : Boolean ) : TCodeTreeNode
        // search for type, const, var, proc, prop
        function FindDeclarationNodeInImplementation ( Identifier : string ; BuildTheTree : Boolean ) : TCodeTreeNode
        // search for type, const, var, proc, prop
        function FindSubDeclaration ( Identifier : string ; ParentNode : TCodeTreeNode ) : TCodeTreeNode
        // search for type, const, var, proc, prop

        function FindEnumerationTypeOfSetType ( SetTypeNode : TCodeTreeNode ; out Context : TFindContext ) : boolean

        // uses and units
        function FindNameInUsesSection ( UsesNode : TCodeTreeNode ; const AUnitName : string ) : TCodeTreeNode
        function FindUnitInUsesSection ( UsesNode : TCodeTreeNode ; const AnUnitName : string ; out NamePos , InPos : TAtomPosition ) : boolean
        function FindUnitInAllUsesSections ( const AnUnitName : string ; out NamePos , InPos : TAtomPosition ) : boolean
        function FindUnitFileInUsesSection ( UsesNode : TCodeTreeNode ; const AFilename : string ) : TCodeTreeNode
        function FindUnitFileInAllUsesSections ( const AFilename : string ; CheckMain : boolean = true ; CheckImplementation : boolean = true ) : TCodeTreeNode
        function GetUnitNameForUsesSection ( TargetTool : TFindDeclarationTool ) : string
        function IsHiddenUsedUnit ( TheUnitName : PChar ) : boolean

        function FindCodeToolForUsedUnit ( const AnUnitName , AnUnitInFilename : string ; ExceptionOnNotFound : boolean ) : TFindDeclarationTool
        function FindUnitSource ( const AnUnitName , AnUnitInFilename : string ; ExceptionOnNotFound : boolean ; ErrorPos : integer = 0 ) : TCodeBuffer
        function FindUnitCaseInsensitive ( var AnUnitName , AnUnitInFilename : string ) : string
        procedure GatherUnitAndSrcPath ( var UnitPath , CompleteSrcPath : string )
        function GatherUnitFiles ( const SearchPath , Extensions , NameSpacePath : string ; KeepDoubles , CaseInsensitive : boolean ; var TreeOfUnitFiles , TreeOfNamespaces : TAVLTree ) : boolean

        function SearchUnitInUnitSet ( const TheUnitName : string ) : string
        function GetNameSpaces : string

        function IsIncludeDirectiveAtPos ( CleanPos , CleanCodePosInFront : integer ; out IncludeCode : TCodeBuffer ) : boolean
        function FindFileAtCursor ( const CursorPos : TCodeXYPosition ; out Found : TFindFileAtCursorFlag ; out FoundFilename : string ; SearchFor : TFindFileAtCursorFlags = DefaultFindFileAtCursorAllowed ; StartPos : PCodeXYPosition = nil ) : boolean

        function FindSmartHint ( const CursorPos : TCodeXYPosition ; Flags : TFindSmartFlags = DefaultFindSmartHintFlags ) : string
        function GetSmartHint ( Node : TCodeTreeNode ; XYPos : TCodeXYPosition ; WithPosition : boolean ; WithDefinition : boolean = True ) : string

        function BaseTypeOfNodeHasSubIdents ( ANode : TCodeTreeNode ) : boolean
        function FindBaseTypeOfNode ( Params : TFindDeclarationParams ; Node : TCodeTreeNode ; AliasType : PFindContext = nil ; NodeStack : PCodeTreeNodeStack = nil ) : TFindContext
        function ConvertNodeToExpressionType ( Node : TCodeTreeNode ; Params : TFindDeclarationParams ; AliasType : PFindContext = nil ) : TExpressionType
        function FindExpressionResultType ( Params : TFindDeclarationParams ; StartPos , EndPos : integer ; AliasType : PFindContext = nil ) : TExpressionType

        function FindDeclarationAndOverload ( const CursorPos : TCodeXYPosition ; out ListOfPCodeXYPosition : TFPList ; Flags : TFindDeclarationListFlags ) : boolean
        function FindDeclarationAndOverloadNodes ( const CursorPos : TCodeXYPosition ; out ListOfPFindContext : TFPList ; Flags : TFindDeclarationListFlags ) : boolean
        function FindIdentifierContextsAtStatement ( CleanPos : integer ; out IsSubIdentifier : boolean ; out ListOfPFindContext : TFPList ; WithPriorSelf : boolean = false ) : boolean
        //WithPriorSelf = false (default) -> self is resolved first for class/record then for with
        //WithPriorSelf = true -> self is resolved first for with clause then for class/record

        // ancestors
        function FindClassAndAncestors ( ClassNode : TCodeTreeNode ; var ListOfPFindContext : TFPList ; ExceptionOnNotFound : boolean ) : boolean
        // without interfaces, recursive
        function FindContextClassAndAncestorsAndExtendedClassOfHelper ( const CursorPos : TCodeXYPosition ; var ListOfPFindContext : TFPList ; DefaultNode : TCodeTreeNode = nil ) : boolean
        // without interfaces
        function FindAncestorOfClass ( ClassNode : TCodeTreeNode ; Params : TFindDeclarationParams ; FindClassContext : boolean ) : boolean
        // returns false for TObject, IInterface, IUnknown
        function FindDefaultAncestorOfClass ( ClassNode : TCodeTreeNode ; Params : TFindDeclarationParams ; FindClassContext : boolean ) : boolean
        // returns false for TObject, IInterface, IUnknown
        function FindAncestorOfClassInheritance ( IdentifierNode : TCodeTreeNode ; ResultParams : TFindDeclarationParams ; FindClassContext : boolean ) : boolean
        function FindAncestorsOfClass ( ClassNode : TCodeTreeNode ; var ListOfPFindContext : TFPList ; Params : TFindDeclarationParams ; FindClassContext : boolean ; ExceptionOnNotFound : boolean = true ) : boolean
        // with interfaces, not recursive

        function FindExtendedExprOfHelper ( HelperNode : TCodeTreeNode ) : TExpressionType

        function FindReferences ( const CursorPos : TCodeXYPosition ; SkipComments : boolean ; out ListOfPCodeXYPosition : TFPList ; Flags : TFindRefsFlags = [ ] ) : boolean
        function FindSourceNameReferences ( const TargetFilename : string ; SkipComments : boolean ; out LocalSrcName : string ; out InFilenameCleanPos : integer ; out TreeOfPCodeXYPosition : TAVLTree ; SyntaxExceptions : boolean = false ) : boolean
        function FindUnitReferences ( UnitCode : TCodeBuffer ; SkipComments : boolean ; out ListOfPCodeXYPosition : TFPList ) : boolean
        // searches unitname of UnitCode
        procedure FindUsedUnitReferences ( const CursorPos : TCodeXYPosition ; SkipComments : boolean ; out UsedUnitFilename : string ; out ListOfPCodeXYPosition : TFPList )
        // searches all references of unit in uses clause
        procedure FindUsedUnitReferences ( TargetTool : TFindDeclarationTool ; SkipComments : boolean ; out ListOfPCodeXYPosition : TFPList ; RefsStart : integer )
        // searches all references of TargetTool
        function CleanPosIsDeclarationIdentifier ( CleanPos : integer ; Node : TCodeTreeNode ) : boolean
        procedure FindHelpersInContext ( Params : TFindDeclarationParams )
        procedure FindHelpersInUsesSection ( UsesNode : TCodeTreeNode ; Params : TFindDeclarationParams )
        procedure FindHelpersInInterface ( AskingTool : TFindDeclarationTool ; Params : TFindDeclarationParams )
        function FindIdentifierInContext ( Params : TFindDeclarationParams ; var IdentFoundResult : TIdentifierFoundResult ; DefaultResultNode : TCodeTreeNode = nil ) : boolean
        function FindIdentifierInContext ( Params : TFindDeclarationParams ; DefaultResultNode : TCodeTreeNode = nil ) : boolean
        function FindIdentifierInBasicTypeHelpers ( ExprType : TExpressionTypeDesc ; Params : TFindDeclarationParams ) : Boolean
        function FindNthParameterNode ( Node : TCodeTreeNode ; ParameterIndex : integer ) : TCodeTreeNode
        function GetFirstParameterNode ( Node : TCodeTreeNode ) : TCodeTreeNode
        function FindOverridenMethodDecl ( ProcNode : TCodeTreeNode ) : TFindContext
        function IsParamNodeListCompatibleToExprList ( TargetExprParamList : TExprTypeList ; FirstSourceParameterNode : TCodeTreeNode ; Params : TFindDeclarationParams ; CompatibilityList : TTypeCompatibilityList = nil ) : TTypeCompatibility
        function CreateParamExprListFromProcNode ( ProcNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : TExprTypeList

        function JumpToNode ( ANode : TCodeTreeNode ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; IsCodeBlock : boolean ) : boolean
        function JumpToNode ( ANode : TCodeTreeNode ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ; IsCodeBlock : boolean ) : boolean
        function JumpToCleanPos ( NewCleanPos , NewTopLineCleanPos , NewBottomLineCleanPos : integer ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; IsCodeBlock : boolean ) : boolean
        function JumpToCleanPos ( NewCleanPos , NewTopLineCleanPos , NewBottomLineCleanPos : integer ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ; IsCodeBlock : boolean ) : boolean
        function NodeIsForwardDeclaration ( Node : TCodeTreeNode ) : boolean

        function GetExpandedOperand ( const CursorPos : TCodeXYPosition ; out Operand : string ; ResolveProperty : Boolean ) : Boolean

        property InterfaceIdentifierCache : TInterfaceIdentifierCache read FInterfaceIdentifierCache
        property OnGetUnitSourceSearchPath : TOnGetSearchPath read FOnGetUnitSourceSearchPath write FOnGetUnitSourceSearchPath
        property OnFindUsedUnit : TOnFindUsedUnit read FOnFindUsedUnit write FOnFindUsedUnit
        property OnGetCodeToolForBuffer : TOnGetCodeToolForBuffer read FOnGetCodeToolForBuffer write FOnGetCodeToolForBuffer
        property OnGetDirectoryCache : TOnGetDirectoryCache read FOnGetDirectoryCache write FOnGetDirectoryCache
        property OnGetSrcPathForCompiledUnit : TOnGetSrcPathForCompiledUnit read FOnGetSrcPathForCompiledUnit write fOnGetSrcPathForCompiledUnit
        property OnGetMethodName : TOnGetMethodname read FOnGetMethodName write FOnGetMethodName
        property OnGetClassUnitName : TOnGetClassUnitName read FOnGetClassUnitName write FOnGetClassUnitName
        property AdjustTopLineDueToComment : boolean read FAdjustTopLineDueToComment write FAdjustTopLineDueToComment
        property DirectoryCache : TCTDirectoryCache read FDirectoryCache write FDirectoryCache

        property OnRescanFPCDirectoryCache : TNotifyEvent read FOnRescanFPCDirectoryCache write FOnRescanFPCDirectoryCache
        property TruePredefinedResult : boolean read FTruePredefinedResult write FTruePredefinedResult
        property TrueSelf : boolean read FTrueSelf write FTrueSelf

function ExprTypeToString ( const ExprType : TExpressionType ) : string
function CreateExpressionType ( const Desc , SubDesc : TExpressionTypeDesc ; const Context : TFindContext ) : TExpressionType

function FindContextToString ( const FindContext : TFindContext ; RelativeFilename : boolean = true ) : string; overload;
function FindContextToString ( const FindContext : PFindContext ; RelativeFilename : boolean = true ) : string; overload;
function CreateFindContext ( NewTool : TFindDeclarationTool ; NewNode : TCodeTreeNode ) : TFindContext
function CreateFindContext ( Params : TFindDeclarationParams ) : TFindContext
function CreateFindContext ( BaseTypeCache : TBaseTypeCache ) : TFindContext
function FindContextAreEqual ( const Context1 , Context2 : TFindContext ) : boolean
function CompareFindContexts ( const Context1 , Context2 : PFindContext ) : integer
procedure AddFindContext ( var ListOfPFindContext : TFPList ; const NewContext : TFindContext )
function IndexOfFindContext ( var ListOfPFindContext : TFPList ; const AContext : PFindContext ) : integer
procedure FreeListOfPFindContext ( var ListOfPFindContext : TFPList )

function ListOfPFindContextToStr ( const ListOfPFindContext : TFPList ) : string
function dbgsFC ( const Context : TFindContext ) : string

function PredefinedIdentToExprTypeDesc ( Identifier : PChar ; Compiler : TPascalCompiler ) : TExpressionTypeDesc
function dbgs ( const Flags : TFindDeclarationFlags ) : string; overload;
function dbgs ( const Flags : TFoundDeclarationFlags ) : string; overload;
function dbgs ( const vat : TVariableAtomType ) : string; overload;
function dbgs ( const Kind : TFDHelpersListKind ) : string; overload;
function dbgs ( const Node : TCodeTreeNode ; Tool : TCustomCodeTool ) : string; overload;
function dbgs ( GenVal : TGenericParams ) : string; overload;
function BooleanTypesOrderList : TTypeAliasOrderList
function IntegerTypesOrderList : TTypeAliasOrderList
function RealTypesOrderList : TTypeAliasOrderList
function StringTypesOrderList : TTypeAliasOrderList

implementation

var
    FBooleanTypesOrderList : TTypeAliasOrderList
    FIntegerTypesOrderList : TTypeAliasOrderList
    FRealTypesOrderList : TTypeAliasOrderList
    FStringTypesOrderList : TTypeAliasOrderList

type

    { TFindUsedUnitReferences }

    TFindUsedUnitReferences = class:
        public
        TargetTool : TFindDeclarationTool
        TargetUnitName : string
        ListOfPCodeXYPosition : TFPList
        Params : TFindDeclarationParams
        constructor Create ( Tool : TFindDeclarationTool ; AContextNode : TCodeTreeNode )
        destructor Destroy; override;

function dbgs ( const Flags : TFindDeclarationFlags ) : string:
    var
        Flag : TFindDeclarationFlag
        s : string
    Result := ''
    for Flag := Low ( TFindDeclarationFlag ) to High ( TFindDeclarationFlag ) do:
        if Flag in Flags then:
            if Result <> '' then:
                Result := Result + ', '
            WriteStr ( s , Flag )
            Result := Result + s

function dbgs ( const Flags : TFoundDeclarationFlags ) : string:
    var
        Flag : TFoundDeclarationFlag
        s : string
    Result := ''
    for Flag := Low ( TFoundDeclarationFlag ) to High ( TFoundDeclarationFlag ) do:
        if Flag in Flags then:
            if Result <> '' then:
                Result := Result + ', '
            WriteStr ( s , Flag )
            Result := Result + s

function dbgs ( const vat : TVariableAtomType ) : string:
    Result := VariableAtomTypeNames [ vat ]

function dbgs ( const Kind : TFDHelpersListKind ) : string:
    WriteStr ( Result , Kind )

function dbgs ( const Node : TCodeTreeNode ; Tool : TCustomCodeTool ) : string:
    var
        c : TCodeXYPosition
    if Node = nil then:
        exit ( 'N(nil)' )
    if ( Tool <> nil ) then:
        Tool . CleanPosToCaret ( node . StartPos , c )
        Result := Format ( 'N(%d..%d | %d,%d)' , [ Node . StartPos , Node . EndPos , c . X , c . y ] )
        Result := Result + '"' + TextToSingleLine ( copy ( Tool . Src , Node . StartPos , Node . EndPos - Node . StartPos + 1 ) ) + '"'
    else:
        Result := Format ( 'N(%d..%d)' , [ Node . StartPos , Node . EndPos ] )

function dbgs ( GenVal : TGenericParams ) : string:
    var
        s : String
    Result := ''
    s := '|| '
    repeat:
        with GenVal do:
            result := Result + format ( '%s %s --FOR GEN--: %s' , [ s , dbgs ( SpecializeParamsNode , ParamValuesTool ) , dbgs ( GenericNode , GenericTool ) ] )
        if Length ( GenVal . OuterGenParam ) < 1 then:
            break
        Result := Result + LineEnding
        GenVal := GenVal . OuterGenParam [ 0 ]
        //if s = '|| ' then s := StringOfChar(' ', DebugLogger.CurrentIndentLevel) +StringOfChar(' ', DebugLogger.CurrentIndentLevel) +s;
        s := s + ' '
    until false

function BooleanTypesOrderList : TTypeAliasOrderList:
    if FBooleanTypesOrderList = nil then:
        FBooleanTypesOrderList := TTypeAliasOrderList . Create ( [ 'LongBool' , 'WordBool' , 'Boolean' , 'ByteBool' ] )

    Result := FBooleanTypesOrderList

function IntegerTypesOrderList : TTypeAliasOrderList:
    if FIntegerTypesOrderList = nil then:
        FIntegerTypesOrderList := TTypeAliasOrderList . Create ( [ 'Int64' , 'QWord' , 'NativeInt' , 'IntPtr' , 'SizeInt' , 'NativeUInt' , 'UIntPtr' , 'Int32' , 'Integer' , 'LongInt' , 'UInt32' , 'Cardinal' , 'LongWord' , 'Int16' , 'SmallInt' , 'UInt16' , 'Word' , 'Int8' , 'ShortInt' , 'UInt8' , 'Byte' ] )

    Result := FIntegerTypesOrderList

function RealTypesOrderList : TTypeAliasOrderList:
    if FRealTypesOrderList = nil then:
        FRealTypesOrderList := TTypeAliasOrderList . Create ( [ 'Extended' , 'Real' , 'Double' , 'Single' ] )

    Result := FRealTypesOrderList

function StringTypesOrderList : TTypeAliasOrderList:
    if FStringTypesOrderList = nil then:
        FStringTypesOrderList := TTypeAliasOrderList . Create ( [ 'string' , 'AnsiString' , 'WideString' , 'ShortString' , 'Char' , 'AnsiChar' , 'WideChar' ] )

    Result := FStringTypesOrderList

function ListOfPFindContextToStr ( const ListOfPFindContext : TFPList ) : string:
    var
        Context : TFindContext
        i : Integer
    if ListOfPFindContext = nil then:
        Result := 'nil'
    else:
        Result := ''
        for i := 0 to ListOfPFindContext . Count - 1 do:
            Context := PFindContext ( ListOfPFindContext [ i ] ) ^
            Result := Result + ' ' + DbgsFC ( Context ) + LineEnding

function dbgsFC ( const Context : TFindContext ) : string:
    var
        CursorPos : TCodeXYPosition
    if Context . Tool = nil then:
        Result := 'nil'
    else:
        Result := Context . Tool . MainFilename
        if Context . Node = nil then:
            Result := Result + '()'
        else:
            Context . Tool . CleanPosToCaret ( Context . Node . StartPos , CursorPos )
            Result := Result + '(y=' + dbgs ( CursorPos . Y ) + ',x=' + dbgs ( CursorPos . X ) + ')'

function PredefinedIdentToExprTypeDesc ( Identifier : PChar ; Compiler : TPascalCompiler ) : TExpressionTypeDesc:
    // predefined identifiers
    if CompareIdentifiers ( Identifier , 'NIL' ) = 0 then:
        Result := xtNil
    else if CompareIdentifiers ( Identifier , 'POINTER' ) = 0 then:
        Result := xtPointer
    else if ( CompareIdentifiers ( Identifier , 'TRUE' ) = 0 ) or ( CompareIdentifiers ( Identifier , 'FALSE' ) = 0 ) then:
        Result := xtConstBoolean
    else if CompareIdentifiers ( Identifier , 'STRING' ) = 0 then:
        Result := xtString
    else if CompareIdentifiers ( Identifier , 'SHORTSTRING' ) = 0 then:
        Result := xtShortString
    else if CompareIdentifiers ( Identifier , 'ANSISTRING' ) = 0 then:
        Result := xtAnsiString
    else if CompareIdentifiers ( Identifier , 'WIDESTRING' ) = 0 then:
        Result := xtWideString
    else if CompareIdentifiers ( Identifier , 'UNICODESTRING' ) = 0 then:
        Result := xtUnicodeString
    else if CompareIdentifiers ( Identifier , 'INT64' ) = 0 then:
        Result := xtInt64
    else if CompareIdentifiers ( Identifier , 'CARDINAL' ) = 0 then:
        Result := xtCardinal
    else if CompareIdentifiers ( Identifier , 'QWORD' ) = 0 then:
        Result := xtQWord
    else if CompareIdentifiers ( Identifier , 'BOOLEAN' ) = 0 then:
        Result := xtBoolean
    else if CompareIdentifiers ( Identifier , 'BYTEBOOL' ) = 0 then:
        Result := xtByteBool
    else if CompareIdentifiers ( Identifier , 'WORDBOOL' ) = 0 then:
        Result := xtWordBool
    else if CompareIdentifiers ( Identifier , 'LONGBOOL' ) = 0 then:
        Result := xtLongBool
    else if CompareIdentifiers ( Identifier , 'QWORDBOOL' ) = 0 then:
        Result := xtQWordBool
    else if CompareIdentifiers ( Identifier , 'BOOLEAN8' ) = 0 then:
        Result := xtBoolean8
    else if CompareIdentifiers ( Identifier , 'BOOLEAN16' ) = 0 then:
        Result := xtBoolean16
    else if CompareIdentifiers ( Identifier , 'BOOLEAN32' ) = 0 then:
        Result := xtBoolean32
    else if CompareIdentifiers ( Identifier , 'BOOLEAN64' ) = 0 then:
        Result := xtBoolean64
    else if ( CompareIdentifiers ( Identifier , 'CHAR' ) = 0 ) then:
        Result := xtChar
    else if ( CompareIdentifiers ( Identifier , 'ANSICHAR' ) = 0 ) then:
        Result := xtAnsiChar
    else if CompareIdentifiers ( Identifier , 'WIDECHAR' ) = 0 then:
        Result := xtWideChar
    else if CompareIdentifiers ( Identifier , 'REAL' ) = 0 then:
        Result := xtReal
    else if CompareIdentifiers ( Identifier , 'SINGLE' ) = 0 then:
        Result := xtSingle
    else if CompareIdentifiers ( Identifier , 'DOUBLE' ) = 0 then:
        Result := xtDouble
    else if CompareIdentifiers ( Identifier , 'EXTENDED' ) = 0 then:
        Result := xtExtended
    else if CompareIdentifiers ( Identifier , 'CEXTENDED' ) = 0 then:
        Result := xtCExtended
    else if CompareIdentifiers ( Identifier , 'COMP' ) = 0 then:
        Result := xtComp
    else if CompareIdentifiers ( Identifier , 'FILE' ) = 0 then:
        Result := xtFile
    else if CompareIdentifiers ( Identifier , 'TEXT' ) = 0 then:
        Result := xtText
    else if CompareIdentifiers ( Identifier , 'SIZEOF' ) = 0 then:
        Result := xtConstOrdInteger
    else if CompareIdentifiers ( Identifier , 'NAMEOF' ) = 0 then:
        Result := xtConstString
    else if CompareIdentifiers ( Identifier , 'ORD' ) = 0 then:
        Result := xtConstOrdInteger
    else if CompareIdentifiers ( Identifier , 'ASSIGNED' ) = 0 then:
        Result := xtConstBoolean
    else if CompareIdentifiers ( Identifier , 'ISCONSTVALUE' ) = 0 then:
        Result := xtConstBoolean
    else if CompareIdentifiers ( Identifier , 'VARIANT' ) = 0 then:
        Result := xtVariant
    else if CompareIdentifiers ( Identifier , 'OLEVARIANT' ) = 0 then:
        Result := xtOleVariant
    else if CompareIdentifiers ( Identifier , 'CURRENCY' ) = 0 then:
        Result := xtCurrency
    else if CompareIdentifiers ( Identifier , 'LONGINT' ) = 0 then:
        Result := xtLongInt
    else if CompareIdentifiers ( Identifier , 'LONGWORD' ) = 0 then:
        Result := xtLongWord
    else if CompareIdentifiers ( Identifier , 'WORD' ) = 0 then:
        Result := xtWord
    else if CompareIdentifiers ( Identifier , 'LONGWORD' ) = 0 then:
        Result := xtCardinal
    else if CompareIdentifiers ( Identifier , 'SMALLINT' ) = 0 then:
        Result := xtSmallInt
    else if CompareIdentifiers ( Identifier , 'SHORTINT' ) = 0 then:
        Result := xtShortInt
    else if CompareIdentifiers ( Identifier , 'BYTE' ) = 0 then:
        Result := xtByte
    else if CompareIdentifiers ( Identifier , 'PCHAR' ) = 0 then:
        Result := xtPChar
    else if IsWordBuiltInFunc . DoItCaseInsensitive ( Identifier ) then:
        Result := xtCompilerFunc
    else:
        // compiler specific
        if ( Compiler = pcPas2js ) then:
            if CompareIdentifiers ( Identifier , 'JSVALUE' ) = 0 then:
                exit ( xtJSValue )
            if CompareIdentifiers ( Identifier , 'NATIVEINT' ) = 0 then:
                exit ( xtNativeInt )
            if CompareIdentifiers ( Identifier , 'NATIVEUINT' ) = 0 then:
                exit ( xtNativeUInt )
        if ( Compiler = pcDelphi ) then:
            if CompareIdentifiers ( Identifier , 'NATIVEINT' ) = 0 then:
                exit ( xtNativeInt )
            if CompareIdentifiers ( Identifier , 'NATIVEUINT' ) = 0 then:
                exit ( xtNativeUInt )
        Result := xtNone

function CompareTypeAliasItems ( Item1 , Item2 : Pointer ) : Integer:
    var
        xItem1 : TTypeAliasItem absolute Item1
        xItem2 : TTypeAliasItem absolute Item2
    Result := CompareIdentifiers ( PChar ( xItem1 . AliasName ) , PChar ( xItem2 . AliasName ) )

function CompareTypeAliasItemString ( AliasName , Item : Pointer ) : Integer:
    var
        xAliasName : PChar absolute AliasName
        xItem : TTypeAliasItem absolute Item
    Result := CompareIdentifiers ( xAliasName , PChar ( xItem . AliasName ) )

function ExprTypeToString ( const ExprType : TExpressionType ) : string:
    Result := 'Desc=' + ExpressionTypeDescNames [ ExprType . Desc ] + ' SubDesc=' + ExpressionTypeDescNames [ ExprType . SubDesc ] + ' ' + FindContextToString ( ExprType . Context )

function CreateExpressionType ( const Desc , SubDesc : TExpressionTypeDesc ; const Context : TFindContext ) : TExpressionType:
    Result . Desc := Desc
    Result . SubDesc := SubDesc
    Result . Context := Context

{ TFindContext }

function FindContextToString ( const FindContext : TFindContext ; RelativeFilename : boolean ) : string:
    Result := ''
    if RelativeFilename then:
    if FindContext . Node <> nil then:
        Result := FindContext . Tool . GetNodeNamePath ( FindContext . Node , true , true )
    else:
        Result := 'nil'

function FindContextToString ( const FindContext : PFindContext ; RelativeFilename : boolean ) : string:
    if FindContext = nil then:
        Result := '-'
    else:
        Result := FindContextToString ( FindContext ^ , RelativeFilename )

function CreateFindContext ( NewTool : TFindDeclarationTool ; NewNode : TCodeTreeNode ) : TFindContext:
    Result . Node := NewNode
    Result . Tool := NewTool

function CreateFindContext ( Params : TFindDeclarationParams ) : TFindContext:
    Result . Node := Params . NewNode
    Result . Tool := TFindDeclarationTool ( Params . NewCodeTool )

function CreateFindContext ( BaseTypeCache : TBaseTypeCache ) : TFindContext:
    Result . Node := BaseTypeCache . BaseNode
    Result . Tool := TFindDeclarationTool ( BaseTypeCache . BaseTool )

function FindContextAreEqual ( const Context1 , Context2 : TFindContext ) : boolean:
    Result := ( Context1 . Tool = Context2 . Tool ) and ( Context1 . Node = Context2 . Node )

function CompareFindContexts ( const Context1 , Context2 : PFindContext ) : integer:
    if Pointer ( Context1 ^ . Tool ) > Pointer ( Context2 ^ . Tool ) then:
        Result := 1
    else if Pointer ( Context1 ^ . Tool ) < Pointer ( Context2 ^ . Tool ) then:
        Result := - 1
    else if Pointer ( Context1 ^ . Node ) > Pointer ( Context2 ^ . Node ) then:
        Result := 1
    else if Pointer ( Context1 ^ . Node ) < Pointer ( Context2 ^ . Node ) then:
        Result := - 1
    else:
        Result := 0

procedure AddFindContext ( var ListOfPFindContext : TFPList ; const NewContext : TFindContext ):
    var
        AddContext : PFindContext
    if ListOfPFindContext = nil then:
        ListOfPFindContext := TFPList . Create
    New ( AddContext )
    AddContext ^ := NewContext
    ListOfPFindContext . Add ( AddContext )

function IndexOfFindContext ( var ListOfPFindContext : TFPList ; const AContext : PFindContext ) : integer:
    if ListOfPFindContext = nil then:
        Result := - 1
    else:
        Result := ListOfPFindContext . Count - 1
        while ( Result >= 0 ) and ( CompareFindContexts ( AContext , PFindContext ( ListOfPFindContext [ Result ] ) ) <> 0 ) do:
            dec ( Result )

procedure FreeListOfPFindContext ( var ListOfPFindContext : TFPList ):
    var
        CurContext : PFindContext
        i : Integer
    if ListOfPFindContext = nil then:
        exit
    for i := 0 to ListOfPFindContext . Count - 1 do:
        CurContext := PFindContext ( ListOfPFindContext [ i ] )
        Dispose ( CurContext )
    ListOfPFindContext . Free
    ListOfPFindContext := nil

{ TFindIdentifierInUsesSection_FindMissingFPCUnit }

constructor TFindIdentifierInUsesSection_FindMissingFPCUnit . Create:
    inherited
    FResults := TStringList . Create
    FResults . CaseSensitive := True
    // Why CaseSensitive?
    FResults . UseLocale := False
    FResults . Duplicates := dupIgnore
    FResults . Sorted := True

destructor TFindIdentifierInUsesSection_FindMissingFPCUnit . Destroy:
    FResults . Free

    inherited Destroy

function TFindIdentifierInUsesSection_FindMissingFPCUnit . Find ( const AUnitName : string ; const ADirectoryCache : TCTDirectoryCache ) : Boolean:
    var
        IRes : Integer
    IRes := FResults . IndexOf ( AUnitName )
    if IRes >= 0 then:
        Exit ( Boolean ( PtrInt ( FResults . Objects [ IRes ] ) ) )
    FUnitName := AUnitName
    ADirectoryCache . IterateFPCUnitsInSet ( @ Iterate )
    Result := FFound
    FResults . AddObject ( AUnitName , TObject ( PtrInt ( Result ) ) )

function TFindIdentifierInUsesSection_FindMissingFPCUnit . IsInResults ( const AUnitName : string ) : Boolean:
    Result := FResults . IndexOf ( AUnitName ) >= 0

procedure TFindIdentifierInUsesSection_FindMissingFPCUnit . Iterate ( const AFilename : string ):
    FFound := FFound or SameFileName ( FUnitName , ExtractFileNameOnly ( AFilename ) )

{ TTypeAliasOrderList }

constructor TTypeAliasOrderList . Create ( const AliasNames : array of string ):
    inherited Create

    FTree := TAVLTree . Create ( @ CompareTypeAliasItems )
    Add ( AliasNames )

procedure TTypeAliasOrderList . Add ( const AliasNames : array of string ):
    var
        AliasName : string
    for AliasName in AliasNames do:
        Add ( AliasName )

procedure TTypeAliasOrderList . Add ( const AliasName : string ):
    var
        NewItem : TTypeAliasItem
    if IndexOf ( AliasName ) > - 1 then:
        Exit

    NewItem := TTypeAliasItem . Create
    NewItem . AliasName := AliasName
    NewItem . Position := FTree . Count
    FTree . Add ( NewItem )

function TTypeAliasOrderList . Compare ( const AliasName1 , AliasName2 : string ) : Integer:
    var
        xAliasIndex1 , xAliasIndex2 : Integer
    xAliasIndex1 := IndexOf ( AliasName1 )
    xAliasIndex2 := IndexOf ( AliasName2 )
    if ( xAliasIndex1 = - 1 ) and ( xAliasIndex2 = - 1 ) then:
        Exit ( 0 )
    else if ( xAliasIndex2 = - 1 ) then:
        Exit ( - 1 )
    else if ( xAliasIndex1 = - 1 ) then:
        Exit ( 1 )
    else:
        Result := xAliasIndex1 - xAliasIndex2

function TTypeAliasOrderList . Compare ( const Operand1 , Operand2 : TOperand ; Tool : TFindDeclarationTool ; CleanPos : Integer ) : TOperand:
    var
        xCompRes : Integer
        aLeft , aRight , NewLeft , NewRight : String
    // first check if one of the operands is a constant -> if yes, automatically
    // return the other
    // (x := f + 1; should return always type of f)
    //debugln(['TTypeAliasOrderList.Compare Oper1=',ExprTypeToString(Operand1.Expr),' Oper2=',ExprTypeToString(Operand2.Expr)]);
    if ( Operand1 . Expr . Desc in xtAllConstTypes ) and not ( Operand2 . Expr . Desc in xtAllConstTypes ) then:
        Exit ( Operand2 )
    else if ( Operand2 . Expr . Desc in xtAllConstTypes ) and not ( Operand1 . Expr . Desc in xtAllConstTypes ) then:
        Exit ( Operand1 )

    aLeft := Tool . FindExprTypeAsString ( Operand1 . Expr , CleanPos , nil )
    aRight := Tool . FindExprTypeAsString ( Operand2 . Expr , CleanPos , nil )

    // then compare base types
    xCompRes := Compare ( aLeft , aRight )
    // if base types are same, compare aliases
    if xCompRes = 0 then:
        if Operand1 . AliasType . Node <> nil then:
            NewLeft := Tool . FindExprTypeAsString ( Operand1 . Expr , CleanPos , @ Operand1 . AliasType )
        else:
            NewLeft := aLeft
        if Operand2 . AliasType . Node <> nil then:
            NewRight := Tool . FindExprTypeAsString ( Operand2 . Expr , CleanPos , @ Operand2 . AliasType )
        else:
            NewRight := aRight
        if ( aLeft <> NewLeft ) or ( aRight <> NewRight ) then:
            xCompRes := Compare ( NewLeft , NewRight )
    if xCompRes > 0 then:
        Result := Operand2
    else:
        Result := Operand1

procedure TTypeAliasOrderList . Delete ( const Pos : Integer ):
    var
        xAVItem , xDelItem : TAVLTreeNode
        xItem : TTypeAliasItem
    xDelItem := nil
    for xAVItem in FTree do:
        xItem := TTypeAliasItem ( xAVItem . Data )
        if xItem . Position = Pos then:
            xDelItem := xAVItem
        else if xItem . Position > Pos then:
            Dec ( xItem . Position )

    if xDelItem <> nil then:
        FTree . FreeAndDelete ( xDelItem )

procedure TTypeAliasOrderList . Delete ( const AliasName : string ):
    var
        xIndex : Integer
    xIndex := IndexOf ( AliasName )
    if xIndex < 0 then:
        Exit
    Delete ( xIndex )

destructor TTypeAliasOrderList . Destroy:
    FTree . FreeAndClear
    FTree . Free

    inherited Destroy

function TTypeAliasOrderList . IndexOf ( const AliasName : string ) : Integer:
    var
        xAVNode : TAVLTreeNode
    xAVNode := FTree . FindKey ( PChar ( AliasName ) , @ CompareTypeAliasItemString )
    if xAVNode <> nil then:
        Result := TTypeAliasItem ( xAVNode . Data ) . Position
    else:
        Result := - 1

procedure TTypeAliasOrderList . Insert ( const AliasName : string ; const Pos : Integer ):
    var
        xAVItem : TAVLTreeNode
        xItem , NewItem : TTypeAliasItem
    for xAVItem in FTree do:
        xItem := TTypeAliasItem ( xAVItem . Data )
        if xItem . Position >= Pos then:
            Inc ( xItem . Position )

    NewItem := TTypeAliasItem . Create
    NewItem . AliasName := AliasName
    NewItem . Position := Pos
    FTree . Add ( NewItem )

procedure TTypeAliasOrderList . InsertAfter ( const AliasName , AfterAlias : string ):
    var
        xIndex : Integer
    if IndexOf ( AliasName ) = - 1 then:
        xIndex := IndexOf ( AfterAlias )
        if xIndex >= 0 then:
            Insert ( AliasName , xIndex + 1 )
        else:
            Add ( AliasName )

procedure TTypeAliasOrderList . InsertBefore ( const AliasName , BeforeAlias : string ):
    var
        xIndex : Integer
    if IndexOf ( AliasName ) = - 1 then:
        xIndex := IndexOf ( BeforeAlias )
        if xIndex >= 0 then:
            Insert ( AliasName , xIndex )
        else:
            Add ( AliasName )

{ TFDHelpersListItem }

function TFDHelpersListItem . CalcMemSize : PtrUInt:
    Result := InstanceSize

{ TFDHelpersList }

function CompareHelpersList ( Item1 , Item2 : Pointer ) : Integer:
    var
        I1 : TFDHelpersListItem absolute Item1
        I2 : TFDHelpersListItem absolute Item2
    Result := ord ( I1 . ForExprType . Desc ) - ord ( I2 . ForExprType . Desc )
    if Result <> 0 then:
        exit
    Result := ComparePointers ( I1 . ForExprType . Context . Node , I2 . ForExprType . Context . Node )

function CompareHelpersListExprType ( Item1 , Item2 : Pointer ) : Integer:
    var
        I1 : PExpressionType absolute Item1
        I2 : TFDHelpersListItem absolute Item2
    Result := ord ( I1 ^ . Desc ) - ord ( I2 . ForExprType . Desc )
    if Result <> 0 then:
        exit
    Result := ComparePointers ( I1 ^ . Context . Node , I2 . ForExprType . Context . Node )

procedure TFDHelpersList . AddFromList ( const Tool : TFindDeclarationTool ; const ExtList : TFDHelpersList ):
    function CopyNode ( ANode : TAVLTreeNode ) : TFDHelpersListItem:
        var
            FromNode : TFDHelpersListItem
        FromNode := TFDHelpersListItem ( ANode . Data )
        if ( Kind = fdhlkDelphiHelper ) and not ( cmsMultiHelpers in Tool . Scanner . CompilerModeSwitches ) then:
            if FTree . FindKey ( FromNode , @ CompareHelpersList ) <> nil then:
                Exit ( nil )
        //FPC & Delphi don't support duplicate class helpers!
        Result := TFDHelpersListItem . Create
        Result . HelperContext := FromNode . HelperContext
        Result . ForExprType := FromNode . ForExprType
        AddChronologically ( Result )
    var
        Node : TAVLTreeNode
    for Node in ExtList . FTree do:
        CopyNode ( Node )

function TFDHelpersList . CalcMemSize : PtrUInt:
    var
        Node : TAVLTreeNode
    Result := PtrUInt ( InstanceSize ) + PtrUInt ( FTree . InstanceSize )
    for Node in FTree do:
        Inc ( Result , TFDHelpersListItem ( Node . Data ) . CalcMemSize )

procedure TFDHelpersList . WriteDebugReport:
    var
        Node : TAVLTreeNode
        Item : TFDHelpersListItem
    debugln ( [ 'TFDHelpersList.WriteDebugReport ' , dbgs ( Kind ) , ' Count=' , FTree . Count ] )
    Node := FTree . FindLowest
    while Node <> nil do:
        Item := TFDHelpersListItem ( Node . Data )
        debugln ( [ ' ForExprType=[' , ExprTypeToString ( Item . ForExprType ) , ']' , ' Helper=[' , FindContextToString ( Item . HelperContext ) , ']' ] )
        Node := FTree . FindSuccessor ( Node )

procedure TFDHelpersList . AddChronologically ( Item : TFDHelpersListItem ):
    with Item . ForExprType . Context do:
        // Note: ObjCCategory allows multiple helpers for a class (here: ForExprType)
        // => there can be multiple items with the same key in the tree which
        //    must be chronologically sorted
        // -> append the new item rightmost by slightly increasing the key
        Node := TCodeTreeNode ( Pointer ( Node ) - SizeOf ( Pointer ) )
        FTree . Add ( Item )
        Node := TCodeTreeNode ( Pointer ( Node ) + SizeOf ( Pointer ) )

function TFDHelpersList . AddFromHelperNode ( HelperNode : TCodeTreeNode ; Tool : TFindDeclarationTool ; Replace : Boolean ) : TFDHelpersListItem:
    var
        OldKey : TAVLTreeNode
        ExprType : TExpressionType
    //debugln(['TFDHelpersList.AddFromHelperNode Start ',Tool.CleanPosToStr(HelperNode.StartPos,true),' ',Tool.ExtractCode(HelperNode.StartPos,HelperNode.StartPos+20,[])]);
    ExprType := Tool . FindExtendedExprOfHelper ( HelperNode )
    //debugln(['TFDHelpersList.AddFromHelperNode ExprType=',ExprTypeToString(ExprType)]);

    if ExprType . Desc in xtAllIdentTypes then:
        if ( Kind = fdhlkDelphiHelper ) and not ( cmsMultiHelpers in Tool . Scanner . CompilerModeSwitches ) then:
            // class/type/record helpers only allow one helper per class
            OldKey := FTree . FindKey ( @ ExprType , @ CompareHelpersListExprType )
            if OldKey <> nil then:
                Result := TFDHelpersListItem ( OldKey . Data )
                if Replace then:
                    // keep AVLNode, it may be in use by the iterator of SearchInHelpers
                    Result . HelperContext . Node := HelperNode
                    Result . HelperContext . Tool := Tool
                exit

        Result := TFDHelpersListItem . Create
        Result . ForExprType := ExprType
        Result . HelperContext . Node := HelperNode
        Result . HelperContext . Tool := Tool
        AddChronologically ( Result )
    else:
        Result := nil

procedure TFDHelpersList . Clear:
    FTree . FreeAndClear

function TFDHelpersList . Count : Integer:
    Result := FTree . Count

constructor TFDHelpersList . Create ( aKind : TFDHelpersListKind ):
    inherited Create
    FKind := aKind
    FTree := TAVLTree . Create ( @ CompareHelpersList )

procedure TFDHelpersList . DeleteHelperNode ( HelperNode : TCodeTreeNode ; Tool : TFindDeclarationTool ):
    var
        OldKey : TAVLTreeNode
        ExprType : TExpressionType
    ExprType := Tool . FindExtendedExprOfHelper ( HelperNode )

    if ExprType . Desc in xtAllIdentTypes then:
        OldKey := FTree . FindKey ( @ ExprType , @ CompareHelpersListExprType )
        if OldKey <> nil then:
            FTree . FreeAndDelete ( OldKey )

destructor TFDHelpersList . Destroy:
    Clear
    FTree . Free
    inherited Destroy

function TFDHelpersList . IterateFromClassNode ( ClassNode : TCodeTreeNode ; Tool : TFindDeclarationTool ; out HelperContext : TFindContext ; out Iterator : TAVLTreeNode ) : boolean:
    var
        ExprType : TExpressionType
    ExprType . Desc := xtContext
    ExprType . Context . Node := ClassNode
    ExprType . Context . Tool := Tool
    Iterator := FTree . FindRightMostKey ( @ ExprType , @ CompareHelpersListExprType )
    if Iterator = nil then:
        exit ( false )
    HelperContext := TFDHelpersListItem ( Iterator . Data ) . HelperContext
    Result := true

function TFDHelpersList . GetNext ( out HelperContext : TFindContext ; var Iterator : TAVLTreeNode ) : boolean:
    var
        NextNode : TAVLTreeNode
    NextNode := FTree . FindPrecessor ( Iterator )
    if ( NextNode = nil ) or ( CompareHelpersList ( NextNode . Data , Iterator . Data ) <> 0 ) then:
        exit ( false )
    // found an older compatible helper
    Iterator := NextNode
    HelperContext := TFDHelpersListItem ( Iterator . Data ) . HelperContext
    Result := true

function TFDHelpersList . FindFromExprType ( const ExprType : TExpressionType ) : TFindContext:
    var
        Node : TAVLTreeNode
    Node := FTree . FindRightMostKey ( @ ExprType , @ CompareHelpersListExprType )
    if Node <> nil then:
        Result := TFDHelpersListItem ( Node . Data ) . HelperContext
    else:
        Result := CleanFindContext

constructor TFindUsedUnitReferences . Create ( Tool : TFindDeclarationTool ; AContextNode : TCodeTreeNode ):
    inherited Create
    Params := TFindDeclarationParams . Create ( Tool , AContextNode )

destructor TFindUsedUnitReferences . Destroy:
    FreeAndNil ( Params )
    inherited Destroy

{ TFindDeclarationTool }

function TFindDeclarationTool . FindDeclaration ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    var
        NewTool : TFindDeclarationTool
        NewNode : TCodeTreeNode
    Result := FindDeclaration ( CursorPos , DefaultFindSmartFlags , NewTool , NewNode , NewPos , NewTopLine )

function TFindDeclarationTool . FindMainDeclaration ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    var
        NewTool : TFindDeclarationTool
        NewNode : TCodeTreeNode
    Result := FindDeclaration ( CursorPos , [ fsfFindMainDeclaration , fsfSearchSourceName , fsfSkipPropertyWithoutType ] , NewTool , NewNode , NewPos , NewTopLine )

function TFindDeclarationTool . FindDeclarationOfIdentifier ( const CursorPos : TCodeXYPosition ; Identifier : PChar ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    var
        CleanCursorPos : integer
        CursorNode : TCodeTreeNode
        Params : TFindDeclarationParams
    Result := false
    ActivateGlobalWriteLock
    Params := nil
    try:
        // build code tree
        {$IFDEF CTDEBUG}
        DebugLn ( 'TFindDeclarationTool.FindDeclarationOfIdentifier A CursorPos=X' , dbgs ( CursorPos . X ) , ',Y' , dbgs ( CursorPos . Y ) )
        {$ENDIF}
        BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanCursorPos , [ btSetIgnoreErrorPos ] )
        {$IFDEF CTDEBUG}
        DebugLn ( 'TFindDeclarationTool.FindDeclarationOfIdentifier B CleanCursorPos=' , dbgs ( CleanCursorPos ) )
        {$ENDIF}
        // find CodeTreeNode at cursor
        CursorNode := BuildSubTreeAndFindDeepestNodeAtPos ( CleanCursorPos , true )
        // search
        Params := TFindDeclarationParams . Create ( Self , CursorNode )
        Params . SetIdentifier ( Self , Identifier , nil )
        Params . Flags := [ fdfSearchInParentNodes , fdfExceptionOnNotFound , fdfExceptionOnPredefinedIdent , fdfTopLvlResolving , fdfSearchInAncestors , fdfSearchInHelpers , fdfIgnoreCurContextNode ]
        FindIdentifierInContext ( Params )
        // convert result to nice source position
        Params . PrettifyResult
        Params . ConvertResultCleanPosToCaretPos
        NewPos := Params . NewPos
        NewTopLine := Params . NewTopLine
        Result := true
    finally:
        Params . Free
        DeactivateGlobalWriteLock

function TFindDeclarationTool . FindDeclaration ( const CursorPos : TCodeXYPosition ; SearchSmartFlags : TFindSmartFlags ; out NewExprType : TExpressionType ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ) : boolean:
    var
        CleanCursorPos : integer
        CursorNode , ClassNode , iDefaultResultNode , iResultTypeNode : TCodeTreeNode
        DirectSearch , SkipChecks , SearchForward , PredefinedResult : boolean

    function CheckIfNodeIsForwardDefinedClass ( ANode : TCodeTreeNode ; ATool : TFindDeclarationTool ) : Boolean:
        var
            TypeNode : TCodeTreeNode
        Result := False
        if not ( ANode . Desc in [ ctnTypeDefinition , ctnGenericType ] ) then:
            exit
        TypeNode := ATool . FindTypeNodeOfDefinition ( ANode )
        if ( TypeNode <> nil ) and ( TypeNode . Desc in AllClasses ) and ( ( TypeNode . SubDesc and ctnsForwardDeclaration ) > 0 ) then:
            Result := True

    procedure CheckIfCursorOnAForwardDefinedClass:
        if SkipChecks then:
            exit
        if CheckIfNodeIsForwardDefinedClass ( CursorNode , Self ) then:
            DirectSearch := true
            SearchForward := true
            SkipChecks := true

    procedure CheckIfCursorInClassNode:
        if SkipChecks then:
            exit
        ClassNode := CursorNode
        while ( ClassNode <> nil ) and ( not ( ClassNode . Desc in AllClasses ) ) do:
            ClassNode := ClassNode . Parent
        if ClassNode = nil then:
            exit
        // cursor is in class/object/class interface definition
        if ( ClassNode . SubDesc and ctnsForwardDeclaration ) > 0 then:
            exit
        // parse class and build CodeTreeNodes for all properties/methods
        CursorNode := FindDeepestNodeAtPos ( ClassNode , CleanCursorPos , true )
        // Class ancestor may be qualifed: Foo.TBase
        if CursorNode . StartPos < CleanCursorPos then:
            exit
        if CursorNode . GetNodeOfType ( ctnClassInheritance ) = nil then:
            exit
        // May be a generic param
        if ( ClassNode . FirstChild <> nil ) and ( ClassNode . FirstChild . StartPos = CleanCursorPos ) then:
            CursorNode := ClassNode . Parent
        // identifier is an ancestor/interface identifier
        DirectSearch := true
        SkipChecks := true

    procedure CheckIfCursorInProcNode:
        var
            IsMethod : boolean
        if SkipChecks then:
            exit
        if CursorNode . Desc = ctnProcedureHead then:
            CursorNode := CursorNode . Parent
        if CursorNode . Desc <> ctnProcedure then:
            exit
        CursorNode := FindDeepestNodeAtPos ( CursorNode , CleanCursorPos , true )
        // check if cursor on proc name
        if ( CursorNode . Desc = ctnProcedureHead ) and ( CleanCursorPos >= CursorNode . StartPos ) then:
            MoveCursorToNodeStart ( CursorNode )
            ReadNextAtom
            IsMethod := false
            if AtomIsIdentifier then:
                ReadNextAtom
                if AtomIsChar ( '.' ) then:
                    ReadNextAtom
                    ReadNextAtom
                    IsMethod := true
            if ( CurPos . StartPos > CleanCursorPos ) and ( not IsMethod ) then:
                // cursor on proc name
                // -> ignore proc name and search overloaded identifier
                DirectSearch := true
                SkipChecks := true
        if CursorNode . Desc = ctnProcedureHead then:
            CursorNode := CursorNode . Parent

    procedure CheckIfCursorInPropertyNode:
        if SkipChecks then:
            exit
        if not ( CursorNode . Desc in [ ctnProperty , ctnGlobalProperty ] ) then:
            exit
        MoveCursorToNodeStart ( CursorNode )
        if ( CursorNode . Desc = ctnProperty ) then:
            ReadNextAtom
            // read 'property'
            if UpAtomIs ( 'CLASS' ) then:
                ReadNextAtom
        ReadNextAtom
        // read property name
        if CleanCursorPos < CurPos . EndPos then:
            DirectSearch := true
            SkipChecks := true

    function FindSourceName ( ACode : TCodeBuffer ) : boolean:
        var
            NamePos : TAtomPosition
        Result := false
        NewExprType := CleanExpressionType
        if Assigned ( FOnGetCodeToolForBuffer ) then:
            NewExprType . Context . Tool := FOnGetCodeToolForBuffer ( Self , ACode , false )
        if NewExprType . Context . Tool = nil then:
            exit
        NewExprType . Context . Tool . BuildTree ( lsrSourceName )
        if not NewExprType . Context . Tool . GetSourceNamePos ( NamePos ) then:
            exit
        NewExprType . Context . Node := NewExprType . Context . Tool . Tree . Root
        if not NewExprType . Context . Tool . JumpToCleanPos ( NamePos . StartPos , NamePos . StartPos , NamePos . StartPos , NewPos , NewTopLine , BlockTopLine , BlockBottomLine , false ) then:
            exit
        Result := true
        NewExprType . Desc := xtContext

    {$IFDEF VerboseFindDeclarationFail}
    procedure WriteFailReport:
        var
            CodePos : integer
            LinkIndex : Integer
            Link : TSourceLink
            i : Integer
            SrcCodes : TAVLTree
            SrcNode : TAVLTreeNode
        debugln ( [ 'TFindDeclarationTool.FindDeclaration failed' , ' CursorPos=X=' , CursorPos . X , ',Y=' , CursorPos . Y , ',File=' , CursorPos . Code . Filename , ',LineCount=' , CursorPos . Code . LineCount ] )
        if CursorPos . Y <= CursorPos . Code . LineCount then:
            debugln ( [ ' Line="' , dbgstr ( CursorPos . Code . GetLine ( CursorPos . Y - 1 ) , 1 , CursorPos . X - 1 ) , '|' , dbgstr ( CursorPos . Code . GetLine ( CursorPos . Y - 1 ) , CursorPos . X , 1000 ) , '"' ] )
        if CleanCursorPos > 0 then:
            debugln ( [ ' CleanCursorPos=' , CleanCursorPos , ' CleanCode="' , dbgstr ( Src , CleanCursorPos - 40 , 40 ) , '|' , dbgstr ( Src , CleanCursorPos , 30 ) , '"' ] )
        CursorPos . Code . LineColToPosition ( CursorPos . Y , CursorPos . X , CodePos )
        LinkIndex := Scanner . LinkIndexAtCursorPos ( CodePos , CursorPos . Code )
        dbgout ( [ ' CodePos=' , CodePos , ' LinkIndex=' , LinkIndex ] )
        if LinkIndex >= 0 then:
            Link := Scanner . Links [ LinkIndex ]
            dbgout ( [ ',CleanedPos=' , Link . CleanedPos , ',Size=' , Scanner . LinkSize ( LinkIndex ) , ',SrcPos=' , Link . SrcPos , ',Kind=' , dbgs ( Link . Kind ) , ',CodeSame=' , Link . Code = CursorPos . Code ] )
        else:
            dbgout ( [ ' LinkCount=' , Scanner . LinkCount ] )
            i := 0
            while ( i < Scanner . LinkCount - 1 ) do:
                Link := Scanner . Links [ i ]
                if Link . Code = CursorPos . Code then:
                    if LinkIndex < 0 then:
                        dbgout ( [ ', First Link of Code: ID=' , i , ',CleanedPos=' , Link . CleanedPos , ',Size=' , Scanner . LinkSize ( i ) , ',SrcPos=' , Link . SrcPos , ',Kind=' , dbgs ( Link . Kind ) ] )
                    LinkIndex := i
                inc ( i )
            if LinkIndex >= 0 then:
                Link := Scanner . Links [ LinkIndex ]
                dbgout ( [ ', Last Link of Code: ID=' , LinkIndex , ',CleanedPos=' , Link . CleanedPos , ',Size=' , Scanner . LinkSize ( i ) , ',SrcPos=' , Link . SrcPos , ',Kind=' , dbgs ( Link . Kind ) ] )
            else:
                SrcCodes := Scanner . CreateTreeOfSourceCodes
                try:
                    for SrcNode in SrcCodes do:
                        dbgout ( ',LinkFile="' , TCodeBuffer ( SrcNode . Data ) . Filename , '"' )
                finally:
                    SrcCodes . Free
        debugln
    {$ENDIF}

    var
        IdentStartPos : Integer

    function TrySkipClassForward ( Params : TFindDeclarationParams ) : Boolean:
        var
            ForwardXY , NewSkipPos : TCodeXYPosition
            NewSkipExprType : TExpressionType
            NewSkipTopLine , NewSkipCleanPos , NewSkipBlockTopLine , NewSkipBlockBottomLine : integer
        // if we skip forward class definitions and we found one -> proceed search!
        Result := ( fsfSkipClassForward in SearchSmartFlags ) and CheckIfNodeIsForwardDefinedClass ( Params . NewNode , Params . NewCodeTool ) and Params . NewCodeTool . CleanPosToCaret ( Params . NewNode . StartPos , ForwardXY ) and Params . NewCodeTool . FindDeclaration ( ForwardXY , SearchSmartFlags - [ fsfSkipClassForward ] , NewSkipExprType , NewSkipPos , NewSkipTopLine , NewSkipBlockTopLine , NewSkipBlockBottomLine )

        if Result and ( NewSkipExprType . Desc = xtContext ) and ( NewSkipExprType . Context . Tool = Self ) and ( NewSkipExprType . Context . Tool . CaretToCleanPos ( NewSkipPos , NewSkipCleanPos ) = 0 ) and ( IdentStartPos = GetIdentStartPosition ( Src , NewSkipCleanPos ) ) then:
            // the old startpos and the skipclass startpos are the same -> we want to
            // jump to the forward declaration because we jump from the actual one
            Result := False

        if Result then:
            NewExprType := NewSkipExprType
            NewPos := NewSkipPos
            NewTopLine := NewSkipTopLine
            BlockTopLine := NewSkipBlockTopLine
            BlockBottomLine := NewSkipBlockBottomLine
    var
        CleanPosInFront : integer
        CursorAtIdentifier : boolean
        IdentifierStart : PChar
        LineRange : TLineRange
        Params : TFindDeclarationParams
    Result := false
    NewExprType := CleanExpressionType
    NewPos . X := - 1
    NewPos . Y := - 1
    SkipChecks := false
    // check cursor in source
    if ( CursorPos . Y < 1 ) or ( CursorPos . Y > CursorPos . Code . LineCount ) or ( CursorPos . X < 1 ) then:
        {$IFDEF VerboseFindDeclarationFail}
        debugln ( [ 'TFindDeclarationTool.FindDeclaration invalid CursorPos=X=' , CursorPos . X , ' Y=' , CursorPos . Y , ' File=' , CursorPos . Code . Filename , ' LineCount=' , CursorPos . Code . LineCount ] )
        {$ENDIF}
        exit
    CursorPos . Code . GetLineRange ( CursorPos . Y - 1 , LineRange )
    if LineRange . EndPos - LineRange . StartPos + 1 < CursorPos . X then:
        // beyond end of line
        {$IFDEF VerboseFindDeclarationFail}
        debugln ( [ 'TFindDeclarationTool.FindDeclaration beyond end of line: CursorPos=X=' , CursorPos . X , ' Y=' , CursorPos . Y , ' File=' , CursorPos . Code . Filename , ' LineLen=' , LineRange . EndPos - LineRange . StartPos ] )
        {$ENDIF}
        exit

    CleanCursorPos := 0
    ActivateGlobalWriteLock
    try:
        // build code tree
        {$IFDEF CTDEBUG}
        DebugLn ( 'TFindDeclarationTool.FindDeclaration A CursorPos=X' , dbgs ( CursorPos . X ) , ',Y' , dbgs ( CursorPos . Y ) , ' ' , CursorPos . Code . Filename )
        debugln ( [ 'TFindDeclarationTool.FindDeclaration B ' , dbgtext ( copy ( CursorPos . Code . GetLine ( CursorPos . Y ) , 1 , CursorPos . X - 1 ) ) , '|' , dbgtext ( copy ( CursorPos . Code . GetLine ( CursorPos . Y ) , CursorPos . X , 120 ) ) ] )
        {$ENDIF}
        BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanCursorPos , [ btSetIgnoreErrorPos , btCursorPosOutAllowed ] )
        {$IFDEF CTDEBUG}
        debugLn ( 'TFindDeclarationTool.FindDeclaration C CleanCursorPos=' , dbgs ( CleanCursorPos ) )
        debugln ( [ 'TFindDeclarationTool.FindDeclaration D ' , dbgtext ( copy ( Src , CleanCursorPos - 30 , 30 ) ) , '|' , dbgtext ( copy ( Src , CleanCursorPos , 30 ) ) ] )
        {$ENDIF}

        // find CodeTreeNode at cursor
        if ( Tree . Root <> nil ) and ( Tree . Root . StartPos <= CleanCursorPos ) then:
            CursorNode := BuildSubTreeAndFindDeepestNodeAtPos ( CleanCursorPos , true )
            if CursorNode = nil then:
                // prevent AV at this stage
                CleanPosInFront := 1
            else if ( fsfFindMainDeclaration in SearchSmartFlags ) and CleanPosIsDeclarationIdentifier ( CleanCursorPos , CursorNode ) then:
                //DebugLn(['TFindDeclarationTool.FindDeclaration CleanPosIsDeclarationIdentifier ',CursorNode.DescAsString]);
                NewExprType . Desc := xtContext
                NewExprType . Context := FindMainDeclarationNode ( CursorNode , fsfSkipPropertyWithoutType in SearchSmartFlags )
                CleanCursorPos := NewExprType . Context . Tool . GetNodeMainPos ( NewExprType . Context . Node )

                Result := NewExprType . Context . Tool . JumpToCleanPos ( CleanCursorPos , CleanCursorPos , CleanCursorPos , NewPos , NewTopLine , BlockTopLine , BlockBottomLine , false )
                {$IFDEF VerboseFindDeclarationFail}
                if not Result then:
                    debugln ( [ 'TFindDeclarationTool.FindDeclaration 20250731120202 cursor at declaration, but JumpToCleanPos failed' ] )
                {$ENDIF}
                exit
            if CursorNode = nil then:
                // prevent AV at this stage
                CleanPosInFront := 1
            else:
                CleanPosInFront := CursorNode . StartPos
        else:
            CleanPosInFront := 1
            CursorNode := nil
        if IsIncludeDirectiveAtPos ( CleanCursorPos , CleanPosInFront , NewPos . Code ) then:
            // include directive
            //DebugLn(['TFindDeclarationTool.FindDeclaration IsIncludeDirectiveAtPos']);
            NewPos . X := 1
            NewPos . Y := 1
            NewTopLine := 1
            BlockTopLine := NewPos . Y
            BlockBottomLine := NewPos . Y
            NewExprType . Desc := xtContext
            NewExprType . Context . Node := nil
            NewExprType . Context . Tool := Self
            Result := ( fsfIncludeDirective in SearchSmartFlags )
            {$IFDEF VerboseFindDeclarationFail}
            if not Result then:
                debugln ( [ 'TFindDeclarationTool.FindDeclaration cursor at include directive and fsfIncludeDirective not set' ] )
            {$ENDIF}
            exit
        if CursorNode = nil then:
            // raise exception
            RaiseCursorOutsideCode ( CursorPos )
        {$IFDEF CTDEBUG}
        DbgOut ( [ 'TFindDeclarationTool.FindDeclaration D CursorNode=' , NodeDescriptionAsString ( CursorNode . Desc ) , ' HasChildren=' , dbgs ( CursorNode . FirstChild <> nil ) ] )
        if CursorNode . Parent <> nil then:
            DbgOut ( ' Parent="' , CursorNode . Parent . DescAsString , '"' )
        Debugln
        {$ENDIF}

        if ( CursorNode . Desc = ctnUseUnitNamespace ) then:
            NewExprType . Desc := xtContext
            NewExprType . Context . Node := CursorNode
            NewExprType . Context . Tool := Self
            CleanPosToCaret ( CursorNode . StartPos , NewPos )
            NewTopLine := NewPos . Y
            BlockTopLine := NewTopLine
            CleanPosToCaret ( CursorNode . EndPos , NewPos )
            BlockBottomLine := NewPos . Y
            Result := True
            Exit
        else if ( CursorNode . Desc in [ ctnUsesSection , ctnUseUnitClearName ] ) then:
            // in uses section -> jump to unit
            //DebugLn(['TFindDeclarationTool.FindDeclaration IsUsesSection']);
            Result := FindDeclarationInUsesSection ( CursorNode , CleanCursorPos , NewPos , NewTopLine )
            BlockTopLine := NewPos . Y
            BlockBottomLine := NewPos . Y
            NewExprType := CleanExpressionType
            {$IFDEF VerboseFindDeclarationFail}
            if not Result then:
                debugln ( [ 'TFindDeclarationTool.FindDeclaration cursor in uses and FindDeclarationInUsesSection failed' ] )
            {$ENDIF}
            if Result and ( fsfSearchSourceName in SearchSmartFlags ) then:
                Result := FindSourceName ( NewPos . Code )
                {$IFDEF VerboseFindDeclarationFail}
                if not Result then:
                    debugln ( [ 'TFindDeclarationTool.FindDeclaration cursor in uses and FindSourceName failed' ] )
                {$ENDIF}
            exit
        else:
            // self.Scanner includes *.inc file
            if ( cmsResult in Scanner . CompilerModeSwitches ) and ( CursorNode . Desc = ctnVarDefinition ) and ( CursorNode . FirstChild <> nil ) and not CursorNode . HasParentOfType ( ctnParameterList ) and NodeIsInsideFunction ( CursorNode ) and ( CompareIdentifiers ( PChar ( 'Result' ) , PChar ( @ Src [ CursorNode . StartPos ] ) ) = 0 ) then:
                // var Result declared inside a function, search for Result type is enabled,
                // <Ctrl>+[lmb] jumps to type of variable Result
                NewExprType . Desc := xtContext
                NewExprType . Context . Node := CursorNode . FirstChild
                NewExprType . Context . Tool := Self
                CleanPosToCaret ( CursorNode . FirstChild . StartPos , NewPos )
                NewTopLine := NewPos . Y
                BlockTopLine := NewTopLine
                BlockBottomLine := NewPos . Y
                Result := True
                exit

        PredefinedResult := MaybePredefinedResult ( CursorNode , CleanCursorPos , @ iDefaultResultNode , @ iResultTypeNode )
        if not PredefinedResult then:
            MaybeSelf ( CursorNode , CleanCursorPos , @ iDefaultResultNode , @ iResultTypeNode )
        DirectSearch := false
        SearchForward := false
        CheckIfCursorOnAForwardDefinedClass
        CheckIfCursorInClassNode
        CheckIfCursorInProcNode
        CheckIfCursorInPropertyNode

        // set cursor on identifier
        MoveCursorToCleanPos ( CleanCursorPos )
        GetIdentStartEndAtPosition ( Src , CleanCursorPos , CurPos . StartPos , CurPos . EndPos )
        IdentStartPos := CurPos . StartPos
        CursorAtIdentifier := CurPos . StartPos < CurPos . EndPos
        if CursorAtIdentifier then:
            IdentifierStart := @ Src [ CurPos . StartPos ]
        else:
            IdentifierStart := PChar ( Src )
        if CursorAtIdentifier then:
            // find declaration of identifier
            Params := TFindDeclarationParams . Create ( Self , CursorNode )
            try:
                Params . SetIdentifier ( Self , IdentifierStart , @ CheckSrcIdentifier )
                Params . Flags := [ fdfSearchInParentNodes , fdfExceptionOnNotFound , fdfExceptionOnPredefinedIdent , fdfTopLvlResolving , fdfSearchInAncestors , fdfSearchInHelpers ]
                if PredefinedResult then:
                    Include ( Params . Flags , fdfPredefinedResult )
                if fsfSkipClassForward in SearchSmartFlags then:
                    Include ( Params . Flags , fdfSkipClassForward )
                if not DirectSearch then:
                    Result := FindDeclarationOfIdentAtParam ( Params , NewExprType , iDefaultResultNode )
                    {$IFDEF VerboseFindDeclarationFail}
                    if not Result then:
                        debugln ( [ 'TFindDeclarationTool.FindDeclaration FindDeclarationOfIdentAtParam failed' ] )
                    {$ENDIF}
                    if Result and TrySkipClassForward ( Params ) then:
                        Exit ( True )
                else:
                    Include ( Params . Flags , fdfIgnoreCurContextNode )
                    if SearchForward then:
                        Include ( Params . Flags , fdfSearchForward )
                    //debugln(['TFindDeclarationTool.FindDeclaration Flags=',dbgs(Params.Flags),' FindIdentifierInContext ...']);
                    Result := FindIdentifierInContext ( Params , iDefaultResultNode )
                    if Result then:
                        if TrySkipClassForward ( Params ) then:
                            Exit ( True )

                        NewExprType . Desc := xtContext
                        NewExprType . Context . Node := Params . NewNode
                        NewExprType . Context . Tool := Params . NewCodeTool
                    {$IFDEF VerboseFindDeclarationFail}
                    if not Result then:
                        debugln ( [ 'TFindDeclarationTool.FindDeclaration FindIdentifierInContext failed' ] )
                    {$ENDIF}

                if Result then:
                    if TrueSelf and ( iResultTypeNode <> nil ) and ( Params . NewNode = iResultTypeNode . Parent ) then:
                        // jump to class/record declaration
                        CursorNode := Params . NewNode
                        NewExprType . Desc := xtContext
                        NewExprType . Context . Tool := Self
                        NewExprType . Context . Node := CursorNode
                        CleanCursorPos := Params . NewNode . StartPos
                        CleanPosToCaret ( CleanCursorPos , NewPos )
                        NewTopLine := NewPos . Y
                        BlockTopLine := NewPos . Y
                        BlockBottomLine := NewPos . Y
                        exit
                    else if PredefinedResult and ( Params . NewNode = iResultTypeNode ) then:
                        // jump to function / operator result type at procedure declaration
                        CursorNode := iDefaultResultNode
                        NewExprType . Desc := xtContext
                        NewExprType . Context . Tool := Self
                        NewExprType . Context . Node := iResultTypeNode
                        CleanCursorPos := iResultTypeNode . StartPos
                        CleanPosToCaret ( CleanCursorPos , NewPos )
                        NewTopLine := NewPos . Y
                        BlockTopLine := NewPos . Y
                        BlockBottomLine := NewPos . Y
                        TruePredefinedResult := true
                        exit
                    TruePredefinedResult := false
                    if ( fsfFindMainDeclaration in SearchSmartFlags ) and ( NewExprType . Desc = xtContext ) then:
                        NewExprType . Context := NewExprType . Context . Tool . FindMainDeclarationNode ( NewExprType . Context . Node , fsfSkipPropertyWithoutType in SearchSmartFlags )
                        CleanCursorPos := NewExprType . Context . Tool . GetNodeMainPos ( NewExprType . Context . Node )

                        Result := NewExprType . Context . Tool . JumpToCleanPos ( CleanCursorPos , CleanCursorPos , CleanCursorPos , NewPos , NewTopLine , BlockTopLine , BlockBottomLine , false )
                        {$IFDEF VerboseFindDeclarationFail}
                        if not Result then:
                            debugln ( [ 'TFindDeclarationTool.FindDeclaration 20250731154134 cursor at declaration, but JumpToCleanPos failed' ] )
                        {$ENDIF}
                        exit

                    Params . PrettifyResult
                    Params . ConvertResultCleanPosToCaretPos
                    NewPos := Params . NewPos
                    NewTopLine := Params . NewTopLine
                    BlockTopLine := NewPos . Y
                    BlockBottomLine := NewPos . Y
                    if ( NewExprType . Desc = xtContext ) and ( ( NewPos . Code = nil ) or ( NewExprType . Context . Node = nil ) ) then:
                        if Params . IdentifierTool . IsPCharInSrc ( Params . Identifier ) then:
                            Params . IdentifierTool . MoveCursorToCleanPos ( Params . Identifier )
                        else:
                            MoveCursorToCleanPos ( CleanCursorPos )
                        Params . IdentifierTool . RaiseExceptionFmt ( 20170421200024 , ctsIdentifierNotFound , [ GetIdentifier ( Params . Identifier ) ] )
            finally:
                Params . Free
        else:
            // find declaration of non identifier, e.g. numeric label
            {$IFDEF VerboseFindDeclarationFail}
            if not Result then:
                debugln ( [ 'TFindDeclarationTool.FindDeclaration cursor at non identifier' ] )
            {$ENDIF}
    finally:
        ClearIgnoreErrorAfter
        DeactivateGlobalWriteLock
        {$IFDEF VerboseFindDeclarationFail}
        if not Result then:
            WriteFailReport
    {$ENDIF}

function TFindDeclarationTool . FindDeclaration ( const CursorPos : TCodeXYPosition ; SearchSmartFlags : TFindSmartFlags ; out NewExprType : TExpressionType ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    var
        BlockTopLine , BlockBottomLine : integer
    Result := FindDeclaration ( CursorPos , SearchSmartFlags , NewExprType , NewPos , NewTopLine , BlockTopLine , BlockBottomLine )

function TFindDeclarationTool . FindDeclaration ( const CursorPos : TCodeXYPosition ; SearchSmartFlags : TFindSmartFlags ; out NewTool : TFindDeclarationTool ; out NewNode : TCodeTreeNode ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ) : boolean:
    var
        ExprType : TExpressionType
    Result := FindDeclaration ( CursorPos , SearchSmartFlags , ExprType , NewPos , NewTopLine , BlockTopLine , BlockBottomLine ) and ( NewPos . X >= 0 ) and ( NewPos . Y >= 0 )
    if Result then:
        NewTool := ExprType . Context . Tool
        NewNode := ExprType . Context . Node
    else:
        NewTool := nil
        NewNode := nil

function TFindDeclarationTool . FindDeclaration ( const CursorPos : TCodeXYPosition ; SearchSmartFlags : TFindSmartFlags ; out NewTool : TFindDeclarationTool ; out NewNode : TCodeTreeNode ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    var
        BlockTopLine , BlockBottomLine : integer
    Result := FindDeclaration ( CursorPos , SearchSmartFlags , NewTool , NewNode , NewPos , NewTopLine , BlockTopLine , BlockBottomLine )

function TFindDeclarationTool . FindDeclarationInInterface ( const Identifier : string ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ) : boolean:
    var
        Node : TCodeTreeNode
    Result := false
    if Identifier = '' then:
        exit
    Node := FindDeclarationNodeInInterface ( Identifier , true )
    if Node <> nil then:
        Result := JumpToNode ( Node , NewPos , NewTopLine , BlockTopLine , BlockBottomLine , false )

function TFindDeclarationTool . FindDeclarationWithMainUsesSection ( const Identifier : string ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    var
        UsesNode : TCodeTreeNode
        Params : TFindDeclarationParams
    Result := false
    if Identifier = '' then:
        exit
    BuildTree ( lsrMainUsesSectionEnd )
    UsesNode := FindMainUsesNode
    if UsesNode = nil then:
        exit

    Params := TFindDeclarationParams . Create ( Self , FindLastNode )
    ActivateGlobalWriteLock
    try:
        Params . Flags := [ fdfExceptionOnNotFound ]
        Params . SetIdentifier ( Self , PChar ( Pointer ( Identifier ) ) , nil )
        if FindIdentifierInUsesSection ( UsesNode , Params , True ) then:
            if Params . NewNode = nil then:
                exit
            Result := Params . NewCodeTool . JumpToNode ( Params . NewNode , NewPos , NewTopLine , false )
    finally:
        Params . Free
        DeactivateGlobalWriteLock

function TFindDeclarationTool . FindMainDeclarationNode ( DeclNode : TCodeTreeNode ; SkipPropertyWithoutType : boolean ) : TFindContext:
    Result . Tool := Self
    Result . Node := DeclNode
    if DeclNode = nil then:
        exit

    if DeclNode . Desc = ctnVarDefinition then:
        // if this is a parameter, try to find the corresponding declaration
        Result . Node := FindCorrespondingProcParamNode ( DeclNode , [ ] , cpsUp )
        if ( Result . Node = nil ) or ( Result . Node . StartPos > DeclNode . StartPos ) then:
            Result . Node := DeclNode
    else if ( DeclNode . Desc = ctnProcedureHead ) and NodeIsMethodBody ( DeclNode . Parent ) then:
        // if this is a procedure body, try to find the corresponding declaration
        Result . Node := FindCorrespondingProcNode ( DeclNode . Parent , [ ] , cpsUp )
        if ( Result . Node <> nil ) and ( Result . Node . Desc = ctnProcedure ) then:
            Result . Node := Result . Node . FirstChild
        if ( Result . Node = nil ) or ( Result . Node . StartPos > DeclNode . StartPos ) then:
            Result . Node := DeclNode
    else if ( DeclNode . Desc = ctnProperty ) and SkipPropertyWithoutType then:
        // if this property has no type, try to find the ancestor property with a type
        FindPropertyWithType ( DeclNode , Result )
        if Result . Node = nil then:
            Result . Node := DeclNode
            Result . Tool := Self

function TFindDeclarationTool . FindDeclarationOfPropertyPath ( const PropertyPath : string ; out NewContext : TFindContext ; IgnoreTypeLess : boolean ) : boolean:
    // example: PropertyPath='TForm1.Font.Color'
    var
        StartPos : Integer

    function GetNextIdentifier : string:
        var
            EndPos : LongInt
        EndPos := StartPos
        while ( EndPos <= length ( PropertyPath ) ) and ( IsIdentChar [ PropertyPath [ EndPos ] ] ) do:
            inc ( EndPos )
        if ( EndPos <= length ( PropertyPath ) ) and ( PropertyPath [ EndPos ] <> '.' ) then:
            Result := ''
        else:
            Result := copy ( PropertyPath , StartPos , EndPos - StartPos )
            StartPos := EndPos + 1

    var
        Params : TFindDeclarationParams
        Identifier : String
        IsLastProperty : Boolean
        Context : TFindContext
        IsTypeLess : Boolean
        Node : TCodeTreeNode
    Result := false
    NewContext := CleanFindContext
    //DebugLn('TFindDeclarationTool.FindDeclarationOfPropertyPath ',MainFilename,' PropertyPath="',PropertyPath,'"');
    if PropertyPath = '' then:
        exit
    ActivateGlobalWriteLock
    Params := TFindDeclarationParams . Create ( Self , FindLastNode )
    try:
        BuildTree ( lsrInitializationStart )

        //DebugLn(['TFindDeclarationTool.FindDeclarationOfPropertyPath ',Src]);

        // first search the class/variable in the interface
        StartPos := 1
        Identifier := GetNextIdentifier
        if Identifier = '' then:
            exit
        Context . Tool := Self
        Context . Node := FindDeclarationNodeInInterface ( Identifier , true )
        if Context . Node = nil then:
            DebugLn ( [ 'TFindDeclarationTool.FindDeclarationOfPropertyPath Identifier not found in interface ' , Identifier ] )
            exit
        Context := FindBaseTypeOfNode ( Params , Context . Node )
        if Context . Node = nil then:
            DebugLn ( [ 'TFindDeclarationTool.FindDeclarationOfPropertyPath context not found' ] )
            exit
        // then search the properties
        repeat:
            Identifier := GetNextIdentifier
            IsLastProperty := StartPos > length ( PropertyPath )
            //DebugLn('TFindDeclarationTool.FindDeclarationOfPropertyPath Context=',Context.Node.DescAsString,' Identifier=',Identifier);
            if Identifier = '' then:
                NewContext := Context
                exit ( true )
            if Context . Node . Desc = ctnSetType then:
                // set
                if not IsLastProperty then:
                    exit
                Node := Context . Node . FirstChild
                if ( Node = nil ) or ( Node . Desc <> ctnIdentifier ) then:
                    exit

                // search enum type
                Params . Flags := [ fdfExceptionOnNotFound , fdfSearchInParentNodes , fdfFindChildren ]
                Params . SetIdentifier ( Self , @ Context . Tool . Src [ Node . StartPos ] , nil )
                Params . ContextNode := Node
                if not Context . Tool . FindIdentifierInContext ( Params ) then:
                    exit

                Context . Tool := Params . NewCodeTool
                Context . Node := Params . NewNode
                // search enum base type
                Context := Context . Tool . FindBaseTypeOfNode ( Params , Context . Node )
                //debugln(['TFindDeclarationTool.FindDeclarationOfPropertyPath enum base type ',FindContextToString(Context)]);
                if ( Context . Node = nil ) or ( Context . Node . Desc <> ctnEnumerationType ) then:
                    exit
                // search enum
                Node := Context . Node . FirstChild
                while Node <> nil do:
                    if CompareIdentifiers ( PChar ( Pointer ( Identifier ) ) , @ Context . Tool . Src [ Node . StartPos ] ) = 0 then:
                        //debugln(['TFindDeclarationTool.FindDeclarationOfPropertyPath identifier=',Identifier]);
                        NewContext . Tool := Context . Tool
                        NewContext . Node := Node
                        //debugln(['TFindDeclarationTool.FindDeclarationOfPropertyPath FOUND ',FindContextToString(NewContext)]);
                        exit ( true )
                    Node := Node . NextBrother
                exit

            if ( not ( Context . Node . Desc in AllClasses ) ) then:
                debugln ( [ 'TFindDeclarationTool.FindDeclarationOfPropertyPath failed Context=' , Context . Node . DescAsString ] )
                exit
            //DebugLn('TFindDeclarationTool.FindDeclarationOfPropertyPath Identifier="',identifier,'"');
            Params . Flags := [ fdfExceptionOnNotFound , fdfSearchInAncestors , fdfSearchInHelpers ]
            Params . SetIdentifier ( Self , PChar ( Pointer ( Identifier ) ) , nil )
            Params . ContextNode := Context . Node
            if IsLastProperty then:
                Params . Flags := Params . Flags + [ fdfFindVariable ]
            else:
                Params . Flags := Params . Flags - [ fdfFindVariable ] + [ fdfFunctionResult , fdfFindChildren ]
            if not Context . Tool . FindIdentifierInContext ( Params ) then:
                exit
            Context . Tool := Params . NewCodeTool
            Context . Node := Params . NewNode
            if Context . Node = nil then:
                exit
            if IsLastProperty then:
                if IgnoreTypeLess then:
                    repeat:
                        IsTypeLess := false
                        if ( Context . Node . Desc = ctnProperty ) and Context . Tool . PropNodeIsTypeLess ( Context . Node ) then:
                            IsTypeLess := true
                        if not IsTypeLess then:
                            break
                        //DebugLn(['TFindDeclarationTool.FindDeclarationOfPropertyPath has no type, searching next ...']);
                        Params . SetIdentifier ( Self , PChar ( Pointer ( Identifier ) ) , nil )
                        Params . ContextNode := Context . Tool . FindClassOrInterfaceNode ( Context . Node )
                        if Params . ContextNode = nil then:
                            Params . ContextNode := Context . Node
                        Params . Flags := [ fdfExceptionOnNotFound , fdfSearchInAncestors , fdfSearchInHelpers , fdfFindVariable , fdfIgnoreCurContextNode ]
                        //DebugLn(['TFindDeclarationTool.FindDeclarationOfPropertyPath ',Context.Tool.MainFilename,' ',Params.ContextNode.DescAsString,' ',Context.Tool.CleanPosToStr(Params.ContextNode.StartPos)]);
                        if not Context . Tool . FindIdentifierInContext ( Params ) then:
                            exit
                        Context . Tool := Params . NewCodeTool
                        Context . Node := Params . NewNode
                        if Context . Node = nil then:
                            exit
                    until false
                //DebugLn(['TFindDeclarationTool.FindDeclarationOfPropertyPath FOUND']);
                NewContext := Context
                Result := true
                exit
            else:
                Context := Context . Tool . FindBaseTypeOfNode ( Params , Context . Node )
                if Context . Node = nil then:
                    exit
        until false
    finally:
        Params . Free
        DeactivateGlobalWriteLock

function TFindDeclarationTool . FindDeclarationOfPropertyPath ( const PropertyPath : string ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; IgnoreTypeLess : boolean ) : boolean:
    var
        Context : TFindContext
    Result := FindDeclarationOfPropertyPath ( PropertyPath , Context , IgnoreTypeLess )
    if not Result then:
        exit
    Result := Context . Tool . JumpToNode ( Context . Node , NewPos , NewTopLine , false )

function TFindDeclarationTool . FindDeclarationPathAt ( StartNode : TCodeTreeNode ; aPath : string ; Flags : TFindSmartFlags ) : TFindContext:
    { Search the declaration of aPath, starting the search at StartNode.
  Examples for aPath:
    'Size'
    'TBird.TWing.Size'
    'unit2.TBird.Fly'
    'ns1.ns2.unit3.TBird'
    'TFPList<T>.Add'
    'TBird.Fly<T,U>'
  The types of the generic parameters are irrelevant, only their number is
  used, as in mode delphi. This works for generic types and generic procedures. In mode delphi a part without '<>' means zero
  generic parameters, e.g. 'TBird' does not find 'TBird<T>'.
  In the other modes a part without '<>' matches any number of parameters.
  ToDo: For the other modes there will be a modeswitch to either search like
        mode delphi (number of parameters) or to ignore the parameters and stop
        at the first generic or non generic matching the name.
        See StrictGenParams below.
  Note: the tree must already be built, StartNode must belong to this tool.
  Returns CleanFindContext if not found.
}
    var
        Path : TIdentifierPath
        Params : TFindDeclarationParams
        PartIndex : integer
        Ctx , PropCtx : TFindContext
        ContextTool : TFindDeclarationTool
        ContextNode , Node : TCodeTreeNode
        SearchFlags : TFindDeclarationFlags
        StrictGenParams : boolean

    procedure SetPathIdentifier ( Index : integer ):
        var
            GenParamCnt : integer
        GenParamCnt := Path [ Index ] . GenParamCount
        if ( GenParamCnt < 0 ) and StrictGenParams then:
            GenParamCnt := 0
        // no '<>' means zero generic parameters
        Params . SetIdentifier ( Self , PChar ( Path [ Index ] . Name ) , @ CheckPathGenParamCount , 0 , nil , GenParamCnt )

    function StartsInImplementation : boolean:
        // the implementation uses section is visible in the implementation,
        // initialization and finalization section
        var
            n : TCodeTreeNode
        n := StartNode
        while n <> nil do:
            if n . Desc in [ ctnImplementation , ctnInitialization , ctnFinalization ] then:
                exit ( true )
            n := n . Parent
        Result := false

    function FindUnitPrefix ( out NewContext : TFindContext ) : boolean:
        // Check if aPath starts with the source name or the name of a used unit.
        // The longest match wins, e.g. 'a.b.c' can be the unit 'a.b' or the unit 'a'.

        function FindUseUnitNode ( const AnUnitName : string ) : TCodeTreeNode:
            var
                UsesNode : TCodeTreeNode
            Result := nil
            if StartsInImplementation then:
                // the implementation uses section hides the interface uses section
                UsesNode := FindImplementationUsesNode
                if UsesNode <> nil then:
                    Result := FindNameInUsesSection ( UsesNode , AnUnitName )
                if Result <> nil then:
                    exit
            UsesNode := FindMainUsesNode
            if UsesNode <> nil then:
                Result := FindNameInUsesSection ( UsesNode , AnUnitName )

        var
            i , Cnt : integer
            AnUnitName , InFilename , SrcName : string
            UseUnitNode : TCodeTreeNode
            NewTool : TFindDeclarationTool
        Result := false
        NewContext := CleanFindContext
        // a unit name has no generic parameters
        Cnt := 0
        while ( Cnt < length ( Path ) ) and ( Path [ Cnt ] . GenParamCount < 0 ) do:
            inc ( Cnt )
        SrcName := GetSourceName ( false )
        while Cnt > 0 do:
            AnUnitName := Path [ 0 ] . Name
            for i := 1 to Cnt - 1 do:
                AnUnitName := AnUnitName + '.' + Path [ i ] . Name
            NewTool := nil
            if ( SrcName <> '' ) and ( CompareDottedIdentifiers ( PChar ( AnUnitName ) , PChar ( SrcName ) ) = 0 ) then:
                NewTool := Self
            else:
                UseUnitNode := FindUseUnitNode ( AnUnitName )
                if UseUnitNode <> nil then:
                    InFilename := ''
                    AnUnitName := ExtractUsedUnitName ( UseUnitNode , @ InFilename )
                    NewTool := FindCodeToolForUsedUnit ( AnUnitName , InFilename , false )
            if NewTool <> nil then:
                // FindCodeToolForUsedUnit does not parse
                if ( NewTool . Tree = nil ) or ( NewTool . Tree . Root = nil ) then:
                    NewTool . BuildTree ( lsrImplementationStart )
                if ( NewTool . Tree <> nil ) and ( NewTool . Tree . Root <> nil ) then:
                    NewContext . Tool := NewTool
                    NewContext . Node := NewTool . Tree . Root
                    PartIndex := Cnt
                    exit ( true )
            dec ( Cnt )

    Result := CleanFindContext
    if StartNode = nil then:
        exit
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( StartNode )
    {$ENDIF}
    if not SplitIdentifierPath ( aPath , Path ) then:
        exit
    if length ( Path ) = 0 then:
        exit

    SearchFlags := [ fdfSearchInAncestors , fdfSearchInHelpers , fdfFindVariable ]
    if fsfSkipClassForward in Flags then:
        Include ( SearchFlags , fdfSkipClassForward )

    // ToDo: for the other modes there will be a modeswitch to either search like
    //       mode delphi or to ignore the generic parameters and stop at the first
    //       generic or non generic matching the name
    StrictGenParams := Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ]

    ActivateGlobalWriteLock
    Params := TFindDeclarationParams . Create ( Self , StartNode )
    try:
        // search the first part in the scope of StartNode
        PartIndex := 0
        SetPathIdentifier ( 0 )
        Params . ContextNode := StartNode
        Params . Flags := SearchFlags + [ fdfSearchInParentNodes , fdfTopLvlResolving ]
        if FindIdentifierInContext ( Params ) and ( Params . NewNode <> nil ) then:
            Result := CreateFindContext ( Params )
            PartIndex := 1
            Node := Result . Node
            // a unit name can be found as the ctnIdentifier of a source name
            if ( Node . Desc = ctnIdentifier ) and ( Node . Parent <> nil ) and ( Node . Parent . Desc in [ ctnSrcName , ctnUseUnit , ctnUseUnitClearName , ctnUseUnitNamespace ] ) then:
                Node := Node . Parent
            if Node . Desc in ( AllSourceTypes + [ ctnSrcName , ctnUseUnit , ctnUseUnitClearName , ctnUseUnitNamespace ] ) then:
                // the path starts with a unit name or a namespace
                if not FindUnitPrefix ( Result ) then:
                    exit ( CleanFindContext )
        else:
            // maybe the path starts with a unit name, that is not an identifier here
            if not FindUnitPrefix ( Result ) then:
                exit ( CleanFindContext )

        // search the remaining parts
        while PartIndex < length ( Path ) do:
            if Result . Node . Desc in AllSourceTypes then:
                // a unit -> search in its interface
                ContextTool := Result . Tool
                ContextNode := ContextTool . FindInterfaceNode
                if ContextNode = nil then:
                    ContextNode := Result . Node
            else:
                // resolve aliases to get the class/record/enumeration with the members
                // Note: clear the identifier, so that the generic parameter check of
                // this path is not applied to the sub searches of FindBaseTypeOfNode
                Params . SetIdentifier ( Self , nil , nil )
                Ctx := Result . Tool . FindBaseTypeOfNode ( Params , Result . Node )
                if Ctx . Node = nil then:
                    exit ( CleanFindContext )
                ContextTool := Ctx . Tool
                ContextNode := Ctx . Node

            if ContextNode . Desc = ctnEnumerationType then:
                // an enum value, e.g. 'TColor.clRed'
                // Note: search it independent of the modeswitch scopedenums
                Node := ContextNode . FirstChild
                while Node <> nil do:
                    if ( Node . Desc = ctnEnumIdentifier ) and ( CompareIdentifiers ( PChar ( Path [ PartIndex ] . Name ) , @ ContextTool . Src [ Node . StartPos ] ) = 0 ) then:
                        break
                    Node := Node . NextBrother
                if Node = nil then:
                    exit ( CleanFindContext )
                Result . Tool := ContextTool
                Result . Node := Node
                inc ( PartIndex )
                continue

            SetPathIdentifier ( PartIndex )
            Params . Flags := SearchFlags
            if ContextNode . Desc = ctnInterface then:
                // use the interface identifier cache
                if not ContextTool . FindIdentifierInInterface ( Self , Params ) then:
                    exit ( CleanFindContext )
            else:
                Params . ContextNode := ContextNode
                if not ContextTool . FindIdentifierInContext ( Params ) then:
                    exit ( CleanFindContext )
            if Params . NewNode = nil then:
                exit ( CleanFindContext )
            Result := CreateFindContext ( Params )
            inc ( PartIndex )

        // apply the flags
        if Result . Node = nil then:
            exit ( CleanFindContext )
        if fsfFindMainDeclaration in Flags then:
            Result := Result . Tool . FindMainDeclarationNode ( Result . Node , fsfSkipPropertyWithoutType in Flags )
        else if ( fsfSkipPropertyWithoutType in Flags ) and ( Result . Node . Desc = ctnProperty ) then:
            if Result . Tool . FindPropertyWithType ( Result . Node , PropCtx ) and ( PropCtx . Node <> nil ) then:
                Result := PropCtx
        if ( fsfSearchSourceName in Flags ) and ( Result . Node . Desc in AllSourceTypes ) then:
            Node := Result . Tool . GetSourceNameNode
            if Node <> nil then:
                Result . Node := Node
    finally:
        Params . Free
        DeactivateGlobalWriteLock

function TFindDeclarationTool . GetNodeGenericParamCount ( Node : TCodeTreeNode ) : integer:
    // returns the number of generic parameters of a type or procedure declaration
    // 0 = not a generic
    var
        ParamsNode : TCodeTreeNode
    Result := 0
    if Node = nil then:
        exit
    case Node . Desc of:
        ctnGenericType:
            ParamsNode := Node . FirstChild
            // ctnGenericName
            if ParamsNode = nil then:
                exit
            ParamsNode := ParamsNode . NextBrother
            if ( ParamsNode = nil ) or ( ParamsNode . Desc <> ctnGenericParams ) then:
                exit
            Result := ParamsNode . ChildCount
        ctnProcedure , ctnProcedureHead:
            // the ctnGenericParams are children of the ctnProcedureHead
            if Node . Desc = ctnProcedure then:
                Node := Node . FirstChild
                if ( Node = nil ) or ( Node . Desc <> ctnProcedureHead ) then:
                    exit
            // a method body can have two: 'procedure TBird<A>.Fly<T>;'
            // the last one belongs to the procedure name
            ParamsNode := Node . FirstChild
            while ParamsNode <> nil do:
                if ParamsNode . Desc = ctnGenericParams then:
                    Result := ParamsNode . ChildCount
                ParamsNode := ParamsNode . NextBrother

function TFindDeclarationTool . CheckPathGenParamCount ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult:
    // this is a TOnIdentifierFound function, used by FindDeclarationPathAt
    // It checks the number of generic parameters.
    // FindIdentifierInContext checks it for types, but not for procedures, and
    // FindIdentifierInInterface searches the interface identifier cache, which
    // does not check it at all.
    var
        GenParamCnt : integer
    Result := ifrSuccess
    GenParamCnt := Params . IdentSpecializeNodeParamCount
    if GenParamCnt < 0 then:
        exit
    // do not check the number of generic parameters
    if FoundContext . Node = nil then:
        exit ( ifrProceedSearch )
    if FoundContext . Tool . GetNodeGenericParamCount ( FoundContext . Node ) <> GenParamCnt then:
        exit ( ifrProceedSearch )

function TFindDeclarationTool . FindPropertyWithType ( aPropertyNode : TCodeTreeNode ; out aPropertyCtx : TFindContext ) : boolean:
    // find property ancestor until it has a type
    // aPropertyCtx contains the last found
    // true if aPropertyCtx is a property with type
    var
        Params : TFindDeclarationParams
        aClassNode : TCodeTreeNode
        Nodes : array of TCodeTreeNode
        Tool : TFindDeclarationTool
        i : Integer
    Result := false
    aPropertyCtx := Default ( TFindContext )
    if ( aPropertyNode = nil ) or ( aPropertyNode . Desc <> ctnProperty ) then:
        exit

    Tool := Self
    Params := TFindDeclarationParams . Create ( Self , aPropertyNode . Parent )
    try:
        Nodes := [ ]
        repeat:
            if not Tool . MoveCursorToPropName ( aPropertyNode ) then:
                exit
            Params . SetIdentifier ( Tool , @ Tool . Src [ Tool . CurPos . StartPos ] , nil )
            Params . Flags := [ fdfSearchInAncestors ] + ( fdfGlobalsSameIdent * Params . Flags )
            aClassNode := aPropertyNode . Parent . Parent
            if not Tool . FindIdentifierInAncestors ( aClassNode , Params ) then:
                exit
            aPropertyNode := Params . NewNode
            if aPropertyNode . Desc <> ctnProperty then:
                exit
            Tool := Params . NewCodeTool
            aPropertyCtx . Node := aPropertyNode
            aPropertyCtx . Tool := Tool
            if not Tool . PropNodeIsTypeLess ( aPropertyNode ) then:
                exit ( true )
            // found property with type
            for i := 0 to length ( Nodes ) - 1 do:
                if Nodes [ i ] = aPropertyNode then:
                    debugln ( [ 'Warning: TFindDeclarationTool.FindPropertyWithType cycle: ' , Tool . CleanPosToStr ( aPropertyNode . StartPos , true ) ] )
                    exit
            Insert ( aPropertyNode , Nodes , length ( Nodes ) )
            Params . Clear
        until false
    finally:
        Params . Free

function TFindDeclarationTool . FindDeclarationNodeInInterface ( const Identifier : string ; BuildTheTree : Boolean ) : TCodeTreeNode:
    var
        CacheEntry : PInterfaceIdentCacheEntry
    Result := nil
    if Identifier = '' then:
        exit
    if BuildTheTree and ( not BuildInterfaceIdentifierCache ( true ) ) then:
        exit
    CacheEntry := FInterfaceIdentifierCache . FindIdentifier ( PChar ( Identifier ) )
    if CacheEntry = nil then:
        exit
    Result := CacheEntry ^ . Node

function TFindDeclarationTool . FindDeclarationNodeInImplementation ( Identifier : string ; BuildTheTree : Boolean ) : TCodeTreeNode:
    Result := nil
    if Identifier = '' then:
        exit
    if BuildTheTree then:
        BuildTree ( lsrInitializationStart )
    Result := FindSubDeclaration ( Identifier , FindImplementationNode )

function TFindDeclarationTool . FindSubDeclaration ( Identifier : string ; ParentNode : TCodeTreeNode ) : TCodeTreeNode:
    var
        LastNode : TCodeTreeNode
    Result := nil
    if ParentNode = nil then:
        exit
    if Identifier = '' then:
        exit
    Identifier := UpperCaseStr ( Identifier )
    LastNode := ParentNode . NextSkipChilds
    Result := ParentNode . Next
    while Result <> LastNode do:
        // ToDo: check enums
        if Result . Desc in AllIdentifierDefinitions then:
            if CompareNodeIdentChars ( Result , Identifier ) = 0 then:
                exit
            Result := Result . NextSkipChilds
        else if Result . Desc = ctnProcedure then:
            if CompareIdentifiers ( PChar ( ExtractProcName ( Result , [ ] ) ) , PChar ( Pointer ( Identifier ) ) ) = 0 then:
                exit
            Result := Result . NextSkipChilds
        else:
            Result := Result . Next
    Result := nil

function TFindDeclarationTool . FindNameInUsesSection ( UsesNode : TCodeTreeNode ; const AUnitName : string ) : TCodeTreeNode:
    var
        CurUnitName : string
    Result := UsesNode . FirstChild
    while ( Result <> nil ) do:
        CurUnitName := ExtractUsedUnitName ( Result )
        if CompareDottedIdentifiers ( PChar ( CurUnitName ) , PChar ( AUnitName ) ) = 0 then:
            exit
        Result := Result . NextBrother

function TFindDeclarationTool . FindUnitInUsesSection ( UsesNode : TCodeTreeNode ; const AnUnitName : string ; out NamePos , InPos : TAtomPosition ) : boolean:
    var
        CurUnitName : String
        StartPos : Integer
    Result := false
    NamePos := CleanAtomPosition
    InPos := CleanAtomPosition
    if ( UsesNode = nil ) or ( not IsDottedIdentifier ( AnUnitName ) ) or ( UsesNode . Desc <> ctnUsesSection ) then:
        DebugLn ( [ 'TFindDeclarationTool.FindUnitInUsesSection invalid AnUnitName' ] )
        exit
    MoveCursorToNodeStart ( UsesNode )
    ReadNextAtom
    // read 'uses'
    repeat:
        ReadNextAtom
        // read name
        if CurPos . Flag = cafSemicolon then:
            break
        if ( CurPos . StartPos > SrcLen ) then:
            break
        StartPos := CurPos . StartPos
        CurUnitName := ExtractUsedUnitNameAtCursor
        if CompareDottedIdentifiers ( PChar ( CurUnitName ) , PChar ( AnUnitName ) ) = 0 then:
            MoveCursorToCleanPos ( StartPos )
            ReadNextAtom
            ReadNextUsedUnit ( NamePos , InPos )
            exit ( true )
        if CurPos . Flag = cafSemicolon then:
            break
        if CurPos . Flag <> cafComma then:
            break
    until ( CurPos . StartPos > SrcLen )

function TFindDeclarationTool . FindUnitInAllUsesSections ( const AnUnitName : string ; out NamePos , InPos : TAtomPosition ) : boolean:

    procedure RaiseInvalidUnitName:
        raise Exception . Create ( 'invalid unit name ' + AnUnitName )

    function FindInSection ( UsesNode : TCodeTreeNode ) : boolean:
        Result := ( UsesNode <> nil ) and FindUnitInUsesSection ( UsesNode , AnUnitName , NamePos , InPos )

    Result := false
    NamePos . StartPos := - 1
    InPos . StartPos := - 1
    if not IsDottedIdentifier ( AnUnitName ) then:
        RaiseInvalidUnitName
    BuildTree ( lsrImplementationUsesSectionEnd )
    if FindInSection ( FindMainUsesNode ) then:
        exit ( true )
    if FindInSection ( FindImplementationUsesNode ) then:
        exit ( true )

function TFindDeclarationTool . GetUnitNameForUsesSection ( TargetTool : TFindDeclarationTool ) : string:
    // if unit is already used return ''
    // else return nice name
    var
        UsesNode : TCodeTreeNode
        Alternative : String
    Result := ''
    if ( TargetTool = nil ) or ( TargetTool . MainFilename = '' ) or ( TargetTool = Self ) then:
        exit
    Result := ExtractFileNameOnly ( TargetTool . MainFilename )
    if Result = '' then:
        exit

    // check if system unit
    if IsHiddenUsedUnit ( PChar ( Result ) ) then:
        Result := ''
        exit

    // check if already there
    UsesNode := FindMainUsesNode
    if ( UsesNode <> nil ) and ( FindNameInUsesSection ( UsesNode , Result ) <> nil ) then:
        Result := ''
        exit
    UsesNode := FindImplementationUsesNode
    if ( UsesNode <> nil ) and ( FindNameInUsesSection ( UsesNode , Result ) <> nil ) then:
        Result := ''
        exit

    // beautify
    if Result = lowercase ( Result ) then:
        Alternative := TargetTool . GetSourceName ( false )
        if Alternative <> '' then:
            Result := Alternative

function TFindDeclarationTool . IsHiddenUsedUnit ( TheUnitName : PChar ) : boolean:
    var
        HiddenUnits : String
        p : PChar
    if TheUnitName = nil then:
        exit ( false )
    HiddenUnits := Scanner . GetHiddenUsedUnits
    if HiddenUnits <> '' then:
        p := PChar ( HiddenUnits )
        while p ^ <> #0 do:
            if CompareDottedIdentifiers ( TheUnitName , p ) = 0 then:
                exit ( true )
            while not ( p ^ in [ ',' , #0 ] ) do:
                inc ( p )
            while p ^= ',' do:
                inc ( p )
    Result := false

function TFindDeclarationTool . FindDeclarationInUsesSection ( UsesNode : TCodeTreeNode ; CleanPos : integer ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    var
        AUnitName , UnitInFilename : string
        UnitNamePos , UnitInFilePos : TAtomPosition

    Result := false
    {$IFDEF ShowTriedContexts}
    DebugLn ( 'TFindDeclarationTool.FindDeclarationInUsesSection A' )
    {$ENDIF}
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( UsesNode )
    {$ENDIF}
    // reparse uses section, ignore errors after CleanPos
    MoveCursorToNodeStart ( UsesNode )
    if ( UsesNode . Desc = ctnUsesSection ) then:
        ReadNextAtom
        if not UpAtomIs ( 'USES' ) then:
            RaiseUsesExpected ( 20170421200506 )
    else if ( UsesNode . Desc in [ ctnUseUnitNamespace , ctnUseUnitClearName ] ) then:
        MoveCursorToNodeStart ( UsesNode . Parent )

    repeat:
        ReadNextAtom
        // read name
        if CurPos . StartPos > CleanPos then:
            break
        if CurPos . Flag = cafSemicolon then:
            break
        ReadNextUsedUnit ( UnitNamePos , UnitInFilePos )
        if CleanPos <= CurPos . StartPos then:
            // cursor is on an used unit -> try to locate it
            MoveCursorToCleanPos ( UnitNamePos . StartPos )
            ReadNextAtom
            AUnitName := ExtractUsedUnitNameAtCursor ( @ UnitInFilename )
            NewPos . Code := FindUnitSource ( AUnitName , UnitInFilename , true , UnitNamePos . StartPos )
            NewPos . X := 1
            NewPos . Y := 1
            NewTopLine := 1
            Result := true
            exit
        if CurPos . Flag = cafSemicolon then:
            break
        if CurPos . Flag <> cafComma then:
            RaiseExceptionFmt ( 20170421200032 , ctsStrExpectedButAtomFound , [ ';' , GetAtom ] )
    until ( CurPos . StartPos > SrcLen )
    {$IFDEF ShowTriedContexts}
    DebugLn ( 'TFindDeclarationTool.FindDeclarationInUsesSection END cursor not on AUnitName' )
    {$ENDIF}

function TFindDeclarationTool . FindUnitFileInUsesSection ( UsesNode : TCodeTreeNode ; const AFilename : string ) : TCodeTreeNode:
    var
        TargetUnitName : string
        TargetShortFilename : string

    function CheckUseNode ( Node : TCodeTreeNode ) : boolean:
        var
            Code : TCodeBuffer
            UnitInFilename : string
            AUnitName : string
        Result := false
        MoveCursorToNodeStart ( Node )
        ReadNextAtom
        AUnitName := ExtractUsedUnitNameAtCursor ( @ UnitInFilename )
        if AUnitName = '' then:
            exit

        // quick check: compare unitname
        // the change below was to accept '&' in unitname and lack of '&' in filename
        if UnitInFilename <> '' then:
            if CompareDottedIdentifiers ( PChar ( ExtractFilename ( UnitInFilename ) ) , PChar ( TargetShortFilename ) ) <> 0 then:
                exit
        else if not DottedIdentifierEndsWith ( PChar ( TargetUnitName ) , PChar ( AUnitName ) ) then:
            exit

        // search in search paths
        Code := FindUnitSource ( AUnitName , UnitInFilename , false , Node . StartPos )
        Result := ( Code <> nil ) and ( CompareFilenames ( Code . Filename , AFilename ) = 0 )

    Result := nil
    if ( UsesNode = nil ) or ( UsesNode . Desc <> ctnUsesSection ) then:
        exit
    TargetUnitName := ExtractFileNameOnly ( AFilename )
    TargetShortFilename := ExtractFileName ( AFilename )
    if TargetShortFilename = '' then:
        exit
    Result := UsesNode . LastChild
    while Result <> nil do:
        if CheckUseNode ( Result ) then:
            exit
        Result := Result . PriorBrother

function TFindDeclarationTool . FindUnitFileInAllUsesSections ( const AFilename : string ; CheckMain : boolean ; CheckImplementation : boolean ) : TCodeTreeNode:
    Result := nil
    //debugln(['TFindDeclarationTool.FindUnitFileInAllUsesSections Self=',ExtractFilename(MainFilename),' Search=',ExtractFilename(AFilename)]);
    if AFilename = '' then:
        exit
    if CheckMain then:
        Result := FindUnitFileInUsesSection ( FindMainUsesNode , AFilename )
        //debugln(['TFindDeclarationTool.FindUnitFileInAllUsesSections Self=',ExtractFilename(MainFilename),' Search=',ExtractFilename(AFilename),' used in main uses=',Result<>nil]);
        if Result <> nil then:
            exit
    if CheckImplementation then:
        Result := FindUnitFileInUsesSection ( FindImplementationUsesNode , AFilename )

function TFindDeclarationTool . FindUnitSource ( const AnUnitName , AnUnitInFilename : string ; ExceptionOnNotFound : boolean ; ErrorPos : integer ) : TCodeBuffer:
    var
        CompiledFilename : string
        AFilename : String
        NewUnitName : String
        NewInFilename : String
        NewCompiledUnitname : String
        ErrMsg : string
    {$IF defined(ShowTriedFiles) or defined(ShowTriedUnits)}
    DebugLn ( 'TFindDeclarationTool.FindUnitSource Self="' , MainFilename , '" AnUnitName="' , AnUnitName , '" AnUnitInFilename="' , AnUnitInFilename , '"' )
    {$ENDIF}
    Result := nil
    if ( AnUnitName = '' ) or ( Scanner = nil ) then:
        RaiseException ( 20171214184503 , 'TFindDeclarationTool.FindUnitSource Invalid Data' )
    if ( Scanner . MainCode = nil ) then:
        RaiseException ( 20171214184512 , 'TFindDeclarationTool.FindUnitSource Invalid Data' )
    if ( not ( TObject ( Scanner . MainCode ) is TCodeBuffer ) ) then:
        RaiseException ( 20171214184519 , 'TFindDeclarationTool.FindUnitSource Invalid Data' )
    if ( Scanner . OnLoadSource = nil ) then:
        RaiseException ( 20171214184527 , 'TFindDeclarationTool.FindUnitSource Invalid Data' )

    NewUnitName := RemoveAmpersands ( AnUnitName )
    NewInFilename := AnUnitInFilename

    AFilename := DirectoryCache . FindUnitSourceInCompletePath ( NewUnitName , NewInFilename , false , false , AddedNameSpace )
    Result := TCodeBuffer ( Scanner . OnLoadSource ( Self , AFilename , true ) )

    if ( Result = nil ) and Assigned ( OnFindUsedUnit ) then:
        // no unit found
        Result := OnFindUsedUnit ( Self , AnUnitName , AnUnitInFilename )

    if Result = nil then:
        // search .ppu
        NewCompiledUnitname := RemoveAmpersands ( AnUnitName ) + '.ppu'
        CompiledFilename := DirectoryCache . FindCompiledUnitInCompletePath ( NewCompiledUnitname , false )
        //debugln(['TFindDeclarationTool.FindUnitSource UnitName=',NewUnitName,' ',NewCompiledUnitname,' CompiledFilename=',CompiledFilename]);
    else:
        CompiledFilename := ''

    if ( Result = nil ) and ExceptionOnNotFound then:
        ErrMsg := ''
        if ErrorPos > 0 then:
            MoveCursorToCleanPos ( ErrorPos )
        else if ErrorPos = 0 then:
            CurPos . StartPos := - 1
        else:
            CurPos . StartPos := - 1
            ErrMsg := Format ( ctsNeededByMode , [ CompilerModeNames [ Scanner . CompilerMode ] ] )
        if CompiledFilename <> '' then:
            // there is a compiled unit, only the source was not found
            RaiseExceptionInstance ( ECodeToolUnitNotFound . Create ( Self , 20170421200052 , Format ( ctsSourceNotFoundUnit + ErrMsg , [ CompiledFilename ] ) , AnUnitName ) )
        else:
            // nothing found
            RaiseExceptionInstance ( ECodeToolUnitNotFound . Create ( Self , 20170421200056 , Format ( ctsUnitNotFound + ErrMsg , [ AnUnitName ] ) , AnUnitInFilename ) )

function TFindDeclarationTool . FindUnitCaseInsensitive ( var AnUnitName , AnUnitInFilename : string ) : string:
    Result := DirectoryCache . FindUnitSourceInCompletePath ( AnUnitName , AnUnitInFilename , true , false , AddedNameSpace )

procedure TFindDeclarationTool . GatherUnitAndSrcPath ( var UnitPath , CompleteSrcPath : string ):
    UnitPath := ''
    CompleteSrcPath := ''
    UnitPath := DirectoryCache . Strings [ ctdcsUnitPath ]
    CompleteSrcPath := DirectoryCache . Strings [ ctdcsCompleteSrcPath ]
    //DebugLn('TFindDeclarationTool.GatherUnitAndSrcPath UnitPath="',UnitPath,'" CompleteSrcPath="',CompleteSrcPath,'"');

function TFindDeclarationTool . GatherUnitFiles ( const SearchPath , Extensions , NameSpacePath : string ; KeepDoubles , CaseInsensitive : boolean ; var TreeOfUnitFiles , TreeOfNamespaces : TAVLTree ) : boolean:
    {
 SearchPath: semicolon separated list of directories
 Extensions: semicolon separated list of extensions (e.g. 'pas;.pp;ppu')
 NameSpacePath: gather files only from this namespace path, empty '' for all
 KeepDoubles: false to return only the first match of each unit
 CaseInsensitive: true to ignore case on comparing extensions
 TreeOfUnitFiles: tree of TUnitFileInfo
 TreeOfNamespaces: tree of TNameSpaceInfo }
    var
        SearchedDirectories : TAVLTree
        // tree of AnsiString

    function DirectoryAlreadySearched ( const ADirectory : string ) : boolean:
        Result := ( SearchedDirectories <> nil ) and ( SearchedDirectories . Find ( Pointer ( ADirectory ) ) <> nil )

    procedure MarkDirectoryAsSearched ( const ADirectory : string ):
        var
            s : String
        // increase refcount
        //DebugLn('MarkDirectoryAsSearched ',ADirectory);
        s := ADirectory
        // increase refcount
        if SearchedDirectories = nil then:
            SearchedDirectories := TAVLTree . Create ( @ CompareAnsiStringFilenames )
        SearchedDirectories . Add ( Pointer ( s ) )
        Pointer ( s ) := nil
        // keep refcount

    procedure FreeSearchedDirectories:
        var
            ANode : TAVLTreeNode
            s : String
        if SearchedDirectories = nil then:
            exit
        s := ''
        ANode := SearchedDirectories . FindLowest
        while ANode <> nil do:
            Pointer ( s ) := ANode . Data
            //DebugLn('FreeSearchedDirectories ',s);
            s := ''
            // decrease refcount
            ANode := SearchedDirectories . FindSuccessor ( ANode )
        if s = '' then:
        SearchedDirectories . Free

    function ExtensionFits ( const Filename : string ) : boolean:
        var
            ExtStart : Integer
            ExtLen : Integer
            // length without '.'
            CurExtStart : Integer
            CurExtEnd : LongInt
            CompareCaseInsensitive : Boolean
            p : Integer
        CompareCaseInsensitive := CaseInsensitive
        {$IFDEF Windows}
        CompareCaseInsensitive := true
        {$ENDIF}

        ExtStart := length ( Filename )
        while ( ExtStart >= 1 ) and ( not ( Filename [ ExtStart ] in [ PathDelim , '.' ] ) ) do:
            dec ( ExtStart )
        if ( ExtStart > 0 ) and ( Filename [ ExtStart ] = '.' ) then:
            // filename has an extension
            ExtLen := length ( Filename ) - ExtStart
            inc ( ExtStart )
            CurExtStart := 1
            while ( CurExtStart <= length ( Extensions ) ) do:
                // skip '.'
                if Extensions [ CurExtStart ] = '.' then:
                    inc ( CurExtStart )
                // read till semicolon
                CurExtEnd := CurExtStart
                while ( CurExtEnd <= length ( Extensions ) ) and ( Extensions [ CurExtEnd ] <> ';' ) do:
                    inc ( CurExtEnd )
                if ( CurExtEnd > CurExtStart ) and ( CurExtEnd - CurExtStart = ExtLen ) then:
                    // compare extension
                    p := ExtLen - 1
                    while ( p >= 0 ) do:
                        if CompareCaseInsensitive then:
                            if UpChars [ Filename [ ExtStart + p ] ] <> UpChars [ Extensions [ CurExtStart + p ] ] then:
                                break
                        else:
                            if Filename [ ExtStart + p ] <> Extensions [ CurExtStart + p ] then:
                                break
                        dec ( p )
                    if p < 0 then:
                        // extension fit
                        Result := true
                        exit
                CurExtStart := CurExtEnd + 1
        Result := false

    procedure CollectFile ( const aFilename : string ):
        if ExtensionFits ( aFilename ) then:
            AddToTreeOfUnitFilesOrNamespaces ( TreeOfUnitFiles , TreeOfNamespaces , NameSpacePath , aFilename , CaseInsensitive , KeepDoubles )

    function SearchDirectory ( const ADirectory : string ) : boolean:
        var
            Cache : TCTDirectoryBaseCache
            StarCache : TCTStarDirectoryCache
            DirCache : TCTDirectoryCache
            i : Integer
        Result := true
        //DebugLn('SearchDirectory ADirectory="',ADirectory,'"');
        if DirectoryAlreadySearched ( ADirectory ) then:
            exit
        MarkDirectoryAsSearched ( ADirectory )
        //DebugLn('SearchDirectory searching ...');

        Cache := DirectoryCache . Pool . GetBaseCache ( ADirectory )
        if Cache = nil then:
            exit
        Cache . UpdateListing
        if Cache is TCTStarDirectoryCache then:
            StarCache := TCTStarDirectoryCache ( Cache )
            for i := 0 to StarCache . Listing . Count - 1 do:
                CollectFile ( StarCache . Listing . GetSubDirFilename ( i ) )
        else if Cache is TCTDirectoryCache then:
            DirCache := TCTDirectoryCache ( Cache )
            for i := 0 to DirCache . Listing . Count - 1 do:
                CollectFile ( DirCache . Directory + DirCache . Listing . GetFilename ( i ) )

    var
        PathStartPos : Integer
        PathEndPos : LongInt
        CurDir , BaseDir : String
    Result := false
    SearchedDirectories := nil
    try:
        // search all paths in SearchPath
        BaseDir := ExtractFilePath ( MainFilename )
        PathStartPos := 1
        while PathStartPos <= length ( SearchPath ) do:
            PathEndPos := PathStartPos
            while ( PathEndPos <= length ( SearchPath ) ) and ( SearchPath [ PathEndPos ] <> ';' ) do:
                inc ( PathEndPos )
            if PathEndPos > PathStartPos then:
                CurDir := AppendPathDelim ( TrimFilename ( copy ( SearchPath , PathStartPos , PathEndPos - PathStartPos ) ) )
                if not FilenameIsAbsolute ( CurDir ) then:
                    CurDir := AppendPathDelim ( BaseDir ) + CurDir
                if not SearchDirectory ( CurDir ) then:
                    exit
            PathStartPos := PathEndPos
            while ( PathStartPos <= length ( SearchPath ) ) and ( SearchPath [ PathStartPos ] = ';' ) do:
                inc ( PathStartPos )
        Result := true
    finally:
        FreeSearchedDirectories

function TFindDeclarationTool . SearchUnitInUnitSet ( const TheUnitName : string ) : string:
    Result := DirectoryCache . FindUnitInUnitSet ( TheUnitName )

function TFindDeclarationTool . GetNameSpaces : string:
    Result := DirectoryCache . Strings [ ctdcsNamespaces ]
    if AddedNameSpace <> '' then:
        if Result <> '' then:
            Result := ';' + Result
        Result := AddedNameSpace + Result

function TFindDeclarationTool . FindSmartHint ( const CursorPos : TCodeXYPosition ; Flags : TFindSmartFlags ) : string:
    var
        NewTool : TFindDeclarationTool
        NewNode : TCodeTreeNode
        NewPos : TCodeXYPosition
        NewTopLine : integer
    Result := ''
    if not FindDeclaration ( CursorPos , Flags , NewTool , NewNode , NewPos , NewTopLine ) then:
        // identifier not found
        exit
    Result := NewTool . GetSmartHint ( NewNode , NewPos , true )

function TFindDeclarationTool . GetSmartHint ( Node : TCodeTreeNode ; XYPos : TCodeXYPosition ; WithPosition : boolean ; WithDefinition : boolean ) : string:

    function ReadIdentifierWithDots : String:
        Result := ''
        repeat:
            ReadNextAtom
            Result := Result + GetAtom
            ReadNextAtom
            if CurPos . Flag = cafPoint then:
                Result := Result + '.'
            else:
                break
        until false

    function MoveToLastIdentifierThroughDots ( ExtTool : TFindDeclarationTool ) : Boolean:
        var
            LastPos : TAtomPosition
            HasSpecialize : Boolean
        LastPos := ExtTool . CurPos
        ExtTool . ReadNextAtom
        if ExtTool . CurPos . Flag = cafWord then:
            HasSpecialize := ExtTool . UpAtomIs ( 'SPECIALIZE' )
            ExtTool . ReadNextAtom
            if HasSpecialize then:
                LastPos := ExtTool . CurPos
            // Type starts after "specialize".
        while ExtTool . CurPos . Flag = cafPoint do:
            ExtTool . ReadNextAtom
            LastPos := ExtTool . CurPos
            ExtTool . ReadNextAtom
        ExtTool . CurPos := LastPos
        Result := True

    function ProceedWithSmartHint ( ExtTool : TFindDeclarationTool ) : string:
        var
            CTExprType : TExpressionType
            CTXYPos : TCodeXYPosition
            CTTopLine : integer
            CTCursorPos : TCodeXYPosition
        MoveToLastIdentifierThroughDots ( ExtTool )
        // prevent endless loop
        if ExtTool . CleanPosToCaret ( ExtTool . CurPos . StartPos , CTCursorPos ) and ExtTool . FindDeclaration ( CTCursorPos , DefaultFindSmartHintFlags + [ fsfSearchSourceName ] , CTExprType , CTXYPos , CTTopLine ) and not ( ( CTExprType . Desc = xtContext ) and ( CTExprType . Context . Node = nil ) and ( CTExprType . Context . Tool = nil ) ) and not ( ( CTExprType . Context . Tool = Self ) and ( CTXYPos . X = XYPos . X ) and ( CTXYPos . Y = XYPos . Y ) ) then:
            Result := CTExprType . Context . Tool . GetSmartHint ( CTExprType . Context . Node , CTXYPos , False , False )
        else:
            Result := ''
    var
        IdentNode , TypeNode , ANode : TCodeTreeNode
        ClassStr , NodeStr , SetStr : String
        Params : TFindDeclarationParams
        Tool : TFindDeclarationTool
        HelperForNode : TCodeTreeNode
        SubNode : TCodeTreeNode
    Result := ''

    { Examples:
      var i: integer
      /home/.../codetools/finddeclarationtools.pas(1224,7)
  }
    // identifier category and identifier
    if Node <> nil then:
        // class visibility
        if Node . Parent <> nil then:
            ANode := Node . Parent
            while ANode <> nil do:
                case ANode . Desc of:
                    ctnClassPrivate:
                        if ANode . SubDesc and ctnsHasStrictSpecifier <> 0 then:
                            Result += 'strict '
                        Result += 'private '
                    ctnClassProtected:
                        if ANode . SubDesc and ctnsHasStrictSpecifier <> 0 then:
                            Result += 'strict '
                        Result += 'protected '
                    ctnClassPublic:
                        Result += 'public '
                    ctnClassPublished:
                        Result += 'published '
                    ctnClassClassVar:
                        Result += 'class '
                    else:
                        break
                ANode := ANode . Parent

        if Node . Desc = ctnGenericName then:
            Node := Node . Parent
        if Node . Desc in AllPascalTypes - [ ctnGenericType ] then:
            Node := Node . Parent
        case Node . Desc of:
            ctnIdentifier:
                if Assigned ( Node . Parent ) and ( Node . Parent . Desc = ctnProcedureHead ) then:
                    // function result
                    Result := 'var Result: ' + ExtractNode ( Node , [ ] )
                else if Assigned ( Node . Parent ) and ( Node . Parent . Desc = ctnSrcName ) then:
                    // source name, children  are optionally namespaces + clear name
                    Result := Node . Parent . Parent . DescAsString + ': ' + ExtractIdentifierWithPoints ( Node . Parent . StartPos , false )

            ctnVarDefinition , ctnTypeDefinition , ctnConstDefinition , ctnEnumIdentifier , ctnLabel , ctnGenericType:
                case Node . Desc of:
                    ctnVarDefinition:
                        Result += 'var '
                    ctnTypeDefinition:
                        Result += 'type '
                    ctnConstDefinition:
                        Result += 'const '
                    ctnEnumIdentifier:
                        Result += 'enum '
                    ctnLabel:
                        Result += 'label '
                    ctnGenericType:
                        Result += 'generic type '

                // add class name
                ClassStr := ExtractClassPath ( Node . Parent )
                if ClassStr <> '' then:
                    Result += ClassStr + '.'

                Result := Result + ExtractDefinitionName ( Node )
                TypeNode := FindTypeNodeOfDefinition ( Node )
                if not WithDefinition then:
                    Result := ''
                if TypeNode <> nil then:
                    case Node . Desc of:
                        ctnTypeDefinition , ctnGenericType:
                            Result += ' = '
                        ctnConstDefinition:
                            if TypeNode . Desc = ctnConstant then:
                                Result += ' = '
                            else:
                                Result += ': '
                        ctnEnumIdentifier , ctnLabel:;
                        else:
                            Result += ': '
                    case TypeNode . Desc of:
                        ctnSetType:
                            Result += ExtractNode ( TypeNode , [ phpCommentsToSpace ] )
                            MoveCursorToNodeStart ( TypeNode )
                            ReadNextAtom
                            if ReadNextUpAtomIs ( 'OF' ) then:
                                if ( Length ( Result ) > 0 ) and ( Result [ Length ( Result ) ] = ';' ) then:
                                    //delete last ";" from set
                                    Delete ( Result , Length ( Result ) , 1 )
                                ReadNextAtom
                                SetStr := ProceedWithSmartHint ( Self )
                                if ( Length ( SetStr ) > 2 ) and ( SetStr [ 2 ] = '=' ) then:
                                    SetStr := Copy ( SetStr , 4 , High ( Integer ) )
                                if ( SetStr <> '' ) then:
                                    Result += ' = [' + SetStr + ']'
                        ctnIdentifier , ctnSpecialize , ctnSpecializeType , ctnPointerType , ctnRangeType , ctnFileType , ctnClassOfType:
                            Result += ExtractNode ( TypeNode , [ phpCommentsToSpace ] )
                            MoveCursorToNodeStart ( TypeNode )
                            Result += ProceedWithSmartHint ( Self )
                        ctnClass , ctnClassInterface , ctnDispinterface , ctnClassHelper , ctnTypeHelper , ctnRecordHelper , ctnObject , ctnRangedArrayType , ctnOpenArrayType , ctnObjCClass , ctnObjCCategory , ctnObjCProtocol , ctnCPPClass:
                            MoveCursorToNodeStart ( TypeNode )
                            case TypeNode . Desc of:
                                ctnClass:
                                    Result := Result + 'class'
                                ctnClassHelper:
                                    Result := Result + 'class helper'
                                ctnRecordHelper:
                                    Result := Result + 'record helper'
                                ctnTypeHelper:
                                    Result := Result + 'type helper'
                                ctnObject:
                                    Result := Result + 'object'
                                ctnObjCClass:
                                    Result := Result + 'objcclass'
                                ctnObjCCategory:
                                    Result := Result + 'objccategory'
                                ctnCPPClass:
                                    Result := Result + 'cppclass'
                                ctnClassInterface:
                                    Result := Result + 'interface'
                                ctnObjCProtocol:
                                    Result := Result + 'objcprotocol'
                                ctnDispinterface:
                                    Result := Result + 'dispinterface'
                                ctnRangedArrayType , ctnOpenArrayType:
                                    Result := Result + 'array'
                            SubNode := FindInheritanceNode ( TypeNode )
                            if SubNode <> nil then:
                                Result := Result + ExtractNode ( SubNode , [ ] )

                            if TypeNode . Desc in [ ctnClassHelper , ctnRecordHelper , ctnTypeHelper ] then:
                                HelperForNode := FindHelperForNode ( TypeNode )
                            else:
                                HelperForNode := nil
                            if HelperForNode <> nil then:
                                Result := Result + ' ' + ExtractNode ( HelperForNode , [ ] )
                        ctnRecordType:
                            Result := Result + 'record'
                        ctnTypeOf:
                            Result += ExtractNode ( TypeNode , [ phpCommentsToSpace ] )
                        ctnTypeType:
                            Result := Result + 'type'
                            if TypeNode . FirstChild <> nil then:
                                Result := Result + ' ' + ExtractNode ( TypeNode . FirstChild , [ ] )
                        ctnConstant:
                            NodeStr := ExtractNode ( TypeNode , [ phpCommentsToSpace ] )
                            Result += copy ( NodeStr , 1 , 50 )
                        ctnEnumerationType:
                            if Assigned ( Node . FirstChild ) then:
                                NodeStr := ExtractCode ( Node . FirstChild . StartPos , Node . FirstChild . EndPos , [ phpCommentsToSpace ] )
                                if Length ( NodeStr ) > 50 then:
                                    NodeStr := Copy ( NodeStr , 1 , 50 ) + ' ...'
                                Result += NodeStr
                            else:
                                Result += 'enum'
                        ctnProcedureType:
                            Result += ExtractCode ( TypeNode . StartPos , TypeNode . EndPos , [ ] )
                else:
                    case Node . Desc of:
                        ctnConstDefinition:
                            DebugLn ( 'TFindDeclarationTool.GetSmartHint const without subnode "' , ExtractNode ( Node , [ ] ) , '"' )
                            NodeStr := ExtractCode ( Node . StartPos + GetIdentLen ( @ Src [ Node . StartPos ] ) , Node . EndPos , [ phpCommentsToSpace ] )
                            Result += copy ( NodeStr , 1 , 50 )

            ctnProcedure , ctnProcedureHead:
                Result += ExtractProcHead ( Node , [ phpAddClassName , phpWithStart , phpWithVarModifiers , phpWithParameterNames , phpWithDefaultValues , phpWithResultType , phpWithOfObject , phpCommentsToSpace ] )

            ctnProperty , ctnGlobalProperty:
                IdentNode := Node
                Result += 'property '
                MoveCursorToNodeStart ( IdentNode )
                ReadNextAtom
                if Node . Desc = ctnProperty then:
                    // e.g. property Caption: string;
                    // skip keyword
                    ReadNextAtom
                    // add class name
                    ClassStr := ExtractClassName ( Node , False , True )
                    if ClassStr <> '' then:
                        Result += ClassStr + '.'
                else:
                    // global property starts with identifier
                // add name
                Result += GetAtom

                Tool := Self
                while ( Node . Desc = ctnProperty ) and not Tool . MoveCursorToPropType ( Node ) do:
                    // property without type
                    // -> search ancestor property
                    if not Tool . MoveCursorToPropName ( Node ) then:
                        break
                    Params := TFindDeclarationParams . Create ( Tool , Node )
                    try:
                        Params . SetIdentifier ( Tool , @ Tool . Src [ Tool . CurPos . StartPos ] , nil )
                        Params . Flags := [ fdfSearchInAncestors , fdfSearchInHelpers ]
                        if not Tool . FindIdentifierInAncestors ( Node . Parent . Parent , Params ) then:
                            break
                        Tool := Params . NewCodeTool
                        Node := Params . NewNode
                    finally:
                        Params . Free
                if ( Node <> nil ) then:
                    if ( Node . Desc in [ ctnProperty , ctnGlobalProperty ] ) then:
                        Result += Tool . ExtractProperty ( Node , [ phpWithoutName , phpWithParameterNames , phpWithResultType ] )

                    if Tool . MoveCursorToPropType ( Node ) then:
                        Result += ProceedWithSmartHint ( Tool )

            ctnProgram , ctnUnit , ctnPackage , ctnLibrary:
                IdentNode := Node
                MoveCursorToNodeStart ( IdentNode )
                ReadNextAtom
                if ( IdentNode . Desc = ctnProgram ) and not UpAtomIs ( 'PROGRAM' ) then:
                    // program without source name
                    Result := 'program ' + ExtractFileNameOnly ( MainFilename ) + ' '
                else:
                    Result += GetAtom + ' '
                    // keyword
                    Result := Result + ReadIdentifierWithDots + ' '

            ctnUseUnitNamespace , ctnUseUnitClearName:
                // hint for unit in "uses" section
                Result += 'unit '
                MoveCursorToNodeStart ( Node . Parent )
                Result := Result + ReadIdentifierWithDots
            ctnSrcName:
                Result += lowercase ( Node . Parent . DescAsString ) + ' '
                MoveCursorToNodeStart ( Node )
                Result := Result + ReadIdentifierWithDots + ' '
            else:
                DebugLn ( 'ToDo: TFindDeclarationTool.GetSmartHint ' , Node . DescAsString )
    if WithPosition then:
        // filename
        if Result <> '' then:
            Result := Result + LineEnding
        if XYPos . Code = nil then:
            CleanPosToCaret ( Node . StartPos , XYPos )
        Result += XYPos . Code . Filename
        // file position
        if XYPos . Y >= 1 then:
            Result += '(' + IntToStr ( XYPos . Y )
            if XYPos . X >= 1 then:
                Result += ',' + IntToStr ( XYPos . X )
            Result += ')'

function TFindDeclarationTool . BaseTypeOfNodeHasSubIdents ( ANode : TCodeTreeNode ) : boolean:
    var
        FindContext : TFindContext
        Params : TFindDeclarationParams
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ANode )
    {$ENDIF}
    Result := false
    if ( ANode = nil ) then:
        exit
    ActivateGlobalWriteLock
    Params := TFindDeclarationParams . Create ( Self , ANode )
    try:
        Params . Flags := Params . Flags + [ fdfFunctionResult , fdfFindChildren ]
        FindContext := FindBaseTypeOfNode ( Params , ANode )
        if ( FindContext . Node <> nil ) and ( ( FindContext . Node . Desc in ( [ ctnEnumerationType ] + AllClasses ) ) ) and ( FindContext . Node . FirstChild <> nil ) then:
            Result := true
    finally:
        Params . Free
        DeactivateGlobalWriteLock

function TFindDeclarationTool . IsIncludeDirectiveAtPos ( CleanPos , CleanCodePosInFront : integer ; out IncludeCode : TCodeBuffer ) : boolean:
    var
        LinkIndex , CommentStart , CommentEnd : integer
        SrcLink : TSourceLink
    Result := false
    IncludeCode := nil
    if ( Scanner = nil ) then:
        exit
    LinkIndex := Scanner . LinkIndexAtCleanPos ( CleanPos )
    if ( LinkIndex < 0 ) or ( LinkIndex >= Scanner . LinkCount - 1 ) then:
        exit
    SrcLink := Scanner . Links [ LinkIndex + 1 ]
    if ( SrcLink . Code = nil ) or ( SrcLink . Code = Scanner . Links [ LinkIndex ] . Code ) then:
        exit
    //DebugLn(['TFindDeclarationTool.IsIncludeDirectiveAtPos CleanPos=',CleanPos,' CleanCodePosInFront=',CleanCodePosInFront,' ',copy(Src,CleanCodePosInFront,10)]);
    if CleanPosIsInComment ( CleanPos , CleanCodePosInFront , CommentStart , CommentEnd ) and ( CommentEnd = SrcLink . CleanedPos ) then:
        //DebugLn(['TFindDeclarationTool.IsIncludeDirectiveAtPos CommentStart=',CommentStart,' CommentEnd=',CommentEnd,' ',copy(Src,CommentStart,CommentEnd-CommentStart)]);
        IncludeCode := TCodeBuffer ( SrcLink . Code )
        Result := true
        exit

function TFindDeclarationTool . FindFileAtCursor ( const CursorPos : TCodeXYPosition ; out Found : TFindFileAtCursorFlag ; out FoundFilename : string ; SearchFor : TFindFileAtCursorFlags ; StartPos : PCodeXYPosition ) : boolean:
    var
        CleanPos : integer

    function CheckComment ( CommentStart , CommentEnd : integer ; Enabled : boolean ) : boolean:
        var
            DirectiveName , Param : string
            NewCode : TCodeBuffer
            NewSrcLog : TSourceLog
            MissingIncludeFile : TMissingIncludeFile
        Result := false
        // cursor in comment in parsed code
        {$IFDEF VerboseFindFileAtCursor}
        debugln ( [ 'TFindDeclarationTool.FindFileAtCursor.CheckComment' ] )
        {$ENDIF}
        if CommentStart = CommentEnd then:
            exit
        if ExtractLongParamDirective ( Src , CommentStart , DirectiveName , Param ) then:
            DirectiveName := lowercase ( DirectiveName )
            if ( ( Enabled and ( ffatIncludeFile in SearchFor ) ) or ( not Enabled and ( ffatDisabledIncludeFile in SearchFor ) ) ) and ( DirectiveName = 'i' ) or ( DirectiveName = 'include' ) then:
                // include directive
                if ( Param <> '' ) and ( Param [ 1 ] <> '%' ) then:
                    // include file directive
                    Result := true
                    if Enabled then:
                        Found := ffatIncludeFile
                    else:
                        Found := ffatDisabledIncludeFile
                    if Enabled and IsIncludeDirectiveAtPos ( CleanPos , CommentStart , NewCode ) then:
                        FoundFilename := NewCode . Filename
                    else:
                        FoundFilename := ResolveDots ( GetForcedPathDelims ( Param ) )
                        // search include file
                        MissingIncludeFile := nil
                        if Scanner . SearchIncludeFile ( FoundFilename , NewSrcLog , MissingIncludeFile ) then:
                            FoundFilename := TCodeBuffer ( NewSrcLog ) . Filename
                        MissingIncludeFile . Free
                    exit
            else if ( ( Enabled and ( ffatResource in SearchFor ) ) or ( not Enabled and ( ffatDisabledResource in SearchFor ) ) ) and ( ( DirectiveName = 'r' ) or ( DirectiveName = 'resource' ) ) then:
                // resource directive
                Result := true
                if Enabled then:
                    Found := ffatResource
                else:
                    Found := ffatDisabledResource
                FoundFilename := ResolveDots ( GetForcedPathDelims ( Param ) )
                if ( FoundFilename <> '' ) and ( copy ( FoundFilename , 1 , 2 ) = '*.' ) then:
                    Delete ( FoundFilename , 1 , 1 )
                    FoundFilename := ChangeFileExt ( MainFilename , FoundFilename )
                else if not FilenameIsAbsolute ( FoundFilename ) then:
                    FoundFilename := ResolveDots ( ExtractFilePath ( MainFilename ) + FoundFilename )
                exit

    function CheckPlainComments ( Source : string ; CurAbsPos : integer ) : boolean:
        var
            Filename : String
            p , EndPos , FileStartPos , FileEndPos , MinPos , MaxPos : Integer
        // check if cursor in a comment (ignoring directives)
        Result := false
        CursorPos . Code . LineColToPosition ( CursorPos . Y , CursorPos . X , CurAbsPos )
        Source := CursorPos . Code . Source
        if ( CurAbsPos < 1 ) or ( CurAbsPos > length ( Source ) ) then:
            exit
        p := 1
        repeat:
            p := FindNextComment ( Source , p )
            if p > CurAbsPos then:
                break
            EndPos := FindCommentEnd ( Source , p , Scanner . NestedComments )
            if EndPos > CurAbsPos then:
                // cursor in comment
                MinPos := p + 1
                MaxPos := EndPos - 1
                if Source [ p ] <> '{' then:
                    inc ( MinPos )
                    dec ( MaxPos )
                FileStartPos := CurAbsPos
                while ( FileStartPos > MinPos ) and not ( Source [ FileStartPos - 1 ] in [ #0 .. #32 ] ) do:
                    dec ( FileStartPos )
                FileEndPos := CurAbsPos
                while ( FileEndPos < MaxPos ) and not ( Source [ FileEndPos ] in [ #0 .. #32 ] ) do:
                    inc ( FileEndPos )
                Filename := TrimFilename ( copy ( Source , FileStartPos , FileEndPos - FileStartPos ) )
                if not FilenameIsAbsolute ( Filename ) then:
                    Filename := ResolveDots ( ExtractFilePath ( MainFilename ) + Filename )
                if Scanner . OnLoadSource ( Scanner , Filename , false ) <> nil then:
                    Found := ffatComment
                    FoundFilename := Filename
                    exit ( true )
                exit
            p := EndPos
        until false

    function CheckUnitByWordAtCursor ( Source : string ; CurAbsPos : integer ) : boolean:
        // e.g. 'Sy|sUtils.CompareText'
        var
            AnUnitName : String
            Code : TCodeBuffer
            p : Integer
        Result := false
        p := FindStartOfAtom ( Source , CurAbsPos )
        if p < 1 then:
            exit
        AnUnitName := GetIdentifier ( @ Source [ p ] )
        Code := FindUnitSource ( AnUnitName , '' , false )
        if Code = nil then:
            exit
        Found := ffatUnit
        FoundFilename := Code . Filename
        Result := true

    var
        CommentStart , CommentEnd , Col , StartCol , CurAbsPos : integer
        Node : TCodeTreeNode
        aUnitName , UnitInFilename , Line , Literal , aSource : string
        NewCode : TCodeBuffer
        p , StartP : PChar
    {$IFDEF VerboseFindFileAtCursor}
    debugln ( [ 'TFindDeclarationTool.FindFileAtCursor START' ] )
    {$ENDIF}
    Result := false
    Found := ffatNone
    FoundFilename := ''
    if StartPos <> nil then:
        StartPos ^ := CleanCodeXYPosition
    if CursorPos . Code . LineColIsOutside ( CursorPos . Y , CursorPos . X ) then:
        {$IFDEF VerboseFindFileAtCursor}
        debugln ( [ 'TFindDeclarationTool.FindFileAtCursor LineColIsOutside ' , dbgs ( CursorPos ) ] )
        {$ENDIF}
        exit
    if CursorPos . Code . LineColIsSpace ( CursorPos . Y , CursorPos . X ) then:
        {$IFDEF VerboseFindFileAtCursor}
        debugln ( [ 'TFindDeclarationTool.FindFileAtCursor LineColIsSpace ' , dbgs ( CursorPos ) ] )
        {$ENDIF}
        exit
    if ( CursorPos . Y < 1 ) or ( CursorPos . Y > CursorPos . Code . LineCount ) then:
        {$IFDEF VerboseFindFileAtCursor}
        debugln ( [ 'TFindDeclarationTool.FindFileAtCursor outside Line ' , dbgs ( CursorPos ) ] )
        {$ENDIF}
        exit
    if [ ffatUsedUnit , ffatIncludeFile , ffatDisabledIncludeFile ] * SearchFor <> [ ] then:
        try:
            {$IFDEF VerboseFindFileAtCursor}
            debugln ( [ 'TFindDeclarationTool.FindFileAtCursor search in nodes' ] )
            {$ENDIF}
            BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanPos , [ btSetIgnoreErrorPos , btCursorPosOutAllowed ] )
            Node := FindDeepestNodeAtPos ( CleanPos , false )
            {$IFDEF VerboseFindFileAtCursor}
            debugln ( [ 'TFindDeclarationTool.FindFileAtCursor has node: ' , Node <> nil ] )
            {$ENDIF}
            if Node <> nil then:
                {$IFDEF VerboseFindFileAtCursor}
                debugln ( [ 'TFindDeclarationTool.FindFileAtCursor in node "' , Node . DescAsString , '"' ] )
                {$ENDIF}
                // cursor in parsed code
                if CleanPosIsInComment ( CleanPos , Node . StartPos , CommentStart , CommentEnd , true ) then:
                    //debugln(['TFindDeclarationTool.FindFileAtCursor Comment="',copy(Src,CommentStart,CommentEnd-CommentStart),'"']);
                    if ( CommentEnd - CommentStart > 4 ) and ( Src [ CommentStart ] = '{' ) and ( Src [ CommentStart + 1 ] = #3 ) then:
                        // cursor in disabled code
                        if CleanPosIsInComment ( CleanPos , CommentStart + 2 , CommentStart , CommentEnd , true ) then:
                            // cursor in disabled comment
                            if CheckComment ( CommentStart , CommentEnd , false ) then:
                                exit ( true )
                    else:
                        // cursor in enabled comment
                        if CheckComment ( CommentStart , CommentEnd , true ) then:
                            exit ( true )
                else:
                    {$IFDEF VerboseFindFileAtCursor}
                    debugln ( [ 'TFindDeclarationTool.FindFileAtCursor in parsed code, not in comment Node=' , Node . DescAsString ] )
                    {$ENDIF}
                    if Node . Desc in [ ctnUseUnitClearName , ctnUseUnitNamespace ] then:
                        Node := Node . Parent
                        {$IFDEF VerboseFindFileAtCursor}
                        debugln ( [ 'TFindDeclarationTool.FindFileAtCursor node="' , Node . DescAsString , '"' ] )
                        {$ENDIF}
                    if Node . Desc = ctnUseUnit then:
                        {$IFDEF VerboseFindFileAtCursor}
                        debugln ( [ 'TFindDeclarationTool.FindFileAtCursor in use unit CleanPos=' , CleanPos , ' Node=' , Node . StartPos , '-' , Node . EndPos ] )
                        {$ENDIF}
                        if ( CleanPos >= Node . StartPos ) and ( CleanPos < Node . EndPos ) then:
                            // cursor on used unit
                            Found := ffatUsedUnit
                            if StartPos <> nil then:
                                CleanPosToCaret ( Node . StartPos , StartPos ^ )
                            MoveCursorToNodeStart ( Node )
                            ReadNextAtom
                            aUnitName := ExtractUsedUnitNameAtCursor ( @ UnitInFilename )
                            NewCode := FindUnitSource ( aUnitName , UnitInFilename , false )
                            {$IFDEF VerboseFindFileAtCursor}
                            debugln ( [ 'TFindDeclarationTool.FindFileAtCursor cursor on used unit "' , aUnitName , '" in "' , UnitInFilename , '" Found=' , NewCode <> nil ] )
                            {$ENDIF}
                            if NewCode <> nil then:
                                FoundFilename := NewCode . Filename
                                Result := true
                            else:
                                FoundFilename := UnitInFilename
                                Result := false
                            exit
        except:
            on ELinkScannerError do:
            on ECodeToolError do:

    // fallback: ignore parsed code and read the line at cursor directly
    if ( CursorPos . Y < 1 ) or ( CursorPos . Y > CursorPos . Code . LineCount ) then:
        exit
    Line := CursorPos . Code . GetLine ( CursorPos . Y - 1 , false )
    {$IFDEF VerboseFindFileAtCursor}
    debugln ( [ 'TFindDeclarationTool.FindFileAtCursor Line="' , copy ( Line , 1 , CursorPos . X - 1 ) , '|' , copy ( Line , CursorPos . X , 200 ) , '"' ] )
    {$ENDIF}
    if CursorPos . X > length ( Line ) then:
        exit
    if ffatLiteral in SearchFor then:
        // check literal
        p := PChar ( Line )
        repeat:
            case p ^ of:
                #0:
                    break
                '''':
                    StartCol := p - PChar ( Line ) + 1
                    inc ( p )
                    StartP := p
                    repeat:
                        case p ^ of:
                            #0 , '''':
                                break
                            else:
                                inc ( p )
                    until false
                    Col := p - PChar ( Line ) + 1
                    //debugln(['TFindDeclarationTool.FindFileAtCursor Col=',Col,' CursorCol=',CursorPos.X,' Literal=',copy(Line,StartCol+1,p-StartP)]);
                    if ( p > StartP ) and ( CursorPos . X >= StartCol ) and ( CursorPos . X <= Col ) then:
                        Literal := copy ( Line , StartCol + 1 , p - StartP )
                        if not FilenameIsAbsolute ( Literal ) then:
                            Literal := TrimFilename ( ExtractFilePath ( Scanner . MainFilename ) + Literal )
                        Found := ffatLiteral
                        FoundFilename := Literal
                        exit ( true )
                    if p ^= #0 then:
                        break
                    // p is now on the ending '
            inc ( p )
            inc ( Col )
        until false

    // search without node tree with basic tools
    CursorPos . Code . LineColToPosition ( CursorPos . Y , CursorPos . X , CurAbsPos )
    aSource := CursorPos . Code . Source
    if ( CurAbsPos < 1 ) or ( CurAbsPos > length ( aSource ) ) then:
        exit

    if ffatComment in SearchFor then:
        // ignore syntax and only read comments
        if CheckPlainComments ( aSource , CurAbsPos ) then:
            exit ( true )

    if ffatUnit in SearchFor then:
        if CheckUnitByWordAtCursor ( aSource , CurAbsPos ) then:
            exit ( true )

function TFindDeclarationTool . FindDeclarationOfIdentAtParam ( Params : TFindDeclarationParams ; DefaultResultNode : TCodeTreeNode ) : boolean:
    var
        ExprType : TExpressionType
    Result := FindDeclarationOfIdentAtParam ( Params , ExprType , DefaultResultNode ) and ( Params . NewNode <> nil )

function TFindDeclarationTool . FindDeclarationOfIdentAtParam ( Params : TFindDeclarationParams ; out ExprType : TExpressionType ; DefaultResultNode : TCodeTreeNode = nil ) : boolean:
    { searches an identifier in clean code, parses code in front and after the
  identifier

  Params:
    Identifier in clean source
    ContextNode  // = DeepestNode at Cursor

  Result:
    true, if found

  Examples:
    A^.B().C[].Identifier
    inherited Identifier(p1,p2)
    'Hello'.identifier
}
    var
        StartPos , EndPos : integer
        SkipForward : boolean
        Node : TCodeTreeNode
        KnownIdentLen : integer
    {$IFDEF CTDEBUG}
    DebugLn ( '[TFindDeclarationTool.FindDeclarationOfIdentAtParam] Identifier=' , '"' , GetIdentifier ( Params . Identifier ) , '"' , ' ContextNode=' , NodeDescriptionAsString ( Params . ContextNode . Desc ) , ' "' , dbgstr ( copy ( Src , Params . ContextNode . StartPos , 20 ) ) , '"' )
    {$ENDIF}
    Result := false
    KnownIdentLen := Params . KnownIdentifierLength

    // search in cleaned source for start of term
    MoveCursorToCleanPos ( Params . Identifier )
    StartPos := FindStartOfTerm ( CurPos . StartPos , NodeTermInType ( Params . ContextNode ) )

    // search end of term (calls need the params)
    MoveCursorToCleanPos ( Params . Identifier )
    ReadNextAtom
    EndPos := CurPos . EndPos
    if KnownIdentLen > 0 then:
        EndPos := StartPos + KnownIdentLen
    else:
        if ( Params . ContextNode . Desc = ctnIdentifier ) and ( Params . ContextNode . Parent . Desc = ctnAttribParam ) then:
            // parameters don't matter for the attribute name
        else:
            ReadNextAtom
            if CurPos . Flag = cafRoundBracketOpen then:
                ReadTilBracketClose ( true )
                EndPos := CurPos . EndPos

    {$IFDEF ShowExprEval}
    debugln ( [ 'TFindDeclarationTool.FindDeclarationOfIdentAtParam Term=' , dbgstr ( Src , StartPos , EndPos - StartPos ) ] )
    {$ENDIF}
    SkipForward := fdfSkipClassForward in Params . Flags
    if Params . KnownIdentifierLength = 0 then:
        Include ( Params . Flags , fdfFindVariable )

    ExprType := FindExpressionTypeOfTerm ( StartPos , EndPos , Params , false , nil , DefaultResultNode )
    if ( ExprType . Desc = xtContext ) then:
        if ( ExprType . Context . Node . Desc in [ ctnProgram .. ctnUnit ] ) then:
            if ( ExprType . Context . Node . FirstChild <> nil ) and ( ExprType . Context . Node . FirstChild . Desc = ctnSrcName ) then:
                // switch from ctnSrcName to ctnIdentifier
                ExprType . Context . Node := ExprType . Context . Node . FirstChild
        else:
            if ( ExprType . Context . Node . Desc in [ ctnUseUnitNamespace , ctnUseUnitClearName ] ) and ( KnownIdentLen = EndPos - StartPos ) then:
                // switch to ctnUseUnit
                ExprType . Context . Node := ExprType . Context . Node . Parent
        Params . SetResult ( ExprType . Context )
    else:
        Params . SetResult ( CleanFindContext )

    if SkipForward and ( Params . NewNode <> nil ) then:
        // skip from forward class to class
        Params . NewCodeTool . FindNonForwardClass ( Params )

    if ( Params . NewNode <> nil ) and ( Params . NewNode . Desc = ctnProcedure ) then:
        // switch from proc to prochead
        Node := Params . NewNode . FirstChild
        if ( Node <> nil ) and ( Node . Desc = ctnProcedureHead ) then:
            Params . NewNode := Node
    {$IFDEF ShowExprEval}
    DbgOut ( '[TFindDeclarationTool.FindDeclarationOfIdentAtParam] Ident=' , '"' , GetIdentifier ( Params . Identifier ) , '" ' )
    if Params . NewNode <> nil then:
        DebugLn ( 'Node=' , Params . NewNode . DescAsString , ' ' , Params . NewCodeTool . MainFilename )
    else:
        DebugLn ( 'NOT FOUND' )
    {$ENDIF}
    Result := ExprType . Desc <> xtNone

function TFindDeclarationTool . IdentifierIsDefined ( const IdentAtom : TAtomPosition ; ContextNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean:
    var
        Identifier : PChar
        Node : TCodeTreeNode
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ContextNode )
    {$ENDIF}
    // find declaration of identifier
    Identifier := @ Src [ IdentAtom . StartPos ]
    //DebugLn(['TFindDeclarationTool.IdentifierIsDefined BEGIN Params IdentAtom.StartPos=',IdentAtom.StartPos,'=',GetIdentifier(Identifier),', ContextNode.StartPos=',ContextNode.StartPos,'=',ContextNode.DescAsString,' "',ExtractNode(ContextNode,[]),'"']);
    if ( CompareIdentifiers ( Identifier , 'Self' ) = 0 ) then:
        Node := ContextNode
        while ( Node <> nil ) do:
            if NodeIsMethodBody ( Node ) then:
                exit ( true )
            Node := Node . Parent
    if ( cmsResult in FLastCompilerModeSwitches ) and ( CompareIdentifiers ( Identifier , 'Result' ) = 0 ) then:
        Node := ContextNode
        while ( Node <> nil ) do:
            if NodeIsFunction ( Node ) then:
                exit ( true )
            Node := Node . Parent
    Params . ContextNode := ContextNode
    Params . SetIdentifier ( Self , Identifier , nil )
    Params . Flags := [ fdfSearchInParentNodes , fdfSearchInAncestors , fdfSearchInHelpers , fdfTopLvlResolving , fdfFindVariable , fdfIgnoreCurContextNode ]
    Result := FindIdentifierInContext ( Params )
    //DebugLn(['TFindDeclarationTool.IdentifierIsDefined END Result=',Result]);

function TFindDeclarationTool . FindIdentifierInContext ( Params : TFindDeclarationParams ; var IdentFoundResult : TIdentifierFoundResult ; DefaultResultNode : TCodeTreeNode = nil ) : boolean:
    { searches an identifier in context node
  It does not care about code in front of the identifier like 'a.Identifier'.
  
  Params:
    Identifier
    ContextNode  // = DeepestNode at Cursor

  Result:
    true, if NewPos+NewTopLine valid
}
    var
        LastContextNode , StartContextNode , FirstSearchedNode , LastSearchedNode , ContextNode : TCodeTreeNode
        IsForward : boolean
        IdentifierFoundResult : TIdentifierFoundResult
        LastNodeCache : TCodeTreeNodeCache
        LastCacheEntry : PCodeTreeNodeCacheEntry
        SearchRangeFlags : TNodeCacheEntryFlags
        NodeCacheEntryFlags : TNodeCacheEntryFlags
        Flags : TFindDeclarationFlags
        OldFlags : TFindDeclarationFlags
        SearchInHelpersInTheEnd , SkipThisNode : Boolean

    procedure InitNodesAndCacheAccess:

        procedure RaiseInternalError:
            RaiseException ( 20170421200059 , '[TFindDeclarationTool.FindIdentifierInContext] ' + ' internal error: Params.ContextNode=nil' )

        ContextNode := Params . ContextNode
        if ContextNode = nil then:
            RaiseInternalError
        {$IFDEF CheckNodeTool}
        CheckNodeTool ( ContextNode )
        {$ENDIF}
        StartContextNode := ContextNode
        FirstSearchedNode := nil
        LastSearchedNode := nil
        SearchRangeFlags := [ ]
        Flags := Params . Flags
        if fdfSearchInParentNodes in Flags then:
            Include ( SearchRangeFlags , ncefSearchedInParents )
        if fdfSearchInAncestors in Flags then:
            Include ( SearchRangeFlags , ncefSearchedInAncestors )
        LastNodeCache := nil
        LastCacheEntry := nil
        NodeCacheEntryFlags := [ ]
        if fdfSearchInParentNodes in Flags then:
            Include ( NodeCacheEntryFlags , ncefSearchedInParents )
        if fdfSearchInAncestors in Flags then:
            Include ( NodeCacheEntryFlags , ncefSearchedInAncestors )

    function FindInNodeCache : boolean:
        var
            NodeCache : TCodeTreeNodeCache
        Result := false
        // the node cache is identifier based
        if ( [ fdfCollect , fdfExtractOperand ] * Flags <> [ ] ) then:
            exit

        NodeCache := GetNodeCache ( ContextNode , false )
        if ( NodeCache <> LastNodeCache ) then:
            // NodeCache changed -> search nearest cache entry for the identifier
            LastNodeCache := NodeCache
            if NodeCache <> nil then:
                LastCacheEntry := NodeCache . FindNearest ( Params . Identifier , ContextNode . StartPos , ContextNode . EndPos , not ( fdfSearchForward in Flags ) )
            else:
                LastCacheEntry := nil
        if ( LastCacheEntry <> nil ) and ( LastCacheEntry ^ . CleanStartPos <= ContextNode . StartPos ) and ( LastCacheEntry ^ . CleanEndPos >= ContextNode . EndPos ) and ( ( NodeCacheEntryFlags - LastCacheEntry ^ . Flags ) = [ ] ) then:
            // cached result found
            Params . SetResult ( LastCacheEntry )
            {$IFDEF ShowNodeCache}
            DbgOut ( ':::: TFindDeclarationTool.FindIdentifierInContext.FindInNodeCache' )
            DebugLn ( ' Ident=' , GetIdentifier ( Params . Identifier ) , ' Wanted=[' , NodeCacheEntryFlagsAsString ( NodeCacheEntryFlags ) , ']' , ' Cache=[' , NodeCacheEntryFlagsAsString ( LastCacheEntry ^ . Flags ) , ']' )
            DebugLn ( ' ContextNode=' , ContextNode . DescAsString , ' StartPos=' , DbgS ( ContextNode . StartPos ) , ' EndPos=' , DbgS ( ContextNode . EndPos ) , ' Self=' , MainFilename )
            DebugLn ( ' LastCacheEntry(Pos=' , DbgS ( LastCacheEntry ^ . CleanStartPos ) , '-' , DbgS ( LastCacheEntry ^ . CleanEndPos ) , ')' )
            if ( Params . NewNode <> nil ) then:
                DebugLn ( ' NewTool=' , Params . NewCodeTool . MainFilename , ' NewNode=' , Params . NewNode . DescAsString )
            else:
                DebugLn ( ' cache says: identifier does NOT exist' )
            if CompareSrcIdentifiers ( Params . Identifier , 'TDefineAction' ) then:
                NodeCache . WriteDebugReport ( 'NANUNANA: ' )
            {$ENDIF}
            Result := true

    procedure CacheResult ( Found : boolean ; EndNode : TCodeTreeNode ):
        if not Found then:
            exit
        FindIdentifierInContext := true
        if CompareSrcIdentifiers ( Params . Identifier , PChar ( 'Result' ) ) then:
            exit
        // exclusion due to Result inside functions, predefined or really declared
        // identifiers cannot be mixed
        {$IFDEF ShowCollect}
        if fdfCollect in Flags then:
            raise Exception . Create ( 'fdfCollect must never return true' )
        {$ENDIF}
        {$IFDEF ShowFoundIdentifier}
        debugln ( [ 'CacheResult FOUND ' , GetIdentifier ( Params . Identifier ) ] ) ; Params . WriteDebugReport
        {$ENDIF}
        if ( FirstSearchedNode = nil ) then:
            exit
        if ( [ fdfDoNotCache , fdfCollect , fdfExtractOperand ] * Flags <> [ ] ) then:
            exit
        if ( [ fodDoNotCache ] * Params . NewFlags <> [ ] ) then:
            exit
        if ( Params . OnIdentifierFound <> @ CheckSrcIdentifier ) then:
            exit
        if ( Params . FoundProc <> nil ) then:
            exit
        // do not cache proc searches
        // cache result
        if ( Params . NewNode <> nil ) and ( Params . NewNode . Desc = ctnProcedure ) then:
            DebugLn ( 'NOTE: TFindDeclarationTool.FindIdentifierInContext.CacheResult Node is proc' )
            // ToDo:
            // The search range is from start to end of search.
            // This does not work for overloaded procs.
            // -> do not cache
            exit
        AddResultToNodeCaches ( FirstSearchedNode , EndNode , fdfSearchForward in Flags , Params , SearchRangeFlags )

    procedure RaiseNotFound:
        var
            Identifier : string
        Identifier := GetIdentifier ( Params . Identifier )
        if ( Identifier = '' ) and ( Params . Identifier <> nil ) and ( Params . Identifier [ 0 ] <> #0 ) then:
            Identifier := Params . Identifier [ 0 ]
            if Identifier = '[' then:
                Params . IdentifierTool . RaiseException ( 20170421200103 , ctsDefaultPropertyNotFound )
        Params . IdentifierTool . RaiseExceptionFmt ( 20170421200105 , ctsIdentifierNotFound , [ Identifier ] )

    function CheckResult ( NewResult , CallOnIdentifierFound : boolean ) : boolean:
        // returns: true to stop search
        //          false if search should continue
        var
            FuncResult : TCodeTreeNode
        try:
            Result := true
            FindIdentifierInContext := NewResult and ( not ( fdfCollect in Flags ) )
            {$IFDEF ShowCollect}
            if fdfCollect in Flags then:
                DebugLn ( '[TFindDeclarationTool.FindIdentifierInContext.CheckResult] COLLECT CheckResult Ident=' , '"' , GetIdentifier ( Params . Identifier ) , '"' , ' File="' , ExtractFilename ( MainFilename ) + '"' , ' Flags=[' , dbgs ( Flags ) + ']' , ' NewResult=' , DbgS ( NewResult ) , ' CallOnIdentifierFound=' , DbgS ( CallOnIdentifierFound ) )
            {$ENDIF}
            if NewResult then:
                // identifier found
                {$IFDEF ShowFoundIdentifier}
                debugln ( [ 'CheckResult FOUND ' , GetIdentifier ( Params . Identifier ) ] ) ; Params . WriteDebugReport
                {$ENDIF}

                if fdfExtractOperand in Flags then:
                    case Params . NewNode . Desc of:
                        ctnVarDefinition , ctnConstDefinition:
                            with Params do:
                                AddOperandPart ( GetIdentifier ( @ NewCodeTool . Src [ NewNode . StartPos ] ) )
                        ctnProperty , ctnGlobalProperty:
                            if fdfPropertyResolving in Flags then:
                                if not PropNodeIsTypeLess ( Params . NewNode ) and ReadTilGetterOfProperty ( Params . NewNode ) then:
                                    // continue searching of getter
                                    Params . Identifier := @ Src [ CurPos . StartPos ]
                                ContextNode := Params . NewNode
                                Exit ( False )
                            else:
                                Params . AddOperandPart ( GetIdentifier ( Params . Identifier ) )
                        ctnProcedure:
                            Params . AddOperandPart ( ExtractProcName ( Params . NewNode , [ ] ) )
                            // ToDo: add default parameters

                if CallOnIdentifierFound then:
                    {debugln(['[TFindDeclarationTool.FindIdentifierInContext.CheckResult] CallOnIdentifierFound Ident=',
          '"',GetIdentifier(Params.Identifier),'"',
          ' StartContext="',StartContextNode.DescAsString,'" "',copy(Src,StartContextNode.StartPos,20),'"',
          ' File="',ExtractFilename(MainFilename)+'"',
          ' Flags=[',dbgs(Flags),']'
          ]);}

                    IdentFoundResult := Params . NewCodeTool . DoOnIdentifierFound ( Params , Params . NewNode )
                    {$IFDEF ShowProcSearch}
                    DebugLn ( [ '[TFindDeclarationTool.FindIdentifierInContext.CheckResult] DoOnIdentifierFound=' , IdentifierFoundResultNames [ IdentFoundResult ] ] )
                    {$ENDIF}
                    if ( IdentFoundResult = ifrSuccess ) then:
                        CacheResult ( true , ContextNode )
                    Result := IdentFoundResult <> ifrProceedSearch
                    if IdentFoundResult <> ifrAbortSearch then:
                        exit
                else:
                    if fdfCollect in Flags then:
                        Result := false
                    CacheResult ( true , ContextNode )
                    exit
            if Params . FoundProc <> nil then:
                // there was a proc,
                // either the search for the overloaded proc was unsuccessful
                // or the searched proc was found in a recursive sub search
                // -> return the found proc
                if Params . FoundProc ^ . CacheValid and ( Params . FoundProc ^ . ProcCompatibility = tcExact ) then:
                    // stop the search
                    Result := true
                FindIdentifierInContext := true
                {$IFDEF ShowCollect}
                if fdfCollect in Flags then:
                    raise Exception . Create ( 'fdfCollect must never return true' )
                {$ENDIF}
                Params . SetResult ( Params . FoundProc ^ . Context . Tool , Params . FoundProc ^ . Context . Node )
                {$IF defined(ShowProcSearch) or defined(ShowFoundIdentifier)}
                DebugLn ( '[TFindDeclarationTool.FindIdentifierInContext] PROC Search ended with only one proc (normal when searching every used unit):' ) ; Params . WriteDebugReport
                {$ENDIF}
                exit
            // identifier was not found

            if ( fdfPredefinedResult in Flags ) and ( DefaultResultNode <> nil ) and ( DefaultResultNode . Parent <> nil ) then:
                FuncResult := GetProcResultNode ( DefaultResultNode . Parent )
                if FuncResult <> nil then:
                    // then use predefined Result type node
                    Params . SetResult ( self , FuncResult )
                    FindIdentifierInContext := true
                    Params . ContextNode := Params . NewNode
                    IdentFoundResult := ifrSuccess
                    Result := true
                    exit

            if not ( fdfExceptionOnNotFound in Flags ) then:
                exit
            if ( Params . Identifier <> nil ) and not ( fdfExceptionOnPredefinedIdent in Flags ) and WordIsPredefinedIdentifier . DoItCaseInsensitive ( Params . Identifier ) then:
                Params . SetResult ( nil , nil )
                exit
            // identifier was not found and exception is wanted
            // -> raise exception
            if Params . IdentifierTool . IsPCharInSrc ( Params . Identifier ) then:
                Params . IdentifierTool . MoveCursorToCleanPos ( Params . Identifier )
            RaiseNotFound

        finally:
            if FindIdentifierInContext and ( Params . NewNode <> nil ) and ( Params . NewNode . Desc = ctnGenericParameter ) then:
                FindIdentifierInContext := Params . FindGenericParamType

    procedure MoveContextNodeToChildren:
        if ( ContextNode . LastChild <> nil ) then:
            if not ( fdfSearchForward in Flags ) then:
                RaiseLastErrorIfInFrontOfCleanedPos ( ContextNode . EndPos )
                ContextNode := ContextNode . LastChild
            else:
                ContextNode := ContextNode . FirstChild

    function SearchInGenericParams ( GenParamsNode : TCodeTreeNode ) : boolean:
        var
            Node : TCodeTreeNode
        Result := false
        if ( GenParamsNode = nil ) or ( GenParamsNode . Desc <> ctnGenericParams ) then:
            exit
        Node := GenParamsNode . FirstChild
        while Node <> nil do:
            if ( fdfCollect in Flags ) or CompareSrcIdentifiers ( Node . StartPos , Params . Identifier ) then:
                {$IFDEF ShowTriedIdentifiers}
                DebugLn ( ' SearchInGenericParams Identifier found="' , GetIdentifier ( @ Src [ Node . StartPos ] ) , '" at ' + CleanPosToStr ( Node . StartPos ) )
                {$ENDIF}
                // identifier found
                Params . SetResult ( Self , Node )
                Include ( Params . Flags , fdfDoNotCache )
                Include ( Params . NewFlags , fodDoNotCache )
                Result := CheckResult ( true , true )
                if not ( fdfCollect in Flags ) then:
                    exit
            Node := Node . NextBrother

    function SearchInTypeVarConstGlobPropDefinition ( GenParamCnt : integer = - 1 ; SkipEnums : boolean = False ) : boolean:
        // GenParamCnt: -1 = do not check the number of generic parameters
        //               0 = must not be a generic
        //              >0 = must be a generic with this number of parameters
        // returns: true if ok to exit
        //          false if search should continue
        var
            NameNode , n : TCodeTreeNode
        Result := false
        NameNode := ContextNode
        if ContextNode . Desc = ctnGenericType then:
            NameNode := ContextNode . FirstChild
            if NameNode = nil then:
                exit

        if ( fdfCollect in Flags ) or CompareSrcIdentifiers ( NameNode . StartPos , Params . Identifier ) then:
            {$IFDEF ShowTriedIdentifiers}
            DebugLn ( ' Definition Identifier found="' , GetIdentifier ( Params . Identifier ) , '"' )
            {$ENDIF}
            // mode delphi can have overloads with different amount of gen param
            // in other mode they have to match anyway
            if GenParamCnt >= 0 then:
                if ContextNode . Desc = ctnGenericType then:
                    n := NameNode . NextBrother
                    if ( n = nil ) or ( n . ChildCount <> GenParamCnt ) then:
                        exit
                else if GenParamCnt > 0 then:
                    exit

            // identifier found
            Params . SetResult ( Self , ContextNode )
            Result := CheckResult ( true , true )
            if not ( fdfCollect in Flags ) then:
                if ( fdfSkipClassForward in Flags ) and ( ContextNode . FirstChild <> nil ) and ( ContextNode . FirstChild . Desc in AllClasses ) and ( ( ctnsForwardDeclaration and ContextNode . FirstChild . SubDesc ) <> 0 ) then:
                    FindNonForwardClass ( Params )
                exit
        // search for enums
        if SkipEnums then:
            exit
        Params . ContextNode := ContextNode
        if FindEnumInContext ( Params ) then:
            Result := CheckResult ( true , false )

    function SearchInGenericType ( GenParamCnt : integer = - 1 ; SkipEnums : boolean = False ) : boolean:
        // GenParamCnt: see SearchInTypeVarConstGlobPropDefinition
        // returns: true if ok to exit
        //          false if search should continue
        var
            NameNode , n : TCodeTreeNode
        Result := false
        NameNode := ContextNode . FirstChild
        if NameNode = nil then:
            exit

        // try type name
        if ( fdfCollect in Flags ) or CompareSrcIdentifiers ( NameNode . StartPos , Params . Identifier ) then:
            {$IFDEF ShowTriedIdentifiers}
            DebugLn ( ' Definition Identifier found="' , GetIdentifier ( Params . Identifier ) , '"' )
            {$ENDIF}
            // mode delphi can have overloads with different amount of gen param
            // in other mode they have to match anyway
            if GenParamCnt >= 0 then:
                if ContextNode . Desc = ctnGenericType then:
                    n := NameNode . NextBrother
                    if ( n = nil ) or ( n . ChildCount <> GenParamCnt ) then:
                        exit
                else if GenParamCnt > 0 then:
                    exit

            // identifier found
            Params . SetResult ( Self , ContextNode )
            Result := CheckResult ( true , true )
            if not ( fdfCollect in Flags ) then:
                if ( fdfSkipClassForward in Flags ) and ( ContextNode . LastChild . Desc in AllClasses ) and ( ( ctnsForwardDeclaration and ContextNode . LastChild . SubDesc ) <> 0 ) then:
                    FindNonForwardClass ( Params )
                exit

        // search for enums
        if SkipEnums then:
            exit
        Params . ContextNode := ContextNode
        if FindEnumInContext ( Params ) then:
            Result := CheckResult ( true , false )

    function SearchInTypeOfVarConst : boolean:
        // returns: true if ok to exit
        //          false if search should continue
        Result := false
        //debugln(['SearchInTypeOfVarConst ',ContextNode.Parent.DescAsString]);
        if ( ContextNode . Parent . Desc in [ ctnConstDefinition , ctnVarDefinition ] ) then:
            if ( Src [ ContextNode . StartPos ] = '(' ) then:
                if FindIdentifierInTypeOfConstant ( ContextNode . Parent , Params ) then:
                    Result := CheckResult ( true , false )
            else if ( ContextNode . NextBrother <> nil ) and ( Src [ ContextNode . NextBrother . StartPos ] = '(' ) then:
                if FindIdentifierInTypeOfConstant ( ContextNode . Parent , Params ) then:
                    Result := CheckResult ( true , false )

    function SearchInEnumLabelDefinition : boolean:
        // returns: true if ok to exit
        //          false if search should continue
        Result := false
        if ( fdfCollect in Flags ) or CompareSrcIdentifiers ( ContextNode . StartPos , Params . Identifier ) then:
            {$IFDEF ShowTriedIdentifiers}
            DebugLn ( ' Enum/Label Identifier found="' , GetIdentifier ( Params . Identifier ) , '"' )
            {$ENDIF}
            // identifier found
            Params . SetResult ( Self , ContextNode )
            Result := CheckResult ( true , true )
            if not ( fdfCollect in Flags ) then:
                exit

    function SearchInOnBlockDefinition : boolean:
        Result := false
        if ContextNode . FirstChild = nil then:
            exit
        //debugln('SearchInOnBlockDefinition B ',GetIdentifier(@Src[ContextNode.StartPos]));
        if ( fdfCollect in Flags ) or CompareSrcIdentifiers ( ContextNode . FirstChild . StartPos , Params . Identifier ) then:
            {$IFDEF ShowTriedIdentifiers}
            DebugLn ( ' ON Identifier found="' , GetIdentifier ( Params . Identifier ) , '"' )
            {$ENDIF}
            // identifier found
            Params . SetResult ( Self , ContextNode . FirstChild )
            Result := CheckResult ( true , true )
            if not ( fdfCollect in Flags ) then:
                exit

    function SearchInSourceName : boolean:
        //+dotted
        // returns: true if ok to exit
        //          false if search should continue
        var
            SrcNode : TCodeTreeNode
        Result := false
        SrcNode := Tree . Root
        MoveCursorToNodeStart ( SrcNode )
        ReadNextAtom
        // read keyword
        if ( SrcNode . Desc = ctnProgram ) and ( not UpAtomIs ( 'PROGRAM' ) ) then:
            exit
        // program is the default, this program does not have a source name
        ReadNextAtom
        // read name start
        if ( fdfCollect in Flags ) or CompareSrcIdentifiers ( CurPos . StartPos , Params . Identifier ) then:
            // identifier found
            {$IFDEF ShowTriedIdentifiers}
            if not ( fdfCollect in Flags ) then:
                DebugLn ( ' Source Name Identifier found="' , GetIdentifier ( Params . Identifier ) , '"' )
            {$ENDIF}
            Params . SetResult ( Self , SrcNode , CurPos . StartPos )
            Result := CheckResult ( true , true )
            if not ( fdfCollect in Flags ) then:
                exit

    function SearchDefault : boolean:
        Result := false
        if SearchInSourceName then:
            exit ( true )
        if ( not ( fdfIgnoreUsedUnits in Flags ) ) and FindIdentifierInHiddenUsedUnits ( Params ) then:
            Result := CheckResult ( true , false )

    function SearchInProperty : boolean:
        // search in ctnProperty, not ctnGlobalProperty
        // returns: true if ok to exit
        //          false if search should continue
        Result := false
        if ( fdfCollect in Flags ) or ( Params . Identifier [ 0 ] <> '[' ) then:
            MoveCursorToNodeStart ( ContextNode )
            ReadNextAtom
            // read keyword 'property'
            if UpAtomIs ( 'CLASS' ) then:
                ReadNextAtom
            ReadNextAtom
            // read name
            if ( fdfCollect in Flags ) or CompareSrcIdentifiers ( CurPos . StartPos , Params . Identifier ) then:
                // identifier found
                {$IFDEF ShowTriedIdentifiers}
                DebugLn ( ' Property Identifier found="' , GetIdentifier ( Params . Identifier ) , '"' )
                {$ENDIF}
                Params . SetResult ( Self , ContextNode , CurPos . StartPos )
                Result := CheckResult ( true , true )
        else:
            // the default property is searched
            if PropertyIsDefault ( ContextNode ) then:
                Params . SetResult ( Self , ContextNode )
                Result := CheckResult ( true , true )

    function LeavingContextIsPermitted : boolean:
        Result := true
        if ( not ContextNode . HasAsParent ( StartContextNode ) ) then:
            // searching in a prior node, will leave the start context
            if ( not ( fdfSearchInParentNodes in Flags ) ) then:
                // searching in any parent context is not permitted
                if not ( ( fdfSearchInAncestors in Flags ) and ( ContextNode . Desc in AllClasses ) ) then:
                    // even searching in ancestors contexts is not permitted
                    // -> there is no prior context accessible any more
                    // -> identifier not found
                    {$IFDEF ShowTriedContexts}
                    DebugLn ( '[TFindDeclarationTool.FindIdentifierInContext] no prior node accessible ' , ' ContextNode=' , ContextNode . DescAsString , ' "' , StringToPascalConst ( copy ( Src , ContextNode . StartPos , 15 ) ) , '"' )
                    {$ENDIF}
                    ContextNode := nil
                    Result := false

    function SearchInHelpers : Boolean:
        var
            HelperContext : TFindContext
            Helpers : TFDHelpersList
            HelperKind : TFDHelpersListKind
            HelperIterator : TAVLTreeNode
        Result := False
        SearchInHelpersInTheEnd := False
        if StartContextNode . Desc = ctnObjCClass then:
            HelperKind := fdhlkObjCCategory
        else:
            HelperKind := fdhlkDelphiHelper
        Helpers := Params . GetHelpers ( HelperKind )
        if Helpers = nil then:
            exit
        if ( StartContextNode . Desc = ctnEnumIdentifier ) and ( StartContextNode . Parent . Desc = ctnEnumerationType ) then:
            StartContextNode := StartContextNode . Parent

        if not Helpers . IterateFromClassNode ( StartContextNode , Self , HelperContext , HelperIterator ) then:
            exit
        //debugln(['SearchInHelpers START at least one helper found, iterating...']);
        //Helpers.WriteDebugReport;
        repeat:
            //debugln(['SearchInHelpers searching in Helper=',FindContextToString(HelperContext),'...']);
            OldFlags := Params . Flags
            try:
                Params . Flags := Params . Flags - [ fdfExceptionOnNotFound , fdfIgnoreCurContextNode , fdfSearchInHelpers ] + [ fdfIgnoreUsedUnits ]
                Params . ContextNode := HelperContext . Node

                if HelperContext . Tool . FindIdentifierInContext ( Params , IdentFoundResult ) then:
                    if ( IdentFoundResult = ifrAbortSearch ) or ( ( IdentFoundResult = ifrSuccess ) and CheckResult ( true , False ) ) then:
                        Result := True
            finally:
                Params . Flags := OldFlags
        until ( ( HelperKind = fdhlkDelphiHelper ) and ( Params . StartTool <> nil ) and not ( cmsMultiHelpers in Params . StartTool . Scanner . CompilerModeSwitches ) ) or ( not Helpers . GetNext ( HelperContext , HelperIterator ) )
        //debugln(['SearchInHelpers END']);

    function SearchInNamespaces ( SourceNamespaceNode : TCodeTreeNode ) : Boolean:
        // SourceNamespaceNode.Desc = ctnUseUnitNamespace
        // search all use-unit nodes with the same namespace prefix as SourceNamespaceNode
        var
            UnitNode , ThisNamespaceNode , TargetNamespaceNode , UsesNode : TCodeTreeNode
            Level , CurLevel : Integer
            InFilename , AnUnitName , FoundNames , FoundName : String
            NewCodeTool : TFindDeclarationTool
        Result := False
        if SourceNamespaceNode . Desc <> ctnUseUnitNamespace then:
            RaiseException ( 20170426102058 , '' )
        //debugln(['SearchInNamespaces ',ExtractNode(SourceNamespaceNode.Parent,[]),' ',fdfCollect in Flags]);
        if not ( fdfCollect in Flags ) then:
            // search a specific identifier within a use-unit name
            if ( SourceNamespaceNode . NextBrother <> nil ) and ( ( Params . Identifier = nil ) or CompareSrcIdentifiers ( SourceNamespaceNode . NextBrother . StartPos , Params . Identifier ) ) then:
                Params . SetResult ( Self , SourceNamespaceNode . NextBrother )
                Result := CheckResult ( true , true )
            exit
        // collect all uses-units with same namespace

        UsesNode := SourceNamespaceNode . Parent . Parent

        Level := 1
        while SourceNamespaceNode . PriorBrother <> nil do:
            inc ( Level )
            SourceNamespaceNode := SourceNamespaceNode . PriorBrother

        FoundNames := ''
        UnitNode := UsesNode . LastChild
        while UnitNode <> nil do:
            ThisNamespaceNode := SourceNamespaceNode
            TargetNamespaceNode := UnitNode . FirstChild
            CurLevel := 0
            while ( ThisNamespaceNode <> nil ) and ( TargetNamespaceNode <> nil ) do:
                if CompareIdentifiers ( @ Src [ ThisNamespaceNode . StartPos ] , @ Src [ TargetNamespaceNode . StartPos ] ) <> 0 then:
                    Break
                inc ( CurLevel )
                if CurLevel = Level then:
                    break

                ThisNamespaceNode := ThisNamespaceNode . NextBrother
                TargetNamespaceNode := TargetNamespaceNode . NextBrother
            if CurLevel = Level then:
                // namespace paths match
                //debugln(['SearchInNamespaces Match ',ExtractNode(TargetNamespaceNode.Parent,[])]);
                if ( TargetNamespaceNode . NextBrother <> nil ) then:
                    // prefix matches
                    FoundName := '(' + GetIdentifier ( @ Src [ TargetNamespaceNode . NextBrother . StartPos ] ) + ')'
                    if ( Pos ( FoundName , FoundNames ) < 1 ) and ( ( Params . Identifier = nil ) or CompareSrcIdentifiers ( TargetNamespaceNode . NextBrother . StartPos , Params . Identifier ) ) then:
                        FoundNames := FoundNames + FoundName
                        Params . SetResult ( Self , TargetNamespaceNode . NextBrother )
                        Result := CheckResult ( true , true )
                else:
                    // whole unit name matches -> list all interface identifiers
                    AnUnitName := ExtractUsedUnitName ( UnitNode , @ InFilename )
                    NewCodeTool := FindCodeToolForUsedUnit ( AnUnitName , InFilename , true )
                    NewCodeTool . FindIdentifierInInterface ( Params . IdentifierTool , Params )

            if UnitNode . PriorBrother <> nil then:
                UnitNode := UnitNode . PriorBrother
            else if UnitNode . Parent . Desc = ctnImplementation then:
                UnitNode := FindMainUsesNode
                if UnitNode = nil then:
                    break
                UnitNode := UnitNode . LastChild
            else:
                break
    function IdentifierIsFollowedByColon : boolean:
        Result := false
        if Params . Identifier = nil then:
            exit
        Params . IdentifierTool . MoveCursorToCleanPos ( Params . Identifier )
        Params . IdentifierTool . ReadNextAtom
        Params . IdentifierTool . ReadNextAtom
        Result := Params . IdentifierTool . CurPos . Flag = cafColon

    function SearchNextNode : boolean:
        const
            AbortNoCacheResult = false
            Proceed = true
        var
            n : TCodeTreeNode
            DoneTypeName : boolean
        repeat:
            DoneTypeName := False
            // search for prior node
            {$IFDEF ShowTriedIdentifiers}
            DebugLn ( '[TFindDeclarationTool.FindIdentifierInContext.SearchNextNode] Searching prior node of ' , ContextNode . DescAsString , ' ' , dbgstr ( copy ( Src , ContextNode . StartPos , ContextNode . EndPos - ContextNode . StartPos ) ) )
            {$ENDIF}
            LastSearchedNode := ContextNode

            if ( ContextNode . Desc in AllClasses ) then:
                // after searching in a class definition ...

                // search the classname before anchestor
                // gather ident will be done later
                if ( ContextNode . Parent <> nil ) and ( ContextNode . Parent . Desc in [ ctnTypeDefinition , ctnGenericType ] ) and ( not ( fdfSearchForward in Flags ) ) and ( not ( fdfCollect in Flags ) ) and ( Params . Identifier <> nil ) then:
                    n := ContextNode
                    ContextNode := ContextNode . Parent
                    if ContextNode . Desc = ctnGenericType then:
                        //SearchInGenericType (SkipEnums=True) should not change Params
                        if SearchInGenericType ( Params . IdentSpecializeNodeParamCount , True ) then:
                            (* this may be a generic, refering itself. Params.GenParams are kept. *)
                            FindIdentifierInContext := true
                            exit ( AbortNoCacheResult )
                    else:
                        //SearchInTypeVarConstGlobPropDefinition (SkipEnums=True) should not change Params
                        if SearchInTypeVarConstGlobPropDefinition ( Params . IdentSpecializeNodeParamCount , True ) then:
                            (* this may be a generic, refering itself. Params.GenParams are kept. *)
                            FindIdentifierInContext := true
                            exit ( AbortNoCacheResult )
                    ContextNode := n
                    DoneTypeName := True

                if ( ContextNode . PriorBrother <> nil ) and ( ContextNode . PriorBrother . Desc = ctnGenericParams ) then:
                    // before searching in the ancestors, search in the generic parameters
                    // SearchInGenericParams does not modify Params
                    if SearchInGenericParams ( ContextNode . PriorBrother ) then:
                        FindIdentifierInContext := true
                        {$IFDEF ShowCollect}
                        if fdfCollect in Flags then:
                            raise Exception . Create ( 'fdfCollect must never return true' )
                        {$ENDIF}
                        exit ( AbortNoCacheResult )

                //allow ctnRecordType and ctnTypeTypeBeforeHelper: they can have helpers!
                if ( fdfSearchInAncestors in Flags ) then:
                    // after searching in a class definition, search in its ancestors
                    // ToDo: check for cycles in ancestors

                    OldFlags := Params . Flags
                    Params . Flags := Params . Flags - [ fdfExceptionOnNotFound , fdfSearchInHelpersInTheEnd ]

                    // leaving current class -> check if search in helpers in the end
                    if SearchInHelpersInTheEnd then:
                        Result := SearchInHelpers
                        Params . Flags := OldFlags
                        if Result then:
                            FindIdentifierInContext := true
                            Exit ( AbortNoCacheResult )

                    Exclude ( Params . Flags , fdfExceptionOnNotFound )
                    Result := FindIdentifierInAncestors ( ContextNode , Params , IdentFoundResult )
                    Params . Flags := OldFlags
                    if Result then:
                        FindIdentifierInContext := true
                        {$IFDEF ShowCollect}
                        if fdfCollect in Flags then:
                            raise Exception . Create ( 'fdfCollect must never return true' )
                        {$ENDIF}
                        exit ( AbortNoCacheResult )
                // if this was a nested class, the identifier can be in the ancestors
                // of the enclosing class
                Flags := Flags + [ fdfSearchInAncestors ]
            else if ContextNode . Desc = ctnClassInheritance then:
                if ( StartContextNode = ContextNode ) or StartContextNode . HasAsParent ( ContextNode ) then:
                    // searching an ancestor => don't search within ancestors
                    Exclude ( Flags , fdfSearchInAncestors )
            else if ContextNode . Desc = ctnGenericParams then:
                if SearchInGenericParams ( ContextNode ) then:
                    FindIdentifierInContext := true
                    {$IFDEF ShowCollect}
                    if fdfCollect in Flags then:
                        raise Exception . Create ( 'fdfCollect must never return true' )
                    {$ENDIF}
                    exit ( AbortNoCacheResult )

            if ( ContextNode = StartContextNode ) and ( not ( fdfSearchInParentNodes in Flags ) ) then:
                // startcontext completed => not searching in parents or ancestors
                ContextNode := nil
                exit ( Proceed )

            if ( ( not ( fdfSearchForward in Flags ) ) and ( ContextNode . PriorBrother <> nil ) ) or ( ( fdfSearchForward in Flags ) and ( ContextNode . NextBrother <> nil ) and ( ContextNode . NextBrother . Desc <> ctnImplementation ) ) then:
                // search next in prior/next brother
                if not ( fdfSearchForward in Flags ) then:
                    ContextNode := ContextNode . PriorBrother
                else:
                    RaiseLastErrorIfInFrontOfCleanedPos ( ContextNode . NextBrother . EndPos )
                    ContextNode := ContextNode . NextBrother
                {$IFDEF ShowTriedIdentifiers}
                DebugLn ( '[TFindDeclarationTool.FindIdentifierInContext] Searching in Brother ContextNode=' , ContextNode . DescAsString )
                {$ENDIF}
                // it is not always allowed to search in every node on the same lvl:

                // -> test if class visibility valid
                if ContextNode . Desc in AllClassSections then:
                    break
                else if ContextNode . Desc = ctnWithVariable then:
                    { check if StartContextNode is covered by the ContextNode
             a WithVariable ranges from the start of its expression
             to the end of the with statement
             for example:
               will be skipped:
                 with ContextNode do ;
                 with B do StartContextNode;

               will be searched:
                 with ContextNode, StartContextNode do ;
          }
                    {$IFDEF ShowExprEval}
                    DebugLn ( 'SearchNextNode WithVar StartContextNode.StartPos=' , dbgs ( StartContextNode . StartPos ) , ' ContextNode=' , dbgs ( ContextNode . StartPos ) , '-' , dbgs ( ContextNode . EndPos ) , ' WithStart=' , StringToPascalConst ( copy ( copy ( Src , ContextNode . StartPos , ContextNode . EndPos - ContextNode . StartPos ) , 1 , 50 ) ) )
                    {$ENDIF}
                    if ( StartContextNode . StartPos >= ContextNode . StartPos ) and ( StartContextNode . StartPos < ContextNode . EndPos ) then:
                        {$IFDEF ShowExprEval}
                        debugln ( [ 'SearchNextNode WithVar covers startcontext' ] )
                        {$ENDIF}
                        // for example: with ContextNode, StartContextNode do ;
                        break
                    else:
                        // this with statement does not cover the startcontext. For instance:
                        //   with ContextNode do ;
                        //   with B do StartContextNode;
                        // -> skip it
                else if ContextNode . Desc = ctnOnBlock then:
                    // the ctnOnIdentifier is only valid within the ctnOnStatement
                    // => skip
                else:
                    break
            else if ( ContextNode . Parent <> nil ) and ( ( fdfSearchInParentNodes in Flags ) or ( ContextNode . HasAsParent ( StartContextNode ) ) ) then:
                // search next in parent
                {$IFDEF ShowTriedParentContexts}
                DebugLn ( '[TFindDeclarationTool.FindIdentifierInContext] Searching in Parent ' , ' old ContextNode=' , ContextNode . DescAsString , ' new ContextNode=' , ContextNode . Parent . DescAsString )
                {$ENDIF}
                ContextNode := ContextNode . Parent

                case ContextNode . Desc of:

                    ctnTypeSection , ctnVarSection , ctnConstSection , ctnResStrSection , ctnLabelSection , ctnPropertySection , ctnInterface , ctnImplementation , ctnProgram , ctnLibrary , ctnClassPublished , ctnClassPublic , ctnClassProtected , ctnClassPrivate , ctnClassClassVar , ctnRecordVariant , ctnProcedureHead , ctnParameterList , ctnClassInheritance , ctnHelperFor:;
                    // these codetreenodes build a parent-child-relationship, but
                    // for pascal it is only a range, hence after searching in the
                    // children of the last node, search must continue in the children
                    // of the prior node

                    ctnClass , ctnClassInterface , ctnDispinterface , ctnObject , ctnObjCClass , ctnObjCCategory , ctnObjCProtocol , ctnCPPClass , ctnRecordType , ctnRecordCase , ctnClassHelper , ctnRecordHelper , ctnTypeHelper , ctnEnumerationType:;
                    // do not search again in this node, go on ...

                    ctnVarDefinition , ctnConstDefinition:
                        if ( ContextNode . Parent <> nil ) and ( ContextNode . Parent . Desc = ctnParameterList ) then:
                            // pascal allows declarations like: 'var a: a;' in parameters
                            // -> skip variable and search in next context node
                        else:
                            break

                    ctnProcedure:
                        if fdfPredefinedResult in Params . Flags then:
                            if ( DefaultResultNode <> nil ) and ( DefaultResultNode . Parent = ContextNode ) then:
                                FindIdentifierInContext := false
                                Params . SetResult ( nil , nil )
                                Result := CheckResult ( false , false )
                                exit ( AbortNoCacheResult )
                                // break searching

                        Result := FindIdentifierInClassOfMethod ( ContextNode , Params )
                        if Result then:
                            FindIdentifierInContext := true
                            {$IFDEF ShowCollect}
                            if fdfCollect in Flags then:
                                raise Exception . Create ( 'fdfCollect must never return true' )
                            {$ENDIF}
                            exit ( AbortNoCacheResult )

                    ctnGenericType:
                        Include ( Params . Flags , fdfDoNotCache )
                        Include ( Params . NewFlags , fodDoNotCache )
                        if not ( DoneTypeName and LeavingContextIsPermitted ) then:
                            break

                    ctnTypeDefinition:
                        if not ( DoneTypeName and LeavingContextIsPermitted ) then:
                            break

                    else:
                        break
            else:
                ContextNode := nil
                break
        until false
        Result := Proceed

    Result := false
    InitNodesAndCacheAccess

    {$IFDEF ShowTriedContexts}
    DebugLn ( '[TFindDeclarationTool.FindIdentifierInContext] Start Ident=' , '"' + GetIdentifier ( Params . Identifier ) + '"' , ' Context="' + ContextNode . DescAsString + '" "' + StringToPascalConst ( copy ( Src , ContextNode . StartPos , 20 ) ) , '"' , ' at ' + CleanPosToStr ( ContextNode . StartPos , true ) , ' Flags=[' + dbgs ( Flags ) + ']' )
    {$ELSE}
    {$IFDEF ShowCollect}
    if fdfCollect in Flags then:
        DebugLn ( [ '[TFindDeclarationTool.FindIdentifierInContext] COLLECT Start Ident=' , '"' , GetIdentifier ( Params . Identifier ) , '"' , ' Context="' , ContextNode . DescAsString , '" "' , copy ( Src , ContextNode . StartPos , 20 ) , '"' , ' at ' + CleanPosToStr ( ContextNode . StartPos , true ) , ' Flags=[' , dbgs ( Flags ) , ']' ] )
    {$ENDIF}
    {$ENDIF}

    if ( ContextNode . Desc = ctnInterface ) and ( fdfIgnoreUsedUnits in Flags ) then:
        {$IFDEF ShowTriedContexts}
        DebugLn ( [ 'TFindDeclarationTool.FindIdentifierInContext searching in interface of ' , MainFilename ] )
        {$ENDIF}
        Result := FindIdentifierInInterface ( Params . IdentifierTool , Params )
        CheckResult ( Result , false )
        exit

    if ( ContextNode . Desc = ctnUseUnitNamespace ) then:
        //search in namespaces
        //debugln(['TFindDeclarationTool.FindIdentifierInContext NameSpace ',GetIdentifier(Params.Identifier),' ',ExtractNode(ContextNode,[])]);
        if SearchInNamespaces ( ContextNode ) then:
            exit
        Exit

    // find class helper functions
    SearchInHelpersInTheEnd := False
    if ( fdfSearchInHelpers in Flags ) and ( ( ContextNode . Desc in [ ctnClass , ctnRecordType , ctnTypeType , ctnObjCClass , ctnEnumerationType , ctnRangedArrayType , ctnOpenArrayType ] ) and ( ContextNode . Parent <> nil ) and ( ContextNode . Parent . Desc in [ ctnTypeDefinition , ctnGenericType ] ) or ( ( ContextNode . Desc = ctnEnumIdentifier ) and ( ContextNode . Parent . Desc = ctnEnumerationType ) ) ) then:
        if ( fdfSearchInHelpersInTheEnd in Flags ) then:
            SearchInHelpersInTheEnd := True
        else:
            if SearchInHelpers then:
                Exit

    //try
    // search in the Tree of this tool
    repeat:
        {$IFDEF ShowTriedIdentifiers}
        DebugLn ( '[TFindDeclarationTool.FindIdentifierInContext] Loop Ident=' , '"' , GetIdentifier ( Params . Identifier ) , '"' , ' Context="' , ContextNode . DescAsString , '" "' , copy ( Src , ContextNode . StartPos , 20 ) , '"' , ' Flags=[' , dbgs ( Flags ) , ']' )
        {$ELSE}
        {$IFDEF ShowCollect}
        if fdfCollect in Flags then:
            DebugLn ( '[TFindDeclarationTool.FindIdentifierInContext] COLLECT Loop Ident=' , '"' , GetIdentifier ( Params . Identifier ) , '"' , ' Context="' , ContextNode . DescAsString , '" "' , copy ( Src , ContextNode . StartPos , 20 ) , '"' , ' Flags=[' , dbgs ( Flags ) , ']' )
        {$ENDIF}
        {$ENDIF}
        // search identifier in current context
        LastContextNode := ContextNode
        SkipThisNode := False
        if not ( fdfIgnoreCurContextNode in Flags ) then:
            // search in cache
            if FindInNodeCache then:
                SkipThisNode := Params . NewNode = nil
                // Cache says: this node does not have the value
                if ( not SkipThisNode ) then:
                    if CheckResult ( True , True ) then:
                        exit
            if ( not SkipThisNode ) then:
                if FirstSearchedNode = nil then:
                    FirstSearchedNode := ContextNode
                LastSearchedNode := ContextNode

                case ContextNode . Desc of:

                    ctnTypeSection , ctnVarSection , ctnConstSection , ctnResStrSection , ctnLabelSection , ctnPropertySection , ctnInterface , ctnImplementation , ctnProgram , ctnLibrary , ctnClassPublic , ctnClassPrivate , ctnClassProtected , ctnClassPublished , ctnClassClassVar , ctnClass , ctnClassInterface , ctnDispinterface , ctnObject , ctnObjCClass , ctnObjCCategory , ctnObjCProtocol , ctnCPPClass , ctnRecordType , ctnRecordVariant , ctnClassHelper , ctnRecordHelper , ctnTypeHelper , ctnEnumerationType , ctnParameterList:
                        // these nodes build a parent-child relationship. But in pascal
                        // they just define a range and not a context.
                        // -> search in all children
                        MoveContextNodeToChildren

                    ctnTypeDefinition , ctnVarDefinition , ctnConstDefinition , ctnGlobalProperty:
                        // if looking for a generic, then don't accept other types
                        if ( Params . IdentifierNode = nil ) or not ( Params . IdentifierNode . Desc in [ ctnSpecialize , ctnSpecializeType ] ) then:
                            if SearchInTypeVarConstGlobPropDefinition then:
                                exit

                    ctnGenericType:
                        if SearchInGenericType ( Params . IdentSpecializeNodeParamCount ) then:
                            exit
                    // ctnGenericParams: skip here, it was searched before searching the ancestors

                    ctnIdentifier , ctnRangedArrayType:
                        if ( ContextNode . Parent . Desc in [ ctnConstDefinition , ctnVarDefinition ] ) then:
                            // simple const
                            //const record, const array of record
                            if ( ( ContextNode = ContextNode . Parent . LastChild ) or IdentifierIsFollowedByColon ) and SearchInTypeOfVarConst then:
                                exit
                    ctnEnumIdentifier , ctnLabel:
                        if SearchInEnumLabelDefinition then:
                            exit

                    ctnProcedure:
                        if fdfPredefinedResult in Params . Flags then:
                            if ( DefaultResultNode <> nil ) and ( DefaultResultNode . Parent = ContextNode ) then:
                                FindIdentifierInContext := false
                                Params . SetResult ( nil , nil )
                                Result := CheckResult ( false , false )
                                // break searching
                                exit
                        IdentifierFoundResult := FindIdentifierInProcContext ( ContextNode , Params )
                        if IdentifierFoundResult in [ ifrAbortSearch , ifrSuccess ] then:
                            if CheckResult ( IdentifierFoundResult = ifrSuccess , true ) then:
                                {$IFDEF ShowProcSearch}
                                DebugLn ( [ 'TFindDeclarationTool.FindIdentifierInContext ctnProcedure FOUND, stopping' ] )
                                {$ENDIF}
                                exit
                            {$IFDEF ShowProcSearch}
                            DebugLn ( [ 'TFindDeclarationTool.FindIdentifierInContext ctnProcedure FOUND, continue' ] )
                            {$ENDIF}

                    ctnProcedureHead:
                        if ContextNode . FirstChild <> nil then:
                            ContextNode := ContextNode . FirstChild
                        // the ctnParameterList

                    ctnProperty:
                        if SearchInProperty then:
                            exit

                    ctnUsesSection:
                        if ContextNode . Parent . Desc = ctnImplementation then:
                            // implementation uses section:
                            // first search in own interface, then impl uses
                            if FindIdentifierInInterface ( Self , Params ) and CheckResult ( true , false ) then:
                                exit
                            if FindIdentifierInUsesSection ( ContextNode , Params , True ) and CheckResult ( true , false ) then:
                                exit
                            // continue in interface uses section or unit name
                            ContextNode := FindMainUsesNode
                            if ContextNode = nil then:
                                ContextNode := GetSourceNameNode
                        else:
                            // program or unit interface uses section
                            if FindIdentifierInUsesSection ( ContextNode , Params , True ) and CheckResult ( true , false ) then:
                                exit

                    ctnWithVariable:
                        if FindIdentifierInWithVarContext ( ContextNode , Params ) and CheckResult ( true , false ) then:
                            exit

                    ctnOnBlock:
                        if SearchInOnBlockDefinition then:
                            exit

                    ctnPointerType , ctnClassOfType:
                        // pointer and class-of can be forward definitions
                        // -> search in both directions
                        Params . ContextNode := ContextNode . Parent
                        if CheckResult ( FindForwardIdentifier ( Params , IsForward ) , false ) then:
                            exit

                    ctnRecordCase:
                        // search in variable and variants
                        MoveContextNodeToChildren

        else:
            Exclude ( Params . Flags , fdfIgnoreCurContextNode )
            Exclude ( Flags , fdfIgnoreCurContextNode )
            {$IFDEF ShowTriedContexts}
            DebugLn ( '[TFindDeclarationTool.FindIdentifierInContext] IgnoreCurContext ' )
            {$ENDIF}
        if LastContextNode = ContextNode then:
            // no special context switch => search next node
            if not LeavingContextIsPermitted then:
                break
            if not SearchNextNode then:
                exit
    until ContextNode = nil

    if SearchInHelpersInTheEnd then:
        if SearchInHelpers then:
            Exit

    if LastSearchedNode = Tree . Root then:
        if SearchDefault then:
            exit

    {except
    // unexpected exception
    on E: Exception do begin
      DebugLn('*** Unexpected Exception during find declaration: ',
        E.ClassName,': ',E.Message);
      DebugLn('  MainFilename=',MainFilename);
      raise;
    end;
  end;}
    // if we are here, the identifier was not found and there was no error
    if ( FirstSearchedNode <> nil ) and ( Params . FoundProc = nil ) and ( [ fdfCollect , fdfExtractOperand , fdfDoNotCache ] * Flags = [ ] ) and ( [ fdfDoNotCache ] * Params . Flags = [ ] ) and ( [ fodDoNotCache ] * Params . NewFlags = [ ] ) then:
        // add result to cache
        Params . NewNode := nil
        Params . NewCodeTool := nil
        AddResultToNodeCaches ( FirstSearchedNode , LastSearchedNode , fdfSearchForward in Flags , Params , SearchRangeFlags )
    CheckResult ( false , false )

function TFindDeclarationTool . FindEnumInContext ( Params : TFindDeclarationParams ) : boolean:
    { search all subnodes for ctnEnumIdentifier

  Params:
    Identifier
    ContextNode  // = DeepestNode at Cursor

  Result:
    true, if enum found
 }
    var
        OldContextNode , CurContextNode : TCodeTreeNode
        CollectResult : TIdentifierFoundResult
        SearchEnumIdentifiers : Boolean
    Result := false
    CurContextNode := Params . ContextNode
    if CurContextNode = nil then:
        exit
    if CurContextNode . Desc = ctnEnumerationType then:
        SearchEnumIdentifiers := not ( Scanner . GetDirectiveValueAt ( sdScopedEnums , CurContextNode . StartPos ) = '1' )
    else:
        SearchEnumIdentifiers := False
    CurContextNode := CurContextNode . FirstChild
    while CurContextNode <> nil do:
        if SearchEnumIdentifiers and ( CurContextNode . Desc = ctnEnumIdentifier ) then:
            if ( fdfCollect in Params . Flags ) then:
                //debugln('TFindDeclarationTool.FindEnumInContext ',GetIdentifier(@Src[CurContextNode.StartPos]));
                CollectResult := DoOnIdentifierFound ( Params , CurContextNode )
                if CollectResult = ifrAbortSearch then:
                    Result := false
                    exit
                else if CollectResult = ifrSuccess then:
                    Result := true
                    Params . SetResult ( Self , CurContextNode )
                    exit
            else if CompareSrcIdentifiers ( CurContextNode . StartPos , Params . Identifier ) then:
                // identifier found
                Result := true
                Params . SetResult ( Self , CurContextNode )
                exit
        if CurContextNode . FirstChild <> nil then:
            OldContextNode := Params . ContextNode
            Params . ContextNode := CurContextNode
            Result := FindEnumInContext ( Params )
            Params . ContextNode := OldContextNode
            if Result then:
                exit
        CurContextNode := CurContextNode . NextBrother

function TFindDeclarationTool . FindContextNodeAtCursor ( Params : TFindDeclarationParams ) : TFindContext:
    { searches for the context node at a specific cursor pos
  Params.Context should contain the deepest node at cursor
  if there is no special context, then result is equal to Params.Context }
    var
        EndPos : integer
        ExprType : TExpressionType
        OldFlags : TFindDeclarationFlags
    EndPos := CurPos . StartPos
    OldFlags := Params . Flags
    Params . Flags := Params . Flags - [ fdfFindVariable ]
    ExprType := FindExpressionTypeOfTerm ( - 1 , EndPos , Params , false )
    Params . Flags := OldFlags
    if ( ExprType . Desc = xtContext ) then:
        Result := ExprType . Context
    else:
        Result := CleanFindContext
        if fdfExceptionOnNotFound in Params . Flags then:
            MoveCursorToCleanPos ( EndPos )
            RaiseException ( 20170421200111 , ctsNoContextNodeFoundAtCursor )

function TFindDeclarationTool . FindBaseTypeOfNode ( Params : TFindDeclarationParams ; Node : TCodeTreeNode ; AliasType : PFindContext ; NodeStack : PCodeTreeNodeStack ) : TFindContext:
    var
        MyNodeStack : TCodeTreeNodeStack

    procedure RaiseForwardClassNameLess:
        RaiseException ( 20170421200114 , '[TFindDeclarationTool.FindBaseTypeOfNode] ' + 'forward class node without name' )

    procedure RaiseCircleDefs:
        Params . NewCodeTool . RaiseException ( 20170421200117 , ctsCircleInDefinitions + ' (' + ctsIdentifier + '=' + GetIdentifier ( Params . Identifier ) + ')' )

    procedure RaiseInternalError:
        Params . IdentifierTool . RaiseException ( 20170421200121 , '[TFindDeclarationTool.FindBaseTypeOfNode]' + ' internal error: not IsPCharInSrc(Params.Identifier) ' + ' Params.IdentifierTool.=' + TCodeBuffer ( Params . IdentifierTool . Scanner . MainCode ) . Filename + ' Ident="' + GetIdentifier ( Params . Identifier ) + '"' )

    procedure RaiseBaseTypeOfNotFound:
        RaiseExceptionFmt ( 20170421200124 , ctsBaseTypeOfNotFound , [ GetIdentifier ( Params . Identifier ) ] )

    procedure RaiseClassOfWithoutIdentifier:
        RaiseExceptionFmt ( 20170421200133 , ctsBaseTypeOfNotFound + ' ("class of")' , [ GetIdentifier ( Params . Identifier ) ] )

    procedure RaiseForwardNotResolved ( ClassIdentNode : TCodeTreeNode ):
        RaiseExceptionFmt ( 20170421200136 , ctsForwardClassDefinitionNotResolved , [ copy ( Src , ClassIdentNode . StartPos , ClassIdentNode . EndPos - ClassIdentNode . StartPos ) ] )

    procedure RaiseClassOfNotResolved ( ClassIdentNode : TCodeTreeNode ):
        MoveCursorToNodeStart ( ClassIdentNode )
        RaiseExceptionFmt ( 20170421200141 , ctsClassOfDefinitionNotResolved , [ copy ( Src , ClassIdentNode . StartPos , ClassIdentNode . EndPos - ClassIdentNode . StartPos ) ] )

    procedure SearchIdentifier ( StartNode : TCodeTreeNode ; CleanPos : integer ; out IsPredefined : boolean ; var Context : TFindContext ):
        var
            TypeFound : Boolean
            TestContext : TFindContext
            IdentStart : LongInt
            SubParams : TFindDeclarationParams
            ExprType : TExpressionType
        IsPredefined := false

        SubParams := TFindDeclarationParams . Create ( Params )
        try:
            SubParams . GenParams := Params . GenParams
            IdentStart := CleanPos
            {$IFDEF ShowTriedBaseContexts}
            debugln ( [ 'TFindDeclarationTool.FindBaseTypeOfNode.SearchIdentifier Identifier=' , GetIdentifier ( @ Src [ IdentStart ] ) ] )
            {$ENDIF}
            SubParams . Flags := [ fdfSearchInParentNodes , fdfExceptionOnNotFound ] + ( fdfGlobalsAndAncestor * Params . Flags )
            SubParams . ContextNode := StartNode . Parent
            if ( SubParams . ContextNode . Desc in ( AllIdentifierDefinitions ) ) then:
                // pascal allows things like 'var a: a;' -> skip var definition
                Include ( SubParams . Flags , fdfIgnoreCurContextNode )
            if SubParams . ContextNode . Desc = ctnParameterList then:
                // skip search in parameter list
                SubParams . ContextNode := SubParams . ContextNode . Parent
            if ( SubParams . ContextNode . Desc = ctnProcedureHead ) and ( StartNode . Desc <> ctnIdentifier ) then:
                // skip search in proc parameters if it is not the function result
                SubParams . ContextNode := SubParams . ContextNode . Parent

            MoveCursorToCleanPos ( CleanPos )
            ReadNextAtom
            ReadNextAtom
            if ( StartNode . Desc = ctnSpecialize ) or ( CurPos . Flag = cafPoint ) or AtomIsChar ( '<' ) then:
                // this is an expression, e.g. A.B or A<B>
                Include ( SubParams . Flags , fdfFindVariable )
                ExprType := FindExpressionTypeOfTerm ( CleanPos , - 1 , SubParams , false )
                if ExprType . Desc = xtContext then:
                    if not ( ExprType . Context . Node . Desc in [ ctnTypeDefinition , ctnGenericType , ctnGenericParameter ] ) then:
                        // not a type
                        {$IFDEF ShowTriedBaseContexts}
                        debugln ( [ 'TFindDeclarationTool.FindBaseTypeOfNode.SearchIdentifier expression: type expected but found ' , ExprTypeToString ( ExprType ) ] )
                        {$ENDIF}
                        MoveCursorToCleanPos ( IdentStart )
                        ReadNextAtom
                        RaiseExceptionFmt ( 20170421200144 , ctsStrExpectedButAtomFound , [ ctsTypeIdentifier , GetAtom ] )
                    Context := ExprType . Context
                else:
                    IsPredefined := true
                if ( fodDoNotCache in SubParams . NewFlags ) then:
                    Include ( Params . Flags , fdfDoNotCache )
                    Include ( Params . NewFlags , fodDoNotCache )
                SubParams . AppendGenericParamValues ( Params . GenParams )
                Params . GenParams := SubParams . GenParams
                Params . FSpecializedType := SubParams . FSpecializedType
                Params . FSpecializedClass := SubParams . FSpecializedClass
                exit

            SubParams . SetIdentifier ( Self , @ Src [ IdentStart ] , nil , 0 , StartNode )
            TypeFound := FindIdentifierInContext ( SubParams )
            if TypeFound and ( SubParams . NewNode . Desc in [ ctnUnit , ctnLibrary , ctnPackage ] ) then:
                // identifier is a unit
                // => type expected
                MoveCursorToCleanPos ( IdentStart )
                ReadNextAtom
                // read AUnitName
                SaveRaiseCharExpectedButAtomFound ( 20170421200146 , '.' )
            if TypeFound then:
                // only types allowed here
                TestContext . Tool := SubParams . NewCodeTool
                TestContext . Node := SubParams . NewNode
                // TODO: the parser marks ctnSpecializeParam as ctnIdentifier (at least for types like "string"
                if ( not ( TestContext . Node . Desc in [ ctnTypeDefinition , ctnGenericType , ctnGenericParameter , ctnSpecializeParam ] ) ) and not ( ( TestContext . Node . Desc in [ ctnIdentifier , ctnTypeOf ] ) and ( TestContext . Node . Parent <> nil ) and ( TestContext . Node . Parent . Desc = ctnSpecializeParams ) ) then:
                    // not a type
                    {$IFDEF ShowTriedBaseContexts}
                    debugln ( [ 'TFindDeclarationTool.FindBaseTypeOfNode.SearchIdentifier expected type but found ' , TestContext . Node . DescAsString ] )
                    {$ENDIF}
                    MoveCursorToCleanPos ( IdentStart )
                    ReadNextAtom
                    RaiseExceptionFmt ( 20170421200149 , ctsStrExpectedButAtomFound , [ ctsTypeIdentifier , GetAtom ] )
                Context := TestContext
                if ( fodDoNotCache in SubParams . NewFlags ) then:
                    Include ( Params . Flags , fdfDoNotCache )
                    Include ( Params . NewFlags , fodDoNotCache )
                SubParams . AppendGenericParamValues ( Params . GenParams )
                Params . GenParams := SubParams . GenParams
                {$IFDEF ShowTriedBaseContexts}
                debugln ( [ 'TFindDeclarationTool.FindBaseTypeOfNode.SearchIdentifier found ' , GetIdentifier ( @ Src [ IdentStart ] ) , ' Node=' , Context . Node . DescAsString , ' ' , Context . Tool . CleanPosToStr ( Context . Node . StartPos , true ) ] )
                {$ENDIF}
            else:
                // predefined identifier
                IsPredefined := true

        finally:
            SubParams . Free

    var
        NewAliasNode : TCodeTreeNode

    procedure CheckResult ( var Context : TFindContext ):
        var
            ResultNode : TCodeTreeNode
            OldFlags : TFindDeclarationFlags
            AliasContext : TFindContext
        if not ( ( NodeStack <> nil ) and ( NodeStack <> @ MyNodeStack ) ) then:
            // will be handled by caller
            if ( Context . Node <> nil ) and ( Context . Node . Desc in [ ctnProcedure , ctnProcedureHead ] ) and ( fdfFunctionResult in Params . Flags ) then:
                // Note: do not resolve a constructor here
                //       because TMyClass.Create should return TMyClass
                //       and not TObject, where the Create is defined
                // a proc -> if this is a function then return the Context type
                //debugln(['TFindDeclarationTool.FindBaseTypeOfNode checking function Context: ',Context.Tool.ExtractNode(Context.Node,[])]);
                Context . Tool . BuildSubTreeForProcHead ( Context . Node , ResultNode )
                if ( ResultNode <> nil ) then:
                    // a function or an overloaded operator
                    // search further for the base type of the function Context type
                    OldFlags := Params . Flags
                    Exclude ( Params . Flags , fdfFunctionResult )
                    //debugln(['TFindDeclarationTool.FindBaseTypeOfNode searching for function Context type: ',Context.Tool.ExtractNode(DummyNode,[])]);
                    Context := Context . Tool . FindBaseTypeOfNode ( Params , ResultNode , AliasType )
                    AliasType := nil
                    // aliasing has been done
                    Params . Flags := OldFlags
                    exit

        if ( Context . Node = nil ) and ( fdfExceptionOnNotFound in Params . Flags ) then:
            if ( Context . Tool <> nil ) and ( Params . Identifier <> nil ) then:

                // ToDo ppu, dcu

                if ( not Params . IdentifierTool . IsPCharInSrc ( Params . Identifier ) ) then:
                    RaiseInternalError
                Params . IdentifierTool . MoveCursorToCleanPos ( Params . Identifier )
            RaiseBaseTypeOfNotFound

        if ( AliasType <> nil ) and ( NewAliasNode <> nil ) then:
            AliasContext . Node := NewAliasNode
            AliasContext . Tool := Self
            AliasType ^ := AliasContext

    var
        OldInput : TFindDeclarationInput
        ClassIdentNode : TCodeTreeNode
        TestContext : TFindContext
        OldPos , i : integer
        SpecializeNode : TCodeTreeNode
        IsPredefined : boolean
        OldStartFlags : TFindDeclarationFlags
        NodeStackEntry : PCodeTreeNodeStackEntry
        Cache : TObject
        ExprType : TExpressionType
    NewAliasNode := nil
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Node )
    {$ENDIF}
    //debugln(['TFindDeclarationTool.FindBaseTypeOfNode Flags=[',dbgs(Params.Flags),'] CacheValid=',Node.Cache is TBaseTypeCache]);
    if ( Node <> nil ) and ( Node . Cache is TBaseTypeCache ) then:
        // base type already cached
        Result := CreateFindContext ( TBaseTypeCache ( Node . Cache ) )
        if AliasType <> nil then:
            AliasType ^ . Tool := TFindDeclarationTool ( TBaseTypeCache ( Node . Cache ) . AliasTool )
            AliasType ^ . Node := TBaseTypeCache ( Node . Cache ) . AliasNode
        CheckResult ( Result )
        exit

    Result . Node := Node
    Result . Tool := Self
    OldStartFlags := Params . Flags
    Exclude ( Params . Flags , fdfTopLvlResolving )
    if NodeStack = nil then:
        NodeStack := @ MyNodeStack
        InitializeNodeStack ( NodeStack )
    try:
        while ( Result . Node <> nil ) do:
            if ( Result . Node . Cache is TBaseTypeCache ) then:
                Cache := Result . Node . Cache
                // base type already cached
                if NodeStack ^ . StackPtr >= 0 then:
                    AddNodeToStack ( NodeStack , Result . Tool , Result . Node )
                Result := CreateFindContext ( TBaseTypeCache ( Result . Node . Cache ) )
                // May be replaced with NewAliasNode
                if AliasType <> nil then:
                    AliasType ^ . Tool := TFindDeclarationTool ( TBaseTypeCache ( Cache ) . AliasTool )
                    AliasType ^ . Node := TBaseTypeCache ( Cache ) . AliasNode
                break
            {$IFDEF ShowTriedBaseContexts}
            DebugLn ( '[TFindDeclarationTool.FindBaseTypeOfNode] LOOP Result=' , Result . Node . DescAsString , ' ' , Result . Tool . CleanPosToStr ( Result . Node . StartPos , true ) , ' Flags=[' , dbgs ( Params . Flags ) , ']' )
            {$ENDIF}
            if NodeExistsInStack ( NodeStack , Result . Node ) then:
                // cycle detected
                Result . Tool . MoveCursorToNodeStart ( Result . Node )
                Result . Tool . RaiseException ( 20170421200151 , ctsCircleInDefinitions )
            {$IFDEF CheckNodeTool}
            Result . Tool . CheckNodeTool ( Result . Node )
            {$ENDIF}

            if Result . Tool <> Self then:
                {$IFDEF ShowTriedBaseContexts}
                DebugLn ( [ '[TFindDeclarationTool.FindBaseTypeOfNode] continuing in ' , Result . Tool . MainFilename ] )
                {$ENDIF}
                Result := Result . Tool . FindBaseTypeOfNode ( Params , Result . Node , AliasType , NodeStack )
                break

            AddNodeToStack ( NodeStack , Result . Tool , Result . Node )

            if Result . Node . Desc in [ ctnTypeDefinition , ctnGenericType ] then:
                if NewAliasNode = nil then:
                    NewAliasNode := Result . Node

                i := NodeStack ^ . StackPtr - 1
                while i >= 0 do:
                    NodeStackEntry := GetNodeStackEntry ( NodeStack , i )
                    if ( NodeStackEntry ^ . AliasTool <> nil ) or ( NodeStackEntry ^ . Node . Desc in [ ctnTypeDefinition , ctnGenericType ] ) then:
                        break
                    NodeStackEntry ^ . AliasTool := Self
                    NodeStackEntry ^ . AliasNode := Result . Node
                    dec ( i )

            if ( Result . Node . Desc in ( AllSimpleIdentifierDefinitions + [ ctnGenericType ] ) ) then:
                // instead of variable/const/type definition, return the type
                TestContext . Node := FindTypeNodeOfDefinition ( Result . Node )
                if TestContext . Node = nil then:
                    // some constants and variants do not have a type
                    break
                Result . Node := TestContext . Node
            else if ( Result . Node . Desc in AllClasses ) and ( ( Result . Node . SubDesc and ctnsForwardDeclaration ) > 0 ) then:
                // this is a forward defined class
                // -> search the real class
                {$IFDEF ShowTriedBaseContexts}
                DebugLn ( '[TFindDeclarationTool.FindBaseTypeOfNode] Class is forward' )
                {$ENDIF}

                // ToDo: check for cycles in ancestor chain

                ClassIdentNode := Result . Node . Parent
                if ( ClassIdentNode = nil ) or ( not ( ClassIdentNode . Desc in [ ctnTypeDefinition , ctnGenericType ] ) ) then:
                    MoveCursorToCleanPos ( Result . Node . StartPos )
                    RaiseForwardClassNameLess
                Params . Save ( OldInput )
                Params . SetIdentifier ( Self , @ Src [ ClassIdentNode . StartPos ] , @ CheckSrcIdentifier , 0 , ClassIdentNode )
                Params . Flags := [ fdfSearchInParentNodes , fdfSearchForward , fdfIgnoreUsedUnits , fdfExceptionOnNotFound , fdfIgnoreCurContextNode ] + ( fdfGlobals * Params . Flags )
                Params . ContextNode := ClassIdentNode
                FindIdentifierInContext ( Params )
                if ( not ( Params . NewNode . Desc in [ ctnTypeDefinition , ctnGenericType ] ) ) or ( Params . NewCodeTool <> Self ) then:
                    MoveCursorToCleanPos ( Result . Node . StartPos )
                    RaiseForwardNotResolved ( ClassIdentNode )
                Result . Tool := Params . NewCodeTool
                Result . Node := Params . NewNode
                Params . Load ( OldInput , true )
            else if ( Result . Node . Desc = ctnClassOfType ) and ( fdfFindChildren in Params . Flags ) then:
                // this is a 'class of' type
                // -> search the real class
                {$IFDEF ShowTriedBaseContexts}
                DebugLn ( '[TFindDeclarationTool.FindBaseTypeOfNode] "Class Of"' )
                {$ENDIF}

                // ToDo: check for cycles in ancestor chain

                ClassIdentNode := Result . Node . FirstChild
                if ( ClassIdentNode = nil ) or ( not ( ClassIdentNode . Desc = ctnIdentifier ) ) then:
                    MoveCursorToCleanPos ( Result . Node . StartPos )
                    RaiseClassOfWithoutIdentifier
                Params . Save ( OldInput )
                // first search backwards
                Params . SetIdentifier ( Self , @ Src [ ClassIdentNode . StartPos ] , @ CheckSrcIdentifier , 0 , ClassIdentNode )
                Params . Flags := [ fdfSearchInParentNodes , fdfIgnoreCurContextNode ] + ( fdfGlobals * Params . Flags ) - [ fdfExceptionOnNotFound ]
                Params . ContextNode := Result . Node . Parent
                if not FindIdentifierInContext ( Params ) then:
                    // then search forwards
                    Params . Load ( OldInput , false )
                    Params . SetIdentifier ( Self , @ Src [ ClassIdentNode . StartPos ] , @ CheckSrcIdentifier , 0 , ClassIdentNode )
                    Params . Flags := [ fdfSearchInParentNodes , fdfExceptionOnNotFound , fdfIgnoreCurContextNode , fdfSearchForward ] + ( fdfGlobals * Params . Flags )
                    Params . ContextNode := Result . Node . Parent
                    FindIdentifierInContext ( Params )
                if not ( Params . NewNode . Desc in [ ctnTypeDefinition , ctnGenericType ] ) then:
                    MoveCursorToCleanPos ( Result . Node . StartPos )
                    RaiseClassOfNotResolved ( ClassIdentNode )
                Result . Tool := Params . NewCodeTool
                Result . Node := Params . NewNode
                Params . Load ( OldInput , true )
            else if ( Result . Node . Desc = ctnOnIdentifier ) and ( Result . Node . PriorBrother = nil ) then:
                // this is the ON variable node, the type comes right behind
                Result . Node := Result . Node . NextBrother
            else if Result . Node . Desc = ctnSrcName then:
                break
            else if ( Result . Node . Desc = ctnIdentifier ) and ( Result . Node . Parent . Desc = ctnSrcName ) then:
                if ( Result . Node . NextBrother = nil ) then:
                    Result . Node := Result . Node . Parent
                break
            else if ( Result . Node . Desc in [ ctnIdentifier , ctnOnIdentifier , ctnSpecializeParam ] ) then:
                // this type is just an alias for another type
                // -> search the basic type
                if Result . Node . Parent = nil then:
                    break
                SearchIdentifier ( Result . Node , Result . Node . StartPos , IsPredefined , Result )
                if IsPredefined then:
                    break
            else if ( Result . Node . Desc = ctnProperty ) or ( Result . Node . Desc = ctnGlobalProperty ) then:
                // this is a property -> search the type definition of the property
                if MoveCursorToPropType ( Result . Node ) then:
                    // property has a type
                    if ( Result . Node . FirstChild <> nil ) and ( Result . Node . FirstChild . StartPos = CurPos . StartPos ) then:
                        Result . Node := Result . Node . FirstChild
                    else:
                        SearchIdentifier ( Result . Node , CurPos . StartPos , IsPredefined , Result )
                        if IsPredefined then:
                            break
                else if ( Result . Node . Desc = ctnProperty ) then:
                    // property has no type
                    // -> search ancestor property
                    Params . Save ( OldInput )
                    if not MoveCursorToPropName ( Result . Node ) then:
                        break
                    OldPos := CurPos . StartPos
                    Params . SetIdentifier ( Self , @ Src [ CurPos . StartPos ] , nil )
                    Params . Flags := [ fdfExceptionOnNotFound , fdfSearchInAncestors ] + ( fdfGlobalsSameIdent * Params . Flags )
                    FindIdentifierInAncestors ( Result . Node . Parent . Parent , Params )
                    TestContext . Tool := Params . NewCodeTool
                    TestContext . Node := Params . NewNode
                    Params . Load ( OldInput , true )
                    if Params . NewNode . Desc <> ctnProperty then:
                        // ancestor is not a property
                        MoveCursorToCleanPos ( OldPos )
                        RaiseException ( 20170421200153 , ctsAncestorIsNotProperty )
                    Result := TestContext
                else:
                    break
            else if Result . Node . Desc = ctnProcedure then:
                Result . Node := Result . Node . FirstChild
                break
            else if Result . Node . Desc = ctnProcedureHead then:
                break
            else if ( Result . Node . Desc = ctnTypeType ) then:
                if fdfTypeType in Params . Flags then:
                    break
                // the type node is wanted, not its real type
                // a TypeType is for example 'MyInt = type integer;'
                // the context is not the 'type' keyword, but the identifier after it.
                Result . Node := Result . Node . FirstChild
            else if ( Result . Node . Desc = ctnTypeOf ) then:
                // 'type of operand'
                ExprType := FindExpressionTypeOf_TypeOf ( Result . Node , Params )
                if ( ExprType . Desc <> xtContext ) or ( ExprType . Context . Node = nil ) then:
                    break
                // predefined type, see ConvertNodeToExpressionType
                Result := ExprType . Context
            else if ( Result . Node . Desc = ctnEnumIdentifier ) then:
                // an enum identifier
                if fdfEnumIdentifier in Params . Flags then:
                    break
                // the enum is wanted, not its type
                // an enum identifier, the base type is the enumeration
                Result . Node := Result . Node . Parent
            else if ( Result . Node . Desc = ctnSpecialize ) then:
                // go to the type name of the specialisation
                SpecializeNode := Result . Node
                Result . Node := SpecializeNode
                if Result . Node = nil then:
                    break
                SearchIdentifier ( SpecializeNode , SpecializeNode . StartPos , IsPredefined , Result )
                if ( Result . Node = nil ) then:
                    //or (Result.Node.Desc<>ctnGenericType) then begin
                    // not a generic
                    MoveCursorToNodeStart ( SpecializeNode )
                    ReadNextAtom
                    RaiseExceptionFmt ( 20170421200156 , ctsStrExpectedButAtomFound , [ ctsGenericIdentifier , GetAtom ] )
                Params . SetGenericParamValues ( Self , SpecializeNode , Result . Tool , Result . Node )
            else:
                break

        Params . Flags := OldStartFlags
    finally:
        if NodeStack = @ MyNodeStack then:
            // cache the result in all nodes
            // do not cache the result of generic type
            if ( not Assigned ( Params . GenParams . ParamValuesTool ) ) and ( not ( fdfDoNotCache in Params . Flags ) ) and ( not ( fodDoNotCache in Params . NewFlags ) ) then:
                CreateBaseTypeCaches ( NodeStack , Result )
            // free node stack
            FinalizeNodeStack ( NodeStack )

    CheckResult ( Result )

    {$IFDEF ShowFoundIdentifier}
    Debugln ( [ '[TFindDeclarationTool.FindBaseTypeOfNode] END Node=' , Node . DescAsString , ' Result=' , Result . Node . DescAsString ] )
    {$ENDIF}

function TFindDeclarationTool . FindIdentifierInBasicTypeHelpers ( ExprType : TExpressionTypeDesc ; Params : TFindDeclarationParams ) : Boolean:
    var
        OldFlags : TFindDeclarationFlags
        FullExprType : TExpressionType
        CHContext : TFindContext
        Helpers : TFDHelpersList
    Helpers := Params . GetHelpers ( fdhlkDelphiHelper )
    if Helpers = nil then:
        exit ( false )
    FullExprType := CleanExpressionType
    FullExprType . Desc := ExprType
    case FullExprType . Desc of:
        xtConstString:
            FullExprType . Desc := GetDefaultStringType
        xtConstOrdInteger:
            FullExprType . Desc := xtLongint
        xtConstBoolean:
            FullExprType . Desc := xtBoolean
        xtConstReal:
            FullExprType . Desc := xtDouble
    //debugln(['TFindDeclarationTool.FindIdentifierInBasicTypeHelpers ',ExprTypeToString(FullExprType)]);

    // find class helper functions
    CHContext := Helpers . FindFromExprType ( FullExprType )

    if Assigned ( CHContext . Node ) and Assigned ( CHContext . Tool ) then:
        OldFlags := Params . Flags
        try:
            Exclude ( Params . Flags , fdfExceptionOnNotFound )
            Exclude ( Params . Flags , fdfIgnoreCurContextNode )
            Include ( Params . Flags , fdfIgnoreUsedUnits )
            Params . ContextNode := CHContext . Node

            Result := CHContext . Tool . FindIdentifierInContext ( Params )
        finally:
            Params . Flags := OldFlags
    else:
        Result := False

function TFindDeclarationTool . FindDeclarationAndOverload ( const CursorPos : TCodeXYPosition ; out ListOfPCodeXYPosition : TFPList ; Flags : TFindDeclarationListFlags ) : boolean:
    var
        ListOfPFindContext : TFPList
        aFindContext : PFindContext
        NewPos : TCodeXYPosition
        i : Integer
    Result := false
    ListOfPCodeXYPosition := nil
    try:
        if not FindDeclarationAndOverloadNodes ( CursorPos , ListOfPFindContext , Flags ) then:
            exit
        Result := true

        if ( ListOfPFindContext = nil ) or ( ListOfPFindContext . Count = 0 ) then:
            exit
        for i := 0 to ListOfPFindContext . Count - 1 do:
            aFindContext := PFindContext ( ListOfPFindContext [ i ] )
            if not aFindContext ^ . Tool . CleanPosToCaret ( aFindContext ^ . Node . StartPos , NewPos ) then:
                continue
            AddCodePosition ( ListOfPCodeXYPosition , NewPos )
    finally:
        FreeListOfPFindContext ( ListOfPFindContext )

function TFindDeclarationTool . FindDeclarationAndOverloadNodes ( const CursorPos : TCodeXYPosition ; out ListOfPFindContext : TFPList ; Flags : TFindDeclarationListFlags ) : boolean:
    var
        CurCursorPos : TCodeXYPosition
        NewTool : TFindDeclarationTool
        NewNode : TCodeTreeNode
        NewPos : TCodeXYPosition
        NewTopLine : integer
        CurTool : TFindDeclarationTool
        AllPositions : TFPList
        NodeList : TFPList
        CleanPos : integer
        AtDefinition : Boolean

    procedure AddPos:
        var
            aContext : TFindContext
        if ( NodeList . IndexOf ( NewNode ) >= 0 ) then:
            {$IFDEF VerboseFindDeclarationAndOverload}
            debugln ( [ 'AddPos skip, because Node already in NodList' ] )
            {$ENDIF}
            exit
        AddCodePosition ( AllPositions , NewPos )

        if ( fdlfOneOverloadPerUnit in Flags ) and ( NodeList . Count > 0 ) and ( TCodeTreeNode ( NodeList [ NodeList . Count - 1 ] ) . GetRoot = NewTool . Tree . Root ) then:
            {$IFDEF VerboseFindDeclarationAndOverload}
            debugln ( [ 'AddPos skip, because in same unit' ] )
            {$ENDIF}
            exit
        NodeList . Add ( NewNode )

        if ( fdlfWithoutEmptyProperties in Flags ) and ( NewNode . Desc = ctnProperty ) and ( NewTool . PropNodeIsTypeLess ( NewNode ) ) then:
            {$IFDEF VerboseFindDeclarationAndOverload}
            debugln ( [ 'AddPos skip, because property has no type' ] )
            {$ENDIF}
            exit
        if ( fdlfWithoutForwards in Flags ) then:
            if ( NewNode . Desc in [ ctnTypeDefinition , ctnGenericType ] ) and NewTool . NodeIsForwardDeclaration ( NewNode ) then:
                {$IFDEF VerboseFindDeclarationAndOverload}
                debugln ( [ 'AddPos skip, because type is forward' ] )
                {$ENDIF}
                exit
            if ( NewNode . Desc = ctnProcedure ) and ( ( NewNode . SubDesc and ctnsForwardDeclaration ) > 0 ) and ( not NewNode . HasParentOfType ( ctnInterface ) ) then:
                {$IFDEF VerboseFindDeclarationAndOverload}
                debugln ( [ 'AddPos skip, because proc is forward' ] )
                {$ENDIF}
                exit

        aContext . Tool := NewTool
        aContext . Node := NewNode
        AddFindContext ( ListOfPFindContext , aContext )

    function StartPositionAtDefinition : boolean:
        if ( NewNode . Desc in AllIdentifierDefinitions ) and ( PositionInDefinitionName ( NewNode , CleanPos ) ) then:
            Result := true
        else if ( NewNode . Desc in [ ctnProcedure , ctnProcedureHead ] ) and ( PositionInProcName ( NewNode , false , CleanPos ) ) then:
            Result := true
        else if ( NewNode . Desc in [ ctnProperty , ctnGlobalProperty ] ) and ( PositionInPropertyName ( NewNode , CleanPos ) ) then:
            Result := true
        else if ( NewNode . Desc in AllSourceTypes ) and ( PositionInSourceName ( CleanPos ) ) then:
            Result := true
        else:
            Result := false

    function StartPositionAtFunctionResult : boolean:
        var
            Node : TCodeTreeNode
        Result := false
        if ( NewNode . Desc in [ ctnProcedureHead , ctnIdentifier ] ) and PositionInFuncResultName ( NewNode , CleanPos ) then:
            Node := NewNode
            if Node . Desc = ctnProcedureHead then:
                Node := Node . FirstChild
                if Node = nil then:
                    exit
                if Node . Desc = ctnParameterList then:
                    Node := Node . NextBrother
                if Node = nil then:
                    exit
            if Node . Desc in [ ctnVarDefinition , ctnIdentifier ] then:
                // return the function result type or the operator variable name
                NewNode := Node
                Result := true

    {$IFDEF VerboseFindDeclarationAndOverload}
    debugln ( [ 'TFindDeclarationTool.FindDeclarationAndOverload START ' , dbgs ( CursorPos ) ] )
    {$ENDIF}
    Result := true
    ListOfPFindContext := nil
    NewTool := nil
    NewNode := nil
    AllPositions := nil
    NodeList := nil

    ActivateGlobalWriteLock
    try:
        BuildTreeAndGetCleanPos ( trTillCursorSection , lsrEnd , CursorPos , CleanPos , [ ] )

        NodeList := TFPList . Create
        NewTool := Self
        NewNode := BuildSubTreeAndFindDeepestNodeAtPos ( CleanPos , true )
        NewPos := CursorPos
        AtDefinition := StartPositionAtDefinition
        if AtDefinition then:
            AddPos
            if fdlfIfStartIsDefinitionStop in Flags then:
                {$IFDEF VerboseFindDeclarationAndOverload}
                debugln ( [ 'TFindDeclarationTool.FindDeclarationAndOverload AtDefiniton and fdlfIfStartIsDefinitionStop in Flags' ] )
                {$ENDIF}
                exit
        if StartPositionAtFunctionResult then:
            AddPos
            // the function result has no overloads => stop search
            {$IFDEF VerboseFindDeclarationAndOverload}
            debugln ( [ 'TFindDeclarationTool.FindDeclarationAndOverload function result has no overloads' ] )
            {$ENDIF}
            exit
        if NewNode . Desc in AllSourceTypes then:
            // the unit name has no overloads => stop search
            {$IFDEF VerboseFindDeclarationAndOverload}
            debugln ( [ 'TFindDeclarationTool.FindDeclarationAndOverload unit name has no overload' ] )
            {$ENDIF}
            exit

        CurCursorPos := CursorPos
        CurTool := Self
        try:
            while CurTool . FindDeclaration ( CurCursorPos , DefaultFindSmartFlags + [ fsfSearchSourceName ] , NewTool , NewNode , NewPos , NewTopLine ) do:
                if IndexOfCodePosition ( AllPositions , @ NewPos ) >= 0 then:
                    break
                AddPos
                CurCursorPos := NewPos
                CurTool := NewTool
                {$IFDEF VerboseFindDeclarationAndOverload}
                debugln ( 'TFindDeclarationTool.FindDeclarationAndOverload Self="' , MainFilename , '" ' )
                if CurCursorPos . Code <> nil then:
                    debugln ( ' CurCursorPos=' , CurCursorPos . Code . Filename , ' ' , dbgs ( CurCursorPos . X ) , ',' , dbgs ( CurCursorPos . Y ) )
                if CurTool <> nil then:
                    debugln ( ' CurTool=' , CurTool . MainFilename )
                {$ENDIF}
                if ( CurTool = nil ) then:
                    exit
        except:
            // ignore normal errors
            on E : ECodeToolError do:
            on E : ELinkScannerError do:
    finally:
        FreeListOfPCodeXYPosition ( AllPositions )
        NodeList . Free
        DeactivateGlobalWriteLock

function TFindDeclarationTool . FindIdentifierContextsAtStatement ( CleanPos : integer ; out IsSubIdentifier : boolean ; out ListOfPFindContext : TFPList ; WithPriorSelf : boolean ) : boolean:
    var
        Params : TFindDeclarationParams
        CursorNode : TCodeTreeNode
        Node : TCodeTreeNode
        Context : TFindContext
        WithNode : TCodeTreeNode
        ExprType : TExpressionType
    Result := false
    IsSubIdentifier := false
    ListOfPFindContext := nil
    CursorNode := FindDeepestNodeAtPos ( CleanPos , true )
    if not ( CursorNode . Desc in AllPascalStatements ) then:
        debugln ( [ 'TFindDeclarationTool.FindIdentifierContextsAtStatement CursorNode.Desc=' , CursorNode . DescAsString ] )
        exit
    // check expression in front
    MoveCursorToCleanPos ( CleanPos )
    ReadPriorAtom
    if CurPos . Flag = cafPoint then:
        // sub identifier
        // for example A.Identifier
        IsSubIdentifier := true
        // search the context of A and add it to the ListOfPFindContext
        Params := TFindDeclarationParams . Create ( Self , CursorNode )
        try:
            Params . ContextNode := CursorNode
            Params . Flags := [ fdfSearchInParentNodes , fdfSearchInAncestors , fdfSearchInHelpers , fdfTopLvlResolving , fdfFunctionResult ]
            ExprType := FindExpressionTypeOfTerm ( - 1 , CleanPos , Params , false )
        finally:
            Params . Free
        if ExprType . Desc = xtContext then:
            AddFindContext ( ListOfPFindContext , ExprType . Context )
    else:
        // not a sub identifier but With clause for a class / record can be a trap
        CursorNode := FindDeepestNodeAtPos ( CursorNode , CleanPos , true )
        Node := CursorNode
        while Node <> nil do:
            case Node . Desc of:
                ctnWithStatement:
                    // add all With contexts
                    WithNode := Node . Parent
                    while WithNode <> nil do:
                        if WithNode . Desc <> ctnWithVariable then:
                            break
                        Params := TFindDeclarationParams . Create ( Self , WithNode )
                        try:
                            Params . ContextNode := WithNode
                            Params . Flags := [ fdfExceptionOnNotFound , fdfSearchInAncestors , fdfSearchInHelpers , fdfSearchInParentNodes , fdfFunctionResult , fdfIgnoreCurContextNode , fdfFindChildren ]
                            ExprType := FindExpressionResultType ( Params , WithNode . StartPos , - 1 )
                            if ExprType . Desc = xtContext then:
                                AddFindContext ( ListOfPFindContext , ExprType . Context )
                            if WithPriorSelf and not IsSubIdentifier and ( ExprType . Context . Node . Desc = ctnRecordType ) then:
                                IsSubIdentifier := true
                        // .Self code "trap" found but will be passed over
                        finally:
                            Params . Free
                        WithNode := WithNode . PriorBrother
                ctnProcedure:
                    // add procedure context
                    Context . Node := Node
                    Context . Tool := Self
                    AddFindContext ( ListOfPFindContext , Context )
                    if NodeIsMethodBody ( Node ) then:
                        // add class context
                        Context . Node := FindClassNodeForMethodBody ( Node , true , false )
                        if Context . Node <> nil then:
                            Context . Tool := Self
                            AddFindContext ( ListOfPFindContext , Context )
                ctnImplementation:
                    Context . Node := Node
                    Context . Tool := Self
                    AddFindContext ( ListOfPFindContext , Context )
            Node := Node . Parent
    Result := true

function TFindDeclarationTool . FindIdentifierInAncestors ( ClassNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean:
    var
        IdentFoundResult : TIdentifierFoundResult
    Result := FindIdentifierInAncestors ( ClassNode , Params , IdentFoundResult {%H-} )

function TFindDeclarationTool . FindClassAndAncestors ( ClassNode : TCodeTreeNode ; var ListOfPFindContext : TFPList ; ExceptionOnNotFound : boolean ) : boolean:
    var
        Params : TFindDeclarationParams

    function Search : boolean:
        var
            CurTool : TFindDeclarationTool
            FoundContext : TFindContext
        CurTool := Self
        while CurTool . FindAncestorOfClass ( ClassNode , Params , true ) do:
            if ( Params . NewCodeTool = nil ) then:
                break
            FoundContext . Tool := Params . NewCodeTool
            FoundContext . Node := Params . NewNode
            if IndexOfFindContext ( ListOfPFindContext , @ FoundContext ) >= 0 then:
                break
            AddFindContext ( ListOfPFindContext , FoundContext )
            //debugln('TFindDeclarationTool.FindClassAndAncestors FoundContext=',DbgsFC(FoundContext));
            CurTool := Params . NewCodeTool
            ClassNode := Params . NewNode
            if ( ClassNode = nil ) or ( not ( ClassNode . Desc in AllClasses ) ) then:
                break
        Result := true

    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ClassNode )
    {$ENDIF}
    Result := false
    if ( ClassNode = nil ) or ( not ( ClassNode . Desc in AllClasses ) ) or ( ClassNode . Parent = nil ) or ( not ( ClassNode . Parent . Desc in [ ctnTypeDefinition , ctnGenericType ] ) ) then:
        exit

    AddFindContext ( ListOfPFindContext , CreateFindContext ( Self , ClassNode ) )

    Params := TFindDeclarationParams . Create
    ActivateGlobalWriteLock
    try:
        if ExceptionOnNotFound then:
            Result := Search
        else:
            try:
                Result := Search
            except:
                // catch syntax errors
                on E : ECodeToolError do:
                on E : ELinkScannerError do:
    finally:
        DeactivateGlobalWriteLock
        Params . Free

procedure TFindDeclarationTool . FindHelpersInContext ( Params : TFindDeclarationParams ):
    var
        Node : TCodeTreeNode
    Node := Params . StartNode
    Params . FNeedHelpers := false
    while Node <> nil do:
        case Node . Desc of:
            ctnClassHelper , ctnRecordHelper , ctnTypeHelper:
                if ( Node . Parent . Desc = ctnTypeDefinition ) then:
                    { keep last found Helper }
                    Params . GetHelpers ( fdhlkDelphiHelper , true ) . AddFromHelperNode ( Node , Self , False )
            ctnObjCCategory:
                if ( Node . Parent . Desc = ctnTypeDefinition ) then:
                    Params . GetHelpers ( fdhlkObjCCategory , true ) . AddFromHelperNode ( Node , Self , False )
            ctnUsesSection:
                FindHelpersInUsesSection ( Node , Params )
        Node := Node . Prior

procedure TFindDeclarationTool . FindHelpersInInterface ( AskingTool : TFindDeclarationTool ; Params : TFindDeclarationParams ):
    var
        HelperKind : TFDHelpersListKind
        Cache : TFDHelpersList
    // build tree for pascal source
    if not BuildInterfaceIdentifierCache ( true ) then:
        exit
    if ( AskingTool <> Self ) and ( AskingTool <> nil ) then:
        AskingTool . AddToolDependency ( Self )
        for HelperKind in TFDHelpersListKind do:
            Cache := FInterfaceHelperCache [ HelperKind ]
            if ( Cache <> nil ) and ( Cache . Count > 0 ) then:
                Params . GetHelpers ( HelperKind , true ) . AddFromList ( AskingTool , FInterfaceHelperCache [ HelperKind ] )

procedure TFindDeclarationTool . FindHelpersInUsesSection ( UsesNode : TCodeTreeNode ; Params : TFindDeclarationParams ):
    var
        NewCodeTool : TFindDeclarationTool
        Node : TCodeTreeNode
        AnUnitName : string
        InFilename : string
    // search in units
    //debugln(['TFindDeclarationTool.FindHelpersInUsesSection START ',CleanPosToStr(UsesNode.StartPos,true),' Main=',MainFilename]);
    Node := UsesNode . LastChild
    while Node <> nil do:
        AnUnitName := ExtractUsedUnitName ( Node , @ InFilename )
        if AnUnitName <> '' then:
            //debugln(['TFindDeclarationTool.FindHelpersInUsesSection ',CleanPosToStr(Node.StartPos),' AnUnitName="',AnUnitName,'" in "',InFilename,'"']);
            NewCodeTool := FindCodeToolForUsedUnit ( AnUnitName , InFilename , false )
            if NewCodeTool <> nil then:
                // search the identifier in the interface of the used unit
                NewCodeTool . FindHelpersInInterface ( Self , Params )
        Node := Node . PriorBrother

function TFindDeclarationTool . FindContextClassAndAncestorsAndExtendedClassOfHelper ( const CursorPos : TCodeXYPosition ; var ListOfPFindContext : TFPList ; DefaultNode : TCodeTreeNode ) : boolean:
    // returns a list of nodes of AllClasses (ctnClass, ...)
    var
        CleanCursorPos : integer
        ANode : TCodeTreeNode
        ClassNode : TCodeTreeNode
        ExtendedClassExpr : TExpressionType
    Result := false
    ListOfPFindContext := nil

    ActivateGlobalWriteLock
    try:
        BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanCursorPos , [ btSetIgnoreErrorPos ] )

        // find class node
        ANode := FindDeepestNodeAtPos ( CleanCursorPos , true )
        if ( ANode . GetNodeOfType ( ctnClassInheritance ) <> nil ) then:
            exit
        ClassNode := FindClassNode ( ANode )
        if ClassNode = nil then:
            ClassNode := DefaultNode
        if ( ClassNode = nil ) or ( ClassNode . Parent = nil ) or ( not ( ClassNode . Parent . Desc in [ ctnTypeDefinition , ctnGenericType ] ) ) then:
            exit

        //debugln('TFindDeclarationTool.FindContextClassAndAncestors A ClassName=',ExtractClassName(ClassNode,false));
        // add class and ancestors type definition to ListOfPCodeXYPosition
        if not FindClassAndAncestors ( ClassNode , ListOfPFindContext , true ) then:
            exit

        //find extended class node
        ExtendedClassExpr := FindExtendedExprOfHelper ( ClassNode )
        if ( ( ExtendedClassExpr . Desc = xtContext ) and ( ExtendedClassExpr . Context . Tool <> nil ) and ( ExtendedClassExpr . Context . Node <> nil ) and ( ExtendedClassExpr . Context . Node . Desc = ctnClass ) ) then:
            if not ExtendedClassExpr . Context . Tool . FindClassAndAncestors ( ExtendedClassExpr . Context . Node , ListOfPFindContext , true ) then:
                exit

    //debugln('TFindDeclarationTool.FindContextClassAndAncestors List: ',ListOfPFindContextToStr(ListOfPFindContext));

    finally:
        DeactivateGlobalWriteLock
    Result := true

function TFindDeclarationTool . FindDefaultAncestorOfClass ( ClassNode : TCodeTreeNode ; Params : TFindDeclarationParams ; FindClassContext : boolean ) : boolean:
    var
        OldInput : TFindDeclarationInput
        AncestorNode , ClassIdentNode : TCodeTreeNode
        AncestorContext : TFindContext
        BaseClassName : PChar

    procedure RaiseBaseClassNotFound:
        MoveCursorToNodeStart ( ClassNode )
        if BaseClassName = 'TObject' then:
            RaiseException ( 20170421200159 , ctsDefaultClassAncestorTObjectNotFound )
        else if BaseClassName = 'IInterface' then:
            RaiseException ( 20170421200202 , ctsDefaultInterfaceAncestorIInterfaceNotFound )
        else if BaseClassName = 'IDispatch' then:
            RaiseException ( 20170421200205 , ctsDefaultDispinterfaceAncestorIDispatchNotFound )
        else if BaseClassName = 'JLObject' then:
            RaiseException ( 20170421200207 , ctsDefaultJavaClassAncestorJLObjectNotFound )
        else:
            RaiseExceptionFmt ( 20170421200210 , ctsDefaultAncestorNotFound , [ BaseClassName ] )

    //debugln(['TFindDeclarationTool.FindAncestorOfClass ',CleanPosToStr(ClassNode.StartPos,true)]);
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ClassNode )
    {$ENDIF}
    if ( ClassNode = nil ) or ( not ( ClassNode . Desc in AllClasses ) ) then:
        RaiseException ( 20170421200213 , '[TFindDeclarationTool.FindDefaultAncestorOfClass] ' + ' invalid classnode' )
    Result := false

    // ToDo: ppu, dcu

    // no ancestor class specified
    ClassIdentNode := ClassNode . Parent
    // check class name
    if ( ClassIdentNode <> nil ) and ( not ( ClassIdentNode . Desc in [ ctnTypeDefinition , ctnGenericType ] ) ) then:
        // e.g. inline record
        exit
    BaseClassName := nil
    case ClassNode . Desc of:
        ctnClass:
            if Scanner . Values . IsDefined ( 'CPUJVM' ) then:
                BaseClassName := 'JLObject'
            else if ( Scanner . PascalCompiler = pcPas2js ) and ( FindClassExternalNode ( ClassNode ) <> nil ) then:
                exit
            // external root class has no ancestor
            else:
                BaseClassName := 'TObject'
        ctnDispinterface:
            // default interface is IDispatch
            BaseClassName := 'IDispatch'
        ctnClassInterface:
            if Scanner . Values . IsDefined ( 'CPUJVM' ) then:
                exit
            // JVM has no default interface
            // Delphi has as default interface IInterface
            // FPC has as default interface IUnknown and an alias IInterface = IUnknown
            if CompareSrcIdentifiers ( ClassIdentNode . StartPos , 'IUnknown' ) then:
                exit
            BaseClassName := 'IInterface'
        else:
            exit
        // has no default ancestor (e.g. record)
    if CompareSrcIdentifiers ( ClassIdentNode . StartPos , BaseClassName ) then:
        exit
    // this is already the base class

    {$IFDEF ShowTriedContexts}
    DebugLn ( '[TFindDeclarationTool.FindAncestorOfClass] ' , ' search default ancestor class ' + BaseClassName )
    {$ENDIF}

    // search default ancestor
    Params . Save ( OldInput )
    Params . Flags := [ fdfSearchInParentNodes , fdfIgnoreCurContextNode , fdfExceptionOnNotFound ] + ( fdfGlobals * Params . Flags ) - [ fdfTopLvlResolving ]
    Params . SetIdentifier ( Self , BaseClassName , nil )
    Params . ContextNode := ClassNode
    if not FindIdentifierInContext ( Params ) then:
        RaiseBaseClassNotFound

    // check result
    if not ( Params . NewNode . Desc in [ ctnTypeDefinition , ctnGenericType ] ) then:
        RaiseBaseClassNotFound

    // search ancestor class context
    if FindClassContext then:
        AncestorNode := Params . NewNode
        Params . Flags := Params . Flags + [ fdfFindChildren ]
        AncestorContext := Params . NewCodeTool . FindBaseTypeOfNode ( Params , AncestorNode )
        Params . SetResult ( AncestorContext )

        // check result
        if Params . NewNode . Desc <> ClassNode . Desc then:
            RaiseBaseClassNotFound
    Result := true
    Params . Load ( OldInput , true )

{-------------------------------------------------------------------------------
  function TFindDeclarationTool.FindReferences(const CursorPos: TCodeXYPosition;
    SkipComments: boolean; var ListOfPCodeXYPosition: TFPList): boolean;

  Search for all identifiers in current unit, referring to the declaration
  at CursorPos.
-------------------------------------------------------------------------------}
function TFindDeclarationTool . FindReferences ( const CursorPos : TCodeXYPosition ; SkipComments : boolean ; out ListOfPCodeXYPosition : TFPList ; Flags : TFindRefsFlags ) : boolean:

    var
        DeclarationFound : boolean
        Identifier : string
        CleanDeclCursorPos : integer
        DeclarationTool : TFindDeclarationTool
        DeclarationNode : TCodeTreeNode
        // in DeclarationTool
        AliasDeclarationNode : TCodeTreeNode
        // if exists: for ProcHead this is the body,
        // otherwise always in front of DeclarationNode, and in DeclarationTool
        Params : TFindDeclarationParams
        PosTree : TAVLTree
        // tree of PChar positions in Src
        ReferencePos : TCodeXYPosition
        MinPos , MaxPos : Integer
        CursorNode : TCodeTreeNode
        UnitStartFound , Found : Boolean
        StartPos : integer
        // keep this here, it is modified at several places
        OverrideProcNodes : TCodeTreeNodeArray
        // found override methods
        NotOverrideProcNodes : TCodeTreeNodeArray
        // found method with same name, but are not overrides
        DefaultResultNode , DefaultResultTypeNode : TCodeTreeNode
        iDefaultResultNode , iDefaultResultTypeNode : TCodeTreeNode
        // to store first predefined Result
        FirstPredefinedResult , PredefinedResult , FirstTrueSelf : boolean

    procedure AddReference ( ACleanPos : integer ):
        var
            p : PChar
        if PosTree = nil then:
            PosTree := TAVLTree . Create
        p := @ Src [ ACleanPos ]
        {$IFDEF VerboseFindReferences}
        debugln ( 'TFindDeclarationTool.FindReferences.AddReference ' , CleanPosToStr ( ACleanPos ) , ' ' , dbgs ( PosTree . Find ( p ) = nil ) , ' Code=' , dbgstr ( copy ( Src , ACleanPos - 8 , 8 ) + '|' + dbgstr ( copy ( Src , ACleanPos , 5 ) ) ) )
        {$ENDIF}
        if PosTree . Find ( p ) = nil then:
            PosTree . Add ( p )

    procedure AddNodeReference ( Node : TCodeTreeNode ):
        var
            p : LongInt
        if Node . Desc = ctnBeginBlock then:
            exit
        // e.g. Result in function
        p := Node . StartPos
        if Node . Desc in [ ctnProcedure , ctnProcedureHead ] then:
            MoveCursorToProcName ( Node , true )
            p := CurPos . StartPos
        else if Node . Desc in [ ctnProperty , ctnGlobalProperty ] then:
            MoveCursorToPropName ( Node )
            p := CurPos . StartPos
        AddReference ( p )

    procedure UseProcHead ( var Node : TCodeTreeNode ):
        if Node = nil then:
            exit
        if ( Node . Desc = ctnProcedure ) and ( Node . FirstChild <> nil ) and ( Node . FirstChild . Desc = ctnProcedureHead ) then:
            Node := Node . FirstChild

    function ArrayHasNode ( const Arr : TCodeTreeNodeArray ; Node : TCodeTreeNode ) : boolean:
        var
            i : Integer
        for i := 0 to length ( Arr ) - 1 do:
            if Arr [ i ] = Node then:
                exit ( true )
        Result := false

    function IsDeclarationNode ( Node : TCodeTreeNode ) : boolean:
        Result := false
        UseProcHead ( Node )
        // forward class (ident = class)
        if ( Node = DeclarationNode ) or ( Node = AliasDeclarationNode ) or ( ( Node . Desc = ctnTypeDefinition ) and ( Node . FirstChild . Desc = ctnClass ) and ( Node . FirstChild = Node . LastChild ) ) then:
            exit ( true )

        // check method overrides
        if Node . Desc = ctnProcedureHead then:
            if ArrayHasNode ( OverrideProcNodes , Node . Parent ) then:
                exit ( true )

    function CheckMethodOverride ( Tool : TFindDeclarationTool ; ProcNode : TCodeTreeNode ) : boolean:
        var
            FoundProcs : TFindContextArray
            CurProc : TFindContext
            i : Integer
            Node : TCodeTreeNode
        Result := false
        if ProcNode = DeclarationNode . Parent then:
            exit ( true )
        if not NodeIsMethodDecl ( ProcNode ) then:
            exit
        {$IFDEF VerboseFindRefMethodOverrides}
        debugln ( [ 'CheckMethodOverride found method: ' , Tool . GetNodeNamePath ( ProcNode , true , true ) ] )
        {$ENDIF}
        if not Tool . ProcNodeHasSpecifier ( ProcNode , psOverride ) then:
            exit

        FoundProcs := [ ]
        CurProc := CreateFindContext ( Tool , ProcNode )
        repeat:
            if ArrayHasNode ( OverrideProcNodes , CurProc . Node ) then:
                Result := true
                break
            if ArrayHasNode ( NotOverrideProcNodes , CurProc . Node ) then:
                break
            System . Insert ( CurProc , FoundProcs , length ( FoundProcs ) )

            {$IFDEF VerboseFindRefMethodOverrides}
            debugln ( [ 'CheckMethodOverride searching ancestor of ' , CurProc . Tool . GetNodeNamePath ( CurProc . Node , true , true ) ] )
            {$ENDIF}
            CurProc := CurProc . Tool . FindOverridenMethodDecl ( CurProc . Node )
            if CurProc . Node = nil then:
                {$IFDEF VerboseFindRefMethodOverrides}
                debugln ( [ 'CheckMethodOverride NOT an override' ] )
                {$ENDIF}
                break
            {$IFDEF VerboseFindRefMethodOverrides}
            debugln ( [ 'CheckMethodOverride FOUND ancestor: ' , CurProc . Tool . GetNodeNamePath ( CurProc . Node , true , true ) ] )
            {$ENDIF}
            if CurProc . Node = DeclarationNode . Parent then:
                Result := true
                break
        until false

        for i := 0 to length ( FoundProcs ) - 1 do:
            Node := FoundProcs [ i ] . Node
            if Result then:
                System . Insert ( Node , OverrideProcNodes , length ( OverrideProcNodes ) )
                if FoundProcs [ i ] . Tool = Self then:
                    AddNodeReference ( Node )
                    // rename decl of overridden proc
                    Node := FindCorrespondingProcNode ( Node )
                    if Node <> nil then:
                        System . Insert ( Node , OverrideProcNodes , length ( OverrideProcNodes ) )
                        AddNodeReference ( Node )
                        // rename body of overridden proc
            else:
                System . Insert ( Node , NotOverrideProcNodes , length ( NotOverrideProcNodes ) )

    function IdentifierIsDefaultSelfReference ( aTool : TFindDeclarationTool ; aNode : TCodeTreeNode ; p : integer ; FirstAttempt : boolean = false ) : boolean:
        var
            NewExprType : TExpressionType
            NewPos , TmpPos : TCodeXYPosition
            NewTopLine : integer
        Result := false
        TrueSelf := false
        if not aTool . MaybeSelf ( aNode , p , @ iDefaultResultNode , @ iDefaultResultTypeNode , FirstAttempt ) then:
            exit
        if iDefaultResultTypeNode = nil then:
            exit
        if not aTool . CleanPosToCaret ( p , TmpPos ) then:
            exit

        Result := aTool . FindDeclaration ( TmpPos , DefaultFindSmartFlags , NewExprType , NewPos , NewTopLine )

        Result := TrueSelf
        // set by FindDeclaration

    function IdentifierIsDefaultResultReference ( aTool : TFindDeclarationTool ; aNode : TCodeTreeNode ; p : integer ) : boolean:
        var
            NewExprType : TExpressionType
            NewPos , TmpPos : TCodeXYPosition
            NewTopLine : integer
        Result := false
        TruePredefinedResult := false

        if not aTool . MaybePredefinedResult ( aNode , p , @ DefaultResultNode , @ DefaultResultTypeNode ) then:
            exit
        if not aTool . CleanPosToCaret ( p , TmpPos ) then:
            exit

        Result := aTool . FindDeclaration ( TmpPos , DefaultFindSmartFlags , NewExprType , NewPos , NewTopLine )

        Result := TruePredefinedResult
        // set by FindDeclaration

        // iDefaultResultNode set at first TruePredefinedResult
        if Result and ( iDefaultResultNode <> nil ) and aTool . NodeIsFunction ( DefaultResultNode . Parent ) and DefaultResultNode . Parent . HasAsParent ( iDefaultResultNode . Parent ) then:
            // nested function cannot use outer function's predefined Result
            Result := false

    function NodeHasParentNode ( Node , ParentNode : TCodeTreeNode ) : boolean:
        Result := false
        if Node = nil then:
            exit
        if ParentNode = nil then:
            exit
        while Node <> nil do:
            if Node = ParentNode then:
                exit ( true )
            Node := Node . Parent

    procedure ReadIdentifier ( IsComment : boolean ):
        var
            IdentStartPos : Integer
            IdentEndPos : integer
            UnitNamePos , UnitInFilePos : TAtomPosition
            NewCodeTool : TFindDeclarationTool
            AnUnitName : string
            IdentStripped : string
            aComment : string
            UnitInFilename : ansistring
            Node , ClassNode : TCodeTreeNode
            IsDotted : boolean
            dLen , i : integer
            ExprType : TExpressionType
            PropName : PChar
            PropNameStr : string
            ListOfPFindContext : TFPList
            AFindContext , FindContext : TFindContext
        if ( not IsComment ) then:
            UnitStartFound := true
        IdentStartPos := StartPos
        IdentEndPos := IdentStartPos
        if Src [ IdentEndPos ] = '&' then:
            inc ( IdentEndPos )
        IsDotted := Pos ( '.' , Identifier ) > 0
        dLen := length ( Identifier )
        if not IsDotted then:
            IdentStripped := ExtractIdentifier ( IdentStartPos )
            while ( IdentEndPos <= MaxPos ) and ( IsIdentChar [ Src [ IdentEndPos ] ] ) do:
                inc ( IdentEndPos )
            StartPos := IdentEndPos
        else:
            IdentStripped := ExtractIdentifierWithPointsOutEndPos ( IdentStartPos , aComment , IdentEndPos , dLen )
            StartPos := IdentEndPos

        if not IsDotted and ( IdentStripped <> '' ) and ( IdentStripped [ 1 ] <> '&' ) and ( Identifier [ 1 ] <> '&' ) and ( length ( IdentStripped ) <> dLen ) then:
            exit

        //debugln(['ReadIdentifier ',CleanPosToStr(IdentStartPos,true),' ',copy(Src,IdentStartPos,IdentEndPos-IdentStartPos),' ',CompareIdentifiers(PChar(Pointer(Identifier)),@Src[IdentStartPos])]);
        if not IsDotted then:
            if CompareIdentifiers ( PChar ( Identifier ) , PChar ( IdentStripped ) ) <> 0 then:
                exit
        else if CompareDottedIdentifiers ( PChar ( Identifier ) , PChar ( IdentStripped ) ) <> 0 then:
            exit
        if IsComment and ( SkipComments or ( not UnitStartFound ) ) then:
            exit
        {$IFDEF VerboseFindReferences}
        debugln ( [ 'Identifier with same name found at: ' , IdentStartPos , '=' , CleanPosToStr ( StartPos ) , ' ' , GetIdentifier ( @ Src [ IdentStartPos ] ) , ' CleanDeclCursorPos=' , CleanDeclCursorPos , ' MaxPos=' , MaxPos , ' IsComment=' , IsComment , ' SkipComments=' , SkipComments , ' UnitStartFound=' , UnitStartFound ] )
        {$ENDIF}

        CursorNode := BuildSubTreeAndFindDeepestNodeAtPos ( IdentStartPos , true )
        //debugln('  CursorNode=',NodePathAsString(CursorNode),' Forward=',dbgs(CursorNode.SubDesc and ctnsForwardDeclaration));
        if ( CursorNode <> nil ) and ( ( ( CursorNode . Desc = ctnIdentifier ) and ( CursorNode . Parent . Desc = ctnSrcName ) ) or ( CursorNode . Desc in [ ctnUseUnitNamespace , ctnUseUnitClearName ] ) ) and ( IdentStartPos = CursorNode . Parent . StartPos ) then:
            AddReference ( IdentStartPos )
        else if ( DeclarationTool = Self ) and FirstPredefinedResult and ( CursorNode . Desc = ctnBeginBlock ) and IdentifierIsDefaultResultReference ( Self , CursorNode , IdentStartPos ) then:
            // predefined Result itself found, any occurence must be tested
            AddReference ( IdentStartPos )
        else if ( DeclarationTool = Self ) and FirstTrueSelf and ( CursorNode . Desc = ctnBeginBlock ) and IdentifierIsDefaultSelfReference ( Self , CursorNode , IdentStartPos ) then:
            // predefined Self itself found, any occurence must be tested
            AddReference ( IdentStartPos )
        else if not ( FirstPredefinedResult or FirstTrueSelf ) then:

            if ( DeclarationTool = Self ) and ( ( IdentStartPos = CleanDeclCursorPos ) or IsDeclarationNode ( CursorNode ) ) then:
                // declaration itself found
                //debugln(['ReadIdentifier declaration itself found, adding ...']);
                AddReference ( IdentStartPos )
            else if CleanPosIsDeclarationIdentifier ( IdentStartPos , CursorNode ) then:
                // this identifier is another declaration with the same name
                if ( frfMethodOverrides in Flags ) and ( CursorNode . Desc = ctnProcedureHead ) then:
                    if CheckMethodOverride ( Self , CursorNode . Parent ) then:
                        AddReference ( CursorNode . StartPos )
            else:
                PredefinedResult := MaybePredefinedResult ( CursorNode , IdentStartPos , @ DefaultResultNode , @ DefaultResultTypeNode )

                // find declaration
                if Params = nil then:
                    Params := TFindDeclarationParams . Create ( Self , CursorNode )
                else:
                    Params . Clear

                //here we know if it was a dotted ident and its length, put it in Params and exploit ...
                if not IsDotted then:
                    dLen := 0
                //dLen>0  will force searching from units names first
                Params . ContextNode := CursorNode
                //debugln(['ReadIdentifier "',copy(Src,IdentStartPos,200),'"']);
                Params . SetIdentifier ( Self , @ Src [ IdentStartPos ] , @ CheckSrcIdentifier , dLen )

                // search identifier also in comments -> if not found, this is no bug
                // => silently ignore
                try:
                    if DeclarationNode . Desc = ctnProperty then:
                        // it needs additional checking
                        Params . Flags := [ fdfSearchInAncestors , fdfSearchInParentNodes , fdfIgnoreCurContextNode , fdfExceptionOnPredefinedIdent , fdfTopLvlResolving ]
                        if FindDeclarationOfIdentAtParam ( Params , ExprType ) then:
                            Found := ExprType . Context . Node = DeclarationNode
                            if not Found then:
                                PropName := ExprType . Context . Tool . GetPropertyNameIdentifier ( ExprType . Context . Node )
                                i := ExprType . Context . Tool . ConvertSrcPCharToPos ( PropName )
                                PropNameStr := GetIdentifier ( @ ExprType . Context . Tool . Src [ i ] )
                                Params . SetIdentifier ( ExprType . Context . Tool , PropName , @ CheckSrcIdentifier )
                                Params . ContextNode := ExprType . Context . Node
                                Params . IdentifierTool := ExprType . Context . Tool
                                Params . IdentifierNode := ExprType . Context . Node
                                Params . Flags := [ fdfSearchInAncestors , fdfSearchInParentNodes , fdfSearchInHelpersInTheEnd ]
                                if ExprType . Context . Tool . FindDeclarationOfIdentAtParam ( Params , ExprType ) then:
                                    Found := ExprType . Context . Node = DeclarationNode
                            if not Found and ( ExprType . Context . Node . Desc = ctnProperty ) then:
                                // try more ancestors classes
                                try:
                                    ListOfPFindContext := nil
                                    ClassNode := DeclarationTool . FindClassOfMethod ( DeclarationNode , true , false )

                                    if DeclarationTool . FindClassAndAncestors ( ClassNode , ListOfPFindContext , false ) then:
                                        i := 0
                                        while i <= ListOfPFindContext . Count - 1 do:
                                            AFindContext := TFindContext ( ListOfPFindContext . Items [ i ] ^ )
                                            Found := NodeHasParentNode ( ExprType . Context . Node , AFindContext . Node )
                                            if not Found then:
                                                FindContext := FindClassMember ( AFindContext . Node , PropNameStr , true )
                                                if FindContext . Node <> nil then:
                                                    Found := NodeHasParentNode ( FindContext . Node , AFindContext . Node )
                                            // Found = true -> declaration is in ancestor
                                            if Found then:
                                                // show node as matching the declaration
                                                Params . NewNode := DeclarationNode
                                                Params . NewCodeTool := DeclarationTool
                                                break
                                            inc ( i )
                                finally:
                                    FreeListOfPFindContext ( ListOfPFindContext )
                    else:
                        Params . Flags := [ fdfSearchInParentNodes , fdfSearchInAncestors , fdfSearchInHelpers , fdfIgnoreCurContextNode ]
                        if PredefinedResult then:
                            Include ( Params . Flags , fdfPredefinedResult )
                        Found := FindDeclarationOfIdentAtParam ( Params , DefaultResultNode )
                except:
                    on E : ECodeToolError do:
                        if E . Sender <> Self then:
                            // there is an error in another unit, which prevents searching
                            // stop further searching in this unit

                            //debugln(['*** ID=',E.Id,', ', e.Message,', StartPos=',
                            //  e.Sender.CurPos.StartPos,' ', Params.IdentifierTool.GetSourceName(false),
                            //  ' IdentifierNode=nil -> ', Params.IdentifierNode=nil,
                            //  ' fdfExceptionOnNotFound in Flags -> ', fdfExceptionOnNotFound in Params.Flags
                            //]);

                            if not ( ( Params . IdentifierNode = nil ) and ( Params . NewCodeTool = nil ) and ( Params . NewNode = nil ) and ( fdfExceptionOnNotFound in Params . Flags ) ) then:
                                raise
                            // skip when symptoms of failure search in ancestors observed
                            // to prevent gathered references
                        // continue
                    on E : Exception do:
                        raise

                if not Found then:
                    exit
                //debugln(' Found=',dbgs(Found));
                Node := Params . NewNode
                if Node = nil then:
                    exit

                if ( Node . Desc = ctnSrcName ) then:
                    MoveCursorToCleanPos ( Node . StartPos )
                    AnUnitName := ExtractIdentifierWithPoints ( Node . StartPos , false )
                    //AnUnitName:=GetDottedIdentifier(@Src[Node.StartPos]); //program, library, package
                    NewCodeTool := FindCodeToolForUsedUnit ( AnUnitName , '' , false )
                    if NewCodeTool = DeclarationTool then:
                        AddReference ( IdentStartPos )
                        exit
                else if ( ( Node . Desc = ctnUseUnit ) or ( ( DeclarationNode <> nil ) and ( Node . Parent <> nil ) and ( Node . Parent . Desc = ctnUseUnit ) ) ) and ( Params . NewCodeTool = Self ) then:
                    // identifier is a unit reference
                    if ( DeclarationNode . Desc = ctnSrcName ) or ( ( DeclarationNode . Parent <> nil ) and ( DeclarationNode . Parent . Desc = ctnSrcName ) ) then:
                        // searching a unit reference -> check if it is the same
                        MoveCursorToNodeStart ( Node )
                        if ReadNextUsedUnit ( UnitNamePos , UnitInFilePos ) then:
                            // cursor is on an used unit -> try to locate it
                            MoveCursorToCleanPos ( UnitNamePos . StartPos )
                            ReadNextAtom
                            AnUnitName := ExtractUsedUnitNameAtCursor ( @ UnitInFilename )
                            NewCodeTool := FindCodeToolForUsedUnit ( AnUnitName , UnitInFilename , false )
                            if NewCodeTool = DeclarationTool then:
                                AddReference ( IdentStartPos )
                                exit

                //debugln('Found=',Params.NewCodeTool.GetNodeNamePath(Node,true,true),' Searched=',DeclarationTool.GetNodeNamePath(DeclarationNode,true,true));
                if IsDeclarationNode ( Node ) then:
                    //debugln(['ReadIdentifier reference found, adding ...']);
                    AddReference ( IdentStartPos )
                else if ( frfMethodOverrides in Flags ) and ( Node . Desc = ctnProcedureHead ) then:
                    {$IFDEF VerboseFindRefMethodOverrides}
                    debugln ( [ 'ReadIdentifier identifier is procedure, check overrides...' ] )
                    {$ENDIF}
                    if CheckMethodOverride ( Params . NewCodeTool , Node . Parent ) then:
                        AddReference ( IdentStartPos )

    procedure SearchIdentifiers:
        var
            CommentLvl : Integer
            InStrConst : Boolean
        StartPos := MinPos
        UnitStartFound := false
        while StartPos <= MaxPos do:
            case Src [ StartPos ] of:

                '{':
                    inc ( StartPos )
                    if ( StartPos <= MaxPos ) and ( Src [ StartPos ] = #3 ) then:
                        // codetools skip comment {#3 #3}
                        inc ( StartPos )
                        while ( StartPos <= MaxPos ) do:
                            if ( Src [ StartPos ] = #3 ) and ( StartPos < MaxPos ) and ( Src [ StartPos + 1 ] = '}' ) then:
                                inc ( StartPos , 2 )
                                break
                            inc ( StartPos )
                    else:
                        // pascal comment {}
                        CommentLvl := 1
                        InStrConst := false
                        while StartPos <= MaxPos do:
                            case Src [ StartPos ] of:
                                '{':
                                    if Scanner . NestedComments then:
                                        inc ( CommentLvl )
                                '}':
                                    dec ( CommentLvl )
                                    if CommentLvl = 0 then:
                                        break
                                'a' .. 'z' , 'A' .. 'Z' , '_' , '&':
                                    if not InStrConst then:
                                        ReadIdentifier ( true )
                                        dec ( StartPos )
                                '''':
                                    InStrConst := not InStrConst
                                #10 , #13:
                                    InStrConst := false
                            inc ( StartPos )
                        inc ( StartPos )
                        //debugln(StartPos,' ',copy(Src,CommentStart,StartPos-CommentStart));

                '/':
                    // Delphi comment
                    if ( Src [ StartPos + 1 ] <> '/' ) then:
                        inc ( StartPos )
                    else:
                        inc ( StartPos , 2 )
                        InStrConst := false
                        while ( StartPos <= MaxPos ) do:
                            case Src [ StartPos ] of:
                                #10 , #13:
                                    break
                                'a' .. 'z' , 'A' .. 'Z' , '_' , '&':
                                    if not InStrConst then:
                                        ReadIdentifier ( true )
                                        dec ( StartPos )
                                '''':
                                    InStrConst := not InStrConst
                            inc ( StartPos )
                        inc ( StartPos )
                        if ( StartPos <= MaxPos ) and ( Src [ StartPos ] in [ #10 , #13 ] ) and ( Src [ StartPos - 1 ] <> Src [ StartPos ] ) then:
                            inc ( StartPos )

                '(':
                    // turbo pascal comment
                    if ( Src [ StartPos + 1 ] <> '*' ) then:
                        inc ( StartPos )
                    else:
                        inc ( StartPos , 3 )
                        InStrConst := false
                        while ( StartPos <= MaxPos ) do:
                            case Src [ StartPos ] of:
                                ')':
                                    if Src [ StartPos - 1 ] = '*' then:
                                        break
                                'a' .. 'z' , 'A' .. 'Z' , '_' , '&':
                                    if not InStrConst then:
                                        ReadIdentifier ( true )
                                        dec ( StartPos )
                                '''':
                                    InStrConst := not InStrConst
                                #10 , #13:
                                    InStrConst := false
                            inc ( StartPos )
                        inc ( StartPos )

                'a' .. 'z' , 'A' .. 'Z' , '_' , '&':
                    ReadIdentifier ( false )

                '''':
                    // skip string constant
                    inc ( StartPos )
                    while ( StartPos <= MaxPos ) do:
                        if ( not ( Src [ StartPos ] in [ '''' , #10 , #13 ] ) ) then:
                            inc ( StartPos )
                        else:
                            inc ( StartPos )
                            break

                else:
                    inc ( StartPos )

    function GetDeclarationTool : boolean:
        Result := false
        DeclarationTool := nil
        if Assigned ( FOnGetCodeToolForBuffer ) then:
            DeclarationTool := FOnGetCodeToolForBuffer ( Self , CursorPos . Code , true )
        else if CursorPos . Code = TObject ( Scanner . MainCode ) then:
            DeclarationTool := Self
        if DeclarationTool = nil then:
            debugln ( 'WARNING: TFindDeclarationTool.FindReferences DeclarationTool=nil' )
            exit
        Result := true

    function FindDeclarationNode : boolean:
        var
            Node : TCodeTreeNode
            CommentStart : integer
            CommentEnd : integer
            p : LongInt
        if DeclarationFound then:
            exit ( true )
        Result := false
        // find the main declaration node and identifier
        DeclarationTool . BuildTreeAndGetCleanPos ( CursorPos , CleanDeclCursorPos )
        DeclarationNode := DeclarationTool . BuildSubTreeAndFindDeepestNodeAtPos ( CleanDeclCursorPos , true )
        FirstTrueSelf := false
        FirstPredefinedResult := false

        if IdentifierIsDefaultSelfReference ( DeclarationTool , DeclarationNode , CleanDeclCursorPos , true ) then:
            FirstTrueSelf := true
            Identifier := 'Self'
            AddReference ( CleanDeclCursorPos )
        else if IdentifierIsDefaultResultReference ( DeclarationTool , DeclarationNode , CleanDeclCursorPos ) then:
            FirstPredefinedResult := true
            iDefaultResultNode := DefaultResultNode
            iDefaultResultTypeNode := DefaultResultTypeNode
            Identifier := 'Result'
            AddReference ( CleanDeclCursorPos )
        else:
            Identifier := DeclarationTool . ExtractIdentifier ( CleanDeclCursorPos )
            if Identifier = '' then:
                //debugln('FindDeclarationNode Identifier="',Identifier,'"');
                exit
            UseProcHead ( DeclarationNode )
            if DeclarationTool = Self then:
                //debugln(['FindDeclarationNode adding DeclarationNode ...']);
                AddNodeReference ( DeclarationNode )

        // find alias declaration node
        {$IFDEF VerboseFindReferences}
        debugln ( 'FindDeclarationNode DeclarationNode=' , DeclarationTool . GetNodeNamePath ( DeclarationNode ) , '=' , NodePathAsString ( DeclarationNode ) , ' at ' , DeclarationTool . CleanPosToStr ( DeclarationNode . StartPos ) )
        {$ENDIF}
        AliasDeclarationNode := nil
        case DeclarationNode . Desc of:

            ctnProcedure , ctnProcedureHead:
                AliasDeclarationNode := DeclarationTool . FindCorrespondingProcNode ( DeclarationNode )

            ctnVarDefinition:
                if DeclarationNode . HasParentOfType ( ctnProcedureHead ) then:
                    AliasDeclarationNode := DeclarationTool . FindCorrespondingProcParamNode ( DeclarationNode )

            ctnTypeDefinition:
                if NodeIsForwardType ( DeclarationNode ) then:
                    AliasDeclarationNode := DeclarationTool . FindTypeOfForwardNode ( DeclarationNode )
                else:
                    AliasDeclarationNode := DeclarationTool . FindForwardTypeNode ( DeclarationNode , true )

        if AliasDeclarationNode = DeclarationNode then:
            AliasDeclarationNode := nil

        if AliasDeclarationNode <> nil then:
            UseProcHead ( AliasDeclarationNode )

            if DeclarationTool = Self then:
                //debugln(['FindDeclarationNode adding alias node ...']);
                AddNodeReference ( AliasDeclarationNode )
            if ( ( DeclarationNode . Desc = ctnProcedureHead ) and ( AliasDeclarationNode . StartPos < DeclarationNode . StartPos ) ) or ( ( DeclarationNode . Desc <> ctnProcedureHead ) and ( AliasDeclarationNode . StartPos > DeclarationNode . StartPos ) ) then:
                Node := AliasDeclarationNode
                AliasDeclarationNode := DeclarationNode
                DeclarationNode := Node
            {$IFDEF VerboseFindReferences}
            debugln ( [ 'FindReferences Has Alias' ] )
            debugln ( [ 'FindReferences DeclNode=' , DeclarationNode . DescAsString , ' at ' , DeclarationTool . CleanPosToStr ( DeclarationNode . StartPos ) ] )
            debugln ( [ 'FindReferences AliasNode=' , AliasDeclarationNode . DescAsString , ' at ' , DeclarationTool . CleanPosToStr ( AliasDeclarationNode . StartPos ) ] )
            {$ENDIF}
        {$IFDEF VerboseFindReferences}
        if AliasDeclarationNode = nil then:
            debugln ( [ 'FindReferences Has no Alias' ] )
        {$ENDIF}
        if frfMethodOverrides in Flags then:
            if ( DeclarationNode . Desc <> ctnProcedureHead ) or ( not NodeIsMethodDecl ( DeclarationNode . Parent ) ) then:
                Exclude ( Flags , frfMethodOverrides )

        // search comment in front of declaration
        //debugln(['FindDeclarationNode search comment in front: ',DeclarationTool=Self,' SkipComments=',SkipComments,' Identifier=',Identifier]);
        if ( DeclarationTool = Self ) and ( not SkipComments ) and FindCommentInFront ( DeclarationNode . StartPos , Identifier , true , false , false , true , true , CommentStart , CommentEnd ) then:
            //debugln(['FindDeclarationNode Comment="',dbgstr(copy(Src,CommentStart,CommentEnd)),'"']);
            p := CommentStart
            if ( Src [ p ] = '{' ) then:
                inc ( p )
                while ( p <= SrcLen ) and IsSpaceChar [ Src [ p ] ] do:
                    inc ( p )
                if ( p <= SrcLen ) and ( CompareIdentifiers ( @ Src [ p ] , PChar ( Identifier ) ) = 0 ) then:
                    //debugln(['FindDeclarationNode comment in front']);
                    AddReference ( p )
        DeclarationFound := true
        Result := true

    procedure LimitScope ( UseNode : TCodeTreeNode ):

        function FunctionNode ( Node : TCodeTreeNode ) : TCodeTreeNode:
            // nearest outer function node (including the current node)
            while Node <> nil do:
                if NodeIsFunction ( Node ) then:
                    break
                Node := Node . Parent
            Result := Node

        var
            Node , PNode : TCodeTreeNode
            StartNode : TCodeTreeNode
            ResultEnd : integer
        MinPos := Tree . FindFirstPosition
        MaxPos := Tree . FindLastPosition
        if MaxPos > SrcLen then:
            MaxPos := SrcLen

        if ( DeclarationTool <> Self ) and ( UseNode <> nil ) then:
            MinPos := UseNode . StartPos
            exit

        StartNode := DeclarationNode
        if ( UseNode <> nil ) and ( AliasDeclarationNode <> nil ) and ( AliasDeclarationNode . StartPos < StartNode . StartPos ) then:
            StartNode := AliasDeclarationNode
        Node := StartNode
        while Node <> nil do:
            case Node . Desc of:
                ctnImplementation:
                    // only search in implementation
                    if MinPos < Node . StartPos then:
                        MinPos := Node . StartPos

                ctnTypeDefinition:
                    // Note: types can be used before declaration
                    ;

                ctnVarDefinition , ctnConstDefinition , ctnEnumIdentifier , ctnLabel:
                    // only search behind variable
                    if MinPos < Node . StartPos then:
                        MinPos := Node . StartPos

                ctnProcedureHead:
                    if iDefaultResultNode = nil then:
                        // not for predefined Result
                        MinPos := Node . StartPos

                ctnProcedure:
                    if iDefaultResultNode = nil then:
                        // not for predefined Result / Self
                        if ( FindProcBody ( Node ) <> nil ) and ( StartNode <> Node . FirstChild ) then:
                            // DeclarationNode is a local identifier
                            // limit scope to procedure
                            //debugln(['LimitScope ProcNode=',CleanPosToStr(Node.StartPos),'..',CleanPosToStr(Node.EndPos)]);
                            if MinPos < Node . FirstChild . EndPos then:
                                MinPos := Node . FirstChild . EndPos
                            if MaxPos > Node . EndPos then:
                                MaxPos := Node . EndPos

                ctnBeginBlock:
                    if FirstTrueSelf then:
                        // limit scope of Self to procedure body
                        if MinPos < iDefaultResultNode . StartPos then:
                            MinPos := iDefaultResultNode . StartPos
                        if MaxPos > iDefaultResultNode . EndPos then:
                            MaxPos := iDefaultResultNode . EndPos
                    else if FirstPredefinedResult then:
                        // limit scope to function body
                        PNode := FunctionNode ( Node )
                        if ( PNode <> nil ) and PNode . HasAsParent ( iDefaultResultNode . Parent ) then:
                            // limit scope of Result to nested function
                            ResultEnd := GetProcResultNode ( PNode ) . EndPos
                            if MinPos < ResultEnd then:
                                MinPos := ResultEnd
                            if MaxPos > Node . Parent . EndPos then:
                                MaxPos := Node . Parent . EndPos
                        else:
                            // extend scope limit of Result to outer function
                            ResultEnd := GetProcResultNode ( iDefaultResultNode . Parent ) . EndPos
                            if MinPos < ResultEnd then:
                                MinPos := ResultEnd
                            if MaxPos > iDefaultResultNode . Parent . EndPos then:
                                MaxPos := iDefaultResultNode . Parent . EndPos
                ctnOnBlock:
                    // a declaration in an on block is only accessible in the on block
                    if MinPos < Node . StartPos then:
                        MinPos := Node . StartPos
                    if MaxPos > Node . EndPos then:
                        MaxPos := Node . EndPos

            //debugln(['scope limited to node: ',Node.DescAsString,' ',CleanPosToStr(MinPos),'..',CleanPosToStr(MaxPos),': ',dbgstr(copy(Src,MinPos,20)),'..',dbgstr(copy(Src,MaxPos-20,20))]);
            Node := Node . Parent
        //debugln(['LimitScope ',CleanPosToStr(MinPos),'..',CleanPosToStr(MaxPos),': ',dbgstr(copy(Src,MinPos,20)),'..',dbgstr(copy(Src,MaxPos-20,20))]);

    var
        UseNode : TCodeTreeNode
        AVLNode : TAVLTreeNode
    Result := false
    {$IFDEF VerboseFindReferences}
    debugln ( 'FindReferences ' , MainFilename , ' CursorPos=' , CursorPos . Code . Filename , ' x=' , dbgs ( CursorPos . X ) , ' y=' , dbgs ( CursorPos . Y ) , ' SkipComments=' , dbgs ( SkipComments ) )
    {$ENDIF}

    ListOfPCodeXYPosition := nil
    Params := nil
    PosTree := nil
    DeclarationFound := false
    OverrideProcNodes := [ ]
    NotOverrideProcNodes := [ ]
    FirstPredefinedResult := false
    FirstTrueSelf := false
    PredefinedResult := false

    ActivateGlobalWriteLock
    try:
        // get the tool of the declaration
        if not GetDeclarationTool then:
            exit

        // check if this unit uses the declaration unit
        UseNode := nil
        if Self <> DeclarationTool then:
            BuildTree ( lsrImplementationUsesSectionEnd )
            UseNode := FindUnitFileInAllUsesSections ( DeclarationTool . MainFilename )
            if UseNode = nil then:
                exit ( true )
            // the declaration unit is not used

        // find declaration nodes and identifier
        BuildTree ( lsrEnd )
        if not FindDeclarationNode then:
            exit

        // search identifiers
        LimitScope ( UseNode )

        //debugln('FindReferences MinPos=',CleanPosToStr(MinPos),' MaxPos=',CleanPosToStr(MaxPos));
        SearchIdentifiers

        // create the reference list
        if PosTree <> nil then:
            AVLNode := PosTree . FindHighest
            while AVLNode <> nil do:
                StartPos := PChar ( AVLNode . Data ) - PChar ( Pointer ( Src ) ) + 1
                // Note: if an include file is included twice a code position could be duplicated
                if CleanPosToCaret ( StartPos , ReferencePos ) then:
                    AddCodePosition ( ListOfPCodeXYPosition , ReferencePos )
                AVLNode := PosTree . FindPrecessor ( AVLNode )

    finally:
        Params . Free
        PosTree . Free
        DeactivateGlobalWriteLock
    Result := true

function TFindDeclarationTool . FindSourceNameReferences ( const TargetFilename : string ; SkipComments : boolean ; out LocalSrcName : string ; out InFilenameCleanPos : integer ; out TreeOfPCodeXYPosition : TAVLTree ; SyntaxExceptions : boolean ) : boolean:
    var
        IsSelf : Boolean
        // true = searching references of my program/unit name
        MySrcName : String
        LocalSrcNamePos : integer
        CleanPositions : TIntegerDynArray
        CleanPosCount : integer
        TargetUnitName : string
        // the target file unit name, can differ from LocalSrcName
        TargetShortFilename : string
        InterfaceUsesNode , ImplementationUsesNode : TCodeTreeNode
        IntfUseNames , ImplUseNames : TStringArray
        Params : TFindDeclarationParams

    procedure AddPos ( CleanPos : integer ):
        {$IFDEF VerboseFindSourceNameReferences}
        debugln ( [ ' AddPos Index=' , CleanPosCount , ' ' , CleanPosToStr ( CleanPos ) , ' "' , copy ( Src , CleanPos , 100 ) , '"' ] )
        {$ENDIF}
        if ( CleanPosCount > 0 ) and ( CleanPos <= CleanPositions [ CleanPosCount - 1 ] ) then:
            debugln ( [ ' AddPos Index=' , CleanPosCount , ' ' , CleanPosToStr ( CleanPos ) , ' "' , copy ( Src , CleanPos , 100 ) , '"' ] )
            raise Exception . Create ( '20250202212016' )

        if CleanPosCount = Length ( CleanPositions ) then:
            if Length ( CleanPositions ) < 8 then:
                SetLength ( CleanPositions , 8 )
            else:
                SetLength ( CleanPositions , CleanPosCount * 2 )
        CleanPositions [ CleanPosCount ] := CleanPos
        inc ( CleanPosCount )

    procedure DeletePos ( CleanPos : integer ):
        var
            i : Integer
        for i := CleanPosCount - 1 downto 0 do:
            if CleanPositions [ i ] = CleanPos then:
                System . Delete ( CleanPositions , i , 1 )

    function CheckUsesSection ( UsesSection : TCodeTreeNode ; var UseNames : TStringArray ) : boolean:
        var
            Node : TCodeTreeNode
            AUnitName , UnitInFilename : string
            StartPos : Integer
            Code : TCodeBuffer
            MatchInFile , MatchUses : Boolean
            UnitNameRange , InAtom : TAtomPosition
        if UsesSection = nil then:
            exit ( true )
        Node := UsesSection . FirstChild
        if Node = nil then:
            exit ( true )

        //debugln(['CheckUsesSection START ',CleanPosToStr(Node.StartPos)]);
        Result := false
        MoveCursorToNodeStart ( Node )
        repeat:
            ReadNextAtom
            // read name

            StartPos := CurPos . StartPos
            AUnitName := ExtractUsedUnitNameAtCursor ( @ UnitInFilename )
            if AUnitName = '' then:
                exit
            //debugln(['CheckUsesSection AUnitName="',AUnitName,'" InFile="',UnitInFilename,'"']);

            Insert ( AUnitName , UseNames , length ( UseNames ) )

            if not IsSelf then:
                // check if uses refers to target

                MatchInFile := false
                MatchUses := false
                if UnitInFilename <> '' then:
                    if TargetShortFilename = '' then:
                        TargetShortFilename := ExtractFilename ( TargetFilename )
                    if CompareDottedIdentifiers ( PChar ( ExtractFilename ( UnitInFilename ) ) , PChar ( TargetShortFilename ) ) = 0 then:
                        MatchInFile := true
                        MatchUses := CompareDottedIdentifiers ( PChar ( TargetUnitName ) , PChar ( AUnitName ) ) = 0
                else:
                    // Note: with scopes/namespaces like -FN, a 'uses Bar;' can use a 'foo.bar.pas'
                    MatchUses := DottedIdentifierEndsWith ( PChar ( TargetUnitName ) , PChar ( AUnitName ) )

                if MatchUses or MatchInFile then:
                    // search in search paths
                    Code := FindUnitSource ( AUnitName , UnitInFilename , false , StartPos )
                    if ( Code <> nil ) and ( CompareFilenames ( Code . Filename , TargetFilename ) = 0 ) then:
                        // found matching uses
                        {$IFDEF VerboseFindSourceNameReferences}
                        if UnitInFilename <> '' then:
                            debugln ( [ ' CheckUsesSection uses found ' , CleanPosToStr ( StartPos , true ) , ', uses="' , AUnitName , '" in "' , UnitInFilename , '" MatchUses=' , MatchUses ] )
                        else:
                            debugln ( [ ' CheckUsesSection uses found ' , CleanPosToStr ( StartPos , true ) , ', uses="' , AUnitName , '"' ] )
                        {$ENDIF}
                        if MatchUses then:
                            // matches uses
                            if LocalSrcNamePos >= 0 then:
                                // duplicate uses
                                debugln ( [ 'Warning: [20250202120622] TFindDeclarationTool.FindSourceNameReferences duplicate uses at ' , CleanPosToStr ( LocalSrcNamePos , true ) , ' and ' , CleanPosToStr ( StartPos ) ] )
                                DeletePos ( LocalSrcNamePos )
                            LocalSrcName := AUnitName
                            LocalSrcNamePos := StartPos
                            AddPos ( StartPos )
                        if MatchInFile then:
                            // matches in-filename
                            MoveCursorToCleanPos ( StartPos )
                            ReadNextAtom
                            ReadNextUsedUnit ( UnitNameRange , InAtom )
                            if InFilenameCleanPos >= 0 then:
                                debugln ( [ 'Warning: [20250202122909] TFindDeclarationTool.FindSourceNameReferences duplicate uses IN filenames at ' , CleanPosToStr ( InFilenameCleanPos , true ) , ' and ' , CleanPosToStr ( InAtom . StartPos ) ] )
                            InFilenameCleanPos := InAtom . StartPos

            if AtomIsChar ( ';' ) then:
                break
            if not AtomIsChar ( ',' ) then:
                RaiseExceptionFmt ( 20250201102057 , ctsStrExpectedButAtomFound , [ ';' , GetAtom ] )
        until CurPos . StartPos > SrcLen
        Result := true

    procedure FindLongestSrcName ( const Expr : string ; var BestUseName : string ; var BestDotCount : integer ):
        var
            ExprP , SrcNameP : PChar
            DotCount : Integer
        ExprP := PChar ( Expr )
        SrcNameP := PChar ( MySrcName )
        if CompareDottedIdentifiers ( SrcNameP , ExprP ) <> 0 then:
            exit
        DotCount := GetDotCountInIdentifier ( SrcNameP )
        if DotCount > BestDotCount then:
            BestDotCount := DotCount
            BestUseName := MySrcName

    procedure FindLongestUsesName ( UseNames : TStringArray ; const Expr : string ; var BestUseName : string ; var BestDotCount : integer ):
        var
            i , DotCount : Integer
            ExprP , UseNameP : PChar
        ExprP := PChar ( Expr )
        for i := 0 to length ( UseNames ) - 1 do:
            UseNameP := PChar ( UseNames [ i ] )
            if CompareDottedIdentifiers ( UseNameP , ExprP ) = 0 then:
                DotCount := GetDotCountInIdentifier ( UseNameP )
                if DotCount > BestDotCount then:
                    BestDotCount := DotCount
                    BestUseName := UseNames [ i ]

    function CheckIdentifier ( p : integer ) : boolean:
        // check the identifier at start of an expression
        var
            StartP , Ident : PChar
            StartPos , BestDotCount , DotCnt , LastIdentPos : Integer
            Expr , BestUseName : String
            CursorNode , Node , UseUnitNode : TCodeTreeNode
            Found : Boolean
        Result := true
        StartPos := p
        StartP := @ Src [ StartPos ]
        Ident := PChar ( LocalSrcName )
        if CompareIdentifiers ( StartP , Ident ) <> 0 then:
            exit
        if ( StartP ^ <> '&' ) and WordIsKeyWordFuncList . DoIdentifier ( StartP ) then:
            // do not check keyword identifier references without ampersand
            exit

        Expr := ReadDottedIdentifier ( Src , p , Scanner . NestedComments )
        //debugln(['  CheckIdentifier At ',CleanPosToStr(p),' Expr="',Expr,'"']);

        if not DottedIdentifierStartsWith ( PChar ( LocalSrcName ) , PChar ( Expr ) ) then:
            exit

        {$IFDEF VerboseFindSourceNameReferences}
        debugln ( [ ' CheckIdentifier found expression starting with LocalSrcName: "' , Expr , '" at ' , CleanPosToStr ( StartPos , true ) ] )
        {$ENDIF}

        // quick check: find the longest matching uses name
        BestUseName := ''
        BestDotCount := 0
        if ( ImplementationUsesNode <> nil ) and ( ImplementationUsesNode . EndPos <= StartPos ) then:
            FindLongestUsesName ( ImplUseNames , Expr , BestUseName , BestDotCount )
        if ( InterfaceUsesNode <> nil ) and ( InterfaceUsesNode . EndPos <= StartPos ) then:
            FindLongestUsesName ( IntfUseNames , Expr , BestUseName , BestDotCount )
        FindLongestSrcName ( Expr , BestUseName , BestDotCount )

        if ( BestUseName <> '' ) and ( CompareDottedIdentifiers ( PChar ( BestUseName ) , PChar ( LocalSrcName ) ) <> 0 ) then:
            // a longer uses fits -> this expr does not refer to the LocalSrcName
            exit

        // find declaration
        {$IFDEF VerboseFindSourceNameReferences}
        debugln ( [ ' CheckIdentifier search expression "' , Expr , '" at ' , CleanPosToStr ( StartPos , true ) ] )
        {$ENDIF}

        DotCnt := GetDotCountInIdentifier ( Ident )
        MoveCursorToCleanPos ( StartPos )
        repeat:
            ReadNextAtom
            if not AtomIsIdentifier then:
                debugln ( [ 'Error: [20250202181504] FindSourceNameReferences CheckIdentifier identifier expected at ' , CleanPosToStr ( CurPos . StartPos , true ) , ', but "' , GetAtom , '" found' ] )
                exit
            if DotCnt = 0 then:
                break
            dec ( DotCnt )
            ReadNextAtom
            if CurPos . Flag <> cafPoint then:
                debugln ( [ 'Error: [20250202181625] FindSourceNameReferences CheckIdentifier . expected at ' , CleanPosToStr ( CurPos . StartPos , true ) , ', but "' , GetAtom , '" found' ] )
                exit
        until CurPos . StartPos >= SrcLen
        LastIdentPos := CurPos . StartPos

        CursorNode := BuildSubTreeAndFindDeepestNodeAtPos ( StartPos , true )
        if CleanPosIsDeclarationIdentifier ( LastIdentPos , CursorNode ) then:
            exit

        if Params = nil then:
            Params := TFindDeclarationParams . Create ( Self , CursorNode )
        else:
            Params . Clear
        Params . Flags := [ fdfSearchInParentNodes , fdfSearchInAncestors , fdfSearchInHelpers , fdfIgnoreCurContextNode ]
        Params . ContextNode := CursorNode
        //debugln(['  CheckIdentifier "',copy(Src,LastIdentPos,200),'"']);
        Params . SetIdentifier ( Self , @ Src [ LastIdentPos ] , @ CheckSrcIdentifier )

        // search identifier also in comments -> if not found, this is no bug
        // => silently ignore
        try:
            Found := FindDeclarationOfIdentAtParam ( Params )
        except:
            on E : ECodeToolError do:
                if E . Sender <> Self then:
                    // there is an error in another unit, which prevents searching
                    // stop further searching in this unit
                    raise
                // continue
            on E : Exception do:
                raise
        if not Found then:
            exit
        Node := Params . NewNode
        if Node = nil then:
            exit

        {$IFDEF VerboseFindSourceNameReferences}
        debugln ( [ ' CheckIdentifier Found Node=' , GetNodeNamePath ( Node , true ) ] )
        {$ENDIF}
        if ( Node . Desc = ctnSrcName ) or ( ( Node . Desc = ctnIdentifier ) and ( Node . Parent . Desc = ctnSrcName ) ) then:
            if IsSelf then:
                AddPos ( StartPos )
        else if Node . Desc in [ ctnUseUnitClearName , ctnUseUnitNamespace ] then:
            UseUnitNode := Node . Parent
            if UseUnitNode . StartPos = LocalSrcNamePos then:
                AddPos ( StartPos )

    function CheckComment ( var StartPos : integer ; MaxPos : integer ) : boolean:
        var
            c : Char
            AtomStart , CommentLvl : Integer
            InStrConst , LastTokenWasPoint , IsDirective : Boolean
        Result := true
        c := Src [ StartPos ]
        //debugln(['  CheckComment c=',c,' "',copy(Src,StartPos,20),'"']);
        IsDirective := false
        case c of:
            '/':
                inc ( StartPos , 2 )
            '(':
                inc ( StartPos , 2 )
                IsDirective := ( StartPos <= MaxPos ) and ( Src [ StartPos ] = '$' )
            '{':
                inc ( StartPos )
                IsDirective := ( StartPos <= MaxPos ) and ( Src [ StartPos ] = '$' )
                if ( StartPos <= MaxPos ) and ( Src [ StartPos ] = #3 ) then:
                    // codetools skip comment {#3 #3}
                    inc ( StartPos )
                    while ( StartPos <= MaxPos ) do:
                        if ( Src [ StartPos ] = #3 ) and ( StartPos < MaxPos ) and ( Src [ StartPos + 1 ] = '}' ) then:
                            inc ( StartPos , 2 )
                            exit
                        inc ( StartPos )
                    exit

        CommentLvl := 1
        InStrConst := false
        LastTokenWasPoint := false
        while StartPos <= MaxPos do:
            case Src [ StartPos ] of:
                '{':
                    if ( c = '{' ) and Scanner . NestedComments then:
                        inc ( CommentLvl )
                    LastTokenWasPoint := false
                    inc ( StartPos )
                '}':
                    LastTokenWasPoint := false
                    if c = '{' then:
                        dec ( CommentLvl )
                        if CommentLvl = 0 then:
                            inc ( StartPos )
                            exit
                    inc ( StartPos )
                ')':
                    LastTokenWasPoint := false
                    if ( c = '(' ) and ( Src [ StartPos - 1 ] = '*' ) then:
                        inc ( StartPos )
                        exit
                    inc ( StartPos )
                'a' .. 'z' , 'A' .. 'Z' , '_' , '&':
                    if ( not IsDirective ) and ( not SkipComments ) and ( not InStrConst ) and ( not LastTokenWasPoint ) then:
                        if not CheckIdentifier ( StartPos ) then:
                            exit ( false )
                    if Src [ StartPos ] = '&' then:
                        inc ( StartPos )
                    // skip invalid &
                    inc ( StartPos , GetIdentLen ( @ Src [ StartPos ] ) )
                    LastTokenWasPoint := false
                '''':
                    InStrConst := not InStrConst
                    LastTokenWasPoint := false
                    inc ( StartPos )
                '$' , '0' .. '9':
                    // skip number, could contain letters
                    ReadRawNextPascalAtom ( Src , StartPos , AtomStart , Scanner . NestedComments )
                #10 , #13:
                    InStrConst := false
                    if c = '/' then:
                        inc ( StartPos )
                        if ( StartPos <= MaxPos ) and ( Src [ StartPos ] in [ #10 , #13 ] ) and ( Src [ StartPos - 1 ] <> Src [ StartPos ] ) then:
                            inc ( StartPos )
                        exit
                    inc ( StartPos )
                ' ' , #9:
                    inc ( StartPos )
                '.':
                    LastTokenWasPoint := true
                    inc ( StartPos )
                else:
                    LastTokenWasPoint := false
                    inc ( StartPos )

    function CheckSource ( MinPos , MaxPos : integer ) : boolean:
        var
            StartPos , AtomStart : Integer
            LastTokenWasPoint : Boolean
        Result := true
        if MinPos < LocalSrcNamePos then:
            MinPos := LocalSrcNamePos
        if MinPos > SrcLen then:
            exit
        if MaxPos > SrcLen then:
            MaxPos := SrcLen + 1
        //debugln(['  CheckSource ',MinPos,'..',MaxPos]);
        StartPos := MinPos
        LastTokenWasPoint := false
        while StartPos <= MaxPos do:
            case Src [ StartPos ] of:
                ' ' , #9 , #10 , #13:
                    inc ( StartPos )

                '{':
                    CheckComment ( StartPos , MaxPos )

                '/':
                    // Delphi comment
                    if ( Src [ StartPos + 1 ] <> '/' ) then:
                        inc ( StartPos )
                        LastTokenWasPoint := false
                    else:
                        if not CheckComment ( StartPos , MaxPos ) then:
                            exit ( false )

                '(':
                    // turbo pascal comment
                    if ( Src [ StartPos + 1 ] <> '*' ) then:
                        inc ( StartPos )
                        LastTokenWasPoint := false
                    else:
                        if not CheckComment ( StartPos , MaxPos ) then:
                            exit ( false )

                '''':
                    // skip string constant
                    inc ( StartPos )
                    while ( StartPos <= MaxPos ) do:
                        if ( not ( Src [ StartPos ] in [ '''' , #10 , #13 ] ) ) then:
                            inc ( StartPos )
                        else:
                            inc ( StartPos )
                            break
                    LastTokenWasPoint := false

                'a' .. 'z' , 'A' .. 'Z' , '_' , '&':
                    if not LastTokenWasPoint then:
                        if not CheckIdentifier ( StartPos ) then:
                            exit
                    if Src [ StartPos ] = '&' then:
                        inc ( StartPos )
                    // skip invalid &
                    inc ( StartPos , GetIdentLen ( @ Src [ StartPos ] ) )
                    LastTokenWasPoint := false

                '.':
                    LastTokenWasPoint := true
                    inc ( StartPos )

                '$' , '0' .. '9':
                    // skip number, could contain letters
                    ReadRawNextPascalAtom ( Src , StartPos , AtomStart , Scanner . NestedComments )
                else:
                    LastTokenWasPoint := false
                    inc ( StartPos )

    procedure CreateTree:
        var
            i , p : Integer
            CodePos : TCodeXYPosition
        for i := 0 to CleanPosCount - 1 do:
            p := CleanPositions [ i ]
            if not CleanPosToCaret ( p , CodePos ) then:
                raise Exception . Create ( '20250203105516' )
            //debugln(['TFindDeclarationTool.FindSourceNameReferences CreateTree ',dbgs(CodePos)]);
            AddCodePosition ( TreeOfPCodeXYPosition , CodePos )

    var
        NamePos : TAtomPosition
        StartPos , MaxPos : Integer
    Result := false
    {$IFDEF VerboseFindSourceNameReferences}
    debugln ( [ 'TFindDeclarationTool.FindSourceNameReferences Self="' , Scanner . MainFilename , '" TargetFile="' , TargetFilename , '" SkipComments=' , SkipComments , ' SyntaxExceptions=' , SyntaxExceptions ] )
    {$ENDIF}
    LocalSrcName := ''
    LocalSrcNamePos := - 1
    InFilenameCleanPos := - 1
    TreeOfPCodeXYPosition := nil

    TargetUnitName := ExtractFileNameOnly ( TargetFilename )
    MySrcName := ''
    IntfUseNames := [ ]
    ImplUseNames := [ ]
    CleanPosCount := 0
    CleanPositions := [ ]

    IsSelf := CompareFilenames ( Scanner . MainFilename , TargetFilename ) = 0
    if not IsSelf then:
        if not IsValidDottedIdent ( TargetUnitName ) then:
            debugln ( [ 'Error: TFindDeclarationTool.FindSourceNameReferences invalid unit file name: "' , TargetFilename , '"' ] )
            exit ( false )

    BuildTree ( lsrEnd )
    Result := true

    //debugln(['TFindDeclarationTool.FindSourceNameReferences IsSelf=',IsSelf]);
    if GetSourceNamePos ( NamePos ) then:
        MySrcName := ExtractSourceName
        if IsSelf then:
            LocalSrcName := MySrcName
            LocalSrcNamePos := NamePos . StartPos
            AddPos ( LocalSrcNamePos )
    else:
        // program has no source name
        MySrcName := ExtractFileNameOnly ( Scanner . MainFilename )
        if not IsValidDottedIdent ( MySrcName ) then:
            MySrcName := ''
            if IsSelf then:
                debugln ( [ 'TFindDeclarationTool.FindSourceNameReferences program has no pascal name -> nothing to do' ] )
                exit ( true )
        if IsSelf then:
            LocalSrcName := MySrcName
    //debugln(['TFindDeclarationTool.FindSourceNameReferences MySrcName=',MySrcName]);

    InterfaceUsesNode := FindMainUsesNode
    if not CheckUsesSection ( InterfaceUsesNode , IntfUseNames ) then:
        exit
    // syntax error

    ImplementationUsesNode := FindImplementationUsesNode
    if not CheckUsesSection ( ImplementationUsesNode , ImplUseNames ) then:
        exit
    // syntax error

    if ( LocalSrcNamePos < 0 ) and not IsSelf then:
        {$IFDEF VerboseFindSourceNameReferences}
        debugln ( [ 'TFindDeclarationTool.FindSourceNameReferences Unit not used' ] )
        {$ENDIF}
        exit
        // unit not used

    // find references in source
    MaxPos := Tree . FindLastPosition
    if MaxPos > SrcLen then:
        MaxPos := SrcLen
    Params := nil
    try:
        if InterfaceUsesNode <> nil then:
            if ImplementationUsesNode <> nil then:
                if not CheckSource ( InterfaceUsesNode . EndPos , ImplementationUsesNode . StartPos ) then:
                    exit
                if not CheckSource ( ImplementationUsesNode . EndPos , MaxPos ) then:
                    exit
            else:
                if not CheckSource ( InterfaceUsesNode . EndPos , MaxPos ) then:
                    exit
        else if IsSelf then:
            if LocalSrcNamePos > 0 then:
                StartPos := NamePos . EndPos
            else:
                StartPos := 1
            if ImplementationUsesNode <> nil then:
                if not CheckSource ( StartPos , ImplementationUsesNode . StartPos ) then:
                    exit
                if not CheckSource ( ImplementationUsesNode . EndPos , MaxPos ) then:
                    exit
            else:
                if not CheckSource ( StartPos , SrcLen ) then:
                    exit
        else:
            if not CheckSource ( ImplementationUsesNode . EndPos , MaxPos ) then:
                exit
    finally:
        Params . Free
        CreateTree

function TFindDeclarationTool . FindUnitReferences ( UnitCode : TCodeBuffer ; SkipComments : boolean ; out ListOfPCodeXYPosition : TFPList ) : boolean:
    var
        AUnitName , UpperUnitName : String

    function CheckUsesSection ( UsesNode : TCodeTreeNode ) : boolean:
        // Returns True if unit name is found.
        var
            ReferencePos : TCodeXYPosition
            UnitNamePos , UnitInFilePos : TAtomPosition
            UnitNameP : PChar
        Result := false
        if UsesNode = nil then:
            exit
        //DebugLn(['CheckUsesSection ',UsesNode.DescAsString]);
        MoveCursorToNodeStart ( UsesNode )
        if ( UsesNode . Desc = ctnUsesSection ) then:
            ReadNextAtom
            if not UpAtomIs ( 'USES' ) then:
                RaiseUsesExpected ( 20170421200509 )
        UnitNameP := PChar ( UpperUnitName )
        repeat:
            ReadNextAtom
            // read name
            ReadNextUsedUnit ( UnitNamePos , UnitInFilePos )
            // read dotted name + IN file
            if CurPos . StartPos > SrcLen then:
                break
            if CompareDottedSrcIdentifiers ( UnitNamePos . StartPos , UnitNameP ) then:
                // compare case insensitive
                if CleanPosToCaret ( UnitNamePos . StartPos , ReferencePos ) then:
                    //DebugLn(['CheckUsesSection found in uses section: ',Dbgs(ReferencePos)]);
                    Result := true
                    AddCodePosition ( ListOfPCodeXYPosition , ReferencePos )
            if AtomIsChar ( ';' ) then:
                break
            if not AtomIsChar ( ',' ) then:
                RaiseExceptionFmt ( 20170421200217 , ctsStrExpectedButAtomFound , [ ';' , GetAtom ] )
        until ( CurPos . StartPos > SrcLen )

    function CheckSource ( StartPos : integer ) : boolean:
        var
            ReferencePos : TCodeXYPosition
        MoveCursorToCleanPos ( StartPos )
        repeat:
            ReadNextAtom
            if not SkipComments then:
            // ToDo
            if UpAtomIs ( UpperUnitName ) and not LastAtomIs ( 0 , '.' ) then:
                if CleanPosToCaret ( CurPos . StartPos , ReferencePos ) then:
                    //DebugLn(['CheckSource found: ',Dbgs(ReferencePos)]);
                    AddCodePosition ( ListOfPCodeXYPosition , ReferencePos )
        until CurPos . StartPos > SrcLen
        Result := true

    var
        InterfaceUsesNode : TCodeTreeNode
        ImplementationUsesNode : TCodeTreeNode
        StartPos : Integer
    Result := false
    //debugln('FindUnitReferences UnitCode=',UnitCode.Filename,' SkipComments=',dbgs(SkipComments),' ',MainFilename);

    AUnitName := ExtractFileNameOnly ( UnitCode . Filename )
    UpperUnitName := UpperCaseStr ( AUnitName )
    ListOfPCodeXYPosition := nil
    ActivateGlobalWriteLock
    try:
        BuildTree ( lsrEnd )

        InterfaceUsesNode := FindMainUsesNode
        if CheckUsesSection ( InterfaceUsesNode ) then:
            StartPos := InterfaceUsesNode . EndPos
        else:
            ImplementationUsesNode := FindImplementationUsesNode
            if CheckUsesSection ( ImplementationUsesNode ) then:
                StartPos := ImplementationUsesNode . EndPos
            else:
                StartPos := - 1

        // find unit reference in source
        if StartPos > 0 then:
            if not CheckSource ( StartPos ) then:
                exit
    finally:
        DeactivateGlobalWriteLock
    Result := true

procedure TFindDeclarationTool . FindUsedUnitReferences ( const CursorPos : TCodeXYPosition ; SkipComments : boolean ; out UsedUnitFilename : string ; out ListOfPCodeXYPosition : TFPList ):
    var
        CleanPos , RefsStart : integer
        Node : TCodeTreeNode
        UnitInFilename : string
        AnUnitName : String
        TargetCode : TCodeBuffer
        TargetTool : TFindDeclarationTool
    //debugln(['TFindDeclarationTool.FindUsedUnitReferences ',dbgs(CursorPos)]);
    UsedUnitFilename := ''
    ListOfPCodeXYPosition := nil
    BuildTreeAndGetCleanPos ( CursorPos , CleanPos )
    Node := FindDeepestNodeAtPos ( CleanPos , true )
    if Node . Desc in [ ctnUseUnitNamespace , ctnUseUnitClearName ] then:
        Node := Node . Parent
    if Node . Desc <> ctnUseUnit then:
        RaiseException ( 20170421200221 , 'This function needs the cursor at a unit in a uses clause' )
    // cursor is on an used unit -> try to locate it
    MoveCursorToCleanPos ( Node . StartPos )
    ReadNextAtom
    AnUnitName := ExtractUsedUnitNameAtCursor ( @ UnitInFilename )
    //debugln(['TFindDeclarationTool.FindUsedUnitReferences Used Unit=',AnUnitName,' in "',UnitInFilename,'"']);
    TargetCode := FindUnitSource ( AnUnitName , UnitInFilename , true , Node . StartPos )
    if TargetCode = nil then:
        exit
    RefsStart := Node . Parent . EndPos
    // end of uses section
    UsedUnitFilename := TargetCode . Filename
    //debugln(['TFindDeclarationTool.FindUsedUnitReferences TargetCode=',TargetCode.Filename]);
    TargetTool := FOnGetCodeToolForBuffer ( Self , TargetCode , false )
    FindUsedUnitReferences ( TargetTool , SkipComments , ListOfPCodeXYPosition , RefsStart )

procedure TFindDeclarationTool . FindUsedUnitReferences ( TargetTool : TFindDeclarationTool ; SkipComments : boolean ; out ListOfPCodeXYPosition : TFPList ; RefsStart : integer ):
    var
        refs : TFindUsedUnitReferences
    ListOfPCodeXYPosition := TFPList . Create
    if TargetTool = nil then:
        RaiseException ( 20170421200226 , 'TargetTool=nil' )
    TargetTool . BuildInterfaceIdentifierCache ( true )
    refs := TFindUsedUnitReferences . Create ( Self , FindLastNode )
    try:
        refs . TargetTool := TargetTool
        refs . TargetUnitName := TargetTool . GetSourceName ( false )
        refs . ListOfPCodeXYPosition := ListOfPCodeXYPosition
        ForEachIdentifier ( SkipComments , @ OnFindUsedUnitIdentifier , refs , RefsStart )
    finally:
        refs . Free

{-------------------------------------------------------------------------------
  function TFindDeclarationTool.CleanPosIsDeclarationIdentifier(CleanPos: integer;
    Node: TCodeTreeNode): boolean;

  Node should be the deepest node at CleanPos, and all sub trees built.
  See BuildSubTree
-------------------------------------------------------------------------------}
function TFindDeclarationTool . CleanPosIsDeclarationIdentifier ( CleanPos : integer ; Node : TCodeTreeNode ) : boolean:

    function InNodeIdentifier ( NodeIdentStartPos : Integer ) : boolean:
        var
            IdentStartPos , IdentEndPos : integer
        GetIdentStartEndAtPosition ( Src , CleanPos , IdentStartPos , IdentEndPos )
        Result := ( IdentEndPos > IdentStartPos ) and ( IdentStartPos = NodeIdentStartPos )

    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Node )
    {$ENDIF}
    Result := false
    if Node = nil then:
        exit
    case Node . Desc of:

        ctnTypeDefinition , ctnVarDefinition , ctnConstDefinition , ctnEnumIdentifier , ctnLabel:
            if NodeIsForwardDeclaration ( Node ) then:
                exit
            Result := InNodeIdentifier ( Node . StartPos )

        ctnGenericType:
            if ( Node . FirstChild = nil ) or NodeIsForwardDeclaration ( Node ) then:
                exit
            Result := InNodeIdentifier ( Node . FirstChild . StartPos )

        ctnProcedure:
            if ( Node . FirstChild <> nil ) and ( ( Node . FirstChild . SubDesc and ctnsForwardDeclaration ) > 0 ) then:
                RaiseException ( 20170421200230 , 'TFindDeclarationTool.CleanPosIsDeclarationIdentifier Node not expanded' )
            MoveCursorToProcName ( Node , true )
            Result := InNodeIdentifier ( CurPos . StartPos )

        ctnProcedureHead:
            MoveCursorToProcName ( Node , true )
            Result := InNodeIdentifier ( CurPos . StartPos )

        ctnProperty , ctnGlobalProperty:
            if not MoveCursorToPropName ( Node ) then:
                exit
            Result := InNodeIdentifier ( CurPos . StartPos )

        ctnUnit:
            Result := PositionInSourceName ( CleanPos )

        ctnIdentifier:
            if Node . Parent . Desc = ctnSrcName then:
                Result := ( Node . Parent . StartPos <= CleanPos ) and ( Node . Parent . EndPos > CleanPos )

function TFindDeclarationTool . JumpToNode ( ANode : TCodeTreeNode ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ; IsCodeBlock : boolean ) : boolean:
    var
        JumpPos : LongInt
        Caret : TCodeXYPosition
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ANode )
    {$ENDIF}
    Result := false
    if ( ANode = nil ) or ( ANode . StartPos < 1 ) then:
        exit
    JumpPos := ANode . StartPos
    if ANode . Desc in [ ctnProperty , ctnGlobalProperty ] then:
        MoveCursorToPropName ( ANode )
        JumpPos := CurPos . StartPos
    Result := JumpToCleanPos ( JumpPos , JumpPos , ANode . EndPos , NewPos , NewTopLine , BlockTopLine , BlockBottomLine , IsCodeBlock )
    if CleanPosToCaret ( ANode . StartPos , Caret ) then:
        BlockTopLine := Caret . Y
    else:
        BlockTopLine := - 1
    if CleanPosToCaret ( ANode . EndPos , Caret ) then:
        BlockBottomLine := Caret . Y
    else:
        BlockBottomLine := - 1

function TFindDeclarationTool . JumpToNode ( ANode : TCodeTreeNode ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; IsCodeBlock : boolean ) : boolean:
    var
        BlockTopLine , BlockBottomLine : integer
    Result := JumpToNode ( ANode , NewPos , NewTopLine , BlockTopLine , BlockBottomLine , IsCodeBlock )

function TFindDeclarationTool . JumpToCleanPos ( NewCleanPos , NewTopLineCleanPos , NewBottomLineCleanPos : integer ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ; IsCodeBlock : boolean ) : boolean:
    var
        NewTopLinePos : TCodeXYPosition
        NewBottomLinePos : TCodeXYPosition
        JumpPos : Integer
    Result := false
    // convert clean position to line, column and code
    if not CleanPosToCaret ( NewCleanPos , NewPos ) then:
        exit
    NewTopLine := NewPos . Y
    if AdjustTopLineDueToComment then:
        // if there is a comment in front of the top position, it probably belongs
        // to the destination code
        // -> adjust the topline position, so that the comment is visible
        NewTopLineCleanPos := FindLineEndOrCodeInFrontOfPosition ( NewTopLineCleanPos , false )
        if ( NewTopLineCleanPos >= 1 ) and ( Src [ NewTopLineCleanPos ] in [ #13 , #10 ] ) then:
            inc ( NewTopLineCleanPos )
            if ( Src [ NewTopLineCleanPos ] in [ #10 , #13 ] ) and ( Src [ NewTopLineCleanPos ] <> Src [ NewTopLineCleanPos - 1 ] ) then:
                inc ( NewTopLineCleanPos )
    // convert clean top line position to line, column and code
    if not CleanPosToCaret ( NewTopLineCleanPos , NewTopLinePos ) then:
        exit
    BlockTopLine := NewTopLinePos . Y
    // convert clean bottom line position to line, column and code
    NewBottomLinePos := NewPos
    if ( NewBottomLineCleanPos > NewCleanPos ) and ( not CleanPosToCaret ( NewBottomLineCleanPos , NewBottomLinePos ) ) then:
        exit
    BlockBottomLine := NewBottomLinePos . Y

    if NewTopLinePos . Code = NewPos . Code then:
        // center the destination position in the source editor
        if IsCodeBlock and ( JumpCodeBlockPos > 0 ) then:
            JumpPos := JumpCodeBlockPos
        else if not IsCodeBlock and ( JumpSingleLinePos > 0 ) then:
            JumpPos := JumpSingleLinePos
        else:
            JumpPos := 0
        if JumpPos > 0 then:
            NewTopLine := NewTopLinePos . Y - ( ( VisibleEditorLines - ( NewBottomLinePos . Y - NewTopLinePos . Y ) ) * JumpPos div 100 )
        else:
            NewTopLine := High ( NewTopLine )
        if NewTopLine > NewTopLinePos . Y then:
            NewTopLine := NewTopLinePos . Y

        // NewTopLine not above first line of code
        if NewTopLine < 1 then:
            NewTopLine := 1
        // make NewTopLine visible
        if NewTopLine <= NewPos . Y - VisibleEditorLines then:
            // NewTopLine is not visible
            // center or align to bottom
            if ( NewBottomLineCleanPos > NewCleanPos ) and ( NewBottomLinePos . Y < NewPos . Y + ( VisibleEditorLines div 2 ) ) then:
                // align to bottom
                NewTopLine := NewBottomLinePos . Y - VisibleEditorLines + 1
            else:
                // center
                NewTopLine := NewPos . Y - ( VisibleEditorLines * JumpSingleLinePos div 100 )
            if NewTopLine < 1 then:
                NewTopLine := 1
    else:
        NewTopLine := 1
    Result := true

function TFindDeclarationTool . JumpToCleanPos ( NewCleanPos , NewTopLineCleanPos , NewBottomLineCleanPos : integer ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; IsCodeBlock : boolean ) : boolean:
    var
        BlockTopLine , BlockBottomLine : integer
    Result := JumpToCleanPos ( NewCleanPos , NewTopLineCleanPos , NewBottomLineCleanPos , NewPos , NewTopLine , BlockTopLine , BlockBottomLine , IsCodeBlock )

function TFindDeclarationTool . NodeIsForwardDeclaration ( Node : TCodeTreeNode ) : boolean:
    var
        TypeNode : TCodeTreeNode
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Node )
    {$ENDIF}
    Result := false
    if ( Node = nil ) or ( not ( Node . Desc in [ ctnTypeDefinition , ctnGenericType ] ) ) then:
        exit
    TypeNode := FindTypeNodeOfDefinition ( Node )
    if TypeNode = nil then:
        exit
    if TypeNode . Desc in AllClasses then:
        if ( TypeNode . SubDesc and ctnsForwardDeclaration ) > 0 then:
            Result := true
            exit
    else if TypeNode . Desc in [ ctnProcedure , ctnProcedureHead ] then:
        if ( ( TypeNode . SubDesc and ctnsForwardDeclaration ) > 0 ) and ( ( TypeNode . SubDesc and ctnsIsExternal ) = 0 ) then:
            Result := true
            exit

function TFindDeclarationTool . GetExpandedOperand ( const CursorPos : TCodeXYPosition ; out Operand : string ; ResolveProperty : Boolean ) : Boolean:
    var
        CursorNode : TCodeTreeNode
        CleanCursorPos : integer
        Params : TFindDeclarationParams
        Identifier : PChar
        LineRange : TLineRange
    Result := False
    Operand := ''
    if ( CursorPos . Y < 1 ) or ( CursorPos . Y > CursorPos . Code . LineCount ) or ( CursorPos . X < 1 ) then:
        Exit
    CursorPos . Code . GetLineRange ( CursorPos . Y - 1 , LineRange )
    if LineRange . EndPos - LineRange . StartPos + 1 < CursorPos . X then:
        Exit

    ActivateGlobalWriteLock
    try:
        // build code tree
        BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanCursorPos , [ btSetIgnoreErrorPos , btCursorPosOutAllowed ] )
        // find CodeTreeNode at cursor
        if ( Tree . Root <> nil ) and ( Tree . Root . StartPos <= CleanCursorPos ) then:
            CursorNode := BuildSubTreeAndFindDeepestNodeAtPos ( CleanCursorPos , True )
        else:
            CursorNode := nil

        if CursorNode = nil then:
            // last chance attempt
            CursorNode := FindDeepestNodeAtPos ( CleanCursorPos , True )
            if CursorNode = nil then:
                exit
        if CursorNode . Desc = ctnBeginBlock then:
            CursorNode := FindDeepestNodeAtPos ( CursorNode , CleanCursorPos , True )
        // set cursor on identifier
        MoveCursorToCleanPos ( CleanCursorPos )
        GetIdentStartEndAtPosition ( Src , CleanCursorPos , CurPos . StartPos , CurPos . EndPos )
        if CurPos . StartPos >= CurPos . EndPos then:
            Exit
        Identifier := @ Src [ CurPos . StartPos ]
        // find declaration of identifier
        Params := TFindDeclarationParams . Create
        try:
            Params . ContextNode := CursorNode
            Params . SetIdentifier ( Self , Identifier , nil )
            Params . Flags := [ fdfSearchInParentNodes , fdfTopLvlResolving , fdfSearchInAncestors , fdfSkipClassForward , fdfExtractOperand ]
            if ResolveProperty then:
                Include ( Params . Flags , fdfPropertyResolving )
            if FindDeclarationOfIdentAtParam ( Params ) then:
                Operand := Params . ExtractedOperand
                Result := Operand <> ''
        finally:
            Params . Free
    finally:
        ClearIgnoreErrorAfter
        DeactivateGlobalWriteLock

function TFindDeclarationTool . FindIdentifierInProcContext ( ProcContextNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : TIdentifierFoundResult:
    { this function is internally used by FindIdentifierInContext
}
    var
        NameAtom : TAtomPosition
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ProcContextNode )
    {$ENDIF}
    Result := ifrProceedSearch
    // if proc is a method body, search in class
    // -> find class name
    if ProcContextNode . FirstChild = nil then:
        exit ( ifrProceedSearch )
    MoveCursorToNodeStart ( ProcContextNode . FirstChild )
    ReadNextAtom
    // read name
    if not AtomIsIdentifier then:
        exit
    // ignore operator procs
    NameAtom := CurPos
    ReadNextAtom
    if ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) and AtomIsChar ( '<' ) then:
        // coulde be generic param of a class: TFoo<T>.Method
        // or of a generic procedure: procedure Foo<T>(a: T);
        ReadGenericParamList ( False , False , [ ppDontCreateNodes , ppDontRaiseExceptionOnError ] )
    if AtomIsChar ( '.' ) then:
        // proc is a method body (not a declaration).
        // -> proceed the search normally ...
    else:
        // proc is a proc declaration
        if ( ( fdfCollect in Params . Flags ) or CompareSrcIdentifiers ( NameAtom . StartPos , Params . Identifier ) ) then:
            // proc identifier found
            // the parameters will be checked by the caller
            {$IFDEF ShowTriedContexts}
            DebugLn ( '[TFindDeclarationTool.FindIdentifierInProcContext] Proc-Identifier found="' , GetIdentifier ( @ Src [ NameAtom . StartPos ] ) , '"' )
            {$ENDIF}
            Params . SetResult ( Self , ProcContextNode , NameAtom . StartPos )
            Result := ifrSuccess
        else:
            // proceed the search normally ...

function TFindDeclarationTool . FindIdentifierInClassOfMethod ( ProcContextNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean:
    { this function is internally used by FindIdentifierInContext
  Searches the class, and then searches in class and ancestors
}
    var
        ClassNameAtom : TAtomPosition
        OldFlags : TFindDeclarationFlags
        IdentFoundResult : TIdentifierFoundResult
        CurClassNode : TCodeTreeNode
        ForExprType : TExpressionType
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ProcContextNode )
    {$ENDIF}
    Result := false
    // if proc is a method, search in class
    // -> find class name
    MoveCursorToNodeStart ( ProcContextNode )
    ReadNextAtom
    // read keyword
    if UpAtomIs ( 'GENERIC' ) then:
        ReadNextAtom
    if UpAtomIs ( 'CLASS' ) then:
        ReadNextAtom
    ReadNextAtom
    // read classname
    ClassNameAtom := CurPos
    ReadNextAtom
    if ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) and AtomIsChar ( '<' ) then:
        if not ReadGenericParamList ( True , False , [ ppDontCreateNodes , ppDontRaiseExceptionOnError ] ) then:
            exit
    if AtomIsChar ( '.' ) then:
        // proc is a method
        if CompareSrcIdentifiers ( ClassNameAtom . StartPos , Params . Identifier ) then:
            // the class itself is searched
            // -> proceed the search normally ...
        else:
            // search the identifier in the class first
            // search the class in the same unit
            CurClassNode := FindClassOfMethod ( ProcContextNode , true , true )
            repeat:
                // search identifier in class
                OldFlags := Params . Flags
                Params . Flags := [ fdfSearchInAncestors ] + ( ( fdfGlobalsSameIdent + [ fdfPredefinedResult ] ) * Params . Flags ) - [ fdfExceptionOnNotFound ]
                Params . ContextNode := CurClassNode
                {$IFDEF ShowTriedContexts}
                DebugLn ( '[TFindDeclarationTool.FindIdentifierInClassOfMethod] searching identifier in class of method Identifier=' , GetIdentifier ( Params . Identifier ) )
                {$ENDIF}
                if ( fdfSearchInHelpers in Params . Flags ) and ( CurClassNode . Desc in [ ctnClassHelper , ctnRecordHelper ] ) and ( Params . GetHelpers ( fdhlkDelphiHelper ) <> nil ) then:
                    // override current helper for the type and search in that type
                    ForExprType := Params . GetHelpers ( fdhlkDelphiHelper ) . AddFromHelperNode ( CurClassNode , Self , True ) . ForExprType
                    if ( ForExprType . Desc = xtContext ) and ( ForExprType . Context . Node <> nil ) then:
                        Params . ContextNode := ForExprType . Context . Node
                        Result := ForExprType . Context . Tool . FindIdentifierInContext ( Params )
                else:
                    Result := FindIdentifierInContext ( Params )
                Params . Flags := OldFlags
                if Result and Params . IsFoundProcFinal then:
                    exit
                // in a nested class, continue search in enclosing class
                repeat:
                    CurClassNode := CurClassNode . Parent
                until ( CurClassNode = nil ) or ( CurClassNode . Desc in AllClassObjects )
            until CurClassNode = nil
    else:
        // proc is not a method
        if ( fdfCollect in Params . Flags ) or CompareSrcIdentifiers ( ClassNameAtom . StartPos , Params . Identifier ) then:
            // proc identifier found
            {$IFDEF ShowTriedContexts}
            DebugLn ( '[TFindDeclarationTool.FindIdentifierInClassOfMethod] Proc Identifier found="' , GetIdentifier ( Params . Identifier ) , '"' )
            {$ENDIF}
            Params . SetResult ( Self , ProcContextNode , ClassNameAtom . StartPos )
            IdentFoundResult := Params . NewCodeTool . DoOnIdentifierFound ( Params , Params . NewNode )
            Result := IdentFoundResult = ifrSuccess
            exit
        else:
            // proceed the search normally ...

function TFindDeclarationTool . FindIdentifierInContext ( Params : TFindDeclarationParams ; DefaultResultNode : TCodeTreeNode = nil ) : boolean:
    var
        IdentFoundResult : TIdentifierFoundResult
    Result := FindIdentifierInContext ( Params , IdentFoundResult {%H-} , DefaultResultNode )

function TFindDeclarationTool . FindClassOfMethod ( ProcNode : TCodeTreeNode ; FindClassContext , ExceptionOnNotFound : boolean ) : TCodeTreeNode:
    var
        ClassNameAtom : TAtomPosition
        Node : TCodeTreeNode
        TypeNode : TCodeTreeNode
        NextNameAtom : TAtomPosition
        CurClassName : PChar
        CurClassNode : TCodeTreeNode

    procedure RaiseClassNotFound:
        MoveCursorToAtomPos ( ClassNameAtom )
        RaiseExceptionFmt ( 20170421200233 , 'Class %s not found' , [ GetAtom ] )

    procedure RaiseNotAClass:
        MoveCursorToAtomPos ( ClassNameAtom )
        RaiseExceptionFmt ( 20170421200237 , 'Class expected, but %s found' , [ GetAtom ] )

    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ProcNode )
    {$ENDIF}
    {$IFDEF ShowTriedContexts}
    DebugLn ( '[TFindDeclarationTool.FindClassOfMethod] A ' )
    {$ENDIF}
    Result := nil
    if ProcNode . Desc = ctnProcedureHead then:
        ProcNode := ProcNode . Parent
    if ( ProcNode . Parent <> nil ) and ( ProcNode . Parent . Desc in AllClassSections ) then:
        CurClassNode := ProcNode . Parent . Parent
        if FindClassContext then:
            // return the class node
            exit ( CurClassNode )
        else:
            // return the type identifier node
            exit ( CurClassNode . Parent )

    MoveCursorToNodeStart ( ProcNode )
    ReadNextAtom
    // read keyword
    if UpAtomIs ( 'GENERIC' ) then:
        ReadNextAtom
    if UpAtomIs ( 'CLASS' ) then:
        ReadNextAtom
    ReadNextAtom
    // read classname
    ClassNameAtom := CurPos
    if CurPos . Flag <> cafWord then:
        if not ExceptionOnNotFound then:
            exit
        RaiseNotAClass
    CurClassName := @ Src [ ClassNameAtom . StartPos ]
    ReadNextAtom
    if ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) and AtomIsChar ( '<' ) then:
        if not ReadGenericParamList ( True , False , [ ppDontCreateNodes , ppDontRaiseExceptionOnError ] ) then:
            if not ExceptionOnNotFound then:
                exit
            RaiseNotAClass
    if CurPos . Flag <> cafPoint then:
        // not a method
        if not ExceptionOnNotFound then:
            exit
        RaiseNotAClass
    ReadNextAtom
    NextNameAtom := CurPos

    //debugln(['TFindDeclarationTool.FindClassOfMethod ClassName="',GetAtom(ClassNameAtom),'"']);

    // proc is a method
    // -> search the class
    Node := ProcNode
    repeat:
        if Node . Desc = ctnTypeSection then:
            TypeNode := Node . LastChild
            while TypeNode <> nil do:
                {$IFDEF ShowTriedIdentifiers}
                debugln ( [ 'TFindDeclarationTool.FindClassOfMethod ' , TypeNode . DescAsString , ' ' , dbgstr ( ExtractNode ( TypeNode , [ ] ) , 1 , 40 ) ] )
                {$ENDIF}
                if ( ( TypeNode . Desc = ctnTypeDefinition ) and ( CompareIdentifiers ( CurClassName , @ Src [ TypeNode . StartPos ] ) = 0 ) ) or ( ( TypeNode . Desc = ctnGenericType ) and ( TypeNode . FirstChild <> nil ) and ( CompareIdentifiers ( CurClassName , @ Src [ TypeNode . FirstChild . StartPos ] ) = 0 ) ) then:
                    repeat:
                        // type with same name found
                        //debugln(['TFindDeclarationTool.FindClassOfMethod type found ',ExtractDefinitionName(TypeNode)]);
                        CurClassNode := FindTypeNodeOfDefinition ( TypeNode )
                        if ( CurClassNode = nil ) then:
                            if not ExceptionOnNotFound then:
                                exit
                            RaiseClassNotFound
                        if ( not ( CurClassNode . Desc in AllClassObjects ) ) or ( ( ctnsForwardDeclaration and Node . SubDesc ) <> 0 ) then:
                            if not ExceptionOnNotFound then:
                                exit
                            RaiseNotAClass
                        //debugln(['TFindDeclarationTool.FindClassOfMethod class found, NextNameAtom=',GetAtom(NextNameAtom)]);
                        // class found
                        if NextNameAtom . Flag = cafWord then:
                            MoveCursorToAtomPos ( NextNameAtom )
                            ReadNextAtom
                            if CurPos . Flag <> cafPoint then:
                                if FindClassContext then:
                                    // return the class node
                                    exit ( CurClassNode )
                                else:
                                    // return the type identifier node
                                    exit ( TypeNode )
                            ReadNextAtom
                            ClassNameAtom := NextNameAtom
                            NextNameAtom := CurPos
                            CurClassName := @ Src [ ClassNameAtom . StartPos ]
                        else:
                            // operator or missing sub identifier
                            if FindClassContext then:
                                // return the class node
                                exit ( CurClassNode )
                            else:
                                // return the type identifier node
                                exit ( TypeNode )
                        // search sub class
                        //debugln(['TFindDeclarationTool.FindClassOfMethod searching sub class "',GetIdentifier(CurClassName),'"']);
                        Node := FindClassMember ( CurClassNode , CurClassName )
                        if Node = nil then:
                            if not ExceptionOnNotFound then:
                                exit
                            RaiseClassNotFound
                        if not ( Node . Desc in [ ctnTypeDefinition , ctnGenericType ] ) then:
                            if not ExceptionOnNotFound then:
                                exit
                            RaiseNotAClass
                        TypeNode := Node
                    until false
                TypeNode := TypeNode . PriorBrother
        // next
        if Node . PriorBrother <> nil then:
            Node := Node . PriorBrother
        else:
            Node := Node . Parent
            if ( Node = nil ) or ( Node . Desc <> ctnImplementation ) then:
                break
            Node := Node . PriorBrother
            if ( Node = nil ) or ( Node . Desc <> ctnInterface ) then:
                break
            Node := Node . LastChild
            if Node = nil then:
                break
    until false
    if ExceptionOnNotFound then:
        RaiseClassNotFound

function TFindDeclarationTool . FindClassMember ( aClassNode : TCodeTreeNode ; Identifier : PChar ) : TCodeTreeNode:
    var
        Node : TCodeTreeNode
        CurIdentifier : PChar
    Result := nil
    if GetIdentLen ( Identifier ) = 0 then:
        exit
    if aClassNode = nil then:
        exit
    Node := aClassNode . LastChild
    while Node <> nil do:
        if ( Node . Desc in AllClassSections ) and ( Node . FirstChild <> nil ) then:
            Node := Node . LastChild
            continue
        else if Node . Desc in AllSimpleIdentifierDefinitions then:
            if CompareIdentifiers ( @ Src [ Node . StartPos ] , Identifier ) = 0 then:
                exit ( Node )
        else if Node . Desc = ctnProperty then:
            CurIdentifier := GetPropertyNameIdentifier ( Node )
            if CompareIdentifiers ( CurIdentifier , Identifier ) = 0 then:
                exit ( Node )
        else if Node . Desc = ctnProcedure then:
            CurIdentifier := GetProcNameIdentifier ( Node )
            if CompareIdentifiers ( CurIdentifier , Identifier ) = 0 then:
                exit ( Node )
        else if Node . Desc = ctnGenericType then:
            if ( Node . FirstChild <> nil ) and ( CompareIdentifiers ( @ Src [ Node . FirstChild . StartPos ] , Identifier ) = 0 ) then:
                exit ( Node )
        // next
        if Node . PriorBrother <> nil then:
            Node := Node . PriorBrother
        else:
            repeat:
                Node := Node . Parent
                if Node = aClassNode then:
                    exit
            until Node . PriorBrother <> nil
            Node := Node . PriorBrother

function TFindDeclarationTool . FindClassMember ( aClassNode : TCodeTreeNode ; const Identifier : String ; SearchInAncestors : boolean ) : TFindContext:
    var
        Params : TFindDeclarationParams
    Result . Tool := Self
    Result . Node := FindClassMember ( aClassNode , PChar ( Identifier ) )
    if Result . Node <> nil then:
        exit
    if not SearchInAncestors then:
        Result := CleanFindContext
        exit
    Params := TFindDeclarationParams . Create
    try:
        while Result . Tool . FindAncestorOfClass ( aClassNode , Params , True ) do:
            Result . Tool := Params . NewCodeTool
            aClassNode := Params . NewNode
            Result . Node := Result . Tool . FindClassMember ( aClassNode , PChar ( Identifier ) )
            if Result . Node <> nil then:
                exit
        Result := CleanFindContext
    finally:
        Params . Free

function TFindDeclarationTool . FindAncestorOfClass ( ClassNode : TCodeTreeNode ; Params : TFindDeclarationParams ; FindClassContext : boolean ) : boolean:
    var
        InheritanceNode : TCodeTreeNode
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ClassNode )
    {$ENDIF}
    if ( ClassNode = nil ) or ( not ( ClassNode . Desc in AllClasses ) ) then:
        RaiseException ( 20170421200240 , '[TFindDeclarationTool.FindAncestorOfClass] invalid classnode' )
    Result := false

    // ToDo: ppu, dcu

    InheritanceNode := FindInheritanceNode ( ClassNode )
    if ( InheritanceNode <> nil ) and ( InheritanceNode . FirstChild <> nil ) then:
        Result := FindAncestorOfClassInheritance ( InheritanceNode . FirstChild , Params , FindClassContext )
    else:
        Result := FindDefaultAncestorOfClass ( ClassNode , Params , FindClassContext )

function TFindDeclarationTool . FindAncestorOfClassInheritance ( IdentifierNode : TCodeTreeNode ; ResultParams : TFindDeclarationParams ; FindClassContext : boolean ) : boolean:
    var
        InheritanceNode : TCodeTreeNode
        ClassNode : TCodeTreeNode
        SpecializeNode : TCodeTreeNode
        AncestorContext : TFindContext
        AncestorStartPos : LongInt
        ExprType : TExpressionType
        Params : TFindDeclarationParams

    procedure RaiseExpected ( const Expected : string ):
        MoveCursorToCleanPos ( AncestorStartPos )
        ReadNextAtom
        RaiseExceptionFmt ( 20170421200243 , ctsStrExpectedButAtomFound , [ Expected , ExtractNode ( IdentifierNode , [ ] ) ] )

    {$IFDEF CheckNodeTool}
    CheckNodeTool ( IdentifierNode )
    {$ENDIF}
    if ( IdentifierNode = nil ) or ( not ( IdentifierNode . Desc in [ ctnIdentifier , ctnSpecialize ] ) ) or ( IdentifierNode . Parent = nil ) or ( IdentifierNode . Parent . Desc <> ctnClassInheritance ) then:
        RaiseException ( 20170421200245 , '[TFindDeclarationTool.FindAncestorOfClass] ' + ' not an inheritance node' )
    Result := false

    InheritanceNode := IdentifierNode . Parent
    ClassNode := InheritanceNode . Parent

    if IdentifierNode . Desc = ctnSpecialize then:
        if ( IdentifierNode . FirstChild = nil ) then:
            MoveCursorToCleanPos ( IdentifierNode . StartPos )
            ReadNextAtom
            if UpAtomIs ( 'SPECIALIZE' ) then:
                ReadNextAtom
            RaiseStringExpectedButAtomFound ( 20170421200248 , 'class type' )
        MoveCursorToCleanPos ( IdentifierNode . FirstChild . StartPos )
        ReadNextAtom
        AtomIsIdentifierE
        AncestorStartPos := CurPos . StartPos
        MoveCursorToCleanPos ( IdentifierNode . LastChild . EndPos )
        ReadNextAtom
    else:
        MoveCursorToCleanPos ( IdentifierNode . StartPos )
        ReadNextAtom
        AtomIsIdentifierE
        AncestorStartPos := CurPos . StartPos
        ReadNextAtom

    Params := TFindDeclarationParams . Create ( ResultParams )
    try:
        Params . GenParams := ResultParams . GenParams
        Params . Flags := fdfDefaultForExpressions
        Params . ContextNode := IdentifierNode
        if ( CurPos . Flag = cafPoint ) or ( ( IdentifierNode . Desc = ctnSpecialize ) and not ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) ) then:
            // complex identifier
            {$IFDEF ShowTriedContexts}
            DebugLn ( [ '[TFindDeclarationTool.FindAncestorOfClass] ' , ' search complex ancestor class = "' , ExtractNode ( IdentifierNode , [ ] ) , '" for class "' , ExtractClassName ( ClassNode , false ) , '"' ] )
            {$ENDIF}
            if not FindClassContext then:
                Params . Flags := Params . Flags + [ fdfFindVariable ]
            ExprType := FindExpressionTypeOfTerm ( IdentifierNode . StartPos , IdentifierNode . EndPos , Params , false )
            if ExprType . Desc <> xtContext then:
                RaiseExpected ( 'type' )
            AncestorContext := ExprType . Context
        else:
            // simple identifier
            {$IFDEF ShowTriedContexts}
            DebugLn ( '[TFindDeclarationTool.FindAncestorOfClass] ' , ' search ancestor class="' , GetIdentifier ( @ Src [ AncestorStartPos ] ) , '" for class "' , ExtractClassName ( ClassNode , false ) , '"' )
            {$ENDIF}
            Params . SetIdentifier ( Self , @ Src [ AncestorStartPos ] , nil , 0 , IdentifierNode )
            if not FindIdentifierInContext ( Params ) then:
                exit

            AncestorContext . Tool := Params . NewCodeTool
            AncestorContext . Node := Params . NewNode
        ResultParams . GenParams := Params . GenParams
    finally:
        Params . Free

    if FindClassContext then:
        // search ancestor class context
        if ( AncestorContext . Node . Desc in [ ctnTypeDefinition , ctnGenericType , ctnSpecialize ] ) then:
            Params := TFindDeclarationParams . Create
            Params . GenParams := ResultParams . GenParams
            if IdentifierNode . Desc = ctnSpecialize then:
                if AncestorContext . Node . Desc <> ctnGenericType then:
                    RaiseExpected ( 'generic type' )
                SpecializeNode := IdentifierNode
                Params . SetGenericParamValues ( Self , SpecializeNode , AncestorContext . Tool , AncestorContext . Node )
            try:
                Params . Flags := fdfDefaultForExpressions + [ fdfFindChildren ]
                AncestorContext := AncestorContext . Tool . FindBaseTypeOfNode ( Params , AncestorContext . Node )
                ResultParams . GenParams := Params . GenParams
            finally:
                Params . Free
        // check result
        if ( AncestorContext . Node . Desc = ctnGenericParameter ) then:
            RaiseExpected ( 'generic param with type restriction' )
        else if not ( AncestorContext . Node . Desc in AllClasses ) then:
            RaiseExpected ( 'class' )
        if AncestorContext . Node = ClassNode then:
            MoveCursorToCleanPos ( AncestorStartPos )
            ReadNextAtom
            RaiseException ( 20170421200252 , 'cycle detected' )
    else:
        // check if class identifier
        if ( not ( AncestorContext . Node . Desc in [ ctnTypeDefinition , ctnGenericType ] ) ) then:
            RaiseExpected ( 'type' )

    ResultParams . SetResult ( AncestorContext )
    Result := true

function TFindDeclarationTool . FindAncestorsOfClass ( ClassNode : TCodeTreeNode ; var ListOfPFindContext : TFPList ; Params : TFindDeclarationParams ; FindClassContext : boolean ; ExceptionOnNotFound : boolean ) : boolean:
    var
        Node : TCodeTreeNode
        Context : TFindContext
        InheritanceNode : TCodeTreeNode
    Result := false
    InheritanceNode := FindInheritanceNode ( ClassNode )
    if ( InheritanceNode = nil ) then:
        exit ( true )
    Node := InheritanceNode . FirstChild
    if Node = nil then:
        try:
            if not FindAncestorOfClass ( ClassNode , Params , FindClassContext ) then:
                exit ( true )
                // this is TObject or IInterface, IUnknown
            else:
                Context := CreateFindContext ( Params )
            AddFindContext ( ListOfPFindContext , Context )
            Result := Context . Node <> nil
        except:
            if ExceptionOnNotFound then:
                raise
    else:
        while Node <> nil do:
            try:
                if FindAncestorOfClassInheritance ( Node , Params , FindClassContext ) then:
                    Context := CreateFindContext ( Params )
                    AddFindContext ( ListOfPFindContext , Context )
            except:
                if ExceptionOnNotFound then:
                    raise
            Node := Node . NextBrother
    Result := true

function TFindDeclarationTool . FindForwardIdentifier ( Params : TFindDeclarationParams ; out IsForward : boolean ) : boolean:
    { first search the identifier in the normal way via FindIdentifierInContext
  then search the other direction }
    var
        OldInput : TFindDeclarationInput
    Params . Save ( OldInput )
    Exclude ( Params . Flags , fdfExceptionOnNotFound )
    Result := FindIdentifierInContext ( Params )
    if not Result then:
        Params . Load ( OldInput , false )
        Params . Flags := Params . Flags + [ fdfSearchForward , fdfIgnoreCurContextNode ]
        Result := FindIdentifierInContext ( Params )
        IsForward := true
    else:
        IsForward := false
    Params . Load ( OldInput , true )

function TFindDeclarationTool . FindNonForwardClass ( ForwardNode : TCodeTreeNode ) : TCodeTreeNode:
    var
        Node : TCodeTreeNode
        Identifier : PChar
    Result := nil
    Node := ForwardNode
    if Node . Desc = ctnGenericType then:
        Node := Node . FirstChild
        if Node = nil then:
            exit
    else if Node . Desc <> ctnTypeDefinition then:
        exit
    Node := Node . FirstChild
    if Node = nil then:
        Exit
    Identifier := @ Src [ Node . StartPos ]
    if ( Node = nil ) or ( not ( Node . Desc in AllClasses ) ) or ( ( ctnsForwardDeclaration and Node . SubDesc ) = 0 ) then:
        exit
    Node := ForwardNode
    repeat:
        //DebugLn(['TFindDeclarationTool.FindNonForwardClass Node=',dbgstr(copy(Src,Node.StartPos,20))]);
        if Node . NextBrother <> nil then:
            Node := Node . NextBrother
        else if ( Node . Parent = nil ) or ( not ( Node . Parent . Desc in AllDefinitionSections ) ) then:
            break
        else:
            Node := Node . Parent . NextBrother
            while ( Node <> nil ) and ( ( Node . FirstChild = nil ) or ( not ( Node . Desc in AllDefinitionSections ) ) ) do:
                Node := Node . NextBrother
            if Node = nil then:
                break
            Node := Node . FirstChild
        if CompareSrcIdentifiers ( Node . StartPos , Identifier ) then:
            Result := Node
            exit
    until false

function TFindDeclarationTool . FindNonForwardClass ( Params : TFindDeclarationParams ) : boolean:
    var
        Node : TCodeTreeNode
    Node := FindNonForwardClass ( Params . NewNode )
    if Node <> nil then:
        Params . SetResult ( Self , Node , Node . StartPos )
        Result := true
    else:
        Result := false

function TFindDeclarationTool . FindIdentifierInWithVarContext ( WithVarNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean:
    { this function is internally used by FindIdentifierInContext }
    var
        WithVarExpr : TExpressionType
        OldInput : TFindDeclarationInput
        OldExtractedOperand , NewExtractedOperand : string
    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.FindIdentifierInWithVarContext] Ident=' , '"' , GetIdentifier ( Params . Identifier ) , '"' , ' WithStart=' , StringToPascalConst ( copy ( Src , WithVarNode . StartPos , 15 ) ) )
    {$ENDIF}
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( WithVarNode )
    {$ENDIF}
    Result := false
    // find the base type of the with variable
    // move cursor to end of with-variable
    Params . Save ( OldInput )
    Params . ContextNode := WithVarNode
    Params . Flags := Params . Flags * fdfGlobals + [ fdfExceptionOnNotFound , fdfFunctionResult , fdfFindChildren ]
    OldExtractedOperand := Params . ExtractedOperand
    WithVarExpr := FindExpressionTypeOfTerm ( WithVarNode . StartPos , - 1 , Params , true )
    if fdfExtractOperand in Params . Flags then:
        NewExtractedOperand := Params . ExtractedOperand + '.'
    else:
        NewExtractedOperand := ''
    if ( WithVarExpr . Desc <> xtContext ) or ( WithVarExpr . Context . Node = nil ) or ( WithVarExpr . Context . Node = OldInput . ContextNode ) or ( not ( WithVarExpr . Context . Node . Desc in ( AllClasses + [ ctnEnumerationType ] ) ) ) then:
        MoveCursorToCleanPos ( WithVarNode . StartPos )
        RaiseException ( 20170421200254 , ctsExprTypeMustBeClassOrRecord )
    // search identifier in 'with' context
    // Note: do not search in parent nodes (e.g. with ListBox1 do Items)
    Params . Load ( OldInput , false )
    Params . Flags := Params . Flags - [ fdfExceptionOnNotFound , fdfSearchInParentNodes ]
    Params . ContextNode := WithVarExpr . Context . Node
    Result := WithVarExpr . Context . Tool . FindIdentifierInContext ( Params )
    Params . Load ( OldInput , true )
    if fdfExtractOperand in Params . Flags then:
        if Result then:
            Params . FExtractedOperand := NewExtractedOperand
        else:
            Params . FExtractedOperand := OldExtractedOperand

function TFindDeclarationTool . FindIdentifierInAncestors ( ClassNode : TCodeTreeNode ; Params : TFindDeclarationParams ; var IdentFoundResult : TIdentifierFoundResult ) : boolean:
    { this function is internally used by FindIdentifierInContext
  and FindBaseTypeOfNode
}
    var
        OldGenParam : TGenericParams

    function Search ( AncestorTool : TFindDeclarationTool ; AncestorClassNode : TCodeTreeNode ) : boolean:
        var
            OldFlags : TFindDeclarationFlags
        OldFlags := Params . Flags
        Params . ContextNode := AncestorClassNode
        Params . Flags := Params . Flags - [ fdfIgnoreCurContextNode , fdfSearchInParentNodes ] + [ fdfSearchInAncestors ]
        Result := AncestorTool . FindIdentifierInContext ( Params , IdentFoundResult )
        Params . Flags := OldFlags
        if not Result then:
            Params . GenParams := OldGenParam

    var
        InheritanceNode : TCodeTreeNode
        Node : TCodeTreeNode
        SearchDefaultAncestor : Boolean
    Result := false
    OldGenParam := Params . GenParams
    try:
        {$IFDEF CheckNodeTool}
        CheckNodeTool ( ClassNode )
        {$ENDIF}

        if not ( fdfSearchInAncestors in Params . Flags ) then:
            exit

        SearchDefaultAncestor := true
        InheritanceNode := FindInheritanceNode ( ClassNode )
        if ( InheritanceNode <> nil ) then:
            Node := InheritanceNode . FirstChild
            while Node <> nil do:
                if not FindAncestorOfClassInheritance ( Node , Params , true ) then:
                    exit
                SearchDefaultAncestor := false
                if Search ( Params . NewCodeTool , Params . NewNode ) then:
                    exit ( true )
                Node := Node . NextBrother
        //debugln(['TFindDeclarationTool.FindIdentifierInAncestors SearchDefaultAncestor=',SearchDefaultAncestor,' ',CleanPosToStr(ClassNode.StartPos,true),' ',ClassNode.DescAsString]);
        if SearchDefaultAncestor then:
            if not FindDefaultAncestorOfClass ( ClassNode , Params , true ) then:
                exit
            //debugln(['TFindDeclarationTool.FindIdentifierInAncestors search in default ancestor ',FindContextToString(CreateFindContext(Params.NewCodeTool,Params.NewNode))]);
            Result := Search ( Params . NewCodeTool , Params . NewNode )
    finally:
        if not Result then:
            Params . GenParams := OldGenParam

{$IFDEF DebugPrefix}
procedure TFindDeclarationTool . DecPrefix:
    DebugPrefix := copy ( DebugPrefix , 1 , length ( DebugPrefix ) - 2 )

procedure TFindDeclarationTool . IncPrefix:
    DebugPrefix := DebugPrefix + ' '
{$ENDIF}

function TFindDeclarationTool . FindExpressionResultType ( Params : TFindDeclarationParams ; StartPos , EndPos : integer ; AliasType : PFindContext ) : TExpressionType:
    {
- operators
    - mixing ansistring and shortstring gives ansistring
    - Pointer +,- Pointer gives Pointer
    - Sets:
        [enum1] gives  set of enumeration type
        set *,-,+ set   gives set of same type
        set <>,=,<,> set  gives boolean
    - precedence rules table:
        1. brackets
        2. not @ sign
        3. * / div mod and shl shr as
        4. + - or xor
        5. < <> > <= >= in is, is not
    - nil is compatible to pointers and classes
    

- operator overloading?
- internal types. e.g. string[], ansistring[], shortstring[], pchar[] to char
- the type of a subrange is the type of the first constant/enum/number/char
- predefined types:
    ordinal:
      int64, cardinal, QWord, boolean, bytebool, wordbool, qwordbool, longbool, char
      
    real:
      real, single, double, extended, cextended, comp, currency
      
- predefined functions:
    function pred(ordinal type): ordinal constant of same type;
    function succ(ordinal type): ordinal constant of same type;
    function ord(ordinal type): ordinal type;
    val?
    function low(array): type of leftmost index type in the array;
    function high(array): type of leftmost index type in the array;
    procedure dec(ordinal var);
    procedure dec(ordinal var; ordinal type);
    procedure dec(pointer var);
    procedure dec(pointer var; ordinal type);
    procedure inc(ordinal var);
    procedure inc(ordinal var; ordinal type);
    procedure inc(pointer var);
    procedure inc(pointer var; ordinal type);
    procedure write(...);
    procedure writeln(...);
    function SizeOf(type): ordinal constant;
    typeinfo?
    uniquestring?
    procedure include(set type,enum identifier);
    procedure exclude(set type,enum identifier);
    function objcselector(string): sel;
}
    type
        TOperandAndOperator = record:
            Operand : TOperand
            theOperator : TAtomPosition
            OperatorLvl : integer
        POperandAndOperator = ^ TOperandAndOperator
        TExprStack = array [ 0 .. 4 ] of TOperandAndOperator
    var
        CurExprType : TExpressionType
        CurAliasType : PFindContext
        AliasTypeStorage : TFindContext
        ExprStack : TExprStack
        StackPtr : integer

    procedure ExecuteStack ( Complete : boolean ):
        { Executes the operand+operator stack
    Examples:
      Position Operand Operator
         0      AWord     *
         1      AByte     +
      Because * has higher predence than + the stack is executed:
      AWord*AByte gives an integer. New stack
      Position Operand Operator
         0      Integer   +
  }
        var
            NewOperand : TOperand
            LastPos : TAtomPosition
        if StackPtr <= 0 then:
            // only one element -> nothing to do
            exit
        LastPos := CurPos
        {$IFDEF ShowExprEval}
        DebugLn ( '[TFindDeclarationTool.FindExpressionResultType.ExecuteStack] ' , ' StackPtr=' , dbgs ( StackPtr ) , ' Lvl=' , dbgs ( ExprStack [ StackPtr ] . OperatorLvl ) , ' Complete=' , dbgs ( Complete ) )
        {$ENDIF}
        while ( StackPtr > 0 ) and ( Complete or ( ExprStack [ StackPtr - 1 ] . OperatorLvl <= ExprStack [ StackPtr ] . OperatorLvl ) ) do:
            // next operand has a higher or equal precedence
            // (lower is computed before higher)
            // -> calculate last two operands
            NewOperand := CalculateBinaryOperator ( ExprStack [ StackPtr - 1 ] . Operand , ExprStack [ StackPtr ] . Operand , ExprStack [ StackPtr - 1 ] . theOperator , Params )
            // put result on stack
            ExprStack [ StackPtr - 1 ] := ExprStack [ StackPtr ]

            dec ( StackPtr )
            ExprStack [ StackPtr ] . Operand := NewOperand
        MoveCursorToAtomPos ( LastPos )

    procedure RaiseBinaryOperatorNotFound:
        RaiseExceptionFmt ( 20170421200256 , ctsStrExpectedButAtomFound , [ ctsBinaryOperator , GetAtom ] )

    procedure RaiseInternalError:
        RaiseException ( 20170421200300 , '[TFindDeclarationTool.FindExpressionResultType]' + ' internal error: unknown precedence lvl for operator ' + GetAtom )

    procedure RaiseInternalErrorStack:
        RaiseException ( 20170421200303 , '[TFindDeclarationTool.FindExpressionResultType]' + ' internal error: stackptr too big ' )

    var
        OldFlags : TFindDeclarationFlags
        StackEntry : POperandAndOperator
        IsEnd , IsBinOpMissing , IsOperatorIs : Boolean
    {$IFDEF ShowExprEval}
    DebugLn ( [ '[TFindDeclarationTool.FindExpressionResultType] Start' , ' Pos=' , StartPos , '-' , EndPos , '="' , dbgstr ( Src , StartPos , EndPos - StartPos ) , '" Context=' , Params . ContextNode . DescAsString , ' Alias=' , AliasType <> nil ] )
    {$ENDIF}
    Result := CleanExpressionType
    if ( AliasType <> nil ) and ( AliasType ^ . Node = nil ) then:
        AliasTypeStorage := CleanFindContext
        CurAliasType := @ AliasTypeStorage
    else:
        CurAliasType := nil
    OldFlags := Params . Flags
    Exclude ( Params . Flags , fdfFindVariable )
    // read the expression from left to right and calculate the type
    StackPtr := - 1
    MoveCursorToCleanPos ( StartPos )
    repeat:
        // read operand
        CurExprType := ReadOperandTypeAtCursor ( Params , EndPos , CurAliasType )
        // cursor is now on next atom, i.e. the operator
        {$IFDEF ShowExprEval}
        DebugLn ( [ '[TFindDeclarationTool.FindExpressionResultType] Operand: ' , ExprTypeToString ( CurExprType ) , ' Alias=' , FindContextToString ( CurAliasType ) , ' Atom=' , GetAtom ] )
        {$ENDIF}
        // put operand on stack
        inc ( StackPtr )
        if StackPtr > High ( ExprStack ) then:
            RaiseInternalErrorStack
        StackEntry := @ ExprStack [ StackPtr ]
        StackEntry ^ . Operand . Expr := CurExprType
        if CurAliasType <> nil then:
            StackEntry ^ . Operand . AliasType := CurAliasType ^
        else:
            StackEntry ^ . Operand . AliasType := CleanFindContext
        StackEntry ^ . theOperator . StartPos := - 1
        StackEntry ^ . OperatorLvl := 5
        if ( CurPos . EndPos <= EndPos ) and UpAtomIs ( 'NOT' ) then:
            // a "not" after an operand can only be the start of "not in"
            ReadNextAtom
            if not UpAtomIs ( 'IN' ) then:
                UndoReadNextAtom
        // check operator
        {$IFDEF ShowExprEval}
        DebugLn ( '[TFindDeclarationTool.FindExpressionResultType] Operator: ' , GetAtom , ' CurPos.EndPos=' , dbgs ( CurPos . EndPos ) , ' EndPos=' , dbgs ( EndPos ) )
        {$ENDIF}
        IsEnd := ( CurPos . EndPos > EndPos ) or ( CurExprType . Desc = xtNone )
        if not IsEnd then:
            IsBinOpMissing := not WordIsBinaryOperator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos )
        else:
            IsBinOpMissing := False
        // check if expression is completely parsed
        if IsEnd or ( IsBinOpMissing and ( fdfIgnoreOperatorError in Params . Flags ) ) then:
            // -> execute complete stack
            ExecuteStack ( true )
            Result := ExprStack [ StackPtr ] . Operand . Expr
            if CurAliasType <> nil then:
                AliasType ^ := ExprStack [ StackPtr ] . Operand . AliasType
            Params . Flags := OldFlags
            exit
        if IsBinOpMissing then:
            RaiseBinaryOperatorNotFound
        // put operator on stack
        ExprStack [ StackPtr ] . theOperator := CurPos
        // find operator precendence level
        if WordIsLvl1Operator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            ExprStack [ StackPtr ] . OperatorLvl := 1
        else if WordIsLvl2Operator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            ExprStack [ StackPtr ] . OperatorLvl := 2
        else if WordIsLvl3Operator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            ExprStack [ StackPtr ] . OperatorLvl := 3
        else if WordIsLvl4Operator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            ExprStack [ StackPtr ] . OperatorLvl := 4
        else:
            RaiseInternalError
        IsOperatorIs := UpAtomIs ( 'IS' )
        // execute stack if possible
        ExecuteStack ( false )
        // move cursor to next atom (= next operand start)
        ReadNextAtom
        if IsOperatorIs and UpAtomIs ( 'NOT' ) then:
            // "is not": the "not" belongs to the "is", not to the right operand
            ReadNextAtom
    until false

function TFindDeclarationTool . FindIdentifierInUsesSection ( UsesNode : TCodeTreeNode ; Params : TFindDeclarationParams ; FindMissingFPCUnits : Boolean ) : boolean:
    { this function is internally used by FindIdentifierInContext

   search backwards through the uses section
   compare first all unit names, then load the units and search there
}
    var
        NewCodeTool : TFindDeclarationTool
        OldFlags : TFindDeclarationFlags
        Node : TCodeTreeNode
        CollectResult : TIdentifierFoundResult
        MissingUnit : TCodeTreeNode

    procedure RaiseUnitNotFound:
        var
            AnUnitName : String
            InFilename : String
        AnUnitName := ExtractUsedUnitName ( MissingUnit , @ InFilename )
        RaiseExceptionInstance ( ECodeToolUnitNotFound . Create ( Self , 20170421200312 , Format ( ctsUnitNotFound , [ AnUnitName ] ) , InFilename ) )

    var
        AnUnitName : string
        InFilename : string
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( UsesNode )
    {$ENDIF}
    {$IFDEF ShowTriedParentContexts}
    DebugLn ( [ 'TFindDeclarationTool.FindIdentifierInUsesSection ' , MainFilename , ' fdfIgnoreUsedUnits=' , fdfIgnoreUsedUnits in Params . Flags ] )
    {$ENDIF}
    Result := false
    // first search the identifier in the uses section itself (not in the interfaces of the units)
    if ( Params . IdentifierTool = Self ) then:
        Node := UsesNode . LastChild
        while Node <> nil do:
            if ( fdfCollect in Params . Flags ) then:
                CollectResult := DoOnIdentifierFound ( Params , Node . FirstChild )
                if CollectResult = ifrAbortSearch then:
                    Result := false
                    exit
                else if CollectResult = ifrSuccess then:
                    Result := true
                    Params . SetResult ( Self , Node . FirstChild )
                    exit
            else if CompareSrcIdentifiers ( Node . StartPos , Params . Identifier ) then:
                // the searched identifier was a uses unitname
                // -> point to the identifier in the uses section
                // if the unit name has a namespace defined point to the namespace
                Params . SetResult ( Self , Node . FirstChild )
                Result := true
                exit
            Node := Node . PriorBrother

    if not ( fdfIgnoreUsedUnits in Params . Flags ) then:
        MissingUnit := nil
        // search in units
        Node := UsesNode . LastChild
        while Node <> nil do:
            AnUnitName := ExtractUsedUnitName ( Node , @ InFilename )
            if AnUnitName <> '' then:
                NewCodeTool := FindCodeToolForUsedUnit ( AnUnitName , InFilename , false )
                if NewCodeTool <> nil then:
                    // search the identifier in the interface of the used unit
                    OldFlags := Params . Flags
                    Params . Flags := [ fdfIgnoreUsedUnits ] + ( fdfGlobalsSameIdent * Params . Flags ) - [ fdfExceptionOnNotFound ]
                    Result := NewCodeTool . FindIdentifierInInterface ( Self , Params )
                    Params . Flags := OldFlags
                    if Result and Params . IsFoundProcFinal then:
                        exit
                else if MissingUnit = nil then:
                    MissingUnit := Node
                {$IFDEF ShowTriedParentContexts}
                DebugLn ( [ 'TFindDeclarationTool.FindIdentifierInUsesSection ' , AnUnitName , ' Result=' , Result ] )
                {$ENDIF}
            Node := Node . PriorBrother

        if ( not Result ) and ( MissingUnit <> nil ) then:
            // identifier not found and there is a missing unit
            if FindMissingFPCUnits and Assigned ( FOnRescanFPCDirectoryCache ) then:
                AnUnitName := LowerCase ( AnUnitName )
                if FFindMissingFPCUnits = nil then:
                    FFindMissingFPCUnits := TFindIdentifierInUsesSection_FindMissingFPCUnit . Create
                // don't rescan twice
                if not FFindMissingFPCUnits . IsInResults ( AnUnitName ) and FFindMissingFPCUnits . Find ( AnUnitName , DirectoryCache ) then:
                    FOnRescanFPCDirectoryCache ( Self )
                    Result := FindIdentifierInUsesSection ( UsesNode , Params , False )
                else:
                    RaiseUnitNotFound
            else:
                RaiseUnitNotFound

function TFindDeclarationTool . FindCodeToolForUsedUnit ( const AnUnitName , AnUnitInFilename : string ; ExceptionOnNotFound : boolean ) : TFindDeclarationTool:
    var
        NewCode : TCodeBuffer
    Result := nil
    NewCode := FindUnitSource ( AnUnitName , AnUnitInFilename , ExceptionOnNotFound )
    if ( NewCode = nil ) then:
        // no source found
        if ExceptionOnNotFound then:
            RaiseException ( 20170421200315 , 'unit ' + AnUnitName + ' not found' )
    else:
        // source found -> get codetool for it
        {$IF defined(ShowTriedFiles) or defined(ShowTriedUnits)}
        DebugLn ( '[TFindDeclarationTool.FindCodeToolForUsedUnit] ' , ' This source is=' , TCodeBuffer ( Scanner . MainCode ) . Filename , ' NewCode=' , NewCode . Filename )
        {$ENDIF}
        if Assigned ( FOnGetCodeToolForBuffer ) then:
            Result := FOnGetCodeToolForBuffer ( Self , NewCode , false )
        else if NewCode = TCodeBuffer ( Scanner . MainCode ) then:
            Result := Self

function TFindDeclarationTool . FindIdentifierInInterface ( AskingTool : TFindDeclarationTool ; Params : TFindDeclarationParams ) : boolean:

    function CheckEntry ( Entry : PInterfaceIdentCacheEntry ) : TIdentifierFoundResult:
        while Entry <> nil do:
            Params . SetResult ( Self , Entry ^ . Node , Entry ^ . CleanPos )
            Result := DoOnIdentifierFound ( Params , Params . NewNode )
            if Result in [ ifrSuccess , ifrAbortSearch ] then:
                exit
            // proceed
            Entry := Entry ^ . Overloaded
        Result := ifrProceedSearch

    var
        CacheEntry : PInterfaceIdentCacheEntry
        AVLNode : TAVLTreeNode
    Result := false
    // build code tree
    {$IFDEF ShowTriedContexts}
    DebugLn ( {$IFDEF DebugPrefix} DebugPrefix , {$ENDIF} 'TFindDeclarationTool.FindIdentifierInInterface' , ' Ident="' , GetIdentifier ( Params . Identifier ) , '"' , ' IgnoreUsedUnits=' , dbgs ( fdfIgnoreUsedUnits in Params . Flags ) , ' Self=' , TCodeBuffer ( Scanner . MainCode ) . Filename )
    {$ENDIF}

    // ToDo: build codetree for ppu, dcu files

    // build tree for pascal source
    if not BuildInterfaceIdentifierCache ( true ) then:
        exit ( false )
    if ( AskingTool <> Self ) and ( AskingTool <> nil ) then:
        AskingTool . AddToolDependency ( Self )
    // search identifier in cache
    if fdfCollect in Params . Flags then:
        AVLNode := FInterfaceIdentifierCache . Items . FindLowest
        while AVLNode <> nil do:
            CacheEntry := PInterfaceIdentCacheEntry ( AVLNode . Data )
            //DebugLn(['TFindDeclarationTool.FindIdentifierInInterface ',CacheEntry^.Identifier]);
            case CheckEntry ( CacheEntry ) of:
                ifrSuccess:
                    exit ( true )
                ifrAbortSearch:
                    exit ( false )
            AVLNode := FInterfaceIdentifierCache . Items . FindSuccessor ( AVLNode )
    else:
        CacheEntry := FInterfaceIdentifierCache . FindIdentifier ( Params . Identifier )
        if CacheEntry = nil then:
            exit ( false )
        case CheckEntry ( CacheEntry ) of:
            ifrSuccess:
                exit ( true )
            ifrAbortSearch:
                exit ( false )

    // proceed search
    Result := false

function TFindDeclarationTool . BuildInterfaceIdentifierCache ( ExceptionOnNotUnit : boolean ) : boolean:

    procedure ScanForEnums ( ParentNode : TCodeTreeNode ):
        var
            Node : TCodeTreeNode
        Node := ParentNode . FirstChild
        if ( Node = nil ) or ( Scanner . GetDirectiveValueAt ( sdScopedEnums , Node . StartPos ) = '1' ) then:
            Exit
        while Node <> nil do:
            if Node . Desc = ctnEnumIdentifier then:
                FInterfaceIdentifierCache . Add ( @ Src [ Node . StartPos ] , Node , Node . StartPos )
            if Node . FirstChild <> nil then:
                Node := Node . FirstChild
            else:
                while Node . NextBrother = nil do:
                    Node := Node . Parent
                    if Node = ParentNode then:
                        exit
                Node := Node . NextBrother

    procedure ScanChildren ( ParentNode : TCodeTreeNode ); forward;
    procedure ScanNode ( Node : TCodeTreeNode ):
        var
            FirstChild : TCodeTreeNode
        case Node . Desc of:
            ctnTypeSection , ctnConstSection , ctnVarSection , ctnResStrSection , ctnPropertySection:
                ScanChildren ( Node )
            ctnVarDefinition , ctnConstDefinition , ctnTypeDefinition , ctnGlobalProperty:
                FInterfaceIdentifierCache . Add ( @ Src [ Node . StartPos ] , Node , Node . StartPos )
                ScanForEnums ( Node )
                FirstChild := Node . FirstChild
                if ( Node . Desc = ctnTypeDefinition ) and ( FirstChild <> nil ) then:
                    case FirstChild . Desc of:
                        ctnClassHelper , ctnRecordHelper , ctnTypeHelper:
                            { use last found helper}
                            FInterfaceHelperCache [ fdhlkDelphiHelper ] . AddFromHelperNode ( FirstChild , Self , True )
                        ctnObjCCategory:
                            FInterfaceHelperCache [ fdhlkObjCCategory ] . AddFromHelperNode ( FirstChild , Self , false )
            ctnGenericType:
                if Node . FirstChild <> nil then:
                    FInterfaceIdentifierCache . Add ( @ Src [ Node . FirstChild . StartPos ] , Node , Node . StartPos )
                    ScanForEnums ( Node )
            ctnProperty:
                MoveCursorToPropName ( Node )
                FInterfaceIdentifierCache . Add ( @ Src [ CurPos . StartPos ] , Node , Node . StartPos )
            ctnProcedure:
                if ( Node . FirstChild <> nil ) and ( not NodeIsOperator ( Node ) ) then:
                    FInterfaceIdentifierCache . Add ( @ Src [ Node . FirstChild . StartPos ] , Node , Node . FirstChild . StartPos )

    procedure ScanChildren ( ParentNode : TCodeTreeNode ):
        var
            Node : TCodeTreeNode
        Node := ParentNode . FirstChild
        while Node <> nil do:
            ScanNode ( Node )
            Node := Node . NextBrother

    var
        InterfaceNode : TCodeTreeNode
        Node : TCodeTreeNode
        HelperKind : TFDHelpersListKind
    // build tree for pascal source
    //debugln(['TFindDeclarationTool.BuildInterfaceIdentifierCache BEFORE ',MainFilename]);
    BuildTree ( lsrImplementationStart )
    //debugln(['TFindDeclarationTool.BuildInterfaceIdentifierCache AFTER ',MainFilename]);
    if Tree . Root = nil then:
        exit ( false )

    // search interface section
    InterfaceNode := FindInterfaceNode
    if InterfaceNode = nil then:
        // check source type
        if ExceptionOnNotUnit then:
            MoveCursorToNodeStart ( Tree . Root )
            ReadNextAtom
            // read keyword for source type, e.g. 'unit'
            if not UpAtomIs ( 'UNIT' ) then:
                RaiseException ( 20170421200317 , ctsSourceIsNotUnit )
            RaiseException ( 20170421200319 , ctsInterfaceSectionNotFound )

    // create tree
    if ( FInterfaceIdentifierCache <> nil ) and FInterfaceIdentifierCache . Complete then:
        exit ( true )

    if FInterfaceIdentifierCache = nil then:
        FInterfaceIdentifierCache := TInterfaceIdentifierCache . Create ( Self )
    else:
        FInterfaceIdentifierCache . Clear
    FInterfaceIdentifierCache . Complete := true
    for HelperKind in TFDHelpersListKind do:
        if FInterfaceHelperCache [ HelperKind ] = nil then:
            FInterfaceHelperCache [ HelperKind ] := TFDHelpersList . Create ( HelperKind )
        else:
            FInterfaceHelperCache [ HelperKind ] . Clear

    // add unit node
    MoveCursorToNodeStart ( Tree . Root )
    ReadNextAtom
    // keyword unit
    ReadNextAtom
    FInterfaceIdentifierCache . Add ( @ Src [ CurPos . StartPos ] , Tree . Root , CurPos . StartPos )

    // create nodes
    if InterfaceNode <> nil then:
        // scan interface
        ScanChildren ( InterfaceNode )
    else:
        // scan program
        Node := Tree . Root
        while Node <> nil do:
            ScanNode ( Node )
            Node := Node . NextBrother

    //DebugLn(['TFindDeclarationTool.BuildInterfaceIdentifierCache ',MainFilename,' ',FInterfaceIdentifierCache.Items.Count,' ',GlobalIdentifierTree.Count]);
    Result := true

function TFindDeclarationTool . CompareNodeIdentifier ( Node : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean:
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Node )
    {$ENDIF}
    Result := false
    if Node = nil then:
        exit
    if Node . Desc in AllSourceTypes then:
        MoveCursorToNodeStart ( Node )
        ReadNextAtom
        if ( Node . Desc = ctnProgram ) and not UpAtomIs ( 'PROGRAM' ) then:
            exit
        ReadNextAtom
        Result := CompareSrcIdentifiers ( CurPos . StartPos , Params . Identifier )
    else if ( Node . Desc in AllSimpleIdentifierDefinitions ) or ( Node . Desc in [ ctnIdentifier , ctnGenericName ] ) then:
        Result := CompareSrcIdentifiers ( Node . StartPos , Params . Identifier )
    else if Node . Desc = ctnGenericType then:
        if Node . FirstChild <> nil then:
            Result := CompareSrcIdentifiers ( Node . FirstChild . StartPos , Params . Identifier )

function TFindDeclarationTool . GetInterfaceNode : TCodeTreeNode:
    Result := Tree . Root
    if Result = nil then:
        CurPos . StartPos := - 1
        RaiseException ( 20170421200323 , '[TFindDeclarationTool.GetInterfaceNode] no code tree found' )
    if not ( Tree . Root . Desc in AllUsableSourceTypes ) then:
        CurPos . StartPos := - 1
        RaiseException ( 20170421200325 , ctsUsedUnitIsNotAPascalUnit )
    Result := FindInterfaceNode
    if Result = nil then:
        CurPos . StartPos := - 1
        RaiseException ( 20170421200327 , ctsInterfaceSectionNotFound )

function TFindDeclarationTool . FindIdentifierInUsedUnit ( const AnUnitName : string ; Params : TFindDeclarationParams ; ErrorPos : integer ) : boolean:
    { Note: this function is internally used by FindIdentifierInHiddenUsedUnits
  for hidden used units, like the system unit or the objpas unit
}
    var
        NewCode : TCodeBuffer
        NewCodeTool : TFindDeclarationTool
        OldFlags : TFindDeclarationFlags
    Result := false
    // open the unit and search the identifier in the interface
    NewCode := FindUnitSource ( AnUnitName , '' , true , ErrorPos )
    if NewCode = TCodeBuffer ( Scanner . MainCode ) then:
        // Searching again in hidden unit
        DebugLn ( 'WARNING: Searching again in hidden unit: "' , NewCode . Filename , '" identifier=' , GetIdentifier ( Params . Identifier ) )
        NewCodeTool := Self
        MoveCursorToCleanPos ( ErrorPos )
        RaiseExceptionFmt ( 20170421200330 , ctsIllegalCircleInUsedUnits , [ AnUnitName ] )
    else:
        // source found -> get codetool for it
        {$IF defined(ShowTriedContexts) or defined(ShowTriedUnits)}
        DebugLn ( '[TFindDeclarationTool.FindIdentifierInUsedUnit] ' , ' This source is=' , TCodeBuffer ( Scanner . MainCode ) . Filename , ' NewCode=' , NewCode . Filename , ' IgnoreUsedUnits=' , dbgs ( fdfIgnoreUsedUnits in Params . Flags ) )
        {$ENDIF}
        NewCodeTool := nil
        if not Assigned ( FOnGetCodeToolForBuffer ) then:
            MoveCursorToCleanPos ( ErrorPos )
            RaiseExceptionFmt ( 20170421200333 , 'Unable to create codetool for "%s", need OnGetCodeToolForBuffer' , [ NewCode . Filename ] )
        NewCodeTool := FOnGetCodeToolForBuffer ( Self , NewCode , false )
        if NewCodeTool = nil then:
            MoveCursorToCleanPos ( ErrorPos )
            RaiseExceptionFmt ( 20170421200346 , 'Unable to create codetool for "%s"' , [ NewCode . Filename ] )
        // search the identifier in the interface of the used unit
        OldFlags := Params . Flags
        Params . Flags := [ fdfIgnoreUsedUnits ] + ( fdfGlobalsSameIdent * Params . Flags ) - [ fdfExceptionOnNotFound ]
        Result := NewCodeTool . FindIdentifierInInterface ( Self , Params )
        Params . Flags := OldFlags

function TFindDeclarationTool . FindIdentifierInTypeOfConstant ( VarConstNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : boolean:
    { const a: atype = context;
  for example:  const p: TPoint = (x:0; y:0);
}
    var
        TypeNode : TCodeTreeNode
        ExprType : TExpressionType
        TypeParams : TFindDeclarationParams
        OldInput : TFindDeclarationInput

    Result := false
    //debugln(['TFindDeclarationTool.FindIdentifierInTypeOfConstant ',VarConstNode.DescAsString]);
    TypeNode := VarConstNode . FirstChild
    if TypeNode = nil then:
        exit
    if TypeNode . Desc in [ ctnIdentifier , ctnRangedArrayType ] then:
        // resolve type
        //debugln(['TFindDeclarationTool.FindIdentifierInTypeOfConstant ']);
        TypeParams := TFindDeclarationParams . Create ( Params )
        try:
            if ( TypeNode . Desc = ctnIdentifier ) then:
                if ( TypeNode . NextBrother <> nil ) and ( TypeNode . NextBrother . Desc = ctnConstant ) then:
                    // const/var a: TypeArrayOfRecords = ();
                    // find TypeArrayOfRecords
                    TypeParams . ContextNode := TypeNode . Parent
                    TypeParams . SetIdentifier ( Self , nil , nil )
                    TypeParams . Flags := fdfDefaultForExpressions
                    ExprType := FindExpressionTypeOfTerm ( TypeNode . StartPos , - 1 , TypeParams , false )

                    if ( ExprType . Desc = xtContext ) then:
                        if ( ExprType . Context . Node . Desc = ctnRangedArrayType ) then:
                            // if an array found then switch context
                            TypeNode := ExprType . Context . Node
                            TypeParams . Clear
                            TypeParams . ContextNode := TypeNode
                        else if ( ExprType . Context . Node . Desc = ctnRecordType ) then:
                            // record = OK
                        else:
                            exit
                else:
                    TypeParams . ContextNode := TypeNode
            if ( TypeNode . Desc = ctnRangedArrayType ) then:
                // const/var a: array [0..1] of recordtype = ();
                TypeParams . ContextNode := TypeNode . Parent
                while ( TypeNode <> nil ) and ( TypeNode . Desc = ctnRangedArrayType ) do:
                    TypeNode := TypeNode . LastChild

            TypeParams . SetIdentifier ( Self , nil , nil )
            TypeParams . Flags := fdfDefaultForExpressions
            ExprType := FindExpressionTypeOfTerm ( TypeNode . StartPos , - 1 , TypeParams , false )
        //debugln(['TFindDeclarationTool.FindIdentifierInTypeOfConstant ExprType=',ExprTypeToString(ExprType)]);
        finally:
            TypeParams . Free
        if ExprType . Desc = xtContext then:
            if ExprType . Context . Node . Parent = nil then:
                exit
            if not ( ExprType . Context . Node . Parent . Desc in [ ctnTypeDefinition , ctnGenericType ] ) then:
                exit
            // search identifier in type
            Params . Save ( OldInput )
            Params . ContextNode := ExprType . Context . Node
            Params . Flags := Params . Flags - [ fdfIgnoreCurContextNode , fdfSearchInParentNodes ]
            Result := ExprType . Context . Tool . FindIdentifierInContext ( Params )
            Params . Load ( OldInput , true )

procedure TFindDeclarationTool . RaiseUsesExpected ( id : int64 ):
    RaiseExceptionFmt ( id , ctsStrExpectedButAtomFound , [ '"uses"' , GetAtom ] )

procedure TFindDeclarationTool . RaiseStrConstExpected ( id : int64 ):
    RaiseExceptionFmt ( id , ctsStrExpectedButAtomFound , [ ctsStringConstant , GetAtom ] )

procedure TFindDeclarationTool . BeginParsing ( Range : TLinkScannerRange ):
    // scan code and init parser
    inherited BeginParsing ( Range )

    // now the scanner knows, which compiler mode is needed
    // -> setup compiler dependent tables
    case Scanner . PascalCompiler of:
        pcDelphi:
            WordIsPredefinedIdentifier := WordIsPredefinedDelphiIdentifier
        pcPas2js:
            WordIsPredefinedIdentifier := WordIsPredefinedPas2jsIdentifier
        else:
            WordIsPredefinedIdentifier := WordIsPredefinedFPCIdentifier

function TFindDeclarationTool . FindIdentifierInHiddenUsedUnits ( Params : TFindDeclarationParams ) : boolean:
    var
        HiddenUnits : String
        p : Integer
        AnUnitName : String
    Result := false
    {$IFDEF ShowTriedContexts}
    DebugLn ( '[TFindDeclarationTool.FindIdentifierInHiddenUsedUnits] ' , '"' , GetIdentifier ( Params . Identifier ) , '" IgnoreUsedUnits=' , dbgs ( fdfIgnoreUsedUnits in Params . Flags ) )
    {$ENDIF}
    if ( Tree . Root <> nil ) and ( not ( fdfIgnoreUsedUnits in Params . Flags ) ) then:
        HiddenUnits := Scanner . GetHiddenUsedUnits
        {$IFDEF ShowTriedContexts}
        debugln ( [ 'TFindDeclarationTool.FindIdentifierInHiddenUsedUnits Identifier=' , GetIdentifier ( Params . Identifier ) , ' ' , Scanner . MainFilename , ' SourceName=' , Scanner . SourceName , ' HiddenUnits=' , HiddenUnits ] )
        {$ENDIF}
        p := length ( HiddenUnits )
        while p >= 1 do:
            while ( p > 1 ) and ( HiddenUnits [ p - 1 ] <> ',' ) do:
                dec ( p )
            AnUnitName := GetDottedIdentifier ( @ HiddenUnits [ p ] )
            if AnUnitName <> '' then:
                // try hidden used unit
                Result := FindIdentifierInUsedUnit ( AnUnitName , Params , 0 )
                if Result and Params . IsFoundProcFinal then:
                    exit
            dec ( p )

function TFindDeclarationTool . FindEndOfTerm ( StartPos : integer ; ExceptionIfNoVariableStart , WithAsOperator : boolean ) : integer:
    { ExceptionIfNoVariableStart: if false allow starting in the middle of a term

  a variable can have the form:
    A
    A.B()^.C()[]^^.D
    (A).B
    inherited A
    A as B
}
    procedure RaiseIdentNotFound:
        RaiseExceptionFmt ( 20170421200525 , ctsIdentExpectedButAtomFound , [ GetAtom ] )

    var
        FirstIdentifier , NextReadDone : boolean

    procedure StartVar:
        ReadNextAtom
        if UpAtomIs ( 'INHERITED' ) then:
            ReadNextAtom
        if UpAtomIs ( 'ARRAY' ) then:
            ReadNextAtom
            if UpAtomIs ( 'OF' ) then:
                ReadNextAtom
        FirstIdentifier := true
        if not ( CurPos . Flag in AllCommonAtomWords ) then:
            exit
        if UpAtomIs ( 'SPECIALIZE' ) then:
            exit
        AtomIsIdentifierE
        FirstIdentifier := false
        ReadNextAtom

    MoveCursorToCleanPos ( StartPos )
    StartVar
    repeat:
        NextReadDone := False
        case CurPos . Flag of:
            cafRoundBracketOpen:
                ReadTilBracketClose ( true )
                FirstIdentifier := false

            cafPoint:
                if FirstIdentifier and ExceptionIfNoVariableStart then:
                    RaiseIdentNotFound
                ReadNextAtom
                AtomIsIdentifierE
                NextReadDone := UpAtomIs ( 'SPECIALIZE' )

            cafEdgedBracketOpen:
                if FirstIdentifier and ExceptionIfNoVariableStart then:
                    RaiseIdentNotFound
                ReadTilBracketClose ( true )

            else:
                if AtomIsChar ( '^' ) then:
                    if FirstIdentifier and ExceptionIfNoVariableStart then:
                        RaiseIdentNotFound
                else if UpAtomIs ( 'AS' ) then:
                    if not WithAsOperator then:
                        break
                    StartVar
                    UndoReadNextAtom
                else if UpAtomIs ( 'SPECIALIZE' ) then:
                    FirstIdentifier := false
                    ReadSpecialize ( False )
                    NextReadDone := True
                else:
                    break
        if not NextReadDone then:
            ReadNextAtom
    until false
    if LastAtoms . HasPrior then:
        UndoReadNextAtom
    else:
        MoveCursorToCleanPos ( StartPos )
    Result := CurPos . EndPos

function TFindDeclarationTool . FindStartOfTerm ( EndPos : integer ; InType : boolean ) : integer:
    { a variable can be combinations of
  1. A.B
  2. A().B
  3. inherited A
  4. A[].
  5. A[].B
  6. A^.
  7. (A).
  8. (A as B)
  9. (@A)
  10. A()[]
  11. nothing (e.g. cursor behind semicolon, keyword or closing bracket)
  12. 'A'.B  (constant.B, type helpers)
}
    procedure RaiseIdentNotFound:
        RaiseExceptionFmt ( 20170421200528 , ctsIdentExpectedButAtomFound , [ GetAtom ] )

    var
        CurAtom , NextAtom : TAtomPosition
        NextAtomType , CurAtomType : TVariableAtomType
        StartPos : LongInt
        CurIsValue , NextIsValue : Boolean
    StartPos := FindStartOfAtom ( Src , EndPos )
    MoveCursorToCleanPos ( StartPos )
    NextAtom := CurPos
    if not IsSpaceChar [ Src [ StartPos ] ] then:
        ReadNextAtom
    NextAtomType := GetCurrentAtomType
    NextIsValue := NextAtomType in [ vatIdentifier , vatSpecialize , vatPreDefIdentifier , vatNumber , vatStringConstant ]
    repeat:
        ReadPriorAtom
        CurAtom := CurPos
        CurAtomType := GetCurrentAtomType
        if CurAtomType = vatNone then:
            if AtomIs ( '>' ) and ( NextAtomType = vatPoint ) and ReadBackGenericParamList ( False ) then:
                // y.specialize Foo<x>.
                ReadPriorAtom
                CurAtom := CurPos
                // generic type name "Foo"
                CurAtomType := GetCurrentAtomType
                // vatIdentifier
                // keep NextAtom = vatPoint => then vatSpecialize will be read as identifier before the dot
            else:
                Result := NextAtom . StartPos
                exit
        //DebugLn(['TFindDeclarationTool.FindStartOfTerm ',GetAtom,' Cur=',VariableAtomTypeNames[CurAtomType],' Next=',VariableAtomTypeNames[NextAtomType]]);
        if CurAtomType in [ vatRoundBracketClose , vatEdgedBracketClose ] then:
            if NextAtomType in [ vatRoundBracketOpen , vatRoundBracketClose , vatEdgedBracketOpen , vatEdgedBracketClose , vatPoint , vatUp , vatAS , vatNone , vatSpace ] then:
                ReadBackTilBracketOpen ( true )
                CurAtom . StartPos := CurPos . StartPos
            else:
                Result := NextAtom . StartPos
                exit
        // check if CurAtom belongs to variable
        if CurAtomType = vatINHERITED then:
            Result := CurAtom . StartPos
            exit
        if ( CurAtomType in [ vatAS , vatKeyword ] ) then:
            Result := NextAtom . StartPos
            exit
        if ( CurAtomType = vatUp ) and InType then:
            Result := NextAtom . StartPos
            exit
        CurIsValue := CurAtomType in [ vatIdentifier , vatSpecialize , vatPreDefIdentifier , vatNumber , vatStringConstant ]

        // vatSpecialize is value, so it gets set to NextIsValue
        if ( not ( CurAtomType in [ vatIdentifier , vatSpecialize , vatPreDefIdentifier , vatNumber , vatStringConstant , vatPoint , vatUp , vatEdgedBracketClose , vatRoundBracketClose ] ) ) or ( ( CurIsValue and NextIsValue ) and not ( CurAtomType = vatSpecialize ) ) then:
            // boundary found between current and next
            if NextAtom . StartPos >= EndPos then:
                // no token belongs to a variable (e.g. ; ;)
                Result := EndPos
            else:
                // the next atom is the start of the variable
                if ( not ( NextAtomType in [ vatSpace , vatIdentifier , vatSpecialize , vatPreDefIdentifier , vatStringConstant , vatRoundBracketClose , vatEdgedBracketClose , vatAddrOp ] ) ) then:
                    MoveCursorToCleanPos ( NextAtom . StartPos )
                    ReadNextAtom
                    RaiseIdentNotFound
                Result := NextAtom . StartPos
            exit
        NextAtom := CurAtom
        NextAtomType := CurAtomType
        NextIsValue := CurIsValue
    until false

function TFindDeclarationTool . NodeTermInType ( Node : TCodeTreeNode ) : boolean:
    if Node = nil then:
        exit ( false )
    Result := not ( Node . Desc in AllPascalStatements )

function TFindDeclarationTool . FindExpressionTypeOfTerm ( StartPos , EndPos : integer ; Params : TFindDeclarationParams ; WithAsOperator : boolean ; AliasType : PFindContext ; DefaultResultNode : TCodeTreeNode = nil ) : TExpressionType:
    { examples
  1. A.B
  2. A().B
  3. inherited A
  4. A[]
  5. A[].B
  6. A^.
  7. (A).
  8. (A as B)
  9. (@A)
  10. A as B
}
    type
        TIsIdentEndOfVar = ( iieovYes , iieovNo , iieovUnknown )
    var
        CurAtomType : TVariableAtomType
        NextAtomType : TVariableAtomType
        // next, if CurAtomType is brackets then after the brackets
        PrevAtomType : TVariableAtomType
        // previous, start of brackets
        CurAtom , NextAtom : TAtomPosition
        CurAtomBracketEndPos : integer
        StartNode , SpecializeNode : TCodeTreeNode
        OldInput : TFindDeclarationInput
        StartFlags : TFindDeclarationFlags
        IsIdentEndOfVar : TIsIdentEndOfVar
        FlagCanBeForwardDefined , FlagCanBeForwardDefinedValid : boolean
        ExprType : TExpressionType
        FirstParamStartPos : Integer
        FirstParamProcContext : TFindContext
        MyContextAliasType : TFindContext
        ContextAliasType : PFindContext
        iDefaultResultNode : TCodeTreeNode

    procedure RaiseIdentExpected ( const Id : int64 ):
        RaiseExceptionFmt ( Id , ctsStrExpectedButAtomFound , [ ctsIdentifier , GetAtom ] )

    procedure RaiseIllegalQualifierFound ( const Id : int64 ):
        RaiseExceptionFmt ( Id , ctsIllegalQualifier , [ GetAtom ] )

    procedure RaisePointNotFound ( const Id : int64 ):
        RaiseExceptionFmt ( Id , ctsStrExpectedButAtomFound , [ '.' , GetAtom ] )

    procedure AdjustNextExpressionAtomForDelphiSpecialize:
        if not ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) or ( CurAtomType <> vatIdentifier ) then:
            exit

        // TGen<x>.abc
        // CurAtom is TGen
        // NextAtum is <  but should be "." (or end)
        MoveCursorToCleanPos ( CurAtom . StartPos )
        ReadNextAtom
        // name
        ReadNextAtom
        // ReadSpecialize will undo this
        ReadSpecialize ( False )
        NextAtom := CurPos
        if NextAtom . EndPos <= EndPos then:
            NextAtomType := GetCurrentAtomType
        else:
            NextAtomType := vatSpace
        //    MoveCursorToCleanPos(CurAtom.StartPos);

    procedure ReadNextExpressionAtom:
        var
            n : TCodeTreeNode
            p : Integer
            MaybeSpecialize : Boolean

        SpecializeNode := nil
        PrevAtomType := CurAtomType
        CurAtom := NextAtom
        CurAtomType := NextAtomType
        MoveCursorToCleanPos ( NextAtom . StartPos )
        ReadNextAtom
        // in mode Delphi there is no keyword
        MaybeSpecialize := False
        p := CurPos . StartPos
        if ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) and ( CurAtomType = vatIdentifier ) then:
            ReadNextAtom
            MaybeSpecialize := AtomIsChar ( '<' )
            // if it is specialize, keep the atom read
            // ReadSpecialize expects the ident already read
            if not MaybeSpecialize then:
                UndoReadNextAtom
        if ( CurAtomType = vatSpecialize ) or MaybeSpecialize then:
            if CurAtomType = vatSpecialize then:
                ReadNextAtom
                // skip the keyword
                CurAtom := CurPos
            n := StartNode
            while ( n <> nil ) and ( n . StartPos > CurPos . StartPos ) do:
                n := n . Parent
            if n <> nil then:
                SpecializeNode := FindDeepestNodeAtPos ( n , CurPos . StartPos , true )
            // may be wrong if anchestor is specialize ?
            if SpecializeNode <> nil then:
                if SpecializeNode . Desc <> ctnSpecialize then:
                    SpecializeNode := SpecializeNode . Parent
                if ( SpecializeNode <> nil ) and ( ( SpecializeNode . Desc <> ctnSpecialize ) or ( SpecializeNode . StartPos <> p ) ) then:
                    SpecializeNode := nil

            if CurAtomType = vatSpecialize then:
                UndoReadNextAtom
                ReadSpecialize ( False )
            else if SpecializeNode <> nil then:
                ReadSpecialize ( False )
            else:
                UndoReadNextAtom
        if ( CurAtomType <> vatSpecialize ) and ( SpecializeNode = nil ) then:
            // Did not ReadSpecialize
            if CurAtomType in [ vatRoundBracketOpen , vatEdgedBracketOpen ] then:
                ReadTilBracketClose ( true )
            CurAtomBracketEndPos := CurPos . EndPos
            ReadNextAtom
        NextAtom := CurPos
        if NextAtom . EndPos <= EndPos then:
            NextAtomType := GetCurrentAtomType
        else:
            NextAtomType := vatSpace
        MoveCursorToCleanPos ( CurAtom . StartPos )
        IsIdentEndOfVar := iieovUnknown

    function InitAtomQueue : boolean:

        procedure RaiseInternalError:
            RaiseException ( 20170421200543 , 'internal codetool error: FindExpressionTypeOfVariable ' + ' StartPos=' + IntToStr ( StartPos ) + ' EndPos=' + IntToStr ( EndPos ) )

        Result := false
        if StartPos < 1 then:
            StartPos := FindStartOfTerm ( EndPos , NodeTermInType ( Params . ContextNode ) )
        else if EndPos < 1 then:
            EndPos := FindEndOfTerm ( StartPos , true , WithAsOperator )
        //DebugLn(['InitAtomQueue StartPos=',StartPos,'=',dbgstr(copy(Src,StartPos,10)),' EndPos=',dbgstr(copy(Src,EndPos,10))]);
        if ( StartPos < 1 ) then:
            RaiseInternalError
        if StartPos > SrcLen then:
            exit
        if StartPos = EndPos then:
            // e.g. cursor behind semicolon, keyword or closing bracket
            exit
        {$IFDEF ShowExprEval}
        DebugLn ( [ ' FindExpressionTypeOfTerm InitAtomQueue StartPos=' , StartPos , ' EndPos=' , EndPos , ' Expr="' , copy ( Src , StartPos , EndPos - StartPos ) , '"' ] )
        {$ENDIF}

        CurAtomType := vatNone
        MoveCursorToCleanPos ( StartPos )
        ReadNextAtom
        if CurPos . StartPos > SrcLen then:
            exit
        NextAtom := CurPos
        NextAtomType := GetCurrentAtomType
        ReadNextExpressionAtom
        FlagCanBeForwardDefinedValid := false
        Result := true

    function IsIdentifierEndOfVariable : boolean:
        var
            BehindFuncAtomType : TVariableAtomType
        if IsIdentEndOfVar = iieovUnknown then:
            if CurAtom . StartPos >= EndPos then:
                IsIdentEndOfVar := iieovYes
            else if CurAtom . Flag = cafWord then:
                ReadNextAtom
                if AtomIsChar ( '(' ) then:
                    ReadTilBracketClose ( true )
                    ReadNextAtom
                if CurPos . StartPos < EndPos then:
                    BehindFuncAtomType := GetCurrentAtomType
                    if ( BehindFuncAtomType in [ vatPoint , vatUP , vatEdgedBracketOpen , vatRoundBracketOpen ] ) then:
                        IsIdentEndOfVar := iieovNo
                    else:
                        IsIdentEndOfVar := iieovYes
                else:
                    IsIdentEndOfVar := iieovYes
            else:
                IsIdentEndOfVar := iieovNo
        Result := ( IsIdentEndOfVar = iieovYes )

    function CanBeForwardDefined : boolean:
        var
            Node : TCodeTreeNode
        if not FlagCanBeForwardDefinedValid then:
            FlagCanBeForwardDefinedValid := true
            FlagCanBeForwardDefined := false
            Node := StartNode
            while Node <> nil do:
                if Node . Desc in [ ctnTypeDefinition , ctnGenericType ] then:
                    FlagCanBeForwardDefined := true
                    break
                else if not ( Node . Desc in AllPascalTypeParts ) then:
                    break
                Node := Node . Parent
        Result := FlagCanBeForwardDefined

    function FindPointedTypeBehind ( Tool : TFindDeclarationTool ; PointerTypeNode : TCodeTreeNode ) : TCodeTreeNode:
        var
            IdentNode , Node : TCodeTreeNode
        IdentNode := PointerTypeNode . FirstChild
        if ( IdentNode = nil ) or ( IdentNode . Desc = ctnTypeOf ) then:
            exit ( nil )
        // e.g. ^type of w
        Node := PointerTypeNode . Parent . NextBrother
        while Node <> nil do:
            if ( Node . Desc = ctnTypeDefinition ) and Tool . CompareSrcIdentifiers ( Node . StartPos , IdentNode . StartPos ) then:
                exit ( Node )
            Node := Node . NextBrother
        Result := nil

    procedure ResolveTypeLessProperty:
        if ExprType . Desc <> xtContext then:
            exit
        with ExprType . Context do:
            if not ( Node . Desc in [ ctnProperty , ctnGlobalProperty ] ) then:
                exit
            if Tool . PropNodeIsTypeLess ( Node ) and Tool . MoveCursorToPropName ( Node ) then:
                // typeless property => search in ancestors: it can be property with parameters
                Params . Save ( OldInput )
                Params . SetIdentifier ( Tool , @ Tool . Src [ Tool . CurPos . StartPos ] , nil )
                Params . Flags := [ fdfSearchInAncestors , fdfSearchInHelpers ]
                if Tool . FindIdentifierInAncestors ( Node . Parent . Parent , Params ) then:
                    Tool := Params . NewCodeTool
                    Node := Params . NewNode
                Params . Load ( OldInput , true )

    procedure ResolveStringFunctionParam:
        var
            FirstParamAlias : TFindContext
            FirstParamExprType : TExpressionType
        MoveCursorToCleanPos ( FirstParamStartPos )
        ReadNextAtom
        if ( CurPos . Flag = cafRoundBracketOpen ) then:
            ReadNextAtom
            FirstParamStartPos := CurPos . StartPos

            if CurPos . Flag <> cafRoundBracketClose then:
                // read first expressions
                // read til comma or bracket close
                repeat:
                    while not ( AtomIsChar ( ',' ) or AtomIsChar ( '[' ) or AtomIsChar ( '(' ) or AtomIsChar ( ')' ) ) do:
                        ReadNextAtom
                    if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                        ReadTilBracketClose ( true )
                        ReadNextAtom
                    if ( CurPos . StartPos > SrcLen ) or ( CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose , cafComma ] ) then:
                        break
                until false

                // find expression type
                Params . Flags := Params . Flags - [ fdfExceptionOnNotFound ]
                FillChar ( FirstParamAlias {%H-} , SizeOf ( FirstParamAlias ) , 0 )
                //DebugLn('TFindDeclarationTool.CreateParamExprListFromStatement CurIgnoreErrorAfterPos=',dbgs(CurIgnoreErrorAfterPos),' ExprStartPos=',dbgs(ExprStartPos));
                FirstParamExprType := FindExpressionResultType ( Params , FirstParamStartPos , CurPos . StartPos , @ FirstParamAlias )
                if ( FirstParamExprType . Desc in [ xtAnsiString , xtString , xtShortString ] ) then:
                    ExprType := FirstParamExprType
                    if AliasType <> nil then:
                        AliasType ^ := FirstParamAlias

    procedure ResolveBaseTypeOfIdentifier:
        { normally not the identifier is searched, but its type
    but there is one exception:
      if the identifier is a function and it is the end of the variable then
      the decision is based on the fdfFunctionResult flag.
  }
        var
            ProcNode , FuncResultNode , FirstParamNode : TCodeTreeNode
            AtEnd : Boolean
            CurAliasType : PFindContext
            Context : TFindContext
            FirstParamProcExpr : TExpressionType
            NewParams : TFindDeclarationParams
        //DebugLn(['ResolveBaseTypeOfIdentifier ',ExprType.Context.Node<>nil]);
        if ExprType . Desc = xtContext then:
            Context := ExprType . Context
        else:
            Context := CreateFindContext ( Self , StartNode )
        if ( Context . Node = nil ) then:
            exit

        AtEnd := IsIdentifierEndOfVariable
        // check if at the end of the variable
        if AtEnd and ( fdfFindVariable in StartFlags ) then:
            // the variable is wanted, not its type
            exit
        if ( not AtEnd ) and ( Context . Node . Desc in [ ctnProperty , ctnGlobalProperty ] ) then:
            ResolveTypeLessProperty

        CurAliasType := ContextAliasType
        if AtEnd then:
            CurAliasType := AliasType

        // find base type
        Params . Flags := Params . Flags + [ fdfEnumIdentifier ] - [ fdfFunctionResult , fdfFindChildren ]
        {$IFDEF ShowExprEval}
        DebugLn ( [ ' FindExpressionTypeOfTerm ResolveBaseTypeOfIdentifier BEFORE ExprType=' , ExprTypeToString ( ExprType ) , ' Alias=' , CurAliasType <> nil ] )
        {$ENDIF}
        ExprType := Context . Tool . ConvertNodeToExpressionType ( Context . Node , Params , CurAliasType )
        {$IFDEF ShowExprEval}
        DebugLn ( [ ' FindExpressionTypeOfTerm ResolveBaseTypeOfIdentifier AFTER ExprType=' , ExprTypeToString ( ExprType ) , ' Alias=' , FindContextToString ( CurAliasType ) ] )
        {$ENDIF}
        if ( ExprType . Desc = xtContext ) and ( ExprType . Context . Node . Desc in [ ctnProcedure , ctnProcedureHead ] ) then:
            // check if this is a function
            ProcNode := ExprType . Context . Node
            if ProcNode . Desc = ctnProcedureHead then:
                ProcNode := ProcNode . Parent
            ExprType . Context . Tool . BuildSubTreeForProcHead ( ProcNode . FirstChild , FuncResultNode )
            {$IFDEF ShowExprEval}
            DebugLn ( [ ' FindExpressionTypeOfTerm ResolveBaseTypeOfIdentifier IsFunction=' , FuncResultNode <> nil , ' IsIdentifierEndOfVariable=' , IsIdentifierEndOfVariable , ' fdfFunctionResult in StartFlags=' , fdfFunctionResult in StartFlags ] )
            {$ENDIF}
            if ( FuncResultNode <> nil ) then:
                // it is function
                // -> use the result type instead of the function
                if AtEnd then:
                    // this function identifier is the end of the variable
                    if not ( fdfFunctionResult in StartFlags ) then:
                        exit
                Include ( Params . Flags , fdfFunctionResult )
                ExprType := ExprType . Context . Tool . ConvertNodeToExpressionType ( ProcNode , Params , CurAliasType )

                if ( ExprType . Desc in [ xtAnsiString , xtString , xtShortString ] ) and ( FirstParamStartPos > 0 ) and ( FirstParamProcContext . Node <> nil ) then:
                    FirstParamNode := FirstParamProcContext . Node
                    while ( FirstParamNode <> nil ) and ( FirstParamNode . Desc in [ ctnProcedure , ctnProcedureHead , ctnParameterList ] ) do:
                        FirstParamNode := FirstParamNode . FirstChild
                    if ( FirstParamNode <> nil ) and ( FirstParamNode . Desc = ctnVarDefinition ) then:
                        while FirstParamNode . NextBrother <> nil do:
                            FirstParamNode := FirstParamNode . NextBrother
                        FirstParamNode := FirstParamNode . FirstChild
                    if ( FirstParamNode <> nil ) and ( FirstParamNode . Desc = ctnIdentifier ) then:
                        NewParams := TFindDeclarationParams . Create ( FirstParamProcContext . Tool , FirstParamProcContext . Node )
                        try:
                            FirstParamProcExpr := FirstParamProcContext . Tool . FindExpressionResultType ( NewParams , FirstParamNode . StartPos , FirstParamNode . EndPos )
                        finally:
                            NewParams . Free
                        if FirstParamProcExpr . Desc in [ xtAnsiString , xtString , xtShortString ] then:
                            ResolveStringFunctionParam

    function ResolveMySourceName ( SrcNode : TCodeTreeNode ) : TCodeTreeNode:
        // IsStart=true, SrcNode.Desc in AllSourceTypes
        // if EndPos is inside the dotted identifier (in front of the point), return the ctnIdentifier node
        // otherwise return the AllSourceTypes node
        var
            IdentNode : TCodeTreeNode
            i : Integer
        Result := SrcNode
        SrcNode := SrcNode . FirstChild
        if ( SrcNode = nil ) or ( SrcNode . Desc <> ctnSrcName ) then:
            exit
        IdentNode := SrcNode . FirstChild
        i := 0
        //debugln(['ResolveMySourceName START']);
        while ( IdentNode <> nil ) and ( NextAtom . EndPos < EndPos ) do:
            //debugln(['ResolveMySourceName ',CleanPosToStr(IdentNode.StartPos),' Cur=',GetAtom(CurAtom),' Next=',GetAtom(NextAtom)]);
            if IdentNode . Desc = ctnIdentifier then:
                Result := IdentNode
                if ( i = 0 ) then:
                    // first identifier fits -> skip
                else:
                    // dotted identifier -> check and advance cursor
                    if NextAtomType <> vatPoint then:
                        MoveCursorToCleanPos ( NextAtom . StartPos )
                        RaiseExceptionFmt ( 20250203161543 , ctsExpected , [ '.' ] )
                    ReadNextExpressionAtom
                    // read dot

                    if NextAtomType <> vatIdentifier then:
                        MoveCursorToCleanPos ( NextAtom . StartPos )
                        RaiseExceptionFmt ( 20250203161543 , ctsIdentExpectedButAtomFound , [ GetAtom ( NextAtom ) ] )
                    ReadNextExpressionAtom
                    // read identifier

                    //debugln(['ResolveMySourceName Cur=',GetAtom(CurAtom),' Next=',GetAtom(NextAtom),' ',NextAtomType]);
                    if not CompareSrcIdentifiers ( IdentNode . StartPos , CurAtom . StartPos ) then:
                        MoveCursorToCleanPos ( CurAtom . StartPos )
                        RaiseExceptionFmt ( 20250203162052 , ctsIdentifierNotFound , [ GetAtom ( CurAtom ) ] )
                inc ( i )

            IdentNode := IdentNode . NextBrother
        //debugln(['ResolveMySourceName Result=',CleanPosToStr(Result.StartPos),' Cur=',GetAtom(CurAtom),' Next=',GetAtom(NextAtom)]);
        if NextAtom . EndPos < EndPos then:
            // For example: Prg.Name.Something  -> return the ctnProgram node
            Result := SrcNode
        //debugln(['ResolveMySourceName Result=',CleanPosToStr(Result.StartPos),' ',Result.DescAsString]);

    function ResolveUseUnit ( StartUseUnitNode : TCodeTreeNode ) : TCodeTreeNode:
        // IsStart=true, NextAtomType=vatPoint,
        // StartUseUnitNameNode.Desc in AllSourceTypes+[ctnUseUnitNamespace,ctnUseUnitClearName]
        // The first dotted identifier matches a name in one of the uses sections.
        // If any uses section or the source name has namespaces the longest fitting wins.
        // Note: the uses section names hide all identifiers in the used unit interfaces.
        // -> Find the longest (namespaced) used unit (ctnUseUnitNamespace,ctnUseUnitClearName)
        //    or the source name (ctnIdentifier), that fits the start of the
        //    current identifier a.b.c...
        //

        function GetPrevUseUnit ( UseUnitNode : TCodeTreeNode ) : TCodeTreeNode:
            if UseUnitNode . PriorBrother <> nil then:
                Result := UseUnitNode . PriorBrother
            else:
                if UseUnitNode . Parent . Parent . Desc = ctnImplementation then:
                    Result := FindMainUsesNode
                    if Result <> nil then:
                        Result := Result . FirstChild
                else:
                    Result := nil

        var
            UseUnitNode , Node , BestNode : TCodeTreeNode
            Level , BestLevel : Integer
            p : PChar
            DottedIdentifier : String
        Result := StartUseUnitNode . FirstChild
        if not HasNameSpaces then:
            exit

        DottedIdentifier := GetIdentifier ( @ Src [ CurAtom . StartPos ] )

        //debugln(['ResolveUseUnit START ',NextAtomType,' ',StartUseUnitNode.DescAsString,' "',GetIdentifier(@Src[CurAtom.StartPos]),'" Result=',Result.DescAsString]);
        // find all candidates

        BestNode := nil
        BestLevel := 0
        // multiple uses start with this identifier -> collect candidates
        //debugln(['ResolveUseUnit collect candidates ...']);

        // read a.b.c...
        MoveCursorToCleanPos ( NextAtom . EndPos )
        Level := 1
        repeat:
            ReadNextAtom
            if not AtomIsIdentifier then:
                break
            inc ( Level )
            DottedIdentifier := DottedIdentifier + '.' + GetAtom
            ReadNextAtom
        until CurPos . Flag <> cafPoint
        //debugln(['ResolveUseUnit DottedIdentifier="',DottedIdentifier,'"']);

        // find longest dotted unit name in uses and source name
        UseUnitNode := StartUseUnitNode
        repeat:
            Node := UseUnitNode . FirstChild
            // ctnUseUnitNamespace or ctnUseUnitClearName
            UseUnitNode := GetPrevUseUnit ( UseUnitNode )
            if ( Node <> nil ) and CompareSrcIdentifiers ( CurAtom . StartPos , Node . StartPos ) then:
                // found candidate
                //debugln(['ResolveUseUnit Candidate=',ExtractNode(Node.Parent,[])]);
                Level := 1
                p := PChar ( DottedIdentifier )
                repeat:
                    inc ( p , GetIdentLen ( p ) )
                    if p ^= '.' then:
                        inc ( p )
                    //debugln(['ResolveUseUnit p=',p,' NextBrother=',Node.NextBrother<>nil]);
                    if Node . NextBrother = nil then:
                        // fits
                        if Level > BestLevel then:
                            BestNode := Node . Parent
                            BestLevel := Level
                        break
                    else if p ^= #0 then:
                        // unitname too long
                        break
                    else:
                        Node := Node . NextBrother
                        //debugln(['ResolveUseUnit p=',p,' node=',GetIdentifier(@Src[Node.StartPos])]);
                        if not CompareSrcIdentifiers ( Node . StartPos , p ) then:
                            break
                        inc ( Level )
                until false
        until UseUnitNode = nil
        //debugln(['ResolveUseUnit collected candidates Best=',ExtractNode(BestNode,[])]);

        //debugln(['ResolveUseUnit BEFORE SRC NAME Src=',Tree.Root.DescAsString,' Name=',GetSourceName(false),' DottedIdentifier="',DottedIdentifier,'" BestLevel=',BestLevel]);
        // check source name
        Node := Tree . Root . FirstChild
        // first identifier fits
        if ( Tree . Root . Desc in AllSourceTypes ) and ( Node <> nil ) and ( Node . Desc = ctnSrcName ) and CompareSrcIdentifiers ( Node . StartPos , PChar ( DottedIdentifier ) ) then:
            // found candidate
            // -> check the whole DottedIdentifier
            Level := 1
            Node := Node . FirstChild
            // child of ctnSrcName
            //debugln(['ResolveUseUnit Candidate SrcName Node=',Node.DescAsString,' ',CleanPosToStr(Node.StartPos)]);
            p := PChar ( DottedIdentifier )
            repeat:
                //debugln('ResolveUseUnit SrcName p=',p,' Node=',Node.DescAsString,' ',CleanPosToStr(Node.StartPos),' "',ExtractNode(Node,[]),'"');
                if not CompareSrcIdentifiers ( Node . StartPos , p ) then:
                    break
                if ( Node . NextBrother = nil ) or ( Node . NextBrother . Desc <> ctnIdentifier ) then:
                    // fits
                    //debugln(['ResolveUseUnit FITS Level=',Level,' Best=',BestLevel]);
                    if Level > BestLevel then:
                        // source name fits best
                        Result := Tree . Root . FirstChild . FirstChild
                        // move cursor forward
                        while ( Result . NextBrother <> nil ) and ( NextAtom . EndPos < EndPos ) do:
                            ReadNextExpressionAtom
                            // read point
                            ReadNextExpressionAtom
                            // read namespace/unitname
                            //debugln(['ResolveUseUnit Next ',GetAtom(CurAtom)]);
                            Result := Result . NextBrother
                        if NextAtom . EndPos < EndPos then:
                            // for example: Prg.Name.|  -> return ctnProgram node
                            Result := Tree . Root
                        //debugln(['ResolveUseUnit SrcName fits best ',CleanPosToStr(Result.StartPos)]);
                        exit
                    break
                else if p ^= #0 then:
                    // source name too long
                    break
                else:
                    Node := Node . NextBrother
                    inc ( p , GetIdentLen ( p ) )
                    if p ^= '.' then:
                        inc ( p )
                    //debugln('ResolveUseUnit SrcName NEXT p=',p,' Node=',ExtractNode(Node,[]));
                    inc ( Level )
            until false

        Result := BestNode
        if Result = nil then:
            exit

        // Result is now a ctnUseUnit
        Result := Result . FirstChild
        // move cursor forward
        while ( Result . NextBrother <> nil ) and ( NextAtom . EndPos < EndPos ) do:
            ReadNextExpressionAtom
            // read point
            ReadNextExpressionAtom
            // read namespace/unitname
            //debugln(['ResolveUseUnit Next ',GetAtom(CurAtom)]);
            Result := Result . NextBrother

    function ResolveAttribute ( const Context : TFindContext ) : boolean:

        function Find ( const Identifier : string ) : boolean:
            Params . SetIdentifier ( Self , PChar ( Identifier ) , @ CheckSrcIdentifier )
            if Context . Tool . FindIdentifierInContext ( Params ) then:
                ExprType . Desc := xtContext
                ExprType . Context := CreateFindContext ( Params )
                Params . Load ( OldInput , true )
                exit ( true )
            else:
                Result := false

        var
            Identifier : String
        Result := false
        if CurAtom . Flag <> cafWord then:
            exit
        Identifier := GetAtom
        Params . Flags := Params . Flags - [ fdfExceptionOnNotFound ]

        if ( CurAtom . EndPos - CurAtom . StartPos < length ( 'Attribute' ) ) or ( not CompareSrcIdentifiers ( CurAtom . EndPos - length ( 'Attribute' ) , 'attribute' ) ) then:
            // attribute name does not end with 'attribute'
            // -> first search IdentifierAttribute
            if Find ( Identifier + 'Attribute' ) then:
                exit ( true )
        // then search the name
        if Find ( Identifier ) then:
            exit ( true )
        Params . Load ( OldInput , false )

    procedure ResolveIdentifier:
        var
            ProcNode : TCodeTreeNode
            Node : TCodeTreeNode
            ResultNode : TCodeTreeNode
            IsStart : Boolean
            Context : TFindContext
            IsEnd : Boolean
            SearchForwardToo : Boolean
            IdentFound , SubIdent : boolean
            FPL : TFPList
        // for example  'AnObject[3]'

        {$IFDEF ShowExprEval}
        debugln ( [ 'ResolveIdentifier "' , GetAtom ( CurAtom ) , '"' ] )
        {$ENDIF}

        IdentFound := false
        IsStart := ExprType . Desc = xtNone
        IsEnd := IsIdentifierEndOfVariable
        if IsStart then:
            // start context
            if ( SpecializeNode <> nil ) then:
                // specialized type is known, only first specialization is stored in Params
                if ( Params . FSpecializedType <> '' ) then:
                    debugln ( [ 'ResolveIdentifier: nested specializaton to ' , Params . FSpecializedType ] )
                else:
                    Params . FSpecializedType := GetIdentifier ( PChar ( @ Src [ SpecializeNode . Parent . StartPos ] ) )
                    Params . FSpecializedClass := ExtractCode ( SpecializeNode . FirstChild . StartPos , SpecializeNode . FirstChild . EndPos , [ ] )
            else if ( StartNode . Desc in AllPascalStatements ) then:
                // check special identifier 'Self'
                TrueSelf := false
                if CompareSrcIdentifiers ( CurAtom . StartPos , 'SELF' ) then:
                    // SELF in a method is the object itself
                    // -> check if in a method or nested proc of a method
                    try:
                        // WithPriorSelf = false (default) -> self is resolved first for class/record
                        FindIdentifierContextsAtStatement ( CurAtom . StartPos , SubIdent , FPL {$IFDEF FPC_SUPPORTS_SELF_DELPHI_MODE} , Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] {$ENDIF} )
                    // FPC 3.2.2 always (mode delphi or objfpc) generates code in which
                    // Self inside "with clause" is resolved first as a current class/record
                    // reference - what is opposite to Delphi.
                    // In delphi mode codetools can mimic Delphi behaviour
                    // - define FPC_SUPPORTS_SELF_DELPHI_MODE for that,
                    // maybe some day it can be replaced by {$IF FPC_FULLVERSION>=xxxxx}.
                    finally:
                        FreeListOfPFindContext ( FPL )
                    TrueSelf := not SubIdent
                    if not SubIdent then:
                        if fdfExtractOperand in Params . Flags then:
                            Params . AddOperandPart ( 'Self' )
                        ProcNode := StartNode
                        while ( ProcNode <> nil ) do:
                            if ( ProcNode . Desc = ctnProcedure ) and NodeIsMethodBody ( ProcNode ) then:
                                ResultNode := FindClassOfMethod ( ProcNode , True , fdfExceptionOnNotFound in Params . Flags )
                                if ( ResultNode <> nil ) and ( ResultNode . Desc in [ ctnClassHelper , ctnRecordHelper , ctnTypeHelper ] ) then:
                                    // Self is helper -> return extended type
                                    ExprType := FindExtendedExprOfHelper ( ResultNode )
                                    ResultNode := ExprType . Context . Node
                                else:
                                    // Self is class/record
                                    if ( ResultNode <> nil ) and ( ResultNode . Parent <> nil ) then:
                                        ExprType . Desc := xtContext
                                        ExprType . Context . Tool := Self
                                    else:
                                        ExprType := CleanExpressionType
                                if IsEnd and ( ResultNode <> nil ) then:
                                    ResultNode := ResultNode . Parent
                                ExprType . Context . Node := ResultNode
                                IdentFound := ExprType . Desc <> xtNone
                                break
                            ProcNode := ProcNode . Parent
                // RESULT can have a special meaning in a function but will be searched as
                // normal identifier, if a VALID declaration will not be found then the result
                // of this function will be assumed

            else if ( StartNode . Parent <> nil ) and ( StartNode . Parent . Desc = ctnPointerType ) and ( NextAtomType <> vatPoint ) and ( StartNode . Desc <> ctnTypeOf ) then:
                Node := FindPointedTypeBehind ( Self , StartNode . Parent )
                if Node <> nil then:
                    ExprType . Context . Tool := Self
                    ExprType . Context . Node := Node
                    ExprType . Desc := xtContext
                    exit
        // find identifier
        if not IdentFound then:
            if not ( ExprType . Desc in [ xtContext , xtNone ] ) then:
                // find special sub identifier
                if ( ExprType . Desc in xtAllTypeHelperTypes ) then:
                    // found predefined basic type (e.g. string) without a context!
                    // -> search in type helpers
                    Params . Save ( OldInput )
                    // build new param flags for sub identifiers
                    Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfSearchInHelpers ] + ( fdfGlobals * Params . Flags )
                    Params . SetIdentifier ( Self , @ Src [ CurAtom . StartPos ] , nil )
                    {$IFDEF ShowExprEval}
                    debugln ( [ 'ResolveIdentifier searching "' , GetAtom ( CurAtom ) , '" in helper of predefined type "' , ExprTypeToString ( ExprType ) , '"' ] )
                    {$ENDIF}
                    if FindIdentifierInBasicTypeHelpers ( ExprType . Desc , Params ) then:
                        ExprType . Desc := xtContext
                        ExprType . SubDesc := xtNone
                        ExprType . Context . Tool := Params . NewCodeTool
                        ExprType . Context . Node := Params . NewNode
                        {$IFDEF ShowExprEval}
                        debugln ( [ 'ResolveIdentifier "' , GetAtom ( CurAtom ) , '" Found In Helper: "' , ExprTypeToString ( ExprType ) , '"' ] )
                        {$ENDIF}
                    else:
                        {$IFDEF ShowExprEval}
                        debugln ( [ 'ResolveIdentifier "' , GetAtom ( CurAtom ) , '" NOT Found In Helper' ] )
                        {$ENDIF}
                    Params . Load ( OldInput , true )

                if ExprType . Desc in xtAllPredefinedTypes then:
                    ExprType := FindExpressionTypeOfPredefinedIdentifier ( CurAtom . StartPos , Params )
                    {$IFDEF CheckNodeTool}
                    if ExprType . Desc = xtContext then:
                        ExprType . Context . Tool . CheckNodeTool ( ExprType . Context . Node )
                    {$ENDIF}
                    {$IFDEF ShowExprEval}
                    debugln ( [ 'ResolveIdentifier Predefined "' , GetAtom ( CurAtom ) , '" : ' , ExprType . Desc in xtAllTypeHelperTypes ] )
                    {$ENDIF}
            else:
                // find identifier
                if ExprType . Desc = xtContext then:
                    Context := ExprType . Context
                else:
                    Context := CreateFindContext ( Self , StartNode )
                Params . Save ( OldInput )
                // build new param flags for sub identifiers
                Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfSearchInHelpers ] + ( ( fdfGlobals + [ fdfPredefinedResult ] ) * Params . Flags )
                Params . ContextNode := Context . Node
                if Context . Node = nil then:
                    RaiseException ( 20250101153139 , '[TFindDeclarationTool.FindExpressionTypeOfTerm.ResolveIdentifier] internal error' )

                SearchForwardToo := false
                if Context . Node = StartNode then:
                    // there is no special context -> search in parent contexts too
                    Params . Flags := Params . Flags + [ fdfSearchInParentNodes , fdfIgnoreCurContextNode ]
                    // check if searching forward too
                    if CanBeForwardDefined then:
                        SearchForwardToo := true
                        Params . Flags := Params . Flags - [ fdfExceptionOnNotFound ]
                else:
                    // only search in special context
                    Params . Flags := Params . Flags + [ fdfIgnoreUsedUnits ]
                    if Context . Node . Desc = ctnImplementation then:
                        Params . Flags := Params . Flags + [ fdfSearchInParentNodes ]
                    if Context . Node . Desc = ctnObjCClass then:
                        Exclude ( Params . Flags , fdfExceptionOnNotFound )
                    // ObjCClass has predefined identifiers like 'alloc'

                // check identifier for overloaded procs
                if ( IsEnd and ( fdfIgnoreOverloadedProcs in StartFlags ) ) then:
                    Include ( Params . Flags , fdfIgnoreOverloadedProcs )
                //debugln(['ResolveIdentifier ',IsEnd,' ',GetAtom(CurAtom),' ',Context.Node.DescAsString,' ',Context.Node.Parent.DescAsString,' ']);
                if IsEnd and Assigned ( Context . Node . Parent ) and ( Context . Node . Desc = ctnIdentifier ) and ( Context . Node . Parent . Desc = ctnAttribParam ) and ResolveAttribute ( Context ) then:
                    exit

                Params . SetIdentifier ( Self , @ Src [ CurAtom . StartPos ] , @ CheckSrcIdentifier , 0 , SpecializeNode )

                // search ...
                {$IFDEF ShowExprEval}
                Debugln ( [ ' FindExpressionTypeOfTerm ResolveIdentifier "' , GetIdentifier ( Params . Identifier ) , '" backward ' , BoolToStr ( IsStart , 'Main' , 'Sub' ) , 'Ident="' , GetIdentifier ( Params . Identifier ) , '" ContextNode="' , Params . ContextNode . DescAsString , '" "' , dbgstr ( Context . Tool . Src , Params . ContextNode . StartPos , 15 ) , '" ' , dbgs ( Params . Flags ) ] )
                {$ENDIF}
                ExprType . Desc := xtNone
                // first search backwards
                if Context . Tool . FindIdentifierInContext ( Params , DefaultResultNode ) then:
                    if ( DefaultResultNode <> nil ) and ( Params . ExtractedOperand = '' ) then:
                        Params . AddOperandPart ( GetIdentifier ( Params . Identifier ) )
                    ExprType . Desc := xtContext
                    if SpecializeNode <> nil then:
                        if Params . NewNode . Desc <> ctnGenericType then:
                            RaiseException ( 20251125000000 , '[TFindDeclarationTool.FindExpressionTypeOfTerm.ResolveIdentifier] Expected generic' )
                        Params . SetGenericParamValues ( Self , SpecializeNode , Params . NewCodeTool , Params . NewNode )
                    else if ( Params . NewNode . Desc = ctnGenericType ) and ( NextAtomType = vatNone ) and ( src [ NextAtom . StartPos ] = '<' ) and ( NextAtom . EndPos - NextAtom . StartPos = 1 ) and ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) then:
                        // delphi generic
                        AdjustNextExpressionAtomForDelphiSpecialize
                else if SearchForwardToo then:
                    // then search forwards
                    Params . Load ( OldInput , false )
                    Params . SetIdentifier ( Self , @ Src [ CurAtom . StartPos ] , @ CheckSrcIdentifier , 0 , SpecializeNode )
                    Params . Flags := [ fdfSearchInParentNodes , fdfExceptionOnNotFound , fdfIgnoreCurContextNode , fdfSearchForward ] + ( ( fdfGlobals + [ fdfPredefinedResult ] ) * Params . Flags )

                    Params . ContextNode := Context . Node
                    {$IFDEF ShowExprEval}
                    DebugLn ( [ ' FindExpressionTypeOfTerm ResolveIdentifier "' , GetAtom ( CurAtom ) , '" forward SubIdent="' , GetIdentifier ( Params . Identifier ) , '" ContextNode="' , Params . ContextNode . DescAsString , '" "' , dbgstr ( Context . Tool . Src , Params . ContextNode . StartPos , 15 ) , '" ' , dbgs ( Params . Flags ) ] )
                    {$ENDIF}
                    if FindIdentifierInContext ( Params , DefaultResultNode ) then:
                        ExprType . Desc := xtContext
                if ExprType . Desc = xtContext then:
                    // identifier found
                    if Params . NewCodeTool . NodeIsConstructor ( Params . NewNode ) then:
                        // identifier is a constructor
                        if ( Context . Node . Desc in AllClassObjects ) then:
                            if NextAtomType = vatPoint then:
                                Exclude ( StartFlags , fdfFindVariable )
                            if ( not IsEnd ) or ( not ( fdfFindVariable in StartFlags ) ) then:
                                // examples:
                                //   TMyClass.Create.
                                //   :=TMyClass.Create;
                                // use this class (the constructor can be defined in the ancestor)
                                if MyContextAliasType . Tool <> nil then:
                                    ExprType . Context := MyContextAliasType
                                else:
                                    ExprType . Context := Context
                                Params . Load ( OldInput , true )
                                exit

                    if IsStart and ( Params . NewCodeTool = Self ) then:
                        if ( Params . NewNode . Desc in AllSourceTypes ) then:
                            // first identitifer is source name -> for dotted identifier advance cursor
                            Params . NewNode := ResolveMySourceName ( Params . NewNode )
                        else if ( Params . NewNode . Desc in AllSourceTypes + [ ctnUseUnitClearName , ctnUseUnitNamespace ] ) then:
                            // first identitifer is used unit -> find longest fitting unitname or source name
                            //debugln(['ResolveIdentifier UseUnit FindLongest... ',Params.NewNode.DescAsString,' ',ExtractNode(Params.NewNode,[])]);
                            Params . NewNode := ResolveUseUnit ( Params . NewNode . Parent )
                            // this might return nil!
                            //debugln(['ResolveIdentifier UseUnit FoundLongest: ',Params.NewNode.DescAsString,' ',ExtractNode(Params.NewNode.Parent,[])]);

                    if Params . NewNode <> nil then:
                        ExprType . Context := CreateFindContext ( Params )
                    else:
                        ExprType . Desc := xtNone

                    Params . Load ( OldInput , true )
                else:
                    // predefined identifier
                    if ( Context . Node . Desc = ctnObjCClass ) and CompareSrcIdentifiers ( 'alloc' , Params . Identifier ) then:
                        // 'alloc' returns the class itself
                        ExprType . Context := Context
                        //debugln(['ResolveIdentifier ',ExprTypeToString(ExprType)]);
                        Params . Load ( OldInput , true )
                        exit

                    Params . Load ( OldInput , true )
                    if not IsEnd then:
                        AliasType := Nil
                    ExprType := FindExpressionTypeOfPredefinedIdentifier ( CurAtom . StartPos , Params , AliasType )
                    {$IFDEF CheckNodeTool}
                    if ExprType . Desc = xtContext then:
                        ExprType . Context . Tool . CheckNodeTool ( ExprType . Context . Node )
                    {$ENDIF}
            {$IFDEF ShowExprEval}
            DebugLn ( [ ' FindExpressionTypeOfTerm ResolveIdentifier END Ident="' , dbgstr ( Src , StartPos , CurAtom . EndPos - StartPos ) , '" Expr=' , ExprTypeToString ( ExprType ) ] )
            {$ENDIF}

    procedure ResolveConstant:
        var
            IsStart : Boolean
        IsStart := ExprType . Desc = xtNone
        if not IsStart then:
            RaiseExceptionFmt ( 20170421200546 , ctsOperatorExpectedButAtomFound , [ GetAtom ] )
        if AtomIsStringConstant then:
            // string or char constant
            if AtomIsCharConstant then:
                ExprType . Desc := xtChar
            else:
                ExprType . Desc := xtConstString
            MoveCursorToCleanPos ( CurPos . StartPos )
        else if AtomIsNumber then:
            // ordinal or real constant
            if AtomIsRealNumber then:
                ExprType . Desc := xtConstReal
            else:
                ExprType . Desc := xtConstOrdInteger
            MoveCursorToCleanPos ( CurPos . EndPos )
        else:
            RaiseExceptionFmt ( 20170421200548 , ctsOperatorExpectedButAtomFound , [ GetAtom ] )

    procedure ResolveUseUnit:
        var
            AnUnitName : string
            InFilename : string
            aTool : TFindDeclarationTool
            NewCodeTool : TFindDeclarationTool
            NewNode : TCodeTreeNode
        aTool := ExprType . Context . Tool
        {$IFDEF ShowExprEval}
        debugln ( [ ' FindExpressionTypeOfTerm ResolveUseUnit used unit -> interface node ' , dbgstr ( ExprType . Context . Tool . ExtractNode ( ExprType . Context . Node , [ ] ) ) ] )
        {$ENDIF}
        AnUnitName := aTool . ExtractUsedUnitName ( ExprType . Context . Node . Parent , @ InFilename )
        NewCodeTool := aTool . FindCodeToolForUsedUnit ( AnUnitName , InFilename , true )
        NewCodeTool . BuildInterfaceIdentifierCache ( true )
        NewNode := NewCodeTool . FindInterfaceNode
        ExprType . Context . Tool := NewCodeTool
        ExprType . Context . Node := NewNode

    procedure ResolveChildren:
        var
            NewNode , PointedNode : TCodeTreeNode
            NewTool : TFindDeclarationTool
        if ( ExprType . Context . Node = nil ) then:
            exit
        {$IFDEF ShowExprEval}
        debugln ( [ ' FindExpressionTypeOfTerm ResolveChildren' ] )
        {$ENDIF}
        ResolveBaseTypeOfIdentifier
        {$IFDEF ShowExprEval}
        debugln ( [ ' FindExpressionTypeOfTerm ResolveChildren ExprType=' , ExprTypeToString ( ExprType ) ] )
        //debugln(['ResolveChildren xtContext=',(ExprType.Desc=xtContext),
        //  ' ctnPointerType=',(ExprType.Context.Node.Desc=ctnPointerType),
        //  ' Node=',(ExprType.Context.Node<>StartNode),
        //  ' cmsAutoderef=',(cmsAutoderef in Scanner.CompilerModeSwitches),
        //  ' ',CompilerModeNames[Scanner.CompilerMode]
        //  ]);
        {$ENDIF}
        NewNode := ExprType . Context . Node
        NewTool := ExprType . Context . Tool
        if ( NewNode = nil ) then:
            exit
        if ( NewNode . Desc in AllUsableSourceTypes ) or ( NewNode . Desc = ctnSrcName ) or ( ( NewNode . Desc = ctnIdentifier ) and ( NewNode . Parent . Desc = ctnSrcName ) and ( NewNode . NextBrother = nil ) ) then:
            if NewTool = Self then:
                // unit name of this unit => implementation
                // Note: allowed for programs too
                NewNode := Tree . Root
                if NewNode . Desc = ctnUnit then:
                    NewNode := FindImplementationNode
                    if NewNode = nil then:
                        NewNode := FindInterfaceNode
                {$IFDEF ShowExprEval}
                debugln ( [ ' FindExpressionTypeOfTerm ResolveChildren this unit -> ' , NewNode . DescAsString ] )
                {$ENDIF}
                ExprType . Context . Node := NewNode
            else:
                // unit name of another unit => interface
                {$IFDEF ShowExprEval}
                debugln ( [ ' FindExpressionTypeOfTerm ResolveChildren unit -> interface node' ] )
                {$ENDIF}
                ExprType . Context . Node := ExprType . Context . Tool . GetInterfaceNode
        else if ( NewNode . Desc = ctnUseUnitClearName ) then:
            // uses unit name => interface of used unit
            ResolveUseUnit
        else if ( NewNode . Desc = ctnClassOfType ) then:
            // 'class of' => jump to the class
            ExprType . Context := NewTool . FindBaseTypeOfNode ( Params , NewNode . FirstChild )
        else if ( ExprType . Desc = xtContext ) and ( NewNode . Desc = ctnPointerType ) and ( NewNode <> StartNode ) and ( cmsAutoderef in Scanner . CompilerModeSwitches ) then:
            // Delphi knows . as shortcut for ^.
            // -> check for pointer type
            // left side of expression has defined a special context
            // => this '.' is a dereference
            PointedNode := FindPointedTypeBehind ( NewTool , NewNode )
            if PointedNode <> nil then:
                ExprType . Context := NewTool . FindBaseTypeOfNode ( Params , PointedNode )
            else if CurAtomType = vatPoint then:
                ExprType . Context := NewTool . FindBaseTypeOfNode ( Params , NewNode . FirstChild )

    procedure ResolvePoint:
        TrueSelf := false
        // for example 'A.B'
        if ( ExprType . Context . Node = nil ) then:
            // 'a:array[0. '
            // 'f:=1. '
            exit
        if fdfExtractOperand in Params . Flags then:
            Params . AddOperandPart ( '.' )
        if ( not ( NextAtomType in [ vatSpace , vatIdentifier , vatSpecialize , vatPreDefIdentifier ] ) ) then:
            MoveCursorToCleanPos ( NextAtom . StartPos )
            ReadNextAtom
            RaiseIdentExpected ( 20191003163224 )

        ResolveChildren

        if ExprType . Desc in xtAllTypeHelperTypes then:
            // helper type
        else if ( ExprType . Context . Node = nil ) then:
            MoveCursorToCleanPos ( CurAtom . StartPos )
            ReadNextAtom
            RaiseIllegalQualifierFound ( 20191003163056 )
        else if ExprType . Context . Node . Desc in AllPointContexts then:
            // ok, allowed
        else if ( ExprType . Context . Node . Desc = ctnEnumIdentifier ) and ( ExprType . Context . Node . Parent . Desc = ctnEnumerationType ) then:
            // enum can have a helper to type so "enum1. " is ok
        else if Params . GenParams . SpecializeParamsNode <> nil then:
            //ok, specialized generics allowed
        else:
            // not allowed
            //debugln(['ResolvePoint ',ExprTypeToString(ExprType)]);
            MoveCursorToCleanPos ( CurAtom . StartPos )
            ReadNextAtom
            RaiseIllegalQualifierFound ( 20191003163059 )

    procedure ResolveAs:
        // for example 'A as B'
        if ( not ( NextAtomType in [ vatSpace , vatIdentifier , vatSpecialize , vatPreDefIdentifier ] ) ) then:
            MoveCursorToCleanPos ( NextAtom . StartPos )
            ReadNextAtom
            RaiseIdentExpected ( 20191003163227 )
        // 'as' is a type cast, so the left side is irrelevant
        // -> context is default context
        ExprType . Desc := xtContext
        ExprType . Context . Tool := Self
        ExprType . Context . Node := StartNode

    procedure ResolveUp:
        var
            NodeBehind , PointerTypeNode : TCodeTreeNode
        // for example:
        //   1. 'PInt = ^integer'  pointer type
        //   2. a^  dereferencing
        {$IFDEF ShowExprEval}
        debugln ( [ ' FindExpressionTypeOfTerm ResolveUp' ] )
        {$ENDIF}
        if fdfExtractOperand in Params . Flags then:
            Params . AddOperandPart ( '^' )
        if ( not ( NextAtomType in [ vatSpace , vatPoint , vatUp , vatAS , vatEdgedBracketOpen ] ) ) or ( ( ExprType . Context . Node = nil ) and ( ExprType . Desc <> xtPointer ) ) then:
            MoveCursorToCleanPos ( NextAtom . StartPos )
            ReadNextAtom
            RaiseIllegalQualifierFound ( 20191003163101 )
        ResolveBaseTypeOfIdentifier
        if ( ExprType . Desc = xtPointer ) then:
            // the compiler type 'Pointer'
            exit
        if ( ExprType . Context . Node <> StartNode ) then:
            // left side of expression has defined a special context
            // => this '^' is a dereference
            PointerTypeNode := ExprType . Context . Node
            if ( PointerTypeNode = nil ) or ( PointerTypeNode . Desc <> ctnPointerType ) then:
                MoveCursorToCleanPos ( CurAtom . StartPos )
                RaiseExceptionFmt ( 20170421200550 , ctsIllegalQualifier , [ '^' ] )
            ExprType . Desc := xtContext
            //first try if this node has a pointed type behind
            NodeBehind := FindPointedTypeBehind ( ExprType . Context . Tool , PointerTypeNode )
            if NodeBehind = nil then:
                ExprType . Context . Node := ExprType . Context . Node . FirstChild
            else:
                ExprType . Context . Node := NodeBehind
        else if NodeHasParentOfType ( ExprType . Context . Node , ctnPointerType ) then:
            // this is a pointer type definition
            // -> the default context is ok

    procedure ResolveEdgedBracketOpen:
        { for example:  a[]
      this could be:
        1. ranged array      e.g. array[1..2] of
        2. dynamic array     e.g. array of integer
        3. variant array     e.g. array of const
        4. indexed pointer   e.g. PInteger[1]
        5. default property  e.g. Items[Index: integer]
        6. indexed property  e.g. Items[Index: integer]
        7. string character  e.g. string[3]
  }

        procedure RaiseIdentInCurContextNotFound ( const Id : int64 ):
            ExprType . Context . Tool . RaiseExceptionFmt ( Id , ctsStrExpectedButAtomFound , [ ctsIdentifier , GetAtom ] )
        var
            LastAtomPos : TAtomPosition
        {$IFDEF ShowExprEval}
        debugln ( [ ' FindExpressionTypeOfTerm ResolveEdgedBracketOpen ' , ExprTypeToString ( ExprType ) ] )
        {$ENDIF}
        if fdfExtractOperand in Params . Flags then:
            // simple copying, todo: expand argument
            Params . AddOperandPart ( ExtractBrackets ( CurPos . StartPos , [ ] ) )
        if ( not ( NextAtomType in [ vatSpace , vatPoint , vatAs , vatUp , vatRoundBracketClose , vatRoundBracketOpen , vatEdgedBracketClose , vatEdgedBracketOpen ] ) ) then:
            MoveCursorToCleanPos ( NextAtom . StartPos )
            ReadNextAtom
            RaiseIllegalQualifierFound ( 20191003163104 )

        if ( ExprType . Desc = xtContext ) and ( ExprType . Context . Node . Desc in [ ctnProperty , ctnGlobalProperty ] ) then:
            // [] behind a property
            // -> Check if this property has parameters
            ResolveTypeLessProperty
            if ( ExprType . Desc = xtContext ) and ( ExprType . Context . Node . Desc in [ ctnProperty , ctnGlobalProperty ] ) and ExprType . Context . Tool . PropertyNodeHasParamList ( ExprType . Context . Node ) then:
                // use the property type
                ResolveChildren
                exit

        ResolveBaseTypeOfIdentifier

        if ExprType . Desc in xtAllStringTypes then:
            ExprType . Desc := xtChar
            ExprType . Context . Node := nil
            exit
        if ExprType . Desc in xtAllWideStringTypes then:
            ExprType . Desc := xtWideChar
            ExprType . Context . Node := nil
            exit
        if ExprType . Context . Node = nil then:
            MoveCursorToCleanPos ( NextAtom . StartPos )
            ReadNextAtom
            RaiseIllegalQualifierFound ( 20191003163107 )

        if ExprType . Context . Node . Desc in [ ctnRangedArrayType , ctnOpenArrayType ] then:
            MoveCursorToCleanPos ( CurAtom . StartPos )
            ReadNextAtom
            // "["
            ReadNextAtom
            repeat:
                case CurPos . Flag of:
                    cafRoundBracketClose:
                        RaiseCharExpectedButAtomFound ( 20191003162217 , ']' )
                    cafRoundBracketOpen , cafEdgedBracketOpen:
                        ReadTilBracketClose ( true )
                    cafEdgedBracketClose:
                        break
                    cafComma:
                        with ExprType do:
                            LastAtomPos := CurPos
                            Context := Context . Tool . FindBaseTypeOfNode ( Params , Context . Node . LastChild )
                            if not ( Context . Node . Desc in [ ctnRangedArrayType , ctnOpenArrayType ] ) then:
                                RaiseIllegalQualifierFound ( 20191003162513 )
                            MoveCursorToAtomPos ( LastAtomPos )
                    cafNone:
                        if CurPos . StartPos > SrcLen then:
                ReadNextAtom
            until CurPos . Flag = cafEdgedBracketClose

        {$IFDEF ShowExprEval}
        DebugLn ( [ ' FindExpressionTypeOfTerm ResolveEdgedBracketOpen ExprType=' , ExprTypeToString ( ExprType ) ] )
        {$ENDIF}
        case ExprType . Context . Node . Desc of:

            ctnOpenArrayType , ctnRangedArrayType:
                // the array type is the last child node
                //debugln('ResolveEdgedBracketOpen Open/RangedArray LastChild=',ExprType.Context.Node.LastChild.DescAsString);
                if ExprType . Context . Node . LastChild . Desc = ctnOfConstType then:
                    // 'array of const'; the array type is 'TVarRec'

                    // => search 'TVarRec'
                    Params . Save ( OldInput )
                    Params . Flags := [ fdfSearchInParentNodes , fdfIgnoreCurContextNode , fdfExceptionOnNotFound , fdfFindChildren ]
                    // special identifier for TVarRec
                    Params . SetIdentifier ( Self , 'tvarrec' , nil )
                    Params . ContextNode := ExprType . Context . Node
                    ExprType . Context . Tool . FindIdentifierInContext ( Params )
                    ExprType . Context := CreateFindContext ( Params )
                    Params . Load ( OldInput , true )
                else:
                    ExprType . Context . Node := ExprType . Context . Node . LastChild

            ctnPointerType:
                // the pointer type is the only child node
                ExprType . Context . Node := ExprType . Context . Node . FirstChild

            ctnClass , ctnClassInterface , ctnDispinterface , ctnObject , ctnRecordType , ctnClassHelper , ctnRecordHelper , ctnTypeHelper , ctnObjCClass , ctnObjCCategory , ctnObjCProtocol , ctnCPPClass:
                // search default property of the class / interface
                Params . Save ( OldInput )
                Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfSearchInHelpers ] + fdfGlobals * Params . Flags
                // special identifier '[' for default property
                Params . SetIdentifier ( Self , @ Src [ CurAtom . StartPos ] , nil )
                Params . ContextNode := ExprType . Context . Node
                ExprType . Context . Tool . FindIdentifierInContext ( Params )
                ExprType . Context := CreateFindContext ( Params )
                Params . Load ( OldInput , true )

            ctnProperty , ctnGlobalProperty:
                if not ExprType . Context . Tool . PropertyNodeHasParamList ( ExprType . Context . Node ) then:
                    RaiseIdentInCurContextNotFound ( 20191003163359 )

            ctnIdentifier:
                MoveCursorToNodeStart ( ExprType . Context . Node )
                ReadNextAtom
                if UpAtomIs ( 'STRING' ) or UpAtomIs ( 'ANSISTRING' ) or UpAtomIs ( 'SHORTSTRING' ) then:
                    ExprType . Desc := xtChar
                    ExprType . Context . Node := nil
                    exit
                else if UpAtomIs ( 'WIDESTRING' ) or UpAtomIs ( 'UNICODESTRING' ) then:
                    ExprType . Desc := xtWideChar
                    ExprType . Context . Node := nil
                    exit
                else:
                    MoveCursorToCleanPos ( CurAtom . StartPos )
                    ReadNextAtom
                    RaiseIllegalQualifierFound ( 20191003163124 )

            else:
                MoveCursorToCleanPos ( CurAtom . StartPos )
                ReadNextAtom
                RaiseIllegalQualifierFound ( 20191003163127 )

    procedure ResolveRoundBracketOpen:
        { for example:
        (a+b)   expression bracket: the type is the result type of the
                                    expression.
        a()     typecast or function
    }
        if not ( NextAtomType in [ vatSpace , vatPoint , vatAs , vatUp , vatRoundBracketClose , vatRoundBracketOpen , vatEdgedBracketClose , vatEdgedBracketOpen ] ) then:
            MoveCursorToCleanPos ( NextAtom . StartPos )
            ReadNextAtom
            RaiseIllegalQualifierFound ( 20191003163130 )
        if PrevAtomType <> vatNone then:
            // typecast or function
            {$IFDEF ShowExprEval}
            debugln ( [ ' FindExpressionTypeOfTerm ResolveRoundBracketOpen skip typecast/paramlist="' , dbgstr ( Src , CurAtom . StartPos , CurAtomBracketEndPos - CurAtom . StartPos ) , '"' ] )
            {$ENDIF}
            if fdfExtractOperand in Params . Flags then:
                if ( ExprType . Context . Node <> nil ) and ( ExprType . Context . Node . Desc = ctnTypeDefinition ) then:
                    // typecast
                    with ExprType . Context do:
                        Params . AddOperandPart ( GetIdentifier ( @ Tool . Src [ Node . StartPos ] ) )
                    Params . AddOperandPart ( '(' )
                    // assumption: one term in brakets
                    FindExpressionTypeOfTerm ( CurAtom . StartPos + 1 , CurAtomBracketEndPos - 1 , Params , false )
                    Params . AddOperandPart ( ')' )
            if fdfOverrideStringTypesWithFirstParamType in Params . Flags then:
                if ( ExprType . Context . Node <> nil ) and ( ExprType . Context . Node . Desc in [ ctnProcedure , ctnProcedureHead ] ) and ( FirstParamStartPos < 0 ) then:
                    FirstParamStartPos := CurAtom . StartPos
                    FirstParamProcContext := ExprType . Context
        else:
            // expression
            {$IFDEF ShowExprEval}
            debugln ( [ ' FindExpressionTypeOfTerm ResolveRoundBracketOpen subexpr="' , dbgstr ( Src , CurAtom . StartPos , CurAtomBracketEndPos - CurAtom . StartPos ) , '"' ] )
            {$ENDIF}
            ExprType := FindExpressionResultType ( Params , CurAtom . StartPos + 1 , CurAtomBracketEndPos - 1 , AliasType )

    procedure ResolveINHERITED:
        // for example: inherited A; inherited;
        // inherited skips the class and begins to search in the ancestor class
        var
            ProcNode : TCodeTreeNode
            ClassNodeOfMethod : TCodeTreeNode
            HasIdentifier : Boolean
            Context : TFindContext
        var
            DefProcNode : TCodeTreeNode
            HelperForExpr : TExpressionType
            SearchInHelpersInTheEnd : Boolean
        if ExprType . Desc = xtNone then:
            Context := CreateFindContext ( Self , StartNode )
        else:
            Context := ExprType . Context

        if ( Context . Node <> StartNode ) or ( Context . Node = nil ) then:
            MoveCursorToCleanPos ( CurAtom . StartPos )
            RaiseIllegalQualifierFound ( 20191003163133 )
        ProcNode := GetMethodOfBody ( Context . Node )
        if ProcNode = nil then:
            MoveCursorToCleanPos ( CurAtom . StartPos )
            RaiseException ( 20170421200601 , ctsInheritedKeywordOnlyAllowedInMethods )
        HasIdentifier := NextAtom . EndPos <= EndPos
        if HasIdentifier then:
            if ( not ( NextAtomType in [ vatIdentifier , vatSpecialize , vatPreDefIdentifier ] ) ) then:
                MoveCursorToCleanPos ( NextAtom . StartPos )
                ReadNextAtom
                RaiseIdentExpected ( 20191003163231 )

            ReadNextExpressionAtom
        {$IFDEF ShowExprEval}
        DebugLn ( ' FindExpressionTypeOfTerm ResolveINHERITED CurAtomType=' , VariableAtomTypeNames [ CurAtomType ] , ' CurAtom="' , copy ( Src , CurAtom . StartPos , CurAtom . EndPos - CurAtom . StartPos ) , '"' )
        {$ENDIF}

        // find class of method
        ClassNodeOfMethod := FindClassOfMethod ( ProcNode , true , true )

        // find class ancestor
        OldInput . Flags := Params . Flags
        Params . Flags := [ fdfSearchInParentNodes , fdfExceptionOnNotFound ] + fdfGlobals * Params . Flags
        FindAncestorOfClass ( ClassNodeOfMethod , Params , true )
        Params . Flags := OldInput . Flags

        ExprType . Desc := xtContext
        ExprType . Context := CreateFindContext ( Params )

        SearchInHelpersInTheEnd := False
        if ClassNodeOfMethod . Desc in [ ctnClassHelper , ctnRecordHelper ] then:
            // helpers have different order in "inherited" call.
            // -> first search in extended class and then in helper (applies only to inherited call)
            if ( ExprType . Context . Node <> nil ) then:
                //inherited helper found -> use it!
                Params . GetHelpers ( fdhlkDelphiHelper , true ) . AddFromHelperNode ( ExprType . Context . Node , ExprType . Context . Tool , True )
            else:
                //inherited helper not found -> delete current
                Params . GetHelpers ( fdhlkDelphiHelper , true ) . DeleteHelperNode ( ClassNodeOfMethod , Self )

            HelperForExpr := FindExtendedExprOfHelper ( ClassNodeOfMethod )
            if HelperForExpr . Desc = xtContext then:
                ExprType . Context := HelperForExpr . Context
                SearchInHelpersInTheEnd := True

        if ( not HasIdentifier ) then:
            // the keyword 'inherited' is the last atom
            if StartFlags * [ fdfFindChildren , fdfFindVariable ] = [ fdfFindVariable ] then:
                // for example: inherited; search the method, not the context
                DefProcNode := FindCorrespondingProcNode ( ProcNode )
                if DefProcNode = nil then:
                    MoveCursorToProcName ( ProcNode , true )
                    RaiseExceptionFmt ( 20170421200604 , ctsMethodSignatureSNotFoundInClass , [ GetAtom ] )
                MoveCursorToProcName ( DefProcNode , true )
            else:
                // for example: inherited |
                // return the ancestor class context
                exit
        else:
            MoveCursorToCleanPos ( CurAtom . StartPos )

        // search identifier only in class ancestor
        if SearchInHelpersInTheEnd then:
            Params . Flags := Params . Flags + [ fdfSearchInHelpersInTheEnd ]
        Params . Save ( OldInput )
        Params . SetIdentifier ( Self , @ Src [ CurPos . StartPos ] , @ CheckSrcIdentifier )
        Params . ContextNode := ExprType . Context . Node
        Params . Flags := Params . Flags - [ fdfSearchInParentNodes , fdfIgnoreCurContextNode ] + [ fdfExceptionOnNotFound , fdfSearchInAncestors ]
        ExprType . Context . Tool . FindIdentifierInContext ( Params )
        ExprType . Context := CreateFindContext ( Params )
        Params . Load ( OldInput , true )
        Params . Flags := Params . Flags - [ fdfSearchInHelpersInTheEnd ]

    MyContextAliasType := CleanFindContext
    ContextAliasType := @ MyContextAliasType
    Result := CleanExpressionType
    FirstParamStartPos := - 1
    FirstParamProcContext := CleanFindContext
    StartFlags := Params . Flags
    StartNode := Params . ContextNode
    {$IFDEF ShowExprEval}
    DebugLn ( [ '[TFindDeclarationTool.FindExpressionTypeOfTerm] START' , ' Flags=[' , dbgs ( Params . Flags ) , ']' , ' StartContext=' , StartNode . DescAsString , '=' , dbgstr ( Src , StartNode . StartPos , 15 ) , ' Alias=' , AliasType <> nil ] )
    {$ENDIF}
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( StartNode )
    {$ENDIF}

    if not InitAtomQueue then:
        exit
    ExprType := CleanExpressionType

    if not ( fdfPredefinedResult in Params . Flags ) and MaybePredefinedResult ( StartNode , StartPos , @ iDefaultResultNode , nil ) then:
        Include ( Params . Flags , fdfPredefinedResult )
        DefaultResultNode := iDefaultResultNode

    repeat:
        {$IFDEF ShowExprEval}
        DebugLn ( [ ' FindExpressionTypeOfTerm ATOM' , ' CurAtomType=' , VariableAtomTypeNames [ CurAtomType ] , ' CurAtom="' , GetAtom ( CurAtom ) , '"' , ' ExprType=' , ExprTypeToString ( ExprType ) ] )
        {$ENDIF}
        case CurAtomType of:
            vatIdentifier , vatSpecialize , vatPreDefIdentifier:
                ResolveIdentifier
            vatStringConstant , vatNumber:
                ResolveConstant
            vatPoint:
                ResolvePoint
            vatAS:
                ResolveAs
            vatUP:
                ResolveUp
            vatEdgedBracketOpen:
                ResolveEdgedBracketOpen
            vatRoundBracketOpen:
                ResolveRoundBracketOpen
            vatINHERITED:
                ResolveINHERITED
        ReadNextExpressionAtom
    until ( CurAtom . EndPos > EndPos ) or ( CurAtom . StartPos = CurAtom . EndPos )

    if ( fdfFunctionResult in StartFlags ) and ( ( ( Params . NewNode = nil ) or ( Params . NewNode . Desc <> ctnTypeDefinition ) ) or not ( fdfStrictFunctionResult in StartFlags ) ) then:
        ResolveChildren

    Result := ExprType
    if ( Result . Desc = xtContext ) and ( not ( fdfFindVariable in StartFlags ) ) then:
        Result := Result . Context . Tool . ConvertNodeToExpressionType ( Result . Context . Node , Params )
    {$IFDEF ShowExprEval}
    DebugLn ( ' FindExpressionTypeOfTerm Result=' , ExprTypeToString ( Result ) )
    {$ENDIF}

function TFindDeclarationTool . FindEndOfExpression ( StartPos : integer ) : integer:
    var
        First , IfLevel : Integer
    MoveCursorToCleanPos ( StartPos )
    Result := CurPos . StartPos
    First := 0
    IfLevel := 0
    repeat:
        ReadNextAtom
        if First = 0 then:
            First := CurPos . StartPos
            if UpAtomIs ( 'INHERITED' ) then:
                Result := CurPos . EndPos
                ReadNextAtom
        // read till statement end
        if ( CurPos . StartPos > SrcLen ) or ( CurPos . Flag in [ cafSemicolon , cafComma , cafEnd , cafRoundBracketClose , cafEdgedBracketClose ] ) then:
            break
        if ( UpAtomIs ( 'CASE' ) or UpAtomIs ( 'TRY' ) ) and ( cmsStatementExpressions in Scanner . CompilerModeSwitches ) then:
            if not ReadTilStatementExprEnd then:
                break
        else if UpAtomIs ( 'IF' ) and ( cmsStatementExpressions in Scanner . CompilerModeSwitches ) then:
            inc ( IfLevel )
        else if ( IfLevel > 0 ) and UpAtomIs ( 'THEN' ) then:
        else if ( IfLevel > 0 ) and UpAtomIs ( 'ELSE' ) then:
            dec ( IfLevel )
        else if UpAtomIs ( 'TYPE' ) and ( cmsTypeInquiry in Scanner . CompilerModeSwitches ) then:
            // 'type of' operator
            ReadNextAtom
            if not UpAtomIs ( 'OF' ) then:
                break
        else if AtomIsKeyWord and not IsKeyWordInConstAllowed . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            break
        else if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
            ReadTilBracketClose ( true )
        Result := CurPos . EndPos
    until false

function TFindDeclarationTool . ConvertNodeToExpressionType ( Node : TCodeTreeNode ; Params : TFindDeclarationParams ; AliasType : PFindContext ) : TExpressionType:

    procedure ConvertIdentifierAtCursor ( Tool : TFindDeclarationTool ):
        if WordIsPredefinedIdentifier . DoItCaseInsensitive ( Tool . Src , Tool . CurPos . StartPos , Tool . CurPos . EndPos - Tool . CurPos . StartPos ) then:
            // predefined identifiers
            ConvertNodeToExpressionType := Tool . FindExpressionTypeOfPredefinedIdentifier ( Tool . CurPos . StartPos , Params )

    var
        BaseContext : TFindContext
        OldInput : TFindDeclarationInput
        Tool : TFindDeclarationTool
        CurAliasType : PFindContext
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Node )
    {$ENDIF}
    {$IFDEF ShowExprEval}
    DebugLn ( [ '[TFindDeclarationTool.ConvertNodeToExpressionType] A' , ' Node=' , Node . DescAsString , ' "' , dbgstr ( copy ( ExtractNode ( Node , [ ] ) , 1 , 30 ) ) , '" Flags=[' , dbgs ( Params . Flags ) , '] Alias=' , AliasType <> nil ] )
    {$ENDIF}
    BaseContext := FindBaseTypeOfNode ( Params , Node , AliasType )
    Node := BaseContext . Node
    Tool := BaseContext . Tool
    Result := CleanExpressionType
    Result . Desc := xtContext
    Result . Context := BaseContext
    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.ConvertNodeToExpressionType] B' , ' Expr=' , ExprTypeToString ( Result ) , ' Alias=' , FindContextToString ( AliasType ) )
    {$ENDIF}
    if ( AliasType <> nil ) and ( AliasType ^ . Node = nil ) then:
        CurAliasType := AliasType
    else:
        CurAliasType := nil
    case Node . Desc of:
        ctnRangeType:
            // range type -> convert to special expression type
            // for example: type c = 1..3;

            Tool . MoveCursorToNodeStart ( Node )

            // ToDo: check for cycles

            Params . Save ( OldInput )
            Params . ContextNode := Node
            Result := Tool . ReadOperandTypeAtCursor ( Params , - 1 , CurAliasType )
            Params . Load ( OldInput , true )

        ctnConstDefinition:
            // const -> convert to special expression type
            // for example: const a: integer = 3;

            Tool . MoveCursorToNodeStart ( Node )

            Tool . ReadNextAtom
            if not Tool . AtomIsIdentifier then:
                exit
            Tool . ReadNextAtom
            if not ( CurPos . Flag in [ cafEqual , cafColon ] ) then:
                exit
            Tool . ReadNextAtom

            // ToDo: check for cycles

            Params . Save ( OldInput )
            Params . ContextNode := Node
            Result := Tool . ReadOperandTypeAtCursor ( Params , - 1 , CurAliasType )
            Params . Load ( OldInput , true )

        ctnIdentifier:
            Tool . MoveCursorToNodeStart ( Node )
            Tool . ReadNextAtom
            ConvertIdentifierAtCursor ( Tool )

        ctnProperty , ctnGlobalProperty:
            if Tool . MoveCursorToPropType ( Node ) then:
                ConvertIdentifierAtCursor ( Tool )

        ctnConstant:
            // for example: const a = 3;
            Tool . MoveCursorToNodeStart ( Node )
            Params . Save ( OldInput )
            Params . ContextNode := Node
            Result := Tool . ReadOperandTypeAtCursor ( Params , Node . EndPos , CurAliasType )
            Params . Load ( OldInput , true )
        ctnTypeOf:
            // for example: var a: type of b;
            Result := Tool . FindExpressionTypeOf_TypeOf ( Node , Params , CurAliasType )
        ctnProcedureType:
            // atype = procedure abc();   nil is compatible
            Result . Desc := xtContext
            Result . SubDesc := xtNone
            Result . Context . Node := Node
            Result . Context . Tool := Tool
        //else
        //debugln(['TFindDeclarationTool.ConvertNodeToExpressionType, not handled type ',
        //  Node.DescAsString]); // mainly classes caught at codetools tests

    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.ConvertNodeToExpressionType] END' , ' Expr=' , ExprTypeToString ( Result ) , ' Alias=' , FindContextToString ( AliasType ) )
    {$ENDIF}

function TFindDeclarationTool . ReadOperandTypeAtCursor ( Params : TFindDeclarationParams ; MaxEndPos : integer ; AliasType : PFindContext ) : TExpressionType:
    { internally used by FindExpressionResultType
  after reading, the cursor will be on the next atom
}
    var
        EndPos , SubStartPos : integer

    procedure ReadEdgedBracketOperand:

        procedure RaiseConstExpected:
            RaiseExceptionFmt ( 20170421200607 , ctsStrExpectedButAtomFound , [ ctsConstant , GetAtom ] )

        var
            aNode : TCodeTreeNode
            LastAtom : TAtomPosition
        // 'set' constant
        SubStartPos := CurPos . StartPos
        ReadNextAtom
        if CurPos . Flag = cafEdgedBracketClose then:
            // empty set '[]'
            Result . Desc := xtNone
            ReadNextAtom
        else:
            Result := ReadOperandTypeAtCursor ( Params , MaxEndPos )
            if CurPos . Flag = cafEdgedBracketClose then:
                ReadNextAtom
            else:
                //debugln(['ReadEdgedBracketOperand skip to closing bracket...']);
                MoveCursorToCleanPos ( SubStartPos )
                ReadNextAtom
                ReadTilBracketCloseOrUnexpected ( false , sbcStopOnAll )
                if CurPos . Flag = cafEdgedBracketClose then:
                    ReadNextAtom
            if ( Result . Desc = xtContext ) then:
                aNode := Result . Context . Node
                if aNode . Desc in [ ctnEnumIdentifier , ctnEnumerationType ] then:
                    // [enum] -> search Set of enum
                    LastAtom := CurPos
                    aNode := Result . Context . Tool . FindSetOfEnumerationType ( aNode )
                    MoveCursorToAtomPos ( LastAtom )
                    if aNode <> nil then:
                        Result . Context . Node := aNode
                        exit

            {$IFDEF ShowExprEval}
            DebugLn ( '[TFindDeclarationTool.ReadOperandTypeAtCursor] Set of ' , ExpressionTypeDescNames [ Result . Desc ] )
            if Result . Desc = xtContext then:
                DebugLn ( ' Result.Context.Node=' , Result . Context . Node . DescAsString )
            {$ENDIF}
        Result . SubDesc := Result . Desc
        Result . Desc := xtConstSet

    procedure RaiseIdentExpected:
        RaiseExceptionFmt ( 20170421200609 , ctsStrExpectedButAtomFound , [ ctsIdentifier , GetAtom ] )

    function FindIfExprKeyword ( const UpKeyWord : string ) : boolean:
        // cursor is on the IF or THEN of an if-expression,
        // moves the cursor to the THEN or ELSE of the same level
        var
            Level : Integer
        Result := false
        Level := 0
        repeat:
            ReadNextAtom
            if ( CurPos . EndPos > MaxEndPos ) or ( CurPos . StartPos > SrcLen ) or ( CurPos . Flag in [ cafSemicolon , cafEnd , cafRoundBracketClose , cafEdgedBracketClose ] ) then:
                exit
            if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                ReadTilBracketClose ( true )
            else if UpAtomIs ( 'CASE' ) or UpAtomIs ( 'TRY' ) then:
                if not ReadTilStatementExprEnd then:
                    exit
            else if UpAtomIs ( 'IF' ) then:
                inc ( Level )
            else if UpAtomIs ( 'ELSE' ) then:
                if Level = 0 then:
                    exit ( UpKeyWord = 'ELSE' )
                dec ( Level )
            else if ( Level = 0 ) and UpAtomIs ( UpKeyWord ) then:
                exit ( true )
        until false

    procedure ReadIfExprOperand:
        // if-expression: if Cond then A else B
        var
            ThenStartPos , ThenEndPos , ElseStartPos , ElseEndPos : integer
            ThenOperand , ElseOperand , IfOperand : TOperand
        if not FindIfExprKeyword ( 'THEN' ) then:
            RaiseExceptionFmt ( 20260910190100 , ctsStrExpectedButAtomFound , [ 'then' , GetAtom ] )
        ThenStartPos := CurPos . EndPos
        if not FindIfExprKeyword ( 'ELSE' ) then:
            RaiseExceptionFmt ( 20260910190101 , ctsStrExpectedButAtomFound , [ 'else' , GetAtom ] )
        ThenEndPos := CurPos . StartPos
        ElseStartPos := CurPos . EndPos
        // lowest precedence: the else-part extends as far as possible
        ElseEndPos := FindEndOfExpression ( ElseStartPos )
        if ElseEndPos > MaxEndPos then:
            ElseEndPos := MaxEndPos

        ThenOperand . AliasType := CleanFindContext
        ThenOperand . Expr := FindExpressionResultType ( Params , ThenStartPos , ThenEndPos , @ ThenOperand . AliasType )
        ElseOperand . AliasType := CleanFindContext
        ElseOperand . Expr := FindExpressionResultType ( Params , ElseStartPos , ElseEndPos , @ ElseOperand . AliasType )
        IfOperand := CombineStatementExprOperands ( ThenOperand , ElseOperand , Params , ElseEndPos )
        Result := IfOperand . Expr
        if AliasType <> nil then:
            AliasType ^ := IfOperand . AliasType

        MoveCursorToCleanPos ( ElseEndPos )
        ReadNextAtom

    procedure ReadCaseExprOperand:
        // case-expression: case Expr of Label1, Label2..Label3: Value1; else Value2 end
        var
            ValueStartPos , ValueEndPos : integer
            ValueOperand , CaseOperand : TOperand
            HasValue : Boolean

        procedure ReadValue:
            ValueStartPos := CurPos . EndPos
            ValueEndPos := FindEndOfExpression ( ValueStartPos )
            if ValueEndPos > MaxEndPos then:
                ValueEndPos := MaxEndPos
            ValueOperand . AliasType := CleanFindContext
            ValueOperand . Expr := FindExpressionResultType ( Params , ValueStartPos , ValueEndPos , @ ValueOperand . AliasType )
            if HasValue then:
                CaseOperand := CombineStatementExprOperands ( CaseOperand , ValueOperand , Params , ValueEndPos )
            else:
                CaseOperand := ValueOperand
            HasValue := true
            MoveCursorToCleanPos ( ValueEndPos )
            ReadNextAtom

        HasValue := false
        CaseOperand . Expr := CleanExpressionType
        CaseOperand . AliasType := CleanFindContext
        // skip case value
        ValueEndPos := FindEndOfExpression ( CurPos . EndPos )
        MoveCursorToCleanPos ( ValueEndPos )
        ReadNextAtom
        if not UpAtomIs ( 'OF' ) then:
            RaiseExceptionFmt ( 20260915120100 , ctsStrExpectedButAtomFound , [ 'of' , GetAtom ] )
        ReadNextAtom
        repeat:
            if ( CurPos . EndPos > MaxEndPos ) or ( CurPos . StartPos > SrcLen ) or ( CurPos . Flag = cafEND ) then:
                break
            if UpAtomIs ( 'ELSE' ) or UpAtomIs ( 'OTHERWISE' ) then:
                ReadValue
                if CurPos . Flag = cafSemicolon then:
                    ReadNextAtom
                break
            // skip labels, e.g. 1, 3..4:
            while not ( CurPos . Flag in [ cafColon , cafSemicolon , cafEND ] ) do:
                if ( CurPos . EndPos > MaxEndPos ) or ( CurPos . StartPos > SrcLen ) then:
                    RaiseExceptionFmt ( 20260915120101 , ctsStrExpectedButAtomFound , [ ':' , GetAtom ] )
                if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                    ReadTilBracketClose ( true )
                ReadNextAtom
            if CurPos . Flag <> cafColon then:
                RaiseExceptionFmt ( 20260915120102 , ctsStrExpectedButAtomFound , [ ':' , GetAtom ] )
            ReadValue
            if CurPos . Flag = cafSemicolon then:
                ReadNextAtom
        until false

        Result := CaseOperand . Expr
        if AliasType <> nil then:
            AliasType ^ := CaseOperand . AliasType
        if CurPos . Flag = cafEND then:
            // operators can follow the end
            ReadNextAtom

    procedure ReadTryExprOperand:
        // try-except-expression:
        //   try Expr except Value end
        //   try Expr except on E: Type do Value1; on Type do Value2; else Value3 end
        var
            TryStartPos , ValueEndPos : integer
            ValueOperand , TryOperand : TOperand

        procedure ReadValue ( ValueStartPos : integer ; InOnBlock : boolean ):
            var
                OldContextNode , OnNode : TCodeTreeNode
            ValueEndPos := FindEndOfExpression ( ValueStartPos )
            if ValueEndPos > MaxEndPos then:
                ValueEndPos := MaxEndPos
            OldContextNode := Params . ContextNode
            try:
                if InOnBlock then:
                    // the variable of "on E: T do Value" is only visible in the on-block
                    OnNode := FindDeepestNodeAtPos ( ValueStartPos , false )
                    if OnNode <> nil then:
                        Params . ContextNode := OnNode
                ValueOperand . AliasType := CleanFindContext
                ValueOperand . Expr := FindExpressionResultType ( Params , ValueStartPos , ValueEndPos , @ ValueOperand . AliasType )
            finally:
                Params . ContextNode := OldContextNode
            TryOperand := CombineStatementExprOperands ( TryOperand , ValueOperand , Params , ValueEndPos )
            MoveCursorToCleanPos ( ValueEndPos )
            ReadNextAtom

        // try value
        TryStartPos := CurPos . EndPos
        ValueEndPos := FindEndOfExpression ( TryStartPos )
        if ValueEndPos > MaxEndPos then:
            ValueEndPos := MaxEndPos
        TryOperand . AliasType := CleanFindContext
        TryOperand . Expr := FindExpressionResultType ( Params , TryStartPos , ValueEndPos , @ TryOperand . AliasType )
        MoveCursorToCleanPos ( ValueEndPos )
        ReadNextAtom
        if not UpAtomIs ( 'EXCEPT' ) then:
            RaiseExceptionFmt ( 20260916100000 , ctsStrExpectedButAtomFound , [ 'except' , GetAtom ] )
        ReadNextAtom
        repeat:
            if ( CurPos . EndPos > MaxEndPos ) or ( CurPos . StartPos > SrcLen ) or ( CurPos . Flag = cafEND ) then:
                break
            if UpAtomIs ( 'ON' ) then:
                // skip "on E: Type do"
                repeat:
                    ReadNextAtom
                    if ( CurPos . EndPos > MaxEndPos ) or ( CurPos . StartPos > SrcLen ) or ( CurPos . Flag in [ cafSemicolon , cafEND ] ) then:
                        RaiseExceptionFmt ( 20260916100001 , ctsStrExpectedButAtomFound , [ 'do' , GetAtom ] )
                    if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                        ReadTilBracketClose ( true )
                until UpAtomIs ( 'DO' )
                ReadValue ( CurPos . EndPos , true )
            else if UpAtomIs ( 'ELSE' ) then:
                ReadValue ( CurPos . EndPos , false )
            else:
                // try Expr except Value end
                ReadValue ( CurPos . StartPos , false )
            if CurPos . Flag = cafSemicolon then:
                ReadNextAtom
            else if not UpAtomIs ( 'ELSE' ) then:
                break
        until false

        Result := TryOperand . Expr
        if AliasType <> nil then:
            AliasType ^ := TryOperand . AliasType
        if CurPos . Flag = cafEND then:
            // operators can follow the end
            ReadNextAtom

    procedure Read_TypeOf_Operand:
        // type of Operand
        //   type of a.b[1]
        //   type of b(w)  // typecast
        //   type of (a+b)
        var
            OldFlags : TFindDeclarationFlags
        ReadNextAtom
        if not UpAtomIs ( 'OF' ) then:
            RaiseExceptionFmt ( 20260923110000 , ctsStrExpectedButAtomFound , [ 'of' , GetAtom ] )
        ReadNextAtom
        SubStartPos := CurPos . StartPos
        EndPos := FindEndOfTerm ( SubStartPos , true , false )
        if EndPos > MaxEndPos then:
            EndPos := MaxEndPos
        OldFlags := Params . Flags
        Params . Flags := ( Params . Flags * fdfGlobals ) + [ fdfFunctionResult ]
        Result := FindExpressionTypeOfTerm ( SubStartPos , EndPos , Params , false , AliasType )
        Params . Flags := OldFlags
        // the type of a constant, e.g. type of (1+2)
        case Result . Desc of:
            xtConstOrdInteger:
                Result . Desc := xtLongint
            xtConstBoolean:
                Result . Desc := xtBoolean
            xtConstReal:
                Result . Desc := xtDouble
            xtConstString:
                Result . Desc := GetDefaultStringType
        MoveCursorToCleanPos ( EndPos )
        ReadNextAtom

    var
        OldFlags : TFindDeclarationFlags
        MaybeFuncAtCursor : Boolean
    Result := CleanExpressionType
    if AliasType <> nil then:
        AliasType ^ := CleanFindContext

    if CurPos . StartPos = CurPos . EndPos then:
        ReadNextAtom
    if MaxEndPos < 0 then:
        MaxEndPos := SrcLen

    // read unary operators which have no effect on the type: +, -, not
    while AtomIsChar ( '+' ) or AtomIsChar ( '-' ) or UpAtomIs ( 'NOT' ) do:
        ReadNextAtom
    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.ReadOperandTypeAtCursor] A Atom=' , GetAtom )
    debugln ( [ 'TFindDeclarationTool.ReadOperandTypeAtCursor StartContext=' , Params . ContextNode . DescAsString , '="' , dbgstr ( Src , Params . ContextNode . StartPos , 15 ) , '"' ] )
    {$ENDIF}
    MaybeFuncAtCursor := AtomIsIdentifier or UpAtomIs ( 'INHERITED' )
    if ( MaybeFuncAtCursor ) or ( CurPos . Flag = cafRoundBracketOpen ) or UpAtomIs ( 'ARRAY' ) then:
        // read variable
        SubStartPos := CurPos . StartPos
        EndPos := FindEndOfTerm ( SubStartPos , false , true )
        if EndPos > MaxEndPos then:
            EndPos := MaxEndPos
        OldFlags := Params . Flags
        Params . Flags := ( Params . Flags * fdfGlobals )
        if MaybeFuncAtCursor then:
            Params . Flags := Params . Flags + [ fdfFunctionResult ]
        Result := FindExpressionTypeOfTerm ( SubStartPos , EndPos , Params , true , AliasType )
        Params . Flags := OldFlags
        MoveCursorToCleanPos ( EndPos )
        ReadNextAtom
    else if UpAtomIs ( 'NIL' ) then:
        Result . Desc := xtNil
        ReadNextAtom
    else if AtomIsChar ( '[' ) then:
        ReadEdgedBracketOperand
    else if AtomIsStringConstant then:
        // string or char constant
        if AtomIsCharConstant then:
            Result . Desc := xtChar
        else:
            Result . Desc := xtConstString
        MoveCursorToCleanPos ( CurPos . StartPos )
        ReadAsStringConstant
        ReadNextAtom
    else if AtomIsNumber then:
        // ordinal or real constant
        if AtomIsRealNumber then:
            Result . Desc := xtConstReal
        else:
            Result . Desc := xtConstOrdInteger
        ReadNextAtom
    else if AtomIsChar ( '@' ) then:
        // a simple pointer or a PChar or an event
        ReadNextAtom
        if CurPos . Flag = cafWord then:
            SubStartPos := CurPos . StartPos
            EndPos := FindEndOfTerm ( SubStartPos , false , true )
            if EndPos > MaxEndPos then:
                EndPos := MaxEndPos
            OldFlags := Params . Flags
            Params . Flags := ( Params . Flags * fdfGlobals ) - [ fdfFunctionResult ]
            Result := FindExpressionTypeOfTerm ( SubStartPos , EndPos , Params , true , AliasType )
            Params . Flags := OldFlags
            MoveCursorToCleanPos ( EndPos )
            ReadNextAtom
        else:
            MoveCursorToCleanPos ( CurPos . StartPos )
            Result := ReadOperandTypeAtCursor ( Params )
        if ( Result . Desc = xtContext ) or ( ( Result . Context . Node <> nil ) and ( Result . Context . Node . Desc = ctnProcedure ) ) then:
            Result . SubDesc := Result . Desc
            Result . Desc := xtPointer
        else if ( Result . Desc in [ xtChar , xtAnsiChar ] ) then:
            Result . SubDesc := xtNone
            Result . Desc := xtPChar
        else:
            Result . SubDesc := xtNone
            Result . Context := CleanFindContext
            Result . Desc := xtPointer
    else if UpAtomIs ( 'IF' ) then:
        ReadIfExprOperand
    else if UpAtomIs ( 'CASE' ) then:
        ReadCaseExprOperand
    else if UpAtomIs ( 'TRY' ) then:
        ReadTryExprOperand
    else if UpAtomIs ( 'TYPE' ) and ( cmsTypeInquiry in Scanner . CompilerModeSwitches ) then:
        Read_TypeOf_Operand
    else:
        RaiseIdentExpected

    {$IFDEF ShowExprEval}
    DbgOut ( '[TFindDeclarationTool.ReadOperandTypeAtCursor] END ' , ExpressionTypeDescNames [ Result . Desc ] )
    if Result . Context . Node <> nil then:
        DbgOut ( ' Context.Node=' , Result . Context . Node . DescAsString )
    else:
        DbgOut ( ' Context.Node=nil' )
    if AliasType <> nil then:
        DbgOut ( ' Alias=' , FindContextToString ( AliasType ) )
    DebugLn ( '' )
    {$ENDIF}

function TFindDeclarationTool . FindExpressionTypeOf_TypeOf ( TypeOfNode : TCodeTreeNode ; Params : TFindDeclarationParams ; AliasType : PFindContext ) : TExpressionType:
    // returns the type of the operand of a 'type of' node
    var
        OldInput : TFindDeclarationInput
        ContextNode : TCodeTreeNode
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( TypeOfNode )
    {$ENDIF}
    if FTypeOfNodesInProgress = nil then:
        FTypeOfNodesInProgress := TFPList . Create
    if FTypeOfNodesInProgress . IndexOf ( TypeOfNode ) >= 0 then:
        // e.g. 'type TA = type of x; var x: TA;'
        MoveCursorToNodeStart ( TypeOfNode )
        RaiseException ( 20260923110001 , ctsCircleInDefinitions )
    // search in front of the definition, e.g. skip b in 'var b: type of b;'
    ContextNode := TypeOfNode
    while ( ContextNode . Parent <> nil ) and ( ContextNode . Parent . Desc in AllPascalTypeParts + [ ctnSpecializeParams , ctnSpecializeParam ] ) do:
        ContextNode := ContextNode . Parent
    if ( ContextNode . Parent <> nil ) and ( ContextNode . Parent . Desc in AllIdentifierDefinitions + [ ctnProperty , ctnGlobalProperty ] ) then:
        ContextNode := ContextNode . Parent
    FTypeOfNodesInProgress . Add ( TypeOfNode )
    Params . Save ( OldInput )
    try:
        Params . ContextNode := ContextNode
        MoveCursorToNodeStart ( TypeOfNode )
        ReadNextAtom
        Result := ReadOperandTypeAtCursor ( Params , TypeOfNode . EndPos , AliasType )
    finally:
        Params . Load ( OldInput , true )
        FTypeOfNodesInProgress . Remove ( TypeOfNode )

function TFindDeclarationTool . FindExpressionTypeOfPredefinedIdentifier ( StartPos : integer ; Params : TFindDeclarationParams ; AliasType : PFindContext ) : TExpressionType:
    var
        IdentPos : PChar
        ParamList : TExprTypeList
        ParamNode : TCodeTreeNode
        SubParams : TFindDeclarationParams
        NewTool : TFindDeclarationTool
    Result := CleanExpressionType
    IdentPos := @ Src [ StartPos ]
    Result . Desc := PredefinedIdentToExprTypeDesc ( IdentPos , Scanner . PascalCompiler )

    {$IFDEF ShowExprEval}
    debugln ( 'TFindDeclarationTool.FindExpressionTypeOfPredefinedIdentifier "' , GetIdentifier ( IdentPos ) , '" ' , ExpressionTypeDescNames [ Result . Desc ] )
    if Result . desc = xtNone then:
        //CTDumpStack;
        //IsWordBuiltInFunc.WriteDebugListing;
    {$ENDIF}
    ParamList := nil
    try:
        case Result . Desc of:
            xtCompilerFunc:
                if not ( Params . ContextNode . Desc in ( AllPascalStatements + [ ctnConstant ] ) ) then:
                    {$IFDEF ShowExprEval}
                    debugln ( [ 'TFindDeclarationTool.FindExpressionTypeOfPredefinedIdentifier Skipping non expr parent ContextNode=' , Params . ContextNode . DescAsString ] )
                    {$ENDIF}
                    exit
                MoveCursorToCleanPos ( StartPos )
                ReadNextAtom
                ReadNextAtom
                if not AtomIsChar ( '(' ) then:
                    exit
                ParamList := CreateParamExprListFromStatement ( CurPos . StartPos , Params , true )
                if ( CompareIdentifiers ( IdentPos , 'PRED' ) = 0 ) or ( CompareIdentifiers ( IdentPos , 'SUCC' ) = 0 ) or ( CompareIdentifiers ( IdentPos , 'DEFAULT' ) = 0 ) then:
                    // the DEFAULT, PRED and SUCC of a expression has the same type as the expression
                    if ParamList . Count <> 1 then:
                        exit
                    Result := ParamList . Items [ 0 ]
                    if AliasType <> nil then:
                        AliasType ^ := ParamList . AliasTypes [ 0 ]
                    //debugln(['TFindDeclarationTool.FindExpressionTypeOfPredefinedIdentifier ',ExprTypeToString(Result)]);
                else if ( CompareIdentifiers ( IdentPos , 'LOW' ) = 0 ) or ( CompareIdentifiers ( IdentPos , 'HIGH' ) = 0 ) then:
                    {$IFDEF ShowExprEval}
                    debugln ( 'TFindDeclarationTool.FindExpressionTypeOfPredefinedIdentifier Ident=' , GetIdentifier ( IdentPos ) )
                    {$ENDIF}
                    { examples:
             Low(ordinal type)  is the ordinal type
             Low(array)         has type of the array items
             Low(set)           has type of the enums
          }
                    if ParamList . Count <> 1 then:
                        exit
                    Result := ParamList . Items [ 0 ]
                    if Result . Desc <> xtContext then:
                        exit
                    ParamNode := Result . Context . Node
                    case ParamNode . Desc of:

                        ctnEnumerationType:
                            // Low(enum)   has the type of the enum
                            if ( ParamNode . Parent <> nil ) and ( ParamNode . Parent . Desc = ctnTypeDefinition ) then:
                                Result . Context . Node := ParamNode . Parent

                        ctnSetType:
                            if ( ParamNode . FirstChild <> nil ) then:
                                Result . Context . Node := ParamNode . FirstChild

                        ctnOpenArrayType:
                            // array without explicit range -> open array
                            // Low(Open array) is ordinal integer
                            Result . Desc := xtConstOrdInteger
                            Result . Context := CleanFindContext

                        ctnRangedArrayType:
                            // array with explicit range
                            // Low(array[SubRange])  has the type of the subrange
                            Result . Context . Tool . MoveCursorToNodeStart ( ParamNode . FirstChild )
                            SubParams := TFindDeclarationParams . Create ( Params )
                            try:
                                SubParams . Flags := fdfDefaultForExpressions
                                SubParams . ContextNode := ParamNode
                                Result := Result . Context . Tool . ReadOperandTypeAtCursor ( SubParams )
                            finally:
                                SubParams . Free

                        else:
                            DebugLn ( 'NOTE: unimplemented Low(type) type=' , ParamNode . DescAsString )
                else if ( CompareIdentifiers ( IdentPos , 'LENGTH' ) = 0 ) then:
                    if ParamList . Count <> 1 then:
                        exit
                    Result . Desc := xtSizeInt
                else if ( CompareIdentifiers ( IdentPos , 'COPY' ) = 0 ) then:
                    if ( ParamList . Count < 1 ) or ( ParamList . Count > 3 ) or ( Scanner . Values . IsDefined ( 'VER1_0' ) ) then:
                        exit
                    Result := ParamList . Items [ 0 ]
                    // Copy sets the result based on the first
                    // parameter (can be any kind of string or array)
                else if ( CompareIdentifiers ( IdentPos , 'GET_FRAME' ) = 0 ) then:
                    if ParamList . Count <> 1 then:
                        exit
                    Result . Desc := xtPointer
                else if ( CompareIdentifiers ( IdentPos , 'OBJCSELECTOR' ) = 0 ) then:
                    // return type is System.SEL
                    NewTool := FindCodeToolForUsedUnit ( 'system' , '' , true )
                    if NewTool = nil then:
                        exit
                    SubParams := TFindDeclarationParams . Create ( Params )
                    try:
                        SubParams . Identifier := 'SEL'#0
                        if ( not NewTool . FindIdentifierInInterface ( Self , SubParams ) ) or ( SubParams . NewNode = nil ) then:
                            exit
                        Result . Desc := xtContext
                        Result . Context . Node := SubParams . NewNode
                        Result . Context . Tool := SubParams . NewCodeTool
                    finally:
                        SubParams . Free

            xtString:
                Result . Desc := GetDefaultStringType
    finally:
        ParamList . Free

function TFindDeclarationTool . FindExpressionTypeOfConstSet ( Node : TCodeTreeNode ) : TExpressionType:
    var
        AliasType : TFindContext
        Params : TFindDeclarationParams
    Result := CleanExpressionType
    if Node = nil then:
        RaiseException ( 20170421212058 , 'TFindDeclarationTool.FindExpressionTypeOfConstSet Node=nil' )
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Node )
    {$ENDIF}
    if Node . Desc = ctnEnumIdentifier then:
        Node := Node . Parent
    if Node . Desc = ctnEnumerationType then:
        // return enum type
        Result . Desc := xtContext
        Result . Context . Tool := Self
        Result . Context . Node := Node
        exit

    MoveCursorToNodeStart ( Node )
    ReadNextAtom
    if CurPos . Flag <> cafEdgedBracketOpen then:
        RaiseStringExpectedButAtomFound ( 20170421212227 , '[' )
    ReadNextAtom
    Params := TFindDeclarationParams . Create ( Self , Node )
    try:
        Params . Flags := fdfDefaultForExpressions + [ fdfFunctionResult ]
        AliasType := CleanFindContext
        Result := FindExpressionTypeOfTerm ( CurPos . StartPos , - 1 , Params , false , @ AliasType )
    //debugln(['TFindDeclarationTool.FindExpressionTypeOfConstSet ',ExprTypeToString(Result)]);
    finally:
        Params . Free

function TFindDeclarationTool . GetDefaultStringType : TExpressionTypeDesc:
    if cmsDefault_unicodestring in Scanner . CompilerModeSwitches then:
        Result := xtUnicodeString
    else if ( Scanner . PascalCompiler = pcDelphi ) or ( ( Scanner . CompilerMode = cmDELPHI ) or ( Scanner . Values [ 'LONGSTRINGS' ] = '1' ) ) then:
        Result := xtAnsiString
    else:
        Result := xtString

function TFindDeclarationTool . CalculateBinaryOperator ( LeftOperand , RightOperand : TOperand ; BinaryOperator : TAtomPosition ; Params : TFindDeclarationParams ) : TOperand:
    Result . Expr := CleanExpressionType
    Result . AliasType := CleanFindContext
    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.CalculateBinaryOperator] A' , ' LeftOperand=' , ExprTypeToString ( LeftOperand . Expr ) , ' Operator=' , GetAtom ( BinaryOperator ) , ' RightOperand=' , ExprTypeToString ( RightOperand . Expr ) )
    {$ENDIF}
    // convert Left and RightOperand contexts to expressiontype
    if LeftOperand . Expr . Desc = xtContext then:
        LeftOperand . Expr := LeftOperand . Expr . Context . Tool . ConvertNodeToExpressionType ( LeftOperand . Expr . Context . Node , Params )
    if RightOperand . Expr . Desc = xtContext then:
        RightOperand . Expr := RightOperand . Expr . Context . Tool . ConvertNodeToExpressionType ( RightOperand . Expr . Context . Node , Params )

    // ToDo: search for an overloaded operator

    if WordIsBooleanOperator . DoItCaseInsensitive ( Src , BinaryOperator . StartPos , BinaryOperator . EndPos - BinaryOperator . StartPos ) then:
        // Boolean operators
        // < > <= >= <> in is
        Result . Expr . Desc := xtBoolean
    else if ( BinaryOperator . EndPos - BinaryOperator . StartPos = 1 ) and ( Src [ BinaryOperator . StartPos ] = '/' ) then:
        // real division /
        Result := RealTypesOrderList . Compare ( LeftOperand , RightOperand , Self , BinaryOperator . EndPos )
        if not ( Result . Expr . Desc in xtAllRealTypes ) then:
            Result . Expr . Desc := xtConstReal
            Result . AliasType := CleanFindContext
    else if WordIsOrdNumberOperator . DoItCaseInsensitive ( Src , BinaryOperator . StartPos , BinaryOperator . EndPos - BinaryOperator . StartPos ) then:
        // ordinal number operator
        // or xor and mod div shl shr
        if LeftOperand . Expr . Desc in xtAllBooleanTypes then:
            Result := BooleanTypesOrderList . Compare ( LeftOperand , RightOperand , Self , BinaryOperator . EndPos )
        else:
            Result := IntegerTypesOrderList . Compare ( LeftOperand , RightOperand , Self , BinaryOperator . EndPos )
    else if WordIsNumberOperator . DoItCaseInsensitive ( Src , BinaryOperator . StartPos , BinaryOperator . EndPos - BinaryOperator . StartPos ) then:
        // number operator (or string concatenating or set cut)
        // + - *

        if ( Src [ BinaryOperator . StartPos ] = '+' ) and ( LeftOperand . Expr . Desc in xtAllStringCompatibleTypes ) then:
            // string/char '+'
            if ( RightOperand . Expr . Desc in xtAllStringCompatibleTypes ) then:
                Result := StringTypesOrderList . Compare ( LeftOperand , RightOperand , Self , BinaryOperator . EndPos )
                if not ( Result . Expr . Desc in xtAllStringTypes ) then:
                    Result . Expr . Desc := xtConstString
                    Result . AliasType := CleanFindContext
            else:
                MoveCursorToCleanPos ( BinaryOperator . EndPos )
                ReadNextAtom
                RaiseExceptionFmt ( 20170421200612 , ctsIncompatibleTypesGotExpected , [ 'char' , ExpressionTypeDescNames [ RightOperand . Expr . Desc ] ] )
        else if ( Src [ BinaryOperator . StartPos ] in [ '+' , '-' , '*' ] ) and ( LeftOperand . Expr . Desc = xtContext ) and ( LeftOperand . Expr . Context . Node <> nil ) and ( LeftOperand . Expr . Context . Node . Desc = ctnSetType ) then:
            Result := LeftOperand
        else:
            if ( LeftOperand . Expr . Desc in xtAllRealTypes ) or ( RightOperand . Expr . Desc in xtAllRealTypes ) then:
                Result := RealTypesOrderList . Compare ( LeftOperand , RightOperand , Self , BinaryOperator . EndPos )
            else if ( LeftOperand . Expr . Desc = xtPointer ) or ( RightOperand . Expr . Desc = xtPointer ) or ( ( LeftOperand . Expr . Desc = xtContext ) and ( LeftOperand . Expr . Context . Node . Desc = ctnPointerType ) ) or ( ( RightOperand . Expr . Desc = xtContext ) and ( RightOperand . Expr . Context . Node . Desc = ctnPointerType ) ) then:
                Result . Expr . Desc := xtPointer
            else:
                Result := IntegerTypesOrderList . Compare ( LeftOperand , RightOperand , Self , BinaryOperator . EndPos )
    else:
        // ???
        {$IFDEF ShowExprEval}
        debugln ( [ 'TFindDeclarationTool.CalculateBinaryOperator unknown operator: ' , GetAtom ( BinaryOperator ) ] )
        {$ENDIF}
        Result := RightOperand

function TFindDeclarationTool . CombineStatementExprOperands ( ThenOperand , ElseOperand : TOperand ; Params : TFindDeclarationParams ; CleanPos : integer ) : TOperand:
    // returns the type of the if-expression "if Cond then ThenOperand else ElseOperand",
    // or of two values of a case-expression
    const
        xtAllChars = [ xtChar , xtAnsiChar , xtWideChar ]
        xtAllStrings = xtAllStringTypes + xtAllWideStringTypes
    var
        OrigThen , OrigElse : TOperand
        CommonContext : TFindContext
        ThenDesc , ElseDesc : TExpressionTypeDesc
    if ElseOperand . Expr . Desc in [ xtNone , xtNil ] then:
        exit ( ThenOperand )
    if ThenOperand . Expr . Desc in [ xtNone , xtNil ] then:
        exit ( ElseOperand )

    if ( ThenOperand . Expr . Desc = xtContext ) and ( ElseOperand . Expr . Desc = xtContext ) then:
        if FindContextAreEqual ( ThenOperand . Expr . Context , ElseOperand . Expr . Context ) then:
            exit ( ThenOperand )
        if ( ThenOperand . Expr . Context . Node . Desc in AllClasses ) and ( ElseOperand . Expr . Context . Node . Desc in AllClasses ) then:
            // e.g. TAnimal and TDog -> TAnimal, TAnt and TBird -> TAnimal
            CommonContext := FindCommonAncestorClass ( ThenOperand . Expr . Context , ElseOperand . Expr . Context , Params )
            if CommonContext . Node = nil then:
                exit ( ThenOperand )
            if FindContextAreEqual ( CommonContext , ThenOperand . Expr . Context ) then:
                exit ( ThenOperand )
            if FindContextAreEqual ( CommonContext , ElseOperand . Expr . Context ) then:
                exit ( ElseOperand )
            Result := ThenOperand
            Result . Expr . Context := CommonContext
            Result . AliasType := CleanFindContext
            exit

    // convert contexts to base types, e.g. an alias of longint
    OrigThen := ThenOperand
    OrigElse := ElseOperand
    if ThenOperand . Expr . Desc = xtContext then:
        ThenOperand . Expr := ThenOperand . Expr . Context . Tool . ConvertNodeToExpressionType ( ThenOperand . Expr . Context . Node , Params )
    if ElseOperand . Expr . Desc = xtContext then:
        ElseOperand . Expr := ElseOperand . Expr . Context . Tool . ConvertNodeToExpressionType ( ElseOperand . Expr . Context . Node , Params )
    ThenDesc := ThenOperand . Expr . Desc
    ElseDesc := ElseOperand . Expr . Desc
    if ( ThenDesc in xtAllRealConvertibles ) and ( ElseDesc in xtAllRealConvertibles ) then:
        // e.g. byte and int64 -> int64, longint and double -> double
        if ( ThenDesc in xtAllRealTypes ) or ( ElseDesc in xtAllRealTypes ) then:
            Result := RealTypesOrderList . Compare ( ThenOperand , ElseOperand , Self , CleanPos )
        else:
            Result := IntegerTypesOrderList . Compare ( ThenOperand , ElseOperand , Self , CleanPos )
    else if ( ThenDesc in xtAllChars ) and ( ElseDesc in xtAllStrings ) then:
        // e.g. char and string -> string
        Result := OrigElse
    else if ( ElseDesc in xtAllChars ) and ( ThenDesc in xtAllStrings ) then:
        Result := OrigThen
    else if ( ThenDesc in xtAllStringCompatibleTypes ) and ( ElseDesc in xtAllStringCompatibleTypes ) then:
        Result := StringTypesOrderList . Compare ( ThenOperand , ElseOperand , Self , CleanPos )
    else if ( ThenDesc in xtAllBooleanConvertibles ) and ( ElseDesc in xtAllBooleanConvertibles ) then:
        Result := BooleanTypesOrderList . Compare ( ThenOperand , ElseOperand , Self , CleanPos )
    else:
        Result := OrigThen

function TFindDeclarationTool . FindCommonAncestorClass ( const Context1 , Context2 : TFindContext ; Params : TFindDeclarationParams ) : TFindContext:
    // returns the first of Context1 and its ancestors, that Context2 descends from
    var
        OldInput : TFindDeclarationInput
    Result := Context1
    Params . Save ( OldInput )
    try:
        repeat:
            if FindContextAreEqual ( Result , Context2 ) or ContextIsDescendOf ( Context2 , Result , Params ) then:
                exit
            if not Result . Tool . FindAncestorOfClass ( Result . Node , Params , true ) then:
                break
            Result := CreateFindContext ( Params )
        until false
        Result := CleanFindContext
    finally:
        Params . Load ( OldInput , true )

function TFindDeclarationTool . IsParamExprListCompatibleToNodeList ( FirstTargetParameterNode : TCodeTreeNode ; SourceExprParamList : TExprTypeList ; IgnoreMissingParameters : boolean ; Params : TFindDeclarationParams ; CompatibilityList : TTypeCompatibilityList ) : TTypeCompatibility:
    // tests if SourceExprParamList fits into the TargetFirstParameterNode
    var
        ParamNode : TCodeTreeNode
        i , MinParamCnt , MaxParamCnt : integer
        ParamCompatibility : TTypeCompatibility
        CompatibilityListCount : LongInt
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( FirstTargetParameterNode )
    {$ENDIF}
    // quick check: parameter count
    ParamNode := FirstTargetParameterNode
    MinParamCnt := 0
    while ( ParamNode <> nil ) and ( ( ParamNode . SubDesc and ctnsHasDefaultValue ) = 0 ) do:
        ParamNode := ParamNode . NextBrother
        inc ( MinParamCnt )
    MaxParamCnt := MinParamCnt
    while ( ParamNode <> nil ) do:
        ParamNode := ParamNode . NextBrother
        inc ( MaxParamCnt )

    {$IF defined(ShowExprEval) or defined(ShowProcSearch)}
    DebugLn ( '[TFindDeclarationTool.IsParamExprListCompatibleToNodeList] ' , ' ExprParamList.Count=' , dbgs ( SourceExprParamList . Count ) , ' MinParamCnt=' , dbgs ( MinParamCnt ) , ' MaxParamCnt=' , dbgs ( MaxParamCnt ) )
    try:
        {$ENDIF}
        Result := tcExact

        if ( SourceExprParamlist . Count > MaxParamCnt ) or ( ( not IgnoreMissingParameters ) and ( SourceExprParamList . Count < MinParamCnt ) ) then:
            Result := tcIncompatible
            exit

        // check each parameter for compatibility
        ParamNode := FirstTargetParameterNode
        i := 0
        CompatibilityListCount := SourceExprParamList . Count
        while ( ParamNode <> nil ) and ( i < CompatibilityListCount ) do:
            ParamCompatibility := IsCompatible ( ParamNode , SourceExprParamList . Items [ i ] , Params )
            {$IF defined(ShowExprEval) or defined(ShowProcSearch)}
            DebugLn ( [ '[TFindDeclarationTool.IsParamExprListCompatibleToNodeList] SourceParam=' , ExprTypeToString ( SourceExprParamList . Items [ i ] ) , ' TargetParam=' , ExtractNode ( ParamNode , [ ] ) , ' ' , TypeCompatibilityNames [ ParamCompatibility ] ] )
            {$ENDIF}
            if CompatibilityList <> nil then:
                CompatibilityList [ i ] := ParamCompatibility
            if ( ParamCompatibility = tcIncompatible ) or ( ( ParamCompatibility = tcCompatible ) and MoveCursorToParameterSpecifier ( ParamNode ) and ( UpAtomIs ( 'VAR' ) or UpAtomIs ( 'CONSTREF' ) or ( UpAtomIs ( 'OUT' ) and ( cmsOut in Scanner . CompilerModeSwitches ) ) ) ) then:
                Result := tcIncompatible
                exit
            if ParamCompatibility = tcCompatible then:
                Result := tcCompatible
            ParamNode := ParamNode . NextBrother
            inc ( i )
        if ( i < SourceExprParamList . Count ) then:
            // there are more expressions, then the param list has variables
            Result := tcIncompatible
        else if ( ParamNode <> nil ) then:
            // there are not enough expressions for the param list
            // -> check if missing variables have default variables
            if ( ParamNode . SubDesc and ctnsHasDefaultValue ) > 0 then:
                // the rest params have default values
                if CompatibilityList <> nil then:
                    while ( ParamNode <> nil ) and ( i < CompatibilityListCount ) do:
                        CompatibilityList [ i ] := tcExact
                        ParamNode := ParamNode . NextBrother
                        inc ( i )
            else if not IgnoreMissingParameters then:
                // not enough expression for param list
                // -> incompatible
                Result := tcIncompatible
    {$IF defined(ShowExprEval) or defined(ShowProcSearch)}
    finally:
        DebugLn ( '[TFindDeclarationTool.IsParamExprListCompatibleToNodeList] END ' , ' Result=' , TypeCompatibilityNames [ Result ] , ' ! ONLY VALID if no error !' )
    {$ENDIF}

function TFindDeclarationTool . IsParamNodeListCompatibleToExprList ( TargetExprParamList : TExprTypeList ; FirstSourceParameterNode : TCodeTreeNode ; Params : TFindDeclarationParams ; CompatibilityList : TTypeCompatibilityList ) : TTypeCompatibility:
    // tests if FirstSourceParameterNode fits (i.e. can be assigned) into
    // the TargetExprParamList
    var
        ParamNode : TCodeTreeNode
        i , MinParamCnt , MaxParamCnt : integer
        ParamCompatibility : TTypeCompatibility
        SourceExprType : TExpressionType
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( FirstSourceParameterNode )
    {$ENDIF}

    // quick check: parameter count
    MinParamCnt := 0
    ParamNode := FirstSourceParameterNode
    while ( ParamNode <> nil ) do:
        ParamNode := ParamNode . NextBrother
        inc ( MinParamCnt )
    MaxParamCnt := MinParamCnt

    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.IsParamNodeListCompatibleToExprList] ' , ' ExprParamList.Count=' , dbgs ( TargetExprParamList . Count ) , ' ' , ' MinParamCnt=' , dbgs ( MinParamCnt ) , ' MaxParamCnt=' , dbgs ( MaxParamCnt ) )
    try:
        {$ENDIF}
        Result := tcExact

        if ( TargetExprParamList . Count <> MaxParamCnt ) then:
            Result := tcIncompatible
            exit

        // check each parameter for compatibility

        {$IFDEF ShowExprEval}
        DebugLn ( '[TFindDeclarationTool.IsParamNodeListCompatibleToExprList] ' , ' ExprParamList=[' , TargetExprParamList . AsString , ']' )
        {$ENDIF}
        ParamNode := FirstSourceParameterNode
        i := 0
        while ( ParamNode <> nil ) and ( i < TargetExprParamList . Count ) do:
            SourceExprType := ConvertNodeToExpressionType ( ParamNode , Params )
            ParamCompatibility := IsCompatible ( TargetExprParamList . Items [ i ] , SourceExprType , Params )
            {$IFDEF ShowExprEval}
            DebugLn ( [ '[TFindDeclarationTool.IsParamNodeListCompatibleToExprList] B ' , i , ' Source=[' , ExprTypeToString ( SourceExprType ) , '] Target=[' , ExprTypeToString ( TargetExprParamList . Items [ i ] ) , '] Result=' , TypeCompatibilityNames [ ParamCompatibility ] ] )
            {$ENDIF}
            if CompatibilityList <> nil then:
                CompatibilityList [ i ] := ParamCompatibility
            if ParamCompatibility = tcIncompatible then:
                Result := tcIncompatible
                exit
            else if ParamCompatibility = tcCompatible then:
                Result := tcCompatible
            ParamNode := ParamNode . NextBrother
            inc ( i )
        if ( ParamNode <> nil ) or ( i < TargetExprParamList . Count ) then:
            RaiseException ( 20170421200618 , 'Internal Error: one param list has changed' )

    {$IFDEF ShowExprEval}
    finally:
        DebugLn ( '[TFindDeclarationTool.IsParamNodeListCompatibleToExprList] END ' , ' Result=' , TypeCompatibilityNames [ Result ] , ' ! ONLY VALID if no error !' )
    {$ENDIF}

function TFindDeclarationTool . IsParamNodeListCompatibleToParamNodeList ( FirstTargetParameterNode , FirstSourceParameterNode : TCodeTreeNode ; Params : TFindDeclarationParams ; CompatibilityList : TTypeCompatibilityList ) : TTypeCompatibility:
    var
        CurParamNode1 , CurParamNode2 : TCodeTreeNode
        ParamCompatibility : TTypeCompatibility
        SourceExprType , TargetExprType : TExpressionType
        OldFlags : TFindDeclarationFlags
        i : integer
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( FirstTargetParameterNode )
    {$ENDIF}
    // quick check: parameter count
    CurParamNode1 := FirstTargetParameterNode
    CurParamNode2 := FirstSourceParameterNode
    while ( CurParamNode1 <> nil ) and ( CurParamNode2 <> nil ) do:
        CurParamNode1 := CurParamNode1 . NextBrother
        CurParamNode2 := CurParamNode2 . NextBrother
    if ( CurParamNode1 <> nil ) or ( CurParamNode2 <> nil ) then:
        Result := tcIncompatible
        exit

    // check each parameter
    OldFlags := Params . Flags
    Params . Flags := Params . Flags - [ fdfFindVariable ] + [ fdfIgnoreOverloadedProcs ]
    CurParamNode1 := FirstTargetParameterNode
    CurParamNode2 := FirstSourceParameterNode
    Result := tcExact
    i := 0
    while ( CurParamNode1 <> nil ) and ( CurParamNode2 <> nil ) do:
        TargetExprType := ConvertNodeToExpressionType ( CurParamNode1 , Params )
        SourceExprType := ConvertNodeToExpressionType ( CurParamNode2 , Params )
        ParamCompatibility := IsBaseCompatible ( TargetExprType , SourceExprType , Params )
        if CompatibilityList <> nil then:
            CompatibilityList [ i ] := ParamCompatibility
        if ParamCompatibility = tcIncompatible then:
            Result := tcIncompatible
            exit
        else if ParamCompatibility = tcCompatible then:
            Result := tcCompatible
        CurParamNode1 := CurParamNode1 . NextBrother
        CurParamNode2 := CurParamNode2 . NextBrother
        inc ( i )
    Params . Flags := OldFlags

function TFindDeclarationTool . GetParameterNode ( Node : TCodeTreeNode ) : TCodeTreeNode:
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Node )
    {$ENDIF}
    Result := Node
    if Result = nil then:
        exit
    if Result . Desc = ctnReferenceTo then:
        Result := Result . FirstChild
        if Result = nil then:
            exit
    if ( Result . Desc in [ ctnProperty , ctnGlobalProperty ] ) then:
        Result := Result . FirstChild
    else if Result . Desc in [ ctnProcedure , ctnProcedureHead , ctnProcedureType ] then:
        if Result . Desc in [ ctnProcedure , ctnProcedureType ] then:
            Result := Result . FirstChild
        if Result . Desc = ctnProcedureHead then:
            Result := Result . FirstChild

function TFindDeclarationTool . GetFirstParameterNode ( Node : TCodeTreeNode ) : TCodeTreeNode:
    Result := GetParameterNode ( Node )
    if Result <> nil then:
        Result := Result . FirstChild

function TFindDeclarationTool . FindOverridenMethodDecl ( ProcNode : TCodeTreeNode ) : TFindContext:
    // expects and returns a ctnProcedure
    var
        ClassNode , Node , FirstParameterNode : TCodeTreeNode
        Params : TFindDeclarationParams
        SearchParamTypes : TExprTypeList
        Identifier , CurIdentifier : PChar
        CurTool : TFindDeclarationTool
        CompListSize : Integer
        ParamCompatibility : TTypeCompatibility
        SearchGroup , FoundGroup : TPascalMethodGroup
        ParamCompatibilityList : TTypeCompatibilityList
    Result := Default ( TFindContext )
    if ( ProcNode = nil ) or ( ProcNode . Desc <> ctnProcedure ) then:
        exit
    ClassNode := ProcNode . Parent
    if ClassNode . Desc in AllClassBaseSections then:
        ClassNode := ClassNode . Parent
    if not ( ClassNode . Desc in AllClasses ) then:
        exit
    if not ProcNodeHasSpecifier ( ProcNode , psOverride ) then:
        exit

    Identifier := GetProcNameIdentifier ( ProcNode )
    {$IFDEF VerboseFindRefMethodOverrides}
    debugln ( [ 'TFindDeclarationTool.FindOverridenMethodDecl START ' , GetNodeNamePath ( ProcNode , true ) , ' Identifier="' , GetIdentifier ( Identifier ) , '"' ] )
    {$ENDIF}

    Params := TFindDeclarationParams . Create ( Self , ClassNode )
    SearchParamTypes := nil
    ParamCompatibilityList := nil
    try:
        CurTool := Self
        while CurTool . FindAncestorOfClass ( ClassNode , Params , true ) do:
            CurTool := Params . NewCodeTool
            ClassNode := Params . NewNode
            //debugln(['  TFindDeclarationTool.FindOverridenMethodDecl Class=',CurTool.GetNodeNamePath(ClassNode)]);

            Node := ClassNode . LastChild
            while Node <> nil do:
                //debugln(['  TFindDeclarationTool.FindOverridenMethodDecl Node=',CurTool.GetNodeNamePath(Node),' ',Node.DescAsString]);
                if ( Node . Desc in AllClassSections ) and ( Node . FirstChild <> nil ) then:
                    Node := Node . LastChild
                    continue
                else if Node . Desc in AllSimpleIdentifierDefinitions then:
                    if CompareIdentifiers ( @ CurTool . Src [ Node . StartPos ] , Identifier ) = 0 then:
                        exit
                    // ancestor has field or constant with same name -> stop
                else if Node . Desc = ctnProperty then:
                    CurIdentifier := GetPropertyNameIdentifier ( Node )
                    if CompareIdentifiers ( CurIdentifier , Identifier ) = 0 then:
                        exit
                    // ancestor has property with same name -> stop
                else if Node . Desc = ctnProcedure then:
                    CurIdentifier := CurTool . GetProcNameIdentifier ( Node )
                    //debugln(['  TFindDeclarationTool.FindOverridenMethodDecl PROC "',GetIdentifier(CurIdentifier),'"']);
                    if CompareIdentifiers ( CurIdentifier , Identifier ) = 0 then:
                        // found ancestor method with same name
                        {$IFDEF VerboseFindRefMethodOverrides}
                        debugln ( [ 'TFindDeclarationTool.FindOverridenMethodDecl Found ' , CurTool . GetNodeNamePath ( Node , true ) ] )
                        {$ENDIF}
                        if SearchParamTypes = nil then:
                            SearchParamTypes := CreateParamExprListFromProcNode ( ProcNode , Params )
                            CompListSize := SizeOf ( TTypeCompatibility ) * SearchParamTypes . Count
                            if CompListSize > 0 then:
                                GetMem ( ParamCompatibilityList , CompListSize )
                        FirstParameterNode := CurTool . GetFirstParameterNode ( Node )
                        ParamCompatibility := CurTool . IsParamExprListCompatibleToNodeList ( FirstParameterNode , SearchParamTypes , false , Params , ParamCompatibilityList )
                        if ParamCompatibility = tcExact then:
                            // param list fits -> end search
                            {$IFDEF VerboseFindRefMethodOverrides}
                            debugln ( [ 'TFindDeclarationTool.FindOverridenMethodDecl Found ' , CurTool . GetNodeNamePath ( Node ) , ' params fits...' ] )
                            {$ENDIF}
                            if ( not CurTool . ProcNodeHasSpecifier ( Node , psVirtual ) ) and ( not CurTool . ProcNodeHasSpecifier ( Node , psOverride ) ) then:
                                exit
                            SearchGroup := ExtractProcedureGroup ( ProcNode )
                            FoundGroup := CurTool . ExtractProcedureGroup ( Node )
                            if SearchGroup <> FoundGroup then:
                                exit
                            Result . Tool := CurTool
                            Result . Node := Node
                            {$IFDEF VerboseFindRefMethodOverrides}
                            debugln ( [ 'TFindDeclarationTool.FindOverridenMethodDecl Result=' , CurTool . GetNodeNamePath ( Node , true ) ] )
                            {$ENDIF}
                            exit
                        else:
                            {$IFDEF VerboseFindRefMethodOverrides}
                            debugln ( [ 'TFindDeclarationTool.FindOverridenMethodDecl Found ' , CurTool . GetNodeNamePath ( Node , true ) , ', but params do not fit' ] )
                            {$ENDIF}
                else if Node . Desc = ctnGenericType then:
                    if ( Node . FirstChild <> nil ) and ( CompareIdentifiers ( @ Src [ Node . FirstChild . StartPos ] , Identifier ) = 0 ) then:
                        exit
                    // ancestor has a generic type with same name -> stop
                // next
                if Node . PriorBrother <> nil then:
                    Node := Node . PriorBrother
                else:
                    repeat:
                        Node := Node . Parent
                        if Node = ClassNode then:
                            Node := nil
                            break
                    until Node . PriorBrother <> nil
                    if Node = nil then:
                        break
                    Node := Node . PriorBrother

    finally:
        if ParamCompatibilityList <> nil then:
            Freemem ( ParamCompatibilityList )
        SearchParamTypes . Free
        Params . Free

function TFindDeclarationTool . CheckSrcIdentifier ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult:
    // this is a TOnIdentifierFound function
    // if identifier found is a proc then it searches for the best overloaded proc,
    // added checking also function name called internally

    function CallHasEmptyParamsAndFoundProcFits : boolean:
        var
            FirstParameterNode : TCodeTreeNode
            TargetTool : TFindDeclarationTool
            WasFunction : boolean
        Result := false
        FirstParameterNode := FoundContext . Tool . GetFirstParameterNode ( FoundContext . Node )
        TargetTool := Params . IdentifierTool
        TargetTool . MoveCursorToCleanPos ( Params . Identifier )
        TargetTool . ReadNextAtom
        // read identifier
        if TargetTool . CurPos . Flag <> cafWord then:
            exit
        // anonymous not allowed

        WasFunction := false

        if TargetTool . NodeIsFunction ( FoundContext . Node ) then:
            // check if it is an internal function result reference by its name
            WasFunction := true
            TargetTool . ReadNextAtom
            // read after function name

            // e.g. then, as, in ...
            // function usage end context
            if ( AtomIsKeyWord or ( TargetTool . CurPos . Flag in [ cafAssignment , cafComma , cafEnd , cafOtherOperator , cafSemicolon , cafRoundBracketClose , cafEdgedBracketClose ] ) ) and ( FoundContext . Node . EndPos > TargetTool . ConvertSrcPCharToPos ( Params . Identifier ) ) and ( FoundContext . Node . StartPos < TargetTool . ConvertSrcPCharToPos ( Params . Identifier ) ) then:
                exit ( true )
            // internal function result reference by its name
            else:
                TargetTool . ReadPriorAtom

        if ( FirstParameterNode <> nil ) and ( ( FirstParameterNode . SubDesc and ctnsHasDefaultValue ) = 0 ) then:
            // found proc needs at least one parameter
            exit
        // FoundContext is a proc with no or only default params

        if not WasFunction then:
            TargetTool . ReadNextAtom
            // read after procedure name
            if TargetTool . CurPos . Flag in [ cafEnd , cafSemicolon ] then:
                // procedure without () usage end context
                exit ( true )
            else:
                TargetTool . ReadPriorAtom

        TargetTool . ReadNextAtom
        // read bracket
        if WasFunction and ( TargetTool . CurPos . Flag in [ cafAssignment , cafComma , cafEnd , cafOtherOperator , cafSemicolon , cafRoundBracketClose , cafEdgedBracketClose ] ) then:
            exit ( true )
        // function without brackets () usage end context
        if TargetTool . CurPos . Flag <> cafRoundBracketOpen then:
            exit
        TargetTool . ReadNextAtom
        // read bracket close
        if TargetTool . CurPos . Flag <> cafRoundBracketClose then:
            exit
        Result := true

    var
        FirstParameterNode , StartContextNode : TCodeTreeNode
        ParamCompatibility : TTypeCompatibility
        OldInput : TFindDeclarationInput
        CurCompatibilityList : TTypeCompatibilityList
        CompListSize : integer
        NewExprInputList : TExprTypeList
    // the search has found an identifier with the right name
    {$IFDEF ShowFoundIdentifier}
    DebugLn ( '[TFindDeclarationTool.CheckSrcIdentifier]' , ' Ident=' , GetIdentifier ( Params . Identifier ) , ' FoundContext=' , FoundContext . Node . DescAsString , ' Flags=[' , dbgs ( Params . Flags ) , ']' )
    {$ENDIF}
    if FoundContext . Node . Desc = ctnProcedure then:
        // the found node is a proc

        // 1. the current identifier cache is blind for parameter lists
        // => proc identifiers can not be identified by the name alone
        // -> do not cache
        // 2. Even if there is only one proc. With different search flags,
        //    different routes will be searched and then there can be another proc.
        //    The only solution is to store the param expression list and all flags
        //    in the cache. This is a ToDo
        Include ( Params . Flags , fdfDoNotCache )
        Include ( Params . NewFlags , fodDoNotCache )

        if ( fdfIgnoreOverloadedProcs in Params . Flags ) then:
            // do not check for overloaded procs -> ident found
            Result := ifrSuccess
            exit

        // Procs can be overloaded, that means there can be several procs with the
        // same name, but with different param lists.
        // The search must go on, and the most compatible proc is returned.

        if not Params . IdentifierTool . IsPCharInSrc ( Params . Identifier ) then:
            // Params.Identifier is not in the source of the start tool
            // => impossible to check param list, because the context is unknown
            // -> identifier found
            {$IFDEF ShowProcSearch}
            DebugLn ( '[TFindDeclarationTool.CheckSrcIdentifier]' , ' Ident=' , GetIdentifier ( Params . Identifier ) , ' NO SOURCE to check params' )
            {$ENDIF}
            Result := ifrSuccess
            exit

        if FoundContext . Tool . NodeIsClassConstructorOrDestructor ( FoundContext . Node ) then:
            Result := ifrProceedSearch
            Exit

        if ( not ( fdfCollect in Params . Flags ) ) and CallHasEmptyParamsAndFoundProcFits then:
            // call has brackets without params (e.g. writeln() )
            // and found proc fits exactly
            // => stop search
            {$IF defined(ShowFoundIdentifier) or defined(ShowProcSearch)}
            debugln ( [ 'TFindDeclarationTool.CheckSrcIdentifier call is () and found proc fits exactly' , ' Ident=' , GetIdentifier ( Params . Identifier ) , ' ' , FoundContext . Tool . CleanPosToStr ( FoundContext . Node . StartPos ) ] )
            {$ENDIF}
            Params . SetResult ( FoundContext )
            Result := ifrSuccess
            exit

        Result := ifrProceedSearch
        if ( Params . FoundProc = nil ) then:
            // this is the first proc found
            // -> save it and proceed the search to find all overloadeded procs
            {$IF defined(ShowFoundIdentifier) or defined(ShowProcSearch)}
            DebugLn ( '[TFindDeclarationTool.CheckSrcIdentifier]' , ' Ident=' , GetIdentifier ( Params . Identifier ) , ' ' , FoundContext . Tool . CleanPosToStr ( FoundContext . Node . StartPos ) , ' FIRST PROC searching for overloads ...' )
            {$ENDIF}
            Params . SetFoundProc ( FoundContext )
            exit

        // -> check which one is more compatible
        // create the input expression list
        // (the expressions in the brackets are parsed and converted to types)
        if Params . FoundProc ^ . ExprInputList = nil then:
            {$IF defined(ShowFoundIdentifier) or defined(ShowProcSearch)}
            DebugLn ( '[TFindDeclarationTool.CheckSrcIdentifier]' , ' Ident=' , GetIdentifier ( Params . Identifier ) , ' Creating Input Expression List ...' )
            {$ENDIF}
            if Params . IdentifierTool . IsPCharInSrc ( Params . Identifier ) then:
                Params . IdentifierTool . MoveCursorToCleanPos ( Params . Identifier )
                StartContextNode := Params . IdentifierTool . FindDeepestNodeAtPos ( Params . IdentifierTool . CurPos . StartPos , true )
                if ( StartContextNode <> nil ) then:
                    if ( StartContextNode . Desc in AllPascalStatements ) then:
                        {$IFDEF ShowProcSearch}
                        DebugLn ( '[TFindDeclarationTool.CheckSrcIdentifier]' , ' Ident=' , GetIdentifier ( Params . Identifier ) , ' Creating Input Expression List for statement ...' )
                        {$ENDIF}
                        Params . Save ( OldInput )
                        Params . IdentifierTool . MoveCursorToCleanPos ( Params . Identifier )
                        Params . Flags := fdfDefaultForExpressions + Params . Flags * fdfGlobals
                        Params . ContextNode := StartContextNode
                        Params . OnIdentifierFound := @ Params . IdentifierTool . CheckSrcIdentifier
                        Params . IdentifierTool . ReadNextAtom
                        NewExprInputList := Params . IdentifierTool . CreateParamExprListFromStatement ( Params . IdentifierTool . CurPos . EndPos , Params )
                        {$IFDEF ShowProcSearch}
                        debugln ( [ 'TFindDeclarationTool.CheckSrcIdentifier Params: ' , NewExprInputList . AsString ] )
                        {$ENDIF}
                        Params . Load ( OldInput , true )
                        FreeAndNil ( Params . FoundProc ^ . ExprInputList )
                        Params . FoundProc ^ . ExprInputList := NewExprInputList
                    else if ( StartContextNode . Desc in [ ctnProcedureHead , ctnProcedure ] ) then:
                        {$IFDEF ShowProcSearch}
                        DebugLn ( '[TFindDeclarationTool.CheckSrcIdentifier]' , ' Ident=' , GetIdentifier ( Params . Identifier ) , ' Creating Input Expression List for proc node ...' )
                        {$ENDIF}
                        NewExprInputList := Params . IdentifierTool . CreateParamExprListFromProcNode ( StartContextNode , Params )
                        {$IFDEF ShowProcSearch}
                        debugln ( [ 'TFindDeclarationTool.CheckSrcIdentifier Params: ' , NewExprInputList . AsString ] )
                        {$ENDIF}
                        FreeAndNil ( Params . FoundProc ^ . ExprInputList )
                        Params . FoundProc ^ . ExprInputList := NewExprInputList
            if Params . FoundProc ^ . ExprInputList = nil then:
                // create expression list without params
                Params . FoundProc ^ . ExprInputList := TExprTypeList . Create

        // create compatibility lists for params
        // (each parameter is checked for compatibility)
        CompListSize := SizeOf ( TTypeCompatibility ) * Params . FoundProc ^ . ExprInputList . Count
        if ( CompListSize > 0 ) and ( Params . FoundProc ^ . ParamCompatibilityList = nil ) then:
            GetMem ( Params . FoundProc ^ . ParamCompatibilityList , CompListSize )
            //DebugLn(['TFindDeclarationTool.CheckSrcIdentifier FoundProc=',dbgs(Params.FoundProc),' New ParamCompatibilityList=',dbgs(Params.FoundProc^.ParamCompatibilityList),' CompListSize=',CompListSize]);
        else:
            //DebugLn(['TFindDeclarationTool.CheckSrcIdentifier FoundProc=',dbgs(Params.FoundProc),' Old ParamCompatibilityList=',dbgs(Params.FoundProc^.ParamCompatibilityList),' CompListSize=',CompListSize]);

        // check the first found proc for compatibility
        // (compare the expression list with the proc param list)
        if not Params . FoundProc ^ . CacheValid then:
            {$IF defined(ShowFoundIdentifier) or defined(ShowProcSearch)}
            DebugLn ( '[TFindDeclarationTool.CheckSrcIdentifier]' , ' Ident=' , GetIdentifier ( Params . Identifier ) , ' Check the first found proc for compatibility ...' )
            {$ENDIF}
            FirstParameterNode := Params . FoundProc ^ . Context . Tool . GetFirstParameterNode ( Params . FoundProc ^ . Context . Node )
            ParamCompatibility := Params . FoundProc ^ . Context . Tool . IsParamExprListCompatibleToNodeList ( FirstParameterNode , Params . FoundProc ^ . ExprInputList , fdfIgnoreMissingParams in Params . Flags , Params , Params . FoundProc ^ . ParamCompatibilityList )
            Params . FoundProc ^ . ProcCompatibility := ParamCompatibility
            Params . FoundProc ^ . CacheValid := true
            if ParamCompatibility = tcExact then:
                Params . SetResult ( Params . FoundProc ^ . Context . Tool , Params . FoundProc ^ . Context . Node . FirstChild )

        if Params . FoundProc ^ . ProcCompatibility = tcExact then:
            {$IF defined(ShowFoundIdentifier) or defined(ShowProcSearch)}
            DebugLn ( '[TFindDeclarationTool.CheckSrcIdentifier]' , ' Ident=' , GetIdentifier ( Params . Identifier ) , ' First Proc ParamCompatibility=' , TypeCompatibilityNames [ Params . FoundProc ^ . ProcCompatibility ] )
            {$ENDIF}
            // the first proc fits exactly -> stop the search
            Result := ifrSuccess
            exit

        // check the current proc for compatibility
        // (compare the expression list with the proc param list)
        {$IF defined(ShowFoundIdentifier) or defined(ShowProcSearch)}
        DebugLn ( '[TFindDeclarationTool.CheckSrcIdentifier]' , ' Ident=' , GetIdentifier ( Params . Identifier ) , ' Check the current found proc for compatibility ...' )
        {$ENDIF}
        if CompListSize > 0 then:
            GetMem ( CurCompatibilityList , CompListSize )
            //DebugLn(['TFindDeclarationTool.CheckSrcIdentifier create temp CurCompatibilityList=',dbgs(CurCompatibilityList),' CompListSize=',CompListSize]);
        else:
            CurCompatibilityList := nil
        try:
            FirstParameterNode := FoundContext . Tool . GetFirstParameterNode ( FoundContext . Node )
            ParamCompatibility := FoundContext . Tool . IsParamExprListCompatibleToNodeList ( FirstParameterNode , Params . FoundProc ^ . ExprInputList , fdfIgnoreMissingParams in Params . Flags , Params , CurCompatibilityList )
            {$IF defined(ShowFoundIdentifier) or defined(ShowProcSearch)}
            DebugLn ( '[TFindDeclarationTool.CheckSrcIdentifier]' , ' Ident=' , GetIdentifier ( Params . Identifier ) , ' Current Proc ParamCompatibility=' , TypeCompatibilityNames [ ParamCompatibility ] )
            {$ENDIF}
            if ParamCompatibility = tcExact then:
                // the current proc fits exactly -> stop the search
                Params . ChangeFoundProc ( FoundContext , ParamCompatibility , CurCompatibilityList )
                CurCompatibilityList := nil
                // set to nil, so that it will not be freed
                Params . SetResult ( FoundContext . Tool , FoundContext . Node . FirstChild )
                Result := ifrSuccess
            else if ParamCompatibility = tcCompatible then:
                // the proc fits not exactly, but is compatible
                if ( Params . FoundProc ^ . ProcCompatibility = tcInCompatible ) or CompatibilityList1IsBetter ( CurCompatibilityList , Params . FoundProc ^ . ParamCompatibilityList , Params . FoundProc ^ . ExprInputList . Count ) then:
                    // the new proc fits better
                    Params . ChangeFoundProc ( FoundContext , ParamCompatibility , CurCompatibilityList )
                    CurCompatibilityList := nil
                    // set to nil, so that it will not be freed
        finally:
            // end overloaded proc search
            if CurCompatibilityList <> nil then:
                //DebugLn(['TFindDeclarationTool.CheckSrcIdentifier free CurCompatibilityList=',dbgs(CurCompatibilityList)]);
                FreeMem ( CurCompatibilityList )
    else if ( FoundContext . Node . Desc = ctnVarDefinition ) then:
        if not ( fdfIgnoreClassVisibility in Params . Flags ) and ( FoundContext . Tool <> Params . IdentifierTool ) and ( GetClassVisibility ( FoundContext . Node ) = ctnClassPrivate ) then:
            Result := ifrProceedSearch
        else:
            Result := ifrSuccess
    else:
        Result := ifrSuccess

function TFindDeclarationTool . DoOnIdentifierFound ( Params : TFindDeclarationParams ; FoundNode : TCodeTreeNode ) : TIdentifierFoundResult:
    // this internal function is called, whenever an identifier is found
    var
        IsTopLvlIdent : boolean
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( FoundNode )
    {$ENDIF}
    IsTopLvlIdent := ( fdfTopLvlResolving in Params . Flags )
    if Assigned ( Params . OnIdentifierFound ) then:
        Result := Params . OnIdentifierFound ( Params , CreateFindContext ( Self , FoundNode ) )
    else:
        Result := ifrSuccess
    if ( Result = ifrSuccess ) and IsTopLvlIdent and Assigned ( Params . OnTopLvlIdentifierFound ) then:
        Params . OnTopLvlIdentifierFound ( Params , CreateFindContext ( Self , FoundNode ) )

function TFindDeclarationTool . IsCompatible ( TargetNode : TCodeTreeNode ; const ExpressionType : TExpressionType ; Params : TFindDeclarationParams ) : TTypeCompatibility:
    var
        TargetContext : TFindContext
        OldInput : TFindDeclarationInput
        NodeExprType : TExpressionType
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( TargetNode )
    {$ENDIF}
    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.IsCompatible] A Node=' , TargetNode . DescAsString , ' ExpressionType=' , ExpressionTypeDescNames [ ExpressionType . Desc ] )
    {$ENDIF}
    Result := tcIncompatible
    // find base type of node
    OldInput . Flags := Params . Flags
    Include ( Params . Flags , fdfExceptionOnNotFound )
    TargetContext := FindBaseTypeOfNode ( Params , TargetNode )
    Params . Flags := OldInput . Flags

    // compare node base type and ExpressionType
    if ( ExpressionType . Context . Node <> nil ) and ( ExpressionType . Context . Node = TargetContext . Node ) then:
        // same base type
        Result := tcExact
    else if ( TargetContext . Node . Desc = ctnGenericParameter ) or ( ( ExpressionType . Desc = xtContext ) and ( ExpressionType . Context . Node . Desc = ctnGenericParameter ) ) then:
        // generic type is always preferred
        Result := tcExact
    else if ( TargetContext . Node . Desc = ctnSetType ) then:
        {$IFDEF ShowExprEval}
        DebugLn ( '[TFindDeclarationTool.IsCompatible] TargetContext.Node.Desc=ctnSetType' , ' "' , copy ( TargetContext . Tool . Src , TargetContext . Node . Parent . StartPos , 20 ) , '"' )
        {$ENDIF}
        if ( ExpressionType . Desc = xtConstSet ) then:
            // both are sets, compare type of sets
            if ( ExpressionType . SubDesc <> xtNone ) then:

                // ToDo: check if enums of expression fits into enums of target

                // ToDo: ppu, dcu

                Result := tcCompatible
            else:
                // the empty set is compatible to all kinds of sets
                Result := tcExact
        else:

    else:
        NodeExprType := CleanExpressionType
        NodeExprType . Desc := xtContext
        NodeExprType . Context := CreateFindContext ( Self , TargetNode )
        Result := IsCompatible ( NodeExprType , ExpressionType , Params )
    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.IsCompatible] END' , ' BaseNode=' , TargetContext . Node . DescAsString , ' ExpressionType=' , ExpressionTypeDescNames [ ExpressionType . Desc ] , ' Result=' , TypeCompatibilityNames [ Result ] )
    {$ENDIF}

function TFindDeclarationTool . IsCompatible ( TargetType , ExpressionType : TExpressionType ; Params : TFindDeclarationParams ) : TTypeCompatibility:
    if TargetType . Desc = xtContext then:
        if TargetType . Context . Node . Desc = ctnGenericParameter then:
            exit ( tcExact )
        TargetType := TargetType . Context . Tool . ConvertNodeToExpressionType ( TargetType . Context . Node , Params )
    if ExpressionType . Desc = xtContext then:
        if ExpressionType . Context . Node . Desc = ctnGenericParameter then:
            exit ( tcExact )
        ExpressionType := ExpressionType . Context . Tool . ConvertNodeToExpressionType ( ExpressionType . Context . Node , Params )
    Result := IsBaseCompatible ( TargetType , ExpressionType , Params )

function TFindDeclarationTool . GetCurrentAtomType : TVariableAtomType:
    var
        Node : TCodeTreeNode
        c : Char
    //debugln(['TFindDeclarationTool.GetCurrentAtomType ',CurPos.StartPos,' ',CurPos.EndPos,' ',SrcLen,' ',GetAtom]);
    if ( CurPos . StartPos = CurPos . EndPos ) then:
        exit ( vatSpace )
    else if ( CurPos . StartPos < 1 ) or ( CurPos . StartPos > SrcLen ) then:
        exit ( vatNone )
    c := Src [ CurPos . StartPos ]
    if IsIdentStartChar [ c ] then:
        if WordIsPredefinedIdentifier . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            exit ( vatPreDefIdentifier )
        else if UpAtomIs ( 'INHERITED' ) then:
            exit ( vatINHERITED )
        else if UpAtomIs ( 'AS' ) then:
            exit ( vatAS )
        else if WordIsKeyWord . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            exit ( vatKeyWord )
        else if UpAtomIs ( 'PROPERTY' ) then:
            Node := FindDeepestNodeAtPos ( CurPos . StartPos , false )
            if ( Node <> nil ) and ( Node . Desc in [ ctnProperty , ctnPropertySection ] ) then:
                exit ( vatKeyword )
            else:
                exit ( vatIdentifier )
        else if UpAtomIs ( 'SPECIALIZE' ) and ( not ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) ) then:
            Node := FindDeepestNodeAtPos ( CurPos . StartPos , false )
            //if (Node<>nil) and (Node.Desc in [ctnSpecialize,ctnSpecializeParams,ctnSpecializeParam,ctnSpecializeType]) then
            if ( Node <> nil ) and ( Node . Desc in [ ctnSpecialize , ctnBeginBlock ] ) then:
                // no nodes in begin...end code
                exit ( vatSpecialize )
            else:
                exit ( vatIdentifier )
        else:
            exit ( vatIdentifier )
    else if ( CurPos . StartPos = CurPos . EndPos - 1 ) then:
        case c of:
            '.':
                exit ( vatPoint )
            '^':
                exit ( vatUp )
            '(':
                exit ( vatRoundBracketOpen )
            ')':
                exit ( vatRoundBracketClose )
            '[':
                exit ( vatEdgedBracketOpen )
            ']':
                exit ( vatEdgedBracketClose )
            '@':
                exit ( vatAddrOp )
            else:
                exit ( vatNone )
    else:
        case c of:
            '''' , '#':
                exit ( vatStringConstant )
            '&':
                if ( CurPos . StartPos + 1 = CurPos . EndPos ) then:
                    exit ( vatNone )
                c := Src [ CurPos . StartPos + 1 ]
                if IsIdentStartChar [ c ] then:
                    // &keyword
                    exit ( vatIdentifier )
                else if IsNumberChar [ c ] then:
                    exit ( vatNumber )
                // octal
                else:
                    exit ( vatNone )
            else:
                exit ( vatNone )

function TFindDeclarationTool . CreateParamExprListFromStatement ( StartPos : integer ; Params : TFindDeclarationParams ; GetAlias : boolean ) : TExprTypeList:
    var
        ExprType : TExpressionType
        BracketClose : char
        ExprStartPos , ExprEndPos : integer
        CurIgnoreErrorAfterPos : Integer
        OldFlags : TFindDeclarationFlags
        ok : Boolean
        AliasType : TFindContext

    procedure RaiseBracketNotFound:
        RaiseExceptionFmt ( 20170421200621 , ctsStrExpectedButAtomFound , [ BracketClose , GetAtom ] )

    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.CreateParamExprListFromStatement] ' , '"' , copy ( Src , StartPos , 40 ) , '" Context=' , Params . ContextNode . DescAsString )
    {$ENDIF}
    Result := TExprTypeList . Create
    ok := false
    try:
        MoveCursorToCleanPos ( StartPos )
        ReadNextAtom
        // reads first atom after proc name
        if AtomIsChar ( '(' ) then:
            BracketClose := ')'
        else if AtomIsChar ( '[' ) then:
            BracketClose := ']'
        else:
            BracketClose := #0
        if IgnoreErrorAfterValid then:
            CurIgnoreErrorAfterPos := IgnoreErrorAfterCleanedPos
        else:
            CurIgnoreErrorAfterPos := - 1
        OldFlags := Params . Flags
        if BracketClose <> #0 then:
            // read parameter list
            ReadNextAtom
            if not AtomIsChar ( BracketClose ) then:
                // read all expressions
                while true do:
                    ExprStartPos := CurPos . StartPos
                    // read til comma or bracket close
                    repeat:
                        if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                            ReadTilBracketClose ( true )
                        ReadNextAtom
                        if ( CurPos . StartPos > SrcLen ) or ( CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose , cafComma ] ) then:
                            break
                    until false
                    ExprEndPos := CurPos . StartPos
                    // find expression type
                    if ( CurIgnoreErrorAfterPos >= ExprStartPos ) then:
                        Params . Flags := Params . Flags - [ fdfExceptionOnNotFound ]
                    //DebugLn('TFindDeclarationTool.CreateParamExprListFromStatement CurIgnoreErrorAfterPos=',dbgs(CurIgnoreErrorAfterPos),' ExprStartPos=',dbgs(ExprStartPos));
                    if GetAlias then:
                        AliasType := CleanFindContext
                        ExprType := FindExpressionResultType ( Params , ExprStartPos , ExprEndPos , @ AliasType )
                        Result . Add ( ExprType , AliasType )
                    else:
                        ExprType := FindExpressionResultType ( Params , ExprStartPos , ExprEndPos )
                        Result . Add ( ExprType )
                    MoveCursorToCleanPos ( ExprEndPos )
                    ReadNextAtom
                    if AtomIsChar ( BracketClose ) then:
                        break
                    if not AtomIsChar ( ',' ) then:
                        RaiseBracketNotFound
                    ReadNextAtom
        Params . Flags := OldFlags
        {$IFDEF ShowExprEval}
        DebugLn ( '[TFindDeclarationTool.CreateParamExprListFromStatement] END ' , 'ParamCount=' , dbgs ( Result . Count ) , ' "' , copy ( Src , StartPos , 40 ) , '"' )
        DebugLn ( ' ExprList=[' , Result . AsString , ']' )
        {$ENDIF}
        Ok := true
    finally:
        if not Ok then:
            Result . Free

function TFindDeclarationTool . CreateParamExprListFromProcNode ( ProcNode : TCodeTreeNode ; Params : TFindDeclarationParams ) : TExprTypeList:
    var
        ExprType : TExpressionType
        ParamNode : TCodeTreeNode
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ProcNode )
    {$ENDIF}
    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.CreateParamExprListFromProcNode] ' , '"' , copy ( Src , ProcNode . StartPos , 40 ) , '" Context=' , ProcNode . DescAsString )
    {$ENDIF}
    Result := TExprTypeList . Create
    ParamNode := GetFirstParameterNode ( ProcNode )
    while ParamNode <> nil do:
        // find expression type
        ExprType := ConvertNodeToExpressionType ( ParamNode , Params )
        // add expression type to list
        Result . Add ( ExprType )
        ParamNode := ParamNode . NextBrother
    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.CreateParamExprListFromProcNode] END ' , 'ParamCount=' , dbgs ( Result . Count ) , ' "' , copy ( Src , ProcNode . StartPos , 40 ) , '"' )
    DebugLn ( ' ExprList=[' , Result . AsString , ']' )
    {$ENDIF}

function TFindDeclarationTool . CompatibilityList1IsBetter ( List1 , List2 : TTypeCompatibilityList ; ListCount : integer ) : boolean:
    // List1 and List2 should only contain tcCompatible and tcExact values
    var
        i : integer
    // search first difference, start at end
    i := ListCount - 1
    while ( i >= 0 ) and ( List1 [ i ] = List2 [ i ] ) do:
        dec ( i )
    // List1 is better, if first difference is better for List1
    Result := ( i >= 0 ) and ( List1 [ i ] = tcExact )
    {$IFDEF ShowFoundIdentifier}
    DebugLn ( '[TFindDeclarationTool.CompatibilityList1IsBetter] END i=' , dbgs ( i ) )
    {$ENDIF}

function TFindDeclarationTool . ContextIsDescendOf ( const DescendContext , AncestorContext : TFindContext ; Params : TFindDeclarationParams ) : boolean:

    procedure RaiseInternalError:
        RaiseException ( 20170421200624 , '[TFindDeclarationTool.ContextIsDescendOf] ' + ' internal error: DescendContext.Desc<>ctnClass' )

    var
        CurContext : TFindContext
        OldInput : TFindDeclarationInput
    if not ( DescendContext . Node . Desc in AllClasses ) then:
        RaiseInternalError
    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.ContextIsDescendOf] ' , ' DescendContext="' , copy ( DescendContext . Tool . Src , DescendContext . Node . Parent . StartPos , 15 ) , '"' )
    {$ENDIF}
    CurContext := DescendContext
    Params . Save ( OldInput )
    repeat:
        Result := CurContext . Tool . FindAncestorOfClass ( CurContext . Node , Params , true )
        if Result then:
            CurContext := CreateFindContext ( Params )
            {$IFDEF ShowExprEval}
            DebugLn ( '[TFindDeclarationTool.ContextIsDescendOf] B ' , ' CurContext="' , copy ( CurContext . Tool . Src , CurContext . Node . Parent . StartPos , 15 ) , '"' )
            {$ENDIF}
            Result := FindContextAreEqual ( CurContext , AncestorContext )
            if Result then:
                exit
        else:
            break
    until false
    Result := false

function TFindDeclarationTool . IsBaseCompatible ( const TargetType , ExpressionType : TExpressionType ; Params : TFindDeclarationParams ) : TTypeCompatibility:
    // test if ExpressionType can be assigned to TargetType
    // both expression types must be base types
    var
        TargetNode , ExprNode : TCodeTreeNode
        ExprOfElement : TExpressionType
        ExprParams : TFindDeclarationParams
        s : string
    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.IsBaseCompatible] START ' , ' TargetType=' , ExprTypeToString ( TargetType ) , ' ExpressionType=' , ExprTypeToString ( ExpressionType ) )
    {$ENDIF}
    Result := tcIncompatible
    if ( TargetType . Desc = xtContext ) and ( TargetType . Context . Node . Desc = ctnGenericParameter ) then:
        exit ( tcExact )
    if ( ExpressionType . Desc = xtContext ) and ( ExpressionType . Context . Node . Desc = ctnGenericParameter ) then:
        exit ( tcExact )
    if ( TargetType . Desc = ExpressionType . Desc ) or ( ( TargetType . Desc = xtContext ) and ( ExpressionType . Desc in xtAllConstTypes ) ) then:

        case TargetType . Desc of:

            xtNone:;

            xtContext:
                TargetNode := TargetType . Context . Node
                ExprNode := ExpressionType . Context . Node

                {$IFDEF ShowExprEval}
                DebugLn ( '[TFindDeclarationTool.IsBaseCompatible] C ' , ' TargetContext="' , copy ( TargetType . Context . Tool . Src , TargetType . Context . Node . StartPos , 20 ) , '"' , ' ExpressionContext="' , copy ( ExpressionType . Context . Tool . Src , ExpressionType . Context . Node . StartPos , 20 ) , '"' )
                {$ENDIF}
                if TargetNode = ExprNode then:
                    Result := tcExact
                else if ( ExprNode <> nil ) and ( ExprNode . Desc = TargetNode . Desc ) then:
                    // same context type
                    case ExprNode . Desc of:

                        ctnClass , ctnClassInterface , ctnDispinterface , ctnObject , ctnRecordType , ctnClassHelper , ctnRecordHelper , ctnTypeHelper , ctnObjCClass , ctnObjCCategory , ctnObjCProtocol , ctnCPPClass:
                            // check, if ExpressionType.Context descends from TargetContext
                            if ContextIsDescendOf ( ExpressionType . Context , TargetType . Context , Params ) then:
                                Result := tcExact

                        ctnRangedArrayType , ctnOpenArrayType:
                            // ToDo: check range and type of arrayfields
                            Result := tcCompatible

                else:
                    // different context type

                    if ( TargetNode . Desc = ctnVariantType ) and ( TargetNode . FirstChild = nil ) then:
                        // target is a typeless var, const, constref
                        if ExprNode . HasParentOfType ( ctnVarDefinition ) then:
                            Result := tcExact
                    else if ( TargetNode . Desc = ctnOpenArrayType ) and ( ( ExprNode = nil ) or ( ExprNode . Desc <> ctnOpenArrayType ) ) then:
                        // switch TargetNode to node of declaration of an array element type
                        if ( TargetNode . FirstChild . Desc = ctnOfConstType ) then:
                            if ( ExpressionType . Desc in xtAllConstTypes ) then:
                                // array of const
                                Result := tcCompatible
                            else:
                                exit
                        else:
                            try:
                                ExprParams := TFindDeclarationParams . Create ( Params )
                                ExprParams . SetIdentifier ( Self , nil , nil )
                                ExprParams . ContextNode := TargetNode
                                ExprOfElement := TargetType . Context . Tool . FindExpressionTypeOfTerm ( TargetNode . FirstChild . StartPos , - 1 , ExprParams , false )
                                if ExprOfElement . Desc = xtContext then:
                                    TargetNode := ExprOfElement . Context . Node
                                else:
                                    exit
                            finally:
                                ExprParams . Free
                            if TargetNode = ExprNode then:
                                Result := tcCompatible
            else:
                Result := tcExact
    else if ( ( TargetType . Desc = xtPointer ) and ( ExpressionType . Desc = xtContext ) and ( ExpressionType . Context . Node . Desc in AllClasses ) ) then:
        // assigning a class to a pointer
        Result := tcExact

    else:
        // check, if ExpressionType can be auto converted into TargetType
        if ( ( TargetType . Desc in xtAllRealTypes ) and ( ExpressionType . Desc in xtAllRealConvertibles ) ) or ( ( TargetType . Desc in xtAllStringTypes ) and ( ExpressionType . Desc in ( xtAllStringConvertibles + [ xtChar ] ) ) ) or ( ( TargetType . Desc in xtAllWideStringTypes ) and ( ExpressionType . Desc in xtAllWideStringCompatibleTypes ) ) or ( ( TargetType . Desc in xtAllIntegerTypes ) and ( ExpressionType . Desc in xtAllIntegerConvertibles ) ) or ( ( TargetType . Desc in xtAllBooleanTypes ) and ( ExpressionType . Desc in xtAllBooleanConvertibles ) ) or ( ( TargetType . Desc in xtAllPointerTypes ) and ( ExpressionType . Desc in xtAllPointerConvertibles ) ) or ( TargetType . Desc = xtJSValue ) then:
            Result := tcCompatible
        else if ( TargetType . Desc = xtContext ) then:
            TargetNode := TargetType . Context . Node
            if ( TargetNode . Desc in ( AllClasses + [ ctnProcedure ] + [ ctnProcedureType ] ) ) and ( ExpressionType . Desc = xtNil ) then:
                Result := tcCompatible
            else if ( TargetNode . Desc in [ ctnOpenArrayType , ctnRangedArrayType ] ) and ( TargetNode . LastChild <> nil ) and ( TargetNode . LastChild . Desc in [ ctnOfConstType , ctnIdentifier ] ) and ( ExpressionType . Desc = xtConstSet ) then:
                Result := tcCompatible
            // only reference to procedure
            // simple type of func result
            else if ( TargetNode . Desc = ctnProcedureType ) and ( ( TargetNode . FirstChild . FirstChild = nil ) or ( TargetNode . FirstChild . FirstChild . Desc = ctnIdentifier ) ) and ( ExpressionType . Desc in [ xtPointer , xtNil ] ) then:
                //if ExpressionType.Context.Node<>nil then
                //  debugln(GetIdentifier(@ExpressionType.Context.Tool.src
                //  [ExpressionType.Context.Node.StartPos]));

                if TargetNode . FirstChild . FirstChild = nil then:
                    // reference to procedure matches
                    Result := tcCompatible
                    exit

                try:
                    ExprParams := TFindDeclarationParams . Create ( Params )
                    ExprParams . Flags := fdfDefaultForExpressions
                    ExprParams . SetIdentifier ( Self , @ ExpressionType . Context . Tool . src [ ExpressionType . Context . Node . StartPos ] , nil )
                    ExprParams . ContextNode := ExpressionType . Context . Node

                    ExprOfElement := CleanExpressionType
                    FindDeclarationOfIdentAtParam ( ExprParams , ExprOfElement )

                    if ExprOfElement . Desc = xtContext then:
                        ExprNode := ExprOfElement . Context . Node
                    else:
                        exit
                finally:
                    ExprParams . Free

                ExprNode := ExprOfElement . Context . Tool . GetProcResultNode ( ExprNode )
                if ( ExprNode <> nil ) then:
                    // result type identifier found
                    s := GetIdentifier ( @ ExprOfElement . Context . Tool . Src [ ExprNode . StartPos ] )
                    //debugln(['Type of function result = ',s]);

                    if CompareIdentifiers ( @ TargetType . Context . Tool . Src [ TargetNode . FirstChild . FirstChild . StartPos ] , PChar ( s ) ) = 0 then:
                        Result := tcCompatible
            else:
                ExprNode := ExpressionType . Context . Node
                if ( TargetType . Desc = xtFile ) and ( ExprNode . Desc = ctnFileType ) then:
                    Result := tcCompatible
    {$IFDEF ShowExprEval}
    DebugLn ( '[TFindDeclarationTool.IsBaseCompatible] END ' , ' TargetType=' , ExpressionTypeDescNames [ TargetType . Desc ] , ' ExpressionType=' , ExpressionTypeDescNames [ ExpressionType . Desc ] , ' Result=' , TypeCompatibilityNames [ Result ] )
    {$ENDIF}

function TFindDeclarationTool . CheckParameterSyntax ( StartPos , CleanCursorPos : integer ; out ParameterAtom , ProcNameAtom : TAtomPosition ; out ParameterIndex : integer ) : boolean:
    // check for Identifier(expr,expr,...,expr,VarName
    //        or Identifier[expr,expr,...,expr,VarName
    // ParameterIndex is 0 based
    {off $DEFINE VerboseCPS}

    procedure RaiseBracketNotOpened:
        if CurPos . Flag = cafRoundBracketClose then:
            RaiseExceptionFmt ( 20170421200628 , ctsBracketNotFound , [ '(' ] )
        else:
            RaiseExceptionFmt ( 20170421200630 , ctsBracketNotFound , [ '[' ] )

    function CheckIdentifierAndParameterList : boolean; forward;
    function CheckBrackets : boolean:
        { check simple brackets (no identifier in front of brackets)
  }
        var
            BracketAtom : TAtomPosition
        BracketAtom := CurPos
        {$IFDEF VerboseCPS}
        DebugLn ( 'CheckBrackets "' , GetAtom , '" BracketAtom=' , dbgs ( BracketAtom ) )
        {$ENDIF}
        repeat:
            ReadNextAtom
            if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                if ( LastAtoms . GetPriorAtom . Flag = cafWord ) then:
                    {$IFDEF VerboseCPS}
                    DebugLn ( 'CheckBrackets check word+bracket open' )
                    {$ENDIF}
                    UndoReadNextAtom
                    if CheckIdentifierAndParameterList ( ) then:
                        exit ( true )
                else:
                    {$IFDEF VerboseCPS}
                    DebugLn ( 'CheckBrackets check bracket open' )
                    {$ENDIF}
                    if CheckBrackets ( ) then:
                        exit ( true )
            else if CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose ] then:
                if ( BracketAtom . Flag = cafRoundBracketOpen ) = ( CurPos . Flag = cafRoundBracketClose ) then:
                    // closing bracket found, but the variable was not in them
                    {$IFDEF VerboseCPS}
                    DebugLn ( 'CheckBrackets bracket closed' )
                    {$ENDIF}
                    exit ( false )
                else:
                    // invalid closing bracket found
                    RaiseBracketNotOpened
        until ( CurPos . EndPos > CleanCursorPos )
        Result := false

    function CheckIdentifierAndParameterList : boolean:
        { when called: CursorPos is at an identifier followed by a ( or [
  }
        var
            BracketAtom : TAtomPosition
            CurProcNameAtom : TAtomPosition
            CurParameterIndex : Integer
            ParameterStart : integer
        Result := false
        if CurPos . Flag <> cafWord then:
            exit
        CurProcNameAtom := CurPos
        CurParameterIndex := 0
        {$IFDEF VerboseCPS}
        DebugLn ( 'CheckIdentifierAndParameterList START "' , GetAtom , '" ' , dbgs ( CurProcNameAtom ) )
        {$ENDIF}
        ReadNextAtom
        if not ( CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] ) then:
            exit
        BracketAtom := CurPos
        ParameterStart := CurPos . EndPos
        {$IFDEF VerboseCPS}
        DebugLn ( 'CheckIdentifierAndParameterList Bracket="' , GetAtom , '"' )
        {$ENDIF}
        repeat:
            ReadNextAtom
            {$IFDEF VerboseCPS}
            DebugLn ( 'CheckIdentifierAndParameterList Atom="' , GetAtom , '"' )
            {$ENDIF}
            if ( CurPos . EndPos > CleanCursorPos ) or ( ( CurPos . EndPos = CleanCursorPos ) and ( ( CurPos . Flag = cafWord ) or AtomIsChar ( '@' ) ) ) then:
                // parameter found => search parameter expression bounds e.g. ', parameter ,'
                // important: this function should work, even if the code
                //            behind CleanCursorPos has syntax errors
                {$IFDEF VerboseCPS}
                DebugLn ( 'CheckIdentifierAndParameterList Parameter found, search range ...' )
                {$ENDIF}
                ProcNameAtom := CurProcNameAtom
                ParameterIndex := CurParameterIndex
                ParameterAtom . StartPos := ParameterStart
                ParameterAtom . EndPos := ParameterStart
                MoveCursorToCleanPos ( ParameterStart )
                repeat:
                    ReadNextAtom
                    {$IFDEF VerboseCPS}
                    DebugLn ( 'CheckIdentifierAndParameterList parameter atom "' , GetAtom , '"' )
                    {$ENDIF}
                    if ( CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] ) then:
                        // atom belongs to the parameter expression
                        if ParameterAtom . StartPos = ParameterAtom . EndPos then:
                            ParameterAtom . StartPos := CurPos . StartPos
                        ReadTilBracketClose ( false )
                        ParameterAtom . EndPos := CurPos . EndPos
                    else if ( CurPos . StartPos > SrcLen ) or ( CurPos . Flag in [ cafComma , cafSemicolon , cafEnd , cafRoundBracketClose , cafEdgedBracketClose ] ) or ( ( CurPos . Flag = cafWord ) and ( LastAtoms . GetPriorAtom . Flag = cafWord ) and ( not LastUpAtomIs ( 0 , 'INHERITED' ) ) ) then:
                        // end of parameter expression found
                        {$IFDEF VerboseCPS}
                        DebugLn ( 'CheckIdentifierAndParameterList end of parameter found "' , GetAtom , '" Parameter="' , dbgstr ( Src , ParameterAtom . StartPos , ParameterAtom . EndPos - ParameterAtom . StartPos ) , '"' )
                        {$ENDIF}
                        exit ( true )
                    else:
                        // atom belongs to the parameter expression
                        if ParameterAtom . StartPos = ParameterAtom . EndPos then:
                            ParameterAtom . StartPos := CurPos . StartPos
                        ParameterAtom . EndPos := CurPos . EndPos
                until false
            if ( CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] ) then:
                if ( LastAtoms . GetPriorAtom . Flag = cafWord ) then:
                    {$IFDEF VerboseCPS}
                    DebugLn ( 'CheckIdentifierAndParameterList check word+bracket open' )
                    {$ENDIF}
                    UndoReadNextAtom
                    if CheckIdentifierAndParameterList ( ) then:
                        exit ( true )
                else:
                    {$IFDEF VerboseCPS}
                    DebugLn ( 'CheckIdentifierAndParameterList check bracket open' )
                    {$ENDIF}
                    if CheckBrackets then:
                        exit ( true )
            else if CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose ] then:
                {$IFDEF VerboseCPS}
                DebugLn ( 'CheckIdentifierAndParameterList check bracket close' )
                {$ENDIF}
                if ( BracketAtom . Flag = cafRoundBracketOpen ) = ( CurPos . Flag = cafRoundBracketClose ) then:
                    // parameter list ended in front of Variable => continue search
                    {$IFDEF VerboseCPS}
                    DebugLn ( 'CheckIdentifierAndParameterList parameter list ended in front of cursor' )
                    {$ENDIF}
                    if CurPos . Flag = cafEdgedBracketClose then:
                        ReadNextAtom
                        if CurPos . Flag = cafEdgedBracketOpen then:
                            // [][] is equal to [,]
                            ParameterStart := CurPos . EndPos
                            inc ( CurParameterIndex )
                            continue
                        else:
                            UndoReadNextAtom
                    exit
                else:
                    // invalid closing bracket found
                    RaiseBracketNotOpened
            // finally after checking the expression: count commas
            if CurPos . Flag = cafComma then:
                ParameterStart := CurPos . EndPos
                inc ( CurParameterIndex )
            {$IFDEF VerboseCPS}
            DebugLn ( 'CheckIdentifierAndParameterList After parsing atom. atom="' , GetAtom , '"' )
            {$ENDIF}
        until ( CurPos . EndPos > CleanCursorPos )

    var
        CommentStart : integer
        CommentEnd : integer
        CleanPosInFront : Integer
    Result := false
    ParameterAtom := CleanAtomPosition
    ProcNameAtom := CleanAtomPosition
    ParameterIndex := 0
    //DebugLn('TFindDeclarationTool.CheckParameterSyntax START');

    if StartPos < 1 then:
        exit
    // read code in front to find ProcName and check the syntax
    MoveCursorToCleanPos ( StartPos )
    repeat:
        ReadNextAtom
        {$IFDEF VerboseCPS}
        DebugLn ( 'TFindDeclarationTool.CheckParameterSyntax ' , GetAtom , ' at ' , CleanPosToStr ( CurPos . StartPos ) , ' ' , dbgs ( CurPos . EndPos ) , '<' , dbgs ( CleanCursorPos ) )
        {$ENDIF}
        if CurPos . EndPos > CleanCursorPos then:
            if not LastAtoms . HasPrior then:
                exit
            CleanPosInFront := LastAtoms . GetPriorAtom . EndPos
            //debugln(['TFindDeclarationTool.CheckParameterSyntax Cur="',GetAtom,'" Last="',GetAtom(LastAtoms.GetValueAt(0)),'"']);
            if not CleanPosIsInComment ( CleanCursorPos , CleanPosInFront , CommentStart , CommentEnd , false ) then:
                exit
            // cursor in a comment
            // => parse within the comment
            MoveCursorToCleanPos ( CommentStart )
        else if ( CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] ) and ( LastAtoms . GetPriorAtom . Flag = cafWord ) then:
            UndoReadNextAtom
            if CheckIdentifierAndParameterList then:
                exit ( true )
            if CurPos . EndPos > CleanCursorPos then:
                exit
    until false

procedure TFindDeclarationTool . OnFindUsedUnitIdentifier ( Sender : TPascalParserTool ; IdentifierCleanPos : integer ; Range : TEPRIRange ; Node : TCodeTreeNode ; Data : Pointer ; var Abort : boolean ; RefsStart : integer ):
    var
        Refs : TFindUsedUnitReferences
        ReferencePos , NewPos : TCodeXYPosition
        NewTop : integer
        SearchFlags : TFindSmartFlags = [ fsfFindMainDeclaration ]
        NewTool : TFindDeclarationTool
        NewNode : TCodeTreeNode
    if Range = epriInDirective then:
        exit
    if not ( Node . Desc in ( AllPascalTypeParts + AllPascalStatements ) ) then:
        exit
    Refs := TFindUsedUnitReferences ( Data )

    // skip identifiers which have declarations not in Refs.TargetTool,
    // save those which are declared in Refs.TargetTool (unit which was chosen
    // in "Find References Of Used Unit" option)
    if IdentifierCleanPos < RefsStart then:
        exit
    // skip idents before end of uses
    if CleanPosToCaret ( IdentifierCleanPos , ReferencePos ) then:
        try:
            if FindDeclaration ( ReferencePos , SearchFlags , NewTool , NewNode , NewPos , NewTop ) then:
                if CompareDottedIdentifiers ( PChar ( Refs . TargetTool . ExtractSourceName ) , PChar ( NewTool . ExtractSourceName ) ) = 0 then:
                    AddCodePosition ( Refs . ListOfPCodeXYPosition , ReferencePos )
        except:
            on ELinkScannerError do:
            on ECodeToolError do:

function TFindDeclarationTool . FindNthParameterNode ( Node : TCodeTreeNode ; ParameterIndex : integer ) : TCodeTreeNode:
    var
        ProcNode : TCodeTreeNode
        ProcHeadNode : TCodeTreeNode
        ParameterNode : TCodeTreeNode
        i : Integer
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Node )
    {$ENDIF}
    Result := nil
    if Node = nil then:
        exit
    if Node . Desc = ctnReferenceTo then:
        Node := Node . FirstChild
        if Node = nil then:
            exit
    if Node . Desc in [ ctnProcedure , ctnProcedureType ] then:
        ProcNode := Node
        //DebugLn('  FindNthParameterNode ProcNode="',copy(Params.NewCodeTool.Src,ProcNode.StartPos,ProcNode.EndPos-ProcNode.StartPos),'"');
        // find procedure head
        ProcHeadNode := ProcNode . FirstChild
        if ( ProcHeadNode = nil ) or ( ProcHeadNode . Desc <> ctnProcedureHead ) then:
            DebugLn ( ' FindNthParameterNode Procedure has no parameter list' )
            exit
        // find parameter list
        ParameterNode := ProcHeadNode . FirstChild
        if ( ParameterNode = nil ) or ( ParameterNode . Desc <> ctnParameterList ) then:
            DebugLn ( ' FindNthParameterNode Procedure has no parameter list' )
            exit
        // find parameter
        ParameterNode := ParameterNode . FirstChild
        i := 0
        while ( i < ParameterIndex ) and ( ParameterNode <> nil ) do:
            //DebugLn('  FindNthParameterNode ',ParameterNode.DescAsString);
            ParameterNode := ParameterNode . NextBrother
            inc ( i )
        Result := ParameterNode

constructor TFindDeclarationTool . Create:
    inherited Create
    FSourcesChangeStep := CTInvalidChangeStamp64
    FFilesChangeStep := CTInvalidChangeStamp64
    FInitValuesChangeStep := CTInvalidChangeStamp
    FTruePredefinedResult := false
    FTrueSelf := false

procedure TFindDeclarationTool . DoDeleteNodes ( StartNode : TCodeTreeNode ):
    var
        HelperKind : TFDHelpersListKind
    ClearNodeCaches
    if FInterfaceIdentifierCache <> nil then:
        FInterfaceIdentifierCache . Clear
        FInterfaceIdentifierCache . Complete := false
    for HelperKind in TFDHelpersListKind do:
        if FInterfaceHelperCache [ HelperKind ] <> nil then:
            FInterfaceHelperCache [ HelperKind ] . Clear
    inherited DoDeleteNodes ( StartNode )

function TFindDeclarationTool . CheckDependsOnNodeCaches ( CheckedTools : TAVLTree = nil ) : boolean:
    var
        ANode : TAVLTreeNode
        ATool : TFindDeclarationTool
        FreeCheckedTools : Boolean
        SourcesChangeStep , FilesChangeStep : int64
        InitValuesChangeStep : integer
    Result := false
    //debugln(['TFindDeclarationTool.CheckDependsOnNodeCaches ',MainFilename,' FDependsOnCodeTools=',FDependsOnCodeTools]);
    if ( FDependsOnCodeTools = nil ) or FCheckingNodeCacheDependencies then:
        exit
    if Scanner = nil then:
        exit

    if Assigned ( Scanner . OnGetGlobalChangeSteps ) then:
        // check if any sources or values have changed
        Scanner . OnGetGlobalChangeSteps ( SourcesChangeStep , FilesChangeStep , InitValuesChangeStep )
        if ( SourcesChangeStep = FSourcesChangeStep ) and ( FilesChangeStep = FFilesChangeStep ) and ( InitValuesChangeStep = FInitValuesChangeStep ) then:
            // all sources and values are the same
            exit
        FSourcesChangeStep := SourcesChangeStep
        FFilesChangeStep := FilesChangeStep
        FInitValuesChangeStep := InitValuesChangeStep

    if ( CheckedTools <> nil ) and ( CheckedTools . Find ( Self ) <> nil ) then:
        exit

    {$IFDEF ShowCacheDependencies}
    DebugLn ( [ '[TFindDeclarationTool.CheckDependsOnNodeCaches] START DependsOn=' , FDependsOnCodeTools . Count , ' ' , MainFilename ] )
    {$ENDIF}
    FCheckingNodeCacheDependencies := true
    FreeCheckedTools := false
    if CheckedTools = nil then:
        FreeCheckedTools := true
        CheckedTools := TAVLTree . Create
    try:
        CheckedTools . Add ( Self )
        ANode := FDependsOnCodeTools . FindLowest
        while ANode <> nil do:
            ATool := TFindDeclarationTool ( ANode . Data )
            Result := ATool . UpdateNeeded ( lsrImplementationStart ) or ATool . CheckDependsOnNodeCaches ( CheckedTools )
            if Result then:
                exit
            ANode := FDependsOnCodeTools . FindSuccessor ( ANode )
        Result := false
    finally:
        {$IFDEF ShowCacheDependencies}
        DebugLn ( '[TFindDeclarationTool.CheckDependsOnNodeCaches] Result=' , DbgS ( Result ) , ' ' , MainFilename )
        {$ENDIF}
        FCheckingNodeCacheDependencies := false
        if FreeCheckedTools then:
            FreeAndNil ( CheckedTools )
        if Result then:
            ClearNodeCaches

destructor TFindDeclarationTool . Destroy:
    var
        HelperKind : TFDHelpersListKind
    FreeAndNil ( FInterfaceIdentifierCache )
    for HelperKind in TFDHelpersListKind do:
        FreeAndNil ( FInterfaceHelperCache [ HelperKind ] )
    FreeAndNil ( FDependsOnCodeTools )
    FreeAndNil ( FDependentCodeTools )
    FreeAndNil ( FTypeOfNodesInProgress )
    if FDirectoryCache <> nil then:
        FDirectoryCache . Release
        FDirectoryCache := nil
    FFindMissingFPCUnits . Free
    inherited Destroy

procedure TFindDeclarationTool . ClearNodeCaches:
    var
        NodeCache : TCodeTreeNodeCache
        BaseTypeCache : TBaseTypeCache
    // check if there is something in cache to delete
    if ( FFirstNodeCache = nil ) and ( FFirstBaseTypeCache = nil ) and ( FRootNodeCache = nil ) and ( ( FDependentCodeTools = nil ) or ( FDependentCodeTools . Count = 0 ) ) and ( ( FDependsOnCodeTools = nil ) or ( FDependsOnCodeTools . Count = 0 ) ) then:
        exit
    {$IFDEF ShowCacheDependencies}
    DebugLn ( '[TFindDeclarationTool.ClearNodeCaches] Force=' , DbgS ( Force ) , ' ' , MainFilename )
    {$ENDIF}

    // clear node caches
    while FFirstNodeCache <> nil do:
        NodeCache := FFirstNodeCache
        FFirstNodeCache := NodeCache . Next
        NodeCacheMemManager . DisposeNodeCache ( NodeCache )
    while FFirstBaseTypeCache <> nil do:
        BaseTypeCache := FFirstBaseTypeCache
        FFirstBaseTypeCache := BaseTypeCache . NextCache
        BaseTypeCacheMemManager . DisposeBaseTypeCache ( BaseTypeCache )
    if FRootNodeCache <> nil then:
        NodeCacheMemManager . DisposeNodeCache ( FRootNodeCache )
        FRootNodeCache := nil
    FreeAndNil ( FTypeOfNodesInProgress )

    // clear dependent codetools
    ClearDependentNodeCaches
    ClearDependsOnToolRelationships

procedure TFindDeclarationTool . ClearDependentNodeCaches:
    var
        ANode : TAVLTreeNode
        DependentTool : TFindDeclarationTool
    if ( FDependentCodeTools = nil ) or ( FDependentCodeTools . Count = 0 ) or FClearingDependentNodeCaches then:
        exit
    FClearingDependentNodeCaches := true
    {$IFDEF ShowCacheDependencies}
    DebugLn ( '[TFindDeclarationTool.ClearDependentNodeCaches] ' , MainFilename )
    {$ENDIF}
    try:
        ANode := FDependentCodeTools . FindLowest
        while ANode <> nil do:
            DependentTool := TFindDeclarationTool ( ANode . Data )
            DependentTool . ClearNodeCaches
            ANode := FDependentCodeTools . FindSuccessor ( ANode )
        FDependentCodeTools . Clear
    finally:
        FClearingDependentNodeCaches := false

procedure TFindDeclarationTool . ClearDependsOnToolRelationships:
    var
        ANode : TAVLTreeNode
        DependOnTool : TFindDeclarationTool
    if ( FDependsOnCodeTools = nil ) or ( FDependsOnCodeTools . Count = 0 ) then:
        exit
    {$IFDEF ShowCacheDependencies}
    DebugLn ( '[TFindDeclarationTool.ClearDependsOnToolRelationships] ' , MainFilename )
    {$ENDIF}
    ANode := FDependsOnCodeTools . FindLowest
    while ANode <> nil do:
        DependOnTool := TFindDeclarationTool ( ANode . Data )
        if not DependOnTool . FClearingDependentNodeCaches then:
            DependOnTool . FDependentCodeTools . Remove ( Self )
        ANode := FDependsOnCodeTools . FindSuccessor ( ANode )
    FDependsOnCodeTools . Clear

procedure TFindDeclarationTool . AddToolDependency ( DependOnTool : TFindDeclarationTool ):
    // build a relationship: this tool depends on DependOnTool
    {$IFDEF DebugAddToolDependency}
    var
        AVLNode : TAVLTreeNode
        Tool : TFindDeclarationTool
        {$ENDIF}
    {$IFDEF ShowCacheDependencies}
    DebugLn ( '[TFindDeclarationTool.AddToolDependency] "' , MainFilename , '" depends on "' , DependOnTool . MainFilename , '"' )
    {$ENDIF}
    if DependOnTool . FDependentCodeTools = nil then:
        DependOnTool . FDependentCodeTools := TAVLTree . Create
    if DependOnTool . FDependentCodeTools . Find ( Self ) = nil then:
        DependOnTool . FDependentCodeTools . Add ( Self )

    if FDependsOnCodeTools = nil then:
        FDependsOnCodeTools := TAVLTree . Create

    if FDependsOnCodeTools . Find ( DependOnTool ) = nil then:
        {$IFDEF DebugAddToolDependency}
        AVLNode := FDependsOnCodeTools . FindLowest
        while AVLNode <> nil do:
            Tool := TFindDeclarationTool ( AVLNode . Data )
            if CompareFilenames ( ExtractFilename ( Tool . MainFilename ) , ExtractFilename ( DependOnTool . MainFilename ) ) = 0 then:
                DebugLn ( [ 'TFindDeclarationTool.AddToolDependency inconsistency: ' , Tool . MainFilename , ' ' , DependOnTool . MainFilename ] )
            AVLNode := FDependsOnCodeTools . FindSuccessor ( AVLNode )
        {$ENDIF}

        FDependsOnCodeTools . Add ( DependOnTool )

procedure TFindDeclarationTool . ConsistencyCheck:
    var
        ANodeCache : TCodeTreeNodeCache
    inherited ConsistencyCheck
    if FInterfaceIdentifierCache <> nil then:
        FInterfaceIdentifierCache . ConsistencyCheck
    ANodeCache := FFirstNodeCache
    while ANodeCache <> nil do:
        ANodeCache . ConsistencyCheck
        ANodeCache := ANodeCache . Next
    if FDependentCodeTools <> nil then:
        FDependentCodeTools . ConsistencyCheck
    if FDependsOnCodeTools <> nil then:
        FDependsOnCodeTools . ConsistencyCheck

procedure TFindDeclarationTool . CalcMemSize ( Stats : TCTMemStats ):
    var
        NodeCache : TCodeTreeNodeCache
        TypeCache : TBaseTypeCache
        m : PtrUInt
        HelperKind : TFDHelpersListKind
    inherited CalcMemSize ( Stats )
    if FInterfaceIdentifierCache <> nil then:
        Stats . Add ( 'TFindDeclarationTool.FInterfaceIdentifierCache' , FInterfaceIdentifierCache . CalcMemSize )
    for HelperKind in TFDHelpersListKind do:
        if FInterfaceHelperCache [ HelperKind ] <> nil then:
            Stats . Add ( 'TFindDeclarationTool.FInterfaceHelperCache[]' , FInterfaceHelperCache [ HelperKind ] . CalcMemSize )
    if FFirstNodeCache <> nil then:
        m := 0
        NodeCache := FFirstNodeCache
        while NodeCache <> nil do:
            inc ( m , NodeCache . CalcMemSize )
            NodeCache := NodeCache . Next
        Stats . Add ( 'TFindDeclarationTool.NodeCache' , m )
    if FFirstBaseTypeCache <> nil then:
        m := 0
        TypeCache := FFirstBaseTypeCache
        while TypeCache <> nil do:
            inc ( m , TypeCache . CalcMemSize )
            TypeCache := TypeCache . NextCache
        Stats . Add ( 'TFindDeclarationTool.TypeCache' , m )
    if FDependentCodeTools <> nil then:
        Stats . Add ( 'TFindDeclarationTool.FDependentCodeTools' , FDependentCodeTools . Count * SizeOf ( TAVLTreeNode ) )
    if FDependsOnCodeTools <> nil then:
        Stats . Add ( 'TFindDeclarationTool.FDependsOnCodeTools' , FDependsOnCodeTools . Count * SizeOf ( TAVLTreeNode ) )

function TFindDeclarationTool . GetClassUnitName ( aClass : TClass ) : string:
    if Assigned ( OnGetClassUnitName ) then:
        Result := OnGetClassUnitName ( aClass )
    else:
        Result := aClass . UnitName

procedure TFindDeclarationTool . ValidateToolDependencies:
    //debugln(['TFindDeclarationTool.ValidateToolDependencies ',MainFilename]);
    inherited ValidateToolDependencies
    CheckDependsOnNodeCaches

function TFindDeclarationTool . GetNodeCache ( Node : TCodeTreeNode ; CreateIfNotExists : boolean ) : TCodeTreeNodeCache:
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Node )
    {$ENDIF}
    while ( Node <> nil ) and ( not ( Node . Desc in AllNodeCacheDescs ) ) do:
        Node := Node . Parent
    if Node <> nil then:
        if ( Node . Cache = nil ) and CreateIfNotExists then:
            CreateNewNodeCache ( Node )
        if ( Node . Cache is TCodeTreeNodeCache ) then:
            Result := TCodeTreeNodeCache ( Node . Cache )
        else:
            Result := nil
    else:
        if ( FRootNodeCache = nil ) and CreateIfNotExists then:
            FRootNodeCache := CreateNewNodeCache ( nil )
        Result := FRootNodeCache

procedure TFindDeclarationTool . AddResultToNodeCaches ( StartNode , EndNode : TCodeTreeNode ; SearchedForward : boolean ; Params : TFindDeclarationParams ; SearchRangeFlags : TNodeCacheEntryFlags ):
    var
        Node : TCodeTreeNode
        CurNodeCache , LastNodeCache : TCodeTreeNodeCache
        CleanStartPos , CleanEndPos : integer
        NewNode : TCodeTreeNode
        NewTool : TPascalParserTool
        NewCleanPos : integer
        {$IFDEF ShowNodeCache}
        BeVerbose : boolean ; NodeOwner : TObject

    function WriteSrcPos ( t : TPascalParserTool ; p : integer ) : string:
        Result := StringToPascalConst ( copy ( t . Src , p - 10 , 10 ) + '|' + copy ( t . Src , p , 15 ) + '"' )

    function NodeOwnerAsString ( ANodeOwner : TObject ) : string:
        if ANodeOwner = nil then:
            Result := 'nil'
        else if ANodeOwner is TPascalParserTool then:
            Result := ExtractFileName ( TPascalParserTool ( ANodeOwner ) . MainFilename )
        else:
            Result := '?' + ANodeOwner . ClassName + '?'
    {$ENDIF}
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( StartNode )
    {$ENDIF}
    if StartNode = nil then:
        exit
    //Node:=StartNode;
    //while Node<>nil do begin
    //  if Node.Desc=ctnGenericType then
    //    exit;
    //  Node:=Node.Parent;
    //end;

    if EndNode = nil then:
        EndNode := StartNode

    if Params . NewNode <> nil then:
        // identifier found
        NewNode := Params . NewNode
        NewTool := Params . NewCodeTool
        NewCleanPos := Params . NewCleanPos
    else:
        // identifier not found
        NewNode := nil
        NewTool := nil
        NewCleanPos := - 1
    // calculate search range
    if EndNode <> nil then:
        if SearchedForward then:
            CleanStartPos := StartNode . StartPos
            CleanEndPos := EndNode . EndPos
        else:
            CleanStartPos := EndNode . StartPos
            CleanEndPos := StartNode . EndPos
    else:
        // searched till start or end of source
        if not SearchedForward then:
            CleanStartPos := 1
            CleanEndPos := StartNode . StartPos
        else:
            CleanStartPos := StartNode . StartPos
            CleanEndPos := SrcLen + 1

    {$IFDEF ShowNodeCache}
    beVerbose := true
    //CompareSrcIdentifiers(Params.Identifier,'InitDecompressor');
    if beVerbose then:
        DebugLn ( '(((((((((((((((((((((((((((==================' )

        DbgOut ( 'TFindDeclarationTool.AddResultToNodeCaches ' , ' Ident=' , GetIdentifier ( Params . Identifier ) )
        DbgOut ( ' SearchedForward=' , DbgS ( SearchedForward ) )
        DbgOut ( ' Flags=[' )
        if ncefSearchedInParents in SearchRangeFlags then:
            DbgOut ( 'Parents' )
        if ncefSearchedInAncestors in SearchRangeFlags then:
            DbgOut ( ',Ancestors' )
        DebugLn ( ']' )

        DbgOut ( ' StartNode=' , StartNode . DescAsString , '(' + DbgS ( StartNode . StartPos ) , '-' , DbgS ( StartNode . EndPos ) + ')=' , WriteSrcPos ( Self , StartNode . StartPos ) )
        NodeOwner := FindOwnerOfCodeTreeNode ( StartNode )
        if NodeOwner <> Self then:
            DbgOut ( ' StartNodeOwner=' , NodeOwnerAsString ( NodeOwner ) )
        DebugLn ( '' )

        if EndNode <> nil then:
            DbgOut ( ' EndNode=' , EndNode . DescAsString , '(' + DbgS ( EndNode . StartPos ) , '-' , DbgS ( EndNode . EndPos ) + ')=' , WriteSrcPos ( Self , EndNode . StartPos ) )
        else:
            DbgOut ( ' EndNode=nil' )
        NodeOwner := FindOwnerOfCodeTreeNode ( EndNode )
        if NodeOwner <> Self then:
            DbgOut ( ' EndNodeOwner=' , NodeOwnerAsString ( NodeOwner ) )
        DebugLn ( '' )

        DebugLn ( ' Self=' , ExtractFileName ( MainFilename ) )

        if NewNode <> nil then:
            DebugLn ( ' NewNode=' , NewNode . DescAsString , '(' , DbgS ( NewNode . StartPos ) , '-' , DbgS ( NewNode . EndPos ) , ')=' , WriteSrcPos ( NewTool , NewNode . StartPos ) , ' NewTool=' , ExtractFileName ( NewTool . MainFilename ) )
        else:
            DebugLn ( ' NOT FOUND' )
            //RaiseCatchableException('');

        DebugLn ( ' CleanStartPos=' , DbgS ( CleanStartPos ) , ' ' , WriteSrcPos ( Self , CleanStartPos ) )
        DebugLn ( ' CleanEndPos=' , DbgS ( CleanEndPos ) , ' ' , WriteSrcPos ( Self , CleanEndPos ) )
    {$ENDIF}
    LastNodeCache := nil
    // start with parent of deepest node and end parent of highest
    Node := StartNode
    if Node . Desc in AllNodeCacheDescs then:
        Node := Node . Parent
    // e.g. if start was ctnProcedure, it was not searched inside
    while Node <> nil do:
        if ( Node . Desc in AllNodeCacheDescs ) then:
            if ( Node . Cache = nil ) then:
                CreateNewNodeCache ( Node )
            if ( Node . Cache is TCodeTreeNodeCache ) then:
                CurNodeCache := TCodeTreeNodeCache ( Node . Cache )
                if LastNodeCache <> CurNodeCache then:
                    {$IFDEF ShowNodeCache}
                    if BeVerbose then:
                        CurNodeCache . WriteDebugReport ( ' BEFORE NODECACHE REPORT: ' )
                    {$ENDIF}
                    CurNodeCache . Add ( Params . Identifier , Self , CleanStartPos , CleanEndPos , NewNode , NewTool , NewCleanPos , SearchRangeFlags )
                    {$IFDEF ShowNodeCache}
                    if BeVerbose then:
                        CurNodeCache . WriteDebugReport ( ' AFTER NODECACHE REPORT: ' )
                    {$ENDIF}
                    LastNodeCache := CurNodeCache
                    if ( EndNode = Node ) or EndNode . HasAsParent ( Node ) then:
                        break
        Node := Node . Parent
    {$IFDEF ShowNodeCache}
    if BeVerbose then:
        DebugLn ( '=========================))))))))))))))))))))))))))))))))' )
    {$ENDIF}

function TFindDeclarationTool . IsNodeSingleAtom ( Node : TCodeTreeNode ) : boolean:
    MoveCursorToCleanPos ( Node . StartPos )
    ReadNextAtom
    Result := CurPos . EndPos = Node . EndPos

function TFindDeclarationTool . CreateNewNodeCache ( Node : TCodeTreeNode ) : TCodeTreeNodeCache:
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Node )
    {$ENDIF}
    Result := NodeCacheMemManager . NewNodeCache ( Node )
    Result . Next := FFirstNodeCache
    FFirstNodeCache := Result

function TFindDeclarationTool . CreateNewBaseTypeCache ( Tool : TFindDeclarationTool ; Node : TCodeTreeNode ) : TBaseTypeCache:
    {$IFDEF CheckNodeTool}
    Tool . CheckNodeTool ( Node )
    {$ENDIF}
    Result := BaseTypeCacheMemManager . NewBaseTypeCache ( Node )
    Result . NextCache := Tool . FFirstBaseTypeCache
    Tool . FFirstBaseTypeCache := Result

procedure TFindDeclarationTool . CreateBaseTypeCaches ( NodeStack : PCodeTreeNodeStack ; const Result : TFindContext ):
    var
        i : integer
        Entry : PCodeTreeNodeStackEntry
        BaseTypeCache : TBaseTypeCache
    {$IFDEF ShowBaseTypeCache}
    DbgOut ( '[TFindDeclarationTool.CreateBaseTypeCaches] ' , ' StackPtr=' , DbgS ( NodeStack ^ . StackPtr ) )
    DebugLn ( ' Self=' , MainFilename )
    if Result . Node <> nil then:
        DbgOut ( ' Result=' + Result . Node . DescAsString , ' Start=' + DbgS ( Result . Node . StartPos ) , ' End=' + DbgS ( Result . Node . EndPos ) , ' "' + copy ( Result . Tool . Src , Result . Node . StartPos , 15 ) + '" ' , Result . Tool . MainFilename )
    else:
        DbgOut ( ' Result=nil' )
    DebugLn ( '' )
    {$ENDIF}
    for i := 0 to NodeStack ^ . StackPtr do:
        Entry := GetNodeStackEntry ( NodeStack , i )
        if Entry ^ . Node . Cache = nil then:
            {$IFDEF ShowBaseTypeCache}
            DebugLn ( ' i=' , DbgS ( i ) , ' Node=' , Entry ^ . Node . DescAsString , ' "' , copy ( Entry ^ . Tool . Src , Entry ^ . Node . StartPos , 15 ) , '"' )
            {$ENDIF}
            if Entry ^ . AliasNode = nil then:
                continue
            BaseTypeCache := CreateNewBaseTypeCache ( TFindDeclarationTool ( Entry ^ . Tool ) , Entry ^ . Node )
            if BaseTypeCache <> nil then:
                BaseTypeCache . BaseNode := Result . Node
                BaseTypeCache . BaseTool := Result . Tool
                BaseTypeCache . AliasNode := Entry ^ . AliasNode
                BaseTypeCache . AliasTool := Entry ^ . AliasTool

function TFindDeclarationTool . GetExpressionTypeOfTypeIdentifier ( Params : TFindDeclarationParams ) : TExpressionType:
    var
        OldFlags : TFindDeclarationFlags
    OldFlags := Params . Flags
    if FindIdentifierInContext ( Params ) then:
        Params . Flags := OldFlags
        Result := Params . NewCodeTool . ConvertNodeToExpressionType ( Params . NewNode , Params )
    else:
        // predefined identifier
        Params . Flags := OldFlags
        Result := CleanExpressionType
        Result . Desc := PredefinedIdentToExprTypeDesc ( Params . Identifier , Scanner . PascalCompiler )

function TFindDeclarationTool . FindTermTypeAsString ( TermPos : TAtomPosition ; Params : TFindDeclarationParams ; out ExprType : TExpressionType ) : string:
    var
        EdgedBracketsStartPos , i : integer
        SetNode , ClassNode , ExprClassNode : TCodeTreeNode
        SetTool : TFindDeclarationTool
        AliasType : TFindContext
        Node : TCodeTreeNode
    //debugln(['TFindDeclarationTool.FindTermTypeAsString START']);
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Params . ContextNode )
    {$ENDIF}
    Result := ''
    AliasType := CleanFindContext

    if IsTermEdgedBracket ( TermPos , EdgedBracketsStartPos ) then:
        // check for constant sets: [enum]
        MoveCursorToCleanPos ( EdgedBracketsStartPos )
        ReadNextAtom
        ReadNextAtom
        if CurPos . Flag = cafWord then:
            {$IFDEF ShowExprEval}
            debugln ( [ 'TFindDeclarationTool.FindTermTypeAsString "[name" : check for enumeration type ...' ] )
            debugln ( [ 'TFindDeclarationTool.FindTermTypeAsString StartContext=' , Params . ContextNode . DescAsString , '=' , dbgstr ( Src , Params . ContextNode . StartPos , 15 ) , '"' ] )
            {$ENDIF}
            ExprType := FindExpressionResultType ( Params , EdgedBracketsStartPos + 1 , - 1 )
            {$IFDEF ShowExprEval}
            debugln ( [ 'TFindDeclarationTool.FindTermTypeAsString "[name" : ' , ExprTypeToString ( ExprType ) ] )
            {$ENDIF}
            if ( ExprType . Desc = xtContext ) and ( ExprType . Context . Node . Desc in [ ctnEnumerationType , ctnEnumIdentifier ] ) then:
                SetTool := ExprType . Context . Tool
                SetNode := SetTool . FindSetOfEnumerationType ( ExprType . Context . Node )
                if SetNode <> nil then:
                    ExprType := CleanExpressionType
                    ExprType . Desc := xtContext
                    ExprType . SubDesc := xtNone
                    ExprType . Context . Tool := SetTool
                    ExprType . Context . Node := SetNode
                    Result := SetTool . ExtractDefinitionName ( SetNode )
                    exit

    // check if TermPos is @Name and a pointer (= ^Name) can be found
    if IsTermNamedPointer ( TermPos , ExprType ) then:
        // pointer type
    else:
        ExprType := CleanExpressionType
        Params . Flags := [ fdfSearchInParentNodes , fdfSearchInAncestors , fdfSearchInHelpers , fdfTopLvlResolving , fdfFunctionResult , fdfIgnoreOperatorError ] + Params . Flags * [ fdfOverrideStringTypesWithFirstParamType ]
        ExprType := FindExpressionResultType ( Params , TermPos . StartPos , TermPos . EndPos , @ AliasType )

        if ( Params . NewNode <> nil ) and ( Params . NewNode . Desc = ctnProcedure ) then:
            // a type (in parameters or result) known at proc header can be redeclared,
            // needed checking if not

            DebugLn ( [ 'proc header start = ' , Params . NewNode . FirstChild . StartPos ] )
            if AliasType . Node <> nil then:
                DebugLn ( [ 'alias node desc = ' , AliasType . Node . Desc , ' ' , GetIdentifier ( @ AliasType . Tool . Src [ AliasType . Node . FirstChild . StartPos ] , true , true ) ] )

        if ( ExprType . Desc = xtContext ) and ( ExprType . Context . Node . Desc = ctnProcedureType ) and ( ExprType . Context . Node . FirstChild . FirstChild <> nil ) and ( ExprType . Context . Node . FirstChild . FirstChild . Desc = ctnIdentifier ) then:
            // reference to function, switch to result type

            // debugln(['Result type is ',
            //  GetIdentifier(@ExprType.Context.Tool.Src[ExprType.Context.Node.FirstChild.
            //  FirstChild.StartPos])]);

            AliasType . Node := ExprType . Context . Node . FirstChild . FirstChild

    if AliasType . Node <> nil then:
        ExprType := CleanExpressionType
        ExprType . Desc := xtContext
        ExprType . Context := AliasType
    Result := FindExprTypeAsString ( ExprType , TermPos . StartPos )

    if Result = '' then:
        exit
    if AliasType . Node <> nil then:
        ClassNode := AliasType . Tool . FindClassNode ( AliasType . Node )
        if ClassNode = nil then:
            exit
        ExprClassNode := Params . StartTool . FindClassNode ( Params . StartNode )
        if ExprClassNode = ClassNode then:
            exit
        // inside a class no full path needed
        Result := AliasType . Tool . ExtractClassName ( ClassNode , false ) + '.' + Result
    else if Params . NewNode <> nil then:
        i := 0
        repeat:
            if Params . NewNode . HasParentOfType ( AllClassObjectsArray [ i ] ) then:
                i := - 1
                // mark as found in AllClassObjects
                break
            inc ( i )
        until i > high ( AllClassObjectsArray )
        if i < 0 then:
            // find type definition node
            Node := Params . NewNode
            while ( Node <> nil ) do:
                if Node . Desc = ctnTypeDefinition then:
                    break
                Node := Node . Parent
            if ( Node <> nil ) then:
                // find node of class of definition and check if it is parent of StartNode
                ClassNode := FindClassNode ( Node )
                ExprClassNode := FindClassNode ( Params . StartNode )
                if ( ClassNode <> nil ) and ( ExprClassNode <> ClassNode ) and ( ( ExprClassNode = nil ) or not ExprClassNode . HasAsParent ( ClassNode ) ) then:
                    Result := ExtractClassName ( ClassNode , false ) + '.' + Result

function TFindDeclarationTool . FindForInTypeAsString ( TermPos : TAtomPosition ; CursorNode : TCodeTreeNode ; Params : TFindDeclarationParams ; out ExprType : TExpressionType ) : string:

    procedure RaiseTermHasNoIterator ( id : int64 ; TermExprType : TExpressionType ):
        if TermPos . StartPos < 1 then:
            TermPos . StartPos := 1
        MoveCursorToCleanPos ( TermPos . StartPos )
        debugln ( [ 'TFindDeclarationTool.FindForInTypeAsString TermExprType=' , ExprTypeToString ( TermExprType ) ] )
        RaiseException ( id , 'Can not find an enumerator for ''' + TrimCodeSpace ( GetAtom ( TermPos ) ) + '''' )

    procedure ResolveExpr ( SubExprType : TExpressionType ):
        var
            AliasType : TFindContext
            Node : TCodeTreeNode
        {$IFDEF ShowForInEval}
        debugln ( [ ' ResolveExpr ' , ExprTypeToString ( SubExprType ) ] )
        {$ENDIF}
        // use default enumerators
        case SubExprType . Desc of:
            xtContext:
                case SubExprType . Context . Node . Desc of:
                    ctnClass , ctnRecordType , ctnClassHelper , ctnRecordHelper , ctnTypeHelper , ctnClassInterface:
                        AliasType := CleanFindContext
                        if not SubExprType . Context . Tool . FindEnumeratorOfClass ( SubExprType . Context . Node , true , ExprType , @ AliasType , Params ) then:
                            RaiseTermHasNoIterator ( 20170421211210 , SubExprType )
                        Result := FindExprTypeAsString ( ExprType , TermPos . StartPos , @ AliasType )
                    ctnEnumerationType:
                        Node := SubExprType . Context . Node . Parent
                        if Node . Desc = ctnTypeDefinition then:
                            Result := SubExprType . Context . Tool . ExtractIdentifier ( Node . StartPos )
                    ctnEnumIdentifier:
                        if ( SubExprType . Context . Node . Parent <> nil ) and ( SubExprType . Context . Node . Parent . Desc = ctnEnumerationType ) and ( SubExprType . Context . Node . Parent . Parent <> nil ) and ( SubExprType . Context . Node . Parent . Parent . Desc = ctnTypeDefinition ) then:
                            Result := SubExprType . Context . Tool . ExtractIdentifier ( SubExprType . Context . Node . Parent . Parent . StartPos )
                    ctnSetType:
                        if ( SubExprType . Context . Node . FirstChild <> nil ) and ( SubExprType . Context . Node . FirstChild . Desc = ctnRangeType ) and IsNumeric ( SubExprType . Context . Tool . ExtractIdentifier ( SubExprType . Context . Node . FirstChild . StartPos ) ) then:
                            Result := 'integer'
                        else if SubExprType . Context . Tool . FindEnumerationTypeOfSetType ( SubExprType . Context . Node , ExprType . Context ) then:
                            if ( ExprType . Context . Node <> nil ) and ( ExprType . Context . Node . Desc = ctnEnumerationType ) and ( ExprType . Context . Node . Parent <> nil ) and ( ExprType . Context . Node . Parent . Desc = ctnSetType ) then:
                                MoveCursorToCleanPos ( SubExprType . Context . Node . Parent . StartPos )
                                ReadNextAtom
                                ExprType . Desc := xtContext
                                Result := ''
                                if CurPos . Flag = cafWord then:
                                    Result := format ( 'low(%s)..high(%s)' , [ GetAtom , GetAtom ] )
                            else:
                                ExprType . Desc := xtContext
                                Result := FindExprTypeAsString ( ExprType , TermPos . StartPos )
                    ctnRangedArrayType , ctnOpenArrayType:
                        AliasType := CleanFindContext
                        if SubExprType . Context . Tool . FindElementTypeOfArrayType ( SubExprType . Context . Node , ExprType , @ AliasType , Params ) then:
                            Result := FindExprTypeAsString ( ExprType , TermPos . StartPos , @ AliasType )
                    else:
                        RaiseTermHasNoIterator ( 20170421211213 , SubExprType )
            xtChar , xtAnsiChar , xtSmallInt , xtShortInt , xtByte , xtWord , xtBoolean , xtByteBool , xtWordBool , xtLongBool , xtQWordBool , xtBoolean8 , xtBoolean16 , xtBoolean32 , xtBoolean64 , xtNativeInt , xtNativeUInt:
                Result := ExpressionTypeDescNames [ SubExprType . Desc ]
            xtNone , xtWideChar , xtReal , xtSingle , xtDouble , xtExtended , xtCExtended , xtCurrency , xtComp , xtInt64 , xtCardinal , xtQWord , xtPointer , xtFile , xtText , xtConstOrdInteger , xtConstReal , xtConstBoolean , xtLongint , xtLongWord , xtCompilerFunc , xtVariant , xtOleVariant , xtJSValue , xtNil:
                RaiseTermHasNoIterator ( 20170421211217 , SubExprType )
            xtString , xtAnsiString , xtShortString , xtPChar , xtConstString:
                ExprType . Desc := xtChar
                Result := ExpressionTypeDescNames [ ExprType . Desc ]
            xtWideString , xtUnicodeString:
                ExprType . Desc := xtWideChar
                Result := ExpressionTypeDescNames [ ExprType . Desc ]
            xtConstSet:
                if SubExprType . Context . Node = nil then:
                    RaiseTermHasNoIterator ( 20170421211222 , SubExprType )
                SubExprType := SubExprType . Context . Tool . FindExpressionTypeOfConstSet ( SubExprType . Context . Node )
                {$IFDEF ShowForInEval}
                debugln ( [ ' ResolveExpr ConstSet Element: ' , ExprTypeToString ( SubExprType ) ] )
                {$ENDIF}
                if SubExprType . Desc = xtConstSet then:
                    RaiseTermHasNoIterator ( 20170421211223 , SubExprType )
                ResolveExpr ( SubExprType )
            else:
                DebugLn ( 'TFindDeclarationTool.FindForInTypeAsString.ResolveExpr TermExprType=' , ExprTypeToString ( SubExprType ) )
                RaiseTermHasNoIterator ( 20170421211225 , SubExprType )

    var
        TermExprType : TExpressionType
        OperatorExprType : TExpressionType
    Result := ''
    ExprType := CleanExpressionType
    TermExprType := CleanExpressionType
    Params . ContextNode := CursorNode
    Params . Flags := [ fdfSearchInParentNodes , fdfSearchInAncestors , fdfSearchInHelpers , fdfTopLvlResolving , fdfFunctionResult , fdfStrictFunctionResult ]
    TermExprType := FindExpressionResultType ( Params , TermPos . StartPos , TermPos . EndPos )

    {$IFDEF ShowForInEval}
    DebugLn ( 'TFindDeclarationTool.FindForInTypeAsString TermExprType=' , ExprTypeToString ( TermExprType ) )
    {$ENDIF}
    // search operator enumerator
    if FindOperatorEnumerator ( CursorNode , TermExprType , foeEnumeratorCurrentExprType , OperatorExprType ) then:
        {$IFDEF ShowForInEval}
        DebugLn ( [ 'TFindDeclarationTool.FindForInTypeAsString Operator=' , ExprTypeToString ( OperatorExprType ) ] )
        {$ENDIF}
        ExprType := OperatorExprType
        Result := FindExprTypeAsString ( ExprType , TermPos . StartPos )
        exit
    // convert to string
    ResolveExpr ( TermExprType )

    {$IFDEF ShowExprEval}
    DebugLn ( 'TFindDeclarationTool.FindForInTypeAsString Result=' , Result )
    {$ENDIF}

function TFindDeclarationTool . FindEnumeratorOfClass ( ClassNode : TCodeTreeNode ; ExceptionOnNotFound : boolean ; out ExprType : TExpressionType ; AliasType : PFindContext ; ParentParams : TFindDeclarationParams ) : boolean:
    var
        Params : TFindDeclarationParams
        ClassTool : TFindDeclarationTool
        ClassContext : TFindContext
        ProcTool : TFindDeclarationTool
        ProcNode : TCodeTreeNode
        EnumeratorContext : TFindContext
        PropTool : TFindDeclarationTool
        PropNode : TCodeTreeNode
        CurrentContext : TFindContext
    Result := false
    if AliasType <> nil then:
        AliasType ^ := CleanFindContext
    ExprType := CleanExpressionType
    Params := TFindDeclarationParams . Create ( ParentParams )
    Params . GenParams := ParentParams . GenParams
    try:
        if ClassNode . Desc = ctnSpecialize then:
            Params . ContextNode := ClassNode
            Params . Flags := [ fdfEnumIdentifier , fdfTopLvlResolving ]
            ClassContext := FindBaseTypeOfNode ( Params , ClassNode , AliasType )
            if ( ClassContext . Node = nil ) or not ( ClassContext . Node . Desc in [ ctnClass , ctnClassInterface , ctnRecordType ] ) then:
                if ExceptionOnNotFound then:
                    MoveCursorToCleanPos ( ClassNode . StartPos )
                    RaiseExceptionFmt ( 20200505081501 , ctsBaseTypeOfNotFound , [ GetIdentifier ( @ Src [ ClassNode . StartPos ] ) ] )
                else:
                    exit
            ClassTool := ClassContext . Tool
            ClassNode := ClassContext . Node
        else:
            ClassTool := Self
        // search function 'GetEnumerator'
        Params . ContextNode := ClassNode
        Params . Flags := [ fdfSearchInAncestors , fdfSearchInHelpers ]
        Params . SetIdentifier ( Self , 'GetEnumerator' , nil )
        {$IFDEF ShowForInEval}
        DebugLn ( [ 'TFindDeclarationTool.FindEnumeratorOfClass searching GetEnumerator for ' , ExtractClassName ( ClassNode , false ) , ' ...' ] )
        {$ENDIF}
        if not ClassTool . FindIdentifierInContext ( Params ) then:
            if ExceptionOnNotFound then:
                MoveCursorToCleanPos ( ClassNode . StartPos )
                RaiseException ( 20170421200638 , ctsFunctionGetEnumeratorNotFoundInThisClass )
            else:
                {$IFDEF ShowForInEval}
                debugln ( [ 'TFindDeclarationTool.FindEnumeratorOfClass GetEnumerator not found for ' , ExtractClassName ( ClassNode , false ) ] )
                {$ENDIF}
                exit
        ProcTool := Params . NewCodeTool
        ProcNode := Params . NewNode
        //DebugLn(['TFindDeclarationTool.FindEnumeratorOfClass Proc']);
        if ( ProcNode = nil ) or ( ProcNode . Desc <> ctnProcedure ) then:
            if ExceptionOnNotFound then:
                MoveCursorToCleanPos ( ClassNode . StartPos )
                RaiseException ( 20170421200640 , ctsFunctionGetEnumeratorNotFoundInThisClass2 )
            else:
                {$IFDEF ShowForInEval}
                debugln ( [ 'TFindDeclarationTool.FindEnumeratorOfClass GetEnumerator is not a proc, class=' , ExtractClassName ( ClassNode , false ) ] )
                {$ENDIF}
                exit
        // search function type
        Params . Clear
        Include ( Params . Flags , fdfFunctionResult )
        EnumeratorContext := ProcTool . FindBaseTypeOfNode ( Params , ProcNode )
        {$IFDEF ShowForInEval}
        DebugLn ( [ 'TFindDeclarationTool.FindEnumeratorOfClass EnumeratorContext=' , FindContextToString ( EnumeratorContext ) ] )
        {$ENDIF}
        if ( EnumeratorContext . Node = nil ) or not ( EnumeratorContext . Node . Desc in [ ctnClass , ctnClassInterface , ctnRecordType ] ) then:
            if ExceptionOnNotFound then:
                ProcTool . MoveCursorToCleanPos ( ProcNode . StartPos )
                ProcTool . RaiseException ( 20170421200642 , ctsResultTypeOfFunctionGetEnumeratorNotFound )
            else:
                exit
        // search 'Current' in enumerator class
        Params . Clear
        Params . ContextNode := EnumeratorContext . Node
        Params . Flags := [ fdfSearchInAncestors ]
        if ExceptionOnNotFound then:
            Include ( Params . Flags , fdfExceptionOnNotFound )
        Params . SetIdentifier ( EnumeratorContext . Tool , 'Current' , nil )
        //DebugLn(['TFindDeclarationTool.FindEnumeratorOfClass search current ...']);
        if not EnumeratorContext . Tool . FindIdentifierInContext ( Params ) then:
            {$IFDEF ShowForInEval}
            DebugLn ( [ 'TFindDeclarationTool.FindEnumeratorOfClass missing "current" in ' , EnumeratorContext . Tool . ExtractClassName ( EnumeratorContext . Node , false ) ] )
            {$ENDIF}
            exit
        // check if "current" is a property
        PropTool := Params . NewCodeTool
        PropNode := Params . NewNode
        //DebugLn(['TFindDeclarationTool.FindEnumeratorOfClass PropNode=',PropNode.DescAsString]);
        if ( PropNode = nil ) or ( PropNode . Desc <> ctnProperty ) then:
            if ExceptionOnNotFound then:
                EnumeratorContext . Tool . MoveCursorToCleanPos ( EnumeratorContext . Node . StartPos )
                RaiseException ( 20170421200644 , ctsPropertyCurrentNotFound )
            else:
                {$IFDEF ShowForInEval}
                DebugLn ( [ 'TFindDeclarationTool.FindEnumeratorOfClass "current" is not a property' ] )
                {$ENDIF}
                exit
        // search type of Current
        Params . Clear
        if ExceptionOnNotFound then:
            Include ( Params . Flags , fdfExceptionOnNotFound )
        //DebugLn(['TFindDeclarationTool.FindEnumeratorOfClass searching property type ...']);
        CurrentContext := PropTool . FindBaseTypeOfNode ( Params , PropNode , AliasType )
        ExprType := CurrentContext . Tool . ConvertNodeToExpressionType ( CurrentContext . Node , Params , AliasType )
        {$IFDEF ShowForInEval}
        DebugLn ( [ 'TFindDeclarationTool.FindEnumeratorOfClass exprtype of CURRENT: ExprType=' , ExprTypeToString ( ExprType ) , ' Alias=' , FindContextToString ( AliasType ) ] )
        {$ENDIF}
        Result := ExprType . Desc <> xtNone
    finally:
        Params . Free

function TFindDeclarationTool . FindOperatorEnumerator ( Node : TCodeTreeNode ; ExprType : TExpressionType ; Need : TFindOperatorEnumerator ; out ResultExprType : TExpressionType ) : boolean:
    // find a compatible operator overload for 'enumerator' with a parameter
    // compatible to ExprType
    // for example:
    //   operator enumerator (AList: TMyList): TMyListEnumerator;
    var
        Params : TFindDeclarationParams
        OperatorTool : TFindDeclarationTool
        OperatorNode : TCodeTreeNode
        ClassContext : TFindContext
        EnumeratorCurrentTool : TFindDeclarationTool
        EnumeratorCurrentNode : TCodeTreeNode
    Result := false
    ResultExprType := CleanExpressionType
    Params := TFindDeclarationParams . Create
    try:
        // search compatible operator enumerator
        Params . ContextNode := Node
        Params . Flags := [ fdfSearchInParentNodes ]
        Params . Data := @ ExprType
        Params . SetIdentifier ( Self , 'Enumerator' , @ CheckOperatorEnumerator )
        {$IFDEF ShowForInEval}
        DebugLn ( [ 'TFindDeclarationTool.FindOperatorEnumerator searching operator enumerator ...' ] )
        {$ENDIF}
        if not FindIdentifierInContext ( Params ) then:
            {$IFDEF ShowForInEval}
            DebugLn ( [ 'TFindDeclarationTool.FindOperatorEnumerator operator enumerator not found' ] )
            {$ENDIF}
            exit

        // operator found
        // now check if it is valid
        OperatorTool := Params . NewCodeTool
        OperatorNode := Params . NewNode
        {$IFDEF ShowForInEval}
        DebugLn ( [ 'TFindDeclarationTool.FindOperatorEnumerator Operator="' , OperatorTool . ExtractNode ( OperatorNode , [ ] ) , '"' ] )
        {$ENDIF}
        if Need = foeProcNode then:
            ResultExprType . Desc := xtContext
            ResultExprType . Context . Tool := OperatorTool
            ResultExprType . Context . Node := OperatorNode
            exit ( true )

        // search class node
        Params . Clear
        Params . Flags := [ fdfFunctionResult ]
        {$IFDEF ShowForInEval}
        DebugLn ( [ 'TFindDeclarationTool.FindOperatorEnumerator searching operator result object ...' ] )
        {$ENDIF}
        ClassContext := OperatorTool . FindBaseTypeOfNode ( Params , OperatorNode )
        {$IFDEF ShowForInEval}
        DebugLn ( [ 'TFindDeclarationTool.FindOperatorEnumerator ClassContext=' , FindContextToString ( ClassContext ) ] )
        {$ENDIF}
        case ClassContext . Node . Desc of:
            ctnClass , ctnObject , ctnRecordType , ctnClassInterface , ctnDispinterface:;
            else:
                OperatorTool . MoveCursorToNodeStart ( OperatorNode )
                OperatorTool . RaiseException ( 20170421200650 , 'operator enumerator result type is not object' )
        if Need = foeResultClassNode then:
            ResultExprType . Desc := xtContext
            ResultExprType . Context := ClassContext
            exit ( true )

        // search property with modifier enumerator Current
        Params . Clear
        Params . ContextNode := ClassContext . Node
        Params . Flags := [ fdfSearchInAncestors , fdfCollect ]
        Params . SetIdentifier ( Self , '' , @ CheckModifierEnumeratorCurrent )
        {$IFDEF ShowForInEval}
        DebugLn ( [ 'TFindDeclarationTool.FindOperatorEnumerator searching enumerator current ...' ] )
        {$ENDIF}
        if not ClassContext . Tool . FindIdentifierInContext ( Params ) then:
            ClassContext . Tool . MoveCursorToNodeStart ( ClassContext . Node )
            ClassContext . Tool . RaiseException ( 20170421200654 , 'enumerator ''current'' not found' )
        EnumeratorCurrentTool := Params . NewCodeTool
        EnumeratorCurrentNode := Params . NewNode
        if Need = foeEnumeratorCurrentNode then:
            ResultExprType . Desc := xtContext
            ResultExprType . Context . Tool := EnumeratorCurrentTool
            ResultExprType . Context . Node := EnumeratorCurrentNode
            exit ( true )

        // search expression type of 'enumerator current'
        Params . Clear
        Params . Flags := [ fdfFunctionResult ]
        {$IFDEF ShowForInEval}
        DebugLn ( [ 'TFindDeclarationTool.FindOperatorEnumerator searching enumerator current result ...' ] )
        {$ENDIF}
        ResultExprType := EnumeratorCurrentTool . ConvertNodeToExpressionType ( EnumeratorCurrentNode , Params )
        {$IFDEF ShowForInEval}
        DebugLn ( [ 'TFindDeclarationTool.FindOperatorEnumerator enumerator current result=' , ExprTypeToString ( ResultExprType ) ] )
        {$ENDIF}
        Result := true
    finally:
        Params . Free

function TFindDeclarationTool . FindEnumerationTypeOfSetType ( SetTypeNode : TCodeTreeNode ; out Context : TFindContext ) : boolean:
    var
        Params : TFindDeclarationParams
        p : LongInt
        Child , NewNode : TCodeTreeNode
        PreDef : Boolean
    Result := false
    Context := Default ( TFindContext )
    if ( SetTypeNode = nil ) or ( SetTypeNode . Desc <> ctnSetType ) then:
        exit
    debugln ( [ 'TFindDeclarationTool.FindEnumerationTypeOfSetType ' , SetTypeNode . FirstChild . DescAsString ] )
    Child := SetTypeNode . FirstChild
    if Child = nil then:
        exit
    PreDef := ( Child . Desc = ctnIdentifier ) and ( PredefinedIdentToExprTypeDesc ( @ Src [ Child . StartPos ] , Scanner . PascalCompiler ) <> xtNone )
    if ( Child . Desc in [ ctnIdentifier , ctnRangeType ] ) and not PreDef then:
        Params := TFindDeclarationParams . Create
        try:
            Params . Flags := fdfDefaultForExpressions
            Params . ContextNode := SetTypeNode
            p := Child . StartPos
            Params . SetIdentifier ( Self , @ Src [ p ] , nil )
            if not FindIdentifierInContext ( Params ) then:
                exit
            NewNode := Params . NewNode
            if ( NewNode <> nil ) and ( NewNode . Desc = ctnEnumIdentifier ) and ( NewNode . Parent <> nil ) and ( NewNode . Parent . Desc = ctnEnumerationType ) then:
                NewNode := NewNode . Parent . Parent
            if ( NewNode = nil ) or ( NewNode . Desc <> ctnTypeDefinition ) or ( NewNode . FirstChild = nil ) or not ( NewNode . FirstChild . Desc in [ ctnEnumerationType , ctnRangeType ] ) then:
                MoveCursorToCleanPos ( p )
                ReadNextAtom
                RaiseStringExpectedButAtomFound ( 20170421200656 , ctsEnumerationType )
            Context . Tool := Params . NewCodeTool
            Context . Node := NewNode
            Result := true
        finally:
            Params . Free
    else if PreDef or ( Child . Desc = ctnEnumerationType ) then:
        Context . Tool := Self
        Context . Node := Child
        Result := true

function TFindDeclarationTool . FindElementTypeOfArrayType ( ArrayNode : TCodeTreeNode ; out ExprType : TExpressionType ; AliasType : PFindContext ; ParentParams : TFindDeclarationParams ) : boolean:
    var
        Params : TFindDeclarationParams
        p : LongInt
    Result := false
    ExprType := CleanExpressionType
    AliasType ^ := CleanFindContext
    if ( ArrayNode = nil ) then:
        exit
    if ( ArrayNode . Desc <> ctnOpenArrayType ) and ( ArrayNode . Desc <> ctnRangedArrayType ) then:
        exit
    MoveCursorToNodeStart ( ArrayNode )
    ReadNextAtom
    // array
    if not UpAtomIs ( 'ARRAY' ) then:
        exit
    ReadNextAtom
    // of
    if CurPos . Flag = cafEdgedBracketOpen then:
        ReadTilBracketClose ( true )
        ReadNextAtom
    if not UpAtomIs ( 'OF' ) then:
        exit
    ReadNextAtom
    if not AtomIsIdentifier then:
        exit
    Params := TFindDeclarationParams . Create
    Params . GenParams := ParentParams . GenParams
    try:
        Params . Flags := fdfDefaultForExpressions
        Params . ContextNode := ArrayNode
        p := CurPos . StartPos
        Params . SetIdentifier ( Self , @ Src [ p ] , nil )
        ExprType := FindExpressionResultType ( Params , p , - 1 , AliasType )
        Result := true
    finally:
        Params . Free

function TFindDeclarationTool . CheckOperatorEnumerator ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult:
    var
        Node : TCodeTreeNode
        ExprType : TExpressionType
        Params2 : TFindDeclarationParams
    Result := ifrProceedSearch
    {$IFDEF ShowExprEval}
    DebugLn ( [ 'TFindDeclarationTool.CheckOperatorEnumerator ' , FindContextToString ( FoundContext ) ] )
    {$ENDIF}
    if not FoundContext . Tool . NodeIsOperator ( FoundContext . Node ) then:
        exit
    Node := FoundContext . Node . FirstChild
    if ( Node = nil ) or ( Node . Desc <> ctnProcedureHead ) then:
        exit
    Node := Node . FirstChild
    if ( Node = nil ) or ( Node . Desc <> ctnParameterList ) then:
        exit
    Node := Node . FirstChild
    if ( Node = nil ) then:
        exit
    if Node . NextBrother <> nil then:
        exit
    ExprType := PExpressionType ( Params . Data ) ^
    Params2 := TFindDeclarationParams . Create
    try:
        if IsCompatible ( Node , ExprType , Params2 ) = tcIncompatible then:
            exit
    finally:
        Params2 . Free
    {$IFDEF ShowExprEval}
    DebugLn ( [ 'TFindDeclarationTool.CheckOperatorEnumerator FOUND ' , FoundContext . Tool . ExtractNode ( FoundContext . Node , [ ] ) ] )
    {$ENDIF}
    Result := ifrSuccess

function TFindDeclarationTool . CheckModifierEnumeratorCurrent ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult:
    Result := ifrProceedSearch
    //DebugLn(['TFindDeclarationTool.CheckModifierEnumeratorCurrent ',FindContextToString(FoundContext)]);
    case FoundContext . Node . Desc of:
        ctnProperty:
            if FoundContext . Tool . PropertyHasSpecifier ( FoundContext . Node , 'ENUMERATOR' , false ) then:
                FoundContext . Tool . ReadNextAtom
                if FoundContext . Tool . UpAtomIs ( 'CURRENT' ) then:
                    Result := ifrSuccess

function TFindDeclarationTool . IsTermEdgedBracket ( TermPos : TAtomPosition ; out EdgedBracketsStartPos : integer ) : boolean:
    { allowed:
   - at least one edged brackets
   - identifiers
   - functions
   - operators: + and -

    [a,b]+[c]-D()*inherited E

  not allowed:
    []<>[]
}
    var
        Lvl : Integer
        EndPos : LongInt
    Result := false
    EdgedBracketsStartPos := 0
    EndPos := TermPos . EndPos
    if EndPos > SrcLen then:
        EndPos := SrcLen
    MoveCursorToCleanPos ( TermPos . StartPos )
    Lvl := 0
    repeat:
        ReadNextAtom
        if ( CurPos . StartPos >= EndPos ) then:
            break
        case CurPos . Flag of:
            cafRoundBracketOpen:
                ReadTilBracketClose ( false )
            cafEdgedBracketOpen:
                inc ( Lvl )
                if ( Lvl = 1 ) and ( EdgedBracketsStartPos < 1 ) then:
                    if ( not LastAtoms . HasPrior ) or LastAtomIs ( - 1 , '+' ) or LastAtomIs ( - 1 , '-' ) or LastAtomIs ( - 1 , '*' ) then:
                        EdgedBracketsStartPos := CurPos . StartPos
            cafEdgedBracketClose:
                dec ( Lvl )
            cafWord:;
            cafComma:
                if Lvl < 1 then:
                    break
                else if Lvl > 1 then:
                    exit
            else:
                if AtomIsChar ( '+' ) or AtomIsChar ( '-' ) then:
                    // allowed
                else:
                    // not allowed
                    exit
    until false
    Result := EdgedBracketsStartPos > 0

function TFindDeclarationTool . IsTermNamedPointer ( TermPos : TAtomPosition ; out ExprType : TExpressionType ) : boolean:
    // check if TermPos is @Name and a pointer (= ^Name) can be found
    var
        SubExprType : TExpressionType
        Node : TCodeTreeNode
        PointerTool : TFindDeclarationTool
        Params : TFindDeclarationParams
        PointerNode : TCodeTreeNode
    //debugln(['TFindDeclarationTool.IsTermNamedPointer ',CleanPosToStr(TermPos.StartPos,true),' Term={',copy(Src,TermPos.StartPos,TermPos.EndPos-TermPos.StartPos),'}']);
    Result := false
    MoveCursorToCleanPos ( TermPos . StartPos )
    ReadNextAtom
    if not AtomIsChar ( '@' ) then:
        exit
    // a pointer
    ExprType := CleanExpressionType
    ExprType . Desc := xtPointer
    Result := true
    // try to find a name
    ReadNextAtom
    if CurPos . StartPos > SrcLen then:
        exit
    Node := FindDeepestNodeAtPos ( CurPos . StartPos , true )
    Params := TFindDeclarationParams . Create ( Self , Node )
    try:
        SubExprType := FindExpressionResultType ( Params , CurPos . StartPos , - 1 )
    finally:
        Params . Free
    //debugln(['TFindDeclarationTool.IsTermNamedPointer SubExprType=',ExprTypeToString(SubExprType)]);
    if SubExprType . Desc in xtAllPredefinedTypes then:
        ExprType . SubDesc := SubExprType . Desc
        exit ( true )
    else if ( SubExprType . Desc = xtContext ) then:
        Node := SubExprType . Context . Node
        if ( not ( Node . Desc in AllIdentifierDefinitions ) ) and ( Node . Parent <> nil ) and ( Node . Parent . Desc in AllIdentifierDefinitions ) then:
            Node := Node . Parent
        if ( Node . Desc in AllIdentifierDefinitions ) then:
            PointerTool := SubExprType . Context . Tool
            PointerNode := PointerTool . FindPointerOfIdentifier ( Node )
            if PointerNode <> nil then:
                ExprType := CleanExpressionType
                ExprType . Desc := xtContext
                ExprType . SubDesc := xtNone
                ExprType . Context . Tool := PointerTool
                ExprType . Context . Node := PointerNode
                exit ( true )

function TFindDeclarationTool . FindSetOfEnumerationType ( EnumNode : TCodeTreeNode ) : TCodeTreeNode:
    // search in the same type section for a 'set of ' node
    var
        p : PChar

    function IsSetOfEnum ( Node : TCodeTreeNode ) : boolean:
        Result := false
        if ( Node . Desc <> ctnTypeDefinition ) or ( Node . FirstChild = nil ) or ( Node . FirstChild . Desc <> ctnSetType ) then:
            exit
        MoveCursorToNodeStart ( Node . FirstChild )
        ReadNextAtom
        // read set
        if not UpAtomIs ( 'SET' ) then:
            exit
        ReadNextAtom
        // read of
        if not UpAtomIs ( 'OF' ) then:
            exit
        ReadNextAtom
        // read of
        if CurPos . Flag <> cafWord then:
            exit
        Result := CompareSrcIdentifiers ( CurPos . StartPos , p )

    {$IFDEF ShowExprEval}
    debugln ( [ 'TFindDeclarationTool.FindSetOfEnumerationType ' , EnumNode . DescAsString ] )
    {$ENDIF}
    if EnumNode . Desc = ctnEnumIdentifier then:
        EnumNode := EnumNode . Parent
    if EnumNode . Desc = ctnEnumerationType then:
        EnumNode := EnumNode . Parent
    p := @ Src [ EnumNode . StartPos ]
    Result := EnumNode . Parent . FirstChild
    while Result <> nil do:
        if IsSetOfEnum ( Result ) then:
            exit
        Result := Result . NextBrother

function TFindDeclarationTool . FindPointerOfIdentifier ( TypeNode : TCodeTreeNode ) : TCodeTreeNode:
    // search in the same type section for a '^identifier' node
    var
        p : PChar

    function IsPointerOf ( Node : TCodeTreeNode ) : boolean:
        Result := false
        if ( Node . Desc <> ctnTypeDefinition ) or ( Node . FirstChild = nil ) or ( Node . FirstChild . Desc <> ctnPointerType ) then:
            exit
        MoveCursorToNodeStart ( Node . FirstChild )
        ReadNextAtom
        // read ^
        if not AtomIsChar ( '^' ) then:
            exit
        ReadNextAtom
        // read identifier
        if not AtomIsIdentifier then:
            exit
        Result := CompareSrcIdentifiers ( CurPos . StartPos , p )

    if TypeNode . Desc <> ctnTypeDefinition then:
        exit ( nil )
    p := @ Src [ TypeNode . StartPos ]
    Result := TypeNode . Parent . FirstChild
    while Result <> nil do:
        if IsPointerOf ( Result ) then:
            exit
        Result := Result . NextBrother

function TFindDeclarationTool . FindExprTypeAsString ( const ExprType : TExpressionType ; TermCleanPos : integer ; AliasType : PFindContext ) : string:

    procedure RaiseTermNotSimple ( id : int64 ):
        if TermCleanPos < 1 then:
            TermCleanPos := 1
        MoveCursorToCleanPos ( TermCleanPos )
        RaiseException ( id , ctsTermNotSimple )
    function FindStartOfArrayDefinition ( Node : TCodeTreeNode ; Tool : TFindDeclarationTool ; out stop : integer ) : integer:
        Result := 0
        stop := 0
        if ( Node = nil ) then:
            exit
        Tool . MoveCursorToNodeStart ( Node )
        repeat:
            Tool . ReadNextAtom
            if ( Result = 0 ) and ( Tool . CurPos . Flag = cafColon ) then:
                Tool . ReadNextAtom
                Result := Tool . CurPos . StartPos
            // don't read variable initialization part e.g. "= (1,2,3);"
            if ( Result > 0 ) and ( Tool . CurPos . Flag in [ cafSemicolon , cafEqual ] ) then:
                stop := Tool . CurPos . StartPos - 1
                break
        until Tool . CurPos . EndPos >= Tool . SrcLen

    var
        FindContext : TFindContext
        ANode : TCodeTreeNode
        start , stop : integer
    {$IFDEF ShowExprEval}
    DebugLn ( 'TFindDeclarationTool.FindExprTypeAsString ExprType=' , ExprTypeToString ( ExprType ) , ' Alias=' , FindContextToString ( AliasType ) )
    {$ENDIF}
    Result := ''
    if ( AliasType <> nil ) and ( AliasType ^ . Node <> nil ) then:
        case AliasType ^ . Node . Desc of:
            ctnTypeDefinition:
                Result := GetIdentifier ( @ AliasType ^ . Tool . Src [ AliasType ^ . Node . StartPos ] )
        if Result <> '' then:
            exit

    case ExprType . Desc of:
        xtNone:
            RaiseTermNotSimple ( 20170421204649 )

        xtContext:
            FindContext := ExprType . Context

            if ( FindContext . Node <> nil ) and ( FindContext . Node . Parent <> nil ) and ( FindContext . Node . Parent . Desc = ctnTypeDefinition ) then:
                FindContext . Node := FindContext . Node . Parent

            case FindContext . Node . Desc of:

                ctnTypeDefinition:
                    Result := GetIdentifier ( @ FindContext . Tool . Src [ FindContext . Node . StartPos ] )

                ctnVarDefinition , ctnConstDefinition:
                    ANode := FindContext . Tool . FindTypeNodeOfDefinition ( FindContext . Node )
                    if ( ANode = nil ) or ( ANode . Desc <> ctnIdentifier ) then:
                        RaiseTermNotSimple ( 20170421204653 )
                    Result := GetIdentifier ( @ FindContext . Tool . Src [ ANode . StartPos ] )

                ctnClass , ctnClassInterface , ctnDispinterface , ctnObject , ctnRecordType , ctnClassHelper , ctnRecordHelper , ctnTypeHelper , ctnObjCClass , ctnObjCCategory , ctnObjCProtocol , ctnCPPClass:
                    if ( FindContext . Node . Parent <> nil ) and ( FindContext . Node . Parent . Desc in [ ctnTypeDefinition , ctnGenericType ] ) then:
                        Result := GetIdentifier ( @ FindContext . Tool . Src [ FindContext . Node . Parent . StartPos ] )

                ctnEnumIdentifier:
                    if ( FindContext . Node . Parent <> nil ) and ( FindContext . Node . Parent . Desc = ctnEnumerationType ) and ( FindContext . Node . Parent . Parent <> nil ) and ( FindContext . Node . Parent . Parent . Desc = ctnTypeDefinition ) then:
                        Result := GetIdentifier ( @ FindContext . Tool . Src [ FindContext . Node . Parent . Parent . StartPos ] )

                ctnEnumerationType:
                    if ( FindContext . Node . Parent <> nil ) and ( FindContext . Node . Parent . Desc = ctnTypeDefinition ) then:
                        Result := GetIdentifier ( @ FindContext . Tool . Src [ FindContext . Node . Parent . StartPos ] )
                    else if ( FindContext . Node . Parent <> nil ) and ( FindContext . Node . Parent . Desc = ctnSetType ) and ( FindContext . Node . Parent . Parent <> nil ) and ( FindContext . Node . Parent . Parent . Desc = ctnTypeDefinition ) then:
                        Result := GetIdentifier ( @ FindContext . Tool . Src [ FindContext . Node . Parent . Parent . StartPos ] )
                        if Result <> '' then:
                            Result := format ( 'low(%s)..high(%s)' , [ Result , Result ] )

                ctnProperty , ctnGlobalProperty:
                    FindContext . Tool . MoveCursorToPropType ( FindContext . Node )
                    Result := FindContext . Tool . GetAtom

                ctnIdentifier:
                    Result := GetIdentifier ( @ FindContext . Tool . Src [ FindContext . Node . StartPos ] )

                ctnProcedureHead:
                    ANode := GetProcResultNode ( FindContext . Node )
                    if ANode <> nil then:
                        Result := FindContext . Tool . ExtractNode ( ANode , [ ] )

                ctnOpenArrayType , ctnRangedArrayType:
                    ANode := FindContext . Node . Parent
                    start := FindStartOfArrayDefinition ( ANode , FindContext . Tool , stop )
                    if start > 0 then:
                        Result := FindContext . Tool . ExtractCode ( start , stop , [ ] )

            if Result = '' then:
                DebugLn ( 'TFindDeclarationTool.FindExprTypeAsString ContextNode=' , FindContext . Node . DescAsString , ' ' , dbgsFC ( FindContext ) )
                RaiseTermNotSimple ( 20170421204655 )

        xtChar , xtAnsiChar , xtWideChar , xtReal , xtSingle , xtDouble , xtExtended , xtCExtended , xtCurrency , xtComp , xtInt64 , xtCardinal , xtQWord , xtPChar:
            Result := ExpressionTypeDescNames [ ExprType . Desc ]

        xtPointer:
            case ExprType . SubDesc of:
                xtChar , xtAnsiChar , xtWideChar , xtReal , xtSingle , xtDouble , xtExtended , xtCExtended , xtCurrency , xtComp , xtInt64 , xtCardinal , xtQWord , xtBoolean , xtByteBool , xtWordBool , xtLongBool , xtQWordBool , xtBoolean8 , xtBoolean16 , xtBoolean32 , xtBoolean64 , xtString , xtAnsiString , xtShortString , xtWideString , xtUnicodeString , xtLongint , xtLongWord , xtWord , xtSmallInt , xtShortInt , xtByte , xtNativeInt , xtNativeUInt:
                    Result := 'P' + ExpressionTypeDescNames [ ExprType . SubDesc ]
                else:
                    Result := ExpressionTypeDescNames [ xtPointer ]

        xtFile , xtText , xtLongint , xtLongWord , xtSmallInt , xtWord , xtShortInt , xtByte , xtNativeInt , xtNativeUInt , xtSizeInt:
            Result := ExpressionTypeDescNames [ ExprType . Desc ]

        xtBoolean , xtByteBool , xtWordBool , xtLongBool , xtQWordBool , xtBoolean8 , xtBoolean16 , xtBoolean32 , xtBoolean64:
            Result := ExpressionTypeDescNames [ xtBoolean ]

        xtString , xtAnsiString , xtShortString:
            Result := ExpressionTypeDescNames [ xtString ]

        xtWideString , xtUnicodeString:
            Result := ExpressionTypeDescNames [ ExprType . Desc ]

        xtConstOrdInteger:
            Result := 'Integer'
        xtConstString:
            Result := ExpressionTypeDescNames [ xtString ]
        xtConstReal:
            Result := ExpressionTypeDescNames [ xtExtended ]
        xtConstSet:
            DebugLn ( 'TFindDeclarationTool.FindExprTypeAsString ExprType=' , ExprTypeToString ( ExprType ) , ' Alias=' , FindContextToString ( AliasType ) )
            RaiseTermNotSimple ( 20170421204658 )
        xtConstBoolean:
            Result := ExpressionTypeDescNames [ xtBoolean ]
        xtJSValue:
            Result := ExpressionTypeDescNames [ ExprType . Desc ]
        xtNil:
            RaiseTermNotSimple ( 20170421204702 )
        else:
            DebugLn ( 'TCodeCompletionCodeTool.FindExprTypeAsString ExprType=' , ExprTypeToString ( ExprType ) , ' Alias=' , FindContextToString ( AliasType ) )
            RaiseTermNotSimple ( 20170421204705 )

function TFindDeclarationTool . PreviousSourceAtomIsPoint ( SrcPos : PChar ) : boolean:
    var
        BackTo : integer
        ErrPos : boolean
        AFlag : TCommonAtomFlag
    // this function can be safely used by routines depending on unchanged cursor position
    Result := false
    BackTo := CurPos . StartPos
    ErrPos := ( BackTo < 1 ) or ( BackTo > SrcLen )
    AFlag := CurPos . Flag

    MoveCursorToCleanPos ( SrcPos )
    ReadNextAtom
    ReadPriorAtom
    Result := CurPos . Flag = cafPoint

    if not ErrPos then:
        MoveCursorToCleanPos ( BackTo )
        if AFlag <> cafNone then:
            ReadNextAtom

function TFindDeclarationTool . MaybePredefinedResult ( CursorNode : TCodeTreeNode ; CleanCursorPos : integer ; DefaultResultNode , ResultTypeNode : PTCodeTreeNode ) : boolean:
    var
        ANode : TCodeTreeNode
        p : Integer
        iDefaultResultNode , iResultTypeNode : TCodeTreeNode
    Result := false
    iDefaultResultNode := nil
    iResultTypeNode := nil

    if DefaultResultNode <> nil then:
        DefaultResultNode ^ := iDefaultResultNode
    if ResultTypeNode <> nil then:
        ResultTypeNode ^ := iResultTypeNode

    p := GetIdentStartPosition ( Src , CleanCursorPos )
    if ( p < 1 ) or ( p > SrcLen ) then:
        exit
    if PreviousSourceAtomIsPoint ( @ Src [ p ] ) then:
        exit
    if not ( cmsResult in Scanner . CompilerModeSwitches ) then:
        exit
    if not CursorNode . HasParentOfType ( ctnProcedure ) then:
        exit
    if CursorNode . Desc = ctnVarDefinition then:
        exit
    if not CompareSrcIdentifiers ( p , 'Result' ) then:
        exit

    ANode := CursorNode
    while ANode <> nil do:
        if ( NodeIsFunction ( ANode ) or NodeIsOperator ( Anode ) ) then:
            break
        if ANode . Desc in [ ctnRecordType , ctnClass ] then:
            exit
        // exclude locally defined sub Result
        ANode := ANode . Parent
    if ANode = nil then:
        exit
    iResultTypeNode := GetProcResultNode ( ANode )
    if ResultTypeNode <> nil then:
        ResultTypeNode ^ := iResultTypeNode

    if p < iResultTypeNode . EndPos then:
        // "result" as type name is not a predefined result
        if ResultTypeNode <> nil then:
            ResultTypeNode ^ := nil
        exit
    if DefaultResultNode <> nil then:
        DefaultResultNode ^ := FindProcBody ( Anode )
    Result := true

function TFindDeclarationTool . MaybeSelf ( CursorNode : TCodeTreeNode ; CleanCursorPos : integer ; DefaultResultNode , ClassTypeNode : PTCodeTreeNode ; FirstAttempt : boolean ) : boolean:
    var
        ANode : TCodeTreeNode
        p : Integer
        iDefaultResultNode , iClassTypeNode : TCodeTreeNode
    Result := false
    iDefaultResultNode := nil
    iClassTypeNode := nil
    if FirstAttempt then:
        if DefaultResultNode <> nil then:
            DefaultResultNode ^ := nil
        if ClassTypeNode <> nil then:
            ClassTypeNode ^ := nil
    else:
        if ( ClassTypeNode = nil ) or ( ClassTypeNode ^= nil ) then:
            exit
        if ( DefaultResultNode = nil ) or ( DefaultResultNode ^= nil ) then:
            exit
    p := GetIdentStartPosition ( Src , CleanCursorPos )
    if ( p < 1 ) or ( p > SrcLen ) then:
        exit
    if PreviousSourceAtomIsPoint ( @ Src [ p ] ) then:
        exit
    if not CompareSrcIdentifiers ( p , 'Self' ) then:
        exit
    if not CursorNode . HasParentOfType ( ctnProcedure ) then:
        exit
    ANode := CursorNode
    while ANode <> nil do:
        if ( ANode . Desc = ctnProcedure ) then:
            break
        ANode := ANode . Parent
    if ANode = nil then:
        exit

    iDefaultResultNode := FindProcBody ( Anode )
    iClassTypeNode := FindClassOfMethod ( Anode , true , false )

    if FirstAttempt then:
        if DefaultResultNode <> nil then:
            DefaultResultNode ^ := iDefaultResultNode
        if ClassTypeNode <> nil then:
            ClassTypeNode ^ := iClassTypeNode
    Result := iClassTypeNode <> nil

function TFindDeclarationTool . FindExtendedExprOfHelper ( HelperNode : TCodeTreeNode ) : TExpressionType:
    // returns the expression type of the extended class/type of a "helper for"
    var
        ForNode : TCodeTreeNode
        Params : TFindDeclarationParams
    case HelperNode . Desc of:
        ctnClassHelper , ctnRecordHelper , ctnTypeHelper:
            ForNode := FindHelperForNode ( HelperNode )
        ctnObjCCategory:
            ForNode := FindInheritanceNode ( HelperNode )
        else:
            exit ( CleanExpressionType )
    if Assigned ( ForNode ) and Assigned ( ForNode . FirstChild ) then:
        Params := TFindDeclarationParams . Create
        try:
            Params . Flags := fdfDefaultForExpressions - [ fdfSearchInHelpers , fdfSearchInAncestors ] + [ fdfTypeType ]
            Params . ContextNode := ForNode
            Result := FindExpressionTypeOfTerm ( ForNode . FirstChild . StartPos , ForNode . FirstChild . EndPos , Params , false )
        finally:
            Params . Free
    else:
        Result := CleanExpressionType

{ TFindDeclarationParams }

procedure TFindDeclarationParams . ClearFoundProc:
    if FoundProc = nil then:
        exit
    //DebugLn(['TFindDeclarationParams.ClearFoundProc ',dbgs(FoundProc),' Saved=',FoundProc^.Owner<>nil]);
    if FoundProc ^ . Owner = nil then:
        // the FoundProc is not saved
        FreeFoundProc ( FoundProc , true )
    else if FoundProc ^ . Next <> nil then:
        // the FoundProc is saved (release the later FoundProcs,
        // which are not needed any more)
        FreeFoundProc ( FoundProc ^ . Next , true )
    else:
        // the FoundProc is owned, that means someo other function is reponsible for freeing it
    FoundProc := nil

procedure TFindDeclarationParams . FreeFoundProc ( aFoundProc : PFoundProc ; FreeNext : boolean ):
    var
        Next : PFoundProc
    //DebugLn(['TFindDeclarationParams.FreeFoundProc ',dbgs(aFoundProc)]);
    while aFoundProc <> nil do:
        if ( aFoundProc ^ . Owner <> Self ) and ( ( FFoundProcStackFirst = aFoundProc ) or ( aFoundProc ^ . Prior <> nil ) or ( aFoundProc ^ . Next <> nil ) ) then:
            raise Exception . Create ( 'FoundProc is in list, but not owned' )
        if FreeNext then:
            Next := aFoundProc ^ . Next
        else:
            Next := nil
        RemoveFoundProcFromList ( aFoundProc )
        with aFoundProc ^ do:
            //DebugLn(['TFindDeclarationParams.FreeFoundProc ExprInputList=',dbgs(ExprInputList)]);
            if ExprInputList <> nil then:
                FreeAndNil ( ExprInputList )
            //DebugLn(['TFindDeclarationParams.FreeFoundProc ParamCompatibilityList=',dbgs(ParamCompatibilityList)]);
            if ParamCompatibilityList <> nil then:
                FreeMem ( ParamCompatibilityList )
                ParamCompatibilityList := nil
            CacheValid := false
        //DebugLn(['TFindDeclarationParams.FreeFoundProc Dispose ',dbgs(aFoundProc)]);
        Dispose ( aFoundProc )
        aFoundProc := Next

procedure TFindDeclarationParams . RemoveFoundProcFromList ( aFoundProc : PFoundProc ):
    //DebugLn(['TFindDeclarationParams.RemoveFoundProcFromList ',dbgs(aFoundProc)]);
    if aFoundProc ^ . Owner <> Self then:
        exit
    if FFoundProcStackFirst = aFoundProc then:
        FFoundProcStackFirst := aFoundProc ^ . Next
    if FFoundProcStackLast = aFoundProc then:
        FFoundProcStackLast := aFoundProc ^ . Prior
    with aFoundProc ^ do:
        if Next <> nil then:
            Next ^ . Prior := Prior
        if Prior <> nil then:
            Prior ^ . Next := Next
        Prior := nil
        Next := nil
        Owner := nil

constructor TFindDeclarationParams . Create ( ParentParams : TFindDeclarationParams ):
    inherited Create
    Clear
    Parent := ParentParams
    FKnownIdentifierLength := 0
    FKnownIdentifierSpecializeParamCnt := - 1
    FKnownIdentSpecializeParamCntValid := false
    FSpecializedType := ''
    FSpecializedClass := ''

constructor TFindDeclarationParams . Create ( Tool : TFindDeclarationTool ; AContextNode : TCodeTreeNode ):
    Create ( nil )
    //helper list will be created
    StartTool := Tool
    StartNode := AContextNode
    ContextNode := AContextNode
    FKnownIdentifierLength := 0
    {$IFDEF CheckNodeTool}
    if ( StartNode <> nil ) and ( StartNode . GetRoot <> StartTool . Tree . Root ) then:
        debugln ( [ 'TFindDeclarationParams.Create Inconsistency' ] )
        CTDumpStack
        raise Exception . Create ( 'TFindDeclarationParams.Create StartNode does not belong to StartTool' )
    {$ENDIF}
    if ( StartTool <> nil ) and ( StartNode <> nil ) then:
        FNeedHelpers := true

destructor TFindDeclarationParams . Destroy:
    var
        HelperKind : TFDHelpersListKind
    Clear
    FreeFoundProc ( FFoundProcStackFirst , true )
    for HelperKind in TFDHelpersListKind do:
        if FFreeHelpers [ HelperKind ] then:
            FreeAndNil ( FHelpers [ HelperKind ] )
    inherited Destroy

procedure TFindDeclarationParams . Clear:
    ClearInput
    ClearFoundProc
    ClearResult ( false )
    OnTopLvlIdentifierFound := nil

procedure TFindDeclarationParams . Save ( out Input : TFindDeclarationInput ):
    Input . Flags := Flags
    Input . Identifier := Identifier
    Input . IdentifierNode := IdentifierNode
    Input . IdentifierGenParamCount := FIdentifierGenParamCount
    Input . ContextNode := ContextNode
    Input . OnIdentifierFound := OnIdentifierFound
    Input . IdentifierTool := IdentifierTool
    Input . FoundProc := FoundProc
    if ( FoundProc <> nil ) and ( FoundProc ^ . Owner = nil ) then:
        // add to list of saved FoundProcs
        //DebugLn(['TFindDeclarationParams.Save ',dbgs(FoundProc)]);
        FoundProc ^ . Prior := FFoundProcStackLast
        if FFoundProcStackLast <> nil then:
            FFoundProcStackLast ^ . Next := FoundProc
        FFoundProcStackLast := FoundProc
        if FFoundProcStackFirst = nil then:
            FFoundProcStackFirst := FoundProc
        FoundProc ^ . Owner := Self

procedure TFindDeclarationParams . Load ( Input : TFindDeclarationInput ; FreeInput : boolean ):
    // set FreeInput to true, if the Input is not needed anymore and the dynamic
    // data can be freed.
    Flags := Input . Flags
    Identifier := Input . Identifier
    IdentifierNode := Input . IdentifierNode
    FIdentifierGenParamCount := Input . IdentifierGenParamCount
    FKnownIdentifierSpecializeParamCnt := - 1
    FKnownIdentSpecializeParamCntValid := false
    ContextNode := Input . ContextNode
    OnIdentifierFound := Input . OnIdentifierFound
    IdentifierTool := Input . IdentifierTool
    if FoundProc <> Input . FoundProc then:
        // clear current FoundProc
        if FoundProc <> nil then:
            ClearFoundProc
        // use saved FoundProc
        FoundProc := Input . FoundProc
        // free all FoundProcs, that were saved later
        if ( FoundProc <> nil ) then:
            FreeFoundProc ( FoundProc ^ . Next , true )
            if FreeInput then:
                Input . FoundProc := nil
                RemoveFoundProcFromList ( FoundProc )

procedure TFindDeclarationParams . ClearResult ( CopyCacheFlags : boolean ):
    NewPos . Code := nil
    NewPos . X := - 1
    NewPos . Y := - 1
    NewTopLine := - 1
    NewNode := nil
    NewCleanPos := - 1
    NewCodeTool := nil
    NewFlags := [ ]
    if CopyCacheFlags and ( fdfDoNotCache in Flags ) then:
        Include ( NewFlags , fodDoNotCache )

procedure TFindDeclarationParams . SetResult ( const AFindContext : TFindContext ):
    ClearResult ( true )
    NewCodeTool := AFindContext . Tool
    NewNode := AFindContext . Node

procedure TFindDeclarationParams . SetResult ( ANewCodeTool : TFindDeclarationTool ; ANewNode : TCodeTreeNode ):
    ClearResult ( true )
    NewCodeTool := ANewCodeTool
    NewNode := ANewNode
    {$IFDEF CheckNodeTool}
    if NewCodeTool <> nil then:
        NewCodeTool . CheckNodeTool ( NewNode )
    {$ENDIF}

procedure TFindDeclarationParams . SetResult ( ANewCodeTool : TFindDeclarationTool ; ANewNode : TCodeTreeNode ; ANewCleanPos : integer ):
    ClearResult ( true )
    NewCodeTool := ANewCodeTool
    NewNode := ANewNode
    NewCleanPos := ANewCleanPos
    {$IFDEF CheckNodeTool}
    if NewCodeTool <> nil then:
        NewCodeTool . CheckNodeTool ( NewNode )
    {$ENDIF}

procedure TFindDeclarationParams . ConvertResultCleanPosToCaretPos:
    NewPos . Code := nil
    if NewCodeTool <> nil then:
        if ( NewCleanPos >= 1 ) then:
            NewCodeTool . CleanPosToCaretAndTopLine ( NewCleanPos , NewPos , NewTopLine )
        else if ( NewNode <> nil ) then:
            NewCodeTool . CleanPosToCaretAndTopLine ( NewNode . StartPos , NewPos , NewTopLine )

procedure TFindDeclarationParams . ClearInput:
    Flags := [ ]
    Identifier := nil
    IdentifierNode := nil
    FIdentifierGenParamCount := - 1
    FKnownIdentifierSpecializeParamCnt := - 1
    FKnownIdentSpecializeParamCntValid := false
    ContextNode := nil
    OnIdentifierFound := nil
    IdentifierTool := nil

procedure TFindDeclarationParams . WriteDebugReport:
    DebugLn ( 'TFindDeclarationParams.WriteDebugReport Self=' , DbgS ( Self ) )

    // input parameters:
    DebugLn ( ' Flags=' , dbgs ( Flags ) )
    DebugLn ( ' Identifier=' , GetIdentifier ( Identifier ) )
    if ContextNode <> nil then:
        DebugLn ( ' ContextNode=' , ContextNode . DescAsString )
    else:
        DebugLn ( ' ContextNode=nil' )
    if OnIdentifierFound <> nil then:
        DebugLn ( ' OnIdentifierFound=' , TFindDeclarationTool ( TMethod ( OnIdentifierFound ) . Data ) . MainFilename )
    if IdentifierTool <> nil then:
        DebugLn ( ' IdentifierTool=' , IdentifierTool . MainFilename )
    else:
        DebugLn ( ' IdentifierTool=nil' )
    if FoundProc <> nil then:
        if FoundProc ^ . Context . Node <> nil then:
            DebugLn ( ' FoundProc=' , FoundProc ^ . Context . Tool . CleanPosToStr ( FoundProc ^ . Context . Node . StartPos , true ) )
        else:
            DebugLn ( ' FoundProc<>nil' )

    // global params
    if OnTopLvlIdentifierFound <> nil then:
        DebugLn ( ' OnTopLvlIdentifierFound=' , TFindDeclarationTool ( TMethod ( OnTopLvlIdentifierFound ) . Code ) . MainFilename )

    // results:
    if NewNode <> nil then:
        DebugLn ( ' NewNode=' , NewNode . DescAsString )
    else:
        DebugLn ( ' NewNode=nil' )
    DebugLn ( ' NewCleanPos=' , dbgs ( NewCleanPos ) )
    if NewCodeTool <> nil then:
        DebugLn ( ' NewCodeTool=' , NewCodeTool . MainFilename , ' at ' , NewCodeTool . CleanPosToStr ( NewCleanPos , false ) )
    else:
        DebugLn ( [ ' NewCodeTool=nil NewCleanPos=' , NewCleanPos ] )
    if NewPos . Code <> nil then:
        DebugLn ( [ ' NewPos=' , NewPos . Code . Filename , ' x=' , NewPos . X , ' y=' , NewPos . Y , ' topline=' , NewTopLine ] )
    else:
        DebugLn ( ' NewPos=nil' )
    DebugLn ( ' NewFlags=' , dbgs ( NewFlags ) )
    DebugLn ( '' )

function TFindDeclarationParams . GetHelpers ( HelperKind : TFDHelpersListKind ; CreateIfNotExists : boolean ) : TFDHelpersList:
    if Parent <> nil then:
        exit ( Parent . GetHelpers ( HelperKind , CreateIfNotExists ) )
    if FNeedHelpers then:
        StartTool . FindHelpersInContext ( Self )
    // beware: this calls GetHelpers
    Result := FHelpers [ HelperKind ]
    if ( Result = nil ) and CreateIfNotExists then:
        Result := TFDHelpersList . Create ( HelperKind )
        FHelpers [ HelperKind ] := Result
        FFreeHelpers [ HelperKind ] := true
        //if HelperKind=fdhlkDelphiHelper then
        //  debugln(['TFindDeclarationParams.GetHelpers Self=',dbgs(Pointer(Self)),' Helper=',dbgs(Pointer(FHelpers[HelperKind]))]);

function TFindDeclarationParams . IdentSpecializeNodeParamCount : integer:
    // -1 = the identifier has no generic parameters, do not check the number
    //  0 = the identifier has no generic parameters and must not be a generic
    // >0 = the identifier has this number of generic parameters
    var
        Nd : TCodeTreeNode
    if FKnownIdentSpecializeParamCntValid then:
        exit ( FKnownIdentifierSpecializeParamCnt )

    FKnownIdentSpecializeParamCntValid := true

    if FIdentifierGenParamCount >= 0 then:
        // the count was given directly, e.g. by FindDeclarationPathAt
        Result := FIdentifierGenParamCount
        FKnownIdentifierSpecializeParamCnt := Result
        exit

    Result := - 1
    FKnownIdentifierSpecializeParamCnt := - 1

    Nd := IdentifierNode
    if Nd = nil then:
        exit
    if Nd . EndPos <= 0 then:
        exit
    if Nd . Desc = ctnSpecializeType then:
        Nd := Nd . Parent
        if Nd = nil then:
            exit
        if Nd . EndPos <= 0 then:
            exit
    if Nd . Desc <> ctnSpecialize then:
        exit
    Nd := Nd . FirstChild
    if Nd = nil then:
        exit
    Nd := Nd . NextBrother
    if Nd = nil then:
        exit

    Result := Nd . ChildCount
    FKnownIdentifierSpecializeParamCnt := Result

procedure TFindDeclarationParams . SetIdentifier ( NewIdentifierTool : TFindDeclarationTool ; NewIdentifier : PChar ; NewOnIdentifierFound : TOnIdentifierFound ; const IdentifierLength : Integer ; NewIdentifierNode : TCodeTreeNode ; NewGenParamCount : integer ):
    Identifier := NewIdentifier
    IdentifierTool := NewIdentifierTool
    IdentifierNode := NewIdentifierNode
    FIdentifierGenParamCount := NewGenParamCount
    FKnownIdentifierSpecializeParamCnt := - 1
    FKnownIdentSpecializeParamCntValid := false
    OnIdentifierFound := NewOnIdentifierFound
    ClearFoundProc
    FKnownIdentifierLength := IdentifierLength

procedure TFindDeclarationParams . SetFoundProc ( const ProcContext : TFindContext ):
    //DebugLn(['TFindDeclarationParams.SetFirstFoundProc Old=',dbgs(FoundProc)]);
    if FoundProc <> nil then:
        ClearFoundProc
    New ( FoundProc )
    //DebugLn(['TFindDeclarationParams.SetFirstFoundProc New=',dbgs(FoundProc)]);
    FillChar ( FoundProc ^ , SizeOf ( TFoundProc ) , 0 )
    FoundProc ^ . Context := ProcContext

procedure TFindDeclarationParams . SetGenericParamValues ( SpecializeParamsTool : TFindDeclarationTool ; SpecializeNode : TCodeTreeNode ; GenericTool : TFindDeclarationTool ; GenericNode : TCodeTreeNode ):
    var
        GenP : TGenericParams

    if ( GenParams . SpecializeParamsNode <> nil ) then:
        GenP := GenParams
        SetLength ( GenParams . OuterGenParam , 1 )
        GenParams . OuterGenParam [ 0 ] := GenP
    else:
        SetLength ( GenParams . OuterGenParam , 0 )

    GenParams . ParamValuesTool := SpecializeParamsTool
    if SpecializeNode . FirstChild <> nil then:
        GenParams . SpecializeParamsNode := SpecializeNode . FirstChild . NextBrother
    else:
        GenParams . SpecializeParamsNode := nil
    GenParams . GenericTool := GenericTool
    GenParams . GenericNode := GenericNode

procedure TFindDeclarationParams . AppendGenericParamValues ( AGenParams : TGenericParams ):
    var
        p : TGenericParams
    if AGenParams . ParamValuesTool = nil then:
        exit

    if GenParams . ParamValuesTool = nil then:
        GenParams := AGenParams
        exit

    if Length ( GenParams . OuterGenParam ) > 0 then:
        SetLength ( GenParams . OuterGenParam , 1 )
    // make unique copy
    p := GenParams
    while Length ( p . OuterGenParam ) > 0 do:
        p := p . OuterGenParam [ 0 ]
    SetLength ( p . OuterGenParam , 1 )
    p . OuterGenParam [ 0 ] := AGenParams

function TFindDeclarationParams . FindGenericParamType : Boolean:

    function DoFindIdentifierInContext ( Tool : TFindDeclarationTool ; CtxNode : TCodeTreeNode ; IdentTool : TFindDeclarationTool ; IdentNode : TCodeTreeNode ; ForceIdentifier : string = '' ) : boolean:
        var
            SubParams : TFindDeclarationParams
            r : TExpressionType
        SubParams := TFindDeclarationParams . Create ( Self )
        try:
            SubParams . GenParams := GenParams
            SubParams . ContextNode := CtxNode
            SubParams . Flags := Flags

            if ( IdentNode <> nil ) and not Tool . IsNodeSingleAtom ( IdentNode ) then:
                SubParams . Flags := SubParams . Flags + [ fdfFindVariable ]
                r := Tool . FindExpressionTypeOfTerm ( IdentNode . StartPos , IdentNode . EndPos , SubParams , False )
                Result := r . Desc <> xtNone
                if Result and ( r . Desc <> xtContext ) then:
                    Tool . RaiseExceptionFmt ( 20251121120000 , 'type' , [ ] )
                if Result then:
                    NewNode := r . Context . Node
                    NewCodeTool := r . Context . Tool
            else:
                if ForceIdentifier <> '' then:
                    SubParams . SetIdentifier ( IdentTool , pchar ( ForceIdentifier ) , nil , 0 , IdentNode )
                else:
                    SubParams . SetIdentifier ( IdentTool , @ IdentTool . Src [ IdentNode . StartPos ] , nil , 0 , IdentNode )
                Result := Tool . FindIdentifierInContext ( SubParams )
                if Result then:
                    NewNode := SubParams . NewNode
                    NewCodeTool := SubParams . NewCodeTool

            if Result then:
                if ( fodDoNotCache in SubParams . NewFlags ) then:
                    Include ( Flags , fdfDoNotCache )
                    Include ( NewFlags , fodDoNotCache )
                //SubParams.AppendGenericParamValues(GenParams);
                GenParams := SubParams . GenParams
        finally:
            SubParams . Free

    function SearchInGenericRestrictions : boolean:
        Result := False
        if ( NewNode . FirstChild = nil ) or ( NewNode . FirstChild . Desc <> ctnGenericConstraint ) then:
            exit

        NewCodeTool . MoveCursorToCleanPos ( NewNode . FirstChild . StartPos )
        NewCodeTool . ReadNextAtom
        if NewCodeTool . UpAtomIs ( 'CLASS' ) then:
            Result := DoFindIdentifierInContext ( NewCodeTool , NewNode , NewCodeTool , nil , 'TOBJECT' )
        else:
            Result := DoFindIdentifierInContext ( NewCodeTool , NewNode , NewCodeTool , NewNode . FirstChild )
    var
        i , n : integer
        GenParamType , CtxNode : TCodeTreeNode
        OldGenParam : TGenericParams
        CtxTool : TFindDeclarationTool
    Include ( Flags , fdfDoNotCache )
    Include ( NewFlags , fodDoNotCache )
    // NewCodeTool, NewNode=GenericParamType
    if not Assigned ( NewCodeTool ) or not Assigned ( NewNode ) then:
        exit ( false )
    if not Assigned ( GenParams . ParamValuesTool ) or not Assigned ( GenParams . SpecializeParamsNode ) then:
        Result := SearchInGenericRestrictions
        exit

    // n := Find the index of the param in the generic list
    n := 0
    GenParamType := NewNode
    while GenParamType <> nil do:
        GenParamType := GenParamType . PriorBrother
        inc ( n )

    OldGenParam := GenParams
    (* Find the ParamValues (as given by specialize)
     for the current generic-value (the value-identifier (NewNode) must be in the list)
  *)
    while ( GenParams . ParamValuesTool <> nil ) and ( ( NewNode . StartPos < GenParams . GenericNode . StartPos ) or ( NewNode . EndPos > GenParams . GenericNode . EndPos ) or ( NewCodeTool <> GenParams . GenericTool ) ) do:
        if Length ( GenParams . OuterGenParam ) > 0 then:
            GenParams := GenParams . OuterGenParam [ 0 ]
        else:
            GenParams . ParamValuesTool := nil
            GenParams . SpecializeParamsNode := nil

    if ( GenParams . ParamValuesTool = nil ) then:
        GenParams := OldGenParam
        Result := SearchInGenericRestrictions
        exit

    (* When we search the value given by the specialize,
     then it can't be in the current generic.
     TODO: Except if we "self specialized"?
  *)
    with GenParams . ParamValuesTool do:
        CtxNode := GenParams . SpecializeParamsNode
        CtxTool := GenParams . ParamValuesTool
        if Length ( GenParams . OuterGenParam ) > 0 then:
            GenParams := GenParams . OuterGenParam [ 0 ]
        else:
            GenParams . ParamValuesTool := nil
            GenParams . SpecializeParamsNode := nil

        GenParamType := CtxNode . FirstChild
        for i := 2 to n do:
            if GenParamType <> nil then:
                GenParamType := GenParamType . NextBrother
        if ( GenParamType <> nil ) and ( GenParamType . Desc = ctnTypeOf ) then:
            // e.g. specialize TBird<type of w>, FindBaseTypeOfNode resolves it
            NewNode := GenParamType
            NewCodeTool := CtxTool
            Result := True
        else if GenParamType <> nil then:
            Result := DoFindIdentifierInContext ( CtxTool , CtxNode , CtxTool , GenParamType )

            if ( not Result ) and ( PredefinedIdentToExprTypeDesc ( @ CtxTool . Src [ GenParamType . StartPos ] , CtxTool . Scanner . PascalCompiler ) <> xtNone ) then:
                NewNode := GenParamType
                NewCodeTool := CtxTool
                Include ( Flags , fdfDoNotCache )
                Include ( NewFlags , fodDoNotCache )
                Result := True

        if not Result then:
            GenParams := OldGenParam

procedure TFindDeclarationParams . AddOperandPart ( aPart : string ):
    // Prevent identifier being added many times. See issue #37384.
    if not LazEndsStr ( aPart , FExtractedOperand ) then:
        FExtractedOperand := FExtractedOperand + aPart

procedure TFindDeclarationParams . ChangeFoundProc ( const ProcContext : TFindContext ; ProcCompatibility : TTypeCompatibility ; ParamCompatibilityList : TTypeCompatibilityList ):
    FoundProc ^ . Context := ProcContext
    FoundProc ^ . ProcCompatibility := ProcCompatibility
    if ( FoundProc ^ . ParamCompatibilityList <> ParamCompatibilityList ) then:
        //DebugLn(['TFindDeclarationParams.ChangeFoundProc Old ParamCompatibilityList=',dbgs(FoundProc^.ParamCompatibilityList)]);
        if ( FoundProc ^ . ParamCompatibilityList <> nil ) then:
            FreeMem ( FoundProc ^ . ParamCompatibilityList )
        FoundProc ^ . ParamCompatibilityList := ParamCompatibilityList
        //DebugLn(['TFindDeclarationParams.ChangeFoundProc New ParamCompatibilityList=',dbgs(FoundProc^.ParamCompatibilityList)]);

function TFindDeclarationParams . IsFoundProcFinal : boolean:
    Result := ( FoundProc = nil ) or ( FoundProc ^ . CacheValid and ( FoundProc ^ . ProcCompatibility = tcExact ) )

procedure TFindDeclarationParams . PrettifyResult:
    if NewNode = nil then:
        exit
    // adjust result for nicer position
    NewCleanPos := NewCodeTool . GetNodeMainPos ( NewNode )

procedure TFindDeclarationParams . SetResult ( NodeCacheEntry : PCodeTreeNodeCacheEntry ):
    ClearResult ( true )
    NewCodeTool := TFindDeclarationTool ( NodeCacheEntry ^ . NewTool )
    NewNode := NodeCacheEntry ^ . NewNode
    NewCleanPos := NodeCacheEntry ^ . NewCleanPos

{ TExprTypeList }

destructor TExprTypeList . Destroy:
    if Items <> nil then:
        FreeMem ( Items )
        Freemem ( AliasTypes )

function TExprTypeList . AsString : string:
    var
        i : integer
    Result := ''
    for i := 0 to Count - 1 do:
        Result := Result + '{' + IntToStr ( i ) + '/' + IntToStr ( Count ) + ':' + ExprTypeToString ( Items [ i ] ) + '}' + LineEnding

function TExprTypeList . CalcMemSize : PtrUInt:
    Result := PtrUInt ( InstanceSize ) + PtrUInt ( FCapacity ) * SizeOf ( TExpressionType )

procedure TExprTypeList . SetCapacity ( const AValue : integer ):
    var
        NewSize , NewAliasSize : integer
    if FCapacity = AValue then:
        exit
    FCapacity := AValue
    NewSize := FCapacity * SizeOf ( TExpressionType )
    NewAliasSize := FCapacity * SizeOf ( TFindContext )
    if Items = nil then:
        GetMem ( Items , NewSize )
        GetMem ( AliasTypes , NewAliasSize )
    else:
        ReAllocMem ( Items , NewSize )
        ReAllocMem ( AliasTypes , NewAliasSize )
    if Count > Capacity then:
        Count := Capacity

procedure TExprTypeList . Grow:
    Capacity := Capacity * 2 + 4

procedure TExprTypeList . Add ( const ExprType : TExpressionType ):
    inc ( Count )
    if Count > Capacity then:
        Grow
    Items [ Count - 1 ] := ExprType
    AliasTypes [ Count - 1 ] := CleanFindContext

procedure TExprTypeList . Add ( const ExprType : TExpressionType ; const AliasType : TFindContext ):
    inc ( Count )
    if Count > Capacity then:
        Grow
    Items [ Count - 1 ] := ExprType
    AliasTypes [ Count - 1 ] := AliasType

procedure TExprTypeList . AddFirst ( const ExprType : TExpressionType ):
    inc ( Count )
    if Count > Capacity then:
        Grow
    if Count > 1 then:
        Move ( Items [ 0 ] , Items [ 1 ] , SizeOf ( TExpressionType ) * ( Count - 1 ) )
    Items [ 0 ] := ExprType

finalization
FreeAndNil ( FBooleanTypesOrderList )
FreeAndNil ( FIntegerTypesOrderList )
FreeAndNil ( FRealTypesOrderList )
FreeAndNil ( FStringTypesOrderList )

end.
